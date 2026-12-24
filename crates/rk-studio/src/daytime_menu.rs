// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The time of day in the row over the viewport, and its menu: the hours
//! of the story's clock with its periods, and the times one under the
//! other.

use egui::{Align2, Color32, Painter, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::daytimes::{self, Time};
use crate::scene::MapTime;
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{glyph, hair_h, hair_v, label};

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
    let times = st.daytimes.times(st.doc.scene());
    if times.is_empty() {
        return;
    }
    crate::bar::between(ui, k);
    let chosen = st.daytimes.chosen.clone();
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
    if resp.clicked() {
        st.daytimes.due = true;
    }
    egui::Popup::menu(&resp)
        .frame(egui::Frame::menu(ui.style()).inner_margin(egui::Margin::ZERO))
        .show(|ui| menu(ui, k, st, &times));
}

/// What the scene is without a time.
const DEFAULT: &str = "Default";

/// Minutes as the clock shows them.
pub fn clock_text(minutes: u32) -> String {
    format!("{}:{:02}", minutes / 60, minutes % 60)
}

fn menu(ui: &mut Ui, k: &Look, st: &mut State, times: &[Time]) {
    ui.set_width(WIDTH);
    ui.spacing_mut().item_spacing.y = 0.0;
    let chosen = st.daytimes.chosen.clone();
    let mut next = None;
    if let Some(length) = st.daytimes.clock.length {
        let (rect, resp) = ui.allocate_exact_size(Vec2::new(WIDTH, RULER + BAND), Sense::click());
        let (hours, band) = rect.split_top_bottom_at_y(rect.top() + RULER);
        let at = |pos: Pos2| ((pos.x - rect.left()) / rect.width() * length as f32) as u32;
        let under = resp.hover_pos().and_then(|pos| period(times, at(pos)));
        periods(ui, k, st, band, times, length, under);
        let now = times.iter().find(|t| Some(&t.name) == chosen.as_ref());
        ruler(
            ui.painter(),
            k,
            hours,
            length,
            now.and_then(|t| t.start),
            hours.bottom(),
        );
        if resp.clicked() {
            next = under.map(|t| Some(t.name.clone()));
        }
    }
    ui.add_space(5.0);
    if row(ui, k, st, None, chosen.is_none()) {
        next = Some(None);
    }
    for time in times {
        if row(ui, k, st, Some(time), chosen.as_ref() == Some(&time.name)) {
            next = Some(Some(time.name.clone()));
        }
    }
    ui.add_space(5.0);
    if let Some(next) = next {
        daytimes::choose(st, next);
        ui.close();
    }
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
fn periods(ui: &Ui, k: &Look, st: &State, band: Rect, times: &[Time], length: u32, under: Option<&Time>) {
    let p = ui.painter().with_clip_rect(band);
    p.rect_filled(band, 0.0, k.t.well);
    let x = |minute: u32| (band.left() + band.width() * minute as f32 / length.max(1) as f32).round();
    let starts: Vec<(&Time, u32)> = times.iter().filter_map(|t| Some((t, t.start?))).collect();
    for (i, &(time, start)) in starts.iter().enumerate() {
        let end = starts.get(i + 1).map_or(length, |next| next.1);
        let on = st.daytimes.chosen.as_ref() == Some(&time.name);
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

/// The colour a time is known by: its fog's, else its light's.
fn tint(st: &State, time: &Time) -> Color32 {
    let layers = daytimes::layers(&st.daytimes.all, st.doc.scene(), &time.name);
    if let Some([r, g, b]) = layers.iter().rev().find_map(|c| c.fog_colour()) {
        return Color32::from_rgb(r, g, b);
    }
    match layers.iter().rev().find_map(|c| c.map_time()).unwrap_or(time.light) {
        MapTime::Day => Color32::from_rgb(0x5f, 0xa8, 0xe0),
        MapTime::Evening => Color32::from_rgb(0xe8, 0xa0, 0x7c),
        MapTime::Night => Color32::from_rgb(0x5a, 0x66, 0xb4),
    }
}

/// One time, or the scene without any. Returns whether it was chosen.
fn row(ui: &mut Ui, k: &Look, st: &mut State, time: Option<&Time>, on: bool) -> bool {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(WIDTH, ROW), Sense::click());
    let rect = rect.shrink2(Vec2::new(5.0, 0.0));
    let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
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
    let picture = Rect::from_min_size(Pos2::new(rect.left() + 26.0, y - 10.0), Vec2::new(36.0, 20.0));
    let name = time.map_or(DEFAULT, |t| &t.name);
    match st
        .daytimes
        .picture(ui.ctx(), &st.project, time.map(|t| t.name.as_str()))
    {
        Some(texture) => {
            let uv = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0));
            p.image(texture.id(), picture, uv, Color32::WHITE);
        }
        None => {
            p.rect_filled(picture, 0.0, k.t.input);
            let color = time.map_or(k.t.border, |t| Theme::glass(tint(st, t), 200));
            glyph(p, k, picture.center(), SIGN, 13.0, color);
        }
    }
    let color = if on || resp.hovered() {
        k.t.text_bright
    } else {
        k.t.text
    };
    let end = label(p, k, Pos2::new(picture.right() + 9.0, y), name, color);
    let Some(time) = time else { return resp.clicked() };
    if time.own {
        glyph(p, k, Pos2::new(end + 14.0, y), OWN, 13.0, k.t.text_dim);
    }
    if let Some(start) = time.start {
        let at = Pos2::new(rect.right() - 8.0, y);
        p.text(at, Align2::RIGHT_CENTER, clock_text(start), k.font(), k.t.text_dim);
    }
    resp.clicked()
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
