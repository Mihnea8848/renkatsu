// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The project's game, played in the viewport.
//!
//! The story runs in the player, a process of its own
//! (`rk_script::RemoteStory`), and shows on a copy of the open scene: what
//! was being edited, with its history, is put aside at the start and comes
//! back as it was when the game stops.

mod places;

use std::collections::{BTreeSet, HashSet};

use eframe::wgpu;
use egui::{Align2, Color32, Key, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_script::stage::Daytime;
use rk_script::transition::{Change, Layer};
use rk_script::ui::{Behind, Thing};
use rk_script::{Ending, Event, Interaction, Message, RemoteStory, Reply, Script, TimelineWait, TrustList};

use crate::camera::ViewCamera;
use crate::glide::Lit;
use crate::keymap::Action;
use crate::pictures::{Board, Frame as Frame2d};
use crate::pointing::{Sight, Spots};
use crate::scene::{Document, ObjectId, Scene};
use crate::screens::{Answer, Hears, Screens};
use crate::state::{Command, Playback, State};
use crate::story::StoryView;
use crate::story_sound::{Background, StorySound};
use crate::timeline::time::{play_shape, Press};
use crate::transitions::{Drawn, Frame, Transitions};
use crate::widgets::{self, bar_divider, flat_button, glyph, hair_v, icon_button};
use crate::Look;
use places::MovePlaces;

/// What was being edited, put aside while the game plays.
struct Kept {
    doc: Document,
    saved: Scene,
    playback: Playback,
    clock: f32,
    loop_sequence: bool,
    solo: Option<ObjectId>,
    folded: HashSet<ObjectId>,
    isolated: Vec<ObjectId>,
    open_card: Option<crate::timeline::depth::Open>,
    camera: Option<ViewCamera>,
}

/// What the story waits for.
struct Waiting {
    interaction: Interaction,
    /// The game's screens as it shows them.
    ui: Box<rk_script::Ui>,
    /// Seconds it has waited, without the time the game was paused.
    seconds: f64,
    /// When it goes on by itself, and the seconds since its line changed
    /// last.
    advance: Option<rk_script::Advance>,
    still: f64,
    /// The story wants to hear how its line appears; and how far it heard.
    follows: bool,
    heard: (usize, bool),
    /// It was answered; it shows until the next one comes.
    answered: bool,
}

/// A game that plays.
pub struct Game {
    kept: Kept,
    story: RemoteStory,
    /// The story that comes next, until it shows: from a save the player
    /// loads, or from the main menu.
    loading: Option<RemoteStory>,
    /// Pictures saves want of the scene, and whether what they show is
    /// there.
    pictures: Vec<(std::path::PathBuf, [u32; 2], bool)>,
    view: StoryView,
    actors: BTreeSet<String>,
    /// Where it was started.
    begin: Begin,
    /// The game goes to its main menu when the story is over; one started
    /// from a scene does once the player went there.
    has_menu: bool,
    /// The user trusts the project for this run only.
    once: bool,
    waiting: Option<Waiting>,
    screens: Screens,
    transitions: Transitions,
    /// The time of day that shows, and what is over it: a time the clock
    /// lacks, a weather and an event.
    daytime: (Option<Daytime>, [Option<String>; 3]),
    /// The picture passes into that of another light, not by a transition
    /// of the story.
    relights: bool,
    /// The 2D pictures; none while the 3D view shows as it is.
    look: Option<Look2d>,
    board: Board,
    /// What the player saw last.
    drawn: Option<Drawn>,
    /// What the main menu shows with, as it comes next.
    last: Option<Box<Change>>,
    /// Whether the scene played when the game was paused.
    paused: Option<Playback>,
    /// Whether the scene played when the game menu opened, which holds it.
    held: Option<Playback>,
    /// How loud the player wants the game.
    volumes: rk_script::ui::Volumes,
    sound: StorySound,
    /// Whether the story takes something to play, and is told when
    /// nothing does.
    hears: bool,
    /// The actor who says what the story's voice channel plays.
    speaker: Option<String>,
    /// Seconds since a voice played last; endless before the first.
    quiet: f64,
    /// The main menu comes next: it starts as a game does.
    menu_next: bool,
    /// It goes on in a window of its own once the story gave a save.
    leaves: bool,
    /// A scene builds: nothing shows until it is there.
    building: bool,
    /// A menu was open as the frame began: a click only closes it.
    menu: bool,
    /// What was said to be wrong already.
    told: BTreeSet<String>,
    places: MovePlaces,
}

/// The 2D pictures as the story told them last.
struct Look2d {
    pictures: Box<rk_script::pictures::Pictures>,
    /// Seconds into the interaction they are from.
    at: f64,
    /// Later ones were asked for, for this second.
    asked: Option<f64>,
}

/// Where the user starts a game.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub enum Begin {
    #[default]
    Start,
    /// Where the story shows the open scene.
    Scene,
    /// At a line of a script, counted from 1, and what is written there.
    Line { file: String, line: u32, text: String },
}

/// Where a game begins.
#[derive(Clone, Debug)]
pub enum Entry {
    /// As its player starts it, with the main menu.
    Start,
    /// At a label of the story, with no main menu.
    Label(String),
    /// At a line of a script, as if it was played to there, with no main
    /// menu.
    Line(String, u32),
    /// The main menu, as the player comes back to it.
    MainMenu,
    /// From a save.
    Save(std::path::PathBuf),
}

/// The sizes the size menu lists, and what they are.
const SIZES: [([u32; 2], &str); 6] = [
    ([1920, 1080], "16:9"),
    ([1280, 720], "16:9"),
    ([2560, 1080], "21:9"),
    ([1024, 768], "4:3"),
    ([1280, 800], "Handheld"),
    ([1080, 2340], "Phone"),
];

/// The size that fills the viewport, whatever that is.
pub const FILL: [u32; 2] = [0, 0];

/// Seconds between two looks for the project's story files.
const LOOK_AGAIN: f64 = 1.0;

impl Game {
    pub fn paused(&self) -> bool {
        self.paused.is_some()
    }

    /// The scene being edited and as it was saved, for what goes on with
    /// them while the game plays.
    pub fn edited(&self) -> (&Document, &Scene) {
        (&self.kept.doc, &self.kept.saved)
    }

    /// Gives a time of day another name in the scene put aside.
    pub fn rename_daytime(&mut self, old: &str, new: &str) {
        self.kept.doc.rename_daytime(old, new);
        crate::daytimes::rename(&mut self.kept.saved.daytimes, old, new);
    }

    /// Swaps the edited scene with the game's, in the state's hands.
    pub fn swap(&mut self, st: &mut State) {
        std::mem::swap(&mut self.kept.doc, &mut st.doc);
        std::mem::swap(&mut self.kept.saved, &mut st.saved);
    }

    /// The end of the part of the Timeline that plays, and whether no part
    /// does.
    pub fn section(&self) -> (Option<f32>, bool) {
        (self.view.end(), self.view.rests())
    }

    /// The scene's sound, as loud as the player wants it.
    pub fn loud(&self, sound: &mut crate::scene::SceneSound) {
        let v = &self.volumes;
        sound.music *= v.of("music");
        sound.effects *= v.of("sfx");
        sound.ambience *= v.of("sfx");
        sound.voices *= v.of("voice");
    }

    /// The outlines of what the player can click, in the 3D view. Those
    /// that look the same are one.
    fn outlines(&self, scene: &Scene, screen: Rect, ppp: f32) -> Vec<crate::live::Outline> {
        let Some(waiting) = &self.waiting else {
            return Vec::new();
        };
        let unit = crate::screens::unit(&waiting.ui, screen) * ppp;
        let mut all: Vec<crate::live::Outline> = Vec::new();
        for o in &self.screens.outlined {
            let found = match &o.thing {
                Thing::Tag(tag) => crate::story::actor(scene, tag),
                Thing::Name(name) => crate::story::pickable(scene, name),
                Thing::Area(_) => None,
            };
            let Some(id) = found.filter(|id| scene.shown(*id)) else {
                continue;
            };
            let [color, edge, fill] = [o.line, o.edge, o.fill].map(|c| c.map(|v| f32::from(v) / 255.0));
            let behind = match o.behind {
                Behind::Hidden => 0.0,
                Behind::Fainter => 0.35,
                Behind::Visible => 1.0,
            };
            let same = |a: &crate::live::Outline| (a.color, a.edge, a.fill, a.behind) == (color, edge, fill, behind);
            match all.iter_mut().find(|a| same(a)) {
                Some(same) => same.objects.push(id),
                None => all.push(crate::live::Outline {
                    objects: vec![id],
                    color,
                    edge,
                    fill,
                    width: OUTLINE * unit,
                    edge_width: EDGE * unit,
                    behind,
                    in_game: true,
                }),
            }
        }
        all
    }

    /// Answers the story, once for each time it waits.
    fn answer(&mut self, reply: Reply) {
        if let Some(waiting) = self.waiting.as_mut().filter(|w| !w.answered) {
            waiting.answered = true;
            let heard = self.sound.heard();
            if !heard.is_empty() || self.hears {
                self.hears = !heard.is_empty();
                self.story.reply(&Reply::Heard(heard.to_vec()));
            }
            if self.look.is_some() {
                self.story.reply(&Reply::Time(waiting.seconds));
            }
            self.story.reply(&reply);
        }
    }

    /// Whether `scene` closed the 3D scene: only its characters show.
    pub fn flat(&self) -> bool {
        self.look.as_ref().is_some_and(|l| l.pictures.flat)
    }

