// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! How long AiComi's cloth physics leaves a strand of bones.
//!
//! Hair and skirts hang on MagicaCloth 1 bone chains. Its distance
//! constraints (`RestoreDistanceConstraint.DistanceJob`,
//! `ClampDistanceConstraint.ClampDistanceJob`) aim at the saved length times
//! the team's `scaleRatio`, `|world scale| / |initScale|`. With
//! `useAnimatedDistance` they take the length between the animated bones
//! instead, which has the character's scale in it already, and still
//! multiply by `scaleRatio`. So on a head scaled to 0.89 every strand settles
//! at 0.89 of the length the prefab gives it, and the hair ends higher.
//!
//! Only that length is here: the swing itself is not ported, and a strand
//! at rest keeps the prefab's direction.

use crate::scene::{Instance, Scene};
use glam::Vec3;
use rk_unityfs::{UObject, UValue};
use rk_vfs::Assets;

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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::Trs;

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
}
