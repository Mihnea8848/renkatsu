// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The third pass: a cursor over one block, as Ren'Py's `Lexer` class
//! (renpy/lexer.py). Statement parsers move it line by line and match
//! words, names, strings and numbers at its position.
//!
//! Python is never parsed. Where a statement holds Python, the cursor only
//! finds where it ends, by brackets and strings, and keeps the text
//! ([`PyExpr`]).
//!
//! Each matcher copies the regular expression Ren'Py uses for it; the
//! expression is quoted in the matcher's comment. As in Ren'Py, matching
//! first skips white space, and a failed match leaves the position after
//! that white space.

use std::sync::Arc;

use crate::blocks::Line;
use crate::source::{is_py_space, is_word_char, py_strip_range, Diagnostic, Fix, Span};

/// Words that are never names, because they would be read wrongly.
pub const KEYWORDS: &[&str] = &["as", "if", "in", "return", "with", "while"];

/// Words that end an image name in `show`, `scene` and `hide`.
pub const IMAGE_KEYWORDS: &[&str] = &["behind", "at", "onlayer", "with", "zorder", "transform"];

/// Python's operators, in the order Ren'Py tries them.
const OPERATORS: &[&str] = &[
    "<>", "<<", "<=", "<", ">>", ">=", ">", "!=", "==", "|", "^", "&", "+", "-", "**", "*", "//", "/", "%", "~", "@",
    ":=",
];

/// Python's word operators, matched as whole words.
const WORD_OPERATORS: &[&str] = &["or", "and", "not", "in", "is"];

/// Python text cut out of a statement, to be compiled when it runs.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PyExpr {
    pub text: String,
    pub file: Arc<str>,
    /// The line of the statement it is in.
    pub line: u32,
    /// Where the text is in the source.
    pub span: Span,
}

/// What a triple-quoted string holds.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum TripleString {
    /// A raw string (`r"""..."""`), as written.
    Raw(String),
    /// The paragraphs of a monologue, each one say line.
    Parts(Vec<String>),
}

/// A saved cursor position, to back up to.
#[derive(Clone, Copy, Debug)]
pub struct Checkpoint<'a> {
    line: isize,
    current: Option<&'a Line>,
    pos: usize,
}

/// A cursor over one block of lines.
#[derive(Clone, Debug)]
pub struct Lexer<'a> {
    file: Arc<str>,
    block: &'a [Line],
    /// The index of the current line; -1 before the first.
    line: isize,
    /// The last line [`Lexer::advance`] reached. Errors after the block's
    /// end point at it, as in Ren'Py.
    current: Option<&'a Line>,
    /// True once the cursor has moved past the last line.
    pub eob: bool,
    pos: usize,
    /// Whether the block is under an `init` statement.
    pub init: bool,
    /// The priority that `define` and similar statements get.
    pub init_offset: i32,
    /// The global label that `.local` label names belong to.
    pub global_label: Option<String>,
    /// What splits a triple-quoted monologue into say lines; empty for
    /// none. Ren'Py's default is a blank line.
    pub monologue_delimiter: String,
}

fn is_name_start(c: char) -> bool {
    c.is_ascii_alphabetic() || c == '_' || ('\u{a0}'..='\u{fffd}').contains(&c)
}

fn is_name_char(c: char) -> bool {
    is_name_start(c) || c.is_ascii_digit()
}

fn is_image_word_char(c: char) -> bool {
    is_name_char(c) || c == '-'
}

fn run_len(s: &str, f: impl Fn(char) -> bool) -> usize {
    s.find(|c: char| !f(c)).unwrap_or(s.len())
}

fn digits_len(s: &str) -> usize {
    run_len(s, |c| c.is_ascii_digit())
}

/// `r?Q([^\\Q]|\\.)*Q` for one quote `q`.
fn scan_quoted(rest: &str, q: char) -> Option<usize> {
    let start = usize::from(rest.starts_with('r') && rest[1..].starts_with(q));
    if !rest[start..].starts_with(q) {
        return None;
    }
    let body = start + 1;
    let mut it = rest[body..].char_indices();
    while let Some((i, c)) = it.next() {
        if c == '\\' {
            it.next()?;
        } else if c == q {
            return Some(body + i + 1);
        }
    }
    None
}