    /// Takes the pictures an interaction or a frame came with.
    fn takes(&mut self, pictures: Option<Box<rk_script::pictures::Pictures>>, at: f64) {
        self.look = pictures.map(|pictures| {
            self.board.soon(&pictures.soon);
            Look2d {
                pictures,
                at,
                asked: None,
            }
        });
    }

    /// Asks the story how its pictures look now, once they change.
    fn moves(&mut self) {
        let Some(waiting) = self.waiting.as_ref().filter(|w| !w.answered) else {
            return;
        };
        let now = waiting.seconds;
        let Some(look) = self.look.as_mut().filter(|l| l.asked.is_none()) else {
            return;
        };
        if now > look.at && look.pictures.next.is_some_and(|next| now >= look.at + next) {
            look.asked = Some(now);
            self.story.reply(&Reply::Frame(now));
        }
    }

    /// Follows the voice: the mouth of who speaks moves with it, and the
    /// story hears when it is over.
    fn listen(&mut self, st: &mut State, dt: f64) {
        let heard = st.audio.channels(|c| c.get("voice").listen());
        let who = self
            .speaker
            .as_ref()
            .and_then(|tag| crate::story::actor(st.doc.scene(), tag));
        st.voices.story = heard
            .zip(who)
            .map(|(samples, who)| crate::voices::StoryVoice { who, samples });
        if self.sound.plays("voice") {
            self.quiet = 0.0;
            return;
        }
        let over = self.quiet == 0.0;
        self.quiet += dt.max(f64::EPSILON);
        if over && self.waiting.as_ref().is_some_and(|w| !w.answered) {
            let heard = self.sound.heard();
            self.hears = !heard.is_empty();
            self.story.reply(&Reply::Heard(heard.to_vec()));
        }
    }

    /// What the story does not know yet of how its line appears. When the
    /// game skips, nothing of that is seen.
    fn unheard(&mut self) -> Option<Reply> {
        let now = self.screens.shows()?;
        let waiting = self.waiting.as_mut().filter(|w| w.follows && !w.answered)?;
        if waiting.ui.menu || waiting.advance.is_some_and(|a| a.skipping) || now <= waiting.heard {
            return None;
        }
        waiting.heard = now;
        let (part, whole) = now;
        Some(Reply::Shown { part, whole })
    }

    /// Passes from the light the scene had to that it has now, over
    /// `seconds`: bit by bit, or, where that can not be, by a fade from the
    /// `picture` shown last.
    fn relight(
        &mut self,
        st: &mut State,
        ctx: &egui::Context,
        from: Lit,
        picture: Option<wgpu::TextureView>,
        seconds: f64,
    ) {
        let Some(live) = st.live.as_mut() else { return };
        if seconds <= 0.0 {
            if std::mem::take(&mut self.relights) {
                self.transitions.end(Layer::Picture);
            }
            return live.end_glide();
        }
        if live.glide(st.doc.scene(), from, seconds as f32) {
            return;
        }
        let fade = Change::Dissolve {
            seconds,
            from: Box::new(Change::Old),
            to: Box::new(Change::New),
            pace: Default::default(),
        };
        let frame = Frame {
            ctx,
            gpu: live.gpu(),
            picture,
        };
        let changes = [(Layer::Picture, fade)].into();
        self.transitions.start(changes, &frame, self.drawn.as_ref(), true);
        self.relights = true;
    }

    /// Goes on from what waits for a click. A wait for the Timeline takes
    /// it to where the wait would have ended.
    fn go_on(&mut self, st: &mut State, reply: Reply) {
        let Some(waiting) = self.waiting.as_ref().filter(|w| !w.answered) else {
            return;
        };
        if let Interaction::Timeline { until } = &waiting.interaction {
            let to = match until {
                TimelineWait::End => self.view.end(),
                TimelineWait::Seconds(s) => Some(st.clock + (s - waiting.seconds).max(0.0) as f32),
                TimelineWait::Marker(name) => marker(st, name),
            };
            if let Some(to) = to {
                st.clock = st.clock.max(self.view.end().map_or(to, |end| to.min(end)));
            }
        }
        self.answer(reply);
    }

    /// Whether the game goes on by itself, as when it skips.
    fn advances(&self) -> bool {
        let Some(waiting) = self.waiting.as_ref().filter(|w| !w.answered) else {
            return false;
        };
        let there = |a: rk_script::Advance| self.screens.whole() || a.clicks && self.screens.still();
        let said = |a: rk_script::Advance| a.voice.is_none_or(|rest| self.quiet > rest);
        let after = |a: rk_script::Advance| there(a) && waiting.still >= a.seconds && said(a);
        waiting.advance.is_some_and(after)
    }

    /// Whether what the story waits for came by itself.
    fn over(&self, st: &State) -> bool {
        let Some(waiting) = self.waiting.as_ref().filter(|w| !w.answered) else {
            return false;
        };
        match &waiting.interaction {
            Interaction::Pause { seconds: Some(s) } => waiting.seconds >= *s,
            Interaction::Timeline { until } => match until {
                TimelineWait::Seconds(s) => waiting.seconds >= *s,
                TimelineWait::End => st.playback != Playback::Playing || self.view.rests(),
                TimelineWait::Marker(name) => {
                    marker(st, name).is_none_or(|at| st.clock >= at) || st.playback != Playback::Playing
                }
            },
            Interaction::With { .. } => waiting.seconds > 0.0 && !self.transitions.runs(Layer::All),
            _ => false,
        }
    }

    /// Gives back what was being edited. The story's process gets a moment
    /// to end, which the window waits for only with `wait`.
    fn finish(self, st: &mut State, wait: bool) {
        st.voices.story = None;
        st.story.plays_at(None);
        let same = self.view.shows_edited();
        let kept = self.kept;
        st.doc = kept.doc;
        st.saved = kept.saved;
        // Their files may have changed meanwhile.
        st.read_daytimes();
        st.clock = kept.clock;
        st.playback = match kept.playback {
            Playback::Playing => Playback::Paused,
            other => other,
        };
        st.loop_sequence = kept.loop_sequence;
        st.solo = kept.solo;
        st.folded = kept.folded;
        st.isolated = kept.isolated;
        st.anim.open = kept.open_card;
        st.focus_pending = None;
        st.audio.stop_all();
        st.audio.channels(|c| c.clear());
        if let Some(live) = st.live.as_mut() {
            live.end_glide();
            if !same {
                live.reset();
            }
            if let Some(camera) = kept.camera {
                live.restore_camera(camera);
            }
        }
        let stories = (self.story, self.loading);
        if wait {
            drop(stories);
        } else {
            std::thread::spawn(move || drop(stories));
        }
    }

    /// Starts the story again from a save. The one that plays goes on until
    /// that shows.
    fn load(&mut self, st: &mut State, file: &std::path::Path) {
        let edited = self.view.edited().unwrap_or(st.doc.scene());
        let mut command = player(st, edited, self.once);
        command.arg("--load").arg(file);
        match RemoteStory::start(command) {
            Ok(story) => self.replace(|game| &mut game.loading, Some(story)),
            Err(e) => not_loaded(st, &e.to_string()),
        }
    }

    /// Goes to the main menu, with a new story. What shows stays until that
    /// is there. Gives why it could not.
    fn main_menu(&mut self, st: &mut State) -> Result<(), String> {
        let edited = self.view.edited().unwrap_or(st.doc.scene());
        let mut command = player(st, edited, self.once);
        command.arg("--menu").arg("--again");
        let story = RemoteStory::start(command).map_err(|e| e.to_string())?;
        self.replace(|game| &mut game.loading, None);
        self.replace(|game| &mut game.story, story);
        self.places.anew();
        self.waiting.iter_mut().for_each(|w| w.answered = true);
        self.pictures.clear();
        self.menu_next = true;
        self.has_menu = true;
        Ok(())
    }

    /// Puts something new in the place of a story, which gets its time to
    /// end.
    fn replace<T: Send + 'static>(&mut self, place: impl Fn(&mut Game) -> &mut T, with: T) {
        let was = std::mem::replace(place(self), with);
        std::thread::spawn(move || drop(was));
    }

    /// The first thing the story of a loaded save shows, once it is there:
    /// that story plays from then on.
    fn loaded(&mut self, st: &mut State) -> Option<Message> {
        while let Some(message) = self.loading.as_ref()?.try_message() {
            match message {
                Message::Printed(line) => st.log.info(line),
                Message::Event(Event::Loaded { fallback }) => {
                    if fallback != rk_script::LoadFallback::Exact {
                        st.log
                            .warn("The story has changed since this save was made. It continues from the nearest point that still exists.");
                    }
                }
                Message::Event(Event::Interact { .. }) => {
                    let story = self.loading.take()?;
                    self.replace(|game| &mut game.story, story);
                    self.places.anew();
                    self.sound.settle(&mut st.audio);
                    self.waiting = None;
                    self.transitions.clear();
                    self.pictures.clear();
                    self.held = None;
                    st.playback = Playback::Playing;
                    return Some(message);
                }
                Message::Event(Event::Failed { error, .. }) => {
                    st.log.info(error.traceback);
                    not_loaded(st, &error.message);
                    self.replace(|game| &mut game.loading, None);
                }
                Message::Error(why) => {
                    not_loaded(st, &why);
                    self.replace(|game| &mut game.loading, None);
                }
                Message::Event(_) => {}
            }
        }
        None
    }

    /// Takes the pictures the saves want.
    fn take_pictures(&mut self, ui: &Ui, k: &Look, st: &mut State) {
        let (due, later) = std::mem::take(&mut self.pictures).into_iter().partition(|p| p.2);
        self.pictures = later;
        let due: Vec<(std::path::PathBuf, [u32; 2], bool)> = due;
        let background = if self.flat() { [0.0; 4] } else { [0.22, 0.22, 0.23, 1.0] };
        for (file, size, _) in due {
            let Some(live) = st.live.as_mut() else { return };
            let size = size.map(|s| s.clamp(16, 1920));
            // Whole at once, as the save screen may look for it already.
            let new = file.with_extension("png.new");
            let saved = live
                .picture(st.doc.scene(), size, background)
                .map(|pixels| match &self.look {
                    Some(look) => {
                        let gpu = live.gpu();
                        let scene = Some(crate::pictures::uploaded(gpu, &pixels, size));
                        let lay = &mut |node: &_, space| self.screens.piece(ui, k, node, space, 1.0);
                        let ctx = ui.ctx();
                        self.board.bytes(gpu, &look.pictures, Frame2d { ctx, scene, lay }, size)
                    }
                    None => pixels,
                })
                .and_then(|pixels| rk_render::save_png(&new, size[0], size[1], &pixels))
                .and_then(|()| Ok(std::fs::rename(&new, &file)?));
            if let Err(e) = saved {
                st.log
                    .warn(format!("The picture for a save could not be created: {e:#}"));
            }
        }
    }
}

