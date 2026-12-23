// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Find and replace, in the script shown or in all of them, going to a
//! line by its number, and the row that shows the uses of a name and
//! renames it.

use std::collections::BTreeMap;
use std::hash::{DefaultHasher, Hash, Hasher};
use std::ops::Range;

use egui::text::{CCursor, CCursorRange, LayoutJob, TextFormat};
use egui::text_edit::TextEditState;
use egui::{Key, Modifiers, Pos2, Rect, Response, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use regex::{Regex, RegexBuilder};

use rk_script::{Names, Registry};

use super::problems::Checked;
use super::{naming, start_of, text_id, File};
use crate::kinds::Kind;
use crate::panels::toolbar;
use crate::state::Look;
use crate::theme::Theme;
use crate::widgets::{field_box, flat_button, icon_button};

/// The places shown when all scripts are searched.
const MOST: usize = 2000;
/// How tall the list of them is.
const LIST: f32 = 190.0;

#[derive(Clone, Copy, Default, PartialEq, Eq, Hash)]
struct How {
    case: bool,
    word: bool,
    pattern: bool,
}

/// What a text is searched for.
fn wanted(query: &str, how: How) -> Result<Option<Regex>, String> {
    if query.is_empty() {
        return Ok(None);
    }
    let mut text = if how.pattern {
        query.to_owned()
    } else {
        regex::escape(query)
    };
    if how.word {
        // Only where a word begins and ends: a quote beside it is no part
        // of it.
        let word = |c: Option<char>| c.is_some_and(rk_script::source::is_word_char);
        let start = if how.pattern || word(query.chars().next()) {
            r"\b"
        } else {
            ""
        };
        let end = if how.pattern || word(query.chars().last()) {
            r"\b"
        } else {
            ""
        };
        text = format!("{start}(?:{text}){end}");
    }
    let mut builder = RegexBuilder::new(&text);
    match builder.case_insensitive(!how.case).multi_line(true).build() {
        Ok(found) => Ok(Some(found)),
        // Its last line says what is wrong.
        Err(e) => Err(e.to_string().lines().last().unwrap_or_default().replace("error: ", "")),
    }
}

/// Where it is in a text. A pattern may fit nothing at all, as `a*` does:
/// that is no place.
fn places(regex: &Regex, text: &str) -> Vec<Range<usize>> {
    let all = regex.find_iter(text).map(|m| m.range());
    all.filter(|r| !r.is_empty()).collect()
}

/// The text with some of the places replaced. In a pattern's replacement
/// `$1` is its first group.
fn replaced(regex: &Regex, text: &str, places: &[Range<usize>], with: &str, pattern: bool) -> String {
    let mut out = String::new();
    let mut at = 0;
    for place in places {
        out += &text[at..place.start];
        match regex.captures_at(text, place.start).filter(|_| pattern) {
            Some(groups) => groups.expand(with, &mut out),
            None => out += with,
        }
        at = place.end;
    }
    out + &text[at..]
}

/// Bytes of a text as characters.
fn characters(text: &str, places: &[Range<usize>]) -> Vec<(usize, usize)> {
    let mut reached = (0, 0);
    let mut to = |byte: usize| {
        reached.1 += text[reached.0..byte].chars().count();
        reached.0 = byte;
        reached.1
    };
    places.iter().map(|p| (to(p.start), to(p.end))).collect()
}

/// A place in one of the scripts.
struct Hit {
    rel: String,
    /// Counted from 0.
    line: usize,
    /// In characters of the whole text.
    from: usize,
    to: usize,
    /// The line, and the bytes of it that were found.
    text: String,
    lit: Range<usize>,
}

/// The places that `found` tells of each text.
fn hits(texts: &BTreeMap<String, String>, found: impl Fn(&str, &str) -> Vec<Range<usize>>) -> Vec<Hit> {
    let mut out = Vec::new();
    for (rel, text) in texts {
        let found = found(rel, text);
        let mut line = (0, 0);
        for (place, (from, to)) in found.iter().zip(characters(text, &found)) {
            line.1 += text[line.0..place.start].matches('\n').count();
            line.0 = place.start;
            let start = text[..place.start].rfind('\n').map_or(0, |n| n + 1);
            let whole = text[start..].split('\n').next().unwrap_or_default();
            let indent = (whole.len() - whole.trim_start().len()).min(place.start - start);
            let end = |byte: usize| byte.min(start + whole.len()) - start - indent;
            out.push(Hit {
                rel: rel.clone(),
                line: line.1,
                from,
                to,
                text: whole[indent..].to_owned(),
                lit: end(place.start)..end(place.end),
            });
            if out.len() == MOST {
                return out;
            }
        }
    }
    out
}

/// The row under the toolbar.
#[derive(Clone, Copy, Default, PartialEq)]
enum Row {
    #[default]
    None,
    Find,
    Line,
    /// The uses of a name, and a new name for it.
    Name,
}

/// What is searched for, kept from script to script.
#[derive(Default)]
pub struct Find {
    row: Row,
    replacing: bool,
    everywhere: bool,
    query: String,
    with: String,
    how: How,
    line: String,
    /// The field to give the keyboard to.
    focus: bool,
    /// Wrong in the pattern.
    wrong: Option<String>,
    /// The places in the script shown, in characters, and in all scripts,
    /// each with what they were found for.
    pub here: Vec<(usize, usize)>,
    /// The place shown last. A text without the keyboard forgets what is
    /// selected in it, so it is kept here meanwhile.
    pub at: Option<(usize, usize)>,
    here_key: u64,
    all: Vec<Hit>,
    all_key: u64,
    /// The name whose uses are shown, what it is to be called, and whether
    /// it can be called something else.
    named: Option<rk_script::Key>,
    new: String,
    renames: bool,
    /// The places are newer than the last check.
    fresh: bool,
}

/// What the rows know of the scripts.
pub struct Around<'a> {
    /// All of them as they are now.
    pub texts: &'a dyn Fn() -> BTreeMap<String, String>,
    pub checked: &'a Checked,
    pub registry: &'a Registry,
    /// How many checks there were.
    pub checks: usize,
}

