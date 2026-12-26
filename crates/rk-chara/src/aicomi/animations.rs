// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's animations in the library: the character maker's poses, what
//! its characters do through the day, their talk, and the H scenes'.
//!
//! Their bundles stand under [`PREFIX`] in the library, in scenes and in
//! packages, which tells them from Koikatsu's.

use super::lists::Mp;
use crate::animations::{Entry, Library, Source};
use crate::dan_look::{Cast, Part as CastPart};
use anyhow::{bail, Result};
use rk_unityfs::animation::{crc32, AnimatorController};
use rk_unityfs::class;
use rk_vfs::Game;
use std::collections::{BTreeMap, HashMap, HashSet};
use std::sync::Arc;

/// What the paths of AiComi's bundles start with outside of AiComi.
pub const PREFIX: &str = "aicomi/";

/// The content a bundle is read from, and the path it has there.
pub enum Place<'a> {
    Given(&'a Game, &'a str),
    Aicomi(Arc<super::Install>, &'a str),
}

impl Place<'_> {
    pub fn game(&self) -> &Game {
        match self {
            Place::Given(game, _) => game,
            Place::Aicomi(install, _) => &install.game,
        }
    }

    pub fn bundle(&self) -> &str {
        match self {
            Place::Given(_, bundle) | Place::Aicomi(_, bundle) => bundle,
        }
    }
}

/// Where `bundle` is: in `game` (a package there may bring AiComi's), else,
/// for one of AiComi's, in AiComi's own content.
pub fn place<'a>(game: &'a Game, bundle: &'a str) -> Result<Place<'a>> {
    match bundle.strip_prefix(PREFIX) {
        Some(own) if !has(game, bundle) => Ok(Place::Aicomi(super::shared()?, own)),
        _ => Ok(Place::Given(game, bundle)),
    }
}

fn has(game: &Game, bundle: &str) -> bool {
    game.assets.index.bundles.contains_key(&rk_vfs::index::norm(bundle))
}

/// The library's groups for AiComi, out of the way of CharaStudio's and the
/// mods' numbers. Those that share a name with one of Koikatsu's show as one
/// with it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Group {
    Poses = 20_000,
    Daily,
    Talk,
    Events,
    FemaleForeplay,
    MaleForeplay,
    FemaleService,
    MaleService,
    FemaleInsertion,
    MaleInsertion,
    FemaleSpecial,
    MaleSpecial,
    Lesbian,
    FemaleMultiple,
    MaleMultiple,
}

impl Group {
    fn name(self) -> &'static str {
        match self {
            Group::Poses => "Poses",
            Group::Daily => "Daily life",
            Group::Talk => "Talk",
            Group::Events => "Events",
            Group::FemaleForeplay => "H foreplay",
            Group::MaleForeplay => "Male H foreplay",
            Group::FemaleService => "Female H service",
            Group::MaleService => "Male H service",
            Group::FemaleInsertion => "Female H insertion",
            Group::MaleInsertion => "Male H insertion",
            Group::FemaleSpecial => "H special",
            Group::MaleSpecial => "Male H special",
            Group::Lesbian => "Lesbian",
            Group::FemaleMultiple => "Female H multiple",
            Group::MaleMultiple => "Male H multiple",
        }
    }

    /// The group of an H mode (`AnimationListInfo.Mode`) for one sex.
    fn of_mode(mode: i32, female: bool) -> Option<Group> {
        Some(match (mode, female) {
            (0, true) => Group::FemaleForeplay,
            (0, false) => Group::MaleForeplay,
            (1, true) => Group::FemaleService,
            (1, false) => Group::MaleService,
            (2, true) => Group::FemaleInsertion,
            (2, false) => Group::MaleInsertion,
            (3, true) => Group::FemaleSpecial,
            (3, false) => Group::MaleSpecial,
            (4, true) => Group::Lesbian,
            (5..=7, true) => Group::FemaleMultiple,
            (5..=7, false) => Group::MaleMultiple,
            _ => return None,
        })
    }
}

/// One animation as AiComi's lists give it.
#[derive(Debug, Clone, PartialEq, Default)]
struct Row {
    name: String,
    bundle: String,
    controller: String,
    state: String,
}

/// A pose list of the character maker (`cus_pose_f`, `cus_pose_m`).
fn poses(bytes: &[u8]) -> Result<Vec<Row>> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(1)?;
    let n = r.i32()?;
    let mut out = Vec::new();
    for _ in 0..n.max(0) {
        r.i32()?;
        r.members(5)?;
        r.i32()?;
        let bundle = r.string()?;
        out.push(Row {
            bundle,
            name: r.string()?,
            controller: r.string()?,
            state: r.string()?,
        });
    }
    Ok(out)
}

/// The rows of a table of what characters do in the maps.
pub(super) fn table(bytes: &[u8]) -> Result<Vec<Vec<String>>> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(6)?;
    r.string()?;
    for _ in 0..3 {
        r.i32()?;
    }
    let columns = r.i32()?;
    for _ in 0..columns.max(0) {
        r.i32()?;
    }
    let n = r.i32()?;
    let mut out = Vec::new();
    for _ in 0..n.max(0) {
        r.i32()?;
        r.members(1)?;
        // The lines of one number, of which most have one.
        for _ in 0..r.i32()?.max(0) {
            r.i32()?;
            let cells = r.i32()?;
            out.push((0..cells.max(0)).map(|_| r.string()).collect::<Result<_>>()?);
        }
    }
    Ok(out)
}

/// The animations of a table (`anim_f_000`, `anim_f_adv`, `anim_m`), whose
/// rows have the bundle, controller and state among their cells.
fn listed(bytes: &[u8]) -> Result<Vec<Row>> {
    let rows = table(bytes)?.into_iter().filter_map(|cells| {
        let at = cells.iter().position(|c| c.ends_with(".unity3d"))?;
        let [bundle, controller, state, ..] = &cells[at..] else {
            return None;
        };
        Some(Row {
            name: cells.get(1).cloned().unwrap_or_default(),
            bundle: bundle.clone(),
            controller: controller.clone(),
            state: state.clone(),
        })
    });
    Ok(rows.collect())
}

/// Who plays one part of an H position (`CharaInfo`).
#[derive(Debug, Clone, PartialEq, Default)]
struct Part {
    /// Bundle and controller of the states; the mode's own when empty.
    base: [String; 2],
    /// Bundle and controller of this position's clips.
    own: [String; 2],
}

