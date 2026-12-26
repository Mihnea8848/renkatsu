// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's tables of what the male's part points at ([`crate::dan_look`]):
//! the lists in `h/list/lookatpenis`, written with MemoryPack.

use super::animations::{states_by_hash, texts, PREFIX};
use super::lists::Mp;
use anyhow::{bail, Context, Result};
use rk_vfs::Game;
use std::collections::HashMap;

/// Where a male points in one state: the state, the bone on her, empty for
/// none, and whether the tip is held at it.
pub type Look = (String, String, bool);

/// Each male controller's table, of the content `install` finds and of
/// packages in `game`.
pub fn tables(game: &Game, install: Option<&super::Install>) -> Vec<(String, Vec<Look>)> {
    let folder = "h/list/lookatpenis/";
    let mut found = Vec::new();
    if let Some(install) = install {
        found.extend(texts(&install.game, folder));
    }
    found.extend(texts(game, &format!("{PREFIX}{folder}")));
    let states = states_by_hash();
    found
        .into_iter()
        .filter_map(|(name, bytes)| Some((male_of(&name)?, read(&bytes, &states).ok()?)))
        .collect()
}

/// The controller a table is for: `sou_17` is `sou_m_17`'s, and
/// `3p_m2f_00_02` the second male's, `3p_m2f_m2_00`. A male among several
/// females has a table for each turn they can be taken in, of which the
/// first is for the parts as they are.
fn male_of(table: &str) -> Option<String> {
    let (mode, number) = table.split_once('_')?;
    Some(match number.split('_').collect::<Vec<_>>()[..] {
        [n] => format!("{mode}_m_{n}"),
        ["m2f", n, male] => format!("{mode}_m2f_m{}_{n}", male.trim_start_matches('0')),
        [kind, n, "00"] => format!("{mode}_{kind}_m_{n}"),
        _ => return None,
    })
}

fn read(bytes: &[u8], states: &HashMap<u32, String>) -> Result<Vec<Look>> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(1)?;
    let mut out = Vec::new();
    for _ in 0..r.i32()?.max(0) {
        let hash = r.i32()? as u32;
        r.members(5)?;
        // Which female, by number: the nearest is taken instead.
        r.i32()?;
        let bone = r.string()?;
        let held = r.take(1)?[0] != 0;
        r.take(1)?;
        // Each slider's shift of the bone: its number and three vectors.
        for _ in 0..r.i32()?.max(0) {
            r.take(40)?;
        }
        let state = states.get(&hash).with_context(|| format!("no state is {hash:#x}"))?;
        out.push((state.clone(), bone, held));
    }
    if r.i != bytes.len() {
        bail!("{} bytes are left after the states", bytes.len() - r.i);
    }
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_table_is_told_by_its_name() {
        assert_eq!(male_of("sou_17").as_deref(), Some("sou_m_17"));
        assert_eq!(male_of("3p_m2f_03_02").as_deref(), Some("3p_m2f_m2_03"));
        assert_eq!(male_of("5p_mf4_01_00").as_deref(), Some("5p_mf4_m_01"));
        assert_eq!(male_of("5p_mf4_01_03"), None);
    }

    #[test]
    fn every_table_is_of_a_known_part() {
        let Ok(install) = super::super::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let known: Vec<String> = super::super::animations::casts(&install.game, Some(&install))
            .into_iter()
            .flat_map(|(cast, _)| cast.counted)
            .collect();
        let states = states_by_hash();
        let mut read_all = 0;
        for (name, bytes) in texts(&install.game, "h/list/lookatpenis/") {
            let table = read(&bytes, &states).unwrap_or_else(|e| panic!("{name}: {e}"));
            assert!(!table.is_empty(), "{name}");
            if let Some(male) = male_of(&name) {
                assert!(known.contains(&male), "{name}: no part is {male}");
                read_all += 1;
            }
        }
        assert!(read_all > 100, "{read_all}");
    }
}
