// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Koikatsu's animations on AiComi's skeleton, and AiComi's on Koikatsu's.
//!
//! The two skeletons share their joints but not the bones between them, so
//! from the shoulders on a clip's paths lead nowhere, and AiComi's finger
//! bones are half a turn round their Z axis against Koikatsu's. A clip of
//! the other game therefore plays on a stand-in with that game's joints
//! ([`Retarget`]), whose turns are then carried over. Limbs keep the
//! character's lengths; the hips are placed so that the hip joints stand as
//! high over the ankles as in the clip's game, by the length of the legs.
//!
//! Elbows, knees, the twist along the limbs, shoulders, buttocks, the crease
//! of the hips and what the skirt hangs from are helper bones that AiComi's
//! own clips carry ready-made. Their rules ([`Helpers`]) were read from what those clips
//! hold for each turn of the joints. Koikatsu's are in `koikatsu_rig`.

use crate::motion::Skeleton;
use crate::scene::{Node, Scene, Trs};
use glam::{EulerRot, Quat, Vec3};
use rk_unityfs::animation::crc32;

/// Koikatsu's joints, each with the bone above it and where it sits there.
/// Paired ones are the left side's. The bones between that no clip writes are
/// there for the paths, and for where they put the next one.
const JOINTS: [(&str, &str, [f32; 3]); 11] = [
    ("cf_n_height", "cf_j_root", [0.0; 3]),
    ("cf_j_hips", "cf_n_height", [0.0, 1.1435, 0.0]),
    ("cf_j_spine01", "cf_j_hips", [0.0, 0.005, 0.0]),
    ("cf_j_spine02", "cf_j_spine01", [0.0, 0.09, -0.006_59]),
    ("cf_j_spine03", "cf_j_spine02", [0.0, 0.09, -0.010_17]),
    ("cf_j_neck", "cf_j_spine03", [0.0, 0.121_92, 0.0]),
    ("cf_j_head", "cf_j_neck", [0.0, 0.065, 0.0]),
    ("cf_j_waist01", "cf_j_hips", [0.0, -0.005, 0.0]),
    ("cf_j_waist02", "cf_j_waist01", [0.0, -0.135_26, -0.016_59]),
    ("cf_d_shoulder", "cf_j_spine03", [-0.015_63, 0.0847, -0.007]),
    ("cf_j_shoulder", "cf_d_shoulder", [0.0; 3]),
];
const LIMBS: [(&str, &str, [f32; 3]); 8] = [
    ("cf_j_arm00", "cf_j_shoulder", [-0.094_01, 0.0, 0.0]),
    ("cf_j_forearm01", "cf_j_arm00", [-0.253, 0.0, 0.0]),
    ("cf_j_hand", "cf_j_forearm01", [-0.25, 0.0, 0.0]),
    ("cf_s_hand", "cf_j_hand", [0.0; 3]),
    ("cf_j_thigh00", "cf_j_waist02", [-0.083_04, -0.025, 0.0]),
    ("cf_j_leg01", "cf_j_thigh00", [0.0, -0.46, 0.0]),
    ("cf_j_leg03", "cf_j_leg01", [0.0, -0.435, 0.0]),
    ("cf_j_foot", "cf_j_leg03", [0.0, -0.05, -0.010_04]),
];
/// Where a finger starts on the hand, and how far its next two joints are.
const FINGERS: [(&str, [f32; 3], [f32; 2]); 5] = [
    ("thumb", [-0.0023, -0.0095, 0.023_71], [0.034, 0.025]),
    ("index", [-0.056_01, 0.001_09, 0.020_92], [0.0311, 0.0207]),
    ("middle", [-0.058_51, 0.003_68, 0.005_39], [0.0342, 0.0228]),
    ("ring", [-0.053_91, 0.000_76, -0.009_29], [0.0326, 0.0217]),
    ("little", [-0.046_74, -0.005_46, -0.022_43], [0.0285, 0.0155]),
];

/// The same for AiComi, whose fingers run the other way along X.
const AICOMI_JOINTS: [(&str, &str, [f32; 3]); 10] = [
    ("cf_n_height", "cf_j_root", [0.0; 3]),
    ("cf_j_hips", "cf_n_height", [0.0, 1.0785, 0.0]),
    ("cf_j_spine01", "cf_j_hips", [0.0, -0.016_88, 0.0]),
    ("cf_j_spine02", "cf_j_spine01", [0.0, 0.082_19, -0.001_86]),
    ("cf_j_spine03", "cf_j_spine02", [0.0, 0.108_23, -0.014_69]),
    ("cf_j_neck", "cf_j_spine03", [0.0, 0.139_46, -0.029_31]),
    ("cf_j_head", "cf_j_neck", [0.0, 0.074_45, 0.0]),
    ("cf_j_waist01", "cf_j_hips", [0.0, 0.004_85, 0.0]),
    ("cf_j_waist02", "cf_j_waist01", [0.0, -0.067, -0.04]),
    ("cf_j_shoulder", "cf_j_spine03", [-0.010_23, 0.100_76, -0.021_45]),
];
const AICOMI_LIMBS: [(&str, &str, [f32; 3]); 8] = [
    ("cf_j_arm00", "cf_j_shoulder", [-0.100_05, 0.0, 0.0]),
    ("cf_j_forearm01", "cf_j_arm00", [-0.2175, 0.0, 0.0]),
    ("cf_j_hand", "cf_j_forearm01", [-0.2025, 0.0, 0.0]),
    ("cf_s_hand_sub", "cf_j_hand", [0.0; 3]),
    ("cf_j_thigh00", "cf_j_waist02", [-0.084_19, -0.039_58, 0.012_36]),
    ("cf_j_leg01", "cf_j_thigh00", [0.0, -0.4513, 0.0]),
    ("cf_j_leg03", "cf_j_leg01", [0.0, -0.4403, 0.0]),
    ("cf_j_foot", "cf_j_leg03", [0.0, -0.045, 0.0]),
];
const AICOMI_FINGERS: [(&str, [f32; 3], [f32; 2]); 5] = [
    ("thumb", [0.0093, -0.010_48, 0.009_98], [-0.0423, -0.0237]),
    ("index", [-0.048_62, -0.003_61, 0.020_03], [-0.0284, -0.0215]),
    ("middle", [-0.051_97, 0.001_23, 0.002_46], [-0.0323, -0.0223]),
    ("ring", [-0.048_74, -0.001_67, -0.013_06], [-0.0291, -0.0221]),
    ("little", [-0.041_22, -0.007_74, -0.024_49], [-0.0249, -0.0187]),
];

/// The games in the order the pairs of numbers here have them.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Game {
    Koikatsu = 0,
    Aicomi = 1,
}

impl Game {
    /// The game a skeleton is of, by what its shoulder hangs on.
    pub fn of(scene: &Scene, root: usize) -> Option<Game> {
        let shoulder = scene.find(root, "cf_j_shoulder_L")?;
        match scene.nodes[scene.nodes[shoulder].parent?].name.as_str() {
            "cf_j_spine03" => Some(Game::Aicomi),
            "cf_d_shoulder_L" => Some(Game::Koikatsu),
            _ => None,
        }
    }

