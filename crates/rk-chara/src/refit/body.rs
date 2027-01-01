// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Where each spot on and around one body is on another.

use crate::scene::{Part, RendererInst, Scene};
use crate::Character;
use glam::{Mat3, Mat4, Vec2, Vec3};
use rayon::prelude::*;
use rk_unityfs::objects::BoneWeight;
use std::collections::HashMap;

/// Where a bust starts. The bones on it are at other places in each game,
/// so only its start and its tip are brought together.
const BUST: &str = "cf_s_bust01";

/// The joints of the trunk, which are at other places along it in each game.
const TRUNK: [&str; 6] = [
    "cf_j_hips",
    "cf_j_waist01",
    "cf_j_waist02",
    "cf_j_spine01",
    "cf_j_spine02",
    "cf_j_spine03",
];

/// The next joint down the limb. Between the two a spot keeps its share of
/// the way, for the bones between them are at other heights in each game.
fn next_joint(joint: &str) -> Option<String> {
    if let Some(side) = joint.strip_prefix(BUST) {
        return Some(format!("cf_s_bnip01{side}"));
    }
    let bare = joint.strip_prefix("cf_j_")?;
    let (name, side) = match bare.rsplit_once('_') {
        Some((name, side @ ("L" | "R"))) => (name, format!("_{side}")),
        _ => (bare, String::new()),
    };
    let next = match name {
        "neck" => "head",
        "shoulder" => "arm00",
        "arm00" => "forearm01",
        "forearm01" => "hand",
        "thigh00" => "leg01",
        "leg01" => "leg03",
        "leg03" => "foot",
        "foot" => "toes",
        _ => {
            let (finger, n) = name.split_at_checked(name.len().checked_sub(2)?)?;
            let next = ["01", "02"].iter().position(|m| *m == n)? + 2;
            return Some(format!("cf_j_{finger}{next:02}{side}"));
        }
    };
    Some(format!("cf_j_{next}{side}"))
}

fn side_of_foot(bone: &str) -> Option<&str> {
    let name = bone.get(5..)?;
    name.strip_prefix("foot").or(name.strip_prefix("toes"))
}

/// The bones of a skirt.
pub fn of_skirt(bone: &str) -> bool {
    bone.contains("_sk_")
}

/// A body as modelled, in the pose its skeleton is stored in.
pub struct Body {
    /// Its renderer.
    pub renderer: usize,
    pub(super) points: Vec<Vec3>,
    pub(super) normals: Vec<Vec3>,
    pub(super) uvs: Vec<Vec2>,
    pub(super) triangles: Vec<u32>,
    /// The triangles at each vertex.
    pub(super) beside: Vec<Vec<usize>>,
    skin: Vec<BoneWeight>,
    /// The name of each bone the skin counts by.
    bones: Vec<Option<String>>,
    /// Every bone at rest.
    pub rests: HashMap<String, Mat4>,
    parents: HashMap<String, String>,
    near: Grid,
}

/// A mesh's place among the bones at rest, by the bone most of it hangs on.
pub fn place_of(r: &RendererInst, rest: impl Fn(usize) -> Option<Mat4>) -> Option<Mat4> {
    let mut held = vec![0.0; r.bones.len()];
    for v in &r.mesh.skin {
        for (bone, weight) in v.bones.iter().zip(v.weights) {
            if let Some(sum) = held.get_mut(*bone as usize) {
                *sum += weight;
            }
        }
    }
    let mut order: Vec<usize> = (0..held.len()).filter(|b| held[*b] > 0.0).collect();
    order.sort_by(|a, b| held[*b].total_cmp(&held[*a]));
    order
        .into_iter()
        .find_map(|b| Some(rest(r.bones[b]?)? * bind_of(r, b)?))
}

/// A bone's bind pose.
pub fn bind_of(r: &RendererInst, bone: usize) -> Option<Mat4> {
    Some(Mat4::from_cols_array(r.mesh.bind_poses.get(bone)?).transpose())
}

