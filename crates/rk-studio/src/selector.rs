// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The project selector: the small window Renkatsu shows when it starts,
//! before any project is open, after Unreal's project browser. It lists the
//! recent projects as tiles or as rows, makes a new project and opens one
//! from disk. It reads only the settings and a few small files of each
//! project, never the game, so that it is there at once.
//!
//! A project shows under the icon its user gave it, else under the picture
//! of its scene that the editor took at the last save, else under a plain
//! mark. A card's picture never stands for a project.

use crate::dialogs::{Pick, ProjectForm};
use crate::packages::{self, Packages};
use crate::project;
use crate::settings::{self, Mascot, ProjectView, Recent, Settings};
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, boxed, glyph, hair_h};
use egui::{
    Align2, Color32, CornerRadius, FontId, Pos2, Rect, Sense, Stroke, StrokeKind, TextureHandle, Ui, UiBuilder, Vec2,
};
use egui_phosphor::regular as icon;
use std::collections::HashMap;
use std::path::{Path, PathBuf};

/// The size of the selector's window.
pub const WINDOW: Vec2 = Vec2::new(1040.0, 680.0);
/// The smallest it gets.
pub const LEAST: Vec2 = Vec2::new(860.0, 580.0);

/// How large everything in the window is drawn: as designed up to its
/// first size, and growing slower than the window past it.
pub fn zoom(window: Vec2) -> f32 {
    let grown = (window / WINDOW).min_elem();
    ((1.0 + 0.55 * (grown - 1.0)).max(1.0) * 20.0).round() / 20.0
}

/// A recent project as the selector lists it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Entry {
    /// The project folder.
    pub root: PathBuf,
    pub name: String,
    /// The folder holds no project any more.
    pub missing: bool,
    /// When it was last opened, in seconds since 1970; 0 when not known.
    pub opened: u64,
    pub scenes: usize,
    pub characters: usize,
    /// The picture that stands for the project: its icon, else the picture
    /// of its last saved scene.
    pub picture: Option<PathBuf>,
    /// The picture is the user's icon, which is shown whole.
    pub icon: bool,
}

/// The recent projects, in the order of the settings. A project that is
/// gone stays in the list, marked, under its folder's name.
pub fn entries(recent: &[Recent]) -> Vec<Entry> {
    recent
        .iter()
        .map(|r| {
            let folder = r.path.file_name().unwrap_or_default().to_string_lossy().into_owned();
            match project::summary(&r.path) {
                Some(summary) => Entry {
                    root: r.path.clone(),
                    name: summary.name,
                    missing: false,
                    opened: r.opened,
                    scenes: summary.scenes,
                    characters: summary.characters,
                    icon: summary.icon.is_some(),
                    picture: summary.icon.or(summary.thumbnail),
                },
                None => Entry {
                    root: r.path.clone(),
                    name: folder,
                    missing: true,
                    opened: r.opened,
                    scenes: 0,
                    characters: 0,
                    icon: false,
                    picture: None,
                },
            }
        })
        .collect()
}

/// The entries a search leaves, by index: those whose name or folder holds
/// the text, without regard to case. An empty search leaves them all.
pub fn matching(entries: &[Entry], search: &str) -> Vec<usize> {
    let needle = search.trim().to_lowercase();
    entries
        .iter()
        .enumerate()
        .filter(|(_, e)| {
            needle.is_empty()
                || e.name.to_lowercase().contains(&needle)
                || e.root.to_string_lossy().to_lowercase().contains(&needle)
        })
        .map(|(i, _)| i)
        .collect()
}

/// How long ago a time was, in words: "5 minutes ago", "Yesterday", and
/// the date once it is more than a few weeks. Empty when the time is not
/// known.
pub fn ago(now: u64, then: u64) -> String {
    const MINUTE: u64 = 60;
    const HOUR: u64 = 60 * MINUTE;
    const DAY: u64 = 24 * HOUR;
    if then == 0 {
        return String::new();
    }
    let count = |n: u64, unit: &str| format!("{n} {unit}{} ago", if n == 1 { "" } else { "s" });
    match now.saturating_sub(then) {
        s if s < MINUTE => "Just now".to_owned(),
        s if s < HOUR => count(s / MINUTE, "minute"),
        s if s < DAY => count(s / HOUR, "hour"),
        s if s < 2 * DAY => "Yesterday".to_owned(),
        s if s < 7 * DAY => count(s / DAY, "day"),
        s if s < 35 * DAY => count(s / (7 * DAY), "week"),
        _ => date(then),
    }
}

/// As [`ago`] where there is little room: "5m ago", "2h ago", "3d ago".
pub fn ago_short(now: u64, then: u64) -> String {
    match now.saturating_sub(then) {
        s if s < 60 => "Now".to_owned(),
        s if s < 3600 => format!("{}m ago", s / 60),
        s if s < 86_400 => format!("{}h ago", s / 3600),
        s if s < 7 * 86_400 => format!("{}d ago", s / 86_400),
        s if s < 35 * 86_400 => format!("{}w ago", s / (7 * 86_400)),
        _ => date(then)
            .rsplit_once(' ')
            .map_or_else(String::new, |(day, _)| day.to_owned()),
    }
}

/// A time as a date, "16 Nov 2026", in universal time.
fn date(seconds: u64) -> String {
    const MONTHS: [&str; 12] = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    // Days to a date of the calendar, after Howard Hinnant's algorithm.
    let z = (seconds / 86_400) as i64 + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z.rem_euclid(146_097);
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let day = doy - (153 * mp + 2) / 5 + 1;
    let month = if mp < 10 { mp + 3 } else { mp - 9 };
    let year = yoe + era * 400 + i64::from(month <= 2);
    format!("{day} {} {year}", MONTHS[(month - 1) as usize])
}

/// A folder as the user reads it: the home folder as a tilde.
fn shown_path(path: &Path) -> String {
    let home = std::env::var_os("HOME").map(PathBuf::from);
    match home.as_deref().and_then(|h| path.strip_prefix(h).ok()) {
        Some(rest) if !cfg!(windows) => format!("~/{}", rest.display()),
        _ => path.display().to_string(),
    }
}

/// A count with its noun: "No scenes", "1 scene", "3 scenes".
pub fn counted(n: usize, noun: &str) -> String {
    match n {
        0 => format!("No {noun}s"),
        1 => format!("1 {noun}"),
        n => format!("{n} {noun}s"),
    }
}

/// What a project holds, in a few words: "1 scene, 2 characters".
pub fn contents(scenes: usize, characters: usize) -> String {
    format!(
        "{}, {}",
        counted(scenes, "scene"),
        counted(characters, "character").to_lowercase()
    )
}

/// The parts of the window.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Tab {
    /// The last projects and the newest posts; the window opens on it.
    Home,
    Recent,
    New,
    /// The packages, and the games characters are read from.
    Content,
    News,
}

/// How long the content takes to fade in and rise into place, a row or a
/// tile to answer the pointer, and the two views to cross over, in seconds
/// at egui's usual animation time.
const APPEAR: f32 = 0.22;
const ANSWER: f32 = 0.12;
const CROSS: f32 = 0.18;

/// A duration in step with egui's animation time, so that a style that
/// turns animations off, as scripted pictures do, turns these off too.
fn secs(ctx: &egui::Context, seconds: f32) -> f32 {
    seconds * ctx.global_style().animation_time * 12.0
}

/// Fast at first and slowing into the end, `x` from 0 to 1.
fn ease_out(x: f32) -> f32 {
    1.0 - (1.0 - x.clamp(0.0, 1.0)).powi(3)
}

pub(crate) fn mix(a: Color32, b: Color32, t: f32) -> Color32 {
    a.lerp_to_gamma(b, t.clamp(0.0, 1.0))
}

/// Where a newer Renkatsu that is being installed stands.
pub enum Update {
    /// How much of it is here, from 0 to 1.
    Loading(f32),
    Ready,
    Failed(String),
}

pub struct Selector {
    pub entries: Vec<Entry>,
    /// The last scenes of the last project.
    pub scenes: Vec<project::SceneSummary>,
    /// The side column was unfolded in a window that folds it by itself.
    unfolded: bool,
    /// The game's folder is set but gone.
    game_missing: bool,
    /// How many of the news were not seen yet.
    pub unread: usize,
    /// The selected entry, by index.
    pub selected: Option<usize>,
    pub search: String,
    /// The mascot's pose, another one each time the home page opens.
    pub pose: u8,
    pub tab: Tab,
    /// The new project, which the window fills in in place.
    pub form: ProjectForm,
    /// What went wrong with the last thing asked for.
    pub problem: Option<String>,
    /// The project a picture is being picked for as its icon.
    pub icon_for: Option<PathBuf>,
    /// Pictures by file; `None` for one that did not load.
    thumbs: HashMap<PathBuf, Option<TextureHandle>>,
    /// A picture was loaded this frame; the next one waits a frame.
    loaded: bool,
    /// Load every picture at once, for scripted pictures of the window.
    pub eager: bool,
    /// The game's default card, looked for once.
    default_card: Option<Option<PathBuf>>,
    /// Seconds the content of the open part has been showing, for its
    /// fade; it starts over when the part changes.
    age: f32,
    /// Seconds the window has been showing, for its fade.
    window_age: f32,
    /// The Koikatsu install characters are read from; `None` until the
    /// user chooses it.
    pub game: Option<PathBuf>,
    /// A newer Renkatsu, when the check at start found one.
    pub update: Option<rk_packages::update::Release>,
    /// Install Update at work.
    pub updating: Option<Update>,
    /// The default card an installed package brings, which new projects
    /// start with where the game is missing.
    pub starter: Option<PathBuf>,
    /// What the window shows of the packages, as of this frame.
    pub offer: crate::packages::Offer,
    /// The news of the home page, as of this frame.
    pub news: Vec<rk_packages::news::Post>,
    /// The post the news page shows, by its place in the list.
    pub post: usize,
    /// The news' pictures, fetched as posts are opened.
    pub pictures: crate::news_pictures::Pictures,
}

