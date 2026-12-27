// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The spheres and capsules on the body that bone chains rest on:
//! `MagicaSphereCollider` and `MagicaCapsuleCollider`, and how
//! `CollisionJob` and `CollisionExtrusionJob` push with them.

use super::bone_cloth::{rotation_of, Place};
use crate::scene::{Instance, Scene};
use glam::{Mat3, Vec3};
use rk_unityfs::UObject;

/// A `MagicaSphereCollider` or `MagicaCapsuleCollider`.
pub(super) struct Collider {
    pub node: usize,
    center: Vec3,
    /// A capsule's axis; zero for a sphere.
    axis: Vec3,
    length: f32,
    radii: [f32; 2],
}

impl Collider {
    /// Those of the skeleton. `HumanBody.SetBodyBone` turns the ones on the
    /// breasts off for a male.
    pub fn read_all(scene: &Scene, body: &Instance, male: bool) -> Vec<Self> {
        const MALE_OFF: [&str; 4] = [
            "cf_hit_bust02_L",
            "cf_hit_bust02_R",
            "cf_hit_bust03_L",
            "cf_hit_bust03_R",
        ];
        body.scripts
            .iter()
            .filter(|(node, _)| !(male && MALE_OFF.contains(&scene.nodes[*node].name.as_str())))
            .filter_map(|(node, script)| Self::read(*node, &script.read().ok()?))
            .collect()
    }

    fn read(node: usize, o: &UObject) -> Option<Self> {
        o.get("isGlobal")?;
        let center = Vec3::from(o.get("center")?.floats::<3>()?);
        Some(match o.f32("radius") {
            Some(radius) => Collider {
                node,
                center,
                axis: Vec3::ZERO,
                length: 0.0,
                radii: [radius; 2],
            },
            None => Collider {
                node,
                center,
                axis: match o.i64("axis")? {
                    0 => Vec3::X,
                    1 => Vec3::Y,
                    _ => Vec3::Z,
                },
                length: o.f32("length")?,
                radii: [o.f32("startRadius")?, o.f32("endRadius")?],
            },
        })
    }

    #[cfg(test)]
    pub fn ball(node: usize, center: Vec3, radius: f32) -> Self {
        Collider {
            node,
            center,
            axis: Vec3::ZERO,
            length: 0.0,
            radii: [radius; 2],
        }
    }

    pub fn posed(&self, scene: &Scene) -> Shape {
        let world = scene.world_of(self.node);
        let scale = world.to_scale_rotation_translation().0.abs();
        let sphere = self.axis == Vec3::ZERO;
        let size = if sphere { scale.x } else { scale.dot(self.axis) };
        Shape {
            at: Place {
                pos: world.transform_point3(self.center),
                rot: rotation_of(scene, Some(self.node)),
            },
            reach: self.axis * self.length * size,
            radii: self.radii.map(|r| r * size),
        }
    }
}

/// A collider in the pose.
pub(super) struct Shape {
    pub at: Place,
    /// From the middle to the end of a capsule, before it turns.
    reach: Vec3,
    radii: [f32; 2],
}

/// How a collider went from its place at the last step to the one at this.
pub(super) struct Pass {
    from: Vec3,
    to: Vec3,
    turn: Mat3,
    /// From the middle to the end of a capsule, before and after.
    halves: [Vec3; 2],
    /// One over twice the length of that squared, 0 for a sphere.
    inverse: f32,
    radii: [f32; 2],
}

impl Shape {
    pub fn pass(&self, from: &Place, to: &Place) -> Pass {
        let half = from.rot * self.reach;
        Pass {
            from: from.pos,
            to: to.pos,
            turn: Mat3::from_quat(to.rot * from.rot.inverse()),
            halves: [half, to.rot * self.reach],
            inverse: if half == Vec3::ZERO {
                0.0
            } else {
                0.5 / half.length_squared()
            },
            radii: self.radii,
        }
    }
}

impl Pass {
    /// Where a point on the collider went with it.
    pub fn takes(&self, p: Vec3) -> Vec3 {
        self.to + self.turn * (p - self.from)
    }

    /// Moves `pos` out of the collider. Gives the way out and the distance
    /// to the surface, `CollisionJob.SphereColliderDetection` and
    /// `CapsuleColliderDetection`. The way out is by the side `pos` is on of
    /// where the collider was, so a fast one cannot pass over a bone.
    pub fn push(&self, pos: &mut Vec3, radius: f32) -> (Vec3, f32) {
        let [was, is] = self.halves;
        let off = *pos - self.from;
        let along = ((off + was).dot(was) * self.inverse).clamp(0.0, 1.0);
        let share = along * 2.0 - 1.0;
        let away = (self.turn * (off - was * share)).normalize_or_zero();
        let reach = self.radii[0] + (self.radii[1] - self.radii[0]) * along + radius;
        let distance = (*pos - self.to - is * share).dot(away) - reach;
        if distance < 0.0 {
            *pos -= away * distance;
        }
        (away, distance)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use glam::Quat;

    fn at(pos: Vec3) -> Place {
        Place {
            pos,
            rot: Quat::IDENTITY,
        }
    }

    #[test]
    fn a_capsule_reaches_along_its_axis() {
        let shape = Shape {
            at: at(Vec3::new(0.0, -0.05, -0.02)),
            reach: Vec3::X * 0.1,
            radii: [0.025; 2],
        };
        let mut p = Vec3::new(0.08, -0.05, 0.0);
        let (away, distance) = shape.pass(&shape.at, &shape.at).push(&mut p, 0.001);
        assert!((away - Vec3::Z).length() < 1e-5 && (distance + 0.006).abs() < 1e-6);
        assert!((p.z - 0.006).abs() < 1e-6);
    }

    #[test]
    fn a_leg_that_passes_a_bone_in_one_step_still_pushes_it_ahead() {
        let leg = Shape {
            at: at(Vec3::ZERO),
            reach: Vec3::Y * 0.2,
            radii: [0.05; 2],
        };
        let pass = leg.pass(&leg.at, &at(Vec3::X * 0.1));
        let mut bone = Vec3::X * 0.06;
        let (away, distance) = pass.push(&mut bone, 0.01);
        assert!((bone - Vec3::X * 0.16).length() < 1e-6, "{bone}");
        assert!(away.x > 0.99 && distance < 0.0);
    }

    #[test]
    fn a_point_goes_and_turns_with_its_collider() {
        let ball = Shape {
            at: at(Vec3::X),
            reach: Vec3::ZERO,
            radii: [0.05; 2],
        };
        let to = Place {
            pos: Vec3::Z,
            rot: Quat::from_rotation_y(std::f32::consts::FRAC_PI_2),
        };
        let pass = ball.pass(&ball.at, &to);
        assert!(pass.takes(Vec3::X * 2.0).length() < 1e-6);
    }
}
