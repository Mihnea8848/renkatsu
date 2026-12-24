// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The games' own voice lines, read from their installs to be copied into a
//! project. AiComi's are read by [`crate::aicomi`]'s `voice_lines`; what
//! follows is Koikatsu's: every personality's lines of the H scenes and of the
//! everyday scenes, with the Japanese text the game shows for them.
//!
//! The H scenes' lines are text lists under `h/list/`, read as
//! `HVoiceCtrl` reads them (`LoadVoice`, `LoadBreathBase`,
//! `LoadShortBreath`): `personality_voice_<cNN>_<MM>_<KK>` for spoken
//! lines in voice mode `MM` (0 the scene's opening and turns, then
//! `HFlag.EMode` + 1; modes 7 and 8 read the files of 2 and 3, the ten
//! files `KK` of a mode read as one), `personality_breath_<cNN>_<MM>_00`
//! for breaths in `HFlag.EMode` `MM` (6 and 7 read 1 and 2) and
//! `personality_shortbreath_<cNN>_00`. A row gives an id, then one block
//! of cells per experience level of the heroine (four), each naming the
//! bundle, the clip and the words; the same clip often stands in several
//! levels, and is kept once. A later row of an id replaces an earlier
//! one, as the game's dictionary does.
//!
//! The everyday lines are in the ADV scenarios under
//! `adv/scenario/<cNN>/`: lists of commands, where a `Voice` command (17)
//! names the clip and the `Text` command (16) after it the words. A
//! `Voice` with no bundle plays from the bundle last named for that
//! voice. A scenario of a later bundle replaces the one of the same name
//! in an earlier bundle (`ADV.Program.FindADVBundleFilePath`).
//!
//! Reading every list and scenario takes a while, so the index is kept on
//! disk beside the game's other caches, read again only when the files it
//! came from change.

use crate::aicomi::animations::place;
use crate::aicomi::voice_lines;
use crate::dan_look::rows;
use rk_unityfs::class;
use rk_vfs::Game;
use serde::{Deserialize, Serialize};
use std::collections::{BTreeMap, HashMap, HashSet};
use std::path::{Path, PathBuf};

/// Which of the game's scenes a line comes from.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord, Serialize, Deserialize)]
pub enum Source {
    H,
    Everyday,
}

impl Source {
    pub const ALL: [Source; 2] = [Source::H, Source::Everyday];

    pub fn label(self) -> &'static str {
        match self {
            Source::H => "H",
            Source::Everyday => "Everyday",
        }
    }

    fn parse(s: &str) -> Option<Source> {
        Source::ALL.into_iter().find(|x| x.label() == s)
    }
}

/// What kind of list a line is from.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum Kind {
    /// A spoken line of an H scene.
    Voice,
    /// A breath of an H scene.
    Breath,
    /// A short breath of an H scene.
    ShortBreath,
    /// A line of an everyday scene.
    Talk,
}

/// One line.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Line {
    pub bundle: String,
    pub clip: String,
    /// What is said, as the game writes it, or in English already.
    pub text: String,
    pub kind: Kind,
    /// The H list's mode; -1 for everyday lines.
    pub mode: i32,
    /// The heroine's experience levels the line is said at, one bit each;
    /// 0 where the lists do not tell.
    pub levels: u8,
    /// The ADV scenario it is said in; empty for H lines.
    pub scenario: String,
}

impl Line {
    pub fn clip_ref(&self) -> crate::sound_cues::ClipRef {
        crate::sound_cues::ClipRef {
            bundle: self.bundle.clone(),
            name: self.clip.clone(),
        }
    }

    /// What is said in English, when Renkatsu has it.
    pub fn english(&self) -> Option<&str> {
        crate::voices::has_english(&self.text).then(|| crate::voices::english(&self.text))
    }

    /// What is said in English: Renkatsu's own, else the install's
    /// translation when given.
    pub fn english_with<'a>(&'a self, tr: Option<&'a crate::translations::Translations>) -> Option<&'a str> {
        self.english().or_else(|| tr.and_then(|t| t.of_line(self)))
    }
}

/// The lines of one situation, in the game's order.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Situation {
    /// Stable within a personality and source, such as `voice_03`.
    pub key: String,
    pub label: String,
    pub lines: Vec<Line>,
}

/// One personality's lines.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Personality {
    /// Its voice ([`crate::recordings`]).
    pub number: i32,
    /// Its folder name, `c00` or `c-1`.
    pub folder: String,
    pub h: Vec<Situation>,
    pub everyday: Vec<Situation>,
}

impl Personality {
    pub fn situations(&self, source: Source) -> &[Situation] {
        match source {
            Source::H => &self.h,
            Source::Everyday => &self.everyday,
        }
    }

