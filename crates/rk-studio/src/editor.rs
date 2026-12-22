// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Story panel, where a project's story files are written.
//!
//! Every file opened stays open with its unsaved changes until the
//! project is left. The files are plain text that other programs may
//! change too, so the open one is compared with the disk now and then.

mod card;
mod find;
mod look;
mod naming;
mod problems;
mod suggest;
mod typing;

use std::collections::BTreeMap;
use std::path::Path;
use std::sync::mpsc::{channel, Receiver, TryRecvError};
use std::time::Duration;

use anyhow::{bail, Context as _, Result};
use egui::text::{CCursor, CCursorRange};
use egui::text_edit::TextEditState;
use egui::{Align2, Key, Modifiers, Pos2, Rect, Sense, Stroke, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;
use rk_script::Registry;

use crate::content;
use crate::kinds::Kind;
use crate::panels::toolbar;
use crate::project::{Project, STORY};
use crate::state::{Look, State};
use crate::widgets::{self, bar_divider, flat_button, glyph, icon_button};

use card::{Card, Paint, Pick};
use find::{Ask, Find};
use look::{Laid, Style};
pub use look::{ScriptColors, SIZE, SIZES};
use naming::{Link, What};
use problems::{Checked, Mark};
use suggest::{Anchors, Tips};

/// A story file's extension.
pub const EXTENSION: &str = "rks";
/// How long the typing rests before the text is checked, in seconds.
const REST: f64 = 0.3;
/// How often the open file is compared with the disk, in seconds.
const LOOK: f64 = 1.0;

/// Whether a file of the project is a story file.
pub fn is_script(rel: &str) -> bool {
    let known = Path::new(rel)
        .extension()
        .is_some_and(|e| e.eq_ignore_ascii_case(EXTENSION));
    known && content::top(rel) == STORY
}

/// The project's story files, by name.
fn scripts(project: &Project) -> Vec<String> {
    let mut folders = vec![STORY.to_owned()];
    folders.extend(content::folders(project, STORY));
    let files = folders.iter().flat_map(|f| content::files(project, f));
    files.filter(|f| is_script(f)).collect()
}

/// Makes a story file in a folder of the story, and gives its place. The
/// first one of a story holds its start.
pub fn create(project: &Project, folder: &str) -> Result<String> {
    if content::top(folder) != STORY {
        bail!("{folder} is not a folder of the story");
    }
    let dir = project.root.join(folder);
    std::fs::create_dir_all(&dir).with_context(|| format!("creating {}", dir.display()))?;
    let text = if scripts(project).is_empty() {
        "label start:\n    \"The story starts here.\"\n    return\n"
    } else {
        ""
    };
    let leaf = content::free_name(&dir, "script", Some(EXTENSION));
    std::fs::write(dir.join(&leaf), text).with_context(|| format!("writing {leaf}"))?;
    Ok(format!("{folder}/{leaf}"))
}

/// The story files being written, and where their panel is.
pub struct Story {
    files: BTreeMap<String, File>,
    /// The file shown, such as `Story/script.rks`.
    open: Option<String>,
    registry: Registry,
    /// What the last check of all the scripts found, how many there were,
    /// and the one that runs.
    checked: Checked,
    checks: usize,
    checking: Option<Receiver<Checked>>,
    /// Find and replace.
    find: Find,
    /// The places left by going to a definition.
    trail: naming::Trail,
    outline: naming::Outline,
    /// Something changed that a check has not seen.
    pub stale: bool,
    pub place: Place,
    /// The panel is asked to go to its place, and to come forward.
    pub asked: bool,
    /// The panel was at an allowed place in the last frame.
    pub placed: bool,
}

/// Where the Story panel is: over the viewport as a tab, or beside it.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Place {
    pub over: bool,
    /// Beside the viewport, to its right.
    pub right: bool,
    /// How much of the width it takes beside the viewport.
    pub share: f32,
}

impl Default for Place {
    fn default() -> Place {
        Place {
            over: false,
            right: false,
            share: 0.5,
        }
    }
}

impl Default for Story {
    fn default() -> Story {
        Story {
            files: BTreeMap::new(),
            open: None,
            registry: Registry::renkatsu(),
            checked: Checked::default(),
            checks: 0,
            checking: None,
            find: Find::default(),
            trail: naming::Trail::default(),
            outline: naming::Outline::default(),
            stale: false,
            place: Place::default(),
            asked: false,
            placed: false,
        }
    }
}

/// A story file being written.
struct File {
    text: String,
    /// The text on the disk, as far as is known.
    saved: String,
    /// The lines end as on Windows on the disk.
    crlf: bool,
    /// What another program wrote over unsaved changes.
    outside: Option<String>,
    looked: f64,
    /// The text as it is drawn.
    laid: Laid,
    /// What is wrong with the text, as of a check.
    marks: Vec<Mark>,
    marked: Option<usize>,
    /// The problem being explained, by where it starts.
    help: Option<Help>,
    /// What can be written at the cursor.
    tips: Tips,
    /// When the text last changed without a check since.
    changed: Option<f64>,
    /// The line the cursor is on, counted from 0.
    line: usize,
    /// A line to go to, counted from 0, and the characters to select if
    /// not the start of the line.
    go: Option<usize>,
    point: Option<(usize, usize)>,
    /// The name under the pointer while Ctrl is held, or in the menu.
    link: Option<Link>,
    /// What was asked about the name at a character.
    asked: Option<(usize, What)>,
}

/// The box that explains a word, beside it.
struct Help {
    /// The characters it is about.
    from: usize,
    to: usize,
    /// Asked for with the keyboard, so it stays without the pointer.
    kept: bool,
    /// What there is to tell was looked up.
    told: bool,
    card: Option<Card>,
    /// Where it was drawn.
    rect: Option<Rect>,
}

impl Help {
    fn new(from: usize, to: usize, kept: bool) -> Help {
        Help {
            from,
            to,
            kept,
            told: false,
            card: None,
            rect: None,
        }
    }
}

/// A file's text with plain line ends, and whether it had those of Windows.
fn plain(text: String) -> (String, bool) {
    if text.contains("\r\n") {
        (text.replace("\r\n", "\n"), true)
    } else {
        (text, false)
    }
}

impl File {
    fn read(path: &Path) -> Result<File> {
        let text = std::fs::read_to_string(path).with_context(|| format!("reading {}", path.display()))?;
        let (text, crlf) = plain(text);
        Ok(File {
            saved: text.clone(),
            text,
            crlf,
            outside: None,
            looked: 0.0,
            laid: Laid::default(),
            marks: Vec::new(),
            marked: None,
            help: None,
            tips: Tips::default(),
            changed: None,
            line: 0,
            go: Some(0),
            point: None,
            link: None,
            asked: None,
        })
    }

    fn unsaved(&self) -> bool {
        self.text != self.saved
    }

    /// Compares the file with the disk. A change made elsewhere is taken
    /// over, unless it would replace unsaved changes. Returns whether the
    /// text changed.
    fn look(&mut self, path: &Path) -> bool {
        let Ok(disk) = std::fs::read_to_string(path) else {
            return false;
        };
        let (disk, crlf) = plain(disk);
        if disk == self.saved {
            self.outside = None;
            return false;
        }
        if self.unsaved() && disk != self.text {
            self.outside = Some(disk);
            return false;
        }
        self.crlf = crlf;
        self.outside = None;
        self.saved = disk.clone();
        let changed = self.text != disk;
        self.text = disk;
        changed
    }

    fn save(&mut self, path: &Path) -> Result<()> {
        self.look(path);
        if self.outside.is_some() {
            bail!("{} was changed by another program", path.display());
        }
        if !self.unsaved() && path.is_file() {
            return Ok(());
        }
        let text = if self.crlf {
            self.text.replace('\n', "\r\n")
        } else {
            self.text.clone()
        };
        if let Some(dir) = path.parent() {
            std::fs::create_dir_all(dir)?;
        }
        std::fs::write(path, text).with_context(|| format!("writing {}", path.display()))?;
        self.saved.clone_from(&self.text);
        Ok(())
    }

    /// The next problem after the cursor's line, from the first one again
    /// after the last.
    fn next_problem(&self, warning: bool) -> Option<&Mark> {
        let marks = || self.marks.iter().filter(|m| m.warning == warning);
        marks().find(|m| m.line > self.line).or_else(|| marks().next())
    }

    fn go_to(&mut self, line: usize, point: usize) {
        self.go = Some(line);
        self.point = Some((point, point));
    }

    /// Goes to some characters and selects them.
    fn show(&mut self, from: usize, to: usize) {
        let before = self.text.chars().take(from);
        self.go = Some(before.filter(|c| *c == '\n').count());
        self.point = Some((from, to));
    }
}

impl Story {
    fn texts(&self) -> BTreeMap<String, String> {
        let files = self.files.iter();
        files.map(|(rel, f)| (rel.clone(), f.text.clone())).collect()
    }

    fn take(&mut self, checked: Checked) {
        self.checked = checked;
        self.checks += 1;
    }

    /// Checks all the scripts and waits for it.
    pub fn check(&mut self, project: &Project) {
        self.stale = false;
        self.checking = None;
        self.take(Checked::read(project, self.texts(), &self.registry));
    }