fn not_loaded(st: &mut State, why: &str) {
    st.log.error(format!("The save could not be loaded: {why}"));
    st.say_wrong("The save could not be loaded");
}

/// The clock's time at a marker of the scene on show.
fn marker(st: &State, name: &str) -> Option<f32> {
    let sequence = &st.doc.scene().sequence;
    let marker = sequence.markers.iter().find(|m| m.name == name)?;
    Some(marker.frame as f32 / sequence.fps.max(1.0))
}

/// Whether the open project has a story to play.
pub fn has_story(st: &mut State, now: f64) -> bool {
    if st.project.is_none() {
        return false;
    }
    if let Some((root, at, has)) = &st.story_seen {
        if *root == st.project.root && (0.0..LOOK_AGAIN).contains(&(now - at)) {
            return *has;
        }
    }
    let has = rk_script::remote::has_story(&st.project.root);
    st.story_seen = Some((st.project.root.clone(), now, has));
    has
}

/// Reads the project's story, or tells what is wrong with it.
fn read(st: &mut State) -> Option<Script> {
    // It plays as it is written now.
    if !st.save_scripts(true) {
        return None;
    }
    let sources = match rk_script::remote::project_sources(&st.project.root) {
        Ok(sources) => sources,
        Err(e) => {
            fail(st, &format!("The story could not be read: {e}"));
            return None;
        }
    };
    if sources.is_empty() {
        st.say_wrong("The project has no story");
        return None;
    }
    let script = Script::load(sources, &rk_script::Registry::renkatsu());
    // The studio has looked at it before it opened this window.
    let python = rk_script::remote::python_files(&st.project.root);
    let readable = script.diagnostics.is_empty() && (st.own_window || st.story.unreadable(&script, &python).is_empty());
    if readable {
        st.story.stale = true;
        st.story.begins(&script, python);
        return Some(script);
    }
    // The first one shows; the Console lists them all.
    st.story.check(&st.project);
    let first = st.story.problems().find(|(_, d)| !d.warning);
    let first = first.map(|(rel, d)| (rel.to_owned(), d.line));
    match first {
        Some((rel, line)) if !st.own_window => {
            st.say_wrong("The story has errors");
            st.run(Command::ShowProblem(rel, line));
        }
        _ => fail(st, "The story has errors"),
    }
    None
}

/// The label that shows the open scene.
fn label_here(st: &State, script: &Script) -> Option<String> {
    let scene = crate::story::scene_name(&st.project.file.scene);
    script.label_showing(&scene).map(str::to_owned)
}

/// Says why the game does not play, and opens the Console, which tells
/// more.
pub fn fail(st: &mut State, why: &str) {
    st.log.error(why);
    st.say_wrong(why.lines().next().unwrap_or_default());
    st.console_asked |= !st.console_open;
}

/// An error in the scripts stopped the game: shows and explains it at its
/// line.
pub fn broke(st: &mut State, error: rk_script::PyFailure) {
    for line in error.traceback.lines().filter(|l| !l.trim().is_empty()) {
        st.log.info(line);
    }
    if !st.own_window {
        if let Some((rel, line)) = st.story.breaks(&error) {
            st.say_wrong("An error stopped the game");
            return st.run(Command::ShowProblem(rel, line));
        }
    }
    fail(st, &error.to_string());
    st.story.playing.failure = Some(error);
}

/// Plays the project's story, from its start or from another place. Asks first whether to trust a
/// project not played before, as its story runs Python.
pub fn start(st: &mut State, begin: Begin) {
    if st.project.is_none() || playing(st) || st.modal.is_some() {
        return;
    }
    let root = st.project.root.clone();
    let trusted = crate::player::trust_file()
        .ok_or_else(|| "no configuration folder is known".to_owned())
        .and_then(|file| TrustList::load(&file).map_err(|e| format!("{}: {e}", file.display())))
        .map(|list| list.check(&root).is_some());
    match trusted {
        Ok(true) => launch(st, begin, false),
        Ok(false) => st.modal = Some(crate::dialogs::Modal::Trust(begin)),
        Err(e) => fail(st, &format!("The list of trusted projects could not be read: {e}")),
    }
}

/// The user trusts the project: remembers it, and plays.
pub fn trust(st: &mut State, begin: Begin) {
    let root = st.project.root.clone();
    let file = crate::player::trust_file();
    let kept = file
        .ok_or_else(|| "no configuration folder is known".to_owned())
        .and_then(|file| TrustList::load(file).map_err(|e| e.to_string()))
        .and_then(|mut list| list.trust(&root).map(|_| ()).map_err(|e| e.to_string()));
    match kept {
        Ok(()) => launch(st, begin, false),
        Err(e) => fail(
            st,
            &format!("The project could not be added to the trusted projects: {e}"),
        ),
    }
}

/// Starts the game where the user plays it, in the viewport or in a window
/// of its own, for a project that is trusted, or with `once` for this run
/// alone.
pub fn launch(st: &mut State, begin: Begin, once: bool) {
    let Some(entry) = entry(st, &begin) else { return };
    if st.settings.game_window {
        crate::popup::open(st, entry, once, None);
    } else {
        launch_at(st, entry, once);
    }
    begun(st, begin);
}

/// Keeps where the game was started, to start it over.
fn begun(st: &mut State, begin: Begin) {
    if let Some(popup) = st.popup.as_mut() {
        popup.begin = begin;
    } else if let Some(game) = st.game.as_mut() {
        game.begin = begin;
    }
}

/// Where the game begins. None, and told why, for a story that can not
/// play or not from there.
fn entry(st: &mut State, begin: &Begin) -> Option<Entry> {
    let script = read(st)?;
    match begin {
        Begin::Start => Some(Entry::Start),
        Begin::Scene => {
            let label = label_here(st, &script);
            if label.is_none() {
                st.say_wrong("The story does not use this scene");
            }
            label.map(Entry::Label)
        }
        Begin::Line { file, line, text } => {
            let line = line_now(&script, file, *line, text);
            if script.statement_at(file, line).is_none() {
                st.say_wrong("There is no story at this line");
                return None;
            }
            Some(Entry::Line(file.clone(), line))
        }
    }
}

/// Where a line is after its script changed: the nearest with the same
/// text, or else the one with its number.
fn line_now(script: &Script, file: &str, line: u32, text: &str) -> u32 {
    let Some(file) = script.files.iter().find(|f| *f.name == *file) else {
        return line;
    };
    let same = file
        .source
        .lines()
        .zip(1..)
        .filter(|(l, _)| !text.trim().is_empty() && l.trim() == text.trim());
    let near = same.map(|(_, n)| n).min_by_key(|n: &u32| n.abs_diff(line));
    near.unwrap_or(line)
}

/// Starts the game in this window.
pub fn launch_at(st: &mut State, entry: Entry, once: bool) {
    let Some(script) = read(st) else { return };
    let mut command = player(st, st.doc.scene(), once);
    match &entry {
        Entry::Start => {
            command.arg("--menu");
        }
        Entry::MainMenu => {
            command.args(["--menu", "--again"]);
        }
        Entry::Label(label) => {
            command.arg("--from").arg(label);
        }
        Entry::Line(file, line) => {
            command.arg("--from-line").arg(format!("{file}:{line}"));
        }
        Entry::Save(file) => {
            command.arg("--load").arg(file);
        }
    }
    let from_start = !matches!(entry, Entry::Label(_) | Entry::Line(..));
    let story = match RemoteStory::start(command) {
        Ok(story) => story,
        Err(e) => {
            let program = crate::player::program();
            return fail(st, &format!("{} could not be started: {e}", program.display()));
        }
    };
    show_story(st, story, script.actor_tags(), from_start, once);
}

/// The command that runs the project's story, with `edited` the scene open
/// in the editor.
fn player(st: &State, edited: &Scene, once: bool) -> std::process::Command {
    let mut command = crate::player::host(&st.project.root);
    if once {
        command.arg("--trust-once");
    }
    if let Some(folder) = saves(st) {
        command.arg("--saves").arg(folder);
    }
    let open = crate::story::scene_name(&st.project.file.scene);
    let hotspots = rk_script::Hotspots::from([(open, crate::story::hotspots(edited))]);
    if let Ok(hotspots) = serde_json::to_string(&hotspots) {
        command.arg("--hotspots").arg(hotspots);
    }
    if st.own_window {
        command.arg("--window");
    }
    // Upright, as a phone is held.
    let [width, height] = st.settings.game_size;
    if height > width {
        command.arg("--small");
    }
    command
}