    /// How many lines it has from a source.
    pub fn count(&self, source: Source) -> usize {
        self.situations(source).iter().map(|s| s.lines.len()).sum()
    }
}

/// Every personality's lines.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct GameVoiceIndex {
    pub personalities: Vec<Personality>,
}

/// The voice modes with lists of their own, and what they are called.
/// Modes 7 and 8 read the lists of 2 and 3.
const VOICE_MODES: [(i32, &str); 9] = [
    (0, "General"),
    (1, "Caress"),
    (2, "Service"),
    (3, "Intercourse"),
    (4, "Masturbation"),
    (5, "Peeping"),
    (6, "Lesbian"),
    (9, "Two-partner service"),
    (10, "Two-partner intercourse"),
];

/// The breath modes (`HFlag.EMode`) with lists of their own; 6 and 7 read
/// the lists of 1 and 2.
const BREATH_MODES: [(i32, &str); 8] = [
    (0, "Caress breaths"),
    (1, "Service breaths"),
    (2, "Intercourse breaths"),
    (3, "Masturbation breaths"),
    (4, "Peeping breaths"),
    (5, "Lesbian breaths"),
    (8, "Two-partner service breaths"),
    (9, "Two-partner intercourse breaths"),
];

/// How many experience levels a row has a block for.
const LEVELS: usize = 4;

/// The lines of an H list whose rows are an id, `first - 1` more cells,
/// then a block of `width` cells per level with the bundle `path_at`
/// cells into it, the clip and the words after it. A block with no
/// bundle has no line at that level. Each clip is kept once, with every
/// level it stands in.
pub fn parse_list(text: &str, first: usize, width: usize, path_at: usize, kind: Kind, mode: i32) -> Vec<Line> {
    type Block = (String, String, String);
    let mut by_id: BTreeMap<i32, [Option<Block>; LEVELS]> = BTreeMap::new();
    for row in rows(text) {
        let Ok(id) = row.first().copied().unwrap_or_default().trim().parse::<i32>() else {
            continue;
        };
        let cell = |i: usize| row.get(i).map(|c| c.trim().to_owned()).unwrap_or_default();
        let levels = by_id.entry(id).or_default();
        for (level, slot) in levels.iter_mut().enumerate() {
            let at = first + level * width + path_at;
            let bundle = cell(at);
            *slot = (!bundle.is_empty()).then(|| (bundle, cell(at + 1), cell(at + 2)));
        }
    }
    let mut out: Vec<Line> = Vec::new();
    let mut seen: HashMap<(String, String), usize> = HashMap::new();
    for levels in by_id.values() {
        for (level, block) in levels.iter().enumerate() {
            let Some((bundle, clip, words)) = block else { continue };
            if clip.is_empty() {
                continue;
            }
            match seen.get(&(bundle.clone(), clip.clone())) {
                Some(&i) => out[i].levels |= 1 << level,
                None => {
                    seen.insert((bundle.clone(), clip.clone()), out.len());
                    out.push(Line {
                        bundle: bundle.clone(),
                        clip: clip.clone(),
                        text: words.clone(),
                        kind,
                        mode,
                        levels: 1 << level,
                        scenario: String::new(),
                    });
                }
            }
        }
    }
    out
}

/// A spoken-line list (`LoadVoice`): an id, then per level a priority,
/// the bundle, clip and words, 15 conditions and four more cells.
pub fn parse_voice(text: &str, mode: i32) -> Vec<Line> {
    parse_list(text, 1, 23, 1, Kind::Voice, mode)
}

/// A breath list (`LoadBreathBase`): an id and a group, then per level
/// the bundle, clip and words and six more cells.
pub fn parse_breath(text: &str, mode: i32) -> Vec<Line> {
    parse_list(text, 2, 9, 0, Kind::Breath, mode)
}

/// A short-breath list (`LoadShortBreath`): an id, then per level the
/// bundle, clip and words and two more cells.
pub fn parse_short_breath(text: &str) -> Vec<Line> {
    parse_list(text, 1, 5, 0, Kind::ShortBreath, -1)
}