impl Body {
    /// `skeleton` holds the bones as the game stores them, before any
    /// slider or pose.
    pub fn of(chara: &Character, skeleton: &Scene) -> Option<Body> {
        let (world, _) = skeleton.world();
        let mut rests = HashMap::new();
        let mut parents = HashMap::new();
        for (node, at) in skeleton.nodes.iter().zip(world) {
            rests.entry(node.name.clone()).or_insert(at);
            if let Some(parent) = node.parent {
                let parent = skeleton.nodes[parent].name.clone();
                parents.entry(node.name.clone()).or_insert(parent);
            }
        }
        let nodes = &chara.scene.nodes;
        let body = chara.scene.renderers.iter().enumerate();
        let body =
            body.filter(|(_, r)| r.part == Part::Body && r.has_bones() && nodes[r.node].name.starts_with("o_body"));
        let (renderer, body) = body.max_by_key(|(_, r)| (r.enabled, r.mesh.positions.len()))?;
        let place = place_of(body, |n| rests.get(&nodes[n].name).copied())?;
        let turn = |n: &[f32; 3]| place.transform_vector3(Vec3::from(*n)).normalize_or_zero();
        let points = body.mesh.positions.iter();
        let points: Vec<Vec3> = points.map(|p| place.transform_point3(Vec3::from(*p))).collect();
        let bones: Vec<_> = body.bones.iter().map(|b| b.map(|b| nodes[b].name.clone())).collect();
        for (n, name) in bones.iter().enumerate() {
            if let (Some(name), Some(bind)) = (name, bind_of(body, n)) {
                rests.insert(name.clone(), place * bind.inverse());
            }
        }
        let mut uvs: Vec<Vec2> = body.mesh.uv[0].iter().map(|uv| Vec2::from(*uv)).collect();
        uvs.resize(points.len(), Vec2::ZERO);
        let mut beside = vec![Vec::new(); points.len()];
        for (i, corner) in body.mesh.indices.iter().enumerate() {
            beside[*corner as usize].push(i / 3);
        }
        Some(Body {
            renderer,
            uvs,
            normals: body.mesh.normals.iter().map(turn).collect(),
            triangles: body.mesh.indices.clone(),
            beside,
            skin: body.mesh.skin.clone(),
            near: Grid::of(&points),
            points,
            bones,
            rests,
            parents,
        })
    }

    /// The bones a spot on the skin follows, by name.
    pub fn follows(&self, vertex: usize) -> impl Iterator<Item = (&str, f32)> {
        let w = self.skin[vertex];
        let bones = w.bones.into_iter().zip(w.weights).filter(|(_, w)| *w > 0.0);
        bones.filter_map(|(b, w)| Some((self.bones.get(b as usize)?.as_deref()?, w)))
    }

    /// The bones the skin around a spot `height` above a vertex of it
    /// follows: the farther off, the more of the skin counts, and more under
    /// a jacket than under tights.
    pub fn follows_around(&self, vertex: usize, height: f32, over: f32) -> Vec<(&str, f32)> {
        let wide = (0.5 * height).max(5.0 * over).min(0.02);
        let (at, facing) = (self.points[vertex], self.normals[vertex]);
        let mut out: Vec<(&str, f32)> = Vec::new();
        let mut all = 0.0;
        self.near.around(at, 2.0 * wide, |v| {
            let far = self.points[v].distance_squared(at);
            let share = (-far / (2.0 * wide * wide)).exp() * self.normals[v].dot(facing).max(0.0);
            all += share;
            for (bone, weight) in self.follows(v) {
                match out.iter_mut().find(|(b, _)| *b == bone) {
                    Some((_, sum)) => *sum += weight * share,
                    None => out.push((bone, weight * share)),
                }
            }
        });
        out.iter_mut().for_each(|(_, weight)| *weight /= all);
        out
    }

    /// The vertices of a triangle.
    pub fn corners(&self, triangle: usize) -> [usize; 3] {
        [0, 1, 2].map(|i| self.triangles[triangle * 3 + i] as usize)
    }

