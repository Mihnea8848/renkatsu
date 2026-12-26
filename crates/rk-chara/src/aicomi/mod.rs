// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi characters. Everything is read from the user's AiComi install
//! (its `lib` folder of Unity 2022 asset bundles); nothing of the game is
//! shipped. The card's values stay in AiComi's terms; the builder turns
//! them into the same scene of nodes and renderers a Koikatsu card gives.

pub(crate) mod aims;
pub mod animations;
mod bone_cloth;
mod bone_spring;
pub mod build;
mod colliders;
pub mod create;
mod dynamic_bones;
pub(crate) mod face;
mod flesh;
mod follow;
mod hair;
mod koikatsu_rig;
pub mod lights;
mod limits;
pub mod lists;
mod look;
pub mod materials;
pub mod mods;
pub mod outfit;
pub mod profile;
pub mod props;
mod reach;
pub mod rig;
pub mod shape;
pub(crate) mod sounds;
mod spots;
pub mod ties;
pub(crate) mod voice_lines;
pub mod voices;
mod wear;
mod woven;

use anyhow::{anyhow, Context, Result};
use rk_unityfs::class;
use rk_vfs::Game;
use std::path::{Path, PathBuf};

pub use bone_cloth::Strands;
pub use build::{build, Options};
pub use look::Look;

/// The AiComi install: its bundles and its item lists.
pub struct Install {
    pub dir: PathBuf,
    /// The mod archives in the install.
    installed: Vec<PathBuf>,
    /// The ones in use, a project's among them.
    archives: Vec<PathBuf>,
    pub game: Game,
    pub lists: lists::Lists,
    /// The items of the mod archives, whose rows are in `lists`.
    pub mods: mods::ModItems,
    /// What its everyday animations hold, read when first asked for.
    props: std::sync::OnceLock<props::Props>,
}

/// The AiComi install: the one chosen (`rk_core::aicomi_dir`), else
/// `~/Games/Aicomi`.
pub fn default_dir() -> PathBuf {
    if let Some(dir) = rk_core::aicomi_dir() {
        return dir;
    }
    let home = std::env::var_os("HOME")
        .or_else(|| std::env::var_os("USERPROFILE"))
        .unwrap_or_default();
    PathBuf::from(home).join("Games").join("Aicomi")
}

static SHARED: std::sync::Mutex<Option<std::sync::Arc<Install>>> = std::sync::Mutex::new(None);

/// Forgets the shared install, after the AiComi folder was chosen anew.
pub fn forget_shared() {
    *SHARED.lock().unwrap_or_else(|e| e.into_inner()) = None;
}

/// The install `Install::find` opens, opened once and shared: opening
/// indexes every bundle and reads the item lists, which takes seconds.
pub fn shared() -> Result<std::sync::Arc<Install>> {
    let mut slot = SHARED.lock().unwrap_or_else(|e| e.into_inner());
    if let Some(install) = slot.as_ref() {
        return Ok(install.clone());
    }
    let install = std::sync::Arc::new(Install::find()?);
    *slot = Some(install.clone());
    Ok(install)
}

/// The shared install with the mod archives of a project, opened again when
/// it was open with others.
pub fn shared_with(project: &[PathBuf]) -> Result<std::sync::Arc<Install>> {
    // The animation import lists the project's mods through links.
    let project: Vec<PathBuf> = project.iter().filter_map(|f| f.canonicalize().ok()).collect();
    let mut slot = SHARED.lock().unwrap_or_else(|e| e.into_inner());
    if let Some(install) = slot.as_ref() {
        if install.archives == in_use(&project, &install.installed) {
            return Ok(install.clone());
        }
    }
    let install = std::sync::Arc::new(Install::find_with(&project)?);
    *slot = Some(install.clone());
    Ok(install)
}

/// The shared install when it is open already and nobody is opening it.
pub fn opened() -> Option<std::sync::Arc<Install>> {
    SHARED.try_lock().ok()?.clone()
}

/// The newest archive of each package, the installed one of two alike.
fn in_use(project: &[PathBuf], installed: &[PathBuf]) -> Vec<PathBuf> {
    mods::newest([project, installed].concat())
}

impl Install {
    /// The AiComi install when there is one (`default_dir`), else the
    /// content built into Renkatsu, so that AiComi cards are read without
    /// the game.
    pub fn find() -> Result<Self> {
        Self::find_with(&[])
    }

    fn find_with(project: &[PathBuf]) -> Result<Self> {
        let game = default_dir();
        if game.join("lib").is_dir() {
            return Self::open(&game, project).with_context(|| format!("opening AiComi at {}", game.display()));
        }
        match rk_core::builtin_aicomi() {
            Some(dir) => Self::open(&dir, project)
                .with_context(|| format!("opening the built-in AiComi content at {}", dir.display())),
            None => Err(anyhow!(
                "AiComi is not installed at {} and Renkatsu's built-in AiComi content is missing",
                game.display()
            )),
        }
    }
}

