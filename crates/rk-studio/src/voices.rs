// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The characters' voices (`rk_chara::voices`): the lines keyed on a
//! character's Voice row of the Timeline, and the mouth that follows the
//! voice.
//!
//! Each character has one voice slot. A line plays from her head at the
//! pitch of her card, and stops the one that played: a line tried in the
//! line picker, or one keyed on the Timeline, which plays when playback
//! passes its frame. Scrubbing and stepping say nothing. Pause holds a
//! line, Stop ends it.
//!
//! The Voice row is CharaStudio's play list on the Timeline: its keys in
//! order are the list, and a line added without a frame goes right after
//! the one before ends. The list's repeat mode is the row's: Off says each
//! line when playback passes it; All loops the row on its own, every line
//! again each time the row's last line ends; One says the row's last line
//! again each time it ends. An older scene's play list is made into keys
//! from the start of the row (`migrate`).

use crate::scene::{Content, ObjectId, VoiceEntry, VoiceSettings};
use crate::sequence::VoiceKey;
use crate::state::{Playback, State};
use rk_chara::breath::Breather;
use rk_chara::recordings::Set;
use rk_chara::sound_cues::ClipRef;
use rk_chara::voices::{Repeat, VoiceLibrary, VoiceLine, VoiceSlot, HEAD};
use std::collections::{HashMap, HashSet};
use std::path::PathBuf;
use std::sync::Arc;

#[derive(Default)]
struct Slot {
    voice: VoiceSlot,
    /// Her breathing, while she plays an H position.
    breath: Breather,
    /// The line plays through a pause: one tried while the scene was
    /// paused.
    free: bool,
}

/// Where the line picker puts the line chosen.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Target {
    /// Right after the row's last line ends.
    Next,
    /// On a frame.
    At(i32),
    /// In place of the line keyed on a frame.
    Change(i32),
}

/// The Timeline's line picker, while it is open.
#[derive(Debug, Clone)]
pub struct Picker {
    pub object: ObjectId,
    pub target: Target,
    /// The category shown, and the line chosen in the character's group.
    pub category: Option<i32>,
    pub line: Option<i32>,
    pub search: String,
    /// The search the list was last narrowed by.
    pub searched: String,
    /// Where it opened: its left edge, and the row it belongs to, which
    /// it keeps clear of.
    pub at: egui::Pos2,
    pub row: egui::Rect,
    /// The pass it opened on.
    pub opened: u64,
    /// Where it was drawn last, for a press outside it to close it.
    pub rect: Option<egui::Rect>,
    /// The chosen line is to be scrolled into view.
    pub reveal: bool,
}

/// What a game's story lets a character say: the last samples of it.
pub struct StoryVoice {
    pub who: ObjectId,
    pub samples: [f32; rk_audio::TAP],
}

#[derive(Default)]
pub struct Voices {
    /// The voice of the story that plays, and whose mouth moved with it
    /// last frame.
    pub story: Option<StoryVoice>,
    story_lip: rk_chara::voices::LipSync,
    story_was: Option<ObjectId>,
    /// CharaStudio's voice library, and the content it was read from.
    library: Option<(PathBuf, Arc<VoiceLibrary>)>,
    slots: HashMap<ObjectId, Slot>,
    /// The scene's time last frame, and whether it played.
    last: Option<(f32, bool)>,
    /// Whether each voice's clips are in the open content, once asked.
    pub(crate) heard: HashMap<i64, bool>,
    /// How the scene played last frame.
    seen: Option<Playback>,
    /// The line last chosen for each character, which the line picker
    /// opens on.
    pub browse: HashMap<ObjectId, VoiceEntry>,
    /// The Timeline's line picker, while it is open.
    pub picker: Option<Picker>,
    /// A line to say once the character is built, and how far into it:
    /// for scripted pictures.
    pub pending: Option<(ObjectId, VoiceEntry, f32)>,
    /// What was already said in the log.
    said: HashSet<String>,
    /// The lists the characters breathe by.
    pub(crate) breathing: crate::breath::Breathing,
    /// The scene's time last frame the breathing saw.
    breath_clock: Option<f32>,
    /// The voice pitch of each character with keyed lines, for the lines'
    /// lengths on the Timeline.
    pitches: HashMap<ObjectId, f32>,
    /// The button whose press closed the line picker, until it is let go.
    swallowing: Option<egui::PointerButton>,
    /// The project's imported game lines (`game_voices`), read when the
    /// line picker opens.
    imported: Option<Vec<(String, rk_chara::game_voices::VoiceTags)>>,
    /// Imported lines' sounds, decoded, and how long they last.
    files: Option<rk_audio::ClipCache>,
    file_lengths: HashMap<String, Option<f32>>,
}

impl Voices {
    /// The voice library, once it was read.
    pub fn library_ref(&self) -> Option<&VoiceLibrary> {
        self.library.as_ref().map(|(_, l)| &**l)
    }

    /// The line a character says now.
    #[cfg(test)]
    pub fn playing<'a>(&'a self, id: ObjectId, engine: &rk_audio::Engine) -> Option<&'a ClipRef> {
        self.slots.get(&id)?.voice.playing(engine)
    }

    /// Forgets the project's imported lines, to read them again.
    pub fn forget_imported(&mut self) {
        self.imported = None;
        self.file_lengths.clear();
        self.files = None;
    }

    /// The project's imported lines, as last read.
    pub fn imported_ref(&self) -> &[(String, rk_chara::game_voices::VoiceTags)] {
        self.imported.as_deref().unwrap_or_default()
    }

    /// Whether any character says a line, for the view to keep drawing;
    /// in a pause only a line tried there.
    pub fn busy(&self, engine: &rk_audio::Engine) -> bool {
        let paused = engine.is_paused();
        self.slots.values().any(|s| s.voice.holds() && (!paused || s.free))
    }
}

/// The voice library with the breaths of a character's own voice, which
/// CharaStudio's does not list for AiComi's voices.
pub fn library_of(st: &mut State, id: ObjectId) -> Option<Arc<VoiceLibrary>> {
    let library = library(st)?;
    let Some(voice) = personality(st, id).filter(|v| Set::of(*v).0 == Set::Aicomi) else {
        return Some(library);
    };
    if library.group_of(voice).is_some() {
        return Some(library);
    }
    let game = st.content()?;
    let (_, kept) = st.voices.library.as_mut()?;
    Arc::make_mut(kept).add_voice(&game, voice);
    Some(kept.clone())
}

/// CharaStudio's voice library of the open content, read once.
pub fn library(st: &mut State) -> Option<Arc<VoiceLibrary>> {
    let mods = st.project.mods_dir();
    if let Some((at, library)) = &st.voices.library {
        if *at == mods {
            return Some(library.clone());
        }
    }
    let game = st.content()?;
    let library = Arc::new(VoiceLibrary::read(&game));
    st.voices.heard.clear();
    st.voices.library = Some((mods, library.clone()));
    Some(library)
}

/// A group of the library by its personality's name, or its own.
pub fn group_name(group: i32, own: &str) -> String {
    rk_chara::recordings::name(group.into()).unwrap_or_else(|| own.to_owned())
}

/// The group whose lines a character picks from: her voice's
/// personality's (`personality`), else the first.
pub fn group(st: &mut State, id: ObjectId, library: &VoiceLibrary) -> Option<i32> {
    let has = |g: i32| library.categories(g).next().is_some();
    personality(st, id)
        .and_then(|p| library.group_of(p))
        .filter(|g| has(*g))
        .or_else(|| library.groups.keys().copied().find(|g| has(*g)))
}

/// The personality whose recordings are a character's voice, by their
/// number: the one chosen in the scene, else her own.
pub fn personality(st: &mut State, id: ObjectId) -> Option<i64> {
    settings(st, id).personality.or_else(|| own_voice(st, id))
}

