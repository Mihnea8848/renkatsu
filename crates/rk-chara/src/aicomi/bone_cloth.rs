// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's cloth physics on a strand of bones.
//!
//! Hair and skirts hang on MagicaCloth 1 bone chains (`MagicaBoneCloth`).
//! `Strands` runs the game's own step on each chain: from the pose until
//! nothing moves any more while the scene stands still, and frame by frame
//! (`super::follow`) while it plays. One step is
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
//! `super::bone_spring` has the springs, `super::woven` the triangles and
//! `super::limits` the penetration and position limits. Twist, volume, the
//! second and third distance rule and the older rotation rules are not
//! ported. A chain that uses one only gets its length
//! (`settle_lengths`).

use super::bone_spring::{Chest, Part, Spring};
use super::colliders::{Collider, Pass, Shape};
use super::follow::{Follow, Frame, Motion};
use super::limits::{Outside, Within};
use super::woven::Woven;
use crate::clothes_state::{States, ON};
use crate::physics::Belongs;
use crate::scene::{Instance, Part as Piece, Scene, Trs};
use glam::{Quat, Vec3};
use rk_unityfs::{UObject, UValue};
use rk_vfs::Assets;
use std::collections::HashMap;

/// `UpdateTimeManager.updatePerSecond`: 90 unless a scene says otherwise,
/// and none does. The powers below are per 1/90 s, so they apply as saved.
pub(super) const DT: f32 = 1.0 / 90.0;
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

/// The bone chains and springs of a character. They hang from the pose, so
/// they are settled after it is set, not when the character is built: `read`
/// before `settle_lengths`, then `release`, the pose and `settle` each time
/// the pose changes. While a scene plays, `begin` before a frame's pose and
/// `run` after it.
pub struct Strands {
    chains: Vec<Chain>,
    springs: Vec<Spring>,
    colliders: Vec<Collider>,
    /// `NoShake` of the garment in each slot: 1 holds the breasts still and
    /// 2 the hips, while it is fully on.
    holds: Vec<(usize, i32)>,
    skirts_lent: bool,
}

struct Chain {
    rules: Rules,
    belongs: Belongs,
    /// One of the skirt strips every garment shares.
    skirt: bool,
    follow: Follow,
    bones: Vec<usize>,
    prefab: Vec<Trs>,
    /// Where they came to rest last.
    settled: Vec<Trs>,
    /// How they hang.
    shown: Vec<Trs>,
    motion: Option<Motion>,
}

impl Strands {
    /// `body` is the skeleton, whose colliders the game hands to every chain
    /// (`Human.LoadCharaFbxData.MagicaBoneClothSetting`). Its springs start
    /// from the sliders' shape, so those must be applied.
    pub fn new(scene: &Scene, assets: &Assets, body: &Instance, male: bool, chest: &Chest) -> Self {
        let springs = body.scripts.iter().filter_map(|(node, script)| {
            let obj = script.read().ok()?;
            let data = assets.deref(&script.file, obj.get("clothData")?.as_pptr()?)?;
            let target = |v: &UValue| {
                let key = assets.deref(&script.file, v.as_pptr()?)?.key();
                body.transform_nodes.get(&key).copied()
            };
            let mut spring = Spring::read(scene, &scene.nodes[*node].name, &obj, &data.read().ok()?, target)?;
            spring.tune(chest);
            Some(spring)
        });
        Strands {
            chains: Vec::new(),
            springs: springs.collect(),
            colliders: Collider::read_all(scene, body, male),
            holds: Vec::new(),
            skirts_lent: false,
        }
    }

