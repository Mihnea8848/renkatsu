// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The pictures of the brand. The splash has none yet; its place is drawn
//! as a marked slot.

use crate::settings::Mascot;
use crate::state::Look;
use crate::widgets::glyph;
use egui::{Color32, Pos2, Rect, Stroke, TextureHandle, Ui, Vec2};
use egui_phosphor::regular as icon;

/// The pictures are twice the size they show at.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Art {
    /// Behind the top of the home page and the titles of the others.
    Backdrop,
    Logo,
    /// Down to the chest, cut straight at the bottom.
    Mascot(Mascot),
    GitHub,
    KoFi,
    /// The art of the splash, 2080x1360.
    Splash,
}

impl Art {
    fn file(self) -> Option<&'static [u8]> {
        Some(match self {
            Art::Backdrop => include_bytes!("../assets/brand/backdrop.webp"),
            Art::Logo => include_bytes!("../assets/brand/logo.webp"),
            Art::Mascot(Mascot::Renka) => include_bytes!("../assets/brand/renka.webp"),
            Art::Mascot(_) => include_bytes!("../assets/brand/katsumi.webp"),
            Art::GitHub => include_bytes!("../assets/brand/github.webp"),
            Art::KoFi => include_bytes!("../assets/brand/kofi.webp"),
            Art::Splash => return None,
        })
    }
}

/// The texture of a piece of art, decoded once.
pub fn texture(ui: &Ui, which: Art) -> Option<TextureHandle> {
    let bytes = which.file()?;
    let id = egui::Id::new(("brand art", which));
    if let Some(known) = ui.data(|d| d.get_temp::<TextureHandle>(id)) {
        return Some(known);
    }
    let image = image::load_from_memory(bytes).ok()?.into_rgba8();
    let size = [image.width() as usize, image.height() as usize];
    let image = egui::ColorImage::from_rgba_unmultiplied(size, &image);
    let made = ui
        .ctx()
        .load_texture(format!("{which:?}"), image, crate::library::SHRUNK);
    ui.data_mut(|d| d.insert_temp(id, made.clone()));
    Some(made)
}

/// The size a piece of art shows at.
pub fn size(ui: &Ui, which: Art) -> Vec2 {
    texture(ui, which).map_or(Vec2::ZERO, |t| t.size_vec2() / 2.0)
}

/// Draws a piece of art whole, at its own size, from its top left corner.
pub fn whole(ui: &Ui, at: Pos2, which: Art) {
    if let Some(texture) = texture(ui, which) {
        let rect = Rect::from_min_size(at, texture.size_vec2() / 2.0);
        let uv = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0));
        ui.painter().image(texture.id(), rect, uv, Color32::WHITE);
    }
}

/// Darkens a rectangle towards its bottom, so that text on it reads on
/// any picture.
pub fn shade(p: &egui::Painter, rect: Rect, alpha: u8) {
    let mut mesh = egui::Mesh::default();
    let dark = Color32::from_black_alpha(alpha);
    mesh.colored_vertex(rect.left_top(), Color32::TRANSPARENT);
    mesh.colored_vertex(rect.right_top(), Color32::TRANSPARENT);
    mesh.colored_vertex(rect.right_bottom(), dark);
    mesh.colored_vertex(rect.left_bottom(), dark);
    mesh.add_triangle(0, 1, 2);
    mesh.add_triangle(0, 2, 3);
    p.add(mesh);
}

/// The backdrop at the top of a page, fading slowly into what is under it.
pub fn backdrop(ui: &Ui, page: Rect) {
    if let Some(texture) = texture(ui, Art::Backdrop) {
        let size = texture.size_vec2();
        let rect = page.with_max_y(page.top() + page.width() * size.y / size.x);
        let uv = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0));
        let y = |part: f32| page.top() + page.height() * part;
        faded(ui, &texture, rect, uv, y(0.05)..=y(0.8));
    }
}

/// The ground of the backdrop as a strip, behind a page's title.
pub fn strip(ui: &Ui, rect: Rect) {
    if let Some(texture) = texture(ui, Art::Backdrop) {
        let size = texture.size_vec2();
        let tall = size.x / size.y * rect.height() / rect.width();
        let uv = Rect::from_min_max(Pos2::new(0.0, 0.62), Pos2::new(1.0, 0.62 + tall));
        faded(ui, &texture, rect, uv, rect.top()..=rect.bottom());
    }
}

/// Draws a picture that goes from whole to gone between the two heights.
fn faded(ui: &Ui, texture: &TextureHandle, rect: Rect, uv: Rect, fade: std::ops::RangeInclusive<f32>) {
    const ROWS: u32 = 24;
    let mut mesh = egui::Mesh::with_texture(texture.id());
    for row in 0..=ROWS {
        let down = row as f32 / ROWS as f32;
        let t = egui::remap_clamp(egui::lerp(rect.top()..=rect.bottom(), down), fade.clone(), 0.0..=1.0);
        let gone = t * t * (3.0 - 2.0 * t);
        for x in [0.0, 1.0] {
            mesh.vertices.push(egui::epaint::Vertex {
                pos: rect.lerp_inside(Vec2::new(x, down)),
                uv: uv.lerp_inside(Vec2::new(x, down)),
                color: Color32::WHITE.gamma_multiply(1.0 - gone),
            });
        }
        if row > 0 {
            let n = row * 2;
            mesh.add_triangle(n - 2, n - 1, n);
            mesh.add_triangle(n - 1, n + 1, n);
        }
    }
    ui.painter().with_clip_rect(rect.intersect(ui.clip_rect())).add(mesh);
}

/// Draws a piece of art over `rect`, covering it and keeping its middle.
/// While the art does not exist the place is marked: stripes, and its size.
pub fn art(ui: &Ui, k: &Look, rect: Rect, which: Art) {
    let t = &k.t;
    let p = ui.painter().with_clip_rect(rect.intersect(ui.clip_rect()));
    p.rect_filled(rect, 0.0, t.input);
    if let Some(texture) = texture(ui, which) {
        let uv = crate::selector::cover_uv(texture.size_vec2(), rect.size());
        p.image(texture.id(), rect, uv, Color32::WHITE);
        return;
    }
    let mut x = rect.left() - rect.height();
    while x < rect.right() {
        p.line_segment(
            [Pos2::new(x, rect.bottom()), Pos2::new(x + rect.height(), rect.top())],
            Stroke::new(1.0, t.well),
        );
        x += 22.0;
    }
    let text = format!("{which:?}  {:.0} × {:.0}", rect.width(), rect.height());
    let galley = p.layout_no_wrap(text, k.small(), t.text_dim);
    let width = 14.0 + 7.0 + galley.size().x;
    let at = Pos2::new(rect.right() - 16.0 - width, rect.top() + 18.0);
    glyph(&p, k, Pos2::new(at.x + 7.0, at.y), icon::IMAGE, 14.0, t.text_dim);
    p.galley(Pos2::new(at.x + 21.0, at.y - galley.size().y / 2.0), galley, t.text_dim);
}
