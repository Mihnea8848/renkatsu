// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What a voice breathes in a position its lists do not have. Each set of
//! recordings ([`crate::recordings::Set`]) came with lists of its own
//! positions and states only, so in any other the voice takes the closest
//! one it knows. No game does this: which is closest is ours.

/// A position as one set of voices knows it.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct Known {
    pub mode: i32,
    pub id: i32,
    /// The voice kinds of its first and second female (`numMainVoiceID`,
    /// `numSubVoiceID`), -1 for none.
    pub voices: (i32, i32),
    /// The set has this very position, rather than one that stands in.
    pub own: bool,
}

impl Known {
    pub fn like(mode: i32, id: i32) -> Known {
        Known {
            mode,
            id,
            voices: (-1, -1),
            own: false,
        }
    }

    /// What a Koikatsu voice without breaths for a mode goes by instead:
    /// only some personalities have them for two partners or two women.
    pub(crate) fn plainer(self) -> Option<Known> {
        let (mode, id) = match (self.mode, self.id) {
            (8, 0) => (1, 1),
            (8, _) => (1, 7),
            (9, id) => (2, id),
            (5, _) => (3, 0),
            _ => return None,
        };
        Some(Known::like(mode, id))
    }
}

/// The AiComi position closest to one of Koikatsu's.
pub fn in_aicomi((mode, id): (i32, i32), oral: bool) -> Known {
    let (mode, id) = match mode {
        1 | 8 if !oral => (1, 1),
        1 => (1, 0),
        2 => (2, 0),
        3 => (3, 0),
        4 => (3, 17),
        5 => (4, 0),
        6 => (5, 2),
        7 => (5, 0),
        8 => (6, 1),
        9 if id == 2 => (6, 4),
        9 => (6, 0),
        _ => (0, 0),
    };
    Known::like(mode, id)
}

/// The Koikatsu position closest to one of AiComi's, by its mode, `kind`
/// and `voice` there.
pub fn in_koikatsu(mode: i32, kind: i32, voice: i32) -> Known {
    let (mode, id) = match (mode, kind) {
        (1, 0) => (1, 1),
        (1, _) => (1, 7),
        (2, _) => (2, 0),
        (3, 3 | 4) => (3, 0),
        (3, 1 | 7) => (2, 0),
        (3, 8) => (1, 7),
        (3, 0) if matches!(voice, 9 | 14) => (1, 7),
        (4, _) => (5, 0),
        (5, 1 | 2) => (6, 0),
        (5, _) => (7, 0),
        (6, 0) => (8, 0),
        (6, 2) => (8, 1),
        (6, _) if voice == 8 => (9, 2),
        (6, _) => (9, 0),
        (7, 1) => (6, 0),
        (7, _) => (7, 0),
        _ => (0, 0),
    };
    Known::like(mode, id)
}

/// States that mean the same, or near it: each with those that stand in for
/// it, the closest first.
const STATES: &[(&[&str], &[&str])] = &[
    (
        &["WIdle", "SIdle", "Stop_Idle", "Front_Dislikes", "Back_Dislikes"],
        &["Idle"],
    ),
    (&["Insert"], &["InsertIdle"]),
    (&["InsertIdle"], &["Insert", "WLoop"]),
    (&["MLoop"], &["WLoop", "M_Idle"]),
    (&["WLoop", "WAction", "Action"], &["WLoop", "M_Idle"]),
    (&["SLoop", "SAction"], &["SLoop", "M_Idle"]),
    (&["OLoop"], &["SLoop", "M_Idle"]),
    (&["In", "Loop", "Out", "Out_Loop"], &["Idle", "WLoop"]),
    (
        &["OrgasmS_IN", "WS_IN_Start", "WS_IN_Loop", "SS_IN_Start", "SS_IN_Loop"],
        &["OrgasmS_IN", "Orgasm", "OLoop", "SLoop", "M_Idle"],
    ),
    (
        &[
            "Orgasm",
            "OrgasmF_IN",
            "Orgasm_Start",
            "Orgasm_Loop",
            "WF_IN_Start",
            "WF_IN_Loop",
            "SF_IN_Start",
            "SF_IN_Loop",
        ],
        &["OrgasmF_IN", "Orgasm", "OLoop", "SLoop", "M_Idle"],
    ),
    (
        &["OrgasmM_IN", "M_IN_Start", "M_IN_Loop"],
        &["OrgasmM_IN", "M_IN_Loop", "Orgasm_IN", "SLoop"],
    ),
    (
        &["Orgasm_IN", "IN_Start", "IN_Loop"],
        &["Orgasm_IN", "IN_Start", "IN_Loop", "OrgasmM_IN", "SLoop"],
    ),
    (
        &["OrgasmM_OUT", "Orgasm_OUT", "M_OUT_Start", "M_OUT_Loop"],
        &["OrgasmM_OUT", "Orgasm_OUT", "M_OUT_Loop", "Orgasm", "SLoop"],
    ),
    (
        &["Orgasm_IN_A", "IN_A", "WS_IN_A", "SS_IN_A"],
        &["Orgasm_IN_A", "IN_A", "SS_IN_A", "Orgasm_A", "OUT_A"],
    ),
    (
        &["OrgasmM_OUT_A", "Orgasm_OUT_A", "OUT_A"],
        &["OrgasmM_OUT_A", "Orgasm_OUT_A", "OUT_A", "Orgasm_A"],
    ),
    (
        &["Orgasm_A", "Orgasm_B"],
        &["Orgasm_A", "Orgasm_IN_A", "IN_A", "OrgasmM_OUT_A", "OUT_A"],
    ),
    (
        &["Pull", "Drop"],
        &["Drop", "Pull", "OUT_A", "Orgasm_IN_A", "Orgasm_OUT_A"],
    ),
    (
        &["Oral_Idle_IN", "Oral_Idle"],
        &["Drink_IN", "Orgasm_OUT_A", "Orgasm_A"],
    ),
    (&["Drink_IN", "Vomit_IN"], &["Oral_Idle_IN", "Orgasm_OUT_A", "OUT_A"]),
    (&["Drink", "Vomit"], &["Drink_A", "Orgasm_OUT_A", "OUT_A"]),
    (&["Drink_A", "Vomit_A"], &["Orgasm_OUT_A", "OUT_A", "Orgasm_A"]),
];

