// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: GPL-3.0-or-later

//! Putting an outfit file (`UserData/coordinate`) on one of a card's
//! outfits, as CharaStudio and the KK_CoordinateLoadOption plugin do.
//!
//! A whole load is vanilla Studio's (`OCIChar.LoadClothesFile`): the file
//! replaces the outfit, clothes, accessories and makeup, and every plugin
//! reads its own data from the file for that outfit
//! (`OnCoordinateBeingLoaded`). A partial load is CoordinateLoadOption's
//! (`CoordinateLoad.ChangeCoordinate`): the ticked garments are copied, the
//! ticked accessory slots are added or replaced (`ChangeAccessories`), and
//! of the plugins' data only what belongs to those parts goes with them.
//!
//! Two choices differ from the game on purpose: makeup is taken on a whole
//! load only (vanilla always takes it, CoordinateLoadOption never does),
//! and the plugins CoordinateLoadOption does not carry per part (Pushup,
//! ClothingUnlocker, ClothingBlendShape, Accessory States) keep what the
//! card had on a partial load, which is what the plugins end up with there.

use rk_card::{Accessories, AccessoryPart, Card, Clothes, CoordinateFile, ExtData, PluginData, Value};
use serde::{Deserialize, Serialize};

/// Which accessory slots of a file are taken.
#[derive(Debug, Clone, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Slots {
    #[default]
    All,
    None,
    /// These slots of the file, counted from 0.
    Some(Vec<usize>),
}

impl Slots {
    pub fn takes(&self, slot: usize) -> bool {
        match self {
            Slots::All => true,
            Slots::None => false,
            Slots::Some(list) => list.contains(&slot),
        }
    }
}

/// What of a file is put on: CoordinateLoadOption's toggles and options.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Parts {
    /// The garments, in the game's order (`ChaFileDefine.ClothesKind`).
    pub clothes: [bool; 9],
    pub accessories: Slots,
    /// Accessories go to free slots and leave the worn ones (its default
    /// mode); otherwise they replace the slot of their number.
    pub add: bool,
    /// Hair accessories stay where they are when replacing ("lock hair
    /// accessories").
    pub keep_hair: bool,
    /// The hairstyle and the makeup of a file whose outfit has its own
    /// (`import::Outfit::has_looks`).
    pub hair: bool,
    pub makeup: bool,
}

impl Default for Parts {
    fn default() -> Self {
        Parts::whole()
    }
}

impl Parts {
    /// Everything, as vanilla Studio loads a file.
    pub fn whole() -> Parts {
        Parts {
            clothes: [true; 9],
            accessories: Slots::All,
            add: false,
            keep_hair: false,
            hair: false,
            makeup: false,
        }
    }

    pub fn is_whole(&self) -> bool {
        self.clothes == [true; 9] && self.accessories == Slots::All && !self.add && !self.keep_hair
    }
}

/// One file put on one outfit.
#[derive(Debug, Clone)]
pub struct Load<'a> {
    pub file: &'a CoordinateFile,
    pub outfit: usize,
    pub parts: Parts,
}

/// What a load changed, for the plugins' data to follow.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Merge {
    /// The card's outfit that took the file.
    pub outfit: usize,
    /// How many outfits the card has.
    pub outfits: usize,
    /// A whole load: each plugin's own rule for a file load applies.
    pub whole: bool,
    /// The garments taken.
    pub clothes: [bool; 9],
    /// Accessory slots moved, file slot to the card's slot. On a whole load
    /// every slot keeps its number.
    pub moves: Vec<(usize, usize)>,
}

impl Merge {
    pub fn takes_clothing(&self, kind: usize) -> bool {
        self.whole || self.clothes.get(kind).copied().unwrap_or(false)
    }

    /// The card's slot a file slot goes to.
    pub fn target(&self, file_slot: usize) -> Option<usize> {
        if self.whole {
            return Some(file_slot);
        }
        self.moves.iter().find(|m| m.0 == file_slot).map(|m| m.1)
    }

    /// Whether the card's slot gets the file's (and loses its own data).
    pub fn replaces(&self, slot: usize) -> bool {
        self.whole || self.moves.iter().any(|m| m.1 == slot)
    }
}

