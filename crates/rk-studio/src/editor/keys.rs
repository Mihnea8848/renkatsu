// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The keys that a story file takes its own way, and its other cursors.
//! The text box knows one cursor, so with more of them every key is done
//! here, on all of them.

use egui::text_edit::TextEditState;
use egui::{Event, Key, Modifiers, Ui};
use rk_script::source::is_word_char;
use rk_script::Registry;

use super::typing::{self, Selection, Way};
use super::{select, File};

/// What Ctrl+C without a selection copied: whole lines, which go before
/// the line they are pasted in.
fn copied_lines() -> egui::Id {
    egui::Id::new("story lines copied")
}

/// What is done with the lines that are folded.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Fold {
    Close,
    Open,
    CloseAll,
    OpenAll,
}

struct Edit<'a> {
    text: &'a mut String,
    /// The cursor the text box knows.
    main: Selection,
    others: &'a mut Vec<Selection>,
    registry: &'a Registry,
}

impl Edit<'_> {
    fn all(&self) -> Vec<Selection> {
        let mut all = self.others.clone();
        all.push(self.main);
        all.sort_by_key(|s| s.0.min(s.1));
        all
    }

    /// Makes the same change at every cursor.
    fn each(&mut self, change: impl Fn(&mut String, Selection) -> Selection) {
        if self.others.is_empty() {
            self.main = change(self.text, self.main);
            return;
        }
        let last = self.others.len();
        let mut all = std::mem::take(self.others);
        all.push(self.main);
        let mut order: Vec<usize> = (0..all.len()).collect();
        order.sort_by_key(|i| std::cmp::Reverse(all[*i].0.min(all[*i].1)));
        let mut count = self.text.chars().count();
        for (n, i) in order.iter().enumerate() {
            all[*i] = change(self.text, all[*i]);
            let new = self.text.chars().count();
            // Those after it move along.
            let by = |at: usize| (at + new).saturating_sub(count);
            for later in &order[..n] {
                all[*later] = (by(all[*later].0), by(all[*later].1));
            }
            count = new;
        }
        for s in &mut all {
            *s = (s.0.min(count), s.1.min(count));
        }
        self.main = all[last];
        all.truncate(last);
        *self.others = all;
        self.merge();
    }

    /// Cursors that met are one.
    fn merge(&mut self) {
        let mut kept: Vec<Selection> = vec![self.main];
        for s in std::mem::take(self.others) {
            let (from, to) = (s.0.min(s.1), s.0.max(s.1));
            let meets = |k: &Selection| {
                let (a, b) = (k.0.min(k.1), k.0.max(k.1));
                (from, to) == (a, b) || from < b && a < to
            };
            if !kept.iter().any(meets) {
                kept.push(s);
            }
        }
        kept.remove(0);
        *self.others = kept;
    }

    fn go(&mut self, way: Way, words: bool, extend: bool) {
        self.each(|text, s| {
            let ends = (s.0.min(s.1), s.0.max(s.1));
            // From a selection, to its end.
            let at = match way {
                Way::Left if !extend && !words && s.0 != s.1 => ends.0,
                Way::Right if !extend && !words && s.0 != s.1 => ends.1,
                _ => typing::step(text, s.1, way, words),
            };
            (if extend { s.0 } else { at }, at)
        });
    }

    fn selected(&self, s: Selection) -> &str {
        let (a, b) = (s.0.min(s.1), s.0.max(s.1));
        let mut at = self.text.char_indices().map(|c| c.0).chain([self.text.len()]);
        let from = at.nth(a).unwrap_or(self.text.len());
        let to = if b > a { at.nth(b - a - 1) } else { Some(from) };
        &self.text[from..to.unwrap_or(self.text.len())]
    }

    /// Ctrl+D: the word at the cursor, then another cursor at the next
    /// place with the same text. With `all`, at every one.
    fn next(&mut self, all: bool) {
        if self.main.0 == self.main.1 {
            let chars: Vec<char> = self.text.chars().collect();
            let at = self.main.1;
            let before = chars[..at].iter().rev().take_while(|c| is_word_char(**c)).count();
            let after = chars[at..].iter().take_while(|c| is_word_char(**c)).count();
            self.main = (at - before, at + after);
            if !all {
                return;
            }
        }
        let word = self.selected(self.main).to_owned();
        if word.is_empty() {
            return;
        }
        let long = word.chars().count();
        // Only as a word of its own, when it is one.
        let whole = word.chars().all(is_word_char);
        let mut places = Vec::new();
        let (mut last, mut count) = (0, 0);
        for (at, _) in self.text.match_indices(&word) {
            let before = self.text[..at].chars().next_back();
            let after = self.text[at + word.len()..].chars().next();
            if whole && [before, after].into_iter().flatten().any(is_word_char) {
                continue;
            }
            count += self.text[last..at].chars().count();
            last = at;
            places.push((count, count + long));
        }
        let taken = self.all();
        let taken = |p: &Selection| taken.iter().any(|t| (t.0.min(t.1), t.0.max(t.1)) == *p);
        if all {
            self.others.extend(places.into_iter().filter(|p| !taken(p)));
            return self.merge();
        }
        // The next one, and from the start after the last.
        let from = self.main.0.max(self.main.1);
        let after = places.partition_point(|p| p.0 < from);
        let next = places[after..].iter().chain(&places[..after]).find(|p| !taken(p));
        if let Some(next) = next {
            self.others.push(self.main);
            self.main = *next;
        }
    }

    /// Ctrl+Alt+Up and Down: another cursor in the line before or after.
    fn beside(&mut self, down: bool) {
        let all = self.all();
        let from = if down { all[all.len() - 1] } else { all[0] };
        let way = if down { Way::Down } else { Way::Up };
        let at = typing::step(self.text, from.1, way, false);
        let line = |at: usize| self.text.chars().take(at).filter(|c| *c == '\n').count();
        if line(at) != line(from.1) {
            self.others.push(self.main);
            self.main = (at, at);
            self.merge();
        }
    }

    /// The text that is copied, and whether that is whole lines.
    fn copied(&self) -> (String, bool) {
        let all = self.all();
        if all.iter().all(|s| s.0 == s.1) {
            let mut lines: Vec<Selection> = all.iter().map(|s| typing::whole(self.text, *s)).collect();
            lines.dedup();
            let mut out: String = lines.iter().map(|s| self.selected(*s)).collect();
            if !out.ends_with('\n') {
                out.push('\n');
            }
            return (out, true);
        }
        let parts: Vec<&str> = all.iter().map(|s| self.selected(*s)).collect();
        (parts.join("\n"), false)
    }

    fn paste(&mut self, new: &str, lines: bool) {
        let parts: Vec<&str> = new.trim_end_matches('\n').split('\n').collect();
        if !self.others.is_empty() && parts.len() == self.others.len() + 1 {
            // Each gets the one that was copied there.
            let order = self.all();
            let at = |s: Selection| order.iter().position(|o| *o == s).unwrap_or(0);
            return self.each(|text, s| typing::insert(text, s, parts[at(s)]));
        }
        self.each(|text, s| {
            if !lines || s.0 != s.1 {
                return typing::insert(text, s, new);
            }
            let (start, _) = typing::whole(text, s);
            let by = typing::insert(text, (start, start), new).1 - start;
            (s.0 + by, s.1 + by)
        });
    }

    fn typed(&mut self, new: &str) {
        let registry = self.registry;
        let mut chars = new.chars();
        if let (Some(c), None) = (chars.next(), chars.next()) {
            if "\"'`()[]{}".contains(c) {
                return self.each(|text, s| {
                    let inside = inside(text, s, registry);
                    typing::pair(text, s, c, inside).unwrap_or_else(|| typing::insert(text, s, new))
                });
            }
        }
        self.each(|text, s| typing::insert(text, s, new));
    }

    fn back(&mut self, words: bool) {
        let registry = self.registry;
        self.each(|text, s| {
            if words {
                return typing::erase(text, s, Way::Left, true);
            }
            let at = typing::backspace(text, s).or_else(|| {
                let inside = inside(text, s, registry);
                typing::unpair(text, s, inside)
            });
            at.unwrap_or_else(|| typing::erase(text, s, Way::Left, false))
        });
    }
}

