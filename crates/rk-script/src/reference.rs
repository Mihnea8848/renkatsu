// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the script language's own words do, from reference.txt: for an
//! editor to explain them. The tests check that nothing is left out and
//! that every example reads without a mistake.

use std::collections::HashMap;
use std::sync::OnceLock;

use crate::screen::STYLE_PREFIXES;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Kind {
    Statement,
    /// A statement inside a `screen`.
    Screen,
    /// A property of what a screen shows.
    Property,
    /// `{b}` and the others in a text.
    Tag,
    Function,
    Type,
    /// What a button does.
    Action,
    Value,
    /// A word of Python.
    Word,
}

/// An explanation, shared by the names it is about.
#[derive(Debug)]
pub struct Entry {
    pub kind: Kind,
    pub names: Vec<&'static str>,
    /// How it is written, a line for each way.
    pub usage: Vec<&'static str>,
    pub about: &'static str,
    /// Its words or parameters, each with what it is for.
    pub parts: Vec<(&'static str, &'static str)>,
    /// What to know before using it.
    pub note: Option<&'static str>,
    pub example: String,
}

impl Entry {
    pub fn part(&self, name: &str) -> Option<&'static str> {
        self.find(name).map(|p| p.1)
    }

    /// What `parts` calls it: some are explained together.
    pub fn part_name(&self, name: &str) -> Option<&'static str> {
        self.find(name).map(|p| p.0)
    }

    fn find(&self, name: &str) -> Option<&(&'static str, &'static str)> {
        self.parts.iter().find(|p| p.0.split(", ").any(|n| n == name))
    }
}

struct Reference {
    entries: Vec<Entry>,
    by_name: HashMap<(Kind, &'static str), usize>,
}

fn reference() -> &'static Reference {
    static REFERENCE: OnceLock<Reference> = OnceLock::new();
    REFERENCE.get_or_init(|| {
        let mut entries: Vec<Entry> = Vec::new();
        for line in include_str!("reference.txt").lines() {
            if let Some(head) = line.strip_prefix("== ") {
                let (kind, names) = head.split_once(' ').unwrap_or_default();
                let kind = match kind {
                    "statement" => Kind::Statement,
                    "screen" => Kind::Screen,
                    "property" => Kind::Property,
                    "tag" => Kind::Tag,
                    "function" => Kind::Function,
                    "type" => Kind::Type,
                    "action" => Kind::Action,
                    "value" => Kind::Value,
                    _ => Kind::Word,
                };
                entries.push(Entry {
                    kind,
                    names: names.split(", ").collect(),
                    usage: Vec::new(),
                    about: "",
                    parts: Vec::new(),
                    note: None,
                    example: String::new(),
                });
                continue;
            }
            // What comes before the first entry is about the file.
            let Some(entry) = entries.last_mut() else { continue };
            if let Some(usage) = line.strip_prefix("    ") {
                entry.usage.push(usage);
            } else if let Some(part) = line.strip_prefix("- ") {
                entry.parts.extend(part.split_once(": "));
            } else if let Some(note) = line.strip_prefix("! ") {
                entry.note = Some(note);
            } else if let Some(code) = line.strip_prefix("> ") {
                entry.example += code;
                entry.example.push('\n');
            } else if !line.is_empty() {
                entry.about = line;
            }
        }
        let mut by_name = HashMap::new();
        for (i, entry) in entries.iter().enumerate() {
            for name in &entry.names {
                by_name.insert((entry.kind, *name), i);
            }
        }
        Reference { entries, by_name }
    })
}

pub fn entries() -> &'static [Entry] {
    &reference().entries
}

pub fn find(kind: Kind, name: &str) -> Option<&'static Entry> {
    let all = reference();
    // The map's keys live as long as the program; the name asked for does
    // not have to.
    let key = all.by_name.get_key_value(&(kind, name) as &(Kind, &str));
    key.map(|(_, i)| &all.entries[*i])
}

/// A name in Python code: a function, a type, an action, a value or one of
/// Python's own words.
pub fn in_code(name: &str) -> Option<&'static Entry> {
    use Kind::{Action, Function, Type, Value, Word};
    [Function, Type, Action, Value, Word]
        .iter()
        .find_map(|kind| find(*kind, name))
}

