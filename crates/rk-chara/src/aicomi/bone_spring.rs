// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The springs of AiComi's chest and hips.
//!
//! The skeleton carries six `MagicaBoneSpring`s, two for each breast and
//! one for each hip, and each moves a single bone. A step is
//! `ForceAndVelocityJob`, `SpringJob` back toward the pose, and
//! `ClampPositionJob`, which holds the bone in a box and a ball around it.

use super::bone_cloth::{clamp_length, Curve, Place, DT};
use super::follow::{Follow, Motion};
use crate::scene::{Scene, Trs};
use glam::{Quat, Vec3};
use rk_unityfs::{UObject, UValue};

/// The sliders of the body that set the chest, 0 to 1.
#[derive(Clone, Copy)]
pub struct Chest {
    pub softness: [f32; 2],
    pub weight: f32,
    pub size: f32,
}

/// What a spring moves, by the name of its component.
#[derive(Clone, Copy, PartialEq, Eq)]
pub(super) enum Part {
    /// The first or the second spring of a breast.
    Breast(usize),
    Hip,
}

pub(super) struct Spring {
    pub part: Part,
    pub bone: usize,
    pub prefab: Trs,
    /// Where it came to rest last.
    pub settled: Trs,
    pub follow: Follow,
    pub motion: Option<Motion>,
    gravity: Vec3,
    drag: f32,
    top_speed: f32,
    power: f32,
    /// The ball's radius, and the box as shares of it, below and above.
    reach: f32,
    least: Vec3,
    most: Vec3,
    /// `AdjustRotationWorker` mode 1: the bone turns as it is pushed aside.
    turns: bool,
    /// `blendWeight`: how much of the movement shows.
    shows: f32,
}

impl Spring {
    /// `None` for a component with a rule that is not ported. `target` finds
    /// the node of an object reference.
    pub fn read(
        scene: &Scene,
        name: &str,
        obj: &UObject,
        data: &UObject,
        target: impl Fn(&UValue) -> Option<usize>,
    ) -> Option<Self> {
        let part = match name.strip_prefix("Magica Spring ")? {
            n if n.starts_with("Breast 01") => Part::Breast(0),
            n if n.starts_with("Breast 02") => Part::Breast(1),
            n if n.starts_with("Hips") => Part::Hip,
            _ => return None,
        };
        let p = obj.get("clothParams")?;
        let f = |name: &str| p.get(name).and_then(UValue::as_f32);
        let on = |name: &str| p.get(name).and_then(UValue::as_i64) == Some(1);
        let start = |name: &str| Some(Curve::read(p, name)?.at(0.0));
        let ported = on("useSpring")
            && on("useClampPositionLength")
            && on("useGravity")
            && on("useDrag")
            && on("useMaxVelocity")
            && !on("useCollision")
            && f("clampPositionVelocityInfluence") == Some(1.0);
        let turns = match p.get("adjustMode")?.as_i64()? {
            0 => false,
            1 if f("adjustRotationPower") == Some(1.0) => true,
            _ => return None,
        };
        let [bone] = obj.get("useTransformList")?.as_array()? else {
            return None;
        };
        let bone = target(bone).filter(|_| ported)?;
        let axes = |of: &str| {
            Some(Vec3::new(
                f(&format!("{of}X"))?,
                f(&format!("{of}Y"))?,
                f(&format!("{of}Z"))?,
            ))
        };
        Some(Spring {
            part,
            bone,
            prefab: scene.nodes[bone].local,
            settled: scene.nodes[bone].local,
            follow: Follow::read(p, data, target(p.get("influenceTarget")?)?)?,
            motion: None,
            gravity: Vec3::from(p.get("gravityDirection")?.floats::<3>()?).normalize_or_zero() * start("gravity")?,
            drag: start("drag")?,
            top_speed: start("maxVelocity")?,
            power: f("springPower")?,
            reach: start("clampPositionLength")?,
            least: axes("clampPositionMinRatio")?,
            most: axes("clampPositionRatio")?,
            turns,
            shows: 1.0,
        })
    }

    /// `HumanBody.ChangeBustSpring`, `ChangeBustGravity` and
    /// `ChangeBustClamp`, with the ranges of the game's `ShakeCorrectData`.
    pub fn tune(&mut self, chest: &Chest) {
        const POWER: [f32; 2] = [0.1, 0.02];
        const LIFT: [f32; 2] = [1.0, 0.5];
        const DRAG: f32 = 0.08;
        let Part::Breast(which) = self.part else { return };
        let within = |[a, b]: [f32; 2], t: f32| a + (b - a) * t.clamp(0.0, 1.0);
        let soft = chest.softness[which];
        self.power = within(POWER, soft);
        self.drag = within([DRAG, 0.0], (soft - 0.5) * 2.0);
        self.gravity = Vec3::Y * (within(LIFT, chest.weight) - 1.0) * 10.0;
        self.shows = within([0.001, 1.0], chest.size);
    }

