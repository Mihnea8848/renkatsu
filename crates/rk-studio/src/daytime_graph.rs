// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! One value of the scene at every time of day: the window a mark in
//! Properties opens. Under the bar of the day a number is a line along the
//! hours, and all else a picture for each time, side by side.

use egui::{Color32, Pos2, Rect, Sense, Stroke, StrokeKind, TextureHandle, Ui, Vec2};
use egui_phosphor::regular as icon;
use toml::Value;

use crate::day_bar::DayBar;
use crate::daytime_menu::OWN;
use crate::daytimes::{short, At, Set, Time, NONE};
use crate::map_menu::{light_pictures, own_sun};
use crate::properties::FINE;
use crate::scene::{Content, MapTime, Object, ObjectId, FILTERS};
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, elided_text, glyph, hair_h, hair_v, Marker};

const TITLE: f32 = 28.0;
const FIELDS: f32 = 34.0;

/// The window of a number: what its lines are at the left, and they beside it.
const GRAPH: f32 = 520.0;
const LEGEND: f32 = 92.0;
const PLOT: f32 = 84.0;
/// What a time of the clock takes at least, on average. A window too narrow
/// for that scrolls, and then gives each as much as most names need.
const SLOT: f32 = 44.0;
const ROOMY: f32 = 76.0;
/// How wide a time without hours is, after the day.
const ASIDE: f32 = 62.0;
/// How many of those the window has room for.
const ASIDES: usize = 3;

/// The window of all else: how many pictures stand in a line, how wide they
/// are at least, and the least that the fields need.
const LINE: usize = 6;
const PICTURE: f32 = 80.0;
const GAP: f32 = 6.0;
const PICTURES: f32 = 444.0;
/// How many lines of pictures are in sight. The half one tells of more.
const LINES: f32 = 3.5;

/// The open window.
pub struct Graph {
    object: ObjectId,
    row: &'static str,
    at: Pos2,
    /// The time whose values are in the fields.
    time: String,
    /// The one the viewport showed last.
    shown: String,
}

/// What a value is, for its place in the window and its field.
#[derive(Debug, Clone, Copy, PartialEq)]
enum Kind {
    Number(f32, f32, usize),
    /// A colour; with one to start from where the map has its own.
    Colour(Option<[f32; 3]>),
    Switch,
    Choice(&'static [&'static str]),
}

#[derive(Debug, Clone, Copy, PartialEq)]
enum Shown {
    Number(f32),
    Colour(Option<[f32; 3]>),
    Switch(bool),
    Choice(usize),
}

const MAPS_OWN: &str = "Map's own";
const LIGHTS: [&str; 3] = ["Day", "Evening", "Night"];
const FILTER: [&str; FILTERS.len() + 1] = {
    let mut names = [MAPS_OWN; FILTERS.len() + 1];
    let mut i = 0;
    while i < FILTERS.len() {
        names[i + 1] = FILTERS[i];
        i += 1;
    }
    names
};
const DECAY: [&str; 5] = ["None", "25%", "50%", "75%", "100%"];
/// How far one sees in mist that is switched on.
const MIST: f32 = 6.0;

fn kind(object: &Object, row: &str) -> Kind {
    match (&object.content, row) {
        (_, "Map light") => Kind::Choice(&LIGHTS),
        (_, "Filter decay") => Kind::Choice(&DECAY),
        (_, "Filter") => Kind::Choice(&FILTER),
        (_, "Ground mist") => Kind::Switch,
        (_, "Sun heading") => Kind::Number(0.0, 359.0, 0),
        (_, "Sun elevation") => Kind::Number(-90.0, 90.0, 0),
        (Content::Light { .. }, "Colour") | (_, "Sky brightness") => Kind::Colour(None),
        (_, "Colour") => Kind::Colour(Some(crate::scene::FOG_COLOUR)),
        (_, "Ray colour") => Kind::Colour(Some([1.0; 3])),
        (Content::Light { .. }, _) => Kind::Number(0.0, 8.0, 2),
        (Content::Effect { effect }, _) => {
            let (low, high) = effect.range(row);
            Kind::Number(low, high, 2)
        }
        _ => Kind::Number(0.0, 1.0, 2),
    }
}