/// An outfit's accessories in one list: past slot twenty, MoreAccessories'
/// old XML continues the list unless the list itself is longer
/// (`MoreAccessories.OnCoordinateLoad`, version 1 and 2).
fn full_list(parts: &[AccessoryPart], extra: Option<Vec<AccessoryPart>>) -> Vec<AccessoryPart> {
    let mut list = parts.to_vec();
    list.resize_with(list.len().max(20), AccessoryPart::default);
    if parts.len() <= 20 {
        list.extend(extra.unwrap_or_default());
    }
    list
}

/// The file's accessories, with MoreAccessories' old flat list.
fn file_list(file: &CoordinateFile) -> Vec<AccessoryPart> {
    let mut list = crate::more_accessories::file_list(&file.ext, &file.coordinate.accessory.parts);
    list.resize_with(list.len().max(20), AccessoryPart::default);
    list
}

/// Every accessory slot of a card's outfit, MoreAccessories' old XML
/// included, as the character is built with them.
pub fn outfit_accessories(card: &Card, outfit: usize) -> Vec<AccessoryPart> {
    let Some(co) = card.coordinates.get(outfit) else {
        return Vec::new();
    };
    full_list(
        &co.accessory.parts,
        crate::more_accessories::read(&card.ext).remove(&outfit),
    )
}

/// An accessory slot, of whatever game's outfit.
pub trait Slot: Clone {
    /// How many slots the game gives every outfit.
    const FEWEST: usize;
    fn empty() -> Self;
    fn is_empty(&self) -> bool;
}

impl Slot for AccessoryPart {
    const FEWEST: usize = 20;

    fn empty() -> Self {
        Self::default()
    }

    fn is_empty(&self) -> bool {
        self.is_empty()
    }
}

/// `ChangeAccessories`: places the ticked file slots in the card's list and
/// says which went where. `is_hair` tells whether a card slot holds a hair
/// accessory.
pub fn place_accessories<S: Slot>(
    target: &mut Vec<S>,
    source: &[S],
    parts: &Parts,
    is_hair: &mut dyn FnMut(usize) -> bool,
) -> Vec<(usize, usize)> {
    let mut moves = Vec::new();
    if target.len() < source.len() {
        target.resize_with(source.len(), S::empty);
    }
    let mut queue: Vec<usize> = Vec::new();
    let change = |target: &mut Vec<S>, moves: &mut Vec<(usize, usize)>, from: usize, to: usize| {
        if source[from].is_empty() && target[to].is_empty() {
            return;
        }
        target[to] = source[from].clone();
        moves.push((from, to));
    };
    for i in 0..source.len() {
        if !parts.accessories.takes(i) {
            continue;
        }
        let queue_it = if parts.add {
            !target[i].is_empty()
        } else {
            parts.keep_hair && !target[i].is_empty() && is_hair(i)
        };
        if queue_it {
            // An empty file slot is passed over.
            if !source[i].is_empty() {
                queue.push(i);
            }
        } else {
            change(target, &mut moves, i, i);
        }
    }
    // The queue fills the free slots in order, then MoreAccessories adds
    // slots for the rest.
    let mut queue = queue.into_iter();
    for to in 0..target.len() {
        if !target[to].is_empty() {
            continue;
        }
        let Some(from) = queue.next() else { break };
        change(target, &mut moves, from, to);
    }
    for from in queue {
        target.push(S::empty());
        let to = target.len() - 1;
        change(target, &mut moves, from, to);
    }
    trim(target);
    moves
}

/// Trailing empty slots past the game's own are dropped
/// (`MoreAccessories_Support.CopyMoreAccessoriesData`).
fn trim<S: Slot>(list: &mut Vec<S>) {
    while list.len() > S::FEWEST && list.last().is_some_and(S::is_empty) {
        list.pop();
    }
}