impl Selector {
    pub fn new(settings: &Settings) -> Selector {
        let mut selector = Selector {
            pose: crate::brand::chance(crate::brand::POSES.into()) as u8,
            entries: Vec::new(),
            scenes: Vec::new(),
            unfolded: false,
            game_missing: false,
            unread: 0,
            selected: None,
            search: String::new(),
            tab: Tab::Home,
            form: ProjectForm::new(),
            problem: None,
            icon_for: None,
            thumbs: HashMap::new(),
            loaded: false,
            eager: false,
            default_card: None,
            age: 0.0,
            window_age: 0.0,
            game: rk_core::Config::load().ok().map(|c| c.game_dir),
            update: None,
            updating: None,
            starter: None,
            offer: Default::default(),
            news: Vec::new(),
            post: 0,
            pictures: Default::default(),
        };
        selector.refresh(settings);
        selector
    }

    /// Tells the selector the default card the installed packages bring,
    /// or that they bring none.
    pub fn set_starter(&mut self, card: Option<PathBuf>) {
        self.starter = card;
        self.default_card = None;
    }

    /// Whether a new project can start with Renkatsu-Chan: with the game
    /// or with a package that brings a default card.
    pub fn has_default_character(&self) -> bool {
        self.game.is_some() || self.starter.is_some()
    }

    /// Lists the recent projects again, with their pictures. The selection
    /// stays on its project when that is still listed, else it goes to the
    /// first one that can be opened.
    pub fn refresh(&mut self, settings: &Settings) {
        let before = self.selected.and_then(|i| self.entries.get(i)).map(|e| e.root.clone());
        self.entries = entries(&settings.recent_projects);
        let last = self.entries.iter().find(|e| !e.missing);
        self.scenes = last.map_or_else(Vec::new, |e| project::last_scenes(&e.root, 3));
        self.game_missing = self.game.as_ref().is_some_and(|g| !g.is_dir());
        self.thumbs.clear();
        self.selected = before
            .and_then(|root| self.entries.iter().position(|e| e.root == root))
            .or_else(|| self.entries.iter().position(|e| !e.missing))
            .or(if self.entries.is_empty() { None } else { Some(0) });
    }

    /// Takes a project off the list, in the settings too.
    pub fn remove(&mut self, settings: &mut Settings, root: &Path) {
        settings.forget(root);
        self.refresh(settings);
    }

    fn chosen(&self) -> Option<&Entry> {
        self.selected.and_then(|i| self.entries.get(i))
    }

    /// The entries the search leaves, with the selection kept among them.
    fn shown(&mut self) -> Vec<usize> {
        let shown = matching(&self.entries, &self.search);
        if !self.selected.is_some_and(|i| shown.contains(&i)) {
            self.selected = shown.first().copied();
        }
        shown
    }

    pub(crate) fn show_tab(&mut self, tab: Tab) {
        if self.tab != tab {
            self.tab = tab;
            self.age = 0.0;
            self.problem = None;
            if tab == Tab::Home {
                self.pose = crate::brand::next_pose(self.pose);
            }
        }
    }

    /// A picture from a PNG file. Pictures load one a frame, so there may
    /// be none yet; the window is then drawn again.
    pub(crate) fn thumb(&mut self, ctx: &egui::Context, file: &Path) -> Option<TextureHandle> {
        if !self.thumbs.contains_key(file) {
            if self.loaded && !self.eager {
                ctx.request_repaint();
                return None;
            }
            self.loaded = true;
            let texture = crate::library::picture(file).map(|image| {
                ctx.load_texture(
                    format!("project {}", file.display()),
                    image,
                    egui::TextureOptions::LINEAR,
                )
            });
            self.thumbs.insert(file.to_owned(), texture);
        }
        self.thumbs.get(file).cloned().flatten()
    }

    /// The default card, of the game or else of Starter Content, for the
    /// picture of the start it stands for.
    fn default_card(&mut self) -> Option<PathBuf> {
        let starter = self.starter.clone();
        self.default_card
            .get_or_insert_with(|| crate::state::default_card(rk_core::Config::load().ok().as_ref(), starter))
            .clone()
    }
}

/// What a project opens with.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Arrive {
    /// The scene it was left in.
    Last,
    /// One of its scenes, by its file.
    Scene(String),
    NewScene,
    /// The project settings, over the scene it was left in.
    Settings,
}

/// What the user asked of the selector.
pub(crate) enum Act {
    Open(PathBuf, Arrive),
    /// Fold the side column, or unfold it.
    Fold(bool),
    /// Take a project off the list.
    Remove(PathBuf),
    OpenOther,
    /// Look for another folder for the new project.
    Browse,
    /// Make the project of the form.
    Create,
    /// Pick a picture as a project's icon.
    SetIcon(PathBuf),
    /// Take a project's icon away.
    ClearIcon(PathBuf),
    /// Show the recent projects as tiles or as rows.
    View(ProjectView),
    /// Pick the Koikatsu install.
    ChooseGame,
    Packages(crate::packages::Ask),
    Preferences,
    /// Download Starter Content: Characters & Clothing and install it.
    GetStarter,
    /// Open a web page.
    OpenUrl(String),
    /// Download the newer Renkatsu, install it and start it again.
    InstallUpdate,
}

fn apply(act: Act, st: &mut State, ctx: &egui::Context) {
    let save = |st: &mut State| {
        if !st.scripted {
            if let Err(e) = st.settings.save() {
                st.log.warn(format!("The settings could not be saved: {e:#}"));
            }
        }
    };
    match act {
        Act::Open(path, arrive) => st.open_or_tell(&path, &arrive),
        Act::Fold(fold) => {
            st.settings.side_folded = fold;
            save(st);
        }
        Act::Remove(path) => {
            if let Some(selector) = &mut st.selector {
                selector.remove(&mut st.settings, &path);
            }
            save(st);
        }
        Act::View(view) => {
            st.settings.project_view = view;
            save(st);
        }
        Act::OpenOther => st.proceed(crate::dialogs::After::Open(None), ctx),
        Act::ChooseGame => {
            let start = st.selector.as_ref().and_then(|s| s.game.clone());
            st.pick(Pick::GameFolder, start, ctx);
        }
        Act::Packages(ask) => crate::packages::act(st, ask, ctx),
        Act::Preferences => st.preferences_open = true,
        Act::OpenUrl(url) => settings::open_url(&url),
        Act::InstallUpdate => st.update_clicked(ctx),
        Act::GetStarter => {
            // The page shows how far the download is and can stop it.
            st.packages.open = true;
            st.packages.download(rk_packages::STARTER_CHARACTERS, ctx);
        }
        Act::Browse => {
            let folder = st.selector.as_ref().map(|s| s.form.folder.clone());
            st.pick(Pick::Folder, folder, ctx);
        }
        Act::SetIcon(root) => {
            if let Some(selector) = &mut st.selector {
                selector.icon_for = Some(root);
            }
            st.pick(Pick::Icon, None, ctx);
        }
        Act::ClearIcon(root) => {
            let cleared = project::set_icon_in(&root, None);
            if let Some(selector) = &mut st.selector {
                selector.problem = cleared.err().map(|e| format!("{e:#}"));
                selector.refresh(&st.settings);
            }
        }
        Act::Create => {
            let Some(form) = st.selector.as_ref().map(|s| s.form.clone()) else {
                return;
            };
            if let Err(e) = st.new_project(&form.root(), form.name.trim(), form.template) {
                if let Some(selector) = &mut st.selector {
                    selector.form.problem = Some(format!("{e:#}"));
                }
            }
        }
    }
}

/// The selector as the content of its window.
pub fn page(ui: &mut Ui, k: &Look, st: &mut State) {
    let Some(mut sel) = st.selector.take() else { return };
    sel.loaded = false;
    sel.update = st.update.clone();
    sel.updating = st.updating.as_ref().map(|u| match &u.failed {
        Some(why) => Update::Failed(why.clone()),
        None if u.ready().is_some() => Update::Ready,
        None => Update::Loading(u.fraction()),
    });
    sel.news.clone_from(&st.news);
    if let Some(newest) = sel.news.first().map(|p| format!("{} {}", p.date, p.title)) {
        let seen = &mut st.settings.news_seen;
        let known = sel.news.iter().position(|p| *seen == format!("{} {}", p.date, p.title));
        sel.unread = known.unwrap_or(1);
        if sel.tab == Tab::News && *seen != newest {
            *seen = newest;
            if !st.scripted {
                if let Err(e) = st.settings.save() {
                    st.log.warn(format!("The settings could not be saved: {e:#}"));
                }
            }
        }
    }
    let dt = ui.input(|i| i.stable_dt).min(1.0 / 30.0);
    sel.age += dt;
    sel.window_age += dt;
    sel.offer = st.packages.offer();
    let free = st.modal.is_none() && st.picker.is_none() && !st.packages.open;
    let free = free && !st.preferences_open;
    let act = window(ui, k, &mut sel, &st.packages, &st.settings, settings::now(), free);
    st.selector = Some(sel);
    if let Some(act) = act {
        apply(act, st, ui.ctx());
    }
}

// What the window draws with.

/// One line of text from `pos`, centred on it vertically and cut with an
/// ellipsis at `width`.
pub(crate) fn line(ui: &Ui, pos: Pos2, width: f32, text: &str, font: FontId, color: Color32) {
    let mut job = egui::text::LayoutJob::simple_singleline(text.to_owned(), font, color);
    job.wrap = egui::text::TextWrapping {
        max_width: width.max(0.0),
        max_rows: 1,
        break_anywhere: true,
        overflow_character: Some('…'),
    };
    let galley = ui.painter().layout_job(job);
    let pos = Pos2::new(pos.x, (pos.y - galley.size().y / 2.0).round());
    ui.painter().galley(pos, galley, color);
}

/// A boxed button; the primary one of a view is filled with the selection
/// colour. Returns whether it was clicked.
pub(crate) fn button(ui: &mut Ui, k: &Look, rect: Rect, text: &str, primary: bool, enabled: bool) -> bool {
    icon_button(ui, k, rect, None, text, primary, enabled)
}

