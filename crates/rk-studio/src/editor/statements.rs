// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the project's own code says of the statements it adds to the
//! script language. Only that code knows how such a line is written, so
//! the player's process runs it, for a project the user trusts. Code is
//! run as it was last saved, never while it is being written.

use std::collections::BTreeMap;
use std::hash::{DefaultHasher, Hash, Hasher};
use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::process::Stdio;
use std::sync::mpsc::{channel, Receiver, TryRecvError};
use std::time::{Duration, Instant, SystemTime};

use rk_script::own::early_code;
use rk_script::{Diagnostic, Gives, Key, OwnProblem, OwnRead, Script, Span, TrustList};
use serde::{Deserialize, Serialize};

use super::problems::{line_now, move_span, Checked};
use crate::project::Project;

/// How long the project's code may take.
const LONGEST: Duration = Duration::from_secs(10);

/// What the player's process is asked to read.
#[derive(Clone, Serialize, Deserialize)]
pub struct Ask {
    pub project: PathBuf,
    /// The scripts, and the Python files that add statements.
    pub files: Vec<(String, String)>,
    /// Nothing is unsaved, so the code for init time may run too.
    pub lint: bool,
    /// What the code that runs is told by.
    code: u64,
    /// Where the first statement is added, for a problem with all of them.
    first: OwnProblem,
}

impl Ask {
    /// What to ask about the scripts, if their statements can be read.
    /// `saved` are the texts on the disk of the files that were changed.
    pub fn new(
        project: &Project,
        script: &Script,
        texts: &BTreeMap<String, String>,
        saved: &BTreeMap<String, String>,
    ) -> Option<Ask> {
        let first = script.own.first()?;
        // What adds the statements is run before the scripts are read.
        let adds = |rel: &str, text: &str| match rk_script::is_python(rel) {
            true if text.contains("register_statement") => text.to_owned(),
            true => String::new(),
            false => early_code(rel, text),
        };
        let same = |(rel, old): (&String, &String)| {
            let new = texts.get(rel).map_or("", String::as_str);
            adds(rel, old) == adds(rel, new)
        };
        if !script.diagnostics.is_empty() || !saved.iter().all(same) {
            return None;
        }
        let lint = saved.is_empty();
        let mut code = DefaultHasher::new();
        lint.hash(&mut code);
        for (rel, text) in texts {
            // At init time any of it may run.
            if lint {
                text.hash(&mut code);
            } else {
                adds(rel, text).hash(&mut code);
            }
        }
        let files = texts
            .iter()
            .filter(|(rel, text)| !rk_script::is_python(rel) || !adds(rel, text).is_empty());
        let files = files.map(|(rel, text)| (rel.clone(), text.clone()));
        Some(Ask {
            project: project.root.clone(),
            files: files.collect(),
            lint,
            code: code.finish(),
            first: OwnProblem {
                file: first.file.to_string(),
                line: first.line,
                start: first.span.start as usize,
                end: first.span.end as usize,
                message: String::new(),
                warning: true,
            },
        })
    }

    fn texts(self) -> BTreeMap<String, String> {
        self.files.into_iter().collect()
    }
}

/// Whether the project's code may run.
pub fn trusted(root: &Path) -> bool {
    let list = crate::player::trust_file().and_then(|file| TrustList::load(file).ok());
    list.is_some_and(|list| list.check(root).is_some())
}

/// What came back.
enum Answer {
    Read(OwnRead),
    Slow,
    /// The player is not there, or it failed.
    Nothing,
}

/// What was read, of these texts.
#[derive(Default)]
struct Held<T> {
    texts: BTreeMap<String, String>,
    found: T,
}

#[derive(Default)]
pub struct Statements {
    read: Held<OwnRead>,
    /// What the last run of `lint` functions told. It stays while the
    /// scripts have unsaved changes.
    lint: Held<Vec<OwnProblem>>,
    next: Option<Ask>,
    running: Option<(Ask, Receiver<Answer>)>,
    /// The code that took too long, which is not run again.
    slow: Option<u64>,
}

impl Statements {
    /// The scripts were checked: what there is to ask about them.
    pub fn ask(&mut self, ask: Option<Ask>) {
        self.next = ask.filter(|a| self.slow != Some(a.code));
    }

    /// Asks and waits.
    pub fn wait(&mut self) {
        if let Some(ask) = self.next.take() {
            let answer = answer(&ask);
            self.take(ask, answer);
        }
    }

