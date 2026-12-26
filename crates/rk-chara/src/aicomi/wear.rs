// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Brings AiComi's garments into the shared clothing states
//! (`crate::clothes_state`).
//!
//! A garment's prefab holds every way it can be worn, each under an object
//! of a fixed name (`Table`'s reference names), the same names Koikatsu's
//! have. `HumanCloth.UpdateVisible` switches them by how far the garment is
//! off, by Koikatsu's rules but for what `note` says of the pieces, and a
//! shirt's hem by whether it is tucked in; `DrawOption` and `DrawSode`
//! switch the optional parts and the sleeves the card picks.

use rk_card::{map_get, Value};

use super::lists::{category, key, Row};
use super::Install;
use crate::accessory_states::{Coordinate, Slot};
use crate::clothes_state::{self as states, LowerHalf, Rig, Worn};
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
    if is(BRA, key::COORDINATE, 2) {
        covered.push(SHORTS);
    }
    covered
}

/// What an outfit says about its states before any piece is loaded.
pub fn worn(covered: &[usize]) -> Worn {
    Worn {
        not_bot: covered.contains(&BOTTOM),
        not_bra: covered.contains(&BRA),
        not_shorts: covered.contains(&SHORTS),
        // `S_CBOT_T_DEF` asks for a bottom that is off, and is then off
        // with it.
        bottom_top_hidden: true,
        ..Default::default()
    }
}

/// The shared kind of a slot. An AiComi card has the same shoes indoors and
/// outdoors.
fn kind_of(slot: usize, outdoor_shoes: bool) -> usize {
    if slot == states::SHOES_INDOOR && outdoor_shoes {
        states::SHOES_OUTDOOR
    } else {
        slot
    }
}

/// Whether half off leaves something of a garment and looks other than on.
/// Mods copy the list's state type to garments without parts for it, which
/// would only vanish or stay as they are.
fn has_half(scene: &Scene, slot: usize, garment: &Instance) -> bool {
    let (on, half): (&str, &[&str]) = match slot {
        TOP | BRA => ("n_top_a", &["n_top_b", "n_bot_b"]),
        BOTTOM | SHORTS => ("n_bot_a", &["n_bot_b"]),
        states::PANTYHOSE => ("n_panst_a", &["n_panst_b"]),
        _ => return false,
    };
    let drawn = |node| {
        garment
            .renderers
            .iter()
            .filter(|&&r| scene.renderers[r].node == node)
            .count()
    };
    let under = |name: &str| -> usize {
        let part = scene.find(garment.root, name);
        part.map_or(0, |part| scene.subtree(part).into_iter().map(drawn).sum())
    };
    let taken_off = under(on);
    half.iter().any(|name| under(name) > 0) || (taken_off > 0 && taken_off < garment.renderers.len())
}

/// Notes a loaded garment and what its list row says about its states
/// (`AddClothesStateKind`: 0 and 2 both have on, half off and off, 1 only
/// on and off).
pub fn note(rig: &mut Rig, scene: &Scene, slot: usize, row: &Row, garment: &Instance) {
    let kind = kind_of(slot, rig.outdoor_shoes);
    rig.add_piece(scene, kind, garment);
    let state_type = row.int(key::STATE_TYPE).map(|t| match t {
        0 | 2 if has_half(scene, slot, garment) => 0,
        0 | 2 => 1,
        t => t,
    });
    rig.worn.state_type[kind] = state_type;
    match slot {
        TOP | BRA => {
            rig.worn.lower_half[usize::from(slot == BRA)] = match row.int(key::HALF_UNDRESS) {
                Some(1) => LowerHalf::Never,
                Some(2) => LowerHalf::WithUpper,
                _ => LowerHalf::WhenHalf,
            }
        }
        BOTTOM => rig.worn.hide_shorts_bot = row.int(key::HIDE_SHORTS) == Some(1),
        states::SHOES_INDOOR => {
            rig.worn.state_type[states::SHOES_INDOOR] = state_type;
            rig.worn.state_type[states::SHOES_OUTDOOR] = state_type;
        }
        _ => {}
    }
}

