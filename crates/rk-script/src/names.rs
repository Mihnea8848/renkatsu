// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What each name in the scripts refers to: the label `gate`, the variable
//! `gate` and a function's own `gate` are three names, and the word "gate"
//! that someone says is none. Going to where a name is given, finding its
//! uses and renaming it stand on this. As the colours do, it reads the
//! texts by themselves, so scripts with errors work too.

use std::collections::{BTreeMap, HashMap, HashSet};
use std::ops::Range;

use crate::clock;
use crate::help;
use crate::highlight::{rows, Reads, Row, Token, ABOUT, CONTROL, PYTHON};
use crate::modules::{self, absolute, imports, known, Import, Imported, Module, Modules, Place};
use crate::reference::{find, in_code, property, Kind};
use crate::source::{is_word_char, Diagnostic, Span};
use crate::statements::Registry;

/// The kinds of names: each kind has its own.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Space {
    /// Variables, characters that speak, functions, classes, transforms.
    Code,
    Label,
    Screen,
    Style,
    /// Who or what `show` shows.
    Tag,
    /// An expression, outfit or pose, or another word of a picture's name.
    Attribute,
    /// What `scene` opens, with single spaces.
    Scene,
    /// The project's own statements, with single spaces.
    Statement,
    /// The project's Python files by the names they are imported by, and
    /// with a dot after that what they give.
    Module,
    /// The times of day of the clock.
    Time,
    Place,
    /// The maps that places are on.
    Map,
}

/// What a name refers to. Two words with the same key are the same thing.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub struct Key {
    pub space: Space,
    /// With what is before its dot, as in `gui.accent` and `gate.inside`.
    pub name: String,
    /// The function or screen whose own name it is, or an attribute's tag.
    pub scope: Option<String>,
}

impl Key {
    pub(crate) fn statement(name: &str) -> Key {
        Key::of(Space::Statement, name)
    }

    pub fn label(name: &str) -> Key {
        Key::of(Space::Label, name)
    }

    pub fn time(name: &str) -> Key {
        Key::of(Space::Time, name)
    }

    pub fn place(name: &str) -> Key {
        Key::of(Space::Place, name)
    }

    pub fn map(name: &str) -> Key {
        Key::of(Space::Map, name)
    }

    pub(crate) fn module(name: &str) -> Key {
        Key::of(Space::Module, name)
    }

    pub(crate) fn of(space: Space, name: &str) -> Key {
        Key {
            space,
            name: name.to_owned(),
            scope: None,
        }
    }

    /// The name without what is before its last dot.
    pub fn own(&self) -> &str {
        match self.space {
            // These may have dots of their own.
            Space::Scene | Space::Time | Space::Place | Space::Map => &self.name,
            _ => self.name.rsplit('.').next().unwrap_or_default(),
        }
    }
}

/// What a place does with a name.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, PartialOrd, Ord)]
pub enum Role {
    #[default]
    Uses,
    /// Gives it a value, as `$ points = 1` does.
    Sets,
    /// Says what it is, as `default`, `label` and `def` do.
    Gives,
}

/// A word that refers to something.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Name {
    /// The word alone, without what is before its dot.
    pub span: Span,
    pub key: Key,
    pub role: Role,
}

/// The names of all scripts.
#[derive(Default)]
pub struct Names {
    pub files: BTreeMap<String, Vec<Name>>,
    /// The tag of each character that speaks.
    images: HashMap<String, String>,
    /// What `style_prefix` puts before the names of styles.
    prefixes: HashSet<String>,
    modules: Modules,
    /// What the stories import, which all of them share, and what each
    /// Python file does.
    stories: Imported,
    imported: HashMap<String, Imported>,
}

/// Python's names that only a function, a class or a screen knows.
struct Scope {
    id: String,
    from: usize,
    to: usize,
    /// Its functions do not see its names.
    class: bool,
    /// Where its first line ends. Up to there it only knows what is given to
    /// it: `def a(n=points)` takes `points` from outside.
    body: usize,
    takes: HashSet<String>,
    bound: HashSet<String>,
}

/// A bracket being read.
#[derive(Default)]
struct Frame {
    callee: String,
    /// What its arguments' names belong to.
    scope: Option<String>,
    commas: usize,
    /// The argument being given a value by its name.
    parameter: String,
}

/// What a statement's block is made of.
#[derive(Clone, PartialEq)]
enum Block {
    Actor(String),
    /// How a transform or a picture moves.
    Moves,
    /// The times under `clock slots:`.
    Times,
    /// Where someone is under `clock schedule`, each line after its time.
    Schedule,
    /// Words that are no names.
    Other,
}

pub(crate) const SCREENS: &[&str] = &[
    "Show",
    "ShowTransient",
    "ToggleScreen",
    "Hide",
    "ShowMenu",
    "renpy.show_screen",
    "renpy.call_screen",
    "renpy.hide_screen",
    "renpy.get_screen",
    "renpy.has_screen",
];
pub(crate) const LABELS: &[&str] = &[
    "Jump",
    "Call",
    "Start",
    "Replay",
    "renpy.jump",
    "renpy.call",
    "renpy.has_label",
    "renpy.call_in_new_context",
];
const TAGS: &[&str] = &["renkatsu.actor", "renpy.show", "renpy.hide", "renpy.showing"];
pub(crate) const VARIABLES: &[&str] = &[
    "SetVariable",
    "ToggleVariable",
    "CycleVariable",
    "IncrementVariable",
    "VariableValue",
    "VariableInputValue",
];
const OWN_VARIABLES: &[&str] = &[
    "SetScreenVariable",
    "ToggleScreenVariable",
    "CycleScreenVariable",
    "IncrementScreenVariable",
    "ScreenVariableValue",
    "ScreenVariableInputValue",
    "SetLocalVariable",
    "ToggleLocalVariable",
    "CycleLocalVariable",
    "IncrementLocalVariable",
    "LocalVariableValue",
    "LocalVariableInputValue",
];
/// Screen elements that something comes right after.
pub(crate) const TAKES: &[&str] = &[
    "add",
    "image",
    "key",
    "label",
    "on",
    "text",
    "textbutton",
    "timer",
    "use",
];

fn is_name(text: &str) -> bool {
    !text.is_empty() && text.chars().all(is_word_char) && !text.starts_with(|c: char| c.is_ascii_digit())
}

fn is_reserved(word: &str) -> bool {
    PYTHON.contains(&word) || CONTROL.contains(&word) || matches!(word, "True" | "False" | "None")
}

/// Python without what its strings and comments say.
fn bare(line: &str) -> String {
    let mut out = String::new();
    let mut at = 0;
    while let Some(c) = line[at..].chars().next() {
        if c == '#' {
            at += line[at..].find('\n').unwrap_or(line.len() - at);
            continue;
        }
        out.push(c);
        at += c.len_utf8();
        if !matches!(c, '"' | '\'') {
            continue;
        }
        let one = String::from(c);
        let quotes = if line[at..].starts_with(&one.repeat(2)) { 3 } else { 1 };
        at += quotes - 1;
        while at < line.len() && !line[at..].starts_with(&one.repeat(quotes)) {
            let skip = usize::from(line[at..].starts_with('\\'));
            at += line[at..].chars().take(1 + skip).map(char::len_utf8).sum::<usize>();
        }
        at = (at + quotes).min(line.len());
        out.push(c);
    }
    out
}

