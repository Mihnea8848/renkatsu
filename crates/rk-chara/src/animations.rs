// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! CharaStudio's list of animations (its Anime menu), read as
//! `Studio.Info` reads it. Some of them hold one pose and some move; a
//! pose in CharaStudio's own sense, a file of FK and IK rotations, is
//! something else and not read here.
//!
//! Every bundle under `studio/info/` may hold sheets: `AnimeGroup_<file>`
//! names the groups, `AnimeCategory_<n>_<group>` the categories of a
//! group, and `Anime_<n>_<group>_<category>` the animations: a number, the
//! group, the category, the name shown, the bundle, the controller in it
//! and the state to play. The H scenes' animations are listed in the same
//! bundles, as `HAnime_<n>_<group>_<category>`, in the same groups and
//! categories but in a sheet one column wider: a second bundle and file
//! sit in columns 6 and 7, so the state to play is column 8. The game
//! reads both into one list, its own sheets first, and so does this.
//! Bundles are read in name order and a later sheet replaces an earlier
//! one's entry. An animation whose bundle is not installed is left out,
//! as the game leaves it out.
//!
//! The game's names are Japanese; the names shown here are translations
//! made for Renkatsu, by the words the names are built from.

use rk_unityfs::{class, UObject, UValue};
use rk_vfs::Game;
use std::collections::BTreeMap;

/// The most any curve of an animation may change for it to count as
/// not moving at all: below what shows, above the noise of stored numbers.
pub const STILL: f32 = 1e-4;

/// The longest an animation that does not loop may be and still count as
/// a pose. The game stores its fixed poses as clips of six frames at
/// thirty a second, a sixth of a second, which play once and hold their
/// last frame; everything else in its list lasts 0.7 seconds or more.
pub const STATIC_SECONDS: f32 = 0.2;

/// Where an animation comes from.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Default)]
pub enum Source {
    /// The user's Koikatsu install.
    #[default]
    Game,
    /// An installed package, by the name of its folder, which is its id.
    Package(String),
    /// A zipmod, by its name.
    Mod(String),
    /// The user's AiComi install, or a package of its animations.
    Aicomi,
}

impl Source {
    /// The name the source shows under.
    pub fn label(&self) -> &str {
        match self {
            Source::Game => "Koikatsu",
            Source::Package(id) => id,
            Source::Mod(name) => name,
            Source::Aicomi => "AiComi",
        }
    }
}

/// A zipmod of the index as a source.
pub fn mod_source(index: &rk_vfs::index::Index, mod_idx: u32) -> Source {
    let info = index.mods.get(mod_idx as usize);
    let name = info.map(|m| {
        if m.name.trim().is_empty() {
            m.guid.clone()
        } else {
            m.name.clone()
        }
    });
    Source::Mod(name.unwrap_or_else(|| "Mod".to_owned()))
}

/// Where the first copy of a bundle lies: in a zipmod, in a package or in
/// the game. `None` when no source has it.
pub fn source_of(index: &rk_vfs::index::Index, bundle: &str) -> Option<Source> {
    let loc = index.bundles.get(&rk_vfs::index::norm(bundle))?.first()?;
    Some(match loc.mod_idx {
        Some(i) => mod_source(index, i),
        None => {
            let root = index.roots.get(loc.root as usize);
            let in_game =
                !index.game_dir.as_os_str().is_empty() && root.is_some_and(|r| r.starts_with(&index.game_dir));
            match root.and_then(|r| r.parent()).and_then(|p| p.file_name()) {
                Some(package) if !in_game => Source::Package(package.to_string_lossy().into_owned()),
                _ => Source::Game,
            }
        }
    })
}

/// One animation of the list.
#[derive(Debug, Clone, PartialEq)]
pub struct Entry {
    /// Where CharaStudio has it: group, category and number.
    pub group: i32,
    pub category: i32,
    pub number: i32,
    /// The name the game shows.
    pub original: String,
    /// The name in English.
    pub name: String,
    pub bundle: String,
    /// The animator controller asset in the bundle.
    pub controller: String,
    /// The state of the controller.
    pub state: String,
    /// A second controller whose clips replace the base controller's by
    /// name, as the game layers it over them. The H scenes' animations
    /// share one controller for a whole category and name a different
    /// one of these each; the rest leave it empty.
    pub override_bundle: String,
    pub override_controller: String,
    /// How long it is and whether it loops, once its clips were read.
    pub timing: Option<Timing>,
    /// Who lists it: the game, a package or a mod. A mod may list clips
    /// of the game's own bundles under new names, and it is still the
    /// mod's animation.
    pub source: Source,
    /// The H scenes list it, in an `HAnime_` sheet, rather than
    /// CharaStudio's own `Anime_` sheets.
    pub h: bool,
}

/// What an animation's clips say about its time.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Timing {
    /// The length of one pass in seconds.
    pub seconds: f32,
    /// It starts over at its end.
    pub loops: bool,
}

impl Timing {
    /// Whether the animation holds one pose: it plays for a moment and
    /// stays on its last frame. The others move for as long as they play.
    pub fn is_static(&self) -> bool {
        !self.loops && self.seconds <= STATIC_SECONDS
    }
}

impl Entry {
    /// Whether the animation holds one pose; `None` until its clips were
    /// read.
    pub fn is_static(&self) -> Option<bool> {
        self.timing.map(|t| t.is_static())
    }

    /// The controller that names the H position this is a half of: the
    /// override's for the H scenes' own animations, whose base controller
    /// a whole category shares; for AnimationLoader's, in its groups, its
    /// bundle and controller as one key ([`crate::dan_look::added_key`]),
    /// as mods reuse controller names; else its own.
    pub fn position_controller(&self) -> std::borrow::Cow<'_, str> {
        if let Some((bundle, controller)) = self.added_layer() {
            crate::dan_look::added_key(bundle, controller).into()
        } else if !self.override_controller.is_empty() {
            self.override_controller.as_str().into()
        } else if self.h && is_al_group(self.group) {
            crate::dan_look::added_key(&self.bundle, &self.controller).into()
        } else {
            self.controller.as_str().into()
        }
    }

    /// For a position AnimationLoader adds as the H scenes play it, under
    /// its donor's base controller: the bundle and controller of its own
    /// half, the top layer of its override.
    pub fn added_layer(&self) -> Option<(&str, &str)> {
        crate::motion::added_layer(&self.override_bundle, &self.override_controller)
    }

    /// Whether it plays a position AnimationLoader adds as the H scenes
    /// do, blended by the body, rather than one clip of it as CharaStudio
    /// lists them.
    pub fn blended(&self) -> bool {
        self.added_layer().is_some()
    }

    /// The controller whose clips replace the base's, for the animations
    /// whose list names one.
    pub fn over(&self) -> crate::motion::Override<'_> {
        (!self.override_bundle.is_empty()).then_some((self.override_bundle.as_str(), self.override_controller.as_str()))
    }
}

/// The whole list: the animations with the names of their groups and
/// categories.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Library {
    pub entries: Vec<Entry>,
    /// How many of the animations, from the first, have their timing.
    timed: usize,
    groups: BTreeMap<i32, String>,
    categories: BTreeMap<(i32, i32), String>,
    /// For each half of a position AnimationLoader adds, by its
    /// [`crate::dan_look::added_key`] and, where the name is free, its
    /// bare controller (lowercase), the state the H scenes play each of
    /// its clips under (see [`Library::h_state`]).
    h_states: BTreeMap<String, BTreeMap<String, String>>,
}

/// A category of a group that has animations, for a list of folders.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Category {
    pub group: i32,
    pub category: i32,
    /// `Group: Category` in English.
    pub name: String,
    pub count: usize,
}

/// A group of the browsing tree with its categories and how many
/// animations each holds.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Branch {
    pub name: String,
    pub count: usize,
    pub categories: Vec<(String, usize)>,
}

fn lowered(s: &str) -> impl Iterator<Item = char> + '_ {
    s.trim().chars().flat_map(char::to_lowercase)
}

/// The same name, whatever its capitals and the spaces around it.
pub fn same_name(a: &str, b: &str) -> bool {
    lowered(a).eq(lowered(b))
}

/// Builds the browsing tree from the group and category names of some
/// animations, in the order they first appear.
pub fn tree_of<'a>(named: impl Iterator<Item = (&'a str, &'a str)>) -> Vec<Branch> {
    let mut out: Vec<Branch> = Vec::new();
    for (group, category) in named {
        let at = match out.iter().position(|b| same_name(&b.name, group)) {
            Some(at) => at,
            None => {
                out.push(Branch {
                    name: group.trim().to_owned(),
                    count: 0,
                    categories: Vec::new(),
                });
                out.len() - 1
            }
        };
        let branch = &mut out[at];
        branch.count += 1;
        match branch.categories.iter_mut().find(|(name, _)| same_name(name, category)) {
            Some((_, count)) => *count += 1,
            None => branch.categories.push((category.trim().to_owned(), 1)),
        }
    }
    out
}

/// The rows of a sheet, each a row of cells.
pub type Rows = Vec<Vec<String>>;

/// The rows of a sheet as the game stores it in a bundle (`ExcelData`).
pub fn sheet_rows(sheet: &UObject) -> Rows {
    let cells = |row: &UValue| -> Vec<String> {
        row.as_object()
            .and_then(|r| r.array("list"))
            .unwrap_or_default()
            .iter()
            .map(|c| c.as_str().unwrap_or_default().to_owned())
            .collect()
    };
    sheet.array("list").unwrap_or_default().iter().map(cells).collect()
}

fn rows(sheet: &Rows) -> impl Iterator<Item = Vec<&str>> {
    sheet.iter().map(|row| row.iter().map(String::as_str).collect())
}

/// The numbers in a sheet's name after `prefix`: `Anime_00_07_22` gives
/// 0, 7 and 22 for `Anime_`.
fn sheet_numbers(name: &str, prefix: &str) -> Option<Vec<i32>> {
    name.get(..prefix.len()).filter(|p| p.eq_ignore_ascii_case(prefix))?;
    name[prefix.len()..].split('_').map(|n| n.parse().ok()).collect()
}

/// The two shapes an animation sheet comes in. Both name the animation
/// in column 3, its bundle in 4 and its controller in 5, and the game
/// reads them into one list; they part after that, the H scenes' sheets
/// carrying a second bundle and file (the override) in 6 and 7 before
/// the clip.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum Layout {
    /// `Anime_<n>_<group>_<category>`: the clip is column 6.
    Studio,
    /// `HAnime_<n>_<group>_<category>`: the clip is column 8.
    HScene,
}

impl Layout {
    fn prefix(self) -> &'static str {
        match self {
            Layout::Studio => "Anime_",
            Layout::HScene => "HAnime_",
        }
    }

    /// The column holding the state the controller plays.
    fn state(self) -> usize {
        match self {
            Layout::Studio => 6,
            Layout::HScene => 8,
        }
    }

    /// The columns holding the bundle and the file of the controller
    /// whose clips replace the base's. CharaStudio's own sheets have
    /// none, so they are pointed at an empty cell.
    fn over(self) -> (usize, usize) {
        match self {
            Layout::Studio => (usize::MAX, usize::MAX),
            Layout::HScene => (6, 7),
        }
    }
}

/// Whether a sheet lists animations, in either of the two shapes, and
/// the last column its rows carry if it does. This is the rule the
/// library itself goes by in [`Library::add_bundle`], for anything that
/// counts what a mod brings without reading the sheets: a sheet of
/// items, maps or anything else lists no animations, and the H scenes'
/// sheets list as many as CharaStudio's own.
pub fn animation_sheet(name: &str) -> Option<usize> {
    [Layout::Studio, Layout::HScene]
        .into_iter()
        .find(|l| sheet_numbers(name, l.prefix()).is_some_and(|n| n.len() == 3))
        .map(Layout::state)
}

