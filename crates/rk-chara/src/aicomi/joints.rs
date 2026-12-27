// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What AiComi's own script makes of the joints in every frame, over the
//! animation (`HumanExpressionBone.LateUpdate`, `HumanIndirectCorrection`).
//!
//! It writes only some of a helper bone's values; the rest stay as the clip
//! or [`super::rig::Helpers`] left them. The skirt's strips are not here:
//! past a right angle the script's turns fold back, and the clips hold them
//! right.

use crate::scene::{Scene, Trs};
use glam::{EulerRot, Quat, Vec3};

const BONES: [&str; 29] = [
    "cf_j_arm00",
    "cf_j_forearm01",
    "cf_j_hand",
    "cf_j_thigh00",
    "cf_j_leg01",
    "cf_j_leg03",
    "cf_d_arm01",
    "cf_d_arm02",
    "cf_d_arm03",
    "cf_d_forearm01",
    "cf_d_forearm02",
    "cf_d_forearm03",
    "cf_d_forearm_wrist",
    "cf_j_shoulder02",
    "cf_d_forearm00",
    "cf_d_elbo",
    "cf_d_elboback",
    "cf_d_thigh01",
    "cf_d_thigh02",
    "cf_d_thigh03",
    "cf_d_leg00",
    "cf_d_leg01",
    "cf_d_leg02",
    "cf_d_leg03",
    "cf_d_kneeB",
    "cf_d_kneeF",
    "cf_d_hipleg1",
    "cf_d_hipleg2",
    "cf_d_siri",
];

#[derive(Debug, Clone)]
pub struct Joints {
    /// Left, then right.
    sides: [[usize; BONES.len()]; 2],
    /// The upper spine and what the chest hangs from.
    chest: [usize; 2],
    /// The bone between the buttocks.
    middle: usize,
}

/// The turns the rules go by, in degrees.
fn angles(rot: Quat) -> Vec3 {
    let (y, z, x) = rot.to_euler(EulerRot::YZX);
    Vec3::new(x, y, z).map(f32::to_degrees)
}

/// Writes some of the turns of Unity's `localEulerAngles`.
fn turn(t: &mut Trs, x: Option<f32>, y: Option<f32>, z: Option<f32>) {
    let was = t.rot.to_euler(EulerRot::YXZ);
    let or = |new: Option<f32>, was: f32| new.map_or(was, f32::to_radians);
    t.rot = Quat::from_euler(EulerRot::YXZ, or(y, was.0), or(x, was.1), or(z, was.2));
}

impl Joints {
    pub fn find(scene: &Scene, root: usize) -> Option<Joints> {
        let side = |side: &str| {
            let mut bones = [0; BONES.len()];
            for (n, name) in bones.iter_mut().zip(BONES) {
                *n = scene.find(root, &format!("{name}_{side}"))?;
            }
            Some(bones)
        };
        Some(Joints {
            sides: [side("L")?, side("R")?],
            chest: [scene.find(root, "cf_j_spine03")?, scene.find(root, "cf_d_bust00")?],
            middle: scene.find(root, "cf_d_siri_C")?,
        })
    }

    pub fn spine(&self) -> usize {
        self.chest[0]
    }