/// An H position (`AnimationListInfo`), however many take part in it.
#[derive(Debug, Clone, PartialEq, Default)]
struct Position {
    id: i32,
    name: String,
    mode: i32,
    kind: i32,
    voice: i32,
    parts: Vec<Part>,
    /// Its table of sounds, empty for none.
    sounds: String,
    /// Which of the females the male's height goes by
    /// (`AnimationListInfo.GetAdjustHeightFemale`).
    leads: usize,
}

fn positions(bytes: &[u8]) -> Result<Vec<Position>> {
    let mut r = Mp { b: bytes, i: 0 };
    r.members(1)?;
    let n = r.i32()?;
    let mut out = Vec::new();
    for _ in 0..n.max(0) {
        r.i32()?;
        r.members(25)?;
        let mut p = Position {
            id: r.i32()?,
            name: r.string()?,
            ..Default::default()
        };
        let parts = r.i32()?;
        for _ in 0..parts.max(0) {
            if r.take(1)?[0] == 255 {
                continue;
            }
            let mut controller = || -> Result<[String; 2]> {
                r.members(3)?;
                let found = [r.string()?, r.string()?];
                r.string()?;
                Ok(found)
            };
            let part = Part {
                base: controller()?,
                own: controller()?,
            };
            // The body's hit shapes, the neck's motion, what is undressed.
            r.take(1)?;
            r.string()?;
            r.take(2)?;
            p.parts.push(part);
        }
        p.mode = r.i32()?;
        p.kind = r.i32()?;
        // The touched parts, systems, what is hidden.
        r.ints()?;
        r.i32()?;
        r.take(2)?;
        // Who with whom, the places, the offsets there.
        r.i32()?;
        r.ints()?;
        let offsets = r.i32()?;
        for _ in 0..offsets.max(0) {
            r.string()?;
        }
        r.take(1)?;
        for _ in 0..4 {
            r.i32()?;
        }
        r.take(1)?;
        r.i32()?;
        // The camera's.
        r.string()?;
        p.sounds = r.string()?;
        // Its short breaths.
        r.i32()?;
        p.voice = r.i32()?;
        // The turn the females are taken in, which the parts are already in.
        r.take(1)?;
        p.leads = r.i32()?.max(0) as usize;
        out.push(p);
    }
    if r.i != bytes.len() {
        bail!("{} bytes are left after the positions", bytes.len() - r.i);
    }
    Ok(out)
}

/// The names of the H scenes' states by the hash their tables have of them.
pub(super) fn states_by_hash() -> HashMap<u32, String> {
    let named = STATES.iter().flat_map(|(s, _)| [(*s).to_owned(), format!("D_{s}")]);
    named.map(|s| (crc32(s.as_bytes()), s)).collect()
}

/// The text assets of the bundles under a folder, by name, in the order of
/// the bundles' names, in which the game takes them.
pub(crate) fn texts(game: &Game, folder: &str) -> Vec<(String, Vec<u8>)> {
    texts_named(game, folder, |_| true)
}

/// The text assets under a folder whose name `wanted` takes.
pub(crate) fn texts_named(game: &Game, folder: &str, wanted: impl Fn(&str) -> bool) -> Vec<(String, Vec<u8>)> {
    let mut paths: Vec<&String> = game
        .assets
        .index
        .bundles
        .keys()
        .filter(|p| p.starts_with(folder))
        .collect();
    paths.sort();
    let mut out = Vec::new();
    for path in paths {
        for bundle in game.assets.bundles(path) {
            for file in &bundle.files {
                for info in file.sf.objects_of(class::TEXT_ASSET) {
                    if !file.sf.name(info).is_some_and(|n| wanted(&n)) {
                        continue;
                    }
                    let Ok(asset) = file.sf.read(info) else { continue };
                    if let (Some(name), Some(bytes)) = (asset.str("m_Name"), asset.bytes("m_Script")) {
                        out.push((name.to_owned(), bytes.to_vec()));
                    }
                }
            }
        }
    }
    out
}

/// Adds AiComi's animations to the library: from AiComi's content in
/// `install`, and from packages in `game` that bring them.
pub fn add(game: &Game, install: Option<&super::Install>, library: &mut Library) {
    let mut listed = Listed::default();
    if let Some(install) = install {
        listed.read(&install.game, "");
    }
    listed.read(game, PREFIX);
    let mut entries = listed.entries(game);
    // Those of the same name in one category are told apart by number.
    let mut names: HashMap<(i32, i32, String), usize> = HashMap::new();
    for e in &mut entries {
        let n = names.entry((e.group, e.category, e.name.clone())).or_default();
        *n += 1;
        if *n > 1 {
            e.name = format!("{} ({n})", e.name);
        }
    }
    for (group, categories) in listed.names {
        library.name_group(group as i32, group.name());
        for (i, name) in categories.iter().enumerate() {
            library.name_category(group as i32, i as i32, name);
        }
    }
    library.entries.extend(entries);
}

/// What the list says of an H position besides who is in it.
pub struct Listing {
    /// AiComi's mode, and its number among those of the mode.
    pub mode: i32,
    pub id: i32,
    /// What it is within its mode, and whose voices it takes.
    pub kind: i32,
    pub voice: i32,
    /// Its table of sounds, empty for none.
    pub sounds: String,
}