    pub fn other(self) -> Game {
        match self {
            Game::Koikatsu => Game::Aicomi,
            Game::Aicomi => Game::Koikatsu,
        }
    }

    /// Its joints and nothing else, below the node 0.
    fn stand_in(self) -> Scene {
        let (joints, limbs, fingers, hand) = match self {
            Game::Koikatsu => (&JOINTS[..], &LIMBS, &FINGERS, "cf_s_hand"),
            Game::Aicomi => (&AICOMI_JOINTS[..], &AICOMI_LIMBS, &AICOMI_FINGERS, "cf_s_hand_sub"),
        };
        let mut scene = Scene::default();
        let top = scene.add_node("", None, Trs::default());
        scene.add_node("cf_j_root", Some(top), Trs::default());
        let mut add = |name: &str, parent: &str, pos: [f32; 3]| {
            if scene.find(top, name).is_none() {
                let parent = scene.find(top, parent);
                let local = Trs {
                    pos: pos.into(),
                    ..Trs::default()
                };
                scene.add_node(name, parent, local);
            }
        };
        let sided = |name: &str, side: &str| {
            let paired = name.contains("shoulder") || limbs.iter().any(|(n, _, _)| *n == name);
            if paired {
                format!("{name}_{side}")
            } else {
                name.to_owned()
            }
        };
        for (side, out) in [("L", 1.0), ("R", -1.0)] {
            for &(name, parent, [x, y, z]) in joints.iter().chain(limbs) {
                add(&sided(name, side), &sided(parent, side), [x * out, y, z]);
            }
            add(&format!("cf_j_toes_{side}"), &format!("cf_j_foot_{side}"), [0.0; 3]);
            for &(finger, [x, y, z], bones) in fingers {
                let mut parent = format!("{hand}_{side}");
                for n in 1..=3 {
                    let name = format!("cf_j_{finger}0{n}_{side}");
                    let pos = if n == 1 { [x, y, z] } else { [-bones[n - 2], 0.0, 0.0] };
                    add(&name, &parent, [pos[0] * out, pos[1], pos[2]]);
                    parent = name;
                }
            }
        }
        super::spots::add(self, &mut scene, top);
        scene
    }
}

/// Where the middle between the hip joints is below `cf_j_waist02`.
const HIP_JOINTS: [Vec3; 2] = [Vec3::new(0.0, -0.025, 0.0), Vec3::new(0.0, -0.039_58, 0.012_36)];
/// Thigh, shin and ankle, and how high the ankle stands: Koikatsu's, then
/// AiComi's.
const LEG: [f32; 2] = [0.46 + 0.435 + 0.05, 0.4513 + 0.4403 + 0.045];
const ANKLE: [f32; 2] = [0.034, 0.0413];

/// A joint of the stand-in and the bone it moves.
#[derive(Debug, Clone, Copy)]
struct Joint {
    from: usize,
    to: usize,
    /// Fingers: the bone, and the one above it, have their axes half a turn
    /// round Z.
    turned: [bool; 2],
    /// The bone everything hangs on, which some clips move to where the
    /// character is beside a partner or on a seat.
    places: bool,
    /// Keeps its own size.
    shaft: bool,
}

/// The other game's joints as a stand-in, and the bones of a character they
/// move.
#[derive(Debug, Clone)]
pub struct Retarget {
    /// The character's game.
    game: Game,
    stand_in: Vec<Node>,
    skeleton: Skeleton,
    joints: Vec<Joint>,
    /// The paths only the stand-in has, which tell its game's clips.
    own: Vec<u32>,
    /// In the stand-in, then in the character: hips, `cf_j_waist01` and
    /// `cf_j_waist02`.
    waist: [[usize; 3]; 2],
    /// Keeps hands where they rest; none for a skeleton without arms.
    reach: Option<super::reach::Reach>,
    /// What others hold on to.
    spots: super::spots::Spots,
}

/// Soft parts, which are in the stand-in only for the spots that hang on
/// them. Each body keeps its own.
fn is_soft(name: &str) -> bool {
    ["kokan", "siri", "bust"].iter().any(|b| name.contains(b))
}

impl Retarget {
    /// For the character whose Animator is at `root`; none unless the
    /// skeleton is one of the two games'.
    pub fn of(scene: &Scene, root: usize) -> Option<Retarget> {
        let game = Game::of(scene, root)?;
        let (stand_in, top) = (game.other().stand_in(), 0);
        let finger = |name: &str| FINGERS.iter().any(|(f, ..)| name.starts_with(&format!("cf_j_{f}0")));
        let mut joints = Vec::new();
        for (from, node) in stand_in.nodes.iter().enumerate() {
            let above = node.parent.map_or("", |p| &stand_in.nodes[p].name);
            // The man's own, which the games name apart.
            let shaft = node.name.contains("_J_dan") || node.name.contains("_j_dan");
            let name = match (shaft, game) {
                (false, _) => node.name.clone(),
                (true, Game::Koikatsu) => node.name.replace("cf_j_dan", "cm_J_dan"),
                (true, Game::Aicomi) => node.name.replace("cm_J_dan", "cf_j_dan"),
            };
            if is_soft(&node.name) || !(shaft || node.name.starts_with("cf_j_")) {
                continue;
            }
            let Some(to) = scene.find(root, &name) else { continue };
            joints.push(Joint {
                from,
                to,
                turned: [finger(above), finger(&node.name)],
                places: node.name == "cf_j_root",
                shaft,
            });
        }
        let waist = ["cf_j_hips", "cf_j_waist01", "cf_j_waist02"];
        let find = |scene: &Scene, root: usize| -> Option<[usize; 3]> {
            Some([
                scene.find(root, waist[0])?,
                scene.find(root, waist[1])?,
                scene.find(root, waist[2])?,
            ])
        };
        let waist = [find(&stand_in, top)?, find(scene, root)?];
        let own = own_paths(&stand_in, top, &Skeleton::of(scene, root));
        Some(Retarget {
            reach: super::reach::Reach::find(game, &stand_in, top, scene, root),
            spots: super::spots::Spots::find(game, &stand_in, top, scene, root),
            game,
            skeleton: Skeleton::of(&stand_in, top),
            stand_in: stand_in.nodes,
            joints,
            own,
            waist,
        })
    }

    /// Whether a clip that names these paths is the other game's.
    pub fn tells(&self, mut paths: impl Iterator<Item = u32>) -> bool {
        paths.any(|p| self.own.contains(&p))
    }

    /// The stand-in's bones, for the clip to bind to.
    pub fn skeleton(&self) -> &Skeleton {
        &self.skeleton
    }

    /// The stand-in at rest, for the clip to write to.
    pub fn stand_in(&self) -> Scene {
        Scene {
            nodes: self.stand_in.clone(),
            ..Scene::default()
        }
    }

    /// The character's bones that `written` ones of the stand-in move.
    pub fn moved(&self, written: &[usize]) -> Vec<usize> {
        self.joints
            .iter()
            .filter(|j| written.contains(&j.from))
            .map(|j| j.to)
            .chain(self.spots.moved(written))
            .collect()
    }

