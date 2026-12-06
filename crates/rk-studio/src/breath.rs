// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The breathing of characters playing the female half of an H position
//! (`rk_chara::breath`), through their voice slot, so that the mouth
//! follows it as it follows a line.
//!
//! What the game reads from its own H logic and save data is set as a
//! scene without that logic has it: her gauge at the start of a scene, no
//! hand, kiss or item, slow motion, the first female. Her experience is
//! the scene's choice per character (Experienced unless set), with the
//! save data it implies (`Heroine::of`). Breathing goes on only while the
//! scene plays and its sounds are on; a pause holds it, a stop ends it,
//! and a line from the play list or a Voice key takes the mouth from it.

use crate::scene::ObjectId;
use crate::state::State;
use rk_chara::breath::{Breather, Conditions, Frame, Heroine, Patterns, PersonalityBreaths, Rng};
use std::collections::HashMap;
use std::path::PathBuf;
use std::sync::Arc;

#[derive(Default)]
pub struct Breathing {
    /// The content the lists were read from.
    at: Option<PathBuf>,
    patterns: HashMap<i32, Arc<Patterns>>,
    personal: HashMap<(i64, i32), Arc<PersonalityBreaths>>,
    /// The personality and mode each character breathes in: a change
    /// starts her afresh, as a new H scene does.
    keys: HashMap<ObjectId, (i64, i32)>,
    rng: Rng,
}

impl Breathing {
    fn lists(
        &mut self,
        game: &rk_vfs::Game,
        at: PathBuf,
        personality: i64,
        mode: i32,
    ) -> (Arc<Patterns>, Arc<PersonalityBreaths>) {
        if self.at.as_ref() != Some(&at) {
            self.patterns.clear();
            self.personal.clear();
            self.at = Some(at);
        }
        let patterns = self
            .patterns
            .entry(mode)
            .or_insert_with(|| Arc::new(Patterns::read(game, mode)))
            .clone();
        let personal = self
            .personal
            .entry((personality, mode))
            .or_insert_with(|| {
                let name = rk_chara::breath::personality_name(personality);
                Arc::new(PersonalityBreaths::read(game, &name, mode))
            })
            .clone();
        (patterns, personal)
    }
}

/// The H position's half a character plays and her state, when she
/// breathes: a female half, with breathing on.
fn breathes(st: &State, id: ObjectId) -> Option<(rk_chara::dan_look::Half, String)> {
    let settings = crate::voices::settings(st, id);
    if !settings.breathing {
        return None;
    }
    st.cues.halves_played.get(&id).filter(|(h, _)| h.female).cloned()
}

/// The characters that breathe now.
pub fn breathers(st: &State) -> Vec<ObjectId> {
    let mut ids: Vec<ObjectId> = st
        .cues
        .halves_played
        .keys()
        .copied()
        .filter(|id| breathes(st, *id).is_some())
        .collect();
    ids.sort_by_key(|id| id.0);
    ids
}

/// One frame of a character's breathing while the scene plays: picks the
/// next breath when her mouth is free and plays it in her voice. Gives
/// the breath that started.
pub fn tick(
    st: &mut State,
    id: ObjectId,
    breather: &mut Breather,
    speaking: bool,
    dt: f32,
) -> Option<rk_chara::breath::Pick> {
    if !st.audio.is_enabled() {
        return None;
    }
    let (half, state) = breathes(st, id)?;
    // The voice's personality, as chosen in the scene, else her own.
    let personality = match crate::voices::personality(st, id) {
        Some(p) => p,
        None => crate::voices::personality_and_pitch(st, id).0,
    };
    let game = st.content()?;
    let mode = half.position.0;
    let key = (personality, mode);
    let at = st.project.mods_dir();
    let breathing = &mut st.voices.breathing;
    if breathing.keys.insert(id, key) != Some(key) {
        breather.reset();
    }
    let (patterns, personal) = breathing.lists(&game, at, personality, mode);
    let experience = crate::voices::settings(st, id).experience;
    let frame = Frame {
        patterns: &patterns,
        breaths: &personal,
        state: &state,
        position: half.listed,
        conditions: Conditions::scene(half.voices),
        heroine: Heroine::of(experience),
        speaking,
        dt,
    };
    breather.tick(&frame, &mut st.voices.breathing.rng)
}

/// Forgets a character's breathing, so the next play starts afresh.
pub fn forget(st: &mut State, id: ObjectId) {
    st.voices.breathing.keys.remove(&id);
}
