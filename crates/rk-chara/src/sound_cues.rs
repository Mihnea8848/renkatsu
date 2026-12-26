// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The sound effects the game's H positions play as they move. Each
//! position names a list (`fileSe` of its `AnimationInfo` row, read in
//! [`crate::dan_look::Halves`]); each row of the list is a sound at a point
//! of an animator state, in normalized time, placed at a bone of the male,
//! the female or the map. The game tests every frame whether the playhead
//! crossed a row's point since the last frame and plays it there
//! (`HSeCtrl.Proc`). That test, the list and the bookkeeping of the loops
//! are here; what plays the sound is the caller's [`Sink`].

use crate::aicomi::animations::place;
use crate::dan_look::{list_text, rows};
use rk_audio::{Bus, ClipCache, Decoded, Engine, PlayParams, Rolloff, SourceId, Spatial};
use rk_unityfs::class;
use rk_vfs::Game;
use std::collections::{HashMap, HashSet};
use std::hash::Hash;
use std::sync::Arc;

/// Whose bone a sound is placed at (the list's parent kind: 0, 1, 2): of
/// several of a sex, which.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Who {
    Male(usize),
    Female(usize),
    Map,
}

/// Where a sound plays: a bone found by name under the male's body, the
/// female's body or the map.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Anchor {
    pub who: Who,
    pub bone: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CueKind {
    /// Plays once.
    Once,
    /// Starts a sound that loops, unless one of that clip already does.
    LoopStart,
    /// Stops the loop of that clip.
    LoopStop,
}

/// An audio clip, by its bundle and name.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct ClipRef {
    pub bundle: String,
    pub name: String,
}

impl ClipRef {
    /// What a cache knows the clip by.
    pub fn key(&self) -> String {
        format!("{}/{}", self.bundle, self.name)
    }
}

/// One row of a list: a sound at a point of an animator state.
#[derive(Debug, Clone, PartialEq)]
pub struct SoundCue {
    /// The animator state's name.
    pub state: String,
    /// The point in the state, in normalized time from 0 to 1.
    pub at: f32,
    pub kind: CueKind,
    pub clip: ClipRef,
    /// More clips: each time one of them or `clip` plays, by chance.
    pub others: Vec<ClipRef>,
    /// What plays instead while she has shorts on; none for no difference.
    pub over_shorts: Vec<ClipRef>,
    pub anchor: Anchor,
}

impl SoundCue {
    /// The clip a draw gives.
    pub fn drawn(&self, draw: u32, shorts: bool) -> &ClipRef {
        if shorts && !self.over_shorts.is_empty() {
            return &self.over_shorts[draw as usize % self.over_shorts.len()];
        }
        match draw as usize % (1 + self.others.len()) {
            0 => &self.clip,
            n => &self.others[n - 1],
        }
    }
}

/// A whole list, by state in the order the states first appear.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct CueList {
    states: Vec<(String, Vec<(i32, SoundCue)>)>,
}

impl CueList {
    /// Reads a list as `HSeCtrl.Load` does: rows of 12 tab-separated
    /// cells; a row with the state and id of an earlier one replaces it.
    /// Rows that do not read are left out (the game would stop there).
    pub fn parse(text: &str) -> CueList {
        let mut list = CueList::default();
        for row in rows(text) {
            let Some((id, cue)) = Self::row(&row) else { continue };
            let at = match list.states.iter().position(|(s, _)| *s == cue.state) {
                Some(i) => i,
                None => {
                    list.states.push((cue.state.clone(), Vec::new()));
                    list.states.len() - 1
                }
            };
            let cues = &mut list.states[at].1;
            match cues.iter_mut().find(|(i, _)| *i == id) {
                Some(old) => old.1 = cue,
                None => cues.push((id, cue)),
            }
        }
        list
    }

    fn row(cells: &[&str]) -> Option<(i32, SoundCue)> {
        let cell = |i: usize| cells.get(i).copied().unwrap_or_default();
        let id = cell(0).trim().parse().ok()?;
        let who = match cell(2).trim().parse::<i32>().ok()? {
            0 => Who::Male(0),
            1 => Who::Female(0),
            2 => Who::Map,
            _ => return None,
        };
        let at: f32 = cell(4).trim().parse().ok()?;
        // `isShorts` (cells 9 to 11) is never set in the game's lists.
        let kind = match (cell(5) == "1", cell(6) == "1") {
            (false, _) => CueKind::Once,
            (true, true) => CueKind::LoopStart,
            (true, false) => CueKind::LoopStop,
        };
        Some((
            id,
            SoundCue {
                state: cell(1).to_owned(),
                at,
                kind,
                clip: ClipRef {
                    bundle: cell(7).to_owned(),
                    name: cell(8).to_owned(),
                },
                others: Vec::new(),
                over_shorts: Vec::new(),
                anchor: Anchor {
                    who,
                    bone: cell(3).to_owned(),
                },
            },
        ))
    }

    /// From the cues of each state.
    pub(crate) fn from_states(states: Vec<(String, Vec<SoundCue>)>) -> CueList {
        let numbered = |cues: Vec<SoundCue>| (0..).zip(cues).collect();
        CueList {
            states: states.into_iter().map(|(s, cues)| (s, numbered(cues))).collect(),
        }
    }

    /// The list of that name from every bundle under `h/list/`, or one of
    /// AiComi's.
    pub fn read(game: &Game, name: &str) -> CueList {
        if let Some(name) = name.strip_prefix(crate::aicomi::animations::PREFIX) {
            return crate::aicomi::sounds::list(game, name);
        }
        Self::parse(&list_text(game, "h/list/", name))
    }

