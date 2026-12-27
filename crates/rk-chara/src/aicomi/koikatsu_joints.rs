// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Koikatsu's own joint correction (`ExpressionBone.LateUpdate`), which
//! CharaStudio runs on every character when its joint correction is on. The
//! game itself never does: its animations carry these bones already moved.
//!
//! It writes only some of a bone's values; the rest stay as they were.

use super::rig::Limbs;
use crate::scene::{Scene, Trs};
use glam::{EulerRot, Quat, Vec3};

const BONES: [&str; 25] = [
    "cf_j_shoulder",
    "cf_j_arm00",
    "cf_j_forearm01",
    "cf_j_hand",
    "cf_j_middle01",
    "cf_j_thigh00",
    "cf_j_leg01",
    "cf_j_leg03",
    "cf_d_shoulder02",
    "cf_d_arm01",
    "cf_d_arm02",
    "cf_d_arm03",
    "cf_s_elbo",
    "cf_s_elboback",
    "cf_d_forearm02",
    "cf_d_wrist",
    "cf_d_hand",
    "cf_s_leg",
    "cf_d_siri",
    "cf_d_thigh01",
    "cf_d_thigh02",
    "cf_d_thigh03",
    "cf_d_leg02",
    "cf_s_kneeB",
    "cf_d_kneeF",
];

#[derive(Debug, Clone)]
pub struct Joints {
    /// Left, then right.
    sides: [[usize; BONES.len()]; 2],
    /// The upper spine and what the chest hangs from.
    chest: [usize; 2],
    waist: usize,
    height: usize,
    /// Where the hands' own skin bones are at rest: only this moves them.
    hands: [(usize, Trs); 2],
}

/// The turns of a bone in one of the script's orders, changed and put back.
fn turned(t: &mut Trs, order: EulerRot, change: impl Fn(&mut Vec3)) {
    let mut v = angles(t.rot, order);
    change(&mut v);
    let [x, y, z] = v.map(f32::to_radians).to_array();
    t.rot = match order {
        EulerRot::ZXY => Quat::from_euler(order, z, x, y),
        EulerRot::YZX => Quat::from_euler(order, y, z, x),
        EulerRot::YXZ => Quat::from_euler(order, y, x, z),
        _ => Quat::from_euler(EulerRot::ZYX, z, y, x),
    };
}

fn angles(rot: Quat, order: EulerRot) -> Vec3 {
    let (a, b, c) = rot.to_euler(order);
    match order {
        EulerRot::ZXY => Vec3::new(b, c, a),
        EulerRot::YZX => Vec3::new(c, a, b),
        EulerRot::YXZ => Vec3::new(b, a, c),
        _ => Vec3::new(c, b, a),
    }
    .map(f32::to_degrees)
}

impl Joints {
    pub fn find(scene: &Scene, root: usize) -> Option<Joints> {
        let side = |side: &str| {
            let node = |name: &str| scene.find(root, &format!("{name}_{side}"));
            let mut bones = [0; BONES.len()];
            for (n, name) in bones.iter_mut().zip(BONES) {
                *n = node(name)?;
            }
            Some(bones)
        };
        let sides = [side("L")?, side("R")?];
        Some(Joints {
            chest: [scene.find(root, "cf_j_spine03")?, scene.find(root, "cf_d_bust00")?],
            waist: scene.find(root, "cf_j_waist02")?,
            height: scene.find(root, "cf_n_height")?,
            hands: sides.map(|bones| (bones[16], scene.nodes[bones[16]].local)),
            sides,
        })
    }

    pub fn hands(&self) -> &[(usize, Trs)] {
        &self.hands
    }

