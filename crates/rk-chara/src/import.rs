// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The one place a card comes into Renkatsu by.
//!
//! [`Card::load`] opens a card of any game Renkatsu imports and answers
//! the same questions for each: who it is of, which outfits it has, and
//! the character built from it. What is particular to a game stays in its
//! [`Importer`] here; whoever holds a [`Card`] or the [`Character`] it
//! builds does not ask which game it was. Another game takes an importer
//! and a row in [`GAMES`].

use crate::coordinate_file::{self, Parts};
use crate::needed_mods::{self, Needed};
use crate::profile::Profile;
use crate::{aicomi, body_only, more_outfits, names, BuildOptions, Character};
use anyhow::{Context, Result};
use rk_card::aicomi::AicomiCard;
use rk_vfs::Game;
use std::any::Any;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

mod outfit;
pub use outfit::Outfit;

/// How a character is built from a card.
#[derive(Debug, Clone, Default)]
pub struct Options {
    /// The outfit to wear, the last one when the card has fewer; `None`
    /// takes the one it starts with.
    pub outfit: Option<usize>,
    /// Wear the outdoor shoes instead of the indoor ones.
    pub outdoor_shoes: bool,
    /// Leave the skirts to the cloth solver on the GPU.
    pub skirts_on_gpu: bool,
}

/// Parts of an outfit file, put on one of a card's outfits.
#[derive(Debug, Clone)]
pub struct Wear {
    pub file: PathBuf,
    pub outfit: usize,
    pub parts: Parts,
}

/// The name to show for an outfit: the one the card came with, else
/// `Outfit <n>` counting from one.
pub fn outfit_name(index: usize, names: &BTreeMap<usize, String>) -> String {
    names
        .get(&index)
        .cloned()
        .unwrap_or_else(|| format!("Outfit {}", index + 1))
}

/// What a game's cards have to answer.
trait Importer: Any + Send + Sync {
    fn name(&self) -> String;
    fn male(&self) -> bool;
    fn outfits(&self) -> usize;
    /// Whether each outfit has shoes for indoors and others for outdoors.
    fn two_pairs(&self) -> bool;
    /// What the outfits are called, by number.
    fn outfit_names(&self) -> BTreeMap<usize, String> {
        BTreeMap::new()
    }
    /// The picture of the face, for a card saved without its own.
    fn face_png(&self) -> &[u8];
    /// Who the character is, in the lists every character shares.
    fn profile(&self) -> Profile;
    /// The mods the card needs.
    fn mods(&self, game: &Game) -> Result<Needed>;
    /// Dresses the card in another card's outfits; false when those are cut
    /// for another body.
    fn wear_outfits_of(&mut self, other: &dyn Any) -> bool;
    /// The same with the parts of an outfit file that `wear` asks for.
    fn put_on(&mut self, game: &Game, file: &dyn Any, wear: &Wear) -> bool;
    fn build(&self, game: &Game, options: &Options) -> Result<Character>;
}

/// Reads a card file when it is one of the game's.
type Read = fn(&[u8]) -> Option<rk_card::Result<Box<dyn Importer>>>;

/// The games cards are imported from. Koikatsu's is asked last and takes
/// what is left, so that a file which is no card at all gets its errors.
const GAMES: [Read; 2] = [
    |file| {
        let read = || Ok(Box::new(AicomiCard::parse(file)?) as Box<dyn Importer>);
        rk_card::aicomi::is_aicomi(file).then(read)
    },
    |file| Some(rk_card::Card::parse(file).map(|card| Box::new(card) as Box<dyn Importer>)),
];

/// The body the clothes of a card or an outfit file are cut for. They go on
/// the characters of the same cut.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Cut {
    Koikatsu,
    Aicomi,
}