    fn nearest_vertex(&self, at: Vec3) -> Option<usize> {
        const FAR: f32 = 0.2;
        let mut best = (FAR * FAR, None);
        self.near.around(at, FAR, |v| {
            let far = self.points[v].distance_squared(at);
            if far < best.0 {
                best = (far, Some(v));
            }
        });
        best.1
    }

    /// The nearest place of the skin that faces the same way.
    fn nearest(&self, at: Vec3, facing: Vec3, within: f32) -> Option<Skin> {
        let mut best = (within * within, None);
        self.near.around(at, within, |v| {
            let far = self.points[v].distance_squared(at);
            if far < best.0 && self.normals[v].dot(facing) > 0.4 {
                best = (far, Some(v));
            }
        });
        let vertex = best.1?;
        // The place is on a triangle at the vertex or at one of its
        // neighbours.
        let around = self.beside[vertex].iter().flat_map(|t| self.corners(*t));
        let triangles = around.flat_map(|v| &self.beside[v]);
        let places = triangles.map(|t| {
            let corners = self.corners(*t);
            let (shares, far) = nearest_on(corners.map(|v| self.points[v]), at);
            (corners, shares, far)
        });
        let (corners, shares, _) = places.min_by(|a, b| a.2.total_cmp(&b.2))?;
        let sum = |of: &[Vec3]| -> Vec3 { corners.iter().zip(shares).map(|(v, s)| of[*v] * s).sum() };
        let normal = sum(&self.normals).normalize_or_zero();
        let off = at - sum(&self.points);
        Some(Skin {
            vertex,
            normal,
            off,
            height: off.length().copysign(off.dot(normal)),
        })
    }

    /// The lowest and the highest corner of a foot.
    fn foot(&self, side: &str) -> Option<[Vec3; 2]> {
        let on_it = |v: &usize| {
            let on = self.follows(*v).filter(|(bone, _)| side_of_foot(bone) == Some(side));
            on.map(|(_, weight)| weight).sum::<f32>() > 0.5
        };
        let foot = (0..self.points.len()).filter(on_it).map(|v| self.points[v]);
        let ends = foot.map(|p| [p, p]);
        ends.reduce(|a, b| [a[0].min(b[0]), a[1].max(b[1])])
    }

    /// The joint a bone hangs on, itself or one above it.
    fn joint_of(&self, bone: &str, other: &Body) -> Option<String> {
        if bone.contains("_bust0") || bone.contains("_bnip") {
            let side = bone.get(bone.len() - 2..).filter(|side| ["_L", "_R"].contains(side));
            if let Some(side) = side {
                return Some(format!("{BUST}{side}"));
            }
        }
        let mut up = std::iter::successors(Some(bone), |b| self.parents.get(*b).map(String::as_str));
        up.find(|b| b.starts_with("cf_j_") && !of_skirt(b) && other.rests.contains_key(*b))
            .map(str::to_owned)
    }
}

/// A place of the skin next to a spot.
struct Skin {
    vertex: usize,
    normal: Vec3,
    /// From there to the spot, and how high above the skin that is.
    off: Vec3,
    height: f32,
}

/// How far around one body everything moves to sit alike around another.
pub struct Way<'a> {
    pub(super) from: &'a Body,
    pub(super) to: &'a Body,
    pub(super) moves: Vec<Vec3>,
    /// A few vertices from all over, for what is far off.
    few: Vec<usize>,
}

/// Where a spot goes.
#[derive(Clone, Copy)]
pub struct Spot {
    pub at: Vec3,
    /// How far it had to be pushed out of the skin.
    pushed: Vec3,
    /// How far it was off the skin, and the vertex of the new body it is
    /// nearest to.
    pub height: f32,
    pub skin: Option<usize>,
    /// How high it has to be over the new skin.
    least: f32,
    /// How wide the piece is that it moves with as a whole.
    pub wide: f32,
}

