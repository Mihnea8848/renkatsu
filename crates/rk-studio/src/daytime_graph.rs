// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! One value of the scene at every time of day, along the hours: the window
//! a mark in Properties opens. Numbers are a line, all else blocks.

use egui::{Align2, Color32, Pos2, Rect, Response, Sense, Stroke, Ui, Vec2};
use egui_phosphor::regular as icon;
use toml::Value;

use crate::daytime_menu::{clock_text, light_colour, ruler, RULER};
use crate::daytimes::{short, At, Set, Time, NONE};
use crate::map_menu::own_sun;
use crate::properties::FINE;
use crate::scene::{Content, MapTime, Object, ObjectId, FILTERS};
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, elided_text, glyph, hair_h, hair_v, Marker};

const WIDTH: f32 = 340.0;
const TITLE: f32 = 28.0;
const AREA: f32 = 112.0;
const FIELD_ROW: f32 = 28.0;
/// How wide a time without hours is, after the day.
const ASIDE: f32 = 54.0;
/// How many of those the window grows for. More of them share the room.
const ASIDES: usize = 3;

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

/// Where a time stands along the window, as a part of its width.
#[derive(Debug, Clone, Copy, PartialEq)]
struct Span {
    time: usize,
    from: f32,
    to: f32,
    /// Whether the one before it goes over into it.
    joined: bool,
}

/// The times along the hours, then those without any; `day` is the part of
/// the width that the hours take.
fn spans(times: &[Time], clock: usize, length: Option<u32>, day: f32) -> Vec<Span> {
    let mut all = Vec::new();
    let starts: Vec<(usize, f32)> = match length {
        Some(length) => {
            let at = |t: &Time| Some(t.start? as f32 / length.max(1) as f32);
            times
                .iter()
                .enumerate()
                .filter_map(|(i, t)| Some((i, at(t)?)))
                .collect()
        }
        None => (0..clock).map(|i| (i, i as f32 / clock as f32)).collect(),
    };
    if let (Some(first), Some(last)) = (starts.first(), starts.last()) {
        // The last one goes on past midnight.
        if first.1 > 0.0 {
            all.push((last.0, 0.0, first.1));
        }
    }
    for (i, &(time, from)) in starts.iter().enumerate() {
        all.push((time, from, starts.get(i + 1).map_or(1.0, |next| next.1)));
    }
    let mut spans: Vec<Span> = all
        .into_iter()
        .enumerate()
        .map(|(i, (time, from, to))| Span {
            time,
            from: from * day,
            to: to * day,
            joined: i > 0,
        })
        .collect();
    let aside: Vec<usize> = (0..times.len()).filter(|i| !starts.iter().any(|s| s.0 == *i)).collect();
    let wide = (1.0 - day) / aside.len().max(1) as f32;
    spans.extend(aside.into_iter().enumerate().map(|(i, time)| Span {
        time,
        from: day + wide * i as f32,
        to: day + wide * (i + 1) as f32,
        joined: false,
    }));
    spans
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
    let Some(time) = st.doc.daytime().map(str::to_owned) else {
        return;
    };
    if st
        .daytime_graph
        .take()
        .is_some_and(|g| g.object == object && g.row == row)
    {
        return;
    }
    let wide = width(st, &st.daytimes.times(&st.doc));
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

fn width(st: &State, times: &[Time]) -> f32 {
    if st.daytimes.clock.times.is_empty() {
        return WIDTH;
    }
    WIDTH + ASIDE * (times.len() - st.daytimes.clock.times.len()).min(ASIDES) as f32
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
    let wide = width(st, times);
    ui.set_width(wide);
    let open = title(ui, k, graph, &object.name, &times[now]);
    let kind = kind(&object, row);
    let sun = own_sun(st);
    let shown: Vec<[Shown; 2]> = values
        .iter()
        .map(|at| [&at.all, &at.here].map(|v| read(kind, row, v, sun)))
        .collect();
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(wide, RULER + AREA), Sense::click());
    let clock = &st.daytimes.clock;
    let day = match (clock.times.is_empty(), times.len() - clock.times.len()) {
        (true, _) => 0.0,
        (_, 0) => 1.0,
        (_, n) => 1.0 - ASIDE * n.min(ASIDES) as f32 / wide,
    };
    let spans = spans(times, clock.times.len(), clock.length, day);
    let hours = Hours {
        length: clock.length,
        day,
        spans: &spans,
        now,
    };
    if let Some(time) = hours.show(ui, k, rect, &resp, times) {
        graph.time = times[time].name.clone();
    }
    let plot = rect.with_min_y(rect.top() + RULER);
    match kind {
        Kind::Number(low, high, places) => line(ui, k, plot, &hours, &shown, (low, high), places),
        _ => {
            // A light is one scene's: there is nothing to compare it with.
            let own = values.iter().any(|at| at.set[1]) && !is_light(&object);
            blocks(ui, k, plot, &hours, &shown, (&values, own), kind);
        }
    }
    fields(ui, k, st, graph, (kind, sun), &values[now], &shown[now]);
    open
}