/// The accessories tied to a piece of clothing (`hideCategoryClothes`),
/// which show in the states `visibleTimings` marks: on, half off and off.
/// One tied to a piece that is not worn always shows
/// (`HumanAccessory.UpdateVisible`).
pub fn tied(accessories: &[Value], rig: &Rig) -> Coordinate {
    const STATES: [[i64; 2]; 3] = [
        [states::ON as i64; 2],
        [states::HALF as i64, states::HALF_2 as i64],
        [states::OFF as i64; 2],
    ];
    let kinds = rig.kinds();
    let slots = accessories.iter().enumerate().filter_map(|(slot, part)| {
        let clothes = map_get(part, "hideCategoryClothes")?.as_i64()?;
        let kind = kind_of(usize::try_from(clothes).ok()?, rig.outdoor_shoes);
        let shows = map_get(part, "visibleTimings")?.as_array()?;
        (kind < states::KINDS && kinds.is_kind(kind)).then(|| {
            let shown = STATES.iter().zip(shows).filter(|(_, on)| on.as_bool() == Some(true));
            let bound = Slot {
                binding: kind as i64,
                states: shown.map(|(range, _)| *range).collect(),
                shoe_type: 2,
                parented: false,
            };
            (slot, bound)
        })
    });
    Coordinate {
        slots: slots.collect(),
        ..Default::default()
    }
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

/// Switches a loaded garment's objects to how the card wears it, fully on.
/// Returns the hem that shows, for a top.
pub fn dress(scene: &mut Scene, install: &Install, clothes: &Value, slot: usize, garment: &Instance) -> Option<usize> {
    let mut chosen = None;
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
        chosen = hems[shown];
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
    chosen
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

    #[test]
    fn a_tied_accessory_shows_in_the_states_marked() {
        let part = |clothes: i64, shows: [bool; 3]| {
            Value::Map(vec![
                ("hideCategoryClothes".into(), clothes.into()),
                ("visibleTimings".into(), Value::Array(shows.map(Value::from).to_vec())),
            ])
        };
        let parts = [
            part(-1, [true; 3]),
            part(0, [true, false, false]),
            part(7, [false, true, true]),
            // Gloves are not worn, so nothing hides it.
            part(4, [false; 3]),
        ];
        for outdoor in [false, true] {
            let mut rig = Rig::new(outdoor);
            rig.worn = worn(&[]);
            for kind in [TOP, states::SHOES_INDOOR, states::SHOES_OUTDOOR] {
                rig.worn.state_type[kind] = Some(0);
            }
            let list = (0..parts.len()).map(|slot| crate::accessories::Accessory {
                slot,
                name: String::new(),
                root: slot,
            });
            let tied = tied(&parts, &rig);
            let accessories = crate::accessories::Accessories::new(list.collect(), tied, outdoor as u8, parts.len());
            let mut s = [states::ON; states::KINDS];
            assert_eq!(accessories.defaults(&s), [true, true, false, true]);
            states::set_state(&mut s, &rig.worn, TOP, states::HALF, true);
            states::set_state(&mut s, &rig.worn, states::SHOES_INDOOR, states::OFF, true);
            assert_eq!(accessories.defaults(&s), [true, false, true, true]);
        }
    }

    /// Every state of every garment of a preset card, when the game's
    /// default cards are there.
    #[test]
    fn a_preset_card_undresses_and_dresses_again() {
        let Ok(install) = super::super::shared() else { return };
        let card = super::super::default_dir().join("DefaultData/0/chara/female/AC_F_009.png");
        let Ok(file) = std::fs::read(card) else { return };
        let card = rk_card::aicomi::AicomiCard::parse(&file).unwrap();
        let mut c = super::super::build(&install, &card, &Default::default()).unwrap();
        let worn = c.clothes.worn.clone();
        let seen = |c: &crate::Character| -> Vec<String> {
            let scene = &c.scene;
            let on = |r: &&crate::scene::RendererInst| {
                let mut node = Some(r.node);
                while let Some(n) = node.filter(|&n| scene.nodes[n].active) {
                    node = scene.nodes[n].parent;
                }
                r.enabled && node.is_none() && matches!(r.part, crate::scene::Part::Clothes(_))
            };
            scene.renderers.iter().filter(on).map(|r| r.name.clone()).collect()
        };
        let dressed = seen(&c);
        assert!(!dressed.is_empty() && !c.accessories.list.is_empty());
        let mut s = [states::ON; states::KINDS];
        states::set_all(&mut s, &worn, states::HALF);
        c.set_clothes(&s);
        assert_ne!(seen(&c), dressed);
        states::set_all(&mut s, &worn, states::OFF);
        c.set_clothes(&s);
        assert_eq!(seen(&c), Vec::<String>::new());
        c.set_clothes(&[states::ON; states::KINDS]);
        assert_eq!(seen(&c), dressed);
    }

    /// Every garment is clean as it is put on, whatever its file says.
    #[test]
    fn garments_are_put_on_clean() {
        let Ok(install) = super::super::shared() else { return };
        let folder = super::super::default_dir().join("DefaultData/0/chara/female");
        for card in ["AC_F_005", "AC_F_022"] {
            let Ok(file) = std::fs::read(folder.join(card).with_extension("png")) else {
                return;
            };
            let card = rk_card::aicomi::AicomiCard::parse(&file).unwrap();
            let options = super::super::Options {
                outfit: Some(1),
                ..Default::default()
            };
            let c = super::super::build(&install, &card, &options).unwrap();
            for r in &c.scene.renderers {
                let mut levels = r.materials.iter().flat_map(|m| &m.floats);
                let left = levels.find(|(name, level)| name.starts_with("_liquid") && **level != 0.0);
                assert_eq!(left, None, "{}", r.name);
            }
        }
    }
}
