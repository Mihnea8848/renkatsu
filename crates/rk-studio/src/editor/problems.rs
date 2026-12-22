// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What is wrong with a story's scripts. All of them are read together,
//! away from the screen, as a label or a character may be in any file.
//! What is found is drawn on a text that may have changed since.

use std::collections::BTreeMap;

use rk_script::{index, speaker_colors, Diagnostic, Fix, Given, Registry, Script, Span};

use super::look::{readable, Speakers};
use super::{plain, scripts};
use crate::project::Project;

/// What reading all the scripts gave, by script.
#[derive(Default)]
pub struct Checked {
    pub texts: BTreeMap<String, String>,
    pub problems: BTreeMap<String, Vec<Diagnostic>>,
    /// The labels, each with its line counted from 1.
    pub labels: BTreeMap<String, Vec<(String, u32)>>,
    /// The colours the characters have, in every script.
    pub speakers: Speakers,
    /// Every name the scripts give.
    pub given: Vec<Given>,
}

impl Checked {
    /// Reads the project's scripts: those in `open` as they are there, the
    /// others from the disk.
    pub fn read(project: &Project, mut open: BTreeMap<String, String>, registry: &Registry) -> Checked {
        let mut texts = BTreeMap::new();
        for rel in scripts(project) {
            let text = open.remove(&rel).or_else(|| {
                let text = std::fs::read_to_string(project.root.join(&rel)).ok()?;
                Some(plain(text).0)
            });
            texts.extend(text.map(|text| (rel, text)));
        }
        let script = Script::load(texts.iter().map(|(rel, text)| (rel.clone(), text)), registry);
        let mut problems: BTreeMap<String, Vec<Diagnostic>> = BTreeMap::new();
        let names = crate::story::project_names(project);
        let found = script.diagnostics.iter().cloned();
        for d in found.chain(script.lint_project(&names)) {
            problems.entry(d.file.to_string()).or_default().push(d);
        }
        for list in problems.values_mut() {
            list.sort_by_key(|d| (d.line, d.span.start));
        }
        let mut labels: BTreeMap<String, Vec<(String, u32)>> = BTreeMap::new();
        for name in script.label_names() {
            if let Some(id) = script.label(name) {
                let loc = &script.ast.get(id).loc;
                let list = labels.entry(loc.file.to_string()).or_default();
                list.push((name.to_owned(), loc.line));
            }
        }
        for list in labels.values_mut() {
            list.sort_by_key(|l| l.1);
        }
        let speakers = texts
            .values()
            .flat_map(|text| speaker_colors(text))
            .map(|(name, color)| (name, readable(color)))
            .collect();
        let given = index(texts.iter().map(|(rel, t)| (rel.as_str(), t.as_str())), registry);
        Checked {
            given,
            texts,
            problems,
            labels,
            speakers,
        }
    }

    /// The problems of a script on its text as it is now.
    pub fn marks(&self, rel: &str, text: &str) -> Vec<Mark> {
        match (self.problems.get(rel), self.texts.get(rel)) {
            (Some(found), Some(checked)) => marks(found, checked, text),
            _ => Vec::new(),
        }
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

/// Puts what was found in `checked` on `text`, which may have changed in
/// one place since. What was found right there is left out until the next
/// check.
fn marks(found: &[Diagnostic], checked: &str, text: &str) -> Vec<Mark> {
    let (old, new) = (checked.as_bytes(), text.as_bytes());
    let same = |(a, b): &(&u8, &u8)| a == b;
    let before = old.iter().zip(new).take_while(same).count();
    let room = old.len().min(new.len()) - before;
    let after = old
        .iter()
        .rev()
        .zip(new.iter().rev())
        .take_while(same)
        .count()
        .min(room);
    let unchanged = old.len() == new.len() && before == old.len();
    let moved = |span: Span| {
        let (start, end) = (span.start as usize, span.end as usize);
        if unchanged || end < before {
            Some(span)
        } else if start + usize::from(start < end) > old.len() - after {
            Some(Span::new(start + new.len() - old.len(), end + new.len() - old.len()))
        } else {
            None
        }
    };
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
