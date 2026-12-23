// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Hands that rest where they do in the game a clip was made for.
//!
//! AiComi's arms are a sixth shorter than Koikatsu's, so with the same turns
//! a hand on the knee stops short of it, or goes through it the other way
//! round. Where the clip's hand lies on the body, the floor or the other
//! arm, the arm is bent anew to bring the character's hand to the same spot; a hand in the air keeps the turns of the clip. A
//! spot too far away is taken as far along the limb as the arm reaches.

use super::flesh::*;
use super::rig::Game;
use crate::scene::Scene;
use glam::{Mat3, Mat4, Quat, Vec3};
use std::f32::consts::TAU;

/// Below this distance from the skin a hand rests on it, in metres, and from
/// the second on it is free.
const NEAR: [f32; 2] = [0.03, 0.14];
/// How far the arm stretches, as a share of its length.
const STRETCH: f32 = 0.98;
/// The angle between upper arm and forearm that a reaching arm folds to at
/// most, in degrees; a clip may go further.
const FOLD: f32 = 32.0;

/// Koikatsu's upper arm and AiComi's, in metres.
const UPPER_ARM: [f32; 2] = [0.253, 0.2175];

/// How deep the palm's bone lies under the hand's skin, in metres.
const PALM: f32 = 0.018;
/// The same for a finger.
const FINGER: f32 = 0.009;
/// How far a hand turns at most to lie on the skin, in degrees.
const TILT: f32 = 40.0;
/// The bend of the knee from which the flesh around it changes, and the one
/// at which it was measured again, in degrees.
const BENT: [f32; 2] = [95.0, 150.0];

/// Where a folded knee ends on the line from the hip, in Koikatsu and in
/// AiComi, as a share of the way to the joint. Koikatsu's sinks in and
/// AiComi's stands out.
const KNEE: [f32; 2] = [0.82, 0.92];