impl Cut {
    pub fn of(file: &Path) -> rk_card::Result<Self> {
        let mark = rk_card::Card::mark_of(file)?;
        let koikatsu = "KoiKatu".as_bytes();
        if rk_card::aicomi::is_aicomi(&mark) || rk_card::aicomi::is_aicomi_outfit(&mark) {
            Ok(Cut::Aicomi)
        } else if mark.windows(koikatsu.len()).any(|w| w == koikatsu) {
            Ok(Cut::Koikatsu)
        } else {
            Err(rk_card::CardError::NoTrailer)
        }
    }
}

/// A character card, of whatever game.
pub struct Card(Box<dyn Importer>);

impl Card {
    pub fn load(path: &Path) -> rk_card::Result<Self> {
        Self::parse(&std::fs::read(path)?)
    }

    pub fn parse(file: &[u8]) -> rk_card::Result<Self> {
        let read = GAMES.iter().find_map(|read| read(file));
        read.unwrap_or(Err(rk_card::CardError::NoTrailer)).map(Card)
    }

    /// The character's name, which may be empty.
    pub fn name(&self) -> String {
        names::english(&self.0.name()).to_owned()
    }

    /// The character's name in a card file, read without the rest.
    pub fn name_of(path: &Path) -> rk_card::Result<String> {
        rk_card::Card::name_of(path).map(|name| names::english(&name).to_owned())
    }

    pub fn male(&self) -> bool {
        self.0.male()
    }

    /// How many outfits the card holds.
    pub fn outfits(&self) -> usize {
        self.0.outfits()
    }

    /// Whether each outfit has shoes for indoors and others for outdoors.
    pub fn two_pairs(&self) -> bool {
        self.0.two_pairs()
    }

    /// What the outfits are called, by number.
    pub fn outfit_names(&self) -> BTreeMap<usize, String> {
        let mut called = self.0.outfit_names();
        for name in called.values_mut() {
            *name = names::english(name).to_owned();
        }
        called
    }

    /// The picture of the face, for a card saved without its own.
    pub fn face_png(&self) -> &[u8] {
        self.0.face_png()
    }

    /// Who the character is, in the lists every character shares.
    pub fn profile(&self) -> Profile {
        let mut profile = self.0.profile();
        if let Some((last, first)) = names::known(&self.0.name()).and_then(|n| n.split_once(' ')) {
            profile.last_name = last.to_owned();
            profile.first_name = first.to_owned();
        }
        profile.nickname = names::english(&profile.nickname).to_owned();
        profile
    }

    /// The mods the card needs: the ones installed or in the project `game`
    /// was opened for, and the names of the ones that are neither.
    pub fn mods(&self, game: &Game) -> Result<Needed> {
        self.0.mods(game)
    }

    /// Dresses the card in another card's outfits and in outfit files.
    /// Returns what to say about the ones that are cut for another body and
    /// stay off.
    pub fn wear(&mut self, game: &Game, outfits_from: Option<&Path>, files: &[Wear]) -> Result<Vec<String>> {
        let mut unfit = Vec::new();
        if let Some(path) = outfits_from {
            let other = Card::load(path).with_context(|| format!("loading {}", path.display()))?;
            if !self.0.wear_outfits_of(&*other.0) {
                unfit.push(format!("the outfits of {} do not fit this body", other.name()));
            }
        }
        for wear in files {
            let file = Outfit::load(&wear.file).with_context(|| format!("loading {}", wear.file.display()))?;
            if !self.0.put_on(game, &*file.0, wear) {
                unfit.push(format!("the outfit {} does not fit this body", file.name()));
            }
        }
        Ok(unfit)
    }

    /// Builds the character. `game` is the content of the project, whose
    /// mods count with the installed ones.
    pub fn build(&self, game: &Game, options: &Options) -> Result<Character> {
        self.0.build(game, options)
    }
}

impl Importer for rk_card::Card {
    fn name(&self) -> String {
        self.full_name()
    }

    fn male(&self) -> bool {
        self.sex() == 0
    }

    fn outfits(&self) -> usize {
        self.coordinates.len()
    }

