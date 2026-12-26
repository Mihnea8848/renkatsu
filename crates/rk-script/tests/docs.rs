// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The documentation is right: its scripts can be read and play to their
//! end, its links lead somewhere, and its reference is what the editor
//! explains.

use std::fmt::Write;
use std::path::{Path, PathBuf};

use rk_script::reference::{entries, Kind};
use rk_script::{Event, Interaction, PyFailure, Registry, Reply, Script, Story};

mod common;
use common::{alone, options, trusted, Project};

fn docs() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../../docs")
}

fn read(path: &Path) -> String {
    let text = std::fs::read_to_string(path).unwrap_or_else(|e| panic!("{}: {e}", path.display()));
    text.replace("\r\n", "\n")
}

/// The pages in a folder and those in it, by their paths.
fn pages(folder: &Path, found: &mut Vec<PathBuf>) {
    for entry in std::fs::read_dir(folder).unwrap() {
        let path = entry.unwrap().path();
        if path.is_dir() {
            pages(&path, found);
        } else if path.extension().is_some_and(|e| e == "md") {
            found.push(path);
        }
    }
    found.sort();
}

fn all_pages() -> Vec<PathBuf> {
    let mut found = Vec::new();
    pages(&docs(), &mut found);
    assert!(found.len() > 10);
    found
}

/// The blocks of code in a language, each with the line it starts at.
fn blocks<'a>(text: &'a str, language: &str) -> Vec<(usize, &'a str)> {
    let start = format!("```{language}\n");
    let mut found = Vec::new();
    let mut from = 0;
    while let Some(at) = text[from..].find(&start) {
        let begin = from + at + start.len();
        let end = begin + text[begin..].find("```").expect("a block that ends");
        found.push((text[..begin].lines().count() + 1, &text[begin..end]));
        from = end + 3;
    }
    found
}

/// Python of a page that says which file it is: `# Scripts/bag.py`.
fn file_of(code: &str) -> Option<&str> {
    let name = code.lines().next()?.strip_prefix("# ")?;
    (name.starts_with("Scripts/") && name.ends_with(".py")).then_some(name)
}

/// Plays a script, with the last of the choices each time: how many lines
/// it says, and what stopped it.
fn play(project: &Project, code: &str) -> (usize, Option<PyFailure>) {
    let story = Story::start(project.script(code), &trusted(), options(&project.0));
    let mut lines = 0;
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { interaction, .. } => match interaction {
                Interaction::Menu { choices } => {
                    story.reply(Reply::Choose(choices.len() - 1));
                }
                _ => {
                    lines += 1;
                    story.reply(Reply::Continue);
                }
            },
            Event::Failed { error, .. } => return (lines, Some(error)),
            _ => {}
        }
        assert!(lines < 100, "it goes round and round: {code}");
    }
    (lines, None)
}

