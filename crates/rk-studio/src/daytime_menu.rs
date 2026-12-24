// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The time of day in the row over the viewport, and its menu: the hours
//! of the story's clock with its periods, and the times one under the
//! other.

use egui::text::{CCursor, CCursorRange};
use egui::{Align2, Color32, Painter, Pos2, Rect, Response, Sense, Stroke, StrokeKind, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::daytime_edit::COLOURS;
use crate::daytimes::{self, Time};
use crate::hint::{self, Hint, Link};
use crate::scene::MapTime;
use crate::state::{Look, State};
use crate::widgets::{self, glyph, hair_h, hair_v, label};

/// The sign of what the time of day decides, in all scenes.
pub const SIGN: &str = icon::SUN_HORIZON;
pub const COLOUR: Color32 = Color32::from_rgb(0xa8, 0x8c, 0xe0);
/// The sign of what a scene has of its own for a time.
pub const OWN: &str = icon::MAP_PIN_AREA;

const WIDTH: f32 = 312.0;
pub const RULER: f32 = 24.0;
const BAND: f32 = 26.0;
const ROW: f32 = 26.0;

pub fn button(ui: &mut Ui, k: &Look, st: &mut State, narrow: bool) {
    let times = st.daytimes.times(&st.doc);
    if times.is_empty() {
        return;
    }
    crate::bar::between(ui, k);
    let chosen = st.doc.times.chosen.clone();
    let start = times
        .iter()
        .find(|t| Some(&t.name) == chosen.as_ref())
        .and_then(|t| t.start);
    let step = crate::bar::Step {
        sign: (SIGN, COLOUR),
        name: chosen.as_deref().unwrap_or(DEFAULT),
        side: &start.filter(|_| !narrow).map_or_else(String::new, clock_text),
        dot: false,
    };
    let resp = step.show(ui, k);
    hint::on(&resp, k, || about(st, &times));
    // A click beside what is open for one of the times shuts only that.
    let closing = match st.daytime_menu.open {
        Open::Nothing => egui::PopupCloseBehavior::CloseOnClickOutside,
        _ => egui::PopupCloseBehavior::IgnoreClicks,
    };
    let shown = egui::Popup::menu(&resp)
        .close_behavior(closing)
        .frame(egui::Frame::menu(ui.style()).inner_margin(egui::Margin::ZERO))
        .show(|ui| menu(ui, k, st, &times));
    if shown.is_none() && !st.project_settings_open {
        // Closed by a click elsewhere before the wait was over.
        if let Some((name, _)) = std::mem::take(&mut st.daytime_menu).clicked {
            st.doc.times.chosen = Some(name);
        }
    }
}

fn about(st: &State, times: &[Time]) -> Hint {
    let mut hint = Hint::new(
        SIGN,
        "Time of day",
        "The time the scene is shown at. Changes to the map, the lights and the effects are kept for this time. Everything else in the scene is the same at all times.",
    )
    .tint(COLOUR);
    let chosen = st.doc.times.chosen.as_deref().unwrap_or(DEFAULT);
    let hours = hours(times, chosen).map(|(from, to)| format!(", {} to {}", clock_text(from), clock_text(to)));
    hint = hint.fact("Now", format!("{chosen}{}", hours.unwrap_or_default()));
    match &st.daytimes.clock.place {
        Some((file, line)) => {
            let name = file.rsplit('/').next().unwrap_or(file);
            hint.link("Clock", name, Link::Script(file.to_string(), *line))
        }
        None => hint,
    }
}

/// From when to when a time of the clock is; the last goes on until the
/// first of the next day.
fn hours(times: &[Time], name: &str) -> Option<(u32, u32)> {
    let starts: Vec<(&str, u32)> = times.iter().filter_map(|t| Some((t.name.as_str(), t.start?))).collect();
    let at = starts.iter().position(|(n, _)| *n == name)?;
    Some((starts[at].1, starts[(at + 1) % starts.len()].1))
}

/// What the scene is without a time.
const DEFAULT: &str = "Default";
/// How long the menu waits after a click on a time, in seconds: a second
/// one renames it, and to show a time can take long.
const STAYS: f64 = 0.3;

/// What is open over the list of the times.
#[derive(Default)]
pub struct Menu {
    pub open: Open,
    /// The time that was clicked, and when.
    clicked: Option<(String, f64)>,
}

#[derive(Default)]
pub enum Open {
    #[default]
    Nothing,
    /// What can be done with a time, at a place on the screen.
    Actions(String, Pos2),
    Colour(String, Pos2),
    /// The name being typed, for a time that has one or for a new one.
    Name(Option<String>, String),
}

/// Minutes as the clock shows them.
pub fn clock_text(minutes: u32) -> String {
    format!("{}:{:02}", minutes / 60, minutes % 60)
}

fn menu(ui: &mut Ui, k: &Look, st: &mut State, times: &[Time]) {
    ui.set_width(WIDTH);
    ui.spacing_mut().item_spacing.y = 0.0;
    let clicked = st.daytime_menu.clicked.as_ref().map(|c| c.0.clone());
    let chosen = clicked.or_else(|| st.doc.times.chosen.clone());
    let now = ui.input(|i| i.time);
    let mut next = day(ui, k, st, times, chosen.as_deref()).map(Some);
    ui.add_space(5.0);
    next = rows(ui, k, st, times, chosen.as_deref(), true).or(next);
    ui.add_space(4.0);
    let line = ui.max_rect().shrink2(Vec2::new(5.0, 0.0));
    hair_h(ui.painter(), line.left(), line.right(), ui.cursor().top(), k.t.divider);
    ui.add_space(5.0);
    if action(ui, k, icon::PLUS, "New time of day") {
        st.daytime_menu.open = Open::Name(None, st.free_daytime_name());
    }
    if action(ui, k, icon::SLIDERS_HORIZONTAL, "Times of Day settings") {
        open_page(st, chosen);
    }
    ui.add_space(5.0);
    if st.project_settings_open {
        ui.close();
    }
    match next {
        Some(Some(name)) => st.daytime_menu.clicked = Some((name, now)),
        Some(None) => {
            st.doc.times.chosen = None;
            ui.close();
        }
        None => {}
    }
    if !matches!(st.daytime_menu.open, Open::Nothing) {
        st.daytime_menu.clicked = None;
    }
    let left = st.daytime_menu.clicked.as_ref().map(|c| STAYS - (now - c.1));
    match left {
        Some(left) if left > 0.0 => ui.ctx().request_repaint_after_secs(left as f32),
        Some(_) => {
            st.doc.times.chosen = st.daytime_menu.clicked.take().map(|c| c.0);
            ui.close();
        }
        None => {}
    }
}

/// Opens the settings page of the times, at one of them.
fn open_page(st: &mut State, name: Option<String>) {
    st.daytime_page = name.or(st.daytime_page.take());
    st.project_settings_page = crate::project_settings::TIMES_OF_DAY;
    st.project_settings_open = true;
}

/// The hours of the clock over its periods, `chosen` marked. Returns the
/// one that was clicked.
pub fn day(ui: &mut Ui, k: &Look, st: &State, times: &[Time], chosen: Option<&str>) -> Option<String> {
    let length = st.daytimes.clock.length?;
    let size = Vec2::new(ui.available_width(), RULER + BAND);
    let (rect, resp) = ui.allocate_exact_size(size, Sense::click());
    let (hours, band) = rect.split_top_bottom_at_y(rect.top() + RULER);
    let at = |pos: Pos2| ((pos.x - rect.left()) / rect.width() * length as f32) as u32;
    let under = resp.hover_pos().and_then(|pos| period(times, at(pos)));
    let now = times.iter().find(|t| Some(t.name.as_str()) == chosen);
    periods(ui, k, st, band, times, length, (now, under));
    let start = now.and_then(|t| t.start);
    ruler(ui.painter(), k, hours, length, start, hours.bottom());
    under.filter(|_| resp.clicked()).map(|t| t.name.clone())
}

/// The times one under the other, with `default` the scene without any
/// first. Returns the one that was clicked, None for no time.
pub fn rows(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    times: &[Time],
    chosen: Option<&str>,
    default: bool,
) -> Option<Option<String>> {
    let mut next = None;
    if default && row(ui, k, st, None, chosen.is_none()).0.clicked() {
        next = Some(None);
    }
    for time in times {
        if matches!(&st.daytime_menu.open, Open::Name(Some(own), _) if *own == time.name) {
            name_row(ui, k, st, tint(st, time));
            continue;
        }
        let (resp, edit) = row(ui, k, st, Some(time), chosen == Some(&time.name));
        let at = match (edit, resp.secondary_clicked()) {
            (Some(at), _) => Some(at),
            (_, true) => resp.interact_pointer_pos(),
            _ => None,
        };
        if let Some(at) = at {
            st.daytime_menu.open = Open::Actions(time.name.clone(), at);
        } else if resp.double_clicked() || resp.triple_clicked() {
            // The click that opened the menu may count as the first of three.
            st.daytime_menu.open = Open::Name(Some(time.name.clone()), time.name.clone());
        } else if resp.clicked() {
            next = Some(Some(time.name.clone()));
        }
    }
    if matches!(st.daytime_menu.open, Open::Name(None, _)) {
        name_row(ui, k, st, k.t.text_dim);
    }
    over(ui, k, st, times);
    next
}

/// A line under the times that does something. Returns whether it was
/// clicked.
pub fn action(ui: &mut Ui, k: &Look, sign: &str, text: &str) -> bool {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), Sense::click());
    let rect = rect.shrink2(Vec2::new(5.0, 0.0));
    lit(ui, k, rect, &resp);
    let color = if resp.hovered() { k.t.text_bright } else { k.t.text };
    let y = rect.center().y;
    glyph(
        ui.painter(),
        k,
        Pos2::new(rect.left() + 34.0, y),
        sign,
        14.0,
        k.t.text_dim,
    );
    label(ui.painter(), k, Pos2::new(rect.left() + 49.0, y), text, color);
    resp.clicked()
}