/// A value as the window shows it. `sun` is the map's own.
fn read(kind: Kind, row: &str, value: &Value, sun: [f32; 2]) -> Shown {
    let none = value.as_str() == Some(NONE);
    match kind {
        Kind::Number(_, high, _) => Shown::Number(match row {
            "Sun heading" => angles(value, sun)[0],
            "Sun elevation" => angles(value, sun)[1],
            // Without fog or mist one sees as far as can be.
            _ => number(value).unwrap_or(high),
        }),
        Kind::Colour(_) => Shown::Colour(value.clone().try_into().ok()),
        Kind::Switch => Shown::Switch(!none),
        Kind::Choice(names) => Shown::Choice(match row {
            "Map light" => {
                let light = value.clone().try_into::<MapTime>().unwrap_or_default();
                MapTime::ALL.iter().position(|t| *t == light).unwrap_or(0)
            }
            "Filter" => value.as_integer().map_or(0, |f| f as usize + 1),
            _ => (number(value).unwrap_or(0.0) * (names.len() - 1) as f32).round() as usize,
        }),
    }
}

/// What a value becomes when the window shows `shown`.
fn write(kind: Kind, row: &str, old: &Value, shown: Shown, sun: [f32; 2]) -> Value {
    let float = |n: f32| short(Value::from(f64::from(n)));
    match (shown, kind) {
        (Shown::Number(n), _) => match row {
            "Sun heading" => Value::from(vec![float(n), float(angles(old, sun)[1])]),
            "Sun elevation" => Value::from(vec![float(angles(old, sun)[0]), float(n)]),
            _ => float(n),
        },
        (Shown::Colour(Some(color)), _) => Value::from(color.map(float).to_vec()),
        (Shown::Switch(true), _) => float(MIST),
        (Shown::Colour(None) | Shown::Switch(false), _) => Value::from(NONE),
        (Shown::Choice(chosen), Kind::Choice(names)) => match row {
            "Map light" => Value::try_from(MapTime::ALL[chosen]).unwrap_or_else(|_| old.clone()),
            "Filter" => chosen
                .checked_sub(1)
                .map_or(Value::from(NONE), |f| Value::from(f as i64)),
            _ => float(chosen as f32 / (names.len() - 1) as f32),
        },
        (Shown::Choice(_), _) => old.clone(),
    }
}

fn is_light(object: &Object) -> bool {
    matches!(object.content, Content::Light { .. })
}

fn number(value: &Value) -> Option<f32> {
    let whole = value.as_integer().map(|n| n as f32);
    value.as_float().map(|n| n as f32).or(whole)
}

fn angles(value: &Value, sun: [f32; 2]) -> [f32; 2] {
    value.clone().try_into().unwrap_or(sun)
}

/// The least and the most the window shows of a value: from nothing to a
/// round number over the largest.
fn scale(values: impl Iterator<Item = f32>, (low, high): (f32, f32)) -> (f32, f32) {
    let (least, most) = values.fold((0f32, 0f32), |(a, b), v| (a.min(v), b.max(v)));
    let round = |v: f32| {
        let tens = 10f32.powf(v.max(1e-3).log10().floor());
        let steps = [1.0, 1.5, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0, 10.0];
        let step = steps.into_iter().find(|s| s * tens >= v * 0.999);
        step.unwrap_or(10.0) * tens
    };
    let bottom = if least < 0.0 { (-round(-least)).max(low) } else { 0.0 };
    let top = if most > 0.0 { round(most).min(high) } else { 0.0 };
    match top > bottom {
        true => (bottom, top),
        false => (bottom, bottom + 1.0),
    }
}

/// Opens the window for the value of a row, beside the panel it is in, or
/// shuts it if it is open for that one.
pub fn toggle(st: &mut State, object: ObjectId, row: &'static str, panel: Rect, y: f32) {
    let (Some(time), Some(of)) = (st.doc.daytime().map(str::to_owned), st.doc.scene().get(object)) else {
        return;
    };
    let times = st.daytimes.times(&st.doc);
    let wide = width(kind(of, row), &times, st.daytimes.clock.times.len());
    if st
        .daytime_graph
        .take()
        .is_some_and(|g| g.object == object && g.row == row)
    {
        return;
    }
    let left = panel.left() - wide - 8.0;
    let x = if left > 0.0 { left } else { panel.right() + 8.0 };
    st.daytime_graph = Some(Graph {
        object,
        row,
        at: Pos2::new(x, y - TITLE / 2.0),
        shown: time.clone(),
        time,
    });
}

