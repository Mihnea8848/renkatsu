// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Renkatsu's own character files (`.rkchara`): a picture of the character
//! with who they are, the outfits put on them and the card they were
//! imported from inside it (`rk_asset::picture`).
//!
//! The card stays as it was, so that a better importer reads more of it one
//! day, except for the id of the person who made it.

use super::{Card, Outfit, Wear};
use crate::coordinate_file::Parts;
use crate::profile::Profile;
use anyhow::{ensure, Context, Result};
use rk_asset::picture;
use serde::{Deserialize, Serialize};
use std::collections::BTreeMap;
use std::hash::{BuildHasher, Hasher};

/// The extension of a character file.
pub const EXTENSION: &str = "rkchara";
/// The version of [`Sheet`] this build writes and the newest it reads.
const FORMAT: u32 = 1;
const SHEET: &str = "character.toml";
const CARD: &str = "card";
const OUTFITS: &str = "outfits";
/// What the names of the outfit files begin with.
const OUTFIT: &str = "outfit/";

/// What a character file says itself, beside the card in it.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Sheet {
    pub format: u32,
    /// The character's own, which renaming does not change.
    pub id: String,
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub made_by: String,
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub notes: String,
    #[serde(default)]
    pub male: bool,
    pub profile: Profile,
    /// The outfit files put on the card's outfits, in their order.
    #[serde(default, rename = "worn", skip_serializing_if = "Vec::is_empty")]
    worn: Vec<Worn>,
    /// What the studio keeps with the character.
    #[serde(default, skip_serializing_if = "toml::Table::is_empty")]
    pub studio: toml::Table,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
struct Worn {
    /// The name of its chunk.
    file: String,
    outfit: usize,
    #[serde(flatten)]
    parts: Parts,
}

impl Sheet {
    pub fn new(profile: Profile) -> Self {
        let random = || std::collections::hash_map::RandomState::new().build_hasher().finish();
        Self {
            format: FORMAT,
            id: format!("{:016x}{:016x}", random(), random()),
            made_by: String::new(),
            notes: String::new(),
            male: profile.male,
            profile,
            worn: Vec::new(),
            studio: toml::Table::new(),
        }
    }
}

/// What a file adds to the card in it.
pub(super) struct Own {
    sheet: Sheet,
    /// The card, another one it is dressed from, and the outfit files.
    files: BTreeMap<String, Vec<u8>>,
    /// That other card, until the character is dressed from it.
    from: Option<Box<Card>>,
}

impl Own {
    fn card(&self) -> &[u8] {
        &self.files[CARD]
    }
}

/// The card in a character file and what the file says; none for a file of
/// another kind.
pub(super) fn read(file: &[u8]) -> Option<Result<(Card, Own)>> {
    picture::has_chunks(file).then(|| {
        let files = picture::read(file)?;
        let sheet = files.get(SHEET).context("the picture holds no character")?;
        let sheet = std::str::from_utf8(sheet)?;
        let format = toml::from_str::<toml::Table>(sheet)?;
        let format = format.get("format").and_then(|f| f.as_integer()).unwrap_or_default();
        ensure!(
            format <= i64::from(FORMAT),
            "the character was saved by a newer version of Renkatsu"
        );
        let mut sheet: Sheet = toml::from_str(sheet)?;
        sheet.profile.male = sheet.male;
        let card = files.get(CARD).context("the character's card is missing")?;
        ensure!(
            !picture::has_chunks(card),
            "a character file holds a card, not another file"
        );
        let from = files.get(OUTFITS).map(|card| Card::parse(card)).transpose()?;
        let from = from.map(Box::new);
        Ok((Card::parse(card)?, Own { sheet, files, from }))
    })
}

/// The card in a character file.
pub(super) fn card_in(file: &[u8]) -> Option<Vec<u8>> {
    picture::has_chunks(file).then(|| picture::read(file).ok()?.remove(CARD))?
}

impl Card {
    /// What the character's own file says; none for a card of a game.
    pub fn sheet(&self) -> Option<&Sheet> {
        self.own.as_ref().map(|own| &own.sheet)
    }

    /// The card its own file dresses it from, while it is not yet.
    pub(super) fn dressed_later(&self) -> Option<&Card> {
        self.own.as_ref()?.from.as_deref()
    }

    /// The mods of what its own file has it wear.
    pub(super) fn worn_mods(&self, game: &rk_vfs::Game) -> Result<Vec<crate::needed_mods::Needed>> {
        let Some(own) = &self.own else {
            return Ok(Vec::new());
        };
        let outfits = own.files.get(OUTFITS).map(|card| Card::parse(card)?.mods(game));
        let worn = own.files.iter().filter(|(name, _)| name.starts_with(OUTFIT));
        let worn = worn.map(|(_, file)| Outfit::parse(file)?.mods(game));
        outfits.into_iter().chain(worn).collect()
    }

