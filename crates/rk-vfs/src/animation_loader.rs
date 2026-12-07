// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The H positions AnimationLoader adds to the main game, from the
//! `<AnimationLoader>` element of zipmod manifests. Each names the male's
//! and female's controllers and the H mode, and a donor position of that
//! mode whose data it borrows (`DonorPoseId`): the look-at file, the hit
//! files and the rest. What each zipmod holds is remembered in a cache file
//! of its own, keyed by path, size and time, as the uncensors are.

use crate::index::{cache_file, stamp, FileStamp, Index};
use rayon::prelude::*;
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::io::Read;

/// One added position.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Position {
    /// The H mode, as `HFlag.EMode` numbers them (houshi 1, sonyu 2, ...).
    pub mode: i32,
    pub controller_male: String,
    pub controller_female: String,
    /// The vanilla position of the same mode it borrows its data from;
    /// -1 when the manifest names none.
    pub donor: i32,
    /// The bundles the male's and the female's controllers are in.
    pub path_male: String,
    pub path_female: String,
    /// The name the position shows under (`AnimationName`), as given.
    pub name: String,
    /// Its category in CharaStudio's list; negative for a position the H
    /// scenes alone list.
    pub studio_id: i32,
    /// What a service position uses, as `KindHoushi` numbers it (hand 0,
    /// mouth 1, breasts 2, none -1).
    pub kind_houshi: i32,
    /// The manifest's guid.
    pub guid: String,
}

impl Default for Position {
    fn default() -> Position {
        Position {
            mode: 0,
            controller_male: String::new(),
            controller_female: String::new(),
            donor: -1,
            path_male: String::new(),
            path_female: String::new(),
            name: String::new(),
            studio_id: -1,
            kind_houshi: 0,
            guid: String::new(),
        }
    }
}

/// `HFlag.EMode`'s names, by number.
pub const MODES: [&str; 10] = [
    "aibu",
    "houshi",
    "sonyu",
    "masturbation",
    "peeping",
    "lesbian",
    "houshi3p",
    "sonyu3p",
    "houshi3pmmf",
    "sonyu3pmmf",
];

/// `HFlag.EMode` by its name.
fn mode_number(name: &str) -> Option<i32> {
    let name = name.trim().to_ascii_lowercase();
    MODES.iter().position(|m| *m == name).map(|i| i as i32)
}

/// `KindHoushi` by its name.
fn kind_number(name: &str) -> Option<i32> {
    match name.trim() {
        "Hand" => Some(0),
        "Mouth" => Some(1),
        "Breasts" => Some(2),
        "none" => Some(-1),
        _ => None,
    }
}

/// The positions in one manifest, as `SwapAnim.LoadXml` reads them: the
/// `Animation` elements right under `<AnimationLoader>` and under its
/// `<Koikatu>` elements, skipping those meant for another game
/// (`SpecificFor`). A field the manifest leaves out keeps the default of
/// `SwapAnimationInfo`: no Studio id (-1), no donor (-1), the hand for
/// `kindHoushi` and aibu for the mode; one it cannot read leaves the
/// position out, as the serializer throws on it.
pub fn parse(manifest: &str) -> Vec<Position> {
    let Ok(doc) = roxmltree::Document::parse(manifest) else {
        return Vec::new();
    };
    let child = |node: roxmltree::Node, name: &str| -> Option<String> {
        node.children()
            .find(|c| c.tag_name().name() == name)
            .map(|c| c.text().unwrap_or_default().trim().to_owned())
    };
    let text = |node: roxmltree::Node, name: &str| child(node, name).unwrap_or_default();
    let root = doc.root_element();
    let guid = text(root, "guid");
    let Some(al) = root.children().find(|n| n.tag_name().name() == "AnimationLoader") else {
        return Vec::new();
    };
    let lists = std::iter::once(al).chain(al.children().filter(|n| n.tag_name().name() == "Koikatu"));
    lists
        .flat_map(|list| list.children().filter(|n| n.tag_name().name() == "Animation"))
        .filter(|a| child(*a, "SpecificFor").is_none_or(|g| g.is_empty() || g == "Koikatu"))
        .filter_map(|a| {
            let number = |name: &str, default: i32| match child(a, name) {
                Some(n) => n.parse::<i32>().ok(),
                None => Some(default),
            };
            Some(Position {
                mode: match child(a, "Mode") {
                    Some(m) => mode_number(&m)?,
                    None => 0,
                },
                controller_male: text(a, "ControllerMale"),
                controller_female: text(a, "ControllerFemale"),
                donor: number("DonorPoseId", -1)?,
                path_male: text(a, "PathMale"),
                path_female: text(a, "PathFemale"),
                name: text(a, "AnimationName"),
                studio_id: number("StudioId", -1)?,
                kind_houshi: match child(a, "kindHoushi") {
                    Some(k) => kind_number(&k)?,
                    None => 0,
                },
                guid: guid.clone(),
            })
        })
        .collect()
}

/// Every position the mods in use add.
pub fn load(index: &Index) -> Vec<Position> {
    load_by_mod(index).into_iter().map(|(_, p)| p).collect()
}

