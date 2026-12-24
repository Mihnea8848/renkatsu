// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The textures AiComi makes for a character at run time
//! (`CustomTextureCreate`): the body's and the head's skin and the clothes'
//! main texture. Each is one pass of a shader into a render texture; the
//! pixel programs are ported here from the game's compiled shaders
//! (`LIF/lif_create_main_skin_body`, `LIF/lif_create_main_skin_head` and
//! `LIF/lif_create_main_cloth`, pass Forward), and run on the processor.
//! Colours are linear inside, as in the game: `decoded` makes them so once,
//! ahead of the pixels.

use crate::compose::{render, sample_linear, to_linear, to_srgb, Rgba};
use crate::scene::Image;

type Rgb = [f32; 3];

/// A texture input with the value the shader reads when nothing is bound
/// (Unity's default textures: white 1,1,1,1; black 0,0,0,0; red 1,0,0,0).
#[derive(Clone, Copy)]
pub struct Tex<'a> {
    pub image: Option<&'a Image>,
    pub unbound: Rgba,
    /// Scale and offset (`_ST`).
    pub st: [f32; 4],
}

pub const WHITE: Rgba = [1.0; 4];
pub const BLACK: Rgba = [0.0; 4];
pub const RED: Rgba = [1.0, 0.0, 0.0, 0.0];

impl<'a> Tex<'a> {
    pub fn new(image: Option<&'a Image>, unbound: Rgba) -> Self {
        Tex {
            image,
            unbound,
            st: [1.0, 1.0, 0.0, 0.0],
        }
    }
    /// At a coordinate the program computed itself.
    fn at(&self, uv: [f32; 2]) -> Rgba {
        match self.image {
            Some(i) => sample_linear(i, uv[0], uv[1]),
            None => self.unbound,
        }
    }
    /// At the mesh coordinate, placed by `_ST`.
    fn st(&self, uv: [f32; 2]) -> Rgba {
        self.at([uv[0] * self.st[0] + self.st[2], uv[1] * self.st[1] + self.st[3]])
    }
    fn size(&self) -> u32 {
        self.image.map_or(0, |i| i.width.max(i.height))
    }
}

/// A colour property as the shader reads it: Unity decodes the colour
/// channels of a Color property in linear colour space.
fn color(c: Rgba) -> Rgba {
    [to_linear(c[0]), to_linear(c[1]), to_linear(c[2]), c[3]]
}

fn rgb(c: Rgba) -> Rgb {
    [c[0], c[1], c[2]]
}

fn mix(a: Rgb, b: Rgb, t: f32) -> Rgb {
    [
        a[0] + (b[0] - a[0]) * t,
        a[1] + (b[1] - a[1]) * t,
        a[2] + (b[2] - a[2]) * t,
    ]
}

fn mul(a: Rgb, b: Rgb) -> Rgb {
    [a[0] * b[0], a[1] * b[1], a[2] * b[2]]
}

/// The programs' rotation about the origin: x by (cos, sin), y by (-sin, cos).
fn rotate(p: [f32; 2], angle: f32) -> [f32; 2] {
    let (s, c) = angle.sin_cos();
    [p[0] * c + p[1] * s, -p[0] * s + p[1] * c]
}

/// (max - min) / (max + 1e-10) of the channels.
fn saturation(c: Rgb) -> f32 {
    let max = c[0].max(c[1]).max(c[2]);
    let min = c[0].min(c[1]).min(c[2]);
    (max - min) / (max + 1e-10)
}

/// A paint layer: its texture, colour and placement (`_Paint_position_0n`:
/// offset x and y, rotation in turns, size).
#[derive(Clone, Copy)]
pub struct Paint<'a> {
    pub tex: Tex<'a>,
    pub color: Rgba,
    pub position: [f32; 4],
}

impl<'a> Paint<'a> {
    pub fn none() -> Self {
        Paint {
            tex: Tex::new(None, BLACK),
            color: [1.0, 0.0, 0.0, 1.0],
            position: [0.0, 0.0, 0.0, 0.5],
        }
    }