/// The folder of the player's saves.
fn saves(st: &State) -> Option<std::path::PathBuf> {
    let folder = crate::project::folder_name(&st.project.file.game.save_folder);
    let own = || Some(rk_core::data_dir()?.join("saves").join(folder));
    st.saves_in.clone().or_else(own)
}

/// Whether a game plays, in the viewport or in a window of its own.
pub fn playing(st: &State) -> bool {
    st.game.is_some() || st.popup.is_some()
}

/// Whether the game that plays is paused.
pub fn paused(st: &State) -> bool {
    st.game.as_ref().is_some_and(Game::paused) || st.popup.as_ref().is_some_and(|p| p.paused)
}

/// Does what the game gave a key, by its name. False if it gave it none.
pub fn press(st: &mut State, name: &str) -> bool {
    let Some(game) = st.game.as_mut() else { return false };
    let waiting = game.waiting.as_ref().filter(|w| !w.answered);
    let key = waiting.and_then(|w| w.ui.keys.iter().find(|k| k.key == name));
    let Some(action) = key.map(|k| k.action) else {
        return false;
    };
    game.answer(Reply::Act { action, value: None });
    true
}

/// Quits as the game's own Quit does, which may ask first. False when the
/// window is to close at once: the game asks already, or can not.
pub fn quit(st: &mut State) -> bool {
    let asks = |g: &Game| {
        let screens = g.waiting.as_ref().map(|w| &w.ui.screens);
        g.paused() || screens.is_some_and(|s| s.iter().any(|s| s.name == "confirm"))
    };
    !st.game.as_ref().is_some_and(asks) && press(st, "quit")
}

/// Whether the player wants the game to fill the screen, once it says.
pub fn fullscreen(st: &State) -> Option<bool> {
    st.game.as_ref()?.waiting.as_ref()?.ui.fullscreen
}

/// Puts what is edited aside and shows the game `story` runs.
fn show_story(st: &mut State, story: RemoteStory, actors: BTreeSet<String>, from_start: bool, once: bool) {
    let scene = st.doc.scene().clone();
    let mut doc = Document::new(scene.clone());
    doc.times = st.doc.times.clone();
    for category in crate::daytimes::Category::ALL {
        doc.times.pick(category, None);
    }
    let kept = Kept {
        doc: std::mem::replace(&mut st.doc, doc),
        saved: st.saved.clone(),
        playback: st.playback,
        clock: st.clock,
        loop_sequence: st.loop_sequence,
        solo: st.solo.take(),
        folded: st.folded.clone(),
        isolated: std::mem::take(&mut st.isolated),
        open_card: st.anim.open.take(),
        camera: st.live.as_ref().map(|live| live.cam.clone()),
    };
    st.show_viewport = true;
    st.renaming = None;
    st.content_renaming = None;
    st.pair_pick = None;
    st.audio.stop_all();
    let first = Some(st.project.file.game.start_scene.clone())
        .filter(|rel| from_start && !rel.is_empty() && st.project.root.join(rel).is_file());
    let view = StoryView::playing(st, st.project.file.scene.clone(), scene).starts_in(first);
    st.game = Some(Game {
        kept,
        story,
        loading: None,
        volumes: Default::default(),
        sound: StorySound::new(st.project.root.clone()),
        hears: false,
        speaker: None,
        quiet: f64::INFINITY,
        menu_next: false,
        leaves: false,
        pictures: Vec::new(),
        view,
        actors,
        begin: Begin::Start,
        has_menu: from_start,
        once,
        waiting: None,
        screens: Screens::new(st.project.root.clone()),
        transitions: Transitions::new(st.project.root.clone()),
        daytime: Default::default(),
        relights: false,
        look: None,
        board: Board::new(st.project.root.clone()),
        drawn: None,
        last: None,
        paused: None,
        held: None,
        building: true,
        menu: false,
        told: BTreeSet::new(),
        places: MovePlaces::default(),
    });
}

/// Moves the game that plays in the viewport to a window of its own, where
/// it goes on from the same place.
fn pop_out(st: &mut State) {
    if paused(st) {
        pause(st);
    }
    let Some(game) = st.game.as_mut() else { return };
    let Some(waiting) = &game.waiting else { return };
    // The main menu has nothing to save.
    if waiting.ui.main_menu {
        return leave(st, Entry::MainMenu);
    }
    if !std::mem::replace(&mut game.leaves, true) {
        game.story.reply(&Reply::Save);
    }
}

/// Goes on in a window, at the size the game has in the viewport.
fn leave(st: &mut State, entry: Entry) {
    let Some(game) = st.game.take() else { return };
    let (begin, once) = (game.begin.clone(), game.once);
    game.finish(st, false);
    let size = Some(st.settings.game_size).filter(|s| *s != FILL);
    crate::popup::open(st, entry, once, size);
    begun(st, begin);
}

/// Stops the game and goes back to what was being edited.
pub fn stop(st: &mut State, wait: bool) {
    crate::popup::close(st, wait);
    if let Some(game) = st.game.take() {
        game.finish(st, wait);
    }
}

/// Starts the game over from where it was started, with the story as its
/// files are now.
fn restart(st: &mut State) {
    if let Some(popup) = &st.popup {
        let (begin, once, size) = (popup.begin.clone(), popup.once, popup.size);
        crate::popup::close(st, true);
        if let Some(entry) = entry(st, &begin) {
            crate::popup::open(st, entry, once, size);
            begun(st, begin);
        }
        return;
    }
    let Some(game) = st.game.take() else { return };
    let (begin, once) = (game.begin.clone(), game.once);
    game.finish(st, false);
    if let Some(entry) = entry(st, &begin) {
        launch_at(st, entry, once);
        begun(st, begin);
    }
}

/// Holds the game's time, or lets it go on.
pub fn pause(st: &mut State) {
    if let Some(popup) = st.popup.as_mut() {
        return popup.pause();
    }
    let Some(game) = st.game.as_mut() else { return };
    match game.paused.take() {
        Some(playback) => st.playback = playback,
        None => {
            game.paused = Some(st.playback);
            st.playback = Playback::Paused;
        }
    }
}