/// What was asked for in the row.
pub enum Ask {
    /// Show some characters of the script shown.
    Show(usize, usize),
    /// Show some characters of a script.
    Open(String, usize, usize),
    /// New texts for scripts, and how many places were replaced.
    Change(BTreeMap<String, String>, usize),
    /// As above for a new name, with the characters of the script shown to
    /// select then.
    Rename(BTreeMap<String, String>, usize, Option<(usize, usize)>),
}

fn key(of: impl Hash) -> u64 {
    let mut h = DefaultHasher::new();
    of.hash(&mut h);
    h.finish()
}

impl Find {
    pub fn is_open(&self) -> bool {
        self.row == Row::Find
    }

    /// Something found is marked in the text.
    pub fn marks(&self) -> bool {
        matches!(self.row, Row::Find | Row::Name)
    }

    /// Shows the uses of a name, and with `focus` starts to rename it.
    pub fn name(
        &mut self,
        key: rk_script::Key,
        focus: bool,
        names: &Names,
        texts: &BTreeMap<String, String>,
        registry: &Registry,
    ) {
        let own = key.name.rsplit('.').next().unwrap_or_default();
        self.new = own.to_owned();
        self.renames = names.refuses(&key, own, registry).is_none();
        self.named = Some(key);
        self.row = Row::Name;
        self.focus = focus && self.renames;
        self.fresh = true;
        self.fill(names, texts);
    }

    fn fill(&mut self, names: &Names, texts: &BTreeMap<String, String>) {
        let Some(key) = &self.named else { return };
        let mut uses: BTreeMap<&str, Vec<Range<usize>>> = BTreeMap::new();
        for (file, span) in names.uses(key) {
            uses.entry(file)
                .or_default()
                .push(span.start as usize..span.end as usize);
        }
        self.all = hits(texts, |rel, _| uses.get(rel).cloned().unwrap_or_default());
    }

    pub fn toggle(&mut self, ui: &Ui, rel: &str) {
        if self.is_open() {
            self.close(ui, rel);
        } else {
            self.row = Row::Find;
            self.focus = true;
        }
    }

    /// What is selected in the script, or would be with the keyboard in it.
    pub fn selected(&mut self, ui: &Ui, rel: &str) -> Option<(usize, usize)> {
        let id = text_id(rel);
        if ui.memory(|m| m.has_focus(id)) {
            self.at = None;
        }
        self.at.or_else(|| selection(ui, id))
    }