impl Library {
    /// Adds the sheets of one `studio/info` bundle, or of one folder of
    /// list files of a mod. `sheets` are the sheets by name, `listed` is
    /// who brings them and `installed` says whether a bundle exists. A bundle's sheet of
    /// groups is the one named after the bundle, `AnimeGroup_<stem>`; a
    /// mod's folder has no such name to go by (`stem` is `None`) and every
    /// `AnimeGroup_` sheet in it counts, as for Sideloader.
    pub fn add_bundle(
        &mut self,
        stem: Option<&str>,
        sheets: &[(String, Rows)],
        listed: &Source,
        installed: &dyn Fn(&str) -> bool,
    ) {
        let is_groups = |name: &str| match stem {
            Some(stem) => name.eq_ignore_ascii_case(&format!("AnimeGroup_{stem}")),
            None => name.get(..11).is_some_and(|p| p.eq_ignore_ascii_case("AnimeGroup_")),
        };
        for (_, sheet) in sheets.iter().filter(|(n, _)| is_groups(n)) {
            for row in rows(sheet).skip(1) {
                if let (Some(Ok(group)), Some(name)) = (row.first().map(|c| c.trim().parse()), row.get(1)) {
                    self.groups.insert(group, (*name).to_owned());
                }
            }
        }
        // Category sheets by group, then by their own number.
        let mut ordered: Vec<(Vec<i32>, &Rows)> = sheets
            .iter()
            .filter_map(|(n, s)| Some((sheet_numbers(n, "AnimeCategory_").filter(|v| v.len() == 2)?, s)))
            .collect();
        ordered.sort_by_key(|(n, _)| (n[1], n[0]));
        for (numbers, sheet) in ordered {
            let group = numbers[1];
            if !self.groups.contains_key(&group) {
                continue;
            }
            for row in rows(sheet).skip(1) {
                if let (Some(Ok(category)), Some(name)) = (row.first().map(|c| c.trim().parse::<i32>()), row.get(1)) {
                    self.categories.insert((group, category), (*name).to_owned());
                }
            }
        }
        // Animation sheets by group, category, then number: CharaStudio's
        // own first, then the H scenes', as the game reads them, so that a
        // clash of numbers ends the way it does there.
        let mut ordered: Vec<(Layout, Vec<i32>, &Rows)> = Vec::new();
        for (name, sheet) in sheets {
            for layout in [Layout::Studio, Layout::HScene] {
                if let Some(numbers) = sheet_numbers(name, layout.prefix()).filter(|v| v.len() == 3) {
                    ordered.push((layout, numbers, sheet));
                    break;
                }
            }
        }
        ordered.sort_by_key(|(layout, n, _)| (*layout, n[1], n[2], n[0]));
        for (layout, _, sheet) in ordered {
            for row in rows(sheet).skip(2) {
                let cell = |i: usize| row.get(i).copied().unwrap_or_default();
                let number = |i: usize| cell(i).trim().parse::<i32>().ok();
                let (Some(no), Some(group), Some(category)) = (number(0), number(1), number(2)) else {
                    continue;
                };
                let bundle = cell(4);
                if !installed(bundle) {
                    continue;
                }
                let mut controller = cell(5).to_owned();
                // The row of `khh_m_49`'s `Idle` names the woman's base.
                if layout == Layout::HScene && cell(layout.over().1).contains("_m_") {
                    controller = controller.replace("_f_base", "_m_base");
                }
                let pose = Entry {
                    group,
                    category,
                    number: no,
                    original: cell(3).to_owned(),
                    name: english(cell(3)),
                    bundle: bundle.to_owned(),
                    controller,
                    state: cell(layout.state()).to_owned(),
                    override_bundle: cell(layout.over().0).to_owned(),
                    override_controller: cell(layout.over().1).to_owned(),
                    timing: None,
                    source: listed.clone(),
                    h: layout == Layout::HScene,
                };
                match self
                    .entries
                    .iter_mut()
                    .find(|p| (p.group, p.category, p.number) == (group, category, no))
                {
                    Some(old) => *old = pose,
                    None => self.entries.push(pose),
                }
            }
        }
    }

    /// Adds the positions AnimationLoader brings, as its own patch of
    /// `Studio.Info.LoadExcelDataCoroutine` lists them: for each H mode a
    /// group per sex, `AL M <mode>` and `AL F <mode>`, under the numbers
    /// of its `EModeGroups`; in it a category per position, numbered by
    /// its `StudioId` and named by its `AnimationName` (else its
    /// controller); in that one animation per clip of the mode's fixed
    /// list (`AnimationClips.Clips`, by service kind for houshi), played
    /// from the sex's bundle and controller. A position with no bundle or
    /// controller for a sex is not in that sex's group, and a mode
    /// without a list of clips gives no animations, as there.
    ///
    /// CharaStudio leaves out the positions without a `StudioId`, which
    /// only the H scenes list; Renkatsu lists them too, in the same
    /// groups, under category numbers after the ones in use, as it does a
    /// position whose `StudioId` another already took.
    ///
    /// Beside the clips, each position is listed as the H scenes play it,
    /// where `base` knows its donor (sex 0 the male, 1 the female): one
    /// animation per state of the donor's base controller that plays a
    /// clip of the mode's list, numbered from [`AL_BLENDED`]. The H scene
    /// loads the donor's row, so the base controller with the donor's
    /// override, and AnimationLoader puts the position's clips over them
    /// by name (`SwapAnimation`); the state then blends the small, middle
    /// and large clips by the female's height, which
    /// `HActionBase.SetDefaultAnimatorFloat` gives both partners. One
    /// clip alone fits a body of that one height only.
    pub fn add_animation_loader(
        &mut self,
        positions: &[(Source, rk_vfs::animation_loader::Position)],
        installed: &dyn Fn(&str) -> bool,
        base: &dyn Fn(&rk_vfs::animation_loader::Position, u8) -> Option<AlBase>,
    ) {
        use rk_vfs::animation_loader::MODES;
        // Where Renkatsu's own numbers for categories start.
        const OWN: i32 = 100_000;
        for sex in [0u8, 1] {
            for (mode, &mode_name) in MODES.iter().enumerate() {
                let Some(group) = al_group(mode as i32, sex) else {
                    continue;
                };
                let mut next = OWN;
                let mut taken: Vec<i32> = Vec::new();
                let mut listed = false;
                for (source, p) in positions.iter().filter(|(_, p)| p.mode == mode as i32) {
                    let (bundle, controller) = match sex {
                        0 => (&p.path_male, &p.controller_male),
                        _ => (&p.path_female, &p.controller_female),
                    };
                    if bundle.is_empty() || controller.is_empty() || !installed(bundle) {
                        continue;
                    }
                    let category = if p.studio_id >= 0 && !taken.contains(&p.studio_id) {
                        p.studio_id
                    } else {
                        next += 1;
                        next - 1
                    };
                    taken.push(category);
                    let name = if p.name.is_empty() { controller } else { &p.name };
                    self.categories.insert((group, category), name.clone());
                    listed = true;
                    for (number, clip) in al_clips(p.mode, p.kind_houshi).iter().enumerate() {
                        self.entries.push(Entry {
                            group,
                            category,
                            number: number as i32,
                            original: (*clip).to_owned(),
                            name: (*clip).to_owned(),
                            bundle: bundle.clone(),
                            controller: controller.clone(),
                            state: (*clip).to_owned(),
                            override_bundle: String::new(),
                            override_controller: String::new(),
                            timing: None,
                            source: source.clone(),
                            h: true,
                        });
                    }
                    let Some(base) = base(p, sex) else {
                        continue;
                    };
                    let clips = al_clips(p.mode, p.kind_houshi);
                    let (over_bundle, over_controller) =
                        crate::motion::layered((&base.over.0, &base.over.1), (bundle, controller));
                    let states = base
                        .states
                        .iter()
                        .filter(|(_, plays)| plays.iter().any(|c| clips.contains(&c.as_str())));
                    for (number, (state, _)) in states.enumerate() {
                        self.entries.push(Entry {
                            group,
                            category,
                            number: AL_BLENDED + number as i32,
                            original: state.clone(),
                            name: state.clone(),
                            bundle: base.bundle.clone(),
                            controller: base.controller.clone(),
                            state: state.clone(),
                            override_bundle: over_bundle.clone(),
                            override_controller: over_controller.clone(),
                            timing: None,
                            source: source.clone(),
                            h: true,
                        });
                    }
                }
                if listed {
                    let sex = if sex == 0 { "M" } else { "F" };
                    self.groups.insert(group, format!("AL {sex} {mode_name}"));
                }
            }
        }
    }

    /// Reads the list from everything that is installed: the sheets in
    /// the `studio/info` bundles of the game, of the packages and of mods,
    /// then the list files mods bring as CSV, each mod's folders in turn.
    /// A mod or a package so adds groups and categories of its own, or
    /// puts animations into the ones that exist, by the numbers its sheets
    /// give.
    pub fn read(game: &Game) -> Library {
        let mut library = Library::koikatsu(game, false);
        library.add_aicomi(game, crate::aicomi::shared().ok().as_deref());
        library
    }

    /// As [`Library::read`], without AiComi's animations, which take
    /// seconds to list the first time: for looking up Koikatsu's own.
    pub fn of_koikatsu(game: &Game) -> Library {
        Library::koikatsu(game, false)
    }

    /// As [`Library::read`]; with `missing`, animations whose bundle is
    /// not among the content are listed too, for looking at what a
    /// package lists by itself, without the game it adds to.
    pub fn read_with(game: &Game, missing: bool) -> Library {
        let mut library = Library::koikatsu(game, missing);
        library.add_aicomi(game, None);
        library
    }

    fn add_aicomi(&mut self, game: &Game, install: Option<&crate::aicomi::Install>) {
        crate::aicomi::animations::add(game, install, self);
        self.entries.sort_by_key(|p| (p.group, p.category, p.number));
    }

    fn koikatsu(game: &Game, missing: bool) -> Library {
        let installed = |bundle: &str| missing || game.assets.index.bundles.contains_key(&rk_vfs::index::norm(bundle));
        let mut paths: Vec<&String> = game
            .assets
            .index
            .bundles
            .keys()
            .filter(|p| p.starts_with("studio/info/"))
            .collect();
        paths.sort();
        let mut library = Library::default();
        for path in paths {
            let stem = path
                .rsplit('/')
                .next()
                .unwrap_or(path)
                .trim_end_matches(".unity3d")
                .to_owned();
            let mut sheets = Vec::new();
            // The game's own bundle first, then the mods' of the same name,
            // whose entries replace the game's.
            for bundle in game.assets.bundles(path).into_iter().rev() {
                for file in &bundle.files {
                    for info in file.sf.objects_of(class::MONO_BEHAVIOUR) {
                        let Some(name) = file.sf.name(info) else { continue };
                        let lower = name.to_ascii_lowercase();
                        if !lower.starts_with("anime") && !lower.starts_with("hanime") {
                            continue;
                        }
                        if let Ok(sheet) = file.sf.read(info) {
                            sheets.push((name, sheet_rows(&sheet)));
                        }
                    }
                }
            }
            let listed = source_of(&game.assets.index, path).unwrap_or_default();
            library.add_bundle(Some(&stem), &sheets, &listed, &installed);
        }
        // The list files of mods, a folder of a mod at a time.
        let mut folders: Vec<(Option<u32>, &str)> = Vec::new();
        for sheet in &game.assets.index.studio_sheets {
            if !folders.contains(&(sheet.mod_idx, sheet.folder.as_str())) {
                folders.push((sheet.mod_idx, &sheet.folder));
            }
        }
        for (mod_idx, folder) in folders {
            let sheets: Vec<(String, Rows)> = game
                .assets
                .index
                .studio_sheets
                .iter()
                .filter(|s| (s.mod_idx, s.folder.as_str()) == (mod_idx, folder))
                .map(|s| (s.name.clone(), s.rows.clone()))
                .collect();
            let listed = mod_idx.map_or(Source::Game, |i| mod_source(&game.assets.index, i));
            library.add_bundle(None, &sheets, &listed, &installed);
        }
        // The positions AnimationLoader adds.
        let index = &game.assets.index;
        let added: Vec<(Source, rk_vfs::animation_loader::Position)> = rk_vfs::animation_loader::load_by_mod(index)
            .into_iter()
            .map(|(m, p)| (mod_source(index, m), p))
            .collect();
        let donors = std::cell::RefCell::new(Donors::default());
        let base = |p: &rk_vfs::animation_loader::Position, sex: u8| donors.borrow_mut().base(game, p, sex);
        let own = library.entries.len();
        library.add_animation_loader(&added, &installed, &base);
        library.leave_out_missing(game, own);
        library.h_states = al_h_states(added.iter().map(|(_, p)| p), &base);
        if installed(MAKER_POSE.0) {
            library.entries.push(maker_pose(
                source_of(&game.assets.index, MAKER_POSE.0).unwrap_or_default(),
            ));
        }
        library.entries.sort_by_key(|p| (p.group, p.category, p.number));
        library
    }

