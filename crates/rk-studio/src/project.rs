// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A project on disk: a folder that owns everything its scenes use, so that
//! it can be moved, copied or handed to someone else as it stands.
//!
//! ```text
//! My project/
//!   My project.rkproj  the project's name, its scene and its characters
//!   Characters/*.png   the cards the project owns, copied in on import
//!   Scenes/*.rkscene   scenes, as TOML the scene model writes; older
//!                      projects' `.toml` scenes open and move to
//!                      `.rkscene` when they are saved
//!   Mods/*.zipmod      the mods those cards need, copied from the game
//!   Mods/*.stp         the same for AiComi cards
//!   Animations/        the animations the project owns, copied in on
//!                      import as Renkatsu animation files (`.rkanim`),
//!                      in folders the user makes
//!   Maps/              the maps the project owns, each in a folder of its
//!                      own with its bundles, picture and sidecar
//!                      (`maps.rs`), copied in on import
//!   Poses/ Items/ Renders/   kept for the features that fill them
//! ```
//!
//! `Animations` holds what CharaStudio calls anime: clips that play on a
//! character, some of which hold one pose. `Poses` is kept for poses made
//! by hand with FK and IK. Renkatsu 0.1.4 kept links to animations in
//! `Poses` as `.rkpose` files; a project that still has them gets them
//! moved to `Animations` when it is opened.
//!
//! The project file is TOML named after the project, made safe for the
//! file system, and the folders are the ones the Content browser shows.
//!
//! Everything is readable text or the files as they came. Scenes name
//! their characters by a path relative to the project folder, with forward
//! slashes, never by an absolute path.

use crate::scene::{Content, Scene};
use anyhow::{bail, Context, Result};
use serde::{Deserialize, Serialize};
use std::path::{Path, PathBuf};

/// The version of the project and scene files this build writes.
/// 2: post-processing effects are objects of the scene. 3: the character
/// light is CharaStudio's, fixed in the scene with two angles.
pub const FORMAT: u32 = 4;

/// The extension of the project file.
pub const EXTENSION: &str = "rkproj";
pub const CHARACTERS: &str = "Characters";
/// Outfit files (the game's `UserData/coordinate`).
pub const OUTFITS: &str = "Outfits";
pub const ANIMATIONS: &str = "Animations";
/// Where Renkatsu 0.1.4 kept its links to animations, and where poses
/// made by hand go.
pub const POSES: &str = "Poses";
pub const SCENES: &str = "Scenes";
/// Sound files the scene's sound rows play (`crate::scene_sound`).
pub const SOUNDS: &str = crate::scene_sound::SOUNDS;
/// The story's scripts.
pub const STORY: &str = "Story";
/// One file for each time of day (`crate::daytimes`).
pub const DAYTIMES: &str = "Times of Day";
/// The project's own Python files, which the story can import.
pub const SCRIPTS: &str = "Scripts";
/// The extension of a scene file.
pub const SCENE_EXTENSION: &str = "rkscene";
/// The extension scenes had before they had one of their own.
const OLD_SCENE_EXTENSION: &str = "toml";
pub(crate) const MODS: &str = "Mods";
/// The extension of a link to an animation as Renkatsu 0.1.4 saved it.
pub const OLD_LINK: &str = "rkpose";
/// Folders every project has, as the Content browser shows them: the ones
/// in use and the ones kept for later.
pub const FOLDERS: [&str; 12] = [
    CHARACTERS,
    OUTFITS,
    ANIMATIONS,
    POSES,
    crate::maps::MAPS,
    SOUNDS,
    "Items",
    SCENES,
    STORY,
    SCRIPTS,
    "Renders",
    MODS,
];

fn is_project_file(path: &Path) -> bool {
    path.is_file() && path.extension().is_some_and(|e| e.eq_ignore_ascii_case(EXTENSION))
}

/// Where a file is that the project names, or none for one that is not in
/// it: an absolute path, one with `..`, or a link that leads out.
pub(crate) fn file_inside(root: &Path, file: &str) -> Option<PathBuf> {
    use std::path::Component::{CurDir, Normal};
    let path = root.join(file);
    let steps = Path::new(file).components().all(|c| matches!(c, Normal(_) | CurDir));
    let real = (path.canonicalize(), root.canonicalize());
    let leaves = matches!(real, (Ok(path), Ok(root)) if !path.starts_with(&root));
    (steps && !leaves).then_some(path)
}

/// The project files in a folder, by name.
fn project_files(root: &Path) -> Vec<PathBuf> {
    let mut files: Vec<PathBuf> = std::fs::read_dir(root)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| e.path())
        .filter(|p| is_project_file(p))
        .collect();
    files.sort_by(|a, b| by_name(a, b));
    files
}

fn yes() -> bool {
    true
}

/// A character the project owns: its card and the name it goes by here,
/// which need not be the name inside the card.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Character {
    /// The card, relative to the project folder.
    pub file: String,
    pub name: String,
}

/// What the project file holds.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct ProjectFile {
    pub format: u32,
    pub name: String,
    /// The scene that opens with the project, relative to its folder.
    pub scene: String,
    /// Ask before an import copies zipmods into the project.
    #[serde(default = "yes")]
    pub ask_before_copying_mods: bool,
    /// The picture the user gave the project, relative to its folder.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub icon: Option<String>,
    /// The project's cover, relative to its folder.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cover: Option<String>,
    /// The picture of the scene as it was last saved, relative to the
    /// project folder. The editor writes it; it may be deleted.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub thumbnail: Option<String>,
    #[serde(default)]
    pub characters: Vec<Character>,
    /// How the project plays as a game: its project settings.
    #[serde(default)]
    pub game: GameSettings,
}

/// How a project plays as a game, set in the Project Settings window.
/// What the game's own settings menu changes is the player's, kept in
/// the save folder.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct GameSettings {
    /// The game's version, as its players see it.
    pub version: String,
    /// The name of the folder the game's saves go in; set once, as saves
    /// stay where it points.
    pub save_folder: String,
    /// The scene the game starts in, relative to the project; empty for
    /// the scene open when the project was made.
    pub start_scene: String,
    /// The window's size in pixels, and whether it starts full screen.
    pub window: [u32; 2],
    pub fullscreen: bool,
    /// How fast text shows, in characters a second; 0 shows it whole.
    pub text_speed: u32,
    /// The starting volumes of music, sounds and voices, in percent.
    pub volumes: [u32; 3],
    /// The look of the built-in screens (`rk_script::gui::THEMES`), and
    /// their accent colour.
    pub theme: String,
    pub accent: String,
    /// How things to pick are marked (`rk_script::gui::MARKS`).
    pub marks: String,
    /// When things to pick and characters are outlined
    /// (`rk_script::pick::HIGHLIGHTS`).
    pub highlights: [String; 2],
    /// How that looks (`rk_script::gui::HIGHLIGHT_LOOKS`), and what shows of
    /// it behind other things (`rk_script::gui::BEHIND`).
    pub highlight_look: String,
    pub highlight_behind: String,
    /// How places on a map look (`rk_script::gui::PLACES`).
    pub places: String,
    /// How large they are, in percent.
    pub place_size: u32,
    /// The time and the buttons on the game's screen: whether the time is
    /// there, and how large they are, in percent.
    pub hud_clock: bool,
    pub hud_size: u32,
    /// Seconds from one time of day to the next, where the story does not
    /// say.
    pub daytime_fade: f32,
}

impl Default for GameSettings {
    fn default() -> GameSettings {
        GameSettings {
            version: "1.0".to_owned(),
            save_folder: String::new(),
            start_scene: String::new(),
            window: [1920, 1080],
            fullscreen: false,
            text_speed: 40,
            volumes: [80, 80, 100],
            theme: rk_script::gui::THEMES[0].to_owned(),
            accent: rk_script::gui::ACCENT.to_owned(),
            marks: rk_script::gui::MARKS[0].to_owned(),
            highlights: rk_script::gui::HIGHLIGHTS.map(str::to_owned),
            highlight_look: rk_script::gui::HIGHLIGHT_LOOKS[0].to_owned(),
            highlight_behind: rk_script::gui::BEHIND[0].to_owned(),
            places: rk_script::gui::PLACES[0].to_owned(),
            place_size: 100,
            hud_clock: true,
            hud_size: 100,
            daytime_fade: 1.5,
        }
    }
}

impl ProjectFile {
    /// Reads a project file's text, unless a newer Renkatsu wrote it.
    pub fn read(text: &str) -> Result<ProjectFile> {
        let file: ProjectFile = toml::from_str(text)?;
        if file.format > FORMAT {
            bail!("it was saved by a newer Renkatsu (format {})", file.format);
        }
        Ok(file)
    }
}

/// A folder name made from a project's name: its letters and digits,
/// lower case, words joined by dashes.
pub fn folder_name(name: &str) -> String {
    let words: Vec<String> = name
        .split(|c: char| !c.is_alphanumeric())
        .filter(|w| !w.is_empty())
        .map(str::to_lowercase)
        .collect();
    if words.is_empty() {
        "game".to_owned()
    } else {
        words.join("-")
    }
}

