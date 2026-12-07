// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The H positions in which AnimationLoader takes the heroine's shoes off.
//!
//! AnimationLoader reads a list of position keys from
//! `BepInEx/config/AnimationLoader/FootJob/FootJobAnimations.xml`
//! (`FootJobAnimations.Read`). When the H scene changes to a position
//! whose key is on the list (`ChangeAnimatorPrefix` on
//! `HSceneProc.ChangeAnimator`), it calls `SetClothesState(7, 3, true)` on
//! the heroine: her indoor shoes off, which takes the outdoor pair along.
//! A key is `guid-mode-controller-id` (`GetAnimationKey`): for the game's
//! own positions `com.illusion`, the `HFlag.EMode` name, the female's
//! controller (`paramFemale.path.file`) and the row's id; for a position
//! AnimationLoader adds, its manifest's guid, the mode, its
//! `ControllerFemale` and its `StudioId`, all ids written with three
//! digits (`D3`, so -1 is `-001`).
//!
//! The game itself takes shoes off by map (`MapDependent`), never by
//! position. Without the list file, no position takes them off.

use crate::dan_look::{added_key, rows, FEMALE_CONTROLLER, ID};
use std::collections::HashSet;
use std::path::{Path, PathBuf};

/// Where the list is, under the game's folder.
pub const LIST_FILE: &str = "BepInEx/config/AnimationLoader/FootJob/FootJobAnimations.xml";

/// The guid `GetAnimationKey` gives the game's own positions.
const GAME_GUID: &str = "com.illusion";

/// `HFlag.EMode`'s names as C# writes them, by number.
const MODE_NAMES: [&str; 10] = [
    "aibu",
    "houshi",
    "sonyu",
    "masturbation",
    "peeping",
    "lesbian",
    "houshi3P",
    "sonyu3P",
    "houshi3PMMF",
    "sonyu3PMMF",
];

/// The keys of a list file: the `string` elements of its `Animations`.
pub fn parse(xml: &str) -> HashSet<String> {
    let Ok(doc) = roxmltree::Document::parse(xml) else {
        return HashSet::new();
    };
    doc.descendants()
        .filter(|n| n.has_tag_name("Animations"))
        .flat_map(|n| {
            n.children()
                .filter(|c| c.is_element() && c.tag_name().name() == "string")
        })
        .filter_map(|n| n.text())
        .map(|t| t.trim().to_owned())
        .filter(|t| !t.is_empty())
        .collect()
}

/// A position's key, as `GetAnimationKey` writes it.
pub fn key(guid: &str, mode: i32, female_controller: &str, id: i32) -> Option<String> {
    let mode = MODE_NAMES.get(usize::try_from(mode).ok()?)?;
    // C#'s `D3` pads the digits, the sign comes before them.
    let id = if id < 0 {
        format!("-{:03}", id.unsigned_abs())
    } else {
        format!("{id:03}")
    };
    Some(format!("{guid}-{mode}-{female_controller}-{id}"))
}

/// The female halves of the positions on the list, by the controller that
/// names each half ([`crate::animations::Entry::position_controller`]),
/// lowercase.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct FootJobs(HashSet<String>);

impl FootJobs {
    /// The list's halves, from the user's install: none without the list
    /// file.
    pub fn read(game: &rk_vfs::Game, game_dir: &Path) -> FootJobs {
        let Ok(xml) = std::fs::read_to_string(list_path(game_dir)) else {
            return FootJobs::default();
        };
        let keys = parse(&xml);
        if keys.is_empty() {
            return FootJobs::default();
        }
        let added = rk_vfs::animation_loader::load(&game.assets.index);
        FootJobs::from_tables(&keys, |file| crate::dan_look::list_text(game, "h/list/", file), &added)
    }