/// The names that a line of Python gives a value, and those it takes from
/// outside its function.
fn binds(line: &str, bound: &mut HashSet<String>, outside: &mut HashSet<String>) {
    let line = &bare(line);
    let line = line.trim();
    let line = line.strip_prefix("async ").unwrap_or(line);
    let names = |text: &str, out: &mut HashSet<String>| {
        let names = text.split([',', '(', ')', '[', ']', '*']).map(str::trim);
        out.extend(names.filter(|n| is_name(n)).map(str::to_owned));
    };
    for word in ["global ", "nonlocal "] {
        if let Some(rest) = line.strip_prefix(word) {
            return names(rest, outside);
        }
    }
    for word in ["def ", "class "] {
        if let Some(rest) = line.strip_prefix(word) {
            let end = rest.find(|c| !is_word_char(c)).unwrap_or(rest.len());
            return names(&rest[..end], bound);
        }
    }
    // `for a, b in`, also inside brackets, and `as c`.
    let word = |text: &str, word: &str| {
        let mut found = text.match_indices(word).map(|(i, _)| i);
        found.find(|i| !text[..*i].ends_with(is_word_char) && text[i + word.len()..].starts_with(' '))
    };
    let mut rest = line;
    while let Some(at) = word(rest, "for") {
        rest = &rest[at + 3..];
        if let Some(end) = word(rest, "in") {
            names(&rest[..end], bound);
        }
    }
    let mut rest = line;
    while let Some(at) = word(rest, "as") {
        rest = &rest[at + 3..];
        names(rest.split(|c| !is_word_char(c)).next().unwrap_or_default(), bound);
    }
    // What is before each `=` outside brackets and quotes.
    let (mut depth, mut quote, mut from) = (0_i32, None, 0);
    let bytes = line.as_bytes();
    for (i, c) in line.char_indices() {
        match (quote, c) {
            (Some(q), _) => quote = (c != q).then_some(q),
            (None, '"' | '\'') => quote = Some(c),
            (None, '#') => return,
            (None, '(' | '[' | '{') => depth += 1,
            (None, ')' | ']' | '}') => depth -= 1,
            (None, '=') if depth == 0 => {
                if bytes.get(i + 1) == Some(&b'=') || i > 0 && b"=!<>".contains(&bytes[i - 1]) {
                    return;
                }
                let target = line[from..i].trim_end_matches(['+', '-', '*', '/', '%', '|', '&', '^', ':', '@']);
                // `a[0] = 1` and `a.b = 1` give no name a value.
                for part in target.split(',') {
                    let part = part.split(':').next().unwrap_or_default();
                    let part = part.trim().trim_matches(['(', ')', '*']);
                    if is_name(part) {
                        bound.insert(part.to_owned());
                    }
                }
                from = i + 1;
            }
            _ => {}
        }
    }
}

/// The names in the brackets after a function's or a screen's name.
fn parameters(text: &str) -> HashSet<String> {
    let mut out = HashSet::new();
    let Some(open) = text.find('(') else { return out };
    let (mut depth, mut quote, mut fresh, mut word) = (0, None, true, String::new());
    for c in text[open..].chars() {
        if let Some(q) = quote {
            quote = (c != q).then_some(q);
            continue;
        }
        if depth == 1 && fresh && is_word_char(c) {
            word.push(c);
            continue;
        }
        if !word.is_empty() {
            out.insert(std::mem::take(&mut word));
            fresh = false;
        }
        match c {
            '"' | '\'' => quote = Some(c),
            '(' | '[' | '{' => depth += 1,
            ')' | ']' | '}' => {
                depth -= 1;
                if depth == 0 {
                    break;
                }
            }
            ',' if depth == 1 => fresh = true,
            '=' | ':' => fresh = false,
            _ => {}
        }
    }
    out
}

/// The word that a line has after its first, as `praise` in `def praise(`.
fn second(line: &str) -> &str {
    let rest = line.split_once(' ').map_or("", |r| r.1).trim_start();
    &rest[..rest.find(|c| !is_word_char(c)).unwrap_or(rest.len())]
}

/// The functions, classes and screens of a text, and the names that its
/// Python gives outside them. What is `imported` belongs to none.
fn scopes(source: &str, rows: &[Row], imported: &Imported) -> (Vec<Scope>, HashSet<String>) {
    let mut top = HashSet::new();
    let end = |i: usize| rows.get(i + 1).map_or(source.len(), |r| r.start);
    let mut out: Vec<Scope> = Vec::new();
    // Those open, by the indentation of their first line.
    let mut open: Vec<(usize, usize, HashSet<String>)> = Vec::new();
    let close = |open: &mut Vec<(usize, usize, HashSet<String>)>, out: &mut Vec<Scope>, indent: usize, at: usize| {
        while open.last().is_some_and(|o| o.0 >= indent) {
            if let Some((_, scope, outside)) = open.pop() {
                let scope: &mut Scope = &mut out[scope];
                scope.to = at;
                scope.bound.retain(|b| !outside.contains(b));
            }
        }
    };
    for (i, row) in rows.iter().enumerate() {
        close(&mut open, &mut out, row.indent, row.start);
        let line = &source[row.start..end(i)];
        let async_def = line.strip_prefix("async ").map(str::trim_start);
        let line = async_def.filter(|_| row.reads == Reads::Python).unwrap_or(line);
        let start = end(i) - line.len();
        let first = line.split(|c| !is_word_char(c)).next().unwrap_or_default();
        let screen = first == "screen" && matches!(row.reads, Reads::Story(_));
        if row.reads == Reads::Python && matches!(first, "import" | "from") {
            if let Some((_, scope, _)) = open.last() {
                for import in imports(source, row.start, end(i)) {
                    let name = import.alias.or(import.name).unwrap_or(import.module);
                    let name = &source[name.start as usize..name.end as usize];
                    let name = name.split('.').next().unwrap_or_default();
                    if is_name(name) && !imported.contains_key(name) {
                        out[*scope].bound.insert(name.to_owned());
                    }
                }
            }
            continue;
        }
        // What the line itself gives belongs to the scope it is in.
        if let Some((_, scope, outside)) = open.last_mut() {
            let line = match row.reads {
                Reads::Screen => line.trim_start_matches("default ").trim_start_matches('$'),
                _ => line,
            };
            let gives = row.reads == Reads::Python || matches!(first, "default" | "for" | "");
            if gives {
                let before = outside.len();
                binds(line, &mut out[*scope].bound, outside);
                if outside.len() > before {
                    top.extend(outside.iter().cloned());
                }
            }
        } else if row.reads == Reads::Python {
            binds(line, &mut top, &mut HashSet::new());
        }
        let python = row.reads == Reads::Python && matches!(first, "def" | "class");
        if !(screen || python) {
            continue;
        }
        let name = second(line);
        let parent = open.last().map(|o| &out[o.1]).filter(|s| s.class);
        let id = match (first, parent) {
            ("screen", _) => format!("screen {name}"),
            ("class", _) => format!("class {name}"),
            (_, Some(class)) if name == "__init__" => class.id.trim_start_matches("class ").to_owned(),
            (_, Some(_)) => format!(".{name}"),
            _ => name.to_owned(),
        };
        let head = line.find(['(', ':']).unwrap_or(line.len());
        let takes = if first == "class" {
            HashSet::new()
        } else {
            parameters(line)
        };
        out.push(Scope {
            id,
            from: start + head,
            to: source.len(),
            class: first == "class",
            body: end(i),
            bound: takes.clone(),
            takes,
        });
        open.push((row.indent, out.len() - 1, HashSet::new()));
    }
    close(&mut open, &mut out, 0, source.len());
    (out, top)
}

struct Reader<'a> {
    source: &'a str,
    place: Place<'a>,
    scopes: Vec<Scope>,
    /// What the next name does.
    role: Role,
    out: Vec<Name>,
    images: Vec<(String, String)>,
    prefixes: Vec<String>,
}