fn lit(ui: &Ui, k: &Look, rect: Rect, resp: &Response) {
    let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
    ui.painter()
        .rect_filled(rect, k.radius(), k.t.row_hover.gamma_multiply(lit));
}

/// The row of a time whose name is being typed.
fn name_row(ui: &mut Ui, k: &Look, st: &mut State, color: Color32) {
    let Open::Name(own, text) = &st.daytime_menu.open else {
        return;
    };
    let (own, mut text) = (own.clone(), text.clone());
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), Sense::hover());
    let rect = rect.shrink2(Vec2::new(5.0, 0.0));
    glyph(
        ui.painter(),
        k,
        Pos2::new(rect.left() + 34.0, rect.center().y),
        SIGN,
        15.0,
        color,
    );
    let field = rect.with_min_x(rect.left() + 45.0).shrink2(Vec2::new(0.0, 2.0));
    let wrong = st.wrong_daytime_name(own.as_deref(), &text);
    let edge = if wrong.is_some() { k.t.stop } else { k.t.select };
    ui.painter().rect_filled(field, k.radius(), k.t.input);
    ui.painter()
        .rect_stroke(field, k.radius(), Stroke::new(1.0, edge), StrokeKind::Inside);
    let id = ui.id().with(("daytime name", &own));
    let inner = field.shrink2(Vec2::new(4.0, 0.0));
    let edit = ui.new_child(egui::UiBuilder::new().max_rect(inner)).put(
        inner,
        egui::TextEdit::singleline(&mut text)
            .id(id)
            .frame(egui::Frame::NONE)
            .margin(egui::Margin::ZERO)
            .vertical_align(egui::Align::Center)
            .font(k.font())
            .text_color(k.t.text_bright),
    );
    let first = !edit.has_focus() && !edit.lost_focus();
    let (entered, left) = ui.input_mut(|i| {
        let left = i.consume_key(egui::Modifiers::NONE, egui::Key::Escape);
        (i.key_pressed(egui::Key::Enter), left)
    });
    let done = left || edit.lost_focus() && !(entered && wrong.is_some());
    if first || edit.lost_focus() && !done {
        edit.request_focus();
    }
    if first {
        let mut state = egui::TextEdit::load_state(ui.ctx(), id).unwrap_or_default();
        let all = CCursorRange::two(CCursor::new(0), CCursor::new(text.chars().count()));
        state.cursor.set_char_range(Some(all));
        state.store(ui.ctx(), id);
    }
    if let Some(why) = wrong.as_ref().filter(|_| !done) {
        edit.show_tooltip_text(why);
    }
    if !done {
        st.daytime_menu.open = Open::Name(own, text);
        return;
    }
    st.daytime_menu.open = Open::Nothing;
    if left || wrong.is_some() {
        return;
    }
    match own {
        Some(own) => st.rename_daytime(ui.ctx(), &own, &text),
        None => st.new_daytime(&text),
    }
}