    /// Puts the outfits of its own file on the card, once.
    pub(super) fn dress(&mut self, game: &rk_vfs::Game) -> Result<()> {
        let Some(own) = &mut self.own else {
            return Ok(());
        };
        let worn = std::mem::take(&mut own.sheet.worn);
        let from = own.from.take();
        let mut files = Vec::new();
        for w in worn {
            let file = own
                .files
                .get(&w.file)
                .with_context(|| format!("{} is missing", w.file))?;
            files.push((Outfit::parse(file)?, w.outfit, w.parts));
        }
        if let Some(from) = from {
            self.dress_from(game, *from);
        }
        for (file, outfit, parts) in files {
            self.put_on(game, &file, outfit, &parts)?;
        }
        Ok(())
    }
}

/// Writes a character file: `picture` is its PNG, `card` the file the
/// character is built from, `outfits_from` one it is dressed from, and
/// `worn` the outfit files put on it, in their order.
pub fn write(
    picture: &[u8],
    mut sheet: Sheet,
    card: &[u8],
    outfits_from: Option<&[u8]>,
    worn: &[Wear],
) -> Result<Vec<u8>> {
    let mut files = BTreeMap::new();
    sheet.format = FORMAT;
    sheet.worn.clear();
    // Of a character file the card in it goes on, with what it wears.
    match read(card).transpose()? {
        Some((_, own)) => {
            sheet.worn = own.sheet.worn;
            files = own.files;
            files.remove(SHEET);
        }
        None => {
            files.insert(CARD.to_owned(), card.to_vec());
        }
    }
    if let Some(from) = outfits_from {
        let (card, more) = match read(from).transpose()? {
            Some((_, own)) => (
                own.card().to_vec(),
                own.sheet.worn.into_iter().map(|w| (w, own.files.clone())).collect(),
            ),
            None => (from.to_vec(), Vec::new()),
        };
        files.retain(|name, _| name == CARD);
        files.insert(OUTFITS.to_owned(), card);
        sheet.worn = Vec::new();
        for (mut w, of) in more {
            let file = of.get(&w.file).context("an outfit is missing")?.clone();
            w.file = add(&mut files, file);
            sheet.worn.push(w);
        }
    }
    for wear in worn {
        let file = std::fs::read(&wear.file).with_context(|| format!("reading {}", wear.file.display()))?;
        sheet.worn.push(Worn {
            file: add(&mut files, file),
            outfit: wear.outfit,
            parts: wear.parts.clone(),
        });
    }
    for name in [CARD, OUTFITS] {
        if let Some(card) = files.get_mut(name) {
            forget_maker(card);
        }
    }
    let text = toml::to_string_pretty(&sheet)?;
    let mut chunks = vec![(SHEET, text.as_bytes())];
    chunks.extend(files.iter().map(|(name, data)| (name.as_str(), data.as_slice())));
    picture::write(picture, &chunks)
}

/// Adds an outfit file, once for the same one, and returns its name.
fn add(files: &mut BTreeMap<String, Vec<u8>>, file: Vec<u8>) -> String {
    let same = files
        .iter()
        .find(|(name, data)| name.starts_with(OUTFIT) && **data == file);
    if let Some((name, _)) = same {
        return name.clone();
    }
    let free = (0..).map(|n| format!("{OUTFIT}{n}")).find(|n| !files.contains_key(n));
    let name = free.unwrap_or_default();
    files.insert(name.clone(), file);
    name
}

/// Blanks the id of whoever made the card, which the later games write in
/// it. Its length stays, for the card says where each part of it starts.
fn forget_maker(card: &mut [u8]) {
    const KEY: &[u8] = b"\xa6userID";
    let mut from = 0;
    while let Some(at) = card[from..].windows(KEY.len()).position(|w| w == KEY) {
        let at = from + at + KEY.len();
        // MessagePack's short strings, and the longer ones with a u8 length.
        let text = match card.get(at) {
            Some(&head @ 0xa0..=0xbf) => at + 1..at + 1 + usize::from(head & 0x1f),
            Some(0xd9) => at + 2..at + 2 + card.get(at + 1).copied().map_or(0, usize::from),
            _ => at..at,
        };
        from = at;
        if let Some(text) = card.get_mut(text) {
            text.fill(b'0');
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_makers_id_goes_and_nothing_moves() {
        let mut card = b"..\xa6userID\xa4abcd\xa6dataID\xa4efgh..\xa6userID\xd9\x02xy".to_vec();
        forget_maker(&mut card);
        assert_eq!(card, b"..\xa6userID\xa40000\xa6dataID\xa4efgh..\xa6userID\xd9\x0200");
    }

    #[test]
    fn the_same_outfit_is_kept_once() {
        let mut files = BTreeMap::new();
        assert_eq!(add(&mut files, vec![1]), "outfit/0");
        assert_eq!(add(&mut files, vec![2]), "outfit/1");
        assert_eq!(add(&mut files, vec![1]), "outfit/0");
    }
}
