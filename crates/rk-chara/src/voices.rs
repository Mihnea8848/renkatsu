// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Characters' voices as CharaStudio plays them: its voice library, a
//! voice slot per character and the mouth that moves with it.
//!
//! The library is read as `Studio.Info` reads it from every bundle under
//! `studio/info/`: `VoiceGroup_<file>` names the groups (one per
//! personality, by its number), `VoiceCategory_<file>_<group>` the
//! categories of a group, and `Voice_<group>_<category>_<n>` the lines,
//! after two header rows: a number, the group, the category, the text
//! spoken, the bundle and the clip (`Info.LoadVoiceLoadInfo`). A later
//! row of the same three numbers replaces an earlier one.
//!
//! `Studio.VoiceCtrl` plays a character's play list one line at a time
//! through `Manager.Voice.Play` with the card's personality and pitch, at
//! the head (`HeadParent`, `cf_s_head`); a new line stops the one that
//! plays. When a line ends, `NextVoicePlay` goes on by the list's repeat
//! mode. While a voice plays with lip sync on, the mouth follows its
//! loudness (`ChaControl.UpdateBlendShapeVoice`, `FBSAssist.AudioAssist`).
//!
//! The game writes its lines in Japanese. Renkatsu names them in English
//! from `data/voice_lines_en.tsv`, keyed by the FNV-1a 64 hash of the
//! game's text; a text it does not know keeps the game's words.

use crate::animations::{sheet_rows, Rows};
use crate::names::fnv1a64;
use crate::sound_cues::{game_se_3d, ClipRef};
use rk_audio::{Bus, Decoded, Engine, PlayParams, SourceId};
use rk_unityfs::class;
use rk_vfs::Game;
use serde::{Deserialize, Serialize};
use std::collections::{BTreeMap, HashMap};
use std::sync::{Arc, OnceLock};

/// The bone a voice plays at (`ChaReference.RefObjKey.HeadParent`).
pub const HEAD: &str = "cf_s_head";

/// How much the loudness is scaled before it opens the mouth
/// (`UpdateBlendShapeVoice`'s `correct`).
pub const LIP_CORRECT: f32 = 3.0;

/// How many of the last output samples the loudness is taken over
/// (`GetAudioWaveValue`'s buffer).
pub const LIP_SAMPLES: usize = 1024;

/// One line of the library.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VoiceLine {
    pub group: i32,
    pub category: i32,
    pub number: i32,
    /// What is said, as the game writes it.
    pub text: String,
    pub bundle: String,
    pub clip: String,
}

impl VoiceLine {
    pub fn clip_ref(&self) -> ClipRef {
        ClipRef {
            bundle: self.bundle.clone(),
            name: self.clip.clone(),
        }
    }

    /// What is said, in English.
    pub fn english(&self) -> &str {
        english(&self.text)
    }

    /// The line as lists show it: its number from 1 and its English.
    pub fn label(&self) -> String {
        format!("#{} {}", self.number + 1, self.english())
    }
}

/// Renkatsu's English names of the game's lines, by the hash of the
/// game's text (`names::fnv1a64`).
const ENGLISH: &str = include_str!("../data/voice_lines_en.tsv");

fn english_names() -> &'static HashMap<u64, &'static str> {
    static NAMES: OnceLock<HashMap<u64, &'static str>> = OnceLock::new();
    NAMES.get_or_init(|| crate::names::table(ENGLISH))
}

/// A line's game text in English; a text with no English stays as it is.
pub fn english(text: &str) -> &str {
    english_names().get(&fnv1a64(text)).copied().unwrap_or(text)
}

/// Whether a game text has an English name.
pub fn has_english(text: &str) -> bool {
    english_names().contains_key(&fnv1a64(text))
}

/// CharaStudio's voice library.
#[derive(Debug, Clone, Default)]
pub struct VoiceLibrary {
    /// The groups' names, by number; a group is a personality.
    pub groups: BTreeMap<i32, String>,
    /// The categories' names, by group and number.
    pub categories: BTreeMap<(i32, i32), String>,
    lines: BTreeMap<(i32, i32, i32), VoiceLine>,
}

/// The numbers in a sheet's name after `prefix`: `Voice_00_07_02` gives
/// 0, 7 and 2 for `Voice_`.
fn numbers(name: &str, prefix: &str) -> Option<Vec<i32>> {
    name.get(..prefix.len()).filter(|p| p.eq_ignore_ascii_case(prefix))?;
    name[prefix.len()..].split('_').map(|n| n.parse().ok()).collect()
}

