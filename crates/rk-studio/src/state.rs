// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the shell remembers between frames: the look in use, the selection,
//! the state of the viewport's overlays, the project that is open, its
//! scene being edited and the commands that change them.

use crate::content;
use crate::design::{Spec, TitleBar};
use crate::dialogs::{After, Import, Modal, PendingImport, Pick, Picker, ProjectForm};
use crate::jobs::{Item, Jobs, Show, Stage};
use crate::kinds::Kind;
use crate::library::Library;
use crate::mods::{self, Games};
use crate::project::{self, Project};
use crate::scene::{Content, Document, ObjectId, Scene};
use crate::selector::{Arrive, Selector};
use crate::templates::Stage as Setting;
use crate::theme::{Theme, FILLED, ICONS, SEMIBOLD};
use anyhow::{Context, Result};
use egui::{Color32, FontFamily, FontId, TextureHandle};
use std::collections::{HashMap, HashSet, VecDeque};
use std::path::{Path, PathBuf};

/// The theme and the chosen design, passed to everything that draws.
#[derive(Debug, Clone, Copy)]
pub struct Look {
    pub t: Theme,
    pub d: Spec,
}

impl Look {
    /// Body text.
    pub fn font(&self) -> FontId {
        FontId::proportional(self.d.text)
    }

    /// Captions and secondary text.
    pub fn small(&self) -> FontId {
        FontId::proportional(self.d.small)
    }

    pub fn bold(&self, size: f32) -> FontId {
        FontId::new(size, FontFamily::Name(SEMIBOLD.into()))
    }

    pub fn filled(&self, size: f32) -> FontId {
        FontId::new(size, FontFamily::Name(FILLED.into()))
    }

    pub fn icons(&self, size: f32) -> FontId {
        FontId::new(size, FontFamily::Name(ICONS.into()))
    }

    pub fn mono(&self) -> FontId {
        FontId::monospace(self.d.text - 1.0)
    }

    pub fn radius(&self) -> f32 {
        f32::from(self.t.radius)
    }

    /// Height of fields and buttons inside a row.
    pub fn field(&self) -> f32 {
        self.d.row - 2.0
    }
}

/// How much of the mode rail shows.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Rail {
    /// Icons with the mode names.
    Named,
    /// Icons only, the names in tooltips.
    Icons,
}

/// Whether the scene's time runs: the one transport for everything in a
/// scene that takes time.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Playback {
    Stopped,
    Playing,
    Paused,
}

/// What the status bar says was just done.
#[derive(Debug, Clone)]
pub struct Said {
    pub text: String,
    pub since: std::time::Instant,
    /// How many lines the log had when it was said: until another one
    /// comes, the last is this news.
    pub lines: usize,
    /// It tells of something that went wrong.
    pub wrong: bool,
}

impl Said {
    /// How long it shows.
    pub const SECONDS: f32 = 3.0;

    /// How much of it still shows, fading over its last half second;
    /// `None` once it is gone.
    pub fn opacity(&self) -> Option<f32> {
        let left = Self::SECONDS - self.since.elapsed().as_secs_f32();
        (left > 0.0).then(|| (left / 0.5).min(1.0))
    }
}

/// The console's lines: a level (0 information, 1 warning, 2 error), the
/// time since the editor started and the text.
pub struct Log {
    start: std::time::Instant,
    pub lines: Vec<(usize, String, String)>,
}

impl Log {
    pub fn new() -> Log {
        Log {
            start: std::time::Instant::now(),
            lines: Vec::new(),
        }
    }

    fn line(&mut self, level: usize, text: String) {
        let seconds = self.start.elapsed().as_secs();
        let time = format!("{:02}:{:02}:{:02}", seconds / 3600, seconds / 60 % 60, seconds % 60);
        self.lines.push((level, time, text));
    }

    pub fn info(&mut self, text: impl Into<String>) {
        self.line(0, text.into());
    }

    pub fn warn(&mut self, text: impl Into<String>) {
        self.line(1, text.into());
    }

    pub fn error(&mut self, text: impl Into<String>) {
        self.line(2, text.into());
    }
}

/// Something the menus, the keys and the panels ask of the scene.
#[derive(Debug, Clone, PartialEq)]
pub enum Command {
    Undo,
    Redo,
    /// Delete the selection.
    Delete,
    /// Copy the selection.
    Duplicate,
    /// Hide the selection, or show it again.
    ToggleHidden,
    /// Start renaming the selection in the Outliner.
    Rename,
    /// Add an object of a kind. A character needs a card, so asking for
    /// one shows the cards instead.
    Add(Kind),
    /// Adds an object that is ready as it is: a light or an effect.
    AddContent(Content),
    /// Add the character of one of the project's cards, named by its path
    /// relative to the project.
    AddCard(PathBuf),
    /// Save a character of the scene as a file of its own.
    SaveCharacter(crate::scene::ObjectId),
    /// Put one of the project's maps in the scene, named by its sidecar
    /// relative to the project.
    AddMap(PathBuf),
    /// Open the Maps library to import a map into the project alone.
    MapLibrary,
    /// Pick a map file and copy it into the project.
    ImportMapFile,
    /// Pick a sound file and copy it into the project's sounds.
    ImportSoundFile,
    /// Open the Voice lines library, to copy the game's lines into the
    /// project's sounds.
    GameVoices,
    /// Give the selected character an animation, or take its animation
    /// off.
    Animate(Option<crate::scene::Animation>),
    /// Give the selected character the pose saved in this file of the
    /// project.
    LoadPose(String),
    /// Save the selected character's pose in the project's Poses folder.
    SavePose,
    /// Save the selected character's keys as an animation of the project.
    SaveKeys,
    /// Give the selected character the keys saved in this file of the
    /// project, in place of her own.
    LoadKeys(String),
    /// Choose animations of the installed packages, of Koikatsu and of
    /// mods, and copy them into the project.
    ImportAnimations,
    /// Pick an animation file or a zipmod and copy animations from it
    /// into the project.
    ImportAnimationFile,
    /// Something done to a file or a folder of the project.
    File(FileOp),
    /// Copy the selection with everything below it, to paste.
    Copy,
    /// Copy the selection, then delete it.
    Cut,
    /// Paste what was copied beside the selection.
    Paste,
    /// Take the selection out of what it sits in or is attached to, to
    /// the top of the scene. It stays where it is.
    Unparent,
    /// Attach the selection to an object, or to a bone of a character
    /// by the bone's name.
    Attach(ObjectId, Option<String>),
    /// Attach the rest of the selection to the object selected last.
    AttachToLast,
    /// Drop the selection onto the surface below it.
    SnapToFloor,
    /// Add a folder inside the selected folder.
    AddChildFolder,
    /// Select everything directly inside the selected folder.
    SelectChildren,
    /// Turn the camera to the selection.
    Focus,
    /// Open the selection's file in Content.
    ShowInContent,
    /// Hide every character, item and map but the selection.
    HideOthers,
    /// Hide the others and turn the camera to the selection; again, show
    /// what it hid.
    Isolate,
    /// Save the scene, the scripts and the project.
    Save,
    /// Save a copy of the project under another name and work on that.
    SaveAs,
    NewProject,
    /// Unpack a project from one file and open it.
    ImportProject,
    /// Write the project to one file.
    ExportProject,
    /// Open a project: the one named, or one the user picks.
    OpenProject(Option<PathBuf>),
    /// Open another of the project's scenes, named relative to it.
    OpenScene(String),
    /// Open one of the project's story files, named relative to it.
    OpenScript(String),
    /// Open a script at a problem on a line, counted from 1.
    ShowProblem(String, u32),
    /// Save the story file shown.
    SaveScript,
    /// Make a new scene in the project and open it.
    NewScene,
    /// Add a template's content to the project, by its place in
    /// `templates::list`.
    AddTemplate(usize),
    /// Move these files and folders of the Content panel to the project's
    /// trash; scenes only once the user says so.
    DeleteFiles(Vec<String>),
    /// Pick a card and bring it into the project.
    ImportCard,
    /// Pick an outfit file and bring it into the project.
    ImportOutfit,
    /// Put the project's outfit file, named relative to the project, on
    /// the selected character's worn outfit, all of it.
    PutOn(String),
    /// Pick a card, bring it into the project and put it in the scene.
    AddFromCard,
    /// Choose cards of the installed packages and bring them into the
    /// project.
    ImportFromPackage,
    /// Show the Packages window.
    Packages,
    /// Close the project and go back to the project selector.
    ProjectSelector,
    /// Pick a picture as the project's icon.
    SetIcon,
    Quit,
}

/// What the Content panel does to a file or a folder of the project. Paths
/// are relative to the project, with forward slashes.
#[derive(Debug, Clone, PartialEq)]
pub enum FileOp {
    /// Give it another name.
    Rename(String, String),
    /// Move it into a folder.
    Move(String, String),
    Duplicate(String),
    /// Move it to the project's trash.
    Delete(String),
    /// Make a folder inside this one, and start naming it.
    NewFolder(String),
    /// Make a new scene in this folder of scenes, and start naming it.
    NewScene(String),
    /// Make a new story file in this folder of the story, and start naming
    /// it.
    NewScript(String),
    /// Make a folder beside the first of these, move them all into it,
    /// and start naming it.
    IntoNewFolder(Vec<String>),
    Copy(String),
    Cut(String),
    /// Paste what was copied or cut into this folder.
    Paste(String),
    /// Show it in the system's file manager.
    Reveal(String),
    /// Make a picture the project's icon.
    SetIcon(String),
    /// Copy a linked animation into the project for good.
    CopyIn(String),
}

/// The card a new project starts with, as Blender starts with a cube, and
/// the name its character goes by.
const DEFAULT_CARD: &str = "Simple.png";
const DEFAULT_NAME: &str = "Renkatsu-Chan";

/// The card new projects start with: the default card of the game when
/// the game has it, else the one a package brings.
pub fn default_card(game: Option<&rk_core::Config>, package: Option<PathBuf>) -> Option<PathBuf> {
    game.map(|c| c.userdata().join("chara").join("female").join(DEFAULT_CARD))
        .filter(|card| card.is_file())
        .or(package)
}

/// A project on its way in: the selector's window shows what loads, and
/// the editor appears when all of it is there.
pub struct Opening {
    /// The project's picture; the mascot stands in for a missing one.
    pub picture: Option<egui::TextureHandle>,
    /// Where the launcher showed the picture, which it grows from.
    pub from: Option<egui::Rect>,
    /// The scene of both mascots, for a project without a picture.
    pub scene: u8,
    /// Seconds the screen has shown.
    pub age: f32,
    /// The project's name.
    pub name: String,
    /// The step, the count and the list, as the screen shows them.
    pub progress: crate::jobs::Progress,
    started: std::time::Instant,
    /// Seconds the content took to open, once it is open.
    content: Option<f32>,
    /// The viewport drew every character once.
    drawn: bool,
    /// The parts of the bar: the content, the characters, the viewport.
    parts: [crate::jobs::Progress; 3],
    /// The most textures seen waiting for the GPU.
    textures: usize,
    /// A sample for a picture of the window: nothing moves it on.
    pub pictured: bool,
}

impl Opening {
    pub fn new(name: &str, wake: Option<egui::Context>) -> Opening {
        let progress = crate::jobs::Progress::new(wake);
        // The characters are most of the wait.
        let parts = [progress.child(0.1), progress.child(0.7), progress.child(0.2)];
        Opening {
            picture: None,
            from: None,
            scene: crate::brand::chance(crate::brand::SCENES.into()) as u8,
            age: 0.0,
            name: name.to_owned(),
            parts,
            textures: 0,
            progress,
            started: std::time::Instant::now(),
            content: None,
            drawn: false,
            pictured: false,
        }
    }

    /// The last project halfway open, to picture the screen.
    pub fn sample(settings: &crate::settings::Settings, ctx: &egui::Context) -> Opening {
        let last = crate::selector::entries(&settings.recent_projects).into_iter().next();
        let name = last.as_ref().map_or("DevTest1", |e| e.name.as_str());
        let mut opening = Opening::new(name, None);
        let file = last.as_ref().and_then(|e| e.picture.as_deref());
        opening.show(file.filter(|_| settings.loading_picture), ctx);
        // The picture of the Projects page in its smallest window.
        opening.from = Some(egui::Rect::from_min_max(
            egui::pos2(498.0, 104.0),
            egui::pos2(1012.0, 457.0),
        ));
        opening.pictured = true;
        let item = |name: &str, stage, note: &str| Item {
            name: name.to_owned(),
            stage,
            note: note.to_owned(),
        };
        opening.progress.set_items(vec![
            item("Content", Stage::Done, "0.2 s"),
            item("Rooftop café", Stage::Done, "0.9 s"),
            item("Default female", Stage::Done, "3.4 s"),
            item("Maria Kujou", Stage::Running, ""),
            item("Honma Yukie", Stage::Waiting, ""),
            item("Viewport", Stage::Waiting, ""),
        ]);
        opening.progress.step("Loading Maria Kujou");
        opening.progress.set(3, 6);
        opening.parts[0].set(1, 1);
        opening.parts[1].set(2, 4);
        opening
    }

    fn show(&mut self, file: Option<&Path>, ctx: &egui::Context) {
        let image = file.and_then(crate::library::picture);
        self.picture = image.map(|image| ctx.load_texture("opening", image, egui::TextureOptions::LINEAR));
    }
}

