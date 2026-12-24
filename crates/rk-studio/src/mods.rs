// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Bringing the mods a card needs into a project. A project carries its
//! cards' mods so that it still opens where a game has other mods, or no
//! game is installed.

use anyhow::{Context, Result};
use rk_chara::needed_mods::{self, ModFile, Needed};
use rk_vfs::index::version_key;
use rk_vfs::Game;
use std::path::{Path, PathBuf};
use std::sync::Arc;

/// The mods a folder holds.
pub fn in_folder(dir: &Path) -> Vec<ModFile> {
    let mut files = Vec::new();
    for ext in ["zipmod", "zip", "stp"] {
        rk_core::walk_files(dir, ext, &mut files);
    }
    files.sort();
    files.iter().filter_map(|file| needed_mods::read(file)).collect()
}

/// A file being imported: the name it has for its character or outfit, and
/// what it asks of the project's mods.
pub struct Looked {
    pub name: String,
    pub plan: Plan,
    /// The mods it names that are not installed.
    pub missing: Vec<String>,
    /// Why the mods could not be worked out.
    pub unknown: Option<anyhow::Error>,
}

/// Reads a card or an outfit file and works out the mods to copy for it.
pub fn look_into(file: &Path, game: Result<Arc<Game>>, mods_dir: &Path) -> Result<Looked> {
    let (name, needed) = match rk_chara::import::Card::load(file) {
        Ok(card) => (card.name(), game.and_then(|game| card.mods(&game))),
        Err(not_a_card) => match rk_card::CoordinateFile::load(file) {
            Ok(outfit) => {
                let card = rk_chara::coordinate_file::as_card(&outfit);
                (outfit.name, game.map(|game| needed_mods::of_koikatsu(&game, &card)))
            }
            Err(rk_card::CardError::Marker(_)) => {
                return Err(anyhow::Error::new(not_a_card).context("not a card that can be read"))
            }
            Err(e) => return Err(anyhow::Error::new(e).context("not an outfit that can be read")),
        },
    };
    let (Needed { mods, missing }, unknown) = match needed {
        Ok(needed) => (needed, None),
        Err(e) => (Needed::default(), Some(e)),
    };
    Ok(Looked {
        name,
        plan: plan(&mods, &in_folder(mods_dir)),
        missing,
        unknown,
    })
}

/// What an import does to a project's mods.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Plan {
    /// Mods to copy into the project.
    pub copy: Vec<ModFile>,
    /// Older versions in the project that the copies replace.
    pub replace: Vec<PathBuf>,
    /// How many of the needed mods the project already has.
    pub present: usize,
}

impl Plan {
    /// The size of everything that will be copied.
    pub fn bytes(&self) -> u64 {
        self.copy.iter().map(|m| m.size).sum()
    }
}

/// Decides which of the needed mods to copy into a project that holds
/// `have`: one file per mod, as the games load them. A mod the project
/// has in the same or a newer version stays; an older one is replaced.
pub fn plan(needed: &[ModFile], have: &[ModFile]) -> Plan {
    let mut plan = Plan::default();
    let mut seen: Vec<&ModFile> = Vec::new();
    for wanted in needed {
        // The same mod twice in what is needed: the newer one counts.
        if seen.iter().any(|m| m.same_mod(wanted)) {
            continue;
        }
        seen.push(wanted);
        let wanted = needed
            .iter()
            .filter(|m| m.same_mod(wanted))
            .max_by_key(|m| version_key(&m.version))
            .expect("the mod itself");
        let held: Vec<&ModFile> = have.iter().filter(|m| m.same_mod(wanted)).collect();
        let newest = held.iter().map(|m| version_key(&m.version)).max();
        if held.iter().any(|m| m.path == wanted.path) || newest.is_some_and(|v| v >= version_key(&wanted.version)) {
            plan.present += 1;
        } else {
            plan.copy.push(wanted.clone());
            plan.replace.extend(held.iter().map(|m| m.path.clone()));
        }
    }
    plan
}