const PICKER: &str = "daytime colour";

/// What can be done with a time, or its colour, over the list.
fn over(ui: &mut Ui, k: &Look, st: &mut State, times: &[Time]) {
    let (Open::Actions(name, at) | Open::Colour(name, at)) = &st.daytime_menu.open else {
        return;
    };
    let (name, at) = (name.clone(), *at);
    let Some(time) = times.iter().find(|t| t.name == name) else {
        st.daytime_menu.open = Open::Nothing;
        return;
    };
    let was = matches!(st.daytime_menu.open, Open::Colour(..));
    let mut next = None;
    let shown = egui::Area::new(egui::Id::new(("daytime actions", was)))
        .kind(egui::UiKind::Menu)
        .order(egui::Order::Tooltip)
        .fixed_pos(at)
        .show(ui.ctx(), |ui| {
            egui::containers::menu::menu_style(ui.style_mut());
            egui::Frame::menu(ui.style()).show(ui, |ui| match was {
                true => colour(ui, k, st, time),
                false => {
                    ui.set_max_width(210.0);
                    ui.with_layout(egui::Layout::top_down_justified(egui::Align::LEFT), |ui| {
                        next = actions(ui, k, st, time, at);
                    });
                }
            });
        });
    let id = egui::Id::new(PICKER);
    let finer = widgets::picker_closing(ui.ctx(), id) == egui::PopupCloseBehavior::IgnoreClicks;
    let outside = ui.input(|i| {
        let at = i.pointer.interact_pos().unwrap_or_default();
        i.pointer.any_pressed() && !shown.response.rect.contains(at)
    });
    let left = ui.input_mut(|i| i.consume_key(egui::Modifiers::NONE, egui::Key::Escape));
    if let Some(next) = next {
        st.daytime_menu.open = next;
    } else if left || outside && !finer {
        st.daytime_menu.open = Open::Nothing;
    }
}