/// How far the two skins are looked for from each other once the joints are
/// brought together.
const REACH: f32 = 0.05;
/// Up to which height above the skin a spot keeps most of its own where the
/// new skin comes closer.
const KEPT: f32 = 0.03;
/// What is deeper in the skin than this is meant to be: the ends of a
/// sleeve or a waistband.
const INSIDE: f32 = -0.002;

impl<'a> Way<'a> {
    pub fn between(from: &'a Body, to: &'a Body) -> Way<'a> {
        let origin = |body: &Body, bone: &str| body.rests.get(bone).map(|m| m.w_axis.truncate());
        // From between the hip joints to the neck.
        let trunk = |body: &Body| -> Option<[Vec3; 2]> {
            let [left, right] = ["cf_j_thigh00_L", "cf_j_thigh00_R"].map(|b| origin(body, b));
            Some([(left? + right?) / 2.0, origin(body, "cf_j_neck")?])
        };
        let trunk = trunk(from).zip(trunk(to)).map(|([a, b], [a2, b2])| [a, b, a2, b2]);
        // Each bone's joint and the next one, in both bodies.
        let limbs: HashMap<&str, [Vec3; 4]> = from
            .bones
            .iter()
            .flatten()
            .filter_map(|bone| {
                let joint = from.joint_of(bone, to)?;
                if TRUNK.contains(&joint.as_str()) {
                    return Some((bone.as_str(), trunk?));
                }
                let next = next_joint(&joint).filter(|n| to.rests.contains_key(n) && from.rests.contains_key(n));
                let next = next.as_ref().unwrap_or(&joint);
                let ends = [
                    origin(from, &joint)?,
                    origin(from, next)?,
                    origin(to, &joint)?,
                    origin(to, next)?,
                ];
                Some((bone.as_str(), ends))
            })
            .collect();
        // A foot is matched as a whole, which its two joints do not measure.
        let feet: HashMap<&str, [Vec3; 4]> = ["_L", "_R"]
            .into_iter()
            .filter_map(|side| Some((side, from.foot(side)?, to.foot(side)?)))
            .map(|(side, [low, high], [low2, high2])| (side, [low, high, low2, high2]))
            .collect();
        let along = |bone: &str, p: Vec3| {
            if let Some([low, high, low2, high2]) = side_of_foot(bone).and_then(|side| feet.get(side)) {
                return Some(*low2 + (p - *low) * (*high2 - *low2) / (*high - *low) - p);
            }
            let [a, b, a2, b2] = *limbs.get(bone)?;
            let limb = b - a;
            let share = (p - a).dot(limb) / limb.length_squared().max(1e-9);
            Some((a2 - a).lerp(b2 - b, share.clamp(0.0, 1.0)))
        };
        let by_joints: Vec<Vec3> = (0..from.points.len())
            .into_par_iter()
            .map(|v| {
                let (mut sum, mut all) = (Vec3::ZERO, 0.0);
                for (bone, weight) in from.follows(v) {
                    if let Some(moved) = along(bone, from.points[v]) {
                        sum += moved * weight;
                        all += weight;
                    }
                }
                sum / all.max(1e-6)
            })
            .collect();
        // What is left between the skins, straight out of the new one.
        let rest: Vec<(Vec3, f32)> = (0..from.points.len())
            .into_par_iter()
            .map(|v| {
                let at = from.points[v] + by_joints[v];
                match to.nearest(at, from.normals[v], REACH) {
                    Some(skin) => (-skin.off, 1.0),
                    None => (Vec3::ZERO, 0.0),
                }
            })
            .collect();
        let rest = smooth(from, rest);
        Way {
            moves: by_joints.iter().zip(rest).map(|(a, b)| *a + b).collect(),
            few: (0..from.points.len())
                .step_by((from.points.len() / 500).max(1))
                .collect(),
            from,
            to,
        }
    }

    /// How far a spot moves: as the skin nearest to it, and the farther off
    /// it is the more of the skin counts.
    pub fn moved(&self, at: Vec3, facing: Vec3) -> Vec3 {
        const NEAR: f32 = 0.04;
        let mut found: Vec<(usize, f32)> = Vec::new();
        self.from.near.around(at, NEAR, |v| {
            found.push((v, self.from.points[v].distance_squared(at)));
        });
        found.retain(|(_, far)| *far < NEAR * NEAR);
        if found.is_empty() {
            let far = |v: &usize| (*v, self.from.points[*v].distance_squared(at));
            found = self.few.iter().map(far).collect();
        }
        let nearest = found.iter().map(|f| f.1).fold(f32::MAX, f32::min);
        let wide = (0.25 * nearest).max(0.006 * 0.006);
        let (mut sum, mut all) = (Vec3::ZERO, 0.0);
        for (v, far) in found {
            let faces = (self.from.normals[v].dot(facing)).max(0.0) + 0.05;
            let share = (-(far - nearest) / (2.0 * wide)).exp() * faces;
            sum += self.moves[v] * share;
            all += share;
        }
        sum / all.max(1e-9)
    }

    /// Where the vertices of a garment go, each `over` the skin at least
    /// unless it was made to lie in it.
    pub fn fit(&self, at: &[Vec3], facing: &[Vec3], triangles: &[u32], over: &[f32]) -> Vec<Spot> {
        let one = welded(at.iter().copied());
        let spot = |v: &usize| self.spot(at[*v], facing[*v], over[*v]);
        let mut spots: Vec<Spot> = one.par_iter().map(spot).collect();
        let mut around = vec![Vec::new(); at.len()];
        for t in triangles.chunks_exact(3) {
            let [a, b, c] = [t[0], t[1], t[2]].map(|v| one[v as usize]);
            for (v, others) in [(a, [b, c]), (b, [c, a]), (c, [a, b])] {
                around[v].extend(others);
            }
        }
        let pushed: Vec<Vec3> = spots.iter().map(|s| s.pushed).collect();
        self.to.shift(at, &mut spots, &pushed);
        self.to.lift(at, &mut spots, triangles, &one);
        keep_stiff(self.to, at, &mut spots, &around);
        for v in 0..spots.len() {
            spots[v] = spots[one[v]];
        }
        spots
    }

    /// Where a vertex of a garment goes that lies `over` the skin.
    fn spot(&self, at: Vec3, facing: Vec3, over: f32) -> Spot {
        let near = |facing: Vec3| self.from.nearest(at, facing, REACH);
        // The inside of a garment faces the skin.
        let own = near(facing).into_iter().chain(near(-facing));
        let own = own.min_by(|a, b| a.height.abs().total_cmp(&b.height.abs()));
        let mut out = Spot {
            at: at + self.moved(at, own.as_ref().map_or(facing, |own| own.normal)),
            pushed: Vec3::ZERO,
            least: over,
            wide: 0.0,
            height: f32::MAX,
            skin: None,
        };
        out.skin = self.to.nearest_vertex(out.at);
        let Some(own) = own else { return out };
        out.height = own.height;
        if own.height < INSIDE {
            return out;
        }
        if let Some(skin) = self.to.nearest(out.at, own.normal, REACH) {
            out.skin = Some(skin.vertex);
            // Higher for what was higher, so that no layer comes through the
            // one above it.
            out.least = over + 0.7 * own.height.clamp(0.0, KEPT);
            if skin.height < out.least {
                out.pushed = skin.normal * (out.least - skin.height);
            }
        }
        out
    }
}

