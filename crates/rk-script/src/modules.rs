// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The project's own Python files as the modules that stories import. The
//! names they give are found in their text; nothing is run. How a game
//! finds them is in python/_rk_modules.py.

use std::collections::{BTreeMap, HashMap, HashSet};

use crate::names::{Key, Space};
use crate::source::{is_word_char, Span};

/// Whether a file of a project is Python, not a story script.
pub fn is_python(file: &str) -> bool {
    file.ends_with(".py")
}

/// The name a story imports a project's file by, and whether it is the one
/// that a folder's own name stands for.
pub(crate) fn named(file: &str) -> Option<(String, bool)> {
    let inside = file.strip_prefix("Scripts/").or_else(|| file.strip_prefix("Story/"))?;
    if inside.starts_with("python-packages/") {
        return None;
    }
    let inside = inside.strip_suffix(".py")?;
    let (name, package) = match inside.strip_suffix("/__init__") {
        Some(folder) => (folder, true),
        None => (inside, false),
    };
    Some((name.replace('/', "."), package))
}

#[derive(Default)]
pub(crate) struct Module {
    pub file: String,
    pub package: bool,
    /// The names it makes itself.
    pub gives: HashSet<String>,
    /// Those it imports.
    pub has: HashSet<String>,
    /// It may give names that its text does not show.
    pub open: bool,
}

/// All of a project's modules, by the names they are imported by.
pub(crate) type Modules = BTreeMap<String, Module>;
/// The names that imports give in a file, and what each stands for.
pub(crate) type Imported = HashMap<String, Key>;

/// A module, or a folder with some in it.
pub(crate) fn known(all: &Modules, name: &str) -> bool {
    all.contains_key(name) || all.keys().any(|k| inside(k, name).is_some())
}

/// What `name` is called in the module or folder `of`.
fn inside<'a>(name: &'a str, of: &str) -> Option<&'a str> {
    name.strip_prefix(of)?.strip_prefix('.')
}

/// One name that a line imports.
#[derive(Clone, Copy, Debug, PartialEq)]
pub(crate) struct Import {
    /// How many dots its module begins with.
    pub dots: usize,
    /// The module, without those.
    pub module: Span,
    /// What is taken from it, which may be `*`.
    pub name: Option<Span>,
    /// The name it is given here.
    pub alias: Option<Span>,
}

/// What the statement from `start` to `end` imports.
pub(crate) fn imports(source: &str, start: usize, end: usize) -> Vec<Import> {
    let line = &source[start..end];
    let first = &line[..line.find(|c| !is_word_char(c)).unwrap_or(line.len())];
    if !matches!(first, "from" | "import") {
        return Vec::new();
    }
    let mut words: Vec<Span> = Vec::new();
    let mut at = start;
    while at < end {
        let c = source[at..].chars().next().unwrap_or(' ');
        let part = |c: char| is_word_char(c) || c == '.';
        let length = match c {
            '#' => source[at..end].find('\n').unwrap_or(end - at),
            ';' => break,
            ',' | '*' => {
                words.push(Span::new(at, at + 1));
                1
            }
            c if part(c) => {
                let length = source[at..end].find(|c| !part(c)).unwrap_or(end - at);
                words.push(Span::new(at, at + length));
                length
            }
            c => c.len_utf8(),
        };
        at += length;
    }
    let text = |s: Span| &source[s.start as usize..s.end as usize];
    let module = |s: Span| {
        let dots = text(s).len() - text(s).trim_start_matches('.').len();
        (dots, Span::new(s.start as usize + dots, s.end as usize))
    };
    let mut from = None;
    let mut rest = &words[1..];
    if first == "from" {
        let Some(of) = rest.first() else { return Vec::new() };
        from = Some(module(*of));
        rest = &rest[1..];
        if rest.first().is_some_and(|w| text(*w) == "import") {
            rest = &rest[1..];
        }
    }
    let mut out = Vec::new();
    for item in rest.split(|w| text(*w) == ",") {
        let Some(what) = item.first() else { continue };
        let alias = item.get(2).copied().filter(|_| text(item[1]) == "as");
        out.push(match from {
            Some((dots, module)) => Import {
                dots,
                module,
                name: Some(*what),
                alias,
            },
            None => Import {
                dots: 0,
                module: *what,
                name: None,
                alias,
            },
        });
    }
    if let (true, Some((dots, module))) = (out.is_empty(), from) {
        // Being written.
        out.push(Import {
            dots,
            module,
            name: None,
            alias: None,
        });
    }
    out
}

/// The whole name of a module that is written with `dots` before it in the
/// module `own`.
pub(crate) fn absolute(dots: usize, name: &str, own: Option<(&str, bool)>) -> Option<String> {
    if dots == 0 {
        return Some(name.to_owned());
    }
    let (own, package) = own?;
    let mut parts: Vec<&str> = own.split('.').collect();
    for _ in usize::from(package)..dots {
        parts.pop()?;
    }
    parts.extend(Some(name).filter(|n| !n.is_empty()));
    Some(parts.join("."))
}