/// `clock` of the times are the clock's.
fn width(kind: Kind, times: &[Time], clock: usize) -> f32 {
    match kind {
        Kind::Number(..) => GRAPH + ASIDE * (times.len() - clock).min(ASIDES).saturating_sub(1) as f32,
        _ => {
            let line = times.len().min(LINE) as f32;
            (line * (PICTURE + GAP) + 20.0 - GAP).max(PICTURES)
        }
    }
}

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    let Some(mut graph) = st.daytime_graph.take() else {
        return;
    };
    let Some(shown) = st.doc.daytime().map(str::to_owned) else {
        return;
    };
    if st.doc.selected != Some(graph.object) || st.game.is_some() {
        return;
    }
    let times = st.daytimes.times(&st.doc);
    if shown != graph.shown || !times.iter().any(|t| t.name == graph.time) {
        graph.time = shown.clone();
        graph.shown = shown;
    }
    let mut open = true;
    let area = egui::Area::new(egui::Id::new("daytime graph"))
        .order(egui::Order::Middle)
        .current_pos(graph.at)
        .show(ctx, |ui| {
            egui::Frame::menu(ui.style())
                .inner_margin(egui::Margin::ZERO)
                .show(ui, |ui| {
                    ui.spacing_mut().item_spacing = Vec2::ZERO;
                    open = window(ui, k, st, &mut graph, &times);
                });
        });
    let room = ctx.content_rect();
    let last = (room.max - area.response.rect.size()).max(room.min);
    graph.at = graph.at.clamp(room.min, last);
    let free = ctx.memory(|m| m.focused().is_none()) && !egui::Popup::is_any_open(ctx);
    if free && ctx.input_mut(|i| i.consume_key(egui::Modifiers::NONE, egui::Key::Escape)) {
        open = false;
    }
    if open {
        st.daytime_graph = Some(graph);
    }
}

/// Returns whether the window stays open.
fn window(ui: &mut Ui, k: &Look, st: &mut State, graph: &mut Graph, times: &[Time]) -> bool {
    let Some(object) = st.doc.scene().get(graph.object).cloned() else {
        return false;
    };
    let row = graph.row;
    let values: Option<Vec<At>> = times.iter().map(|t| st.doc.value_at(&t.name, object.id, row)).collect();
    let Some(values) = values else { return false };
    let Some(now) = times.iter().position(|t| t.name == graph.time) else {
        return false;
    };
    let kind = kind(&object, row);
    let clock = st.daytimes.clock.times.len();
    ui.set_width(width(kind, times, clock));
    let open = title(ui, k, graph, &object.name);
    let sun = own_sun(st);
    let shown: Vec<[Shown; 2]> = values
        .iter()
        .map(|at| [&at.all, &at.here].map(|v| read(kind, row, v, sun)))
        .collect();
    let day = Day {
        times,
        clock,
        now,
        kind,
        values: &values,
        shown: &shown,
    };
    let clicked = match kind {
        // A light is one scene's: there is nothing to compare it with.
        Kind::Number(..) => number_window(ui, k, st, &day, is_light(&object)),
        _ => {
            let pictures = match &object.content {
                Content::Map { map, .. } if row == "Map light" => light_pictures(ui.ctx(), st, map),
                _ => Default::default(),
            };
            pictures_window(ui, k, st, &day, &pictures)
        }
    };
    if let Some(time) = clicked {
        graph.time = times[time].name.clone();
    }
    fields(ui, k, st, graph, (kind, sun), &values[now], &shown[now]);
    open
}

