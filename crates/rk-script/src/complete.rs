// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What can be written at a place in a script: the words of the language,
//! the names the scripts give and what the project holds, each only where
//! it fits. As the colours do, it reads the text by itself, up to the
//! cursor.

mod clock;
mod pick;
mod place;

use std::collections::BTreeSet;

use crate::highlight::{rows, Reads, CLAUSES};
use crate::index::{Given, Gives};
use crate::lint::ProjectNames;
use crate::modules::absolute;
use crate::names::{locals, Names, Role, Space};
use crate::reference::{entries, find, in_code, Entry, Kind};
use crate::source::is_word_char;
use crate::statements::Registry;
use crate::topic::{above, first_word};

/// What is known of the project.
pub struct World<'a> {
    pub given: &'a [Given],
    pub names: &'a Names,
    pub project: &'a ProjectNames,
    pub registry: &'a Registry,
    /// The file that is written.
    pub file: &'a str,
}

impl<'a> World<'a> {
    /// What the project's Python files give by a name of this one.
    fn module_gives(&self, chain: &str) -> Option<&'a Given> {
        let key = self.names.resolve(self.file, chain)?;
        self.given.iter().find(|g| g.key == key)
    }
}

/// What something offered is.
#[derive(Clone, Copy, Debug)]
pub enum Offered {
    /// A word of the language, or a part of what it explains.
    Word(Option<&'static Entry>, Option<&'static str>),
    /// One of the world's `given`.
    Given(usize),
    /// A name that only this function or screen knows.
    Local,
    /// The name of a value given to a function.
    Parameter,
    Attribute,
    Scene,
    Picture,
    Sound,
    Pose,
    Animation,
    Camera,
    Light,
    Door,
    Prop,
    Marker,
    Place,
    Map,
    Icon,
    Card,
    /// A time or a day of the clock.
    Time,
}

#[derive(Clone, Debug)]
pub struct Item {
    pub name: String,
    /// What is written for it.
    pub insert: String,
    /// How many characters before the end of that the cursor goes.
    pub back: usize,
    /// How many bytes after the cursor it takes the place of: the quote or
    /// bracket that it ends with is there already.
    pub over: usize,
    /// The characters of the name that were typed.
    pub lit: Vec<usize>,
    pub offered: Offered,
    pub detail: String,
    order: u8,
}

/// What is offered at a place.
#[derive(Clone, Debug)]
pub struct Offers {
    /// The byte where what it replaces starts. It ends at the cursor.
    pub from: usize,
    pub items: Vec<Item>,
    /// One of them has to come for the line to be whole.
    pub needed: bool,
}

/// A function's or a screen's call being written.
#[derive(Clone, Debug, PartialEq)]
pub struct Signature {
    /// The byte its brackets open at.
    pub at: usize,
    pub code: String,
    /// The part of the code that the cursor is at.
    pub lit: std::ops::Range<usize>,
    /// What that is for, or else the whole.
    pub about: String,
}

/// Python's own functions that stories use most.
const BUILTINS: &[&str] = &[
    "abs",
    "all",
    "any",
    "bool",
    "dict",
    "enumerate",
    "float",
    "int",
    "len",
    "list",
    "max",
    "min",
    "print",
    "range",
    "round",
    "set",
    "sorted",
    "str",
    "sum",
    "tuple",
    "zip",
];
/// What stands in an explanation for something else.
const PLACEHOLDERS: &[&str] = &[
    "arguments",
    "attributes",
    "channel",
    "character",
    "condition",
    "file",
    "label",
    "language",
    "name",
    "parameters",
    "priority",
    "seconds",
    "slot",
    "state",
    "transition",
    "value",
];
/// The statements that stories are mostly made of, offered first.
const COMMON: &[&str] = &[
    "call",
    "hide",
    "if",
    "jump",
    "label",
    "menu",
    "pause",
    "play music",
    "play sound",
    "return",
    "scene",
    "show",
];
/// The channels to `play` on, beside those that are statements.
const CHANNELS: &[&str] = &["audio"];
/// The words that begin a line of a movement: how the values change, and
/// what the line does. The other ways are only offered once typed.
const MOVES: &[&str] = &["linear", "ease", "easein", "easeout", "pause"];
const BLOCKS: &[&str] = &["parallel", "block", "choice", "contains"];
/// What a movement can answer.
const EVENTS: &[&str] = &["show", "hide", "replace", "replaced"];
/// Properties that only a transform takes.
const MOVING: &[&str] = &[
    "additive",
    "angle",
    "around",
    "blur",
    "crop",
    "fit",
    "matrixcolor",
    "radius",
    "subpixel",
    "xcenter",
    "xpan",
    "xtile",
    "xycenter",
    "ycenter",
    "ypan",
    "ytile",
];
/// Clauses that a number or a name made here comes after.
const NUMBERS: &[&str] = &[
    "as",
    "blend",
    "color",
    "fadein",
    "fadeout",
    "fov",
    "from",
    "intensity",
    "onlayer",
    "over",
    "speed",
    "volume",
    "zorder",
];

const SLOTS: &[&str] = &[
    "all",
    "top",
    "bottom",
    "bra",
    "underwear",
    "gloves",
    "pantyhose",
    "socks",
    "shoes",
    "outdoor_shoes",
];

/// Brackets that are open at the cursor.
#[derive(Default)]
struct Frame<'a> {
    callee: &'a str,
    /// The name's first byte in the statement, and the bracket's.
    at: usize,
    open: usize,
    commas: usize,
    /// The argument being given a value by its name, and those given.
    parameter: &'a str,
    given: Vec<&'a str>,
}

/// A statement up to the cursor.
#[derive(Default)]
struct Cut<'a> {
    frames: Vec<Frame<'a>>,
    /// The string the cursor is in: its quote, and where its text starts.
    quote: Option<(char, usize)>,
    /// `f"..."`.
    formatted: bool,
    /// The words and strings before the cursor's word, outside brackets.
    words: Vec<&'a str>,
    /// There was a `=` outside brackets.
    equals: bool,
    comment: bool,
    /// Something other than spaces and words comes right before.
    sign: Option<char>,
}

/// Reads a statement up to the byte `end`, where the cursor's word starts.
fn cut(text: &str, end: usize) -> Cut<'_> {
    let mut c = Cut::default();
    let mut at = 0;
    while at < end {
        let char = text[at..].chars().next().unwrap_or(' ');
        if let '"' | '\'' | '`' = char {
            let marks = String::from(char).repeat(3);
            let close = if text[at..].starts_with(&marks) {
                &marks[..]
            } else {
                &marks[..1]
            };
            let start = at + close.len();
            let mut to = start;
            let closed = loop {
                if to >= text.len() {
                    break false;
                }
                if text[to..].starts_with(close) {
                    break true;
                }
                let skip = usize::from(text[to..].starts_with('\\'));
                to += text[to..].chars().take(1 + skip).map(char::len_utf8).sum::<usize>();
            };
            let lead = text[..at].trim_end_matches(is_word_char);
            let prefix = &text[lead.len()..at];
            c.formatted = prefix.len() <= 2 && prefix.contains(['f', 'F']);
            if !closed || to >= end && start <= end {
                c.quote = Some((char, start.min(end)));
                return c;
            }
            at = to + close.len();
            if c.frames.is_empty() {
                c.words.push(&text[start - close.len()..at]);
            }
            c.sign = Some(char);
            continue;
        }
        if is_word_char(char) {
            let stop = text[at..end].find(|c| !is_word_char(c) && c != '.');
            let stop = stop.map_or(end, |n| at + n);
            if c.frames.is_empty() {
                c.words.push(&text[at..stop]);
            }
            c.sign = None;
            at = stop;
            continue;
        }
        match char {
            '#' => {
                let line = text[at..end].find('\n');
                c.comment = line.is_none();
                at = line.map_or(end, |n| at + n);
                continue;
            }
            '(' | '[' | '{' => {
                let word = |c: char| is_word_char(c) || c == '.';
                let head = text[..at].trim_end_matches(word);
                let callee = if char == '(' { &text[head.len()..at] } else { "" };
                c.frames.push(Frame {
                    callee,
                    at: head.len(),
                    open: at,
                    ..Frame::default()
                });
            }
            ')' | ']' | '}' => {
                c.frames.pop();
            }
            ',' => {
                if let Some(f) = c.frames.last_mut() {
                    f.commas += 1;
                    f.parameter = "";
                }
            }
            '=' => {
                let before = text[..at].trim_end();
                let compares = text[at + 1..].starts_with('=') || before.ends_with(['=', '!', '<', '>']);
                match c.frames.last_mut() {
                    Some(f) if !compares && !f.callee.is_empty() => {
                        let head = before.trim_end_matches(is_word_char);
                        f.parameter = &before[head.len()..];
                        f.given.push(f.parameter);
                    }
                    Some(_) => {}
                    None => c.equals |= !compares,
                }
            }
            _ => {}
        }
        if !char.is_whitespace() {
            c.sign = Some(char);
        }
        at += char.len_utf8();
    }
    c
}

/// How well a name fits what was typed, less being better, and which of
/// its characters those are.
fn fits(name: &str, typed: &str) -> Option<(u32, Vec<usize>)> {
    if typed.is_empty() {
        return Some((0, Vec::new()));
    }
    let count = typed.chars().count();
    if name.starts_with(typed) {
        return Some((0, (0..count).collect()));
    }
    let low = |c: char| c.to_lowercase().next().unwrap_or(c);
    let name: Vec<char> = name.chars().collect();
    let typed: Vec<char> = typed.chars().map(low).collect();
    let same = |at: usize| name[at..].iter().zip(&typed).all(|(a, b)| low(*a) == *b);
    let begins = |at: usize| {
        let new = !name[at].is_lowercase() && at > 0 && name[at - 1].is_lowercase();
        at == 0 || !name[at - 1].is_alphanumeric() || new
    };
    let places = 0..(name.len() + 1).saturating_sub(count);
    if let Some(at) = places.clone().find(|at| begins(*at) && same(*at)) {
        return Some((if at == 0 { 1 } else { 2 }, (at..at + count).collect()));
    }
    // Three letters may be anywhere, and two may begin its words, as `tv`
    // does for `ToggleVariable`.
    if let Some(at) = places.clone().find(|at| count > 2 && same(*at)) {
        return Some((3, (at..at + count).collect()));
    }
    let mut lit: Vec<usize> = Vec::new();
    for (i, c) in name.iter().enumerate() {
        let goes_on = lit.last().is_some_and(|l| l + 1 == i);
        if typed.get(lit.len()) == Some(&low(*c)) && (goes_on || begins(i)) {
            lit.push(i);
        }
    }
    (count > 1 && lit.len() == count).then_some((4, lit))
}

