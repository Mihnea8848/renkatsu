// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Story panel, where a project's story files are written.
//!
//! Every file opened stays open with its unsaved changes until the
//! project is left. The files are plain text that other programs may
//! change too, so the open one is compared with the disk now and then.

mod typing;

use std::collections::BTreeMap;
use std::path::Path;
use std::sync::Arc;

use anyhow::{bail, Context as _, Result};
use egui::text::{CCursor, CCursorRange, LayoutJob, TextFormat};
use egui::text_edit::TextEditState;
use egui::{Align2, Color32, Galley, Key, Modifiers, Pos2, Rect, Sense, Stroke, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;
use rk_script::{highlight, Diagnostic, Registry, Script, Token};

use crate::content;
use crate::kinds::Kind;
use crate::panels::toolbar;
use crate::project::{Project, STORY};
use crate::state::{Look, State};
use crate::widgets::{self, bar_divider, flat_button, glyph, icon_button};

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
    /// The text as it is drawn, for the width it was laid out at.
    laid: Option<(f32, Arc<Galley>)>,
    /// What is wrong with the text, and its labels with their lines.
    problems: Vec<Diagnostic>,
    labels: Vec<(String, u32)>,
    /// When the text last changed without a check since.
    changed: Option<f64>,
    /// The line the cursor is on, counted from 0.
    line: usize,
    /// A line to go to, counted from 0.
    go: Option<usize>,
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
            laid: None,
            problems: Vec::new(),
            labels: Vec::new(),
            changed: None,
            line: 0,
            go: Some(0),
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

    /// Reads the text again after a change.
    fn check(&mut self, rel: &str, registry: &Registry) {
        let script = Script::load([(rel, self.text.as_str())], registry);
        self.labels = script
            .label_names()
            .filter_map(|name| Some((name.to_owned(), script.ast.get(script.label(name)?).loc.line)))
            .collect();
        self.labels.sort_by_key(|l| l.1);
        self.problems = script.diagnostics;
        self.changed = None;
    }

    /// The label the cursor is in.
    fn label(&self) -> Option<&str> {
        let line = self.line as u32 + 1;
        let found = self.labels.iter().rev().find(|l| l.1 <= line)?;
        Some(&found.0)
    }

    /// The line of the next problem after the cursor, from the first one
    /// again after the last.
    fn next_problem(&self) -> Option<usize> {
        let lines = || self.problems.iter().map(|d| (d.line as usize).saturating_sub(1));
        lines().filter(|l| *l > self.line).min().or_else(|| lines().min())
    }
}

impl Story {
    /// Shows a story file, from the disk the first time.
    pub fn open(&mut self, project: &Project, rel: &str) -> Result<()> {
        if !self.files.contains_key(rel) {
            let mut file = File::read(&project.root.join(rel))?;
            file.check(rel, &self.registry);
            self.files.insert(rel.to_owned(), file);
        }
        if let Some(file) = self.files.get_mut(rel) {
            file.go = file.go.or(Some(file.line));
        }
        self.open = Some(rel.to_owned());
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
        self.open = None;
    }
}

/// The colours of a script's pieces.
fn color(k: &Look, token: Token) -> Color32 {
    match token {
        Token::Keyword => Color32::from_rgb(0x6c, 0xb0, 0xf5),
        Token::Speaker => Color32::from_rgb(0xf2, 0xa9, 0x4b),
        Token::Name => Color32::from_rgb(0xe6, 0xd3, 0x8a),
        Token::String => Color32::from_rgb(0xd8, 0xd8, 0xd8),
        Token::Tag => Color32::from_rgb(0xb3, 0x9a, 0xe6),
        Token::Field => Color32::from_rgb(0x74, 0xcf, 0xb8),
        Token::Number => Color32::from_rgb(0x9f, 0xcf, 0x8a),
        Token::Comment => k.t.text_dim,
    }
}

