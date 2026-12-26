// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The day as a bar: its hours, and under them the times of day in their
//! colours. It starts with the first time, so that none is cut in two at
//! midnight.

use egui::{Align2, Color32, Pos2, Rect, Response, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::daytimes::Time;
use crate::state::{Look, State};
use crate::widgets::{elided_text, hair_h, hair_v};

const RULER: f32 = 24.0;
const STRIP: f32 = 23.0;
/// With an outline around what is chosen.
const OUTLINED: f32 = 28.0;
/// The buttons at the sides of the chosen time.
const ARROW: f32 = 18.0;
/// Between the day and the times without hours.
const APART: f32 = 16.0;
/// Beside a name on the strip.
const PAD: f32 = 5.0;
/// As far as the name of the chosen time goes over those beside it.
const LONGEST: f32 = 130.0;

/// Minutes as the clock shows them.
pub fn clock_text(minutes: u32) -> String {
    format!("{}:{:02}", minutes / 60, minutes % 60)
}

/// Where a time stands along the bar, as a part of its width.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Span {
    pub time: usize,
    pub from: f32,
    pub to: f32,
    /// Whether it is after the day, for want of an hour.
    aside: bool,
}

pub struct DayBar<'a> {
    pub times: &'a [Time],
    pub spans: Vec<Span>,
    /// The minutes of a day, if the clock counts them.
    pub length: Option<u32>,
    /// The part of the width that the day takes.
    day: f32,
    strip: f32,
}

/// What of the day is chosen, where the rest is grey.
#[derive(Default)]
pub struct Chosen<'a> {
    pub times: &'a [usize],
    /// Whether it is all day, not the times one by one.
    pub all_day: bool,
}

impl<'a> DayBar<'a> {
    /// The day over `day` of the width, and after it the times that the
    /// clock lacks.
    pub fn new(st: &State, times: &'a [Time], day: f32) -> DayBar<'a> {
        let clock = &st.daytimes.clock;
        DayBar {
            times,
            spans: spans(times, clock.times.len(), clock.length, day),
            length: clock.length,
            day,
            strip: STRIP,
        }
    }

    /// With room for the outline of `show_chosen`.
    pub fn outlined(self) -> DayBar<'a> {
        DayBar {
            strip: OUTLINED,
            ..self
        }
    }

    pub fn place(&self, area: Rect, span: &Span) -> Rect {
        let mut from = area.left();
        if span.aside && self.day > 0.0 {
            // They keep apart from the last hour.
            from += APART * (1.0 - span.from) / (1.0 - self.day);
        }
        let x = |part: f32| (from + area.width() * part).round();
        area.with_min_x(x(span.from)).with_max_x(x(span.to).min(area.right()))
    }

    /// The time at `pos`.
    pub fn at(&self, area: Rect, pos: Pos2) -> Option<usize> {
        let under = |s: &&Span| self.place(area, s).x_range().contains(pos.x);
        self.spans.iter().find(under).map(|s| s.time)
    }

    fn first(&self) -> u32 {
        self.times.iter().find_map(|t| t.start).unwrap_or(0)
    }

    /// How high the bar is: without hours it is the strip alone.
    pub fn height(&self) -> f32 {
        self.strip + if self.length.is_some() { RULER } else { 0.0 }
    }

    /// Draws the bar at the top of `area`, with the line of the time `now`
    /// down through its hours.
    pub fn show(&self, ui: &Ui, k: &Look, st: &State, area: Rect, resp: &Response, now: Option<usize>) {
        let start = now.and_then(|i| self.times.get(i)?.start);
        let (p, strip) = self.ground(ui, k, area, start, &[]);
        let under = resp.hover_pos().and_then(|pos| self.at(area, pos));
        // The chosen one is drawn last: its name goes over those beside it.
        let mut spans: Vec<&Span> = self.spans.iter().collect();
        spans.sort_by_key(|s| Some(s.time) == now);
        for span in spans {
            let on = Some(span.time) == now;
            let time = &self.times[span.time];
            let lit = self.lit(ui, resp, span, on || Some(span.time) == under);
            let color = crate::daytime_menu::tint(st, time).lerp_to_gamma(k.t.well, 0.5 * (1.0 - lit));
            let place = self.place(strip, span).shrink2(Vec2::new(1.0, 3.0));
            let place = if on {
                with_name(&p, k.small(), &time.name, place, strip)
            } else {
                place
            };
            p.rect_filled(place, 2.0, color);
            name(&p, k.small(), &time.name, place, ink(color), on);
        }
        self.about(resp, under);
    }