struct Collect<'a> {
    world: &'a World<'a>,
    items: Vec<Item>,
    /// A function is given here, for the game to call.
    hands_over: bool,
}

/// Whether a function that comes after this is given to the game, which
/// calls it: `config.label_callbacks += [` or `callback=`.
fn hands_over(before: &str) -> bool {
    let before = before
        .trim_end_matches(|c: char| is_word_char(c) || c == '.')
        .trim_end();
    let list = before.strip_suffix('[').unwrap_or(before).trim_end();
    let named = list.strip_suffix("+=").or_else(|| list.strip_suffix('='));
    let named = named.or_else(|| before.strip_suffix(".append("));
    let name = named.unwrap_or_default().trim_end();
    name.ends_with("callback") || name.ends_with("callbacks")
}

impl<'a> Collect<'a> {
    fn put(&mut self, name: &str, insert: String, offered: Offered, detail: &str, order: u8) {
        self.items.push(Item {
            name: name.to_owned(),
            insert,
            back: 0,
            over: 0,
            lit: Vec::new(),
            offered,
            detail: detail.to_owned(),
            order,
        });
    }

    /// A name, with brackets that the cursor goes into if it is called.
    fn call(&mut self, name: &str, offered: Offered, detail: &str, order: u8, empty: bool) {
        if self.hands_over {
            return self.put(name, name.to_owned(), offered, detail, order);
        }
        self.put(name, format!("{name}()"), offered, detail, order);
        if let Some(item) = self.items.last_mut() {
            item.back = usize::from(!empty);
        }
    }

    /// Something the project gives, by the name it has here.
    fn give(&mut self, i: usize, name: &str, order: u8) {
        let g = &self.world.given[i];
        match g.gives {
            Gives::Function | Gives::Class => {
                let empty = g.code.contains("()");
                self.call(name, Offered::Given(i), "", order, empty);
            }
            _ => self.put(name, name.to_owned(), Offered::Given(i), "", order),
        }
    }

    /// The names the stories give.
    fn given(&mut self, kinds: &[Gives], order: u8) {
        for (i, g) in self.world.given.iter().enumerate() {
            if kinds.contains(&g.gives) && g.key.space != Space::Module {
                self.give(i, &g.name, order);
            }
        }
    }

    /// What Python files give that has a name of its own here: in the file
    /// itself, and where it is imported.
    fn imported(&mut self, order: u8) {
        let place = self.world.names.place(self.world.file);
        let own = place.own.map(|(name, _)| format!("{name}."));
        for (i, g) in self.world.given.iter().enumerate() {
            if g.key.space != Space::Module {
                continue;
            }
            let alone = own.as_ref().and_then(|o| g.key.name.strip_prefix(o.as_str()));
            if let Some(name) = alone.filter(|n| !n.contains('.') && g.gives != Gives::Module) {
                self.give(i, name, order);
            }
            for (name, _) in place.imported.iter().filter(|(_, key)| **key == g.key) {
                self.give(i, name, order);
            }
        }
    }

    /// The project's Python files, by the names they are imported by.
    fn modules(&mut self) {
        for (i, g) in self.world.given.iter().enumerate() {
            if g.gives == Gives::Module && g.file != self.world.file {
                self.put(&g.name, g.name.clone(), Offered::Given(i), "", 0);
            }
        }
        for name in ["renkatsu", "renpy", "store"] {
            self.put(name, name.to_owned(), Offered::Word(None, None), "", 1);
        }
    }

    /// What a module gives, and those inside it. With `calls` functions
    /// come with their brackets.
    fn members(&mut self, module: &str, calls: bool) {
        for (i, g) in self.world.given.iter().enumerate() {
            let inside = g.key.name.strip_prefix(module).and_then(|n| n.strip_prefix('.'));
            let Some(name) = inside.filter(|n| g.key.space == Space::Module && !n.contains('.')) else {
                continue;
            };
            // Those that begin with _ are its own business.
            let order = u8::from(name.starts_with('_')) * 3;
            if calls {
                self.give(i, name, order);
            } else {
                self.put(name, name.to_owned(), Offered::Given(i), "", order);
            }
        }
    }

    /// What can come in a line that imports. False if `words` are no such
    /// line.
    fn import(&mut self, words: &[&str], text: &str) -> bool {
        match words {
            ["import", ..] | ["from"] => {
                // Not a new name after `as`.
                if words.last() != Some(&"as") {
                    self.modules();
                }
            }
            ["from", _] => self.put("import", "import ".to_owned(), Offered::Word(None, None), "", 0),
            ["from", module, "import", ..] => {
                let dots = text.split(module).next().unwrap_or_default().matches('.').count();
                let own = self.world.names.place(self.world.file).own;
                let own = own.map(|(name, m)| (name, m.package));
                let module = absolute(dots, module, own).unwrap_or_default();
                if words.last() == Some(&"as") {
                } else if matches!(module.as_str(), "store" | "renpy.store") {
                    self.given(&[Gives::Variable, Gives::Constant, Gives::Character], 0);
                    self.given(&[Gives::Function, Gives::Class], 0);
                    self.items.iter_mut().for_each(|i| {
                        (i.insert, i.back) = (i.name.clone(), 0);
                    });
                } else {
                    self.members(&module, false);
                }
            }
            _ => return false,
        }
        true
    }

    fn labels(&mut self, within: &str) {
        let given = self.world.given;
        // The labels with a dot belong to the last one without.
        for (i, g) in given.iter().enumerate().filter(|(_, g)| g.gives == Gives::Label) {
            let owner = g.key.name.split('.').next().unwrap_or_default();
            let name = if g.key.name.contains('.') && owner == within {
                &g.key.name[owner.len()..]
            } else {
                &g.key.name
            };
            self.put(name, name.to_owned(), Offered::Given(i), "", 0);
        }
    }

    /// Who can be shown.
    fn tags(&mut self, pictures: bool) {
        let mut seen = BTreeSet::new();
        for (i, g) in self.world.given.iter().enumerate() {
            if g.gives == Gives::Actor || pictures && g.gives == Gives::Image {
                let name = &g.key.name;
                if seen.insert(name.clone()) {
                    self.put(name, name.clone(), Offered::Given(i), "", 0);
                }
            }
        }
        if pictures {
            for name in &self.world.project.images {
                self.put(name, name.clone(), Offered::Picture, "", 1);
            }
        }
    }

    /// The expressions, outfits and poses of a tag.
    fn attributes(&mut self, tag: &str, written: &[&str]) {
        let world = self.world;
        let names = world.names.files.values().flatten();
        let own = names.filter(|n| n.key.space == Space::Attribute && n.role == Role::Gives);
        let own = own.filter(|n| n.key.scope.as_deref() == Some(tag));
        let all: BTreeSet<&str> = own.map(|n| n.key.name.as_str()).collect();
        for name in all {
            if !written.contains(&name) {
                self.put(name, name.to_owned(), Offered::Attribute, tag, 0);
            }
        }
    }

    /// Names in quotes. `open` when the cursor is in the quotes already.
    fn quoted(&mut self, names: &BTreeSet<String>, offered: Offered, open: Option<&str>) {
        for name in names {
            let insert = match open {
                Some(close) => format!("{name}{close}"),
                None => format!("\"{name}\""),
            };
            self.put(name, insert, offered, "", 0);
        }
    }

    /// The parts of a statement that are written as they are.
    fn parts(&mut self, entry: Option<&'static Entry>, written: &[&str]) {
        let Some(entry) = entry else { return };
        for (part, _) in &entry.parts {
            if !PLACEHOLDERS.contains(part) && !written.contains(part) {
                self.put(part, (*part).to_owned(), Offered::Word(Some(entry), Some(part)), "", 1);
            }
        }
    }

