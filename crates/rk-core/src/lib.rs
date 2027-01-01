// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Shared configuration for Renkatsu tools.

use anyhow::{bail, Context, Result};
use serde::{Deserialize, Serialize};
use std::path::{Path, PathBuf};

/// Where the user's own Koikatsu install lives. Renkatsu ships no game
/// assets; everything is read from this directory at runtime.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Config {
    pub game_dir: PathBuf,
}

impl Config {
    /// Resolution order: `RENKATSU_GAME_DIR`, then `renkatsu.toml` in the
    /// current directory or any parent, then `renkatsu.toml` in the user's
    /// configuration folder (`user_file`), which the studio writes.
    pub fn load() -> Result<Self> {
        if let Some(dir) = std::env::var_os("RENKATSU_GAME_DIR") {
            return Self::from_dir(PathBuf::from(dir));
        }
        let mut dir = std::env::current_dir()?;
        loop {
            let candidate = dir.join("renkatsu.toml");
            if candidate.is_file() {
                return Self::read(&candidate);
            }
            if !dir.pop() {
                break;
            }
        }
        if let Some(file) = Self::user_file().filter(|f| f.is_file()) {
            return Self::read(&file);
        }
        bail!(
            "no game directory configured: choose the Koikatsu folder in Renkatsu Studio, set RENKATSU_GAME_DIR, \
             or create renkatsu.toml with `game_dir = \"...\"`"
        )
    }

    fn read(file: &Path) -> Result<Self> {
        let text = std::fs::read_to_string(file).with_context(|| format!("reading {}", file.display()))?;
        let cfg: Config = toml::from_str(&text).with_context(|| format!("parsing {}", file.display()))?;
        Self::from_dir(cfg.game_dir)
    }

    /// The user's own `renkatsu.toml`: `~/.config/renkatsu` on Linux (or
    /// `$XDG_CONFIG_HOME/renkatsu`), `%APPDATA%\Renkatsu` on Windows. `None`
    /// when no configuration folder is known.
    pub fn user_file() -> Option<PathBuf> {
        let dir = if cfg!(windows) {
            PathBuf::from(std::env::var_os("APPDATA")?).join("Renkatsu")
        } else {
            match std::env::var_os("XDG_CONFIG_HOME") {
                Some(dir) if !dir.is_empty() => PathBuf::from(dir).join("renkatsu"),
                _ => PathBuf::from(std::env::var_os("HOME")?).join(".config/renkatsu"),
            }
        };
        Some(dir.join("renkatsu.toml"))
    }

    /// Checks `game_dir` and writes it to the user's `renkatsu.toml`, where
    /// every Renkatsu tool finds it from then on.
    pub fn save_user(game_dir: &Path) -> Result<Self> {
        let cfg = Self::from_dir(game_dir.to_owned())?;
        set_user_key("game_dir", &cfg.game_dir)?;
        Ok(cfg)
    }

    pub fn from_dir(game_dir: PathBuf) -> Result<Self> {
        if !game_dir.join("abdata").is_dir() {
            bail!(
                "{} does not look like a Koikatsu install (no abdata folder)",
                game_dir.display()
            );
        }
        Ok(Self { game_dir })
    }

    pub fn abdata(&self) -> PathBuf {
        self.game_dir.join("abdata")
    }
    pub fn mods(&self) -> PathBuf {
        self.game_dir.join("mods")
    }
    pub fn userdata(&self) -> PathBuf {
        self.game_dir.join("UserData")
    }
}

/// Writes one key of the user's `renkatsu.toml`, keeping the others.
fn set_user_key(key: &str, dir: &Path) -> Result<()> {
    let file = Config::user_file().context("no configuration folder is known")?;
    set_key(&file, key, dir)
}

fn set_key(file: &Path, key: &str, dir: &Path) -> Result<()> {
    if let Some(parent) = file.parent() {
        std::fs::create_dir_all(parent).with_context(|| format!("creating {}", parent.display()))?;
    }
    let mut table: toml::Table = std::fs::read_to_string(file)
        .ok()
        .and_then(|text| text.parse().ok())
        .unwrap_or_default();
    table.insert(key.to_owned(), toml::Value::String(dir.to_string_lossy().into_owned()));
    std::fs::write(file, toml::to_string(&table)?).with_context(|| format!("writing {}", file.display()))
}