impl VoiceLibrary {
    /// Adds the sheets of one `studio/info` bundle, or of one folder of a
    /// mod's list files. A bundle's sheet of groups is the one named after
    /// it, `VoiceGroup_<stem>`; for a mod's folder (`stem` is `None`)
    /// every `VoiceGroup_` sheet counts.
    pub fn add_bundle(&mut self, stem: Option<&str>, sheets: &[(String, Rows)]) {
        let cell = |row: &Vec<String>, i: usize| row.get(i).map(|c| c.trim().to_owned()).unwrap_or_default();
        let is_groups = |name: &str| match stem {
            Some(stem) => name.eq_ignore_ascii_case(&format!("VoiceGroup_{stem}")),
            None => name.get(..11).is_some_and(|p| p.eq_ignore_ascii_case("VoiceGroup_")),
        };
        for (_, sheet) in sheets.iter().filter(|(n, _)| is_groups(n)) {
            for row in sheet.iter().skip(1) {
                if let Ok(group) = cell(row, 0).parse() {
                    self.groups.insert(group, cell(row, 1));
                }
            }
        }
        // Category sheets by group, then by their file number.
        let mut ordered: Vec<(Vec<i32>, &Rows)> = sheets
            .iter()
            .filter_map(|(n, s)| Some((numbers(n, "VoiceCategory_").filter(|v| v.len() == 2)?, s)))
            .collect();
        ordered.sort_by_key(|(n, _)| (n[1], n[0]));
        for (n, sheet) in ordered {
            let group = n[1];
            if !self.groups.contains_key(&group) {
                continue;
            }
            for row in sheet.iter().skip(1) {
                if let Ok(category) = cell(row, 0).parse() {
                    self.categories.insert((group, category), cell(row, 1));
                }
            }
        }
        // Line sheets by group, category and number.
        let mut ordered: Vec<(Vec<i32>, &Rows)> = sheets
            .iter()
            .filter_map(|(n, s)| Some((numbers(n, "Voice_").filter(|v| v.len() == 3)?, s)))
            .collect();
        ordered.sort_by_key(|(n, _)| (n[0], n[1], n[2]));
        for (_, sheet) in ordered {
            for row in sheet.iter().skip(2) {
                let (Ok(number), Ok(group), Ok(category)) =
                    (cell(row, 0).parse(), cell(row, 1).parse(), cell(row, 2).parse())
                else {
                    continue;
                };
                // The game takes a row of six cells or more.
                if row.len() < 6 {
                    continue;
                }
                self.lines.insert(
                    (group, category, number),
                    VoiceLine {
                        group,
                        category,
                        number,
                        text: cell(row, 3),
                        bundle: cell(row, 4),
                        clip: cell(row, 5),
                    },
                );
            }
        }
    }

    /// Reads the library from the game's `studio/info` bundles in name
    /// order (a mod's bundle of the same name after the game's), then the
    /// mods' list files.
    pub fn read(game: &Game) -> VoiceLibrary {
        let mut paths: Vec<&String> = game
            .assets
            .index
            .bundles
            .keys()
            .filter(|p| p.starts_with("studio/info/"))
            .collect();
        paths.sort();
        let mut library = VoiceLibrary::default();
        for path in paths {
            let stem = path
                .rsplit('/')
                .next()
                .unwrap_or(path)
                .trim_end_matches(".unity3d")
                .to_owned();
            let mut sheets = Vec::new();
            for bundle in game.assets.bundles(path).into_iter().rev() {
                for file in &bundle.files {
                    for info in file.sf.objects_of(class::MONO_BEHAVIOUR) {
                        let Some(name) = file.sf.name(info) else { continue };
                        if !name.to_ascii_lowercase().starts_with("voice") {
                            continue;
                        }
                        if let Ok(sheet) = file.sf.read(info) {
                            sheets.push((name, sheet_rows(&sheet)));
                        }
                    }
                }
            }
            library.add_bundle(Some(&stem), &sheets);
        }
        let mut folders: Vec<(Option<u32>, &str)> = Vec::new();
        for sheet in &game.assets.index.studio_sheets {
            if !folders.contains(&(sheet.mod_idx, sheet.folder.as_str())) {
                folders.push((sheet.mod_idx, &sheet.folder));
            }
        }
        for (mod_idx, folder) in folders {
            let sheets: Vec<(String, Rows)> = game
                .assets
                .index
                .studio_sheets
                .iter()
                .filter(|s| (s.mod_idx, s.folder.as_str()) == (mod_idx, folder))
                .filter(|s| s.name.to_ascii_lowercase().starts_with("voice"))
                .map(|s| (s.name.clone(), s.rows.clone()))
                .collect();
            library.add_bundle(None, &sheets);
        }
        library
    }