fn title(ui: &mut Ui, k: &Look, graph: &mut Graph, object: &str) -> bool {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), TITLE), Sense::drag());
    graph.at += resp.drag_delta();
    let p = ui.painter();
    p.rect_filled(rect, 0.0, k.t.header);
    hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.divider);
    let y = rect.center().y;
    let end = widgets::label(p, k, Pos2::new(rect.left() + 10.0, y), graph.row, k.t.text_bright);
    let button = Rect::from_center_size(Pos2::new(rect.right() - 15.0, y), Vec2::splat(20.0));
    let room = button.left() - end - 16.0;
    elided_text(p, Pos2::new(end + 8.0, y), object, k.font(), k.t.text_dim, room);
    let close = ui.interact(button, ui.id().with("close"), Sense::click());
    let p = ui.painter();
    if close.hovered() {
        p.rect_filled(button, k.radius(), k.t.hover);
    }
    let color = if close.hovered() { k.t.text_bright } else { k.t.text_dim };
    glyph(p, k, button.center(), icon::X, 12.0, color);
    !close.clicked()
}

/// The value at all the times.
struct Day<'a> {
    times: &'a [Time],
    /// How many of them are the clock's.
    clock: usize,
    now: usize,
    kind: Kind,
    values: &'a [At],
    /// In all scenes, and in this one.
    shown: &'a [[Shown; 2]],
}

impl Day<'_> {
    /// How much of `width` the hours take, before the times without any.
    fn part(&self, width: f32) -> f32 {
        match (self.clock, self.times.len() - self.clock) {
            (0, _) => 0.0,
            (_, 0) => 1.0,
            (_, n) => 1.0 - ASIDE * n.min(ASIDES) as f32 / width,
        }
    }
}

/// A number along the day; `alone`, it has none of all scenes beside it.
/// Returns the time that was clicked.
fn number_window(ui: &mut Ui, k: &Look, st: &State, day: &Day, alone: bool) -> Option<usize> {
    let wide = ui.available_width();
    let legend = if alone { 0.0 } else { LEGEND };
    let room = wide - legend;
    let aside = day.times.len() - day.clock;
    let count = day.clock as f32;
    let hours = match room - ASIDE * aside.min(ASIDES) as f32 {
        _ if day.clock == 0 => 0.0,
        hours if hours < SLOT * count => ROOMY * count,
        hours => hours,
    };
    let long = (hours + ASIDE * aside as f32).max(room);
    let bar = DayBar::new(st, day.times, if aside == 0 { 1.0 } else { hours / long });
    let (rect, _) = ui.allocate_exact_size(Vec2::new(wide, bar.height() + PLOT), Sense::hover());
    let area = rect.with_min_x(rect.left() + legend);
    let inside = &mut ui.new_child(egui::UiBuilder::new().max_rect(area));
    inside.style_mut().always_scroll_the_only_direction = true;
    let clicked = egui::ScrollArea::horizontal()
        .id_salt("line")
        .show(inside, |ui| {
            let (area, resp) = ui.allocate_exact_size(Vec2::new(long, area.height()), Sense::click());
            hours_and_line(ui, k, st, &bar, day, (area, &resp));
            let pos = resp.interact_pointer_pos().filter(|_| resp.clicked())?;
            bar.at(area, pos)
        })
        .inner;
    if !alone {
        let p = ui.painter_at(rect);
        let plot = area.with_min_y(area.top() + bar.height());
        let side = rect.with_max_x(area.left());
        p.rect_filled(side, 0.0, k.t.panel);
        hair_v(&p, area.left() - 1.0, rect.top(), rect.bottom(), k.t.divider);
        let scene = st.project.open_scene_name(&st.doc.scene().name);
        let y = plot.center().y;
        for (y, name, all) in [(y - 11.0, scene, false), (y + 11.0, "All scenes", true)] {
            let ends = [side.left() + 10.0, side.left() + 22.0].map(|x| Pos2::new(x, y));
            match all {
                true => p.extend(all_scenes_line(k, &ends)),
                false => _ = p.line_segment(ends, own_line(k)),
            }
            let at = Pos2::new(side.left() + 28.0, y);
            elided_text(&p, at, name, k.small(), k.t.text, side.right() - at.x - 6.0);
        }
    }
    clicked
}