    /// Adds the chains of `inst` whose rules are all ported. `skeleton` is
    /// given for clothes: their chains move the body's bones of the same
    /// name, not the prefab's own, and start from where the garment has them
    /// (`PhysicsManagerBoneData.AddRestoreBone`).
    pub fn read(
        &mut self,
        scene: &mut Scene,
        assets: &Assets,
        inst: &Instance,
        belongs: Belongs,
        skeleton: Option<&HashMap<String, usize>>,
    ) {
        for (node, script) in &inst.scripts {
            let chain = || {
                let obj = script.read().ok()?;
                let data = assets.deref(&script.file, obj.get("clothData")?.as_pptr()?)?;
                let data = data.read().ok()?;
                let own = |v: &UValue| {
                    let key = assets.deref(&script.file, v.as_pptr()?)?.key();
                    inst.transform_nodes.get(&key).copied()
                };
                let [all, places, turns] = ["List", "PositionList", "RotationList"]
                    .map(|l| obj.get(&format!("useTransform{l}")).and_then(UValue::as_array));
                let (all, places, turns) = (all?, places?, turns?);
                let (bones, prefab): (Vec<_>, Vec<_>) = list(&data, "useVertexList")
                    .iter()
                    .map(|v| {
                        let i = usize::try_from(v.as_i64()?).ok()?;
                        let own = own(all.get(i)?)?;
                        let shared = skeleton.and_then(|s| s.get(&scene.nodes[own].name));
                        let bone = *shared.unwrap_or(&own);
                        let local = Trs {
                            pos: places.get(i)?.floats::<3>()?.into(),
                            rot: Quat::from_array(turns.get(i)?.floats::<4>()?),
                            scale: scene.nodes[bone].local.scale,
                        };
                        Some((bone, local))
                    })
                    .collect::<Option<Vec<_>>>()?
                    .into_iter()
                    .unzip();
                let params = obj.get("clothParams")?;
                let target = params.get("influenceTarget").and_then(own).unwrap_or(*node);
                Some(Chain {
                    skirt: bones.iter().any(|&b| scene.nodes[b].name.starts_with("cf_j_sk_")),
                    rules: Rules::read(&obj, &data, bones.len())?,
                    belongs,
                    follow: Follow::read(params, &data, target)?,
                    prefab,
                    settled: Vec::new(),
                    shown: Vec::new(),
                    bones,
                    motion: None,
                })
            };
            if let Some(chain) = chain() {
                place_all(scene, &chain.bones, &chain.prefab);
                self.chains.push(chain);
            }
        }
    }

    /// The chains that came with these, on the nodes `node` gives for theirs,
    /// and the body's colliders they meet.
    pub(crate) fn carried(self, belongs: &[Belongs], node: &mut dyn FnMut(usize) -> usize) -> Strands {
        let mut chains = self.chains;
        chains.retain(|c| belongs.contains(&c.belongs));
        for c in &mut chains {
            for n in &mut c.bones {
                *n = node(*n);
            }
            c.follow.node = node(c.follow.node);
            c.motion = None;
        }
        let mut colliders = if chains.is_empty() { Vec::new() } else { self.colliders };
        for c in &mut colliders {
            c.node = node(c.node);
        }
        Strands {
            chains,
            springs: Vec::new(),
            colliders,
            holds: self.holds,
            skirts_lent: false,
        }
    }

    /// Takes the pose the bones are in now for the one they are stored in.
    pub(crate) fn stored(&mut self, scene: &Scene) {
        for c in &mut self.chains {
            c.prefab = c.bones.iter().map(|&b| scene.nodes[b].local).collect();
            c.settled.clear();
            c.shown.clear();
        }
    }

    /// Takes in the chains of another.
    pub(crate) fn join(&mut self, other: Strands) {
        self.chains.extend(other.chains);
        self.colliders.extend(other.colliders);
        self.holds.extend(other.holds);
    }