fn actions(ui: &mut Ui, k: &Look, st: &mut State, time: &Time, at: Pos2) -> Option<Open> {
    let mut next = None;
    let name = || time.name.clone();
    if widgets::menu_item(ui, k, icon::PENCIL_SIMPLE, "Rename", "", true) {
        next = Some(Open::Name(Some(name()), name()));
    }
    if widgets::menu_item(ui, k, icon::PALETTE, "Colour", "", true) {
        next = Some(Open::Colour(name(), at));
    }
    if !st.project_settings_open
        && widgets::menu_item(ui, k, icon::SLIDERS_HORIZONTAL, "Open in Project Settings", "", true)
    {
        open_page(st, Some(name()));
        next = Some(Open::Nothing);
    }
    // One of the clock's is the script's.
    if time.start.is_none() && !st.daytimes.clock.times.iter().any(|t| t.name == time.name) {
        ui.separator();
        if widgets::menu_item(ui, k, icon::TRASH, "Delete", "", true) {
            st.doc.delete_daytime(&time.name);
            next = Some(Open::Nothing);
        }
    }
    next
}

fn colour(ui: &mut Ui, k: &Look, st: &mut State, time: &Time) {
    let [r, g, b, _] = tint(st, time).to_array();
    let before = [r, g, b].map(|c| f32::from(c) / 255.0);
    let mut color = before;
    widgets::color_picker_from(ui, k, egui::Id::new(PICKER), &mut color, &COLOURS);
    if color != before {
        let held = ui.input(|i| i.pointer.any_down());
        set_colour(st, &time.name, color, held);
    }
}

pub fn set_colour(st: &mut State, name: &str, color: [f32; 3], held: bool) {
    st.doc
        .edit_daytime(name, held, |c| c.color = Some(widgets::color_hex(color)));
}

