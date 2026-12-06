// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A character's Voice row: the line picker that chooses a line of her
//! personality by category or search, tries it and places it, the row's
//! repeat mode, and the lines' names over their keys.

use super::{time::Span, Row};
use crate::scene::ObjectId;
use crate::sequence::VOICE;
use crate::state::{Look, State};
use crate::voices::{Picker, Target};
use crate::widgets::{self, glyph};
use egui::{Align2, Id, Pos2, Rect, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;
use rk_chara::voices::{category_label, Repeat, VoiceLine};

/// The picker's width, its lists' height and its categories' width.
const WIDTH: f32 = 620.0;
const LISTS: f32 = 300.0;
const CATEGORIES: f32 = 230.0;

/// Opens the line picker for a character at a point of the screen, on
/// the line keyed there for `Change`, else on the line last chosen.
pub fn open(st: &mut State, ctx: &egui::Context, object: ObjectId, target: Target, at: Pos2) {
    let mut chosen = st.voices.browse.get(&object).map(|e| (e.category, e.number));
    if let Target::Change(frame) = target {
        let keyed = key_at(st, object, frame);
        if let Some(line) = keyed.and_then(|k| st.voices.library_ref()?.by_clip(&k.clip_ref()).cloned()) {
            chosen = Some((line.category, line.number));
            st.voices.browse.insert(
                object,
                crate::scene::VoiceEntry {
                    group: line.group,
                    category: line.category,
                    number: line.number,
                },
            );
        }
    }
    st.voices.picker = Some(Picker {
        object,
        target,
        category: chosen.map(|c| c.0),
        line: chosen.map(|c| c.1),
        search: String::new(),
        at,
        opened: ctx.cumulative_pass_nr(),
    });
}

/// The line keyed on a character's frame.
fn key_at(st: &State, object: ObjectId, frame: i32) -> Option<crate::sequence::VoiceKey> {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    sequence
        .track(object)?
        .voice
        .iter()
        .find(|k| super::frame_of(k.time, fps) == frame)
        .cloned()
}

/// The one voice key of a character that is selected, by its frame.
pub fn selected_key(st: &State, object: ObjectId) -> Option<i32> {
    let mut keys = st
        .anim
        .selected
        .iter()
        .filter(|(o, name, _)| *o == object && name == VOICE);
    match (keys.next(), keys.next()) {
        (Some(key), None) => Some(key.2),
        _ => None,
    }
}

/// The name of a keyed line: its number and English, or its clip's name
/// while the library does not have it.
pub fn key_label(st: &State, key: &crate::sequence::VoiceKey) -> String {
    st.voices
        .library_ref()
        .and_then(|l| l.by_clip(&key.clip_ref()))
        .map_or_else(|| key.clip.clone(), VoiceLine::label)
}

/// What a repeat mode is called.
fn repeat_name(repeat: Repeat) -> &'static str {
    match repeat {
        Repeat::None => "Off",
        Repeat::All => "All",
        Repeat::One => "One",
    }
}

/// The repeat modes in the order a click goes through them.
const REPEATS: [Repeat; 3] = [Repeat::None, Repeat::All, Repeat::One];

/// The Voice row's buttons at its right end: add a line after the last,
/// and the row's repeat mode. Gives whether one was clicked.
pub fn row_buttons(ui: &mut Ui, k: &Look, st: &mut State, row: &Row, id: Id, slot: impl Fn(usize) -> Rect) -> bool {
    let mut handled = false;
    let add = slot(0);
    if super::row_button(ui, k, add, id.with("add line"), icon::PLUS, false, "Add line") {
        let ctx = ui.ctx().clone();
        open(
            st,
            &ctx,
            row.object,
            Target::Next,
            add.left_bottom() + Vec2::new(0.0, 4.0),
        );
        handled = true;
    }
    let repeat = crate::voices::repeat_of(st, row.object);
    let mark = if repeat == Repeat::One {
        icon::REPEAT_ONCE
    } else {
        icon::REPEAT
    };
    let tip = format!("Repeat: {}", repeat_name(repeat));
    if super::row_button(ui, k, slot(1), id.with("repeat"), mark, repeat != Repeat::None, &tip) {
        let at = REPEATS.iter().position(|r| *r == repeat).unwrap_or(0);
        crate::voices::set_repeat(st, row.object, REPEATS[(at + 1) % REPEATS.len()]);
        handled = true;
    }
    handled
}

