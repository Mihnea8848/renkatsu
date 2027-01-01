// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The statement registry: which words start which statement.
//!
//! As in Ren'Py, the statements built into the parser (`label`, `menu`,
//! `show` ...) and creator-defined statements share one table of word
//! sequences, where the longest match wins and a later entry replaces an
//! earlier one under the same words. A line that matches nothing is a say
//! statement.
//!
//! Creator-defined statements are described by [`StatementDef`], with the
//! fields of Ren'Py's `renpy.register_statement`. Ren'Py writes its own
//! `play`, `pause`, `window`, `voice`, `nvl` and screen statements that
//! way, in `renpy/common`; they are here with parsers ported from those
//! files. Renkatsu's statements go through the same table.
//!
//! Only parsing is here. A project's own statements are found by own.rs,
//! and run by runtime/own.rs.

use std::collections::HashMap;
use std::sync::{Arc, OnceLock};

use crate::ast::{Loc, Value};
use crate::lexer::Lexer;
use crate::own::OwnStatement;
use crate::parser::{self, PResult, Parsed, Parser};

/// What a creator-defined statement does with the lines under it, as
/// Ren'Py's `block` argument.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum BlockKind {
    /// No block allowed.
    No,
    /// A block is needed; the statement's parser reads it.
    Yes,
    /// A block may be there; the statement's parser reads it.
    Possible,
    /// A block of script is needed.
    Script,
    /// A block of script may be there.
    ScriptPossible,
    /// An ATL block is needed.
    Atl,
    /// An ATL block may be there.
    AtlPossible,
}

