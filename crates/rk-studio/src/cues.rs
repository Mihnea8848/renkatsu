// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The sound effects of the game's H animations, played as the scene
//! plays (`rk_chara::sound_cues`) and shown on the Timeline.
//!
//! The game plays one list per H position, by the first female's animator
//! state and time, and places each sound at a bone of the male, the
//! female or the map. Here a character playing the female half of a
//! position the game lists drives its list; a male playing the male half
//! drives it only when no female in the scene plays the same position.
//! The male bones of a female's list are the male's who plays the same
//! position, the nearest when several do. A bone that is not there is
//! looked for on the character who drives the list, and else the sound
//! plays at that character's root. Map bones are not looked for; the
//! game plays a sound whose bone it cannot find at the world's origin, and
//! so do these.

use crate::scene::ObjectId;
use crate::state::{Playback, State};
use glam::Vec3;
use rk_audio::SourceId;
use rk_chara::dan_look::{Half, Halves};
use rk_chara::sound_cues::{Anchor, Clips, CueList, EngineSink, Player, Sink, SoundCue, Who};
use std::collections::{HashMap, HashSet};
use std::path::PathBuf;
use std::sync::Arc;

#[derive(Default)]
pub struct Cues {
    /// The H positions' halves and lists, and the content they were read
    /// from.
    halves: Option<(PathBuf, Arc<Halves>)>,
    lists: HashMap<String, Arc<CueList>>,
    /// The clips heard, decoded: the effects' and the voices'.
    pub(crate) clips: Clips,
    player: Player<ObjectId, SourceId>,
    /// The points of the cues of each character's animation that sounds,
    /// in its present state, for the Timeline's Sound row, each with the
    /// name of its sound.
    shown: HashMap<ObjectId, Vec<f32>>,
    names: HashMap<ObjectId, Vec<String>>,
    /// The half of an H position each character plays, and the state,
    /// with sounds or without: what the breathing reads.
    pub(crate) halves_played: HashMap<ObjectId, (Half, String)>,
    /// What was already said in the log.
    said: HashSet<String>,
}

impl Cues {
    /// The points, in passes, of the cues an animation of the character
    /// plays: none for a character whose animation has no sounds.
    pub fn points(&self, id: ObjectId) -> Option<&[f32]> {
        self.shown.get(&id).map(|v| v.as_slice())
    }

    /// The names of the sounds at `points`, in the same order.
    pub fn point_names(&self, id: ObjectId) -> Option<&[String]> {
        self.names.get(&id).map(|v| v.as_slice())
    }
}

/// A character whose animation is half of an H position with sounds.
struct Sounding {
    id: ObjectId,
    female: bool,
    position: (i32, i32),
    list: String,
    state: String,
    phase: Option<f32>,
}