    /// Checks the scripts in the background after a change, once they were
    /// looked at.
    pub fn poll(&mut self, project: &Project, ctx: &egui::Context) {
        match self.checking.as_ref().map(Receiver::try_recv) {
            Some(Ok(checked)) => {
                self.checking = None;
                self.take(checked);
                ctx.request_repaint();
            }
            Some(Err(TryRecvError::Empty)) => ctx.request_repaint_after(Duration::from_millis(30)),
            Some(Err(TryRecvError::Disconnected)) => self.checking = None,
            None => {}
        }
        let wanted = self.open.is_some() || !self.checked.problems.is_empty();
        if self.stale && wanted && self.checking.is_none() && !project.is_none() {
            self.stale = false;
            let (send, receive) = channel();
            let (project, texts, registry) = (project.clone(), self.texts(), self.registry.clone());
            std::thread::spawn(move || {
                // Nobody waits for it any more when the project is closed.
                let _ = send.send(Checked::read(&project, texts, &registry));
            });
            self.checking = Some(receive);
            ctx.request_repaint_after(Duration::from_millis(30));
        }
    }

    /// What is wrong with the scripts, by script and line.
    pub fn problems(&self) -> impl Iterator<Item = (&str, &rk_script::Diagnostic)> {
        let all = self.checked.problems.iter();
        all.flat_map(|(rel, list)| list.iter().map(move |d| (rel.as_str(), d)))
    }

    /// Opens a script at a problem: the one on a line, counted from 1.
    pub fn open_at(&mut self, project: &Project, rel: &str, line: u32) -> Result<()> {
        self.open(project, rel)?;
        if let Some(file) = self.files.get_mut(rel) {
            let line = (line as usize).saturating_sub(1);
            let marks = self.checked.marks(rel, &file.text);
            let point = marks.iter().find(|m| m.line == line).map(|m| m.from);
            file.go_to(line, point.unwrap_or_else(|| start_of(&file.text, line)));
        }
        Ok(())
    }

    /// Shows a story file, from the disk the first time.
    pub fn open(&mut self, project: &Project, rel: &str) -> Result<()> {
        if !self.files.contains_key(rel) {
            let file = File::read(&project.root.join(rel))?;
            self.files.insert(rel.to_owned(), file);
            self.stale = true;
        }
        if let Some(file) = self.files.get_mut(rel) {
            file.go = file.go.or(Some(file.line));
        }
        self.open = Some(rel.to_owned());
        Ok(())
    }

    /// Gives a script that is not shown another text. It is saved with the
    /// others.
    fn change(&mut self, ctx: &egui::Context, project: &Project, rel: &str, text: String) -> Result<()> {
        if !self.files.contains_key(rel) {
            self.files.insert(rel.to_owned(), File::read(&project.root.join(rel))?);
        }
        if let Some(file) = self.files.get_mut(rel) {
            change(ctx, rel, file, text, None);
            file.changed = None;
        }
        Ok(())
    }

    /// The file shown.
    pub fn shown(&self) -> Option<&str> {
        self.open.as_deref()
    }

    /// The files with unsaved changes.
    pub fn unsaved(&self) -> impl Iterator<Item = &str> {
        self.files
            .iter()
            .filter(|(_, f)| f.unsaved())
            .map(|(rel, _)| rel.as_str())
    }

    /// The unsaved texts, for a copy of the project.
    pub fn edits(&self) -> Vec<(String, String)> {
        let edits = self.files.iter().filter(|(_, f)| f.unsaved());
        edits.map(|(rel, f)| (rel.clone(), f.text.clone())).collect()
    }

    /// Saves the files with unsaved changes: all of them, or the one shown.
    pub fn save(&mut self, project: &Project, all: bool) -> Result<()> {
        for (rel, file) in &mut self.files {
            if file.unsaved() && (all || self.open.as_ref() == Some(rel)) {
                file.save(&project.root.join(rel))?;
            }
        }
        Ok(())
    }

    /// Files moved: the open ones among them keep their changes.
    pub fn follow(&mut self, to: &impl Fn(&str) -> Option<String>) {
        let files = std::mem::take(&mut self.files);
        let moved = files.into_iter().map(|(rel, file)| (to(&rel).unwrap_or(rel), file));
        self.files = moved.collect();
        if let Some(new) = self.open.as_deref().and_then(to) {
            self.open = Some(new);
        }
    }

    /// A file or a folder is about to be deleted. Its unsaved changes go
    /// to the trash with it.
    pub fn forget(&mut self, project: &Project, rel: &str) {
        let inside = |f: &str| f == rel || f.strip_prefix(rel).is_some_and(|rest| rest.starts_with('/'));
        self.files.retain(|name, file| {
            if inside(name) && file.unsaved() {
                let _ = file.save(&project.root.join(name));
            }
            !inside(name)
        });
        if self.open.as_deref().is_some_and(inside) {
            self.open = None;
        }
    }

    /// Another project is open.
    pub fn close(&mut self) {
        self.files.clear();
        self.checked = Checked::default();
        self.checking = None;
        self.open = None;
    }
}

/// The keys that a story file takes its own way.
fn keys(ui: &Ui, id: egui::Id, text: &mut String) {
    if !ui.is_enabled() || !ui.memory(|m| m.has_focus(id)) {
        return;
    }
    let Some(mut state) = TextEditState::load(ui.ctx(), id) else {
        return;
    };
    let Some(range) = state.cursor.char_range() else { return };
    let mut selection = (range.secondary.index.0, range.primary.index.0);
    let was = selection;
    let mut done = false;
    ui.input_mut(|i| {
        let mut run = |modifiers, key, edit: &mut dyn FnMut(&mut String, typing::Selection) -> typing::Selection| {
            while i.consume_key(modifiers, key) {
                selection = edit(text, selection);
                done = true;
            }
        };
        run(Modifiers::SHIFT, Key::Tab, &mut typing::outdent);
        run(Modifiers::NONE, Key::Tab, &mut typing::indent);
        run(Modifiers::NONE, Key::Enter, &mut typing::enter);
        run(Modifiers::COMMAND, Key::Slash, &mut typing::comment);
        let plain = !i.modifiers.any();
        if plain && i.key_pressed(Key::Backspace) {
            if let Some(new) = typing::backspace(text, selection) {
                selection = new;
                done = true;
                i.consume_key(Modifiers::NONE, Key::Backspace);
            }
        }
    });
    if done || selection != was {
        select(&mut state, selection);
        state.store(ui.ctx(), id);
    }
}

fn select(state: &mut TextEditState, (from, to): typing::Selection) {
    let range = CCursorRange::two(CCursor::new(from), CCursor::new(to));
    state.cursor.set_char_range(Some(range));
}

/// The characters before a line's first letter.
fn start_of(text: &str, line: usize) -> usize {
    let mut at = 0;
    for (i, l) in text.split('\n').enumerate() {
        if i == line {
            return at + l.chars().take_while(|c| *c == ' ').count();
        }
        at += l.chars().count() + 1;
    }
    at.saturating_sub(1)
}

pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    if st.story.open.is_none() && !st.project.is_none() {
        if let Some(first) = scripts(&st.project).first() {
            if let Err(e) = st.story.open(&st.project, first) {
                st.log.error(format!("{e:#}"));
            }
        }
    }
    let body = ui.available_rect_before_wrap();
    ui.painter().rect_filled(body, 0.0, k.t.input);
    let open = st.story.open.clone();
    let Some((rel, mut file)) = open.and_then(|rel| st.story.files.remove_entry(&rel)) else {
        return empty(ui, k, st, body);
    };
    let now = ui.input(|i| i.time);
    let path = st.project.root.join(&rel);
    if now - file.looked > LOOK {
        file.looked = now;
        if file.look(&path) {
            file.marked = None;
            st.story.stale = true;
        }
    }
    if file.marked != Some(st.story.checks) {
        file.marked = Some(st.story.checks);
        file.marks = st.story.checked.marks(&rel, &file.text);
    }
    let mut next = None;
    let mut target = None;
    let mut goes = naming::arrow_keys(ui, &rel, ui.rect_contains_pointer(body));
    let mut outlined = None;
    toolbar(ui, k, |ui| {
        goes = goes.or(naming::arrows(ui, k, &st.story.trail));
        outlined = tools(ui, k, st, &rel, &mut file, &mut next);
    });
    if file.outside.is_some() {
        outside(ui, k, &rel, &mut file);
    }
    let mut search = std::mem::take(&mut st.story.find);
    let texts = || {
        // As they are in the editor, else as last read from the disk.
        let mut all = st.story.checked.texts.clone();
        all.extend(st.story.texts());
        all.insert(rel.clone(), file.text.clone());
        all
    };
    let around = find::Around {
        texts: &texts,
        checked: &st.story.checked,
        registry: &st.story.registry,
        checks: st.story.checks,
    };
    let asked = search.show(ui, k, &rel, &file, &around);
    st.story.find = search;
    match asked {
        Some(Ask::Show(from, to)) => file.show(from, to),
        Some(Ask::Open(other, from, to)) if other == rel => {
            file.show(from, to);
            // A click there leaves the search.
            ui.memory_mut(|m| m.request_focus(text_id(&rel)));
        }
        Some(Ask::Open(other, from, to)) => {
            st.story.trail.leave(&rel, naming::cursor(ui, &rel));
            target = Some((other, from, to));
        }
        Some(ask @ (Ask::Change(..) | Ask::Rename(..))) => {
            let (texts, count, renamed, at) = match ask {
                Ask::Rename(texts, count, at) => (texts, count, true, at),
                Ask::Change(texts, count) => (texts, count, false, None),
                _ => return,
            };
            let scripts = texts.len();
            for (other, text) in texts {
                if other == rel {
                    let next = change(ui.ctx(), &rel, &mut file, text, at);
                    st.story.find.forget();
                    if at.is_none() && count == 1 {
                        file.show(next, next);
                    }
                } else if let Err(e) = st.story.change(ui.ctx(), &st.project, &other, text) {
                    st.log.error(format!("{e:#}"));
                }
            }
            st.story.stale = true;
            if renamed {
                st.say(format!("Renamed in {}", naming::count(count, scripts)));
            } else if count > 1 || scripts > 1 {
                st.say(format!("Replaced in {}", naming::count(count, scripts)));
            }
        }
        None => {}
    }
    tell(ui, st, &mut file);
    let style = Style {
        colors: st.settings.script_colors,
        size: st.settings.script_size,
        plain: k.t.text,
        speakers: &st.story.checked.speakers,
    };
    let selected = st.story.find.selected(ui, &rel);
    let marks = st.story.find.marks();
    let found = Found {
        places: if marks { &st.story.find.here } else { &[] },
        selected: selected.filter(|_| marks),
        checked: &st.story.checked,
    };
    let (size, go) = write(ui, k, &st.story.registry, &style, &rel, &mut file, &found);
    if size != st.settings.script_size {
        st.settings.script_size = size;
        st.settings_changed = true;
        st.say(format!("Text size {}", size.round()));
    }
    match file.changed {
        Some(at) if now - at >= REST => {
            file.changed = None;
            st.story.stale = true;
        }
        Some(_) => ui.ctx().request_repaint_after_secs(REST as f32),
        None => {}
    }
    let cursor = naming::cursor(ui, &rel);
    if let Some(asked) = file.asked.take() {
        let mut all = st.story.checked.texts.clone();
        all.extend(st.story.texts());
        all.insert(rel.clone(), file.text.clone());
        target = naming::act(ui, st, &rel, &mut file, &all, asked).or(target);
        ui.ctx().request_repaint();
    }
    if let Some(back) = goes {
        target = st.story.trail.go(back, &rel, cursor).or(target);
    }
    if go.is_some() || outlined.is_some() {
        st.story.trail.leave(&rel, cursor);
    }
    let go = go.or(outlined);
    st.story.files.insert(rel, file);
    if let Some((rel, from, to)) = target {
        match st.story.open(&st.project, &rel) {
            Ok(()) => {
                if let Some(file) = st.story.files.get_mut(&rel) {
                    file.show(from, to);
                }
                ui.memory_mut(|m| m.request_focus(text_id(&rel)));
            }
            Err(e) => st.log.error(format!("{e:#}")),
        }
    }
    if let Some((rel, line)) = go {
        if let Err(e) = st.story.open_at(&st.project, &rel, line) {
            st.log.error(format!("{e:#}"));
        }
    }
    if let Some(next) = next {
        if let Err(e) = st.story.open(&st.project, &next) {
            st.log.error(format!("{e:#}"));
        }
    }
    ui.allocate_rect(body, Sense::hover());
}