    /// Something else is shown now, or nothing.
    pub fn forget(&mut self) {
        self.at = None;
    }

    fn close(&mut self, ui: &Ui, rel: &str) {
        if let Some((from, to)) = self.at.take() {
            let mut state = TextEditState::load(ui.ctx(), text_id(rel)).unwrap_or_default();
            super::select(&mut state, (from, to));
            state.store(ui.ctx(), text_id(rel));
        }
        self.row = Row::None;
        self.here.clear();
        self.here_key = 0;
        ui.memory_mut(|m| m.request_focus(text_id(rel)));
    }

    /// The keys that open the rows and go through what was found, while
    /// the script or the row is written in.
    fn keys(&mut self, ui: &Ui, rel: &str, file: &File) -> Option<i32> {
        let id = text_id(rel);
        let own = [id, id.with("find"), id.with("with"), id.with("line"), id.with("name")];
        // Escape has taken the keyboard away from them already.
        let had = ui.memory(|m| own.iter().any(|id| m.had_focus_last_frame(*id)));
        if self.row != Row::None && file.help.is_none() && had {
            let escape = |i: &mut egui::InputState| i.consume_key(Modifiers::NONE, Key::Escape);
            if ui.input_mut(escape) {
                self.close(ui, rel);
                return None;
            }
        }
        if !ui.memory(|m| m.focused().is_some_and(|f| own.contains(&f))) {
            return None;
        }
        let shift = Modifiers::COMMAND | Modifiers::SHIFT;
        let pressed = |modifiers, key| ui.input_mut(|i| i.consume_key(modifiers, key));
        let everywhere = pressed(shift, Key::F);
        let find = pressed(Modifiers::COMMAND, Key::F);
        let replace = pressed(Modifiers::COMMAND, Key::H);
        if everywhere || find || replace {
            self.row = Row::Find;
            self.focus = true;
            self.everywhere = everywhere || (self.everywhere && !find);
            self.replacing |= replace;
            // What is selected is what is looked for.
            if ui.memory(|m| m.has_focus(id)) {
                if let Some((from, to)) = selection(ui, id).filter(|(from, to)| from < to) {
                    let text: String = file.text.chars().skip(from).take(to - from).collect();
                    if !text.contains('\n') {
                        self.at = Some((from, to));
                        self.query = if self.how.pattern { regex::escape(&text) } else { text };
                    }
                }
            }
        }
        if pressed(Modifiers::COMMAND, Key::G) {
            self.row = Row::Line;
            self.focus = true;
            self.line.clear();
        }
        if pressed(Modifiers::SHIFT, Key::F3) {
            return Some(-1);
        }
        pressed(Modifiers::NONE, Key::F3).then_some(1)
    }

    /// The place `step` places on from the cursor, around the end.
    fn step(&mut self, ui: &Ui, rel: &str, step: i32) -> Option<Ask> {
        let (from, to) = self.selected(ui, rel).unwrap_or_default();
        let next = if step > 0 {
            // The one the cursor is before, if it is not selected already.
            let after = self.here.iter().find(|h| h.0 >= to && **h != (from, to));
            after.or_else(|| self.here.first())
        } else {
            let before = self.here.iter().rev().find(|h| h.1 <= from);
            before.or_else(|| self.here.last())
        };
        self.at = next.copied();
        self.at.map(|(from, to)| Ask::Show(from, to))
    }

    pub fn show(&mut self, ui: &mut Ui, k: &Look, rel: &str, file: &File, around: &Around<'_>) -> Option<Ask> {
        let (texts, changes) = (around.texts, around.checks);
        let step = self.keys(ui, rel, file);
        if self.row == Row::Name {
            return self.name_row(ui, k, rel, file, around, step);
        }
        if self.row == Row::Line {
            return self.line_row(ui, k, rel, file);
        }
        if self.row != Row::Find {
            return None;
        }
        let mut ask = self.find_row(ui, k, rel, step);
        let regex = match wanted(&self.query, self.how) {
            Ok(regex) => {
                self.wrong = None;
                regex
            }
            Err(e) => {
                self.wrong = Some(e);
                None
            }
        };
        let new = key((&self.query, self.how, &file.text));
        if self.here_key != new {
            self.here_key = new;
            let found = regex.as_ref().map(|r| places(r, &file.text)).unwrap_or_default();
            self.here = characters(&file.text, &found);
        }
        if self.replacing {
            ask = self.replace_row(ui, k, rel, file, texts, regex.as_ref()).or(ask);
        }
        if self.everywhere && !self.query.is_empty() {
            let new = key((&self.query, self.how, changes, new));
            if self.all_key != new {
                self.all_key = new;
                self.all = regex
                    .as_ref()
                    .map(|r| hits(&texts(), |_, text| places(r, text)))
                    .unwrap_or_default();
            }
            ask = self.list(ui, k).or(ask);
        }
        ask
    }