/// A creator-defined statement's parser. It returns the value that the
/// statement's other functions get.
pub type ParseFn = fn(&mut Lexer<'_>) -> PResult<Value>;

/// A creator-defined statement.
#[derive(Clone, Debug)]
pub struct StatementDef {
    /// The words that start it, such as `play music`.
    pub name: String,
    pub block: BlockKind,
    /// Run at init time.
    pub init: bool,
    pub init_priority: i32,
    /// Belongs with the say statement after it, for translations.
    pub translatable: bool,
    /// Likely to end a fast skip, as `call screen`.
    pub force_begin_rollback: bool,
    pub parse: ParseFn,
}

impl StatementDef {
    pub fn new(name: &str, parse: ParseFn) -> StatementDef {
        StatementDef {
            name: name.to_string(),
            block: BlockKind::No,
            init: false,
            init_priority: 0,
            translatable: false,
            force_begin_rollback: false,
            parse,
        }
    }

    fn block(mut self, block: BlockKind) -> Self {
        self.block = block;
        self
    }

    fn translatable(mut self) -> Self {
        self.translatable = true;
        self
    }
}

/// A statement built into the parser.
pub type BuiltinFn = fn(&mut Parser<'_>, &mut Lexer<'_>, Loc) -> PResult<Parsed>;

/// What a word sequence leads to.
#[derive(Clone)]
pub enum Entry {
    Builtin(BuiltinFn),
    User(Arc<StatementDef>),
}

/// A tree of words, as Ren'Py's `ParseTrie`.
#[derive(Clone, Default)]
struct Trie {
    default: Option<Entry>,
    words: HashMap<String, Trie>,
}

impl Trie {
    fn add(&mut self, words: &[&str], entry: Entry) {
        match words.split_first() {
            None => self.default = Some(entry),
            Some((first, rest)) => self.words.entry(first.to_string()).or_default().add(rest, entry),
        }
    }

    fn lookup(&self, l: &mut Lexer<'_>) -> Option<&Entry> {
        let old = l.pos();
        let word = l.word().or_else(|| l.match_str("$").then_some("$"));
        match word.and_then(|w| self.words.get(w)) {
            Some(t) => t.lookup(l),
            None => {
                l.set_pos(old);
                self.default.as_ref()
            }
        }
    }
}

/// The statements a parser knows.
#[derive(Clone, Default)]
pub struct Registry {
    trie: Trie,
    own: Arc<[OwnStatement]>,
    python: bool,
}

impl Registry {
    /// The statements of Ren'Py: those built into its parser and those its
    /// `renpy/common` files register.
    pub fn renpy() -> Registry {
        let mut r = Registry::default();
        parser::add_builtins(&mut r);
        add_renpy_common(&mut r);
        r
    }

    /// Ren'Py's statements and Renkatsu's.
    pub fn renkatsu() -> Registry {
        let mut r = Registry::renpy();
        crate::renkatsu::add_statements(&mut r);
        r
    }

    /// For a text that is Python alone, which has no statements of scripts.
    pub fn python() -> &'static Registry {
        static PYTHON: OnceLock<Registry> = OnceLock::new();
        PYTHON.get_or_init(|| Registry {
            python: true,
            ..Registry::default()
        })
    }

    pub fn is_python(&self) -> bool {
        self.python
    }

    /// What a file of a project is read with: these, unless it is Python.
    pub fn of(&self, file: &str) -> &Registry {
        if crate::is_python(file) {
            Registry::python()
        } else {
            self
        }
    }

    /// Adds a statement built into the parser.
    pub fn add_builtin(&mut self, name: &str, f: BuiltinFn) {
        let words: Vec<&str> = name.split_whitespace().collect();
        self.trie.add(&words, Entry::Builtin(f));
    }

    /// Registers a creator-defined statement. It replaces any statement
    /// under the same words, built in or not.
    pub fn register(&mut self, def: StatementDef) {
        let name = def.name.clone();
        let words: Vec<&str> = name.split_whitespace().collect();
        self.trie.add(&words, Entry::User(Arc::new(def)));
    }

    /// These statements and a project's own.
    pub fn with_own(&self, own: &[OwnStatement]) -> Registry {
        let mut registry = self.clone();
        own.iter().for_each(|o| registry.register(o.def()));
        registry.own = own.into();
        registry
    }

    /// The statements of the project's own.
    pub fn own(&self) -> &[OwnStatement] {
        &self.own
    }

    /// The project's own statement of these words. Of several, the last one
    /// holds.
    pub fn own_named(&self, name: &str) -> Option<&OwnStatement> {
        self.own.iter().rev().find(|o| o.name == name)
    }

    /// The project's own statement that a line starts with.
    pub(crate) fn own_at(&self, line: &str) -> Option<&OwnStatement> {
        if self.own.is_empty() {
            return None;
        }
        let words = line.trim_start().split(|c: char| c.is_whitespace() || c == ':');
        let words: Vec<&str> = words.filter(|w| !w.is_empty()).take(4).collect();
        self.own_named(&words[..self.statement_words(&words)].join(" "))
    }

    /// The names of all statements, one with several words with spaces.
    pub fn names(&self) -> Vec<String> {
        fn walk(trie: &Trie, name: &str, out: &mut Vec<String>) {
            if trie.default.is_some() {
                out.push(name.to_owned());
            }
            for (word, next) in &trie.words {
                walk(next, format!("{name} {word}").trim_start(), out);
            }
        }
        let mut out = Vec::new();
        walk(&self.trie, "", &mut out);
        out.sort();
        out
    }

    /// The words that statements start with.
    pub fn first_words(&self) -> Vec<&str> {
        let words = self.trie.words.keys().map(String::as_str);
        words.filter(|w| w.starts_with(char::is_alphabetic)).collect()
    }

    /// How many of `words`, the first ones of a line, name its statement:
    /// none for a line that someone says.
    pub fn statement_words(&self, words: &[&str]) -> usize {
        let mut trie = &self.trie;
        let mut count = 0;
        for (i, word) in words.iter().enumerate() {
            let Some(inner) = trie.words.get(*word) else { break };
            trie = inner;
            if trie.default.is_some() {
                count = i + 1;
            }
        }
        count
    }

    /// Finds the statement at the lexer's position, moving past its words.
    pub fn lookup(&self, l: &mut Lexer<'_>) -> Option<&Entry> {
        self.trie.lookup(l)
    }
}