/// Who takes part in each H position of AiComi's lists, by the controller
/// of each part ([`Entry::position_controller`]).
pub fn casts(game: &Game, install: Option<&super::Install>) -> Vec<(Cast, Listing)> {
    let mut listed = Listed::default();
    if let Some(install) = install {
        listed.read(&install.game, "");
    }
    listed.read(game, PREFIX);
    let positions = listed.positions.into_values();
    positions
        .map(|mut p| {
            // The females in turn from the one whose height counts, as
            // `RotationAdjustHeightFemaleArray` puts them.
            p.parts.retain(|o| !o.own[0].is_empty());
            p.parts.sort_by_key(|o| !o.female());
            let females = p.parts.iter().filter(|o| o.female()).count();
            // The males and then the females, each by number: `HScene`
            // sorts them so.
            let mut counted: Vec<_> = p
                .parts
                .iter()
                .map(|o| (o.female(), o.which(), o.own[1].clone()))
                .collect();
            counted.sort_by_key(|&(female, which, _)| (female, which));
            p.parts[..females].rotate_left(p.leads % females.max(1));
            (p, counted.into_iter().map(|(.., c)| c).collect())
        })
        .map(|(p, counted)| {
            let listing = Listing {
                mode: p.mode,
                id: p.id,
                kind: p.kind,
                voice: p.voice,
                sounds: p.sounds.clone(),
            };
            let cast = Cast {
                counted,
                // Told by Koikatsu's modes, which these add to.
                mode: match p.mode {
                    3 => 10,
                    4 => 5,
                    5 => 7,
                    6 => 9,
                    7 => 11,
                    same => same,
                },
                parts: p
                    .parts
                    .into_iter()
                    .map(|o| CastPart {
                        female: o.female(),
                        controller: o.own[1].clone(),
                    })
                    .collect(),
            };
            (cast, listing)
        })
        .collect()
}

/// The lists, as read from one content after the other: a later row of the
/// same animation or position takes the place of an earlier one.
#[derive(Default)]
struct Listed {
    poses: Vec<(bool, Row)>,
    daily: Vec<Row>,
    talk: Vec<Row>,
    male: Vec<Row>,
    positions: BTreeMap<(i32, i32), Position>,
    /// The groups in the library with their categories' names.
    names: Vec<(Group, Vec<String>)>,
}

impl Listed {
    fn read(&mut self, game: &Game, prefix: &str) {
        fn take(rows: &mut Vec<Row>, new: Vec<Row>) {
            for row in new {
                let same = |r: &Row| (&r.bundle, &r.controller, &r.state) == (&row.bundle, &row.controller, &row.state);
                if !rows.iter().any(same) {
                    rows.push(row);
                }
            }
        }
        for (name, bytes) in texts(game, &format!("{prefix}custom/list/pose/")) {
            let female = name.ends_with("_f");
            for row in poses(&bytes).unwrap_or_default() {
                if !self.poses.iter().any(|(f, r)| *f == female && r.state == row.state) {
                    self.poses.push((female, row));
                }
            }
        }
        for (name, bytes) in texts(game, &format!("{prefix}ao/scr/")) {
            // `anim_f_000[000_00]`: the table, then the content it came with.
            let to = match name.split('[').next().unwrap_or_default() {
                "anim_f_adv" => &mut self.talk,
                "anim_m" => &mut self.male,
                n if n.starts_with("anim_f_") => &mut self.daily,
                _ => continue,
            };
            take(to, listed(&bytes).unwrap_or_default());
        }
        for (_, bytes) in texts(game, &format!("{prefix}h/list/animationinfo/")) {
            for p in positions(&bytes).unwrap_or_default() {
                self.positions.insert((p.mode, p.id), p);
            }
        }
    }

    fn category(&mut self, group: Group, name: &str) -> i32 {
        let at = match self.names.iter().position(|(g, _)| *g == group) {
            Some(at) => at,
            None => {
                self.names.push((group, Vec::new()));
                self.names.len() - 1
            }
        };
        let categories = &mut self.names[at].1;
        let at = categories.iter().position(|c| c == name).unwrap_or_else(|| {
            categories.push(name.to_owned());
            categories.len() - 1
        });
        at as i32
    }

    fn entries(&mut self, game: &Game) -> Vec<Entry> {
        let mut out: Vec<Entry> = Vec::new();
        let mut controllers = Controllers {
            game,
            read: HashMap::new(),
        };
        let mut put = |listed: &mut Listed, group: Group, category: &str, original: &str, name: String, row: Row| {
            let category = listed.category(group, category);
            let mut add = |name: String, state: String| {
                out.push(Entry {
                    group: group as i32,
                    category,
                    number: out.len() as i32,
                    original: original.to_owned(),
                    name,
                    bundle: format!("{PREFIX}{}", row.bundle),
                    controller: row.controller.clone(),
                    state,
                    override_bundle: String::new(),
                    override_controller: String::new(),
                    timing: None,
                    source: Source::Aicomi,
                    h: false,
                });
            };
            // The game blends these by how fast one goes. Here each pace is
            // an animation; the first is standing, which is listed anyway.
            let paces = Some(&row)
                .filter(|r| r.state.contains("_move_"))
                .and_then(|r| paces(game, &r.bundle, &r.controller, &r.state))
                .unwrap_or_default();
            for (step, clip) in paces.iter().enumerate().skip(1) {
                add(pace_name(clip).to_owned(), format!("{}#{step}", row.state));
            }
            if paces.is_empty() {
                add(name, row.state);
            }
        };
        for (female, row) in std::mem::take(&mut self.poses) {
            let category = if female { "Female" } else { "Male" };
            put(
                self,
                Group::Poses,
                category,
                &row.name.clone(),
                daily_name(&row.name),
                row,
            );
        }
        for row in std::mem::take(&mut self.daily) {
            if !row.state.starts_with("ac_f_") {
                let name = position_name(&row.name);
                put(self, Group::Events, "Events", &row.name.clone(), name, row);
                continue;
            }
            // Where they are, by the first number of the state's name.
            let category = match row.state.strip_prefix("ac_f_").and_then(|s| s.get(..2)) {
                Some("01") => "Chair",
                Some("02") => "Desk",
                Some("03") => "Floor",
                Some("04") => "Lying",
                Some("05") => "Swing and pool",
                _ => "Standing",
            };
            put(
                self,
                Group::Daily,
                category,
                &row.name.clone(),
                daily_name(&row.name),
                row,
            );
        }
        for row in std::mem::take(&mut self.male) {
            let category = if row.state.starts_with("ac_f_") {
                "Sneaking"
            } else {
                "Male"
            };
            put(
                self,
                Group::Daily,
                category,
                &row.name.clone(),
                daily_name(&row.name),
                row,
            );
        }
        for row in std::mem::take(&mut self.talk) {
            let of = row.state.trim_start_matches("ac_f_adv_").trim_start_matches("Idle_");
            let (group, category) = match of.get(..2) {
                _ if row.state.starts_with("ac_f_evt_") => (Group::Events, "Events"),
                Some("01") => (Group::Talk, "Cool"),
                Some("02") => (Group::Talk, "Quiet"),
                Some("03") => (Group::Talk, "Older sister"),
                _ => (Group::Talk, "Standard"),
            };
            put(self, group, category, &row.name.clone(), daily_name(&row.name), row);
        }
        let mut seen = HashSet::new();
        let mut called: HashMap<(i32, String), usize> = HashMap::new();
        for p in std::mem::take(&mut self.positions).into_values() {
            if !p.parts.iter().any(|o| !o.own[0].is_empty() && !seen.contains(&o.own)) {
                continue;
            }
            let mut label = position_name(&p.name);
            let same = called.entry((p.mode, label.clone())).or_default();
            *same += 1;
            if *same > 1 {
                label = format!("{label} ({same})");
            }
            for part in &p.parts {
                // Positions that only swap who takes which part share them.
                if part.own[0].is_empty() || !seen.insert(part.own.clone()) {
                    continue;
                }
                let female = part.female();
                let (Some(group), Some(base)) = (Group::of_mode(p.mode, female), part.base_of(p.mode, female)) else {
                    continue;
                };
                let several = p.parts.iter().filter(|o| !o.own[0].is_empty() && female == o.female());
                let label = match (several.count() > 1, part.which()) {
                    (true, Some(n)) => format!("{label} {n}"),
                    _ => label.clone(),
                };
                let states = controllers.states(&base, &part.own);
                if states.is_empty() {
                    continue;
                }
                let category = self.category(group, &label);
                for state in states {
                    out.push(Entry {
                        group: group as i32,
                        category,
                        number: out.len() as i32,
                        original: p.name.clone(),
                        name: state_name(&state),
                        bundle: format!("{PREFIX}{}", base[0]),
                        controller: base[1].clone(),
                        state,
                        override_bundle: format!("{PREFIX}{}", part.own[0]),
                        override_controller: part.own[1].clone(),
                        timing: None,
                        source: Source::Aicomi,
                        h: true,
                    });
                }
            }
        }
        out.retain(|e| place(game, &e.bundle).is_ok_and(|p| has(p.game(), p.bundle())));
        out
    }
}