/// Gives a script another text, which undo takes back, and selects `at` in
/// it, or else goes to the end of what changed. Returns that end.
fn change(ctx: &egui::Context, rel: &str, file: &mut File, text: String, at: Option<typing::Selection>) -> usize {
    let id = text_id(rel);
    let mut state = TextEditState::load(ctx, id).unwrap_or_default();
    let cursor = state.cursor.char_range().unwrap_or_default();
    let mut undoer = state.undoer();
    undoer.add_undo(&(cursor, file.text.clone()));
    // Where the two are the same again, from their ends.
    let same = file.text.chars().rev().zip(text.chars().rev());
    let same = same.take_while(|(a, b)| a == b).count();
    let after = text.chars().count() - same;
    file.text = text;
    select(&mut state, at.unwrap_or((after, after)));
    // Undo steps back from exactly this, or it would only move the cursor.
    let cursor = state.cursor.char_range().unwrap_or_default();
    undoer.add_undo(&(cursor, file.text.clone()));
    state.set_undoer(undoer);
    state.store(ctx, id);
    file.changed = Some(0.0);
    file.marked = None;
    file.help = None;
    file.tips = Tips::default();
    after
}

/// Looks up what the box tells about its word.
fn tell(ui: &Ui, st: &mut State, file: &mut File) {
    suggest::tell(ui, st, file);
    let Some(help) = &mut file.help else { return };
    if !help.told {
        help.told = true;
        let byte = |n: usize| file.text.char_indices().nth(n).map_or(file.text.len(), |(at, _)| at);
        let at = byte(help.from);
        let wrong = file.marks.iter().any(|m| m.from == help.from);
        match card::card(st, &file.text, at) {
            Some((span, card)) => {
                if !wrong {
                    let before = |b: usize| file.text[..b].chars().count();
                    (help.from, help.to) = (before(span.start), before(span.end));
                }
                help.card = Some(card);
            }
            None if wrong => help.card = card::line_card(st, &file.text, at),
            None => {}
        }
    }
    if let Some(card) = &mut help.card {
        card.load(ui, st);
    }
}

/// A project without a story file.
fn empty(ui: &mut Ui, k: &Look, st: &mut State, body: Rect) {
    if st.project.is_none() {
        return;
    }
    let size = Vec2::new(
        widgets::flat_width(ui, k, Some(icon::PLUS), "New script", false),
        k.field(),
    );
    let mut middle = ui.new_child(UiBuilder::new().max_rect(Rect::from_center_size(body.center(), size)));
    if flat_button(&mut middle, k, Some(icon::PLUS), "New script", false, true).clicked() {
        let made = create(&st.project, STORY).and_then(|rel| st.story.open(&st.project, &rel));
        if let Err(e) = made {
            st.log.error(format!("{e:#}"));
        }
        st.refresh_content();
    }
}

/// The row above the text.
fn tools(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    rel: &str,
    file: &mut File,
    next: &mut Option<String>,
) -> Option<(String, u32)> {
    let name = content::leaf(rel);
    let button = flat_button(ui, k, Some(Kind::Script.glyph()), name, true, false);
    egui::Popup::menu(&button).show(|ui| {
        for other in scripts(&st.project) {
            // Its place inside the story.
            let short = other.strip_prefix("Story/").unwrap_or(&other);
            let dot = match st.story.files.get(&other) {
                Some(f) if f.unsaved() => "•",
                _ => "",
            };
            if widgets::check_item(ui, k, other == rel, short, dot).clicked() {
                *next = Some(other);
                ui.close();
            }
        }
        ui.separator();
        if widgets::menu_item(ui, k, icon::PLUS, "New script", "", true) {
            match create(&st.project, content::parent(rel)) {
                Ok(new) => *next = Some(new),
                Err(e) => st.log.error(format!("{e:#}")),
            }
            st.refresh_content();
        }
    });
    if file.unsaved() {
        let (dot, _) = ui.allocate_exact_size(Vec2::new(10.0, k.field()), Sense::hover());
        let at = Pos2::new(dot.left() + 4.0, dot.center().y + 0.5);
        ui.painter().circle_filled(at, 3.0, k.t.accent);
    }
    bar_divider(ui, k);
    let mut chosen = None;
    if !st.story.checked.given.is_empty() {
        // The label the cursor is in.
        let line = file.line as u32 + 1;
        let labels = st.story.checked.given.iter();
        let labels = labels.filter(|g| g.file == rel && g.gives == rk_script::Gives::Label);
        let label = labels.filter(|g| g.line <= line).max_by_key(|g| g.line);
        let label = label.map_or_else(String::new, |g| g.name.clone());
        let button = flat_button(ui, k, Some(icon::LIST_BULLETS), &label, true, false);
        let button = button.on_hover_text("Outline (Ctrl+Shift+O)");
        let id = egui::Popup::default_response_id(&button);
        let was = egui::Popup::is_id_open(ui.ctx(), id);
        let focus = ui.memory(|m| m.has_focus(text_id(rel)));
        let shift = Modifiers::COMMAND | Modifiers::SHIFT;
        if focus && ui.input_mut(|i| i.consume_key(shift, Key::O)) {
            egui::Popup::open_id(ui.ctx(), id);
        }
        if !was {
            st.story.outline.fresh = true;
        }
        let menu = egui::Popup::menu(&button).close_behavior(egui::PopupCloseBehavior::CloseOnClickOutside);
        let shown = menu.show(|ui| naming::outline(ui, k, st, rel, &label));
        chosen = shown.and_then(|s| s.inner);
    }
    ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
        let place = &mut st.story.place;
        let (picture, hint) = if place.over {
            (icon::COLUMNS, "Show beside the viewport")
        } else {
            (icon::SQUARE, "Show over the viewport")
        };
        if icon_button(ui, k, picture, false).on_hover_text(hint).clicked() {
            place.over = !place.over;
            st.story.asked = true;
        }
        let open = st.story.find.is_open();
        let button = icon_button(ui, k, icon::MAGNIFYING_GLASS, open);
        if button.on_hover_text("Find (Ctrl+F)").clicked() {
            st.story.find.toggle(ui, rel);
        }
        for (warning, mark, hint) in [
            (true, icon::WARNING, "Next warning"),
            (false, icon::X_CIRCLE, "Next error"),
        ] {
            let count = file.marks.iter().filter(|m| m.warning == warning).count();
            if count == 0 {
                continue;
            }
            let button = flat_button(ui, k, Some(mark), &count.to_string(), false, false);
            if button.on_hover_text(hint).clicked() {
                if let Some((line, from)) = file.next_problem(warning).map(|m| (m.line, m.from)) {
                    file.go_to(line, from);
                }
            }
        }
    });
    chosen
}

/// The row that asks what to do about a file another program changed.
fn outside(ui: &mut Ui, k: &Look, rel: &str, file: &mut File) {
    toolbar(ui, k, |ui| {
        ui.add_space(6.0);
        let text = format!("{} was changed by another program", content::leaf(rel));
        ui.label(egui::RichText::new(text).font(k.font()).color(k.t.text));
        ui.add_space(6.0);
        if flat_button(ui, k, None, "Use its version", false, true).clicked() {
            if let Some(disk) = file.outside.take() {
                file.saved.clone_from(&disk);
                file.text = disk;
                file.changed = Some(0.0);
            }
        }
        if flat_button(ui, k, None, "Keep mine", false, true).clicked() {
            if let Some(disk) = file.outside.take() {
                file.saved = disk;
            }
        }
    });
}