/// Puts the files on the card, in order. `is_hair(card, outfit, slot)`
/// tells whether a slot of the card as it stands holds an accessory with a
/// hair component (`CoordinateLoad.IsHairAccessory`); it is asked only
/// when hair accessories are kept. A load for an outfit the card lacks is
/// passed over.
pub fn apply(card: &mut Card, loads: &[Load], is_hair: &mut dyn FnMut(&Card, usize, usize) -> bool) {
    for load in loads {
        let n = load.outfit;
        let outfits = card.coordinates.len();
        if n >= outfits {
            continue;
        }
        let file = load.file;
        let source = file_list(file);
        let extra = crate::more_accessories::read(&card.ext).remove(&n);
        let mut target = full_list(&card.coordinates[n].accessory.parts, extra);
        let whole = load.parts.is_whole();
        let merge = if whole {
            let co = &mut card.coordinates[n];
            co.clothes = file.coordinate.clothes.clone();
            co.enable_makeup = file.coordinate.enable_makeup;
            co.makeup = file.coordinate.makeup.clone();
            target = source.clone();
            trim(&mut target);
            Merge {
                outfit: n,
                outfits,
                whole: true,
                clothes: [true; 9],
                moves: (0..source.len()).map(|i| (i, i)).collect(),
            }
        } else {
            let co = &mut card.coordinates[n];
            let from = &file.coordinate.clothes;
            co.clothes
                .parts
                .resize_with(9.max(co.clothes.parts.len()), Default::default);
            for kind in (0..9).filter(|&k| load.parts.clothes[k]) {
                co.clothes.parts[kind] = from.parts.get(kind).cloned().unwrap_or_default();
                // The top is changed with the file's sub parts.
                if kind == 0 {
                    co.clothes.sub_parts_id = from.sub_parts_id.clone();
                }
            }
            let moves = place_accessories(&mut target, &source, &load.parts, &mut |slot| is_hair(card, n, slot));
            Merge {
                outfit: n,
                outfits,
                whole: false,
                clothes: load.parts.clothes,
                moves,
            }
        };
        card.coordinates[n].accessory.parts = target;
        set_plugins(&mut card.ext, &file.ext, &merge);
    }
}

/// Every plugin's data for the merge.
fn set_plugins(card: &mut ExtData, file: &ExtData, m: &Merge) {
    rk_vfs_resolver::set_outfit(card, file, m);
    crate::more_accessories::set_outfit(card, m);
    crate::material_editor::set_outfit(card, file, m);
    crate::overlays::set_outfit(card, file, m);
    crate::hair_accessories::set_outfit(card, file, m);
    crate::dynamic_bone_editor::set_outfit(card, file, m);
    crate::dbde::set_outfit(card, file, m);
    // CoordinateLoadOption reads ABMX on every load ("read ABMX" is on by
    // default), as a whole load does.
    crate::abmx::set_outfit(card, file, m);
    if m.whole {
        crate::clothing_unlocker::set_outfit(card, file, m);
        crate::pushup::set_outfit(card, file, m);
        crate::clothing_blend_shape::set_outfit(card, file, m);
        crate::accessory_states::set_outfit(card, file, m);
    }
}

/// Takes parts off one of the card's outfits.
pub fn take_off(game: &rk_vfs::Game, card: &mut Card, outfit: usize, parts: &Parts) {
    let Some(worn) = card.coordinates.get(outfit) else {
        return;
    };
    let slots = outfit_accessories(card, outfit).len();
    let nothing = CoordinateFile {
        image_len: 0,
        version: String::new(),
        name: String::new(),
        coordinate: rk_card::Coordinate {
            clothes: Clothes {
                parts: vec![Default::default(); 9],
                sub_parts_id: vec![0; 3],
                ..Default::default()
            },
            accessory: Accessories {
                parts: vec![AccessoryPart::empty(); slots],
                ..Default::default()
            },
            enable_makeup: worn.enable_makeup,
            makeup: worn.makeup.clone(),
        },
        ext: ExtData::new(),
    };
    let load = Load {
        file: &nothing,
        outfit,
        parts: parts.clone(),
    };
    apply(card, &[load], &mut |card, outfit, slot| {
        is_hair_accessory(game, card, outfit, slot)
    });
}

/// A character with every slider in the middle and nothing on.
pub fn bare(male: bool) -> Card {
    let nothing = CoordinateFile {
        image_len: 0,
        version: String::new(),
        name: String::new(),
        coordinate: Default::default(),
        ext: ExtData::new(),
    };
    let mut card = as_card(&nothing);
    card.face.shape_value_face = vec![0.5; 52];
    card.body.shape_value_body = vec![0.5; 44];
    card.parameter = Value::Map(vec![("sex".into(), i32::from(!male).into())]);
    card
}

