// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Putting other outfits on an AiComi card: an outfit file's, or another
//! card's.
//!
//! An outfit of AiComi (`HumanDataCoordinate`) has a hairstyle and makeup
//! beside the clothes. They stay the character's own unless asked for, as
//! Koikatsu's outfits have none.

use super::lists::category::{AO_HAIR, AO_NONE};
use super::mods::{outfit_names, set_outfit_names, CLOTHES};
use crate::clothes_state::{SHOES_INDOOR, SHOES_OUTDOOR};
use crate::coordinate_file::{place_accessories, Parts, Slot};
use rk_card::aicomi::{parts_of, AicomiCard, AicomiOutfit};
use rk_card::{map_get, Value};

/// What `HumanDataClothes` says of one garment outside of `parts`.
const OF_GARMENT: [(usize, &str); 5] = [
    (0, "subPartsId"),
    (0, "shirtType"),
    (2, "hideBraOpt"),
    (3, "hideShortsOpt"),
    (6, "dentPower"),
];

/// The category and the number of the accessory in a slot.
pub fn accessory(part: &Value) -> Option<(i32, i32)> {
    let int = |key| map_get(part, key)?.as_i64()?.try_into().ok();
    let category = int("type")?;
    Some((category, int("id")?)).filter(|_| category > AO_NONE)
}

impl Slot for Value {
    const FEWEST: usize = 40;

    fn empty() -> Self {
        Value::Nil
    }

    fn is_empty(&self) -> bool {
        accessory(self).is_none()
    }
}

fn set(map: &mut Value, key: &str, new: Option<&Value>) {
    let Value::Map(entries) = map else { return };
    let slot = entries.iter_mut().find(|(k, _)| k.as_str() == Some(key));
    if let (Some((_, old)), Some(new)) = (slot, new) {
        *old = new.clone();
    }
}

/// Copies one member of the array under `key`.
fn set_member(map: &mut Value, from: &Value, key: &str, n: usize) {
    let list = |v| map_get(v, key).and_then(Value::as_array);
    let (Some(mut to), Some(new)) = (list(map).cloned(), list(from).and_then(|l| l.get(n))) else {
        return;
    };
    if let Some(old) = to.get_mut(n) {
        *old = new.clone();
    }
    set(map, key, Some(&Value::Array(to)));
}

/// Puts the parts of an outfit file on one of the card's outfits.
pub fn put_on(card: &mut AicomiCard, file: &AicomiOutfit, outfit: usize, parts: &Parts) {
    let mut names = outfit_names(card.extension.as_deref(), Some(outfit));
    let theirs = outfit_names(file.extension.as_deref(), None);
    let Some(worn) = card.coordinates.get_mut(outfit) else {
        return;
    };
    let from = &file.coordinate;
    for (n, name) in CLOTHES.iter().enumerate() {
        // One pair of shoes stands for both.
        if !(parts.clothes[n] || n == SHOES_INDOOR && parts.clothes[SHOES_OUTDOOR]) {
            continue;
        }
        set_member(&mut worn.clothes, &from.clothes, "parts", n);
        set_member(&mut worn.clothes, &from.clothes, "coverInfos", n);
        for (_, key) in OF_GARMENT.iter().filter(|(of, _)| *of == n) {
            set(&mut worn.clothes, key, map_get(&from.clothes, key));
        }
        names["Clothes"][name] = theirs["Clothes"][name].clone();
    }

    let mut slots = parts_of(&worn.accessory).to_vec();
    let in_hair: Vec<bool> = slots
        .iter()
        .map(|p| accessory(p).is_some_and(|(category, _)| category == AO_HAIR))
        .collect();
    let moves = place_accessories(&mut slots, parts_of(&from.accessory), parts, &mut |slot| {
        in_hair.get(slot).copied().unwrap_or(false)
    });
    set(&mut worn.accessory, "parts", Some(&Value::Array(slots)));
    for (from, to) in moves {
        names["Accessories"][to.to_string()] = theirs["Accessories"][from.to_string()].clone();
    }

    if parts.hair {
        worn.hair = from.hair.clone();
        names["Hairs"] = theirs["Hairs"].clone();
    }
    if parts.makeup {
        worn.face_makeup = from.face_makeup.clone();
        worn.body_makeup = from.body_makeup.clone();
        for key in ["FaceMakeup", "BodyMakeup"] {
            names[key] = theirs[key].clone();
        }
    }
    set_outfit_names(card, outfit, names);
}