impl Reader<'_> {
    fn put(&mut self, space: Space, span: Span, name: &str, scope: Option<String>) {
        let key = Key {
            space,
            name: name.to_owned(),
            scope,
        };
        let role = self.role;
        self.out.push(Name { span, key, role });
    }

    /// A name in code. `chain` is the name with what is before its dots.
    fn code(&mut self, span: Span, chain: &str) {
        let python = self.place.own.is_some();
        let whole = chain;
        let chain = chain.strip_prefix("store.").unwrap_or(chain);
        let root = chain.split('.').next().unwrap_or_default();
        let at = span.start as usize;
        if python && chain.len() < whole.len() {
            return self.put(Space::Code, span, chain, None);
        }
        let mut inside = self.scopes.iter().filter(|s| s.from <= at && at < s.to).rev();
        let own = |s: &&Scope| if at < s.body { &s.takes } else { &s.bound }.contains(root);
        let scope = match inside.next() {
            Some(s) if own(&s) => Some(s.id.clone()),
            _ => inside.filter(|s| !s.class).find(own).map(|s| s.id.clone()),
        };
        if scope.is_none() {
            if let Some(key) = self.place.resolve(chain) {
                let role = self.role;
                return self.out.push(Name { span, key, role });
            }
        }
        // A Python file does not see the story's names.
        let scope = scope.or_else(|| {
            let (name, _) = self.place.own?;
            let all = matches!(root, "renpy" | "renkatsu" | "store") || in_code(root).is_some();
            (!all).then(|| format!("module {name}"))
        });
        self.put(Space::Code, span, chain, scope);
    }

    /// What a function's own names belong to, by how it is called.
    fn callee(&self, chain: &str) -> String {
        match (self.place.member(chain), chain.rsplit_once('.')) {
            (Some(name), _) => name,
            (None, Some((_, last))) => format!(".{last}"),
            _ => chain.to_owned(),
        }
    }

    /// The names in lines that import some.
    fn imports(&mut self, all: &[Import]) {
        let source = self.source;
        let text = |s: Span| &source[s.start as usize..s.end as usize];
        let own = self.place.own.map(|(name, m)| (name, m.package));
        let mut told = None;
        for import in all {
            let Some(module) = absolute(import.dots, text(import.module), own) else {
                continue;
            };
            let ours = known(self.place.all, &module);
            if told != Some(import.module) && import.module.start < import.module.end {
                told = Some(import.module);
                if ours {
                    let before = module.len() - text(import.module).len();
                    let start = import.module.start as usize;
                    let mut at = 0;
                    for part in text(import.module).split('.') {
                        let end = at + part.len();
                        let span = Span::new(start + at, start + end);
                        self.put(Space::Module, span, &module[..before + end], None);
                        at = end + 1;
                    }
                } else {
                    self.chain(import.module);
                }
            }
            let given = modules::given(source, import, own, self.place.all);
            for span in [import.name, import.alias].into_iter().flatten() {
                match given.first().filter(|_| text(span) != "*") {
                    Some((_, key)) => {
                        let (key, role) = (key.clone(), Role::Uses);
                        self.out.push(Name { span, key, role });
                    }
                    None if is_name(text(span)) => self.code(span, text(span)),
                    None => {}
                }
            }
        }
    }

    /// Every part of a name with dots.
    fn chain(&mut self, span: Span) {
        let (from, to) = (span.start as usize, span.end as usize);
        let source = self.source;
        let role = std::mem::take(&mut self.role);
        let mut at = from;
        for part in source[from..to].split('.') {
            let end = at + part.len();
            // `define gui.accent` gives `accent`, not `gui`.
            self.role = if end == to { role } else { Role::Uses };
            if is_name(part) {
                self.code(Span::new(at, end), &source[from..end]);
            }
            at = end + 1;
        }
        self.role = Role::Uses;
    }

    /// The names in an expression inside a string.
    fn expression(&mut self, from: usize, to: usize) {
        let source = self.source;
        let mut at = from;
        let mut quote = None;
        while at < to {
            let c = source[at..].chars().next().unwrap_or(' ');
            if quote.is_some() || matches!(c, '"' | '\'') {
                quote = match quote {
                    Some(q) => (q != c).then_some(q),
                    None => Some(c),
                };
            } else if c == '!' && !source[at + 1..].starts_with('=') || c == ':' {
                return;
            } else if is_word_char(c) {
                let part = |c: char| is_word_char(c) || c == '.';
                let end = source[at..to].find(|c| !part(c)).map_or(to, |n| at + n);
                let word = &source[at..end];
                let first = word.split('.').next().unwrap_or_default();
                if is_name(first) && !is_reserved(first) && !source[..at].ends_with('.') {
                    self.chain(Span::new(at, end));
                }
                at = end;
                continue;
            }
            at += c.len_utf8();
        }
    }

    /// A label, and the one inside it after a dot. `within` is the label
    /// the line is in.
    fn label(&mut self, span: Span, within: &str) {
        let text = &self.source[span.start as usize..span.end as usize];
        let start = span.start as usize;
        let role = std::mem::take(&mut self.role);
        let (outer, inner) = text.split_once('.').map_or((text, None), |(a, b)| (a, Some(b)));
        self.role = if inner.is_none() { role } else { Role::Uses };
        if !outer.is_empty() {
            self.put(Space::Label, Span::new(start, start + outer.len()), outer, None);
        }
        self.role = role;
        if let Some(inner) = inner.filter(|i| is_name(i)) {
            let owner = if outer.is_empty() { within } else { outer };
            let from = start + outer.len() + 1;
            let name = format!("{owner}.{inner}");
            self.put(Space::Label, Span::new(from, from + inner.len()), &name, None);
        }
        self.role = Role::Uses;
    }

    /// A tag and its attributes, as words.
    fn picture(&mut self, words: &[Span]) {
        let source = self.source;
        let text = |s: &Span| &source[s.start as usize..s.end as usize];
        let Some((tag, rest)) = words.split_first() else {
            return;
        };
        self.put(Space::Tag, *tag, text(tag), None);
        for word in rest {
            self.attribute(*word, text(tag).to_owned());
        }
    }

    /// The name of a time, a place or a map in quotes. `"13:30"` is an hour.
    fn quoted(&mut self, space: Space, span: Span) {
        let name = Span::new(span.start as usize + 1, (span.end as usize).max(2) - 1);
        let text = self.source.get(name.start as usize..name.end as usize);
        let hour = |t: &str| space == Space::Time && clock::minutes(t).is_some();
        let plain = |t: &&str| !t.is_empty() && !t.contains(['\\', '\n']) && !hour(t);
        if let Some(text) = text.filter(plain) {
            self.put(space, name, text, None);
        }
    }

    fn attribute(&mut self, span: Span, tag: String) {
        let text = &self.source[span.start as usize..span.end as usize];
        let name = text.trim_start_matches('-');
        let from = span.end as usize - name.len();
        if !name.is_empty() {
            self.put(Space::Attribute, Span::new(from, span.end as usize), name, Some(tag));
        }
    }
}

/// The names in a text, in order. The attributes of who speaks have the
/// tag `@` with the speaker's name: which tag that is may be in another
/// text.
fn read<'a>(source: &'a str, registry: &Registry, place: Place<'a>) -> Reader<'a> {
    let (spans, rows) = rows(source, registry);
    let (mut scopes, _) = scopes(source, &rows, place.imported);
    for scope in &mut scopes {
        // Two files may have functions of one name.
        if let (Some((name, _)), false) = (place.own, scope.id.contains(['.', ' '])) {
            scope.id = format!("{name}.{}", scope.id);
        }
    }
    let mut r = Reader {
        source,
        place,
        scopes,
        role: Role::Uses,
        out: Vec::new(),
        images: Vec::new(),
        prefixes: Vec::new(),
    };
    let mut token = 0;
    let mut within = String::new();
    let mut blocks: Vec<(usize, Block)> = Vec::new();
    for (i, row) in rows.iter().enumerate() {
        let end = rows.get(i + 1).map_or(source.len(), |r| r.start);
        while spans.get(token).is_some_and(|s| (s.0.start as usize) < row.start) {
            token += 1;
        }
        let from = token;
        while spans.get(token).is_some_and(|s| (s.0.start as usize) < end) {
            token += 1;
        }
        blocks.retain(|b| b.0 < row.indent);
        let block = blocks.last().map(|b| b.1.clone());
        if block == Some(Block::Other) {
            continue;
        }
        let opens = line(&mut r, registry, *row, end, &spans[from..token], block, &mut within);
        blocks.extend(opens.map(|b| (row.indent, b)));
    }
    r
}

