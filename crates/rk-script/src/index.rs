// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The names that scripts give, with where each is given, what is written
//! about it and how often it is used. As the colours do, it reads the
//! texts by themselves, so names in a script with errors are found too.

use std::collections::HashMap;

use crate::highlight::{highlight, Token};
use crate::names::{Key, Names, Role, Space};
use crate::source::{is_word_char, Span};
use crate::statements::{BlockKind, Registry};

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Gives {
    Label,
    Character,
    /// A `default`, which the story changes.
    Variable,
    /// A `define`, which never changes.
    Constant,
    Function,
    Class,
    Screen,
    Transform,
    Style,
    Image,
    Actor,
    /// A statement of the project's own.
    Statement,
    /// One of the project's Python files.
    Module,
}

/// Where a name is given.
#[derive(Clone, Debug)]
pub struct Given {
    pub gives: Gives,
    pub name: String,
    pub file: String,
    /// Counted from 1.
    pub line: u32,
    pub span: Span,
    /// What the name refers to.
    pub key: Key,
    /// The code that gives it, or the first lines of a label.
    pub code: String,
    /// The comment above it, or its docstring.
    pub about: String,
    /// How often it is in the scripts apart from here.
    pub uses: usize,
}

/// How many lines of a definition are kept.
const LINES: usize = 6;

fn indent(line: &str) -> usize {
    line.len() - line.trim_start_matches(' ').len()
}

/// The comment right above a line.
pub(crate) fn comment(before: &str) -> String {
    let above = before.strip_suffix('\n').unwrap_or(before).rsplit('\n');
    let lines = above.map_while(|l| l.trim().strip_prefix('#'));
    let mut lines: Vec<&str> = lines.map(|l| l.trim_start_matches('#').trim()).collect();
    // The licence at the start of a file is not about its first name.
    if lines
        .iter()
        .any(|l| l.starts_with("SPDX") || l.starts_with("Copyright"))
    {
        return String::new();
    }
    lines.reverse();
    lines.join(" ").trim().to_owned()
}

/// The text in quotes that a function or a class begins with.
fn docstring(after: &str) -> Option<String> {
    let text = after.split_once('\n')?.1.trim_start();
    let quote = ["\"\"\"", "'''", "\"", "'"].into_iter().find(|q| text.starts_with(q))?;
    let inner = &text[quote.len()..];
    let text = &inner[..inner.find(quote)?];
    // Its first paragraph.
    let text = text.split("\n\n").next().unwrap_or_default();
    Some(text.split_whitespace().collect::<Vec<_>>().join(" "))
}

/// The lines of a statement from its first: up to where its brackets
/// close, and with `block` the lines under it.
fn code(text: &str, block: bool) -> String {
    let base = indent(text);
    let mut depth = 0_i32;
    let mut out: Vec<&str> = Vec::new();
    for line in text.split('\n') {
        let under = block && indent(line) > base && !line.trim().is_empty();
        if !out.is_empty() && depth <= 0 && !under {
            break;
        }
        if out.len() == LINES {
            out.push("...");
            break;
        }
        depth += line.matches(['(', '[', '{']).count() as i32 - line.matches([')', ']', '}']).count() as i32;
        out.push(line.get(base..).unwrap_or(line).trim_end());
    }
    out.join("\n")
}

/// A Python file as what a story imports.
fn module(file: &str, text: &str, names: &Names) -> Option<Given> {
    let (name, _) = crate::modules::named(file)?;
    // Another file may have taken its name.
    names.place(file).own?;
    // What its first text says, after the comments above it.
    let first = |l: &&str| !l.trim().is_empty() && !l.trim_start().starts_with('#');
    let begins = text
        .split('\n')
        .find(first)
        .map_or(0, |l| l.as_ptr() as usize - text.as_ptr() as usize);
    Some(Given {
        gives: Gives::Module,
        file: file.to_owned(),
        line: 1,
        span: Span::new(0, 0),
        key: Key::module(&name),
        code: format!("import {name}"),
        about: docstring(&format!("\n{}", &text[begins..])).unwrap_or_default(),
        name,
        uses: 0,
    })
}