impl Body {
    /// Lifts the faces of a mesh out of the skin that comes through them
    /// between their corners, until they are as high as they have to be.
    /// `spots` are its vertices, which were `at`, and `one` the first in the
    /// place of each.
    fn lift(&self, at: &[Vec3], spots: &mut [Spot], triangles: &[u32], one: &[usize]) {
        /// How far through a face the skin is looked for.
        const DEEP: f32 = 0.01;
        const PASSES: usize = 6;
        let faces: Vec<[usize; 3]> = triangles
            .chunks_exact(3)
            .map(|t| [t[0], t[1], t[2]].map(|v| v as usize))
            .filter(|t| t.iter().all(|v| (INSIDE..0.05).contains(&spots[*v].height)))
            .collect();
        for _ in 0..PASSES {
            let lifts: Vec<(usize, Vec3)> = faces
                .par_iter()
                .flat_map_iter(|t| {
                    let corners = t.map(|v| spots[v].at);
                    let over = t.iter().map(|v| spots[*v].least).fold(f32::MAX, f32::min);
                    let middle = corners.iter().sum::<Vec3>() / 3.0;
                    let wide = corners.iter().map(|c| c.distance(middle)).fold(0.0, f32::max);
                    // Only out of the skin it lies on: what is thin has skin on
                    // both sides, which would tear it.
                    let facing = t.iter().filter_map(|v| spots[*v].skin).map(|v| self.normals[v]);
                    let facing = facing.sum::<Vec3>().normalize_or_zero();
                    let mut most = (0.0, [0.0; 3], Vec3::ZERO);
                    self.near.around(middle, wide + over + DEEP, |v| {
                        let (skin, out) = (self.points[v], self.normals[v]);
                        if out.dot(facing) < 0.5 {
                            return;
                        }
                        let Some((depth, shares)) = through(corners, skin + out * over, -out) else {
                            return;
                        };
                        if depth < DEEP && depth > most.0 {
                            most = (depth, shares, out);
                        }
                    });
                    let (depth, shares, out) = most;
                    // Together the corners move the face by the depth there.
                    let all: f32 = shares.iter().map(|s| s * s).sum();
                    let lift = move |(v, share): (usize, f32)| (v, out * (depth * share / all));
                    let corners = t.map(|v| one[v]).into_iter().zip(shares);
                    corners.filter(move |_| depth > 0.0).map(lift)
                })
                .collect();
            let mut most = vec![Vec3::ZERO; spots.len()];
            for (v, lift) in lifts {
                if lift.length_squared() > most[v].length_squared() {
                    most[v] = lift;
                }
            }
            self.shift(at, spots, &most);
        }
    }