/// The period a minute of the day is in: the last one goes on past
/// midnight.
fn period(times: &[Time], minute: u32) -> Option<&Time> {
    let with_start = || times.iter().filter(|t| t.start.is_some());
    with_start()
        .rfind(|t| t.start <= Some(minute))
        .or_else(|| with_start().next_back())
}

/// The hours as the Timeline draws its frames, down to `bottom` with the
/// line of the hour `now`.
pub fn ruler(p: &Painter, k: &Look, rect: Rect, length: u32, now: Option<u32>, bottom: f32) {
    p.rect_filled(rect, 0.0, k.t.header);
    hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.divider);
    let x = |minute: u32| (rect.left() + rect.width() * minute as f32 / length.max(1) as f32).round();
    let tag = now.map(|now| {
        let text = p.layout_no_wrap(clock_text(now), k.small(), Color32::WHITE);
        let size = Vec2::new(text.size().x + 10.0, 15.0);
        let half = size.x / 2.0;
        let middle = (x(now) + 0.5).clamp(rect.left() + half + 1.0, rect.right() - half - 1.0);
        (Rect::from_center_size(Pos2::new(middle, rect.top() + 9.0), size), text)
    });
    let hours = length / 60;
    let major = [1, 2, 3, 6, 12, 24]
        .into_iter()
        .find(|m| hours <= m * 4)
        .unwrap_or(hours);
    for hour in 0..hours {
        let whole = hour % major == 0;
        if !whole && hours > 48 {
            continue;
        }
        let (at, color) = (x(hour * 60), if whole { k.t.text_dim } else { k.t.hover });
        hair_v(
            p,
            at,
            rect.bottom() - if whole { 9.0 } else { 4.0 },
            rect.bottom() - 1.0,
            color,
        );
        if whole {
            let text = p.layout_no_wrap(clock_text(hour * 60), k.small(), k.t.text_dim);
            let place = Rect::from_min_size(Pos2::new(at + 4.0, rect.top() + 9.0 - text.size().y / 2.0), text.size());
            if !tag.as_ref().is_some_and(|(tag, _)| tag.expand(2.0).intersects(place)) {
                p.galley(place.min, text, k.t.text_dim);
            }
        }
    }
    let (Some(now), Some((tag, text))) = (now, tag) else {
        return;
    };
    hair_v(p, x(now), rect.top() + 4.0, bottom, k.t.select);
    p.rect_filled(tag, 3.0, k.t.select);
    p.galley(tag.center() - text.size() / 2.0, text, Color32::WHITE);
}

/// The periods as blocks along the hours.
fn periods(
    ui: &Ui,
    k: &Look,
    st: &State,
    band: Rect,
    times: &[Time],
    length: u32,
    (now, under): (Option<&Time>, Option<&Time>),
) {
    let p = ui.painter().with_clip_rect(band);
    p.rect_filled(band, 0.0, k.t.well);
    let x = |minute: u32| (band.left() + band.width() * minute as f32 / length.max(1) as f32).round();
    let starts: Vec<(&Time, u32)> = times.iter().filter_map(|t| Some((t, t.start?))).collect();
    for (i, &(time, start)) in starts.iter().enumerate() {
        let end = starts.get(i + 1).map_or(length, |next| next.1);
        let on = now == Some(time);
        let lit = if on || under == Some(time) { 0.35 } else { 0.62 };
        let fill = tint(st, time).lerp_to_gamma(k.t.well, lit);
        let block = |from: u32, to: u32| Rect::from_x_y_ranges(x(from) + 1.0..=x(to) - 1.0, band.y_range().shrink(3.0));
        let mut blocks = vec![block(start, end)];
        if i + 1 == starts.len() && starts[0].1 > 0 {
            blocks.push(block(0, starts[0].1));
        }
        let text = p.layout_no_wrap(time.name.clone(), k.small(), k.t.text_bright);
        // The name stands once, where the period has the most room.
        let widest = blocks.iter().copied().max_by(|a, b| a.width().total_cmp(&b.width()));
        for block in blocks {
            p.rect_filled(block, 2.0, fill);
            if on {
                p.rect_stroke(block, 2.0, Stroke::new(1.0, k.t.text_bright), StrokeKind::Inside);
            }
            if Some(block) == widest && text.size().x + 8.0 <= block.width() {
                let at = Pos2::new(block.left() + 5.0, block.center().y - text.size().y / 2.0);
                p.galley(at, text.clone(), k.t.text_bright);
            }
        }
    }
}

