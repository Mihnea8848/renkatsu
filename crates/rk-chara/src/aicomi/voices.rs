// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's breathing lists (`h/list/sound/voice/hbreath`, written with
//! MemoryPack), read into the rows [`crate::breath`] plays by: a pattern
//! list per mode and sheet of positions (`HBreathPattern_<mode>_<sheet>`),
//! and three lists of clips per personality (`HBreath_c<NN>`).

use super::animations::{states_by_hash, texts_named, PREFIX, STATES};
use super::lists::Mp;
use crate::breath::{Breath, Column, Group, Link, Patterns, PersonalityBreaths, StateRow};
use crate::sound_cues::ClipRef;
use anyhow::{bail, Result};
use rk_unityfs::class;
use rk_vfs::Game;
use std::collections::{BTreeMap, HashMap, HashSet};

const PATTERNS: &str = "h/list/sound/voice/hbreath/breathpattern/";
const BREATHS: &str = "h/list/sound/voice/hbreath/breath/";

/// How many phases the lists of clips have ([`crate::breath`]).
const PHASES: usize = 5;

/// Which of a personality's lists of clips a sheet plays from: the common
/// one, or one of the two for the special positions (`CheckSheet`).
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Hash)]
pub enum Clips {
    #[default]
    Common,
    Special(u8),
}

impl Clips {
    fn of_sheet(mode: i32, sheet: i32) -> Clips {
        match (mode, sheet) {
            (3, 4) => Clips::Special(0),
            (3, 8 | 9) => Clips::Special(1),
            _ => Clips::Common,
        }
    }

    fn file(self, folder: &str) -> String {
        match self {
            Clips::Common => format!("HBreath_{folder}"),
            Clips::Special(n) => format!("HBreath_{folder}_{n:02}"),
        }
    }
}

/// The lists under a folder whose name `wanted` takes: those of packages
/// in `game`, then those of AiComi's own content.
pub(super) fn files(game: &Game, folder: &str, wanted: impl Fn(&str) -> bool) -> Vec<(String, Vec<u8>)> {
    let mut found = texts_named(game, &format!("{PREFIX}{folder}"), &wanted);
    if let Ok(install) = super::shared() {
        found.extend(texts_named(&install.game, folder, &wanted));
    }
    found
}

/// The pattern list a position is in, and which clips it plays; empty for
/// one in none.
pub fn patterns(game: &Game, mode: i32, id: i32) -> (Patterns, Clips) {
    let sheets = sheets(game, mode);
    let has = |rows: &[StateRow]| {
        let mut groups = rows.iter().flat_map(|r| &r.groups);
        groups.any(|g| g.positions.contains(&id))
    };
    match sheets.into_iter().find(|(_, rows)| has(rows)) {
        Some((sheet, rows)) => (Patterns::from_phases(rows), Clips::of_sheet(mode, sheet)),
        None => Default::default(),
    }
}

/// The sheets of a mode. A later file's row adds to an earlier one's, and
/// its groups replace those of the same id.
fn sheets(game: &Game, mode: i32) -> BTreeMap<i32, Vec<StateRow>> {
    let prefix = format!("HBreathPattern_{mode:02}_");
    let names = states_by_hash();
    type Merged = (StateRow, BTreeMap<i32, Group>);
    let mut sheets: BTreeMap<i32, BTreeMap<_, Merged>> = BTreeMap::new();
    for (name, bytes) in files(game, PATTERNS, |n| n.starts_with(&prefix)) {
        let Some(sheet) = name.strip_prefix(&prefix).and_then(|s| s.parse().ok()) else {
            continue;
        };
        let rows = sheets.entry(sheet).or_default();
        for (row, groups) in read_patterns(&bytes, &names).unwrap_or_default() {
            let key = (row.who, row.phase, row.state.clone());
            let kept = rows.entry(key).or_default();
            kept.0 = row;
            kept.1.extend(groups);
        }
    }
    let whole = |(mut row, groups): Merged| {
        row.groups = groups.into_values().collect();
        row
    };
    sheets
        .into_iter()
        .map(|(sheet, rows)| (sheet, rows.into_values().map(whole).collect()))
        .collect()
}

type Row = (StateRow, Vec<(i32, Group)>);