/// One frame of the cues, after the characters were posed for it: the
/// play controls play them, a pause holds them, a stop ends them.
pub fn tick(st: &mut State) {
    let playing = st.playback == Playback::Playing;
    if let Some(live) = st.live.as_ref() {
        let camera = live.cam.orbit.camera();
        let forward = (camera.target - camera.eye).normalize_or_zero();
        let right = forward.cross(camera.up).normalize_or(Vec3::X);
        st.audio.set_listener(rk_audio::Listener {
            position: camera.eye.into(),
            right: right.into(),
        });
    }
    // Each character's first card, until sounds follow the cards.
    let animated: Vec<(ObjectId, crate::scene::ClipRef)> = st
        .doc
        .scene()
        .sequence
        .tracks
        .iter()
        .filter_map(|t| Some((t.object, &t.cards.first()?.clip)))
        .filter(|(_, a)| a.file.is_some() || !a.override_controller.is_empty())
        .map(|(id, a)| (id, a.clone()))
        .collect();
    let game = if animated.is_empty() || st.live.is_none() {
        None
    } else {
        st.content()
    };
    let Some(game) = game else {
        forget(st);
        return;
    };
    let mods = st.project.mods_dir();
    if st.cues.halves.as_ref().is_none_or(|(at, _)| *at != mods) {
        st.cues.halves = Some((mods, Arc::new(Halves::read(&game))));
        st.cues.lists.clear();
    }
    let halves = st.cues.halves.as_ref().map(|(_, h)| h.clone()).unwrap_or_default();
    let Some(live) = st.live.as_mut() else { return };
    let mut sounding = Vec::new();
    st.cues.halves_played.clear();
    for (id, a) in &animated {
        let Some((controller, state)) = live.h_half(&st.project, a) else {
            continue;
        };
        if let Some(half) = halves.of(&controller) {
            st.cues.halves_played.insert(*id, (half.clone(), state.clone()));
        }
        let Some(half) = halves.of(&controller).filter(|h| !h.sounds.is_empty()) else {
            continue;
        };
        sounding.push(Sounding {
            id: *id,
            female: half.female,
            position: half.position,
            list: half.sounds.clone(),
            state,
            phase: live.phase(*id),
        });
    }
    let muted: HashSet<ObjectId> = sounding
        .iter()
        .map(|s| s.id)
        .filter(|id| crate::voices::settings(st, *id).sounds_off)
        .collect();
    let drives = |s: &Sounding| s.female || !sounding.iter().any(|o| o.female && o.position == s.position);
    let drivers: Vec<&Sounding> = sounding.iter().filter(|s| drives(s)).collect();
    let live = st.live.as_ref().expect("checked above");
    let cues = &mut st.cues;
    let mut problems = Vec::new();
    cues.shown.clear();
    cues.names.clear();
    let mut kept = Vec::new();
    for d in &drivers {
        let list = cues
            .lists
            .entry(d.list.clone())
            .or_insert_with(|| {
                let list = Arc::new(CueList::read(&game, &d.list));
                problems.extend(cues.clips.warm(&game, &list));
                list
            })
            .clone();
        cues.shown.insert(d.id, list.of_state(&d.state).map(|c| c.at).collect());
        cues.names
            .insert(d.id, list.of_state(&d.state).map(|c| c.clip.name.clone()).collect());
        let Some(phase) = d.phase else { continue };
        // Her sounds muted: the row still shows them, and nothing plays.
        if muted.contains(&d.id) {
            continue;
        }
        // Her partner: the nearest male playing the same position.
        let root = |id: ObjectId| live.bone_position(id, None).unwrap_or_default();
        let partner = sounding
            .iter()
            .filter(|o| !o.female && o.position == d.position && o.id != d.id)
            .min_by(|a, b| {
                let here = root(d.id);
                root(a.id).distance(here).total_cmp(&root(b.id).distance(here))
            })
            .map(|o| o.id);
        let (male, female) = if d.female {
            (partner, Some(d.id))
        } else {
            (Some(d.id), None)
        };
        let driver = d.id;
        let place = |anchor: &Anchor| -> [f32; 3] {
            let whose = match anchor.who {
                Who::Male => male,
                Who::Female => female,
                Who::Map => return [0.0; 3],
            };
            whose
                .and_then(|id| live.bone_position(id, Some(&anchor.bone)))
                .or_else(|| live.bone_position(driver, Some(&anchor.bone)))
                .or_else(|| live.bone_position(driver, None))
                .unwrap_or_default()
                .into()
        };
        let mut sink = EngineSink {
            engine: &mut st.audio,
            game: &game,
            clips: &mut cues.clips,
            place,
            problems: Vec::new(),
        };
        cues.player
            .tick(d.id, &d.list, &list, &d.state, phase, playing, &mut sink);
        problems.append(&mut sink.problems);
        kept.push(d.id);
    }
    // A stop forgets every animation, and the next play starts afresh.
    if st.playback == Playback::Stopped {
        kept.clear();
    }
    cues.player.retain(&kept, &mut Stop(&mut st.audio));
    for problem in problems {
        if cues.said.insert(problem.clone()) {
            st.log.warn(problem);
        }
    }
}

/// No animation sounds: the loops stop and the Timeline shows no cues.
fn forget(st: &mut State) {
    let cues = &mut st.cues;
    cues.shown.clear();
    cues.names.clear();
    cues.halves_played.clear();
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
