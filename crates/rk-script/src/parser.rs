// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The statement parser, ported from Ren'Py's `renpy/parser.py`.
//!
//! Each statement parser reads one statement from the lexer, adds its
//! nodes to the [`Ast`] and moves the lexer past it. An error drops that
//! statement and parsing goes on with the next line, as in Ren'Py, so all
//! errors are found in one pass.
//!
//! What Ren'Py does with Python while parsing (`IF`, evaluating
//! `translate strings` text) is not done: parsing never runs Python.

use std::sync::Arc;

use crate::ast::*;
use crate::atl::Atl;
use crate::help;
use crate::lexer::{Lexer, PyExpr, TripleString};
use crate::source::{Diagnostic, Fix, Span};
use crate::statements::{BlockKind, Entry, Registry, StatementDef};
use crate::ScriptFile;

pub type PResult<T> = Result<T, Diagnostic>;

/// What a statement parser made: one node, or a list of them.
///
/// The difference matters to `init` without a block, which takes only a
/// statement that makes one node.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Parsed {
    One(NodeId),
    Many(Vec<NodeId>),
}

impl Parsed {
    pub fn into_vec(self) -> Vec<NodeId> {
        match self {
            Parsed::One(id) => vec![id],
            Parsed::Many(v) => v,
        }
    }
}

/// `v`, or Ren'Py's error for a missing `name`.
pub fn require<T>(l: &Lexer<'_>, v: Option<T>, name: &str) -> PResult<T> {
    v.ok_or_else(|| {
        l.missing(&match name {
            "name" | "word" | "dotted_name" | "attribute name" | "__future__ name" | "hash" => "A name".to_owned(),
            "simple_expression" | "say_expression" => "A value".to_owned(),
            "image_name_component" => "The name of a picture or a character".to_owned(),
            "image tag" => "The name of a character".to_owned(),
            "label_name" | "label_name_declare" => "The name of a label".to_owned(),
            "integer" => "A whole number".to_owned(),
            other => format!("The {other}"),
        })
    })
}

/// Matches the literal `lit`, or gives Ren'Py's error.
pub fn require_str(l: &mut Lexer<'_>, lit: &str) -> PResult<()> {
    if l.match_str(lit) {
        Ok(())
    } else {
        Err(if lit == ":" && l.here().is_none() {
            help::colon(l)
        } else {
            l.missing(&format!("'{lit}'"))
        })
    }
}

fn require_simple(l: &mut Lexer<'_>, image: bool) -> PResult<PyExpr> {
    let e = l.simple_expression(false, true, image)?;
    require(l, e, "simple_expression")
}

/// A file's parse.
#[derive(Debug)]
pub struct ParsedFile {
    /// The file's statements, ending in a `return` Ren'Py adds.
    pub top: Vec<NodeId>,
    pub diagnostics: Vec<Diagnostic>,
}

/// Parses a file into `ast` and chains its nodes. The file's own reading
/// errors come first in the result.
pub fn parse_file(ast: &mut Ast, registry: &Registry, file: &ScriptFile) -> ParsedFile {
    let mut p = Parser {
        registry,
        ast,
        diagnostics: Vec::new(),
    };
    let mut l = file.lexer();
    let mut top = p.parse_block(&mut l);
    if let Some(last) = top.last() {
        let loc = p.ast.get(*last).loc.clone();
        top.push(p.ast.push(loc, NodeKind::Return { expr: None }));
    }
    p.ast.chain_block(&top, None);
    crate::ids::assign_ids(p.ast, &top, &file.name);
    // A line that could not be split has its error already.
    let mut diagnostics = file.diagnostics.clone();
    let split = |d: &Diagnostic| file.diagnostics.iter().any(|s| s.line == d.line);
    diagnostics.extend(p.diagnostics.into_iter().filter(|d| !split(d)));
    help::open_quotes(file, &mut diagnostics);
    diagnostics.sort_by_key(|d| d.line);
    ParsedFile { top, diagnostics }
}

/// Reads statements into an [`Ast`].
pub struct Parser<'r> {
    pub registry: &'r Registry,
    pub ast: &'r mut Ast,
    pub diagnostics: Vec<Diagnostic>,
}

