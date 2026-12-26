// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's tables of what holds what ([`crate::ties`]): the lists in
//! `h/list/ikinfo`, written with MemoryPack.

use super::animations::{texts, PREFIX};
use super::lists::Mp;
use crate::ties::{Hold, Shift, Table, Ties};
use anyhow::{bail, Result};
use glam::Vec3;
use rk_vfs::Game;

/// The bones a table's numbers from 8 on stand for
/// (`FrameCorrect.FrameNames`).
const BONES: [&str; 54] = [
    "cf_j_hips",
    "cf_j_spine01",
    "cf_j_spine02",
    "cf_j_spine03",
    "cf_j_neck",
    "cf_j_head",
    "cf_j_waist01",
    "cf_j_waist02",
    "cf_j_shoulder_L",
    "cf_j_shoulder_R",
    "cf_j_foot_L",
    "cf_j_toes_L",
    "cf_j_foot_R",
    "cf_j_toes_R",
    "cf_j_thumb01_L",
    "cf_j_thumb02_L",
    "cf_j_thumb03_L",
    "cf_j_index01_L",
    "cf_j_index02_L",
    "cf_j_index03_L",
    "cf_j_middle01_L",
    "cf_j_middle02_L",
    "cf_j_middle03_L",
    "cf_j_ring01_L",
    "cf_j_ring02_L",
    "cf_j_ring03_L",
    "cf_j_little01_L",
    "cf_j_little02_L",
    "cf_j_little03_L",
    "cf_j_thumb01_R",
    "cf_j_thumb02_R",
    "cf_j_thumb03_R",
    "cf_j_index01_R",
    "cf_j_index02_R",
    "cf_j_index03_R",
    "cf_j_middle01_R",
    "cf_j_middle02_R",
    "cf_j_middle03_R",
    "cf_j_ring01_R",
    "cf_j_ring02_R",
    "cf_j_ring03_R",
    "cf_j_little01_R",
    "cf_j_little02_R",
    "cf_j_little03_R",
    "cf_j_bust01_L",
    "cf_j_bust02_L",
    "cf_j_bust03_L",
    "cf_j_bust01_R",
    "cf_j_bust02_R",
    "cf_j_bust03_R",
    "k_f_handL_00",
    "k_f_handL_01",
    "k_f_handR_00",
    "k_f_handR_01",
];

/// The tables of the content `install` finds and of packages in `game`,
/// by the name of the part's controller. A male among several females has
/// one for each turn the females can be taken in; the first is the one
/// for the parts as they are.
pub fn tables(game: &Game, install: Option<&super::Install>) -> Vec<(String, Table)> {
    let folder = "h/list/ikinfo/";
    let mut found = texts(game, &format!("{PREFIX}{folder}"));
    if let Some(install) = install {
        found.extend(texts(&install.game, folder));
    }
    let numbers = |s: &str| s.split('_').rev().take_while(|p| p.parse::<u8>().is_ok()).count();
    let mut out = Vec::new();
    for (name, bytes) in found {
        let part = match numbers(&name) {
            0 | 1 => name.as_str(),
            _ => match name.strip_suffix("_00") {
                Some(part) => part,
                None => continue,
            },
        };
        if let Ok(table) = read(&bytes) {
            out.push((part.to_ascii_lowercase(), table));
        }
    }
    out
}

/// Reads a part's table: what it holds, by the state's name.
pub fn read(bytes: &[u8]) -> Result<Table> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(2)?;
    let mut out = Vec::new();
    for _ in 0..r.i32()?.max(0) {
        r.members(9)?;
        let name = r.string()?;
        r.take(8)?;
        let mut ties = Ties::default();
        for hold in &mut ties.holds {
            r.members(2)?;
            r.members(7)?;
            *hold = Hold {
                who: r.i32()?.max(0) as usize,
                spot: r.string()?,
                place: f32(&mut r)?,
                turn: f32(&mut r)?,
                ..Default::default()
            };
            // Weights that change while the state plays, which no list has.
            unused(&mut r, 2)?;
            unused(&mut r, 2)?;
            r.take(1)?;
            r.members(5)?;
            hold.toward = r.string()?;
            hold.bend = f32(&mut r)?;
            unused(&mut r, 0)?;
            unused(&mut r, 0)?;
            r.take(1)?;
        }
        // Which of the two weights of each limb are set at all.
        for _ in 0..r.i32()?.max(0) {
            let n = r.i32()?.max(0) as usize;
            r.take(n)?;
        }
        for _ in 0..r.i32()?.max(0) {
            r.members(5)?;
            let (number, who) = (r.i32()?, r.i32()?);
            for _ in 0..r.i32()?.max(0) {
                r.members(4)?;
                let slider = r.i32()?;
                let mut at = [Shift::default(); 3];
                for shift in &mut at {
                    r.members(2)?;
                    *shift = [vec3(&mut r)?, vec3(&mut r)?];
                }
                // By the order every body's sliders are kept in.
                if let Some(slider) = super::shape::common_slider(slider.max(0) as usize) {
                    ties.add(number, who, slider as i32, at, &BONES)?;
                }
            }
            unused(&mut r, 2)?;
            r.take(1)?;
        }
        r.take(4)?;
        out.push((name, ties));
    }
    r.take(1)?;
    if r.i != bytes.len() {
        bail!("{} bytes are left after the states", bytes.len() - r.i);
    }
    Ok(out)
}

fn f32(r: &mut Mp) -> Result<f32> {
    Ok(f32::from_bits(r.i32()? as u32))
}

fn vec3(r: &mut Mp) -> Result<Vec3> {
    Ok(Vec3::new(f32(r)?, f32(r)?, f32(r)?))
}

/// A list of `n` empty lists, or with 0 one empty list.
fn unused(r: &mut Mp, n: i32) -> Result<()> {
    let found = r.i32()?.max(0);
    if found != n {
        bail!("a list of {found}, not {n}");
    }
    for _ in 0..n {
        if r.i32()? > 0 {
            bail!("weights that change over time");
        }
    }
    Ok(())
}