    /// Carries the turns of the stand-in's `written` bones over to the
    /// character, and stands it on its feet.
    pub fn carry(&self, stand_in: &Scene, written: &[usize], scene: &mut Scene) {
        const HALF: Quat = Quat::from_xyzw(0.0, 0.0, 1.0, 0.0);
        for j in self.joints.iter().filter(|j| written.contains(&j.from)) {
            let from = stand_in.nodes[j.from].local;
            let to = &mut scene.nodes[j.to].local;
            to.rot = from.rot;
            if j.turned[0] {
                to.rot = HALF.conjugate() * to.rot;
            }
            if j.turned[1] {
                to.rot *= HALF;
            }
            if !j.shaft {
                to.scale = from.scale;
            }
            if j.places {
                to.pos = from.pos;
            }
        }
        if written.contains(&self.waist[0][0]) {
            self.stand(stand_in, scene);
        }
        if let Some(reach) = self.reach.as_ref().filter(|r| r.moved(written)) {
            reach.apply(stand_in, scene);
        }
        self.spots.carry(self.reach.as_ref(), stand_in, written, scene);
    }

    /// Places the hips so that the feet stand as in the clip's game.
    fn stand(&self, stand_in: &Scene, scene: &mut Scene) {
        let [theirs, ours] = self.waist;
        let (from, to) = (self.game.other() as usize, self.game as usize);
        // The middle of the hip joints, from the hips.
        let below = |scene: &Scene, [hips, w1, w2]: [usize; 3], middle: Vec3| {
            let at = |n: usize, p: Vec3| {
                let l = scene.nodes[n].local;
                l.pos + l.rot * (l.scale * p)
            };
            let hips = scene.nodes[hips].local;
            hips.rot * (hips.scale * at(w1, at(w2, middle)))
        };
        let long = LEG[to] / LEG[from];
        let theirs_at = stand_in.nodes[theirs[0]].local.pos + below(stand_in, theirs, HIP_JOINTS[from]);
        let mut at = theirs_at * long;
        at.y = (theirs_at.y - ANKLE[from]) * long + ANKLE[to];
        scene.nodes[ours[0]].local.pos = at - below(scene, ours, HIP_JOINTS[to]);
    }
}

/// The hashes of the paths below `top` that lead nowhere in `skeleton`.
fn own_paths(scene: &Scene, top: usize, skeleton: &Skeleton) -> Vec<u32> {
    let mut own = Vec::new();
    let mut stack: Vec<(usize, String)> = scene.nodes[top].children.iter().map(|&c| (c, String::new())).collect();
    while let Some((node, above)) = stack.pop() {
        let path = format!("{above}{}", scene.nodes[node].name);
        let hash = crc32(path.as_bytes());
        if skeleton.node(hash).is_none() {
            own.push(hash);
        }
        stack.extend(scene.nodes[node].children.iter().map(|&c| (c, format!("{path}/"))));
    }
    own
}

/// The part of a turn that goes round an axis (0 X, 1 Y, 2 Z).
fn twist(q: Quat, axis: usize) -> Quat {
    let mut out = [0.0, 0.0, 0.0, q.w];
    out[axis] = q.to_array()[axis];
    let out = Quat::from_array(out);
    if out.length_squared() < 1e-12 {
        return Quat::IDENTITY;
    }
    let out = out.normalize();
    if out.w < 0.0 {
        -out
    } else {
        out
    }
}

/// How far a turn goes round an axis, in degrees.
pub(super) fn degrees(q: Quat, axis: usize) -> f32 {
    let t = twist(q, axis);
    (2.0 * t.to_array()[axis].atan2(t.w)).to_degrees()
}

/// A share of a turn round one axis, in degrees: the direction between the
/// two ends', as the rig's constraints mix them.
pub(super) fn share(turn: f32, weight: f32) -> f32 {
    let (sin, cos) = turn.to_radians().sin_cos();
    (weight * sin).atan2(1.0 - weight + weight * cos).to_degrees()
}

/// The value at `x` between keys sorted by `x`, held beyond the ends.
pub(super) fn keyed<const N: usize>(keys: &[(f32, [f32; N])], x: f32) -> [f32; N] {
    let after = keys.partition_point(|k| k.0 <= x);
    if after == 0 {
        return keys[0].1;
    }
    if after == keys.len() {
        return keys[after - 1].1;
    }
    let ((x0, a), (x1, b)) = (keys[after - 1], keys[after]);
    let t = (x - x0) / (x1 - x0);
    std::array::from_fn(|i| a[i] + (b[i] - a[i]) * t)
}

/// By the elbow's bend: turn (degrees) and place along X and Z (mm) of
/// `cf_d_elbo`, then of `cf_d_elboback`, then turn and Z of
/// `cf_d_forearm00`.
const ELBOW: [(f32, [f32; 8]); 6] = [
    (0.0, [-1.4, 1.4, -24.79, -1.75, -3.5, 25.8, 0.0, 0.0]),
    (57.0, [10.0, -10.0, -26.3, 12.5, 25.0, 60.0, 0.0, 0.0]),
    (67.0, [12.0, -12.0, -22.8, 15.0, 30.0, 66.0, 0.0, 0.0]),
    (72.0, [13.0, -13.0, -20.95, 16.25, 35.0, 67.5, 0.0, 0.0]),
    (97.0, [18.0, -18.0, -11.7, 22.5, 60.0, 75.0, 0.0, 0.0]),
    (177.0, [82.0, -58.0, 17.9, 42.5, 140.0, 99.0, 7.45, -26.4]),
];
/// By the knee's bend: turn and place along Y and Z (mm) of `cf_d_kneeB`,
/// then of `cf_d_kneeF`.
pub(super) const KNEE: [(f32, [f32; 6]); 3] = [
    (0.0, [-1.25, -2.5, -27.5, -3.0, 1.5, 32.7]),
    (95.0, [22.5, 45.0, -75.0, 54.0, -27.0, 23.2]),
    (180.0, [43.75, 130.0, -32.5, 105.0, -44.0, 23.2]),
];
/// By how far the thigh swings back: place along Y and Z (mm) and the
/// stretch of `cf_d_hipleg1`, then the place of `cf_d_hipleg2`.
const CREASE: [(f32, [f32; 5]); 7] = [
    (-111.0, [103.5, 70.7, 1.41, -219.5, 195.0]),
    (-73.0, [83.5, 69.4, 1.38, -181.0, 178.5]),
    (-52.0, [68.4, 67.6, 1.35, -164.0, 175.0]),
    (-30.0, [50.9, 61.0, 1.21, -125.0, 134.0]),
    (-15.0, [40.2, 55.4, 1.1, -95.0, 102.0]),
    (-1.0, [31.5, 50.0, 1.0, -77.3, 71.1]),
    (18.0, [22.9, 42.7, 1.15, -41.0, 26.7]),
];