/// Every position the mods in use add, each with the mod that adds it,
/// by its place in the index's mods.
pub fn load_by_mod(index: &Index) -> Vec<(u32, Position)> {
    #[derive(Default, Serialize, Deserialize)]
    struct Cache {
        version: u32,
        zips: HashMap<String, (FileStamp, Vec<Position>)>,
    }
    const VERSION: u32 = 2;
    let file = cache_file(&index.game_dir, "animation_loader");
    let mut cache: Cache = std::fs::read(&file)
        .ok()
        .and_then(|b| rmp_serde::from_slice(&b).ok())
        .filter(|c: &Cache| c.version == VERSION)
        .unwrap_or_default();
    cache.version = VERSION;
    let stamps: Vec<FileStamp> = index
        .mods
        .iter()
        .map(|m| stamp(&index.game_dir.join(&m.path)))
        .collect();
    let todo: Vec<usize> = (0..index.mods.len())
        .filter(|&i| cache.zips.get(&index.mods[i].path).is_none_or(|(s, _)| *s != stamps[i]))
        .collect();
    let scanned: Vec<(usize, Vec<Position>)> = todo
        .par_iter()
        .map(|&i| {
            let read = || -> Option<String> {
                let f = std::fs::File::open(index.game_dir.join(&index.mods[i].path)).ok()?;
                let mut zip = zip::ZipArchive::new(std::io::BufReader::new(f)).ok()?;
                let mut manifest = String::new();
                zip.by_name("manifest.xml").ok()?.read_to_string(&mut manifest).ok()?;
                Some(manifest)
            };
            (i, read().map(|m| parse(&m)).unwrap_or_default())
        })
        .collect();
    if !scanned.is_empty() {
        for (i, data) in scanned {
            cache.zips.insert(index.mods[i].path.clone(), (stamps[i].clone(), data));
        }
        if let Some(dir) = file.parent() {
            std::fs::create_dir_all(dir).ok();
        }
        if let Ok(bytes) = rmp_serde::to_vec(&cache) {
            std::fs::write(&file, bytes).ok();
        }
    }
    let mut out = Vec::new();
    for (i, m) in index.mods.iter().enumerate() {
        if let Some((_, positions)) = cache.zips.get(&m.path) {
            out.extend(positions.iter().map(|p| (i as u32, p.clone())));
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_manifest_lists_its_positions_with_their_donors() {
        let manifest = r#"<manifest><guid>x</guid><AnimationLoader>
            <Animation>
                <PathMale>h/anim/male/Leg_hold_M.unity3d</PathMale>
                <ControllerFemale>khs_f_n98</ControllerFemale>
                <ControllerMale>khs_m_n98</ControllerMale>
                <Mode>sonyu</Mode>
                <DonorPoseId>28</DonorPoseId>
            </Animation>
            <Animation><ControllerMale>bad</ControllerMale><Mode>nothing</Mode><DonorPoseId>1</DonorPoseId></Animation>
            <Koikatu>
                <Animation><ControllerMale>khh_m_x</ControllerMale><Mode>houshi</Mode><DonorPoseId>7</DonorPoseId></Animation>
            </Koikatu>
            <KoikatsuSunshine>
                <Animation><ControllerMale>other_game</ControllerMale><Mode>houshi</Mode></Animation>
            </KoikatsuSunshine>
            <Animation><ControllerMale>kks_only</ControllerMale><Mode>houshi</Mode><SpecificFor>KoikatsuSunshine</SpecificFor></Animation>
        </AnimationLoader></manifest>"#;
        let p = parse(manifest);
        assert_eq!(
            p.len(),
            2,
            "an unknown mode, another game's list and position are skipped"
        );
        assert_eq!(
            (p[0].mode, p[0].donor, p[0].controller_male.as_str()),
            (2, 28, "khs_m_n98")
        );
        assert_eq!(
            (p[1].mode, p[1].donor, p[1].controller_male.as_str()),
            (1, 7, "khh_m_x")
        );
        assert!(parse("not xml").is_empty());
    }

    #[test]
    fn a_manifest_gives_what_the_library_lists() {
        let manifest = r#"<manifest><guid>kpluganim</guid><AnimationLoader>
            <Animation>
                <StudioId>1</StudioId>
                <PathFemale>anim_imports/kplug/female/01_40.unity3d</PathFemale>
                <PathMale>anim_imports/kplug/male/01_40.unity3d</PathMale>
                <ControllerFemale>khh_f_60</ControllerFemale>
                <ControllerMale>khh_m_60</ControllerMale>
                <AnimationName>Standing Penis Massage</AnimationName>
                <Mode>houshi</Mode>
                <kindHoushi>Mouth</kindHoushi>
                <DonorPoseId>0</DonorPoseId>
                <GameSpecificOverrides><KoikatsuSunshine><DonorPoseId>54</DonorPoseId></KoikatsuSunshine></GameSpecificOverrides>
            </Animation>
            <Animation><ControllerFemale>khs_f_n99</ControllerFemale><Mode>sonyu</Mode></Animation>
            <Animation><StudioId>x</StudioId><Mode>sonyu</Mode></Animation>
        </AnimationLoader></manifest>"#;
        let p = parse(manifest);
        assert_eq!(p.len(), 2, "a Studio id that is no number leaves the position out");
        assert_eq!(
            p[0],
            Position {
                mode: 1,
                controller_male: "khh_m_60".into(),
                controller_female: "khh_f_60".into(),
                donor: 0,
                path_male: "anim_imports/kplug/male/01_40.unity3d".into(),
                path_female: "anim_imports/kplug/female/01_40.unity3d".into(),
                name: "Standing Penis Massage".into(),
                studio_id: 1,
                kind_houshi: 1,
                guid: "kpluganim".into(),
            }
        );
        // What the manifest leaves out keeps AnimationLoader's defaults.
        assert_eq!((p[1].studio_id, p[1].donor, p[1].kind_houshi), (-1, -1, 0));
        assert_eq!(p[1].guid, "kpluganim");
    }
}