impl Parser<'_> {
    fn loc(l: &Lexer<'_>) -> Loc {
        Loc {
            file: l.file().clone(),
            line: l.number(),
            span: l.line_span(),
            text: Arc::from(l.text()),
        }
    }

    pub(crate) fn push(&mut self, loc: &Loc, kind: NodeKind) -> NodeId {
        self.ast.push(loc.clone(), kind)
    }

    /// `nodes` as one statement, after the label it may have.
    pub(crate) fn labelled(&mut self, loc: &Loc, label: Option<String>, nodes: Vec<NodeId>) -> Parsed {
        let label = label.map(|name| {
            self.push(
                loc,
                NodeKind::Label {
                    name,
                    block: Vec::new(),
                    parameters: None,
                    hide: false,
                },
            )
        });
        let all: Vec<NodeId> = label.into_iter().chain(nodes).collect();
        for id in &all {
            self.ast.get_mut(*id).statement_start = Some(all[0]);
        }
        Parsed::Many(all)
    }

    /// Parses the statement at the lexer's line and moves past it.
    pub fn parse_statement(&mut self, l: &mut Lexer<'_>) -> PResult<Parsed> {
        let loc = Self::loc(l);
        let registry = self.registry;
        match registry.lookup(l) {
            None => Err(help::no_statement(l, registry)),
            Some(Entry::Builtin(f)) => f(self, l, loc),
            Some(Entry::User(def)) => self.parse_user(l, loc, def),
        }
    }

    /// Parses every statement of a fresh lexer's block.
    pub fn parse_block(&mut self, l: &mut Lexer<'_>) -> Vec<NodeId> {
        l.advance();
        let mut rv = Vec::new();
        while !l.eob {
            match self.parse_statement(l) {
                Ok(p) => rv.extend(p.into_vec()),
                Err(e) => {
                    self.diagnostics.push(e);
                    l.advance();
                }
            }
        }
        rv
    }

    pub(crate) fn parse_sub_block(&mut self, l: &Lexer<'_>, init: bool) -> Vec<NodeId> {
        let mut sub = l.subblock_lexer(init);
        self.parse_block(&mut sub)
    }

    /// A creator-defined statement (statements.py, parse_user_statement).
    fn parse_user(&mut self, l: &mut Lexer<'_>, loc: Loc, def: &StatementDef) -> PResult<Parsed> {
        let what = format!("{} statement", def.name);
        let line = l.text().to_string();
        let block = RawBlock {
            lines: l.subblock().to_vec(),
        };
        let mut code_block = None;
        let mut atl = None;
        match def.block {
            BlockKind::No => l.expect_noblock(&def.name)?,
            BlockKind::Yes => l.expect_block(&what)?,
            BlockKind::Possible => {}
            BlockKind::Script => {
                l.expect_block(&what)?;
                code_block = Some(self.parse_sub_block(l, false));
            }
            BlockKind::ScriptPossible => {
                if l.has_block() {
                    code_block = Some(self.parse_sub_block(l, false));
                }
            }
            BlockKind::Atl => {
                l.expect_block(&what)?;
                atl = Some(atl_block(self, l, &loc)?);
            }
            BlockKind::AtlPossible => {
                if l.has_block() {
                    atl = Some(atl_block(self, l, &loc)?);
                }
            }
        }
        let start_line = l.line_index();
        let parsed = (def.parse)(l)?;
        if l.line_index() == start_line {
            l.advance();
        }
        let init_priority = def.init_priority + l.init_offset;
        let node = self.push(
            &loc,
            NodeKind::User(Box::new(UserStatement {
                name: def.name.split_whitespace().map(String::from).collect(),
                line,
                block,
                parsed,
                code_block,
                atl,
                translatable: def.translatable,
                init_priority,
                inner: Vec::new(),
                post: None,
                label: None,
            })),
        );
        if def.init && !l.init {
            return Ok(Parsed::One(self.push(
                &loc,
                NodeKind::Init {
                    priority: init_priority,
                    block: vec![node],
                },
            )));
        }
        Ok(Parsed::One(node))
    }

    /// Wraps `node` in an init block unless the lexer is already under
    /// one.
    fn init_wrap(&mut self, l: &Lexer<'_>, loc: &Loc, node: NodeId, priority: i32) -> NodeId {
        if l.init {
            node
        } else {
            self.push(
                loc,
                NodeKind::Init {
                    priority: priority + l.init_offset,
                    block: vec![node],
                },
            )
        }
    }
}

/// An image name's words (parse_image_name). With `string`, a last
/// expression may follow; with `nodash`, no word may start with `-`.
fn parse_image_name(l: &mut Lexer<'_>, string: bool, nodash: bool) -> PResult<Vec<String>> {
    let mut points = vec![l.checkpoint()];
    let first = l.image_name_component();
    let mut rv = vec![require(l, first, "image_name_component")?.to_string()];
    loop {
        points.push(l.checkpoint());
        match l.image_name_component() {
            Some(n) => rv.push(n.trim().to_string()),
            None => {
                points.pop();
                break;
            }
        }
    }
    if string {
        points.push(l.checkpoint());
        match l.simple_expression(false, true, true)? {
            Some(s) => rv.push(s.text),
            None => {
                points.pop();
            }
        }
    }
    if nodash {
        for (i, p) in rv.iter().zip(points) {
            if i.starts_with('-') {
                l.revert(p);
                l.skip_whitespace();
                return Err(l.error("The name of a picture cannot start with '-'."));
            }
        }
    }
    Ok(rv)
}

fn parse_simple_expression_list(l: &mut Lexer<'_>, image: bool) -> PResult<Vec<PyExpr>> {
    let mut rv = vec![require_simple(l, image)?];
    while l.match_str(",") {
        match l.simple_expression(false, true, image)? {
            Some(e) => rv.push(e),
            None => break,
        }
    }
    Ok(rv)
}

fn parse_image_specifier(l: &mut Lexer<'_>) -> PResult<ImageSpec> {
    let mut spec = ImageSpec::default();
    if l.keyword("expression") || l.keyword("image") {
        let e = require_simple(l, true)?;
        spec.name = vec![e.text.trim().to_string()];
        spec.expression = Some(e);
    } else {
        spec.name = parse_image_name(l, true, false)?;
    }
    loop {
        if l.keyword("onlayer") {
            if spec.layer.is_some() {
                return Err(l.error_before("'onlayer' is given twice."));
            }
            let c = l.image_name_component();
            spec.layer = Some(require(l, c, "image_name_component")?.to_string());
        } else if l.keyword("at") {
            if !spec.at_list.is_empty() {
                return Err(l.error_before("'at' is given twice."));
            }
            spec.at_list = parse_simple_expression_list(l, true)?;
        } else if l.keyword("as") {
            if spec.tag.is_some() {
                return Err(l.error_before("'as' is given twice."));
            }
            let n = l.name();
            spec.tag = Some(require(l, n, "name")?.to_string());
        } else if l.keyword("zorder") {
            if spec.zorder.is_some() {
                return Err(l.error_before("'zorder' is given twice."));
            }
            spec.zorder = Some(require_simple(l, true)?);
        } else if l.keyword("behind") {
            if !spec.behind.is_empty() {
                return Err(l.error_before("'behind' is given twice."));
            }
            loop {
                let n = l.name();
                spec.behind.push(require(l, n, "name")?.to_string());
                if !l.match_str(",") {
                    break;
                }
            }
        } else {
            break;
        }
    }
    Ok(spec)
}

/// A `with` clause after `node` makes it a pair of With nodes around it
/// (parse_with).
fn parse_with(p: &mut Parser<'_>, l: &mut Lexer<'_>, node: NodeId) -> PResult<Parsed> {
    let loc = Parser::loc(l);
    if !l.keyword("with") {
        return Ok(Parsed::One(node));
    }
    let expr = require_simple(l, false)?;
    let before = p.push(
        &loc,
        NodeKind::With {
            expr: None,
            paired: Some(expr.clone()),
        },
    );
    let after = p.push(
        &loc,
        NodeKind::With {
            expr: Some(expr),
            paired: None,
        },
    );
    Ok(Parsed::Many(vec![before, node, after]))
}

