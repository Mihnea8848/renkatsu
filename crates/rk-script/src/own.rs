// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The statements a project adds with `renpy.register_statement`.
//!
//! Ren'Py learns of them by running the project's `python early` blocks
//! while it reads the scripts. The studio reads scripts without running
//! any of their Python, so their names and kinds of block are found in the
//! code as it is written. What the project's `parse` makes of a line is
//! known only once the story starts (runtime/own.rs).

use std::ops::Range;
use std::sync::Arc;

use crate::ast::{OwnPlace, Value};
use crate::blocks::Line;
use crate::lexer::Lexer;
use crate::parser::PResult;
use crate::source::{Diagnostic, Fix, Span};
use crate::statements::{BlockKind, StatementDef};
use crate::ScriptFile;

/// A statement of the project's own.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OwnStatement {
    /// The words that start it.
    pub name: String,
    pub block: BlockKind,
    /// Where it is registered: the line and the place of its name.
    pub file: Arc<str>,
    pub line: u32,
    pub span: Span,
    /// The functions it is given, such as `("execute", "execute_quest")`.
    pub functions: Vec<(String, String)>,
    /// What the project writes about it: the docstring of the function that
    /// runs or reads it, or the comment above its registration.
    pub about: String,
    /// How it is written: the lines of that docstring that start with it.
    pub usage: Vec<String>,
}

impl OwnStatement {
    /// Its block is read by the project's own code, and may be anything.
    pub(crate) fn raw(&self) -> bool {
        matches!(self.block, BlockKind::Yes | BlockKind::Possible)
    }

    /// It may be a label by a name that only the project's code knows.
    pub(crate) fn makes_labels(&self) -> bool {
        self.functions.iter().any(|(f, _)| f == "label" || f == "post_label")
    }

    fn explain(&mut self, source: &str) {
        let given = |field: &str| self.functions.iter().find(|f| f.0 == field).map(|f| f.1.as_str());
        let texts: Vec<String> = ["execute", "parse"]
            .iter()
            .filter_map(|field| docstring_of(source, given(field)?))
            .collect();
        let starts = |line: &str| {
            let rest = line.strip_prefix(self.name.as_str());
            rest.is_some_and(|r| !r.starts_with(crate::source::is_word_char) && !r.starts_with(['.', ',']))
        };
        let lines = texts.iter().flat_map(|t| t.lines()).map(str::trim);
        self.usage = lines.filter(|l| starts(l)).map(str::to_owned).collect();
        let about = texts.iter().find_map(|t| {
            let mut parts = t.split("\n\n").map(|part| {
                let lines = part.lines().map(str::trim).filter(|l| !starts(l));
                lines.collect::<Vec<_>>().join(" ").trim().to_owned()
            });
            parts.find(|part| !part.is_empty())
        });
        self.about = about.unwrap_or_else(|| {
            let start = source[..self.span.start as usize].rfind(REGISTER).unwrap_or_default();
            crate::index::comment(&source[..source[..start].rfind('\n').map_or(0, |n| n + 1)])
        });
    }
    pub(crate) fn def(&self) -> StatementDef {
        let mut def = StatementDef::new(&self.name, parse_own);
        def.block = self.block;
        def
    }
}

/// Keeps the line for the project's own parse function.
fn parse_own(l: &mut Lexer<'_>) -> PResult<Value> {
    let place = OwnPlace {
        at: l.pos(),
        init: l.init,
        within: l.global_label.clone(),
    };
    l.set_pos(l.text().len());
    Ok(Value::Own(place))
}

/// The function that adds a statement, in `renpy` and in `renkatsu`.
pub(crate) const REGISTER: &str = "register_statement";

/// The text in quotes that a function of a file begins with, its lines as
/// they are.
fn docstring_of(source: &str, function: &str) -> Option<String> {
    let lines = source.match_indices("def ").find(|(at, _)| {
        let named = source[at + 4..].trim_start().strip_prefix(function);
        named.is_some_and(|rest| rest.trim_start().starts_with('('))
    });
    let from = lines?.0;
    let tokens = tokens(source, from..source.len());
    let text = |t: &Token| &source[t.1..t.2];
    let mut depth = 0;
    let ends = tokens.iter().position(|t| {
        match text(t) {
            "(" | "[" | "{" => depth += 1,
            ")" | "]" | "}" => depth -= 1,
            _ => {}
        }
        t.0 == Kind::Sign && text(t) == ":" && depth == 0
    })?;
    let first = tokens.get(ends + 1).filter(|t| t.0 == Kind::Text)?;
    let text = text(first).trim_start_matches(|c| "rRbBuU".contains(c));
    let quotes = if text.len() >= 6 && (text.starts_with("\"\"\"") || text.starts_with("'''")) {
        3
    } else {
        1
    };
    text.get(quotes..text.len().checked_sub(quotes)?).map(str::to_owned)
}