    /// Adds one of AiComi's voices as a group: its breaths, by what they are
    /// for and how experienced she is.
    pub fn add_voice(&mut self, game: &Game, voice: i64) {
        use crate::aicomi::{voice_lines::label, voices};
        let group = voice as i32;
        let name = crate::recordings::name(voice).unwrap_or_default();
        self.groups.insert(group, name);
        for shelf in voices::shelves(game, &crate::recordings::folder(voice)) {
            let category = shelf.mode * 10 + shelf.phase as i32;
            let name = format!("{} · {}", label(shelf.mode), voices::phase_label(shelf.phase));
            self.categories.insert((group, category), name);
            for (number, (text, clip)) in shelf.breaths.into_iter().enumerate() {
                let number = number as i32;
                let line = VoiceLine {
                    group,
                    category,
                    number,
                    text,
                    bundle: clip.bundle,
                    clip: clip.name,
                };
                self.lines.insert((group, category, number), line);
            }
        }
    }

    pub fn line(&self, group: i32, category: i32, number: i32) -> Option<&VoiceLine> {
        self.lines.get(&(group, category, number))
    }

    /// The lines of a category, by number.
    pub fn lines(&self, group: i32, category: i32) -> impl Iterator<Item = &VoiceLine> {
        self.lines
            .range((group, category, i32::MIN)..=(group, category, i32::MAX))
            .map(|(_, l)| l)
    }

    /// The categories of a group that have lines, by number.
    pub fn categories(&self, group: i32) -> impl Iterator<Item = (i32, &str)> {
        self.categories
            .range((group, i32::MIN)..=(group, i32::MAX))
            .filter(move |((g, c), _)| self.lines(*g, *c).next().is_some())
            .map(|((_, c), n)| (*c, n.as_str()))
    }

    /// Every line, by group, category and number.
    pub fn all(&self) -> impl Iterator<Item = &VoiceLine> {
        self.lines.values()
    }

    /// The line that plays a clip.
    pub fn by_clip(&self, clip: &ClipRef) -> Option<&VoiceLine> {
        self.lines
            .values()
            .find(|l| l.clip == clip.name && l.bundle.eq_ignore_ascii_case(&clip.bundle))
    }

    /// The group a personality's lines are in: the group of its number.
    pub fn group_of(&self, personality: i64) -> Option<i32> {
        let group = i32::try_from(personality).ok()?;
        self.groups.contains_key(&group).then_some(group)
    }

    /// How many lines it holds.
    pub fn len(&self) -> usize {
        self.lines.len()
    }

    pub fn is_empty(&self) -> bool {
        self.lines.is_empty()
    }
}

/// A category's name in English, by the words the game builds it from:
/// what she does, then how experienced she is in the words of the
/// Experience row (`breath::Experience`), as "Caress · Inexperienced".
/// Every category is of breaths, which goes unsaid. A name with words
/// not known stays as it is.
pub fn category_label(name: &str) -> String {
    use crate::breath::Experience;
    // Every category of the game's lists is made of these.
    const WORDS: [(&str, Option<&str>); 9] = [
        ("汎用", Some("General")),
        ("呼吸", None),
        ("愛撫", Some("Caress")),
        ("奉仕", Some("Service")),
        ("挿入", Some("Insertion")),
        ("不慣れ", Some("")),
        ("慣れ", Some("")),
        ("淫乱", Some("")),
        ("Ｈ", None),
    ];
    let plain: String = name
        .chars()
        .map(|c| match c {
            // Full-width letters and digits, but the H the words know.
            '\u{FF01}'..='\u{FF5E}' if c != 'Ｈ' => char::from_u32(c as u32 - 0xFEE0).unwrap_or(c),
            c => c,
        })
        .collect();
    let mut what: Vec<String> = Vec::new();
    let mut level: Option<Experience> = None;
    let mut rest = plain.trim();
    while !rest.is_empty() {
        if let Some((word, english)) = WORDS.iter().find(|(w, _)| rest.starts_with(w)) {
            match *word {
                "不慣れ" => level = Some(Experience::Inexperienced),
                "慣れ" => level = Some(Experience::Experienced),
                "淫乱" => level = Some(Experience::Very),
                _ => what.extend(english.map(str::to_owned)),
            }
            rest = &rest[word.len()..];
        } else if rest.starts_with(|c: char| c.is_ascii()) {
            let end = rest.find(|c: char| !c.is_ascii()).unwrap_or(rest.len());
            what.extend(rest[..end].split_whitespace().map(str::to_owned));
            rest = &rest[end..];
        } else {
            return name.to_owned();
        }
    }
    let what = if what.is_empty() {
        "Breath".to_owned()
    } else {
        what.join(" ")
    };
    match level {
        Some(level) => format!("{what} · {}", level.label()),
        None => what,
    }
}

