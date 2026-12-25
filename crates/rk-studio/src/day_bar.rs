// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The day as a bar: its hours, and under them the times of day in their
//! colours. It starts with the first time, so that none is cut in two at
//! midnight.

use egui::{Align2, Color32, Pos2, Rect, Response, Ui, Vec2};

use crate::daytimes::Time;
use crate::state::{Look, State};
use crate::widgets::{elided_text, hair_h, hair_v};

const RULER: f32 = 24.0;
const STRIP: f32 = 23.0;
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
        STRIP + if self.length.is_some() { RULER } else { 0.0 }
    }

    /// Draws the bar at the top of `area`, with the line of the time `now`
    /// down through its hours.
    pub fn show(&self, ui: &Ui, k: &Look, st: &State, area: Rect, resp: &Response, now: Option<usize>) {
        let area = area.with_max_y(area.top() + self.height());
        let p = ui.painter().with_clip_rect(area.intersect(ui.clip_rect()));
        let (ruler, strip) = area.split_top_bottom_at_y(area.bottom() - STRIP);
        p.rect_filled(ruler, 0.0, k.t.header);
        p.rect_filled(strip, 0.0, k.t.well);
        if let Some(length) = self.length {
            hair_h(&p, area.left(), area.right(), ruler.bottom() - 1.0, k.t.divider);
            let hours = ruler.with_max_x(ruler.left() + ruler.width() * self.day);
            let start = now.and_then(|i| self.times.get(i)?.start);
            self.hours(&p, k, hours, length, start, ruler.bottom());
        }

        let under = resp.hover_pos().and_then(|pos| self.at(area, pos));
        // The chosen one is drawn last: its name goes over those beside it.
        let mut spans: Vec<&Span> = self.spans.iter().collect();
        spans.sort_by_key(|s| Some(s.time) == now);
        for span in spans {
            let on = Some(span.time) == now;
            let time = &self.times[span.time];
            let id = resp.id.with(("time of the day bar", span.time));
            let lit = on || Some(span.time) == under;
            let lit = ui.ctx().animate_bool_with_time(id, lit, 0.12);
            let color = crate::daytime_menu::tint(st, time).lerp_to_gamma(k.t.well, 0.5 * (1.0 - lit));
            let mut place = self.place(strip, span).shrink2(Vec2::new(1.0, 3.0));
            let ink = ink(color);
            let text = p.layout_no_wrap(time.name.clone(), k.small(), ink);
            let wide = (text.size().x + 2.0 * PAD).min(LONGEST);
            if on && wide > place.width() {
                let last = (strip.right() - wide - 1.0).max(strip.left() + 1.0);
                let left = (place.center().x - wide / 2.0).clamp(strip.left() + 1.0, last);
                place = place.with_min_x(left.round()).with_max_x(left.round() + wide);
            }
            p.rect_filled(place, 2.0, color);
            let pad = ((place.width() - text.size().x) / 2.0).min(PAD);
            if pad >= 2.0 {
                let at = Pos2::new(place.left() + pad, place.center().y - text.size().y / 2.0);
                p.galley(at, text, ink);
            } else if on {
                let at = Pos2::new(place.left() + PAD, place.center().y);
                elided_text(&p, at, &time.name, k.small(), ink, place.width() - 2.0 * PAD);
            }
        }
        if let Some(time) = under.map(|i| &self.times[i]) {
            resp.clone().on_hover_text_at_pointer(match time.start {
                Some(start) => format!("{}  {}", time.name, clock_text(start)),
                None => time.name.clone(),
            });
        }
    }

    fn hours(&self, p: &egui::Painter, k: &Look, rect: Rect, length: u32, now: Option<u32>, bottom: f32) {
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
            let covered = tag.as_ref().is_some_and(|(tag, _)| tag.expand(2.0).intersects(place));
            if !covered && place.right() < rect.right() {
                p.galley(place.min, text, k.t.text_dim);
            }
        }
        if let (Some(now), Some((tag, text))) = (now, tag) {
            hair_v(p, x(now), rect.top() + 4.0, bottom, k.t.select);
            p.rect_filled(tag, 3.0, k.t.select);
            p.galley(tag.center() - text.size() / 2.0, text, Color32::WHITE);
        }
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
