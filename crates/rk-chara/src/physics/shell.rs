// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Body shells: what the cloth net and the vertices on it collide with.
//! Renkatsu's own, not the game's.
//!
//! A shell is a bone's line with the body's thickness around it measured
//! from the body mesh itself: at a few places along the line, in every
//! direction round it, how far the skin is. A capsule takes one radius
//! all round, so cloth hovers over the flat of a thigh and a leg pokes
//! through at its widest; a shell follows the skin to within its grid.
//! It is a small table per bone that moves rigidly with it, which a
//! compute shader reads as easily as this does.
//!
//! The pelvis is one shell round the line up through the hips, which
//! takes in the buttocks and the belly. The feet take in the shoes worn
//! when the shells are fitted. The arms and hands are shells too, marked
//! as being outside the skirt.

use super::{position, world};
use crate::scene::{Part, RendererInst, Scene, Skinning};
use glam::{Mat3, Mat4, Vec3, Vec3A};
use rayon::prelude::*;
use std::collections::HashMap;
use std::sync::{Arc, LazyLock};

/// Directions round a shell's line.
pub const ANGLES: usize = 24;
const TURN: f32 = std::f32::consts::TAU / ANGLES as f32;
/// The furthest the skin is looked for from a limb's line and from the
/// line through the hips.
const LIMB_REACH: f32 = 0.2;
const PELVIS_REACH: f32 = 0.3;
/// How far down the thigh its shell starts, as a share of its length.
const HIP: f32 = 0.12;
/// The most a direction's thickness is of the middle one of its ring.
const WIDEST: f32 = 2.5;
/// How far below the hip joints the pelvis shell starts, as a share of
/// the distance between them: the crotch.
const CROTCH: f32 = 0.35;

/// A shell in the space of `node`.
#[derive(Debug, Clone)]
pub struct Shell {
    pub node: usize,
    pub a: Vec3,
    pub b: Vec3,
    /// Two directions across the line; angles are counted from the first
    /// towards the second.
    pub e1: Vec3,
    pub e2: Vec3,
    pub stations: usize,
    /// The skin's distance from the line, `ANGLES` per station from `a`
    /// to `b`.
    pub radii: Arc<[f32]>,
    /// Whether each end is closed by a round cap.
    pub caps: [bool; 2],
    /// An arm or a hand, which is outside the skirt; the rest is inside.
    pub outside: bool,
}

/// A shell in the world.
#[derive(Debug, Clone)]
pub struct WorldShell {
    a: Vec3,
    axis: Vec3,
    len2: f32,
    e1: Vec3,
    e2: Vec3,
    scale: f32,
    stations: usize,
    radii: Arc<[f32]>,
    caps: [bool; 2],
    /// The middle thickness at each end.
    ends: [f32; 2],
    pub outside: bool,
    /// A ball that holds it.
    centre: Vec3,
    reach: f32,
}

impl Shell {
    /// The middle thickness at each end, in its own space.
    pub fn ends(&self) -> [f32; 2] {
        let middle = |ring: &[f32]| {
            let mut ring = ring.to_vec();
            ring.sort_by(f32::total_cmp);
            ring[ring.len() / 2]
        };
        [
            middle(&self.radii[..ANGLES]),
            middle(&self.radii[self.radii.len() - ANGLES..]),
        ]
    }

    pub fn in_world(&self, m: &Mat4) -> WorldShell {
        let (a, b) = (m.transform_point3(self.a), m.transform_point3(self.b));
        let scale = m.x_axis.truncate().length();
        let widest = self.radii.iter().copied().fold(0.0, f32::max) * scale;
        WorldShell {
            a,
            axis: b - a,
            len2: (b - a).length_squared().max(1e-12),
            e1: m.transform_vector3(self.e1).normalize_or_zero(),
            e2: m.transform_vector3(self.e2).normalize_or_zero(),
            scale,
            stations: self.stations,
            radii: self.radii.clone(),
            caps: self.caps,
            ends: self.ends(),
            outside: self.outside,
            centre: (a + b) * 0.5,
            reach: (b - a).length() * 0.5 + widest,
        }
    }
}

impl WorldShell {
    /// Its middle.
    pub fn centre(&self) -> Vec3 {
        self.centre
    }

    /// The way its line runs.
    pub(super) fn way(&self) -> Vec3 {
        self.axis.normalize_or_zero()
    }

    /// Points of its surface, for drawing it.
    pub fn surface(&self) -> Vec<Vec3> {
        let mut out = Vec::new();
        for s in 0..self.stations {
            let t = s as f32 / (self.stations - 1) as f32;
            for k in 0..ANGLES {
                let angle = k as f32 / ANGLES as f32 * std::f32::consts::TAU;
                let dir = self.e1 * angle.cos() + self.e2 * angle.sin();
                out.push(self.a + self.axis * t + dir * self.radius(t, angle));
            }
        }
        out
    }

    /// The lowest and highest corner of a box that holds it.
    pub fn bounds(&self) -> (Vec3, Vec3) {
        (
            self.centre - Vec3::splat(self.reach),
            self.centre + Vec3::splat(self.reach),
        )
    }