/// `r?QQQ([^\\Q]|\\.|Q(?!QQ))*QQQ` for one quote `q`.
fn scan_triple_quoted(rest: &str, q: char) -> Option<usize> {
    let qqq: String = [q, q, q].iter().collect();
    let start = usize::from(rest.starts_with('r') && rest[1..].starts_with(&qqq));
    if !rest[start..].starts_with(&qqq) {
        return None;
    }
    let body = start + 3;
    let mut it = rest[body..].char_indices();
    while let Some((i, c)) = it.next() {
        if c == '\\' {
            it.next()?;
        } else if c == q && rest[body + i..].starts_with(&qqq) {
            return Some(body + i + 3);
        }
    }
    None
}

/// Ren'Py's string escapes: `\\(u([0-9a-fA-F]{1,4})|.)`. `\{`, `\[` and
/// `\%` stay escaped for the text tags and interpolation that read the
/// text later.
fn unescape(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut chars = s.chars().peekable();
    while let Some(c) = chars.next() {
        if c != '\\' {
            out.push(c);
            continue;
        }
        match chars.peek().copied() {
            None | Some('\n') => out.push('\\'),
            Some('u') => {
                chars.next();
                let mut hex = String::new();
                while hex.len() < 4 {
                    match chars.peek() {
                        Some(h) if h.is_ascii_hexdigit() => {
                            hex.push(*h);
                            chars.next();
                        }
                        _ => break,
                    }
                }
                if !hex.is_empty() {
                    let n = u32::from_str_radix(&hex, 16).unwrap();
                    out.push(char::from_u32(n).unwrap_or('\u{fffd}'));
                }
            }
            Some(n) => {
                chars.next();
                match n {
                    '{' => out.push_str("{{"),
                    '[' => out.push_str("[["),
                    '%' => out.push_str("%%"),
                    'n' => out.push('\n'),
                    _ => out.push(n),
                }
            }
        }
    }
    out
}

/// Replaces each run of the characters in `set` with one space.
fn collapse(s: &str, set: &[char]) -> String {
    let mut out = String::with_capacity(s.len());
    let mut in_run = false;
    for c in s.chars() {
        if set.contains(&c) {
            if !in_run {
                out.push(' ');
            }
            in_run = true;
        } else {
            out.push(c);
            in_run = false;
        }
    }
    out
}

impl<'a> Lexer<'a> {
    pub fn new(file: Arc<str>, block: &'a [Line]) -> Lexer<'a> {
        Lexer {
            file,
            block,
            line: -1,
            current: None,
            eob: false,
            pos: 0,
            init: false,
            init_offset: 0,
            global_label: None,
            monologue_delimiter: "\n\n".into(),
        }
    }

    pub fn file(&self) -> &Arc<str> {
        &self.file
    }

    /// The current line, once [`Lexer::advance`] has reached one.
    pub fn current(&self) -> Option<&'a Line> {
        self.current
    }