/// The card a lone outfit file stands for: one outfit, the file's, and
/// nothing else of note. Used to work out the mods a file needs.
pub fn as_card(file: &CoordinateFile) -> Card {
    let mut card = Card {
        kind: rk_card::CardKind::Koikatsu,
        product_no: 100,
        version: String::new(),
        image_len: 0,
        face_png: Vec::new(),
        blocks: Vec::new(),
        face: Default::default(),
        body: Default::default(),
        hair: Default::default(),
        coordinates: vec![rk_card::Coordinate::default()],
        parameter: Value::Nil,
        status: Value::Nil,
        ext: ExtData::new(),
    };
    apply(
        &mut card,
        &[Load {
            file,
            outfit: 0,
            parts: Parts::whole(),
        }],
        &mut |_, _, _| false,
    );
    card
}

/// Whether a slot of a card's outfit holds an accessory whose object has a
/// hair component (`CoordinateLoad.IsHairAccessory`: the component beside
/// the accessory's own, on the prefab's root).
pub fn is_hair_accessory(game: &rk_vfs::Game, card: &Card, outfit: usize, slot: usize) -> bool {
    use rk_unityfs::class;
    use rk_unityfs::objects::GameObject;
    let list = outfit_accessories(card, outfit);
    let Some(acc) = list.get(slot).filter(|a| !a.is_empty()) else {
        return false;
    };
    let infos = rk_vfs::items::resolve_infos(&card.ext);
    let prop = format!("outfit{outfit}.accessory{slot}.ChaFileAccessory.PartsInfo.id");
    let rk_vfs::items::Lookup::Found(item) = game.items.lookup(&infos, &prop, acc.kind, acc.id) else {
        return false;
    };
    let (Some(ab), Some(data)) = (item.get("MainAB"), item.get("MainData")) else {
        return false;
    };
    let assets = &game.assets;
    let Some(root) = assets.find(ab, data, Some(class::GAME_OBJECT), item.mod_idx) else {
        return false;
    };
    let Some(go) = root.read().ok().and_then(|o| GameObject::read(&o).ok()) else {
        return false;
    };
    go.components
        .iter()
        .filter_map(|p| assets.deref(&root.file, *p))
        .filter(|c| c.class_id() == class::MONO_BEHAVIOUR)
        .any(|c| {
            let class_name = || -> Option<String> {
                let p = c.read().ok()?.get("m_Script")?.as_pptr()?;
                let script = assets.deref(&c.file, p)?.read().ok()?;
                script.get("m_ClassName")?.as_str().map(str::to_owned)
            };
            class_name().as_deref() == Some("ChaCustomHairComponent")
        })
}

/// Sideloader's records, renamed to the card's outfit.
mod rk_vfs_resolver {
    use super::*;
    use rk_vfs::items::RESOLVER_KEY;

    /// The garment a property of `ChaFileClothes` belongs to.
    fn clothing_kind(name: &str) -> Option<usize> {
        if name.starts_with("ClothesJacketSub") || name.starts_with("ClothesSailorSub") {
            return Some(0);
        }
        rk_vfs::cat::CLOTHES_PROPS
            .iter()
            .enumerate()
            .filter(|(_, p)| name.starts_with(*p))
            .max_by_key(|(_, p)| p.len())
            .map(|(k, _)| k)
    }

    /// What an outfit's property names: a garment, an accessory slot, or
    /// something else of the outfit (its makeup).
    #[derive(Debug, PartialEq)]
    enum Of {
        Clothing(usize),
        Accessory(usize),
        Other,
    }

    fn of(rest: &str) -> Of {
        if let Some(name) = rest.strip_prefix("ChaFileClothes.") {
            return clothing_kind(name).map_or(Of::Other, Of::Clothing);
        }
        if let Some(after) = rest.strip_prefix("accessory") {
            let digits: String = after.chars().take_while(char::is_ascii_digit).collect();
            if let Ok(slot) = digits.parse() {
                return Of::Accessory(slot);
            }
        }
        Of::Other
    }

    fn decode(item: &Value) -> Option<Value> {
        match item {
            Value::Binary(b) => rmpv::decode::read_value(&mut &b[..]).ok(),
            other => Some(other.clone()),
        }
    }

