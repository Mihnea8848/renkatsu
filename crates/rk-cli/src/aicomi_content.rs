// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What is AiComi's own in an AiComi install, and Starter Content made of
//! it.
//!
//! As with Koikatsu, what is official is decided from the game's own data.
//! The files in `lib` without an extension are Unity's lists of the bundles
//! of each build, named `ac_lib<number>_<part>`. The number tells where a
//! list comes from: 000 is the game as it was released, the ones after it
//! its free updates, 003 the set given with pre-orders, 020 the expansion
//! and the numbers after it the expansion's updates. A bundle is the base
//! game's when a list of the game or its updates names it. Add-on sets are
//! in lists of their own and mods in none, or in one with a number the game
//! does not use, so neither gets into a package.

use crate::package::{
    cards_in, norm, on_disk, publish, read_list, select, BundleList, Release, Selection, STARTER_KIND,
};
use anyhow::{bail, ensure, Context, Result};
use rk_packages::manifest::{folder, Manifest, FORMAT};
use rk_packages::pack::Pack;
use rk_packages::size_text;
use std::collections::{BTreeMap, BTreeSet};
use std::path::{Path, PathBuf};

/// The variable that names the AiComi folder when `--game` does not.
pub const GAME_VARIABLE: &str = "RENKATSU_AICOMI_DIR";

/// The number of the set given with pre-orders.
const PREORDER: u32 = 3;
/// The number of the expansion; its updates have higher ones.
const EXPANSION: u32 = 20;

/// The number in the name of one of AiComi's bundle lists:
/// `ac_lib006_03` has 6.
fn list_number(name: &str) -> Option<u32> {
    let (number, part) = name.strip_prefix("ac_lib")?.split_once('_')?;
    let digits = |s: &str, n: usize| s.len() == n && s.bytes().all(|b| b.is_ascii_digit());
    (digits(number, 3) && digits(part, 2)).then(|| number.parse().ok())?
}

/// Whether the bundle list `name` is the base game's: the game as released
/// or one of its free updates.
fn is_base(name: &str) -> bool {
    list_number(name).is_some_and(|n| n < EXPANSION && n != PREORDER)
}

/// An AiComi install and what its bundle lists say.
pub struct Content {
    pub lib: PathBuf,
    /// The base game's lists.
    lists: Vec<BundleList>,
    /// The bundles in `lib` by their lower case path.
    pub disk: BTreeMap<String, PathBuf>,
    /// The base game's bundles.
    base: BTreeSet<String>,
    /// The bundles of the add-on sets.
    added: BTreeSet<String>,
}

impl Content {
    /// Reads the install at `game`, or the one `RENKATSU_AICOMI_DIR` names.
    pub fn open(game: Option<&Path>) -> Result<Self> {
        let game = game
            .map(Path::to_path_buf)
            .or_else(|| std::env::var_os(GAME_VARIABLE).map(PathBuf::from))
            .with_context(|| format!("name the AiComi folder with --game or {GAME_VARIABLE}"))?;
        let lib = game.join("lib");
        ensure!(
            lib.is_dir(),
            "{} has no lib folder: it is not an AiComi install",
            game.display()
        );
        let mut names: Vec<String> = std::fs::read_dir(&lib)?
            .flatten()
            .map(|e| e.file_name().to_string_lossy().into_owned())
            .filter(|n| list_number(n).is_some())
            .collect();
        names.sort();
        let (mut lists, mut added) = (Vec::new(), BTreeSet::new());
        for name in names {
            let list = read_list(&lib.join(&name))?;
            if is_base(&name) {
                lists.push(list);
            } else {
                added.extend(list.bundles.iter().map(|b| norm(b)));
            }
        }
        ensure!(
            !lists.is_empty(),
            "{} has none of the game's bundle lists",
            lib.display()
        );
        let base = lists.iter().flat_map(|l| &l.bundles).map(|b| norm(b)).collect();
        let disk = on_disk(&lib);
        Ok(Content {
            lib,
            lists,
            disk,
            base,
            added,
        })
    }