/// The colour a time is known by: its own, else its fog's, else its
/// light's.
pub fn tint(st: &State, time: &Time) -> Color32 {
    if let Some(own) = st.doc.times.colour(&time.name) {
        let [r, g, b] = widgets::to_bytes(own);
        return Color32::from_rgb(r, g, b);
    }
    let layers = daytimes::layers(&st.doc.times.project, st.doc.scene(), &time.name);
    if let Some([r, g, b]) = layers.iter().rev().find_map(|c| c.fog_colour()) {
        return Color32::from_rgb(r, g, b);
    }
    light_colour(layers.iter().rev().find_map(|c| c.map_time()).unwrap_or(time.light))
}

pub fn light_colour(light: MapTime) -> Color32 {
    match light {
        MapTime::Day => Color32::from_rgb(0x5f, 0xa8, 0xe0),
        MapTime::Evening => Color32::from_rgb(0xe8, 0xa0, 0x7c),
        MapTime::Night => Color32::from_rgb(0x5a, 0x66, 0xb4),
    }
}

/// One time, or the scene without any. At its right end a button for what
/// can be done with it: where to open that, once it is clicked.
fn row(ui: &mut Ui, k: &Look, st: &State, time: Option<&Time>, on: bool) -> (Response, Option<Pos2>) {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), Sense::click());
    let rect = rect.shrink2(Vec2::new(5.0, 0.0));
    let button = Rect::from_center_size(Pos2::new(rect.right() - 13.0, rect.center().y), Vec2::splat(20.0));
    let edit = time.map(|_| ui.interact(button, resp.id.with("edit"), Sense::click()));
    let over = resp.hovered() || edit.as_ref().is_some_and(Response::hovered);
    let lit = ui.ctx().animate_bool_with_time(resp.id, over, 0.12);
    let p = ui.painter();
    p.rect_filled(rect, k.radius(), k.t.row_hover.gamma_multiply(lit));
    let y = rect.center().y;
    if on {
        glyph(
            p,
            k,
            Pos2::new(rect.left() + 12.0, y),
            icon::CHECK,
            14.0,
            k.t.text_bright,
        );
    }
    let name = time.map_or(DEFAULT, |t| &t.name);
    let color = time.map_or(k.t.text_dim, |t| tint(st, t).lerp_to_gamma(Color32::WHITE, 0.25));
    glyph(p, k, Pos2::new(rect.left() + 34.0, y), SIGN, 15.0, color);
    let color = if on || over { k.t.text_bright } else { k.t.text };
    let end = label(p, k, Pos2::new(rect.left() + 49.0, y), name, color);
    let (Some(time), Some(edit)) = (time, edit) else {
        return (resp, None);
    };
    if time.own {
        glyph(p, k, Pos2::new(end + 14.0, y), OWN, 13.0, k.t.text_dim);
    }
    if let Some(start) = time.start {
        let at = Pos2::new(button.left() - 8.0, y);
        p.text(at, Align2::RIGHT_CENTER, clock_text(start), k.font(), k.t.text_dim);
    }
    if edit.hovered() {
        p.rect_filled(button, k.radius(), k.t.hover);
    }
    let color = if edit.hovered() { k.t.text_bright } else { k.t.text_dim };
    glyph(p, k, button.center(), icon::PENCIL_SIMPLE, 13.0, color);
    let at = edit.clicked().then(|| button.right_top() + Vec2::new(8.0, 0.0));
    (resp, at)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_last_period_goes_on_past_midnight() {
        let time = |name: &str, start| Time {
            name: name.to_owned(),
            start,
            light: MapTime::Day,
            own: false,
        };
        let times = [time("Work", Some(480)), time("Night", Some(1320)), time("Storm", None)];
        let at = |minute| period(&times, minute).map(|t| t.name.as_str());
        assert_eq!(
            [at(0), at(480), at(1319), at(1320)].map(Option::unwrap),
            ["Night", "Work", "Work", "Night"]
        );
        assert_eq!(period(&times[2..], 0), None);
        assert_eq!(clock_text(1085), "18:05");
    }
}
