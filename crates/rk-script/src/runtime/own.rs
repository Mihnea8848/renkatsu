// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Runs the statements a project adds (own.rs finds them).
//!
//! When the story starts, once the `python early` blocks and the Python
//! files that add statements have run, the project's `parse` functions read
//! their lines. What they read as script (`renpy_block`) becomes part of
//! the script then, with its labels. After that the statements run like any
//! other, through python/_rk_statements.py.

use pyo3::types::PyModule;

use super::*;
use crate::ast::{Ast, OwnPlace};
use crate::lexer::Lexer;
use crate::parser::Parser;
use crate::statements::BlockKind;
use crate::{Diagnostic, Line};

/// What the Lexers in Python read from while the lines are read.
struct Reading {
    ast: Ast,
    registry: Registry,
    /// The lines handed out, by their number.
    lines: Vec<HeldLine>,
    /// Errors made, by their number, and those of them that count.
    made: Vec<Diagnostic>,
    told: Vec<Diagnostic>,
    /// What was read as script.
    inner: Vec<Vec<NodeId>>,
}

struct HeldLine {
    file: Arc<str>,
    line: Line,
    place: OwnPlace,
    init_offset: i32,
}

impl HeldLine {
    fn lexer(&self) -> Lexer<'_> {
        self.lexer_over(std::slice::from_ref(&self.line))
    }

    fn lexer_over<'a>(&self, block: &'a [Line]) -> Lexer<'a> {
        let mut l = Lexer::new(self.file.clone(), block);
        l.init = self.place.init;
        l.init_offset = self.init_offset;
        l.global_label = self.place.within.clone();
        l
    }
}

thread_local! {
    static READING: RefCell<Option<Reading>> = const { RefCell::new(None) };
}

fn reading<R>(f: impl FnOnce(&mut Reading) -> PyResult<R>) -> PyResult<R> {
    READING.with_borrow_mut(|r| match r {
        Some(r) => f(r),
        None => Err(pyo3::exceptions::PyRuntimeError::new_err(
            "A statement's Lexer works only in its parse function.",
        )),
    })
}

/// Python counts a text's characters, the lexer its bytes.
fn to_bytes(text: &str, chars: usize) -> usize {
    text.char_indices().nth(chars).map_or(text.len(), |(i, _)| i)
}

fn to_chars(text: &str, bytes: usize) -> usize {
    text[..bytes].chars().count()
}

/// Keeps an error, and gives what Python's ParseError is made of.
fn keep(r: &mut Reading, d: Diagnostic) -> (String, usize) {
    r.made.push(d);
    let index = r.made.len() - 1;
    (r.made[index].message.clone(), index)
}

