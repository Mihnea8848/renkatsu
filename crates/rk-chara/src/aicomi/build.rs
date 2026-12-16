// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Builds an AiComi character from its card: the bone prefabs, the body and
//! head meshes, the hair and clothes of the outfit worn, and the sliders.
//! The order follows Koikatsu's builder (`crate::build`), which AiComi's
//! character system descends from: skeleton, head bones under `cf_s_head`,
//! body mesh rebound to the skeleton by bone names, body sliders, head mesh
//! (its bone layout copied onto the head bones), face sliders, then hair and
//! clothes rebound by bone names.

use super::lists::{category, key, Row};
use super::{shape, Install};
use crate::build::Character;
use crate::loader::{assign_weights, Loader};
use crate::scene::{Part, Scene};
use anyhow::{Context, Result};
use rk_card::aicomi::{parts_of, AicomiCard};
use rk_card::{map_get, Value};
use std::collections::HashMap;

/// The bone prefabs (`p_cf_sv_*`); their place is fixed in the game's code,
/// not in a list.
const BODY_BONE: (&str, &str) = ("chara/body/bone/000.unity3d", "p_cf_sv_body_bone_00");
const HEAD_BONE: (&str, &str) = ("chara/head/bone/000.unity3d", "p_cf_sv_head_bone_00");
/// The female body's row in `bo_body`.
const FEMALE_BODY: i32 = 1;

#[derive(Debug, Clone)]
pub struct Options {
    /// The outfit to wear; `None` takes the card's.
    pub outfit: Option<usize>,
    pub clothes: bool,
    pub sliders: bool,
}

impl Default for Options {
    fn default() -> Self {
        Self {
            outfit: None,
            clothes: true,
            sliders: true,
        }
    }
}

fn id_of(v: &Value) -> Option<i32> {
    map_get(v, "id")?.as_i64().map(|n| n as i32)
}

/// The prefab a list row names.
fn prefab(row: &Row) -> Option<(&str, &str)> {
    Some((row.get(key::MAIN_AB)?, row.get(key::MAIN_DATA)?))
}

