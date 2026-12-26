// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Where the game's own H scenes aim the penis, for each position and each
//! state of it (`Lookat_dan`). Every row of the `h/list/AnimationInfo_NN`
//! tables, one table per H mode, names the male's controller and a
//! look-at file (`fileLookAt`); that file gives, state by state, the
//! female's bone the shaft looks at: `k_f_kokan_00` for her vagina,
//! `k_f_ana_00` for her anus, `k_f_head_00` for her mouth, another bone
//! (her chest in a titjob) or none. BetterPenetration's main-game half
//! follows the same names. Renkatsu links a shaft by them, so a pair
//! playing an H position links on its own.
//!
//! Positions AnimationLoader adds borrow the file of their donor; mods that
//! ship rows and files of their own in `h/list/` join the game's, as
//! `GlobalMethod.LoadAllListText` joins every bundle's copy of a table.

use crate::better_penetration::Mode;
use crate::recordings::Set;
use crate::stand_in::{self, Known};
use rk_vfs::Game;
use std::collections::{HashMap, HashSet};

/// A table's text from every bundle under `folder` that has one, in the
/// bundles' order (`GlobalMethod.LoadAllListText`).
pub fn list_text(game: &Game, folder: &str, file: &str) -> String {
    let folder = rk_vfs::index::norm(folder);
    let mut paths: Vec<&String> = game
        .assets
        .index
        .bundles
        .keys()
        .filter(|p| p.starts_with(folder.trim_end_matches('/')) && p.ends_with(".unity3d"))
        .collect();
    paths.sort();
    let mut out = String::new();
    for path in paths {
        // The bundle a mod replaces is read as the mod has it.
        let Some(bundle) = game.assets.bundles(path).into_iter().next() else {
            continue;
        };
        for text in bundle.texts(file) {
            out.push_str(&text);
            if !out.ends_with('\n') {
                out.push('\n');
            }
        }
    }
    out
}

/// What a half of a position AnimationLoader adds is known by: its bundle
/// and its controller (lowercase), joined by `|`. Mods ship controllers of
/// one name in different bundles (KPlug's deepthroat and Omega's footjob
/// are both `khh_m_92`), and the H scenes keep them apart, as each is a
/// position of its own (`ExtendList`); none for a half without a
/// controller.
pub fn added_key(bundle: &str, controller: &str) -> String {
    if controller.is_empty() {
        return String::new();
    }
    format!("{}|{}", rk_vfs::index::norm(bundle), controller.to_ascii_lowercase())
}

/// The controller an [`added_key`] names, or the key itself when it is a
/// bare controller.
pub fn controller_of(key: &str) -> &str {
    key.rsplit('|').next().unwrap_or(key)
}

/// The cells of a table's rows, tab-separated (`GlobalMethod.GetListString`).
pub fn rows(text: &str) -> impl Iterator<Item = Vec<&str>> {
    text.split('\n')
        .map(|l| l.trim_end_matches('\r'))
        .filter(|l| !l.trim().is_empty())
        .map(|l| l.split('\t').collect())
}

/// What a look-at bone means for the shaft.
pub fn mode_of(look_at: &str) -> Option<Mode> {
    match look_at {
        "k_f_kokan_00" => Some(Mode::Vaginal),
        "k_f_ana_00" => Some(Mode::Anal),
        "k_f_head_00" => Some(Mode::Oral),
        _ => None,
    }
}

/// Whether BetterPenetration takes the shaft as in her at a state
/// (`DanAgent.SetupNewDanTarget`): the state holds its tip at a look-at
/// bone she has, or the state's name holds "IN", case as written. Out of
/// her, as in a lick or a pull out, the plugin does not bend the shaft
/// into her.
pub fn penetrates(state: &str, top_stick: bool, has_target: bool) -> bool {
    (top_stick && has_target) || state.contains("IN")
}

/// The aims of every H position, by the male's controller.
#[derive(Debug, Default, Clone)]
pub struct Aims {
    /// Male controller (lowercase) to its look-at file (lowercase), empty
    /// for a position the game knows without one.
    files: HashMap<String, String>,
    /// Look-at file to each state's look-at bone, empty for none, and
    /// whether the shaft's tip is held at it (`bTopStick`).
    states: HashMap<String, HashMap<String, (String, bool)>>,
    /// Look-at files of licking positions, whose head-targeted states do
    /// not aim (see `licks`).
    licking: HashSet<String>,
}

/// Whether a look-at file is a licking position's: it looks at her head
/// in some state, yet no head-targeted state has "IN" in its name.
///
/// A deliberate departure from BetterPenetration. The game's tables mark
/// the lick loops as top-stuck to `k_f_head_00` (`dan_khh_05`, `_21`,
/// `_22`, `_30`), so the plugin bends the shaft into her mouth while she
/// licks it, which looks wrong. Every blowjob table has a head-targeted
/// `IN_Loop` and keeps aiming.
pub fn licks<'a>(states: impl IntoIterator<Item = (&'a str, &'a str)>) -> bool {
    let mut head = false;
    // AiComi has a position for a limp partner alone, who licks nothing.
    for (state, bone) in states.into_iter().filter(|(s, _)| !s.starts_with("D_")) {
        if mode_of(bone) == Some(Mode::Oral) {
            if state.contains("IN") {
                return false;
            }
            head = true;
        }
    }
    head
}