fn expected_eol(l: &Lexer<'_>) -> crate::Diagnostic {
    crate::help::too_much(l)
}

fn simple(l: &mut Lexer<'_>) -> PResult<Option<Value>> {
    Ok(l.simple_expression(false, true, false)?.map(Value::Expr))
}

fn need_simple(l: &mut Lexer<'_>) -> PResult<Value> {
    simple(l)?.ok_or_else(|| l.missing("A value"))
}

fn text(s: &str) -> Value {
    Value::Text(s.to_string())
}

fn loop_value(loop_: Option<bool>) -> Value {
    loop_.map_or(Value::None, Value::Bool)
}

/// `play music` (common/000statements.rpy, parse_play_music).
fn parse_play_music(l: &mut Lexer<'_>) -> PResult<Value> {
    let Some(file) = simple(l)? else {
        return Err(l.missing("The sound to play"));
    };
    let mut fadeout = text("None");
    let mut fadein = text("0");
    let mut channel = Value::None;
    let mut loop_ = None;
    let mut if_changed = false;
    let mut volume = text("1.0");
    while !l.eol() {
        if l.keyword("fadeout") {
            fadeout = need_simple(l)?;
        } else if l.keyword("fadein") {
            fadein = need_simple(l)?;
        } else if l.keyword("channel") {
            channel = need_simple(l)?;
        } else if l.keyword("loop") {
            loop_ = Some(true);
        } else if l.keyword("noloop") {
            loop_ = Some(false);
        } else if l.keyword("if_changed") {
            if_changed = true;
        } else if l.keyword("volume") {
            volume = simple(l)?.unwrap_or(Value::None);
        } else {
            return Err(expected_eol(l));
        }
    }
    Ok(Value::Dict(vec![
        ("file".into(), file),
        ("fadeout".into(), fadeout),
        ("fadein".into(), fadein),
        ("channel".into(), channel),
        ("loop".into(), loop_value(loop_)),
        ("if_changed".into(), Value::Bool(if_changed)),
        ("volume".into(), volume),
    ]))
}

/// `queue music` (parse_queue_music).
fn parse_queue_music(l: &mut Lexer<'_>) -> PResult<Value> {
    let Some(file) = simple(l)? else {
        return Err(l.missing("The sound to play"));
    };
    let mut channel = Value::None;
    let mut loop_ = None;
    let mut volume = text("1.0");
    let mut fadein = text("0");
    while !l.eol() {
        if l.keyword("channel") {
            channel = need_simple(l)?;
        } else if l.keyword("loop") {
            loop_ = Some(true);
        } else if l.keyword("noloop") {
            loop_ = Some(false);
        } else if l.keyword("volume") {
            volume = simple(l)?.unwrap_or(Value::None);
        } else if l.keyword("fadein") {
            fadein = need_simple(l)?;
        } else {
            return Err(expected_eol(l));
        }
    }
    Ok(Value::Dict(vec![
        ("file".into(), file),
        ("channel".into(), channel),
        ("loop".into(), loop_value(loop_)),
        ("volume".into(), volume),
        ("fadein".into(), fadein),
    ]))
}

/// `stop music` (parse_stop_music).
fn parse_stop_music(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut channel = Value::None;
    let mut fadeout = text("None");
    while !l.eol() {
        if l.keyword("fadeout") {
            fadeout = need_simple(l)?;
        } else if l.keyword("channel") {
            channel = need_simple(l)?;
        } else {
            return Err(expected_eol(l));
        }
    }
    Ok(Value::Dict(vec![
        ("fadeout".into(), fadeout),
        ("channel".into(), channel),
    ]))
}

