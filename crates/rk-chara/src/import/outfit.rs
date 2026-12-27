// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Outfit files, by the same door as cards: [`Outfit::load`] opens one of
//! any game, and [`super::Card::wear`] puts it on a character.

use crate::needed_mods::{self, Needed};
use crate::{aicomi, coordinate_file, more_accessories, names};
use anyhow::Result;
use rk_card::aicomi::{parts_of, AicomiOutfit};
use rk_card::CoordinateFile;
use rk_vfs::items::Lookup;
use rk_vfs::Game;
use std::any::Any;
use std::path::Path;

/// What a game's outfit files have to answer.
pub(super) trait Importer: Any + Send + Sync {
    fn name(&self) -> &str;
    fn mods(&self, game: &Game) -> Result<Needed>;
    /// The slots with an accessory in them, and the items' names where the
    /// content that has them is open.
    fn accessories(&self, game: Option<&Game>) -> Vec<(usize, String)>;
    /// Whether the file has a hairstyle and makeup too.
    fn has_looks(&self) -> bool;
}

type Read = fn(&[u8]) -> Option<rk_card::Result<Box<dyn Importer>>>;

/// As `super::GAMES`, for outfits.
const GAMES: [Read; 2] = [
    |file| {
        let read = || Ok(Box::new(AicomiOutfit::parse(file)?) as Box<dyn Importer>);
        rk_card::aicomi::is_aicomi_outfit(file).then(read)
    },
    |file| Some(CoordinateFile::parse(file).map(|outfit| Box::new(outfit) as Box<dyn Importer>)),
];

/// An outfit file, of whatever game.
pub struct Outfit(pub(super) Box<dyn Importer>);

impl Outfit {
    pub fn load(path: &Path) -> rk_card::Result<Self> {
        Self::parse(&std::fs::read(path)?)
    }

    pub fn parse(file: &[u8]) -> rk_card::Result<Self> {
        let read = GAMES.iter().find_map(|read| read(file));
        read.unwrap_or(Err(rk_card::CardError::NoTrailer)).map(Outfit)
    }

    /// The name in an outfit file, read without the outfit.
    pub fn name_of(path: &Path) -> rk_card::Result<String> {
        let file = std::fs::read(path)?;
        if rk_card::aicomi::is_aicomi_outfit(&file) {
            return AicomiOutfit::name_in(&file).map(|name| names::english(&name).to_owned());
        }
        CoordinateFile::name_of(path).map(|name| names::english(&name).to_owned())
    }

    /// The outfit's name, which may be empty.
    pub fn name(&self) -> &str {
        names::english(self.0.name())
    }

    /// The mods the outfit needs, as `super::Card::mods`.
    pub fn mods(&self, game: &Game) -> Result<Needed> {
        self.0.mods(game)
    }

    /// The slots with an accessory in them, and the items' names where the
    /// content that has them is open.
    pub fn accessories(&self, game: Option<&Game>) -> Vec<(usize, String)> {
        self.0.accessories(game)
    }

    /// Whether the file has a hairstyle and makeup too.
    pub fn has_looks(&self) -> bool {
        self.0.has_looks()
    }
}

impl Importer for CoordinateFile {
    fn name(&self) -> &str {
        &self.name
    }

    fn mods(&self, game: &Game) -> Result<Needed> {
        Ok(needed_mods::of_koikatsu(game, &coordinate_file::as_card(self)))
    }

    fn accessories(&self, game: Option<&Game>) -> Vec<(usize, String)> {
        let infos = rk_vfs::items::resolve_infos(&self.ext);
        let name = |slot: usize, kind, id| {
            let property = format!("accessory{slot}.ChaFileAccessory.PartsInfo.id");
            match game?.items.lookup(&infos, &property, kind, id) {
                Lookup::Found(item) => Some(names::english(item.name()).to_owned()),
                _ => None,
            }
        };
        more_accessories::file_list(&self.ext, &self.coordinate.accessory.parts)
            .iter()
            .enumerate()
            .filter(|(_, a)| !a.is_empty())
            .map(|(slot, a)| (slot, name(slot, a.kind, a.id).unwrap_or_default()))
            .collect()
    }

    fn has_looks(&self) -> bool {
        false
    }
}

impl Importer for AicomiOutfit {
    fn name(&self) -> &str {
        &self.name
    }

    fn mods(&self, game: &Game) -> Result<Needed> {
        let install = aicomi::shared_with(&game.assets.index.archives)?;
        Ok(install.mods.needed_by_outfit(self))
    }

    fn accessories(&self, _game: Option<&Game>) -> Vec<(usize, String)> {
        let install = aicomi::opened();
        let named = install.as_ref().map(|i| i.mods.resolve_outfit(self));
        let coordinate = named.as_ref().unwrap_or(&self.coordinate);
        parts_of(&coordinate.accessory)
            .iter()
            .enumerate()
            .filter_map(|(slot, part)| {
                let (category, id) = aicomi::outfit::accessory(part)?;
                let row = install.as_ref().and_then(|i| i.lists.get(category, id));
                let name = row.and_then(|r| r.get(aicomi::lists::key::NAME));
                Some((slot, names::english(name.unwrap_or_default()).to_owned()))
            })
            .collect()
    }

    fn has_looks(&self) -> bool {
        true
    }
}
