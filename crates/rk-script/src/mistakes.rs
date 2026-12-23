// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Mistakes in a script's Python, told in plain words at their place: the
//! ones Python finds as it reads the code, before a game plays, and the
//! ones that stop a game that plays.
//!
//! Reading the code is all that is needed to find the first kind. Python
//! does that in [`read`], in the player's process; none of it is run.

use crate::ast::{Arguments, NodeKind, PickTarget, PyCode, Signature, Value};
use crate::help;
use crate::lexer::PyExpr;
use crate::py::{PyFailure, PyRuntime};
use crate::screen::{Block, ItemKind, UseTarget};
use crate::script::Script;
use crate::source::{Diagnostic, Fix, Span};

/// Some Python of a script: its text, and whether it is an expression.
#[derive(Clone, Debug, PartialEq, Eq, Hash, PartialOrd, Ord, serde::Serialize, serde::Deserialize)]
pub struct Code {
    pub source: String,
    pub expression: bool,
    /// It runs as the body of a function (`python hide`).
    pub hide: bool,
}

/// Where such code is.
#[derive(Clone, Debug, PartialEq)]
pub struct Piece {
    pub code: Code,
    /// The place in [`Script::files`].
    pub file: usize,
    /// The line of its first line, counted from 1.
    pub line: u32,
    /// Where an expression is in the source.
    pub span: Option<Span>,
}

/// What Python could not read: the line in the code, counted from 1, the
/// character in it, and where it ends if Python knows.
#[derive(Clone, Debug, PartialEq, serde::Serialize, serde::Deserialize)]
pub struct Slip {
    pub line: usize,
    pub column: usize,
    pub end: Option<(usize, usize)>,
    pub message: String,
}

/// Reads code with Python, and tells what is wrong with each. None of it is
/// run.
pub fn read(codes: &[Code]) -> Result<Vec<Option<Slip>>, String> {
    let runtime = PyRuntime::new()?;
    let read = |code: &Code| {
        let mode = if code.expression { "eval" } else { "exec" };
        runtime.slip(&code.source, mode, code.hide)
    };
    Ok(codes.iter().map(read).collect())
}

impl Script {
    /// All the Python of the scripts, in reading order.
    pub fn python(&self) -> Vec<Piece> {
        let mut out = Vec::new();
        for (file, top) in self.tops.iter().enumerate() {
            let mut found = Found { file, out: &mut out };
            let mut left: Vec<_> = top.iter().rev().copied().collect();
            while let Some(id) = left.pop() {
                found.node(&self.ast.get(id).kind);
                for block in self.ast.child_blocks(id).into_iter().rev() {
                    left.extend(block.iter().rev());
                }
            }
        }
        out
    }

    /// What Python found wrong with a piece, at its place in the script.
    pub fn slip(&self, piece: &Piece, slip: &Slip) -> Diagnostic {
        let file = &self.files[piece.file];
        slipped(&file.name, &file.source, piece, slip)
    }
}

impl Piece {
    /// A Python file, all of it.
    pub fn file(source: &str) -> Piece {
        Piece {
            code: Code {
                source: source.to_owned(),
                expression: false,
                hide: false,
            },
            file: 0,
            line: 1,
            span: None,
        }
    }

    /// What Python found wrong with the file `name`, if this is all of it.
    pub fn slip(&self, name: &str, slip: &Slip) -> Diagnostic {
        slipped(name, &self.code.source, self, slip)
    }
}

/// What Python found wrong with a piece of a file, at its place there.
fn slipped(name: &str, source: &str, piece: &Piece, slip: &Slip) -> Diagnostic {
    let place = |line: usize, column: usize| -> Option<usize> {
        let written = piece.code.source.lines().nth(line.checked_sub(1)?)?;
        let code = written.trim_start();
        let indent = written.chars().count() - code.chars().count();
        // The code may be indented less than in the file.
        let (start, text) = lines(source).nth(piece.line as usize + line - 2)?;
        let from = match piece.span.filter(|_| line == 1) {
            Some(span) => span.start as usize,
            None => start + text.find(code.trim_end())?,
        };
        let inside = (column.max(1) - 1).saturating_sub(indent);
        let skipped: usize = code.chars().take(inside).map(char::len_utf8).sum();
        Some(from + skipped)
    };
    // An error at the code's end may be told on the line after it.
    let count = piece.code.source.lines().count().max(1);
    let past = slip.line > count;
    let line = slip.line.clamp(1, count);
    let start = place(line, if past { usize::MAX } else { slip.column });
    let end = slip.end.filter(|_| !past).and_then(|(l, c)| place(l, c));
    let number = piece.line + line as u32 - 1;
    let whole = line_span(source, number);
    let span = match (start, end) {
        (Some(a), Some(b)) if b > a => Span::new(a, b),
        (Some(a), _) => Span::at(a),
        _ => whole,
    };
    let mut d = Diagnostic::new(name.into(), number, span, String::new());
    d.message = syntax(&slip.message, piece, source, whole, &mut d);
    d
}

