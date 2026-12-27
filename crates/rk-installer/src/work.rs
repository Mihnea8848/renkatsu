// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The installation itself, on a thread of its own.

use crate::choices::Choices;
use crate::icon;
use crate::install::{self, Staged};
use crate::system::{Shortcuts, System};
use anyhow::{Context, Result};
use rk_packages::{payload, update, Known, Stage, Store, Task};
use std::path::{Path, PathBuf};
use std::sync::{Arc, Mutex};
use std::time::Instant;

const CONTENT: &str = "content/";

/// What the installer carries, in bytes.
#[derive(Debug, Clone, Default)]
pub struct Carried {
    pub programs: u64,
    /// The built-in content as packed, with the names of its archives.
    pub packed: Vec<(String, u64)>,
}

impl Carried {
    /// What the setup `program` carries.
    pub fn of(program: &Path) -> Result<Carried> {
        let mut archive = payload::open(program)?;
        let mut carried = Carried::default();
        for i in 0..archive.len() {
            let entry = archive.by_index(i)?;
            match entry.name()?.strip_prefix(CONTENT) {
                Some(name) if name.ends_with(rk_packages::EXTENSION) => {
                    carried.packed.push((name.to_owned(), entry.size()));
                }
                _ => carried.programs += entry.size(),
            }
        }
        carried.packed.sort();
        Ok(carried)
    }

    fn packed_size(&self) -> u64 {
        self.packed.iter().map(|p| p.1).sum()
    }

    /// The built-in content once it is unpacked.
    pub fn content(&self) -> u64 {
        self.packed.iter().map(|(name, size)| unpacked(name, *size)).sum()
    }

    /// The space an installation with `starter` needs while it runs.
    pub fn needs<'a>(&self, starter: impl Iterator<Item = &'a Known>) -> u64 {
        let downloads: u64 = starter.map(|k| k.size() + k.installed_size).sum();
        self.programs + self.packed_size() + self.content() + downloads
    }
}

fn unpacked(archive: &str, packed: u64) -> u64 {
    rk_packages::index::builtin()
        .iter()
        .find(|k| k.file_name() == archive)
        .map_or(packed, |k| k.installed_size)
}

pub struct Plan {
    pub system: System,
    /// The setup program, with the files it carries.
    pub from: PathBuf,
    pub app: PathBuf,
    pub starter: Vec<Known>,
    pub shortcuts: Shortcuts,
    /// Its place in the list of `icon.rs`.
    pub icon: usize,
    /// Written to the studio's settings; `None` leaves them as they are.
    pub choices: Option<Choices>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Outcome {
    /// With what did not work, though Renkatsu is installed.
    Done(Vec<String>),
    Cancelled,
    Failed(String),
}

/// The parts of the work the page lists.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum Step {
    Programs,
    Content,
    Starter,
    Shortcuts,
}

struct Piece {
    step: Step,
    label: String,
    bytes: u64,
}

pub struct Job {
    pieces: Vec<Piece>,
    now: Arc<Mutex<(usize, Option<Outcome>)>>,
    task: Arc<Task>,
    started: Instant,
}

/// How far the work is.
pub struct Progress {
    pub step: Step,
    pub label: String,
    pub done: u64,
    pub total: u64,
    /// In seconds, once there is something to go by.
    pub left: Option<f32>,
}

impl Progress {
    pub fn part(&self) -> f32 {
        self.done as f32 / self.total.max(1) as f32
    }
}

fn pieces(carried: &Carried, starter: &[Known]) -> Vec<Piece> {
    let mut pieces = vec![Piece {
        step: Step::Programs,
        label: "Copying program files".into(),
        bytes: carried.programs,
    }];
    if !carried.packed.is_empty() {
        pieces.push(Piece {
            step: Step::Content,
            label: "Copying character parts".into(),
            bytes: carried.packed_size(),
        });
    }
    pieces.extend(carried.packed.iter().map(|(name, size)| Piece {
        step: Step::Content,
        label: "Unpacking character parts".into(),
        bytes: unpacked(name, *size),
    }));
    for known in starter {
        for (what, bytes) in [("Downloading", known.size()), ("Unpacking", known.installed_size)] {
            pieces.push(Piece {
                step: Step::Starter,
                label: format!("{what} {}", short_name(known)),
                bytes,
            });
        }
    }
    pieces.push(Piece {
        step: Step::Shortcuts,
        label: "Creating shortcuts".into(),
        bytes: 0,
    });
    pieces
}

/// "Maps" of "Starter Content: Maps".
pub fn short_name(known: &Known) -> &str {
    known.name.rsplit(": ").next().unwrap_or(&known.name)
}