    /// The cues of a state, in the list's order.
    pub fn of_state<'a>(&'a self, state: &str) -> impl Iterator<Item = &'a SoundCue> + 'a {
        let cues = self.states.iter().find(|(s, _)| s == state).map(|(_, c)| c.as_slice());
        cues.unwrap_or_default().iter().map(|(_, c)| c)
    }

    /// Every cue, state by state.
    pub fn cues(&self) -> impl Iterator<Item = &SoundCue> {
        self.states.iter().flat_map(|(_, c)| c.iter().map(|(_, c)| c))
    }

    /// The clips the list plays, each once.
    pub fn clips(&self) -> Vec<&ClipRef> {
        let mut out: Vec<&ClipRef> = Vec::new();
        for cue in self.cues() {
            for clip in std::iter::once(&cue.clip).chain(&cue.others).chain(&cue.over_shorts) {
                if !out.contains(&clip) {
                    out.push(clip);
                }
            }
        }
        out
    }

    pub fn len(&self) -> usize {
        self.states.iter().map(|(_, c)| c.len()).sum()
    }

    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }
}

/// Whether the playhead passed `key` from `old` to `now`, both in one
/// pass from 0 to 1 (`HSeCtrl.Info.IsKey`): a key on `old` counts and one
/// on `now` waits for the next frame; when `now` is below `old` the pass
/// started over in between and both ends count.
pub fn is_key(old: f32, now: f32, key: f32) -> bool {
    if old > now {
        old < key || now > key
    } else {
        old <= key && key < now
    }
}

/// The game's memory of the last frame for one list: the state and its
/// point. A new state starts at 0.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Crossing {
    old: f32,
    state: Option<String>,
}

impl Crossing {
    pub fn new() -> Crossing {
        Crossing::default()
    }

    /// One frame of play, with the state and its normalized time (any
    /// value; only the part past the whole passes counts): the cues
    /// crossed since the last frame, each at most once.
    pub fn play<'a>(&mut self, list: &'a CueList, state: &str, normalized: f32) -> Vec<&'a SoundCue> {
        if self.state.as_deref() != Some(state) {
            self.old = 0.0;
        }
        // C#'s `%`, as the game takes it: 1 is 0 again.
        let now = normalized % 1.0;
        let fired = list.of_state(state).filter(|c| is_key(self.old, now, c.at)).collect();
        self.remember(state, now);
        fired
    }

    /// A frame that does not play (paused, scrubbed, stepped): nothing
    /// fires, and the next frame of play goes on from here.
    pub fn hold(&mut self, state: &str, normalized: f32) {
        self.remember(state, normalized % 1.0);
    }

    fn remember(&mut self, state: &str, now: f32) {
        self.old = now;
        if self.state.as_deref() != Some(state) {
            self.state = Some(state.to_owned());
        }
    }
}

/// A stretch of a scene's time that one frame of play covers.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Step {
    pub from: f32,
    pub to: f32,
    /// The time did not run on into it: play started here, a seek led
    /// here, or the loop started over. The loops that sound stop first.
    pub cut: bool,
    /// It ends where the loop ends, so what plays in it is what stood
    /// just before `to`.
    pub closes: bool,
}

/// The longest a frame of play lasts, in seconds: a longer way forward
/// is a seek.
pub const LONGEST_FRAME: f32 = 0.1;

/// The stretches of time a frame of play covers, from the time of the
/// last frame that played (`head`; none when play starts, or after the
/// time was moved by hand) to `now`. Play that ran on gives one stretch.
/// A time that went back from the end of the loop (`bounds`, its start
/// and end) to its start gives two: up to the end, and from the start on.
/// Anything else is a seek: one empty stretch at `now`, in which nothing
/// is crossed. Renkatsu's rule; the game has no seeks.
pub fn steps(head: Option<f32>, now: f32, bounds: (f32, f32)) -> Vec<Step> {
    const EPS: f32 = 1e-4;
    let seek = vec![Step {
        from: now,
        to: now,
        cut: true,
        closes: false,
    }];
    let Some(head) = head else { return seek };
    if now + EPS >= head {
        if now - head > LONGEST_FRAME {
            return seek;
        }
        return vec![Step {
            from: head.min(now),
            to: now,
            cut: false,
            closes: false,
        }];
    }
    let (start, end) = bounds;
    let wrapped = head <= end + LONGEST_FRAME && head + LONGEST_FRAME >= end && now + EPS >= start;
    if !wrapped || now - start > LONGEST_FRAME {
        return seek;
    }
    let mut out = Vec::new();
    if head < end {
        out.push(Step {
            from: head,
            to: end,
            cut: false,
            closes: true,
        });
    }
    out.push(Step {
        from: start,
        to: now.max(start),
        cut: true,
        closes: false,
    });
    out
}

/// How fast a card's sound effects play at their own pitch: the card's
/// speed when they follow it, else as recorded (which is what the game
/// does at any speed). Renkatsu's own switch.
pub fn tempo(speed: f32, follows: bool) -> f32 {
    if follows && speed.is_finite() && speed > 0.0 {
        speed.clamp(rk_audio::stretch::TEMPO_MIN, rk_audio::stretch::TEMPO_MAX)
    } else {
        1.0
    }
}

