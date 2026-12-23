// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The sound effects of the game's H animations, played as the scene
//! plays (`rk_chara::sound_cues`) and shown on the Timeline.
//!
//! The game plays one list per H position, by the first female's animator
//! state and time, and places each sound at a bone of the male, the
//! female or the map. Here the animator's state and time are those of
//! the card under the playhead on a character's track: its clip, from
//! where the card starts it, at the card's speed. A card that starts is a
//! state that starts; the gap after a card, a card switched off and the
//! time before the first card are silent, and the loops that sound stop
//! there (the sounds played once ring out, as the game never cuts them).
//! A seek crosses nothing. A character playing the female half of a
//! position the game lists drives its list; a male playing the male half
//! drives it only when no female in the scene plays the same position.
//! The male bones of a female's list are the male's who plays the same
//! position, the nearest when several do. A bone that is not there is
//! looked for on the character who drives the list, and else the sound
//! plays at that character's root. Map bones are not looked for; the
//! game plays a sound whose bone it cannot find at the world's origin, and
//! so do these.

use crate::scene::ObjectId;
use crate::sequence::{Card, Sequence};
use crate::state::{Playback, State};
use glam::Vec3;
use rk_audio::SourceId;
use rk_chara::dan_look::{Half, Halves};
use rk_chara::sound_cues::{Anchor, Clips, CueList, EngineSink, Player, Sink, SoundCue, Step, Who};
use std::collections::{HashMap, HashSet};
use std::path::PathBuf;
use std::sync::Arc;

#[derive(Default)]
pub struct Cues {
    /// The H positions' halves and lists, and the content they were read
    /// from.
    halves: Option<(PathBuf, Arc<Halves>)>,
    /// `halves` has AiComi's as well.
    aicomi: bool,
    lists: HashMap<String, Arc<CueList>>,
    /// The clips heard, decoded: the effects' and the voices'.
    pub(crate) clips: Clips,
    player: Player<ObjectId, SourceId>,
    /// The points of the cues of each card's clip, by the card's number,
    /// in its state, for the Timeline's Sound rows, each with the name of
    /// its sound.
    cards: HashMap<u32, (Vec<f32>, Vec<String>)>,
    /// The half of an H position each character plays by what her track
    /// shows, with sounds or without: what the breathing reads.
    pub(crate) halves_played: HashMap<ObjectId, Played>,
    /// Where the scene's time was at the last frame.
    head: Head,
    /// How many times play started anew: at a start, a seek, the loop
    /// starting over.
    pub(crate) cuts: u32,
    /// What was already said in the log.
    said: HashSet<String>,
}

/// Where the scene's time was at the last frame, played or standing, and
/// whether play goes on from there.
#[derive(Debug, Default)]
pub(crate) struct Head {
    at: Option<f32>,
    /// The time stood and was moved, or the scene was stopped: the next
    /// frame of play starts anew.
    fresh: bool,
}

impl Head {
    /// A frame of play at `now`: the stretches of time it covers
    /// (`sound_cues::steps`). Play from where the time stood covers the
    /// way from there, so a point right on the playhead sounds.
    pub(crate) fn play(&mut self, now: f32, bounds: (f32, f32)) -> Vec<Step> {
        let mut steps = rk_chara::sound_cues::steps(self.at, now, bounds);
        if std::mem::take(&mut self.fresh) {
            if let Some(first) = steps.first_mut() {
                first.cut = true;
            }
        }
        self.at = Some(now);
        steps
    }

    /// A frame that stands at `now`: paused, scrubbed or stepped.
    pub(crate) fn stand(&mut self, now: f32) {
        if self.at.is_none_or(|at| (at - now).abs() > 1e-4) {
            self.fresh = true;
        }
        self.at = Some(now);
    }

    /// A stop: the next play starts anew from where the time is put.
    pub(crate) fn stop(&mut self, now: f32) {
        self.fresh = true;
        self.at = Some(now);
    }
}

