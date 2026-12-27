// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Koikatsu's helper bones, for animations that do not carry them.
//!
//! The game's own clips hold these bones ready-made. The rules here were
//! read from what 858 of its poses hold for each turn of the joints: the
//! twist along the limbs, elbows, knees and the chest follow them to a
//! fraction of a degree and a millimetre, and the soft parts of shoulder,
//! hip and buttock to about a degree and a few millimetres. Millimetres and
//! degrees throughout; the left side's, and the right one mirrors it.

use super::rig::{degrees, keyed, mirrored, share, Limbs};
use crate::scene::{Scene, Trs};
use glam::{EulerRot, Quat, Vec3};

/// `cf_d_siri` by the way the thigh points.
#[rustfmt::skip]
const BUTTOCK: [[f32; 16]; 8] = [
    [-10.90, -9.56, -2.74, -8.57, 2.74, 0.73, -9.98, 0.08, -5.34, 8.69, -26.66, -15.17, -2.75, -6.78, -3.24, 1.51],
    [-11.87, -13.24, 7.63, 11.47, -14.03, -18.89, 13.86, -3.59, 8.93, -16.01, 12.32, 21.80, 2.63, 9.65, 6.71, 0.01],
    [-7.10, -5.88, 15.66, 7.82, 1.90, -34.33, 7.46, 2.51, -0.75, -28.36, 6.16, 8.68, 5.46, 2.52, -0.10, 0.28],
    [-75.73, -1.01, 2.49, 5.17, 0.06, 0.21, 0.78, 0.51, 0.48, -3.35, 3.27, 0.90, 0.03, -2.79, -0.36, -3.08],
    [22.65, 1.55, -15.89, -17.93, -3.07, 2.13, 1.85, 1.48, 1.07, 15.23, -8.14, 2.55, 5.03, 12.37, 6.18, 10.07],
    [-33.35, -36.67, 0.94, 25.14, -11.33, 9.87, 28.78, -5.69, 20.48, -3.76, 35.64, 42.38, 5.92, 19.87, 10.84, -6.29],
    [1222.4, 35.81, 12.66, -207.20, -4.34, -217.97, -28.02, -20.38, -28.31, -19.16, -130.62, -33.23, -5.95, 115.66, 5.15, 129.66],
    [977.98, -25.64, -4.89, 27.99, -11.76, 23.16, 31.90, -6.10, 24.46, 4.03, 24.76, 47.41, 6.76, 21.76, 11.88, -6.87],
];

/// `cf_s_leg` by the way the thigh points.
#[rustfmt::skip]
const HIP: [[f32; 25]; 9] = [
    [-6.44, -12.64, 4.96, -2.46, -3.31, -9.02, 9.93, 2.23, 2.03, -9.87, 5.44, 4.94, -2.23, 3.16, -3.11, -22.93, 1.92, 0.33, -17.56, 3.75, -3.12, -15.62, 1.99, 0.02, -4.53],
    [-2.16, 1.29, 23.23, 2.13, -5.89, -55.06, -0.81, 9.14, 26.77, -54.20, -0.70, 4.99, 1.76, 38.39, -31.03, 14.36, -2.33, 8.10, -2.50, 7.23, -18.67, -0.34, -3.99, 0.32, -29.41],
    [2.34, -1.20, 3.79, -2.15, 1.25, -13.33, 1.66, 4.59, -1.86, -8.80, 0.14, 4.08, -2.82, 1.06, -4.29, 0.61, 1.62, 7.06, 0.66, 1.22, -12.99, -0.20, 2.34, 0.99, -9.89],
    [-119.00, 28.41, 35.83, 19.67, -19.38, -65.90, -18.56, 16.70, 26.91, -104.36, 9.03, 13.20, 37.08, 53.62, -47.91, 17.97, -6.94, 14.56, 3.12, 19.19, -29.64, 33.38, 7.50, 16.76, -14.07],
    [288.40, 244.33, -65.74, 64.61, 24.92, 103.40, -46.40, -17.83, 52.02, 73.38, -52.11, -53.88, 46.99, -27.57, 18.05, 12.20, 68.02, 20.00, 205.97, -24.06, 41.73, 160.90, -31.75, -11.88, 51.44],
    [-0.47, -49.98, 3.15, -56.39, -6.99, 14.11, 25.53, 4.58, -57.03, 12.43, 34.24, 30.38, -31.28, -30.13, 11.71, 79.40, -31.07, -21.98, -102.08, 9.45, -5.01, -84.31, 20.18, 15.46, -3.44],
    [2308.3, -270.40, 74.04, -654.86, 217.83, -890.26, 703.47, 7.77, 598.96, 534.74, -202.63, -75.61, -446.79, 81.28, 206.65, -462.95, 368.12, -41.11, -21.60, -232.77, 222.59, -1042.9, -236.35, -775.92, -659.31],
    [1127.2, 630.69, -123.27, 315.95, 203.99, 220.24, -575.29, 5.44, 454.83, 297.93, -387.78, -343.32, 167.65, 258.90, -86.84, -79.76, 144.89, 199.27, 1403.6, -309.81, 68.90, 1221.1, -392.64, -82.98, -120.77],
    [2662.2, 82.29, -181.86, 208.32, 441.19, -1255.9, 812.17, 128.88, 969.04, 598.77, -920.27, -443.89, -532.65, -194.56, 271.79, -223.53, 785.73, 229.25, 236.34, -297.33, 238.03, -995.53, -427.99, -1189.2, -800.14],
];