/// What a scene file holds: the format's version, then the scene.
#[derive(Serialize, Deserialize)]
struct SceneFile {
    format: u32,
    #[serde(flatten)]
    scene: Scene,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Project {
    /// The project folder.
    pub root: PathBuf,
    pub file: ProjectFile,
}

/// A name as a file or folder name: without the characters file systems
/// refuse, and never empty.
pub fn file_name(name: &str) -> String {
    let clean: String = name
        .chars()
        .map(|c| match c {
            '/' | '\\' | ':' | '*' | '?' | '"' | '<' | '>' | '|' => '_',
            c if c.is_control() => '_',
            c => c,
        })
        .collect();
    let clean = clean.trim().trim_end_matches('.').to_owned();
    if clean.is_empty() {
        "Untitled".to_owned()
    } else {
        clean
    }
}

/// A path below the project folder as scenes and the project file write it.
fn relative(folder: &str, file: &str) -> String {
    format!("{folder}/{file}")
}

/// Orders names as a file manager does: without regard to case.
fn by_name(a: &Path, b: &Path) -> std::cmp::Ordering {
    let key = |p: &Path| p.file_name().map(|n| n.to_string_lossy().to_lowercase());
    key(a).cmp(&key(b))
}

/// Whether a file name is a card's or an outfit's: a game's picture, or a
/// character of Renkatsu's own.
pub fn named_as_card(path: &Path) -> bool {
    let own = rk_chara::import::renkatsu::EXTENSION;
    path.extension()
        .is_some_and(|e| e.eq_ignore_ascii_case("png") || e.eq_ignore_ascii_case(own))
}

fn is_card(path: &Path) -> bool {
    path.is_file() && named_as_card(path)
}

/// Copies a folder with everything below it.
fn copy_folder(from: &Path, to: &Path) -> Result<()> {
    std::fs::create_dir_all(to).with_context(|| format!("creating {}", to.display()))?;
    for entry in std::fs::read_dir(from).with_context(|| format!("reading {}", from.display()))? {
        let entry = entry?;
        let target = to.join(entry.file_name());
        if entry.file_type()?.is_dir() {
            copy_folder(&entry.path(), &target)?;
        } else {
            std::fs::copy(entry.path(), &target).with_context(|| format!("copying {}", entry.path().display()))?;
        }
    }
    Ok(())
}

/// Whether a folder can take a new project: it is not there yet, or empty.
pub fn is_free(folder: &Path) -> bool {
    match std::fs::read_dir(folder) {
        Ok(mut entries) => entries.next().is_none(),
        Err(_) => !folder.exists(),
    }
}

/// A folder below `home` that can take a new project: `base`, or `base`
/// with the first free number after it.
pub fn free_folder(home: &Path, base: &str) -> PathBuf {
    let first = home.join(base);
    if is_free(&first) {
        return first;
    }
    (2..)
        .map(|n| home.join(format!("{base} {n}")))
        .find(|p| is_free(p))
        .expect("some number is free")
}

/// The environment variable that names another folder for new projects,
/// for tests and scripted runs that must leave the documents folder alone.
pub const HOME_VARIABLE: &str = "RENKATSU_PROJECTS";

/// Where a project keeps its icon: beside the project file.
pub const ICON: &str = "Icon.png";
/// Where it keeps its cover.
pub const COVER: &str = "Cover.png";
/// Where the editor keeps the picture of the last saved scene: in a folder
/// of its own, apart from the user's renders.
pub const THUMBNAIL: &str = ".renkatsu/thumbnail.png";
/// The size of that picture, in pixels.
pub const THUMBNAIL_SIZE: [u32; 2] = [1280, 720];

/// A picture the user chooses for a project.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Picture {
    /// Small and square, beside the project's name.
    Icon,
    /// Wide, in lists of projects.
    Cover,
}

impl Picture {
    fn file(self) -> &'static str {
        match self {
            Picture::Icon => ICON,
            Picture::Cover => COVER,
        }
    }

    /// The most pixels it has along a side.
    fn most(self) -> u32 {
        match self {
            Picture::Icon => 512,
            Picture::Cover => 1280,
        }
    }
}

/// What the project selector shows of a project without opening it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Summary {
    pub name: String,
    /// The user's icon, when the project has one that is still there.
    pub icon: Option<PathBuf>,
    pub cover: Option<PathBuf>,
    /// The picture of the last saved scene, when there is one.
    pub thumbnail: Option<PathBuf>,
    pub scenes: usize,
    pub characters: usize,
}

/// Reads the summary of the project in a folder: its project file and the
/// names in two of its folders. `None` when the folder holds no project.
pub fn summary(root: &Path) -> Option<Summary> {
    let file = project_files(root).into_iter().next()?;
    let read = std::fs::read_to_string(&file)
        .ok()
        .and_then(|text| toml::from_str::<ProjectFile>(&text).ok());
    let picture = |relative: Option<&String>| relative.map(|r| root.join(r)).filter(|p| p.is_file());
    let scenes = std::fs::read_dir(root.join(SCENES))
        .into_iter()
        .flatten()
        .flatten()
        .filter(|e| is_scene_file(&e.path()))
        .count();
    Some(Summary {
        name: match &read {
            Some(f) => f.name.clone(),
            None => file.file_stem().unwrap_or_default().to_string_lossy().into_owned(),
        },
        icon: picture(read.as_ref().and_then(|f| f.icon.as_ref())),
        cover: picture(read.as_ref().and_then(|f| f.cover.as_ref())),
        thumbnail: picture(read.as_ref().and_then(|f| f.thumbnail.as_ref())),
        scenes,
        characters: cards_in(root).len(),
    })
}

/// A scene as the home page shows it.
#[derive(Debug, Clone, PartialEq)]
pub struct SceneSummary {
    /// Its file, relative to the project.
    pub file: String,
    pub name: String,
    /// When it was last saved, in seconds since 1970.
    pub saved: u64,
    pub characters: usize,
    /// Seconds its Timeline lasts, when it has one.
    pub length: Option<f32>,
    pub map: Option<String>,
    pub picture: Option<PathBuf>,
    pub place: ScenePlace,
}

/// What a scene is to the game.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ScenePlace {
    /// It cannot be read, or a card or the map it names is gone.
    Broken,
    /// The game starts in it.
    First,
    /// A story shows it.
    Told,
    Loose,
}

/// The `count` scenes of a project that were saved last, the latest first.
pub fn last_scenes(root: &Path, count: usize) -> Vec<SceneSummary> {
    let Some(file) = project_files(root).into_iter().next() else {
        return Vec::new();
    };
    let Some(file) = std::fs::read_to_string(file).ok().and_then(|t| toml::from_str(&t).ok()) else {
        return Vec::new();
    };
    let mut project = Project {
        root: root.to_owned(),
        file,
    };
    project.settle_game();
    last_scenes_of(&project, count)
}

/// The scenes a template's files make, as [`last_scenes`] tells them.
pub fn template_scenes(folder: &Path, count: usize) -> Vec<SceneSummary> {
    let mut project = Project::none();
    project.root = folder.to_owned();
    let first = project.scenes().into_iter().next();
    project.file.game.start_scene = first.unwrap_or_default();
    let mut scenes = last_scenes_of(&project, count);
    for scene in &mut scenes {
        scene.saved = 0;
    }
    scenes
}

fn last_scenes_of(project: &Project, count: usize) -> Vec<SceneSummary> {
    let root = &project.root;
    let saved_at = |rel: &str| {
        let time = std::fs::metadata(root.join(rel)).ok()?.modified().ok()?;
        Some(time.duration_since(std::time::UNIX_EPOCH).ok()?.as_secs())
    };
    let mut scenes: Vec<_> = project
        .scenes()
        .into_iter()
        .filter_map(|rel| Some((saved_at(&rel)?, rel)))
        .collect();
    scenes.sort_by_key(|(saved, _)| std::cmp::Reverse(*saved));
    scenes.truncate(count);
    let told = crate::story::scenes_told(project);
    scenes
        .into_iter()
        .map(|(saved, rel)| {
            let own = root.join(scene_picture(&rel));
            // Projects from before scenes had their own picture have the
            // project's, taken as the scene was saved.
            let last = project.file.thumbnail.as_ref();
            let last = last.filter(|t| rel == project.file.scene && saved_at(t) >= Some(saved));
            let mut summary = SceneSummary {
                name: Project::scene_name(&rel).to_owned(),
                saved,
                characters: 0,
                length: crate::sequence::length_of(&root.join(&rel)),
                map: None,
                picture: [Some(own), last.map(|t| root.join(t))]
                    .into_iter()
                    .flatten()
                    .find(|p| p.is_file()),
                place: ScenePlace::Broken,
                file: rel,
            };
            let text = std::fs::read_to_string(root.join(&summary.file)).unwrap_or_default();
            let Ok(SceneFile { scene, .. }) = toml::from_str(&text) else {
                return summary;
            };
            let cards = scene.objects().iter().filter_map(|o| match &o.content {
                Content::Character { card, .. } => Some(card.as_path()),
                _ => None,
            });
            let map = scene.map_file();
            summary.characters = cards.clone().count();
            summary.map = map.and_then(|m| Some(m.file_stem()?.to_string_lossy().into_owned()));
            if cards.chain(map).all(|p| project.resolve(p).exists()) {
                summary.place = if summary.file == project.file.game.start_scene {
                    ScenePlace::First
                } else if told.contains(&crate::story::scene_name(&summary.file)) {
                    ScenePlace::Told
                } else {
                    ScenePlace::Loose
                };
            }
            summary
        })
        .collect()
}

/// Where the picture of a scene is kept, relative to the project.
fn scene_picture(rel: &str) -> PathBuf {
    let below = Path::new(rel).strip_prefix(SCENES).unwrap_or(Path::new(rel));
    Path::new(".renkatsu/scenes").join(below).with_extension("png")
}

/// Gives a project that is not open an icon or a cover, or takes it away.
pub fn set_picture_in(root: &Path, which: Picture, source: Option<&Path>) -> Result<()> {
    let (mut project, _, _) = Project::open(root)?;
    project.set_picture(which, source)
}

/// The cards in a project folder's characters folder and the folders the
/// user made in it, by file name.
pub fn cards_in(root: &Path) -> Vec<PathBuf> {
    let mut cards = Vec::new();
    files_below(&root.join(CHARACTERS), &mut cards);
    cards.retain(|p| is_card(p));
    cards.sort_by(|a, b| by_name(a, b));
    cards
}

/// Whether a path names a scene file, of this build or an older one.
pub fn is_scene_file(path: &Path) -> bool {
    path.extension()
        .is_some_and(|x| x.eq_ignore_ascii_case(SCENE_EXTENSION) || x.eq_ignore_ascii_case(OLD_SCENE_EXTENSION))
}

/// Every file below a folder, at any depth.
pub fn files_below(dir: &Path, out: &mut Vec<PathBuf>) {
    for entry in std::fs::read_dir(dir).into_iter().flatten().flatten() {
        let path = entry.path();
        if path.is_dir() {
            files_below(&path, out);
        } else {
            out.push(path);
        }
    }
}

/// A path as scenes and the project file write it: relative to the
/// project folder, with forward slashes. `None` for a path outside it.
pub fn relative_to(root: &Path, path: &Path) -> Option<String> {
    let rest = path.strip_prefix(root).ok()?;
    Some(rest.to_string_lossy().replace('\\', "/"))
}