fn read_patterns(bytes: &[u8], names: &HashMap<u32, String>) -> Result<Vec<Row>> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(1)?;
    let mut out = Vec::new();
    for _ in 0..r.i32()?.max(0) {
        r.members(8)?;
        let who = r.i32()?.max(0) as usize;
        let phase = r.i32()?.max(0) as usize;
        let state = names.get(&(r.i32()? as u32)).cloned();
        let once = r.i32()? == 1;
        // Whether it may cut a line: nothing cuts one here.
        r.i32()?;
        let face_every = (r.i32()? as f32, r.i32()? as f32);
        let mut groups = Vec::new();
        for _ in 0..r.i32()?.max(0) {
            r.members(4)?;
            let id = r.i32()?;
            let group = Group {
                positions: r.ints()?,
                column: Column::Phase(phase),
                conditions: r.ints()?.into_iter().filter_map(condition).collect(),
                breaths: r.ints()?,
                link: Link::default(),
            };
            groups.push((id, group));
        }
        if let Some(state) = state {
            let row = StateRow {
                state,
                who,
                phase,
                once,
                face_every,
                ..StateRow::default()
            };
            out.push((row, groups));
        }
    }
    done(&r)?;
    Ok(out)
}

/// A condition as [`crate::breath::Conditions`] numbers it; none for one
/// that holds in any scene without the game's own play.
fn condition(n: i32) -> Option<i32> {
    match n {
        0 => Some(1),
        1 => Some(0),
        8 => Some(4),
        9 => Some(5),
        // She has to go, touches herself on entering, or changes position.
        5 | 10 | 12 => Some(90),
        _ => None,
    }
}

fn done(r: &Mp) -> Result<()> {
    if r.i != r.b.len() {
        bail!("{} bytes are left", r.b.len() - r.i);
    }
    Ok(())
}

/// The breaths of a voice's folder, without those whose clip the game does
/// not have.
pub fn breaths(game: &Game, folder: &str, clips: Clips) -> PersonalityBreaths {
    let file = clips.file(folder);
    let mut phases = vec![BTreeMap::new(); PHASES];
    for (_, bytes) in files(game, BREATHS, |n| n.eq_ignore_ascii_case(&file)) {
        for (kept, found) in phases.iter_mut().zip(read_breaths(&bytes).unwrap_or_default()) {
            kept.extend(found);
        }
    }
    let mut there = ClipNames::default();
    for phase in &mut phases {
        phase.retain(|_, b: &mut Breath| there.has(game, &b.bundle, &b.clip));
    }
    PersonalityBreaths::from_phases(phases)
}

/// The clips each bundle holds, read once: the lists name some that the
/// game does not have.
#[derive(Default)]
pub(super) struct ClipNames(HashMap<String, HashSet<String>>);

impl ClipNames {
    pub fn has(&mut self, game: &Game, bundle: &str, clip: &str) -> bool {
        if !self.0.contains_key(bundle) {
            self.0.insert(bundle.to_owned(), clip_names(game, bundle));
        }
        self.0[bundle].contains(clip)
    }
}

/// The names of a bundle's clips.
pub(super) fn clip_names(game: &Game, bundle: &str) -> HashSet<String> {
    let Ok(place) = super::animations::place(game, bundle) else {
        return HashSet::new();
    };
    let mut names = HashSet::new();
    for bundle in place.game().assets.bundles(place.bundle()) {
        for file in &bundle.files {
            let clips = file.sf.objects_of(class::AUDIO_CLIP);
            names.extend(clips.filter_map(|info| file.sf.name(info)));
        }
    }
    names
}

fn read_breaths(bytes: &[u8]) -> Result<Vec<BTreeMap<i32, Breath>>> {
    let mut r = Mp { b: bytes, i: 0 };
    let tables = tables(&mut r, |r, id| {
        r.members(7)?;
        let breath = Breath {
            id,
            bundle: format!("{PREFIX}{}", r.string()?),
            clip: r.string()?,
            group: r.i32()?,
            text: String::new(),
            absolute: false,
            faces: Vec::new(),
        };
        // Whether a short breath may cut it, and whether she has to go.
        r.take(2)?;
        faces(r)?;
        faces(r)?;
        Ok(breath)
    })?;
    done(&r)?;
    Ok(tables)
}

/// A list's tables by phase, each of rows by id.
pub(super) fn tables<T>(r: &mut Mp, mut row: impl FnMut(&mut Mp, i32) -> Result<T>) -> Result<Vec<BTreeMap<i32, T>>> {
    r.members(1)?;
    let n = r.i32()?.max(0);
    (0..n)
        .map(|_| {
            r.members(1)?;
            let rows = r.i32()?.max(0);
            (0..rows)
                .map(|_| {
                    let id = r.i32()?;
                    Ok((id, row(r, id)?))
                })
                .collect()
        })
        .collect()
}

