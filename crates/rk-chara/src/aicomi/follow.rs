// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What MagicaCloth 1 does around its steps while a scene plays.
//!
//! Every frame `PreProcessTeamDataJob` measures how far the component's
//! influence target went, `CopyBoneToParticleJob` takes the bones along by
//! the part of it they are not to feel, `UpdateTime` counts the steps that
//! fit, and `PostUpdatePhysicsJob` shows the bones between two steps.

use super::bone_cloth::{Curve, Place, DT};
use super::colliders::{Pass, Shape};
use crate::scene::Scene;
use glam::{Mat4, Quat, Vec3};
use rk_unityfs::{UObject, UValue};

/// `CalcMaxUpdateCount`: a slower frame slows the physics down.
const MOST_STEPS: usize = 4;

/// How much of its target's movement a component's bones feel.
pub(super) struct Follow {
    pub node: usize,
    init_scale: f32,
    moves: Curve,
    turns: Curve,
    /// Beyond these the bones go along, in m/s and degrees/s.
    top_speed: f32,
    top_turn: f32,
    /// A jump of so many metres or degrees starts the bones over.
    teleport: Option<[f32; 2]>,
    /// Seconds until the bones have their full speed after that.
    calm: f32,
}

impl Follow {
    /// `node` is the component's influence target, itself unless it names
    /// one.
    pub fn read(params: &UValue, data: &UObject, node: usize) -> Option<Self> {
        let f = |name: &str| params.get(name).and_then(UValue::as_f32);
        let on = |name: &str| params.get(name).and_then(UValue::as_i64) == Some(1);
        let teleport = if on("useResetTeleport") {
            // Mode 1 keeps the bones' shape instead; nothing has it.
            if params.get("teleportMode")?.as_i64() != Some(0) {
                return None;
            }
            Some([f("teleportDistance")?, f("teleportRotation")?])
        } else {
            None
        };
        let mut top_speed = f("maxMoveSpeed")?;
        // A chain that may only turn so far follows faster moves sooner.
        if on("useClampRotation") {
            let angle = Curve::read(params, "clampRotationAngle2")?.at(0.5);
            top_speed = ((angle / 90.0).clamp(0.0, 1.0) * 10.0).max(1.0).min(top_speed);
        }
        let init_scale = Vec3::from(data.get("initScale")?.floats::<3>()?).length();
        (init_scale > 0.0).then_some(Follow {
            node,
            init_scale,
            moves: Curve::read(params, "worldMoveInfluence")?,
            turns: Curve::read(params, "worldRotationInfluence")?,
            top_speed,
            top_turn: f("maxRotationSpeed")?,
            teleport,
            calm: f("resetStabilizationTime")?,
        })
    }

    /// Feels nothing, for tests of the steps alone.
    #[cfg(test)]
    pub fn still() -> Self {
        Follow {
            node: 0,
            init_scale: 1.0,
            moves: Curve::flat(0.0),
            turns: Curve::flat(0.0),
            top_speed: 10.0,
            top_turn: 720.0,
            teleport: None,
            calm: 0.0,
        }
    }

    /// `scaleRatio`.
    pub fn ratio(&self, scene: &Scene) -> f32 {
        scene.world_of(self.node).to_scale_rotation_translation().0.length() / self.init_scale
    }
}

/// The bones of a component between two frames, in the world.
pub(super) struct Motion {
    /// Where the influence target was.
    target: Place,
    /// Time not yet stepped through.
    owed: f32,
    /// `velocityWeight`.
    pub ease: f32,
    pub now: Vec<Vec3>,
    pub speed: Vec<Vec3>,
    /// The speed the last step really had, corrections included.
    pub real: Vec<Vec3>,
    pub friction: Vec<f32>,
    pub grip: Vec<f32>,
    /// The collider each bone touched in the last step and the way out of it.
    pub touched: Vec<Option<(usize, Vec3)>>,
    /// Where the colliders were at the last step.
    pub limbs: Vec<Place>,
    shown: Vec<Vec3>,
}

/// The time of one frame.
pub(super) struct Frame {
    pub steps: usize,
    passed: f32,
}

impl Motion {
    pub fn at_rest(bones: Vec<Vec3>, target: Place) -> Self {
        let n = bones.len();
        Motion {
            target,
            owed: 0.0,
            ease: 1.0,
            speed: vec![Vec3::ZERO; n],
            real: vec![Vec3::ZERO; n],
            friction: vec![0.0; n],
            grip: vec![0.0; n],
            touched: vec![None; n],
            limbs: Vec::new(),
            shown: bones.clone(),
            now: bones,
        }
    }

