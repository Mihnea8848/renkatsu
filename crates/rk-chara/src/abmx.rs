// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: GPL-3.0-or-later

//! Bone modifiers saved by the ABMX plugin: per-bone scale, length, offset
//! and rotation applied on top of the slider result.

use crate::scene::{euler_deg, Scene};
use glam::Vec3;
use rk_card::{ExtData, Value};
use std::collections::HashMap;

pub const KEY: &str = "KKABMPlugin.ABMData";

#[derive(Debug, Clone, Copy)]
pub struct Modifier {
    pub scale: Vec3,
    pub length: f32,
    pub position: Vec3,
    pub rotation: Vec3,
}

#[derive(Debug, Clone)]
pub struct BoneModifier {
    pub bone: String,
    /// One entry shared by every outfit, or one per outfit.
    pub per_outfit: Vec<Modifier>,
    /// 0 unknown, 1 body, 10 and up: accessory slot + 10.
    pub location: i64,
}

impl BoneModifier {
    /// The entry for `outfit`: the shared one, or that outfit's own.
    pub fn for_outfit(&self, outfit: usize) -> Option<&Modifier> {
        if self.per_outfit.len() == 1 {
            self.per_outfit.first()
        } else {
            self.per_outfit.get(outfit)
        }
    }
}

/// Whether a body modifier changes the scale of `bone` in `outfit`
/// (`BoneModifierData.HasScale`).
pub fn scales(mods: &[BoneModifier], outfit: usize, bone: &str) -> bool {
    mods.iter()
        .filter(|m| m.location < 10 && m.bone == bone)
        .filter_map(|m| m.for_outfit(outfit))
        .any(|d| d.scale != Vec3::ONE)
}

fn vec3(v: &Value) -> Option<Vec3> {
    let a = v.as_array()?;
    Some(Vec3::new(
        a.first()?.as_f64()? as f32,
        a.get(1)?.as_f64()? as f32,
        a.get(2)?.as_f64()? as f32,
    ))
}

fn modifier(v: &Value) -> Option<Modifier> {
    let a = v.as_array()?;
    Some(Modifier {
        scale: vec3(a.first()?)?,
        length: a.get(1)?.as_f64()? as f32,
        position: a.get(2).and_then(vec3).unwrap_or(Vec3::ZERO),
        rotation: a.get(3).and_then(vec3).unwrap_or(Vec3::ZERO),
    })
}

/// Reads the modifiers stored in a card.
pub fn read(ext: &ExtData) -> Vec<BoneModifier> {
    let Some(plugin) = ext.get(KEY) else { return Vec::new() };
    let Some(data) = plugin.lz4("boneData") else {
        return Vec::new();
    };
    let mut out = Vec::new();
    match data {
        // List of [name, modifiers] with an optional location.
        Value::Array(items) => {
            for item in items {
                let Some(a) = item.as_array() else { continue };
                let (Some(name), Some(mods)) = (a.first().and_then(Value::as_str), a.get(1).and_then(Value::as_array))
                else {
                    continue;
                };
                out.push(BoneModifier {
                    bone: name.to_string(),
                    per_outfit: mods.iter().filter_map(modifier).collect(),
                    location: a.get(2).and_then(Value::as_i64).unwrap_or(0),
                });
            }
        }
        // Oldest layout: map of bone name to a single modifier.
        Value::Map(entries) => {
            for (k, v) in entries {
                if let (Some(name), Some(m)) = (k.as_str(), modifier(&v)) {
                    out.push(BoneModifier {
                        bone: name.to_string(),
                        per_outfit: vec![m],
                        location: 0,
                    });
                }
            }
        }
        _ => {}
    }
    out
}

/// Applies modifiers to the bones in `bones` (and, for accessory-scoped
/// ones, to the nodes of that accessory), using each bone's current local
/// transform as the baseline.
pub fn apply(
    scene: &mut Scene,
    mods: &[BoneModifier],
    outfit: usize,
    bones: &HashMap<String, usize>,
    accessories: &HashMap<usize, HashMap<String, usize>>,
) {
    for m in mods {
        let Some(data) = m.for_outfit(outfit) else { continue };
        let node = if m.location >= 10 {
            accessories
                .get(&((m.location - 10) as usize))
                .and_then(|a| a.get(&m.bone))
        } else {
            bones.get(&m.bone)
        };
        let Some(&node) = node else { continue };
        let local = &mut scene.nodes[node].local;
        local.scale *= data.scale;
        if data.rotation != Vec3::ZERO {
            local.rot *= euler_deg(data.rotation.x, data.rotation.y, data.rotation.z);
        }
        local.pos = local.pos * data.length + data.position;
    }
}

fn mods_of(e: &mut Value) -> Option<&mut Vec<Value>> {
    match e {
        Value::Array(a) => match a.get_mut(1) {
            Some(Value::Array(mods)) => Some(mods),
            _ => None,
        },
        _ => None,
    }
}

/// A modifier that changes nothing (`BoneModifierData.Clear`).
fn cleared() -> Value {
    let v3 = |x: f64| Value::Array(vec![x.into(), x.into(), x.into()]);
    Value::Array(vec![v3(1.0), 1.0.into(), v3(0.0), v3(0.0)])
}