/// The half of an H position a character plays, by the card her track
/// shows: under the playhead, held after it, or the first one before it
/// starts.
#[derive(Debug, Clone)]
pub(crate) struct Played {
    pub half: Half,
    /// The animator state of the card's clip.
    pub state: String,
    /// The card's number, and which pass of its clip shows.
    pub card: u32,
    pub pass: i32,
}

impl Cues {
    fn set_halves(&mut self, mods: PathBuf, game: &rk_vfs::Game) {
        self.halves = Some((mods, Arc::new(Halves::read(game))));
        self.aicomi = false;
        self.lists.clear();
    }

    /// The points, in passes, of the sounds a card's clip plays, and
    /// their names: none for a card whose clip has no sounds.
    pub fn card_points(&self, card: u32) -> Option<(&[f32], &[String])> {
        self.cards
            .get(&card)
            .filter(|(at, _)| !at.is_empty())
            .map(|(at, names)| (at.as_slice(), names.as_slice()))
    }
}

/// A card whose clip is half of an H position with sounds: whose it is,
/// its number, whether the half is the female's, the position, and the
/// list and state of its sounds.
type CardHalf = (ObjectId, u32, bool, (i32, i32), String, String);

/// A character whose card is half of an H position with sounds, over one
/// stretch of play.
struct Sounding {
    id: ObjectId,
    female: bool,
    position: (i32, i32),
    controller: String,
    list: String,
    state: String,
    /// The points of a pass the stretch runs between, once the clip is
    /// read.
    points: Option<(f32, f32)>,
    /// How fast its sounds play at their own pitch.
    tempo: f32,
}

/// The card a stretch of play sounds on an object's track, and the
/// stretch in seconds into the card: the card under its end, from the
/// card's start when the card started within it. None in a gap.
pub(crate) fn under<'a>(sequence: &'a Sequence, object: ObjectId, step: &Step) -> Option<(&'a Card, f32, f32)> {
    // A stretch up to the loop's end is of the card that stood before it.
    let at = if step.closes {
        step.from.max(step.to - 1e-3)
    } else {
        step.to
    };
    let card = sequence.card_at(object, at)?;
    let from = step.from.max(card.start) - card.start;
    let to = (step.to - card.start).max(from);
    Some((card, from, to))
}

/// The H positions' halves of what is installed, read once for the
/// project's mods and kept with the cues'; none while the content is not
/// open.
pub fn halves(st: &mut State) -> Option<Arc<Halves>> {
    let mods = st.project.mods_dir();
    if st.cues.halves.as_ref().is_none_or(|(at, _)| *at != mods) {
        let game = st.content()?;
        st.cues.set_halves(mods, &game);
    }
    st.cues.halves.as_ref().map(|(_, h)| h.clone())
}

/// The ears of a camera. The view is left-handed (`look_at_lh`), so its
/// right is up x forward: screen-right is the right ear.
fn listener(camera: &rk_render::Camera) -> rk_audio::Listener {
    let forward = (camera.target - camera.eye).normalize_or_zero();
    let right = camera.up.cross(forward).normalize_or(Vec3::X);
    rk_audio::Listener {
        position: camera.eye.into(),
        right: right.into(),
        forward: forward.into(),
    }
}

/// Tells the view which characters lick now, for their faces.
pub fn lick_faces(st: &mut State) {
    let played = &st.cues.halves_played;
    if let Some(live) = st.live.as_mut() {
        live.set_licking(|id| played.get(&id).is_some_and(|p| p.half.licks_in(&p.state)));
    }
}