/// The names a state may have in another set's lists, the closest first;
/// `caress` for a position of that mode.
pub fn states(state: &str, caress: bool) -> Vec<&str> {
    // Koikatsu's caress stands between touches in an idle state per place
    // touched, where AiComi's loops.
    let touched = ["M_Idle", "A_Idle", "S_Idle", "M_Touch", "A_Touch", "S_Touch"];
    if caress && (touched.contains(&state) || state.starts_with("K_")) {
        return vec![state, "WLoop", "M_Idle"];
    }
    // `D_` is AiComi's worn out, `A_` Koikatsu's twin for the other hole.
    let bare = state.strip_prefix("D_").or_else(|| state.strip_prefix("A_"));
    let bare = bare.unwrap_or(state);
    let near = STATES.iter().find(|(of, _)| of.contains(&bare));
    let mut out = vec![state, bare];
    out.extend(near.into_iter().flat_map(|(_, near)| near.iter().copied()));
    out.extend(["WLoop", "Idle", "M_Idle", "Loop"]);
    out
}

#[cfg(test)]
mod tests {
    use crate::breath::{Breather, Conditions, Experience, Frame, Heroine, Lists, Rng};
    use crate::recordings::Set;
    use rk_vfs::Game;
    use std::collections::{BTreeSet, HashMap};

    /// In any position of either game, in every state its clips have, either
    /// set of voices breathes: except where its own lists say to be silent.
    #[test]
    fn every_voice_breathes_in_every_position() {
        let Ok(game) = Game::open_user(&[]) else { return };
        let voices = [0, Set::Aicomi.voice(0)];
        if !voices.iter().all(|v| crate::recordings::has_clips(&game, *v)) {
            eprintln!("skipped: one of the games is not here");
            return;
        }
        let mut halves = crate::dan_look::Halves::read(&game);
        halves.add_aicomi(&game);
        let mut states: HashMap<String, BTreeSet<String>> = HashMap::new();
        let library = crate::animations::Library::read(&game);
        for entry in &library.entries {
            let controller = entry.position_controller().to_ascii_lowercase();
            let state = library.h_state(&controller, &entry.state).to_owned();
            states.entry(controller).or_default().insert(state);
        }
        let mut read = HashMap::new();
        let (mut silent, mut own, mut all) = (BTreeSet::new(), 0, 0);
        for (controller, half) in halves.iter().filter(|(_, h)| h.female) {
            let which = halves.female_number(controller).unwrap_or_default();
            for state in states.get(controller).into_iter().flatten() {
                for (voice, experience) in voices.iter().flat_map(|v| Experience::ALL.map(|e| (*v, e))) {
                    let known = half.known_to(Set::of(voice).0);
                    let key = (voice, known.mode, known.id);
                    let lists = read.entry(key).or_insert_with(|| Lists::read(&game, voice, known));
                    let frame = Frame {
                        lists,
                        state,
                        pass: 0,
                        conditions: Conditions::scene(lists.known.voices, which),
                        heroine: Heroine::of(experience),
                        speaking: false,
                        dt: 0.0,
                    };
                    all += 1;
                    if Breather::default().tick(&frame, &mut Rng::new(1)).is_none() {
                        match lists.known.own {
                            true => {
                                own += 1;
                                println!("OWN {key:?} {state} {which} {experience:?}");
                            }
                            false => _ = silent.insert((half.position.0, key, state.clone(), which)),
                        }
                    }
                }
            }
        }
        println!("{all} cases, {own} silent by their own lists");
        assert!(all > 10_000 && silent.is_empty(), "{}: {silent:?}", silent.len());
    }
}
