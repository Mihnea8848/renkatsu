// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Running a story. The story runs on its own thread, which owns its
//! Python store. When it needs the player (a say line, a menu, a pause) it
//! sends the host one [`Event::Interact`] carrying the [`Command`]s since
//! the last one, and waits for a [`Reply`]. So the host, which draws the
//! scene, never waits on Python.
//!
//! Statements run as in Ren'Py (renpy/ast.py, renpy/execution.py):
//!
//! - At the start, `python early` blocks run in file order, then every
//!   init block by priority (files in name order, then reading order),
//!   then the `default` statements, in that order.
//! - A new game calls `splashscreen` if there is one, shows the main menu
//!   if the host asks for it ([`Opening`]), then runs `start`.
//! - `call` keeps where to return to, and starts a new dynamic scope, so
//!   label parameters and `renpy.dynamic` values go back on return.
//! - A `return` with no call to return to ends the game.
//! - A say statement calls its character, `e("...")`, so statements and
//!   Python end in the same place; `[name]` in the text is interpolated.

mod own;

pub use own::{read_statements, OwnProblem, OwnRead};

use std::cell::RefCell;
use std::collections::{BTreeMap, BTreeSet, HashSet};
use std::path::PathBuf;
use std::sync::mpsc::{channel, Receiver, Sender};
use std::sync::{Arc, Mutex};
use std::thread::JoinHandle;

use pyo3::prelude::*;
use pyo3::types::{PyBytes, PyCFunction, PyDict, PyList, PyModule, PyTuple};

use crate::ast::{
    Arguments, ImageSpec, Loc, NodeId, NodeKind, ParamKind, PickItem, PickTarget, Signature, UserStatement, Value,
};
use crate::ids::StmtId;
use crate::lexer::PyExpr;
use crate::place::Position;
use crate::py::{rollback_error, stop_error, PyError, PyFailure, PyRuntime};
use crate::save::{SaveFile, SaveMeta};
use crate::screen::{Block, Item, ItemKind, UseTarget};
use crate::script::Script;
use crate::sound::{Heard, SoundCommand};
use crate::stage::Stage;
use crate::statements::Registry;
use crate::transition::{Change, Changes};
use crate::trust::Trusted;
use crate::ui::Ui;

/// Something the host shows. It is sent with the next interaction.
#[derive(Clone, Debug, PartialEq, serde::Serialize, serde::Deserialize)]
pub enum Command {
    /// A line shown without waiting, such as a menu's caption.
    Say {
        who: Option<String>,
        what: String,
        properties: Properties,
    },
    /// A statement for the host to carry out, such as `show`, `play` or a
    /// Renkatsu statement: its name and its line. `values` are a Renkatsu
    /// statement's fields, evaluated, such as `{"tag": "sumire", "pose":
    /// "Sit", "blend": 0.3}`, for the host to blend or move by; Null for
    /// other statements. The stage already holds the end state.
    Statement {
        id: StmtId,
        name: String,
        line: String,
        values: serde_json::Value,
    },
    /// A channel plays something, or changes how it does.
    Sound(SoundCommand),
}

/// A say line's display properties: the character's, then the line's own
/// (`e "Hi." (what_color="#f00")`), as name and Python repr.
pub type Properties = Vec<(String, String)>;

/// What the story waits for.
#[derive(Clone, Debug, PartialEq, serde::Serialize, serde::Deserialize)]
pub enum Interaction {
    /// A line of dialogue. Reply with [`Reply::Continue`].
    Say {
        who: Option<String>,
        what: String,
        properties: Properties,
    },
    /// A choice. Reply with [`Reply::Choose`] and an index.
    Menu { choices: Vec<String> },
    /// A pause, until a click or for `seconds`. Reply with
    /// [`Reply::Continue`].
    Pause { seconds: Option<f64> },
    /// `timeline wait`: reply with [`Reply::Continue`] when the wait is
    /// over, or on a click, which skips the Timeline to where the wait
    /// ends.
    Timeline { until: TimelineWait },
    /// `call screen`: an action of the screen ends it ([`Reply::Act`]).
    /// Clicks elsewhere do nothing. A host with no screens may reply with
    /// [`Reply::Continue`], which gives the script None.
    Screen { name: String },
    /// `with`: the transition of [`Layer::All`](crate::transition::Layer)
    /// this comes with, which takes as long. The host replies with
    /// [`Reply::Advance`] once it is over, or with [`Reply::Continue`] on a
    /// click. With no seconds, the picture only has to show once: the next
    /// transition starts from it.
    With { seconds: f64 },
}

/// What a `timeline wait` waits for.
#[derive(Clone, Debug, PartialEq, serde::Serialize, serde::Deserialize)]
pub enum TimelineWait {
    /// The playing section's end.
    End,
    Seconds(f64),
    /// The clock reaching this marker.
    Marker(String),
}

/// When an interaction goes on by itself, with [`Reply::Advance`].
#[derive(Clone, Copy, Debug, PartialEq, serde::Serialize, serde::Deserialize)]
pub struct Advance {
    /// Seconds after its text shows whole.
    pub seconds: f64,
    /// The game skips: what shows is there at once, and a click only stops
    /// the skipping.
    pub skipping: bool,
    /// It stands in for the player's clicks, so where the line waits for
    /// one (`{w}`) it goes on after as long.
    pub clicks: bool,
    /// While a voice plays it waits, and these seconds after its end.
    #[serde(default)]
    pub voice: Option<f64>,
}

/// What the story sends the host.
#[derive(Clone, Debug, PartialEq, serde::Serialize, serde::Deserialize)]
pub enum Event {
    /// The story waits for a [`Reply`]. `at` is the statement it waits in.
    /// After a rollback, `roll_forward` is the answer the player gave here
    /// before, if this is the same place. When `fixed`, the script fixed
    /// rollback (`renpy.fix_rollback()`): that answer is the only one, and
    /// any other is taken as it. `changes` are the transitions to show this
    /// interaction with. `stage` is what the
    /// story has set on the scene: the commands lead to it, and after a
    /// rollback or a load the host shows it at once. `ui` is what the
    /// game's screens show: the say or choice screen, and those the script
    /// showed. `again`: the interaction before goes on, after an action
    /// that did not end it. `advance`: it goes on by itself, unless the
    /// player does something first. `follows`: the story wants to hear how
    /// its line appears, with [`Reply::Shown`].
    Interact {
        at: StmtId,
        /// The file and the line of that statement.
        place: Option<Box<(String, u32)>>,
        commands: Vec<Command>,
        interaction: Interaction,
        roll_forward: Option<Reply>,
        fixed: bool,
        changes: Changes,
        stage: Box<Stage>,
        ui: Box<Ui>,
        again: bool,
        advance: Option<Box<Advance>>,
        follows: bool,
    },
    /// The story went back. What was shown since is gone: the host shows
    /// the next interaction's `stage` at once, without blends or moves.
    RolledBack,
    /// The answer to [`Reply::Save`]: the save file, or why it could not
    /// be made (a store variable that can not be pickled, say). The story
    /// still waits for its reply.
    Saved(Result<Vec<u8>, String>),
    /// The answer to [`Reply::Frame`].
    Frame(Option<Box<crate::pictures::Pictures>>),
    /// The host makes a picture of the scene, as the next
    /// [`Event::Interact`] shows it, for a save: a PNG this wide and high.
    Picture { file: PathBuf, size: [u32; 2] },
    /// The player loads this save: the host starts a new story from it with
    /// [`Story::load`], and ends this one once the new one shows. If it
    /// does not load, this one goes on.
    Load { file: PathBuf },
    /// A loaded story found where to go on. Anything but
    /// [`LoadFallback::Exact`] means the script changed since the save:
    /// tell the player.
    /// The host shows the next interaction's `stage` at once.
    Loaded { fallback: LoadFallback },
    /// The game ended, and how.
    /// `change` is what the main menu after it shows with.
    Ended {
        commands: Vec<Command>,
        how: Ending,
        change: Option<Box<Change>>,
    },
    /// An error in the script stopped the story.
    Failed { commands: Vec<Command>, error: PyFailure },
}

/// How a game ended.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
pub enum Ending {
    /// The story is over. A game with a main menu goes back to it.
    #[default]
    Over,
    /// The player goes to the main menu: the host starts a new story at
    /// [`Opening::MainMenu`].
    MainMenu,
    /// The player quits.
    Quit,
}

/// What a new game opens with.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Opening {
    /// The splash screen, if there is one, then the story: no main menu.
    #[default]
    Story,
    /// The splash screen, then the main menu, as the player starts the game.
    Game,
    /// The main menu, as the player comes back to it.
    MainMenu,
}

/// The host's answer to an interaction.
#[derive(Clone, Debug, PartialEq, serde::Serialize, serde::Deserialize)]
pub enum Reply {
    Continue,
    /// The time of [`Advance`] is over.
    Advance,
    Choose(usize),
    /// Runs an action of the interaction's `ui`, by its number, with the
    /// new value for a bar (a number) or an input (its text). It may end
    /// the interaction, jump elsewhere, or only change the screens: then
    /// the interaction comes again.
    Act {
        action: usize,
        value: Option<String>,
    },
    /// What plays now, told before the reply itself. It answers nothing.
    Heard(Vec<Heard>),
    /// Seconds since the interaction began, told before the reply itself
    /// for the pictures that move. It answers nothing.
    Time(f64),
    /// Asks how the 2D pictures look so many seconds after the interaction
    /// began: [`Event::Frame`] brings it, and the story still waits.
    Frame(f64),
    /// How far the line shows, where the interaction `follows` it: part
    /// `part` appears, or with `whole` all of it is there. `{w}` and `{p}`
    /// end a part. The interaction comes again.
    Shown {
        part: usize,
        whole: bool,
    },
    /// Goes back to the last checkpoint, as the player's rollback does.
    /// When there is nowhere to go, the same interaction comes again.
    Rollback,
    /// Goes forward again with the answer given here before a rollback
    /// (`roll_forward`). Without one, the same interaction comes again.
    RollForward,
    /// Where the places on maps are now, as the developer moves them: those
    /// that changed, None for one that lost its position. While `moving`, a
    /// map that shows rows has them all on its picture. The interaction
    /// comes again.
    Places {
        at: BTreeMap<String, Option<Position>>,
        moving: bool,
    },
    /// Makes a save of the story as it is now; [`Event::Saved`] brings it.
    /// The story then waits for another reply.
    Save,
    /// Ends the story.
    Stop,
}

/// Where a loaded story goes on, when its statement is gone from the
/// script.
#[derive(Clone, Copy, Debug, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
pub enum LoadFallback {
    /// At the statement it was saved in.
    Exact,
    /// At the newest earlier place in its rollback log that still exists.
    Earlier,
    /// At the start of the label it was saved in.
    LabelStart,
    /// At the project's `config.load_failed_label`.
    FailedLabel,
}

/// What the scenes' own hotspots say, by scene and by name.
pub type Hotspots = BTreeMap<String, BTreeMap<String, Hotspot>>;

/// A hotspot of a scene, as `pick` shows it where the script says no more.
#[derive(Clone, Debug, Default, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
pub struct Hotspot {
    pub caption: String,
    /// One of [`crate::pick::MARKS`].
    pub mark: String,
    /// None for the project's accent.
    #[serde(default)]
    pub color: Option<String>,
    /// One of [`crate::pick::HIGHLIGHTS`]. None for that of the project.
    #[serde(default)]
    pub highlight: Option<String>,
}

/// How a story runs, apart from its script.
#[derive(Clone, Debug, Default)]
pub struct StoryOptions {
    /// Where `persistent` is kept between runs. None keeps it only while
    /// the story runs.
    pub persistent: Option<PathBuf>,
    /// The folder of the player's saves. None keeps none.
    pub saves: Option<PathBuf>,
    /// The project's scene names, as `scene` takes them: each `.rkscene`
    /// file's stem in lower case (`Scenes/Great hall.rkscene` is
    /// `great hall`). Other names are 2D images.
    pub scenes: BTreeSet<String>,
    /// The hotspots of each scene, by their names in it.
    pub hotspots: Hotspots,
    /// The label a new game starts at in place of `start`, as the studio
    /// does to play from one scene. The splash screen is left out then.
    pub from: Option<String>,
    /// The file and the line a new game starts at, as the studio does to
    /// play from the line being written. What leads there is passed: it
    /// changes the scene and the variables, and nothing of it shows.
    pub from_line: Option<(String, u32)>,
    /// What the script prints goes to standard error, for a process whose
    /// standard output is the link to the studio.
    pub print_to_stderr: bool,
    /// The project's folder, where screens find their pictures and fonts.
    pub root: Option<PathBuf>,
    /// The look of the built-in screens, as Project Settings has it: one of
    /// [`crate::gui::THEMES`] and a colour such as `#f08d00`. The script's
    /// own `define gui.accent_color` wins over it.
    pub theme: Option<String>,
    pub accent: Option<String>,
    /// How things to pick are marked, one of [`crate::gui::MARKS`].
    pub marks: Option<String>,
    /// When they are outlined, as [`crate::gui::HIGHLIGHTS`] has it.
    pub highlights: Option<[String; 2]>,
    /// How that looks, one of [`crate::gui::HIGHLIGHT_LOOKS`], and what shows
    /// of it behind other things, one of [`crate::gui::BEHIND`].
    pub highlight_look: Option<String>,
    pub highlight_behind: Option<String>,
    /// How places on a map look, one of [`crate::gui::PLACES`].
    pub places: Option<String>,
    /// How large they are, in percent.
    pub place_size: Option<u32>,
    /// The time and the buttons that show while the player picks something:
    /// how large they are, in percent, and whether the time is there.
    pub hud_size: Option<u32>,
    pub hud_clock: Option<bool>,
    /// The game plays for its developer, in Renkatsu (`config.developer`):
    /// what is missing is told on the screen too.
    pub developer: bool,
    /// The game shows on a phone or another small touch screen
    /// (`renpy.variant("touch")`).
    pub small_touch: bool,
    /// Letters a second at which lines show, until the player or the
    /// script choose. 0 shows them whole.
    pub text_speed: u32,
    /// The volumes of music, sounds and voices, in percent, until the player
    /// chooses. None is all of them full.
    pub volumes: Option<[u32; 3]>,
    /// The game's name and version, for `config.name` and `config.version`.
    pub name: String,
    pub version: String,
    /// The game has a window of its own, which can fill the screen, and
    /// whether it does until the player chooses.
    pub window: bool,
    pub fullscreen: bool,
    /// What a new game opens with. One that starts at `from` opens with
    /// nothing.
    pub opening: Opening,
}