/// A button as [`button`], with an icon to the left of its text.
pub(crate) fn icon_button(
    ui: &mut Ui,
    k: &Look,
    rect: Rect,
    glyph_name: Option<&str>,
    text: &str,
    primary: bool,
    enabled: bool,
) -> bool {
    let t = &k.t;
    let sense = if enabled { Sense::click() } else { Sense::hover() };
    // Rows of a list carry buttons of the same text, so the place is part
    // of the id.
    let place = (rect.min.x.round() as i32, rect.min.y.round() as i32);
    let resp = ui.interact(rect, ui.id().with(("selector button", text, place)), sense);
    let hot = ui
        .ctx()
        .animate_bool_with_time(resp.id.with("hot"), enabled && resp.hovered(), secs(ui.ctx(), ANSWER));
    let (fill, color) = match (enabled, primary) {
        (false, _) => (t.header, t.text_dim),
        (true, true) => (mix(t.select, t.select_bright, hot), Color32::WHITE),
        (true, false) => (mix(t.control, t.hover, hot), mix(t.text, t.text_bright, hot)),
    };
    let p = ui.painter();
    p.rect_filled(rect, k.radius(), fill);
    match glyph_name {
        None => {
            p.text(rect.center(), Align2::CENTER_CENTER, text, k.font(), color);
        }
        Some(g) => {
            // The icon and the text together sit in the middle.
            let galley = p.layout_no_wrap(text.to_owned(), k.font(), color);
            let (size, gap) = (16.0, 7.0);
            let left = rect.center().x - (size + gap + galley.size().x) / 2.0;
            let y = rect.center().y;
            glyph(p, k, Pos2::new(left + size / 2.0, y), g, size, color);
            p.galley(Pos2::new(left + size + gap, y - galley.size().y / 2.0), galley, color);
        }
    }
    resp.clicked()
}

fn version() -> String {
    format!("Version {}", env!("CARGO_PKG_VERSION"))
}

/// The part of a picture that fills a frame of another shape: the middle
/// in width, and near the top in height, as texture coordinates.
pub(crate) fn cover_uv(picture: Vec2, frame: Vec2) -> Rect {
    let (p, f) = (picture.x / picture.y.max(1.0), frame.x / frame.y.max(1.0));
    if p > f {
        let w = f / p;
        Rect::from_min_max(Pos2::new(0.5 - w / 2.0, 0.0), Pos2::new(0.5 + w / 2.0, 1.0))
    } else {
        let h = p / f;
        let top = (1.0 - h) * 0.12;
        Rect::from_min_max(Pos2::new(0.0, top), Pos2::new(1.0, top + h))
    }
}

/// The rectangle a picture takes when it is shown whole in a frame.
fn contain_rect(picture: Vec2, frame: Rect) -> Rect {
    let scale = (frame.width() / picture.x.max(1.0)).min(frame.height() / picture.y.max(1.0));
    Rect::from_center_size(frame.center(), (picture * scale).round())
}

pub(crate) const WHOLE: Rect = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0));

/// The picture that stands for a project: its icon, shown whole, else the
/// picture of its last saved scene, filling the frame, else a plain mark.
/// `lit` is 0 at rest and 1 under the pointer or when chosen.
pub(crate) fn project_picture(
    ui: &Ui,
    k: &Look,
    sel: &mut Selector,
    entry: &Entry,
    rect: Rect,
    round: CornerRadius,
    lit: f32,
) {
    let t = &k.t;
    ui.painter().rect_filled(rect, round, t.input);
    let texture = match (&entry.picture, entry.missing) {
        (Some(file), false) => sel.thumb(ui.ctx(), file),
        _ => None,
    };
    let tint = mix(Color32::from_gray(214), Color32::WHITE, lit);
    match texture {
        Some(texture) if entry.icon => {
            let fit = contain_rect(texture.size_vec2(), rect.shrink((rect.height() * 0.08).round()));
            ui.painter().image(texture.id(), fit, WHOLE, tint);
        }
        Some(texture) => {
            let uv = cover_uv(texture.size_vec2(), rect.size());
            let filled = egui::epaint::RectShape::filled(rect, round, tint);
            ui.painter().add(filled.with_texture(texture.id(), uv));
        }
        None => {
            let (mark, color) = if entry.missing {
                (icon::WARNING, t.accent)
            } else {
                (icon::CUBE, mix(t.border, t.hover, lit))
            };
            let size = (rect.height() * 0.3).clamp(14.0, 44.0);
            glyph(ui.painter(), k, rect.center(), mark, size, color);
        }
    }
}

/// How far a tile or a row is under the pointer and how far it is chosen,
/// each 0 to 1, eased over a moment.
pub(crate) fn answer(ui: &Ui, id: egui::Id, hovered: bool, on: bool) -> (f32, f32) {
    let ctx = ui.ctx();
    let time = secs(ctx, ANSWER);
    (
        ctx.animate_bool_with_time(id.with("hover"), hovered, time),
        ctx.animate_bool_with_time(id.with("chosen"), on, time),
    )
}

/// The keys of the File menu that make and open projects.
fn shortcuts(ui: &Ui, sel: &mut Selector) -> Option<Act> {
    use egui::{Key, Modifiers};
    if ui.ctx().input_mut(|i| i.consume_key(Modifiers::COMMAND, Key::N)) {
        sel.show_tab(Tab::New);
    }
    let open = ui.ctx().input_mut(|i| i.consume_key(Modifiers::COMMAND, Key::O));
    open.then_some(Act::OpenOther)
}

/// The keys of the recent projects: the arrows move the selection, by
/// `columns` up and down; Enter opens it.
fn keys(ui: &Ui, sel: &mut Selector, shown: &[usize], columns: usize) -> Option<Act> {
    use egui::Key;
    let ctx = ui.ctx();
    let typing = ctx.egui_wants_keyboard_input();
    let mut step = 0isize;
    ctx.input(|i| {
        if i.key_pressed(Key::ArrowDown) {
            step += columns as isize;
        }
        if i.key_pressed(Key::ArrowUp) {
            step -= columns as isize;
        }
        if columns > 1 && !typing {
            step += isize::from(i.key_pressed(Key::ArrowRight));
            step -= isize::from(i.key_pressed(Key::ArrowLeft));
        }
    });
    if step != 0 && !shown.is_empty() {
        let at = sel.selected.and_then(|s| shown.iter().position(|i| *i == s));
        let to = match at {
            Some(at) => (at as isize + step).clamp(0, shown.len() as isize - 1) as usize,
            None => 0,
        };
        sel.selected = Some(shown[to]);
    }
    if ctx.input(|i| i.key_pressed(Key::Enter)) {
        return sel
            .chosen()
            .filter(|e| !e.missing)
            .map(|e| Act::Open(e.root.clone(), Arrive::Last));
    }
    None
}

/// The menu of a project under the right mouse button.
pub(crate) fn entry_menu(resp: &egui::Response, entry: &Entry, act: &mut Option<Act>) {
    resp.context_menu(|ui| entry_items(ui, entry, act));
}

/// What a project's menu holds.
pub(crate) fn entry_items(ui: &mut Ui, entry: &Entry, act: &mut Option<Act>) {
    let mut item = |ui: &mut Ui, enabled: bool, text: &str, chosen: Act| {
        if ui.add_enabled(enabled, egui::Button::new(text)).clicked() {
            *act = Some(chosen);
            ui.close();
        }
    };
    item(ui, !entry.missing, "Open", Act::Open(entry.root.clone(), Arrive::Last));
    ui.separator();
    item(ui, !entry.missing, "Set icon", Act::SetIcon(entry.root.clone()));
    if entry.icon {
        item(ui, true, "Remove icon", Act::ClearIcon(entry.root.clone()));
    }
    ui.separator();
    item(ui, true, "Remove from the list", Act::Remove(entry.root.clone()));
}

/// What a list says when it has nothing to show.
fn nothing(ui: &Ui, k: &Look, sel: &Selector, rect: Rect) {
    let t = &k.t;
    let title = if sel.entries.is_empty() {
        "No projects yet".to_owned()
    } else {
        format!("No project matches \"{}\"", sel.search.trim())
    };
    let c = Pos2::new(rect.center().x, rect.top() + (rect.height() * 0.4).min(120.0));
    ui.painter()
        .text(c, Align2::CENTER_CENTER, title, k.bold(k.d.text + 1.0), t.text);
}

/// A scrolling column in `rect`, `height` tall inside. The content gets
/// the rectangle its rows are laid out in.
pub(crate) fn scroll(ui: &mut Ui, rect: Rect, id: &str, height: f32, content: impl FnOnce(&mut Ui, Rect)) {
    let mut child = ui.new_child(UiBuilder::new().max_rect(rect));
    egui::ScrollArea::vertical()
        .id_salt(id)
        .auto_shrink([false, false])
        .show(&mut child, |ui| {
            let (inner, _) = ui.allocate_exact_size(Vec2::new(rect.width(), height), Sense::hover());
            content(ui, inner);
        });
}

// The window, after Unreal's project browser: a column chooses between
// the recent projects and a new one; the recent projects are tiles or rows;
// what is chosen is named along the foot, by the button that opens it.

const SIDE: f32 = 208.0;
const SIDE_FOLDED: f32 = 84.0;
/// A window narrower than this folds the side column by itself.
const NARROW: f32 = 960.0;
const HEAD: f32 = 64.0;
const FOOT: f32 = 64.0;
const GAP: f32 = 12.0;
/// The least width of a tile; its picture has the shape of a screen.
const TILE_MIN: f32 = 240.0;
const CAPTION: f32 = 50.0;
const ROW: f32 = 58.0;

/// How far something has come in, 0 to 1, `age` seconds after it showed.
fn arrival(ui: &Ui, age: f32) -> f32 {
    let time = secs(ui.ctx(), APPEAR);
    if time <= 0.0 || age >= time {
        return 1.0;
    }
    ui.ctx().request_repaint();
    ease_out(age / time)
}

