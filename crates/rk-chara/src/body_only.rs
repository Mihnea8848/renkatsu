// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: GPL-3.0-or-later

//! Replacing a character's body and face while it keeps its clothes, as
//! KK_StudioCharaOnlyLoadBody does (`Model.OnButtonClick`).
//!
//! The plugin loads the new card into the character with
//! `ChaFile.LoadFileLimited(face, body, hair, parameter, coordinate:
//! false)`: the face, body, hair and who she is come from the new card,
//! every outfit (clothes and accessories, MoreAccessories' slots too) and
//! the status stay. Of the plugins' data, the ids of its
//! `ExtendedDataToCopy` setting come from the new card and the rest stay;
//! two of them are merged (`LoadExtendedData`):
//!
//! - Sideloader's resolver records: the old card's for the outfits, the new
//!   card's for the face, body, hair and makeup.
//! - ABMX: the new card's modifiers that every outfit shares, and the old
//!   card's per-outfit ones whose bone the new card does not name.

use rk_card::{Card, PluginData, Value};

/// The plugin's default `ExtendedDataToCopy`, less the two it merges.
const COPIED: [&str; 4] = [
    "KSOX",
    "com.jim60105.kk.charaoverlaysbasedoncoordinate",
    "com.deathweasel.bepinex.uncensorselector",
    "marco.authordata",
];

/// The card a character becomes when `body` replaces only the body and
/// face of `outfits`.
pub fn body_only(body: &Card, outfits: &Card) -> Card {
    let mut out = outfits.clone();
    out.face = body.face.clone();
    out.body = body.body.clone();
    out.hair = body.hair.clone();
    out.parameter = body.parameter.clone();
    out.face_png = body.face_png.clone();
    for key in COPIED {
        match body.ext.get(key) {
            Some(data) => out.ext.insert(key.to_string(), data.clone()),
            None => out.ext.remove(key),
        };
    }
    let resolver = rk_vfs::items::RESOLVER_KEY;
    match merge_resolver(body.ext.get(resolver), outfits.ext.get(resolver)) {
        Some(data) => out.ext.insert(resolver.to_string(), data),
        None => out.ext.remove(resolver),
    };
    match merge_abmx(body.ext.get(crate::abmx::KEY), outfits.ext.get(crate::abmx::KEY)) {
        Some(data) => out.ext.insert(crate::abmx::KEY.to_string(), data),
        None => out.ext.remove(crate::abmx::KEY),
    };
    out
}

/// The resolver's records of `data`, each with whether it belongs to an
/// outfit. The plugin sorts by category; the outfits' properties are the
/// ones named `outfitN.` (clothes and accessories), the rest are the
/// face's, body's, hair's and makeup's.
fn records(data: Option<&PluginData>) -> Vec<(Value, bool)> {
    let Some(Value::Array(items)) = data.and_then(|d| d.data.get("info")) else {
        return Vec::new();
    };
    items
        .iter()
        .map(|item| {
            let decoded = match item {
                Value::Binary(b) => rmpv::decode::read_value(&mut &b[..]).ok(),
                other => Some(other.clone()),
            };
            let outfit = decoded
                .as_ref()
                .and_then(|v| rk_card::map_get(v, "Property"))
                .and_then(Value::as_str)
                .is_some_and(|p| p.trim().starts_with("outfit"));
            (item.clone(), outfit)
        })
        .collect()
}

fn merge_resolver(body: Option<&PluginData>, outfits: Option<&PluginData>) -> Option<PluginData> {
    let kept: Vec<Value> = records(outfits)
        .into_iter()
        .filter(|(_, outfit)| *outfit)
        .chain(records(body).into_iter().filter(|(_, outfit)| !*outfit))
        .map(|(v, _)| v)
        .collect();
    if kept.is_empty() {
        return None;
    }
    let mut data = body.or(outfits).cloned().unwrap_or_default();
    data.data.clear();
    data.data.insert("info".into(), Value::Array(kept));
    Some(data)
}

/// ABMX's bone entries as `[name, modifiers, location]` lists.
pub(crate) fn bone_entries(data: Option<&PluginData>) -> Vec<Value> {
    match data.and_then(|d| d.lz4("boneData")) {
        Some(Value::Array(items)) => items,
        // The oldest layout: one modifier per bone, shared by the outfits.
        Some(Value::Map(entries)) => entries
            .into_iter()
            .map(|(k, v)| Value::Array(vec![k, Value::Array(vec![v])]))
            .collect(),
        _ => Vec::new(),
    }
}