    /// Takes out the animations from `start` on whose controller lacks their
    /// state. AnimationLoader lists the same clips for every position of a
    /// mode; the ones a position does not have play nothing in CharaStudio.
    fn leave_out_missing(&mut self, game: &Game, start: usize) {
        use rayon::prelude::*;
        let added = self.entries.split_off(start);
        let mut wanted: BTreeMap<(&str, &str), Vec<usize>> = BTreeMap::new();
        for (i, e) in added.iter().enumerate() {
            wanted.entry((&e.bundle, &e.controller)).or_default().push(i);
        }
        let missing: std::collections::HashSet<usize> = wanted
            .into_par_iter()
            .flat_map_iter(|((bundle, controller), mut rows)| {
                let read = || {
                    let kind = Some(class::ANIMATOR_CONTROLLER);
                    let object = game.assets.find(bundle, controller, kind, None)?;
                    rk_unityfs::animation::AnimatorController::read(&object.read().ok()?).ok()
                };
                match read() {
                    Some(c) => rows.retain(|&i| c.state(&added[i].state).is_none()),
                    None => rows.clear(),
                }
                rows
            })
            .collect();
        let rest = added.into_iter().enumerate().filter(|(i, _)| !missing.contains(i));
        self.entries.extend(rest.map(|(_, e)| e));
    }

    pub(crate) fn name_group(&mut self, group: i32, name: &str) {
        self.groups.insert(group, name.to_owned());
    }

    pub(crate) fn name_category(&mut self, group: i32, category: i32, name: &str) {
        self.categories.insert((group, category), name.to_owned());
    }

    /// The state the H scenes play `state` of `controller` under, which
    /// their lists of sounds, breaths, faces and look-at targets name: for
    /// a clip of a position AnimationLoader adds, its donor's state that
    /// plays it (`WLoop` for `M_WLoop1`, `M_OUT_Start` for `L_OUT_Start`);
    /// else `state` itself, as the H scenes' own animations in CharaStudio
    /// are named by those states already.
    /// `controller` is as [`Entry::position_controller`] gives it.
    pub fn h_state<'a>(&'a self, controller: &str, state: &'a str) -> &'a str {
        self.h_states
            .get(&controller.to_ascii_lowercase())
            .and_then(|m| m.get(state))
            .map_or(state, String::as_str)
    }

    /// Whether `controller` (an [`crate::dan_look::added_key`] or a bare
    /// name) plays a half of a position AnimationLoader adds, whose donor
    /// the game has.
    pub fn is_added_position(&self, controller: &str) -> bool {
        self.h_states.contains_key(&controller.to_ascii_lowercase())
    }

    /// How many animations have their timing.
    pub fn timed(&self) -> usize {
        self.timed
    }

    /// Reads the timing of the animations that lack it, from their clips,
    /// until `enough` says to stop; true once every animation has it. An
    /// animation's length is in its clips alone (the controller only says
    /// whether a state loops), so this reads them all, a few at a time
    /// when the caller has a frame to draw. An animation that cannot be
    /// read counts as one without length.
    pub fn time(&mut self, game: &Game, enough: &dyn Fn() -> bool) -> bool {
        let parameters = Self::TIMING_BODY;
        while self.timed < self.entries.len() {
            if enough() {
                return false;
            }
            let pose = &mut self.entries[self.timed];
            pose.timing = Some(timing_of(game, pose, &parameters));
            self.timed += 1;
        }
        true
    }

    /// Takes the timing of the animation at `index`, read elsewhere.
    /// Animations are counted as timed in order, up to the first without.
    pub fn record(&mut self, index: usize, timing: Timing) {
        if let Some(entry) = self.entries.get_mut(index) {
            entry.timing = Some(timing);
        }
        while self.entries.get(self.timed).is_some_and(|e| e.timing.is_some()) {
            self.timed += 1;
        }
    }

    /// The body timings are read for: a middling one, where blends by
    /// height sit between their clips.
    pub const TIMING_BODY: crate::motion::Parameters = crate::motion::Parameters {
        height: 0.5,
        breast: 0.5,
        options: None,
        other: None,
    };

    /// The categories that have animations, in the game's order.
    pub fn categories(&self) -> Vec<Category> {
        let mut out: Vec<Category> = Vec::new();
        for pose in &self.entries {
            match out.last_mut() {
                Some(last) if (last.group, last.category) == (pose.group, pose.category) => last.count += 1,
                _ => out.push(Category {
                    group: pose.group,
                    category: pose.category,
                    name: self.category_name(pose.group, pose.category),
                    count: 1,
                }),
            }
        }
        out
    }

    /// `Group: Category` in English.
    pub fn category_name(&self, group: i32, category: i32) -> String {
        let group_name = self.groups.get(&group).map_or_else(String::new, |g| english(g));
        let name = self
            .categories
            .get(&(group, category))
            .map_or_else(|| format!("Category {category}"), |c| english(c));
        if group_name.is_empty() {
            name
        } else {
            format!("{group_name}: {name}")
        }
    }

    /// The name of a group in English, or `Group <n>` for one no sheet
    /// names.
    pub fn group_name(&self, group: i32) -> String {
        self.groups
            .get(&group)
            .map_or_else(|| format!("Group {group}"), |g| english(g))
    }

    /// The name of a category in English, without its group.
    pub fn category_label(&self, group: i32, category: i32) -> String {
        self.categories
            .get(&(group, category))
            .map_or_else(|| format!("Category {category}"), |c| english(c))
    }

    /// The groups and their categories for browsing, in the list's order.
    /// They are told apart by name, not by number: categories of the same
    /// name in groups of the same name are one, whichever source brought
    /// them and whatever numbers it used.
    pub fn tree(&self) -> Vec<Branch> {
        let named: Vec<(String, String)> = self
            .entries
            .iter()
            .map(|e| (self.group_name(e.group), self.category_label(e.group, e.category)))
            .collect();
        tree_of(named.iter().map(|(g, c)| (g.as_str(), c.as_str())))
    }

    /// The animations that play the other parts of the H position the one
    /// at `index` is a part of, in the same state: found by the game's
    /// data, the controllers `AnimationInfo` lists together, AiComi's own
    /// lists and AnimationLoader's male and female controller of a
    /// position, never by names.
    pub fn partners_of(&self, halves: &crate::dan_look::Halves, index: usize) -> Vec<usize> {
        let Some(mine) = self.entries.get(index).filter(|e| e.h) else {
            return Vec::new();
        };
        let Some(pairing) = halves.pairing(&mine.position_controller()) else {
            return Vec::new();
        };
        let plays = |controller: &str| {
            self.entries.iter().position(|e| {
                e.h && e.state == mine.state
                    && e.blended() == mine.blended()
                    && e.position_controller().eq_ignore_ascii_case(controller)
            })
        };
        pairing.others.iter().filter_map(|p| plays(&p.controller)).collect()
    }

    /// Every H position in the list, state by state, as the indices of
    /// the parts that have it, the females' first, by the same data as
    /// [`Library::partners_of`]. A position AnimationLoader adds is
    /// listed as the H scenes play it; its single clips, which fit one
    /// height each, are left to their groups.
    pub fn positions(&self, halves: &crate::dan_look::Halves) -> Vec<Vec<usize>> {
        let whole = |e: &Entry| e.h && (e.blended() || !is_al_group(e.group));
        let mut by_part: std::collections::HashMap<(String, &str), usize> = std::collections::HashMap::new();
        for (i, e) in self.entries.iter().enumerate().filter(|(_, e)| whole(e)) {
            by_part
                .entry((e.position_controller().to_ascii_lowercase(), e.state.as_str()))
                .or_insert(i);
        }
        let mut out = Vec::new();
        for (i, e) in self.entries.iter().enumerate().filter(|(_, e)| whole(e)) {
            let controller = e.position_controller();
            let Some(cast) = halves.cast(&controller) else { continue };
            let mut parts: Vec<usize> = cast
                .parts
                .iter()
                .filter_map(|p| by_part.get(&(p.controller.clone(), e.state.as_str())).copied())
                .collect();
            // Once, with the first part that has the state.
            if parts.len() > 1 && self.same_part(parts[0], i) {
                parts[0] = i;
                out.push(parts);
            }
        }
        out
    }

    fn same_part(&self, a: usize, b: usize) -> bool {
        let (a, b) = (&self.entries[a], &self.entries[b]);
        a.state == b.state && a.position_controller().eq_ignore_ascii_case(&b.position_controller())
    }

    /// The animation CharaStudio has under these numbers.
    pub fn find(&self, group: i32, category: i32, number: i32) -> Option<&Entry> {
        self.entries
            .iter()
            .find(|p| (p.group, p.category, p.number) == (group, category, number))
    }
}

impl Library {
    /// The groups that have animations, in the game's order: the group's
    /// number, its name in English and how many animations it has.
    pub fn groups(&self) -> Vec<(i32, String, usize)> {
        let mut out: Vec<(i32, String, usize)> = Vec::new();
        for pose in &self.entries {
            match out.iter_mut().find(|g| g.0 == pose.group) {
                Some(group) => group.2 += 1,
                None => {
                    let name = self
                        .groups
                        .get(&pose.group)
                        .map_or_else(|| format!("Group {}", pose.group), |g| english(g));
                    out.push((pose.group, name, 1));
                }
            }
        }
        out
    }
}

/// Where the H scenes play a half of a position AnimationLoader adds:
/// its donor's row of `AnimationInfo`.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct AlBase {
    /// The donor's base controller (cells 11 and 12 for the male, 22 and
    /// 23 for the female).
    pub bundle: String,
    pub controller: String,
    /// The donor's own override, bundle and controller (cells 14 and 15,
    /// 26 and 27), whose clips stay where the position has none of a
    /// name.
    pub over: (String, String),
    /// The base controller's states in its order.
    pub states: States,
}

/// A controller's states, each with the names of the clips its blend
/// trees play.
pub type States = Vec<(String, Vec<String>)>;

/// The number the animations of a position as the H scenes play it start
/// at in its category, after its clips'.
pub const AL_BLENDED: i32 = 1000;

/// The donors' rows and base controllers, read as they are asked for.
#[derive(Default)]
struct Donors {
    /// Each mode's rows by id, a later row replacing an earlier one: for
    /// the male and for the female, the base bundle and controller and
    /// the override's.
    tables: BTreeMap<i32, BTreeMap<i32, [[String; 4]; 2]>>,
    /// Each base controller's states with their clips.
    bases: BTreeMap<(String, String), States>,
}

impl Donors {
    /// The base of a half (0 the male's, 1 the female's); none for a
    /// position whose donor the game lacks, which AnimationLoader leaves
    /// out of the H scenes.
    fn base(&mut self, game: &Game, p: &rk_vfs::animation_loader::Position, sex: u8) -> Option<AlBase> {
        use crate::dan_look::{list_text, rows};
        let table = self.tables.entry(p.mode).or_insert_with(|| {
            let text = list_text(game, "h/list/", &format!("AnimationInfo_{:02}", p.mode));
            let mut by_id = BTreeMap::new();
            for row in rows(&text) {
                let cell = |i: usize| row.get(i).map(|c| c.trim()).unwrap_or_default().to_owned();
                if let Ok(id) = cell(1).parse::<i32>() {
                    by_id.insert(
                        id,
                        [
                            [cell(11), cell(12), cell(14), cell(15)],
                            [cell(22), cell(23), cell(26), cell(27)],
                        ],
                    );
                }
            }
            by_id
        });
        let [bundle, controller, over_bundle, over_controller] = table.get(&p.donor)?.get(usize::from(sex))?.clone();
        if controller.is_empty() {
            return None;
        }
        let states = self
            .bases
            .entry((bundle.clone(), controller.clone()))
            .or_insert_with(|| base_states(game, &bundle, &controller).unwrap_or_default())
            .clone();
        Some(AlBase {
            bundle,
            controller,
            over: (over_bundle, over_controller),
            states,
        })
    }
}