    /// The uses of a name, which another name can be written over.
    fn name_row(
        &mut self,
        ui: &mut Ui,
        k: &Look,
        rel: &str,
        file: &File,
        around: &Around<'_>,
        step: Option<i32>,
    ) -> Option<Ask> {
        let named = self.named.clone()?;
        let own = named.name.rsplit('.').next().unwrap_or_default();
        let checked = around.checked;
        let new = key((around.checks, rel));
        if self.all_key != new || self.fresh {
            if !self.fresh {
                self.fill(&checked.names, &checked.texts);
            }
            self.fresh = false;
            self.all_key = new;
            let here = self.all.iter().filter(|h| h.rel == rel);
            self.here = here.map(|h| (h.from, h.to)).collect();
            self.here_key = key(&file.text);
        } else if self.here_key != key(&file.text) {
            // They are elsewhere now, until the next check.
            self.here.clear();
        }
        let mut ask = None;
        toolbar(ui, k, |ui| {
            let (picture, token) = naming::picture(&checked.given, &named);
            let (icon, _) = ui.allocate_exact_size(Vec2::splat(k.field()), Sense::hover());
            let color = token.map_or(k.t.text_dim, |_| k.t.text_bright);
            crate::widgets::glyph(ui.painter(), k, icon.center(), picture, 15.0, color);
            let mut enter = false;
            let mut why = None;
            if self.renames {
                let id = text_id(rel).with("name");
                if self.new != own {
                    why = checked.names.refuses(&named, &self.new, around.registry);
                }
                let field = field(ui, k, id, &mut self.new, "New name", wide(ui), why.is_some());
                if std::mem::take(&mut self.focus) {
                    field.request_focus();
                    let all = CCursorRange::two(CCursor::new(0), CCursor::new(own.chars().count()));
                    let mut state = TextEditState::load(ui.ctx(), id).unwrap_or_default();
                    state.cursor.set_char_range(Some(all));
                    state.store(ui.ctx(), id);
                }
                // The text gets the keyboard back at once, but not this Enter.
                enter = field.lost_focus() && ui.input_mut(|i| i.consume_key(Modifiers::NONE, Key::Enter));
                let ready = why.is_none() && self.new != own;
                let button = ui.add_enabled_ui(ready, |ui| flat_button(ui, k, None, "Rename", false, ready));
                enter |= button.inner.clicked();
                if enter && !ready {
                    if why.is_some() {
                        field.request_focus();
                    } else {
                        self.close(ui, rel);
                    }
                    enter = false;
                }
            } else {
                ui.label(egui::RichText::new(own).font(k.mono()).color(k.t.text_bright));
            }
            ui.add_space(4.0);
            let (text, color) = match why {
                Some(why) => (why, k.t.stop),
                None => {
                    let mut scripts: Vec<&str> = self.all.iter().map(|h| h.rel.as_str()).collect();
                    scripts.dedup();
                    (naming::count(self.all.len(), scripts.len()), k.t.text_dim)
                }
            };
            ui.add(egui::Label::new(egui::RichText::new(text).font(k.font()).color(color)).truncate());
            if enter {
                ask = self.rename(ui, rel, own, around);
                self.close(ui, rel);
            }
            self.closing(ui, k, rel);
        });
        if self.row == Row::Name {
            ask = self.list(ui, k).or(ask);
        }
        ask.or_else(|| step.and_then(|step| self.step(ui, rel, step)))
    }