/// What a hand rests on: a line between two joints with flesh around it.
#[derive(Debug, Clone, Copy)]
struct Part {
    ends: [&'static str; 2],
    /// Koikatsu's, then AiComi's.
    flesh: [Flesh; 2],
    /// The same with the knee bent all the way, and the leg's third joint.
    bent: Option<([Flesh; 2], &'static str)>,
    /// Which end is the knee.
    knee: usize,
    /// Where it ends, as a share of the way to the second joint.
    end: f32,
    /// A hand does not sink in. Hands may, for folded fingers.
    solid: bool,
}

const fn part(ends: [&'static str; 2], flesh: [Flesh; 2]) -> Part {
    Part {
        ends,
        flesh,
        bent: None,
        knee: 1,
        end: 1.0,
        solid: true,
    }
}
const fn thigh(ends: [&'static str; 2], ankle: &'static str) -> Part {
    Part {
        bent: Some((THIGH_BENT, ankle)),
        ..part(ends, THIGH)
    }
}
const fn shin(ends: [&'static str; 2], hip: &'static str) -> Part {
    Part {
        bent: Some((SHIN_BENT, hip)),
        knee: 0,
        ..part(ends, SHIN)
    }
}
const fn hand(ends: [&'static str; 2]) -> Part {
    Part {
        end: 1.5,
        solid: false,
        ..part(ends, [[[12.0; 6]; 8]; 2])
    }
}

/// The parts that do not depend on the arms.
const BODY: [Part; 7] = [
    thigh(["cf_j_thigh00_L", "cf_j_leg01_L"], "cf_j_foot_L"),
    thigh(["cf_j_thigh00_R", "cf_j_leg01_R"], "cf_j_foot_R"),
    shin(["cf_j_leg01_L", "cf_j_foot_L"], "cf_j_thigh00_L"),
    shin(["cf_j_leg01_R", "cf_j_foot_R"], "cf_j_thigh00_R"),
    part(["cf_j_waist01", "cf_j_spine02"], BELLY),
    part(["cf_j_spine02", "cf_j_neck"], CHEST),
    Part {
        end: 2.5,
        ..part(["cf_j_neck", "cf_j_head"], HEAD)
    },
];
/// The other arm's parts, for the left hand and for the right one.
const ARMS: [[Part; 3]; 2] = [
    [
        part(["cf_j_arm00_R", "cf_j_forearm01_R"], UPPER),
        part(["cf_j_forearm01_R", "cf_j_hand_R"], FORE),
        hand(["cf_j_hand_R", "cf_j_middle01_R"]),
    ],
    [
        part(["cf_j_arm00_L", "cf_j_forearm01_L"], UPPER),
        part(["cf_j_forearm01_L", "cf_j_hand_L"], FORE),
        hand(["cf_j_hand_L", "cf_j_middle01_L"]),
    ],
];
/// Shoulder joint, elbow, wrist, the root of the middle finger, which stands
/// for the palm, and its last joint, which stands for the fingers.
const ARM: [[&str; 5]; 2] = [
    [
        "cf_j_arm00_L",
        "cf_j_forearm01_L",
        "cf_j_hand_L",
        "cf_j_middle01_L",
        "cf_j_middle03_L",
    ],
    [
        "cf_j_arm00_R",
        "cf_j_forearm01_R",
        "cf_j_hand_R",
        "cf_j_middle01_R",
        "cf_j_middle03_R",
    ],
];

/// A part's joints in the stand-in and in the character.
#[derive(Debug, Clone, Copy)]
struct Line {
    theirs: [usize; 2],
    ours: [usize; 2],
    /// The leg's third joint in the stand-in.
    third: Option<usize>,
    /// The outer side, or the upper one of an arm.
    outer: Vec3,
    part: Part,
}

/// How much each direction of a [`Flesh`] counts for a point `off` the line.
/// They add up to 1.
fn sides(bone: &Mat4, line: Vec3, off: Vec3, outer: Vec3) -> [f32; 8] {
    let across = |v: Vec3| {
        let v = bone.transform_vector3(v);
        v.reject_from(line).normalize_or_zero().dot(off)
    };
    let (front, out) = (across(Vec3::Z), across(outer));
    // Past an end, all sides count the same.
    let all = off.length_squared().max(1e-12);
    let beside = ((front * front + out * out) / all).min(1.0);
    let mut share = [(1.0 - beside) / 8.0; 8];
    let turn = out.atan2(front).rem_euclid(TAU) / TAU * 8.0;
    let (i, f) = (turn as usize, turn.fract());
    share[i % 8] += beside * (1.0 - f);
    share[(i + 1) % 8] += beside * f;
    share
}

impl Part {
    /// Where it ends in a game, as a share of the way to the second joint.
    fn end(&self, game: usize, bent: f32) -> f32 {
        if self.bent.is_some() && self.knee == 1 {
            self.end + (KNEE[game] - self.end) * bent
        } else {
            self.end
        }
    }

    /// The skin's distance in metres at `s` of the way to the end, where
    /// `sides` says how much each direction counts and `bent` how far the
    /// knee is bent.
    fn skin(&self, game: usize, s: f32, sides: &[f32; 8], bent: f32) -> f32 {
        let place = s.clamp(0.0, 1.0) * 5.0;
        let i = (place as usize).min(4);
        let of = |flesh: &Flesh| -> f32 {
            let at = |row: &[f32; 6]| row[i] + (row[i + 1] - row[i]) * (place - i as f32);
            flesh.iter().zip(sides).map(|(row, side)| at(row) * side).sum()
        };
        let straight = of(&self.flesh[game]);
        let mm = match &self.bent {
            Some((flesh, _)) => straight + (of(&flesh[game]) - straight) * bent,
            None => straight,
        };
        mm * 1e-3
    }
}

/// The arms and what their hands may rest on.
#[derive(Debug, Clone)]
pub struct Reach {
    /// The clip's game, then the character's, as the pairs of numbers have
    /// them.
    games: [usize; 2],
    /// The bone the floor is level with, in the stand-in and the character.
    floor: [usize; 2],
    theirs: [[usize; 5]; 2],
    ours: [[usize; 5]; 2],
    body: Vec<Line>,
    arms: [Vec<Line>; 2],
}

/// 1 for a hand on the skin, falling to 0 for a free one.
fn hold(distance: f32) -> f32 {
    let t = ((NEAR[1] - distance) / (NEAR[1] - NEAR[0])).clamp(0.0, 1.0);
    t * t * (3.0 - 2.0 * t)
}

/// Where along `from + line * t`, for `t` in 0 to `at`, an arm of `length`
/// at `shoulder` gets nearest to `at`.
fn within(from: Vec3, line: Vec3, at: f32, shoulder: Vec3, length: f32) -> f32 {
    let to = from - shoulder;
    let (a, b, c) = (
        line.length_squared(),
        to.dot(line),
        to.length_squared() - length * length,
    );
    if a < 1e-9 || a * at * at + 2.0 * b * at + c <= 0.0 {
        return at;
    }
    let middle = -b / a;
    let half = (middle * middle - c / a).max(0.0).sqrt();
    // The nearer end of the stretch within reach.
    if at > middle {
        (middle + half).clamp(0.0, at)
    } else {
        at
    }
}

/// The frame of a bone along `x` in an arm whose plane has the normal `z`.
fn frame(x: Vec3, z: Vec3) -> Option<Mat3> {
    let x = x.try_normalize()?;
    let z = z.reject_from_normalized(x).try_normalize()?;
    Some(Mat3::from_cols(x, z.cross(x), z))
}

/// The turns that bring an arm's elbow and wrist, given from the shoulder,
/// so that the wrist comes to `want`: for the upper arm and for the forearm.
/// `hinge` is the side the elbow points to, for an arm that is about
/// straight.
fn bend(elbow: Vec3, wrist: Vec3, want: Vec3, hinge: Vec3) -> Option<[Quat; 2]> {
    let (upper, fore) = (elbow.length(), (wrist - elbow).length());
    let longest = (upper + fore) * STRETCH.max(wrist.length() / (upper + fore)).min(0.9999);
    // Too close to the shoulder for the elbow, the hand gives way towards
    // where the clip has it.
    let folded = upper * upper + fore * fore - 2.0 * upper * fore * FOLD.to_radians().cos();
    let shortest = folded.sqrt().min(wrist.length());
    let away = wrist.try_normalize()?;
    let short = shortest * shortest - want.length_squared();
    let want = if short > 0.0 {
        let b = want.dot(away);
        want + away * ((b * b + short).sqrt() - b)
    } else {
        want
    };
    let far = want.length().min(longest);
    let along = want.try_normalize()?;
    // The elbow stays on the side it is on, carried along with the arm.
    let swing = Quat::from_rotation_arc(away, along);
    let out = elbow - wrist * (elbow.dot(wrist) / wrist.length_squared());
    let out = out + hinge * (want - wrist).length().min(0.1 * upper);
    let side = (swing * out).reject_from_normalized(along).try_normalize()?;
    let cos = ((upper * upper + far * far - fore * fore) / (2.0 * upper * far)).clamp(-1.0, 1.0);
    let new_elbow = upper * (along * cos + side * (1.0 - cos * cos).sqrt());
    let new_wrist = along * far;
    // Each bone keeps its roll against the plane of the arm.
    let planes = [away.cross(out).try_normalize()?, along.cross(side)];
    let turn = |from: Vec3, to: Vec3| -> Option<Quat> {
        let turn = frame(to, planes[1])? * frame(from, planes[0])?.transpose();
        Some(Quat::from_mat3(&turn).normalize())
    };
    Some([turn(elbow, new_elbow)?, turn(wrist - elbow, new_wrist - new_elbow)?])
}

impl Reach {
    pub fn find(game: Game, stand_in: &Scene, top: usize, scene: &Scene, root: usize) -> Option<Reach> {
        let line = |p: &Part| {
            let ends = |scene: &Scene, root: usize| Some([scene.find(root, p.ends[0])?, scene.find(root, p.ends[1])?]);
            Some(Line {
                theirs: ends(stand_in, top)?,
                ours: ends(scene, root)?,
                third: match p.bent {
                    Some((_, name)) => Some(stand_in.find(top, name)?),
                    None => None,
                },
                outer: if p.ends[0].contains("arm") || p.ends[0].contains("hand") {
                    Vec3::Y
                } else if p.ends[0].ends_with("_R") {
                    Vec3::X
                } else {
                    Vec3::NEG_X
                },
                part: *p,
            })
        };
        let arm = |scene: &Scene, root: usize| -> Option<[[usize; 5]; 2]> {
            let mut out = [[0; 5]; 2];
            for (out, names) in out.iter_mut().zip(ARM) {
                for (out, name) in out.iter_mut().zip(names) {
                    *out = scene.find(root, name)?;
                }
            }
            Some(out)
        };
        let lines = |parts: &[Part]| parts.iter().map(line).collect::<Option<Vec<_>>>();
        Some(Reach {
            games: [game.other() as usize, game as usize],
            floor: [stand_in.find(top, "cf_n_height")?, scene.find(root, "cf_n_height")?],
            theirs: arm(stand_in, top)?,
            ours: arm(scene, root)?,
            body: lines(&BODY)?,
            arms: [lines(&ARMS[0])?, lines(&ARMS[1])?],
        })
    }

    /// Whether `written` bones of the stand-in move an arm.
    pub fn moved(&self, written: &[usize]) -> bool {
        self.theirs.iter().any(|arm| written.contains(&arm[0]))
    }

    /// Where a hand's point, `theirs` in the stand-in and `ours` in the
    /// character with the turns of the clip, comes to lie when the arm has no
    /// end, where it does with an arm of `length` at `shoulder`, and how
    /// firmly: 0 for a point in the air.
    fn rest(&self, bodies: &Bodies, side: usize, point: Point) -> ([Vec3; 2], f32) {
        self.lies(bodies, self.body.iter().chain(&self.arms[side]), true, point)
    }

    /// The same for the parts and the floor asked for.
    fn lies<'a>(
        &self,
        bodies: &Bodies,
        parts: impl Iterator<Item = &'a Line>,
        floor: bool,
        point: Point,
    ) -> ([Vec3; 2], f32) {
        let (mut sum, mut total, mut most) = ([Vec3::ZERO; 2], 0.0, 0.0_f32);
        // What it touches decides over what is only near.
        let mut rest = |weight: f32, clear: f32, at: [Vec3; 2]| {
            let share = weight * (0.01 / (0.01 + (clear - point.deep).max(0.0))).powi(2);
            sum[0] += at[0] * share;
            sum[1] += at[1] * share;
            total += share;
            most = most.max(weight);
        };
        let size = bodies.size;
        let [from_game, to_game] = self.games;
        for l in parts {
            let [a, b] = l.theirs.map(|n| bodies.theirs(n));
            let bent = bodies.bent(l);
            let line = (b - a) * l.part.end(from_game, bent);
            // The same share of the way is the same place on both bodies.
            let s = ((point.theirs - a).dot(line) / line.length_squared()).clamp(0.0, 1.0);
            let off = point.theirs - a - line * s;
            let bone = bodies.base[0] * bodies.stand_in.world_of(l.theirs[0]);
            let sides = sides(&bone, line, off, l.outer);
            // From skin to skin, which is what carries over.
            let clear = off.length() / size[0] - l.part.skin(from_game, s, &sides, bent);
            // In a folded knee, thigh and calf cover each other.
            let behind: f32 = sides[3..6].iter().sum();
            let to_knee = (s - l.part.knee as f32).abs();
            let covered = behind * bent * (2.0 - to_knee / 0.2).clamp(0.0, 1.0);
            let weight = hold(clear - point.deep) * (1.0 - covered);
            if weight > 0.0 {
                let [a, b] = l.ours.map(|n| bodies.ours(n));
                let line = (b - a) * l.part.end(to_game, bent);
                let clear = if l.part.solid { clear.max(point.deep) } else { clear };
                let away = off.normalize_or(Vec3::Y);
                let from = |s: f32| a + away * (l.part.skin(to_game, s, &sides, bent) + clear) * size[1];
                // The flesh is another where the arm ends.
                let near = within(from(s), line, s, point.shoulder, point.length);
                let near = within(from(near), line, s, point.shoulder, point.length);
                rest(weight, clear, [s, near].map(|s| from(s) + line * s));
            }
        }
        // The floor takes the height only.
        let clear = point.theirs.y / size[0];
        let weight = hold(clear - point.deep);
        if floor && weight > 0.0 {
            rest(
                weight,
                clear,
                [Vec3::new(point.ours.x, point.theirs.y, point.ours.z); 2],
            );
        }
        if total > 0.0 {
            (sum.map(|sum| sum / total), most)
        } else {
            ([point.ours; 2], 0.0)
        }
    }

    /// Both bodies with the clip's pose, for points beside them.
    pub fn over<'a>(&'a self, stand_in: &'a Scene, scene: &'a Scene) -> Skin<'a> {
        let base = [
            stand_in.world_of(self.floor[0]).inverse(),
            scene.world_of(self.floor[1]).inverse(),
        ];
        let at = |base: Mat4, scene: &Scene, n: usize| (base * scene.world_of(n)).w_axis.truncate();
        let upper = [
            at(base[0], stand_in, self.theirs[0][0]).distance(at(base[0], stand_in, self.theirs[0][1])),
            at(base[1], scene, self.ours[0][0]).distance(at(base[1], scene, self.ours[0][1])),
        ];
        Skin {
            reach: self,
            bodies: Bodies {
                game: self.games[1],
                base,
                stand_in,
                scene,
                size: [upper[0] / UPPER_ARM[self.games[0]], upper[1] / UPPER_ARM[self.games[1]]],
            },
        }
    }

    /// Bends the arms of a character that already has the stand-in's turns.
    pub fn apply(&self, stand_in: &Scene, scene: &mut Scene) {
        let base = [
            stand_in.world_of(self.floor[0]).inverse(),
            scene.world_of(self.floor[1]).inverse(),
        ];
        // The turns of the clip, which every round starts from.
        let clip = self.ours.map(|arm| [0, 1, 2].map(|i| scene.nodes[arm[i]].local.rot));
        let start = self.ours.map(|arm| arm.map(|n| base[1] * scene.world_of(n)));
        // An arm may rest on the other one, which moves too.
        for _ in 0..3 {
            for side in 0..2 {
                let theirs = self.theirs[side].map(|n| (base[0] * stand_in.world_of(n)).w_axis.truncate());
                let [shoulder, elbow, wrist, palm, finger] = start[side].map(|m| m.w_axis.truncate());
                let bodies = Bodies {
                    game: self.games[1],
                    base,
                    stand_in,
                    scene,
                    // Thickness goes with the body's size.
                    size: [
                        theirs[1].distance(theirs[0]) / UPPER_ARM[self.games[0]],
                        elbow.distance(shoulder) / UPPER_ARM[self.games[1]],
                    ],
                };
                let size = bodies.size[1];
                let length = (elbow.distance(shoulder) + wrist.distance(elbow)) * STRETCH;
                let point = |i: usize, ours: Vec3, deep: f32| Point {
                    theirs: theirs[i],
                    ours,
                    deep,
                    // From here to the point, for a hand that keeps its turn.
                    shoulder: shoulder + ours - wrist,
                    length,
                };
                let (at, most) = self.rest(&bodies, side, point(3, palm, PALM));
                let (tip, touch) = self.rest(&bodies, side, point(4, finger, FINGER));
                let solids = bodies.solids(&self.body);
                let arm = self.ours[side];
                for (n, rot) in arm.into_iter().zip(clip[side]) {
                    scene.nodes[n].local.rot = rot;
                }
                if most <= 0.0 {
                    continue;
                }
                let palm_to = palm + (at[1] - palm) * most;
                let palm_to = palm_to.lerp(outside(&solids, palm_to, PALM), most);
                // The fingers lie on the skin too, unless they are folded.
                let along = finger - palm;
                let open = (along.length() / (0.05 * size) - 0.5).clamp(0.0, 1.0);
                let straight = along.normalize_or(Vec3::Y);
                let mut way = (tip[0] - at[0]).normalize_or(straight);
                for _ in 0..3 {
                    for (share, deep) in [(0.5, FINGER), (1.0, FINGER)] {
                        let point = palm_to + way * along.length() * share;
                        way = (outside(&solids, point, deep) - palm_to).normalize_or(way);
                    }
                }
                let (axis, angle) = Quat::from_rotation_arc(straight, way).to_axis_angle();
                let tilt = Quat::from_axis_angle(axis, angle.min(TILT.to_radians()) * most * touch * open);
                let wrist_to = palm_to - tilt * (palm - wrist);
                let want = wrist_to.lerp(outside(&solids, wrist_to, PALM), most) - shoulder;
                let hinge = start[side][0].transform_vector3(Vec3::NEG_Z).normalize_or_zero();
                if let Some([upper, fore]) = bend(elbow - shoulder, wrist - shoulder, want, hinge) {
                    turn_arm(scene, self.floor[1], arm, [upper, fore, tilt]);
                }
            }
        }
    }
}

/// Both bodies, for what is beside them.
pub struct Skin<'a> {
    reach: &'a Reach,
    bodies: Bodies<'a>,
}

impl Skin<'_> {
    /// Where a point near the stand-in's skin is beside the character's, as
    /// far from it; `ours` where it would be by the bones alone. Both are in
    /// the world.
    pub fn beside(&self, theirs: Vec3, ours: Vec3) -> Vec3 {
        let point = Point {
            theirs: self.bodies.base[0].transform_point3(theirs),
            ours: self.bodies.base[1].transform_point3(ours),
            deep: 0.0,
            shoulder: Vec3::ZERO,
            length: f32::MAX.sqrt(),
        };
        let ours = point.ours;
        let parts = self.reach.body.iter().chain(self.reach.arms.iter().flatten());
        let (at, most) = self.reach.lies(&self.bodies, parts, false, point);
        self.bodies.base[1].inverse().transform_point3(ours.lerp(at[0], most))
    }
}

/// Both characters, for the places of their bones in the space of the bone
/// the floor is level with.
struct Bodies<'a> {
    /// The character's.
    game: usize,
    base: [Mat4; 2],
    stand_in: &'a Scene,
    scene: &'a Scene,
    size: [f32; 2],
}

