// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The directional light's shadows on AiComi's materials, the way the game
//! makes them: Unity 2022.3 with the Universal Render Pipeline. Its shaders
//! compare each pixel's own place with the shadow map, where Koikatsu's read
//! a mask made from the camera's depth (`shadow.rs`), and the cascades are
//! spheres around the view's slices instead of boxes around the receivers.
//!
//! Taken from the game's files: the pipeline asset and the light of the
//! character maker (`level5`), the filters in the AC/... pixel programs
//! (`ac_main_shadow` in `aicomi.wgsl`), URP 14's `ShadowUtils`, and the
//! engine code in `UnityPlayer.dll` (2022.3.55f1, read as x86-64
//! disassembly). The functions that follow engine code name the address
//! they were read at. The rule was checked against the four split spheres
//! of a capture: with that frame's field of view, the one number the capture
//! does not hold, it gives all eight values to two micrometres.

use crate::shadow::{fit_cascade, Cascade, View, CASCADES};
use crate::{Falloff, Lamp, MAX_LAMPS};
use glam::{Mat4, Vec3, Vec4};

/// How soft the shadow's edge is (URP's `SoftShadowQuality`, the second
/// number of `_MainLightShadowParams`).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Softness {
    /// One comparison.
    Hard = 0,
    /// Four comparisons half a texel around.
    Low = 1,
    /// A tent five texels wide.
    Medium = 2,
    /// A tent seven texels wide.
    #[default]
    High = 3,
}

/// The defaults are the character maker's: its light takes its biases from
/// the pipeline asset and its softness, High, from its own settings.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Settings {
    pub softness: Softness,
    /// The asset's shadow distance.
    pub distance: f32,
    /// The asset's `m_Cascade4Split`.
    pub cascade_splits: [f32; 3],
    /// The asset's depth and normal bias, in texels.
    pub depth_bias: f32,
    pub normal_bias: f32,
    /// `Light.shadowNearPlane`.
    pub near_plane: f32,
    /// Side of the shadow map, two cascades across.
    pub resolution: u32,
    /// Near and far plane of the game's camera.
    pub camera_near: f32,
    pub camera_far: f32,
    /// Tiles of the lamps' shadow map that lamps take which light the room
    /// alone: the more there are, the smaller each is.
    pub other_lamp_tiles: u32,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            softness: Softness::High,
            distance: 60.0,
            cascade_splits: [0.05, 0.15, 0.45],
            depth_bias: 0.3,
            normal_bias: 0.1,
            near_plane: 0.1,
            resolution: 4096,
            camera_near: 0.01,
            camera_far: 1000.0,
            other_lamp_tiles: 0,
        }
    }
}

/// Square of the length of the ray to the far plane's corner, for a far
/// plane one unit away.
fn corner_ray2(view: &View) -> f32 {
    let tan = (view.fov_y_deg.to_radians() * 0.5).tan();
    1.0 + tan * tan * (1.0 + view.aspect * view.aspect)
}

/// How much of the shadow distance the cascades cover (0x1805410ad to
/// 0x1805411b1): the engine keeps the far corners inside a sphere of that
/// radius around a point moved forwards, the more the narrower the view.
fn distance_scale(view: &View) -> f32 {
    let q2 = corner_ray2(view);
    // 0x1803c2800.
    let ahead = 0.4 * (1.0 - view.fov_y_deg / 180.0).clamp(0.0, 1.0);
    ((q2 * (1.0 - 2.0 * ahead) + ahead * ahead).max(0.0).sqrt() + ahead) / q2
}

/// View depth where each cascade starts and ends (0x180540bc0 and
/// 0x1805411b5 to 0x180541249).
pub fn cascade_ranges(view: &View, set: &Settings) -> [(f32, f32); CASCADES] {
    let (near, far) = (set.camera_near, set.camera_far);
    let reach = (set.distance - near) * distance_scale(view) / (far - near);
    let at = |f: f32| near + reach * f * (far - near);
    let [a, b, c] = set.cascade_splits.map(at);
    [(at(0.0), a), (a, b), (b, c), (c, at(1.0))]
}