/// One frame of the cues, after the characters were posed for it: the
/// play controls play them, a pause holds them, a stop ends them.
pub fn tick(st: &mut State) {
    if let Some(live) = st.live.as_ref() {
        st.audio.set_listener(listener(&live.cam.orbit.camera()));
    }
    let played = |a: &crate::scene::ClipRef| a.file.is_some() || !a.override_controller.is_empty();
    let any = st
        .doc
        .scene()
        .sequence
        .tracks
        .iter()
        .any(|t| t.cards.iter().any(|c| played(&c.clip)));
    let game = if !any || st.live.is_none() { None } else { st.content() };
    let Some(game) = game else {
        forget(st);
        return;
    };
    let mods = st.project.mods_dir();
    if st.cues.halves.as_ref().is_none_or(|(at, _)| *at != mods) {
        st.cues.set_halves(mods, &game);
    }
    if let (false, Some(live)) = (st.cues.aicomi, st.live.as_mut()) {
        let cards = st.doc.scene().sequence.tracks.iter().flat_map(|t| &t.cards);
        let mut known = st.cues.halves.as_ref().map(|(_, h)| h.clone()).unwrap_or_default();
        let new = cards
            .filter(|c| played(&c.clip))
            .filter_map(|c| live.h_half(&st.project, &c.clip))
            .any(|(controller, _)| known.of(&controller).is_none() && known.cast(&controller).is_none());
        // A position Koikatsu does not have: AiComi's lists, which take a
        // while to open the first time.
        if new {
            Arc::make_mut(&mut known).add_aicomi(&game);
            st.cues.halves = st.cues.halves.take().map(|(at, _)| (at, known));
            st.cues.aicomi = true;
        }
    }
    let halves = st.cues.halves.as_ref().map(|(_, h)| h.clone()).unwrap_or_default();
    let now = st.clock;
    // The stretches of time this frame plays.
    let steps = match st.playback {
        Playback::Playing => {
            let sequence = &st.doc.scene().sequence;
            let fps = sequence.fps.max(1.0);
            let bounds = match sequence.loop_range {
                Some([a, b]) => (a as f32 / fps, b as f32 / fps),
                None => (0.0, sequence.length),
            };
            st.cues.head.play(now, bounds)
        }
        Playback::Paused => {
            st.cues.head.stand(now);
            Vec::new()
        }
        Playback::Stopped => {
            st.cues.head.stop(now);
            Vec::new()
        }
    };
    let sequence = &st.doc.scene().sequence;
    let Some(live) = st.live.as_mut() else { return };
    // The sounds of every card's clip, for the Timeline's Sound rows: of
    // the half that leads the position, as below.
    let mut halves_of: Vec<CardHalf> = Vec::new();
    for track in &sequence.tracks {
        for card in track.cards.iter().filter(|c| played(&c.clip)) {
            let Some((controller, state)) = live.h_half(&st.project, &card.clip) else {
                continue;
            };
            if let Some(half) = halves.of(&controller).filter(|h| !h.sounds.is_empty()) {
                let (female, position) = (half.female, half.position);
                halves_of.push((track.object, card.id, female, position, half.sounds.clone(), state));
            }
        }
    }
    st.cues.cards.clear();
    let mut problems = Vec::new();
    for (id, card, female, position, list, state) in &halves_of {
        let led = halves_of
            .iter()
            .any(|(other, _, f, p, ..)| other != id && *f && p == position);
        if !female && led {
            continue;
        }
        let list = list_of(&mut st.cues, &game, list, &mut problems);
        let at = list.of_state(state).map(|c| c.at).collect();
        let names = list.of_state(state).map(|c| c.clip.name.clone()).collect();
        st.cues.cards.insert(*card, (at, names));
    }
    // What each character's track shows now, for the breathing.
    st.cues.halves_played.clear();
    for track in &sequence.tracks {
        let id = track.object;
        let Some(shown) = sequence.shown_at(id, now).filter(|s| played(&s.card.clip)) else {
            continue;
        };
        let Some((controller, state)) = live.h_half(&st.project, &shown.card.clip) else {
            continue;
        };
        if let Some(half) = halves.of(&controller) {
            let point = live.card_point(id, shown.card, shown.seconds);
            let now = Played {
                half: half.clone(),
                state,
                card: shown.card.id,
                pass: point.map_or(0, |(_, normalized)| normalized.floor() as i32),
            };
            st.cues.halves_played.insert(id, now);
        }
    }
    let mut kept = Vec::new();
    for step in &steps {
        if step.cut {
            st.cues.player.stop(&mut Stop(&mut st.audio));
            st.cues.cuts = st.cues.cuts.wrapping_add(1);
        }
        let Some(live) = st.live.as_mut() else { return };
        let mut sounding = Vec::new();
        for track in &sequence.tracks {
            let id = track.object;
            let Some((card, from, to)) = under(sequence, id, step).filter(|(c, ..)| played(&c.clip)) else {
                continue;
            };
            let Some((controller, state)) = live.h_half(&st.project, &card.clip) else {
                continue;
            };
            let Some(half) = halves.of(&controller).filter(|h| !h.sounds.is_empty()) else {
                continue;
            };
            let points = live
                .card_point(id, card, from)
                .zip(live.card_point(id, card, to))
                .map(|(a, b)| (a.0, b.0));
            sounding.push(Sounding {
                id,
                female: half.female,
                position: half.position,
                controller,
                list: half.sounds.clone(),
                state,
                points,
                tempo: rk_chara::sound_cues::tempo(card.speed, card.sound_follows_speed),
            });
        }
        let muted: HashSet<ObjectId> = sounding
            .iter()
            .map(|s| s.id)
            .filter(|id| crate::voices::settings(st, *id).sounds_off)
            .collect();
        let Some(live) = st.live.as_ref() else { return };
        let root = |id: ObjectId| live.bone_position(id, None).unwrap_or_default();
        // Of several females in one place the position's first sounds for
        // them all.
        let number = |s: &Sounding| {
            let is = |n: &usize| {
                halves
                    .counted_of(&s.controller, true, *n)
                    .is_some_and(|c| c.eq_ignore_ascii_case(&s.controller))
            };
            (0..4).find(is)
        };
        let leads = |o: &Sounding, s: &Sounding| {
            number(o).zip(number(s)).is_some_and(|(o, s)| o < s) && root(o.id).distance(root(s.id)) < 0.5
        };
        let drives = |s: &Sounding| {
            let mut females = sounding.iter().filter(|o| o.female && o.position == s.position);
            match s.female {
                true => !females.any(|o| leads(o, s)),
                false => females.next().is_none(),
            }
        };
        let drivers: Vec<&Sounding> = sounding.iter().filter(|s| drives(s)).collect();
        let cues = &mut st.cues;
        kept.clear();
        for d in &drivers {
            let list = list_of(cues, &game, &d.list, &mut problems);
            let Some((old, point)) = d.points else { continue };
            // Her sounds muted: the row still shows them, and nothing plays.
            if muted.contains(&d.id) {
                continue;
            }
            // Who is meant: the nearest who plays that part of the position,
            // the driver for its own.
            let whose = |female: bool, n: usize| -> Option<ObjectId> {
                let part = halves.counted_of(&d.controller, female, n);
                let plays = |o: &&Sounding| match part {
                    Some(part) => o.controller.eq_ignore_ascii_case(part),
                    None => o.female == female && n == 0,
                };
                let here = root(d.id);
                let away = |o: &Sounding| if o.id == d.id { -1.0 } else { root(o.id).distance(here) };
                let same = sounding.iter().filter(|o| o.position == d.position);
                same.filter(plays)
                    .min_by(|a, b| away(a).total_cmp(&away(b)))
                    .map(|o| o.id)
            };
            let driver = d.id;
            let place = |anchor: &Anchor| -> [f32; 3] {
                let whose = match anchor.who {
                    Who::Male(n) => whose(false, n),
                    Who::Female(n) => whose(true, n),
                    Who::Map => return [0.0; 3],
                };
                let bone = |id| live.sound_position(id, &anchor.bone);
                whose
                    .and_then(bone)
                    .or_else(|| bone(driver))
                    .or_else(|| live.bone_position(driver, None))
                    .unwrap_or_default()
                    .into()
            };
            let mut sink = EngineSink {
                engine: &mut st.audio,
                game: &game,
                clips: &mut cues.clips,
                place,
                tempo: d.tempo,
                // The same each time the same stretch plays.
                draw: old.to_bits().wrapping_mul(31).wrapping_add(point.to_bits()) >> 7,
                shorts: whose(true, 0).is_some_and(|id| live.wears_shorts(id)),
                problems: Vec::new(),
            };
            cues.player.cross(d.id, &d.list, &list, &d.state, old, point, &mut sink);
            problems.append(&mut sink.problems);
            kept.push(d.id);
        }
        // A character in a gap, or whose sounds are off: her loops stop.
        cues.player.retain(&kept, &mut Stop(&mut st.audio));
    }
    let cues = &mut st.cues;
    // A stop forgets every animation, and the next play starts afresh.
    if st.playback == Playback::Stopped {
        cues.player.stop(&mut Stop(&mut st.audio));
    }
    for problem in problems {
        if cues.said.insert(problem.clone()) {
            st.log.warn(problem);
        }
    }
}