impl Bodies<'_> {
    fn theirs(&self, node: usize) -> Vec3 {
        (self.base[0] * self.stand_in.world_of(node)).w_axis.truncate()
    }
    fn ours(&self, node: usize) -> Vec3 {
        (self.base[1] * self.scene.world_of(node)).w_axis.truncate()
    }
    /// How far a leg's knee is bent, from 0 to 1 at [`BENT`].
    fn bent(&self, l: &Line) -> f32 {
        let Some(third) = l.third else { return 0.0 };
        let [knee, other] = [l.part.knee, 1 - l.part.knee].map(|i| self.theirs(l.theirs[i]));
        let angle = (other - knee).angle_between(self.theirs(third) - knee);
        ((180.0 - angle.to_degrees() - BENT[0]) / (BENT[1] - BENT[0])).clamp(0.0, 1.0)
    }
    /// The parts of the character's own body.
    fn solids<'l>(&self, lines: &'l [Line]) -> Vec<Solid<'l>> {
        let solid = |l: &'l Line| {
            let from = self.ours(l.ours[0]);
            let bent = self.bent(l);
            Solid {
                l,
                game: self.game,
                bone: self.base[1] * self.scene.world_of(l.ours[0]),
                from,
                line: (self.ours(l.ours[1]) - from) * l.part.end(self.game, bent),
                bent,
                size: self.size[1],
            }
        };
        lines.iter().map(solid).collect()
    }
}