impl Part {
    fn female(&self) -> bool {
        !self.own[0].contains("/male/")
    }

    /// The controller with this part's states: the one the list names, else
    /// the one its mode's positions share.
    fn base_of(&self, mode: i32, female: bool) -> Option<[String; 2]> {
        if !self.base[1].is_empty() {
            let bundle = if self.base[0].is_empty() {
                &self.own[0]
            } else {
                &self.base[0]
            };
            return Some([bundle.clone(), self.base[1].clone()]);
        }
        let mode = ["aib", "hou", "sou", "tok"].get(usize::try_from(mode).ok()?)?;
        let (folder, sex) = if female { ("female", "f") } else { ("male", "m") };
        Some([
            format!("h/animator/{folder}/000_01/{mode}.unity3d"),
            format!("{mode}_{sex}_base"),
        ])
    }

    /// Which of several of one sex this is: the number in `3p_mf2_f1_00`.
    fn which(&self) -> Option<char> {
        let mut parts = self.own[1].rsplit('_');
        parts.next()?;
        parts.next()?.chars().find(char::is_ascii_digit)
    }
}

/// The controllers of the H scenes, each read once.
struct Controllers<'a> {
    game: &'a Game,
    /// The states of a base controller, each with the names of its clips.
    read: HashMap<[String; 2], Vec<(String, Vec<String>)>>,
}

impl Controllers<'_> {
    /// The states of `base` that `own` has clips for. A state of the own
    /// controller is named as the clip it holds.
    fn states(&mut self, base: &[String; 2], own: &[String; 2]) -> Vec<String> {
        let path = format!("{PREFIX}{}", base[0]);
        if !self.read.contains_key(base) {
            let states = place(self.game, &path)
                .ok()
                .and_then(|p| crate::animations::base_states(p.game(), p.bundle(), &base[1]));
            self.read.insert(base.clone(), states.unwrap_or_default());
        }
        let path = format!("{PREFIX}{}", own[0]);
        let has: HashSet<String> = place(self.game, &path)
            .ok()
            .and_then(|p| {
                let object = p
                    .game()
                    .assets
                    .find(p.bundle(), &own[1], Some(class::ANIMATOR_CONTROLLER), None)?;
                AnimatorController::read(&object.read().ok()?).ok()
            })
            .map(|c| c.states.into_iter().map(|s| s.name).collect())
            .unwrap_or_default();
        self.read[base]
            .iter()
            .filter(|(_, clips)| clips.iter().any(|c| has.contains(c)))
            .map(|(state, _)| state.clone())
            .collect()
    }
}

/// The clips a state blends by how fast one goes, from standing on.
fn paces(game: &Game, bundle: &str, controller: &str, state: &str) -> Option<Vec<String>> {
    let path = format!("{PREFIX}{bundle}");
    let place = place(game, &path).ok()?;
    let assets = &place.game().assets;
    let object = assets.find(place.bundle(), controller, Some(class::ANIMATOR_CONTROLLER), None)?;
    let read = AnimatorController::read(&object.read().ok()?).ok()?;
    let clip = |step| {
        let index = *read.state(&format!("{state}#{step}"))?.clip_indices().first()?;
        Some(assets.deref(&object.file, *read.clips.get(index)?)?.name())
    };
    Some((0..).map_while(clip).collect())
}

/// What a pace of the walking blends is called, by its clip
/// (`ac_f_walk_00`).
fn pace_name(clip: &str) -> &'static str {
    match clip.get(5..).unwrap_or_default() {
        "run_00" => "Run",
        "run_01" => "Dash",
        "run_02" => "Run, arms out",
        "walk_01" => "Sneak, walk",
        _ => "Walk",
    }
}

