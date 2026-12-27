// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The screens that wait: the logo while the studio starts, and a
//! project's picture, or the mascot, while the project opens.

use crate::brand::{self, Art};
use crate::jobs::{mark, Item, Stage};
use crate::pages::{font, picture, BOX};
use crate::selector::{ease_out, line, mix, secs};
use crate::settings::Mascot;
use crate::state::{Look, Opening};
use crate::widgets::{boxed, eased, hair_h};
use egui::{Align2, Color32, CornerRadius, Pos2, Rect, Ui, Vec2};

const EDGE: f32 = 28.0;
const ROW: f32 = 26.0;
/// How many rows the table shows at once.
const ROWS: usize = 10;
/// Seconds the picture takes to fill the window, and the words to show.
const GROW: f32 = 0.34;
const WORDS: f32 = 0.2;

fn logo(ui: &Ui, mascot: Mascot, min: Pos2, wide: f32) {
    let art = Art::Logo(mascot);
    brand::whole(
        ui,
        Rect::from_min_size(min, Vec2::new(wide, wide * brand::tall(ui, art))),
        art,
    );
}

/// The logo while the studio starts.
pub fn start(ui: &Ui, k: &Look, full: Rect, mascot: Mascot) {
    ui.painter().rect_filled(full, 0.0, k.t.panel);
    let size = Vec2::new(620.0, 620.0 * brand::tall(ui, Art::Logo(mascot)));
    logo(ui, mascot, full.center() - size / 2.0, size.x);
    ui.painter().text(
        full.max - Vec2::new(EDGE, 31.0),
        Align2::RIGHT_CENTER,
        format!("Version {}", env!("CARGO_PKG_VERSION")),
        font(k, 12.0),
        Color32::from_gray(0x8a),
    );
}

/// A project that opens: its picture over the whole of `full`, what loads
/// and how far it is. Returns whether Cancel was clicked.
pub fn opening(ui: &mut Ui, k: &Look, full: Rect, what: &mut Opening, mascot: Mascot) -> bool {
    let grow = secs(ui.ctx(), GROW);
    let words = secs(ui.ctx(), WORDS);
    if what.age < grow + words {
        // The first frames of a project can be long ones.
        what.age += ui.input(|i| i.stable_dt).min(1.0 / 30.0);
        ui.ctx().request_repaint();
    }
    let part = |from: f32, time: f32| {
        if time > 0.0 {
            ease_out((what.age - from) / time)
        } else {
            1.0
        }
    };
    let (grown, shown) = (part(0.0, grow), part(0.5 * grow, words));

    ui.painter().rect_filled(full, 0.0, k.t.panel);
    match (&what.picture, what.from) {
        (Some(texture), Some(from)) => {
            let rect = from.lerp_towards(&full, grown);
            let round = CornerRadius::same((BOX * (1.0 - grown)) as u8);
            picture(ui, k, rect, round, Some(texture), "", 0.0);
        }
        (texture, _) => {
            ui.set_opacity(grown);
            match texture {
                Some(_) => picture(ui, k, full, CornerRadius::ZERO, texture.as_ref(), "", 0.0),
                None => stand_in(ui, full, mascot, what.pose),
            }
        }
    }
    ui.set_opacity(shown);
    crate::home::darken(
        ui,
        full,
        CornerRadius::ZERO,
        16,
        [(0.48, 0.0), (0.74, 0.62), (1.0, 0.95)],
    );
    logo(ui, mascot, full.min + Vec2::new(26.0, 20.0), 200.0);

    let inner = full.shrink(EDGE).with_max_y(full.bottom() - 26.0);
    let cancel = Rect::from_min_max(inner.max - Vec2::new(84.0, 32.0), inner.max);
    let clicked = crate::pages::button(ui, k, cancel, "", "Cancel", false, true).clicked();

    let bar = Rect::from_min_max(
        Pos2::new(inner.left(), cancel.top()),
        Pos2::new(cancel.left() - 20.0, cancel.top() + 4.0),
    );
    let done = eased(ui.ctx(), ui.id().with("done"), what.progress.fraction(), 0.2);
    let p = ui.painter();
    p.rect_filled(bar, 2.0, Color32::from_gray(0x44));
    p.rect_filled(bar.with_max_x(bar.left() + bar.width() * done), 2.0, k.t.select);
    let y = bar.bottom() + 18.5;
    let (count, total) = what.progress.counts();
    let light = Color32::from_gray(0xd0);
    let count = p.text(
        Pos2::new(bar.right(), y),
        Align2::RIGHT_CENTER,
        format!("{count} of {total}"),
        font(k, 12.5),
        light,
    );
    let step = what.progress.step_text();
    let room = count.left() - 20.0 - bar.left();
    line(ui, Pos2::new(bar.left(), y), room, &step, font(k, 12.5), light);

    let end = Pos2::new(inner.right(), bar.top() - 14.0);
    let table = table(ui, k, end, &what.progress.items());
    let at = Pos2::new(inner.left(), end.y - 16.0);
    let room = table.left() - 24.0 - at.x;
    line(ui, at, room, &what.name, k.bold(26.0), k.t.text_bright);
    clicked
}