    fn rename(&mut self, ui: &Ui, rel: &str, own: &str, around: &Around<'_>) -> Option<Ask> {
        let named = self.named.as_ref()?;
        // As the scripts are now, not at the last check.
        let texts = (around.texts)();
        let names = Names::read(texts.iter().map(|(r, t)| (r.as_str(), t.as_str())), around.registry);
        if names.refuses(named, &self.new, around.registry).is_some() {
            return None;
        }
        let cursor = naming::cursor(ui, rel);
        let (old, new) = (own.chars().count(), self.new.chars().count());
        let mut count = 0;
        let mut at = None;
        let mut changed = BTreeMap::new();
        for (file, text) in &texts {
            let uses = names.uses(named).filter(|u| u.0 == file);
            let uses = uses.map(|(_, s)| s.start as usize..s.end as usize);
            // One that Python imports under another name keeps that.
            let spans: Vec<Range<usize>> = uses.filter(|s| text[s.clone()] == *own).collect();
            if spans.is_empty() {
                continue;
            }
            count += spans.len();
            if file == rel {
                // The cursor stays at the use it is at, or at the next.
                let all = characters(text, &spans);
                let n = all.iter().position(|u| u.1 >= cursor).unwrap_or(all.len() - 1);
                let from = all[n].0 + n * new - n * old;
                at = Some((from, from + new));
            }
            let mut out = String::new();
            let mut done = 0;
            for span in spans {
                out += &text[done..span.start];
                out += &self.new;
                done = span.end;
            }
            changed.insert(file.clone(), out + &text[done..]);
        }
        Some(Ask::Rename(changed, count, at))
    }

    fn line_row(&mut self, ui: &mut Ui, k: &Look, rel: &str, file: &File) -> Option<Ask> {
        let mut ask = None;
        toolbar(ui, k, |ui| {
            let id = text_id(rel).with("line");
            let most = file.text.matches('\n').count() + 1;
            let hint = format!("Line, 1 to {most}");
            let field = field(ui, k, id, &mut self.line, &hint, 160.0, false);
            if std::mem::take(&mut self.focus) {
                field.request_focus();
            }
            // The text gets the keyboard back at once, but not this Enter.
            let entered = field.lost_focus() && ui.input_mut(|i| i.consume_key(Modifiers::NONE, Key::Enter));
            if entered || flat_button(ui, k, None, "Go", false, true).clicked() {
                // A line, or a line and a letter in it, as in 12:8.
                let mut numbers = self.line.split(':').map(|n| n.trim().parse::<usize>().ok());
                if let Some(line) = numbers.next().flatten() {
                    let line = line.clamp(1, most) - 1;
                    let mut at = start_of(&file.text, line);
                    if let Some(column) = numbers.next().flatten() {
                        let length = file.text.split('\n').nth(line).map_or(0, |l| l.chars().count());
                        let indent = file.text.split('\n').nth(line);
                        let indent = indent.map_or(0, |l| l.chars().take_while(|c| *c == ' ').count());
                        at = at - indent + (column.max(1) - 1).min(length);
                    }
                    ask = Some(Ask::Show(at, at));
                    self.close(ui, rel);
                }
            }
            self.closing(ui, k, rel);
        });
        ask
    }