    /// The paint's coordinate. The head's programs shift y by
    /// (y + 0.096685) * 0.8; the mole's size factor is 2.4, every other 2.
    fn uv(&self, uv: [f32; 2], head: bool, size: f32) -> [f32; 2] {
        let p = self.position;
        let y = if head { (p[1] + 0.096685) * 0.8 } else { p[1] };
        let s = 2.0 - size * p[3];
        let q = [
            (uv[0] + p[0]) * (s + s) + (0.5 - s) - 0.5,
            (uv[1] + y) * (s + s) + (0.5 - s) - 0.5,
        ];
        let r = rotate(q, p[2] * std::f32::consts::TAU);
        [r[0] + 0.5, r[1] + 0.5]
    }

    /// The layer's colour and cover. A grey paint takes the layer's colour;
    /// a paint with colours of its own keeps them where it is saturated.
    fn layer(&self, uv: [f32; 2], head: bool) -> (Rgb, f32) {
        // No texture reads as nothing, which covers nothing.
        if self.tex.image.is_none() {
            return ([0.0; 3], 0.0);
        }
        let p = self.tex.at(self.uv(uv, head, 2.0));
        let c = self.color;
        let t = ((saturation(rgb(p)) - 0.3) * 2.500_000_2).clamp(0.0, 1.0);
        let t = (t * t * (3.0 - 2.0 * t)).min(p[3]);
        let tint = [t.max(c[0]), t.max(c[1]), t.max(c[2])];
        (mul(rgb(p), tint), p[3] * c[3])
    }

    fn size(&self) -> u32 {
        self.tex.size()
    }

    fn decoded(self) -> Self {
        Self {
            color: color(self.color),
            ..self
        }
    }
}

/// What an sRGB render texture holds for a linear colour and a cover.
fn stored(c: Rgb, a: f32) -> Rgba {
    [
        to_srgb(c[0].clamp(0.0, 1.0)),
        to_srgb(c[1].clamp(0.0, 1.0)),
        to_srgb(c[2].clamp(0.0, 1.0)),
        a,
    ]
}

/// Inputs of `LIF/lif_create_main_skin_body`.
pub struct Body<'a> {
    pub main_color: Rgba,
    pub sunburn: Tex<'a>,
    pub sunburn_color: Rgba,
    pub paint_mask: Tex<'a>,
    pub paints: [Paint<'a>; 3],
}

impl Body<'_> {
    fn decoded(&self) -> Self {
        Self {
            main_color: color(self.main_color),
            sunburn_color: color(self.sunburn_color),
            paints: self.paints.map(Paint::decoded),
            ..*self
        }
    }

    fn pixel(&self, uv: [f32; 2]) -> Rgba {
        let burn = self.sunburn_color;
        let mut c = mix(rgb(self.main_color), rgb(burn), self.sunburn.at(uv)[0] * burn[3]);
        let mask = self.paint_mask.st(uv)[0];
        for p in &self.paints {
            let (paint, cover) = p.layer(uv, false);
            c = mix(c, paint, cover * mask);
        }
        stored(c, 1.0)
    }

    /// The body's skin texture; `size` is the render texture's (2048 in the
    /// game). One texel when no texture takes part, as the result is then
    /// one colour.
    pub fn render(&self, size: u32) -> Image {
        let flat = self.sunburn.size().max(self.paint_mask.size()) == 0 && self.paints.iter().all(|p| p.size() == 0);
        let n = if flat { 1 } else { size };
        let ready = self.decoded();
        render(n, n, "create_main_skin_body", |uv| ready.pixel(uv))
    }
}

/// Inputs of `LIF/lif_create_main_skin_head`.
pub struct Head<'a> {
    pub main_color: Rgba,
    pub mouth_color: Rgba,
    pub skin_mask: Tex<'a>,
    pub facetype: Tex<'a>,
    pub paints: [Paint<'a>; 3],
    pub paint_mask: Tex<'a>,
    /// The mole: only its texture's red channel, colour and placement count.
    pub mole: Paint<'a>,
    pub eyeshadow: Tex<'a>,
    pub eyeshadow_color: Rgba,
}