/// Parameters in brackets, as Python's (parse_parameters).
pub fn parse_parameters(l: &mut Lexer<'_>) -> PResult<Option<Signature>> {
    if !l.match_str("(") {
        return Ok(None);
    }
    let mut params: Vec<Parameter> = Vec::new();
    let mut got_slash = false;
    let mut now_kwonly = false;
    let mut kind = ParamKind::PositionalOrKeyword;
    let mut missing_kwonly = false;
    let mut now_default = false;
    let check = |l: &Lexer<'_>, params: &[Parameter], name: &str| -> PResult<()> {
        if params.iter().any(|p| p.name == name) {
            return Err(l.error(format!("The parameter '{name}' is given twice.")));
        }
        Ok(())
    };

    while !l.match_str(")") {
        if l.match_str("**") {
            let n = l.name();
            let name = require(l, n, "name")?.to_string();
            check(l, &params, &name)?;
            params.push(Parameter {
                name: name.clone(),
                kind: ParamKind::VarKeyword,
                default: None,
            });
            if l.match_str("=") {
                return Err(l.error(format!(
                    "'**{name}' takes any number of values, so it cannot have a default."
                )));
            }
            l.match_str(",");
            if !l.match_str(")") {
                return Err(l.error(format!("No parameter can come after '**{name}'.")));
            }
            break;
        } else if l.match_str("*") {
            if now_kwonly {
                return Err(l.error("'*' may be given only once."));
            }
            now_kwonly = true;
            kind = ParamKind::KeywordOnly;
            now_default = false;
            match l.name() {
                Some(n) => {
                    check(l, &params, n)?;
                    params.push(Parameter {
                        name: n.to_string(),
                        kind: ParamKind::VarPositional,
                        default: None,
                    });
                    if l.match_str("=") {
                        return Err(l.error(format!(
                            "'*{n}' takes any number of values, so it cannot have a default."
                        )));
                    }
                }
                None => missing_kwonly = true,
            }
        } else if l.match_str("/*") {
            return Err(l.error("A comma is missing between '/' and '*'."));
        } else if l.match_str("/") {
            if now_kwonly {
                return Err(l.error("'/' must come before '*'."));
            } else if got_slash {
                return Err(l.error("'/' may be given only once."));
            } else if params.is_empty() {
                return Err(l.error("A parameter must come before '/'."));
            }
            for p in &mut params {
                p.kind = ParamKind::PositionalOnly;
            }
            got_slash = true;
        } else {
            let n = l.name();
            let name = require(l, n, "name")?.to_string();
            missing_kwonly = false;
            let mut default = None;
            if l.match_str("=") {
                l.skip_whitespace();
                let d = l.delimited_python_stripped("),")?;
                now_default = true;
                if d.text.is_empty() {
                    return Err(l.error(format!("The default value of '{name}' is missing.")));
                }
                default = Some(d);
            } else if now_default && !now_kwonly {
                return Err(l.error(format!(
                    "'{name}' needs a default value, as the parameter before it has one."
                )));
            }
            check(l, &params, &name)?;
            params.push(Parameter { name, kind, default });
        }
        if l.match_str(")") {
            break;
        }
        require_str(l, ",")?;
    }
    if missing_kwonly {
        return Err(l.error("A parameter must come after '*'."));
    }
    Ok(Some(Signature { parameters: params }))
}

/// Arguments in brackets, as Python's (parse_arguments).
pub fn parse_arguments(l: &mut Lexer<'_>) -> PResult<Option<Arguments>> {
    if !l.match_str("(") {
        return Ok(None);
    }
    let mut args = Arguments::default();
    let mut index = 0;
    let mut keyword_parsed = false;
    let mut names: Vec<String> = Vec::new();
    loop {
        if l.match_str(")") {
            break;
        }
        let mut starred = false;
        if l.match_str("**") {
            starred = true;
            args.doublestarred.push(index);
        } else if l.match_str("*") {
            starred = true;
            args.starred.push(index);
        }
        let mut name = None;
        let state = l.checkpoint();
        if !starred {
            let keyword = match l.word() {
                Some(w) if l.match_str("=") && !l.match_str("=") => Some(w),
                _ => None,
            };
            if let Some(word) = keyword {
                if names.iter().any(|n| n == word) {
                    return Err(l.error_before(format!("'{word}' is given twice.")));
                }
                names.push(word.to_string());
                name = Some(word.to_string());
                keyword_parsed = true;
            } else if keyword_parsed {
                return Err(l.error("A value without a name cannot come after one with a name."));
            } else {
                l.revert(state);
            }
        }
        l.skip_whitespace();
        args.arguments.push((name, l.delimited_python("),")?));
        if l.match_str(")") {
            break;
        }
        require_str(l, ",")?;
        index += 1;
    }
    Ok(Some(args))
}

/// What a say statement says: one line, or a monologue's lines.
enum What {
    One(String),
    Many(Vec<String>),
}

/// `l.triple_string() or l.string()`.
fn what_string(l: &mut Lexer<'_>) -> Option<What> {
    match l.triple_string() {
        Some(TripleString::Parts(v)) if !v.is_empty() => Some(What::Many(v)),
        Some(TripleString::Raw(s)) if !s.is_empty() => Some(What::One(s)),
        _ => l.string().map(What::One),
    }
}

/// Say attributes such as `happy -sad` (say_attributes).
fn say_attributes(l: &mut Lexer<'_>) -> Option<Vec<String>> {
    let mut rv = Vec::new();
    loop {
        let prefix = if l.match_str("-") { "-" } else { "" };
        let Some(c) = l.image_name_component() else { break };
        rv.push(format!("{prefix}{c}"));
    }
    (!rv.is_empty()).then_some(rv)
}