/// The size the keys and the wheel ask for: Ctrl with plus, minus or the
/// wheel changes it, and with zero it is as at first.
fn resize(ui: &Ui, id: egui::Id, body: Rect, size: f32) -> f32 {
    let over = ui.rect_contains_pointer(body);
    let mut new = size;
    if over || ui.memory(|m| m.has_focus(id)) {
        ui.input_mut(|i| {
            let mut pressed = |key| i.count_and_consume_key(Modifiers::COMMAND, key) as f32;
            let steps = pressed(Key::Plus) + pressed(Key::Equals) - pressed(Key::Minus);
            if steps != 0.0 {
                new = new.round() + steps;
            }
            if pressed(Key::Num0) > 0.0 {
                new = SIZE;
            }
        });
    }
    if over {
        new *= ui.input(|i| i.zoom_delta());
    }
    new.clamp(*SIZES.start(), *SIZES.end())
}

/// The keyboard's name for a script's text.
fn text_id(rel: &str) -> egui::Id {
    egui::Id::new(("story text", rel))
}

/// What is known of the words of a text.
struct Found<'a> {
    /// What a search found, in characters, and the place among it shown now.
    places: &'a [(usize, usize)],
    selected: Option<(usize, usize)>,
    checked: &'a Checked,
}

/// The text with its line numbers. Returns the size asked for, and a line
/// of a script to go to.
fn write(
    ui: &mut Ui,
    k: &Look,
    registry: &Registry,
    style: &Style<'_>,
    rel: &str,
    file: &mut File,
    known: &Found<'_>,
) -> (f32, Option<(String, u32)>) {
    let t = &k.t;
    let body = ui.available_rect_before_wrap();
    let id = text_id(rel);
    // The keyboard stays with the search while it goes through the text.
    let searching = ui.memory(|m| {
        m.focused()
            .is_some_and(|f| ["find", "with", "name"].iter().any(|own| f == id.with(own)))
    });
    let size = resize(ui, id, body, style.size);
    let mut area = ui.new_child(UiBuilder::new().max_rect(body));
    area.set_clip_rect(body.intersect(ui.clip_rect()));
    let count = file.text.matches('\n').count() + 1;
    let digits = count.to_string().len().max(3) as f32;
    let numbers = egui::FontId::monospace((style.size - 1.5).max(8.0));
    let gutter = digits * ui.fonts_mut(|f| f.glyph_width(&numbers, '0')) + 38.0;
    if let Some(line) = file.go {
        let mut state = TextEditState::load(ui.ctx(), id).unwrap_or_default();
        let point = file.point.take();
        let at = point.unwrap_or_else(|| {
            let at = start_of(&file.text, line);
            (at, at)
        });
        // Coming back to a file keeps the place in the line.
        if point.is_some() || line != file.line || state.cursor.char_range().is_none() {
            select(&mut state, at);
            state.store(ui.ctx(), id);
        }
        if !searching {
            ui.memory_mut(|m| m.request_focus(id));
        }
    }
    let mut changed = suggest::keys(ui, id, rel, file);
    let before = file.text.len();
    keys(ui, id, &mut file.text);
    changed |= file.text.len() != before;
    explain(ui, id, file);
    if let Some(what) = naming::keys(ui, rel) {
        file.asked = Some((naming::cursor(ui, rel), what));
    }
    // With Ctrl held, a name that leads somewhere is a link.
    let linked = file.link.filter(|l| l.goes && ui.input(|i| i.modifiers.command));
    let pointer = ui.input(|i| i.pointer.hover_pos()).filter(|p| body.contains(*p));
    // The word under the pointer, and where the word explained is drawn.
    let mut under_pointer = None;
    let mut explained: Option<Rect> = None;
    let mut anchors = None;
    let typed = suggest::Typed::read(ui);
    let scroll = egui::ScrollArea::vertical().id_salt(rel).auto_shrink(false);
    let scrolled = scroll.show(&mut area, |ui| {
        let whole = ui.available_rect_before_wrap();
        let laid = &mut file.laid;
        let mut layouter =
            |ui: &Ui, text: &dyn egui::TextBuffer, width: f32| laid.get(ui, text.as_str(), registry, style, width);
        let mut inner = ui.new_child(UiBuilder::new().max_rect(Rect::from_min_max(
            Pos2::new(whole.left() + gutter, whole.top() + 6.0),
            Pos2::new(whole.right() - 12.0, whole.bottom()),
        )));
        let behind = inner.painter().add(egui::Shape::Noop);
        let out = egui::TextEdit::multiline(&mut file.text)
            .id(id)
            .frame(egui::Frame::NONE)
            .lock_focus(true)
            .desired_width(f32::INFINITY)
            // A click below the last line goes to it.
            .min_size(Vec2::new(0.0, body.height() - 12.0))
            .layouter(&mut layouter)
            .show(&mut inner);
        ui.allocate_rect(
            Rect::from_min_max(whole.min, Pos2::new(whole.right(), out.response.rect.bottom() + 120.0)),
            Sense::hover(),
        );
        changed |= out.response.changed();
        if file.go.is_some() && !searching {
            // The click that asked for the line was outside the text, which
            // took the keyboard from it.
            ui.memory_mut(|m| m.request_focus(id));
        }
        if let Some(cursor) = out.cursor_range.map(|c| c.primary) {
            let before = file.text.chars().take(cursor.index.0);
            file.line = before.filter(|c| *c == '\n').count();
        }
        let read = (registry, known.checked);
        suggest::follow(ui, id, file, read, out.cursor_range, changed, &typed);
        anchors = Some(Anchors::of(file, &out.galley, out.galley_pos));
        let clip = ui.clip_rect();
        let p = ui.painter();
        // Bands and block lines, under the text.
        let mut under = Vec::new();
        let step = typing::STEP as f32 * file.laid.letter;
        let mut line = 0;
        let mut starts = true;
        // The character a row starts at.
        let mut first = 0;
        for row in &out.galley.rows {
            let rect = row.rect().translate(out.galley_pos.to_vec2());
            if starts && file.go == Some(line) {
                ui.scroll_to_rect(rect, Some(egui::Align::Center));
                file.go = None;
            }
            let here = rect.bottom() >= clip.top() && rect.top() <= clip.bottom();
            if here {
                let band = Rect::from_x_y_ranges(clip.x_range(), rect.y_range());
                let looks = file.laid.lines.get(line);
                if looks.is_some_and(|l| l.label) {
                    under.push(egui::Shape::rect_filled(band, 0.0, t.panel));
                    if starts {
                        under.push(egui::Shape::hline(
                            band.x_range(),
                            band.top(),
                            Stroke::new(1.0, t.border),
                        ));
                    }
                } else if line == file.line {
                    under.push(egui::Shape::rect_filled(band, 0.0, t.well));
                }
                for block in 0..looks.map_or(0, |l| l.indent.div_ceil(typing::STEP)) {
                    let x = out.galley_pos.x + block as f32 * step + 0.5;
                    under.push(egui::Shape::vline(x, rect.y_range(), Stroke::new(1.0, t.border)));
                }
                let glyphs = &row.row.glyphs;
                let last = first + glyphs.len();
                let x = |n: usize| match glyphs.get(n.saturating_sub(first)) {
                    Some(g) => rect.left() + g.pos.x,
                    None => rect.left() + glyphs.last().map_or(0.0, |g| g.pos.x + g.advance_width),
                };
                // What the search found.
                let next = known.places.partition_point(|h| h.1 <= first);
                for (from, to) in known.places[next..].iter().take_while(|h| h.0 < last) {
                    let color = if Some((*from, *to)) == known.selected { 130 } else { 60 };
                    let color = crate::theme::Theme::glass(t.accent, color);
                    let place = Rect::from_x_y_ranges(x((*from).max(first))..=x((*to).min(last)), rect.y_range());
                    under.push(egui::Shape::rect_filled(place.shrink2(Vec2::new(0.0, 2.0)), 2.0, color));
                }
                let problem = file.marks.iter().filter(|m| m.line == line).min_by_key(|m| m.warning);
                if starts {
                    let color = match (problem, line == file.line) {
                        (Some(m), _) => tint(k, m),
                        (_, true) => t.text,
                        _ => t.text_dim,
                    };
                    let at = Pos2::new(whole.left() + gutter - 16.0, rect.center().y - 1.5);
                    p.text(at, Align2::RIGHT_CENTER, line + 1, numbers.clone(), color);
                }
                if let (Some(m), true) = (problem, starts) {
                    let mark = if m.warning { icon::WARNING } else { icon::X_CIRCLE };
                    let at = Pos2::new(whole.left() + 12.0, rect.center().y);
                    glyph(p, k, at, mark, 13.0, tint(k, m));
                }
                // Where some characters are in this row. Something missing at
                // the end of a line is marked after it.
                let place = |from: usize, to: usize| {
                    if from > last || to.max(from + 1) <= first || (from == last && !row.ends_with_newline) {
                        return None;
                    }
                    let left = x(from.max(first));
                    let right = x(to.min(last)).max(left + file.laid.letter);
                    Some(Rect::from_x_y_ranges(left..=right, rect.y_range()))
                };
                for m in &file.marks {
                    if let Some(mark) = place(m.from, m.to) {
                        wave(p, mark, tint(k, m));
                        if pointer.is_some_and(|p| mark.contains(p)) {
                            under_pointer = Some((m.from, m.to));
                        }
                    }
                }
                if let Some(help) = &file.help {
                    explained = explained.or(place(help.from, help.to));
                }
                if let Some(mark) = linked.and_then(|l| place(l.from, l.to)) {
                    p.hline(mark.x_range(), mark.bottom() - 3.0, Stroke::new(1.0, t.text_bright));
                }
                let over = pointer.filter(|p| rect.y_range().contains(p.y) && under_pointer.is_none());
                if let Some(x) = over.map(|p| p.x - rect.left()) {
                    let on = |g: &egui::epaint::text::Glyph| (g.pos.x..g.pos.x + g.advance_width).contains(&x);
                    if let Some(n) = glyphs.iter().position(on).filter(|n| !glyphs[*n].chr.is_whitespace()) {
                        let word = |c: char| rk_script::source::is_word_char(c);
                        let from = glyphs[..n].iter().rposition(|g| !word(g.chr)).map_or(0, |i| i + 1);
                        let from = if word(glyphs[n].chr) { from } else { n };
                        let long = glyphs[from..].iter().take_while(|g| word(g.chr)).count().max(1);
                        under_pointer = Some((first + from, first + from + long));
                    }
                }
            }
            first += row.row.glyphs.len() + usize::from(row.ends_with_newline);
            starts = row.ends_with_newline;
            line += usize::from(starts);
        }
        p.set(behind, egui::Shape::Vec(under));
        file.go = None;
        // Once a word, as it reads the whole text.
        let (held, pressed, clicked, moved) = ui.input(|i| {
            let p = &i.pointer;
            (
                i.modifiers.command,
                p.secondary_pressed(),
                p.primary_clicked(),
                p.is_moving(),
            )
        });
        if under_pointer.is_none() && held && moved {
            file.link = None;
        }
        if let Some(word) = under_pointer.filter(|_| held || pressed) {
            if file.link.is_none_or(|l| (l.from, l.to) != word) || pressed {
                file.link = Some(naming::link(&known.checked.names, registry, &file.text, word));
                ui.ctx().request_repaint();
            }
        } else if pressed {
            file.link = None;
        }
        if let Some(link) = file
            .link
            .filter(|l| held && l.goes && under_pointer == Some((l.from, l.to)))
        {
            ui.ctx().set_cursor_icon(egui::CursorIcon::PointingHand);
            if clicked && out.response.contains_pointer() {
                file.asked = Some((link.from, What::Go));
            }
        }
        let link = file.link;
        out.response.context_menu(|ui| {
            if let (Some(what), Some(link)) = (naming::menu(ui, k, link), link) {
                file.asked = Some((link.from, what));
            }
        });
    });
    if size != style.size {
        // The lines in sight stay in sight.
        let mut state = scrolled.state;
        state.offset.y *= Style { size, ..*style }.row() / style.row();
        state.store(ui.ctx(), scrolled.id);
    }
    let paint = Paint { k, style, registry };
    let mut go = None;
    let picked = anchors.and_then(|at| suggest::show(ui, &paint, known.checked, file, &at, body));
    if let Some(n) = picked {
        changed |= suggest::accept(ui, rel, file, n);
    }
    let under_pointer = under_pointer.filter(|_| !file.tips.listed());
    match help(ui, &paint, id, body, file, under_pointer, explained) {
        Some(Pick::Fix(fix)) => {
            let mut state = TextEditState::load(ui.ctx(), id).unwrap_or_default();
            let cursor = state.cursor.char_range().map_or(0, |c| c.primary.index.0);
            let end = file.text.len();
            let at = problems::apply(&mut file.text, &fix, cursor);
            select(&mut state, (at, at));
            state.store(ui.ctx(), id);
            ui.memory_mut(|m| m.request_focus(id));
            // Something added after the last line is shown.
            if fix.edits.iter().any(|(span, _)| span.start as usize == end) {
                file.go = Some(file.text.matches('\n').count());
            }
            changed = true;
        }
        Some(Pick::Uses) => {
            let from = file.help.take().map(|h| h.from);
            file.asked = from.map(|from| (from, What::Uses));
        }
        Some(Pick::Go(rel, line)) => {
            file.help = None;
            go = Some((rel, line));
        }
        None => {}
    }
    if changed {
        file.changed = Some(ui.input(|i| i.time));
        // What was found goes along with the text until the next check.
        file.marked = None;
        file.help = None;
        file.link = None;
    }
    (size, go)
}