/// A file's lines, each with where it starts.
fn lines(text: &str) -> impl Iterator<Item = (usize, &str)> {
    let mut at = 0;
    text.split('\n').map(move |line| {
        let start = at;
        at += line.len() + 1;
        (start, line)
    })
}

/// Where the text of a line is, without its indentation.
fn line_span(source: &str, line: u32) -> Span {
    let found = lines(source).nth((line as usize).saturating_sub(1));
    let (start, text) = found.unwrap_or((source.len(), ""));
    let from = start + text.len() - text.trim_start().len();
    Span::new(from, (start + text.trim_end().len()).max(from))
}

struct Found<'a> {
    file: usize,
    out: &'a mut Vec<Piece>,
}

impl Found<'_> {
    fn code(&mut self, code: &PyCode, hide: bool) {
        self.out.push(Piece {
            code: Code {
                source: code.source.clone(),
                expression: false,
                hide,
            },
            file: self.file,
            line: code.line,
            span: None,
        });
    }

    fn expr<'e>(&mut self, all: impl IntoIterator<Item = &'e PyExpr>) {
        for e in all {
            // Python takes off the space before it.
            let source = e.text.trim_start();
            let start = e.span.start as usize + e.text.len() - source.len();
            self.out.push(Piece {
                code: Code {
                    source: source.to_owned(),
                    expression: true,
                    hide: false,
                },
                file: self.file,
                line: e.line,
                span: (e.span != Span::default()).then(|| Span::new(start, (e.span.end as usize).max(start))),
            });
        }
    }

    fn arguments<'e>(&mut self, all: impl IntoIterator<Item = &'e Arguments>) {
        for a in all {
            self.expr(a.arguments.iter().map(|(_, e)| e));
        }
    }

    fn signature(&mut self, s: &Option<Signature>) {
        let parameters = s.iter().flat_map(|s| &s.parameters);
        self.expr(parameters.filter_map(|p| p.default.as_ref()));
    }

    fn value(&mut self, value: &Value) {
        match value {
            Value::Expr(e) => self.expr([e]),
            Value::Arguments(a) => self.arguments([a]),
            Value::Dict(all) => all.iter().for_each(|(_, v)| self.value(v)),
            Value::None | Value::Bool(_) | Value::Text(_) | Value::Own(_) => {}
        }
    }

    fn node(&mut self, kind: &NodeKind) {
        match kind {
            NodeKind::Say {
                who, with, arguments, ..
            } => {
                self.expr(who.iter().chain(with));
                self.arguments(arguments);
            }
            NodeKind::Python { code, hide, .. } | NodeKind::EarlyPython { code, hide, .. } => self.code(code, *hide),
            NodeKind::Label { parameters, .. } | NodeKind::Transform { parameters, .. } => self.signature(parameters),
            NodeKind::Image { expr, .. } | NodeKind::Return { expr } => self.expr(expr),
            NodeKind::Show { imspec, .. } | NodeKind::Hide { imspec } => {
                self.expr(imspec.expression.iter().chain(&imspec.at_list).chain(&imspec.zorder));
            }
            NodeKind::Scene {
                imspec: Some(imspec), ..
            } => self.expr(imspec.expression.iter().chain(&imspec.at_list).chain(&imspec.zorder)),
            NodeKind::ShowLayer { at_list, .. } | NodeKind::Camera { at_list, .. } => self.expr(at_list),
            // The pair of a `with` has its expression in both.
            NodeKind::With { expr, .. } => self.expr(expr),
            NodeKind::Call {
                expression, arguments, ..
            } => {
                self.expr(expression);
                self.arguments(arguments);
            }
            NodeKind::Jump { expression, .. } => self.expr(expression),
            NodeKind::Menu {
                items,
                set,
                with,
                arguments,
                ..
            } => {
                self.expr(set.iter().chain(with));
                self.arguments(arguments);
                for item in items {
                    self.expr(&item.condition);
                    self.arguments(&item.arguments);
                }
            }
            NodeKind::Pick { items } => {
                for item in items {
                    if let PickTarget::Name(name) = &item.target {
                        self.expr([name]);
                    }
                    self.expr(item.caption.iter().chain(&item.area).chain(&item.condition));
                }
            }
            NodeKind::While { condition, .. } => self.expr([condition]),
            NodeKind::If { entries } => self.expr(entries.iter().filter_map(|(c, _)| c.as_ref())),
            NodeKind::User(user) => self.value(&user.parsed),
            NodeKind::Define { index, expr, .. } => self.expr(index.iter().chain([expr])),
            NodeKind::Default { expr, .. } => self.expr([expr]),
            NodeKind::Screen { parameters, body, .. } => {
                self.signature(parameters);
                self.block(&body.block);
            }
            NodeKind::Style {
                variant, properties, ..
            } => self.expr(variant.iter().chain(properties.iter().map(|(_, e)| e))),
            _ => {}
        }
    }

    fn block(&mut self, block: &Block) {
        self.expr(block.keywords.iter().map(|(_, e)| e));
        for item in &block.children {
            match &item.kind {
                ItemKind::Element { positional, block, .. } => {
                    self.expr(positional);
                    self.block(block);
                }
                ItemKind::If { entries, .. } => {
                    for (condition, block) in entries {
                        self.expr(condition);
                        self.block(block);
                    }
                }
                ItemKind::For {
                    index, items, block, ..
                } => {
                    self.expr(index.iter().chain([items]));
                    self.block(block);
                }
                ItemKind::Python(code) => self.code(code, false),
                ItemKind::Default { value, .. } => self.expr([value]),
                ItemKind::Use {
                    target,
                    arguments,
                    id,
                    block,
                    ..
                } => {
                    if let UseTarget::Expression(e) = target {
                        self.expr([e]);
                    }
                    self.arguments(arguments);
                    self.expr(id);
                    block.iter().for_each(|b| self.block(b));
                }
                ItemKind::Break | ItemKind::Continue | ItemKind::Transclude => {}
            }
        }
    }
}