/// Moves the game on by a frame: shows what the story sent, and answers
/// what was only waited for.
pub fn frame(ctx: &egui::Context, st: &mut State) {
    let Some(mut game) = st.game.take() else { return };
    game.menu = egui::Popup::is_any_open(ctx);
    st.audio.channels(|c| c.hold(game.paused()));
    let silent = !st.settings.game_sound;
    for wrong in game
        .sound
        .tick(&mut st.audio, &game.volumes, silent, !game.building && !game.paused())
    {
        st.log.warn(wrong);
    }
    if game.paused() {
        st.game = Some(game);
        return;
    }
    game.listen(st, ctx.input(|i| i.stable_dt).min(0.1) as f64);
    ctx.request_repaint();
    if !game.building {
        let dt = ctx.input(|i| i.stable_dt).min(0.1) as f64;
        let still = game.screens.still();
        // The game menu holds the game.
        if let Some(waiting) = game.waiting.as_mut().filter(|w| !w.ui.menu) {
            waiting.seconds += dt;
            waiting.still += if still { dt } else { 0.0 };
            game.moves();
            if let Some(reply) = game.unheard() {
                game.answer(reply);
            } else if game.over(st) {
                game.answer(Reply::Advance);
            } else if game.advances() {
                match game.screens.hurry() {
                    true => game.waiting.iter_mut().for_each(|w| w.still = 0.0),
                    false => game.go_on(st, Reply::Advance),
                }
            }
        }
    }
    let mut first = game.loaded(st);
    while let Some(message) = first.take().or_else(|| game.story.try_message()) {
        match message {
            Message::Printed(line) => st.log.info(line),
            Message::Event(Event::Interact {
                commands,
                interaction,
                stage,
                ui,
                again,
                advance,
                place,
                mut changes,
                follows,
                ..
            }) => {
                st.story.plays_at(place.map(|p| *p).filter(|_| !ui.main_menu));
                if let Some(playback) = game.held.take() {
                    st.playback = playback;
                }
                if std::mem::take(&mut game.menu_next) {
                    game.waiting = None;
                    st.playback = Playback::Playing;
                }
                // It starts from what the window shows, before that changes.
                let opens = ui.menu && game.waiting.as_ref().is_some_and(|w| !w.ui.menu);
                if opens {
                    game.transitions.clear();
                } else if !again {
                    game.transitions.next();
                }
                if let Some(last) = game.last.take().filter(|_| changes.is_empty()) {
                    changes.insert(Layer::All, *last);
                }
                let picture = game.board.shown().or_else(|| st.live.as_ref()?.shown());
                let pictured = changes.keys().any(|layer| *layer != Layer::Screens);
                if pictured {
                    game.relights = false;
                }
                if let Some(live) = st.live.as_ref() {
                    let frame = Frame {
                        ctx,
                        gpu: live.gpu(),
                        picture: picture.clone(),
                    };
                    game.transitions.start(changes, &frame, game.drawn.as_ref(), again);
                }
                let lit = st.live.as_ref().map(|live| live.lit(st.doc.scene()));
                game.volumes = ui.volumes.clone();
                game.speaker = stage.sound.speaker.clone();
                // A sound that can not play is told to the story as well.
                game.hears |= commands.iter().any(|c| matches!(c, rk_script::Command::Sound(_)));
                game.pictures.iter_mut().for_each(|p| p.2 = true);
                // The main menu shows the scene as it is saved, characters
                // too.
                let none = BTreeSet::new();
                let actors = if ui.main_menu { &none } else { &game.actors };
                let shown = game.view.apply(st, &stage, actors, &commands);
                let over = [&stage.daytime_over, &stage.weather, &stage.event].map(Clone::clone);
                let daytime = (stage.daytime.clone(), over);
                let usual = f64::from(st.project.file.game.daytime_fade);
                let moved = std::mem::replace(&mut game.daytime, daytime.clone()) != daytime;
                let over = match shown.changed || game.waiting.is_none() {
                    // Nobody has seen another light yet.
                    true => Some(0.0),
                    false => crate::story::fade(&commands, moved, usual),
                };
                let background = Background {
                    sound: game.view.background.clone(),
                    paused: false,
                };
                game.sound.set_background(background, over.unwrap_or(0.0));
                game.sound.apply(&mut st.audio, &commands, &stage.sound);
                if let (Some(over), Some(lit)) = (over, lit) {
                    game.relight(st, ctx, lit, picture, if pictured { 0.0 } else { over });
                }
                game.building |= shown.changed;
                for warning in shown.warnings {
                    if game.told.insert(warning.clone()) {
                        st.log.warn(warning);
                    }
                }
                // The first scene shows once the story has begun.
                if game.waiting.is_none() {
                    game.building = true;
                }
                if !again {
                    game.screens.begin();
                }
                if ui.menu {
                    game.held = Some(st.playback);
                    st.playback = Playback::Paused;
                }
                let before = game.waiting.as_ref().filter(|_| again);
                let (seconds, still, heard) = before.map_or((0.0, 0.0, (0, false)), |w| (w.seconds, w.still, w.heard));
                game.takes(stage.pictures, seconds);
                game.waiting = Some(Waiting {
                    interaction,
                    ui,
                    seconds,
                    advance: advance.map(|a| *a),
                    still,
                    follows,
                    heard,
                    answered: false,
                });
                game.places.shows(&mut game.screens);
            }
            Message::Event(Event::Saved(saved)) if game.leaves => match saved {
                Ok(save) => {
                    st.game = Some(game);
                    // The window keeps a copy of its own.
                    let file = std::env::temp_dir().join(format!("renkatsu-game-{}.rksave", std::process::id()));
                    match std::fs::write(&file, save) {
                        Ok(()) => leave(st, Entry::Save(file.clone())),
                        Err(e) => fail(st, &format!("The game could not move to a window: {e}")),
                    }
                    let _ = std::fs::remove_file(&file);
                    return;
                }
                Err(e) => {
                    game.leaves = false;
                    st.log.error(format!("The game could not move to a window: {e}"));
                    st.say_wrong("The game could not move to a window");
                }
            },
            Message::Event(Event::Frame(pictures)) => {
                let at = game.look.as_ref().and_then(|l| l.asked);
                if let Some(at) = at {
                    game.takes(pictures, at);
                }
            }
            Message::Event(Event::Picture { file, size }) => game.pictures.push((file, size, false)),
            Message::Event(Event::Load { file }) => game.load(st, &file),
            Message::Event(Event::Ended { how, change, .. }) => {
                // A story that shows nothing would start over for ever.
                let menu = how == Ending::MainMenu || how == Ending::Over && game.has_menu && !game.menu_next;
                if menu {
                    match game.main_menu(st) {
                        Ok(()) => {
                            game.last = change;
                            continue;
                        }
                        Err(e) => st.log.error(format!("The main menu could not be opened: {e}")),
                    }
                }
                game.finish(st, false);
                if how != Ending::Quit {
                    st.say("The story has ended");
                }
                return;
            }
            Message::Event(Event::Failed { error, .. }) => {
                game.finish(st, false);
                broke(st, error);
                return;
            }
            Message::Error(why) => {
                game.finish(st, false);
                fail(st, &why);
                return;
            }
            Message::Event(_) => {}
        }
    }
    st.game = Some(game);
}

fn pressed(ctx: &egui::Context, st: &State, action: Action) -> bool {
    let chords = st.keys.chords(action);
    ctx.input_mut(|i| chords.iter().any(|c| i.consume_key(c.modifiers(), c.key)))
}

/// The keys while the game plays: all are the game's but the one that
/// stops it, and those of a script that is written meanwhile.
pub fn keys(ctx: &egui::Context, st: &mut State) {
    if pressed(ctx, st, Action::StopGame) {
        return stop(st, false);
    }
    if !ctx.text_edit_focused() && places::keys(ctx, st) {
        return;
    }
    if st.focus != crate::panels::Panel::Story || !ctx.text_edit_focused() {
        return;
    }
    if pressed(ctx, st, Action::Save) {
        st.run(Command::SaveScript);
    } else if pressed(ctx, st, Action::PlayGameLine) {
        if let Some(begin) = st.story.begin_here() {
            stop(st, false);
            start(st, begin);
        }
    }
}

/// How wide the game's controls are while none plays.
pub const BAR: f32 = 69.0;

/// The game's own controls, right of the scene's in the top bar: Play
/// with a small controller, which pauses while the game plays, then stop
/// and start over, and an arrow for where to start. `from` is the middle
/// of the divider before them; gives where the one after them is.
pub fn bar(ui: &mut Ui, k: &Look, st: &mut State, from: Pos2) -> f32 {
    let t = &k.t;
    let y = from.y.round();
    let first = Pos2::new((from.x + 26.0).round(), y);
    let cell = Vec2::new(30.0, k.d.row + 2.0);
    let button = |ui: &Ui, x: f32, width: f32, id: &str, tip: String| {
        let rect = Rect::from_center_size(Pos2::new(x, y), Vec2::new(width, cell.y));
        let resp = ui
            .interact(rect, ui.id().with(("game", id)), Sense::click())
            .on_hover_text(tip);
        if resp.hovered() {
            ui.painter().rect_filled(rect, k.radius(), t.hover);
        }
        resp
    };
    let (playing, paused) = (playing(st), paused(st));
    let tip = match (playing, paused) {
        (false, _) => st.keys.tip("Play game", Action::PlayGame),
        (true, false) => "Pause game".to_owned(),
        (true, true) => "Resume game".to_owned(),
    };
    let resp = button(ui, first.x, cell.x, "play", tip);
    let p = ui.painter().clone();
    if playing && !paused {
        play_shape(&p, first, Press::Pause, 1.0, t.text_bright);
    } else {
        play_shape(&p, first, Press::Play, 1.0, t.play);
    }
    // The controller sits at the symbol's foot, cut out of it.
    let mark = first + Vec2::new(10.0, 6.5);
    let under = if resp.hovered() { t.hover } else { t.well };
    p.circle_filled(mark, 7.0, under);
    glyph(&p, k, mark, icon::GAME_CONTROLLER, 13.0, t.text_bright);
    if resp.clicked() {
        match playing {
            true => pause(st),
            false => start(st, Begin::Start),
        }
    }
    let mut x = first.x;
    if playing {
        let resp = button(ui, x + 38.0, cell.x, "stop", st.keys.tip("Stop game", Action::StopGame));
        play_shape(&p, Pos2::new(x + 38.0, y), Press::Stop, 1.0, t.stop);
        if resp.clicked() {
            stop(st, false);
            return x + 66.0 + BAR - 26.0;
        }
        let resp = button(ui, x + 70.0, cell.x, "restart", "Restart game".to_owned());
        glyph(&p, k, Pos2::new(x + 70.0, y), icon::ARROW_CLOCKWISE, 17.0, t.text);
        if resp.clicked() {
            restart(st);
            return x + 66.0 + BAR - 26.0;
        }
        x += 66.0;
    }
    let arrow = button(ui, x + 28.0, 18.0, "from", "Play from".to_owned());
    glyph(
        &p,
        k,
        arrow.rect.center() + Vec2::new(0.0, 1.0),
        icon::CARET_DOWN,
        10.0,
        t.text_dim,
    );
    let end = arrow.rect.right() + 6.0;
    hair_v(&p, end, y - 9.0, y + 9.0, t.border);
    let mut from = None;
    egui::Popup::menu(&arrow).show(|ui| {
        ui.set_min_width(210.0);
        // While the game plays these keys are its own.
        let key = |action| if playing { String::new() } else { st.keys.text(action) };
        if widgets::menu_item(ui, k, icon::PLAY, "From start", &key(Action::PlayGame), true) {
            from = Some(Begin::Start);
        }
        if widgets::menu_item(
            ui,
            k,
            icon::FILM_SLATE,
            "From this scene",
            &key(Action::PlayGameHere),
            true,
        ) {
            from = Some(Begin::Scene);
        }
        let line = st.story.begin_here();
        if widgets::menu_item(
            ui,
            k,
            icon::CURSOR_TEXT,
            "From this line",
            &key(Action::PlayGameLine),
            line.is_some(),
        ) {
            from = line;
        }
        ui.separator();
        for (window, text) in [(false, "In the viewport"), (true, "In a window")] {
            if widgets::check_item(ui, k, st.settings.game_window == window, text, "").clicked() {
                st.settings.game_window = window;
                st.settings_changed = true;
            }
        }
    });
    if let Some(begin) = from {
        stop(st, false);
        start(st, begin);
    }
    end
}