/// The mascot before her symbols, for a project without a picture.
fn stand_in(ui: &Ui, full: Rect, mascot: Mascot, pose: u8) {
    if let Some(symbols) = brand::texture(ui, Art::Symbols(mascot)) {
        let uv = Rect::from_min_size(Pos2::ZERO, full.size() / symbols.size_vec2());
        ui.painter()
            .image(symbols.id(), full, uv, Color32::WHITE.gamma_multiply(0.2));
    }
    let art = Art::Mascot(mascot, pose);
    let tall = 0.86 * full.height();
    let size = Vec2::new(tall / brand::tall(ui, art), tall);
    let min = Pos2::new(full.center().x - size.x / 2.0, full.bottom() - tall);
    brand::whole(ui, Rect::from_min_size(min, size), art);
}

/// What loads, in rows that end at `end`: how far each is and the seconds
/// it took. A long list moves along with what is loading.
fn table(ui: &mut Ui, k: &Look, end: Pos2, items: &[Item]) -> Rect {
    let size = Vec2::new(300.0, items.len().min(ROWS) as f32 * ROW + 2.0);
    let rect = Rect::from_min_max(end - size, end);
    if items.is_empty() {
        return rect;
    }
    boxed(
        ui.painter(),
        rect,
        7.0,
        Color32::from_gray(0x16).gamma_multiply(0.92),
        Color32::from_gray(0x33),
    );
    let now = items
        .iter()
        .position(|i| matches!(i.stage, Stage::Running | Stage::Waiting));
    let hidden = items.len().saturating_sub(ROWS);
    let first = now.unwrap_or(items.len()).saturating_sub(ROWS / 2).min(hidden);
    let off = eased(ui.ctx(), ui.id().with("first row"), first as f32, 0.2);

    let p = ui.painter().with_clip_rect(rect.shrink(1.0));
    let full = ui.clip_rect();
    ui.set_clip_rect(p.clip_rect());
    for (n, item) in items.iter().enumerate() {
        let top = rect.top() + 1.0 + (n as f32 - off) * ROW;
        let y = top + ROW / 2.0;
        if n > 0 {
            hair_h(&p, rect.left(), rect.right(), top, Color32::from_gray(0x2a));
        }
        mark(ui, &p, k, Pos2::new(rect.left() + 18.0, y), item.stage);
        let color = match item.stage {
            Stage::Running => k.t.text_bright,
            Stage::Done => Color32::from_gray(0xd0),
            Stage::Waiting => Color32::from_gray(0x8a),
            Stage::Failed => k.t.accent,
        };
        let quiet = mix(k.t.text_dim, k.t.text, 0.4);
        let at = Pos2::new(rect.right() - 11.0, y);
        let note = p.text(at, Align2::RIGHT_CENTER, &item.note, font(k, 11.5), quiet);
        let left = rect.left() + 34.0;
        let room = note.left() - 10.0 - left;
        line(ui, Pos2::new(left, y), room, &item.name, font(k, 13.0), color);
    }
    ui.set_clip_rect(full);
    rect
}