    fn words(&mut self, words: &[&'static str], entry: Option<&'static Entry>) {
        for word in words {
            self.put(word, (*word).to_owned(), Offered::Word(entry, None), "", 0);
        }
    }

    fn transitions(&mut self) {
        for first in [
            "dissolve",
            "fade",
            "pixellate",
            "blinds",
            "wipeleft",
            "slideleft",
            "pushleft",
            "irisout",
            "vpunch",
            "move",
        ] {
            let Some(entry) = find(Kind::Value, first) else {
                continue;
            };
            for name in &entry.names {
                self.put(name, (*name).to_owned(), Offered::Word(Some(entry), None), "", 1);
            }
        }
        for name in ["Dissolve", "Fade", "Pixellate", "ImageDissolve", "CropMove", "PushMove"] {
            if let Some(entry) = find(Kind::Type, name) {
                self.call(name, Offered::Word(Some(entry), None), "", 2, false);
            }
        }
        self.given(&[Gives::Constant], 0);
    }

    fn places(&mut self) {
        if let Some(entry) = find(Kind::Value, "left") {
            for name in entry.names.iter().filter(|n| !matches!(**n, "reset" | "default")) {
                let order = if name.starts_with("off") { 3 } else { 2 };
                self.put(name, (*name).to_owned(), Offered::Word(Some(entry), None), "", order);
            }
        }
        if let Some(entry) = find(Kind::Function, "spot") {
            for name in &self.world.project.spots {
                self.put(name, format!("spot(\"{name}\")"), Offered::Place, "spot", 1);
            }
            self.call("spot", Offered::Word(Some(entry), None), "", 0, false);
        }
        self.given(&[Gives::Transform], 0);
    }

    /// Whatever a piece of code can start with.
    fn code(&mut self, source: &str, at: usize, actions: bool) {
        for (name, owner) in own(source, at, self.world.registry) {
            self.put(&name, name.clone(), Offered::Local, &owner, 0);
        }
        self.imported(1);
        // A Python file does not see the story's names by themselves.
        if !self.world.registry.is_python() {
            self.given(&[Gives::Variable, Gives::Constant, Gives::Character], 1);
            self.given(&[Gives::Function, Gives::Class, Gives::Transform], 1);
        }
        for entry in entries() {
            let order = match entry.kind {
                Kind::Action if actions => 0,
                Kind::Function | Kind::Type | Kind::Value => 2,
                Kind::Action => 3,
                Kind::Word => 4,
                _ => continue,
            };
            for name in entry.names.iter().filter(|n| !n.contains('.')) {
                let offered = Offered::Word(Some(entry), None);
                if matches!(entry.kind, Kind::Value | Kind::Word) {
                    self.put(name, (*name).to_owned(), offered, "", order);
                } else {
                    self.call(name, offered, "", order, takes_nothing(entry));
                }
            }
        }
        for name in BUILTINS {
            self.call(name, Offered::Word(None, None), "Python", 4, false);
        }
    }

    /// The names of the picture files, open quotes ended.
    fn picture_files(&mut self, close: &str) {
        let none = BTreeSet::new();
        let files = self.world.project.pictures.as_ref().unwrap_or(&none);
        self.quoted(files, Offered::Picture, Some(close));
    }

    fn sound_files(&mut self, close: &str) {
        let none = BTreeSet::new();
        let files = self.world.project.sounds.as_ref().unwrap_or(&none);
        self.quoted(files, Offered::Sound, Some(close));
    }

    /// What a line of a movement takes after `words`. Returns whether it
    /// is one of a few names.
    fn movement(&mut self, cut: &Cut<'_>, typed: &str) -> bool {
        use crate::atl::WARPERS;
        let words = &cut.words[..];
        // `align (0.5, 0.5)` has its value.
        let valued = cut.sign.is_some_and(|s| matches!(s, ')' | ']'));
        let entry = find(Kind::Statement, "transform");
        let part = |name: &str| entry.and_then(|e| e.part_name(name));
        let first = words.first().copied().unwrap_or_default();
        let before = words.last().copied().unwrap_or_default();
        if words.is_empty() {
            for name in MOVES {
                self.put(name, format!("{name} "), Offered::Word(entry, part(name)), "", 0);
            }
            for name in WARPERS.iter().filter(|w| !MOVES.contains(w) && !typed.is_empty()) {
                self.put(name, format!("{name} "), Offered::Word(entry, None), "", 4);
            }
            for name in BLOCKS {
                self.put(name, format!("{name}:"), Offered::Word(entry, part(name)), "", 2);
            }
            self.put(
                "repeat",
                "repeat".to_owned(),
                Offered::Word(entry, part("repeat")),
                "",
                0,
            );
            for name in ["on", "function"] {
                self.put(name, format!("{name} "), Offered::Word(entry, part(name)), "", 2);
            }
            self.given(&[Gives::Transform], 3);
        } else if before == "with" {
            self.transitions();
            return true;
        } else if first == "on" {
            for name in EVENTS.iter().filter(|e| !words.contains(e)) {
                self.put(name, format!("{name}:"), Offered::Word(entry, part("on")), "", 0);
            }
            return true;
        } else if before.starts_with(['"', '\'']) {
            self.words(&["with"], find(Kind::Statement, "with"));
            return false;
        } else if matches!(first, "repeat" | "pause" | "time" | "function" | "event" | "choice")
            || !valued && (WARPERS.contains(&before) || crate::screen::is_transform_property(before))
        {
            // A number, or code.
            return false;
        }
        for entry in entries().iter().filter(|e| e.kind == Kind::Property) {
            for name in &entry.names {
                let moves = crate::screen::is_transform_property(name) && *name != "size";
                if moves && !words.contains(name) {
                    self.put(name, format!("{name} "), Offered::Word(Some(entry), None), "", 1);
                }
            }
        }
        false
    }

    /// What comes after `chain` and its dot.
    fn inside(&mut self, chain: &str) {
        let mut seen = BTreeSet::new();
        let module = self.world.names.resolve(self.world.file, chain);
        if let Some(key) = module.filter(|k| k.space == Space::Module) {
            self.members(&key.name, true);
            seen.extend(self.items.iter().map(|i| i.name.clone()));
        }
        for entry in entries() {
            for name in &entry.names {
                let Some(rest) = name.strip_prefix(chain).and_then(|r| r.strip_prefix('.')) else {
                    continue;
                };
                if rest.contains('.') || !seen.insert(rest.to_owned()) {
                    continue;
                }
                let offered = Offered::Word(Some(entry), None);
                if entry.kind == Kind::Value {
                    self.put(rest, rest.to_owned(), offered, "", 1);
                } else {
                    self.call(rest, offered, "", 1, takes_nothing(entry));
                }
            }
        }
        // What the scripts write there themselves.
        let names = self.world.names;
        let mut all: BTreeSet<&str> = BTreeSet::new();
        for name in names.files.values().flatten().filter(|n| n.key.space == Space::Code) {
            let rest = name.key.name.strip_prefix(chain).and_then(|r| r.strip_prefix('.'));
            all.extend(rest.filter(|r| !r.is_empty() && !r.contains('.')));
        }
        for name in all {
            if seen.insert(name.to_owned()) {
                self.put(name, name.to_owned(), Offered::Word(None, None), "", 0);
            }
        }
        if chain == "store" {
            self.given(&[Gives::Variable, Gives::Constant, Gives::Character], 0);
            self.given(&[Gives::Function, Gives::Class], 0);
        }
    }

    /// The names of the values a function takes.
    fn parameters(&mut self, frame: &Frame<'_>) {
        if frame.callee.is_empty() || !frame.parameter.is_empty() {
            return;
        }
        // The first ones are given without their names.
        let placed = frame.commas.saturating_sub(frame.given.len());
        for (name, about) in takes(frame.callee, self.world).into_iter().skip(placed) {
            if !frame.given.contains(&name.as_str()) {
                self.put(&name, format!("{name}="), Offered::Parameter, &about, 0);
            }
        }
    }

    /// The names a text in quotes can be, as a value of a function.
    fn argument(&mut self, frame: &Frame<'_>, close: &str) {
        let open = Some(close);
        let project = self.world.project;
        let first = frame.commas == 0 && frame.parameter.is_empty() || matches!(frame.parameter, "name" | "tag");
        match (frame.callee, frame.parameter) {
            ("Character", "image") => self.tags(true),
            ("Transform" | "Image" | "SnowBlossom", _) if first => {
                self.picture_files(close);
                self.given(&[Gives::Image], 1);
            }
            ("renpy.show" | "renpy.hide", _) if first => self.tags(true),
            ("renpy.play" | "renpy.music.play" | "renpy.music.queue" | "renpy.sound.play" | "renpy.sound.queue", _)
                if first =>
            {
                self.sound_files(close);
            }
            ("Play" | "Queue", _) if frame.commas == 1 => self.sound_files(close),
            (_, "style") => self.given(&[Gives::Style], 0),
            ("spot", _) if first => self.quoted(&project.spots, Offered::Place, open),
            ("renkatsu.scene", _) if first => self.quoted(&project.scenes, Offered::Scene, open),
            ("renkatsu.actor", _) if first => self.tags(false),
            ("renkatsu.shot", _) if first || frame.parameter == "camera" => {
                self.quoted(&project.cameras, Offered::Camera, open);
            }
            ("renkatsu.light", _) if first => self.quoted(&project.lights, Offered::Light, open),
            ("renkatsu.light_group", _) if first => self.quoted(&project.light_groups, Offered::Light, open),
            ("renkatsu.daytime", _) if first => self.daytimes(open),
            ("renkatsu.place_here", _) if first => self.quoted(&project.places, Offered::Place, open),
            ("renkatsu.map_open", _) if first => self.quoted(&project.maps, Offered::Map, open),
            ("renkatsu.weather", _) if first => self.quoted(&project.weathers, Offered::Time, open),
            ("renkatsu.event", _) if first => self.quoted(&project.events, Offered::Time, open),
            ("renkatsu.door", _) if first => self.quoted(&project.doors, Offered::Door, open),
            ("renkatsu.prop", _) if first => self.quoted(&project.props, Offered::Prop, open),
            ("renkatsu.timeline.play", _) if first || matches!(frame.parameter, "marker" | "to") => {
                self.quoted(&project.markers, Offered::Marker, open);
            }
            (name, _) if first && crate::names::LABELS.contains(&name) => self.labels(""),
            (name, _) if first && crate::names::SCREENS.contains(&name) => self.given(&[Gives::Screen], 0),
            (name, _) if first && crate::names::VARIABLES.contains(&name) => self.given(&[Gives::Variable], 0),
            _ => return,
        }
        // Those that are plain names end their quotes too.
        for item in &mut self.items {
            if item.insert == item.name {
                item.insert += close;
            }
        }
    }
}

/// The names of the function or screen around `at`.
fn own(source: &str, at: usize, registry: &Registry) -> Vec<(String, String)> {
    let start = source[..at].rfind('\n').map_or(0, |n| n + 1);
    let top = above(source, start).last().map(|l| l.as_ptr() as usize);
    let Some(top) = top.map(|p| p - source.as_ptr() as usize) else {
        return Vec::new();
    };
    // Up to the next line at the left.
    let after = &source[at..];
    let mut ends = after.match_indices('\n').map(|(i, _)| i + 1);
    let end = ends.find(|i| after[*i..].starts_with(|c: char| !c.is_whitespace()));
    let end = end.map_or(source.len(), |n| at + n);
    locals(&source[top..end], at - top, registry)
}

fn takes_nothing(entry: &Entry) -> bool {
    entry.usage.first().is_some_and(|u| u.contains("()"))
}

/// What is between the brackets of `code`, by its commas.
fn arguments(code: &str) -> Vec<std::ops::Range<usize>> {
    let Some(open) = code.find('(') else { return Vec::new() };
    let mut out = Vec::new();
    let (mut depth, mut quote, mut from) = (0, None, open + 1);
    let mut put = |from: usize, to: usize| {
        let text = &code[from..to];
        let lead = text.len() - text.trim_start().len();
        if !text.trim().is_empty() {
            out.push(from + lead..from + lead + text.trim().len());
        }
    };
    for (i, c) in code.char_indices().skip_while(|(i, _)| *i < open) {
        match (quote, c) {
            (Some(q), _) => quote = (c != q).then_some(q),
            (None, '"' | '\'') => quote = Some(c),
            (None, '(' | '[' | '{') => depth += 1,
            (None, ')' | ']' | '}') => {
                depth -= 1;
                if depth == 0 {
                    put(from, i);
                    return out;
                }
            }
            (None, ',') if depth == 1 => {
                put(from, i);
                from = i + 1;
            }
            _ => {}
        }
    }
    put(from, code.len());
    out
}

fn plain(argument: &str) -> &str {
    let name = argument.trim_start_matches('*');
    &name[..name.find(|c| !is_word_char(c)).unwrap_or(name.len())]
}

/// What the scripts give that `callee` calls.
fn called<'a>(callee: &str, world: &World<'a>) -> Option<&'a Given> {
    let plain = callee.strip_prefix("store.").unwrap_or(callee);
    if let Some(given) = world.module_gives(callee) {
        return (given.gives == Gives::Function).then_some(given);
    }
    if world.registry.is_python() && plain.len() == callee.len() {
        return None;
    }
    let callee = plain;
    let fits = |g: &&Given| {
        let kind = matches!(
            g.gives,
            Gives::Function | Gives::Screen | Gives::Label | Gives::Transform
        );
        kind && g.name == callee && g.key.space != Space::Module
    };
    world.given.iter().find(fits)
}

