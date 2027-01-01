// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Draws a [`Plate`]: a box that can lean, point at something and have
//! dots over it that get smaller along the way, as in print.

use egui::{Color32, ColorImage, TextureHandle};
use glam::{Vec2, Vec4};
use rk_script::ui::{Color, Dots, Plate, Tail};

/// How many bytes of plates are kept, for those that show again.
const KEPT: usize = 32 << 20;

/// The plates drawn so far, by how they look and how large they are.
#[derive(Default)]
pub struct Plates(Vec<(Plate, [usize; 2], TextureHandle)>);

impl Plates {
    /// `size` in pixels, `unit` of them to one of the plate's own.
    pub fn get(&mut self, ctx: &egui::Context, plate: &Plate, size: [usize; 2], unit: f32) -> TextureHandle {
        if let Some(at) = self.0.iter().position(|(p, s, _)| s == &size && p == plate) {
            // The ones that show go last.
            self.0[at..].rotate_left(1);
            return self.0[self.0.len() - 1].2.clone();
        }
        let texture = ctx.load_texture("plate", draw(plate, size, unit), egui::TextureOptions::LINEAR);
        self.0.push((plate.clone(), size, texture.clone()));
        let mut bytes: usize = self.0.iter().map(|(_, [w, h], _)| w * h * 4).sum();
        while bytes > KEPT && self.0.len() > 1 {
            let (_, [w, h], _) = self.0.remove(0);
            bytes -= w * h * 4;
        }
        texture
    }
}

/// Where a plate's edge is, in pixels.
struct Outline {
    middle: Vec2,
    half: Vec2,
    radius: f32,
    /// How far the top leans over, for each pixel of height.
    lean: f32,
    tail: Option<[Vec2; 3]>,
}

impl Outline {
    fn new(plate: &Plate, size: Vec2, unit: f32) -> Outline {
        let slant = plate.slant * unit;
        let foot = plate.tail.as_ref().map_or(0.0, |t| t.height * unit);
        let height = (size.y - foot).max(1.0);
        let half = Vec2::new((size.x - slant.abs()).max(1.0), height) / 2.0;
        let tail = plate.tail.as_ref().map(
            |Tail {
                 at,
                 width,
                 height: _,
                 lean,
             }| {
                let x = at.of(size.x / unit) * unit;
                let reach = width * unit / 2.0;
                // It begins inside the box, so that no line parts them.
                let top = height - (plate.line * unit + 2.0).min(height / 2.0);
                [
                    Vec2::new(x - reach, top),
                    Vec2::new(x + reach, top),
                    Vec2::new(x + lean * unit, size.y),
                ]
            },
        );
        Outline {
            middle: Vec2::new(size.x, height) / 2.0,
            radius: (plate.radius * unit).min(half.min_element()),
            half,
            lean: slant / height,
            tail,
        }
    }

    /// How far a point is outside, or inside if it is below 0.
    fn distance(&self, p: Vec2) -> f32 {
        let mut q = p - self.middle;
        q.x += q.y * self.lean;
        let far = q.abs() - self.half + self.radius;
        let mut out = far.max(Vec2::ZERO).length() + far.max_element().min(0.0) - self.radius;
        // Measured across a side that leans.
        if far.x > far.y {
            out /= (1.0 + self.lean * self.lean).sqrt();
        }
        self.tail.map_or(out, |t| out.min(triangle(p, t)))
    }
}

/// How far a point is from a triangle, below 0 inside.
fn triangle(p: Vec2, corners: [Vec2; 3]) -> f32 {
    let mut nearest = f32::MAX;
    let mut inside = f32::MAX;
    let turn = (corners[1] - corners[0]).perp_dot(corners[2] - corners[0]).signum();
    for i in 0..3 {
        let (a, b) = (corners[i], corners[(i + 1) % 3]);
        let (along, to) = (b - a, p - a);
        let t = (to.dot(along) / along.length_squared().max(1e-6)).clamp(0.0, 1.0);
        nearest = nearest.min((to - along * t).length());
        inside = inside.min(along.perp_dot(to) * turn);
    }
    if inside > 0.0 {
        -nearest
    } else {
        nearest
    }
}

/// How much of a pixel a dot covers.
fn dotted(dots: &Dots, p: Vec2, size: Vec2, unit: f32) -> f32 {
    let step = (dots.size * unit).max(1.0);
    // The rows are askew, as those of print are.
    let turn = Vec2::from_angle(std::f32::consts::FRAC_PI_4);
    let grid = turn.rotate(p) / step;
    let centre = Vec2::new(turn.x, -turn.y).rotate((grid.floor() + 0.5) * step);
    let way = Vec2::from_angle(dots.angle.to_radians());
    let long = (size * way.abs()).element_sum().max(1.0);
    let along = (centre - size / 2.0).dot(way) + long / 2.0;
    let [from, to] = [&dots.from, &dots.to].map(|l| l.of(long / unit) * unit);
    let full = ((along - from) / (to - from)).clamp(0.0, 1.0);
    let radius = step * 0.72 * full.sqrt();
    if radius < 0.35 {
        return 0.0;
    }
    // The first are faint.
    let shade = 0.15 + 0.85 * full;
    (radius - (p - centre).length() + 0.5).clamp(0.0, 1.0) * shade
}

