// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's voice lines for the index of game lines
//! ([`crate::game_voices`]): the H scenes' from `h/list/sound/voice/hvoice`,
//! the breaths, the everyday scenes' from `adv/scene`, what is said and
//! hummed on the maps (`ao/scr`) and the nicknames.
//!
//! The H lists name clips and no words. The words are those of the
//! install's English translation, which names each clip; so are the
//! everyday lines' where it has them, else the game's.

use super::animations::{table, texts_named, PREFIX};
use super::lists::Mp;
use super::voices::{clip_names, faces, shelves, tables, ClipNames};
use crate::dan_look::mode_label;
use crate::game_voices::{scenario_lines, Commands, Kind, Line, Personality, Situation};
use crate::recordings::Set;
use anyhow::{bail, Result};
use rk_unityfs::class;
use rk_vfs::Game;
use std::collections::{BTreeMap, HashMap, HashSet};
use std::path::{Path, PathBuf};

const LINES: &str = "h/list/sound/voice/hvoice/";
const SCENES: &str = "adv/scene/";

/// Every voice's lines.
pub fn read(install: &super::Install) -> Vec<Personality> {
    use rayon::prelude::*;
    let subtitles = subtitles(&install.dir);
    let mut lists: BTreeMap<String, Vec<(String, Vec<u8>)>> = BTreeMap::new();
    for (name, bytes) in super::animations::texts(&install.game, LINES) {
        // HVoice_<folder>_<mode>_<sheet> and HVoiceStart_<folder>_00.
        if let Some(folder) = name.split('_').nth(1) {
            lists.entry(folder.to_owned()).or_default().push((name, bytes));
        }
    }
    let lists: Vec<_> = lists.into_iter().collect();
    lists
        .par_iter()
        .filter_map(|(folder, lists)| {
            let number = crate::game_voices::folder_number(folder)?;
            let mut there = ClipNames::default();
            let mut real = |mut of: Vec<Situation>| {
                for s in &mut of {
                    s.lines.retain(|l| there.has(&install.game, &l.bundle, &l.clip));
                }
                of
            };
            let mut h = real(spoken(lists, &subtitles));
            h.extend(breaths(&install.game, folder));
            Some(Personality {
                number: Set::Aicomi.voice(number.into()) as i32,
                folder: folder.clone(),
                h,
                everyday: real(
                    everyday(install, folder)
                        .into_iter()
                        .chain(daily(install, folder))
                        .collect(),
                ),
            })
        })
        .collect()
}

/// The words of the H lines by clip.
fn subtitles(dir: &Path) -> HashMap<String, String> {
    let text = std::fs::read_to_string(translation(dir).join("AC_Subtitles.json")).unwrap_or_default();
    serde_json::from_str(text.trim_start_matches('\u{feff}')).unwrap_or_default()
}

fn translation(dir: &Path) -> PathBuf {
    dir.join("BepInEx/Translation/en")
}

/// The files of the translation the words come from.
pub(crate) fn word_files(dir: &Path) -> Vec<PathBuf> {
    let en = translation(dir);
    let mut files: Vec<PathBuf> = std::fs::read_dir(en.join("Text"))
        .map(|r| r.filter_map(|e| Some(e.ok()?.path())).collect())
        .unwrap_or_default();
    files.retain(|f| f.extension().is_some_and(|e| e == "zip"));
    files.sort();
    files.insert(0, en.join("AC_Subtitles.json"));
    files
}

/// What a mode of AiComi's lists is called.
pub(crate) fn label(mode: i32) -> &'static str {
    match mode {
        3 => "Special",
        4 => mode_label(5),
        5 => mode_label(7),
        6 => mode_label(9),
        7 => mode_label(11),
        mode => mode_label(mode),
    }
}

fn line(bundle: String, clip: String, text: String, kind: Kind, mode: i32) -> Line {
    Line {
        bundle,
        clip,
        text,
        kind,
        mode,
        levels: 0,
        scenario: String::new(),
    }
}