/// What plays the cues: a sound engine and where the anchors are.
pub trait Sink {
    type Id: Copy;
    /// Starts a cue's clip, once or looping. `None` when nothing plays.
    fn play(&mut self, cue: &SoundCue, looping: bool) -> Option<Self::Id>;
    fn stop(&mut self, id: Self::Id);
}

/// One playing animation that sounds: its list, its crossing and the
/// loops it started, by clip name.
struct Driver<Id> {
    list: String,
    crossing: Crossing,
    loops: HashMap<String, Id>,
}

/// The cues of every animation that sounds, each by a key of the caller
/// (such as the character playing it).
pub struct Player<K, Id> {
    drivers: HashMap<K, Driver<Id>>,
}

impl<K, Id> Default for Player<K, Id> {
    fn default() -> Self {
        Player {
            drivers: HashMap::new(),
        }
    }
}

impl<K: Eq + Hash + Clone, Id: Copy> Player<K, Id> {
    pub fn new() -> Self {
        Self::default()
    }

    /// One frame of the animation `key` plays: `list` is its list by
    /// name; `playing` is false for a frame that does not play. A list
    /// that changed stops the old one's loops and starts afresh. Gives
    /// the cues fired.
    #[allow(clippy::too_many_arguments)]
    pub fn tick<'a, S: Sink<Id = Id>>(
        &mut self,
        key: K,
        name: &str,
        list: &'a CueList,
        state: &str,
        normalized: f32,
        playing: bool,
        sink: &mut S,
    ) -> Vec<&'a SoundCue> {
        let driver = self.driver(key, name, sink);
        if !playing {
            driver.crossing.hold(state, normalized);
            return Vec::new();
        }
        let fired = driver.crossing.play(list, state, normalized);
        Self::sound(driver, &fired, sink);
        fired
    }

    /// One frame of play of the animation `key` plays, from the point
    /// `old` of its state to the point `now`, whatever the last frame
    /// was: the game's test (`is_key`) between the two. What plays cards
    /// uses it: a card starts where its clip is set to start, not at 0,
    /// and a frame after a seek runs from where the seek led.
    #[allow(clippy::too_many_arguments)]
    pub fn cross<'a, S: Sink<Id = Id>>(
        &mut self,
        key: K,
        name: &str,
        list: &'a CueList,
        state: &str,
        old: f32,
        now: f32,
        sink: &mut S,
    ) -> Vec<&'a SoundCue> {
        let driver = self.driver(key, name, sink);
        // C#'s `%`, as the game takes it: 1 is 0 again.
        let (old, now) = (old % 1.0, now % 1.0);
        let fired: Vec<&SoundCue> = list.of_state(state).filter(|c| is_key(old, now, c.at)).collect();
        driver.crossing.remember(state, now);
        Self::sound(driver, &fired, sink);
        fired
    }

    /// The animation of a key, started when it is new; a list that
    /// changed stops the old one's loops and starts afresh.
    fn driver<S: Sink<Id = Id>>(&mut self, key: K, name: &str, sink: &mut S) -> &mut Driver<Id> {
        let driver = self.drivers.entry(key).or_insert_with(|| Driver {
            list: name.to_owned(),
            crossing: Crossing::new(),
            loops: HashMap::new(),
        });
        if driver.list != name {
            for (_, id) in driver.loops.drain() {
                sink.stop(id);
            }
            driver.list = name.to_owned();
            driver.crossing = Crossing::new();
        }
        driver
    }

    /// Plays the cues that fired: once, or as the loops they start and
    /// stop.
    fn sound<S: Sink<Id = Id>>(driver: &mut Driver<Id>, fired: &[&SoundCue], sink: &mut S) {
        for cue in fired {
            match cue.kind {
                CueKind::Once => {
                    sink.play(cue, false);
                }
                CueKind::LoopStart => {
                    if !driver.loops.contains_key(&cue.clip.name) {
                        if let Some(id) = sink.play(cue, true) {
                            driver.loops.insert(cue.clip.name.clone(), id);
                        }
                    }
                }
                CueKind::LoopStop => {
                    if let Some(id) = driver.loops.remove(&cue.clip.name) {
                        sink.stop(id);
                    }
                }
            }
        }
    }

    /// Forgets the animations not among `keep`, stopping their loops.
    pub fn retain<S: Sink<Id = Id>>(&mut self, keep: &[K], sink: &mut S) {
        self.drivers.retain(|key, driver| {
            let kept = keep.contains(key);
            if !kept {
                for (_, id) in driver.loops.drain() {
                    sink.stop(id);
                }
            }
            kept
        });
    }

    /// Stops every loop and forgets every animation, as a stop does.
    pub fn stop<S: Sink<Id = Id>>(&mut self, sink: &mut S) {
        self.retain(&[], sink);
    }

    /// The loops playing, by clip name.
    pub fn loops(&self) -> usize {
        self.drivers.values().map(|d| d.loops.len()).sum()
    }

    pub fn is_empty(&self) -> bool {
        self.drivers.is_empty()
    }
}

/// How the game's `GameSE3D` channel places a sound: its AudioSource in
/// `sound/setting/object/00.unity3d` is fully 3D with Unity's logarithmic
/// rolloff from 1 m to 500 m (`Sound3DSettingData` entry 0 says the same).
pub fn game_se_3d(position: [f32; 3]) -> Spatial {
    Spatial {
        position,
        min_distance: 1.0,
        max_distance: 500.0,
        rolloff: Rolloff::Logarithmic,
    }
}