/// The Voice row's menu: adding a line, changing the selected one, the
/// repeat mode and deleting the lines.
pub fn row_items(ui: &mut Ui, k: &Look, st: &mut State, object: ObjectId) {
    let at = ui.ctx().input(|i| i.pointer.latest_pos()).unwrap_or_default();
    let ctx = ui.ctx().clone();
    if widgets::menu_item(ui, k, icon::PLUS, "Add line", "", true) {
        open(st, &ctx, object, Target::Next, at);
    }
    let selected = selected_key(st, object);
    if widgets::menu_item(ui, k, icon::SWAP, "Change line", "", selected.is_some()) {
        if let Some(frame) = selected {
            open(st, &ctx, object, Target::Change(frame), at);
        }
    }
    let repeat = crate::voices::repeat_of(st, object);
    widgets::menu_sub(ui, k, icon::REPEAT, "Repeat", |ui| {
        for mode in REPEATS {
            if widgets::check_item(ui, k, repeat == mode, repeat_name(mode), "").clicked() {
                crate::voices::set_repeat(st, object, mode);
                ui.close();
            }
        }
    });
    ui.separator();
    let any = st
        .doc
        .scene()
        .sequence
        .track(object)
        .is_some_and(|t| !t.voice.is_empty());
    if widgets::menu_item(ui, k, icon::TRASH, "Delete lines", "", any) {
        let mut sequence = st.doc.scene().sequence.clone();
        if let Some(track) = sequence.tracks.iter_mut().find(|t| t.object == object) {
            track.voice.clear();
        }
        st.anim.selected.retain(|key| !(key.0 == object && key.1 == VOICE));
        st.doc.edit_sequence(sequence, false);
    }
}

/// The lines' full names on hover over their keys in the Voice rows.
pub fn tips(ui: &mut Ui, st: &State, span: &Span, lanes: &[(Rect, &Row)], reach: f32) {
    let fps = span.fps.max(1.0);
    for (rect, row) in lanes.iter().filter(|(_, r)| r.kind == super::Kind::Voice) {
        let Some(track) = st.doc.scene().sequence.track(row.object) else {
            continue;
        };
        for key in &track.voice {
            let x = span.x(key.time * fps);
            let at = Rect::from_center_size(Pos2::new(x, rect.center().y), Vec2::new(reach * 2.0, rect.height()));
            if !rect.intersects(at) {
                continue;
            }
            ui.interact(
                at,
                ui.id().with(("voice tip", row.object.0, key.clip.as_str())),
                Sense::hover(),
            )
            .on_hover_text(key_label(st, key));
        }
    }
}

/// A row of the picker's lists: a name, filled while chosen or under the
/// pointer.
fn list_row(ui: &mut Ui, k: &Look, text: &str, on: bool, id: Id) -> (Rect, egui::Response) {
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row), Sense::hover());
    let resp = ui.interact(rect, id, Sense::click());
    if on || resp.hovered() {
        ui.painter()
            .rect_filled(rect, k.radius(), if on { k.t.select } else { k.t.hover });
    }
    let color = if on { k.t.text_bright } else { k.t.text };
    ui.painter().with_clip_rect(rect.shrink(1.0)).text(
        Pos2::new(rect.left() + 8.0, rect.center().y),
        Align2::LEFT_CENTER,
        text,
        k.font(),
        color,
    );
    (rect, resp)
}