/// The names of what is not in the H scenes, without the part that
/// [`daily_name`] tells apart.
const DAILY: &[(&str, &str)] = &[
    ("待機", "Stand"),
    ("歩く、走る", "Walk and run"),
    ("歩く・走る・ダッシュ", "Walk, run and dash"),
    ("歩く", "Walk"),
    ("走る 普通", "Run"),
    ("歩く 女の子走り", "Run, arms out"),
    ("走る ランニング", "Jog"),
    ("切符を回収ポストにいれる", "Put a ticket in the box"),
    ("ストレッチ伸び", "Stretch up"),
    ("ストレッチ腕クロス", "Stretch, arm across"),
    ("ストレッチ上半身伸び", "Stretch, upper body"),
    ("牛乳を飲む", "Drink milk"),
    ("ラムネを飲む", "Drink ramune"),
    ("本を読む", "Read a book"),
    ("本を読む カフェ用", "Read a book, cafe"),
    ("机で本を読む", "Read a book at the desk"),
    ("ビーチチェアで本を読む", "Read a book on a beach chair"),
    ("本棚で本を探す", "Look for a book"),
    ("漫画を読む", "Read a comic"),
    ("虫眼鏡で観察", "Magnifier"),
    ("虫眼鏡で観察 メモを取る", "Magnifier, take notes"),
    ("虫眼鏡で観察 四つん這い", "Magnifier, hands and knees"),
    (
        "虫眼鏡で観察 四つん這い メモを取る",
        "Magnifier, hands and knees, take notes",
    ),
    ("虫眼鏡で観察 しゃがみ", "Magnifier, crouch"),
    ("虫眼鏡で観察 しゃがみ メモを取る", "Magnifier, crouch, take notes"),
    ("プールサイドで休憩", "Rest by the pool"),
    ("プール後耳抜き 頭叩く", "Water in the ear, tap"),
    ("プール後耳抜き ケンケン", "Water in the ear, hop"),
    ("缶ジュースを飲む", "Drink from a can"),
    ("掲示板を見ている", "Look at a notice board"),
    ("会話しゃべる", "Chat, talk"),
    ("会話聞く", "Chat, listen"),
    ("3人会話しゃべる", "Chat of three, talk"),
    ("3人会話聞く1", "Chat of three, listen 1"),
    ("3人会話聞く2", "Chat of three, listen 2"),
    ("3人会話聞く2 開始用", "Chat of three, listen 2 first"),
    ("着替える脱ぐ", "Change clothes, off"),
    ("着替える着る", "Change clothes, on"),
    ("バレ恥ずかしがる", "Surprised, cover up"),
    ("待機1風呂バレ", "Surprised in the bath 1"),
    ("待機2風呂バレ", "Surprised in the bath 2"),
    ("待機3風呂バレ", "Surprised in the bath 3"),
    ("箒で掃く", "Sweep"),
    ("箒で掃く一息つく", "Sweep, catch breath"),
    ("箒で掃く伸びをする", "Sweep, stretch"),
    ("本棚をハタキで叩く", "Dust the shelves"),
    ("本棚をハタキで叩く せき込む", "Dust the shelves, cough"),
    ("本棚をハタキで叩く 煙たがる", "Dust the shelves, wave it off"),
    ("ゴミ置き場に捨てる(ゴミ袋)", "Throw out a bin bag"),
    ("ゴミ置き場に捨てる(本)", "Throw out books"),
    ("ゴミを拾う", "Pick up litter"),
    ("田んぼで雑草摘み", "Weed a rice field"),
    ("田んぼで雑草摘み一息", "Weed a rice field, catch breath"),
    ("田んぼで雑草摘み伸び", "Weed a rice field, stretch"),
    ("ポスターを張る", "Put up a poster"),
    ("ポスターを張る横になでる", "Put up a poster, smooth across"),
    ("ポスターを張る縦になでる", "Put up a poster, smooth down"),
    ("測量", "Survey"),
    ("給水 飲む", "Water break, drink"),
    ("給水 待機", "Water break, wait"),
    ("給水 暑がる", "Water break, hot"),
    ("スクワット", "Squats"),
    ("脚を振り上げる", "Swing a leg up"),
    ("わたあめを食べる", "Eat candy floss"),
    ("台に手をついて景品を品定め", "Look over the prizes"),
    ("屋台のお面を眺める", "Look at the masks"),
    ("屋台の金魚を眺める", "Look at the goldfish"),
    ("水風船を突く", "Bounce a water balloon"),
    ("プール掃除", "Clean the pool"),
    ("鉄棒斜め懸垂", "Incline pull-ups"),
    ("花壇に水やり", "Water the flowers"),
    ("遺跡の写真を撮る", "Photograph the ruins"),
    ("野菜をとる", "Pick vegetables up"),
    ("野菜をおく", "Put vegetables down"),
    ("水をかける", "Splash water"),
    ("水をかけられる", "Get splashed"),
    ("シャワーを浴びる", "Shower"),
    ("主人公に気づき声をかける『おーい』(親友以上)", "Call out and wave"),
    ("容姿を整える", "Tidy up at the mirror"),
    ("スマホで時間をつぶす", "Pass time on the phone"),
    ("スマホで自撮り", "Selfie"),
    ("スマホをみる", "Look at the phone"),
    ("二人でストレッチ1人目", "Stretch in twos, first"),
    ("二人でストレッチ2人目", "Stretch in twos, second"),
    ("教室で駄弁る(机椅子+立ち)", "Classroom chat"),
    ("教室で駄弁る(机椅子+机しゃがみ)", "Classroom chat, crouched friend"),
    ("待機1標準", "Sit"),
    ("待機1普通", "Sit"),
    ("待機1", "Sit, legs out"),
    ("待機2", "Sit, legs to the side"),
    ("待機3", "Sit between the heels"),
    ("かき氷を食べる", "Eat shaved ice"),
    ("アイス食べる", "Eat ice cream"),
    ("団扇であおぐ", "Fan oneself"),
    ("体を洗う", "Wash"),
    ("音楽を聴く", "Listen to music"),
    ("スマホでゲームをする", "Phone game"),
    ("スマホゲームで勝つ", "Phone game, win"),
    ("スマホゲームで負ける", "Phone game, lose"),
    ("スマホで人形を撮る", "Photograph a doll"),
    ("寝る", "Sleep"),
    ("推しの話をする", "Favourite star, tell"),
    ("推しの話を聞く", "Favourite star, listen"),
    ("横に並んで会話 喋る", "Side by side, talk"),
    ("横に並んで会話 聞く", "Side by side, listen"),
    ("眺めるパフェ", "Look at a parfait"),
    ("食べるパフェ", "Eat a parfait"),
    ("会話カフェ 喋る", "Cafe chat, talk"),
    ("会話カフェ 聞く", "Cafe chat, listen"),
    ("勉強寝落ち", "Asleep over the books"),
    ("勉強する", "Study"),
    ("タブレットをみる", "Look at a tablet"),
    ("パソコンでチャット 入力", "Computer chat, type"),
    ("パソコンでチャット 見ながら入力", "Computer chat, look and type"),
    ("パソコンでチャット 手を離す", "Computer chat, hands off"),
    ("飲む", "Drink"),
    ("扇風機にあたる", "Sit at a fan"),
    ("風呂のふちに寄りかかる", "Lean on the edge of a bath"),
    ("ビーチチェアで日光浴", "Sunbathe"),
    ("休憩寝転がりバテ", "Lie worn out"),
    ("腹筋 上体起こし", "Sit-ups"),
    ("腹筋 リバースクランチ", "Reverse crunches"),
    ("小川で足パシャ", "Feet in a stream"),
    ("小川で足パシャ岩", "Feet in a stream, on a rock"),
    ("ブランコ座り", "Sit on a swing"),
    ("ブランコ", "Swing"),
    ("平泳ぎ", "Breaststroke"),
    ("プール スライダー", "Water slide"),
    ("プール 梯子登り", "Pool ladder, up"),
    ("プール 梯子降り", "Pool ladder, down"),
    ("浮き輪で浮かぶ", "Float in a swim ring"),
    ("待機スニーキング", "Sneak"),
    ("待機スニーキングアクション", "Sneak, look around"),
    ("歩くスニーキング", "Sneak, walk"),
    ("ダッシュ", "Dash"),
    ("肯定待機", "Agree, hold"),
    ("否定待機", "Refuse, hold"),
    ("肯定", "Agree"),
    ("否定", "Refuse"),
    ("がっかり", "Disappointed"),
    ("もじもじ", "Fidget"),
    ("ぷい(怒る)", "Turn away, angry"),
    ("H事後脱力ポーズ", "Worn out"),
    ("図書室イベント1", "Library"),
    ("カフェ休憩1", "Cafe break"),
    ("カフェパフェ1", "Cafe parfait"),
    ("線香花火 火つき", "Sparkler"),
    ("手持ち花火 火つき", "Hand firework"),
    ("ネズミ花火 火つき", "Ground spinner"),
    ("添い寝", "Lie alongside"),
    ("打ち上げ花火1", "Watch fireworks 1"),
    ("打ち上げ花火2", "Watch fireworks 2"),
    ("op改札タッチ", "Ticket gate"),
    ("op歩く", "Walk, opening"),
    ("op走る", "Run, opening"),
    ("デフォルト待機", "Maker default"),
    ("マップ待機", "Map stand"),
    ("Aポーズ", "A-pose"),
    ("胸揺れ", "Bounce"),
    ("待機:標準", "Stand, standard"),
    ("待機:クール", "Stand, cool"),
    ("待機:大人しい", "Stand, quiet"),
    ("待機:お姉さん", "Stand, older sister"),
    ("HC:待機", "HoneyCome stand"),
    ("SV:待機", "Summer Vacation Scramble stand"),
];