#[allow(clippy::too_many_arguments)]
fn window(
    ui: &mut Ui,
    k: &Look,
    sel: &mut Selector,
    packages: &Packages,
    settings: &Settings,
    now: u64,
    free: bool,
) -> Option<Act> {
    let t = &k.t;
    let full = ui.max_rect();
    let mut act = None;

    let narrow = full.width() < NARROW;
    let folded = if narrow { !sel.unfolded } else { settings.side_folded };
    let fold = ui.ctx().animate_bool_with_time_and_easing(
        ui.id().with("side fold"),
        folded,
        secs(ui.ctx(), FOLD),
        egui::emath::easing::cubic_in_out,
    );
    let edge = full.left() + egui::lerp(SIDE..=SIDE_FOLDED, fold).round();
    let side = full.with_max_x(edge);
    let main = full.with_min_x(edge);
    let head = Rect::from_min_size(main.min, Vec2::new(main.width(), HEAD));
    let foot = Rect::from_min_max(Pos2::new(main.left(), main.bottom() - FOOT), main.max);
    let body = Rect::from_min_max(head.left_bottom(), foot.right_top());
    ui.painter().rect_filled(main, 0.0, t.panel);
    // The window's content fades in when it shows.
    let shown = arrival(ui, sel.window_age);
    ui.set_opacity(shown);
    let mascot = settings.mascot.shown();
    match side_column(ui, k, sel, side, fold, mascot) {
        Some(Go::Tab(tab)) => sel.show_tab(tab),
        Some(Go::Act(does)) => act = Some(does),
        Some(Go::Fold) if narrow => sel.unfolded = folded,
        Some(Go::Fold) => act = Some(Act::Fold(!folded)),
        None => {}
    }
    if free && act.is_none() {
        act = shortcuts(ui, sel);
    }

    // The open part comes in with a fade and a slight rise.
    let come = arrival(ui, sel.age);
    let mut part = ui.new_child(UiBuilder::new().max_rect(main));
    part.multiply_opacity(come);
    let rise = Vec2::new(0.0, ((1.0 - come) * 10.0).round());
    if sel.tab == Tab::Home {
        let more = crate::home::page(&mut part, k, main, full.width(), sel, now, mascot);
        return act.or(more);
    }
    hair_h(
        part.painter(),
        head.left(),
        head.right(),
        head.bottom() - 1.0,
        t.divider,
    );
    if sel.tab != Tab::News {
        part.painter().rect_filled(foot, 0.0, t.header);
        hair_h(part.painter(), foot.left(), foot.right(), foot.top(), t.divider);
    }
    part.painter().text(
        Pos2::new(head.left() + 20.0, head.center().y),
        Align2::LEFT_CENTER,
        match sel.tab {
            Tab::Home => "Home",
            Tab::Content => "Content",
            Tab::News => "News",
            Tab::Recent => "Projects",
            Tab::New => "New project",
        },
        k.bold(19.0),
        t.text_bright,
    );
    let more = match sel.tab {
        Tab::Home => None,
        Tab::Recent => recent_part(
            &mut part,
            k,
            sel,
            settings.project_view,
            now,
            free,
            head,
            body,
            foot,
            rise,
        ),
        Tab::Content => content_part(&mut part, k, sel, packages, free, body, foot),
        Tab::News => {
            let area = main.with_min_y(head.bottom());
            crate::landing::news(&mut part, k, area, sel, now)
        }
        Tab::New => new_part(&mut part, k, sel, free, body, foot, rise),
    };
    act.or(more)
}

/// What a click in the side column asks for.
enum Go {
    Tab(Tab),
    Act(Act),
    Fold,
}

/// An entry of the side column. Folded it is its icon over `short`.
struct Nav<'a> {
    icon: &'a str,
    filled: bool,
    tint: Option<Color32>,
    text: &'a str,
    short: &'a str,
    /// The keys that do the same, or what a click does.
    end: &'a str,
    on: bool,
}

/// Something to tell, above the preferences.
struct Notice<'a> {
    icon: &'a str,
    color: Color32,
    text: String,
    short: &'a str,
    /// How far it is, for one under way.
    fraction: Option<f32>,
    retry: bool,
    why: Option<&'a str>,
    go: Option<Go>,
}

const NAV: f32 = 36.0;
const FOLD: f32 = 0.2;

fn notices(sel: &Selector) -> Vec<Notice<'_>> {
    let notice = |icon, color: u32, text: String, short, go| {
        let [_, r, g, b] = color.to_be_bytes();
        Notice {
            icon,
            color: Color32::from_rgb(r, g, b),
            text,
            short,
            fraction: None,
            retry: false,
            why: None,
            go: Some(go),
        }
    };
    let (blue, green, yellow, red) = (0x5cb4ff, 0x46c98a, 0xf2b53c, 0xf0655f);
    let mut list = Vec::new();
    if let Some(update) = &sel.update {
        let install = Go::Act(Act::InstallUpdate);
        let version = &update.version;
        list.push(match &sel.updating {
            None => notice(
                icon::DOWNLOAD_SIMPLE,
                blue,
                format!("Update to {version}"),
                "Update",
                install,
            ),
            Some(Update::Ready) => {
                let text = "Restart to update".to_owned();
                notice(icon::ARROWS_CLOCKWISE, green, text, "Restart", install)
            }
            Some(Update::Loading(part)) => Notice {
                fraction: Some(*part),
                go: None,
                ..notice(
                    icon::DOWNLOAD_SIMPLE,
                    blue,
                    format!("Downloading {version}"),
                    "Update",
                    install,
                )
            },
            Some(Update::Failed(why)) => Notice {
                retry: true,
                why: Some(why),
                ..notice(icon::X_CIRCLE, red, "Update failed".to_owned(), "Failed", install)
            },
        });
    }
    if let Some(busy) = &sel.offer.busy {
        let go = Go::Tab(Tab::Content);
        list.push(notice(icon::DOWNLOAD_SIMPLE, blue, busy.clone(), "Content", go));
    } else if let (None, false, Some(_)) = (&sel.game, sel.offer.starter, sel.offer.download) {
        let (text, go) = ("Get Starter Content".to_owned(), Go::Act(Act::GetStarter));
        list.push(notice(icon::DOWNLOAD_SIMPLE, blue, text, "Content", go));
    }
    if sel.game_missing {
        let (text, go) = ("Koikatsu not found".to_owned(), Go::Tab(Tab::Content));
        list.push(notice(icon::WARNING, yellow, text, "Koikatsu", go));
    }
    list
}

/// The column that chooses what the window shows. `fold` runs from 0,
/// where its entries are rows, to 1, where they are icons over a word.
fn side_column(ui: &mut Ui, k: &Look, sel: &Selector, side: Rect, fold: f32, mascot: Mascot) -> Option<Go> {
    const RULE: Color32 = Color32::from_rgb(0x2b, 0x2b, 0x2b);
    let mut go = None;
    ui.painter().rect_filled(side, 0.0, Color32::from_rgb(0x17, 0x17, 0x17));
    let tall = if side.height() + 32.0 >= 640.0 { 58.0 } else { 51.0 };
    // An entry's place, `row` rows and `icon` icons below the top.
    let place = |row: f32, icon: f32| {
        let open = Rect::from_min_size(Pos2::new(side.left() + 12.0, row), Vec2::new(SIDE - 24.0, NAV));
        let closed = Rect::from_min_size(Pos2::new(side.left() + 8.0, icon), Vec2::new(SIDE_FOLDED - 16.0, tall));
        open.lerp_towards(&closed, fold)
    };
    let top = side.top() + 10.0;
    let tabs = [
        (icon::HOUSE, "Home", Tab::Home),
        (icon::SQUARES_FOUR, "Projects", Tab::Recent),
        (icon::CUBE, "Content", Tab::Content),
        (icon::NEWSPAPER, "News", Tab::News),
    ];
    let mut at = 0.0;
    for (sign, text, tab) in tabs {
        let on = sel.tab == tab;
        let entry = Nav {
            tint: on.then(|| crate::brand::colors(mascot).0),
            ..Nav::new(sign, text, on)
        };
        if nav(ui, k, place(top + at * NAV, top + at * tall), fold, &entry).clicked() {
            go = Some(Go::Tab(tab));
        }
        at += 1.0;
    }
    let learn = Nav::new(icon::BOOK_OPEN, "Learn", false);
    if nav(ui, k, place(top + at * NAV, top + at * tall), fold, &learn).clicked() {
        go = Some(Go::Act(Act::OpenUrl(GUIDE.to_owned())));
    }
    at += 1.0;

    // Folded, making and opening a project step aside when a notice needs
    // their place; the keys still do both.
    let notices = notices(sel);
    let fits = 37.0 + (9 + notices.len()) as f32 * tall <= side.height();
    let shown = if fits { 1.0 } else { 1.0 - fold };
    if shown > 0.0 {
        let rule = place(top + at * NAV, top + at * tall).top() + 10.0;
        let (left, right) = (side.left() + egui::lerp(16.0..=12.0, fold), side.right() - 16.0);
        let full = ui.opacity();
        ui.multiply_opacity(shown);
        hair_h(ui.painter(), left, right + 4.0 * fold, rule, RULE);
        let below = |n: f32| place(top + (at + n) * NAV + 21.0, top + (at + n) * tall + 21.0);
        let new = Nav {
            // The filled plus is a plus in a square.
            filled: false,
            short: "New",
            end: "Ctrl+N",
            ..Nav::new(icon::PLUS, "New project", sel.tab == Tab::New)
        };
        let open = Nav {
            short: "Open",
            end: "Ctrl+O",
            ..Nav::new(icon::FOLDER_OPEN, "Open project", false)
        };
        if nav(ui, k, below(0.0), fold, &new).clicked() {
            go = Some(Go::Tab(Tab::New));
        }
        if nav(ui, k, below(1.0), fold, &open).clicked() {
            go = Some(Go::Act(Act::OpenOther));
        }
        ui.set_opacity(full);
    }

    // From the bottom up: the version with the sign that folds, the
    // preferences, and what there is to tell.
    let bottom = side.bottom() - 6.0;
    let last = place(bottom - 35.0, bottom - tall);
    if fold_row(ui, k, last, fold) {
        go = Some(Go::Fold);
    }
    let above = |n: f32| place(bottom - 34.0 - n * NAV, bottom - (n + 1.0) * tall);
    let preferences = Nav::new(icon::GEAR, "Preferences", false);
    if nav(ui, k, above(1.0), fold, &preferences).clicked() {
        go = Some(Go::Act(Act::Preferences));
    }
    let count = notices.len();
    for (n, notice) in notices.into_iter().enumerate() {
        let rect = above((count - n) as f32 + 1.0);
        let entry = Nav {
            filled: true,
            tint: Some(notice.color),
            short: notice.short,
            end: if notice.retry { "Retry" } else { "" },
            ..Nav::new(notice.icon, &notice.text, false)
        };
        let resp = nav(ui, k, rect, fold, &entry);
        let open = (1.0 - 2.0 * fold).max(0.0);
        match notice.fraction {
            Some(part) => {
                let left = rect.left() + 43.0;
                let bar = Rect::from_min_max(
                    Pos2::new(left, rect.bottom() - 7.0),
                    Pos2::new((rect.right() - 12.0).max(left), rect.bottom() - 4.0),
                );
                let done = bar.with_max_x(bar.left() + bar.width() * part);
                ui.painter()
                    .rect_filled(bar, 1.5, Color32::from_gray(0x33).gamma_multiply(open));
                ui.painter().rect_filled(done, 1.5, k.t.select.gamma_multiply(open));
            }
            None if !notice.retry => {
                let color = Color32::from_gray(0x7d).gamma_multiply(open);
                let at = Pos2::new(rect.right() - 18.5, rect.center().y);
                glyph(ui.painter(), k, at, icon::CARET_RIGHT, 13.0, color);
            }
            None => {}
        }
        if resp.clicked() {
            go = notice.go.or(go);
        }
        if let Some(why) = notice.why {
            resp.on_hover_text(why);
        }
    }
    go
}