/// Whether a look-at file, given as states and bones, aims at her mouth in
/// some state, and the states (lowercase) in which a licking position does.
fn at_mouth(states: &[(String, String)]) -> (bool, Vec<String>) {
    let head: Vec<String> = states
        .iter()
        .filter(|(_, bone)| mode_of(bone) == Some(Mode::Oral))
        .map(|(state, _)| state.to_ascii_lowercase())
        .collect();
    let lick = licks(states.iter().map(|(s, b)| (s.as_str(), b.as_str())));
    (!head.is_empty(), if lick { head } else { Vec::new() })
}

/// What AiComi's positions are numbered from in [`Half::position`], out of
/// the way of Koikatsu's.
const AICOMI_IDS: i32 = 1_000_000;

/// The `AnimationInfo` columns read here: the position's id, the male's
/// own controller and its look-at file (`HSceneProc.CreateAllAnimationList`).
pub(crate) const ID: usize = 1;
const MALE_CONTROLLER: usize = 15;
const LOOK_AT: usize = 19;
/// The female's own controller and her sound effect list (`fileSe`), as
/// `HSceneProc.CreateAllAnimationList` reads the row.
pub(crate) const FEMALE_CONTROLLER: usize = 27;
const FILE_SE: usize = 35;
/// The voice kinds of the position's first and second female, as
/// `main,sub` (`numMainVoiceID`, `numSubVoiceID`); empty for none.
const VOICE_IDS: usize = 50;
/// The controller of the third who takes part, another female or another
/// male, and the bundle it is in, which says which.
const THIRD_CONTROLLER: usize = 64;
const THIRD_BUNDLE: usize = 63;
const THIRD_BASE: usize = 59;

/// What an H mode (`HFlag.EMode`, the number of its `AnimationInfo`
/// list) is called, as the voice lists' situations name them.
pub fn mode_label(mode: i32) -> &'static str {
    match mode {
        0 => "Caress",
        1 => "Service",
        2 => "Intercourse",
        3 => "Masturbation",
        4 => "Peeping",
        5 => "Lesbian",
        6 => "Two-girl service",
        7 => "Two-girl intercourse",
        8 => "Two-partner service",
        9 => "Two-partner intercourse",
        10 => "Special",
        11 => "Group",
        _ => "Other",
    }
}

/// One half of an H position, found by its controller.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Half {
    /// The female's half, rather than the male's.
    pub female: bool,
    /// The position, as its mode and id (negative for one AnimationLoader
    /// adds), the same for both halves.
    pub position: (i32, i32),
    /// The position's sound effect list (`fileSe`), empty for none.
    pub sounds: String,
    /// The position as each set of voices knows it.
    pub koikatsu: Known,
    pub aicomi: Known,
    /// Its look-at file aims the shaft at her mouth in some state.
    pub oral: bool,
    /// For a licking position (`licks`), the states (lowercase) whose
    /// look-at row is her head: the lick loops, where the game's H faces
    /// put her tongue out with the mouth open (`HFaceList` mouth 21,
    /// `openMinMouth` 1, the "舐めループ" faces). Empty for any other.
    pub lick_states: Vec<String>,
}

impl Half {
    pub fn known_to(&self, set: Set) -> Known {
        match set {
            Set::Koikatsu => self.koikatsu,
            Set::Aicomi => self.aicomi,
        }
    }

    /// Whether her half licks the shaft in `state`.
    pub fn licks_in(&self, state: &str) -> bool {
        self.female && self.lick_states.iter().any(|s| s.eq_ignore_ascii_case(state))
    }
}

/// One part of an H position: the controller that names it (for
/// CharaStudio's H entries the override's, which `AnimationInfo` lists)
/// and whether it was made for a female's body.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Part {
    pub controller: String,
    pub female: bool,
}

/// What one part of an H position knows of the others, from the game's
/// data alone: its own controller, whether it is a female's, and every
/// other part, however many. Parts are of one position when each names
/// the other.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Pairing {
    pub position: String,
    pub female: bool,
    pub others: Vec<Part>,
}

impl Pairing {
    /// The females whose height counts for this part, the one it goes by
    /// first and the next in case nobody plays her: for a male the ones he
    /// is with, whose height he plays at, and for a female the others.
    pub fn heights(&self) -> impl Iterator<Item = &Part> {
        self.others.iter().filter(|p| p.female)
    }

    /// Whether two parts are of one position.
    pub fn pairs_with(&self, other: &Pairing) -> bool {
        let names = |a: &Pairing, b: &Pairing| {
            let mut others = a.others.iter();
            !b.position.is_empty() && others.any(|p| p.controller.eq_ignore_ascii_case(&b.position))
        };
        !self.position.eq_ignore_ascii_case(&other.position) && names(self, other) && names(other, self)
    }
}

/// Everyone who takes part in an H position.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Cast {
    /// Its H mode ([`mode_label`]).
    pub mode: i32,
    /// The females' parts first, the one whose height the males go by at
    /// the head.
    pub parts: Vec<Part>,
    /// The controllers in the order the game's tables of what holds what
    /// count them ([`crate::ties`]).
    pub counted: Vec<String>,
}

/// What `Halves` keeps of one `AnimationInfo` row.
struct Row {
    male: String,
    female: String,
    sounds: String,
    voices: (i32, i32),
    oral: bool,
    lick_states: Vec<String>,
    third: Option<Part>,
}

