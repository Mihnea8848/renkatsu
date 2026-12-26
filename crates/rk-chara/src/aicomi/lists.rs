// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's item lists (`ChaListData`, one text asset per category in the
//! bundles of `chara/list/characustom`). Each is MemoryPack: a member count
//! of 4, the category number, the distribution number, the list of key
//! types (`ChaListDefine.KeyType`) and a dictionary from row number to the
//! row's strings in the order of the keys.

use anyhow::{anyhow, bail, Result};
use std::collections::HashMap;

/// `ChaListDefine.KeyType` values used here (read from the game's interop
/// assembly).
pub mod key {
    pub const ID: i32 = 26;
    pub const KIND: i32 = 27;
    pub const LINE_MASK: i32 = 28;
    pub const MAIN_AB: i32 = 31;
    pub const MAIN_DATA: i32 = 32;
    pub const MAIN_MANIFEST: i32 = 33;
    pub const MAIN_TEX: i32 = 34;
    pub const MAIN_TEX02: i32 = 35;
    pub const MAIN_TEX02_AB: i32 = 36;
    pub const MAIN_TEX_AB: i32 = 37;
    pub const NAME: i32 = 42;
    pub const PARENT: i32 = 57;
    pub const NORMAL_DATA: i32 = 44;
    pub const SHAPE_ANIME: i32 = 61;
    pub const SHAPE_ANIME_AB: i32 = 138;
    pub const LAMP_TEX_AB: i32 = 102;
    pub const LAMP_TEX: i32 = 103;
    /// What a garment is besides its own slot: 2 for one that takes the
    /// next slot's place (a dress, a one-piece swimsuit).
    pub const COORDINATE: i32 = 7;
    /// 1 for a top worn without a bra.
    pub const NOT_BRA: i32 = 47;
    /// 1 for a bottom that hides the shorts.
    pub const HIDE_SHORTS: i32 = 105;
    /// Which states a garment has: 0 and 2 on, half off and off, 1 on and
    /// off, above that none.
    pub const STATE_TYPE: i32 = 62;
    /// What a garment's lower half does while the upper one is half off: 1
    /// stays, 2 goes along.
    pub const HALF_UNDRESS: i32 = 108;
    /// 1 for gloves the nails are hidden under.
    pub const NAIL_HIDE: i32 = 127;
    /// Which springs of the body a garment holds still: 1 the breasts, 2
    /// the hips.
    pub const NO_SHAKE: i32 = 128;
    /// 1 for a bottom a shirt's hem hangs wide over.
    pub const SKIRT_TYPE: i32 = 136;
    pub const COLOR_MASK_AB: i32 = 5;
    pub const COLOR_MASK_TEX: i32 = 6;
    /// An eye pattern's: whether the eye whites and the pupils show, which
    /// gag eye mesh does, and the pattern of the lids.
    pub const EYE_BASE: i32 = 10;
    pub const EYE_HITOMI: i32 = 13;
    pub const EYE_OBJ_NO: i32 = 20;
    pub const EYES_PTN: i32 = 22;
    /// A gag eye's picture and movement: the left eye's, the right eye's.
    pub const GAG_TEX_AB: [i32; 2] = [MAIN_TEX_AB, 116];
    pub const GAG_TEX: [i32; 2] = [MAIN_TEX, 117];
    pub const GAG_TILES: [i32; 2] = [118, 119];
    pub const GAG_SIZE_SPEED: [i32; 2] = [120, 121];
    pub const GAG_SIZE_WIDTH: [i32; 2] = [122, 123];
    pub const GAG_ANGLE_SPEED: [i32; 2] = [124, 125];
}

/// One table as stored.
#[derive(Debug, Clone)]
pub struct ListData {
    pub category: i32,
    pub distribution: i32,
    pub keys: Vec<i32>,
    pub rows: Vec<Vec<String>>,
}

pub(super) struct Mp<'a> {
    pub(super) b: &'a [u8],
    pub(super) i: usize,
}

impl Mp<'_> {
    /// The start of an object of `n` members.
    pub(super) fn members(&mut self, n: u8) -> Result<()> {
        let found = self.take(1)?[0];
        if found != n {
            bail!("an object of {found} members, not {n}");
        }
        Ok(())
    }
    pub(super) fn ints(&mut self) -> Result<Vec<i32>> {
        let n = self.i32()?;
        (0..n.max(0)).map(|_| self.i32()).collect()
    }
    pub(super) fn take(&mut self, n: usize) -> Result<&[u8]> {
        let s = self
            .b
            .get(self.i..self.i + n)
            .ok_or_else(|| anyhow!("list is cut short"))?;
        self.i += n;
        Ok(s)
    }
    pub(super) fn i32(&mut self) -> Result<i32> {
        Ok(i32::from_le_bytes(self.take(4)?.try_into()?))
    }
    /// MemoryPack string: -1 null, 0 empty, `~n` then the UTF-16 length
    /// and `n` UTF-8 bytes, or a positive UTF-16 length and its units.
    pub(super) fn string(&mut self) -> Result<String> {
        let h = self.i32()?;
        if h == -1 || h == 0 {
            return Ok(String::new());
        }
        if h < 0 {
            let n = !h as usize;
            self.i32()?;
            return Ok(String::from_utf8_lossy(self.take(n)?).into_owned());
        }
        let units: Vec<u16> = self
            .take(h as usize * 2)?
            .chunks_exact(2)
            .map(|c| u16::from_le_bytes([c[0], c[1]]))
            .collect();
        Ok(String::from_utf16_lossy(&units))
    }
}