/// Reads one line. Returns what its block is, if something else than
/// statements.
fn line(
    r: &mut Reader<'_>,
    registry: &Registry,
    row: Row,
    end: usize,
    spans: &[(Span, Token)],
    block: Option<Block>,
    within: &mut String,
) -> Option<Block> {
    let source = r.source;
    let text = |s: Span| &source[s.start as usize..s.end as usize];
    let count = match row.reads {
        Reads::Story(count) => count,
        _ => 0,
    };
    let story = matches!(row.reads, Reads::Story(_));
    let head = source[row.start..end].split('\n').next().unwrap_or_default();
    let mut firsts = head.split(' ').filter(|w| !w.is_empty());
    let statement = firsts.clone().take(count).collect::<Vec<_>>().join(" ");
    let first = firsts.next().unwrap_or_default();
    let first = &first[..first.find(|c| !is_word_char(c)).unwrap_or(first.len())];
    if matches!(first, "translate" | "testcase") && story {
        return Some(Block::Other);
    }
    if row.reads == Reads::Python || statement == "$" {
        let line = source[row.start..end].trim_start_matches(['$', ' ']);
        let found = imports(source, end - line.len(), end);
        if !found.is_empty() {
            r.imports(&found);
            return None;
        }
    }
    let actor = match &block {
        Some(Block::Actor(tag)) => Some(tag.clone()),
        _ => None,
    };
    // Where every word that is not Python's is a name.
    let mut code = match row.reads {
        Reads::Python | Reads::Raw => true,
        Reads::Screen => {
            source[row.start..].starts_with('$')
                || matches!(
                    first,
                    "if" | "elif" | "else" | "for" | "while" | "showif" | "default" | "python"
                )
        }
        Reads::Story(_) | Reads::Pick | Reads::Clock => {
            matches!(
                statement.as_str(),
                "$" | "define" | "default" | "if" | "elif" | "while" | "return"
            ) || block == Some(Block::Moves)
        }
    };
    let entry = find(Kind::Statement, &statement);

    let mut at = row.start;
    let mut next = 0;
    let named = statement.trim_end_matches(':');
    let own = count > 0 && registry.own_named(named).is_some();
    if own || row.reads == Reads::Raw {
        // The words that start it are no names of the code.
        next = match spans.first() {
            _ if own => count,
            Some((_, Token::Parameter)) => 1,
            _ => 0,
        };
        if let Some((last, _)) = next.checked_sub(1).and_then(|n| spans.get(n)) {
            if own {
                let span = Span::new(row.start, last.end as usize);
                r.put(Space::Statement, span, named, None);
            }
            at = last.end as usize;
        }
    }
    let mut frames: Vec<Frame> = Vec::new();
    let mut words = 0;
    // The word before, if only spaces are between.
    let mut before = "";
    // What was read of a name with dots, and whether a dot was last.
    let mut chain = String::new();
    let mut dot = false;
    let mut value = false;
    let mut formatted = false;
    let mut pictures: Vec<Span> = Vec::new();
    let mut speaker = String::new();
    let mut defined = String::new();
    while at < end {
        let piece = spans.get(next).copied();
        let (span, token) = match piece {
            Some((span, token)) if span.start as usize == at => {
                next += 1;
                (span, Some(token))
            }
            _ => {
                let c = source[at..].chars().next().unwrap_or(' ');
                if is_word_char(c) {
                    let stop = source[at..end].find(|c| !is_word_char(c)).map_or(end, |n| at + n);
                    (Span::new(at, stop), None)
                } else {
                    match c {
                        '(' | '[' | '{' => {
                            let callee = if c == '(' {
                                std::mem::take(&mut chain)
                            } else {
                                String::new()
                            };
                            let last = callee.rsplit('.').next().unwrap_or_default();
                            let plain = callee.strip_prefix("store.").unwrap_or(&callee);
                            let scope = if before == "\0screen" {
                                Some(format!("screen {last}"))
                            } else if before == "\0label" || callee.is_empty() {
                                None
                            } else if matches!(first, "def" | "async") && frames.is_empty() {
                                // The scope that begins right here.
                                let own = r.scopes.iter().find(|s| s.from == at);
                                own.map(|s| s.id.clone())
                            } else {
                                Some(r.callee(plain))
                            };
                            frames.push(Frame {
                                callee,
                                scope,
                                ..Frame::default()
                            });
                        }
                        ')' | ']' | '}' => {
                            frames.pop();
                        }
                        ',' => {
                            if let Some(f) = frames.last_mut() {
                                f.commas += 1;
                                f.parameter.clear();
                            }
                        }
                        '=' if frames.is_empty() && !source[at + 1..].starts_with('=') => code |= story,
                        _ => {}
                    }
                    dot = c == '.';
                    if !dot {
                        chain.clear();
                    }
                    if c != ' ' {
                        before = "";
                    }
                    at += c.len_utf8();
                    continue;
                }
            }
        };
        at = (span.end as usize).max(at + 1);
        let word = text(span);
        match token {
            Some(Token::Comment | Token::Number | Token::Constant) => {
                chain.clear();
                before = "";
                continue;
            }
            Some(Token::Field) => {
                r.expression(span.start as usize + 1, span.end as usize - 1);
                continue;
            }
            Some(Token::Tag) => {
                if formatted && word.starts_with('{') {
                    r.expression(span.start as usize + 1, span.end as usize - 1);
                }
                continue;
            }
            Some(Token::Label) => {
                if statement == "label" && !word.starts_with('.') {
                    *within = word.split('.').next().unwrap_or_default().to_owned();
                }
                if statement == "label" {
                    r.role = Role::Gives;
                }
                r.label(span, within);
                chain = word.to_owned();
                before = "\0label";
                continue;
            }
            Some(Token::Name) => {
                // `call screen` and the like only use it.
                if !statement.ends_with(" screen") {
                    r.role = Role::Gives;
                }
                match statement.rsplit(' ').next().unwrap_or_default() {
                    "screen" => {
                        r.put(Space::Screen, span, word, None);
                        chain = word.to_owned();
                        before = "\0screen";
                    }
                    "style" => r.put(Space::Style, span, word, None),
                    _ => {
                        defined = word.to_owned();
                        r.chain(span);
                        chain = word.to_owned();
                        before = "";
                    }
                }
                r.role = Role::Uses;
                continue;
            }
            Some(Token::Image) if frames.is_empty() => {
                pictures.push(span);
                continue;
            }
            Some(Token::Speaker) => {
                if word.starts_with(['"', '\'', '`']) {
                    speaker = String::from("\0");
                } else if ABOUT.contains(&statement.as_str()) || row.reads == Reads::Pick {
                    if statement == "actor" || actor.is_some() {
                        r.role = Role::Gives;
                    }
                    if let Some(tag) = &actor {
                        r.attribute(span, tag.clone());
                    } else {
                        r.put(Space::Tag, span, word, None);
                    }
                    r.role = Role::Uses;
                    speaker = word.to_owned();
                } else if actor.is_none() {
                    r.chain(span);
                    speaker = word.to_owned();
                } else {
                    before = word;
                }
                continue;
            }
            _ => {}
        }
        if word.starts_with(['"', '\'', '`']) {
            let lead = source[..span.start as usize].trim_end_matches(is_word_char);
            let prefix = &source[lead.len()..span.start as usize];
            formatted = prefix.len() <= 2 && prefix.contains(['f', 'F']);
            let start = &source[row.start..span.start as usize];
            let first = start.split_whitespace().eq(statement.split(' '));
            let quoted = match (&block, statement.as_str()) {
                (Some(Block::Times), _) | (_, "clock slots") if frames.is_empty() => Some((Space::Time, Role::Gives)),
                (Some(Block::Schedule), _) if start.is_empty() => Some((Space::Time, Role::Uses)),
                (_, "clock set" | "daytime" | "weather" | "event") if first => Some((Space::Time, Role::Uses)),
                (_, "place") if first => Some((Space::Place, Role::Gives)),
                (_, "place here") if first => Some((Space::Place, Role::Uses)),
                (_, "map") if first => Some((Space::Map, Role::Gives)),
                (_, "map open") if first => Some((Space::Map, Role::Uses)),
                (_, "place" | "hud button") if frames.is_empty() && before == "map" => Some((Space::Map, Role::Uses)),
                _ => taken(frames.last())
                    .or_else(|| compared(start, &source[at..end]))
                    .map(|space| (space, Role::Uses)),
            };
            if let Some((space, role)) = quoted {
                r.role = role;
                r.quoted(space, span);
                r.role = Role::Uses;
                chain.clear();
                before = "";
                continue;
            }
            string(r, span, frames.last_mut(), before, &defined);
            chain.clear();
            before = "";
            continue;
        }
        if !is_word_char(word.chars().next().unwrap_or(' ')) || word.starts_with(|c: char| c.is_ascii_digit()) {
            continue;
        }
        // `f` in `f"..."` is no name.
        if word.len() <= 2 && source[at..].starts_with(['"', '\'']) {
            continue;
        }
        words += 1;
        let last = std::mem::replace(&mut before, word);
        let defines = row.reads == Reads::Python && matches!(first, "def" | "class" | "async")
            || matches!(statement.as_str(), "screen" | "label");
        let lead = source[..span.start as usize].trim_end_matches(' ');
        let after = source[at..].trim_start_matches(' ');
        r.role = if frames.len() == 1 && defines && lead.ends_with(['(', ',', '*']) {
            // A label's are the story's own variables.
            if statement == "label" {
                Role::Sets
            } else {
                Role::Gives
            }
        } else if frames.is_empty() && matches!(last, "def" | "class") || last == "default" && words == 2 {
            Role::Gives
        } else if last == "for"
            || frames.is_empty() && code && words == 1 && after.starts_with('=') && !after.starts_with("==")
            // `points: int = 0`
            || frames.is_empty() && r.place.own.is_some() && words == 1 && after.starts_with(':')
        {
            Role::Sets
        } else {
            Role::Uses
        };
        if token == Some(Token::Parameter) {
            let given = frames.last_mut();
            let scope = given.and_then(|f| {
                f.parameter = word.to_owned();
                f.scope.clone()
            });
            r.put(Space::Code, span, word, scope);
            continue;
        }
        if dot {
            dot = false;
            if !chain.is_empty() {
                chain = format!("{chain}.{word}");
                let whole = chain.clone();
                r.code(span, &whole);
            }
            continue;
        }
        chain.clear();
        if matches!(token, Some(Token::Keyword | Token::Control)) {
            continue;
        }
        if frames.is_empty() {
            if matches!((last, statement.as_str()), ("behind" | "as", _) | ("at", "look")) && story {
                r.put(Space::Tag, span, word, None);
                continue;
            }
            if last == "from" && statement.starts_with("call") {
                continue;
            }
            if matches!(statement.as_str(), "menu" | "pick") && words == count + 1 {
                r.role = Role::Gives;
                r.put(Space::Label, span, word, None);
                continue;
            }
            if last == "is" && statement == "style" {
                r.put(Space::Style, span, word, None);
                continue;
            }
            if row.reads == Reads::Screen && last == "use" {
                r.put(Space::Screen, span, word, None);
                chain = word.to_owned();
                before = "\0screen";
                continue;
            }
            // A word of the language, unless a value belongs here.
            let of_language = match row.reads {
                _ if code => false,
                Reads::Screen => !std::mem::take(&mut value) && !TAKES.contains(&last) && property(word).is_some(),
                _ => entry.is_some_and(|e| e.part(word).is_some()),
            };
            if of_language {
                value = true;
                continue;
            }
        }
        chain = word.to_owned();
        r.code(span, word);
    }

    r.role = if actor.is_some() || statement == "image" {
        Role::Gives
    } else {
        Role::Uses
    };
    if let Some(tag) = &actor {
        // `expression happy = face(...)`.
        for picture in pictures.iter().take(1) {
            r.attribute(*picture, tag.clone());
        }
    } else if !pictures.is_empty() && block != Some(Block::Moves) {
        match statement.as_str() {
            "scene" => {
                let whole = Span::new(pictures[0].start as usize, pictures[pictures.len() - 1].end as usize);
                let name: Vec<&str> = pictures.iter().map(|s| text(*s)).collect();
                r.put(Space::Scene, whole, &name.join(" "), None);
            }
            "" => {
                for p in pictures {
                    r.attribute(p, format!("@{speaker}"));
                }
            }
            _ => r.picture(&pictures),
        }
    } else {
        for p in pictures {
            r.code(p, text(p));
        }
    }
    r.role = Role::Uses;
    match named {
        "actor" => Some(Block::Actor(speaker)),
        "transform" | "image" => Some(Block::Moves),
        "clock slots" => Some(Block::Times),
        "clock schedule" => Some(Block::Schedule),
        _ => None,
    }
}

