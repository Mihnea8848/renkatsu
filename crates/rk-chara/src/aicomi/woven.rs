// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The rules of bone chains woven into a net of triangles, as the wider of
//! AiComi's skirts are.
//!
//! `TriangleBendConstraint` keeps the angle between two triangles that share
//! an edge, and `TriangleWorker` turns every bone by the triangles around it.

use super::bone_cloth::{Curve, Place};
use glam::{Quat, Vec3};
use rk_ik::unity::look_rotation;
use rk_unityfs::{UObject, UValue};
use std::f32::consts::PI;

/// Two triangles over the edge between the last two bones.
struct Hinge {
    bones: [usize; 4],
    /// Radians, with a sign for the side it folds to.
    rest: f32,
    depth: f32,
}

/// What turns a bone.
struct Turn {
    /// The bone its forward goes by.
    toward: usize,
    triangles: Vec<[usize; 3]>,
    rot: Quat,
}

pub(super) struct Woven {
    hinges: Vec<Hinge>,
    stiffness: Curve,
    /// By bone.
    turns: Vec<Turn>,
}

impl Woven {
    /// `None` when the net is made another way than AiComi's are.
    pub fn read(params: &UValue, data: &UObject, index: impl Fn(&UValue, &str) -> Option<usize>) -> Option<Self> {
        // Algorithm 1 has the signed angle.
        if data.i64("triangleBendAlgorithm") != Some(1) {
            return None;
        }
        let hinges = data.array("triangleBendDataList")?.iter().map(|v| {
            let [a, b, c, d] = ["vindex0", "vindex1", "vindex2", "vindex3"].map(|name| index(v, name));
            Some(Hinge {
                bones: [a?, b?, c?, d?],
                rest: v.get("restAngle")?.as_f32()?,
                depth: v.get("depth")?.as_f32()?,
            })
        });
        let corners = data.array("triangleRotationIndexList")?;
        let turns = data.array("triangleRotationDataList")?.iter().map(|v| {
            let of = |name: &str| usize::try_from(v.get(name)?.as_i64()?).ok();
            let (first, count) = (of("triangleStartIndex")?, of("triangleCount")?);
            let corners = corners.get(first..first + count * 3)?;
            let corners: Vec<usize> = corners
                .iter()
                .map(|c| usize::try_from(c.as_i64()?).ok())
                .collect::<Option<_>>()?;
            Some(Turn {
                toward: index(v, "targetIndex")?,
                triangles: corners.chunks_exact(3).map(|t| [t[0], t[1], t[2]]).collect(),
                rot: Quat::from_array(v.get("localRot")?.get("value")?.floats::<4>()?),
            })
        });
        Some(Woven {
            hinges: hinges.collect::<Option<_>>()?,
            stiffness: Curve::read(params, "triangleBend")?,
            turns: turns.collect::<Option<_>>()?,
        })
    }

    /// `TriangleBendCalcJob` and `TriangleBendSumJob`: every bone moves by
    /// the mean of what its hinges ask, all from the same positions, and
    /// half of it counts as movement.
    pub fn bend(&self, moves: &[bool], next: &mut [Vec3], from: &mut [Vec3]) {
        let mut sum = vec![(Vec3::ZERO, 0.0f32); next.len()];
        for hinge in &self.hinges {
            let asked = hinge.unfold(next, self.stiffness.at(hinge.depth));
            for (bone, step) in hinge.bones.into_iter().zip(asked) {
                sum[bone].0 += step;
                sum[bone].1 += 1.0;
            }
        }
        for (i, (total, count)) in sum.into_iter().enumerate() {
            if moves[i] && count > 0.0 {
                next[i] += total / count;
                from[i] += total / count * 0.5;
            }
        }
    }

    /// `TriangleRotationJob`.
    pub fn turn(&self, out: &mut [Place], turns: impl Fn(usize) -> bool) {
        for (i, turn) in self.turns.iter().enumerate().filter(|(i, _)| turns(*i)) {
            let up: Vec3 = turn
                .triangles
                .iter()
                .map(|t| {
                    let [a, b, c] = t.map(|i| out[i].pos);
                    (b - a).cross(c - a).normalize_or_zero()
                })
                .sum();
            if up != Vec3::ZERO {
                let ahead = (out[turn.toward].pos - out[i].pos).normalize_or_zero();
                out[i].rot = (look_rotation(ahead, up.normalize()) * turn.rot).normalize();
            }
        }
    }
}

impl Hinge {
    /// How each bone should move to bring the angle back.
    fn unfold(&self, at: &[Vec3], stiffness: f32) -> [Vec3; 4] {
        let [a, b, c, d] = self.bones.map(|i| at[i]);
        let edge = d - c;
        let length = edge.length();
        let (n, m) = ((c - a).cross(d - a), (d - b).cross(c - b));
        if length <= 1e-6 || n.length_squared() <= 0.0 || m.length_squared() <= 0.0 {
            return [Vec3::ZERO; 4];
        }
        let (over_n, over_m) = (n / n.length_squared(), m / m.length_squared());
        let ways = [
            over_n * length,
            over_m * length,
            (over_n * (a - d).dot(edge) + over_m * (b - d).dot(edge)) / length,
            (over_n * (c - a).dot(edge) + over_m * (c - b).dot(edge)) / length,
        ];
        let (n, m) = (n.normalize(), m.normalize());
        let side = n.cross(m).dot(edge);
        if side == 0.0 && self.rest == 0.0 {
            return [Vec3::ZERO; 4];
        }
        let sign = if side == 0.0 { 0.0 } else { side.signum() };
        let off = n.dot(m).clamp(-1.0, 1.0).acos() * sign - self.rest;
        // The closer to rest, the softer, down to a tenth.
        let share = (off.abs() / PI).clamp(0.0, 1.0).sqrt().max(0.1) * stiffness;
        let pull = off / ways.iter().map(|w| w.length_squared()).sum::<f32>() * share;
        ways.map(|w| w * pull)
    }
}