    /// Asks in the background. True once there is something new.
    pub fn poll(&mut self, ctx: &egui::Context) -> bool {
        let mut new = false;
        if let Some((ask, answered)) = self.running.take() {
            match answered.try_recv() {
                Ok(answer) => {
                    self.take(ask, answer);
                    new = true;
                }
                Err(TryRecvError::Empty) => self.running = Some((ask, answered)),
                Err(TryRecvError::Disconnected) => {}
            }
        }
        if self.running.is_none() {
            if let Some(ask) = self.next.take() {
                let (send, receive) = channel();
                let asked = ask.clone();
                std::thread::spawn(move || drop(send.send(answer(&asked))));
                self.running = Some((ask, receive));
            }
        }
        if self.running.is_some() {
            ctx.request_repaint_after(Duration::from_millis(50));
        }
        new
    }

    fn take(&mut self, ask: Ask, answer: Answer) {
        let mut found = match answer {
            Answer::Read(found) => found,
            Answer::Nothing => return,
            Answer::Slow => {
                self.slow = Some(ask.code);
                let mut told = ask.first.clone();
                told.message = format!(
                    "The project's code ran for more than {} seconds, so its statements are not checked.",
                    LONGEST.as_secs()
                );
                OwnRead {
                    problems: vec![told],
                    ..Default::default()
                }
            }
        };
        let lint = ask.lint;
        let texts = ask.texts();
        if lint {
            let (warnings, problems) = found.problems.into_iter().partition(|p| p.warning);
            found.problems = problems;
            self.lint = Held {
                texts: texts.clone(),
                found: warnings,
            };
        }
        self.read = Held { texts, found };
    }

    /// Puts what is known on the scripts as they were checked last.
    pub fn put(&self, checked: &mut Checked) {
        checked.own.clear();
        checked.given.truncate(checked.written);
        if checked.registry.own().is_empty() {
            return;
        }
        let mut own: Vec<Diagnostic> = Vec::new();
        for (texts, p) in (self.read.found.problems.iter().map(|p| (&self.read.texts, p)))
            .chain(self.lint.found.iter().map(|p| (&self.lint.texts, p)))
        {
            let mut d = p.diagnostic();
            if let Some(now) = checked.texts.get(&p.file) {
                // A Python file that adds none was not sent.
                let python = rk_script::is_python(&p.file).then_some(now);
                let Some(before) = texts.get(&p.file).or(python) else {
                    continue;
                };
                let Some(span) = move_span(before, now)(d.span) else {
                    continue;
                };
                d.span = span;
                d.line = now[..span.start as usize].matches('\n').count() as u32 + 1;
            }
            let there = checked.problems.get(&p.file).into_iter().flatten().chain(&own);
            let told = |o: &Diagnostic| o.file == d.file && o.line == d.line && !o.warning;
            if !{ there }.any(told) {
                own.push(d);
            }
        }
        let read = &self.read.found;
        for (name, file, line) in &read.labels {
            let (Some(now), Some(before)) = (checked.texts.get(file), self.read.texts.get(file)) else {
                continue;
            };
            // One in a block of script is found as it is written.
            if checked
                .given
                .iter()
                .any(|g| g.gives == Gives::Label && g.key.name == *name)
            {
                continue;
            }
            let Some(line) = line_now(before, *line, now) else {
                continue;
            };
            let start: usize = now.split_inclusive('\n').take(line).map(str::len).sum();
            let code = now[start..].lines().next().unwrap_or_default();
            let from = start + code.len() - code.trim_start().len();
            let key = Key::label(name);
            let uses = checked.names.uses(&key).count();
            checked.given.push(rk_script::Given {
                gives: Gives::Label,
                name: name.clone(),
                file: file.clone(),
                line: line as u32 + 1,
                span: Span::new(from, start + code.trim_end().len()),
                key,
                code: code.trim().to_owned(),
                about: String::new(),
                uses,
            });
        }
        // A label that no statement makes either. While the scripts are
        // written, one that is new may still be read.
        if read.whole && texts_match(&self.read.texts, &checked.texts) {
            let made = |name: &str| read.labels.iter().any(|l| l.0 == name);
            let missing = checked.unsure.iter().filter(|(name, _)| !made(name));
            own.extend(missing.map(|(_, d)| d.clone()));
        }
        checked.own = own;
    }
}