/// Where Learn leads.
const GUIDE: &str = "https://github.com/Mihnea8848/renkatsu#usage";

impl<'a> Nav<'a> {
    fn new(icon: &'a str, text: &'a str, on: bool) -> Nav<'a> {
        Nav {
            icon,
            filled: on,
            tint: None,
            text,
            short: text,
            end: "",
            on,
        }
    }
}

fn nav(ui: &mut Ui, k: &Look, rect: Rect, fold: f32, entry: &Nav) -> egui::Response {
    let resp = ui.interact(rect, ui.id().with(("side", entry.icon, entry.short)), Sense::click());
    let (hover, on) = answer(ui, resp.id, resp.hovered(), entry.on);
    let p = ui.painter();
    let field = mix(Color32::TRANSPARENT, Color32::from_gray(0x24), hover);
    p.rect_filled(rect, 4.0, mix(field, Color32::from_gray(0x2d), on));
    let color = mix(Color32::from_gray(0xc4), Color32::WHITE, on.max(0.6 * hover));
    let half = rect.height() / 2.0;
    let middle = rect.center();
    let at = Pos2::new(
        egui::lerp(rect.left() + 21.5..=middle.x, fold),
        middle.y - egui::lerp(0.0..=10.5, fold),
    );
    let size = egui::lerp(18.0..=22.0, fold).round();
    let font = if entry.filled { k.filled(size) } else { k.icons(size) };
    p.text(at, Align2::CENTER_CENTER, entry.icon, font, entry.tint.unwrap_or(color));

    let open = (1.0 - 2.0 * fold).max(0.0);
    if open > 0.0 {
        let font = if entry.on {
            k.bold(13.0)
        } else {
            FontId::new(13.0, k.font().family)
        };
        let end = Pos2::new(rect.right() - 12.0, rect.top() + half);
        let quiet = if entry.end == "Retry" {
            Color32::from_rgb(0x6a, 0xb6, 0xff)
        } else {
            Color32::from_gray(0x98)
        };
        let font_end = FontId::new(11.5, k.font().family);
        let end = p.text(
            end,
            Align2::RIGHT_CENTER,
            entry.end,
            font_end,
            quiet.gamma_multiply(open),
        );
        let left = rect.left() + 43.0;
        let color = color.gamma_multiply(open);
        line(
            ui,
            Pos2::new(left, rect.top() + half),
            end.left() - 4.0 - left,
            entry.text,
            font,
            color,
        );
    }
    let closed = (2.0 * fold - 1.0).max(0.0);
    if closed > 0.0 {
        let at = Pos2::new(middle.x, middle.y + 14.0);
        let font = FontId::new(11.0, k.font().family);
        let color = mix(Color32::from_gray(0xb5), Color32::WHITE, on.max(0.6 * hover));
        ui.painter().text(
            at,
            Align2::CENTER_CENTER,
            entry.short,
            font,
            color.gamma_multiply(closed),
        );
    }
    resp
}

/// The last row: the version, and the sign that folds the column. Folded
/// it is the sign alone. Returns whether the sign was clicked.
fn fold_row(ui: &mut Ui, k: &Look, rect: Rect, fold: f32) -> bool {
    let middle = Pos2::new(
        egui::lerp(rect.right() - 23.0..=rect.center().x, fold),
        rect.center().y - egui::lerp(0.0..=10.5, fold),
    );
    let hit = Rect::from_center_size(middle, Vec2::splat(30.0));
    let hit = if fold > 0.5 { rect } else { hit };
    let resp = ui.interact(hit, ui.id().with("fold"), Sense::click());
    let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
    let field = mix(Color32::TRANSPARENT, Color32::from_gray(0x24), hover);
    ui.painter().rect_filled(hit, 4.0, field);
    let open = (1.0 - 2.0 * fold).max(0.0);
    let p = ui.painter();
    p.text(
        Pos2::new(rect.left() + 12.0, rect.center().y),
        Align2::LEFT_CENTER,
        version(),
        FontId::new(11.5, k.font().family),
        Color32::from_gray(0x98).gamma_multiply(open),
    );
    let closed = (2.0 * fold - 1.0).max(0.0);
    let color = Color32::from_gray(0xb5).gamma_multiply(closed);
    let at = Pos2::new(middle.x, rect.center().y + 14.0);
    p.text(
        at,
        Align2::CENTER_CENTER,
        "Expand",
        FontId::new(11.0, k.font().family),
        color,
    );

    // A window with a column, and an arrow that points where it goes.
    let stroke = Stroke::new(1.4, mix(Color32::from_gray(0xc0), Color32::WHITE, hover));
    let frame = Rect::from_center_size(middle, Vec2::new(17.0, 14.0));
    p.rect_stroke(frame, 2.0, stroke, StrokeKind::Middle);
    let x = frame.left() + 6.1;
    p.line_segment([Pos2::new(x, frame.top()), Pos2::new(x, frame.bottom())], stroke);
    let turn = 1.0 - 2.0 * fold;
    let arrow = [(1.3, -2.4), (-1.3, 0.0), (1.3, 2.4)].map(|(x, y)| middle + Vec2::new(3.3 + x * turn, y));
    p.add(egui::Shape::line(arrow.to_vec(), stroke));
    resp.clicked()
}

/// The packages, then the folders of the games characters are read from.
fn content_part(
    ui: &mut Ui,
    k: &Look,
    sel: &Selector,
    packages: &Packages,
    free: bool,
    body: Rect,
    foot: Rect,
) -> Option<Act> {
    let t = &k.t;
    let area = body.shrink2(Vec2::new(20.0, 0.0));
    let title = |ui: &Ui, y: f32, text: &str| {
        let at = Pos2::new(area.left(), y);
        ui.painter()
            .text(at, Align2::LEFT_CENTER, text, k.bold(15.0), t.text_bright);
    };
    title(ui, area.top() + 26.0, "Packages");
    let free = free && !packages.busy();
    let (end, listed) = packages::list(ui, k, packages, area.with_min_y(area.top() + 46.0), free);
    let ask = packages::foot(ui, k, packages, foot, free).or(listed);
    let mut act = ask.map(Act::Packages);

    title(ui, end + 36.0, "Games");
    let row = Rect::from_min_size(
        Pos2::new(area.left(), end + 56.0),
        Vec2::new(area.width(), packages::ROW),
    );
    if game_row(ui, k, row, "Koikatsu", sel.game.as_deref(), free) {
        act = Some(Act::ChooseGame);
    }
    if let Some(problem) = &sel.problem {
        let at = Pos2::new(area.left() + 12.0, row.bottom() + 18.0);
        line(ui, at, area.width() - 24.0, problem, k.font(), t.accent);
    }
    act
}

/// A game with the folder it is read from. Returns whether another folder
/// is wanted.
fn game_row(ui: &mut Ui, k: &Look, rect: Rect, name: &str, folder: Option<&Path>, free: bool) -> bool {
    let t = &k.t;
    let y = rect.center().y;
    hair_h(ui.painter(), rect.left(), rect.right(), rect.top(), t.line);
    hair_h(ui.painter(), rect.left(), rect.right(), rect.bottom(), t.line);
    line(
        ui,
        Pos2::new(rect.left() + 12.0, y),
        100.0,
        name,
        k.font(),
        t.text_bright,
    );
    let browse = Rect::from_min_size(Pos2::new(rect.right() - 86.0, y - 14.0), Vec2::new(78.0, 28.0));
    let field = Rect::from_min_max(
        Pos2::new(rect.left() + 120.0, browse.top()),
        Pos2::new(browse.left() - 6.0, browse.bottom()),
    );
    boxed(ui.painter(), field, k.radius(), t.input, t.border);
    let (text, color) = match folder {
        Some(folder) => (shown_path(folder), t.text),
        None => ("Optional".to_owned(), t.text_dim),
    };
    let at = Pos2::new(field.left() + 10.0, y);
    line(ui, at, field.width() - 20.0, &text, k.font(), color);
    button(ui, k, browse, "Browse", false, free)
}

