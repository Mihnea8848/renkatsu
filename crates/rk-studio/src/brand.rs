// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The pictures of the brand. The splash has none yet; its place is drawn
//! as a marked slot.

use crate::settings::Mascot;
use crate::state::Look;
use crate::widgets::glyph;
use egui::{Color32, CornerRadius, Pos2, Rect, Stroke, TextureHandle, Ui, Vec2};
use egui_phosphor::regular as icon;
use std::sync::Arc;

/// The pictures are at least twice the size they show at.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Art {
    /// The blurred symbols behind the home page, in the mascot's shades: a
    /// tile that repeats.
    Symbols(Mascot),
    Logo(Mascot),
    /// The mascot's eye, the sign of the window.
    Eye(Mascot),
    /// One of the POSES, down to where a box hides the rest.
    Mascot(Mascot, u8),
    GitHub,
    KoFi,
    /// What a project made from the Ready scene opens on.
    ReadyScene,
    /// The art of the splash, 2080x1360.
    Splash,
}

impl Art {
    fn file(self) -> Option<&'static [u8]> {
        use Mascot::Renka;
        Some(match self {
            Art::Symbols(Renka) => include_bytes!("../assets/brand/symbols-renka.webp"),
            Art::Symbols(_) => include_bytes!("../assets/brand/symbols-katsumi.webp"),
            Art::Logo(Renka) => include_bytes!("../assets/brand/logo-renka.webp"),
            Art::Logo(_) => include_bytes!("../assets/brand/logo-katsumi.webp"),
            Art::Eye(Renka) => include_bytes!("../assets/brand/eye-renka.webp"),
            Art::Eye(_) => include_bytes!("../assets/brand/eye-katsumi.webp"),
            Art::Mascot(Renka, 0) => include_bytes!("../assets/brand/renka-1.webp"),
            Art::Mascot(Renka, 1) => include_bytes!("../assets/brand/renka-2.webp"),
            Art::Mascot(Renka, 2) => include_bytes!("../assets/brand/renka-3.webp"),
            Art::Mascot(Renka, 3) => include_bytes!("../assets/brand/renka-4.webp"),
            Art::Mascot(Renka, 4) => include_bytes!("../assets/brand/renka-5.webp"),
            Art::Mascot(Renka, 5) => include_bytes!("../assets/brand/renka-6.webp"),
            Art::Mascot(Renka, 6) => include_bytes!("../assets/brand/renka-7.webp"),
            Art::Mascot(Renka, 7) => include_bytes!("../assets/brand/renka-8.webp"),
            Art::Mascot(Renka, _) => include_bytes!("../assets/brand/renka-9.webp"),
            Art::Mascot(_, 0) => include_bytes!("../assets/brand/katsumi-1.webp"),
            Art::Mascot(_, 1) => include_bytes!("../assets/brand/katsumi-2.webp"),
            Art::Mascot(_, 2) => include_bytes!("../assets/brand/katsumi-3.webp"),
            Art::Mascot(_, 3) => include_bytes!("../assets/brand/katsumi-4.webp"),
            Art::Mascot(_, 4) => include_bytes!("../assets/brand/katsumi-5.webp"),
            Art::Mascot(_, 5) => include_bytes!("../assets/brand/katsumi-6.webp"),
            Art::Mascot(_, 6) => include_bytes!("../assets/brand/katsumi-7.webp"),
            Art::Mascot(_, 7) => include_bytes!("../assets/brand/katsumi-8.webp"),
            Art::Mascot(..) => include_bytes!("../assets/brand/katsumi-9.webp"),
            Art::GitHub => include_bytes!("../assets/brand/github.webp"),
            Art::KoFi => include_bytes!("../assets/brand/kofi.webp"),
            Art::ReadyScene => include_bytes!("../assets/brand/ready-scene.webp"),
            Art::Splash => return None,
        })
    }
}

/// How many poses each mascot has.
pub const POSES: u8 = 9;

/// The mascot's colour for icons, and the deeper one white is read on.
pub fn colors(mascot: Mascot) -> (Color32, Color32) {
    match mascot {
        Mascot::Renka => (Color32::from_rgb(0xa7, 0x8b, 0xff), Color32::from_rgb(0x7a, 0x55, 0xe8)),
        _ => (Color32::from_rgb(0xff, 0x6f, 0x9f), Color32::from_rgb(0xe8, 0x44, 0x7f)),
    }
}

/// A pose at random, another than `last`.
pub fn next_pose(last: u8) -> u8 {
    let step = 1 + chance(u32::from(POSES) - 1) as u8;
    (last + step) % POSES
}