/// Whether an entry holds one modifier per outfit
/// (`BoneModifier.IsCoordinateSpecific`).
fn per_outfit(entry: &Value) -> bool {
    entry
        .as_array()
        .and_then(|a| a.get(1))
        .and_then(Value::as_array)
        .is_some_and(|m| m.len() > 1)
}

fn bone_of(entry: &Value) -> Option<(&str, i64)> {
    let a = entry.as_array()?;
    Some((a.first()?.as_str()?, a.get(2).and_then(Value::as_i64).unwrap_or(0)))
}

fn merge_abmx(body: Option<&PluginData>, outfits: Option<&PluginData>) -> Option<PluginData> {
    // The new card's per-outfit modifiers are cleared, its shared ones kept.
    let mut kept: Vec<Value> = bone_entries(body).into_iter().filter(|e| !per_outfit(e)).collect();
    for old in bone_entries(outfits).into_iter().filter(per_outfit) {
        let taken = kept
            .iter()
            .any(|e| bone_of(e).map(|b| b.0) == bone_of(&old).map(|b| b.0));
        if !taken {
            kept.push(old);
        }
    }
    if kept.is_empty() {
        return None;
    }
    let mut bytes = Vec::new();
    rmpv::encode::write_value(&mut bytes, &Value::Array(kept)).ok()?;
    let mut data = body.or(outfits).cloned().unwrap_or_default();
    data.data.insert("boneData".into(), Value::Binary(bytes));
    Some(data)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn record(property: &str) -> Value {
        let mut bytes = Vec::new();
        let v = Value::Map(vec![("Property".into(), property.into())]);
        rmpv::encode::write_value(&mut bytes, &v).unwrap();
        Value::Binary(bytes)
    }

    fn resolver(props: &[&str]) -> PluginData {
        let mut p = PluginData::default();
        p.data
            .insert("info".into(), Value::Array(props.iter().map(|p| record(p)).collect()));
        p
    }

    fn abmx(entries: Vec<Value>) -> PluginData {
        let mut bytes = Vec::new();
        rmpv::encode::write_value(&mut bytes, &Value::Array(entries)).unwrap();
        let mut p = PluginData::default();
        p.data.insert("boneData".into(), Value::Binary(bytes));
        p
    }

    fn entry(bone: &str, outfits: usize) -> Value {
        let m = Value::Array(vec![Value::Array(vec![1.0.into(), 1.0.into(), 1.0.into()]), 1.0.into()]);
        Value::Array(vec![bone.into(), Value::Array(vec![m; outfits]), 1.into()])
    }

    fn names(data: &PluginData) -> Vec<String> {
        bone_entries(Some(data))
            .iter()
            .filter_map(|e| bone_of(e).map(|b| format!("{}{}", b.0, if per_outfit(e) { "*" } else { "" })))
            .collect()
    }

    #[test]
    fn resolver_records_follow_what_each_card_gives() {
        let body = resolver(&["ChaFileBody.SkinID", "outfit0.ChaFileClothes.ClothesTop"]);
        let outfits = resolver(&["ChaFileFace.HeadID", "outfit1.accessory3.ChaFileAccessory.PartsInfo.id"]);
        let merged = merge_resolver(Some(&body), Some(&outfits)).unwrap();
        let props: Vec<bool> = records(Some(&merged)).iter().map(|(_, o)| *o).collect();
        assert_eq!(props, vec![true, false]);
        assert_eq!(
            merged.data["info"].as_array().unwrap()[0],
            record("outfit1.accessory3.ChaFileAccessory.PartsInfo.id")
        );
        assert_eq!(merged.data["info"].as_array().unwrap()[1], record("ChaFileBody.SkinID"));
    }

    #[test]
    fn abmx_keeps_the_new_body_and_the_old_outfits() {
        let body = abmx(vec![
            entry("cf_J_Spine01", 1),
            entry("cf_J_Hand_L", 7),
            entry("cf_J_Neck", 1),
        ]);
        let outfits = abmx(vec![
            entry("cf_J_Foot_L", 7),
            entry("cf_J_Neck", 7),
            entry("cf_J_Head", 1),
        ]);
        let merged = merge_abmx(Some(&body), Some(&outfits)).unwrap();
        assert_eq!(names(&merged), vec!["cf_J_Spine01", "cf_J_Neck", "cf_J_Foot_L*"]);
        // What ABMX reads from it.
        let mut ext = rk_card::ExtData::new();
        ext.insert(crate::abmx::KEY.into(), merged);
        assert_eq!(crate::abmx::read(&ext).len(), 3);
    }
}
