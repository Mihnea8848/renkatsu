// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Studio settings that belong to the user rather than a project, kept in a
//! small text file in the user's configuration folder: `~/.config/renkatsu`
//! on Linux (or `$XDG_CONFIG_HOME/renkatsu`), `%APPDATA%\Renkatsu` on Windows.

use crate::editor::ScriptColors;
use serde::{Deserialize, Serialize};
use std::path::PathBuf;

/// How often the editor redraws.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "kebab-case")]
pub enum FrameRate {
    /// Every frame, in step with the display's refresh rate.
    #[default]
    Monitor,
    /// Every frame, as fast as the GPU allows, without waiting for the
    /// display. Mostly for measuring.
    Uncapped,
    /// Only when something changes, to save power.
    PowerSaving,
}

impl FrameRate {
    pub const ALL: [FrameRate; 3] = [FrameRate::Monitor, FrameRate::Uncapped, FrameRate::PowerSaving];

    pub fn label(self) -> &'static str {
        match self {
            FrameRate::Monitor => "Monitor refresh rate",
            FrameRate::Uncapped => "Uncapped",
            FrameRate::PowerSaving => "Power saving",
        }
    }

    /// Whether the window waits for the display before showing a frame.
    /// This is chosen when the window opens, so changing it needs a restart.
    pub fn vsync(self) -> bool {
        self != FrameRate::Uncapped
    }

    /// Whether the editor draws a new frame even when nothing changed.
    pub fn continuous(self) -> bool {
        self != FrameRate::PowerSaving
    }
}

/// The mascot the studio shows.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default, Serialize, Deserialize)]
#[serde(rename_all = "kebab-case")]
pub enum Mascot {
    #[default]
    Katsumi,
    Renka,
    /// Either of the two, drawn anew at each start.
    Random,
}

impl Mascot {
    pub const ALL: [Mascot; 3] = [Mascot::Katsumi, Mascot::Renka, Mascot::Random];

    pub fn label(self) -> &'static str {
        match self {
            Mascot::Katsumi => "Katsumi",
            Mascot::Renka => "Renka",
            Mascot::Random => "Random",
        }
    }

    /// The one of the two that shows, the same until Renkatsu is closed.
    pub fn shown(self) -> Mascot {
        static DRAWN: std::sync::LazyLock<Mascot> =
            std::sync::LazyLock::new(|| [Mascot::Katsumi, Mascot::Renka][crate::brand::chance(2) as usize]);
        match self {
            Mascot::Random => *DRAWN,
            one => one,
        }
    }
}

/// When something that moves by itself does so in the editor.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "kebab-case")]
pub enum Runs {
    Off,
    /// Only while the scene plays; a stopped or paused scene stands still.
    #[default]
    WhilePlaying,
    Always,
}

impl Runs {
    pub const ALL: [Runs; 3] = [Runs::Off, Runs::WhilePlaying, Runs::Always];

    pub fn label(self) -> &'static str {
        match self {
            Runs::Off => "Off",
            Runs::WhilePlaying => "While playing",
            Runs::Always => "Always",
        }
    }

    /// Whether it moves in a scene that plays, or in one that does not.
    pub fn now(self, playing: bool) -> bool {
        self == Runs::Always || playing && self == Runs::WhilePlaying
    }
}

/// In-Editor Simulation: when each thing that moves by itself does so.
/// A game shows all of it.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(default, rename_all = "kebab-case")]
pub struct Simulation {
    pub hair: Runs,
    pub clothes: Runs,
    pub body: Runs,
    pub accessories: Runs,
    /// The eyes blink and their highlights shake.
    pub blinking: Runs,
    /// The map's doors swing when switched, its stage lights move.
    pub map_objects: Runs,
}

impl Simulation {
    /// The name of the row that sets all of them.
    pub const ALL: &'static str = "All options";
    /// What that row says when they differ.
    pub const MIXED: &'static str = "Mixed";