/// A number below `count`, from the clock.
pub fn chance(count: u32) -> u32 {
    std::time::UNIX_EPOCH.elapsed().unwrap_or_default().subsec_micros() % count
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
    if matches!(which, Art::Mascot(..)) {
        let outline: Vec<u8> = image.pixels().map(|p| p[3]).collect();
        ui.data_mut(|d| d.insert_temp(outline_id(which), (size[0], Arc::<[u8]>::from(outline))));
    }
    let image = egui::ColorImage::from_rgba_unmultiplied(size, &image);
    let mut options = crate::library::SHRUNK;
    if matches!(which, Art::Symbols(_)) {
        options.wrap_mode = egui::TextureWrapMode::Repeat;
    }
    let made = ui.ctx().load_texture(format!("{which:?}"), image, options);
    ui.data_mut(|d| d.insert_temp(id, made.clone()));
    Some(made)
}

fn outline_id(which: Art) -> egui::Id {
    egui::Id::new(("brand outline", which))
}

/// Whether the mascot is at a point of her picture, from 0 to 1.
pub fn covers(ui: &Ui, which: Art, at: Vec2) -> bool {
    let known = ui.data(|d| d.get_temp::<(usize, Arc<[u8]>)>(outline_id(which)));
    let Some((wide, outline)) = known else { return false };
    let (x, y) = (at.x * wide as f32, at.y * (outline.len() / wide) as f32);
    let inside = x >= 0.0 && x < wide as f32 && y >= 0.0;
    inside && outline.get(y as usize * wide + x as usize).is_some_and(|a| *a > 40)
}

/// The sound of a click on the mascot: two short round notes.
pub fn chirp() -> rk_audio::Decoded {
    const RATE: u32 = 44_100;
    let note = |t: f32, pitch: f32, fade: f32| {
        if t < 0.0 {
            return 0.0;
        }
        let turn = std::f32::consts::TAU * pitch * t;
        (turn.sin() + 0.25 * (2.0 * turn).sin()) * (t / 0.003).min(1.0) * (-t / fade).exp()
    };
    let samples = (0..RATE * 26 / 100).map(|n| {
        let t = n as f32 / RATE as f32;
        let end = ((0.26 - t) / 0.02).min(1.0);
        0.55 * end * (note(t, 1174.7, 0.03) + note(t - 0.055, 1760.0, 0.045))
    });
    rk_audio::Decoded {
        rate: RATE,
        channels: 1,
        samples: samples.collect(),
    }
}

/// The height of a piece of art over its width.
pub fn tall(ui: &Ui, which: Art) -> f32 {
    texture(ui, which).map_or(1.0, |t| t.size_vec2().y / t.size_vec2().x)
}

/// Draws a piece of art whole into `rect`.
pub fn whole(ui: &Ui, rect: Rect, which: Art) {
    if let Some(texture) = texture(ui, which) {
        ui.painter()
            .image(texture.id(), rect, crate::selector::WHOLE, Color32::WHITE);
    }
}

/// Darkens a rectangle towards its bottom, so that text on it reads on
/// any picture.
pub fn shade(p: &egui::Painter, rect: Rect, alpha: u8, round: CornerRadius) {
    let id = egui::Id::new("brand shade");
    let known = p.ctx().data(|d| d.get_temp::<TextureHandle>(id));
    let ramp = known.unwrap_or_else(|| {
        let pixels = (0..=255).map(Color32::from_black_alpha).collect();
        let image = egui::ColorImage::new([1, 256], pixels);
        let made = p.ctx().load_texture("shade", image, egui::TextureOptions::LINEAR);
        p.ctx().data_mut(|d| d.insert_temp(id, made.clone()));
        made
    });
    let to = f32::from(alpha) / 255.0;
    let uv = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, to));
    p.add(egui::epaint::RectShape::filled(rect, round, Color32::WHITE).with_texture(ramp.id(), uv));
}

/// The symbols at the top of a page, faint, and gone before its bottom,
/// `off` their place.
pub fn backdrop(ui: &Ui, page: Rect, mascot: Mascot, off: Vec2) {
    let Some(symbols) = texture(ui, Art::Symbols(mascot)) else {
        return;
    };
    let mut mesh = egui::Mesh::with_texture(symbols.id());
    for (n, (down, left)) in [(0.0, 1.0), (0.25, 1.0), (0.48, 0.5), (0.8, 0.0)]
        .into_iter()
        .enumerate()
    {
        for x in [0.0, 1.0] {
            let pos = page.lerp_inside(Vec2::new(x, down));
            mesh.vertices.push(egui::epaint::Vertex {
                pos,
                uv: ((pos - page.min - off) / symbols.size_vec2()).to_pos2(),
                color: Color32::WHITE.gamma_multiply(0.2 * left),
            });
        }
        if n > 0 {
            let n = n as u32 * 2;
            mesh.add_triangle(n - 2, n - 1, n);
            mesh.add_triangle(n - 1, n + 1, n);
        }
    }
    ui.painter().add(mesh);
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

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_chirp_is_short_and_not_too_loud() {
        let sound = chirp();
        assert!(sound.seconds() < 0.3);
        assert!(sound.samples.iter().all(|s| s.abs() < 1.0));
        assert!(sound.samples.last().unwrap().abs() < 0.01);
    }

    #[test]
    fn the_next_pose_is_another_one() {
        for last in 0..POSES {
            let next = next_pose(last);
            assert!(next < POSES && next != last);
        }
    }
}