/// The lines of a file that are run before the scripts are read: its
/// `python early` blocks.
pub fn early_code(name: &str, source: &str) -> String {
    fn walk(source: &str, block: &[Line], end: usize, starts: &[usize], out: &mut String) {
        let place = |line: u32| starts.get(line as usize - 1).copied().unwrap_or(source.len());
        for (i, line) in block.iter().enumerate() {
            let end = block.get(i + 1).map_or(end, |next| place(next.number));
            if line.text().starts_with("python early") {
                out.push_str(source[place(line.number)..end].trim_end());
                out.push('\n');
            } else {
                walk(source, &line.block, end, starts, out);
            }
        }
    }
    let mut out = String::new();
    if source.contains("early") {
        let file = ScriptFile::read(name, source);
        walk(source, &file.lines, source.len(), &line_starts(source), &mut out);
    }
    out
}

fn line_starts(source: &str) -> Vec<usize> {
    let next = source.match_indices('\n').map(|(i, _)| i + 1);
    std::iter::once(0).chain(next).collect()
}

/// Its first arguments, for those given without their names.
const ARGUMENTS: [&str; 8] = ["name", "parse", "lint", "execute", "predict", "next", "scry", "block"];

/// The statements a file adds, and what is wrong with how it does.
pub(crate) fn in_script(file: &ScriptFile, own: &mut Vec<OwnStatement>, wrong: &mut Vec<Diagnostic>) {
    if !file.source.contains(REGISTER) {
        return;
    }
    walk(file, &file.lines, u32::MAX, &line_starts(&file.source), own, wrong);
}

