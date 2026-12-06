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
    if !object.content.replace_card(file, body_only) {
        return false;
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
            if widgets::check_item(ui, k, entry.file == card, &entry.name, &folder).clicked() {
                chosen = Some((entry.file.clone(), body_only));
                ui.close();
            }
        }
    });
    chosen
}