/// A card's voice pitch: `ChaFileParameter.voicePitch`,
/// `Lerp(0.94, 1.06, voiceRate)`, which clamps the rate.
pub fn pitch(voice_rate: f32) -> f32 {
    crate::uncensor_selector::voice_pitch(voice_rate, false)
}

/// The loudness that opens the mouth, kept between frames as
/// `FBSAssist.AudioAssist` keeps it.
#[derive(Debug, Clone, Copy, Default, PartialEq)]
pub struct LipSync {
    /// The last frame's loudness before smoothing (`beforeVolume`).
    before: f32,
}

impl LipSync {
    /// The mouth's open rate for a frame. `samples` are the voice's last
    /// output samples while it plays, none while it does not. The game:
    /// RMS times 3, at most 1; going down a fifth of the new and four
    /// fifths of the last, going up the mean of the two, the last being
    /// the unsmoothed loudness. Nothing plays: 0, and the last is kept.
    pub fn value(&mut self, samples: Option<&[f32]>) -> f32 {
        let Some(samples) = samples.filter(|s| !s.is_empty()) else {
            return 0.0;
        };
        let rms = (samples.iter().map(|s| s * s).sum::<f32>() / samples.len() as f32).sqrt();
        let now = (rms * LIP_CORRECT).clamp(0.0, 1.0);
        let out = if now < self.before {
            now * 0.2 + self.before * 0.8
        } else {
            (now + self.before) * 0.5
        };
        self.before = now;
        out
    }
}

/// The mouth's open rate a voice gives, within the mouth's
/// `OpenMin` and `OpenMax`: `Lerp(min, max, value)` (`FBSBase`).
pub fn mouth_rate(open_min: f32, open_max: f32, value: f32) -> f32 {
    open_min + (open_max - open_min) * value.clamp(0.0, 1.0)
}

/// What a play list does when a line ends (`VoiceCtrl.Repeat`).
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Repeat {
    /// The next line, and stop after the last.
    #[default]
    None,
    /// The next line, the first after the last.
    All,
    /// The same line again.
    One,
}

impl Repeat {
    /// The line that plays after `index` ended in a list of `len`
    /// (`NextVoicePlay`); none stops.
    pub fn next(self, index: usize, len: usize) -> Option<usize> {
        if len == 0 {
            return None;
        }
        match self {
            Repeat::None => Some(index + 1).filter(|&i| i < len),
            Repeat::All => Some((index + 1) % len),
            Repeat::One => Some(index).filter(|&i| i < len),
        }
    }
}

/// How a voice plays: the game's PCM channel is fully 3D with Unity's
/// logarithmic rolloff from 1 m to 500 m (the `pcm` AudioSource of
/// `sound/setting/object/00.unity3d`), on the voices bus.
pub fn voice_params(pitch: f32, position: [f32; 3]) -> PlayParams {
    let mut params = PlayParams::new(Bus::Voices);
    params.pitch = pitch;
    params.spatial = Some(game_se_3d(position));
    params
}

/// A character's voice: one line at a time, and the mouth's loudness.
#[derive(Debug, Default)]
pub struct VoiceSlot {
    playing: Option<(SourceId, ClipRef)>,
    lip: LipSync,
}

impl VoiceSlot {
    /// Plays a line at `position`, stopping the one that plays. Gives
    /// whether it started (nothing starts while the scene's sounds are
    /// off).
    pub fn play(
        &mut self,
        engine: &mut Engine,
        clip: Arc<Decoded>,
        which: ClipRef,
        pitch: f32,
        position: [f32; 3],
    ) -> bool {
        self.play_from(engine, clip, which, voice_params(pitch, position))
    }

    /// As `play`, with the line's own playing: where in it it starts, and
    /// whether it plays through a pause.
    pub fn play_from(&mut self, engine: &mut Engine, clip: Arc<Decoded>, which: ClipRef, params: PlayParams) -> bool {
        self.stop(engine);
        match engine.play(clip, params) {
            Some(id) => {
                self.playing = Some((id, which));
                true
            }
            None => false,
        }
    }

    pub fn stop(&mut self, engine: &mut Engine) {
        if let Some((id, _)) = self.playing.take() {
            engine.stop(id);
        }
    }

    /// The line that plays, while one does.
    pub fn playing(&self, engine: &Engine) -> Option<&ClipRef> {
        self.playing
            .as_ref()
            .filter(|(id, _)| engine.is_playing(*id))
            .map(|(_, c)| c)
    }

    pub fn is_playing(&self, engine: &Engine) -> bool {
        self.playing(engine).is_some()
    }