/// The sphere around a slice of the view, as its centre's depth and its
/// radius (0x180450260): around the far plane's corners when it holds the
/// near ones, else through all eight.
pub fn split_sphere(view: &View, (near, far): (f32, f32)) -> (f32, f32) {
    let q2 = corner_ray2(view);
    let center = ((near + far) * 0.5 * q2).min(far);
    let side2 = far * far * (q2 - 1.0);
    (center, ((far - center) * (far - center) + side2).sqrt())
}

/// A cascade and the sphere it covers: a pixel takes the first cascade
/// whose sphere it is in.
#[derive(Debug, Clone, Copy)]
pub struct Split {
    pub cascade: Cascade,
    pub center: Vec3,
    pub radius: f32,
}

/// The four cascades. A sphere's projection is fitted as a box's is in
/// Unity 5.6 (0x1805414b0 to 0x18054187c do the same steps), and `tile` is
/// the side of a cascade's part of the map.
pub fn splits(view: &View, to_light: Vec3, set: &Settings, tile: u32) -> [Option<Split>; CASCADES] {
    let light = crate::shadow::light_view(to_light);
    let to_world = light.inverse();
    cascade_ranges(view, set).map(|range| {
        let (depth, radius) = split_sphere(view, range);
        let center = view.eye + view.forward * depth;
        let ends = [Vec3::X, Vec3::Y, Vec3::Z].map(|axis| to_world.transform_vector3(axis * radius));
        let points: Vec<Vec3> = ends.iter().flat_map(|e| [center + *e, center - *e]).collect();
        let cascade = fit_cascade(&points, light, set.near_plane, [tile, tile], true)?;
        Some(Split {
            cascade,
            center,
            radius,
        })
    })
}

/// How far a caster's vertices move along the way to the light and along
/// their normals (`_ShadowBias`, URP's `ShadowUtils.GetShadowBias`): the
/// asset's biases times a texel, times the filter's reach.
pub fn caster_bias(set: &Settings, texel: f32) -> [f32; 2] {
    let reach = filter_reach(set.softness);
    [-set.depth_bias * texel * reach, -set.normal_bias * texel * reach]
}

fn filter_reach(softness: Softness) -> f32 {
    match softness {
        Softness::Hard => 1.0,
        Softness::Low => 1.5,
        Softness::Medium => 2.5,
        Softness::High => 3.5,
    }
}

/// The softness of a lamp's shadow, the pipeline asset's
/// (`m_SoftShadowQuality`): no lamp of the game's rooms sets its own.
const LAMP_SOFTNESS: Softness = Softness::Medium;
/// The side of a lamp's tile while all fit: the asset's high tier, which
/// the lamps of the rooms ask for, of a map 4096 wide.
const LAMP_TILE: u32 = 2048;
/// Tiles a lamp takes at most, the sides of a cube.
const FACES: usize = 6;
/// What Renkatsu's own lamps have for `Light.shadowNearPlane`.
const LAMP_NEAR: f32 = 0.05;

/// One view from a lamp.
#[derive(Debug, Clone, Copy)]
pub struct LampTile {
    pub view_proj: Mat4,
    /// Where its tile starts in the shadow map, in texels.
    pub origin: [u32; 2],
    /// A point or spot lamp's place, or the unit vector to a directional
    /// lamp.
    pub light: [f32; 3],
    pub punctual: bool,
    /// As `caster_bias` gives them.
    pub bias: [f32; 2],
}

/// The views of the lamps that cast shadows.
#[derive(Debug, Clone, Default)]
pub struct LampTiles {
    /// The side of each tile in texels.
    pub side: u32,
    pub tiles: Vec<LampTile>,
    /// By the lamp's slot: its first tile, and its number of tiles.
    pub slots: [[usize; 2]; MAX_LAMPS],
}