    /// The strips the worn skirts hang on, each from the waist down as far as
    /// a garment reaches, and the node that carries them all. None without a
    /// skirt that moves.
    pub fn skirt(&self, scene: &Scene) -> Option<(usize, Vec<Vec<usize>>)> {
        let moving = self.chains.iter().find(|c| c.skirt)?;
        let mut above = std::iter::successors(Some(moving.bones[0]), |&n| scene.nodes[n].parent);
        let top = above.find(|&n| scene.nodes[n].name == "cf_n_sk_top")?;
        let strips: Vec<Vec<usize>> = (0..8)
            .map(|strip| {
                let joints = (0..).map(|down| scene.find(top, &format!("cf_j_sk_{strip:02}_{down:02}")));
                joints.map_while(|joint| joint).collect()
            })
            .collect();
        let mut worn = vec![false; scene.nodes.len()];
        for r in scene.renderers.iter().filter(|r| matches!(r.part, Piece::Clothes(_))) {
            for vertex in &r.mesh.skin {
                for (&bone, _) in vertex.bones.iter().zip(vertex.weights).filter(|(_, w)| *w > 0.0) {
                    if let Some(&Some(node)) = r.bones.get(bone as usize) {
                        worn[node] = true;
                    }
                }
            }
        }
        let reach = |s: &Vec<usize>| s.iter().rposition(|&n| worn[n]).map_or(0, |last| last + 1);
        let longest = strips.iter().map(reach).max()?;
        let cut = strips.into_iter().map(|s| s[..longest.min(s.len())].to_vec());
        Some((top, cut.collect()))
    }

    /// Leaves the skirts to another physics, which finds them in the pose
    /// the animation gives them, or takes them back from where it left them.
    pub fn lend_skirts(&mut self, lent: bool) {
        if self.skirts_lent != lent {
            self.skirts_lent = lent;
            for c in self.chains.iter_mut().filter(|c| c.skirt) {
                c.motion = None;
            }
        }
    }

    /// Notes a garment that holds the chest or the hips still.
    pub fn hold(&mut self, slot: usize, no_shake: i32) {
        self.holds.push((slot, no_shake));
    }

    fn held(&self, part: Part, clothes: &States) -> bool {
        let flag = if part == Part::Hip { 2 } else { 1 };
        self.holds
            .iter()
            .any(|&(slot, flags)| flags & flag != 0 && clothes[slot] == ON)
    }

    /// Puts the bones back where the prefab has them, for the pose to move.
    pub fn release(&self, scene: &mut Scene) {
        for c in &self.chains {
            place_all(scene, &c.bones, &c.prefab);
        }
        for s in &self.springs {
            scene.nodes[s.bone].local = s.prefab;
        }
    }

    /// `release` for a frame of a playing scene: the kinds in `still` go to
    /// the shape they settled in and those in `frozen` stay as they hang.
    pub fn begin(&self, scene: &mut Scene, still: &[Belongs], frozen: &[Belongs]) {
        for c in &self.chains {
            let locals = if c.skirt && self.skirts_lent {
                &c.prefab
            } else if still.contains(&c.belongs) {
                &c.settled
            } else if frozen.contains(&c.belongs) {
                &c.shown
            } else {
                &c.prefab
            };
            place_all(scene, &c.bones, locals);
        }
        for s in &self.springs {
            scene.nodes[s.bone].local = if still.contains(&Belongs::Body) {
                s.settled
            } else if frozen.contains(&Belongs::Body) {
                s.shown
            } else {
                s.prefab
            };
        }
    }

    /// Puts every bone where it comes to rest in the pose the scene is in.
    pub fn settle(&mut self, scene: &mut Scene, clothes: &States) {
        let shapes = self.shapes(scene);
        let mut places = Vec::new();
        let lent = self.skirts_lent;
        for c in self.chains.iter_mut().filter(|c| !(c.skirt && lent)) {
            let (base, ratio) = (base_of(scene, &c.bones), c.follow.ratio(scene));
            let rest = c.rules.rest(&base, ratio, &shapes);
            places.extend(c.bones.iter().copied().zip(c.rules.turned(&base, &rest)));
            c.motion = Some(Motion::at_rest(rest, place_of(scene, c.follow.node)));
        }
        for i in 0..self.springs.len() {
            let still = self.held(self.springs[i].part, clothes);
            let s = &mut self.springs[i];
            let (base, ratio) = (place_of(scene, s.bone), s.follow.ratio(scene));
            let rest = until_still(&[base], |base, m| s.step(&base[0], ratio, m));
            places.push((s.bone, s.place(&base, rest[0], ratio, still)));
            s.motion = Some(Motion::at_rest(rest, place_of(scene, s.follow.node)));
        }
        put(scene, places);
        for c in &mut self.chains {
            c.settled = c.bones.iter().map(|&b| scene.nodes[b].local).collect();
            c.shown.clone_from(&c.settled);
        }
        for s in &mut self.springs {
            s.settled = scene.nodes[s.bone].local;
            s.shown = s.settled;
        }
    }

