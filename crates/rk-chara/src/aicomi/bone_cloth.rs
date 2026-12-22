// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Where AiComi's cloth physics leaves a strand of bones at rest.
//!
//! Hair and skirts hang on MagicaCloth 1 bone chains (`MagicaBoneCloth`).
//! `Strands` runs the game's own step on each chain, from the pose
//! until nothing moves any more, and puts the bones there. One step is
//! `PhysicsManagerCompute.UpdatePhysics`, 90 times a second:
//!
//! 1. `ForceAndVelocityJob`: drag, then gravity times `scaleRatio`.
//! 2. `ColliderCollisionConstraint`: out of the body's spheres and
//!    capsules, with friction from 3 cm before their surface on.
//! 3. `ClampDistanceConstraint`: the distance to the root stays between two
//!    ratios of its length.
//! 4. `RestoreDistanceConstraint`: neighbours pull each other back to their
//!    length, the lighter one moves more.
//! 5. `CompositeRotationConstraint`: turns each bone towards its direction
//!    in the prefab, and holds it within an angle of it.
//! 6. `FixPositionJob`: the new speed, less what the constraints say does
//!    not count as movement, then friction and the top speed.
//!
//! `scaleRatio` is `|world scale| / |initScale|`. With `useAnimatedDistance`
//! the lengths are those between the unmoved bones, which have the
//! character's scale in them already, and still get multiplied by it. So on
//! a head scaled to 0.89 every strand settles at 0.89 of the length the
//! prefab gives it, and the hair ends higher.
//!
//! Springs, triangles, twist, volume, penetration, the second and third
//! distance rule and the older rotation rules are not ported. A chain that
//! uses one only gets its length (`settle_lengths`).

use crate::scene::{Instance, Scene, Trs};
use glam::{Quat, Vec3};
use rk_unityfs::{UObject, UValue};
use rk_vfs::Assets;
use std::collections::HashMap;

/// `UpdateTimeManager.updatePerSecond`: 90 unless a scene says otherwise,
/// and none does. The powers below are per 1/90 s, so they apply as saved.
const DT: f32 = 1.0 / 90.0;
/// `ColliderCollisionConstraint`: friction starts this far from a surface.
const FRICTION_RANGE: f32 = 0.03;
/// A chain is at rest once no bone moves further than this in a step, in
/// metres.
const STILL: f32 = 1e-7;
/// Steps after which a chain counts as at rest anyway: 10 s.
const MOST_STEPS: usize = 900;

/// Shortens the bone chains of `inst` to the length they settle at. Every
/// slider must be applied before, as the scale counts.
pub fn settle_lengths(scene: &mut Scene, assets: &Assets, inst: &Instance) {
    for (node, script) in &inst.scripts {
        let Ok(obj) = script.read() else { continue };
        if obj.get("useAnimatedDistance").and_then(UValue::as_i64) != Some(1) {
            continue;
        }
        let Some(data) = obj
            .get("clothData")
            .and_then(UValue::as_pptr)
            .and_then(|p| assets.deref(&script.file, p))
            .and_then(|d| d.read().ok())
        else {
            continue;
        };
        // Spring bones have no lengths to keep.
        if list(&data, "structDistanceDataList").is_empty() {
            continue;
        }
        let roots: Vec<usize> = obj
            .path("clothTarget.rootList")
            .and_then(UValue::as_array)
            .into_iter()
            .flatten()
            .filter_map(UValue::as_pptr)
            .filter_map(|p| assets.deref(&script.file, p))
            .filter_map(|t| inst.transform_nodes.get(&t.key()).copied())
            .collect();
        let fixed: Vec<bool> = list(&data, "selectionData")
            .iter()
            .map(|v| v.as_i64() == Some(FIXED))
            .collect();
        let Some(moving) = moving_bones(scene, &roots, &fixed) else {
            continue;
        };
        let init = data
            .get("initScale")
            .and_then(|v| v.floats::<3>())
            .map_or(Vec3::ONE, Vec3::from);
        if init.length() <= 0.0 {
            continue;
        }
        let (scale, _, _) = scene.world_of(*node).to_scale_rotation_translation();
        let ratio = scale.length() / init.length();
        for bone in moving {
            scene.nodes[bone].local.pos *= ratio;
        }
    }
}

/// `SelectionData.Fixed`: a bone that follows the animation.
const FIXED: i64 = 2;

fn list<'a>(o: &'a UObject, name: &str) -> &'a [UValue] {
    o.get(name).and_then(UValue::as_array).map_or(&[], |a| a)
}

/// The bones the physics moves: everything below the roots. The saved
/// selection is by the bones' order, which is only certain for a single
/// chain; branching chains count while no bone but the roots is fixed.
fn moving_bones(scene: &Scene, roots: &[usize], fixed: &[bool]) -> Option<Vec<usize>> {
    let below: Vec<usize> = roots
        .iter()
        .flat_map(|&r| scene.subtree(r).into_iter().filter(move |&n| n != r))
        .collect();
    if fixed.iter().filter(|f| **f).count() <= roots.len() {
        return Some(below);
    }
    let single = roots.len() == 1
        && below.len() + 1 == fixed.len()
        && below
            .iter()
            .zip(roots.iter().chain(&below))
            .all(|(&n, &before)| scene.nodes[n].parent == Some(before));
    single.then(|| {
        below
            .into_iter()
            .zip(&fixed[1..])
            .filter(|(_, f)| !**f)
            .map(|(n, _)| n)
            .collect()
    })
}