/// The side of the lamps' tiles when `count` have to fit a map of `atlas`:
/// halved until they do (URP's `AdditionalLightsShadowCasterPass`).
fn lamp_tile_side(count: u32, atlas: u32) -> u32 {
    let mut side = LAMP_TILE.min(atlas);
    while side > 1 && (atlas / side).pow(2) < count {
        side /= 2;
    }
    side
}

/// How much wider than a right angle a point lamp's views are, in degrees,
/// so that the filter finds what it needs at a cube's edges
/// (`GetPointLightShadowFrustumFovBiasInDegrees`, with soft shadows).
fn point_margin(side: u32) -> f32 {
    match side {
        0..=32 => 18.55 + 9.35,
        33..=64 => 8.63 + 4.07,
        65..=128 => 4.13 + 1.77,
        129..=256 => 2.03 + 0.85,
        257..=512 => 1.0 + 0.39,
        513..=1024 => 0.5 + 0.17,
        _ => 0.25 + 0.074,
    }
}

/// The views of every lamp that casts shadows, and their tiles in the half
/// of the map below the cascades, which is `atlas` texels wide. A
/// directional lamp casts none in the game's pipeline; one of Renkatsu's
/// does, with the cascades the other characters see, fitted to `sight`.
pub fn lamp_tiles(lamps: &[Lamp], set: &Settings, atlas: u32, sight: &View) -> LampTiles {
    let mut out = LampTiles::default();
    let views = |lamp: &Lamp| match (lamp.at, lamp.spot_angle) {
        (None, _) => 3,
        (_, Some(_)) => 1,
        _ => FACES,
    };
    let casting: Vec<(usize, &Lamp)> = lamps
        .iter()
        .filter_map(|l| Some((usize::from(l.shadow?), l)))
        .filter(|(slot, _)| *slot < MAX_LAMPS)
        .collect();
    let count: usize = casting.iter().map(|(_, l)| views(l)).sum();
    out.side = lamp_tile_side(count as u32 + set.other_lamp_tiles, atlas);
    let side = out.side as f32;
    let reach = filter_reach(LAMP_SOFTNESS);
    for (slot, lamp) in casting {
        let first = out.tiles.len();
        out.slots[slot] = [first, views(lamp)];
        let (near, bias) = match lamp.falloff {
            Falloff::Square { near, bias, .. } => (near, bias),
            Falloff::Range => (LAMP_NEAR, None),
        };
        let [depth_bias, normal_bias] = bias.unwrap_or([set.depth_bias, set.normal_bias]);
        let far = lamp.range.max(near * 2.0);
        // ShadowUtils.GetShadowBias: a texel at the end of the lamp's
        // range, of half a view's width for a point or spot. A point lamp's
        // casters do not move along their normals.
        let (projections, light): (Vec<(Mat4, f32)>, [f32; 3]) = match (lamp.at, lamp.spot_angle) {
            (None, _) => {
                let views = crate::lamp_shadow::views(lamp, sight);
                let width = |v: &Mat4| 2.0 / Vec3::new(v.x_axis.x, v.y_axis.x, v.z_axis.x).length();
                let d = Vec3::from(lamp.dir).normalize_or(Vec3::Y);
                (views.iter().map(|v| (*v, width(v))).collect(), d.to_array())
            }
            (Some(at), spot) => {
                let fov = spot.map_or(90.0 + point_margin(out.side), |a| a.clamp(1.0, 179.0));
                let project = Mat4::perspective_lh(fov.to_radians(), 1.0, near, far);
                let width = (fov.to_radians() * 0.5).tan() * lamp.range;
                let ways = match spot {
                    Some(_) => vec![Vec3::from(lamp.dir).normalize_or(Vec3::NEG_Y)],
                    None => vec![Vec3::X, Vec3::NEG_X, Vec3::Y, Vec3::NEG_Y, Vec3::Z, Vec3::NEG_Z],
                };
                let look = |way: Vec3| {
                    let up = if way.y.abs() > 0.99 { Vec3::Z } else { Vec3::Y };
                    (project * Mat4::look_to_lh(Vec3::from(at), way, up), width)
                };
                (ways.into_iter().map(look).collect(), at)
            }
        };
        let point = lamp.at.is_some() && lamp.spot_angle.is_none();
        for (view_proj, width) in projections {
            let tile = out.tiles.len() as u32;
            let columns = atlas / out.side;
            let texel = width / side * reach;
            out.tiles.push(LampTile {
                view_proj,
                origin: [tile % columns * out.side, atlas + tile / columns * out.side],
                light,
                punctual: lamp.at.is_some(),
                bias: [-depth_bias * texel, if point { 0.0 } else { -normal_bias * texel }],
            });
        }
    }
    out
}