fn inside(text: &str, s: Selection, registry: &Registry) -> rk_script::Inside {
    let at = super::naming::byte(text, s.0.min(s.1));
    rk_script::inside(text, at, registry)
}

/// What an event is to the story file.
enum Mine {
    Text(String),
    Key(Key, Modifiers),
    Paste(String),
    Copy,
    Cut,
}

/// The keys that are taken here with one cursor too.
fn own(key: Key, m: Modifiers) -> bool {
    let held = (m.command, m.shift, m.alt);
    match key {
        Key::Tab => !m.command && !m.alt,
        Key::Enter => !m.alt && !m.shift,
        Key::Slash | Key::D => held == (true, false, false),
        Key::K | Key::L => held == (true, true, false),
        Key::Home => !m.command && !m.alt,
        Key::ArrowUp | Key::ArrowDown => m.alt,
        Key::Backspace => held == (false, false, false),
        Key::OpenBracket | Key::OpenCurlyBracket | Key::CloseBracket | Key::CloseCurlyBracket => {
            held == (true, true, false)
        }
        _ => false,
    }
}

/// The keys that move or change a text and are the text box's with one
/// cursor.
fn others(key: Key, m: Modifiers) -> bool {
    use Key::{ArrowDown, ArrowLeft, ArrowRight, ArrowUp, Backspace, Delete, End, Home};
    let moves = matches!(
        key,
        ArrowLeft | ArrowRight | ArrowUp | ArrowDown | Home | End | Backspace | Delete
    );
    moves && !m.alt
}