pub fn build(install: &Install, card: &AicomiCard, opts: &Options) -> Result<Character> {
    let game = &install.game;
    let mut loader = Loader::new(game);
    let mut scene = Scene::default();
    let top = scene.add_node("BodyTop", None, Default::default());

    // Skeleton, and the head's bones on the neck end.
    let anim = loader.load_prefab(&mut scene, BODY_BONE.0, BODY_BONE.1, None, Some(top), Part::Body)?;
    let body_root = scene
        .find(anim.root, "cf_j_root")
        .context("skeleton has no cf_j_root")?;
    let hips = scene.find(body_root, "cf_j_hips");
    let head_parent = scene
        .find(body_root, "cf_s_head")
        .context("skeleton has no cf_s_head")?;
    let head_bone = loader.load_prefab(
        &mut scene,
        HEAD_BONE.0,
        HEAD_BONE.1,
        None,
        Some(head_parent),
        Part::Head,
    )?;
    let bones = scene.name_map(body_root);
    let head_bones = scene.name_map(head_bone.root);

    // Body mesh.
    let body_row = install
        .lists
        .get(category::BO_BODY, FEMALE_BODY)
        .context("bo_body has no female body")?;
    let (ab, data) = prefab(body_row).context("the body row names no prefab")?;
    let body = loader.load_prefab(&mut scene, ab, data, None, Some(top), Part::Body)?;
    assign_weights(&mut scene, &body, &bones, "cf_j_root", hips);

    // Head: its prefab carries the bone layout of its face type.
    let head_id = card.face_int("headId").unwrap_or(0) as i32;
    match install
        .lists
        .get(category::BO_HEAD, head_id)
        .and_then(|r| Some((r, prefab(r)?)))
    {
        Some((row, (ab, data))) => {
            let head = loader.load_prefab(&mut scene, ab, data, None, None, Part::Head)?;
            let src = scene.name_map(head.root);
            for (name, &dst) in &head_bones {
                if let Some(&s) = src.get(name) {
                    scene.nodes[dst].local = scene.nodes[s].local;
                }
            }
            scene.set_parent(head.root, Some(head_bone.root));
            assign_weights(&mut scene, &head, &head_bones, "cf_j_FaceRoot", hips);
            if opts.sliders {
                let keys = row.get(key::SHAPE_ANIME).unwrap_or("cf_anmShapeHead_00");
                match shape::load(install, keys, true) {
                    Ok(mut set) => {
                        for (i, v) in card.face_shape().iter().enumerate() {
                            set.set(i, *v);
                        }
                        set.apply_own(&mut scene, &head_bones);
                        set.apply_named(&mut scene, &head_bones, &shape::head_rules(), None);
                    }
                    Err(e) => loader.warn(format!("face sliders: {e:#}")),
                }
            }
        }
        None => loader.warn(format!("head {head_id} is not in the lists")),
    }

    // Body sliders, after the head's layout: the game writes them every
    // frame, so they win over the head prefab's values (`cf_s_Faceneck`).
    if opts.sliders {
        let keys = body_row.get(key::SHAPE_ANIME).unwrap_or("cf_anmShapeBody");
        match shape::load(install, keys, false) {
            Ok(mut set) => {
                for (i, v) in card.body_shape().iter().enumerate() {
                    set.set(i, *v);
                }
                set.apply_named(&mut scene, &bones, &shape::body_rules(), None);
            }
            Err(e) => loader.warn(format!("body sliders: {e:#}")),
        }
    }

    // Hair and clothes of the outfit, rebound to every bone by name.
    let outfit = opts.outfit.unwrap_or_else(|| card.worn_outfit());
    if let Some(coord) = card.coordinates.get(outfit) {
        let mut all: HashMap<String, usize> = bones.clone();
        all.extend(head_bones.iter().map(|(k, v)| (k.clone(), *v)));
        let hair_cats = [
            category::BO_HAIR_B,
            category::BO_HAIR_F,
            category::BO_HAIR_S,
            category::BO_HAIR_O,
        ];
        for (slot, part) in parts_of(&coord.hair).iter().enumerate().take(4) {
            let Some(id) = id_of(part).filter(|&id| id != 0 || slot < 2) else {
                continue;
            };
            load_item(
                &mut loader,
                &mut scene,
                install,
                hair_cats[slot],
                id,
                top,
                Part::Hair(slot as u8),
                &all,
                hips,
            );
        }
        if opts.clothes {
            for (slot, part) in parts_of(&coord.clothes).iter().enumerate().take(8) {
                let Some(id) = id_of(part) else { continue };
                let cat = category::CLOTHES[slot];
                load_item(
                    &mut loader,
                    &mut scene,
                    install,
                    cat,
                    id,
                    top,
                    Part::Clothes(slot as u8),
                    &all,
                    hips,
                );
            }
        }
    }

    let warnings = std::mem::take(&mut loader.warnings);
    let skeleton: std::collections::HashSet<usize> = scene
        .subtree(body_root)
        .into_iter()
        .chain(scene.subtree(head_bone.root))
        .collect();
    let mut bones = scene.name_map(top);
    bones.retain(|_, n| skeleton.contains(n));
    Ok(Character::from_parts(scene, top, anim.root, bones, warnings))
}

/// Loads a list item's prefab and rebinds its skinned meshes.
#[allow(clippy::too_many_arguments)]
fn load_item(
    loader: &mut Loader,
    scene: &mut Scene,
    install: &Install,
    cat: i32,
    id: i32,
    top: usize,
    part: Part,
    bones: &HashMap<String, usize>,
    hips: Option<usize>,
) {
    let Some(row) = install.lists.get(cat, id) else {
        loader.warn(format!("item {id} of category {cat} is not in the lists"));
        return;
    };
    let Some((ab, data)) = prefab(row) else { return };
    match loader.load_prefab(scene, ab, data, None, Some(top), part) {
        Ok(inst) => {
            let top_bone = if scene.find(inst.root, "cf_j_root").is_some() {
                "cf_j_root"
            } else {
                "cf_J_N_FaceRoot"
            };
            assign_weights(scene, &inst, bones, top_bone, hips);
        }
        Err(e) => loader.warn(format!("{ab} {data}: {e:#}")),
    }
}
