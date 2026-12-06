// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The game's music and sounds a scene's sound tracks can play, as
//! CharaStudio lists them, with English names.
//!
//! - Music: CharaStudio's BGM player, the `BGM_*` sheets of
//!   `studio/info` (`Studio.Info.LoadSoundLoadInfo`): number, name,
//!   bundle, clip. 30 tracks in a vanilla install.
//! - Ambience: CharaStudio's ENV player lists nothing (`Info` never fills
//!   `dicENVLoadInfo`), so the loops come from the 3D sound items'
//!   "ambient" category (group 11, category 40 of the `ItemList_*`
//!   sheets): each item's prefab holds a `Studio.Sound.SEComponent` whose
//!   `_clip`, `_isLoop` and `_volume` say what it plays and how.
//! - Effects: the game's own sound effects (`sound/data/se/00` and `20`,
//!   doors, chimes, crowds), named by Renkatsu after their clips, and the
//!   other 3D sound categories (a set of voice loops per personality).
//!
//! The game names its lists in Japanese. Renkatsu names them in English
//! from `data/studio_sounds_en.tsv`, keyed by the FNV-1a 64 hash of the
//! game's text (as `voices` does for lines) or, for the effects, by clip
//! name; a name it does not know stays as the game has it.

use crate::animations::{sheet_rows, Rows};
use crate::sound_cues::ClipRef;
use crate::voices::fnv1a64;
use rk_unityfs::class;
use rk_unityfs::objects::GameObject;
use rk_vfs::Game;
use std::collections::HashMap;
use std::sync::OnceLock;

/// Which of the scene's sound rows a list is for.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum List {
    Music,
    Ambience,
    Effects,
}

/// The 3D sound items' group, and its ambient category.
const SOUND_ITEMS: &str = "11";
const AMBIENT: i32 = 40;
/// The category of the game's own effects, which no sheet has.
pub const EFFECTS: i32 = -1;
/// The bundles of the game's sound effects.
const EFFECT_BUNDLES: [&str; 2] = ["sound/data/se/00.unity3d", "sound/data/se/20.unity3d"];

/// One sound of the lists.
#[derive(Debug, Clone, PartialEq)]
pub struct GameSound {
    pub list: List,
    /// The game's number of the row (the BGM's or the item's), the clip's
    /// place for an effect.
    pub number: i32,
    pub category: i32,
    /// The name shown, in English where Renkatsu knows one.
    pub name: String,
    pub clip: ClipRef,
    /// Whether the game plays it over and over.
    pub looping: bool,
    /// The game's volume for it, 0 to 1.
    pub volume: f32,
}

/// The lists, read from the open content.
#[derive(Debug, Clone, Default)]
pub struct SoundLibrary {
    pub sounds: Vec<GameSound>,
    /// The names of the categories, by number.
    pub categories: HashMap<i32, String>,
}

const ENGLISH: &str = include_str!("../data/studio_sounds_en.tsv");

/// The English names: by the hash of a game text, and by clip name.
type Names = (HashMap<u64, &'static str>, HashMap<&'static str, &'static str>);

fn english_names() -> &'static Names {
    static NAMES: OnceLock<Names> = OnceLock::new();
    NAMES.get_or_init(|| {
        let mut by_hash = HashMap::new();
        let mut by_clip = HashMap::new();
        for line in ENGLISH.lines().filter(|l| !l.starts_with('#')) {
            let Some((key, name)) = line.split_once('\t') else {
                continue;
            };
            let key = key.trim();
            match u64::from_str_radix(key, 16) {
                Ok(hash) if key.len() == 16 => {
                    by_hash.insert(hash, name.trim());
                }
                _ => {
                    by_clip.insert(key, name.trim());
                }
            }
        }
        (by_hash, by_clip)
    })
}

/// A game text in English; one with no English stays as it is.
pub fn english(text: &str) -> String {
    english_names()
        .0
        .get(&fnv1a64(text))
        .map_or_else(|| text.to_owned(), |n| (*n).to_owned())
}