fn hours_and_line(ui: &Ui, k: &Look, st: &State, bar: &DayBar, day: &Day, (area, resp): (Rect, &egui::Response)) {
    let plot = area.with_min_y(area.top() + bar.height());
    let p = ui.painter_at(area);
    p.rect_filled(plot, 0.0, k.t.well);
    for (i, span) in bar.spans.iter().enumerate() {
        let on = ui
            .ctx()
            .animate_bool_with_time(resp.id.with(i), span.time == day.now, 0.12);
        let column = bar.place(plot, span);
        p.rect_filled(column, 0.0, Theme::glass(k.t.select, (46.0 * on) as u8));
        if i > 0 {
            hair_v(&p, column.left(), column.top(), column.bottom(), k.t.divider);
        }
        if span.time == day.now {
            let name = &day.times[day.now].name;
            widgets::follow(ui, resp.id.with("chosen"), name, column.expand2(Vec2::new(SLOT, 0.0)));
        }
    }
    bar.show(ui, k, st, area, resp, Some(day.now));
    hair_h(&p, area.left(), area.right(), plot.top(), k.t.divider);
    line(ui, k, plot, bar, day);
}

fn own_line(k: &Look) -> Stroke {
    Stroke::new(1.5, k.t.accent)
}

fn all_scenes_line(k: &Look, ends: &[Pos2]) -> Vec<egui::Shape> {
    egui::Shape::dashed_line(ends, Stroke::new(1.0, k.t.text_dim), 3.0, 3.0)
}

/// A number as a line over the day. Where the scene has its own, the value
/// of all scenes is dashed.
fn line(ui: &Ui, k: &Look, plot: Rect, bar: &DayBar, day: &Day) {
    let Kind::Number(least, most, places) = day.kind else {
        return;
    };
    let shown = day.shown;
    let p = ui.painter().with_clip_rect(plot);
    let value = |time: usize, layer: usize| match shown[time][layer] {
        Shown::Number(n) => n,
        _ => 0.0,
    };
    let all = (0..shown.len()).flat_map(|t| [value(t, 0), value(t, 1)]);
    let (low, high) = scale(all, (least, most));
    let inner = plot.shrink2(Vec2::new(0.0, 14.0));
    let y = |v: f32| (inner.bottom() - inner.height() * ((v - low) / (high - low)).clamp(0.0, 1.0)).round();
    for part in [0.0, 0.5, 1.0] {
        hair_h(&p, plot.left(), plot.right(), y(low + (high - low) * part), k.t.line);
    }
    let mut paths: Vec<Vec<Pos2>> = Vec::new();
    for span in &bar.spans {
        let place = bar.place(plot, span);
        let ends = |v: f32| [Pos2::new(place.left(), y(v)), Pos2::new(place.right(), y(v))];
        let [all, here] = [0, 1].map(|layer| value(span.time, layer));
        if all != here {
            p.extend(all_scenes_line(k, &ends(all)));
        }
        match paths.last_mut().filter(|_| span.joined) {
            Some(path) => path.extend(ends(here)),
            None => paths.push(ends(here).to_vec()),
        }
    }
    for path in paths {
        p.add(egui::Shape::line(path, own_line(k)));
    }
    for span in &bar.spans {
        let place = bar.place(plot, span);
        let n = value(span.time, 1);
        let color = if span.time == day.now {
            k.t.text_bright
        } else {
            k.t.text_dim
        };
        let places = if n.abs() < 100.0 { places } else { 0 };
        let text = p.layout_no_wrap(format!("{n:.places$}"), k.small(), color);
        if text.size().x + 6.0 > place.width() && span.time != day.now {
            continue;
        }
        // Away from the dashed line, if there is one.
        let below = match value(span.time, 0) - n {
            gap if gap.abs() > f32::EPSILON => gap > 0.0,
            _ => y(n) < plot.top() + 26.0,
        };
        let at = Pos2::new(place.center().x, y(n) + if below { 9.0 } else { -9.0 });
        p.galley(at - text.size() / 2.0, text, color);
    }
}

