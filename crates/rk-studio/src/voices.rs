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
    /// Where it opened.
    pub at: egui::Pos2,
    /// The pass it opened on, which closes nothing.
    pub opened: u64,
}

#[derive(Default)]
pub struct Voices {
    /// CharaStudio's voice library, and the content it was read from.
    library: Option<(PathBuf, Arc<VoiceLibrary>)>,
    slots: HashMap<ObjectId, Slot>,
    /// The scene's time last frame, and whether it played.
    last: Option<(f32, bool)>,
    /// How the scene played last frame.
    seen: Option<Playback>,
    /// The line last chosen for each character: its group is the
    /// personality Properties shows, which the line picker lists.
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

    /// Whether any character says a line, for the view to keep drawing;
    /// not in a pause.
    pub fn busy(&self, engine: &rk_audio::Engine) -> bool {
        !engine.is_paused() && self.slots.values().any(|s| s.voice.holds())
    }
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
    st.voices.library = Some((mods, library.clone()));
    Some(library)
}

/// A group of the library by its personality's name, or its own.
pub fn group_name(group: i32, own: &str) -> String {
    usize::try_from(group)
        .ok()
        .and_then(|g| crate::profile::PERSONALITIES.get(g))
        .map_or_else(|| own.to_owned(), |n| (*n).to_owned())
}

/// The first line of a group's first category.
pub fn first_of(library: &VoiceLibrary, group: i32) -> Option<VoiceEntry> {
    let (category, _) = library.categories(group).next()?;
    let line = library.lines(group, category).next()?;
    Some(VoiceEntry {
        group,
        category,
        number: line.number,
    })
}

/// The group whose lines a character picks from: that of the line last
/// chosen for her, else her personality's (`personality`, or her card's
/// when none is given), else the first.
pub fn group(st: &mut State, id: ObjectId, library: &VoiceLibrary, personality: Option<i64>) -> Option<i32> {
    let has = |g: i32| library.categories(g).next().is_some();
    if let Some(e) = st.voices.browse.get(&id).filter(|e| has(e.group)) {
        return Some(e.group);
    }
    let personality = personality.unwrap_or_else(|| personality_and_pitch(st, id).0);
    library
        .group_of(personality)
        .filter(|g| has(*g))
        .or_else(|| library.groups.keys().copied().find(|g| has(*g)))
}

/// A character's voice player as the scene has it.
pub fn settings(st: &State, id: ObjectId) -> VoiceSettings {
    match st.doc.scene().get(id).map(|o| &o.content) {
        Some(Content::Character { voice: Some(v), .. }) => (**v).clone(),
        _ => VoiceSettings::default(),
    }
}

/// The card's personality and voice pitch, or as the scene changed them.
pub fn personality_and_pitch(st: &mut State, id: ObjectId) -> (i64, f32) {
    let (card, own) = match st.doc.scene().get(id).map(|o| &o.content) {
        Some(Content::Character { card, profile, .. }) => (card.clone(), profile.clone()),
        _ => return (0, 1.0),
    };
    let profile = own.map(|p| *p).or_else(|| st.profile(&card)).unwrap_or_default();
    // The profile keeps the card's slider in whole percent.
    (profile.personality, rk_chara::voices::pitch(profile.pitch / 100.0))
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
    let Some(game) = st.content() else { return false };
    let Some(position) = head(st, id) else { return false };
    let (_, pitch) = personality_and_pitch(st, id);
    let slot = st.voices.slots.entry(id).or_default();
    match st.cues.clips.get(&game, clip) {
        Ok(Some(decoded)) => {
            let started = slot.voice.play(&mut st.audio, decoded, clip.clone(), pitch, position);
            if started {
                slot.breath.line();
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
    let game = st.content()?;
    let (_, pitch) = personality_and_pitch(st, id);
    let decoded = st.cues.clips.get(&game, clip).ok().flatten()?;
    Some(decoded.seconds() / pitch.max(0.01))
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
    if end > sequence.length {
        sequence.length = end;
    }
    st.doc.edit_sequence(sequence, false);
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

/// The keyed lines playback passed this frame, by character, in time
/// order. Only while the scene plays: a scrub or a step passes none.
fn passed(st: &mut State, playing: bool) -> Vec<(ObjectId, ClipRef)> {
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
    for (object, keys, repeat) in rows {
        let every = repeats(&keys, repeat, |k| line_seconds(st, object, &k.clip_ref()));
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
    out.into_iter().map(|(_, id, clip)| (id, clip)).collect()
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
    let (_, pitch) = personality_and_pitch(st, id);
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
    slot.voice.play(&mut st.audio, decoded, clip.clone(), pitch, position)
}

/// One frame of the voices, after the characters were posed for it.
pub fn tick(st: &mut State) {
    let run = if crate::timeline::time::playing(st) {
        Playback::Playing
    } else {
        st.playback
    };
    migrate(st);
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
    for (id, clip) in passed(st, run == Playback::Playing) {
        say(st, id, &clip);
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
        let open = slot.voice.lip(&st.audio, settings.lip_sync);
        if let Some(live) = st.live.as_mut() {
            live.set_voice(id, open);
        }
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

    fn clips(passed: &[(ObjectId, ClipRef)]) -> Vec<&str> {
        passed.iter().map(|(_, c)| c.name.as_str()).collect()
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
        assert!(said.iter().all(|(who, _)| *who != id));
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
                lip_sync: false,
                breathing: false,
                experience: rk_chara::breath::Experience::FirstTime,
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
    fn breathing_follows_the_switch_and_the_female_half() {
        use rk_chara::breath::{Conditions, Experience, Frame, Heroine, Patterns, PersonalityBreaths, Rng};
        use rk_chara::dan_look::Half;
        let (mut st, id) = editor();
        let half = |female: bool| Half {
            female,
            position: (2, 0),
            sounds: String::new(),
            listed: 0,
            voices: (-1, -1),
        };
        st.cues.halves_played.insert(id, (half(true), "Idle".to_owned()));
        assert_eq!(crate::breath::breathers(&st), [id]);
        // His half does not breathe.
        st.cues.halves_played.insert(id, (half(false), "Idle".to_owned()));
        assert!(crate::breath::breathers(&st).is_empty());
        st.cues.halves_played.insert(id, (half(true), "Idle".to_owned()));
        // A breath plays in her voice.
        let patterns = Patterns::parse("0\tIdle\t15\t30\t-1\t0\t3\t0\t0\t0\t-1/0\n");
        let breaths = PersonalityBreaths::parse("0\t0\tb\th_ko_00_00_001\tt\t0\t0\t0\t0\t0\t0\n");
        let mut slot = Slot::default();
        let frame = Frame {
            patterns: &patterns,
            breaths: &breaths,
            state: "Idle",
            position: 0,
            conditions: Conditions::scene((-1, -1)),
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
                lip_sync: false,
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
        assert!(!left.lip_sync);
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
}
