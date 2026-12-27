// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What a game that plays has to do with the scripts: the line it is at,
//! which the panel follows, and the error that stopped it. Also the
//! mistakes in the scripts' Python, which the player's process finds
//! without playing.

use std::collections::btree_map::Entry;
use std::collections::{BTreeMap, HashMap};
use std::io::Write;
use std::process::Stdio;
use std::sync::{Arc, Mutex};

use anyhow::{Context, Result};
use rk_script::{index, mistakes, Code, Diagnostic, Names, Piece, Position, PyFailure, Registry, Script, Slip};

use super::problems::{self, Mark};
use super::{plain, Story};
use crate::game::Begin;
use crate::project::Project;

/// The game that plays, or the last one.
#[derive(Default)]
pub struct Playing {
    /// The scripts as it reads them.
    texts: BTreeMap<String, String>,
    /// The script and the line, counted from 1, it waits at.
    pub place: Option<(String, u32)>,
    /// How often that changed.
    pub turns: usize,
    /// It moved on since the panel was drawn.
    pub moved: bool,
    /// It started since the panel was drawn.
    pub began: bool,
    /// What stopped it, at its place in `texts`.
    pub broke: Option<Diagnostic>,
    /// Where it has the places on maps.
    pub positions: BTreeMap<String, Option<Position>>,
    /// The same as it came, for the studio that opened this window.
    pub failure: Option<PyFailure>,
}

impl Playing {
    /// The line of a script it is at, counted from 0, on the script's text
    /// as it is now. None within the inner option where that was changed.
    pub fn line(&self, rel: &str, text: &str) -> Option<Option<usize>> {
        let (_, line) = self.place.as_ref().filter(|(file, _)| file == rel)?;
        let played = self.texts.get(rel)?;
        Some(problems::line_now(played, *line, text))
    }

    /// What stopped the game, on a script's text as it is now.
    pub fn mark(&self, rel: &str, text: &str) -> Option<Mark> {
        let d = self.broke.as_ref().filter(|d| *d.file == *rel)?;
        problems::marks(std::slice::from_ref(d), self.texts.get(rel)?, text).pop()
    }
}

impl Story {
    /// The line being written, to play from.
    pub fn begin_here(&self) -> Option<Begin> {
        let file = self.open.as_ref().filter(|rel| !rk_script::is_python(rel))?;
        let shown = self.files.get(file)?;
        Some(Begin::Line {
            file: file.clone(),
            line: shown.line as u32 + 1,
            text: shown.text.lines().nth(shown.line).unwrap_or_default().to_owned(),
        })
    }

    /// A game starts with these scripts and Python files.
    pub fn begins(&mut self, script: &Script, python: Vec<(String, String)>) {
        let texts = script.files.iter();
        let texts = texts.map(|f| (f.name.to_string(), f.source.to_string()));
        let python = python.into_iter().map(|(rel, text)| (rel, plain(text).0));
        self.playing = Playing {
            texts: texts.chain(python).collect(),
            turns: self.playing.turns + 1,
            began: true,
            positions: script.positions(),
            ..Default::default()
        };
        self.checks += 1;
    }

    /// The game waits at a line of a script, or at none, as in its main
    /// menu.
    pub fn plays_at(&mut self, place: Option<(String, u32)>) {
        if self.playing.place != place {
            self.playing.place = place;
            self.playing.turns += 1;
            self.playing.moved = true;
        }
    }

    /// Where the places on maps are in the scripts as they are now; None
    /// while they are read.
    pub fn positions(&self) -> Option<&BTreeMap<String, Option<Position>>> {
        let known = !self.stale && self.checking.is_none();
        known.then_some(&self.checked.positions)
    }

    /// Writes where a place is into its line, or takes it away, and shows
    /// the line. Gives what was there.
    pub fn place_at(
        &mut self,
        ctx: &egui::Context,
        project: &Project,
        name: &str,
        at: Option<&str>,
    ) -> Result<Option<String>> {
        let mut texts = self.texts();
        for rel in super::scripts(project) {
            if let Entry::Vacant(entry) = texts.entry(rel) {
                let path = project.root.join(entry.key());
                let text = std::fs::read_to_string(&path).with_context(|| format!("reading {}", path.display()))?;
                entry.insert(plain(text).0);
            }
        }
        texts.retain(|rel, _| !rk_script::is_python(rel));
        let script = Script::load(texts.iter().map(|(rel, t)| (rel.clone(), t)), &Registry::renkatsu());
        let (edit, had) = script.place_at(name, at).context("the scripts have no such place")?;
        let rel = &*edit.file;
        self.change(ctx, project, rel, edit.apply(&texts[rel]))?;
        self.stale = true;
        if self.open.as_deref() == Some(rel) {
            if let Some(file) = self.files.get_mut(rel) {
                let start = file.text[..edit.span.start as usize].chars().count();
                file.show(start, start);
            }
        }
        Ok(had)
    }