/// For each controller of the positions AnimationLoader adds (lowercase),
/// the state of the H scenes each of its clips plays under.
///
/// AnimationLoader's position is a deep copy of its donor's row
/// (`ExtendList`), so the H scene loads the donor's base controller,
/// `AnimationInfo` cells 11 and 12 for the male and 22 and 23 for the
/// female, and puts the position's clips into it by their names
/// (`SwapAnimation`, `SetupAnimatorOverrideController`). A clip so plays
/// under the base state whose blend tree names it, the first that does,
/// the state the scene's lists know. A position whose donor the game
/// lacks is left out, as AnimationLoader leaves it out of the H scenes.
fn al_h_states<'a>(
    positions: impl Iterator<Item = &'a rk_vfs::animation_loader::Position>,
    base: &dyn Fn(&rk_vfs::animation_loader::Position, u8) -> Option<AlBase>,
) -> BTreeMap<String, BTreeMap<String, String>> {
    let mut out = BTreeMap::new();
    for p in positions {
        for (sex, bundle, controller) in [
            (0, &p.path_male, &p.controller_male),
            (1, &p.path_female, &p.controller_female),
        ] {
            if controller.is_empty() {
                continue;
            }
            let Some(base) = base(p, sex) else {
                continue;
            };
            let mut states = BTreeMap::new();
            for (state, clips) in &base.states {
                for clip in clips {
                    states.entry(clip.clone()).or_insert_with(|| state.clone());
                }
            }
            out.insert(crate::dan_look::added_key(bundle, controller), states.clone());
            out.entry(controller.to_ascii_lowercase()).or_insert(states);
        }
    }
    out
}

/// A controller's states in its order, each with the names of the clips
/// its blend trees play.
pub(crate) fn base_states(game: &Game, bundle: &str, controller: &str) -> Option<States> {
    let object = game
        .assets
        .find(bundle, controller, Some(class::ANIMATOR_CONTROLLER), None)?;
    let read = rk_unityfs::animation::AnimatorController::read(&object.read().ok()?).ok()?;
    let mut out = Vec::new();
    for state in &read.states {
        let clips = state
            .clip_indices()
            .into_iter()
            .filter_map(|index| read.clips.get(index).and_then(|p| game.assets.deref(&object.file, *p)))
            .map(|clip| clip.name())
            .collect();
        out.push((state.name.clone(), clips));
    }
    Some(out)
}

/// The group AnimationLoader puts a mode's positions in for a sex (0 the
/// male, 1 the female), as its `EModeGroups` numbers them; none for the
/// modes and sexes it has no group for.
pub fn al_group(mode: i32, sex: u8) -> Option<i32> {
    Some(match (mode, sex) {
        (0, 1) => 998,
        (1, 0) => 999,
        (1, 1) => 1000,
        (2, 0) => 1001,
        (2, 1) => 1002,
        (3, 1) => 1003,
        (4, 0) => 1004,
        (4, 1) => 1005,
        (5, 1) => 1006,
        _ => return None,
    })
}

/// Whether a group, by its name in English, lists the female's halves of
/// H positions: CharaStudio's `Female ...` groups of the H scenes'
/// animations, and AnimationLoader's `AL F <mode>`.
pub fn is_female_group(name: &str) -> bool {
    name.starts_with("Female") || name.starts_with("AL F ")
}

/// Whether a group is one of those AnimationLoader puts its positions in.
pub fn is_al_group(group: i32) -> bool {
    (998..=1006).contains(&group)
}

/// The clips AnimationLoader lists for a position of a mode, as its
/// `AnimationClips.Clips` has them: by service kind for houshi (hand,
/// mouth, breasts), one list for sonyu, none for the other modes.
pub fn al_clips(mode: i32, kind_houshi: i32) -> &'static [&'static str] {
    match (mode, kind_houshi) {
        (1, 0) | (1, 2) => AL_HAND,
        (1, 1) => AL_MOUTH,
        (2, _) => AL_SONYU,
        _ => &[],
    }
}

/// `AnimationClips.Clips["houshi-Hand"]`, the same as `"houshi-Breasts"`.
const AL_HAND: &[&str] = &[
    "L_Idle",
    "L_OLoop",
    "L_OUT_A",
    "L_OUT_Loop",
    "L_OUT_Start",
    "L_SLoop1",
    "L_SLoop2",
    "L_Stop_Idle",
    "L_WLoop1",
    "L_WLoop2",
    "M_Idle",
    "M_OLoop",
    "M_OUT_A",
    "M_OUT_Loop",
    "M_OUT_Start",
    "M_SLoop1",
    "M_SLoop2",
    "M_Stop_Idle",
    "M_WLoop1",
    "M_WLoop2",
    "S_Idle",
    "S_OLoop",
    "S_OUT_A",
    "S_OUT_Loop",
    "S_OUT_Start",
    "S_SLoop1",
    "S_SLoop2",
    "S_Stop_Idle",
    "S_WLoop1",
    "S_WLoop2",
];

/// `AnimationClips.Clips["houshi-Mouth"]`.
const AL_MOUTH: &[&str] = &[
    "L_Drink",
    "L_Drink_A",
    "L_Drink_IN",
    "L_Idle",
    "L_IN_Loop",
    "L_IN_Start",
    "L_OLoop",
    "L_Oral_Idle",
    "L_Oral_Idle_IN",
    "L_OUT_A",
    "L_OUT_Loop",
    "L_OUT_Start",
    "L_SLoop1",
    "L_SLoop2",
    "L_Stop_Idle",
    "L_Vomit",
    "L_Vomit_A",
    "L_Vomit_IN",
    "L_WLoop1",
    "L_WLoop2",
    "M_Drink",
    "M_Drink_A",
    "M_Drink_IN",
    "M_Idle",
    "M_IN_Loop",
    "M_IN_Start",
    "M_OLoop",
    "M_Oral_Idle",
    "M_Oral_Idle_IN",
    "M_OUT_A",
    "M_OUT_Loop",
    "M_OUT_Start",
    "M_SLoop1",
    "M_SLoop2",
    "M_Stop_Idle",
    "M_Vomit",
    "M_Vomit_A",
    "M_Vomit_IN",
    "M_WLoop1",
    "M_WLoop2",
    "S_Drink",
    "S_Drink_A",
    "S_Drink_IN",
    "S_Idle",
    "S_IN_Loop",
    "S_IN_Start",
    "S_OLoop",
    "S_Oral_Idle",
    "S_Oral_Idle_IN",
    "S_OUT_A",
    "S_OUT_Loop",
    "S_OUT_Start",
    "S_SLoop1",
    "S_SLoop2",
    "S_Stop_Idle",
    "S_Vomit",
    "S_Vomit_A",
    "S_Vomit_IN",
    "S_WLoop1",
    "S_WLoop2",
];

/// `AnimationClips.Clips["sonyu"]`.
const AL_SONYU: &[&str] = &[
    "L_Drop",
    "L_Idle",
    "L_IN_A",
    "L_Insert",
    "L_InsertIdle",
    "L_M_IN_Loop",
    "L_M_IN_Start",
    "L_M_OUT_Loop",
    "L_M_OUT_Start",
    "L_OLoop",
    "L_OUT_A",
    "L_Pull",
    "L_SF_IN_Loop",
    "L_SF_IN_Start",
    "L_SLoop1",
    "L_SLoop2",
    "L_SS_IN_A",
    "L_SS_IN_Loop",
    "L_SS_IN_Start",
    "L_WF_IN_Loop",
    "L_WF_IN_Start",
    "L_WLoop1",
    "L_WLoop2",
    "L_WS_IN_A",
    "L_WS_IN_Loop",
    "L_WS_IN_Start",
    "M_Drop",
    "M_Idle",
    "M_IN_A",
    "M_Insert",
    "M_InsertIdle",
    "M_M_IN_Loop",
    "M_M_IN_Start",
    "M_M_OUT_Loop",
    "M_M_OUT_Start",
    "M_OLoop",
    "M_OUT_A",
    "M_Pull",
    "M_SF_IN_Loop",
    "M_SF_IN_Start",
    "M_SLoop1",
    "M_SLoop2",
    "M_SS_IN_A",
    "M_SS_IN_Loop",
    "M_SS_IN_Start",
    "M_WF_IN_Loop",
    "M_WF_IN_Start",
    "M_WLoop1",
    "M_WLoop2",
    "M_WS_IN_A",
    "M_WS_IN_Loop",
    "M_WS_IN_Start",
    "S_Drop",
    "S_Idle",
    "S_IN_A",
    "S_Insert",
    "S_InsertIdle",
    "S_M_IN_Loop",
    "S_M_IN_Start",
    "S_M_OUT_Loop",
    "S_M_OUT_Start",
    "S_OLoop",
    "S_OUT_A",
    "S_Pull",
    "S_SF_IN_Loop",
    "S_SF_IN_Start",
    "S_SLoop1",
    "S_SLoop2",
    "S_SS_IN_A",
    "S_SS_IN_Loop",
    "S_SS_IN_Start",
    "S_WF_IN_Loop",
    "S_WF_IN_Start",
    "S_WLoop1",
    "S_WLoop2",
    "S_WS_IN_A",
    "S_WS_IN_Loop",
    "S_WS_IN_Start",
    "L_A_Drop",
    "L_A_Idle",
    "L_A_IN_A",
    "L_A_Insert",
    "L_A_InsertIdle",
    "L_A_M_IN_Loop",
    "L_A_M_IN_Start",
    "L_A_M_OUT_A",
    "L_A_M_OUT_Loop",
    "L_A_M_OUT_Start",
    "L_A_OLoop",
    "L_A_Pull",
    "L_A_SF_IN_Loop",
    "L_A_SF_IN_Start",
    "L_A_SLoop1",
    "L_A_SLoop2",
    "L_A_SS_IN_A",
    "L_A_SS_IN_Loop",
    "L_A_SS_IN_Start",
    "L_A_WF_IN_Loop",
    "L_A_WF_IN_Start",
    "L_A_WLoop1",
    "L_A_WLoop2",
    "L_A_WS_IN_A",
    "L_A_WS_IN_Loop",
    "L_A_WS_IN_Start",
    "M_A_Drop",
    "M_A_Idle",
    "M_A_IN_A",
    "M_A_Insert",
    "M_A_InsertIdle",
    "M_A_M_IN_Loop",
    "M_A_M_IN_Start",
    "M_A_M_OUT_A",
    "M_A_M_OUT_Loop",
    "M_A_M_OUT_Start",
    "M_A_OLoop",
    "M_A_Pull",
    "M_A_SF_IN_Loop",
    "M_A_SF_IN_Start",
    "M_A_SLoop1",
    "M_A_SLoop2",
    "M_A_SS_IN_A",
    "M_A_SS_IN_Loop",
    "M_A_SS_IN_Start",
    "M_A_WF_IN_Loop",
    "M_A_WF_IN_Start",
    "M_A_WLoop1",
    "M_A_WLoop2",
    "M_A_WS_IN_A",
    "M_A_WS_IN_Loop",
    "M_A_WS_IN_Start",
    "S_A_Drop",
    "S_A_Idle",
    "S_A_IN_A",
    "S_A_Insert",
    "S_A_InsertIdle",
    "S_A_M_IN_Loop",
    "S_A_M_IN_Start",
    "S_A_M_OUT_A",
    "S_A_M_OUT_Loop",
    "S_A_M_OUT_Start",
    "S_A_OLoop",
    "S_A_Pull",
    "S_A_SF_IN_Loop",
    "S_A_SF_IN_Start",
    "S_A_SLoop1",
    "S_A_SLoop2",
    "S_A_SS_IN_A",
    "S_A_SS_IN_Loop",
    "S_A_SS_IN_Start",
    "S_A_WF_IN_Loop",
    "S_A_WF_IN_Start",
    "S_A_WLoop1",
    "S_A_WLoop2",
    "S_A_WS_IN_A",
    "S_A_WS_IN_Loop",
    "S_A_WS_IN_Start",
];

