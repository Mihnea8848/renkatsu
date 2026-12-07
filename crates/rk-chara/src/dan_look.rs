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
use rk_unityfs::{class, UObject};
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
        for f in &bundle.files {
            for info in f.sf.objects_of(class::TEXT_ASSET) {
                if f.sf.name(info).is_some_and(|n| n.eq_ignore_ascii_case(file)) {
                    let text: Option<UObject> = f.sf.read(info).ok();
                    if let Some(t) = text.as_ref().and_then(|o| o.str("m_Script")) {
                        out.push_str(t);
                        if !out.ends_with('\n') {
                            out.push('\n');
                        }
                    }
                }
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
    for (state, bone) in states {
        if mode_of(bone) == Some(Mode::Oral) {
            if state.contains("IN") {
                return false;
            }
            head = true;
        }
    }
    head
}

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
    /// The id the game's voice and breath lists know the position by: its
    /// own, or for a position AnimationLoader adds, its donor's.
    pub listed: i32,
    /// The voice kinds of its first and second female (`numMainVoiceID`,
    /// `numSubVoiceID`), -1 for none.
    pub voices: (i32, i32),
    /// Its look-at file aims the shaft at her mouth in some state.
    pub oral: bool,
    /// For a licking position (`licks`), the states (lowercase) whose
    /// look-at row is her head: the lick loops, where the game's H faces
    /// put her tongue out with the mouth open (`HFaceList` mouth 21,
    /// `openMinMouth` 1, the "舐めループ" faces). Empty for any other.
    pub lick_states: Vec<String>,
}

impl Half {
    /// Whether her half licks the shaft in `state`.
    pub fn licks_in(&self, state: &str) -> bool {
        self.female && self.lick_states.iter().any(|s| s.eq_ignore_ascii_case(state))
    }
}

/// What one half of an H position knows of the pair, from the game's
/// data alone: the controller that names its half (for CharaStudio's H
/// entries the override's, which `AnimationInfo` lists), its partner's
/// and whether it is the female's half. Two halves are a pair when each
/// names the other.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Pairing {
    pub position: String,
    pub partner: String,
    pub female: bool,
}

impl Pairing {
    /// Whether two halves are the two halves of one position.
    pub fn pairs_with(&self, other: &Pairing) -> bool {
        self.female != other.female
            && !self.position.is_empty()
            && self.position.eq_ignore_ascii_case(&other.partner)
            && other.position.eq_ignore_ascii_case(&self.partner)
    }
}

/// What `Halves` keeps of one `AnimationInfo` row.
struct Row {
    male: String,
    female: String,
    sounds: String,
    voices: (i32, i32),
    oral: bool,
    lick_states: Vec<String>,
}

/// Each H position's halves by controller (lowercase), and the sound
/// effect list it plays.
#[derive(Debug, Default, Clone)]
pub struct Halves(HashMap<String, Half>);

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
                    let head: Vec<String> = states
                        .iter()
                        .filter(|(_, bone)| mode_of(bone) == Some(Mode::Oral))
                        .map(|(state, _)| state.to_ascii_lowercase())
                        .collect();
                    let lick = licks(states.iter().map(|(s, b)| (s.as_str(), b.as_str())));
                    (!head.is_empty(), if lick { head } else { Vec::new() })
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
                    by_id.insert(
                        (mode, id),
                        Row {
                            male: cell(MALE_CONTROLLER),
                            female: cell(FEMALE_CONTROLLER),
                            sounds: cell(FILE_SE),
                            voices,
                            oral,
                            lick_states,
                        },
                    );
                }
            }
        }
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
                    listed,
                    voices: row.voices,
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
        }
        for (i, (mode, male, female, donor)) in added.into_iter().enumerate() {
            if let Some(row) = by_id.get(&(mode, donor)) {
                // The game's own rows win over an added position's.
                put((mode, -1 - i as i32), donor, male, female, row, false);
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
        Halves(halves)
    }

    /// Every half, by its controller (lowercase).
    pub fn iter(&self) -> impl Iterator<Item = (&String, &Half)> {
        self.0.iter()
    }

    /// The half of an H position a controller plays.
    pub fn of(&self, controller: &str) -> Option<&Half> {
        self.0.get(&controller.to_ascii_lowercase())
    }

    /// Who plays the other half of the position a controller plays: the
    /// partner's controller (lowercase), from the same `AnimationInfo`
    /// row or the same AnimationLoader position.
    pub fn partner(&self, controller: &str) -> Option<&str> {
        let mine = self.of(controller)?;
        // An added position's partner by the same kind of name.
        let keyed = controller.contains('|');
        let mut theirs: Vec<&String> = self
            .0
            .iter()
            .filter(|(c, h)| h.position == mine.position && h.female != mine.female && c.contains('|') == keyed)
            .map(|(c, _)| c)
            .collect();
        // One row names one partner; sorted so that a clash ends the same
        // way every time.
        theirs.sort();
        theirs.first().map(|c| c.as_str())
    }

    /// What a half of an H position keeps to find its partner, for the
    /// position controller it plays.
    pub fn pairing(&self, controller: &str) -> Option<Pairing> {
        let half = self.of(controller)?;
        Some(Pairing {
            position: controller.to_ascii_lowercase(),
            partner: self.partner(controller)?.to_owned(),
            female: half.female,
        })
    }

    pub fn len(&self) -> usize {
        self.0.len()
    }

    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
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
            let states: HashMap<String, (String, bool)> = rows(&table)
                .filter_map(|row| {
                    let stick = row.get(3).is_some_and(|c| c.trim() == "1");
                    Some((row.first()?.trim().to_owned(), (row.get(2)?.trim().to_owned(), stick)))
                })
                .collect();
            if licks(states.iter().map(|(s, (b, _))| (s.as_str(), b.as_str()))) {
                aims.licking.insert(file.clone());
            }
            aims.states.insert(file, states);
        }
        aims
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
        assert_eq!((added.listed, her.listed), (1, 0));
        assert_eq!((her.voices, added.voices), ((1, 0), (-1, -1)));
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
}
