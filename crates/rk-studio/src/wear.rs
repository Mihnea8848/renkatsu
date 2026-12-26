// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the Properties panel and the Character palette share about a
//! character's accessories and its card: the switches of each accessory
//! and group, and the list of cards to replace it with.

use crate::scene::{show_accessory, AccessoryShown};
use crate::state::{Look, State};
use crate::widgets;
use egui::Ui;
use rk_chara::accessories::Accessories;
use rk_chara::clothes_state::States;
use std::path::{Path, PathBuf};

/// How a slot is named: its number and the item list's name, as
/// StudioAccessoryNames names it, or the slot alone.
pub fn slot_name(slot: usize, name: &str) -> String {
    if name.is_empty() {
        format!("Slot {}", slot + 1)
    } else {
        format!("{:02} {name}", slot + 1)
    }
}

/// Shows or hides a slot by hand. What Accessory States would show anyway
/// is left to it, so that the plugin sets it again when the clothes change.
pub fn set_shown(
    list: &mut Vec<AccessoryShown>,
    built: &Accessories,
    states: &States,
    outfit: usize,
    slot: usize,
    shown: bool,
) {
    let default = built
        .list
        .iter()
        .zip(built.defaults(states))
        .find(|(a, _)| a.slot == slot)
        .is_some_and(|(_, d)| d);
    show_accessory(list, outfit, slot, (shown != default).then_some(shown));
}

/// All of the outfit's accessories on or off, as ClothingStateMenu's
/// `SetAccessoryStateAll`.
pub fn set_all(list: &mut Vec<AccessoryShown>, built: &Accessories, states: &States, outfit: usize, shown: bool) {
    for a in &built.list {
        set_shown(list, built, states, outfit, a.slot, shown);
    }
}

/// Puts a custom group in `state`, as the plugin's button does
/// (`Custom_Groups`): each of its slots shows as its ranges say.
pub fn set_group(
    list: &mut Vec<AccessoryShown>,
    built: &Accessories,
    states: &States,
    outfit: usize,
    kind: i64,
    state: i64,
) {
    for (slot, shown) in built.group_at(kind, state) {
        set_shown(list, built, states, outfit, slot, shown);
    }
}

/// The state a group's slots are all in, if any.
pub fn group_state(built: &Accessories, shown: &[bool], kind: i64, count: usize) -> Option<usize> {
    let now = |slot: usize| {
        built
            .list
            .iter()
            .position(|a| a.slot == slot)
            .and_then(|i| shown.get(i).copied())
    };
    (0..count).find(|&s| {
        built
            .group_at(kind, s as i64)
            .iter()
            .all(|&(slot, on)| now(slot) == Some(on))
    })
}

/// What the plugin does when a piece of clothing changes state
/// (`ChangedOutfit`): the slots bound to it show as their ranges say, over
/// what was switched by hand.
pub fn clothes_changed(list: &mut Vec<AccessoryShown>, built: &Accessories, outfit: usize, was: &States, now: &States) {
    for kind in (0..was.len()).filter(|&k| was[k] != now[k]) {
        for slot in built.bound_to(kind) {
            show_accessory(list, outfit, slot, None);
        }
    }
}

/// Replaces the card of a character (`crate::scene::Content::replace_card`)
/// and, as CharaStudio does (`OCIChar.ChangeChara`), names it after the
/// new card, unless it was renamed by hand. Returns whether it changed.
pub fn replace(st: &State, object: &mut crate::scene::Object, file: PathBuf, body_only: bool) -> bool {
    let name_of = |f: &Path| {
        st.library
            .characters
            .iter()
            .find(|c| c.file == f)
            .map(|c| c.name.clone())
    };
    let old = match &object.content {
        crate::scene::Content::Character { card, .. } => name_of(card),
        _ => None,
    };
    let new = name_of(&file);
    let outfits = rk_chara::import::Card::load(&st.project.resolve(&file)).map(|c| c.outfits());
    if !object.content.replace_card(file, body_only) {
        return false;
    }
    if let (crate::scene::Content::Character { outfit, .. }, Ok(outfits), false) =
        (&mut object.content, outfits, body_only)
    {
        if *outfit >= outfits {
            *outfit = 0;
        }
    }
    if let (Some(old), Some(new)) = (old, new) {
        if object.name == old {
            object.name = new;
        }
    }
    true
}