    /// Whether it holds a line, playing or ended and not yet noticed.
    pub fn holds(&self) -> bool {
        self.playing.is_some()
    }

    /// Notices a line that ended: gives true once for it.
    pub fn ended(&mut self, engine: &Engine) -> bool {
        match &self.playing {
            Some((id, _)) if !engine.is_playing(*id) => {
                self.playing = None;
                true
            }
            _ => false,
        }
    }

    /// Moves the voice with the head.
    pub fn follow(&self, engine: &Engine, position: [f32; 3]) {
        if let Some((id, _)) = &self.playing {
            engine.set_position(*id, position);
        }
    }

    /// The mouth's open rate this frame while a line plays and lip sync
    /// is on; none otherwise, and the mouth keeps its own.
    /// With lip sync off the game hands the face no voice, and the
    /// loudness is not taken at all.
    pub fn lip(&mut self, engine: &Engine, lip_sync: bool) -> Option<f32> {
        if !lip_sync {
            return None;
        }
        let (id, _) = self.playing.as_ref()?;
        let samples = engine.tap(*id)?;
        Some(self.lip.value(Some(&samples)))
    }
}

/// A line that started in an offline run, and when.
#[derive(Debug, Clone, PartialEq)]
pub struct Said {
    pub time: f32,
    pub line: VoiceLine,
    /// How long it lasts at its pitch.
    pub seconds: f32,
}

/// What an offline run of a play list gives: the lines as they started,
/// the mouth's open rate each frame (none while nothing plays), the mix
/// in stereo and what could not be played.
pub struct Mixdown {
    pub said: Vec<Said>,
    pub lip: Vec<(f32, Option<f32>)>,
    pub samples: Vec<f32>,
    pub problems: Vec<String>,
}