/// How a story starts.
enum Start {
    New,
    Load(SaveFile),
}

/// A running story, seen from the host.
pub struct Story {
    events: Receiver<Event>,
    replies: Sender<Reply>,
    thread: Option<JoinHandle<()>>,
}

impl Story {
    /// Starts a new game of `script` on a new thread. This runs the
    /// project's Python, so it needs the user's trust.
    pub fn start(script: Arc<Script>, _trust: &Trusted, options: StoryOptions) -> Story {
        Story::spawn(script, Start::New, options)
    }

    /// Loads a save of `script` on a new thread. The first event is
    /// [`Event::Loaded`], or [`Event::Failed`] if the save does not load.
    /// The error is for a file that is not a save at all.
    pub fn load(script: Arc<Script>, save: &[u8], _trust: &Trusted, options: StoryOptions) -> Result<Story, String> {
        Ok(Story::spawn(script, Start::Load(SaveFile::from_bytes(save)?), options))
    }

    fn spawn(script: Arc<Script>, start: Start, options: StoryOptions) -> Story {
        let (events_tx, events) = channel();
        let (replies, replies_rx) = channel();
        let thread = std::thread::Builder::new()
            .name("story".into())
            .spawn(move || story_thread(script, events_tx, replies_rx, start, options))
            .expect("could not start the story thread");
        Story {
            events,
            replies,
            thread: Some(thread),
        }
    }

    /// The next event, waiting for it. None once the story has ended.
    pub fn next_event(&self) -> Option<Event> {
        self.events.recv().ok()
    }

    pub fn reply(&self, reply: Reply) {
        let _ = self.replies.send(reply);
    }
}

impl Drop for Story {
    fn drop(&mut self) {
        let _ = self.replies.send(Reply::Stop);
        if let Some(thread) = self.thread.take() {
            let _ = thread.join();
        }
    }
}

/// The story thread's link to its host, for the native functions.
struct Host {
    script: Arc<Script>,
    events: Sender<Event>,
    replies: Arc<Mutex<Receiver<Reply>>>,
    commands: Vec<Command>,
    at: StmtId,
    /// A say line's `with`, for its interaction.
    /// What `with None` kept: the stage and the screens, and how many of the
    /// commands lead to them.
    mark: Option<(Box<Stage>, Box<Ui>, usize)>,
    /// The story is on its way to the line it starts at: nothing shows, and
    /// what would wait for the player goes on.
    passing: bool,
}

thread_local! {
    static HOST: RefCell<Option<Host>> = const { RefCell::new(None) };
}

fn with_host<R>(f: impl FnOnce(&mut Host) -> R) -> PyResult<R> {
    HOST.with_borrow_mut(|h| match h {
        Some(h) => Ok(f(h)),
        None => Err(pyo3::exceptions::PyRuntimeError::new_err(
            "This works only while a story runs.",
        )),
    })
}

fn push_command(command: Command) {
    HOST.with_borrow_mut(|h| {
        if let Some(h) = h {
            h.commands.push(command);
        }
    });
}

/// A command's values from the JSON Python gave, Null for none.
fn json_value(json: Option<String>) -> serde_json::Value {
    json.and_then(|j| serde_json::from_str(&j).ok())
        .unwrap_or(serde_json::Value::Null)
}

/// The Renkatsu statements that change the stage so far.
const STAGE_STATEMENTS: &[&str] = &[
    "clothes",
    "pose",
    "animate",
    "face",
    "look",
    "shot",
    "light",
    "door",
    "prop",
    "map time",
    "daytime",
    "weather",
    "event",
    "timeline play",
    "timeline wait",
    "timeline loop",
    "timeline stop",
    "timeline seek",
];

/// Whether a statement's layer is the one 3D characters and scenes are on.
fn on_master(layer: &Option<String>) -> bool {
    layer.as_deref().is_none_or(|l| l == "master")
}

fn take_commands() -> Vec<Command> {
    HOST.with_borrow_mut(|h| h.as_mut().map(|h| std::mem::take(&mut h.commands)).unwrap_or_default())
}

/// What Python kept for rolling forward, as the reply that gave it.
fn roll_forward(value: &Bound<'_, PyAny>) -> Option<Reply> {
    if value.is_none() {
        return None;
    }
    if let Ok(true) = value.extract::<bool>() {
        return Some(Reply::Continue);
    }
    value.extract::<usize>().ok().map(Reply::Choose)
}

/// Shows what `with None` kept, for the transition after it to start from.
/// Nothing the player does counts yet.
fn show_marked(
    py: Python<'_>,
    interaction: Interaction,
    stage: Box<Stage>,
    ui: Box<Ui>,
    commands: usize,
) -> PyResult<Reply> {
    let replies = with_host(|h| {
        let later = h.commands.split_off(commands.min(h.commands.len()));
        let event = Event::Interact {
            at: h.at.clone(),
            place: None,
            commands: std::mem::replace(&mut h.commands, later),
            interaction,
            roll_forward: None,
            fixed: false,
            changes: Changes::new(),
            stage,
            ui,
            again: false,
            advance: None,
            follows: false,
        };
        h.events.send(event).ok().map(|_| h.replies.clone())
    })?;
    let Some(replies) = replies else {
        return Err(stop_error(py));
    };
    loop {
        let replies = replies.clone();
        match py.detach(move || replies.lock().unwrap().recv()) {
            Ok(Reply::Stop) | Err(_) => return Err(stop_error(py)),
            Ok(Reply::Save) => save_now(py)?,
            Ok(Reply::Heard(heard)) => {
                let heard = serde_json::to_string(&heard).unwrap_or_default();
                py.import("renpy")?.getattr("_heard")?.call1((heard,))?;
            }
            // The next interaction counts the time.
            Ok(Reply::Time(_)) => {}
            Ok(reply) => return Ok(reply),
        }
    }
}

/// Sends an interaction and waits for the reply, without the interpreter
/// lock, so other threads can run Python meanwhile.
///
/// [`Reply::Act`] comes back when an action ended the interaction: what it
/// gave is the context's `result` in Python.
fn interact(py: Python<'_>, interaction: Interaction, forward: &Bound<'_, PyAny>) -> PyResult<Reply> {
    if with_host(|h| h.passing)? {
        return Ok(match interaction {
            Interaction::Menu { .. } => Reply::Choose(0),
            _ => Reply::Continue,
        });
    }
    let roll_forward = match &interaction {
        // Any value, which stays in Python.
        Interaction::Screen { .. } => (!forward.is_none()).then_some(Reply::RollForward),
        _ => roll_forward(forward),
    };
    let renpy = py.import("renpy")?;
    let fixed = roll_forward.is_some() && renpy.getattr("in_fixed_rollback")?.call0()?.is_truthy()?;
    let mut again = false;
    let (kind, text) = match &interaction {
        Interaction::Say { what, .. } => ("say", what.as_str()),
        Interaction::Menu { .. } => ("menu", ""),
        Interaction::Pause { seconds: None } => ("pause", ""),
        Interaction::Pause { .. } => ("timed", ""),
        Interaction::Timeline { .. } => ("timeline", ""),
        Interaction::Screen { .. } => ("screen", ""),
        Interaction::With { .. } => ("with", ""),
    };
    let marked = match interaction {
        Interaction::With { seconds } if seconds <= 0.0 => with_host(|h| h.mark.take())?,
        _ => None,
    };
    if let Some((stage, ui, commands)) = marked {
        return show_marked(py, interaction, stage, ui, commands);
    }
    renpy.getattr("_begin_interaction")?.call1((kind,))?;
    loop {
        renpy.getattr("_tell_interact")?.call1((again,))?;
        let follows = kind == "say" && renpy.getattr("_follows_text")?.call0()?.is_truthy()?;
        // Before the screens, whose Skip button shows whether it is on.
        let advance: Option<(f64, bool, bool, Option<f64>)> =
            renpy.getattr("_advance")?.call1((kind, text))?.extract()?;
        let advance = advance.map(|(seconds, skipping, clicks, voice)| Advance {
            seconds,
            skipping,
            clicks,
            voice,
        });
        let advance = advance.map(Box::new);
        let ui: String = renpy.getattr("_build_ui")?.call0()?.extract()?;
        let ui = Box::new(Ui::from_json(&ui).map_err(pyo3::exceptions::PyValueError::new_err)?);
        let changes: Option<String> = renpy.getattr("_transitions")?.call0()?.extract()?;
        let changes: Changes = changes
            .map(|json| serde_json::from_str(&json))
            .transpose()
            .map_err(|e| pyo3::exceptions::PyValueError::new_err(e.to_string()))?
            .unwrap_or_default();
        // After the transitions, one of which may move its pictures.
        let json: String = renpy.getattr("_stage_snapshot")?.call0()?.extract()?;
        let stage = Box::new(Stage::from_json(&json).map_err(pyo3::exceptions::PyValueError::new_err)?);
        let replies = with_host(|h| {
            h.mark = None;
            let event = Event::Interact {
                at: h.at.clone(),
                place: h.script.node(&h.at).map(|n| {
                    let loc = &h.script.ast.get(n).loc;
                    Box::new((loc.file.to_string(), loc.line))
                }),
                commands: std::mem::take(&mut h.commands),
                interaction: interaction.clone(),
                roll_forward: roll_forward.clone(),
                fixed,
                changes,
                stage,
                ui,
                again,
                advance,
                follows,
            };
            h.events.send(event).ok().map(|_| h.replies.clone())
        })?;
        let Some(replies) = replies else {
            return Err(stop_error(py));
        };
        again = true;
        loop {
            let replies = replies.clone();
            match py.detach(move || replies.lock().unwrap().recv()) {
                Ok(Reply::Stop) | Err(_) => return Err(stop_error(py)),
                Ok(Reply::Save) => save_now(py)?,
                Ok(Reply::Rollback) => {
                    if renpy.getattr("can_rollback")?.call0()?.is_truthy()? {
                        return Err(rollback_error(py));
                    }
                    // Nowhere to go back to: ask again.
                    break;
                }
                Ok(Reply::Heard(heard)) => {
                    let heard = serde_json::to_string(&heard).unwrap_or_default();
                    renpy.getattr("_heard")?.call1((heard,))?;
                }
                Ok(Reply::Time(seconds)) => {
                    renpy.getattr("_passed")?.call1((seconds,))?;
                }
                Ok(Reply::Frame(seconds)) => {
                    let json: String = renpy.getattr("_frame")?.call1((seconds,))?.extract()?;
                    let pictures = serde_json::from_str(&json)
                        .map_err(|e| pyo3::exceptions::PyValueError::new_err(e.to_string()))?;
                    with_host(|h| {
                        let _ = h.events.send(Event::Frame(pictures));
                    })?;
                }
                Ok(Reply::Shown { part, whole }) => {
                    renpy.getattr("_text_shown")?.call1((part, whole))?;
                    break;
                }
                Ok(Reply::Places { at, moving }) => {
                    let told = serde_json::json!({ "at": at, "moving": moving }).to_string();
                    py.import("_rk_place")?.getattr("_moved")?.call1((told,))?;
                    break;
                }
                Ok(Reply::RollForward) => match &roll_forward {
                    Some(reply) => {
                        renpy.getattr("_rolled_forward")?.call0()?;
                        return Ok(reply.clone());
                    }
                    // Nothing to roll forward to: ask again.
                    None => break,
                },
                Ok(reply @ Reply::Act { .. }) => {
                    let Reply::Act { action, value } = &reply else {
                        unreachable!()
                    };
                    match (
                        renpy.getattr("_act")?.call1((*action, value))?.extract::<u8>()?,
                        &roll_forward,
                    ) {
                        (0, _) | (2, None) => break,
                        (2, Some(reply)) => {
                            renpy.getattr("_rolled_forward")?.call0()?;
                            return Ok(reply.clone());
                        }
                        _ => {}
                    }
                    return Ok(if fixed { roll_forward.unwrap_or(reply) } else { reply });
                }
                // The game menu is open, or the player stops the skipping:
                // the game itself does not go on.
                Ok(Reply::Continue | Reply::Advance) if renpy.getattr("_in_menu")?.call0()?.is_truthy()? => break,
                Ok(Reply::Continue) if renpy.getattr("_stop_skipping")?.call0()?.is_truthy()? => break,
                // In fixed rollback the answer is the one given before, as
                // Ren'Py's ui.interact returns it.
                Ok(_) if fixed => return Ok(roll_forward.clone().unwrap()),
                Ok(Reply::Advance) if kind != "with" => return Ok(Reply::Continue),
                Ok(reply) => return Ok(reply),
            }
        }
    }
}

