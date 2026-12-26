// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The English the user's Koikatsu install already has for the game's
//! texts, read from XUnity AutoTranslator's translation files and never
//! shipped: the packs under `BepInEx/Translation/en/RedirectedResources/
//! assets` (folders and zips, files such as
//! `abdata/h/list/00_00/personality_voice_c00_00_00/translation.txt`) and
//! the general texts in `BepInEx/Translation/en/Text`.
//!
//! A file holds `Japanese=English` lines in UTF-8 with a byte order mark;
//! blank lines, `//` lines (untranslated texts) and `r:` or `sr:` regular
//! expressions are skipped, `\n`, `\r`, `\\` and `\=` are escapes.
//! AutoTranslator reads the packs in alphabetical order of their paths
//! and a later one replaces an earlier one's translation of a text. Only
//! the personalities' voice lines (`h/list/*/personality_*` and
//! `adv/scenario/cNN`) are kept from the packs. A text is looked up with
//! the translation of the same asset preferred, then of the same
//! personality, then any, then the general texts.
//!
//! Reading takes a while, so the table is kept on disk beside the game's
//! other caches, read again only when the translation files change.

use crate::game_voices::{Kind, Line, VoiceTags};
use rayon::prelude::*;
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::io::Read;
use std::path::{Path, PathBuf};

/// The `(Japanese, English)` pairs of a translation file, in file order.
pub fn parse(text: &str) -> Vec<(String, String)> {
    let text = text.strip_prefix('\u{feff}').unwrap_or(text);
    let mut out = Vec::new();
    for line in text.lines() {
        let line = line.trim_end_matches('\r');
        if line.trim().is_empty() || line.starts_with("//") || line.starts_with("r:") || line.starts_with("sr:") {
            continue;
        }
        let Some(at) = split_at_equals(line) else { continue };
        let (key, value) = (unescape(&line[..at]), unescape(&line[at + 1..]));
        // AutoTranslator marks the texts it has redirected with this.
        let value: String = value.chars().filter(|&c| c != '\u{180e}').collect();
        if key.is_empty() || value.trim().is_empty() {
            continue;
        }
        out.push((key, value));
    }
    out
}

/// Where the first `=` not escaped by a backslash is.
fn split_at_equals(line: &str) -> Option<usize> {
    let mut escaped = false;
    for (i, c) in line.char_indices() {
        match c {
            '\\' => escaped = !escaped,
            '=' if !escaped => return Some(i),
            _ => escaped = false,
        }
    }
    None
}

fn unescape(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut chars = s.chars();
    while let Some(c) = chars.next() {
        if c != '\\' {
            out.push(c);
            continue;
        }
        match chars.next() {
            Some('n') => out.push('\n'),
            Some('r') => out.push('\r'),
            Some('=') => out.push('='),
            Some('\\') => out.push('\\'),
            Some(other) => {
                out.push('\\');
                out.push(other);
            }
            None => out.push('\\'),
        }
    }
    out
}

/// A translation file's place in the game's assets, without `abdata/`,
/// its file name and case: `h/list/00_00/personality_voice_c00_00_00`.
/// `None` for files of no voice line.
fn asset_of(path: &str) -> Option<String> {
    let lower = path.replace('\\', "/").to_lowercase();
    let dir = lower.rsplit_once('/')?.0;
    let dir = dir.strip_prefix("abdata/").unwrap_or(dir);
    let voice = dir.starts_with("h/list/") && dir.rsplit('/').next().is_some_and(|a| a.starts_with("personality_"));
    let scenario = dir
        .strip_prefix("adv/scenario/c")
        .is_some_and(|r| r.starts_with(|c: char| c.is_ascii_digit() || c == '-'));
    (voice || scenario).then(|| dir.to_owned())
}

/// The English of the game's texts.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct Translations {
    paths: Vec<String>,
    /// By Japanese text: each asset's translation, in the order the packs
    /// were read.
    by_text: HashMap<String, Vec<(u32, String)>>,
    /// The general texts' translations.
    general: HashMap<String, String>,
}

impl Translations {
    pub fn is_empty(&self) -> bool {
        self.by_text.is_empty() && self.general.is_empty()
    }

    pub fn len(&self) -> usize {
        self.by_text.len() + self.general.len()
    }

    /// Adds the pairs of a file of `asset` (empty for a general text),
    /// replacing what an earlier one said.
    pub fn add(&mut self, asset: &str, pairs: Vec<(String, String)>) {
        if asset.is_empty() {
            self.general.extend(pairs);
            return;
        }
        let id = match self.paths.iter().rposition(|p| p == asset) {
            Some(i) => i as u32,
            None => {
                self.paths.push(asset.to_owned());
                (self.paths.len() - 1) as u32
            }
        };
        for (jp, en) in pairs {
            let list = self.by_text.entry(jp).or_default();
            list.retain(|(p, _)| *p != id);
            list.push((id, en));
        }
    }