    fn property(item: &Value) -> String {
        decode(item)
            .and_then(|v| {
                rk_card::map_get(&v, "Property")
                    .and_then(Value::as_str)
                    .map(str::to_owned)
            })
            .unwrap_or_default()
            .trim()
            .to_owned()
    }

    /// The record with its property renamed, in the form it came in.
    fn renamed(item: &Value, name: &str) -> Value {
        let Some(mut v) = decode(item) else { return item.clone() };
        set_key(&mut v, "Property", name.into());
        match item {
            Value::Binary(_) => encode(&v),
            _ => v,
        }
    }

    fn records(ext: &ExtData) -> Vec<Value> {
        match ext.get(RESOLVER_KEY).and_then(|p| p.data.get("info")) {
            Some(Value::Array(items)) => items.clone(),
            _ => Vec::new(),
        }
    }

    pub fn set_outfit(card: &mut ExtData, file: &ExtData, m: &Merge) {
        let prefix = format!("outfit{}.", m.outfit);
        let mut kept: Vec<Value> = records(card)
            .into_iter()
            .filter(|item| {
                let p = property(item);
                let Some(rest) = p.strip_prefix(&prefix) else {
                    return true;
                };
                match of(rest) {
                    _ if m.whole => false,
                    Of::Clothing(k) => !m.takes_clothing(k),
                    Of::Accessory(s) => !m.replaces(s),
                    Of::Other => true,
                }
            })
            .collect();
        for item in records(file) {
            let p = property(&item);
            let name = match of(&p) {
                _ if m.whole => format!("{prefix}{p}"),
                Of::Clothing(k) if m.takes_clothing(k) => format!("{prefix}{p}"),
                Of::Accessory(s) => match m.target(s) {
                    Some(t) => format!("{prefix}accessory{t}{}", &p[format!("accessory{s}").len()..]),
                    None => continue,
                },
                _ => continue,
            };
            kept.push(renamed(&item, &name));
        }
        let version = file.get(RESOLVER_KEY).map(|p| p.version);
        if kept.is_empty() {
            card.remove(RESOLVER_KEY);
            return;
        }
        let data = card.entry(RESOLVER_KEY.into()).or_insert_with(|| PluginData {
            version: version.unwrap_or(0),
            ..Default::default()
        });
        data.data.insert("info".into(), Value::Array(kept));
    }

    #[cfg(test)]
    pub fn properties(ext: &ExtData) -> Vec<String> {
        records(ext).iter().map(property).collect()
    }

    #[cfg(test)]
    mod tests {
        use super::*;

        #[test]
        fn properties_name_their_part() {
            assert_eq!(of("ChaFileClothes.ClothesShoesInner"), Of::Clothing(7));
            assert_eq!(of("ChaFileClothes.ClothesShorts"), Of::Clothing(3));
            assert_eq!(of("ChaFileClothes.ClothesSailorSubB"), Of::Clothing(0));
            assert_eq!(of("ChaFileClothes.ClothesBraEmblem2"), Of::Clothing(2));
            assert_eq!(of("ChaFileClothes.ClothesPantsPattern1"), Of::Clothing(5));
            assert_eq!(of("accessory12.ChaFileAccessory.PartsInfo.id"), Of::Accessory(12));
            assert_eq!(of("ChaFileMakeup.CheekId"), Of::Other);
        }
    }
}

// Helpers the modules share for their data.

/// A value as the nested MessagePack blob plugins store.
pub(crate) fn encode(v: &Value) -> Value {
    let mut bytes = Vec::new();
    rmpv::encode::write_value(&mut bytes, v).expect("writing to a Vec");
    Value::Binary(bytes)
}

/// Sets a string key of a map value, adding it when missing.
pub(crate) fn set_key(v: &mut Value, key: &str, to: Value) {
    let Value::Map(entries) = v else { return };
    match entries.iter_mut().find(|(k, _)| k.as_str() == Some(key)) {
        Some(entry) => entry.1 = to,
        None => entries.push((key.into(), to)),
    }
}