/// Does what the keys ask for. Returns whether the text or a cursor
/// changed.
pub fn keys(ui: &Ui, id: egui::Id, file: &mut File, registry: &Registry) -> bool {
    let escape = |i: &mut egui::InputState| i.consume_key(Modifiers::NONE, Key::Escape);
    if !file.others.is_empty() && ui.input_mut(escape) {
        file.others.clear();
        ui.memory_mut(|m| m.request_focus(id));
        return false;
    }
    if !ui.is_enabled() || !ui.memory(|m| m.has_focus(id)) {
        return false;
    }
    let Some(mut state) = TextEditState::load(ui.ctx(), id) else {
        return false;
    };
    let Some(range) = state.cursor.char_range() else {
        return false;
    };
    let main = (range.secondary.index.0, range.primary.index.0);
    let empty = main.0 == main.1;
    let events = ui.input(|i| i.events.clone());
    let many = !file.others.is_empty();
    let mine = |e: &Event| match e {
        Event::Text(text) => many || text.chars().count() == 1 && "\"'`()[]{}".contains(text.as_str()),
        Event::Key {
            key,
            pressed: true,
            modifiers: m,
            ..
        } => own(*key, *m) || many && others(*key, *m),
        Event::Paste(_) => true,
        Event::Copy | Event::Cut => many || empty,
        _ => false,
    };
    if !events.iter().any(mine) {
        // Undo knows one cursor.
        if many && ui.input(|i| i.modifiers.command && (i.key_pressed(Key::Z) || i.key_pressed(Key::Y))) {
            file.others.clear();
        }
        return false;
    }
    // What was typed in the same frame is done in its order, up to a key
    // that is the text box's.
    let mut rest = Vec::new();
    let mut ended = false;
    let mut todo = Vec::new();
    for e in events {
        match &e {
            _ if ended => rest.push(e),
            Event::Text(text) => todo.push(Mine::Text(text.clone())),
            Event::Paste(text) => todo.push(Mine::Paste(text.clone())),
            Event::Copy if mine(&e) => todo.push(Mine::Copy),
            Event::Cut if mine(&e) => todo.push(Mine::Cut),
            Event::Key {
                key,
                pressed: true,
                modifiers,
                ..
            } if mine(&e) => todo.push(Mine::Key(*key, *modifiers)),
            Event::Key {
                key,
                pressed: true,
                modifiers: m,
                ..
            } => {
                ended = others(*key, *m) || m.command;
                rest.push(e);
            }
            Event::Copy | Event::Cut | Event::Ime(_) => {
                ended = true;
                rest.push(e);
            }
            _ => rest.push(e),
        }
    }
    ui.input_mut(|i| i.events = rest);
    let before = (main, file.others.clone());
    let text = file.text.clone();
    let mut edit = Edit {
        text: &mut file.text,
        main,
        others: &mut file.others,
        registry,
    };
    for event in todo {
        match event {
            Mine::Text(text) => edit.typed(&text),
            Mine::Paste(text) => {
                let lines = ui.data(|d| d.get_temp::<String>(copied_lines()));
                edit.paste(&typing::clean(&text), lines.as_ref() == Some(&text));
            }
            Mine::Copy | Mine::Cut => {
                let (text, lines) = edit.copied();
                let known = if lines { text.clone() } else { String::new() };
                ui.data_mut(|d| {
                    d.insert_temp(copied_lines(), known);
                });
                ui.ctx().copy_text(text);
                match event {
                    Mine::Copy => {}
                    _ if lines => edit.each(typing::delete_lines),
                    _ => edit.each(|text, s| typing::insert(text, s, "")),
                }
            }
            Mine::Key(key, m) => match key {
                Key::Tab if m.shift => edit.each(typing::outdent),
                Key::Tab => edit.each(typing::indent),
                Key::Enter if m.command => edit.each(typing::line_after),
                Key::Enter => edit.each(typing::enter),
                Key::Slash => edit.each(typing::comment),
                Key::D => edit.next(false),
                Key::L => edit.next(true),
                Key::K => edit.each(typing::delete_lines),
                Key::ArrowUp | Key::ArrowDown if m.alt && m.command => edit.beside(key == Key::ArrowDown),
                Key::ArrowUp | Key::ArrowDown if m.alt => {
                    edit.each(|text, s| typing::move_lines(text, s, key == Key::ArrowDown, m.shift));
                }
                Key::ArrowUp if !m.command => edit.go(Way::Up, false, m.shift),
                Key::ArrowDown if !m.command => edit.go(Way::Down, false, m.shift),
                Key::ArrowLeft => edit.go(Way::Left, m.command, m.shift),
                Key::ArrowRight => edit.go(Way::Right, m.command, m.shift),
                Key::Home => edit.go(Way::Home, m.command, m.shift),
                Key::End => edit.go(Way::End, m.command, m.shift),
                Key::Backspace => edit.back(m.command),
                Key::Delete => edit.each(|text, s| typing::erase(text, s, Way::Right, m.command)),
                Key::OpenBracket | Key::OpenCurlyBracket => file.fold = Some(Fold::Close),
                Key::CloseBracket | Key::CloseCurlyBracket => file.fold = Some(Fold::Open),
                _ => {}
            },
        }
    }
    let main = edit.main;
    let changed = file.text != text;
    if changed || before != (main, file.others.clone()) {
        select(&mut state, main);
        state.store(ui.ctx(), id);
        // The text box only follows what it did itself.
        file.seek = true;
    }
    changed
}