/// A sheet from rows of cells, for tests.
pub fn sheet(rows: &[&[&str]]) -> Rows {
    rows.iter()
        .map(|cells| cells.iter().map(|c| (*c).to_owned()).collect())
        .collect()
}

/// The words the game's names of groups, categories and animations are
/// built from, longest first where one starts another.
const WORDS: &[(&str, &str)] = &[
    // Groups.
    ("キャラ", "Character"),
    ("スタジオ", "Studio"),
    ("バトル", "Battle"),
    ("アウトドア", "Outdoor"),
    ("サマー", "Summer"),
    ("アフタースクール", "After school"),
    // Categories.
    ("基本", "Basic"),
    ("感情", "Emotion"),
    ("歩く・走る", "Walk and run"),
    ("会話", "Talk"),
    ("椅子・机", "Chair and desk"),
    ("床", "Floor"),
    ("食べる", "Eat"),
    ("アクション", "Action"),
    ("リアクション", "Reaction"),
    ("ライブ", "Live show"),
    ("追加", "Extra"),
    ("和", "Japanese style"),
    ("メカ", "Mecha"),
    ("ファンタジー", "Fantasy"),
    ("グラビア", "Photo shoot"),
    ("休日", "Day off"),
    ("ハロウィン", "Halloween"),
    ("クリスマス", "Christmas"),
    ("カットイン", "Cut-in"),
    // Animations.
    ("あくび", "Yawn"),
    ("お姉さん座り", "Sit with legs to the side"),
    ("お茶をたてる待機", "Make tea, wait"),
    ("お茶をたてる", "Make tea"),
    ("お茶を飲む待機", "Drink tea, wait"),
    ("お茶を飲む", "Drink tea"),
    ("くしゃみ", "Sneeze"),
    ("しゃがみ歩き", "Crouch walk"),
    ("しゃがみ", "Crouch"),
    ("しんきゃく", "Stomp"),
    ("アニメ", "Animation"),
    ("ウクレレ", "Ukulele"),
    ("クロールで泳ぐ", "Swim crawl"),
    ("ゲームをする", "Play a game"),
    ("シャドーボクシング", "Shadow boxing"),
    ("シューティング", "Shooting"),
    ("シーン", "Scene"),
    ("スイング", "Swing"),
    ("スクワット", "Squat"),
    ("ストレッチ", "Stretch"),
    ("スマホを眺める", "Look at phone"),
    ("ソファーでまったり", "Relax on sofa"),
    ("ダイブ", "Dive"),
    ("ダンス練習待機", "Dance practice, wait"),
    ("ダンス練習", "Dance practice"),
    ("ダンス", "Dance"),
    ("チアダンス待機", "Cheer dance, wait"),
    ("チアダンス練習", "Cheer dance practice"),
    ("チラシを配る", "Hand out flyers"),
    ("パタパタ", "Fan oneself"),
    ("ビーチボール", "Beach ball"),
    ("フリック操作", "Swipe on phone"),
    ("フル", "Full"),
    ("プール座り", "Sit by the pool"),
    ("ベンチで寝る", "Sleep on bench"),
    ("ポスターを貼る", "Put up poster"),
    ("立ちポーズ", "Standing pose"),
    // The game's first animation holds the T pose; "Default pose" is the
    // character maker's standing pose, listed before it.
    ("初期ポーズ", "T-pose"),
    ("ポールダンス", "Pole dance"),
    ("ポーズ", "Pose"),
    ("ライフル", "Rifle"),
    ("リップクリームを塗る待機", "Lip balm, wait"),
    ("リップクリームを塗る", "Put on lip balm"),
    ("両手剣", "Two-handed sword"),
    ("中腰", "Half crouch"),
    ("二丁拳銃", "Two pistols"),
    ("伸び", "Stretch up"),
    ("倒れる", "Fall down"),
    ("勉強をする待機", "Study, wait"),
    ("勉強をする", "Study"),
    ("動き回る", "Move around"),
    ("呼び出し", "Call over"),
    ("驚恥他", "Surprise, shame and others"),
    ("哀", "Sad"),
    ("喜", "Happy"),
    ("怒", "Angry"),
    ("壁立ち", "Stand at wall"),
    ("外を眺める", "Look outside"),
    ("水を掛けられる", "Get splashed"),
    ("水を掛ける", "Splash water"),
    ("準備体操", "Warm-up"),
    ("女の子座り", "Sit on heels apart"),
    ("姿勢を変える", "Change posture"),
    ("容姿を確認する待機", "Check looks, wait"),
    ("容姿を確認する", "Check looks"),
    ("寝たふり", "Pretend to sleep"),
    ("寝返り待機", "Turn over, wait"),
    ("寝返り", "Turn over"),
    ("添い寝", "Lie alongside"),
    ("机で寝る", "Sleep at desk"),
    ("椅子で寝る", "Sleep on chair"),
    ("寝バック", "Lying from behind"),
    ("寝位", "Lying position"),
    ("寝", "Lie down"),
    ("小太刀二刀", "Two short swords"),
    ("小太刀", "Short sword"),
    ("横座り", "Sit sideways"),
    ("正座", "Kneel formally"),
    ("座り", "Sit"),
    ("弓矢", "Bow and arrow"),
    ("箒持ち待機さぼり", "Hold broom, slack off"),
    ("箒持ち待機", "Hold broom, wait"),
    ("足を組み待機", "Legs crossed, wait"),
    ("足を組み換える", "Cross legs the other way"),
    ("恥ずかしがる", "Embarrassed"),
    ("手を振る", "Wave"),
    ("手を触れられ嫌がられる", "Hand touched, dislikes it"),
    ("手を触れられ恥ずかしがる", "Hand touched, embarrassed"),
    ("胸を見られ恥ずかしがる", "Looked at, embarrassed"),
    ("胸を触られ隠す", "Covers chest"),
    ("頬を触られ嫌がられる", "Cheek touched, dislikes it"),
    ("顔を見られ隠す", "Hides face"),
    ("隠すループ", "Cover up, loop"),
    ("隠す", "Cover up"),
    ("投擲", "Throw"),
    ("拳銃", "Pistol"),
    ("掃く", "Sweep"),
    ("攻撃", "Attack"),
    ("防御", "Guard"),
    ("暑がる", "Feel hot"),
    ("本を探す", "Look for a book"),
    ("本を見る", "Look at a book"),
    ("本を読む待機", "Read a book, wait"),
    ("本を読む", "Read a book"),
    ("机によりかかる", "Lean on desk"),
    ("机に座る", "Sit on desk"),
    ("机を拭く", "Wipe desk"),
    ("窓を拭く", "Wipe window"),
    ("格闘", "Martial arts"),
    ("棒・槍", "Staff and spear"),
    ("槌・鎌", "Hammer and scythe"),
    ("盾と剣", "Shield and sword"),
    ("片手剣", "One-handed sword"),
    ("片足上げ抱え", "Hold one leg up"),
    ("気弾", "Energy blast"),
    ("魔法本", "Spell book"),
    ("魔法杖", "Magic staff"),
    ("着替え", "Change clothes"),
    ("絵を描く待機", "Draw, wait"),
    ("絵を描く", "Draw"),
    ("腰振り", "Sway hips"),
    ("自撮り待機", "Selfie, wait"),
    ("自撮り", "Selfie"),
    ("音楽を聴く", "Listen to music"),
    ("髪を直す", "Fix hair"),
    ("食事", "Meal"),
    ("飲む待機", "Drink, wait"),
    ("飲む", "Drink"),
    ("歩く", "Walk"),
    ("走り", "Run"),
    ("走る", "Run"),
    ("話す", "Talk"),
    ("立ち", "Stand"),
    ("椅子", "Chair"),
    ("待機", "Wait"),
    // The H scenes' groups.
    ("ダークネス", "Darkness"),
    ("複数", "Multiple"),
    ("愛撫", "Foreplay"),
    ("特殊", "Special"),
    ("レズ", "Lesbian"),
    ("奉仕", "Service"),
    ("挿入前", "Before insertion"),
    ("挿入", "Insertion"),
    // Where they happen.
    ("本棚", "Bookshelf"),
    ("ソファ", "Sofa"),
    ("ベンチ", "Bench"),
    ("フェンス", "Fence"),
    ("プール", "Pool"),
    ("トイレ", "Toilet"),
    ("シャワー", "Shower"),
    ("ハードル", "Hurdle"),
    ("跳び箱", "Vaulting box"),
    // The positions.
    ("開脚", "Spread legs"),
    ("正常位", "Missionary"),
    ("マングリ", "Piledriver"),
    ("騎乗位", "Cowgirl"),
    ("後背位", "Doggy style"),
    ("側位", "Side position"),
    ("立位", "Standing position"),
    ("駅弁", "Standing carry"),
    ("種付けプレス", "Mating press"),
    ("四つん這い", "On all fours"),
    ("仰向け", "On her back"),
    ("対面", "Facing"),
    ("背面", "Facing away"),
    ("バック", "From behind"),
    ("アナル", "Anal"),
    ("片足上げ", "One leg up"),
    ("押さえ", "Held down"),
    ("押し付け", "Pressed against"),
    ("腕引っ張り", "Arms pulled"),
    ("腕はさみ", "Arms squeezed"),
    ("密着", "Pressed close"),
    ("またがり", "Straddling"),
    ("掴まり", "Holding on"),
    // What is done.
    ("パイズリ", "Breast job"),
    ("Wフェラ", "Double blowjob"),
    ("フェラ", "Blowjob"),
    ("イラマチオ", "Deep throat"),
    ("クンニ", "Cunnilingus"),
    ("手マン", "Fingering"),
    ("オナニー", "Masturbation"),
    ("オナホ", "Onahole"),
    ("両手フェラ", "Two-handed blowjob"),
    ("片手フェラ", "One-handed blowjob"),
    ("両手コキ", "Two-handed handjob"),
    ("片手コキ", "One-handed handjob"),
    ("手コキ", "Handjob"),
    ("ノーハンド", "No hands"),
    ("亀頭", "Glans"),
    ("咥え", "with mouth"),
    ("口内", "In mouth"),
    ("舐め", "Licking"),
    ("いじり", "Teasing"),
    ("いたずら", "Mischief"),
    ("覗き", "Peeping"),
    ("互い", "Each other"),
    ("弄り", "Touching"),
    ("具合わせ", "Rubbing together"),
    ("揉まれ", "Fondled"),
    ("触り", "Touched"),
    ("反応", "Reaction"),
    ("キス", "Kiss"),
    ("嫌がり", "Dislikes it"),
    ("股間", "Crotch"),
    // How one goes.
    ("絶頂前", "Before climax"),
    ("絶頂", "Climax"),
    ("同時", "Together"),
    ("外出し", "Outside finish"),
    ("中出し", "Finish inside"),
    ("汁垂れ", "Dripping"),
    ("抜く", "Withdraw"),
    ("ループ", "Loop"),
    ("開始", "Start"),
    ("事後", "After"),
    ("のむ", "Swallow"),
    ("はく", "Spit out"),
    ("弱", "Weak"),
    ("強", "Strong"),
    ("両手", "Both hands"),
    ("片手", "One hand"),
    ("胸", "Breasts"),
    ("尻", "Buttocks"),
    ("玉", "Balls"),
    ("竿", "Shaft"),
    ("先", "Tip"),
    ("机", "Desk"),
    ("壁", "Wall"),
    ("角", "Corner"),
    ("中", "Inside"),
    ("前", "Front"),
    ("後", "Rear"),
    ("男", "Male"),
    ("女", "Female"),
];

/// A name of the game's lists in English: the words it is built from are
/// translated and what is left (numbers, letters, the `+` and `&` the
/// names join parts with) is kept, with full width forms made plain. A
/// name with a word that is not known stays as the game has it.
pub fn english(name: &str) -> String {
    english_with(&[], name)
}