/// The bones a side's rules read, then the ones they set.
const READ: [&str; 6] = [
    "cf_j_arm00",
    "cf_j_forearm01",
    "cf_j_hand",
    "cf_j_thigh00",
    "cf_j_leg01",
    "cf_j_leg03",
];
const SET: [&str; 21] = [
    "cf_d_arm01",
    "cf_d_arm02",
    "cf_d_arm03",
    "cf_d_forearm01",
    "cf_d_forearm02",
    "cf_d_forearm03",
    "cf_d_thigh01",
    "cf_d_thigh02",
    "cf_d_thigh03",
    "cf_d_leg02",
    "cf_d_leg03",
    "cf_d_elbo",
    "cf_d_elboback",
    "cf_d_forearm00",
    "cf_d_kneeB",
    "cf_d_kneeF",
    "cf_j_shoulder02",
    "cf_d_forearm_wrist",
    "cf_d_siri",
    "cf_d_hipleg1",
    "cf_d_hipleg2",
];

/// The joints one side's rules read, and the bones they set with the place
/// the prefab gives them.
type Side = ([usize; READ.len()], [(usize, Trs); SET.len()]);

/// Which limbs their helper bones are to follow.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Limbs {
    /// Left, then right.
    pub arms: [bool; 2],
    pub legs: [bool; 2],
    pub chest: bool,
}

impl Limbs {
    pub const NONE: Limbs = Limbs {
        arms: [false; 2],
        legs: [false; 2],
        chest: false,
    };
}

/// How the joints the helper bones follow are turned.
#[derive(Debug, Clone, Copy)]
pub struct Joined {
    /// A side's arm and leg, left first.
    sides: [[Quat; READ.len()]; 2],
    spine: Quat,
}

impl Joined {
    /// The limbs that are turned another way than here.
    pub fn moved(&self, now: &Joined) -> Limbs {
        // About a tenth of a degree, for what IK leaves of a limb it holds
        // where it was.
        let moved = |a: &[Quat], b: &[Quat]| a.iter().zip(b).any(|(a, b)| a.dot(*b).abs() < 1.0 - 4e-7);
        let limb = |from: usize| [0, 1].map(|s| moved(&self.sides[s][from..from + 3], &now.sides[s][from..from + 3]));
        Limbs {
            arms: limb(0),
            legs: limb(3),
            chest: moved(&[self.spine], &[now.spine]),
        }
    }
}

/// The helper bones of an AiComi character and what drives them.
#[derive(Debug, Clone)]
pub struct Helpers {
    /// Left, then right.
    sides: [Side; 2],
    /// The bone between the buttocks.
    middle: (usize, Trs),
    /// What the skirt's eight strips hang from, from the front round by the
    /// right.
    skirt: [(usize, Trs); 8],
    script: super::joints::Joints,
}

/// A place or turn as the other side has it.
pub(super) fn mirrored(right: bool, mut t: Trs) -> Trs {
    if right {
        t.pos.x = -t.pos.x;
        t.rot.y = -t.rot.y;
        t.rot.z = -t.rot.z;
    }
    t
}

impl Helpers {
    /// Finds the bones while they stand as the prefab has them.
    pub fn find(scene: &Scene, root: usize) -> Option<Helpers> {
        let side = |side: &str| {
            let node = |name: &str| scene.find(root, &format!("{name}_{side}"));
            let mut read = [0; READ.len()];
            for (n, name) in read.iter_mut().zip(READ) {
                *n = node(name)?;
            }
            let mut set = [(0, Trs::default()); SET.len()];
            for (s, name) in set.iter_mut().zip(SET) {
                let n = node(name)?;
                *s = (n, scene.nodes[n].local);
            }
            Some((read, set))
        };
        let middle = scene.find(root, "cf_d_siri_C")?;
        let mut skirt = [(0, Trs::default()); 8];
        for (i, s) in skirt.iter_mut().enumerate() {
            let n = scene.find(root, &format!("cf_d_sk_{i:02}_01"))?;
            *s = (n, scene.nodes[n].local);
        }
        Some(Helpers {
            skirt,
            sides: [side("L")?, side("R")?],
            middle: (middle, scene.nodes[middle].local),
            script: super::joints::Joints::find(scene, root)?,
        })
    }

    /// Puts the bones back as the prefab has them.
    pub fn release(&self, scene: &mut Scene) {
        for (node, rest) in self
            .sides
            .iter()
            .flat_map(|(_, set)| set)
            .chain([&self.middle])
            .chain(&self.skirt)
        {
            scene.nodes[*node].local = *rest;
        }
    }

    /// Sets the bones for the pose the joints hold.
    pub fn drive(&self, scene: &mut Scene) {
        let mut buttocks = 0.0;
        for (right, (read, set)) in [false, true].into_iter().zip(&self.sides) {
            let joints = read.map(|n| mirrored(right, scene.nodes[n].local));
            let rests = set.map(|(_, rest)| mirrored(right, rest));
            let (locals, buttock) = drive_side(right, &joints, &rests);
            buttocks += buttock / 2.0;
            for ((node, _), local) in set.iter().zip(locals) {
                scene.nodes[*node].local = mirrored(right, local);
            }
        }
        let (node, rest) = self.middle;
        scene.nodes[node].local.rot = Quat::from_rotation_x((0.8 * buttocks).to_radians()) * rest.rot;
        self.drive_skirt(scene);
    }

    /// Turns the skirt's strips with the thighs.
    fn drive_skirt(&self, scene: &mut Scene) {
        let thighs = [0, 1].map(|side| scene.nodes[self.sides[side].0[3]].local.rot);
        for ((node, rest), (rot, lift)) in self.skirt.iter().zip(skirt(thighs)) {
            let mut local = *rest;
            local.rot = rot;
            local.pos.y += lift / 1000.0;
            scene.nodes[*node].local = local;
        }
    }
}

/// The bones a character's joints drive, for animations that do not carry
/// them.
#[derive(Debug, Clone)]
pub enum Driven {
    Aicomi(Box<Helpers>),
    Koikatsu(Box<super::koikatsu_rig::Helpers>),
}

impl Driven {
    /// Finds them while they stand as the character's files have them.
    pub fn find(scene: &Scene, root: usize) -> Option<Driven> {
        match Game::of(scene, root)? {
            Game::Aicomi => Helpers::find(scene, root).map(|h| Driven::Aicomi(Box::new(h))),
            Game::Koikatsu => super::koikatsu_rig::Helpers::find(scene, root).map(|h| Driven::Koikatsu(Box::new(h))),
        }
    }

    pub fn joints(&self, scene: &Scene) -> Joined {
        let (sides, spine) = match self {
            Driven::Aicomi(helpers) => (helpers.sides.map(|(read, _)| read), helpers.script.spine()),
            Driven::Koikatsu(helpers) => helpers.joints(),
        };
        let turn = |n: usize| scene.nodes[n].local.rot;
        Joined {
            sides: sides.map(|read| read.map(turn)),
            spine: turn(spine),
        }
    }

    /// Puts the bones back as the files have them.
    pub fn release(&self, scene: &mut Scene) {
        match self {
            Driven::Aicomi(helpers) => helpers.release(scene),
            Driven::Koikatsu(helpers) => {
                for (node, rest) in helpers.rests().chain(helpers.script.hands()) {
                    scene.nodes[*node].local = *rest;
                }
            }
        }
    }