    /// The skin's distance from the line `t` of the way along it, in the
    /// direction at `angle` round it.
    pub(super) fn radius(&self, t: f32, angle: f32) -> f32 {
        let s = t.clamp(0.0, 1.0) * (self.stations - 1) as f32;
        let s0 = (s as usize).min(self.stations - 1);
        let s1 = (s0 + 1).min(self.stations - 1);
        let fs = s - s0 as f32;
        let turn = angle.rem_euclid(std::f32::consts::TAU) / std::f32::consts::TAU * ANGLES as f32;
        let a0 = (turn as usize) % ANGLES;
        let a1 = (a0 + 1) % ANGLES;
        let fa = turn - turn.floor();
        let at = |s: usize, a: usize| self.radii[s * ANGLES + a];
        let near = at(s0, a0) + (at(s0, a1) - at(s0, a0)) * fa;
        let far = at(s1, a0) + (at(s1, a1) - at(s1, a0)) * fa;
        (near + (far - near) * fs) * self.scale
    }

    /// Whether `p` is inside the shell grown by `gap` (shrunk by a
    /// negative one): the point of the line it is measured from, the
    /// direction from there to `p`, its distance and the skin's with the
    /// gap.
    pub fn inside(&self, p: Vec3, gap: f32) -> Option<(Vec3, Vec3, f32, f32)> {
        if (p - self.centre).length_squared() > (self.reach + gap.max(0.0)).powi(2) {
            return None;
        }
        let t = (p - self.a).dot(self.axis) / self.len2;
        if (t < 0.0 && !self.caps[0]) || (t > 1.0 && !self.caps[1]) {
            return None;
        }
        let beyond = !(0.0..=1.0).contains(&t);
        let t = t.clamp(0.0, 1.0);
        let on = self.a + self.axis * t;
        let off = p - on;
        let dist = off.length();
        if dist < 1e-6 {
            return None;
        }
        // Past an end the shell is a ball of the end's middle thickness:
        // a joint's own shape does not turn with either of its limbs.
        let r = if beyond {
            self.ends[usize::from(t > 0.5)] * self.scale
        } else {
            self.radius(t, off.dot(self.e2).atan2(off.dot(self.e1)))
        } + gap;
        (dist < r).then_some((on, off / dist, dist, r))
    }

    /// Pushes `p` out of the shell grown by `gap`, straight away from
    /// its line. Returns the direction and how far it was pushed.
    pub fn push_out(&self, p: &mut Vec3, gap: f32) -> Option<(Vec3, f32)> {
        let (_, dir, dist, r) = self.inside(*p, gap)?;
        *p += dir * (r - dist);
        Some((dir, r - dist))
    }

    /// Pushes `p` out of the shell grown by `gap` along `way`, a unit
    /// direction: for an arm on the outside of the cloth, which the cloth
    /// leaves on the body's side wherever in the arm it is.
    pub fn push_along(&self, p: &mut Vec3, gap: f32, way: Vec3) -> Option<(Vec3, f32)> {
        let (on, _, dist, r) = self.inside(*p, gap)?;
        let off = *p - on;
        let along = off.dot(way);
        // |off + way s| = r, the root on the side `way` points to.
        let s = -along + (along * along + r * r - dist * dist).max(0.0).sqrt();
        *p += way * s;
        Some((way, s))
    }

    /// The way from `p` to the shell's line, and how far `p` is from
    /// the skin on that way (less than zero inside it).
    pub fn towards(&self, p: Vec3) -> Option<(Vec3, f32)> {
        let t = ((p - self.a).dot(self.axis) / self.len2).clamp(0.0, 1.0);
        let off = self.a + self.axis * t - p;
        let dist = off.length();
        if dist < 1e-6 {
            return None;
        }
        let r = self.radius(t, (-off).dot(self.e2).atan2((-off).dot(self.e1)));
        Some((off / dist, dist - r))
    }

    /// How deep `p` is inside the shell grown by `gap`, or zero.
    pub fn depth(&self, p: Vec3, gap: f32) -> f32 {
        self.inside(p, gap).map_or(0.0, |(_, _, dist, r)| r - dist)
    }
}

/// Where the ray from `o` along the unit `d` meets the triangle, as the
/// distance along it (Moeller and Trumbore), either face.
pub(super) fn ray_triangle(o: Vec3, d: Vec3, [a, b, c]: [Vec3; 3]) -> Option<f32> {
    let (e1, e2) = (b - a, c - a);
    let h = d.cross(e2);
    let det = e1.dot(h);
    if det.abs() < 1e-12 {
        return None;
    }
    let inv = 1.0 / det;
    let s = o - a;
    let u = s.dot(h) * inv;
    if !(0.0..=1.0).contains(&u) {
        return None;
    }
    let q = s.cross(e1);
    let v = d.dot(q) * inv;
    if v < 0.0 || u + v > 1.0 {
        return None;
    }
    let t = e2.dot(q) * inv;
    (t > 1e-5).then_some(t)
}

/// Which hit of a ray is the skin.
#[derive(Clone, Copy, PartialEq)]
pub(super) enum Take {
    /// The first: the line is inside the limb.
    First,
    /// The last within reach: the line may be outside the body.
    Last,
}

