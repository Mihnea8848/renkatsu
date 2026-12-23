// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Dropdowns for the words of a list too long to show whole, with a
//! search: one word, or the few a character has of many. Both can take a
//! word of the user's own.

use crate::state::Look;
use crate::widgets::{self, check_item};
use egui::{Galley, Id, Key, Pos2, Rect, Ui};
use rk_chara::profile::{self, Entry};
use std::sync::Arc;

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

/// Where a field's text starts.
const TEXT_LEFT: f32 = 8.0;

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

/// The names of the words a character has, as the text of a field.
pub fn joined(words: Words, has: &[String]) -> String {
    if has.is_empty() {
        return "None".to_owned();
    }
    let names: Vec<String> = has.iter().map(|w| profile::name(words.list, w)).collect();
    names.join(", ")
}

/// The text of a field `width` wide, in as many lines as it needs, no
/// name broken over two.
fn lines(ui: &Ui, k: &Look, width: f32, words: Words, has: &[String]) -> Arc<Galley> {
    let whole = |w: &String| profile::name(words.list, w).replace(' ', "\u{a0}");
    let text = match has.is_empty() {
        true => joined(words, has),
        false => has.iter().map(whole).collect::<Vec<_>>().join(", "),
    };
    ui.painter().layout(text, k.font(), k.t.text, width - TEXT_LEFT - 24.0)
}

/// How much taller than one line a field of several words is now; it
/// grows and shrinks smoothly.
pub fn extra(ui: &Ui, k: &Look, width: f32, id: Id, words: Words, has: &[String]) -> f32 {
    let text = lines(ui, k, width, words, has);
    let first = text.rows.first().map_or(0.0, |r| r.height());
    let extra = (text.size().y - first).max(0.0).ceil();
    widgets::eased(ui.ctx(), id.with("extra"), extra, SECONDS)
}

/// A dropdown of several words: the field shows all of them, and its list
/// stays open to tick others.
pub fn several(ui: &mut Ui, k: &Look, rect: Rect, id: Id, words: Words, has: &mut Vec<String>) {
    let resp = widgets::dropdown_field(ui, k, rect, id, "");
    let text = lines(ui, k, rect.width(), words, has);
    let first = text.rows.first().map_or(0.0, |r| r.height());
    let color = if resp.hovered() { k.t.text_bright } else { k.t.text };
    let at = Pos2::new(
        rect.left() + TEXT_LEFT,
        (rect.top() + (k.field() - first) / 2.0).round(),
    );
    ui.painter()
        .with_clip_rect(rect.intersect(ui.clip_rect()))
        .galley_with_override_text_color(at, text, color);
    // The list stays where it opened when the field gets another line, so
    // that the next word does not move from under the pointer.
    let opened = resp.clicked();
    let key = id.with("opened at");
    if opened {
        ui.data_mut(|d| d.insert_temp(key, rect));
    }
    let anchor = ui.data(|d| d.get_temp::<Rect>(key)).unwrap_or(rect);
    egui::Popup::menu(&resp)
        .anchor(anchor)
        .close_behavior(egui::PopupCloseBehavior::CloseOnClickOutside)
        .show(|ui| {
            ui.set_width((rect.width() - 10.0).max(180.0));
            if let Some(word) = menu(ui, k, id, opened, words, &|w| has.iter().any(|h| h == w)) {
                let on = !has.contains(&word);
                profile::set(words.list, has, &word, on);
            }
        });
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
    fn a_field_names_every_word_it_has() {
        let words = Words {
            list: &profile::TRAITS,
            own: true,
        };
        assert_eq!(joined(words, &[]), "None");
        let (word, name) = profile::TRAITS[0];
        let has = [word.to_owned(), "Jazz".to_owned()];
        assert_eq!(joined(words, &has), format!("{name}, Jazz"));
    }
}