    fn two_pairs(&self) -> bool {
        true
    }

    fn outfit_names(&self) -> BTreeMap<usize, String> {
        let outfits = self.coordinates.len();
        let added = more_outfits::names(&self.ext, outfits);
        (0..outfits)
            .filter(|i| *i < more_outfits::GAME_OUTFITS || added.contains_key(i))
            .map(|i| (i, more_outfits::outfit_name(i, &added)))
            .collect()
    }

    fn face_png(&self) -> &[u8] {
        &self.face_png
    }

    fn profile(&self) -> Profile {
        crate::profile::koikatsu::read(&self.parameter)
    }

    fn mods(&self, game: &Game) -> Result<Needed> {
        Ok(needed_mods::of_koikatsu(game, self))
    }

    fn wear_outfits_of(&mut self, other: &dyn Any) -> bool {
        let Some(other) = other.downcast_ref() else {
            return false;
        };
        *self = body_only::body_only(self, other);
        true
    }

    fn put_on(&mut self, game: &Game, file: &dyn Any, wear: &Wear) -> bool {
        let Some(file) = file.downcast_ref() else { return false };
        let load = coordinate_file::Load {
            file,
            outfit: wear.outfit,
            parts: wear.parts.clone(),
        };
        coordinate_file::apply(self, &[load], &mut |card, outfit, slot| {
            coordinate_file::is_hair_accessory(game, card, outfit, slot)
        });
        true
    }

    fn build(&self, game: &Game, options: &Options) -> Result<Character> {
        let default = BuildOptions::default();
        let last = self.coordinates.len().saturating_sub(1);
        let options = BuildOptions {
            outfit: options.outfit.map_or(default.outfit, |n| n.min(last)),
            outdoor_shoes: options.outdoor_shoes,
            skirts_on_gpu: options.skirts_on_gpu,
            ..default
        };
        crate::build(game, self, &options)
    }
}

/// Built from AiComi's own content: its install, or what is built into
/// Renkatsu.
impl Importer for AicomiCard {
    fn name(&self) -> String {
        self.full_name()
    }

    fn male(&self) -> bool {
        self.sex() == 0
    }

    fn outfits(&self) -> usize {
        self.coordinates.len()
    }

    fn two_pairs(&self) -> bool {
        false
    }

    /// `ChaFileDefine.CoordinateType`.
    fn outfit_names(&self) -> BTreeMap<usize, String> {
        let names = ["Formal", "Casual", "Swimsuit", "Festival"].map(str::to_owned);
        names.into_iter().enumerate().take(self.coordinates.len()).collect()
    }

    fn face_png(&self) -> &[u8] {
        &self.face_png
    }

    fn profile(&self) -> Profile {
        aicomi::profile::read(self)
    }

    fn mods(&self, game: &Game) -> Result<Needed> {
        Ok(aicomi::shared_with(&game.assets.index.archives)?.mods.needed(self))
    }

    fn wear_outfits_of(&mut self, other: &dyn Any) -> bool {
        let other = other
            .downcast_ref()
            .map(|other| aicomi::outfit::wear_outfits_of(self, other));
        other.is_some()
    }

    fn put_on(&mut self, _game: &Game, file: &dyn Any, wear: &Wear) -> bool {
        let file = file.downcast_ref();
        file.map(|file| aicomi::outfit::put_on(self, file, wear.outfit, &wear.parts))
            .is_some()
    }