/// Gives the host a save of the story as it waits.
fn save_now(py: Python<'_>) -> PyResult<()> {
    let save = make_save(py, None).map_err(|e| format!("The game could not be saved: {e}"));
    with_host(|h| {
        let _ = h.events.send(Event::Saved(save));
    })
}

/// A save of the story waiting on this thread.
/// `info`: what the save tells of itself, as JSON. An error is the reason alone.
fn make_save(py: Python<'_>, info: Option<String>) -> Result<Vec<u8>, String> {
    let renpy = py.import("renpy").map_err(|e| e.to_string())?;
    let info = match info {
        Some(info) => info,
        None => renpy
            .getattr("_save_info")
            .and_then(|f| f.call0())
            .and_then(|i| i.extract())
            .map_err(|e| e.to_string())?,
    };
    let state: Vec<u8> = py
        .import("renpy")
        .and_then(|r| r.getattr("_save"))
        .and_then(|f| f.call0())
        .and_then(|b| b.extract())
        .map_err(|e| e.to_string())?;
    let (statement, line) = with_host(|h| {
        let line = h
            .script
            .node(&h.at)
            .map(|n| h.script.ast.get(n).loc.text.to_string())
            .unwrap_or_default();
        (h.at.clone(), line)
    })
    .map_err(|e| e.to_string())?;
    let python = py.version_info();
    let meta = SaveMeta {
        statement,
        line,
        renkatsu: env!("CARGO_PKG_VERSION").into(),
        python: format!("{}.{}.{}", python.major, python.minor, python.patch),
        info: json_value(Some(info)),
    };
    Ok(SaveFile { meta, state }.to_bytes())
}