/// Measures a shell round the world line `a b` from `skin`, and from
/// `over` (shoes) where that is further out. `across` is a direction not
/// along the line, which angles are counted from.
#[allow(clippy::too_many_arguments)]
pub(super) fn measure(
    a: Vec3,
    b: Vec3,
    across: Vec3,
    stations: usize,
    skin: &[[Vec3; 3]],
    over: &[[Vec3; 3]],
    take: Take,
    reach: f32,
) -> Option<(Vec3, Vec3, Vec<f32>)> {
    let axis = (b - a).normalize_or_zero();
    let e1 = (across - axis * across.dot(axis)).normalize_or_zero();
    if axis == Vec3::ZERO || e1 == Vec3::ZERO {
        return None;
    }
    let e2 = axis.cross(e1);
    // Only the triangles near the line.
    let near = |tris: &[[Vec3; 3]]| -> Vec<[Vec3; 3]> {
        let (lo, hi) = (a.min(b) - Vec3::splat(reach), a.max(b) + Vec3::splat(reach));
        tris.iter()
            .filter(|t| {
                let (tlo, thi) = (t[0].min(t[1]).min(t[2]), t[0].max(t[1]).max(t[2]));
                tlo.cmple(hi).all() && thi.cmpge(lo).all()
            })
            .copied()
            .collect()
    };
    let (skin, over) = (near(skin), near(over));
    let mut radii = vec![0.0f32; stations * ANGLES];
    for s in 0..stations {
        let o = a.lerp(b, s as f32 / (stations - 1) as f32);
        for k in 0..ANGLES {
            let angle = k as f32 / ANGLES as f32 * std::f32::consts::TAU;
            let d = e1 * angle.cos() + e2 * angle.sin();
            let hits = |tris: &[[Vec3; 3]], take: Take| -> f32 {
                let mut best = 0.0f32;
                for t in tris {
                    if let Some(at) = ray_triangle(o, d, *t).filter(|&at| at <= reach) {
                        best = match take {
                            Take::First if best > 0.0 => best.min(at),
                            _ => best.max(at),
                        };
                    }
                }
                best
            };
            radii[s * ANGLES + k] = hits(&skin, take).max(hits(&over, Take::Last));
        }
    }
    // A direction that met nothing takes the middle of its ring; a ring
    // that met nothing takes the ring before it.
    for s in 0..stations {
        let ring = &mut radii[s * ANGLES..(s + 1) * ANGLES];
        let mut met: Vec<f32> = ring.iter().copied().filter(|&r| r > 0.0).collect();
        if met.is_empty() {
            continue;
        }
        met.sort_by(f32::total_cmp);
        let middle = met[met.len() / 2];
        for r in ring.iter_mut() {
            // A ray that left through the far side of the trunk, or met
            // the other shoe, is no thickness of this limb.
            if *r <= 0.0 || *r > middle * WIDEST {
                *r = middle;
            }
        }
    }
    for s in 1..stations {
        if radii[s * ANGLES] <= 0.0 {
            radii.copy_within((s - 1) * ANGLES..s * ANGLES, s * ANGLES);
        }
    }
    for s in (0..stations - 1).rev() {
        if radii[s * ANGLES] <= 0.0 {
            radii.copy_within((s + 1) * ANGLES..(s + 2) * ANGLES, s * ANGLES);
        }
    }
    (radii[0] > 0.0).then_some((e1, e2, radii))
}

/// A measured shell put in the space of `node`.
#[allow(clippy::too_many_arguments)]
fn shell_of(
    scene: &Scene,
    node: usize,
    a: Vec3,
    b: Vec3,
    stations: usize,
    measured: (Vec3, Vec3, Vec<f32>),
    caps: [bool; 2],
    outside: bool,
) -> Shell {
    let m = world(scene, node);
    let inv = m.inverse();
    let scale = m.x_axis.truncate().length().max(f32::EPSILON);
    let (e1, e2, radii) = measured;
    Shell {
        node,
        a: inv.transform_point3(a),
        b: inv.transform_point3(b),
        e1: inv.transform_vector3(e1).normalize_or_zero(),
        e2: inv.transform_vector3(e2).normalize_or_zero(),
        stations,
        radii: radii.into_iter().map(|r| r / scale).collect(),
        caps,
        outside,
    }
}

/// The limbs' shells: the group of bones each belongs to, the joints it
/// runs between and how many places along it are measured.
const LIMBS: [(&str, &str, &str, usize); 6] = [
    ("cf_j_thigh00", "cf_j_thigh00", "cf_j_leg01", 6),
    ("cf_j_thigh00", "cf_j_leg01", "cf_j_leg03", 5),
    ("cf_j_thigh00", "cf_j_leg03", "cf_j_toes", 4),
    ("cf_j_arm00", "cf_j_arm00", "cf_j_forearm01", 4),
    ("cf_j_arm00", "cf_j_forearm01", "cf_j_hand", 4),
    ("cf_j_arm00", "cf_j_hand", "cf_j_middle03", 3),
];
/// Places up the pelvis shell.
const PELVIS_STATIONS: usize = 7;

/// How far past the ends of a shell's line, as a share of its length, and
/// how far from the thickness measured there, in metres, skin counts as
/// that shell's own (`Skin`).
const PAST: f32 = 0.2;
const OWN_SKIN: f32 = 0.02;
/// Skin that moved less than this, in metres, is not measured again.
const STILL: f32 = 2e-4;
/// The most the table is made thicker to take in a vertex, in metres. More
/// gives the cloth a ledge where it leaves the waistband.
const MORE: f32 = 0.003;

/// The skin the pelvis and the thighs were measured from. Bent, it moves
/// over the bones, a hip goes out and a buttock up, and a table that only
/// moves with its bone is up to 1.5 cm behind it: with this the same skin
/// is measured again in the pose of the moment.
#[derive(Debug, Clone)]
pub struct Skin {
    /// The body's bones, and what takes a vertex into each one's space.
    bones: Vec<(usize, Mat4)>,
    patches: Vec<Patch>,
    /// What the last measurement gave.
    radii: Arc<[f32]>,
}