    fn build(&self, game: &Game, options: &Options) -> Result<Character> {
        let install = aicomi::shared_with(&game.assets.index.archives)?;
        let last = self.coordinates.len().saturating_sub(1);
        let options = aicomi::Options {
            outfit: options.outfit.map(|n| n.min(last)),
            outdoor_shoes: options.outdoor_shoes,
            skirts_on_gpu: options.skirts_on_gpu,
            ..Default::default()
        };
        let mut character = aicomi::build(&install, self, &options)?;
        character.fit_skin_effects(game, self.sex() == 0);
        Ok(character)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_file_that_is_no_card_is_refused_as_before() {
        for file in [&b""[..], b"not a card", b"\x89PNG\r\n\x1a\n"] {
            let old = rk_card::Card::parse(file).err().map(|e| e.to_string());
            assert!(old.is_some());
            assert_eq!(Card::parse(file).err().map(|e| e.to_string()), old);
        }
    }

    /// Cards of both games answer alike; skipped where a game is missing.
    #[test]
    fn cards_of_every_game_come_in_by_the_same_door() {
        let mut files = Vec::new();
        if let Ok(config) = rk_core::Config::load() {
            files.extend(std::fs::read(config.game_dir.join("UserData/chara/female/Simple.png")).ok());
        }
        if let Ok(install) = aicomi::shared() {
            files.extend(install.text("custom/presets_f_00.unity3d", "ill_Default_Female").ok());
        }
        for file in files {
            let card = Card::parse(&file).unwrap();
            assert!(!card.name().is_empty() && !card.male());
            assert!(card.outfits() >= 4);
            let p = card.profile();
            assert!(!p.last_name.is_empty() && !p.personality.is_empty() && !p.club.is_empty());
            // The maker's presets hold no picture of the face.
            let face = card.face_png();
            assert!(face.is_empty() || face.starts_with(b"\x89PNG"));
        }
    }

    /// What is cut for another body stays off and is named; skipped where a
    /// game is missing.
    #[test]
    fn an_outfit_for_another_body_stays_off() {
        let (Ok(config), Ok(install)) = (rk_core::Config::load(), aicomi::shared()) else {
            return;
        };
        let koikatsu = config.game_dir.join("UserData/chara/female/Simple.png");
        let file = install.dir.join("DefaultData/0/coordinate/female/AC_CDF_001.png");
        let aicomis = install.dir.join("DefaultData/0/chara/female/AC_F_000.png");
        if ![&koikatsu, &file, &aicomis].iter().all(|f| f.is_file()) {
            return;
        }
        let game = Game::of_bundles(&[]);
        let wear = Wear {
            file,
            outfit: 1,
            parts: Parts::whole(),
        };
        let cuts = [&koikatsu, &aicomis, &wear.file].map(|f| Cut::of(f).unwrap());
        assert_eq!(cuts, [Cut::Koikatsu, Cut::Aicomi, Cut::Aicomi]);
        let mut card = Card::load(&koikatsu).unwrap();
        let unfit = card.wear(&game, Some(&aicomis), std::slice::from_ref(&wear)).unwrap();
        assert_eq!(unfit.len(), 2, "{unfit:?}");
        let mut card = Card::load(&aicomis).unwrap();
        let unfit = card.wear(&game, Some(&koikatsu), &[wear]).unwrap();
        assert_eq!(unfit.len(), 1, "{unfit:?}");
    }

    /// A card takes another card's outfits and keeps its own body; skipped
    /// without the game's cards.
    #[test]
    fn a_card_wears_another_cards_outfits() {
        let Ok(config) = rk_core::Config::load() else { return };
        let folder = config.game_dir.join("UserData/chara/female");
        let (body, outfits) = (folder.join("Simple.png"), folder.join("Honest.png"));
        let (Ok(mut worn), Ok(own), Ok(other)) = (
            rk_card::Card::load(&body),
            rk_card::Card::load(&body),
            rk_card::Card::load(&outfits),
        ) else {
            return;
        };
        assert!(worn.wear_outfits_of(&other));
        let text = |v: &dyn std::fmt::Debug| format!("{v:?}");
        assert_eq!(text(&worn.face), text(&own.face));
        assert_eq!(worn.coordinates.len(), other.coordinates.len());
        let first = |card: &rk_card::Card| text(&card.coordinates[0].clothes);
        assert_eq!(first(&worn), first(&other));
        assert_ne!(first(&worn), first(&own));
    }
}