/// The names of the values that a function takes, and what each is for.
fn takes(callee: &str, world: &World<'_>) -> Vec<(String, String)> {
    if let Some(given) = called(callee, world) {
        let code = &given.code;
        let all = arguments(code).into_iter().map(|a| plain(&code[a]).to_owned());
        return all.filter(|a| !a.is_empty()).map(|a| (a, String::new())).collect();
    }
    let Some(entry) = in_code(callee) else {
        return Vec::new();
    };
    entry
        .parts
        .iter()
        .map(|(name, about)| ((*name).to_owned(), (*about).to_owned()))
        .collect()
}

/// Where the statement that `at` is in starts, and how it is read. None
/// when one is just begun.
fn row<'a>(source: &'a str, at: usize, registry: &Registry) -> (usize, Option<Reads>, Vec<&'a str>) {
    let start = source[..at].rfind('\n').map_or(0, |n| n + 1);
    let above = above(source, start);
    let top = above
        .last()
        .map_or(start, |l| l.as_ptr() as usize - source.as_ptr() as usize);
    // Brackets may have been opened by a line that is no further left.
    let mut top = top;
    for _ in 0..30 {
        let (_, rows) = rows(&source[top..at], registry);
        let last = rows.last().map(|r| (top + r.start, r.reads));
        match last {
            Some((from, reads)) if from >= start || !cut(&source[from..at], at - from).frames.is_empty() => {
                let line = source[..from].rfind('\n').map_or(0, |n| n + 1);
                return (from, Some(reads), self::above(source, line));
            }
            _ => {}
        }
        // Only when the lines before look as if they go on here.
        let before = source[..top].trim_end();
        if source[start..at].trim().is_empty() && !before.ends_with([',', '(', '[', '{']) || top == 0 {
            break;
        }
        top = before.rfind('\n').map_or(0, |n| n + 1);
        if !before.ends_with([',', '(', '[', '{']) {
            break;
        }
    }
    let first = start + source[start..at].len() - source[start..at].trim_start().len();
    (first, None, above)
}

/// What can be written at the byte `at`. Unless it was `asked` for, only
/// what is likely meant: something typed, or a place that takes a name.
pub fn complete(source: &str, at: usize, world: &World<'_>, asked: bool) -> Option<Offers> {
    let (start, reads, above) = row(source, at, world.registry);
    let text = &source[start..at];
    // The word being typed.
    let head = text.trim_end_matches(is_word_char);
    let mut from = head.len();
    if text[from..].starts_with(|c: char| c.is_ascii_digit()) {
        return None;
    }
    let cut = cut(text, from);
    if cut.comment {
        return None;
    }
    let mut c = Collect {
        world,
        items: Vec::new(),
        hands_over: hands_over(text),
    };
    // A place that takes one of a few names offers them before a letter,
    // though the line may be whole without one.
    let mut eager = false;
    let mut whole = false;
    let after = source[at..].chars().next();
    let of_clock = clock::block(&above);
    let inside = |word: &str| above.iter().any(|l| first_word(l) == word);
    let python = world.registry.is_python()
        || reads == Some(Reads::Python)
        || above
            .iter()
            .any(|l| matches!(first_word(l), "init" | "python") && l.contains("python"));

    if let Some((quote, open)) = cut.quote {
        let said = &text[open..];
        let last = |c: char, end: char| {
            let at = said.rfind(c)?;
            let free = !said[at..].contains(end) && !said[..at].ends_with(c);
            free.then_some(open + at + c.len_utf8())
        };
        let close = String::from(quote);
        if let Some(field) = last('[', ']')
            .filter(|_| !world.registry.is_python())
            .or_else(|| last('{', '}').filter(|_| cut.formatted))
        {
            let end = if cut.formatted { '}' } else { ']' };
            let word = &text[field..];
            if word.contains(|c| !is_word_char(c) && c != '.') {
                return None;
            }
            eager = true;
            if let Some((chain, _)) = word.rsplit_once('.') {
                c.inside(chain);
            } else {
                from = field;
                for (name, owner) in own(source, at, world.registry) {
                    c.put(&name, name.clone(), Offered::Local, &owner, 0);
                }
                c.imported(1);
                c.given(&[Gives::Variable, Gives::Constant, Gives::Character], 1);
            }
            for item in &mut c.items {
                if item.back == 0 {
                    item.insert.push(end);
                }
            }
        } else if let Some(tag) = last('{', '}').filter(|_| !world.registry.is_python()) {
            from = tag;
            let word = text[tag..].trim_start_matches('/');
            if word.contains(|c| !is_word_char(c)) {
                return None;
            }
            let closes = text[tag..].starts_with('/');
            from += usize::from(closes);
            eager = true;
            for entry in entries().iter().filter(|e| e.kind == Kind::Tag) {
                for name in &entry.names {
                    let usage = entry.usage.iter().any(|u| u.contains(&format!("{{{name}=")));
                    let paired = entry.usage.iter().any(|u| u.contains(&format!("{{/{name}}}")));
                    if closes && !paired {
                        continue;
                    }
                    let insert = if usage && !closes {
                        format!("{name}=")
                    } else {
                        format!("{name}}}")
                    };
                    c.put(name, insert, Offered::Word(Some(entry), None), "", 0);
                }
            }
        } else {
            // A name in quotes: all of what is in them is its start.
            from = open;
            eager = true;
            let entry = above.first().filter(|_| inside("actor"));
            match cut.frames.last() {
                Some(frame) => c.argument(frame, &close),
                None if above.iter().any(|l| is_movement(l)) => c.picture_files(&close),
                None if cut.words.is_empty() && pick::is_item(&above) => c.pick_names(Some(&close)),
                None if of_clock.is_some() => {
                    c.clock_names(of_clock.unwrap_or_default(), &cut.words, Some(&close));
                }
                None if entry.is_some() => match cut.words.first() {
                    Some(&"card") => c.quoted(&world.project.cards, Offered::Card, Some(&close)),
                    Some(&"pose") => c.quoted(&world.project.poses, Offered::Pose, Some(&close)),
                    _ => {}
                },
                None => {
                    let before = cut.words.last().copied().unwrap_or_default();
                    let first = cut.words.first().copied().unwrap_or_default();
                    if first == "image" && cut.equals {
                        c.picture_files(&close);
                    } else if first == "define" && cut.equals && text.contains(" audio.") {
                        c.sound_files(&close);
                    } else if before == "style" || before.ends_with("_style") {
                        c.given(&[Gives::Style], 0);
                        for item in &mut c.items {
                            item.insert += &close;
                        }
                    } else if let Some(Reads::Story(count)) = reads {
                        let statement = cut.words[..count.min(cut.words.len())].join(" ");
                        in_quotes(
                            &mut c,
                            &statement,
                            &cut.words[count.min(cut.words.len())..],
                            Some(&close),
                        );
                    }
                }
            }
        }
        return offers(c.items, start + from, &source[start + from..at], after, eager, asked);
    }

    // `renpy.not` and the like. A label's own begins with its dot.
    let word = |c: char| is_word_char(c) || c == '.';
    let chain = head.strip_suffix('.').map(|h| &h[h.trim_end_matches(word).len()..]);
    let moves = above.iter().any(|l| is_movement(l));
    let first = cut.words.first().copied().unwrap_or_default();
    let target = matches!(first, "jump" | "call") && cut.words.len() <= 2 && cut.frames.is_empty();
    if let Some(chain) = chain.filter(|_| !target) {
        if !chain.is_empty() {
            c.inside(chain);
        }
        return offers(c.items, start + from, &text[from..], after, true, asked);
    }

    let brackets = cut.frames.iter().any(|f| !f.callee.is_empty());
    if (python || text.starts_with('$')) && !brackets && c.import(&cut.words, text) {
        return offers(c.items, start + from, &text[from..], after, true, asked);
    }

    if let Some(frame) = cut.frames.last() {
        c.parameters(frame);
        c.code(source, at, false);
        return offers(c.items, start + from, &text[from..], after, false, asked);
    }
    let begun = cut.words.is_empty() && cut.sign.is_none();
    let raw = |l: &&str| world.registry.own_at(l).is_some_and(crate::OwnStatement::raw);
    if begun && !asked && above.iter().any(raw) {
        // The project's code says what goes there.
        return None;
    }
    if python {
        // A name being made is nobody's yet.
        let makes = ["def", "class", "import", "for", "as"];
        if !cut.words.last().is_some_and(|w| makes.contains(w)) {
            c.code(source, at, false);
        }
    } else if inside("screen") {
        screen(&mut c, source, at, &cut, &above, begun, &mut eager);
    } else if begun && inside("actor") && above.first().is_some_and(|l| first_word(l) == "actor") {
        c.parts(find(Kind::Statement, "actor"), &[]);
    } else if moves && !cut.equals {
        eager = c.movement(&cut, &text[from..]);
    } else if pick::is_item(&above) {
        eager = c.pick_item(source, at, &cut.words);
    } else if let Some(statement) = of_clock {
        eager = c.clock_line(source, at, statement, &cut.words);
    } else if begun {
        c.given(&[Gives::Character], 0);
        begin(&mut c, "");
    } else if first.is_empty() || cut.equals {
        c.code(source, at, false);
    } else {
        let count = match reads {
            Some(Reads::Story(count)) => count.min(cut.words.len()),
            _ => 0,
        };
        let typed = cut.words.join(" ");
        begin(&mut c, &typed);
        let statement = cut.words[..count].join(" ");
        if count == 0 && !c.items.is_empty() {
            // `timeline` alone is no statement yet.
            eager = true;
        } else if first == "scene" {
            // A scene's name has spaces: all after `scene` is its start.
            let name = text.find("scene").map_or(0, |n| n + 5);
            let name = name + text[name..].len() - text[name..].trim_start().len();
            if cut.words[1..].iter().any(|w| CLAUSES.contains(w)) {
                eager = clause(&mut c, source, at, &statement, &cut.words[1..], &text[from..]);
            } else {
                let mut offered = Collect {
                    world,
                    items: Vec::new(),
                    hands_over: false,
                };
                for scene in &world.project.scenes {
                    offered.put(scene, scene.clone(), Offered::Scene, "", 0);
                }
                offered.given(&[Gives::Image], 1);
                offered.quoted(&world.project.images, Offered::Picture, Some(""));
                let found = offers(
                    offered.items,
                    start + name,
                    source[start + name..at].trim_end(),
                    after,
                    true,
                    asked,
                );
                if found.is_some() {
                    return found;
                }
                c.parts(find(Kind::Statement, "scene"), &[]);
            }
        } else {
            eager = clause(&mut c, source, at, &statement, &cut.words[count..], &text[from..]);
            eager |= count > 0 && !typed.is_empty() && statement == typed;
        }
        whole = eager && statement_is_whole(&statement, &cut.words[count..], world);
        // `$ jump` is code, where a statement's words mean nothing.
        if matches!(statement.as_str(), "$") {
            c.items
                .retain(|i| !matches!(i.offered, Offered::Word(Some(e), _) if e.kind == Kind::Statement));
        }
    }
    let mut found = offers(c.items, start + from, &text[from..], after, eager, asked);
    if let Some(found) = &mut found {
        found.needed &= !whole;
    }
    found
}