/// The largest rectangle of a size's shape in the middle of `full`.
pub fn fit(full: Rect, size: [u32; 2]) -> Rect {
    if size.contains(&0) {
        return full;
    }
    let size = Vec2::new(size[0] as f32, size[1] as f32);
    let scale = (full.width() / size.x).min(full.height() / size.y);
    Rect::from_center_size(full.center(), size * scale)
}

fn size_text(size: [u32; 2]) -> String {
    match size {
        FILL => "Fill".to_owned(),
        [w, h] => format!("{w} \u{d7} {h}"),
    }
}

/// The game's size, its turn and its sound, at the right of the
/// viewport's header row, and the scene on show at the left.
fn header(ui: &mut Ui, k: &Look, st: &mut State, bar: Rect) {
    // The row is above the panel's own space.
    let ui = &mut ui.new_child(egui::UiBuilder::new().max_rect(bar));
    ui.set_clip_rect(bar);
    let inner = bar.shrink2(Vec2::new(8.0, 0.0));
    let mut right = ui.new_child(
        egui::UiBuilder::new()
            .max_rect(inner)
            .layout(egui::Layout::right_to_left(egui::Align::Center)),
    );
    right.spacing_mut().item_spacing.x = 2.0;
    let sound = st.settings.game_sound;
    let (symbol, tip) = match sound {
        true => (icon::SPEAKER_HIGH, "Mute"),
        false => (icon::SPEAKER_SLASH, "Unmute"),
    };
    if icon_button(&mut right, k, symbol, false).on_hover_text(tip).clicked() {
        st.settings.game_sound = !sound;
        st.settings_changed = true;
    }
    bar_divider(&mut right, k);
    if icon_button(&mut right, k, icon::ARROW_SQUARE_OUT, false)
        .on_hover_text("Move to a window")
        .clicked()
    {
        return pop_out(st);
    }
    let size = st.settings.game_size;
    let turned = [size[1], size[0]];
    if icon_button(&mut right, k, icon::DEVICE_ROTATE, false)
        .on_hover_text("Rotate")
        .clicked()
    {
        st.settings.game_size = turned;
        st.settings_changed = true;
    }
    let resp = flat_button(&mut right, k, Some(icon::MONITOR), &size_text(size), true, false);
    let menu = egui::Popup::menu(&resp).close_behavior(egui::PopupCloseBehavior::CloseOnClickOutside);
    menu.show(|ui| {
        ui.set_min_width(210.0);
        let mut chosen = None;
        if widgets::check_item(ui, k, size == FILL, "Fill the viewport", "").clicked() {
            chosen = Some(FILL);
        }
        ui.separator();
        for (preset, note) in SIZES {
            let on = size == preset || turned == preset;
            if widgets::check_item(ui, k, on, &size_text(preset), note).clicked() {
                chosen = Some(preset);
            }
        }
        if let Some(chosen) = chosen {
            st.settings.game_size = chosen;
            st.settings_changed = true;
            ui.close();
        }
        ui.separator();
        ui.horizontal(|ui| {
            ui.spacing_mut().item_spacing.x = 6.0;
            ui.add_space(8.0);
            ui.label("Custom");
            let mut custom = st.settings.game_custom;
            let mut changed = false;
            for (i, side) in custom.iter_mut().enumerate() {
                if i == 1 {
                    ui.label("\u{d7}");
                }
                changed |= ui.add(egui::DragValue::new(side).range(240..=7680)).changed();
            }
            if changed {
                st.settings.game_custom = custom;
                st.settings.game_size = custom;
                st.settings_changed = true;
            }
        });
    });
    if let Some(game) = &mut st.game {
        places::button(&mut right, k, game);
    }
    let name = match st.game.as_ref().map(|g| g.view.shown()) {
        Some(rel) if !rel.is_empty() => crate::project::Project::scene_name(rel).to_owned(),
        _ => String::new(),
    };
    let p = ui.painter();
    let at = Pos2::new(inner.left() + 14.0, inner.center().y);
    glyph(p, k, at, crate::kinds::Kind::Scene.glyph(), 15.0, k.t.text_dim);
    widgets::label(p, k, at + Vec2::new(14.0, 0.0), &name, k.t.text);
}

/// The game in the place of the viewport: its picture at the size chosen,
/// and what the story says over it.
pub fn show(ui: &mut Ui, k: &Look, st: &mut State, bar: Option<Rect>) {
    let mut full = ui.available_rect_before_wrap();
    let bar = bar.unwrap_or_else(|| {
        // No header row to use: one of its own above the picture.
        let bar = Rect::from_min_size(full.min, Vec2::new(full.width(), k.d.tab_height));
        full.min.y = bar.bottom();
        bar
    });
    header(ui, k, st, bar);
    let size = st.settings.game_size;
    picture(ui, k, st, full, fit(full.shrink(2.0), size));
    ui.painter()
        .rect_stroke(full, 0.0, Stroke::new(2.0, k.t.accent), StrokeKind::Inside);
}

/// The game over a whole window.
pub fn fill(ui: &mut Ui, k: &Look, st: &mut State) {
    let full = ui.available_rect_before_wrap();
    picture(ui, k, st, full, full);
}

/// The scene in `screen`, which is in `full`, with the game's screens over
/// it.
fn picture(ui: &mut Ui, k: &Look, st: &mut State, full: Rect, screen: Rect) {
    ui.painter().rect_filled(full, 0.0, Color32::BLACK);
    let ppp = ui.ctx().pixels_per_point();
    let area = ui.interact(full, ui.id().with("game screen"), Sense::CLICK | Sense::DRAG);
    if let Some(live) = st.live.as_mut() {
        live.smooth_edges = st.settings.smooth_edges;
        let outlines = st.game.as_ref().map(|g| g.outlines(st.doc.scene(), screen, ppp));
        live.outlines = outlines.unwrap_or_default();
    }
    let paused = st.game.as_ref().is_none_or(Game::paused);
    let dt = if paused {
        0.0
    } else {
        ui.input(|i| i.stable_dt).min(0.1)
    };
    if let Some(live) = st.live.as_mut() {
        live.pass(dt);
    }
    crate::viewport::live_picture(ui, st, screen);
    if let Some(mut game) = st.game.take() {
        if game.building && game.waiting.is_some() {
            let mods = st.project.mods_dir();
            // A scripted run opens it only for what needs it.
            let content = st.scripted || st.games.ready(&mods).is_some() || st.content_failed();
            game.building = !content || st.live.as_ref().is_some_and(|live| live.arriving());
        }
        // A map in its new light, too, is faded to once it is there.
        let waits = game.building || st.live.as_ref().is_some_and(|live| live.map_arrives());
        game.transitions.tick(dt as f64, waits);
        if game.building && game.transitions.holds() {
            hold(ui, k, st, &mut game, screen);
        } else if game.building {
            let p = ui.painter();
            p.rect_filled(screen, 0.0, Color32::BLACK);
            p.text(
                screen.center(),
                Align2::CENTER_CENTER,
                "Loading",
                k.font(),
                k.t.text_dim,
            );
        } else {
            game.take_pictures(ui, k, st);
            let mut screen = ui.new_child(egui::UiBuilder::new().max_rect(screen));
            screen.set_clip_rect(screen.max_rect());
            play(&mut screen, k, st, &mut game, &area);
        }
        st.game = Some(game);
    }
}

/// How wide the outline of what is pointed at is, in pixels of the game's
/// own screen.
const OUTLINE: f32 = 5.5;
const EDGE: f32 = 3.0;

/// Seconds the old picture waits for the new scene before the game says
/// that it loads.
const PATIENT: f64 = 1.0;

/// Shows a picture a transition made.
fn lay(ui: &Ui, (id, rect): (egui::TextureId, Rect)) {
    let all = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0));
    ui.painter().image(id, rect, all, Color32::WHITE);
}

/// A transition as far as it goes without the scene that is being built.
fn hold(ui: &Ui, k: &Look, st: &State, game: &mut Game, screen: Rect) {
    let Some(live) = &st.live else { return };
    let frame = Frame {
        ctx: ui.ctx(),
        gpu: live.gpu(),
        picture: None,
    };
    let unit = game.screens.painted.unit;
    let pictures = game.transitions.draw(&frame, screen, unit, None);
    pictures.into_iter().for_each(|p| lay(ui, p));
    if let Some(drawn) = game.drawn.as_ref().filter(|_| !game.transitions.runs(Layer::All)) {
        for shape in drawn.screens.iter().flat_map(|(_, shapes)| shapes) {
            ui.painter().with_clip_rect(shape.clip_rect).add(shape.shape.clone());
        }
    }
    let shows = ((game.transitions.waited() - PATIENT) / 0.25).clamp(0.0, 1.0) as f32;
    if shows > 0.0 {
        let p = ui.painter();
        let text = p.layout_no_wrap("Loading".to_owned(), k.font(), Color32::WHITE.gamma_multiply(shows));
        let around = Rect::from_center_size(screen.center(), text.size() + Vec2::new(28.0, 14.0));
        p.rect_filled(
            around,
            around.height() / 2.0,
            Color32::from_black_alpha((170.0 * shows) as u8),
        );
        p.galley(around.center() - text.size() / 2.0, text, Color32::WHITE);
    }
}

