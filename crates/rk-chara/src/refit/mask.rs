// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The skin hidden under clothes, on another body.
//!
//! A top and a bottom come with a mask in the layout of their own body's
//! skin. Koikatsu's keeps what shows, red while the top is fully on and
//! green while it is at least half on. AiComi's keeps what is hidden, in
//! the same two channels for the piece itself and in blue for the time the
//! other piece is fully on (`AC/skin_body`).

use super::body::{nearest_on, Grid, Way};
use crate::compose;
use crate::scene::{Image, MaterialInst, TexSlot};
use glam::{Vec2, Vec3};
use rayon::prelude::*;
use std::sync::Arc;

const SIZE: usize = 1024;

/// How much is hidden while the top is on, while it is at least half on,
/// and the same for the bottom.
type Hidden = [f32; 4];

/// The masks of the garments a body wears.
pub struct Masks {
    koikatsu: Option<TexSlot>,
    top: Option<TexSlot>,
    bottom: Option<TexSlot>,
}

fn at(slot: &TexSlot, uv: Vec2) -> [f32; 4] {
    let uv = uv * Vec2::from(slot.scale) + Vec2::from(slot.offset);
    compose::sample_linear(&slot.image, uv.x, uv.y)
}

impl Masks {
    pub fn of(skin: &MaterialInst) -> Masks {
        let slot = |name: &str| skin.textures.get(name).cloned();
        Masks {
            koikatsu: slot("_AlphaMask"),
            top: slot("_Cloth_alpha"),
            bottom: slot("_Cloth_alpha_bot"),
        }
    }

    fn hidden(&self, uv: Vec2) -> Hidden {
        let mut out = [0.0; 4];
        if let Some(mask) = &self.koikatsu {
            let [r, g, ..] = at(mask, uv);
            out = [1.0 - r, 1.0 - g, 0.0, 0.0];
        }
        let sample = |mask: &Option<TexSlot>| mask.as_ref().map_or([0.0; 4], |m| at(m, uv));
        let ([r, g, b, _], [r2, g2, b2, _]) = (sample(&self.top), sample(&self.bottom));
        for (out, more) in out.iter_mut().zip([r.max(b2), g, b.max(r2), g2]) {
            *out = out.max(more);
        }
        out
    }

    /// Hides the same skin of the other body, whose material is `skin`, as
    /// far as `kinds` (a top, a bottom) are worn from here.
    pub fn put_on(&self, skin: &mut MaterialInst, way: &Way, kinds: [bool; 2]) {
        let [top, bottom] = kinds;
        if !(top || bottom) || self.koikatsu.is_none() && self.top.is_none() && self.bottom.is_none() {
            return;
        }
        let layout = layout(way);
        let own = Masks::of(skin);
        let hidden: Vec<Hidden> = (0..SIZE * SIZE)
            .into_par_iter()
            .map(|i| {
                let uv = (Vec2::new((i % SIZE) as f32, (i / SIZE) as f32) + 0.5) / SIZE as f32;
                let mut out = own.hidden(uv);
                let theirs = layout[i].map_or([0.0; 4], |uv| self.hidden(uv));
                if top {
                    out[..2].copy_from_slice(&theirs[..2]);
                }
                if bottom {
                    out[2..].copy_from_slice(&theirs[2..]);
                }
                out
            })
            .collect();
        let mut set = |name: &str, of: &dyn Fn(&Hidden) -> [f32; 4]| {
            let bytes = |h| of(h).map(|v| (v * 255.0).round() as u8);
            let image = Image {
                name: "clothes_mask".into(),
                width: SIZE as u32,
                height: SIZE as u32,
                rgba: hidden.iter().flat_map(bytes).collect(),
                srgb: false,
                repeat: true,
                one_level: false,
                blocks: None,
            };
            let slot = TexSlot {
                image: Arc::new(image),
                scale: [1.0; 2],
                offset: [0.0; 2],
            };
            skin.textures.insert(name.into(), slot);
        };
        if crate::clothes_state::masks_by_state(&skin.shader) {
            set("_Cloth_alpha", &|h| [h[0], h[1], 0.0, 1.0]);
            set("_Cloth_alpha_bot", &|h| [h[2], h[3], 0.0, 1.0]);
        } else {
            set("_AlphaMask", &|h| h.map(|v| 1.0 - v));
            for name in ["_alpha_a", "_alpha_b", "_alpha_c", "_alpha_d"] {
                skin.floats.insert(name.into(), 1.0);
            }
        }
    }
}