/// Whether the lines under this one move a picture.
pub(crate) fn is_movement(line: &str) -> bool {
    let whole = line.trim_end().ends_with(':');
    match first_word(line) {
        "transform" => true,
        "image" | "show" | "scene" | "camera" => whole && !line.trim_start().starts_with("show screen"),
        _ => false,
    }
}

/// Whether a statement can end after these words.
fn statement_is_whole(statement: &str, words: &[&str], world: &World<'_>) -> bool {
    let before = words.last().copied().unwrap_or_default();
    if matches!(
        before,
        "with" | "at" | "behind" | "as" | "to" | "expression" | "group" | "move" | "is"
    ) {
        return false;
    }
    if world.registry.own_named(statement).is_some() {
        return true;
    }
    if matches!(statement, "place" | "hud button")
        && matches!(
            before,
            "map" | "zoom" | "icon" | "locked" | "refuse" | "hidden" | "jump" | "call" | "key" | "if"
        )
    {
        return false;
    }
    let least = match statement {
        // Someone who speaks may have an expression.
        "" if words.first().is_some_and(|w| world.names.tag_of(w).is_some()) => 1,
        "" => usize::MAX,
        "stop music" | "stop sound" | "timeline wait" | "timeline stop" | "clock advance" | "clock next day"
        | "init" | "python" => 0,
        "play" | "queue" | "pose" | "animate" | "door" | "prop" | "light" => 2,
        "clothes" | "face" | "look" => 3,
        _ => 1,
    };
    words.len() >= least
}

/// The statements, or the next words of those that begin with `typed`.
fn begin(c: &mut Collect<'_>, typed: &str) {
    let lead = if typed.is_empty() {
        String::new()
    } else {
        format!("{typed} ")
    };
    for name in c.world.registry.names() {
        let Some(rest) = name.strip_prefix(&lead).filter(|r| !r.is_empty()) else {
            continue;
        };
        if let Some(own) = c.world.registry.own_named(&name) {
            let given = c.world.given.iter();
            let mut at = given
                .enumerate()
                .filter(|(_, g)| g.gives == Gives::Statement && g.name == name);
            let offered = at
                .next_back()
                .map_or(Offered::Word(None, None), |(i, _)| Offered::Given(i));
            // What comes after it is known only where that is written.
            let alone = |u: &String| u.strip_prefix(name.as_str()).unwrap_or_default().to_owned();
            let more = match own.usage.iter().map(alone).next() {
                Some(rest) if rest.starts_with(':') => ":",
                Some(rest) if rest.is_empty() => "",
                None if !own.functions.iter().any(|f| f.0 == "parse") => "",
                _ => " ",
            };
            c.put(rest, format!("{rest}{more}"), offered, "", 1);
            continue;
        }
        let Some(entry) = find(Kind::Statement, &name) else {
            continue;
        };
        // A space after it, when something has to come.
        let usage = entry.usage.iter().find_map(|u| u.strip_prefix(name.as_str()));
        let more = match usage {
            Some(u) if u.starts_with(':') => ":",
            Some(u) if u.starts_with(' ') && !u.starts_with(" [") => " ",
            // Explained with another one that takes the same.
            None if !entry.parts.is_empty() => " ",
            _ => "",
        };
        let order = if COMMON.contains(&name.as_str()) { 1 } else { 2 };
        c.put(
            rest,
            format!("{rest}{more}"),
            Offered::Word(Some(entry), None),
            "",
            order,
        );
    }
    if typed.is_empty() {
        for name in ["elif", "else"] {
            let more = if name == "elif" { " " } else { ":" };
            let entry = find(Kind::Statement, name);
            c.put(name, format!("{name}{more}"), Offered::Word(entry, None), "", 2);
        }
    }
}

/// What a statement takes in quotes, with `words` written after its name.
fn in_quotes(c: &mut Collect<'_>, statement: &str, words: &[&str], open: Option<&str>) {
    let project = c.world.project;
    let none = BTreeSet::new();
    let before = words.last().copied().unwrap_or_default();
    match (statement, words.len()) {
        ("play music" | "play sound" | "queue music" | "queue sound" | "voice", 0) | ("play" | "queue", 1) => {
            c.quoted(project.sounds.as_ref().unwrap_or(&none), Offered::Sound, open);
        }
        ("animate", 1) => c.quoted(&project.animations, Offered::Animation, open),
        ("pose", 1) => c.quoted(&project.poses, Offered::Pose, open),
        ("shot", 0) => c.quoted(&project.cameras, Offered::Camera, open),
        ("light", 0) => c.quoted(&project.lights, Offered::Light, open),
        ("light", 1) if before == "group" => c.quoted(&project.light_groups, Offered::Light, open),
        ("daytime", 0) => c.daytimes(open),
        ("weather", 0) => c.quoted(&project.weathers, Offered::Time, open),
        ("event", 0) => c.quoted(&project.events, Offered::Time, open),
        ("door", 0) => c.quoted(&project.doors, Offered::Door, open),
        ("prop", 0) => c.quoted(&project.props, Offered::Prop, open),
        ("timeline play" | "timeline loop" | "timeline seek" | "timeline wait", 0) => {
            c.quoted(&project.markers, Offered::Marker, open);
        }
        ("timeline play", _) if before == "to" => c.quoted(&project.markers, Offered::Marker, open),
        ("clock set", _) => c.clock_names(statement, words, open),
        ("place here", 0) => c.quoted(&project.places, Offered::Place, open),
        ("map open", 0) => c.quoted(&project.maps, Offered::Map, open),
        ("map", 1) => c.quoted(project.pictures.as_ref().unwrap_or(&none), Offered::Picture, open),
        ("place" | "hud button", _) => c.place_names(before, open),
        _ => {}
    }
}

/// What comes after `words` in a statement. Returns whether it is one of a
/// few names.
fn clause(c: &mut Collect<'_>, source: &str, at: usize, statement: &str, words: &[&str], typed: &str) -> bool {
    let entry = find(Kind::Statement, statement);
    let before = words.last().copied().unwrap_or_default();
    let count = words.len();
    match (statement, before) {
        (_, "with") if statement != "$" => {
            c.transitions();
            return true;
        }
        ("look", "at") => {
            c.tags(false);
            c.words(&["camera"], entry);
            return true;
        }
        ("scene" | "show" | "show layer" | "camera", "at") | ("prop", "move") => {
            c.places();
            return true;
        }
        ("show", "behind") => {
            c.tags(true);
            return true;
        }
        ("style", "is") => {
            c.given(&[Gives::Style], 0);
            return true;
        }
        (_, "expression") | ("$" | "if" | "elif" | "while" | "return", _) => {
            c.code(source, at, false);
            return false;
        }
        ("with", "") => {
            c.transitions();
            return true;
        }
        ("shot", "move") => return false,
        // Their second word is still to come.
        ("play" | "queue" | "stop", "") => {
            let entry = find(Kind::Statement, "play sound");
            for name in CHANNELS {
                c.put(name, format!("{name} "), Offered::Word(entry, None), "", 3);
            }
            return true;
        }
        ("timeline play", "to") => {
            in_quotes(c, statement, words, None);
            return true;
        }
        // Someone speaks.
        ("", _) => {
            if words[1..].iter().any(|w| w.starts_with(['"', '\'', '`'])) {
                c.words(&["with"], find(Kind::Statement, "with"));
            } else if let Some(tag) = c.world.names.tag_of(words[0]) {
                let tag = tag.to_owned();
                c.attributes(&tag, words);
                return true;
            }
            return false;
        }
        (_, clause) if count > 0 && NUMBERS.contains(&clause) => return false,
        _ => {}
    }
    match statement {
        "jump" | "call" if count == 0 => {
            // The label the line is in.
            let lines = source[..at].rsplit('\n');
            let mut labels = lines.filter_map(|l| l.trim_start().strip_prefix("label "));
            let own = labels.find(|l| !l.starts_with('.')).unwrap_or_default();
            let own = &own[..own.find(|c| !is_word_char(c)).unwrap_or(own.len())];
            c.labels(own);
            if source[..at - typed.len()].ends_with('.') {
                // Its dot is written already.
                c.items.retain_mut(|i| {
                    let rest = i.name.strip_prefix('.').map(str::to_owned);
                    i.insert = rest.clone().unwrap_or_default();
                    i.name = rest.clone().unwrap_or_default();
                    rest.is_some()
                });
                return true;
            }
        }
        "show" | "hide" if count == 0 => c.tags(true),
        "show" | "hide" => {
            c.attributes(words[0], words);
            // So that a space after a name does not always open the list.
            let some = !c.items.is_empty();
            c.parts(entry, words);
            return some;
        }
        "call screen" | "show screen" | "hide screen" if count == 0 => c.given(&[Gives::Screen], 0),
        "look" | "clothes" | "pose" | "animate" | "face" if count == 0 => c.tags(false),
        "clothes" => match count {
            1 => c.words(SLOTS, entry),
            2 => c.words(&["on", "half", "off"], entry),
            _ => {}
        },
        "door" if count == 1 => c.words(&["open", "close"], entry),
        "prop" if count == 1 => c.words(&["show", "hide", "move"], entry),
        s if s.starts_with("clock ") => return c.clock_clause(s, words),
        "daytime" if count == 0 => {
            c.daytimes(None);
            c.words(&["off"], entry);
        }
        "weather" | "event" if count == 0 => {
            let project = c.world.project;
            let names = if statement == "weather" {
                &project.weathers
            } else {
                &project.events
            };
            c.quoted(names, Offered::Time, None);
            c.words(&["off"], entry);
        }
        "daytime" | "weather" | "event" => c.words(&["over"], entry),
        "map" => in_quotes(c, statement, words, None),
        "map open" if count == 1 => c.words(&["noclose"], entry),
        "place" | "hud button" => return c.place_clause(source, at, statement, words),
        "map time" if count == 0 => c.words(&["day", "evening", "night"], entry),
        "style" | "init" | "python" | "stop music" | "stop sound" | "stop" => c.parts(entry, words),
        // What the game's settings are called; other names are new.
        "define" | "default" if count == 0 => {
            let chain = source[..at - typed.len()].strip_suffix('.').unwrap_or_default();
            let start = chain.rfind(|c: char| !is_word_char(c) && c != '.').map_or(0, |i| i + 1);
            if !chain[start..].is_empty() {
                c.inside(&chain[start..]);
            }
        }
        "label" | "define" | "default" | "screen" | "transform" | "image" | "actor" | "menu" | "pick" => {}
        // A number is what each of these takes.
        "face" if count.is_multiple_of(2) => return false,
        _ => {
            in_quotes(c, statement, words, None);
            let some = !c.items.is_empty();
            c.parts(entry, words);
            return some;
        }
    }
    !c.items.is_empty()
}