    /// Whether the bundle at `path`, its path under `lib`, is the base game's.
    pub fn is_base(&self, path: &str) -> bool {
        self.base.contains(&norm(path))
    }

    pub fn summary(&self) -> String {
        format!(
            "{} bundle lists of the base game name {} bundles; {} bundles are on disk",
            self.lists.len(),
            self.base.len(),
            self.disk.len()
        )
    }

    /// The game's own characters, as the cards it ships in `DefaultData`,
    /// with a file name for each: `AiComi story 07.png`.
    fn default_cards(&self) -> Result<Vec<(String, PathBuf)>> {
        let folder = self.lib.with_file_name("DefaultData").join("0/chara");
        let mut files = Vec::new();
        rk_core::walk_files(&folder, "png", &mut files);
        files.sort();
        let mut cards = Vec::new();
        for file in files {
            let stem = file.file_stem().unwrap_or_default().to_string_lossy().into_owned();
            let Some((female, number)) = card_number(&stem) else {
                continue;
            };
            // The scenes of a character lie in a folder of its number. The
            // man the player is has none.
            if female && !has_scenes(&self.base, number) {
                println!("left out, the base game has no scenes of it: {stem}");
                continue;
            }
            // The ones below zero are among the maker's presets.
            if number < 0 {
                continue;
            }
            let sex = if female { "female" } else { "male" };
            cards.push((format!("{}/{sex}/AiComi story {number:02}.png", folder::CARDS), file));
        }
        Ok(cards)
    }
}

/// The sex and number in the name of one of the game's own cards:
/// `AC_F_007` is the female character 7.
fn card_number(stem: &str) -> Option<(bool, i32)> {
    let (sex, number) = stem.strip_prefix("AC_")?.split_once('_')?;
    let female = match sex {
        "F" => true,
        "M" => false,
        _ => return None,
    };
    Some((female, number.parse().ok()?))
}

/// Whether `bundles` hold scenes of the character `number`:
/// `adv/scene/c07/…`, `adv/scene/c-1/…`.
fn has_scenes(bundles: &BTreeSet<String>, number: i32) -> bool {
    bundles
        .iter()
        .filter_map(|b| b.strip_prefix("adv/scene/c")?.split('/').next())
        .any(|n| n.parse() == Ok(number))
}

/// The Starter Content made of AiComi.
#[derive(Debug, Clone, Copy, PartialEq, Eq, clap::ValueEnum)]
pub enum Starter {
    /// The game's own characters, as cards.
    Characters,
    /// The maker's poses and the everyday animations.
    Poses,
    /// The H scenes' animations.
    Scenes,
}

impl Starter {
    fn id(self) -> &'static str {
        match self {
            Starter::Characters => "starter-aicomi-characters",
            Starter::Poses => "starter-aicomi-poses",
            Starter::Scenes => "starter-aicomi-h",
        }
    }

    fn name(self) -> &'static str {
        match self {
            Starter::Characters => "Starter Content: AiComi Characters",
            Starter::Poses => "Starter Content: AiComi Animations & Poses",
            Starter::Scenes => "Starter Content: AiComi H Animations",
        }
    }

    fn description(self) -> &'static str {
        match self {
            Starter::Characters => "AiComi's default characters and the story's characters, as cards.",
            Starter::Poses => {
                "AiComi's poses and animations for everyday life and talking, for AiComi and Koikatsu characters."
            }
            Starter::Scenes => "The animations of AiComi's H scenes, for AiComi and Koikatsu characters.",
        }
    }

    fn gives(self) -> &'static str {
        match self {
            Starter::Characters => "AiComi characters are at hand without an AiComi install.",
            Starter::Poses | Starter::Scenes => "Characters are animated without an AiComi install.",
        }
    }

    /// Whether the package asks for the bundle at `path` (lower case).
    ///
    /// The clips lie in the folder of an animation's controllers, so the
    /// lists and those folders are all an animation needs, with what a
    /// character holds in them, and what an H position holds on to, aims
    /// at and sounds like. The animations of props there
    /// (`h/animator/item`) are not listed and stay out.
    fn wants(self, path: &str) -> bool {
        let below = |folders: &[&str]| folders.iter().any(|f| path.starts_with(f));
        match self {
            Starter::Characters => false,
            Starter::Poses => below(&[
                "custom/animation/",
                "custom/list/pose/",
                "ao/scr/",
                "ao/000_00/",
                "ao/o/",
            ]),
            Starter::Scenes => below(&[
                "h/animator/female/",
                "h/animator/male/",
                "h/list/animationinfo/info/",
                "h/list/ikinfo/",
                "h/list/lookatpenis/",
                "h/list/sound/se/",
                "sound/data/000_01.unity3d",
            ]),
        }
    }
}

