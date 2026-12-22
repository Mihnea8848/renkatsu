// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The project's game, played in the viewport.
//!
//! The story runs in the player, a process of its own
//! (`rk_script::RemoteStory`), and shows on a copy of the open scene: what
//! was being edited, with its history, is put aside at the start and comes
//! back as it was when the game stops.

use std::collections::{BTreeSet, HashSet};

use egui::{Align2, Color32, Key, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_script::{Event, Interaction, Message, RemoteStory, Reply, Script, TimelineWait, TrustList};

use crate::camera::ViewCamera;
use crate::keymap::Action;
use crate::scene::{Document, ObjectId, Scene};
use crate::state::{Playback, State};
use crate::story::StoryView;
use crate::timeline::time::{play_shape, Press};
use crate::widgets::{self, bar_divider, flat_button, glyph, hair_v, icon_button};
use crate::Look;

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
    /// The line over a menu: who says it, and what.
    caption: Option<(Option<String>, String)>,
    /// Seconds it has waited, without the time the game was paused.
    seconds: f64,
    /// It was answered; it shows until the next one comes.
    answered: bool,
    /// The choice the arrow keys are on.
    choice: Option<usize>,
}

/// A game that plays.
pub struct Game {
    kept: Kept,
    story: RemoteStory,
    view: StoryView,
    actors: BTreeSet<String>,
    /// It was started from the open scene, not from the story's start.
    here: bool,
    /// The user trusts the project for this run only.
    once: bool,
    waiting: Option<Waiting>,
    /// Whether the scene played when the game was paused.
    paused: Option<Playback>,
    /// A scene builds: nothing shows until it is there.
    building: bool,
    /// A menu was open as the frame began: a click only closes it.
    menu: bool,
    /// What was said to be wrong already.
    told: BTreeSet<String>,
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

    /// Answers the story, once for each time it waits.
    fn answer(&mut self, reply: Reply) {
        if let Some(waiting) = self.waiting.as_mut().filter(|w| !w.answered) {
            waiting.answered = true;
            self.story.reply(&reply);
        }
    }

    /// Goes on from what waits for a click. A wait for the Timeline takes
    /// it to where the wait would have ended.
    fn go_on(&mut self, st: &mut State) {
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
        self.answer(Reply::Continue);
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
            _ => false,
        }
    }

    /// Gives back what was being edited. The story's process gets a moment
    /// to end, which the window waits for only with `wait`.
    fn finish(self, st: &mut State, wait: bool) {
        let same = self.view.shows_edited();
        let kept = self.kept;
        st.doc = kept.doc;
        st.saved = kept.saved;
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
        if let Some(live) = st.live.as_mut() {
            if !same {
                live.reset();
            }
            if let Some(camera) = kept.camera {
                live.restore_camera(camera);
            }
        }
        let story = self.story;
        if wait {
            drop(story);
        } else {
            std::thread::spawn(move || drop(story));
        }
    }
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
    let sources = match rk_script::remote::project_sources(&st.project.root) {
        Ok(sources) => sources,
        Err(e) => {
            fail(st, &format!("The story could not be read: {e}"));
            return None;
        }
    };
    if sources.is_empty() {
        st.say("The project has no story");
        return None;
    }
    let script = Script::load(sources, &rk_script::Registry::renkatsu());
    if script.diagnostics.is_empty() {
        return Some(script);
    }
    for d in &script.diagnostics {
        st.log.error(d.to_string());
    }
    fail(st, "The story has errors");
    None
}

/// The label that shows the open scene.
fn label_here(st: &State, script: &Script) -> Option<String> {
    let scene = crate::story::scene_name(&st.project.file.scene);
    script.label_showing(&scene).map(str::to_owned)
}

/// Says why the game does not play, and opens the Console, which tells
/// more.
fn fail(st: &mut State, why: &str) {
    st.log.error(why);
    st.say(why.lines().next().unwrap_or_default());
    st.console_asked |= !st.console_open;
}

/// Plays the project's story in the viewport: from its start, or from
/// where it shows the open scene (`here`). Asks first whether to trust a
/// project not played before, as its story runs Python.
pub fn start(st: &mut State, here: bool) {
    if st.project.is_none() || st.game.is_some() || st.modal.is_some() {
        return;
    }
    let root = st.project.root.clone();
    let trusted = crate::player::trust_file()
        .ok_or_else(|| "no configuration folder is known".to_owned())
        .and_then(|file| TrustList::load(&file).map_err(|e| format!("{}: {e}", file.display())))
        .map(|list| list.check(&root).is_some());
    match trusted {
        Ok(true) => launch(st, here, false),
        Ok(false) => st.modal = Some(crate::dialogs::Modal::Trust(here)),
        Err(e) => fail(st, &format!("The list of trusted projects could not be read: {e}")),
    }
}

