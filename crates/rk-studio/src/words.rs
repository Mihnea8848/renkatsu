// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Fields for the words of a list too long to show whole: a dropdown of
//! one word, with a search, and check boxes for the few a character has
//! of many. Both can take a word that is not in the list.

use crate::state::Look;
use crate::widgets::{self, check_item, glyph, text_width};
use egui::{Align2, Id, Key, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_chara::profile::{self, Entry};

/// A list of words to choose from.
#[derive(Clone, Copy)]
pub struct Words<'a> {
    pub list: &'a [Entry],
    /// Takes words that are not in the list.
    pub own: bool,
}

/// What a dropdown shows for no word.
pub const NOT_SET: &str = "Not set";

const SECONDS: f32 = 0.15;

/// A check box's mark and the gap before its name.
const MARK: f32 = 21.0;

/// The room between two columns of check boxes.
const COLUMN_GAP: f32 = 6.0;

/// How tall a list grows before it scrolls.
const LIST: f32 = 300.0;

/// The entries a search finds, those that start with it first.
fn found<'a>(list: &'a [Entry], query: &str) -> Vec<&'a Entry> {
    let query = query.trim().to_lowercase();
    let place = |e: &Entry| e.1.to_lowercase().find(&query);
    let mut found: Vec<&Entry> = list.iter().filter(|e| place(e).is_some()).collect();
    if !query.is_empty() {
        found.sort_by_key(|e| place(e) != Some(0));
    }
    found
}

/// A search over the list in an open menu. Gives the word clicked, or the
/// first one found on Enter.
fn menu(ui: &mut Ui, k: &Look, id: Id, opened: bool, words: Words, is_on: &dyn Fn(&str) -> bool) -> Option<String> {
    let key = id.with("query");
    let mut query = match opened {
        true => String::new(),
        false => ui.data(|d| d.get_temp::<String>(key)).unwrap_or_default(),
    };
    let field = widgets::search(ui, k, &mut query, "Search", ui.available_width());
    let enter = field.lost_focus() && ui.input(|i| i.key_pressed(Key::Enter));
    if opened || enter {
        field.request_focus();
    }
    let found = found(words.list, &query);
    // One of the user's own, unless it is a name of the list.
    let own = profile::word_for(words.list, &query)
        .filter(|w| words.own && !words.list.iter().any(|(l, _)| l == w) && !is_on(w));
    let mut picked = None;
    // As tall again once a search that left few is cleared: a menu alone
    // would keep the height it shrank to.
    let area = egui::ScrollArea::vertical().max_height(LIST).min_scrolled_height(LIST);
    area.show(ui, |ui| {
        ui.set_min_width(ui.available_width());
        for (word, name) in &found {
            if check_item(ui, k, is_on(word), name, "").clicked() {
                picked = Some((*word).to_owned());
            }
        }
        if let Some(own) = &own {
            let button = egui::Button::new(format!("Add \"{own}\""));
            if ui.add(button).clicked() {
                picked = Some(own.clone());
            }
        }
        if found.is_empty() && own.is_none() {
            ui.label(egui::RichText::new("No matches").color(k.t.text_dim));
        }
    });
    if enter && !query.trim().is_empty() {
        // An exact name goes before one that only contains what is typed.
        let exact = profile::word_for(words.list, &query).filter(|w| found.iter().any(|(l, _)| l == w));
        picked = exact.or(own).or_else(|| found.first().map(|(w, _)| (*w).to_owned()));
    }
    if picked.is_some() {
        query.clear();
    }
    ui.data_mut(|d| d.insert_temp(key, query));
    picked
}

/// A dropdown of one word, or none.
pub fn pick(ui: &mut Ui, k: &Look, rect: Rect, id: Id, words: Words, word: &mut String) {
    let shown = match word.is_empty() {
        true => NOT_SET.to_owned(),
        false => profile::name(words.list, word),
    };
    let resp = widgets::dropdown_field(ui, k, rect, id, &shown);
    let opened = resp.clicked();
    egui::Popup::menu(&resp)
        .close_behavior(egui::PopupCloseBehavior::CloseOnClickOutside)
        .show(|ui| {
            ui.set_width((rect.width() - 10.0).max(180.0));
            let chosen = menu(ui, k, id, opened, words, &|w| w == word.as_str());
            ui.separator();
            if check_item(ui, k, word.is_empty(), NOT_SET, "").clicked() {
                word.clear();
                ui.close();
            }
            if let Some(chosen) = chosen {
                *word = chosen;
                ui.close();
            }
        });
}