/// A character's own voice: of those of her personality the first that can
/// be heard here, and there is none of a man.
pub fn own_voice(st: &mut State, id: ObjectId) -> Option<i64> {
    let own = rk_chara::recordings::of(&who(st, id)?);
    let heard = own.iter().copied().find(|v| is_heard(st, *v));
    heard.or_else(|| own.first().copied())
}

/// Whether a voice's clips are in the open content.
fn is_heard(st: &mut State, voice: i64) -> bool {
    if let Some(heard) = st.voices.heard.get(&voice) {
        return *heard;
    }
    let Some(game) = st.content() else { return false };
    let heard = rk_chara::recordings::has_clips(&game, voice);
    st.voices.heard.insert(voice, heard);
    heard
}

/// The voices to choose from, with their names: CharaStudio's groups and
/// the voices of AiComi that can be heard here.
pub fn choices(st: &mut State, library: &VoiceLibrary) -> Vec<(i64, String)> {
    let listed = library
        .groups
        .iter()
        .filter(|(g, _)| library.categories(**g).next().is_some());
    let mut out: Vec<(i64, String)> = listed.map(|(g, n)| (i64::from(*g), group_name(*g, n))).collect();
    for voice in rk_chara::recordings::all() {
        if !out.iter().any(|(v, _)| *v == voice) && Set::of(voice).0 == Set::Aicomi && is_heard(st, voice) {
            out.push((voice, rk_chara::recordings::name(voice).unwrap_or_default()));
        }
    }
    let order = rk_chara::recordings::all();
    out.sort_by_key(|(v, _)| order.iter().position(|o| o == v).unwrap_or(order.len()));
    out
}

/// Who a character is: its card's profile, or as the scene changed it.
fn who(st: &mut State, id: ObjectId) -> Option<rk_chara::profile::Profile> {
    let (card, own) = match st.doc.scene().get(id).map(|o| &o.content) {
        Some(Content::Character { card, profile, .. }) => (card.clone(), profile.clone()),
        _ => return None,
    };
    let card = st.profile(&card);
    match (own, card) {
        (Some(own), Some(card)) => Some(own.of(&card)),
        (own, card) => own.map(|p| *p).or(card),
    }
}

/// Changes a character's voice settings as one step of the history.
fn edit_settings(st: &mut State, id: ObjectId, change: impl FnOnce(&mut VoiceSettings)) {
    let Some(mut object) = st.doc.scene().get(id).cloned() else {
        return;
    };
    let Content::Character { voice, .. } = &mut object.content else {
        return;
    };
    let mut settings = voice.as_deref().cloned().unwrap_or_default();
    change(&mut settings);
    *voice = (settings != VoiceSettings::default()).then(|| Box::new(settings));
    st.doc.edit(object, false);
}

/// Chooses the personality of a character's voice, as one step of the
/// history: the line picker lists its lines, and she breathes with it.
pub fn set_personality(st: &mut State, id: ObjectId, personality: i64) {
    edit_settings(st, id, |s| s.personality = Some(personality));
    st.voices.browse.remove(&id);
}

/// Mutes or unmutes the sounds of a character's animation, as one step of
/// the history.
pub fn set_sounds_off(st: &mut State, id: ObjectId, off: bool) {
    edit_settings(st, id, |s| s.sounds_off = off);
}

/// Whether the character's card at the scene's time is the female half of
/// an oral H position: one whose look-at file aims the shaft at her mouth
/// in some state (`rk_chara::dan_look`).
pub fn oral_now(st: &State, id: ObjectId) -> bool {
    st.cues
        .halves_played
        .get(&id)
        .is_some_and(|p| p.half.female && p.half.oral)
}

/// A character's voice player as the scene has it.
pub fn settings(st: &State, id: ObjectId) -> VoiceSettings {
    match st.doc.scene().get(id).map(|o| &o.content) {
        Some(Content::Character { voice: Some(v), .. }) => (**v).clone(),
        _ => VoiceSettings::default(),
    }
}

/// How high a character speaks.
pub fn pitch(st: &mut State, id: ObjectId) -> f32 {
    // The profile keeps the card's slider in whole percent.
    let percent = who(st, id).unwrap_or_default().pitch;
    rk_chara::voices::pitch(percent / 100.0)
}

/// Whether a keyed line is a sound file of the project, an imported game
/// line, rather than a clip of the game: its bundle is empty and its clip
/// is the file's path in the project.
pub fn is_file(clip: &ClipRef) -> bool {
    clip.bundle.is_empty()
}

/// The project's imported game lines, read once until forgotten.
pub fn imported(st: &mut State) -> &[(String, rk_chara::game_voices::VoiceTags)] {
    if st.voices.imported.is_none() {
        crate::translations::ensure(st);
        let found = if st.project.is_none() {
            Vec::new()
        } else {
            crate::game_voices::imported(&st.project.root)
        };
        st.voices.imported = Some(found);
    }
    st.voices.imported_ref()
}

/// A sound file of the project, decoded once and kept while it is heard.
fn file_clip(st: &mut State, rel: &str) -> Result<Option<Arc<rk_audio::Decoded>>, String> {
    if st.project.is_none() {
        return Ok(None);
    }
    let path = st.project.root.join(rel);
    let cache = st
        .voices
        .files
        .get_or_insert_with(|| rk_audio::ClipCache::new(32 << 20));
    cache
        .get_or_load(rel, || {
            let bytes = std::fs::read(&path).map_err(|e| rk_audio::Error::Format(e.to_string()))?;
            rk_audio::decode(&bytes)
        })
        .map(Some)
        .map_err(|e| format!("The sound {rel} could not be read: {e}"))
}

/// How long a sound file of the project lasts, from its headers.
fn file_seconds(st: &mut State, rel: &str) -> Option<f32> {
    if let Some(known) = st.voices.file_lengths.get(rel) {
        return *known;
    }
    let found = std::fs::read(st.project.root.join(rel))
        .ok()
        .and_then(|b| crate::scene_sound::file_seconds(&b));
    st.voices.file_lengths.insert(rel.to_owned(), found);
    found
}

/// Where a character's head is, which her voice plays from.
fn head(st: &State, id: ObjectId) -> Option<[f32; 3]> {
    let live = st.live.as_ref()?;
    live.bone_position(id, Some(HEAD))
        .or_else(|| live.bone_position(id, None))
        .map(Into::into)
}

/// Says a line on a character, stopping what she says. Gives whether it
/// started.
pub fn say(st: &mut State, id: ObjectId, clip: &ClipRef) -> bool {
    say_from(st, id, clip, 0.0, false)
}

/// Tries a line on a character, as the line picker's Try does: in a pause
/// it plays all the same, the rest of the scene held.
pub fn try_line(st: &mut State, id: ObjectId, clip: &ClipRef) -> bool {
    let free = st.audio.is_paused();
    say_from(st, id, clip, 0.0, free)
}

/// Says a line on a character `into` seconds of the scene into it, and
/// through a pause when `free`.
fn say_from(st: &mut State, id: ObjectId, clip: &ClipRef, into: f32, free: bool) -> bool {
    let got = if is_file(clip) {
        file_clip(st, &clip.name)
    } else {
        let Some(game) = st.content() else { return false };
        st.cues.clips.get(&game, clip)
    };
    let Some(position) = head(st, id) else { return false };
    let pitch = pitch(st, id);
    let slot = st.voices.slots.entry(id).or_default();
    match got {
        Ok(Some(decoded)) => {
            let params = rk_audio::PlayParams {
                // The scene's seconds go by at her pitch in the clip.
                start: into.max(0.0) * pitch,
                through_pause: free,
                ..rk_chara::voices::voice_params(pitch, position)
            };
            let started = slot.voice.play_from(&mut st.audio, decoded, clip.clone(), params);
            if started {
                slot.breath.line();
                slot.free = free;
            }
            started
        }
        Ok(None) => {
            slot.voice.stop(&mut st.audio);
            false
        }
        Err(e) => {
            slot.voice.stop(&mut st.audio);
            if st.voices.said.insert(e.clone()) {
                st.log.warn(e);
            }
            false
        }
    }
}