/// The two cells that choose between tiles and rows.
fn view_toggle(ui: &mut Ui, k: &Look, right: f32, y: f32, view: ProjectView) -> Option<ProjectView> {
    let t = &k.t;
    let size = Vec2::new(28.0, k.field());
    let frame = Rect::from_min_size(
        Pos2::new(right - size.x * 2.0, y - size.y / 2.0),
        Vec2::new(size.x * 2.0, size.y),
    );
    boxed(ui.painter(), frame, k.radius(), t.input, t.border);
    let mut chosen = None;
    for (n, (which, mark, tip)) in [
        (ProjectView::Grid, icon::SQUARES_FOUR, "Show as tiles"),
        (ProjectView::List, icon::LIST, "Show as a list"),
    ]
    .into_iter()
    .enumerate()
    {
        let cell = Rect::from_min_size(frame.min + Vec2::new(n as f32 * size.x, 0.0), size);
        let resp = ui
            .interact(cell, ui.id().with(("view", n)), Sense::click())
            .on_hover_text(tip);
        let (hover, on) = answer(ui, resp.id, resp.hovered(), view == which);
        let inner = cell.shrink(2.0);
        ui.painter().rect_filled(
            inner,
            k.radius() - 1.0,
            mix(Color32::TRANSPARENT, t.control, on.max(hover * 0.6)),
        );
        let color = mix(mix(t.text_dim, t.text, hover), t.text_bright, on);
        glyph(ui.painter(), k, cell.center(), mark, 15.0, color);
        if resp.clicked() && view != which {
            chosen = Some(which);
        }
    }
    chosen
}

#[allow(clippy::too_many_arguments)]
fn recent_part(
    ui: &mut Ui,
    k: &Look,
    sel: &mut Selector,
    view: ProjectView,
    now: u64,
    free: bool,
    head: Rect,
    body: Rect,
    foot: Rect,
    rise: Vec2,
) -> Option<Act> {
    let t = &k.t;
    let mut act = view_toggle(ui, k, head.right() - 20.0, head.center().y, view).map(Act::View);
    let search = Rect::from_min_size(
        Pos2::new(
            head.right() - 20.0 - 56.0 - 10.0 - 230.0,
            head.center().y - k.field() / 2.0,
        ),
        Vec2::new(230.0, k.field()),
    );
    let mut child = ui.new_child(UiBuilder::new().max_rect(search));
    widgets::search(&mut child, k, &mut sel.search, "Search", search.width());

    let shown = sel.shown();
    let area = body.shrink2(Vec2::new(20.0, 0.0));
    let columns = (((area.width() + GAP) / (TILE_MIN + GAP)).floor() as usize).max(1);
    if free && act.is_none() {
        act = keys(ui, sel, &shown, if view == ProjectView::Grid { columns } else { 1 });
    }
    if shown.is_empty() {
        nothing(ui, k, sel, body);
    }
    // The two views cross over when the user changes between them.
    let list = ui.ctx().animate_bool_with_time_and_easing(
        ui.id().with("project view"),
        view == ProjectView::List,
        secs(ui.ctx(), CROSS),
        egui::emath::easing::cubic_out,
    );
    for (opacity, is_list) in [(1.0 - list, false), (list, true)] {
        if opacity <= 0.0 {
            continue;
        }
        let mut layer = ui.new_child(
            UiBuilder::new()
                .max_rect(area.translate(rise))
                .id_salt(("view", is_list)),
        );
        layer.set_clip_rect(body.intersect(ui.clip_rect()));
        layer.multiply_opacity(opacity);
        let rect = area.translate(rise);
        let more = if is_list {
            rows(&mut layer, k, sel, &shown, now, rect)
        } else {
            tiles(&mut layer, k, sel, &shown, now, rect, columns)
        };
        // Only the view that is coming in is acted on.
        if (opacity >= 0.5) && more.is_some() {
            act = more;
        }
    }

    // The foot names what is chosen, by the button that opens it.
    let y = foot.center().y;
    let button_size = Vec2::new(104.0, 30.0);
    let open = Rect::from_min_size(
        Pos2::new(foot.right() - 20.0 - button_size.x, y - button_size.y / 2.0),
        button_size,
    );
    let chosen = sel.chosen().cloned();
    let mut text_right = open.left() - 16.0;
    if let Some(entry) = &chosen {
        if entry.missing {
            let remove = Rect::from_min_size(
                Pos2::new(open.left() - 10.0 - 150.0, open.top()),
                Vec2::new(150.0, button_size.y),
            );
            text_right = remove.left() - 16.0;
            if button(ui, k, remove, "Remove from the list", false, true) {
                act = Some(Act::Remove(entry.root.clone()));
            }
        }
        let x = foot.left() + 20.0;
        let w = text_right - x;
        let (second, color) = match (&sel.problem, entry.missing) {
            (Some(problem), _) => (problem.clone(), t.accent),
            (None, true) => (
                format!("No project is at {} any more", shown_path(&entry.root)),
                t.accent,
            ),
            (None, false) => (shown_path(&entry.root), t.text_dim),
        };
        line(
            ui,
            Pos2::new(x, y - 9.0),
            w,
            &entry.name,
            k.bold(k.d.text),
            t.text_bright,
        );
        line(ui, Pos2::new(x, y + 9.0), w, &second, k.small(), color);
    } else if let Some(problem) = &sel.problem {
        line(
            ui,
            Pos2::new(foot.left() + 20.0, y),
            text_right - foot.left() - 20.0,
            problem,
            k.font(),
            t.accent,
        );
    }
    let can_open = chosen.as_ref().is_some_and(|e| !e.missing);
    if button(ui, k, open, "Open", true, can_open) {
        act = chosen.map(|e| Act::Open(e.root, Arrive::Last));
    }
    act
}

/// What a click, a double click and the right button do on a project.
fn entry_clicks(resp: &egui::Response, sel: &mut Selector, index: usize, entry: &Entry, act: &mut Option<Act>) {
    if resp.clicked() || resp.secondary_clicked() {
        sel.selected = Some(index);
        sel.problem = None;
    }
    if resp.double_clicked() && !entry.missing {
        *act = Some(Act::Open(entry.root.clone(), Arrive::Last));
    }
    entry_menu(resp, entry, act);
}

/// The recent projects as tiles: the picture, then the name over what the
/// project holds and when it was last opened.
fn tiles(
    ui: &mut Ui,
    k: &Look,
    sel: &mut Selector,
    shown: &[usize],
    now: u64,
    area: Rect,
    columns: usize,
) -> Option<Act> {
    let t = &k.t;
    let mut act = None;
    let width = ((area.width() + GAP) / columns as f32).floor() - GAP;
    let tile = Vec2::new(width, (width * 9.0 / 16.0).round() + CAPTION);
    let height = 16.0 + shown.len().div_ceil(columns) as f32 * (tile.y + GAP) + 4.0;
    let entries = sel.entries.clone();
    scroll(ui, area, "project tiles", height, |ui, inner| {
        for (n, index) in shown.iter().copied().enumerate() {
            let entry = &entries[index];
            let cell = Vec2::new((n % columns) as f32, (n / columns) as f32);
            let rect = Rect::from_min_size(
                inner.min + Vec2::new(0.0, 16.0) + cell * (tile + Vec2::splat(GAP)),
                tile,
            );
            if !ui.is_rect_visible(rect) {
                continue;
            }
            let resp = ui.interact(rect, ui.id().with(("tile", index)), Sense::click());
            entry_clicks(&resp, sel, index, entry, &mut act);
            let (hover, on) = answer(ui, resp.id, resp.hovered(), sel.selected == Some(index));
            let picture = Rect::from_min_max(rect.min, Pos2::new(rect.right(), rect.bottom() - CAPTION));
            let caption = Rect::from_min_max(picture.left_bottom(), rect.max);
            project_picture(ui, k, sel, entry, picture, CornerRadius::ZERO, hover.max(on));
            ui.painter()
                .rect_filled(caption, 0.0, mix(mix(t.control, t.hover, hover), t.select, on));
            let name = mix(
                if entry.missing { t.text_dim } else { t.text_bright },
                Color32::WHITE,
                on,
            );
            let small = mix(t.text_dim, Color32::from_white_alpha(210), on);
            let x = caption.left() + 10.0;
            let w = caption.width() - 20.0;
            line(
                ui,
                Pos2::new(x, caption.top() + 16.0),
                w,
                &entry.name,
                k.bold(k.d.text),
                name,
            );
            let y = caption.top() + 34.0;
            if entry.missing {
                line(
                    ui,
                    Pos2::new(x, y),
                    w,
                    "Missing",
                    k.small(),
                    mix(t.accent, Color32::WHITE, on),
                );
            } else {
                let time = ui
                    .painter()
                    .text(
                        Pos2::new(caption.right() - 10.0, y),
                        Align2::RIGHT_CENTER,
                        ago(now, entry.opened),
                        k.small(),
                        small,
                    )
                    .left();
                line(
                    ui,
                    Pos2::new(x, y),
                    time - 10.0 - x,
                    &contents(entry.scenes, entry.characters),
                    k.small(),
                    small,
                );
            }
            let p = ui.painter();
            p.rect_stroke(
                rect,
                0.0,
                Stroke::new(1.0, t.hover.gamma_multiply(hover * (1.0 - on))),
                StrokeKind::Inside,
            );
            p.rect_stroke(
                rect,
                0.0,
                Stroke::new(2.0, t.select.gamma_multiply(on)),
                StrokeKind::Inside,
            );
        }
    });
    act
}