/// A list of sounds by name, read once, with its clips made ready.
fn list_of(cues: &mut Cues, game: &rk_vfs::Game, name: &str, problems: &mut Vec<String>) -> Arc<CueList> {
    if let Some(list) = cues.lists.get(name) {
        return list.clone();
    }
    let list = Arc::new(CueList::read(game, name));
    problems.extend(cues.clips.warm(game, &list));
    cues.lists.insert(name.to_owned(), list.clone());
    list
}

/// No animation sounds: the loops stop and the Timeline shows no cues.
fn forget(st: &mut State) {
    let cues = &mut st.cues;
    cues.cards.clear();
    cues.halves_played.clear();
    cues.head = Head::default();
    if !cues.player.is_empty() {
        cues.player.stop(&mut Stop(&mut st.audio));
    }
}

/// What stops the loops, by their ids alone.
struct Stop<'a>(&'a mut rk_audio::Engine);

impl Sink for Stop<'_> {
    type Id = SourceId;

    fn play(&mut self, _: &SoundCue, _: bool) -> Option<SourceId> {
        None
    }

    fn stop(&mut self, id: SourceId) {
        self.0.stop(id);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::ClipRef;
    use crate::sequence::After;
    use rk_chara::motion::Motion;

    /// A click from `at`, heard by `camera`'s ears: the left and right
    /// channels.
    fn heard_by(camera: &rk_render::Camera, at: Vec3, placement: rk_audio::Placement) -> (Vec<f32>, Vec<f32>) {
        use rk_audio::{Bus, Decoded, Mixer, PlayParams, Rolloff, Spatial};
        let mut m = Mixer::new();
        m.set_placement(placement);
        m.set_listener(listener(camera));
        let mut click = vec![0.0f32; 4800];
        click[100] = 1.0;
        let clip = Arc::new(Decoded {
            rate: 48_000,
            channels: 1,
            samples: click.into(),
        });
        m.play(
            clip,
            PlayParams {
                spatial: Some(Spatial {
                    position: at.into(),
                    min_distance: 1.0,
                    max_distance: 500.0,
                    rolloff: Rolloff::Logarithmic,
                }),
                ..PlayParams::new(Bus::Voices)
            },
        );
        let mut out = vec![0.0; 4800 * 2];
        m.render(&mut out, 2, 48_000);
        (
            out.iter().step_by(2).copied().collect(),
            out.iter().skip(1).step_by(2).copied().collect(),
        )
    }

    #[test]
    fn a_sound_on_screen_left_is_in_the_left_ear() {
        let peak = |s: &[f32]| s.iter().fold(0.0f32, |m, x| m.max(x.abs()));
        let onset = |s: &[f32]| s.iter().position(|x| x.abs() > 1e-3).unwrap();
        for yaw in [0.0f32, 0.7, 1.9, -2.5, 3.1] {
            for pitch in [0.0f32, 0.4, -0.3] {
                let orbit = crate::camera::Orbit {
                    target: Vec3::new(0.2, 1.1, -0.4),
                    yaw,
                    pitch,
                    distance: 2.5,
                    fov_y_deg: 23.0,
                };
                let camera = orbit.camera();
                // A point the renderer's view puts left of the centre.
                let view = glam::Mat4::look_at_lh(camera.eye, camera.target, camera.up);
                let at = view.inverse().transform_point3(Vec3::new(-1.0, 0.0, 1.5));
                let clip = glam::Mat4::perspective_lh(23f32.to_radians(), 1.6, 0.05, 50.0) * view;
                assert!(clip.project_point3(at).x < 0.0, "{yaw} {pitch}");
                for placement in [rk_audio::Placement::Game, rk_audio::Placement::Improved] {
                    let (l, r) = heard_by(&camera, at, placement);
                    assert!(
                        peak(&l) > 1.2 * peak(&r),
                        "{placement:?} {yaw} {pitch}: {} {}",
                        peak(&l),
                        peak(&r)
                    );
                    if placement == rk_audio::Placement::Improved {
                        assert!(onset(&l) < onset(&r), "{yaw} {pitch}: {} {}", onset(&l), onset(&r));
                    }
                }
            }
        }
    }

    const HER: ObjectId = ObjectId(7);

    /// OLoop sounds at a quarter and at three quarters of a pass; Idle
    /// starts a loop at its start and stops it half way.
    const LIST: &str = "3\tOLoop\t0\tcm_J_dan109_00\t0.25\t0\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_09\t0\t\t0\r\n\
        4\tOLoop\t1\tcf_j_kokan\t0.75\t0\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_09\t0\t\t0\r\n\
        0\tIdle\t2\th_nozoki\t0\t1\t1\tsound/data/se/h/00/00_00.unity3d\tkhse_19\t0\t\t0\r\n\
        1\tIdle\t2\th_nozoki\t0.5\t1\t0\tsound/data/se/h/00/00_00.unity3d\tkhse_19\t0\t\t0\r\n";

    fn clip(state: &str) -> ClipRef {
        let mut animation = crate::scene::Animation::maker_pose();
        animation.name = state.to_owned();
        animation.state = state.to_owned();
        animation.clip
    }

    fn card(start: f32, length: f32, state: &str) -> Card {
        Card::new(0, start, length, clip(state).into())
    }

    /// A looping motion of one empty clip, a second long.
    fn motion() -> Motion {
        use rk_unityfs::animation::AnimationClip;
        let clip = AnimationClip::from_parts(Vec::new(), Vec::new(), (30.0, Vec::new()), Vec::new(), 1.0, true);
        Motion::single(clip)
    }

    #[derive(Default)]
    struct Rec {
        next: u32,
        loops: Vec<u32>,
    }

    impl Sink for Rec {
        type Id = u32;
        fn play(&mut self, _: &SoundCue, looping: bool) -> Option<u32> {
            self.next += 1;
            if looping {
                self.loops.push(self.next);
            }
            Some(self.next)
        }
        fn stop(&mut self, id: u32) {
            self.loops.retain(|l| *l != id);
        }
    }

    /// A scene played as `tick` plays it, without the game: a frame at
    /// each of `times`, of play or (`false`) standing, as a pause, a scrub
    /// and a step are. Gives what fired, as the frame's time, the card and
    /// the cue's point, and how many loops sound after each frame.
    fn play(sequence: &Sequence, times: &[(f32, bool)], bounds: (f32, f32)) -> (Vec<(f32, u32, f32)>, Vec<usize>) {
        let list = CueList::parse(LIST);
        let m = motion();
        let mut player: Player<ObjectId, u32> = Player::new();
        let mut rec = Rec::default();
        let (mut fired, mut loops) = (Vec::new(), Vec::new());
        let mut head = Head::default();
        for &(now, playing) in times {
            if !playing {
                head.stand(now);
                loops.push(rec.loops.len());
                continue;
            }
            for step in head.play(now, bounds) {
                if step.cut {
                    player.stop(&mut rec);
                }
                let mut kept = Vec::new();
                if let Some((card, from, to)) = under(sequence, HER, &step) {
                    let (old, point) = (card.phase(&m, from), card.phase(&m, to));
                    let state = &card.clip.state;
                    for cue in player.cross(HER, "list", &list, state, old, point, &mut rec) {
                        fired.push((now, card.id, cue.at));
                    }
                    kept.push(HER);
                }
                player.retain(&kept, &mut rec);
            }
            loops.push(rec.loops.len());
        }
        (fired, loops)
    }

    /// Frames at 50 a second from `from` to `to`.
    fn frames(from: f32, to: f32) -> Vec<(f32, bool)> {
        let (a, b) = ((from * 50.0).round() as i32, (to * 50.0).round() as i32);
        (a..=b).map(|i| (i as f32 / 50.0, true)).collect()
    }

    /// What fired as (seconds to two places, card, point).
    fn heard(fired: &[(f32, u32, f32)]) -> Vec<(i32, u32, f32)> {
        fired
            .iter()
            .map(|(t, c, at)| ((t * 100.0).round() as i32, *c, *at))
            .collect()
    }

    #[test]
    fn sounds_fire_by_the_card_under_the_playhead_at_its_speed() {
        // The clip at its own speed for two seconds, then at half speed.
        let mut s = Sequence::default();
        let first = s.put_card(HER, "Her", card(0.0, 2.0, "OLoop"));
        let mut slow = card(2.0, 4.0, "OLoop");
        slow.speed = 0.5;
        let second = s.put_card(HER, "Her", slow);
        let (fired, _) = play(&s, &frames(0.0, 5.98), (0.0, 10.0));
        // Each sound on the first frame past its point: a pass a second
        // in the first card, every two seconds in the second.
        assert_eq!(
            heard(&fired),
            [
                (26, first, 0.25),
                (76, first, 0.75),
                (126, first, 0.25),
                (176, first, 0.75),
                (252, second, 0.25),
                (352, second, 0.75),
                (452, second, 0.25),
                (552, second, 0.75),
            ]
        );
    }

    #[test]
    fn a_card_starts_its_clip_where_it_is_set_to() {
        let mut s = Sequence::default();
        let mut late = card(1.0, 2.0, "OLoop");
        late.clip_in = 0.5;
        let id = s.put_card(HER, "Her", late);
        let (fired, _) = play(&s, &frames(0.0, 2.5), (0.0, 10.0));
        // Nothing before the card; the point behind its start waits for
        // the next pass.
        assert_eq!(heard(&fired), [(126, id, 0.75), (176, id, 0.25), (226, id, 0.75)]);
    }

    #[test]
    fn a_gap_is_silent_held_or_at_rest_and_ends_the_loops() {
        for after in [After::Hold, After::Rest] {
            let mut s = Sequence::default();
            let mut idle = card(0.0, 0.4, "Idle");
            idle.after = after;
            s.put_card(HER, "Her", idle);
            let next = s.put_card(HER, "Her", card(2.0, 1.0, "OLoop"));
            let (fired, loops) = play(&s, &frames(0.0, 2.5), (0.0, 10.0));
            // The loop starts in the card and ends with it, though the
            // point that stops it was never reached.
            assert_eq!(loops[5], 1, "{after:?}");
            assert_eq!(loops[19], 1, "{after:?}");
            assert!(loops[20..100].iter().all(|n| *n == 0), "{after:?}");
            // Nothing sounds until the next card.
            assert_eq!(heard(&fired)[1..], [(226, next, 0.25)], "{after:?}");
            assert_eq!(heard(&fired)[0], (2, 1, 0.0), "{after:?}");
        }
    }

    #[test]
    fn a_card_switched_off_is_silent() {
        let mut s = Sequence::default();
        let mut off = card(0.0, 2.0, "OLoop");
        off.off = true;
        s.put_card(HER, "Her", off);
        let on = s.put_card(HER, "Her", card(2.0, 1.0, "OLoop"));
        let (fired, _) = play(&s, &frames(0.0, 2.9), (0.0, 10.0));
        assert_eq!(heard(&fired), [(226, on, 0.25), (276, on, 0.75)]);
    }

    #[test]
    fn a_seek_fires_nothing_and_play_goes_on_from_it() {
        let mut s = Sequence::default();
        let a = s.put_card(HER, "Her", card(0.0, 2.0, "OLoop"));
        let b = s.put_card(HER, "Her", card(2.0, 2.0, "OLoop"));
        // Play to 0.3 s, a seek over a card's edge to 2.6 s, play on; then
        // a seek back to 0.6 s.
        let mut times = frames(0.0, 0.3);
        times.extend(frames(2.6, 2.8));
        times.extend(frames(0.6, 0.8));
        let (fired, _) = play(&s, &times, (0.0, 10.0));
        assert_eq!(heard(&fired), [(26, a, 0.25), (276, b, 0.75), (76, a, 0.75)]);
        // A scrub while it stands, then play from there: silent until a
        // point is passed in play.
        let mut times = frames(0.0, 0.1);
        times.extend([(0.5, false), (0.9, false), (1.3, false)]);
        times.extend(frames(1.32, 1.8));
        let (fired, _) = play(&s, &times, (0.0, 10.0));
        assert_eq!(heard(&fired), [(176, a, 0.75)]);
        // Play from where it stands, right on a point: the point sounds.
        let mut times = vec![(0.75, false)];
        times.extend(frames(0.76, 0.8));
        let (fired, _) = play(&s, &times, (0.0, 10.0));
        assert_eq!(heard(&fired), [(76, a, 0.75)]);
        // A pause holds the loops and play goes on; a time moved in the
        // pause ends them.
        let mut idle = Sequence::default();
        idle.put_card(HER, "Her", card(0.0, 4.0, "Idle"));
        let mut times = frames(0.0, 0.2);
        times.extend([(0.2, false), (0.2, false)]);
        times.extend(frames(0.22, 0.3));
        let (_, loops) = play(&idle, &times, (0.0, 10.0));
        assert!(loops[5..].iter().all(|n| *n == 1), "{loops:?}");
        let mut times = frames(0.0, 0.2);
        times.extend([(0.2, false), (0.3, false)]);
        times.extend(frames(0.32, 0.4));
        let (_, loops) = play(&idle, &times, (0.0, 10.0));
        assert_eq!(loops.last(), Some(&0), "{loops:?}");
        // A seek ends the loops that sound.
        let mut s = Sequence::default();
        s.put_card(HER, "Her", card(0.0, 4.0, "Idle"));
        let mut times = frames(0.0, 0.2);
        times.extend(frames(1.2, 1.3));
        let (_, loops) = play(&s, &times, (0.0, 10.0));
        assert_eq!((loops[10], loops[11]), (1, 0));
    }

    #[test]
    fn the_loop_range_goes_round_over_a_cards_edge_the_same_each_time() {
        let mut s = Sequence::default();
        let a = s.put_card(HER, "Her", card(0.0, 1.0, "OLoop"));
        let b = s.put_card(HER, "Her", card(1.0, 1.0, "OLoop"));
        // From 0.7 s to 1.3 s, three times round, as the clock does it:
        // past the end it is put back on the start.
        let round = frames(0.7, 1.3);
        let mut times = Vec::new();
        for _ in 0..3 {
            times.extend(round.iter().copied());
        }
        let (fired, _) = play(&s, &times, (0.7, 1.3));
        let once = [(76, a, 0.75), (126, b, 0.25)];
        assert_eq!(heard(&fired), [once, once, once].concat());
        // A point right on the range's end is passed by the stretch that
        // closes the round, in the card that stood there.
        let (fired, _) = play(&s, &[(0.74, true), (0.5, true)], (0.5, 0.75));
        assert_eq!(heard(&fired), []);
        let (fired, _) = play(&s, &[(0.74, true), (0.5, true)], (0.5, 0.76));
        assert_eq!(heard(&fired), [(50, a, 0.75)]);
    }
}