impl Job {
    pub fn start(plan: Plan, carried: Carried, wake: impl Fn() + Send + 'static) -> Job {
        let job = Job {
            pieces: pieces(&carried, &plan.starter),
            now: Arc::default(),
            task: Arc::default(),
            started: Instant::now(),
        };
        let (now, task) = (job.now.clone(), job.task.clone());
        std::thread::spawn(move || {
            let next = || {
                task.begin(Stage::Waiting, 0);
                now.lock().unwrap().0 += 1;
            };
            let outcome = match run(&plan, &carried, &task, &next) {
                Ok(warnings) => Outcome::Done(warnings),
                Err(_) if task.cancelled() => Outcome::Cancelled,
                Err(e) => Outcome::Failed(format!("{e:#}")),
            };
            now.lock().unwrap().1 = Some(outcome);
            wake();
        });
        job
    }

    /// Some work half done, for a picture of the page.
    #[cfg(test)]
    pub fn shown(carried: &Carried, starter: &Known) -> Job {
        let task = Task::new();
        task.begin(Stage::Installing, 100);
        let _ = task.add(40);
        Job {
            pieces: pieces(carried, std::slice::from_ref(starter)),
            now: Arc::new(Mutex::new((2, None))),
            task: Arc::new(task),
            started: Instant::now(),
        }
    }

    pub fn cancel(&self) {
        self.task.cancel();
    }

    pub fn stopping(&self) -> bool {
        self.task.cancelled()
    }

    pub fn outcome(&self) -> Option<Outcome> {
        self.now.lock().unwrap().1.clone()
    }

    pub fn progress(&self) -> Progress {
        let at = self.now.lock().unwrap().0.min(self.pieces.len() - 1);
        let piece = &self.pieces[at];
        let (_, done, of) = self.task.progress();
        let part = if of == 0 {
            0.0
        } else {
            (done as f64 / of as f64).min(1.0)
        };
        let before: u64 = self.pieces[..at].iter().map(|p| p.bytes).sum();
        let total = self.pieces.iter().map(|p| p.bytes).sum::<u64>();
        let done = before + (piece.bytes as f64 * part) as u64;
        let seconds = self.started.elapsed().as_secs_f32();
        let f = done as f32 / total.max(1) as f32;
        Progress {
            step: piece.step,
            label: piece.label.clone(),
            done,
            total,
            left: (seconds > 3.0 && f > 0.02).then(|| seconds * (1.0 - f) / f),
        }
    }

    pub fn has(&self, step: Step) -> bool {
        self.pieces.iter().any(|p| p.step == step)
    }
}

/// Does everything in the order of [`pieces`], calling `next` between them.
/// Until the new folder is moved to its place, whatever ends this leaves
/// the system as it was.
fn run(plan: &Plan, carried: &Carried, task: &Task, next: &dyn Fn()) -> Result<Vec<String>> {
    let system = &plan.system;
    let before = system.existing();
    let staged = Staged::begin(&plan.app)?;
    let mut warnings = Vec::new();

    let packed = |path: &str| path.starts_with(CONTENT) && path.ends_with(rk_packages::EXTENSION);
    let mut archive = payload::open(&plan.from)?;
    task.begin(Stage::Installing, carried.programs);
    payload::extract(&mut archive, staged.folder(), |path| !packed(path), task)?;
    next();
    if !carried.packed.is_empty() {
        task.begin(Stage::Installing, carried.packed_size());
        payload::extract(&mut archive, staged.folder(), packed, task)?;
        next();
        let content = staged.folder().join(CONTENT);
        let store = Store::at(&content);
        for archive in update::pending(&content) {
            store
                .install(&archive, task)
                .with_context(|| format!("unpacking {}", archive.display()))?;
            std::fs::remove_file(&archive)?;
            next();
        }
    }

    let mut added = Vec::new();
    let starter = download(plan, task, next, &mut added, &mut warnings);
    let place = || -> Result<()> {
        starter?;
        system.prepare(staged.folder(), &plan.app)?;
        icon::write(staged.folder(), plan.icon)?;
        anyhow::ensure!(!task.cancelled(), "cancelled");
        system.take_over()?;
        staged.place()
    };
    if let Err(e) = place() {
        if let Ok(store) = Store::user() {
            for id in added {
                let _ = store.remove(id);
            }
        }
        return Err(e);
    }

    system.register(&plan.app, plan.shortcuts)?;
    if let Some(old) = before.filter(|old| *old != plan.app) {
        if let Err(e) = install::remove(&old) {
            warnings.push(format!("The earlier version could not be removed: {e:#}"));
        }
    }
    if let Some(Err(e)) = plan.choices.as_ref().map(Choices::save) {
        warnings.push(format!("The settings could not be saved: {e:#}"));
    }
    Ok(warnings)
}