/// `cf_d_shoulder02` by the way the upper arm points.
#[rustfmt::skip]
const SHOULDER: [[f32; 25]; 6] = [
    [0.00, 0.00, 0.00, 0.00, 0.00, -0.00, 0.00, 0.00, -0.00, 0.00, 0.00, 0.00, -0.00, 0.00, 0.00, 0.00, 0.00, -0.00, 0.00, -0.00, -0.00, 0.00, 0.00, -0.00, -0.00],
    [0.58, 0.13, -0.08, -0.39, 0.26, -0.05, -0.99, 0.05, 0.61, -0.10, -0.53, -0.01, -0.24, 0.83, -0.30, 12.65, -0.07, 0.06, -0.34, 1.06, -0.70, -0.18, 0.22, 0.77, -0.70],
    [-2.31, -13.10, -1.32, -24.55, 1.97, -5.55, -19.01, 15.50, -15.80, 0.39, -5.34, 13.15, -10.08, -1.94, 1.90, -1.88, -10.05, -3.98, -17.52, -9.62, -2.43, -9.69, -5.65, -3.13, -0.27],
    [-85.98, 5.56, 0.50, 7.01, 4.25, -1.14, -1.15, 0.57, 0.16, 0.30, -9.69, -3.91, -11.43, -1.69, -4.82, 0.45, -0.69, 0.28, -3.58, -3.55, -1.67, -3.36, -5.62, -2.66, -3.69],
    [1.85, 10.52, 1.06, 19.67, -1.59, 4.46, 15.18, -12.43, 12.62, -0.27, 4.24, -10.53, 8.00, 1.60, -1.51, 1.51, 8.08, 3.20, 14.08, 7.73, 1.95, 7.79, 4.53, 2.52, 0.22],
    [0.69, 0.12, -0.06, -0.39, 0.40, -0.02, -1.10, 0.34, 0.83, -0.09, -0.63, 0.10, -0.03, 0.96, -0.29, 15.19, 0.10, -0.03, 0.09, 1.03, -0.75, 0.06, 0.45, 0.62, -0.62],
];

/// How `cf_d_kneeF` turns, in degrees, and where it goes with the bend.
pub(super) fn knee_front(bend: f32) -> (f32, Vec3) {
    let [y, z] = keyed(&KNEE_FRONT, bend);
    (0.5 - 0.5 * bend, Vec3::new(0.0, y, z) * 1e-3)
}

/// Place of `cf_d_kneeF` along Y and Z by the bend.
#[rustfmt::skip]
const KNEE_FRONT: [(f32, [f32; 2]); 17] = [
    (0.0, [-0.65, 40.19]),
    (10.0, [5.87, 38.29]),
    (20.0, [12.05, 36.36]),
    (30.0, [17.62, 34.38]),
    (40.0, [22.18, 32.31]),
    (50.0, [25.43, 30.12]),
    (60.0, [27.10, 27.78]),
    (70.0, [26.86, 25.26]),
    (80.0, [24.47, 22.53]),
    (90.0, [19.63, 19.53]),
    (100.0, [12.24, 16.25]),
    (110.0, [2.05, 12.63]),
    (120.0, [-11.11, 8.63]),
    (130.0, [-27.35, 4.20]),
    (140.0, [-46.62, -0.68]),
    (150.0, [-69.33, -6.16]),
    (162.0, [-100.46, -13.42]),
];