/// Takes parts off one of the card's outfits.
pub fn take_off(card: &mut AicomiCard, outfit: usize, parts: &Parts) {
    let Some(worn) = card.coordinates.get(outfit) else {
        return;
    };
    let mut nothing = worn.clone();
    let mut garments = parts_of(&worn.clothes).to_vec();
    for garment in &mut garments {
        set(garment, "id", Some(&0.into()));
    }
    set(&mut nothing.clothes, "parts", Some(&Value::Array(garments)));
    let slots = parts_of(&worn.accessory).len();
    set(
        &mut nothing.accessory,
        "parts",
        Some(&Value::Array(vec![Value::empty(); slots])),
    );
    let nothing = AicomiOutfit {
        name: String::new(),
        coordinate: nothing,
        extension: None,
    };
    put_on(card, &nothing, outfit, parts);
}

/// Dresses the card in the clothes and accessories of another card's
/// outfits, each in the outfit of the same number.
pub fn wear_outfits_of(card: &mut AicomiCard, other: &AicomiCard) {
    for outfit in 0..card.coordinates.len().min(other.coordinates.len()) {
        let (worn, from) = (&mut card.coordinates[outfit], &other.coordinates[outfit]);
        worn.clothes = from.clothes.clone();
        worn.accessory = from.accessory.clone();
        let mut names = outfit_names(card.extension.as_deref(), Some(outfit));
        let theirs = outfit_names(other.extension.as_deref(), Some(outfit));
        for key in ["Clothes", "Accessories"] {
            names[key] = theirs[key].clone();
        }
        set_outfit_names(card, outfit, names);
    }
}

#[cfg(test)]
mod tests {
    use super::super::mods::packed_names;
    use super::*;
    use crate::coordinate_file::Slots;
    use rk_card::aicomi::AicomiCoordinate;
    use serde_json::json;

    fn map(entries: Vec<(&str, Value)>) -> Value {
        Value::Map(entries.into_iter().map(|(k, v)| (k.into(), v)).collect())
    }

    /// An outfit whose garments, hair and makeup are all numbered `n`, with
    /// accessories of these categories.
    fn outfit(n: i64, accessories: &[i32]) -> AicomiCoordinate {
        let part = || map(vec![("id", n.into())]);
        let mut slots = vec![map(vec![("type", AO_NONE.into()), ("id", 0.into())]); 40];
        for (slot, category) in accessories.iter().enumerate() {
            slots[slot] = map(vec![("type", (*category).into()), ("id", n.into())]);
        }
        AicomiCoordinate {
            clothes: map(vec![
                ("parts", Value::Array((0..8).map(|_| part()).collect())),
                ("shirtType", n.into()),
                ("dentPower", n.into()),
            ]),
            accessory: map(vec![("parts", Value::Array(slots))]),
            face_makeup: part(),
            hair: part(),
            body_makeup: part(),
        }
    }

    fn card(outfits: Vec<AicomiCoordinate>) -> AicomiCard {
        AicomiCard {
            product_no: 100,
            version: String::new(),
            image_len: 0,
            face_png: Vec::new(),
            extension: None,
            blocks: Vec::new(),
            face: Value::Nil,
            body: Value::Nil,
            coordinates: outfits,
            parameter: Value::Nil,
            status: Value::Nil,
            graphic: Value::Nil,
            about: Value::Nil,
            other: Vec::new(),
        }
    }

    fn file(coordinate: AicomiCoordinate, names: serde_json::Value) -> AicomiOutfit {
        AicomiOutfit {
            name: "Rain".to_owned(),
            coordinate,
            extension: Some(packed_names(&names)),
        }
    }

    fn number(v: &Value, key: &str) -> i64 {
        map_get(v, key).and_then(Value::as_i64).unwrap()
    }

    fn garments(card: &AicomiCard, outfit: usize) -> Vec<i64> {
        let parts = parts_of(&card.coordinates[outfit].clothes);
        parts.iter().map(|p| number(p, "id")).collect()
    }

    fn accessories(card: &AicomiCard, outfit: usize) -> Vec<Option<(i32, i32)>> {
        let slots = parts_of(&card.coordinates[outfit].accessory);
        slots.iter().take(4).map(accessory).collect()
    }

