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
    let reach = match set.softness {
        Softness::Hard => 1.0,
        Softness::Low => 1.5,
        Softness::Medium => 2.5,
        Softness::High => 3.5,
    };
    [-set.depth_bias * texel * reach, -set.normal_bias * texel * reach]
}

/// What `ac_main_shadow` reads. It lies in the place of the lamps' shadow
/// matrices, which AiComi's shaders do not read, so it has their size.
#[repr(C)]
#[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)]
pub struct Uniform {
    world_to_shadow: [[f32; 16]; CASCADES],
    /// Centre and squared radius of each cascade's sphere.
    spheres: [[f32; 4]; CASCADES],
    unused: [[f32; 16]; 7],
    /// Shadow strength, softness, one over the map's side, the side.
    params: [f32; 4],
    unused_texel: [[f32; 4]; 2],
}

pub fn uniform(splits: &[Option<Split>; CASCADES], set: &Settings, strength: f32, side: u32) -> Uniform {
    let mut u: Uniform = bytemuck::Zeroable::zeroed();
    for (i, split) in splits.iter().enumerate() {
        // A cascade that was not drawn keeps an empty sphere.
        let Some(s) = split else { continue };
        let matrix: Mat4 = crate::shadow::world_to_shadow(s.cascade.view_proj, i);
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
            std::mem::size_of::<Uniform>(),
            std::mem::size_of::<crate::lamp_shadow::LampShadowUniform>()
        );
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