/// The lines a scenario's commands say in a personality's own voice
/// (whose bundles are under `own`): each `Voice` command's clips with the words of the `Text`
/// command after it. A text the player says is not hers.
pub fn scenario_lines(commands: &[(i64, Vec<String>)], own: &str, scenario: &str) -> Vec<Line> {
    let mut last_bundle: HashMap<String, String> = HashMap::new();
    let mut pending: Vec<(String, String)> = Vec::new();
    let mut out = Vec::new();
    for (command, args) in commands {
        match command {
            17 => {
                pending.clear();
                // Groups of five: number, bundle, clip, personality, pitch.
                let mut at = 0;
                while args.get(at).is_some_and(|a| !a.is_empty()) {
                    let get = |i: usize| args.get(at + i).map(|s| s.trim().to_owned()).unwrap_or_default();
                    let (no, mut bundle, clip, personality) = (get(0), get(1), get(2), get(3));
                    let voice = if personality.is_empty() {
                        format!("no {no}")
                    } else {
                        personality
                    };
                    if bundle.is_empty() {
                        bundle = last_bundle.get(&voice).cloned().unwrap_or_default();
                    } else {
                        last_bundle.insert(voice, bundle.clone());
                    }
                    if !clip.is_empty() && bundle.to_lowercase().starts_with(own) {
                        pending.push((bundle, clip));
                    }
                    at += 5;
                }
            }
            16 if !pending.is_empty() => {
                let speaker = args.first().map(String::as_str).unwrap_or_default();
                if speaker.contains("[P") {
                    continue;
                }
                let words = args.get(1).cloned().unwrap_or_default();
                for (bundle, clip) in pending.drain(..) {
                    out.push(Line {
                        bundle,
                        clip,
                        text: words.clone(),
                        kind: Kind::Talk,
                        mode: -1,
                        levels: 0,
                        scenario: scenario.to_owned(),
                    });
                }
            }
            _ => {}
        }
    }
    out
}

/// The situation an everyday scenario belongs to, by its number: the
/// school days' scenarios first, then dates and the wedding of the
/// lovers' scenarios; named ones apart.
pub fn everyday_situation(scenario: &str) -> (&'static str, &'static str) {
    match scenario.parse::<i32>() {
        Ok(0..=99) => ("school", "School"),
        Ok(100..=999) => ("dates", "Dates"),
        Ok(1000..=1099) => ("wedding", "Wedding"),
        _ => ("other", "Other"),
    }
}

/// The number a personality's folder stands for: `c07` 7, `c-1` -1.
pub fn folder_number(folder: &str) -> Option<i32> {
    folder.strip_prefix('c')?.parse().ok()
}

/// The order personalities show in: as the shared list has them, one's
/// second voice after its first, then the games' own characters.
fn order(number: i32) -> (usize, i32) {
    let voice = i64::from(number);
    let list = &crate::profile::PERSONALITIES;
    let at = list.iter().position(|(w, _)| crate::recordings::speaks(voice, w));
    (at.unwrap_or(list.len()), number.abs())
}

/// The H list files of every personality, by lower-case name, each the
/// texts of the bundles that have it in name order (`LoadAllListText`).
fn h_lists(game: &Game) -> HashMap<String, String> {
    let mut paths: Vec<&String> = game
        .assets
        .index
        .bundles
        .keys()
        .filter(|p| p.starts_with("h/list/") && p.ends_with(".unity3d"))
        .collect();
    paths.sort();
    let mut out: HashMap<String, String> = HashMap::new();
    for path in paths {
        let Some(bundle) = game.assets.bundles(path).into_iter().next() else {
            continue;
        };
        for f in &bundle.files {
            for info in f.sf.objects_of(class::TEXT_ASSET) {
                let Some(name) = f.sf.name(info).map(|n| n.to_lowercase()) else {
                    continue;
                };
                if !name.starts_with("personality_") {
                    continue;
                }
                let Some(text) = f.sf.read(info).ok().and_then(|o| o.str("m_Script").map(str::to_owned)) else {
                    continue;
                };
                let all = out.entry(name).or_default();
                all.push_str(&text);
                if !all.ends_with('\n') {
                    all.push('\n');
                }
            }
        }
    }
    out
}

/// A personality's H situations from the list files. The game's own
/// characters' lists say the lines of a personality's folder: only the
/// lines of the personality's own folder are its own.
fn h_situations(lists: &HashMap<String, String>, folder: &str) -> Vec<Situation> {
    let own = format!("sound/data/pcm/{folder}/");
    let mine = |mut lines: Vec<Line>| {
        lines.retain(|l| l.bundle.to_lowercase().starts_with(&own));
        lines
    };
    let mut out = Vec::new();
    for (mode, label) in VOICE_MODES {
        let text: String = (0..10)
            .filter_map(|kk| lists.get(&format!("personality_voice_{folder}_{mode:02}_{kk:02}")))
            .map(String::as_str)
            .collect();
        let lines = mine(parse_voice(&text, mode));
        if !lines.is_empty() {
            out.push(Situation {
                key: format!("voice_{mode:02}"),
                label: label.to_owned(),
                lines,
            });
        }
    }
    for (mode, label) in BREATH_MODES {
        let Some(text) = lists.get(&format!("personality_breath_{folder}_{mode:02}_00")) else {
            continue;
        };
        let lines = mine(parse_breath(text, mode));
        if !lines.is_empty() {
            out.push(Situation {
                key: format!("breath_{mode:02}"),
                label: label.to_owned(),
                lines,
            });
        }
    }
    if let Some(text) = lists.get(&format!("personality_shortbreath_{folder}_00")) {
        let lines = mine(parse_short_breath(text));
        if !lines.is_empty() {
            out.push(Situation {
                key: "shortbreath".to_owned(),
                label: "Short breaths".to_owned(),
                lines,
            });
        }
    }
    out
}