/// The clauses after a say statement's text (finish_say).
#[allow(clippy::too_many_arguments)]
fn finish_say(
    p: &mut Parser<'_>,
    l: &mut Lexer<'_>,
    loc: &Loc,
    who: Option<PyExpr>,
    what: Option<What>,
    attributes: Option<Vec<String>>,
    temporary_attributes: Option<Vec<String>>,
    mut interact: bool,
) -> PResult<Option<Parsed>> {
    let Some(what) = what else {
        return Ok(None);
    };
    let mut with = None;
    let mut arguments = None;
    let mut identifier = None;
    loop {
        if l.keyword("nointeract") {
            interact = false;
        } else if l.keyword("with") {
            if with.is_some() {
                return Err(l.error_before("'with' is given twice."));
            }
            with = Some(require_simple(l, false)?);
        } else if l.keyword("id") {
            let n = l.name();
            identifier = Some(require(l, n, "name")?.to_string());
        } else {
            match parse_arguments(l)? {
                None => break,
                Some(a) => {
                    if arguments.is_some() {
                        return Err(l.error("Only one pair of brackets may come here."));
                    }
                    arguments = Some(a);
                }
            }
        }
    }
    let say = |p: &mut Parser<'_>, what: String| {
        p.push(
            loc,
            NodeKind::Say {
                who: who.clone(),
                what,
                with: with.clone(),
                attributes: attributes.clone(),
                temporary_attributes: temporary_attributes.clone(),
                interact,
                arguments: arguments.clone(),
                identifier: identifier.clone(),
            },
        )
    };
    match what {
        What::One(s) => Ok(Some(Parsed::One(say(p, s)))),
        What::Many(lines) => {
            if lines.len() > 1 && identifier.is_some() {
                return Err(l.error("Text in triple quotes is several lines, so it cannot have an 'id'."));
            }
            let mut rv = Vec::new();
            for s in lines {
                if s == "{clear}" {
                    rv.push(p.push(
                        loc,
                        NodeKind::User(Box::new(UserStatement {
                            name: vec!["nvl".into(), "clear".into()],
                            line: "nvl clear".into(),
                            block: RawBlock::default(),
                            parsed: Value::Dict(Vec::new()),
                            code_block: None,
                            atl: None,
                            translatable: false,
                            init_priority: 0,
                            inner: Vec::new(),
                            post: None,
                            label: None,
                        })),
                    ));
                } else {
                    rv.push(say(p, s));
                }
            }
            Ok(Some(Parsed::Many(rv)))
        }
    }
}

fn say_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let state = l.checkpoint();
    let nodes = p.ast.nodes.len();
    let what = what_string(l);
    let rv = finish_say(p, l, &loc, None, what, None, None, true)?;
    if let Some(rv) = rv {
        if l.eol() {
            l.expect_noblock("say statement")?;
            l.advance();
            return Ok(rv);
        }
    }
    l.revert(state);
    p.ast.nodes.truncate(nodes);

    let who = l.say_expression()?;
    let attributes = say_attributes(l);
    let temporary = if l.match_str("@") { say_attributes(l) } else { None };
    let what = what_string(l);
    if who.is_some() && what.is_some() {
        let rv = finish_say(p, l, &loc, who, what, attributes, temporary, true)?.unwrap();
        l.expect_eol()?;
        l.expect_noblock("say statement")?;
        l.advance();
        return Ok(rv);
    }
    Err(help::no_statement(l, p.registry))
}

/// A condition. One that sets a value is told, and read all the same.
pub(crate) fn read_condition(p: &mut Parser<'_>, l: &mut Lexer<'_>) -> PResult<PyExpr> {
    let e = l.python_expression()?;
    if let Some(at) = help::sets(&e.text) {
        let mut d = l.error("'=' sets a value. To compare two values, use '=='.");
        let at = e.span.start as usize + at;
        d.span = Span::new(at, at + 1);
        d.fixes.push(Fix::new("Change to '=='", d.span, "=="));
        p.diagnostics.push(d);
    }
    Ok(e)
}

fn if_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let mut entries = Vec::new();
    let condition = read_condition(p, l)?;
    require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("if statement")?;
    entries.push((Some(condition), p.parse_sub_block(l, false)));
    l.advance();
    while l.keyword("elif") {
        let condition = read_condition(p, l)?;
        require_str(l, ":")?;
        l.expect_eol()?;
        l.expect_block("elif clause")?;
        entries.push((Some(condition), p.parse_sub_block(l, false)));
        l.advance();
    }
    if l.keyword("else") {
        require_str(l, ":")?;
        l.expect_eol()?;
        l.expect_block("else clause")?;
        entries.push((None, p.parse_sub_block(l, false)));
        l.advance();
    }
    Ok(Parsed::One(p.push(&loc, NodeKind::If { entries })))
}

/// `IF` picks a block while parsing, by running Python. Parsing never
/// runs Python here.
fn big_if_statement(_p: &mut Parser<'_>, l: &mut Lexer<'_>, _loc: Loc) -> PResult<Parsed> {
    Err(l.error("IF runs Python while the script is read, which Renkatsu does not do. Use if."))
}

fn while_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let condition = read_condition(p, l)?;
    require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("while statement")?;
    let block = p.parse_sub_block(l, false);
    l.advance();
    Ok(Parsed::One(p.push(&loc, NodeKind::While { condition, block })))
}

fn pass_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    l.expect_noblock("pass statement")?;
    l.expect_eol()?;
    l.advance();
    Ok(Parsed::One(p.push(&loc, NodeKind::Pass)))
}

fn menu_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    l.expect_block("menu statement")?;
    let label = l.label_name_declare();
    if let Some(label) = &label {
        l.set_global_label(label);
    }
    let arguments = parse_arguments(l)?;
    require_str(l, ":")?;
    l.expect_eol()?;
    let menu = parse_menu(p, l, &loc, arguments)?;
    l.advance();
    Ok(p.labelled(&loc, label, menu))
}