/// The cues' clips, decoded once and kept while they are heard.
pub struct Clips {
    cache: ClipCache,
    /// Clips that could not be read, said once.
    failed: HashSet<String>,
    /// How long clips last, in seconds as recorded, read from their
    /// headers without decoding them; none for one that cannot be read.
    lengths: HashMap<String, Option<f32>>,
}

impl Default for Clips {
    fn default() -> Self {
        // The H effects are 22 clips of about half a second.
        Clips {
            cache: ClipCache::new(64 << 20),
            failed: HashSet::new(),
            lengths: HashMap::new(),
        }
    }
}

impl Clips {
    /// A clip, decoded, or why not the first time it fails.
    pub fn get(&mut self, game: &Game, clip: &ClipRef) -> Result<Option<Arc<Decoded>>, String> {
        let key = clip.key();
        if self.failed.contains(&key) {
            return Ok(None);
        }
        let loaded = self.cache.get_or_load(&key, || {
            let place = place(game, &clip.bundle).map_err(|e| rk_audio::Error::Format(format!("{e:#}")))?;
            let assets = &place.game().assets;
            let obj = assets
                .find(place.bundle(), &clip.name, Some(class::AUDIO_CLIP), None)
                .ok_or_else(|| rk_audio::Error::Format(format!("no audio clip {} in {}", clip.name, clip.bundle)))?;
            let (_, bytes) = assets
                .audio_bytes(&obj)
                .map_err(|e| rk_audio::Error::Format(format!("{e:#}")))?;
            rk_audio::decode(&bytes)
        });
        match loaded {
            Ok(c) => Ok(Some(c)),
            Err(e) => {
                self.failed.insert(key);
                Err(format!("The sound {} could not be read: {e}", clip.name))
            }
        }
    }

    /// How long a clip lasts, in seconds as recorded: from the clip's own
    /// object, so that a list of lines can show their lengths without
    /// decoding each.
    pub fn seconds(&mut self, game: &Game, clip: &ClipRef) -> Option<f32> {
        let key = clip.key();
        if let Some(known) = self.lengths.get(&key) {
            return *known;
        }
        let read = game
            .assets
            .find(&clip.bundle, &clip.name, Some(class::AUDIO_CLIP), None)
            .and_then(|obj| obj.read().ok())
            .and_then(|o| rk_unityfs::objects::AudioClip::read(&o).ok())
            .map(|c| c.length)
            .filter(|s| s.is_finite() && *s > 0.0);
        self.lengths.insert(key, read);
        read
    }

    /// A clip's length once `seconds` read it.
    pub fn known_seconds(&self, clip: &ClipRef) -> Option<f32> {
        self.lengths.get(&clip.key()).copied().flatten()
    }

    /// Decodes a list's clips ahead of its first cue.
    pub fn warm(&mut self, game: &Game, list: &CueList) -> Vec<String> {
        list.clips()
            .into_iter()
            .filter_map(|c| self.get(game, c).err())
            .collect()
    }

    pub fn len(&self) -> usize {
        self.cache.len()
    }

    pub fn is_empty(&self) -> bool {
        self.cache.is_empty()
    }
}

/// Plays cues on a sound engine on the effects bus, each where `place`
/// says its anchor is at that moment; the place is kept, as the game
/// does, while the bone moves on.
pub struct EngineSink<'a, F: FnMut(&Anchor) -> [f32; 3]> {
    pub engine: &'a mut Engine,
    pub game: &'a Game,
    pub clips: &'a mut Clips,
    pub place: F,
    /// How fast the sounds play at their own pitch (`rk_audio::stretch`):
    /// 1 as recorded, which is all the game does.
    pub tempo: f32,
    /// What picks one of a cue's clips this frame.
    pub draw: u32,
    /// She has shorts on.
    pub shorts: bool,
    /// What could not be played, for the log.
    pub problems: Vec<String>,
}

impl<F: FnMut(&Anchor) -> [f32; 3]> Sink for EngineSink<'_, F> {
    type Id = SourceId;

    fn play(&mut self, cue: &SoundCue, looping: bool) -> Option<SourceId> {
        let clip = match self.clips.get(self.game, cue.drawn(self.draw, self.shorts)) {
            Ok(Some(c)) => c,
            Ok(None) => return None,
            Err(e) => {
                self.problems.push(e);
                return None;
            }
        };
        let mut params = PlayParams::new(Bus::Effects);
        params.looping = looping;
        params.spatial = Some(game_se_3d((self.place)(&cue.anchor)));
        params.tempo = self.tempo;
        self.engine.play(clip, params)
    }

    fn stop(&mut self, id: SourceId) {
        self.engine.stop(id);
    }
}

/// A cue that fired in an offline run, and when.
#[derive(Debug, Clone, PartialEq)]
pub struct Fired {
    pub time: f32,
    pub cue: SoundCue,
}

