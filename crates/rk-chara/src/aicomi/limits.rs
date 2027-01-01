// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The MagicaCloth 1 rules that keep a bone near its place in the pose.

use super::bone_cloth::{clamp_length, Curve, Place};
use glam::Vec3;
use rk_unityfs::{UObject, UValue};

/// `ClampPositionConstraint`: a ball around the bone's place, and a box in
/// it.
pub(super) struct Within {
    pub reach: Curve,
    /// The box as shares of the ball's radius, below and above.
    pub least: Vec3,
    pub most: Vec3,
    /// How much of the correction counts as movement.
    pub felt: f32,
}

impl Within {
    pub fn read(params: &UValue) -> Option<Self> {
        let f = |name: &str| params.get(name).and_then(UValue::as_f32);
        let axes = |of: &str| {
            let [x, y, z] = ["X", "Y", "Z"].map(|axis| f(&format!("{of}{axis}")));
            Some(Vec3::new(x?, y?, z?))
        };
        Some(Within {
            reach: Curve::read(params, "clampPositionLength")?,
            least: axes("clampPositionMinRatio")?,
            most: axes("clampPositionRatio")?,
            felt: f("clampPositionVelocityInfluence")?,
        })
    }

    pub fn hold(&self, pos: Vec3, base: &Place, depth: f32, ratio: f32) -> Vec3 {
        let reach = self.reach.at(depth) * ratio;
        let off = (base.rot.inverse() * (pos - base.pos)).clamp(self.least * -reach, self.most * reach);
        base.pos + base.rot * clamp_length(off, 0.0, reach)
    }
}

/// `PenetrationConstraint` in its surface mode: a ball that touches the
/// bone's place from inside, so that the bone moves outward and hardly in.
pub(super) struct Outside {
    /// Each bone with the way in from its place, in its own space.
    bones: Vec<(usize, Vec3)>,
    distance: Curve,
    radius: Curve,
}

impl Outside {
    /// `None` when the chain has the rule in another mode.
    pub fn read(params: &UValue, data: &UObject, index: impl Fn(&UValue, &str) -> Option<usize>) -> Option<Self> {
        if data.i64("penetrationMode") != Some(0) {
            return None;
        }
        let bones = data.array("penetrationDataList")?.iter().map(|v| {
            let dir = Vec3::from(v.get("localDir")?.floats::<3>()?);
            Some((index(v, "vertexIndex")?, dir))
        });
        Some(Outside {
            bones: bones.collect::<Option<_>>()?,
            distance: Curve::read(params, "penetrationDistance")?,
            radius: Curve::read(params, "penetrationRadius")?,
        })
    }

    pub fn hold(&self, moves: &[bool], depth: &[f32], base: &[Place], ratio: f32, next: &mut [Vec3]) {
        for &(i, dir) in self.bones.iter().filter(|(i, _)| moves[*i]) {
            let radius = self.radius.at(depth[i]) * ratio;
            let middle = base[i].pos + base[i].rot * dir * (self.distance.at(depth[i]) * ratio - radius);
            next[i] = middle + clamp_length(next[i] - middle, 0.0, radius);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use glam::Quat;

    #[test]
    fn a_bone_goes_out_but_not_in() {
        let outside = Outside {
            bones: vec![(0, Vec3::Z)],
            distance: Curve::flat(0.0),
            radius: Curve::flat(0.14),
        };
        let base = [Place {
            pos: Vec3::Y,
            rot: Quat::IDENTITY,
        }];
        let held = |by: Vec3| {
            let mut next = [Vec3::Y + by];
            outside.hold(&[true], &[0.0], &base, 1.0, &mut next);
            next[0] - Vec3::Y
        };
        assert!(held(Vec3::Z * 0.05).length() < 1e-6);
        assert!((held(Vec3::Z * -0.05) - Vec3::Z * -0.05).length() < 1e-6);
        assert!((held(Vec3::Z * -0.5).z + 0.28).abs() < 1e-6);
    }
}
