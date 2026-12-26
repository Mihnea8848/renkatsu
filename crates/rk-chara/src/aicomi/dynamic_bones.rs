// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! AiComi's DynamicBones: ties, ribbons, earrings and other accessories, and
//! the few garments without MagicaCloth. `crate::physics` runs them. The
//! component is a later version of Koikatsu's with the same step, but for the
//! friction on colliders and more than one root.

use crate::build::script_class;
use crate::physics::{self, Belongs, Bone, DynamicBone, Physics, Resolve};
use crate::scene::{Instance, Scene};
use rk_unityfs::PPtr;
use rk_vfs::Assets;
use std::collections::HashMap;

/// The skeleton's colliders, the only ones a part's bones meet.
pub fn read_colliders(physics: &mut Physics, assets: &Assets, body: &Instance) {
    for (node, script) in &body.scripts {
        if script_class(assets, script).as_deref() != Some("DynamicBoneCollider") {
            continue;
        }
        if let Ok(obj) = script.read() {
            physics.colliders.push(physics::read_collider(&obj, *node));
        }
    }
}

/// The DynamicBones of a part as `Human.LoadCharaFbxData` sets them up. With
/// a `skeleton`, as clothes have, a bone is the body's of the same name. Call
/// after `read_colliders`. Without `shake` they are read but switched off.
pub fn read(
    physics: &mut Physics,
    scene: &Scene,
    assets: &Assets,
    inst: &Instance,
    belongs: Belongs,
    skeleton: Option<&HashMap<String, usize>>,
    shake: bool,
) {
    let of_class = |name: &'static str| {
        inst.scripts
            .iter()
            .filter(move |(_, script)| script_class(assets, script).as_deref() == Some(name))
    };
    // `GetDynamicBone` is asked for clothes only where `GetMagicaBoneCloth`
    // found none.
    if belongs == Belongs::Clothes && of_class("MagicaBoneCloth").next().is_some() {
        return;
    }
    for (node, script) in of_class("DynamicBone") {
        let Ok(obj) = script.read() else { continue };
        let node_of = |p: PPtr| {
            let own = *inst.transform_nodes.get(&assets.deref(&script.file, p)?.key())?;
            let shared = skeleton.and_then(|s| s.get(&scene.nodes[own].name));
            Some(*shared.unwrap_or(&own))
        };
        let resolve = Resolve {
            node: &node_of,
            collider: &|_| None,
        };
        let mut def = physics::read_dynamic_bone(&obj, *node, &resolve);
        def.enabled &= shake;
        def.colliders = (0..physics.colliders.len()).collect();
        // Each root is a chain of its own.
        let mut roots: Vec<usize> = def.root.into_iter().collect();
        for root in obj.array("m_Roots").unwrap_or_default() {
            let root = root.as_pptr().and_then(node_of);
            roots.extend(root.filter(|r| !roots.contains(r)));
        }
        for root in roots {
            def.root = Some(root);
            physics.bones.push(Bone::Dynamic(DynamicBone::new(def.clone())));
            physics.belongs.push(belongs);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_card::Value;

    #[test]
    fn a_tie_hangs_down_and_swings() {
        let Ok(install) = crate::aicomi::shared() else {
            eprintln!("no AiComi content here; skipped");
            return;
        };
        let mut card = install.card("ill_Default_Male").unwrap();
        let mut c = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        assert_eq!(c.physics.colliders.len(), 27);
        let ties: Vec<_> = c.physics.belongs.iter().filter(|b| **b == Belongs::Accessory).collect();
        assert!(!ties.is_empty(), "he wears a tie");
        let tie = c.accessories.list[0].root;
        let end = *c.scene.subtree(tie).last().unwrap();
        let place = |c: &crate::Character, n: usize| c.scene.world().0[n].w_axis.truncate();
        let (top, hung) = (place(&c, tie), place(&c, end));
        assert!(top.y - hung.y > 2.0 * (hung.z - top.z).abs(), "{top} to {hung}");

        // Turned at once, it lags behind and comes to rest again.
        let states = [crate::clothes_state::ON; crate::clothes_state::KINDS];
        let spread = |c: &mut crate::Character, frames: usize| {
            for _ in 0..frames {
                c.begin_physics();
                c.end_physics(&states, physics::FRAME_TIME);
            }
            let root = c.scene.world().0[c.top];
            root.inverse().transform_point3(place(c, end))
        };
        let rest = spread(&mut c, 30);
        let top = c.top;
        c.scene.nodes[top].local.pos.x += 0.3;
        assert!((spread(&mut c, 1) - rest).length() > 0.005, "it swings");
        assert!((spread(&mut c, 240) - rest).length() < 0.005, "it comes to rest");

        let Value::Map(accessory) = &mut card.coordinates[0].accessory else {
            panic!("accessories are a map");
        };
        for (_, parts) in accessory.iter_mut().filter(|(k, _)| k.as_str() == Some("parts")) {
            let Value::Array(parts) = parts else { continue };
            for part in parts {
                let Value::Map(part) = part else { continue };
                for (_, still) in part.iter_mut().filter(|(k, _)| k.as_str() == Some("noShake")) {
                    *still = Value::Boolean(true);
                }
            }
        }
        let c = crate::aicomi::build(&install, &card, &Default::default()).unwrap();
        let (top, end) = (place(&c, tie), place(&c, end));
        assert!(end.z - top.z > 0.1, "without shake it stays as modelled");
    }
}