fn own_lex<'py>(py: Python<'py>, args: &Bound<'py, PyTuple>) -> PyResult<Bound<'py, PyAny>> {
    let (handle, pos, what, flags): (usize, usize, String, Bound<'py, PyTuple>) = args.extract()?;
    let word = || flags.get_item(0)?.extract::<String>();
    let flag = |i: usize| flags.get_item(i)?.is_truthy();
    reading(|r| {
        let held = &r.lines[handle];
        let mut l = held.lexer();
        l.advance();
        let text = l.text();
        l.set_pos(to_bytes(text, pos));
        // Where an expression that was read is.
        let start = |l: &mut Lexer<'_>| {
            let mut l = l.clone();
            l.skip_whitespace();
            to_chars(text, l.pos())
        };
        let begins = start(&mut l);
        let none = || py.None().into_bound(py);
        let texts = |t: Option<&str>| t.map_or_else(none, |t| pyo3::types::PyString::new(py, t).into_any());
        let truth = |b: bool| pyo3::types::PyBool::new(py, b).to_owned().into_any();
        let expr = |e: Option<PyExpr>| match e {
            Some(e) => Ok((e.text, begins).into_pyobject(py)?.into_any()),
            None => Ok::<_, PyErr>(none()),
        };
        let done = |()| none();
        let value = match what.as_str() {
            "skip_whitespace" => {
                l.skip_whitespace();
                Ok(none())
            }
            "keyword" => Ok(truth(l.keyword(&word()?))),
            "eol" => Ok(truth(l.eol())),
            "expect_eol" => l.expect_eol().map(done),
            "expect_noblock" => l.expect_noblock(&word()?).map(done),
            "expect_block" => l.expect_block(&word()?).map(done),
            "string" => Ok(texts(l.string().as_deref())),
            "integer" => Ok(texts(l.integer())),
            "float" => Ok(texts(l.float())),
            "hash" => Ok(texts(l.hash())),
            "word" => Ok(texts(l.word())),
            "name" => Ok(texts(l.name())),
            "dotted_name" => l.dotted_name().map(|n| texts(n.as_deref())),
            "image_name_component" => Ok(texts(l.image_name_component())),
            "label_name" => Ok(texts(l.label_name().as_deref())),
            "python_string" => l.python_string().map(truth),
            "parenthesised_python" => l.parenthesised_python().map(truth),
            "delimited_python" => match l.delimited_python(&word()?) {
                Ok(e) => Ok(expr(Some(e))?),
                Err(e) => Err(e),
            },
            "python_expression" => match l.python_expression() {
                Ok(e) => Ok(expr(Some(e))?),
                Err(e) => Err(e),
            },
            "simple_expression" => match l.simple_expression(flag(0)?, flag(1)?, flag(2)?) {
                Ok(e) => Ok(expr(e)?),
                Err(e) => Err(e),
            },
            "rest" => Ok(expr(Some(l.rest()))?),
            "arguments" => match crate::parser::parse_arguments(&mut l) {
                Ok(None) => Ok(none()),
                Ok(Some(a)) => {
                    let all: Vec<(Option<&str>, &str)> = a
                        .arguments
                        .iter()
                        .map(|(name, e)| (name.as_deref(), e.text.as_str()))
                        .collect();
                    let starred: Vec<usize> = a.starred.to_vec();
                    let double: Vec<usize> = a.doublestarred.to_vec();
                    let source = arguments_expr(&a, "", 1).text;
                    Ok((all, starred, double, source).into_pyobject(py)?.into_any())
                }
                Err(e) => Err(e),
            },
            "python_block" => Ok(texts(Some(&l.python_block()))),
            _ => return Err(pyo3::exceptions::PyValueError::new_err(what)),
        };
        let pos = to_chars(text, l.pos());
        match value {
            Ok(value) => Ok((pos, value, none()).into_pyobject(py)?.into_any()),
            Err(d) => Ok((pos, none(), keep(r, d)).into_pyobject(py)?.into_any()),
        }
    })
}

/// Reads script inside a statement.
fn read_script(r: &mut Reading, l: &mut Lexer<'_>, block: bool) -> Result<Vec<NodeId>, Diagnostic> {
    let mut parser = Parser {
        registry: &r.registry,
        ast: &mut r.ast,
        diagnostics: Vec::new(),
    };
    let read = match block {
        true => Ok(parser.parse_block(l)),
        false => {
            // The lexer is at its place on the line.
            parser.parse_statement(l).map(|p| p.into_vec())
        }
    };
    let told = parser.diagnostics;
    r.told.extend(told);
    read
}