/// A scenario's commands, as `(command, args)`.
pub(crate) type Commands = Vec<(i64, Vec<String>)>;

/// A scenario's commands, read from its object.
fn commands(o: &rk_unityfs::UObject) -> Option<Commands> {
    let list = o.array("list")?;
    Some(
        list.iter()
            .filter_map(|e| {
                let e = e.as_object()?;
                let args = e
                    .array("_args")
                    .unwrap_or_default()
                    .iter()
                    .map(|a| a.as_str().unwrap_or_default().to_owned())
                    .collect();
                Some((e.i64("_command")?, args))
            })
            .collect(),
    )
}

/// A personality's everyday situations from its ADV scenarios.
fn everyday_situations(game: &Game, folder: &str) -> Vec<Situation> {
    let prefix = format!("adv/scenario/{folder}/");
    let own = format!("sound/data/pcm/{folder}/");
    let mut paths: Vec<&String> = game
        .assets
        .index
        .bundles
        .keys()
        .filter(|p| p.starts_with(&prefix) && p.ends_with(".unity3d"))
        .collect();
    // A later bundle's scenario stands in for an earlier one's.
    paths.sort();
    paths.reverse();
    let mut scenarios: BTreeMap<(i64, String), Commands> = BTreeMap::new();
    let mut taken: HashSet<String> = HashSet::new();
    for path in paths {
        let Some(bundle) = game.assets.bundles(path).into_iter().next() else {
            continue;
        };
        for f in &bundle.files {
            for info in f.sf.objects_of(class::MONO_BEHAVIOUR) {
                let Some(name) = f.sf.name(info) else { continue };
                if taken.contains(&name) {
                    continue;
                }
                let Some(list) = f.sf.read(info).ok().and_then(|o| commands(&o)) else {
                    continue;
                };
                taken.insert(name.clone());
                let number = name.parse::<i64>().unwrap_or(i64::MAX);
                scenarios.insert((number, name), list);
            }
        }
    }
    let mut situations: Vec<Situation> = Vec::new();
    let mut seen: HashSet<(String, String)> = HashSet::new();
    for ((_, name), list) in scenarios {
        let (key, label) = everyday_situation(&name);
        for line in scenario_lines(&list, &own, &name) {
            if !seen.insert((line.bundle.to_lowercase(), line.clip.clone())) {
                continue;
            }
            match situations.iter_mut().find(|s| s.key == key) {
                Some(s) => s.lines.push(line),
                None => situations.push(Situation {
                    key: key.to_owned(),
                    label: label.to_owned(),
                    lines: vec![line],
                }),
            }
        }
    }
    let rank = |k: &str| ["school", "dates", "wedding", "other"].iter().position(|x| *x == k);
    situations.sort_by_key(|s| rank(&s.key));
    situations
}

/// What the index was read from: every list and scenario bundle, by
/// where it is and its size and time.
/// Files read besides are in `more`.
fn fingerprint(game: &Game, more: &[PathBuf]) -> u64 {
    let index = &game.assets.index;
    let mut paths: Vec<&String> = index
        .bundles
        .keys()
        .filter(|p| {
            ["h/list/", "adv/scenario/", "adv/scene/"]
                .iter()
                .any(|d| p.starts_with(d))
        })
        .collect();
    paths.sort();
    let mut h = crate::names::fnv1a64(&format!("v{VERSION}"));
    let mut mix = |s: &str| {
        for b in s.bytes().chain([0]) {
            h = (h ^ u64::from(b)).wrapping_mul(0x0100_0000_01b3);
        }
    };
    let stamp = |file: &Path| {
        let meta = file.metadata().ok()?;
        let time = meta.modified().ok()?.duration_since(std::time::UNIX_EPOCH).ok();
        Some(format!("{}:{}", meta.len(), time.map_or(0, |d| d.as_secs())))
    };
    for file in more {
        mix(&stamp(file).unwrap_or_default());
    }
    for path in paths {
        mix(path);
        for loc in &index.bundles[path] {
            let file = match loc.mod_idx {
                Some(m) => index.mods.get(m as usize).map(|m| index.game_dir.join(&m.path)),
                None => index.roots.get(loc.root as usize).map(|r| r.join(&loc.path)),
            };
            let stamp = file.and_then(|f| stamp(&f)).unwrap_or_default();
            mix(&format!("{:?}/{}/{}/{stamp}", loc.mod_idx, loc.root, loc.path));
        }
    }
    h
}