    pub fn correct(&self, scene: &mut Scene, limbs: Limbs) {
        for (i, out) in [1.0, -1.0].into_iter().enumerate() {
            if limbs.arms[i] {
                self.arm(scene, i, out);
            }
            if limbs.legs[i] {
                self.leg(scene, i, out);
            }
        }
        if limbs.chest {
            let [spine, chest] = self.chest;
            let lean = angles(scene.nodes[spine].local.rot, EulerRot::ZYX);
            let t = &mut scene.nodes[chest].local;
            turned(t, EulerRot::ZYX, |v| *v = -0.35 * lean);
            t.pos.y = -0.0081 + 0.0003 * lean.x;
            t.pos.z = 0.0004 * lean.x;
        }
    }

    /// `out` is 1 on the left and -1 on the right.
    fn arm(&self, scene: &mut Scene, side: usize, out: f32) {
        let bones = self.sides[side];
        let [shoulder, arm, forearm, hand, middle, ..] = bones;
        let [_, _, _, _, _, _, _, _, shoulder2, arm1, arm2, arm3, elbow, elbow_back, fore2, wrist, palm, ..] = bones;

        let elbow_at = scene.world_of(forearm).w_axis.truncate();
        let away = scene.world_of(shoulder).inverse().transform_point3(elbow_at) - Vec3::Y * 0.3;
        let near = (0.3 - away.y.abs()).max(0.0);
        let arm_x = scene.nodes[arm].local.pos.x;
        let t = &mut scene.nodes[shoulder2].local;
        t.pos.x = arm_x - out * 0.03 * (near + away.z.abs());
        t.pos.y = 0.2 * near;
        t.pos.z = -0.06 * away.z;
        turned(t, EulerRot::YZX, |v| {
            v.y = out * 50.0 * away.z;
            v.z = -out * 250.0 * near;
        });

        let twist = angles(scene.nodes[arm].local.rot, EulerRot::ZYX).x;
        for (n, share) in [(arm1, 0.6), (arm2, 0.5), (arm3, 0.125)] {
            turned(&mut scene.nodes[n].local, EulerRot::ZYX, |v| v.x = -share * twist);
        }

        let bend = angles(scene.nodes[forearm].local.rot, EulerRot::ZXY).y;
        let t = &mut scene.nodes[elbow].local;
        turned(t, EulerRot::ZXY, |v| v.y = -0.5 * bend);
        t.pos.x = 0.022 * (bend * 0.015).sin();
        t.pos.z = -0.025 + out * 0.018 * ((bend - 1.0) * 0.006).sin();
        let t = &mut scene.nodes[elbow_back].local;
        turned(t, EulerRot::ZXY, |v| v.y = -0.5 * bend);
        t.pos.x = -1.2 * (bend * 0.0039).tan();
        t.pos.z = 0.03 + out * (0.76 * (bend * 0.009).sin() - 1.6 * (bend * 0.0022).tan());

        let twist = angles(scene.nodes[hand].local.rot, EulerRot::ZYX).x;
        let [fore_world, hand_world, middle_world] = [forearm, hand, middle].map(|n| scene.world_of(n));
        let (_, fore_turn, _) = fore_world.to_scale_rotation_translation();
        let (_, hand_turn, hand_at) = hand_world.to_scale_rotation_translation();
        let up = (fore_turn.inverse() * (middle_world.w_axis.truncate() - hand_at))
            .y
            .max(0.0);
        let lift = 1.5 * (up * 100.0).to_radians().sin();
        let t = &mut scene.nodes[palm].local;
        t.pos.x = -out * (0.025 - lift);
        t.pos.y = lift;
        let top = hand_at + hand_turn * Vec3::new(-out * 0.01, 0.01, 0.0);
        let top = fore_world.inverse().transform_point3(top);
        let lean = top.z.atan2(top.y).to_degrees();
        turned(&mut scene.nodes[wrist].local, EulerRot::YXZ, |v| v.x = lean);
        turned(&mut scene.nodes[fore2].local, EulerRot::ZYX, |v| v.x = 0.45 * twist);
    }