/// Each H position's halves by controller (lowercase), and the sound
/// effect list it plays; and who takes part in each position, also in
/// those of AiComi.
#[derive(Debug, Default, Clone)]
pub struct Halves {
    halves: HashMap<String, Half>,
    casts: Vec<Cast>,
    /// The cast of each controller (lowercase).
    cast_of: HashMap<String, usize>,
}

impl Halves {
    pub fn read(game: &Game) -> Halves {
        let added: Vec<(i32, String, String, i32)> = rk_vfs::animation_loader::load(&game.assets.index)
            .iter()
            .map(|p| {
                (
                    p.mode,
                    added_key(&p.path_male, &p.controller_male),
                    added_key(&p.path_female, &p.controller_female),
                    p.donor,
                )
            })
            .collect();
        Self::from_tables(
            |file| list_text(game, "h/list/", file),
            added
                .iter()
                .map(|(m, male, female, d)| (*m, male.as_str(), female.as_str(), *d)),
        )
    }

    /// As [`Halves::read`], with the parts of AiComi's positions, whose
    /// lists take seconds to open the first time.
    pub fn read_all(game: &Game) -> Halves {
        let mut halves = Self::read(game);
        halves.add_aicomi(game);
        halves
    }

    /// Adds AiComi's positions, as [`Halves::read_all`] has them.
    pub fn add_aicomi(&mut self, game: &Game) {
        let install = crate::aicomi::shared().ok();
        let looks: HashMap<_, _> = crate::aicomi::aims::tables(game, install.as_deref())
            .into_iter()
            .map(|(male, looks)| {
                let states: Vec<_> = looks.into_iter().map(|(state, bone, _)| (state, bone)).collect();
                (male, at_mouth(&states))
            })
            .collect();
        for (cast, listing) in crate::aicomi::animations::casts(game, install.as_deref()) {
            let males = cast.parts.iter().filter(|p| !p.female);
            let looks = males.filter_map(|p| looks.get(&p.controller.to_ascii_lowercase()));
            let (oral, lick_states) = looks.max_by_key(|(oral, _)| *oral).cloned().unwrap_or_default();
            let sounds = match listing.sounds.as_str() {
                "" => String::new(),
                name => format!("{}{name}", crate::aicomi::animations::PREFIX),
            };
            let mut koikatsu = stand_in::in_koikatsu(listing.mode, listing.kind, listing.voice);
            let like = (koikatsu.mode, koikatsu.id);
            if let Some(half) = self.halves.values().find(|h| h.position == like) {
                koikatsu.voices = half.koikatsu.voices;
            }
            let aicomi = Known {
                own: true,
                ..Known::like(listing.mode, listing.id)
            };
            for part in &cast.parts {
                let half = || Half {
                    female: part.female,
                    position: (cast.mode, AICOMI_IDS + listing.id),
                    sounds: sounds.clone(),
                    koikatsu,
                    aicomi,
                    oral,
                    lick_states: lick_states.clone(),
                };
                self.halves
                    .entry(part.controller.to_ascii_lowercase())
                    .or_insert_with(half);
            }
            self.add_cast(cast, false);
        }
    }

    /// The controller of the `n`th female or male of the position
    /// `controller` is a part of, as the games' tables of sounds count them.
    pub fn counted_of(&self, controller: &str, female: bool, n: usize) -> Option<&str> {
        let cast = self.cast(controller)?;
        let of_sex = |c: &&String| cast.parts.iter().any(|p| p.controller == **c && p.female == female);
        cast.counted.iter().filter(of_sex).nth(n).map(String::as_str)
    }

    /// Which of a position's females `controller` is, from 0, as the games'
    /// lists count them; none for one that is alone.
    pub fn female_number(&self, controller: &str) -> Option<usize> {
        let is = |n: &usize| {
            let nth = self.counted_of(controller, true, *n);
            nth.is_some_and(|c| c.eq_ignore_ascii_case(controller))
        };
        (0..4).find(is)
    }

    /// Notes who takes part in a position; one with a single part has
    /// nobody to find. A part that is in several positions keeps the
    /// first, or the last with `replace`.
    fn add_cast(&mut self, cast: Cast, replace: bool) {
        let Cast {
            mode,
            mut parts,
            mut counted,
        } = cast;
        parts.retain(|p| !p.controller.is_empty());
        for part in &mut parts {
            part.controller.make_ascii_lowercase();
        }
        for controller in &mut counted {
            controller.make_ascii_lowercase();
        }
        parts.sort_by_key(|p| !p.female);
        if parts.len() < 2 {
            return;
        }
        let at = self.casts.len();
        for part in &parts {
            if replace || !self.cast_of.contains_key(&part.controller) {
                self.cast_of.insert(part.controller.clone(), at);
            }
        }
        self.casts.push(Cast { mode, parts, counted });
    }

    /// Who takes part in the position a controller is a part of.
    pub fn cast(&self, controller: &str) -> Option<&Cast> {
        self.casts.get(*self.cast_of.get(&controller.to_ascii_lowercase())?)
    }