pub(super) fn add_functions(module: &Bound<'_, PyModule>) -> PyResult<()> {
    macro_rules! function {
        ($name:literal, |$py:ident, $args:ident| $body:expr) => {
            module.add(
                $name.to_str().unwrap(),
                PyCFunction::new_closure(
                    module.py(),
                    Some($name),
                    None,
                    |args: &Bound<'_, PyTuple>, _| -> PyResult<Py<PyAny>> {
                        let ($py, $args) = (args.py(), args);
                        $body
                    },
                )?,
            )?
        };
    }
    function!(c"own_lex", |py, args| Ok(own_lex(py, args)?.unbind()));
    // A line: its file, number, column and text.
    function!(c"own_line", |py, args| {
        let handle: usize = args.get_item(0)?.extract()?;
        reading(|r| {
            let held = &r.lines[handle];
            let line = &held.line;
            Ok((&*held.file, line.number, line.indent, line.text())
                .into_pyobject(py)?
                .into_any()
                .unbind())
        })
    });
    // The lines under a line.
    function!(c"own_block", |py, args| {
        let handle: usize = args.get_item(0)?.extract()?;
        reading(|r| {
            let first = r.lines.len();
            let held = &r.lines[handle];
            let new: Vec<HeldLine> = held
                .line
                .block
                .iter()
                .map(|line| HeldLine {
                    file: held.file.clone(),
                    line: line.clone(),
                    place: held.place.clone(),
                    init_offset: held.init_offset,
                })
                .collect();
            r.lines.extend(new);
            let handles: Vec<usize> = (first..r.lines.len()).collect();
            Ok(handles.into_pyobject(py)?.into_any().unbind())
        })
    });
    // Makes an error, and gives its number.
    function!(c"own_error", |py, args| {
        let (handle, pos, message): (usize, usize, String) = args.extract()?;
        reading(|r| {
            let mut l = r.lines[handle].lexer();
            l.advance();
            l.set_pos(to_bytes(l.text(), pos));
            let d = l.error(message);
            Ok(keep(r, d).1.into_pyobject(py)?.into_any().unbind())
        })
    });
    function!(c"own_tell", |py, args| {
        let index: usize = args.get_item(0)?.extract()?;
        reading(|r| {
            r.told.push(r.made[index].clone());
            Ok(py.None())
        })
    });
    // The rest of a line as a statement: its number, or an error.
    function!(c"own_statement", |py, args| {
        let (handle, pos): (usize, usize) = args.extract()?;
        reading(|r| {
            let held = &r.lines[handle];
            let line = [held.line.clone()];
            let mut l = held.lexer_over(&line);
            l.advance();
            l.set_pos(to_bytes(line[0].text(), pos));
            let given = match read_script(r, &mut l, false) {
                Ok(read) => {
                    r.inner.push(read);
                    (Some(r.inner.len() - 1), None)
                }
                Err(d) => (None, Some(keep(r, d))),
            };
            Ok(given.into_pyobject(py)?.into_any().unbind())
        })
    });
    // Some lines as script: its number, or None when there is nothing.
    function!(c"own_statements", |py, args| {
        let (handles, empty): (Vec<usize>, bool) = args.extract()?;
        reading(|r| {
            let lines: Vec<Line> = handles.iter().map(|h| r.lines[*h].line.clone()).collect();
            let mut read = Vec::new();
            let before = r.told.len();
            if let Some(first) = handles.first() {
                let mut l = r.lines[*first].lexer_over(&lines);
                read = read_script(r, &mut l, true).unwrap_or_default();
            }
            // What could not be read is told already.
            if read.is_empty() && !empty && r.told.len() == before {
                return Ok(py.None());
            }
            r.inner.push(read);
            Ok((r.inner.len() - 1).into_pyobject(py)?.into_any().unbind())
        })
    });
    Ok(())
}

/// The kind of block as python/_rk_statements.py calls it.
fn kind(block: BlockKind) -> &'static str {
    match block {
        BlockKind::No => "no",
        BlockKind::Yes => "yes",
        BlockKind::Possible => "possible",
        BlockKind::Script => "script",
        BlockKind::ScriptPossible => "script-possible",
        BlockKind::Atl => "atl",
        BlockKind::AtlPossible => "atl-possible",
    }
}

/// The name a story imports one of the project's Python files by.
fn module_name(file: &str) -> String {
    let inside = file.split_once('/').map_or(file, |(_, inside)| inside);
    let name = inside.strip_suffix(".py").unwrap_or(inside);
    name.strip_suffix("/__init__").unwrap_or(name).replace('/', ".")
}

/// The line of a file that starts on `number`.
fn line_at(block: &[Line], number: u32) -> Option<&Line> {
    let at = block.partition_point(|l| l.number <= number).checked_sub(1)?;
    let line = &block[at];
    if line.number == number {
        return Some(line);
    }
    line_at(&line.block, number)
}

/// What `read` in python/_rk_statements.py tells of a statement: its label,
/// whether something runs after it and that one's label, whether it runs at
/// init time, its priority, and whether it has functions for init time.
type Told = (Option<String>, bool, Option<String>, bool, i32, bool);

/// A project's own statements, as they were read.
#[derive(Default)]
pub(super) struct Own {
    /// The first statement of each part read as script.
    inner: Vec<Option<NodeId>>,
    /// Those with functions for init time, with their priorities.
    early: Vec<(i32, NodeId)>,
    /// Where the one that runs goes on.
    pub(super) goes_on: Option<NodeId>,
}