/// The `_rk_host` module: what `renpy` calls to reach the host.
pub(crate) fn host_module(py: Python<'_>) -> PyResult<()> {
    let module = PyModule::new(py, "_rk_host")?;
    own::add_functions(&module)?;
    module.add(
        "say",
        PyCFunction::new_closure(py, Some(c"say"), None, |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
            let who: Option<String> = args.get_item(0)?.extract()?;
            let what: String = args.get_item(1)?.extract()?;
            let properties: Properties = args.get_item(4)?.extract()?;
            if args.get_item(2)?.is_truthy()? {
                interact(
                    args.py(),
                    Interaction::Say { who, what, properties },
                    &args.get_item(3)?,
                )?;
            } else {
                push_command(Command::Say { who, what, properties });
            }
            Ok(())
        })?,
    )?;
    module.add(
        "menu",
        PyCFunction::new_closure(
            py,
            Some(c"menu"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<Option<usize>> {
                let choices: Vec<String> = args.get_item(0)?.extract()?;
                let count = choices.len();
                match interact(args.py(), Interaction::Menu { choices }, &args.get_item(1)?)? {
                    Reply::Choose(i) if i < count => Ok(Some(i)),
                    Reply::Act { .. } => Ok(None),
                    other => Err(pyo3::exceptions::PyValueError::new_err(format!(
                        "The menu has {count} choices, and the reply was {other:?}."
                    ))),
                }
            },
        )?,
    )?;
    module.add(
        "screen",
        PyCFunction::new_closure(
            py,
            Some(c"screen"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<bool> {
                let name: String = args.get_item(0)?.extract()?;
                let reply = interact(args.py(), Interaction::Screen { name }, &args.get_item(1)?)?;
                Ok(matches!(reply, Reply::Act { .. }))
            },
        )?,
    )?;
    module.add(
        "pause",
        PyCFunction::new_closure(
            py,
            Some(c"pause"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
                let seconds: Option<f64> = args.get_item(0)?.extract()?;
                interact(args.py(), Interaction::Pause { seconds }, &args.get_item(1)?)?;
                Ok(())
            },
        )?,
    )?;
    module.add(
        "with_",
        PyCFunction::new_closure(
            py,
            Some(c"with_"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<bool> {
                let seconds: f64 = args.get_item(0)?.extract()?;
                let none = args.py().None().into_bound(args.py());
                let reply = interact(args.py(), Interaction::With { seconds }, &none)?;
                Ok(!matches!(reply, Reply::Advance))
            },
        )?,
    )?;
    module.add(
        "mark",
        PyCFunction::new_closure(
            py,
            Some(c"mark"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
                let (stage, ui): (String, String) = args.extract()?;
                let wrong = pyo3::exceptions::PyValueError::new_err;
                let stage = Box::new(Stage::from_json(&stage).map_err(wrong)?);
                let ui = Box::new(Ui::from_json(&ui).map_err(wrong)?);
                with_host(|h| h.mark = Some((stage, ui, h.commands.len())))
            },
        )?,
    )?;
    module.add(
        "stage_command",
        PyCFunction::new_closure(
            py,
            Some(c"stage_command"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
                let name: String = args.get_item(0)?.extract()?;
                let values = json_value(args.get_item(1)?.extract()?);
                let command = with_host(|h| {
                    let line = h
                        .script
                        .node(&h.at)
                        .map(|n| h.script.ast.get(n).loc.text.to_string())
                        .unwrap_or_default();
                    Command::Statement {
                        id: h.at.clone(),
                        name,
                        line,
                        values,
                    }
                })?;
                push_command(command);
                Ok(())
            },
        )?,
    )?;
    module.add(
        "sound",
        PyCFunction::new_closure(
            py,
            Some(c"sound"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
                let json: String = args.get_item(0)?.extract()?;
                let command =
                    serde_json::from_str(&json).map_err(|e| pyo3::exceptions::PyValueError::new_err(e.to_string()))?;
                push_command(Command::Sound(command));
                Ok(())
            },
        )?,
    )?;
    module.add(
        "save",
        PyCFunction::new_closure(
            py,
            Some(c"save"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<Py<PyBytes>> {
                let save = make_save(args.py(), Some(args.get_item(0)?.extract()?))
                    .map_err(pyo3::exceptions::PyRuntimeError::new_err)?;
                Ok(PyBytes::new(args.py(), &save).unbind())
            },
        )?,
    )?;
    module.add(
        "picture",
        PyCFunction::new_closure(
            py,
            Some(c"picture"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
                let (file, width, height) = args.extract()?;
                let size = [width, height];
                with_host(|h| drop(h.events.send(Event::Picture { file, size })))
            },
        )?,
    )?;
    module.add(
        "load",
        PyCFunction::new_closure(
            py,
            Some(c"load"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
                let (file,) = args.extract()?;
                with_host(|h| drop(h.events.send(Event::Load { file })))
            },
        )?,
    )?;
    module.add(
        "timeline_wait",
        PyCFunction::new_closure(
            py,
            Some(c"timeline_wait"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<()> {
                let kind: String = args.get_item(0)?.extract()?;
                let until = match kind.as_str() {
                    "end" => TimelineWait::End,
                    "seconds" => TimelineWait::Seconds(args.get_item(1)?.extract()?),
                    _ => TimelineWait::Marker(args.get_item(1)?.extract()?),
                };
                interact(args.py(), Interaction::Timeline { until }, &args.get_item(2)?)?;
                Ok(())
            },
        )?,
    )?;
    // The ATL of a statement, by its id; None if the script has no such.
    module.add(
        "atl",
        PyCFunction::new_closure(
            py,
            Some(c"atl"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<Option<Py<PyTuple>>> {
                let py = args.py();
                let id: String = args.get_item(0)?.extract()?;
                let script = with_host(|h| h.script.clone())?;
                let Some(id) = script.node(&StmtId::new(&id)) else {
                    return Ok(None);
                };
                let atl = match &script.ast.get(id).kind {
                    NodeKind::Show { atl, .. }
                    | NodeKind::Scene { atl, .. }
                    | NodeKind::ShowLayer { atl, .. }
                    | NodeKind::Camera { atl, .. } => atl,
                    NodeKind::User(user) => &user.atl,
                    _ => &None,
                };
                atl.as_ref()
                    .map(|a| Ok(a.to_py(py, &|e| expr_code(py, e))?.unbind()))
                    .transpose()
            },
        )?,
    )?;
    module.add("credits", crate::icons::CREDITS)?;
    module.add("icons", crate::icons::icons().collect::<Vec<_>>())?;
    module.add(
        "is_builtin",
        PyCFunction::new_closure(
            py,
            Some(c"is_builtin"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<bool> {
                let file: String = args.get_item(0)?.extract()?;
                Ok(crate::gui::picture(&file).is_some())
            },
        )?,
    )?;
    module.add(
        "has_label",
        PyCFunction::new_closure(
            py,
            Some(c"has_label"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<bool> {
                let name: String = args.get_item(0)?.extract()?;
                with_host(|h| h.script.has_label(&name))
            },
        )?,
    )?;
    module.add(
        "has_statement",
        PyCFunction::new_closure(
            py,
            Some(c"has_statement"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<bool> {
                let id: String = args.get_item(0)?.extract()?;
                with_host(|h| h.script.node(&StmtId::new(&id)).is_some())
            },
        )?,
    )?;
    module.add(
        "ahead",
        PyCFunction::new_closure(
            py,
            Some(c"ahead"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<Vec<(String, Option<String>)>> {
                let count: usize = args.get_item(0)?.extract()?;
                with_host(|h| ahead(&h.script, &h.at, count))
            },
        )?,
    )?;
    module.add(
        "speaks",
        PyCFunction::new_closure(
            py,
            Some(c"speaks"),
            None,
            |args: &Bound<'_, PyTuple>, _| -> PyResult<bool> {
                let code: String = args.get_item(0)?.extract()?;
                with_host(|h| {
                    let mut nodes = h.script.ast.nodes.iter();
                    nodes.any(|n| matches!(&n.kind, NodeKind::Say { who: Some(who), .. } if who.text.trim() == code))
                })
            },
        )?,
    )?;
    module.add(
        "line_ids",
        PyCFunction::new_closure(
            py,
            Some(c"line_ids"),
            None,
            |_: &Bound<'_, PyTuple>, _| -> PyResult<(Option<String>, Option<String>)> {
                with_host(|h| {
                    let line = h.script.node(&h.at).and_then(|n| h.script.line_id(n));
                    line.map_or((None, None), |l| (Some(l.name.clone()), l.other.clone()))
                })
            },
        )?,
    )?;
    py.import("sys")?.getattr("modules")?.set_item("_rk_host", module)?;
    Ok(())
}

fn story_thread(
    script: Arc<Script>,
    events: Sender<Event>,
    replies: Receiver<Reply>,
    start: Start,
    options: StoryOptions,
) {
    HOST.set(Some(Host {
        script: script.clone(),
        events: events.clone(),
        replies: Arc::new(Mutex::new(replies)),
        commands: Vec::new(),
        at: StmtId::default(),
        mark: None,
        passing: false,
    }));
    let rt = match PyRuntime::new() {
        Ok(rt) => rt,
        Err(message) => {
            let error = PyFailure {
                file: String::new(),
                line: 0,
                message,
                traceback: String::new(),
            };
            let _ = events.send(Event::Failed {
                commands: Vec::new(),
                error,
            });
            return;
        }
    };
    let mut runner = Runner::new(script, rt, &options);
    let result = runner
        .set_up(&options)
        .and_then(|()| runner.init())
        .and_then(|()| runner.renpy_call("_init_ran", vec![]))
        .and_then(|()| runner.styles())
        .and_then(|()| runner.renpy_call("_tell_unheard", vec![]))
        .and_then(|()| match start {
            Start::New => runner.new_game(),
            Start::Load(save) => runner.load_game(save),
        });
    if matches!(result, Err(PyError::Stop)) && matches!(runner.ending(), Some(Ending::Quit)) {
        runner.renpy_call("_tell_quitting", vec![]).ok();
    }
    // Persistent data is kept however the story ended.
    let saved = runner.renpy_call("save_persistent", vec![]);
    let result = result.and(saved);
    let commands = take_commands();
    let event = match result {
        Ok(()) => Some(Event::Ended {
            commands,
            how: Ending::Over,
            change: runner.last_transition(),
        }),
        Err(PyError::Failure(error)) => Some(Event::Failed { commands, error }),
        Err(PyError::Stop) => runner.ending().map(|how| Event::Ended {
            commands,
            how,
            change: runner.last_transition(),
        }),
        // `run` handles these.
        Err(e @ (PyError::Jump(_) | PyError::Call { .. } | PyError::Rollback { .. })) => {
            let error = PyFailure {
                file: String::new(),
                line: 0,
                message: e.to_string(),
                traceback: String::new(),
            };
            Some(Event::Failed { commands, error })
        }
    };
    if let Some(event) = event {
        let _ = events.send(event);
    }
    HOST.set(None);
}

/// A call to return from.
struct Frame {
    return_to: Option<NodeId>,
    /// Whether the call itself was reached from elsewhere than the line
    /// above, which is so again for where it returns to.
    abnormal: bool,
}

impl Frame {
    fn to(return_to: Option<NodeId>) -> Frame {
        Frame {
            return_to,
            abnormal: false,
        }
    }
}

struct Runner {
    script: Arc<Script>,
    rt: PyRuntime,
    stack: Vec<Frame>,
    /// The default statements, in the order init ran them.
    defaults: Vec<NodeId>,
    /// The style statements init reached, with the script they are in.
    /// They run once every init block has.
    styles: Vec<(Arc<Script>, NodeId)>,
    init_phase: bool,
    /// The label a new game starts at in place of `start`.
    from: Option<String>,
    from_line: Option<(String, u32)>,
    opening: Opening,
    /// The statements the project adds.
    own: own::Own,
    /// How many statements failed on the way to that line.
    failed: usize,
    /// The next statement is reached from elsewhere than the line above it;
    /// and whether the one that runs was.
    abnormal: bool,
    came_abnormally: bool,
}

/// What a statement is called where the story is told that it runs. The
/// names are Ren'Py's.
fn statement_name(kind: &NodeKind) -> String {
    match kind {
        NodeKind::Say { .. } => "say",
        NodeKind::Menu {
            arguments: Some(given), ..
        } if on_the_page(given) => "menu-nvl",
        NodeKind::Menu { has_caption: true, .. } => "menu-with-caption",
        NodeKind::Menu { .. } => "menu",
        NodeKind::Pick { .. } => "pick",
        NodeKind::Label { .. } => "label",
        NodeKind::Python { .. } | NodeKind::EarlyPython { .. } => "python",
        NodeKind::If { .. } => "if",
        NodeKind::While { .. } => "while",
        NodeKind::Jump { .. } => "jump",
        NodeKind::Call { .. } => "call",
        NodeKind::Return { .. } => "return",
        NodeKind::Scene { .. } => "scene",
        NodeKind::Show { .. } => "show",
        NodeKind::ShowLayer { .. } | NodeKind::Camera { .. } => "show layer",
        NodeKind::Hide { .. } => "hide",
        NodeKind::With { .. } => "with",
        NodeKind::User(user) => return user.name.join(" "),
        _ => "pass",
    }
    .into()
}

/// `menu (nvl=True)`.
fn on_the_page(given: &Arguments) -> bool {
    let mut names = given.arguments.iter();
    names.any(|(name, value)| name.as_deref() == Some("nvl") && value.text.trim() == "True")
}

/// The statement at `at` and up to `count` in all of those that surely come
/// after it: what each is called, and for a line the code of who says it.
fn ahead(script: &Script, at: &StmtId, count: usize) -> Vec<(String, Option<String>)> {
    let mut next = script.node(at);
    let mut out = Vec::new();
    while let Some(id) = next.filter(|_| out.len() < count) {
        let node = script.ast.get(id);
        let who = match &node.kind {
            NodeKind::Say { who: Some(who), .. } => Some(who.text.clone()),
            _ => None,
        };
        out.push((statement_name(&node.kind), who));
        next = match &node.kind {
            NodeKind::Jump {
                target,
                expression: None,
                ..
            } => script.label(target),
            NodeKind::Jump { .. }
            | NodeKind::Call { .. }
            | NodeKind::Return { .. }
            | NodeKind::Menu { .. }
            | NodeKind::If { .. }
            | NodeKind::While { .. } => None,
            NodeKind::User(u) if u.name == ["map", "open"] => None,
            _ => node.next,
        };
    }
    out
}

fn failure_at(script: &Script, id: NodeId, message: String) -> PyError {
    let loc = &script.ast.get(id).loc;
    PyError::Failure(PyFailure {
        file: loc.file.to_string(),
        line: loc.line,
        message,
        traceback: String::new(),
    })
}

impl Runner {
    fn new(script: Arc<Script>, rt: PyRuntime, options: &StoryOptions) -> Runner {
        Runner {
            script,
            rt,
            stack: Vec::new(),
            defaults: Vec::new(),
            styles: Vec::new(),
            init_phase: false,
            from: options.from.clone(),
            from_line: options.from_line.clone(),
            opening: options.opening,
            own: own::Own::default(),
            failed: 0,
            abnormal: true,
            came_abnormally: true,
        }
    }

    /// What comes before the story's own code: the project's folders and
    /// settings, and the built-in screens.
    fn set_up(&mut self, options: &StoryOptions) -> Result<(), PyError> {
        let persistent = options.persistent.as_ref().map(|p| p.to_string_lossy().into_owned());
        let saves = options.saves.as_ref().map(|p| p.to_string_lossy().into_owned());
        let scenes: Vec<String> = options.scenes.iter().cloned().collect();
        type Spot = (String, String, Option<String>, Option<String>);
        let of_scene = |spots: &BTreeMap<String, Hotspot>| -> BTreeMap<String, Spot> {
            let spot = |(name, h): (&String, &Hotspot)| {
                (
                    name.to_lowercase(),
                    (h.caption.clone(), h.mark.clone(), h.color.clone(), h.highlight.clone()),
                )
            };
            spots.iter().map(spot).collect()
        };
        let hotspots: BTreeMap<String, _> = options.hotspots.iter().map(|(s, h)| (s.clone(), of_scene(h))).collect();
        let builtin = builtin_script();
        let scripts: Vec<String> = [&self.script.files, &builtin.files]
            .into_iter()
            .flatten()
            .map(|f| f.source.to_string())
            .collect();
        let root = options.root.as_ref().map(|p| p.to_string_lossy().into_owned());
        let look = [
            &options.theme,
            &options.accent,
            &options.marks,
            &options.places,
            &options.highlight_look,
            &options.highlight_behind,
        ];
        let look = look.map(Clone::clone);
        let highlights = options.highlights.clone();
        let highlights = highlights.unwrap_or_else(|| crate::gui::HIGHLIGHTS.map(str::to_owned));
        let sizes = [options.place_size, options.hud_size].map(|size| size.unwrap_or(100));
        let clock = options.hud_clock.unwrap_or(true);
        let developer = options.developer;
        let touch = options.small_touch;
        let (speed, volumes) = (options.text_speed, options.volumes);
        let (name, version) = (options.name.clone(), options.version.clone());
        let fullscreen = options.window.then_some(options.fullscreen);
        let printing = match options.print_to_stderr {
            true => self.renpy_call("_print_to_stderr", vec![]),
            false => Ok(()),
        };
        printing
            .and_then(|()| self.renpy_call("_set_project", vec![root.clone()]))
            .and_then(|()| self.renpy_call("_load_persistent", vec![persistent]))
            .and_then(|()| self.renpy_call("_set_saves", vec![saves]))
            .and_then(|()| self.renpy_call_with("_set_scenes", |py| (scenes, hotspots).into_pyobject(py)))
            .and_then(|()| self.renpy_call_with("_set_scripts", |py| PyTuple::new(py, [scripts])))
            .and_then(|()| {
                self.renpy_call_with("_setup", |py| {
                    (
                        root, look, highlights, sizes, clock, developer, touch, speed, volumes, name, version,
                        fullscreen,
                    )
                        .into_pyobject(py)
                })
            })
            .and_then(|()| self.builtin())
    }

    /// Runs Renkatsu's own `gui.rks` and `screens.rks`, before any script
    /// of the project's. The project's `define gui.x` statements run first,
    /// and again in their own turn, so that a colour made from
    /// `gui.accent_color` follows the project's.
    fn builtin(&mut self) -> Result<(), PyError> {
        let own = self.script.clone();
        let mut names = Vec::new();
        let mut defines: Vec<(i32, NodeId)> = Vec::new();
        for id in own.reading_order() {
            let NodeKind::Init { priority, block } = &own.ast.get(id).kind else {
                continue;
            };
            for &n in block {
                if let NodeKind::Define { store, name, .. } = &own.ast.get(n).kind {
                    if store == "store.gui" {
                        names.push(name.clone());
                        defines.push((*priority, n));
                    }
                }
            }
        }
        defines.sort_by_key(|d| d.0);
        for (_, id) in defines {
            // One that needs more than is there yet fails here, and tells
            // so in its own turn if it still does.
            match self.execute(id) {
                Ok(_) | Err(PyError::Failure(_)) => {}
                Err(e) => return Err(e),
            }
        }
        self.renpy_call_with("_begin_builtin", |py| PyTuple::new(py, [names]))?;
        self.script = builtin_script();
        let ran = self.init();
        self.script = own;
        ran?;
        self.renpy_call("_end_builtin", vec![])
    }

    /// Runs the style statements, ours first.
    fn styles(&mut self) -> Result<(), PyError> {
        let styles = std::mem::take(&mut self.styles);
        let declared: BTreeSet<&str> = styles
            .iter()
            .filter(|(script, _)| Arc::ptr_eq(script, &self.script))
            .filter_map(|(script, id)| match &script.ast.get(*id).kind {
                NodeKind::Style { name, .. } => Some(name.as_str()),
                _ => None,
            })
            .collect();
        // Styles for a screen the project has its own of, by their first
        // word.
        let own = self.script.clone();
        let screens: BTreeSet<&str> = own
            .reading_order()
            .into_iter()
            .filter_map(|id| match &own.ast.get(id).kind {
                NodeKind::Screen { name, .. } => Some(name.as_str()),
                _ => None,
            })
            .collect();
        for (script, id) in &styles {
            let node = script.ast.get(*id);
            let NodeKind::Style {
                name,
                parent,
                clear,
                take,
                delattr,
                variant,
                properties,
            } = &node.kind
            else {
                continue;
            };
            let builtin = !Arc::ptr_eq(script, &self.script);
            self.rt.with(&node.loc.file, node.loc.line, |py| {
                let variant = match variant {
                    Some(v) => self.rt.eval_in(py, v)?,
                    None => py.None().into_bound(py),
                };
                let values = PyList::empty(py);
                for (key, value) in properties {
                    values.append((key, self.rt.eval_in(py, value)?))?;
                }
                let args = (
                    name,
                    parent,
                    *clear,
                    take,
                    delattr,
                    variant,
                    values,
                    builtin,
                    declared.contains(name.as_str())
                        || name.split_once('_').is_some_and(|(first, _)| screens.contains(first)),
                );
                self.rt.renpy(py)?.getattr("_style_statement")?.call1(args)?;
                Ok(())
            })?;
        }
        Ok(())
    }

    /// Runs the code that adds statements.
    fn early(&mut self) -> Result<(), PyError> {
        let script = self.script.clone();
        self.init_phase = true;
        self.expect_own()?;
        for id in script.reading_order() {
            if let NodeKind::EarlyPython { code, hide, store } = &script.ast.get(id).kind {
                self.rt.exec(code, *hide, store)?;
            }
        }
        self.import_own()
    }

    fn init(&mut self) -> Result<(), PyError> {
        self.early()?;
        if let Some(d) = self.read_own(false)?.first() {
            return Err(own::told(d));
        }
        self.inits()
    }

    /// Runs what the scripts have for init time.
    fn inits(&mut self) -> Result<(), PyError> {
        /// What runs at init time.
        enum Task {
            Block(NodeId),
            Own(NodeId),
        }
        let script = self.script.clone();
        let mut inits: Vec<(i32, Task)> = Vec::new();
        for id in script.reading_order() {
            if let NodeKind::Init { priority, block } = &script.ast.get(id).kind {
                inits.extend(block.first().map(|first| (*priority, Task::Block(*first))));
            }
            let early = self.early_own().iter().filter(|(_, own)| *own == id);
            inits.extend(early.map(|(priority, own)| (*priority, Task::Own(*own))));
        }
        inits.sort_by_key(|i| i.0);
        for (_, task) in inits {
            self.stack.clear();
            match task {
                Task::Block(first) => self.run(first)?,
                Task::Own(id) => {
                    self.call_own(id, "execute_init")?;
                    self.defaults.push(id);
                }
            }
        }
        self.init_phase = false;
        self.stack.clear();
        self.abnormal = true;
        Ok(())
    }

    /// Runs the default statements. At the start of a game all of them;
    /// after a load, those that have not run (new in the script).
    fn defaults(&mut self, start: bool) -> Result<(), PyError> {
        let script = self.script.clone();
        for &id in &self.defaults.clone() {
            let NodeKind::Default { store, name, expr } = &script.ast.get(id).kind else {
                self.call_own(id, "execute_default")?;
                continue;
            };
            self.rt.with(&expr.file, expr.line, |py| {
                let namespace = self.rt.namespace(py, store)?;
                let renpy = self.rt.renpy(py)?;
                if !start
                    && !renpy
                        .getattr("_needs_default")?
                        .call1((&namespace, name))?
                        .is_truthy()?
                {
                    return Ok(());
                }
                let value = self.rt.eval_in(py, expr)?;
                renpy.getattr("_set_default")?.call1((namespace, name, value))?;
                Ok(())
            })?;
        }
        self.renpy_call("_tell_list", vec![Some("after_default_callbacks".into())])
    }

    /// Goes on from a save.
    fn load_game(&mut self, save: SaveFile) -> Result<(), PyError> {
        let script = self.script.clone();
        let file = script.files.first().map(|f| f.name.to_string()).unwrap_or_default();
        let (how, (current, stack)): (String, (String, Vec<Option<String>>)) = self.rt.with(&file, 0, |py| {
            let state = PyBytes::new(py, &save.state);
            self.rt
                .renpy(py)?
                .getattr("_load")?
                .call1((state, save.meta.statement.as_str()))?
                .extract()
        })?;
        let fallback = match how.as_str() {
            "exact" => LoadFallback::Exact,
            "earlier" => LoadFallback::Earlier,
            "label" => LoadFallback::LabelStart,
            _ => LoadFallback::FailedLabel,
        };
        let current = script.node(&StmtId::new(&current)).ok_or_else(|| {
            PyError::Failure(PyFailure {
                file: file.clone(),
                line: 0,
                message: format!("The save goes on at {current}, which is not in the script."),
                traceback: String::new(),
            })
        })?;
        // A call whose return place is gone is dropped.
        self.stack = stack
            .iter()
            .filter_map(|r| match r {
                Some(id) => script.node(&StmtId::new(id)).map(|n| Frame::to(Some(n))),
                None => Some(Frame::to(None)),
            })
            .collect();
        self.renpy_call("_stage_ensure", vec![])?;
        with_host(|h| {
            let _ = h.events.send(Event::Loaded { fallback });
        })
        .ok();
        self.defaults(false)?;
        self.renpy_call("_check_declared", vec![])?;
        self.renpy_call("_keep_preferences", vec![])?;
        let told = self.tell("after_load_callbacks", current, Some(current))?;
        let current = told.unwrap_or(current);
        let first = match script.label("after_load") {
            Some(after) => {
                self.stack.push(Frame::to(Some(current)));
                self.renpy_call0("_push_dynamic", after)?;
                after
            }
            None => current,
        };
        self.run(first)
    }

    fn new_game(&mut self) -> Result<(), PyError> {
        let script = self.script.clone();
        self.renpy_call("_stage_ensure", vec![])?;
        self.defaults(true)?;
        self.renpy_call("_check_declared", vec![])?;
        if let Some((file, line)) = self.from_line.clone() {
            return self.start_at(&file, line);
        }
        let from = self.from.clone();
        let label = from.as_deref().unwrap_or("start");
        let Some(start) = script.label(label) else {
            return Err(PyError::Failure(PyFailure {
                file: script.files.first().map(|f| f.name.to_string()).unwrap_or_default(),
                line: 0,
                message: format!("could not find label '{label}'."),
                traceback: String::new(),
            }));
        };
        self.renpy_call("_keep_preferences", vec![])?;
        let depth = self.stack.len();
        if let Some(to) = self.tell("start_callbacks", start, None)? {
            let called = self.stack.len() > depth;
            self.run(to)?;
            if !called {
                return Ok(());
            }
        }
        let opening = match from {
            Some(_) => return self.run(start),
            None => self.opening,
        };
        let splash = script.label("splashscreen").filter(|_| opening != Opening::MainMenu);
        if let Opening::Story = opening {
            let first = match splash {
                Some(splash) => {
                    self.stack.push(Frame::to(Some(start)));
                    self.renpy_call0("_push_dynamic", splash)?;
                    splash
                }
                None => start,
            };
            return self.run(first);
        }
        if let Some(splash) = splash {
            self.part(splash)?;
        }
        self.renpy_call("_enter_main_menu", vec![])?;
        if opening != Opening::MainMenu {
            self.renpy_call("_splash_over", vec![])?;
        }
        if let Some(before) = script.label("before_main_menu") {
            self.part(before)?;
        }
        let start = match script.label("main_menu") {
            // It returns to start the story, or jumps to where that starts.
            Some(label) => {
                self.part(label)?;
                if !self.in_main_menu()? {
                    return Ok(());
                }
                start
            }
            None => {
                self.begin(start, false)?;
                match self.renpy_call0("_main_menu", start) {
                    Ok(()) => start,
                    Err(PyError::Jump(label)) => self.lookup(&label, start)?,
                    Err(e) => return Err(e),
                }
            }
        };
        self.renpy_call("_leave_main_menu", vec![])?;
        self.run(start)
    }

    /// Starts the story at a line.
    fn start_at(&mut self, file: &str, line: u32) -> Result<(), PyError> {
        let script = self.script.clone();
        let Some(to) = script.statement_at(file, line) else {
            return Err(PyError::Failure(PyFailure {
                file: file.to_owned(),
                line,
                message: "The story can not start here: this line is not in a label.".into(),
                traceback: String::new(),
            }));
        };
        self.renpy_call("_keep_preferences", vec![])?;
        self.passing(true)?;
        let passed = self.tell("start_callbacks", to, None).and_then(|told| {
            // A label they call is passed, and one they jump to is not on
            // the way to the line.
            if let Some(called) = told.filter(|_| !self.stack.is_empty()) {
                self.pass_call(called, 0)?;
            }
            self.pass_to(to)
        });
        self.passing(false)?;
        passed?;
        // The first thing shown has the scene as it became.
        take_commands();
        let first = match script.label("after_warp") {
            Some(after) => {
                self.stack.push(Frame::to(Some(to)));
                self.renpy_call0("_push_dynamic", after)?;
                after
            }
            None => to,
        };
        self.run(first)
    }

    /// Tells the story's functions that the game started or was loaded,
    /// before the statement `at`. They may show things and go elsewhere, as
    /// a statement does: gives where to, or None to go on. A label they call
    /// returns to `back`.
    fn tell(&mut self, name: &str, at: NodeId, back: Option<NodeId>) -> Result<Option<NodeId>, PyError> {
        let hears = self.rt.with("", 0, |py| {
            self.rt.renpy(py)?.getattr("_hears")?.call1((name,))?.is_truthy()
        })?;
        if !hears {
            return Ok(None);
        }
        let place = self.script.ast.get(at).id.clone();
        loop {
            with_host(|h| h.at = place.clone()).ok();
            self.begin(at, false)?;
            match self.tell_list(name, at) {
                Ok(()) => return Ok(None),
                Err(PyError::Jump(label)) => {
                    self.abnormal = true;
                    return self.lookup(&label, at).map(Some);
                }
                Err(PyError::Call {
                    label, args, kwargs, ..
                }) => {
                    let target = self.lookup(&label, at)?;
                    self.call(target, back, Some((args, kwargs)), at)?;
                    return Ok(Some(target));
                }
                Err(PyError::Rollback {
                    checkpoints,
                    force,
                    greedy,
                }) => {
                    let to = self.rollback(checkpoints, force, greedy, at)?;
                    if let Some(to) = to.filter(|to| *to != at) {
                        return Ok(Some(to));
                    }
                }
                Err(e) => return Err(e),
            }
        }
    }

    fn passing(&self, on: bool) -> Result<(), PyError> {
        with_host(|h| h.passing = on).ok();
        self.rt.with("", 0, |py| {
            self.rt.renpy(py)?.getattr("_pass")?.call1((on,))?;
            Ok(())
        })
    }

    /// Runs what leads to a statement, up to it. Conditions are taken as
    /// they are where that leads there, and menus by the shortest way. What
    /// fails is passed over, as it may need an answer of the player.
    fn pass_to(&mut self, to: NodeId) -> Result<(), PyError> {
        let script = self.script.clone();
        let way = script.way_to(to);
        let mut at = script.way_from(&way);
        let mut passed = HashSet::new();
        while at != to {
            passed.insert(at);
            let Some(planned) = way.next(at) else { return Ok(()) };
            let enters = match &script.ast.get(at).kind {
                NodeKind::Menu { .. } | NodeKind::Pick { .. } => {
                    // The label of a button returns to the `pick`.
                    if let NodeKind::Label { name, .. } = &script.ast.get(planned).kind {
                        if crate::hud::calls(&script.ast, name) {
                            self.call(planned, Some(at), None, at)?;
                        }
                    }
                    at = planned;
                    continue;
                }
                NodeKind::User(u) if u.name == ["map", "open"] => {
                    at = planned;
                    continue;
                }
                NodeKind::Call { .. } => Some(planned) != script.ast.get(at).next,
                _ => true,
            };
            let depth = self.stack.len();
            let told = self.pass(at)?;
            // A call that failed is as one with no arguments.
            if matches!(script.ast.get(at).kind, NodeKind::Call { .. }) {
                if told.is_none() {
                    self.stack.truncate(depth);
                    let next = script.ast.get(at).next;
                    self.call(planned, next, None, at)?;
                }
                if !enters {
                    if let Some(first) = told {
                        self.pass_call(first, depth)?;
                    } else {
                        self.stack.truncate(depth);
                        self.renpy_call0("_pop_dynamic", at)?;
                    }
                }
                at = planned;
                continue;
            }
            if let (true, Some(first)) = (self.stack.len() > depth, told) {
                // Another statement called a label, as `clock advance` may.
                self.pass_call(first, depth)?;
                at = planned;
                continue;
            }
            at = told.filter(|n| way.is_open(*n, &passed)).unwrap_or(planned);
        }
        Ok(())
    }

    /// Runs a label that was called to its return, as the story passes the
    /// call. One that does not come to an end is left.
    fn pass_call(&mut self, first: NodeId, depth: usize) -> Result<(), PyError> {
        const STEPS: usize = 10_000;
        let script = self.script.clone();
        let mut next = Some(first);
        for _ in 0..STEPS {
            let Some(at) = next else { break };
            next = self.pass(at)?.or(script.ast.get(at).next);
            if self.stack.len() <= depth {
                return Ok(());
            }
        }
        while self.stack.len() > depth {
            self.stack.pop();
            self.renpy_call0("_pop_dynamic", first)?;
        }
        Ok(())
    }

    /// Runs one statement as the story passes it, and gives the next one.
    /// None after one that failed, which is told, or that ends something.
    fn pass(&mut self, at: NodeId) -> Result<Option<NodeId>, PyError> {
        with_host(|h| h.at = self.script.ast.get(at).id.clone()).ok();
        self.came_abnormally = std::mem::take(&mut self.abnormal);
        let begun = self.begin(at, true);
        match begun.and_then(|()| self.execute(at)) {
            Ok(next) => Ok(next),
            Err(PyError::Jump(label)) => {
                self.abnormal = true;
                Ok(self.script.label(&label))
            }
            Err(PyError::Failure(e)) => {
                // Enough to see what is missing.
                self.failed += 1;
                if self.failed <= 5 {
                    let told = format!("Passed over {}, line {}: {}", e.file, e.line, e.message);
                    self.renpy_call("_tell", vec![Some(told)])?;
                }
                Ok(None)
            }
            Err(PyError::Call {
                label, args, kwargs, ..
            }) => {
                let Some(label) = self.script.label(&label) else {
                    return Ok(None);
                };
                self.call(label, self.script.ast.get(at).next, Some((args, kwargs)), at)?;
                Ok(Some(label))
            }
            Err(PyError::Stop | PyError::Rollback { .. }) => Ok(None),
        }
    }

    /// Runs a label to its return, before the story starts.
    fn part(&mut self, label: NodeId) -> Result<(), PyError> {
        self.stack.push(Frame::to(None));
        self.renpy_call0("_push_dynamic", label)?;
        self.run(label)
    }

    fn in_main_menu(&self) -> Result<bool, PyError> {
        self.rt.with("", 0, |py| {
            self.rt.renpy(py)?.getattr("_in_main_menu")?.call0()?.is_truthy()
        })
    }

    /// Where the player went, if it is they who stopped the story.
    fn ending(&self) -> Option<Ending> {
        let ending: Result<Option<String>, PyError> = self
            .rt
            .with("", 0, |py| self.rt.renpy(py)?.getattr("_ending")?.call0()?.extract());
        match ending.ok()??.as_str() {
            "main menu" => Some(Ending::MainMenu),
            _ => Some(Ending::Quit),
        }
    }

    /// What the main menu after this game shows with.
    fn last_transition(&self) -> Option<Box<Change>> {
        let json: Result<Option<String>, PyError> = self.rt.with("", 0, |py| {
            self.rt.renpy(py)?.getattr("_last_transition")?.call0()?.extract()
        });
        serde_json::from_str(&json.ok()??).ok()
    }

    /// Calls a function of the `renpy` module, outside any statement.
    /// `actor`: evaluates the card and the attributes' values, at init
    /// time.
    fn declare_actor(&self, user: &UserStatement, loc: &Loc) -> Result<(), PyError> {
        let tag = match user.parsed.get("tag") {
            Some(Value::Text(t)) => t.clone(),
            _ => return Ok(()),
        };
        self.rt.with(&loc.file, loc.line, |py| {
            let card = match user.parsed.get("card") {
                Some(Value::Expr(e)) => self.rt.eval_in(py, e)?,
                _ => py.None().into_bound(py),
            };
            let attributes = PyList::empty(py);
            if let Some(Value::Dict(all)) = user.parsed.get("attributes") {
                for (name, a) in all {
                    let (Some(Value::Text(kind)), Some(Value::Expr(value))) = (a.get("kind"), a.get("value")) else {
                        continue;
                    };
                    attributes.append((name, kind, self.rt.eval_in(py, value)?))?;
                }
            }
            self.rt
                .renpy(py)?
                .getattr("_declare_actor")?
                .call1((tag, card, attributes))?;
            Ok(())
        })
    }

    fn renpy_call(&self, name: &str, args: Vec<Option<String>>) -> Result<(), PyError> {
        let file = self
            .script
            .files
            .first()
            .map(|f| f.name.to_string())
            .unwrap_or_default();
        self.rt.with(&file, 0, |py| {
            self.rt.renpy(py)?.getattr(name)?.call1(PyTuple::new(py, args)?)?;
            Ok(())
        })
    }

    fn renpy_call_with<F>(&self, name: &str, args: F) -> Result<(), PyError>
    where
        F: for<'a> FnOnce(Python<'a>) -> PyResult<Bound<'a, PyTuple>>,
    {
        let file = self
            .script
            .files
            .first()
            .map(|f| f.name.to_string())
            .unwrap_or_default();
        self.rt.with(&file, 0, |py| {
            self.rt.renpy(py)?.getattr(name)?.call1(args(py)?)?;
            Ok(())
        })
    }

    /// Calls the functions of one of the lists of `config`.
    fn tell_list(&self, name: &str, at: NodeId) -> Result<(), PyError> {
        let loc = &self.script.ast.get(at).loc;
        self.rt.with(&loc.file, loc.line, |py| {
            self.rt.renpy(py)?.getattr("_tell_list")?.call1((name,))?;
            Ok(())
        })
    }

    fn renpy_call0(&self, name: &str, at: NodeId) -> Result<(), PyError> {
        let loc = &self.script.ast.get(at).loc;
        self.rt.with(&loc.file, loc.line, |py| {
            self.rt.renpy(py)?.getattr(name)?.call0()?;
            Ok(())
        })
    }

    /// A label, or a statement by its id. One that an update changed gives
    /// the label it was under.
    fn lookup(&self, label: &str, at: NodeId) -> Result<NodeId, PyError> {
        let id = StmtId::new(label);
        self.script
            .label(label)
            .or_else(|| self.script.node(&id))
            .or_else(|| self.script.label(id.label()?))
            .ok_or_else(|| failure_at(&self.script, at, format!("could not find label '{label}'.")))
    }

    /// Runs from `first` until nothing comes next.
    fn run(&mut self, first: NodeId) -> Result<(), PyError> {
        let mut next = Some(first);
        while let Some(id) = next {
            let node_id = self.script.ast.get(id).id.clone();
            HOST.with_borrow_mut(|h| {
                if let Some(h) = h {
                    h.at = node_id;
                }
            });
            let begun = match self.init_phase {
                true => Ok(()),
                false => self.begin(id, true),
            };
            self.came_abnormally = std::mem::take(&mut self.abnormal);
            next = match begun.and_then(|()| self.execute(id)) {
                Ok(n) => n,
                Err(PyError::Jump(label)) => {
                    self.abnormal = true;
                    Some(self.lookup(&label, id)?)
                }
                Err(PyError::Call {
                    label,
                    args,
                    kwargs,
                    from_current,
                }) => {
                    let return_to = match &self.script.ast.get(id).kind {
                        _ if from_current => Some(id),
                        NodeKind::User(u) if matches!(u.parsed, Value::Own(_)) => self.own.goes_on,
                        _ => self.script.ast.get(id).next,
                    };
                    let target = self.lookup(&label, id)?;
                    self.call(target, return_to, Some((args, kwargs)), id)?;
                    Some(target)
                }
                Err(PyError::Rollback {
                    checkpoints,
                    force,
                    greedy,
                }) if !self.init_phase => {
                    match self.rollback(checkpoints, force, greedy, id)? {
                        Some(to) => {
                            take_commands();
                            with_host(|h| {
                                let _ = h.events.send(Event::RolledBack);
                            })
                            .ok();
                            self.own_defaults()?;
                            Some(to)
                        }
                        // Nowhere to go back to: run the statement again.
                        None => Some(id),
                    }
                }
                Err(e) => return Err(e),
            };
        }
        Ok(())
    }

    /// The loop's state, for the rollback log: the statement and where
    /// each call returns to.
    fn state(&self, at: NodeId) -> (String, Vec<Option<String>>) {
        let id = |n: NodeId| self.script.ast.get(n).id.to_string();
        (id(at), self.stack.iter().map(|f| f.return_to.map(id)).collect())
    }

    /// Tells the rollback log a statement starts, and with `told` the
    /// story's functions too.
    fn begin(&self, at: NodeId, told: bool) -> Result<(), PyError> {
        let state = self.state(at);
        let node = self.script.ast.get(at);
        let name = told.then(|| statement_name(&node.kind));
        self.rt.with(&node.loc.file, node.loc.line, |py| {
            self.rt.renpy(py)?.getattr("_begin")?.call1((state, name))?;
            Ok(())
        })
    }

    /// Rolls back, and returns the statement to go on from, with the
    /// return stack as it was there.
    fn rollback(&mut self, checkpoints: i64, force: bool, greedy: bool, at: NodeId) -> Result<Option<NodeId>, PyError> {
        let loc = self.script.ast.get(at).loc.clone();
        let state: Option<(String, Vec<Option<String>>)> = self.rt.with(&loc.file, loc.line, |py| {
            self.rt
                .renpy(py)?
                .getattr("_rollback")?
                .call1((checkpoints, force, greedy))?
                .extract()
        })?;
        let Some((current, stack)) = state else { return Ok(None) };
        let node = |id: &str| {
            self.script
                .node(&StmtId::new(id))
                .ok_or_else(|| failure_at(&self.script, at, format!("rollback to a statement that is gone: {id}")))
        };
        let current = node(&current)?;
        let mut frames = Vec::with_capacity(stack.len());
        for r in &stack {
            frames.push(Frame::to(r.as_deref().map(node).transpose()?));
        }
        self.stack = frames;
        self.abnormal = true;
        Ok(Some(current))
    }

    /// Pushes a call: where to return to, a new dynamic scope, and the
    /// arguments for the label's parameters.
    fn call(
        &mut self,
        _target: NodeId,
        return_to: Option<NodeId>,
        arguments: Option<(Py<PyAny>, Py<PyAny>)>,
        at: NodeId,
    ) -> Result<(), PyError> {
        self.stack.push(Frame {
            return_to,
            abnormal: self.came_abnormally,
        });
        self.abnormal = true;
        let loc = self.script.ast.get(at).loc.clone();
        self.rt.with(&loc.file, loc.line, |py| {
            self.rt.renpy(py)?.getattr("_push_dynamic")?.call0()?;
            let store = self.rt.namespace(py, "store")?;
            match arguments {
                Some((args, kwargs)) => {
                    store.setattr("_args", args)?;
                    store.setattr("_kwargs", kwargs)?;
                }
                None => {
                    store.setattr("_args", py.None())?;
                    store.setattr("_kwargs", py.None())?;
                }
            }
            Ok(())
        })
    }

    fn command(&self, id: NodeId, name: &str) {
        self.command_with(id, name, serde_json::Value::Null);
    }

    fn command_with(&self, id: NodeId, name: &str, values: serde_json::Value) {
        let node = self.script.ast.get(id);
        push_command(Command::Statement {
            id: node.id.clone(),
            name: name.into(),
            line: node.loc.text.to_string(),
            values,
        });
    }

    /// The `with` of a line or a menu: the transition it shows with.
    fn shows_with(&self, with: Option<&PyExpr>) -> Result<(), PyError> {
        let Some(with) = with else { return Ok(()) };
        self.rt.with(&with.file, with.line, |py| {
            let transition = self.rt.eval_in(py, with)?;
            self.rt.renpy(py)?.getattr("transition")?.call1((transition,))?;
            Ok(())
        })
    }

    /// `show screen`, `call screen` and `hide screen`.
    fn screen_statement(&self, name: &str, fields: &Value, loc: &Loc) -> Result<(), PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let field = |key: &str| match fields.get(key) {
                Some(v) => self.value_to_py(py, v),
                None => Ok(py.None().into_bound(py)),
            };
            let renpy = self.rt.renpy(py)?;
            if name == "hide screen" {
                renpy
                    .getattr("_hide_screen_statement")?
                    .call1((field("name")?, field("transition_expr")?))?;
                return Ok(());
            }
            let packed = match fields.get("arguments") {
                Some(Value::Arguments(a)) => self.rt.eval_in(py, &arguments_expr(a, &loc.file, loc.line))?,
                _ => (PyTuple::empty(py), PyDict::new(py)).into_pyobject(py)?.into_any(),
            };
            let function = match name {
                "show screen" => "_show_screen_statement",
                _ => "_call_screen_statement",
            };
            renpy.getattr(function)?.call1((
                field("name")?,
                packed.get_item(0)?,
                packed.get_item(1)?,
                field("zorder")?,
                field("tag")?,
                field("transition_expr")?,
            ))?;
            Ok(())
        })
    }

    /// A Renkatsu statement that changes the stage: its fields are
    /// evaluated and applied (python/_rk_stage.py).
    fn stage_statement(&self, name: &str, fields: &Value, loc: &Loc) -> Result<(), PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let fields = self.value_to_py(py, fields)?;
            self.rt.renpy(py)?.getattr("_run_stage")?.call1((name, fields))?;
            Ok(())
        })
    }

    fn clock_statement(&self, name: &str, fields: &Value, loc: &Loc) -> Result<(), PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let fields = self.value_to_py(py, &crate::clock::asked_later(fields))?;
            self.rt.renpy(py)?.getattr("_clock_statement")?.call1((name, fields))?;
            Ok(())
        })
    }

    /// Gives whether the statement runs again, as `map open` does after a
    /// place refused.
    fn place_statement(&self, name: &str, fields: &Value, loc: &Loc) -> Result<bool, PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let fields = self.value_to_py(py, &crate::place::asked_later(fields))?;
            let again = self.rt.renpy(py)?.getattr("_place_statement")?.call1((name, fields))?;
            again.extract()
        })
    }

    fn hud_statement(&self, name: &str, fields: &Value, loc: &Loc) -> Result<(), PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let fields = self.value_to_py(py, &crate::place::asked_later(fields))?;
            self.rt.renpy(py)?.getattr("_hud_statement")?.call1((name, fields))?;
            Ok(())
        })
    }

    /// `play`, `queue` and `stop`. The sound's name may be one of the
    /// `audio` store.
    fn sound_statement(&self, name: &str, fields: &Value, loc: &Loc) -> Result<(), PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let values = PyDict::new(py);
            let Value::Dict(fields) = fields else { return Ok(()) };
            for (key, value) in fields {
                let value = match value {
                    Value::Expr(file) if key == "file" => {
                        let audio = self.rt.namespace(py, "store.audio")?;
                        self.rt.eval_beside(py, file, &audio)?
                    }
                    // As written, or what Ren'Py's parser puts there.
                    Value::Text(source) => {
                        let source = PyExpr {
                            text: source.clone(),
                            file: loc.file.clone(),
                            line: loc.line,
                            span: Default::default(),
                        };
                        self.rt.eval_in(py, &source)?
                    }
                    _ => self.value_to_py(py, value)?,
                };
                values.set_item(key, value)?;
            }
            self.rt.renpy(py)?.getattr("_sound_statement")?.call1((name, values))?;
            Ok(())
        })
    }

    /// `window show`, `nvl clear` and the others of the text box.
    fn window_statement(&self, name: &str, given: &Value, loc: &Loc) -> Result<(), PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let renpy = self.rt.renpy(py)?;
            let value = |v: &Value| match v {
                // What Ren'Py's parser puts where nothing is written.
                Value::Text(source) => {
                    let source = PyExpr {
                        text: source.clone(),
                        file: loc.file.clone(),
                        line: loc.line,
                        span: Default::default(),
                    };
                    self.rt.eval_in(py, &source)
                }
                _ => self.value_to_py(py, v),
            };
            if name.starts_with("nvl") {
                renpy.getattr("_nvl_statement")?.call1((name, value(given)?))?;
                return Ok(());
            }
            let values = PyDict::new(py);
            match given {
                Value::Dict(fields) => {
                    for (key, v) in fields {
                        values.set_item(key, value(v)?)?;
                    }
                }
                Value::None => values.set_item(&name["window ".len()..], false)?,
                v => values.set_item(&name["window ".len()..], value(v)?)?,
            }
            renpy.getattr("_window_statement")?.call1((name, values))?;
            Ok(())
        })
    }

    /// `voice` and `voice sustain`.
    fn voice_statement(&self, file: &Value, loc: &Loc) -> Result<(), PyError> {
        self.rt.with(&loc.file, loc.line, |py| {
            let renpy = self.rt.renpy(py)?;
            match file {
                Value::Expr(file) => {
                    let audio = self.rt.namespace(py, "store.audio")?;
                    let file = self.rt.eval_beside(py, file, &audio)?;
                    renpy.getattr("_voice_statement")?.call1((file,))?
                }
                _ => renpy.getattr("_voice_sustain")?.call0()?,
            };
            Ok(())
        })
    }

    /// A parsed statement's value in Python, its expressions evaluated.
    fn value_to_py<'py>(&self, py: Python<'py>, value: &Value) -> PyResult<Bound<'py, PyAny>> {
        Ok(match value {
            Value::None | Value::Arguments(_) | Value::Own(_) => py.None().into_bound(py),
            Value::Bool(b) => b.into_pyobject(py)?.to_owned().into_any(),
            Value::Text(t) => t.into_pyobject(py)?.into_any(),
            Value::Expr(e) => self.rt.eval_in(py, e)?,
            Value::Dict(fields) => {
                let d = PyDict::new(py);
                for (k, v) in fields {
                    d.set_item(k, self.value_to_py(py, v)?)?;
                }
                d.into_any()
            }
        })
    }

    /// Runs one node, and returns the node to run next.
    fn execute(&mut self, id: NodeId) -> Result<Option<NodeId>, PyError> {
        let script = self.script.clone();
        let node = script.ast.get(id);
        let next = node.next;
        let loc = &node.loc;
        match &node.kind {
            NodeKind::Say {
                who,
                what,
                interact,
                with,
                arguments,
                attributes,
                temporary_attributes,
                ..
            } => {
                let arguments = match arguments {
                    Some(a) => Some(self.arguments(a, &loc.file, loc.line)?),
                    None => None,
                };
                self.shows_with(with.as_ref())?;
                let source = who.as_ref().map(|w| w.text.trim().to_owned());
                self.rt.with(&loc.file, loc.line, |py| {
                    let who = match who {
                        Some(w) => self.rt.eval_in(py, w)?,
                        None => py.None().into_bound(py),
                    };
                    let (args, kwargs) = match &arguments {
                        Some((a, k)) => (a.bind(py).clone(), k.bind(py).clone()),
                        None => (PyTuple::empty(py).into_any(), PyDict::new(py).into_any()),
                    };
                    let kwargs = kwargs.cast_into::<PyDict>()?;
                    if !kwargs.contains("interact")? {
                        kwargs.set_item("interact", *interact)?;
                    }
                    let source = source.as_deref().into_pyobject(py)?;
                    let mut all = vec![source, who, what.into_pyobject(py)?.into_any()];
                    all.extend(args.try_iter()?.collect::<PyResult<Vec<_>>>()?);
                    self.rt
                        .renpy(py)?
                        .getattr("_set_say_attributes")?
                        .call1((attributes.clone(), temporary_attributes.clone()))?;
                    self.rt
                        .renpy(py)?
                        .getattr("_say_statement")?
                        .call(PyTuple::new(py, all)?, Some(&kwargs))?;
                    Ok(())
                })?;
                Ok(next)
            }
            NodeKind::Python { code, hide, store } => {
                let ran = self.rt.exec(code, *hide, store);
                if !self.init_phase && !matches!(ran, Err(PyError::Failure(_))) {
                    self.tell_list("python_callbacks", id)?;
                }
                ran.map(|()| next)
            }
            NodeKind::If { entries } => {
                for (condition, block) in entries {
                    let taken = match condition {
                        Some(c) => self.rt.eval_bool(c)?,
                        None => true,
                    };
                    if taken {
                        return Ok(block.first().copied().or(next));
                    }
                }
                Ok(next)
            }
            NodeKind::While { condition, block } => {
                if self.rt.eval_bool(condition)? {
                    Ok(block.first().copied().or(next))
                } else {
                    Ok(next)
                }
            }
            NodeKind::Label { name, parameters, .. } => {
                let source = parameters.as_ref().map(signature_source);
                self.rt.with(&loc.file, loc.line, |py| {
                    let code = match &source {
                        Some(params) => self.rt.compile(
                            py,
                            &format!("def _rk_label({params}):\n    return dict(locals())\n"),
                            &loc.file,
                            loc.line,
                            "exec",
                            false,
                        )?,
                        None => py.None().into_bound(py),
                    };
                    self.rt.renpy(py)?.getattr("_enter_label")?.call1((
                        code,
                        source.is_some(),
                        name,
                        self.came_abnormally,
                    ))?;
                    Ok(())
                })?;
                Ok(next)
            }
            NodeKind::Jump {
                target,
                expression,
                global_label,
            } => {
                let label = match expression {
                    Some(e) => self.label_value(e, global_label)?,
                    None => target.clone(),
                };
                self.abnormal = true;
                Ok(Some(self.lookup(&label, id)?))
            }
            NodeKind::Call {
                target,
                expression,
                arguments,
                global_label,
            } => {
                let label = match expression {
                    Some(e) => self.label_value(e, global_label)?,
                    None => target.clone(),
                };
                let target = self.lookup(&label, id)?;
                let arguments = match arguments {
                    Some(a) => Some(self.arguments(a, loc.file.as_ref(), loc.line)?),
                    None => None,
                };
                self.call(target, next, arguments, id)?;
                Ok(Some(target))
            }
            NodeKind::Return { expr } => {
                self.rt.with(&loc.file, loc.line, |py| {
                    let value = match expr {
                        Some(e) => self.rt.eval_in(py, e)?,
                        None => py.None().into_bound(py),
                    };
                    self.rt.namespace(py, "store")?.setattr("_return", value)?;
                    Ok(())
                })?;
                match self.stack.pop() {
                    Some(frame) => {
                        self.abnormal = frame.abnormal;
                        self.renpy_call0("_pop_dynamic", id)?;
                        Ok(frame.return_to)
                    }
                    // The end of an init block, or of the game.
                    None => Ok(None),
                }
            }
            NodeKind::Menu {
                items,
                set,
                arguments,
                with,
                ..
            } => {
                self.shows_with(with.as_ref())?;
                self.menu(id, items, set.as_ref(), arguments.as_ref(), next)
            }
            NodeKind::Pick { items } => {
                let chosen = self.pick(id, items)?;
                Ok(chosen.and_then(|i| items[i].block.first().copied()).or(next))
            }
            NodeKind::Define {
                store,
                name,
                index,
                operator,
                expr,
            } => {
                self.rt.with(&loc.file, loc.line, |py| {
                    let value = self.rt.eval_in(py, expr)?;
                    let renpy = self.rt.renpy(py)?;
                    let index = match index {
                        Some(i) => self.rt.eval_in(py, i)?,
                        None => renpy.getattr("_MISSING")?,
                    };
                    let namespace = self.rt.namespace(py, store)?;
                    renpy
                        .getattr("_define")?
                        .call1((namespace, name, index, operator, value))?;
                    Ok(())
                })?;
                Ok(next)
            }
            NodeKind::Default { .. } => {
                if self.init_phase {
                    self.defaults.push(id);
                }
                Ok(next)
            }
            NodeKind::User(user) if matches!(user.parsed, Value::Own(_)) => self.execute_own(id, user),
            NodeKind::Post { of, .. } => {
                self.call_own(*of, "post_execute")?;
                Ok(next)
            }
            NodeKind::User(user) => {
                let name = user.name.join(" ");
                if name == "pause" {
                    let seconds = match user.parsed.get("delay") {
                        Some(Value::Expr(e)) => self.rt.with(&e.file, e.line, |py| {
                            let v = self.rt.eval_in(py, e)?;
                            if v.is_none() {
                                Ok(None)
                            } else {
                                v.extract::<f64>().map(Some)
                            }
                        })?,
                        _ => None,
                    };
                    self.rt.with(&loc.file, loc.line, |py| {
                        self.rt.renpy(py)?.getattr("pause")?.call1((seconds,))?;
                        Ok(())
                    })?;
                } else if matches!(name.as_str(), "show screen" | "call screen" | "hide screen") {
                    self.screen_statement(&name, &user.parsed, loc)?;
                } else if matches!(user.name[0].as_str(), "play" | "queue" | "stop") {
                    self.sound_statement(&name, &user.parsed, loc)?;
                } else if user.name[0] == "voice" {
                    self.voice_statement(&user.parsed, loc)?;
                } else if matches!(user.name[0].as_str(), "window" | "nvl") {
                    self.window_statement(&name, &user.parsed, loc)?;
                } else if name == "actor" {
                    self.declare_actor(user, loc)?;
                } else if user.name[0] == "clock" {
                    self.clock_statement(&name, &user.parsed, loc)?;
                } else if matches!(name.as_str(), "map" | "map open" | "place" | "place here") {
                    if self.place_statement(&name, &user.parsed, loc)? {
                        return Ok(Some(id));
                    }
                } else if user.name[0] == "hud" {
                    self.hud_statement(&name, &user.parsed, loc)?;
                } else if STAGE_STATEMENTS.contains(&name.as_str()) {
                    self.stage_statement(&name, &user.parsed, loc)?;
                } else {
                    self.command(id, &name);
                }
                Ok(next)
            }
            NodeKind::Show { imspec, atl } => {
                let values = self.rt.with(&loc.file, loc.line, |py| {
                    let renpy = self.rt.renpy(py)?;
                    let at = self.values_of(py, &imspec.at_list)?;
                    if imspec.expression.is_none()
                        && on_master(&imspec.layer)
                        && renpy.getattr("_is_actor")?.call1((&imspec.name[0],))?.is_truthy()?
                    {
                        let shown = (imspec.name.clone(), &imspec.tag, at, atl.is_some());
                        return renpy.getattr("_stage_show")?.call1(shown)?.extract();
                    }
                    self.show_picture(py, id, imspec, at, atl.is_some(), false)?;
                    Ok(None)
                })?;
                self.command_with(id, "show", json_value(values));
                Ok(next)
            }
            NodeKind::Scene { imspec, layer, atl } => {
                let layer = imspec.as_ref().and_then(|i| i.layer.clone()).or(layer.clone());
                let values: Option<String> = self.rt.with(&loc.file, loc.line, |py| {
                    let renpy = self.rt.renpy(py)?;
                    if !on_master(&layer) {
                        renpy.getattr("_clear_layer")?.call1((&layer,))?;
                        return Ok(None);
                    }
                    let (words, path) = match imspec {
                        None => (None, py.None().into_bound(py)),
                        Some(i) => match &i.expression {
                            Some(e) => (None, self.rt.eval_in(py, e)?),
                            None => (Some(i.name.clone()), py.None().into_bound(py)),
                        },
                    };
                    renpy.getattr("_stage_scene")?.call1((words, path))?.extract().map(Some)
                })?;
                let values = json_value(values);
                let opened = !values["scene"].is_null();
                self.command_with(id, "scene", values);
                let layer = layer.unwrap_or_else(|| "master".into());
                self.rt.with(&loc.file, loc.line, |py| {
                    self.rt.renpy(py)?.getattr("_scene_ran")?.call1((layer,))?;
                    if let Some(imspec) = imspec.as_ref().filter(|_| !opened) {
                        let at = self.values_of(py, &imspec.at_list)?;
                        self.show_picture(py, id, imspec, at, atl.is_some(), true)?;
                    }
                    Ok(())
                })?;
                Ok(next)
            }
            NodeKind::Hide { imspec } => {
                let tag = imspec.tag.clone().unwrap_or_else(|| imspec.name[0].clone());
                let values = self.rt.with(&loc.file, loc.line, |py| {
                    let renpy = self.rt.renpy(py)?;
                    let gone: Option<String> = match on_master(&imspec.layer) {
                        true => renpy.getattr("_stage_hide")?.call1((&tag,))?.extract()?,
                        false => None,
                    };
                    if gone.is_none() {
                        renpy.getattr("hide")?.call1((&tag, &imspec.layer))?;
                    }
                    Ok(gone)
                })?;
                self.command_with(id, "hide", json_value(values));
                Ok(next)
            }
            NodeKind::ShowLayer { layer, at_list, atl } | NodeKind::Camera { layer, at_list, atl } => {
                let camera = matches!(node.kind, NodeKind::Camera { .. });
                self.rt.with(&loc.file, loc.line, |py| {
                    let at = self.values_of(py, at_list)?;
                    let atl = atl.is_some().then(|| node.id.as_str());
                    let shown = (layer, at, atl, camera);
                    self.rt.renpy(py)?.getattr("_show_layer_statement")?.call1(shown)?;
                    Ok(())
                })?;
                self.command(id, if camera { "camera" } else { "show layer" });
                Ok(next)
            }
            NodeKind::With { expr, paired } => {
                self.rt.with(&loc.file, loc.line, |py| {
                    let value = |e: &Option<PyExpr>| match e {
                        Some(e) => self.rt.eval_in(py, e),
                        None => Ok(py.None().into_bound(py)),
                    };
                    let (expr, paired) = (value(expr)?, value(paired)?);
                    self.rt.renpy(py)?.getattr("_with_statement")?.call1((expr, paired))?;
                    Ok(())
                })?;
                Ok(next)
            }
            NodeKind::Style { .. } => {
                if self.init_phase {
                    self.styles.push((self.script.clone(), id));
                }
                Ok(next)
            }
            NodeKind::Image { name, expr, atl } => {
                self.rt.with(&loc.file, loc.line, |py| {
                    // Read when it first shows.
                    let value = match expr {
                        Some(e) => expr_code(py, e)?,
                        None => py.None().into_bound(py),
                    };
                    let atl = atl.as_ref().map(|a| a.to_py(py, &|e| expr_code(py, e))).transpose()?;
                    self.rt
                        .renpy(py)?
                        .getattr("_image_statement")?
                        .call1((name.join(" "), value, atl))?;
                    Ok(())
                })?;
                Ok(next)
            }
            NodeKind::Transform {
                store,
                name,
                atl,
                parameters,
            } => {
                self.rt.with(&loc.file, loc.line, |py| {
                    let namespace = self.rt.namespace(py, store)?;
                    let atl = atl.to_py(py, &|e| expr_code(py, e))?;
                    let parameters = self.parameters(py, parameters.as_ref(), loc)?;
                    self.rt
                        .renpy(py)?
                        .getattr("_transform_statement")?
                        .call1((namespace, name, atl, parameters))?;
                    Ok(())
                })?;
                Ok(next)
            }
            NodeKind::Screen { name, parameters, body } => {
                self.rt.with(&loc.file, loc.line, |py| {
                    let parameters = self.parameters(py, parameters.as_ref(), loc)?;
                    let block = block_to_py(py, &body.block)?;
                    py.import("_rk_screen")?.getattr("define")?.call1((
                        name,
                        parameters,
                        &body.tag,
                        block.get_item(0)?,
                        block.get_item(1)?,
                    ))?;
                    Ok(())
                })?;
                Ok(next)
            }
            // Init blocks run at the start, by priority; reached in the
            // story they are passed over. The rest is for later phases.
            _ => Ok(next),
        }
    }

    /// Code that makes `_rk_label`, a function that gives the values of
    /// these parameters by name; None for no parameters.
    fn parameters<'py>(&self, py: Python<'py>, p: Option<&Signature>, loc: &Loc) -> PyResult<Bound<'py, PyAny>> {
        let Some(p) = p else {
            return Ok(py.None().into_bound(py));
        };
        let source = format!("def _rk_label({}):\n    return dict(locals())\n", signature_source(p));
        self.rt.compile(py, &source, &loc.file, loc.line, "exec", false)
    }

    /// The values of some expressions.
    fn values_of<'py>(&self, py: Python<'py>, all: &[PyExpr]) -> PyResult<Bound<'py, PyList>> {
        let list = PyList::empty(py);
        for e in all {
            list.append(self.rt.eval_in(py, e)?)?;
        }
        Ok(list)
    }

    /// Shows the 2D picture of `show`, or the one that `scene` puts behind
    /// all others.
    fn show_picture(
        &self,
        py: Python<'_>,
        id: NodeId,
        imspec: &ImageSpec,
        at: Bound<'_, PyList>,
        atl: bool,
        back: bool,
    ) -> PyResult<()> {
        let value = |e: &Option<PyExpr>| match e {
            Some(e) => self.rt.eval_in(py, e),
            None => Ok(py.None().into_bound(py)),
        };
        let fields = PyDict::new(py);
        fields.set_item("name", &imspec.name)?;
        fields.set_item("what", value(&imspec.expression)?)?;
        fields.set_item("tag", &imspec.tag)?;
        fields.set_item("at", at)?;
        fields.set_item("layer", &imspec.layer)?;
        fields.set_item("zorder", value(&imspec.zorder)?)?;
        fields.set_item("behind", &imspec.behind)?;
        fields.set_item("atl", atl.then(|| self.script.ast.get(id).id.as_str()))?;
        fields.set_item("back", back)?;
        self.rt.renpy(py)?.getattr("_show_statement")?.call((), Some(&fields))?;
        Ok(())
    }

    /// A label name from `jump expression` or `call expression`.
    fn label_value(&self, expr: &PyExpr, global_label: &str) -> Result<String, PyError> {
        let label: String = self.rt.with(&expr.file, expr.line, |py| {
            Ok(self.rt.eval_in(py, expr)?.str()?.to_string())
        })?;
        Ok(if label.starts_with('.') {
            format!("{global_label}{label}")
        } else {
            label
        })
    }

    /// Evaluates call arguments to (args, kwargs).
    fn arguments(&self, a: &Arguments, file: &str, line: u32) -> Result<(Py<PyAny>, Py<PyAny>), PyError> {
        let expr = arguments_expr(a, file, line);
        self.rt.with(file, line, |py| {
            let packed = self.rt.eval_in(py, &expr)?;
            Ok((packed.get_item(0)?.unbind(), packed.get_item(1)?.unbind()))
        })
    }

    fn menu(
        &mut self,
        id: NodeId,
        items: &[crate::ast::MenuItem],
        set: Option<&PyExpr>,
        arguments: Option<&Arguments>,
        next: Option<NodeId>,
    ) -> Result<Option<NodeId>, PyError> {
        let loc = self.script.ast.get(id).loc.clone();
        let mut narration = Vec::new();
        let mut choices = Vec::new();
        for (i, item) in items.iter().enumerate() {
            if item.block.is_none() {
                narration.push(item.label.clone());
                continue;
            }
            let enabled = match &item.condition {
                Some(c) => self.rt.eval_bool(c)?,
                None => true,
            };
            choices.push((item.label.clone(), enabled, i, item.arguments.as_ref()));
        }
        let chosen: Option<usize> = self.rt.with(&loc.file, loc.line, |py| {
            let renpy = self.rt.renpy(py)?;
            if !narration.is_empty() {
                renpy
                    .getattr("_say_statement")?
                    .call1((py.None(), py.None(), narration.join("\n"), false))?;
            }
            let menuset = match set {
                Some(s) => self.rt.eval_in(py, s)?,
                None => py.None().into_bound(py),
            };
            let given = |a: Option<&Arguments>| match a {
                Some(a) => self.rt.eval_in(py, &arguments_expr(a, &loc.file, loc.line)),
                None => Ok(py.None().into_bound(py)),
            };
            let list = PyList::empty(py);
            for (caption, enabled, index, arguments) in &choices {
                list.append((caption, *enabled, *index, given(*arguments)?))?;
            }
            renpy
                .getattr("_menu_statement")?
                .call1((list, menuset, given(arguments)?))?
                .extract()
        })?;
        Ok(match chosen {
            Some(i) => items[i].block.as_ref().and_then(|b| b.first().copied()).or(next),
            None => next,
        })
    }

    /// Which of the items the player picks.
    fn pick(&self, id: NodeId, items: &[PickItem]) -> Result<Option<usize>, PyError> {
        let loc = &self.script.ast.get(id).loc;
        let mut open = Vec::new();
        for (i, item) in items.iter().enumerate() {
            if item.condition.as_ref().map_or(Ok(true), |c| self.rt.eval_bool(c))? {
                open.push((i, item));
            }
        }
        self.rt.with(&loc.file, loc.line, |py| {
            let value = |e: Option<&PyExpr>| e.map(|e| self.rt.eval_in(py, e)).transpose();
            let list = PyList::empty(py);
            for (i, item) in open {
                let (tag, name) = match &item.target {
                    PickTarget::Tag(tag) => (Some(&tag.text), None),
                    PickTarget::Name(name) => (None, Some(name)),
                };
                let caption = value(item.caption.as_ref())?;
                let area = value(item.area.as_ref())?;
                list.append((i, tag, value(name)?, caption, &item.mark, &item.highlight, area))?;
            }
            PyModule::import(py, "_rk_pick")?
                .getattr("statement")?
                .call1((list,))?
                .extract()
        })
    }
}