/// Each script in the docs is read as the editor reads one, with the Python
/// files of its page, and those with a start are played.
#[test]
fn the_scripts_in_the_docs_play() {
    let _alone = alone();
    let mut played = 0;
    let mut wrong = Vec::new();
    for page in all_pages() {
        let text = read(&page);
        let project = Project::new("docs", &[]);
        // `play music theme` needs the file that gives the name.
        project.write("Sounds/theme.ogg", "");
        for (_, code) in blocks(&text, "python") {
            project.write(file_of(code).expect("a python block names its file"), code);
        }
        for (line, code) in blocks(&text, "renpy") {
            let at = format!("{}:{line}", page.display());
            let mut files = vec![("Story/script.rks".to_owned(), code.to_owned())];
            files.extend(rk_script::remote::own_statement_files(&project.0));
            let script = Script::load(files, &Registry::renkatsu());
            assert!(script.diagnostics.is_empty(), "{at}: {:?}", script.diagnostics);
            let codes: Vec<_> = script.python().into_iter().map(|p| p.code).collect();
            let slips = rk_script::mistakes::read(&codes).unwrap();
            assert!(slips.iter().all(Option::is_none), "{at}: {slips:?}");
            if code.contains("label start:") {
                let (lines, failure) = play(&project, code);
                if failure.is_some() || lines == 0 {
                    wrong.push(format!("{at}: {lines} lines, {failure:?}"));
                }
                played += 1;
            }
        }
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
    assert!(played > 15, "only {played} were played");
}

/// The statements in the tables, as `| `clothes rin top off` | ...`.
#[test]
fn the_statements_in_the_tables_can_be_read() {
    let text = read(&docs().join("coding/scenes.md"));
    let rows = text.lines().filter_map(|l| l.strip_prefix("| `")?.split('`').next());
    let table: String = rows.map(|r| format!("    {r}\n")).collect();
    assert!(table.lines().count() > 15);
    let script = Script::load([("docs.rks", format!("label start:\n{table}"))], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
}

/// What GitHub makes of a heading for a link to it.
fn anchor(heading: &str) -> String {
    let kept = heading.to_lowercase();
    let kept = kept
        .chars()
        .filter(|c| c.is_alphanumeric() || matches!(c, ' ' | '-' | '_'));
    kept.map(|c| if c == ' ' { '-' } else { c }).collect()
}

#[test]
fn the_links_in_the_docs_lead_somewhere() {
    let mut all = all_pages();
    all.push(docs().join("../README.md"));
    for page in all {
        let text = read(&page);
        for link in text.split("](").skip(1).filter_map(|l| l.split(')').next()) {
            if link.contains("://") || link.contains(' ') {
                continue;
            }
            let (file, part) = link.split_once('#').unwrap_or((link, ""));
            let target = if file.is_empty() {
                page.clone()
            } else {
                page.parent().unwrap().join(file)
            };
            assert!(target.exists(), "{}: {link}", page.display());
            if !part.is_empty() {
                let target = read(&target);
                let mut headings = target.lines().filter(|l| l.starts_with('#'));
                let there = headings.any(|h| anchor(h.trim_start_matches('#').trim()) == part);
                assert!(there, "{}: {link}", page.display());
            }
        }
    }
}

/// Every page can be found from the first one's list.
#[test]
fn the_first_page_lists_the_others() {
    let first = read(&docs().join("README.md"));
    for page in all_pages() {
        let name = page.strip_prefix(docs()).unwrap().to_string_lossy().replace('\\', "/");
        assert!(name == "README.md" || first.contains(&format!("]({name})")), "{name}");
    }
}

/// A page of the reference, from the texts the editor shows.
fn reference_page(title: &str, about: &str, parts: &[(&str, &[Kind])]) -> String {
    let mut out = format!(
        "<!-- Made from crates/rk-script/src/reference.txt by its test docs.rs. Change it there. -->\n\n# {title}\n\n{about}\n"
    );
    for (heading, kinds) in parts {
        if !heading.is_empty() {
            write!(out, "\n## {heading}\n").unwrap();
        }
        let level = if heading.is_empty() { "##" } else { "###" };
        for entry in entries().iter().filter(|e| kinds.contains(&e.kind)) {
            let names: Vec<String> = entry.names.iter().map(|n| format!("`{n}`")).collect();
            // A long heading is hard to read, so the rest goes below it.
            let (first, rest) = names.split_at(names.len().min(3));
            write!(out, "\n{level} {}\n\n", first.join(", ")).unwrap();
            if !rest.is_empty() {
                write!(out, "Also {}.\n\n", rest.join(", ")).unwrap();
            }
            write!(out, "```text\n{}\n```\n\n{}\n", entry.usage.join("\n"), entry.about).unwrap();
            if !entry.parts.is_empty() {
                out.push('\n');
            }
            for (name, about) in &entry.parts {
                writeln!(out, "- `{name}`: {about}").unwrap();
            }
            if let Some(note) = entry.note {
                write!(out, "\n> {note}\n").unwrap();
            }
            if !entry.example.is_empty() {
                write!(out, "\n```renpy\n{}```\n", entry.example).unwrap();
            }
        }
    }
    out
}

/// `RK_WRITE_DOCS=1 cargo test -p rk-script --test docs` writes the pages
/// again after a change of reference.txt.
#[test]
fn the_reference_is_what_the_editor_explains() {
    use Kind::{Action, Function, Property, Screen, Statement, Tag, Type, Value};
    let help = "The Story panel shows the same texts while you write.";
    let pages = [
        (
            "statements.md",
            reference_page(
                "Statements",
                &format!("What a line of a story can start with. {help}"),
                &[("", &[Statement])],
            ),
        ),
        (
            "text.md",
            reference_page(
                "Text tags",
                &format!("What can be written in curly brackets inside a line. {help}"),
                &[("", &[Tag])],
            ),
        ),
        (
            "screens.md",
            reference_page(
                "Screens",
                &format!("What a `screen` can hold, and the properties of its parts. {help}"),
                &[("Parts", &[Screen]), ("Properties", &[Property])],
            ),
        ),
        (
            "actions.md",
            reference_page(
                "Actions",
                &format!("What a button, a key or a timer of a screen can do. {help}"),
                &[("", &[Action])],
            ),
        ),
        (
            "python.md",
            reference_page(
                "Python",
                &format!("What a story's Python can use beside Python's own library. {help}"),
                &[("Functions", &[Function]), ("Types", &[Type]), ("Values", &[Value])],
            ),
        ),
    ];
    let folder = docs().join("coding/reference");
    if std::env::var_os("RK_WRITE_DOCS").is_some() {
        std::fs::create_dir_all(&folder).unwrap();
        for (name, text) in &pages {
            std::fs::write(folder.join(name), text).unwrap();
        }
    }
    for (name, text) in &pages {
        let there = read(&folder.join(name));
        assert!(there == *text, "{name} is old: run this test with RK_WRITE_DOCS=1");
    }
}
