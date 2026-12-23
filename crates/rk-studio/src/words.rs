// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Fields for the words of a list too long to show whole: one word chosen
//! from a list with a search, and the few a character has of many, with
//! a button that adds others. Both can take a word of the user's own.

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

/// Where boxes of these widths go, in lines no wider than `room`: each
/// box's left edge and line.
fn flow(widths: &[f32], room: f32, gap: f32) -> Vec<(f32, usize)> {
    let (mut x, mut line) = (0.0, 0);
    let mut out = Vec::new();
    for w in widths {
        if x > 0.0 && x + w > room {
            (x, line) = (0.0, line + 1);
        }
        out.push((x, line));
        x += w + gap;
    }
    out
}

/// The words a character has, each with a button that takes it away, and
/// one that adds more. A panel's search, `query`, keeps those it finds.
/// Gives whether anything showed.
pub fn chips(ui: &mut Ui, k: &Look, id: Id, words: Words, has: &mut Vec<String>, query: &str) -> bool {
    const PAD: f32 = 14.0;
    const GAP: f32 = 6.0;
    const CROSS: f32 = 20.0;
    let shown: Vec<(String, String)> = has
        .iter()
        .map(|w| (w.clone(), profile::name(words.list, w)))
        .filter(|(_, name)| name.to_lowercase().contains(query))
        .collect();
    let adds = query.is_empty();
    if shown.is_empty() && !adds {
        return false;
    }
    let width = ui.available_width();
    let room = width - 2.0 * PAD;
    let add_width = 20.0 + text_width(ui, "Add", k.font()).ceil() + 16.0;
    let mut widths: Vec<f32> = shown
        .iter()
        .map(|(_, name)| (8.0 + text_width(ui, name, k.font()).ceil() + CROSS).min(room))
        .collect();
    if adds {
        widths.push(add_width);
    }
    let places = flow(&widths, room, GAP);
    let lines = places.last().map_or(0, |p| p.1) + 1;
    let line = k.field() + GAP;
    let height = 6.0 + lines as f32 * line;
    let height = widgets::eased(ui.ctx(), id.with("height"), height, SECONDS);
    let (area, _) = ui.allocate_exact_size(Vec2::new(width, height), Sense::hover());
    let cell = |i: usize| {
        let (x, n) = places[i];
        let at = Pos2::new(area.left() + PAD + x, area.top() + 4.0 + n as f32 * line);
        Rect::from_min_size(at, Vec2::new(widths[i], k.field()))
    };
    let p = ui.painter().with_clip_rect(area.intersect(ui.clip_rect()));
    let mut gone = None;
    for (i, (word, name)) in shown.iter().enumerate() {
        let rect = cell(i);
        let cross = rect.with_min_x(rect.right() - CROSS);
        let resp = ui
            .interact(cross, id.with(("remove", word)), Sense::click())
            .on_hover_text("Remove");
        p.rect_filled(rect, k.radius(), k.t.control);
        let text = rect.with_max_x(cross.left());
        widgets::elided_text(
            &p,
            Pos2::new(rect.left() + 8.0, rect.center().y),
            name,
            k.font(),
            k.t.text,
            text.right() - rect.left() - 8.0,
        );
        let hot = widgets::eased_on(ui.ctx(), id.with(("hot", word)), resp.hovered(), SECONDS);
        let color = k.t.text_dim.lerp_to_gamma(k.t.text_bright, hot);
        glyph(&p, k, cross.center(), icon::X, 11.0, color);
        if resp.clicked() {
            gone = Some(word.clone());
        }
    }
    if let Some(word) = gone {
        profile::set(words.list, has, &word, false);
    }
    if !adds {
        return true;
    }
    let rect = cell(widths.len() - 1);
    let resp = ui.interact(rect, id.with("add"), Sense::click());
    let open = egui::Popup::is_id_open(ui.ctx(), egui::Popup::default_response_id(&resp));
    let hot = widgets::eased_on(ui.ctx(), id.with("add hot"), resp.hovered() || open, SECONDS);
    p.rect_filled(rect, k.radius(), k.t.control.gamma_multiply(hot));
    let color = k.t.text_dim.lerp_to_gamma(k.t.text_bright, hot);
    glyph(
        &p,
        k,
        Pos2::new(rect.left() + 13.0, rect.center().y),
        icon::PLUS,
        12.0,
        color,
    );
    let at = Pos2::new(rect.left() + 24.0, rect.center().y);
    p.text(at, Align2::LEFT_CENTER, "Add", k.font(), color);
    let opened = resp.clicked();
    egui::Popup::menu(&resp)
        .close_behavior(egui::PopupCloseBehavior::CloseOnClickOutside)
        .show(|ui| {
            ui.set_width(210.0);
            // It stays open, for several in a row.
            if let Some(word) = menu(ui, k, id, opened, words, &|w| has.iter().any(|h| h == w)) {
                let on = !has.contains(&word);
                profile::set(words.list, has, &word, on);
            }
        });
    true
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
    fn boxes_flow_into_lines() {
        let at = flow(&[40.0, 40.0, 40.0, 200.0], 100.0, 6.0);
        assert_eq!(at, [(0.0, 0), (46.0, 0), (0.0, 1), (0.0, 2)]);
    }
}
