// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What is wrong with a story's scripts. All of them are read together,
//! away from the screen, as a label or a character may be in any file.
//! What is found is drawn on a text that may have changed since.

use std::collections::BTreeMap;

use rk_script::{index, speaker_colors, Diagnostic, Fix, Given, Key, Names, ProjectNames, Registry, Script, Span};

use super::look::{readable, Speakers};
use super::playing::Python;
use super::statements::{trusted, Ask};
use super::{plain, python_files, scripts};
use crate::project::Project;

/// What reading all the scripts gave, by script.
#[derive(Default)]
pub struct Checked {
    pub texts: BTreeMap<String, String>,
    pub problems: BTreeMap<String, Vec<Diagnostic>>,
    /// The colours the characters have, in every script.
    pub speakers: Speakers,
    /// Every name the scripts give.
    pub given: Vec<Given>,
    /// Every place a name is at.
    pub names: Names,
    pub clock: rk_script::Clock,
    /// Where the places on maps are ([`Script::positions`]).
    pub positions: BTreeMap<String, Option<rk_script::Position>>,
    /// What the project holds.
    pub holds: ProjectNames,
    /// The statements the scripts know, the project's own among them.
    pub registry: Registry,
    /// What the project's own code says of the lines it reads.
    pub own: Vec<Diagnostic>,
    /// The labels that only its statements may make, with what is wrong if
    /// they do not.
    pub unsure: Vec<(String, Diagnostic)>,
    /// How many of `given` are written in the scripts.
    pub written: usize,
    /// What to ask the project's own code.
    pub ask: Option<Ask>,
}

/// What a check gives, one after the other.
pub enum Found {
    All(Box<Checked>),
    /// Mistakes in Python that it had not read before.
    Python(Vec<Diagnostic>),
}

impl Checked {
    /// Reads the project's scripts and Python files: those in `open` as they
    /// are there, the others from the disk.
    pub fn read(
        project: &Project,
        mut open: BTreeMap<String, String>,
        registry: &Registry,
        python: &Python,
        mut tell: impl FnMut(Found),
    ) {
        let mut texts = BTreeMap::new();
        // The texts on the disk of those with unsaved changes.
        let mut saved = BTreeMap::new();
        for rel in scripts(project).into_iter().chain(python_files(project)) {
            let disk = std::fs::read_to_string(project.root.join(&rel)).ok();
            let disk = disk.map(|text| plain(text).0);
            let text = match open.remove(&rel) {
                Some(text) if disk.as_ref() != Some(&text) => {
                    saved.insert(rel.clone(), disk.unwrap_or_default());
                    Some(text)
                }
                Some(text) => Some(text),
                None => disk,
            };
            texts.extend(text.map(|text| (rel, text)));
        }
        let script = Script::load(texts.iter().map(|(rel, text)| (rel.clone(), text)), registry);
        let files: Vec<(String, String)> = texts
            .iter()
            .filter(|(rel, _)| rk_script::is_python(rel))
            .map(|(rel, text)| (rel.clone(), text.clone()))
            .collect();
        let mut problems: BTreeMap<String, Vec<Diagnostic>> = BTreeMap::new();
        let mut holds = crate::story::project_names(project);
        (holds.times, holds.days) = script.clock_names();
        (holds.places, holds.maps) = script.place_names();
        let found = script.diagnostics.iter().cloned();
        let (known, new) = python.known(&script, &files);
        for d in found.chain(script.lint_project(&holds)) {
            problems.entry(d.file.to_string()).or_default().push(d);
        }
        let speakers = texts
            .iter()
            .filter(|(rel, _)| !rk_script::is_python(rel))
            .flat_map(|(_, text)| speaker_colors(text))
            .map(|(name, color)| (name, readable(color)))
            .collect();
        let all = || texts.iter().map(|(rel, t)| (rel.as_str(), t.as_str()));
        let registry = registry.with_own(&script.own);
        let names = Names::read(all(), &registry);
        let given = index(all(), &names, &registry);
        for d in names.missing(all()) {
            problems.entry(d.file.to_string()).or_default().push(d);
        }
        for list in problems.values_mut() {
            list.sort_by_key(|d| (d.line, d.span.start));
        }
        let mut checked = Checked {
            clock: script.clock(),
            positions: script.positions(),
            unsure: script.unsure_labels(),
            ask: Ask::new(project, &script, &texts, &saved).filter(|_| trusted(&project.root)),
            own: Vec::new(),
            written: given.len(),
            registry,
            given,
            names,
            holds,
            texts,
            problems,
            speakers,
        };
        checked.add(known);
        tell(Found::All(Box::new(checked)));
        if !new.is_empty() {
            python.read(new);
            tell(Found::Python(python.known(&script, &files).0));
        }
    }

    /// A label that one of the project's own statements makes.
    pub fn made(&self, key: &Key) -> Option<&Given> {
        self.given.get(self.written..)?.iter().find(|g| g.key == *key)
    }

    /// Whether something is wrong.
    pub fn any(&self) -> bool {
        !self.problems.is_empty() || !self.own.is_empty()
    }

    /// Adds mistakes found in the Python, but for lines that have an error
    /// told already.
    pub fn add(&mut self, found: Vec<Diagnostic>) {
        for d in found {
            let list = self.problems.entry(d.file.to_string()).or_default();
            if !list.iter().any(|told| told.line == d.line && !told.warning) {
                list.push(d);
                list.sort_by_key(|d| (d.line, d.span.start));
            }
        }
    }

    /// The problems of a script on its text as it is now.
    pub fn marks(&self, rel: &str, text: &str) -> Vec<Mark> {
        let Some(checked) = self.texts.get(rel) else {
            return Vec::new();
        };
        let found = self.problems.get(rel).into_iter().flatten();
        let own = self.own.iter().filter(|d| *d.file == *rel);
        marks(&found.chain(own).cloned().collect::<Vec<_>>(), checked, text)
    }
}