    /// Draws the bar with only what is chosen in its colours, and with an
    /// outline. Beside a time that is chosen alone are buttons to the one
    /// before and after it: returns the time that one was clicked for.
    pub fn show_chosen(
        &self,
        ui: &Ui,
        k: &Look,
        st: &State,
        area: Rect,
        resp: &Response,
        chosen: &Chosen,
    ) -> Option<usize> {
        let on = |span: &Span| chosen.all_day || chosen.times.contains(&span.time);
        let mut bright = Vec::new();
        for (i, span) in self.spans.iter().enumerate().filter(|(_, s)| !chosen.all_day && on(s)) {
            let next = self.spans.get(i + 1).filter(|s| !s.aside).or(self.spans.first());
            let ends = [Some(span), next.filter(|_| !span.aside)];
            bright.extend(ends.into_iter().flatten().filter_map(|s| self.times[s.time].start));
        }
        let (p, strip) = self.ground(ui, k, area, None, &bright);
        let under = resp.hover_pos().and_then(|pos| self.at(area, pos));
        let alone = !chosen.all_day && chosen.times.len() == 1;
        let bold = k.bold(k.d.small);
        // What the arrows cover beside the chosen one.
        let covered = self.spans.iter().find(|s| alone && on(s)).map(|span| {
            let place = self.place(strip, span).shrink2(Vec2::new(1.0, 3.0));
            let place = with_name(&p, bold.clone(), &self.times[span.time].name, place, strip);
            place.expand2(Vec2::new(ARROW + 3.0, 0.0))
        });
        let mut spans: Vec<&Span> = self.spans.iter().collect();
        spans.sort_by_key(|s| on(s));
        for span in spans {
            let time = &self.times[span.time];
            let mut place = self.place(strip, span).shrink2(Vec2::new(1.0, 3.0));
            let lit = self.lit(ui, resp, span, Some(span.time) == under);
            if !on(span) {
                let grey = k.t.control.lerp_to_gamma(k.t.hover, lit);
                p.rect_filled(place, 2.0, grey);
                let ink = k.t.text_dim.lerp_to_gamma(k.t.text, lit);
                if let Some(covered) = covered.filter(|c| c.intersects(place)) {
                    place = match place.left() < covered.left() {
                        true => place.with_max_x(covered.left()),
                        false => place.with_min_x(covered.right().min(place.right())),
                    };
                }
                name(&p, k.small(), &time.name, place, ink, false);
                continue;
            }
            let color = crate::daytime_menu::tint(st, time);
            if alone {
                place = with_name(&p, bold.clone(), &time.name, place, strip);
            }
            p.rect_filled(place, 2.0, color);
            name(&p, bold.clone(), &time.name, place, ink(color), true);
            // A dark line keeps the outline apart from a blue time.
            let dark = egui::Stroke::new(1.0, k.t.well);
            p.rect_stroke(place, 2.0, dark, egui::StrokeKind::Inside);
            let edge = egui::Stroke::new(2.0, k.t.select);
            p.rect_stroke(place, 2.0, edge, egui::StrokeKind::Outside);
            if alone && self.spans.len() > 1 {
                let to = self.arrows(ui, k, strip, place, (span, ink(color)), resp);
                if to.is_some() {
                    return to;
                }
            }
        }
        self.about(resp, under);
        None
    }

    fn arrows(
        &self,
        ui: &Ui,
        k: &Look,
        strip: Rect,
        place: Rect,
        (span, own): (&Span, Color32),
        resp: &Response,
    ) -> Option<usize> {
        let p = &ui.painter().with_clip_rect(strip.intersect(ui.clip_rect()));
        let count = self.spans.len();
        let at = self.spans.iter().position(|s| s == span)?;
        let left = place
            .with_max_x(place.left() - 3.0)
            .with_min_x(place.left() - 3.0 - ARROW);
        let right = place
            .with_min_x(place.right() + 3.0)
            .with_max_x(place.right() + 3.0 + ARROW);
        let mut to = None;
        for (rect, sign, by) in [(left, icon::CARET_LEFT, count - 1), (right, icon::CARET_RIGHT, 1)] {
            // At an end of the bar there is only room on the time itself.
            let inside = |by: f32| rect.translate(Vec2::new(by, 0.0));
            let rect = match (rect.left() < strip.left(), rect.right() > strip.right()) {
                (true, _) => inside(ARROW + 5.0),
                (_, true) => inside(-ARROW - 5.0),
                _ => rect,
            };
            let button = ui.interact(rect, resp.id.with(sign), egui::Sense::click());
            let lit = ui.ctx().animate_bool_with_time(button.id, button.hovered(), 0.12);
            // Over the time itself it is on that one's colour.
            let ink = if rect.intersects(place) { own } else { k.t.text_bright };
            p.rect_filled(rect, 2.0, ink.gamma_multiply(0.2 * lit));
            crate::widgets::glyph(p, k, rect.center(), sign, 13.0, ink);
            let next = self.spans[(at + by) % count].time;
            if button.clicked() {
                to = Some(next);
            }
            button.on_hover_text(&self.times[next].name);
        }
        to
    }