/// The user trusts the project: remembers it, and plays.
pub fn trust(st: &mut State, here: bool) {
    let root = st.project.root.clone();
    let file = crate::player::trust_file();
    let kept = file
        .ok_or_else(|| "no configuration folder is known".to_owned())
        .and_then(|file| TrustList::load(file).map_err(|e| e.to_string()))
        .and_then(|mut list| list.trust(&root).map(|_| ()).map_err(|e| e.to_string()));
    match kept {
        Ok(()) => launch(st, here, false),
        Err(e) => fail(st, &format!("The trust could not be kept: {e}")),
    }
}

/// Starts the game, for a project that is trusted, or with `once` for this
/// run alone.
pub fn launch(st: &mut State, here: bool, once: bool) {
    let Some(script) = read(st) else { return };
    let from = match here {
        true => match label_here(st, &script) {
            Some(label) => Some(label),
            None => return st.say("The story does not show this scene"),
        },
        false => None,
    };
    let mut command = crate::player::host(&st.project.root);
    if let Some(label) = &from {
        command.arg("--from").arg(label);
    }
    if once {
        command.arg("--trust-once");
    }
    let story = match RemoteStory::start(command) {
        Ok(story) => story,
        Err(e) => {
            let program = crate::player::program();
            return fail(st, &format!("{} could not be started: {e}", program.display()));
        }
    };
    begin(st, story, script.actor_tags(), here, once);
}