impl ListData {
    pub fn parse(bytes: &[u8]) -> Result<Self> {
        let mut r = Mp { b: bytes, i: 0 };
        let members = r.take(1)?[0];
        if members != 4 {
            bail!("a list has {members} members, not 4");
        }
        let category = r.i32()?;
        let distribution = r.i32()?;
        let n = r.i32()?;
        let keys = (0..n.max(0)).map(|_| r.i32()).collect::<Result<Vec<_>>>()?;
        let rows_n = r.i32()?;
        let mut rows = Vec::new();
        for _ in 0..rows_n.max(0) {
            let _row_no = r.i32()?;
            let len = r.i32()?;
            rows.push((0..len.max(0)).map(|_| r.string()).collect::<Result<Vec<_>>>()?);
        }
        Ok(Self {
            category,
            distribution,
            keys,
            rows,
        })
    }
}

/// A row by its key types.
#[derive(Debug, Clone, Default)]
pub struct Row {
    pub values: HashMap<i32, String>,
}

impl Row {
    pub fn get(&self, key: i32) -> Option<&str> {
        self.values
            .get(&key)
            .map(String::as_str)
            .filter(|s| !s.is_empty() && *s != "0")
    }
    pub fn raw(&self, key: i32) -> Option<&str> {
        self.values.get(&key).map(String::as_str)
    }
    pub fn int(&self, key: i32) -> Option<i32> {
        self.raw(key)?.parse().ok()
    }
}

/// Every category, by number, then by item id. A later table's row wins.
#[derive(Default)]
pub struct Lists {
    pub categories: HashMap<i32, HashMap<i32, Row>>,
}

impl Lists {
    pub fn add(&mut self, list: &ListData) {
        let cat = self.categories.entry(list.category).or_default();
        for row in &list.rows {
            let values: HashMap<i32, String> = list.keys.iter().copied().zip(row.iter().cloned()).collect();
            let row = Row { values };
            if let Some(id) = row.int(key::ID) {
                cat.insert(id, row);
            }
        }
    }

    pub fn get(&self, category: i32, id: i32) -> Option<&Row> {
        self.categories.get(&category)?.get(&id)
    }
}

/// `ChaListDefine.CategoryNo` values used here.
pub mod category {
    pub const CHA_EYESET: i32 = 2;
    pub const BO_BODY: i32 = 99;
    pub const BO_HEAD: i32 = 100;
    pub const BO_HAIR_B: i32 = 101;
    pub const BO_HAIR_F: i32 = 102;
    pub const BO_HAIR_S: i32 = 103;
    pub const BO_HAIR_O: i32 = 104;
    /// Clothes slots in the card's order: top, bottom, bra, shorts, gloves,
    /// pantyhose, socks, shoes.
    pub const CLOTHES: [i32; 8] = [105, 106, 107, 108, 109, 110, 111, 112];
    pub const MT_EYEBROW: i32 = 406;
    pub const MT_EYE_WHITE: i32 = 407;
    pub const MT_EYE: i32 = 408;
    pub const MT_EYE_GRADATION: i32 = 409;
    pub const MT_EYE_HI_UP: i32 = 410;
    pub const MT_EYE_HI_DOWN: i32 = 411;
    pub const MT_EYELINE_UP: i32 = 412;
    pub const MT_EYELINE_DOWN: i32 = 413;
    pub const MT_EYEPIPIL: i32 = 417;
    pub const MT_EYELID: i32 = 418;
    pub const MT_RAMP: i32 = 432;
    pub const BO_NAIL: i32 = 425;
    pub const AO_NONE: i32 = 120;
    pub const AO_HAIR: i32 = 121;
}

#[cfg(test)]
mod tests {
    use super::*;

    fn s(out: &mut Vec<u8>, text: &str) {
        out.extend_from_slice(&(!(text.len() as i32)).to_le_bytes());
        out.extend_from_slice(&(text.chars().count() as i32).to_le_bytes());
        out.extend_from_slice(text.as_bytes());
    }

    #[test]
    fn reads_a_table_of_rows_by_key() {
        let mut b = vec![4u8];
        for v in [99i32, 0, 3, key::ID, key::NAME, key::MAIN_AB, 1, 0, 3] {
            b.extend_from_slice(&v.to_le_bytes());
        }
        s(&mut b, "1");
        s(&mut b, "体(女)");
        s(&mut b, "chara/body/body_00.unity3d");
        let list = ListData::parse(&b).unwrap();
        assert_eq!(list.category, 99);
        let mut lists = Lists::default();
        lists.add(&list);
        let row = lists.get(category::BO_BODY, 1).unwrap();
        assert_eq!(row.get(key::NAME), Some("体(女)"));
        assert_eq!(row.get(key::MAIN_AB), Some("chara/body/body_00.unity3d"));
    }
}