    fn closing(&mut self, ui: &mut Ui, k: &Look, rel: &str) {
        ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
            if icon_button(ui, k, icon::X, false)
                .on_hover_text("Close (Escape)")
                .clicked()
            {
                self.close(ui, rel);
            }
        });
    }

    fn find_row(&mut self, ui: &mut Ui, k: &Look, rel: &str, mut step: Option<i32>) -> Option<Ask> {
        toolbar(ui, k, |ui| {
            let caret = if self.replacing {
                icon::CARET_DOWN
            } else {
                icon::CARET_RIGHT
            };
            if icon_button(ui, k, caret, false)
                .on_hover_text("Replace (Ctrl+H)")
                .clicked()
            {
                self.replacing = !self.replacing;
            }
            let id = text_id(rel).with("find");
            let found = field(ui, k, id, &mut self.query, "Find", wide(ui), self.wrong.is_some());
            if std::mem::take(&mut self.focus) {
                found.request_focus();
                let all = CCursorRange::two(CCursor::new(0), CCursor::new(self.query.chars().count()));
                let mut state = TextEditState::load(ui.ctx(), id).unwrap_or_default();
                state.cursor.set_char_range(Some(all));
                state.store(ui.ctx(), id);
            }
            if found.lost_focus() && ui.input(|i| i.key_pressed(Key::Enter)) {
                step = Some(if ui.input(|i| i.modifiers.shift) { -1 } else { 1 });
                found.request_focus();
            }
            if let Some(wrong) = &self.wrong {
                found.on_hover_text(wrong);
            }
            for (on, text, hint) in [
                (&mut self.how.case, "Aa", "Match case"),
                (&mut self.how.word, "ab", "Whole words"),
                (&mut self.how.pattern, ".*", "Regular expression"),
            ] {
                if toggle(ui, k, text, *on).on_hover_text(hint).clicked() {
                    *on = !*on;
                }
            }
            if icon_button(ui, k, icon::FILES, self.everywhere)
                .on_hover_text("All scripts (Ctrl+Shift+F)")
                .clicked()
            {
                self.everywhere = !self.everywhere;
            }
            if !self.query.is_empty() {
                let selected = self.selected(ui, rel);
                let count = self.here.len();
                let text = match self.here.iter().position(|h| Some(*h) == selected) {
                    _ if self.wrong.is_some() => "Not a pattern".to_owned(),
                    _ if count == 0 => "Nothing found".to_owned(),
                    Some(n) => format!("{} of {count}", n + 1),
                    None => format!("{count} found"),
                };
                ui.add_space(4.0);
                let bad = count == 0 || self.wrong.is_some();
                let color = if bad { k.t.stop } else { k.t.text_dim };
                ui.label(egui::RichText::new(text).font(k.font()).color(color));
            }
            if !self.here.is_empty() {
                if icon_button(ui, k, icon::ARROW_UP, false)
                    .on_hover_text("Previous (Shift+F3)")
                    .clicked()
                {
                    step = Some(-1);
                }
                if icon_button(ui, k, icon::ARROW_DOWN, false)
                    .on_hover_text("Next (F3)")
                    .clicked()
                {
                    step = Some(1);
                }
            }
            self.closing(ui, k, rel);
        });
        step.and_then(|step| self.step(ui, rel, step))
    }

    fn replace_row(
        &mut self,
        ui: &mut Ui,
        k: &Look,
        rel: &str,
        file: &File,
        texts: &dyn Fn() -> BTreeMap<String, String>,
        regex: Option<&Regex>,
    ) -> Option<Ask> {
        let mut ask = None;
        toolbar(ui, k, |ui| {
            ui.add_space(k.field() + ui.spacing().item_spacing.x);
            let id = text_id(rel).with("with");
            let every = ui.memory(|m| m.has_focus(id));
            let every = every && ui.input_mut(|i| i.consume_key(Modifiers::COMMAND, Key::Enter));
            let with = field(ui, k, id, &mut self.with, "Replace with", wide(ui), false);
            let entered = with.lost_focus() && ui.input(|i| i.key_pressed(Key::Enter));
            if entered {
                with.request_focus();
            }
            let one = flat_button(ui, k, None, "Replace", false, true)
                .on_hover_text("Enter")
                .clicked()
                || entered;
            let name = if self.everywhere {
                "Replace in all scripts"
            } else {
                "Replace all"
            };
            let all = flat_button(ui, k, None, name, false, true)
                .on_hover_text("Ctrl+Enter")
                .clicked()
                || every;
            let Some(regex) = regex else { return };
            if one {
                // The place selected, or else the next one is shown first.
                let selected = self.selected(ui, rel);
                let found = places(regex, &file.text);
                let at = self.here.iter().position(|h| Some(*h) == selected);
                ask = match at.and_then(|n| found.get(n..=n)) {
                    Some(place) => {
                        let new = replaced(regex, &file.text, place, &self.with, self.how.pattern);
                        Some(Ask::Change([(rel.to_owned(), new)].into(), 1))
                    }
                    None => self.step(ui, rel, 1),
                };
            }
            if all {
                let texts = if self.everywhere {
                    texts()
                } else {
                    [(rel.to_owned(), file.text.clone())].into()
                };
                let mut count = 0;
                let mut changed = BTreeMap::new();
                for (rel, text) in texts {
                    let found = places(regex, &text);
                    if !found.is_empty() {
                        count += found.len();
                        changed.insert(rel, replaced(regex, &text, &found, &self.with, self.how.pattern));
                    }
                }
                ask = (count > 0).then_some(Ask::Change(changed, count));
            }
        });
        ask
    }

    /// The places in the scripts, by script.
    fn list(&self, ui: &mut Ui, k: &Look) -> Option<Ask> {
        let t = &k.t;
        if self.all.is_empty() {
            return None;
        }
        let row = k.d.row - 2.0;
        // A row for each script, and one for each of its places.
        let mut rows: Vec<(&Hit, bool)> = Vec::new();
        for (i, hit) in self.all.iter().enumerate() {
            if i == 0 || self.all[i - 1].rel != hit.rel {
                rows.push((hit, true));
            }
            rows.push((hit, false));
        }
        let mut ask = None;
        let tall = (rows.len() as f32 * row + 6.0).min(LIST);
        let (body, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), tall), Sense::hover());
        ui.painter().rect_filled(body, 0.0, t.panel);
        let mut area = ui.new_child(egui::UiBuilder::new().max_rect(body));
        area.set_clip_rect(body.intersect(ui.clip_rect()));
        area.spacing_mut().item_spacing = Vec2::ZERO;
        let scroll = egui::ScrollArea::vertical().id_salt("found").auto_shrink(false);
        scroll.show_rows(&mut area, row, rows.len(), |ui, shown| {
            for (hit, head) in &rows[shown] {
                let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), row), Sense::click());
                let y = rect.center().y;
                let p = ui.painter();
                if resp.hovered() {
                    p.rect_filled(rect, 0.0, t.row_hover);
                }
                let left = |x: f32| Pos2::new(rect.left() + x, y);
                if *head {
                    let count = self.all.iter().filter(|h| h.rel == hit.rel).count();
                    let name = hit.rel.strip_prefix("Story/").unwrap_or(&hit.rel);
                    let glyph = Kind::Script.glyph();
                    crate::widgets::glyph(p, k, left(17.0), glyph, 14.0, Kind::Script.color());
                    let end = p.text(left(30.0), egui::Align2::LEFT_CENTER, name, k.font(), t.text_bright);
                    let at = Pos2::new(end.right() + 8.0, y);
                    p.text(at, egui::Align2::LEFT_CENTER, count, k.small(), t.text_dim);
                } else {
                    let number = hit.line + 1;
                    p.text(left(66.0), egui::Align2::RIGHT_CENTER, number, k.mono(), t.text_dim);
                    let mut job = LayoutJob::default();
                    let mut put = |text: &str, color, background| {
                        let format = TextFormat {
                            background,
                            ..TextFormat::simple(k.mono(), color)
                        };
                        job.append(text, 0.0, format);
                    };
                    let none = egui::Color32::TRANSPARENT;
                    put(&hit.text[..hit.lit.start], t.text, none);
                    put(&hit.text[hit.lit.clone()], t.text_bright, Theme::glass(t.accent, 90));
                    put(&hit.text[hit.lit.end..], t.text, none);
                    job.wrap.max_rows = 1;
                    job.wrap.max_width = rect.width() - 90.0;
                    let galley = p.layout_job(job);
                    p.galley(left(80.0) - Vec2::new(0.0, galley.size().y / 2.0), galley, t.text);
                }
                if resp.clicked() {
                    ask = Some(Ask::Open(hit.rel.clone(), hit.from, hit.to));
                }
            }
        });
        let bottom = Rect::from_min_max(body.left_bottom() - Vec2::new(0.0, 1.0), body.right_bottom());
        ui.painter().rect_filled(bottom, 0.0, t.border);
        ask
    }
}