/// The value of each time as a picture, side by side. Returns the time that
/// was clicked.
fn pictures_window(
    ui: &mut Ui,
    k: &Look,
    st: &State,
    day: &Day,
    pictures: &[Option<TextureHandle>; 3],
) -> Option<usize> {
    let mut clicked = None;
    let wide = ui.available_width();
    let bar = DayBar::new(st, day.times, day.part(wide));
    if bar.length.is_some() {
        let (rect, resp) = ui.allocate_exact_size(Vec2::new(wide, bar.height()), Sense::click());
        bar.show(ui, k, st, rect, &resp, Some(day.now));
        let pos = resp.interact_pointer_pos().filter(|_| resp.clicked());
        clicked = pos.and_then(|pos| bar.at(rect, pos));
        hair_h(
            ui.painter(),
            rect.left(),
            rect.right(),
            rect.bottom() - 1.0,
            k.t.divider,
        );
    }
    let columns = day.times.len().clamp(1, LINE);
    let step = (wide - 20.0 + GAP) / columns as f32;
    let size = Vec2::new(step - GAP, ((step - GAP) * 9.0 / 16.0).min(54.0).round());
    let line = size.y + 50.0;
    let lines = day.times.len().div_ceil(columns);
    let screen = ui.ctx().content_rect().height();
    let sight = (LINES * line).min(screen - 260.0).max(line);
    let picked = egui::ScrollArea::vertical()
        .id_salt("pictures")
        .max_height(sight)
        .auto_shrink([false, true])
        .show(ui, |ui| {
            let size_of_all = Vec2::new(wide, line * lines as f32 + 2.0);
            let (rect, _) = ui.allocate_exact_size(size_of_all, Sense::hover());
            let mut picked = None;
            for i in 0..day.times.len() {
                let corner = Vec2::new(10.0 + step * (i % columns) as f32, line * (i / columns) as f32);
                let cell = Rect::from_min_size(rect.min + corner, Vec2::new(size.x, line));
                if i == day.now {
                    widgets::follow(ui, ui.id().with("chosen"), &day.times[i].name, cell);
                }
                if ui.is_rect_visible(cell) && picture_of(ui, k, day, i, (cell, size), pictures) {
                    picked = Some(i);
                }
            }
            picked
        })
        .inner;
    picked.or(clicked)
}

/// Returns whether it was clicked.
fn picture_of(
    ui: &Ui,
    k: &Look,
    day: &Day,
    i: usize,
    (cell, size): (Rect, Vec2),
    pictures: &[Option<TextureHandle>; 3],
) -> bool {
    let p = ui.painter().clone();
    let picture = Rect::from_min_size(cell.min + Vec2::new(0.0, 25.0), size);
    let resp = ui.interact(cell, ui.id().with(("time", i)), Sense::click());
    let on = i == day.now;
    let color = if on || resp.hovered() {
        k.t.text_bright
    } else {
        k.t.text
    };
    let at = Pos2::new(cell.left(), cell.top() + 14.0);
    elided_text(&p, at, &day.times[i].name, k.small(), color, size.x);
    paint(
        &p,
        k,
        picture,
        day.shown[i][1],
        day.kind,
        pictures,
        on || resp.hovered(),
    );
    let lit = ui.ctx().animate_bool_with_time(resp.id, on, 0.12);
    if resp.hovered() && !on {
        p.rect_stroke(picture, 0.0, Stroke::new(1.0, k.t.hover), StrokeKind::Outside);
    }
    let edge = Stroke::new(2.0, k.t.select.gamma_multiply(lit));
    p.rect_stroke(picture, 0.0, edge, StrokeKind::Outside);

    let own = day.values[i].set[1];
    let color = if on { k.t.text_bright } else { k.t.text_dim };
    let room = size.x - if own { 32.0 } else { 0.0 };
    let name = words(day.shown[i][1], day.kind);
    let middle = Pos2::new(picture.center().x, picture.bottom() + 13.0);
    let width = widgets::text_width(ui, &name, k.small()).min(room);
    let text = elided_text(&p, middle - Vec2::new(width / 2.0, 0.0), &name, k.small(), color, room);
    if own {
        glyph(
            &p,
            k,
            Pos2::new(text.right() + 9.0, middle.y),
            OWN,
            12.0,
            k.t.select_bright,
        );
    }
    resp.clicked()
}

fn words(shown: Shown, kind: Kind) -> String {
    match (shown, kind) {
        (Shown::Colour(None), _) => MAPS_OWN.to_owned(),
        (Shown::Colour(Some(color)), _) => widgets::color_hex(color).trim_start_matches('#').to_uppercase(),
        (Shown::Switch(on), _) => ["Off", "On"][usize::from(on)].to_owned(),
        (Shown::Choice(i), Kind::Choice(names)) => names.get(i).copied().unwrap_or_default().to_owned(),
        _ => String::new(),
    }
}