    /// Moves vertices by the lift each needs, and what is around along with
    /// them: a shoe keeps its shape, and a badge stays on its jacket.
    fn shift(&self, at: &[Vec3], spots: &mut [Spot], lifts: &[Vec3]) {
        const ALONG: f32 = 0.03;
        let lifted: Vec<usize> = (0..at.len()).filter(|v| lifts[*v] != Vec3::ZERO).collect();
        let near = Grid::of(&lifted.iter().map(|v| at[*v]).collect::<Vec<_>>());
        let side = |spot: &Spot| spot.skin.map_or(Vec3::ZERO, |v| self.normals[v]);
        let sides: Vec<Vec3> = spots.iter().map(side).collect();
        spots.par_iter_mut().enumerate().for_each(|(v, spot)| {
            let mut most = lifts[v];
            near.around(at[v], ALONG, |i| {
                let other = lifted[i];
                let far = at[v].distance_squared(at[other]) / (ALONG * ALONG);
                if far < 1.0 && sides[v].dot(sides[other]) > 0.3 {
                    let lift = lifts[other] * (1.0 - far) * (1.0 - far);
                    if lift.length_squared() > most.length_squared() {
                        most = lift;
                    }
                }
            });
            spot.at += most;
        });
    }
}

/// Buttons and bows go as a whole, turned and sized a little but not bent;
/// what is flat, like a pocket, stays on its cloth. `at` is where the
/// vertices were, of which only the first in a place has neighbours.
fn keep_stiff(body: &Body, at: &[Vec3], spots: &mut [Spot], around: &[Vec<usize>]) {
    const SMALL: f32 = 0.12;
    /// What a flat piece is taken to be thick, for it has no measure there.
    const THICK: f32 = 0.005;
    let mut seen = vec![false; at.len()];
    for start in 0..at.len() {
        if seen[start] || around[start].is_empty() {
            continue;
        }
        seen[start] = true;
        let mut piece = vec![start];
        let mut next = 0;
        while let Some(&v) = piece.get(next) {
            next += 1;
            for &n in &around[v] {
                if !std::mem::replace(&mut seen[n], true) {
                    piece.push(n);
                }
            }
        }
        let ends = piece.iter().map(|v| (at[*v], at[*v]));
        let Some((low, high)) = ends.reduce(|a, b| (a.0.min(b.0), a.1.max(b.1))) else {
            continue;
        };
        let wide = low.distance(high);
        let heights = piece.iter().map(|v| (spots[*v].height, spots[*v].height));
        let thick = heights
            .reduce(|a, b| (a.0.min(b.0), a.1.max(b.1)))
            .map_or(0.0, |(a, b)| b - a);
        if wide > SMALL || thick < 0.15 * wide {
            continue;
        }
        // The straight map closest to where its vertices went.
        let count = piece.len() as f32;
        let middle = piece.iter().map(|v| at[*v]).sum::<Vec3>() / count;
        let moved = piece.iter().map(|v| spots[*v].at - at[*v]).sum::<Vec3>() / count;
        let mut spread = Mat3::from_diagonal(Vec3::splat(THICK * THICK * count));
        let mut turned = Mat3::ZERO;
        for &v in &piece {
            let off = at[v] - middle;
            let by = spots[v].at - at[v] - moved;
            spread += Mat3::from_cols(off * off.x, off * off.y, off * off.z);
            turned += Mat3::from_cols(by * off.x, by * off.y, by * off.z);
        }
        let turn = turned * spread.inverse();
        // Its bones are those of the skin under its middle, on both sides of
        // which a bow lies.
        let skin = body.nearest_vertex(middle + moved);
        let height = piece.iter().map(|v| spots[*v].height).fold(f32::MAX, f32::min);
        for v in piece {
            spots[v].at = at[v] + moved + turn * (at[v] - middle);
            (spots[v].skin, spots[v].height, spots[v].wide) = (skin, height, wide);
        }
    }
}