/// The variable that names the AiComi install in place of the one chosen
/// in the studio.
pub const AICOMI_VARIABLE: &str = "RENKATSU_AICOMI_DIR";

/// The AiComi install AiComi cards are read from: `RENKATSU_AICOMI_DIR`,
/// else `aicomi_dir` of the user's `renkatsu.toml`, which the studio
/// writes. `None` when neither names one. AiComi is optional: without it,
/// AiComi cards are built from the content built into Renkatsu.
pub fn aicomi_dir() -> Option<PathBuf> {
    if let Some(dir) = std::env::var_os(AICOMI_VARIABLE).filter(|d| !d.is_empty()) {
        return Some(PathBuf::from(dir));
    }
    let text = std::fs::read_to_string(Config::user_file()?).ok()?;
    let table: toml::Table = text.parse().ok()?;
    table.get("aicomi_dir")?.as_str().map(PathBuf::from)
}

/// Checks that `dir` is an AiComi install (it has a `lib` folder of
/// bundles) and saves it as `aicomi_dir` in the user's `renkatsu.toml`.
pub fn save_aicomi_dir(dir: &Path) -> Result<()> {
    if !dir.join("lib").is_dir() {
        bail!("{} does not look like an AiComi install (no lib folder)", dir.display());
    }
    set_user_key("aicomi_dir", dir)
}

/// The variable that names Renkatsu's data folder instead of the user's
/// own, for tests and portable installs.
pub const DATA_VARIABLE: &str = "RENKATSU_DATA_DIR";

/// Renkatsu's data folder, where what it installs for a user lives:
/// `$XDG_DATA_HOME/renkatsu` or `~/.local/share/renkatsu` on Linux,
/// `%LOCALAPPDATA%\Renkatsu` on Windows, or the folder `RENKATSU_DATA_DIR`
/// names. `None` when no such folder is known.
pub fn data_dir() -> Option<PathBuf> {
    let set = |name: &str| std::env::var_os(name).filter(|v| !v.is_empty()).map(PathBuf::from);
    if let Some(dir) = set(DATA_VARIABLE) {
        return Some(dir);
    }
    if cfg!(windows) {
        return Some(set("LOCALAPPDATA")?.join("Renkatsu"));
    }
    match set("XDG_DATA_HOME") {
        Some(dir) => Some(dir.join("renkatsu")),
        None => Some(set("HOME")?.join(".local/share/renkatsu")),
    }
}

/// The folder installed packages live in, one folder per package.
pub fn packages_dir() -> Option<PathBuf> {
    data_dir().map(|d| d.join("packages"))
}

/// The variable that names the folder of Renkatsu's built-in content in
/// place of the `content` folder beside the programs: for a build run
/// from its target folder, and for tests.
pub const CONTENT_VARIABLE: &str = "RENKATSU_CONTENT_DIR";

/// The id, and folder name, of Koikatsu's vanilla character content
/// built into Renkatsu.
pub const BUILTIN_KOIKATSU: &str = "koikatsu";

/// The id, and folder name, of AiComi's vanilla character content built
/// into Renkatsu.
pub const BUILTIN_AICOMI: &str = "aicomi";

/// The folder of the content built into Renkatsu: `content` beside the
/// programs, or the folder `RENKATSU_CONTENT_DIR` names. It holds one
/// package folder per game.
pub fn content_dir() -> Option<PathBuf> {
    if let Some(dir) = std::env::var_os(CONTENT_VARIABLE).filter(|v| !v.is_empty()) {
        return Some(PathBuf::from(dir));
    }
    let exe = std::env::current_exe().ok()?;
    Some(exe.parent()?.join("content"))
}

/// Koikatsu's vanilla character content built into Renkatsu, as its
/// package folder; `None` when this copy of Renkatsu carries none.
pub fn builtin_koikatsu() -> Option<PathBuf> {
    let dir = content_dir()?.join(BUILTIN_KOIKATSU);
    dir.join(PACKAGE_FILE).is_file().then_some(dir)
}