fn texts_match(read: &BTreeMap<String, String>, now: &BTreeMap<String, String>) -> bool {
    let sent = |rel: &str| read.contains_key(rel) || !rk_script::is_python(rel);
    now.iter()
        .filter(|(rel, _)| sent(rel))
        .all(|(rel, text)| read.get(rel) == Some(text))
}

fn answer(ask: &Ask) -> Answer {
    match run(ask) {
        Ok(answer) => answer,
        Err(e) => {
            eprintln!("The project's statements were not checked: {e:#}");
            Answer::Nothing
        }
    }
}

fn run(ask: &Ask) -> anyhow::Result<Answer> {
    let program = crate::player::program();
    // The tests have no player beside them.
    if !program.is_file() {
        return Ok(Answer::Nothing);
    }
    let mut child = crate::player::quiet(&program)
        .arg(crate::player::READ_STATEMENTS)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()?;
    // It reads everything before it runs anything.
    if let Some(mut input) = child.stdin.take() {
        input.write_all(&serde_json::to_vec(ask)?)?;
    }
    let mut output = child.stdout.take();
    let out = std::thread::spawn(move || {
        let mut out = Vec::new();
        output.as_mut().map(|o| o.read_to_end(&mut out));
        out
    });
    let began = Instant::now();
    while child.try_wait()?.is_none() {
        if began.elapsed() > LONGEST {
            child.kill()?;
            child.wait()?;
            return Ok(Answer::Slow);
        }
        std::thread::sleep(Duration::from_millis(5));
    }
    let out = out.join().unwrap_or_default();
    Ok(Answer::Read(serde_json::from_slice(&out)?))
}

/// Tells one state of the project's Python files from another: they may be
/// written with another program.
pub fn stamp(project: &Project) -> u64 {
    fn walk(dir: &Path, out: &mut Vec<(PathBuf, Option<SystemTime>)>) {
        for entry in std::fs::read_dir(dir).into_iter().flatten().flatten() {
            let path = entry.path();
            if path.is_dir() {
                if entry.file_name() != "python-packages" && entry.file_name() != "__pycache__" {
                    walk(&path, out);
                }
            } else if path.extension().is_some_and(|e| e == "py") {
                out.push((path, entry.metadata().and_then(|m| m.modified()).ok()));
            }
        }
    }
    let mut files = Vec::new();
    for folder in ["Scripts", "Story"] {
        walk(&project.root.join(folder), &mut files);
    }
    files.sort();
    let mut h = DefaultHasher::new();
    files.hash(&mut h);
    h.finish()
}

#[cfg(test)]
mod tests {
    use rk_script::Registry;

    use super::super::playing::Python;
    use super::super::problems::Found;
    use super::*;

    const CODE: &str = "import renpy\nrenpy.register_statement('quest', parse=read, label=name, lint=check)\n";
    const STORY: &str = "label start:\n    quest one\n    quest two\n    jump quest_two\n    jump gone\n";

