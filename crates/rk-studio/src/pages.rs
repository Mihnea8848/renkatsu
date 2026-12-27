// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the launcher's pages beside Home share: a title with buttons at
//! its right, rounded boxes under it, and lists to choose from.

use crate::selector::{answer, cover_uv, mix};
use crate::state::Look;
use crate::widgets::{boxed, eased, glyph, search_text, text_width};
use egui::epaint::RectShape;
use egui::{Align2, Color32, CornerRadius, FontId, Pos2, Rect, Sense, TextureHandle, Ui, Vec2};
use egui_phosphor::regular as icon;

pub(crate) const GROUND: Color32 = Color32::from_rgb(0x1b, 0x1b, 0x1b);
pub(crate) const QUIET: Color32 = Color32::from_rgb(0x98, 0x98, 0x98);
const CHOSEN: Color32 = Color32::from_rgb(0x2c, 0x2c, 0x2c);
/// The corners of a box, of a picture in one, and of a button.
pub(crate) const BOX: f32 = 10.0;
pub(crate) const CARD: f32 = 8.0;
const BUTTON: f32 = 7.0;
/// The space between two boxes, and inside a list around its rows.
pub(crate) const GAP: f32 = 16.0;
pub(crate) const INSET: f32 = 8.0;
const HEAD: f32 = 72.0;
const TALL: f32 = 32.0;

/// Where a page's title and its boxes go. `width` is the window's.
pub(crate) fn split(main: Rect, width: f32) -> (Rect, Rect) {
    let pad = if width >= 1000.0 { 28.0 } else { 20.0 };
    let area = main.shrink2(Vec2::new(pad, 0.0));
    (
        area.with_max_y(area.top() + HEAD),
        Rect::from_min_max(
            Pos2::new(area.left(), area.top() + HEAD),
            area.max - Vec2::new(0.0, 26.0),
        ),
    )
}

/// A size that grows with a page's width, from the default window's to
/// that of a maximized one.
pub(crate) fn between(width: f32, least: f32, most: f32) -> f32 {
    egui::remap_clamp(width, 776.0..=1213.0, least..=most).round()
}

pub(crate) fn title(ui: &Ui, k: &Look, at: Pos2, text: &str) {
    ui.painter()
        .text(at, Align2::LEFT_CENTER, text, k.bold(20.0), k.t.text_bright);
}

pub(crate) fn font(k: &Look, size: f32) -> FontId {
    FontId::new(size, k.font().family)
}

/// The place of a button as wide as its text, `end` being the middle of
/// its right edge.
pub(crate) fn place(ui: &Ui, k: &Look, end: Pos2, sign: &str, text: &str) -> Rect {
    let sign = if sign.is_empty() { 0.0 } else { 23.0 };
    let wide = 26.0 + sign + text_width(ui, text, font(k, 13.0));
    Rect::from_min_max(
        end - Vec2::new(wide.round(), TALL / 2.0),
        end + Vec2::new(0.0, TALL / 2.0),
    )
}

/// A button with an icon, a text or both; a caret stands after its text.
/// The primary one is blue.
pub(crate) fn button(
    ui: &mut Ui,
    k: &Look,
    rect: Rect,
    sign: &str,
    text: &str,
    primary: bool,
    enabled: bool,
) -> egui::Response {
    let sense = if enabled { Sense::click() } else { Sense::hover() };
    let resp = ui.interact(rect, ui.id().with(("button", sign, text)), sense);
    let open = egui::Popup::is_id_open(ui.ctx(), egui::Popup::default_response_id(&resp));
    let (hover, _) = answer(ui, resp.id, enabled && (resp.hovered() || open), false);
    let (fill, color) = match (enabled, primary) {
        (false, _) => (Color32::from_gray(0x26), Color32::from_gray(0x70)),
        (true, true) => (mix(k.t.select, k.t.select_bright, hover), Color32::WHITE),
        (true, false) => (
            mix(Color32::from_gray(0x33), Color32::from_gray(0x42), hover),
            mix(Color32::from_gray(0xe6), Color32::WHITE, hover),
        ),
    };
    let p = ui.painter();
    p.rect_filled(rect, BUTTON, fill);
    let font = if primary { k.bold(13.0) } else { font(k, 13.0) };
    let text = p.layout_no_wrap(text.to_owned(), font, color);
    let gap = match (sign.is_empty(), text.size().x > 0.0) {
        (true, _) => 0.0,
        (false, true) => 23.0,
        (false, false) => 16.0,
    };
    let left = rect.center().x - (gap + text.size().x) / 2.0;
    let after = sign == icon::CARET_RIGHT;
    if gap > 0.0 {
        let (x, size) = if after {
            (left + text.size().x + 15.0, 13.0)
        } else {
            (left + 8.0, 16.0)
        };
        glyph(p, k, Pos2::new(x, rect.center().y), sign, size, color);
    }
    let left = if after { left } else { left + gap };
    p.galley(
        Pos2::new(left, (rect.center().y - text.size().y / 2.0).round()),
        text,
        color,
    );
    resp
}

