// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The day as a bar: its hours, and under them the times of day in their
//! colours. It starts with the first time, so that none is cut in two at
//! midnight.

use egui::{Align2, Color32, Pos2, Rect, Response, Ui, Vec2};

use crate::daytimes::Time;
use crate::state::{Look, State};
use crate::widgets::{hair_h, hair_v};

const RULER: f32 = 24.0;
const STRIP: f32 = 14.0;
pub const HEIGHT: f32 = RULER + STRIP;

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
    /// Whether the one before it goes over into it.
    pub joined: bool,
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
        let x = |part: f32| (area.left() + area.width() * part).round();
        area.with_min_x(x(span.from)).with_max_x(x(span.to))
    }

    /// The time at `pos`.
    pub fn at(&self, area: Rect, pos: Pos2) -> Option<usize> {
        let under = |s: &&Span| self.place(area, s).x_range().contains(pos.x);
        self.spans.iter().find(under).map(|s| s.time)
    }

    fn first(&self) -> u32 {
        self.times.iter().find_map(|t| t.start).unwrap_or(0)
    }

    /// Draws the hours and the strip in the first `HEIGHT` of `area`, with
    /// the line of the time `now` down to its end.
    pub fn show(&self, ui: &Ui, k: &Look, st: &State, area: Rect, resp: &Response, now: Option<usize>) {
        let Some(length) = self.length else { return };
        let p = ui.painter().with_clip_rect(area);
        let ruler = area.with_max_y(area.top() + RULER);
        let strip = Rect::from_min_size(ruler.left_bottom(), Vec2::new(area.width(), STRIP));
        p.rect_filled(ruler, 0.0, k.t.header);
        p.rect_filled(strip, 0.0, k.t.well);
        hair_h(&p, area.left(), area.right(), ruler.bottom() - 1.0, k.t.divider);
        let hours = ruler.with_max_x(ruler.left() + ruler.width() * self.day);
        let start = now.and_then(|i| self.times.get(i)?.start);
        self.hours(&p, k, hours, length, start, strip.bottom());

        let under = resp.hover_pos().and_then(|pos| self.at(area, pos));
        for (i, span) in self.spans.iter().enumerate() {
            let lit = Some(span.time) == now || Some(span.time) == under;
            let lit = ui
                .ctx()
                .animate_bool_with_time(resp.id.with(("time of the day bar", i)), lit, 0.12);
            let color = crate::daytime_menu::tint(st, &self.times[span.time]);
            let place = self.place(strip, span).shrink2(Vec2::new(1.0, 4.0));
            p.rect_filled(place, 2.0, color.lerp_to_gamma(k.t.well, 0.5 * (1.0 - lit)));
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
        let major = [1, 2, 3, 6, 12, 24]
            .into_iter()
            .find(|m| hours <= m * 4)
            .unwrap_or(hours);
        for hour in 0..hours {
            let whole = hour % major == 0;
            if !whole && hours > 48 {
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

fn spans(times: &[Time], clock: usize, length: Option<u32>, day: f32) -> Vec<Span> {
    let starts: Vec<(usize, f32)> = match length {
        Some(length) => {
            let hours: Vec<(usize, u32)> = times
                .iter()
                .enumerate()
                .filter_map(|(i, t)| Some((i, t.start?)))
                .collect();
            let first = hours.first().map_or(0, |h| h.1);
            let part = |start: u32| start.saturating_sub(first) as f32 / length.max(1) as f32;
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
            joined: i > 0,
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
        joined: false,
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
        // The day starts with the first of them.
        assert_eq!(
            at(2, Some(1440), 0.5),
            [
                (0, 0.0, 0.25, false),
                (1, 0.25, 0.5, true),
                (2, 0.5, 0.75, false),
                (3, 0.75, 1.0, false),
            ]
        );
        assert_eq!(at(2, Some(1440), 1.0).len(), 2);
        // A clock without hours gives each of its times the same room.
        assert_eq!(
            at(2, None, 0.5)[..3],
            [(0, 0.0, 0.25, false), (1, 0.25, 0.5, true), (2, 0.5, 0.75, false)]
        );
        assert_eq!(at(0, None, 0.0)[1], (1, 0.25, 0.5, false));
        assert_eq!(clock_text(1085), "18:05");
    }
}