    /// Moves the bones on by `dt` seconds from where they were, now that the
    /// scene is in the frame's pose.
    pub fn run(&mut self, scene: &mut Scene, clothes: &States, still: &[Belongs], frozen: &[Belongs], dt: f32) {
        let shapes = self.shapes(scene);
        let mut places = Vec::new();
        let lent = self.skirts_lent;
        for c in self.chains.iter_mut().filter(|c| !(c.skirt && lent)) {
            if still.contains(&c.belongs) || frozen.contains(&c.belongs) {
                let held = base_of(scene, &c.bones).iter().map(|b| b.pos).collect();
                c.motion = Some(Motion::at_rest(held, place_of(scene, c.follow.node)));
                continue;
            }
            let (base, ratio) = (base_of(scene, &c.bones), c.follow.ratio(scene));
            let shown = c.rules.frame(
                &base,
                ratio,
                &shapes,
                &c.follow,
                place_of(scene, c.follow.node),
                &mut c.motion,
                dt,
            );
            places.extend(c.bones.iter().copied().zip(c.rules.turned(&base, &shown)));
        }
        for i in 0..self.springs.len() {
            let tight = self.held(self.springs[i].part, clothes);
            let s = &mut self.springs[i];
            let (base, ratio) = (place_of(scene, s.bone), s.follow.ratio(scene));
            let target = place_of(scene, s.follow.node);
            let rest = || Motion::at_rest(vec![base.pos], target);
            if still.contains(&Belongs::Body) || frozen.contains(&Belongs::Body) {
                s.motion = Some(rest());
                continue;
            }
            let mut motion = s.motion.take().unwrap_or_else(rest);
            let frame = motion.begin(&s.follow, target, ratio, &[base], &[0.0], dt);
            for _ in 0..frame.steps {
                s.step(&base, ratio, &mut motion);
            }
            let shown = motion.show(&frame, &[base], &[true])[0];
            places.push((s.bone, s.place(&base, shown, ratio, tight)));
            s.motion = Some(motion);
        }
        put(scene, places);
        for c in &mut self.chains {
            c.shown = c.bones.iter().map(|&b| scene.nodes[b].local).collect();
        }
        for s in &mut self.springs {
            s.shown = scene.nodes[s.bone].local;
        }
    }

    /// Moves the state with the character while nothing plays.
    pub fn carry(&mut self, moved: glam::Mat4) {
        let chains = self.chains.iter_mut().filter_map(|c| c.motion.as_mut());
        let springs = self.springs.iter_mut().filter_map(|s| s.motion.as_mut());
        chains.chain(springs).for_each(|m| m.carry(moved));
    }

    /// The colliders in the pose, before any physics moved a bone.
    fn shapes(&self, scene: &Scene) -> Vec<Shape> {
        self.colliders.iter().map(|c| c.posed(scene)).collect()
    }
}

/// Where the bones at `base` stop, by stepping until none moves; `step` gives
/// how far the furthest one went. It counts from the first bone, as `STILL`
/// is below what a position in the world can tell.
fn until_still(base: &[Place], mut step: impl FnMut(&[Place], &mut Motion) -> f32) -> Vec<Vec3> {
    let origin = base[0].pos;
    let near: Vec<Place> = base
        .iter()
        .map(|b| Place {
            pos: b.pos - origin,
            rot: b.rot,
        })
        .collect();
    let mut motion = Motion::at_rest(near.iter().map(|b| b.pos).collect(), near[0]);
    for _ in 0..MOST_STEPS {
        if step(&near, &mut motion) < STILL {
            break;
        }
    }
    motion.now.iter().map(|p| *p + origin).collect()
}