pub(crate) fn search(ui: &mut Ui, k: &Look, end: Pos2, text: &mut String) -> Rect {
    let rect = Rect::from_min_max(end - Vec2::new(196.0, TALL / 2.0), end + Vec2::new(0.0, TALL / 2.0));
    boxed(
        ui.painter(),
        rect,
        BUTTON,
        Color32::from_gray(0x16),
        Color32::from_gray(0x33),
    );
    search_text(ui, k, rect, BUTTON, text, "Search");
    rect
}

/// A picture filling `rect` from its corners `round`, a little nearer
/// under the pointer; a sign in its place while there is none.
pub(crate) fn picture(
    ui: &Ui,
    k: &Look,
    rect: Rect,
    round: CornerRadius,
    texture: Option<&TextureHandle>,
    sign: &str,
    hover: f32,
) {
    let p = ui.painter();
    match texture {
        Some(texture) => {
            let uv = cover_uv(texture.size_vec2(), rect.size());
            let uv = uv.scale_from_center(1.0 / (1.0 + 0.03 * hover));
            p.add(RectShape::filled(rect, round, Color32::WHITE).with_texture(texture.id(), uv));
        }
        None => {
            p.rect_filled(rect, round, Color32::from_gray(0x14));
            let size = (rect.height() * 0.3).clamp(18.0, 44.0);
            glyph(p, k, rect.center(), sign, size, Color32::from_gray(0x5a));
        }
    }
}

/// The rows of a list: the field of the chosen one glides to the next,
/// and the one under the pointer lights up.
pub(crate) struct Rows {
    pub chosen: Option<usize>,
    pub tall: f32,
}

impl Rows {
    pub(crate) fn height(&self, count: usize) -> f32 {
        count as f32 * self.tall + 2.0 * INSET
    }

    pub(crate) fn field(&self, ui: &Ui, list: Rect) {
        let Some(n) = self.chosen else { return };
        let at = eased(ui.ctx(), ui.id().with("chosen row"), n as f32, 0.2);
        ui.painter().rect_filled(self.place(list, at), BUTTON, CHOSEN);
    }

    fn place(&self, list: Rect, n: f32) -> Rect {
        let at = list.min + Vec2::new(INSET, INSET + n * self.tall);
        Rect::from_min_size(at, Vec2::new(list.width() - 2.0 * INSET, self.tall))
    }

    pub(crate) fn row(&self, ui: &mut Ui, list: Rect, n: usize) -> egui::Response {
        let resp = ui.interact(self.place(list, n as f32), ui.id().with(("row", n)), Sense::click());
        let (hover, on) = answer(ui, resp.id, resp.hovered(), self.chosen == Some(n));
        let fill = mix(Color32::TRANSPARENT, Color32::from_gray(0x24), hover * (1.0 - on));
        ui.painter().rect_filled(resp.rect, BUTTON, fill);
        resp
    }
}

/// Covers what a scrolled content leaves in the corners of its box.
pub(crate) fn round_off(ui: &Ui, k: &Look, rect: Rect) {
    ui.painter()
        .rect_stroke(rect, BOX, egui::Stroke::new(5.0, k.t.panel), egui::StrokeKind::Outside);
}

/// The text of a page that has nothing else.
pub(crate) fn only(ui: &Ui, k: &Look, rect: Rect, sign: &str, text: &str) {
    let p = ui.painter();
    p.rect_filled(rect, BOX, GROUND);
    let c = rect.center();
    glyph(p, k, c - Vec2::new(0.0, 26.0), sign, 40.0, Color32::from_gray(0x5a));
    let color = Color32::from_gray(0xc4);
    p.text(
        c + Vec2::new(0.0, 18.0),
        Align2::CENTER_CENTER,
        text,
        font(k, 14.0),
        color,
    );
}

pub(crate) fn learn(ui: &Ui, k: &Look, main: Rect, width: f32) {
    let (head, body) = split(main, width);
    title(ui, k, head.left_center(), "Learn");
    only(
        ui,
        k,
        body,
        icon::BOOK_OPEN,
        "The Learn section has not been implemented yet.",
    );
}

/// The shade under a picture's words.
pub(crate) fn shade(ui: &Ui, rect: Rect, round: CornerRadius) {
    crate::home::darken(ui, rect, round, 16, [(0.45, 0.0), (0.72, 0.6), (1.0, 0.93)]);
}