/// Plays a play list from its first line, as CharaStudio's voice player
/// does, through a voice slot on a silent engine, frame by frame at
/// `fps` for `seconds`, with lip sync on; mixes it at `rate` Hz heard
/// from `listener`, the head at `head`.
#[allow(clippy::too_many_arguments)]
pub fn mixdown(
    game: &Game,
    list: &[VoiceLine],
    repeat: Repeat,
    pitch: f32,
    seconds: f32,
    fps: f32,
    rate: u32,
    listener: rk_audio::Listener,
    head: [f32; 3],
) -> Mixdown {
    let mut engine = Engine::null();
    engine.set_listener(listener);
    let mut clips = crate::sound_cues::Clips::default();
    let mut slot = VoiceSlot::default();
    let mut out = Mixdown {
        said: Vec::new(),
        lip: Vec::new(),
        samples: Vec::new(),
        problems: Vec::new(),
    };
    let mut index = (!list.is_empty()).then_some(0);
    let mut start = |index: usize, time: f32, engine: &mut Engine, slot: &mut VoiceSlot, out: &mut Mixdown| {
        let line = &list[index];
        match clips.get(game, &line.clip_ref()) {
            Ok(Some(clip)) => {
                let seconds = clip.seconds() / pitch.max(1e-3);
                if slot.play(engine, clip, line.clip_ref(), pitch, head) {
                    out.said.push(Said {
                        time,
                        line: line.clone(),
                        seconds,
                    });
                }
            }
            Ok(None) => {}
            Err(e) => out.problems.push(e),
        }
    };
    if let Some(i) = index {
        start(i, 0.0, &mut engine, &mut slot, &mut out);
    }
    let frames = (seconds * fps).round() as usize;
    let mut made = 0usize;
    for frame in 0..=frames {
        let time = frame as f32 / fps;
        if slot.ended(&engine) {
            index = index.and_then(|i| repeat.next(i, list.len()));
            if let Some(i) = index {
                start(i, time, &mut engine, &mut slot, &mut out);
            }
        }
        out.lip.push((time, slot.lip(&engine, true)));
        let until = (((frame + 1) as f64 / fps as f64) * rate as f64).round() as usize;
        let until = until.min((seconds as f64 * rate as f64).round() as usize);
        if until > made {
            let mut block = vec![0.0; (until - made) * 2];
            engine.render(&mut block, 2, rate);
            out.samples.extend_from_slice(&block);
            made = until;
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn rows(cells: &[&[&str]]) -> Rows {
        cells
            .iter()
            .map(|r| r.iter().map(|c| (*c).to_owned()).collect())
            .collect()
    }

    /// The game's own rows (`studio/info/07.unity3d`), the line sheet's
    /// two header rows included.
    fn sheets() -> Vec<(String, Rows)> {
        vec![
            (
                "VoiceGroup_07".to_owned(),
                rows(&[&["グループ番号", "名称"], &["30", "気さく"]]),
            ),
            (
                "VoiceCategory_07_30".to_owned(),
                rows(&[
                    &["カテゴリー番号", "名称"],
                    &["0", "汎用呼吸", "←淫乱汎用呼吸も入れる"],
                    &["1", "Ｈ呼吸愛撫不慣れ", ""],
                    &["6", "Ｈ呼吸挿入慣れ", ""],
                ]),
            ),
            (
                "Voice_30_00_00".to_owned(),
                rows(&[
                    &[
                        "汎用呼吸",
                        "30",
                        "",
                        "",
                        "sound/data/pcm/c30/h/14_00.unity3d",
                        "",
                        "",
                        "",
                    ],
                    &[
                        "管理番号",
                        "大きい項目",
                        "中間項目",
                        "表示名",
                        "バンドルパス",
                        "ファイル名",
                    ],
                    &[
                        "0",
                        "30",
                        "0",
                        "すぅ……はぁ……",
                        "sound/data/pcm/c30/h/14_00.unity3d",
                        "h_ko_30_00_000",
                        "",
                        "初めて・不慣れ",
                    ],
                    &[
                        "1",
                        "30",
                        "0",
                        "すぅ……すぅ……",
                        "sound/data/pcm/c30/h/14_00.unity3d",
                        "h_ko_30_00_001",
                        "",
                        "",
                    ],
                ]),
            ),
        ]
    }

    #[test]
    fn the_games_rows_read_into_groups_categories_and_lines() {
        let mut library = VoiceLibrary::default();
        library.add_bundle(Some("07"), &sheets());
        assert_eq!(library.groups.get(&30).map(String::as_str), Some("気さく"));
        assert_eq!(library.len(), 2);
        let line = library.line(30, 0, 1).expect("line 1");
        assert_eq!(line.text, "すぅ……すぅ……");
        assert_eq!(line.bundle, "sound/data/pcm/c30/h/14_00.unity3d");
        assert_eq!(line.clip, "h_ko_30_00_001");
        // Only the categories with lines are offered.
        let categories: Vec<_> = library.categories(30).collect();
        assert_eq!(categories, vec![(0, "汎用呼吸")]);
        assert_eq!(library.lines(30, 0).count(), 2);
        assert_eq!(library.by_clip(&line.clip_ref()), Some(line));
    }

    #[test]
    fn a_category_of_a_group_not_named_is_left_out() {
        let mut library = VoiceLibrary::default();
        let mut sheets = sheets();
        sheets.remove(0);
        library.add_bundle(Some("07"), &sheets);
        assert!(library.categories.is_empty());
        // Lines are read as the game reads them, by their own numbers.
        assert_eq!(library.len(), 2);
    }

    #[test]
    fn a_later_row_replaces_an_earlier_one() {
        let mut library = VoiceLibrary::default();
        library.add_bundle(Some("07"), &sheets());
        let mut again = sheets();
        again[2].1[2][5] = "replaced".to_owned();
        library.add_bundle(Some("07"), &again);
        assert_eq!(library.line(30, 0, 0).unwrap().clip, "replaced");
    }

    #[test]
    fn a_personality_picks_its_group() {
        let mut library = VoiceLibrary::default();
        library.add_bundle(Some("07"), &sheets());
        assert_eq!(library.group_of(30), Some(30));
        assert_eq!(library.group_of(3), None);
    }

    #[test]
    fn categories_read_in_english() {
        assert_eq!(category_label("汎用呼吸"), "General");
        assert_eq!(category_label("Ｈ呼吸愛撫不慣れ"), "Caress · Inexperienced");
        assert_eq!(category_label("Ｈ呼吸挿入慣れ"), "Insertion · Experienced");
        assert_eq!(category_label("Ｈ呼吸奉仕淫乱"), "Service · Very experienced");
        assert_eq!(category_label("Ｈ呼吸"), "Breath");
        assert_eq!(category_label("未知の言葉"), "未知の言葉");
    }

    #[test]
    fn pitch_is_the_cards_rate_between_094_and_106() {
        assert_eq!(pitch(0.0), 0.94);
        assert!((pitch(0.5) - 1.0).abs() < 1e-6);
        assert!((pitch(1.0) - 1.06).abs() < 1e-6);
        // The game's lerp clamps.
        assert_eq!(pitch(2.0), pitch(1.0));
        assert_eq!(pitch(-1.0), pitch(0.0));
    }

    #[test]
    fn lip_value_follows_the_games_rule() {
        let mut lip = LipSync::default();
        // A square wave of 0.1: RMS 0.1, times 3 is 0.3; rising from 0 the
        // mean of the two.
        let quiet = [0.1f32; LIP_SAMPLES];
        let v = lip.value(Some(&quiet));
        assert!((v - 0.15).abs() < 1e-5, "{v}");
        // Steady: the mean of 0.3 and 0.3.
        assert!((lip.value(Some(&quiet)) - 0.3).abs() < 1e-5);
        // Loud is clamped to 1 before smoothing: (1 + 0.3) / 2.
        let loud: Vec<f32> = (0..LIP_SAMPLES).map(|i| if i % 2 == 0 { 0.9 } else { -0.9 }).collect();
        assert!((lip.value(Some(&loud)) - 0.65).abs() < 1e-5);
        // Falling: a fifth of the new and four fifths of the last raw.
        let silent = [0.0f32; LIP_SAMPLES];
        assert!((lip.value(Some(&silent)) - 0.8).abs() < 1e-5);
        assert!(lip.value(Some(&silent)).abs() < 1e-5);
        // Nothing plays: 0, and the last loudness is kept for the next.
        lip.value(Some(&quiet));
        assert_eq!(lip.value(None), 0.0);
        assert!((lip.value(Some(&silent)) - 0.24).abs() < 1e-5);
    }

    #[test]
    fn the_mouth_opens_within_its_limits() {
        assert_eq!(mouth_rate(0.0, 1.0, 0.5), 0.5);
        assert!((mouth_rate(0.2, 1.0, 0.5) - 0.6).abs() < 1e-5);
        assert_eq!(mouth_rate(0.2, 1.0, 0.0), 0.2);
        assert_eq!(mouth_rate(0.2, 1.0, 3.0), 1.0);
    }

    #[test]
    fn repeat_modes_go_on_as_studios() {
        assert_eq!(Repeat::None.next(0, 3), Some(1));
        assert_eq!(Repeat::None.next(2, 3), None);
        assert_eq!(Repeat::All.next(2, 3), Some(0));
        assert_eq!(Repeat::One.next(1, 3), Some(1));
        assert_eq!(Repeat::All.next(0, 0), None);
    }

    fn tone(seconds: f32) -> Arc<Decoded> {
        let n = (22_050.0 * seconds) as usize;
        let samples: Vec<f32> = (0..n).map(|i| (i as f32 * 0.05).sin() * 0.5).collect();
        Arc::new(Decoded {
            rate: 22_050,
            channels: 1,
            samples: samples.into(),
        })
    }

    fn clip(name: &str) -> ClipRef {
        ClipRef {
            bundle: "b".to_owned(),
            name: name.to_owned(),
        }
    }

    /// Lets the silent engine play on for `seconds`.
    fn run(engine: &Engine, seconds: f32) {
        let mut out = vec![0.0; (48_000.0 * seconds) as usize * 2];
        engine.render(&mut out, 2, 48_000);
    }

    #[test]
    fn a_slot_plays_one_line_at_a_time_and_moves_the_mouth() {
        let mut engine = Engine::null();
        let mut slot = VoiceSlot::default();
        assert!(slot.play(&mut engine, tone(0.5), clip("a"), 1.0, [0.0; 3]));
        assert!(slot.play(&mut engine, tone(0.5), clip("b"), 1.0, [0.0; 3]));
        assert_eq!(engine.active(), 1, "a new line stops the old one");
        assert_eq!(slot.playing(&engine), Some(&clip("b")));
        run(&engine, 0.1);
        let open = slot.lip(&engine, true).unwrap();
        // A sine of 0.5 is loud enough to open it fully; rising from shut
        // the mean of the two.
        assert!((open - 0.5).abs() < 1e-5, "{open}");
        assert!((slot.lip(&engine, true).unwrap() - 1.0).abs() < 1e-5);
        // With lip sync off the mouth keeps its own.
        assert_eq!(slot.lip(&engine, false), None);
        assert!(!slot.ended(&engine));
        run(&engine, 0.5);
        assert!(!slot.is_playing(&engine));
        assert!(slot.ended(&engine));
        assert!(!slot.ended(&engine), "said once");
        assert_eq!(slot.lip(&engine, true), None);
    }

    #[test]
    fn pitch_changes_how_long_a_line_lasts() {
        let mut engine = Engine::null();
        let mut slot = VoiceSlot::default();
        slot.play(&mut engine, tone(1.0), clip("a"), 1.06, [0.0; 3]);
        run(&engine, 0.95);
        assert!(!slot.is_playing(&engine), "1.06 plays a second in 0.943 s");
        slot.play(&mut engine, tone(1.0), clip("a"), 0.94, [0.0; 3]);
        run(&engine, 1.05);
        assert!(slot.is_playing(&engine), "0.94 plays it in 1.064 s");
    }

    #[test]
    fn nothing_starts_while_the_scene_is_silent() {
        let mut engine = Engine::null();
        engine.set_enabled(false);
        let mut slot = VoiceSlot::default();
        assert!(!slot.play(&mut engine, tone(0.5), clip("a"), 1.0, [0.0; 3]));
        assert!(!slot.is_playing(&engine));
    }

    #[test]
    fn studios_library_reads_from_the_game() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let library = VoiceLibrary::read(&game);
        if library.is_empty() {
            eprintln!("skipped: no voice lists");
            return;
        }
        eprintln!(
            "{} groups, {} categories, {} lines",
            library.groups.len(),
            library.categories.len(),
            library.len()
        );
        let mut names: Vec<&String> = library.categories.values().collect();
        names.sort();
        names.dedup();
        for n in &names {
            eprintln!("  {n} -> {}", category_label(n));
        }
        // Group 0 is the Sexy personality, and its first line is its own.
        assert_eq!(library.group_of(0), Some(0));
        let line = library.line(0, 0, 0).expect("line 0 of group 0");
        assert!(line.bundle.starts_with("sound/data/pcm/c00/"), "{}", line.bundle);
        assert!(library.group_of(30).is_some());
    }

    #[test]
    fn english_names_are_keyed_by_the_fnv_hash_of_the_text() {
        // The FNV-1a 64 test vectors.
        assert_eq!(fnv1a64(""), 0xcbf2_9ce4_8422_2325);
        assert_eq!(fnv1a64("a"), 0xaf63_dc4c_8601_ec8c);
        assert_eq!(fnv1a64("foobar"), 0x8594_4171_f739_67e8);
        assert!(english_names().len() >= 38);
        // A text not listed keeps the game's words.
        assert_eq!(english("not a line"), "not a line");
        let line = VoiceLine {
            group: 0,
            category: 0,
            number: 4,
            text: "not a line".to_owned(),
            bundle: String::new(),
            clip: String::new(),
        };
        assert_eq!(line.label(), "#5 not a line");
    }

    #[test]
    fn every_line_of_the_games_library_has_an_english_name() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let library = VoiceLibrary::read(&game);
        if library.is_empty() {
            eprintln!("skipped: no voice lists");
            return;
        }
        let missing: Vec<&str> = library
            .all()
            .map(|l| l.text.as_str())
            .filter(|t| !has_english(t))
            .collect();
        assert!(
            missing.is_empty(),
            "{} lines without English: {:?}",
            missing.len(),
            &missing[..missing.len().min(5)]
        );
    }

    #[test]
    fn a_real_line_moves_the_mouth_on_the_silent_engine() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let library = VoiceLibrary::read(&game);
        // The shortest of the first Sexy lines of H breath while caressed,
        // as pitched by a card at the middle of the slider.
        let mut clips = crate::sound_cues::Clips::default();
        let Some((line, clip)) = library
            .lines(0, 1)
            .take(8)
            .filter_map(|l| Some((l.clone(), clips.get(&game, &l.clip_ref()).ok()??)))
            .min_by(|a, b| a.1.seconds().total_cmp(&b.1.seconds()))
        else {
            eprintln!("skipped: no voice lists");
            return;
        };
        let listener = rk_audio::Listener {
            position: [0.0, 1.4, 1.0],
            right: [1.0, 0.0, 0.0],
            ..rk_audio::Listener::default()
        };
        let seconds = clip.seconds() / pitch(0.5) + 1.0;
        let run = mixdown(
            &game,
            std::slice::from_ref(&line),
            Repeat::None,
            pitch(0.5),
            seconds,
            30.0,
            48_000,
            listener,
            [0.0, 1.4, 0.0],
        );
        assert!(run.problems.is_empty(), "{:?}", run.problems);
        assert_eq!(run.said.len(), 1);
        eprintln!("{} {} ({:.2} s): {}", line.bundle, line.clip, clip.seconds(), line.text);
        let mut open = 0;
        for (t, v) in &run.lip {
            if let Some(v) = v {
                eprintln!("  {t:5.2} s  {v:.3} {}", "#".repeat((v * 40.0) as usize));
                open += usize::from(*v > 0.05);
            }
        }
        // It opens while the line sounds and is shut once it ended.
        assert!(open > 3, "{open}");
        let end = run.lip.iter().rposition(|(_, v)| v.is_some()).unwrap();
        assert!(
            (run.lip[end].0 - clip.seconds()).abs() < 0.1,
            "ends at {}",
            run.lip[end].0
        );
        assert!(run.lip[end + 1..].iter().all(|(_, v)| v.is_none()));
    }
}
