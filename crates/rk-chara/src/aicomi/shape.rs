// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's body and face sliders. The machinery is Koikatsu's
//! (`ShapeInfoBase`: 25 keys per source, sampled linearly), so the slider
//! state is `crate::shape::ShapeSet`; only the tables are stored another
//! way (MemoryPack) and the rules are AiComi's own.
//!
//! Tables in `chara/list/customshape.unity3d`: `cf_anmShapeBody` and
//! `cf_anmShapeHead_00` (`AnimationKeyInfo.SaveData`: a dictionary from
//! source name to keys `{No, Pos, Rot, Scl}`), `cf_custombody` and
//! `cf_customhead` (`List<ShapeInfoData{No, Name, bool[3] Pos, Rot, Scl}>`).

use super::Install;
use crate::shape::{Channels, KeyTable, Rules, ShapeSet};
use anyhow::{anyhow, bail, Result};
use std::collections::HashMap;

pub const BODY_RULES: &str = include_str!("../../data/aicomi_shape_body.rules");
pub const HEAD_RULES: &str = include_str!("../../data/aicomi_shape_head.rules");

pub const TABLES: &str = "chara/list/customshape.unity3d";

struct Mp<'a> {
    b: &'a [u8],
    i: usize,
}

impl Mp<'_> {
    fn take(&mut self, n: usize) -> Result<&[u8]> {
        let s = self
            .b
            .get(self.i..self.i + n)
            .ok_or_else(|| anyhow!("slider table is cut short"))?;
        self.i += n;
        Ok(s)
    }
    fn u8(&mut self) -> Result<u8> {
        Ok(self.take(1)?[0])
    }
    fn i32(&mut self) -> Result<i32> {
        Ok(i32::from_le_bytes(self.take(4)?.try_into()?))
    }
    fn f32(&mut self) -> Result<f32> {
        Ok(f32::from_le_bytes(self.take(4)?.try_into()?))
    }
    fn string(&mut self) -> Result<String> {
        let h = self.i32()?;
        if h >= 0 {
            bail!("slider table: a UTF-16 string where UTF-8 was expected");
        }
        self.i32()?;
        Ok(String::from_utf8_lossy(self.take(!h as usize)?).into_owned())
    }
    fn members(&mut self, n: u8) -> Result<()> {
        let got = self.u8()?;
        if got != n {
            bail!("slider table: an object of {got} members where {n} were expected");
        }
        Ok(())
    }
}

/// `AnimationKeyInfo.SaveData`: source name to its keys.
pub fn key_table(bytes: &[u8]) -> Result<KeyTable> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(1)?;
    let n = r.i32()?;
    let mut keys = HashMap::new();
    for _ in 0..n.max(0) {
        let name = r.string()?;
        let k = r.i32()?;
        let mut list = Vec::with_capacity(k.max(0) as usize);
        for _ in 0..k.max(0) {
            r.members(4)?;
            r.i32()?;
            let mut ch: Channels = [0.0; 9];
            for c in ch.iter_mut() {
                *c = r.f32()?;
            }
            list.push(ch);
        }
        keys.insert(name, list);
    }
    Ok(KeyTable::from_map(keys))
}

/// `List<ShapeInfoData>`: slider, source and the channels it uses.
pub fn categories(bytes: &[u8]) -> Result<Vec<(usize, String, [bool; 9])>> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(1)?;
    let n = r.i32()?;
    let mut out = Vec::new();
    for _ in 0..n.max(0) {
        r.members(5)?;
        let no = r.i32()?;
        let name = r.string()?;
        let mut used = [false; 9];
        for g in 0..3 {
            if r.i32()? != 3 {
                bail!("slider table: a channel group is not three flags");
            }
            for a in 0..3 {
                used[g * 3 + a] = r.u8()? != 0;
            }
        }
        out.push((no.max(0) as usize, name, used));
    }
    Ok(out)
}

/// The slider set of a body or a head: `keys` names the key table in
/// `customshape.unity3d` (the list row's `ShapeAnime`).
pub fn load(install: &Install, keys: &str, head: bool) -> Result<ShapeSet> {
    let k = key_table(&install.text(TABLES, keys)?)?;
    let c = categories(&install.text(TABLES, if head { "cf_customhead" } else { "cf_custombody" })?)?;
    Ok(ShapeSet::from_rows(k, c))
}

pub fn body_rules() -> Rules {
    Rules::parse(BODY_RULES).expect("AiComi body rules parse")
}

pub fn head_rules() -> Rules {
    Rules::parse(HEAD_RULES).expect("AiComi head rules parse")
}