/// As [`english`], with words that are looked for first.
pub(crate) fn english_with(words: &[(&str, &str)], name: &str) -> String {
    let plain: String = name
        .chars()
        .map(|c| match c {
            '\u{FF01}'..='\u{FF5E}' => char::from_u32(c as u32 - 0xFEE0).unwrap_or(c),
            '\u{3000}' => ' ',
            c => c,
        })
        .collect();
    let mut out = String::new();
    let mut rest = plain.trim();
    // The last thing written was a translated word.
    let mut after_word = false;
    while !rest.is_empty() {
        if let Some((word, english)) = words.iter().chain(WORDS).find(|(w, _)| rest.starts_with(w)) {
            after_word = true;
            if !out.is_empty() && !out.ends_with(' ') {
                out.push(' ');
            }
            // Only the first word keeps its capital.
            if out.is_empty() {
                out.push_str(english);
            } else {
                out.push_str(&english.to_lowercase());
            }
            rest = &rest[word.len()..];
            continue;
        }
        let c = rest.chars().next().unwrap_or(' ');
        if !c.is_ascii() {
            return name.to_owned();
        }
        if (c.is_ascii_alphanumeric() || c == '+' || c == '&') && after_word && !out.ends_with(' ') {
            out.push(' ');
        }
        after_word = false;
        out.push(c);
        rest = &rest[c.len_utf8()..];
    }
    let out = out.split_whitespace().collect::<Vec<_>>().join(" ");
    if out.is_empty() {
        name.to_owned()
    } else {
        out
    }
}

/// The pose the game's character maker starts every character in: the
/// first of its poses (`cus_pose` in `custom/customscenelist.unity3d`).
pub const MAKER_POSE: (&str, &str, &str) = ("custom/custompose.unity3d", "custom_pose", "Stand_D_00");

/// The maker's pose as the first entry of Character: Basic, before the
/// game's own T pose. CharaStudio does not list it; Renkatsu does, as the
/// default pose.
pub fn maker_pose(source: Source) -> Entry {
    Entry {
        group: 0,
        category: 0,
        number: -1,
        original: "基本".to_owned(),
        name: "Default pose".to_owned(),
        bundle: MAKER_POSE.0.to_owned(),
        controller: MAKER_POSE.1.to_owned(),
        state: MAKER_POSE.2.to_owned(),
        override_bundle: String::new(),
        override_controller: String::new(),
        timing: None,
        source,
        h: false,
    }
}