/// The story's own names, as a module.
fn is_store(module: &str) -> bool {
    matches!(module, "store" | "renpy.store")
}

/// The names that an import gives, and what they stand for. None of those
/// of a module that is not the project's.
pub(crate) fn given(source: &str, import: &Import, own: Option<(&str, bool)>, all: &Modules) -> Vec<(String, Key)> {
    let text = |s: Span| &source[s.start as usize..s.end as usize];
    let Some(module) = absolute(import.dots, text(import.module), own) else {
        return Vec::new();
    };
    let alias = import.alias.map(text);
    match import.name.map(text) {
        Some("*") => match all.get(&module) {
            Some(m) => {
                let shown = m.gives.iter().filter(|n| !n.starts_with('_'));
                shown
                    .map(|n| (n.clone(), Key::module(&format!("{module}.{n}"))))
                    .collect()
            }
            None => Vec::new(),
        },
        Some(name) if is_store(&module) => vec![(alias.unwrap_or(name).to_owned(), Key::of(Space::Code, name))],
        Some(name) if known(all, &module) => {
            let key = Key::module(format!("{module}.{name}").trim_start_matches('.'));
            vec![(alias.unwrap_or(name).to_owned(), key)]
        }
        None if known(all, &module) => match (alias, module.split('.').next()) {
            (Some(alias), _) => vec![(alias.to_owned(), Key::module(&module))],
            (None, Some(root)) => vec![(root.to_owned(), Key::module(root))],
            _ => Vec::new(),
        },
        _ => Vec::new(),
    }
}

/// A file among the project's modules.
#[derive(Clone, Copy)]
pub(crate) struct Place<'a> {
    pub all: &'a Modules,
    /// What its imports give.
    pub imported: &'a Imported,
    /// The module it is, unless it is a story script.
    pub own: Option<(&'a str, &'a Module)>,
}

impl Place<'_> {
    /// What a name with dots stands for here, if a module gives it.
    pub fn resolve(&self, chain: &str) -> Option<Key> {
        let (root, rest) = chain.split_at(chain.find('.').unwrap_or(chain.len()));
        if let Some(key) = self.imported.get(root) {
            let mut key = key.clone();
            key.name += rest;
            return Some(key);
        }
        let (name, _) = self.own.filter(|(_, m)| m.gives.contains(root))?;
        Some(Key::module(&format!("{name}.{chain}")))
    }

    /// The function or class of a module that a name stands for.
    pub fn member(&self, chain: &str) -> Option<String> {
        let name = self.resolve(chain).filter(|k| k.space == Space::Module)?.name;
        let (module, own) = name.rsplit_once('.')?;
        let gives = self.all.get(module)?.gives.contains(own);
        gives.then_some(name)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn files_have_the_names_they_are_imported_by() {
        let name = |file| named(file).map(|(n, p)| format!("{n} {p}")).unwrap_or_default();
        assert_eq!(name("Scripts/quests.py"), "quests false");
        assert_eq!(name("Story/tools/dice.py"), "tools.dice false");
        assert_eq!(name("Scripts/tools/__init__.py"), "tools true");
        assert_eq!(name("Scripts/python-packages/a.py"), "");
        assert_eq!(name("Story/a.rks"), "");
    }

    #[test]
    fn an_import_is_read_in_all_its_forms() {
        let told = |line: &str| {
            let text = |s: Span| &line[s.start as usize..s.end as usize];
            let all = imports(line, 0, line.len());
            let all = all.iter().map(|i| {
                let more = [i.name, i.alias].map(|s| s.map_or("", text));
                format!("{}{}/{}/{}", ".".repeat(i.dots), text(i.module), more[0], more[1])
            });
            all.collect::<Vec<_>>().join(" ")
        };
        assert_eq!(told("import a.b as c, d"), "a.b//c d//");
        assert_eq!(told("from a import b as c, d # e"), "a/b/c a/d/");
        assert_eq!(
            told("from ..a.b import (\n    c, # x, y\n    d,\n)"),
            "..a.b/c/ ..a.b/d/"
        );
        assert_eq!(told("from . import *"), "./*/");
        assert_eq!(told("from a"), "a//");
        assert_eq!(told("important = 1"), "");
        assert_eq!(told("import"), "");

        let full = |dots, name, own| absolute(dots, name, own).unwrap_or_default();
        assert_eq!(full(0, "a", None), "a");
        assert_eq!(full(1, "a", Some(("tools.dice", false))), "tools.a");
        assert_eq!(full(1, "", Some(("tools", true))), "tools");
        assert_eq!(full(2, "a", Some(("tools.dice", false))), "a");
        assert_eq!(full(1, "a", None), "");
    }
}