/// Where new projects go unless the user says otherwise: `Renkatsu` in the
/// user's documents folder.
pub fn home() -> Option<PathBuf> {
    if let Some(dir) = std::env::var_os(HOME_VARIABLE).filter(|d| !d.is_empty()) {
        return Some(PathBuf::from(dir));
    }
    let documents = if cfg!(windows) {
        PathBuf::from(std::env::var_os("USERPROFILE")?).join("Documents")
    } else {
        let home = PathBuf::from(std::env::var_os("HOME")?);
        let config = match std::env::var_os("XDG_CONFIG_HOME") {
            Some(dir) if !dir.is_empty() => PathBuf::from(dir),
            _ => home.join(".config"),
        };
        std::fs::read_to_string(config.join("user-dirs.dirs"))
            .ok()
            .and_then(|text| documents_of(&text, &home))
            .unwrap_or_else(|| home.join("Documents"))
    };
    Some(documents.join("Renkatsu"))
}

/// The documents folder named by the desktop's `user-dirs.dirs` file.
fn documents_of(text: &str, home: &Path) -> Option<PathBuf> {
    let value = text
        .lines()
        .find_map(|l| l.trim().strip_prefix("XDG_DOCUMENTS_DIR="))?
        .trim()
        .trim_matches('"');
    let path = match value.strip_prefix("$HOME") {
        Some(rest) => home.join(rest.trim_start_matches('/')),
        None => PathBuf::from(value),
    };
    // The desktop writes the home folder itself when there is none.
    (path.is_absolute() && path != home).then_some(path)
}

impl Project {
    /// No project: what the editor holds while the project selector shows.
    /// It has no folder, and nothing reads or writes it.
    pub fn none() -> Project {
        Project {
            root: PathBuf::new(),
            file: ProjectFile {
                format: FORMAT,
                name: String::new(),
                scene: String::new(),
                ask_before_copying_mods: true,
                icon: None,
                cover: None,
                thumbnail: None,
                characters: Vec::new(),
                game: GameSettings::default(),
            },
        }
    }

    /// Whether this is the stand-in for no project.
    pub fn is_none(&self) -> bool {
        self.root.as_os_str().is_empty()
    }

    /// Makes a new project in `root`, which must be free, with its folders
    /// and its project file. The scene is written by the first save.
    pub fn create(root: &Path, name: &str) -> Result<Project> {
        if !is_free(root) {
            bail!("{} already holds files", root.display());
        }
        for folder in FOLDERS {
            let dir = root.join(folder);
            std::fs::create_dir_all(&dir).with_context(|| format!("creating {}", dir.display()))?;
        }
        let project = Project {
            root: root.to_owned(),
            file: ProjectFile {
                format: FORMAT,
                name: name.to_owned(),
                scene: String::new(),
                ask_before_copying_mods: true,
                icon: None,
                cover: None,
                thumbnail: None,
                characters: Vec::new(),
                game: GameSettings {
                    save_folder: folder_name(name),
                    ..GameSettings::default()
                },
            },
        };
        project.save()?;
        Ok(project)
    }

    /// Whether a folder holds a project.
    pub fn exists(root: &Path) -> bool {
        !project_files(root).is_empty()
    }

    /// The project file: the project's name, safe for the file system, with
    /// the `.rkproj` extension.
    pub fn path(&self) -> PathBuf {
        self.root.join(format!("{}.{EXTENSION}", file_name(&self.file.name)))
    }

    /// Opens a project from its project file, or from the folder that holds
    /// one, with its scene. A project whose scene file is gone opens with a
    /// new scene; the second value says so.
    pub fn open(path: &Path) -> Result<(Project, Scene, Option<String>)> {
        let (root, file) = if is_project_file(path) {
            (path.parent().unwrap_or(path), path.to_owned())
        } else {
            let file = project_files(path)
                .into_iter()
                .next()
                .with_context(|| format!("{} holds no .{EXTENSION} project file", path.display()))?;
            (path, file)
        };
        let text = std::fs::read_to_string(&file).with_context(|| format!("reading {}", file.display()))?;
        let file = ProjectFile::read(&text).with_context(|| format!("reading {}", file.display()))?;
        let mut project = Project {
            root: root.to_owned(),
            file,
        };
        project.settle_game();
        project.adopt_old_links();
        let (scene, note) = match project.load_scene() {
            Ok(scene) => (scene, None),
            Err(e) => {
                // The next save writes the scene file, so the one that
                // could not be read is kept beside it first.
                let kept = project.keep_unreadable_scene();
                let note = match kept {
                    Some(kept) => format!(
                        "The project opens with a new scene: {e:#}. The old scene file is kept as {}",
                        kept.display()
                    ),
                    None => format!("The project opens with a new scene: {e:#}"),
                };
                (Scene::new(), Some(note))
            }
        };
        Ok((project, scene, note))
    }

    /// Moves the links to animations that Renkatsu 0.1.4 kept in `Poses`
    /// to `Animations`, where they are listed now. A link whose name is
    /// taken there stays where it is.
    fn adopt_old_links(&self) {
        let from = self.root.join(POSES);
        let links: Vec<PathBuf> = std::fs::read_dir(&from)
            .into_iter()
            .flatten()
            .flatten()
            .map(|e| e.path())
            .filter(|p| p.is_file() && p.extension().is_some_and(|x| x.eq_ignore_ascii_case(OLD_LINK)))
            .filter(|p| !crate::poses::is_pose_file(p))
            .collect();
        if links.is_empty() {
            return;
        }
        let to = self.root.join(ANIMATIONS);
        if std::fs::create_dir_all(&to).is_err() {
            return;
        }
        for link in links {
            let target = to.join(link.file_name().unwrap_or_default());
            if !target.exists() {
                let _ = std::fs::rename(&link, &target);
            }
        }
    }

    /// Follows files of the project that moved: `to` gives the new path
    /// of a file, relative to the project, or `None` for one that stays.
    /// The project file and every scene on disk are brought in line, and
    /// written when they changed.
    pub fn retarget(&mut self, to: &dyn Fn(&str) -> Option<String>) -> Result<()> {
        let mut changed = false;
        for character in &mut self.file.characters {
            if let Some(new) = to(&character.file) {
                character.file = new;
                changed = true;
            }
        }
        if let Some(new) = to(&self.file.scene) {
            self.file.scene = new;
            changed = true;
        }
        if let Some(new) = to(&self.file.game.start_scene) {
            self.file.game.start_scene = new;
            changed = true;
        }
        if let Some(new) = self.file.icon.as_deref().and_then(to) {
            self.file.icon = Some(new);
            changed = true;
        }
        if let Some(new) = self.file.cover.as_deref().and_then(to) {
            self.file.cover = Some(new);
            changed = true;
        }
        let mut daytimes = Vec::new();
        files_below(&self.root.join(DAYTIMES), &mut daytimes);
        for path in daytimes {
            if !crate::daytimes::is_file(&path) {
                continue;
            }
            let Ok(mut changes) = crate::daytimes::read(&path) else {
                continue;
            };
            if changes.retarget(to) {
                crate::daytimes::write(&path, &changes)?;
            }
        }
        self.change_scenes(&mut |scene| scene.retarget(to))?;
        if changed {
            self.save()?;
        }
        Ok(())
    }

    /// Changes the scenes on the disk, and writes those for which `change`
    /// says that it did. Gives how many.
    pub fn change_scenes(&self, change: &mut dyn FnMut(&mut Scene) -> bool) -> Result<usize> {
        let mut changed = 0;
        let mut scenes = Vec::new();
        files_below(&self.root.join(SCENES), &mut scenes);
        for path in scenes {
            if !is_scene_file(&path) {
                continue;
            }
            let Ok(text) = std::fs::read_to_string(&path) else {
                continue;
            };
            let Ok(mut file) = toml::from_str::<SceneFile>(&text) else {
                continue;
            };
            // Its cards, in the sequence beside it, name animations too.
            let beside = path.with_extension(crate::sequence::EXTENSION);
            let sequence = crate::sequence::Sequence::read(&beside).ok();
            if let Some(sequence) = &sequence {
                file.scene.sequence = sequence.clone();
            }
            if change(&mut file.scene) {
                changed += 1;
                std::fs::write(&path, toml::to_string(&file)?)
                    .with_context(|| format!("writing {}", path.display()))?;
                if sequence.is_some_and(|s| s != file.scene.sequence) {
                    file.scene.sequence.write(&beside)?;
                }
            }
        }
        Ok(changed)
    }

    /// Forgets the names of cards that are gone from the project.
    pub fn forget_missing_cards(&mut self) -> bool {
        let before = self.file.characters.len();
        let root = self.root.clone();
        self.file.characters.retain(|c| root.join(&c.file).is_file());
        self.file.characters.len() != before
    }

    /// Lists a card of the project under a name, or changes the name it
    /// is listed under.
    pub fn name_card(&mut self, file: &str, name: &str) {
        match self.file.characters.iter_mut().find(|c| c.file == file) {
            Some(character) => character.name = name.to_owned(),
            None => self.file.characters.push(Character {
                file: file.to_owned(),
                name: name.to_owned(),
            }),
        }
    }

    /// Copies the scene file that could not be read to a free name
    /// beside it (`<scene>.unreadable`, then numbered), so saving the new
    /// scene loses nothing. Returns where it went.
    fn keep_unreadable_scene(&self) -> Option<PathBuf> {
        if self.file.scene.is_empty() {
            return None;
        }
        let path = self.root.join(&self.file.scene);
        if !path.is_file() {
            return None;
        }
        let name = path.file_name()?.to_string_lossy().into_owned();
        let kept = (0..1000)
            .map(|n| match n {
                0 => path.with_file_name(format!("{name}.unreadable")),
                n => path.with_file_name(format!("{name}.unreadable{n}")),
            })
            .find(|p| !p.exists())?;
        std::fs::copy(&path, &kept).ok()?;
        Some(kept)
    }

    fn load_scene(&self) -> Result<Scene> {
        if self.file.scene.is_empty() {
            bail!("the project names no scene");
        }
        self.read_scene_at(&self.file.scene)
    }