fn title(ui: &mut Ui, k: &Look, graph: &mut Graph, object: &str, time: &Time) -> bool {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), TITLE), Sense::drag());
    graph.at += resp.drag_delta();
    let p = ui.painter();
    p.rect_filled(rect, 0.0, k.t.header);
    hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.divider);
    let y = rect.center().y;
    let end = widgets::label(p, k, Pos2::new(rect.left() + 10.0, y), graph.row, k.t.text_bright);
    let button = Rect::from_center_size(Pos2::new(rect.right() - 15.0, y), Vec2::splat(20.0));
    let at = Pos2::new(button.left() - 6.0, y);
    let time = p.text(at, Align2::RIGHT_CENTER, &time.name, k.font(), k.t.text_dim);
    let room = time.left() - end - 20.0;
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

/// The hours over the values, and where each time stands under them.
struct Hours<'a> {
    length: Option<u32>,
    day: f32,
    spans: &'a [Span],
    now: usize,
}

impl Hours<'_> {
    fn rect(&self, area: Rect, span: &Span) -> Rect {
        let x = |part: f32| (area.left() + area.width() * part).round();
        area.with_min_x(x(span.from)).with_max_x(x(span.to))
    }

    /// Returns the time that was clicked.
    fn show(&self, ui: &Ui, k: &Look, rect: Rect, resp: &Response, times: &[Time]) -> Option<usize> {
        let (head, plot) = rect.split_top_bottom_at_y(rect.top() + RULER);
        let p = ui.painter().with_clip_rect(rect);
        p.rect_filled(head, 0.0, k.t.header);
        p.rect_filled(plot, 0.0, k.t.well);
        let mut clicked = None;
        for (i, span) in self.spans.iter().enumerate() {
            let place = self.rect(plot, span);
            let on = ui
                .ctx()
                .animate_bool_with_time(resp.id.with(i), span.time == self.now, 0.12);
            p.rect_filled(place, 0.0, Theme::glass(k.t.select, (28.0 * on) as u8));
            let time = &times[span.time];
            if self.length.is_none() || time.start.is_none() {
                let color = if span.time == self.now {
                    k.t.text_bright
                } else {
                    k.t.text_dim
                };
                let at = Pos2::new(place.left() + 5.0, head.top() + 9.0);
                elided_text(&p, at, &time.name, k.small(), color, place.width() - 10.0);
                if i > 0 {
                    hair_v(&p, place.left(), head.top(), plot.bottom(), k.t.divider);
                }
            }
            let under = |pos: Pos2| place.x_range().contains(pos.x);
            if resp.clicked() && resp.interact_pointer_pos().is_some_and(under) {
                clicked = Some(span.time);
            }
            if resp.hover_pos().is_some_and(under) {
                resp.clone().on_hover_text_at_pointer(match time.start {
                    Some(start) => format!("{}  {}", time.name, clock_text(start)),
                    None => time.name.clone(),
                });
            }
        }
        if let Some(length) = self.length.filter(|_| self.day > 0.0) {
            let hours = head.with_max_x(head.left() + head.width() * self.day);
            ruler(&p, k, hours, length, times[self.now].start, plot.bottom());
        }
        hair_h(&p, rect.left(), rect.right(), head.bottom() - 1.0, k.t.divider);
        hair_h(&p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.divider);
        clicked
    }
}

