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

use crate::coordinate_file::{self, Parts, Slots};
use crate::needed_mods::{self, Needed};
use crate::profile::Profile;
use crate::refit::{self, Fitted};
use crate::scene::Scene;
use crate::{aicomi, body_only, more_outfits, names, BuildOptions, Character};
use anyhow::{Context, Result};
use rk_card::aicomi::{AicomiCard, AicomiOutfit};
use rk_vfs::Game;
use std::any::Any;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

mod outfit;
pub mod renkatsu;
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
    /// The outfit it starts in.
    fn starts_in(&self) -> usize;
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
    /// Dresses the card in another card's outfits; false when those are of
    /// another game.
    fn wear_outfits_of(&mut self, other: &dyn Any) -> bool;
    /// The same with parts of an outfit file, on one of its outfits.
    fn put_on(&mut self, game: &Game, file: &dyn Any, outfit: usize, parts: &Parts) -> bool;
    /// Takes parts off one of its outfits.
    fn take_off(&mut self, game: &Game, outfit: usize, parts: &Parts);
    fn build(&self, game: &Game, options: &Options) -> Result<Character>;
    /// The bones as the game stores them, before any slider.
    fn skeleton(&self, game: &Game) -> Result<Scene>;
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

/// A character of an outfit file's game to put it on, who wears nothing.
fn bare(game: &Game, file: &dyn Any, male: bool) -> Result<Box<dyn Importer>> {
    let mut card: Box<dyn Importer> = if file.is::<AicomiOutfit>() {
        let install = aicomi::shared_with(&game.assets.index.archives)?;
        let name = if male { "ill_Default_Male" } else { "ill_Default_Female" };
        Box::new(install.card(name)?)
    } else {
        Box::new(coordinate_file::bare(male))
    };
    for outfit in 0..card.outfits() {
        card.take_off(game, outfit, &Parts::whole());
    }
    Ok(card)
}

/// Clothes of another game, on a character of that game they are fitted
/// from.
struct Foreign {
    card: Box<dyn Importer>,
    /// The one outfit they are for, as the only one here; `None` for a card
    /// all of whose outfits are worn.
    of: Option<usize>,
}

impl Foreign {
    /// Where an outfit is in this card.
    fn place(&self, outfit: usize) -> Option<usize> {
        match self.of {
            Some(of) => (of == outfit).then_some(0),
            None => (outfit < self.card.outfits()).then_some(outfit),
        }
    }
}

/// The game a card or an outfit file was made in.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Origin {
    Koikatsu,
    Aicomi,
}

impl Origin {
    pub fn of(file: &Path) -> rk_card::Result<Self> {
        let mark = rk_card::Card::mark_of(file)?;
        if mark.is_empty() {
            // A character of Renkatsu's counts as the card in it.
            if let Some(card) = renkatsu::card_in(&std::fs::read(file)?) {
                return Self::by(&card);
            }
        }
        Self::by(&mark)
    }

    /// By the mark behind a picture, or the whole file.
    fn by(mark: &[u8]) -> rk_card::Result<Self> {
        let start = rk_card::png_len(mark).unwrap_or(0);
        let mark = &mark[start..mark.len().min(start + 64)];
        let koikatsu = "KoiKatu".as_bytes();
        if rk_card::aicomi::is_aicomi(mark) || rk_card::aicomi::is_aicomi_outfit(mark) {
            Ok(Origin::Aicomi)
        } else if mark.windows(koikatsu.len()).any(|w| w == koikatsu) {
            Ok(Origin::Koikatsu)
        } else {
            Err(rk_card::CardError::NoTrailer)
        }
    }
}

/// A character card, of whatever game.
pub struct Card {
    card: Box<dyn Importer>,
    /// What it wears of other games.
    foreign: Vec<Foreign>,
    /// What Renkatsu's own file says of the character, when it is from one.
    own: Option<renkatsu::Own>,
}

impl Card {
    pub fn load(path: &Path) -> rk_card::Result<Self> {
        Self::parse(&std::fs::read(path)?)
    }

    pub fn parse(file: &[u8]) -> rk_card::Result<Self> {
        if let Some(read) = renkatsu::read(file) {
            let (card, own) = read.map_err(|e| rk_card::CardError::Other(format!("{e:#}")))?;
            return Ok(Self { own: Some(own), ..card });
        }
        let read = GAMES.iter().find_map(|read| read(file));
        let card = read.unwrap_or(Err(rk_card::CardError::NoTrailer))?;
        Ok(Self {
            card,
            foreign: Vec::new(),
            own: None,
        })
    }