/// Stops what a character says.
pub fn stop(st: &mut State, id: ObjectId) {
    if let Some(slot) = st.voices.slots.get_mut(&id) {
        slot.voice.stop(&mut st.audio);
        slot.breath.reset();
    }
    crate::breath::forget(st, id);
    if let Some(live) = st.live.as_mut() {
        live.set_voice(id, None);
    }
}

/// How long a line lasts on a character, at the pitch of her card; none
/// while its sound cannot be read.
pub fn line_seconds(st: &mut State, id: ObjectId, clip: &ClipRef) -> Option<f32> {
    let seconds = if is_file(clip) {
        file_seconds(st, &clip.name)?
    } else {
        let game = st.content()?;
        st.cues.clips.seconds(&game, clip)?
    };
    let pitch = pitch(st, id);
    Some(seconds / pitch.max(0.01))
}

/// How long a keyed line lasts, once the voices read it: for drawing.
pub fn known_seconds(st: &State, id: ObjectId, clip: &ClipRef) -> Option<f32> {
    let pitch = st.voices.pitches.get(&id).copied().unwrap_or(1.0);
    let seconds = if is_file(clip) {
        st.voices.file_lengths.get(&clip.name).copied().flatten()?
    } else {
        st.cues.clips.known_seconds(clip)?
    };
    Some(seconds / pitch.max(0.01))
}

/// Reads the lengths of the keyed lines, for `known_seconds`.
fn know_lengths(st: &mut State) {
    let rows: Vec<(ObjectId, Vec<ClipRef>)> = st
        .doc
        .scene()
        .sequence
        .tracks
        .iter()
        .filter(|t| !t.voice.is_empty())
        .map(|t| (t.object, t.voice.iter().map(VoiceKey::clip_ref).collect()))
        .collect();
    if rows.is_empty() {
        return;
    }
    // Imported lines are named from their files' tags.
    if rows.iter().any(|(_, clips)| clips.iter().any(is_file)) {
        imported(st);
    }
    let game = st.content();
    for (id, clips) in rows {
        let pitch = pitch(st, id);
        st.voices.pitches.insert(id, pitch);
        for clip in &clips {
            if is_file(clip) {
                file_seconds(st, &clip.name);
            } else if let Some(game) = &game {
                st.cues.clips.seconds(game, clip);
            }
        }
    }
}

/// The frame of the line under the playhead, else of the one selected.
pub fn line_at_playhead(st: &State, id: ObjectId) -> Option<i32> {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let keys = &sequence.track(id)?.voice;
    let now = crate::timeline::now(st) / fps;
    // The last line started by now, while it lasts, or the one keyed here.
    let last = keys.iter().rev().find(|k| k.time <= now + 0.5 / fps)?;
    let lasts = known_seconds(st, id, &last.clip_ref()).unwrap_or(0.0);
    let here = crate::timeline::frame_of(last.time, fps) == (now * fps).round() as i32;
    (here || now < last.time + lasts).then(|| crate::timeline::frame_of(last.time, fps))
}

/// The frame right after a row's last line ends: the start for a row
/// without lines. `seconds` says how long a line lasts.
pub fn after_last(keys: &[VoiceKey], fps: f32, mut seconds: impl FnMut(&VoiceKey) -> Option<f32>) -> i32 {
    let fps = fps.max(1.0);
    keys.iter()
        .map(|k| {
            let end = k.time + seconds(k).unwrap_or(0.0);
            // A frame in, as the clock lands on frames.
            ((end * fps) - 1e-3).ceil().max((k.time * fps).round() + 1.0) as i32
        })
        .max()
        .unwrap_or(0)
}

/// Puts a line on a character's Voice row as one step of the history:
/// right after the last line, on a frame, or in place of the line on a
/// frame. The sequence grows to hold the line to its end. Gives the frame.
pub fn place(st: &mut State, id: ObjectId, line: &VoiceLine, target: Target) -> i32 {
    let name = st.doc.scene().get(id).map(|o| o.name.clone()).unwrap_or_default();
    let mut sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    let keys = sequence.track(id).map(|t| t.voice.clone()).unwrap_or_default();
    let frame = match target {
        Target::Next => after_last(&keys, fps, |k| line_seconds(st, id, &k.clip_ref())),
        Target::At(frame) | Target::Change(frame) => frame.max(0),
    };
    let key = VoiceKey {
        time: 0.0,
        bundle: line.bundle.clone(),
        clip: line.clip.clone(),
    };
    let lasts = line_seconds(st, id, &line.clip_ref()).unwrap_or(0.0);
    sequence.track_mut(id, &name).put_voice(key, frame, fps);
    let end = (((frame as f32 / fps + lasts) * fps).ceil() / fps).min(3600.0);
    let grew = end > sequence.length;
    if grew {
        sequence.length = end;
    }
    st.doc.edit_sequence(sequence, false);
    if grew {
        st.log
            .info(format!("End moved to frame {} for the line", (end * fps).round()));
    }
    st.voices.browse.insert(
        id,
        VoiceEntry {
            group: line.group,
            category: line.category,
            number: line.number,
        },
    );
    frame
}

/// How a character's Voice row repeats.
pub fn repeat_of(st: &State, id: ObjectId) -> Repeat {
    st.doc
        .scene()
        .sequence
        .track(id)
        .map_or(Repeat::None, |t| t.voice_repeat)
}

/// Sets how a character's Voice row repeats, as one step of the history.
pub fn set_repeat(st: &mut State, id: ObjectId, repeat: Repeat) {
    let name = st.doc.scene().get(id).map(|o| o.name.clone()).unwrap_or_default();
    let mut sequence = st.doc.scene().sequence.clone();
    sequence.track_mut(id, &name).voice_repeat = repeat;
    st.doc.edit_sequence(sequence, false);
}

/// How often each of a row's lines comes round again, in seconds, by the
/// row's repeat mode: All, every line once the row's last line ended;
/// One, the last line once it ended; none for Off, or a length not known.
pub fn repeats(
    keys: &[VoiceKey],
    repeat: Repeat,
    mut seconds: impl FnMut(&VoiceKey) -> Option<f32>,
) -> Vec<Option<f32>> {
    const SHORTEST: f32 = 0.05;
    let mut out = vec![None; keys.len()];
    match repeat {
        Repeat::None => {}
        Repeat::All => {
            let mut end: Option<f32> = Some(0.0);
            for k in keys {
                end = end.zip(seconds(k)).map(|(e, s)| e.max(k.time + s));
            }
            if let Some(end) = end.filter(|e| *e >= SHORTEST) {
                out.iter_mut().for_each(|o| *o = Some(end));
            }
        }
        Repeat::One => {
            if let (Some(last), Some(o)) = (keys.last(), out.last_mut()) {
                *o = seconds(last).filter(|s| *s >= SHORTEST);
            }
        }
    }
    out
}

/// A row's lines in the order an older scene's play list had them, back
/// to back from `start`: each a frame and its key. A line the library no
/// longer has is left out; `seconds` says how long a line lasts.
pub fn list_keys(
    list: &[VoiceEntry],
    library: &VoiceLibrary,
    fps: f32,
    start: i32,
    mut seconds: impl FnMut(&VoiceLine) -> Option<f32>,
) -> Vec<(i32, VoiceKey)> {
    let fps = fps.max(1.0);
    let mut frame = start;
    let mut out = Vec::new();
    for e in list {
        let Some(line) = library.line(e.group, e.category, e.number) else {
            continue;
        };
        let key = VoiceKey {
            time: frame as f32 / fps,
            bundle: line.bundle.clone(),
            clip: line.clip.clone(),
        };
        let next = after_last(std::slice::from_ref(&key), fps, |_| seconds(line));
        out.push((frame, key));
        frame = next;
    }
    out
}

