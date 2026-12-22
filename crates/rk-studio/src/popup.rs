// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The game in a window of its own, beside the studio: the player
//! (`crate::window`), a process of its own, as the finished game is.
//!
//! The studio writes a word a line to its standard input, `pause` or
//! `resume`, and closes that to end it. The window sends back what belongs
//! in the Console: a level, a space and the text.

use std::io::{BufRead, BufReader, Write};
use std::path::PathBuf;
use std::process::{Child, ChildStdin, Stdio};
use std::sync::atomic::{AtomicU32, Ordering};
use std::sync::mpsc::{channel, Receiver, TryRecvError};
use std::time::{Duration, Instant};

use crate::game::Entry;
use crate::state::State;

/// The word that holds the game, and the one that lets it go on.
pub const PAUSE: &str = "pause";
pub const RESUME: &str = "resume";

/// The game's window, while it is open.
pub struct Popup {
    child: Child,
    input: Option<ChildStdin>,
    lines: Receiver<String>,
    /// The project it plays.
    root: PathBuf,
    /// The open scene as it was at the start, and a save to go on from.
    files: PathBuf,
    /// How it was started, to start it over.
    pub here: bool,
    pub once: bool,
    pub size: Option<[u32; 2]>,
    pub paused: bool,
    /// It told of an error.
    failed: bool,
}

/// A line for the Console, as the window sends it.
pub fn line(level: usize, text: &str) -> String {
    text.lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| format!("{level} {l}\n"))
        .collect()
}

/// Reads such a line. Anything else is taken as information.
fn read(line: &str) -> (usize, &str) {
    match line.split_once(' ') {
        Some((level @ ("0" | "1" | "2"), text)) => (level.parse().unwrap_or_default(), text),
        _ => (0, line),
    }
}

/// Opens the project's game in a window, in place of one that is open.
/// `size` is the size it has in pixels, none for the project's own.
pub fn open(st: &mut State, entry: Entry, once: bool, size: Option<[u32; 2]>) {
    st.popup = None;
    match start(st, &entry, once, size) {
        Ok(popup) => st.popup = Some(popup),
        Err(e) => crate::game::fail(st, &format!("The game's window could not be opened: {e:#}")),
    }
}

fn start(st: &State, entry: &Entry, once: bool, size: Option<[u32; 2]>) -> anyhow::Result<Popup> {
    static NUMBER: AtomicU32 = AtomicU32::new(0);
    let number = NUMBER.fetch_add(1, Ordering::Relaxed);
    let files = std::env::temp_dir().join(format!("renkatsu-game-{}-{number}", std::process::id()));
    std::fs::create_dir_all(&files)?;
    let mut command = crate::player::command(&st.project.root);
    command.arg("--studio");
    // The scene that is open, with the changes not saved yet.
    if !st.project.file.scene.is_empty() {
        let copy = files.join("Scene").with_extension(crate::project::SCENE_EXTENSION);
        st.project.write_scene(&copy, st.doc.scene())?;
        command.arg("--scene").arg(&st.project.file.scene);
        command.arg("--scene-copy").arg(&copy);
    }
    match entry {
        Entry::Start => {}
        Entry::MainMenu => {
            command.args(["--menu", "--again"]);
        }
        Entry::Label(label) => {
            command.arg("--from").arg(label);
        }
        Entry::Save(save) => {
            let file = files.join("Game.rksave");
            std::fs::copy(save, &file)?;
            command.arg("--load").arg(&file);
        }
    }
    if once {
        command.arg("--trust-once");
    }
    if let Some([w, h]) = size {
        command.arg("--size").arg(format!("{w}x{h}"));
    }
    if let Some(folder) = &st.saves_in {
        command.arg("--saves").arg(folder);
    }
    command
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::inherit());
    let mut child = command.spawn()?;
    let input = child.stdin.take();
    let output = child.stdout.take().expect("the output was piped");
    let (sender, lines) = channel();
    let ctx = st.jobs.wake.clone();
    std::thread::Builder::new().name("game window".into()).spawn(move || {
        for line in BufReader::new(output).split(b'\n') {
            let Ok(line) = line else { break };
            let line = String::from_utf8_lossy(&line).trim_end().to_owned();
            if sender.send(line).is_err() {
                break;
            }
            ctx.iter().for_each(egui::Context::request_repaint);
        }
        // Before the window's end is told, which is the last thing seen.
        drop(sender);
        ctx.iter().for_each(egui::Context::request_repaint);
    })?;
    Ok(Popup {
        child,
        input,
        lines,
        root: st.project.root.clone(),
        files,
        here: matches!(entry, Entry::Label(_)),
        once,
        size,
        paused: false,
        failed: false,
    })
}

impl Popup {
    /// Holds the game's time, or lets it go on.
    pub fn pause(&mut self) {
        self.paused = !self.paused;
        let word = if self.paused { PAUSE } else { RESUME };
        if let Some(input) = self.input.as_mut() {
            // One that closes hears nothing more.
            let _ = writeln!(input, "{word}").and_then(|()| input.flush());
        }
    }
}

impl Drop for Popup {
    /// Closes the window. It gets a moment to keep what the player did.
    fn drop(&mut self) {
        self.input = None;
        let until = Instant::now() + Duration::from_secs(3);
        while matches!(self.child.try_wait(), Ok(None)) {
            if Instant::now() > until {
                let _ = self.child.kill();
                let _ = self.child.wait();
                break;
            }
            std::thread::sleep(Duration::from_millis(10));
        }
        let _ = std::fs::remove_dir_all(&self.files);
    }
}

/// Closes the game's window, waiting for it only with `wait`.
pub fn close(st: &mut State, wait: bool) {
    let popup = st.popup.take();
    if !wait {
        std::thread::spawn(move || drop(popup));
    }
}

/// Takes in what the window told since the last frame, and that it closed.
pub fn frame(st: &mut State) {
    let Some(mut popup) = st.popup.take() else { return };
    if popup.root != st.project.root {
        st.popup = Some(popup);
        return close(st, false);
    }
    loop {
        match popup.lines.try_recv() {
            Ok(line) => match read(&line) {
                (0, text) => st.log.info(text),
                (1, text) => st.log.warn(text),
                (_, text) => {
                    popup.failed = true;
                    st.log.error(text);
                }
            },
            Err(TryRecvError::Empty) => break,
            Err(TryRecvError::Disconnected) => {
                st.console_asked |= popup.failed && !st.console_open;
                st.popup = Some(popup);
                return close(st, false);
            }
        }
    }
    st.popup = Some(popup);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_line_keeps_its_level_and_one_from_elsewhere_is_information() {
        let sent = line(2, "It broke.\n\n  line 3");
        let read: Vec<_> = sent.lines().map(read).collect();
        assert_eq!(read, [(2, "It broke."), (2, "  line 3")]);
        assert_eq!(super::read("4 apples"), (0, "4 apples"));
        assert_eq!(super::read("hello"), (0, "hello"));
    }
}