/// The game's screens over the picture, and the player's answers. Clicks
/// and keys count unless the game is paused.
fn play(ui: &mut Ui, k: &Look, st: &mut State, game: &mut Game, area: &egui::Response) {
    let Some(waiting) = &game.waiting else { return };
    let hears = match waiting.answered {
        _ if game.paused.is_some() || game.menu || st.modal.is_some() => Hears::No,
        // What is typed into a script or a search is not for the game.
        _ if ui.ctx().text_edit_focused() => Hears::Away,
        true => Hears::Soon,
        false => Hears::Yes,
    };
    let outlined = game.screens.outlined.clone();
    // The 2D pictures and the 3D view, as one. A transition shows them
    // itself.
    let mut board = None;
    if let (Some(look), Some(live)) = (&game.look, st.live.as_ref()) {
        let (rect, size) = crate::pictures::whole_pixels(ui.ctx(), ui.max_rect());
        let unit = crate::pictures::unit(size, &look.pictures);
        let screens = &mut game.screens;
        let frame = Frame2d {
            ctx: ui.ctx(),
            scene: live.shown(),
            lay: &mut |node, space| screens.piece(ui, k, node, space, unit),
        };
        let faded = |[r, g, b, a]: [u8; 4]| [r, g, b, 255].map(|c| f32::from(c) * f32::from(a) / (255.0 * 255.0));
        let pictured = outlined.iter().filter_map(|o| match &o.thing {
            Thing::Tag(tag) => Some(crate::pictures::Outline {
                tag: tag.clone(),
                color: faded(o.line),
                edge: faded(o.edge),
                fill: faded(o.fill),
                width: OUTLINE,
                edge_width: EDGE,
            }),
            _ => None,
        });
        game.board.outlines = pictured.collect();
        let view = game.board.draw(live.gpu(), &look.pictures, frame, size);
        if !game.transitions.active() {
            lay(ui, (game.board.show(live.gpu(), &view), rect));
        }
        board = Some(view);
    } else {
        game.board.forget();
    }
    let things = waiting.ui.things();
    game.screens.spots = if things.is_empty() {
        Spots::default()
    } else {
        let sight = Sight {
            live: st.live.as_ref(),
            scene: st.doc.scene(),
            board: game.look.is_some().then_some(&game.board),
            screen: ui.max_rect(),
            unit: crate::screens::unit(&waiting.ui, ui.max_rect()),
            pixels_per_point: ui.ctx().pixels_per_point(),
        };
        let over = area.contains_pointer().then(|| ui.input(|i| i.pointer.latest_pos()));
        sight.find(&things, over.flatten())
    };
    let map = waiting.ui.map;
    let hears = if map && game.places.on { Hears::No } else { hears };
    let answer = game.screens.show(ui, k, &waiting.ui, ui.max_rect(), area, hears);
    let painted = &mut game.screens.painted;
    if let Some(live) = st.live.as_ref().filter(|_| game.transitions.active()) {
        let frame = Frame {
            ctx: ui.ctx(),
            gpu: live.gpu(),
            picture: board.or_else(|| live.shown()),
        };
        let shapes = painted.screens.iter().flat_map(|(_, shapes)| shapes.iter().cloned());
        let whole = [Layer::All, Layer::Screens].iter().any(|l| game.transitions.runs(*l));
        let pictures = game
            .transitions
            .draw(&frame, ui.max_rect(), painted.unit, Some(shapes.collect()));
        painted.take_back(ui.ctx());
        pictures.into_iter().for_each(|p| lay(ui, p));
        if !whole {
            // They lie over the scene's picture as they are.
            for shape in painted.screens.iter().flat_map(|(_, shapes)| shapes) {
                ui.painter().with_clip_rect(shape.clip_rect).add(shape.shape.clone());
            }
        }
    }
    game.drawn = Some(Drawn {
        rect: ui.max_rect(),
        screens: std::mem::take(&mut painted.screens),
        menu: waiting.ui.menu,
    });
    for warning in game
        .screens
        .warnings
        .drain(..)
        .chain(game.transitions.warnings.drain(..))
        .chain(game.board.warnings.drain(..))
    {
        st.log.warn(warning);
    }
    if map {
        places::show(ui, k, st, game, area);
    }
    let Some(waiting) = &game.waiting else { return };
    match (answer, &waiting.interaction) {
        (Some(Answer::Act(action, value)), _) => game.answer(Reply::Act { action, value }),
        // These wait for a button.
        (Some(Answer::GoOn), Interaction::Menu { .. } | Interaction::Screen { .. }) | (None, _) => {}
        (Some(Answer::GoOn), _) if waiting.ui.menu => {}
        // The rest of the line first.
        (Some(Answer::GoOn), _) => {
            if !game.screens.hurry() {
                game.go_on(st, Reply::Continue);
            }
        }
    }
}

/// A game played with no one there, as `--game-shots` asks: it presses the
/// keys a player would, and saves a picture of the window at each thing the
/// story waits for, and of the editor once the game is over.
pub struct Run {
    dir: std::path::PathBuf,
    begin: Begin,
    started: bool,
    /// Frames since the last picture or answer.
    frames: u32,
    /// The input to give next, the last first, one a frame.
    next: Vec<egui::Event>,
    /// What to do in place of the answers, one after each picture.
    clicks: Vec<(Pos2, Hand)>,
    asked: bool,
    count: u32,
    over: bool,
}

/// What a scripted player's pointer does at a point: `--click X,Y` clicks,
/// `rX,Y` only goes there, `cX,Y` presses, and `dX,Y` goes there and lets go.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Hand {
    Click,
    Rest,
    Press,
    LetGo,
}

impl Hand {
    pub(crate) fn of(click: &crate::Click) -> (Pos2, Hand) {
        let hand = match click {
            c if c.right => Hand::Rest,
            c if c.ctrl => Hand::Press,
            c if c.double => Hand::LetGo,
            _ => Hand::Click,
        };
        (click.at, hand)
    }
}

/// Frames a changed picture gets to settle before it is taken.
const SETTLE: u32 = 30;

impl Run {
    pub fn new(dir: std::path::PathBuf, begin: Begin, mut clicks: Vec<(Pos2, Hand)>) -> std::io::Result<Run> {
        clicks.reverse();
        std::fs::create_dir_all(&dir)?;
        Ok(Run {
            dir,
            begin,
            started: false,
            frames: 0,
            next: Vec::new(),
            clicks,
            asked: false,
            count: 0,
            over: false,
        })
    }

    /// For a game that was started.
    pub fn playing(dir: std::path::PathBuf, clicks: Vec<(Pos2, Hand)>) -> std::io::Result<Run> {
        let mut run = Run::new(dir, Begin::Start, clicks)?;
        run.started = true;
        Ok(run)
    }

    /// Puts the next key or click among the window's input, in place of what the
    /// real keyboard and mouse say.
    pub fn input(&mut self, input: &mut egui::RawInput) {
        input.events.retain(|e| matches!(e, egui::Event::Screenshot { .. }));
        input.events.extend(self.next.pop());
    }

    /// Moves the run on by a frame. True once it is over.
    pub fn frame(&mut self, st: &mut State, ctx: &egui::Context) -> bool {
        ctx.request_repaint();
        if !std::mem::replace(&mut self.started, true) {
            // Not among the player's own.
            st.saves_in = Some(self.dir.join("saves"));
            if let Begin::Line { file, .. } = &self.begin {
                st.run(Command::OpenScript(file.clone()));
            }
            launch(st, self.begin.clone(), true);
            return false;
        }
        let shot = ctx.input(|i| {
            i.raw.events.iter().find_map(|e| match e {
                egui::Event::Screenshot { image, .. } => Some(image.clone()),
                _ => None,
            })
        });
        if let Some(image) = shot {
            self.asked = false;
            self.frames = 0;
            self.count += 1;
            let path = self.dir.join(format!("{:03}.png", self.count));
            if let Err(e) = crate::save_png(&path, &image) {
                eprintln!("could not save {}: {e:#}", path.display());
            }
            let waiting = st.game.as_ref().and_then(|g| g.waiting.as_ref());
            println!("{:03} {:?}", self.count, waiting.map(|w| &w.interaction));
            if self.over {
                println!("unsaved changes: {}", st.dirty());
                st.log.lines.iter().for_each(|l| println!("log: {}", l.2));
                return true;
            }
            let modifiers = Default::default();
            if let Some((pos, hand)) = self.clicks.pop() {
                let button = |pressed| egui::Event::PointerButton {
                    pos,
                    button: egui::PointerButton::Primary,
                    pressed,
                    modifiers,
                };
                let there = egui::Event::PointerMoved(pos);
                // The first place a pointer is at is no move to egui.
                let beside = egui::Event::PointerMoved(pos + egui::Vec2::splat(1.0));
                self.next = match hand {
                    Hand::Click => vec![button(false), button(true), there],
                    Hand::Rest => vec![there, beside],
                    Hand::Press => vec![button(true), there],
                    Hand::LetGo => vec![button(false), there],
                };
                return false;
            }
            // The last first.
            let keys: &[Key] = match waiting.map(|w| &w.interaction) {
                Some(Interaction::Menu { .. }) => &[Key::Num1],
                Some(Interaction::Screen { .. }) => &[Key::Enter, Key::ArrowDown],
                _ => &[Key::Space],
            };
            let press = |key, pressed| egui::Event::Key {
                key,
                physical_key: None,
                pressed,
                repeat: false,
                modifiers,
            };
            self.next = keys.iter().flat_map(|k| [press(*k, false), press(*k, true)]).collect();
            return false;
        }
        self.over = !playing(st);
        let ready = match &st.game {
            Some(game) => !game.building && game.screens.still() && game.waiting.as_ref().is_some_and(|w| !w.answered),
            None => !st.live.as_ref().is_some_and(|live| live.building()),
        };
        self.frames = if ready { self.frames + 1 } else { 0 };
        if self.frames >= SETTLE && !self.asked {
            self.asked = true;
            ctx.send_viewport_cmd(egui::ViewportCommand::Screenshot(Default::default()));
        }
        false
    }
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use crate::project::Project;

