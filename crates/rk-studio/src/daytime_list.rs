// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! One value of the scene at every time of day, or in a weather or an event
//! all day and at each time: the list a mark in Properties opens, with a
//! field for each.

use egui::{Align2, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::day_bar::clock_text;
use crate::daytime_menu::{group, of, tint, DOT, OWN, SIGN, WORDS};
use crate::daytime_page::ALL_DAY;
use crate::daytime_slots::{At, Slot};
use crate::daytime_value::{places, Row, TAKE_OUT};
use crate::daytimes::{Category, Time};
use crate::scene::ObjectId;
use crate::state::{Look, State};
use crate::widgets::{self, elided_text, glyph, hair_h};

const WIDTH: f32 = 350.0;
const TITLE: f32 = 28.0;
const PLACES: f32 = 36.0;
const ROW: f32 = 28.0;
/// How many rows are in sight. The half one tells of more.
const ROWS: f32 = 12.5;
const FIELD: f32 = 130.0;

/// The open list.
pub struct List {
    object: ObjectId,
    category: Category,
    row: &'static str,
    at: Pos2,
}

/// Opens the list for the value of a row, beside the panel it is in, or
/// shuts it if it is open for that one.
pub fn toggle(st: &mut State, object: ObjectId, category: Category, row: &'static str, panel: Rect, y: f32) {
    let open = st.daytime_list.take();
    let same = |l: List| (l.object, l.category, l.row) == (object, category, row);
    if st.doc.edited_category().is_none() || open.is_some_and(same) {
        return;
    }
    let left = panel.left() - WIDTH - 8.0;
    let x = if left > 0.0 { left } else { panel.right() + 8.0 };
    let at = Pos2::new(x, y - TITLE / 2.0);
    st.daytime_list = Some(List {
        object,
        category,
        row,
        at,
    });
}

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    let Some(mut list) = st.daytime_list.take() else {
        return;
    };
    if st.doc.edited_category().is_none() || st.doc.selected != Some(list.object) || st.game.is_some() {
        return;
    }
    let mut open = true;
    let area = egui::Area::new(egui::Id::new("daytime list"))
        .order(egui::Order::Middle)
        .current_pos(list.at)
        .show(ctx, |ui| {
            egui::Frame::menu(ui.style())
                .inner_margin(egui::Margin::ZERO)
                .show(ui, |ui| {
                    ui.spacing_mut().item_spacing = Vec2::ZERO;
                    ui.set_width(WIDTH);
                    open = window(ui, k, st, &mut list);
                });
        });
    let room = ctx.content_rect();
    let last = (room.max - area.response.rect.size()).max(room.min);
    list.at = list.at.clamp(room.min, last);
    let free = ctx.memory(|m| m.focused().is_none()) && !egui::Popup::is_any_open(ctx);
    if free && ctx.input_mut(|i| i.consume_key(egui::Modifiers::NONE, egui::Key::Escape)) {
        open = false;
    }
    if open {
        st.daytime_list = Some(list);
    }
}

/// Returns whether the window stays open.
fn window(ui: &mut Ui, k: &Look, st: &mut State, list: &mut List) -> bool {
    let times = of(&st.daytimes.times(&st.doc), Category::Time);
    let Some(shown) = st.doc.times.picked(list.category).map(str::to_owned) else {
        return false;
    };
    let slots = Slot::over(list.category, &shown, &times);
    let Some(object) = st.doc.scene().get(list.object) else {
        return false;
    };
    let row = Row::new(st, st.doc.times.place(), list.object.into(), Some(object), list.row);
    let mut name = object.name.clone();
    if list.category != Category::Time {
        name = format!("{name}, {shown}");
    }
    let Some(values) = st.doc.values_over(&slots, list.object, list.row) else {
        return false;
    };
    let open = title(ui, k, st, list, &name);
    if row.light {
        ui.add_space(5.0);
    } else {
        let (rect, _) = ui.allocate_exact_size(Vec2::new(WIDTH, PLACES), Sense::hover());
        let field = Vec2::new(WIDTH - 20.0, k.field());
        places(ui, k, st, Rect::from_center_size(rect.center(), field));
    }
    let screen = ui.ctx().content_rect().height();
    egui::ScrollArea::vertical()
        .id_salt("times")
        .max_height((ROWS * ROW).min(screen - 160.0).max(ROW))
        .auto_shrink([false, true])
        .show(ui, |ui| {
            for (slot, at) in slots.iter().zip(&values) {
                let time = slot.at.unwrap_or(slot.name);
                let time = times.iter().find(|t| t.name == time);
                slot_row(ui, k, st, &row, *slot, time, at);
            }
        });
    ui.add_space(5.0);
    open
}