/// The bone chains of a character that come to rest by these rules. They hang
/// from the pose, so they are settled after it is set, not when the character
/// is built: `read` before `settle_lengths`, then `release`, the pose and
/// `settle` each time the pose changes.
pub struct Strands {
    chains: Vec<Chain>,
    colliders: Vec<Collider>,
}

struct Chain {
    rules: Rules,
    /// The component's own node, whose scale counts.
    node: usize,
    init_scale: f32,
    bones: Vec<usize>,
    prefab: Vec<Trs>,
}

impl Strands {
    /// `body` is the skeleton, whose colliders the game hands to every chain
    /// (`Human.LoadCharaFbxData.MagicaBoneClothSetting`).
    pub fn new(scene: &Scene, body: &Instance, male: bool) -> Self {
        Strands {
            chains: Vec::new(),
            colliders: Collider::read_all(scene, body, male),
        }
    }

    /// Adds the chains of `inst` whose rules are all ported. `skeleton` is
    /// given for clothes: their chains move the body's bones of the same
    /// name, not the prefab's own.
    pub fn read(&mut self, scene: &Scene, assets: &Assets, inst: &Instance, skeleton: Option<&HashMap<String, usize>>) {
        for (node, script) in &inst.scripts {
            let chain = || {
                let obj = script.read().ok()?;
                let data = assets.deref(&script.file, obj.get("clothData")?.as_pptr()?)?;
                let data = data.read().ok()?;
                let bones = obj
                    .get("useTransformList")?
                    .as_array()?
                    .iter()
                    .map(|v| {
                        let key = assets.deref(&script.file, v.as_pptr()?)?.key();
                        let own = *inst.transform_nodes.get(&key)?;
                        let shared = skeleton.and_then(|s| s.get(&scene.nodes[own].name));
                        Some(*shared.unwrap_or(&own))
                    })
                    .collect::<Option<Vec<_>>>()?;
                let init_scale = Vec3::from(data.get("initScale")?.floats::<3>()?).length();
                Some(Chain {
                    rules: Rules::read(&obj, &data, bones.len()).filter(|_| init_scale > 0.0)?,
                    node: *node,
                    init_scale,
                    prefab: bones.iter().map(|&b| scene.nodes[b].local).collect(),
                    bones,
                })
            };
            self.chains.extend(chain());
        }
    }

    /// Puts the bones back where the prefab has them, for the pose to move.
    pub fn release(&self, scene: &mut Scene) {
        for c in &self.chains {
            for (&bone, &local) in c.bones.iter().zip(&c.prefab) {
                scene.nodes[bone].local = local;
            }
        }
    }

    /// Puts every chain where it comes to rest in the pose the scene is in.
    pub fn settle(&self, scene: &mut Scene) {
        for c in &self.chains {
            let scale = scene.world_of(c.node).to_scale_rotation_translation().0;
            c.rules
                .settle(scene, &c.bones, scale.length() / c.init_scale, &self.colliders);
        }
    }
}

/// `SelectionData.Move`: a bone the physics moves.
const MOVE: i64 = 1;
/// A value that changes from the root to the tip (`BezierParam`, as
/// `CurveParam.Setup` takes it over).
#[derive(Clone, Copy, Default)]
struct Curve {
    start: f32,
    end: f32,
    middle: f32,
}

impl Curve {
    fn flat(v: f32) -> Self {
        Curve {
            start: v,
            end: v,
            middle: v,
        }
    }

    fn read(params: &UValue, name: &str) -> Option<Self> {
        let v = params.get(name)?.as_object()?;
        let start = v.f32("startValue")?;
        if v.i64("useEndValue") != Some(1) {
            return Some(Curve::flat(start));
        }
        let end = v.f32("endValue")?;
        let bend = if v.i64("useCurveValue") == Some(1) {
            v.f32("curveValue")?
        } else {
            0.0
        };
        Some(Curve {
            start,
            end,
            middle: end + (start - end) * (bend * 0.5 + 0.5).clamp(0.0, 1.0),
        })
    }

    /// `CurveParam.Evaluate`; without a bend the middle value makes it a
    /// straight line.
    fn at(&self, depth: f32) -> f32 {
        let t = depth.clamp(0.0, 1.0);
        let s = 1.0 - t;
        s * s * self.start + 2.0 * s * t * self.middle + t * t * self.end
    }
}

/// A length between two bones, `RestoreDistanceData` or `ClampDistanceData`.
struct Length {
    bone: usize,
    target: usize,
    length: f32,
}

/// A bone's place on its parent: `CompositeRotationConstraint.RotationData`
/// and `LineWorker.LineRotationData`.
struct Joint {
    bone: usize,
    parent: usize,
    dir: Vec3,
    rot: Quat,
}

