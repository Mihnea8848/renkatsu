// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A story in a process of its own. The player runs it
//! (`renkatsu-player --host`) and the studio shows it, so each run starts
//! with a fresh Python and a script that crashes takes down only its own
//! process. They talk in JSON, one message a line: the host writes
//! [`Message`]s to its output and reads [`Reply`]s from its input. It
//! reads a reply only after an event that waits for one
//! ([`Event::Interact`], [`Event::Saved`]).

use std::io::{self, BufRead, BufReader, Write};
use std::path::Path;
use std::process::{Child, ChildStdin, Stdio};
use std::sync::mpsc::{channel, Receiver};
use std::time::{Duration, Instant};

use serde::{Deserialize, Serialize};

use crate::runtime::{Event, Reply, Story};

/// What the host sends.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub enum Message {
    Event(Event),
    /// The story could not start, or the host stopped: why.
    Error(String),
    /// A line the script printed, or Python's own words. The host's
    /// standard error brings these, not the link.
    Printed(String),
}

/// Writes `message` as a line, and sends it at once.
pub fn send(output: &mut impl Write, message: &Message) -> io::Result<()> {
    serde_json::to_writer(&mut *output, message)?;
    output.write_all(b"\n")?;
    output.flush()
}

/// Runs `story` for a host on the other end of `input` and `output`, until
/// it ends or the other end closes.
pub fn serve(story: &Story, input: impl BufRead, mut output: impl Write) -> io::Result<()> {
    let mut lines = input.lines();
    while let Some(event) = story.next_event() {
        let waits = matches!(event, Event::Interact { .. } | Event::Saved(_) | Event::Frame(_));
        let over = matches!(event, Event::Ended { .. } | Event::Failed { .. });
        send(&mut output, &Message::Event(event))?;
        if over {
            break;
        }
        // What it hears comes before the reply itself.
        let mut more = waits;
        while more {
            let reply = match lines.next() {
                Some(line) => {
                    serde_json::from_str(&line?).map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e))?
                }
                // The studio is gone.
                None => Reply::Stop,
            };
            more = matches!(reply, Reply::Heard(_) | Reply::Time(_));
            story.reply(reply);
        }
    }
    Ok(())
}

/// A story another process runs, seen from the host that shows it.
pub struct RemoteStory {
    child: Child,
    input: Option<ChildStdin>,
    messages: Receiver<Message>,
}

impl RemoteStory {
    /// Starts `command`, which runs [`serve`] on its standard input and
    /// output.
    pub fn start(mut command: std::process::Command) -> io::Result<RemoteStory> {
        command
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped());
        let mut child = command.spawn()?;
        let input = child.stdin.take();
        let output = child.stdout.take().expect("the output was piped");
        let errors = child.stderr.take().expect("the errors were piped");
        let (sender, messages) = channel();
        let prints = sender.clone();
        std::thread::Builder::new().name("story prints".into()).spawn(move || {
            for line in BufReader::new(errors).split(b'\n') {
                let Ok(line) = line else { break };
                let line = String::from_utf8_lossy(&line).trim_end().to_owned();
                if prints.send(Message::Printed(line)).is_err() {
                    break;
                }
            }
        })?;
        std::thread::Builder::new().name("story link".into()).spawn(move || {
            let mut over = false;
            for line in BufReader::new(output).lines() {
                let Ok(line) = line else { break };
                let message = serde_json::from_str::<Message>(&line)
                    .unwrap_or_else(|e| Message::Error(format!("The story process sent something unreadable: {e}")));
                over = matches!(
                    message,
                    Message::Error(_) | Message::Event(Event::Ended { .. } | Event::Failed { .. })
                );
                if sender.send(message).is_err() || over {
                    break;
                }
            }
            if !over {
                let _ = sender.send(Message::Error("The story process stopped.".into()));
            }
        })?;
        Ok(RemoteStory { child, input, messages })
    }

    /// The next message, waiting for it. None once the story is over and
    /// its process has stopped.
    pub fn next_message(&self) -> Option<Message> {
        self.messages.recv().ok()
    }

    /// The next message if one came, without waiting.
    pub fn try_message(&self) -> Option<Message> {
        self.messages.try_recv().ok()
    }

    pub fn reply(&mut self, reply: &Reply) {
        if let Some(input) = self.input.as_mut() {
            let sent = serde_json::to_writer(&mut *input, reply)
                .map_err(io::Error::from)
                .and_then(|()| input.write_all(b"\n"))
                .and_then(|()| input.flush());
            if sent.is_err() {
                self.input = None;
            }
        }
    }
}

