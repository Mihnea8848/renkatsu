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
use crate::{aicomi, body_only, more_outfits, BuildOptions, Character};
use anyhow::{Context, Result};
use rk_card::aicomi::AicomiCard;
use rk_card::CoordinateFile;
use rk_vfs::Game;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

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
trait Importer: Send + Sync {
    fn name(&self) -> String;
    fn male(&self) -> bool;
    fn outfits(&self) -> usize;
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
    /// Dresses the card in another card's outfits and in outfit files.
    fn wear(&mut self, _game: &Game, _outfits_from: Option<&Path>, _files: &[Wear]) -> Result<()> {
        Ok(())
    }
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
        self.0.name()
    }

    pub fn male(&self) -> bool {
        self.0.male()
    }

    /// How many outfits the card holds.
    pub fn outfits(&self) -> usize {
        self.0.outfits()
    }

    /// What the outfits are called, by number.
    pub fn outfit_names(&self) -> BTreeMap<usize, String> {
        self.0.outfit_names()
    }

    /// The picture of the face, for a card saved without its own.
    pub fn face_png(&self) -> &[u8] {
        self.0.face_png()
    }

    /// Who the character is, in the lists every character shares.
    pub fn profile(&self) -> Profile {
        self.0.profile()
    }

    /// The mods the card needs: the ones installed or in the project `game`
    /// was opened for, and the names of the ones that are neither.
    pub fn mods(&self, game: &Game) -> Result<Needed> {
        self.0.mods(game)
    }

    /// Dresses the card in another card's outfits and in outfit files.
    pub fn wear(&mut self, game: &Game, outfits_from: Option<&Path>, files: &[Wear]) -> Result<()> {
        self.0.wear(game, outfits_from, files)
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

    fn wear(&mut self, game: &Game, outfits_from: Option<&Path>, files: &[Wear]) -> Result<()> {
        if let Some(path) = outfits_from {
            let outfits = rk_card::Card::load(path).with_context(|| format!("loading {}", path.display()))?;
            *self = body_only::body_only(self, &outfits);
        }
        if files.is_empty() {
            return Ok(());
        }
        let read = files
            .iter()
            .map(|f| CoordinateFile::load(&f.file).with_context(|| format!("loading {}", f.file.display())))
            .collect::<Result<Vec<_>>>()?;
        let loads: Vec<coordinate_file::Load> = files
            .iter()
            .zip(&read)
            .map(|(f, file)| coordinate_file::Load {
                file,
                outfit: f.outfit,
                parts: f.parts.clone(),
            })
            .collect();
        coordinate_file::apply(self, &loads, &mut |card, outfit, slot| {
            coordinate_file::is_hair_accessory(game, card, outfit, slot)
        });
        Ok(())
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

    fn build(&self, game: &Game, options: &Options) -> Result<Character> {
        let install = aicomi::shared_with(&game.assets.index.archives)?;
        let last = self.coordinates.len().saturating_sub(1);
        let options = aicomi::Options {
            outfit: options.outfit.map(|n| n.min(last)),
            outdoor_shoes: options.outdoor_shoes,
            skirts_on_gpu: options.skirts_on_gpu,
            ..Default::default()
        };
        aicomi::build(&install, self, &options)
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
        let game = Game::of_bundles(&[]);
        Importer::wear(&mut worn, &game, Some(&outfits), &[]).unwrap();
        let text = |v: &dyn std::fmt::Debug| format!("{v:?}");
        assert_eq!(text(&worn.face), text(&own.face));
        assert_eq!(worn.coordinates.len(), other.coordinates.len());
        let first = |card: &rk_card::Card| text(&card.coordinates[0].clothes);
        assert_eq!(first(&worn), first(&other));
        assert_ne!(first(&worn), first(&own));
    }
}