    #[test]
    fn a_file_dresses_one_outfit_and_leaves_hair_and_makeup() {
        let mut card = card(vec![outfit(1, &[]), outfit(2, &[AO_HAIR, 124])]);
        let names = json!({"Clothes": {"top": {"Part": "a"}}, "Accessories": {"0": {"Part": "b"}}, "Hairs": "c"});
        let file = file(outfit(9, &[124]), names);
        put_on(&mut card, &file, 1, &Parts::whole());
        assert_eq!((garments(&card, 0), garments(&card, 1)), (vec![1; 8], vec![9; 8]));
        assert_eq!(accessories(&card, 1), [Some((124, 9)), None, None, None]);
        let worn = &card.coordinates[1];
        assert_eq!((number(&worn.clothes, "shirtType"), number(&worn.hair, "id")), (9, 2));
        assert_eq!(number(&worn.face_makeup, "id"), 2);
        let now = outfit_names(card.extension.as_deref(), Some(1));
        assert_eq!(
            (&now["Clothes"]["top"]["Part"], &now["Hairs"]),
            (&json!("a"), &json!(null))
        );
        assert_eq!(now["Accessories"]["0"]["Part"], "b");

        let looks = Parts {
            hair: true,
            makeup: true,
            ..Parts::whole()
        };
        put_on(&mut card, &file, 1, &looks);
        let worn = &card.coordinates[1];
        assert_eq!((number(&worn.hair, "id"), number(&worn.body_makeup, "id")), (9, 9));
        assert_eq!(outfit_names(card.extension.as_deref(), Some(1))["Hairs"], "c");
        // An outfit the card lacks takes nothing.
        put_on(&mut card, &file, 7, &looks);
        assert_eq!(card.coordinates.len(), 2);
    }

    #[test]
    fn single_parts_come_with_what_belongs_to_them() {
        let mut card = card(vec![outfit(2, &[AO_HAIR, 124])]);
        let names = json!({"Clothes": {"top": 1, "socks": 2}, "Accessories": {"0": 3}});
        let file = file(outfit(9, &[124]), names);
        let mut parts = Parts {
            clothes: [false; 9],
            keep_hair: true,
            ..Parts::whole()
        };
        parts.clothes[6] = true;
        parts.clothes[SHOES_OUTDOOR] = true;
        put_on(&mut card, &file, 0, &parts);
        assert_eq!(garments(&card, 0), [2, 2, 2, 2, 2, 2, 9, 9]);
        let clothes = &card.coordinates[0].clothes;
        assert_eq!((number(clothes, "shirtType"), number(clothes, "dentPower")), (2, 9));
        // The ribbon in the hair stays, and what had its slot moves on with
        // its name.
        assert_eq!(accessories(&card, 0)[..2], [Some((AO_HAIR, 2)), Some((124, 9))]);
        let now = outfit_names(card.extension.as_deref(), Some(0));
        assert_eq!(
            (&now["Clothes"]["top"], &now["Clothes"]["socks"]),
            (&json!(null), &json!(2))
        );
        assert_eq!(
            (&now["Accessories"]["0"], &now["Accessories"]["1"]),
            (&json!(null), &json!(3))
        );

        parts.accessories = Slots::None;
        parts.clothes = [false; 9];
        let before = format!("{:?}", card.coordinates);
        put_on(&mut card, &file, 0, &parts);
        assert_eq!(format!("{:?}", card.coordinates), before);
    }

    #[test]
    fn another_cards_outfits_leave_the_hair() {
        let mut body = card(vec![outfit(1, &[]), outfit(2, &[])]);
        let mut other = card(vec![outfit(5, &[124])]);
        set_outfit_names(&mut other, 0, json!({"Clothes": {"top": 1}, "Hairs": 2}));
        wear_outfits_of(&mut body, &other);
        assert_eq!((garments(&body, 0), garments(&body, 1)), (vec![5; 8], vec![2; 8]));
        assert_eq!(accessories(&body, 0)[0], Some((124, 5)));
        assert_eq!(number(&body.coordinates[0].hair, "id"), 1);
        let now = outfit_names(body.extension.as_deref(), Some(0));
        assert_eq!((&now["Clothes"]["top"], &now["Hairs"]), (&json!(1), &json!(null)));
    }

    /// Every outfit file of the game; skipped without it.
    #[test]
    fn the_games_outfit_files_are_read() {
        let folder = super::super::default_dir().join("DefaultData/0/coordinate");
        let mut files = Vec::new();
        rk_core::walk_files(&folder, "png", &mut files);
        for file in files {
            let outfit = AicomiOutfit::parse(&std::fs::read(&file).unwrap()).unwrap();
            assert!(!outfit.name.is_empty(), "{}", file.display());
            let c = &outfit.coordinate;
            let sizes = [&c.clothes, &c.accessory, &c.hair].map(|v| parts_of(v).len());
            assert_eq!(sizes, [8, 40, 4], "{}", file.display());
        }
    }
}