/// The bundles of the maker's presets that hold cards.
fn holds_presets(path: &str) -> bool {
    path.starts_with("custom/presets_")
}

/// Builds one of the Starter Content packages made of AiComi into `out`,
/// or only says what it would hold.
pub fn build(
    starter: Starter,
    game: Option<&Path>,
    out: &Path,
    list_only: bool,
    part_size: Option<u64>,
    jobs: usize,
) -> Result<()> {
    let content = Content::open(game)?;
    println!("{}", content.summary());
    for path in content.disk.keys().filter(|p| starter.wants(p) && !content.is_base(p)) {
        let from = match content.added.contains(path) {
            true => "of an add-on set",
            false => "in none of the game's lists",
        };
        println!("left out, {from}: {path}");
    }
    let Selection { take } = select(&content.lists, &|p| starter.wants(p));
    let mut manifest = Manifest {
        format: FORMAT,
        id: starter.id().to_owned(),
        name: starter.name().to_owned(),
        version: "1.0.0".to_owned(),
        kind: STARTER_KIND.to_owned(),
        description: starter.description().to_owned(),
        requires_renkatsu: rk_packages::APP_VERSION.to_owned(),
        source: "AiComi by ILLGAMES: the base game's data, without add-on sets, mods or voices".to_owned(),
        default_card: None,
        contents: BTreeMap::new(),
    };
    let mut pack = Pack::new(manifest.clone());
    let mut bytes = 0u64;
    let mut holds = Vec::new();

    let mut bundles = Vec::new();
    for path in &take {
        let Some(file) = content.disk.get(path) else {
            bail!("the game's lists name {path}, which this install lacks; the package would be incomplete");
        };
        let size = file.metadata()?.len();
        bytes += size;
        println!("  {path}  {}", size_text(size));
        // Where the library looks for AiComi's animations beside Koikatsu's.
        let to = format!("{}{path}", rk_chara::aicomi::animations::PREFIX);
        pack.add_file(&format!("{}/{to}", folder::ABDATA), file)?;
        bundles.push((to, file.clone()));
    }
    if !bundles.is_empty() {
        manifest.contents.insert("bundles".to_owned(), bundles.len() as u64);
        // The library as the app reads it from the package alone: what it
        // lists has to be in there.
        let game = rk_vfs::Game::of_bundles(&bundles);
        let mut library = rk_chara::animations::Library::read_with(&game, true);
        library
            .entries
            .retain(|e| matches!(e.source, rk_chara::animations::Source::Aicomi));
        for category in library.categories() {
            println!("  {:>4} {}", category.count, category.name);
        }
        for pose in &library.entries {
            ensure!(
                bundles.iter().any(|(b, _)| *b == norm(&pose.bundle)),
                "{} is listed from {}, which is not in the package",
                pose.name,
                pose.bundle
            );
        }
        ensure!(!library.entries.is_empty(), "the package lists no animations");
        manifest
            .contents
            .insert("poses".to_owned(), library.entries.len() as u64);
        holds.push(format!("{} poses and animations", library.entries.len()));
    }

    if starter == Starter::Characters {
        let mut cards: BTreeMap<String, Vec<u8>> = BTreeMap::new();
        for path in content.base.iter().filter(|p| holds_presets(p)) {
            let Some(file) = content.disk.get(path) else { continue };
            for card in cards_in(file).with_context(|| format!("reading {path}"))? {
                let sex = if card.female { "female" } else { "male" };
                let name = match card_number(&card.asset) {
                    Some((_, n)) => format!("AiComi story {n:02}.png"),
                    None => format!("AiComi {}", crate::package::card_file(path, &card.asset).to_lowercase()),
                };
                cards
                    .entry(format!("{}/{sex}/{name}", folder::CARDS))
                    .or_insert(card.bytes);
            }
        }
        for (name, file) in content.default_cards()? {
            cards.insert(name, std::fs::read(&file)?);
        }
        manifest.contents.insert("cards".to_owned(), cards.len() as u64);
        holds.push(format!("{} cards", cards.len()));
        for (name, card) in cards {
            println!("  card {name}");
            bytes += card.len() as u64;
            pack.add_bytes(&name, card)?;
        }
    }

    *pack.manifest_mut() = manifest.clone();
    println!(
        "{}: {}, {} before compression",
        manifest.name,
        holds.join(" and "),
        size_text(bytes)
    );
    if list_only {
        return Ok(());
    }
    publish(
        &pack,
        &Release {
            gives: starter.gives(),
            release: crate::package::RELEASE,
            list: crate::package::PACKAGES_LIST,
        },
        out,
        part_size,
        jobs,
        bytes,
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_base_game_is_the_release_and_its_free_updates() {
        for own in ["ac_lib000_00", "ac_lib000_07", "ac_lib006_01", "ac_lib015_03"] {
            assert!(is_base(own), "{own}");
        }
        // The pre-order set, the expansion with its updates, a mod's list,
        // and files that are no list of bundles.
        for other in [
            "ac_lib003_03",
            "ac_lib020_00",
            "ac_lib026_03",
            "ac_lib097_00",
            "ac_lang000_00",
            "craft040_00",
            "ac_lib0_0",
            "ac_lib",
        ] {
            assert!(!is_base(other), "{other}");
        }
    }

    #[test]
    fn the_games_own_cards_are_known_by_their_scenes() {
        assert_eq!(card_number("AC_F_007"), Some((true, 7)));
        assert_eq!(card_number("AC_F_-1"), Some((true, -1)));
        assert_eq!(card_number("AC_M_001"), Some((false, 1)));
        assert_eq!(card_number("AC_F_x"), None);
        assert_eq!(card_number("My card"), None);
        let bundles = ["adv/scene/c07/000_00/30.unity3d", "adv/scene/c-1/000_00/0.unity3d"];
        let bundles: BTreeSet<String> = bundles.map(str::to_owned).into();
        assert!(has_scenes(&bundles, 7) && has_scenes(&bundles, -1));
        assert!(!has_scenes(&bundles, 20) && !has_scenes(&bundles, 0));
    }

    #[test]
    fn each_package_asks_for_its_own_animations() {
        let (poses, scenes) = (Starter::Poses, Starter::Scenes);
        assert!(poses.wants("ao/000_00/1/00.unity3d") && poses.wants("custom/list/pose/female/000_00.unity3d"));
        assert!(poses.wants("ao/o/000_00.unity3d"));
        assert!(!poses.wants("h/animator/female/000_01/a.unity3d") && !poses.wants("ao/sound/000_00.unity3d"));
        assert!(scenes.wants("h/animator/male/000_01/a.unity3d"));
        assert!(scenes.wants("h/list/animationinfo/info/000_01.unity3d"));
        assert!(!scenes.wants("h/animator/item/000_01/a.unity3d") && !scenes.wants("ao/scr/000_00.unity3d"));
        assert!(!Starter::Characters.wants("chara/body/body_00.unity3d"));
    }
}