/// What a `MagicaBoneCloth` and its `ClothData` say about a chain.
struct Rules {
    moves: Vec<bool>,
    depth: Vec<f32>,
    radius: Curve,
    mass: Curve,
    gravity: Curve,
    /// As saved; with the usual negative strength it points up.
    gravity_dir: Vec3,
    drag: Curve,
    top_speed: Curve,
    animated_lengths: bool,
    /// Least and greatest ratio, and how much counts as movement.
    clamp_distance: Option<[f32; 3]>,
    root_lengths: Vec<Length>,
    stiffness: Curve,
    distance_influence: f32,
    lengths: Vec<Length>,
    /// Strength, and how much counts as movement.
    restore_rotation: Option<(Curve, f32)>,
    /// In degrees.
    clamp_rotation: Option<Curve>,
    joints: Vec<Joint>,
    collides: bool,
    friction: f32,
    static_friction: f32,
    line: Vec<Joint>,
    average: bool,
    turn_fixed: bool,
}

impl Rules {
    /// `None` for a chain with a rule that is not ported.
    fn read(obj: &UObject, data: &UObject, bones: usize) -> Option<Self> {
        let p = obj.get("clothParams")?;
        let on = |name: &str| p.get(name).and_then(UValue::as_i64) == Some(1);
        let f = |name: &str| p.get(name).and_then(UValue::as_f32);
        let curve = |name: &str| Curve::read(p, name);
        const OTHER_RULES: [&str; 13] = [
            "bendDistanceDataList",
            "nearDistanceDataList",
            "clampDistance2DataList",
            "restoreRotationDataList",
            "clampRotationDataList",
            "twistDataList",
            "adjustRotationDataList",
            "triangleBendDataList",
            "volumeDataList",
            "triangleRotationDataList",
            "edgeCollisionDataList",
            "penetrationDataList",
            "baseSkinningDataList",
        ];
        if on("useSpring")
            || on("useClampPositionLength")
            || p.get("algorithm")?.as_i64() != Some(1)
            || obj.f32("userBlendWeight") != Some(1.0)
            || OTHER_RULES.iter().any(|name| !list(data, name).is_empty())
        {
            return None;
        }
        let order = list(data, "useVertexList");
        let selection = list(data, "selectionData");
        let depth: Vec<f32> = list(data, "vertexDepthList")
            .iter()
            .filter_map(UValue::as_f32)
            .collect();
        if [order.len(), selection.len(), depth.len()] != [bones; 3]
            || order.iter().enumerate().any(|(i, v)| v.as_i64() != Some(i as i64))
        {
            return None;
        }
        let index = |v: &UValue, name: &str| {
            let i = usize::try_from(v.get(name)?.as_i64()?).ok()?;
            (i < bones).then_some(i)
        };
        let lengths = |name: &str| -> Option<Vec<Length>> {
            list(data, name)
                .iter()
                .map(|v| {
                    Some(Length {
                        bone: index(v, "vertexIndex")?,
                        target: index(v, "targetVertexIndex")?,
                        length: v.get("length")?.as_f32()?,
                    })
                })
                .collect()
        };
        let place = |v: &UValue| -> Option<(Vec3, Quat)> {
            Some((
                Vec3::from(v.get("localPos")?.floats::<3>()?),
                Quat::from_array(v.get("localRot")?.get("value")?.floats::<4>()?),
            ))
        };
        let joints = list(data, "compositeRotationDataList")
            .iter()
            .map(|v| {
                let (dir, rot) = place(v)?;
                Some(Joint {
                    bone: index(v, "vertexIndex")?,
                    parent: index(v, "parentVertexIndex")?,
                    dir,
                    rot,
                })
            })
            .collect::<Option<Vec<_>>>()?;
        // The line data lists a bone's children as a range of the same list,
        // whose start counts from the first bone of the whole component.
        let saved = list(data, "lineRotationDataList");
        let mut line = Vec::new();
        for v in saved {
            let parent = index(v, "vertexIndex")?;
            let first = usize::try_from(v.get("childStartDataIndex")?.as_i64()?).ok()?;
            let count = usize::try_from(v.get("childCount")?.as_i64()?).ok()?;
            for child in saved.get(first..first + count)? {
                let (dir, rot) = place(child)?;
                line.push(Joint {
                    bone: index(child, "vertexIndex")?,
                    parent,
                    dir,
                    rot,
                });
            }
        }
        let clamp_distance = if on("useClampDistanceRatio") {
            Some([
                f("clampDistanceMinRatio")?,
                f("clampDistanceMaxRatio")?,
                f("clampDistanceVelocityInfluence")?,
            ])
        } else {
            None
        };
        // `ClothParams.GetRestoreRotationPower` and its neighbours: the
        // second set of values belongs to algorithm 1.
        let restore_rotation = if on("useRestoreRotation") {
            Some((curve("restoreRotation2")?, f("restoreRotationVelocityInfluence2")?))
        } else {
            None
        };
        let clamp_rotation = if on("useClampRotation") {
            Some(curve("clampRotationAngle2")?)
        } else {
            None
        };
        Some(Rules {
            moves: selection.iter().map(|v| v.as_i64() == Some(MOVE)).collect(),
            depth,
            radius: curve("radius")?,
            mass: curve("mass")?,
            gravity: if on("useGravity") {
                curve("gravity")?
            } else {
                Curve::default()
            },
            gravity_dir: Vec3::from(p.get("gravityDirection")?.floats::<3>()?).normalize_or_zero(),
            drag: if on("useDrag") {
                curve("drag")?
            } else {
                Curve::default()
            },
            // `ClothParams.GetMaxVelocity`: 1000 when off.
            top_speed: if on("useMaxVelocity") {
                curve("maxVelocity")?
            } else {
                Curve::flat(1000.0)
            },
            animated_lengths: obj.i64("useAnimatedDistance") == Some(1),
            clamp_distance,
            root_lengths: lengths("rootDistanceDataList")?,
            stiffness: curve("structDistanceStiffness")?,
            distance_influence: f("restoreDistanceVelocityInfluence")?,
            lengths: lengths("structDistanceDataList")?,
            restore_rotation,
            clamp_rotation,
            joints,
            collides: on("useCollision"),
            friction: f("friction")?,
            static_friction: f("staticFriction")?,
            line,
            average: on("useLineAvarageRotation"),
            turn_fixed: !on("useFixedNonRotation"),
        })
    }