    /// Moves everything with the character, which nothing here is to feel.
    pub fn carry(&mut self, moved: Mat4) {
        let turn = moved.to_scale_rotation_translation().1;
        for place in self.limbs.iter_mut().chain([&mut self.target]) {
            place.pos = moved.transform_point3(place.pos);
            place.rot = turn * place.rot;
        }
        for p in self.now.iter_mut().chain(&mut self.shown) {
            *p = moved.transform_point3(*p);
        }
        for v in self.speed.iter_mut().chain(&mut self.real) {
            *v = turn * *v;
        }
    }

    /// Takes the bones along to `target`. `depth` is each bone's, for the
    /// curves.
    pub fn begin(
        &mut self,
        follow: &Follow,
        target: Place,
        ratio: f32,
        base: &[Place],
        depth: &[f32],
        dt: f32,
    ) -> Frame {
        let by = target.pos - self.target.pos;
        let mut turn = target.rot * self.target.rot.inverse();
        if turn.w < 0.0 {
            turn = -turn;
        }
        let angle = turn.to_axis_angle().1.to_degrees();
        self.ease = (self.ease + dt / follow.calm.max(1e-6)).min(1.0);
        let jumped = follow
            .teleport
            .is_some_and(|[far, wide]| by.length() >= far * ratio || angle >= wide);
        if jumped {
            *self = Motion::at_rest(base.iter().map(|b| b.pos).collect(), target);
            self.owed = DT;
            self.ease = if follow.calm > 1e-6 { 0.0 } else { 1.0 };
        } else {
            // What is over the top speed goes unfelt.
            let over = |amount: f32, top: f32| {
                let speed = amount / dt.max(1e-6);
                if speed > top {
                    (speed - top) / speed
                } else {
                    0.0
                }
            };
            let fast = [over(by.length(), follow.top_speed), over(angle, follow.top_turn)];
            let unfelt = |felt: f32, over: f32| (1.0 - felt) * (1.0 - over) + over;
            let was = self.target.pos;
            let taken = |depth: f32, p: Vec3| {
                let turn = Quat::IDENTITY.slerp(turn, unfelt(follow.turns.at(depth), fast[1]));
                let to = was + turn * (p - was) + by * unfelt(follow.moves.at(depth), fast[0]);
                (to, turn)
            };
            for limb in &mut self.limbs {
                let (to, turn) = taken(0.0, limb.pos);
                *limb = Place {
                    pos: to,
                    rot: turn * limb.rot,
                };
            }
            for (i, &d) in depth.iter().enumerate() {
                let (to, turn) = taken(d, self.now[i]);
                self.shown[i] += to - self.now[i];
                self.now[i] = to;
                self.speed[i] = turn * self.speed[i];
            }
            self.target = target;
        }
        self.owed += dt;
        let fits = (self.owed / DT) as usize;
        self.owed -= fits as f32 * DT;
        Frame {
            steps: fits.min(MOST_STEPS),
            passed: dt,
        }
    }

    /// Where the bones that follow the animation are at the frame's step
    /// `step`: on the way to where they end up.
    pub fn lead(&mut self, frame: &Frame, step: usize, start: &[Vec3], base: &[Place], moves: &[bool]) {
        let share = self.share(frame, step);
        for i in (0..base.len()).filter(|&i| !moves[i]) {
            self.now[i] = start[i].lerp(base[i].pos, share);
        }
    }

    /// `lead` for the colliders.
    pub fn lead_limbs(&mut self, frame: &Frame, step: usize, start: &[Place], shapes: &[Shape]) -> Vec<Pass> {
        let share = self.share(frame, step);
        let ends = start.iter().zip(shapes);
        self.limbs
            .iter_mut()
            .zip(ends)
            .map(|(limb, (start, shape))| {
                let to = Place {
                    pos: start.pos.lerp(shape.at.pos, share),
                    rot: start.rot.slerp(shape.at.rot, share),
                };
                shape.pass(&std::mem::replace(limb, to), &to)
            })
            .collect()
    }

    /// How much of the way to the pose step `step` of the frame is.
    fn share(&self, frame: &Frame, step: usize) -> f32 {
        ((step + 1) as f32 * DT / (self.owed + frame.steps as f32 * DT)).min(1.0)
    }

