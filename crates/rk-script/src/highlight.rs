// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What each piece of a script is, for an editor to colour. It reads the
//! text by itself, line by line, so that a script with errors, or one
//! being typed, is coloured too. It never runs anything.

use crate::source::{is_word_char, Span};
use crate::statements::Registry;

/// What a piece of a script is.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Token {
    /// The words that start a statement, its clauses, and Python's own.
    Keyword,
    /// Who speaks.
    Speaker,
    /// The name a statement makes or goes to: a label, a variable.
    Name,
    String,
    /// `{b}` in a string.
    Tag,
    /// `[name]` in a string.
    Field,
    Number,
    Comment,
}

/// Words that start a clause of a statement.
const CLAUSES: &[&str] = &[
    "as",
    "at",
    "behind",
    "blend",
    "channel",
    "color",
    "ease",
    "expression",
    "eyes",
    "fadein",
    "fadeout",
    "fov",
    "from",
    "if",
    "if_changed",
    "intensity",
    "loop",
    "move",
    "neck",
    "noloop",
    "now",
    "off",
    "on",
    "once",
    "onlayer",
    "over",
    "python",
    "set",
    "speed",
    "to",
    "volume",
    "wait",
    "with",
    "zorder",
];

const PYTHON: &[&str] = &[
    "False", "None", "True", "and", "as", "assert", "break", "class", "continue", "def", "del", "elif", "else",
    "except", "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "nonlocal", "not", "or",
    "pass", "raise", "return", "try", "while", "with", "yield",
];

/// The pieces of `source` that are not plain text, in order.
pub fn highlight(source: &str, registry: &Registry) -> Vec<(Span, Token)> {
    let mut s = Scanner {
        source,
        pos: 0,
        out: Vec::new(),
    };
    // The indentation of the statement whose block is Python, or a screen.
    let mut python: Option<usize> = None;
    let mut screen: Option<usize> = None;
    while s.pos < source.len() {
        let indent = s.spaces();
        match s.peek() {
            None => break,
            Some('\n') => {
                s.pos += 1;
                continue;
            }
            Some('#') => {
                s.comment();
                continue;
            }
            _ => {}
        }
        python = python.filter(|i| indent > *i);
        screen = screen.filter(|i| indent > *i);
        if python.is_some() {
            s.rest(true);
            continue;
        }
        if screen.is_some() {
            let start = s.pos;
            if s.word().is_some() {
                s.put(start, Token::Keyword);
            }
            s.rest(true);
            continue;
        }
        if s.peek() == Some('$') {
            s.pos += 1;
            s.put(s.pos - 1, Token::Keyword);
            s.rest(true);
            continue;
        }
        let words = s.words();
        let texts: Vec<&str> = words
            .iter()
            .map(|w| &source[w.start as usize..w.end as usize])
            .collect();
        let count = match texts.first() {
            // They belong to the `if` above, so no statement starts with them.
            Some(&("elif" | "else")) => 1,
            _ => registry.statement_words(&texts),
        };
        if count == 0 {
            // Someone speaks, or a menu's choice.
            if let Some(first) = words.first() {
                s.out.push((*first, Token::Speaker));
                s.pos = first.end as usize;
            }
            s.rest(false);
            continue;
        }
        for word in &words[..count] {
            s.out.push((*word, Token::Keyword));
        }
        s.pos = words[count - 1].end as usize;
        let last = texts[count - 1];
        let is_python = match texts[0] {
            "init" | "python" => {
                let line = source[s.pos..].lines().next().unwrap_or_default();
                last == "python" || line.split(|c| !is_word_char(c)).any(|w| w == "python")
            }
            _ => false,
        };
        if is_python {
            python = Some(indent);
        } else if texts[0] == "screen" {
            screen = Some(indent);
        }
        if matches!(
            last,
            "label" | "jump" | "call" | "define" | "default" | "screen" | "transform" | "style" | "image"
        ) && texts.get(count) != Some(&"expression")
        {
            s.spaces();
            let start = s.pos;
            while s.peek().is_some_and(|c| is_word_char(c) || c == '.') {
                s.next();
            }
            s.put(start, Token::Name);
        }
        let expression = matches!(
            last,
            "if" | "elif" | "while" | "define" | "default" | "return" | "screen" | "python"
        );
        s.rest(expression);
    }
    s.out
}

