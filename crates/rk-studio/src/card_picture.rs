// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The picture of a character file: the character from the hips up, in one
//! of Renkatsu's card frames.

use anyhow::Result;
use glam::Vec3;
use image::{imageops, Rgba, RgbaImage};
use rk_render::Camera;

/// A card frame: what lies behind the character and what before, and how
/// the character stands in it, in pixels of the picture.
pub struct Frame {
    pub name: &'static str,
    back: &'static [u8],
    front: &'static [u8],
    /// From the top of the head to the feet, which the picture cuts off.
    tall: f32,
    /// Where the middle of the character and the top of the head are.
    middle: f32,
    top: f32,
    /// A white outline around a character that stands over the border.
    outline: bool,
}

macro_rules! frame {
    ($name:literal, $file:literal, $tall:literal, $middle:literal, $top:literal, $outline:literal) => {
        Frame {
            name: $name,
            back: include_bytes!(concat!("../assets/cards/", $file, "-back.png")),
            front: include_bytes!(concat!("../assets/cards/", $file, "-front.png")),
            tall: $tall,
            middle: $middle,
            top: $top,
            outline: $outline,
        }
    };
}

/// How many of [`FRAMES`], from the first, are the girls'.
pub const GIRLS: usize = 6;

pub static FRAMES: [Frame; 12] = [
    frame!("Pop", "girls-1-pop", 1190.0, 252.0, 60.0, false),
    frame!("Pop-out", "girls-2-pop-out", 1140.0, 252.0, 35.0, true),
    frame!("Confetti", "girls-3-confetti", 1170.0, 245.0, 65.0, false),
    frame!("Photo", "girls-4-photo", 1080.0, 252.0, 65.0, false),
    frame!("Lace", "girls-5-lace", 1130.0, 252.0, 65.0, false),
    frame!("Night", "girls-6-night", 1140.0, 252.0, 65.0, false),
    frame!("Pop", "boys-1-pop", 1190.0, 252.0, 60.0, false),
    frame!("Pop-out", "boys-2-pop-out", 1140.0, 252.0, 35.0, true),
    frame!("Stripes", "boys-3-stripes", 1170.0, 245.0, 65.0, false),
    frame!("Photo", "boys-4-photo", 1080.0, 252.0, 65.0, false),
    frame!("Varsity", "boys-5-varsity", 1130.0, 252.0, 60.0, false),
    frame!("Night", "boys-6-night", 1140.0, 252.0, 65.0, false),
];

/// The figure is drawn once for all frames: this much larger than a card
/// shows it, with this much above the head.
const SCALE: f32 = 2.0;
const TALL: f32 = 1190.0;
const ABOVE: f32 = 20.0;

/// The size the figure is drawn at.
pub const FIGURE: (u32, u32) = (1200, 1440);

/// The camera that draws a standing character, `min` to `max` from the feet
/// to the top of the head, for [`compose`].
pub fn camera(min: Vec3, max: Vec3) -> Camera {
    let fov_y_deg = 15.0f32;
    let meters = (max.y - min.y) / (TALL * SCALE);
    let half = FIGURE.1 as f32 / 2.0;
    let target = Vec3::new(
        (min.x + max.x) / 2.0,
        max.y - (half - ABOVE * SCALE) * meters,
        (min.z + max.z) / 2.0,
    );
    let distance = half * meters / (fov_y_deg.to_radians() / 2.0).tan();
    Camera {
        eye: target + Vec3::Z * distance,
        target,
        fov_y_deg,
        up: Vec3::Y,
    }
}

/// The figure without its ground, from the same picture drawn on black and
/// on white: what the ground changes is what it shows through by.
pub fn cut_out(black: &[u8], white: &[u8]) -> RgbaImage {
    let pixels = black.chunks_exact(4).zip(white.chunks_exact(4)).flat_map(|(b, w)| {
        let through = (0..3)
            .map(|c| i32::from(w[c]) - i32::from(b[c]))
            .max()
            .unwrap_or(0)
            .max(0);
        let alpha = 255 - through;
        let own = |c: u8| (i32::from(c) * 255 / alpha.max(1)).min(255) as u8;
        [own(b[0]), own(b[1]), own(b[2]), alpha as u8]
    });
    RgbaImage::from_raw(FIGURE.0, FIGURE.1, pixels.collect()).expect("a figure of its size")
}