/// What a line of a screen takes.
fn screen(c: &mut Collect<'_>, source: &str, at: usize, cut: &Cut<'_>, above: &[&str], begun: bool, eager: &mut bool) {
    let first = cut.words.first().copied().unwrap_or_default();
    let before = cut.words.last().copied().unwrap_or_default();
    let holder = |word: &str| find(Kind::Screen, word).or_else(|| find(Kind::Statement, word));
    let property = |word: &str| crate::reference::property(word).is_some();
    if begun {
        for entry in entries().iter().filter(|e| e.kind == Kind::Screen) {
            for name in &entry.names {
                let usage = entry.usage.iter().find_map(|u| u.strip_prefix(name));
                let more = match usage {
                    Some(u) if u.starts_with(':') => ":",
                    Some(u) if u.starts_with(' ') => " ",
                    _ => "",
                };
                c.put(name, format!("{name}{more}"), Offered::Word(Some(entry), None), "", 0);
            }
        }
        for name in ["if", "elif", "else", "for"] {
            let entry = find(Kind::Statement, name).or_else(|| find(Kind::Word, name));
            c.put(name, format!("{name} "), Offered::Word(entry, None), "", 2);
        }
        properties(c, above.first().and_then(|l| holder(first_word(l))), &[]);
        return;
    }
    if before == "use" && cut.words.len() == 1 {
        c.given(&[Gives::Screen], 0);
        *eager = true;
        return;
    }
    let code = matches!(first, "if" | "elif" | "for" | "while" | "showif" | "$" | "python") || cut.sign == Some('$');
    let element = cut.words.len() == 1 && crate::names::TAKES.contains(&before);
    // Right after a property is its value.
    let value =
        !element && cut.sign.is_none() && (property(before) || matches!(before, "action" | "hovered" | "unhovered"));
    if code || value || element || cut.equals || cut.sign.is_some_and(|s| !matches!(s, '"' | '\'' | ')' | ']')) {
        if first != "default" || cut.equals {
            c.code(source, at, matches!(before, "action" | "hovered" | "unhovered"));
        }
        return;
    }
    properties(c, holder(first), &cut.words);
}

/// The properties of what a screen shows.
fn properties(c: &mut Collect<'_>, holder: Option<&'static Entry>, written: &[&str]) {
    let mut seen = BTreeSet::new();
    if let Some(entry) = holder {
        for (part, _) in &entry.parts {
            if !PLACEHOLDERS.contains(part) && !written.contains(part) && seen.insert(*part) {
                c.put(part, format!("{part} "), Offered::Word(Some(entry), Some(part)), "", 1);
            }
        }
    }
    for entry in entries().iter().filter(|e| e.kind == Kind::Property) {
        for name in &entry.names {
            if !written.contains(name) && !MOVING.contains(name) && seen.insert(*name) {
                c.put(name, format!("{name} "), Offered::Word(Some(entry), None), "", 3);
            }
        }
    }
}

/// Those that fit what was typed, the best first.
fn offers(items: Vec<Item>, from: usize, typed: &str, after: Option<char>, eager: bool, asked: bool) -> Option<Offers> {
    if !asked && (typed.is_empty() && !eager || after.is_some_and(is_word_char)) {
        return None;
    }
    // The word is there already.
    if !asked && items.iter().any(|i| i.name == typed) {
        return None;
    }
    let mut seen = BTreeSet::new();
    let mut fitting: Vec<(u32, Item)> = Vec::new();
    for mut item in items {
        let Some((score, lit)) = fits(&item.name, typed) else {
            continue;
        };
        if !seen.insert(item.name.clone()) {
            continue;
        }
        item.lit = lit;
        // What is there after the cursor is not written twice.
        let ends = item.insert.chars().last().filter(|c| !is_word_char(*c));
        if item.back == 0 && ends.is_some() && ends == after {
            item.over = 1;
        }
        if after == Some('(') && item.insert.ends_with("()") {
            item.insert.truncate(item.insert.len() - 2);
            item.back = 0;
        }
        fitting.push((score, item));
    }
    fitting.sort_by(|(a, x), (b, y)| {
        let low = |i: &Item| i.name.to_lowercase();
        (a, x.order).cmp(&(b, y.order)).then_with(|| low(x).cmp(&low(y)))
    });
    let items: Vec<Item> = fitting.into_iter().map(|f| f.1).take(200).collect();
    (!items.is_empty()).then_some(Offers {
        from,
        items,
        needed: eager,
    })
}

/// What a place in a script is part of.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Inside {
    Code,
    Comment,
    /// A text between these quotes.
    Quotes(char),
}

/// What the byte `at` is part of, by what is before it.
pub fn inside(source: &str, at: usize, registry: &Registry) -> Inside {
    let (start, _, _) = row(source, at, registry);
    let text = &source[start..at];
    let cut = cut(text, text.len());
    match (cut.comment, cut.quote) {
        (true, _) => Inside::Comment,
        (_, Some((quote, _))) => Inside::Quotes(quote),
        _ => Inside::Code,
    }
}

/// How a function is written, and what it does.
fn usage(callee: &str, world: &World<'_>) -> Option<(String, String)> {
    if let Some(given) = called(callee, world) {
        let code = &given.code[given.code.find(&given.name)?..];
        let line = code.lines().next()?.trim_end().trim_end_matches(':');
        return Some((line.to_owned(), given.about.clone()));
    }
    let entry = in_code(callee)?;
    let own = entry.usage.iter().find(|u| u.starts_with(callee));
    // Several that are written alike are explained by the first.
    let first = entry.usage.first()?;
    let alike = || first.find('(').map(|n| format!("{callee}{}", &first[n..]));
    let code = own.map(|u| (*u).to_owned()).or_else(alike)?;
    Some((code, entry.about.to_owned()))
}