/// Sets an entry of a map keyed by numbers (an outfit or a slot); `None`
/// removes it.
pub(crate) fn set_numbered(v: &mut Value, key: usize, to: Option<Value>) {
    if !v.is_map() {
        *v = Value::Map(Vec::new());
    }
    let Value::Map(entries) = v else { return };
    entries.retain(|(k, _)| k.as_u64() != Some(key as u64));
    if let Some(to) = to {
        entries.push((Value::from(key as u64), to));
    }
}

/// The entry of a map keyed by numbers.
pub(crate) fn numbered(v: &Value, key: usize) -> Option<&Value> {
    v.as_map()?
        .iter()
        .find(|(k, _)| k.as_u64() == Some(key as u64))
        .map(|(_, v)| v)
}

/// Stores `value` as the nested blob `field` of a plugin's data, making the
/// plugin's entry when the card has none; `None` removes the field.
pub(crate) fn put_nested(card: &mut ExtData, plugin: &str, version: i64, field: &str, value: Option<Value>) {
    match value {
        Some(v) => {
            let data = card.entry(plugin.into()).or_insert_with(|| PluginData {
                version,
                ..Default::default()
            });
            data.data.insert(field.into(), encode(&v));
        }
        None => {
            if let Some(data) = card.get_mut(plugin) {
                data.data.remove(field);
            }
        }
    }
}