/// `cf_s_kneeB` likewise, without [`KNEE_BACK_ARM`].
#[rustfmt::skip]
const KNEE_BACK: [(f32, [f32; 2]); 17] = [
    (0.0, [-388.07, 255.02]),
    (10.0, [-396.78, 259.57]),
    (20.0, [-402.56, 261.71]),
    (30.0, [-406.16, 262.30]),
    (40.0, [-407.75, 261.25]),
    (50.0, [-407.77, 259.25]),
    (60.0, [-406.62, 256.99]),
    (70.0, [-404.65, 255.31]),
    (80.0, [-402.30, 253.49]),
    (90.0, [-399.96, 250.62]),
    (100.0, [-398.05, 251.36]),
    (110.0, [-396.90, 250.79]),
    (120.0, [-396.98, 253.85]),
    (130.0, [-398.64, 256.88]),
    (140.0, [-402.15, 262.59]),
    (150.0, [-408.06, 269.78]),
    (162.0, [-418.34, 279.85]),
];

/// `cf_s_elbo` along Z and X by the bend, and its turn.
#[rustfmt::skip]
const ELBOW: [(f32, [f32; 3]); 17] = [
    (0.0, [-25.24, -0.80, 1.22]),
    (10.0, [-24.15, 2.50, -3.78]),
    (20.0, [-23.10, 5.74, -8.79]),
    (30.0, [-22.01, 8.86, -13.79]),
    (40.0, [-20.97, 11.78, -18.79]),
    (50.0, [-19.93, 14.43, -23.79]),
    (60.0, [-18.89, 16.76, -28.79]),
    (70.0, [-17.90, 18.71, -33.79]),
    (80.0, [-16.93, 20.24, -38.79]),
    (90.0, [-15.97, 21.32, -43.79]),
    (100.0, [-15.03, 21.92, -48.79]),
    (110.0, [-14.18, 22.02, -53.79]),
    (120.0, [-13.33, 21.64, -58.79]),
    (130.0, [-12.52, 20.76, -63.79]),
    (140.0, [-11.79, 19.42, -68.79]),
    (150.0, [-11.08, 17.63, -73.79]),
    (162.0, [-10.28, 15.05, -79.79]),
];

/// `cf_s_elboback` likewise.
#[rustfmt::skip]
const ELBOW_BACK: [(f32, [f32; 2]); 17] = [
    (0.0, [-358.19, -510.31]),
    (10.0, [-371.00, -522.59]),
    (20.0, [-380.37, -530.44]),
    (30.0, [-387.29, -535.48]),
    (40.0, [-391.76, -537.71]),
    (50.0, [-394.16, -537.77]),
    (60.0, [-394.71, -536.17]),
    (70.0, [-394.70, -533.46]),
    (80.0, [-393.54, -530.20]),
    (90.0, [-391.32, -526.99]),
    (100.0, [-388.89, -524.52]),
    (110.0, [-386.83, -523.38]),
    (120.0, [-384.24, -524.15]),
    (130.0, [-383.21, -527.94]),
    (140.0, [-382.55, -534.98]),
    (150.0, [-383.30, -546.77]),
    (162.0, [-386.13, -566.21]),
];

/// What [`KNEE_BACK`] and [`ELBOW_BACK`] leave out: an arm that turns with
/// the bone, along the same two axes.
const KNEE_BACK_ARM: [f32; 2] = [388.9, -312.6];
const ELBOW_BACK_ARM: [f32; 2] = [390.5, 513.5];

/// The bones a side's rules read, then the ones they set.
const READ: [&str; 6] = [
    "cf_j_arm00",
    "cf_j_forearm01",
    "cf_j_hand",
    "cf_j_thigh00",
    "cf_j_leg01",
    "cf_j_leg03",
];
const SET: [&str; 17] = [
    "cf_d_arm01",
    "cf_d_arm02",
    "cf_d_arm03",
    "cf_d_forearm02",
    "cf_d_wrist",
    "cf_d_thigh01",
    "cf_d_thigh02",
    "cf_d_thigh03",
    "cf_d_leg02",
    "cf_d_leg03",
    "cf_d_kneeF",
    "cf_s_kneeB",
    "cf_s_elbo",
    "cf_s_elboback",
    "cf_d_siri",
    "cf_s_leg",
    "cf_d_shoulder02",
];

type Side = ([usize; READ.len()], [(usize, Trs); SET.len()]);

/// The helper bones of a Koikatsu character and what drives them.
#[derive(Debug, Clone)]
pub struct Helpers {
    /// Left, then right.
    sides: [Side; 2],
    /// The upper spine, and the bone both breasts hang from.
    chest: (usize, (usize, Trs)),
}