/// Plays `seconds` of an animation state through the cue player on a
/// silent engine, frame by frame at `fps` as the scene plays it (one pass
/// taking `pass` seconds, from its start), and mixes what sounds at
/// `rate` Hz in stereo, heard from `listener`. Gives the cues fired with
/// their times, the samples and what could not be played.
#[allow(clippy::too_many_arguments)]
pub fn mixdown(
    game: &Game,
    list: &CueList,
    state: &str,
    pass: f32,
    loops: bool,
    seconds: f32,
    fps: f32,
    rate: u32,
    listener: rk_audio::Listener,
    place: impl FnMut(&Anchor) -> [f32; 3],
) -> (Vec<Fired>, Vec<f32>, Vec<String>) {
    let mut engine = Engine::null();
    engine.set_listener(listener);
    let mut clips = Clips::default();
    let mut sink = EngineSink {
        engine: &mut engine,
        game,
        clips: &mut clips,
        place,
        tempo: 1.0,
        draw: 0,
        shorts: false,
        problems: Vec::new(),
    };
    let mut player: Player<u8, SourceId> = Player::new();
    let frames = (seconds * fps).round() as usize;
    let mut fired = Vec::new();
    let mut samples = Vec::new();
    let mut made = 0usize;
    for frame in 0..=frames {
        let time = frame as f32 / fps;
        let normalized = if pass > 0.0 { time / pass } else { 0.0 };
        let normalized = if loops { normalized } else { normalized.min(1.0) };
        for cue in player.tick(0, "list", list, state, normalized, true, &mut sink) {
            fired.push(Fired { time, cue: cue.clone() });
        }
        // The sound of this frame, up to the next one.
        let until = (((frame + 1) as f64 / fps as f64) * rate as f64).round() as usize;
        let until = until.min((seconds as f64 * rate as f64).round() as usize);
        if until > made {
            let mut block = vec![0.0; (until - made) * 2];
            sink.engine.render(&mut block, 2, rate);
            samples.extend_from_slice(&block);
            made = until;
        }
    }
    let problems = std::mem::take(&mut sink.problems);
    (fired, samples, problems)
}