/// How far a ray runs to a triangle, and the shares of the corners where it
/// meets it.
fn through([a, b, c]: [Vec3; 3], from: Vec3, way: Vec3) -> Option<(f32, [f32; 3])> {
    let (ab, ac) = (b - a, c - a);
    let p = way.cross(ac);
    let turn = ab.dot(p);
    // Seen from the side a face covers nothing.
    if turn.abs() < 0.2 * ab.cross(ac).length() || turn == 0.0 {
        return None;
    }
    let t = from - a;
    let v = t.dot(p) / turn;
    let q = t.cross(ab);
    let w = way.dot(q) / turn;
    let far = ac.dot(q) / turn;
    (v >= 0.0 && w >= 0.0 && v + w <= 1.0 && far > 0.0).then_some((far, [1.0 - v - w, v, w]))
}

/// The first vertex in the place of each: a seam splits them.
fn welded(points: impl Iterator<Item = Vec3>) -> Vec<usize> {
    let mut first = HashMap::new();
    let key = |p: Vec3| (p * 20_000.0).round().as_ivec3();
    points
        .enumerate()
        .map(|(v, p)| *first.entry(key(p)).or_insert(v))
        .collect()
}

/// Evens values out over the skin, and fills in where there are none.
/// Vertices in one place, which a seam splits, count as one.
fn smooth(body: &Body, values: Vec<(Vec3, f32)>) -> Vec<Vec3> {
    const PASSES: usize = 12;
    let one = welded(body.points.iter().copied());
    let mut beside = vec![Vec::new(); one.len()];
    for t in body.triangles.chunks_exact(3) {
        let t = [0, 1, 2].map(|i| one[t[i] as usize]);
        for (a, b) in [(t[0], t[1]), (t[1], t[2]), (t[2], t[0])] {
            beside[a].push(b);
            beside[b].push(a);
        }
    }
    let mut now = values;
    for _ in 0..PASSES {
        now = (0..now.len())
            .into_par_iter()
            .map(|v| {
                let v = one[v];
                let all = || beside[v].iter().copied().chain([v]).map(|n| now[n]);
                let sure: f32 = all().map(|a| a.1).sum();
                let sum: Vec3 = all().map(|(value, sure)| value * sure).sum();
                (sum / sure.max(1e-9), sure / (beside[v].len() + 1) as f32)
            })
            .collect();
    }
    now.into_iter().map(|(value, _)| value).collect()
}