impl Runner {
    fn statements(
        &self,
        name: &str,
        args: impl for<'a> FnOnce(Python<'a>) -> PyResult<Bound<'a, PyTuple>>,
    ) -> Result<(), PyError> {
        self.rt.with("", 0, |py| {
            py.import("_rk_statements")?.getattr(name)?.call1(args(py)?)?;
            Ok(())
        })
    }

    /// Tells Python which statements the project's code will add.
    pub(super) fn expect_own(&self) -> Result<(), PyError> {
        let own = self.script.own.iter();
        let known: Vec<(String, &str)> = own.map(|o| (o.name.clone(), kind(o.block))).collect();
        self.statements("begin", |py| PyTuple::new(py, [known]))
    }

    /// Reads the lines of the project's own statements. The first error in
    /// one stops the story.
    pub(super) fn read_own(&mut self) -> Result<(), PyError> {
        let script = self.script.clone();
        let mut files: Vec<&str> = script
            .own
            .iter()
            .map(|o| &*o.file)
            .filter(|f| f.ends_with(".py"))
            .collect();
        files.dedup();
        for file in files {
            self.rt.with(file, 1, |py| {
                py.import("importlib")?
                    .getattr("import_module")?
                    .call1((module_name(file),))?;
                Ok(())
            })?;
        }
        self.statements("close", |py| Ok(PyTuple::empty(py)))?;
        if script.own.is_empty() {
            return Ok(());
        }
        let mut script = (*script).clone();
        let is_own = |ast: &Ast, id: &NodeId| matches!(&ast.get(*id).kind, NodeKind::User(u) if matches!(u.parsed, Value::Own(_)));
        let mut left: std::collections::VecDeque<NodeId> = script.reading_order().into();
        left.retain(|id| is_own(&script.ast, id));
        READING.set(Some(Reading {
            ast: std::mem::take(&mut script.ast),
            registry: Registry::renkatsu().with_own(&script.own),
            lines: Vec::new(),
            made: Vec::new(),
            told: Vec::new(),
            inner: Vec::new(),
        }));
        let mut failed = Ok(());
        while let Some(id) = left.pop_front() {
            if let Err(e) = self.read_one(&script, id, &mut left, &is_own) {
                failed = Err(e);
                break;
            }
        }
        let Some(read) = READING.take() else { return failed };
        failed?;
        script.ast = read.ast;
        let mut told = read.told;
        if told.is_empty() {
            told = script.read_again();
        }
        told.sort_by(|a, b| (&a.file, a.line).cmp(&(&b.file, b.line)));
        if let Some(d) = told.first() {
            return Err(PyError::Failure(PyFailure {
                file: d.file.to_string(),
                line: d.line,
                message: d.message.clone(),
                traceback: String::new(),
            }));
        }
        self.own.inner = read.inner.iter().map(|b| b.first().copied()).collect();
        self.script = Arc::new(script);
        with_host(|h| h.script = self.script.clone()).ok();
        Ok(())
    }

    fn read_one(
        &mut self,
        script: &Script,
        id: NodeId,
        left: &mut std::collections::VecDeque<NodeId>,
        is_own: &impl Fn(&Ast, &NodeId) -> bool,
    ) -> Result<(), PyError> {
        let taken = reading(|r| {
            let node = r.ast.get(id);
            let NodeKind::User(user) = &node.kind else {
                return Ok(None);
            };
            let Value::Own(place) = &user.parsed else {
                return Ok(None);
            };
            let file = script.files.iter().find(|f| f.name == node.loc.file);
            let Some(line) = file.and_then(|f| line_at(&f.lines, node.loc.line)) else {
                return Ok(None);
            };
            let held = HeldLine {
                file: node.loc.file.clone(),
                line: line.clone(),
                place: place.clone(),
                init_offset: user.init_priority,
            };
            let taken = (user.name.join(" "), to_chars(line.text(), place.at), node.loc.clone());
            let under = (place.init, user.init_priority);
            r.lines.push(held);
            Ok(Some((taken, under, r.lines.len() - 1, r.inner.len())))
        });
        let Ok(Some(((name, at, loc), (init, offset), handle, before))) = taken else {
            return Ok(());
        };
        let told: Option<Told> = self.rt.with(&loc.file, loc.line, |py| {
            py.import("_rk_statements")?
                .getattr("read")?
                .call1((id.0, &name, handle, at))?
                .extract()
        })?;
        let Some((label, post, post_label, at_init, priority, early)) = told else {
            return Ok(());
        };
        let priority = priority + offset;
        let mut now = id;
        let read = reading(|r| {
            let inner = r.inner[before..].to_vec();
            // Those in it are read next, so that they come in the order of
            // the lines.
            let mut found = Vec::new();
            for block in &inner {
                own_in(&r.ast, block, is_own, &mut found);
            }
            for id in found.into_iter().rev() {
                left.push_front(id);
            }
            let post = post.then(|| {
                let kind = NodeKind::Post {
                    of: id,
                    label: post_label,
                };
                r.ast.push(loc.clone(), kind)
            });
            if let NodeKind::User(user) = &mut r.ast.get_mut(id).kind {
                user.inner = inner;
                user.post = post;
                user.label = label;
            }
            if at_init && !init {
                // It goes into an init block, in its place in the story.
                let kind = r.ast.get(id).kind.clone();
                now = r.ast.push(loc.clone(), kind);
                r.ast.get_mut(id).kind = NodeKind::Init {
                    priority,
                    block: vec![now],
                };
                if let Some(post) = post {
                    r.ast.get_mut(post).kind = NodeKind::Post { of: now, label: None };
                }
            }
            r.lines.clear();
            Ok(())
        });
        read.map_err(|e| failure_at(script, id, e.to_string()))?;
        if now != id {
            self.statements("move", |py| PyTuple::new(py, [id.0, now.0]))?;
        }
        if early {
            self.own.early.push((priority, now));
        }
        Ok(())
    }

    /// The own statements that have functions for init time.
    pub(super) fn early_own(&self) -> &[(i32, NodeId)] {
        &self.own.early
    }

    /// Their part of the default statements, which runs again after a
    /// rollback.
    pub(super) fn own_defaults(&self) -> Result<(), PyError> {
        for (_, id) in &self.own.early {
            self.call_own(*id, "execute_default")?;
        }
        Ok(())
    }

    pub(super) fn call_own(&self, id: NodeId, method: &str) -> Result<(), PyError> {
        let loc = &self.script.ast.get(id).loc;
        self.rt.with(&loc.file, loc.line, |py| {
            py.import("_rk_statements")?.getattr("call")?.call1((id.0, method))?;
            Ok(())
        })
    }

    /// Runs one, and gives the statement the story goes on at.
    pub(super) fn execute_own(&mut self, id: NodeId, user: &UserStatement) -> Result<Option<NodeId>, PyError> {
        let script = self.script.clone();
        let node = script.ast.get(id);
        let loc = &node.loc;
        let block = user.code_block.as_ref().and_then(|b| b.first());
        let block = block.map(|first| script.ast.get(*first).id.to_string());
        let passing = with_host(|h| h.passing).unwrap_or(false);
        let (runs, to): (bool, Option<(String, String)>) = self.rt.with(&loc.file, loc.line, |py| {
            let own = py.import("_rk_statements")?;
            let runs = !passing || own.getattr("passes")?.call1((id.0,))?.is_truthy()?;
            Ok((runs, own.getattr("following")?.call1((id.0, block))?.extract()?))
        })?;
        let after = user.post.or(node.next);
        self.own.goes_on = match to {
            None => after,
            Some((what, index)) if what == "inner" => {
                let first = index.parse().ok().and_then(|i: usize| self.own.inner.get(i).copied());
                first.flatten().or(after)
            }
            Some((_, name)) => match script.node(&StmtId::new(&name)) {
                Some(to) => Some(to),
                None => Some(self.lookup(&name, id)?),
            },
        };
        if runs {
            self.rt.with(&loc.file, loc.line, |py| {
                let own = py.import("_rk_statements")?;
                own.getattr("execute")?.call1((id.0, user.atl.is_some()))?;
                Ok(())
            })?;
        }
        Ok(self.own.goes_on)
    }
}

/// The own statements in a block, in reading order.
fn own_in(ast: &Ast, block: &[NodeId], is_own: &impl Fn(&Ast, &NodeId) -> bool, out: &mut Vec<NodeId>) {
    for id in block {
        if is_own(ast, id) {
            out.push(*id);
        }
        for inner in ast.child_blocks(*id) {
            own_in(ast, inner, is_own, out);
        }
    }
}