/// Makes the play lists of an older scene into keys of the characters'
/// Voice rows, after any lines they have, with the list's repeat mode;
/// in the same step of the history as the one before. Waits for the
/// voice library.
pub fn migrate(st: &mut State) {
    let listed: Vec<(ObjectId, String, VoiceSettings)> = st
        .doc
        .scene()
        .objects()
        .iter()
        .filter_map(|o| match &o.content {
            Content::Character { voice: Some(v), .. } if !v.list.is_empty() => {
                Some((o.id, o.name.clone(), (**v).clone()))
            }
            _ => None,
        })
        .collect();
    if listed.is_empty() {
        return;
    }
    let Some(library) = library(st).filter(|l| !l.is_empty()) else {
        return;
    };
    migrate_lists(st, listed, &library, &mut line_seconds);
}

/// `migrate` with the library and the lines' lengths given.
fn migrate_lists(
    st: &mut State,
    listed: Vec<(ObjectId, String, VoiceSettings)>,
    library: &VoiceLibrary,
    line_seconds: &mut dyn FnMut(&mut State, ObjectId, &ClipRef) -> Option<f32>,
) {
    let mut sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    let mut settings_now = Vec::new();
    for (id, name, mut settings) in listed {
        let keys = sequence.track(id).map(|t| t.voice.clone()).unwrap_or_default();
        let start = after_last(&keys, fps, |k| line_seconds(st, id, &k.clip_ref()));
        let made = list_keys(&settings.list, library, fps, start, |l| {
            line_seconds(st, id, &l.clip_ref())
        });
        let end = made
            .last()
            .map(|(f, k)| {
                let lasts = library
                    .by_clip(&k.clip_ref())
                    .and_then(|l| line_seconds(st, id, &l.clip_ref()))
                    .unwrap_or(0.0);
                *f as f32 / fps + lasts
            })
            .unwrap_or(0.0);
        let track = sequence.track_mut(id, &name);
        for (frame, key) in made {
            track.put_voice(key, frame, fps);
        }
        if settings.repeat != Repeat::None {
            track.voice_repeat = settings.repeat;
        }
        sequence.length = sequence.length.max(((end * fps).ceil() / fps).min(3600.0));
        settings.list.clear();
        settings.repeat = Repeat::None;
        settings_now.push((id, settings));
    }
    st.doc.change_now(|scene| {
        scene.sequence = sequence;
        for (id, settings) in settings_now {
            if let Some(Content::Character { voice, .. }) = scene.get_mut(id).map(|o| &mut o.content) {
                *voice = (settings != VoiceSettings::default()).then(|| Box::new(settings));
            }
        }
    });
}

/// Whether a key at `at` is passed between two frames of playback at
/// `from` and `now`, `from` counted when playback started on it. A time
/// that went back wrapped around a loop: the keys after `from` and those
/// up to `now` are passed.
pub fn crossed(from: f32, now: f32, at: f32, started: bool) -> bool {
    const EPS: f32 = 1e-5;
    let after = if started { at >= from - EPS } else { at > from + EPS };
    if now + EPS >= from {
        after && at <= now + EPS
    } else {
        after || at <= now + EPS
    }
}

/// As `crossed`, for a line that comes round again `every` seconds after
/// `at`. A time that went back wrapped around the loop from `bounds.1`
/// to `bounds.0`, and the row's time starts over with it.
pub fn crossed_every(from: f32, now: f32, at: f32, started: bool, every: Option<f32>, bounds: (f32, f32)) -> bool {
    const EPS: f32 = 1e-5;
    let Some(every) = every.filter(|e| *e > EPS) else {
        return crossed(from, now, at, started);
    };
    // Whether a time `at + n * every` lies between `low` and `high`.
    let between = |low: f32, high: f32, with_low: bool| {
        if high + EPS < at {
            return false;
        }
        let mut time = at + ((low - at) / every).ceil().max(0.0) * every;
        if time < low - EPS || (!with_low && time <= low + EPS) {
            time += every;
        }
        time <= high + EPS
    };
    if now + EPS >= from {
        between(from, now, started)
    } else {
        between(from, bounds.1, started) || between(bounds.0, now, true)
    }
}

/// The line a row says at `now` when playback starts there: of the lines
/// started by then (a repeat counting as a start, `every`), the last one,
/// while it lasts (`seconds`). Gives its index and how far into it `now`
/// is. A line that starts right at `now` is left to `crossed`.
pub fn under(keys: &[VoiceKey], now: f32, every: &[Option<f32>], seconds: &[Option<f32>]) -> Option<(usize, f32)> {
    const EPS: f32 = 1e-4;
    let mut last: Option<(usize, f32)> = None;
    for (i, key) in keys.iter().enumerate() {
        if now + EPS < key.time {
            continue;
        }
        let start = match every.get(i).copied().flatten().filter(|e| *e > EPS) {
            Some(e) => key.time + ((now + EPS - key.time) / e).floor() * e,
            None => key.time,
        };
        if last.is_none_or(|(_, s)| start >= s) {
            last = Some((i, start));
        }
    }
    let (i, start) = last?;
    let into = now - start;
    let lasts = seconds.get(i).copied().flatten()?;
    (into > EPS && into < lasts).then_some((i, into))
}

/// The keyed lines playback passed this frame, by character, in time
/// order, each with how far into it to start: when playback starts in the
/// middle of a line, that line from there first. Only while the scene
/// plays: a scrub or a step passes none.
fn passed(st: &mut State, playing: bool) -> Vec<(ObjectId, ClipRef, f32)> {
    let (now, only) = match st.solo {
        Some(id) => (st.solo_time, Some(id)),
        None => (st.clock, None),
    };
    let last = st.voices.last.replace((now, playing));
    if !playing {
        return Vec::new();
    }
    let (from, started) = match last {
        Some((t, true)) => (t, false),
        Some((t, false)) => (t, true),
        None => (now, true),
    };
    // Where playing starts over.
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let bounds = match (only, sequence.loop_range) {
        (None, Some([a, b])) => (a as f32 / fps, b as f32 / fps),
        _ => (0.0, sequence.length),
    };
    let rows: Vec<(ObjectId, Vec<VoiceKey>, Repeat)> = sequence
        .tracks
        .iter()
        .filter(|t| !t.voice.is_empty() && only.is_none_or(|id| id == t.object))
        .map(|t| (t.object, t.voice.clone(), t.voice_repeat))
        .collect();
    let mut out = Vec::new();
    let mut middle = Vec::new();
    for (object, keys, repeat) in rows {
        let lengths: Vec<Option<f32>> = keys.iter().map(|k| line_seconds(st, object, &k.clip_ref())).collect();
        let at = |k: &VoiceKey| keys.iter().position(|x| std::ptr::eq(x, k)).and_then(|i| lengths[i]);
        let every = repeats(&keys, repeat, at);
        if started {
            if let Some((i, into)) = under(&keys, now, &every, &lengths) {
                middle.push((object, keys[i].clip_ref(), into));
            }
        }
        for (key, every) in keys.iter().zip(every) {
            if crossed_every(from, now, key.time, started, every, bounds) {
                out.push((key.time, object, key.clip_ref()));
            }
        }
    }
    // Across a wrap, those before it first.
    out.sort_by(|a, b| {
        let rank = |t: f32| (now < from && t <= now, t);
        rank(a.0).partial_cmp(&rank(b.0)).unwrap_or(std::cmp::Ordering::Equal)
    });
    middle.extend(out.into_iter().map(|(_, id, clip)| (id, clip, 0.0)));
    middle
}

/// One frame of a character's breathing: while the scene plays, the next
/// breath when her mouth is free; a breath that plays stops once she no
/// longer breathes (the switch turned off, or another animation).
fn breathe(st: &mut State, id: ObjectId, breathes: bool, playing: bool, dt: f32) {
    let Some(slot) = st.voices.slots.get_mut(&id) else {
        return;
    };
    let speaking = slot.voice.is_playing(&st.audio);
    if !breathes {
        if slot.breath.breathing() {
            if speaking {
                slot.voice.stop(&mut st.audio);
            }
            slot.breath.reset();
            crate::breath::forget(st, id);
        }
        return;
    }
    if !playing {
        return;
    }
    let mut breather = std::mem::take(&mut slot.breath);
    let pick = crate::breath::tick(st, id, &mut breather, speaking, dt);
    pick.map(|pick| start_breath(st, id, &pick.breath.clip_ref()));
    if let Some(slot) = st.voices.slots.get_mut(&id) {
        slot.breath = breather;
    }
}