fn bundles_below(root: &Path, dir: &Path, out: &mut Vec<(String, PathBuf)>) {
    let Ok(entries) = std::fs::read_dir(dir) else { return };
    for e in entries.flatten() {
        let path = e.path();
        if path.is_dir() {
            bundles_below(root, &path, out);
        } else if path.extension().is_some_and(|x| x == "unity3d") {
            let rel = path.strip_prefix(root).unwrap_or(&path);
            let vpath = rel.to_string_lossy().replace('\\', "/");
            out.push((vpath, path));
        }
    }
}

impl Install {
    /// Opens the install in `dir` with the mod archives of a project beside
    /// its own.
    fn open(dir: &Path, project: &[PathBuf]) -> Result<Self> {
        let lib = dir.join("lib");
        if !lib.is_dir() {
            return Err(anyhow!("{} has no lib folder; is it the AiComi folder?", dir.display()));
        }
        let mut bundles = Vec::new();
        bundles_below(&lib, &lib, &mut bundles);
        bundles.sort();
        let mut installed = Vec::new();
        rk_core::walk_files(&dir.join("sardines"), "stp", &mut installed);
        installed.sort();
        let archives = in_use(project, &installed);
        let game = Game::of_bundles_and_mods(&bundles, &archives);
        let mut lists = lists::Lists::default();
        let mut list_bundles: Vec<&String> = bundles
            .iter()
            .map(|(v, _)| v)
            .filter(|v| v.starts_with("chara/list/characustom/"))
            .collect();
        list_bundles.sort();
        for vpath in list_bundles {
            for b in game.assets.bundles(vpath) {
                for f in &b.files {
                    let mut texts: Vec<_> = f.sf.objects_of(class::TEXT_ASSET).collect();
                    texts.sort_by_key(|o| o.path_id);
                    for o in texts {
                        let v = f.sf.read(o).with_context(|| format!("list in {vpath}"))?;
                        let Some(bytes) = v.bytes("m_Script") else { continue };
                        if let Ok(list) = lists::ListData::parse(bytes) {
                            lists.add(&list);
                        }
                    }
                }
            }
        }
        let mods = mods::ModItems::read(&archives, &mut lists);
        Ok(Self {
            dir: dir.to_owned(),
            installed,
            archives,
            game,
            lists,
            mods,
            props: Default::default(),
        })
    }

    /// The colour table every map of the game grades its picture with. All
    /// maps hold the same one; the smallest is asked first.
    pub fn color_table(&self) -> Option<std::sync::Arc<crate::scene::Image>> {
        ["env/sc/000_01/7.unity3d", "env/sc/000_00/3.unity3d"]
            .iter()
            .find_map(|b| crate::build::filter_table(&self.game, b, "Lut_Time1_DayTime"))
    }

    /// The bytes of a text asset.
    pub fn text(&self, vpath: &str, name: &str) -> Result<Vec<u8>> {
        let obj = self
            .game
            .assets
            .find(vpath, name, Some(class::TEXT_ASSET), None)
            .ok_or_else(|| anyhow!("{name} not found in {vpath}"))?;
        Ok(obj.read()?.bytes("m_Script").unwrap_or_default().to_vec())
    }

    /// A card by path, or one of the game's preset characters by name
    /// (`ill_Default_Female` is the character maker's default).
    pub fn card(&self, spec: &str) -> Result<rk_card::aicomi::AicomiCard> {
        let bytes = if Path::new(spec).is_file() {
            std::fs::read(spec)?
        } else {
            let name = spec.strip_prefix("aicomi:").unwrap_or(spec);
            [
                "custom/presets_f_00.unity3d",
                "custom/presets_f_fix_00.unity3d",
                "custom/presets_m_00.unity3d",
            ]
            .iter()
            .find_map(|b| self.text(b, name).ok())
            .ok_or_else(|| anyhow!("no card file or preset character named {name}"))?
        };
        Ok(rk_card::aicomi::AicomiCard::parse(&bytes)?)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_projects_archives_stand_beside_the_installed_ones() {
        let dir = std::env::temp_dir().join(format!("rk-aicomi-{}", std::process::id()));
        let (own, project) = (dir.join("sardines/hats"), dir.join("Mods"));
        for folder in [&dir.join("lib"), &own, &project] {
            std::fs::create_dir_all(folder).unwrap();
        }
        let files = |folder: &Path, names: &[&str]| -> Vec<PathBuf> { names.iter().map(|n| folder.join(n)).collect() };
        for file in files(&own, &["hat-1.0.stp", "hair-1.0.stp", "shoes-2.0.stp"]) {
            std::fs::write(file, b"").unwrap();
        }
        let theirs = files(
            &project,
            &["hair-1.1.stp", "hat-1.0.stp", "ribbon-1.0.stp", "shoes-1.0.stp"],
        );
        let install = Install::open(&dir, &theirs).unwrap();
        std::fs::remove_dir_all(&dir).unwrap();
        let want = [
            project.join("hair-1.1.stp"),
            own.join("hat-1.0.stp"),
            project.join("ribbon-1.0.stp"),
            own.join("shoes-2.0.stp"),
        ];
        assert_eq!(install.archives, want);
        assert_eq!(in_use(&[], &install.installed).len(), 3);
    }
}