/// Copies the planned mods into a project's mods folder and removes the
/// older versions they replace. A file name in use by another mod gets a
/// number.
pub fn copy(plan: &Plan, dir: &Path) -> Result<()> {
    copy_counted(plan, dir, &mut |_| Ok(()))
}

/// Copies as [`copy`] does and tells `counted` the bytes of every piece
/// written; an error from it stops the copy. The copies are written
/// beside their places and moved there at the end, so a copy that stops
/// or fails leaves the folder as it was.
pub fn copy_counted(plan: &Plan, dir: &Path, counted: &mut dyn FnMut(u64) -> Result<()>) -> Result<()> {
    std::fs::create_dir_all(dir).with_context(|| format!("creating {}", dir.display()))?;
    // Where each copy goes, as if the replaced files were gone already.
    let mut targets: Vec<PathBuf> = Vec::new();
    for m in &plan.copy {
        let stem = m.path.file_stem().unwrap_or_default().to_string_lossy().into_owned();
        let ext = m.path.extension().unwrap_or_default().to_string_lossy().into_owned();
        let target = (1..)
            .map(|n| match n {
                1 => dir.join(format!("{stem}.{ext}")),
                n => dir.join(format!("{stem} {n}.{ext}")),
            })
            .find(|p| !targets.contains(p) && (!p.exists() || plan.replace.contains(p)))
            .expect("some number is free");
        targets.push(target);
    }
    let part = |target: &Path| {
        let mut name = target.file_name().unwrap_or_default().to_owned();
        name.push(".part");
        target.with_file_name(name)
    };
    let written = (|| -> Result<()> {
        for (m, target) in plan.copy.iter().zip(&targets) {
            copy_file(&m.path, &part(target), counted).with_context(|| format!("copying {}", m.path.display()))?;
        }
        Ok(())
    })();
    if let Err(e) = written {
        for target in &targets {
            let _ = std::fs::remove_file(part(target));
        }
        return Err(e);
    }
    for old in &plan.replace {
        std::fs::remove_file(old).with_context(|| format!("removing {}", old.display()))?;
    }
    for target in &targets {
        std::fs::rename(part(target), target).with_context(|| format!("writing {}", target.display()))?;
    }
    Ok(())
}

/// Copies a file piece by piece, counting the bytes.
fn copy_file(from: &Path, to: &Path, counted: &mut dyn FnMut(u64) -> Result<()>) -> Result<()> {
    use std::io::{Read, Write};
    let mut source = std::fs::File::open(from)?;
    let mut target = std::fs::File::create(to)?;
    let mut piece = vec![0; 1 << 20];
    loop {
        let n = source.read(&mut piece)?;
        if n == 0 {
            break;
        }
        target.write_all(&piece[..n])?;
        counted(n as u64)?;
    }
    Ok(())
}

/// A size in bytes as people read it.
pub fn size_text(bytes: u64) -> String {
    const KB: f64 = 1024.0;
    let b = bytes as f64;
    if b >= KB * KB * KB {
        format!("{:.1} GB", b / (KB * KB * KB))
    } else if b >= KB * KB {
        format!("{:.1} MB", b / (KB * KB))
    } else if b >= KB {
        format!("{:.0} KB", b / KB)
    } else {
        format!("{bytes} bytes")
    }
}

/// "1 mod" or "3 mods".
pub fn count_text(n: usize) -> String {
    if n == 1 {
        "1 mod".to_owned()
    } else {
        format!("{n} mods")
    }
}

/// The content characters are built from, opened when it is first needed:
/// the Koikatsu install when one is chosen, then the installed packages,
/// with the mods of one project searched together with the game's own.
#[derive(Default)]
pub struct Games {
    /// Shared with the threads that read from it.
    game: Option<Arc<Game>>,
    mods: PathBuf,
}

impl Games {
    /// The content with the zipmods of `mods_dir`. Another folder than
    /// last time opens it again; the index caches make that quick.
    pub fn get(&mut self, mods_dir: &Path) -> Result<&Game> {
        Ok(self.open(mods_dir)?)
    }