impl Head<'_> {
    fn decoded(&self) -> Self {
        Self {
            main_color: color(self.main_color),
            mouth_color: color(self.mouth_color),
            paints: self.paints.map(Paint::decoded),
            mole: self.mole.decoded(),
            eyeshadow_color: color(self.eyeshadow_color),
            ..*self
        }
    }

    fn pixel(&self, uv: [f32; 2]) -> Rgba {
        let base = mul(
            mix(rgb(self.main_color), rgb(self.mouth_color), self.skin_mask.st(uv)[0]),
            rgb(self.facetype.st(uv)),
        );
        let mut c = base;
        for p in &self.paints {
            let (paint, cover) = p.layer(uv, true);
            c = mix(c, paint, cover);
        }
        let mole = self.mole.color;
        c = mix(c, rgb(mole), self.mole.tex.at(self.mole.uv(uv, true, 2.4))[0] * mole[3]);
        // The paint mask keeps paints and moles off parts of the face.
        let m = self.paint_mask.st(uv);
        for k in 0..3 {
            c[k] = (c[k] - base[k]) * m[k] + base[k];
        }
        let shadow = self.eyeshadow_color;
        c = mix(c, rgb(shadow), self.eyeshadow.st(uv)[0] * shadow[3]);
        stored(c, 1.0)
    }

    /// The head's skin texture; 1024 in the game.
    pub fn render(&self, size: u32) -> Image {
        let ready = self.decoded();
        render(size, size, "create_main_skin_head", |uv| ready.pixel(uv))
    }
}

/// One of the four colour areas of a garment: its colour and its pattern
/// (`_Main_color_0n`, `_PatternMask_0n`, `_Sub_color_0n`, `_PatternScale_0n`
/// u and v, `_PatternOffset_0n` u and v, `_PatternRotator_0n`).
#[derive(Clone, Copy)]
pub struct Area<'a> {
    pub color: Rgba,
    pub pattern: Tex<'a>,
    pub pattern_color: Rgba,
    pub scale: [f32; 2],
    pub offset: [f32; 2],
    pub rotation: f32,
}

impl<'a> Area<'a> {
    pub fn plain(color: Rgba) -> Self {
        Area {
            color,
            pattern: Tex::new(None, BLACK),
            pattern_color: [0.5, 0.5, 0.5, 1.0],
            scale: [1.0, 1.0],
            offset: [0.5, 0.5],
            rotation: 0.5,
        }
    }

    fn decoded(self) -> Self {
        Self {
            color: color(self.color),
            pattern_color: color(self.pattern_color),
            ..self
        }
    }

    /// The area's colour: its own, under the pattern tinted by the
    /// pattern's colour; a pattern with colours of its own keeps them.
    /// `on` is whether the colour mask allows patterns at the pixel.
    fn shade(&self, uv: [f32; 2], on: f32) -> Rgb {
        if self.pattern.image.is_none() {
            return rgb(self.color);
        }
        let q = [
            (uv[0] + self.offset[0] * 2.0 - 1.0) * (20.0 - 19.0 * self.scale[0]) - 0.5,
            (uv[1] + self.offset[1] * 2.0 - 1.0) * (20.0 - 19.0 * self.scale[1]) - 0.5,
        ];
        let r = rotate(q, (self.rotation - 0.5) * std::f32::consts::TAU);
        let p = self.pattern.at([r[0] + 0.5, r[1] + 0.5]);
        let sub = self.pattern_color;
        let own = (saturation(rgb(p)) * 10.0 - 0.05).clamp(0.0, 1.0) * sub[3];
        let cover = p[3] * on;
        let tinted = mix(rgb(self.color), mul(rgb(sub), rgb(p)), cover * sub[3]);
        mix(tinted, rgb(p), cover * own)
    }
}