    /// The English of `text`: the asset whose path holds `specific`
    /// first, then one holding `_{folder}_` or `/{folder}/`, then any,
    /// then the general texts. A later pack's translation wins in each.
    pub fn english(&self, text: &str, specific: Option<&str>, folder: &str) -> Option<&str> {
        let found = self
            .by_text
            .get(text)
            .or_else(|| self.by_text.get(text.trim()))
            .map(|v| v.as_slice())
            .unwrap_or_default();
        let pick = |has: &dyn Fn(&str) -> bool| {
            found
                .iter()
                .rev()
                .find(|(p, _)| has(&self.paths[*p as usize]))
                .map(|(_, e)| e.as_str())
        };
        if let Some(s) = specific {
            if let Some(e) = pick(&|p| p.contains(s)) {
                return Some(e);
            }
        }
        if !folder.is_empty() {
            let (h, adv) = (format!("_{folder}_"), format!("/{folder}/"));
            if let Some(e) = pick(&|p| p.contains(&h) || p.contains(&adv)) {
                return Some(e);
            }
        }
        pick(&|_| true).or_else(|| {
            self.general
                .get(text)
                .or_else(|| self.general.get(text.trim()))
                .map(String::as_str)
        })
    }

    /// The English of a game line.
    pub fn of_line(&self, line: &Line) -> Option<&str> {
        let folder = folder_of(&line.bundle);
        let specific = match line.kind {
            Kind::Voice => Some(format!("personality_voice_{folder}_{:02}_", line.mode)),
            Kind::Breath => Some(format!("personality_breath_{folder}_{:02}_", line.mode)),
            Kind::ShortBreath => Some(format!("personality_shortbreath_{folder}_")),
            Kind::Talk => None,
        };
        self.english(&line.text, specific.as_deref(), &folder)
    }

    /// The English of an imported line, from the tags of its file.
    pub fn of_tags(&self, tags: &VoiceTags) -> Option<&str> {
        self.english(&tags.text, None, &folder_of(&tags.bundle))
    }
}

/// A line's personality folder from its bundle: `c00` of
/// `sound/data/pcm/c00/...`.
fn folder_of(bundle: &str) -> String {
    bundle
        .to_lowercase()
        .strip_prefix("sound/data/pcm/")
        .and_then(|r| r.split('/').next())
        .unwrap_or_default()
        .to_owned()
}

/// What a pack gave: `(asset, pairs)` of each of its files, in order.
type Pack = Vec<(String, Vec<(String, String)>)>;

fn read_text(bytes: Vec<u8>) -> String {
    String::from_utf8(bytes).unwrap_or_else(|e| String::from_utf8_lossy(e.as_bytes()).into_owned())
}

/// Reads a zip's translation files, those of voice lines only unless
/// `general`.
fn read_zip(path: &Path, general: bool) -> Pack {
    let Ok(file) = std::fs::File::open(path) else {
        return Pack::new();
    };
    let Ok(mut zip) = zip::ZipArchive::new(std::io::BufReader::new(file)) else {
        return Pack::new();
    };
    let mut names: Vec<(String, usize)> = (0..zip.len())
        .filter_map(|i| {
            let n = zip.by_index_raw(i).ok()?.name().ok()?.into_owned();
            n.to_lowercase().ends_with(".txt").then_some((n, i))
        })
        .collect();
    names.sort();
    let mut pack = Pack::new();
    for (name, i) in names {
        let asset = if general {
            String::new()
        } else {
            match asset_of(&name) {
                Some(a) => a,
                None => continue,
            }
        };
        let mut bytes = Vec::new();
        if zip
            .by_index(i)
            .ok()
            .and_then(|mut f| f.read_to_end(&mut bytes).ok())
            .is_none()
        {
            continue;
        }
        pack.push((asset, parse(&read_text(bytes))));
    }
    pack
}

/// The pairs of one text file of a zip.
pub(crate) fn zip_text(path: &Path, name: &str) -> Option<Vec<(String, String)>> {
    let file = std::fs::File::open(path).ok()?;
    let mut zip = zip::ZipArchive::new(std::io::BufReader::new(file)).ok()?;
    let mut bytes = Vec::new();
    zip.by_name(name).ok()?.read_to_end(&mut bytes).ok()?;
    Some(parse(&read_text(bytes)))
}