/// The generic forms name the channel first: `play voice2 "x.ogg"`. A
/// `channel` clause wins over it.
fn with_channel(l: &mut Lexer<'_>, verb: &str, inner: ParseFn) -> PResult<Value> {
    let Some(channel) = l.name() else {
        return Err(l.missing(&format!("The channel to {verb}, such as music or sound,")));
    };
    let channel = format!("'{channel}'");
    let mut rv = inner(l)?;
    if let Value::Dict(fields) = &mut rv {
        for (k, v) in fields.iter_mut() {
            if k == "channel" && *v == Value::None {
                *v = Value::Text(channel.clone());
            }
        }
    }
    Ok(rv)
}

fn parse_play_generic(l: &mut Lexer<'_>) -> PResult<Value> {
    with_channel(l, "play", parse_play_music)
}

fn parse_queue_generic(l: &mut Lexer<'_>) -> PResult<Value> {
    with_channel(l, "queue", parse_queue_music)
}

fn parse_stop_generic(l: &mut Lexer<'_>) -> PResult<Value> {
    with_channel(l, "stop", parse_stop_music)
}

/// `pause` (parse_pause).
fn parse_pause(l: &mut Lexer<'_>) -> PResult<Value> {
    let delay = simple(l)?.unwrap_or(Value::None);
    if !l.eol() {
        return Err(expected_eol(l));
    }
    Ok(Value::Dict(vec![("delay".into(), delay)]))
}

/// A screen's name, or `expression` and a Python expression
/// (_parse_screen_name).
fn parse_screen_name(l: &mut Lexer<'_>) -> PResult<(Value, bool)> {
    if l.keyword("expression") {
        let e = l.simple_expression(false, true, false)?;
        let e = parser::require(l, e, "simple_expression")?;
        return Ok((Value::Expr(e), true));
    }
    let n = l.name();
    let n = parser::require(l, n, "name")?;
    Ok((text(n), false))
}

/// `show screen` and `call screen` (parse_show_call_screen).
fn parse_show_call_screen(l: &mut Lexer<'_>) -> PResult<Value> {
    let (name, expression) = parse_screen_name(l)?;
    if expression {
        l.keyword("pass");
    }
    let arguments = parser::parse_arguments(l)?;
    let mut predict = true;
    let mut transition = Value::None;
    let mut layer = Value::None;
    let mut zorder = Value::None;
    let mut tag = Value::None;
    loop {
        if l.keyword("nopredict") {
            predict = false;
        } else if l.keyword("with") {
            let e = l.simple_expression(false, true, false)?;
            transition = Value::Expr(parser::require(l, e, "simple_expression")?);
        } else if l.keyword("onlayer") {
            let n = l.name();
            layer = text(parser::require(l, n, "name")?);
        } else if l.keyword("zorder") {
            let e = l.simple_expression(false, true, false)?;
            zorder = Value::Expr(parser::require(l, e, "simple_expression")?);
        } else if l.keyword("as") {
            let n = l.name();
            tag = text(parser::require(l, n, "name")?);
        } else {
            break;
        }
    }
    l.expect_eol()?;
    Ok(Value::Dict(vec![
        ("name".into(), name),
        ("arguments".into(), arguments.map_or(Value::None, Value::Arguments)),
        ("predict".into(), Value::Bool(predict)),
        ("transition_expr".into(), transition),
        ("layer".into(), layer),
        ("zorder".into(), zorder),
        ("tag".into(), tag),
        ("expression".into(), Value::Bool(expression)),
    ]))
}

/// `hide screen` (parse_hide_screen).
fn parse_hide_screen(l: &mut Lexer<'_>) -> PResult<Value> {
    let (name, expression) = parse_screen_name(l)?;
    let mut transition = Value::None;
    let mut layer = Value::None;
    loop {
        if l.keyword("with") {
            let e = l.simple_expression(false, true, false)?;
            transition = Value::Expr(parser::require(l, e, "simple_expression")?);
        } else if l.keyword("onlayer") {
            let n = l.name();
            layer = text(parser::require(l, n, "name")?);
        } else {
            break;
        }
    }
    l.expect_eol()?;
    Ok(Value::Dict(vec![
        ("name".into(), name),
        ("transition_expr".into(), transition),
        ("layer".into(), layer),
        ("expression".into(), Value::Bool(expression)),
    ]))
}

