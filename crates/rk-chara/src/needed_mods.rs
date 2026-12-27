// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The mods a card needs, as files: zipmods, or AiComi's archives.

use rk_card::{map_get, Card, Value};
use rk_vfs::index::{mod_info, Migration, MigrationKind};
use rk_vfs::{resolve::card_items, Game, Lookup};
use std::collections::BTreeSet;
use std::path::{Path, PathBuf};

/// A mod on disk.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ModFile {
    pub guid: String,
    pub version: String,
    pub path: PathBuf,
    pub size: u64,
}

impl ModFile {
    /// Whether both are the same mod, in whatever version. A modder can give
    /// their Koikatsu and AiComi mods one name.
    pub fn same_mod(&self, other: &Self) -> bool {
        self.guid == other.guid && is_archive(&self.path) == is_archive(&other.path)
    }
}

/// Whether the file is an AiComi mod archive, else a zipmod.
fn is_archive(file: &Path) -> bool {
    file.extension().is_some_and(|x| x.eq_ignore_ascii_case("stp"))
}

/// The mod in a file; `None` when it holds none.
pub fn read(file: &Path) -> Option<ModFile> {
    let (guid, version) = if is_archive(file) {
        crate::aicomi::mods::package_of(file)?
    } else {
        let info = mod_info(file)?;
        (info.guid, info.version)
    };
    Some(ModFile {
        guid,
        version,
        size: file.metadata().map_or(0, |m| m.len()),
        path: file.to_owned(),
    })
}

/// The mods a card needs: the installed ones, one per GUID, and the GUIDs
/// of the ones that are not installed.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Needed {
    pub mods: Vec<ModFile>,
    pub missing: Vec<String>,
}

impl Needed {
    /// Adds what something else needs, each mod once.
    pub fn add(&mut self, more: Needed) {
        for m in more.mods {
            if !self.mods.contains(&m) {
                self.mods.push(m);
            }
        }
        for guid in more.missing {
            if !self.missing.contains(&guid) {
                self.missing.push(guid);
            }
        }
    }
}

/// The installed mods a GUID named by a card leads to, following the
/// migrations other mods declare for it, and whether it leads nowhere.
/// A GUID that a mod tells Sideloader to strip stands for the game's own
/// items and needs nothing.
pub fn settle(guid: &str, installed: &dyn Fn(&str) -> bool, migrations: &[Migration]) -> (Vec<String>, bool) {
    let mut found = Vec::new();
    if installed(guid) {
        found.push(guid.to_owned());
    }
    let mut stripped = false;
    for m in migrations.iter().filter(|m| m.guid_old == guid) {
        match m.kind {
            MigrationKind::StripAll => stripped = true,
            _ if installed(&m.guid_new) && !found.contains(&m.guid_new) => found.push(m.guid_new.clone()),
            _ => {}
        }
    }
    let missing = found.is_empty() && !stripped;
    (found, missing)
}

/// The shaders a card's MaterialEditor data switches materials to.
fn shader_names(card: &Card) -> Vec<String> {
    let Some(plugin) = card.ext.get(crate::material_editor::KEY) else {
        return Vec::new();
    };
    let Some(Value::Array(list)) = plugin.nested("MaterialShaderList") else {
        return Vec::new();
    };
    list.iter()
        .filter_map(|e| map_get(e, "ShaderName").and_then(Value::as_str))
        .map(str::to_owned)
        .collect()
}

/// The zipmods a Koikatsu card needs.
///
/// Every item the card names, in every outfit, is looked up in the item
/// database, as `rk resolve` does, and the mods the found items come from
/// are the ones needed. To these come the mods the card's Sideloader records
/// name by GUID, the mods that bring the shaders its MaterialEditor data
/// switches to, and the mod of the body its Uncensor Selector data asks for.
pub fn of_koikatsu(game: &Game, card: &Card) -> Needed {
    let index = &game.assets.index;
    let mut used: BTreeSet<u32> = BTreeSet::new();
    let mut missing: BTreeSet<String> = BTreeSet::new();

    // Every part of every outfit, the face, the body and the hair.
    let items = card_items(&game.items, card);
    for slot in &items.slots {
        match &slot.lookup {
            Lookup::Found(item) => used.extend(item.mod_idx),
            Lookup::MissingMod { guid, .. } => {
                missing.insert(guid.clone());
            }
            Lookup::Missing { .. } => {}
        }
    }
    // Every mod the Sideloader records name, also for what no slot above
    // covers, such as the accessories plugins add.
    let position = |guid: &str| index.mods.iter().position(|m| m.guid == guid);
    for info in items.infos.values().filter(|i| !i.guid.is_empty()) {
        let (found, lost) = settle(&info.guid, &|g| position(g).is_some(), &index.migrations);
        used.extend(found.iter().filter_map(|g| position(g)).map(|i| i as u32));
        if lost {
            missing.insert(info.guid.clone());
        }
    }
    // Shaders MaterialEditor takes from zipmods.
    for name in shader_names(card) {
        used.extend(index.me_shaders.get(&name).and_then(|s| s.mod_idx));
    }
    // The body Uncensor Selector was told to use.
    let uncensors = game.assets.uncensors();
    if let Some(guid) = crate::uncensor_selector::stored_body(&card.ext, uncensors) {
        match uncensors.body(&guid) {
            Some(body) => used.extend(body.mod_idx),
            None => {
                missing.insert(guid);
            }
        }
    }

    let mods = used
        .into_iter()
        .map(|m| {
            let info = &index.mods[m as usize];
            // A mod of the game is listed relative to it, any other in full.
            let path = index.game_dir.join(&info.path);
            ModFile {
                guid: info.guid.clone(),
                version: info.version.clone(),
                size: path.metadata().map_or(0, |m| m.len()),
                path,
            }
        })
        .collect();
    Needed {
        mods,
        missing: missing.into_iter().collect(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_guid_follows_migrations_to_an_installed_mod() {
        let migration = |kind, old: &str, new: &str| Migration {
            kind,
            guid_old: old.to_owned(),
            guid_new: new.to_owned(),
            category: 0,
            id_old: 0,
            id_new: 0,
        };
        let migrations = [
            migration(MigrationKind::MigrateAll, "old.hair", "new.hair"),
            migration(MigrationKind::Migrate, "old.top", "gone.top"),
            migration(MigrationKind::StripAll, "official.dlc", ""),
        ];
        let installed = |guid: &str| ["new.hair", "plain"].contains(&guid);
        assert_eq!(
            settle("plain", &installed, &migrations),
            (vec!["plain".to_owned()], false)
        );
        assert_eq!(
            settle("old.hair", &installed, &migrations),
            (vec!["new.hair".to_owned()], false)
        );
        // Moved to a mod that is not installed either: missing.
        assert_eq!(settle("old.top", &installed, &migrations), (vec![], true));
        // Stripped: the game's own items, nothing to bring.
        assert_eq!(settle("official.dlc", &installed, &migrations), (vec![], false));
        assert_eq!(settle("unknown", &installed, &migrations), (vec![], true));
    }
}