/// Draws the line picker while it is open: a search, the categories of
/// the character's personality beside their lines, a line tried from its
/// play mark, and the line chosen placed by Add (Change for a keyed one)
/// or a double click. Escape or a click elsewhere closes it.
pub fn picker(ctx: &egui::Context, k: &Look, st: &mut State) {
    let Some(mut pk) = st.voices.picker.clone() else {
        return;
    };
    let library = crate::voices::library(st).filter(|l| !l.is_empty());
    let group = library
        .as_ref()
        .filter(|_| st.doc.scene().get(pk.object).is_some())
        .and_then(|l| crate::voices::group(st, pk.object, l, None));
    let (Some(library), Some(group)) = (library, group) else {
        st.voices.picker = None;
        return;
    };
    let categories: Vec<(i32, String)> = library.categories(group).map(|(c, n)| (c, category_label(n))).collect();
    if !categories.iter().any(|(c, _)| Some(*c) == pk.category) {
        pk.category = categories.first().map(|c| c.0);
        pk.line = None;
    }
    // A line is always chosen: the category's first, until another is.
    let has_line = pk
        .category
        .zip(pk.line)
        .is_some_and(|(c, n)| library.line(group, c, n).is_some());
    if !has_line {
        pk.line = pk
            .category
            .and_then(|c| library.lines(group, c).next())
            .map(|l| l.number);
    }
    let built = st.live.as_ref().and_then(|l| l.built(pk.object)).is_some();
    let wanted = pk.search.trim().to_lowercase();
    let shown: Vec<&VoiceLine> = if wanted.is_empty() {
        pk.category
            .map(|c| library.lines(group, c).collect())
            .unwrap_or_default()
    } else {
        categories
            .iter()
            .flat_map(|(c, _)| library.lines(group, *c))
            .filter(|l| l.label().to_lowercase().contains(&wanted) || l.text.to_lowercase().contains(&wanted))
            .collect()
    };
    let chosen = pk
        .category
        .zip(pk.line)
        .and_then(|(c, n)| library.line(group, c, n))
        .cloned();
    let mut try_line: Option<VoiceLine> = None;
    let mut place: Option<VoiceLine> = None;
    let first_pass = ctx.cumulative_pass_nr() <= pk.opened + 1;
    let id = Id::new("voice line picker");
    let shown_area = egui::Area::new(id)
        .order(egui::Order::Foreground)
        .fixed_pos(pk.at)
        .constrain(true)
        .show(ctx, |ui| {
            egui::Frame::popup(ui.style()).show(ui, |ui| {
                ui.set_width(WIDTH);
                ui.spacing_mut().item_spacing.y = 6.0;
                let search = widgets::search(ui, k, &mut pk.search, "Search", WIDTH);
                if first_pass {
                    search.request_focus();
                }
                let (body, _) = ui.allocate_exact_size(Vec2::new(WIDTH, LISTS), Sense::hover());
                let left = Rect::from_min_size(body.min, Vec2::new(CATEGORIES, LISTS));
                let right = Rect::from_min_max(Pos2::new(left.right() + 6.0, body.top()), body.max);
                widgets::boxed(ui.painter(), left, k.radius(), k.t.input, k.t.border);
                widgets::boxed(ui.painter(), right, k.radius(), k.t.input, k.t.border);
                let mut child = ui.new_child(UiBuilder::new().max_rect(left.shrink(3.0)));
                egui::ScrollArea::vertical()
                    .id_salt(id.with("categories"))
                    .auto_shrink(false)
                    .show(&mut child, |ui| {
                        ui.spacing_mut().item_spacing.y = 0.0;
                        for (c, name) in &categories {
                            let on = wanted.is_empty() && pk.category == Some(*c);
                            if list_row(ui, k, name, on, id.with(("category", *c))).1.clicked() {
                                pk.category = Some(*c);
                                pk.line = library.lines(group, *c).next().map(|l| l.number);
                                pk.search.clear();
                            }
                        }
                    });
                let mut child = ui.new_child(UiBuilder::new().max_rect(right.shrink(3.0)));
                egui::ScrollArea::vertical()
                    .id_salt(id.with(("lines", pk.category)))
                    .auto_shrink(false)
                    .show(&mut child, |ui| {
                        ui.spacing_mut().item_spacing.y = 0.0;
                        if shown.is_empty() {
                            ui.add_space(6.0);
                            ui.label(egui::RichText::new("No lines").color(k.t.text_dim));
                        }
                        for line in &shown {
                            let on = pk.category == Some(line.category) && pk.line == Some(line.number);
                            let label = line.label();
                            let row_id = id.with(("line", line.category, line.number));
                            let (rect, resp) = list_row(ui, k, &label, on, row_id);
                            // Its play mark, under the pointer or while chosen.
                            let mark = Rect::from_center_size(
                                Pos2::new(rect.right() - rect.height() / 2.0, rect.center().y),
                                Vec2::splat(rect.height()),
                            );
                            let play = ui.interact(mark, row_id.with("try"), Sense::click());
                            if on || resp.hovered() || play.hovered() {
                                let tint = match (built, play.hovered()) {
                                    (false, _) => k.t.text_dim,
                                    (true, true) => k.t.text_bright,
                                    (true, false) => k.t.text,
                                };
                                if built && play.hovered() {
                                    ui.painter().rect_filled(mark.shrink(2.0), k.radius(), k.t.control);
                                }
                                glyph(ui.painter(), k, mark.center(), icon::PLAY, 12.0, tint);
                            }
                            let wide = ui.painter().layout_no_wrap(label.clone(), k.font(), k.t.text).size().x
                                > rect.width() - rect.height() - 12.0;
                            if wide {
                                resp.clone().on_hover_text(&label);
                            }
                            let pick = resp.clicked() || resp.double_clicked() || play.clicked();
                            if pick {
                                pk.category = Some(line.category);
                                pk.line = Some(line.number);
                            }
                            if play.clicked() && built {
                                try_line = Some((*line).clone());
                            }
                            if resp.double_clicked() {
                                place = Some((*line).clone());
                            }
                        }
                    });
                let (foot, _) = ui.allocate_exact_size(Vec2::new(WIDTH, k.field()), Sense::hover());
                let w = 110.0;
                let put = Rect::from_min_size(Pos2::new(foot.right() - w, foot.top()), Vec2::new(w, foot.height()));
                let test =
                    Rect::from_min_size(Pos2::new(put.left() - 4.0 - w, foot.top()), Vec2::new(w, foot.height()));
                let ready = chosen.is_some();
                let tried =
                    widgets::action_button(ui, k, test, id.with("try"), Some(icon::PLAY), "Try", ready && built);
                if tried.clicked() {
                    try_line = chosen.clone();
                }
                let (mark, name) = match pk.target {
                    Target::Change(_) => (icon::SWAP, "Change"),
                    _ => (icon::PLUS, "Add"),
                };
                if widgets::action_button(ui, k, put, id.with("place"), Some(mark), name, ready).clicked() {
                    place = chosen.clone();
                }
            });
        });
    if let Some(line) = try_line {
        crate::voices::say(st, pk.object, &line.clip_ref());
    }
    let mut close = false;
    if let Some(line) = place {
        crate::voices::place(st, pk.object, &line, pk.target);
        // A list is built one line after another; a frame takes one.
        close = pk.target != Target::Next;
    }
    let outside = ctx.input(|i| {
        i.pointer.any_pressed()
            && i.pointer
                .interact_pos()
                .is_some_and(|p| !shown_area.response.rect.contains(p))
    });
    if (outside && !first_pass) || ctx.input(|i| i.key_pressed(egui::Key::Escape)) {
        close = true;
    }
    st.voices.picker = if close { None } else { Some(pk) };
}