    /// The same content, to hand to a thread.
    pub fn shared(&mut self, mods_dir: &Path) -> Result<Arc<Game>> {
        Ok(self.open(mods_dir)?.clone())
    }

    fn open(&mut self, mods_dir: &Path) -> Result<&Arc<Game>> {
        if self.game.is_none() || self.mods != mods_dir {
            self.game = None;
            self.game = Some(Arc::new(Game::open_user(&[mods_dir.to_owned()])?));
            self.mods = mods_dir.to_owned();
        }
        Ok(self.game.as_ref().expect("opened above"))
    }

    /// Takes content a thread opened with the zipmods of `mods_dir`,
    /// unless the same is open already.
    pub fn adopt(&mut self, mods_dir: &Path, game: Arc<Game>) {
        if self.game.is_none() || self.mods != mods_dir {
            self.game = Some(game);
            self.mods = mods_dir.to_owned();
        }
    }

    /// The content with the zipmods of `mods_dir`, when it is open.
    pub fn ready(&self, mods_dir: &Path) -> Option<Arc<Game>> {
        self.game.clone().filter(|_| self.mods == mods_dir)
    }

    /// Takes in content that was opened on another thread.
    pub fn install(&mut self, mods_dir: &Path, game: Arc<Game>) {
        self.game = Some(game);
        self.mods = mods_dir.to_owned();
    }