    fn lit(&self, ui: &Ui, resp: &Response, span: &Span, on: bool) -> f32 {
        let id = resp.id.with(("time of the day bar", span.time));
        ui.ctx().animate_bool_with_time(id, on, 0.12)
    }

    fn about(&self, resp: &Response, under: Option<usize>) {
        if let Some(time) = under.map(|i| &self.times[i]) {
            resp.clone().on_hover_text_at_pointer(match time.start {
                Some(start) => format!("{}  {}", time.name, clock_text(start)),
                None => time.name.clone(),
            });
        }
    }

    /// The hours, and the empty strip under them, which it gives back.
    fn ground(&self, ui: &Ui, k: &Look, area: Rect, now: Option<u32>, bright: &[u32]) -> (egui::Painter, Rect) {
        let area = area.with_max_y(area.top() + self.height());
        let p = ui.painter().with_clip_rect(area.intersect(ui.clip_rect()));
        let (ruler, strip) = area.split_top_bottom_at_y(area.bottom() - self.strip);
        p.rect_filled(ruler, 0.0, k.t.header);
        p.rect_filled(strip, 0.0, k.t.well);
        if let Some(length) = self.length {
            hair_h(&p, area.left(), area.right(), ruler.bottom() - 1.0, k.t.divider);
            let hours = ruler.with_max_x(ruler.left() + ruler.width() * self.day);
            self.hours(&p, k, hours, length, now, bright);
        }
        (p, strip)
    }

    fn hours(&self, p: &egui::Painter, k: &Look, rect: Rect, length: u32, now: Option<u32>, bright: &[u32]) {
        let length = length.max(1);
        let first = self.first();
        let x = |minute: u32| {
            let since = (minute + length - first % length) % length;
            (rect.left() + rect.width() * since as f32 / length as f32).round()
        };
        let tag = now.map(|now| {
            let text = p.layout_no_wrap(clock_text(now), k.small(), Color32::WHITE);
            let size = Vec2::new(text.size().x + 10.0, 15.0);
            let half = size.x / 2.0;
            let middle = (x(now) + 0.5).clamp(rect.left() + half + 1.0, rect.right() - half - 1.0);
            (Rect::from_center_size(Pos2::new(middle, rect.top() + 9.0), size), text)
        });
        // The hours of what is chosen come first where there is no room for
        // all.
        let mut taken: Vec<Rect> = tag.iter().map(|t| t.0.expand(2.0)).collect();
        for minute in bright {
            let text = p.layout_no_wrap(clock_text(*minute), k.small(), k.t.text_bright);
            let left = (x(*minute) + 4.0).min(rect.right() - text.size().x - 2.0);
            let place = Align2::LEFT_CENTER.anchor_size(Pos2::new(left, rect.top() + 9.0), text.size());
            hair_v(p, x(*minute), rect.bottom() - 9.0, rect.bottom() - 1.0, k.t.text_bright);
            if !taken.iter().any(|t| t.intersects(place)) {
                p.galley(place.min, text, k.t.text_bright);
                taken.push(place.expand2(Vec2::new(6.0, 0.0)));
            }
        }
        let hours = length.div_ceil(60);
        let wide = rect.width() / hours as f32;
        let major = [1, 2, 3, 6, 12, 24, 48, 96]
            .into_iter()
            .find(|m| *m as f32 * wide >= 60.0)
            .unwrap_or(hours);
        for hour in 0..hours {
            let whole = hour % major == 0;
            if !whole && wide < 6.0 {
                continue;
            }
            let at = x(hour * 60);
            let (up, color) = if whole { (9.0, k.t.text_dim) } else { (4.0, k.t.hover) };
            hair_v(p, at, rect.bottom() - up, rect.bottom() - 1.0, color);
            if !whole {
                continue;
            }
            let text = p.layout_no_wrap(clock_text(hour * 60), k.small(), k.t.text_dim);
            let place = Align2::LEFT_CENTER.anchor_size(Pos2::new(at + 4.0, rect.top() + 9.0), text.size());
            let covered = taken.iter().any(|t| t.intersects(place));
            if !covered && place.right() < rect.right() {
                p.galley(place.min, text, k.t.text_dim);
            }
        }
        if let (Some(now), Some((tag, text))) = (now, tag) {
            hair_v(p, x(now), rect.top() + 4.0, rect.bottom(), k.t.select);
            p.rect_filled(tag, 3.0, k.t.select);
            p.galley(tag.center() - text.size() / 2.0, text, Color32::WHITE);
        }
    }
}

