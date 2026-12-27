// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Builds an AiComi character from its card: the bone prefabs, the body and
//! head meshes, the hair and clothes of the outfit worn, and the sliders.
//! The order follows Koikatsu's builder (`crate::build`), which AiComi's
//! character system descends from: skeleton, head bones under `cf_s_head`,
//! body mesh rebound to the skeleton by bone names, body sliders, head mesh
//! (its bone layout copied onto the head bones), face sliders, then hair and
//! clothes rebound by bone names.

use super::dynamic_bones;
use super::lists::{category, key, Row};
use super::{materials, shape, wear, Install};
use crate::build::Character;
use crate::clothes_state::GLOVES;
use crate::loader::{assign_weights, Loader};
use crate::physics::Belongs;
use crate::scene::{Instance, Part, Scene};
use crate::stiletto::{Config, Heels};
use anyhow::{Context, Result};
use rk_card::aicomi::{parts_of, AicomiCard};
use rk_card::{map_get, Value};
use std::collections::HashMap;

/// The bone prefabs (`p_cf_sv_*`); their place is fixed in the game's code,
/// not in a list.
const BODY_BONE: (&str, &str) = ("chara/body/bone/000.unity3d", "p_cf_sv_body_bone_00");
const HEAD_BONE: (&str, &str) = ("chara/head/bone/000.unity3d", "p_cf_sv_head_bone_00");

#[derive(Debug, Clone)]
pub struct Options {
    /// The outfit to wear; `None` takes the card's.
    pub outfit: Option<usize>,
    /// Wear the outdoor shoes, which are the same pair.
    pub outdoor_shoes: bool,
    pub clothes: bool,
    pub accessories: bool,
    pub sliders: bool,
    /// Advanced Skirt Physics moves the skirts, not the game's own rules.
    pub advanced_skirts: bool,
    /// Advanced Skirt Physics leaves them to the solver on the GPU.
    pub skirts_on_gpu: bool,
}