/// Where in the one body's skin each texel of the other's is.
fn layout(way: &Way) -> Vec<Option<Vec2>> {
    /// How far apart the skins may be.
    const APART: f32 = 0.03;
    let Way { from, to, .. } = way;
    let brought: Vec<Vec3> = from.points.iter().zip(&way.moves).map(|(p, m)| *p + *m).collect();
    let near = Grid::of(&brought);
    let texels = (0..to.triangles.len() / 3).into_par_iter().flat_map_iter(|t| {
        let own = to.corners(t);
        let points = own.map(|v| to.points[v]);
        let uvs = own.map(|v| to.uvs[v] * SIZE as f32 - 0.5);
        let facing = own.iter().map(|v| to.normals[*v]).sum::<Vec3>().normalize_or_zero();
        let middle = points.iter().sum::<Vec3>() / 3.0;
        let wide = points.iter().map(|p| p.distance(middle)).fold(0.0, f32::max) + APART;
        let mut found = Vec::new();
        near.around(middle, wide, |v| {
            if brought[v].distance(middle) < wide && from.normals[v].dot(facing) > 0.2 {
                found.push(v);
            }
        });
        let (low, high) = (uvs[0].min(uvs[1]).min(uvs[2]), uvs[0].max(uvs[1]).max(uvs[2]));
        let (low, high) = (
            (low - 1.0).floor().max(Vec2::ZERO),
            (high + 1.0).min(Vec2::splat(SIZE as f32 - 1.0)),
        );
        let turn = (uvs[1] - uvs[0]).perp_dot(uvs[2] - uvs[0]);
        let mut out = Vec::new();
        if found.is_empty() || turn.abs() < 1e-9 {
            return out.into_iter();
        }
        for y in low.y as usize..=high.y as usize {
            for x in low.x as usize..=high.x as usize {
                let p = Vec2::new(x as f32, y as f32);
                let v = (p - uvs[0]).perp_dot(uvs[2] - uvs[0]) / turn;
                let w = (uvs[1] - uvs[0]).perp_dot(p - uvs[0]) / turn;
                let shares = [1.0 - v - w, v, w];
                if shares.iter().any(|s| *s < -0.02) {
                    continue;
                }
                let at: Vec3 = points.iter().zip(shares).map(|(p, s)| *p * s).sum();
                let nearest = found.iter().min_by(|a, b| {
                    brought[**a]
                        .distance_squared(at)
                        .total_cmp(&brought[**b].distance_squared(at))
                });
                let spots = from.beside[*nearest.unwrap()].iter().map(|t| {
                    let c = from.corners(*t);
                    let (shares, far) = nearest_on(c.map(|v| brought[v]), at);
                    let uv: Vec2 = c.iter().zip(shares).map(|(v, s)| from.uvs[*v] * s).sum();
                    (uv, far)
                });
                out.extend(
                    spots
                        .min_by(|a, b| a.1.total_cmp(&b.1))
                        .map(|(uv, _)| (y * SIZE + x, uv)),
                );
            }
        }
        out.into_iter()
    });
    let mut layout = vec![None; SIZE * SIZE];
    for (texel, uv) in texels.collect::<Vec<_>>() {
        layout[texel] = Some(uv);
    }
    // Drawing blends the texels past the edge of each piece in.
    for _ in 0..4 {
        let before = layout.clone();
        for (i, texel) in layout.iter_mut().enumerate().filter(|(_, t)| t.is_none()) {
            let beside = [i.wrapping_sub(1), i + 1, i.wrapping_sub(SIZE), i + SIZE];
            *texel = beside.into_iter().find_map(|b| *before.get(b)?);
        }
    }
    layout
}