    /// An error stopped the game. Gives where it is, if in a script.
    pub fn breaks(&mut self, error: &PyFailure) -> Option<(String, u32)> {
        let text = self.playing.texts.get(&error.file).filter(|_| error.line > 0)?;
        let all = || self.playing.texts.iter().map(|(rel, t)| (rel.as_str(), t.as_str()));
        let names = Names::read(all(), &self.registry);
        let given = index(all(), &names, &self.registry);
        let names = given.iter().map(|g| g.name.as_str());
        self.playing.broke = Some(mistakes::failure(error, text, names));
        self.checks += 1;
        Some((error.file.clone(), error.line))
    }

    /// Forgets what stopped the game once its line was changed.
    pub(super) fn mended(&mut self) {
        let Some(rel) = self.playing.broke.as_ref().map(|d| d.file.to_string()) else {
            return;
        };
        let text = self.files.get(&rel).map(|f| &f.text);
        let text = text.or_else(|| self.checked.texts.get(&rel));
        if text.is_none_or(|text| self.playing.mark(&rel, text).is_none()) {
            self.playing.broke = None;
        }
    }
}

/// What Python found in the code it read so far.
#[derive(Clone, Default)]
pub struct Python(Arc<Mutex<HashMap<Code, Option<Slip>>>>);

impl Python {
    /// The mistakes known in a script's Python and in Python `files`, and
    /// the code not read yet.
    pub fn known(&self, script: &Script, files: &[(String, String)]) -> (Vec<Diagnostic>, Vec<Code>) {
        let mut read = self.0.lock().unwrap_or_else(|e| e.into_inner());
        let (mut found, mut new) = (Vec::new(), Vec::new());
        let mut used = HashMap::new();
        let own = script.python().into_iter().map(|piece| (None, piece));
        let files = files.iter().map(|(rel, text)| (Some(rel), Piece::file(text)));
        for (rel, piece) in own.chain(files) {
            match read.remove(&piece.code) {
                Some(slip) => {
                    used.insert(piece.code.clone(), slip);
                }
                None if used.contains_key(&piece.code) => {}
                None => {
                    new.push(piece.code);
                    continue;
                }
            }
            if let Some(Some(slip)) = used.get(&piece.code) {
                found.push(match rel {
                    Some(rel) => piece.slip(rel, slip),
                    None => script.slip(&piece, slip),
                });
            }
        }
        *read = used;
        new.sort();
        new.dedup();
        (found, new)
    }

    /// Has Python read some code. Where that can not be done, nothing is
    /// known of it.
    pub fn read(&self, codes: Vec<Code>) {
        if codes.is_empty() {
            return;
        }
        match ask(&codes) {
            Ok(slips) => {
                let mut read = self.0.lock().unwrap_or_else(|e| e.into_inner());
                read.extend(codes.into_iter().zip(slips));
            }
            Err(e) => eprintln!("The scripts' Python was not checked: {e:#}"),
        }
    }

    /// All the mistakes in a script's Python and in Python `files`.
    pub fn all(&self, script: &Script, files: &[(String, String)]) -> Vec<Diagnostic> {
        let (found, new) = self.known(script, files);
        if new.is_empty() {
            return found;
        }
        self.read(new);
        self.known(script, files).0
    }
}

fn ask(codes: &[Code]) -> anyhow::Result<Vec<Option<Slip>>> {
    let program = crate::player::program();
    // The tests have no player beside them.
    if !program.is_file() {
        return Ok(Vec::new());
    }
    let mut command = crate::player::quiet(&program);
    command
        .arg(crate::player::READ_PYTHON)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped());
    let mut child = command.stderr(Stdio::null()).spawn()?;
    // It reads everything before it answers.
    if let Some(mut input) = child.stdin.take() {
        input.write_all(&serde_json::to_vec(codes)?)?;
    }
    let out = child.wait_with_output()?;
    Ok(serde_json::from_slice(&out.stdout)?)
}