    /// The current line's text, without its indentation.
    pub fn text(&self) -> &'a str {
        self.current.map_or("", |l| l.text())
    }

    /// The current line's number; 0 before the first line.
    pub fn number(&self) -> u32 {
        self.current.map_or(0, |l| l.number)
    }

    /// The current line's block.
    pub fn subblock(&self) -> &'a [Line] {
        self.current.map_or(&[], |l| &l.block)
    }

    /// The byte position in [`Lexer::text`].
    pub fn pos(&self) -> usize {
        self.pos
    }

    pub fn set_pos(&mut self, pos: usize) {
        self.pos = pos.min(self.text().len());
    }

    /// The index of the current line in the block; -1 before the first.
    pub fn line_index(&self) -> isize {
        self.line
    }

    /// The source range of the current line's text, without comments.
    pub fn line_span(&self) -> Span {
        self.current
            .map_or_else(Span::default, |l| l.source_span(0, l.text().len()))
    }

    /// Moves to the next line. False once past the last line.
    pub fn advance(&mut self) -> bool {
        self.line += 1;
        let Some(line) = self.block.get(self.line as usize) else {
            self.eob = true;
            return false;
        };
        self.current = Some(line);
        self.pos = 0;
        true
    }

    /// Moves back to the end of the previous line.
    pub fn unadvance(&mut self) {
        self.line -= 1;
        self.eob = false;
        self.current = usize::try_from(self.line).ok().and_then(|i| self.block.get(i));
        self.pos = self.text().len();
    }

    pub fn checkpoint(&self) -> Checkpoint<'a> {
        Checkpoint {
            line: self.line,
            current: self.current,
            pos: self.pos,
        }
    }

    pub fn revert(&mut self, c: Checkpoint<'a>) {
        self.line = c.line;
        self.current = c.current;
        self.pos = c.pos;
        self.eob = self.line >= self.block.len() as isize;
    }

    /// A cursor over the current line's block, with this cursor's
    /// settings. `init` also marks it as under `init`.
    pub fn subblock_lexer(&self, init: bool) -> Lexer<'a> {
        Lexer {
            file: self.file.clone(),
            block: self.subblock(),
            line: -1,
            current: None,
            eob: false,
            pos: 0,
            init: self.init || init,
            init_offset: self.init_offset,
            global_label: self.global_label.clone(),
            monologue_delimiter: self.monologue_delimiter.clone(),
        }
    }

    fn rest_text(&self) -> &'a str {
        &self.text()[self.pos..]
    }

    /// The word, the text in quotes or the sign at the position, after
    /// spaces; nothing at the end of the line.
    fn token(&self) -> (usize, usize) {
        let text = self.text();
        let end = text.trim_end().len();
        let pos = self.pos.min(end);
        let start = pos + (text[pos..end].len() - text[pos..end].trim_start().len());
        let rest = &text[start..end];
        let length = match rest.chars().next() {
            None => 0,
            Some(q @ ('"' | '\'' | '`')) => rest[1..].find([q, '\n']).map_or(1, |n| n + 2),
            Some(c) if is_word_char(c) => run_len(rest, is_word_char),
            Some(c) => c.len_utf8(),
        };
        (start, start + length)
    }

    /// The text of the word or sign at the position.
    pub fn here(&self) -> Option<&'a str> {
        let (start, end) = self.token();
        (end > start).then(|| &self.text()[start..end])
    }

    /// The end of the line's text in the source.
    pub fn end(&self) -> Span {
        let line = self.current;
        line.map_or_else(Span::default, |l| Span::at(l.source_offset(l.text().trim_end().len())))
    }

    /// An error for something that should be at the position.
    pub fn missing(&self, what: &str) -> Diagnostic {
        match self.here() {
            None => self.error(format!("{what} is missing here.")),
            Some(word) if KEYWORDS.contains(&word) && what.contains("name") => self.error(format!(
                "'{word}' is a word of the script language, so it cannot be a name."
            )),
            Some(word) => self.error(format!("{what} is expected here, not '{word}'.")),
        }
    }

    /// An error about the word just read.
    pub fn error_before(&self, message: impl Into<String>) -> Diagnostic {
        let mut d = self.error(message);
        if let Some(line) = self.current {
            let read = self.text()[..self.pos].trim_end();
            let start = read.trim_end_matches(is_word_char).len();
            d.span = line.source_span(start, read.len());
        }
        d
    }

    /// An error at the current position.
    pub fn error(&self, message: impl Into<String>) -> Diagnostic {
        let line = self
            .current
            .or_else(|| if self.line == -1 { self.block.first() } else { None });
        let (number, span) = match line {
            Some(l) => {
                let (start, end) = self.token();
                (l.number, l.source_span(start, end))
            }
            None => (0, Span::default()),
        };
        Diagnostic::new(self.file.clone(), number, span, message)
    }

    /// Matches at the position without skipping white space. `f` gives
    /// the length matched at the start of the rest of the line.
    fn match_here(&mut self, f: impl FnOnce(&'a str) -> Option<usize>) -> Option<&'a str> {
        if self.eob || self.pos >= self.text().len() {
            return None;
        }
        let rest = self.rest_text();
        let n = f(rest)?;
        self.pos += n;
        Some(&rest[..n])
    }

    /// Skips white space, then matches as [`Lexer::match_here`].
    fn match_with(&mut self, f: impl FnOnce(&'a str) -> Option<usize>) -> Option<&'a str> {
        self.skip_whitespace();
        self.match_here(f)
    }

    /// `(\s+|\\\n)+`: skips white space and backslash line joins.
    pub fn skip_whitespace(&mut self) {
        if self.eob {
            return;
        }
        let text = self.text();
        loop {
            let rest = &text[self.pos..];
            if let Some(c) = rest.chars().next().filter(|c| is_py_space(*c)) {
                self.pos += c.len_utf8();
            } else if rest.starts_with("\\\n") {
                self.pos += 2;
            } else {
                break;
            }
        }
    }

    /// Matches the literal text `lit`.
    pub fn match_str(&mut self, lit: &str) -> bool {
        self.match_with(|r| r.starts_with(lit).then_some(lit.len())).is_some()
    }

    /// Matches `word` as a whole word.
    pub fn keyword(&mut self, word: &str) -> bool {
        let old = self.pos;
        if self.word() == Some(word) {
            return true;
        }
        self.pos = old;
        false
    }

    /// True if only white space is left on the line.
    pub fn eol(&mut self) -> bool {
        self.skip_whitespace();
        self.eob || self.pos >= self.text().len()
    }

    pub fn expect_eol(&mut self) -> Result<(), Diagnostic> {
        if !self.eol() {
            return Err(crate::help::too_much(self));
        }
        Ok(())
    }

    /// An error if the line has a block, for statements that take none.
    pub fn expect_noblock(&self, _stmt: &str) -> Result<(), Diagnostic> {
        if !self.subblock().is_empty() {
            let mut ll = self.subblock_lexer(false);
            ll.advance();
            let message = "This line is further in than the one above it, which takes no lines under it.";
            let mut d = ll.error(message);
            let deeper = self.subblock()[0]
                .indent
                .saturating_sub(self.current.map_or(0, |l| l.indent));
            let mut edits = Vec::new();
            shift(self.subblock(), &mut |at| {
                edits.push((Span::new(at, at + deeper as usize), String::new()));
            });
            d.fixes.push(Fix {
                label: "Remove the indentation".into(),
                edits,
            });
            return Err(d);
        }
        Ok(())
    }

    /// An error if the line has no block, for statements that need one.
    pub fn expect_block(&self, stmt: &str) -> Result<(), Diagnostic> {
        if self.subblock().is_empty() {
            let end = self.end();
            let mut d = self.error(format!("The {stmt} needs lines under it, further in."));
            d.span = end;
            // The lines below may have been meant for it.
            let line = self.line.max(0) as usize;
            let next = self.block.get(line + 1);
            let own = |l: &Line| {
                let word = l
                    .text()
                    .trim_start()
                    .split(|c| !is_word_char(c))
                    .next()
                    .unwrap_or_default();
                !matches!(
                    word,
                    "label"
                        | "define"
                        | "default"
                        | "init"
                        | "screen"
                        | "image"
                        | "transform"
                        | "style"
                        | "elif"
                        | "else"
                )
            };
            if next.is_some_and(own) {
                let mut edits = Vec::new();
                shift(&self.block[line + 1..line + 2], &mut |at| {
                    edits.push((Span::at(at), "    ".to_owned()));
                });
                d.fixes.push(Fix {
                    label: "Indent the line below".into(),
                    edits,
                });
            }
            let indent = " ".repeat(self.current.map_or(0, |l| l.indent as usize) + 4);
            d.fixes.push(Fix::new("Add 'pass'", end, format!("\n{indent}pass")));
            return Err(d);
        }
        Ok(())
    }

    pub fn has_block(&self) -> bool {
        !self.subblock().is_empty()
    }

    /// A string in single quotes of any kind (`"`, `'`, or a backtick),
    /// with its escapes read and runs of spaces and newlines made one
    /// space. A raw string (`r"..."`) is kept as written.
    pub fn string(&mut self) -> Option<String> {
        let s = ['"', '\'', '`']
            .iter()
            .find_map(|q| self.match_with(|r| scan_quoted(r, *q)))?;
        let (raw, s) = match s.strip_prefix('r') {
            Some(s) => (true, s),
            None => (false, s),
        };
        let s = &s[1..s.len() - 1];
        if raw {
            return Some(s.to_string());
        }
        Some(unescape(&collapse(s, &[' ', '\n'])))
    }

    /// A triple-quoted string. A monologue is split into say lines at the
    /// monologue delimiter.
    pub fn triple_string(&mut self) -> Option<TripleString> {
        let s = ['"', '\'', '`']
            .iter()
            .find_map(|q| self.match_with(|r| scan_triple_quoted(r, *q)))?;
        let (raw, s) = match s.strip_prefix('r') {
            Some(s) => (true, s),
            None => (false, s),
        };
        let s = &s[3..s.len() - 3];
        if raw {
            return Some(TripleString::Raw(s.to_string()));
        }
        // ` *\n *` becomes a plain newline.
        let pieces: Vec<&str> = s.split('\n').collect();
        let last = pieces.len() - 1;
        let s = pieces
            .iter()
            .enumerate()
            .map(|(i, p)| {
                let p = if i > 0 { p.trim_start_matches(' ') } else { p };
                if i < last {
                    p.trim_end_matches(' ')
                } else {
                    p
                }
            })
            .collect::<Vec<_>>()
            .join("\n");
        let mondel = self.monologue_delimiter.as_str();
        let paragraphs: Vec<&str> = if mondel.is_empty() {
            vec![&s]
        } else {
            s.split(mondel).collect()
        };
        let mut parts = Vec::new();
        for p in paragraphs {
            let p = p.trim_matches(is_py_space);
            if p.is_empty() {
                continue;
            }
            let p = if mondel.is_empty() {
                collapse(p, &[' '])
            } else {
                collapse(p, &[' ', '\n'])
            };
            parts.push(unescape(&p));
        }
        Some(TripleString::Parts(parts))
    }

    /// `(\+|\-)?\d+`
    pub fn integer(&mut self) -> Option<&'a str> {
        self.match_with(|r| {
            let sign = usize::from(r.starts_with(['+', '-']));
            let n = digits_len(&r[sign..]);
            (n > 0).then_some(sign + n)
        })
    }

    /// `(\+|\-)?(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?`
    pub fn float(&mut self) -> Option<&'a str> {
        self.match_with(|r| {
            let mut i = usize::from(r.starts_with(['+', '-']));
            let int = digits_len(&r[i..]);
            if int > 0 {
                i += int;
                if r[i..].starts_with('.') {
                    i += 1;
                    i += digits_len(&r[i..]);
                }
            } else if r[i..].starts_with('.') && digits_len(&r[i + 1..]) > 0 {
                i += 1 + digits_len(&r[i + 1..]);
            } else {
                return None;
            }
            if r[i..].starts_with(['e', 'E']) {
                let mut j = i + 1;
                if r[j..].starts_with(['+', '-']) {
                    j += 1;
                }
                let exp = digits_len(&r[j..]);
                if exp > 0 {
                    i = j + exp;
                }
            }
            Some(i)
        })
    }

    /// `\w+`: the characters of an md5 hash, and then some.
    pub fn hash(&mut self) -> Option<&'a str> {
        self.match_with(|r| Some(run_len(r, is_word_char)).filter(|n| *n > 0))
    }

    /// A name, which may be a keyword.
    pub fn word(&mut self) -> Option<&'a str> {
        self.match_with(|r| {
            let first = r.chars().next()?;
            is_name_start(first).then(|| first.len_utf8() + run_len(&r[first.len_utf8()..], is_name_char))
        })
    }

    /// True if a quote follows the position, so that `r`, `u` or `ur`
    /// just read was a string prefix.
    fn quote_follows(&self) -> bool {
        self.rest_text().starts_with(['"', '\'', '`'])
    }

    /// A name that is not a keyword.
    pub fn name(&mut self) -> Option<&'a str> {
        let old = self.pos;
        let rv = self.word()?;
        if matches!(rv, "r" | "u" | "ur") && self.quote_follows() {
            self.pos = old;
            return None;
        }
        if KEYWORDS.contains(&rv) {
            self.pos = old;
            return None;
        }
        Some(rv)
    }

    /// Sets the global label that `.local` names belong to.
    pub fn set_global_label(&mut self, label: &str) {
        if !label.is_empty() && !label.starts_with('.') {
            self.global_label = Some(label.split('.').next().unwrap().to_string());
        }
    }

    /// A label name: `global`, `global.local` or `.local`. Returned as
    /// `global` or `global.local`.
    pub fn label_name(&mut self) -> Option<String> {
        let old = self.pos;
        let (global, local) = match self.name() {
            None => {
                if !self.match_str(".") || self.global_label.is_none() {
                    self.pos = old;
                    return None;
                }
                let global = self.global_label.clone().unwrap();
                let Some(local) = self.name() else {
                    self.pos = old;
                    return None;
                };
                (global, Some(local))
            }
            Some(global) => {
                if self.match_str(".") {
                    let Some(local) = self.name() else {
                        self.pos = old;
                        return None;
                    };
                    (global.to_string(), Some(local))
                } else {
                    (global.to_string(), None)
                }
            }
        };
        Some(match local {
            Some(local) => format!("{global}.{local}"),
            None => global,
        })
    }

    /// A label name where a label is declared. Ren'Py 8.3 wanted a full
    /// name's global part to be the current global label; since 8.5
    /// `label a.b:` may be anywhere, as here.
    pub fn label_name_declare(&mut self) -> Option<String> {
        self.label_name()
    }

    /// One word of an image name: letters, digits, `_` and `-`.
    pub fn image_name_component(&mut self) -> Option<&'a str> {
        let old = self.pos;
        let rv = self.match_with(|r| Some(run_len(r, is_image_word_char)).filter(|n| *n > 0))?;
        if matches!(rv, "r" | "u") && self.quote_follows() {
            self.pos = old;
            return None;
        }
        if KEYWORDS.contains(&rv) || IMAGE_KEYWORDS.contains(&rv) {
            self.pos = old;
            return None;
        }
        Some(rv)
    }

    /// Skips a Python string, with any `u`, `r` or `f` prefix. False,
    /// and the position kept, if none is here.
    pub fn python_string(&mut self) -> Result<bool, Diagnostic> {
        if self.eol() {
            return Ok(false);
        }
        let old = self.pos;
        // `[urfURF]*("""|'''|"|')`
        let start = self.match_with(|r| {
            let p = run_len(r, |c| "urfURF".contains(c));
            ["\"\"\"", "'''", "\"", "'"]
                .iter()
                .find(|q| r[p..].starts_with(**q))
                .map(|q| p + q.len())
        });
        let Some(start) = start else {
            self.pos = old;
            return Ok(false);
        };
        let delim = start.trim_start_matches(|c| "urfURF".contains(c));
        loop {
            if self.eol() {
                return Err(self.error("The text in quotes does not end on this line."));
            }
            if self.match_str(delim) {
                break;
            }
            if self.match_str("\\") {
                if let Some(c) = self.rest_text().chars().next() {
                    self.pos += c.len_utf8();
                }
                continue;
            }
            // `.[^'"\\]*`
            self.match_with(|r| {
                let first = r.chars().next()?.len_utf8();
                Some(first + run_len(&r[first..], |c| !matches!(c, '\'' | '"' | '\\')))
            });
        }
        Ok(true)
    }

    /// One or more names joined by dots.
    pub fn dotted_name(&mut self) -> Result<Option<String>, Diagnostic> {
        let Some(first) = self.name() else {
            return Ok(None);
        };
        let mut rv = first.to_string();
        while self.match_str(".") {
            let Some(n) = self.name() else {
                return Err(self.missing("A name after the dot"));
            };
            rv.push('.');
            rv.push_str(n);
        }
        Ok(Some(rv))
    }

    /// Python text from `start` to `end` in the line, stripped.
    pub(crate) fn expr(&self, start: usize, end: usize) -> PyExpr {
        let (start, end) = py_strip_range(self.text(), start, end);
        PyExpr {
            text: self.text()[start..end].to_string(),
            file: self.file.clone(),
            line: self.number(),
            span: self.current.map_or_else(Span::default, |l| l.source_span(start, end)),
        }
    }

    /// Python up to, not including, one of the characters in `delim`,
    /// outside brackets and strings. Returns its range on the line.
    fn delimited_range(&mut self, delim: &str) -> Result<(usize, usize), Diagnostic> {
        let start = self.pos;
        while !self.eol() {
            let c = self.rest_text().chars().next().unwrap();
            if delim.contains(c) {
                return Ok((start, self.pos));
            }
            if c == '\'' || c == '"' {
                self.python_string()?;
                continue;
            }
            if self.parenthesised_python()? {
                continue;
            }
            self.pos += c.len_utf8();
        }
        if delim.contains(':') {
            return Err(crate::help::colon(self));
        }
        Err(self.error(format!("'{delim}' is missing before the end of this line.")))
    }

    /// Python up to one of the characters in `delim`, unstripped.
    pub fn delimited_python(&mut self, delim: &str) -> Result<PyExpr, Diagnostic> {
        let (start, end) = self.delimited_range(delim)?;
        let mut e = self.expr(start, start);
        e.text = self.text()[start..end].to_string();
        e.span = self.current.map_or_else(Span::default, |l| l.source_span(start, end));
        Ok(e)
    }

    /// Python up to one of the characters in `delim`, stripped.
    pub fn delimited_python_stripped(&mut self, delim: &str) -> Result<PyExpr, Diagnostic> {
        let (start, end) = self.delimited_range(delim)?;
        Ok(self.expr(start, end))
    }

    /// Python up to a colon.
    pub fn python_expression(&mut self) -> Result<PyExpr, Diagnostic> {
        let (start, end) = self.delimited_range(":")?;
        if start == end {
            return Err(self.missing("A condition or a value"));
        }
        Ok(self.expr(start, end))
    }

    /// Skips Python in brackets, if a bracket is at the position.
    pub fn parenthesised_python(&mut self) -> Result<bool, Diagnostic> {
        let close = match self.rest_text().chars().next() {
            Some('(') => ")",
            Some('[') => "]",
            Some('{') => "}",
            _ => return Ok(false),
        };
        self.pos += 1;
        self.delimited_range(close)?;
        self.pos += 1;
        Ok(true)
    }

    /// Ren'Py's simple expression: names, strings, numbers and brackets,
    /// with dots, calls and subscripts after them, joined by operators.
    /// `comma` also joins by commas. `image` stops at the words that end
    /// an image name.
    pub fn simple_expression(
        &mut self,
        comma: bool,
        operator: bool,
        image: bool,
    ) -> Result<Option<PyExpr>, Diagnostic> {
        let start = self.pos;
        loop {
            while self.match_operator() {}
            if self.eol() {
                break;
            }
            let found = self.python_string()?
                || (if image { self.image_lex_name() } else { self.name() }).is_some()
                || self.float().is_some()
                || self.parenthesised_python()?;
            if !found {
                break;
            }
            loop {
                self.skip_whitespace();
                if self.eol() {
                    break;
                }
                if self.match_str(".") {
                    if self.word().is_none() {
                        return Err(self.missing("A name after the dot"));
                    }
                    continue;
                }
                if self.parenthesised_python()? {
                    continue;
                }
                break;
            }
            if operator && self.match_operator() {
                continue;
            }
            if comma && self.match_str(",") {
                continue;
            }
            break;
        }
        let e = self.expr(start, self.pos);
        Ok((!e.text.is_empty()).then_some(e))
    }

    fn image_lex_name(&mut self) -> Option<&'a str> {
        let old = self.pos;
        let n = self.name()?;
        if IMAGE_KEYWORDS.contains(&n) {
            self.pos = old;
            return None;
        }
        Some(n)
    }

    fn match_operator(&mut self) -> bool {
        let text = self.text();
        let pos = self.pos;
        self.match_with(|r| {
            if let Some(op) = OPERATORS.iter().find(|op| r.starts_with(**op)) {
                return Some(op.len());
            }
            let before_ok = text[..pos].chars().next_back().is_none_or(|c| !is_word_char(c));
            let ws_skipped = text.len() - r.len() != pos;
            WORD_OPERATORS
                .iter()
                .find(|w| {
                    r.starts_with(**w)
                        && r[w.len()..].chars().next().is_none_or(|c| !is_word_char(c))
                        && (ws_skipped || before_ok)
                })
                .map(|w| w.len())
        })
        .is_some()
    }

    /// Simple expressions separated by commas.
    pub fn comma_expression(&mut self) -> Result<Option<PyExpr>, Diagnostic> {
        self.simple_expression(true, true, false)
    }

    /// The speaker part of a say statement.
    pub fn say_expression(&mut self) -> Result<Option<PyExpr>, Diagnostic> {
        self.simple_expression(false, false, false)
    }

    /// The rest of the line, as Python.
    pub fn rest(&mut self) -> PyExpr {
        self.skip_whitespace();
        let start = self.pos;
        self.pos = self.text().len();
        self.expr(start, self.pos)
    }

    /// The rest of the line, as text.
    pub fn rest_statement(&mut self) -> String {
        let start = self.pos;
        self.pos = self.text().len();
        self.expr(start, self.pos).text
    }

    /// The current line's block as Python code, indented as written.
    /// Blank lines are put in so that line numbers in it match the file.
    pub fn python_block(&self) -> String {
        fn process(block: &[Line], indent: &str, rv: &mut String, line: &mut u32) {
            for l in block {
                while *line < l.number {
                    rv.push_str(indent);
                    rv.push('\n');
                    *line += 1;
                }
                let text = format!("{indent}{}\n", l.text());
                *line += text.matches('\n').count() as u32;
                rv.push_str(&text);
                process(&l.block, &format!("{indent}    "), rv, line);
            }
        }
        let mut rv = String::new();
        let mut line = self.number();
        process(self.subblock(), "", &mut rv, &mut line);
        rv
    }
}