fn job(k: &Look, text: &str, registry: &Registry, width: f32) -> LayoutJob {
    let font = k.mono();
    let height = Some(k.d.row - 4.0);
    let format = |color| TextFormat {
        font_id: font.clone(),
        color,
        line_height: height,
        valign: egui::Align::Center,
        ..Default::default()
    };
    let mut job = LayoutJob::default();
    job.wrap.max_width = width;
    job.keep_trailing_whitespace = true;
    let mut at = 0;
    for (span, token) in highlight(text, registry) {
        let (start, end) = (span.start as usize, span.end as usize);
        if start > at {
            job.append(&text[at..start], 0.0, format(k.t.text));
        }
        job.append(&text[start..end], 0.0, format(color(k, token)));
        at = end;
    }
    job.append(&text[at..], 0.0, format(k.t.text));
    job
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
            file.check(&rel, &st.story.registry);
        }
    }
    let mut next = None;
    toolbar(ui, k, |ui| tools(ui, k, st, &rel, &mut file, &mut next));
    if file.outside.is_some() {
        outside(ui, k, &rel, &mut file);
    }
    write(ui, k, &st.story.registry, &rel, &mut file);
    match file.changed {
        Some(at) if now - at >= REST => file.check(&rel, &st.story.registry),
        Some(_) => ui.ctx().request_repaint_after_secs(REST as f32),
        None => {}
    }
    st.story.files.insert(rel, file);
    if let Some(next) = next {
        if let Err(e) = st.story.open(&st.project, &next) {
            st.log.error(format!("{e:#}"));
        }
    }
    ui.allocate_rect(body, Sense::hover());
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
fn tools(ui: &mut Ui, k: &Look, st: &mut State, rel: &str, file: &mut File, next: &mut Option<String>) {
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
    if !file.labels.is_empty() {
        let label = file.label().unwrap_or("").to_owned();
        let button = flat_button(ui, k, Some(icon::BOOKMARK_SIMPLE), &label, true, false);
        let mut go = None;
        egui::Popup::menu(&button).show(|ui| {
            egui::ScrollArea::vertical().max_height(420.0).show(ui, |ui| {
                for (name, line) in &file.labels {
                    if widgets::check_item(ui, k, *name == label, name, "").clicked() {
                        go = Some(*line as usize - 1);
                        ui.close();
                    }
                }
            });
        });
        file.go = go.or(file.go);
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
        if !file.problems.is_empty() {
            let count = file.problems.len().to_string();
            let button = flat_button(ui, k, Some(icon::X_CIRCLE), &count, false, false);
            if button.on_hover_text("Next problem").clicked() {
                file.go = file.next_problem();
            }
        }
    });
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

