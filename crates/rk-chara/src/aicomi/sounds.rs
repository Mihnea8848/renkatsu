// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's tables of the sound effects of its positions
//! ([`crate::sound_cues`]): the lists in `h/list/sound/se`, written with
//! MemoryPack (`SEInfo.KeyInfo`).

use super::animations::{states_by_hash, texts, PREFIX};
use super::lists::Mp;
use crate::sound_cues::{Anchor, ClipRef, CueKind, CueList, SoundCue, Who};
use anyhow::{bail, Context, Result};
use rk_vfs::Game;
use std::collections::HashMap;

/// The table of that name, from packages in `game` or from AiComi's own
/// content; empty when neither has it.
pub fn list(game: &Game, name: &str) -> CueList {
    let folder = "h/list/sound/se/";
    let mut found = texts(game, &format!("{PREFIX}{folder}"));
    if let Ok(install) = super::shared() {
        found.extend(texts(&install.game, folder));
    }
    let table = found.iter().find(|(n, _)| n.eq_ignore_ascii_case(name));
    let read = table.and_then(|(_, bytes)| read(bytes, &states_by_hash()).ok());
    read.unwrap_or_default()
}

fn read(bytes: &[u8], names: &HashMap<u32, String>) -> Result<CueList> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(1)?;
    let mut states = Vec::new();
    for _ in 0..r.i32()?.max(0) {
        let hash = r.i32()? as u32;
        let state = names.get(&hash).with_context(|| format!("no state is {hash:#x}"))?;
        if r.take(1)?[0] == 255 {
            continue;
        }
        let rows = r.i32()?.max(0);
        let cues = (0..rows).map(|_| cue(&mut r, state)).collect::<Result<Vec<_>>>()?;
        states.push((state.clone(), cues.into_iter().flatten().collect()));
    }
    if r.i != bytes.len() {
        bail!("{} bytes are left after the states", bytes.len() - r.i);
    }
    Ok(CueList::from_states(states))
}

/// One sound; none for a row without a clip.
fn cue(r: &mut Mp, state: &str) -> Result<Option<SoundCue>> {
    r.members(11)?;
    let who = match r.i32()? {
        n @ 0.. => Who::Female(n as usize),
        // The toy on the map, whose place is hers.
        -1 => Who::Female(0),
        n => Who::Male((-2 - n) as usize),
    };
    // The game looks bones up by name whatever the case.
    let bone = r.string()?.replacen("cf_J_", "cf_j_", 1);
    let at = f32::from_bits(r.i32()? as u32);
    let looped = r.take(1)?[0] != 0;
    let kind = match (looped, r.i32()?) {
        (false, _) => CueKind::Once,
        (true, 0) => CueKind::LoopStop,
        (true, _) => CueKind::LoopStart,
    };
    // Whether its volume can be changed while it plays.
    r.take(1)?;
    let bundle = format!("{PREFIX}{}", r.string()?);
    let mut others = clips(r, &bundle)?;
    // Whether the next clips are for her with shorts on; else there are none.
    r.take(1)?;
    let over_shorts = clips(r, &bundle)?;
    // Which female's shorts count: always the first's.
    r.i32()?;
    if others.is_empty() {
        return Ok(None);
    }
    let clip = others.remove(0);
    Ok(Some(SoundCue {
        state: state.to_owned(),
        at,
        kind,
        clip,
        others,
        over_shorts,
        anchor: Anchor { who, bone },
    }))
}

fn clips(r: &mut Mp, bundle: &str) -> Result<Vec<ClipRef>> {
    let n = r.i32()?.max(0);
    let clip = |name| ClipRef {
        bundle: bundle.to_owned(),
        name,
    };
    (0..n).map(|_| Ok(clip(r.string()?))).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_table_reads_and_has_its_clips() {
        let Ok(install) = super::super::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let names = states_by_hash();
        let tables = texts(&install.game, "h/list/sound/se/");
        assert!(tables.len() > 30, "{}", tables.len());
        let mut clips = std::collections::HashSet::new();
        for (name, bytes) in &tables {
            let list = read(bytes, &names).unwrap_or_else(|e| panic!("{name}: {e}"));
            assert!(list.cues().all(|c| (0.0..=1.0).contains(&c.at)), "{name}");
            clips.extend(list.clips().into_iter().cloned());
        }
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let mut heard = crate::sound_cues::Clips::default();
        for clip in &clips {
            let read = heard.get(&game, clip);
            assert!(matches!(read, Ok(Some(_))), "{}: {:?}", clip.name, read.err());
        }
    }
}
