// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Which parts of an outfit show, for a character fully dressed.
//!
//! A garment's prefab holds every way it can be worn, each under an object
//! of a fixed name (`Table`'s reference names). `HumanCloth.UpdateVisible`
//! switches them by how far the garment is off, and a shirt's hem by
//! whether it is tucked in; `DrawOption` and `DrawSode` switch the optional
//! parts and the sleeves the card picks.

use rk_card::{map_get, Value};

use super::lists::{category, key, Row};
use super::Install;
use crate::scene::{Instance, Scene};

const TOP: usize = 0;
const BOTTOM: usize = 1;
const BRA: usize = 2;
const SHORTS: usize = 3;

/// The objects that hold a garment half off.
const HALF_OFF: [&str; 4] = ["n_top_b", "n_bot_b", "n_bot_c", "n_panst_b"];
/// A shirt's hem tucked in, over trousers and over a skirt.
const HEMS: [&str; 3] = ["n_in", "n_out", "n_skout"];

fn parts(clothes: &Value) -> &[Value] {
    map_get(clothes, "parts")
        .and_then(Value::as_array)
        .map_or(&[], Vec::as_slice)
}

/// The list row of the garment a card names for a slot.
fn row<'a>(install: &'a Install, clothes: &Value, slot: usize) -> Option<&'a Row> {
    let id = map_get(parts(clothes).get(slot)?, "id")?.as_i64()?;
    install.lists.get(category::CLOTHES[slot], id as i32)
}

/// The clothing slots that never show because of what is worn over them
/// (`HumanCloth.notBot`, `notBra` and `notShorts`, `UpdateVisible`).
pub fn covered(install: &Install, clothes: &Value) -> Vec<usize> {
    let is = |slot, key, value| row(install, clothes, slot).and_then(|r| r.int(key)) == Some(value);
    let mut covered = Vec::new();
    if is(TOP, key::COORDINATE, 2) {
        covered.push(BOTTOM);
    }
    if is(TOP, key::NOT_BRA, 1) {
        covered.push(BRA);
    }
    if is(BRA, key::COORDINATE, 2) || (!covered.contains(&BOTTOM) && is(BOTTOM, key::HIDE_SHORTS, 1)) {
        covered.push(SHORTS);
    }
    covered
}

/// Which of a shirt's hems shows (`UpdateVisible`'s `GetVisibleType`), as an
/// index into `HEMS`, from the ones it has. A shirt without the hem the
/// card asks for shows the other.
fn hem(has: [bool; 3], shirt_type: i64, skirt_type: i32) -> usize {
    let out = if skirt_type == 1 { 2 } else { 1 };
    let tucked = if shirt_type == 0 { has[0] } else { !has[1] && !has[2] };
    if tucked {
        0
    } else {
        out
    }
}

/// `DrawOption`'s two flags: the piece's own `hideOpt`, except for the bra
/// and the shorts, which take the outfit's.
fn options_shown(clothes: &Value, slot: usize) -> [bool; 2] {
    let hide = match slot {
        BRA => map_get(clothes, "hideBraOpt"),
        SHORTS => map_get(clothes, "hideShortsOpt"),
        _ => parts(clothes).get(slot).and_then(|p| map_get(p, "hideOpt")),
    };
    let hide = hide.and_then(Value::as_array);
    [0, 1].map(|i| !hide.and_then(|h| h.get(i)?.as_bool()).unwrap_or(false))
}

/// Switches a loaded garment's objects.
pub fn dress(scene: &mut Scene, install: &Install, clothes: &Value, slot: usize, garment: &Instance) {
    let off = |scene: &mut Scene, node: Option<usize>| {
        if let Some(n) = node {
            scene.nodes[n].active = false;
        }
    };
    for name in HALF_OFF {
        let node = scene.find(garment.root, name);
        off(scene, node);
    }
    if slot == TOP {
        let hems = HEMS.map(|name| scene.find(garment.root, name));
        let shirt = map_get(clothes, "shirtType").and_then(Value::as_i64).unwrap_or(0);
        let skirt = row(install, clothes, BOTTOM)
            .and_then(|r| r.int(key::SKIRT_TYPE))
            .unwrap_or(0);
        let shown = hem(hems.map(|h| h.is_some()), shirt, skirt);
        for (_, node) in hems.into_iter().enumerate().filter(|(i, _)| *i != shown) {
            off(scene, node);
        }
    }
    let sleeves = parts(clothes)
        .get(slot)
        .and_then(|p| map_get(p, "sleevesType")?.as_i64())
        .unwrap_or(0);
    let [first, second] = options_shown(clothes, slot);
    let switches = [
        ("objOpt01", first),
        ("objOpt02", second),
        ("objSleeves01", slot != TOP || sleeves == 0),
        ("objSleeves02", slot != TOP || sleeves == 1),
        ("objSleeves03", slot != TOP || sleeves == 2),
    ];
    for (_, script) in garment.scripts.iter().filter(|(node, _)| *node == garment.root) {
        let Ok(o) = script.read() else { continue };
        for (field, _) in switches.iter().filter(|(_, shown)| !shown) {
            for p in o.get(field).and_then(|v| v.as_array()).into_iter().flatten() {
                let object = p.as_pptr().and_then(|p| install.game.assets.deref(&script.file, p));
                off(scene, object.and_then(|o| garment.object_nodes.get(&o.key()).copied()));
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_hem_shows_in_place_of_one_the_shirt_lacks() {
        let all = [true; 3];
        assert_eq!(hem(all, 0, 0), 0);
        assert_eq!(hem(all, 0, 1), 0);
        assert_eq!(hem(all, 1, 0), 1);
        assert_eq!(hem(all, 1, 1), 2);
        assert_eq!(hem([false, true, true], 0, 1), 2);
        assert_eq!(hem([false, true, true], 0, 0), 1);
        assert_eq!(hem([true, false, false], 1, 1), 0);
    }
}