    /// Reads one of the project's scene files, named relative to it.
    pub fn read_scene_at(&self, relative: &str) -> Result<Scene> {
        let path = self.root.join(relative);
        let text = std::fs::read_to_string(&path).with_context(|| format!("reading {}", path.display()))?;
        let mut file: SceneFile = toml::from_str(&text).with_context(|| format!("reading {}", path.display()))?;
        // A newer Renkatsu's scene would lose what this one cannot read.
        if file.format > FORMAT {
            bail!(
                "{} was made by a newer Renkatsu (scene format {}, this one reads up to {FORMAT})",
                path.display(),
                file.format
            );
        }
        // A scene from before effects were objects had the four the
        // renderer always drew.
        if file.format < 2 {
            file.scene.add_first_effects();
        }
        // Effects kept under their map move into the Effects folder.
        if file.format < 4 {
            file.scene.gather_effects();
        }
        // Older character lights followed the camera at an angle of their
        // own; they become CharaStudio's.
        if file.format < 3 {
            file.scene.reset_chara_lights();
        }
        // Its sequence, beside it, when it has one.
        let sequence = path.with_extension(crate::sequence::EXTENSION);
        if sequence.is_file() {
            file.scene.sequence = crate::sequence::Sequence::read(&sequence)?;
        }
        // What each character plays is cards; a scene from before them
        // gives each one card over the whole scene.
        file.scene.adopt_animations();
        Ok(file.scene)
    }

    /// The project's scene files, relative to its folder, at any depth of
    /// `Scenes`, in name order. The scene it opens with is among them even
    /// when it lies elsewhere.
    pub fn scenes(&self) -> Vec<String> {
        let mut paths = Vec::new();
        files_below(&self.root.join(SCENES), &mut paths);
        let mut found: Vec<String> = paths
            .iter()
            .filter(|p| is_scene_file(p))
            .filter_map(|p| relative_to(&self.root, p))
            .collect();
        if !self.file.scene.is_empty() && !found.contains(&self.file.scene) {
            found.push(self.file.scene.clone());
        }
        found.sort_by_key(|f| (crate::content::natural(Project::scene_name(f)), f.clone()));
        found
    }

    /// The map a scene file shows, read without its sequence.
    pub fn scene_map_at(&self, relative: &str) -> Option<PathBuf> {
        let text = std::fs::read_to_string(self.root.join(relative)).ok()?;
        let file: SceneFile = toml::from_str(&text).ok()?;
        file.scene.map_file().map(Path::to_owned)
    }

    /// The flags a gateway can arrive at in a scene file.
    pub fn arrivals_at(&self, relative: &str) -> Vec<String> {
        std::fs::read_to_string(self.root.join(relative))
            .ok()
            .and_then(|text| toml::from_str::<SceneFile>(&text).ok())
            .map(|file| file.scene.arrivals())
            .unwrap_or_default()
    }

    /// Fills the game settings a project made before them lacks: the save
    /// folder from its name, and the scene it starts in. They are written
    /// with the project's next save.
    fn settle_game(&mut self) {
        let game = &mut self.file.game;
        if game.save_folder.is_empty() {
            game.save_folder = folder_name(&self.file.name);
        }
        if game.start_scene.is_empty() {
            game.start_scene = self.file.scene.clone();
        }
    }

    /// The name a scene goes by: its file's name without the extension.
    pub fn scene_name(relative: &str) -> &str {
        let leaf = relative.rsplit('/').next().unwrap_or(relative);
        leaf.rsplit_once('.').map_or(leaf, |(stem, _)| stem)
    }

    /// The name of the scene the project has open, or `fallback` while it
    /// has no file yet.
    pub fn open_scene_name<'a>(&'a self, fallback: &'a str) -> &'a str {
        if self.file.scene.is_empty() {
            fallback
        } else {
            Project::scene_name(&self.file.scene)
        }
    }

    /// Reads one of the project's scenes and makes it the one the project
    /// opens with, which the project file remembers.
    pub fn open_scene(&mut self, relative: &str) -> Result<Scene> {
        let scene = self.read_scene_at(relative)?;
        self.file.scene = relative.to_owned();
        self.settle_game();
        self.save()?;
        Ok(scene)
    }

    /// Makes a new scene with the key light under a free name in
    /// `Scenes`, writes it, and makes it the one the project opens with.
    pub fn new_scene(&mut self, name: &str) -> Result<Scene> {
        let rel = self.create_scene(SCENES, name)?;
        self.open_scene(&rel)
    }

    /// Writes a new scene with the key light under a free name in
    /// `folder`, which is `Scenes` or a folder below it, and returns its
    /// path. The open scene stays the open one.
    pub fn create_scene(&self, folder: &str, name: &str) -> Result<String> {
        self.create_scene_with(folder, name, Scene::new())
    }

    /// As `create_scene`, with what `scene` holds.
    pub fn create_scene_with(&self, folder: &str, name: &str, mut scene: Scene) -> Result<String> {
        let inside = folder == SCENES || folder.starts_with(&format!("{SCENES}/"));
        if !inside || folder.split('/').any(|p| p.is_empty() || p == "." || p == "..") {
            bail!("{folder} is not a folder of scenes");
        }
        let dir = self.root.join(folder);
        std::fs::create_dir_all(&dir).with_context(|| format!("creating {}", dir.display()))?;
        let leaf = crate::content::free_name(&dir, &file_name(name), Some(SCENE_EXTENSION));
        scene.name = Project::scene_name(&leaf).to_owned();
        self.write_scene(&dir.join(&leaf), &scene)?;
        Ok(relative(folder, &leaf))
    }

    /// Writes the project file, and makes sure every folder is there. A
    /// project file left under another name, by a rename or a copy, goes.
    pub fn save(&self) -> Result<()> {
        if self.is_none() {
            bail!("no project is open");
        }
        for folder in FOLDERS {
            let dir = self.root.join(folder);
            std::fs::create_dir_all(&dir).with_context(|| format!("creating {}", dir.display()))?;
        }
        let path = self.path();
        std::fs::write(&path, toml::to_string(&self.file)?).with_context(|| format!("writing {}", path.display()))?;
        for old in project_files(&self.root) {
            if old.file_name() != path.file_name() {
                std::fs::remove_file(&old).with_context(|| format!("removing {}", old.display()))?;
            }
        }
        Ok(())
    }

    /// The folder of the Content browser's folder `name`.
    pub fn folder(&self, name: &str) -> PathBuf {
        self.root.join(name)
    }

    /// Writes the scene to its file, named after the scene the first time,
    /// and the project file with it. A scene still in an older `.toml`
    /// file moves to a `.rkscene` of the same name, unless one is there.
    pub fn save_scene(&mut self, scene: &Scene) -> Result<()> {
        if self.file.scene.is_empty() {
            self.file.scene = relative(SCENES, &format!("{}.{SCENE_EXTENSION}", file_name(&scene.name)));
        }
        let mut old = None;
        let before = self.file.scene.clone();
        let current = Path::new(&self.file.scene);
        if current
            .extension()
            .is_some_and(|x| x.eq_ignore_ascii_case(OLD_SCENE_EXTENSION))
        {
            let moved = current.with_extension(SCENE_EXTENSION);
            if !self.root.join(&moved).exists() {
                old = Some(self.root.join(current));
                self.file.scene = moved.to_string_lossy().replace('\\', "/");
            }
        }
        if self.file.game.start_scene == before {
            self.file.game.start_scene = self.file.scene.clone();
        }
        self.settle_game();
        let path = self.root.join(&self.file.scene);
        if let Some(dir) = path.parent() {
            std::fs::create_dir_all(dir)?;
        }
        self.write_scene(&path, scene)?;
        if let Some(old) = old {
            std::fs::remove_file(&old).with_context(|| format!("removing {}", old.display()))?;
        }
        self.save()
    }

    /// Writes a scene to a file, and its sequence beside it.
    pub(crate) fn write_scene(&self, path: &Path, scene: &Scene) -> Result<()> {
        let written = scene.for_file();
        let kept = written.sequence.clone();
        let text = toml::to_string(&SceneFile {
            format: FORMAT,
            scene: written,
        })?;
        std::fs::write(path, text).with_context(|| format!("writing {}", path.display()))?;
        // The sequence beside it; a scene with no keys or cards of its
        // own keeps none.
        let sequence = path.with_extension(crate::sequence::EXTENSION);
        if !kept.tracks.is_empty() {
            kept.write(&sequence)?;
        } else if sequence.is_file() {
            std::fs::remove_file(&sequence).with_context(|| format!("removing {}", sequence.display()))?;
        }
        Ok(())
    }

    /// Copies the whole project to another folder, which must be free, and
    /// returns the copy under its new name. Scenes refer to their
    /// characters relative to the project, so they need no change.
    pub fn copy_to(&self, root: &Path, name: &str) -> Result<Project> {
        if !is_free(root) {
            bail!("{} already holds files", root.display());
        }
        if root.starts_with(&self.root) {
            bail!("a project cannot be saved inside itself");
        }
        copy_folder(&self.root, root)?;
        let copy = Project {
            root: root.to_owned(),
            file: ProjectFile {
                name: name.to_owned(),
                ..self.file.clone()
            },
        };
        copy.save()?;
        Ok(copy)
    }

    /// The picture that stands for the project while it opens: its cover,
    /// else that of the open scene, else that of the scene saved last.
    pub fn picture(&self) -> Option<PathBuf> {
        let scene = Some(&self.file.scene).filter(|s| !s.is_empty());
        [
            self.file.cover.as_ref().map(PathBuf::from),
            scene.map(|s| scene_picture(s)),
            self.file.thumbnail.as_ref().map(PathBuf::from),
        ]
        .into_iter()
        .flatten()
        .map(|rel| self.root.join(rel))
        .find(|p| p.is_file())
    }

    /// Makes a picture the project's icon or cover: a PNG of it, no larger
    /// than it is shown, goes beside the project file, which names it.
    /// `None` takes the picture away, with its file.
    pub fn set_picture(&mut self, which: Picture, source: Option<&Path>) -> Result<()> {
        let named = match source {
            Some(source) => {
                let mut picture =
                    image::open(source).with_context(|| format!("{} is not a picture", source.display()))?;
                let most = which.most();
                if picture.width().max(picture.height()) > most {
                    picture = picture.resize(most, most, image::imageops::FilterType::Triangle);
                }
                let target = self.root.join(which.file());
                picture
                    .save(&target)
                    .with_context(|| format!("writing {}", target.display()))?;
                Some(which.file().to_owned())
            }
            None => None,
        };
        let kept = match which {
            Picture::Icon => &mut self.file.icon,
            Picture::Cover => &mut self.file.cover,
        };
        let old = std::mem::replace(kept, named);
        // A project from elsewhere can name any file there.
        if let Some(old) = old.filter(|old| source.is_none() && old == which.file()) {
            let _ = std::fs::remove_file(self.root.join(old));
        }
        self.save()
    }