/// A part of the character's body that a hand stays out of.
struct Solid<'l> {
    l: &'l Line,
    game: usize,
    bone: Mat4,
    from: Vec3,
    line: Vec3,
    bent: f32,
    size: f32,
}

/// `point` moved out of the body until it is `deep` above the skin.
fn outside(solids: &[Solid], mut point: Vec3, deep: f32) -> Vec3 {
    for s in solids {
        let t = ((point - s.from).dot(s.line) / s.line.length_squared()).clamp(0.0, 1.0);
        let off = point - s.from - s.line * t;
        let sides = sides(&s.bone, s.line, off, s.l.outer);
        let least = (s.l.part.skin(s.game, t, &sides, s.bent) + deep) * s.size;
        let short = least - off.length();
        if short > 0.0 {
            // Near the bone, no side is the nearest one.
            let deep = (off.length() / (0.5 * least)).min(1.0);
            point += off.normalize_or_zero() * short * deep;
        }
    }
    point
}

/// A point of a hand that may rest on something.
struct Point {
    theirs: Vec3,
    ours: Vec3,
    /// How deep it lies under the hand's own skin.
    deep: f32,
    /// The arm, as seen from this point.
    shoulder: Vec3,
    length: f32,
}

/// A bone's turn in the world. A clip may squash the body, so it comes from
/// the turns above it and not from the matrix.
fn turn_of(scene: &Scene, node: usize) -> Quat {
    let mut turn = scene.nodes[node].local.rot;
    let mut above = scene.nodes[node].parent;
    while let Some(n) = above {
        turn = scene.nodes[n].local.rot * turn;
        above = scene.nodes[n].parent;
    }
    turn
}