/// The plugin's version in a file, for an entry the card lacks.
pub(crate) fn version_of(file: &ExtData, plugin: &str, default: i64) -> i64 {
    file.get(plugin).map_or(default, |p| p.version)
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use rk_card::{Accessories, Clothes, ClothesPart, Coordinate};

    pub fn acc(kind: i32, id: i32) -> AccessoryPart {
        AccessoryPart {
            kind,
            id,
            ..Default::default()
        }
    }

    pub fn coordinate(top: i32, accs: Vec<AccessoryPart>) -> Coordinate {
        let mut parts = vec![ClothesPart::default(); 9];
        parts[0].id = top;
        parts[1].id = top + 1;
        Coordinate {
            clothes: Clothes {
                parts,
                sub_parts_id: vec![top, top, top],
                ..Default::default()
            },
            accessory: Accessories {
                parts: accs,
                ..Default::default()
            },
            enable_makeup: false,
            makeup: Default::default(),
        }
    }

    pub fn card(outfits: usize) -> Card {
        let mut card = as_card(&file(coordinate(0, vec![]), ExtData::new()));
        card.coordinates = (0..outfits)
            .map(|i| coordinate(10 * i as i32 + 10, vec![acc(121, 1), acc(122, 2)]))
            .collect();
        card
    }

    pub fn file(coordinate: Coordinate, ext: ExtData) -> CoordinateFile {
        CoordinateFile {
            image_len: 0,
            version: "0.0.0".into(),
            name: "Test".into(),
            coordinate,
            ext,
        }
    }

    fn ids(list: &[AccessoryPart]) -> Vec<i32> {
        list.iter().map(|a| if a.is_empty() { 0 } else { a.id }).collect()
    }

    fn padded(mut v: Vec<i32>) -> Vec<i32> {
        v.resize(v.len().max(20), 0);
        v
    }

    fn list(ids: &[i32]) -> Vec<AccessoryPart> {
        let mut out: Vec<AccessoryPart> = ids
            .iter()
            .map(|&id| {
                if id == 0 {
                    AccessoryPart::default()
                } else {
                    acc(122, id)
                }
            })
            .collect();
        out.resize_with(out.len().max(20), AccessoryPart::default);
        out
    }

    fn parts(add: bool, keep_hair: bool, slots: Slots) -> Parts {
        Parts {
            clothes: [false; 9],
            accessories: slots,
            add,
            keep_hair,
            ..Parts::whole()
        }
    }

    #[test]
    fn add_puts_accessories_in_free_slots() {
        let mut target = list(&[1, 2, 0, 0]);
        let source = list(&[7, 0, 8, 9]);
        let moves = place_accessories(&mut target, &source, &parts(true, false, Slots::All), &mut |_| false);
        // 7 meets a worn slot and is queued; 8 and 9 land on free ones,
        // then 7 takes the first free slot left.
        assert_eq!(ids(&target), padded(vec![1, 2, 8, 9, 7]));
        assert_eq!(moves, vec![(2, 2), (3, 3), (0, 4)]);
    }

    #[test]
    fn replace_overwrites_the_slot_of_its_number() {
        let mut target = list(&[1, 2, 3]);
        let source = list(&[7, 0, 8]);
        let moves = place_accessories(&mut target, &source, &parts(false, false, Slots::All), &mut |_| false);
        // An empty file slot empties the card's.
        assert_eq!(ids(&target), padded(vec![7, 0, 8]));
        assert_eq!(moves, vec![(0, 0), (1, 1), (2, 2)]);
    }

    #[test]
    fn kept_hair_stays_and_the_file_accessory_moves_on() {
        let mut target = list(&[1, 2, 0]);
        let source = list(&[7, 8, 0]);
        let moves = place_accessories(&mut target, &source, &parts(false, true, Slots::All), &mut |s| s == 0);
        assert_eq!(ids(&target), padded(vec![1, 8, 7]));
        assert_eq!(moves, vec![(1, 1), (0, 2)]);
    }

    #[test]
    fn only_ticked_slots_move() {
        let mut target = list(&[1, 2, 3]);
        let source = list(&[7, 8, 9]);
        let moves = place_accessories(
            &mut target,
            &source,
            &parts(false, false, Slots::Some(vec![1])),
            &mut |_| false,
        );
        assert_eq!(ids(&target), padded(vec![1, 8, 3]));
        assert_eq!(moves, vec![(1, 1)]);
        let moves = place_accessories(&mut target, &source, &parts(false, false, Slots::None), &mut |_| false);
        assert!(moves.is_empty());
    }

    #[test]
    fn a_full_list_grows_past_twenty_and_trims() {
        let mut target = list(&[1; 20]);
        let source = list(&[0, 5, 0, 6]);
        let moves = place_accessories(&mut target, &source, &parts(true, false, Slots::All), &mut |_| false);
        assert_eq!(target.len(), 22);
        assert_eq!(ids(&target[20..]), vec![5, 6]);
        assert_eq!(moves, vec![(1, 20), (3, 21)]);
        // Slots above twenty in the file, into a card with room.
        let mut source = list(&[0; 25]);
        source[24] = acc(124, 9);
        let mut target = list(&[1]);
        let moves = place_accessories(&mut target, &source, &parts(false, false, Slots::All), &mut |_| false);
        assert_eq!(target.len(), 25);
        assert_eq!(moves.last(), Some(&(24, 24)));
        // Replacing the last slots with empty ones shortens the list.
        let mut target = list(&[1; 23]);
        let source = list(&[0; 23]);
        place_accessories(
            &mut target,
            &source,
            &parts(false, false, Slots::Some(vec![20, 21, 22])),
            &mut |_| false,
        );
        assert_eq!(target.len(), 20);
    }

    #[test]
    fn a_whole_load_replaces_the_outfit_and_takes_makeup() {
        let mut card = card(3);
        let mut co = coordinate(500, vec![acc(123, 9)]);
        co.enable_makeup = true;
        co.makeup.lip_id = 4;
        let f = file(co, ExtData::new());
        apply(
            &mut card,
            &[Load {
                file: &f,
                outfit: 1,
                parts: Parts::whole(),
            }],
            &mut |_, _, _| unreachable!(),
        );
        let co = &card.coordinates[1];
        assert_eq!(co.clothes.parts[0].id, 500);
        assert_eq!(ids(&co.accessory.parts), padded(vec![9]));
        assert!(co.enable_makeup);
        assert_eq!(co.makeup.lip_id, 4);
        // The other outfits are untouched.
        assert_eq!(card.coordinates[0].clothes.parts[0].id, 10);
        assert_eq!(card.coordinates[2].clothes.parts[0].id, 30);
    }

    #[test]
    fn partial_loads_stack_and_leave_makeup() {
        let mut card = card(2);
        let mut a = coordinate(500, vec![acc(123, 7)]);
        a.enable_makeup = true;
        let b = coordinate(600, vec![AccessoryPart::default(), acc(124, 8)]);
        let (fa, fb) = (file(a, ExtData::new()), file(b, ExtData::new()));
        let mut top = parts(false, false, Slots::None);
        top.clothes[0] = true;
        let mut bottom = parts(true, false, Slots::All);
        bottom.clothes[1] = true;
        apply(
            &mut card,
            &[
                Load {
                    file: &fa,
                    outfit: 0,
                    parts: top,
                },
                Load {
                    file: &fb,
                    outfit: 0,
                    parts: bottom,
                },
            ],
            &mut |_, _, _| false,
        );
        let co = &card.coordinates[0];
        // The top and its sub parts from the first file, the bottom from
        // the second, the rest the card's.
        assert_eq!(co.clothes.parts[0].id, 500);
        assert_eq!(co.clothes.sub_parts_id, vec![500; 3]);
        assert_eq!(co.clothes.parts[1].id, 601);
        assert_eq!(co.clothes.parts[2].id, 0);
        // Slot 1 is worn, so the second file's accessory went to slot 2.
        assert_eq!(ids(&co.accessory.parts), padded(vec![1, 2, 8]));
        assert!(!co.enable_makeup);
    }

    #[test]
    fn a_load_for_a_missing_outfit_is_passed_over() {
        let mut card = card(1);
        let f = file(coordinate(500, vec![]), ExtData::new());
        apply(
            &mut card,
            &[Load {
                file: &f,
                outfit: 4,
                parts: Parts::whole(),
            }],
            &mut |_, _, _| false,
        );
        assert_eq!(card.coordinates.len(), 1);
        assert_eq!(card.coordinates[0].clothes.parts[0].id, 10);
    }

    fn record(property: &str) -> Value {
        encode(&Value::Map(vec![
            ("ModID".into(), "mod".into()),
            ("Property".into(), property.into()),
        ]))
    }

    fn resolver(props: &[&str]) -> ExtData {
        let mut p = PluginData::default();
        p.data
            .insert("info".into(), Value::Array(props.iter().map(|p| record(p)).collect()));
        let mut ext = ExtData::new();
        ext.insert(rk_vfs::items::RESOLVER_KEY.into(), p);
        ext
    }

    #[test]
    fn resolver_records_are_renamed_to_the_outfit() {
        let mut card = resolver(&[
            "ChaFileFace.HeadID",
            "outfit0.ChaFileClothes.ClothesTop",
            "outfit1.ChaFileClothes.ClothesTop",
            "outfit1.ChaFileClothes.ClothesBot",
            "outfit1.accessory0.ChaFileAccessory.PartsInfo.id",
            "outfit1.accessory3.ChaFileAccessory.PartsInfo.id",
        ]);
        let file = resolver(&[
            "ChaFileClothes.ClothesTop",
            "ChaFileClothes.ClothesSocks",
            "accessory0.ChaFileAccessory.PartsInfo.id",
            "accessory1.ChaFileAccessory.PartsInfo.id",
        ]);
        let mut clothes = [false; 9];
        clothes[0] = true;
        let m = Merge {
            outfit: 1,
            outfits: 2,
            whole: false,
            clothes,
            moves: vec![(1, 3)],
        };
        let mut partial = card.clone();
        rk_vfs_resolver::set_outfit(&mut partial, &file, &m);
        assert_eq!(
            rk_vfs_resolver::properties(&partial),
            vec![
                "ChaFileFace.HeadID",
                "outfit0.ChaFileClothes.ClothesTop",
                "outfit1.ChaFileClothes.ClothesBot",
                "outfit1.accessory0.ChaFileAccessory.PartsInfo.id",
                "outfit1.ChaFileClothes.ClothesTop",
                "outfit1.accessory3.ChaFileAccessory.PartsInfo.id",
            ]
        );
        // What the item lookup reads from it.
        let infos = rk_vfs::items::resolve_infos(&partial);
        assert_eq!(infos["outfit1.accessory3.ChaFileAccessory.PartsInfo.id"].guid, "mod");
        let whole = Merge {
            whole: true,
            moves: vec![],
            ..m
        };
        rk_vfs_resolver::set_outfit(&mut card, &file, &whole);
        assert_eq!(
            rk_vfs_resolver::properties(&card),
            vec![
                "ChaFileFace.HeadID",
                "outfit0.ChaFileClothes.ClothesTop",
                "outfit1.ChaFileClothes.ClothesTop",
                "outfit1.ChaFileClothes.ClothesSocks",
                "outfit1.accessory0.ChaFileAccessory.PartsInfo.id",
                "outfit1.accessory1.ChaFileAccessory.PartsInfo.id",
            ]
        );
    }
}