/// The variables of a Python file, where each is first given a value.
fn variables(given: &mut Vec<Given>, file: &str, text: &str, names: &Names) {
    let Some((module, _)) = names.place(file).own else {
        return;
    };
    let mut line = (0, 1);
    for n in names.files.get(file).into_iter().flatten() {
        let own = n.key.name.strip_prefix(module).and_then(|k| k.strip_prefix('.'));
        let Some(name) = own.filter(|k| n.key.space == Space::Module && n.role > Role::Uses && !k.contains('.')) else {
            continue;
        };
        if given.iter().any(|g| g.key == n.key) {
            continue;
        }
        let from = n.span.start as usize;
        line.1 += text[line.0..from].matches('\n').count() as u32;
        line.0 = from;
        let start = text[..from].rfind('\n').map_or(0, |n| n + 1);
        given.push(Given {
            gives: Gives::Variable,
            name: name.to_owned(),
            file: file.to_owned(),
            line: line.1,
            span: n.span,
            key: n.key.clone(),
            code: code(&text[start..], false),
            about: comment(&text[..start]),
            uses: 0,
        });
    }
}

/// Every name that `texts`, each with its file, give. `names` are those in
/// the same texts.
pub fn index<'a>(
    texts: impl IntoIterator<Item = (&'a str, &'a str)>,
    names: &Names,
    registry: &Registry,
) -> Vec<Given> {
    let mut given: Vec<Given> = Vec::new();
    let mut later: Vec<Given> = Vec::new();
    for (file, text) in texts {
        let spans = highlight(text, registry.of(file));
        let module = module(file, text, names);
        let python = module.is_some();
        given.extend(module);
        let mut line = (0, 1);
        let mut image_line = 0;
        for (span, token) in &spans {
            let (from, to) = (span.start as usize, span.end as usize);
            let word = &text[from..to];
            line.1 += text[line.0..from].matches('\n').count() as u32;
            line.0 = from;
            let start = text[..from].rfind('\n').map_or(0, |n| n + 1);
            let head = text[start..from].trim();
            let first = head.strip_prefix("async ").unwrap_or(head).split(' ').next();
            let first = first.unwrap_or_default();
            let mut name = word.to_owned();
            let gives = match token {
                Token::Label if first == "label" => Gives::Label,
                Token::Name => match first {
                    "screen" => Gives::Screen,
                    "transform" => Gives::Transform,
                    "style" => Gives::Style,
                    "default" => Gives::Variable,
                    _ => Gives::Constant,
                },
                Token::Function if first == "def" => Gives::Function,
                Token::Type if first == "class" => Gives::Class,
                Token::Speaker if first == "actor" => Gives::Actor,
                Token::Image if first == "image" && image_line != line.1 => {
                    image_line = line.1;
                    let whole = text[from..].split(['=', ':', '\n']).next().unwrap_or_default();
                    name = whole.split_whitespace().collect::<Vec<_>>().join(" ");
                    Gives::Image
                }
                _ => continue,
            };
            let rest = &text[start..];
            let block = matches!(gives, Gives::Actor | Gives::Label);
            let mut code = code(rest, block);
            let gives = match gives {
                Gives::Constant | Gives::Variable if code.contains("Character(") => Gives::Character,
                gives => gives,
            };
            if gives == Gives::Label && code.lines().count() < 2 {
                code = rest.split('\n').next().unwrap_or_default().to_owned();
            }
            let about = match gives {
                Gives::Function | Gives::Class => docstring(rest),
                _ => None,
            };
            // A class's own functions are no names by themselves.
            // Of `gui.accent`, the end is what is given.
            let key = names.in_file(file, to - 1).map(|n| n.key.clone());
            let Some(key) = key.filter(|k| k.scope.is_none()) else {
                continue;
            };
            given.push(Given {
                key,
                gives,
                name,
                file: file.to_owned(),
                line: line.1,
                span: *span,
                code,
                about: about.unwrap_or_else(|| comment(&text[..start])),
                uses: 0,
            });
        }
        if python {
            variables(&mut given, file, text, names);
            continue;
        }
        // A variable that Python alone gives a value.
        let mut start = 0;
        for (n, l) in text.split('\n').enumerate() {
            let code = l.trim_start().strip_prefix("$ ").map(str::trim_start);
            if let Some((name, value)) = code.and_then(|c| c.split_once('=')) {
                let name = name.trim_end();
                let plain = !name.is_empty() && name.chars().all(is_word_char);
                if plain && !name.starts_with(|c: char| c.is_ascii_digit()) && !value.starts_with('=') {
                    let from = start + l.find(name).unwrap_or_default();
                    let Some(key) = names.in_file(file, from).map(|n| n.key.clone()) else {
                        start += l.len() + 1;
                        continue;
                    };
                    later.push(Given {
                        key,
                        gives: Gives::Variable,
                        name: name.to_owned(),
                        file: file.to_owned(),
                        line: n as u32 + 1,
                        span: Span::new(from, from + name.len()),
                        code: l.trim().to_owned(),
                        about: comment(&text[..start]),
                        uses: 0,
                    });
                }
            }
            start += l.len() + 1;
        }
    }
    for g in later {
        if !given.iter().any(|o| o.name == g.name) {
            given.push(g);
        }
    }
    given.extend(registry.own().iter().map(|o| Given {
        gives: Gives::Statement,
        name: o.name.clone(),
        file: o.file.to_string(),
        line: o.line,
        span: o.span,
        key: Key::statement(&o.name),
        code: match (o.usage.is_empty(), o.def().block) {
            (false, _) => o.usage.join("\n"),
            (true, BlockKind::Yes | BlockKind::Script | BlockKind::Atl) => format!("{}:", o.name),
            _ => o.name.clone(),
        },
        about: o.about.clone(),
        uses: 0,
    }));
    let mut counts: HashMap<&Key, usize> = HashMap::new();
    for name in names.files.values().flatten() {
        *counts.entry(&name.key).or_default() += 1;
    }
    for g in &mut given {
        let here = g.span.end > 0 && names.in_file(&g.file, g.span.end as usize - 1).is_some();
        let here = usize::from(here);
        g.uses = counts.get(&g.key).map_or(0, |n| n - here);
    }
    given
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn names_are_found_with_what_is_written_about_them() {
        let a = r##"# Copyright (c) 2026 Someone
define r = Character("Rin",
    color="#f80")

# How much she likes you.
# From 0 to 10.
default points = 0

label start:
    r "You have [points] points, points."
    $ points += 1
    $ late = True
    jump gate
"##;
        let b = r##"# The end of the first day.
label gate:
    show rin happy
    r "Bye."

actor rin:
    card "Characters/Rin.png"
    expression happy = face(eyes=3)

init python:
    def twice(n):
        """Two times
        a number.

        More."""
        return n * 2
screen shop(money):
    textbutton "Go" action Jump("gate")
image rin smile = "a.png"
"##;
        let registry = Registry::renkatsu();
        let names = Names::read([("a.rks", a), ("b.rks", b)], &registry);
        let all = index([("a.rks", a), ("b.rks", b)], &names, &registry);
        let told: Vec<String> = all
            .iter()
            .map(|g| format!("{:?} {} {}:{} x{} {}", g.gives, g.name, g.file, g.line, g.uses, g.about))
            .collect();
        assert_eq!(
            told,
            [
                "Character r a.rks:2 x2 ",
                "Variable points a.rks:7 x2 How much she likes you. From 0 to 10.",
                "Label start a.rks:9 x0 ",
                "Label gate b.rks:2 x2 The end of the first day.",
                "Actor rin b.rks:6 x2 ",
                "Function twice b.rks:11 x0 Two times a number.",
                "Screen shop b.rks:17 x0 ",
                "Image rin smile b.rks:19 x2 ",
                "Variable late a.rks:12 x0 ",
            ]
        );
        assert_eq!(all[0].code, "define r = Character(\"Rin\",\n    color=\"#f80\")");
        assert_eq!(all[3].code, "label gate:\n    show rin happy\n    r \"Bye.\"");
        assert_eq!(all[5].code, "def twice(n):");
        assert_eq!(&a[all[1].span.start as usize..all[1].span.end as usize], "points");
    }
}