/// Where the cues of a state fall on a timeline, in seconds: an animation
/// that starts at time 0 at the point `start` (in passes), one pass
/// taking `pass` seconds, seen until `end`. A looping one passes again and
/// again; another plays its pass once.
pub fn times(ats: &[f32], start: f32, pass: f32, loops: bool, end: f32) -> Vec<f32> {
    let mut out = Vec::new();
    if pass <= 0.0 {
        return out;
    }
    let offset = start.rem_euclid(1.0);
    let passes = if loops {
        (end / pass + offset).ceil() as i64 + 1
    } else {
        1
    };
    for k in 0..passes.min(100_000) {
        for &at in ats {
            let t = (k as f32 + at - offset) * pass;
            if (0.0..=end).contains(&t) && (loops || k == 0) {
                out.push(t);
            }
        }
    }
    out.sort_by(f32::total_cmp);
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    const LIST: &str = "0\tInsert\t0\tcm_J_dan109_00\t0.2\t0\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_07\t0\t\t0\r\n\
        1\tWLoop\t0\tcm_J_dan109_00\t0.01\t0\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_07\t0\t\t0\r\n\
        3\tOLoop\t0\tcm_J_dan109_00\t0.25\t0\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_09\t0\t\t0\r\n\
        4\tOLoop\t1\tcf_j_kokan\t0.75\t0\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_09\t0\t\t0\r\n\
        5\tStart\t0\tcm_J_dan109_00\t0\t0\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_04\t0\t\t0\r\n\
        0\tIdle\t2\th_nozoki\t0\t1\t1\tsound/data/se/h/00/00_00.unity3d\tkhse_19\t0\t\t0\r\n\
        1\tIdle\t2\th_nozoki\t0.5\t1\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_19\t0\t\t0\r\n";

    fn list() -> CueList {
        CueList::parse(LIST)
    }

    fn ats(fired: &[&SoundCue]) -> Vec<f32> {
        fired.iter().map(|c| c.at).collect()
    }

    #[test]
    fn rows_read_with_their_twelve_columns() {
        let l = list();
        assert_eq!(l.len(), 7);
        let o: Vec<&SoundCue> = l.of_state("OLoop").collect();
        assert_eq!(o.len(), 2);
        assert_eq!(
            o[1].anchor,
            Anchor {
                who: Who::Female(0),
                bone: "cf_j_kokan".into()
            }
        );
        assert_eq!(o[0].clip.name, "khse_09");
        assert_eq!(o[0].clip.bundle, "sound/data/se/h/00/00_00.unity3d");
        let idle: Vec<&SoundCue> = l.of_state("Idle").collect();
        assert_eq!(idle[0].kind, CueKind::LoopStart);
        assert_eq!(idle[1].kind, CueKind::LoopStop);
        assert_eq!(idle[0].anchor.who, Who::Map);
        assert_eq!(l.of_state("SLoop").count(), 0);
        assert_eq!(l.clips().len(), 4);
    }

    #[test]
    fn a_later_row_of_the_same_state_and_id_replaces() {
        let more = format!("{LIST}3\tOLoop\t0\tcm_J_dan109_00\t0.3\t0\t0\tb\tkhse_10\t0\t\t0\n");
        let l = CueList::parse(&more);
        let o: Vec<&SoundCue> = l.of_state("OLoop").collect();
        assert_eq!(o.len(), 2);
        assert_eq!((o[0].at, o[0].clip.name.as_str()), (0.3, "khse_10"));
        // The same id in another state is another row.
        assert_eq!(l.of_state("Insert").count(), 1);
    }

    #[test]
    fn crossing_without_a_wrap() {
        let l = list();
        let mut c = Crossing::new();
        assert!(c.play(&l, "OLoop", 0.1).is_empty());
        assert_eq!(ats(&c.play(&l, "OLoop", 0.3)), [0.25]);
        assert!(c.play(&l, "OLoop", 0.5).is_empty());
        assert_eq!(ats(&c.play(&l, "OLoop", 0.8)), [0.75]);
        // A key on `now` waits a frame; one on `old` then fires.
        let mut c = Crossing::new();
        c.play(&l, "OLoop", 0.1);
        assert!(c.play(&l, "OLoop", 0.25).is_empty());
        assert_eq!(ats(&c.play(&l, "OLoop", 0.26)), [0.25]);
    }

    #[test]
    fn crossing_a_wrap() {
        let l = list();
        let mut c = Crossing::new();
        c.play(&l, "OLoop", 0.5);
        // 0.9 to 1.3 of the clip: past the end and on into the next pass.
        c.play(&l, "OLoop", 0.9);
        assert_eq!(ats(&c.play(&l, "OLoop", 1.3)), [0.25]);
        // A wrap fires the keys after `old` and those before `now`.
        let mut c = Crossing::new();
        c.play(&l, "OLoop", 0.7);
        assert_eq!(ats(&c.play(&l, "OLoop", 1.3)), [0.25, 0.75]);
        // Whole passes in one frame are not seen: 0.5 to 2.6 is 0.5 to
        // 0.6, as in the game.
        let mut c = Crossing::new();
        c.play(&l, "OLoop", 0.5);
        assert!(c.play(&l, "OLoop", 2.6).is_empty());
    }

    #[test]
    fn a_new_state_starts_from_zero() {
        let l = list();
        let mut c = Crossing::new();
        c.play(&l, "WLoop", 0.6);
        // The state changes on a frame at 0.3: 0 to 0.3 of OLoop counts.
        assert_eq!(ats(&c.play(&l, "OLoop", 0.3)), [0.25]);
        // A state first seen while held goes on from where it was held.
        let mut c = Crossing::new();
        c.hold("OLoop", 0.26);
        assert!(c.play(&l, "OLoop", 0.3).is_empty());
    }

    #[test]
    fn a_cue_at_zero_fires_on_the_first_frame() {
        let l = list();
        let mut c = Crossing::new();
        assert_eq!(ats(&c.play(&l, "Start", 0.016)), [0.0]);
        assert!(c.play(&l, "Start", 0.032).is_empty());
        // And again when the pass starts over.
        c.play(&l, "Start", 0.99);
        assert_eq!(ats(&c.play(&l, "Start", 1.01)), [0.0]);
    }

    #[test]
    fn a_low_frame_rate_fires_each_key_once() {
        let l = list();
        // 5 frames a second through 3 s of a 1 s loop.
        let mut c = Crossing::new();
        let mut fired = Vec::new();
        for frame in 1..=15 {
            let t = frame as f32 * 0.2;
            for cue in c.play(&l, "OLoop", t) {
                fired.push((frame, cue.at));
            }
        }
        let seen: Vec<f32> = fired.iter().map(|f| f.1).collect();
        assert_eq!(seen, [0.25, 0.75, 0.25, 0.75, 0.25, 0.75]);
        // A frame longer than the loop sees only what is past the whole
        // pass, as the game does: 0.1 to 1.2 is 0.1 to 0.2.
        let mut c = Crossing::new();
        c.play(&l, "OLoop", 0.1);
        assert!(c.play(&l, "OLoop", 1.2).is_empty());
        // Many keys crossed in one long frame each fire once.
        let mut c = Crossing::new();
        c.play(&l, "OLoop", 0.1);
        assert_eq!(ats(&c.play(&l, "OLoop", 0.9)), [0.25, 0.75]);
    }

    #[test]
    fn scrubbing_fires_nothing() {
        let l = list();
        let mut c = Crossing::new();
        c.play(&l, "OLoop", 0.1);
        // Dragged across both keys and back, then played on.
        for t in [0.3, 0.8, 0.5, 0.2] {
            c.hold("OLoop", t);
        }
        assert!(c.play(&l, "OLoop", 0.24).is_empty());
        assert_eq!(ats(&c.play(&l, "OLoop", 0.26)), [0.25]);
    }

    /// A sink that records what it was asked.
    #[derive(Default)]
    struct Rec {
        next: u32,
        played: Vec<(String, bool, u32)>,
        stopped: Vec<u32>,
    }

    impl Sink for Rec {
        type Id = u32;
        fn play(&mut self, cue: &SoundCue, looping: bool) -> Option<u32> {
            self.next += 1;
            self.played.push((cue.clip.name.clone(), looping, self.next));
            Some(self.next)
        }
        fn stop(&mut self, id: u32) {
            self.stopped.push(id);
        }
    }

    #[test]
    fn loops_start_once_and_stop_by_clip_name() {
        let l = list();
        let mut p: Player<u8, u32> = Player::new();
        let mut rec = Rec::default();
        let mut t = 0.0;
        let mut step = |p: &mut Player<u8, u32>, rec: &mut Rec, to: f32| {
            t = to;
            p.tick(1, "se_khn_01", &l, "Idle", t, true, rec).len()
        };
        assert_eq!(step(&mut p, &mut rec, 0.1), 1, "the loop starts at 0");
        assert_eq!(p.loops(), 1);
        assert_eq!(step(&mut p, &mut rec, 0.6), 1, "and stops at 0.5");
        assert_eq!(p.loops(), 0);
        assert_eq!(rec.stopped, [1]);
        // Over the wrap it starts again; a second start while it plays
        // does nothing.
        step(&mut p, &mut rec, 1.1);
        assert_eq!(p.loops(), 1);
        let mut c = Rec::default();
        let both = CueList::parse("0\tA\t2\tx\t0.1\t1\t1\tb\tloop\t0\t\t0\n1\tA\t2\tx\t0.2\t1\t1\tb\tloop\t0\t\t0\n");
        let mut q: Player<u8, u32> = Player::new();
        q.tick(1, "l", &both, "A", 0.3, true, &mut c);
        assert_eq!(c.played.len(), 1);
        assert!(c.played[0].1, "it loops");
        // A change of list stops the loops of the old one.
        q.tick(1, "other", &l, "A", 0.4, true, &mut c);
        assert_eq!(c.stopped, [1]);
        // A stop ends every loop.
        let mut r = Rec::default();
        let mut p: Player<u8, u32> = Player::new();
        p.tick(1, "l", &both, "A", 0.3, true, &mut r);
        p.tick(2, "l", &both, "A", 0.3, true, &mut r);
        assert_eq!(p.loops(), 2);
        p.retain(&[2], &mut r);
        assert_eq!(r.stopped, [1]);
        p.stop(&mut r);
        assert_eq!(r.stopped, [1, 2]);
        assert!(p.is_empty());
    }

    #[test]
    fn crossing_from_a_given_point() {
        let l = list();
        let mut p: Player<u8, u32> = Player::new();
        let mut rec = Rec::default();
        // From where a clip is set to start: the key at 0.25 is behind it.
        assert!(p.cross(0, "l", &l, "OLoop", 0.5, 0.6, &mut rec).is_empty());
        assert_eq!(ats(&p.cross(0, "l", &l, "OLoop", 0.6, 0.8, &mut rec)), [0.75]);
        // A key on the start counts; the pass starting over is seen.
        assert_eq!(ats(&p.cross(0, "l", &l, "OLoop", 0.25, 0.3, &mut rec)), [0.25]);
        assert_eq!(ats(&p.cross(0, "l", &l, "OLoop", 0.9, 1.3, &mut rec)), [0.25]);
        // A clip that does not loop, held on its end: 1 is 0, as the
        // game takes it, and nothing is crossed while it stays.
        assert_eq!(ats(&p.cross(0, "l", &l, "OLoop", 0.7, 1.0, &mut rec)), [0.75]);
        assert!(p.cross(0, "l", &l, "OLoop", 1.0, 1.0, &mut rec).is_empty());
        // An empty stretch crosses nothing, wherever it is.
        for at in [0.0, 0.25, 0.75] {
            assert!(p.cross(0, "l", &l, "OLoop", at, at, &mut rec).is_empty());
        }
    }

    #[test]
    fn a_frame_of_play_runs_on_wraps_or_seeks() {
        let step = |from, to, cut, closes| Step { from, to, cut, closes };
        let bounds = (2.0, 6.0);
        // Play starts: nothing behind it.
        assert_eq!(steps(None, 3.0, bounds), [step(3.0, 3.0, true, false)]);
        // It runs on.
        assert_eq!(steps(Some(3.0), 3.02, bounds), [step(3.0, 3.02, false, false)]);
        // The loop starts over: up to its end, then from its start.
        assert_eq!(
            steps(Some(5.99), 2.0, bounds),
            [step(5.99, 6.0, false, true), step(2.0, 2.0, true, false)]
        );
        assert_eq!(
            steps(Some(5.99), 2.01, bounds),
            [step(5.99, 6.0, false, true), step(2.0, 2.01, true, false)]
        );
        // A seek, back or ahead: one empty stretch.
        assert_eq!(steps(Some(5.0), 3.0, bounds), [step(3.0, 3.0, true, false)]);
        assert_eq!(steps(Some(3.0), 5.0, bounds), [step(5.0, 5.0, true, false)]);
        assert_eq!(steps(Some(5.99), 4.0, bounds), [step(4.0, 4.0, true, false)]);
    }

    #[test]
    fn sounds_follow_a_speed_within_what_a_stretch_takes() {
        assert_eq!(tempo(0.5, true), 0.5);
        assert_eq!(tempo(0.5, false), 1.0);
        assert_eq!(tempo(1.0, true), 1.0);
        assert_eq!(tempo(0.0, true), 1.0);
        assert_eq!(tempo(100.0, true), rk_audio::stretch::TEMPO_MAX);
    }

    #[test]
    fn a_frame_that_does_not_play_fires_nothing() {
        let l = list();
        let mut p: Player<u8, u32> = Player::new();
        let mut rec = Rec::default();
        p.tick(1, "l", &l, "OLoop", 0.1, true, &mut rec);
        assert!(p.tick(1, "l", &l, "OLoop", 0.8, false, &mut rec).is_empty());
        assert!(p.tick(1, "l", &l, "OLoop", 0.85, true, &mut rec).is_empty());
        assert!(rec.played.is_empty());
    }

    #[test]
    fn cue_times_on_the_timeline() {
        // Keys at 0.25 and 0.75 of a 2 s pass, seen for 5 s.
        let t = times(&[0.25, 0.75], 0.0, 2.0, true, 5.0);
        assert_eq!(t, [0.5, 1.5, 2.5, 3.5, 4.5]);
        // Played twice as fast, the pass is 1 s.
        let t = times(&[0.25], 0.0, 1.0, true, 3.0);
        assert_eq!(t, [0.25, 1.25, 2.25]);
        // Starting half way through the pass.
        let t = times(&[0.25, 0.75], 0.5, 2.0, true, 3.0);
        assert_eq!(t, [0.5, 1.5, 2.5]);
        // An animation that does not loop sounds once.
        let t = times(&[0.25, 0.75], 0.0, 2.0, false, 10.0);
        assert_eq!(t, [0.5, 1.5]);
        assert!(times(&[0.5], 0.0, 0.0, true, 10.0).is_empty());
    }

    #[test]
    fn the_games_lists_read_and_link_to_studios_h_animations() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let halves = crate::dan_look::Halves::read(&game);
        if halves.is_empty() {
            eprintln!("skipped: no H lists");
            return;
        }
        let library = crate::animations::Library::read(&game);
        // Studio's missionary, strong loop: her half and his.
        let her = library.find(4, 142, 4).expect("her half");
        let him = library.find(5, 142, 4).expect("his half");
        let (h, m) = (halves.of(&her.override_controller), halves.of(&him.override_controller));
        let (h, m) = (h.expect("her controller is a position's"), m.expect("his too"));
        assert!(h.female && !m.female);
        assert_eq!(h.position, m.position);
        assert_eq!(h.sounds, m.sounds);
        eprintln!(
            "{} / {} ({}): list {}",
            her.override_controller, him.override_controller, her.state, h.sounds
        );
        let list = CueList::read(&game, &h.sounds);
        let cues: Vec<&SoundCue> = list.of_state(&her.state).collect();
        assert!(!cues.is_empty(), "{} has no rows for {}", h.sounds, her.state);
        for c in &cues {
            eprintln!("  {} at {} {:?} {:?} {}", c.state, c.at, c.kind, c.anchor, c.clip.name);
            assert_eq!(c.clip.bundle, "sound/data/se/h/00/00_00.unity3d");
            assert!((0.0..=1.0).contains(&c.at));
        }
        // Every list the positions name reads, and the rows are as the
        // research counted them over the game's 85 lists.
        let mut names: Vec<&str> = halves
            .iter()
            .map(|(_, h)| h.sounds.as_str())
            .filter(|s| !s.is_empty())
            .collect();
        names.sort();
        names.dedup();
        let (mut rows, mut empty) = (0, 0);
        let mut kinds = HashMap::new();
        for name in &names {
            let l = CueList::read(&game, name);
            if l.is_empty() {
                empty += 1;
            }
            rows += l.len();
            for c in l.cues() {
                *kinds.entry(c.anchor.who).or_insert(0) += 1;
            }
        }
        eprintln!(
            "{} lists named, {empty} empty, {rows} rows, by anchor {kinds:?}",
            names.len()
        );
        assert!(names.len() >= 40 && rows >= 800, "{} lists, {rows} rows", names.len());
        // Of Studio's H animations, how many link to a list.
        let linked = library
            .entries
            .iter()
            .filter(|e| {
                e.h && halves
                    .of(&e.position_controller())
                    .is_some_and(|h| !h.sounds.is_empty())
            })
            .count();
        let h = library.entries.iter().filter(|e| e.h).count();
        eprintln!("{linked} of {h} H animations have a list");
        assert!(linked * 2 > h);
    }

    #[test]
    fn a_real_h_animation_sounds_on_the_silent_engine() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let halves = crate::dan_look::Halves::read(&game);
        let library = crate::animations::Library::read(&game);
        let Some(her) = library.find(4, 142, 5) else {
            eprintln!("skipped: no H animations");
            return;
        };
        // Studio's missionary, the loop before the climax.
        let half = halves.of(&her.override_controller).expect("a position's");
        let list = CueList::read(&game, &half.sounds);
        let motion = crate::motion::load(
            &game,
            &her.bundle,
            &her.controller,
            &her.state,
            her.over(),
            &Default::default(),
        )
        .unwrap();
        let pass = motion.duration() / motion.speed;
        assert!(motion.loops() && pass > 0.1);
        let ats: Vec<f32> = list.of_state(&her.state).map(|c| c.at).collect();
        let listener = rk_audio::Listener {
            position: [0.0, 1.0, 1.5],
            right: [1.0, 0.0, 0.0],
            ..rk_audio::Listener::default()
        };
        let (fired, samples, problems) = mixdown(
            &game,
            &list,
            &her.state,
            pass,
            true,
            4.0,
            60.0,
            48_000,
            listener,
            |_| [0.0, 0.9, 0.0],
        );
        assert!(problems.is_empty(), "{problems:?}");
        eprintln!(
            "{} {} ({}), pass {pass:.3} s, cues at {ats:?}:",
            her.name, her.state, half.sounds
        );
        for f in &fired {
            eprintln!(
                "  {:6.3} s  {} at {} ({:?})",
                f.time, f.cue.clip.name, f.cue.at, f.cue.anchor.who
            );
        }
        // Each cue fires on the first frame past its point in each pass.
        let want = times(&ats, 0.0, pass, true, 4.0 - 1.0 / 60.0);
        assert_eq!(fired.len(), want.len(), "{want:?}");
        for (f, w) in fired.iter().zip(&want) {
            assert!(f.time >= *w && f.time - w <= 1.0 / 60.0 + 1e-4, "{} for {w}", f.time);
        }
        // The mix is 4 s of stereo and sounds just after each cue.
        assert_eq!(samples.len(), 4 * 48_000 * 2);
        for f in &fired {
            let from = (f.time * 48_000.0) as usize * 2;
            let loud = samples[from..(from + 9_600).min(samples.len())]
                .iter()
                .fold(0f32, |m, s| m.max(s.abs()));
            assert!(loud > 0.01, "silent after the cue at {}", f.time);
        }
    }
}