/// Inputs of `LIF/lif_create_main_cloth`.
pub struct Cloth<'a> {
    pub main: Tex<'a>,
    pub color_mask: Tex<'a>,
    pub areas: [Area<'a>; 4],
    pub paint_mask: Tex<'a>,
    pub paints: [Paint<'a>; 3],
}

impl Cloth<'_> {
    fn decoded(&self) -> Self {
        Self {
            areas: self.areas.map(Area::decoded),
            paints: self.paints.map(Paint::decoded),
            ..*self
        }
    }

    fn pixel(&self, uv: [f32; 2]) -> Rgba {
        let m = self.color_mask.st(uv);
        // Patterns where the mask's alpha is at least a half, paints where
        // it is one.
        let patterns = if m[3] < 0.5 { 0.0 } else { 1.0 };
        let paints = if m[3] < 1.0 { 0.0 } else { 1.0 };
        let [a1, a2, a3, a4] = &self.areas;
        // Area 4 is the ground; the mask's red, green and blue bring in
        // areas 1, 2 and 3, alpha along with colour.
        let mut c = mix(a4.shade(uv, patterns), a1.shade(uv, patterns), m[0]);
        let mut a = a4.color[3] + (a1.color[3] - a4.color[3]) * m[0];
        c = mix(c, a2.shade(uv, patterns), m[1]);
        a += (a2.color[3] - a) * m[1];
        c = mix(c, a3.shade(uv, patterns), m[2]);
        a += (a3.color[3] - a) * m[2];
        let main = self.main.st(uv);
        let alpha = a.max(0.0).sqrt().sqrt() * main[3];
        let pm = self.paint_mask.st(uv);
        for (k, p) in self.paints.iter().enumerate() {
            let (paint, cover) = p.layer(uv, false);
            c = mix(c, paint, cover * pm[k] * paints);
        }
        stored(mul(c, rgb(main)), alpha)
    }

    /// The garment's main texture, at the size of its source texture.
    pub fn render(&self) -> Image {
        let n = self.main.size().max(self.color_mask.size()).max(1);
        let ready = self.decoded();
        render(n, n, "create_main_cloth", |uv| ready.pixel(uv))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn flat(px: [u8; 4], srgb: bool) -> Image {
        Image {
            name: "t".into(),
            width: 1,
            height: 1,
            rgba: px.to_vec(),
            srgb,
            repeat: true,
            one_level: false,
            blocks: None,
        }
    }

    fn near(a: Rgba, b: Rgba) -> bool {
        a.iter().zip(&b).all(|(x, y)| (x - y).abs() < 2e-3)
    }

    #[test]
    fn rotation_and_saturation_follow_the_programs() {
        let r = rotate([1.0, 0.0], std::f32::consts::FRAC_PI_2);
        assert!(r[0].abs() < 1e-6 && (r[1] + 1.0).abs() < 1e-6);
        assert!((saturation([1.0, 0.5, 0.25]) - 0.75).abs() < 1e-6);
        assert_eq!(saturation([0.0, 0.0, 0.0]), 0.0);
    }

    #[test]
    fn a_body_with_no_textures_is_its_skin_colour() {
        let body = Body {
            main_color: [1.0, 0.5, 0.25, 1.0],
            sunburn: Tex::new(None, BLACK),
            sunburn_color: [1.0, 1.0, 1.0, 0.2],
            paint_mask: Tex::new(None, WHITE),
            paints: [Paint::none(); 3],
        };
        let img = body.render(2048);
        assert_eq!((img.width, img.height), (1, 1));
        assert_eq!(&img.rgba[..], &[255, 128, 64, 255]);
    }

    #[test]
    fn sunburn_blends_by_the_texture_and_the_colours_alpha() {
        let burn = flat([255, 0, 0, 255], false);
        let body = Body {
            main_color: [0.0, 0.0, 0.0, 1.0],
            sunburn: Tex::new(Some(&burn), BLACK),
            sunburn_color: [1.0, 1.0, 1.0, 0.5],
            paint_mask: Tex::new(None, WHITE),
            paints: [Paint::none(); 3],
        };
        let c = body.decoded().pixel([0.5, 0.5]);
        assert!(near(c, [to_srgb(0.5), to_srgb(0.5), to_srgb(0.5), 1.0]));
    }

    #[test]
    fn a_grey_paint_takes_the_layers_colour_and_a_coloured_one_keeps_its_own() {
        let grey = flat([255, 255, 255, 255], false);
        let p = Paint {
            tex: Tex::new(Some(&grey), BLACK),
            color: [1.0, 0.0, 0.0, 0.5],
            position: [0.0, 0.0, 0.0, 0.5],
        };
        let (c, cover) = p.decoded().layer([0.5, 0.5], false);
        assert!(near([c[0], c[1], c[2], cover], [1.0, 0.0, 0.0, 0.5]));
        let blue = flat([0, 0, 255, 255], false);
        let p = Paint {
            tex: Tex::new(Some(&blue), BLACK),
            ..p
        };
        let (c, _) = p.decoded().layer([0.5, 0.5], false);
        assert!(near([c[0], c[1], c[2], 1.0], [0.0, 0.0, 1.0, 1.0]));
    }

    #[test]
    fn the_head_masks_paints_and_lays_eyeshadow_last() {
        let one = flat([255, 255, 255, 255], false);
        let head = Head {
            main_color: [1.0, 1.0, 1.0, 1.0],
            mouth_color: [0.0, 0.0, 0.0, 1.0],
            skin_mask: Tex::new(None, BLACK),
            facetype: Tex::new(None, WHITE),
            paints: [
                Paint {
                    tex: Tex::new(Some(&one), BLACK),
                    color: [0.0, 0.0, 0.0, 1.0],
                    position: [0.0, 0.0, 0.0, 0.5],
                },
                Paint::none(),
                Paint::none(),
            ],
            paint_mask: Tex::new(None, BLACK),
            mole: Paint::none(),
            eyeshadow: Tex::new(Some(&one), BLACK),
            eyeshadow_color: [0.0, 0.0, 0.0, 0.5],
        };
        // The paint is masked out, so the eyeshadow halves white.
        let c = head.decoded().pixel([0.5, 0.5]);
        assert!(near(c, [to_srgb(0.5), to_srgb(0.5), to_srgb(0.5), 1.0]));
    }

    #[test]
    fn cloth_areas_follow_the_colour_mask() {
        let mask = flat([0, 255, 0, 255], false);
        let area = |c: Rgba| Area::plain(c);
        let cloth = Cloth {
            main: Tex::new(None, WHITE),
            color_mask: Tex::new(Some(&mask), RED),
            areas: [
                area([1.0, 0.0, 0.0, 1.0]),
                area([0.0, 1.0, 0.0, 1.0]),
                area([0.0, 0.0, 1.0, 1.0]),
                area([1.0, 1.0, 1.0, 1.0]),
            ],
            paint_mask: Tex::new(None, WHITE),
            paints: [Paint::none(); 3],
        };
        assert!(near(cloth.decoded().pixel([0.5, 0.5]), [0.0, 1.0, 0.0, 1.0]));
    }

    #[test]
    fn a_pattern_tints_its_area_by_its_colour() {
        let pattern = flat([255, 255, 255, 255], false);
        let mut a = Area::plain([0.0, 0.0, 0.0, 1.0]);
        a.pattern = Tex::new(Some(&pattern), BLACK);
        a.pattern_color = [1.0, 1.0, 1.0, 0.5];
        let c = a.shade([0.3, 0.7], 1.0);
        assert!(near([c[0], c[1], c[2], 1.0], [0.5, 0.5, 0.5, 1.0]));
        // Not where the colour mask switches patterns off.
        let c = a.shade([0.3, 0.7], 0.0);
        assert!(near([c[0], c[1], c[2], 1.0], [0.0, 0.0, 0.0, 1.0]));
    }
}