    /// One step; gives how far the bone went.
    pub fn step(&self, base: &Place, ratio: f32, m: &mut Motion) -> f32 {
        let old = m.now[0];
        let mut next = old + (m.speed[0] * m.ease * (1.0 - self.drag) + self.gravity * ratio * DT) * DT;
        next = next.lerp(base.pos, self.power);
        let reach = self.reach * ratio;
        let off = (base.rot.inverse() * (next - base.pos)).clamp(self.least * -reach, self.most * reach);
        next = base.pos + base.rot * clamp_length(off, 0.0, reach);
        m.speed[0] = clamp_length((next - old) / DT, 0.0, self.top_speed * ratio);
        m.real[0] = m.speed[0];
        m.now[0] = next;
        next.distance(old)
    }

    /// The bone's place once it is at `pos`; `still` keeps it on the pose.
    pub fn place(&self, base: &Place, pos: Vec3, ratio: f32, still: bool) -> Place {
        let pos = if still {
            base.pos
        } else {
            base.pos.lerp(pos, self.shows)
        };
        let mut rot = base.rot;
        if self.turns {
            let off = base.rot.inverse() * (pos - base.pos) / ratio;
            rot *= Quat::from_rotation_y(off.x) * Quat::from_rotation_x(-off.y);
        }
        Place { pos, rot }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A breast's second spring as the game saves it.
    fn spring() -> Spring {
        Spring {
            part: Part::Breast(1),
            bone: 0,
            prefab: Trs::default(),
            settled: Trs::default(),
            follow: Follow::still(),
            motion: None,
            gravity: Vec3::ZERO,
            drag: 0.08,
            top_speed: 10.0,
            power: 0.05,
            reach: 0.1,
            least: Vec3::ONE,
            most: Vec3::new(1.0, 0.2, 0.2),
            turns: true,
            shows: 1.0,
        }
    }

    const HOME: Place = Place {
        pos: Vec3::ZERO,
        rot: Quat::IDENTITY,
    };

    fn chest(softness: f32, weight: f32) -> Chest {
        Chest {
            softness: [softness; 2],
            weight,
            size: 1.0,
        }
    }

    #[test]
    fn a_pushed_spring_swings_and_comes_back() {
        let spring = spring();
        let mut m = Motion::at_rest(vec![Vec3::X * 0.05], HOME);
        let mut least = 0.0f32;
        for _ in 0..180 {
            spring.step(&HOME, 1.0, &mut m);
            least = least.min(m.now[0].x);
        }
        assert!(least < -0.005, "no swing past the middle: {least}");
        assert!(m.now[0].length() < 0.001, "{}", m.now[0]);
    }

    #[test]
    fn the_box_and_the_ball_hold_it() {
        let spring = spring();
        for (to, most) in [(Vec3::Y, 0.02), (-Vec3::Y, 0.1), (Vec3::X, 0.1)] {
            let mut m = Motion::at_rest(vec![to], HOME);
            spring.step(&HOME, 1.0, &mut m);
            assert!((m.now[0].length() - most).abs() < 1e-5, "{to}: {}", m.now[0]);
        }
    }

    #[test]
    fn soft_and_heavy_sag_the_most() {
        let sag = |softness, weight| {
            let mut spring = spring();
            spring.tune(&chest(softness, weight));
            let mut m = Motion::at_rest(vec![Vec3::ZERO], HOME);
            for _ in 0..900 {
                spring.step(&HOME, 1.0, &mut m);
            }
            m.now[0].y
        };
        assert_eq!(sag(0.5, 0.0), 0.0);
        assert!(sag(0.5, 1.0) < 0.0);
        assert!(sag(1.0, 1.0) < sag(0.5, 1.0));
    }

    #[test]
    fn a_garment_or_a_flat_chest_holds_it_still() {
        let mut spring = spring();
        let off = Vec3::X * 0.05;
        assert_eq!(spring.place(&HOME, off, 1.0, true).pos, Vec3::ZERO);
        spring.tune(&Chest {
            size: 0.0,
            ..chest(0.5, 0.5)
        });
        assert!(spring.place(&HOME, off, 1.0, false).pos.length() < 1e-4);
    }
}