/// What the parts of one animation end in, longest first.
const PARTS: &[(&str, &str)] = &[
    ("action_out", "action end"),
    ("action_in", "action start"),
    ("action1_in", "action 1 start"),
    ("action2_in", "action 2 start"),
    ("action1", "action 1"),
    ("action2", "action 2"),
    ("action", "action"),
    ("loop1", "loop 1"),
    ("loop2", "loop 2"),
    ("loop", "loop"),
    ("in2", "start 2"),
    ("in", "start"),
    ("out", "end"),
    ("idle", "wait"),
    ("Idle", "wait"),
];

/// A name of the maker's or the maps' lists in English. The maps' start
/// with the number of where one is and end in the part of the animation.
fn daily_name(name: &str) -> String {
    let plain: String = name
        .chars()
        .map(|c| match c {
            '\u{FF01}'..='\u{FF5E}' => char::from_u32(c as u32 - 0xFEE0).unwrap_or(c),
            '\u{3000}' => ' ',
            c => c,
        })
        .collect();
    let known = |s: &str| DAILY.iter().find(|(w, _)| *w == s.trim()).map(|(_, e)| *e);
    let words = |s: &str| crate::animations::english_with(POSITION_WORDS, s);
    let plain = plain.trim();
    // `0 待機`, but `3人会話` is a number of its own.
    let bare = plain.strip_prefix(|c: char| c.is_ascii_digit()).unwrap_or(plain);
    let wholes = [plain, bare];
    if let Some(english) = wholes.iter().find_map(|w| known(w)) {
        return english.to_owned();
    }
    // The part it ends in, and the name before that.
    let split = |whole: &'static [(&str, &str)], name: &str| {
        whole.iter().find_map(|(part, called)| {
            Some((
                name.strip_suffix(part)?.trim_end_matches(['_', ' ']).to_owned(),
                *called,
            ))
        })
    };
    let parted: Vec<(String, &str)> = wholes.iter().filter_map(|w| split(PARTS, w)).collect();
    if let Some((english, part)) = parted.iter().find_map(|(rest, part)| Some((known(rest)?, part))) {
        return format!("{english}, {part}");
    }
    if let Some((rest, part)) = parted.first() {
        let english = words(rest);
        if english.is_ascii() {
            return format!("{english}, {part}");
        }
    }
    words(name)
}