/// Renkatsu's own screens, as a script.
fn builtin_script() -> Arc<Script> {
    static SCRIPT: std::sync::OnceLock<Arc<Script>> = std::sync::OnceLock::new();
    SCRIPT
        .get_or_init(|| Arc::new(Script::load(crate::gui::FILES.iter().copied(), &Registry::renkatsu())))
        .clone()
}

/// Call arguments as an expression that gives (args, kwargs).
fn arguments_expr(a: &Arguments, file: &str, line: u32) -> PyExpr {
    let parts: Vec<String> = a
        .arguments
        .iter()
        .enumerate()
        .map(|(i, (name, expr))| {
            if a.starred.contains(&i) {
                format!("*({})", expr.text)
            } else if a.doublestarred.contains(&i) {
                format!("**({})", expr.text)
            } else if let Some(name) = name {
                format!("{name}=({})", expr.text)
            } else {
                format!("({})", expr.text)
            }
        })
        .collect();
    PyExpr {
        text: format!("__import__('renpy')._pack({})", parts.join(", ")),
        file: file.into(),
        line,
        span: Default::default(),
    }
}

/// Python text for python/_rk_screen.py to run when it needs it.
fn code<'py>(py: Python<'py>, source: &str, file: &str, line: u32, mode: &str) -> PyResult<Bound<'py, PyAny>> {
    py.import("_rk_screen")?
        .getattr("Code")?
        .call1((source, file, line, mode))
}