/// Why something that has a name in quotes can not have this one, if so.
pub(crate) fn wrong_name(what: &str, name: &str) -> Option<String> {
    if name.trim().is_empty() {
        Some(format!("{what} needs a name"))
    } else if name.contains(['"', '\\', '[', '{', '\n']) {
        Some("The name can not have quotes, brackets or backslashes".to_owned())
    } else {
        None
    }
}

/// What the argument being read names: a time of day, a place or a map.
fn taken(frame: Option<&Frame>) -> Option<Space> {
    let f = frame?;
    let (space, parameter, place) = match f.callee.as_str() {
        "renkatsu.clock.set" | "renkatsu.daytime" | "renkatsu.weather" | "renkatsu.event" => (Space::Time, "time", 0),
        "renkatsu.where" | "renkatsu.who" => (Space::Time, "time", 1),
        "renkatsu.place_here" => (Space::Place, "name", 0),
        "renkatsu.map_open" => (Space::Map, "name", 0),
        _ => return None,
    };
    (f.parameter == parameter || f.parameter.is_empty() && f.commas == place).then_some(space)
}

/// What a text is compared with, by what is before it and after it:
/// `renkatsu.clock.time == "Dusk"`, `renkatsu.here() in ("Lake", "Park")`.
fn compared(before: &str, after: &str) -> Option<Space> {
    const VALUES: [(&str, Space); 2] = [("renkatsu.clock.time", Space::Time), ("renkatsu.here()", Space::Place)];
    let found = VALUES.iter().find(|(value, _)| compared_with(value, before, after));
    found.map(|(_, space)| *space)
}

fn compared_with(value: &str, before: &str, after: &str) -> bool {
    let ends = |text: &str| {
        let before = text.trim_end().strip_suffix(value);
        before.is_some_and(|b| !b.ends_with(|c| is_word_char(c) || c == '.'))
    };
    let equals = |text: &str| ["==", "!="].iter().any(|op| text.strip_suffix(op).is_some_and(ends));
    let one_of = |text: &str| {
        let Some(open) = text
            .rfind(['(', '[', '{'])
            .filter(|i| !text[*i..].contains([')', ']', '}']))
        else {
            return false;
        };
        let list = text[..open].trim_end().strip_suffix(" in").map(str::trim_end);
        list.is_some_and(|l| ends(l.strip_suffix(" not").unwrap_or(l)))
    };
    let after = after.trim_start();
    let first = ["==", "!="].iter().find_map(|op| after.strip_prefix(op));
    let first = first.and_then(|rest| rest.trim_start().strip_prefix(value));
    equals(before.trim_end()) || one_of(before) || first.is_some_and(|rest| !rest.starts_with(is_word_char))
}

/// A text in quotes that is a name, as in `Jump("gate")`.
fn string(r: &mut Reader<'_>, span: Span, frame: Option<&mut Frame>, before: &str, defined: &str) {
    r.role = Role::Uses;
    let source = r.source;
    let whole = &source[span.start as usize..span.end as usize];
    let quote = whole.chars().next().unwrap_or('"');
    let Some(inner) = whole.strip_prefix(quote).and_then(|w| w.strip_suffix(quote)) else {
        return;
    };
    let from = span.start as usize + 1;
    let inside = Span::new(from, from + inner.len());
    let plain = !inner.is_empty() && inner.chars().all(|c| is_word_char(c) || c == '.');
    let style = |word: &str| word == "style" || word.ends_with("_style");
    let Some(frame) = frame else {
        if plain && before == "style_prefix" {
            r.prefixes.push(inner.to_owned());
        } else if plain && style(before) {
            r.put(Space::Style, inside, inner, None);
        }
        return;
    };
    let words = || {
        let mut at = 0;
        inner
            .split(' ')
            .map(|w| {
                let start = from + at;
                at += w.len() + 1;
                Span::new(start, start + w.len())
            })
            .filter(|s| s.start < s.end)
            .collect::<Vec<_>>()
    };
    if frame.parameter == "image" && frame.callee == "Character" {
        let words = words();
        if let Some(tag) = words.first() {
            let tag = source[tag.start as usize..tag.end as usize].to_owned();
            if !defined.is_empty() {
                r.images.push((defined.to_owned(), tag));
            }
        }
        return r.picture(&words);
    }
    if plain && style(&frame.parameter) {
        return r.put(Space::Style, inside, inner, None);
    }
    if frame.commas > 0 || !frame.parameter.is_empty() {
        return;
    }
    let callee = frame.callee.as_str();
    if TAGS.contains(&callee) {
        r.picture(&words());
    } else if !plain {
    } else if SCREENS.contains(&callee) {
        r.put(Space::Screen, inside, inner, None);
        frame.scope = Some(format!("screen {inner}"));
    } else if LABELS.contains(&callee) {
        r.label(inside, "");
        frame.scope = None;
    } else if VARIABLES.contains(&callee) {
        // One of the screen's own may have the same name.
        let mut at = from;
        for part in inner.split('.') {
            let end = at + part.len();
            r.put(Space::Code, Span::new(at, end), &source[from..end], None);
            at = end + 1;
        }
    } else if OWN_VARIABLES.contains(&callee) {
        r.chain(inside);
    }
}