fn tint(k: &Look, mark: &Mark) -> egui::Color32 {
    if mark.warning {
        k.t.accent
    } else {
        k.t.stop
    }
}

/// The wave under a problem.
fn wave(p: &egui::Painter, under: Rect, color: egui::Color32) {
    const STEP: f32 = 2.5;
    let y = under.bottom() - 3.0;
    let count = (under.width() / STEP).ceil() as usize;
    let points = (0..=count).map(|i| {
        let up = if i % 2 == 0 { 0.0 } else { 2.0 };
        Pos2::new((under.left() + i as f32 * STEP).min(under.right()), y - up)
    });
    p.add(egui::Shape::line(points.collect(), Stroke::new(1.0, color)));
}

/// Ctrl+. explains the problem on the cursor's line, or else the word at
/// the cursor, and Escape ends it.
fn explain(ui: &Ui, id: egui::Id, file: &mut File) {
    if file.help.is_some() && ui.input_mut(|i| i.consume_key(Modifiers::NONE, Key::Escape)) {
        file.help = None;
        ui.memory_mut(|m| m.request_focus(id));
    }
    if !ui.memory(|m| m.has_focus(id)) || !ui.input_mut(|i| i.consume_key(Modifiers::COMMAND, Key::Period)) {
        return;
    }
    let state = TextEditState::load(ui.ctx(), id);
    let at = state
        .and_then(|s| s.cursor.char_range())
        .map_or(0, |c| c.primary.index.0);
    let here = || file.marks.iter().filter(|m| m.line == file.line);
    // The problem at the cursor goes before others on the line.
    let mark = here().find(|m| m.from <= at && at <= m.to);
    if let Some(m) = mark.or_else(|| here().min_by_key(|m| m.warning)) {
        file.help = Some(Help::new(m.from, m.to, true));
        return;
    }
    // Right after a word, it is that word.
    let near: Vec<char> = file.text.chars().skip(at.saturating_sub(1)).take(2).collect();
    let word = |n: usize| near.get(n).is_some_and(|c| rk_script::source::is_word_char(*c));
    let at = if at > 0 && !word(1) && word(0) { at - 1 } else { at };
    file.help = Some(Help::new(at, at + 1, true));
}

/// The box beside the word under the pointer, or the one asked for.
/// Returns what was picked in it.
fn help(
    ui: &Ui,
    paint: &Paint<'_>,
    id: egui::Id,
    body: Rect,
    file: &mut File,
    word: Option<(usize, usize)>,
    explained: Option<Rect>,
) -> Option<Pick> {
    /// How long the pointer rests first, in seconds: shorter on a problem.
    const REST: f32 = 0.45;
    const REST_WRONG: f32 = 0.25;
    let (pointer, still, pressed) = ui.input(|i| {
        let p = &i.pointer;
        (p.hover_pos(), p.time_since_last_movement(), p.any_pressed())
    });
    let over = |r: Rect| pointer.is_some_and(|p| r.contains(p));
    if let Some(help) = &file.help {
        // It stays while the pointer is on the word, on it, or between.
        let on_it = help.rect.is_some_and(|r| over(r.expand(6.0)));
        let stays = if help.kept {
            !pressed
        } else {
            explained.is_some_and(over)
        };
        if !stays && !on_it {
            file.help = None;
        }
    }
    let covered = ui.ctx().layer_id_at(pointer.unwrap_or_default()) != Some(ui.layer_id());
    let held = ui.input(|i| i.pointer.any_down());
    if let (None, Some((from, to)), true) = (&file.help, word, over(body) && !covered && !held) {
        let wrong = file.marks.iter().any(|m| m.from == from);
        let rest = if wrong { REST_WRONG } else { REST };
        if still >= rest {
            file.help = Some(Help::new(from, to, false));
            // What to tell is looked up first.
            ui.ctx().request_repaint();
        } else {
            ui.ctx().request_repaint_after_secs(rest - still);
        }
        return None;
    }
    let help = file.help.as_ref()?;
    let Some(at) = explained else {
        ui.ctx().request_repaint();
        return None;
    };
    let marks: Vec<&Mark> = file.marks.iter().filter(|m| m.from == help.from).collect();
    if marks.is_empty() && help.card.is_none() {
        return None;
    }
    // Over the word when there is more room.
    let screen = ui.ctx().content_rect();
    let (below, above) = (screen.bottom() - at.bottom(), at.top() - screen.top());
    let (place, pivot) = if below < 300.0 && above > below {
        (at.left_top() - Vec2::new(0.0, 2.0), Align2::LEFT_BOTTOM)
    } else {
        (at.left_bottom() + Vec2::new(0.0, 2.0), Align2::LEFT_TOP)
    };
    let focus = help.kept && help.rect.is_none();
    // A box remembers its size, so one that holds more is another box.
    let holds = help.card.as_ref().map(|c| c.texture.is_some());
    let area = egui::Area::new(id.with(("help", help.from, holds)))
        .order(egui::Order::Foreground)
        .fixed_pos(place)
        .pivot(pivot)
        .constrain(true)
        .show(ui.ctx(), |ui| {
            let frame = egui::Frame::popup(ui.style()).inner_margin(egui::Margin::symmetric(card::SIDE as i8, 0));
            let shown = frame.show(ui, |ui| paint.show(ui, &file.text, &marks, help.card.as_ref(), focus));
            shown.inner
        });
    let rect = area.response.rect;
    if let Some(help) = &mut file.help {
        help.rect = Some(rect);
    }
    area.inner
}

#[cfg(test)]
mod tests {
    use super::*;