fn parse_menu(
    p: &mut Parser<'_>,
    stmtl: &mut Lexer<'_>,
    loc: &Loc,
    arguments: Option<Arguments>,
) -> PResult<Vec<NodeId>> {
    let mut l = stmtl.subblock_lexer(false);
    let mut has_choice = false;
    let mut say_ast: Option<NodeId> = None;
    let mut has_caption = false;
    let mut with = None;
    let mut set = None;
    let mut items = Vec::new();

    while l.advance() {
        if l.keyword("with") {
            with = Some(require_simple(&mut l, false)?);
            l.expect_eol()?;
            l.expect_noblock("with clause")?;
            continue;
        }
        if l.keyword("set") {
            set = Some(require_simple(&mut l, false)?);
            l.expect_eol()?;
            l.expect_noblock("set menuitem")?;
            continue;
        }

        let state = l.checkpoint();
        let nodes = p.ast.nodes.len();
        let who = l.simple_expression(false, true, false)?;
        let attributes = say_attributes(&mut l);
        let temporary = if l.match_str("@") { say_attributes(&mut l) } else { None };
        let what = what_string(&mut l);
        if who.is_some() && what.is_some() {
            if has_caption {
                return Err(l.error("A menu has either a caption or a line someone says, not both."));
            }
            if say_ast.is_some() {
                return Err(l.error("Only one line may be said in a menu."));
            }
            let say_loc = Parser::loc(&l);
            let said = finish_say(p, &mut l, &say_loc, who, what, attributes, temporary, false)?.unwrap();
            say_ast = match said {
                Parsed::One(id) => Some(id),
                Parsed::Many(v) if v.len() == 1 => Some(v[0]),
                Parsed::Many(_) => return Err(l.error("Text in triple quotes cannot be used in a menu.")),
            };
            l.expect_eol()?;
            l.expect_noblock("say menuitem")?;
            continue;
        }
        l.revert(state);
        p.ast.nodes.truncate(nodes);

        let label = l.string();
        let label = match label {
            Some(s) => s,
            None => return Err(l.missing("A choice in quotes")),
        };
        if l.eol() {
            if l.has_block() {
                let mut d = help::colon(&l);
                d.message = "This choice has lines under it, so it needs a colon at its end.".into();
                return Err(d);
            }
            if !label.is_empty() && say_ast.is_some() {
                return Err(l.error("A menu has either a caption or a line someone says, not both."));
            }
            if !label.is_empty() {
                has_caption = true;
            }
            items.push(MenuItem {
                label,
                condition: None,
                block: None,
                arguments: None,
            });
            continue;
        }
        has_choice = true;
        let item_arguments = parse_arguments(&mut l)?;
        let condition = if l.keyword("if") {
            Some(read_condition(p, &mut l)?)
        } else {
            None
        };
        require_str(&mut l, ":")?;
        l.expect_eol()?;
        l.expect_block("choice menuitem")?;
        let block = p.parse_sub_block(&l, false);
        items.push(MenuItem {
            label,
            condition,
            block: Some(block),
            arguments: item_arguments,
        });
    }

    if !has_choice {
        return Err(stmtl.error("This menu has no choices. A choice is text in quotes with a colon after it."));
    }
    let mut rv = Vec::new();
    if let Some(s) = say_ast {
        rv.push(s);
    }
    let has_caption = say_ast.is_some() || has_caption;
    rv.push(p.push(
        loc,
        NodeKind::Menu {
            items,
            set,
            with,
            has_caption,
            arguments,
        },
    ));
    for (i, id) in rv.iter().enumerate() {
        p.ast.get_mut(*id).rollback = if i == 0 { Rollback::Force } else { Rollback::Normal };
    }
    Ok(rv)
}

fn return_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    l.expect_noblock("return statement")?;
    let rest = l.rest();
    let expr = (!rest.text.is_empty()).then_some(rest);
    l.expect_eol()?;
    l.advance();
    Ok(Parsed::One(p.push(&loc, NodeKind::Return { expr })))
}

/// The target of `jump` or `call`: a label name, or `expression` and
/// Python.
fn jump_target(l: &mut Lexer<'_>) -> PResult<(String, Option<PyExpr>)> {
    if l.keyword("expression") {
        let e = require_simple(l, false)?;
        Ok((e.text.clone(), Some(e)))
    } else {
        let n = l.label_name();
        Ok((require(l, n, "label_name")?, None))
    }
}

fn jump_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    l.expect_noblock("jump statement")?;
    let (target, expression) = jump_target(l)?;
    l.expect_eol()?;
    l.advance();
    let global_label = if expression.is_some() {
        l.global_label.clone().unwrap_or_default()
    } else {
        String::new()
    };
    Ok(Parsed::One(p.push(
        &loc,
        NodeKind::Jump {
            target,
            expression,
            global_label,
        },
    )))
}

fn call_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    l.expect_noblock("call statement")?;
    let (target, expression) = jump_target(l)?;
    l.keyword("pass");
    let arguments = parse_arguments(l)?;
    let global_label = if expression.is_some() {
        l.global_label.clone().unwrap_or_default()
    } else {
        String::new()
    };
    let mut rv = vec![p.push(
        &loc,
        NodeKind::Call {
            target,
            expression,
            arguments,
            global_label,
        },
    )];
    if l.keyword("from") {
        let n = l.label_name_declare();
        let name = require(l, n, "label_name_declare")?;
        rv.push(p.push(
            &loc,
            NodeKind::Label {
                name,
                block: Vec::new(),
                parameters: None,
                hide: false,
            },
        ));
    }
    rv.push(p.push(&loc, NodeKind::Pass));
    l.expect_eol()?;
    l.advance();
    Ok(Parsed::Many(rv))
}

/// The block under the line, as ATL.
fn atl_block(p: &mut Parser<'_>, l: &Lexer<'_>, loc: &Loc) -> PResult<Arc<Atl>> {
    crate::atl::parse(l, loc, &mut p.diagnostics).map(Arc::new)
}

/// The ATL block after a `:`, or no block.
fn atl_after_colon(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: &Loc, stmt: &str) -> PResult<Option<Arc<Atl>>> {
    if l.match_str(":") {
        l.expect_block(stmt)?;
        Ok(Some(atl_block(p, l, loc)?))
    } else {
        l.expect_noblock(stmt)?;
        Ok(None)
    }
}

fn set_atl(p: &mut Parser<'_>, id: NodeId, atl: Option<Arc<Atl>>) {
    match &mut p.ast.get_mut(id).kind {
        NodeKind::Scene { atl: a, .. } | NodeKind::Show { atl: a, .. } => *a = atl,
        _ => unreachable!(),
    }
}