/// A problem on a text.
#[derive(Clone, Debug, PartialEq)]
pub struct Mark {
    /// The characters it is about; none when something is missing there.
    pub from: usize,
    pub to: usize,
    /// Its line, counted from 0.
    pub line: usize,
    pub warning: bool,
    pub message: String,
    /// Changes to the text as it is now.
    pub fixes: Vec<Fix>,
}

/// Where the places of `checked` are in `text`, which may have changed in
/// one place since: nowhere, for those right there.
pub fn move_span(checked: &str, text: &str) -> impl Fn(Span) -> Option<Span> {
    let (old, new) = (checked.as_bytes(), text.as_bytes());
    let same = |(a, b): &(&u8, &u8)| a == b;
    let before = old.iter().zip(new).take_while(same).count();
    // The two may overlap: a line put above one that begins the same way.
    let after = old.iter().rev().zip(new.iter().rev()).take_while(same).count();
    let (old, new) = (old.len(), new.len());
    let unchanged = old == new && before == old;
    move |span: Span| {
        let (start, end) = (span.start as usize, span.end as usize);
        if unchanged || end < before {
            Some(span)
        } else if start + usize::from(start < end) > old - after {
            Some(Span::new(start + new - old, end + new - old))
        } else {
            None
        }
    }
}

/// Puts what was found in `checked` on `text`, which may have changed in
/// one place since. What was found right there is left out until the next
/// check.
pub fn marks(found: &[Diagnostic], checked: &str, text: &str) -> Vec<Mark> {
    let moved = move_span(checked, text);
    let mut out: Vec<Mark> = Vec::new();
    // The byte, the character and the line reached.
    let mut at = (0, 0, 0);
    let mut placed: Vec<(Span, &Diagnostic)> = found.iter().filter_map(|d| Some((moved(d.span)?, d))).collect();
    placed.sort_by_key(|(span, _)| span.start);
    for (span, d) in placed {
        let start = span.start as usize;
        let (Some(skipped), Some(inside)) = (text.get(at.0..start), text.get(start..span.end as usize)) else {
            continue;
        };
        at = (
            start,
            at.1 + skipped.chars().count(),
            at.2 + skipped.matches('\n').count(),
        );
        let fixes = d.fixes.iter().filter_map(|fix| {
            let edits = fix.edits.iter().map(|(span, text)| Some((moved(*span)?, text.clone())));
            Some(Fix {
                label: fix.label.clone(),
                edits: edits.collect::<Option<_>>()?,
            })
        });
        out.push(Mark {
            from: at.1,
            to: at.1 + inside.chars().count(),
            line: at.2,
            warning: d.warning,
            message: d.message.clone(),
            fixes: fixes.collect(),
        });
    }
    out
}

/// Where a line of `checked`, counted from 1, is in `text`, counted from 0.
/// None once it was changed.
pub fn line_now(checked: &str, line: u32, text: &str) -> Option<usize> {
    let start: usize = checked
        .split_inclusive('\n')
        .take(line as usize - 1)
        .map(str::len)
        .sum();
    let end = start + checked[start..].find('\n').unwrap_or(checked.len() - start);
    let place = Diagnostic::new("".into(), line, Span::new(start, end), "");
    marks(&[place], checked, text).first().map(|m| m.line)
}

/// Makes a change to a text, and gives where the cursor at the character
/// `cursor` comes to be.
pub fn apply(text: &mut String, fix: &Fix, cursor: usize) -> usize {
    let byte = text.char_indices().nth(cursor).map_or(text.len(), |(at, _)| at);
    let mut moved = byte;
    for (span, new) in &fix.edits {
        let (start, end) = (span.start as usize, span.end as usize);
        if end <= byte {
            moved = moved + new.len() + start - end;
        } else if start < byte {
            moved = moved + start + new.len() - byte;
        }
    }
    *text = fix.apply(text);
    text.get(..moved).map_or(cursor, |t| t.chars().count())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn marks_follow_the_text_as_it_changes() {
        let checked = "label é:\n    shwo a\n    jump nowhere\n";
        let script = Script::load([("a.rks", checked)], &Registry::renkatsu());
        let mut found = script.diagnostics.clone();
        found.extend(script.lint());
        assert_eq!(found.len(), 2);
        let all = marks(&found, checked, checked);
        let word = |text: &str, m: &Mark| text.chars().skip(m.from).take(m.to - m.from).collect::<String>();
        assert_eq!((word(checked, &all[0]).as_str(), all[0].line), ("shwo", 1));
        // A line above moves both; their changes still fit.
        let text = checked.replace("    shwo", "    \"Hé.\"\n    shwo");
        let all = marks(&found, checked, &text);
        assert_eq!(all.iter().map(|m| m.line).collect::<Vec<_>>(), [2, 3]);
        assert_eq!(word(&text, &all[1]), "nowhere");
        assert_eq!(all[0].fixes[0].apply(&text), text.replace("shwo", "show"));
        // The word being typed is not marked until it is checked again.
        let text = checked.replace("shwo", "show");
        let all = marks(&found, checked, &text);
        assert_eq!(all.len(), 1);
        assert_eq!(word(&text, &all[0]), "nowhere");
    }

    #[test]
    fn a_fix_keeps_the_cursor_in_its_place() {
        let mut text = "é: shwo a\n".to_owned();
        let fix = Fix::new("", Span::new(4, 8), "showing");
        assert_eq!(apply(&mut text, &fix, 9), 12);
        assert_eq!(text, "é: showing a\n");
        assert_eq!(apply(&mut text, &Fix::new("", Span::at(0), "$ "), 0), 2);
    }
}