/// The id under which the choice to replace the body and face only is
/// kept while the studio runs.
fn body_only_id() -> egui::Id {
    egui::Id::new("replace body and face only")
}

/// Why a card or an outfit file cannot be chosen.
const CUT_OTHERWISE: &str = "The clothes do not fit this body";

/// The project's cards to replace a character's with, and the choice to
/// replace its body and face only. Returns the card chosen and that
/// choice.
pub fn card_items(ui: &mut Ui, k: &Look, st: &State, card: &Path) -> Option<(PathBuf, bool)> {
    let mut body_only = ui.data(|d| d.get_temp::<bool>(body_only_id())).unwrap_or(false);
    if widgets::check_item(ui, k, body_only, "Body and face only", "").clicked() {
        body_only = !body_only;
        ui.data_mut(|d| d.insert_temp(body_only_id(), body_only));
    }
    ui.separator();
    let mut chosen = None;
    egui::ScrollArea::vertical().max_height(420.0).show(ui, |ui| {
        for entry in &st.library.characters {
            // The folder tells cards of one name apart.
            let rel = entry.file.to_string_lossy().replace('\\', "/");
            let folder = crate::content::parent(&rel)
                .strip_prefix(crate::project::CHARACTERS)
                .unwrap_or_default()
                .trim_start_matches('/')
                .replace('/', " / ");
            let fits = !body_only || st.library.fits(card, &entry.file);
            let item = ui.add_enabled_ui(fits, |ui| {
                widgets::check_item(ui, k, entry.file == card, &entry.name, &folder)
            });
            if item.inner.on_disabled_hover_text(CUT_OTHERWISE).clicked() {
                chosen = Some((entry.file.clone(), body_only));
                ui.close();
            }
        }
    });
    chosen
}

/// The garments as the menus name them, in the game's order.
pub const GARMENTS: [&str; 9] = [
    "Top",
    "Bottom",
    "Bra",
    "Underwear",
    "Gloves",
    "Pantyhose",
    "Socks",
    "Indoor shoes",
    "Outdoor shoes",
];

/// What of an outfit file is taken, kept while the studio runs: the
/// toggles of CoordinateLoadOption.
#[derive(Debug, Clone, PartialEq, Eq)]
struct Taken {
    clothes: [bool; 9],
    accessories: bool,
    add: bool,
    keep_hair: bool,
}

impl Default for Taken {
    fn default() -> Self {
        Taken {
            clothes: [true; 9],
            accessories: true,
            add: false,
            keep_hair: false,
        }
    }
}

fn taken_id() -> egui::Id {
    egui::Id::new("outfit file parts")
}

/// What the menu of an outfit file offers of it.
#[derive(Clone)]
struct FileParts {
    /// The accessory slots, by number and item name.
    slots: Vec<(usize, String)>,
    has_looks: bool,
}

/// Read once per file while the studio runs, and again once the content
/// that names the accessories is open.
fn file_parts(ui: &Ui, st: &State, path: &Path) -> std::sync::Arc<FileParts> {
    let game = st.games.ready(&st.project.mods_dir());
    let open = (game.is_some(), rk_chara::aicomi::opened().is_some());
    let id = egui::Id::new(("outfit file parts", path, open));
    if let Some(parts) = ui.data(|d| d.get_temp::<std::sync::Arc<FileParts>>(id)) {
        return parts;
    }
    let file = rk_chara::import::Outfit::load(path).ok();
    let slots = file
        .as_ref()
        .map(|f| f.accessories(game.as_deref()))
        .unwrap_or_default();
    let parts = std::sync::Arc::new(FileParts {
        slots: slots.into_iter().map(|(i, name)| (i, slot_name(i, &name))).collect(),
        has_looks: file.is_some_and(|f| f.has_looks()),
    });
    ui.data_mut(|d| d.insert_temp(id, parts.clone()));
    parts
}