    pub fn correct(&self, scene: &mut Scene) {
        let nodes = &mut scene.nodes;
        for (bones, out) in self.sides.iter().zip([1.0, -1.0]) {
            let [arm, forearm, hand, thigh, knee, ankle, ..] = bones.map(|n| angles(nodes[n].local.rot));
            let [_, _, _, _, _, _, set @ ..] = *bones;
            let [arm1, arm2, arm3, fore1, fore2, fore3, wrist, shoulder, set @ ..] = set;
            let [fore0, elbow, elbow_back, thigh1, thigh2, thigh3, set @ ..] = set;
            let [leg0, leg1, leg2, leg3, knee_back, knee_front, crease1, crease2, buttock] = set;

            // The skin along a limb takes its twist bit by bit.
            for (n, x) in [
                (arm1, -0.8 * arm.x),
                (arm2, -0.5 * arm.x),
                (arm3, -0.2 * arm.x),
                (fore1, 0.2 * hand.x),
                (fore2, 0.5 * hand.x),
                (fore3, 0.8 * hand.x),
            ] {
                turn(&mut nodes[n].local, Some(x), None, None);
            }
            for (n, y) in [
                (thigh1, -0.8 * thigh.y),
                (thigh2, -0.5 * thigh.y),
                (thigh3, -0.2 * thigh.y),
                (leg2, 0.4 * ankle.y),
            ] {
                turn(&mut nodes[n].local, None, Some(y), None);
            }
            let skin = &mut nodes[leg3].local;
            turn(skin, Some(0.1 * ankle.x), Some(0.9 * ankle.y), Some(0.1 * ankle.z));
            turn(&mut nodes[wrist].local, None, Some(hand.y), Some(hand.z));
            // The shoulder goes up with the arm, not down.
            let up = 0.7 * out * (out * arm.z).min(0.0);
            turn(
                &mut nodes[shoulder].local,
                Some(0.7 * arm.x),
                Some(0.7 * arm.y),
                Some(up),
            );

            let bend = forearm.y * out;
            let past = |from: f32| (bend - from).max(0.0);
            let t = &mut nodes[elbow_back].local;
            turn(t, None, Some(0.25 * forearm.y), None);
            t.pos.x = out * 0.0005 * (bend + past(60.0));
            t.pos.z = 0.03 + 0.0006 * bend - 0.0003 * past(60.0);
            let t = &mut nodes[elbow].local;
            turn(t, None, Some(out * (0.2 * bend + 0.6 * past(90.0))), None);
            t.pos.x = -out * (0.0002 * bend + 0.0003 * past(90.0));
            t.pos.z = -0.025 - 0.000_03 * bend + 0.0004 * past(50.0);
            let t = &mut nodes[fore0].local;
            turn(t, None, Some(out * 0.095 * past(90.0)), None);
            t.pos.z = -0.000_33 * past(90.0);

            let bend = knee.x;
            let past = (bend - 90.0).max(0.0);
            turn(&mut nodes[leg0].local, Some(0.05 * past), None, None);
            turn(&mut nodes[leg1].local, Some(-0.05 * past), None, None);
            nodes[leg1].local.scale.x = 1.0 + 0.002 * past;
            nodes[thigh3].local.scale.x = 1.0 + 0.004 * past;
            nodes[thigh3].local.pos.z = 0.000_25 * (bend - 60.0).max(0.0);
            let t = &mut nodes[knee_back].local;
            turn(t, Some(0.25 * bend), None, None);
            t.pos.y = 0.0005 * (bend + past);
            t.pos.z = -0.03 - 0.0005 * bend + 0.001 * past;
            t.scale.x = 1.0 - 0.002 * past;
            let t = &mut nodes[knee_front].local;
            turn(t, Some(0.6 * bend), None, None);
            t.pos.y = -0.0003 * bend + 0.0001 * past;
            t.pos.z = 0.0322 - 0.0001 * (bend - past);

            let (bend, lean) = (thigh.x, thigh.z * out);
            let t = &mut nodes[crease1].local;
            turn(t, Some(0.66 * bend), None, Some(0.66 * thigh.z));
            t.pos.x = out * (0.0003 * lean - 0.0845);
            t.pos.y = 0.0315 - 0.0007 * (bend + lean);
            let t = &mut nodes[crease2].local;
            t.pos.x = out * (0.001 * lean - 0.041);
            t.pos.y = 0.0014 * bend - 0.0773 - 0.0005 * lean;
            t.pos.z = 0.0711 - 0.001_48 * bend + 0.0013 * lean;
            let t = &mut nodes[buttock].local;
            turn(t, Some(0.45 * (bend + 1.0)), None, Some(0.25 * thigh.z));
            t.pos.x = out * (0.0002 * thigh.z - 0.053);
            t.pos.y = -0.03 - 0.0001 * (lean + bend);
            // Past 80 degrees the script takes the lean the other way.
            let lean = if bend < -80.0 { -lean } else { lean };
            t.pos.z = -0.01 + 0.0001 * (lean - bend) - 0.0003 * (bend + 80.0).min(0.0);
        }

        let [left, right] = self.sides.map(|bones| nodes[bones[BONES.len() - 1]].local);
        let t = &mut nodes[self.middle].local;
        let bend = (angles(left.rot).x + angles(right.rot).x) / 2.0;
        turn(t, Some(0.8 * bend), None, None);
        t.pos.y = (left.pos.y + right.pos.y) / 2.0;
        t.pos.z = 0.25 * (left.pos.z + right.pos.z + 0.0594) - 0.01;

        let [spine, chest] = self.chest;
        let lean = angles(nodes[spine].local.rot);
        let t = &mut nodes[chest].local;
        turn(t, Some(-0.3 * lean.x), Some(-0.3 * lean.y), Some(-0.3 * lean.z));
        t.pos.y = 0.01 - 0.0003 * lean.x;
        t.pos.z = if lean.x > 0.0 { 0.0005 } else { -0.0003 } * lean.x;
    }
}
