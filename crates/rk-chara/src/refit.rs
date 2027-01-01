// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Clothes cut for one body, put on another.
//!
//! Outfits come from cards of several games, whose bodies differ. The
//! outfit is built on a body of its own game first, and what it consists of
//! then moves over: each vertex goes where the same spot of the other body
//! is (`body::Way`) and follows the bones there, and the skirts, ribbons
//! and accessories take their own bones and physics along.

mod body;
mod mask;

use crate::clothes_state::{BOTTOM, KINDS, ON, TOP};
use crate::physics::Belongs;
use crate::scene::{Part, RendererInst, Scene, Trs};
use crate::Character;
use body::{bind_of, of_skirt, place_of, Body, Spot, Way};
use glam::{Mat4, Vec3};
use rayon::prelude::*;
use rk_unityfs::objects::{BoneWeight, Mesh};
use std::collections::{HashMap, HashSet};
use std::sync::Arc;

/// How far over the skin each kind of clothing lies at least, in the game's
/// order: what is worn over something else stays over it.
const OVER: [f32; 9] = [0.0025, 0.0025, 0.0012, 0.001, 0.0015, 0.0012, 0.0018, 0.0045, 0.0045];

fn over(part: Part) -> f32 {
    match part {
        Part::Clothes(kind) => OVER[kind as usize],
        _ => OVER[0],
    }
}

/// A character and its skeleton as its game stores it.
pub(crate) struct Fitted {
    pub chara: Character,
    pub skeleton: Scene,
}

/// Moves the clothes and accessories of `form` onto `wearer`, who wears
/// nothing in their place.
pub(crate) fn wear(wearer: &mut Character, skeleton: &Scene, form: Fitted) -> anyhow::Result<()> {
    use anyhow::Context;
    let Fitted {
        chara: mut form,
        skeleton: forms,
    } = form;
    form.release_strands();
    form.physics.unposed(&mut form.scene);
    let from = Body::of(&form, &forms).context("the outfit's body has no skin")?;
    let to = Body::of(wearer, skeleton).context("the body has no skin")?;
    let way = Way::between(&from, &to);
    // Both games load an empty object for a kind that is not worn.
    for (kind, object) in form.clothes.objects.iter_mut().enumerate() {
        let of_kind = |r: &RendererInst| r.part == Part::Clothes(kind as u8);
        if !form.scene.renderers.iter().any(of_kind) {
            *object = None;
        }
    }
    let kinds = [TOP, BOTTOM].map(|kind| form.clothes.objects[kind].is_some());
    let masks = form.scene.renderers[from.renderer]
        .materials
        .first()
        .map(mask::Masks::of);
    let skin = wearer.scene.renderers[to.renderer].materials.first_mut();
    if let Some((masks, skin)) = masks.zip(skin) {
        masks.put_on(skin, &way, kinds);
    }
    let finish = form.finish;
    let renderers = std::mem::take(&mut form.scene.renderers);
    let form_bones: HashSet<usize> = form.bones.values().copied().collect();
    let mut carry = Carry {
        shared: &form_bones,
        nodes: HashMap::from([(form.top, wearer.top), (form.animator, wearer.animator)]),
        fixed: HashMap::new(),
        rests: HashMap::new(),
        form: &form.scene,
        names: &wearer.bones,
        way: &way,
        from: &from,
        to: &to,
        scene: &mut wearer.scene,
    };
    let worn = |r: &RendererInst| matches!(r.part, Part::Clothes(_) | Part::Accessory(_));
    for r in renderers.iter().filter(|r| worn(r)) {
        carry.note_rests(r);
    }
    let on_body =
        |r: &RendererInst| worn(r) && r.has_bones() && r.bones.iter().flatten().any(|b| form_bones.contains(b));
    let pieces: Vec<(usize, &RendererInst)> = renderers.iter().enumerate().filter(|(_, r)| on_body(r)).collect();
    let mut spots = carry.spots(&pieces);
    let mut places = HashMap::new();
    for (old, mut r) in renderers.into_iter().enumerate().filter(|(_, r)| worn(r)) {
        if let Some(spots) = spots.remove(&old) {
            carry.cloth(&mut r, &spots);
        } else {
            r.bones = r.bones.iter().map(|b| b.map(|b| carry.node(b))).collect();
        }
        r.node = carry.node(r.node);
        r.root_bone = r.root_bone.map(|b| carry.node(b));
        let new = carry.scene.renderers.len();
        places.insert(old, new);
        r.finish = r.finish.or(Some(finish)).filter(|f| *f != wearer.finish);
        carry.scene.renderers.push(r);
    }
    let rig = form.clothes.carried(&mut |n| carry.node(n), &places);
    let accessories = form.accessories.carried(&mut |n| carry.node(n));
    let worn = [Belongs::Clothes, Belongs::Accessory];
    let mut physics = form.physics.carried(&worn, &mut |n| carry.node(n));
    let skirt = form.strands.as_ref().and_then(|s| s.skirt(&form.scene));
    let skirt = skirt.map(|(waist, rows)| {
        let mut row = |r: Vec<usize>| r.into_iter().map(|n| carry.node(n)).collect::<Vec<_>>();
        let rows: Vec<_> = rows.into_iter().map(&mut row).collect();
        (carry.node(waist), rows)
    });
    let strands = form.strands.take().map(|s| s.carried(&worn, &mut |n| carry.node(n)));
    wearer.clothes.join(rig);
    wearer.clothes.add_skin(to.renderer);
    wearer.accessories.join(accessories);
    physics.start(&mut wearer.scene);
    let skirts = skirt.is_some() || physics.has_skirts(&wearer.scene);
    wearer.physics.join(physics);
    if let Some(mut strands) = strands {
        strands.stored(&wearer.scene);
        match &mut wearer.strands {
            Some(own) => own.join(strands),
            None => wearer.strands = Some(strands),
        }
    }
    if skirts {
        let advanced = wearer.physics.advanced() || form.physics.advanced();
        let on_gpu = wearer.physics.skirts_on_gpu() || form.physics.skirts_on_gpu();
        match skirt {
            Some((waist, rows)) => wearer.physics.fit_joints(&wearer.scene, &wearer.bones, waist, &rows),
            None => wearer.physics.fit_cloth(&wearer.scene, &wearer.bones, advanced),
        }
        wearer.physics.solve_skirts_on_gpu(on_gpu);
        wearer.set_advanced_skirts(advanced);
    }
    if let (Some(heels), Some(root)) = (form.heels.take(), wearer.bones.get("cf_j_root")) {
        let holder = wearer.scene.nodes[*root].parent.unwrap_or(wearer.animator);
        wearer.heels = Some(heels.moved_to(&mut wearer.scene, &wearer.bones, holder));
    }
    wearer.warnings.append(&mut form.warnings);
    // The body was built with nothing on.
    wearer.set_clothes(&[ON; KINDS]);
    Ok(())
}

