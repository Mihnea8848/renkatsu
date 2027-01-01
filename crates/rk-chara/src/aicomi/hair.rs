// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Where the card puts each strand of a hair part.
//!
//! A hair prefab's `ChaCustomHairComponent` names its strands (`boneInfo`),
//! and its `Update` places each one between two ends:
//! `localPosition = Lerp(posMin, posMax, moveRate)` and
//! `localEulerAngles = Lerp(rotMin, rotMax, rotRate)`, axis by axis. The
//! rates are the card's (`dictBundle`) while its `bundleId` is the hair worn
//! and it has one entry per strand; otherwise `HumanHair.ChangeHair` takes
//! the ones that give `basePos` and `baseRot`.

use crate::scene::{euler_deg, Instance, Scene};
use glam::Vec3;
use rk_card::{map_get, Value};
use rk_unityfs::{UObject, UValue};
use rk_vfs::Assets;

/// Places the strands of the hair `inst`, worn as `part` of the card's
/// `HumanDataHair.parts`.
pub fn place_strands(scene: &mut Scene, assets: &Assets, inst: &Instance, part: &Value) {
    for (_, script) in &inst.scripts {
        let Ok(obj) = script.read() else { continue };
        let Some(strands) = obj.get("boneInfo").and_then(UValue::as_array) else {
            continue;
        };
        let saved = saved_rates(part, strands.len());
        for (i, strand) in strands.iter().filter_map(UValue::as_object).enumerate() {
            let Some(node) = strand
                .get("trfCorrect")
                .and_then(UValue::as_pptr)
                .and_then(|p| assets.deref(&script.file, p))
                .and_then(|t| inst.transform_nodes.get(&t.key()).copied())
            else {
                continue;
            };
            let [pos_min, pos_max] = [vec3(strand, "posMin"), vec3(strand, "posMax")];
            let [rot_min, rot_max] = [vec3(strand, "rotMin"), vec3(strand, "rotMax")];
            let (pos_rate, rot_rate) = saved.as_ref().and_then(|s| s.get(i).copied()).unwrap_or_else(|| {
                (
                    rate_of(pos_min, pos_max, vec3(strand, "basePos")),
                    rate_of(rot_min, rot_max, vec3(strand, "baseRot")),
                )
            });
            let turn = between(rot_min, rot_max, rot_rate);
            let local = &mut scene.nodes[node].local;
            local.pos = between(pos_min, pos_max, pos_rate);
            local.rot = euler_deg(turn.x, turn.y, turn.z);
        }
    }
}

/// The card's rates by strand, if they are for the hair worn.
fn saved_rates(part: &Value, strands: usize) -> Option<Vec<(Vec3, Vec3)>> {
    let id = map_get(part, "id")?.as_i64()?;
    if map_get(part, "bundleId")?.as_i64()? != id {
        return None;
    }
    let entries = map_get(part, "dictBundle")?.as_map()?;
    if entries.len() != strands {
        return None;
    }
    (0..strands as i64)
        .map(|i| {
            let (_, v) = entries.iter().find(|(k, _)| k.as_i64() == Some(i))?;
            Some((rates(map_get(v, "moveRate")?)?, rates(map_get(v, "rotRate")?)?))
        })
        .collect()
}

fn rates(v: &Value) -> Option<Vec3> {
    let v: Vec<f32> = v
        .as_array()?
        .iter()
        .filter_map(|x| x.as_f64().map(|x| x as f32))
        .collect();
    (v.len() == 3).then(|| Vec3::from_slice(&v))
}

fn vec3(o: &UObject, name: &str) -> Vec3 {
    o.get(name)
        .and_then(|v| v.floats::<3>())
        .map(Vec3::from)
        .unwrap_or_default()
}

/// `Mathf.Lerp` on each axis.
fn between(min: Vec3, max: Vec3, rate: Vec3) -> Vec3 {
    min + (max - min) * rate.clamp(Vec3::ZERO, Vec3::ONE)
}

/// `Mathf.InverseLerp` on each axis: 0 between equal ends.
fn rate_of(min: Vec3, max: Vec3, at: Vec3) -> Vec3 {
    let axis = |a: f32, b: f32, v: f32| {
        if a == b {
            0.0
        } else {
            ((v - a) / (b - a)).clamp(0.0, 1.0)
        }
    };
    Vec3::new(
        axis(min.x, max.x, at.x),
        axis(min.y, max.y, at.y),
        axis(min.z, max.z, at.z),
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    fn part(bundle: i64, entries: usize) -> Value {
        let rate = |y: f64| Value::Array(vec![0.5.into(), y.into(), 0.5.into()]);
        let strand = |i: usize| {
            let v = Value::Map(vec![
                ("moveRate".into(), rate(i as f64)),
                ("rotRate".into(), rate(0.25)),
            ]);
            (Value::from(i as i64), v)
        };
        Value::Map(vec![
            ("id".into(), 3.into()),
            ("bundleId".into(), bundle.into()),
            ("dictBundle".into(), Value::Map((0..entries).map(strand).collect())),
        ])
    }

    #[test]
    fn the_cards_rates_count_only_for_the_hair_worn() {
        let saved = saved_rates(&part(3, 2), 2).unwrap();
        assert_eq!(saved[1], (Vec3::new(0.5, 1.0, 0.5), Vec3::new(0.5, 0.25, 0.5)));
        assert!(saved_rates(&part(4, 2), 2).is_none());
        assert!(saved_rates(&part(3, 1), 2).is_none());
    }

    #[test]
    fn the_base_place_comes_back_from_its_rate() {
        let (min, max) = (Vec3::new(0.05, 0.0, -70.0), Vec3::new(-0.05, -0.08, 70.0));
        let base = Vec3::new(0.0, 0.0, 35.0);
        assert!(between(min, max, rate_of(min, max, base)).abs_diff_eq(base, 1e-5));
    }
}