    /// Each thing with its name, as the menu and Preferences list them.
    pub fn rows(&mut self) -> [(&'static str, &mut Runs); 6] {
        [
            ("Hair", &mut self.hair),
            ("Clothes", &mut self.clothes),
            ("Body", &mut self.body),
            ("Accessories", &mut self.accessories),
            ("Blinking", &mut self.blinking),
            ("Map objects", &mut self.map_objects),
        ]
    }

    /// The physics, in the order of `rk_chara::physics::Belongs::ALL`.
    pub fn physics(&self) -> [Runs; 4] {
        [self.hair, self.clothes, self.body, self.accessories]
    }

    /// What all of them are set to, or `None` when they differ.
    pub fn all(&self) -> Option<Runs> {
        (*self == Simulation::of(self.hair)).then_some(self.hair)
    }

    /// All of them set to `runs`.
    pub fn of(runs: Runs) -> Simulation {
        Simulation {
            hair: runs,
            clothes: runs,
            body: runs,
            accessories: runs,
            blinking: runs,
            map_objects: runs,
        }
    }
}

/// How the project selector lays out the recent projects.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "kebab-case")]
pub enum ProjectView {
    /// Tiles with large pictures.
    #[default]
    Grid,
    /// Rows with the details in columns.
    List,
}

/// How many projects the list of recent ones keeps.
const RECENT: usize = 10;

/// A project in the list of recent ones.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(from = "RecentText")]
pub struct Recent {
    /// The project folder.
    pub path: PathBuf,
    /// When it was last opened, in seconds since 1970; 0 when not known.
    pub opened: u64,
}

/// A recent project as the settings file may hold it: the folder alone, as
/// the first builds wrote it, or with the time.
#[derive(Deserialize)]
#[serde(untagged)]
enum RecentText {
    Path(PathBuf),
    Entry {
        path: PathBuf,
        #[serde(default)]
        opened: u64,
    },
}

impl From<RecentText> for Recent {
    fn from(text: RecentText) -> Recent {
        match text {
            RecentText::Path(path) => Recent { path, opened: 0 },
            RecentText::Entry { path, opened } => Recent { path, opened },
        }
    }
}

/// Opens a web page in the user's browser.
pub fn open_url(url: &str) {
    let opened = if cfg!(windows) {
        std::process::Command::new("explorer").arg(url).spawn()
    } else if cfg!(target_os = "macos") {
        std::process::Command::new("open").arg(url).spawn()
    } else {
        std::process::Command::new("xdg-open").arg(url).spawn()
    };
    if let Err(e) = opened {
        eprintln!("could not open {url}: {e}");
    }
}

/// Now, in seconds since 1970.
pub fn now() -> u64 {
    std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map_or(0, |d| d.as_secs())
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Settings {
    pub frame_rate: FrameRate,
    /// Start on the project selector rather than in the last project.
    pub show_project_selector: bool,
    /// The view of the recent projects the selector was left in.
    pub project_view: ProjectView,
    /// The projects opened last, the latest first.
    pub recent_projects: Vec<Recent>,
    /// Ask GitHub at start whether a newer Renkatsu is out.
    pub check_updates: bool,
    /// Show the project's news on the home page.
    pub show_news: bool,
    /// The newest post when the news were last looked at.
    pub news_seen: String,
    /// The launcher's side column shows icons only.
    pub side_folded: bool,
    pub mascot: Mascot,
    /// The keys and mouse buttons pressed show in the viewport's corner.
    pub show_inputs: bool,
    /// Every flag's box or sphere shows faintly in the viewport, not only
    /// the selected flags'.
    pub flag_spaces: bool,
    pub simulation: Simulation,
    /// Cut-out edges, such as lashes and lace, are smoothed
    /// (alpha-to-coverage); the game draws them hard.
    pub smooth_edges: bool,
    /// The steps snapping goes by: move in metres, rotate in degrees,
    /// scale, and the grid's size in metres.
    pub snap_steps: [f32; 4],
    /// The viewport camera's lenses, fields of view in degrees: for moving
    /// around, and for what is focused or framed.
    #[serde(default = "lenses")]
    pub lenses: [f32; 2],
    /// The keys the user changed, by the action's name; see `keymap`.
    pub keys: std::collections::BTreeMap<String, Vec<String>>,
    /// The sound output, as the system names it; `None` for the system's
    /// default.
    pub audio_device: Option<String>,
    /// The size a game plays at in the viewport, in pixels; zeros fill it.
    #[serde(default = "game_size")]
    pub game_size: [u32; 2],
    /// The size last typed in.
    #[serde(default = "game_size")]
    pub game_custom: [u32; 2],
    /// Play game opens a window of its own, not the viewport.
    #[serde(default)]
    pub game_window: bool,
    /// A game played in the studio is heard.
    #[serde(default = "yes")]
    pub game_sound: bool,
    /// The colours and the text size of the script editor.
    #[serde(default)]
    pub script_colors: ScriptColors,
    #[serde(default = "script_size")]
    pub script_size: f32,
}

fn script_size() -> f32 {
    crate::editor::SIZE
}

fn game_size() -> [u32; 2] {
    [1920, 1080]
}

/// The snap steps a new install starts with.
pub const SNAP_STEPS: [f32; 4] = [0.1, 15.0, 0.1, 1.0];

impl Default for Settings {
    fn default() -> Settings {
        Settings {
            frame_rate: FrameRate::default(),
            show_project_selector: true,
            project_view: ProjectView::default(),
            recent_projects: Vec::new(),
            check_updates: true,
            show_news: true,
            news_seen: String::new(),
            side_folded: false,
            mascot: Mascot::default(),
            show_inputs: false,
            flag_spaces: false,
            simulation: Simulation::default(),
            smooth_edges: true,
            snap_steps: SNAP_STEPS,
            lenses: crate::camera::LENSES,
            keys: Default::default(),
            audio_device: None,
            game_size: game_size(),
            game_custom: game_size(),
            game_window: false,
            game_sound: true,
            script_colors: ScriptColors::default(),
            script_size: script_size(),
        }
    }
}

impl Settings {
    /// Puts a project at the head of the recent ones, as opened now.
    pub fn opened(&mut self, project: &std::path::Path) {
        self.opened_at(project, now());
    }

    /// Puts a project at the head of the recent ones, as opened at `time`.
    pub fn opened_at(&mut self, project: &std::path::Path, time: u64) {
        self.forget(project);
        self.recent_projects.insert(
            0,
            Recent {
                path: project.to_owned(),
                opened: time,
            },
        );
        self.recent_projects.truncate(RECENT);
    }

    /// Takes a project off the list of recent ones. Its files stay.
    pub fn forget(&mut self, project: &std::path::Path) {
        self.recent_projects.retain(|r| r.path != project);
    }

    /// The project opened last, when it is still where it was.
    pub fn last_project(&self) -> Option<&PathBuf> {
        self.recent_projects
            .first()
            .map(|r| &r.path)
            .filter(|p| crate::project::Project::exists(p))
    }

    /// The settings file, or `None` when no configuration folder is known.
    pub fn path() -> Option<PathBuf> {
        let dir = if cfg!(windows) {
            PathBuf::from(std::env::var_os("APPDATA")?).join("Renkatsu")
        } else {
            match std::env::var_os("XDG_CONFIG_HOME") {
                Some(dir) if !dir.is_empty() => PathBuf::from(dir).join("renkatsu"),
                _ => PathBuf::from(std::env::var_os("HOME")?).join(".config/renkatsu"),
            }
        };
        Some(dir.join("studio.toml"))
    }

    /// The saved settings, or the defaults when there are none or the file
    /// can't be read.
    pub fn load() -> Settings {
        if cfg!(test) {
            return Settings::default();
        }
        Settings::path()
            .and_then(|p| std::fs::read_to_string(p).ok())
            .and_then(|text| Settings::read(&text))
            .unwrap_or_default()
    }

    /// The settings in a file's text. What was switched off under the
    /// names 0.4.3 had for it stays off.
    fn read(text: &str) -> Option<Settings> {
        #[derive(Deserialize)]
        struct Old {
            simulation: Option<serde::de::IgnoredAny>,
            #[serde(default = "all_on")]
            physics: [bool; 4],
            #[serde(default = "yes")]
            map_motion: bool,
        }
        let mut settings: Settings = toml::from_str(text).ok()?;
        let old = toml::from_str::<Old>(text).ok();
        if let Some(old) = old.filter(|old| old.simulation.is_none()) {
            let [hair, clothes, body, accessories] = old.physics;
            let on = [hair, clothes, body, accessories, true, old.map_motion];
            for ((_, runs), on) in settings.simulation.rows().into_iter().zip(on) {
                if !on {
                    *runs = Runs::Off;
                }
            }
        }
        Some(settings)
    }

    pub fn save(&self) -> anyhow::Result<()> {
        // A test must never write over the settings of whoever runs it.
        if cfg!(test) {
            return Ok(());
        }
        let path = Settings::path().ok_or_else(|| anyhow::anyhow!("no configuration folder"))?;
        if let Some(dir) = path.parent() {
            std::fs::create_dir_all(dir)?;
        }
        std::fs::write(path, toml::to_string(self)?)?;
        Ok(())
    }
}

fn lenses() -> [f32; 2] {
    crate::camera::LENSES
}

fn yes() -> bool {
    true
}

fn all_on() -> [bool; 4] {
    [true; 4]
}

#[cfg(test)]
mod tests {
    use super::*;

    fn paths(s: &Settings) -> Vec<PathBuf> {
        s.recent_projects.iter().map(|r| r.path.clone()).collect()
    }

    #[test]
    fn a_random_mascot_is_one_of_the_two_and_stays() {
        let one = Mascot::Random.shown();
        assert_ne!(one, Mascot::Random);
        assert_eq!(Mascot::Random.shown(), one);
        assert_eq!(Mascot::Renka.shown(), Mascot::Renka);
    }

    #[test]
    fn settings_read_back_and_missing_keys_take_defaults() {
        let mut s = Settings {
            frame_rate: FrameRate::PowerSaving,
            show_project_selector: false,
            project_view: ProjectView::List,
            recent_projects: Vec::new(),
            news_seen: "2026-12-23 Stories play as games".to_owned(),
            side_folded: true,
            check_updates: false,
            show_news: false,
            mascot: Mascot::Renka,
            show_inputs: true,
            flag_spaces: true,
            simulation: Simulation {
                hair: Runs::Always,
                blinking: Runs::Off,
                ..Default::default()
            },
            smooth_edges: false,
            snap_steps: [0.5, 45.0, 0.25, 2.0],
            lenses: crate::camera::LENSES,
            keys: [("focus".to_owned(), vec!["Ctrl+F".to_owned()])].into(),
            audio_device: Some("alsa:pipewire".to_owned()),
            game_size: [1080, 2340],
            game_custom: [800, 600],
            game_window: true,
            game_sound: false,
            script_colors: ScriptColors::Vivid,
            script_size: 17.0,
        };
        s.opened_at(
            std::path::Path::new("/home/someone/Documents/Renkatsu/First"),
            1_700_000_000,
        );
        let text = toml::to_string(&s).unwrap();
        assert!(text.contains("power-saving"), "{text}");
        assert!(text.contains("show_project_selector = false"), "{text}");
        assert!(text.contains("project_view = \"list\""), "{text}");
        // The selector starts on the tiles until the user chooses the list.
        assert_eq!(Settings::default().project_view, ProjectView::Grid);
        assert!(text.contains("opened = 1700000000"), "{text}");
        assert_eq!(toml::from_str::<Settings>(&text).unwrap(), s);
        assert_eq!(toml::from_str::<Settings>("").unwrap(), Settings::default());
        assert_eq!(Settings::default().frame_rate, FrameRate::Monitor);
        // The selector shows at the start unless the user turned it off.
        assert!(Settings::default().show_project_selector);
        assert!(
            toml::from_str::<Settings>("frame_rate = \"monitor\"")
                .unwrap()
                .show_project_selector
        );
    }

    #[test]
    fn a_choice_for_all_sets_the_six_and_differing_ones_have_none() {
        let mut s = Simulation::default();
        assert_eq!(s.all(), Some(Runs::WhilePlaying));
        for runs in Runs::ALL {
            s = Simulation::of(runs);
            assert!(s.rows().iter().all(|(_, r)| **r == runs));
            assert_eq!(s.all(), Some(runs));
        }
        // Any one of them that differs makes it mixed.
        for i in 0..6 {
            let mut s = Simulation::default();
            *s.rows()[i].1 = Runs::Off;
            assert_eq!(s.all(), None);
        }
        assert_eq!(Runs::ALL.map(|r| r.now(true)), [false, true, true]);
        assert_eq!(Runs::ALL.map(|r| r.now(false)), [false, false, true]);
    }

    #[test]
    fn what_runs_survives_a_restart_and_the_old_switches_stay_off() {
        let mut s = Settings::default();
        s.simulation.clothes = Runs::Always;
        s.simulation.map_objects = Runs::Off;
        let text = toml::to_string(&s).unwrap();
        assert!(text.contains("map-objects = \"off\""), "{text}");
        assert_eq!(Settings::read(&text).unwrap(), s);

        let old = Settings::read("physics = [false, true, true, true]\nmap_motion = false").unwrap();
        assert_eq!(old.simulation.hair, Runs::Off);
        assert_eq!(old.simulation.map_objects, Runs::Off);
        assert_eq!(old.simulation.clothes, Runs::WhilePlaying);
        assert_eq!(old.simulation.blinking, Runs::WhilePlaying);
    }

    #[test]
    fn a_list_of_folders_alone_is_still_read() {
        let old: Settings = toml::from_str("recent_projects = [\"/a/First\", \"/a/Second\"]").unwrap();
        assert_eq!(paths(&old), [PathBuf::from("/a/First"), PathBuf::from("/a/Second")]);
        assert!(old.recent_projects.iter().all(|r| r.opened == 0));
    }

    #[test]
    fn recent_projects_are_listed_latest_first_and_once() {
        let mut s = Settings::default();
        for (time, name) in ["a", "b", "c", "b"].into_iter().enumerate() {
            s.opened_at(std::path::Path::new(name), time as u64);
        }
        assert_eq!(paths(&s), [PathBuf::from("b"), PathBuf::from("c"), PathBuf::from("a")]);
        assert_eq!(s.recent_projects[0].opened, 3);
        s.forget(std::path::Path::new("c"));
        assert_eq!(paths(&s), [PathBuf::from("b"), PathBuf::from("a")]);
        for n in 0..20 {
            s.opened(std::path::Path::new(&format!("p{n}")));
        }
        assert_eq!(s.recent_projects.len(), RECENT);
        assert_eq!(s.recent_projects[0].path, PathBuf::from("p19"));
        // A project that is gone is not opened again.
        assert_eq!(s.last_project(), None);
        let dir = std::env::temp_dir().join(format!("renkatsu-settings-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        crate::project::Project::create(&dir, "Here").unwrap();
        s.opened(&dir);
        assert_eq!(s.last_project(), Some(&dir));
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn only_uncapped_skips_vsync_and_only_power_saving_waits_for_changes() {
        assert!(FrameRate::Monitor.vsync() && FrameRate::Monitor.continuous());
        assert!(!FrameRate::Uncapped.vsync() && FrameRate::Uncapped.continuous());
        assert!(FrameRate::PowerSaving.vsync() && !FrameRate::PowerSaving.continuous());
    }
}