    /// Writes the picture of the saved scene, from RGBA bytes of
    /// `THUMBNAIL_SIZE`, and names it in the project file. The scene keeps a
    /// copy as its own.
    pub fn set_thumbnail(&mut self, rgba: &[u8]) -> Result<()> {
        let path = self.root.join(THUMBNAIL);
        let own = self.root.join(scene_picture(&self.file.scene));
        if let Some(dir) = path.parent() {
            std::fs::create_dir_all(dir)?;
        }
        let file = std::fs::File::create(&path).with_context(|| format!("writing {}", path.display()))?;
        let mut encoder = png::Encoder::new(std::io::BufWriter::new(file), THUMBNAIL_SIZE[0], THUMBNAIL_SIZE[1]);
        encoder.set_color(png::ColorType::Rgba);
        encoder.set_depth(png::BitDepth::Eight);
        encoder.write_header()?.write_image_data(rgba)?;
        if !self.file.scene.is_empty() {
            if let Some(dir) = own.parent() {
                std::fs::create_dir_all(dir)?;
            }
            std::fs::copy(&path, &own).with_context(|| format!("writing {}", own.display()))?;
        }
        if self.file.thumbnail.as_deref() != Some(THUMBNAIL) {
            self.file.thumbnail = Some(THUMBNAIL.to_owned());
            self.save()?;
        }
        Ok(())
    }

    /// Whether the open scene has a picture of its own.
    pub fn has_picture(&self) -> bool {
        self.root.join(scene_picture(&self.file.scene)).is_file()
    }

    pub fn mods_dir(&self) -> PathBuf {
        self.root.join(MODS)
    }

    /// Where a path a scene names lies on disk.
    pub fn resolve(&self, relative: &Path) -> PathBuf {
        self.root.join(relative)
    }

    /// Copies a card into the project and lists it under `name`. A card
    /// that is already there, byte for byte, is not copied again; another
    /// card with the same file name gets a number. Returns the card's path
    /// relative to the project. The project file is not written.
    pub fn import_card(&mut self, source: &Path, name: &str) -> Result<String> {
        let file = self.copy_in(source, None, CHARACTERS)?;
        self.list_character(&file, name);
        Ok(file)
    }

    /// Imports a card whose file takes the name of its character, for a
    /// story that names the file.
    pub fn import_card_as(&mut self, source: &Path, name: &str) -> Result<String> {
        let file = self.copy_in(source, Some(name), CHARACTERS)?;
        self.list_character(&file, name);
        Ok(file)
    }

    /// Adds a character file under a name, in the place of an older one of
    /// the same character. Returns its path relative to the project. The
    /// project file is not written.
    pub fn add_character(&mut self, file: &[u8], name: &str) -> Result<String> {
        let own = rk_chara::import::renkatsu::EXTENSION;
        let id = |file: &[u8]| Some(rk_chara::import::Card::parse(file).ok()?.sheet()?.id.clone());
        let old = self.root.join(CHARACTERS).join(format!("{}.{own}", file_name(name)));
        if std::fs::read(&old).is_ok_and(|was| id(&was).is_some() && id(&was) == id(file)) {
            std::fs::remove_file(&old)?;
        }
        let rel = self.write_in(file, &file_name(name), own, CHARACTERS)?;
        self.list_character(&rel, name);
        Ok(rel)
    }

    fn list_character(&mut self, file: &str, name: &str) {
        if !self.file.characters.iter().any(|c| c.file == file) {
            self.file.characters.push(Character {
                file: file.to_owned(),
                name: name.to_owned(),
            });
        }
    }

    /// Copies an outfit file into the project's outfits, as cards are
    /// copied. Returns its path relative to the project.
    pub fn import_outfit(&mut self, source: &Path) -> Result<String> {
        self.copy_in(source, None, OUTFITS)
    }

    /// The outfit files the project owns, relative to it, by file name.
    pub fn outfits(&self) -> Vec<String> {
        if self.is_none() {
            return Vec::new();
        }
        let mut files = Vec::new();
        files_below(&self.root.join(OUTFITS), &mut files);
        files.retain(|p| is_card(p));
        files.sort_by(|a, b| by_name(a, b));
        files.iter().filter_map(|f| relative_to(&self.root, f)).collect()
    }

    /// Copies a card or outfit into a folder of the project. A file that is
    /// already there, byte for byte, is not copied again; another with the
    /// same name gets a number.
    fn copy_in(&self, source: &Path, name: Option<&str>, folder: &str) -> Result<String> {
        let bytes = std::fs::read(source).with_context(|| format!("reading {}", source.display()))?;
        let stem = source.file_stem().unwrap_or_default().to_string_lossy().into_owned();
        let own = rk_chara::import::renkatsu::EXTENSION;
        let kind = if source.extension().is_some_and(|e| e.eq_ignore_ascii_case(own)) {
            own
        } else {
            "png"
        };
        self.write_in(&bytes, &file_name(name.unwrap_or(&stem)), kind, folder)
    }

    fn write_in(&self, bytes: &[u8], stem: &str, kind: &str, folder: &str) -> Result<String> {
        let dir = self.root.join(folder);
        std::fs::create_dir_all(&dir)?;
        let mut file = format!("{stem}.{kind}");
        let mut number = 1;
        loop {
            let target = dir.join(&file);
            match std::fs::read(&target) {
                Ok(there) if there == bytes => break,
                Ok(_) => {
                    number += 1;
                    file = format!("{stem} {number}.{kind}");
                }
                Err(_) => {
                    std::fs::write(&target, bytes).with_context(|| format!("writing {}", target.display()))?;
                    break;
                }
            }
        }
        Ok(relative(folder, &file))
    }

    /// The characters the project owns: every card in its characters
    /// folder, by file name, under the name it was imported with or, for a
    /// card that was put there by hand, its file name.
    pub fn characters(&self) -> Vec<Character> {
        if self.is_none() {
            return Vec::new();
        }
        cards_in(&self.root)
            .iter()
            .filter_map(|card| Some((card, relative_to(&self.root, card)?)))
            .map(|(card, file)| {
                let name = self.character_name(&file).map(str::to_owned);
                let stem = card.file_stem().unwrap_or_default().to_string_lossy().into_owned();
                Character {
                    name: name.unwrap_or(stem),
                    file,
                }
            })
            .collect()
    }