    /// Solves the chain from the pose its bones are in and moves them.
    fn settle(&self, scene: &mut Scene, bones: &[usize], ratio: f32, colliders: &[Collider]) {
        // Distances from the first bone, to keep the digits.
        let Some(&first) = bones.first() else { return };
        let origin = scene.world_of(first).w_axis.truncate();
        let base: Vec<Place> = bones
            .iter()
            .map(|&b| Place {
                pos: scene.world_of(b).w_axis.truncate() - origin,
                rot: rotation_of(scene, Some(b)),
            })
            .collect();
        let shapes: Vec<Shape> = if self.collides {
            colliders.iter().map(|c| c.posed(scene, origin)).collect()
        } else {
            Vec::new()
        };
        let rest = self.turned(&base, &self.rest(&base, ratio, &shapes));
        // A bone's place counts from its parent's new one, so parents first.
        let mut order: Vec<usize> = (0..bones.len()).collect();
        order.sort_by_key(|&i| depth_of(scene, bones[i]));
        for i in order {
            let parent = scene.nodes[bones[i]].parent;
            let above = parent.map_or(glam::Mat4::IDENTITY, |p| scene.world_of(p));
            let turn = rotation_of(scene, parent).inverse();
            let local: &mut Trs = &mut scene.nodes[bones[i]].local;
            local.pos = above.inverse().transform_point3(rest[i].pos + origin);
            local.rot = (turn * rest[i].rot).normalize();
        }
    }

    /// Where the bones stop, by running the game's step.
    fn rest(&self, base: &[Place], ratio: f32, shapes: &[Shape]) -> Vec<Vec3> {
        let n = base.len();
        let mut now: Vec<Vec3> = base.iter().map(|b| b.pos).collect();
        let mut speed = vec![Vec3::ZERO; n];
        let mut friction = vec![0.0f32; n];
        let mut grip = vec![0.0f32; n];
        let mass: Vec<f32> = self.depth.iter().map(|&d| self.mass.at(d)).collect();
        for _ in 0..MOST_STEPS {
            let mut next = now.clone();
            // Where a bone counts as coming from: the constraints move it
            // along by the part of a correction that gives no speed.
            let mut from = now.clone();
            let mut normal = vec![Vec3::ZERO; n];
            for i in 0..n {
                if !self.moves[i] {
                    continue;
                }
                let d = self.depth[i];
                let pull = self.gravity_dir * self.gravity.at(d) * ratio;
                next[i] += (speed[i] * (1.0 - self.drag.at(d)) + pull * DT) * DT;
                friction[i] *= 0.6;
                let radius = self.radius.at(d) * ratio;
                let mut nearest = 100.0;
                for shape in shapes {
                    let (away, distance) = shape.push(&mut next[i], radius);
                    if distance < nearest && distance <= FRICTION_RANGE {
                        nearest = distance;
                        normal[i] = away;
                    }
                }
                if normal[i] != Vec3::ZERO {
                    friction[i] = friction[i].max(1.0 - (nearest / FRICTION_RANGE).clamp(0.0, 1.0));
                }
            }
            self.keep_root_distance(base, ratio, &friction, &mut next, &mut from);
            self.keep_lengths(base, ratio, &mass, &friction, &mut next, &mut from);
            self.keep_directions(base, &friction, &mut next, &mut from);
            let mut moved = 0.0f32;
            for i in 0..n {
                if !self.moves[i] {
                    continue;
                }
                speed[i] = self.fix(
                    Touch {
                        normal: normal[i],
                        friction: friction[i],
                        grip: &mut grip[i],
                    },
                    now[i],
                    &mut next[i],
                    from[i],
                    ratio,
                );
                speed[i] = clamp_length(speed[i], 0.0, self.top_speed.at(self.depth[i]) * ratio);
                moved = moved.max(next[i].distance(now[i]));
            }
            now = next;
            if moved < STILL {
                break;
            }
        }
        now
    }