fn paint(
    p: &egui::Painter,
    k: &Look,
    rect: Rect,
    shown: Shown,
    kind: Kind,
    pictures: &[Option<TextureHandle>; 3],
    lit: bool,
) {
    let sign = match (shown, kind) {
        (Shown::Colour(Some(color)), _) => {
            let [r, g, b] = widgets::to_bytes(color);
            p.rect_filled(rect, 0.0, Color32::from_rgb(r, g, b));
            return;
        }
        (Shown::Choice(i), Kind::Choice(names)) if names == LIGHTS => {
            if let Some(picture) = pictures.get(i).and_then(Option::as_ref) {
                // As much of its middle as the frame shows.
                let [w, h] = picture.size().map(|n| n as f32);
                let part = (rect.height() / rect.width() * w / h.max(1.0)).min(1.0);
                let uv = Rect::from_center_size(Pos2::new(0.5, 0.5), Vec2::new(1.0, part));
                let tint = if lit { Color32::WHITE } else { Color32::from_gray(200) };
                p.image(picture.id(), rect, uv, tint);
                return;
            }
            [icon::SUN, icon::SUN_HORIZON, icon::MOON][i.min(2)]
        }
        (Shown::Choice(i), Kind::Choice(names)) if names == DECAY => {
            let part = i as f32 / (names.len() - 1) as f32;
            p.rect_filled(rect, 0.0, k.t.input);
            let from = rect.bottom() - rect.height() * part;
            let fill = Theme::glass(k.t.accent, if lit { 150 } else { 80 });
            p.rect_filled(rect.with_min_y(from.round()), 0.0, fill);
            ""
        }
        (Shown::Choice(0) | Shown::Colour(None), _) => icon::MAP_TRIFOLD,
        (Shown::Choice(_), _) => icon::CIRCLE_HALF,
        (Shown::Switch(true), _) => icon::CHECK,
        _ => "",
    };
    if sign.is_empty() {
        p.rect_stroke(rect, 0.0, Stroke::new(1.0, k.t.border), StrokeKind::Inside);
        return;
    }
    widgets::boxed(p, rect, 0.0, k.t.input, k.t.border);
    let color = if lit { k.t.text } else { k.t.text_dim };
    glyph(p, k, rect.center(), sign, 18.0, color);
}

/// The value at the chosen time, in all scenes and in this one.
fn fields(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    graph: &Graph,
    (kind, sun): (Kind, [f32; 2]),
    at: &At,
    shown: &[Shown; 2],
) {
    let scene = st.project.open_scene_name(&st.doc.scene().name).to_owned();
    let mut places = vec![(Set::Here, scene.as_str())];
    if !st.doc.scene().get(graph.object).is_some_and(is_light) {
        places.insert(0, (Set::Everywhere, "All scenes"));
    }
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), FIELDS), Sense::hover());
    hair_h(ui.painter(), rect.left(), rect.right(), rect.top(), k.t.divider);
    let part = (rect.width() / places.len() as f32).round();
    for (i, (place, name)) in places.into_iter().enumerate() {
        let left = rect.left() + part * i as f32;
        let layer = usize::from(place == Set::Here);
        let (value, set) = ([&at.all, &at.here][layer], at.set[layer]);
        let id = ui.id().with((graph.row, &graph.time, layer));
        let y = rect.center().y;
        elided_text(ui.painter(), Pos2::new(left + 10.0, y), name, k.font(), k.t.text, 66.0);
        let field = Rect::from_min_max(
            Pos2::new(left + 82.0, (y - k.field() / 2.0).round()),
            Pos2::new(left + part - 25.0, (y + k.field() / 2.0).round()),
        );
        let mut new = shown[layer];
        let mut child = ui.new_child(egui::UiBuilder::new().max_rect(field));
        if !set {
            // As it comes from the time in all scenes, or from the scene.
            child.set_opacity(0.6);
        }
        editor(&mut child, k, field, id, kind, &mut new);
        if new != shown[layer] {
            let held = ui.input(|i| i.pointer.any_down());
            let new = write(kind, graph.row, value, new, sun);
            st.doc
                .set_at(&graph.time, graph.object, graph.row, place, Some(new), held);
        }
        if !set {
            continue;
        }
        let button = Rect::from_center_size(Pos2::new(field.right() + 13.0, y), Vec2::splat(18.0));
        if widgets::take_out(ui, k, id.with("take out"), button.center()) {
            st.doc.set_at(&graph.time, graph.object, graph.row, place, None, false);
        }
    }
}

