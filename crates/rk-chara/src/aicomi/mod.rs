// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi characters. Everything is read from the user's AiComi install
//! (its `lib` folder of Unity 2022 asset bundles); nothing of the game is
//! shipped. The card's values stay in AiComi's terms; the builder turns
//! them into the same scene of nodes and renderers a Koikatsu card gives.

pub mod animations;
mod bone_cloth;
pub mod build;
pub mod create;
pub(crate) mod face;
mod flesh;
mod hair;
mod koikatsu_rig;
pub mod lights;
pub mod lists;
mod look;
pub mod materials;
pub mod mods;
mod reach;
pub mod rig;
pub mod shape;
mod wear;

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
    pub game: Game,
    pub lists: lists::Lists,
    /// The items of the mod archives, whose rows are in `lists`.
    pub mods: mods::ModItems,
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

/// Whether the file at `path` is an AiComi card.
pub fn is_card_file(path: &Path) -> bool {
    std::fs::read(path).is_ok_and(|b| rk_card::aicomi::is_aicomi(&b))
}

impl Install {
    /// The AiComi install when there is one (`default_dir`), else the
    /// content built into Renkatsu, so that AiComi cards are read without
    /// the game.
    pub fn find() -> Result<Self> {
        let game = default_dir();
        if game.join("lib").is_dir() {
            return Self::open(&game).with_context(|| format!("opening AiComi at {}", game.display()));
        }
        match rk_core::builtin_aicomi() {
            Some(dir) => {
                Self::open(&dir).with_context(|| format!("opening the built-in AiComi content at {}", dir.display()))
            }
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
    pub fn open(dir: &Path) -> Result<Self> {
        let lib = dir.join("lib");
        if !lib.is_dir() {
            return Err(anyhow!("{} has no lib folder; is it the AiComi folder?", dir.display()));
        }
        let mut bundles = Vec::new();
        bundles_below(&lib, &lib, &mut bundles);
        bundles.sort();
        // The game's mods: archives of bundles and item data, kept in a
        // folder of their own.
        let mut archives = Vec::new();
        rk_core::walk_files(&dir.join("sardines"), "stp", &mut archives);
        archives.sort();
        let archives = mods::newest(archives);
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
            game,
            lists,
            mods,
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