/// Gets the Starter Content. Without a connection Renkatsu is installed all
/// the same, so only a cancelled download is an error here.
fn download<'a>(
    plan: &'a Plan,
    task: &Task,
    next: &dyn Fn(),
    added: &mut Vec<&'a str>,
    warnings: &mut Vec<String>,
) -> Result<()> {
    for known in &plan.starter {
        let store = Store::user()?;
        let new = store.find(&known.id).is_none();
        let archive = rk_packages::download::download(known, &store, task);
        next();
        let done = archive.and_then(|archive| {
            let done = store.install(&archive, task);
            let _ = std::fs::remove_file(archive);
            done
        });
        next();
        match done {
            Ok(_) if new => added.push(&known.id),
            Ok(_) => {}
            Err(e) => {
                let _ = std::fs::remove_dir_all(store.downloads());
                anyhow::ensure!(!task.cancelled(), "cancelled");
                warnings.push(format!("{} could not be downloaded: {e:#}", short_name(known)));
            }
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_pieces_follow_the_order_of_the_work() {
        let starter: Vec<Known> = rk_packages::index::known().into_iter().take(1).collect();
        let builtin = rk_packages::index::builtin();
        let carried = Carried {
            programs: 100,
            packed: builtin.iter().map(|k| (k.file_name(), k.size())).collect(),
        };
        let list = pieces(&carried, &starter);
        assert_eq!(list.len(), 1 + 1 + builtin.len() + 2 + 1);
        assert_eq!(list.last().unwrap().step, Step::Shortcuts);
        assert_eq!(carried.content(), builtin.iter().map(|k| k.installed_size).sum::<u64>());
        assert!(carried.needs(starter.iter()) > carried.content());
        assert_eq!(short_name(&starter[0]), "Characters & Clothing");
    }

    /// A setup that carries `files` and a system to install it on.
    #[cfg(target_os = "linux")]
    fn plan(root: &Path, files: &[(&str, &[u8])]) -> Plan {
        use std::io::Write;
        let (program, archive) = (root.join("program"), root.join("payload.zip"));
        std::fs::write(&program, "program").unwrap();
        let mut zip = zip::ZipWriter::new(std::fs::File::create(&archive).unwrap());
        for (name, bytes) in files {
            zip.start_file(*name, zip::write::SimpleFileOptions::default()).unwrap();
            zip.write_all(bytes).unwrap();
        }
        zip.finish().unwrap();
        let from = root.join("setup");
        payload::attach(&program, &archive, &from).unwrap();
        let system = System::under(root, &root.join("data"), &root.join("Desktop"));
        Plan {
            app: system.default_folder(),
            system,
            from,
            starter: Vec::new(),
            shortcuts: Shortcuts {
                menu: true,
                desktop: false,
            },
            icon: 0,
            choices: None,
        }
    }

    #[cfg(target_os = "linux")]
    fn finish(plan: Plan, cancel: bool) -> Outcome {
        let carried = Carried::of(&plan.from).unwrap();
        let job = Job::start(plan, carried, || {});
        if cancel {
            job.cancel();
        }
        loop {
            if let Some(outcome) = job.outcome() {
                return outcome;
            }
            std::thread::sleep(std::time::Duration::from_millis(5));
        }
    }

    #[cfg(target_os = "linux")]
    #[test]
    fn a_setup_installs_updates_and_leaves_no_halves() {
        let root = install::tests::scratch("work");
        let app = root.join("data/renkatsu/app");
        let read = || std::fs::read_to_string(app.join("renkatsu")).unwrap();
        let big = vec![7; 64 << 20];

        assert_eq!(
            finish(plan(&root, &[("big", &big), ("renkatsu", b"1")]), true),
            Outcome::Cancelled
        );
        assert!(!app.exists() && !root.join(".local").exists());

        assert_eq!(
            finish(plan(&root, &[("renkatsu", b"1")]), false),
            Outcome::Done(Vec::new())
        );
        assert_eq!(read(), "1");
        assert!(root.join("data/applications/renkatsu.desktop").is_file());

        let broken: [(&str, &[u8]); 2] = [("renkatsu", b"2"), ("content/koikatsu.rkpkg", b"cut short")];
        assert!(matches!(finish(plan(&root, &broken), false), Outcome::Failed(_)));
        assert_eq!(read(), "1", "the installed version still works");

        let mut moved = plan(&root, &[("renkatsu", b"3")]);
        moved.app = root.join("elsewhere");
        assert_eq!(finish(moved, false), Outcome::Done(Vec::new()));
        assert!(!app.exists(), "the version in the old folder is gone");
        assert!(root.join("elsewhere/renkatsu").is_file());
        let _ = std::fs::remove_dir_all(&root);
    }
}