/// The names that only the function, class or screen around `at` knows, and
/// where each belongs.
pub(crate) fn locals(source: &str, at: usize, registry: &Registry) -> Vec<(String, String)> {
    let (_, rows) = rows(source, registry);
    let (all, _) = scopes(source, &rows, &Imported::new());
    let inside: Vec<&Scope> = all.iter().filter(|s| s.from <= at && at <= s.to).collect();
    let mut out: Vec<(String, String)> = Vec::new();
    for (i, scope) in inside.iter().enumerate().rev() {
        if scope.class && i + 1 != inside.len() {
            continue;
        }
        let owner = scope
            .id
            .trim_start_matches('.')
            .split(' ')
            .next_back()
            .unwrap_or_default();
        for name in &scope.bound {
            if !out.iter().any(|o| o.0 == *name) {
                out.push((name.clone(), owner.to_owned()));
            }
        }
    }
    out.sort();
    out
}

impl Names {
    /// The tag of who speaks.
    pub(crate) fn tag_of(&self, speaker: &str) -> Option<&str> {
        self.images.get(speaker).map(String::as_str)
    }

    /// Reads `texts`, each with its file.
    pub fn read<'a>(texts: impl IntoIterator<Item = (&'a str, &'a str)>, registry: &Registry) -> Names {
        let texts: Vec<(&str, &str)> = texts.into_iter().collect();
        let mut names = Names::default();
        names.find_modules(&texts, registry);
        for (file, text) in texts {
            let Reader {
                mut out,
                images,
                prefixes,
                ..
            } = read(text, registry.of(file), names.place(file));
            // Where the project's own statements are added.
            for own in registry.own().iter().filter(|o| *o.file == *file) {
                // Without its quotes. The text may have changed since.
                let span = Span::new(own.span.start as usize + 1, own.span.end as usize - 1);
                let written = text.get(span.start as usize..span.end as usize);
                if written.is_some_and(|w| w.split_whitespace().eq(own.name.split(' '))) {
                    let at = out.partition_point(|n| n.span.start < span.start);
                    let key = Key::statement(&own.name);
                    let role = Role::Gives;
                    out.insert(at, Name { span, key, role });
                }
            }
            names.files.insert(file.to_owned(), out);
            names.images.extend(images);
            names.prefixes.extend(prefixes);
        }
        let mut files = std::mem::take(&mut names.files);
        for found in files.values_mut() {
            names.put_tags(found);
        }
        names.files = files;
        names
    }

    /// Reads what the Python files give, and what every file imports.
    fn find_modules(&mut self, texts: &[(&str, &str)], registry: &Registry) {
        for (file, _) in texts {
            if let Some((name, package)) = modules::named(file) {
                let module = Module {
                    file: (*file).to_owned(),
                    package,
                    ..Module::default()
                };
                self.modules.entry(name).or_insert(module);
            }
        }
        if self.modules.is_empty() {
            return;
        }
        let mut found = Vec::new();
        for (file, text) in texts {
            let python = crate::is_python(file);
            if !python && !text.contains("import") {
                continue;
            }
            let (_, rows) = rows(text, registry.of(file));
            let mut all = Vec::new();
            for (i, row) in rows.iter().enumerate() {
                if matches!(row.reads, Reads::Python | Reads::Story(1)) {
                    let end = rows.get(i + 1).map_or(text.len(), |r| r.start);
                    let line = text[row.start..end].trim_start_matches(['$', ' ']);
                    all.extend(imports(text, end - line.len(), end));
                }
            }
            if let Some(module) = self.module_mut(file) {
                module.gives = scopes(text, &rows, &Imported::new()).1;
                for import in &all {
                    let name = import.alias.or(import.name).unwrap_or(import.module);
                    let name = &text[name.start as usize..name.end as usize];
                    module.open |= name == "*";
                    module.has.extend(name.split('.').next().map(str::to_owned));
                }
                let open = ["__getattr__", "globals(", "setattr(", "exec("];
                module.open |= open.iter().any(|word| text.contains(word));
            }
            found.push((*file, *text, all));
        }
        for (file, text, all) in found {
            let own = modules::named(file).filter(|(name, _)| self.modules.get(name).is_some_and(|m| m.file == file));
            let own = own.as_ref().map(|(name, package)| (name.as_str(), *package));
            let given = |import| modules::given(text, import, own, &self.modules);
            let imported: Vec<_> = all.iter().flat_map(given).collect();
            if crate::is_python(file) {
                self.imported.insert(file.to_owned(), imported.into_iter().collect());
            } else {
                self.stories.extend(imported);
            }
        }
    }

    fn module_mut(&mut self, file: &str) -> Option<&mut Module> {
        let (name, _) = modules::named(file)?;
        self.modules.get_mut(&name).filter(|m| m.file == file)
    }

    pub(crate) fn place(&self, file: &str) -> Place<'_> {
        static NONE: std::sync::LazyLock<Imported> = std::sync::LazyLock::new(Imported::new);
        let named = modules::named(file).and_then(|(name, _)| self.modules.get_key_value(&name));
        Place {
            all: &self.modules,
            imported: if crate::is_python(file) {
                self.imported.get(file).unwrap_or(&NONE)
            } else {
                &self.stories
            },
            own: named
                .filter(|(_, m)| m.file == file)
                .map(|(name, m)| (name.as_str(), m)),
        }
    }

    /// What a name with dots stands for in a file, if one of the project's
    /// Python files gives it.
    pub fn resolve(&self, file: &str, chain: &str) -> Option<Key> {
        self.place(file).resolve(chain)
    }

    /// Whether a file, or a folder with some in it, is imported by a name.
    pub(crate) fn is_module(&self, name: &str) -> bool {
        known(&self.modules, name)
    }

    /// Names that are asked of a Python file that does not give them.
    /// `texts` are those that were read.
    pub fn missing<'a>(&self, texts: impl IntoIterator<Item = (&'a str, &'a str)>) -> Vec<Diagnostic> {
        let mut out = Vec::new();
        let set = |key: &Key| self.given(key).is_some();
        for (file, text) in texts {
            // The one that Ren'Py reads as a script has its name from that.
            let named = modules::named(file).filter(|(name, _)| !name.ends_with("_ren"));
            if named.is_some_and(|(name, _)| !name.split('.').all(is_name)) {
                let message =
                    "A story can not import a file with this name. Use letters, digits and _, and no digit first.";
                let end = text.find('\n').unwrap_or(text.len());
                let mut d = Diagnostic::new(file.into(), 1, Span::new(0, end), message);
                d.warning = true;
                out.push(d);
            }
            for name in self.files.get(file).into_iter().flatten() {
                let Some((of, own)) = name
                    .key
                    .name
                    .rsplit_once('.')
                    .filter(|_| name.key.space == Space::Module)
                else {
                    continue;
                };
                let Some(module) = self.modules.get(of).filter(|m| !m.open) else {
                    continue;
                };
                if module.gives.contains(own)
                    || module.has.contains(own)
                    || own.starts_with("__")
                    || self.is_module(&name.key.name)
                    || in_code(own).is_some()
                    || matches!(own, "renpy" | "renkatsu")
                    || set(&name.key)
                {
                    continue;
                }
                let line = text[..name.span.start as usize].matches('\n').count() as u32 + 1;
                let message = format!("'{own}' is not in {}.", module.file);
                let mut d = Diagnostic::new(file.into(), line, name.span, message);
                d.warning = true;
                out.push(help::suggest(d, own, module.gives.iter().map(String::as_str)));
            }
        }
        out
    }

    /// Puts the tag of who speaks on their attributes.
    fn put_tags(&self, found: &mut [Name]) {
        for name in found {
            let speaker = name.key.scope.as_deref().and_then(|s| s.strip_prefix('@'));
            if let Some(tag) = speaker.and_then(|s| self.images.get(s)) {
                name.key.scope = Some(tag.clone());
            }
        }
    }

    /// The name at a byte of a file, whose text may have changed since the
    /// others were read.
    pub fn at(&self, file: &str, text: &str, at: usize, registry: &Registry) -> Option<Name> {
        let mut found = read(text, registry.of(file), self.place(file)).out;
        self.put_tags(&mut found);
        in_order(&found, at).cloned()
    }

    /// Every place of a name, by file.
    pub fn uses<'a>(&'a self, key: &'a Key) -> impl Iterator<Item = (&'a str, Span)> + 'a {
        let files = self.files.iter();
        files.flat_map(move |(file, names)| {
            let own = names.iter().filter(move |n| n.key == *key);
            own.map(move |n| (file.as_str(), n.span))
        })
    }

    /// Where `text`, that of a file, has a name as it is written. One that
    /// Python imports under another name is not among them.
    pub fn places(&self, key: &Key, file: &str, text: &str) -> Vec<Range<usize>> {
        let uses = self.uses(key).filter(|u| u.0 == file);
        uses.map(|(_, s)| s.start as usize..s.end as usize)
            .filter(|s| text.get(s.clone()) == Some(key.own()))
            .collect()
    }

    /// Where a name is given: the place that says what it is, or else the
    /// first that sets it.
    pub fn given(&self, key: &Key) -> Option<(&str, Span)> {
        let files = self.files.iter();
        let own = files.flat_map(|(f, names)| names.iter().map(move |n| (f, n)));
        let own = own.filter(|(_, n)| n.key == *key && n.role > Role::Uses);
        // Of several, the first.
        let best = own.rev().max_by_key(|(_, n)| n.role);
        best.map(|(file, n)| (file.as_str(), n.span)).or_else(|| {
            let module = self.modules.get(&key.name).filter(|_| key.space == Space::Module)?;
            Some((module.file.as_str(), Span::new(0, 0)))
        })
    }

    /// The name at a byte of a file as it was read.
    pub fn in_file(&self, file: &str, at: usize) -> Option<&Name> {
        in_order(self.files.get(file)?, at)
    }

    /// Why a name cannot be given another, if so.
    pub fn refuses(&self, key: &Key, new: &str, registry: &Registry) -> Option<String> {
        let own = key.own();
        if key.space == Space::Scene {
            return Some("A scene has the name of its file".to_owned());
        }
        if key.space == Space::Statement {
            return Some(format!(
                "'{own}' is a statement, and its name is changed where the project adds it"
            ));
        }
        if key.space == Space::Module && self.is_module(&key.name) {
            return Some("A Python file is imported by its own name".to_owned());
        }
        let class = key.scope.as_deref().is_some_and(|s| s.starts_with("class "));
        if class {
            return Some(format!("'{own}' belongs to a class, and its uses cannot all be found"));
        }
        // A time without hours is only used in scripts.
        if key.space != Space::Time && self.given(key).is_none() {
            return Some(format!("No script defines '{own}'"));
        }
        let mut prefixes = self.prefixes.iter();
        let prefix = prefixes.find(|p| own.strip_prefix(p.as_str()).is_some_and(|rest| rest.starts_with('_')));
        if let (Space::Style, Some(prefix)) = (key.space, prefix) {
            return Some(format!("style_prefix \"{prefix}\" finds '{own}' by its name"));
        }
        if new == own {
            return None;
        }
        if key.space == Space::Time {
            let taken = self.files.values().flatten().any(|n| {
                n.key.space == Space::Time && n.role == Role::Gives && n.key.name.to_lowercase() == new.to_lowercase()
            });
            let other = new.to_lowercase() != own.to_lowercase();
            return clock::wrong_name(new)
                .or_else(|| (taken && other).then(|| format!("The clock already has '{new}'")));
        }
        if matches!(key.space, Space::Place | Space::Map) {
            let gives = |n: &Name| n.role == Role::Gives && n.key.space == key.space && n.key.name == new;
            let taken = self.files.values().flatten().any(gives);
            let what = if key.space == Space::Place { "A place" } else { "A map" };
            return wrong_name(what, new).or_else(|| taken.then(|| format!("The project already has '{new}'")));
        }
        if !is_name(new) {
            return Some("A name has letters, digits and _, and does not start with a digit".to_owned());
        }
        let statement = registry.statement_words(&[new]) > 0 && matches!(key.space, Space::Code | Space::Tag);
        if is_reserved(new) || statement {
            return Some(format!("'{new}' is a word of the language"));
        }
        if matches!(key.space, Space::Code | Space::Module) && in_code(new).is_some() {
            return Some(format!("The game already has '{new}'"));
        }
        let name = match key.name.rsplit_once('.') {
            Some((owner, _)) => format!("{owner}.{new}"),
            None => new.to_owned(),
        };
        let mut all = self.files.values().flatten();
        let taken = |k: &Key| {
            let near = key.space == Space::Code || k.scope == key.scope;
            k.space == key.space && k.name == name && near
        };
        // Where the name is used without its module, others may have it.
        let meets = |(file, names): (&String, &Vec<Name>)| {
            let place = self.place(file);
            let alone = place.imported.values().any(|k| k == key)
                || place
                    .own
                    .is_some_and(|(m, _)| key.name.rsplit_once('.').map(|k| k.0) == Some(m));
            alone && names.iter().any(|n| n.key.space == Space::Code && n.key.name == new)
        };
        if all.any(|n| taken(&n.key)) || key.space == Space::Module && self.files.iter().any(meets) {
            return Some(format!("The scripts already use '{new}'"));
        }
        None
    }
}