/// The card's picture: the figure in a frame.
pub fn compose(frame: &Frame, figure: &RgbaImage) -> Result<RgbaImage> {
    let mut card = image::load_from_memory(frame.back)?.to_rgba8();
    let scale = frame.tall / (TALL * SCALE);
    let size = |n: u32| (n as f32 * scale).round() as u32;
    let figure = imageops::resize(figure, size(FIGURE.0), size(FIGURE.1), imageops::FilterType::Triangle);
    let x = frame.middle - figure.width() as f32 / 2.0;
    let y = frame.top - ABOVE * SCALE * scale;
    let (x, y) = (x.round() as i64, y.round() as i64);
    if frame.outline {
        imageops::overlay(&mut card, &outline(&figure), x, y);
    }
    imageops::overlay(&mut card, &figure, x, y);
    imageops::overlay(&mut card, &image::load_from_memory(frame.front)?.to_rgba8(), 0, 0);
    Ok(card)
}

/// A white shape a few pixels larger than the figure.
fn outline(figure: &RgbaImage) -> RgbaImage {
    const WIDE: i32 = 6;
    let (w, h) = figure.dimensions();
    let alpha = |x: i32, y: i32| match (u32::try_from(x), u32::try_from(y)) {
        (Ok(x), Ok(y)) if x < w && y < h => figure.get_pixel(x, y)[3],
        _ => 0,
    };
    let ring: Vec<(i32, i32, f32)> = (-WIDE..=WIDE)
        .flat_map(|y| (-WIDE..=WIDE).map(move |x| (x, y)))
        // Fades over the last pixel.
        .map(|(x, y)| (x, y, (WIDE as f32 - ((x * x + y * y) as f32).sqrt()).clamp(0.0, 1.0)))
        .filter(|(.., k)| *k > 0.0)
        .collect();
    RgbaImage::from_fn(w, h, |x, y| {
        let near = |&(dx, dy, k): &(i32, i32, f32)| f32::from(alpha(x as i32 + dx, y as i32 + dy)) * k;
        Rgba([255, 255, 255, ring.iter().map(near).fold(0.0, f32::max) as u8])
    })
}

pub fn png(picture: &RgbaImage) -> Result<Vec<u8>> {
    let mut out = std::io::Cursor::new(Vec::new());
    picture.write_to(&mut out, image::ImageFormat::Png)?;
    Ok(out.into_inner())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_ground_shows_through_where_the_two_pictures_differ() {
        let mut black = vec![0; (FIGURE.0 * FIGURE.1 * 4) as usize];
        let mut white = vec![255; black.len()];
        // A solid pixel, then one that lets half of the ground through.
        black[..8].copy_from_slice(&[200, 100, 50, 255, 100, 50, 0, 255]);
        white[..8].copy_from_slice(&[200, 100, 50, 255, 227, 177, 127, 255]);
        let figure = cut_out(&black, &white);
        assert_eq!(figure.get_pixel(0, 0).0, [200, 100, 50, 255]);
        assert_eq!(figure.get_pixel(1, 0).0, [199, 99, 0, 128]);
        assert_eq!(figure.get_pixel(2, 0)[3], 0);
    }

    #[test]
    fn every_frame_is_a_card_with_the_character_in_the_middle() {
        let red = RgbaImage::from_fn(FIGURE.0, FIGURE.1, |x, _| {
            let on = x.abs_diff(FIGURE.0 / 2) < 200;
            Rgba([255, 0, 0, if on { 255 } else { 0 }])
        });
        for frame in &FRAMES {
            let card = compose(frame, &red).unwrap();
            assert_eq!(card.dimensions(), (504, 704));
            assert_eq!(card.get_pixel(252, 300).0, [255, 0, 0, 255], "{}", frame.name);
            assert_ne!(card.get_pixel(3, 300).0, [255, 0, 0, 255], "{}", frame.name);
        }
    }
}
