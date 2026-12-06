// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `rk outfit`: puts an outfit file on a card's outfit and prints what the
//! outfit holds then, game data and each plugin's, as Renkatsu reads it.

use anyhow::{Context, Result};
use rk_card::{Card, CoordinateFile};
use rk_chara::coordinate_file::{self as cf, Load, Parts, Slots};
use serde_json::json;
use std::path::Path;

#[allow(clippy::too_many_arguments)]
pub fn run(
    card_path: &Path,
    file_path: &Path,
    outfit: usize,
    clothes: Option<Vec<usize>>,
    slots: Option<Vec<usize>>,
    no_accessories: bool,
    add: bool,
    keep_hair: bool,
) -> Result<()> {
    let mut card = Card::load(card_path).with_context(|| format!("loading {}", card_path.display()))?;
    let file = CoordinateFile::load(file_path).with_context(|| format!("loading {}", file_path.display()))?;
    let mut parts = Parts::whole();
    if let Some(kinds) = clothes {
        parts.clothes = std::array::from_fn(|k| kinds.contains(&k));
    }
    parts.accessories = match (no_accessories, slots) {
        (true, _) => Slots::None,
        (false, Some(s)) => Slots::Some(s),
        (false, None) => Slots::All,
    };
    parts.add = add;
    parts.keep_hair = keep_hair;
    let before = summary(&card, outfit);
    let game = if keep_hair {
        Some(rk_vfs::Game::open_user(&[])?)
    } else {
        None
    };
    let load = Load {
        file: &file,
        outfit,
        parts,
    };
    cf::apply(&mut card, &[load], &mut |card, outfit, slot| {
        game.as_ref()
            .is_some_and(|g| cf::is_hair_accessory(g, card, outfit, slot))
    });
    let out = json!({
        "file": file.name,
        "outfit": outfit,
        "before": before,
        "after": summary(&card, outfit),
    });
    println!("{}", serde_json::to_string_pretty(&out)?);
    Ok(())
}

fn summary(card: &Card, outfit: usize) -> serde_json::Value {
    let Some(co) = card.coordinates.get(outfit) else {
        return json!(null);
    };
    let ext = &card.ext;
    let accessories: Vec<_> = cf::outfit_accessories(card, outfit)
        .iter()
        .enumerate()
        .filter(|(_, a)| !a.is_empty())
        .map(|(i, a)| json!([i, a.kind, a.id]))
        .collect();
    let base = rk_chara::pushup::BodyData::from_body(
        &card.body.shape_value_body,
        card.body.bust_softness,
        card.body.bust_weight,
    );
    let prefix = format!("outfit{outfit}.");
    let records: Vec<String> = rk_vfs::items::resolve_infos(ext)
        .into_keys()
        .filter(|p| p.starts_with(&prefix))
        .collect::<std::collections::BTreeSet<_>>()
        .into_iter()
        .collect();
    let mut overlays: Vec<String> = rk_chara::overlays::clothes(ext, outfit).into_keys().collect();
    overlays.sort();
    let mut hair: Vec<usize> = rk_chara::hair_accessories::for_outfit(ext, outfit)
        .into_keys()
        .collect();
    hair.sort_unstable();
    let states = rk_chara::accessory_states::coordinate(ext, outfit, card.coordinates.len());
    json!({
        "clothes": co.clothes.parts.iter().map(|p| p.id).collect::<Vec<_>>(),
        "subParts": co.clothes.sub_parts_id,
        "accessories": accessories,
        "makeup": co.enable_makeup,
        "resolver": records,
        "kcox": overlays,
        "hairAccessories": hair,
        "dynamicBoneEditor": rk_chara::dynamic_bone_editor::for_outfit(ext, outfit).iter().map(|e| e.slot).collect::<Vec<_>>(),
        "dbde": rk_chara::dbde::for_outfit(ext, outfit).iter().map(|e| e.slot).collect::<Vec<_>>(),
        "clothingUnlocked": rk_chara::clothing_unlocker::unlocked(ext, outfit),
        "pushup": rk_chara::pushup::for_outfit(ext, outfit, &base).map(|o| json!({"bra": o.bra.enable, "top": o.top.enable})),
        "blendShapes": rk_chara::clothing_blend_shape::read(ext).iter().filter(|e| e.coordinate == outfit as i64).count(),
        "abmxPerOutfit": rk_chara::abmx::read(ext).iter().filter(|m| m.per_outfit.len() > 1).count(),
        "accessoryStates": states.slots.iter().map(|(s, d)| json!([s, d.binding])).collect::<Vec<_>>(),
        "materialEditor": material_editor_counts(card, outfit),
    })
}

/// MaterialEditor's entries of the outfit, per list.
fn material_editor_counts(card: &Card, outfit: usize) -> serde_json::Value {
    let Some(plugin) = card.ext.get(rk_chara::material_editor::KEY) else {
        return json!(null);
    };
    let mut out = serde_json::Map::new();
    for key in plugin.data.keys() {
        let Some(rk_card::Value::Array(list)) = plugin.nested(key).filter(|_| key.ends_with("List")) else {
            continue;
        };
        let n = list
            .iter()
            .filter(|e| {
                let int = |k| rk_card::map_get(e, k).and_then(rk_card::Value::as_i64);
                matches!(int("ObjectType"), Some(1 | 2)) && int("CoordinateIndex") == Some(outfit as i64)
            })
            .count();
        out.insert(key.clone(), json!(n));
    }
    serde_json::Value::Object(out)
}