/// A text with another name at `places`.
pub fn replaced(text: &str, places: &[Range<usize>], new: &str) -> String {
    let mut out = String::new();
    let mut done = 0;
    for place in places {
        out += &text[done..place.start];
        if out.ends_with('\'') {
            out += &new.replace('\'', "\\'");
        } else {
            out += new;
        }
        done = place.end;
    }
    out + &text[done..]
}

fn in_order(names: &[Name], at: usize) -> Option<&Name> {
    // The end of a word is the word too, where nothing else begins.
    let on = |n: &&Name| n.span.start as usize <= at && at < n.span.end as usize;
    let end = |n: &&Name| n.span.end as usize == at;
    names.iter().find(on).or_else(|| names.iter().find(end))
}

#[cfg(test)]
mod tests {
    use super::*;

    const A: &str = r##"define r = Character("Rin", image="rin", color=shade)
default points = 0
default gui.accent = "#f80"

label gate(points=1):
    scene school yard with fade_slow
    show rin happy -sad at spot("Door"), left_side behind mia
    r smile "The gate has [points!t] points." with gate
    look rin at mia eyes
    $ points += twice(n=points)
    menu gate_menu:
        "The gate" if points > 3 and not late:
            jump gate.inside
        "Go":
            call gate(points=2) from _call_gate
label .inside:
    call screen shop(points)
    play music gate fadein points
    return points
    pick:
        rin caption "[points]" if late:
            pass
"##;
    const B: &str = r##"actor rin:
    card "Characters/Rin.png"
    expression happy = face(eyes=3)
    pose smile = "Smile"
image rin sad = "a.png"
init python:
    def twice(n, gate=points):
        points = n
        return points * 2 + gate
    def add():
        global points
        points = late = 1
        return [f"{points} rin", store.points, r.points]
    class Girl:
        late = 1
        def __init__(self, n):
            self.points = n
            late
    x = Girl(n=points)
screen shop(gate, n=2):
    default late = 1
    vbox spacing points:
        text "[late] of [points]" size n style "gate"
        textbutton "gate" action [Jump("gate"), Show("shop", n=3), SetVariable("late", late)]
        use shop(gate=1)
style gate is shop
transform left_side:
    linear 1.0 xalign points
label end:
    jump gate
"##;