    fn length(&self, l: &Length, base: &[Place], ratio: f32) -> f32 {
        let saved = if self.animated_lengths {
            base[l.bone].pos.distance(base[l.target].pos)
        } else {
            l.length
        };
        saved * ratio
    }

    /// `ClampDistanceConstraint.ClampDistanceJob`.
    fn keep_root_distance(&self, base: &[Place], ratio: f32, friction: &[f32], next: &mut [Vec3], from: &mut [Vec3]) {
        let Some([least, most, influence]) = self.clamp_distance else {
            return;
        };
        for l in self.root_lengths.iter().filter(|l| self.moves[l.bone]) {
            let length = self.length(l, base, ratio);
            let root = next[l.target];
            let held = root + clamp_length(next[l.bone] - root, length * least, length * most);
            let step = (held - next[l.bone]) * loose(friction[l.bone]);
            next[l.bone] += step;
            from[l.bone] += step * (1.0 - influence);
        }
    }

    /// `RestoreDistanceConstraint.DistanceJob`: every bone moves by the mean
    /// of what its neighbours ask, all from the same positions.
    fn keep_lengths(
        &self,
        base: &[Place],
        ratio: f32,
        mass: &[f32],
        friction: &[f32],
        next: &mut [Vec3],
        from: &mut [Vec3],
    ) {
        let at = next.to_vec();
        let weight = |i: usize| mass[i] + friction[i] * 5.0;
        let mut sum = vec![(Vec3::ZERO, 0.0f32); next.len()];
        for l in self.lengths.iter().filter(|l| self.moves[l.bone]) {
            let to = at[l.target] - at[l.bone];
            let distance = to.length();
            let (total, count) = &mut sum[l.bone];
            *count += 1.0;
            if distance < 1e-5 {
                continue;
            }
            let share = weight(l.target) / (weight(l.target) + weight(l.bone));
            let power = self.stiffness.at(self.depth[l.bone]).clamp(0.0, 1.0);
            *total += to * (share * power * (distance - self.length(l, base, ratio)) / distance);
        }
        for (i, (total, count)) in sum.into_iter().enumerate() {
            if count > 0.0 {
                let step = total / count;
                next[i] += step;
                from[i] += step * (1.0 - self.distance_influence);
            }
        }
    }

    /// `CompositeRotationConstraint.RotationRootLineJob`: twice from root to
    /// tip, first towards the prefab's direction, then within the angle.
    fn keep_directions(&self, base: &[Place], friction: &[f32], next: &mut [Vec3], from: &mut [Vec3]) {
        /// Of a clamped turn this much gives no speed.
        const CLAMP_STILL: f32 = 0.8;
        /// A clamp moves a bone at most 2 m/s.
        const CLAMP_STEP: f32 = 2.0 * DT;
        if self.restore_rotation.is_none() && self.clamp_rotation.is_none() {
            return;
        }
        let lengths: Vec<f32> = self
            .joints
            .iter()
            .map(|j| next[j.bone].distance(next[j.parent]))
            .collect();
        let mut turned: Vec<Quat> = base.iter().map(|b| b.rot).collect();
        for _ in 0..2 {
            for (joint, length) in self.joints.iter().zip(&lengths) {
                let (c, p) = (joint.bone, joint.parent);
                let depth = self.depth[c];
                let gravity = self.gravity.at(depth).abs();
                let up = if gravity > 1e-6 { self.gravity_dir } else { Vec3::ZERO };
                let mut shift = |next: &mut [Vec3], parent: Vec3, child: Vec3, most: f32, still: f32| {
                    for (i, step) in [(p, parent), (c, child)] {
                        if self.moves[i] {
                            let step = clamp_length(step, 0.0, most) * loose(friction[i]);
                            next[i] += step;
                            from[i] += step * still;
                        }
                    }
                };
                if let Some((power, influence)) = &self.restore_rotation {
                    let v = next[c] - next[p];
                    let aim = base[p].rot * joint.dir;
                    let swing = from_to(v, aim, power.at(depth)) * v - v;
                    let near = pivot(aim, up, gravity);
                    shift(next, -swing * near, swing * (1.0 - near), f32::MAX, 1.0 - influence);
                }
                let Some(angle) = &self.clamp_rotation else {
                    continue;
                };
                let above = if self.moves[p] { turned[p] } else { base[p].rot };
                let aim = above * joint.dir;
                let far = next[c] - next[p];
                let v = clamp_length(far, 0.0, length * 1.2);
                let swing = clamp_angle(v, aim, angle.at(depth).to_radians()) - v;
                let near = pivot(aim, up, gravity);
                let child = v - far + swing * (1.0 - near);
                shift(next, -swing * near, child, CLAMP_STEP, CLAMP_STILL);
                turned[c] = from_to(aim, next[c] - next[p], 1.0) * (above * joint.rot);
            }
        }
    }

