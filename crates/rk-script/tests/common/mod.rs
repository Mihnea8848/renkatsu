// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A project on the disk, played with nobody to answer.

#![allow(dead_code)]

use std::path::{Path, PathBuf};
use std::sync::{Arc, Mutex, MutexGuard};

use rk_script::{Event, Interaction, PyFailure, Registry, Reply, Script, Story, StoryOptions, Trusted};

/// Python's modules belong to the whole process, and a game has it alone.
static ALONE: Mutex<()> = Mutex::new(());

pub fn alone() -> MutexGuard<'static, ()> {
    ALONE.lock().unwrap_or_else(|e| e.into_inner())
}

/// A project folder that goes when the test is over.
pub struct Project(pub PathBuf);

impl Project {
    pub fn new(name: &str, files: &[(&str, &str)]) -> Project {
        let root = std::env::temp_dir().join(format!("renkatsu-modules-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&root);
        let project = Project(root);
        files.iter().for_each(|(file, text)| project.write(file, text));
        project
    }

    pub fn write(&self, file: &str, text: &str) {
        let path = self.0.join(file);
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        std::fs::write(path, text).unwrap();
    }

    pub fn script(&self, text: &str) -> Arc<Script> {
        let mut files = vec![("Story/script.rks".to_owned(), text.to_owned())];
        files.extend(rk_script::remote::own_statement_files(&self.0));
        let script = load(files);
        assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
        Arc::new(script)
    }

    pub fn play(&self, story: &str, replies: &[Reply]) -> Played {
        play(Story::start(self.script(story), &trusted(), options(&self.0)), replies)
    }

    pub fn load(&self, story: &str, save: &[u8]) -> Result<Played, String> {
        Story::load(self.script(story), save, &trusted(), options(&self.0)).map(|s| play(s, &[]))
    }
}

impl Drop for Project {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

/// Reads a story whose text box goes with its line, so that nothing but what
/// the story says is waited for.
pub fn load<N: Into<String>, S: Into<String>>(files: impl IntoIterator<Item = (N, S)>) -> Script {
    let files = files.into_iter().map(|(n, s)| (n.into(), s.into()));
    let hide = (
        "~box.rks".to_owned(),
        "init -1 python:\n    config.window = 'hide'\n".to_owned(),
    );
    Script::load(files.chain([hide]), &Registry::renkatsu())
}

pub fn trusted() -> Trusted {
    Trusted::assume("tests")
}

pub fn options(root: &Path) -> StoryOptions {
    StoryOptions {
        root: Some(root.to_owned()),
        ..Default::default()
    }
}

#[derive(Default)]
pub struct Played {
    pub lines: Vec<String>,
    /// The scene at each line.
    pub stages: Vec<rk_script::Stage>,
    pub saves: Vec<Result<Vec<u8>, String>>,
    pub failure: Option<PyFailure>,
}

pub fn play(story: Story, replies: &[Reply]) -> Played {
    let mut replies = replies.iter().cloned();
    let mut out = Played::default();
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { interaction, stage, .. } => {
                if let Interaction::Say { what, .. } = interaction {
                    out.lines.push(what);
                    out.stages.push(*stage);
                }
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Saved(save) => {
                out.saves.push(save.map_err(|e| e.to_string()));
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Failed { error, .. } => out.failure = Some(error),
            _ => {}
        }
    }
    out
}