fn place_all(scene: &mut Scene, bones: &[usize], locals: &[Trs]) {
    for (&bone, &local) in bones.iter().zip(locals) {
        scene.nodes[bone].local = local;
    }
}

fn place_of(scene: &Scene, node: usize) -> Place {
    Place {
        pos: scene.world_of(node).w_axis.truncate(),
        rot: rotation_of(scene, Some(node)),
    }
}

fn base_of(scene: &Scene, bones: &[usize]) -> Vec<Place> {
    bones.iter().map(|&b| place_of(scene, b)).collect()
}

/// Puts bones at places in the world. A bone's place counts from its
/// parent's new one, so parents go first.
fn put(scene: &mut Scene, mut places: Vec<(usize, Place)>) {
    places.sort_by_cached_key(|(bone, _)| depth_of(scene, *bone));
    for (bone, place) in places {
        let parent = scene.nodes[bone].parent;
        let above = parent.map_or(glam::Mat4::IDENTITY, |p| scene.world_of(p));
        let turn = rotation_of(scene, parent).inverse();
        let local: &mut Trs = &mut scene.nodes[bone].local;
        local.pos = above.inverse().transform_point3(place.pos);
        local.rot = (turn * place.rot).normalize();
    }
}

/// Of the way a touched collider takes a bone this much gives no speed.
const EXTRUDED_STILL: f32 = 0.75;
/// `SelectionData.Move`: a bone the physics moves.
const MOVE: i64 = 1;
/// A value that changes from the root to the tip (`BezierParam`, as
/// `CurveParam.Setup` takes it over).
#[derive(Clone, Copy, Default)]
pub(super) struct Curve {
    start: f32,
    end: f32,
    middle: f32,
}

impl Curve {
    pub(super) fn flat(v: f32) -> Self {
        Curve {
            start: v,
            end: v,
            middle: v,
        }
    }