impl Default for Options {
    fn default() -> Self {
        Self {
            outfit: None,
            outdoor_shoes: false,
            clothes: true,
            accessories: true,
            sliders: true,
            advanced_skirts: true,
            skirts_on_gpu: false,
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

/// The bones of AiComi's characters as the game stores them.
pub(crate) fn skeleton(install: &Install) -> Result<Scene> {
    let mut scene = Scene::default();
    let mut loader = Loader::new(&install.game);
    let body = loader.load_prefab(&mut scene, BODY_BONE.0, BODY_BONE.1, None, None, Part::Body)?;
    let head = scene.find(body.root, "cf_s_head");
    loader.load_prefab(&mut scene, HEAD_BONE.0, HEAD_BONE.1, None, head, Part::Head)?;
    Ok(scene)
}

pub fn build(install: &Install, card: &AicomiCard, opts: &Options) -> Result<Character> {
    let game = &install.game;
    let mut loader = Loader::new(game);
    let (card, missing) = install.mods.resolve(card);
    let card = card.as_ref();
    for why in missing {
        loader.warn(why);
    }
    let mut scene = Scene::default();
    let top = scene.add_node("BodyTop", None, Default::default());
    let mut eyes = Vec::new();
    let mut queues = Vec::new();
    let mut face = crate::face::Rig {
        up_correct: crate::eye_control::EYE_LOOK_UP_CORRECT,
        start_rate: 1.0,
        ..Default::default()
    };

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
    let ik = crate::build::read_fbbik(&loader.game.assets, &anim);
    let gaze = crate::gaze::EyeLook::read_aicomi(&scene, &loader.game.assets, &head_bone);
    let bones = scene.name_map(body_root);
    let head_bones = scene.name_map(head_bone.root);

    // Body mesh.
    let body_row = install
        .lists
        .get(category::BO_BODY, card.sex() as i32)
        .context("bo_body has no body for the card's sex")?;
    let (ab, data) = prefab(body_row).context("the body row names no prefab")?;
    let body = loader.load_prefab(&mut scene, ab, data, None, Some(top), Part::Body)?;
    assign_weights(&mut scene, &body, &bones, "cf_j_root", hips);

    let mut head_keys = None;
    // Head: its prefab carries the bone layout of its face type.
    let head_id = card.face_int("headId").unwrap_or(0) as i32;
    match install
        .lists
        .get(category::BO_HEAD, head_id)
        .and_then(|r| Some((r, prefab(r)?)))
    {
        Some((row, (ab, data))) => {
            let head = loader.load_prefab(&mut scene, ab, data, None, None, Part::Head)?;
            eyes = head
                .scripts
                .iter()
                .filter_map(|(_, script)| materials::EyeRanges::read(&script.read().ok()?))
                .collect();
            queues = materials::foreground_queues(&loader.game.assets, &head.scripts);
            // The game always shows a pattern: without one the shapes' base
            // mesh is no face it ever has.
            face.read_controllers(&loader.game.assets, &scene, &head);
            let mut look = super::Look::read(&loader.game.assets, &head, gaze.as_ref());
            look.keep_places(&scene);
            face.aicomi = Some(look);
            super::face::fill(&mut face, &mut loader, install, &scene, &head, &body);
            face.show(&mut scene, None);
            let src = scene.name_map(head.root);
            for (name, &dst) in &head_bones {
                if let Some(&s) = src.get(name) {
                    scene.nodes[dst].local = scene.nodes[s].local;
                }
            }
            scene.set_parent(head.root, Some(head_bone.root));
            assign_weights(&mut scene, &head, &head_bones, "cf_j_FaceRoot", hips);
            head_keys = Some(row.get(key::SHAPE_ANIME).unwrap_or("cf_anmShapeHead_00").to_string());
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
        // The face after the body, whose stretch its base undoes.
        if let Some(keys) = head_keys {
            match shape::load(install, &keys, true) {
                Ok(mut set) => {
                    for (i, v) in card.face_shape().iter().enumerate() {
                        set.set(i, *v);
                    }
                    set.apply_named(&mut scene, &head_bones, &shape::head_rules(), None);
                    // As `HumanFace.UpdateShapeFace` does after them.
                    if let (Some(&base), Some(&hit)) = (head_bones.get("cf_J_FaceBase"), bones.get("cf_hit_head")) {
                        scene.nodes[hit].local.scale = scene.nodes[base].local.scale;
                    }
                }
                Err(e) => loader.warn(format!("face sliders: {e:#}")),
            }
        }
    }

    // Hair and clothes of the outfit, rebound to every bone by name.
    let male = card.sex() == 0;
    let shape = card.body_shape();
    let slider = |i: usize| shape.get(i).copied().unwrap_or(0.5);
    let bust = |key: &str| map_get(&card.body, key).and_then(Value::as_f64).unwrap_or(0.5) as f32;
    let chest = super::bone_spring::Chest {
        softness: [bust("bustSoftness"), bust("bustSoftness2")],
        weight: bust("bustWeight"),
        size: slider(BUST_SIZE),
    };
    let mut strands = super::bone_cloth::Strands::new(&scene, &game.assets, &anim, male, &chest);
    let mut physics = crate::physics::Physics::default();
    dynamic_bones::read_colliders(&mut physics, &game.assets, &anim);
    let outfit = opts.outfit.unwrap_or_else(|| card.worn_outfit());
    let mut items = materials::Items {
        eyes,
        queues,
        ..Default::default()
    };
    // What the clothes states switch.
    let mut rig = crate::clothes_state::Rig::new(opts.outdoor_shoes);
    if male {
        rig.add_son(&scene, &body, crate::clothes_state::Son::of_card(&card.status, 0));
    }
    let mut shoes = Vec::new();
    let mut accessories = crate::accessories::Accessories::default();
    if let Some(coord) = card.coordinates.get(outfit) {
        let mut all: HashMap<String, usize> = bones.clone();
        all.extend(head_bones.iter().map(|(k, v)| (k.clone(), *v)));
        let hair_cats = [
            category::BO_HAIR_B,
            category::BO_HAIR_F,
            category::BO_HAIR_S,
            category::BO_HAIR_O,
        ];
        let mut worn = Vec::new();
        // The game parents hair under the head's cf_J_FaceUp_ty.
        let hair_parent = head_bones.get("cf_J_FaceUp_ty").copied().unwrap_or(top);
        for (slot, part) in parts_of(&coord.hair).iter().enumerate().take(4) {
            let Some(id) = id_of(part).filter(|&id| id != 0 || slot < 2) else {
                continue;
            };
            let hair = load_item(
                &mut loader,
                &mut scene,
                install,
                hair_cats[slot],
                id,
                hair_parent,
                Part::Hair(slot as u8),
                &all,
                hips,
            );
            if let Some(hair) = hair {
                items
                    .hair
                    .extend(materials::HairParts::read(slot as u8, &game.assets, &hair));
                super::hair::place_strands(&mut scene, &game.assets, &hair, part);
                strands.read(&mut scene, &game.assets, &hair, Belongs::Hair, None);
                worn.push(hair);
            }
        }
        if opts.clothes {
            let covered = wear::covered(install, &coord.clothes);
            rig.worn = wear::worn(&covered);
            for (slot, part) in parts_of(&coord.clothes).iter().enumerate().take(8) {
                let Some(id) = id_of(part).filter(|_| !covered.contains(&slot)) else {
                    continue;
                };
                let cat = category::CLOTHES[slot];
                let garment = load_item(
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
                if let (Some(garment), Some(row)) = (garment, install.lists.get(cat, id)) {
                    wear::note(&mut rig, &scene, slot, row, &garment);
                    if slot == crate::clothes_state::SHOES_INDOOR {
                        shoes.clone_from(&garment.renderers);
                    }
                    if let Some(hem) = wear::dress(&mut scene, install, &coord.clothes, slot, &garment) {
                        rig.add_hem(hem);
                    }
                    let slot = slot as u8;
                    let read = materials::Garment::read(slot, row.clone(), &game.assets, &garment);
                    // `HumanCloth.UpdateSiru`, on every kind.
                    rig.add_liquid(usize::from(slot), read.made.iter().flatten().copied());
                    items.clothes.push(read);
                    strands.read(&mut scene, &game.assets, &garment, Belongs::Clothes, Some(&all));
                    dynamic_bones::read(
                        &mut physics,
                        &scene,
                        &game.assets,
                        &garment,
                        Belongs::Clothes,
                        Some(&all),
                        true,
                    );
                    strands.hold(usize::from(slot), row.int(key::NO_SHAKE).unwrap_or(0));
                    worn.push(garment);
                }
            }
        }
        // Hand nails (`HumanDataBodyMakeup.nailInfo`); the foot nails are
        // part of the body.
        if let Some(id) = map_get(&coord.body_makeup, "nailInfo")
            .and_then(|n| map_get(n, "ID"))
            .and_then(Value::as_i64)
        {
            let part = Part::Body;
            items.hand_nails = load_item(
                &mut loader,
                &mut scene,
                install,
                category::BO_NAIL,
                id as i32,
                top,
                part,
                &all,
                hips,
            )
            .map(|nails| nails.root);
            let gloves = items.clothes.iter().find(|g| usize::from(g.slot) == GLOVES);
            if let (Some(nails), true) = (
                items.hand_nails,
                gloves.is_some_and(|g| g.row.int(key::NAIL_HIDE) == Some(1)),
            ) {
                rig.add_under(GLOVES, nails);
            }
        }
        for item in &worn {
            super::bone_cloth::settle_lengths(&mut scene, &game.assets, item);
        }
        let slots = parts_of(&coord.accessory);
        let mut list = Vec::new();
        for (slot, acc) in slots.iter().enumerate().filter(|_| opts.accessories) {
            if let Some((parts, item)) = accessory(
                &mut loader,
                &mut scene,
                install,
                slot,
                acc,
                &all,
                hips,
                &mut strands,
                &mut physics,
            ) {
                items.accessories.extend(parts);
                list.push(item);
            }
        }
        let tied = wear::tied(slots, &rig);
        accessories = crate::accessories::Accessories::new(list, tied, opts.outdoor_shoes as u8, slots.len());
    }
    face.skins = materials::apply(
        &mut loader,
        &mut scene,
        install,
        card,
        card.coordinates.get(outfit),
        &items,
    );
    if let Some(look) = &mut face.aicomi {
        look.keep_places(&scene);
    }
    // Many garments are stored with liquid on them.
    crate::siru::dress(&mut scene, &[0; crate::siru::PARTS], &rig.liquid_renderers());
    hide_unshown(&mut scene, male);
    // Every piece starts fully on, as Koikatsu's do.
    let dressed = [crate::clothes_state::ON; crate::clothes_state::KINDS];
    rig.add_masked(&scene);
    rig.apply(&mut scene, &dressed);
    for (item, shown) in accessories.list.iter().zip(accessories.defaults(&dressed)) {
        scene.nodes[item.root].active = shown;
    }
    face.show(&mut scene, None);
    fill_uvs(&mut scene);

    let warnings = std::mem::take(&mut loader.warnings);
    let skeleton: std::collections::HashSet<usize> = scene
        .subtree(body_root)
        .into_iter()
        .chain(scene.subtree(head_bone.root))
        .collect();
    let mut bones = scene.name_map(top);
    bones.retain(|_, n| skeleton.contains(n));
    let loaded: Vec<_> = scene.nodes.iter().map(|n| n.local).collect();
    let ik_rig = ik
        .as_ref()
        .and_then(|s| crate::ik::Rig::new(s, &scene, &loaded, anim.root, top));
    let mut character = Character::from_parts(scene, top, anim.root, bones, warnings);
    character.ik = ik;
    character.ik_rig = ik_rig;
    character.finish = crate::build::Finish::ToneCurve;
    character.clothes = rig;
    character.accessories = accessories;
    character.sliders = shape::common(&shape);
    character.shaft = {
        let (world, _) = character.scene.world();
        let named = crate::better_penetration::bones_by_name(&character.scene, top);
        crate::better_penetration::Shaft::find(&character.scene, &world, |n| named.get(n).copied())
    };
    character.parameters = crate::motion::Parameters {
        height: slider(HEIGHT),
        breast: slider(BUST_SIZE),
        options: None,
        other: None,
    };
    character.face = Some(face);
    character.gaze = gaze;
    character.physics = physics;
    character.physics.start(&mut character.scene);
    if let Some((waist, rows)) = strands.skirt(&character.scene) {
        let physics = &mut character.physics;
        physics.fit_joints(&character.scene, &character.bones, waist, &rows);
        physics.solve_skirts_on_gpu(opts.skirts_on_gpu);
    }
    character.strands = Some(strands);
    character.set_advanced_skirts(opts.advanced_skirts);
    character.helpers = super::rig::Driven::find(&character.scene, anim.root);
    // The neck's script turns the neck and head after the animation.
    character.neck = anim
        .scripts
        .iter()
        .find_map(|(_, script)| crate::neck::NeckLook::read(&game.assets, script, &anim.transform_nodes));
    let pattern = |key: &str| map_get(&card.status, key).and_then(Value::as_i64).unwrap_or(0) as i32;
    character.look_patterns = [pattern("eyesLookPtn"), pattern("neckLookPtn")];
    if let Some(heel) = crate::sole::heel(&character.scene, &shoes) {
        let config = Config::load(&game.assets.index.game_dir);
        let holder = character.scene.nodes[body_root].parent.unwrap_or(anim.root);
        let worn = Heels::wear(&mut character.scene, &character.bones, holder, heel, &config, &shoes);
        character.heels = worn.ok();
    }
    character.physics.settle(
        &mut character.scene,
        crate::physics::SETTLE_FRAMES,
        crate::physics::FRAME_TIME,
    );
    Ok(character)
}

/// `BodyShapeIdx`.
const HEIGHT: usize = 0;
const BUST_SIZE: usize = 3;

/// Unity hands a shader the first texture coordinates where the mesh lacks
/// the set it asks for: AC/eyelid reads the second set, and the eyelids'
/// mesh has only the first.
fn fill_uvs(scene: &mut Scene) {
    for r in &mut scene.renderers {
        if r.mesh.uv[0].is_empty() || r.mesh.uv.iter().all(|uv| !uv.is_empty()) {
            continue;
        }
        let [first, rest @ ..] = &mut std::sync::Arc::make_mut(&mut r.mesh).uv;
        for uv in rest.iter_mut().filter(|uv| uv.is_empty()) {
            uv.clone_from(first);
        }
    }
}

/// Renderers the game keeps switched off on a character as the maker shows
/// it (read from the renderers of a capture's `dump`): the male parts, the
/// condom, the mosaic, the silhouettes (layer 7, which the maker's camera
/// does not draw) and the second set of teeth (`doubleTooth` off). The body's
/// own tongue, the tears and the gag eyes are the face's to show.
fn hide_unshown(scene: &mut Scene, male: bool) {
    const OFF: [&str; 6] = ["o_gomu", "mnpa", "mnpb", "cf_O_canine", "o_dan_f", "o_dankon"];
    // A male's own are for the clothes states to show.
    let off = &OFF[..if male { 4 } else { 6 }];
    for r in &mut scene.renderers {
        let own = matches!(r.part, Part::Body | Part::Head);
        if own && (off.contains(&r.name.as_str()) || r.name.starts_with("n_")) {
            r.enabled = false;
        }
    }
}

/// `ChaAccessoryDefine.AccessoryParentKey`, by value (from the game's
/// interop assembly); 0 is none and 1 the root bone.
const PARENT_KEYS: [&str; 56] = [
    "",
    "",
    "a_n_hair_pony",
    "a_n_hair_twin_L",
    "a_n_hair_twin_R",
    "a_n_hair_pin",
    "a_n_hair_pin_R",
    "a_n_headtop",
    "a_n_head",
    "a_n_headflont",
    "a_n_headside",
    "a_n_earrings_L",
    "a_n_earrings_R",
    "a_n_megane",
    "a_n_nose",
    "a_n_mouth",
    "a_n_neck",
    "a_n_bust_f",
    "a_n_bust",
    "a_n_nip_L",
    "a_n_nip_R",
    "a_n_back",
    "a_n_back_L",
    "a_n_back_R",
    "a_n_waist",
    "a_n_waist_f",
    "a_n_waist_b",
    "a_n_waist_L",
    "a_n_waist_R",
    "a_n_leg_L",
    "a_n_knee_L",
    "a_n_ankle_L",
    "a_n_heel_L",
    "a_n_leg_R",
    "a_n_knee_R",
    "a_n_ankle_R",
    "a_n_heel_R",
    "a_n_shoulder_L",
    "a_n_arm_L",
    "a_n_elbo_L",
    "a_n_wrist_L",
    "a_n_shoulder_R",
    "a_n_arm_R",
    "a_n_elbo_R",
    "a_n_wrist_R",
    "a_n_hand_L",
    "a_n_ind_L",
    "a_n_mid_L",
    "a_n_ring_L",
    "a_n_hand_R",
    "a_n_ind_R",
    "a_n_mid_R",
    "a_n_ring_R",
    "a_n_dan",
    "a_n_kokan",
    "a_n_ana",
];

/// One accessory slot (`HumanDataAccessory.PartsInfo`): the item of its
/// category, hung on its parent point, moved by the slot's two corrections
/// on the prefab's `N_move` and `N_move2`, as Koikatsu's accessories are.
#[allow(clippy::too_many_arguments)]
fn accessory(
    loader: &mut Loader,
    scene: &mut Scene,
    install: &Install,
    slot: usize,
    acc: &Value,
    bones: &HashMap<String, usize>,
    hips: Option<usize>,
    strands: &mut super::bone_cloth::Strands,
    physics: &mut crate::physics::Physics,
) -> Option<(Option<materials::AccessoryParts>, crate::accessories::Accessory)> {
    let int = |k: &str| map_get(acc, k).and_then(Value::as_i64).unwrap_or(0) as i32;
    let (cat, id) = (int("type"), int("id"));
    if cat == category::AO_NONE || cat == 0 {
        return None;
    }
    let Some(row) = install.lists.get(cat, id) else {
        loader.warn(format!(
            "accessory {slot}: item {id} of category {cat} is not in the lists"
        ));
        return None;
    };
    let (ab, data) = prefab(row)?;
    let inst = match loader.load_prefab(scene, ab, data, None, None, Part::Accessory(slot as u16)) {
        Ok(inst) => inst,
        Err(e) => {
            loader.warn(format!("accessory {slot}: {e:#}"));
            return None;
        }
    };
    let parts = materials::AccessoryParts::read(slot as u16, &loader.game.assets, &inst);
    let key = PARENT_KEYS
        .get(int("parentKeyType") as usize)
        .copied()
        .filter(|k| !k.is_empty())
        .or_else(|| row.get(key::PARENT));
    match key.and_then(|k| bones.get(k)) {
        Some(&p) => scene.set_parent(inst.root, Some(p)),
        None => loader.warn(format!("accessory {slot}: no parent point {key:?}")),
    }
    if scene.find(inst.root, "cf_j_root").is_some() {
        assign_weights(scene, &inst, bones, "cf_j_root", hips);
    }
    // `addMove`: a [2, 3] array of position, rotation and scale, stored as
    // its sizes and the six vectors in a row; positions in hundredths as
    // Koikatsu's.
    let moves = map_get(acc, "addMove")
        .and_then(Value::as_array)
        .and_then(|a| a.get(2))
        .and_then(Value::as_array)
        .cloned()
        .unwrap_or_default();
    let v3 = |i: usize| -> Option<glam::Vec3> {
        let a = moves.get(i)?.as_array()?;
        let f = |j: usize| a.get(j).and_then(Value::as_f64).unwrap_or(0.0) as f32;
        Some(glam::Vec3::new(f(0), f(1), f(2)))
    };
    for (k, name) in ["N_move", "N_move2"].iter().enumerate() {
        let (Some(node), Some(p), Some(r), Some(s)) =
            (scene.find(inst.root, name), v3(k * 3), v3(k * 3 + 1), v3(k * 3 + 2))
        else {
            continue;
        };
        let local = &mut scene.nodes[node].local;
        local.pos = p * 0.01;
        local.rot = crate::scene::euler_deg(r.x, r.y, r.z);
        local.scale = s;
    }
    let game = loader.game;
    strands.read(scene, &game.assets, &inst, Belongs::Accessory, None);
    let shake = map_get(acc, "noShake").and_then(Value::as_bool) != Some(true);
    dynamic_bones::read(physics, scene, &game.assets, &inst, Belongs::Accessory, None, shake);
    super::bone_cloth::settle_lengths(scene, &game.assets, &inst);
    let item = crate::accessories::Accessory {
        slot,
        name: crate::names::english(row.get(key::NAME).unwrap_or_default()).to_owned(),
        root: inst.root,
    };
    Some((parts, item))
}

/// Loads a list item's prefab and rebinds its skinned meshes.
#[allow(clippy::too_many_arguments)]
fn load_item(
    loader: &mut Loader,
    scene: &mut Scene,
    install: &Install,
    cat: i32,
    id: i32,
    parent: usize,
    part: Part,
    bones: &HashMap<String, usize>,
    hips: Option<usize>,
) -> Option<Instance> {
    let Some(row) = install.lists.get(cat, id) else {
        loader.warn(format!("item {id} of category {cat} is not in the lists"));
        return None;
    };
    let (ab, data) = prefab(row)?;
    match loader.load_prefab(scene, ab, data, None, Some(parent), part) {
        Ok(inst) => {
            // The game leaves hair on its own bones (`copyWeights` 0).
            if matches!(part, Part::Hair(_)) {
                return Some(inst);
            }
            let top_bone = if scene.find(inst.root, "cf_j_root").is_some() {
                "cf_j_root"
            } else {
                "cf_J_N_FaceRoot"
            };
            assign_weights(scene, &inst, bones, top_bone, hips);
            Some(inst)
        }
        Err(e) => {
            loader.warn(format!("{ab} {data}: {e:#}"));
            None
        }
    }
}