/// A colour times its opacity, from 0 to 1.
fn paint([r, g, b, a]: Color) -> Vec4 {
    let a = f32::from(a) / 255.0;
    Vec4::new(
        f32::from(r) / 255.0 * a,
        f32::from(g) / 255.0 * a,
        f32::from(b) / 255.0 * a,
        a,
    )
}

fn over(top: Vec4, under: Vec4) -> Vec4 {
    top + under * (1.0 - top.w)
}

fn draw(plate: &Plate, size: [usize; 2], unit: f32) -> ColorImage {
    let shadow = plate.shadow.map(|(x, y, color)| (Vec2::new(x, y) * unit, paint(color)));
    let by = shadow.map_or(Vec2::ZERO, |s| s.0);
    let whole = Vec2::new(size[0] as f32, size[1] as f32);
    // The shape and its shadow share the space.
    let own = (whole - by.abs()).max(Vec2::ONE);
    let corner = (-by).max(Vec2::ZERO);
    let outline = Outline::new(plate, own, unit);
    let (fill, line) = (paint(plate.color), paint(plate.line_color));
    let width = plate.line * unit;
    let covers = |distance: f32| (0.5 - distance).clamp(0.0, 1.0);
    let mut pixels = Vec::with_capacity(size[0] * size[1]);
    for y in 0..size[1] {
        for x in 0..size[0] {
            let p = Vec2::new(x as f32 + 0.5, y as f32 + 0.5) - corner;
            let distance = outline.distance(p);
            let mut color = Vec4::ZERO;
            if distance < 1.0 {
                color = fill;
                if let Some(dots) = &plate.dots {
                    color = over(paint(dots.color) * dotted(dots, p, own, unit), color);
                }
                if width > 0.0 {
                    color = color.lerp(over(line, color), covers(-distance - width));
                }
                color *= covers(distance);
            }
            if let Some((by, shade)) = shadow {
                color = over(color, shade * covers(outline.distance(p - by)));
            }
            let [r, g, b, a] = (color * 255.0).round().to_array().map(|c| c as u8);
            pixels.push(Color32::from_rgba_premultiplied(r, g, b, a));
        }
    }
    ColorImage::new(size, pixels)
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_script::ui::Length;

    fn at(image: &ColorImage, x: usize, y: usize) -> [u8; 4] {
        image.pixels[y * image.size[0] + x].to_array()
    }

    #[test]
    fn plates_take_no_more_than_their_share() {
        let (ctx, mut plates) = (egui::Context::default(), Plates::default());
        let plate = Plate::default();
        let large = |i: usize| [2000, 1000 + i];
        for i in 0..8 {
            // The first one shows all the time.
            drop(plates.get(&ctx, &plate, large(0), 1.0));
            drop(plates.get(&ctx, &plate, large(i), 1.0));
        }
        let sizes: Vec<_> = plates.0.iter().map(|p| p.1).collect();
        assert_eq!(sizes, [large(5), large(6), large(0), large(7)]);
    }

    #[test]
    fn a_plate_has_a_line_a_tail_and_round_corners() {
        let plate = Plate {
            color: [255, 255, 255, 255],
            line: 4.0,
            line_color: [10, 20, 30, 255],
            radius: 20.0,
            tail: Some(Tail {
                at: Length::Part(0.5),
                width: 30.0,
                height: 20.0,
                lean: 0.0,
            }),
            ..Plate::default()
        };
        let image = draw(&plate, [200, 100], 1.0);
        assert_eq!(at(&image, 0, 0), [0; 4]);
        assert_eq!(at(&image, 100, 1), [10, 20, 30, 255]);
        assert_eq!(at(&image, 100, 40), [255; 4]);
        // Where the tail begins there is no line across it.
        assert_eq!(at(&image, 100, 79), [255; 4]);
        assert_eq!(at(&image, 100, 95)[..3], [10, 20, 30]);
        assert_eq!(at(&image, 60, 90), [0; 4]);
    }

    #[test]
    fn dots_get_larger_along_their_way() {
        let plate = Plate {
            color: [255, 255, 255, 255],
            dots: Some(Dots {
                color: [0, 0, 0, 255],
                size: 8.0,
                angle: 0.0,
                from: Length::Part(0.0),
                to: Length::Part(1.0),
            }),
            ..Plate::default()
        };
        let image = draw(&plate, [240, 80], 1.0);
        let light = |from: usize| -> u32 {
            let part = (0..80).flat_map(|y| (from..from + 48).map(move |x| (x, y)));
            part.map(|(x, y)| u32::from(at(&image, x, y)[0])).sum()
        };
        assert!(
            light(0) > light(96) && light(96) > light(192),
            "{} {} {}",
            light(0),
            light(96),
            light(192)
        );
        assert!(light(192) < 48 * 80 * 40);
    }

    #[test]
    fn dots_keep_to_the_pixels_they_are_given() {
        let plate = Plate {
            color: [255, 255, 255, 255],
            dots: Some(Dots {
                color: [0, 0, 0, 255],
                size: 9.0,
                angle: 180.0,
                from: Length::Pixels(50),
                to: Length::Pixels(0),
            }),
            ..Plate::default()
        };
        for wide in [120, 400] {
            let image = draw(&plate, [wide, 60], 1.0);
            let clear = |x: usize| (0..60).all(|y| at(&image, x, y) == [255; 4]);
            assert!((0..wide - 51).all(clear), "{wide}");
            assert!(!(wide - 45..wide).all(clear), "{wide}");
        }
    }
}