    /// Sets the bones for the pose the joints hold: all of them under
    /// another game's animation, which has none of them, else as the
    /// character's own game does it. `moved` are the limbs that are off
    /// their animation.
    pub fn drive(&self, scene: &mut Scene, foreign: bool, moved: Limbs) {
        match self {
            Driven::Aicomi(helpers) => {
                if foreign {
                    helpers.drive(scene);
                } else if moved.legs != [false; 2] {
                    helpers.drive_skirt(scene);
                }
                helpers.script.correct(scene);
            }
            Driven::Koikatsu(helpers) => {
                if foreign {
                    helpers.drive(scene);
                }
                helpers.script.correct(scene, moved);
            }
        }
    }
}

/// How a thigh stands, in degrees.
struct Thigh {
    /// The bend round the hips' own axis, negative to the front.
    bend: f32,
    /// How far it leans to the character's left (+X).
    lean: f32,
    /// How high the knee comes, as an angle.
    rise: f32,
    /// The bend of what lies over both thighs.
    lap: f32,
}

impl Thigh {
    fn of(rot: Quat) -> Thigh {
        let (bend, lean, _) = rot.to_euler(EulerRot::XZY);
        let (_, rise, _) = rot.to_euler(EulerRot::ZXY);
        let over = ((lean / 2.0).tan() / (bend / 2.0).cos()).powi(2);
        let lap = 2.0 * ((bend / 2.0).tan() * (1.0 - over) / (1.0 + over)).atan();
        Thigh {
            bend: bend.to_degrees(),
            lean: lean.to_degrees(),
            rise: rise.to_degrees(),
            lap: lap.to_degrees(),
        }
    }

    /// How far the front of a skirt slides up, in millimetres.
    fn lift(&self) -> f32 {
        if self.bend < 0.0 {
            1.85 * (-self.lap - 80.2).max(0.0)
        } else {
            0.0
        }
    }
}

/// The turn and the lift of each of the skirt's strips for the left and the
/// right thigh: the front and the back take both thighs, the three between
/// them their own side's.
fn skirt(thighs: [Quat; 2]) -> [(Quat, f32); 8] {
    let [left, right] = thighs.map(Thigh::of);
    let lean = (left.lean + right.lean) / 2.0;
    let yzx = |y: f32, z: f32, x: f32| Quat::from_euler(EulerRot::YZX, y.to_radians(), z.to_radians(), x.to_radians());
    let front = yzx(0.0, lean, ((left.lap + right.lap) / 2.0).min(0.0));
    let rise = ((left.rise + right.rise) / 2.0).max(0.0);
    let back = Quat::from_rotation_x(rise.to_radians()) * Quat::from_rotation_z(lean.to_radians());
    let [l, r] = [(&left, -1.0), (&right, 1.0)].map(|(own, out)| {
        // Outwards is positive from here on.
        let spread = own.lean * out;
        let tilt = (spread / 2.0).max(lean * out).to_radians();
        let (half, bend) = ((spread / 2.0).to_radians(), own.bend.to_radians());
        let yaw = -2.0 * (half.tan() * half.cos().powi(3) * (bend / 2.0).tan()).atan();
        // In front the strip is as steep as the thigh, and never behind the
        // hips.
        let (a, b) = (yaw.cos(), yaw.sin() * tilt.sin());
        let (steep, off) = (own.rise.min(0.0).to_radians().sin(), b.atan2(a));
        let first = (steep / a.hypot(b)).clamp(-1.0, 1.0).asin() - off;
        let second = -std::f32::consts::PI - first - 2.0 * off;
        let near = |x: f32| (x - bend.min(0.0)).abs();
        let x = if bend < 0.0 && near(second) < near(first) {
            second
        } else {
            first
        };
        let turn = |x: f32| Quat::from_euler(EulerRot::YZX, yaw * out, tilt * out, x);
        let ahead = turn(x);
        // Behind it only follows a thigh that goes back.
        let back = bend.max(0.0);
        let x = (tilt.cos() * back.sin() - yaw.sin() * tilt.sin() * back.cos()).atan2(yaw.cos() * back.cos());
        let behind = turn(x);
        // At the side it takes half of the bend, and flares; inwards with a
        // leg that goes back and out.
        let wide = (spread.to_radians().tan()).atan2((bend / 2.0).cos());
        let half = Quat::from_rotation_x(bend / 2.0) * Quat::from_rotation_z(wide * out);
        let (y, z, x) = half.to_euler(EulerRot::YZX);
        let half = Quat::from_euler(EulerRot::YZX, y, (z * out).max(0.0) * out, x);
        let flare = if bend > 0.0 && spread > 0.0 { -bend } else { bend.abs() };
        let side = Quat::from_rotation_z(0.2 * flare * out) * half;
        [(ahead, own.lift()), (side, 0.0), (behind, 0.0)]
    });
    let lift = (left.lift() + right.lift()) / 2.0;
    [(front, lift), r[0], r[1], r[2], (back, 0.0), l[2], l[1], l[0]]
}