fn walk(
    file: &ScriptFile,
    block: &[Line],
    end: u32,
    starts: &[usize],
    own: &mut Vec<OwnStatement>,
    wrong: &mut Vec<Diagnostic>,
) {
    let place = |line: u32| starts.get(line as usize - 1).copied().unwrap_or(file.source.len());
    for (i, line) in block.iter().enumerate() {
        let end = block.get(i + 1).map_or(end, |next| next.number);
        let head = line.text();
        let python = head.starts_with("python") || (head.starts_with("init") && head.contains("python"));
        if !python {
            walk(file, &line.block, end, starts, own, wrong);
            continue;
        }
        let Some(first) = line.block.first() else { continue };
        let range = place(first.number)..place(end);
        let mut found = Vec::new();
        in_python(&file.name, &file.source, range, &mut found, wrong);
        if !head.starts_with("python early") {
            for o in found.iter().take(1) {
                let mut d = Diagnostic::new(
                    o.file.clone(),
                    o.line,
                    o.span,
                    "A statement is added too late here: that has to be in a 'python early' block, or in a Python file in Scripts.",
                );
                if let Some(words) = head.strip_suffix(':').filter(|w| *w == "init python") {
                    let span = line.source_span(0, words.len());
                    d.fixes
                        .push(Fix::new("Make it a 'python early' block", span, "python early"));
                }
                wrong.push(d);
            }
        }
        own.append(&mut found);
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Kind {
    Word,
    Text,
    Sign,
}

type Token = (Kind, usize, usize);

/// The words, texts and signs of some Python code.
fn tokens(source: &str, range: Range<usize>) -> Vec<Token> {
    let code = &source[..range.end];
    let mut out: Vec<Token> = Vec::new();
    let mut at = range.start;
    while let Some(c) = code[at..].chars().next() {
        let start = at;
        if c == '#' {
            at += code[at..].find('\n').unwrap_or(code.len() - at);
        } else if c == '"' || c == '\'' {
            at = string_end(code, at, c);
            // Its prefix belongs to it.
            let prefix = out.last().copied().filter(|t| t.0 == Kind::Word && t.2 == start);
            let prefix = prefix.filter(|t| code[t.1..t.2].chars().all(|c| "rRbBfFuU".contains(c)));
            if prefix.is_some() {
                out.pop();
            }
            out.push((Kind::Text, prefix.map_or(start, |t| t.1), at));
        } else if crate::source::is_word_char(c) {
            let word = |c: char| !crate::source::is_word_char(c);
            at += code[at..].find(word).unwrap_or(code.len() - at);
            out.push((Kind::Word, start, at));
        } else {
            at += c.len_utf8();
            if !c.is_whitespace() && c != '\\' {
                out.push((Kind::Sign, start, at));
            }
        }
    }
    out
}

fn string_end(code: &str, start: usize, quote: char) -> usize {
    let three: String = [quote; 3].iter().collect();
    let long = code[start..].starts_with(&three);
    let mut at = start + if long { 3 } else { 1 };
    while let Some(c) = code[at..].chars().next() {
        if c == '\\' {
            at += 1;
            at += code[at..].chars().next().map_or(0, char::len_utf8);
        } else if long && code[at..].starts_with(&three) {
            return at + 3;
        } else if !long && (c == quote || c == '\n') {
            return at + usize::from(c == quote);
        } else {
            at += c.len_utf8();
        }
    }
    at
}

/// The statements that some Python code adds.
pub(crate) fn in_python(
    file: &Arc<str>,
    source: &str,
    range: Range<usize>,
    own: &mut Vec<OwnStatement>,
    wrong: &mut Vec<Diagnostic>,
) {
    let tokens = tokens(source, range);
    let text = |t: &Token| &source[t.1..t.2];
    for (i, t) in tokens.iter().enumerate() {
        let opens = tokens.get(i + 1).is_some_and(|t| text(t) == "(");
        let defines = i > 0 && text(&tokens[i - 1]) == "def";
        if t.0 != Kind::Word || text(t) != REGISTER || !opens || defines {
            continue;
        }
        let given = arguments(source, &tokens[i + 2..]);
        let argument = |name: &str| given.iter().find(|(n, _)| *n == name).map(|(_, value)| *value);
        let line_of = |at: usize| source[..at].matches('\n').count() as u32 + 1;
        let mut tell = |at: &[Token], message: &str| {
            let (start, end) = match (at.first(), at.last()) {
                (Some(first), Some(last)) => (first.1, last.2),
                _ => (t.1, t.2),
            };
            let span = Span {
                start: start as u32,
                end: end as u32,
            };
            wrong.push(Diagnostic::new(file.clone(), line_of(start), span, message));
        };
        let value = argument("name").unwrap_or_default();
        let Some(name) = literal(source, value) else {
            tell(
                value,
                "The statement's name has to be written here in quotes, as Renkatsu reads it without running the code.",
            );
            continue;
        };
        let kind = argument("block").unwrap_or_default();
        let word = match kind {
            [one] if one.0 == Kind::Word => Some(text(one)),
            _ => literal(source, kind),
        };
        let block = match (kind, word) {
            ([], _) | (_, Some("False" | "None")) => BlockKind::No,
            (_, Some("True")) => BlockKind::Yes,
            (_, Some("possible")) => BlockKind::Possible,
            (_, Some("script")) => BlockKind::Script,
            (_, Some("script-possible")) => BlockKind::ScriptPossible,
            (_, Some("atl")) => BlockKind::Atl,
            (_, Some("atl-possible")) => BlockKind::AtlPossible,
            _ => {
                tell(
                    kind,
                    "The kind of block has to be written here: False, True, \"possible\", \"script\", \
                     \"script-possible\", \"atl\" or \"atl-possible\".",
                );
                BlockKind::Possible
            }
        };
        let mut statement = OwnStatement {
            name: name.split_whitespace().collect::<Vec<_>>().join(" "),
            block,
            file: file.clone(),
            line: line_of(value[0].1),
            span: Span {
                start: value[0].1 as u32,
                end: value[0].2 as u32,
            },
            functions: given
                .iter()
                .filter(|(name, _)| *name != "name" && *name != "block")
                .filter_map(|(name, value)| match value {
                    [one] if one.0 == Kind::Word => Some(((*name).to_owned(), text(one).to_owned())),
                    [first, .., last] => Some(((*name).to_owned(), source[first.1..last.2].to_owned())),
                    _ => None,
                })
                .filter(|(_, value)| value != "None")
                .collect(),
            about: String::new(),
            usage: Vec::new(),
        };
        statement.explain(source);
        own.push(statement);
    }
}

/// A call's arguments by their names, from after its bracket.
fn arguments<'a>(source: &'a str, tokens: &'a [Token]) -> Vec<(&'a str, &'a [Token])> {
    let text = |t: &Token| &source[t.1..t.2];
    let mut parts = Vec::new();
    let (mut depth, mut from) = (0, 0);
    for (i, t) in tokens.iter().enumerate() {
        if t.0 != Kind::Sign {
            continue;
        }
        match text(t) {
            "(" | "[" | "{" => depth += 1,
            ")" | "]" | "}" if depth > 0 => depth -= 1,
            ")" => {
                parts.push(&tokens[from..i]);
                break;
            }
            "," if depth == 0 => {
                parts.push(&tokens[from..i]);
                from = i + 1;
            }
            _ => {}
        }
    }
    let parts = parts.into_iter().filter(|p| !p.is_empty());
    let named = parts.enumerate().filter_map(|(i, part)| match part {
        [name, sign, value @ ..] if name.0 == Kind::Word && text(sign) == "=" => Some((text(name), value)),
        _ => Some((*ARGUMENTS.get(i)?, part)),
    });
    named.collect()
}

/// The text of a plain string.
fn literal<'a>(source: &'a str, value: &[Token]) -> Option<&'a str> {
    let [(Kind::Text, start, end)] = value else { return None };
    let text = &source[*start..*end];
    let quote = text.chars().next().filter(|c| "'\"".contains(*c))?;
    let inner = text.strip_prefix(quote)?.strip_suffix(quote)?;
    (!inner.contains(['\\', '\n', quote])).then_some(inner)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{Registry, Script};

    fn load(text: &str) -> Script {
        Script::load([("Story/a.rks", text)], &Registry::renkatsu())
    }

    #[test]
    fn a_statement_is_known_from_its_registration() {
        let text = "\
label start:
    I_don't_know \"It isn't one.\"
    quest \"Find it\" from sumire
    quest log:
        \"A line.\"
python early:
    # renpy.register_statement('not this')
    s = \"renpy.register_statement('nor this')\"
    def register_statement(name): pass
    renpy.register_statement('quest', parse=read, execute=lambda o: go(o, 1), label=None)
    renkatsu.register_statement(name=\"quest  log\", block='script',
        next=(after))
";
        let script = load(&text.replace("I_don't_know ", ""));
        assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
        let own: Vec<_> = script.own.iter().map(|o| (o.name.as_str(), o.block, o.line)).collect();
        assert_eq!(
            own,
            [("quest", BlockKind::No, 10), ("quest log", BlockKind::Script, 11)]
        );
        assert_eq!(
            script.own[0].functions,
            [
                ("parse".into(), "read".into()),
                ("execute".into(), "lambda o: go(o, 1)".into())
            ]
        );
    }

    #[test]
    fn a_registration_that_can_not_be_read_is_told() {
        let told = |text: &str| {
            let script = load(text);
            let told = script.diagnostics.iter().map(|d| (d.line, d.message.clone()));
            told.collect::<Vec<_>>()
        };
        let names = told("python early:\n    for n in ('a', 'b'):\n        renpy.register_statement(n, block=False)\n");
        assert_eq!(names.len(), 1);
        assert_eq!(names[0].0, 3);
        assert!(names[0].1.contains("in quotes"));
        let kinds = told("python early:\n    renpy.register_statement('a', block=kind)\n");
        assert!(kinds[0].1.contains("kind of block"), "{kinds:?}");
    }

    #[test]
    fn a_statement_added_late_has_a_fix() {
        let text = "init python:\n    renpy.register_statement('quest')\nlabel start:\n    quest one\n";
        let script = load(text);
        // Only that, not that the statement is unknown where it is used.
        assert_eq!(script.diagnostics.len(), 1, "{:?}", script.diagnostics);
        let fixed = script.diagnostics[0].fixes[0].apply(text);
        assert!(fixed.starts_with("python early:\n"));
        assert!(load(&fixed).diagnostics.is_empty());
    }

    #[test]
    fn a_statement_is_explained_by_what_is_written_about_it() {
        let text = r#"
def read(l):
    '''Reads it.'''
def start(quest, *, loud: dict = {}) -> None:
    """
    Starts a quest, and
    tells the player.

    quest "Find the cat"
    quest "Find the cat" from rin

    More about it.
    """
renpy.register_statement("quest", parse=read, execute=start)
# Ends the quest.
renpy.register_statement("quest end", execute=lambda o: None)
renpy.register_statement("quest log", parse=read)
renpy.register_statement("other", parse=elsewhere.read)
"#;
        let script = Script::load([("Scripts/a.py", text)], &Registry::renkatsu());
        let own: Vec<_> = script
            .own
            .iter()
            .map(|o| (o.about.as_str(), o.usage.join("|")))
            .collect();
        assert_eq!(
            own,
            [
                (
                    "Starts a quest, and tells the player.",
                    r#"quest "Find the cat"|quest "Find the cat" from rin"#.to_owned()
                ),
                ("Ends the quest.", String::new()),
                ("Reads it.", String::new()),
                ("", String::new()),
            ]
        );
    }

    #[test]
    fn the_code_run_early_is_found() {
        let text = "label start:\n    'Hi.'\npython early:\n    a = 1\n\n    b = 2\n\ninit python:\n    c = 3\n";
        assert_eq!(early_code("a.rks", text), "python early:\n    a = 1\n\n    b = 2\n");
        assert_eq!(early_code("a.rks", "label early:\n    pass\n"), "");
    }

    #[test]
    fn python_files_add_statements_too() {
        let files = [
            ("Story/a.rks", "label start:\n    quest one\n"),
            ("Scripts/quests.py", "import renpy\nrenpy.register_statement('quest')\n"),
        ];
        let script = Script::load(files, &Registry::renkatsu());
        assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
        assert_eq!(script.files.len(), 1);
        assert_eq!(&*script.own[0].file, "Scripts/quests.py");
    }
}
