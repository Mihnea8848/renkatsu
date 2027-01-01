// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Renkatsu News while the installation runs: the posts this version
//! ships, on cards that move on by themselves and are read under the mouse.

use crate::look::*;
use crate::motion::{Age, OUT};
use egui::{pos2, vec2, Align2, Color32, Id, Rect, Sense, Stroke, StrokeKind, TextureHandle, Ui};
use egui_phosphor::regular as icon;
use rk_packages::news;

mod pictures {
    include!(concat!(env!("OUT_DIR"), "/pictures.rs"));
}

/// How long a card stays in front, in seconds.
const STAY: f64 = 6.0;
const CARD: egui::Vec2 = vec2(290.0, 190.0);
const STEP: f32 = 300.0;

struct Card {
    title: String,
    date: String,
    /// The post in simple Markdown, without its pictures.
    body: String,
    picture: Option<TextureHandle>,
}

pub struct News {
    cards: Vec<Card>,
    at: usize,
    /// The card before, and when the change was.
    from: f32,
    since: f64,
    pub reading: bool,
}

fn long_date(date: &str) -> String {
    const MONTHS: [&str; 12] = [
        "January",
        "February",
        "March",
        "April",
        "May",
        "June",
        "July",
        "August",
        "September",
        "October",
        "November",
        "December",
    ];
    let mut parts = date.split('-').map(|p| p.parse::<usize>().unwrap_or(0));
    let (Some(year), Some(month), Some(day)) = (parts.next(), parts.next(), parts.next()) else {
        return date.to_owned();
    };
    match MONTHS.get(month.wrapping_sub(1)) {
        Some(month) => format!("{day} {month} {year}"),
        None => date.to_owned(),
    }
}

impl News {
    pub fn load(ctx: &egui::Context, now: u64) -> News {
        let text = include_str!("../../../news/news.toml");
        let posts = news::parse_posts(text, env!("CARGO_PKG_VERSION"), &news::today(now)).unwrap_or_default();
        let cards = posts
            .into_iter()
            .map(|post| {
                let (pictures, body): (Vec<&str>, Vec<&str>) =
                    post.body.split("\n\n").partition(|p| news::picture(p).is_some());
                let picture = pictures.first().and_then(|line| {
                    let (_, bytes) = pictures::PICTURES.iter().find(|(name, _)| line.contains(name))?;
                    Some(crate::art::texture(ctx, &post.title, bytes))
                });
                let body = if body.is_empty() {
                    post.summary
                } else {
                    body.join("\n\n")
                };
                Card {
                    title: post.title,
                    date: long_date(&post.date),
                    body,
                    picture,
                }
            })
            .collect();
        News {
            cards,
            at: 0,
            from: 0.0,
            since: 0.0,
            reading: false,
        }
    }

    /// Where the row of cards stands between the last one and this one.
    fn place(&self, now: f64, calm: bool) -> f32 {
        if calm {
            return self.at as f32;
        }
        let t = Age((now - self.since) as f32).part(0.0, 420.0, OUT);
        self.from + (self.at as f32 - self.from) * t
    }

    fn turn(&mut self, to: usize, now: f64, calm: bool) {
        self.from = self.place(now, calm);
        self.at = to % self.cards.len();
        self.since = now;
    }