    /// `PhysicsManagerCompute.FixPositionJob` up to the top speed: the speed
    /// a bone keeps. Close to a collider a slow bone stops sliding.
    fn fix(&self, touch: Touch, old: Vec3, next: &mut Vec3, mut from: Vec3, ratio: f32) -> Vec3 {
        let Touch { normal, friction, grip } = touch;
        let touches = normal.length_squared() > 1e-6;
        if touches && friction > 0.0 {
            let step = *next - old;
            let slide = step - normal * step.dot(normal);
            let speed = slide.length() / DT;
            let limit = self.static_friction * ratio;
            *grip = if limit > speed {
                *grip + 0.02
            } else {
                *grip - ((speed - limit) / 0.2).max(0.05)
            }
            .clamp(0.0, 1.0);
            *next -= slide * *grip;
            from -= slide * *grip;
        } else {
            *grip = (*grip - 0.05).clamp(0.0, 1.0);
        }
        let mut speed = (*next - from) / DT;
        if touches && friction > 1e-6 && speed.length_squared() >= 1e-6 {
            let along = speed.normalize().dot(normal) * 0.5 + 0.5;
            speed -= speed * ((self.friction * friction * 1.5).clamp(0.0, 1.0) * (1.0 - along * along));
        }
        speed
    }

    /// `LineWorker.LineRotationJob`: each bone's turn follows its child, and
    /// with `useLineAvarageRotation` a bone turns only half the way itself.
    fn turned(&self, base: &[Place], pos: &[Vec3]) -> Vec<Place> {
        let mut out: Vec<Place> = base
            .iter()
            .zip(pos)
            .map(|(b, &pos)| Place { pos, rot: b.rot })
            .collect();
        for joints in self.line.chunk_by(|a, b| a.parent == b.parent) {
            let p = joints[0].parent;
            let rot = out[p].rot;
            let (mut was, mut is) = (Vec3::ZERO, Vec3::ZERO);
            for j in joints {
                let v = (rot * j.dir).normalize_or_zero();
                let c = (pos[j.bone] - pos[p]).normalize_or_zero();
                was += v;
                is += c;
                out[j.bone].rot = (from_to(v, c, 1.0) * (rot * j.rot)).normalize();
            }
            if self.moves[p] || self.turn_fixed {
                let share = if self.average { 0.5 } else { 1.0 };
                let turn = Quat::IDENTITY.slerp(from_to(was, is, 1.0), share);
                out[p].rot = (turn * rot).normalize();
            }
        }
        out
    }
}

/// A bone near a collider: the way out, how close it is and how firmly it
/// holds on.
struct Touch<'a> {
    normal: Vec3,
    friction: f32,
    grip: &'a mut f32,
}

/// Where a bone is, in the world's directions.
#[derive(Clone, Copy)]
struct Place {
    pos: Vec3,
    rot: Quat,
}

/// `Transform.rotation`: the turns of the bone and all above it.
fn rotation_of(scene: &Scene, mut node: Option<usize>) -> Quat {
    let mut rot = Quat::IDENTITY;
    while let Some(i) = node {
        rot = scene.nodes[i].local.rot * rot;
        node = scene.nodes[i].parent;
    }
    rot.normalize()
}

fn depth_of(scene: &Scene, node: usize) -> usize {
    std::iter::successors(Some(node), |&n| scene.nodes[n].parent).count()
}

/// How much of a correction friction leaves.
fn loose(friction: f32) -> f32 {
    (1.0 - friction * 0.5).clamp(0.0, 1.0)
}

/// `MathUtility.ClampVector`.
fn clamp_length(v: Vec3, least: f32, most: f32) -> Vec3 {
    let length = v.length();
    if length <= 1e-6 {
        v
    } else if length > most {
        v * (most / length)
    } else if least > length {
        v * (least / length)
    } else {
        v
    }
}

/// `MathUtility.FromToRotation`: the turn from one direction to the other,
/// `share` of the way. Nothing below 0.08 degrees.
fn from_to(from: Vec3, to: Vec3, share: f32) -> Quat {
    let (a, b) = (from.normalize_or_zero(), to.normalize_or_zero());
    let cos = a.dot(b).clamp(-1.0, 1.0);
    let mut angle = cos.acos();
    let mut axis = a.cross(b);
    if (1.0 + cos).abs() < 1e-6 {
        angle = std::f32::consts::PI;
        axis = if a.x > a.y && a.x > a.z {
            a.cross(Vec3::Y)
        } else {
            a.cross(Vec3::X)
        };
    } else if (1.0 - cos).abs() < 1e-6 {
        return Quat::IDENTITY;
    }
    Quat::from_axis_angle(axis.normalize(), angle * share)
}

/// `MathUtility.ClampAngle`: turns `v` until it is `most` from `aim`.
fn clamp_angle(v: Vec3, aim: Vec3, most: f32) -> Vec3 {
    let cos = v.normalize_or_zero().dot(aim.normalize_or_zero()).clamp(-1.0, 1.0);
    let angle = cos.acos();
    if most >= angle {
        return v;
    }
    from_to(v, aim, (angle - most) / angle) * v
}