    fn look() -> Look {
        Look {
            t: crate::theme::THEME,
            d: crate::design::Design::D.spec(),
        }
    }

    fn style(speakers: &look::Speakers) -> Style<'_> {
        Style {
            colors: ScriptColors::default(),
            size: SIZE,
            plain: look().t.text,
            speakers,
        }
    }

    /// Prints how long a frame takes with a script of 15,000 lines.
    #[test]
    #[ignore = "a measurement"]
    fn a_long_script_stays_quick() {
        let project = project("long");
        let path = project.root.join("Story/a.rks");
        let mut text = String::new();
        for n in 0..1500 {
            text += &format!("label l{n}:\n    scene hall with fade\n");
            for m in 0..7 {
                text += &format!("    r happy \"Line {n} {m}, {{b}}[points]{{/b}} and so on.\"\n");
            }
            text += "\n";
        }
        std::fs::write(&path, &text).unwrap();
        let mut file = File::read(&path).unwrap();
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        println!("{} lines, {} KB", text.lines().count(), text.len() / 1024);
        let time = |what: &str, f: &mut dyn FnMut()| {
            let t = std::time::Instant::now();
            f();
            println!("{what}: {:.1} ms", t.elapsed().as_secs_f64() * 1000.0);
        };
        time("check", &mut || {
            drop(Checked::read(&project, BTreeMap::new(), &Registry::renkatsu()))
        });
        frames(&ctx, &mut file, vec![vec![]]);
        time("first frame", &mut || frames(&ctx, &mut file, vec![vec![]]));
        for _ in 0..3 {
            time("same frame", &mut || frames(&ctx, &mut file, vec![vec![]]));
        }
        for _ in 0..3 {
            let letter = || vec![vec![egui::Event::Text("x".to_owned())]];
            time("a letter", &mut || frames(&ctx, &mut file, letter()));
        }
        let registry = Registry::renkatsu();
        let checked = Checked::read(&project, BTreeMap::new(), &registry);
        let world = rk_script::World {
            given: &checked.given,
            names: &checked.names,
            project: &checked.holds,
            registry: &registry,
        };
        for end in ["    jump l1", "    r h", "    $ store.l", "    $ f(l"] {
            let text = format!("{text}{end}");
            time(end, &mut || drop(rk_script::complete(&text, text.len(), &world, true)));
        }
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    #[test]
    fn a_wrapped_line_goes_on_as_far_in_as_it_starts() {
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let text = "label a:\n    r \"One two three four five six seven eight nine ten.\"\n\n    jump a\n";
        let speakers = look::Speakers::new();
        let mut laid = Laid::default();
        let mut out = ctx.run_ui(egui::RawInput::default(), |ui| {
            let galley = laid.get(ui, text, &Registry::renkatsu(), &style(&speakers), 200.0);
            assert!(!galley.is_empty());
            let rows = &galley.rows;
            assert!(rows.len() > 6, "{}", rows.len());
            let first = rows[1].rect().left() + 4.0 * laid.letter;
            assert!((rows[2].rect().left() - first).abs() < 1.0);
            assert!(rows.iter().all(|r| r.rect().right() <= 201.0));
            // Every row is as high as the others, the empty ones too.
            assert!(rows.windows(2).all(|r| (r[1].pos.y - r[0].pos.y - 24.0).abs() < 0.1));
            assert_eq!(rows.iter().filter(|r| r.ends_with_newline).count(), 4);
            // Every place in the text is found again from where it is drawn.
            for i in 0..=text.chars().count() {
                let at = galley.pos_from_cursor(CCursor::new(i)).center();
                let back = galley.cursor_from_pos(at.to_vec2()).index.0;
                assert!(back.abs_diff(i) <= 1, "{i} {back}");
            }
        });
        out.textures_delta.clear();
        let indents: Vec<usize> = laid.lines.iter().map(|l| l.indent).collect();
        assert_eq!(indents, [0, 4, 4, 4, 0]);
        assert!(laid.lines[0].label && !laid.lines[1].label);
    }

    #[test]
    fn characters_keep_their_colours_across_scripts() {
        let project = project("colours");
        std::fs::write(
            project.root.join("Story/who.rks"),
            "define r = Character(\"R\", color=\"#f08d00\")\ndefine n = Character(\"N\", color=\"#000\")\n",
        )
        .unwrap();
        std::fs::write(project.root.join("Story/a.rks"), "r \"Hi.\"\n").unwrap();
        let mut story = Story::default();
        story.open(&project, "Story/a.rks").unwrap();
        story.check(&project);
        let who = &story.checked.speakers;
        assert_eq!(who["r"], egui::Color32::from_rgb(0xf0, 0x8d, 0));
        // Black on black is made light enough to read.
        assert!(who["n"].r() > 100);
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    fn project(name: &str) -> Project {
        let root = std::env::temp_dir().join(format!("rk-story-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&root);
        Project::create(&root, name).unwrap()
    }

    #[test]
    fn a_new_story_can_play_and_its_next_script_is_empty() {
        let project = project("new");
        let first = create(&project, STORY).unwrap();
        assert_eq!(first, "Story/script.rks");
        let text = std::fs::read_to_string(project.root.join(&first)).unwrap();
        let script = rk_script::Script::load([(first.as_str(), text.as_str())], &Registry::renkatsu());
        assert!(script.diagnostics.is_empty() && script.label("start").is_some());
        let second = create(&project, STORY).unwrap();
        assert_eq!(std::fs::read_to_string(project.root.join(&second)).unwrap(), "");
        assert_eq!(scripts(&project).len(), 2);
        assert!(create(&project, "Scenes").is_err());
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    #[test]
    fn changes_are_kept_saved_and_follow_their_file() {
        let project = project("edits");
        let path = project.root.join("Story/a.rks");
        std::fs::write(&path, "label start:\r\n    return\r\n").unwrap();
        std::fs::write(project.root.join("Story/b.rks"), "").unwrap();
        let mut story = Story::default();
        story.open(&project, "Story/a.rks").unwrap();
        story.files.get_mut("Story/a.rks").unwrap().text.push_str("# more\n");
        story.open(&project, "Story/b.rks").unwrap();
        assert_eq!(story.unsaved().collect::<Vec<_>>(), ["Story/a.rks"]);
        // The one shown has nothing to save.
        story.save(&project, false).unwrap();
        assert_eq!(story.unsaved().count(), 1);
        story.save(&project, true).unwrap();
        assert_eq!(story.unsaved().count(), 0);
        let disk = std::fs::read_to_string(&path).unwrap();
        assert_eq!(disk, "label start:\r\n    return\r\n# more\r\n");
        story.follow(&|rel| (rel == "Story/b.rks").then(|| "Story/c.rks".to_owned()));
        assert_eq!(story.shown(), Some("Story/c.rks"));
        // What was typed goes to the trash with its file.
        story.files.get_mut("Story/a.rks").unwrap().text = "last\n".to_owned();
        story.forget(&project, "Story/a.rks");
        assert_eq!(std::fs::read_to_string(&path).unwrap(), "last\r\n");
        assert_eq!(story.unsaved().count(), 0);
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    #[test]
    fn another_programs_change_never_replaces_unsaved_ones() {
        let project = project("outside");
        let path = project.root.join("Story/a.rks");
        std::fs::write(&path, "one\n").unwrap();
        let mut file = File::read(&path).unwrap();
        std::fs::write(&path, "two\n").unwrap();
        assert!(file.look(&path));
        assert_eq!((file.text.as_str(), file.unsaved()), ("two\n", false));
        file.text = "mine\n".to_owned();
        std::fs::write(&path, "three\n").unwrap();
        assert!(!file.look(&path));
        assert!(file.save(&path).is_err());
        assert_eq!(std::fs::read_to_string(&path).unwrap(), "three\n");
        assert_eq!(file.text, "mine\n");
        // Keep mine.
        file.saved = file.outside.take().unwrap();
        file.save(&path).unwrap();
        assert_eq!(std::fs::read_to_string(&path).unwrap(), "mine\n");
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    /// Draws the text of a file with these inputs, one frame each.
    fn frames(ctx: &egui::Context, file: &mut File, events: Vec<Vec<egui::Event>>) {
        let (k, speakers) = (look(), look::Speakers::new());
        let registry = Registry::renkatsu();
        let checked = Checked::default();
        let known = Found {
            places: &[],
            selected: None,
            checked: &checked,
        };
        for events in events {
            let input = egui::RawInput {
                screen_rect: Some(Rect::from_min_size(Pos2::ZERO, Vec2::new(600.0, 400.0))),
                events,
                ..Default::default()
            };
            let mut out = ctx.run_ui(input, |ui| {
                write(ui, &k, &registry, &style(&speakers), "a.rks", file, &known);
            });
            out.textures_delta.clear();
        }
    }

    #[test]
    fn a_problem_is_explained_and_fixed_with_the_keyboard() {
        let project = project("fixes");
        let text = "label start:\n    shwo a\n    jump nowhere\n    play music \"Sounds/Yard.ogg\"\n";
        std::fs::write(project.root.join("Story/a.rks"), text).unwrap();
        std::fs::create_dir_all(project.root.join("Sounds")).unwrap();
        std::fs::write(project.root.join("Sounds/yard.ogg"), "").unwrap();
        let mut story = Story::default();
        story.open_at(&project, "Story/a.rks", 2).unwrap();
        story.check(&project);
        let found: Vec<_> = story.problems().map(|(_, d)| (d.line, d.message.as_str())).collect();
        assert_eq!(
            found,
            [
                (2, "'shwo' is not a statement. Did you mean 'show'?"),
                (3, "No label is named 'nowhere'."),
                (
                    4,
                    "The project has no sound file 'Sounds/Yard.ogg'. Did you mean 'Sounds/yard.ogg'?"
                ),
            ]
        );
        let mut file = story.files.remove("Story/a.rks").unwrap();
        file.marks = story.checked.marks("Story/a.rks", &file.text);
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let key = |key, modifiers| egui::Event::Key {
            key,
            physical_key: None,
            pressed: true,
            repeat: false,
            modifiers,
        };
        let explain = || vec![key(Key::Period, Modifiers::COMMAND)];
        frames(&ctx, &mut file, vec![vec![], vec![], explain(), vec![]]);
        assert!(file.help.as_ref().is_some_and(|h| h.kept && h.rect.is_some()));
        // Escape leaves the text as it is.
        frames(&ctx, &mut file, vec![vec![key(Key::Escape, Modifiers::NONE)], vec![]]);
        assert!(file.help.is_none());
        assert_eq!(file.text, text);
        let pick = vec![key(Key::Enter, Modifiers::NONE)];
        frames(&ctx, &mut file, vec![explain(), vec![], pick, vec![], vec![]]);
        assert_eq!(file.text, text.replace("shwo", "show"));
        assert!(file.help.is_none() && file.changed.is_some());
        let undo = vec![key(Key::Z, Modifiers::COMMAND)];
        frames(&ctx, &mut file, vec![undo, vec![]]);
        assert_eq!(file.text, text);
        // The next error, and the next of what is only missing.
        assert_eq!(file.next_problem(false).map(|m| m.line), Some(1));
        assert_eq!(file.next_problem(true).map(|m| m.line), Some(2));
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    #[test]
    fn a_problem_under_the_pointer_is_explained_and_fixed_with_a_click() {
        let mut story = Story::default();
        let project = project("pointer");
        std::fs::write(project.root.join("Story/a.rks"), "label start:\n    shwo a\n").unwrap();
        story.open(&project, "Story/a.rks").unwrap();
        story.check(&project);
        let mut file = story.files.remove("Story/a.rks").unwrap();
        file.marks = story.checked.marks("Story/a.rks", &file.text);
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        frames(&ctx, &mut file, vec![vec![], vec![]]);
        // The word is on the second line, a step in.
        let letter = file.laid.letter;
        let numbers = egui::FontId::monospace(SIZE - 1.5);
        let gutter = 3.0 * ctx.fonts_mut(|f| f.glyph_width(&numbers, '0')) + 38.0;
        let word = Pos2::new(gutter + 6.0 * letter, 6.0 + 24.0 * 1.5);
        let rest = |at: Pos2, n: usize| {
            let mut all = vec![vec![egui::Event::PointerMoved(at)]];
            all.resize(n, Vec::new());
            all
        };
        frames(&ctx, &mut file, rest(word, 5));
        assert!(file.help.is_none(), "not while the pointer passes");
        frames(&ctx, &mut file, rest(word, 30));
        let card = file.help.as_ref().and_then(|h| h.rect).expect("explained");
        // On the way to the card, and on it, it stays.
        let button = Pos2::new(card.left() + 60.0, card.top() + 48.0);
        frames(&ctx, &mut file, rest(word.lerp(button, 0.5), 5));
        frames(&ctx, &mut file, rest(button, 5));
        assert!(file.help.is_some());
        let press = |pressed| {
            vec![egui::Event::PointerButton {
                pos: button,
                button: egui::PointerButton::Primary,
                pressed,
                modifiers: Modifiers::NONE,
            }]
        };
        frames(&ctx, &mut file, vec![press(true), press(false), vec![]]);
        assert_eq!(file.text, "label start:\n    show a\n");
        // Away from a problem there is nothing.
        frames(&ctx, &mut file, rest(Pos2::new(400.0, 300.0), 30));
        assert!(file.help.is_none());
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    #[test]
    fn a_change_from_outside_the_text_is_undone_too() {
        let project = project("change");
        std::fs::write(project.root.join("Story/a.rks"), "label a:\n    jump b\n").unwrap();
        let mut story = Story::default();
        story.open(&project, "Story/a.rks").unwrap();
        let mut file = story.files.remove("Story/a.rks").unwrap();
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        frames(&ctx, &mut file, vec![vec![], vec![]]);
        let new = "label a:\n    jump cc\n";
        assert_eq!(change(&ctx, "a.rks", &mut file, new.to_owned(), None), 20);
        assert!(file.unsaved());
        frames(&ctx, &mut file, vec![vec![], vec![]]);
        assert_eq!(file.text, new);
        let undo = egui::Event::Key {
            key: Key::Z,
            physical_key: None,
            pressed: true,
            repeat: false,
            modifiers: Modifiers::COMMAND,
        };
        frames(&ctx, &mut file, vec![vec![undo], vec![]]);
        assert_eq!(file.text, "label a:\n    jump b\n");
        // One that is not open is read, changed and kept unsaved.
        std::fs::write(project.root.join("Story/b.rks"), "label b:\n").unwrap();
        story
            .change(&ctx, &project, "Story/b.rks", "label c:\n".to_owned())
            .unwrap();
        assert_eq!(story.unsaved().collect::<Vec<_>>(), ["Story/b.rks"]);
        std::fs::remove_dir_all(&project.root).unwrap();
    }

    /// Shows the whole panel with these inputs, one frame each.
    fn panel(ctx: &egui::Context, k: &Look, st: &mut State, events: Vec<Vec<egui::Event>>) {
        for mut events in events {
            // What is held is told apart from the key.
            let held = events.iter().find_map(|e| match e {
                egui::Event::Key { modifiers, .. } => Some(*modifiers),
                egui::Event::PointerButton { modifiers, .. } => Some(*modifiers),
                _ => None,
            });
            events.insert(0, egui::Event::ModifiersChanged(held.unwrap_or_default()));
            let input = egui::RawInput {
                screen_rect: Some(Rect::from_min_size(Pos2::ZERO, Vec2::new(700.0, 500.0))),
                events,
                ..Default::default()
            };
            let mut out = ctx.run_ui(input, |ui| show(ui, k, st));
            out.textures_delta.clear();
        }
    }

    fn key(key: Key, modifiers: Modifiers) -> Vec<egui::Event> {
        vec![egui::Event::Key {
            key,
            physical_key: None,
            pressed: true,
            repeat: false,
            modifiers,
        }]
    }

    #[test]
    fn names_lead_to_their_definition_and_are_renamed() {
        let project = project("names");
        let write = |rel: &str, text: &str| std::fs::write(project.root.join(rel), text).unwrap();
        let a = "default gate = 1\nlabel start:\n    \"The gate.\"\n    jump gate\n";
        let b = "label home:\n    jump gate\n# The gate.\nlabel gate:\n    $ gate += 1\n    jump gate\n";
        write("Story/a.rks", a);
        write("Story/b.rks", b);
        let mut st = State::new(project, crate::scene::Scene::new());
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        st.story.open(&st.project, "Story/a.rks").unwrap();
        st.story.check(&st.project);
        let k = look();
        let run = |st: &mut State, events| panel(&ctx, &k, st, events);
        let none = Modifiers::NONE;
        let cursor = |rel: &str| {
            let state = TextEditState::load(&ctx, text_id(rel)).unwrap();
            let range = state.cursor.char_range().unwrap();
            (range.secondary.index.0, range.primary.index.0)
        };
        run(&mut st, vec![vec![], vec![]]);
        // From the `gate` that is jumped to, to its label in b.
        let at = a.rfind("gate").unwrap();
        st.story.files.get_mut("Story/a.rks").unwrap().show(at + 2, at + 2);
        run(&mut st, vec![vec![], key(Key::F12, none), vec![], vec![]]);
        assert_eq!(st.story.open.as_deref(), Some("Story/b.rks"));
        let label = b.find("label gate").unwrap() + 6;
        assert_eq!(cursor("Story/b.rks"), (label, label + 4));
        // And back to where it was.
        run(&mut st, vec![key(Key::ArrowLeft, Modifiers::ALT), vec![], vec![]]);
        assert_eq!(st.story.open.as_deref(), Some("Story/a.rks"));
        assert_eq!(cursor("Story/a.rks"), (at + 2, at + 2));
        // A new name for the label alone, in both scripts.
        run(&mut st, vec![key(Key::F2, none), vec![], vec![]]);
        assert_eq!(st.story.find.here, [(at, at + 4)]);
        let typed = vec![egui::Event::Text("door".to_owned())];
        run(&mut st, vec![typed, vec![], key(Key::Enter, none), vec![], vec![]]);
        assert_eq!(st.story.files["Story/a.rks"].text, a.replace("jump gate", "jump door"));
        let both = b.replace("jump gate", "jump door").replace("label gate", "label door");
        assert_eq!(st.story.files["Story/b.rks"].text, both);
        assert_eq!(cursor("Story/a.rks"), (at, at + 4));
        // The text has the keyboard again, and undo takes it back.
        run(&mut st, vec![key(Key::Z, Modifiers::COMMAND), vec![]]);
        assert_eq!(st.story.files["Story/a.rks"].text, a);
        // A name that another thing has is refused.
        st.story.check(&st.project);
        let start = a.find("start").unwrap();
        st.story.files.get_mut("Story/a.rks").unwrap().show(start, start);
        run(&mut st, vec![vec![], key(Key::F2, none), vec![], vec![]]);
        let typed = vec![egui::Event::Text("home".to_owned())];
        run(&mut st, vec![typed, vec![], key(Key::Enter, none), vec![], vec![]]);
        assert_eq!(st.story.files["Story/a.rks"].text, a);
        run(&mut st, vec![key(Key::Escape, none), vec![], vec![]]);
        assert!(!st.story.find.marks());
        // The outline goes to a name as well.
        let shift = Modifiers::COMMAND | Modifiers::SHIFT;
        let typed = vec![egui::Event::Text("hom".to_owned())];
        run(&mut st, vec![key(Key::O, shift), vec![], vec![], typed, vec![]]);
        run(&mut st, vec![key(Key::Enter, none), vec![], vec![]]);
        assert_eq!(st.story.open.as_deref(), Some("Story/b.rks"));
        assert_eq!(st.story.files["Story/b.rks"].line, 0);
        std::fs::remove_dir_all(&st.project.root).unwrap();
    }

    #[test]
    fn what_fits_is_offered_while_typing() {
        let project = project("suggest");
        let a = "define r = Character(\"Rin\", image=\"rin\")\nactor rin:\n    expression happy = face(eyes=1)\ninit python:\n    def give(what, times=1):\n        pass\nlabel start:\n    ";
        let b = "label gate:\n    pass\nlabel garden:\n    pass\n";
        std::fs::write(project.root.join("Story/a.rks"), a).unwrap();
        std::fs::write(project.root.join("Story/b.rks"), b).unwrap();
        let mut st = State::new(project, crate::scene::Scene::new());
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        st.story.open(&st.project, "Story/a.rks").unwrap();
        st.story.check(&st.project);
        let k = look();
        let run = |st: &mut State, events| panel(&ctx, &k, st, events);
        let press = |k: Key| key(k, Modifiers::NONE);
        let types = |t: &str| vec![vec![egui::Event::Text(t.to_owned())], vec![]];
        let own = |st: &State| st.story.files["Story/a.rks"].text[a.len()..].to_owned();
        let names = |st: &State| st.story.files["Story/a.rks"].tips.names().join(" ");
        st.story.files.get_mut("Story/a.rks").unwrap().show(a.len(), a.len());
        run(&mut st, vec![vec![], vec![]]);
        assert_eq!(names(&st), "");
        run(&mut st, types("j"));
        run(&mut st, types("u"));
        assert_eq!(names(&st), "jump");
        // A statement written asks for its label at once.
        run(&mut st, vec![press(Key::Enter), vec![]]);
        assert_eq!(own(&st), "jump ");
        assert_eq!(names(&st), "garden gate start");
        assert!(st.story.files["Story/a.rks"].tips.explains());
        run(&mut st, vec![press(Key::ArrowDown), press(Key::Tab), vec![]]);
        assert_eq!((own(&st).as_str(), names(&st).as_str()), ("jump gate", ""));
        run(&mut st, vec![key(Key::Z, Modifiers::COMMAND), vec![]]);
        assert_eq!(own(&st), "jump ");
        run(
            &mut st,
            vec![key(Key::Z, Modifiers::COMMAND | Modifiers::SHIFT), vec![]],
        );
        assert_eq!((own(&st).as_str(), names(&st).as_str()), ("jump gate", ""));
        // Someone may speak without an expression: Enter ends the line, and
        // only the arrows choose.
        run(&mut st, vec![press(Key::Enter), vec![]]);
        run(&mut st, types("show rin"));
        run(&mut st, types(" "));
        assert!(names(&st).starts_with("happy "), "{}", names(&st));
        run(&mut st, vec![press(Key::Enter), vec![]]);
        assert_eq!(
            (own(&st).as_str(), names(&st).as_str()),
            ("jump gate\n    show rin \n    ", "")
        );
        // Escape takes the list away, not the keyboard, and Ctrl+Space asks
        // for it.
        run(&mut st, types("ju"));
        run(&mut st, vec![press(Key::Escape), vec![]]);
        assert_eq!(names(&st), "");
        run(&mut st, vec![key(Key::Space, Modifiers::COMMAND), vec![]]);
        assert_eq!(names(&st), "jump");
        for _ in 0..2 {
            run(&mut st, vec![press(Key::Backspace), vec![]]);
        }
        assert_eq!(names(&st), "");
        // The values of a call, while its brackets are written.
        let hint = |st: &State| st.story.files["Story/a.rks"].tips.hint().map(str::to_owned);
        run(&mut st, types("$ giv"));
        run(&mut st, vec![press(Key::Enter), vec![]]);
        assert!(own(&st).ends_with("$ give()"), "{}", own(&st));
        assert_eq!(hint(&st).as_deref(), Some("what"));
        run(&mut st, types("1"));
        run(&mut st, types(","));
        assert_eq!(hint(&st).as_deref(), Some("times=1"));
        run(&mut st, vec![press(Key::End), vec![]]);
        assert_eq!(hint(&st), None);
        std::fs::remove_dir_all(&st.project.root).unwrap();
    }

    #[test]
    fn a_word_is_found_and_replaced_in_all_scripts() {
        let project = project("find");
        let write = |rel: &str, text: &str| std::fs::write(project.root.join(rel), text).unwrap();
        write("Story/a.rks", "label start:\n    jump gate\n    jump gate\n");
        write("Story/b.rks", "label gate:\n    return\n");
        let mut st = State::new(project, crate::scene::Scene::new());
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        st.story.open(&st.project, "Story/a.rks").unwrap();
        st.story.check(&st.project);
        let k = look();
        let run = |st: &mut State, events| panel(&ctx, &k, st, events);
        let typed = |text: &str| vec![egui::Event::Text(text.to_owned())];
        let selected = |st: &mut State| {
            let state = TextEditState::load(&ctx, text_id("Story/a.rks"));
            let own = state.and_then(|s| s.cursor.char_range());
            let own = own.map(|r| (r.secondary.index.0, r.primary.index.0));
            st.story.find.at.or(own).unwrap()
        };
        run(&mut st, vec![vec![], vec![]]);
        run(
            &mut st,
            vec![key(Key::F, Modifiers::COMMAND), vec![], typed("gate"), vec![]],
        );
        assert_eq!(st.story.find.here, [(22, 26), (36, 40)]);
        // Enter goes through them and around the end, and keeps the
        // keyboard in the search.
        let enter = || key(Key::Enter, Modifiers::NONE);
        run(&mut st, vec![enter(), vec![]]);
        assert_eq!(selected(&mut st), (22, 26));
        run(&mut st, vec![enter(), vec![]]);
        assert_eq!(selected(&mut st), (36, 40));
        run(&mut st, vec![key(Key::F3, Modifiers::NONE), vec![]]);
        assert_eq!(selected(&mut st), (22, 26));
        run(&mut st, vec![key(Key::F3, Modifiers::SHIFT), vec![]]);
        assert_eq!(selected(&mut st), (36, 40));
        // Escape closes it and gives the script the keyboard.
        ctx.memory_mut(|m| m.request_focus(text_id("Story/a.rks").with("find")));
        run(&mut st, vec![vec![], key(Key::Escape, Modifiers::NONE), vec![]]);
        assert!(!st.story.find.is_open());
        assert!(ctx.memory(|m| m.has_focus(text_id("Story/a.rks"))));
        // The second one alone, then all in both scripts.
        let shift = Modifiers::COMMAND | Modifiers::SHIFT;
        run(
            &mut st,
            vec![key(Key::H, Modifiers::COMMAND), key(Key::F, shift), vec![]],
        );
        ctx.memory_mut(|m| m.request_focus(text_id("Story/a.rks").with("with")));
        run(&mut st, vec![vec![], typed("door"), vec![], enter(), vec![]]);
        assert_eq!(
            st.story.files["Story/a.rks"].text,
            "label start:\n    jump gate\n    jump door\n"
        );
        run(&mut st, vec![key(Key::Enter, Modifiers::COMMAND), vec![]]);
        assert_eq!(
            st.story.files["Story/a.rks"].text,
            "label start:\n    jump door\n    jump door\n"
        );
        assert_eq!(st.story.files["Story/b.rks"].text, "label door:\n    return\n");
        assert_eq!(st.story.unsaved().count(), 2);
        // Nothing is written before it is saved.
        let disk = std::fs::read_to_string(st.project.root.join("Story/b.rks")).unwrap();
        assert_eq!(disk, "label gate:\n    return\n");
        // To a line, and a letter in it.
        run(
            &mut st,
            vec![
                key(Key::G, Modifiers::COMMAND),
                vec![],
                typed("2:10"),
                vec![],
                enter(),
                vec![],
                vec![],
            ],
        );
        assert_eq!(selected(&mut st), (22, 22));
        assert_eq!(st.story.files["Story/a.rks"].line, 1);
        assert!(st.story.files["Story/a.rks"]
            .text
            .ends_with("jump door\n    jump door\n"));
        std::fs::remove_dir_all(&st.project.root).unwrap();
    }

    #[test]
    fn typing_goes_in_steps_and_is_undone() {
        let project = project("typing");
        let path = project.root.join("Story/a.rks");
        std::fs::write(&path, "label start:").unwrap();
        let mut file = File::read(&path).unwrap();
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let key = |key, modifiers| egui::Event::Key {
            key,
            physical_key: None,
            pressed: true,
            repeat: false,
            modifiers,
        };
        frames(&ctx, &mut file, vec![vec![], vec![]]);
        let text = |t: &str| vec![egui::Event::Text(t.to_owned())];
        frames(
            &ctx,
            &mut file,
            vec![
                vec![key(Key::End, Modifiers::NONE)],
                vec![key(Key::Enter, Modifiers::NONE)],
                text("menu:"),
                vec![key(Key::Enter, Modifiers::NONE)],
                text("x"),
                vec![key(Key::Tab, Modifiers::SHIFT)],
            ],
        );
        assert_eq!(file.text, "label start:\n    menu:\n    x");
        assert_eq!(file.line, 2);
        assert!(file.changed.is_some());
        frames(&ctx, &mut file, vec![vec![key(Key::Z, Modifiers::COMMAND)]]);
        assert_ne!(file.text, "label start:\n    menu:\n    x");
        std::fs::remove_dir_all(&project.root).unwrap();
    }
}