type Preset = rk_chara::expression_control::Preset;
/// A plugin's expression presets under its name.
pub type PresetGroup = (&'static str, Vec<Preset>);

pub struct State {
    /// The window's title bar.
    pub title_bar: TitleBar,
    /// How far the library's maps start scrolled, for a picture of them.
    pub map_scroll: Option<f32>,
    /// The pictures of maps at their times of day, and their sidecars.
    pub map_pictures: crate::map_library::Pictures,
    /// The picture each scene file shows in the Content panel: its map's,
    /// when it has one. The open scene's is not kept, as it can change.
    pub scene_pictures: HashMap<String, Option<PathBuf>>,
    /// The scene file whose picture is known to show all of it.
    pictured: PathBuf,
    /// The scene was still building when its picture was taken.
    picture_due: bool,
    /// How many frames in a row the scene has been complete.
    complete: u8,
    /// When the fly speed last changed, in egui's seconds, for the meter
    /// that shows it and fades away.
    pub speed_shown: Option<f64>,
    /// When the lens last changed (Alt and the wheel), for its meter.
    pub lens_shown: Option<f64>,
    /// The sun is being turned with its shortcut held: one step of the
    /// history until it is let go, though no button is down.
    pub sun_turning: bool,
    /// The sun's dome shows without the key held, for pictures.
    pub sun_preview: bool,
    /// Mirror the selected character's pose once she is built, for
    /// pictures.
    pub mirror_pending: bool,
    /// `--bake-pose`: bake the animation once the character is built.
    pub bake_pending: bool,
    /// `--save-pose`: save the pose once the character is built.
    pub save_pose_pending: bool,
    /// `--ik-move`: targets to move once the character is built.
    pub ik_pending: Vec<(usize, glam::Vec3)>,
    pub ik_wanted: bool,
    /// The bone the Pose page shows, by name.
    pub pose_bone: Option<String>,
    /// Whether Forward kinematics is open in the Pose palette, showing its
    /// parts.
    pub fk_open: bool,
    /// The Pose palette's Inverse kinematics category is open.
    pub ik_open: bool,
    /// The IK target chosen for the gizmo, by its place in the layer.
    pub pose_ik: Option<usize>,
    /// What the Timeline's rows are searched by.
    pub timeline_search: String,
    /// The project that is open; `Project::none()` while the project
    /// selector shows.
    pub project: Project,
    /// The project selector, while it shows in place of the editor.
    pub selector: Option<Selector>,
    /// The object that was just added: the camera goes to it once the
    /// viewport has something of it to look at.
    pub focus_pending: Option<ObjectId>,
    /// Characters to set on the map's floor once its meshes are there,
    /// where it puts them: the map just came, or they did.
    pub settle: Vec<ObjectId>,
    /// Where the default character of the project being made will stand.
    stage: Option<Setting>,
    /// The maps that the scenes of a template still wait for.
    scenery: Vec<crate::templates::TemplateMap>,
    /// The scene being edited, with the selection and the undo history.
    pub doc: Document,
    /// The scene as it was last saved, to tell unsaved changes by.
    pub(crate) saved: Scene,
    /// The game's files, opened with the project's mods.
    pub games: Games,
    /// The game, while it plays in the viewport.
    pub game: Option<crate::game::Game>,
    /// The game's own window, while it is open.
    pub popup: Option<crate::popup::Popup>,
    /// This is that window: the game is all there is.
    pub own_window: bool,
    /// Whether the project at a path has a story, and when that was seen.
    pub story_seen: Option<(PathBuf, f64, bool)>,
    /// The folder of the game's saves, in place of its own in the data
    /// folder.
    pub saves_in: Option<PathBuf>,
    /// The work that runs off the window's thread.
    pub jobs: Jobs,
    /// The project that is still opening, while its screen shows.
    pub opening: Option<Opening>,
    /// The mods folder the content is being opened with, by a job.
    content_pending: Option<PathBuf>,
    /// The mods folder the content could not be opened with.
    content_failed: Option<PathBuf>,
    /// Imports whose mods are being copied.
    importing: usize,
    /// The package work that shows as a job.
    package_job: Option<crate::jobs::Tracker>,
    /// The news of the home page.
    pub news: Vec<rk_packages::news::Post>,
    /// The user's installed packages, with their windows.
    pub packages: crate::packages::Packages,
    /// The question that is open over the window.
    pub modal: Option<Modal>,
    /// The card pictures of the character being saved.
    pub pictures: crate::save_character::Pictures,
    /// The system file dialog that is open.
    pub picker: Option<Picker>,
    /// The project that is written to the file being picked.
    exporting: Option<PathBuf>,
    /// Cards waiting to be imported, one after the other.
    pub imports: VecDeque<Import>,
    /// The Maps library, while it is open.
    pub map_library: Option<crate::map_library::Shelf>,
    /// The Voice lines library, while it is open.
    pub game_voices: Option<crate::game_voices::VoiceShelf>,
    /// The game's voice lines, once read, and the content they were read
    /// from.
    pub game_voice_index: Option<(PathBuf, std::sync::Arc<rk_chara::game_voices::GameVoiceIndex>)>,
    /// The install's English for the voice lines.
    pub translations: crate::translations::Job,
    /// The editor runs from a script: it asks nothing and leaves the
    /// user's settings as they are.
    pub scripted: bool,
    /// A newer Renkatsu on GitHub, when the check at start found one.
    pub update: Option<rk_packages::update::Release>,
    /// Install Update at work, or stopped with why.
    pub updating: Option<crate::self_update::Updating>,
    /// The updated program to start once Renkatsu has quit.
    pub restart_into: Option<PathBuf>,
    /// What the Timeline and its slider remember.
    pub anim: crate::timeline::Anim,
    /// Playing a sequence with keys starts over at its end.
    pub loop_sequence: bool,
    /// The character whose keys play alone, and where they are.
    pub solo: Option<ObjectId>,
    pub solo_time: f32,
    /// The window may close.
    pub quit: bool,
    /// What was just done, said in the status bar for a moment.
    pub said: Option<Said>,
    /// The card imported last, offered for the scene by a notice: its
    /// name, its file and since when.
    pub offered: Option<(String, PathBuf, std::time::Instant)>,
    /// The status bar's Console switch was clicked.
    pub console_asked: bool,
    /// The Console is among the docked panels.
    pub console_open: bool,
    /// What Isolate hid, to show again when it is chosen again.
    pub isolated: Vec<ObjectId>,
    /// Folders whose content is folded away in the Outliner.
    pub folded: HashSet<ObjectId>,
    /// The whole scene is folded away in the Outliner.
    pub scene_folded: bool,
    /// The object being renamed in the Outliner, with the text so far.
    pub renaming: Option<(ObjectId, String)>,
    /// The Content panel was asked for and should come to the front.
    pub show_content: bool,
    /// Something asked for the Timeline: it is opened if it is not shown,
    /// and brought forward.
    pub show_timeline: bool,
    /// A section of Properties was asked for: Properties comes forward,
    /// and the section opens and scrolls into view.
    pub show_section: Option<usize>,
    /// The folder open in the Content panel, relative to the project: one
    /// of the project's folders or a folder the user made below one.
    pub subfolder: String,
    /// The folders opened before and after the open one, for the mouse's
    /// back and forward buttons.
    pub folder_back: Vec<String>,
    pub folder_forward: Vec<String>,
    /// The file or folder being renamed in the Content panel, with the
    /// text so far.
    pub content_renaming: Option<(String, String)>,
    /// The renaming in Content started in the folder tree.
    pub renaming_in_tree: bool,
    /// The panel last used, which keys such as F2 act in.
    pub focus: crate::panels::Panel,
    /// The file or folder that was copied or cut in the Content panel,
    /// and whether it was cut.
    pub clipboard: Option<(String, bool)>,
    /// The objects that were copied in the Outliner.
    pub scene_clipboard: crate::scene::Copied,
    /// The window that imports animations, while it shows.
    pub importer: Option<crate::anim_import::Importer>,
    /// An H position dropped on a character, while a list asks who plays
    /// the other half.
    pub pair_pick: Option<crate::pair_drop::Pending>,
    /// The project's characters, for the Content panel.
    pub library: Library,
    pub log: Log,

    /// Index into `modes::MODES`.
    pub mode: usize,
    /// The active tool of each mode, counted through its sections.
    pub mode_tool: [usize; 7],
    /// The Select mode's filter: only characters, items, or lights and
    /// cameras (as `Kind::Light`) are picked; none picks anything.
    pub pick_filter: Option<Kind>,
    /// The active mode's tool palette is open.
    pub palette_open: bool,
    /// The palette stays open while working in the viewport.
    pub palette_pinned: bool,
    pub rail: Rail,
    /// Every viewport overlay is hidden.
    pub overlays_hidden: bool,
    /// The floating icons of lights and cameras are hidden (and
    /// not picked in the viewport).
    pub icons_hidden: bool,
    /// The viewport takes the place of all docked panels.
    pub maximised: bool,
    /// Index into `modes::TOOLS`.
    pub tool: usize,
    pub snap: bool,
    /// Selecting and the transform gizmos in the viewport.
    pub gizmo: crate::gizmo::Gizmos,
    /// What the play, pause and stop buttons set: whether the scene's
    /// time runs. Animations and physics both go by it.
    pub playback: Playback,
    /// Seconds the scene has played since it was last stopped.
    pub clock: f32,
    /// The sound engine: silent until the editor runs for a person, and
    /// then opening the speakers with the first sound.
    pub audio: rk_audio::Engine,
    /// What the sound engine was last told: whether the scene played, was
    /// paused or stopped, and the scene's sound settings (none before the
    /// first frame, so the first one tells them).
    audio_seen: (Playback, Option<crate::scene::SceneSound>),
    /// The output devices Preferences lists, read when it opens.
    pub audio_devices: Option<Vec<rk_audio::OutputDevice>>,
    /// The sound effects of the H animations that play.
    pub cues: crate::cues::Cues,
    /// The characters' voices.
    pub voices: crate::voices::Voices,
    /// The scene's own sound rows, as they play.
    pub scene_sound: crate::scene_sound::SceneSound,
    /// The window's time the sounds were last moved on at.
    audio_at: Option<f64>,

    /// Properties sections that are open.
    pub sections: [bool; 30],
    /// Expression presets: Renkatsu's own, then the plugins' from the game
    /// folder under each plugin's name; read when first shown.
    pub expressions: Option<(Vec<Preset>, Vec<PresetGroup>)>,
    /// The name a new expression preset is saved under.
    pub expression_name: String,
    /// The page of a character's Properties: the scene's settings, the
    /// card's profile or its likes.
    pub property_tab: usize,
    /// What each card says about its character, by the card on disk.
    profiles: std::collections::HashMap<PathBuf, Option<rk_chara::profile::Profile>>,
    /// The project's animations, for the Content panel and Properties.
    pub animations: crate::animations::Shelf,
    pub daytimes: crate::daytimes::Daytimes,
    pub daytime_menu: crate::daytime_menu::Menu,
    /// The time of day its page in Project Settings shows.
    pub daytime_page: crate::daytime_page::Page,
    pub daytime_list: Option<crate::daytime_list::List>,
    pub daytime_tab: crate::daytime_tab::Tab,

    pub scene_search: String,
    pub property_search: String,
    /// What is typed into the search of the menu that chooses a bone.
    pub bone_search: String,
    pub content_search: String,
    pub console_search: String,
    /// The story files being written in the Story panel.
    pub story: crate::editor::Story,
    /// The viewport is asked to come forward.
    pub show_viewport: bool,
    pub command_search: String,
    /// The project folder open in the Content panel, as an index into
    /// `project::FOLDERS`.
    pub folder: usize,
    /// The file selected in the Content panel, relative to the project.
    pub asset: Option<PathBuf>,
    /// Everything selected in the Content panel, with Ctrl and Shift
    /// clicks, relative to the project; `asset` is the last clicked.
    pub assets: Vec<String>,
    /// Console levels shown: information, warnings, errors.
    pub levels: [bool; 3],

    pub viewport_image: Option<TextureHandle>,
    /// The scene as the viewport draws it, when the window has a GPU
    /// device to draw with.
    pub live: Option<crate::live::Live>,
    /// The transport as the last frame saw it, to reset on a stop.
    pub last_playback: Playback,
    /// What surrounds the still picture, taken from its corner so that it
    /// reads as a viewport filled edge to edge.
    pub backdrop: Color32,
    /// The user's settings, saved when the Preferences window changes them.
    pub settings: crate::settings::Settings,
    /// Whether the window waits for the display, as chosen when it opened.
    pub vsync_at_start: bool,
    pub preferences_open: bool,
    /// The Project Settings window is open, at its page.
    pub project_settings_open: bool,
    pub project_settings_page: usize,
    /// The Add template window is open.
    pub add_template_open: bool,
    pub preferences_page: usize,
    /// The keys of every action: the defaults with the user's changes.
    pub keys: crate::keymap::Keymap,
    pub shortcuts_open: bool,
    /// Help, About Renkatsu is open.
    pub about_open: bool,
    pub shortcuts_search: String,
    /// The action and the place the Keyboard shortcuts window waits for
    /// keys for.
    pub key_capture: Option<(crate::keymap::Action, usize)>,
    /// The inputs shown in the viewport's corner.
    pub inputs: Vec<crate::keymap::Input>,
    /// The settings changed and wait to be written.
    pub settings_changed: bool,
    /// The folders folded away in the Content panel's tree; the project's
    /// own is the empty path.
    pub content_folded: HashSet<String>,
    /// Seconds per frame, smoothed, for the status bar.
    pub frame_time: f32,
}

/// Writes scripts with unsaved changes into a copy of their project.
fn write_scripts(project: &Project, edits: &[(String, String)]) -> Result<()> {
    for (rel, text) in edits {
        std::fs::write(project.root.join(rel), text)?;
    }
    Ok(())
}

impl State {
    /// The files and folders a Content action acts on: the whole selection
    /// when the chosen item is part of one, else the chosen item alone.
    /// Only the ones that can be changed.
    pub fn content_targets(&self) -> Vec<String> {
        let Some(asset) = self.asset.as_ref().map(|a| a.to_string_lossy().replace('\\', "/")) else {
            return Vec::new();
        };
        let all = if self.assets.len() > 1 && self.assets.contains(&asset) {
            self.assets.clone()
        } else {
            vec![asset]
        };
        all.into_iter().filter(|rel| crate::content::changeable(rel)).collect()
    }

    /// The kinds of physics In-Editor Simulation has off. The ones that
    /// move only while the scene plays stay as they hang when it stops
    /// (`live::Clock`).
    pub fn physics_still(&self) -> Vec<rk_chara::physics::Belongs> {
        // A game shows all that moves.
        if self.game.is_some() {
            return Vec::new();
        }
        rk_chara::physics::Belongs::ALL
            .into_iter()
            .zip(self.settings.simulation.physics())
            .filter(|(_, runs)| *runs == crate::settings::Runs::Off)
            .map(|(belongs, _)| belongs)
            .collect()
    }

    /// Hands the face shots the Content panel asked for to their thread,
    /// with the content the cards are built from.
    pub fn take_face_shots(&mut self) {
        if self.library.wanted.is_empty() {
            return;
        }
        // The shots wait for the content, which a job opens.
        let Some(game) = self.content() else {
            return;
        };
        let wanted = std::mem::take(&mut self.library.wanted);
        let backdrop = self.library.backdrop;
        let Some(mugshots) = self.library.mugshots.as_mut() else {
            return;
        };
        for (card, shot) in wanted {
            mugshots.ask(&card, game.clone(), shot, backdrop);
        }
    }

    /// What a project's card says about its character, read once.
    pub fn profile(&mut self, card: &Path) -> Option<rk_chara::profile::Profile> {
        let path = self.project.resolve(card);
        self.profiles
            .entry(path)
            .or_insert_with_key(|path| {
                let card = rk_chara::import::Card::load(path).ok()?;
                Some(card.profile())
            })
            .clone()
    }

    /// The content characters are built from, when it is open. A job
    /// opens it; a scripted run opens it here and waits.
    pub fn content(&mut self) -> Option<std::sync::Arc<rk_vfs::Game>> {
        let mods = self.project.mods_dir();
        if self.scripted {
            return self.games.shared(&mods).ok();
        }
        self.games.ready(&mods)
    }

    /// Whether the project's content is known not to open.
    pub fn content_failed(&self) -> bool {
        self.content_failed.as_deref() == Some(self.project.mods_dir().as_path())
    }

    /// Moves the background work on, once a frame at the window's time
    /// `now`: takes in what finished, and starts what the project needs.
    pub fn tick(&mut self, now: f64) {
        for apply in self.jobs.poll(now) {
            // What a job brings goes into the scene being edited, not into
            // the copy a game plays on.
            let mut game = self.game.take();
            if let Some(game) = game.as_mut() {
                game.swap(self);
            }
            apply(self);
            if let Some(game) = game.as_mut() {
                game.swap(self);
            }
            self.game = game;
        }
        self.want_content();
        self.track_packages();
        self.advance_opening();
        self.first_picture();
        self.sync_sound();
        // With no device open the sounds play on unheard, so that lines
        // end and mouths move as they would out loud. A scripted picture
        // holds them where its start put them, as it holds the scene.
        if let Some(then) = self.audio_at.replace(now) {
            if !self.scripted {
                self.audio.advance((now - then).max(0.0) as f32);
            }
        }
    }

    /// Tells the sound engine what changed since the last frame: the play
    /// controls (pause holds every sound, stop ends them, loops too) and
    /// the scene's switch and volumes. By the state each frame rather than
    /// by the button pressed, as the playback is set in more places than
    /// the buttons; scrubbing changes neither and starts nothing.
    pub(crate) fn sync_sound(&mut self) {
        if let Some(note) = self.audio.poll() {
            self.log.warn(note);
        }
        let game = self.game.as_ref().map(crate::game::Game::paused);
        let run = if game == Some(false) || crate::timeline::time::playing(self) {
            Playback::Playing
        } else {
            self.playback
        };
        let mut sound = self.doc.scene().sound;
        sound.play &= game.is_none() || self.settings.game_sound;
        if let Some(game) = &self.game {
            game.loud(&mut sound);
        }
        let (was_run, was_sound) = self.audio_seen;
        if Some(sound) != was_sound {
            self.audio.set_enabled(sound.play);
            self.audio.set_volumes(sound.volumes());
            self.audio.set_placement(sound.placement.mixer());
        }
        if run != was_run {
            match run {
                Playback::Playing => self.audio.resume_all(),
                Playback::Paused => self.audio.pause_all(),
                Playback::Stopped => {
                    self.audio.stop_all();
                    self.audio.resume_all();
                }
            }
        }
        self.audio_seen = (run, Some(sound));
    }

    /// Has the content of the open project opened by a job, unless it is
    /// open, on its way or known to fail.
    fn want_content(&mut self) {
        if self.project.is_none() || self.scripted {
            return;
        }
        let mods = self.project.mods_dir();
        let same = |known: &Option<PathBuf>| known.as_deref() == Some(mods.as_path());
        if self.games.ready(&mods).is_some() || same(&self.content_pending) || same(&self.content_failed) {
            return;
        }
        self.content_pending = Some(mods.clone());
        // While a project opens its screen lists the content.
        let show = if self.opening.is_some() {
            Show::Quiet
        } else {
            Show::Notice
        };
        let theirs = mods.clone();
        self.jobs.spawn(
            "Opening the content",
            show,
            move |_| rk_vfs::Game::open_user(&[theirs]).map(std::sync::Arc::new),
            move |st: &mut State, result| {
                if st.content_pending.as_deref() == Some(mods.as_path()) {
                    st.content_pending = None;
                }
                // The project may have changed while the content opened.
                if st.project.is_none() || st.project.mods_dir() != mods {
                    return;
                }
                match result {
                    Ok(game) => st.games.install(&mods, game),
                    Err(e) => {
                        st.log.error(format!("The content could not be opened: {e:#}"));
                        st.content_failed = Some(mods);
                    }
                }
            },
        );
    }

    /// Shows the work on a package, which has a thread of its own, as a
    /// job: its stage, its bytes, and a way to stop it.
    fn track_packages(&mut self) {
        let Some((name, task)) = self.packages.task() else {
            if let Some(job) = self.package_job.take() {
                let ended = match &self.packages.note {
                    Some((text, true)) => Err(text.clone()),
                    Some((text, false)) => {
                        job.progress.step(text);
                        Ok(())
                    }
                    None => Ok(()),
                };
                job.end(ended);
            }
            return;
        };
        if self.package_job.is_none() {
            let name = name.to_owned();
            self.package_job = Some(self.jobs.track(&name, Show::Notice));
        }
        if let Some(job) = &self.package_job {
            let (stage, done, total) = task.progress();
            job.progress.step(stage.label());
            job.progress.set_bytes(done.min(total), total);
            if job.progress.cancelled() {
                task.cancel();
            }
        }
    }

    /// Starts the loading screen of a project that was just adopted.
    pub fn begin_opening(&mut self) {
        if self.scripted || self.project.is_none() {
            return;
        }
        let mut opening = Opening::new(&self.project.file.name, self.jobs.wake.clone());
        if let (Some(ctx), true) = (&self.jobs.wake, self.settings.loading_picture) {
            opening.show(self.project.picture().as_deref(), ctx);
        }
        self.opening = Some(opening);
    }

    /// Moves the opening of a project on: the content, its characters
    /// and their first draw. The editor shows when all of it is there.
    fn advance_opening(&mut self) {
        let Some(mut opening) = self.opening.take() else { return };
        if opening.pictured {
            self.opening = Some(opening);
            return;
        }
        if opening.progress.cancelled() {
            self.show_selector();
            return;
        }
        let mods = self.project.mods_dir();
        let failed = self.content_failed.as_deref() == Some(mods.as_path());
        let ready = self.games.ready(&mods).is_some();
        if ready && opening.content.is_none() {
            opening.content = Some(opening.started.elapsed().as_secs_f32());
        }
        let content = match (opening.content, failed) {
            (Some(took), _) => (Stage::Done, format!("{took:.1} s")),
            (None, true) => (Stage::Failed, String::new()),
            (None, false) => (Stage::Running, String::new()),
        };
        let mut items = vec![Item {
            name: "Content".to_owned(),
            stage: content.0,
            note: content.1,
        }];
        let mut step = "Opening the content".to_owned();

        // Cards still on their way into the project.
        let importing = !self.imports.is_empty() || self.importing > 0 || self.modal.is_some();
        let mut building = false;
        let mut uploads = 0;
        if let Some(live) = self.live.as_mut() {
            live.show_builds = Show::Quiet;
            let clock = crate::live::Clock {
                time: self.clock,
                ..crate::live::Clock::stopped()
            };
            let scene = self.doc.scene();
            live.follow(
                scene,
                &self.project,
                &mut self.games,
                &mut self.jobs,
                clock,
                &mut self.log,
            );
            // The draw sends the textures to the GPU, a few a frame, and
            // makes what the first frame of the editor would wait for.
            if let Err(e) = live.paint(scene, [64, 64], [0.22, 0.22, 0.23, 1.0]) {
                self.log.error(format!("The viewport could not be drawn: {e:#}"));
            }
            uploads = live.uploads_left();
            // Only the first map of a scene shows.
            let has_map = |o: &&crate::scene::Object| matches!(&o.content, Content::Map { map, .. } if !map.as_os_str().is_empty());
            let map = scene.objects().iter().find(has_map).map(|o| o.id);
            let loads = |o: &&crate::scene::Object| o.kind() == Kind::Character || Some(o.id) == map;
            for object in scene.objects().iter().filter(loads) {
                use crate::live::Progress as Built;
                let (stage, note) = match live.progress(object.id) {
                    Built::Ready(took) => (Stage::Done, format!("{took:.1} s")),
                    Built::Failed => (Stage::Failed, String::new()),
                    Built::Waiting if failed => (Stage::Failed, String::new()),
                    Built::Waiting => (Stage::Waiting, String::new()),
                    Built::Building | Built::Uploading => (Stage::Running, String::new()),
                };
                if stage == Stage::Running || stage == Stage::Waiting {
                    if !building {
                        step = format!("Loading {}", object.name);
                    }
                    building = true;
                }
                items.push(Item {
                    name: object.name.clone(),
                    stage,
                    note,
                });
            }
            if ready && !building && !importing {
                opening.drawn = true;
            }
        } else {
            opening.drawn = ready || failed;
        }
        if ready && importing && !building {
            step = "Preparing the scene".to_owned();
        }
        let waiting = importing || building || !(ready || failed);
        items.push(Item {
            name: "Viewport".to_owned(),
            stage: match (opening.drawn, waiting) {
                (true, _) => Stage::Done,
                (false, true) => Stage::Waiting,
                (false, false) => Stage::Running,
            },
            note: if uploads > 0 {
                format!("{uploads} textures")
            } else {
                String::new()
            },
        });
        let done = items.iter().filter(|i| i.stage == Stage::Done).count();
        // The bar: each part by how far it is.
        let characters = items.len() - 2;
        let built = items[1..=characters]
            .iter()
            .filter(|i| matches!(i.stage, Stage::Done | Stage::Failed))
            .count();
        opening.textures = opening.textures.max(uploads);
        let [content, people, viewport] = &opening.parts;
        content.set(u64::from(ready || failed), 1);
        if characters == 0 {
            people.set(u64::from(ready || failed), 1);
        } else {
            people.set(built as u64, characters as u64);
        }
        if opening.drawn {
            viewport.set(1, 1);
        } else {
            viewport.set((opening.textures - uploads) as u64, opening.textures.max(1) as u64);
        }
        opening.progress.set(done as u64, items.len() as u64);
        opening.progress.set_items(items);
        opening.progress.step(&step);
        if (opening.drawn || failed) && !waiting {
            if let Some(live) = self.live.as_mut() {
                live.show_builds = Show::Notice;
            }
            return;
        }
        self.opening = Some(opening);
    }

    /// Reads the news and the newest release: what the cache has at
    /// once, and what GitHub says by a job when the cache is old. Nothing
    /// waits for the answer.
    pub fn fetch_feed(&mut self) {
        use rk_packages::news::{Cache, Wanted};
        let wanted = Wanted {
            news: self.settings.show_news,
            updates: self.settings.check_updates,
        };
        if !wanted.news {
            self.news.clear();
        }
        if self.scripted || !(wanted.news || wanted.updates) {
            return;
        }
        const RUNNING: &str = env!("CARGO_PKG_VERSION");
        let now = crate::settings::now();
        let file = Cache::file();
        let mut cache = Cache::load(&file);
        let feed = cache.feed(wanted, RUNNING, now);
        self.news = feed.posts;
        self.update = feed.update.or(self.update.take());
        self.jobs.spawn(
            "News",
            Show::Quiet,
            move |_| {
                if cache.refresh(wanted, now) {
                    // A cache that cannot be written is asked for again.
                    let _ = cache.save(&file);
                }
                Ok(cache.feed(wanted, RUNNING, now))
            },
            |st: &mut State, result| {
                let Ok(feed) = result else { return };
                if st.settings.show_news {
                    st.news = feed.posts;
                }
                if let Some(release) = feed.update.filter(|_| st.settings.check_updates) {
                    if st.update.as_ref() != Some(&release) {
                        st.log
                            .info(format!("Renkatsu {} is out: {}", release.version, release.url));
                    }
                    st.update = Some(release);
                }
            },
        );
    }

    /// The editor on a project and its scene.
    pub fn new(project: Project, scene: Scene) -> Self {
        let mut st = State {
            title_bar: TitleBar::A,
            map_scroll: None,
            map_pictures: crate::map_library::Pictures::default(),
            scene_pictures: HashMap::new(),
            pictured: PathBuf::new(),
            picture_due: false,
            complete: 0,
            speed_shown: None,
            lens_shown: None,
            sun_turning: false,
            sun_preview: false,
            mirror_pending: false,
            bake_pending: false,
            save_pose_pending: false,
            ik_pending: Vec::new(),
            ik_wanted: false,
            pose_bone: None,
            fk_open: false,
            ik_open: false,
            pose_ik: None,
            timeline_search: String::new(),
            library: Library::new(&project),
            project,
            selector: None,
            focus_pending: None,
            settle: Vec::new(),
            stage: None,
            scenery: Vec::new(),
            saved: scene.clone(),
            doc: Document::new(scene),
            games: Games::default(),
            game: None,
            popup: None,
            own_window: false,
            story_seen: None,
            saves_in: None,
            jobs: Jobs::default(),
            opening: None,
            content_pending: None,
            content_failed: None,
            importing: 0,
            package_job: None,
            news: Vec::new(),
            packages: crate::packages::Packages::new(),
            modal: None,
            pictures: Default::default(),
            picker: None,
            exporting: None,
            imports: VecDeque::new(),
            map_library: None,
            game_voices: None,
            game_voice_index: None,
            translations: Default::default(),
            scripted: false,
            update: None,
            updating: None,
            restart_into: None,
            anim: Default::default(),
            loop_sequence: true,
            solo: None,
            solo_time: 0.0,
            quit: false,
            said: None,
            offered: None,
            console_asked: false,
            console_open: false,
            isolated: Vec::new(),
            folded: HashSet::new(),
            scene_folded: false,
            renaming: None,
            show_content: false,
            show_timeline: false,
            show_section: None,
            subfolder: project::FOLDERS[0].to_owned(),
            folder_back: Vec::new(),
            folder_forward: Vec::new(),
            content_renaming: None,
            renaming_in_tree: false,
            focus: crate::panels::Panel::Viewport,
            clipboard: None,
            scene_clipboard: Default::default(),
            importer: None,
            pair_pick: None,
            log: Log::new(),
            mode: 0,
            mode_tool: [0, 0, 1, 0, 0, 0, 0],
            pick_filter: None,
            palette_open: false,
            palette_pinned: true,
            rail: Rail::Named,
            overlays_hidden: false,
            icons_hidden: false,
            maximised: false,
            tool: 0,
            snap: true,
            gizmo: Default::default(),
            playback: Playback::Stopped,
            clock: 0.0,
            audio: rk_audio::Engine::null(),
            audio_seen: (Playback::Stopped, None),
            audio_devices: None,
            cues: Default::default(),
            voices: Default::default(),
            scene_sound: Default::default(),
            audio_at: None,
            expressions: None,
            expression_name: String::new(),
            sections: [
                true, true, true, false, true, true, true, true, true, true, true, true, true, true, true, true, true,
                true, true, true, true, false, true, true, true, true, true, true, true, true,
            ],
            property_tab: 0,
            profiles: Default::default(),
            animations: Default::default(),
            daytimes: Default::default(),
            daytime_menu: Default::default(),
            daytime_page: Default::default(),
            daytime_list: None,
            daytime_tab: Default::default(),
            scene_search: String::new(),
            property_search: String::new(),
            bone_search: String::new(),
            content_search: String::new(),
            console_search: String::new(),
            story: Default::default(),
            show_viewport: false,
            command_search: String::new(),
            folder: 0,
            asset: None,
            assets: Vec::new(),
            levels: [true; 3],
            viewport_image: None,
            live: None,
            last_playback: Playback::Stopped,
            backdrop: Color32::from_rgb(0x0f, 0x0f, 0x0f),
            settings: Default::default(),
            vsync_at_start: true,
            preferences_open: false,
            project_settings_open: false,
            project_settings_page: 0,
            add_template_open: false,
            preferences_page: 0,
            keys: Default::default(),
            shortcuts_open: false,
            about_open: false,
            shortcuts_search: String::new(),
            key_capture: None,
            inputs: Vec::new(),
            settings_changed: false,
            content_folded: HashSet::new(),
            frame_time: 0.0,
        };
        st.read_daytimes();
        st
    }

    /// The kind and name of the selected object.
    pub fn selection(&self) -> Option<(Kind, String)> {
        self.doc.selection().map(|o| (o.kind(), o.name.clone()))
    }

    /// Carries out a command on the scene.
    /// Attaches objects to another object, or to a bone of a character
    /// by the bone's name. They stay where they are.
    pub fn attach(&mut self, ids: &[ObjectId], to: ObjectId, bone: Option<&str>) {
        let ids: Vec<ObjectId> = ids.iter().copied().filter(|id| *id != to).collect();
        // Where the bone is now; a character that is not built yet has
        // its bones at its origin until it is.
        let pose = bone.map(|name| {
            let live = self.live.as_ref();
            (name, live.and_then(|l| l.bone(to, name)).unwrap_or_default())
        });
        if self.doc.attach(&ids, to, pose) > 0 {
            self.folded.remove(&to);
        }
    }

    /// Snaps a character onto another, as an H animation wants them.
    /// The cards of those snapped together that play the parts of one H
    /// animation over the same time become groups, one position each: one
    /// step of the history with the snap.
    pub fn snap(&mut self, id: ObjectId, to: ObjectId) {
        self.snap_along(id, to);
        self.doc.end_gesture();
    }

    /// As [`State::snap`], within the step of the history that is open.
    pub fn snap_along(&mut self, id: ObjectId, to: ObjectId) {
        let mut sequence = self.doc.scene().sequence.clone();
        if crate::timeline::cards::group_halves(self, &mut sequence, id, to) {
            self.doc.edit_sequence(sequence, true);
        }
        if self.doc.snap(id, to) {
            self.folded.remove(&to);
        }
    }

    /// Drops each selected object straight down onto the first surface
    /// below its lowest point: a character lands by its feet. One step
    /// of the history.
    fn snap_to_floor(&mut self) {
        use crate::surface::{floor_below, Surface};
        let scene = self.doc.scene();
        let live = self.live.as_ref();
        let mut dropped = Vec::new();
        for id in self.doc.selected_all() {
            let Some(mut object) = scene.get(id).cloned() else {
                continue;
            };
            let origin = scene.world(id).w_axis.truncate();
            let lowest = live.and_then(|l| l.lowest(id)).unwrap_or(origin);
            // Everything but the object itself and what goes with it.
            let others = live.map(|l| l.surface(scene, scene.subtree(id)));
            let surfaces: Vec<&dyn Surface> = others.iter().map(|s| s as &dyn Surface).collect();
            let ground = (!live.is_some_and(|l| l.on_map())).then_some(0.0);
            let Some(floor) = floor_below(lowest, &surfaces, ground) else {
                continue;
            };
            let fall = floor - lowest.y;
            let landed = scene
                .parent_world(id)
                .inverse()
                .transform_point3(origin + glam::Vec3::Y * fall);
            if landed.is_finite() {
                object.transform.position = crate::scene::clean(landed);
                dropped.push(object);
            }
        }
        for object in dropped {
            self.doc.edit(object, true);
        }
        self.doc.end_gesture();
    }

    pub fn run(&mut self, command: Command) {
        if self.game.is_some() {
            self.say("Stop the game first");
            return;
        }
        let selected = self.doc.selected;
        match command {
            Command::Undo => {
                self.doc.undo();
            }
            Command::Redo => {
                self.doc.redo();
            }
            Command::Delete => {
                let all = self.doc.selected_all();
                self.doc.delete_many(&all);
            }
            Command::Duplicate => {
                if let Some(id) = selected {
                    self.focus_pending = self.doc.duplicate(id);
                }
            }
            Command::ToggleHidden => {
                if let Some(id) = self.doc.selection().map(|o| o.id) {
                    let all = self.doc.selected_all();
                    self.doc.switch(&all, !self.doc.visible(id));
                }
            }
            Command::Copy => {
                if let Some(id) = selected {
                    self.scene_clipboard = self.doc.copy(id);
                }
            }
            Command::Cut => {
                if let Some(id) = selected {
                    self.scene_clipboard = self.doc.cut(id);
                }
            }
            Command::Paste => {
                let copied = self.scene_clipboard.clone();
                if let Some(id) = self.doc.paste(&copied) {
                    self.unfold_to(id);
                    self.focus_pending = Some(id);
                }
            }
            Command::Unparent => {
                let all = self.doc.selected_all();
                self.doc.place_many(&all, crate::scene::Place::Into(None));
            }
            Command::Attach(to, bone) => {
                let all = self.doc.selected_all();
                self.attach(&all, to, bone.as_deref());
            }
            Command::AttachToLast => {
                if let [rest @ .., last] = &self.doc.selected_all()[..] {
                    self.attach(rest, *last, None);
                }
            }
            Command::SnapToFloor => self.snap_to_floor(),
            Command::AddChildFolder => {
                let inside = self.doc.selection().filter(|o| o.kind() == Kind::Folder).map(|o| o.id);
                let id = self.doc.add_in("Folder", Content::Folder, inside);
                self.unfold_to(id);
                self.renaming = self.doc.scene().get(id).map(|o| (id, o.name.clone()));
            }
            Command::SelectChildren => {
                if let Some(id) = selected {
                    let children = self.doc.scene().children(Some(id));
                    if !children.is_empty() {
                        self.folded.remove(&id);
                        self.doc.select_many(&children);
                    }
                }
            }
            Command::Focus => {
                self.focus_pending = selected.and_then(|id| focus_target(self.doc.scene(), id));
            }
            Command::ShowInContent => {
                let file = selected
                    .and_then(|id| self.doc.scene().get(id))
                    .and_then(|o| match &o.content {
                        Content::Character { card, .. } => Some(card.clone()),
                        Content::Map { map, .. } => Some(map.clone()),
                        _ => None,
                    });
                if let Some(file) = file {
                    self.show_file(file);
                }
            }
            Command::HideOthers => {
                let others = self.others();
                self.doc.set_visible_many(&others, false);
            }
            Command::Isolate => {
                // What it hid and is still hidden: an undo may have shown it.
                let hidden: Vec<ObjectId> = std::mem::take(&mut self.isolated)
                    .into_iter()
                    .filter(|id| self.doc.scene().get(*id).is_some_and(|o| !o.visible))
                    .collect();
                if hidden.is_empty() {
                    let others = self.others();
                    let hiding: Vec<ObjectId> = others
                        .into_iter()
                        .filter(|id| self.doc.scene().get(*id).is_some_and(|o| o.visible))
                        .collect();
                    if self.doc.set_visible_many(&hiding, false) {
                        self.isolated = hiding;
                    }
                    self.focus_pending = selected.and_then(|id| focus_target(self.doc.scene(), id));
                } else {
                    self.doc.set_visible_many(&hidden, true);
                }
            }
            Command::File(op) => self.file_op(op),
            Command::Rename => {
                // In Content, the file or folder chosen there (a map is not
                // renamed, as its menu says), or with none chosen the open
                // folder, in the tree; elsewhere the selected object.
                let asset = self.asset.as_ref().map(|a| a.to_string_lossy().replace('\\', "/"));
                let in_content = self.focus == crate::panels::Panel::Content;
                let is_map = |rel: &str| rel.to_lowercase().ends_with(&format!(".{}", crate::maps::EXTENSION));
                match asset {
                    Some(rel) if in_content && content::changeable(&rel) && !is_map(&rel) => {
                        let name = content::stem(&rel).to_owned();
                        self.content_renaming = Some((rel, name));
                        self.renaming_in_tree = false;
                    }
                    None if in_content && content::changeable(&self.subfolder) => {
                        let open = self.subfolder.clone();
                        let name = content::leaf(&open).to_owned();
                        self.content_renaming = Some((open, name));
                        self.renaming_in_tree = true;
                    }
                    _ if in_content => {}
                    _ => self.renaming = self.doc.selection().map(|o| (o.id, o.name.clone())),
                }
            }
            Command::Add(Kind::Map) => self.open_map_library(),
            Command::Add(kind) => {
                if let Some(content) = Content::of_kind(kind) {
                    let name = match kind {
                        Kind::Folder => "Folder",
                        Kind::Light => "Light",
                        Kind::Camera => "Camera",
                        Kind::Flag => "Flag",
                        _ => "Item",
                    };
                    let id = self.doc.add(name, content);
                    self.unfold_to(id);
                    self.focus_pending = Some(id);
                }
            }
            Command::AddContent(content) => {
                let id = self.doc.add(content.label(), content);
                self.unfold_to(id);
                self.focus_pending = Some(id);
            }
            Command::AddCard(card) => self.add_card(card),
            Command::SaveCharacter(id) => {
                self.modal = crate::save_character::open(self, id).map(Modal::SaveCharacter);
            }
            Command::AddMap(file) => self.add_map(file),
            Command::MapLibrary => self.open_map_import(),
            Command::GameVoices => self.game_voices = Some(crate::game_voices::VoiceShelf::open(self)),
            Command::Animate(animation) => {
                let character = |o: &crate::scene::Object| matches!(o.content, Content::Character { .. });
                if let Some(id) = self.doc.selection().filter(|o| character(o)).map(|o| o.id) {
                    self.doc.set_animation(id, self.clock, animation, false);
                }
            }
            Command::LoadPose(rel) => self.load_pose(&rel),
            Command::PutOn(rel) => self.put_on(&rel),
            Command::SavePose => self.save_pose(),
            Command::SaveKeys => self.save_keys(),
            Command::LoadKeys(rel) => self.load_keys(&rel),
            Command::Save => {
                self.save();
            }
            Command::SaveScript => {
                if self.save_scripts(false) {
                    self.say("Saved");
                }
            }
            command @ (Command::OpenScript(_) | Command::ShowProblem(..)) => {
                let opened = match &command {
                    Command::ShowProblem(rel, line) => self.story.open_at(&self.project, rel, *line),
                    Command::OpenScript(rel) => self.story.open(&self.project, rel),
                    _ => Ok(()),
                };
                match opened {
                    Ok(()) => {
                        self.story.asked = true;
                        self.maximised = false;
                        self.focus = crate::panels::Panel::Story;
                    }
                    Err(e) => self.log.error(format!("The script could not be opened: {e:#}")),
                }
            }
            Command::DeleteFiles(items) => {
                let (scenes, rest): (Vec<String>, Vec<String>) =
                    items.into_iter().partition(|i| content::top(i) == project::SCENES);
                for rel in rest {
                    self.file_op(FileOp::Delete(rel));
                }
                if !scenes.is_empty() {
                    self.modal = Some(Modal::DeleteScenes(scenes));
                }
            }
            // The rest need the window, and go through `ask`.
            Command::SaveAs
            | Command::NewProject
            | Command::ImportProject
            | Command::ExportProject
            | Command::OpenProject(_)
            | Command::OpenScene(_)
            | Command::NewScene
            | Command::AddTemplate(_)
            | Command::ImportCard
            | Command::ImportOutfit
            | Command::AddFromCard
            | Command::ImportFromPackage
            | Command::ImportAnimations
            | Command::ImportAnimationFile
            | Command::ImportMapFile
            | Command::ImportSoundFile
            | Command::Packages
            | Command::ProjectSelector
            | Command::SetIcon
            | Command::Quit => {}
        }
        if self
            .renaming
            .as_ref()
            .is_some_and(|(id, _)| self.doc.scene().get(*id).is_none())
        {
            self.renaming = None;
        }
    }

    /// Carries out a command that may open a dialog: the ones of the File
    /// menu. Every other command runs as it is.
    pub fn ask(&mut self, command: Command, ctx: &egui::Context) {
        crate::game::stop(self, command == Command::Quit);
        match command {
            Command::SaveAs => {
                let folder = self.project.root.parent().map(Path::to_owned).or_else(project::home);
                self.modal = Some(Modal::Project(ProjectForm {
                    save_as: true,
                    name: format!("{} copy", self.project.file.name),
                    folder: folder.unwrap_or_default(),
                    template: 0,
                    character: false,
                    map: false,
                    problem: None,
                }));
            }
            Command::ProjectSelector => self.request(After::Selector, ctx),
            Command::SetIcon => self.pick(Pick::Icon, None, ctx),
            Command::NewProject => self.request(After::New, ctx),
            Command::ImportProject => self.request(After::Import, ctx),
            Command::ExportProject => self.request(After::Export, ctx),
            // Open project goes through the project selector, which lists the
            // recent projects and can pick any other.
            Command::OpenProject(None) => self.request(After::Selector, ctx),
            Command::OpenProject(path) => self.request(After::Open(path), ctx),
            Command::OpenScene(rel) if rel == self.project.file.scene => {}
            Command::OpenScene(rel) => self.request(After::OpenScene(rel), ctx),
            Command::NewScene => self.request(After::NewScene, ctx),
            Command::AddTemplate(i) => self.request(After::AddTemplate(i), ctx),
            Command::Quit => self.request(After::Quit, ctx),
            Command::ImportOutfit => {
                let koikatsu = rk_core::Config::load().ok().map(|c| c.userdata().join("coordinate"));
                let outfits = koikatsu
                    .filter(|dir| dir.is_dir())
                    .or_else(|| Some(rk_chara::aicomi::default_dir().join("DefaultData/0/coordinate")));
                self.pick(Pick::Outfit, outfits, ctx);
            }
            Command::ImportCard | Command::AddFromCard => {
                let cards = rk_core::Config::load()
                    .ok()
                    .map(|c| c.userdata().join("chara").join("female"));
                let what = if command == Command::AddFromCard {
                    Pick::SceneCard
                } else {
                    Pick::Card
                };
                self.pick(what, cards, ctx);
            }
            Command::ImportFromPackage => self.packages.browse(rk_core::Config::load().ok().as_ref()),
            Command::ImportAnimations => self.importer = Some(crate::anim_import::Importer::new(None)),
            Command::ImportAnimationFile => self.pick(Pick::Animation, None, ctx),
            Command::ImportMapFile => self.pick(Pick::Map, None, ctx),
            Command::ImportSoundFile => self.pick(Pick::Sound, None, ctx),
            Command::Packages => self.packages.open = true,
            other => self.run(other),
        }
    }

    /// Whether the scene has changes that are not saved. The values its
    /// keys drive count as the keys say, wherever the playhead is.
    pub fn dirty(&self) -> bool {
        // While a game plays, the scene put aside for it.
        let (doc, saved) = match &self.game {
            Some(game) => game.edited(),
            None => (&self.doc, &self.saved),
        };
        if !doc.times.unsaved().is_empty() {
            return true;
        }
        match doc.driven_at() {
            Some(time) if crate::scene_keys::any(saved) => {
                let mut saved = saved.clone();
                crate::scene_keys::drive(&mut saved, time);
                *doc.scene() != saved
            }
            _ => doc.scene() != saved,
        }
    }

    /// Whether the scene or a script has changes that are not saved.
    pub fn unsaved(&self) -> bool {
        self.dirty() || self.story.unsaved().next().is_some()
    }

    /// Says in the status bar what could not be done.
    pub fn say_wrong(&mut self, text: impl Into<String>) {
        self.say(text);
        self.said.iter_mut().for_each(|s| s.wrong = true);
    }

    /// Says in the status bar what was just done.
    pub fn say(&mut self, text: impl Into<String>) {
        self.said = Some(Said {
            text: text.into(),
            since: std::time::Instant::now(),
            lines: self.log.lines.len(),
            wrong: false,
        });
    }

    /// The characters, items and maps that are neither in the selection
    /// nor above or below something in it.
    fn others(&self) -> Vec<ObjectId> {
        let scene = self.doc.scene();
        let kept = self.doc.selected_all();
        // Whether `to` is `at` or holds it.
        let holds = |to: ObjectId, mut at: ObjectId| loop {
            if at == to {
                break true;
            }
            match scene.get(at).and_then(|o| o.parent) {
                Some(parent) => at = parent,
                None => break false,
            }
        };
        scene
            .objects()
            .iter()
            .filter(|o| matches!(o.kind(), Kind::Character | Kind::Item | Kind::Map))
            .filter(|o| !kept.iter().any(|k| holds(o.id, *k) || holds(*k, o.id)))
            .map(|o| o.id)
            .collect()
    }

    /// Saves the scripts with changes: all of them, or the one shown.
    /// Returns whether it worked.
    pub fn save_scripts(&mut self, all: bool) -> bool {
        match self.story.save(&self.project, all) {
            Ok(()) => true,
            Err(e) => {
                self.log.error(format!("The story could not be saved: {e:#}"));
                false
            }
        }
    }

    /// Saves the scene, the scripts and the project. Returns whether it
    /// worked.
    pub fn save(&mut self) -> bool {
        if self.project.is_none() || self.game.is_some() {
            return false;
        }
        if !self.save_scripts(true) {
            return false;
        }
        let times = self.doc.times.unsaved();
        let wrong = crate::daytimes::write_all(&self.project.root, &times);
        match self.project.save_scene(self.doc.scene()) {
            Ok(()) => {
                if !times.is_empty() {
                    self.read_daytimes();
                }
                self.story.stale = true;
                self.scene_pictures.clear();
                self.saved = self.doc.scene().clone();
                self.log.info(format!("Saved {}", self.project.file.name));
                let all = wrong.is_empty();
                match all {
                    true => self.say("Saved"),
                    false => self.say_wrong("Saved, but not every time of day"),
                }
                wrong.into_iter().for_each(|w| self.log.error(w));
                self.take_picture();
                all
            }
            Err(e) => {
                self.log.error(format!("The project could not be saved: {e:#}"));
                false
            }
        }
    }

    /// Takes the picture of the scene that the project selector shows for
    /// the project, from the viewport's camera. Without a viewport, as in
    /// tests, the picture stays as it is. A scene that is still building
    /// gets another once it is complete.
    fn take_picture(&mut self) {
        let Some(live) = self.live.as_mut() else { return };
        if self.project.is_none() {
            return;
        }
        self.picture_due = !live.complete(self.doc.scene()) || self.importing > 0;
        self.pictured = match self.picture_due {
            true => PathBuf::new(),
            false => self.project.root.join(&self.project.file.scene),
        };
        let taken = live
            .snapshot(self.doc.scene(), project::THUMBNAIL_SIZE, [0.22, 0.22, 0.23, 1.0])
            .and_then(|pixels| self.project.set_thumbnail(&pixels));
        if let Err(e) = taken {
            self.log
                .warn(format!("The picture of the scene could not be saved: {e:#}"));
        }
    }

    /// Gives the saved scene its picture when it has none that shows all
    /// of it, once everything in it has been there for a few frames.
    fn first_picture(&mut self) {
        let scene = self.project.root.join(&self.project.file.scene);
        if self.project.is_none() || self.project.file.scene.is_empty() || self.pictured == scene {
            return;
        }
        let waits = self.opening.is_some() || self.selector.is_some() || self.game.is_some() || self.importing > 0;
        if waits || self.live.as_ref().is_none_or(|live| live.arriving()) || self.dirty() {
            self.complete = 0;
            return;
        }
        self.complete += 1;
        if self.complete < 10 {
            return;
        }
        self.complete = 0;
        if self.picture_due || !self.project.has_picture() {
            self.take_picture();
        }
        // What is still not there now has no file and will not come.
        self.picture_due = false;
        self.pictured = scene;
    }

    /// Whether the scene's picture is about to be taken, for which the
    /// frames have to go on.
    pub fn awaits_picture(&self) -> bool {
        self.complete > 0
    }

    /// The project is about to be left: when the scene is as it was saved,
    /// its picture is taken again, so that it shows characters that were
    /// still building at the save.
    fn leave(&mut self) {
        if !self.dirty() && self.live.as_ref().is_some_and(|live| live.has_characters()) {
            self.take_picture();
        }
    }

    /// Goes on with something unless unsaved changes stand in the way,
    /// when the user is asked about them first.
    fn request(&mut self, after: After, ctx: &egui::Context) {
        // The scripts stay as they are when only the scene changes.
        let stays = matches!(after, After::OpenScene(_) | After::NewScene | After::AddTemplate(_));
        let unsaved = if stays { self.dirty() } else { self.unsaved() };
        if unsaved && !self.scripted {
            self.modal = Some(Modal::Unsaved(after));
        } else {
            self.proceed(after, ctx);
        }
    }

    /// Goes on with what the unsaved changes held up.
    pub fn proceed(&mut self, after: After, ctx: &egui::Context) {
        match after {
            After::New => self.modal = Some(Modal::Project(self.new_form())),
            After::Open(Some(path)) => self.open_or_tell(&path, &Arrive::Last),
            After::Open(None) => {
                let start = self.project.root.parent().map(Path::to_owned).or_else(project::home);
                self.pick(Pick::Project, start, ctx);
            }
            After::Import => self.pick(Pick::Archive, project::home(), ctx),
            After::Export => self.pick_export(self.project.root.clone(), &self.project.file.name.clone(), ctx),
            After::Selector => self.show_selector(),
            After::Quit => {
                self.leave();
                self.quit = true;
            }
            After::OpenScene(rel) => match self.project.open_scene(&rel) {
                Ok(scene) => self.switch_scene(scene),
                Err(e) => self.log.error(format!("The scene could not be opened: {e:#}")),
            },
            After::NewScene => match self.project.new_scene("Scene") {
                Ok(scene) => self.switch_scene(scene),
                Err(e) => self.log.error(format!("The scene could not be made: {e:#}")),
            },
            After::AddTemplate(i) => self.add_template(i),
        }
    }

    /// Adds a template's content to the project and opens the first scene
    /// it made, with the default character when the template wants her.
    fn add_template(&mut self, i: usize) {
        let Some(template) = crate::templates::list().into_iter().nth(i) else {
            return;
        };
        if let Some(why) = template.clash(&self.project) {
            self.log.warn(format!("{} was not added. {why}", template.name));
            return;
        }
        let character = self.default_card().is_some();
        let added = match self.project.add_template(&template, character) {
            Ok(added) => added,
            Err(e) => {
                self.log.error(format!("{} could not be added: {e:#}", template.name));
                return;
            }
        };
        self.refresh_content();
        if !added.kept.is_empty() {
            self.log.warn(format!(
                "{} kept the project's own {}",
                template.name,
                added.kept.join(", ")
            ));
        }
        self.log.info(format!("Added {}", template.name));
        let Some(first) = added.scenes.first() else { return };
        match self.project.open_scene(first) {
            Ok(scene) => {
                self.switch_scene(scene);
                if added.character_scene.as_ref() == Some(first) {
                    self.add_default_character(DEFAULT_NAME, true);
                }
                self.bring(&template, added.maps);
            }
            Err(e) => self.log.error(format!("The scene could not be opened: {e:#}")),
        }
    }

    /// The picture of a scene file of the project: its map's, when it has
    /// one with a picture.
    pub fn scene_picture(&mut self, rel: &str) -> Option<PathBuf> {
        let open = rel == self.project.file.scene;
        if !open {
            if let Some(known) = self.scene_pictures.get(rel) {
                return known.clone();
            }
        }
        let map = if open {
            self.doc.scene().map_file().map(Path::to_owned)
        } else {
            self.project.scene_map_at(rel)
        };
        let picture = map.and_then(|m| {
            let sidecar = self.project.resolve(&m);
            let file = self.map_pictures.sidecar(&sidecar)?;
            Some(sidecar.parent()?.join(file.thumbnail?))
        });
        if !open {
            self.scene_pictures.insert(rel.to_owned(), picture.clone());
        }
        picture
    }

    /// Goes on in another scene of the same project. What belongs to the
    /// project, such as the Content panel's folder and the clipboard,
    /// stays; what belongs to the scene starts over.
    /// Opens `scene` for a story, without making it the project's open
    /// scene.
    pub fn open_story_scene(&mut self, scene: Scene) {
        self.switch_scene(scene);
    }

    /// Shows `scene` for a game that plays in the viewport, and gives its
    /// sequence at rest. With `same` it is the scene on show already, so
    /// what is built stays.
    pub fn show_story_scene(&mut self, mut scene: Scene, same: bool) -> crate::sequence::Sequence {
        crate::scene_keys::drive(&mut scene, 0.0);
        let rest = scene.sequence.resting();
        self.focus_pending = None;
        self.settle.clear();
        self.saved = scene.clone();
        let times = std::mem::take(&mut self.doc.times);
        self.doc = Document::new(scene);
        self.doc.times = times;
        self.playback = Playback::Playing;
        self.clock = 0.0;
        if let Some(live) = self.live.as_mut().filter(|_| !same) {
            live.reset();
        }
        rest
    }

    fn switch_scene(&mut self, scene: Scene) {
        self.log
            .info(format!("Opened {}", self.project.open_scene_name(&scene.name)));
        self.focus_pending = None;
        self.saved = scene.clone();
        let times = self.doc.times.as_saved();
        self.doc = Document::new(scene);
        self.doc.times = times;
        self.playback = Playback::Stopped;
        self.clock = 0.0;
        self.folded.clear();
        self.isolated.clear();
        self.scene_folded = false;
        self.renaming = None;
        self.asset = None;
        if let Some(live) = self.live.as_mut() {
            live.reset();
        }
        self.begin_opening();
    }

    /// Asks where the project in `root` is written to as one file.
    pub fn pick_export(&mut self, root: PathBuf, name: &str, ctx: &egui::Context) {
        let folder = root.parent().unwrap_or(&root);
        let file = folder.join(format!("{}.{}", project::file_name(name), crate::archive::EXTENSION));
        if self.picker.is_none() {
            self.exporting = Some(root);
            self.pick(Pick::Export, Some(file), ctx);
        }
    }

    fn export_project(&mut self, mut file: PathBuf) {
        let Some(root) = self.exporting.take() else { return };
        if file.extension().is_none_or(|e| e != crate::archive::EXTENSION) {
            file.as_mut_os_string().push(format!(".{}", crate::archive::EXTENSION));
        }
        let name = file.file_name().unwrap_or_default().to_string_lossy().into_owned();
        self.jobs.spawn(
            &format!("Exporting {name}"),
            Show::Notice,
            move |p| {
                crate::archive::write(&root, &file, p)?;
                p.step(&crate::selector::shown_path(&file));
                Ok(file)
            },
            |st: &mut State, result| match result {
                Ok(file) => st.log.info(format!("Exported the project to {}", file.display())),
                Err(e) if crate::jobs::was_cancelled(&e) => {}
                Err(e) => st.log.error(format!("The project could not be exported: {e:#}")),
            },
        );
    }

    /// Unpacks a project from one file into the projects folder and opens
    /// it there.
    pub fn import_project(&mut self, file: PathBuf) {
        let name = file.file_stem().unwrap_or_default().to_string_lossy().into_owned();
        self.jobs.spawn(
            &format!("Importing {name}"),
            Show::Wait,
            move |p| {
                let home = project::home().context("no documents folder is known")?;
                let root = crate::archive::read(&file, &home, p)?;
                // An earlier project in the same folder may have been trusted.
                if let Some(mut list) = crate::player::trust_file().and_then(|f| rk_script::TrustList::load(&f).ok()) {
                    list.revoke(&root)?;
                }
                Ok(root)
            },
            |st: &mut State, result| match result {
                Ok(root) => st.open_or_tell(&root, &Arrive::Last),
                Err(e) if crate::jobs::was_cancelled(&e) => {}
                Err(e) => st.log.error(format!("The project could not be imported: {e:#}")),
            },
        );
    }

    /// Opens a system file dialog, unless one is open.
    pub fn pick(&mut self, what: Pick, start: Option<PathBuf>, ctx: &egui::Context) {
        if self.picker.is_none() {
            self.picker = Some(Picker::open(what, start, ctx));
        }
    }

    /// Takes what a system file dialog answered, once it closed.
    pub fn poll_picker(&mut self) {
        let Some(answer) = self.picker.as_ref().and_then(Picker::poll) else {
            return;
        };
        let what = self.picker.take().map(|p| p.what);
        let (Some(what), Some(path)) = (what, answer) else {
            return;
        };
        match what {
            Pick::Card | Pick::SceneCard | Pick::Outfit => self.imports.push_back(Import {
                path,
                place: what == Pick::SceneCard,
                ask: true,
                name: None,
                first: false,
            }),
            Pick::Project | Pick::Archive if crate::archive::is_archive(&path) => self.import_project(path),
            Pick::Project | Pick::Archive => self.open_or_tell(&path, &Arrive::Last),
            Pick::Export => self.export_project(path),
            Pick::Animation => self.import_animation_file(&path),
            Pick::Map => self.import_map_file(&path),
            Pick::Sound => self.import_sound_file(&path),
            Pick::Package => self.packages.picked = Some(path),
            Pick::Icon | Pick::Cover => {
                let (which, name) = match what {
                    Pick::Icon => (project::Picture::Icon, "icon"),
                    _ => (project::Picture::Cover, "cover"),
                };
                let set = match self.selector.as_mut().and_then(|s| s.picture_for.take()) {
                    Some(root) => project::set_picture_in(&root, which, Some(&path)),
                    None if self.project.is_none() => Ok(()),
                    None => self.project.set_picture(which, Some(&path)),
                };
                match (set, &mut self.selector) {
                    (Ok(()), Some(selector)) => selector.refresh(&self.settings),
                    (Ok(()), None) => self.log.info(format!("{} is the project's {name} now", path.display())),
                    (Err(e), Some(selector)) => selector.problem = Some(format!("{e:#}")),
                    (Err(e), None) => self.log.error(format!("The {name} could not be set: {e:#}")),
                }
            }
            Pick::AicomiFolder => match rk_core::save_aicomi_dir(&path) {
                Ok(()) => {
                    self.log
                        .info(format!("AiComi cards are read from {} now", path.display()));
                    rk_chara::aicomi::forget_shared();
                    self.voices.heard.clear();
                    if let Some(selector) = &mut self.selector {
                        selector.aicomi = Some(path);
                        selector.problem = None;
                    }
                }
                Err(e) => match &mut self.selector {
                    Some(selector) => selector.problem = Some(format!("{e:#}")),
                    None => self.log.error(format!("{e:#}")),
                },
            },
            Pick::GameFolder => match rk_core::Config::save_user(&path) {
                Ok(cfg) => {
                    self.log
                        .info(format!("Characters are read from {} now", cfg.game_dir.display()));
                    self.content_changed();
                    if let Some(selector) = &mut self.selector {
                        selector.game = Some(cfg.game_dir);
                        selector.problem = None;
                    }
                }
                Err(e) => match &mut self.selector {
                    Some(selector) => selector.problem = Some(format!("{e:#}")),
                    None => self.log.error(format!("{e:#}")),
                },
            },
            Pick::Folder => {
                if let Some(Modal::Project(form)) = &mut self.modal {
                    form.folder = path;
                    form.problem = None;
                }
            }
        }
    }

    /// Makes another project the open one, with its scene.
    fn adopt(&mut self, project: Project, scene: Scene) {
        self.leave();
        self.focus_pending = None;
        self.project = project;
        self.story.close();
        self.saved = scene.clone();
        self.doc = Document::new(scene);
        let eager = self.library.eager;
        let mugshots = self.library.mugshots.take();
        self.library = Library::new(&self.project);
        self.library.eager = eager;
        self.library.mugshots = mugshots;
        self.animations.refresh(&self.project);
        self.read_daytimes();
        self.subfolder = project::FOLDERS[0].to_owned();
        self.folder_back.clear();
        self.folder_forward.clear();
        self.content_renaming = None;
        self.clipboard = None;
        self.scene_clipboard = Default::default();
        self.importer = None;
        self.playback = Playback::Stopped;
        self.clock = 0.0;
        self.folded.clear();
        self.isolated.clear();
        self.offered = None;
        self.scene_folded = false;
        self.renaming = None;
        self.asset = None;
        self.folder = 0;
        self.imports.clear();
        self.selector = None;
        self.opening = None;
        self.content_failed = None;
        if let Some(live) = self.live.as_mut() {
            live.reset();
        }
        self.remember();
    }

    /// Closes the project and shows the project selector in its place.
    pub fn show_selector(&mut self) {
        self.adopt(Project::none(), Scene::new());
        self.modal = None;
        self.preferences_open = false;
        self.project_settings_open = false;
        self.packages.browser = None;
        let mut selector = Selector::new(&self.settings);
        selector.eager = self.scripted;
        self.selector = Some(selector);
    }

    /// Opens a project and, when that fails, says so where the user looks:
    /// in the project selector while it shows, else in the console.
    pub fn open_or_tell(&mut self, path: &Path, arrive: &Arrive) {
        if let Err(e) = self.open_project(path, arrive) {
            let problem = format!("{} could not be opened: {e:#}", path.display());
            match &mut self.selector {
                Some(selector) => selector.problem = Some(problem),
                None => self.log.error(problem),
            }
        }
    }

    /// Puts the open project at the head of the recent ones.
    pub fn remember(&mut self) {
        if self.scripted || self.project.is_none() {
            return;
        }
        self.settings.opened(&self.project.root);
        if let Err(e) = self.settings.save() {
            self.log
                .warn(format!("The list of recent projects could not be saved: {e:#}"));
        }
    }

    /// Opens the project in a folder.
    fn open_project(&mut self, path: &Path, arrive: &Arrive) -> Result<()> {
        let (mut project, mut scene, note) = Project::open(path)?;
        match arrive {
            Arrive::Last => {}
            Arrive::Scene(file) => scene = project.open_scene(file)?,
            Arrive::NewScene => scene = project.new_scene("Scene")?,
            Arrive::Settings => self.project_settings_open = true,
        }
        self.log.info(format!("Opened {}", project.file.name));
        if let Some(note) = note {
            self.log.warn(note);
        }
        self.adopt(project, scene);
        self.begin_opening();
        Ok(())
    }

    /// Makes a new project in a folder and opens it: the key light and,
    /// when the start asks for her and the game has her, the default
    /// character in the scene.
    /// Makes a project from a template, by its place in
    /// `templates::list`, and opens it at the template's first scene.
    pub fn new_project(&mut self, root: &Path, name: &str, template: usize) -> Result<()> {
        let template = crate::templates::list()
            .into_iter()
            .nth(template)
            .context("no such template")?;
        let mut project = Project::create(root, name)?;
        project.file.game = template.game_settings(&project.file.game)?;
        let added = project.add_template(&template, self.default_card().is_some())?;
        let start = added.scenes.first().cloned();
        let stage = template.scenes.iter().find(|s| s.default_character);
        let stage = stage.and_then(|s| s.stage.clone());
        let scene = match &start {
            Some(rel) => {
                project.file.game.start_scene = rel.clone();
                project.open_scene(rel)?
            }
            None => Scene::new(),
        };
        self.adopt(project, scene);
        self.stage = stage;
        let camera = crate::story::first_camera(self.doc.scene());
        if let (Some(camera), Some(live)) = (camera, self.live.as_mut()) {
            live.view_from(&camera);
        }
        self.start_fresh(start.is_some() && added.character_scene == start);
        self.bring(&template, added.maps);
        self.begin_opening();
        Ok(())
    }

    /// Brings in what the story of a template needs, as far as it is there:
    /// its character and the maps of its scenes.
    fn bring(&mut self, template: &crate::templates::Template, maps: Vec<crate::templates::TemplateMap>) {
        if let Some(name) = &template.character {
            let card = format!("{}/{name}.png", project::CHARACTERS);
            if !self.project.root.join(card).is_file() {
                self.add_default_character(name, false);
            }
        }
        self.scenery = maps;
        if self.scripted {
            self.furnish();
        }
    }

    /// Puts the maps that wait into their scenes, once a job has brought
    /// them.
    fn furnish(&mut self) {
        let wanted = std::mem::take(&mut self.scenery);
        let game = self.games.shared(&self.project.mods_dir()).ok();
        let list = game.as_ref().map(|g| rk_map::list::read(g, false)).unwrap_or_default();
        let maps: Vec<_> = wanted
            .iter()
            .filter_map(|w| Some((w.scene.clone(), list.iter().find(|e| e.bundle == w.bundle)?.clone())))
            .collect();
        if maps.len() < wanted.len() {
            self.log.warn(
                "Scenes start without their map: choose the Koikatsu folder or install Starter Content: Maps, \
                 under Window, Packages",
            );
        }
        let Some(game) = game.filter(|_| !maps.is_empty()) else {
            return;
        };
        let project = self.project.clone();
        let work = move |p: &crate::jobs::Progress| -> Result<Vec<(String, String)>> {
            let import = |(scene, entry): (String, rk_map::list::Entry)| {
                let plan = crate::maps::plan(&game, &entry)?;
                let file = crate::maps::import(&game, &project, &plan, &mut |_| p.check())?;
                Ok((scene, file))
            };
            maps.into_iter().map(import).collect()
        };
        let root = self.project.root.clone();
        let done = move |st: &mut State, maps: Result<Vec<(String, String)>>| {
            st.importing = st.importing.saturating_sub(1);
            if st.project.root != root {
                return;
            }
            let placed = maps.and_then(|maps| maps.iter().try_for_each(|(scene, file)| st.place_map(scene, file)));
            if let Err(e) = placed {
                st.log.warn(format!("Scenes start without their map: {e:#}"));
            }
            st.refresh_content();
            st.started();
        };
        self.importing += 1;
        if self.scripted {
            let maps = work(&crate::jobs::Progress::new(None));
            done(self, maps);
        } else {
            self.jobs.spawn("Preparing the scenes", Show::Quiet, work, done);
        }
    }

    /// Puts a map of the project into one of its scenes, open or not.
    fn place_map(&mut self, rel: &str, file: &str) -> Result<()> {
        let map = crate::maps::MapFile::read(&self.project.root.join(file))?;
        let content = Content::map(PathBuf::from(file), map.first_time());
        if rel == self.project.file.scene {
            self.doc.add(&map.name, content);
            self.doc.add_map_effects();
            self.doc.selected = None;
            return Ok(());
        }
        let mut scene = self.project.read_scene_at(rel)?;
        scene.add(&map.name, content, None);
        scene.add_map_effects();
        self.project.write_scene(&self.project.root.join(rel), &scene)
    }

    /// Makes a project of the sample, the first template, and opens it.
    pub fn open_sample(&mut self, arrive: Arrive, ctx: &egui::Context) -> Result<()> {
        let template = crate::templates::list().into_iter().next().context("no template")?;
        let home = project::home().context("no documents folder is known")?;
        let root = project::free_folder(&home, &project::file_name(template.sample_name()));
        let name = root.file_name().unwrap_or_default().to_string_lossy().into_owned();
        self.new_project(&root, &name, 0)?;
        match arrive {
            Arrive::Last | Arrive::Scene(_) => {}
            Arrive::NewScene => self.ask(Command::NewScene, ctx),
            Arrive::Settings => self.project_settings_open = true,
        }
        Ok(())
    }

    /// The form of a new project, with what it can start with.
    pub fn new_form(&self) -> ProjectForm {
        let maps = rk_core::Config::load().is_ok() || self.packages.find(rk_packages::STARTER_MAPS).is_some();
        ProjectForm::new(self.default_card().is_some(), maps)
    }

    /// Fills the project that was just made: the default character joins
    /// the key light, unless the caller brings characters of its own, and
    /// the result is saved as where the project starts.
    pub fn start_fresh(&mut self, default_character: bool) {
        self.log.info(format!(
            "Made {} in {}",
            self.project.file.name,
            self.project.root.display()
        ));
        if default_character {
            self.add_default_character(DEFAULT_NAME, true);
        }
        // What a new project starts with is where its history starts.
        self.doc.clear_history();
        self.save();
    }

    /// Saves a copy of the project in another folder and goes on there.
    pub fn save_as(&mut self, root: &Path, name: &str) -> Result<()> {
        let scene = self.doc.scene().clone();
        let edits = self.story.edits();
        let times = self.doc.times.unsaved();
        if self.scripted {
            let mut copy = self.project.copy_to(root, name)?;
            write_scripts(&copy, &edits)?;
            let wrong = crate::daytimes::write_all(&copy.root, &times);
            copy.save_scene(&scene)?;
            self.saved_as(copy, scene, wrong);
            return Ok(());
        }
        // The copy can be large: the window waits for it with a bar.
        let project = self.project.clone();
        let (root, name) = (root.to_owned(), name.to_owned());
        self.jobs.spawn(
            &format!("Saving {name}"),
            Show::Wait,
            move |p| {
                p.step(&root.display().to_string());
                let mut copy = project.copy_to(&root, &name)?;
                write_scripts(&copy, &edits)?;
                let wrong = crate::daytimes::write_all(&copy.root, &times);
                copy.save_scene(&scene)?;
                Ok((copy, scene, wrong))
            },
            |st: &mut State, result| match result {
                Ok((copy, scene, wrong)) => st.saved_as(copy, scene, wrong),
                Err(e) => st.log.error(format!("The copy could not be saved: {e:#}")),
            },
        );
        Ok(())
    }

    /// Goes on in the copy a Save as made.
    fn saved_as(&mut self, copy: Project, scene: Scene, wrong: Vec<String>) {
        wrong.into_iter().for_each(|w| self.log.error(w));
        self.log
            .info(format!("Saved {} in {}", copy.file.name, copy.root.display()));
        let selected = self.doc.selected;
        let script = self.story.shown().map(str::to_owned);
        self.adopt(copy, scene);
        self.doc.selected = selected;
        if let Some(Err(e)) = script.map(|rel| self.story.open(&self.project, &rel)) {
            self.log.error(format!("{e:#}"));
        }
    }

    /// A click on the update: installs it, again after it failed, and once
    /// it is installed restarts into it by quitting, which asks to save.
    pub fn update_clicked(&mut self, ctx: &egui::Context) {
        match &self.updating {
            Some(u) if u.busy() => {}
            Some(u) if u.ready().is_some() => {
                self.restart_into = u.ready().map(Path::to_owned);
                self.ask(Command::Quit, ctx);
            }
            _ => {
                if let Some(release) = self.update.clone() {
                    self.updating = Some(crate::self_update::Updating::start(release, ctx));
                }
            }
        }
    }

    /// What characters are built from changed: the Koikatsu folder was
    /// chosen, or a package was installed or removed. The content is
    /// opened again at its next use, and the characters that could not be
    /// built get another try.
    pub fn content_changed(&mut self) {
        self.games.reset();
        self.map_pictures.forget_game();
        self.content_failed = None;
        self.animations.refresh(&self.project);
        if let Some(importer) = &mut self.importer {
            importer.reset();
        }
        if let Some(live) = self.live.as_mut() {
            live.retry();
        }
    }

    /// A package was installed or removed.
    pub fn packages_changed(&mut self) {
        self.content_changed();
    }

    /// The card new projects start with: the default card of the user's
    /// own game, else the one of Starter Content.
    pub fn default_card(&self) -> Option<PathBuf> {
        default_card(rk_core::Config::load().ok().as_ref(), self.packages.default_card())
    }

    /// Imports the default card under a name, and puts her in the scene if
    /// asked. Without the game and without Starter Content the project
    /// starts without her.
    fn add_default_character(&mut self, name: &str, place: bool) {
        let Some(card) = self.default_card() else {
            self.log.warn(format!(
                "The project starts without {name}: choose the Koikatsu folder or install Starter Content: \
                 Characters, under Window, Packages"
            ));
            return;
        };
        let import = Import {
            path: card,
            place,
            ask: false,
            name: Some(name.to_owned()),
            first: true,
        };
        if self.scripted {
            self.begin_import(import);
        } else {
            // It waits for the content, which a job opens.
            self.imports.push_back(import);
        }
    }

    /// Starts the next import that waits, once no dialog is open.
    pub fn next_import(&mut self) {
        let none = self.imports.is_empty() && self.scenery.is_empty();
        if self.modal.is_some() || self.importing > 0 || none || self.game.is_some() {
            return;
        }
        // The mods a card needs are worked out from the content, which a
        // job opens: the import waits for it.
        let mods = self.project.mods_dir();
        let failed = self.content_failed.as_deref() == Some(mods.as_path());
        if !self.scripted && !failed && self.games.ready(&mods).is_none() {
            return;
        }
        match self.imports.pop_front() {
            Some(import) => self.begin_import(import),
            None => self.furnish(),
        }
    }

    /// Brings a card into the project: works out the mods it needs and
    /// either asks about copying them or goes ahead.
    fn begin_import(&mut self, import: Import) {
        let mods_dir = self.project.mods_dir();
        let game = self.games.shared(&mods_dir);
        if self.scripted {
            let looked = mods::look_into(&import.path, game, &mods_dir);
            self.looked_into(import, looked);
            return;
        }
        // AiComi's content opens with the first card that asks for it, which
        // takes seconds.
        self.importing += 1;
        let (file, dir) = (import.path.clone(), mods_dir.clone());
        let name = file.file_stem().unwrap_or_default().to_string_lossy().into_owned();
        self.jobs.spawn(
            &format!("Reading {name}"),
            Show::Notice,
            move |_| mods::look_into(&file, game, &dir),
            move |st: &mut State, looked| {
                st.importing = st.importing.saturating_sub(1);
                if !st.project.is_none() && st.project.mods_dir() == mods_dir {
                    st.looked_into(import, looked);
                }
            },
        );
    }

    fn looked_into(&mut self, import: Import, looked: Result<mods::Looked>) {
        let looked = match looked {
            Ok(looked) => looked,
            Err(e) => {
                self.log
                    .error(format!("{} could not be imported: {e:#}", import.path.display()));
                return;
            }
        };
        let stem = import.path.file_stem().map(|s| s.to_string_lossy().into_owned());
        let title = import
            .name
            .clone()
            .or_else(|| Some(looked.name).filter(|n| !n.trim().is_empty()))
            .or(stem)
            .unwrap_or_else(|| "Character".to_owned());
        if let Some(e) = looked.unknown {
            self.log
                .warn(format!("The mods {title} needs could not be worked out: {e:#}"));
        }
        let ask = import.ask && self.project.file.ask_before_copying_mods;
        let pending = PendingImport {
            import,
            title,
            plan: looked.plan,
            missing: looked.missing,
            dont_ask: false,
        };
        if ask && !pending.plan.copy.is_empty() {
            self.modal = Some(Modal::Import(pending));
        } else {
            self.finish_import(pending);
        }
    }

    /// The user agreed to an import and the mods it copies.
    pub fn confirm_import(&mut self, pending: PendingImport) {
        if pending.dont_ask {
            self.project.file.ask_before_copying_mods = false;
        }
        self.finish_import(pending);
    }

    /// Copies an import's mods and its card into the project, and puts
    /// the character in the scene when that was asked for.
    fn finish_import(&mut self, pending: PendingImport) {
        let PendingImport {
            import,
            title,
            plan,
            missing,
            ..
        } = pending;
        if plan.copy.is_empty() {
            self.imported(import, title, missing);
            return;
        }
        let dir = self.project.mods_dir();
        let what = format!(
            "{}, {}",
            mods::count_text(plan.copy.len()),
            mods::size_text(plan.bytes())
        );
        if self.scripted {
            let copied = mods::copy(&plan, &dir);
            self.copied_mods(&title, &what, copied);
            self.imported(import, title, missing);
            return;
        }
        // The copy can be large: a job does it, and can be stopped.
        self.importing += 1;
        let (total, said) = (plan.bytes(), what.clone());
        self.jobs.spawn(
            &format!("Importing {title}"),
            Show::Notice,
            move |p| {
                p.set_bytes(0, total);
                mods::copy_counted(&plan, &dir, &mut |bytes| {
                    p.add(bytes);
                    p.check()
                })?;
                p.step(&said);
                Ok(())
            },
            move |st: &mut State, copied| {
                st.importing = st.importing.saturating_sub(1);
                if copied.as_ref().is_err_and(crate::jobs::was_cancelled) {
                    st.log.info(format!("The import of {title} was cancelled"));
                    return;
                }
                st.copied_mods(&title, &what, copied);
                st.imported(import, title, missing);
            },
        );
    }

    /// Says how the copy of an import's mods went.
    fn copied_mods(&mut self, title: &str, what: &str, copied: Result<()>) {
        match copied {
            Ok(()) => self.log.info(format!("Copied {what} for {title} into the project")),
            Err(e) => self
                .log
                .error(format!("The mods of {title} could not be copied: {e:#}")),
        }
    }

    /// Brings the card of an import into the project, once its mods are
    /// there, and puts the character in the scene when that was asked for.
    fn imported(&mut self, import: Import, title: String, missing: Vec<String>) {
        if self.project.is_none() {
            return;
        }
        for guid in &missing {
            self.log
                .warn(format!("{title} names the mod {guid}, which is not installed"));
        }
        if rk_chara::import::Outfit::name_of(&import.path).is_ok() {
            match self.project.import_outfit(&import.path) {
                Ok(file) => {
                    self.library.refresh(&self.project);
                    self.log.info(format!("Imported {title} as {file}"));
                    self.asset = Some(PathBuf::from(file));
                    self.show_folder(project::OUTFITS);
                }
                Err(e) => self.log.error(format!("{title} could not be imported: {e:#}")),
            }
            return;
        }
        let copied = match &import.name {
            Some(name) => self.project.import_card_as(&import.path, name),
            None => self.project.import_card(&import.path, &title),
        };
        let file = match copied {
            Ok(file) => file,
            Err(e) => {
                self.log.error(format!("{title} could not be imported: {e:#}"));
                return;
            }
        };
        if let Err(e) = self.project.save() {
            self.log.error(format!("The project file could not be written: {e:#}"));
        }
        self.library.refresh(&self.project);
        self.log.info(format!("Imported {title} as {file}"));
        let file = PathBuf::from(file);
        self.asset = Some(file.clone());
        if import.place {
            self.add_card(file);
        } else if !import.first {
            // A notice offers to put it in the scene.
            self.offered = Some((title.clone(), file, std::time::Instant::now()));
            self.show_folder(project::CHARACTERS);
        }
        if import.first {
            match (self.stage.take(), self.doc.selection().map(|o| o.id)) {
                (Some(stage), Some(her)) => self.set_stage(stage, her),
                _ => self.started(),
            }
        }
    }

    /// What a new project starts with is where its history starts.
    fn started(&mut self) {
        self.doc.clear_history();
        self.save();
    }

    /// Puts the default character of a new project in her place: her pose,
    /// and the map around her once a job has brought it.
    fn set_stage(&mut self, stage: Setting, her: ObjectId) {
        let mods = self.project.mods_dir();
        let pose = &stage.pose;
        let pick = crate::animations::Pick {
            name: pose.name.clone(),
            group: pose.group.clone(),
            category: pose.category.clone(),
            source: "Koikatsu".to_owned(),
            h: Some(false),
            from: crate::animations::From::Installed {
                bundle: pose.bundle.clone(),
                controller: pose.controller.clone(),
                state: pose.state.clone(),
                over: Default::default(),
            },
            half: None,
        };
        let ties = self.animations.ties(&self.project);
        let game = self.games.get(&mods).ok();
        let done = crate::animations::import(&self.project, game, &[pick], project::ANIMATIONS, false, &ties);
        self.library.refresh(&self.project);
        self.refresh_content();
        let clip = done
            .files
            .first()
            .and_then(|f| self.animations.find(f))
            .map(|item| item.reference());
        if let Some(object) = self.doc.scene().get(her) {
            let mut object = object.clone();
            object.transform.rotation[1] = stage.turn;
            if let Content::Character { pose_layer, .. } = &mut object.content {
                *pose_layer = Some(Box::new(stage.layer.clone()));
            }
            self.doc.edit(object, false);
            self.doc.set_animation(her, 0.0, clip, false);
        }

        let map = self.games.shared(&mods).ok().and_then(|game| {
            let entry = rk_map::list::read(&game, false)
                .into_iter()
                .find(|e| e.bundle == stage.map)?;
            Some((game, entry))
        });
        let Some((game, entry)) = map else {
            self.started();
            return;
        };
        let project = self.project.clone();
        let work = move |p: &crate::jobs::Progress| -> Result<String> {
            let plan = crate::maps::plan(&game, &entry)?;
            p.set_bytes(0, plan.bytes());
            crate::maps::import(&game, &project, &plan, &mut |bytes| {
                p.add(bytes);
                p.check()
            })
        };
        let root = self.project.root.clone();
        let done = move |st: &mut State, file: Result<String>| {
            st.importing = st.importing.saturating_sub(1);
            if st.project.root != root {
                return;
            }
            match file {
                Ok(file) => st.set_around(&stage, her, PathBuf::from(file)),
                Err(e) => st.log.warn(format!("The scene starts without its map: {e:#}")),
            }
            st.started();
        };
        self.importing += 1;
        if self.scripted {
            let file = work(&crate::jobs::Progress::new(None));
            done(self, file);
        } else {
            self.jobs.spawn("Preparing the scene", Show::Quiet, work, done);
        }
    }

    /// The map of a stage around the character, and the view of her.
    fn set_around(&mut self, stage: &Setting, her: ObjectId, map: PathBuf) {
        self.add_map(map);
        self.settle.clear();
        self.focus_pending = None;
        let map = self
            .doc
            .scene()
            .objects()
            .iter()
            .find(|o| o.kind() == Kind::Map)
            .cloned();
        if let Some(mut map) = map {
            if let Content::Map { time, .. } = &mut map.content {
                *time = stage.time;
            }
            self.doc.edit(map, false);
        }
        self.doc.move_now(her, stage.at);
        self.doc.selected = Some(her);
        if let Some(live) = self.live.as_mut() {
            live.view_from(&rk_render::Camera {
                eye: stage.eye.into(),
                target: stage.target.into(),
                ..crate::live::Live::studio_view()
            });
        }
    }

    /// Selects one of the project's files in the Content panel, in the
    /// folder it is in.
    pub fn show_file(&mut self, file: PathBuf) {
        let rel = file.to_string_lossy().replace('\\', "/");
        if let Some((folder, _)) = rel.rsplit_once('/') {
            self.open_folder(folder);
        }
        self.assets = vec![rel];
        self.asset = Some(file);
        self.show_content = true;
    }

    /// Brings the Content panel to the front on one of the project's
    /// folders, by its place in `project::FOLDERS`.
    pub fn show_folder(&mut self, top: &str) {
        let folder = project::FOLDERS.iter().position(|f| *f == top).unwrap_or(0);
        self.show_content = true;
        if self.folder != folder || content::top(&self.subfolder) != project::FOLDERS[folder] {
            self.open_folder(project::FOLDERS[folder]);
        }
    }

    /// Opens a folder of the project in the Content panel.
    /// Opens a folder in Content as the user goes there: the one it leaves
    /// is kept to go back to.
    pub fn go_to_folder(&mut self, rel: &str) {
        if rel != self.subfolder {
            self.folder_back.push(self.subfolder.clone());
            self.folder_forward.clear();
        }
        self.open_folder(rel);
    }

    /// Goes back to the folder opened before, or forward again to the one
    /// left by going back. Folders that are gone are passed over.
    pub fn folder_history(&mut self, back: bool) {
        loop {
            let next = if back {
                self.folder_back.pop()
            } else {
                self.folder_forward.pop()
            };
            let Some(rel) = next else { return };
            if !self.project.root.join(&rel).is_dir() {
                continue;
            }
            let left = self.subfolder.clone();
            if back {
                self.folder_forward.push(left);
            } else {
                self.folder_back.push(left);
            }
            self.open_folder(&rel);
            self.asset = None;
            return;
        }
    }

    /// Gives the selected character a saved pose: its layer, over its
    /// animation or none, as one step of the history.
    /// Puts an outfit file of the project on the selected character's worn
    /// outfit, as Studio's outfit list loads one: one step of the history.
    fn put_on(&mut self, rel: &str) {
        let Some(mut object) = self
            .doc
            .selection()
            .filter(|o| matches!(o.content, Content::Character { .. }))
            .cloned()
        else {
            return;
        };
        let Content::Character { outfit, .. } = &object.content else {
            return;
        };
        let file = crate::scene::OutfitFile::whole(*outfit, PathBuf::from(rel));
        if object.content.put_on(file) {
            self.doc.edit(object, false);
        }
    }

    fn load_pose(&mut self, rel: &str) {
        let pose = match crate::poses::read(&self.project.root.join(rel)) {
            Ok(p) => p,
            Err(e) => {
                self.log.error(format!("The pose could not be read: {e:#}"));
                return;
            }
        };
        let Some(id) = self
            .doc
            .selection()
            .filter(|o| matches!(o.content, Content::Character { .. }))
            .map(|o| o.id)
        else {
            return;
        };
        // A bone or target with keys keys the pose's value at the playhead,
        // so that the pose shows there.
        let keyed: Vec<(String, rk_chara::pose::BoneEdit)> = self
            .doc
            .scene()
            .sequence
            .track(id)
            .map(|t| t.keys.keys().cloned().collect::<Vec<_>>())
            .unwrap_or_default()
            .into_iter()
            .filter(|name| !crate::scene_keys::is_scene_key(name))
            .map(|name| {
                let edit = match rk_chara::pose::ik_key_target(&name) {
                    Some(target) => pose.layer.ik.get(target).map(|t| t.as_edit()).unwrap_or_default(),
                    None => pose.layer.fk.get(&name).copied().unwrap_or_default(),
                };
                (name, edit)
            })
            .collect();
        let at = self.clock;
        crate::keying::write_many(self, id, keyed, |content, sequence| {
            sequence.set_animation(id, "", at, pose.base);
            if let Content::Character { pose_layer, .. } = content {
                *pose_layer = Some(Box::new(pose.layer)).filter(|l| !l.is_empty());
            }
        });
    }

    /// Saves the selected character's pose in the Poses folder, named
    /// after her, its animation starting where it is now; the file is
    /// shown in the Content panel, ready to be renamed.
    fn save_pose(&mut self) {
        if self.project.is_none() {
            return;
        }
        let Some(object) = self.doc.selection() else {
            return;
        };
        let Content::Character { pose_layer, .. } = &object.content else {
            return;
        };
        let mut base = self.doc.scene().animation_at(object.id, self.clock);
        if let (Some(base), Some(phase)) = (&mut base, self.live.as_ref().and_then(|l| l.phase(object.id))) {
            base.start = phase;
        }
        let pose = crate::poses::Pose::new(base, pose_layer.as_deref().cloned().unwrap_or_default());
        let stem: String = object
            .name
            .chars()
            .map(|c| {
                if c.is_alphanumeric() || " -_'()".contains(c) {
                    c
                } else {
                    ' '
                }
            })
            .collect();
        let stem = stem.trim();
        let stem = if stem.is_empty() { "Pose" } else { stem };
        let dir = self.project.folder(project::POSES);
        let name = content::free_name(&dir, stem, Some(crate::poses::EXTENSION));
        let written = std::fs::create_dir_all(&dir)
            .map_err(anyhow::Error::from)
            .and_then(|()| crate::poses::write(&dir.join(&name), &pose));
        if let Err(e) = written {
            self.log.error(format!("The pose could not be saved: {e:#}"));
            return;
        }
        let rel = format!("{}/{name}", project::POSES);
        self.open_folder(project::POSES);
        self.asset = Some(PathBuf::from(&rel));
        self.content_renaming = Some((rel.clone(), content::stem(&rel).to_owned()));
        self.show_content = true;
    }

    /// Saves the selected character's keys in the Animations folder, named
    /// after her, with the sequence's length and frames; the file is shown
    /// in the Content panel, ready to be renamed.
    fn save_keys(&mut self) {
        if self.project.is_none() {
            return;
        }
        let Some(object) = self.doc.selection() else {
            return;
        };
        let sequence = &self.doc.scene().sequence;
        let Some(track) = sequence.track(object.id).filter(|t| !t.keys.is_empty()) else {
            return;
        };
        let file = crate::sequence::KeysFile {
            format: crate::sequence::KEYS_FORMAT,
            length: sequence.length,
            fps: sequence.fps,
            keys: track.keys.clone(),
        };
        let stem: String = object
            .name
            .chars()
            .map(|c| {
                if c.is_alphanumeric() || " -_'()".contains(c) {
                    c
                } else {
                    ' '
                }
            })
            .collect();
        let stem = format!("{} keys", stem.trim());
        let dir = self.project.folder(project::ANIMATIONS);
        let name = content::free_name(&dir, stem.trim(), Some(crate::sequence::KEYS_EXTENSION));
        let written = std::fs::create_dir_all(&dir)
            .map_err(anyhow::Error::from)
            .and_then(|()| file.write(&dir.join(&name)));
        if let Err(e) = written {
            self.log.error(format!("The keys could not be saved: {e:#}"));
            return;
        }
        let rel = format!("{}/{name}", project::ANIMATIONS);
        self.open_folder(project::ANIMATIONS);
        self.asset = Some(PathBuf::from(&rel));
        self.content_renaming = Some((rel.clone(), content::stem(&rel).to_owned()));
        self.show_content = true;
    }

    /// Gives the selected character the keys of a file, in place of her
    /// own, as one step; the sequence grows to hold them.
    fn load_keys(&mut self, rel: &str) {
        let file = match crate::sequence::KeysFile::read(&self.project.root.join(rel)) {
            Ok(f) => f,
            Err(e) => {
                self.log.error(format!("The keys could not be read: {e:#}"));
                return;
            }
        };
        let Some(object) = self
            .doc
            .selection()
            .filter(|o| matches!(o.content, Content::Character { .. }))
        else {
            return;
        };
        let (id, name) = (object.id, object.name.clone());
        // Keys pose a character while FK is on: switched on in the same
        // step as the keys come.
        let mut object = object.clone();
        if let Content::Character { pose_layer, .. } = &mut object.content {
            let layer = pose_layer.get_or_insert_with(Default::default);
            if !layer.fk_on {
                layer.fk_on = true;
                self.doc.edit(object, true);
            }
        }
        let mut sequence = self.doc.scene().sequence.clone();
        sequence.set_length(sequence.length.max(file.length));
        sequence.track_mut(id, &name).keys = file.keys;
        sequence.tidy();
        self.doc.edit_sequence(sequence, false);
        self.doc.end_gesture();
    }

    pub fn open_folder(&mut self, rel: &str) {
        let top = content::top(rel);
        if let Some(at) = project::FOLDERS.iter().position(|f| *f == top) {
            self.folder = at;
            self.subfolder = rel.to_owned();
            self.content_renaming = None;
        }
    }

    /// The folder imported animations go into: the open one when it is
    /// among the animations, else the project's Animations folder.
    pub fn animation_folder(&self) -> String {
        if content::top(&self.subfolder) == project::ANIMATIONS && self.project.root.join(&self.subfolder).is_dir() {
            self.subfolder.clone()
        } else {
            project::ANIMATIONS.to_owned()
        }
    }

    /// Lists the project's files again, after they changed on disk.
    pub fn refresh_content(&mut self) {
        self.story.stale = true;
        self.scene_pictures.clear();
        crate::templates::refresh();
        self.library.refresh(&self.project);
        self.animations.refresh(&self.project);
        self.read_daytimes();
        if !self.project.is_none() && !self.project.root.join(&self.subfolder).is_dir() {
            self.subfolder = project::FOLDERS[self.folder.min(project::FOLDERS.len() - 1)].to_owned();
        }
    }

    pub(crate) fn read_daytimes(&mut self) {
        for wrong in self.daytimes.refresh(&self.project, &mut self.doc) {
            self.log.warn(wrong);
        }
    }

    /// Copies animations into the project, as the import window asked.
    pub fn import_animations(&mut self, picks: &[crate::animations::Pick], by_category: bool) {
        if self.project.is_none() || picks.is_empty() {
            return;
        }
        let folder = self.animation_folder();
        let mods = self.project.mods_dir();
        let ties = self.animations.ties(&self.project);
        let needs_game = picks
            .iter()
            .any(|p| matches!(p.from, crate::animations::From::Installed { .. }));
        if self.scripted || picks.len() == 1 {
            let game = if needs_game { self.games.get(&mods).ok() } else { None };
            let done = crate::animations::import(&self.project, game, picks, &folder, by_category, &ties);
            self.imported_animations(done, &folder);
            return;
        }
        // Many clips take a while: a job copies them, and can be stopped
        // between two of them.
        let game = if needs_game {
            self.games.shared(&mods).ok()
        } else {
            None
        };
        let (project, picks, total) = (self.project.clone(), picks.to_vec(), picks.len() as u64);
        let (theirs, root) = (folder.clone(), self.project.root.clone());
        self.jobs.spawn(
            "Importing animations",
            Show::Notice,
            move |p| {
                let done = crate::animations::import_watched(
                    &project,
                    game.as_deref(),
                    &picks,
                    &theirs,
                    by_category,
                    &ties,
                    &mut |n, name| {
                        p.set(n as u64, total);
                        p.step(name);
                        !p.cancelled()
                    },
                );
                p.set(total, total);
                p.step(&crate::selector::counted(done.files.len(), "animation"));
                Ok(done)
            },
            move |st: &mut State, result| {
                // What was copied belongs to the project it was copied into.
                if let (Ok(done), true) = (result, st.project.root == root) {
                    st.imported_animations(done, &folder);
                }
            },
        );
    }

    /// Says what an import of animations did and shows the folder they
    /// went into.
    pub fn imported_animations(&mut self, done: crate::animations::Imported, folder: &str) {
        for problem in &done.problems {
            self.log.error(format!("Not imported: {problem}"));
        }
        if !done.files.is_empty() {
            let what = match done.files.len() {
                1 => format!("Imported {}", content::leaf(&done.files[0])),
                n => format!("Imported {n} animations"),
            };
            let size = if done.bytes == 0 {
                "already there".to_owned()
            } else {
                mods::size_text(done.bytes)
            };
            self.log.info(format!("{what} into {folder}: {size}"));
            self.asset = done.files.last().map(PathBuf::from);
        }
        self.refresh_content();
        self.open_folder(folder);
        self.show_content = true;
    }

    /// Imports from a file the user picked: an animation file is copied
    /// in, a zipmod opens the import window on the animations it lists.
    /// Copies a picked map file into the project.
    pub fn import_map_file(&mut self, path: &Path) {
        match crate::maps::copy_in(&self.project, path) {
            Ok((_, name)) => self.log.info(format!("Imported the map {name}")),
            Err(e) => self.log.error(format!("The map could not be imported: {e:#}")),
        }
    }

    /// Copies a sound file into the project's `Sounds` folder; the sound
    /// picker, when open, chooses it.
    pub fn import_sound_file(&mut self, path: &Path) {
        match crate::scene_sound::import(&self.project, path) {
            Ok(rel) => {
                self.log
                    .info(format!("Imported the sound {}", crate::content::leaf(&rel)));
                crate::timeline::sound::imported(self, &rel);
                self.refresh_content();
            }
            Err(e) => self.log.error(format!("The sound could not be imported: {e:#}")),
        }
    }

    pub fn import_animation_file(&mut self, path: &Path) {
        let extension = path
            .extension()
            .map(|e| e.to_string_lossy().to_lowercase())
            .unwrap_or_default();
        if extension == rk_chara::animation_file::EXTENSION {
            let pick = crate::animations::Pick {
                name: path.file_stem().unwrap_or_default().to_string_lossy().into_owned(),
                group: String::new(),
                category: String::new(),
                source: String::new(),
                h: None,
                from: crate::animations::From::File(path.to_owned()),
                half: None,
            };
            self.import_animations(&[pick], false);
        } else if extension == "zipmod" || extension == "zip" {
            self.importer = Some(crate::anim_import::Importer::new(Some(path.to_owned())));
        } else {
            self.log.error(format!(
                "{} is neither an animation file (.rkanim) nor a zipmod. A package (.rkpkg) is installed under \
                 Window, Packages first; its animations then show under Import from library.",
                path.display()
            ));
        }
    }

    /// Carries out something the Content panel asked of a file or a
    /// folder, and keeps the scene and the panels on what moved.
    pub fn file_op(&mut self, op: FileOp) {
        if self.project.is_none() {
            return;
        }
        self.scene_pictures.clear();
        let done: Result<Option<content::Moved>> = match op {
            FileOp::Rename(rel, name) => content::rename(&mut self.project, &rel, &name).map(Some),
            FileOp::Move(rel, folder) => content::move_into(&mut self.project, &rel, &folder).map(Some),
            FileOp::Duplicate(rel) => content::duplicate(&mut self.project, &rel).map(|copy| {
                self.asset = Some(PathBuf::from(copy));
                None
            }),
            FileOp::Delete(rel)
                if self.project.file.scene == rel || self.project.file.scene.starts_with(&format!("{rel}/")) =>
            {
                Err(anyhow::anyhow!("open another scene before deleting this one"))
            }
            FileOp::Delete(rel) => {
                let used = self.doc.scene().uses(&rel);
                self.story.forget(&self.project, &rel);
                content::trash(&mut self.project, &rel).map(|()| {
                    let name = content::leaf(&rel);
                    self.log
                        .info(format!("Moved {name} to the project's trash ({})", content::TRASH));
                    if used > 0 {
                        self.log.warn(format!("{used} objects of the scene still name {name}"));
                    }
                    if self.clipboard.as_ref().is_some_and(|(c, _)| *c == rel) {
                        self.clipboard = None;
                    }
                    if self.asset.as_deref() == Some(Path::new(&rel)) {
                        self.asset = None;
                    }
                    None
                })
            }
            FileOp::NewScene(folder) => self.project.create_scene(&folder, "Scene").map(|rel| {
                self.content_renaming = Some((rel.clone(), content::stem(&rel).to_owned()));
                self.renaming_in_tree = false;
                self.asset = Some(PathBuf::from(rel));
                None
            }),
            FileOp::NewScript(folder) => crate::editor::create(&self.project, &folder).map(|rel| {
                self.content_renaming = Some((rel.clone(), content::stem(&rel).to_owned()));
                self.renaming_in_tree = false;
                self.asset = Some(PathBuf::from(rel));
                None
            }),
            FileOp::NewFolder(inside) => content::new_folder(&self.project, &inside, "New folder").map(|folder| {
                self.content_renaming = Some((folder.clone(), content::leaf(&folder).to_owned()));
                // Named on its tile when it is made in the open folder, else
                // in the tree.
                self.renaming_in_tree = inside != self.subfolder;
                None
            }),
            FileOp::IntoNewFolder(items) => (|| {
                let Some(first) = items.first() else {
                    return Ok(None);
                };
                let beside = content::parent(first).to_owned();
                let folder = content::new_folder(&self.project, &beside, "New folder")?;
                let mut moved = content::Moved::default();
                for item in &items {
                    moved.0.extend(content::move_into(&mut self.project, item, &folder)?.0);
                }
                self.content_renaming = Some((folder.clone(), content::leaf(&folder).to_owned()));
                self.renaming_in_tree = beside != self.subfolder;
                Ok(Some(moved))
            })(),
            FileOp::Copy(rel) => {
                self.clipboard = Some((rel, false));
                Ok(None)
            }
            FileOp::Cut(rel) => {
                self.clipboard = Some((rel, true));
                Ok(None)
            }
            FileOp::Paste(folder) => match self.clipboard.clone() {
                Some((rel, true)) => {
                    self.clipboard = None;
                    content::move_into(&mut self.project, &rel, &folder).map(Some)
                }
                Some((rel, false)) => content::copy_into(&mut self.project, &rel, &folder).map(|copy| {
                    self.asset = Some(PathBuf::from(copy));
                    None
                }),
                None => Ok(None),
            },
            FileOp::Reveal(rel) => content::reveal(&self.project.root.join(rel)).map(|()| None),
            FileOp::SetIcon(rel) => {
                let picture = self.project.root.join(&rel);
                self.project
                    .set_picture(project::Picture::Icon, Some(&picture))
                    .map(|()| {
                        self.log
                            .info(format!("{} is the project's icon now", content::leaf(&rel)));
                        None
                    })
            }
            FileOp::CopyIn(rel) => self.copy_in(&rel).map(Some),
        };
        match done {
            Ok(Some(moved)) => self.follow(&moved),
            Ok(None) => {}
            Err(e) => self.log.error(format!("{e:#}")),
        }
        self.refresh_content();
    }

    /// Copies a linked animation into the project for good.
    fn copy_in(&mut self, rel: &str) -> Result<content::Moved> {
        use anyhow::Context;
        let item = self.animations.find(rel).cloned().context("no such animation")?;
        let ties = self.animations.ties(&self.project);
        let mods = self.project.mods_dir();
        let game = self.games.get(&mods)?;
        let (old, new) = crate::animations::copy_in(&mut self.project, game, &item, &ties)?;
        let moved = content::Moved(vec![(old, new)]);
        self.project.retarget(&|old| moved.target(old))?;
        Ok(moved)
    }

    /// Files of the project moved: the scene being edited, its history,
    /// the scene as saved and what the Content panel has open follow.
    fn follow(&mut self, moved: &content::Moved) {
        if moved.0.is_empty() {
            return;
        }
        let to = |old: &str| moved.target(old);
        self.doc.retarget(&to);
        self.saved.retarget(&to);
        self.story.follow(&to);
        let slashes = |p: &Path| p.to_string_lossy().replace('\\', "/");
        if let Some(new) = self.asset.as_deref().and_then(|a| to(&slashes(a))) {
            self.asset = Some(PathBuf::from(new));
        }
        if let Some(new) = to(&self.subfolder) {
            self.subfolder = new;
        }
        if let Some((rel, _)) = &mut self.clipboard {
            if let Some(new) = to(rel) {
                *rel = new;
            }
        }
        // Built characters are known by their card's path.
        if let Some(live) = self.live.as_mut() {
            live.retry();
        }
    }

    /// Adds the character of one of the project's cards to the scene,
    /// under the name the card has in the project.
    fn add_card(&mut self, card: PathBuf) {
        let listed = self.library.characters.iter().find(|c| c.file == card);
        let name = match listed {
            Some(entry) => entry.name.clone(),
            None => {
                self.log
                    .error(format!("{} is not one of the project's cards", card.display()));
                return;
            }
        };
        let file = self.project.resolve(&card);
        let id = self.doc.add_built(&name, crate::save_character::content(card, &file));
        // On a map she stands on its floor, where the camera looks.
        let on_map = self.doc.scene().objects().iter().any(|o| o.kind() == Kind::Map);
        if on_map {
            if let Some(live) = self.live.as_ref().filter(|l| l.on_map()) {
                let at = crate::scene::clean(live.cam.orbit.camera().target);
                self.doc.move_now(id, at);
            }
            self.settle.push(id);
        }
        self.unfold_to(id);
        // The camera goes to her once she is built.
        self.focus_pending = Some(id);
    }

    /// Puts the map's movable pieces in the scene once its build knows
    /// them.
    pub fn list_map_pieces(&mut self) {
        let Some(live) = self.live.as_ref() else { return };
        let Some((map, pieces)) = live.map_pieces() else { return };
        // The doors come from the map's bundle, read beside the build.
        let Some(doors) = live.map_doors() else { return };
        let listed = matches!(
            self.doc.scene().get(map).map(|o| &o.content),
            Some(Content::Map {
                pieces_listed: true,
                ..
            }) | None
        );
        if listed || (pieces.is_empty() && doors.is_empty()) {
            return;
        }
        let pieces = pieces.to_vec();
        let clean = !self.dirty();
        // Each kind's folder starts folded: a classroom has 25 desks.
        let folders = self.doc.list_pieces_now(map, &pieces, &doors);
        self.folded.extend(folders);
        if clean && self.game.is_none() {
            // The map brought them, not a change of the user's.
            self.saved = self.doc.scene().clone();
        }
    }

    /// Sets the characters waiting for the map's floor on it, once the
    /// map's meshes are there, in the step that added them. The camera
    /// goes to the first.
    pub fn settle_on_map(&mut self) {
        if self.settle.is_empty() {
            return;
        }
        let Some(live) = self.live.as_ref().filter(|l| l.on_map()) else {
            return;
        };
        let waiting = std::mem::take(&mut self.settle);
        let scene = self.doc.scene();
        // The map alone: no one stands on another character.
        let characters: Vec<ObjectId> = scene
            .objects()
            .iter()
            .filter(|o| o.kind() == Kind::Character)
            .map(|o| o.id)
            .collect();
        let surface = live.surface(scene, characters);
        let view = live.cam.orbit.camera();
        let to_camera = view.eye - view.target;
        let mut placed = Vec::new();
        for id in waiting {
            if scene.get(id).is_none() {
                continue;
            }
            let at = scene.world(id).w_axis.truncate();
            let Some(spot) = crate::surface::stand_spot(at, to_camera, &surface) else {
                continue;
            };
            let local = scene.parent_world(id).inverse().transform_point3(spot);
            if local.is_finite() {
                placed.push((id, crate::scene::clean(local)));
            }
        }
        drop(surface);
        if let Some((first, _)) = placed.first() {
            self.focus_pending = Some(*first);
        }
        for (id, at) in placed {
            self.doc.move_now(id, at);
        }
    }

    /// Turns the camera's first framing of an opened scene to the nearest
    /// side from which the map's walls and furniture do not hide the
    /// character, once the map's meshes are there. A desk between her and
    /// the camera would otherwise fill the view.
    pub fn clear_start_view(&mut self) {
        let Some(live) = self.live.as_ref() else { return };
        if live.view_checked || !live.framed() {
            return;
        }
        let has_map = self.doc.scene().objects().iter().any(|o| o.kind() == Kind::Map);
        if has_map && !live.on_map() {
            return;
        }
        let (home, focus) = live.cam.home();
        let turned = match focus {
            Some(_) if has_map => {
                let scene = self.doc.scene();
                let characters = scene
                    .objects()
                    .iter()
                    .filter(|o| o.kind() == Kind::Character)
                    .map(|o| o.id)
                    .collect();
                let surface = live.surface(scene, characters);
                clear_side(home, &surface)
            }
            _ => None,
        };
        let live = self.live.as_mut().expect("looked at above");
        live.view_checked = true;
        if let Some(orbit) = turned {
            // A game does not show the camera on its way there.
            let glide = live.cam.glide_time;
            if self.game.is_some() {
                live.cam.glide_time = 0.0;
            }
            live.cam.rehome(orbit, focus);
            live.cam.glide_time = glide;
        }
    }

    /// Opens the Maps library, to add a map to the scene.
    pub fn open_map_library(&mut self) {
        self.map_library = Some(crate::map_library::Shelf::open(self, true));
    }

    /// Opens the Maps library, to import a map into the project alone.
    pub fn open_map_import(&mut self) {
        self.map_library = Some(crate::map_library::Shelf::open(self, false));
    }

    /// Copies a map of the game, a package or a mod into the project, and
    /// with `to_scene` puts it in the scene. The copy is large, so a job
    /// does it.
    pub fn import_map(&mut self, entry: rk_map::list::Entry, to_scene: bool) {
        let name = rk_map::names::shown(&entry);
        let game = match self.games.shared(&self.project.mods_dir()) {
            Ok(game) => game,
            Err(e) => {
                self.log.error(format!("{name} could not be imported: {e:#}"));
                return;
            }
        };
        let project = self.project.clone();
        let job = format!("Importing {name}");
        let work = move |p: &crate::jobs::Progress| -> Result<(String, u64)> {
            let plan = crate::maps::plan(&game, &entry)?;
            p.set_bytes(0, plan.bytes());
            let file = crate::maps::import(&game, &project, &plan, &mut |bytes| {
                p.add(bytes);
                p.check()
            })?;
            Ok((file, plan.bytes()))
        };
        let done = move |st: &mut State, imported: Result<(String, u64)>| match imported {
            Ok((file, bytes)) => {
                st.log
                    .info(format!("Imported {name} as {file}, {}", mods::size_text(bytes)));
                if to_scene {
                    st.add_map(PathBuf::from(file));
                }
            }
            Err(e) if crate::jobs::was_cancelled(&e) => {
                st.log.info(format!("The import of {name} was cancelled"));
            }
            Err(e) => st.log.error(format!("{name} could not be imported: {e:#}")),
        };
        if self.scripted {
            let result = work(&crate::jobs::Progress::new(None));
            done(self, result);
            return;
        }
        self.jobs.spawn(&job, Show::Notice, work, done);
    }

    /// Puts a map of the project in the scene, named by its sidecar
    /// relative to the project. A scene has one map: one it has already
    /// is replaced, where it stands. The first map brings the camera to
    /// CharaStudio's starting view.
    pub fn add_map(&mut self, file: PathBuf) {
        let map = match crate::maps::MapFile::read(&self.project.resolve(&file)) {
            Ok(map) => map,
            Err(e) => {
                self.log.error(format!("The map could not be read: {e:#}"));
                return;
            }
        };
        let time = map.first_time();
        let there = self
            .doc
            .scene()
            .objects()
            .iter()
            .find(|o| o.kind() == Kind::Map)
            .cloned();
        let id = match there {
            Some(mut object) => {
                let (hide_walls, light_intensity, filter_decay, sun) = match object.content {
                    Content::Map {
                        hide_walls,
                        light_intensity,
                        filter_decay,
                        sun,
                        ..
                    } => (hide_walls, light_intensity, filter_decay, sun),
                    _ => (true, 1.0, 0.5, None),
                };
                object.name = self.doc.scene().free_name(&map.name);
                object.content = Content::Map {
                    map: file,
                    time,
                    hide_walls,
                    light_intensity,
                    filter_decay,
                    sun,
                    pieces_listed: false,
                };
                // The old map's pieces go with it; the new map lists its own.
                self.doc.remove_pieces_now(object.id);
                let id = object.id;
                self.doc.edit_scene(object, false);
                id
            }
            None => {
                let id = self.doc.add(&map.name, Content::map(file, time));
                // The effects that follow the map, where the scene has none.
                self.doc.add_map_effects();
                // The characters stand where the map has a floor, and the
                // camera goes to the first.
                self.settle = self
                    .doc
                    .scene()
                    .objects()
                    .iter()
                    .filter(|o| {
                        o.kind() == Kind::Character && o.parent.is_none_or(|p| self.doc.scene().is_kind_folder(p))
                    })
                    .map(|o| o.id)
                    .collect();
                if let Some(live) = self.live.as_mut() {
                    live.studio_camera();
                }
                id
            }
        };
        self.unfold_to(id);
    }

    /// Opens the folders around an object so that its row shows.
    fn unfold_to(&mut self, id: ObjectId) {
        self.scene_folded = false;
        let mut at = self.doc.scene().get(id).and_then(|o| o.parent);
        while let Some(folder) = at {
            self.folded.remove(&folder);
            at = self.doc.scene().get(folder).and_then(|o| o.parent);
        }
    }

    /// Switches to a mode; choosing the active mode again folds its tools.
    pub fn pick_mode(&mut self, mode: usize) {
        if self.mode == mode {
            self.palette_open = !self.palette_open;
        } else {
            self.mode = mode;
            self.palette_open = true;
        }
    }
}

/// The view nearest to `orbit`, turned around its target, from which
/// nothing stands between the character and the camera: from her middle
/// and her knees if a side allows, else from her middle. `None` when
/// `orbit` is as clear as any side, or no side is.
fn clear_side(orbit: crate::camera::Orbit, surface: &dyn crate::surface::Surface) -> Option<crate::camera::Orbit> {
    let open_from = |o: &crate::camera::Orbit, drop: f32| {
        let from = o.target - glam::Vec3::Y * drop;
        let to = o.camera().eye - from;
        let length = to.length();
        surface.meet(from, to / length).is_none_or(|far| far >= length - 0.05)
    };
    // Both ways round, a twelfth of a turn at a time.
    let sides = || {
        std::iter::once(orbit).chain(
            (1..=6)
                .flat_map(|k| [k as f32, -(k as f32)])
                .map(|k| crate::camera::Orbit {
                    yaw: orbit.yaw + k * std::f32::consts::TAU / 12.0,
                    ..orbit
                }),
        )
    };
    for drops in [&[0.0, 0.45][..], &[0.0][..]] {
        if let Some(side) = sides().find(|o| drops.iter().all(|d| open_from(o, *d))) {
            return (side != orbit).then_some(side);
        }
    }
    None
}

/// What Focus on `id` looks at: the object itself, or for a folder what
/// it holds, a character first, else the first thing in it that is not a
/// folder. `None` for a folder with nothing to look at.
pub fn focus_target(scene: &Scene, id: ObjectId) -> Option<ObjectId> {
    fn walk(scene: &Scene, folder: ObjectId, found: &mut Vec<ObjectId>) {
        for child in scene.children(Some(folder)) {
            match scene.get(child).map(|o| o.kind()) {
                Some(Kind::Folder) => walk(scene, child, found),
                Some(Kind::Scene | Kind::Animation | Kind::Pose) | None => {}
                Some(_) => found.push(child),
            }
        }
    }
    if scene.get(id)?.kind() != Kind::Folder {
        return Some(id);
    }
    let mut found = Vec::new();
    walk(scene, id, &mut found);
    let character = found
        .iter()
        .find(|c| scene.get(**c).is_some_and(|o| o.kind() == Kind::Character));
    character.or(found.first()).copied()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::Place;

    #[test]
    fn focus_on_a_folder_looks_at_what_it_holds() {
        use crate::scene::MapTime;
        let mut scene = Scene::new();
        let empty = scene.add("Empty", Content::Folder, None);
        let maps = scene.add("Map", Content::Folder, None);
        let map = scene.add(
            "Hallway",
            Content::map(PathBuf::from("Maps/a.rkmap"), MapTime::Day),
            Some(maps),
        );
        let group = scene.add("Group", Content::Folder, None);
        let inner = scene.add("Inner", Content::Folder, Some(group));
        let camera = scene.add("Camera", Content::camera(), Some(inner));
        assert_eq!(focus_target(&scene, empty), None);
        assert_eq!(focus_target(&scene, maps), Some(map));
        assert_eq!(focus_target(&scene, group), Some(camera));
        assert_eq!(focus_target(&scene, camera), Some(camera));
        let girl = scene.add(
            "Girl",
            Content::character(PathBuf::from("Characters/a.png")),
            Some(group),
        );
        assert_eq!(focus_target(&scene, group), Some(girl));
    }

    #[test]
    fn hide_others_keeps_the_selection_and_what_holds_it() {
        use crate::scene::MapTime;
        let project = Project::create(&scratch("hide-others").join("P"), "P").unwrap();
        let mut st = State::new(project, Scene::new());
        let group = st.doc.add_in("Group", Content::Folder, None);
        let anna = st
            .doc
            .add_in("Anna", Content::character("Characters/anna.png".into()), Some(group));
        let cup = st.doc.add_in("Cup", Content::Item, None);
        st.run(Command::Attach(anna, None));
        let bea = st.doc.add_character("Bea", "Characters/bea.png".into());
        let chair = st.doc.add_in("Chair", Content::Item, None);
        let map = st
            .doc
            .add_in("Hallway", Content::map("Maps/a.rkmap".into(), MapTime::Day), None);
        let camera = st.doc.add_in("Camera", Content::camera(), None);
        let visible = |st: &State, id| st.doc.scene().get(id).unwrap().visible;
        st.doc.selected = Some(anna);
        st.run(Command::HideOthers);
        // Characters, items and maps go; what holds Anna, what she holds
        // and the camera stay.
        assert!(!visible(&st, bea) && !visible(&st, chair) && !visible(&st, map));
        assert!(visible(&st, anna) && visible(&st, cup) && visible(&st, group) && visible(&st, camera));
        // One step of the history, and not a toggle.
        st.run(Command::HideOthers);
        assert!(!visible(&st, bea));
        st.run(Command::Undo);
        assert!(visible(&st, bea) && visible(&st, chair) && visible(&st, map));
    }

    #[test]
    fn isolate_again_shows_only_what_it_hid() {
        let project = Project::create(&scratch("isolate").join("P"), "P").unwrap();
        let mut st = State::new(project, Scene::new());
        let anna = st.doc.add_character("Anna", "Characters/anna.png".into());
        let bea = st.doc.add_character("Bea", "Characters/bea.png".into());
        let chair = st.doc.add_in("Chair", Content::Item, None);
        let cup = st.doc.add_in("Cup", Content::Item, None);
        let visible = |st: &State, id| st.doc.scene().get(id).unwrap().visible;
        // The cup was hidden before, and stays hidden.
        st.doc.set_visible_many(&[cup], false);
        st.doc.selected = Some(anna);
        st.run(Command::Isolate);
        assert!(!visible(&st, bea) && !visible(&st, chair));
        assert_eq!(st.focus_pending, Some(anna));
        assert_eq!(st.isolated, [bea, chair]);
        st.run(Command::Isolate);
        assert!(visible(&st, bea) && visible(&st, chair) && !visible(&st, cup));
        assert!(st.isolated.is_empty());
        // Undone, it is shown again: the next Isolate isolates anew.
        st.run(Command::Isolate);
        st.run(Command::Undo);
        assert!(visible(&st, bea));
        st.run(Command::Isolate);
        assert!(!visible(&st, bea) && !visible(&st, chair));
    }

    #[test]
    fn show_in_content_opens_the_file_s_folder() {
        let project = Project::create(&scratch("show-in-content").join("P"), "P").unwrap();
        let mut st = State::new(project, Scene::new());
        let anna = st.doc.add_character("Anna", "Characters/Girls/anna.png".into());
        let light = st.doc.add_in("Light", Content::of_kind(Kind::Light).unwrap(), None);
        st.doc.selected = Some(light);
        st.run(Command::ShowInContent);
        assert!(!st.show_content);
        st.doc.selected = Some(anna);
        st.run(Command::ShowInContent);
        assert!(st.show_content);
        assert_eq!(st.subfolder, "Characters/Girls");
        assert_eq!(st.assets, ["Characters/Girls/anna.png"]);
        assert_eq!(st.asset, Some(PathBuf::from("Characters/Girls/anna.png")));
    }

    #[test]
    fn the_status_bar_says_a_save_once() {
        let project = Project::create(&scratch("said").join("P"), "P").unwrap();
        let mut st = State::new(project, Scene::new());
        assert!(st.save());
        let said = st.said.clone().unwrap();
        assert_eq!(said.text, "Saved");
        // The log's line of it is the news the Console leaves out.
        assert_eq!(said.lines, st.log.lines.len());
        assert!(said.opacity().is_some());
    }

    #[test]
    fn keys_saved_as_an_animation_go_on_another_character() {
        let home = scratch("keys");
        let root = home.join("P");
        let project = Project::create(&root, "P").unwrap();
        let mut st = State::new(project, Scene::new());
        let anna = st.doc.add_character("Anna", "Characters/anna.png".into());
        let bea = st.doc.add_character("Bea", "Characters/bea.png".into());
        st.doc.selected = Some(anna);
        st.clock = 1.0;
        let neck = rk_chara::pose::BoneEdit {
            rot: glam::Quat::from_rotation_y(0.4),
            ..Default::default()
        };
        // With auto-key on, an edit of a bone without keys sets its key.
        st.anim.auto_key = true;
        crate::keying::write(&mut st, anna, "cf_j_neck", neck, false);
        st.anim.auto_key = false;
        st.run(Command::SaveKeys);
        let rel = "Animations/Anna keys.rkkeys".to_owned();
        assert!(root.join(&rel).is_file());
        st.doc.selected = Some(bea);
        st.run(Command::LoadKeys(rel));
        let keys = |st: &State, id| st.doc.scene().sequence.track(id).map(|t| t.keys.clone());
        assert_eq!(keys(&st, bea), keys(&st, anna));
        assert!(matches!(
            &st.doc.scene().get(bea).unwrap().content,
            Content::Character { pose_layer: Some(l), .. } if l.fk_on
        ));
        // One step: an undo takes the keys and FK away again.
        st.doc.undo();
        assert_eq!(keys(&st, bea), None);
        assert!(!matches!(
            &st.doc.scene().get(bea).unwrap().content,
            Content::Character { pose_layer: Some(l), .. } if l.fk_on
        ));
        let _ = std::fs::remove_dir_all(&home);
    }

    fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("renkatsu-state-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn content_actions_take_the_whole_selection() {
        let mut st = State::new(Project::none(), Scene::new());
        assert!(st.content_targets().is_empty());
        st.asset = Some(PathBuf::from("Animations/Run.rkanim"));
        assert_eq!(st.content_targets(), ["Animations/Run.rkanim"]);
        // The chosen item is part of a selection: all of it.
        st.assets = vec!["Animations/Wait.rkanim".into(), "Animations/Run.rkanim".into()];
        assert_eq!(
            st.content_targets(),
            ["Animations/Wait.rkanim", "Animations/Run.rkanim"]
        );
        // A chosen item outside the selection acts alone.
        st.asset = Some(PathBuf::from("Animations/Sit.rkanim"));
        assert_eq!(st.content_targets(), ["Animations/Sit.rkanim"]);
        // Top folders cannot be changed.
        st.asset = Some(PathBuf::from("Animations"));
        st.assets.clear();
        assert!(st.content_targets().is_empty());
    }

    #[test]
    fn the_play_controls_and_the_scene_reach_the_sound() {
        use crate::timeline::time::{press, Press};
        let mut st = State::new(Project::none(), Scene::new());
        let clip = std::sync::Arc::new(rk_audio::Decoded {
            rate: 100,
            channels: 1,
            samples: vec![0.5; 1000].into(),
        });
        let looped = rk_audio::PlayParams::new(rk_audio::Bus::Effects).looping();
        press(&mut st, Press::Play);
        st.tick(0.0);
        let id = st.audio.play(clip.clone(), looped).unwrap();
        press(&mut st, Press::Pause);
        st.tick(0.0);
        assert!(st.audio.is_paused() && st.audio.is_playing(id));
        press(&mut st, Press::Play);
        st.tick(0.0);
        assert!(!st.audio.is_paused());
        press(&mut st, Press::Stop);
        st.tick(0.0);
        assert_eq!(st.audio.active(), 0, "stop ends the loops");
        // The playback set directly, as the Timeline does, counts too.
        st.playback = Playback::Playing;
        st.tick(0.0);
        st.audio.play(clip.clone(), looped).unwrap();
        st.playback = Playback::Stopped;
        st.tick(0.0);
        assert_eq!(st.audio.active(), 0);
        // The scene's switch and volumes.
        let mut sound = st.doc.scene().sound;
        sound.effects = 0.5;
        st.doc.edit_sound(sound, false);
        st.tick(0.0);
        assert_eq!(st.audio.volumes().effects, 0.5);
        assert_eq!(st.audio.placement(), rk_audio::Placement::Improved);
        sound.placement = crate::scene::SoundPlacement::Game;
        st.doc.edit_sound(sound, false);
        st.tick(0.0);
        assert_eq!(st.audio.placement(), rk_audio::Placement::Game);
        sound.play = false;
        st.doc.edit_sound(sound, false);
        st.tick(0.0);
        assert!(st.audio.play(clip, looped).is_none());
        assert!(st.doc.undo());
        st.tick(0.0);
        assert!(st.audio.is_enabled());
    }

    /// An editor on a new, empty project.
    fn editor(home: &Path) -> State {
        let mut st = State::new(Project::none(), Scene::new());
        st.scripted = true;
        st.new_project(&home.join("P"), "P", 2).unwrap();
        st
    }

    /// The card and the animation file the scene's only character names.
    fn named(st: &State) -> (String, Option<String>) {
        let character = st.doc.scene().objects().iter().find_map(|o| match &o.content {
            Content::Character { card, .. } => Some((
                card.to_string_lossy().into_owned(),
                st.doc.scene().animation_at(o.id, 0.0).and_then(|a| a.file.clone()),
            )),
            _ => None,
        });
        character.expect("the scene has a character")
    }

    #[test]
    fn the_selection_drops_to_the_ground_in_one_step() {
        let mut st = State::new(Project::none(), Scene::new());
        let folder = st.doc.add("Folder", Content::Folder);
        st.doc.selected = Some(folder);
        let high = st.doc.add("High", Content::Item);
        st.doc.selected = None;
        let low = st.doc.add("Low", Content::Item);
        for (id, position) in [
            (folder, [0.0, 1.0, 0.0]),
            (high, [0.5, 2.0, 0.0]),
            (low, [1.0, -3.0, 0.0]),
        ] {
            let mut object = st.doc.scene().get(id).unwrap().clone();
            object.transform.position = position;
            st.doc.edit(object, false);
        }
        st.doc.clear_history();
        // One is three metres up in its folder, the other under the ground.
        st.doc.select_many(&[high, low]);
        st.run(Command::SnapToFloor);
        let at = |st: &State, id| st.doc.scene().world(id).w_axis.truncate();
        assert_eq!(at(&st, high), glam::Vec3::new(0.5, 0.0, 0.0));
        assert_eq!(at(&st, low), glam::Vec3::new(1.0, 0.0, 0.0));
        assert_eq!(st.doc.scene().get(high).unwrap().transform.position, [0.5, -1.0, 0.0]);
        st.run(Command::Undo);
        assert_eq!(at(&st, high).y, 3.0);
        assert_eq!(at(&st, low).y, -3.0);
        assert!(!st.doc.can_undo());
    }

    #[test]
    fn a_project_is_exported_under_the_name_that_was_picked() {
        let dir = std::env::temp_dir().join(format!("rk-export-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let project = Project::create(&dir.join("Town"), "Town").unwrap();
        let mut st = State::new(project, Scene::new());
        st.exporting = Some(dir.join("Town"));
        st.export_project(dir.join("Town v1.2"));
        while st.jobs.busy() {
            for apply in st.jobs.poll(0.0) {
                apply(&mut st);
            }
            std::thread::sleep(std::time::Duration::from_millis(1));
        }
        assert!(dir.join("Town v1.2.rkprojz").is_file());
        assert!(st.exporting.is_none());
        std::fs::remove_dir_all(&dir).unwrap();
    }

    #[test]
    fn the_selection_is_attached_to_the_object_selected_last() {
        let mut st = State::new(Project::none(), Scene::new());
        let light = st
            .doc
            .selection()
            .map(|o| o.id)
            .or(st.doc.scene().objects().first().map(|o| o.id))
            .unwrap();
        st.doc.selected = None;
        let cup = st.doc.add("Cup", Content::Item);
        st.doc.selected = None;
        let table = st.doc.add("Table", Content::Item);
        let parent = |st: &State, id| st.doc.scene().get(id).unwrap().parent;
        let items = parent(&st, table);
        st.doc.select_many(&[cup, light, table]);
        st.run(Command::AttachToLast);
        assert_eq!(
            (parent(&st, cup), parent(&st, light), parent(&st, table)),
            (Some(table), Some(table), items)
        );
        // Detached, they are at the top again.
        st.doc.select_many(&[cup, light]);
        st.run(Command::Unparent);
        assert_eq!((parent(&st, cup), parent(&st, light)), (None, None));
    }

    #[test]
    fn the_mouse_goes_back_and_forward_through_folders() {
        let home = scratch("history");
        let mut st = editor(&home);
        for folder in ["Animations/Dances", "Animations/Dances/Slow"] {
            std::fs::create_dir_all(st.project.root.join(folder)).unwrap();
        }
        st.go_to_folder("Animations");
        st.go_to_folder("Animations/Dances");
        st.go_to_folder("Animations/Dances/Slow");
        st.folder_history(true);
        assert_eq!(st.subfolder, "Animations/Dances");
        st.folder_history(true);
        assert_eq!(st.subfolder, "Animations");
        st.folder_history(false);
        assert_eq!(st.subfolder, "Animations/Dances");
        // A folder that is gone is passed over.
        std::fs::remove_dir_all(st.project.root.join("Animations/Dances/Slow")).unwrap();
        st.folder_history(false);
        assert_eq!(st.subfolder, "Animations/Dances");
        // Going somewhere new forgets the way forward.
        st.folder_history(true);
        st.go_to_folder("Characters");
        st.folder_history(false);
        assert_eq!(st.subfolder, "Characters");
        let _ = std::fs::remove_dir_all(&home);
    }

    /// Draws the Content panel for a few frames, then types `name` over
    /// what the rename field holds and presses Enter.
    fn type_a_name(st: &mut State, name: &str) {
        let k = Look {
            t: crate::theme::THEME,
            d: crate::design::Design::D.spec(),
        };
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let frame = |st: &mut State, events: Vec<egui::Event>| {
            let input = egui::RawInput {
                screen_rect: Some(egui::Rect::from_min_size(egui::Pos2::ZERO, egui::vec2(1200.0, 600.0))),
                events,
                ..Default::default()
            };
            ctx.run_ui(input, |ui| crate::content_panel::show(ui, &k, st))
                .textures_delta
                .clear();
        };
        for _ in 0..6 {
            frame(st, Vec::new());
        }
        let key = |key, modifiers| egui::Event::Key {
            key,
            physical_key: None,
            pressed: true,
            repeat: false,
            modifiers,
        };
        frame(
            st,
            vec![
                key(egui::Key::A, egui::Modifiers::COMMAND),
                egui::Event::Text(name.to_owned()),
            ],
        );
        frame(st, vec![key(egui::Key::Enter, egui::Modifiers::NONE)]);
        frame(st, Vec::new());
    }

    #[test]
    fn scenes_are_made_opened_and_deleted_from_the_content_panel() {
        let home = scratch("scenes-ui");
        let mut st = editor(&home);
        let root = st.project.root.clone();
        assert!(st.save());
        let first = st.project.file.scene.clone();
        st.open_folder("Scenes");
        st.refresh_content();
        st.focus = crate::panels::Panel::Content;
        // Made in Content: written, named on its tile, not opened.
        st.run(Command::File(FileOp::NewScene("Scenes".into())));
        type_a_name(&mut st, "Kitchen");
        assert!(root.join("Scenes/Kitchen.rkscene").is_file());
        assert_eq!(st.project.file.scene, first);
        // Opened: the project opens with it from now on.
        let ctx = egui::Context::default();
        st.ask(Command::OpenScene("Scenes/Kitchen.rkscene".into()), &ctx);
        assert_eq!(st.project.file.scene, "Scenes/Kitchen.rkscene");
        assert!(!st.dirty());
        // Deleting a scene asks first; the open one is refused.
        st.run(Command::DeleteFiles(vec![first.clone()]));
        assert!(root.join(&first).is_file(), "nothing goes before the answer");
        assert_eq!(st.modal, Some(Modal::DeleteScenes(vec![first.clone()])));
        st.modal = None;
        st.file_op(FileOp::Delete(first.clone()));
        assert!(!root.join(&first).is_file());
        st.file_op(FileOp::Delete("Scenes/Kitchen.rkscene".into()));
        assert!(root.join("Scenes/Kitchen.rkscene").is_file());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn files_and_folders_are_renamed_in_the_content_panel() {
        let home = scratch("rename-ui");
        let mut st = editor(&home);
        let root = st.project.root.clone();
        std::fs::write(root.join("Mods/a.zipmod"), b"mod").unwrap();
        st.open_folder("Mods");
        st.refresh_content();
        st.focus = crate::panels::Panel::Content;
        // A file chosen, then F2: named on its tile.
        st.asset = Some(PathBuf::from("Mods/a.zipmod"));
        st.run(Command::Rename);
        type_a_name(&mut st, "b");
        assert!(root.join("Mods/b.zipmod").is_file());
        assert!(st.content_renaming.is_none());
        // A new folder in the open one: named on its tile.
        st.run(Command::File(FileOp::NewFolder("Mods".into())));
        assert!(!st.renaming_in_tree);
        type_a_name(&mut st, "Old");
        assert!(root.join("Mods/Old").is_dir());
        // The folder's own menu, as its tile: Rename.
        st.content_renaming = Some(("Mods/Old".into(), "Old".into()));
        st.renaming_in_tree = false;
        type_a_name(&mut st, "Older");
        assert!(root.join("Mods/Older").is_dir());
        // With nothing chosen, F2 names the open folder in the tree, and
        // leaves the scene's selection alone.
        st.open_folder("Mods/Older");
        st.asset = None;
        st.run(Command::Rename);
        assert!(st.renaming.is_none());
        assert!(st.renaming_in_tree);
        type_a_name(&mut st, "Kept");
        assert!(root.join("Mods/Kept").is_dir());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn delete_acts_in_the_panel_last_worked_in() {
        let home = scratch("delete-focus");
        let mut st = editor(&home);
        let ctx = egui::Context::default();
        let light = st.doc.scene().key_light().map(|o| o.id).unwrap();
        st.doc.select_many(&[light]);
        // Working in Content: the scene's selection stays.
        st.focus = crate::panels::Panel::Content;
        st.act(crate::keymap::Action::Delete, &ctx);
        assert!(st.doc.scene().get(light).is_some());
        // In the Outliner it goes.
        st.focus = crate::panels::Panel::Outliner;
        st.act(crate::keymap::Action::Delete, &ctx);
        assert!(st.doc.scene().get(light).is_none());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_card_added_from_content_goes_into_the_characters_folder() {
        let home = scratch("content-folder");
        let mut st = editor(&home);
        std::fs::write(home.join("anna.png"), b"card").unwrap();
        let card = st.project.import_card(&home.join("anna.png"), "Anna").unwrap();
        st.project.save().unwrap();
        st.refresh_content();
        let folder_of = |st: &State| {
            let scene = st.doc.scene();
            let parent = scene.get(st.doc.selected.unwrap()).unwrap().parent;
            parent.and_then(|p| scene.get(p)).map(|o| o.name.clone())
        };
        // Whatever is selected: the key light, then an effect.
        for selected in ["Key light", "Bloom"] {
            st.doc.selected = st
                .doc
                .scene()
                .objects()
                .iter()
                .find(|o| o.name == selected)
                .map(|o| o.id);
            st.run(Command::AddCard(PathBuf::from(&card)));
            assert_eq!(
                folder_of(&st).as_deref(),
                Some("Characters"),
                "with {selected} selected"
            );
        }
        let folders = st
            .doc
            .scene()
            .objects()
            .iter()
            .filter(|o| o.name == "Characters")
            .count();
        assert_eq!(folders, 1);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_dropped_half_of_a_position_gives_the_partner_the_other_half() {
        use crate::pair_drop::{dropped, picked, Place};
        let home = scratch("pair");
        let mut st = editor(&home);
        let mut cards = Vec::new();
        for name in ["anna", "ben", "carl"] {
            std::fs::write(home.join(format!("{name}.png")), b"card").unwrap();
            cards.push(st.project.import_card(&home.join(format!("{name}.png")), name).unwrap());
        }
        st.project.save().unwrap();
        st.refresh_content();
        // The two halves of one position, each naming the other, and a
        // half of another position named the same.
        for (file, position, partner, female) in [
            ("Insertion F", "khs_f_00", "khs_m_00", true),
            ("Insertion M", "khs_m_00", "khs_f_00", false),
            ("Insertion", "khs_m_01", "khs_f_01", false),
        ] {
            let mut half = rk_chara::animation_file::sample(file, 2.0, true);
            half.meta.h = true;
            half.meta.state = "WLoop".into();
            half.meta.position = position.into();
            half.meta.female = female;
            half.meta.others = vec![rk_chara::dan_look::Part {
                controller: partner.into(),
                female: !female,
            }];
            half.write(&home.join(format!("{file}.rkanim"))).unwrap();
            st.import_animation_file(&home.join(format!("{file}.rkanim")));
        }
        for card in &cards {
            st.run(Command::AddCard(PathBuf::from(card)));
        }
        for c in &mut st.library.characters {
            c.male = c.name != "anna";
        }
        let id = |name: &str| st.doc.scene().objects().iter().find(|o| o.name == name).unwrap().id;
        let (anna, ben, carl) = (id("anna"), id("ben"), id("carl"));
        let played = |st: &State, who: ObjectId| {
            let sequence = &st.doc.scene().sequence;
            sequence
                .cards(who)
                .first()
                .map(|c| (c.clip.file.clone().unwrap_or_default(), c.group))
        };

        // Two men: a list asks which plays his half, and nothing is done
        // before.
        let female = "Animations/Insertion F.rkanim";
        let made = dropped(
            &mut st,
            anna,
            female,
            Place::Playhead(0.0),
            egui::Pos2::ZERO,
            false,
            false,
        );
        assert_eq!(made, None);
        let pending = st.pair_pick.take().expect("a list asks who");
        assert_eq!(pending.candidates, [ben, carl]);
        assert_eq!(played(&st, anna), None);
        let folder = st.doc.scene().get(anna).unwrap().parent;
        picked(&mut st, pending, carl);
        let (hers, group) = played(&st, anna).unwrap();
        let (his, his_group) = played(&st, carl).unwrap();
        assert_eq!((hers.as_str(), his.as_str()), (female, "Animations/Insertion M.rkanim"));
        assert!(group.is_some() && group == his_group, "one group");
        assert_eq!(played(&st, ben), None);
        // One step of the history takes both back, and the snap.
        assert_eq!(st.doc.scene().get(anna).unwrap().parent, Some(carl));
        st.doc.undo();
        assert_eq!((played(&st, anna), played(&st, carl)), (None, None));
        assert_eq!(st.doc.scene().get(anna).unwrap().parent, folder);

        // Her half let go on a man: he gets his, she hers, without asking,
        // as she is the only woman.
        dropped(
            &mut st,
            ben,
            female,
            Place::Playhead(0.0),
            egui::Pos2::ZERO,
            false,
            false,
        )
        .unwrap();
        assert!(st.pair_pick.is_none());
        assert_eq!(played(&st, ben).unwrap().0, "Animations/Insertion M.rkanim");
        assert_eq!(played(&st, anna).unwrap().0, female);
        // Alt drops the half alone.
        st.doc.undo();
        dropped(
            &mut st,
            ben,
            female,
            Place::Playhead(0.0),
            egui::Pos2::ZERO,
            true,
            false,
        )
        .unwrap();
        assert_eq!(
            (played(&st, ben).unwrap().0.as_str(), played(&st, anna)),
            (female, None)
        );
        let _ = std::fs::remove_dir_all(&home);
    }

    /// A project with a character of each name, those of `men` men, and a
    /// file for each part of the positions, given as their controllers:
    /// `f_` is a female's.
    fn cast_of(home: &Path, names: &[&str], men: &[&str], positions: &[&[&str]]) -> (State, Vec<ObjectId>) {
        let mut st = editor(home);
        let mut cards = Vec::new();
        for name in names {
            std::fs::write(home.join(format!("{name}.png")), b"card").unwrap();
            cards.push(st.project.import_card(&home.join(format!("{name}.png")), name).unwrap());
        }
        st.project.save().unwrap();
        st.refresh_content();
        for parts in positions {
            let part = |c: &str| rk_chara::dan_look::Part {
                controller: c.to_owned(),
                female: c.starts_with("f_"),
            };
            for own in *parts {
                let mut file = rk_chara::animation_file::sample(own, 2.0, true);
                file.meta.h = true;
                file.meta.state = "WLoop".into();
                file.meta.position = (*own).to_owned();
                file.meta.female = own.starts_with("f_");
                file.meta.others = parts.iter().filter(|c| c != &own).map(|c| part(c)).collect();
                file.write(&home.join(format!("{own}.rkanim"))).unwrap();
                st.import_animation_file(&home.join(format!("{own}.rkanim")));
            }
        }
        for card in &cards {
            st.run(Command::AddCard(PathBuf::from(card)));
        }
        for c in &mut st.library.characters {
            c.male = men.contains(&c.name.as_str());
        }
        let id = |name: &&str| st.doc.scene().objects().iter().find(|o| o.name == **name).unwrap().id;
        let ids = names.iter().map(id).collect();
        (st, ids)
    }

    /// What each plays, by its file's name, and whether it is one group.
    fn plays(st: &State, who: &[ObjectId]) -> (Vec<String>, bool) {
        let sequence = &st.doc.scene().sequence;
        let cards: Vec<_> = who.iter().map(|&o| sequence.cards(o).first()).collect();
        let name = |c: &Option<&crate::sequence::Card>| {
            let file = c.and_then(|c| c.clip.file.clone()).unwrap_or_default();
            file.trim_start_matches("Animations/")
                .trim_end_matches(".rkanim")
                .to_owned()
        };
        let groups: Vec<Option<u32>> = cards.iter().flatten().map(|c| c.group).collect();
        let one = groups.iter().all(|g| g.is_some() && *g == groups[0]);
        (cards.iter().map(name).collect(), one)
    }

    #[test]
    fn a_dropped_part_casts_everyone_in_the_position() {
        use crate::pair_drop::{dropped, picked, Place};
        let home = scratch("cast");
        let positions: &[&[&str]] = &[&["f_3a", "f_3b", "m_3"], &["f_2a", "f_2b"]];
        let (mut st, ids) = cast_of(&home, &["anna", "beth", "cleo", "dan"], &["dan"], positions);
        let [anna, beth, cleo, dan] = ids[..] else { panic!() };
        let put = |st: &mut State, who: ObjectId, file: &str| {
            let rel = format!("Animations/{file}.rkanim");
            let (place, at) = (Place::Playhead(0.0), egui::Pos2::ZERO);
            dropped(st, who, &rel, place, at, false, false)
        };

        // Her part of three on Anna: the only man takes his, and a list
        // asks which of the other two women takes the second.
        assert_eq!(put(&mut st, anna, "f_3b"), None);
        let pending = st.pair_pick.take().expect("a list asks who");
        assert_eq!(pending.candidates, [beth, cleo]);
        assert_eq!(pending.casting.given.len(), 1);
        picked(&mut st, pending, cleo).unwrap();
        let (played, one) = plays(&st, &[anna, cleo, dan]);
        assert_eq!(played, ["f_3b", "f_3a", "m_3"]);
        assert!(one, "one group");
        let scene = st.doc.scene();
        assert!(scene.bound(anna, dan) && scene.bound(cleo, dan) && scene.bound(anna, cleo));
        assert!(!scene.bound(beth, dan));
        assert!(plays(&st, &[beth]).0[0].is_empty());

        // The man's part on a woman gives her one of hers, and those who
        // are together already are not asked for.
        put(&mut st, cleo, "m_3").unwrap();
        assert!(st.pair_pick.is_none());
        assert_eq!(plays(&st, &[anna, cleo, dan]).0, ["f_3b", "f_3a", "m_3"]);

        // Two women's position: the one who is bound to her takes the
        // other part.
        put(&mut st, anna, "f_2a").unwrap();
        assert_eq!(plays(&st, &[anna, cleo]), (vec!["f_2a".into(), "f_2b".into()], true));

        // One step of the history takes a cast of three back.
        for _ in 0..3 {
            st.doc.undo();
        }
        assert_eq!(plays(&st, &[anna, cleo, dan]).0, ["", "", ""]);
        assert!(!st.doc.scene().bound(anna, dan) && !st.doc.scene().bound(cleo, dan));
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_part_nobody_can_play_stays_empty_and_snapping_groups_everyone() {
        use crate::pair_drop::{dropped, Place};
        let home = scratch("cast-few");
        let positions: &[&[&str]] = &[&["f_1", "f_2", "f_3", "f_4", "m_1"]];
        let (mut st, ids) = cast_of(&home, &["anna", "beth", "dan"], &["dan"], positions);
        let [anna, beth, dan] = ids[..] else { panic!() };
        let put = |st: &mut State, who: ObjectId, file: &str, alone: bool| {
            let rel = format!("Animations/{file}.rkanim");
            let (place, at) = (Place::Playhead(0.0), egui::Pos2::ZERO);
            dropped(st, who, &rel, place, at, alone, false).unwrap();
        };
        // Two women for four parts: each gets one, without asking.
        put(&mut st, dan, "m_1", false);
        assert!(st.pair_pick.is_none());
        assert_eq!(
            plays(&st, &[anna, beth, dan]),
            (vec!["f_1".into(), "f_2".into(), "m_1".into()], true)
        );
        st.doc.undo();

        // Each part put on by hand, then snapped one by one: one group.
        put(&mut st, dan, "m_1", true);
        put(&mut st, anna, "f_3", true);
        put(&mut st, beth, "f_2", true);
        assert!(!plays(&st, &[anna, beth, dan]).1);
        st.snap(anna, dan);
        st.snap(beth, dan);
        assert_eq!(
            plays(&st, &[anna, beth, dan]),
            (vec!["f_3".into(), "f_2".into(), "m_1".into()], true)
        );
        let _ = std::fs::remove_dir_all(&home);
    }

    /// With AiComi's content: a card comes in by the threads that serve the
    /// window, and one without mods asks nothing.
    #[test]
    fn a_card_is_read_in_the_background() {
        let bytes =
            rk_chara::aicomi::shared().and_then(|i| i.text("custom/presets_f_00.unity3d", "ill_Default_Female"));
        let Ok(bytes) = bytes else {
            eprintln!("skipped: no AiComi content");
            return;
        };
        let home = scratch("import");
        let card = home.join("card.png");
        let project = Project::create(&home.join("P"), "P").unwrap();
        std::fs::write(&card, bytes).unwrap();
        let mut st = State::new(project, Scene::new());
        st.begin_import(Import {
            path: card,
            place: true,
            ask: true,
            name: Some("Anna".to_owned()),
            first: false,
        });
        assert_eq!(st.importing, 1);
        for n in 0..1200 {
            st.tick(f64::from(n) * 0.05);
            if st.importing == 0 {
                break;
            }
            std::thread::sleep(std::time::Duration::from_millis(50));
        }
        assert!(st.importing == 0 && st.modal.is_none());
        assert_eq!(st.project.file.characters.len(), 1);
        assert!(st.doc.scene().objects().iter().any(|o| o.name == "Anna"));
        let _ = std::fs::remove_dir_all(&home);
    }

    /// With the games: one part of a position in the project is enough,
    /// the others' are copied in from what is installed, of either game
    /// and for two, three and five.
    #[test]
    fn a_dropped_part_brings_the_others_from_what_is_installed() {
        use crate::pair_drop::{dropped, Place};
        let home = scratch("cast-real");
        let names = ["anna", "beth", "cleo", "dora", "dan", "eric"];
        let (mut st, ids) = cast_of(&home, &names, &["dan", "eric"], &[]);
        // The content opens at once, not in the background.
        st.scripted = true;
        let Some(game) = st.content() else {
            eprintln!("skipped: no game");
            return;
        };
        let library = rk_chara::animations::Library::read(&game);
        let halves = rk_chara::dan_look::Halves::read_all(&game);
        let entries = crate::anim_import::listed(&library, None, &|s| s.label().to_owned(), Some(&halves));
        let of_aicomi = |e: &crate::anim_import::Entry| e.source == rk_chara::animations::Source::Aicomi;
        let mut seen = std::collections::BTreeSet::new();
        for whole in entries.iter().filter(|e| !e.cast.is_empty()) {
            let women = whole.cast.iter().filter(|p| p.half.as_ref().is_some_and(|h| h.female));
            let kind = (of_aicomi(whole), women.count(), whole.cast.len());
            if !seen.insert(kind) {
                continue;
            }
            // The first woman's part alone, on Anna.
            st.import_animations(&[whole.cast[0].pick()], false);
            // The import lists the cards again, which these are none of.
            for c in &mut st.library.characters {
                c.male = ["dan", "eric"].contains(&c.name.as_str());
            }
            let rel = st.asset.clone().unwrap().to_string_lossy().into_owned();
            let (place, at) = (Place::Playhead(0.0), egui::Pos2::ZERO);
            dropped(&mut st, ids[0], &rel, place, at, false, false);
            // Whoever is asked for, the first will do.
            while let Some(pending) = st.pair_pick.take() {
                let who = pending.candidates[0];
                crate::pair_drop::picked(&mut st, pending, who);
            }
            let sequence = &st.doc.scene().sequence;
            let group = sequence.cards(ids[0])[0].group;
            let log = &st.log.lines;
            assert!(
                group.is_some(),
                "{kind:?} {}: a group; {:?}",
                whole.category,
                log.last()
            );
            let together = ids
                .iter()
                .filter(|&&o| sequence.cards(o).first().is_some_and(|c| c.group == group));
            assert_eq!(together.count(), whole.cast.len(), "{kind:?} {}", whole.category);
            eprintln!("{kind:?} {} {}", whole.category, whole.name);
            st.doc.undo();
        }
        let _ = std::fs::remove_dir_all(&home);
        for aicomi in [false, true] {
            if seen.iter().any(|k| k.0 == aicomi) {
                assert!(
                    seen.contains(&(aicomi, 2, 3)) && seen.contains(&(aicomi, 1, 3)),
                    "{seen:?}"
                );
            }
        }
    }

    #[test]
    fn what_content_does_to_files_keeps_the_scene_on_them() {
        let home = scratch("files");
        let mut st = editor(&home);
        std::fs::write(home.join("anna.png"), b"card").unwrap();
        let card = st.project.import_card(&home.join("anna.png"), "Anna").unwrap();
        st.project.save().unwrap();
        st.refresh_content();
        rk_chara::animation_file::sample("Spin", 3.0, true)
            .write(&home.join("Spin.rkanim"))
            .unwrap();
        // An animation file is copied into the project and shown there.
        st.import_animation_file(&home.join("Spin.rkanim"));
        std::fs::remove_file(home.join("Spin.rkanim")).unwrap();
        assert_eq!(st.asset, Some(PathBuf::from("Animations/Spin.rkanim")));
        assert_eq!(project::FOLDERS[st.folder], "Animations");
        assert_eq!(st.subfolder.as_str(), "Animations");
        assert!(std::mem::take(&mut st.show_content));
        // Anything else is refused with a word about what to do.
        st.import_animation_file(&home.join("pack.rkpkg"));
        assert!(st.log.lines.last().unwrap().2.contains("Window, Packages"));

        st.run(Command::AddCard(PathBuf::from(&card)));
        let spin = st.animations.items[0].reference();
        st.run(Command::Animate(Some(spin)));
        assert!(st.save());
        assert_eq!(
            named(&st),
            ("Characters/anna.png".into(), Some("Animations/Spin.rkanim".into()))
        );

        // Rename the card; make a folder, name it and move the animation in.
        st.run(Command::File(FileOp::Rename(card, "Anna Kato".into())));
        st.run(Command::File(FileOp::NewFolder("Animations".into())));
        let (folder, text) = st.content_renaming.clone().expect("the new folder is being named");
        assert_eq!(
            (folder.as_str(), text.as_str()),
            ("Animations/New folder", "New folder")
        );
        st.run(Command::File(FileOp::Rename(folder, "Dances".into())));
        st.asset = Some(PathBuf::from("Animations/Spin.rkanim"));
        st.run(Command::File(FileOp::Move(
            "Animations/Spin.rkanim".into(),
            "Animations/Dances".into(),
        )));
        let moved = (
            "Characters/Anna Kato.png".to_owned(),
            Some("Animations/Dances/Spin.rkanim".to_owned()),
        );
        assert_eq!(named(&st), moved);
        assert_eq!(st.asset, Some(PathBuf::from("Animations/Dances/Spin.rkanim")));
        assert_eq!(st.library.characters[0].name, "Anna Kato");
        assert_eq!(st.animations.items[0].rel, "Animations/Dances/Spin.rkanim");
        // The scene on disk followed, so nothing is unsaved, and the
        // project opens with the files where they are.
        assert!(!st.dirty());
        let (_, on_disk, _) = Project::open(&st.project.root).unwrap();
        assert_eq!(&on_disk, st.doc.scene());
        // Undoing the animation and doing it again keeps the new path.
        st.run(Command::Undo);
        assert_eq!(named(&st), (moved.0.clone(), None));
        st.run(Command::Redo);
        assert_eq!(named(&st), moved);

        // Cut and paste moves it back; copy and paste makes a copy.
        st.run(Command::File(FileOp::Cut("Animations/Dances/Spin.rkanim".into())));
        st.run(Command::File(FileOp::Paste("Animations".into())));
        assert_eq!(named(&st).1.as_deref(), Some("Animations/Spin.rkanim"));
        assert_eq!(st.clipboard, None);
        st.run(Command::File(FileOp::Copy("Animations/Spin.rkanim".into())));
        st.run(Command::File(FileOp::Paste("Animations/Dances".into())));
        st.run(Command::File(FileOp::Duplicate("Animations/Spin.rkanim".into())));
        let files: Vec<&str> = st.animations.items.iter().map(|i| i.rel.as_str()).collect();
        assert_eq!(
            files,
            [
                "Animations/Spin.rkanim",
                "Animations/Spin 2.rkanim",
                "Animations/Dances/Spin.rkanim"
            ]
        );
        assert_eq!(named(&st).1.as_deref(), Some("Animations/Spin.rkanim"));

        // Deleting what the scene uses says so, and the file can be found.
        st.run(Command::File(FileOp::Delete("Animations/Spin.rkanim".into())));
        assert!(st.project.root.join(".renkatsu/trash/1/Spin.rkanim").is_file());
        assert!(st.log.lines.last().unwrap().2.contains("1 objects of the scene"));
        assert_eq!(st.animations.items.len(), 2);
        // What cannot be done is said in the console and changes nothing.
        st.run(Command::File(FileOp::Rename("Animations".into(), "Clips".into())));
        assert_eq!(st.log.lines.last().unwrap().0, 2);
        assert!(st.project.root.join("Animations").is_dir());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn move_into_new_folder_puts_the_items_in_a_folder_beside_them() {
        let dir = scratch("into-new").join("P");
        let mut st = State::new(Project::create(&dir, "P").unwrap(), Scene::new());
        let sub = dir.join("Animations/Sub");
        std::fs::create_dir_all(&sub).unwrap();
        std::fs::write(sub.join("a.rkanim"), b"x").unwrap();
        std::fs::write(sub.join("b.rkanim"), b"x").unwrap();
        st.run(Command::File(FileOp::IntoNewFolder(vec![
            "Animations/Sub/a.rkanim".into(),
            "Animations/Sub/b.rkanim".into(),
        ])));
        assert!(sub.join("New folder/a.rkanim").is_file());
        assert!(sub.join("New folder/b.rkanim").is_file());
        let (folder, _) = st.content_renaming.clone().expect("named next");
        assert_eq!(folder, "Animations/Sub/New folder");
    }
    #[test]
    fn the_outliners_commands_act_on_the_scene() {
        let home = scratch("scene");
        let mut st = editor(&home);
        let names = |st: &State| -> Vec<(usize, String)> {
            let scene = st.doc.scene();
            scene
                .rows()
                .into_iter()
                .map(|(depth, id)| (depth, scene.get(id).unwrap().name.clone()))
                .collect()
        };
        let row = |depth: usize, name: &str| (depth, name.to_owned());
        // A new scene's lights and effects, in their folders.
        let start = names(&st);
        let with = |rows: &[(usize, String)]| [start.clone(), rows.to_vec()].concat();
        st.run(Command::Add(Kind::Folder));
        let folder = st.doc.selected.unwrap();
        st.run(Command::Add(Kind::Camera));
        let camera = st.doc.selected.unwrap();
        // A folder inside the selected folder, which is then being named.
        st.doc.selected = Some(folder);
        st.run(Command::AddChildFolder);
        let child = st.doc.selected.unwrap();
        assert_eq!(st.renaming.as_ref().map(|r| r.0), Some(child));
        assert_eq!(
            names(&st),
            with(&[row(0, "Folder"), row(1, "Camera"), row(1, "Folder 2")])
        );
        // Its children are selected together, hidden together and taken
        // out of it together.
        st.doc.selected = Some(folder);
        st.run(Command::SelectChildren);
        assert_eq!(st.doc.selected_all(), [camera, child]);
        st.run(Command::ToggleHidden);
        assert!(!st.doc.scene().get(camera).unwrap().visible && !st.doc.scene().get(child).unwrap().visible);
        st.run(Command::Undo);
        st.doc.select_many(&[camera, child]);
        st.run(Command::Unparent);
        assert_eq!(
            names(&st),
            with(&[row(0, "Folder"), row(0, "Camera"), row(0, "Folder 2")])
        );
        st.run(Command::Undo);
        assert_eq!(st.doc.scene().get(camera).unwrap().parent, Some(folder));

        // Copy the folder, paste it at the top; cut the copy again.
        st.doc.selected = Some(folder);
        st.run(Command::Copy);
        st.doc.selected = None;
        st.run(Command::Paste);
        let pasted = st.doc.selected.unwrap();
        assert_eq!(st.focus_pending, Some(pasted));
        assert_eq!(
            names(&st)[start.len() + 3..],
            [row(0, "Folder 3"), row(1, "Camera 2"), row(1, "Folder 4")]
        );
        st.run(Command::Cut);
        assert_eq!(names(&st).len(), start.len() + 3);
        assert_eq!(st.scene_clipboard.objects.len(), 3);
        // Focus asks the viewport for the selection.
        st.doc.selected = Some(camera);
        st.focus_pending = None;
        st.run(Command::Focus);
        assert_eq!(st.focus_pending, Some(camera));
        // Several selected objects go with one Delete, and come back with
        // one undo.
        st.doc.select_many(&[camera, child]);
        st.run(Command::Delete);
        assert_eq!(names(&st), with(&[row(0, "Folder")]));
        st.run(Command::Undo);
        assert_eq!(names(&st).len(), start.len() + 3);
        assert!(st.doc.scene().can_place(camera, Place::Into(None)));
        let _ = std::fs::remove_dir_all(&home);
    }
}