/// Plays a breath in a character's voice, stopping what plays there.
fn start_breath(st: &mut State, id: ObjectId, clip: &ClipRef) -> bool {
    let Some(game) = st.content() else { return false };
    let Some(position) = head(st, id) else { return false };
    let pitch = pitch(st, id);
    let decoded = match st.cues.clips.get(&game, clip) {
        Ok(Some(d)) => d,
        Ok(None) => return false,
        Err(e) => {
            if st.voices.said.insert(e.clone()) {
                st.log.warn(e);
            }
            return false;
        }
    };
    let Some(slot) = st.voices.slots.get_mut(&id) else {
        return false;
    };
    slot.free = false;
    slot.voice.play(&mut st.audio, decoded, clip.clone(), pitch, position)
}

/// A press outside the open line picker closes it and goes no further, so
/// that it does not reach what lies under the picker; its release is kept
/// back too. Runs on the window's input, before anything reads it. A
/// press while a menu of the picker is open is left to the menu.
pub fn swallow_outside(st: &mut State, menus_open: bool, input: &mut egui::RawInput) {
    let rect = st.voices.picker.as_ref().and_then(|p| p.rect);
    let swallowing = &mut st.voices.swallowing;
    let mut close = false;
    input.events.retain(|e| match e {
        egui::Event::PointerButton {
            pos,
            button,
            pressed: true,
            ..
        } => match rect {
            Some(r) if !menus_open && !r.contains(*pos) => {
                *swallowing = Some(*button);
                close = true;
                false
            }
            _ => true,
        },
        egui::Event::PointerButton {
            button, pressed: false, ..
        } if *swallowing == Some(*button) => {
            *swallowing = None;
            false
        }
        _ => true,
    });
    if close {
        st.voices.picker = None;
    }
}

/// One frame of the voices, after the characters were posed for it.
pub fn tick(st: &mut State) {
    let run = if crate::timeline::time::playing(st) {
        Playback::Playing
    } else {
        st.playback
    };
    migrate(st);
    know_lengths(st);
    // A stop ends every line.
    if run == Playback::Stopped && st.voices.seen != Some(Playback::Stopped) {
        let ids: Vec<ObjectId> = st.voices.slots.keys().copied().collect();
        for id in ids {
            stop(st, id);
        }
    }
    st.voices.seen = Some(run);
    if let Some((id, entry, into)) = st.voices.pending {
        if head(st, id).is_some() {
            st.voices.pending = None;
            let line = library(st).and_then(|l| l.line(entry.group, entry.category, entry.number).cloned());
            if let Some(line) = line {
                if say(st, id, &line.clip_ref()) {
                    st.audio.advance(into);
                }
            }
        }
    }
    for (id, clip, into) in passed(st, run == Playback::Playing) {
        say_from(st, id, &clip, into, false);
    }
    // Those who breathe have a voice slot.
    let breathers = crate::breath::breathers(st);
    for id in &breathers {
        st.voices.slots.entry(*id).or_default();
    }
    let clock = match st.solo {
        Some(_) => st.solo_time,
        None => st.clock,
    };
    let dt = st
        .voices
        .breath_clock
        .replace(clock)
        .map_or(0.0, |then| (clock - then).clamp(0.0, 0.25));
    let ids: Vec<ObjectId> = st.voices.slots.keys().copied().collect();
    for id in ids {
        let here = matches!(
            st.doc.scene().get(id).map(|o| &o.content),
            Some(Content::Character { .. })
        );
        if !here {
            stop(st, id);
            st.voices.slots.remove(&id);
            continue;
        }
        let settings = settings(st, id);
        let follows = settings.lip_sync.follows(oral_now(st, id));
        if let Some(slot) = st.voices.slots.get_mut(&id) {
            slot.voice.ended(&st.audio);
        }
        breathe(st, id, breathers.contains(&id), run == Playback::Playing, dt);
        let position = head(st, id);
        let Some(slot) = st.voices.slots.get_mut(&id) else {
            continue;
        };
        if let Some(position) = position {
            slot.voice.follow(&st.audio, position);
        }
        let open = slot.voice.lip(&st.audio, follows);
        if let Some(live) = st.live.as_mut() {
            live.set_voice(id, open);
        }
    }
    story_voice(st);
}