    /// Forgets what is open, after the Koikatsu folder or the installed
    /// packages changed: the next use opens what is there then.
    pub fn reset(&mut self) {
        self.game = None;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn file(guid: &str, version: &str, path: &str, size: u64) -> ModFile {
        ModFile {
            guid: guid.to_owned(),
            version: version.to_owned(),
            path: PathBuf::from(path),
            size,
        }
    }

    #[test]
    fn mods_are_copied_once_per_guid_and_the_newer_version_stays() {
        let needed = [
            file("hair", "1.2", "/game/mods/hair.zipmod", 10),
            file("top", "v2.0", "/game/mods/top v2.zipmod", 200),
            file("shoes", "1.0", "/game/mods/shoes.zipmod", 3000),
            file("ears", "1.10", "/game/mods/ears.zipmod", 40000),
        ];
        let have = [
            // The same version: nothing to do.
            file("hair", "1.2", "/project/mods/hair.zipmod", 10),
            // Older, in two files: both make way for the newer one.
            file("top", "v1.9", "/project/mods/top.zipmod", 150),
            file("top", "v1.0", "/project/mods/top old.zipmod", 100),
            // Newer than the game's: it stays.
            file("ears", "1.11", "/project/mods/ears.zipmod", 40001),
            file("unrelated", "1", "/project/mods/unrelated.zipmod", 1),
        ];
        let plan = plan(&needed, &have);
        let copied: Vec<&str> = plan.copy.iter().map(|m| m.guid.as_str()).collect();
        assert_eq!(copied, ["top", "shoes"]);
        assert_eq!(
            plan.replace,
            [
                PathBuf::from("/project/mods/top.zipmod"),
                PathBuf::from("/project/mods/top old.zipmod")
            ]
        );
        assert_eq!(plan.present, 2);
        assert_eq!(plan.bytes(), 3200);
        // Nothing is left to copy once the plan was carried out.
        let after = [have.to_vec(), plan.copy.clone()].concat();
        let after: Vec<ModFile> = after.into_iter().filter(|m| !plan.replace.contains(&m.path)).collect();
        assert!(super::plan(&needed, &after).copy.is_empty());
    }

    #[test]
    fn a_mod_needed_twice_is_copied_in_its_newer_version() {
        let needed = [
            file("hair", "1.0", "/game/mods/a.zipmod", 1),
            file("hair", "1.5", "/game/mods/b.zipmod", 2),
        ];
        let plan = plan(&needed, &[]);
        assert_eq!(plan.copy, [needed[1].clone()]);
        // A mod the project itself supplied is there already.
        let own = [file("hair", "1.5", "/project/mods/b.zipmod", 2)];
        let plan = super::plan(&own, &own);
        assert!(plan.copy.is_empty());
        assert_eq!(plan.present, 1);
    }

    #[test]
    fn a_zipmod_and_an_archive_of_one_name_are_two_mods() {
        let needed = [file("ears", "2.0", "/aicomi/sardines/ears-2.0.stp", 5)];
        let have = [file("ears", "1.0", "/project/mods/ears.zipmod", 3)];
        let plan = plan(&needed, &have);
        assert_eq!(plan.copy, needed);
        assert!(plan.replace.is_empty());
    }

    #[test]
    fn copies_land_in_the_folder_and_replace_older_files() {
        let dir = std::env::temp_dir().join(format!("renkatsu-mods-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let (game, project) = (dir.join("game"), dir.join("project/mods"));
        std::fs::create_dir_all(&game).unwrap();
        std::fs::create_dir_all(&project).unwrap();
        std::fs::write(game.join("top.zipmod"), b"new top").unwrap();
        std::fs::write(game.join("hair.zipmod"), b"hair").unwrap();
        std::fs::write(project.join("top old.zipmod"), b"old top").unwrap();
        // Another mod's file with the name of one that arrives.
        std::fs::write(project.join("hair.zipmod"), b"other").unwrap();
        let plan = Plan {
            copy: vec![
                file("top", "2", &game.join("top.zipmod").to_string_lossy(), 7),
                file("hair", "1", &game.join("hair.zipmod").to_string_lossy(), 4),
            ],
            replace: vec![project.join("top old.zipmod")],
            present: 0,
        };
        copy(&plan, &project).unwrap();
        assert_eq!(std::fs::read(project.join("top.zipmod")).unwrap(), b"new top");
        assert!(!project.join("top old.zipmod").exists());
        assert_eq!(std::fs::read(project.join("hair.zipmod")).unwrap(), b"other");
        assert_eq!(std::fs::read(project.join("hair 2.zipmod")).unwrap(), b"hair");
        // Files that are no zipmods are not taken for mods.
        assert!(in_folder(&project).is_empty());

        // A copy that is stopped leaves the folder as it was, the file it
        // would have replaced too.
        std::fs::write(game.join("big.zipmod"), vec![7; 3 << 20]).unwrap();
        std::fs::write(project.join("big old.zipmod"), b"old big").unwrap();
        let plan = Plan {
            copy: vec![
                file("ears", "1", &game.join("hair.zipmod").to_string_lossy(), 4),
                file("big", "2", &game.join("big.zipmod").to_string_lossy(), 3 << 20),
            ],
            replace: vec![project.join("big old.zipmod")],
            present: 0,
        };
        let mut seen = 0;
        let stopped = copy_counted(&plan, &project, &mut |bytes| {
            seen += bytes;
            if seen > (1 << 20) {
                anyhow::bail!("cancelled");
            }
            Ok(())
        });
        assert!(stopped.is_err());
        let mut left: Vec<String> = std::fs::read_dir(&project)
            .unwrap()
            .map(|e| e.unwrap().file_name().to_string_lossy().into_owned())
            .collect();
        left.sort();
        assert_eq!(left, ["big old.zipmod", "hair 2.zipmod", "hair.zipmod", "top.zipmod"]);
        // Carried through, it counts every byte.
        let mut seen = 0;
        copy_counted(&plan, &project, &mut |bytes| {
            seen += bytes;
            Ok(())
        })
        .unwrap();
        assert_eq!(seen, 4 + (3 << 20));
        assert!(project.join("big.zipmod").is_file() && project.join("hair 3.zipmod").is_file());
        assert!(!project.join("big old.zipmod").exists());
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn sizes_and_counts_read_well() {
        assert_eq!(size_text(512), "512 bytes");
        assert_eq!(size_text(2048), "2 KB");
        assert_eq!(size_text(5 * 1024 * 1024 + 512 * 1024), "5.5 MB");
        assert_eq!(size_text(3 * 1024 * 1024 * 1024), "3.0 GB");
        assert_eq!(count_text(1), "1 mod");
        assert_eq!(count_text(12), "12 mods");
    }
}