/// How wide the fields are: what the buttons beside them leave.
fn wide(ui: &Ui) -> f32 {
    (ui.available_width() - 330.0).clamp(90.0, 300.0)
}

/// The characters selected in a text, in order.
pub fn selection(ui: &Ui, id: egui::Id) -> Option<(usize, usize)> {
    let range = TextEditState::load(ui.ctx(), id)?.cursor.char_range()?;
    let (a, b) = (range.primary.index.0, range.secondary.index.0);
    Some((a.min(b), a.max(b)))
}

fn field(ui: &mut Ui, k: &Look, id: egui::Id, text: &mut String, hint: &str, width: f32, bad: bool) -> Response {
    let (rect, _) = ui.allocate_exact_size(Vec2::new(width, k.field()), Sense::hover());
    let active = ui.memory(|m| m.has_focus(id));
    field_box(ui.painter(), k, rect, ui.rect_contains_pointer(rect), active);
    let layout = egui::Layout::left_to_right(egui::Align::Center);
    let inner = rect.shrink2(Vec2::new(8.0, 0.0));
    let mut child = ui.new_child(egui::UiBuilder::new().max_rect(inner).layout(layout));
    child.add(
        egui::TextEdit::singleline(text)
            .id(id)
            .font(k.mono())
            .text_color(if bad { k.t.stop } else { k.t.text })
            .hint_text(egui::RichText::new(hint).font(k.font()).color(k.t.text_dim))
            .frame(egui::Frame::NONE)
            .margin(egui::Margin::ZERO)
            .desired_width(inner.width()),
    )
}