/// Check boxes in two columns for what a character has of a list.
pub struct Checks<'a> {
    pub list: &'a [Entry],
    /// What the field for a word that is not in the list says while
    /// empty; none for a list that takes no others.
    pub custom: Option<&'a str>,
    /// Whose words they are: another character starts anew.
    pub owner: u64,
    /// Where the boxes start and end, from the left of the panel.
    pub span: (f32, f32),
}

/// What a grid of check boxes keeps while its page shows.
#[derive(Clone, Default)]
struct Kept {
    owner: u64,
    /// The last pass that drew it.
    pass: u64,
    /// The words that show while the rest is folded: those the character
    /// has and those just taken away, so that a wrong click is undone
    /// where it was made.
    shown: Vec<String>,
}

/// The boxes of a grid, by word and name: all of the list or only those
/// in `shown`, those a search finds, then the words not in the list.
fn boxes(list: &[Entry], shown: &[String], all: bool, query: &str) -> Vec<(String, String)> {
    let listed = list.iter().filter(|e| all || shown.iter().any(|w| w == e.0));
    let own = shown.iter().filter(|w| !list.iter().any(|e| e.0 == w.as_str()));
    listed
        .map(|e| (e.0.to_owned(), e.1.to_owned()))
        .chain(own.map(|w| (w.clone(), profile::name(list, w))))
        .filter(|(_, name)| name.to_lowercase().contains(query))
        .collect()
}

/// Whether a search finds any box of a grid.
pub fn finds(list: &[Entry], has: &[String], query: &str) -> bool {
    !boxes(list, has, true, query).is_empty()
}

/// Check boxes for the words a character has, and a line that unfolds the
/// whole list in place, with a field for a word that is not in it. A
/// panel's search, `query`, shows the boxes it finds of the whole list,
/// and nothing else.
pub fn checks(ui: &mut Ui, k: &Look, id: Id, checks: &Checks, has: &mut Vec<String>, query: Option<&str>) {
    let list = checks.list;
    let searching = query.is_some();
    let (open_key, kept_key) = (id.with("open"), id.with("kept"));
    let mut open = ui.data(|d| d.get_temp::<bool>(open_key)).unwrap_or(false);
    let mut kept = ui.data(|d| d.get_temp::<Kept>(kept_key)).unwrap_or_default();
    let pass = ui.ctx().cumulative_pass_nr();
    if kept.owner != checks.owner || kept.pass + 1 < pass {
        kept.shown.clear();
    }
    (kept.owner, kept.pass) = (checks.owner, pass);
    for word in has
        .iter()
        .filter(|w| !kept.shown.contains(w))
        .cloned()
        .collect::<Vec<_>>()
    {
        profile::set(list, &mut kept.shown, &word, true);
    }
    let items = boxes(list, &kept.shown, open || searching, query.unwrap_or_default());
    let custom = checks.custom.filter(|_| open && !searching);
    let line = k.d.row + 1.0;
    let lines = (items.len() + usize::from(custom.is_some())).div_ceil(2);
    let tall = lines as f32 * line;
    // A search shows what it finds at once, as it does with rows.
    let tall = match searching {
        true => tall,
        false => widgets::eased(ui.ctx(), id.with("height"), tall, SECONDS),
    };
    let more = if searching { 0.0 } else { line };
    let (area, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), tall + more), Sense::hover());
    let left = area.left() + checks.span.0;
    let column = ((checks.span.1 - checks.span.0) / 2.0).floor();
    let cell = |x: f32, y: f32| {
        let at = Pos2::new(left + x * column, area.top() + y * line + (line - k.field()) / 2.0);
        Rect::from_min_size(at, Vec2::new(column - COLUMN_GAP, k.field()))
    };
    let clip = ui.clip_rect();
    let grid = area.with_max_y(area.top() + tall).intersect(clip);
    for (i, (word, name)) in items.iter().enumerate() {
        // A box slides to its place among the others when they unfold.
        let place = |axis: &str, to: usize| match searching {
            true => to as f32,
            false => widgets::eased(ui.ctx(), id.with((axis, word)), to as f32, SECONDS),
        };
        let rect = cell(place("x", i % 2), place("y", i / 2));
        ui.set_clip_rect(rect.intersect(grid));
        let mut on = has.contains(word);
        let was = on;
        let room = rect.width() - MARK;
        let cut = text_width(ui, name, k.font()) > room;
        let text = if cut { "" } else { name };
        widgets::checkbox(ui, k, rect, id.with(("box", word)), &mut on, text);
        if on != was {
            profile::set(list, has, word, on);
        }
        // A name wider than its column is cut short, and told whole.
        if cut {
            let at = Pos2::new(rect.left() + MARK, rect.center().y);
            let hot = ui.rect_contains_pointer(rect);
            let color = if hot { k.t.text_bright } else { k.t.text };
            widgets::elided_text(ui.painter(), at, name, k.font(), color, room);
            ui.interact(rect, id.with(("name", word)), Sense::hover())
                .on_hover_text(name);
        }
    }
    ui.set_clip_rect(grid);
    if let Some(hint) = custom {
        let rect = cell((items.len() % 2) as f32, (items.len() / 2) as f32);
        custom_box(ui, k, id, rect, hint, list, has);
    }
    ui.set_clip_rect(clip);
    if !searching {
        let rect = cell(0.0, 0.0).translate(Vec2::new(0.0, tall));
        let resp = ui.interact(rect, id.with("more"), Sense::click());
        let color = if resp.hovered() { k.t.text_bright } else { k.t.text_dim };
        let (caret, text) = match open {
            true => (icon::CARET_UP, "Show less".to_owned()),
            false => (icon::CARET_DOWN, format!("Show all {}", list.len())),
        };
        let p = ui.painter();
        glyph(p, k, Pos2::new(rect.left() + 7.0, rect.center().y), caret, 10.0, color);
        let at = Pos2::new(rect.left() + MARK, rect.center().y);
        p.text(at, Align2::LEFT_CENTER, text, k.font(), color);
        if resp.clicked() {
            open = !open;
            if !open {
                kept.shown.clone_from(has);
            }
            ui.data_mut(|d| d.insert_temp(open_key, open));
        }
    }
    ui.data_mut(|d| d.insert_temp(kept_key, kept));
}