/// The words of the positions' names that Koikatsu's lists do not have.
const POSITION_WORDS: &[(&str, &str)] = &[
    ("騎乗位", "Cowgirl"),
    ("ソファー", "Sofa"),
    ("5P", "Group"),
    ("W", "Double"),
    ("朝", "Morning"),
    ("二竿", "Two at once"),
    ("ディープスロート", "Deep throat"),
    ("シックスナイン", "Sixty-nine"),
    ("Gスポット攻め", "G-spot"),
    ("壁Y字バランス", "Wall Y balance"),
    ("キャノンボール", "Cannonball"),
    ("I字バランス", "I balance"),
    ("プールサイド", "Poolside"),
    ("スパンキング", "Spanking"),
    ("ダブルピース", "Double peace sign"),
    ("背面騎乗位", "Reverse cowgirl"),
    ("カウンター", "Counter"),
    ("しゃちほこ", "Arched back"),
    ("理非知らず", "Bound embrace"),
    ("スパイダー", "Spider"),
    ("つかまり", "Holding on"),
    ("顔面騎乗", "Face sitting"),
    ("背面騎乗", "Reverse cowgirl"),
    ("対面騎乗", "Cowgirl"),
    ("突き上げ", "Thrust up"),
    ("ブリッジ", "Bridge"),
    ("ピストン", "Thrusts"),
    ("チングリ", "Male legs up"),
    ("ギロチン", "Neck lock"),
    ("ディルド", "Dildo"),
    ("三穴責め", "Triple"),
    ("手つなぎ", "Holding hands"),
    ("後ろから", "From behind"),
    ("バランス", "Balance"),
    ("抱きつき", "Embracing"),
    ("相互愛撫", "Mutual foreplay"),
    ("バスタブ", "Bathtub"),
    ("本棚越し", "Over the bookshelf"),
    ("三角木馬", "Wooden horse"),
    ("見せつけ", "On show"),
    ("貝合わせ", "Rubbing together"),
    ("しゃがみ", "Crouching"),
    ("足コキ", "Footjob"),
    ("屈脚位", "Legs folded"),
    ("逆駅弁", "Reverse standing carry"),
    ("イラマ", "Deep throat"),
    ("バイブ", "Vibrator"),
    ("添い寝", "Lying alongside"),
    ("壁立ち", "At the wall"),
    ("逆立ち", "Handstand"),
    ("ガニ股", "Knees out"),
    ("股開き", "Legs open"),
    ("足掛け", "Leg hooked"),
    ("足愛撫", "Foot foreplay"),
    ("浮き輪", "Swim ring"),
    ("手すり", "Railing"),
    ("路地裏", "Alley"),
    ("拘束台", "Restraint stand"),
    ("吊るし", "Hanging"),
    ("手縛り", "Tied hands"),
    ("横向き", "Sideways"),
    ("潜望鏡", "Periscope"),
    ("かがみ", "Bent over"),
    ("サンド", "Between two"),
    ("騎乗", "Cowgirl"),
    ("素股", "Between the thighs"),
    ("座位", "Sitting position"),
    ("二穴", "Double"),
    ("乳首", "Nipples"),
    ("責め", "Teasing"),
    ("もみ", "Fondling"),
    ("揉み", "Fondling"),
    ("壁穴", "Through the wall"),
    ("逆さ", "Upside down"),
    ("階段", "Stairs"),
    ("卓上", "On the table"),
    ("便座", "Toilet seat"),
    ("水中", "Under water"),
    ("空中", "In the air"),
    ("机下", "Under the desk"),
    ("越し", "Over"),
    ("拘束", "Restrained"),
    ("鉄球", "Iron ball"),
    ("木馬", "Wooden horse"),
    ("触手", "Tentacles"),
    ("脱力", "Worn out"),
    ("並列", "Side by side"),
    ("洗体", "Washing"),
    ("絞り", "Squeezing"),
    ("松葉", "Scissors"),
    ("正面", "Front"),
    ("下", "Under"),
    ("縄", "Rope"),
    ("鞭", "Whip"),
];

/// A position's name in English, without the letter that tells who takes
/// which part of it.
fn position_name(name: &str) -> String {
    let bare = name.trim_end_matches(|c: char| ('A'..='D').contains(&c));
    crate::animations::english_with(POSITION_WORDS, bare)
}

/// The states of the H scenes' controllers.
pub(super) const STATES: &[(&str, &str)] = &[
    ("Idle", "Wait"),
    ("WIdle", "Weak wait"),
    ("SIdle", "Strong wait"),
    ("Insert", "Insertion"),
    ("WLoop", "Weak loop"),
    ("MLoop", "Medium loop"),
    ("SLoop", "Strong loop"),
    ("OLoop", "Before climax loop"),
    ("WAction", "Weak action"),
    ("SAction", "Strong action"),
    ("Action", "Action"),
    ("Orgasm", "Climax"),
    ("Orgasm_A", "Climax after"),
    ("Orgasm_IN", "Finish inside"),
    ("Orgasm_IN_A", "Finish inside after"),
    ("Orgasm_OUT", "Outside finish"),
    ("Orgasm_OUT_A", "Outside finish after"),
    ("OrgasmM_IN", "Finish inside"),
    ("OrgasmM_OUT", "Outside finish"),
    ("OrgasmM_OUT_A", "Outside finish after"),
    ("OrgasmF_IN", "Female climax"),
    ("OrgasmS_IN", "Together climax"),
    ("Pull", "Withdraw"),
    ("Drop", "Dripping"),
    ("Drink_IN", "Swallow start"),
    ("Drink", "Swallow"),
    ("Drink_A", "Swallow after"),
    ("Vomit_IN", "Spit out start"),
    ("Vomit", "Spit out"),
    ("Vomit_A", "Spit out after"),
    ("In", "Start"),
    ("Loop", "Loop"),
    ("Out", "End"),
    ("Out_Loop", "End loop"),
];