    fn project(name: &str) -> Project {
        let root = std::env::temp_dir().join(format!("renkatsu-statements-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&root);
        for (file, text) in [("Story/a.rks", STORY), ("Scripts/quests.py", CODE)] {
            let path = root.join(file);
            std::fs::create_dir_all(path.parent().unwrap()).unwrap();
            std::fs::write(path, text).unwrap();
        }
        Project {
            root,
            ..Project::none()
        }
    }

    /// The scripts checked, with this text in the editor.
    fn check(project: &Project, text: &str) -> Checked {
        let open = BTreeMap::from([("Story/a.rks".to_owned(), text.to_owned())]);
        let mut found = None;
        Checked::read(project, open, &Registry::renkatsu(), &Python::default(), |f| {
            if let Found::All(checked) = f {
                found = Some(*checked);
            }
        });
        found.unwrap()
    }

    fn ask(project: &Project, story: &str, saved: &str) -> Option<Ask> {
        let python = ("Scripts/quests.py".to_owned(), CODE.to_owned());
        let texts = BTreeMap::from([python, ("Story/a.rks".to_owned(), story.to_owned())]);
        let script = Script::load(&texts, &Registry::renkatsu());
        let changed = [("Story/a.rks".to_owned(), saved.to_owned())];
        let changed = changed.into_iter().filter(|_| story != saved).collect();
        Ask::new(project, &script, &texts, &changed)
    }

    fn problem(line: u32, word: &str, warning: bool) -> OwnProblem {
        let start = STORY.find(word).unwrap();
        OwnProblem {
            file: "Story/a.rks".into(),
            line,
            start,
            end: start + word.len(),
            message: format!("about {word}"),
            warning,
        }
    }

    fn told(checked: &Checked) -> Vec<(u32, &str)> {
        checked.own.iter().map(|d| (d.line, d.message.as_str())).collect()
    }

    #[test]
    fn what_the_code_tells_stays_at_its_lines() {
        let project = project("tells");
        let mut statements = Statements::default();
        let mut checked = check(&project, STORY);
        assert_eq!(checked.unsure.len(), 2);
        let asked = ask(&project, STORY, STORY).unwrap();
        assert!(asked.lint);
        let read = OwnRead {
            problems: vec![problem(2, "one", true)],
            labels: vec![("quest_two".into(), "Story/a.rks".into(), 3)],
            whole: true,
        };
        statements.take(asked, Answer::Read(read));
        statements.put(&mut checked);
        let missing = "No label is named 'gone'.";
        assert_eq!(told(&checked), [(2, "about one"), (5, missing)]);
        let label = checked.given.iter().find(|g| g.name == "quest_two").unwrap();
        assert_eq!((label.line, label.code.as_str(), label.uses), (3, "quest two", 1));
        assert!(checked.made(&Key::label("quest_two")).is_some());
        assert!(checked.made(&Key::label("start")).is_none());

        // A line is put above: all moves with the text, though the labels
        // may be others now.
        let text = STORY.replace("start:\n", "start:\n    \"Hi.\"\n");
        let mut checked = check(&project, &text);
        statements.put(&mut checked);
        assert_eq!(told(&checked), [(3, "about one")]);
        assert_eq!(checked.given.iter().find(|g| g.name == "quest_two").unwrap().line, 4);
        // Read again with changes that are not saved: no `lint` ran, and
        // what it told before stays.
        let asked = ask(&project, &text, STORY).unwrap();
        assert!(!asked.lint);
        statements.take(asked, Answer::Read(OwnRead::default()));
        statements.put(&mut checked);
        assert_eq!(told(&checked), [(3, "about one")]);
        // The line itself was changed.
        let mut checked = check(&project, &text.replace("one", "three"));
        statements.put(&mut checked);
        assert!(checked.own.is_empty());
    }

    #[test]
    fn only_saved_code_runs() {
        let project = project("saved");
        let early = "python early:\n    a = 1\n";
        let with = |code: &str| format!("{code}{STORY}");
        assert!(ask(&project, &with(early), &with(early)).is_some());
        assert!(ask(&project, &with("python early:\n    a = 2\n"), &with(early)).is_none());
        // Other lines are only read by it.
        let changed = with(early).replace("one", "three");
        assert!(ask(&project, &changed, &with(early)).is_some_and(|a| !a.lint));
        // The same for a Python file, if it adds statements.
        let script = Script::load(
            [("Story/a.rks", STORY), ("Scripts/quests.py", CODE)],
            &Registry::renkatsu(),
        );
        let of = |file: &str, code: &str| {
            let texts = [("Story/a.rks", STORY), ("Scripts/quests.py", CODE), (file, code)];
            let texts = texts.map(|(rel, text)| (rel.to_owned(), text.to_owned()));
            let saved = BTreeMap::from([(file.to_owned(), "import renpy\n".to_owned())]);
            Ask::new(&project, &script, &BTreeMap::from(texts), &saved)
        };
        assert!(of("Scripts/quests.py", CODE).is_none());
        assert_eq!(of("Scripts/more.py", "a = 1\n").map(|a| a.files.len()), Some(2));
        // A script with errors is not read.
        assert!(ask(&project, &with("jump\n"), &with("jump\n")).is_none());
        // Nobody trusted this project.
        assert!(check(&project, STORY).ask.is_none());
    }

    #[test]
    fn code_that_does_not_end_is_run_once() {
        let project = project("slow");
        let asked = ask(&project, STORY, STORY).unwrap();
        let mut statements = Statements::default();
        statements.take(asked.clone(), Answer::Slow);
        let mut checked = check(&project, STORY);
        statements.put(&mut checked);
        assert!(told(&checked)[0].1.contains("10 seconds"), "{:?}", told(&checked));
        statements.ask(Some(asked));
        assert!(statements.next.is_none());
        // Until it is changed.
        statements.ask(ask(&project, &STORY.replace("one", "two"), STORY));
        assert!(statements.next.is_some());
    }
}