/// What the outfit file menu asks for.
pub enum OutfitPick {
    PutOn(crate::scene::OutfitFile),
    /// Back to the card's own outfit.
    TakeOff,
}

/// The project's outfit files to put on outfit `outfit`, and what of them
/// is taken: the garments, the accessories, adding them to free slots or
/// replacing, keeping hair accessories, and per file its accessory slots.
/// `card` is the character's, `worn` says whether files are on the outfit
/// now.
pub fn outfit_items(ui: &mut Ui, k: &Look, st: &State, card: &Path, outfit: usize, worn: bool) -> Option<OutfitPick> {
    let mut taken = ui.data(|d| d.get_temp::<Taken>(taken_id())).unwrap_or_default();
    let before = taken.clone();
    let mut chosen = None;
    for (i, name) in GARMENTS.iter().enumerate() {
        if widgets::check_item(ui, k, taken.clothes[i], name, "").clicked() {
            taken.clothes[i] = !taken.clothes[i];
        }
    }
    if widgets::check_item(ui, k, taken.accessories, "Accessories", "").clicked() {
        taken.accessories = !taken.accessories;
    }
    ui.add_enabled_ui(taken.accessories, |ui| {
        if widgets::check_item(ui, k, taken.add, "Add to free slots", "").clicked() {
            taken.add = !taken.add;
        }
        if widgets::check_item(ui, k, taken.keep_hair, "Keep hair accessories", "").clicked() {
            taken.keep_hair = !taken.keep_hair;
        }
    });
    if taken != before {
        ui.data_mut(|d| d.insert_temp(taken_id(), taken.clone()));
    }
    ui.separator();
    if st.library.outfits.is_empty() {
        ui.label(egui::RichText::new("No outfits in the project").color(k.t.text_dim));
    }
    egui::ScrollArea::vertical().max_height(420.0).show(ui, |ui| {
        for entry in &st.library.outfits {
            if !st.library.fits(&entry.file, card) {
                widgets::menu_item_why(
                    ui,
                    k,
                    crate::kinds::Kind::Outfit.glyph(),
                    &entry.name,
                    "",
                    false,
                    CUT_OTHERWISE,
                );
                continue;
            }
            widgets::menu_sub(ui, k, crate::kinds::Kind::Outfit.glyph(), &entry.name, |ui| {
                let FileParts { slots, has_looks } = &*file_parts(ui, st, &entry.path);
                let looks_id = egui::Id::new(("outfit file looks", &entry.path));
                let mut looks: [bool; 2] = ui.data(|d| d.get_temp(looks_id)).unwrap_or_default();
                let off_id = egui::Id::new(("outfit file slots off", &entry.path));
                let mut off: Vec<usize> = ui.data(|d| d.get_temp(off_id)).unwrap_or_default();
                let ready = taken.accessories || taken.clothes.contains(&true) || looks.contains(&true);
                if widgets::menu_item(ui, k, "", "Put on", "", ready) {
                    let accessories = if !taken.accessories {
                        rk_chara::coordinate_file::Slots::None
                    } else if off.is_empty() {
                        rk_chara::coordinate_file::Slots::All
                    } else {
                        let all = 0..slots.last().map_or(0, |s| s.0 + 1).max(40);
                        rk_chara::coordinate_file::Slots::Some(all.filter(|s| !off.contains(s)).collect())
                    };
                    chosen = Some(OutfitPick::PutOn(crate::scene::OutfitFile {
                        outfit,
                        file: entry.file.clone(),
                        clothes: taken.clothes,
                        accessories,
                        add: taken.accessories && taken.add,
                        keep_hair: taken.accessories && taken.keep_hair,
                        hair: looks[0],
                        makeup: looks[1],
                    }));
                }
                if *has_looks {
                    ui.separator();
                    for (on, name) in looks.iter_mut().zip(["Hair", "Makeup"]) {
                        if widgets::check_item(ui, k, *on, name, "").clicked() {
                            *on = !*on;
                            ui.data_mut(|d| d.insert_temp(looks_id, looks));
                            break;
                        }
                    }
                }
                if taken.accessories && !slots.is_empty() {
                    ui.separator();
                    let before = off.clone();
                    egui::ScrollArea::vertical().max_height(360.0).show(ui, |ui| {
                        for (slot, name) in slots.iter() {
                            if widgets::check_item(ui, k, !off.contains(slot), name, "").clicked() {
                                match off.iter().position(|s| s == slot) {
                                    Some(at) => {
                                        off.remove(at);
                                    }
                                    None => off.push(*slot),
                                }
                            }
                        }
                    });
                    if off != before {
                        ui.data_mut(|d| d.insert_temp(off_id, off));
                    }
                }
            });
        }
    });
    ui.separator();
    if widgets::menu_item(ui, k, "", "Remove", "", worn) {
        chosen = Some(OutfitPick::TakeOff);
    }
    chosen
}