/// The English name of a sound effect by its clip, else the clip's name.
pub fn effect_name(clip: &str) -> String {
    english_names()
        .1
        .get(clip)
        .map_or_else(|| clip.to_owned(), |n| (*n).to_owned())
}

/// The sheets of `studio/info` whose names start with one of `prefixes`,
/// game first and a mod's bundle of the same name after it.
fn sheets(game: &Game, prefixes: &[&str]) -> Vec<(String, Rows)> {
    let mut paths: Vec<&String> = game
        .assets
        .index
        .bundles
        .keys()
        .filter(|p| p.starts_with("studio/info/"))
        .collect();
    paths.sort();
    let mut out = Vec::new();
    for path in paths {
        for bundle in game.assets.bundles(path).into_iter().rev() {
            for file in &bundle.files {
                for info in file.sf.objects_of(class::MONO_BEHAVIOUR) {
                    let Some(name) = file.sf.name(info) else { continue };
                    if !prefixes.iter().any(|p| name.starts_with(p)) {
                        continue;
                    }
                    if let Ok(sheet) = file.sf.read(info) {
                        out.push((name, sheet_rows(&sheet)));
                    }
                }
            }
        }
    }
    out
}

/// What a 3D sound item's prefab plays: its clip's name, whether it
/// loops and its volume (`SEComponent`).
fn item_sound(game: &Game, bundle: &str, prefab: &str) -> Option<(String, bool, f32)> {
    let assets = &game.assets;
    let root = assets.find(bundle, prefab, Some(class::GAME_OBJECT), None)?;
    let go = GameObject::read(&root.read().ok()?).ok()?;
    for component in &go.components {
        let Some(c) = assets.deref(&root.file, *component) else {
            continue;
        };
        if c.class_id() != class::MONO_BEHAVIOUR {
            continue;
        }
        let Ok(read) = c.read() else { continue };
        let Some(clip) = read.pptr("_clip").and_then(|p| assets.deref(&c.file, p)) else {
            continue;
        };
        let looping = read
            .get("_isLoop")
            .and_then(|v| v.as_i64().map(|n| n != 0).or_else(|| v.as_bool()))
            .unwrap_or(true);
        let volume = read.f32("_volume").unwrap_or(1.0).clamp(0.0, 1.0);
        return Some((clip.name(), looping, volume));
    }
    None
}