/// The spot of a triangle nearest to a point, as shares of its corners, and
/// how far off it is, squared.
pub(super) fn nearest_on([a, b, c]: [Vec3; 3], p: Vec3) -> ([f32; 3], f32) {
    let edge = |a: Vec3, b: Vec3| {
        let along = (p - a).dot(b - a) / (b - a).length_squared().max(1e-12);
        along.clamp(0.0, 1.0)
    };
    let normal = (b - a).cross(c - a);
    let area = normal.length_squared().max(1e-18);
    let u = (c - b).cross(p - b).dot(normal) / area;
    let v = (a - c).cross(p - c).dot(normal) / area;
    let inside = [u, v, 1.0 - u - v];
    let (ab, bc, ca) = (edge(a, b), edge(b, c), edge(c, a));
    let spots = [[1.0 - ab, ab, 0.0], [0.0, 1.0 - bc, bc], [ca, 0.0, 1.0 - ca], inside];
    let usable = if inside.iter().all(|s| *s >= 0.0) {
        &spots[3..]
    } else {
        &spots[..3]
    };
    let far = |s: &[f32; 3]| (a * s[0] + b * s[1] + c * s[2]).distance_squared(p);
    let best = usable.iter().map(|s| (*s, far(s)));
    best.min_by(|a, b| a.1.total_cmp(&b.1)).unwrap()
}

/// Points by the cube they lie in.
pub(super) struct Grid(HashMap<glam::IVec3, Vec<u32>>);

impl Grid {
    const CELL: f32 = 0.02;

    fn cell(p: Vec3) -> glam::IVec3 {
        (p / Self::CELL).floor().as_ivec3()
    }

    pub fn of(points: &[Vec3]) -> Grid {
        let mut cells: HashMap<_, Vec<u32>> = HashMap::new();
        for (i, p) in points.iter().enumerate() {
            cells.entry(Self::cell(*p)).or_default().push(i as u32);
        }
        Grid(cells)
    }

    /// Every point of the cubes that come within `far` of a spot.
    pub fn around(&self, at: Vec3, far: f32, mut each: impl FnMut(usize)) {
        let (low, high) = (Self::cell(at - far), Self::cell(at + far));
        for x in low.x..=high.x {
            for y in low.y..=high.y {
                for z in low.z..=high.z {
                    for v in self.0.get(&glam::IVec3::new(x, y, z)).into_iter().flatten() {
                        each(*v as usize);
                    }
                }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_nearest_spot_of_a_triangle() {
        let corners = [Vec3::ZERO, Vec3::X, Vec3::Y];
        let near = |p| nearest_on(corners, p);
        let (inside, far) = near(Vec3::new(0.25, 0.25, 2.0));
        assert!(
            inside.iter().zip([0.5, 0.25, 0.25]).all(|(a, b)| (a - b).abs() < 1e-6),
            "{inside:?}"
        );
        assert_eq!(far, 4.0);
        assert_eq!(near(Vec3::new(2.0, 0.0, 0.0)), ([0.0, 1.0, 0.0], 1.0));
        assert_eq!(near(Vec3::new(0.5, -1.0, 0.0)), ([0.5, 0.5, 0.0], 1.0));
    }

    #[test]
    fn a_ray_meets_a_face_only_ahead_and_within_it() {
        let corners = [Vec3::ZERO, Vec3::X, Vec3::Y];
        let from = Vec3::new(0.25, 0.25, 1.0);
        assert_eq!(through(corners, from, -Vec3::Z), Some((1.0, [0.5, 0.25, 0.25])));
        assert_eq!(through(corners, from, Vec3::Z), None);
        assert_eq!(through(corners, from + Vec3::X, -Vec3::Z), None);
    }
}