    /// From the tables as `text` gives them by name, and the positions
    /// AnimationLoader adds as (mode, male controller, female controller,
    /// donor id), which take their donor's list. A controller given as an
    /// [`added_key`] is known by that key, and by its bare name too where
    /// no row of the game's and no earlier position has that name, as the
    /// files of animations taken before the keys name it.
    pub fn from_tables<'a>(
        text: impl Fn(&str) -> String,
        added: impl IntoIterator<Item = (i32, &'a str, &'a str, i32)>,
    ) -> Halves {
        // A later row of the same mode and id replaces the earlier one, as
        // the game finds the position by id before it reads the row.
        let mut by_id: HashMap<(i32, i32), Row> = HashMap::new();
        // Each look-at file, read once, to whether a state aims at her
        // mouth, and the lick states of a licking position's.
        let mut oral_files: HashMap<String, (bool, Vec<String>)> = HashMap::new();
        let mut oral = |file: &str| {
            let file = file.to_ascii_lowercase();
            if file.is_empty() {
                return (false, Vec::new());
            }
            oral_files
                .entry(file)
                .or_insert_with_key(|file| {
                    let table = text(file);
                    let states: Vec<(String, String)> = rows(&table)
                        .filter_map(|row| Some((row.first()?.trim().to_owned(), row.get(2)?.trim().to_owned())))
                        .collect();
                    at_mouth(&states)
                })
                .clone()
        };
        for mode in 0..10 {
            for row in rows(&text(&format!("AnimationInfo_{mode:02}"))) {
                let cell = |i: usize| row.get(i).map(|c| c.trim()).unwrap_or_default().to_owned();
                if let Ok(id) = cell(ID).parse::<i32>() {
                    // `main,sub`, both read as numbers, or none.
                    let voices = cell(VOICE_IDS);
                    let voices = match voices.split(',').collect::<Vec<_>>()[..] {
                        [main, sub] => (main.trim().parse().unwrap_or(0), sub.trim().parse().unwrap_or(0)),
                        _ => (-1, -1),
                    };
                    let (oral, lick_states) = oral(&cell(LOOK_AT));
                    let third = cell(THIRD_CONTROLLER);
                    let male = [THIRD_BUNDLE, THIRD_BASE].iter().any(|&i| cell(i).contains("/male/"));
                    let third = (!third.is_empty()).then_some(Part {
                        controller: third,
                        female: !male,
                    });
                    by_id.insert(
                        (mode, id),
                        Row {
                            male: cell(MALE_CONTROLLER),
                            female: cell(FEMALE_CONTROLLER),
                            sounds: cell(FILE_SE),
                            voices,
                            oral,
                            lick_states,
                            third,
                        },
                    );
                }
            }
        }
        let mut out = Halves::default();
        // `HSceneProc` lists the first female, the male and then the third.
        let cast = |mode: i32, parts: Vec<Part>| Cast {
            mode,
            counted: parts.iter().map(|p| p.controller.clone()).collect(),
            parts,
        };
        let pair = |male: &str, female: &str| {
            let part = |c: &str, female| Part {
                controller: c.to_owned(),
                female,
            };
            vec![part(female, true), part(male, false)]
        };
        let mut halves = HashMap::new();
        let mut put = |position: (i32, i32), listed: i32, male: &str, female: &str, row: &Row, replace: bool| {
            for (controller, is_female) in [(male, false), (female, true)] {
                let key = controller.to_ascii_lowercase();
                if controller.is_empty() || !replace && halves.contains_key(&key) {
                    continue;
                }
                let half = Half {
                    female: is_female,
                    position,
                    sounds: row.sounds.clone(),
                    koikatsu: Known {
                        mode: position.0,
                        id: listed,
                        voices: row.voices,
                        own: true,
                    },
                    aicomi: stand_in::in_aicomi((position.0, listed), row.oral),
                    oral: row.oral,
                    lick_states: row.lick_states.clone(),
                };
                halves.insert(key, half);
            }
        };
        let mut ids: Vec<_> = by_id.iter().collect();
        ids.sort_by_key(|(k, _)| **k);
        for (&position, row) in ids {
            put(position, position.1, &row.male, &row.female, row, true);
            let mut parts = pair(&row.male, &row.female);
            parts.extend(row.third.clone());
            // The odd numbers of these modes are the even ones with the
            // females changed over. The male is with the same part in both:
            // `HSceneProc.ChangeAnimator` turns the order back for what the
            // hands hold and `H3PSonyu` for the item's height.
            if matches!(position.0, 6 | 7) && position.1 % 2 == 1 && parts.len() == 3 {
                parts.swap(0, 2);
            }
            out.add_cast(cast(position.0, parts), true);
        }
        for (i, (mode, male, female, donor)) in added.into_iter().enumerate() {
            if let Some(row) = by_id.get(&(mode, donor)) {
                // The game's own rows win over an added position's.
                put((mode, -1 - i as i32), donor, male, female, row, false);
                out.add_cast(cast(mode, pair(male, female)), false);
                out.add_cast(cast(mode, pair(controller_of(male), controller_of(female))), false);
                put(
                    (mode, -1 - i as i32),
                    donor,
                    controller_of(male),
                    controller_of(female),
                    row,
                    false,
                );
            }
        }
        out.halves = halves;
        out
    }

    /// Every half, by its controller (lowercase).
    pub fn iter(&self) -> impl Iterator<Item = (&String, &Half)> {
        self.halves.iter()
    }

    /// The half of an H position a controller plays.
    pub fn of(&self, controller: &str) -> Option<&Half> {
        self.halves.get(&controller.to_ascii_lowercase())
    }

    /// What a part of an H position keeps to find the others, for the
    /// position controller it plays.
    pub fn pairing(&self, controller: &str) -> Option<Pairing> {
        let position = controller.to_ascii_lowercase();
        let parts = &self.cast(&position)?.parts;
        Some(Pairing {
            female: parts.iter().find(|p| p.controller == position)?.female,
            others: parts.iter().filter(|p| p.controller != position).cloned().collect(),
            position,
        })
    }

    /// Whom a table of a part means by its numbers: for each, from 0 the
    /// part itself, where the other is in [`Pairing::others`], counted
    /// from 1.
    pub fn counted(&self, controller: &str) -> Option<Vec<usize>> {
        let own = controller.to_ascii_lowercase();
        let cast = self.cast(&own)?;
        let others: Vec<&Part> = cast.parts.iter().filter(|p| p.controller != own).collect();
        let mut out = vec![0];
        for name in cast.counted.iter().filter(|c| **c != own) {
            out.push(1 + others.iter().position(|p| p.controller == *name)?);
        }
        Some(out)
    }

    /// Every part's controller (lowercase), of those with nobody else too.
    pub fn parts(&self) -> impl Iterator<Item = &str> {
        self.cast_of.keys().chain(self.halves.keys()).map(String::as_str)
    }

    pub fn len(&self) -> usize {
        self.halves.len()
    }

    pub fn is_empty(&self) -> bool {
        self.halves.is_empty()
    }
}