struct Scanner<'a> {
    source: &'a str,
    pos: usize,
    out: Vec<(Span, Token)>,
}

impl Scanner<'_> {
    fn peek(&self) -> Option<char> {
        self.source[self.pos..].chars().next()
    }

    fn next(&mut self) -> Option<char> {
        let c = self.peek()?;
        self.pos += c.len_utf8();
        Some(c)
    }

    fn put(&mut self, start: usize, token: Token) {
        if self.pos > start {
            self.out.push((Span::new(start, self.pos), token));
        }
    }

    /// Moves past spaces, and tells how many there were.
    fn spaces(&mut self) -> usize {
        let start = self.pos;
        while matches!(self.peek(), Some(' ' | '\t' | '\r')) {
            self.pos += 1;
        }
        self.pos - start
    }

    fn word(&mut self) -> Option<Span> {
        let start = self.pos;
        if !self.peek().is_some_and(|c| is_word_char(c) && !c.is_ascii_digit()) {
            return None;
        }
        while self.peek().is_some_and(is_word_char) {
            self.next();
        }
        Some(Span::new(start, self.pos))
    }

    /// The first words of a line, without moving.
    fn words(&mut self) -> Vec<Span> {
        let start = self.pos;
        let mut words = Vec::new();
        while words.len() < 4 {
            let Some(word) = self.word() else { break };
            words.push(word);
            if self.spaces() == 0 {
                break;
            }
        }
        self.pos = start;
        words
    }

    fn comment(&mut self) {
        let start = self.pos;
        self.pos = self.source[start..].find('\n').map_or(self.source.len(), |n| start + n);
        self.put(start, Token::Comment);
    }

    /// The rest of a statement, which goes on over lines inside brackets
    /// and strings, up to and with the end of its line.
    fn rest(&mut self, python: bool) {
        let mut depth = 0_u32;
        while let Some(c) = self.peek() {
            let start = self.pos;
            match c {
                '\n' => {
                    self.pos += 1;
                    if depth == 0 {
                        return;
                    }
                }
                '#' => self.comment(),
                '"' | '\'' | '`' => self.string(c),
                '(' | '[' | '{' => {
                    depth += 1;
                    self.pos += 1;
                }
                ')' | ']' | '}' => {
                    depth = depth.saturating_sub(1);
                    self.pos += 1;
                }
                c if c.is_ascii_digit() => {
                    while self.peek().is_some_and(|c| is_word_char(c) || c == '.') {
                        self.next();
                    }
                    self.put(start, Token::Number);
                }
                c if is_word_char(c) => {
                    self.word();
                    let word = &self.source[start..self.pos];
                    let field = self.source[..start].ends_with('.');
                    let known = if python || depth > 0 { PYTHON } else { CLAUSES };
                    if !field && known.contains(&word) {
                        self.put(start, Token::Keyword);
                    }
                }
                _ => {
                    self.next();
                }
            }
        }
    }

    fn string(&mut self, quote: char) {
        let triple = self.source[self.pos..].starts_with(&String::from(quote).repeat(3));
        let marks = if triple { 3 } else { 1 };
        let mut start = self.pos;
        self.pos += marks;
        while let Some(c) = self.peek() {
            if c == quote && (!triple || self.source[self.pos..].starts_with(&String::from(quote).repeat(3))) {
                self.pos += marks;
                break;
            }
            // A quote not closed yet colours its own line, not the rest of
            // the script.
            if c == '\n' && !triple && !self.closes(quote) {
                break;
            }
            let (token, end) = match c {
                '\\' => {
                    self.next();
                    self.next();
                    continue;
                }
                '{' => (Token::Tag, '}'),
                '[' => (Token::Field, ']'),
                _ => {
                    self.next();
                    continue;
                }
            };
            // Written twice, it is the character itself.
            if self.source[self.pos + 1..].starts_with(c) {
                self.pos += 2;
                continue;
            }
            let line = self.source[self.pos..].split('\n').next().unwrap_or_default();
            let Some(length) = line.find(end) else {
                self.pos += 1;
                continue;
            };
            self.put(start, Token::String);
            start = self.pos;
            self.pos += length + 1;
            self.put(start, token);
            start = self.pos;
        }
        self.put(start, Token::String);
    }

    /// Whether the string at the end of this line goes on: its next lines
    /// come to a closing quote before one that starts a string of its own.
    fn closes(&self, quote: char) -> bool {
        for line in self.source[self.pos + 1..].split('\n').take(20) {
            let text = line.trim_end();
            if text.trim().is_empty() {
                return false;
            }
            match text.matches(quote).count() {
                0 => {}
                1 => return true,
                _ => return false,
            }
        }
        false
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pieces(source: &str) -> Vec<(&str, Token)> {
        highlight(source, &Registry::renkatsu())
            .into_iter()
            .map(|(s, t)| (&source[s.start as usize..s.end as usize], t))
            .collect()
    }

    #[test]
    fn a_script_is_coloured_by_its_statements() {
        use Token::*;
        assert_eq!(
            pieces(
                "label start:\n    scene hall with fade\n    r happy \"Hi, {b}[name]{/b}!\"  # wave\n    jump end\n"
            ),
            [
                ("label", Keyword),
                ("start", Name),
                ("scene", Keyword),
                ("with", Keyword),
                ("r", Speaker),
                ("\"Hi, ", String),
                ("{b}", Tag),
                ("[name]", Field),
                ("{/b}", Tag),
                ("!\"", String),
                ("# wave", Comment),
                ("jump", Keyword),
                ("end", Name),
            ]
        );
        assert_eq!(
            pieces("if a:\n    pass\nelse:\n    pass\n"),
            [("if", Keyword), ("pass", Keyword), ("else", Keyword), ("pass", Keyword)]
        );
        assert_eq!(
            pieces("init python:\n    def go(n):\n        return n.pass + 10\n\"End.\"\n"),
            [
                ("init", Keyword),
                ("python", Keyword),
                ("def", Keyword),
                ("return", Keyword),
                ("10", Number),
                ("\"End.\"", String),
            ]
        );
        assert_eq!(
            pieces("play music \"a.ogg\" fadein 1.5\n")[..2],
            [("play", Keyword), ("music", Keyword)]
        );
    }

    #[test]
    fn half_typed_text_is_coloured_without_spilling_over() {
        // The open quote ends with its line.
        let out = pieces("label a:\n    \"Not closed\n    \"Closed.\"\n    jump b\n");
        assert!(out.contains(&("\"Not closed", Token::String)) && out.contains(&("\"Closed.\"", Token::String)));
        assert!(out.contains(&("b", Token::Name)));
        // A string over two lines is one.
        assert_eq!(pieces("\"One\ntwo.\"\n"), [("\"One\ntwo.\"", Token::String)]);
        // Any cut of a script reads, and the pieces stay in order.
        let text = "label é:\n    e \"[a{b}\\\" ]\" (x=1)\n    $ y = '''z\n";
        for end in (0..=text.len()).filter(|i| text.is_char_boundary(*i)) {
            let spans = highlight(&text[..end], &Registry::renkatsu());
            assert!(spans.windows(2).all(|w| w[0].0.end <= w[1].0.start), "{end}");
            assert!(spans.iter().all(|s| s.0.end as usize <= end), "{end}");
        }
    }
}