/// `x^i y^(d-i)` up to the degree, then the same times `z` up to one
/// less, summed with a row of shares.
fn along<const N: usize>(shares: &[f32; N], way: Vec3) -> f32 {
    // The number of terms gives the degree: 16 for 3, 25 for 4.
    let degree = (N as f32).sqrt() as i32 - 1;
    let mut terms = shares.iter();
    let mut sum = 0.0;
    for (top, by) in [(degree, 1.0), (degree - 1, way.z)] {
        for d in 0..=top {
            for i in 0..=d {
                let share = terms.next().copied().unwrap_or_default();
                sum += share * by * way.x.powi(i) * way.y.powi(d - i);
            }
        }
    }
    sum
}

/// A turn given as its axis times its degrees.
fn about([x, y, z]: [f32; 3]) -> Quat {
    Quat::from_scaled_axis(Vec3::new(x, y, z) * std::f32::consts::PI / 180.0)
}

/// `arm` turned by `degrees`, added to a place in the same plane.
fn swung([a, b]: [f32; 2], arm: [f32; 2], degrees: f32) -> [f32; 2] {
    let (sin, cos) = degrees.to_radians().sin_cos();
    [a + cos * arm[0] - sin * arm[1], b + sin * arm[0] + cos * arm[1]]
}

impl Helpers {
    /// Finds the bones while they stand as the body has them.
    pub fn find(scene: &Scene, root: usize) -> Option<Helpers> {
        let rest = |n: usize| (n, scene.nodes[n].local);
        let side = |side: &str| {
            let node = |name: &str| scene.find(root, &format!("{name}_{side}"));
            let mut read = [0; READ.len()];
            for (n, name) in read.iter_mut().zip(READ) {
                *n = node(name)?;
            }
            let mut set = [(0, Trs::default()); SET.len()];
            for (s, name) in set.iter_mut().zip(SET) {
                *s = rest(node(name)?);
            }
            Some((read, set))
        };
        Some(Helpers {
            sides: [side("L")?, side("R")?],
            chest: (
                scene.find(root, "cf_j_spine03")?,
                rest(scene.find(root, "cf_d_bust00")?),
            ),
        })
    }

    /// Every bone [`Helpers::drive`] sets, with its place at rest.
    pub fn rests(&self) -> impl Iterator<Item = &(usize, Trs)> {
        self.sides.iter().flat_map(|(_, set)| set).chain([&self.chest.1])
    }

    /// The joints each side's rules read, and the upper spine.
    pub fn joints(&self) -> ([[usize; READ.len()]; 2], usize) {
        ([self.sides[0].0, self.sides[1].0], self.chest.0)
    }

    /// Sets the bones of these limbs for the pose the joints hold.
    pub fn drive(&self, scene: &mut Scene, limbs: Limbs) {
        for (right, (read, set)) in [false, true].into_iter().zip(&self.sides) {
            let joints = read.map(|n| mirrored(right, scene.nodes[n].local).rot);
            let rests = set.map(|(_, rest)| mirrored(right, rest));
            for (((node, _), local), name) in set.iter().zip(drive_side(&joints, &rests)).zip(SET) {
                if limbs.hold(right, name) {
                    scene.nodes[*node].local = mirrored(right, local);
                }
            }
        }
        if !limbs.chest {
            return;
        }
        let (spine, (node, rest)) = self.chest;
        let turn = -0.35 * degrees(scene.nodes[spine].local.rot, 0);
        let (sin, cos) = turn.to_radians().sin_cos();
        let local = &mut scene.nodes[node].local;
        *local = rest;
        local.rot = Quat::from_rotation_x(turn.to_radians());
        // Upright, it is where the body has it.
        local.pos.y += (-49.14 * sin - 1.56 * (cos - 1.0)) / 1000.0;
        local.pos.z += (-65.53 * sin - 2.08 * (cos - 1.0)) / 1000.0;
    }
}