impl SoundLibrary {
    /// Reads the lists from the open content.
    pub fn read(game: &Game) -> SoundLibrary {
        let mut library = SoundLibrary::default();
        let found = sheets(game, &["BGM_", "ItemCategory_", "ItemList_"]);
        // Music: a later row of a number replaces an earlier one.
        let mut music: Vec<GameSound> = Vec::new();
        for (_, rows) in found.iter().filter(|(n, _)| n.starts_with("BGM_")) {
            for row in rows.iter().skip(1) {
                let (Some(Ok(number)), Some(text), Some(bundle), Some(clip)) = (
                    row.first().map(|n| n.trim().parse::<i32>()),
                    row.get(1),
                    row.get(2),
                    row.get(3),
                ) else {
                    continue;
                };
                music.retain(|m| m.number != number);
                music.push(GameSound {
                    list: List::Music,
                    number,
                    category: 0,
                    name: english(text),
                    clip: ClipRef {
                        bundle: bundle.clone(),
                        name: clip.clone(),
                    },
                    looping: true,
                    volume: 1.0,
                });
            }
        }
        music.sort_by_key(|m| m.number);
        library.sounds.extend(music);
        // The categories of the 3D sound items.
        for (name, rows) in &found {
            if !name.starts_with("ItemCategory_") || name.rsplit('_').next() != Some(SOUND_ITEMS) {
                continue;
            }
            for row in rows.iter().skip(1) {
                if let (Some(Ok(number)), Some(text)) = (row.first().map(|n| n.trim().parse::<i32>()), row.get(1)) {
                    library.categories.insert(number, english(text));
                }
            }
        }
        library.categories.insert(EFFECTS, "Effects".to_owned());
        // The 3D sound items: the ambient ones for Ambience, the rest for
        // Effects.
        let mut items: Vec<GameSound> = Vec::new();
        for (name, rows) in &found {
            let mut parts = name.strip_prefix("ItemList_").unwrap_or_default().split('_');
            if parts.nth(1) != Some(SOUND_ITEMS) {
                continue;
            }
            for row in rows.iter().skip(1) {
                let cell = |i: usize| row.get(i).map(String::as_str).unwrap_or_default();
                let (Ok(number), Ok(category)) = (cell(0).trim().parse::<i32>(), cell(2).trim().parse::<i32>()) else {
                    continue;
                };
                let (bundle, prefab) = (cell(5), cell(6));
                let Some((clip, looping, volume)) = item_sound(game, bundle, prefab) else {
                    continue;
                };
                items.retain(|i| i.number != number);
                items.push(GameSound {
                    list: if category == AMBIENT {
                        List::Ambience
                    } else {
                        List::Effects
                    },
                    number,
                    category,
                    name: english(cell(3)),
                    clip: ClipRef {
                        bundle: bundle.to_owned(),
                        name: clip,
                    },
                    looping,
                    volume,
                });
            }
        }
        items.sort_by_key(|i| (i.category, i.number));
        // The game's own effects, by clip name, first among the effects.
        let mut effects: Vec<GameSound> = Vec::new();
        for path in EFFECT_BUNDLES {
            let mut names: Vec<String> = Vec::new();
            for bundle in game.assets.bundles(path) {
                for file in &bundle.files {
                    for info in file.sf.objects_of(class::AUDIO_CLIP) {
                        if let Some(name) = file.sf.name(info) {
                            if !names.contains(&name) {
                                names.push(name);
                            }
                        }
                    }
                }
            }
            names.sort();
            for clip in names {
                effects.push(GameSound {
                    list: List::Effects,
                    number: effects.len() as i32,
                    category: EFFECTS,
                    name: effect_name(&clip),
                    clip: ClipRef {
                        bundle: path.to_owned(),
                        name: clip,
                    },
                    looping: false,
                    volume: 1.0,
                });
            }
        }
        library
            .sounds
            .extend(items.iter().filter(|i| i.list == List::Ambience).cloned());
        library.sounds.extend(effects);
        library
            .sounds
            .extend(items.into_iter().filter(|i| i.list == List::Effects));
        library
    }

    pub fn is_empty(&self) -> bool {
        self.sounds.is_empty()
    }

    /// The sounds of a list, in order.
    pub fn of(&self, list: List) -> impl Iterator<Item = &GameSound> {
        self.sounds.iter().filter(move |s| s.list == list)
    }

    /// The categories of a list, in order, with their names.
    pub fn categories_of(&self, list: List) -> Vec<(i32, String)> {
        let mut out: Vec<(i32, String)> = Vec::new();
        for sound in self.of(list) {
            if !out.iter().any(|(c, _)| *c == sound.category) {
                let name = self.categories.get(&sound.category).cloned().unwrap_or_default();
                out.push((sound.category, name));
            }
        }
        out
    }

    /// A sound by its clip.
    pub fn by_clip(&self, clip: &ClipRef) -> Option<&GameSound> {
        self.sounds
            .iter()
            .find(|s| s.clip.name == clip.name && s.clip.bundle == clip.bundle)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn names_are_english_by_hash_or_by_clip() {
        assert_eq!(english("タイトル"), "Title");
        assert_eq!(english("雨音"), "Rain");
        assert_eq!(english("環境音"), "Ambient");
        // A text it does not know stays.
        assert_eq!(english("知らない"), "知らない");
        assert_eq!(effect_name("se_school_chime"), "School chime");
        assert_eq!(effect_name("se_unknown"), "se_unknown");
    }

    #[test]
    fn every_line_of_the_table_has_a_name() {
        for line in ENGLISH.lines().filter(|l| !l.starts_with('#')) {
            let (key, name) = line.split_once('\t').expect("a tab");
            assert!(!key.trim().is_empty() && !name.trim().is_empty(), "{line}");
        }
    }
}
