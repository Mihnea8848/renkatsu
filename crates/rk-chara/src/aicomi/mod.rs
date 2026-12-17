// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi characters. Everything is read from the user's AiComi install
//! (its `lib` folder of Unity 2022 asset bundles); nothing of the game is
//! shipped. The card's values stay in AiComi's terms; the builder turns
//! them into the same scene of nodes and renderers a Koikatsu card gives.

pub mod build;
pub mod create;
pub mod lists;
pub mod materials;
pub mod shape;

use anyhow::{anyhow, Context, Result};
use rk_unityfs::class;
use rk_vfs::Game;
use std::path::{Path, PathBuf};

pub use build::{build, Options};

/// The AiComi install: its bundles and its item lists.
pub struct Install {
    pub dir: PathBuf,
    pub game: Game,
    pub lists: lists::Lists,
}

/// `RENKATSU_AICOMI_DIR`, else `~/Games/Aicomi`.
pub fn default_dir() -> PathBuf {
    if let Some(dir) = std::env::var_os("RENKATSU_AICOMI_DIR") {
        return PathBuf::from(dir);
    }
    let home = std::env::var_os("HOME")
        .or_else(|| std::env::var_os("USERPROFILE"))
        .unwrap_or_default();
    PathBuf::from(home).join("Games").join("Aicomi")
}

/// AiComi's base-game character content built into Renkatsu, as a folder
/// with the game's `lib` layout: `aicomi` in `RENKATSU_CONTENT_DIR` when it
/// is set, else in the `content` folder beside the programs. `None` when it
/// is not there.
pub fn builtin_dir() -> Option<PathBuf> {
    let content = match std::env::var_os("RENKATSU_CONTENT_DIR") {
        Some(dir) => PathBuf::from(dir),
        None => std::env::current_exe().ok()?.parent()?.join("content"),
    };
    let dir = content.join("aicomi");
    dir.join("lib").is_dir().then_some(dir)
}

/// The install `Install::find` opens, opened once and shared: opening
/// indexes every bundle and reads the item lists, which takes seconds.
pub fn shared() -> Result<std::sync::Arc<Install>> {
    static SHARED: std::sync::Mutex<Option<std::sync::Arc<Install>>> = std::sync::Mutex::new(None);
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
        match builtin_dir() {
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
        let game = Game::of_bundles(&bundles);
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
        Ok(Self {
            dir: dir.to_owned(),
            game,
            lists,
        })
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