fn spoken(lists: &[(String, Vec<u8>)], subtitles: &HashMap<String, String>) -> Vec<Situation> {
    // By situation, then list, table and id: a later content's row replaces
    // an earlier one.
    let mut rows: BTreeMap<i32, BTreeMap<_, _>> = BTreeMap::new();
    for (name, bytes) in lists {
        let mode = match name.strip_prefix("HVoice_") {
            Some(rest) => rest.split('_').nth(1).and_then(|m| m.parse().ok()),
            None => Some(-1),
        };
        let (Some(mode), Ok(tables)) = (mode, read_lines(bytes)) else {
            continue;
        };
        let rows = rows.entry(mode).or_default();
        for (at, table) in tables.into_iter().enumerate() {
            rows.extend(table.into_iter().map(|(id, clip)| ((name.as_str(), at, id), clip)));
        }
    }
    rows.into_iter()
        .map(|(mode, rows)| {
            let mut seen = HashSet::new();
            let lines = rows.into_values().filter(|(_, clip)| seen.insert(clip.clone()));
            let words = |clip: &str| subtitles.get(clip).cloned().unwrap_or_default();
            Situation {
                key: format!("voice_{:02}", mode + 1),
                label: if mode < 0 { "General" } else { label(mode) }.to_owned(),
                lines: lines
                    .map(|(bundle, clip)| {
                        let words = words(&clip);
                        line(bundle, clip, words, Kind::Voice, mode)
                    })
                    .collect(),
            }
        })
        .collect()
}

/// The bundle and clip of each row.
fn read_lines(bytes: &[u8]) -> Result<Vec<BTreeMap<i32, (String, String)>>> {
    let mut r = Mp { b: bytes, i: 0 };
    let found = tables(&mut r, |r, _| {
        r.members(6)?;
        // What she must not refuse for it to be said.
        r.ints()?;
        let clip = (format!("{PREFIX}{}", r.string()?), r.string()?);
        // Its kind, and whether a breath may cut it.
        r.i32()?;
        r.take(1)?;
        faces(r)?;
        Ok(clip)
    })?;
    if r.i != bytes.len() {
        bail!("{} bytes are left", bytes.len() - r.i);
    }
    Ok(found)
}

fn breaths(game: &Game, folder: &str) -> Vec<Situation> {
    let mut out: Vec<Situation> = Vec::new();
    for shelf in shelves(game, folder) {
        let key = format!("breath_{:02}", shelf.mode);
        if out.last().is_none_or(|s| s.key != key) {
            out.push(Situation {
                key,
                label: format!("{} breaths", label(shelf.mode)),
                lines: Vec::new(),
            });
        }
        let phase = super::voices::phase_label(shelf.phase);
        let lines = shelf.breaths.into_iter().map(|(state, clip)| {
            let text = format!("{state} · {phase}");
            line(clip.bundle, clip.name, text, Kind::Breath, shelf.mode)
        });
        if let Some(situation) = out.last_mut() {
            situation.lines.extend(lines);
        }
    }
    out
}

/// The lines of the everyday scenes, by the kind of scene, which is what
/// the bundles are numbered by.
fn everyday(install: &super::Install, folder: &str) -> Vec<Situation> {
    const KINDS: [(&str, &str, &str); 5] = [
        ("1", "events", "Events"),
        ("2", "school", "School"),
        ("4", "talk", "Conversation"),
        ("5", "before", "Before H"),
        ("6", "after", "After H"),
    ];
    let english = dialogue(&install.dir, folder);
    let own = format!("{SCENES}{folder}/");
    let bundles = &install.game.assets.index.bundles;
    let mut paths: Vec<&String> = bundles.keys().filter(|p| p.starts_with(&own)).collect();
    paths.sort();
    let mut out: Vec<Situation> = Vec::new();
    let mut seen = HashSet::new();
    for path in paths {
        let stem = path
            .rsplit('/')
            .next()
            .and_then(|f| f.split('.').next())
            .unwrap_or_default();
        let (key, label) = KINDS
            .iter()
            .find(|k| k.0 == stem)
            .map_or(("other", "Other"), |(_, key, label)| (key, label));
        for bundle in install.game.assets.bundles(path) {
            for file in &bundle.files {
                for info in file.sf.objects_of(class::MONO_BEHAVIOUR) {
                    let Some((name, commands)) = file.sf.raw(info).ok().and_then(|raw| scene(&raw).ok()) else {
                        continue;
                    };
                    let own = format!("sound/r/pcm/{folder}/");
                    for mut line in scenario_lines(&commands, &own, &name) {
                        if !seen.insert(line.clip.clone()) {
                            continue;
                        }
                        line.bundle.insert_str(0, PREFIX);
                        if let Some(words) = english.get(&spaced(&line.text)) {
                            line.text.clone_from(words);
                        }
                        match out.iter_mut().find(|s| s.key == key) {
                            Some(s) => s.lines.push(line),
                            None => out.push(Situation {
                                key: key.to_owned(),
                                label: label.to_owned(),
                                lines: vec![line],
                            }),
                        }
                    }
                }
            }
        }
    }
    let rank = |s: &Situation| KINDS.iter().position(|k| k.1 == s.key).unwrap_or(KINDS.len());
    out.sort_by_key(rank);
    out
}