/// One shell's skin, or the part of a garment a lid is measured from
/// (`lid.rs`).
#[derive(Debug, Clone)]
pub(super) struct Patch {
    /// The shell as it was fitted, and where its thicknesses start among
    /// those of all shells.
    pub shell: Shell,
    first: usize,
    /// The bones that move it (among `Skin::bones`).
    pub bones: Vec<usize>,
    /// Each vertex before posing, with its weights and which of `bones`
    /// they are for.
    vertices: Vec<(Vec3A, [f32; 4], [u16; 4])>,
    pub triangles: Vec<[u32; 3]>,
    /// The middle of the vertices and how far they are from it.
    middle: Vec3,
    reach: f32,
    /// Where the bones were at the last measurement, seen from the shell.
    pub last: Vec<Mat4>,
}

/// Where a vertex is, and where in the table.
pub(super) struct Place {
    pub at: Vec3,
    /// How far along the line, in heights, and between which two.
    pub up: f32,
    step: i32,
    /// Which way from the line, in directions from 0 to `ANGLES`.
    pub turn: f32,
}

/// Of its own: rayon's shared threads are busy for seconds while a card or
/// a map loads, and a frame would wait for them.
static THREADS: LazyLock<Option<rayon::ThreadPool>> = LazyLock::new(|| {
    let cores = std::thread::available_parallelism().map_or(1, |n| n.get());
    let threads = rayon::ThreadPoolBuilder::new().num_threads((cores / 2).clamp(1, 3));
    threads.thread_name(|n| format!("skin {n}")).build().ok()
});

impl Skin {
    /// The thicknesses of all shells, one after another, with the body as
    /// it is posed in `scene`.
    pub fn measure(&mut self, scene: &Scene) -> Arc<[f32]> {
        let world_of: Vec<Mat4> = self.bones.iter().map(|&(n, bind)| world(scene, n) * bind).collect();
        let mut moved = Vec::new();
        for p in &mut self.patches {
            let inv = world(scene, p.shell.node).inverse();
            let now: Vec<Mat4> = p.bones.iter().map(|&b| inv * world_of[b]).collect();
            if p.moved(&now) {
                p.last = now;
                moved.push(&*p);
            }
        }
        if !moved.is_empty() {
            let measure = || moved.par_iter().map(|p| p.measure(&p.last)).collect();
            let found: Vec<Vec<f32>> = match &*THREADS {
                Some(threads) => threads.install(measure),
                None => moved.iter().map(|p| p.measure(&p.last)).collect(),
            };
            let mut radii = self.radii.to_vec();
            for (p, new) in moved.iter().zip(&found) {
                radii[p.first..p.first + new.len()].copy_from_slice(new);
            }
            self.radii = radii.into();
        }
        self.radii.clone()
    }
}

/// The nodes of a mesh's bones `slots`, and what takes a vertex into each
/// one's space.
pub(super) fn bones_of(renderer: &RendererInst, slots: &[usize]) -> Option<Vec<(usize, Mat4)>> {
    slots
        .iter()
        .map(|&slot| {
            let bind = Mat4::from_cols_array(renderer.mesh.bind_poses.get(slot)?).transpose();
            Some((renderer.bones[slot]?, bind))
        })
        .collect()
}

impl Patch {
    /// The triangles of a mesh, its vertices at `base` before posing,
    /// whose corners are all `on` the patch. `slots` are the mesh's bones
    /// in use so far; what is new is added.
    pub fn of(
        renderer: &RendererInst,
        base: &[[f32; 3]],
        shell: &Shell,
        first: usize,
        on: &[bool],
        slots: &mut Vec<usize>,
    ) -> Patch {
        let mut patch = Patch {
            shell: shell.clone(),
            first,
            bones: Vec::new(),
            vertices: Vec::new(),
            triangles: Vec::new(),
            middle: Vec3::ZERO,
            reach: 0.0,
            last: Vec::new(),
        };
        let mut place: HashMap<u32, u32> = HashMap::new();
        for t in renderer.mesh.indices.chunks_exact(3) {
            if !t.iter().all(|&i| on.get(i as usize).copied().unwrap_or(false)) {
                continue;
            }
            let corner = |i: u32| {
                *place.entry(i).or_insert_with(|| {
                    let sv = &renderer.mesh.skin[i as usize];
                    let (mut weights, mut bones) = ([0.0f32; 4], [0u16; 4]);
                    for k in 0..4 {
                        let slot = sv.bones[k] as usize;
                        if sv.weights[k] <= 0.0 || renderer.bones.get(slot).copied().flatten().is_none() {
                            continue;
                        }
                        let bone = slots.iter().position(|&s| s == slot).unwrap_or_else(|| {
                            slots.push(slot);
                            slots.len() - 1
                        });
                        let mine = patch.bones.iter().position(|&b| b == bone).unwrap_or_else(|| {
                            patch.bones.push(bone);
                            patch.bones.len() - 1
                        });
                        weights[k] = sv.weights[k];
                        bones[k] = mine as u16;
                    }
                    let total: f32 = weights.iter().sum();
                    let weights = weights.map(|w| w / total.max(f32::EPSILON));
                    patch.vertices.push((Vec3A::from(base[i as usize]), weights, bones));
                    patch.vertices.len() as u32 - 1
                })
            };
            let corners = [t[0], t[1], t[2]].map(corner);
            patch.triangles.push(corners);
        }
        let count = patch.vertices.len().max(1) as f32;
        let middle = patch.vertices.iter().map(|v| v.0).sum::<Vec3A>() / count;
        patch.reach = patch
            .vertices
            .iter()
            .map(|v| (v.0 - middle).length())
            .fold(0.0, f32::max);
        patch.middle = middle.into();
        patch
    }