    /// The character's name, which may be empty.
    pub fn name(&self) -> String {
        if let Some(sheet) = self.sheet() {
            return sheet.profile.name();
        }
        names::english(&self.card.name()).to_owned()
    }

    /// The character's name in a card file, read without the rest.
    pub fn name_of(path: &Path) -> rk_card::Result<String> {
        match rk_card::Card::name_of(path) {
            Err(rk_card::CardError::NoTrailer) => Card::load(path).map(|card| card.name()),
            name => name.map(|name| names::english(&name).to_owned()),
        }
    }

    pub fn male(&self) -> bool {
        self.card.male()
    }

    /// The card its outfits are from.
    fn dressed(&self) -> &dyn Importer {
        if let Some(from) = self.dressed_later() {
            return &*from.card;
        }
        let all = self.foreign.iter().find(|f| f.of.is_none());
        all.map_or(&*self.card, |f| &*f.card)
    }

    /// How many outfits the card holds.
    pub fn outfits(&self) -> usize {
        self.dressed().outfits()
    }

    /// Whether each outfit has shoes for indoors and others for outdoors.
    pub fn two_pairs(&self) -> bool {
        self.dressed().two_pairs()
    }

    /// What the outfits are called, by number.
    pub fn outfit_names(&self) -> BTreeMap<usize, String> {
        let mut called = self.dressed().outfit_names();
        for name in called.values_mut() {
            *name = names::english(name).to_owned();
        }
        called
    }

    /// The picture of the face, for a card saved without its own.
    pub fn face_png(&self) -> &[u8] {
        self.card.face_png()
    }

    /// Who the character is, in the lists every character shares.
    pub fn profile(&self) -> Profile {
        if let Some(sheet) = self.sheet() {
            return sheet.profile.clone();
        }
        let mut profile = self.card.profile();
        if let Some((last, first)) = names::known(&self.card.name()).and_then(|n| n.split_once(' ')) {
            profile.last_name = last.to_owned();
            profile.first_name = first.to_owned();
        }
        profile.nickname = names::english(&profile.nickname).to_owned();
        profile
    }

    /// The mods the card needs: the ones installed or in the project `game`
    /// was opened for, and the names of the ones that are neither.
    pub fn mods(&self, game: &Game) -> Result<Needed> {
        let mut needed = self.card.mods(game)?;
        for more in self.worn_mods(game)? {
            needed.add(more);
        }
        Ok(needed)
    }

    /// Dresses the card in another card's outfits and in outfit files.
    pub fn wear(&mut self, game: &Game, outfits_from: Option<&Path>, files: &[Wear]) -> Result<()> {
        match outfits_from {
            Some(path) => {
                let mut other = Card::load(path).with_context(|| format!("loading {}", path.display()))?;
                other.dress(game)?;
                self.dress_from(game, other);
            }
            None => self.dress(game)?,
        }
        for wear in files {
            let file = Outfit::load(&wear.file).with_context(|| format!("loading {}", wear.file.display()))?;
            self.put_on(game, &file, wear.outfit, &wear.parts)?;
        }
        Ok(())
    }

    /// Takes the outfits of `other`.
    fn dress_from(&mut self, game: &Game, other: Card) {
        self.foreign.clear();
        if !self.card.wear_outfits_of(&*other.card) {
            for outfit in 0..self.card.outfits() {
                self.card.take_off(game, outfit, &Parts::whole());
            }
            self.foreign.push(Foreign {
                card: other.card,
                of: None,
            });
        }
        for foreign in other.foreign {
            if foreign.of.is_some() || !self.card.wear_outfits_of(&*foreign.card) {
                self.foreign.push(foreign);
            }
        }
    }

    /// Puts an outfit file on in place of what it replaces, whichever game
    /// that is from.
    fn put_on(&mut self, game: &Game, file: &Outfit, outfit: usize, parts: &Parts) -> Result<()> {
        let own = (outfit < self.card.outfits()).then_some((&mut self.card, outfit));
        let foreign = self.foreign.iter_mut();
        let foreign = foreign.filter_map(|f| Some((f.place(outfit)?, f)).map(|(place, f)| (&mut f.card, place)));
        let replaced = Parts {
            accessories: if parts.add {
                Slots::None
            } else {
                parts.accessories.clone()
            },
            add: false,
            hair: false,
            makeup: false,
            ..parts.clone()
        };
        let mut worn = false;
        for (card, outfit) in own.into_iter().chain(foreign) {
            if worn || !card.put_on(game, &*file.0, outfit, parts) {
                card.take_off(game, outfit, &replaced);
            } else {
                worn = true;
            }
        }
        if !worn {
            let mut card = bare(game, &*file.0, self.male())?;
            card.put_on(game, &*file.0, 0, parts);
            self.foreign.push(Foreign { card, of: Some(outfit) });
        }
        Ok(())
    }