    /// Where the bones show once the frame's steps are done: toward where
    /// the next step would bring them.
    pub fn show(&mut self, frame: &Frame, base: &[Place], moves: &[bool]) -> Vec<Vec3> {
        let share = frame.passed / (frame.passed + DT - self.owed);
        for i in 0..base.len() {
            self.shown[i] = if moves[i] {
                self.shown[i].lerp(self.now[i] + self.real[i] * DT, share)
            } else {
                base[i].pos
            };
        }
        self.shown.clone()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn follow() -> Follow {
        Follow {
            node: 0,
            init_scale: 1.0,
            moves: Curve::flat(0.5),
            turns: Curve::flat(0.5),
            top_speed: 2.0,
            top_turn: 720.0,
            teleport: Some([0.2, 45.0]),
            calm: 0.1,
        }
    }

    fn at(pos: Vec3) -> Place {
        Place {
            pos,
            rot: Quat::IDENTITY,
        }
    }

    /// One bone 10 cm below the target, moved by `by` in one frame; how far
    /// it came along, and the frame.
    fn moved(by: Vec3, dt: f32) -> (Vec3, Motion, Frame) {
        let bone = Vec3::new(0.0, -0.1, 0.0);
        let mut m = Motion::at_rest(vec![bone], at(Vec3::ZERO));
        let frame = m.begin(&follow(), at(by), 1.0, &[at(bone + by)], &[0.0], dt);
        (m.now[0] - bone, m, frame)
    }

    #[test]
    fn a_bone_feels_half_of_a_slow_move_and_no_more_than_the_top_speed() {
        let (slow, ..) = moved(Vec3::X * 0.01, 1.0 / 60.0);
        assert!((slow.x - 0.005).abs() < 1e-6, "{slow}");
        // 6 m/s against 2: two thirds unfelt, and half of the rest.
        let (fast, ..) = moved(Vec3::X * 0.1, 1.0 / 60.0);
        assert!((fast.x - 0.1 * (2.0 / 3.0 + 1.0 / 6.0)).abs() < 1e-5, "{fast}");
    }

    #[test]
    fn a_jump_starts_the_bones_over() {
        let (by, m, frame) = moved(Vec3::X * 0.3, 1.0 / 60.0);
        assert!((by.x - 0.3).abs() < 1e-6);
        assert_eq!((m.ease, m.speed[0]), (0.0, Vec3::ZERO));
        assert!(frame.steps >= 1);
    }

    #[test]
    fn steps_keep_time_at_any_frame_rate() {
        for fps in [30.0, 60.0, 144.0] {
            let mut m = Motion::at_rest(vec![Vec3::ZERO], at(Vec3::ZERO));
            let steps: usize = (0..fps as usize * 2)
                .map(|_| {
                    m.begin(&follow(), at(Vec3::ZERO), 1.0, &[at(Vec3::ZERO)], &[0.0], 1.0 / fps)
                        .steps
                })
                .sum();
            assert!((179..=180).contains(&steps), "{steps} at {fps}");
        }
    }

    /// Bones on the animation arrive with the frame when its steps end on
    /// it, and get there evenly.
    #[test]
    fn bones_on_the_animation_go_there_evenly() {
        let mut m = Motion::at_rest(vec![Vec3::ZERO], at(Vec3::ZERO));
        let frame = m.begin(&follow(), at(Vec3::ZERO), 1.0, &[at(Vec3::X)], &[0.0], 3.0001 * DT);
        assert_eq!(frame.steps, 3);
        for step in 0..3 {
            m.lead(&frame, step, &[Vec3::ZERO], &[at(Vec3::X)], &[false]);
            assert!((m.now[0].x - (step + 1) as f32 / 3.0).abs() < 1e-3);
        }
    }

    #[test]
    fn carrying_the_state_is_no_move() {
        let bone = Vec3::new(0.0, -0.1, 0.0);
        let mut m = Motion::at_rest(vec![bone], at(Vec3::ZERO));
        let by = Mat4::from_rotation_translation(Quat::from_rotation_y(1.0), Vec3::X * 3.0);
        m.carry(by);
        let target = Place {
            pos: Vec3::X * 3.0,
            rot: Quat::from_rotation_y(1.0),
        };
        let to = by.transform_point3(bone);
        m.begin(&follow(), target, 1.0, &[at(to)], &[0.0], 1.0 / 60.0);
        assert_eq!(m.ease, 1.0);
        assert!(m.now[0].distance(to) < 1e-5);
    }
}
