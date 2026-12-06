// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The characters' voices (`rk_chara::voices`): CharaStudio's voice
//! player with its play list, the lines keyed on the Timeline, and the
//! mouth that follows the voice.
//!
//! Each character has one voice slot. A line plays from her head at the
//! pitch of her card, and stops the one that played: a line from the play
//! list, one tried in Properties, or one keyed on the Timeline, which
//! plays when playback passes its frame. Scrubbing and stepping say
//! nothing. Pause holds a line, Stop ends it and the play list with it.

use crate::scene::{Content, ObjectId, VoiceEntry, VoiceSettings};
use crate::sequence::VoiceKey;
use crate::state::{Playback, State};
use rk_chara::breath::Breather;
use rk_chara::sound_cues::ClipRef;
use rk_chara::voices::{VoiceLibrary, VoiceLine, VoiceSlot, HEAD};
use std::collections::{HashMap, HashSet};
use std::path::PathBuf;
use std::sync::Arc;

#[derive(Default)]
struct Slot {
    voice: VoiceSlot,
    /// The play list's line that plays, while the list plays.
    list: Option<usize>,
    /// Her breathing, while she plays an H position.
    breath: Breather,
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
    /// The line each character's library shows in Properties.
    pub browse: HashMap<ObjectId, VoiceEntry>,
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

    /// The play list's line that plays for a character.
    pub fn list_index(&self, id: ObjectId) -> Option<usize> {
        self.slots.get(&id).and_then(|s| s.list)
    }

    /// The line a character says now.
    pub fn playing<'a>(&'a self, id: ObjectId, engine: &rk_audio::Engine) -> Option<&'a ClipRef> {
        self.slots.get(&id)?.voice.playing(engine)
    }

    /// Whether any character says a line, or ended one that her play
    /// list goes on from, for the view to keep drawing; not in a pause.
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

/// Says a line on a character, stopping what she says and her play
/// list. Gives whether it started.
pub fn say(st: &mut State, id: ObjectId, clip: &ClipRef) -> bool {
    let Some(game) = st.content() else { return false };
    let Some(position) = head(st, id) else { return false };
    let (_, pitch) = personality_and_pitch(st, id);
    let slot = st.voices.slots.entry(id).or_default();
    slot.list = None;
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

/// Plays a character's play list from its line `index` (`VoiceCtrl.Play`).
pub fn play_list(st: &mut State, id: ObjectId, settings: &VoiceSettings, index: usize) -> bool {
    let Some(entry) = settings.list.get(index).copied() else {
        stop(st, id);
        return false;
    };
    let Some(line) = library(st).and_then(|l| l.line(entry.group, entry.category, entry.number).cloned()) else {
        stop(st, id);
        return false;
    };
    let started = say(st, id, &line.clip_ref());
    if started {
        st.voices.slots.entry(id).or_default().list = Some(index);
    }
    started
}

/// Stops what a character says, and her play list.
pub fn stop(st: &mut State, id: ObjectId) {
    if let Some(slot) = st.voices.slots.get_mut(&id) {
        slot.voice.stop(&mut st.audio);
        slot.list = None;
        slot.breath.reset();
    }
    crate::breath::forget(st, id);
    if let Some(live) = st.live.as_mut() {
        live.set_voice(id, None);
    }
}

/// Keys a line on a character at the playhead, as one step of the
/// history.
pub fn add_key(st: &mut State, id: ObjectId, line: &VoiceLine) {
    let name = st.doc.scene().get(id).map(|o| o.name.clone()).unwrap_or_default();
    let frame = crate::timeline::now(st).round() as i32;
    let mut sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps;
    let key = VoiceKey {
        time: 0.0,
        bundle: line.bundle.clone(),
        clip: line.clip.clone(),
    };
    sequence.track_mut(id, &name).put_voice(key, frame, fps);
    st.doc.edit_sequence(sequence, false);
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
    let mut out = Vec::new();
    for track in &st.doc.scene().sequence.tracks {
        if only.is_some_and(|id| id != track.object) {
            continue;
        }
        for key in &track.voice {
            if crossed(from, now, key.time, started) {
                out.push((key.time, track.object, key.clip_ref()));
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
    let started = pick.is_some_and(|pick| start_breath(st, id, &pick.breath.clip_ref()));
    if let Some(slot) = st.voices.slots.get_mut(&id) {
        slot.breath = breather;
        if started {
            slot.list = None;
        }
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
    // A stop ends every line and play list.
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
        let Some(slot) = st.voices.slots.get_mut(&id) else {
            continue;
        };
        // A line that ended: the play list goes on (`NextVoicePlay`).
        if slot.voice.ended(&st.audio) {
            if let Some(next) = slot
                .list
                .take()
                .and_then(|i| settings.repeat.next(i, settings.list.len()))
            {
                play_list(st, id, &settings, next);
            }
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
        add_key(&mut st, id, &line);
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
    fn a_stop_ends_the_line_and_the_play_list() {
        let (mut st, id) = editor();
        let clip = Arc::new(rk_audio::Decoded {
            rate: 22_050,
            channels: 1,
            samples: vec![0.3; 22_050].into(),
        });
        let mut slot = Slot::default();
        let which = key(0.0, "a").clip_ref();
        assert!(slot.voice.play(&mut st.audio, clip, which, 1.0, [0.0; 3]));
        slot.list = Some(0);
        st.voices.slots.insert(id, slot);
        st.playback = Playback::Playing;
        tick(&mut st);
        assert!(st.voices.busy(&st.audio));
        // A pause holds it.
        st.playback = Playback::Paused;
        st.tick(0.0);
        st.tick(0.5);
        tick(&mut st);
        assert_eq!(st.voices.list_index(id), Some(0));
        assert!(st.voices.playing(id, &st.audio).is_some());
        // A stop ends both.
        st.playback = Playback::Stopped;
        st.tick(0.6);
        tick(&mut st);
        assert_eq!(st.voices.list_index(id), None);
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
}