    /// The places of what is at `word` after `before` in B or A, as the
    /// file, line and column of each.
    #[track_caller]
    fn places(before: &str, word: &str) -> String {
        let registry = Registry::renkatsu();
        let names = Names::read([("a", A), ("b", B)], &registry);
        let (file, text) = if A.contains(before) { ("a", A) } else { ("b", B) };
        let at = text.find(before).unwrap();
        let at = at + text[at..].find(word).unwrap();
        let Some(name) = names.in_file(file, at) else {
            return "nothing".to_owned();
        };
        assert_eq!(names.at(file, text, at, &registry).as_ref(), Some(name));
        let own = name.key.name.rsplit('.').next().unwrap();
        let told = names.uses(&name.key).map(|(file, span)| {
            let text = if file == "a" { A } else { B };
            assert_eq!(&text[span.start as usize..span.end as usize], own);
            let line = text[..span.start as usize].matches('\n').count() + 1;
            format!("{file}{line}")
        });
        told.collect::<Vec<_>>().join(" ")
    }

    #[test]
    fn each_name_is_found_where_it_means_the_same() {
        // The label, not the variable, the screen's own or what is said.
        assert_eq!(places("label gate", "gate"), "a5 a13 a15 b24 b30");
        assert_eq!(places("label .inside", "inside"), "a13 a16");
        assert_eq!(places("menu gate_menu", "gate_menu"), "a11");
        assert_eq!(places("with gate", "gate"), "a8 a18");
        // A function's own name is not the story's.
        assert_eq!(
            places("default points", "points"),
            "a2 a5 a8 a10 a10 a12 a15 a17 a18 a19 a21 b7 b11 b12 b13 b13 b19 b22 b23 b28"
        );
        assert_eq!(places("        points = n", "points"), "b8 b9");
        assert_eq!(places("def twice", "gate"), "b7 b9");
        assert_eq!(places("def twice", "n,"), "a10 b7 b8");
        assert_eq!(places("def __init__", "n)"), "b16 b17 b19");
        assert_eq!(places("def twice", "twice"), "a10 b7");
        assert_eq!(places("points = late", "late"), "b12");
        assert_eq!(places("global points", "points"), places("default points", "points"));
        assert_eq!(places("        late = 1", "late"), "b15");
        assert_eq!(places("            late\n", "late"), "a12 a21 b18 b24");
        // A screen's own.
        assert_eq!(places("default late", "late"), "b21 b23 b24");
        assert_eq!(places("screen shop(gate", "n="), "b20 b23 b24");
        assert_eq!(places("screen shop(gate", "gate"), "b20 b25");
        assert_eq!(places("screen shop", "shop"), "a17 b20 b24 b25");
        assert_eq!(places("style gate", "gate"), "b23 b26");
        // Who is shown, and how.
        assert_eq!(places("actor rin", "rin"), "a1 a7 a9 a21 b1 b5");
        assert_eq!(places("expression happy", "happy"), "a7 b3");
        assert_eq!(places("pose smile", "smile"), "a8 b4");
        assert_eq!(places("-sad", "sad"), "a7 b5");
        assert_eq!(places("behind mia", "mia"), "a7 a9");
        assert_eq!(places("define r", "r "), "a1 a8 b13");
        assert_eq!(places("left_side behind", "left_side"), "a7 b27");
        assert_eq!(places("gui.accent", "accent"), "a3");
        assert_eq!(places("The gate has", "gate"), "nothing");
    }

    #[test]
    fn it_is_known_where_a_name_is_given() {
        let names = Names::read([("a", A), ("b", B)], &Registry::renkatsu());
        let given = |space, name: &str, scope: Option<&str>| {
            let key = Key {
                space,
                name: name.to_owned(),
                scope: scope.map(str::to_owned),
            };
            let Some((file, span)) = names.given(&key) else {
                return "nowhere".to_owned();
            };
            let text = if file == "a" { A } else { B };
            format!("{file}{}", text[..span.start as usize].matches('\n').count() + 1)
        };
        let code = |name, scope| given(Space::Code, name, scope);
        assert_eq!(code("points", None), "a2");
        assert_eq!(code("gui.accent", None), "a3");
        assert_eq!(code("gui", None), "nowhere");
        assert_eq!(code("late", None), "nowhere");
        assert_eq!(code("late", Some("add")), "nowhere");
        assert_eq!(code("late", Some("screen shop")), "b21");
        assert_eq!(code("n", Some("twice")), "b7");
        assert_eq!(code("n", Some("screen shop")), "b20");
        assert_eq!(code("points", Some("twice")), "b8");
        assert_eq!(code("twice", None), "b7");
        assert_eq!(code("Girl", None), "b14");
        assert_eq!(code("x", None), "b19");
        assert_eq!(code("left_side", None), "b27");
        assert_eq!(given(Space::Label, "gate", None), "a5");
        assert_eq!(given(Space::Label, "gate.inside", None), "a16");
        assert_eq!(given(Space::Label, "gate_menu", None), "a11");
        assert_eq!(given(Space::Screen, "shop", None), "b20");
        assert_eq!(given(Space::Style, "gate", None), "b26");
        assert_eq!(given(Space::Tag, "rin", None), "b1");
        assert_eq!(given(Space::Tag, "mia", None), "nowhere");
        assert_eq!(given(Space::Attribute, "smile", Some("rin")), "b4");
        assert_eq!(given(Space::Attribute, "sad", Some("rin")), "b5");
    }

    #[test]
    fn a_text_being_typed_is_read_at_every_letter() {
        let registry = Registry::renkatsu();
        let odd = "define é = Character('Rín', image='rín sad')\nlabel ß.ü:\n    é ñ \"\"\"a [é!t] {b}\n\n\"\"\"\n    \
                   $ é.x = f'{é}' + `a`\ninit python:\n    def é(ü, *a, b=(1, '(')): return ü\n    class É(: pass\n    \
                   for é, ü in x: a = b = é == 1\nscreen ö(é='\"'):\n    text é style 'ñ' action Show('ö', é=1, [\n";
        for text in [A, B, odd] {
            for (end, _) in text.char_indices() {
                for from in [0, text.len() / 3, text.len() / 2] {
                    let Some(part) = text.get(from..end) else { continue };
                    let names = Names::read([("a", part)], &registry);
                    for name in &names.files["a"] {
                        let own = name.key.name.rsplit('.').next().unwrap();
                        let there = &part[name.span.start as usize..name.span.end as usize];
                        assert!(there == own || name.key.space == Space::Scene, "{there} is not {own}");
                    }
                }
            }
        }
    }

    /// Reads a Ren'Py game: with `RK_RENPY_GAME` set to its folder.
    #[test]
    fn the_labels_a_game_jumps_to_are_found() {
        let Some(folder) = std::env::var_os("RK_RENPY_GAME") else {
            return;
        };
        let files = std::fs::read_dir(folder).unwrap().map(|f| f.unwrap().path());
        let scripts = files.filter(|p| p.extension().is_some_and(|e| e == "rpy"));
        let texts: Vec<(String, String)> = scripts
            .map(|p| (p.display().to_string(), std::fs::read_to_string(&p).unwrap()))
            .collect();
        let registry = Registry::renkatsu();
        let names = Names::read(texts.iter().map(|(f, t)| (f.as_str(), t.as_str())), &registry);
        let mut labels = 0;
        for name in names.files.values().flatten() {
            if name.key.space == Space::Label {
                labels += 1;
                assert!(names.given(&name.key).is_some(), "{:?}", name.key);
            }
        }
        assert!(labels > 3);
    }

    #[test]
    fn a_new_name_has_to_fit() {
        let registry = Registry::renkatsu();
        let names = Names::read([("a", A), ("b", B)], &registry);
        let key = |space, name: &str, scope: Option<&str>| Key {
            space,
            name: name.to_owned(),
            scope: scope.map(str::to_owned),
        };
        let points = key(Space::Code, "points", None);
        let why = |key: &Key, new: &str| names.refuses(key, new, &registry).unwrap_or_default();
        assert_eq!(why(&points, "score"), "");
        assert_eq!(why(&points, "points"), "");
        assert_eq!(why(&points, "late"), "The scripts already use 'late'");
        assert_eq!(why(&points, "3x"), why(&points, "a b"));
        assert_eq!(why(&points, "show"), "'show' is a word of the language");
        assert_eq!(why(&points, "class"), "'class' is a word of the language");
        assert_eq!(why(&points, "dissolve"), "The game already has 'dissolve'");
        let label = key(Space::Label, "gate", None);
        assert_eq!(why(&label, "points"), "");
        assert_eq!(why(&label, "end"), "The scripts already use 'end'");
        assert_eq!(why(&key(Space::Tag, "mia", None), "aki"), "No script defines 'mia'");
    }
}