/// Passes over a row's faces, which are not used: 17 numbers and flags,
/// always as long.
pub(super) fn faces(r: &mut Mp) -> Result<()> {
    const LONG: usize = 122;
    for _ in 0..r.i32()?.max(0) {
        if r.take(1)?[0] != 255 {
            r.take(LONG)?;
        }
    }
    Ok(())
}

/// The breaths of one mode and phase of a voice, each with the state it is
/// for, in English.
pub struct Shelf {
    pub mode: i32,
    pub phase: usize,
    pub breaths: Vec<(String, ClipRef)>,
}

/// Every breath of a voice's folder by what it is for, each clip once in a
/// shelf.
pub fn shelves(game: &Game, folder: &str) -> Vec<Shelf> {
    let mut lists: HashMap<Clips, PersonalityBreaths> = HashMap::new();
    let mut out = Vec::new();
    for mode in 0..=7 {
        let mut phases: [Vec<(String, ClipRef)>; PHASES] = Default::default();
        for (sheet, rows) in sheets(game, mode) {
            let clips = Clips::of_sheet(mode, sheet);
            let list = lists.entry(clips).or_insert_with(|| breaths(game, folder, clips));
            for row in &rows {
                let bare = row.state.trim_start_matches("D_");
                let label = STATES.iter().find(|(s, _)| *s == bare).map_or(bare, |(_, l)| l);
                let ids = row.groups.iter().flat_map(|g| &g.breaths);
                for breath in ids.filter_map(|id| list.get(row.phase, *id)) {
                    let (shelf, clip) = (&mut phases[row.phase], breath.clip_ref());
                    if !shelf.iter().any(|(_, c)| *c == clip) {
                        shelf.push((label.to_owned(), clip));
                    }
                }
            }
        }
        for (phase, breaths) in phases.into_iter().enumerate() {
            if !breaths.is_empty() {
                out.push(Shelf { mode, phase, breaths });
            }
        }
    }
    out
}

/// What a phase is called.
pub fn phase_label(phase: usize) -> &'static str {
    [
        "Inexperienced",
        "Experienced",
        "Very experienced",
        "Worn out",
        "Very experienced, worn out",
    ][phase.min(4)]
}

/// Whether AiComi's recordings are on this computer.
pub fn installed() -> bool {
    super::default_dir().join("lib/sound/r/pcm").is_dir()
}

/// Whether a voice's clips are there to be heard, without opening AiComi.
pub fn has_clips(game: &Game, folder: &str) -> bool {
    let of = format!("sound/r/pcm/{folder}/");
    let given = format!("{PREFIX}{of}");
    super::default_dir().join("lib").join(&of).is_dir()
        || game.assets.index.bundles.keys().any(|b| b.starts_with(&given))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::breath::{Breather, Conditions, Experience, Frame, Heroine, Lists, Rng};
    use crate::recordings::Set;
    use crate::stand_in::Known;

    fn game() -> Option<Game> {
        super::super::shared().ok()?;
        Game::open_user(&[]).ok()
    }

    #[test]
    fn a_state_that_passes_breathes_once_and_each_woman_by_her_own_row() {
        let Some(game) = game().filter(|g| has_clips(g, "c00")) else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let known = Known {
            own: true,
            ..Known::like(5, 0)
        };
        let lists = Lists::read(&game, Set::Aicomi.voice(0), known);
        let frame = |state, pass, main, speaking| Frame {
            lists: &lists,
            state,
            pass,
            conditions: Conditions::scene((-1, -1), main),
            heroine: Heroine::of(Experience::Experienced),
            speaking,
            dt: 0.0,
        };
        let mut rng = Rng::new(1);
        let mut her = Breather::default();
        assert!(her.tick(&frame("OrgasmF_IN", 0, 0, false), &mut rng).is_some());
        assert!(her.tick(&frame("OrgasmF_IN", 0, 0, false), &mut rng).is_none());
        assert!(her.tick(&frame("OrgasmF_IN", 1, 0, false), &mut rng).is_some());
        for _ in 0..5 {
            assert!(her.tick(&frame("WLoop", 0, 0, false), &mut rng).is_some());
            assert!(her.tick(&frame("WLoop", 0, 0, true), &mut rng).is_none());
        }
        let mut picks = |main| -> std::collections::BTreeSet<i32> {
            let mut pick = || Breather::default().tick(&frame("Insert", 0, main, false), &mut rng);
            (0..50).filter_map(|_| pick()).map(|p| p.breath.id).collect()
        };
        assert_ne!(picks(0), picks(1));
    }
}