fn editor(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, kind: Kind, shown: &mut Shown) {
    match (shown, kind) {
        (Shown::Number(n), Kind::Number(low, high, places)) => {
            let speed = ((high - low) / 300.0).max(FINE);
            let before = *n;
            widgets::number_to(ui, k, rect, id, n, Marker::None, true, speed, places);
            if *n != before {
                *n = n.clamp(low, high);
            }
        }
        (Shown::Colour(color), Kind::Colour(own)) => {
            let mut field = rect;
            if let Some(start) = own {
                let button = rect.with_min_x(rect.right() - rect.height());
                field.max.x = button.left() - 3.0;
                let resp = ui
                    .interact(button, id.with("own"), Sense::click())
                    .on_hover_text(MAPS_OWN);
                widgets::icon_cell(ui, k, button, &resp, icon::MAP_TRIFOLD, color.is_none());
                let named = color
                    .is_none()
                    .then(|| ui.interact(field, id.with("name"), Sense::click()));
                if resp.clicked() || named.is_some_and(|r| r.clicked()) {
                    *color = if color.is_none() { Some(start) } else { None };
                }
            }
            match color {
                Some(color) => widgets::color_field(ui, k, field, id, color),
                None => widgets::value_box(ui, k, field, MAPS_OWN),
            }
        }
        (Shown::Switch(on), _) => widgets::checkbox(ui, k, rect, id, on, ""),
        (Shown::Choice(chosen), Kind::Choice(names)) => widgets::combo(ui, k, rect, id, chosen, names),
        _ => {}
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::daytimes;
    use crate::scene::{Effect, Scene};

    #[test]
    fn the_scale_ends_on_a_round_number() {
        let of = |values: &[f32], range| scale(values.iter().copied(), range);
        assert_eq!(of(&[0.3, 0.9], (0.0, 4.0)), (0.0, 1.0));
        assert_eq!(of(&[130.0], (0.5, 1000.0)), (0.0, 150.0));
        assert_eq!(of(&[250.0, 340.0], (0.0, 359.0)), (0.0, 359.0));
        assert_eq!(of(&[-12.0, 45.0], (-90.0, 90.0)), (-15.0, 50.0));
        assert_eq!(of(&[0.0], (0.0, 1.0)), (0.0, 1.0));
    }

    /// Every row a mark can stand in has a value the window reads, and
    /// writes back as it was.
    #[test]
    fn every_value_can_be_shown_and_written() {
        let mut scene = Scene::new();
        scene.add("Map", Content::map(Default::default(), MapTime::Evening), None);
        for effect in Effect::all() {
            scene.add(effect.label(), Content::Effect { effect }, None);
        }
        let mist = Effect::Fog {
            color: None,
            height: 1.0,
            start_distance: 0.0,
            visibility: Some(20.0),
            mist: Some(MIST),
        };
        scene.add("Mist", Content::Effect { effect: mist }, None);
        let doc = crate::scene::Document::new(scene);
        let sun = [120.0, 30.0];
        let mut read_ones = 0;
        for object in doc.scene().objects() {
            for row in daytimes::rows_for(object) {
                let value = doc.value_at("Dusk", object.id, row).unwrap().here;
                let kind = kind(object, row);
                let shown = read(kind, row, &value, sun);
                let fits = matches!(
                    (kind, shown),
                    (Kind::Number(..), Shown::Number(_))
                        | (Kind::Colour(_), Shown::Colour(_))
                        | (Kind::Switch, Shown::Switch(_))
                        | (Kind::Choice(_), Shown::Choice(_))
                );
                assert!(fits, "{row} of {}", object.name);
                if kind == Kind::Colour(None) {
                    assert_ne!(shown, Shown::Colour(None), "{row} of {}", object.name);
                }
                let written = write(kind, row, &value, shown, sun);
                assert_eq!(read(kind, row, &written, sun), shown, "{row} of {}", object.name);
                read_ones += 1;
            }
        }
        assert!(read_ones > 30, "{read_ones}");
    }
}