/// The little lines of the maps, which go with what one does there, and
/// the nicknames one is called by, which no list gives the words of.
fn daily(install: &super::Install, folder: &str) -> Vec<Situation> {
    let english = dialogue(&install.dir, folder);
    let of = format!("voice_{:0>3}[", folder.trim_start_matches('c'));
    let mut lines = Vec::new();
    let mut seen = HashSet::new();
    for (_, bytes) in texts_named(&install.game, "ao/scr/", |n| n.starts_with(&of)) {
        let mut last = (String::new(), "");
        for row in table(&bytes).unwrap_or_default() {
            let [number, title, _, words, _, _, bundle, clip, ..] = &row[..] else {
                continue;
            };
            // The same tables have breaths of the H scenes, listed above.
            if !bundle.contains("/map/") || !seen.insert(clip.clone()) {
                continue;
            }
            // Only the first line of a number has its title.
            let title = MOMENTS.iter().find(|(jp, _)| title.starts_with(jp)).map(|(_, en)| *en);
            if title.is_some() || last.0 != *number {
                last = (number.clone(), title.unwrap_or("Other"));
            }
            let text = match english.get(&spaced(words)) {
                Some(words) => format!("{}: {words}", last.1),
                None => last.1.to_owned(),
            };
            lines.push(line(format!("{PREFIX}{bundle}"), clip.clone(), text, Kind::Voice, -1));
        }
    }
    let nicknames = format!("sound/r/pcm/{folder}/nickname/");
    let bundles = install.game.assets.index.bundles.keys();
    let mut clips: Vec<(String, String)> = bundles
        .filter(|b| b.starts_with(&nicknames))
        .map(|b| format!("{PREFIX}{b}"))
        .flat_map(|b| {
            clip_names(&install.game, &b)
                .into_iter()
                .map(move |clip| (b.clone(), clip))
        })
        .collect();
    clips.sort();
    let names = clips.into_iter().enumerate().map(|(i, (bundle, clip))| {
        let text = format!("Nickname {}", i + 1);
        line(bundle, clip, text, Kind::Voice, -1)
    });
    let names = names.collect();
    let kinds = [("map", "Daily life", lines), ("nickname", "Nicknames", names)];
    let kinds = kinds.into_iter().filter(|(.., lines)| !lines.is_empty());
    kinds
        .map(|(key, label, lines)| Situation {
            key: key.to_owned(),
            label: label.to_owned(),
            lines,
        })
        .collect()
}

/// What the lines of the maps go with, by how their titles begin.
const MOMENTS: &[(&str, &str)] = &[
    ("驚き反応", "Surprised"),
    ("会話\u{3000}単音（疑い）", "Chatting, doubtful"),
    ("会話\u{3000}単音", "Chatting"),
    ("食事中のボイス", "Eating"),
    ("飲む\u{3000}ループ", "Drinking"),
    ("食事感想のボイス", "After eating"),
    ("飲む感想ボイス", "After drinking"),
    ("くしゃみ", "Sneeze"),
    ("あくび", "Yawn"),
    ("一息つく", "Relaxing"),
    ("暑がる", "Feeling hot"),
    ("通常呼吸", "Breathing"),
    ("着替え中", "Changing clothes"),
    ("着替え完了", "Done changing"),
    ("観察する", "Observing"),
    ("水をかけられる", "Splashed with water"),
    ("水をかける", "Splashing water"),
    ("鼻歌", "Humming"),
    ("思案", "Thinking"),
    ("相槌", "Agreeing"),
    ("微笑", "Smiling"),
    ("運動時の呼吸", "Breathing, exercise"),
    ("ストレッチ中", "Stretching"),
    ("ゴミ袋を捨てる", "Taking out the rubbish"),
    ("(少し重いゴミ)", "Taking out heavy rubbish"),
    ("掃除をする", "Cleaning"),
    ("ポスターを張る", "Putting up a poster"),
    ("写真を撮る", "Taking a picture"),
    ("虫眼鏡で観察", "Looking through a magnifier"),
    ("レベル（三脚）", "Looking through a level"),
    ("筋トレ中", "Working out"),
    ("呼吸を整える", "Catching breath"),
    ("プールのスライダー", "Before the water slide"),
    ("ウォータースライダー", "On the water slide"),
    ("携帯ゲーム機で遊ぶ", "Playing a game"),
    ("携帯ゲーム機で勝ち", "Winning a game"),
    ("携帯ゲーム機で負け", "Losing a game"),
    ("吹き出し笑い", "Stifled laugh"),
    ("オタク会話", "Talking about a hobby"),
    ("豪快にドリンク", "Big gulp"),
    ("声にならない声", "Speechless"),
    ("寝息", "Asleep"),
    ("追加：荒い呼吸", "Out of breath"),
];