impl Aims {
    pub fn read(game: &Game) -> Aims {
        let added: Vec<(i32, String, i32)> = rk_vfs::animation_loader::load(&game.assets.index)
            .iter()
            .map(|p| (p.mode, added_key(&p.path_male, &p.controller_male), p.donor))
            .collect();
        Self::from_tables(
            |file| list_text(game, "h/list/", file),
            added.iter().map(|(m, c, d)| (*m, c.as_str(), *d)),
        )
    }

    /// From the tables as `text` gives them by name, and the positions
    /// AnimationLoader adds as (mode, male controller, donor id); a
    /// controller given as an [`added_key`] is known by it and, where the
    /// name is free, by its bare name, as for [`Halves::from_tables`].
    pub fn from_tables<'a>(
        text: impl Fn(&str) -> String,
        added: impl IntoIterator<Item = (i32, &'a str, i32)>,
    ) -> Aims {
        // AnimationLoader's positions take their donor's look-at file, so
        // also whether it licks.
        let mut aims = Aims::default();
        // Each mode's positions by id, for the donors.
        let mut by_id: HashMap<(i32, i32), String> = HashMap::new();
        for mode in 0..10 {
            let table = text(&format!("AnimationInfo_{mode:02}"));
            for row in rows(&table) {
                let cell = |i: usize| row.get(i).map(|c| c.trim()).unwrap_or_default();
                let (controller, file) = (cell(MALE_CONTROLLER), cell(LOOK_AT));
                if let Ok(id) = cell(ID).parse::<i32>() {
                    by_id.insert((mode, id), file.to_ascii_lowercase());
                }
                // A row without a file is a position whose shaft the game
                // never aims; a controller another row gives a file keeps it.
                if !controller.is_empty() {
                    let file = file.to_ascii_lowercase();
                    let known = aims.files.entry(controller.to_ascii_lowercase()).or_default();
                    if !file.is_empty() {
                        *known = file;
                    }
                }
            }
        }
        for (mode, controller, donor) in added {
            if let Some(file) = by_id.get(&(mode, donor)) {
                for key in [controller, controller_of(controller)] {
                    if !key.is_empty() {
                        aims.files
                            .entry(key.to_ascii_lowercase())
                            .or_insert_with(|| file.clone());
                    }
                }
            }
        }
        let files: Vec<String> = aims.files.values().cloned().collect();
        for file in files {
            if file.is_empty() || aims.states.contains_key(&file) {
                continue;
            }
            // Motion, female, look-at bone, top stick, ... (`Lookat_dan.LoadList`,
            // which takes the stick for a "1" only).
            let table = text(&file);
            let states = rows(&table)
                .filter_map(|row| {
                    let stick = row.get(3).is_some_and(|c| c.trim() == "1");
                    Some((row.first()?.trim().to_owned(), (row.get(2)?.trim().to_owned(), stick)))
                })
                .collect();
            aims.add_file(file, states);
        }
        aims
    }

    fn add_file(&mut self, file: String, states: HashMap<String, (String, bool)>) {
        if licks(states.iter().map(|(s, (b, _))| (s.as_str(), b.as_str()))) {
            self.licking.insert(file.clone());
        }
        self.states.insert(file, states);
    }

    /// Adds AiComi's positions, whose lists take a while to open.
    pub fn add_aicomi(&mut self, game: &Game) {
        let install = crate::aicomi::shared().ok();
        for (cast, _) in crate::aicomi::animations::casts(game, install.as_deref()) {
            for part in cast.parts.into_iter().filter(|p| !p.female) {
                self.files.entry(part.controller.to_ascii_lowercase()).or_default();
            }
        }
        for (controller, table) in crate::aicomi::aims::tables(game, install.as_deref()) {
            let file = format!("lookatpenis/{controller}");
            let states = table.into_iter().map(|(state, bone, held)| (state, (bone, held)));
            self.add_file(file.clone(), states.collect());
            self.files.insert(controller, file);
        }
    }

    /// Whether it knows the position a male's controller is of.
    pub fn knows(&self, controller: &str) -> bool {
        self.files.contains_key(&controller.to_ascii_lowercase())
    }