/// A small button with letters on it that is on or off.
fn toggle(ui: &mut Ui, k: &Look, text: &str, on: bool) -> Response {
    let (rect, resp) = ui.allocate_exact_size(Vec2::splat(k.field()), Sense::click());
    crate::widgets::icon_cell(ui, k, rect, &resp, "", on);
    let color = match (on, resp.hovered()) {
        (true, _) => k.t.select_bright,
        (_, true) => k.t.text_bright,
        _ => k.t.text,
    };
    ui.painter()
        .text(rect.center(), egui::Align2::CENTER_CENTER, text, k.mono(), color);
    resp
}

#[cfg(test)]
mod tests {
    use super::*;

    fn how(case: bool, word: bool, pattern: bool) -> How {
        How { case, word, pattern }
    }

    fn found(query: &str, how: How, text: &str) -> Vec<(usize, usize)> {
        let regex = wanted(query, how).unwrap().unwrap();
        characters(text, &places(&regex, text))
    }

    #[test]
    fn words_are_found_as_asked() {
        let text = "Réa rea, great (a.b)";
        assert_eq!(found("rea", how(false, false, false), text), [(4, 7), (10, 13)]);
        assert_eq!(found("réa", how(false, false, false), text), [(0, 3)]);
        assert_eq!(found("réa", how(true, false, false), text), []);
        assert_eq!(found("rea", how(false, true, false), text), [(4, 7)]);
        // What means something in a pattern is only itself.
        assert_eq!(found("(a.b)", how(false, true, false), text), [(15, 20)]);
        assert_eq!(found("r.a", how(false, false, true), text), [(0, 3), (4, 7), (10, 13)]);
        assert_eq!(found("x*", how(false, false, true), text), []);
        assert!(wanted("", how(false, false, false)).unwrap().is_none());
        assert!(wanted("(a", how(false, false, true)).is_err());
    }

    #[test]
    fn places_are_replaced_with_what_a_pattern_caught() {
        let text = "show rin happy\nshow aki sad\n";
        let regex = wanted(r"show (\w+)", how(false, false, true)).unwrap().unwrap();
        let all = places(&regex, text);
        assert_eq!(
            replaced(&regex, text, &all, "hide $1", true),
            "hide rin happy\nhide aki sad\n"
        );
        assert_eq!(
            replaced(&regex, text, &all[1..], "hide $1", false),
            "show rin happy\nhide $1 sad\n"
        );
    }

    #[test]
    fn all_scripts_are_searched() {
        let texts = [
            ("Story/a.rks".to_owned(), "é\n    jump gate\n".to_owned()),
            ("Story/b.rks".to_owned(), "label gate:\n    jump gate\n".to_owned()),
        ];
        let regex = wanted("gate", How::default()).unwrap().unwrap();
        let told: Vec<_> = hits(&texts.into(), |_, text| places(&regex, text))
            .iter()
            .map(|h| {
                (
                    h.rel.clone(),
                    h.line,
                    h.from,
                    h.text.clone(),
                    h.text[h.lit.clone()].to_owned(),
                )
            })
            .collect();
        let own = |s: &str| s.to_owned();
        assert_eq!(
            told,
            [
                (own("Story/a.rks"), 1, 11, own("jump gate"), own("gate")),
                (own("Story/b.rks"), 0, 6, own("label gate:"), own("gate")),
                (own("Story/b.rks"), 1, 21, own("jump gate"), own("gate")),
            ]
        );
    }
}