/// The text between the first two quotes of a message, and what is after.
fn quoted(message: &str) -> Option<(&str, &str)> {
    message.split_once('\'')?.1.split_once('\'')
}

/// What Python says of code it can not read, in plain words, with what may
/// put it right.
fn syntax(message: &str, piece: &Piece, source: &str, line: Span, d: &mut Diagnostic) -> String {
    let at = d.span;
    // Python counts lines from the code's start.
    let message = match message.rsplit_once("on line ") {
        Some((before, number)) => match number.trim_end_matches(')').parse::<u32>() {
            Ok(n) => format!("{before}on line {}", n + piece.line - 1),
            Err(_) => message.to_owned(),
        },
        None => message.to_owned(),
    };
    let word = quoted(&message).map(|(word, _)| word);
    if message.starts_with("expected ':'") {
        let end = Span::at(line.end as usize);
        d.span = end;
        d.fixes.push(Fix::new("Add ':'", end, ":"));
        return "A ':' is missing here.".into();
    }
    if message.starts_with("unmatched") {
        d.fixes.push(Fix::new("Remove it", at, ""));
        return format!("Nothing opens this '{}'.", word.unwrap_or(")"));
    }
    if message.starts_with("closing parenthesis") {
        let open = message.split('\'').nth(3).unwrap_or("(");
        return format!("This '{}' does not close the '{open}' before it.", word.unwrap_or(")"));
    }
    if message.contains("'==' or ':='") {
        // The marked part holds the '='.
        let marked = &source[at.start as usize..at.end as usize];
        if let Some(sign) = marked.find('=') {
            let sign = at.start as usize + sign;
            d.span = Span::new(sign, sign + 1);
            d.fixes.push(Fix::new("Change to '=='", d.span, "=="));
        }
        return "'=' sets a value. To compare two values, use '=='.".into();
    }
    if message.contains("forgot a comma") {
        return "This can not be read. A comma may be missing here.".into();
    }
    if let Some(after) = message.strip_prefix("expected an indented block") {
        let after = after.trim_start();
        let after = if after.is_empty() {
            String::new()
        } else {
            format!(", {after}")
        };
        return format!("Lines that are indented more are missing here{after}.");
    }
    if message.starts_with("unexpected indent") {
        return "This line is indented more than the one above, which does not open a block.".into();
    }
    if message.starts_with("unindent does not match") {
        return "This line is not indented as any block above.".into();
    }
    if message.starts_with("invalid syntax") {
        return match at.start == at.end || source[at.start as usize..at.end as usize].trim().is_empty() {
            true => "Something is missing here.".into(),
            false => format!(
                "'{}' can not come here.",
                source[at.start as usize..at.end as usize]
                    .lines()
                    .next()
                    .unwrap_or_default()
            ),
        };
    }
    // Python's own words, as a sentence.
    let mut letters = message.chars();
    let first = letters.next().map(|c| c.to_uppercase().to_string()).unwrap_or_default();
    format!("{first}{}.", letters.as_str().trim_end_matches('.'))
}