/// The cache's layout; a change reads the index again.
const VERSION: u32 = 3;

#[derive(Serialize, Deserialize)]
struct Cache {
    version: u32,
    fingerprint: u64,
    index: GameVoiceIndex,
}

impl GameVoiceIndex {
    /// Reads every personality's lines from Koikatsu.
    pub fn read(game: &Game) -> GameVoiceIndex {
        use rayon::prelude::*;
        let lists = h_lists(game);
        let mut folders: HashSet<String> = HashSet::new();
        for name in lists.keys() {
            // personality_<kind>_<folder>_...
            if let Some(folder) = name.split('_').nth(2).filter(|f| folder_number(f).is_some()) {
                folders.insert(folder.to_owned());
            }
        }
        for path in game.assets.index.bundles.keys() {
            if let Some(folder) = path.strip_prefix("adv/scenario/").and_then(|r| r.split('/').next()) {
                if folder_number(folder).is_some() {
                    folders.insert(folder.to_owned());
                }
            }
        }
        let mut folders: Vec<String> = folders.into_iter().collect();
        folders.sort_by_key(|f| folder_number(f).map(order));
        let personalities: Vec<Personality> = folders
            .par_iter()
            .filter_map(|folder| {
                let number = folder_number(folder)?;
                let p = Personality {
                    number,
                    folder: folder.clone(),
                    h: h_situations(&lists, folder),
                    everyday: everyday_situations(game, folder),
                };
                (!p.h.is_empty() || !p.everyday.is_empty()).then_some(p)
            })
            .collect();
        GameVoiceIndex { personalities }
    }

    /// Every line of both games, each game's from its cache when its files
    /// are as they were, else read anew and kept.
    pub fn load(game: &Game) -> GameVoiceIndex {
        let mut index = GameVoiceIndex::cached(game, &[], || GameVoiceIndex::read(game));
        let aicomi = crate::aicomi::voices::installed().then(crate::aicomi::shared);
        if let Some(Ok(install)) = aicomi {
            let words = voice_lines::word_files(&install.dir);
            let read = || GameVoiceIndex {
                personalities: voice_lines::read(&install),
            };
            let own = GameVoiceIndex::cached(&install.game, &words, read);
            index.personalities.extend(own.personalities);
            index.personalities.sort_by_key(|p| order(p.number));
        }
        index
    }

    fn cached(game: &Game, more: &[PathBuf], read: impl FnOnce() -> GameVoiceIndex) -> GameVoiceIndex {
        let file = rk_vfs::index::cache_file(&game.assets.index.game_dir, "game_voices");
        let print = fingerprint(game, more);
        if let Some(index) = GameVoiceIndex::load_from(&file, print) {
            return index;
        }
        let index = read();
        index.save_to(&file, print);
        index
    }

    /// The index kept at `file`, when it was made from files of this
    /// fingerprint.
    pub fn load_from(file: &Path, fingerprint: u64) -> Option<GameVoiceIndex> {
        let bytes = std::fs::read(file).ok()?;
        let cache: Cache = rmp_serde::from_slice(&bytes).ok()?;
        (cache.version == VERSION && cache.fingerprint == fingerprint).then_some(cache.index)
    }

    /// Keeps the index at `file`; a cache that cannot be written is only
    /// read again next time.
    pub fn save_to(&self, file: &Path, fingerprint: u64) {
        let cache = Cache {
            version: VERSION,
            fingerprint,
            index: self.clone(),
        };
        if let Some(dir) = file.parent() {
            let _ = std::fs::create_dir_all(dir);
        }
        if let Ok(bytes) = rmp_serde::to_vec(&cache) {
            let _ = std::fs::write(file, bytes);
        }
    }

    pub fn personality(&self, number: i32) -> Option<&Personality> {
        self.personalities.iter().find(|p| p.number == number)
    }

    pub fn is_empty(&self) -> bool {
        self.personalities.is_empty()
    }

    /// How many lines there are in all.
    pub fn len(&self) -> usize {
        self.personalities
            .iter()
            .map(|p| p.count(Source::H) + p.count(Source::Everyday))
            .sum()
    }
}

/// What an imported line's file says of where it came from: kept in the
/// file's own tags, so that it travels with the file.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VoiceTags {
    /// The game's words, or English already.
    pub text: String,
    /// Whose voice it is, and its name.
    pub personality: i32,
    pub personality_name: String,
    pub source: Source,
    pub situation: String,
    /// The game's bundle and clip.
    pub bundle: String,
    pub clip: String,
}