/// A block made wide enough for the name of its time.
fn with_name(p: &egui::Painter, font: egui::FontId, name: &str, place: Rect, strip: Rect) -> Rect {
    let text = p.layout_no_wrap(name.to_owned(), font, Color32::WHITE);
    let wide = (text.size().x + 2.0 * PAD).min(LONGEST);
    if wide <= place.width() {
        return place;
    }
    let last = (strip.right() - wide - 1.0).max(strip.left() + 1.0);
    let left = (place.center().x - wide / 2.0).clamp(strip.left() + 1.0, last).round();
    place.with_min_x(left).with_max_x(left + wide)
}

/// The name of a time on its block. One that does not fit is left out, or
/// cut short if it has to be there.
fn name(p: &egui::Painter, font: egui::FontId, name: &str, place: Rect, ink: Color32, cut: bool) {
    let text = p.layout_no_wrap(name.to_owned(), font.clone(), ink);
    let pad = ((place.width() - text.size().x) / 2.0).min(PAD);
    if pad >= 2.0 {
        let at = Pos2::new(place.left() + pad, place.center().y - text.size().y / 2.0);
        p.galley(at, text, ink);
    } else if cut {
        let at = Pos2::new(place.left() + PAD, place.center().y);
        elided_text(p, at, name, font, ink, place.width() - 2.0 * PAD);
    }
}

/// Black or white, whichever reads better on `color`.
pub fn ink(color: Color32) -> Color32 {
    let [r, g, b, _] = color.to_array().map(f32::from);
    match 0.3 * r + 0.59 * g + 0.11 * b > 140.0 {
        true => Color32::from_gray(0x15),
        false => Color32::from_gray(0xf2),
    }
}

fn spans(times: &[Time], clock: usize, length: Option<u32>, day: f32) -> Vec<Span> {
    let starts: Vec<(usize, f32)> = match length {
        Some(length) => {
            let hours: Vec<(usize, u32)> = times
                .iter()
                .enumerate()
                .filter_map(|(i, t)| Some((i, t.start?)))
                .collect();
            let first = hours.first().map_or(0, |h| h.1);
            let length = length.max(1);
            // One after midnight still belongs to the day before.
            let part = |start: u32| ((start + length - first) % length) as f32 / length as f32;
            hours.into_iter().map(|(i, start)| (i, part(start))).collect()
        }
        None => (0..clock).map(|i| (i, i as f32 / clock as f32)).collect(),
    };
    let mut spans: Vec<Span> = starts
        .iter()
        .enumerate()
        .map(|(i, &(time, from))| Span {
            time,
            from: from * day,
            to: starts.get(i + 1).map_or(1.0, |next| next.1) * day,
            aside: false,
        })
        .collect();
    if day >= 1.0 {
        return spans;
    }
    let aside: Vec<usize> = (0..times.len()).filter(|i| !starts.iter().any(|s| s.0 == *i)).collect();
    let wide = (1.0 - day) / aside.len().max(1) as f32;
    spans.extend(aside.into_iter().enumerate().map(|(i, time)| Span {
        time,
        from: day + wide * i as f32,
        to: day + wide * (i + 1) as f32,
        aside: true,
    }));
    spans
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::MapTime;

    fn time(name: &str, start: Option<u32>) -> Time {
        Time {
            name: name.to_owned(),
            category: Default::default(),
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
            spans.iter().map(|s| (s.time, s.from, s.to, s.aside)).collect()
        };
        // The day starts with the first of them.
        assert_eq!(
            at(2, Some(1440), 0.5),
            [
                (0, 0.0, 0.25, false),
                (1, 0.25, 0.5, false),
                (2, 0.5, 0.75, true),
                (3, 0.75, 1.0, true),
            ]
        );
        assert_eq!(at(2, Some(1440), 1.0).len(), 2);
        let late = [time("Work", Some(360)), time("Late", Some(0))];
        let late = spans(&late, 2, Some(1440), 1.0);
        assert_eq!((late[1].from, late[1].to), (0.75, 1.0));
        // A clock without hours gives each of its times the same room.
        assert_eq!(
            at(2, None, 0.5)[..3],
            [(0, 0.0, 0.25, false), (1, 0.25, 0.5, false), (2, 0.5, 0.75, true)]
        );
        assert_eq!(at(0, None, 0.0)[1], (1, 0.25, 0.5, true));
        assert_eq!(clock_text(1085), "18:05");
        assert_eq!(ink(Color32::from_rgb(0xcc, 0x9e, 0xb3)), Color32::from_gray(0x15));
        assert_eq!(ink(Color32::from_rgb(0x9e, 0x1a, 0x1f)), Color32::from_gray(0xf2));
    }
}