/// An empty check box with a field for its name: what is typed is added
/// ticked, by Enter, by the box or by a click elsewhere.
fn custom_box(ui: &mut Ui, k: &Look, id: Id, rect: Rect, hint: &str, list: &[Entry], has: &mut Vec<String>) {
    let field_id = id.with("custom");
    let mut on = false;
    let mark = rect.with_max_x(rect.left() + MARK - 4.0);
    widgets::checkbox(ui, k, mark, id.with("custom box"), &mut on, "");
    let field = rect.with_min_x(rect.left() + MARK - 1.0);
    let typed = widgets::text_field(ui, k, field, field_id, "", hint);
    let enter = ui.input(|i| i.key_pressed(Key::Enter));
    let word = typed.and_then(|t| profile::word_for(list, &t));
    if let Some(word) = &word {
        profile::set(list, has, word, true);
    }
    // Ready for another, or for the name of the box just ticked.
    if (word.is_some() && enter) || (word.is_none() && on) {
        ui.memory_mut(|m| m.request_focus(field_id));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_search_finds_names_and_puts_those_starting_with_it_first() {
        let names = |q: &str| -> Vec<&str> { found(&profile::PERSONALITIES, q).iter().map(|e| e.1).collect() };
        assert_eq!(names("").len(), profile::PERSONALITIES.len());
        let sh = names("SH");
        assert_eq!(sh[..3], ["Shy", "Show-off", "Yamato Nadeshiko"]);
        assert!(names("xyz").is_empty());
    }

    #[test]
    fn folded_boxes_are_those_shown_and_a_search_looks_through_all() {
        let list = &profile::TRAITS;
        let has = [list[3].0.to_owned(), "Jazz".to_owned()];
        let names = |all, query: &str| -> Vec<String> {
            let found = boxes(list, &has, all, query);
            found.into_iter().map(|b| b.1).collect()
        };
        assert_eq!(names(false, ""), [list[3].1, "Jazz"]);
        assert_eq!(names(true, "").len(), list.len() + 1);
        assert_eq!(names(true, "jaz"), ["Jazz"]);
        assert_eq!(names(true, &list[0].1.to_lowercase()), [list[0].1]);
    }
}