/// A number as a line over the day. Where the scene has its own, the value
/// of all scenes is dashed.
fn line(ui: &Ui, k: &Look, plot: Rect, hours: &Hours, shown: &[[Shown; 2]], range: (f32, f32), places: usize) {
    let p = ui.painter().with_clip_rect(plot);
    let value = |time: usize, layer: usize| match shown[time][layer] {
        Shown::Number(n) => n,
        _ => 0.0,
    };
    let all = (0..shown.len()).flat_map(|t| [value(t, 0), value(t, 1)]);
    let (low, high) = scale(all, range);
    let inner = plot.shrink2(Vec2::new(0.0, 14.0));
    let y = |v: f32| (inner.bottom() - inner.height() * ((v - low) / (high - low)).clamp(0.0, 1.0)).round();
    for part in [0.0, 0.5, 1.0] {
        hair_h(&p, plot.left(), plot.right(), y(low + (high - low) * part), k.t.line);
    }
    let mut paths: Vec<Vec<Pos2>> = Vec::new();
    for span in hours.spans {
        let place = hours.rect(plot, span);
        let ends = |v: f32| [Pos2::new(place.left(), y(v)), Pos2::new(place.right(), y(v))];
        let [all, here] = [0, 1].map(|layer| value(span.time, layer));
        if all != here {
            p.extend(egui::Shape::dashed_line(
                &ends(all),
                Stroke::new(1.0, k.t.text_dim),
                3.0,
                3.0,
            ));
        }
        match paths.last_mut().filter(|_| span.joined) {
            Some(path) => path.extend(ends(here)),
            None => paths.push(ends(here).to_vec()),
        }
    }
    for path in paths {
        p.add(egui::Shape::line(path, Stroke::new(1.5, k.t.accent)));
    }
    for span in hours.spans {
        let place = hours.rect(plot, span);
        let n = value(span.time, 1);
        let color = if span.time == hours.now {
            k.t.text_bright
        } else {
            k.t.text_dim
        };
        let places = if n.abs() < 100.0 { places } else { 0 };
        let text = p.layout_no_wrap(format!("{n:.places$}"), k.small(), color);
        if text.size().x + 6.0 > place.width() {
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

/// Colours, switches and names as blocks along the hours: over them those of
/// all scenes, if this one has its `own`.
fn blocks(
    ui: &Ui,
    k: &Look,
    plot: Rect,
    hours: &Hours,
    shown: &[[Shown; 2]],
    (values, own): (&[At], bool),
    kind: Kind,
) {
    let p = ui.painter().with_clip_rect(plot);
    let inner = plot.shrink2(Vec2::new(0.0, 12.0));
    let (all, here) = inner.split_top_bottom_at_y(inner.top() + if own { 24.0 } else { 0.0 });
    let here = if own { here.with_min_y(here.top() + 6.0) } else { here };
    for (layer, band) in [(0, all), (1, here)] {
        if band.height() < 1.0 {
            continue;
        }
        for span in hours.spans {
            let place = hours.rect(band, span).shrink2(Vec2::new(1.0, 0.0));
            let shown = shown[span.time][layer];
            let mut fill = block_colour(k, shown, kind);
            // Of no effect here.
            if layer == 0 && values[span.time].set[1] {
                fill = fill.gamma_multiply(0.35);
            }
            p.rect_filled(place, 2.0, fill);
            let text = match (shown, kind) {
                (Shown::Colour(None), _) => MAPS_OWN,
                (Shown::Switch(on), _) => ["Off", "On"][usize::from(on)],
                (Shown::Choice(i), Kind::Choice(names)) => names.get(i).copied().unwrap_or_default(),
                _ => continue,
            };
            let bright = span.time == hours.now && layer == 1;
            let color = if bright { k.t.text_bright } else { k.t.text };
            let at = Pos2::new(place.left() + 5.0, place.center().y);
            if place.width() > 24.0 {
                elided_text(&p, at, text, k.small(), color, place.width() - 8.0);
            }
        }
    }
}

fn block_colour(k: &Look, shown: Shown, kind: Kind) -> Color32 {
    match (shown, kind) {
        (Shown::Colour(Some(color)), _) => {
            let [r, g, b] = widgets::to_bytes(color);
            Color32::from_rgb(r, g, b)
        }
        (Shown::Switch(true), _) => k.t.accent.lerp_to_gamma(k.t.well, 0.45),
        (Shown::Choice(i), Kind::Choice(names)) if names == LIGHTS => {
            light_colour(MapTime::ALL[i]).lerp_to_gamma(k.t.well, 0.5)
        }
        _ => k.t.control,
    }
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
    let side = matches!(kind, Kind::Number(..) | Kind::Switch) && places.len() > 1;
    let rows = if side { 1 } else { places.len() };
    let size = Vec2::new(ui.available_width(), FIELD_ROW * rows as f32 + 8.0);
    let (rect, _) = ui.allocate_exact_size(size, Sense::hover());
    for (i, (place, name)) in places.into_iter().enumerate() {
        let i = i as f32;
        let half = (rect.width() / 2.0).round();
        let line = match side {
            true => Rect::from_min_size(rect.min + Vec2::new(half * i, 4.0), Vec2::new(half, FIELD_ROW)),
            false => {
                let min = rect.min + Vec2::new(0.0, 4.0 + FIELD_ROW * i);
                Rect::from_min_size(min, Vec2::new(rect.width(), FIELD_ROW))
            }
        };
        let layer = usize::from(place == Set::Here);
        let (value, set) = ([&at.all, &at.here][layer], at.set[layer]);
        let id = ui.id().with((graph.row, &graph.time, layer));
        let y = line.center().y;
        let from = line.left() + if side { 84.0 } else { 110.0 };
        let name_at = Pos2::new(line.left() + 10.0, y);
        let room = from - line.left() - 14.0;
        elided_text(ui.painter(), name_at, name, k.font(), k.t.text, room);
        let field = Rect::from_min_max(
            Pos2::new(from, (y - k.field() / 2.0).round()),
            Pos2::new(line.right() - 28.0, (y + k.field() / 2.0).round()),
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
            let mut swatch = rect;
            if let Some(start) = own {
                let choice = match color {
                    Some(_) => rect.with_max_x((rect.left() + rect.width() * 0.5).round()),
                    None => rect,
                };
                let mut chosen = usize::from(color.is_some());
                widgets::combo(ui, k, choice, id.with("own"), &mut chosen, &[MAPS_OWN, "Own"]);
                *color = (chosen == 1).then(|| color.unwrap_or(start));
                swatch = rect.with_min_x(choice.right() + 4.0);
            }
            if let Some(color) = color.as_mut().filter(|_| swatch.width() > 40.0) {
                widgets::color_field(ui, k, swatch, id, color);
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

    fn time(name: &str, start: Option<u32>) -> Time {
        Time {
            name: name.to_owned(),
            start,
            light: MapTime::Day,
            own: false,
        }
    }

    #[test]
    fn times_stand_along_the_hours_and_the_rest_after_them() {
        let times = [
            time("Work", Some(360)),
            time("Night", Some(1080)),
            time("Storm", None),
            time("Snow", None),
        ];
        let at = |clock, length, day| -> Vec<_> {
            let spans = spans(&times, clock, length, day);
            spans.iter().map(|s| (s.time, s.from, s.to, s.joined)).collect()
        };
        assert_eq!(
            at(2, Some(1440), 0.5),
            [
                (1, 0.0, 0.125, false),
                (0, 0.125, 0.375, true),
                (1, 0.375, 0.5, true),
                (2, 0.5, 0.75, false),
                (3, 0.75, 1.0, false),
            ]
        );
        // A clock without hours gives each of its times the same room.
        assert_eq!(
            at(2, None, 0.5)[..3],
            [(0, 0.0, 0.25, false), (1, 0.25, 0.5, true), (2, 0.5, 0.75, false)]
        );
        assert_eq!(at(0, None, 0.0)[1], (1, 0.25, 0.5, false));
    }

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