/// AiComi's vanilla character content built into Renkatsu, as its
/// package folder, whose `lib` is laid out as the game's; `None` when this
/// copy of Renkatsu carries none.
pub fn builtin_aicomi() -> Option<PathBuf> {
    let dir = content_dir()?.join(BUILTIN_AICOMI);
    dir.join(PACKAGE_FILE).is_file().then_some(dir)
}

/// The file every package folder holds, with what the package is.
pub const PACKAGE_FILE: &str = "package.toml";

/// The installed packages under `dir`, as their folders in name order.
/// Folders that are being installed (their names start with a dot) and
/// folders without a package file are left out.
pub fn package_roots_in(dir: &Path) -> Vec<PathBuf> {
    let Ok(rd) = std::fs::read_dir(dir) else {
        return Vec::new();
    };
    let mut roots: Vec<PathBuf> = rd
        .flatten()
        .filter(|e| !e.file_name().to_string_lossy().starts_with('.'))
        .map(|e| e.path())
        .filter(|p| p.join(PACKAGE_FILE).is_file())
        .collect();
    roots.sort();
    roots
}

/// The user's installed packages.
pub fn package_roots() -> Vec<PathBuf> {
    packages_dir().map(|d| package_roots_in(&d)).unwrap_or_default()
}

/// Convenience for tests: the configured game dir, or `None` so corpus tests
/// can skip on machines without an install.
pub fn test_game_dir() -> Option<PathBuf> {
    Config::load().ok().map(|c| c.game_dir)
}

pub fn walk_files(root: &Path, ext: &str, out: &mut Vec<PathBuf>) {
    let Ok(rd) = std::fs::read_dir(root) else { return };
    for e in rd.flatten() {
        let p = e.path();
        if p.is_dir() {
            walk_files(&p, ext, out);
        } else if p
            .extension()
            .and_then(|s| s.to_str())
            .is_some_and(|s| s.eq_ignore_ascii_case(ext))
        {
            out.push(p);
        }
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn saving_one_folder_keeps_the_other() {
        let dir = std::env::temp_dir().join(format!("rk-core-keys-{}", std::process::id()));
        let file = dir.join("renkatsu.toml");
        set_key(&file, "game_dir", Path::new("/games/kk")).unwrap();
        set_key(&file, "aicomi_dir", Path::new("/games/ac")).unwrap();
        set_key(&file, "game_dir", Path::new("/games/kk2")).unwrap();
        let table: toml::Table = std::fs::read_to_string(&file).unwrap().parse().unwrap();
        std::fs::remove_dir_all(&dir).ok();
        assert_eq!(table["game_dir"].as_str(), Some("/games/kk2"));
        assert_eq!(table["aicomi_dir"].as_str(), Some("/games/ac"));
    }

    use super::*;

    #[test]
    fn a_config_file_names_a_folder_that_must_hold_abdata() {
        let dir = std::env::temp_dir().join(format!("rk-core-config-{}", std::process::id()));
        let game = dir.join("Koikatsu");
        std::fs::create_dir_all(&game).unwrap();
        let file = dir.join("renkatsu.toml");
        std::fs::write(&file, toml::to_string(&Config { game_dir: game.clone() }).unwrap()).unwrap();
        assert!(Config::read(&file).is_err(), "no abdata yet");
        std::fs::create_dir_all(game.join("abdata")).unwrap();
        assert_eq!(Config::read(&file).unwrap().game_dir, game);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn only_folders_with_a_package_file_are_packages() {
        let dir = std::env::temp_dir().join(format!("rk-core-packages-{}", std::process::id()));
        for name in ["b-pack", "a-pack", ".installing-c", "not-a-package"] {
            std::fs::create_dir_all(dir.join(name)).unwrap();
        }
        for name in ["b-pack", "a-pack", ".installing-c"] {
            std::fs::write(dir.join(name).join(PACKAGE_FILE), "").unwrap();
        }
        assert_eq!(package_roots_in(&dir), [dir.join("a-pack"), dir.join("b-pack")]);
        assert!(package_roots_in(&dir.join("missing")).is_empty());
        let _ = std::fs::remove_dir_all(&dir);
    }
}