/// `window show` and `window hide` (common/000window.rpy, parse_window).
fn parse_window(l: &mut Lexer<'_>) -> PResult<Value> {
    let p = simple(l)?.unwrap_or(Value::None);
    if !l.eol() {
        return Err(expected_eol(l));
    }
    Ok(p)
}

/// `window auto` (parse_window_auto).
fn parse_window_auto(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut rv = Vec::new();
    if l.keyword("hide") {
        rv.push(("hide".into(), simple(l)?.unwrap_or(text("False"))));
        rv.push(("auto".into(), text("True")));
    } else if l.keyword("show") {
        rv.push(("show".into(), simple(l)?.unwrap_or(text("False"))));
        rv.push(("auto".into(), text("True")));
    } else {
        rv.push(("auto".into(), simple(l)?.unwrap_or(text("True"))));
    }
    if !l.eol() {
        return Err(expected_eol(l));
    }
    Ok(Value::Dict(rv))
}

/// `voice` (common/00voice.rpy, parse_voice).
fn parse_voice(l: &mut Lexer<'_>) -> PResult<Value> {
    let Some(f) = simple(l)? else {
        return Err(l.missing("The voice file"));
    };
    if !l.eol() {
        return Err(expected_eol(l));
    }
    Ok(f)
}

/// Statements that take nothing: `voice sustain`, `nvl clear`.
fn parse_nothing(l: &mut Lexer<'_>) -> PResult<Value> {
    if !l.eol() {
        return Err(expected_eol(l));
    }
    Ok(Value::None)
}

/// `nvl show` and `nvl hide` (common/00nvl_mode.rpy).
fn parse_nvl_show_hide(l: &mut Lexer<'_>) -> PResult<Value> {
    let rv = simple(l)?.unwrap_or(text("None"));
    if !l.eol() {
        return Err(expected_eol(l));
    }
    Ok(rv)
}

/// `layeredimage`: the name here; the block is kept for a later phase.
fn parse_layeredimage(l: &mut Lexer<'_>) -> PResult<Value> {
    let first = l.image_name_component();
    let mut name = vec![parser::require(l, first, "image_name_component")?.to_string()];
    while let Some(part) = l.image_name_component() {
        name.push(part.to_string());
    }
    parser::require_str(l, ":")?;
    l.expect_eol()?;
    Ok(Value::Text(name.join(" ")))
}

fn add_renpy_common(r: &mut Registry) {
    use BlockKind::*;
    for (name, parse) in [
        ("play music", parse_play_music as ParseFn),
        ("queue music", parse_queue_music),
        ("stop music", parse_stop_music),
        ("play sound", parse_play_music),
        ("queue sound", parse_queue_music),
        ("stop sound", parse_stop_music),
        ("play", parse_play_generic),
        ("queue", parse_queue_generic),
        ("stop", parse_stop_generic),
        ("pause", parse_pause),
        ("show screen", parse_show_call_screen),
        ("hide screen", parse_hide_screen),
        ("window show", parse_window),
        ("window hide", parse_window),
        ("window auto", parse_window_auto),
        ("nvl show", parse_nvl_show_hide),
        ("nvl hide", parse_nvl_show_hide),
    ] {
        r.register(StatementDef::new(name, parse));
    }
    let mut call_screen = StatementDef::new("call screen", parse_show_call_screen);
    call_screen.force_begin_rollback = true;
    r.register(call_screen);
    r.register(StatementDef::new("voice", parse_voice).translatable());
    r.register(StatementDef::new("voice sustain", parse_nothing).translatable());
    r.register(StatementDef::new("nvl clear", parse_nothing).translatable());
    let mut layered = StatementDef::new("layeredimage", parse_layeredimage).block(Yes);
    layered.init = true;
    r.register(layered);
}