    pub fn show(&mut self, ui: &mut Ui, left: f32, top: f32, calm: bool) {
        if self.cards.is_empty() {
            return;
        }
        let now = ui.input(|i| i.time);
        if self.since == 0.0 {
            self.since = now;
        }
        let y = top + 12.0;
        text(
            ui,
            pos2(left, y),
            Align2::LEFT_CENTER,
            icon::NEWSPAPER,
            icons(18.0),
            TEXT,
        );
        text(
            ui,
            pos2(left + 26.0, y),
            Align2::LEFT_CENTER,
            "Renkatsu News",
            bold(14.0),
            BRIGHT,
        );
        let right = left + 388.0;
        let count = format!("{} of {}", self.at + 1, self.cards.len());
        text(ui, pos2(right - 66.0, y), Align2::RIGHT_CENTER, count, font(13.0), DIM);
        let back = at(right - 56.0, y - 12.0, 26.0, 24.0);
        if symbol_button(ui, back, "Previous news", icon::CARET_LEFT, self.at > 0).clicked() {
            self.turn(self.at - 1, now, calm);
        }
        if symbol_button(
            ui,
            back.translate(vec2(30.0, 0.0)),
            "Next news",
            icon::CARET_RIGHT,
            true,
        )
        .clicked()
        {
            self.turn(self.at + 1, now, calm);
        }

        let strip = at(left, top + 32.0, 404.0, CARD.y);
        self.reading = ui.rect_contains_pointer(strip);
        if self.reading {
            self.since = self.since.max(now - 1.0);
        } else if now - self.since > STAY {
            self.turn(self.at + 1, now, calm);
        }
        let place = self.place(now, calm);
        let mut inside = ui.new_child(egui::UiBuilder::new().max_rect(strip));
        inside.set_clip_rect(strip);
        for (n, card) in self.cards.iter().enumerate() {
            let rect = Rect::from_min_size(strip.min + vec2((n as f32 - place) * STEP, 0.0), CARD);
            if rect.intersects(strip) {
                card.show(&mut inside, rect, n);
            }
        }
        // The row fades out at its right end.
        let mut fade = egui::Mesh::default();
        let (a, b) = (strip.right() - 72.0, strip.right());
        for (x, color) in [(a, PANEL.gamma_multiply(0.0)), (b, PANEL)] {
            fade.colored_vertex(pos2(x, strip.top()), color);
            fade.colored_vertex(pos2(x, strip.bottom()), color);
        }
        fade.add_triangle(0, 1, 2);
        fade.add_triangle(1, 2, 3);
        ui.painter().add(fade);
    }
}

impl Card {
    fn show(&self, ui: &mut Ui, rect: Rect, n: usize) {
        let resp = ui.interact(rect, Id::new(("news", n)), Sense::hover());
        let shown = ui
            .ctx()
            .animate_bool_with_time(resp.id, ui.rect_contains_pointer(rect), 0.2);
        let clip = rect.intersect(ui.clip_rect());
        ui.painter().rect_filled(rect, 3.0, MENU);
        if let Some(texture) = &self.picture {
            let place = Rect::from_min_size(rect.min, vec2(CARD.x, 134.0));
            picture(ui, texture, place);
        }
        // The title goes before the post comes over it.
        let rest = (1.0 - shown / 0.75).max(0.0);
        let line = rect.left_top() + vec2(12.0, 134.0);
        text(
            ui,
            line + vec2(0.0, 17.0),
            Align2::LEFT_CENTER,
            &self.title,
            font(14.0),
            BRIGHT.gamma_multiply(rest),
        );
        text(
            ui,
            line + vec2(0.0, 37.0),
            Align2::LEFT_CENTER,
            &self.date,
            font(12.5),
            DIM.gamma_multiply(rest),
        );
        if shown > 0.0 {
            let dark = Color32::from_rgb(8, 8, 8).gamma_multiply(0.94 * shown);
            ui.painter().rect_filled(rect, 3.0, dark);
            let mut inner = ui.new_child(egui::UiBuilder::new().max_rect(Rect::from_min_max(
                rect.min + vec2(12.0, 9.0),
                rect.max - vec2(3.0, 9.0),
            )));
            inner.set_clip_rect(clip);
            inner.multiply_opacity(shown);
            inner.spacing_mut().scroll.bar_width = 6.0;
            inner.spacing_mut().scroll.floating_width = 6.0;
            let post = egui::ScrollArea::vertical().id_salt(("news", n)).auto_shrink(false);
            post.show(&mut inner, |ui| {
                let width = ui.available_width() - 15.0;
                ui.set_max_width(width);
                ui.label(job(&self.title, bold(13.0), 18.0, Color32::WHITE, width));
                ui.add_space(5.0);
                document(ui, &self.body, 11.5, 16.0, 7.0);
            });
        }
        let edge = mix(DIVIDER, HOVER, shown);
        ui.painter()
            .rect_stroke(rect, 3.0, Stroke::new(1.0, edge), StrokeKind::Inside);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_post_has_a_date_that_reads_and_the_newest_have_pictures() {
        assert_eq!(long_date("2026-12-07"), "7 December 2026");
        let news = News::load(&egui::Context::default(), 1_798_156_800);
        assert!(news.cards.len() >= 8);
        assert!(news.cards.iter().all(|c| !c.body.contains("![") && !c.body.is_empty()));
        assert!(news.cards[..3].iter().all(|c| c.picture.is_some()));
    }
}