/// Carries out what the outfit file menu asked for on a character.
pub fn wear_pick(object: &mut crate::scene::Object, pick: OutfitPick, outfit: usize) -> bool {
    match pick {
        OutfitPick::PutOn(file) => object.content.put_on(file),
        OutfitPick::TakeOff => object.content.take_off(outfit),
    }
}

/// The name of what is on a character's outfit: the outfit file put on
/// last, by the name the project lists it under.
pub fn worn_name(st: &State, files: &[crate::scene::OutfitFile], outfit: usize) -> Option<String> {
    let last = files.iter().rev().find(|f| f.outfit == outfit)?;
    let name = st
        .library
        .outfits
        .iter()
        .find(|o| o.file == last.file)
        .map(|o| o.name.clone())
        .unwrap_or_else(|| last.file.file_stem().unwrap_or_default().to_string_lossy().into_owned());
    let more = files.iter().filter(|f| f.outfit == outfit).count() - 1;
    Some(if more > 0 { format!("{name} +{more}") } else { name })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::project::Project;
    use crate::scene::{Content, Scene};

    /// Clothes only go on the characters they are cut for, and a card with
    /// fewer outfits leaves none that is not there; skipped where a game is
    /// missing.
    #[test]
    fn clothes_stay_on_the_bodies_they_fit() {
        let (Ok(config), Ok(install)) = (rk_core::Config::load(), rk_chara::aicomi::shared()) else {
            return;
        };
        let female = config.game_dir.join("UserData/chara/female");
        let data = install.dir.join("DefaultData/0");
        let cards = [
            female.join("Simple.png"),
            female.join("Honest.png"),
            data.join("chara/female/AC_F_000.png"),
        ];
        let outfit = data.join("coordinate/female/AC_CDF_001.png");
        if !cards.iter().chain([&outfit]).all(|f| f.is_file()) {
            return;
        }
        let home = std::env::temp_dir().join(format!("renkatsu-wear-{}", std::process::id()));
        std::fs::create_dir_all(&home).unwrap();
        let mut project = Project::create(&home.join("P"), "P").unwrap();
        let mut import = |i: usize, name| PathBuf::from(project.import_card(&cards[i], name).unwrap());
        let (simple, honest, aicomi) = (import(0, "Simple"), import(1, "Honest"), import(2, "Other"));
        let outfit = PathBuf::from(project.import_outfit(&outfit).unwrap());
        let mut scene = Scene::new();
        let id = scene.add("Simple", Content::character(simple.clone()), None);
        let mut object = scene.get(id).unwrap().clone();
        let st = State::new(project, scene);

        assert!(st.library.fits(&honest, &simple) && st.library.fits(&outfit, &aicomi));
        assert!(!st.library.fits(&simple, &aicomi) && !st.library.fits(&outfit, &simple));

        if let Content::Character { outfit, .. } = &mut object.content {
            *outfit = 6;
        }
        let outfit_of = |object: &crate::scene::Object| match &object.content {
            Content::Character { outfit, .. } => *outfit,
            _ => unreachable!(),
        };
        assert!(replace(&st, &mut object, honest, false));
        assert_eq!(outfit_of(&object), 6);
        assert!(replace(&st, &mut object, aicomi, false));
        assert_eq!(outfit_of(&object), 0);
        let _ = std::fs::remove_dir_all(&home);
    }
}