    /// From the list's keys, the `AnimationInfo` tables as `text` gives
    /// them by name, and the positions AnimationLoader adds.
    pub fn from_tables(
        keys: &HashSet<String>,
        text: impl Fn(&str) -> String,
        added: &[rk_vfs::animation_loader::Position],
    ) -> FootJobs {
        let mut halves = HashSet::new();
        for mode in 0..MODE_NAMES.len() as i32 {
            for row in rows(&text(&format!("AnimationInfo_{mode:02}"))) {
                let cell = |i: usize| row.get(i).map(|c| c.trim()).unwrap_or_default();
                let (Ok(id), female) = (cell(ID).parse::<i32>(), cell(FEMALE_CONTROLLER)) else {
                    continue;
                };
                if !female.is_empty() && key(GAME_GUID, mode, female, id).is_some_and(|k| keys.contains(&k)) {
                    halves.insert(female.to_ascii_lowercase());
                }
            }
        }
        for p in added {
            if key(&p.guid, p.mode, &p.controller_female, p.studio_id).is_some_and(|k| keys.contains(&k)) {
                let half = added_key(&p.path_female, &p.controller_female);
                if !half.is_empty() {
                    halves.insert(half);
                }
            }
        }
        FootJobs(halves)
    }

    /// Whether the half a controller names takes her shoes off.
    pub fn takes_shoes_off(&self, controller: &str) -> bool {
        self.0.contains(&controller.to_ascii_lowercase())
    }

    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
    }
}

/// The list file under a game folder.
pub fn list_path(game_dir: &Path) -> PathBuf {
    game_dir.join(LIST_FILE)
}

#[cfg(test)]
mod tests {
    use super::*;

    const LIST: &str = r#"<FootJobAnimations xmlns="https://github.com/IllusionMods/AnimationLoader"
    xmlns:i="http://www.w3.org/2001/XMLSchema-instance">
    <Animations xmlns:a="http://schemas.microsoft.com/2003/10/Serialization/Arrays">
        <a:string>Animation_pack_lists-houshi-khh_f_92--001</a:string>
        <a:string>com.illusion-houshi-khh_f_54-054</a:string>
        <a:string>com.illusion-houshi3P-khh3_f_02_00-004</a:string>
    </Animations>
</FootJobAnimations>"#;

    #[test]
    fn the_list_is_read_as_animation_loader_writes_it() {
        let keys = parse(LIST);
        assert_eq!(keys.len(), 3);
        assert!(keys.contains("Animation_pack_lists-houshi-khh_f_92--001"));
        assert!(keys.contains("com.illusion-houshi3P-khh3_f_02_00-004"));
        assert!(parse("not xml").is_empty());
        assert_eq!(key("g", 1, "khh_f_92", -1).as_deref(), Some("g-houshi-khh_f_92--001"));
        assert_eq!(key("g", 2, "c", 27).as_deref(), Some("g-sonyu-c-027"));
        assert_eq!(key("g", 10, "c", 0), None);
    }

    #[test]
    fn the_listed_positions_name_her_halves() {
        let table = |name: &str| {
            let row = |id: &str, female: &str| {
                let mut cells = vec![""; 30];
                cells[ID] = id;
                cells[FEMALE_CONTROLLER] = female;
                cells.join("\t")
            };
            match name {
                "AnimationInfo_01" => [row("54", "khh_f_54"), row("55", "khh_f_55")].join("\r\n"),
                "AnimationInfo_06" => row("4", "khh3_f_02_00"),
                _ => String::new(),
            }
        };
        let added = |guid: &str, female: &str, studio_id: i32| rk_vfs::animation_loader::Position {
            mode: 1,
            controller_male: "khh_m_92".to_owned(),
            controller_female: female.to_owned(),
            path_male: "abdata/pack/m.unity3d".to_owned(),
            path_female: "abdata/pack/f.unity3d".to_owned(),
            studio_id,
            guid: guid.to_owned(),
            ..Default::default()
        };
        let feet = FootJobs::from_tables(
            &parse(LIST),
            table,
            &[
                added("Animation_pack_lists", "khh_f_92", -1),
                // The same controller under another guid is another position.
                added("other", "khh_f_93", -1),
            ],
        );
        assert!(feet.takes_shoes_off("khh_f_54"));
        assert!(feet.takes_shoes_off("KHH3_F_02_00"));
        assert!(!feet.takes_shoes_off("khh_f_55"), "not on the list");
        assert!(feet.takes_shoes_off(&added_key("abdata/pack/f.unity3d", "khh_f_92")));
        assert!(!feet.takes_shoes_off(&added_key("abdata/pack/f.unity3d", "khh_f_93")));
        assert!(
            !feet.takes_shoes_off(&added_key("abdata/pack/m.unity3d", "khh_m_92")),
            "his half"
        );
        // No list, nothing.
        assert!(FootJobs::from_tables(&HashSet::new(), table, &[]).is_empty());
    }
}