/// `RotationRootLineJob.GetRotRatio`: the point of a bone it turns about,
/// from its parent end.
fn pivot(aim: Vec3, up: Vec3, gravity: f32) -> f32 {
    let along = aim.normalize_or_zero().dot(up) * 0.5 + 0.5;
    let strength = (gravity / 9.8).clamp(0.0, 1.0);
    0.25 + 0.2 * along.powf(4.0 - 3.0 * strength)
}

/// A `MagicaSphereCollider` or `MagicaCapsuleCollider`.
struct Collider {
    node: usize,
    center: Vec3,
    /// A capsule's axis; zero for a sphere.
    axis: Vec3,
    length: f32,
    radii: [f32; 2],
}

/// A collider in the world: its two ends, the same point for a sphere.
struct Shape {
    ends: [Vec3; 2],
    radii: [f32; 2],
}

impl Collider {
    /// Those of the skeleton. `HumanBody.SetBodyBone` turns the ones on the
    /// breasts off for a male.
    fn read_all(scene: &Scene, body: &Instance, male: bool) -> Vec<Self> {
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

    fn posed(&self, scene: &Scene, origin: Vec3) -> Shape {
        let world = scene.world_of(self.node);
        let scale = world.to_scale_rotation_translation().0.abs();
        let center = world.transform_point3(self.center) - origin;
        let sphere = self.axis == Vec3::ZERO;
        let size = if sphere { scale.x } else { scale.dot(self.axis) };
        let reach = rotation_of(scene, Some(self.node)) * self.axis * self.length * size;
        Shape {
            ends: [center - reach, center + reach],
            radii: self.radii.map(|r| r * size),
        }
    }
}

impl Shape {
    /// Moves `pos` out of the shape. Gives the way out and the distance to
    /// the surface, `CollisionJob.SphereColliderDetection` and
    /// `CapsuleColliderDetection`.
    fn push(&self, pos: &mut Vec3, radius: f32) -> (Vec3, f32) {
        let [a, b] = self.ends;
        let line = b - a;
        let along = if line == Vec3::ZERO {
            0.0
        } else {
            ((*pos - a).dot(line) / line.length_squared()).clamp(0.0, 1.0)
        };
        let center = a + line * along;
        let reach = self.radii[0] + (self.radii[1] - self.radii[0]) * along + radius;
        let away = (*pos - center).normalize_or_zero();
        let distance = (*pos - center).dot(away) - reach;
        if distance < 0.0 {
            *pos -= away * distance;
        }
        (away, distance)
    }
}
#[cfg(test)]
mod tests {
    use super::*;

    fn chain(scene: &mut Scene, bones: usize) -> Vec<usize> {
        let mut out: Vec<usize> = Vec::new();
        for i in 0..bones {
            let parent = out.last().copied();
            out.push(scene.add_node(&format!("bone{i}"), parent, Trs::default()));
        }
        out
    }

    #[test]
    fn a_strand_moves_below_its_root() {
        let mut scene = Scene::default();
        let bones = chain(&mut scene, 4);
        let fixed = [true, false, false, false];
        assert_eq!(moving_bones(&scene, &bones[..1], &fixed), Some(bones[1..].to_vec()));
    }

    #[test]
    fn a_single_chain_keeps_its_fixed_bones() {
        let mut scene = Scene::default();
        let bones = chain(&mut scene, 4);
        let fixed = [true, true, false, false];
        assert_eq!(moving_bones(&scene, &bones[..1], &fixed), Some(bones[2..].to_vec()));
    }

    #[test]
    fn a_branching_chain_with_more_fixed_bones_is_left_alone() {
        let mut scene = Scene::default();
        let bones = chain(&mut scene, 3);
        scene.add_node("side", Some(bones[0]), Trs::default());
        let fixed = [true, true, false, false];
        assert_eq!(moving_bones(&scene, &bones[..1], &fixed), None);
    }

    /// A strand straight down from a fixed root, with the values AiComi's
    /// hair has.
    fn hair(bones: usize) -> Rules {
        let line = |start, end| Curve {
            start,
            end,
            middle: (start + end) / 2.0,
        };
        let joints = || -> Vec<Joint> {
            (1..bones)
                .map(|bone| Joint {
                    bone,
                    parent: bone - 1,
                    dir: -Vec3::Y,
                    rot: Quat::IDENTITY,
                })
                .collect()
        };
        let length = |bone, target| Length {
            bone,
            target,
            length: 0.05 * usize::abs_diff(bone, target) as f32,
        };
        Rules {
            moves: (0..bones).map(|i| i > 0).collect(),
            depth: (0..bones).map(|i| i as f32 / (bones - 1) as f32).collect(),
            radius: Curve::flat(0.001),
            mass: line(5.0, 1.0),
            gravity: Curve::flat(-1.0),
            gravity_dir: Vec3::Y,
            drag: line(0.1, 0.01),
            top_speed: Curve::flat(3.0),
            animated_lengths: true,
            clamp_distance: Some([0.9, 1.1, 0.2]),
            root_lengths: (1..bones).map(|i| length(i, 0)).collect(),
            stiffness: Curve::flat(1.0),
            distance_influence: 1.0,
            lengths: (1..bones).flat_map(|i| [length(i - 1, i), length(i, i - 1)]).collect(),
            restore_rotation: Some((line(0.1, 0.004), 0.2)),
            clamp_rotation: Some(line(0.0, 15.0)),
            joints: joints(),
            collides: true,
            friction: 0.03,
            static_friction: 0.01,
            line: joints(),
            average: true,
            turn_fixed: true,
        }
    }