    /// The name a card of the project was imported under.
    pub fn character_name(&self, file: &str) -> Option<&str> {
        self.file
            .characters
            .iter()
            .find(|c| c.file == file)
            .map(|c| c.name.as_str())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A folder of its own under the system's temporary folder.
    fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("renkatsu-project-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn the_last_scenes_say_what_they_hold_and_what_they_are_to_the_game() {
        let home = std::env::temp_dir().join(format!("renkatsu-last-scenes-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        let mut project = Project::create(&home.join("P"), "P").unwrap();
        for (n, name) in ["Hall", "Great room", "Yard", "Roof"].into_iter().enumerate() {
            project.create_scene(SCENES, name).unwrap();
            let file = std::fs::File::options()
                .append(true)
                .open(project.root.join(format!("Scenes/{name}.rkscene")))
                .unwrap();
            let time = std::time::UNIX_EPOCH + std::time::Duration::from_secs(1000 + n as u64);
            file.set_modified(time).unwrap();
        }
        project.file.game.start_scene = "Scenes/Yard.rkscene".to_owned();
        project.save().unwrap();
        std::fs::write(
            project.root.join("Story/one.rks"),
            "label start:\n    scene great room with fade\n",
        )
        .unwrap();
        std::fs::write(
            project.root.join("Scenes/Great room.rkseq"),
            "format = 1\nlength = 42.5\n",
        )
        .unwrap();
        std::fs::write(project.root.join("Scenes/Roof.rkscene"), "not a scene").unwrap();
        let last = last_scenes(&project.root, 3);
        let brief: Vec<_> = last.iter().map(|s| (s.name.as_str(), s.place, s.length)).collect();
        assert_eq!(
            brief,
            [
                ("Roof", ScenePlace::Broken, None),
                ("Yard", ScenePlace::First, None),
                ("Great room", ScenePlace::Told, Some(42.5)),
            ]
        );
        std::fs::remove_dir_all(&home).unwrap();
    }

    #[test]
    fn a_new_scene_does_not_borrow_the_picture_of_another() {
        let home = scratch("borrowed-picture");
        let mut project = Project::create(&home.join("P"), "P").unwrap();
        project.create_scene(SCENES, "Hall").unwrap();
        project.file.scene = "Scenes/Hall.rkscene".to_owned();
        project.file.thumbnail = Some(THUMBNAIL.to_owned());
        project.save().unwrap();
        let picture = project.root.join(THUMBNAIL);
        std::fs::create_dir_all(picture.parent().unwrap()).unwrap();
        let set = |path: &Path, secs| {
            let file = std::fs::File::options().create(true).append(true).open(path).unwrap();
            let time = std::time::UNIX_EPOCH + std::time::Duration::from_secs(secs);
            file.set_modified(time).unwrap();
        };
        set(&project.root.join("Scenes/Hall.rkscene"), 2000);
        let hall = || {
            last_scenes(&project.root, 3)
                .into_iter()
                .find(|s| s.name == "Hall")
                .unwrap()
        };
        set(&picture, 1000);
        assert_eq!(hall().picture, None);
        set(&picture, 2000);
        assert_eq!(hall().picture, Some(picture.clone()));
        std::fs::remove_dir_all(&home).unwrap();
    }

    #[test]
    fn a_scene_keeps_its_keys_in_a_sequence_beside_it() {
        let home = scratch("sequence");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        let mut scene = Scene::new();
        let edit = rk_chara::pose::BoneEdit {
            rot: glam::Quat::from_rotation_z(0.3),
            ..Default::default()
        };
        let near = scene.sequence.near();
        let track = scene.sequence.track_mut(crate::scene::ObjectId(3), "Her");
        rk_chara::keys::set(&mut track.keys, "cf_j_neck", 0.5, edit, near);
        project.save_scene(&scene).unwrap();
        let file = root
            .join(&project.file.scene)
            .with_extension(crate::sequence::EXTENSION);
        assert!(file.is_file(), "the keys are in a file of their own");
        let back = project.read_scene_at(&project.file.scene.clone()).unwrap();
        assert_eq!(back.sequence, scene.sequence);
        // With no keys left the file goes.
        scene.sequence.tracks.clear();
        project.save_scene(&scene).unwrap();
        assert!(!file.exists());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn cards_are_saved_so_that_an_older_renkatsu_still_plays_the_scene() {
        use crate::scene::Animation;
        use crate::sequence::Card;
        let home = scratch("cards");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        // The same objects playing the same cards with the same keys. A
        // card's number and the order of the tracks are not kept for a
        // whole animation, which the sequence's file does not hold.
        let same = |a: &Scene, b: &Scene| {
            assert_eq!(a.objects(), b.objects());
            for object in a.objects() {
                let cards = |s: &Scene| -> Vec<Card> {
                    let cards = s.sequence.cards(object.id).iter().cloned();
                    cards.map(|c| Card { id: 0, ..c }).collect()
                };
                assert_eq!(cards(a), cards(b));
                let keys = |s: &Scene| s.sequence.track(object.id).map(|t| t.keys.clone());
                assert_eq!(keys(a), keys(b));
            }
        };
        let mut scene = Scene::empty();
        let anna = scene.add("Anna", Content::character("Characters/anna.png".into()), None);
        let bea = scene.add("Bea", Content::character("Characters/bea.png".into()), None);
        let mut stand = Animation::maker_pose();
        stand.speed = 0.5;
        stand.start = 0.25;
        let mut walk = Animation::maker_pose();
        walk.name = "Walk".into();
        walk.state = "walk".into();
        // Anna plays one animation over the whole scene, Bea two cards.
        scene.sequence.set_animation(anna, "Anna", 0.0, Some(stand.clone()));
        scene
            .sequence
            .put_card(bea, "Bea", Card::new(0, 2.0, 3.0, walk.clone()));
        scene
            .sequence
            .put_card(bea, "Bea", Card::new(0, 6.0, 2.0, stand.clone()));
        project.save_scene(&scene).unwrap();
        let path = root.join(&project.file.scene);
        let beside = path.with_extension(crate::sequence::EXTENSION);
        // The scene's file says what each plays first, as it always did.
        let text = std::fs::read_to_string(&path).unwrap();
        assert_eq!(text.matches("[objects.animation]").count(), 2, "{text}");
        assert!(text.contains("speed = 0.5") && text.contains("start = 0.25"), "{text}");
        assert!(text.contains("name = \"Walk\""), "{text}");
        // The sequence holds Bea's cards only, and says it is version 2.
        let cards = std::fs::read_to_string(&beside).unwrap();
        assert!(cards.starts_with("format = 2"), "{cards}");
        assert_eq!(cards.matches("[[track]]").count(), 1, "{cards}");
        assert_eq!(cards.matches("[[track.card]]").count(), 2, "{cards}");
        let back = project.read_scene_at(&project.file.scene.clone()).unwrap();
        same(&back, &scene);
        // With one whole animation each, no sequence is kept at all: the
        // files are what Renkatsu wrote before cards.
        let later = scene.sequence.cards(bea)[1].id;
        scene.sequence.remove_card(later);
        scene.sequence.remove_card(scene.sequence.cards(bea)[0].id);
        scene.sequence.set_animation(bea, "Bea", 0.0, Some(walk.clone()));
        project.save_scene(&scene).unwrap();
        assert!(!beside.exists());
        let back = project.read_scene_at(&project.file.scene.clone()).unwrap();
        same(&back, &scene);
        assert_eq!(back.animation_at(anna, 0.0), Some(stand));
        let [card] = back.sequence.cards(bea) else {
            panic!("one card");
        };
        assert_eq!((card.start, card.length, card.clip.clone()), (0.0, 10.0, walk.clip));
        // Keys beside a whole animation: a version 1 sequence without
        // cards, and the card comes back from the scene's file.
        let near = scene.sequence.near();
        let track = scene.sequence.track_mut(anna, "Anna");
        rk_chara::keys::set(&mut track.keys, "cf_j_neck", 0.5, Default::default(), near);
        project.save_scene(&scene).unwrap();
        let cards = std::fs::read_to_string(&beside).unwrap();
        assert!(cards.starts_with("format = 1") && !cards.contains("card"), "{cards}");
        let back = project.read_scene_at(&project.file.scene.clone()).unwrap();
        same(&back, &scene);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_scene_from_before_effects_were_objects_gets_the_four_it_had() {
        let home = scratch("old-effects");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        let mut scene = Scene::empty();
        scene.add("Key light", Content::light(), None);
        project.save_scene(&scene).unwrap();
        let path = root.join("Scenes/Untitled scene.rkscene");
        let text = std::fs::read_to_string(&path).unwrap();
        let mut file: SceneFile = toml::from_str(&text).unwrap();
        file.format = 1;
        file.scene = scene;
        std::fs::write(&path, toml::to_string(&file).unwrap()).unwrap();
        let read = project.read_scene_at("Scenes/Untitled scene.rkscene").unwrap();
        let effects: Vec<&str> = read
            .objects()
            .iter()
            .filter(|o| matches!(o.content, Content::Effect { .. }))
            .map(|o| o.name.as_str())
            .collect();
        assert_eq!(effects, ["Colour filter", "Bloom", "Ambient occlusion", "Vignette"]);
        // A scene of this build keeps what it has.
        project.save_scene(&read).unwrap();
        let again = project.read_scene_at("Scenes/Untitled scene.rkscene").unwrap();
        assert_eq!(again.objects().len(), read.objects().len());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_scene_keeps_its_sound_and_an_older_one_has_it_on() {
        let home = scratch("sound");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        // As a build before sound saved it: no sound in the file.
        let mut scene = Scene::new();
        project.save_scene(&scene).unwrap();
        let path = root.join(&project.file.scene);
        assert!(!std::fs::read_to_string(&path).unwrap().contains("sound"));
        let read = project.read_scene_at(&project.file.scene.clone()).unwrap();
        assert_eq!(read.sound, crate::scene::SceneSound::default());
        assert!(read.sound.play);
        // Off and quieter, and back.
        scene.sound.play = false;
        scene.sound.music = 0.25;
        scene.sound.master = 0.5;
        project.save_scene(&scene).unwrap();
        let text = std::fs::read_to_string(root.join(&project.file.scene)).unwrap();
        assert!(text.contains("[sound]"), "{text}");
        let read = project.read_scene_at(&project.file.scene.clone()).unwrap();
        assert_eq!(read.sound, scene.sound);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_scene_keeps_its_rendering_pipeline_and_an_older_one_has_koikatsus() {
        use crate::scene::Look;
        let home = scratch("look");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        let mut scene = Scene::new();
        project.save_scene(&scene).unwrap();
        let path = root.join(&project.file.scene);
        assert!(!std::fs::read_to_string(&path).unwrap().contains("look"));
        let read = project.read_scene_at(&project.file.scene.clone()).unwrap();
        assert_eq!(read.look, Look::Krp);
        scene.look = Look::Arp;
        project.save_scene(&scene).unwrap();
        let read = project.read_scene_at(&project.file.scene.clone()).unwrap();
        assert_eq!(read.look, Look::Arp);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn an_older_toml_scene_moves_to_rkscene_when_saved() {
        let home = scratch("old-scene-file");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        let mut scene = Scene::empty();
        scene.name = "Main".to_owned();
        project.save_scene(&scene).unwrap();
        assert_eq!(project.file.scene, "Scenes/Main.rkscene");
        // As an older build left it: the same scene in a .toml file.
        std::fs::rename(root.join("Scenes/Main.rkscene"), root.join("Scenes/Main.toml")).unwrap();
        project.file.scene = "Scenes/Main.toml".to_owned();
        assert_eq!(summary(&root).unwrap().scenes, 1);
        let read = project.read_scene_at("Scenes/Main.toml").unwrap();
        project.save_scene(&read).unwrap();
        assert_eq!(project.file.scene, "Scenes/Main.rkscene");
        assert!(root.join("Scenes/Main.rkscene").is_file());
        assert!(!root.join("Scenes/Main.toml").exists());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_project_is_readable_text_and_reads_back() {
        let home = scratch("round-trip");
        let root = home.join("First");
        let mut project = Project::create(&root, "First").unwrap();
        for folder in FOLDERS {
            assert!(root.join(folder).is_dir(), "{folder}");
        }
        std::fs::write(home.join("Simple.png"), b"card one").unwrap();
        let card = project.import_card(&home.join("Simple.png"), "Renkatsu-Chan").unwrap();
        assert_eq!(card, "Characters/Simple.png");

        let mut scene = Scene::new();
        scene.name = "Main: take 1".to_owned();
        scene.add("Renkatsu-Chan", Content::character(PathBuf::from(&card)), None);
        project.save_scene(&scene).unwrap();
        assert_eq!(project.file.scene, "Scenes/Main_ take 1.rkscene");

        let text = std::fs::read_to_string(project.path()).unwrap();
        assert!(text.contains("name = \"First\""), "{text}");
        assert!(text.contains("file = \"Characters/Simple.png\""), "{text}");
        let text = std::fs::read_to_string(root.join(&project.file.scene)).unwrap();
        assert!(text.contains("card = \"Characters/Simple.png\""), "{text}");
        assert!(!text.contains(&*home.to_string_lossy()), "{text}");

        let (read, read_scene, note) = Project::open(&root).unwrap();
        assert_eq!(read, project);
        assert_eq!(read_scene, scene);
        assert_eq!(note, None);
        // The project file itself opens the project too.
        assert_eq!(Project::open(&project.path()).unwrap().0, project);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn scenes_follow_the_project_to_another_folder() {
        let home = scratch("copy");
        let mut project = Project::create(&home.join("A"), "A").unwrap();
        std::fs::write(home.join("Card.png"), b"card").unwrap();
        let card = project.import_card(&home.join("Card.png"), "Card").unwrap();
        std::fs::write(project.mods_dir().join("x.zipmod"), b"zip").unwrap();
        let mut scene = Scene::new();
        scene.add("Card", Content::character(PathBuf::from(&card)), None);
        project.save_scene(&scene).unwrap();

        let copy = project.copy_to(&home.join("B"), "B").unwrap();
        assert_eq!(copy.file.name, "B");
        let (opened, opened_scene, _) = Project::open(&home.join("B")).unwrap();
        // The copy's project file carries the new name, and only that one.
        assert_eq!(project_files(&home.join("B")), vec![opened.path()]);
        assert_eq!(opened_scene, scene);
        // The scene's card is the copy's own file.
        let Content::Character { card, .. } = &opened_scene.objects().last().unwrap().content else {
            panic!("no character");
        };
        assert_eq!(opened.resolve(card), home.join("B/Characters/Card.png"));
        assert!(opened.resolve(card).is_file());
        assert!(opened.mods_dir().join("x.zipmod").is_file());
        // A folder in use is refused, and so is the project's own inside.
        assert!(project.copy_to(&home.join("B"), "C").is_err());
        assert!(project.copy_to(&home.join("A/inner"), "C").is_err());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_card_is_imported_once_and_namesakes_get_a_number() {
        let home = scratch("import");
        let mut project = Project::create(&home.join("P"), "P").unwrap();
        std::fs::create_dir_all(home.join("other")).unwrap();
        std::fs::write(home.join("Aoi.png"), b"one").unwrap();
        std::fs::write(home.join("other/Aoi.png"), b"two").unwrap();
        assert_eq!(
            project.import_card(&home.join("Aoi.png"), "Aoi").unwrap(),
            "Characters/Aoi.png"
        );
        assert_eq!(
            project.import_card(&home.join("Aoi.png"), "Again").unwrap(),
            "Characters/Aoi.png"
        );
        assert_eq!(
            project.import_card(&home.join("other/Aoi.png"), "Other Aoi").unwrap(),
            "Characters/Aoi 2.png"
        );
        // A card put in the folder by hand shows under its file name.
        std::fs::write(home.join("P/Characters/by hand.png"), b"three").unwrap();
        std::fs::write(home.join("P/Characters/notes.txt"), b"").unwrap();
        let listed: Vec<(String, String)> = project.characters().into_iter().map(|c| (c.file, c.name)).collect();
        assert_eq!(
            listed,
            [
                ("Characters/Aoi 2.png".to_owned(), "Other Aoi".to_owned()),
                ("Characters/Aoi.png".to_owned(), "Aoi".to_owned()),
                ("Characters/by hand.png".to_owned(), "by hand".to_owned()),
            ]
        );
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn links_in_the_old_poses_folder_move_to_animations_when_the_project_opens() {
        let home = scratch("old-poses");
        let root = home.join("Old");
        // A project as Renkatsu 0.1.4 left it: no Animations folder, a
        // link in Poses, and a scene that calls the animation a pose.
        let project = Project::create(&root, "Old").unwrap();
        std::fs::remove_dir_all(root.join(ANIMATIONS)).unwrap();
        let link = "name = \"Stand 1\"\nbundle = \"studio/anime/00.unity3d\"\ncontroller = \"tachi\"\nstate = \"f_tachi_00\"\n";
        std::fs::write(root.join("Poses/Stand 1.rkpose"), link).unwrap();
        std::fs::write(root.join("Poses/by hand.dat"), b"a pose made by hand").unwrap();
        let scene =
            "format = 1\nname = \"Main\"\nnext_id = 2\n\n[[objects]]\nid = 1\nname = \"Anna\"\nkind = \"character\"\n\
                     card = \"Characters/anna.png\"\noutfit = 0\noutdoor_shoes = false\nsimulate = true\n\n\
                     [objects.pose]\nname = \"Stand 1\"\nbundle = \"studio/anime/00.unity3d\"\n\
                     controller = \"tachi\"\nstate = \"f_tachi_00\"\n";
        std::fs::write(root.join("Scenes/Main.toml"), scene).unwrap();
        let text = std::fs::read_to_string(project.path()).unwrap();
        std::fs::write(
            project.path(),
            text.replace("scene = \"\"", "scene = \"Scenes/Main.toml\""),
        )
        .unwrap();

        let (opened, scene, note) = Project::open(&root).unwrap();
        assert_eq!(note, None);
        assert!(root.join("Animations/Stand 1.rkpose").is_file());
        assert!(!root.join("Poses/Stand 1.rkpose").exists());
        assert!(root.join("Poses/by hand.dat").is_file(), "only the links move");
        let anna = scene.objects()[0].id;
        assert_eq!(scene.animation_at(anna, 0.0).unwrap().state, "f_tachi_00");
        // Opening again changes nothing, and a save brings the folders back.
        Project::open(&root).unwrap();
        opened.save().unwrap();
        assert!(root.join(ANIMATIONS).is_dir() && root.join(POSES).is_dir());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn an_unreadable_or_newer_scene_is_kept_before_a_new_one_replaces_it() {
        let home = scratch("unreadable");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        project.save_scene(&Scene::new()).unwrap();
        let file = root.join(&project.file.scene);
        let good = std::fs::read_to_string(&file).unwrap();
        let broken = "format = 4\n[scene]\nname = 1\n";
        std::fs::write(&file, broken).unwrap();
        let (_, scene, note) = Project::open(&root).unwrap();
        assert_eq!(scene, Scene::new());
        assert!(note.unwrap().contains(".unreadable"));
        let kept = file.with_file_name(format!("{}.unreadable", file.file_name().unwrap().to_string_lossy()));
        assert_eq!(std::fs::read_to_string(&kept).unwrap(), broken);

        // A newer format is refused, not cut down, and kept under the
        // next free name.
        assert!(good.contains("format = 4"));
        let newer = good.replace("format = 4", "format = 99");
        std::fs::write(&file, &newer).unwrap();
        let (_, _, note) = Project::open(&root).unwrap();
        assert!(note.unwrap().contains("newer Renkatsu"));
        assert!(kept
            .with_file_name(format!("{}1", kept.file_name().unwrap().to_string_lossy()))
            .is_file());
    }

    #[test]
    fn files_that_move_are_followed_in_the_project_file_and_in_scenes_on_disk() {
        let home = scratch("retarget");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        std::fs::write(home.join("Anna.png"), b"card").unwrap();
        let card = project.import_card(&home.join("Anna.png"), "Anna").unwrap();
        let mut scene = Scene::new();
        scene.add("Anna", Content::character(PathBuf::from(&card)), None);
        project.save_scene(&scene).unwrap();
        std::fs::copy(
            root.join("Scenes/Untitled scene.rkscene"),
            root.join("Scenes/Other.toml"),
        )
        .unwrap();

        // The card goes into a folder of the user's and the scene is renamed.
        std::fs::create_dir_all(root.join("Characters/Cast")).unwrap();
        std::fs::rename(root.join(&card), root.join("Characters/Cast/Anna B.png")).unwrap();
        std::fs::rename(
            root.join("Scenes/Untitled scene.rkscene"),
            root.join("Scenes/Main.toml"),
        )
        .unwrap();
        project
            .retarget(&|old| match old {
                "Characters/Anna.png" => Some("Characters/Cast/Anna B.png".to_owned()),
                "Scenes/Untitled scene.rkscene" => Some("Scenes/Main.toml".to_owned()),
                _ => None,
            })
            .unwrap();
        let (opened, opened_scene, note) = Project::open(&root).unwrap();
        assert_eq!(note, None);
        assert_eq!(opened.file.scene, "Scenes/Main.toml");
        assert_eq!(opened.character_name("Characters/Cast/Anna B.png"), Some("Anna"));
        for scene in [opened_scene, opened.read_scene_at("Scenes/Other.toml").unwrap()] {
            let Content::Character { card, .. } = &scene.objects().last().unwrap().content else {
                panic!("no character");
            };
            assert_eq!(card, Path::new("Characters/Cast/Anna B.png"));
        }
        // Cards in folders of the user's are the project's characters too.
        let listed: Vec<String> = opened.characters().into_iter().map(|c| c.file).collect();
        assert_eq!(listed, ["Characters/Cast/Anna B.png"]);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_project_keeps_its_game_settings() {
        assert_eq!(folder_name("Hero's Harem Guild 2"), "hero-s-harem-guild-2");
        assert_eq!(folder_name("  !! "), "game");
        let home = scratch("game-settings");
        let root = home.join("Shrine");
        let mut project = Project::create(&root, "Shrine Days").unwrap();
        assert_eq!(project.file.game.save_folder, "shrine-days");
        project.new_scene("Hall").unwrap();
        project.file.game.window = [1280, 720];
        project.file.game.text_speed = 0;
        project.save().unwrap();
        let text = std::fs::read_to_string(project.path()).unwrap();
        assert!(text.contains("[game]"), "{text}");
        // Made before game settings, as the project here: no start yet.
        project.file.game.start_scene.clear();
        project.save().unwrap();
        let (read, _, _) = Project::open(&root).unwrap();
        assert_eq!(read.file.game.window, [1280, 720]);
        assert_eq!(read.file.game.text_speed, 0);
        // Made before game settings, it starts in the scene it opens with.
        assert_eq!(read.file.game.start_scene, "Scenes/Hall.rkscene");
        // The start scene follows it when renamed in Content, and so does
        // a gateway that leads to it.
        let mut read = read;
        let mut square = read.read_scene_at("Scenes/Hall.rkscene").unwrap();
        let mut gateway = crate::scene::Content::flag(crate::scene::FlagKind::Gateway);
        if let crate::scene::Content::Flag { to_scene, .. } = &mut gateway {
            *to_scene = "Scenes/Hall.rkscene".to_owned();
        }
        square.add("Back", gateway, None);
        read.save_scene(&square).unwrap();
        crate::content::rename(&mut read, "Scenes/Hall.rkscene", "Great hall").unwrap();
        assert_eq!(read.file.game.start_scene, "Scenes/Great hall.rkscene");
        let moved = read.read_scene_at("Scenes/Great hall.rkscene").unwrap();
        assert!(moved.objects().iter().any(|o| matches!(
            &o.content,
            crate::scene::Content::Flag { to_scene, .. } if to_scene == "Scenes/Great hall.rkscene"
        )));
        // A project file without them reads with the defaults.
        let old = text.split("[game]").next().unwrap().to_owned();
        let old = old.split("\n[[characters]]").next().unwrap();
        let file: ProjectFile = toml::from_str(old).unwrap();
        assert_eq!(file.game, GameSettings::default());
    }

    #[test]
    fn a_project_holds_many_scenes_and_opens_with_the_last_one() {
        let home = scratch("many-scenes");
        let mut project = Project::create(&home.join("P"), "P").unwrap();
        assert!(project.scenes().is_empty());
        assert_eq!(project.open_scene_name("Scene"), "Scene");
        let first = project.new_scene("Hall").unwrap();
        assert_eq!(first.name, "Hall");
        assert_eq!(project.file.scene, "Scenes/Hall.rkscene");
        // A name that is taken gets a number; signs a file cannot hold go.
        project.new_scene("Hall").unwrap();
        project.new_scene("Room: 10").unwrap();
        project.new_scene("Room: 9").unwrap();
        assert_eq!(project.file.scene, "Scenes/Room_ 9.rkscene");
        assert_eq!(project.open_scene_name("Scene"), "Room_ 9");
        assert_eq!(
            project.scenes(),
            [
                "Scenes/Hall.rkscene",
                "Scenes/Hall 2.rkscene",
                "Scenes/Room_ 9.rkscene",
                "Scenes/Room_ 10.rkscene"
            ]
        );
        // Opening one makes it the scene the project opens with.
        let mut hall = project.open_scene("Scenes/Hall.rkscene").unwrap();
        hall.add("Lamp", crate::scene::Content::light(), None);
        project.save_scene(&hall).unwrap();
        let (again, scene, note) = Project::open(&project.root).unwrap();
        assert_eq!(again.file.scene, "Scenes/Hall.rkscene");
        assert_eq!(scene, hall);
        assert!(note.is_none());
        assert!(project.open_scene("Scenes/Gone.rkscene").is_err());
        assert_eq!(project.file.scene, "Scenes/Hall.rkscene");
        // A scene names its map; one made in a folder below stays closed.
        assert_eq!(project.scene_map_at("Scenes/Hall.rkscene"), None);
        let made = project.create_scene("Scenes/Town", "Square").unwrap();
        assert_eq!(made, "Scenes/Town/Square.rkscene");
        assert_eq!(project.file.scene, "Scenes/Hall.rkscene");
        let mut square = project.read_scene_at(&made).unwrap();
        let map = PathBuf::from("Maps/Shrine.rkmap");
        square.add(
            "Shrine",
            crate::scene::Content::map(map.clone(), Default::default()),
            None,
        );
        project.file.scene = made.clone();
        project.save_scene(&square).unwrap();
        assert_eq!(project.scene_map_at(&made), Some(map));
        assert!(project.create_scene("Characters", "x").is_err());
        assert!(project.create_scene("Scenes/../Characters", "x").is_err());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_missing_scene_opens_as_a_new_one() {
        let home = scratch("missing-scene");
        let mut project = Project::create(&home.join("P"), "P").unwrap();
        project.save_scene(&Scene::new()).unwrap();
        std::fs::remove_file(project.root.join(&project.file.scene)).unwrap();
        let (_, scene, note) = Project::open(&project.root).unwrap();
        assert_eq!(scene, Scene::new());
        assert!(note.is_some());
        assert!(Project::open(&home.join("nowhere")).is_err());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn new_projects_get_free_folders_and_clean_names() {
        let home = scratch("free");
        assert_eq!(free_folder(&home, "Untitled project"), home.join("Untitled project"));
        Project::create(&home.join("Untitled project"), "Untitled project").unwrap();
        // An empty folder is free; one with a project in it is not.
        std::fs::create_dir_all(home.join("Untitled project 2")).unwrap();
        assert_eq!(free_folder(&home, "Untitled project"), home.join("Untitled project 2"));
        Project::create(&home.join("Untitled project 2"), "Untitled project 2").unwrap();
        assert_eq!(free_folder(&home, "Untitled project"), home.join("Untitled project 3"));
        assert!(Project::create(&home.join("Untitled project"), "Again").is_err());
        assert_eq!(file_name("a/b: c?"), "a_b_ c_");
        assert_eq!(file_name("  . "), "Untitled");
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn no_project_reads_and_writes_nothing() {
        let none = Project::none();
        assert!(none.is_none());
        assert!(none.characters().is_empty());
        assert!(none.save().is_err());
        let home = scratch("none");
        let project = Project::create(&home.join("P"), "P: one").unwrap();
        assert!(!project.is_none());
        assert_eq!(summary(&home.join("P")).map(|s| s.name).as_deref(), Some("P: one"));
        assert_eq!(summary(&home.join("nowhere")), None);
        std::fs::write(home.join("P/Characters/b.png"), b"").unwrap();
        std::fs::write(home.join("P/Characters/A.png"), b"").unwrap();
        assert_eq!(
            cards_in(&home.join("P")),
            [home.join("P/Characters/A.png"), home.join("P/Characters/b.png")]
        );
        let _ = std::fs::remove_dir_all(&home);
    }

    /// A PNG picture of one grey pixel.
    fn tiny_png(path: &Path) {
        let mut encoder = png::Encoder::new(std::fs::File::create(path).unwrap(), 1, 1);
        encoder.set_color(png::ColorType::Rgba);
        encoder
            .write_header()
            .unwrap()
            .write_image_data(&[90, 90, 90, 255])
            .unwrap();
    }

    #[test]
    fn a_project_names_its_icon_and_its_scene_picture_relative_to_itself() {
        let home = scratch("pictures");
        let root = home.join("P");
        let mut project = Project::create(&root, "P").unwrap();
        let none = summary(&root).unwrap();
        assert_eq!(
            (none.icon, none.thumbnail, none.scenes, none.characters),
            (None, None, 0, 0)
        );
        assert!(!std::fs::read_to_string(project.path()).unwrap().contains("icon"));

        // The scene's picture goes to a folder of its own, not the renders.
        let pixels = vec![40u8; (THUMBNAIL_SIZE[0] * THUMBNAIL_SIZE[1] * 4) as usize];
        project.set_thumbnail(&pixels).unwrap();
        assert_eq!(project.file.thumbnail.as_deref(), Some(".renkatsu/thumbnail.png"));
        assert!(root.join(".renkatsu/thumbnail.png").is_file());
        assert!(std::fs::read_dir(root.join("Renders")).unwrap().next().is_none());

        // An icon is copied in; what is no picture is refused.
        tiny_png(&home.join("logo.png"));
        std::fs::write(home.join("notes.png"), b"not a picture").unwrap();
        assert!(project
            .set_picture(Picture::Icon, Some(&home.join("notes.png")))
            .is_err());
        assert_eq!(project.file.icon, None);
        set_picture_in(&root, Picture::Icon, Some(&home.join("logo.png"))).unwrap();
        let text = std::fs::read_to_string(project.path()).unwrap();
        assert!(text.contains("icon = \"Icon.png\""), "{text}");
        assert!(text.contains("thumbnail = \".renkatsu/thumbnail.png\""), "{text}");
        assert!(!text.contains(&*home.to_string_lossy()), "{text}");

        // Scenes and characters are counted from their folders.
        let (mut project, ..) = Project::open(&root).unwrap();
        project.save_scene(&Scene::new()).unwrap();

        // While it opens the scene's own picture stands for it, unless the
        // user chose a cover.
        assert_eq!(project.picture(), Some(root.join(".renkatsu/thumbnail.png")));
        project.set_thumbnail(&pixels).unwrap();
        assert_eq!(project.picture(), Some(root.join(scene_picture(&project.file.scene))));
        project
            .set_picture(Picture::Cover, Some(&home.join("logo.png")))
            .unwrap();
        assert_eq!(project.picture(), Some(root.join(COVER)));
        project.set_picture(Picture::Cover, None).unwrap();
        assert!(!root.join(COVER).exists());
        // One that a project from elsewhere names stays where it is.
        for other in [home.join("logo.png").to_string_lossy().as_ref(), "../logo.png"] {
            project.file.cover = Some(other.to_owned());
            project.set_picture(Picture::Cover, None).unwrap();
            assert!(project.file.cover.is_none() && home.join("logo.png").is_file());
        }

        std::fs::write(root.join("Scenes/Second.toml"), b"").unwrap();
        std::fs::write(root.join("Scenes/notes.txt"), b"").unwrap();
        std::fs::write(root.join("Characters/a.png"), b"").unwrap();
        let both = summary(&root).unwrap();
        assert_eq!(both.icon, Some(root.join("Icon.png")));
        assert_eq!(both.thumbnail, Some(root.join(".renkatsu/thumbnail.png")));
        assert_eq!((both.scenes, both.characters), (2, 1));

        // Both follow the project to a copy, and both can go again.
        let copy = project.copy_to(&home.join("Q"), "Q").unwrap();
        assert_eq!(summary(&copy.root).unwrap().icon, Some(home.join("Q/Icon.png")));
        project.set_picture(Picture::Icon, None).unwrap();
        assert_eq!(summary(&root).unwrap().icon, None);
        assert!(!root.join("Icon.png").exists());
        let _ = std::fs::remove_dir_all(&home);
    }

    // `user-dirs.dirs` is a Linux desktop file with Linux paths, which
    // Windows does not take as absolute.
    #[cfg(not(windows))]
    #[test]
    fn the_documents_folder_comes_from_the_desktop() {
        let home = Path::new("/home/someone");
        let text = "# comment\nXDG_DESKTOP_DIR=\"$HOME/Desktop\"\nXDG_DOCUMENTS_DIR=\"$HOME/Documente\"\n";
        assert_eq!(documents_of(text, home), Some(home.join("Documente")));
        assert_eq!(
            documents_of("XDG_DOCUMENTS_DIR=\"/data/docs\"", home),
            Some(PathBuf::from("/data/docs"))
        );
        assert_eq!(documents_of("XDG_DOCUMENTS_DIR=\"$HOME/\"", home), None);
        assert_eq!(documents_of("", home), None);
    }

    #[test]
    fn outfit_files_are_copied_like_cards() {
        let home = scratch("outfits");
        let mut project = Project::create(&home.join("P"), "P").unwrap();
        assert!(home.join("P").join(OUTFITS).is_dir());
        std::fs::create_dir_all(home.join("other")).unwrap();
        std::fs::write(home.join("Swim.png"), b"outfit").unwrap();
        std::fs::write(home.join("other/Swim.png"), b"another").unwrap();
        assert_eq!(
            project.import_outfit(&home.join("Swim.png")).unwrap(),
            "Outfits/Swim.png"
        );
        // The same bytes again are not copied twice; a namesake gets a number.
        assert_eq!(
            project.import_outfit(&home.join("Swim.png")).unwrap(),
            "Outfits/Swim.png"
        );
        assert_eq!(
            project.import_outfit(&home.join("other/Swim.png")).unwrap(),
            "Outfits/Swim 2.png"
        );
        assert_eq!(project.outfits(), vec!["Outfits/Swim 2.png", "Outfits/Swim.png"]);
        // They are no characters.
        assert!(project.file.characters.is_empty());
        let _ = std::fs::remove_dir_all(&home);
    }
}