/// Turns the upper arm, the forearm and the hand, each as given in the space
/// of the floor bone.
fn turn_arm(scene: &mut Scene, floor: usize, arm: [usize; 5], turns: [Quat; 3]) {
    let base = turn_of(scene, floor);
    let [upper, fore, hand, ..] = arm.map(|n| turn_of(scene, n));
    let turned = |turn: Quat, bone: Quat| base * turn * base.inverse() * bone;
    let new = [turned(turns[0], upper), turned(turns[1], fore), turned(turns[2], hand)];
    for (n, new) in arm.into_iter().zip(new) {
        let above = scene.nodes[n].parent.map_or(Quat::IDENTITY, |p| turn_of(scene, p));
        scene.nodes[n].local.rot = (above.inverse() * new).normalize();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const UP: f32 = 0.22;
    const FORE: f32 = 0.2;

    fn solved(elbow: Vec3, wrist: Vec3, want: Vec3) -> (Vec3, Vec3) {
        let [upper, fore] = bend(elbow, wrist, want, Vec3::NEG_Z).unwrap();
        let elbow_to = upper * elbow;
        (elbow_to, elbow_to + fore * (wrist - elbow))
    }

    #[test]
    fn a_hand_comes_to_the_spot() {
        let elbow = Vec3::new(0.0, -UP, 0.0);
        let wrist = elbow + FORE * Vec3::new(0.0, -0.8, 0.6);
        for want in [
            Vec3::new(0.05, -0.3, 0.2),
            Vec3::new(-0.1, -0.2, 0.1),
            Vec3::new(0.0, -0.1, 0.3),
        ] {
            let (_, at) = solved(elbow, wrist, want);
            assert!(at.distance(want) < 1e-4, "{at} for {want}");
        }
        // Nothing to do changes nothing.
        let (elbow_to, at) = solved(elbow, wrist, wrist);
        assert!(elbow_to.distance(elbow) < 1e-4 && at.distance(wrist) < 1e-4);
        // Too far away, the arm stretches towards it.
        let (_, at) = solved(elbow, wrist, Vec3::new(0.0, -1.0, 0.0));
        assert!((at.length() - STRETCH * (UP + FORE)).abs() < 1e-4 && at.y < -0.4);
    }

    #[test]
    fn a_straight_arm_bends_to_its_elbows_side_without_a_roll() {
        let elbow = Vec3::new(0.0, -UP, 1e-5);
        let wrist = Vec3::new(0.0, -UP - FORE, 0.0);
        let want = Vec3::new(0.0, -0.38, 0.0);
        let [upper, fore] = bend(elbow, wrist, want, Vec3::NEG_Z).unwrap();
        assert!((upper * elbow).z < -0.01);
        for turn in [upper, fore] {
            assert!(turn.to_axis_angle().1.to_degrees().abs() < 60.0, "{turn}");
        }
    }

    #[test]
    fn a_spot_out_of_reach_slides_along_the_limb() {
        let (from, line) = (Vec3::new(0.0, -0.5, 0.0), Vec3::new(0.0, 0.0, 0.5));
        // Within reach it stays, and beyond it stops where the arm ends.
        assert_eq!(within(from, line, 0.1, Vec3::ZERO, 0.6), 0.1);
        let t = within(from, line, 1.0, Vec3::ZERO, 0.6);
        assert!(((from + line * t).length() - 0.6).abs() < 1e-4);
        // Nothing of the limb within reach: its nearest place.
        assert_eq!(within(from, line, 1.0, Vec3::ZERO, 0.4), 0.0);
    }

    /// A thigh along -Y with its knee straight.
    fn thigh() -> Solid<'static> {
        static LINE: Line = Line {
            theirs: [0; 2],
            ours: [0; 2],
            third: None,
            outer: Vec3::NEG_X,
            part: BODY[0],
        };
        Solid {
            l: &LINE,
            game: 1,
            bone: Mat4::IDENTITY,
            from: Vec3::ZERO,
            line: Vec3::new(0.0, -0.4, 0.0),
            bent: 0.0,
            size: 1.0,
        }
    }

    #[test]
    fn every_direction_counts_once() {
        let line = Vec3::NEG_Y;
        for i in 0..32 {
            let a = i as f32 / 32.0 * TAU;
            for up in [0.0, 0.5, 5.0] {
                let share = sides(&Mat4::IDENTITY, line, Vec3::new(a.sin(), up, a.cos()), Vec3::NEG_X);
                assert!((share.iter().sum::<f32>() - 1.0).abs() < 1e-4 && share.iter().all(|s| *s >= 0.0));
            }
        }
        let front = sides(&Mat4::IDENTITY, line, Vec3::Z, Vec3::NEG_X);
        let outer = sides(&Mat4::IDENTITY, line, Vec3::NEG_X, Vec3::NEG_X);
        assert!(front[0] > 0.999 && outer[2] > 0.999);
    }

    #[test]
    fn a_hand_stays_out_of_the_body() {
        let solid = [thigh()];
        // In front of the middle of the thigh the skin is about 70 mm away.
        let at = outside(&solid, Vec3::new(0.0, -0.2, 0.05), PALM);
        assert!((0.08..0.1).contains(&at.z) && at.x.abs() < 1e-4, "{at}");
        let free = Vec3::new(0.0, -0.2, 0.2);
        assert_eq!(outside(&solid, free, PALM), free);
    }

    #[test]
    fn a_folded_knee_ends_where_the_flesh_does() {
        let thigh = BODY[0];
        assert_eq!([0, 1].map(|game| thigh.end(game, 0.0)), [1.0; 2]);
        assert_eq!([0, 1].map(|game| thigh.end(game, 1.0)), KNEE);
        assert_eq!(BODY[2].end(1, 1.0), 1.0);
    }

    #[test]
    fn koikatsus_crouch_puts_the_hands_on_the_knees() {
        let (Ok(install), Ok(game)) = (crate::aicomi::shared(), rk_vfs::Game::open_user(&[])) else {
            eprintln!("skipped: needs both games");
            return;
        };
        let library = crate::animations::Library::read(&game);
        let Some(e) = library.find(0, 8, 0) else {
            eprintln!("skipped: no pose");
            return;
        };
        let card = install.card("ill_Default_Female").unwrap();
        let mut chara = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        let motion =
            crate::motion::load(&game, &e.bundle, &e.controller, &e.state, e.over(), &chara.parameters).unwrap();
        let bound = motion.bind(&crate::motion::Skeleton::of_any(&chara.scene, chara.animator));
        let on = [crate::clothes_state::ON; crate::clothes_state::KINDS];
        chara.animate(&bound, 0.0, &on);
        let at = |name: String| {
            let node = chara.scene.find(chara.animator, &name).unwrap();
            chara.scene.world_of(node).w_axis.truncate()
        };
        for side in ["L", "R"] {
            let (hip, knee) = (at(format!("cf_j_thigh00_{side}")), at(format!("cf_j_leg01_{side}")));
            let palm = at(format!("cf_j_middle01_{side}"));
            let t = (palm - hip).dot(knee - hip) / (knee - hip).length_squared();
            let off = palm.distance(hip + (knee - hip) * t);
            assert!((0.8..1.05).contains(&t), "{side}: {t}");
            assert!((0.06..0.09).contains(&off), "{side}: {off}");
        }
    }
}