/// Every file under a folder, in path order.
fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(read) = std::fs::read_dir(dir) else { return };
    let mut entries: Vec<PathBuf> = read.filter_map(|e| e.ok().map(|e| e.path())).collect();
    entries.sort();
    for p in entries {
        if p.is_dir() {
            walk(&p, out);
        } else {
            out.push(p);
        }
    }
}

/// Reads a folder pack's translation files; the relative path of a file
/// names its asset.
fn read_folder(root: &Path, general: bool) -> Pack {
    let mut files = Vec::new();
    walk(root, &mut files);
    let mut pack = Pack::new();
    for f in files {
        if !f.extension().is_some_and(|e| e.eq_ignore_ascii_case("txt")) {
            continue;
        }
        let rel = f.strip_prefix(root).unwrap_or(&f).to_string_lossy().into_owned();
        let asset = if general {
            String::new()
        } else {
            match asset_of(&rel) {
                Some(a) => a,
                None => continue,
            }
        };
        if let Ok(bytes) = std::fs::read(&f) {
            pack.push((asset, parse(&read_text(bytes))));
        }
    }
    pack
}

/// The files and folders a table is read from, in the order AutoTranslator
/// reads them (the general texts first, as the lesser ones), with whether
/// each is general.
fn sources(game_dir: &Path) -> Vec<(PathBuf, bool)> {
    let base = game_dir.join("BepInEx/Translation/en");
    let mut out = Vec::new();
    let mut text: Vec<PathBuf> = std::fs::read_dir(base.join("Text"))
        .map(|r| r.filter_map(|e| e.ok().map(|e| e.path())).collect())
        .unwrap_or_default();
    text.sort();
    for p in text {
        let name = p
            .file_name()
            .and_then(|n| n.to_str())
            .unwrap_or_default()
            .to_lowercase();
        let ok = (name.ends_with(".txt") && !name.starts_with("_p") && name != "_substitutions.txt")
            || name == "koikatsutranslation_text.zip";
        if ok && p.is_file() {
            out.push((p, true));
        }
    }
    let mut packs: Vec<PathBuf> = std::fs::read_dir(base.join("RedirectedResources/assets"))
        .map(|r| r.filter_map(|e| e.ok().map(|e| e.path())).collect())
        .unwrap_or_default();
    packs.sort_by_key(|p| p.file_name().map(|n| n.to_string_lossy().to_lowercase()));
    for p in packs {
        if p.is_dir() || p.extension().is_some_and(|e| e.eq_ignore_ascii_case("zip")) {
            out.push((p, false));
        }
    }
    out
}

/// The cache's layout; a change reads the files again.
const VERSION: u32 = 1;

#[derive(Serialize, Deserialize)]
struct Cache {
    version: u32,
    fingerprint: u64,
    table: Translations,
}

/// What the table is read from: each source file's path, size and time.
fn fingerprint(sources: &[(PathBuf, bool)]) -> u64 {
    let mut h = crate::names::fnv1a64(&format!("v{VERSION}"));
    let mut mix = |s: &str| {
        for b in s.bytes().chain([0]) {
            h = (h ^ u64::from(b)).wrapping_mul(0x0100_0000_01b3);
        }
    };
    for (path, _) in sources {
        let mut files = Vec::new();
        if path.is_dir() {
            walk(path, &mut files);
        } else {
            files.push(path.clone());
        }
        for f in files {
            let stamp = f
                .metadata()
                .map(|m| {
                    let time = m
                        .modified()
                        .ok()
                        .and_then(|t| t.duration_since(std::time::UNIX_EPOCH).ok())
                        .map_or(0, |d| d.as_secs());
                    format!("{}:{time}", m.len())
                })
                .unwrap_or_default();
            mix(&format!("{}/{stamp}", f.display()));
        }
    }
    h
}

impl Translations {
    /// Reads the install's translation files.
    pub fn read(game_dir: &Path) -> Translations {
        let sources = sources(game_dir);
        // The packs are read side by side, then added in their order.
        let packs: Vec<Pack> = sources
            .par_iter()
            .map(|(p, general)| {
                if p.is_dir() {
                    read_folder(p, *general)
                } else {
                    read_zip(p, *general)
                }
            })
            .collect();
        let mut table = Translations::default();
        for pack in packs {
            for (asset, pairs) in pack {
                table.add(&asset, pairs);
            }
        }
        table
    }

