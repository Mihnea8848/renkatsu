// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What each piece of a script is, for an editor to colour. It reads the
//! text by itself, line by line, so that a script with errors, or one
//! being typed, is coloured too. It never runs anything.

use crate::clock::LIGHTS;
use crate::hud;
use crate::pick::{MARKS, OPTIONS};
use crate::place;
use crate::source::{is_word_char, Span};
use crate::statements::Registry;

/// What a piece of a script is.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Token {
    /// The words that start a statement, its clauses, and Python's own.
    Keyword,
    /// The words that decide what comes next: `if`, `jump`, `return`.
    Control,
    /// Who speaks, and who a statement is about.
    Speaker,
    /// The name a statement makes, such as a variable.
    Name,
    /// The name of a label.
    Label,
    /// A function, where it is made and where it is called.
    Function,
    /// A class, told by its capital letter as is the custom in Python.
    Type,
    /// The name of a value given to a function, as in `color="#fff"`.
    Parameter,
    /// `True`, `False` and `None`.
    Constant,
    /// The scene or the picture that `scene`, `show` and `hide` name.
    Image,
    /// What `play`, `queue` and `voice` let hear.
    Sound,
    /// What is said, and the choices of a menu.
    Dialogue,
    /// Any other text in quotes, such as a file's name.
    String,
    /// `{b}` in a string, and characters written with a backslash.
    Tag,
    /// `[name]` in a string.
    Field,
    Number,
    Comment,
}

/// Words that start a clause of a statement.
pub const CLAUSES: &[&str] = &[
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

pub(crate) const PYTHON: &[&str] = &[
    "and", "as", "assert", "async", "await", "class", "def", "del", "from", "global", "import", "in", "is", "lambda",
    "nonlocal", "not", "or",
];

/// Python's words that decide what runs next, and the statements that do.
pub(crate) const CONTROL: &[&str] = &[
    "break", "call", "continue", "elif", "else", "except", "finally", "for", "if", "jump", "menu", "pass", "pick",
    "raise", "return", "try", "while", "with", "yield",
];

/// Statements that begin with who they are about.
pub(crate) const ABOUT: &[&str] = &["actor", "animate", "clothes", "clock schedule", "face", "look", "pose"];

/// How a line is read.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Reads {
    Python,
    Screen,
    /// A statement of so many words, or none when someone speaks.
    Story(usize),
    /// What the code of the project's own statement reads.
    Raw,
    /// Something to pick, under `pick:`.
    Pick,
    /// A line under `clock slots:` or `clock schedule`.
    Clock,
}

/// A line that begins a statement, with those its brackets go on over.
#[derive(Clone, Copy, Debug)]
pub(crate) struct Row {
    /// Where its first word is.
    pub start: usize,
    pub indent: usize,
    pub reads: Reads,
}

/// The pieces of `source` that are not plain text, in order.
pub fn highlight(source: &str, registry: &Registry) -> Vec<(Span, Token)> {
    rows(source, registry).0
}