/// The mouth of who the story lets speak. Her own lines have it back once
/// the story's voice is over.
fn story_voice(st: &mut State) {
    let now = st.voices.story.as_ref().map(|s| s.who);
    let now = now.filter(|id| settings(st, *id).lip_sync.follows(oral_now(st, *id)));
    let was = std::mem::replace(&mut st.voices.story_was, now);
    let Some(live) = st.live.as_mut() else { return };
    if let Some(was) = was.filter(|w| now != Some(*w) && !st.voices.slots.contains_key(w)) {
        live.set_voice(was, None);
    }
    if let (Some(id), Some(story)) = (now, &st.voices.story) {
        live.set_voice(id, Some(st.voices.story_lip.value(Some(&story.samples))));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn keys_are_passed_between_frames_of_playback() {
        // Between two frames, not at the first.
        assert!(crossed(1.0, 1.1, 1.05, false));
        assert!(crossed(1.0, 1.1, 1.1, false));
        assert!(!crossed(1.0, 1.1, 1.0, false));
        assert!(!crossed(1.0, 1.1, 1.2, false));
        // Playback that starts on a key says it.
        assert!(crossed(1.0, 1.0, 1.0, true));
        assert!(crossed(0.0, 0.016, 0.0, true));
        // A wrap around the loop: after the old time, or up to the new.
        assert!(crossed(9.9, 0.1, 9.95, false));
        assert!(crossed(9.9, 0.1, 0.0, false));
        assert!(crossed(9.9, 0.1, 0.1, false));
        assert!(!crossed(9.9, 0.1, 5.0, false));
    }

    use crate::project::Project;
    use crate::scene::{Document, Scene};
    use std::path::PathBuf;

    fn key(time: f32, clip: &str) -> VoiceKey {
        VoiceKey {
            time,
            bundle: "sound/data/pcm/c00/h/00_00.unity3d".to_owned(),
            clip: clip.to_owned(),
        }
    }

    /// An editor with one character whose track says a line at 0 s and
    /// one at 1 s.
    fn editor() -> (State, ObjectId) {
        let mut st = State::new(Project::none(), Scene::new());
        let id = st
            .doc
            .add("Anna", Content::character(PathBuf::from("Characters/a.png")));
        let mut sequence = st.doc.scene().sequence.clone();
        let track = sequence.track_mut(id, "Anna");
        track.put_voice(key(0.0, "h_ko_00_00_000"), 0, 30.0);
        track.put_voice(key(0.0, "h_ko_00_00_008"), 30, 30.0);
        st.doc.edit_sequence(sequence, false);
        (st, id)
    }

    fn clips(passed: &[(ObjectId, ClipRef, f32)]) -> Vec<&str> {
        passed.iter().map(|(_, c, _)| c.name.as_str()).collect()
    }

    #[test]
    fn keyed_lines_play_as_playback_passes_them_and_not_on_a_scrub() {
        let (mut st, id) = editor();
        // Stopped at 0: nothing.
        assert!(passed(&mut st, false).is_empty());
        // Play starts on the first key: it is said.
        assert_eq!(clips(&passed(&mut st, true)), ["h_ko_00_00_000"]);
        assert_eq!(passed(&mut st, true)[..], []);
        st.clock = 0.5;
        assert!(passed(&mut st, true).is_empty());
        st.clock = 1.01;
        let said = passed(&mut st, true);
        assert_eq!(clips(&said), ["h_ko_00_00_008"]);
        assert_eq!(said[0].2, 0.0, "a line crossed starts at its start");
        assert_eq!(said[0].0, id);
        // A scrub back over both says nothing, nor does a step forward.
        for t in [0.8, 0.0, 0.2, 1.2] {
            st.clock = t;
            assert!(passed(&mut st, false).is_empty());
        }
        // Playing again from 1.2 says nothing until the loop comes round.
        assert!(passed(&mut st, true).is_empty());
        st.clock = 0.05;
        assert_eq!(clips(&passed(&mut st, true)), ["h_ko_00_00_000"]);
    }

    #[test]
    fn a_character_playing_alone_says_only_her_lines() {
        let (mut st, id) = editor();
        let other = st.doc.add("Bea", Content::character(PathBuf::from("Characters/b.png")));
        let mut sequence = st.doc.scene().sequence.clone();
        sequence
            .track_mut(other, "Bea")
            .put_voice(key(0.0, "h_ko_30_00_000"), 0, 30.0);
        st.doc.edit_sequence(sequence, false);
        st.solo = Some(other);
        st.solo_time = 0.0;
        let said = passed(&mut st, true);
        assert_eq!(clips(&said), ["h_ko_30_00_000"]);
        assert!(said.iter().all(|(who, ..)| *who != id));
    }

    #[test]
    fn a_key_is_one_step_of_the_history() {
        let (mut st, id) = editor();
        st.clock = 2.0;
        let line = VoiceLine {
            group: 0,
            category: 1,
            number: 3,
            text: String::new(),
            bundle: "sound/data/pcm/c00/h/00_00.unity3d".to_owned(),
            clip: "h_ko_00_00_011".to_owned(),
        };
        place(&mut st, id, &line, Target::At(60));
        let voice = |st: &State| st.doc.scene().sequence.track(id).map_or(0, |t| t.voice.len());
        assert_eq!(voice(&st), 3);
        let keyed = &st.doc.scene().sequence.track(id).unwrap().voice[2];
        assert_eq!((keyed.time, keyed.clip.as_str()), (2.0, "h_ko_00_00_011"));
        assert!(st.doc.undo());
        assert_eq!(voice(&st), 2);
        assert!(st.doc.redo());
        assert_eq!(voice(&st), 3);
    }

    #[test]
    fn the_voice_player_and_keys_survive_a_save() {
        let mut doc = Document::new(Scene::new());
        let id = doc.add("Anna", Content::character(PathBuf::from("Characters/a.png")));
        let mut edited = doc.scene().get(id).unwrap().clone();
        if let Content::Character { voice, .. } = &mut edited.content {
            *voice = Some(Box::new(VoiceSettings {
                repeat: rk_chara::voices::Repeat::All,
                lip_sync: crate::scene::LipSync::Off,
                breathing: false,
                experience: rk_chara::breath::Experience::FirstTime,
                personality: Some(7),
                sounds_off: true,
                list: vec![
                    VoiceEntry {
                        group: 0,
                        category: 1,
                        number: 3,
                    },
                    VoiceEntry {
                        group: 30,
                        category: 0,
                        number: 0,
                    },
                ],
            }));
        }
        doc.edit(edited, false);
        let text = toml::to_string(doc.scene()).unwrap();
        let back: Scene = toml::from_str(&text).unwrap();
        assert_eq!(
            back.get(id).map(|o| &o.content),
            doc.scene().get(id).map(|o| &o.content)
        );
        // A character with the defaults writes nothing, and an old scene
        // reads with them.
        let plain = Content::character(PathBuf::from("Characters/b.png"));
        assert!(!toml::to_string(&plain).unwrap().contains("voice"));
        // The keys, in the sequence's own file.
        let mut sequence = crate::sequence::Sequence::default();
        let track = sequence.track_mut(id, "Anna");
        track.put_voice(key(0.0, "h_ko_00_00_008"), 45, 30.0);
        track.put_voice(key(0.0, "h_ko_00_00_000"), 3, 30.0);
        // A line on a frame that has one replaces it.
        track.put_voice(key(0.0, "h_ko_00_00_001"), 3, 30.0);
        let text = toml::to_string_pretty(&sequence).unwrap();
        let back: crate::sequence::Sequence = toml::from_str(&text).unwrap();
        assert_eq!(back, sequence);
        let names: Vec<&str> = back.tracks[0].voice.iter().map(|k| k.clip.as_str()).collect();
        assert_eq!(names, ["h_ko_00_00_001", "h_ko_00_00_008"]);
        // A track that only says lines is kept.
        let mut tidied = back.clone();
        tidied.tidy();
        assert_eq!(tidied.tracks.len(), 1);
    }

    #[test]
    fn a_stop_ends_the_line() {
        let (mut st, id) = editor();
        let clip = Arc::new(rk_audio::Decoded {
            rate: 22_050,
            channels: 1,
            samples: vec![0.3; 22_050].into(),
        });
        let mut slot = Slot::default();
        let which = key(0.0, "a").clip_ref();
        assert!(slot.voice.play(&mut st.audio, clip, which, 1.0, [0.0; 3]));
        st.voices.slots.insert(id, slot);
        st.playback = Playback::Playing;
        tick(&mut st);
        assert!(st.voices.busy(&st.audio));
        // A pause holds it.
        st.playback = Playback::Paused;
        st.tick(0.0);
        st.tick(0.5);
        tick(&mut st);
        assert!(st.voices.playing(id, &st.audio).is_some());
        // A stop ends both.
        st.playback = Playback::Stopped;
        st.tick(0.6);
        tick(&mut st);
        assert!(st.voices.playing(id, &st.audio).is_none());
        assert_eq!(st.audio.active(), 0);
    }

    #[test]
    fn auto_lip_sync_is_off_while_her_card_is_an_oral_position() {
        use crate::scene::LipSync;
        use rk_chara::dan_look::Half;
        use rk_chara::stand_in::Known;
        let (mut st, id) = editor();
        let played = |female: bool, oral: bool| crate::cues::Played {
            half: Half {
                female,
                position: (1, 7),
                sounds: String::new(),
                koikatsu: Known::like(1, 7),
                aicomi: Known::like(1, 0),
                oral,
                lick_states: Vec::new(),
            },
            which: 0,
            state: "WLoop".to_owned(),
            card: 1,
            pass: 0,
        };
        let follows = |st: &State| settings(st, id).lip_sync.follows(oral_now(st, id));
        assert_eq!(settings(&st, id).lip_sync, LipSync::Auto);
        assert!(follows(&st), "no card");
        st.cues.halves_played.insert(id, played(true, true));
        assert!(!follows(&st), "her half of a blowjob");
        st.cues.halves_played.insert(id, played(false, true));
        assert!(follows(&st), "his half leaves his mouth free");
        st.cues.halves_played.insert(id, played(true, false));
        assert!(follows(&st), "a position that is not oral");
        // On follows the voice even then.
        st.cues.halves_played.insert(id, played(true, true));
        edit_settings(&mut st, id, |s| s.lip_sync = LipSync::On);
        assert!(follows(&st));
    }

    #[test]
    fn breathing_follows_the_switch_and_the_female_half() {
        use rk_chara::breath::{Conditions, Experience, Frame, Heroine, Lists, Patterns, PersonalityBreaths, Rng};
        use rk_chara::dan_look::Half;
        use rk_chara::stand_in::Known;
        let (mut st, id) = editor();
        let half = |female: bool| Half {
            female,
            position: (2, 0),
            sounds: String::new(),
            koikatsu: Known::like(2, 0),
            aicomi: Known::like(2, 0),
            oral: false,
            lick_states: Vec::new(),
        };
        let played = |female: bool| crate::cues::Played {
            half: half(female),
            which: 0,
            state: "Idle".to_owned(),
            card: 1,
            pass: 0,
        };
        st.cues.halves_played.insert(id, played(true));
        assert_eq!(crate::breath::breathers(&st), [id]);
        // His half does not breathe.
        st.cues.halves_played.insert(id, played(false));
        assert!(crate::breath::breathers(&st).is_empty());
        st.cues.halves_played.insert(id, played(true));
        // A breath plays in her voice.
        let patterns = Patterns::parse("0\tIdle\t15\t30\t-1\t0\t3\t0\t0\t0\t-1/0\n");
        let breaths = PersonalityBreaths::parse("0\t0\tb\th_ko_00_00_001\tt\t0\t0\t0\t0\t0\t0\n");
        let mut slot = Slot::default();
        let frame = Frame {
            lists: &Lists {
                patterns,
                breaths,
                known: Known::like(2, 0),
            },
            state: "Idle",
            pass: 0,
            conditions: Conditions::scene((-1, -1), 0),
            heroine: Heroine::of(Experience::FirstTime),
            speaking: false,
            dt: 0.0,
        };
        let pick = slot.breath.tick(&frame, &mut Rng::new(1)).unwrap();
        let clip = Arc::new(rk_audio::Decoded {
            rate: 22_050,
            channels: 1,
            samples: vec![0.3; 22_050].into(),
        });
        assert!(slot
            .voice
            .play(&mut st.audio, clip, pick.breath.clip_ref(), 1.0, [0.0; 3]));
        st.voices.slots.insert(id, slot);
        // Not playing (a scrub, a pause): it neither stops nor picks.
        breathe(&mut st, id, true, false, 0.0);
        assert!(st.voices.playing(id, &st.audio).is_some());
        // The switch off: the breath stops.
        let mut edited = st.doc.scene().get(id).unwrap().clone();
        if let Content::Character { voice, .. } = &mut edited.content {
            *voice = Some(Box::new(VoiceSettings {
                breathing: false,
                ..Default::default()
            }));
        }
        st.doc.edit(edited, false);
        assert!(crate::breath::breathers(&st).is_empty());
        breathe(&mut st, id, false, true, 0.0);
        assert!(st.voices.playing(id, &st.audio).is_none());
        // A line someone asked for is never stopped by it.
        let line = key(0.0, "line").clip_ref();
        let clip = Arc::new(rk_audio::Decoded {
            rate: 22_050,
            channels: 1,
            samples: vec![0.3; 22_050].into(),
        });
        let slot = st.voices.slots.get_mut(&id).unwrap();
        assert!(slot.voice.play(&mut st.audio, clip, line, 1.0, [0.0; 3]));
        slot.breath.line();
        breathe(&mut st, id, false, true, 0.0);
        assert!(st.voices.playing(id, &st.audio).is_some());
    }

    #[test]
    fn keyed_lines_move_and_delete_on_the_timeline() {
        use crate::sequence::VOICE;
        use crate::timeline::sheet;
        let (mut st, id) = editor();
        let frames = |st: &State| -> Vec<i32> {
            st.doc.scene().sequence.track(id).map_or_else(Vec::new, |t| {
                t.voice.iter().map(|k| (k.time * 30.0).round() as i32).collect()
            })
        };
        st.anim.selected.insert((id, VOICE.to_owned(), 30));
        sheet::retime(&mut st, |f| f + 15, false);
        assert_eq!(frames(&st), [0, 45]);
        assert!(st.anim.selected.contains(&(id, VOICE.to_owned(), 45)));
        let moved = &st.doc.scene().sequence.track(id).unwrap().voice[1];
        assert_eq!(moved.clip, "h_ko_00_00_008", "the line moves with its key");
        // A copy keeps the first.
        sheet::retime(&mut st, |f| f + 15, true);
        assert_eq!(frames(&st), [0, 45, 60]);
        sheet::delete(&mut st);
        assert_eq!(frames(&st), [0, 45]);
        assert!(st.doc.undo());
        assert_eq!(frames(&st), [0, 45, 60]);
    }

    /// A library of four lines of group 0, category 1, numbers 0 to 3.
    fn library_of_four() -> VoiceLibrary {
        let rows = |cells: &[&[&str]]| -> rk_chara::animations::Rows {
            cells
                .iter()
                .map(|r| r.iter().map(|c| (*c).to_owned()).collect())
                .collect()
        };
        let mut library = VoiceLibrary::default();
        let mut lines = vec![vec!["n".to_owned()], vec!["h".to_owned()]];
        for n in 0..4 {
            let clip = format!("h_ko_00_00_00{n}");
            lines.push(
                [
                    "{n}",
                    "0",
                    "1",
                    "text",
                    "sound/data/pcm/c00/h/00_00.unity3d",
                    clip.as_str(),
                ]
                .iter()
                .map(|c| c.replace("{n}", &n.to_string()))
                .collect(),
            );
        }
        library.add_bundle(
            Some("00"),
            &[
                ("VoiceGroup_00".to_owned(), rows(&[&["n", "name"], &["0", "Sexy"]])),
                (
                    "VoiceCategory_00_00".to_owned(),
                    rows(&[&["n", "name"], &["1", "breath"]]),
                ),
                ("Voice_00_01_00".to_owned(), lines),
            ],
        );
        library
    }

    #[test]
    fn a_line_added_without_a_frame_goes_after_the_last_one_ends() {
        let seconds = |k: &VoiceKey| Some(if k.clip.ends_with('0') { 1.5 } else { 0.5 });
        // None yet: the start.
        assert_eq!(after_last(&[], 30.0, seconds), 0);
        // 1.5 s from frame 0 ends on frame 45; 0.5 s from frame 60 on 75.
        let keys = [key(0.0, "a0"), key(2.0, "a1")];
        assert_eq!(after_last(&keys[..1], 30.0, seconds), 45);
        assert_eq!(after_last(&keys, 30.0, seconds), 75);
        // A line of no known length takes the frame after its own.
        assert_eq!(after_last(&keys, 30.0, |_| None), 61);
    }

    #[test]
    fn the_row_repeats_all_its_lines_or_its_last_one() {
        let keys = [key(0.0, "a"), key(1.0, "b")];
        let seconds = |_: &VoiceKey| Some(0.8);
        assert_eq!(repeats(&keys, Repeat::None, seconds), [None, None]);
        assert_eq!(repeats(&keys, Repeat::All, seconds), [Some(1.8), Some(1.8)]);
        assert_eq!(repeats(&keys, Repeat::One, seconds), [None, Some(0.8)]);
        // A length not known repeats nothing.
        assert_eq!(repeats(&keys, Repeat::All, |_| None), [None, None]);
        let bounds = (0.0, 10.0);
        // All: the first line again at 1.8 and 3.6, not between.
        assert!(crossed_every(1.79, 1.81, 0.0, false, Some(1.8), bounds));
        assert!(crossed_every(3.59, 3.61, 0.0, false, Some(1.8), bounds));
        assert!(!crossed_every(2.0, 3.0, 0.0, false, Some(1.8), bounds));
        assert!(crossed_every(2.79, 2.81, 1.0, false, Some(1.8), bounds));
        // Never before the key itself.
        assert!(!crossed_every(0.4, 0.6, 1.0, false, Some(1.8), bounds));
        // Playback that starts on a repeat says it.
        assert!(crossed_every(1.8, 1.8, 0.0, true, Some(1.8), bounds));
        // Across the loop the row starts over.
        assert!(crossed_every(9.99, 0.01, 0.0, false, Some(1.8), bounds));
        assert!(!crossed_every(9.99, 0.01, 0.5, false, Some(1.8), bounds));
        // Without a repeat, as `crossed`.
        assert!(!crossed_every(1.79, 1.81, 0.0, false, None, bounds));
    }

    #[test]
    fn an_old_play_list_becomes_voice_keys() {
        // A scene saved with a play list, as the Voice section kept it.
        let mut old = Scene::new();
        let id = old.add("Anna", Content::character(PathBuf::from("Characters/a.png")), None);
        if let Some(Content::Character { voice, .. }) = old.get_mut(id).map(|o| &mut o.content) {
            let entry = |number| VoiceEntry {
                group: 0,
                category: 1,
                number,
            };
            *voice = Some(Box::new(VoiceSettings {
                repeat: Repeat::All,
                lip_sync: crate::scene::LipSync::Off,
                list: vec![entry(2), entry(0), entry(9)],
                ..Default::default()
            }));
        }
        let text = toml::to_string(&old).unwrap();
        assert!(
            text.contains("repeat = \"all\"") && text.contains("number = 9"),
            "{text}"
        );
        let scene: Scene = match toml::from_str(&text) {
            Ok(scene) => scene,
            Err(e) => panic!("an old scene reads: {e}"),
        };
        let mut st = State::new(Project::none(), scene);
        let listed: Vec<(ObjectId, String, VoiceSettings)> = vec![(id, "Anna".to_owned(), settings(&st, id))];
        assert_eq!(listed[0].2.list.len(), 3);
        let library = library_of_four();
        // Each line 1 s long: back to back on frames 0 and 30; the line
        // the library lacks is left out.
        migrate_lists(&mut st, listed, &library, &mut |_, _, _| Some(1.0));
        let track = st.doc.scene().sequence.track(id).expect("a Voice row");
        let keyed: Vec<(i32, &str)> = track
            .voice
            .iter()
            .map(|k| ((k.time * 30.0).round() as i32, k.clip.as_str()))
            .collect();
        assert_eq!(keyed, [(0, "h_ko_00_00_002"), (30, "h_ko_00_00_000")]);
        assert_eq!(track.voice_repeat, Repeat::All);
        // The list is gone; lip sync stays.
        let left = settings(&st, id);
        assert!(left.list.is_empty());
        assert_eq!(left.repeat, Repeat::None);
        assert_eq!(left.lip_sync, crate::scene::LipSync::Off);
        // No step of the history, and once only.
        assert!(!st.doc.can_undo());
        migrate(&mut st);
        assert_eq!(st.doc.scene().sequence.track(id).map(|t| t.voice.len()), Some(2));
        // The row's repeat survives the sequence's file.
        let text = toml::to_string_pretty(&st.doc.scene().sequence).unwrap();
        assert!(text.contains("voice_repeat = \"all\""));
        let back: crate::sequence::Sequence = toml::from_str(&text).unwrap();
        assert_eq!(back.track(id).map(|t| t.voice_repeat), Some(Repeat::All));
    }

    #[test]
    fn placing_a_line_on_a_frame_or_in_place_of_one() {
        let (mut st, id) = editor();
        let library = library_of_four();
        let line = library.line(0, 1, 3).unwrap().clone();
        assert_eq!(place(&mut st, id, &line, Target::At(90)), 90);
        // In place of the line on frame 30.
        assert_eq!(place(&mut st, id, &line, Target::Change(30)), 30);
        let clips: Vec<&str> = st
            .doc
            .scene()
            .sequence
            .track(id)
            .unwrap()
            .voice
            .iter()
            .map(|k| k.clip.as_str())
            .collect();
        assert_eq!(clips, ["h_ko_00_00_000", "h_ko_00_00_003", "h_ko_00_00_003"]);
        // Without the game no length is known: right after the last key.
        assert_eq!(place(&mut st, id, &line, Target::Next), 91);
        assert_eq!(st.voices.browse.get(&id).map(|e| e.number), Some(3));
        set_repeat(&mut st, id, Repeat::One);
        assert_eq!(repeat_of(&st, id), Repeat::One);
        assert!(st.doc.undo());
        assert_eq!(repeat_of(&st, id), Repeat::None);
    }

    #[test]
    fn playback_that_starts_inside_a_line_says_it_from_there() {
        let keys = [key(0.0, "a"), key(2.0, "b"), key(3.0, "c")];
        let lengths = [Some(1.5), Some(0.5), Some(4.0)];
        let none = [None, None, None];
        // Half a second into the first line.
        assert_eq!(under(&keys, 0.5, &none, &lengths), Some((0, 0.5)));
        // Past its end, and before the next: silence.
        assert_eq!(under(&keys, 1.8, &none, &lengths), None);
        // Right on a key: left to the key itself.
        assert_eq!(under(&keys, 2.0, &none, &lengths), None);
        // A later line stops an earlier one: at 3.2 the third, not the
        // first's long tail.
        let long = [Some(9.0), Some(0.5), Some(4.0)];
        let (i, into) = under(&keys, 3.2, &none, &long).unwrap();
        assert_eq!(i, 2);
        assert!((into - 0.2).abs() < 1e-5);
        // A repeat counts as a start: the first again every 5 s.
        let every = [Some(5.0), None, None];
        let lone = [key(0.0, "a")];
        let (i, into) = under(&lone, 5.25, &every[..1], &lengths[..1]).unwrap();
        assert_eq!(i, 0);
        assert!((into - 0.25).abs() < 1e-4);
        // A line of no known length says nothing.
        assert_eq!(under(&keys, 0.5, &none, &none), None);
    }

    #[test]
    fn playback_starting_mid_line_passes_it_with_its_offset_and_a_scrub_none() {
        let (mut st, _) = editor();
        // Without the game no length is known, so nothing starts mid-line;
        // a scrub stays silent and a start on a key says it from its start.
        st.clock = 0.5;
        assert!(passed(&mut st, false).is_empty());
        assert!(passed(&mut st, true).is_empty());
        st.clock = 1.0;
        assert!(passed(&mut st, false).is_empty());
        let said = passed(&mut st, true);
        assert_eq!(clips(&said), ["h_ko_00_00_008"]);
        assert_eq!(said[0].2, 0.0);
    }

    #[test]
    fn the_voices_personality_is_saved_and_undone() {
        let (mut st, id) = editor();
        // A card that cannot be read: none of its own.
        assert_eq!(personality(&mut st, id), None);
        set_personality(&mut st, id, 7);
        assert_eq!(personality(&mut st, id), Some(7));
        assert_eq!(settings(&st, id).personality, Some(7));
        let text = toml::to_string(st.doc.scene()).unwrap();
        let word = rk_chara::recordings::word(7);
        assert!(text.contains(&format!("personality = \"{word}\"")), "{text}");
        let back: Scene = toml::from_str(&text).unwrap();
        match back.get(id).map(|o| &o.content) {
            Some(Content::Character { voice: Some(v), .. }) => assert_eq!(v.personality, Some(7)),
            other => panic!("no voice settings read back: {other:?}"),
        }
        // The picker lists its group.
        let library = library_of_four();
        set_personality(&mut st, id, 0);
        assert_eq!(group(&mut st, id, &library), Some(0));
        assert!(st.doc.undo());
        assert_eq!(personality(&mut st, id), Some(7));
        assert!(st.doc.undo());
        assert_eq!(personality(&mut st, id), None);
        // Muting her sounds is a step of its own, and saved.
        set_sounds_off(&mut st, id, true);
        assert!(settings(&st, id).sounds_off);
        assert!(toml::to_string(st.doc.scene()).unwrap().contains("sounds_off = true"));
        assert!(st.doc.undo());
        assert!(!settings(&st, id).sounds_off);
    }

    #[test]
    fn a_line_tried_in_a_pause_plays_through_it() {
        let (mut st, id) = editor();
        let clip = Arc::new(rk_audio::Decoded {
            rate: 22_050,
            channels: 1,
            samples: vec![0.3; 22_050].into(),
        });
        st.audio.pause_all();
        let mut slot = Slot::default();
        let params = rk_audio::PlayParams {
            through_pause: true,
            ..rk_chara::voices::voice_params(1.0, [0.0; 3])
        };
        assert!(slot
            .voice
            .play_from(&mut st.audio, clip, key(0.0, "a").clip_ref(), params));
        slot.free = true;
        st.voices.slots.insert(id, slot);
        // The view keeps drawing for it, and it moves on in the pause.
        assert!(st.voices.busy(&st.audio));
        st.audio.advance(2.0);
        assert!(st.voices.playing(id, &st.audio).is_none());
    }
}