/// One side's helper bones for the turns of its joints, both given as the
/// left side's.
fn drive_side(joints: &[Quat; READ.len()], rests: &[Trs; SET.len()]) -> [Trs; SET.len()] {
    let [arm, forearm, hand, thigh, knee, ankle] = *joints;
    let mut out = *rests;
    let x = |d: f32| Quat::from_rotation_x(d.to_radians());
    let y = |d: f32| Quat::from_rotation_y(d.to_radians());
    let place = |v: [f32; 3]| Vec3::from(v) / 1000.0;
    // The skin along a limb takes its twist bit by bit.
    let (twist, turn) = (degrees(arm, 0), degrees(thigh, 1));
    for (i, w) in [0.6, 0.5, 0.2].into_iter().enumerate() {
        out[i].rot = x(-share(twist, w));
    }
    let twist = degrees(hand, 0);
    out[3].rot = x(share(twist, 0.45));
    out[4].rot = x(twist);
    for (i, w) in [0.75, 0.5, 0.25].into_iter().enumerate() {
        out[5 + i].rot = y(-share(turn, w));
    }
    let ankle = ankle.to_euler(EulerRot::YZX).0.to_degrees();
    out[8].rot = y(0.5 * ankle);
    out[9].rot = y(ankle);

    let bend = degrees(knee, 0);
    let (half, front) = knee_front(bend);
    out[10].rot = x(half);
    out[10].pos = front;
    let [py, pz] = swung(keyed(&KNEE_BACK, bend), KNEE_BACK_ARM, half);
    out[11].rot = x(half);
    out[11].pos = place([0.0, py, pz]);

    let bend = degrees(forearm, 1);
    let [pz, px, turn] = keyed(&ELBOW, bend);
    out[12].rot = y(turn);
    out[12].pos = place([px, 0.0, pz]);
    let [pz, px] = swung(keyed(&ELBOW_BACK, bend), ELBOW_BACK_ARM, turn);
    out[13].rot = y(turn);
    out[13].pos = place([px, 0.0, pz]);

    let down = thigh * Vec3::NEG_Y;
    let soft = BUTTOCK.map(|row| along(&row, down));
    out[14].rot = about([soft[0], soft[1], soft[2]]);
    out[14].pos = place([soft[3], soft[4], soft[5]]);
    out[14].scale = Vec3::new(soft[6], soft[7], 1000.0) / 1000.0;
    let soft = HIP.map(|row| along(&row, down));
    out[15].rot = about([soft[0], soft[1], soft[2]]);
    out[15].pos = place([soft[3], soft[4], soft[5]]);
    out[15].scale = place([soft[6], soft[7], soft[8]]);
    let soft = SHOULDER.map(|row| along(&row, arm * Vec3::NEG_X));
    out[16].rot = about([soft[0], soft[1], soft[2]]);
    out[16].pos = place([soft[3], soft[4], soft[5]]);
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_terms_run_from_the_constant_to_the_highest() {
        let mut shares = [0.0; 16];
        shares[0] = 5.0;
        shares[1] = 1.0; // y
        shares[2] = 2.0; // x
        shares[9] = 1.0; // x^3
        shares[10] = 3.0; // z
        shares[15] = 1.0; // z x^2
        let way = Vec3::new(0.5, -0.25, 2.0);
        assert!((along(&shares, way) - (5.0 - 0.25 + 1.0 + 0.125 + 6.0 + 0.5)).abs() < 1e-5);
    }

    #[test]
    fn the_rules_give_what_the_games_clips_hold() {
        let Some(dir) = rk_core::Config::load().ok().map(|c| c.game_dir) else {
            eprintln!("skipped: no Koikatsu");
            return;
        };
        let Ok(card) = rk_card::Card::load(dir.join("UserData/chara/female/Simple.png")) else {
            eprintln!("skipped: no card");
            return;
        };
        let game = rk_vfs::Game::open_user(&[]).unwrap();
        let options = crate::BuildOptions {
            settle_frames: 0,
            ..Default::default()
        };
        let mut chara = crate::build(&game, &card, &options).unwrap();
        let helpers = Helpers::find(&chara.scene, chara.animator).expect("the helper bones");
        let skeleton = crate::motion::Skeleton::of_any(&chara.scene, chara.animator);
        for state in ["Stand_D_00", "Fmannequin_00", "Stand_00_00", "Stand_03_00"] {
            let Ok(motion) = crate::motion::load(
                &game,
                "custom/custompose.unity3d",
                "custom_pose",
                state,
                None,
                &chara.parameters,
            ) else {
                continue;
            };
            let bound = motion.bind(&skeleton);
            assert!(!bound.needs_helpers(), "{state} is Koikatsu's own");
            bound.apply(&mut chara.scene, 0.0);
            let theirs: Vec<(usize, Trs)> = helpers
                .rests()
                .map(|(n, _)| (*n, chara.scene.nodes[*n].local))
                .collect();
            helpers.drive(&mut chara.scene, super::super::rig::Limbs::ALL);
            for (node, theirs) in theirs {
                let (name, ours) = (&chara.scene.nodes[node].name, chara.scene.nodes[node].local);
                let off = ours.rot.angle_between(theirs.rot).to_degrees();
                assert!(off < 4.0, "{state} {name}: {off} degrees");
                let off = ours.pos.distance(theirs.pos) * 1000.0;
                assert!(off < 6.0, "{state} {name}: {off} mm");
            }
        }
    }
}