    /// The strand on a head tilted sideways by `tilt` degrees.
    fn strand(tilt: f32, bones: usize) -> (Scene, Vec<usize>) {
        let mut scene = Scene::default();
        let nodes = chain(&mut scene, bones);
        scene.nodes[nodes[0]].local.rot = Quat::from_rotation_z(tilt.to_radians());
        for &n in &nodes[1..] {
            scene.nodes[n].local.pos = Vec3::new(0.0, -0.05, 0.0);
        }
        (scene, nodes)
    }

    fn at(scene: &Scene, node: usize) -> Vec3 {
        scene.world_of(node).w_axis.truncate()
    }

    #[test]
    fn a_hanging_strand_only_changes_its_length() {
        let (mut scene, nodes) = strand(0.0, 3);
        hair(3).settle(&mut scene, &nodes, 0.89, &[]);
        let tip = at(&scene, nodes[2]);
        assert!(tip.x.abs() < 1e-5 && tip.z.abs() < 1e-5, "{tip}");
        assert!((tip.y + 0.089).abs() < 5e-4, "{tip}");
    }

    #[test]
    fn a_tilted_strand_swings_towards_the_ground() {
        let (mut scene, nodes) = strand(5.0, 3);
        let before = at(&scene, nodes[2]);
        hair(3).settle(&mut scene, &nodes, 1.0, &[]);
        let after = at(&scene, nodes[2]);
        assert!(after.x > 0.0 && after.x < before.x - 1e-3, "{before} {after}");
    }

    #[test]
    fn without_gravity_a_strand_keeps_its_pose() {
        let (mut scene, nodes) = strand(5.0, 3);
        let before = at(&scene, nodes[2]);
        let mut rules = hair(3);
        rules.gravity = Curve::default();
        rules.settle(&mut scene, &nodes, 1.0, &[]);
        assert!(at(&scene, nodes[2]).distance(before) < 1e-5);
    }

    #[test]
    fn a_strand_swings_no_further_than_its_angle() {
        let (mut scene, nodes) = strand(60.0, 2);
        let mut rules = hair(2);
        rules.restore_rotation = None;
        rules.settle(&mut scene, &nodes, 1.0, &[]);
        let v = at(&scene, nodes[1]);
        let angle = (-Vec3::Y).angle_between(v).to_degrees();
        assert!((angle - 45.0).abs() < 1.0, "{angle}");
    }

    #[test]
    fn the_root_turns_half_as_far_as_its_strand() {
        let rules = hair(2);
        let base = [Vec3::ZERO, Vec3::new(0.0, -0.05, 0.0)].map(|pos| Place {
            pos,
            rot: Quat::IDENTITY,
        });
        let swing = Quat::from_rotation_z(0.2);
        let out = rules.turned(&base, &[Vec3::ZERO, swing * base[1].pos]);
        assert!(out[0].rot.angle_between(Quat::from_rotation_z(0.1)) < 1e-3);
        assert!(out[1].rot.angle_between(swing) < 1e-3);
    }

    #[test]
    fn a_collider_pushes_a_strand_out() {
        let (mut scene, nodes) = strand(0.0, 2);
        let node = scene.add_node("cf_hit_head", None, Trs::default());
        let mut ball = Collider {
            node,
            center: Vec3::new(0.0, -0.05, -0.02),
            axis: Vec3::ZERO,
            length: 0.0,
            radii: [0.025; 2],
        };
        let mut rules = hair(2);
        hair(2).settle(&mut scene, &nodes, 1.0, std::slice::from_ref(&ball));
        assert!(at(&scene, nodes[1]).z > 1e-3);
        // A capsule reaches as far along its axis.
        ball.axis = Vec3::X;
        ball.length = 0.1;
        let shape = ball.posed(&scene, Vec3::ZERO);
        let mut p = Vec3::new(0.08, -0.05, 0.0);
        let (away, distance) = shape.push(&mut p, 0.001);
        assert!((away - Vec3::Z).length() < 1e-5 && (distance + 0.006).abs() < 1e-6);
        assert!((p.z - 0.006).abs() < 1e-6);
        // Only a chain with collisions on looks at them.
        rules.collides = false;
        let (mut scene, nodes) = strand(0.0, 2);
        ball.node = scene.add_node("cf_hit_head", None, Trs::default());
        rules.settle(&mut scene, &nodes, 1.0, &[ball]);
        assert!(at(&scene, nodes[1]).z.abs() < 1e-5);
    }

    #[test]
    fn a_curve_bends_towards_its_end() {
        let c = Curve {
            start: 20.0,
            end: 68.0,
            middle: 36.0,
        };
        assert_eq!([c.at(0.0), c.at(0.5), c.at(1.0)], [20.0, 40.0, 68.0]);
    }
}