fn expr_code<'py>(py: Python<'py>, e: &PyExpr) -> PyResult<Bound<'py, PyAny>> {
    code(py, &e.text, &e.file, e.line, "eval")
}

/// A screen's block as python/_rk_screen.py reads it: its properties and
/// its children.
fn block_to_py<'py>(py: Python<'py>, block: &Block) -> PyResult<Bound<'py, PyTuple>> {
    let keywords = PyList::empty(py);
    for (name, value) in &block.keywords {
        keywords.append((name, expr_code(py, value)?))?;
    }
    let children = PyList::empty(py);
    for (place, item) in block.children.iter().enumerate() {
        children.append(item_to_py(py, item, place)?)?;
    }
    (keywords, children).into_pyobject(py)
}

/// A screen statement: its name, then what `do_` and that name in
/// python/_rk_screen.py takes.
fn item_to_py<'py>(py: Python<'py>, item: &Item, place: usize) -> PyResult<Bound<'py, PyTuple>> {
    let optional = |e: &Option<PyExpr>| match e {
        Some(e) => expr_code(py, e),
        None => Ok(py.None().into_bound(py)),
    };
    match &item.kind {
        ItemKind::Element {
            name,
            positional,
            block,
            variable,
        } => {
            let values = PyList::empty(py);
            for e in positional {
                values.append(expr_code(py, e)?)?;
            }
            ("element", *name, values, block_to_py(py, block)?, variable).into_pyobject(py)
        }
        ItemKind::If { entries, showif } => {
            let list = PyList::empty(py);
            for (condition, block) in entries {
                list.append((optional(condition)?, block_to_py(py, block)?))?;
            }
            (if *showif { "showif" } else { "if" }, list).into_pyobject(py)
        }
        ItemKind::For {
            target,
            index,
            items,
            block,
        } => {
            let simple = target.chars().all(|c| c.is_alphanumeric() || c == '_');
            let target = match simple {
                true => target.into_pyobject(py)?.into_any(),
                false => code(py, &format!("{target} = _sl2_i"), &item.file, item.line, "exec")?,
            };
            (
                "for",
                target,
                optional(index)?,
                expr_code(py, items)?,
                block_to_py(py, block)?,
            )
                .into_pyobject(py)
        }
        ItemKind::Break => ("break",).into_pyobject(py),
        ItemKind::Continue => ("continue",).into_pyobject(py),
        ItemKind::Python(c) => ("python", code(py, &c.source, &c.file, c.line, "exec")?).into_pyobject(py),
        ItemKind::Default { name, value } => ("default", name, expr_code(py, value)?).into_pyobject(py),
        ItemKind::Use {
            target,
            arguments,
            id,
            block,
            ..
        } => {
            let target = match target {
                UseTarget::Name(n) => n.into_pyobject(py)?.into_any(),
                UseTarget::Expression(e) => expr_code(py, e)?,
            };
            let arguments = arguments.as_ref().map(|a| arguments_expr(a, &item.file, item.line));
            let block = match block {
                Some(b) => block_to_py(py, b)?.into_any(),
                None => py.None().into_bound(py),
            };
            let place = format!("{}:{}:{place}", item.file, item.line);
            ("use", target, optional(&arguments)?, optional(id)?, block, place).into_pyobject(py)
        }
        ItemKind::Transclude => ("transclude",).into_pyobject(py),
    }
}