    /// Builds the character. `game` is the content of the project, whose
    /// mods count with the installed ones.
    pub fn build(&mut self, game: &Game, options: &Options) -> Result<Character> {
        self.dress(game)?;
        let mut character = self.card.build(game, options)?;
        let outfit = options.outfit.unwrap_or_else(|| self.dressed().starts_in());
        let outfit = outfit.min(self.outfits().saturating_sub(1));
        let worn = self.foreign.iter().filter_map(|f| Some((&f.card, f.place(outfit)?)));
        let mut skeleton = None;
        for (card, outfit) in worn {
            let own = match skeleton.take() {
                Some(own) => own,
                None => self.card.skeleton(game)?,
            };
            let options = Options {
                outfit: Some(outfit),
                ..options.clone()
            };
            let form = Fitted {
                chara: card.build(game, &options)?,
                skeleton: card.skeleton(game)?,
            };
            refit::wear(&mut character, &own, form)?;
            skeleton = Some(own);
        }
        Ok(character)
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

    fn starts_in(&self) -> usize {
        BuildOptions::default().outfit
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

    fn put_on(&mut self, game: &Game, file: &dyn Any, outfit: usize, parts: &Parts) -> bool {
        let Some(file) = file.downcast_ref() else { return false };
        let load = coordinate_file::Load {
            file,
            outfit,
            parts: parts.clone(),
        };
        coordinate_file::apply(self, &[load], &mut |card, outfit, slot| {
            coordinate_file::is_hair_accessory(game, card, outfit, slot)
        });
        true
    }

    fn take_off(&mut self, game: &Game, outfit: usize, parts: &Parts) {
        coordinate_file::take_off(game, self, outfit, parts);
    }

    fn skeleton(&self, game: &Game) -> Result<Scene> {
        crate::build::skeleton(game)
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

    fn starts_in(&self) -> usize {
        self.worn_outfit()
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

    fn put_on(&mut self, _game: &Game, file: &dyn Any, outfit: usize, parts: &Parts) -> bool {
        let file = file.downcast_ref();
        file.map(|file| aicomi::outfit::put_on(self, file, outfit, parts))
            .is_some()
    }

    fn take_off(&mut self, _game: &Game, outfit: usize, parts: &Parts) {
        aicomi::outfit::take_off(self, outfit, parts);
    }

    fn skeleton(&self, game: &Game) -> Result<Scene> {
        aicomi::build::skeleton(&*aicomi::shared_with(&game.assets.index.archives)?)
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
    use crate::scene::Part;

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

    /// Clothes go from each game to the other: a card's outfits, and parts
    /// of a file over them; skipped where a game is missing.
    #[test]
    fn outfits_of_one_game_go_on_characters_of_another() {
        let (Ok(config), Ok(install)) = (rk_core::Config::load(), aicomi::shared()) else {
            return;
        };
        let koikatsu = config.game_dir.join("UserData/chara/female/Simple.png");
        let file = install.dir.join("DefaultData/0/coordinate/female/AC_CDF_001.png");
        let aicomis = install.dir.join("DefaultData/0/chara/female/AC_F_000.png");
        if ![&koikatsu, &file, &aicomis].iter().all(|f| f.is_file()) {
            return;
        }
        let from = [&koikatsu, &aicomis, &file].map(|f| Origin::of(f).unwrap());
        assert_eq!(from, [Origin::Koikatsu, Origin::Aicomi, Origin::Aicomi]);
        let game = Game::open_user(&[]).unwrap();
        let mut parts = Parts::whole();
        parts.clothes[2..].fill(false);
        parts.accessories = Slots::None;
        let wear = Wear { file, outfit: 1, parts };
        let worn = |c: &Character| {
            let on = |kind| c.scene.renderers.iter().any(|r| r.part == Part::Clothes(kind));
            (0..9).map(on).collect::<Vec<_>>()
        };
        let options = Options {
            outfit: Some(1),
            ..Options::default()
        };
        for (body, other) in [(&koikatsu, &aicomis), (&aicomis, &koikatsu)] {
            let own = Card::load(other).unwrap().build(&game, &options).unwrap();
            let mut card = Card::load(body).unwrap();
            card.wear(&game, Some(other), &[]).unwrap();
            assert_eq!(card.outfits(), Card::load(other).unwrap().outfits());
            let dressed = card.build(&game, &options).unwrap();
            assert_eq!(worn(&dressed), worn(&own));
            card.wear(&game, Some(other), std::slice::from_ref(&wear)).unwrap();
            let both = card.build(&game, &options).unwrap();
            assert!(worn(&both)[0]);
            assert_eq!(worn(&both)[2..], worn(&own)[2..]);
            for r in &both.scene.renderers {
                let nodes = both.scene.nodes.len();
                assert!(
                    r.node < nodes && r.bones.iter().flatten().all(|b| *b < nodes),
                    "{}",
                    r.name
                );
                assert!(r.mesh.positions.iter().flatten().all(|v| v.is_finite()), "{}", r.name);
            }
        }
    }

    /// A dressed character is the same from its own file, and from the file
    /// saved of that one; skipped without the games' cards.
    #[test]
    fn a_character_file_holds_all_it_was_saved_with() {
        let (Ok(config), Ok(install)) = (rk_core::Config::load(), aicomi::shared()) else {
            return;
        };
        let card = config.game_dir.join("UserData/chara/female/Simple.png");
        let from = install.dir.join("DefaultData/0/chara/female/AC_F_000.png");
        let file = install.dir.join("DefaultData/0/coordinate/female/AC_CDF_001.png");
        if ![&card, &from, &file].iter().all(|f| f.is_file()) {
            return;
        }
        let game = Game::open_user(&[]).unwrap();
        let mut picture = std::io::Cursor::new(Vec::new());
        let pixel = image::RgbaImage::new(1, 1);
        pixel.write_to(&mut picture, image::ImageFormat::Png).unwrap();
        let picture = picture.into_inner();
        let mut parts = Parts::whole();
        parts.clothes[1..].fill(false);
        let worn = [Wear { file, outfit: 1, parts }];
        let options = Options {
            outfit: Some(1),
            ..Options::default()
        };
        let looks = |card: &mut Card| {
            let character = card.build(&game, &options).unwrap();
            let renderers = character.scene.renderers.into_iter();
            renderers
                .map(|r| (r.name, r.part, r.mesh.positions.clone()))
                .collect::<Vec<_>>()
        };
        let mut dressed = Card::load(&card).unwrap();
        dressed.wear(&game, Some(&from), &worn).unwrap();
        let was = looks(&mut dressed);

        let mut sheet = renkatsu::Sheet::new(dressed.profile());
        sheet.notes = "a note".into();
        let read = |f: &Path| std::fs::read(f).unwrap();
        let saved = renkatsu::write(&picture, sheet.clone(), &read(&card), Some(&read(&from)), &worn).unwrap();
        let mut back = Card::parse(&saved).unwrap();
        assert_eq!(back.sheet().unwrap().notes, "a note");
        assert_eq!(back.sheet().unwrap().id, sheet.id);
        assert_eq!(back.outfits(), dressed.outfits());
        assert!(looks(&mut back) == was);
        let again = renkatsu::write(&picture, sheet, &saved, None, &[]).unwrap();
        assert!(looks(&mut Card::parse(&again).unwrap()) == was);
    }

    /// What trousers cover on a man stays covered in another game's; skipped
    /// without the games' cards.
    #[test]
    fn another_games_clothes_cover_what_the_own_did() {
        let (Ok(config), Ok(install)) = (rk_core::Config::load(), aicomi::shared()) else {
            return;
        };
        let koikatsu = config.game_dir.join("UserData/chara/male/ill_male_01.png");
        let aicomis = install.dir.join("DefaultData/0/chara/male/AC_M_001.png");
        if ![&koikatsu, &aicomis].iter().all(|f| f.is_file()) {
            return;
        }
        let game = Game::open_user(&[]).unwrap();
        let shown = |card: &mut Card| {
            let character = card.build(&game, &Options::default()).unwrap();
            let draws = character.scene.pose();
            let body = draws.iter().filter(|d| d.renderer.part == Part::Body);
            let mut names: Vec<_> = body.map(|d| d.renderer.name.clone()).collect();
            names.sort();
            names
        };
        for (body, other) in [(&koikatsu, &aicomis), (&aicomis, &koikatsu)] {
            let mut card = Card::load(body).unwrap();
            let own = shown(&mut card);
            card.wear(&game, Some(other), &[]).unwrap();
            assert_eq!(shown(&mut card), own);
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
        assert!(worn.wear_outfits_of(&other));
        let text = |v: &dyn std::fmt::Debug| format!("{v:?}");
        assert_eq!(text(&worn.face), text(&own.face));
        assert_eq!(worn.coordinates.len(), other.coordinates.len());
        let first = |card: &rk_card::Card| text(&card.coordinates[0].clothes);
        assert_eq!(first(&worn), first(&other));
        assert_ne!(first(&worn), first(&own));
    }
}
