// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The names Ren'Py gives lines, such as `start_915cb944`: the label they
//! are under and a hash of what they say. A game's voice files may be
//! named after them (`config.auto_voice`). The rules are Ren'Py's
//! (translation/__init__.py, `Restructurer`, MIT).

use std::collections::{HashMap, HashSet};

use md5::{Digest, Md5};

use crate::ast::{Arguments, Ast, NodeId, NodeKind};

/// A line's name, and another it may go by: that of the hidden label it
/// is under, or the one it had without its `id`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LineId {
    pub name: String,
    pub other: Option<String>,
}

#[derive(Default)]
struct Namer {
    label: Option<String>,
    /// The label whose name starts with `_`, if it was the last.
    hidden: Option<String>,
    /// The `id`s of the file.
    given: HashSet<String>,
    taken: HashSet<String>,
    names: HashMap<NodeId, LineId>,
}

/// The names of a file's lines.
pub(crate) fn line_ids(ast: &Ast, top: &[NodeId]) -> HashMap<NodeId, LineId> {
    let mut namer = Namer::default();
    namer.gather(ast, top);
    namer.walk(ast, top);
    namer.names
}

impl Namer {
    fn gather(&mut self, ast: &Ast, block: &[NodeId]) {
        for id in block {
            if let NodeKind::Say {
                identifier: Some(name), ..
            } = &ast.get(*id).kind
            {
                self.given.insert(name.clone());
            }
            ast.child_blocks(*id).into_iter().for_each(|b| self.gather(ast, b));
        }
    }

    fn walk(&mut self, ast: &Ast, block: &[NodeId]) {
        for id in block {
            let kind = &ast.get(*id).kind;
            match kind {
                NodeKind::Label { name, hide: false, .. } => match name.starts_with('_') {
                    true => self.hidden = Some(name.clone()),
                    false => {
                        self.label = Some(name.clone());
                        self.hidden = None;
                    }
                },
                // The lines of another language have the names they are for.
                NodeKind::Translate { .. } => continue,
                _ => {}
            }
            for inside in ast.child_blocks(*id) {
                self.walk(ast, inside);
            }
            if let NodeKind::Say { identifier, .. } = kind {
                let digest = hash(&code(kind));
                let name = self.free(self.label.as_deref(), &digest);
                let line = match (&self.hidden, identifier) {
                    (Some(hidden), given) => LineId {
                        other: Some(self.free(Some(hidden), &digest)),
                        name: given.clone().unwrap_or(name),
                    },
                    (None, Some(given)) => LineId {
                        name: given.clone(),
                        other: Some(name),
                    },
                    (None, None) => LineId { name, other: None },
                };
                self.taken.insert(line.name.clone());
                self.taken.extend(line.other.clone());
                self.names.insert(*id, line);
            }
        }
    }

    /// The name for a line, with a number if others have it.
    fn free(&self, label: Option<&str>, digest: &str) -> String {
        let base = match label {
            Some(label) => format!("{}_{digest}", label.replace('.', "_")),
            None => digest.to_owned(),
        };
        let numbered = (1..).map(|n| format!("{base}_{n}"));
        std::iter::once(base.clone())
            .chain(numbered)
            .find(|name| !self.taken.contains(name) && !self.given.contains(name))
            .unwrap()
    }
}

fn hash(code: &str) -> String {
    let digest = Md5::digest(format!("{code}\r\n"));
    digest[..4].iter().map(|b| format!("{b:02x}")).collect()
}

/// A say line as Ren'Py writes it out (`Say.get_code`).
fn code(say: &NodeKind) -> String {
    let NodeKind::Say {
        who,
        what,
        with,
        attributes,
        temporary_attributes,
        interact,
        arguments,
        identifier,
    } = say
    else {
        return String::new();
    };
    let mut words: Vec<String> = Vec::new();
    words.extend(who.as_ref().map(|w| w.text.trim().to_owned()));
    words.extend(attributes.iter().flatten().cloned());
    if let Some(temporary) = temporary_attributes.as_ref().filter(|t| !t.is_empty()) {
        words.push("@".into());
        words.extend(temporary.iter().cloned());
    }
    words.push(quoted(what));
    if !interact {
        words.push("nointeract".into());
    }
    if let Some(name) = identifier {
        words.extend(["id".into(), name.clone()]);
    }
    words.extend(arguments.as_ref().map(brackets));
    if let Some(with) = with {
        words.extend(["with".into(), with.text.trim().to_owned()]);
    }
    words.join(" ")
}

/// `encode_say_string`.
fn quoted(what: &str) -> String {
    let mut out = String::from("\"");
    let mut before = None;
    for c in what.chars() {
        match c {
            '\\' => out += "\\\\",
            '\n' => out += "\\n",
            '"' => out += "\\\"",
            ' ' if before == Some(' ') => out += "\\ ",
            c => out.push(c),
        }
        before = Some(c);
    }
    out + "\""
}

fn brackets(arguments: &Arguments) -> String {
    let one = |(i, (keyword, value)): (usize, &(Option<String>, crate::PyExpr))| {
        let value = &value.text;
        match keyword {
            _ if arguments.starred.contains(&i) => format!("*{value}"),
            _ if arguments.doublestarred.contains(&i) => format!("**{value}"),
            Some(keyword) => format!("{keyword}={value}"),
            None => value.clone(),
        }
    };
    let all: Vec<String> = arguments.arguments.iter().enumerate().map(one).collect();
    format!("({})", all.join(", "))
}