    /// Whether any of its skin is further than `STILL` from where it was
    /// at the last measurement.
    pub fn moved(&self, now: &[Mat4]) -> bool {
        self.last.len() != now.len()
            || self.last.iter().zip(now).any(|(a, b)| {
                let by = *b - *a;
                let turned = Mat3::from_mat4(by).to_cols_array().iter().map(|v| v * v).sum::<f32>();
                by.transform_point3(self.middle).length() + turned.sqrt() * self.reach > STILL
            })
    }

    /// Each vertex with its bones at `matrices`, in the shell's own space.
    pub fn places(&self, matrices: &[Mat4]) -> Vec<Place> {
        let s = &self.shell;
        let axis = s.b - s.a;
        let len2 = axis.length_squared().max(1e-12);
        let along = axis * ((s.stations - 1) as f32 / len2);
        self.vertices
            .iter()
            .map(|(p, weights, bones)| {
                let mut at = Vec3A::ZERO;
                for (&w, &b) in weights.iter().zip(bones) {
                    if w > 0.0 {
                        at += matrices[b as usize].transform_point3a(*p) * w;
                    }
                }
                let at = Vec3::from(at);
                let off = at - s.a;
                let up = off.dot(along);
                Place {
                    at,
                    up,
                    // Counted from well before the line, so that cutting
                    // off rounds down.
                    step: (up + 1000.0) as i32,
                    turn: (off.dot(s.e2).atan2(off.dot(s.e1)) / TURN).rem_euclid(ANGLES as f32),
                }
            })
            .collect()
    }

    /// The table's directions round the line, in the shell's own space.
    pub fn ways(&self) -> [Vec3; ANGLES] {
        std::array::from_fn(|k| {
            let (sin, cos) = (k as f32 * std::f32::consts::TAU / ANGLES as f32).sin_cos();
            self.shell.e1 * cos + self.shell.e2 * sin
        })
    }

    /// Calls `met` with the place in the table and the distance of every
    /// triangle that lies in one of the table's directions.
    pub fn hits(&self, places: &[Place], mut met: impl FnMut(usize, f32)) {
        let s = &self.shell;
        let axis = s.b - s.a;
        let around = ANGLES as f32;
        let ways = self.ways();
        for t in &self.triangles {
            let [a, b, c] = t.map(|i| &places[i as usize]);
            // Most lie between two of the table's lines.
            if a.step == b.step && b.step == c.step {
                continue;
            }
            let (low, high) = (a.up.min(b.up).min(c.up), a.up.max(b.up).max(c.up));
            let first = low.ceil().max(0.0) as i32;
            let last = high.floor().min((s.stations - 1) as f32) as i32;
            if first > last {
                continue;
            }
            // Which directions round the line it lies in, the others' as
            // seen from the first's.
            let ka = a.turn;
            let near = |k: f32| ka + (k - ka + around * 0.5).rem_euclid(around) - around * 0.5;
            let (kb, kc) = (near(b.turn), near(c.turn));
            let (from, to) = (ka.min(kb).min(kc), ka.max(kb).max(kc));
            if to - from > around * 0.5 {
                continue;
            }
            for station in first..=last {
                let o = s.a + axis * (station as f32 / (s.stations - 1) as f32);
                for k in from.ceil() as i32..=to.floor() as i32 {
                    let k = k.rem_euclid(ANGLES as i32) as usize;
                    let Some(r) = ray_triangle(o, ways[k], [a.at, b.at, c.at]) else {
                        continue;
                    };
                    met(station as usize * ANGLES + k, r);
                }
            }
        }
    }

    /// Measures the skin with its bones at `matrices`, in the shell's own
    /// space. A direction no skin lies in any more keeps the thickness it
    /// was fitted with.
    fn measure(&self, matrices: &[Mat4]) -> Vec<f32> {
        let s = &self.shell;
        let mut found = vec![0.0f32; s.radii.len()];
        let places = self.places(matrices);
        self.hits(&places, |at, r| found[at] = found[at].max(r));
        for (new, &fitted) in found.iter_mut().zip(s.radii.iter()) {
            *new = if *new > 0.0 { new.min(fitted * WIDEST) } else { fitted };
        }
        self.cover(&places, &mut found);
        found
    }

    /// Makes the table no thinner than any vertex of the skin is far from
    /// the line: between its directions it is straight and the skin round,
    /// up to 5 mm on a bent hip. Not in a hollow, as between the legs:
    /// cloth hangs across it, and the table's edges would push it out.
    fn cover(&self, places: &[Place], table: &mut [f32]) {
        let s = &self.shell;
        let axis = s.b - s.a;
        let last = (s.stations - 1) as f32;
        let mut more = vec![0.0f32; table.len()];
        for p in places {
            if !(0.0..=last).contains(&p.up) {
                continue;
            }
            let (low, a0) = ((p.up as usize).min(s.stations - 2) * ANGLES, p.turn as usize % ANGLES);
            let a1 = (a0 + 1) % ANGLES;
            let (up, on) = (p.up - (low / ANGLES) as f32, p.turn.fract());
            let around = [
                (low + a0, (1.0 - up) * (1.0 - on)),
                (low + a1, (1.0 - up) * on),
                (low + ANGLES + a0, up * (1.0 - on)),
                (low + ANGLES + a1, up * on),
            ];
            let both = |k: usize| table[low + k % ANGLES] + table[low + ANGLES + k % ANGLES];
            let hollow = both(a0 + ANGLES - 1) + both(a0 + 2) > both(a0) + both(a1);
            let off = (p.at - (s.a + axis * (p.up / last))).length();
            let short = off - around.iter().map(|&(i, w)| table[i] * w).sum::<f32>();
            if short > 0.0 && !hollow {
                // The smallest change of the four that reaches it.
                let short = short.min(MORE) / around.iter().map(|&(_, w)| w * w).sum::<f32>();
                for (i, w) in around {
                    more[i] = more[i].max(short * w);
                }
            }
        }
        for (r, more) in table.iter_mut().zip(more) {
            *r += more;
        }
    }
}