/// Takes nodes of one character's scene into another's.
struct Carry<'a> {
    form: &'a Scene,
    /// The skeleton's nodes, which both characters have.
    shared: &'a HashSet<usize>,
    scene: &'a mut Scene,
    names: &'a HashMap<String, usize>,
    way: &'a Way<'a>,
    from: &'a Body,
    to: &'a Body,
    /// The new node for each old one so far.
    nodes: HashMap<usize, usize>,
    /// Where the garments' own bones are at rest among the old bones.
    fixed: HashMap<usize, Mat4>,
    /// Where new nodes are at rest among the new ones.
    rests: HashMap<usize, Mat4>,
}

impl Carry<'_> {
    fn name(&self, node: usize) -> &str {
        &self.form.nodes[node].name
    }

    /// Whether the node is a bone of the body, and no skirt's.
    fn of_body(&self, node: usize) -> bool {
        self.shared.contains(&node) && !of_skirt(self.name(node))
    }

    /// The new skeleton's bone for one of the old, which some games name
    /// after another layer of the same joint.
    fn bone(&self, name: &str) -> Option<usize> {
        let own = self.names.get(name);
        own.or_else(|| {
            let (_, bare) = name.split_at_checked(5)?;
            ["cf_s_", "cf_j_", "cf_d_"]
                .iter()
                .find_map(|layer| self.names.get(&format!("{layer}{bare}")))
        })
        .copied()
    }

    /// Where an old node is at rest.
    fn rest_before(&self, node: usize) -> Mat4 {
        if let Some(rest) = self.fixed.get(&node) {
            return *rest;
        }
        if self.shared.contains(&node) {
            if let Some(rest) = self.from.rests.get(self.name(node)) {
                return *rest;
            }
        }
        let of = &self.form.nodes[node];
        match of.parent {
            Some(parent) => self.rest_before(parent) * of.local.matrix(),
            None => Mat4::IDENTITY,
        }
    }

    /// Where a new node is at rest.
    fn rest_after(&self, node: usize) -> Mat4 {
        if let Some(rest) = self.rests.get(&node) {
            return *rest;
        }
        let of = &self.scene.nodes[node];
        if let Some(rest) = self.to.rests.get(&of.name) {
            return *rest;
        }
        match of.parent {
            Some(parent) => self.rest_after(parent) * of.local.matrix(),
            None => Mat4::IDENTITY,
        }
    }

    /// The bones a garment brings hang where its mesh was made for them.
    fn note_rests(&mut self, r: &RendererInst) {
        let place = place_of(r, |n| {
            let known = self.of_body(n).then(|| self.from.rests.get(self.name(n)));
            known.flatten().copied()
        });
        let Some(place) = place else { return };
        for (i, bone) in r.bones.iter().enumerate() {
            if let (Some(bone), Some(bind)) = (*bone, bind_of(r, i)) {
                if !self.of_body(bone) && bind.determinant().abs() > 1e-12 {
                    self.fixed.entry(bone).or_insert(place * bind.inverse());
                }
            }
        }
    }

    /// How far something on `node` moves: with the head, which the skin of
    /// the body ends below, or as the skin around it.
    fn moved(&self, node: usize, at: Vec3) -> Vec3 {
        const HEAD: &str = "cf_j_head";
        let mut up = std::iter::successors(Some(node), |n| self.form.nodes[*n].parent);
        let on_head = up.any(|n| self.name(n) == HEAD);
        let heads = [self.from, self.to].map(|body| body.rests.get(HEAD).map(|m| m.w_axis.truncate()));
        match heads {
            [Some(from), Some(to)] if on_head => to - from,
            _ => self.way.moved(at, Vec3::ZERO),
        }
    }

    /// The new scene's node for an old one, made when it has none.
    fn node(&mut self, old: usize) -> usize {
        if let Some(new) = self.nodes.get(&old) {
            return *new;
        }
        if self.of_body(old) {
            if let Some(&new) = self.names.get(self.name(old)) {
                self.nodes.insert(old, new);
                return new;
            }
        }
        let skirt = of_skirt(self.name(old));
        let parent = self.form.nodes[old].parent;
        // A skirt's strips start where the body's own do, which its sliders
        // move.
        let strip = skirt && parent.is_none_or(|p| !of_skirt(self.name(p)) || !self.name(p).starts_with("cf_j_sk_"));
        let own = || self.scene.nodes[*self.names.get(self.name(old))?].parent;
        let parent = match strip.then(own).flatten() {
            Some(own) => own,
            None => match parent {
                Some(parent) => self.node(parent),
                None => self.nodes[&old],
            },
        };
        let of = &self.form.nodes[old];
        let mut local = of.local;
        // The two skeletons turn the nodes things hang on differently.
        let hung = !self.shared.contains(&old) && of.parent.is_some_and(|p| self.shared.contains(&p));
        if skirt || hung || self.fixed.contains_key(&old) || self.shared.contains(&old) {
            let mut rest = self.rest_before(old);
            rest.w_axis += self.moved(old, rest.w_axis.truncate()).extend(0.0);
            let (scale, rot, pos) = (self.rest_after(parent).inverse() * rest).to_scale_rotation_translation();
            local = Trs { pos, rot, scale };
        }
        let new = self.scene.add_node(&of.name, Some(parent), local);
        self.scene.nodes[new].active = of.active;
        let rest = self.rest_after(parent) * local.matrix();
        self.rests.insert(new, rest);
        self.nodes.insert(old, new);
        new
    }

    /// Where the vertices of all that is worn go, by renderer. It is fitted
    /// together: a jumper of two halves would come apart at the seam, and a
    /// belt come through the shirt over it.
    fn spots(&self, pieces: &[(usize, &RendererInst)]) -> HashMap<usize, Vec<Spot>> {
        let (mut points, mut facing, mut triangles) = (Vec::new(), Vec::new(), Vec::new());
        let mut least = Vec::new();
        for (_, r) in pieces {
            let place = place_of(r, |n| Some(self.rest_before(n))).unwrap_or(Mat4::IDENTITY);
            let (mesh, first) = (&r.mesh, points.len() as u32);
            points.extend(mesh.positions.iter().map(|p| place.transform_point3(Vec3::from(*p))));
            facing.extend((0..mesh.positions.len()).map(|v| {
                let n = mesh.normals.get(v).map_or(Vec3::Y, |n| Vec3::from(*n));
                place.transform_vector3(n).normalize_or_zero()
            }));
            triangles.extend(mesh.indices.iter().map(|v| v + first));
            least.resize(points.len(), over(r.part));
        }
        let mut spots = self.way.fit(&points, &facing, &triangles, &least).into_iter();
        let of = |(i, r): &(usize, &RendererInst)| (*i, spots.by_ref().take(r.mesh.positions.len()).collect());
        pieces.iter().map(of).collect()
    }

    /// Fits a mesh that follows the body.
    fn cloth(&mut self, r: &mut RendererInst, spots: &[Spot]) {
        let place = place_of(r, |n| Some(self.rest_before(n))).unwrap_or(Mat4::IDENTITY);
        // What each old bone becomes: a bone of the garment's own, one of
        // the body, or nothing, whose share the skin beneath takes.
        #[derive(Clone, Copy)]
        enum Now {
            Own(usize),
            Body(usize),
            Gone,
        }
        let now: Vec<Now> = r
            .bones
            .clone()
            .into_iter()
            .map(|bone| match bone {
                // The size of the bust is on other bones in each game.
                Some(bone) if ["_bust", "_bnip"].iter().any(|b| self.name(bone).contains(b)) => Now::Gone,
                Some(bone) if self.of_body(bone) => self.bone(self.name(bone)).map_or(Now::Gone, Now::Body),
                Some(bone) => Now::Own(self.node(bone)),
                None => Now::Gone,
            })
            .collect();
        let mesh = &r.mesh;
        let shares: Vec<Vec<(usize, f32)>> = spots
            .par_iter()
            .enumerate()
            .map(|(v, spot)| {
                let mut shares: Vec<(usize, f32)> = Vec::new();
                let mut add = |node: usize, share: f32| match shares.iter_mut().find(|s| s.0 == node) {
                    Some(s) => s.1 += share,
                    None => shares.push((node, share)),
                };
                let skin = mesh.skin[v];
                let held = || {
                    let bones = skin.bones.into_iter().zip(skin.weights).filter(|(_, w)| *w > 0.0);
                    bones.map(|(b, w)| (now.get(b as usize).copied().unwrap_or(Now::Gone), w))
                };
                let (mut body, mut gone) = (0.0, 0.0);
                for (bone, share) in held() {
                    match bone {
                        Now::Own(node) => add(node, share),
                        Now::Body(_) => body += share,
                        Now::Gone => gone += share,
                    }
                }
                // Close to the skin it moves as the skin does.
                const CLOSE: [f32; 2] = [0.006, 0.03];
                let off = ((spot.height - CLOSE[0]) / (CLOSE[1] - CLOSE[0])).clamp(0.0, 1.0);
                let as_skin = match spot.skin {
                    Some(_) => 1.0 - off * off * (3.0 - 2.0 * off),
                    None => 0.0,
                };
                for (bone, share) in held() {
                    if let Now::Body(node) = bone {
                        add(node, share * (1.0 - as_skin));
                    }
                }
                if let Some(skin) = spot.skin {
                    for (bone, share) in self
                        .to
                        .follows_around(skin, spot.height.max(spot.wide / 2.0), over(r.part))
                    {
                        if let Some(&node) = self.names.get(bone) {
                            add(node, share * (body * as_skin + gone));
                        }
                    }
                }
                shares.sort_by(|a, b| b.1.total_cmp(&a.1));
                shares.truncate(4);
                let all: f32 = shares.iter().map(|s| s.1).sum();
                shares.iter_mut().for_each(|s| s.1 /= all.max(1e-6));
                shares
            })
            .collect();
        let mut bones: Vec<usize> = Vec::new();
        let mut index: HashMap<usize, u32> = HashMap::new();
        let skin = shares.iter().map(|shares| {
            let mut out = BoneWeight::default();
            for (i, (node, share)) in shares.iter().enumerate() {
                out.bones[i] = *index.entry(*node).or_insert_with(|| {
                    bones.push(*node);
                    bones.len() as u32 - 1
                });
                out.weights[i] = *share;
            }
            out
        });
        let skin = skin.collect();
        let direction = |[x, y, z]: [f32; 3]| place.transform_vector3(Vec3::new(x, y, z)).normalize_or_zero();
        let mut new = Mesh::clone(mesh);
        new.positions = spots.iter().map(|s| s.at.to_array()).collect();
        new.skin = skin;
        for n in &mut new.normals {
            *n = direction(*n).to_array();
        }
        for t in &mut new.tangents {
            let [x, y, z] = direction([t[0], t[1], t[2]]).to_array();
            *t = [x, y, z, t[3]];
        }
        for moved in new.blend_shapes.iter_mut().flat_map(|s| &mut s.vertices) {
            moved.position = place.transform_vector3(Vec3::from(moved.position)).to_array();
            moved.normal = place.transform_vector3(Vec3::from(moved.normal)).to_array();
        }
        let binds = bones
            .iter()
            .map(|n| self.rest_after(*n).inverse().transpose().to_cols_array());
        new.bind_poses = binds.collect();
        new.local_aabb = None;
        r.mesh = Arc::new(new);
        r.bones = bones.into_iter().map(Some).collect();
    }
}