/// Gives the place where each line of a block starts, inner ones too.
fn shift(lines: &[Line], edit: &mut impl FnMut(usize)) {
    for l in lines {
        edit(l.span.start as usize);
        shift(&l.block, edit);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ScriptFile;

    fn with_line<T>(src: &str, f: impl FnOnce(&mut Lexer) -> T) -> T {
        let file = ScriptFile::read("t.rpy", src);
        assert!(file.diagnostics.is_empty(), "{:?}", file.diagnostics);
        let mut l = file.lexer();
        assert!(l.advance());
        f(&mut l)
    }

    #[test]
    fn words_names_and_keywords() {
        with_line("label start_ä if r\"x\"\n", |l| {
            assert!(l.keyword("label"));
            assert_eq!(l.name(), Some("start_ä"));
            assert_eq!(l.name(), None, "if is a keyword");
            assert!(l.keyword("if"));
            assert_eq!(l.name(), None, "r before a quote is a prefix");
            assert_eq!(l.string().as_deref(), Some("x"));
            assert!(l.eol());
        });
    }

    #[test]
    fn strings_read_escapes_and_collapse_spaces() {
        with_line("\"a  b\\n \\\"c\\\" \\{d \\u00e9\\u!\" 'e' `f` r\"\\n\"\n", |l| {
            assert_eq!(l.string().as_deref(), Some("a b\n \"c\" {{d é!"));
            assert_eq!(l.string().as_deref(), Some("e"));
            assert_eq!(l.string().as_deref(), Some("f"));
            assert_eq!(l.string().as_deref(), Some("\\n"));
        });
        with_line("\"one\n    two\"\n", |l| {
            assert_eq!(l.string().as_deref(), Some("one two"));
        });
    }

    #[test]
    fn monologues_split_at_blank_lines() {
        with_line(
            "\"\"\"\n    First  line\n    goes on.\n\n    Second.\n    \"\"\"\n",
            |l| {
                assert_eq!(
                    l.triple_string(),
                    Some(TripleString::Parts(vec![
                        "First line goes on.".into(),
                        "Second.".into()
                    ]))
                );
            },
        );
    }

    #[test]
    fn numbers() {
        with_line("-12 3.5e+2 .5 7e x\n", |l| {
            assert_eq!(l.integer(), Some("-12"));
            assert_eq!(l.float(), Some("3.5e+2"));
            assert_eq!(l.float(), Some(".5"));
            assert_eq!(l.float(), Some("7"));
            assert_eq!(l.word(), Some("e"));
            assert_eq!(l.integer(), None);
        });
    }

    #[test]
    fn label_names() {
        with_line("a.b .c d.e\n", |l| {
            l.set_global_label("a");
            assert_eq!(l.label_name_declare().as_deref(), Some("a.b"));
            assert_eq!(l.label_name().as_deref(), Some("a.c"));
            assert_eq!(
                l.label_name_declare().as_deref(),
                Some("d.e"),
                "anywhere, as Ren'Py 8.5"
            );
        });
    }

    #[test]
    fn python_ends_at_its_delimiter() {
        with_line("if x[\":\"] and f(a, ':') or {1: 2}: rest\n", |l| {
            assert!(l.keyword("if"));
            let e = l.python_expression().unwrap();
            assert_eq!(e.text, "x[\":\"] and f(a, ':') or {1: 2}");
            assert!(l.match_str(":"));
        });
        with_line("$ x = (1,\n     2)\n", |l| {
            assert!(l.match_str("$"));
            assert_eq!(l.rest().text, "x = (1,\n     2)");
        });
    }

    #[test]
    fn simple_expressions_stop_where_ren_py_stops() {
        with_line("e.name(1)[0] \"Hi\" with dissolve\n", |l| {
            assert_eq!(l.say_expression().unwrap().unwrap().text, "e.name(1)[0]");
            assert_eq!(l.string().as_deref(), Some("Hi"));
            assert!(l.keyword("with"));
            assert_eq!(
                l.simple_expression(false, true, false).unwrap().unwrap().text,
                "dissolve"
            );
        });
        with_line("a + not b, c if d\n", |l| {
            assert_eq!(l.comma_expression().unwrap().unwrap().text, "a + not b, c");
            assert!(l.keyword("if"));
        });
        with_line("bg at left\n", |l| {
            assert_eq!(l.simple_expression(false, true, true).unwrap().unwrap().text, "bg");
            assert!(l.keyword("at"));
        });
    }

    #[test]
    fn python_block_keeps_line_numbers() {
        let file = ScriptFile::read("t.rpy", "init python:\n    a = 1\n\n    if a:\n        b = 2\n");
        let mut l = file.lexer();
        l.advance();
        assert_eq!(l.python_block(), "\na = 1\n\nif a:\n    b = 2\n");
    }

    #[test]
    fn errors_point_at_the_position() {
        let src = "label a:\n    $ f(\"x)\n";
        let file = ScriptFile::read("t.rpy", src);
        // The string never ends, so the logical line never ends.
        assert_eq!(file.diagnostics.len(), 1);
        let file = ScriptFile::read("t.rpy", "label a:\n    jump b c\n");
        let mut l = file.lexer();
        l.advance();
        let mut l = l.subblock_lexer(false);
        l.advance();
        assert!(l.keyword("jump"));
        l.name();
        let e = l.expect_eol().unwrap_err();
        assert_eq!(e.line, 2);
        assert_eq!(e.span.start as usize, "label a:\n    jump b ".len());
        let ok = ScriptFile::read("t.rpy", "pass\n    x\n");
        let mut l = ok.lexer();
        l.advance();
        assert!(l
            .expect_noblock("pass")
            .unwrap_err()
            .message
            .contains("takes no lines under it"));
    }
}