/// The text with its line numbers.
fn write(ui: &mut Ui, k: &Look, registry: &Registry, rel: &str, file: &mut File) {
    let t = &k.t;
    let body = ui.available_rect_before_wrap();
    let mut area = ui.new_child(UiBuilder::new().max_rect(body));
    area.set_clip_rect(body.intersect(ui.clip_rect()));
    let lines = file.text.matches('\n').count() + 1;
    let digits = lines.to_string().len().max(3) as f32;
    let gutter = digits * 8.0 + 34.0;
    let id = egui::Id::new(("story text", rel));
    if let Some(line) = file.go {
        let mut state = TextEditState::load(ui.ctx(), id).unwrap_or_default();
        let at = start_of(&file.text, line);
        // Coming back to a file keeps the place in the line.
        if line != file.line || state.cursor.char_range().is_none() {
            select(&mut state, (at, at));
            state.store(ui.ctx(), id);
        }
        ui.memory_mut(|m| m.request_focus(id));
    }
    let before = file.text.len();
    keys(ui, id, &mut file.text);
    let mut changed = file.text.len() != before;
    let scroll = egui::ScrollArea::vertical().id_salt(rel).auto_shrink(false);
    scroll.show(&mut area, |ui| {
        let whole = ui.available_rect_before_wrap();
        let laid = &mut file.laid;
        let mut layouter = |ui: &Ui, text: &dyn egui::TextBuffer, width: f32| {
            if let Some((w, galley)) = laid.as_ref() {
                if *w == width && galley.job.text == text.as_str() {
                    return galley.clone();
                }
            }
            let galley = ui.fonts_mut(|f| f.layout_job(job(k, text.as_str(), registry, width)));
            *laid = Some((width, galley.clone()));
            galley
        };
        let mut inner = ui.new_child(UiBuilder::new().max_rect(Rect::from_min_max(
            Pos2::new(whole.left() + gutter, whole.top() + 6.0),
            Pos2::new(whole.right() - 12.0, whole.bottom()),
        )));
        let current = inner.painter().add(egui::Shape::Noop);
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
        if file.go.is_some() {
            // The click that asked for the line was outside the text, which
            // took the keyboard from it.
            ui.memory_mut(|m| m.request_focus(id));
        }
        if let Some(cursor) = out.cursor_range.map(|c| c.primary) {
            let before = file.text.chars().take(cursor.index.0);
            file.line = before.filter(|c| *c == '\n').count();
        }
        let clip = ui.clip_rect();
        let pointer = ui.input(|i| i.pointer.hover_pos()).filter(|p| clip.contains(*p));
        let p = ui.painter();
        let mut line = 0;
        let mut starts = true;
        let mut wrong = None;
        for row in &out.galley.rows {
            let rect = row.rect().translate(out.galley_pos.to_vec2());
            if starts && file.go == Some(line) {
                ui.scroll_to_rect(rect, Some(egui::Align::Center));
                file.go = None;
            }
            let here = rect.bottom() >= clip.top() && rect.top() <= clip.bottom();
            if here {
                let band = Rect::from_x_y_ranges(clip.x_range(), rect.y_range());
                if line == file.line {
                    p.set(current, egui::Shape::rect_filled(band, 0.0, t.well));
                }
                let problem = file.problems.iter().find(|d| d.line as usize == line + 1);
                if starts {
                    let color = match (problem, line == file.line) {
                        (Some(_), _) => t.stop,
                        (_, true) => t.text,
                        _ => t.text_dim,
                    };
                    let at = Pos2::new(whole.left() + gutter - 16.0, rect.center().y);
                    p.text(at, Align2::RIGHT_CENTER, line + 1, k.mono(), color);
                }
                if let Some(problem) = problem {
                    if starts {
                        let at = Pos2::new(whole.left() + 12.0, rect.center().y);
                        glyph(p, k, at, icon::X_CIRCLE, 13.0, t.stop);
                    }
                    if let Some(first) = row.row.glyphs.iter().find(|g| !g.chr.is_whitespace()) {
                        let under = rect.left() + first.pos.x..=rect.right();
                        p.hline(under, rect.bottom() - 2.0, Stroke::new(1.0, t.stop));
                    }
                    if pointer.is_some_and(|p| band.contains(p)) {
                        wrong = Some(problem.message.clone());
                    }
                }
            }
            starts = row.ends_with_newline;
            line += usize::from(starts);
        }
        file.go = None;
        if let Some(message) = wrong {
            egui::Tooltip::always_open(
                ui.ctx().clone(),
                ui.layer_id(),
                id.with("wrong"),
                egui::PopupAnchor::Pointer,
            )
            .show(|ui| ui.label(message));
        }
    });
    if changed {
        file.changed = Some(ui.input(|i| i.time));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Prints how long a frame takes with a script of 15,000 lines.
    #[test]
    #[ignore = "a measurement"]
    fn a_long_script_stays_quick() {
        let k = Look {
            t: crate::theme::THEME,
            d: crate::design::Design::D.spec(),
        };
        let piece = std::fs::read_to_string(std::env::var("RK_SCRIPT").unwrap()).unwrap();
        let mut text = String::new();
        let mut n = 0;
        while text.matches('\n').count() < 15_000 {
            text += &piece.replace("label ", &format!("label l{n}_"));
            n += 1;
        }
        let registry = Registry::renkatsu();
        let ctx = egui::Context::default();
        let time = |what: &str, f: &mut dyn FnMut()| {
            let t = std::time::Instant::now();
            f();
            println!("{what}: {:.1} ms", t.elapsed().as_secs_f64() * 1000.0);
        };
        println!("{} lines, {} KB", text.matches('\n').count(), text.len() / 1024);
        time("read and check", &mut || {
            drop(Script::load([("a.rks", text.as_str())], &registry))
        });
        time("colours", &mut || drop(highlight(&text, &registry)));
        let mut last = None;
        for (what, at) in [
            ("first", 0),
            ("same", 0),
            ("letter at the top", 5),
            ("in the middle", text.len() / 2),
        ] {
            if at > 0 {
                text.insert(text.char_indices().map(|c| c.0).find(|i| *i >= at).unwrap(), 'x');
            }
            let mut out = None;
            time(&format!("frame, {what}"), &mut || {
                out = Some(ctx.run_ui(egui::RawInput::default(), |ui| {
                    let mut made = None;
                    time("  job", &mut || made = Some(job(&k, &text, &registry, 700.0)));
                    time("  layout", &mut || {
                        last = Some(ui.fonts_mut(|f| f.layout_job(made.take().unwrap())))
                    });
                    ui.painter().galley(Pos2::ZERO, last.clone().unwrap(), Color32::WHITE);
                }));
            });
            let mut out = out.unwrap();
            out.textures_delta.clear();
            time("  to triangles", &mut || drop(ctx.tessellate(out.shapes.clone(), 1.0)));
        }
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
        let script = Script::load([(first.as_str(), text.as_str())], &Registry::renkatsu());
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
        let k = Look {
            t: crate::theme::THEME,
            d: crate::design::Design::D.spec(),
        };
        let registry = Registry::renkatsu();
        for events in events {
            let input = egui::RawInput {
                screen_rect: Some(Rect::from_min_size(Pos2::ZERO, Vec2::new(600.0, 400.0))),
                events,
                ..Default::default()
            };
            let mut out = ctx.run_ui(input, |ui| write(ui, &k, &registry, "a.rks", file));
            out.textures_delta.clear();
        }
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