fn scene_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let mut layer = None;
    if l.keyword("onlayer") {
        let c = l.image_name_component();
        layer = Some(require(l, c, "image_name_component")?.to_string());
        l.expect_eol()?;
    }
    if layer.is_some() || l.eol() {
        l.advance();
        return Ok(Parsed::One(p.push(
            &loc,
            NodeKind::Scene {
                imspec: None,
                layer,
                atl: None,
            },
        )));
    }
    let imspec = parse_image_specifier(l)?;
    let layer = imspec.layer.clone();
    let stmt = p.push(
        &loc,
        NodeKind::Scene {
            imspec: Some(imspec),
            layer,
            atl: None,
        },
    );
    let rv = parse_with(p, l, stmt)?;
    let atl = atl_after_colon(p, l, &loc, "scene statement")?;
    set_atl(p, stmt, atl);
    l.expect_eol()?;
    l.advance();
    Ok(rv)
}

fn show_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let imspec = parse_image_specifier(l)?;
    let stmt = p.push(&loc, NodeKind::Show { imspec, atl: None });
    let rv = parse_with(p, l, stmt)?;
    let atl = atl_after_colon(p, l, &loc, "show statement")?;
    set_atl(p, stmt, atl);
    l.expect_eol()?;
    l.advance();
    Ok(rv)
}

fn layer_at_atl(
    p: &mut Parser<'_>,
    l: &mut Lexer<'_>,
    loc: &Loc,
    stmt: &str,
) -> PResult<(Vec<PyExpr>, Option<Arc<Atl>>)> {
    let at_list = if l.keyword("at") {
        parse_simple_expression_list(l, false)?
    } else {
        Vec::new()
    };
    let atl = atl_after_colon(p, l, loc, stmt)?;
    l.expect_eol()?;
    l.advance();
    Ok((at_list, atl))
}

fn show_layer_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let c = l.image_name_component();
    let layer = require(l, c, "image_name_component")?.to_string();
    let (at_list, atl) = layer_at_atl(p, l, &loc, "show layer statement")?;
    Ok(Parsed::One(p.push(&loc, NodeKind::ShowLayer { layer, at_list, atl })))
}

fn camera_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let layer = l.image_name_component().unwrap_or("master").to_string();
    let (at_list, atl) = layer_at_atl(p, l, &loc, "camera statement")?;
    Ok(Parsed::One(p.push(&loc, NodeKind::Camera { layer, at_list, atl })))
}

fn hide_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let imspec = parse_image_specifier(l)?;
    let node = p.push(&loc, NodeKind::Hide { imspec });
    let rv = parse_with(p, l, node)?;
    l.expect_eol()?;
    l.expect_noblock("hide statement")?;
    l.advance();
    Ok(rv)
}

fn with_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let expr = require_simple(l, false)?;
    l.expect_eol()?;
    l.expect_noblock("with statement")?;
    l.advance();
    Ok(Parsed::One(p.push(
        &loc,
        NodeKind::With {
            expr: Some(expr),
            paired: None,
        },
    )))
}

fn image_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let name = parse_image_name(l, false, true)?;
    let (expr, atl) = if l.match_str(":") {
        l.expect_eol()?;
        l.expect_block("image statement")?;
        (None, Some(atl_block(p, l, &loc)?))
    } else {
        require_str(l, "=")?;
        let expr = l.rest();
        if expr.text.is_empty() {
            return Err(l.missing("A value"));
        }
        l.expect_noblock("image statement")?;
        (Some(expr), None)
    };
    let node = p.push(&loc, NodeKind::Image { name, expr, atl });
    let rv = p.init_wrap(l, &loc, node, 500);
    l.advance();
    Ok(Parsed::One(rv))
}

fn priority(l: &mut Lexer<'_>) -> i32 {
    l.integer().and_then(|p| p.parse().ok()).unwrap_or(0)
}

/// `store.a.b` and `name` in `define store.a.b.name`.
fn store_and_name(l: &mut Lexer<'_>, first_is_name: bool) -> PResult<(String, String)> {
    let mut store = String::from("store");
    let first = if first_is_name { l.name() } else { l.word() };
    let mut name = require(l, first, if first_is_name { "name" } else { "word" })?.to_string();
    while l.match_str(".") {
        store = format!("{store}.{name}");
        let w = l.word();
        name = require(l, w, "word")?.to_string();
    }
    Ok((store, name))
}

fn define_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let priority = priority(l);
    let (store, name) = store_and_name(l, false)?;
    let index = if l.match_str("[") {
        let e = l.delimited_python("]")?;
        require_str(l, "]")?;
        Some(e)
    } else {
        None
    };
    let operator = if l.match_str("+=") {
        "+="
    } else if l.match_str("|=") {
        "|="
    } else {
        require_str(l, "=")?;
        "="
    };
    let expr = l.rest();
    if expr.text.is_empty() {
        return Err(l.missing("A value"));
    }
    l.expect_noblock("define statement")?;
    let node = p.push(
        &loc,
        NodeKind::Define {
            store,
            name,
            index,
            operator: operator.into(),
            expr,
        },
    );
    let rv = p.init_wrap(l, &loc, node, priority);
    l.advance();
    Ok(Parsed::One(rv))
}

fn default_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let priority = priority(l);
    let (store, name) = store_and_name(l, false)?;
    require_str(l, "=")?;
    let expr = l.rest();
    if expr.text.is_empty() {
        return Err(l.missing("A value"));
    }
    l.expect_noblock("default statement")?;
    let node = p.push(&loc, NodeKind::Default { store, name, expr });
    let rv = p.init_wrap(l, &loc, node, priority);
    l.advance();
    Ok(Parsed::One(rv))
}

fn transform_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let priority = priority(l);
    let (store, name) = store_and_name(l, true)?;
    let parameters = parse_parameters(l)?;
    if let Some(sig) = &parameters {
        for param in &sig.parameters {
            let n = &param.name;
            match param.kind {
                ParamKind::VarPositional => return Err(l.error(format!("A transform cannot take '*{n}'."))),
                ParamKind::VarKeyword => return Err(l.error(format!("A transform cannot take '**{n}'."))),
                ParamKind::KeywordOnly if param.default.is_none() => {
                    return Err(l.error(format!("'{n}' needs a default value here.")))
                }
                _ => {}
            }
        }
    }
    require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("transform statement")?;
    let atl = atl_block(p, l, &loc)?;
    let node = p.push(
        &loc,
        NodeKind::Transform {
            store,
            name,
            atl,
            parameters,
        },
    );
    let rv = p.init_wrap(l, &loc, node, priority);
    l.advance();
    Ok(Parsed::One(rv))
}