    /// Where the position whose male plays `controller` aims at `state`:
    /// `None` when the game does not know the position, `Some(None)` when
    /// it knows it and the shaft is not in her there, as in every state of
    /// a position without a look-at file (a handjob, a footjob): there
    /// `Lookat_dan` has no target and BetterPenetration leaves the shaft
    /// as the animation holds it (`AdjustDanToTargetNull`).
    pub fn aim(&self, controller: &str, state: &str) -> Option<Option<Mode>> {
        let file = self.files.get(&controller.to_ascii_lowercase())?;
        if file.is_empty() {
            return Some(None);
        }
        let Some((bone, stick)) = self.states.get(file)?.get(state) else {
            return Some(None);
        };
        let mode = mode_of(bone);
        if mode == Some(Mode::Oral) && self.licking.contains(file) {
            return Some(None);
        }
        Some(mode.filter(|_| penetrates(state, *stick, mode.is_some())))
    }

    /// How many positions it knows.
    pub fn len(&self) -> usize {
        self.files.len()
    }

    pub fn is_empty(&self) -> bool {
        self.files.is_empty()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn tables(name: &str) -> String {
        let row = |id: &str, controller: &str, look: &str| {
            let mut cells = vec![""; 30];
            cells[0] = "name";
            cells[ID] = id;
            cells[MALE_CONTROLLER] = controller;
            cells[LOOK_AT] = look;
            cells.join("\t")
        };
        match name {
            "AnimationInfo_01" => [
                row("0", "khh_m_00", ""),
                row("5", "khh_m_05", "dan_khh_05"),
                row("7", "khh_m_07", "dan_khh_07"),
            ]
            .join("\r\n"),
            "AnimationInfo_02" => [row("0", "khs_m_00", "dan_khs_00"), row("2", "khs_m_02", "dan_khs_02")].join("\r\n"),
            "dan_khh_07" => [
                "Idle\t0\t\t0",
                "WLoop\t0\tk_f_head_00\t1\t0",
                // A lick: her mouth looked at, the tip not held there.
                "Lick_Loop\t0\tk_f_head_00\t0\t0",
                "IN_Loop\t0\tk_f_head_00\t0\t0",
            ]
            .join("\r\n"),
            // A licking position: its lick loops top-stuck to her head, as
            // the game's tables have them, with no "IN" state.
            "dan_khh_05" => [
                "Idle\t0\t\t0",
                "SLoop\t0\tk_f_head_00\t1\t0",
                "WLoop\t0\tk_f_head_00\t1\t0",
                "OLoop\t0\tk_f_head_00\t1\t0",
            ]
            .join("\r\n"),
            "dan_khs_00" => [
                "Idle\t0\t\t0",
                "WLoop\t0\tk_f_kokan_00\t1\t0",
                "Pull\t0\t\t0",
                "M_OUT_Loop\t0\tk_f_kokan_00\t0\t0",
            ]
            .join("\r\n"),
            "dan_khs_02" => "A_WLoop\t0\tk_f_ana_00\t1\t0\r\nWLoop\t0\tk_f_kokan_00\t1\t0\r\n".into(),
            _ => String::new(),
        }
    }

    #[test]
    fn each_state_aims_where_the_games_file_says() {
        let aims = Aims::from_tables(tables, [(2, "khs_m_n98", 2), (1, "khh_m_x", 0), (1, "khh_m_lick", 5)]);
        assert_eq!(aims.aim("khs_m_00", "WLoop"), Some(Some(Mode::Vaginal)));
        assert_eq!(aims.aim("KHS_M_00", "Idle"), Some(None), "out of her while idle");
        assert_eq!(aims.aim("khs_m_00", "Pull"), Some(None));
        assert_eq!(aims.aim("khs_m_02", "A_WLoop"), Some(Some(Mode::Anal)));
        assert_eq!(aims.aim("khh_m_07", "WLoop"), Some(Some(Mode::Oral)));
        assert_eq!(
            aims.aim("khh_m_00", "WLoop"),
            Some(None),
            "a handjob has no look-at file: known, never aimed"
        );
        // BetterPenetration's gate: the tip held at her or "IN" in the name.
        assert_eq!(aims.aim("khh_m_07", "Lick_Loop"), Some(None), "a lick does not go in");
        assert_eq!(aims.aim("khh_m_07", "IN_Loop"), Some(Some(Mode::Oral)));
        assert_eq!(aims.aim("khs_m_00", "M_OUT_Loop"), Some(None), "out of her to finish");
        // Renkatsu's own rule: a licking position does not aim at her mouth.
        assert_eq!(aims.aim("khh_m_05", "SLoop"), Some(None), "a lick");
        assert_eq!(aims.aim("khh_m_05", "WLoop"), Some(None));
        assert_eq!(aims.aim("khh_m_lick", "SLoop"), Some(None), "its donor licks");
        assert!(licks([("SLoop", "k_f_head_00")]));
        assert!(!licks([("SLoop", "k_f_head_00"), ("IN_Loop", "k_f_head_00")]));
        assert!(!licks([("WLoop", "k_f_kokan_00")]), "not at her head");
        assert!(penetrates("Drink_IN", false, false));
        assert!(!penetrates("Insert", false, true), "the case as written");
        assert!(!penetrates("WLoop", true, false), "a held tip with no target");
        // AnimationLoader's positions take their donor's file.
        assert_eq!(aims.aim("khs_m_n98", "A_WLoop"), Some(Some(Mode::Anal)));
        assert_eq!(aims.aim("khh_m_x", "WLoop"), Some(None), "its donor has no file");
        let gone = Aims::from_tables(tables, [(1, "khh_m_y", 99)]);
        assert_eq!(gone.aim("khh_m_y", "WLoop"), None, "a donor the game lacks");
        assert_eq!(aims.aim("mixamo", "Take 001"), None);
    }

    #[test]
    fn each_controller_finds_its_half_and_the_positions_sounds() {
        let row = |id: &str, male: &str, female: &str, se: &str| {
            let mut cells = vec![""; 60];
            cells[ID] = id;
            cells[MALE_CONTROLLER] = male;
            cells[FEMALE_CONTROLLER] = female;
            cells[FILE_SE] = se;
            if id == "0" {
                cells[VOICE_IDS] = "1,0";
            }
            cells.join("\t")
        };
        let text = |name: &str| match name {
            "AnimationInfo_02" => [
                row("0", "khs_m_00", "khs_f_00", "se_khs_n00"),
                row("1", "khs_m_01", "khs_f_01", "old"),
                // A later row of the same id replaces the earlier one.
                row("1", "khs_m_01", "khs_f_01", "se_khs_n01"),
            ]
            .join("\r\n"),
            "AnimationInfo_01" => row("3", "khh_m_03", "khh_f_03", ""),
            _ => String::new(),
        };
        let halves = Halves::from_tables(text, [(2, "khs_m_n98", "KHS_F_N98", 1), (2, "khs_m_00", "x", 1)]);
        let her = halves.of("KHS_F_00").unwrap();
        let him = halves.of("khs_m_00").unwrap();
        assert!(her.female && !him.female);
        assert_eq!((her.position, her.sounds.as_str()), ((2, 0), "se_khs_n00"));
        assert_eq!(him.position, her.position);
        assert_eq!(halves.of("khs_f_01").unwrap().sounds, "se_khs_n01");
        assert_eq!(halves.of("khh_f_03").unwrap().sounds, "", "a position without a list");
        // AnimationLoader's positions take their donor's list; the game's
        // own controllers keep theirs.
        let added = halves.of("khs_f_n98").unwrap();
        assert_eq!(added.sounds, "se_khs_n01");
        // The lists know it by its donor's id; the game's by their own.
        assert_eq!((added.koikatsu.id, her.koikatsu.id), (1, 0));
        assert_eq!((her.koikatsu.voices, added.koikatsu.voices), ((1, 0), (-1, -1)));
        assert_eq!(halves.of("khs_m_n98").unwrap().position, added.position);
        assert_eq!(halves.of("khs_m_00").unwrap().sounds, "se_khs_n00");
        assert!(halves.of("mixamo").is_none());
    }

    #[test]
    fn a_position_is_oral_by_its_look_at_file() {
        let row = |id: &str, male: &str, female: &str, look: &str| {
            let mut cells = vec![""; 40];
            cells[ID] = id;
            cells[MALE_CONTROLLER] = male;
            cells[LOOK_AT] = look;
            cells[FEMALE_CONTROLLER] = female;
            cells.join("\t")
        };
        let text = |name: &str| match name {
            "AnimationInfo_01" => [
                row("0", "khh_m_00", "khh_f_00", ""),
                row("7", "khh_m_07", "khh_f_07", "dan_khh_07"),
                row("11", "khh_m_11", "khh_f_11", "dan_khh_11"),
                row("5", "khh_m_05", "khh_f_05", "dan_khh_05"),
            ]
            .join("\r\n"),
            "dan_khh_05" => "Idle\t0\t\t0\r\nWLoop\t0\tk_f_head_00\t1\t0\r\nM_OUT_Loop\t0\tk_f_head_00\t1\t0".into(),
            "dan_khh_07" => "Idle\t0\t\t0\r\nWLoop\t0\tk_f_head_00\t1\t0\r\nIN_Loop\t0\tk_f_head_00\t1\t0".into(),
            "dan_khh_11" => "WLoop\t0\tk_f_spine03_03\t1\t0".into(),
            _ => String::new(),
        };
        let halves = Halves::from_tables(text, [(1, "khh_m_x", "khh_f_x", 7)]);
        assert!(halves.of("khh_f_07").unwrap().oral, "in every state of it");
        assert!(halves.of("khh_m_07").unwrap().oral);
        assert!(!halves.of("khh_f_00").unwrap().oral, "a handjob");
        assert!(!halves.of("khh_f_11").unwrap().oral, "a titjob");
        assert!(halves.of("khh_f_x").unwrap().oral, "its donor's");
        assert!(halves.of("khh_f_07").unwrap().lick_states.is_empty(), "a blowjob");
        assert!(halves.of("khh_f_05").unwrap().licks_in("WLoop"));
        assert!(halves.of("khh_f_05").unwrap().licks_in("m_out_loop"));
        assert!(!halves.of("khh_f_05").unwrap().licks_in("Idle"));
        assert!(!halves.of("khh_m_05").unwrap().licks_in("WLoop"), "his half");
    }

    #[test]
    fn a_position_of_three_names_everyone_in_it() {
        let row = |id: &str, male: &str, female: &str, third: [&str; 2]| {
            let mut cells = vec![""; 90];
            (cells[ID], cells[MALE_CONTROLLER], cells[FEMALE_CONTROLLER]) = (id, male, female);
            [cells[THIRD_BUNDLE], cells[THIRD_CONTROLLER]] = third;
            cells.join("\t")
        };
        let text = |file: &str| match file {
            // The same three, the females the other way round.
            "AnimationInfo_07" => [
                row("0", "m_00", "F_00", ["h/anim/female/07.unity3d", "f_01"]),
                row("1", "m_00", "f_01", ["h/anim/female/07.unity3d", "F_00"]),
            ]
            .join("\r\n"),
            "AnimationInfo_08" => row("0", "m_08_a", "f_08", ["h/anim/male/08.unity3d", "m_08_b"]),
            "AnimationInfo_05" => row("0", "", "f_05_a", ["h/anim/female/05.unity3d", "f_05_b"]),
            "AnimationInfo_03" => row("0", "", "alone", ["", ""]),
            _ => String::new(),
        };
        let halves = Halves::from_tables(text, []);
        let of = |c: &str| halves.pairing(c).unwrap();
        let everyone = |all: &[&str]| {
            for a in all {
                for b in all {
                    assert_eq!(of(a).pairs_with(&of(b)), a != b, "{a} {b}");
                }
            }
        };
        everyone(&["m_00", "f_00", "f_01"]);
        everyone(&["m_08_a", "m_08_b", "f_08"]);
        everyone(&["f_05_a", "f_05_b"]);
        assert!(!of("f_00").pairs_with(&of("m_08_a")));
        assert!(!of("m_08_b").female && of("f_01").female && of("f_05_b").female);
        assert_eq!(of("m_00").others.len(), 2);
        // His height goes by the same one in both.
        assert_eq!(of("m_00").heights().next().unwrap().controller, "f_00");
        assert_eq!(halves.cast("f_08").map(|c| (c.mode, c.parts.len())), Some((8, 3)));
        assert!(halves.pairing("alone").is_none());
    }

    #[test]
    fn the_games_positions_read() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let aims = Aims::read(&game);
        if aims.is_empty() {
            eprintln!("skipped: no H lists");
            return;
        }
        eprintln!("{} positions aim", aims.len());
        let mut licking: Vec<_> = aims.licking.iter().collect();
        licking.sort();
        eprintln!("licking: {licking:?}");
        for file in [
            "dan_khh_07",
            "dan_khh_08",
            "dan_khh_15",
            "dan_khh_24",
            "dan_khh_31",
            "dan_khh_39",
        ] {
            assert!(!aims.licking.contains(file), "{file} is a blowjob");
        }
        assert_eq!(aims.aim("khs_m_00", "WLoop"), Some(Some(Mode::Vaginal)));
        assert_eq!(aims.aim("khs_m_02", "A_WLoop"), Some(Some(Mode::Anal)));
        assert_eq!(aims.aim("khh_m_07", "WLoop"), Some(Some(Mode::Oral)));
        assert_eq!(aims.aim("khh_m_11", "WLoop"), Some(None), "a titjob aims at her chest");
        // CharaStudio's own H entries name the same controllers.
        let library = crate::animations::Library::read(&game);
        let mut known = 0;
        let mut h = 0;
        for e in library.entries.iter().filter(|e| e.h && e.group % 2 == 1) {
            h += 1;
            if aims.aim(&e.override_controller, &e.state).is_some() {
                known += 1;
            }
        }
        eprintln!("{known} of {h} male H entries known");
        let bj = library.find(3, 116, 1).expect("Studio's one-handed blowjob, his half");
        assert_eq!(
            aims.aim(&bj.override_controller, &bj.state),
            Some(Some(Mode::Oral)),
            "{bj:?}"
        );
        let doggy = library.find(5, 145, 3).expect("Studio's doggy-style anal, his half");
        assert_eq!(
            aims.aim(&doggy.override_controller, &doggy.state),
            Some(Some(Mode::Anal)),
            "{doggy:?}"
        );
    }