/// What stopped a game, at its line of `source`, in plain words where the
/// mistake is a common one. `names` are those the scripts give.
pub fn failure<'a>(error: &PyFailure, source: &str, names: impl IntoIterator<Item = &'a str>) -> Diagnostic {
    let line = error.line.max(1);
    let whole = line_span(source, line);
    let mut d = Diagnostic::new(error.file.as_str().into(), line, whole, error.message.clone());
    let text = &source[whole.start as usize..whole.end as usize];
    let (kind, message) = error.message.split_once(": ").unwrap_or((&error.message, ""));
    // Where a word is in the line.
    let find = |word: &str| {
        let ends = |c: Option<char>| !c.is_some_and(crate::source::is_word_char);
        let mut all = text.match_indices(word);
        let (at, _) =
            all.find(|(i, _)| ends(text[..*i].chars().next_back()) && ends(text[i + word.len()..].chars().next()))?;
        Some(Span::new(
            whole.start as usize + at,
            whole.start as usize + at + word.len(),
        ))
    };
    let word = quoted(message).map(|(word, _)| word).unwrap_or_default();
    match kind {
        "NameError" if !word.is_empty() => {
            d.message = format!("'{word}' has no value here.");
            match find(word) {
                Some(span) => {
                    d.span = span;
                    let before = d.fixes.len();
                    d = help::suggest(d, word, names);
                    if d.fixes.len() == before {
                        d.message += &format!(" Give it one first, such as 'default {word} = 0'.");
                    }
                }
                None => d.message += " Give it one before this line.",
            }
        }
        "ZeroDivisionError" => d.message = "This divides by zero.".into(),
        "IndexError" if message.contains("out of range") => {
            d.message = "This asks for an item past the end. The first one is number 0.".into();
        }
        "KeyError" => d.message = format!("Nothing is kept under {message} here."),
        "AttributeError" => {
            if let Some((_, rest)) = quoted(message) {
                if let Some((missing, _)) = quoted(rest).filter(|_| rest.contains("has no attribute")) {
                    d.message = match word {
                        "NoneType" => format!("This is None, which has no '{missing}'. It may not have been set."),
                        // Python's own names tell little.
                        _ => format!("There is no '{missing}' in this {word}."),
                    };
                    if message.starts_with("module") {
                        d.message = format!("'{word}' has no '{missing}'.");
                    }
                    d.span = find(missing).unwrap_or(whole);
                }
            }
        }
        "TypeError" if message.contains("can only concatenate str") => {
            d.message = "Text can only be joined with text. Put the other value in str(...).".into();
        }
        "TypeError" if message.starts_with("unsupported operand") && message.contains("'str'") => {
            d.message = "Text and a number can not be used together like this. str(...) makes text of a number, \
                         and int(...) a number of text."
                .into();
        }
        "TypeError" if message.ends_with("is not callable") => {
            d.message = format!("This is a value ({word}), not something to call with ().");
        }
        _ => {}
    }
    d
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::statements::Registry;

    /// What is told of a script, with the marked text, and the script as
    /// the first fix makes it if it has one.
    fn told(text: &str) -> Vec<(String, u32, String, Option<String>)> {
        let script = Script::load([("a.rks", text)], &Registry::renkatsu());
        assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
        let pieces = script.python();
        let codes: Vec<Code> = pieces.iter().map(|p| p.code.clone()).collect();
        let slips = read(&codes).unwrap();
        let found = pieces
            .iter()
            .zip(&slips)
            .filter_map(|(p, s)| Some(script.slip(p, s.as_ref()?)));
        found
            .map(|d| {
                let marked = text[d.span.start as usize..d.span.end as usize].to_owned();
                (
                    marked,
                    d.line,
                    d.message.clone(),
                    d.fixes.first().map(|f| f.apply(text)),
                )
            })
            .collect()
    }

    #[test]
    fn python_that_can_not_be_read_is_told_at_its_place() {
        let one = |text: &str| {
            let mut all = told(text);
            assert_eq!(all.len(), 1, "{text}: {all:?}");
            all.remove(0)
        };
        let story = |code: &str| format!("label start:\n    \"é\"\n{code}\n    return\n");
        let block = "    python:\n        y = 1\n        if y > 1\n            y = 2";
        let (_, line, message, fixed) = one(&story(block));
        assert_eq!((line, message.as_str()), (5, "A ':' is missing here."));
        assert_eq!(fixed.unwrap(), story(&block.replace("> 1", "> 1:")));
        let block = "    python:\n        if é = 3:\n            y = 1";
        let (marked, line, message, fixed) = one(&story(block));
        assert_eq!((marked.as_str(), line), ("=", 4));
        assert_eq!(message, "'=' sets a value. To compare two values, use '=='.");
        assert_eq!(fixed.unwrap(), story(&block.replace("é = 3", "é == 3")));
        let (marked, line, message, _) = one(&story("    $ é = 1 +* 2"));
        assert_eq!((marked.as_str(), line), ("*", 3));
        assert_eq!(message, "'*' can not come here.");
        let nothing = "    python:\n        def f():\n        y = 1";
        let (_, line, message, _) = one(&story(nothing));
        assert_eq!(line, 5);
        assert_eq!(
            message,
            "Lines that are indented more are missing here, after function definition on line 4."
        );
    }

    #[test]
    fn what_is_right_is_left_alone() {
        let text = "define a = [1,\n    2]\ndefault b = {\"x\": (1 if a else 2)}\ninit python hide:\n    import os\n    if a:\n        return\nlabel start(x=1, *args):\n    call start(2, x=3)\n    e \"Hi [a!t]\" (what_size=20)\n    menu:\n        \"A\" if x > 1:\n            $ x += 1; y = f\"{x}\"\n    return\nscreen s(n=2):\n    for i in range(n):\n        text \"[i]\" size 10+2 xpos (3 if i else 4)\n    python:\n        z = 1\n";
        assert_eq!(told(text), []);
    }

    #[test]
    fn what_stops_a_game_is_told_in_plain_words() {
        let text = "label start:\n    $ pionts += 1\n    $ x.y()\n";
        let told = |line, message: &str| {
            let error = PyFailure {
                file: "a.rks".into(),
                line,
                message: message.into(),
                traceback: String::new(),
            };
            let d = failure(&error, text, ["points", "praise"]);
            let marked = text[d.span.start as usize..d.span.end as usize].to_owned();
            (marked, d.message.clone(), d.fixes.first().map(|f| f.apply(text)))
        };
        let (marked, message, fixed) = told(2, "NameError: name 'pionts' is not defined");
        assert_eq!(marked, "pionts");
        assert_eq!(message, "'pionts' has no value here. Did you mean 'points'?");
        assert_eq!(fixed.unwrap(), text.replace("pionts", "points"));
        let (marked, message, _) = told(3, "AttributeError: 'NoneType' object has no attribute 'y'");
        assert_eq!(
            (marked.as_str(), message.as_str()),
            ("y", "This is None, which has no 'y'. It may not have been set.")
        );
        assert_eq!(told(3, "ValueError: odd").1, "ValueError: odd");
        assert_eq!(told(9, "ValueError: odd").0, "");
    }
}