/// Puts what is edited aside and shows the game `story` runs.
fn begin(st: &mut State, story: RemoteStory, actors: BTreeSet<String>, here: bool, once: bool) {
    let scene = st.doc.scene().clone();
    let kept = Kept {
        doc: std::mem::replace(&mut st.doc, Document::new(scene.clone())),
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
    st.renaming = None;
    st.content_renaming = None;
    st.pair_pick = None;
    st.audio.stop_all();
    let view = StoryView::playing(st, st.project.file.scene.clone(), scene);
    st.game = Some(Game {
        kept,
        story,
        view,
        actors,
        here,
        once,
        waiting: None,
        paused: None,
        building: true,
        menu: false,
        told: BTreeSet::new(),
    });
}

/// Stops the game and goes back to what was being edited.
pub fn stop(st: &mut State, wait: bool) {
    if let Some(game) = st.game.take() {
        game.finish(st, wait);
    }
}

/// Starts the game over from where it was started, with the story as its
/// files are now.
fn restart(st: &mut State) {
    let Some(game) = st.game.take() else { return };
    let (here, once) = (game.here, game.once);
    game.finish(st, false);
    launch(st, here, once);
}

/// Holds the game's time, or lets it go on.
fn pause(st: &mut State) {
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
    if game.paused() {
        st.game = Some(game);
        return;
    }
    ctx.request_repaint();
    if !game.building {
        let dt = ctx.input(|i| i.stable_dt).min(0.1) as f64;
        if let Some(waiting) = game.waiting.as_mut() {
            waiting.seconds += dt;
        }
        if game.over(st) {
            game.answer(Reply::Continue);
        }
    }
    while let Some(message) = game.story.try_message() {
        match message {
            Message::Printed(line) => st.log.info(line),
            Message::Event(Event::Interact {
                commands,
                interaction,
                stage,
                ..
            }) => {
                let shown = game.view.apply(st, &stage, &game.actors, &commands);
                game.building |= shown.changed;
                for warning in shown.warnings {
                    if game.told.insert(warning.clone()) {
                        st.log.warn(warning);
                    }
                }
                let caption = commands.into_iter().rev().find_map(|c| match c {
                    rk_script::Command::Say { who, what, .. } => Some((who, what)),
                    _ => None,
                });
                // The first scene shows once the story has begun.
                if game.waiting.is_none() {
                    game.building = true;
                }
                game.waiting = Some(Waiting {
                    interaction,
                    caption,
                    seconds: 0.0,
                    answered: false,
                    choice: None,
                });
            }
            Message::Event(Event::Ended { .. }) => {
                game.finish(st, false);
                st.say("The story ended");
                return;
            }
            Message::Event(Event::Failed { error, .. }) => {
                game.finish(st, false);
                for line in error.traceback.lines().filter(|l| !l.trim().is_empty()) {
                    st.log.info(line);
                }
                fail(st, &error.to_string());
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

/// The keys while the game plays: all are the game's but the one that
/// stops it.
pub fn keys(ctx: &egui::Context, st: &mut State) {
    let chords = st.keys.chords(Action::StopGame).to_vec();
    if ctx.input_mut(|i| chords.iter().any(|c| i.consume_key(c.modifiers(), c.key))) {
        stop(st, false);
    }
}

/// The game's own controls, right of the scene's in the top bar: Play
/// with a small controller, which pauses while the game plays, then stop
/// and start over, and an arrow for where to start.
pub fn bar(ui: &mut Ui, k: &Look, st: &mut State, center: Pos2) {
    let t = &k.t;
    let y = center.y.round();
    let first = Pos2::new((center.x + 92.0).round(), y);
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
    let playing = st.game.is_some();
    let paused = st.game.as_ref().is_some_and(Game::paused);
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
            false => start(st, false),
        }
    }
    let mut x = first.x;
    if playing {
        let resp = button(ui, x + 38.0, cell.x, "stop", st.keys.tip("Stop game", Action::StopGame));
        play_shape(&p, Pos2::new(x + 38.0, y), Press::Stop, 1.0, t.stop);
        if resp.clicked() {
            return stop(st, false);
        }
        let resp = button(ui, x + 70.0, cell.x, "restart", "Restart game".to_owned());
        glyph(&p, k, Pos2::new(x + 70.0, y), icon::ARROW_CLOCKWISE, 17.0, t.text);
        if resp.clicked() {
            return restart(st);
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
    hair_v(&p, arrow.rect.right() + 6.0, y - 9.0, y + 9.0, t.border);
    let mut from = None;
    egui::Popup::menu(&arrow).show(|ui| {
        ui.set_min_width(210.0);
        // While the game plays these keys are its own.
        let key = |action| if playing { String::new() } else { st.keys.text(action) };
        if widgets::menu_item(ui, k, icon::PLAY, "From start", &key(Action::PlayGame), true) {
            from = Some(false);
        }
        if widgets::menu_item(
            ui,
            k,
            icon::FILM_SLATE,
            "From this scene",
            &key(Action::PlayGameHere),
            true,
        ) {
            from = Some(true);
        }
    });
    if let Some(here) = from {
        stop(st, false);
        start(st, here);
    }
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
    ui.painter().rect_filled(full, 0.0, Color32::BLACK);
    let area = ui.interact(full, ui.id().with("game screen"), Sense::click());
    let screen = fit(full.shrink(2.0), st.settings.game_size);
    if let Some(live) = st.live.as_mut() {
        live.smooth_edges = st.settings.smooth_edges;
        live.outline = None;
    }
    crate::viewport::live_picture(ui, st, screen);
    if let Some(mut game) = st.game.take() {
        if game.building && game.waiting.is_some() {
            let mods = st.project.mods_dir();
            let content = st.games.ready(&mods).is_some() || st.content_failed();
            game.building = !content || st.live.as_ref().is_some_and(|live| live.building());
        }
        if game.building {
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
            let mut screen = ui.new_child(egui::UiBuilder::new().max_rect(screen));
            screen.set_clip_rect(screen.max_rect());
            play(&mut screen, k, st, &mut game, &area);
        }
        st.game = Some(game);
    }
    ui.painter()
        .rect_stroke(full, 0.0, Stroke::new(2.0, k.t.accent), StrokeKind::Inside);
}

/// What the story waits for, in plain boxes over the picture, and the
/// player's answers. Clicks and keys count unless the game is paused.
fn play(ui: &mut Ui, k: &Look, st: &mut State, game: &mut Game, area: &egui::Response) {
    let screen = ui.max_rect();
    // A 1080 pixel screen's measures, as Ren'Py's interface has them.
    let unit = screen.width().min(screen.height()) / 1080.0;
    let Some(waiting) = &game.waiting else { return };
    let listens = game.paused.is_none() && !waiting.answered && !game.menu && st.modal.is_none();
    let typing = ui.ctx().egui_wants_keyboard_input();
    let pressed = |ui: &Ui, key: Key| {
        listens
            && !typing
            && ui.input(|i| {
                i.events.iter().any(|e| {
                    matches!(e, egui::Event::Key { key: pressed, pressed: true, repeat: false, modifiers, .. }
                        if *pressed == key && modifiers.is_none())
                })
            })
    };
    let enter = pressed(ui, Key::Enter);
    let clicked = listens && area.clicked();
    let mut go_on = clicked || enter || pressed(ui, Key::Space);
    let mut chosen = None;
    let mut choice = waiting.choice;
    match &waiting.interaction {
        Interaction::Say { who, what, .. } => say(ui, k, unit, who.as_deref(), what),
        Interaction::Menu { choices } => {
            go_on = false;
            if let Some((who, what)) = &waiting.caption {
                say(ui, k, unit, who.as_deref(), what);
            }
            let last = choices.len().saturating_sub(1);
            if pressed(ui, Key::ArrowDown) {
                choice = Some(choice.map_or(0, |c| if c == last { 0 } else { c + 1 }));
            }
            if pressed(ui, Key::ArrowUp) {
                choice = Some(choice.map_or(last, |c| if c == 0 { last } else { c - 1 }));
            }
            let digits = [
                Key::Num1,
                Key::Num2,
                Key::Num3,
                Key::Num4,
                Key::Num5,
                Key::Num6,
                Key::Num7,
                Key::Num8,
                Key::Num9,
            ];
            chosen = digits
                .into_iter()
                .take(choices.len())
                .position(|key| pressed(ui, key))
                .or(choice.filter(|_| enter));
            if let Some(i) = menu(ui, k, unit, choices, choice).filter(|_| listens) {
                chosen = Some(i);
            }
        }
        Interaction::Pause { .. } | Interaction::Timeline { .. } => {}
    }
    if let Some(waiting) = game.waiting.as_mut() {
        waiting.choice = choice;
    }
    if let Some(i) = chosen {
        game.answer(Reply::Choose(i));
    } else if go_on {
        game.go_on(st);
    }
}

/// The dark under plain text.
const SHADE: Color32 = Color32::from_black_alpha(190);

/// A line of dialogue along the foot of the screen.
fn say(ui: &Ui, k: &Look, unit: f32, who: Option<&str>, what: &str) {
    let screen = ui.max_rect();
    let p = ui.painter();
    let width = (1200.0 * unit).min(screen.width() - 80.0 * unit);
    let pad = 30.0 * unit;
    let size = 34.0 * unit;
    let layout = |text: String, font, color| p.layout(text, font, color, width - 2.0 * pad);
    let who = who
        .map(plain)
        .filter(|w| !w.is_empty())
        .map(|w| layout(w, k.bold(size), k.t.accent));
    let what = layout(plain(what), egui::FontId::proportional(size), Color32::WHITE);
    let named = who.as_ref().map_or(0.0, |w| w.size().y + 8.0 * unit);
    let height = (named + what.size().y + 2.0 * pad).max(190.0 * unit);
    let foot = Pos2::new(screen.center().x, screen.bottom() - 40.0 * unit);
    let shade = Rect::from_min_size(foot - Vec2::new(width / 2.0, height), Vec2::new(width, height));
    p.rect_filled(shade, 0.0, SHADE);
    let at = shade.min + Vec2::splat(pad);
    if let Some(who) = who {
        p.galley(at, who, Color32::WHITE);
    }
    p.galley(at + Vec2::new(0.0, named), what, Color32::WHITE);
}

/// The choices of a menu in the middle of the screen; gives the one
/// clicked. `on` is the one the arrow keys chose.
fn menu(ui: &Ui, k: &Look, unit: f32, choices: &[String], on: Option<usize>) -> Option<usize> {
    let screen = ui.max_rect();
    let p = ui.painter();
    let width = (1000.0 * unit).min(screen.width() - 80.0 * unit);
    let gap = 16.0 * unit;
    let pad = 18.0 * unit;
    let font = egui::FontId::proportional(32.0 * unit);
    let rows: Vec<_> = choices
        .iter()
        .map(|c| {
            let galley = p.layout(plain(c), font.clone(), Color32::WHITE, width - 2.0 * pad);
            let height = galley.size().y + 2.0 * pad;
            (galley, height)
        })
        .collect();
    let height: f32 = rows.iter().map(|(_, h)| h + gap).sum::<f32>() - gap;
    let mut y = (screen.center().y - 90.0 * unit - height / 2.0).max(screen.top() + 40.0 * unit);
    let mut clicked = None;
    for (i, (galley, height)) in rows.into_iter().enumerate() {
        let rect = Rect::from_min_size(Pos2::new(screen.center().x - width / 2.0, y), Vec2::new(width, height));
        y += height + gap;
        let resp = ui.interact(rect, ui.id().with(("choice", i)), Sense::click());
        p.rect_filled(rect, 0.0, SHADE);
        if resp.hovered() || on == Some(i) {
            p.rect_stroke(
                rect,
                0.0,
                Stroke::new((3.0 * unit).max(1.0), k.t.accent),
                StrokeKind::Inside,
            );
        }
        let at = rect.center() - galley.size() / 2.0;
        p.galley(at, galley, Color32::WHITE);
        if resp.clicked() {
            clicked = Some(i);
        }
    }
    clicked
}

/// Text without Ren'Py's tags (`{b}`, `{w}`); `{{` is a brace.
fn plain(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    let mut rest = text;
    while let Some(at) = rest.find('{') {
        out.push_str(&rest[..at]);
        rest = &rest[at + 1..];
        if let Some(after) = rest.strip_prefix('{') {
            out.push('{');
            rest = after;
        } else if let Some(end) = rest.find('}') {
            rest = &rest[end + 1..];
        }
    }
    out.push_str(rest);
    out
}

/// A game played with no one there, as `--game-shots` asks: it presses the
/// keys a player would, and saves a picture of the window at each thing the
/// story waits for, and of the editor once the game is over.
pub struct Run {
    dir: std::path::PathBuf,
    here: bool,
    started: bool,
    /// Frames since the last picture or answer.
    frames: u32,
    /// The input to give next, the last first, one a frame.
    next: Vec<egui::Event>,
    /// Clicks to make in place of the answers, one after each picture.
    clicks: Vec<Pos2>,
    asked: bool,
    count: u32,
    over: bool,
}

/// Frames a changed picture gets to settle before it is taken.
const SETTLE: u32 = 30;

impl Run {
    pub fn new(dir: std::path::PathBuf, here: bool, mut clicks: Vec<Pos2>) -> std::io::Result<Run> {
        clicks.reverse();
        std::fs::create_dir_all(&dir)?;
        Ok(Run {
            dir,
            here,
            started: false,
            frames: 0,
            next: Vec::new(),
            clicks,
            asked: false,
            count: 0,
            over: false,
        })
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
            launch(st, self.here, true);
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
            if let Some(pos) = self.clicks.pop() {
                let button = |pressed| egui::Event::PointerButton {
                    pos,
                    button: egui::PointerButton::Primary,
                    pressed,
                    modifiers,
                };
                self.next = vec![button(false), button(true), egui::Event::PointerMoved(pos)];
                return false;
            }
            let key = match waiting.map(|w| &w.interaction) {
                Some(Interaction::Menu { .. }) => Key::Num1,
                _ => Key::Space,
            };
            self.next = [false, true]
                .map(|pressed| egui::Event::Key {
                    key,
                    physical_key: None,
                    pressed,
                    repeat: false,
                    modifiers,
                })
                .into();
            return false;
        }
        self.over = st.game.is_none();
        let ready = match &st.game {
            Some(game) => !game.building && game.waiting.as_ref().is_some_and(|w| !w.answered),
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
mod tests {
    use super::*;
    use crate::project::Project;

    /// A game on a scene with one object, whose story is a process that
    /// says nothing a story would: this test program, listing its tests.
    fn game(st: &mut State) {
        let mut command = std::process::Command::new(std::env::current_exe().unwrap());
        command.args(["--list", "--exact", "no such test"]);
        let story = RemoteStory::start(command).unwrap();
        begin(st, story, BTreeSet::new(), false, true);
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
    fn a_saved_scene_stays_saved_while_the_game_changes_its_copy() {
        let mut st = State::new(Project::none(), Scene::new());
        game(&mut st);
        st.doc.add("Box", crate::scene::Content::Item);
        assert!(!st.dirty());
        stop(&mut st, true);
        assert!(!st.dirty());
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

    #[test]
    fn text_shows_without_its_tags() {
        assert_eq!(
            plain("{b}Hi{/b} there{w=0.5}. {{ok} is a brace"),
            "Hi there. {ok} is a brace"
        );
    }
}