impl VoiceTags {
    /// The tags as a file holds them.
    pub fn to_tags(&self) -> Vec<(&'static str, String)> {
        vec![
            ("TITLE", self.text.clone()),
            ("ARTIST", self.personality_name.clone()),
            ("ALBUM", format!("{} {}", self.source.label(), self.situation)),
            ("RENKATSU_PERSONALITY", crate::recordings::word(self.personality.into())),
            ("RENKATSU_SOURCE", self.source.label().to_owned()),
            ("RENKATSU_SITUATION", self.situation.clone()),
            ("RENKATSU_ORIGIN", format!("{}|{}", self.bundle, self.clip)),
        ]
    }

    /// The tags read back from a file's; none for a file that is not an
    /// imported line.
    pub fn from_tags(tags: &[(String, String)]) -> Option<VoiceTags> {
        let get = |k: &str| tags.iter().find(|(key, _)| key == k).map(|(_, v)| v.clone());
        let (bundle, clip) = get("RENKATSU_ORIGIN")?
            .split_once('|')
            .map(|(b, c)| (b.to_owned(), c.to_owned()))?;
        Some(VoiceTags {
            text: get("TITLE").unwrap_or_default(),
            personality: crate::recordings::voice(&get("RENKATSU_PERSONALITY")?)? as i32,
            personality_name: get("ARTIST").unwrap_or_default(),
            source: Source::parse(&get("RENKATSU_SOURCE")?)?,
            situation: get("RENKATSU_SITUATION").unwrap_or_default(),
            bundle,
            clip,
        })
    }

    /// The tags of an Ogg or WAV file's bytes.
    pub fn of_file(bytes: &[u8]) -> Option<VoiceTags> {
        let tags = if bytes.starts_with(b"OggS") {
            rk_audio::ogg::tags(bytes)
        } else if bytes.starts_with(b"RIFF") {
            rk_audio::wav::tags(bytes)
        } else {
            return None;
        };
        VoiceTags::from_tags(&tags)
    }

    /// The words in English, when Renkatsu has them, else the game's.
    pub fn english(&self) -> &str {
        crate::voices::english(&self.text)
    }
}

/// A line's clip as a file of its own, with its tags: the bank's audio
/// as an Ogg Vorbis file as it is, else decoded into a WAV file. Gives
/// the bytes and the file's extension.
pub fn clip_file(game: &Game, line: &Line, tags: &VoiceTags) -> anyhow::Result<(Vec<u8>, &'static str)> {
    let place = place(game, &line.bundle)?;
    let assets = &place.game().assets;
    let obj = assets
        .find(place.bundle(), &line.clip, Some(class::AUDIO_CLIP), None)
        .ok_or_else(|| anyhow::anyhow!("no audio clip {} in {}", line.clip, line.bundle))?;
    let (_, bytes) = assets.audio_bytes(&obj)?;
    let owned = tags.to_tags();
    let tags: Vec<(&str, &str)> = owned.iter().map(|(k, v)| (*k, v.as_str())).collect();
    if let Ok(ogg) = rk_audio::ogg::from_fsb(&bytes, &tags) {
        return Ok((ogg, "ogg"));
    }
    let decoded = rk_audio::decode(&bytes).map_err(|e| anyhow::anyhow!("{} cannot be read: {e}", line.clip))?;
    Ok((rk_audio::wav::encode_tagged(&decoded, &tags), "wav"))
}