/// Fits the shells to the body as it is posed now, which should be the
/// pose it was built in, and finds the skin they go on following. The
/// pelvis goes up to the highest of `tops`, where the skirts begin.
pub fn fit(scene: &Scene, names: &HashMap<String, usize>, tops: &[Vec3]) -> (Vec<Shell>, Option<Skin>) {
    let posed = scene.pose();
    let Some(body) = posed
        .iter()
        .filter(|m| m.renderer.part == Part::Body && matches!(m.skinning, Skinning::Bones { .. }))
        .max_by_key(|m| m.base_positions.len())
    else {
        return (Vec::new(), None);
    };
    let positions: Vec<Vec3> = body.positions().into_iter().map(Vec3::from).collect();
    // The group of each bone: 0 the trunk, then each leg and each arm.
    let roots = ["cf_j_thigh00_L", "cf_j_thigh00_R", "cf_j_arm00_L", "cf_j_arm00_R"];
    let mut group_of_node = vec![0u8; scene.nodes.len()];
    for (g, root) in roots.iter().enumerate() {
        if let Some(&n) = names.get(*root) {
            for k in scene.subtree(n) {
                group_of_node[k] = g as u8 + 1;
            }
        }
    }
    let slot_group: Vec<u8> = body
        .renderer
        .bones
        .iter()
        .map(|b| b.map_or(0, |n| group_of_node[n]))
        .collect();
    let group: Vec<u8> = body
        .renderer
        .mesh
        .skin
        .iter()
        .map(|sv| {
            let mut share = [0.0f32; 5];
            for k in 0..4 {
                share[slot_group.get(sv.bones[k] as usize).copied().unwrap_or(0) as usize] += sv.weights[k];
            }
            (0..5).max_by(|&a, &b| share[a].total_cmp(&share[b])).unwrap_or(0) as u8
        })
        .collect();
    // The body's triangles of the trunk and one group, or of the trunk
    // and both legs.
    let triangles = |keep: &dyn Fn(u8) -> bool| -> Vec<[Vec3; 3]> {
        body.renderer
            .mesh
            .indices
            .chunks_exact(3)
            .filter(|t| t.iter().all(|&i| group.get(i as usize).is_some_and(|&g| keep(g))))
            .filter_map(|t| {
                let p = |i: u32| positions.get(i as usize).copied();
                Some([p(t[0])?, p(t[1])?, p(t[2])?])
            })
            .collect()
    };
    // The shoes worn now.
    let mut shoes: Vec<[Vec3; 3]> = Vec::new();
    for m in &posed {
        if !matches!(m.renderer.part, Part::Clothes(7 | 8)) {
            continue;
        }
        let ps: Vec<Vec3> = m.positions().into_iter().map(Vec3::from).collect();
        for t in m.mesh.indices.chunks_exact(3) {
            if let (Some(&a), Some(&b), Some(&c)) =
                (ps.get(t[0] as usize), ps.get(t[1] as usize), ps.get(t[2] as usize))
            {
                shoes.push([a, b, c]);
            }
        }
    }

    let mut out = Vec::new();
    // The pelvis: up from the crotch to the waist, through the middle of
    // the hips.
    if let (Some(&hips), Some(&left), Some(&right), Some(&top)) = (
        names.get("cf_j_waist02"),
        names.get("cf_j_thigh00_L"),
        names.get("cf_j_thigh00_R"),
        names.get("cf_j_spine01"),
    ) {
        let (l, r, top) = (position(scene, left), position(scene, right), position(scene, top));
        let middle = (l + r) * 0.5;
        let up = (top - middle).normalize_or_zero();
        let a = middle - up * (l - r).length() * CROTCH;
        let higher = tops.iter().map(|t| (*t - top).dot(up)).fold(0.0, f32::max);
        let top = top + up * higher;
        let skin = triangles(&|g| g <= 2);
        if let Some(measured) = measure(a, top, l - r, PELVIS_STATIONS, &skin, &[], Take::Last, PELVIS_REACH) {
            out.push(shell_of(
                scene,
                hips,
                a,
                top,
                PELVIS_STATIONS,
                measured,
                [false, false],
                false,
            ));
        }
    }
    for (root, from, to, stations) in LIMBS {
        for (side, g) in [("L", 0u8), ("R", 1u8)] {
            let joint = |n: &str| names.get(&format!("{n}_{side}")).copied();
            let (Some(from), Some(to)) = (joint(from), joint(to)) else {
                continue;
            };
            let arm = root == "cf_j_arm00";
            let g = g + if arm { 3 } else { 1 };
            let skin = triangles(&|v| v == 0 || v == g);
            let (a, b) = (position(scene, from), position(scene, to));
            // The thigh starts below the hip joint: the skin round the
            // joint is the pelvis's and does not turn with the thigh.
            let a = if from == joint("cf_j_thigh00").unwrap_or(usize::MAX) {
                a.lerp(b, HIP)
            } else {
                a
            };
            let lower_leg = !arm && from != joint("cf_j_thigh00").unwrap_or(usize::MAX);
            let over: &[[Vec3; 3]] = if lower_leg { &shoes } else { &[] };
            // Angles are counted from the bone's own sideways axis.
            let across = world(scene, from).x_axis.truncate();
            let across = if across.cross(b - a).length_squared() < 1e-8 {
                world(scene, from).z_axis.truncate()
            } else {
                across
            };
            if let Some(measured) = measure(a, b, across, stations, &skin, over, Take::First, LIMB_REACH) {
                out.push(shell_of(scene, from, a, b, stations, measured, [true, true], arm));
            }
        }
    }
    // The skin of the pelvis and the thighs.
    let mut patches: Vec<Patch> = Vec::new();
    let mut slots: Vec<usize> = Vec::new();
    let mut first = 0;
    for shell in &out {
        let at = first;
        first += shell.radii.len();
        let pelvis = shell.caps == [false, false];
        let leg = ["L", "R"]
            .iter()
            .position(|side| names.get(&format!("cf_j_thigh00_{side}")) == Some(&shell.node));
        let own = match leg {
            Some(side) => side as u8 + 1,
            None if pelvis => 0,
            None => continue,
        };
        let m = world(scene, shell.node);
        let (inv, scale) = (m.inverse(), m.x_axis.truncate().length());
        let axis = shell.b - shell.a;
        let placed = shell.in_world(&m);
        // Which vertices lie on the shell as it was measured.
        let on: Vec<bool> = positions
            .iter()
            .zip(&group)
            .map(|(p, &g)| {
                if g != 0 && g != own && !(pelvis && g <= 2) {
                    return false;
                }
                let l = inv.transform_point3(*p);
                let t = (l - shell.a).dot(axis) / axis.length_squared().max(1e-12);
                let off = l - (shell.a + axis * t);
                let r = placed.radius(t, off.dot(shell.e2).atan2(off.dot(shell.e1)));
                (-PAST..=1.0 + PAST).contains(&t) && (off.length() * scale - r).abs() < OWN_SKIN
            })
            .collect();
        patches.push(Patch::of(
            body.renderer,
            &body.base_positions,
            shell,
            at,
            &on,
            &mut slots,
        ));
    }
    let bones = bones_of(body.renderer, &slots);
    let radii: Arc<[f32]> = out.iter().flat_map(|s| s.radii.iter().copied()).collect();
    let mut skin = bones
        .filter(|_| !patches.is_empty())
        .map(|bones| Skin { bones, patches, radii });
    // As the first frame will measure them, or the garment would be fitted
    // to a slightly thinner body than it collides with.
    if let Some(skin) = &mut skin {
        let radii = skin.measure(scene);
        let mut rest = &radii[..];
        for shell in &mut out {
            let (own, after) = rest.split_at(shell.radii.len());
            shell.radii = own.into();
            rest = after;
        }
    }
    (out, skin)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A box round the z axis, 0.2 wide in x and 0.1 in y, from z 0 to 1.
    fn slab() -> Vec<[Vec3; 3]> {
        let c = |x: f32, y: f32, z: f32| Vec3::new(x * 0.1, y * 0.05, z);
        let quad = |p: [Vec3; 4]| [[p[0], p[1], p[2]], [p[0], p[2], p[3]]];
        let mut out = Vec::new();
        for (sx, sy) in [(1.0, 0.0), (-1.0, 0.0), (0.0, 1.0), (0.0, -1.0)] {
            let side = if sx != 0.0 {
                [c(sx, -1.0, 0.0), c(sx, 1.0, 0.0), c(sx, 1.0, 1.0), c(sx, -1.0, 1.0)]
            } else {
                [c(-1.0, sy, 0.0), c(1.0, sy, 0.0), c(1.0, sy, 1.0), c(-1.0, sy, 1.0)]
            };
            out.extend(quad(side));
        }
        out
    }

    fn slab_shell() -> WorldShell {
        let (a, b) = (Vec3::new(0.0, 0.0, 0.1), Vec3::new(0.0, 0.0, 0.9));
        let (e1, e2, radii) = measure(a, b, Vec3::X, 3, &slab(), &[], Take::First, 0.5).expect("measured");
        Shell {
            node: 0,
            a,
            b,
            e1,
            e2,
            stations: 3,
            radii: radii.into(),
            caps: [true, true],
            outside: false,
        }
        .in_world(&Mat4::IDENTITY)
    }

    /// The side towards x moves out 2 cm with a bone of its own: the
    /// thickness follows there and stays as it was everywhere else.
    #[test]
    fn the_thickness_follows_the_skin() {
        let (a, b) = (Vec3::new(0.0, 0.0, 0.1), Vec3::new(0.0, 0.0, 0.9));
        let (e1, e2, radii) = measure(a, b, Vec3::X, 3, &slab(), &[], Take::First, 0.5).expect("measured");
        let shell = Shell {
            node: 0,
            a,
            b,
            e1,
            e2,
            stations: 3,
            radii: radii.into(),
            caps: [true, true],
            outside: false,
        };
        let mut patch = Patch {
            shell: shell.clone(),
            first: 0,
            bones: vec![0, 1],
            vertices: Vec::new(),
            triangles: Vec::new(),
            middle: Vec3::ZERO,
            reach: 0.0,
            last: Vec::new(),
        };
        for t in slab() {
            let moves = u16::from(t.iter().all(|p| p.x > 0.099));
            let first = patch.vertices.len() as u32;
            patch
                .vertices
                .extend(t.map(|p| (p.into(), [1.0, 0.0, 0.0, 0.0], [moves, 0, 0, 0])));
            patch.triangles.push([first, first + 1, first + 2]);
        }
        let out = patch.measure(&[Mat4::IDENTITY; 2]);
        for (new, fitted) in out.iter().zip(shell.radii.iter()) {
            assert!((new - fitted).abs() < 1e-5, "{new} was {fitted}");
        }
        let out = patch.measure(&[Mat4::IDENTITY, Mat4::from_translation(Vec3::new(0.02, 0.0, 0.0))]);
        for station in 0..3 {
            let at = |k: usize| out[station * ANGLES + k];
            assert!((at(0) - 0.12).abs() < 1e-5, "{}", at(0));
            assert!((at(ANGLES / 2) - 0.1).abs() < 1e-5);
            assert!((at(ANGLES / 4) - 0.05).abs() < 1e-5);
        }
    }

    #[test]
    fn no_vertex_is_outside_the_table() {
        let (sin, cos) = (std::f32::consts::TAU * 0.4 / ANGLES as f32).sin_cos();
        let corner = Vec3::new(cos * 0.102, sin * 0.102, 0.6);
        let shell = Shell {
            node: 0,
            a: Vec3::ZERO,
            b: Vec3::Z,
            e1: Vec3::X,
            e2: Vec3::Y,
            stations: 3,
            radii: vec![0.1; 3 * ANGLES].into(),
            caps: [true, true],
            outside: false,
        };
        let patch = Patch {
            shell: shell.clone(),
            first: 0,
            bones: vec![0],
            vertices: vec![(corner.into(), [1.0, 0.0, 0.0, 0.0], [0; 4])],
            triangles: Vec::new(),
            middle: Vec3::ZERO,
            reach: 0.0,
            last: Vec::new(),
        };
        let radii: Arc<[f32]> = patch.measure(&[Mat4::IDENTITY]).into();
        let covered = Shell { radii, ..shell }.in_world(&Mat4::IDENTITY);
        assert!((covered.radius(0.6, corner.y.atan2(corner.x)) - 0.102).abs() < 1e-5);
        assert!((covered.radius(0.6, std::f32::consts::PI) - 0.1).abs() < 1e-6);
        assert!((covered.radius(0.0, 0.0) - 0.1).abs() < 1e-6);
    }

    #[test]
    fn a_shell_takes_the_thickness_of_each_side() {
        let shell = slab_shell();
        // Wide in x, thin in y: a capsule would take one radius for both.
        assert!((shell.radius(0.5, 0.0) - 0.1).abs() < 1e-4);
        assert!((shell.radius(0.5, std::f32::consts::FRAC_PI_2) - 0.05).abs() < 1e-4);
        assert!((shell.radius(0.5, std::f32::consts::PI) - 0.1).abs() < 1e-4);
    }

    #[test]
    fn a_point_is_pushed_out_to_the_skin_on_its_side() {
        let shell = slab_shell();
        let mut p = Vec3::new(0.0, 0.02, 0.5);
        let (dir, depth) = shell.push_out(&mut p, 0.01).expect("inside");
        assert!((p.y - 0.06).abs() < 1e-4, "{p}");
        assert!((dir - Vec3::Y).length() < 1e-4 && (depth - 0.04).abs() < 1e-4);
        // Outside the thin side but within the wide side's radius: left.
        let mut q = Vec3::new(0.0, 0.08, 0.5);
        assert!(shell.push_out(&mut q, 0.01).is_none());
    }

    #[test]
    fn an_arm_is_left_on_the_side_it_is_told() {
        let shell = slab_shell();
        // A point just above the middle leaves downwards, through it.
        let mut p = Vec3::new(0.0, 0.01, 0.5);
        shell.push_along(&mut p, 0.0, -Vec3::Y).expect("inside");
        assert!((p.y + 0.05).abs() < 1e-4, "{p}");
    }

    #[test]
    fn the_way_to_a_shell_is_to_its_line_and_tells_how_far_the_skin_is() {
        // The slab is 5 cm thick above and below its line.
        let shell = slab_shell();
        let (way, off) = shell.towards(Vec3::new(0.0, 0.2, 0.5)).expect("off the line");
        assert!((way + Vec3::Y).length() < 1e-4, "{way}");
        assert!((off - 0.15).abs() < 1e-3, "{off}");
        // Inside it the distance is below zero.
        let (_, off) = shell.towards(Vec3::new(0.0, 0.02, 0.5)).expect("off the line");
        assert!((off + 0.03).abs() < 1e-3, "{off}");
    }

    #[test]
    fn an_open_end_has_no_cap() {
        let mut shell = slab_shell();
        assert!(shell.depth(Vec3::new(0.0, 0.0, 0.07), 0.0) > 0.0);
        shell.caps = [false, false];
        assert_eq!(shell.depth(Vec3::new(0.0, 0.0, 0.07), 0.0), 0.0);
        assert!(shell.depth(Vec3::new(0.0, 0.01, 0.5), 0.0) > 0.0);
    }

    #[test]
    fn a_direction_that_meets_nothing_takes_the_middle_of_its_ring() {
        // Only the two wide sides: the rays along x meet nothing.
        let sides: Vec<[Vec3; 3]> = slab().into_iter().skip(4).collect();
        let (_, _, radii) = measure(
            Vec3::new(0.0, 0.0, 0.1),
            Vec3::new(0.0, 0.0, 0.9),
            Vec3::X,
            2,
            &sides,
            &[],
            Take::First,
            0.5,
        )
        .expect("measured");
        assert!(radii.iter().all(|&r| r > 0.04));
    }
}