/// A scene's name and its commands. The bundles have no type trees: an
/// object is its header, its name and the commands as MemoryPack bytes.
fn scene(raw: &[u8]) -> Result<(String, Commands)> {
    const HEADER: usize = 28;
    let mut r = Mp { b: raw, i: HEADER };
    let long = r.i32()?.max(0) as usize;
    let name = String::from_utf8_lossy(r.take(long)?).into_owned();
    r.i = r.i.next_multiple_of(4);
    r.i32()?;
    r.members(1)?;
    let n = r.i32()?.max(0);
    let commands = (0..n).map(|_| {
        r.members(5)?;
        // Its hash and version, and whether the next goes on at once.
        r.take(9)?;
        let command = r.i32()?;
        let args = (0..r.i32()?.max(0)).map(|_| r.string()).collect::<Result<_>>()?;
        Ok((command.into(), args))
    });
    let commands = commands.collect::<Result<_>>()?;
    Ok((name, commands))
}

/// The translation writes the game's wide spaces as plain ones.
fn spaced(text: &str) -> String {
    text.replace('\u{3000}', " ").trim().to_owned()
}

/// The English of what is said in a personality's everyday scenes.
fn dialogue(dir: &Path, folder: &str) -> HashMap<String, String> {
    let name = format!("Dialogue/{folder}.txt");
    let mut out = HashMap::new();
    for file in word_files(dir).iter().skip(1) {
        let pairs = crate::translations::zip_text(file, &name).unwrap_or_default();
        out.extend(pairs.into_iter().map(|(jp, en)| (spaced(&jp), en)));
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::game_voices::{clip_bytes, clip_file, Source, VoiceTags};

    #[test]
    fn a_voices_lines_are_there_in_english() {
        let Ok(install) = super::super::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let lists = super::super::animations::texts_named(&install.game, LINES, |n| n.split('_').nth(1) == Some("c14"));
        if lists.is_empty() || !word_files(&install.dir)[0].is_file() {
            eprintln!("skipped: no lines or no translation");
            return;
        }
        let spoken = spoken(&lists, &subtitles(&install.dir));
        let labels: Vec<&str> = spoken.iter().map(|s| s.label.as_str()).collect();
        assert_eq!(labels[..4], ["General", "Caress", "Service", "Intercourse"]);
        let japanese = |l: &Line| l.text.chars().any(|c| ('\u{3040}'..'\u{30ff}').contains(&c));
        let everyday = everyday(&install, "c14");
        assert_eq!(everyday[0].label, "Events");
        let daily = daily(&install, "c14");
        assert_eq!(
            (daily[0].label.as_str(), daily[0].lines.len() > 80),
            ("Daily life", true)
        );
        assert!(daily[0]
            .lines
            .iter()
            .all(|l| !l.text.starts_with("Other") && !japanese(l)));
        let lines = |of: &[Situation]| -> Vec<Line> { of.iter().flat_map(|s| s.lines.clone()).collect() };
        for lines in [lines(&spoken), lines(&everyday)] {
            let left = lines.iter().filter(|l| l.text.is_empty() || japanese(l)).count();
            assert!(
                lines.len() > 1000 && left * 100 < lines.len(),
                "{left} of {}",
                lines.len()
            );
        }
    }

    #[test]
    fn every_line_of_the_index_can_be_copied() {
        let Ok(install) = super::super::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let voices = read(&install);
        if voices.is_empty() {
            eprintln!("skipped: no lines");
            return;
        }
        for voice in &voices {
            for (source, situations) in [(Source::H, &voice.h), (Source::Everyday, &voice.everyday)] {
                for s in situations {
                    let line = s
                        .lines
                        .last()
                        .unwrap_or_else(|| panic!("{} {} is empty", voice.folder, s.key));
                    assert!(clip_bytes(&install.game, line).unwrap() > 0);
                    if s.key != "events" {
                        continue;
                    }
                    let tags = VoiceTags {
                        text: line.text.clone(),
                        personality: voice.number,
                        personality_name: crate::recordings::name(voice.number.into()).unwrap(),
                        source,
                        situation: s.key.clone(),
                        bundle: line.bundle.clone(),
                        clip: line.clip.clone(),
                    };
                    let (bytes, extension) = clip_file(&install.game, line, &tags).unwrap();
                    assert_eq!(extension, "ogg");
                    assert_eq!(VoiceTags::of_file(&bytes), Some(tags));
                }
            }
        }
    }
}