/// What `ac_main_shadow` and `ac_lamp_shadow` read. The first part lies in
/// the place of the lamps' shadow matrices, which AiComi's shaders do not
/// read, so it has their size.
#[repr(C)]
#[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)]
pub struct Uniform {
    world_to_shadow: [[f32; 16]; CASCADES],
    /// Centre and squared radius of each cascade's sphere.
    spheres: [[f32; 4]; CASCADES],
    unused: [[f32; 16]; 7],
    /// Shadow strength, softness, one over the map's side, the side.
    params: [f32; 4],
    /// One over the map's width and height, then the two.
    size: [f32; 4],
    unused_texel: [f32; 4],
    /// World to shadow map of each of the lamps' tiles.
    lamp_tiles: [[f32; 16]; MAX_LAMPS * FACES],
    /// By slot: the first tile, how many there are, the softness, the side
    /// of a tile.
    lamp_slots: [[f32; 4]; MAX_LAMPS],
}

pub fn uniform(
    splits: &[Option<Split>; CASCADES],
    lamps: &LampTiles,
    set: &Settings,
    strength: f32,
    [side, height]: [u32; 2],
) -> Uniform {
    // The cascades take the map's upper part.
    let part = Mat4::from_scale(Vec3::new(1.0, side as f32 / height as f32, 1.0));
    let mut u: Uniform = bytemuck::Zeroable::zeroed();
    for (i, split) in splits.iter().enumerate() {
        // A cascade that was not drawn keeps an empty sphere.
        let Some(s) = split else { continue };
        let matrix: Mat4 = part * crate::shadow::world_to_shadow(s.cascade.view_proj, i);
        u.world_to_shadow[i] = matrix.to_cols_array();
        let sphere: Vec4 = s.center.extend(s.radius * s.radius);
        u.spheres[i] = sphere.to_array();
    }
    u.params = [
        strength.clamp(0.0, 1.0),
        set.softness as u32 as f32,
        1.0 / side as f32,
        side as f32,
    ];
    let [w, h] = [side as f32, height as f32];
    u.size = [1.0 / w, 1.0 / h, w, h];
    for (matrix, tile) in u.lamp_tiles.iter_mut().zip(&lamps.tiles) {
        let half = Vec3::new(lamps.side as f32 / w, lamps.side as f32 / h, 1.0) * Vec3::new(0.5, 0.5, 1.0);
        let start = Vec3::new(tile.origin[0] as f32 / w, tile.origin[1] as f32 / h, 0.0);
        let place = Mat4::from_translation(start + Vec3::new(half.x, half.y, 0.0))
            * Mat4::from_scale(Vec3::new(half.x, -half.y, 1.0));
        *matrix = (place * tile.view_proj).to_cols_array();
    }
    for (row, [first, count]) in u.lamp_slots.iter_mut().zip(lamps.slots) {
        *row = [
            first as f32,
            count as f32,
            LAMP_SOFTNESS as u32 as f32,
            lamps.side as f32,
        ];
    }
    u
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The split spheres (`_CascadeShadowSplitSpheres0` to `3`) of a capture
    /// in the maker's room: a camera 45 degrees high looking along -Z.
    #[test]
    fn cascades_meet_the_captured_spheres() {
        let captured = [
            (-0.809_959_9, 1.603_442_7),
            (-5.612_988, 4.035_69),
            (-18.421_059, 12.099_359),
            (-45.638_214, 25.894_842),
        ];
        let view = View {
            eye: Vec3::new(0.0, 0.0, 0.803_475),
            forward: Vec3::NEG_Z,
            up: Vec3::Y,
            fov_y_deg: 45.0,
            aspect: 900.0 / 1400.0,
        };
        let set = Settings::default();
        for (range, (z, r)) in cascade_ranges(&view, &set).into_iter().zip(captured) {
            let (depth, radius) = split_sphere(&view, range);
            // The camera's field of view of that frame is known to a few
            // degrees only, which leaves two parts in a thousand.
            assert!((view.eye.z - depth - z).abs() < 0.002 * z.abs() + 0.001, "{depth} {z}");
            assert!((radius - r).abs() < 0.002 * r, "{radius} {r}");
        }
    }

    #[test]
    fn the_uniform_takes_the_lamps_place() {
        assert_eq!(
            std::mem::offset_of!(Uniform, lamp_tiles),
            std::mem::size_of::<crate::lamp_shadow::LampShadowUniform>()
        );
    }

    /// The bedroom's lamps ask for 19 to 27 tiles of 2048.
    #[test]
    fn lamp_tiles_shrink_until_all_fit() {
        for (count, side) in [
            (1, 2048),
            (4, 2048),
            (5, 1024),
            (16, 1024),
            (17, 512),
            (27, 512),
            (65, 256),
        ] {
            assert_eq!(lamp_tile_side(count, 4096), side, "{count}");
        }
    }

    #[test]
    fn a_lamps_views_are_side_by_side_below_the_cascades() {
        let lamp = |spot_angle, slot| Lamp {
            at: Some([0.0, 2.7, 0.0]),
            dir: [0.0, -1.0, 0.0],
            color: [1.0; 3],
            intensity: 1.0,
            range: 24.44,
            spot_angle,
            falloff: Falloff::Square {
                inner: 0.0,
                near: 0.26,
                bias: None,
            },
            shadow: Some(slot),
        };
        let sight = View {
            eye: Vec3::ZERO,
            forward: Vec3::Z,
            up: Vec3::Y,
            fov_y_deg: 45.0,
            aspect: 1.0,
        };
        let set = Settings::default();
        let out = lamp_tiles(&[lamp(None, 0), lamp(Some(48.0), 1)], &set, 4096, &sight);
        assert_eq!((out.side, out.tiles.len()), (1024, 7));
        assert_eq!((out.slots[0], out.slots[1]), ([0, 6], [6, 1]));
        assert_eq!(out.tiles[6].origin, [2048, 4096 + 1024]);
        // A point lamp's casters do not move along their normals.
        assert_eq!(out.tiles[0].bias[1], 0.0);
        assert!(out.tiles[6].bias[1] < 0.0);
        // What is under the lamp is in the middle of its fourth view.
        let u = uniform(&[None; CASCADES], &out, &set, 1.0, [4096, 8192]);
        let at = Mat4::from_cols_array(&u.lamp_tiles[3]).project_point3(Vec3::new(0.0, 1.0, 0.0));
        assert!((at.x * 4096.0 - (3.0 * 1024.0 + 512.0)).abs() < 0.01, "{at}");
        assert!((at.y * 8192.0 - (4096.0 + 512.0)).abs() < 0.01, "{at}");
    }

    #[test]
    fn a_wide_view_is_held_by_its_far_plane() {
        let view = View {
            eye: Vec3::ZERO,
            forward: Vec3::Z,
            up: Vec3::Y,
            fov_y_deg: 120.0,
            aspect: 1.0,
        };
        let (center, radius) = split_sphere(&view, (9.0, 10.0));
        assert_eq!(center, 10.0);
        assert!((radius - 10.0 * 6f32.sqrt()).abs() < 1e-3);
    }

    #[test]
    fn biases_grow_with_the_filter() {
        let set = Settings::default();
        let [depth, normal] = caster_bias(&set, 0.002);
        assert!((depth + 0.0021).abs() < 1e-7 && (normal + 0.0007).abs() < 1e-7);
    }
}