    pub(super) fn read(params: &UValue, name: &str) -> Option<Self> {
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
    pub(super) fn at(&self, depth: f32) -> f32 {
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
    within: Option<Within>,
    outside: Option<Outside>,
    woven: Option<Woven>,
}

impl Rules {
    /// `None` for a chain with a rule that is not ported.
    fn read(obj: &UObject, data: &UObject, bones: usize) -> Option<Self> {
        let p = obj.get("clothParams")?;
        let on = |name: &str| p.get(name).and_then(UValue::as_i64) == Some(1);
        let f = |name: &str| p.get(name).and_then(UValue::as_f32);
        let curve = |name: &str| Curve::read(p, name);
        const OTHER_RULES: [&str; 10] = [
            "bendDistanceDataList",
            "nearDistanceDataList",
            "clampDistance2DataList",
            "restoreRotationDataList",
            "clampRotationDataList",
            "twistDataList",
            "adjustRotationDataList",
            "volumeDataList",
            "edgeCollisionDataList",
            "baseSkinningDataList",
        ];
        if on("useSpring")
            || p.get("algorithm")?.as_i64() != Some(1)
            || obj.f32("userBlendWeight") != Some(1.0)
            || OTHER_RULES.iter().any(|name| !list(data, name).is_empty())
        {
            return None;
        }
        let selection = list(data, "selectionData");
        let depth: Vec<f32> = list(data, "vertexDepthList")
            .iter()
            .filter_map(UValue::as_f32)
            .collect();
        if [selection.len(), depth.len()] != [bones; 2] {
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
        let within = if on("useClampPositionLength") {
            Some(Within::read(p)?)
        } else {
            None
        };
        let outside = if list(data, "penetrationDataList").is_empty() {
            None
        } else {
            Some(Outside::read(p, data, index)?)
        };
        let woven = if list(data, "triangleRotationDataList").is_empty() {
            None
        } else {
            Some(Woven::read(p, data, index)?)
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
            within,
            outside,
            woven,
        })
    }

    /// Where the bones stop.
    fn rest(&self, base: &[Place], ratio: f32, shapes: &[Shape]) -> Vec<Vec3> {
        let passes: Vec<Pass> = shapes
            .iter()
            .map(|s| {
                let near = Place {
                    pos: s.at.pos - base[0].pos,
                    rot: s.at.rot,
                };
                s.pass(&near, &near)
            })
            .collect();
        until_still(base, |base, m| self.step(base, ratio, &passes, m))
    }

    /// Moves the bones on by one frame and gives where they show.
    #[allow(clippy::too_many_arguments)]
    fn frame(
        &self,
        base: &[Place],
        ratio: f32,
        shapes: &[Shape],
        follow: &Follow,
        target: Place,
        motion: &mut Option<Motion>,
        dt: f32,
    ) -> Vec<Vec3> {
        let motion = motion.get_or_insert_with(|| Motion::at_rest(base.iter().map(|b| b.pos).collect(), target));
        let frame: Frame = motion.begin(follow, target, ratio, base, &self.depth, dt);
        if motion.limbs.len() != shapes.len() {
            motion.limbs = shapes.iter().map(|s| s.at).collect();
        }
        let (start, limbs) = (motion.now.clone(), motion.limbs.clone());
        for step in 0..frame.steps {
            motion.lead(&frame, step, &start, base, &self.moves);
            let passes = motion.lead_limbs(&frame, step, &limbs, shapes);
            self.step(base, ratio, &passes, motion);
        }
        motion.show(&frame, base, &self.moves)
    }

    /// One step of the game's; gives how far the furthest bone went. Those
    /// that follow the animation are where `Motion::lead` put them.
    /// `passes` says how each collider went since the last step.
    fn step(&self, base: &[Place], ratio: f32, passes: &[Pass], m: &mut Motion) -> f32 {
        let passes = if self.collides { passes } else { &[] };
        let n = base.len();
        let mass: Vec<f32> = self.depth.iter().map(|&d| self.mass.at(d)).collect();
        let mut next = m.now.clone();
        // Where a bone counts as coming from: the constraints move it along
        // by the part of a correction that gives no speed.
        let mut from = m.now.clone();
        let mut normal = vec![Vec3::ZERO; n];
        for i in (0..n).filter(|&i| self.moves[i]) {
            let d = self.depth[i];
            let pull = self.gravity_dir * self.gravity.at(d) * ratio;
            next[i] += (m.speed[i] * m.ease * (1.0 - self.drag.at(d)) + pull * DT) * DT;
            m.friction[i] *= 0.6;
            // `CollisionExtrusionJob`: what a bone touched takes it along.
            if let Some((touched, way)) = m.touched[i].take() {
                let along = passes[touched].takes(next[i]) - next[i];
                let direct = along.normalize_or_zero().dot(way).max(0.0).sqrt();
                let along = along * direct * m.friction[i].min(1.0);
                next[i] += along;
                from[i] += along * EXTRUDED_STILL;
            }
        }
        if let Some(outside) = &self.outside {
            outside.hold(&self.moves, &self.depth, base, ratio, &mut next);
        }
        for i in (0..n).filter(|&i| self.moves[i]) {
            let radius = self.radius.at(self.depth[i]) * ratio;
            let mut nearest = 100.0;
            for (k, pass) in passes.iter().enumerate() {
                let (away, distance) = pass.push(&mut next[i], radius);
                if distance < nearest && distance <= FRICTION_RANGE {
                    nearest = distance;
                    normal[i] = away;
                    m.touched[i] = Some((k, away));
                }
            }
            if normal[i] != Vec3::ZERO {
                m.friction[i] = m.friction[i].max(1.0 - (nearest / FRICTION_RANGE).clamp(0.0, 1.0));
            }
        }
        self.keep_root_distance(base, ratio, &m.friction, &mut next, &mut from);
        self.keep_lengths(base, ratio, &mass, &m.friction, &mut next, &mut from);
        self.keep_directions(base, &m.friction, &mut next, &mut from);
        if let Some(woven) = &self.woven {
            woven.bend(&self.moves, &mut next, &mut from);
        }
        if let Some(within) = &self.within {
            for i in (0..n).filter(|&i| self.moves[i]) {
                let step = (within.hold(next[i], &base[i], self.depth[i], ratio) - next[i]) * loose(m.friction[i]);
                next[i] += step;
                from[i] += step * (1.0 - within.felt);
            }
        }
        let mut moved = 0.0f32;
        for i in (0..n).filter(|&i| self.moves[i]) {
            let touch = Touch {
                normal: normal[i],
                friction: m.friction[i],
                grip: &mut m.grip[i],
            };
            let speed = self.fix(touch, m.now[i], &mut next[i], from[i], ratio);
            let top = self.top_speed.at(self.depth[i]) * ratio;
            m.speed[i] = clamp_length(speed, 0.0, top);
            m.real[i] = clamp_length((next[i] - m.now[i]) / DT, 0.0, top);
            moved = moved.max(next[i].distance(m.now[i]));
        }
        m.now = next;
        moved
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
        if let Some(woven) = &self.woven {
            woven.turn(&mut out, |i| self.moves[i] || self.turn_fixed);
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
pub(super) struct Place {
    pub pos: Vec3,
    pub rot: Quat,
}

/// `Transform.rotation`: the turns of the bone and all above it.
pub(super) fn rotation_of(scene: &Scene, mut node: Option<usize>) -> Quat {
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
pub(super) fn clamp_length(v: Vec3, least: f32, most: f32) -> Vec3 {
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
            within: None,
            outside: None,
            woven: None,
        }
    }

    /// Settles the strand in the pose its bones are in.
    fn settle(rules: &Rules, scene: &mut Scene, bones: &[usize], ratio: f32, colliders: &[Collider]) {
        let shapes: Vec<Shape> = colliders.iter().map(|c| c.posed(scene)).collect();
        let base = base_of(scene, bones);
        let places = rules.turned(&base, &rules.rest(&base, ratio, &shapes));
        put(scene, bones.iter().copied().zip(places).collect());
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
        settle(&hair(3), &mut scene, &nodes, 0.89, &[]);
        let tip = at(&scene, nodes[2]);
        assert!(tip.x.abs() < 1e-5 && tip.z.abs() < 1e-5, "{tip}");
        assert!((tip.y + 0.089).abs() < 5e-4, "{tip}");
    }

    #[test]
    fn a_tilted_strand_swings_towards_the_ground() {
        let (mut scene, nodes) = strand(5.0, 3);
        let before = at(&scene, nodes[2]);
        settle(&hair(3), &mut scene, &nodes, 1.0, &[]);
        let after = at(&scene, nodes[2]);
        assert!(after.x > 0.0 && after.x < before.x - 1e-3, "{before} {after}");
    }

    #[test]
    fn without_gravity_a_strand_keeps_its_pose() {
        let (mut scene, nodes) = strand(5.0, 3);
        let before = at(&scene, nodes[2]);
        let mut rules = hair(3);
        rules.gravity = Curve::default();
        settle(&rules, &mut scene, &nodes, 1.0, &[]);
        assert!(at(&scene, nodes[2]).distance(before) < 1e-5);
    }

    #[test]
    fn a_strand_swings_no_further_than_its_angle() {
        let (mut scene, nodes) = strand(60.0, 2);
        let mut rules = hair(2);
        rules.restore_rotation = None;
        settle(&rules, &mut scene, &nodes, 1.0, &[]);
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
        let ball = Collider::ball(node, Vec3::new(0.0, -0.05, -0.02), 0.025);
        let mut rules = hair(2);
        settle(&hair(2), &mut scene, &nodes, 1.0, std::slice::from_ref(&ball));
        assert!(at(&scene, nodes[1]).z > 1e-3);
        // Only a chain with collisions on looks at them.
        rules.collides = false;
        let (mut scene, nodes) = strand(0.0, 2);
        scene.add_node("cf_hit_head", None, Trs::default());
        settle(&rules, &mut scene, &nodes, 1.0, &[ball]);
        assert!(at(&scene, nodes[1]).z.abs() < 1e-5);
    }

    #[test]
    fn a_skirt_starts_as_its_garment_has_it() {
        let Ok(install) = crate::aicomi::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let card = install.card("ill_Default_Female").unwrap();
        let chara = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        // The skeleton has the two sides' strips a few degrees apart.
        let [right, left] = [2, 6].map(|strip| {
            let node = chara.scene.find(chara.animator, &format!("cf_j_sk_{strip:02}_00"));
            chara.scene.nodes[node.unwrap()].local.rot
        });
        let mirrored = Quat::from_xyzw(right.x, -right.y, -right.z, right.w);
        assert!(mirrored.angle_between(left).to_degrees() < 0.1);
    }

    #[test]
    fn a_skirt_changes_hands_while_it_plays() {
        let Ok(install) = crate::aicomi::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let card = install.card("ill_Default_Female").unwrap();
        let options = crate::aicomi::Options {
            skirts_on_gpu: true,
            ..Default::default()
        };
        let mut chara = crate::aicomi::build(&install, &card, &options).unwrap();
        assert!(chara.physics.has_nets());
        let on = [ON; crate::clothes_state::KINDS];
        let hem = chara.scene.find(chara.animator, "cf_j_sk_04_03").unwrap();
        chara.release_strands();
        chara.settle_strands(&on);
        let posed = at(&chara.scene, hem);
        let frame = |chara: &mut crate::Character| {
            chara.begin_physics();
            chara.end_physics(&on, 1.0 / 60.0);
            at(&chara.scene, hem)
        };
        for _ in 0..3 {
            assert_eq!(frame(&mut chara), posed, "the cloth moves it, not the strands");
            assert!(chara.scene.drape.is_some());
            assert!(chara.set_advanced_skirts(false));
            let hung = (0..60).map(|_| frame(&mut chara)).last().unwrap();
            assert!(chara.scene.drape.is_none());
            let sunk = hung.distance(posed);
            assert!((1e-4..0.1).contains(&sunk), "{sunk}");
            assert!(chara.set_advanced_skirts(true));
        }
    }

    #[test]
    fn lent_skirts_are_left_alone_and_come_back() {
        let (mut scene, nodes) = strand(5.0, 3);
        let mut strands = Strands {
            chains: vec![Chain {
                rules: hair(3),
                belongs: Belongs::Clothes,
                skirt: true,
                follow: Follow::still(),
                prefab: nodes.iter().map(|&n| scene.nodes[n].local).collect(),
                bones: nodes.clone(),
                settled: Vec::new(),
                shown: Vec::new(),
                motion: None,
            }],
            springs: Vec::new(),
            colliders: Vec::new(),
            holds: Vec::new(),
            skirts_lent: false,
        };
        let on = [ON; crate::clothes_state::KINDS];
        let posed = at(&scene, nodes[2]);
        strands.lend_skirts(true);
        strands.settle(&mut scene, &on);
        strands.begin(&mut scene, &[Belongs::Clothes], &[]);
        strands.run(&mut scene, &on, &[], &[], 0.1);
        assert_eq!(at(&scene, nodes[2]), posed);
        strands.lend_skirts(false);
        strands.run(&mut scene, &on, &[], &[], 0.1);
        let hung = at(&scene, nodes[2]);
        assert!(hung.distance(posed) > 1e-4);
        // Frozen, they stay there.
        strands.begin(&mut scene, &[], &[Belongs::Clothes]);
        strands.run(&mut scene, &on, &[], &[Belongs::Clothes], 0.1);
        assert!(at(&scene, nodes[2]).distance(hung) < 1e-6);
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