/// A property of a screen's part, in any of its states: `hover_color` and
/// `text_color` are explained as `color`.
pub fn property(name: &str) -> Option<&'static Entry> {
    let bare = name
        .strip_prefix("text_")
        .filter(|_| find(Kind::Property, name).is_none())
        .unwrap_or(name);
    let states = STYLE_PREFIXES.iter().filter_map(|state| bare.strip_prefix(state));
    states.filter_map(|name| find(Kind::Property, name)).next()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{Registry, Script};

    /// The names a Python file gives: `def name` and `class name` at the
    /// start of a line, without those for the engine.
    fn made(source: &str) -> Vec<&str> {
        let lines = source.lines();
        let names = lines.filter_map(|l| l.strip_prefix("def ").or(l.strip_prefix("class ")));
        let names = names.filter_map(|l| l.split(|c: char| !c.is_alphanumeric() && c != '_').next());
        names.filter(|n| !n.starts_with('_')).collect()
    }

    #[test]
    fn every_statement_and_function_is_explained() {
        let mut left_out: Vec<String> = Vec::new();
        for name in Registry::renkatsu().names().iter().filter(|n| !n.is_empty()) {
            if find(Kind::Statement, name).is_none() {
                left_out.push(format!("statement {name}"));
            }
        }
        for name in crate::screen::element_names() {
            if !name.starts_with('_') && find(Kind::Screen, name).is_none() {
                left_out.push(format!("screen {name}"));
            }
        }
        for name in made(include_str!("python/renkatsu.py")) {
            if in_code(&format!("renkatsu.{name}")).is_none() {
                left_out.push(format!("renkatsu.{name}"));
            }
        }
        // Those Ren'Py's own files call are not for a story.
        let inner = [
            "renpy.jump_out_of_context",
            "renpy.JumpException",
            "renpy.CallException",
            "renpy.Persistent",
        ];
        for name in made(include_str!("python/_rk_renpy.py")) {
            let name = if name == "Character" {
                name.to_owned()
            } else {
                format!("renpy.{name}")
            };
            if in_code(&name).is_none() && !inner.contains(&name.as_str()) {
                left_out.push(name);
            }
        }
        for source in [include_str!("python/_rk_ui.py"), include_str!("python/_rk_files.py")] {
            let stores = source.split("STORE_NAMES = ").nth(1).unwrap_or_default();
            let names = stores.split("\"\"\"").nth(1).unwrap_or_default().split_whitespace();
            for name in names.filter(|n| !matches!(*n, "Action" | "BarValue" | "InputValue" | "layout")) {
                if in_code(name).is_none() {
                    left_out.push(name.to_owned());
                }
            }
        }
        assert!(left_out.is_empty(), "not in reference.txt: {left_out:?}");
    }

    #[test]
    fn every_entry_says_how_it_is_written_and_what_it_does() {
        assert!(entries().len() > 200);
        for entry in entries() {
            let name = entry.names[0];
            assert!(!entry.usage.is_empty(), "{name} has no usage");
            let whole = |s: &str| s.ends_with('.') || s.ends_with('?');
            assert!(whole(entry.about), "{name}: {}", entry.about);
            assert!(entry.note.is_none_or(whole), "{name}: {:?}", entry.note);
            for (part, about) in &entry.parts {
                assert!(whole(about), "{name}, {part}: {about}");
            }
        }
        let count: usize = entries().iter().map(|e| e.names.len()).sum();
        assert_eq!(count, reference().by_name.len(), "a name is explained twice");
    }

    #[test]
    fn every_example_reads_without_a_mistake() {
        for entry in entries().iter().filter(|e| !e.example.is_empty()) {
            let script = Script::load([("a.rks", &entry.example)], &Registry::renkatsu());
            let wrong = script.diagnostics;
            assert!(wrong.is_empty(), "{}: {wrong:?}\n{}", entry.names[0], entry.example);
        }
    }

    #[test]
    fn a_property_is_known_in_its_states() {
        assert_eq!(property("hover_color").map(|e| e.names[0]), Some("color"));
        assert_eq!(property("text_hover_size").map(|e| e.names[0]), Some("size"));
        assert_eq!(property("text_align").map(|e| e.names[0]), Some("text_align"));
        assert!(property("nothing").is_none());
    }
}