/// A state's name in English; `D_` is the same when she is worn out.
fn state_name(state: &str) -> String {
    let (bare, worn) = match state.strip_prefix("D_") {
        Some(bare) => (bare, ", worn out"),
        None => (state, ""),
    };
    let name = STATES.iter().find(|(s, _)| *s == bare).map_or(bare, |(_, name)| *name);
    format!("{name}{worn}")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn names_come_out_in_english() {
        assert_eq!(daily_name("本を読む"), "Read a book");
    }

    #[test]
    fn a_bundle_without_the_prefix_is_the_games_own() {
        let game = Game::of_bundles(&[]);
        let place = place(&game, "custom/custompose.unity3d").unwrap();
        assert_eq!(place.bundle(), "custom/custompose.unity3d");
        assert!(std::ptr::eq(place.game(), &game));
    }

    #[test]
    fn a_part_is_told_by_its_controllers_name() {
        let part = |own: &str| Part {
            own: ["h/animator/female/000_01/x.unity3d".into(), own.into()],
            ..Default::default()
        };
        assert_eq!(part("3p_mf2_f1_00").which(), Some('1'));
        assert_eq!(part("sou_f_00").which(), None);
        let base = part("sou_f_00").base_of(2, true).unwrap();
        assert_eq!(base, ["h/animator/female/000_01/sou.unity3d", "sou_f_base"]);
        assert!(part("sou_f_00").base_of(5, true).is_none());
    }

    #[test]
    fn the_installed_lists_are_read_and_named() {
        let Ok(install) = crate::aicomi::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let game = Game::of_bundles(&[]);
        let mut library = Library::default();
        add(&game, Some(&install), &mut library);
        // Everyone in a position finds everyone else, up to five.
        let halves = crate::dan_look::Halves::read_all(&game);
        let mut sizes: BTreeMap<usize, usize> = BTreeMap::new();
        for parts in library.positions(&halves) {
            *sizes.entry(parts.len()).or_default() += 1;
            for &i in &parts {
                let mut others = library.partners_of(&halves, i);
                others.push(i);
                others.sort_unstable();
                let mut all = parts.clone();
                all.sort_unstable();
                let of = |i: usize| (&library.entries[i].name, &library.entries[i].override_controller);
                assert_eq!(others, all, "{:?}", of(i));
            }
        }
        eprintln!("positions, state by state, by how many take part: {sizes:?}");
        // Whose height the male plays at, the same in every turn the
        // lists give a position in.
        for (male, female) in [
            ("3p_mf2_m_01", "3p_mf2_f1_01"),
            ("3p_mf2_m_02", "3p_mf2_f2_02"),
            ("5p_mf4_m_03", "5p_mf4_f1_03"),
            ("3p_m2f_m2_00", "3p_m2f_f_00"),
        ] {
            let pairing = halves.pairing(male).unwrap();
            assert_eq!(pairing.heights().next().unwrap().controller, female);
        }
        let alone = library.entries.iter().enumerate().filter(|(_, e)| e.h);
        let alone: Vec<_> = alone
            .filter(|(i, _)| library.partners_of(&halves, *i).is_empty())
            .map(|(_, e)| {
                (
                    library.group_name(e.group),
                    library.category_label(e.group, e.category),
                    e.state.clone(),
                )
            })
            .collect();
        eprintln!("{} play alone: {:?}", alone.len(), &alone[..alone.len().min(40)]);
        assert!(sizes.contains_key(&2) && sizes.contains_key(&3) && sizes.contains_key(&5));
        assert!(library.entries.len() > 5000, "{}", library.entries.len());
        let foreign: Vec<&str> = library
            .entries
            .iter()
            .map(|e| e.name.as_str())
            .filter(|n| !n.is_ascii())
            .collect();
        assert!(foreign.is_empty(), "{foreign:?}");
        let parameters = crate::motion::Parameters::default();
        for e in library.entries.iter().step_by(library.entries.len() / 12) {
            let motion = crate::motion::load(&game, &e.bundle, &e.controller, &e.state, e.over(), &parameters);
            let motion = motion.unwrap_or_else(|err| panic!("{} {}: {err:#}", e.controller, e.state));
            assert!(!motion.clips.is_empty(), "{} {}", e.controller, e.state);
        }
        // A package's list by itself has none of them.
        let mut alone = Library::default();
        add(&game, None, &mut alone);
        assert!(alone.entries.is_empty());
    }

    /// A female and a male of either game, in either game's animations,
    /// are where the game itself has its own two, to the few centimetres
    /// their bodies differ in size by, also where a clip moves the root.
    #[test]
    fn couples_of_both_games_line_up() {
        let (Ok(install), Ok(game)) = (crate::aicomi::shared(), Game::open_user(&[])) else {
            eprintln!("skipped: needs both games");
            return;
        };
        let characters = rk_core::Config::load().unwrap().game_dir.join("UserData/chara");
        let koikatsu = |file: &str| {
            let options = crate::BuildOptions {
                settle_frames: 0,
                ..Default::default()
            };
            crate::build(&game, &rk_card::Card::load(characters.join(file)).ok()?, &options).ok()
        };
        let (Some(woman), Some(man)) = (koikatsu("female/Simple.png"), koikatsu("male/ill_male_01.png")) else {
            eprintln!("skipped: no cards");
            return;
        };
        let aicomi = |name: &str| crate::aicomi::build(&install, &install.card(name).unwrap(), &Default::default());
        let mut women = [woman, aicomi("ill_Default_Female").unwrap()];
        let mut men = [man, aicomi("ill_Default_Male").unwrap()];
        let library = Library::read(&game);
        let halves = crate::dan_look::Halves::read_all(&game);
        let height = 0.8;
        let on = [crate::clothes_state::ON; crate::clothes_state::KINDS];
        let hips = |c: &mut crate::Character, e: &Entry| {
            let body = crate::motion::Parameters { height, ..c.parameters };
            let motion = crate::motion::load(&game, &e.bundle, &e.controller, &e.state, e.over(), &body).unwrap();
            let bound = motion.bind(&crate::motion::Skeleton::of_any(&c.scene, c.animator));
            c.animate(&bound, 0.25, &on);
            let at = |side: &str| {
                let thigh = c.scene.find(c.animator, &format!("cf_j_thigh00_{side}")).unwrap();
                c.scene.world_of(thigh).w_axis.truncate()
            };
            (at("L") + at("R")) * 0.5
        };
        for (theirs, own) in [
            (0, "khs_f_00"),
            (0, "khh_f_00"),
            (1, "sou_f_00"),
            (1, "sou_f_71"),
            (1, "hou_f_11"),
            (1, "aib_f_37"),
        ] {
            let of = |e: &Entry| e.override_controller.eq_ignore_ascii_case(own) && e.state == "Idle";
            let Some(f) = library.entries.iter().position(of) else {
                continue;
            };
            let m = library.partners_of(&halves, f)[0];
            let [f, m] = [f, m].map(|i| &library.entries[i]);
            let truth = hips(&mut men[theirs], m) - hips(&mut women[theirs], f);
            for (a, b) in [(0, 0), (0, 1), (1, 0), (1, 1)] {
                let off = (hips(&mut men[b], m) - hips(&mut women[a], f) - truth) * 1000.0;
                let (up, aside) = (off.y.abs(), off.x.hypot(off.z));
                eprintln!("{own}, female {a}, male {b}: {aside:.0} mm aside, {up:.0} mm up");
                assert!(aside < 35.0, "{own}, female {a}, male {b}: {aside} mm");
                // Koikatsu's male is a twentieth smaller: 43 mm at the hips
                // when he stands.
                assert!(up < 45.0, "{own}, female {a}, male {b}: {up} mm");
            }
        }
    }
}