/// A label's parameters as Python source, for a `def`.
fn signature_source(sig: &Signature) -> String {
    let mut out: Vec<String> = Vec::new();
    let mut star_done = false;
    let last_positional_only = sig.parameters.iter().rposition(|p| p.kind == ParamKind::PositionalOnly);
    for (i, p) in sig.parameters.iter().enumerate() {
        let default = p.default.as_ref().map(|d| format!("=({})", d.text)).unwrap_or_default();
        match p.kind {
            ParamKind::VarPositional => {
                out.push(format!("*{}", p.name));
                star_done = true;
            }
            ParamKind::VarKeyword => out.push(format!("**{}", p.name)),
            ParamKind::KeywordOnly => {
                if !star_done {
                    out.push("*".into());
                    star_done = true;
                }
                out.push(format!("{}{default}", p.name));
            }
            _ => out.push(format!("{}{default}", p.name)),
        }
        if Some(i) == last_positional_only {
            out.push("/".into());
        }
    }
    out.join(", ")
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ast::Parameter;

    #[test]
    fn signatures_become_python() {
        let p = |name: &str, kind, default: Option<&str>| Parameter {
            name: name.into(),
            kind,
            default: default.map(|d| PyExpr {
                text: d.into(),
                file: "f".into(),
                line: 1,
                span: Default::default(),
            }),
        };
        let sig = Signature {
            parameters: vec![
                p("a", ParamKind::PositionalOnly, None),
                p("b", ParamKind::PositionalOrKeyword, Some("1")),
                p("c", ParamKind::KeywordOnly, None),
                p("kw", ParamKind::VarKeyword, None),
            ],
        };
        assert_eq!(signature_source(&sig), "a, /, b=(1), *, c, **kw");
    }
}
