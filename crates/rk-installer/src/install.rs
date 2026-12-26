// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The folder with the programs: filled beside its place and moved there
//! in one step, so that an installation that stops leaves nothing behind
//! and an update keeps the old version until the new one is whole.

use anyhow::{Context, Result};
use rk_packages::update::{record, recorded, RECORD};
use std::collections::BTreeSet;
use std::path::{Path, PathBuf};

pub const PROGRAM: &str = if cfg!(windows) { "renkatsu.exe" } else { "renkatsu" };

pub fn holds_renkatsu(folder: &Path) -> bool {
    folder.join(PROGRAM).is_file()
}

/// The folder an installation uses when `chosen` is picked: a folder of
/// its own in it, unless it is empty, missing or Renkatsu's already.
pub fn own_folder(chosen: &Path) -> PathBuf {
    let used = std::fs::read_dir(chosen).is_ok_and(|mut d| d.next().is_some());
    if used && !holds_renkatsu(chosen) {
        chosen.join(if cfg!(windows) { "Renkatsu" } else { "renkatsu" })
    } else {
        chosen.to_owned()
    }
}

/// The bytes free where `folder` is or will be.
pub fn free_space(folder: &Path) -> Option<u64> {
    folder
        .ancestors()
        .find(|f| f.is_dir())
        .and_then(|f| fs4::available_space(f).ok())
}

fn names(folder: &Path) -> BTreeSet<String> {
    std::fs::read_dir(folder)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| e.file_name().to_string_lossy().into_owned())
        .collect()
}

/// A new installation being filled.
pub struct Staged {
    app: PathBuf,
    new: PathBuf,
}

fn beside(app: &Path, what: &str) -> PathBuf {
    let name = app.file_name().unwrap_or_default().to_string_lossy();
    app.with_file_name(format!("{name}.{what}"))
}

/// Renames a folder. On Windows a virus scanner may still be reading the
/// files just written, which keeps the folder where it is for a moment.
fn move_folder(from: &Path, to: &Path) -> std::io::Result<()> {
    let mut tries = if cfg!(windows) { 20 } else { 1 };
    loop {
        tries -= 1;
        match std::fs::rename(from, to) {
            Err(_) if tries > 0 => std::thread::sleep(std::time::Duration::from_millis(150)),
            done => return done,
        }
    }
}

impl Staged {
    pub fn begin(app: &Path) -> Result<Staged> {
        let new = beside(app, "installing");
        let _ = std::fs::remove_dir_all(&new);
        std::fs::create_dir_all(&new).with_context(|| format!("creating {}", app.display()))?;
        Ok(Staged {
            app: app.to_owned(),
            new,
        })
    }

    pub fn folder(&self) -> &Path {
        &self.new
    }

    /// Puts the new installation in the place of the old one. What the old
    /// folder held besides Renkatsu stays, and so does built-in content the
    /// new version does not bring.
    pub fn place(self) -> Result<()> {
        let mut list = names(&self.new);
        list.insert(RECORD.to_owned());
        record(&self.new, &list)?;

        let old = beside(&self.app, "old");
        let _ = std::fs::remove_dir_all(&old);
        if self.app.exists() {
            move_folder(&self.app, &old)
                .with_context(|| format!("replacing {}: Renkatsu Studio may still be running", self.app.display()))?;
        }
        if let Err(e) = move_folder(&self.new, &self.app) {
            let _ = move_folder(&old, &self.app);
            return Err(e).with_context(|| format!("writing {}", self.app.display()));
        }
        let ours = recorded(&old).unwrap_or_default();
        for name in names(&old).difference(&list).filter(|n| !ours.contains(*n)) {
            std::fs::rename(old.join(name), self.app.join(name))?;
        }
        let content = self.app.join("content");
        for name in names(&old.join("content")).difference(&names(&content)) {
            std::fs::create_dir_all(&content)?;
            std::fs::rename(old.join("content").join(name), content.join(name))?;
        }
        let _ = std::fs::remove_dir_all(&old);
        Ok(())
    }
}

impl Drop for Staged {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.new);
    }
}

/// Takes the programs away. A folder without a record is one of the older
/// installers, which had it to themselves.
pub fn remove(app: &Path) -> Result<()> {
    let gone = |path: &Path| -> std::io::Result<()> {
        match path.symlink_metadata() {
            Ok(m) if m.is_dir() => std::fs::remove_dir_all(path),
            Ok(_) => std::fs::remove_file(path),
            Err(_) => Ok(()),
        }
    };
    let Some(list) = recorded(app) else {
        if holds_renkatsu(app) {
            gone(app).with_context(|| format!("removing {}", app.display()))?;
        }
        return Ok(());
    };
    for name in list.iter().filter(|n| *n != RECORD) {
        let path = app.join(name);
        gone(&path).with_context(|| format!("removing {}", path.display()))?;
        // An update moves a running program aside on Windows.
        gone(&path.with_extension("old"))?;
    }
    gone(&app.join(RECORD))?;
    // Stays when it holds something else.
    let _ = std::fs::remove_dir(app);
    Ok(())
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;

    /// An empty folder for one test.
    pub(crate) fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("rk-installer-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    fn put(folder: &Path, path: &str, text: &str) {
        let file = folder.join(path);
        std::fs::create_dir_all(file.parent().unwrap()).unwrap();
        std::fs::write(file, text).unwrap();
    }

    #[test]
    fn an_update_replaces_renkatsu_and_keeps_the_rest() {
        let root = scratch("update");
        let app = root.join("app");
        let first = Staged::begin(&app).unwrap();
        put(first.folder(), PROGRAM, "1");
        put(first.folder(), "outdated.txt", "1");
        put(first.folder(), "content/koikatsu/a", "1");
        first.place().unwrap();
        put(&app, "notes.txt", "mine");

        let second = Staged::begin(&app).unwrap();
        put(second.folder(), PROGRAM, "2");
        second.place().unwrap();
        let read = |path: &str| std::fs::read_to_string(app.join(path)).ok();
        assert_eq!(read(PROGRAM).as_deref(), Some("2"));
        assert_eq!(read("notes.txt").as_deref(), Some("mine"));
        assert_eq!(read("content/koikatsu/a").as_deref(), Some("1"));
        assert_eq!(read("outdated.txt"), None);
        assert_eq!(names(&root), BTreeSet::from(["app".to_owned()]));

        remove(&app).unwrap();
        assert!(!holds_renkatsu(&app));
        assert_eq!(read("notes.txt").as_deref(), Some("mine"));
        let _ = std::fs::remove_dir_all(&root);
    }

    #[test]
    fn a_stopped_installation_leaves_the_old_one_alone() {
        let root = scratch("stopped");
        let app = root.join("app");
        put(&app, PROGRAM, "1");
        let staged = Staged::begin(&app).unwrap();
        put(staged.folder(), PROGRAM, "2");
        drop(staged);
        assert_eq!(std::fs::read_to_string(app.join(PROGRAM)).unwrap(), "1");
        assert_eq!(names(&root), BTreeSet::from(["app".to_owned()]));
        let _ = std::fs::remove_dir_all(&root);
    }

    #[test]
    fn a_folder_in_use_gets_a_folder_of_its_own_in_it() {
        let root = scratch("folder");
        assert_eq!(own_folder(&root), root);
        put(&root, "holiday.png", "");
        assert_eq!(own_folder(&root).parent(), Some(root.as_path()));
        put(&root, PROGRAM, "");
        assert_eq!(own_folder(&root), root);
        assert!(free_space(&root.join("not/there")).is_some_and(|b| b > 0));
        let _ = std::fs::remove_dir_all(&root);
    }
}