/// The pieces, and the lines they are in.
pub(crate) fn rows(source: &str, registry: &Registry) -> (Vec<(Span, Token)>, Vec<Row>) {
    let mut rows = Vec::new();
    let mut s = Scanner {
        source,
        pos: 0,
        out: Vec::new(),
        quoted: Token::String,
        python: registry.is_python(),
        item: None,
    };
    // The indentation of the statement whose block is Python, or a screen.
    let mut python: Option<usize> = None;
    let mut screen: Option<usize> = None;
    // The same for a block that a project's own statement reads.
    let mut raw: Option<usize> = None;
    // The indentation of each `pick` the line is in, and of its items.
    let mut picks: Vec<(usize, Option<usize>)> = Vec::new();
    let mut clock: Option<usize> = None;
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
        raw = raw.filter(|i| indent > *i);
        clock = clock.filter(|i| indent > *i);
        picks.retain(|p| indent > p.0);
        let mut row = Row {
            start: s.pos,
            indent,
            reads: Reads::Python,
        };
        if s.python || python.is_some() {
            rows.push(row);
            s.rest(true);
            continue;
        }
        if screen.is_some() {
            row.reads = Reads::Screen;
            rows.push(row);
            let start = s.pos;
            if s.word().is_some() {
                s.put(start, Token::Keyword);
            }
            s.rest(true);
            continue;
        }
        if picks.last_mut().is_some_and(|p| *p.1.get_or_insert(indent) == indent) {
            row.reads = Reads::Pick;
            rows.push(row);
            let start = s.pos;
            if s.word().is_some() {
                s.put(start, Token::Speaker);
            }
            s.item = Some((OPTIONS, MARKS));
            s.rest(false);
            s.item = None;
            continue;
        }
        if clock.is_some() {
            row.reads = Reads::Clock;
            rows.push(row);
            s.item = Some((&["any", "from", "to"], LIGHTS));
            s.rest(false);
            s.item = None;
            continue;
        }
        if s.peek() == Some('$') {
            row.reads = Reads::Story(1);
            rows.push(row);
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
        row.reads = Reads::Story(count);
        if count == 0 && raw.is_some() {
            row.reads = Reads::Raw;
            rows.push(row);
            let start = s.pos;
            if s.word().is_some() {
                s.put(start, Token::Parameter);
            }
            s.rest(false);
            continue;
        }
        rows.push(row);
        if count == 0 {
            // Someone speaks, or a menu's choice.
            if let Some(first) = words.first() {
                s.out.push((*first, Token::Speaker));
                s.pos = first.end as usize;
                s.image();
            } else {
                s.unnamed();
            }
            s.quoted = Token::Dialogue;
            s.rest(false);
            s.quoted = Token::String;
            continue;
        }
        for (word, text) in words.iter().zip(&texts).take(count) {
            let control = CONTROL.contains(text) && *text != "with";
            s.out
                .push((*word, if control { Token::Control } else { Token::Keyword }));
        }
        s.pos = words[count - 1].end as usize;
        if texts[0] == "pick" {
            picks.push((indent, None));
        }
        let statement = texts[..count].join(" ");
        if matches!(statement.as_str(), "clock slots" | "clock schedule") {
            clock = Some(indent);
            s.item = Some((&["from"], LIGHTS));
        }
        if let Some(own) = registry.own_named(&statement) {
            if own.raw() {
                raw = Some(indent);
            }
            s.rest(false);
            continue;
        }
        s.item = match statement.as_str() {
            "place" => Some((place::OPTIONS, &[])),
            "map open" => Some((&["noclose"], &[])),
            "hud button" => Some((hud::OPTIONS, &[])),
            _ => s.item,
        };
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
        let next = texts.get(count).copied().unwrap_or_default();
        match last {
            _ if next == "expression" => {}
            "label" | "jump" | "call" => s.dotted(Token::Label),
            "define" | "default" | "screen" | "transform" | "style" => s.dotted(Token::Name),
            "scene" | "show" | "hide" | "image" => s.image(),
            _ if ABOUT.contains(&statement.as_str()) => s.dotted(Token::Speaker),
            _ => {}
        }
        if matches!(texts[0], "play" | "queue" | "voice") {
            if count == 1 && texts[0] != "voice" {
                s.dotted(Token::Keyword);
            }
            s.spaces();
            // A name that holds the sound, unless it is a call.
            let start = s.pos;
            if s.word().is_some() && matches!(s.peek(), Some('(' | '.')) {
                s.pos = start;
            }
            if CLAUSES.contains(&&source[start..s.pos]) {
                s.pos = start;
            }
            s.put(start, Token::Sound);
            s.quoted = Token::Sound;
        }
        let expression = matches!(
            last,
            "if" | "elif" | "while" | "define" | "default" | "return" | "screen" | "python"
        );
        s.rest(expression);
        s.quoted = Token::String;
        s.item = None;
    }
    (s.out, rows)
}