impl Drop for RemoteStory {
    /// Stops the story, giving it a moment to keep `persistent`.
    fn drop(&mut self) {
        self.reply(&Reply::Stop);
        self.input = None;
        let until = Instant::now() + Duration::from_secs(2);
        while Instant::now() < until {
            if !matches!(self.child.try_wait(), Ok(None)) {
                return;
            }
            std::thread::sleep(Duration::from_millis(20));
        }
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

/// Whether a project has any story file, without reading them.
pub fn has_story(project: &Path) -> bool {
    fn any(dir: &Path) -> bool {
        std::fs::read_dir(dir).into_iter().flatten().flatten().any(|entry| {
            let path = entry.path();
            if path.is_dir() {
                any(&path)
            } else {
                path.extension().is_some_and(|e| e.eq_ignore_ascii_case("rks"))
            }
        })
    }
    any(&project.join("Story"))
}

/// A project's story files: every `.rks` under `Story/`, by its name in
/// the project (`Story/sumire/events.rks`), in name order.
/// After them the Python files that add statements, if there is a story.
pub fn project_sources(project: &Path) -> io::Result<Vec<(String, String)>> {
    fn walk(dir: &Path, name: &str, out: &mut Vec<(String, String)>) -> io::Result<()> {
        for entry in std::fs::read_dir(dir)? {
            let entry = entry?;
            let file = entry.file_name().to_string_lossy().into_owned();
            let path = entry.path();
            let named = format!("{name}/{file}");
            if entry.file_type()?.is_dir() {
                walk(&path, &named, out)?;
            } else if path.extension().is_some_and(|e| e.eq_ignore_ascii_case("rks")) {
                out.push((named, std::fs::read_to_string(&path)?));
            }
        }
        Ok(())
    }
    let mut out = Vec::new();
    let story = project.join("Story");
    if story.is_dir() {
        walk(&story, "Story", &mut out)?;
    }
    out.sort();
    if !out.is_empty() {
        out.extend(own_statement_files(project));
    }
    Ok(out)
}

/// The project's Python files that add statements to the script language, by
/// name in the project, with their text.
pub fn own_statement_files(project: &Path) -> Vec<(String, String)> {
    let mut files = python_files(project);
    files.retain(|(_, text)| text.contains(crate::own::REGISTER));
    files
}

/// The project's own Python files, by name in the project, with their text.
pub fn python_files(project: &Path) -> Vec<(String, String)> {
    fn walk(dir: &Path, name: &str, out: &mut Vec<(String, String)>) {
        for entry in std::fs::read_dir(dir).into_iter().flatten().flatten() {
            let named = format!("{name}/{}", entry.file_name().to_string_lossy());
            let path = entry.path();
            if entry.file_type().is_ok_and(|t| t.is_dir()) {
                // Packages from elsewhere, as python/_rk_modules.py has it.
                if named != "Scripts/python-packages" {
                    walk(&path, &named, out);
                }
            } else if named.ends_with(".py") {
                out.push((named, std::fs::read_to_string(&path).unwrap_or_default()));
            }
        }
    }
    let mut out = Vec::new();
    for folder in ["Scripts", "Story"] {
        walk(&project.join(folder), folder, &mut out);
    }
    out.sort();
    out
}