/// The recent projects as rows: the picture, the name over the folder,
/// then the scenes, the characters and when it was last opened.
fn rows(ui: &mut Ui, k: &Look, sel: &mut Selector, shown: &[usize], now: u64, area: Rect) -> Option<Act> {
    let t = &k.t;
    let mut act = None;
    let columns = Rect::from_min_size(area.min + Vec2::new(0.0, 16.0), Vec2::new(area.width(), 26.0));
    let opened_x = area.right() - 124.0;
    let characters_x = opened_x - 108.0;
    let scenes_x = characters_x - 84.0;
    let picture_size = Vec2::new(80.0, 45.0);
    let name_x = area.left() + 10.0 + picture_size.x + 14.0;
    ui.painter().rect_filled(columns, 0.0, t.header);
    for (x, text) in [
        (name_x, "Name"),
        (scenes_x, "Scenes"),
        (characters_x, "Characters"),
        (opened_x, "Last opened"),
    ] {
        ui.painter().text(
            Pos2::new(x, columns.center().y),
            Align2::LEFT_CENTER,
            text,
            k.small(),
            t.text,
        );
    }
    let list = Rect::from_min_max(columns.left_bottom(), area.max);
    let entries = sel.entries.clone();
    scroll(ui, list, "project rows", shown.len() as f32 * ROW + 4.0, |ui, inner| {
        for (n, index) in shown.iter().copied().enumerate() {
            let entry = &entries[index];
            let rect = Rect::from_min_size(
                inner.min + Vec2::new(0.0, n as f32 * ROW),
                Vec2::new(inner.width(), ROW),
            );
            if !ui.is_rect_visible(rect) {
                continue;
            }
            let resp = ui.interact(rect, ui.id().with(("row", index)), Sense::click());
            entry_clicks(&resp, sel, index, entry, &mut act);
            let (hover, on) = answer(ui, resp.id, resp.hovered(), sel.selected == Some(index));
            let p = ui.painter();
            p.rect_filled(
                rect,
                0.0,
                mix(mix(Color32::TRANSPARENT, t.row_hover, hover), t.select_soft, on),
            );
            p.rect_filled(
                Rect::from_min_max(rect.min, Pos2::new(rect.left() + 2.0, rect.bottom())),
                0.0,
                t.select.gamma_multiply(on),
            );
            hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, t.line);
            let y = rect.center().y;
            let picture = Rect::from_min_size(
                Pos2::new(rect.left() + 10.0, (y - picture_size.y / 2.0).round()),
                picture_size,
            );
            project_picture(ui, k, sel, entry, picture, CornerRadius::ZERO, hover.max(on));
            let name = if entry.missing { t.text_dim } else { t.text_bright };
            let dim = mix(t.text_dim, t.text, on);
            let name_w = scenes_x - name_x - 20.0;
            line(
                ui,
                Pos2::new(name_x, y - 9.0),
                name_w,
                &entry.name,
                k.bold(k.d.text),
                name,
            );
            line(
                ui,
                Pos2::new(name_x, y + 9.0),
                name_w,
                &shown_path(&entry.root),
                k.small(),
                dim,
            );
            if entry.missing {
                line(ui, Pos2::new(scenes_x, y), 200.0, "Missing", k.font(), t.accent);
                continue;
            }
            for (x, text) in [
                (scenes_x, counted(entry.scenes, "scene")),
                (characters_x, counted(entry.characters, "character")),
                (opened_x, ago(now, entry.opened)),
            ] {
                line(ui, Pos2::new(x, y), 120.0, &text, k.font(), dim);
            }
        }
    });
    act
}