    fn leg(&self, scene: &mut Scene, side: usize, out: f32) {
        let bones = self.sides[side];
        let [_, _, _, _, _, thigh, knee, ankle, ..] = bones;
        let [.., groin, buttock, thigh1, thigh2, thigh3, leg2, knee_back, knee_front] = bones;

        let waist = scene.world_of(self.waist);
        let (_, hips, _) = waist.to_scale_rotation_translation();
        let knee_at = scene.world_of(knee).w_axis.truncate();
        let hip_at = scene.world_of(thigh).w_axis.truncate();
        let tall = scene.nodes[self.height].local.scale.y;
        // How far the knee is over the hip.
        let over = ((hips.inverse() * (knee_at - hip_at)).y / tall * 10.0).max(0.0);
        let goal = Vec3::new(-out * 0.083, 0.4, -0.008);
        let way = (waist.inverse().transform_point3(knee_at) - goal) * -10.0;
        let (x, ahead, short) = (way.x * out, way.z, 8.849 - way.y);
        let turn = |t: &mut Trs, x: f32, y: f32, z: f32| turned(t, EulerRot::ZYX, |v| *v = Vec3::new(x, y, z));
        let t = &mut scene.nodes[groin].local;
        t.pos.x = -out * 0.1 * (1.0 + 0.2 * x + 0.06 * (1.1 * ahead.abs() - short));
        t.pos.y = 0.1 * (1.0 + 0.4 * short + 0.2 * x + 0.6 * over);
        t.pos.z = 0.1 * (-0.2 * ahead + 0.05 * x - 0.4 * over);
        turn(
            t,
            6.0 * ahead - 2.0 * x - 5.0 * over,
            out * (-12.0 * x - 3.0 * ahead),
            -out * x,
        );
        t.scale = Vec3::new(0.2, 0.0, 0.3) * ahead.abs() + Vec3::new(0.0, 0.4, 0.3) * over + 1.0;
        // The script works out a turn for the buttock too, but never sets it.
        let t = &mut scene.nodes[buttock].local;
        t.pos.x = out * 0.1 * (-0.7 + 0.01 * x - 0.02 * x.abs() - 0.005 * ahead.abs());
        t.pos.y = 0.1 * (0.01 * short + 0.02 * ahead.abs() + 0.04 * x);
        t.pos.z = 0.1 * (-0.03 * short - 0.03 * (ahead - 3.0 * over) - 0.02 * x.abs());
        t.scale.x = 1.0 + 0.02 * ahead.abs();
        t.scale.y = 1.0 + 0.01 * over;

        let twist = angles(scene.nodes[thigh].local.rot, EulerRot::ZYX).y;
        for (n, share) in [(thigh1, 0.75), (thigh2, 0.5), (thigh3, 0.25)] {
            turned(&mut scene.nodes[n].local, EulerRot::ZYX, |v| v.y = -share * twist);
        }
        let bend = angles(scene.nodes[knee].local.rot, EulerRot::ZYX).x;
        let t = &mut scene.nodes[knee_back].local;
        turned(t, EulerRot::ZYX, |v| {
            v.x = -0.5 * bend;
            v.z = out * 0.1 * bend;
        });
        t.pos.y = 0.1 * (-0.048 * bend + 1.1 * (bend * 0.01).sin());
        t.pos.z = 0.1 * (-0.6 - 4.0 * (bend * 0.0115).sin() + 5.0 * (bend * 0.0032).tan());
        let t = &mut scene.nodes[knee_front].local;
        turned(t, EulerRot::ZYX, |v| v.x = -0.5 * bend);
        t.pos.y = 0.1 * (1.8 * (bend * 0.012).sin() - 4.5 * (bend * 0.00335).tan());
        t.pos.z = 0.1 * (0.4 + 0.0125 * bend - 4.5 * (bend * 0.0032).tan());

        let twist = angles(scene.nodes[ankle].local.rot, EulerRot::ZYX).y;
        turned(&mut scene.nodes[leg2].local, EulerRot::ZYX, |v| v.y = 0.5 * twist);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// CharaStudio's captures hold the bones as the script left them, so it
    /// has nothing to change there.
    #[test]
    fn the_script_agrees_with_charastudio() {
        let Some(game) = std::env::var_os("RENKATSU_GAME_DIR") else {
            eprintln!("skipped: no RENKATSU_GAME_DIR");
            return;
        };
        let captures = std::path::Path::new(&game).join("UserData/renkatsu/out/batch");
        let Ok(files) = std::fs::read_dir(captures) else {
            eprintln!("skipped: no captures");
            return;
        };
        let mut worst: std::collections::BTreeMap<String, (f32, f32, f32)> = Default::default();
        let mut poses = 0;
        let all = Limbs {
            arms: [true; 2],
            legs: [true; 2],
            chest: true,
        };
        for file in files.map(|f| f.unwrap().path()) {
            let name = file.file_name().unwrap().to_string_lossy();
            if !name.ends_with(".json") || name.contains(".bp-") {
                continue;
            }
            let capture: serde_json::Value = serde_json::from_slice(&std::fs::read(&file).unwrap()).unwrap();
            let Some(bones) = capture["bones"].as_array() else {
                continue;
            };
            let floats = |v: &serde_json::Value| -> Vec<f32> {
                let all = v.as_array().unwrap().iter();
                all.map(|n| n.as_f64().unwrap() as f32).collect()
            };
            let mut scene = Scene::default();
            for bone in bones {
                let (node, parent) = (scene.nodes.len(), bone["parent"].as_u64().map(|p| p as usize));
                if let Some(parent) = parent {
                    scene.nodes[parent].children.push(node);
                }
                scene.nodes.push(crate::scene::Node {
                    name: bone["name"].as_str().unwrap().into(),
                    parent,
                    children: Vec::new(),
                    active: true,
                    local: Trs {
                        pos: Vec3::from_slice(&floats(&bone["t"])),
                        rot: Quat::from_slice(&floats(&bone["r"])),
                        scale: Vec3::from_slice(&floats(&bone["s"])),
                    },
                });
            }
            let Some(joints) = Joints::find(&scene, 0) else {
                continue;
            };
            let theirs: Vec<Trs> = scene.nodes.iter().map(|n| n.local).collect();
            joints.correct(&mut scene, all);
            // Unity's angles flip past a right angle and the script starts
            // from its own last result, so there a wrist jumps between two
            // turns from frame to frame. Either is right.
            let wrists = joints.sides.map(|bones| bones[15]);
            let again = wrists.map(|n| std::mem::replace(&mut scene.nodes[n].local.rot, Quat::IDENTITY));
            joints.correct(&mut scene, all);
            for (wrist, again) in wrists.into_iter().zip(again) {
                let first = &mut scene.nodes[wrist].local.rot;
                let theirs = theirs[wrist].rot;
                if again.angle_between(theirs) < first.angle_between(theirs) {
                    *first = again;
                }
            }
            poses += 1;
            for (node, theirs) in scene.nodes.iter().zip(theirs) {
                let off = worst.entry(node.name.clone()).or_default();
                off.0 = off.0.max((node.local.pos - theirs.pos).length() * 1000.0);
                off.1 = off.1.max(node.local.rot.angle_between(theirs.rot).to_degrees());
                off.2 = off.2.max((node.local.scale - theirs.scale).length());
            }
        }
        println!("{poses} poses");
        for (name, (mm, degrees, scale)) in &worst {
            if *mm > 0.05 || *degrees > 0.1 || *scale > 1e-3 {
                println!("{name}: {mm:.3} mm, {degrees:.3} degrees, {scale:.4}");
            }
        }
        assert!(worst.values().all(|w| w.0 < 0.05 && w.1 < 0.1 && w.2 < 1e-3));
    }
}