/// The call whose brackets `at` is in, if it is known.
pub fn signature(source: &str, at: usize, world: &World<'_>) -> Option<Signature> {
    let (start, _, _) = row(source, at, world.registry);
    let text = &source[start..at];
    let cut = cut(text, text.len());
    if cut.comment {
        return None;
    }
    // The nearest that is known: `f([1, |` and `f(g(|` are still in `f`.
    let mut calls = cut.frames.iter().rev().filter(|f| !f.callee.is_empty());
    let (frame, code, about) = calls.find_map(|f| usage(f.callee, world).map(|(code, about)| (f, code, about)))?;
    // Not where it is made.
    let line = text[..frame.at].rsplit('\n').next().unwrap_or_default().trim();
    if matches!(line, "def" | "class" | "label" | "screen" | "transform") {
        return None;
    }
    let all = arguments(&code);
    let named = all.iter().find(|a| plain(&code[(*a).clone()]) == frame.parameter);
    let lit = if frame.parameter.is_empty() {
        all.get(frame.commas)
            .or_else(|| all.last().filter(|a| code[(*a).clone()].starts_with('*')))
    } else {
        named
    };
    let lit = lit.cloned().unwrap_or(0..0);
    let name = if frame.parameter.is_empty() {
        plain(&code[lit.clone()])
    } else {
        frame.parameter
    };
    let part = takes(frame.callee, world)
        .into_iter()
        .find(|t| t.0 == name && !t.1.is_empty());
    let about = part.map_or(about, |(name, about)| format!("{name}: {about}"));
    (!all.is_empty()).then(|| Signature {
        at: start + frame.open,
        code,
        lit,
        about,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::index::index;

    const STORY: &str = r##"define r = Character("Rin", image="rin")
define m = Character("Mia")
default points = 0
default persistent.seen = False
actor rin:
    card "Characters/Rin.png"
    expression happy = face(eyes=3)
    expression sad = face(eyes=4)
    pose wave = "Wave"
image flower red = "flower.png"
init python:
    def praise(name, times=2):
        """Says it."""
        return name * times
screen shop(money):
    default late = 1
    text "Shop"
style big_text is default
transform left_side:
    xalign 0.0
label start:
    pass
label .inside:
    pass
label gate(open=True):
    pass
"##;

    fn set(names: &[&str]) -> BTreeSet<String> {
        names.iter().map(|n| (*n).to_owned()).collect()
    }

    fn project() -> ProjectNames {
        ProjectNames {
            scenes: set(&["classroom", "school yard", "school gate"]),
            cameras: set(&["Close", "Wide"]),
            doors: set(&["Front door"]),
            markers: set(&["Kiss"]),
            poses: set(&["Wave", "Sit"]),
            animations: set(&["Walk cycle"]),
            sounds: Some(set(&["Sounds/bell.wav", "Sounds/rain.ogg"])),
            pictures: Some(set(&["images/bg street.webp", "images/moon.png"])),
            spots: set(&["Door", "Desk"]),
            cards: set(&["Characters/Rin.png"]),
            times: set(&["Noon", "Night"]),
            daytimes: set(&["night", "Storm"]),
            weathers: set(&["Rain", "Snow"]),
            events: set(&["Blackout"]),
            days: set(&["Monday", "Sunday"]),
            places: set(&["Lake", "School"]),
            maps: set(&["town", "world"]),
            ..ProjectNames::default()
        }
    }

    #[test]
    fn a_map_and_its_places_have_their_words() {
        let own = |line: &str| format!("    {line}");
        check(&own("place |"), "here", "place here |");
        check(&own("place here |"), "Lake, School", "place here \"Lake\"|");
        check(&own("map |"), "open, time", "map open |");
        check(&own("map open \"w|"), "world", "map open \"world\"|");
        check(&own("map open \"town\" |"), "noclose", "map open \"town\" noclose|");
        check(
            &own("map \"town\" \"moo|"),
            "images/moon.png",
            "map \"town\" \"images/moon.png\"|",
        );
        let button = |line: &str| own(&format!("hud button \"Bag\" {line}"));
        check(&own("hud |"), "button, hide, show", "hud button |");
        check(&button("map \"t|"), "town", "hud button \"Bag\" map \"town\"|");
        check(&button("icon \"scho|"), "school", "hud button \"Bag\" icon \"school\"|");
        check(&button("call ga|"), "gate", "hud button \"Bag\" call gate|");
        check(&button("call gate k|"), "key", "hud button \"Bag\" call gate key|");
        check(&button("call gate j|"), "", "");
        let place = |line: &str| own(&format!("place \"Gate\" {line}"));
        check(&place("|"), "at, badge, color, hidden", "place \"Gate\" at|");
        check(&place("map |"), "town, world", "place \"Gate\" map \"town\"|");
        check(&place("map \"town\" m|"), "", "");
        check(&place("icon \"scho|"), "school", "place \"Gate\" icon \"school\"|");
        check(
            &place("icon \"moon|"),
            "images/moon.png",
            "place \"Gate\" icon \"images/moon.png\"|",
        );
        check(&place("jump ga|"), "gate", "place \"Gate\" jump gate|");
        check(&place("hidden |"), "if", "place \"Gate\" hidden if|");
        check(
            &place("jump gate if poi|"),
            "points",
            "place \"Gate\" jump gate if points|",
        );
        check(&place("refuse |"), "m, r", "place \"Gate\" refuse m|");
        check(
            &place("if points badge i|"),
            "icon, if, images/bg street.webp, images/moon.png",
            "place \"Gate\" if points badge icon|",
        );
        check(&place("at (1, |"), "", "");
        check(
            &own("$ renkatsu.map_open(\"t|"),
            "town",
            "$ renkatsu.map_open(\"town\"|",
        );
    }

    /// What is offered at `|` in lines after the story: the first few, and
    /// what the text is with the first one taken.
    fn offered(lines: &str, asked: bool) -> (String, String) {
        let registry = Registry::renkatsu();
        let names = Names::read([("a", STORY)], &registry);
        let given = index([("a", STORY)], &names, &registry);
        let project = project();
        let world = World {
            given: &given,
            names: &names,
            project: &project,
            registry: &registry,
            file: "a",
        };
        let text = format!("{STORY}{lines}");
        let at = text.rfind('|').unwrap();
        let text = format!("{}{}", &text[..at], &text[at + 1..]);
        let Some(o) = complete(&text, at, &world, asked) else {
            return (String::new(), String::new());
        };
        let names: Vec<&str> = o.items.iter().take(4).map(|i| i.name.as_str()).collect();
        let item = &o.items[0];
        let taken = format!("{}{}", &text[..o.from], item.insert);
        let cursor = taken
            .char_indices()
            .rev()
            .nth(item.back.wrapping_sub(1))
            .map_or(taken.len(), |c| c.0);
        let whole = format!("{}|{}{}", &taken[..cursor], &taken[cursor..], &text[at + item.over..]);
        let line = whole.lines().find(|l| l.contains('|')).unwrap_or_default();
        (names.join(", "), line.trim().to_owned())
    }

    #[track_caller]
    fn check(lines: &str, names: &str, taken: &str) {
        let expected = (names.to_owned(), taken.to_owned());
        assert_eq!(offered(lines, false), expected, "{lines}");
    }

    #[test]
    fn a_statement_takes_what_fits_it() {
        let own = |s: &str| format!("label end:\n    {s}");
        check(&own("jump |"), "gate, start, start.inside", "jump gate|");
        check(&own("jump st|"), "start, start.inside", "jump start|");
        check(&own("sh|"), "show, shot, show layer, show screen", "show |");
        check(&own("call scr|"), "screen", "call screen |");
        check(&own("call screen |"), "shop", "call screen shop|");
        check(&own("show |"), "flower, rin, layer, screen", "show flower|");
        check(&own("show rin |"), "happy, sad, wave, as", "show rin happy|");
        check(&own("show rin happy |"), "sad, wave, as, at", "show rin happy sad|");
        check(&own("show rin at D|"), "Desk, Door", "show rin at spot(\"Desk\")|");
        check(
            &own("show rin at spot(\"d|\")"),
            "Desk, Door",
            "show rin at spot(\"Desk\"|)",
        );
        check(
            &own("show rin with di|"),
            "dissolve, Dissolve, ImageDissolve",
            "show rin with dissolve|",
        );
        check(
            &own("scene |"),
            "classroom, school gate, school yard, flower red",
            "scene classroom|",
        );
        check(&own("scene school y|"), "school yard", "scene school yard|");
        check(&own("scene classroom w|"), "with", "scene classroom with|");
        check(&own("r |"), "happy, sad, wave", "r happy|");
        check(&own("r \"Hi.\" w|"), "with", "r \"Hi.\" with|");
        check(&own("play |"), "music, sound, audio", "play music |");
        check(
            &own("play music |"),
            "Sounds/bell.wav, Sounds/rain.ogg, fadein, fadeout",
            "play music \"Sounds/bell.wav\"|",
        );
        check(
            &own("play music \"ra|"),
            "Sounds/rain.ogg",
            "play music \"Sounds/rain.ogg\"|",
        );
        check(
            &own("play music \"Sounds/b|\""),
            "Sounds/bell.wav",
            "play music \"Sounds/bell.wav\"|",
        );
        check(&own("pose rin |"), "Sit, Wave, blend", "pose rin \"Sit\"|");
        check(
            &own("animate rin \"walk c|"),
            "Walk cycle",
            "animate rin \"Walk cycle\"|",
        );
        check(&own("look rin at |"), "camera, rin", "look rin at camera|");
        let item = |s: &str| own(&format!("pick:\n        {s}"));
        check(&item("ri|"), "rin", "rin|");
        check(&item("\"d|"), "Desk, Door", "\"Desk\"|");
        check(&item("rin |"), "area, caption, highlight, if", "rin area|");
        check(
            &item("rin highlight |"),
            "always, hover, never",
            "rin highlight always|",
        );
        check(
            &item("\"Desk\" caption \"Work\" m|"),
            "mark",
            "\"Desk\" caption \"Work\" mark|",
        );
        check(&item("rin mark |"), "exit, look, none, talk", "rin mark exit|");
        check(&item("rin if poi|"), "points", "rin if points|");
        assert_eq!(offered(&item("|"), true).0, "Desk, Door, flower, rin");
        check(&own("clothes rin to|"), "top", "clothes rin top|");
        check(&own("clothes rin top |"), "half, off, on", "clothes rin top half|");
        check(
            &own("face rin eyes 3 mo|"),
            "mouth, mouth_open",
            "face rin eyes 3 mouth|",
        );
        check(&own("shot \"c|"), "Close", "shot \"Close\"|");
        check(
            &own("door \"Front door\" |"),
            "close, open",
            "door \"Front door\" close|",
        );
        check(&own("clock n|"), "next day", "clock next day|");
        check(&own("daytime |"), "Night, Noon, off, Storm", "daytime \"Night\"|");
        check(&own("daytime \"st|"), "Storm", "daytime \"Storm\"|");
        check(&own("daytime \"Storm\" |"), "over", "daytime \"Storm\" over|");
        check(&own("daytime off |"), "over", "daytime off over|");
        check(&own("daytime off over |"), "", "");
        check(&own("weather |"), "off, Rain, Snow", "weather off|");
        check(&own("weather \"sn|"), "Snow", "weather \"Snow\"|");
        check(&own("event \"Blackout\" |"), "over", "event \"Blackout\" over|");
        check(
            &own("$ renkatsu.event(\"b|"),
            "Blackout",
            "$ renkatsu.event(\"Blackout\"|",
        );
        check(
            &own("$ renkatsu.daytime(\"st|"),
            "Storm",
            "$ renkatsu.daytime(\"Storm\"|",
        );
        check(&own("clock set |"), "Night, Noon, day", "clock set \"Night\"|");
        check(&own("clock set \"noo|"), "Noon", "clock set \"Noon\"|");
        check(&own("clock set \"Noon\" |"), "day", "clock set \"Noon\" day|");
        check(&own("clock schedule |"), "rin", "clock schedule rin|");
        check(
            &own("clock slots \"A\" |"),
            "day, evening, from, night",
            "clock slots \"A\" day|",
        );
        check(
            &own("clock slots \"A\" from 6:00 |"),
            "day, evening, night",
            "clock slots \"A\" from 6:00 day|",
        );
        check(&own("clock advance 2 |"), "hours, minutes", "clock advance 2 hours|");
        let row = |line: &str| own(&format!("clock schedule rin:\n        {line}"));
        check(&row("|"), "any, Night, Noon", "any|");
        check(&row("any \"cl|"), "classroom", "any \"classroom\"|");
        check(&row("8:00 t|"), "to", "8:00 to|");
        check(&row("8:00 to 9:30 \"cl|"), "classroom", "8:00 to 9:30 \"classroom\"|");
        check(&row("8:00 to 9:30 \"A\" o|"), "on", "8:00 to 9:30 \"A\" on|");
        check(&row("any \"A\" o|"), "on", "any \"A\" on|");
        check(&row("any \"A\" on \"s|"), "Sunday", "any \"A\" on \"Sunday\"|");
        check(&own("timeline |"), "loop, play, seek, stop", "timeline loop |");
        check(
            &own("timeline play \"Kiss\" to |"),
            "Kiss",
            "timeline play \"Kiss\" to \"Kiss\"|",
        );
        check(&own("map time n|"), "night", "map time night|");
        // A place for a new name, a number or words offers nothing.
        for quiet in [
            "label n|",
            "default sco|",
            "\"Hello wor|",
            "r \"po|",
            "pause 1|",
            "# jum|",
            "play music \"x\" fadein |",
            "|",
            "r \"Hi.\" |",
        ] {
            check(&own(quiet), "", "");
        }
        check("label start:\n    jump .|", "inside", "jump .inside|");
    }

    #[test]
    fn pictures_and_movement_are_offered() {
        let own = |s: &str| format!("label end:\n    {s}");
        check(
            &own("show flower at |"),
            "left_side, spot, Desk, Door",
            "show flower at left_side|",
        );
        check(
            &own("show flower at rig|"),
            "right, topright, offscreenright",
            "show flower at right|",
        );
        check(&own("play au|"), "audio", "play audio |");
        check(&own("stop a|"), "audio", "stop audio |");
        check("image i = \"m|", "images/moon.png", "image i = \"images/moon.png\"|");
        check(
            "image i = Transform(\"moon|\")",
            "images/moon.png",
            "image i = Transform(\"images/moon.png\"|)",
        );
        check("image i:\n    \"moon|", "images/moon.png", "\"images/moon.png\"|");
        check(
            "image i:\n    \"images/moon.png\" w|",
            "with",
            "\"images/moon.png\" with|",
        );
        check(
            "define audio.x = \"be|",
            "Sounds/bell.wav",
            "define audio.x = \"Sounds/bell.wav\"|",
        );
        for block in [
            "transform t:\n    ",
            "label end:\n    show flower at t:\n        ",
            "label end:\n    camera:\n        ",
        ] {
            let in_it = |s: &str| format!("{block}{s}");
            check(&in_it("li|"), "linear", "linear |");
            check(
                &in_it("ease_b|"),
                "ease_back, ease_bounce, easein_back, easein_bounce",
                "ease_back |",
            );
            check(&in_it("rep|"), "repeat", "repeat|");
            check(&in_it("par|"), "parallel", "parallel:|");
            check(&in_it("ease 1.0 al|"), "align, alpha", "ease 1.0 align |");
            check(
                &in_it("linear 1.0 xalign 0.5 zo|"),
                "zoom",
                "linear 1.0 xalign 0.5 zoom |",
            );
            check(&in_it("align (0.5, 0.5) bl|"), "blur", "align (0.5, 0.5) blur |");
            check(&in_it("on |"), "hide, replace, replaced, show", "on hide:|");
            // Numbers.
            for quiet in ["linear |", "linear 1.0 alpha |", "repeat |", "|"] {
                check(&in_it(quiet), "", "");
            }
        }
        // A screen has no movement, and does not offer it.
        check("screen s():\n    text \"a\" blu|", "", "");
        check(
            "screen s():\n    text \"a\" zo|",
            "zoom, zorder, hover_zoom",
            "text \"a\" zoom |",
        );
    }

    #[test]
    fn a_whole_line_needs_nothing_more() {
        let registry = Registry::renkatsu();
        let names = Names::read([("a", STORY)], &registry);
        let given = index([("a", STORY)], &names, &registry);
        let project = project();
        let world = World {
            given: &given,
            names: &names,
            project: &project,
            registry: &registry,
            file: "a",
        };
        for (line, needed) in [
            ("jump ", true),
            ("show ", true),
            ("show rin ", false),
            ("show rin at ", true),
            ("r ", false),
            ("timeline ", true),
            ("play music ", true),
            ("play music \"", true),
            ("pose rin ", true),
            ("clothes rin top ", true),
        ] {
            let text = format!("label end:\n    {line}");
            let offers = complete(&text, text.len(), &world, false).map(|o| o.needed);
            assert_eq!(offers, Some(needed), "{line}");
        }
    }

    #[test]
    fn a_place_is_in_code_a_comment_or_quotes() {
        let registry = Registry::renkatsu();
        for (text, is) in [
            ("", Inside::Code),
            ("label a:\n    r ", Inside::Code),
            ("label a:\n    r \"It's", Inside::Quotes('"')),
            ("label a:\n    r \"It's\"", Inside::Code),
            ("label a:\n    r \"\"", Inside::Code),
            ("label a:\n    r \"\"\"", Inside::Quotes('"')),
            ("label a:\n    # it's", Inside::Comment),
            ("label a:\n    $ x = f('a', \"#", Inside::Quotes('"')),
        ] {
            assert_eq!(inside(text, text.len(), &registry), is, "{text}");
        }
    }

    #[test]
    fn a_line_begins_with_a_statement_or_who_speaks() {
        check("label end:\n    ju|", "jump", "jump |");
        check("label end:\n    r|", "", "");
        check("label end:\n    me|", "menu", "menu|");
        assert_eq!(offered("label end:\n    |", true).0, "m, r, call, hide");
        assert_eq!(offered("actor mia:\n    |", true).0, "card, expression, outfit, pose");
        check(
            "actor mia:\n    card \"|\"",
            "Characters/Rin.png",
            "card \"Characters/Rin.png\"|",
        );
        check("actor mia:\n    pose sit = \"s|", "Sit", "pose sit = \"Sit\"|");
    }

    #[test]
    fn code_has_the_names_of_the_story_and_of_python() {
        let own = |s: &str| format!("label end:\n    {s}");
        check(&own("$ po|"), "points, AudioPositionValue", "$ points|");
        check(&own("if poi|:"), "points", "if points|:");
        check(&own("$ prai|"), "praise", "$ praise(|)");
        check(&own("$ prai|(1)"), "praise", "$ praise|(1)");
        check(&own("$ praise(t|"), "times, top, topleft, topright", "$ praise(times=|");
        assert_eq!(
            offered(&own("$ praise(1, |"), true).0,
            "times, left_side, m, persistent.seen"
        );
        check(&own("$ renpy.no|"), "notify, display_notify", "$ renpy.notify(|)");
        check(&own("$ persistent.|"), "seen", "$ persistent.seen|");
        check(
            &own("$ x = renkatsu.door(\"|\")"),
            "Front door",
            "$ x = renkatsu.door(\"Front door\"|)",
        );
        check(&own("r \"It is [po|"), "points", "r \"It is [points]|");
        check(
            &own("r \"It is [|].\""),
            "m, persistent.seen, points, r",
            "r \"It is [m]|.\"",
        );
        check(&own("r \"It is {co|"), "color", "r \"It is {color=|");
        check(&own("r \"It is {b}so{/|"), "a, alpha, alt, b", "r \"It is {b}so{/a}|");
        check(
            "define config.label_c|",
            "label_callback, label_callbacks",
            "define config.label_callback|",
        );
        check(
            "define config.start_callbacks += [prai|]",
            "praise",
            "define config.start_callbacks += [praise|]",
        );
        check(
            &own("$ config.label_callbacks.append(prai|)"),
            "praise",
            "$ config.label_callbacks.append(praise|)",
        );
        check(
            "define r = Character(callback=prai|)",
            "praise",
            "define r = Character(callback=praise|)",
        );
        check("define con|", "", "");
        check(
            "define x = Cha|",
            "Character, GetCharacterVolume, PlayCharacterVoice, SetCharacterVolume",
            "define x = Character(|)",
        );
        check(
            "define x = Character(\"A\", co|",
            "color, config, Color, ComposeTransition",
            "define x = Character(\"A\", color=|",
        );
        check(
            "define x = Character(\"A\", image=\"|",
            "flower, rin",
            "define x = Character(\"A\", image=\"flower\"|",
        );
        // Over lines, in brackets.
        check(
            "define x = Character(\n    \"A\",\n    im|",
            "image, import, Image, ImageDissolve",
            "image=|",
        );
        check(
            "init python:\n    def f(value):\n        late = 1\n        return va|",
            "value, VariableInputValue, VariableValue, AnimatedValue",
            "return value|",
        );
        // Outside the function its own names are gone.
        let (names, _) = offered("init python:\n    def f(value):\n        pass\n    x = va|", false);
        assert!(!names.split(", ").any(|n| n == "value"), "{names}");
    }

    #[test]
    fn a_screen_takes_its_elements_and_properties() {
        let own = |s: &str| format!("screen a(money):\n    {s}");
        check(&own("textb|"), "textbutton", "textbutton |");
        check(
            &own("textbutton \"A\" ac|"),
            "action, activate_sound",
            "textbutton \"A\" action |",
        );
        check(
            &own("textbutton \"A\" action Ju|"),
            "Jump",
            "textbutton \"A\" action Jump(|)",
        );
        check(
            &own("textbutton \"A\" action Jump(\"ga|\")"),
            "gate",
            "textbutton \"A\" action Jump(\"gate\"|)",
        );
        check(
            &own("textbutton \"A\" action Show(\"|\")"),
            "shop",
            "textbutton \"A\" action Show(\"shop\"|)",
        );
        check(&own("use |"), "shop", "use shop|");
        check(&own("text mon|"), "money", "text money|");
        check(
            &own("text \"A\" style \"|"),
            "big_text",
            "text \"A\" style \"big_text\"|",
        );
        check(&own("vbox:\n        spac|"), "spacing", "spacing |");
    }

    #[test]
    fn a_call_tells_what_it_takes() {
        let registry = Registry::renkatsu();
        let names = Names::read([("a", STORY)], &registry);
        let given = index([("a", STORY)], &names, &registry);
        let project = project();
        let world = World {
            given: &given,
            names: &names,
            project: &project,
            registry: &registry,
            file: "a",
        };
        let told = |line: &str| {
            let s = signature(line, line.len(), &world)?;
            Some(format!("{} <{}> {}", s.code, &s.code[s.lit.clone()], s.about))
        };
        let own = |s: &str| Some(s.to_owned());
        assert_eq!(told("$ praise("), own("praise(name, times=2) <name> Says it."));
        assert_eq!(
            told("$ praise(\"a, b\", [1, "),
            own("praise(name, times=2) <times=2> Says it.")
        );
        assert_eq!(
            told("$ x = praise(times="),
            own("praise(name, times=2) <times=2> Says it.")
        );
        assert_eq!(told("$ praise(1)"), None);
        assert_eq!(told("$ (1, "), None);
        assert_eq!(told("$ unknown("), None);
        assert_eq!(told("$ praise(unknown("), own("praise(name, times=2) <name> Says it."));
        let hide = told("$ renpy.notify(").unwrap();
        assert!(hide.starts_with("renpy.notify(message) <message> message: "), "{hide}");
        let color = told("define x = Character(\"A\", color=").unwrap();
        assert!(color.contains("<color> color: "), "{color}");
        assert_eq!(told("call screen shop("), own("shop(money) <money> "));
    }

    #[test]
    fn every_place_of_a_script_can_be_asked_about() {
        let registry = Registry::renkatsu();
        let names = Names::read([("a", STORY)], &registry);
        let given = index([("a", STORY)], &names, &registry);
        let project = project();
        let world = World {
            given: &given,
            names: &names,
            project: &project,
            registry: &registry,
            file: "a",
        };
        let odd = "label é:\n    é \"ü [é {ß\" 'a\n    $ é(ü, f'{é.\n\n    scene é ü with (\n  \"\"\"a\n b {/";
        for text in [STORY, odd] {
            for (at, _) in text.char_indices() {
                for text in [text, &text[..at]] {
                    if let Some(o) = complete(text, at, &world, true) {
                        assert!(o.from <= at && text.is_char_boundary(o.from));
                    }
                    let _ = signature(text, at, &world);
                    let _ = inside(text, at, &registry);
                }
            }
        }
    }
}