/// How many bytes a line's clip holds in the game, read from its clip's
/// header; about what its file takes once imported.
pub fn clip_bytes(game: &Game, line: &Line) -> Option<u64> {
    let place = place(game, &line.bundle).ok()?;
    let assets = &place.game().assets;
    let obj = assets.find(place.bundle(), &line.clip, Some(class::AUDIO_CLIP), None)?;
    let clip = rk_unityfs::objects::AudioClip::read(&obj.read().ok()?).ok()?;
    clip.resource.map(|r| r.size)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A voice row: an id, then four blocks of a priority, the bundle,
    /// clip and words, 15 empty conditions and four cells.
    fn voice_row(id: i32, blocks: [Option<(&str, &str)>; 4]) -> String {
        let mut cells = vec![id.to_string()];
        for block in blocks {
            cells.push("0".to_owned());
            match block {
                Some((clip, words)) => {
                    cells.push("sound/data/pcm/c00/h/00_00.unity3d".to_owned());
                    cells.push(clip.to_owned());
                    cells.push(words.to_owned());
                }
                None => cells.extend([String::new(), String::new(), String::new()]),
            }
            cells.extend(std::iter::repeat_n(String::new(), 15));
            cells.extend(["0", "1", "0", "17"].map(str::to_owned));
        }
        assert_eq!(cells.len(), 93);
        cells.join("\t")
    }

    #[test]
    fn an_h_list_keeps_each_clip_once_with_its_levels() {
        let text = [
            voice_row(
                0,
                [
                    Some(("a0", "あ")),
                    Some(("a1", "い")),
                    Some(("a2", "う")),
                    Some(("a3", "え")),
                ],
            ),
            voice_row(1, [None, Some(("b1", "か")), Some(("b2", "き")), Some(("b3", "く"))]),
            // The same clip at the first two levels.
            voice_row(
                3,
                [
                    Some(("c0", "さ")),
                    Some(("c0", "さ")),
                    Some(("c2", "し")),
                    Some(("c3", "す")),
                ],
            ),
        ]
        .join("\r\n");
        // The list again, as a second bundle repeats it.
        let text = format!("{text}\n{text}\n");
        let lines = parse_voice(&text, 3);
        let clips: Vec<&str> = lines.iter().map(|l| l.clip.as_str()).collect();
        assert_eq!(clips, ["a0", "a1", "a2", "a3", "b1", "b2", "b3", "c0", "c2", "c3"]);
        let c0 = lines.iter().find(|l| l.clip == "c0").unwrap();
        assert_eq!(
            (c0.levels, c0.text.as_str(), c0.mode, c0.kind),
            (0b11, "さ", 3, Kind::Voice)
        );
        assert_eq!(lines[0].bundle, "sound/data/pcm/c00/h/00_00.unity3d");
    }

    #[test]
    fn a_later_row_of_an_id_replaces_it() {
        let text = format!(
            "{}\n{}\n",
            voice_row(0, [Some(("old", "x")), None, None, None]),
            voice_row(0, [Some(("new", "y")), None, None, None])
        );
        let clips: Vec<String> = parse_voice(&text, 0).into_iter().map(|l| l.clip).collect();
        assert_eq!(clips, ["new"]);
    }

    #[test]
    fn breath_and_short_breath_rows_read_their_blocks() {
        let b = "sound/data/pcm/c00/h/00_00.unity3d";
        let mut breath = vec!["0".to_owned(), "1".to_owned()];
        for level in 0..4 {
            breath.extend([b.to_owned(), format!("h_ko_{level}"), "はぁ".to_owned()]);
            breath.extend(std::iter::repeat_n("0".to_owned(), 6));
        }
        let lines = parse_breath(&breath.join("\t"), 2);
        assert_eq!(lines.len(), 4);
        assert_eq!(lines[3].clip, "h_ko_3");
        let mut short = vec!["5".to_owned()];
        for _ in 0..4 {
            short.extend([
                b.to_owned(),
                "h_ko_s".to_owned(),
                "んっ".to_owned(),
                "0".to_owned(),
                "1".to_owned(),
            ]);
        }
        let lines = parse_short_breath(&short.join("\t"));
        assert_eq!(lines.len(), 1);
        assert_eq!((lines[0].levels, lines[0].kind), (0b1111, Kind::ShortBreath));
    }

    fn cmd(c: i64, args: &[&str]) -> (i64, Vec<String>) {
        (c, args.iter().map(|a| (*a).to_owned()).collect())
    }

    #[test]
    fn an_adv_voice_takes_the_words_after_it() {
        let commands = [
            cmd(44, &["Out", "", "", "", "none"]),
            cmd(17, &["0", "sound/data/pcm/c00/adv/00.unity3d", "adv_ev_00_136"]),
            cmd(16, &["[H名]", "「ねぇ」"]),
            cmd(16, &["[P名]", "「どこ？」"]),
            // No bundle: the one last named for this voice.
            cmd(17, &["0", "", "adv_ev_00_137"]),
            cmd(19, &["0", "微笑"]),
            cmd(16, &["[H名]", "「ようやく」"]),
            // Another personality's clip is not hers, nor one without a
            // bundle of its own.
            cmd(17, &["0", "sound/data/pcm/c-100/adv/20.unity3d", "mob_1"]),
            cmd(16, &["[H名]", "「モブ」"]),
            cmd(17, &["0", "callBundle", "callName0"]),
            cmd(16, &["[H名]", "「ねぇ、[Pあだ名]」"]),
            // A voice the player answers keeps waiting for her words.
            cmd(17, &["0", "sound/data/pcm/c00/adv/20.unity3d", "adv_luv_00_001"]),
            cmd(16, &["[P名]", "「うん」"]),
            cmd(16, &["[H名]", "「ふふ」"]),
        ];
        let lines = scenario_lines(&commands, "sound/data/pcm/c00/", "69");
        let got: Vec<(&str, &str, &str)> = lines
            .iter()
            .map(|l| (l.bundle.as_str(), l.clip.as_str(), l.text.as_str()))
            .collect();
        assert_eq!(
            got,
            [
                ("sound/data/pcm/c00/adv/00.unity3d", "adv_ev_00_136", "「ねぇ」"),
                ("sound/data/pcm/c00/adv/00.unity3d", "adv_ev_00_137", "「ようやく」"),
                ("sound/data/pcm/c00/adv/20.unity3d", "adv_luv_00_001", "「ふふ」"),
            ]
        );
        assert!(lines.iter().all(|l| l.scenario == "69" && l.kind == Kind::Talk));
    }

    #[test]
    fn everyday_scenarios_fall_in_situations_by_number() {
        assert_eq!(everyday_situation("69").1, "School");
        assert_eq!(everyday_situation("502").1, "Dates");
        assert_eq!(everyday_situation("1003").1, "Wedding");
        assert_eq!(everyday_situation("masturbation").1, "Other");
        assert_eq!(folder_number("c07"), Some(7));
        assert_eq!(folder_number("c-10"), Some(-10));
        assert_eq!(folder_number("common"), None);
    }

    fn sample() -> GameVoiceIndex {
        GameVoiceIndex {
            personalities: vec![Personality {
                number: 0,
                folder: "c00".to_owned(),
                h: vec![Situation {
                    key: "voice_00".to_owned(),
                    label: "General".to_owned(),
                    lines: parse_voice(&voice_row(0, [Some(("a", "あ")), None, None, None]), 0),
                }],
                everyday: Vec::new(),
            }],
        }
    }

    #[test]
    fn the_index_cache_reads_back_only_for_its_files() {
        let dir = std::env::temp_dir().join(format!("renkatsu-game-voices-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let file = dir.join("game_voices.bin");
        let index = sample();
        index.save_to(&file, 42);
        assert_eq!(GameVoiceIndex::load_from(&file, 42), Some(index.clone()));
        assert_eq!(GameVoiceIndex::load_from(&file, 43), None);
        assert_eq!(index.len(), 1);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn tags_read_back() {
        let tags = VoiceTags {
            text: "「ねぇ」".to_owned(),
            personality: -1,
            personality_name: "School nurse".to_owned(),
            source: Source::Everyday,
            situation: "School".to_owned(),
            bundle: "sound/data/pcm/c-1/adv/00.unity3d".to_owned(),
            clip: "adv_ev_x_001".to_owned(),
        };
        let written: Vec<(String, String)> = tags.to_tags().into_iter().map(|(k, v)| (k.to_owned(), v)).collect();
        assert_eq!(VoiceTags::from_tags(&written), Some(tags));
        assert_eq!(VoiceTags::from_tags(&[("TITLE".to_owned(), "x".to_owned())]), None);
    }

    #[test]
    fn the_games_lines_of_c00_are_counted() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let started = std::time::Instant::now();
        let index = GameVoiceIndex::read(&game);
        let Some(c00) = index.personality(0) else {
            eprintln!("skipped: no voice lists");
            return;
        };
        eprintln!(
            "read in {:.1} s: {} personalities, {} lines",
            started.elapsed().as_secs_f32(),
            index.personalities.len(),
            index.len()
        );
        for p in &index.personalities {
            eprintln!(
                "  {}: H {}, Everyday {}",
                p.folder,
                p.count(Source::H),
                p.count(Source::Everyday)
            );
        }
        for s in c00.h.iter().chain(&c00.everyday) {
            eprintln!("  c00 {}: {}", s.label, s.lines.len());
        }
        assert!(c00.count(Source::H) > 1000, "{}", c00.count(Source::H));
        assert!(c00.count(Source::Everyday) > 300, "{}", c00.count(Source::Everyday));
        let first = &c00.h[0].lines[0];
        assert!(first.bundle.starts_with("sound/data/pcm/c00/"), "{}", first.bundle);
        assert!(!first.text.is_empty());
        // A line's clip becomes a file that plays and says where it is from.
        let tags = VoiceTags {
            text: first.text.clone(),
            personality: 0,
            personality_name: "Sexy".to_owned(),
            source: Source::H,
            situation: c00.h[0].label.clone(),
            bundle: first.bundle.clone(),
            clip: first.clip.clone(),
        };
        let (bytes, ext) = clip_file(&game, first, &tags).unwrap();
        assert_eq!(ext, "ogg");
        assert_eq!(VoiceTags::of_file(&bytes), Some(tags));
        let from_file = rk_audio::decode(&bytes).unwrap();
        let obj = game
            .assets
            .find(&first.bundle, &first.clip, Some(class::AUDIO_CLIP), None)
            .unwrap();
        let from_game = rk_audio::decode(&game.assets.audio_bytes(&obj).unwrap().1).unwrap();
        assert_eq!(from_file.samples.len(), from_game.samples.len());
        assert_eq!(from_file.samples[..], from_game.samples[..]);
    }
}