/// AiComi's body sliders (`BodyShapeIdx`) as Koikatsu counts its own, which
/// has width and depth where AiComi has one size. The wrist and the hand
/// come after Koikatsu's.
const COMMON: [&[usize]; 40] = [
    &[0],
    &[1],
    &[2, 3],
    &[4],
    &[5],
    &[6],
    &[7],
    &[8],
    &[9],
    &[10],
    &[],
    &[11],
    &[12],
    &[13],
    &[14],
    &[15],
    &[16],
    &[17],
    &[18],
    &[19],
    &[20],
    &[21],
    &[22],
    &[23],
    &[24],
    &[25],
    &[26],
    &[27],
    &[28, 29],
    &[30, 31],
    &[34],
    &[32, 33],
    &[35, 36],
    &[37],
    &[38],
    &[39, 40],
    &[41, 42],
    &[43],
    &[44],
    &[45],
];

/// The slider of the common order that stands for one of AiComi's.
pub fn common_slider(aicomi: usize) -> Option<usize> {
    COMMON.get(aicomi)?.first().copied()
}

/// A body's sliders in the common order.
pub fn common(body: &[f32]) -> Vec<f32> {
    let mut out = vec![0.5; 46];
    for (value, to) in body.iter().zip(COMMON) {
        for &i in to {
            out[i] = *value;
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::{Scene, Trs};
    use glam::Vec3;

    #[test]
    fn the_rule_files_parse() {
        body_rules();
        head_rules();
    }

    #[test]
    fn reads_keys_and_categories() {
        let mut b = vec![1u8];
        b.extend_from_slice(&1i32.to_le_bytes());
        let name = "cf_a_height";
        b.extend_from_slice(&(!(name.len() as i32)).to_le_bytes());
        b.extend_from_slice(&(name.len() as i32).to_le_bytes());
        b.extend_from_slice(name.as_bytes());
        b.extend_from_slice(&2i32.to_le_bytes());
        for (no, s) in [(0i32, 0.84f32), (1, 1.0)] {
            b.push(4);
            b.extend_from_slice(&no.to_le_bytes());
            for v in [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, s, s, s] {
                b.extend_from_slice(&f32::to_le_bytes(v));
            }
        }
        let keys = key_table(&b).unwrap();
        let mut c = vec![1u8];
        c.extend_from_slice(&1i32.to_le_bytes());
        c.push(5);
        c.extend_from_slice(&0i32.to_le_bytes());
        c.extend_from_slice(&(!(name.len() as i32)).to_le_bytes());
        c.extend_from_slice(&(name.len() as i32).to_le_bytes());
        c.extend_from_slice(name.as_bytes());
        for flags in [[0u8, 0, 0], [0, 0, 0], [1, 1, 1]] {
            c.extend_from_slice(&3i32.to_le_bytes());
            c.extend_from_slice(&flags);
        }
        let cats = categories(&c).unwrap();
        assert_eq!(cats[0].0, 0);
        assert_eq!(cats[0].2, [false, false, false, false, false, false, true, true, true]);
        let mut set = ShapeSet::from_rows(keys, cats);
        set.set(0, 0.5);
        let s = set.source(name).unwrap();
        assert!((s[6] - 0.92).abs() < 1e-6);
    }

    #[test]
    fn a_source_without_keys_reads_zero() {
        let rows = vec![(
            3,
            "cf_a_hit_bust_size2".to_string(),
            [false, false, false, false, false, false, true, true, true],
        )];
        let mut set = ShapeSet::from_rows(KeyTable::from_map(HashMap::new()), rows);
        set.set(3, 0.5);
        assert_eq!(set.source("cf_a_hit_bust_size2"), Some([0.0; 9]));
    }

    #[test]
    fn the_face_does_not_take_the_bodys_stretch() {
        for rules in [crate::shape::HEAD_RULES, HEAD_RULES] {
            let mut scene = Scene::default();
            let body = Trs {
                scale: Vec3::new(1.2, 1.1, 0.9),
                ..Default::default()
            };
            let head = scene.add_node("cf_s_head", None, body);
            let face = scene.add_node("cf_J_FaceBase", Some(head), Trs::default());
            let set = ShapeSet::from_rows(KeyTable::from_map(HashMap::new()), Vec::new());
            set.apply(&mut scene, head, &Rules::parse(rules).unwrap(), None);
            let (world, _) = scene.world();
            for axis in [world[face].x_axis, world[face].y_axis, world[face].z_axis] {
                assert!((axis.length() - 1.1).abs() < 1e-5);
            }
        }
    }
}