/// How long an animation is and whether it loops, from its clips. One that
/// cannot be read counts as one without length.
pub fn timing_of(game: &Game, entry: &Entry, parameters: &crate::motion::Parameters) -> Timing {
    crate::motion::load(
        game,
        &entry.bundle,
        &entry.controller,
        &entry.state,
        entry.over(),
        parameters,
    )
    .map(|m| Timing {
        seconds: m.duration(),
        loops: m.loops(),
    })
    .unwrap_or(Timing {
        seconds: 0.0,
        loops: false,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn both_shapes_of_animation_sheet_are_told_from_the_other_lists() {
        // CharaStudio's own and the H scenes', whose rows run two
        // columns longer.
        assert_eq!(animation_sheet("Anime_00_07_22"), Some(6));
        assert_eq!(animation_sheet("HAnime_00_01_00"), Some(8));
        assert_eq!(animation_sheet("hanime_00_01_00"), Some(8));
        // The sheets that come beside them, and the other lists a mod
        // brings, name no animations.
        assert_eq!(animation_sheet("AnimeGroup_00"), None);
        assert_eq!(animation_sheet("AnimeCategory_00_07"), None);
        assert_eq!(animation_sheet("ItemList_00_00"), None);
        // Three numbers, no more and no fewer.
        assert_eq!(animation_sheet("Anime_00_07"), None);
        assert_eq!(animation_sheet("Anime_00_07_22_01"), None);
    }

    #[test]
    fn names_are_translated_by_their_words() {
        assert_eq!(english("歩く1"), "Walk 1");
        assert_eq!(english("立ち １２"), "Stand 12");
        assert_eq!(english("女 格闘A"), "Female martial arts A");
        assert_eq!(english("お茶を飲む待機"), "Drink tea, wait");
        assert_eq!(english("歩く・走る"), "Walk and run");
        assert_eq!(english("ポーズ"), "Pose");
        // The H scenes' names: their own words, and the `+` and `&` that
        // join parts, full width or not.
        assert_eq!(english("H愛撫"), "H foreplay");
        assert_eq!(english("女H挿入"), "Female H insertion");
        assert_eq!(english("椅子パイズリ+咥え"), "Chair breast job + with mouth");
        assert_eq!(english("先舐め＋竿舐め"), "Tip licking + shaft licking");
        assert_eq!(english("女 バック＆フェラ"), "Female from behind & blowjob");
        assert_eq!(english("同時絶頂弱ループ"), "Together climax weak loop");
        assert_eq!(english("挿入前待機"), "Before insertion wait");
        // A longer word wins: 寝位 is not 寝 and a stray 位.
        assert_eq!(english("机寝位"), "Desk lying position");
        // A word that is not known leaves the name alone.
        assert_eq!(english("謎の踊り2"), "謎の踊り2");
        assert_eq!(english("Idle"), "Idle");
        assert_eq!(english("EC"), "EC");
    }

    fn library() -> Library {
        let sheets = vec![
            (
                "AnimeGroup_00".to_owned(),
                sheet(&[&["id", "name"], &["0", "キャラ"], &["7", "スタジオ"]]),
            ),
            (
                "AnimeCategory_00_00".to_owned(),
                sheet(&[&["id", "name"], &["3", "歩く・走る"], &["4", "立ち"]]),
            ),
            // A category sheet of a group no sheet names is ignored.
            (
                "AnimeCategory_00_05".to_owned(),
                sheet(&[&["id", "name"], &["9", "椅子"]]),
            ),
            (
                "Anime_00_00_03".to_owned(),
                sheet(&[
                    &[],
                    &["no", "group", "category", "name", "bundle", "file", "clip"],
                    &[
                        "0",
                        "0",
                        "3",
                        "歩く1",
                        "studio/anime/00.unity3d",
                        "walk_run",
                        "f_aruki_00",
                    ],
                    &[
                        "1",
                        "0",
                        "3",
                        "走る1",
                        "studio/anime/00.unity3d",
                        "walk_run",
                        "f_hasiru_00",
                    ],
                    &["x", "0", "3", "broken"],
                    &["2", "0", "3", "歩く2", "studio/anime/77.unity3d", "walk_run", "missing"],
                ]),
            ),
            (
                "Anime_00_00_04".to_owned(),
                sheet(&[
                    &[],
                    &[],
                    &["0", "0", "4", "立ち1", "studio/anime/00.unity3d", "tachi", "f_tachi_00"],
                ]),
            ),
        ];
        let mut library = Library::default();
        library.add_bundle(Some("00"), &sheets, &Source::Game, &|b| b == "studio/anime/00.unity3d");
        library
    }

    /// The H scenes' sheets carry a second bundle and file before the
    /// clip, so the state is column 8, and the game reads them after its
    /// own sheets: a row of theirs under numbers already taken wins.
    #[test]
    fn the_h_scenes_sheets_have_their_own_columns_and_come_last() {
        let header = &[
            "no", "group", "category", "name", "bundle", "file", "bundle", "file", "clip",
        ];
        let sheets = vec![
            ("AnimeGroup_00".to_owned(), sheet(&[&["id", "name"], &["1", "H愛撫"]])),
            (
                "AnimeCategory_00_01".to_owned(),
                sheet(&[&["id", "name"], &["100", "立ち"]]),
            ),
            // Read first, although its name sorts later.
            (
                "Anime_00_01_100".to_owned(),
                sheet(&[
                    &[],
                    &["no", "group", "category", "name", "bundle", "file", "clip"],
                    &[
                        "0",
                        "1",
                        "100",
                        "歩く1",
                        "studio/anime/00.unity3d",
                        "walk_run",
                        "f_aruki_00",
                    ],
                ]),
            ),
            (
                "HAnime_00_01_100".to_owned(),
                sheet(&[
                    &[],
                    header,
                    &[
                        "0",
                        "1",
                        "100",
                        "待機",
                        "h/anim/female/00_00_00.unity3d",
                        "kha_f_base",
                        "h/anim/female/00_00_00.unity3d",
                        "kha_f_00",
                        "Idle",
                    ],
                    // Its bundle is not installed.
                    &[
                        "1",
                        "1",
                        "100",
                        "胸触り",
                        "h/anim/female/99.unity3d",
                        "kha_f_base",
                        "",
                        "",
                        "M_Idle",
                    ],
                ]),
            ),
        ];
        let mut library = Library::default();
        library.add_bundle(Some("00"), &sheets, &Source::Game, &|b| b != "h/anim/female/99.unity3d");
        assert_eq!(library.entries.len(), 1);
        let pose = &library.entries[0];
        assert_eq!(pose.original, "待機");
        assert_eq!(pose.bundle, "h/anim/female/00_00_00.unity3d");
        assert_eq!(pose.controller, "kha_f_base");
        // Column 8, not the second bundle in 6.
        assert_eq!(pose.state, "Idle");
        // Columns 6 and 7 name the controller whose clips replace the
        // base's. A whole category of the H scenes shares one base
        // controller and one state name, so this is the only thing that
        // tells its animations apart.
        assert_eq!(pose.override_bundle, "h/anim/female/00_00_00.unity3d");
        assert_eq!(pose.override_controller, "kha_f_00");
        assert_eq!(pose.over(), Some(("h/anim/female/00_00_00.unity3d", "kha_f_00")));
        // The groups and categories are the game's own, shared with Studio.
        assert_eq!(library.category_name(1, 100), "H foreplay: Stand");
    }

    #[test]
    fn a_mans_part_plays_on_the_mans_base() {
        let bundle = "h/anim/male/01_00_00.unity3d";
        let row = [
            "1",
            "1",
            "100",
            "待機",
            bundle,
            "khh_f_base",
            bundle,
            "khh_m_49",
            "Idle",
        ];
        let sheets = vec![("HAnime_00_01_100".to_owned(), sheet(&[&[], &[], &row]))];
        let mut library = Library::default();
        library.add_bundle(Some("00"), &sheets, &Source::Game, &|_| true);
        assert_eq!(library.entries[0].controller, "khh_m_base");
    }

    #[test]
    fn charastudios_own_sheets_name_no_second_controller() {
        let library = library();
        let pose = &library.entries[0];
        assert_eq!(pose.state, "f_aruki_00");
        assert_eq!(pose.over(), None, "column 6 is the clip, not a bundle");
    }

    #[test]
    fn a_mod_adds_a_group_of_its_own() {
        let mut library = library();
        // The files of a mod: any sheet of groups counts, and the
        // animations may be clips of the game played under a new name.
        let sheets = vec![
            ("AnimeGroup_MASCULINE".to_owned(), sheet(&[&[], &["6549", "MASCULINE"]])),
            (
                "AnimeCategory_00_6549".to_owned(),
                sheet(&[&[], &["65490", "Masculine"]]),
            ),
            (
                "Anime_00_6549_65490".to_owned(),
                sheet(&[
                    &[],
                    &[],
                    &[
                        "0",
                        "6549",
                        "65490",
                        "Masculine 01",
                        "custom/custompose.unity3d",
                        "custom_pose",
                        "Mstand_00",
                    ],
                    &["1", "0", "4", "立ち9", "studio/anime/00.unity3d", "tachi", "extra"],
                ]),
            ),
        ];
        library.add_bundle(None, &sheets, &Source::Mod("Masculine".into()), &|_| true);
        let own = library.find(6549, 65490, 0).unwrap();
        assert_eq!((own.name.as_str(), own.state.as_str()), ("Masculine 01", "Mstand_00"));
        assert_eq!(library.category_name(6549, 65490), "MASCULINE: Masculine");
        // An entry with the numbers of one of the game's categories joins it.
        assert_eq!(library.find(0, 4, 1).unwrap().name, "Stand 9");
        library.entries.sort_by_key(|p| (p.group, p.category, p.number));
        assert_eq!(
            library.groups(),
            [(0, "Character".to_owned(), 4), (6549, "MASCULINE".to_owned(), 1)]
        );
        assert_eq!(
            library.find(6549, 65490, 0).unwrap().source,
            Source::Mod("Masculine".into())
        );
        // The tree for browsing goes by names.
        assert_eq!(
            library.tree(),
            [
                Branch {
                    name: "Character".into(),
                    count: 4,
                    categories: vec![("Walk and run".into(), 2), ("Stand".into(), 2)],
                },
                Branch {
                    name: "MASCULINE".into(),
                    count: 1,
                    categories: vec![("Masculine".into(), 1)],
                },
            ]
        );
        // A bundle's own sheet of groups must carry the bundle's name.
        let mut strict = Library::default();
        strict.add_bundle(Some("00"), &sheets, &Source::Game, &|_| true);
        assert!(strict.groups.is_empty());
    }

    #[test]
    fn the_list_is_read_from_the_sheets() {
        let library = library();
        let names: Vec<&str> = library.entries.iter().map(|p| p.name.as_str()).collect();
        assert_eq!(names, ["Walk 1", "Run 1", "Stand 1"]);
        let walk = library.find(0, 3, 0).unwrap();
        assert_eq!(
            (walk.bundle.as_str(), walk.controller.as_str(), walk.state.as_str()),
            ("studio/anime/00.unity3d", "walk_run", "f_aruki_00")
        );
        assert_eq!(walk.original, "歩く1");
        assert_eq!(
            library.categories(),
            [
                Category {
                    group: 0,
                    category: 3,
                    name: "Character: Walk and run".into(),
                    count: 2
                },
                Category {
                    group: 0,
                    category: 4,
                    name: "Character: Stand".into(),
                    count: 1
                },
            ]
        );
        assert_eq!(library.category_name(0, 9), "Character: Category 9");
    }

    #[test]
    fn a_later_bundle_replaces_an_entry() {
        let mut library = library();
        let sheets = vec![(
            "Anime_01_00_03".to_owned(),
            sheet(&[
                &[],
                &[],
                &[
                    "1",
                    "0",
                    "3",
                    "走る2",
                    "studio/anime/00.unity3d",
                    "walk_run",
                    "f_hasiru_new",
                ],
            ]),
        )];
        library.add_bundle(Some("01"), &sheets, &Source::Game, &|_| true);
        assert_eq!(library.entries.len(), 3);
        assert_eq!(library.find(0, 3, 1).unwrap().state, "f_hasiru_new");
    }

    #[test]
    fn categories_of_the_same_name_are_one_whatever_their_numbers() {
        // Two packs: one adds to the game's group 0 under a new category
        // number but an existing name, the other brings a group of its own.
        let mut library = library();
        let sheets = vec![
            ("AnimeGroup_x".to_owned(), sheet(&[&[], &["900", "character"]])),
            (
                "AnimeCategory_00_900".to_owned(),
                sheet(&[&[], &["1", " STAND "], &["2", "Dance"]]),
            ),
            (
                "Anime_00_900_1".to_owned(),
                sheet(&[&[], &[], &["0", "900", "1", "Lean", "pack/a.unity3d", "c", "lean"]]),
            ),
            (
                "Anime_00_900_2".to_owned(),
                sheet(&[&[], &[], &["0", "900", "2", "Spin", "pack/a.unity3d", "c", "spin"]]),
            ),
        ];
        library.add_bundle(None, &sheets, &Source::Package("dance-pack".into()), &|_| true);
        assert_eq!(
            library.tree(),
            [Branch {
                name: "Character".into(),
                count: 5,
                categories: vec![("Walk and run".into(), 2), ("Stand".into(), 2), ("Dance".into(), 1)],
            }]
        );
        assert_eq!(library.find(900, 1, 0).unwrap().source.label(), "dance-pack");
    }

    fn al_position(name: &str, mode: i32, kind: i32, studio_id: i32, male: bool) -> rk_vfs::animation_loader::Position {
        rk_vfs::animation_loader::Position {
            mode,
            controller_male: if male { format!("{name}_m") } else { String::new() },
            controller_female: format!("{name}_f"),
            donor: 0,
            path_male: if male {
                format!("anim_imports/{name}/male.unity3d")
            } else {
                String::new()
            },
            path_female: format!("anim_imports/{name}/female.unity3d"),
            name: name.to_owned(),
            studio_id,
            kind_houshi: kind,
            guid: "pack".to_owned(),
        }
    }

    #[test]
    fn animation_loader_positions_list_as_its_studio_groups() {
        let pack = Source::Mod("Pack".into());
        let positions: Vec<(Source, rk_vfs::animation_loader::Position)> = [
            al_position("Standing massage", 1, 0, 1, true),
            al_position("Kneeling", 1, 1, 2, true),
            al_position("Wall", 2, 0, 1, true),
            // Only the H scenes list it, and another takes its number.
            al_position("Free", 2, 0, -1, true),
            al_position("Clash", 2, 0, 1, true),
            // No clips for the mode, and a missing bundle.
            al_position("Lesbian", 5, 0, 3, false),
            al_position("Gone", 2, 0, 9, true),
        ]
        .into_iter()
        .map(|p| (pack.clone(), p))
        .collect();
        let mut library = Library::default();
        library.add_animation_loader(&positions, &|b| !b.contains("Gone"), &|_, _| None);
        library.entries.sort_by_key(|p| (p.group, p.category, p.number));
        let groups: Vec<(i32, String, usize)> = library.groups();
        assert_eq!(
            groups,
            [
                (999, "AL M houshi".to_owned(), 30 + 60),
                (1000, "AL F houshi".to_owned(), 30 + 60),
                (1001, "AL M sonyu".to_owned(), 3 * 156),
                (1002, "AL F sonyu".to_owned(), 3 * 156),
            ]
        );
        // The category is the Studio id, named by the position.
        assert_eq!(library.category_label(1000, 1), "Standing massage");
        assert_eq!(library.category_label(1000, 2), "Kneeling");
        let her = library.find(1000, 1, 0).unwrap();
        assert_eq!(
            (her.state.as_str(), her.controller.as_str(), her.bundle.as_str(), her.h),
            (
                "L_Idle",
                "Standing massage_f",
                "anim_imports/Standing massage/female.unity3d",
                true
            )
        );
        assert_eq!(library.find(999, 1, 29).unwrap().state, "S_WLoop2");
        assert_eq!(library.find(999, 1, 29).unwrap().controller, "Standing massage_m");
        // The mouth's own list.
        assert_eq!(library.find(1000, 2, 0).unwrap().state, "L_Drink");
        // Free H's own and the clash get numbers of their own after.
        assert_eq!(library.category_label(1002, 1), "Wall");
        assert_eq!(library.category_label(1002, 100_000), "Free");
        assert_eq!(library.category_label(1002, 100_001), "Clash");
        assert_eq!(library.find(1002, 100_000, 155).unwrap().state, "S_A_WS_IN_Start");
        assert_eq!(library.find(1002, 1, 0).unwrap().source, pack);
    }

    /// A donor's row and base controller, as `Donors::base` reads them.
    fn al_base(sex: u8) -> AlBase {
        let (s, over) = if sex == 0 { ("m", "khh_m_17") } else { ("f", "khh_f_17") };
        let clips = |names: &[&str]| names.iter().map(|n| (*n).to_owned()).collect::<Vec<String>>();
        AlBase {
            bundle: format!("h/anim/{s}/01_00_00.unity3d"),
            controller: format!("khh_{s}_base"),
            over: (format!("h/anim/{s}/01_00_00.unity3d"), over.to_owned()),
            states: vec![
                ("Idle".to_owned(), clips(&["S_Idle", "M_Idle", "L_Idle", "SM_Idle"])),
                (
                    "WLoop".to_owned(),
                    clips(&["S_WLoop1", "M_WLoop1", "L_WLoop1", "S_WLoop2", "M_WLoop2", "L_WLoop2"]),
                ),
                // The mouth's alone: no clip of the hand's list.
                ("IN_Loop".to_owned(), clips(&["S_IN_Loop", "M_IN_Loop", "L_IN_Loop"])),
                (
                    "M_OUT_Start".to_owned(),
                    clips(&["S_OUT_Start", "M_OUT_Start", "L_OUT_Start"]),
                ),
                // Another state of the same clips.
                ("Again".to_owned(), clips(&["M_OUT_Start"])),
            ],
        }
    }

    #[test]
    fn animation_loader_positions_list_as_the_h_scenes_play_them() {
        let p = al_position("Standing massage", 1, 0, 1, true);
        let positions = vec![(Source::Mod("Pack".into()), p.clone())];
        let base = |_: &rk_vfs::animation_loader::Position, sex: u8| Some(al_base(sex));
        let mut library = Library::default();
        library.add_animation_loader(&positions, &|_| true, &base);
        library.h_states = al_h_states(positions.iter().map(|(_, p)| p), &base);
        library.entries.sort_by_key(|p| (p.group, p.category, p.number));
        // The thirty clips stay, and the base's states that play any of
        // them come after: not the mouth's.
        let hers: Vec<&Entry> = library.entries.iter().filter(|e| e.group == 1000).collect();
        assert_eq!(hers.len(), 30 + 4);
        assert!(hers[..30].iter().all(|e| !e.blended() && e.override_bundle.is_empty()));
        let states: Vec<&str> = hers[30..].iter().map(|e| e.state.as_str()).collect();
        assert_eq!(states, ["Idle", "WLoop", "M_OUT_Start", "Again"]);
        let her = library.find(1000, 1, AL_BLENDED + 1).unwrap();
        assert!(her.blended() && her.h);
        assert_eq!(
            (her.name.as_str(), her.bundle.as_str(), her.controller.as_str()),
            ("WLoop", "h/anim/f/01_00_00.unity3d", "khh_f_base")
        );
        // The donor's override below the position's own controller.
        assert_eq!(
            crate::motion::layers(her.over()),
            [
                ("h/anim/f/01_00_00.unity3d", "khh_f_17"),
                ("anim_imports/Standing massage/female.unity3d", "Standing massage_f")
            ]
        );
        // Its half is the position's, as for its clips.
        let female = crate::dan_look::added_key(&p.path_female, &p.controller_female);
        let male = crate::dan_look::added_key(&p.path_male, &p.controller_male);
        assert_eq!(her.position_controller(), female);
        assert_eq!(library.find(1000, 1, 0).unwrap().position_controller(), female);
        // A clip is under the first state that plays it, and a state
        // under itself.
        assert_eq!(library.h_state(&female, "L_WLoop2"), "WLoop");
        assert_eq!(library.h_state(&female, "M_OUT_Start"), "M_OUT_Start");
        assert_eq!(library.h_state(&female, "WLoop"), "WLoop");
        // The halves pair state by state as the H scenes play them, and
        // clip by clip among the clips; only the first are whole positions.
        let text = |name: &str| match name {
            "AnimationInfo_01" => {
                let mut cells = vec![""; 60];
                (cells[1], cells[15], cells[27]) = ("0", "khh_m_00", "khh_f_00");
                cells.join("\t")
            }
            _ => String::new(),
        };
        let halves = crate::dan_look::Halves::from_tables(text, [(1, male.as_str(), female.as_str(), 0)]);
        let at = |group: i32, number: i32| {
            library
                .entries
                .iter()
                .position(|e| (e.group, e.number) == (group, number))
                .unwrap()
        };
        assert_eq!(
            library.partners_of(&halves, at(1000, AL_BLENDED + 2)),
            [at(999, AL_BLENDED + 2)]
        );
        let clip = library
            .entries
            .iter()
            .position(|e| e.group == 1000 && e.state == "M_OUT_Start" && !e.blended());
        let his = library.partners_of(&halves, clip.unwrap());
        let his = his.first().map(|&i| &library.entries[i]);
        assert!(his.is_some_and(|e| e.group == 999 && !e.blended() && e.state == "M_OUT_Start"));
        let pairs = library.positions(&halves);
        assert_eq!(pairs.len(), 4);
        assert!(pairs
            .iter()
            .all(|p| p.len() == 2 && p.iter().all(|&i| library.entries[i].blended())));
        // A position whose donor the game lacks has its clips alone.
        let mut bare = Library::default();
        bare.add_animation_loader(&positions, &|_| true, &|_, _| None);
        assert_eq!(bare.entries.len(), 60);
        assert!(bare.positions(&halves).is_empty());
        // The groups of her halves, by name.
        assert!(is_female_group("AL F houshi") && is_female_group("Female Service"));
        assert!(!is_female_group("AL M houshi") && !is_female_group("Male Service"));
    }

    /// With the game and KPlug: his half of a deepthroat stands at the
    /// height of the body it plays for, between the small, middle and
    /// large clips (`khh_m_87`, the hips of `S_`, `M_` and `L_WLoop`).
    #[test]
    fn an_added_position_plays_at_the_height_of_her_body() {
        use crate::motion::{Parameters, Skeleton};
        use crate::scene::{Scene, Trs};
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let library = Library::read(&game);
        let Some(his) = library.entries.iter().find(|e| {
            e.group == 999
                && e.blended()
                && e.state == "WLoop"
                && e.override_bundle.ends_with("anim_imports/kplug/male/01_65.unity3d")
                && e.override_controller.ends_with("khh_m_87")
        }) else {
            eprintln!("skipped: KPlug is not installed");
            return;
        };
        assert_eq!(library.category_label(his.group, his.category), "Deepthroat");
        let mut scene = Scene::default();
        let top = scene.add_node("anim", None, Trs::default());
        let root = scene.add_node("cf_j_root", Some(top), Trs::default());
        let height = scene.add_node("cf_n_height", Some(root), Trs::default());
        let hips = scene.add_node("cf_j_hips", Some(height), Trs::default());
        let skeleton = Skeleton::of(&scene, top);
        let mut hips_at = |body: f32| {
            let parameters = Parameters {
                height: body,
                ..Library::TIMING_BODY
            };
            let motion = crate::motion::load(&game, &his.bundle, &his.controller, &his.state, his.over(), &parameters)
                .unwrap_or_else(|e| panic!("{his:?}: {e:#}"));
            motion.bind(&skeleton).apply(&mut scene, 0.0);
            scene.nodes[hips].local.pos.y
        };
        let [small, between, middle, large] = [0.0, 0.25, 0.5, 1.0].map(&mut hips_at);
        // He stands higher for a taller body, some centimetres a step.
        assert!((0.89..0.93).contains(&small), "{small}");
        assert!((0.94..0.98).contains(&middle), "{middle}");
        assert!((0.99..1.04).contains(&large), "{large}");
        assert!(middle - small > 0.03 && large - middle > 0.03);
        assert!((between - (small + middle) / 2.0).abs() < 1e-3, "{between}");
        // The one clip CharaStudio lists is the same for every body.
        let clip = library
            .entries
            .iter()
            .find(|e| e.group == 999 && e.category == his.category && e.state == "M_WLoop1")
            .expect("the clip");
        let mut clip_at = |body: f32| {
            let motion = crate::motion::load(
                &game,
                &clip.bundle,
                &clip.controller,
                &clip.state,
                clip.over(),
                &Parameters::of(&[body]),
            )
            .unwrap();
            motion.bind(&skeleton).apply(&mut scene, 0.0);
            scene.nodes[hips].local.pos.y
        };
        assert_eq!(clip_at(0.0), clip_at(1.0));
    }

    #[test]
    fn the_installed_animation_loader_positions_list_and_play() {
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let library = Library::read(&game);
        let Some(her) = library.entries.iter().find(|e| {
            e.group == 1000
                && library.category_label(e.group, e.category) == "Standing Penis Massage"
                && e.state == "M_WLoop1"
        }) else {
            eprintln!("skipped: KPlug is not installed");
            return;
        };
        let feet = library
            .entries
            .iter()
            .filter(|e| e.group == 1000 && e.number == 0)
            .filter(|e| library.category_label(e.group, e.category).contains("Footjob"))
            .count();
        assert!(feet >= 3, "{feet} footjob positions");
        let his = library
            .entries
            .iter()
            .find(|e| e.group == 999 && e.category == her.category && e.state == her.state)
            .expect("his half");
        for half in [her, his] {
            let motion = crate::motion::load(
                &game,
                &half.bundle,
                &half.controller,
                &half.state,
                None,
                &Library::TIMING_BODY,
            )
            .unwrap_or_else(|e| panic!("{half:?}: {e:#}"));
            assert!(motion.duration() > 0.1 && motion.loops(), "{half:?}");
        }
        // Only what its controller has is listed: this one comes in one size.
        let states = |controller: &str| -> Vec<&str> {
            let own = library.entries.iter().filter(|e| e.controller == controller);
            own.map(|e| e.state.as_str()).collect()
        };
        let single = states("khe_m_05_00");
        assert!(
            single.is_empty() || single.contains(&"WLoop") && !single.contains(&"L_Idle"),
            "{single:?}"
        );
        // Positions only the H scenes list, Omega's.
        let free = library
            .entries
            .iter()
            .filter(|e| e.group == 1002 && e.category >= 100_000)
            .count();
        eprintln!("{free} animations of positions without a Studio id");
        // The halves pair by the game's data, AnimationLoader's and the H
        // scenes' own.
        let halves = crate::dan_look::Halves::read(&game);
        let at = |e: &Entry| library.entries.iter().position(|x| x == e).unwrap();
        assert_eq!(library.partners_of(&halves, at(her)), [at(his)]);
        let (mut female, mut paired) = (0, 0);
        for (i, e) in library.entries.iter().enumerate().filter(|(_, e)| e.h) {
            if halves.of(&e.position_controller()).is_some_and(|h| h.female) {
                female += 1;
                paired += usize::from(!library.partners_of(&halves, i).is_empty());
            }
        }
        eprintln!("{paired} of {female} female H halves have their partner");
        let mut sizes: std::collections::BTreeMap<usize, usize> = std::collections::BTreeMap::new();
        for parts in library.positions(&halves) {
            *sizes.entry(parts.len()).or_default() += 1;
        }
        eprintln!("positions, state by state, by how many take part: {sizes:?}");
        assert!(
            sizes.contains_key(&3),
            "two females with a male, two males with a female"
        );
        assert!(paired * 10 >= female * 9, "{paired} of {female}");
    }

    #[test]
    fn animation_loader_positions_play_under_their_donors_states() {
        use crate::better_penetration::Mode;
        let Ok(game) = Game::open_user(&[]) else {
            return;
        };
        let library = Library::read(&game);
        let named = |group: i32, name: &str| {
            library
                .entries
                .iter()
                .find(|e| e.group == group && library.category_label(e.group, e.category) == name)
        };
        let Some(her) = named(1000, "Standing Penis Massage") else {
            eprintln!("skipped: KPlug is not installed");
            return;
        };
        // Her clips play under the states of her donor's base controller.
        let c = &*her.position_controller();
        assert!(c.contains('|') && library.is_added_position(c));
        assert_eq!(library.h_state(c, "M_WLoop1"), "WLoop");
        assert_eq!(library.h_state(c, "S_SLoop2"), "SLoop");
        assert_eq!(library.h_state(c, "L_OUT_Start"), "M_OUT_Start");
        assert_eq!(library.h_state(c, "L_OUT_A"), "OUT_A");
        assert_eq!(library.h_state("khh_f_00", "M_WLoop1"), "M_WLoop1", "not an added one");
        // So the donor's sounds and breaths find their rows.
        let halves = crate::dan_look::Halves::read(&game);
        let half = halves.of(c).expect("her half");
        let list = crate::sound_cues::CueList::read(&game, &half.sounds);
        assert!(
            list.of_state(library.h_state(c, "M_WLoop1")).next().is_some(),
            "{}",
            half.sounds
        );
        let patterns = crate::breath::Patterns::read(&game, 1);
        assert!(patterns.of_state(library.h_state(c, "M_WLoop1")).is_some());
        // A footjob's donor has no look-at file: the game never aims it.
        let aims = crate::dan_look::Aims::read(&game);
        let feet: Vec<&Entry> = library
            .entries
            .iter()
            .filter(|e| e.group == 999 && e.number == 0)
            .filter(|e| library.category_label(e.group, e.category).contains("Footjob"))
            .collect();
        assert!(!feet.is_empty());
        for e in feet {
            let key = e.position_controller();
            let state = library.h_state(&key, "M_WLoop1");
            assert_eq!(aims.aim(&key, state), Some(None), "{e:?}");
        }
        // A deepthroat's donor aims into her mouth in its loops, and one
        // whose controller another mod's position also names keeps its own.
        for name in ["Deepthroat", "Forced Deepthroat", "Forced Deepthroat Sitting"] {
            let him = named(999, name).expect("KPlug's deepthroats");
            let key = him.position_controller();
            for (clip, mode) in [
                ("M_WLoop1", Some(Mode::Oral)),
                ("L_IN_Loop", Some(Mode::Oral)),
                ("M_Idle", None),
            ] {
                let state = library.h_state(&key, clip);
                assert_eq!(aims.aim(&key, state), Some(mode), "{name}: {clip} as {state}");
            }
            let her = library
                .entries
                .iter()
                .position(|e| e.group == 1000 && library.category_label(e.group, e.category) == name)
                .unwrap();
            let his = library.partners_of(&halves, her);
            let his = his.first().map(|&i| &library.entries[i]);
            assert_eq!(his.map(|e| e.bundle.as_str()), Some(him.bundle.as_str()), "{name}");
        }
    }

    #[test]
    fn the_halves_of_a_position_are_paired_by_the_games_data() {
        let row = |id: &str, male: &str, female: &str| {
            let mut cells = vec![""; 60];
            cells[1] = id;
            cells[15] = male;
            cells[27] = female;
            cells.join("\t")
        };
        let text = |name: &str| match name {
            "AnimationInfo_02" => [row("0", "khs_m_00", "khs_f_00"), row("1", "khs_m_01", "khs_f_01")].join("\r\n"),
            "AnimationInfo_01" => row("0", "khh_m_00", "khh_f_00"),
            _ => String::new(),
        };
        let p = al_position("Standing massage", 1, 0, 1, true);
        let (male, female) = (
            crate::dan_look::added_key(&p.path_male, &p.controller_male),
            crate::dan_look::added_key(&p.path_female, &p.controller_female),
        );
        let halves = crate::dan_look::Halves::from_tables(text, [(1, male.as_str(), female.as_str(), 0)]);
        let h_entry = |group: i32, over: &str, state: &str, name: &str| Entry {
            group,
            category: 0,
            number: 0,
            original: name.to_owned(),
            name: name.to_owned(),
            bundle: "h/anim.unity3d".to_owned(),
            controller: if group % 2 == 0 { "khs_f_base" } else { "khs_m_base" }.to_owned(),
            state: state.to_owned(),
            override_bundle: "h/over.unity3d".to_owned(),
            override_controller: over.to_owned(),
            timing: None,
            source: Source::Game,
            h: true,
        };
        let mut library = Library {
            entries: vec![
                h_entry(2, "khs_f_00", "WLoop", "Insertion"),
                // Named the same, in the same state, but another position.
                h_entry(3, "khs_m_01", "WLoop", "Insertion"),
                h_entry(3, "khs_m_00", "SLoop", "Strong"),
                h_entry(3, "khs_m_00", "WLoop", "Weak"),
            ],
            ..Default::default()
        };
        assert_eq!(
            library.partners_of(&halves, 0),
            [3],
            "by the controllers, not the names"
        );
        assert_eq!(library.partners_of(&halves, 3), [0]);
        assert!(
            library.partners_of(&halves, 2).is_empty(),
            "she has no strong loop here"
        );
        assert_eq!(library.positions(&halves), [[0, 3]]);
        let pairing = halves.pairing("KHS_F_00").unwrap();
        assert!(pairing.female && pairing.others.len() == 1 && pairing.others[0].controller == "khs_m_00");
        assert!(pairing.pairs_with(&halves.pairing("khs_m_00").unwrap()));
        assert!(!pairing.pairs_with(&halves.pairing("khs_m_01").unwrap()));
        assert!(!pairing.pairs_with(&pairing));
        // AnimationLoader's halves pair by the controllers of one position.
        let start = library.entries.len();
        let positions = vec![(Source::Game, al_position("Standing massage", 1, 0, 1, true))];
        library.add_animation_loader(&positions, &|_| true, &|_, _| None);
        let her = (start..library.entries.len())
            .find(|&i| library.entries[i].group == 1000 && library.entries[i].state == "M_WLoop1")
            .unwrap();
        let his = library.partners_of(&halves, her)[0];
        assert_eq!(
            (library.entries[his].group, library.entries[his].state.as_str()),
            (999, "M_WLoop1")
        );
        // Not an H animation: no partner.
        library.entries[0].h = false;
        assert!(library.partners_of(&halves, 0).is_empty());
    }
}