    #[test]
    fn positions_of_aicomi_aim_and_sound() {
        let (Ok(game), Ok(_)) = (Game::open_user(&[]), crate::aicomi::shared()) else {
            eprintln!("skipped: no content");
            return;
        };
        let halves = Halves::read_all(&game);
        let mut aims = Aims::default();
        aims.add_aicomi(&game);
        assert_eq!(aims.aim("sou_m_00", "WLoop"), Some(Some(Mode::Vaginal)));
        assert_eq!(aims.aim("hou_m_00", "WLoop"), Some(Some(Mode::Oral)));
        // One without a table, and one that licks.
        assert_eq!(aims.aim("aib_m_08", "WLoop"), Some(None));
        assert_eq!(aims.aim("hou_m_12", "WLoop"), Some(None));
        assert!(halves.of("hou_f_12").unwrap().licks_in("WLoop"));
        // The limp partner's own position.
        assert_eq!(aims.aim("hou_m_10", "D_WLoop"), Some(Some(Mode::Oral)));
        let list = |controller: &str| {
            let half = halves.of(controller).unwrap();
            crate::sound_cues::CueList::read(&game, &half.sounds)
        };
        assert_eq!(list("sou_f_00").of_state("WLoop").count(), 1);
        assert_eq!(
            halves.of("sou_f_00").unwrap().position,
            halves.of("sou_m_00").unwrap().position
        );
        // Its breathing is that of a Koikatsu position of the same kind.
        let (hers, like) = (halves.of("hou_f_00").unwrap(), halves.of("khh_f_07").unwrap());
        assert!(
            hers.aicomi.own && !hers.koikatsu.own && hers.oral && like.oral,
            "{hers:?}"
        );
        assert_eq!(halves.counted_of("3p_m2f_f_00", false, 1), Some("3p_m2f_m2_00"));
        assert_eq!(halves.counted_of("3p_m2f_m2_00", true, 0), Some("3p_m2f_f_00"));
    }
}