/// An outfit file's modifiers into outfit `m.outfit`, as
/// `BoneController.OnCoordinateBeingLoaded` does: the outfit's entry of
/// every per-outfit modifier is cleared, then each of the file's modifiers
/// is made per-outfit (`MakeCoordinateSpecific`, copying its shared value
/// to every outfit) and given the file's value for this outfit. Modifiers
/// every outfit shares and the file does not name stay.
pub fn set_outfit(card: &mut ExtData, file: &ExtData, m: &crate::coordinate_file::Merge) {
    let theirs = crate::body_only::bone_entries(file.get(KEY));
    let mut ours = crate::body_only::bone_entries(card.get(KEY));
    if theirs.is_empty() && ours.is_empty() {
        return;
    }
    let key = |e: &Value| -> Option<(String, i64)> {
        let a = e.as_array()?;
        Some((
            a.first()?.as_str()?.to_owned(),
            a.get(2).and_then(Value::as_i64).unwrap_or(0),
        ))
    };
    for e in &mut ours {
        if let Some(mods) = mods_of(e).filter(|mods| mods.len() > 1) {
            if let Some(slot) = mods.get_mut(m.outfit) {
                *slot = cleared();
            }
        }
    }
    let count = m.outfits.max(m.outfit + 1);
    for e in theirs {
        let (Some((bone, location)), Some(value)) = (
            key(&e),
            e.as_array()
                .and_then(|a| a.get(1))
                .and_then(Value::as_array)
                .and_then(|m| m.first())
                .cloned(),
        ) else {
            continue;
        };
        let at = match ours
            .iter()
            .position(|o| key(o).as_ref() == Some(&(bone.clone(), location)))
        {
            Some(at) => at,
            None => {
                ours.push(Value::Array(vec![
                    bone.as_str().into(),
                    Value::Array(vec![cleared()]),
                    location.into(),
                ]));
                ours.len() - 1
            }
        };
        if let Some(mods) = mods_of(&mut ours[at]) {
            if mods.len() <= 1 {
                let shared = mods.first().cloned().unwrap_or_else(cleared);
                *mods = vec![shared; count];
            }
            if mods.len() <= m.outfit {
                mods.resize(m.outfit + 1, cleared());
            }
            mods[m.outfit] = value;
        }
    }
    let version = crate::coordinate_file::version_of(file, KEY, 3).max(card.get(KEY).map_or(0, |p| p.version));
    let data = card.entry(KEY.into()).or_insert_with(|| rk_card::PluginData {
        version,
        ..Default::default()
    });
    data.data
        .insert("boneData".into(), crate::coordinate_file::encode(&Value::Array(ours)));
}

#[cfg(test)]
mod outfit_tests {
    use super::*;
    use crate::coordinate_file::{encode, Merge};
    use rk_card::PluginData;

    fn modifier(scale: f64) -> Value {
        let v3 = |x: f64| Value::Array(vec![x.into(), x.into(), x.into()]);
        Value::Array(vec![v3(scale), 1.0.into(), v3(0.0), v3(0.0)])
    }

    fn ext(version: i64, data: Value) -> ExtData {
        let mut p = PluginData {
            version,
            ..Default::default()
        };
        p.data.insert("boneData".into(), encode(&data));
        let mut ext = ExtData::new();
        ext.insert(KEY.into(), p);
        ext
    }

    fn entry(bone: &str, mods: Vec<Value>) -> Value {
        Value::Array(vec![bone.into(), Value::Array(mods), 1.into()])
    }

    fn scale(mods: &[BoneModifier], bone: &str, outfit: usize) -> f32 {
        mods.iter()
            .find(|m| m.bone == bone)
            .unwrap()
            .for_outfit(outfit)
            .unwrap()
            .scale
            .x
    }

    #[test]
    fn the_files_modifiers_take_the_outfit() {
        let card = ext(
            3,
            Value::Array(vec![
                entry("cf_J_Neck", vec![modifier(2.0)]),
                entry("cf_J_Hand_L", vec![modifier(3.0), modifier(4.0), modifier(5.0)]),
                entry("cf_J_Foot_L", vec![modifier(6.0)]),
            ]),
        );
        // A version 3 file: a list with one modifier each.
        let file = ext(
            3,
            Value::Array(vec![
                entry("cf_J_Neck", vec![modifier(9.0)]),
                entry("cf_J_Head", vec![modifier(8.0)]),
            ]),
        );
        let m = Merge {
            outfit: 1,
            outfits: 3,
            whole: true,
            clothes: [true; 9],
            moves: vec![],
        };
        let mut merged = card.clone();
        set_outfit(&mut merged, &file, &m);
        let mods = read(&merged);
        // Shared before, per outfit now: the others keep the old value.
        assert_eq!(scale(&mods, "cf_J_Neck", 0), 2.0);
        assert_eq!(scale(&mods, "cf_J_Neck", 1), 9.0);
        assert_eq!(scale(&mods, "cf_J_Neck", 2), 2.0);
        // A per-outfit modifier the file does not name is cleared there.
        assert_eq!(scale(&mods, "cf_J_Hand_L", 1), 1.0);
        assert_eq!(scale(&mods, "cf_J_Hand_L", 2), 5.0);
        // Shared and not named: stays.
        assert_eq!(scale(&mods, "cf_J_Foot_L", 1), 6.0);
        // New in the file: only this outfit has it.
        assert_eq!(scale(&mods, "cf_J_Head", 1), 8.0);
        assert_eq!(scale(&mods, "cf_J_Head", 0), 1.0);

        // A version 2 file: bone name to one modifier.
        let old = ext(2, Value::Map(vec![("cf_J_Neck".into(), modifier(7.0))]));
        let mut merged = card;
        set_outfit(&mut merged, &old, &m);
        let mods = read(&merged);
        assert!(mods.iter().any(|b| b.bone == "cf_J_Neck" && b.location == 0));
        assert_eq!(
            mods.iter()
                .find(|b| b.bone == "cf_J_Neck" && b.location == 0)
                .unwrap()
                .for_outfit(1)
                .unwrap()
                .scale
                .x,
            7.0
        );
    }
}