#[allow(clippy::too_many_arguments)]
fn new_part(ui: &mut Ui, k: &Look, sel: &mut Selector, free: bool, body: Rect, foot: Rect, rise: Vec2) -> Option<Act> {
    let t = &k.t;
    let mut act = None;
    let top = body.top() + rise.y;
    let x = body.left() + 20.0;
    ui.painter().text(
        Pos2::new(x, top + 26.0),
        Align2::LEFT_CENTER,
        "Start with",
        k.font(),
        t.text,
    );
    let tile = Vec2::new(256.0, 144.0 + CAPTION);
    // Renkatsu-Chan is the default card of the game or of Starter Content:
    // with neither, a template that wants her cannot be chosen.
    let has_default = sel.has_default_character();
    let templates = crate::templates::list();
    let usable = |t: &crate::templates::Template| has_default || !t.wants_default_character();
    if !templates.get(sel.form.template).is_some_and(usable) {
        sel.form.template = templates.iter().position(usable).unwrap_or(0);
    }
    for (n, template) in templates.iter().enumerate() {
        let available = usable(template);
        let rect = Rect::from_min_size(Pos2::new(x + n as f32 * (tile.x + GAP), top + 44.0), tile);
        let sense = if available { Sense::click() } else { Sense::hover() };
        let resp = ui.interact(rect, ui.id().with(("template", n)), sense);
        if resp.clicked() {
            sel.form.template = n;
        }
        let (hover, on) = answer(ui, resp.id, resp.hovered(), sel.form.template == n);
        let picture = Rect::from_min_max(rect.min, Pos2::new(rect.right(), rect.bottom() - CAPTION));
        let caption = Rect::from_min_max(picture.left_bottom(), rect.max);
        ui.painter().rect_filled(picture, 0.0, t.input);
        // The template's own picture; the default card for one that
        // starts with her, as she is the thing itself.
        let shown = match template.preview() {
            Some(preview) => Some(preview),
            None if template.wants_default_character() => sel.default_card(),
            None => None,
        };
        match shown.and_then(|p| sel.thumb(ui.ctx(), &p)) {
            Some(texture) => {
                let uv = cover_uv(texture.size_vec2(), picture.size());
                let tint = mix(Color32::from_gray(214), Color32::WHITE, hover.max(on));
                ui.painter().image(texture.id(), picture, uv, tint);
            }
            None => {
                let color = mix(t.border, t.hover, hover.max(on));
                glyph(ui.painter(), k, picture.center(), template.glyph(), 44.0, color);
            }
        }
        ui.painter()
            .rect_filled(caption, 0.0, mix(mix(t.control, t.hover, hover), t.select, on));
        let w = caption.width() - 20.0;
        let left = caption.left() + 10.0;
        line(
            ui,
            Pos2::new(left, caption.top() + 16.0),
            w,
            &template.name,
            k.bold(k.d.text),
            mix(t.text_bright, Color32::WHITE, on),
        );
        let under = if available {
            template.description.as_str()
        } else {
            "Needs Koikatsu or Starter Content"
        };
        line(
            ui,
            Pos2::new(left, caption.top() + 34.0),
            w,
            under,
            k.small(),
            mix(t.text_dim, Color32::from_white_alpha(210), on),
        );
        ui.painter().rect_stroke(
            rect,
            0.0,
            Stroke::new(2.0, t.select.gamma_multiply(on)),
            StrokeKind::Inside,
        );
        if !available {
            ui.painter().rect_filled(rect, 0.0, Theme::glass(t.panel, 150));
        }
    }
    let below = Pos2::new(x, top + 44.0 + tile.y + 22.0);
    let below_w = body.right() - 20.0 - x;
    line(
        ui,
        below,
        below_w,
        &format!("The project's folder will be {}", shown_path(&sel.form.root())),
        k.small(),
        t.text_dim,
    );
    if let Some(problem) = &sel.form.problem {
        line(ui, below + Vec2::new(0.0, 22.0), below_w, problem, k.font(), t.accent);
    }

    // The foot: the name, the place and the button that makes the project.
    let y = foot.center().y;
    let h = 26.0;
    let label_y = y - 18.0;
    let top = y - 6.0;
    let small = |ui: &Ui, x: f32, text: &str| {
        ui.painter()
            .text(Pos2::new(x, label_y), Align2::LEFT_CENTER, text, k.small(), t.text_dim);
    };
    let create = Rect::from_min_size(
        Pos2::new(foot.right() - 20.0 - 104.0, top - 2.0),
        Vec2::new(104.0, 30.0),
    );
    let browse = Rect::from_min_size(Pos2::new(create.left() - 16.0 - 76.0, top), Vec2::new(76.0, h));
    let name = Rect::from_min_size(Pos2::new(foot.left() + 20.0, top), Vec2::new(220.0, h));
    let place = Rect::from_min_max(
        Pos2::new(name.right() + 12.0, top),
        Pos2::new(browse.left() - 6.0, top + h),
    );
    small(ui, name.left(), "Name");
    small(ui, place.left(), "Location");
    let field = ui.put(
        name,
        egui::TextEdit::singleline(&mut sel.form.name)
            .margin(egui::Margin::symmetric(7, 5))
            .desired_width(name.width()),
    );
    if free && ui.memory(|m| m.focused().is_none()) {
        field.request_focus();
    }
    if field.changed() {
        sel.form.problem = None;
    }
    boxed(ui.painter(), place, k.radius(), t.input, t.border);
    line(
        ui,
        Pos2::new(place.left() + 8.0, place.center().y),
        place.width() - 16.0,
        &shown_path(&sel.form.folder),
        k.font(),
        t.text,
    );
    if button(ui, k, browse, "Browse", false, true) {
        act = Some(Act::Browse);
    }
    let ready = sel.form.ready();
    let entered = free && ready && ui.input(|i| i.key_pressed(egui::Key::Enter));
    if button(ui, k, create, "Create", true, ready) || entered {
        act = Some(Act::Create);
    }
    if free && ui.input(|i| i.key_pressed(egui::Key::Escape)) {
        sel.show_tab(Tab::Recent);
    }
    if free && ui.input_mut(|i| i.consume_key(egui::Modifiers::COMMAND, egui::Key::O)) {
        act = Some(Act::OpenOther);
    }
    act
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::project::Project;
    use crate::scene::Scene;

    /// A folder of its own under the system's temporary folder.
    fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("renkatsu-selector-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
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

    /// Settings that list `Here` (two cards, one scene, a scene picture),
    /// `Bare` and a project that is gone, in that order.
    fn recent(home: &Path) -> Settings {
        let mut here = Project::create(&home.join("Here"), "Here: one").unwrap();
        std::fs::write(home.join("Here/Characters/b.png"), b"").unwrap();
        std::fs::write(home.join("Here/Characters/A.png"), b"").unwrap();
        here.save_scene(&Scene::new()).unwrap();
        let pixels = vec![0u8; (project::THUMBNAIL_SIZE[0] * project::THUMBNAIL_SIZE[1] * 4) as usize];
        here.set_thumbnail(Some(&pixels)).unwrap();
        Project::create(&home.join("Bare"), "Bare").unwrap();
        let mut settings = Settings::default();
        settings.opened_at(&home.join("Gone"), 10);
        settings.opened_at(&home.join("Bare"), 20);
        settings.opened_at(&home.join("Here"), 30);
        settings
    }

    #[test]
    fn recent_projects_are_listed_with_the_missing_ones_marked() {
        let home = scratch("list");
        let settings = recent(&home);
        let list = entries(&settings.recent_projects);
        let brief: Vec<(&str, bool, u64, usize, usize)> = list
            .iter()
            .map(|e| (e.name.as_str(), e.missing, e.opened, e.scenes, e.characters))
            .collect();
        assert_eq!(
            brief,
            [
                ("Here: one", false, 30, 1, 2),
                ("Bare", false, 20, 0, 0),
                ("Gone", true, 10, 0, 0)
            ]
        );
        assert_eq!(contents(1, 2), "1 scene, 2 characters");
        assert_eq!(contents(0, 1), "No scenes, 1 character");
        assert_eq!(counted(0, "character"), "No characters");
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_project_shows_its_icon_else_its_scene_and_never_a_card() {
        let home = scratch("pictures");
        let settings = recent(&home);
        let mut selector = Selector::new(&settings);
        // The scene's picture stands for a project without an icon; a
        // project with cards but neither picture has none.
        assert_eq!(
            selector.entries[0].picture,
            Some(home.join("Here/.renkatsu/thumbnail.png"))
        );
        assert!(!selector.entries[0].icon);
        std::fs::write(home.join("Bare/Characters/card.png"), b"").unwrap();
        selector.refresh(&settings);
        assert_eq!(
            (selector.entries[1].characters, &selector.entries[1].picture),
            (1, &None)
        );
        // The icon comes first once the project has one.
        tiny_png(&home.join("logo.png"));
        project::set_icon_in(&home.join("Here"), Some(&home.join("logo.png"))).unwrap();
        selector.refresh(&settings);
        assert_eq!(selector.entries[0].picture, Some(home.join("Here/Icon.png")));
        assert!(selector.entries[0].icon);
        project::set_icon_in(&home.join("Here"), None).unwrap();
        selector.refresh(&settings);
        assert!(!selector.entries[0].icon);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn pictures_fill_or_fit_their_frames() {
        // A picture of the frame's shape is shown whole.
        assert_eq!(cover_uv(Vec2::new(640.0, 360.0), Vec2::new(256.0, 144.0)), WHOLE);
        // A wider one loses its sides, a taller one mostly its foot.
        let wide = cover_uv(Vec2::new(400.0, 100.0), Vec2::new(100.0, 100.0));
        assert_eq!((wide.left(), wide.right(), wide.height()), (0.375, 0.625, 1.0));
        let tall = cover_uv(Vec2::new(100.0, 200.0), Vec2::new(100.0, 100.0));
        assert_eq!((tall.width(), tall.height()), (1.0, 0.5));
        assert!(tall.top() > 0.0 && tall.top() < 0.25);
        // An icon keeps its shape inside the frame.
        let frame = Rect::from_min_size(Pos2::ZERO, Vec2::new(256.0, 144.0));
        let fit = contain_rect(Vec2::new(512.0, 512.0), frame);
        assert_eq!(fit.size(), Vec2::new(144.0, 144.0));
        assert_eq!(fit.center(), frame.center());
    }

    #[test]
    fn removing_an_entry_takes_it_off_the_settings_and_keeps_the_files() {
        let home = scratch("remove");
        let mut settings = recent(&home);
        let mut selector = Selector::new(&settings);
        assert_eq!(selector.selected, Some(0));
        selector.selected = Some(1);
        selector.remove(&mut settings, &home.join("Gone"));
        assert_eq!(selector.entries.len(), 2);
        assert_eq!(settings.recent_projects.len(), 2);
        // The selection stays on its project.
        assert_eq!(selector.chosen().map(|e| e.name.as_str()), Some("Bare"));
        selector.remove(&mut settings, &home.join("Bare"));
        assert_eq!(selector.chosen().map(|e| e.name.as_str()), Some("Here: one"));
        assert!(Project::exists(&home.join("Bare")));
        // A list of missing projects alone still selects one, to remove it.
        let mut gone = Settings::default();
        gone.opened_at(&home.join("Gone"), 1);
        assert_eq!(Selector::new(&gone).selected, Some(0));
        assert_eq!(Selector::new(&Settings::default()).selected, None);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn the_search_looks_at_names_and_folders() {
        let home = scratch("search");
        let settings = recent(&home);
        let mut selector = Selector::new(&settings);
        assert_eq!(matching(&selector.entries, ""), [0, 1, 2]);
        assert_eq!(matching(&selector.entries, " HERE: "), [0]);
        assert_eq!(matching(&selector.entries, "bare"), [1]);
        assert_eq!(matching(&selector.entries, "renkatsu-selector-search").len(), 3);
        assert!(matching(&selector.entries, "nothing like it").is_empty());
        // The selection follows what the search leaves.
        selector.search = "gone".to_owned();
        assert_eq!(selector.shown(), [2]);
        assert_eq!(selector.selected, Some(2));
        selector.search = "zzz".to_owned();
        assert!(selector.shown().is_empty());
        assert_eq!(selector.selected, None);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn times_read_as_words_and_then_as_dates() {
        let now = 1_794_787_200; // 16 Nov 2026
        assert_eq!(ago(now, 0), "");
        assert_eq!(ago(now, now - 5), "Just now");
        assert_eq!(ago(now, now + 60), "Just now");
        assert_eq!(ago(now, now - 60), "1 minute ago");
        assert_eq!(ago(now, now - 59 * 60), "59 minutes ago");
        assert_eq!(ago(now, now - 3 * 3600), "3 hours ago");
        assert_eq!(ago(now, now - 30 * 3600), "Yesterday");
        assert_eq!(ago(now, now - 3 * 86_400), "3 days ago");
        assert_eq!(ago(now, now - 8 * 86_400), "1 week ago");
        assert_eq!(ago(now, now - 20 * 86_400), "2 weeks ago");
        assert_eq!(ago(now, now - 60 * 86_400), "17 Sep 2026");
        assert_eq!(date(0), "1 Jan 1970");
        assert_eq!(date(951_782_400), "29 Feb 2000");
        assert_eq!(date(now), "16 Nov 2026");
    }

    #[test]
    fn animations_end_where_they_should() {
        assert_eq!((ease_out(0.0), ease_out(1.0), ease_out(7.0)), (0.0, 1.0, 1.0));
        assert!(ease_out(0.5) > 0.5);
        let (a, b) = (Color32::from_rgb(10, 20, 30), Color32::from_rgb(200, 100, 0));
        assert_eq!((mix(a, b, 0.0), mix(a, b, 1.0), mix(a, b, 3.0)), (a, b, b));
    }

    #[test]
    fn the_selector_opens_and_makes_projects_and_the_editor_returns_to_it() {
        let home = scratch("state");
        let settings = recent(&home);
        let mut st = State::new(Project::none(), Scene::new());
        // Nothing here may reach the user's own settings file.
        st.scripted = true;
        st.settings = settings;
        st.show_selector();
        assert!(st.project.is_none() && !st.dirty());
        assert_eq!(st.selector.as_ref().unwrap().entries.len(), 3);
        // Nothing is saved while no project is open.
        assert!(!st.save());

        // A project that is gone stays in the selector, with the reason.
        st.open_or_tell(&home.join("Gone"), &Arrive::Last);
        assert!(st.selector.as_ref().unwrap().problem.is_some());
        st.open_or_tell(&home.join("Here"), &Arrive::Last);
        assert!(st.selector.is_none());
        assert_eq!(st.project.file.name, "Here: one");

        st.show_selector();
        assert!(st.project.is_none() && st.selector.is_some());

        // A blank project starts with the key light alone, in the scene
        // its template names, which is where the game starts.
        st.new_project(&home.join("Empty"), "Empty", 1).unwrap();
        assert!(st.selector.is_none());
        let mut blank = Scene::new();
        blank.name = "Main".to_owned();
        assert_eq!(*st.doc.scene(), blank);
        assert_eq!(st.project.file.scene, "Scenes/Main.rkscene");
        assert_eq!(st.project.file.game.start_scene, "Scenes/Main.rkscene");
        assert!(st.library.characters.is_empty());
        assert!(!st.dirty());
        assert!(Project::exists(&home.join("Empty")));
        // A folder in use is refused, and the project stays open.
        assert!(st.new_project(&home.join("Empty"), "Again", 1).is_err());
        assert_eq!(st.project.file.name, "Empty");

        // What is added to the scene is selected and waits for the camera.
        st.run(crate::state::Command::Add(crate::kinds::Kind::Light));
        assert!(st.focus_pending.is_some());
        assert_eq!(st.focus_pending, st.doc.selected);
        let light = st.doc.selected;
        st.run(crate::state::Command::Duplicate);
        assert!(st.focus_pending.is_some() && st.focus_pending != light);
        assert_eq!(st.focus_pending, st.doc.selected);
        // Leaving the project lets go of it.
        st.show_selector();
        assert_eq!(st.focus_pending, None);
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn the_window_grows_what_it_shows() {
        assert_eq!(zoom(LEAST), 1.0);
        assert_eq!(zoom(WINDOW), 1.0);
        assert_eq!(zoom(Vec2::new(1920.0, 1050.0)), 1.3);
    }

    #[test]
    fn a_project_opens_on_the_scene_a_card_names() {
        let home = scratch("arrive");
        let mut st = State::new(Project::none(), Scene::new());
        st.settings = recent(&home);
        let project = Project::open(&home.join("Here")).unwrap().0;
        let hall = project.create_scene("Scenes", "Hall").unwrap();
        st.show_selector();
        st.open_or_tell(&home.join("Here"), &Arrive::Scene(hall.clone()));
        assert_eq!(st.project.file.scene, hall);
        st.open_or_tell(&home.join("Here"), &Arrive::NewScene);
        assert_ne!(st.project.file.scene, hall);
        st.open_or_tell(&home.join("Here"), &Arrive::Settings);
        assert!(st.project_settings_open);
        std::fs::remove_dir_all(&home).unwrap();
    }

    #[test]
    fn a_new_project_form_names_a_free_folder() {
        let home = scratch("form");
        let form = ProjectForm {
            save_as: false,
            name: "A: b".to_owned(),
            folder: home.clone(),
            template: 0,
            problem: None,
        };
        assert_eq!(form.root(), home.join("A_ b"));
        assert!(form.ready());
        assert!(!ProjectForm {
            name: "  ".to_owned(),
            ..form
        }
        .ready());
        let _ = std::fs::remove_dir_all(&home);
    }
}