fn title(ui: &mut Ui, k: &Look, st: &mut State, list: &mut List, object: &str) -> bool {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(WIDTH, TITLE), Sense::drag());
    list.at += resp.drag_delta();
    let p = ui.painter();
    p.rect_filled(rect, 0.0, k.t.header);
    hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.divider);
    let y = rect.center().y;
    let end = widgets::label(p, k, Pos2::new(rect.left() + 10.0, y), list.row, k.t.text_bright);
    let button = Rect::from_center_size(Pos2::new(rect.right() - 15.0, y), Vec2::splat(20.0));
    let day = button.translate(Vec2::new(-22.0, 0.0));
    let room = day.left() - end - 16.0;
    elided_text(p, Pos2::new(end + 8.0, y), object, k.font(), k.t.text_dim, room);
    let all = ui.interact(day, ui.id().with("all values"), Sense::click());
    widgets::icon_cell(ui, k, day, &all, SIGN, false);
    let all = all.on_hover_text("All values over the day").clicked();
    let close = ui.interact(button, ui.id().with("close"), Sense::click());
    widgets::icon_cell(ui, k, button, &close, icon::X, false);
    if all {
        crate::daytime_tab::open(st, list.category, Some((list.object, list.row)));
    }
    !all && !close.clicked()
}

/// A time and its field, or without a time all day. A click beside the
/// field shows the scene there.
fn slot_row(ui: &mut Ui, k: &Look, st: &mut State, row: &Row, slot: Slot, time: Option<&Time>, at: &At) {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(WIDTH, ROW), Sense::click());
    let rect = rect.shrink2(Vec2::new(5.0, 1.0));
    let layered = slot.category != Category::Time;
    let on = match time {
        Some(time) => st.doc.daytime() == Some(&time.name) && (!layered || st.doc.times.only_now),
        None => !st.doc.times.only_now || st.doc.daytime().is_none(),
    };
    let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
    let chosen = ui.ctx().animate_bool_with_time(resp.id.with("chosen"), on, 0.12);
    let p = ui.painter();
    p.rect_filled(rect, k.radius(), k.t.row_hover.gamma_multiply(lit));
    p.rect_filled(rect, k.radius(), k.t.select_soft.gamma_multiply(chosen));
    let y = rect.center().y;
    let right = rect.right() - TAKE_OUT;
    let field = Rect::from_center_size(Pos2::new(right - FIELD / 2.0, y), Vec2::new(FIELD, k.field()));
    let sign = Pos2::new(rect.left() + DOT, y);
    match time {
        Some(time) => drop(p.circle_filled(sign, 4.0, tint(st, time))),
        None => glyph(p, k, sign, group(slot.category).sign, 14.0, group(slot.category).color),
    }
    let hour = Pos2::new(field.left() - 10.0, y);
    let mut end = hour.x;
    if let Some(start) = time.and_then(|t| t.start) {
        let text = clock_text(start);
        end = p.text(hour, Align2::RIGHT_CENTER, text, k.font(), k.t.text_dim).left();
    }
    let color = if on || resp.hovered() {
        k.t.text_bright
    } else {
        k.t.text
    };
    let words = Pos2::new(rect.left() + WORDS, y);
    let name = time.map_or(ALL_DAY, |t| &t.name);
    let room = end - words.x - if at.set[1] { 30.0 } else { 8.0 };
    let end = elided_text(p, words, name, k.font(), color, room).right();
    if at.set[1] && !row.light {
        glyph(p, k, Pos2::new(end + 12.0, y), OWN, 13.0, k.t.select_bright);
    }
    if on {
        widgets::follow(ui, ui.id().with("chosen"), name, rect);
    }
    if resp.clicked() {
        if layered {
            st.doc.times.only_now = time.is_some();
        }
        if let Some(time) = time {
            st.doc.times.show_at(slot.category, &time.name);
        }
    }
    row.field(ui, k, st, &[slot], std::slice::from_ref(at), field);
}