struct Scanner<'a> {
    source: &'a str,
    pos: usize,
    out: Vec<(Span, Token)>,
    /// What text in quotes is in this statement.
    quoted: Token,
    /// All of it is Python.
    python: bool,
    /// Words that only this line has: its options, and what they may be.
    item: Option<(&'static [&'static str], &'static [&'static str])>,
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

    /// A name with dots in it, after spaces.
    fn dotted(&mut self, token: Token) {
        self.spaces();
        let start = self.pos;
        while self.peek().is_some_and(|c| is_word_char(c) || c == '.') {
            self.next();
        }
        self.put(start, token);
    }

    /// The words of a picture's name, up to the first clause.
    fn image(&mut self) {
        loop {
            self.spaces();
            let start = self.pos;
            while self.peek().is_some_and(|c| is_word_char(c) || c == '-') {
                self.next();
            }
            if self.pos == start || CLAUSES.contains(&&self.source[start..self.pos]) {
                self.pos = start;
                return;
            }
            self.put(start, Token::Image);
        }
    }

    fn comment(&mut self) {
        let start = self.pos;
        self.pos = self.source[start..].find('\n').map_or(self.source.len(), |n| start + n);
        self.put(start, Token::Comment);
    }

    /// A speaker without a definition, as in `"Girl" "Hi."`.
    fn unnamed(&mut self) {
        let start = self.pos;
        let Some(quote @ ('"' | '\'' | '`')) = self.peek() else {
            return;
        };
        let line = self.source[start..].split('\n').next().unwrap_or_default();
        let Some(length) = line[1..].find(quote).filter(|n| *n > 0) else {
            return;
        };
        let end = start + length + 2;
        let after = self.source[end..].trim_start_matches(' ');
        if after.starts_with(['"', '\'', '`']) && !after.starts_with(&quote.to_string().repeat(3)) {
            self.pos = end;
            self.put(start, Token::Speaker);
        }
    }

    /// The rest of a statement, which goes on over lines inside brackets
    /// and strings, up to and with the end of its line.
    fn rest(&mut self, python: bool) {
        let mut depth = 0_u32;
        // What the name after `def` or `class` is.
        let mut making = None;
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
                '"' | '\'' | '`' if c != '`' || !self.python => {
                    let inside = self.quoted == Token::Dialogue && depth > 0;
                    self.string(c, if inside { Token::String } else { self.quoted });
                }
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
                    let code = python || depth > 0;
                    let after = &self.source[self.pos..];
                    let value = after.trim_start_matches(' ');
                    let token = match word {
                        "True" | "False" | "None" => Some(Token::Constant),
                        "if" => Some(Token::Control),
                        _ if field => None,
                        _ if code && CONTROL.contains(&word) && !matches!(word, "call" | "jump" | "menu" | "pick") => {
                            Some(Token::Control)
                        }
                        _ if code && PYTHON.contains(&word) => Some(Token::Keyword),
                        _ if !code && self.item.is_some_and(|i| i.0.contains(&word)) => Some(Token::Keyword),
                        _ if !code && self.item.is_some_and(|i| i.1.contains(&word)) => Some(Token::Constant),
                        _ if !code && CLAUSES.contains(&word) => Some(Token::Keyword),
                        _ => None,
                    };
                    let made = making.take();
                    making = match (token, word) {
                        (Some(Token::Keyword), "def") => Some(Token::Function),
                        (Some(Token::Keyword), "class") => Some(Token::Type),
                        _ => None,
                    };
                    let token = token.or(made).or_else(|| {
                        if after.starts_with('(') {
                            let class = word.starts_with(char::is_uppercase);
                            Some(if class { Token::Type } else { Token::Function })
                        } else if depth > 0 && !field && value.starts_with('=') && !value.starts_with("==") {
                            Some(Token::Parameter)
                        } else {
                            None
                        }
                    });
                    // What comes after a choice's `if` is not said.
                    if word == "if" && depth == 0 && self.quoted == Token::Dialogue {
                        self.quoted = Token::String;
                    }
                    let goes = matches!(word, "jump" | "call") && token == Some(Token::Keyword);
                    if let Some(token) = token {
                        self.put(start, if goes { Token::Control } else { token });
                    }
                    if goes {
                        self.dotted(Token::Label);
                    }
                }
                _ => {
                    self.next();
                }
            }
        }
    }

    fn string(&mut self, quote: char, text: Token) {
        let triple = self.source[self.pos..].starts_with(&String::from(quote).repeat(3));
        let marks = if triple { 3 } else { 1 };
        let mut start = self.pos;
        let lead = self.source[..start].trim_end_matches(is_word_char);
        let formatted = self.source[lead.len()..start].contains(['f', 'F']);
        self.pos += marks;
        while let Some(c) = self.peek() {
            if c == quote && (!triple || self.source[self.pos..].starts_with(&String::from(quote).repeat(3))) {
                self.pos += marks;
                break;
            }
            // A quote not closed yet colours its own line, not the rest of
            // the script.
            if c == '\n' && !triple && (self.python || !self.closes(quote)) {
                break;
            }
            let (token, end) = match c {
                '\\' => {
                    self.put(start, text);
                    start = self.pos;
                    self.next();
                    if self.peek() != Some('\n') {
                        self.next();
                    }
                    self.put(start, Token::Tag);
                    start = self.pos;
                    continue;
                }
                '{' if formatted || !self.python => (Token::Tag, '}'),
                '[' if !self.python => (Token::Field, ']'),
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
            self.put(start, text);
            start = self.pos;
            self.pos += length + 1;
            self.put(start, token);
            start = self.pos;
        }
        self.put(start, text);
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

/// The colours a script gives its characters, by the name that speaks:
/// `define r = Character("Rin", color="#f80")`. Reads the text alone, so
/// a colour that is worked out by Python is not known.
pub fn speaker_colors(source: &str) -> Vec<(String, [u8; 3])> {
    let mut out = Vec::new();
    for (at, _) in source.match_indices("Character(") {
        let line = source[..at].rfind('\n').map_or(0, |n| n + 1);
        let before = source[line..at].trim();
        let Some(name) = before.strip_suffix('=').map(str::trim_end) else {
            continue;
        };
        let name = name.rsplit([' ', '$']).next().unwrap_or_default();
        if name.is_empty() || !name.chars().all(|c| is_word_char(c) || c == '.') || before.starts_with('#') {
            continue;
        }
        if let Some(color) = color_argument(&source[at + "Character(".len()..]) {
            out.push((name.to_owned(), color));
        }
    }
    out
}

/// The `color` or `who_color` among a call's arguments, up to its end.
fn color_argument(arguments: &str) -> Option<[u8; 3]> {
    let mut depth = 1;
    let mut quote = None;
    let mut word = String::new();
    let mut key = String::new();
    let mut value = String::new();
    for c in arguments.chars().take(4000) {
        if let Some(q) = quote {
            if c != q {
                value.push(c);
                continue;
            }
            quote = None;
            if depth == 1 && matches!(key.as_str(), "color" | "who_color") {
                return hex_color(&value);
            }
            continue;
        }
        match c {
            '"' | '\'' => {
                quote = Some(c);
                value.clear();
            }
            '(' | '[' | '{' => depth += 1,
            ')' | ']' | '}' => {
                depth -= 1;
                if depth == 0 {
                    return None;
                }
            }
            '=' => key = std::mem::take(&mut word),
            ',' => {
                key.clear();
                word.clear();
            }
            c if is_word_char(c) => word.push(c),
            _ => {}
        }
    }
    None
}

/// `#rgb`, `#rgba`, `#rrggbb` or `#rrggbbaa`, without the alpha.
fn hex_color(text: &str) -> Option<[u8; 3]> {
    let digits: Option<Vec<u8>> = text
        .strip_prefix('#')?
        .chars()
        .map(|c| c.to_digit(16).map(|d| d as u8))
        .collect();
    let d = digits?;
    match d.len() {
        3 | 4 => Some([d[0] * 17, d[1] * 17, d[2] * 17]),
        6 | 8 => Some([d[0] * 16 + d[1], d[2] * 16 + d[3], d[4] * 16 + d[5]]),
        _ => None,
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
                ("start", Label),
                ("scene", Keyword),
                ("hall", Image),
                ("with", Keyword),
                ("r", Speaker),
                ("happy", Image),
                ("\"Hi, ", Dialogue),
                ("{b}", Tag),
                ("[name]", Field),
                ("{/b}", Tag),
                ("!\"", Dialogue),
                ("# wave", Comment),
                ("jump", Control),
                ("end", Label),
            ]
        );
        assert_eq!(
            pieces("if a:\n    pass\nelse:\n    pass\n"),
            [("if", Control), ("pass", Control), ("else", Control), ("pass", Control)]
        );
        assert_eq!(
            pieces("init python:\n    def go(n):\n        return n.pass + 10\n\"End.\"\n"),
            [
                ("init", Keyword),
                ("python", Keyword),
                ("def", Keyword),
                ("go", Function),
                ("return", Control),
                ("10", Number),
                ("\"End.\"", Dialogue),
            ]
        );
        assert_eq!(
            pieces("play music \"a.ogg\" fadein 1.5\n")[..4],
            [
                ("play", Keyword),
                ("music", Keyword),
                ("\"a.ogg\"", Sound),
                ("fadein", Keyword)
            ]
        );
    }

    #[test]
    fn half_typed_text_is_coloured_without_spilling_over() {
        // The open quote ends with its line.
        let out = pieces("label a:\n    \"Not closed\n    \"Closed.\"\n    jump b\n");
        assert!(out.contains(&("\"Not closed", Token::Dialogue)) && out.contains(&("\"Closed.\"", Token::Dialogue)));
        assert!(out.contains(&("b", Token::Label)));
        // A string over two lines is one.
        assert_eq!(pieces("\"One\ntwo.\"\n"), [("\"One\ntwo.\"", Token::Dialogue)]);
        // Any cut of a script reads, and the pieces stay in order.
        let text = "label é:\n    e \"[a{b}\\\" ]\" (x=1)\n    $ y = '''z\n";
        for end in (0..=text.len()).filter(|i| text.is_char_boundary(*i)) {
            let spans = highlight(&text[..end], &Registry::renkatsu());
            assert!(spans.windows(2).all(|w| w[0].0.end <= w[1].0.start), "{end}");
            assert!(spans.iter().all(|s| s.0.end as usize <= end), "{end}");
        }
    }

    #[test]
    fn what_is_said_is_told_from_other_text() {
        use Token::*;
        assert_eq!(
            pieces("\"Girl\" \"Hi.\"\nplay sound \"a.ogg\"\nr \"Go\" (who=\"x\")\n"),
            [
                ("\"Girl\"", Speaker),
                ("\"Hi.\"", Dialogue),
                ("play", Keyword),
                ("sound", Keyword),
                ("\"a.ogg\"", Sound),
                ("r", Speaker),
                ("\"Go\"", Dialogue),
                ("who", Parameter),
                ("\"x\"", String),
            ]
        );
        assert_eq!(
            pieces("menu:\n    \"Stay\" if a == \"b\":\n        pass\n")[1..4],
            [("\"Stay\"", Dialogue), ("if", Control), ("\"b\"", String)]
        );
        let clock = "clock slots:\n  \"A\" night from 6:30\nclock schedule rin:\n  any \"B\" at spot(\"C\") on \"D\" if x == 1\nr \"Hi\"\n";
        assert_eq!(
            pieces(clock),
            [
                ("clock", Keyword),
                ("slots", Keyword),
                ("\"A\"", String),
                ("night", Constant),
                ("from", Keyword),
                ("6", Number),
                ("30", Number),
                ("clock", Keyword),
                ("schedule", Keyword),
                ("rin", Speaker),
                ("any", Keyword),
                ("\"B\"", String),
                ("at", Keyword),
                ("spot", Function),
                ("\"C\"", String),
                ("on", Keyword),
                ("\"D\"", String),
                ("if", Control),
                ("1", Number),
                ("r", Speaker),
                ("\"Hi\"", Dialogue),
            ]
        );
        let place = "place \"A\" map \"b\" at (1, x) refuse e \"No.\" jump home.in if icon\nmap open \"b\" noclose\n";
        assert_eq!(
            pieces(place),
            [
                ("place", Keyword),
                ("\"A\"", String),
                ("map", Keyword),
                ("\"b\"", String),
                ("at", Keyword),
                ("1", Number),
                ("refuse", Keyword),
                ("\"No.\"", String),
                ("jump", Control),
                ("home.in", Label),
                ("if", Control),
                ("icon", Keyword),
                ("map", Keyword),
                ("open", Keyword),
                ("\"b\"", String),
                ("noclose", Keyword),
            ]
        );
        let button = "hud button \"A\" key \"b\" call home.in if key\n";
        assert_eq!(
            pieces(button),
            [
                ("hud", Keyword),
                ("button", Keyword),
                ("\"A\"", String),
                ("key", Keyword),
                ("\"b\"", String),
                ("call", Control),
                ("home.in", Label),
                ("if", Control),
                ("key", Keyword),
            ]
        );
        let nested = "pick:\n  rin mark look:\n    pick:\n      \"Cup\":\n        r \"Hi\"\n  mia area (1, x) if a:\n    r \"Hi\"\n";
        assert_eq!(
            pieces(nested),
            [
                ("pick", Control),
                ("rin", Speaker),
                ("mark", Keyword),
                ("look", Constant),
                ("pick", Control),
                ("\"Cup\"", String),
                ("r", Speaker),
                ("\"Hi\"", Dialogue),
                ("mia", Speaker),
                ("area", Keyword),
                ("1", Number),
                ("if", Control),
                ("r", Speaker),
                ("\"Hi\"", Dialogue),
            ]
        );
    }

    #[test]
    fn names_are_coloured_by_what_they_are() {
        use Token::*;
        assert_eq!(
            pieces("define r = Character(\"R\", color=c, what=None)\n$ x.go(a == 1)\n"),
            [
                ("define", Keyword),
                ("r", Name),
                ("Character", Type),
                ("\"R\"", String),
                ("color", Parameter),
                ("what", Parameter),
                ("None", Constant),
                ("$", Keyword),
                ("go", Function),
                ("1", Number),
            ]
        );
        assert_eq!(
            pieces(
                "show rin happy at spot(\"Bench\")\npose r \"Leaning\"\nplay ambient rain loop\nqueue music [\"a\"]\n"
            ),
            [
                ("show", Keyword),
                ("rin", Image),
                ("happy", Image),
                ("at", Keyword),
                ("spot", Function),
                ("\"Bench\"", String),
                ("pose", Keyword),
                ("r", Speaker),
                ("\"Leaning\"", String),
                ("play", Keyword),
                ("ambient", Keyword),
                ("rain", Sound),
                ("loop", Keyword),
                ("queue", Keyword),
                ("music", Keyword),
                ("\"a\"", Sound),
            ]
        );
        assert_eq!(
            pieces("\"A\\nb\"\ninit python:\n    class Cat(Pet):\n        pass\n")[..8],
            [
                ("\"A", Dialogue),
                ("\\n", Tag),
                ("b\"", Dialogue),
                ("init", Keyword),
                ("python", Keyword),
                ("class", Keyword),
                ("Cat", Type),
                ("pass", Control),
            ]
        );
    }

    #[test]
    fn characters_have_the_colours_they_are_defined_with() {
        let source = "define r = Character(\"Rin, (color)\", what_color=\"#fff\", color=\"#f08d00\")\n\
            define b.c = Character(_(\"Bo\"),\n    who_color='#0fc8')\n\
            default d = Character(\"D\")\ndefine e = Character(\"E\", color=gui.accent)\n\
            # define f = Character(\"F\", color=\"#fff\")\ndefine g = Character(\"G\", color=\"red\")\n";
        assert_eq!(
            speaker_colors(source),
            [("r".to_owned(), [0xf0, 0x8d, 0]), ("b.c".to_owned(), [0, 0xff, 0xcc]),]
        );
        assert!(speaker_colors("define r = Character(\"R\", color=\"#f0").is_empty());
    }
}
