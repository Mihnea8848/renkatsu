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
//!
//! Her animator state is that of the card her track shows. The game
//! looks the state up by name every frame and has no other rule for a
//! state that changes, so a card that starts changes her breathing as a
//! state does there: the next breath is picked from the new state's row,
//! a breath of another group cuts in at once and one of the same group
//! waits for the one playing. While a card's last pose is held she is
//! still in its state and breathes on, as she would in the game with the
//! animator standing in a state. Where the track shows no card (a gap
//! that leaves her at rest) she stops.
//!
//! The game draws its picks with `Guid.NewGuid()`, once every frame.
//! Here each character draws from a source seeded by her, the card and
//! the pass of its clip, so a scene played again over the same frames
//! picks the same breaths. Frames that fall at other times draw another
//! number of times, and the picks may differ.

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
    /// Each character's random source, and what it was seeded for: the
    /// card, the pass, and the count of times play started anew.
    rngs: HashMap<ObjectId, ((u32, i32, u32), Rng)>,
}

/// The seed of a character's picks through one pass of a card's clip.
pub(crate) fn seed(id: ObjectId, card: u32, pass: i32) -> u64 {
    // SplitMix64's finisher over the three, so near numbers give far seeds.
    let mut x =
        id.0.wrapping_mul(0x9e37_79b9_7f4a_7c15)
            .wrapping_add(u64::from(card).wrapping_mul(0xbf58_476d_1ce4_e5b9))
            .wrapping_add((pass as i64 as u64).wrapping_mul(0x94d0_49bb_1331_11eb));
    x ^= x >> 30;
    x = x.wrapping_mul(0xbf58_476d_1ce4_e5b9);
    x ^= x >> 27;
    x = x.wrapping_mul(0x94d0_49bb_1331_11eb);
    x ^ (x >> 31)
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

    /// A character's random source for a pass of a card's clip: seeded
    /// anew when the card or the pass is another, and when play started
    /// anew (`cuts` counts those: a start, a seek, the loop going round).
    fn rng(&mut self, id: ObjectId, card: u32, pass: i32, cuts: u32) -> &mut Rng {
        let key = (card, pass, cuts);
        let entry = self
            .rngs
            .entry(id)
            .or_insert_with(|| (key, Rng::new(seed(id, card, pass))));
        if entry.0 != key {
            *entry = (key, Rng::new(seed(id, card, pass)));
        }
        &mut entry.1
    }
}

/// The H position's half a character plays and her state, when she
/// breathes: a female half, with breathing on.
fn breathes(st: &State, id: ObjectId) -> Option<crate::cues::Played> {
    let settings = crate::voices::settings(st, id);
    if !settings.breathing {
        return None;
    }
    st.cues.halves_played.get(&id).filter(|p| p.half.female).cloned()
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
    let crate::cues::Played {
        half,
        state,
        card,
        pass,
    } = breathes(st, id)?;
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
    let cuts = st.cues.cuts;
    breather.tick(&frame, st.voices.breathing.rng(id, card, pass, cuts))
}

/// Forgets a character's breathing, so the next play starts afresh.
pub fn forget(st: &mut State, id: ObjectId) {
    st.voices.breathing.keys.remove(&id);
    st.voices.breathing.rngs.remove(&id);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_pass_of_a_card_draws_the_same_numbers_each_time_it_plays() {
        let id = ObjectId(7);
        let mut b = Breathing::default();
        let draw = |b: &mut Breathing, card, pass, cuts| -> Vec<usize> {
            (0..6).map(|_| b.rng(id, card, pass, cuts).below(1000)).collect()
        };
        let first = draw(&mut b, 3, 0, 1);
        // On through the pass: the source runs on.
        assert_ne!(draw(&mut b, 3, 0, 1), first);
        // Another pass, another card and another character draw otherwise.
        let next = draw(&mut b, 3, 1, 1);
        assert_ne!(next, first);
        assert_ne!(draw(&mut b, 4, 0, 1), first);
        assert_ne!(seed(ObjectId(8), 3, 0), seed(id, 3, 0));
        // The card again, and play started anew in the same pass: as the
        // first time.
        assert_eq!(draw(&mut b, 3, 0, 1), first);
        assert_ne!(draw(&mut b, 3, 0, 1), first);
        assert_eq!(draw(&mut b, 3, 0, 2), first);
        // Forgotten, as a stop does: as the first time.
        b.rngs.remove(&id);
        assert_eq!(draw(&mut b, 3, 0, 2), first);
    }
}