/// One side's helper bones for its joints, and the buttock's bend in
/// degrees. Both sides are given as the left; `right` tells the one rule the
/// game does not mirror.
fn drive_side(right: bool, joints: &[Trs; READ.len()], rests: &[Trs; SET.len()]) -> ([Trs; SET.len()], f32) {
    let [arm, forearm, hand, thigh, knee, ankle] = *joints;
    let mut out = *rests;
    let y = |d: f32| Quat::from_rotation_y(d.to_radians());
    let x = |d: f32| Quat::from_rotation_x(d.to_radians());
    // The skin along a limb takes its twist bit by bit.
    for (i, w) in [0.8, 0.5, 0.2].into_iter().enumerate() {
        out[i].rot = x(-share(degrees(arm.rot, 0), w)) * rests[i].rot;
        out[5 - i].rot = x(share(degrees(hand.rot, 0), w)) * rests[5 - i].rot;
        out[6 + i].rot = y(-share(degrees(thigh.rot, 1), w)) * rests[6 + i].rot;
    }
    let ankle = ankle.rot.to_euler(EulerRot::YZX).0.to_degrees();
    out[9].rot = y(0.4 * ankle) * rests[9].rot;
    out[10].rot = y(0.9 * ankle) * rests[10].rot;

    let mm = |v: f32| v / 1000.0;
    let e = keyed(&ELBOW, degrees(forearm.rot, 1));
    out[11].rot = y(e[0]);
    (out[11].pos.x, out[11].pos.z) = (mm(e[1]), mm(e[2]));
    out[12].rot = y(e[3]);
    (out[12].pos.x, out[12].pos.z) = (mm(e[4]), mm(e[5]));
    out[13].rot = y(e[6]);
    out[13].pos.z = mm(e[7]);
    let bend = degrees(knee.rot, 0);
    let k = keyed(&KNEE, bend);
    out[8].pos.z = mm(0.25 * (bend - 65.0).max(0.0));
    out[8].scale.x = 1.0 + 0.004 * (bend - 95.0).max(0.0);
    out[14].rot = x(k[0]) * rests[14].rot;
    (out[14].pos.y, out[14].pos.z) = (mm(k[1]), mm(k[2]));
    out[15].rot = x(k[3]) * rests[15].rot;
    (out[15].pos.y, out[15].pos.z) = (mm(k[4]), mm(k[5]));

    // The shoulder aims at a point down the arm, and stops at 10 degrees on
    // the way down. The order of the turns is not the same on both sides.
    let aim = arm.pos + arm.rot * Vec3::new(-0.1, 0.0, 0.002) - rests[16].pos;
    let aim = Quat::from_rotation_arc(Vec3::NEG_X, aim.normalize_or(Vec3::NEG_X));
    let stop = 10f32.to_radians();
    out[16].rot = if right {
        let (z, y, x) = aim.to_euler(EulerRot::ZYX);
        Quat::from_euler(EulerRot::ZYX, z.min(stop), y, x)
    } else {
        let (y, z, x) = aim.to_euler(EulerRot::YZX);
        Quat::from_euler(EulerRot::YZX, y, z.min(stop), x)
    };
    // The wrist follows the hand but not when it bends up.
    let (_, hy, hz) = hand.rot.to_euler(EulerRot::XYZ);
    out[17].rot = Quat::from_rotation_z(hz.min(0.0)) * Quat::from_rotation_y(hy);

    let swing = thigh.rot * twist(thigh.rot, 1).conjugate();
    let bend = degrees(swing, 0);
    let spread = (thigh.rot * Vec3::NEG_Y).x.clamp(-1.0, 1.0).asin().to_degrees();
    let buttock = (0.45 * (bend + 1.0)).max(-50.0);
    out[18].rot = Quat::from_rotation_z((0.25 * spread).to_radians()) * x(buttock);
    out[18].pos.x = mm(-53.0 - 0.218 * spread);
    out[18].pos.y = mm(-30.0 - 0.1 * bend);
    out[18].pos.z = mm(-10.0 - 0.1 * bend - 0.3 * (bend + 77.0).min(0.0));

    // The crease of the hip slides with the bend, and with the spread.
    let Thigh { bend, lean, .. } = Thigh::of(thigh.rot);
    let (c, front) = (keyed(&CREASE, bend), bend.clamp(-100.0, 0.0) / 100.0);
    out[19].pos.x = mm(-84.5 + 0.2 * lean);
    (out[19].pos.y, out[19].pos.z) = (mm(c[0] - 0.7 * (1.0 + front) * lean), mm(c[1]));
    let aim = thigh.pos + thigh.rot * Vec3::new(0.0, -0.3, 0.0) - out[19].pos;
    out[19].rot = Quat::from_rotation_arc(Vec3::NEG_Y, aim.normalize_or(Vec3::NEG_Y));
    out[19].scale.x = c[2];
    out[20].pos.x = mm(-41.0 + 1.3 * lean);
    out[20].pos.y = mm(c[3] - (0.93 - front) * lean);
    out[20].pos.z = mm(c[4] + (1.54 - front) * lean);
    (out, buttock)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The joints as AiComi hangs them, without the bones between.
    fn skeleton() -> (Scene, usize) {
        let mut scene = Scene::default();
        let root = scene.add_node("anim", None, Trs::default());
        scene.add_node("cf_j_root", Some(root), Trs::default());
        let mut add = |name: &str, parent: &str, pos: [f32; 3]| {
            if scene.find(root, name).is_none() {
                let parent = scene.find(root, parent);
                let local = Trs {
                    pos: pos.into(),
                    ..Trs::default()
                };
                scene.add_node(name, parent, local);
            }
        };
        for (name, parent, pos) in JOINTS.iter().take(9) {
            add(name, parent, *pos);
        }
        for (name, parent) in [
            ("cf_j_shoulder_L", "cf_j_spine03"),
            ("cf_j_arm00_L", "cf_j_shoulder_L"),
            ("cf_j_forearm01_L", "cf_j_arm00_L"),
            ("cf_j_hand_L", "cf_j_forearm01_L"),
            ("cf_s_hand_sub_L", "cf_j_hand_L"),
            ("cf_j_index01_L", "cf_s_hand_sub_L"),
            ("cf_j_index02_L", "cf_j_index01_L"),
        ] {
            add(name, parent, [0.0; 3]);
        }
        (scene, root)
    }

    fn turn(scene: &Scene, root: usize, name: &str) -> Quat {
        let node = scene.find(root, name).unwrap();
        scene.world_of(node).to_scale_rotation_translation().1
    }

    #[test]
    fn a_finger_points_where_koikatsus_does() {
        let (mut scene, root) = skeleton();
        let retarget = Retarget::of(&scene, root).unwrap();
        let mut theirs = retarget.stand_in();
        let mut written = Vec::new();
        for (name, rot) in [
            ("cf_j_arm00_L", Quat::from_rotation_z(1.2)),
            (
                "cf_j_index01_L",
                Quat::from_rotation_z(0.4) * Quat::from_rotation_y(0.1),
            ),
            ("cf_j_index02_L", Quat::from_rotation_z(0.7)),
        ] {
            let node = theirs.find(0, name).unwrap();
            theirs.nodes[node].local.rot = rot;
            written.push(node);
        }
        retarget.carry(&theirs, &written, &mut scene);
        // Koikatsu's left fingers run along -X, AiComi's along X.
        for name in ["cf_j_index01_L", "cf_j_index02_L"] {
            let theirs = turn(&theirs, 0, name) * Vec3::NEG_X;
            let ours = turn(&scene, root, name) * Vec3::X;
            assert!(theirs.distance(ours) < 1e-5, "{name}: {theirs} {ours}");
        }
        let arm = turn(&scene, root, "cf_j_arm00_L");
        assert!(arm.angle_between(Quat::from_rotation_z(1.2)) < 1e-3);
    }

    #[test]
    fn clips_are_told_apart_by_the_shoulders_path() {
        let (scene, root) = skeleton();
        let retarget = Retarget::of(&scene, root).unwrap();
        let spine = "cf_j_root/cf_n_height/cf_j_hips/cf_j_spine01/cf_j_spine02/cf_j_spine03";
        let hash = |path: String| crc32(path.as_bytes());
        let theirs = hash(format!("{spine}/cf_d_shoulder_L/cf_j_shoulder_L"));
        let ours = hash(format!("{spine}/cf_j_shoulder_L"));
        assert!(retarget.tells([hash(spine.to_owned()), theirs].into_iter()));
        assert!(!retarget.tells([hash(spine.to_owned()), ours].into_iter()));
        // And the other way round on Koikatsu's own.
        let retarget = Retarget::of(&retarget.stand_in(), 0).unwrap();
        assert!(retarget.tells([hash(spine.to_owned()), ours].into_iter()));
        assert!(!retarget.tells([hash(spine.to_owned()), theirs].into_iter()));
    }

    #[test]
    fn a_pose_carried_there_and_back_is_the_same() {
        let (mut koikatsu, mut aicomi) = (Game::Koikatsu.stand_in(), Game::Aicomi.stand_in());
        let mut written = Vec::new();
        for (i, node) in koikatsu.nodes.iter_mut().enumerate() {
            // The hands hang free, or the arms would be bent anew.
            if node.name.starts_with("cf_j_") && !is_soft(&node.name) {
                let k = i as f32;
                let turn = if node.name.contains("arm00") { 0.1 } else { 0.3 };
                node.local.rot = Quat::from_euler(EulerRot::XYZ, turn * k.sin(), turn * k.cos(), 0.2 * (2.0 * k).sin());
                written.push(i);
            }
        }
        let hips = koikatsu.find(0, "cf_j_hips").unwrap();
        koikatsu.nodes[hips].local.pos = Vec3::new(0.1, 0.9, -0.2);
        // Beside a partner, as a clip for two may put her.
        let root = koikatsu.find(0, "cf_j_root").unwrap();
        koikatsu.nodes[root].local.pos = Vec3::new(0.3, 0.0, -0.5);
        let there = Retarget::of(&aicomi, 0).unwrap();
        there.carry(&koikatsu, &written, &mut aicomi);
        let moved = there.moved(&written);
        let mut again = Game::Koikatsu.stand_in();
        Retarget::of(&again, 0).unwrap().carry(&aicomi, &moved, &mut again);
        for (a, b) in koikatsu.nodes.iter().zip(&again.nodes) {
            let off = a.local.rot.angle_between(b.local.rot).to_degrees();
            assert!(off < 0.1, "{}: {off} degrees", a.name);
        }
        let (a, b) = (koikatsu.nodes[hips].local.pos, again.nodes[hips].local.pos);
        assert!(a.distance(b) < 1e-4, "{a} {b}");
        assert_eq!(koikatsu.nodes[root].local.pos, again.nodes[root].local.pos);
    }

    #[test]
    fn the_stand_ins_arms_hang_where_koikatsus_do() {
        let (scene, root) = skeleton();
        let theirs = Retarget::of(&scene, root).unwrap().stand_in();
        for (side, x) in [("L", -1.0), ("R", 1.0)] {
            let wrist = theirs.find(0, &format!("cf_j_hand_{side}")).unwrap();
            let at = theirs.world_of(wrist).to_scale_rotation_translation().2;
            let there = Vec3::new(0.612_64 * x, 1.4132, -0.023_76);
            assert!(at.distance(there) < 1e-3, "{side}: {at}");
        }
    }

    #[test]
    fn a_twist_is_shared_between_the_ends() {
        assert!((share(90.0, 0.8) - 75.96).abs() < 0.01);
        assert!((share(90.0, 0.2) - 14.04).abs() < 0.01);
        assert!((share(-126.6, 0.5) + 63.3).abs() < 0.01);
    }

    #[test]
    fn a_skirt_lies_on_the_lap() {
        let sit = Quat::from_rotation_x(-90f32.to_radians());
        let strips = skirt([sit, sit]);
        let down = |i: usize| strips[i].0 * Vec3::NEG_Y;
        // The front goes out over the thighs, the back stays down, and the
        // sides go half of the way.
        assert!(down(0).z > 0.99 && down(1).z > 0.99 && down(7).z > 0.99);
        assert!(down(4).y < -0.99);
        assert!((0.5..0.9).contains(&down(2).z), "{}", down(2));
        assert!(strips[0].1 > 10.0 && strips[4].1 == 0.0);
        // Both sides mirror each other.
        for (a, b) in [(1, 7), (2, 6), (3, 5)] {
            let (a, b) = (down(a), down(b));
            assert!((a * Vec3::new(-1.0, 1.0, 1.0)).distance(b) < 1e-5, "{a} {b}");
        }
        // One leg back: only the back and that side follow.
        let back = Quat::from_rotation_x(40f32.to_radians());
        let strips = skirt([back, Quat::IDENTITY]);
        assert!((strips[5].0 * Vec3::NEG_Y).z < -0.6);
        assert!((strips[3].0 * Vec3::NEG_Y).z.abs() < 1e-3);
    }

    #[test]
    fn the_shoulder_stops_at_ten_degrees_on_the_way_down() {
        let mut joints = [Trs::default(); READ.len()];
        let mut rests = [Trs::default(); SET.len()];
        joints[0].pos = Vec3::new(-0.1, 0.0, 0.0);
        rests[16].pos = Vec3::new(-0.05, 0.0, 0.0);
        let tilt = |joints: &[Trs; READ.len()]| {
            let (out, _) = drive_side(false, joints, &rests);
            (out[16].rot * Vec3::NEG_X).y.asin().to_degrees()
        };
        joints[0].rot = Quat::from_rotation_z(80f32.to_radians());
        assert!((tilt(&joints) + 10.0).abs() < 0.01, "{}", tilt(&joints));
        joints[0].rot = Quat::from_rotation_z(-60f32.to_radians());
        assert!(tilt(&joints) > 35.0, "{}", tilt(&joints));
    }

    #[test]
    fn the_rules_give_what_the_makers_poses_hold() {
        let Ok(install) = crate::aicomi::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let card = install.card("ill_Default_Female").unwrap();
        let mut chara = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        let Some(Driven::Aicomi(helpers)) = chara.helpers.clone() else {
            panic!("no helper bones");
        };
        let skeleton = Skeleton::of_any(&chara.scene, chara.animator);
        for state in ["f_pose_00_01", "f_pose_00_02"] {
            let Ok(motion) = crate::motion::load(
                &install.game,
                "custom/animation/f/000.unity3d",
                "custom_pose_f",
                state,
                None,
                &chara.parameters,
            ) else {
                continue;
            };
            let bound = motion.bind(&skeleton);
            assert!(!bound.needs_helpers(), "{state} is AiComi's own");
            bound.apply(&mut chara.scene, 0.0);
            let theirs: Vec<Trs> = chara.scene.nodes.iter().map(|n| n.local).collect();
            helpers.drive(&mut chara.scene);
            for i in 0..8 {
                let node = chara.scene.find(chara.animator, &format!("cf_d_sk_{i:02}_01")).unwrap();
                let off = chara.scene.nodes[node].local.rot.angle_between(theirs[node].rot);
                // Legs far apart from each other leave a few degrees.
                assert!(
                    off.to_degrees() < 4.0,
                    "{state} strip {i}: {} degrees",
                    off.to_degrees()
                );
            }
            for name in [
                "cf_d_elbo",
                "cf_d_elboback",
                "cf_d_kneeB",
                "cf_d_kneeF",
                "cf_j_shoulder02",
            ] {
                for side in ["L", "R"] {
                    let node = chara.scene.find(chara.animator, &format!("{name}_{side}")).unwrap();
                    let (ours, theirs) = (chara.scene.nodes[node].local, theirs[node]);
                    let off = ours.rot.angle_between(theirs.rot).to_degrees();
                    assert!(off < 0.2, "{state} {name}_{side}: {off} degrees");
                    assert!(ours.pos.distance(theirs.pos) < 3e-4, "{state} {name}_{side}");
                }
            }
        }
    }

    #[test]
    fn koikatsus_poses_turn_the_limbs_the_same_way() {
        let (Ok(install), Ok(game)) = (crate::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            eprintln!("skipped: needs both games");
            return;
        };
        let card = install.card("ill_Default_Female").unwrap();
        let mut chara = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        let Ok(motion) = crate::motion::load(
            &game,
            "custom/custompose.unity3d",
            "custom_pose",
            "Stand_D_00",
            None,
            &chara.parameters,
        ) else {
            eprintln!("skipped: no pose");
            return;
        };
        let bound = motion.bind(&Skeleton::of_any(&chara.scene, chara.animator));
        assert!(bound.needs_helpers());
        let on = [crate::clothes_state::ON; crate::clothes_state::KINDS];
        chara.animate(&bound, 0.0, &on);
        let at = |name: &str| {
            let node = chara.scene.find(chara.animator, name).unwrap();
            chara.scene.world_of(node).to_scale_rotation_translation().2
        };
        // Standing with the arms down, on the floor.
        for side in ["L", "R"] {
            let arm = at(&format!("cf_j_hand_{side}")) - at(&format!("cf_j_arm00_{side}"));
            assert!(arm.normalize().y < -0.8, "{side}: {arm}");
            assert!(at(&format!("cf_j_foot_{side}")).y < 0.08);
        }
    }

    /// Pairs across the games: whichever game a clip is from, a limb bent on
    /// top of it is shaped by the character's own game.
    /// How far the skirt lies before the skin in front, in metres, at its
    /// closest: over cells of 10 by 25 mm that both have a vertex in.
    fn before_the_skin(chara: &crate::build::Character) -> f32 {
        let waist = chara.scene.find(chara.animator, "cf_j_waist01").unwrap();
        let to_waist = chara.scene.world_of(waist).inverse();
        let mut front = [[0.0f32; 24 * 10]; 2];
        for d in chara.scene.pose() {
            let which = match d.renderer.name.as_str() {
                n if n.starts_with("o_body") => 0,
                n if n.starts_with("o_bot") => 1,
                _ => continue,
            };
            for p in d.posed().positions {
                let p = to_waist.transform_point3(p.into());
                let (across, down) = ((p.x + 0.12) / 0.01, (-p.y - 0.04) / 0.025);
                if (0.0..24.0).contains(&across) && (0.0..10.0).contains(&down) {
                    let cell = &mut front[which][down as usize * 24 + across as usize];
                    *cell = cell.max(p.z);
                }
            }
        }
        let both = front[0]
            .iter()
            .zip(&front[1])
            .filter(|(skin, skirt)| **skin > 0.0 && **skirt > 0.0);
        let gaps: Vec<f32> = both.map(|(skin, skirt)| skirt - skin).collect();
        assert!(gaps.len() > 40, "{}", gaps.len());
        gaps.into_iter().fold(f32::MAX, f32::min)
    }

    #[test]
    fn a_skirt_goes_with_a_pose_no_physics_follows() {
        let (Ok(install), Ok(game)) = (crate::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            eprintln!("skipped: needs both games");
            return;
        };
        let card = |dir: &str| rk_card::Card::load(std::path::Path::new(dir).join("UserData/chara/female/Simple.png"));
        let Some(Ok(simple)) = std::env::var("RENKATSU_GAME_DIR").ok().map(|dir| card(&dir)) else {
            eprintln!("skipped: no card");
            return;
        };
        let female = install.card("ill_Default_Female").unwrap();
        let on = [crate::clothes_state::ON; crate::clothes_state::KINDS];
        for mut chara in [
            crate::aicomi::build(&install, &female, &Default::default()).unwrap(),
            crate::build(&game, &simple, &Default::default()).unwrap(),
        ] {
            assert!(chara.scene.cloth.is_some() && before_the_skin(&chara) > 0.0);
            let motion = crate::motion::load(
                &install.game,
                "custom/animation/f/000.unity3d",
                "custom_pose_f",
                "f_pose_00_01",
                None,
                &chara.parameters,
            )
            .unwrap();
            let bound = motion.bind(&Skeleton::of_any(&chara.scene, chara.animator));
            chara.pose_frame(Some((&bound, 0.0)), &[], None, &on);
            assert!(before_the_skin(&chara) > 0.0);
            // The next step of the physics has it back on its net.
            chara.begin_physics();
            chara.pose_frame(Some((&bound, 0.0)), &[], None, &on);
            chara.end_physics(&on, crate::physics::FRAME_TIME);
            assert!(chara.scene.cloth.is_some());
        }
    }

    #[test]
    fn a_bent_limb_keeps_to_its_own_game_under_any_clip() {
        let (Ok(install), Ok(game)) = (crate::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            eprintln!("skipped: needs both games");
            return;
        };
        let dir = std::path::PathBuf::from(std::env::var_os("RENKATSU_GAME_DIR").unwrap_or_default());
        let Ok(card) = rk_card::Card::load(dir.join("UserData/chara/female/Simple.png")) else {
            eprintln!("skipped: no card");
            return;
        };
        let female = install.card("ill_Default_Female").unwrap();
        let charas = [
            crate::build(&game, &card, &Default::default()).unwrap(),
            crate::aicomi::build(&install, &female, &Default::default()).unwrap(),
        ];
        let clips = [
            (&game, "custom/custompose.unity3d", "custom_pose", "Stand_D_00"),
            (
                &install.game,
                "custom/animation/f/000.unity3d",
                "custom_pose_f",
                "f_pose_00_01",
            ),
        ];
        let on = [crate::clothes_state::ON; crate::clothes_state::KINDS];
        let limbs = Limbs {
            arms: [true, false],
            legs: [true, false],
            chest: false,
        };
        let mut off = 0;
        for (mut chara, own) in charas.into_iter().zip(["Koikatsu", "AiComi"]) {
            for (files, bundle, controller, state) in clips {
                let motion = crate::motion::load(files, bundle, controller, state, None, &chara.parameters).unwrap();
                let bound = motion.bind(&Skeleton::of_any(&chara.scene, chara.animator));
                let edits = [
                    ("cf_j_leg01_L", Vec3::X * 110.0),
                    ("cf_j_thigh00_L", Vec3::X * -90.0),
                    ("cf_j_forearm01_L", Vec3::Y * -100.0),
                ]
                .map(|(name, by)| {
                    let rot = Quat::from_scaled_axis(by * std::f32::consts::PI / 180.0);
                    let edit = crate::pose::BoneEdit {
                        rot,
                        ..Default::default()
                    };
                    (chara.scene.find(chara.animator, name).unwrap(), edit)
                });
                chara.pose_frame(Some((&bound, 0.0)), &edits, None, &on);
                let shown: Vec<Trs> = chara.scene.nodes.iter().map(|n| n.local).collect();
                match chara.helpers.clone().unwrap() {
                    Driven::Aicomi(helpers) => helpers.script.correct(&mut chara.scene),
                    Driven::Koikatsu(helpers) => helpers.script.correct(&mut chara.scene, limbs),
                }
                for (node, shown) in chara.scene.nodes.iter().zip(shown) {
                    let mm = node.local.pos.distance(shown.pos) * 1000.0;
                    let degrees = node.local.rot.angle_between(shown.rot).to_degrees();
                    // Koikatsu's wrist has two turns past a right angle.
                    if (mm > 0.05 || degrees > 0.1) && !node.name.contains("wrist") {
                        println!("{own} under {state}, {}: {mm:.2} mm, {degrees:.2} degrees", node.name);
                        off += 1;
                    }
                }
            }
        }
        assert_eq!(off, 0);
    }
}