fn one_line_python(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let source = l.rest_statement();
    if source.is_empty() {
        return Err(l.missing("A line of Python"));
    }
    l.expect_noblock("one-line python statement")?;
    l.advance();
    let code = PyCode {
        source,
        file: loc.file.clone(),
        line: loc.line,
    };
    Ok(Parsed::One(p.push(
        &loc,
        NodeKind::Python {
            code,
            hide: false,
            store: "store".into(),
        },
    )))
}

fn python_node(l: &mut Lexer<'_>, loc: &Loc) -> PResult<NodeKind> {
    let early = l.keyword("early");
    let hide = l.keyword("hide");
    let store = if l.keyword("in") {
        let n = l.dotted_name()?;
        format!("store.{}", require(l, n, "dotted_name")?)
    } else {
        "store".into()
    };
    require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("python block")?;
    let code = PyCode {
        source: l.python_block(),
        file: loc.file.clone(),
        line: loc.line,
    };
    l.advance();
    Ok(if early {
        NodeKind::EarlyPython { code, hide, store }
    } else {
        NodeKind::Python { code, hide, store }
    })
}

fn python_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let kind = python_node(l, &loc)?;
    Ok(Parsed::One(p.push(&loc, kind)))
}

fn label_node(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: &Loc, init: bool) -> PResult<NodeId> {
    let n = l.label_name_declare();
    let name = require(l, n, "label_name_declare")?;
    l.set_global_label(&name);
    let parameters = parse_parameters(l)?;
    let hide = l.keyword("hide");
    require_str(l, ":")?;
    l.expect_eol()?;
    let block = p.parse_sub_block(l, init);
    l.advance();
    Ok(p.push(
        loc,
        NodeKind::Label {
            name,
            block,
            parameters,
            hide,
        },
    ))
}

fn label_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    Ok(Parsed::One(label_node(p, l, &loc, false)?))
}

fn init_label_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    Ok(Parsed::One(label_node(p, l, &loc, true)?))
}

fn init_offset_statement(_p: &mut Parser<'_>, l: &mut Lexer<'_>, _loc: Loc) -> PResult<Parsed> {
    require_str(l, "=")?;
    let i = l.integer();
    let offset = require(l, i, "integer")?.parse().unwrap_or(0);
    l.expect_eol()?;
    l.expect_noblock("init offset statement")?;
    l.advance();
    l.init_offset = offset;
    Ok(Parsed::Many(Vec::new()))
}

fn init_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let priority = priority(l);
    let block = if l.match_str(":") {
        l.expect_eol()?;
        l.expect_block("init statement")?;
        let block = p.parse_sub_block(l, true);
        l.advance();
        block
    } else {
        let old_init = l.init;
        l.init = true;
        let checkpoint = l.checkpoint();
        let stmt = p.parse_statement(l);
        l.init = old_init;
        match stmt? {
            Parsed::One(id) => vec![id],
            Parsed::Many(_) => {
                l.revert(checkpoint);
                return Err(l.error("'init' needs a statement after it, or lines under it."));
            }
        }
    };
    let priority = priority + l.init_offset;
    Ok(Parsed::One(p.push(&loc, NodeKind::Init { priority, block })))
}

fn rpy_monologue_statement(_p: &mut Parser<'_>, l: &mut Lexer<'_>, _loc: Loc) -> PResult<Parsed> {
    l.monologue_delimiter = if l.keyword("double") {
        "\n\n".into()
    } else if l.keyword("single") {
        "\n".into()
    } else if l.keyword("none") {
        String::new()
    } else {
        return Err(l.error("'none', 'single' or 'double' is expected here."));
    };
    l.expect_eol()?;
    l.expect_noblock("rpy monologue")?;
    l.advance();
    Ok(Parsed::Many(Vec::new()))
}

fn screen_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    if let Some(v) = l.integer() {
        let v: i64 = v.parse().unwrap_or(-1);
        if !(0..=2).contains(&v) {
            return Err(l.error("Only version 1 of the screen language is known."));
        }
    }
    let w = l.word();
    let name = require(l, w, "word")?.to_string();
    let parameters = parse_parameters(l)?;
    let body = Box::new(crate::screen::parse_body(l)?);
    l.advance();
    let node = p.push(&loc, NodeKind::Screen { name, parameters, body });
    Ok(Parsed::One(p.init_wrap(l, &loc, node, -500)))
}

fn testcase_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let n = l.name();
    let name = require(l, n, "name")?.to_string();
    require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("testcase statement")?;
    let block = RawBlock {
        lines: l.subblock().to_vec(),
    };
    l.advance();
    let node = p.push(&loc, NodeKind::Testcase { name, block });
    Ok(Parsed::One(p.init_wrap(l, &loc, node, 500)))
}

fn translate_strings(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: &Loc, language: Option<String>) -> PResult<Parsed> {
    require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("translate strings statement")?;
    let mut ll = l.subblock_lexer(false);
    let mut block = Vec::new();
    let mut old: Option<(PyExpr, Loc)> = None;
    while ll.advance() {
        if ll.keyword("old") {
            if old.is_some() {
                return Err(ll.error("The 'old' text above has no 'new' one."));
            }
            let at = Parser::loc(&ll);
            let s = ll.rest();
            if s.text.is_empty() {
                return Err(ll.missing("Text in quotes"));
            }
            old = Some((s, at));
        } else if ll.keyword("new") {
            let Some((old_text, old_loc)) = old.take() else {
                return Err(ll.error("A 'new' text needs an 'old' one above it."));
            };
            let new_line = ll.number();
            let new = ll.rest();
            if new.text.is_empty() {
                return Err(ll.missing("Text in quotes"));
            }
            block.push(p.push(
                &old_loc,
                NodeKind::TranslateString {
                    language: language.clone(),
                    old: old_text,
                    new,
                    new_line,
                },
            ));
        } else {
            return Err(ll.error("Only 'old' and 'new' may come here."));
        }
    }
    if old.is_some() {
        return Err(ll.error("The last 'old' text has no 'new' one."));
    }
    l.advance();
    if l.init {
        return Ok(Parsed::Many(block));
    }
    Ok(Parsed::One(p.push(
        loc,
        NodeKind::Init {
            priority: l.init_offset,
            block,
        },
    )))
}