    /// The table from its cache when the translation files are as they
    /// were, else read anew and kept. Empty when the install has none.
    pub fn load(game_dir: &Path) -> Translations {
        let sources = sources(game_dir);
        if sources.is_empty() {
            return Translations::default();
        }
        let file = rk_vfs::index::cache_file(game_dir, "translations");
        let print = fingerprint(&sources);
        if let Some(table) = std::fs::read(&file)
            .ok()
            .and_then(|b| rmp_serde::from_slice::<Cache>(&b).ok())
            .filter(|c| c.version == VERSION && c.fingerprint == print)
            .map(|c| c.table)
        {
            return table;
        }
        let table = Translations::read(game_dir);
        if let Some(dir) = file.parent() {
            let _ = std::fs::create_dir_all(dir);
        }
        let cache = Cache {
            version: VERSION,
            fingerprint: print,
            table,
        };
        if let Ok(bytes) = rmp_serde::to_vec(&cache) {
            let _ = std::fs::write(&file, bytes);
        }
        cache.table
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_parser_skips_comments_and_expressions_and_reads_escapes() {
        let text = "\u{feff}// a note\r\nr:\"a(.)\"=b\r\nsr:\"c\"=d\r\n\r\n//未訳=\r\nはい=Yes\r\n一\\n二=One\\ntwo\r\nA\\=B=a\\=b\r\n空=\r\n私=\u{180e}Me\r\n";
        assert_eq!(
            parse(text),
            vec![
                ("はい".to_owned(), "Yes".to_owned()),
                ("一\n二".to_owned(), "One\ntwo".to_owned()),
                ("A=B".to_owned(), "a=b".to_owned()),
                ("私".to_owned(), "Me".to_owned()),
            ]
        );
    }

    #[test]
    fn a_later_pack_wins() {
        let mut t = Translations::default();
        let pair = |e: &str| vec![("はい".to_owned(), e.to_owned())];
        t.add("h/list/00_00/personality_voice_c00_00_00", pair("First"));
        t.add("h/list/00_00/personality_voice_c00_00_00", pair("Second"));
        t.add("h/list/00_00/personality_voice_c01_00_00", pair("Other"));
        assert_eq!(
            t.english("はい", Some("personality_voice_c00_00_"), "c00"),
            Some("Second")
        );
    }

    #[test]
    fn the_same_asset_is_preferred_then_the_personality() {
        let mut t = Translations::default();
        let pair = |e: &str| vec![("はい".to_owned(), e.to_owned())];
        t.add("h/list/00_00/personality_voice_c00_01_00", pair("Caress"));
        t.add("h/list/00_00/personality_voice_c00_03_00", pair("Intercourse"));
        t.add("adv/scenario/c01/00/0", pair("School"));
        t.add("", vec![("いいえ".to_owned(), "No".to_owned())]);
        assert_eq!(
            t.english("はい", Some("personality_voice_c00_01_"), "c00"),
            Some("Caress")
        );
        assert_eq!(
            t.english("はい", Some("personality_voice_c00_02_"), "c00"),
            Some("Intercourse")
        );
        assert_eq!(t.english("はい", None, "c01"), Some("School"));
        assert_eq!(t.english("はい", None, "c05"), Some("School"));
        assert_eq!(t.english("いいえ", None, "c00"), Some("No"));
        assert_eq!(t.english("さあ", None, "c00"), None);
    }

    #[test]
    fn only_voice_lines_are_kept_from_a_pack() {
        assert_eq!(
            asset_of("abdata/h/list/00_00/personality_voice_c00_00_00/translation.txt").as_deref(),
            Some("h/list/00_00/personality_voice_c00_00_00")
        );
        assert_eq!(
            asset_of("abdata/adv/scenario/c00/00/0/translation.txt").as_deref(),
            Some("adv/scenario/c00/00/0")
        );
        assert_eq!(asset_of("abdata/communication/info_00/translation.txt"), None);
    }

    #[test]
    fn the_installs_translation_gives_english_for_the_c00_lines() {
        let Ok(game) = rk_vfs::Game::open_user(&[]) else {
            return;
        };
        let t = Translations::load(&game.assets.index.game_dir);
        if t.is_empty() {
            return;
        }
        assert_eq!(
            t.english(
                "ね、ねぇ……私の身体、変じゃないかしら？",
                Some("personality_voice_c00_00_"),
                "c00"
            ),
            Some("H-Hey... My body, it's not weird, is it?")
        );
        let index = crate::game_voices::GameVoiceIndex::load(&game);
        let c00 = index.personality(0).expect("c00");
        let (mut all, mut got) = (0, 0);
        for source in crate::game_voices::Source::ALL {
            for s in c00.situations(source) {
                for line in &s.lines {
                    all += 1;
                    got += usize::from(t.of_line(line).is_some());
                }
            }
        }
        eprintln!("c00 lines with English: {got} of {all} ({}%)", got * 100 / all.max(1));
        assert!(got * 2 > all);
    }
}