    /// A game on a scene with one object, whose story is a process that
    /// says nothing a story would: this test program, listing its tests.
    pub(crate) fn game(st: &mut State) {
        let mut command = std::process::Command::new(std::env::current_exe().unwrap());
        command.args(["--list", "--exact", "no such test"]);
        let story = RemoteStory::start(command).unwrap();
        show_story(st, story, BTreeSet::new(), true, true);
    }

    fn state() -> State {
        let mut st = State::new(Project::none(), Scene::new());
        st.doc.add("Box", crate::scene::Content::Item);
        st
    }

    #[test]
    fn stopping_gives_back_the_edited_scene_with_its_history() {
        let mut st = state();
        st.playback = Playback::Paused;
        st.clock = 1.5;
        let was = st.doc.scene().clone();
        assert!(st.dirty());
        game(&mut st);
        assert!(st.dirty());
        assert_eq!(st.playback, Playback::Playing);
        st.doc.change_now(|scene| {
            let id = scene.objects()[0].id;
            scene.get_mut(id).unwrap().visible = false;
        });
        // Nothing the editor is asked for touches the game's copy.
        st.run(crate::state::Command::Undo);
        assert!(!st.save());
        stop(&mut st, true);
        assert_eq!(*st.doc.scene(), was);
        assert_eq!((st.playback, st.clock), (Playback::Paused, 1.5));
        st.run(crate::state::Command::Undo);
        assert_eq!(st.doc.scene().objects(), Scene::new().objects());
    }

    #[test]
    fn a_game_starts_without_the_weather_the_editor_shows() {
        let mut st = state();
        for (category, name) in crate::daytimes::Category::ALL
            .into_iter()
            .zip(["Dusk", "Rain", "Blackout"])
        {
            st.doc.times.pick(category, Some(name.to_owned()));
        }
        game(&mut st);
        let picked =
            |st: &State| crate::daytimes::Category::ALL.map(|c| st.doc.times.picked(c).unwrap_or_default().to_owned());
        assert_eq!(picked(&st), ["", "", ""]);
        stop(&mut st, true);
        assert_eq!(picked(&st), ["Dusk", "Rain", "Blackout"]);
    }

    #[test]
    fn a_saved_scene_stays_saved_while_the_game_changes_its_copy() {
        let mut st = State::new(Project::none(), Scene::new());
        game(&mut st);
        st.doc.add("Box", crate::scene::Content::Item);
        assert!(!st.dirty());
        stop(&mut st, true);
        assert!(!st.dirty());
    }

    #[test]
    fn a_window_that_closes_asks_first_where_the_game_can() {
        let mut st = state();
        assert!(!quit(&mut st));
        game(&mut st);
        // Before the story shows anything there is no one to ask.
        assert!(!quit(&mut st));
        let waits = |st: &mut State, screen: &str| {
            let mut ui = rk_script::ui::Ui::default();
            ui.keys = vec![rk_script::ui::KeyAction {
                key: "quit".into(),
                action: 3,
            }];
            ui.screens = vec![rk_script::ui::Screen {
                name: screen.into(),
                ..Default::default()
            }];
            let game = st.game.as_mut().unwrap();
            game.waiting = Some(Waiting {
                interaction: Interaction::Screen { name: screen.into() },
                ui: Box::new(ui),
                seconds: 0.0,
                advance: None,
                still: 0.0,
                follows: false,
                heard: (0, false),
                answered: false,
            });
        };
        waits(&mut st, "say");
        assert!(quit(&mut st));
        // Closed again while it asks, it closes.
        waits(&mut st, "confirm");
        assert!(!quit(&mut st));
        stop(&mut st, true);
    }

    #[test]
    fn who_speaks_moves_her_mouth_and_the_game_waits_for_her() {
        use rk_script::sound::{Next, SoundChange, SoundCommand, Sounds, Track};
        let mut st = state();
        let mary = st
            .doc
            .add("Mary", crate::scene::Content::character("Characters/a.png".into()));
        game(&mut st);
        let mut game = st.game.take().unwrap();
        // Half a second, as loud as half.
        let part = Track {
            name: "<silence 0.5>".into(),
            to: Some(0.5),
            volume: 1.0,
            ..Default::default()
        };
        let play = rk_script::Command::Sound(SoundCommand {
            channel: "voice".into(),
            mixer: "voice".into(),
            change: SoundChange::Play {
                fade_out: 0.0,
                next: Next {
                    tracks: vec![part],
                    ..Default::default()
                },
            },
        });
        let hears = |game: &mut Game, st: &mut State, seconds: f32| {
            let mut out = vec![0.0; (seconds * 8000.0) as usize];
            st.audio.render(&mut out, 1, 8000);
            game.sound.tick(&mut st.audio, &Default::default(), false, true);
            game.listen(st, seconds as f64);
            (st.voices.story.as_ref().map(|s| s.who), game.quiet)
        };
        assert_eq!(hears(&mut game, &mut st, 0.1), (None, f64::INFINITY));
        game.sound.apply(&mut st.audio, &[play], &Sounds::default());
        game.speaker = Some("mary".into());
        hears(&mut game, &mut st, 0.1);
        assert_eq!(hears(&mut game, &mut st, 0.1), (Some(mary), 0.0));
        // The box does not speak.
        game.speaker = Some("box".into());
        assert_eq!(hears(&mut game, &mut st, 0.1), (None, 0.0));
        let (who, quiet) = hears(&mut game, &mut st, 0.4);
        assert!(who.is_none() && (0.3..0.5).contains(&quiet), "{quiet}");
        game.finish(&mut st, true);
        assert!(st.voices.story.is_none());
    }

    #[test]
    fn the_players_volumes_lie_over_the_scenes() {
        let mut st = state();
        game(&mut st);
        st.settings.game_sound = true;
        st.doc.change_now(|scene| {
            scene.sound.effects = 0.5;
            scene.sound.voices = 0.5;
        });
        if let Some(game) = st.game.as_mut() {
            let volumes = [("music", 0.0), ("sfx", 0.5), ("voice", 1.0)];
            game.volumes = rk_script::ui::Volumes(volumes.map(|(m, v)| (m.to_owned(), v)).into());
        }
        st.sync_sound();
        let v = st.audio.volumes();
        assert_eq!((v.effects, v.voices, v.music), (0.25, 0.5, 0.0));
        // The editor has its own again.
        stop(&mut st, true);
        st.sync_sound();
        assert_ne!(st.audio.volumes().music, 0.0);
    }

    #[test]
    fn a_story_that_breaks_stops_the_game_and_opens_the_console() {
        let mut st = state();
        let was = st.doc.scene().clone();
        game(&mut st);
        let ctx = egui::Context::default();
        let until = std::time::Instant::now() + std::time::Duration::from_secs(10);
        while st.game.is_some() && std::time::Instant::now() < until {
            frame(&ctx, &mut st);
            std::thread::sleep(std::time::Duration::from_millis(5));
        }
        assert!(st.game.is_none());
        assert!(st.console_asked);
        assert_eq!(*st.doc.scene(), was);
    }

    #[test]
    fn a_line_is_found_again_after_its_script_changed() {
        let script = Script::load(
            [("a.rks", "label start:\n    \"New\"\n    \"Hi\"\n    \"Hi\"\n")],
            &rk_script::Registry::renkatsu(),
        );
        assert_eq!(line_now(&script, "a.rks", 2, "    \"Hi\""), 3);
        assert_eq!(line_now(&script, "a.rks", 9, "\"Hi\""), 4);
        assert_eq!(line_now(&script, "a.rks", 2, "\"Gone\""), 2);
        assert_eq!(line_now(&script, "a.rks", 2, " "), 2);
    }

    #[test]
    fn a_save_that_does_not_load_leaves_the_game_as_it_is() {
        let mut st = state();
        game(&mut st);
        let mut game = st.game.take().unwrap();
        let mut command = std::process::Command::new(std::env::current_exe().unwrap());
        command.args(["--list", "--exact", "no such test"]);
        game.loading = Some(RemoteStory::start(command).unwrap());
        let until = std::time::Instant::now() + std::time::Duration::from_secs(10);
        while game.loading.is_some() && std::time::Instant::now() < until {
            assert!(game.loaded(&mut st).is_none());
            std::thread::sleep(std::time::Duration::from_millis(5));
        }
        assert!(game.loading.is_none());
        assert!(st
            .log
            .lines
            .iter()
            .any(|l| l.2.contains("The save could not be loaded")));
        st.game = Some(game);
        stop(&mut st, true);
    }

    #[test]
    fn pausing_holds_the_scene_and_goes_on_as_it_was() {
        let mut st = state();
        game(&mut st);
        pause(&mut st);
        assert_eq!(st.playback, Playback::Paused);
        pause(&mut st);
        assert_eq!(st.playback, Playback::Playing);
        stop(&mut st, true);
    }

    #[test]
    fn a_size_keeps_its_shape_in_the_viewport() {
        let full = Rect::from_min_size(Pos2::ZERO, Vec2::new(1600.0, 700.0));
        assert_eq!(fit(full, FILL), full);
        let wide = fit(full, [1920, 1080]);
        assert_eq!(wide.height(), 700.0);
        assert!((wide.width() / wide.height() - 16.0 / 9.0).abs() < 1e-3);
        assert_eq!(wide.center(), full.center());
    }
}