fn translate_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let n = l.name();
    let language = require(l, n, "name")?;
    let language = (language != "None").then(|| language.to_string());
    let h = l.hash();
    let identifier = require(l, h, "hash")?.to_string();
    match identifier.as_str() {
        "strings" => return translate_strings(p, l, &loc, language),
        "python" | "style" => {
            let old_init = l.init;
            l.init = true;
            let r = if identifier == "python" {
                python_statement(p, l, loc.clone())
            } else {
                style_statement(p, l, loc.clone())
            };
            l.init = old_init;
            let block = r?.into_vec();
            let early = identifier == "python";
            return Ok(Parsed::Many(vec![
                p.push(&loc, NodeKind::TranslateBlock { language, block, early })
            ]));
        }
        _ => {}
    }
    require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("translate statement")?;
    let block = p.parse_sub_block(l, false);
    l.advance();
    let t = p.push(
        &loc,
        NodeKind::Translate {
            identifier,
            language,
            block,
        },
    );
    let end = p.push(&loc, NodeKind::EndTranslate);
    Ok(Parsed::Many(vec![t, end]))
}

#[derive(Default)]
struct StyleClauses {
    parent: Option<String>,
    clear: bool,
    take: Option<String>,
    delattr: Vec<String>,
    variant: Option<PyExpr>,
    properties: Vec<(String, PyExpr)>,
}

/// One clause of a style statement. Ren'Py also checks property names
/// against its list of style properties; that comes with the styles.
fn style_clause(l: &mut Lexer<'_>, s: &mut StyleClauses) -> PResult<bool> {
    if l.keyword("is") {
        if s.parent.is_some() {
            return Err(l.error_before("'parent' is given twice."));
        }
        let w = l.word();
        s.parent = Some(require(l, w, "word")?.to_string());
    } else if l.keyword("clear") {
        s.clear = true;
    } else if l.keyword("take") {
        if s.take.is_some() {
            return Err(l.error_before("'take' is given twice."));
        }
        let n = l.name();
        s.take = Some(require(l, n, "name")?.to_string());
    } else if l.keyword("del") {
        let n = l.name();
        s.delattr.push(require(l, n, "name")?.to_string());
    } else if l.keyword("variant") {
        if s.variant.is_some() {
            return Err(l.error_before("'variant' is given twice."));
        }
        s.variant = Some(require_simple(l, false)?);
    } else if let Some(prop) = l.name() {
        if s.properties.iter().any(|(k, _)| k == prop) {
            return Err(l.error_before(format!("'{prop}' is given twice.")));
        }
        let value = require_simple(l, false)?;
        s.properties.push((prop.to_string(), value));
    } else {
        return Ok(false);
    }
    Ok(true)
}

fn style_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let w = l.word();
    let name = require(l, w, "word")?.to_string();
    let mut s = StyleClauses::default();
    while style_clause(l, &mut s)? {}
    if !l.match_str(":") {
        l.expect_noblock("style statement")?;
        l.expect_eol()?;
    } else {
        l.expect_block("style statement")?;
        l.expect_eol()?;
        let mut ll = l.subblock_lexer(false);
        while ll.advance() {
            while style_clause(&mut ll, &mut s)? {}
            ll.expect_eol()?;
        }
    }
    let node = p.push(
        &loc,
        NodeKind::Style {
            name,
            parent: s.parent,
            clear: s.clear,
            take: s.take,
            delattr: s.delattr,
            variant: s.variant,
            properties: s.properties,
        },
    );
    let rv = p.init_wrap(l, &loc, node, 0);
    l.advance();
    Ok(Parsed::One(rv))
}

fn rpy_python_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let mut rv = Vec::new();
    while rv.is_empty() || l.match_str(",") {
        let feature = if l.match_str("3") {
            "3".to_string()
        } else {
            let w = l.word();
            require(l, w, "__future__ name")?.to_string()
        };
        rv.push(p.push(&loc, NodeKind::Rpy { feature }));
    }
    l.expect_eol()?;
    l.expect_noblock("rpy statement")?;
    l.advance();
    Ok(Parsed::Many(rv))
}

/// Adds the statements built into Ren'Py's parser.
pub(crate) fn add_builtins(r: &mut Registry) {
    r.add_builtin("", say_statement);
    r.add_builtin("if", if_statement);
    r.add_builtin("IF", big_if_statement);
    r.add_builtin("while", while_statement);
    r.add_builtin("pass", pass_statement);
    r.add_builtin("menu", menu_statement);
    r.add_builtin("return", return_statement);
    r.add_builtin("jump", jump_statement);
    r.add_builtin("call", call_statement);
    r.add_builtin("scene", scene_statement);
    r.add_builtin("show", show_statement);
    r.add_builtin("show layer", show_layer_statement);
    r.add_builtin("camera", camera_statement);
    r.add_builtin("hide", hide_statement);
    r.add_builtin("with", with_statement);
    r.add_builtin("image", image_statement);
    r.add_builtin("define", define_statement);
    r.add_builtin("default", default_statement);
    r.add_builtin("transform", transform_statement);
    r.add_builtin("$", one_line_python);
    r.add_builtin("python", python_statement);
    r.add_builtin("label", label_statement);
    r.add_builtin("init offset", init_offset_statement);
    r.add_builtin("init label", init_label_statement);
    r.add_builtin("init", init_statement);
    r.add_builtin("rpy monologue", rpy_monologue_statement);
    r.add_builtin("screen", screen_statement);
    r.add_builtin("testcase", testcase_statement);
    r.add_builtin("translate", translate_statement);
    r.add_builtin("style", style_statement);
    r.add_builtin("rpy python", rpy_python_statement);
}
