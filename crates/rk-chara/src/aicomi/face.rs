// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What AiComi's face shows besides its shapes: the eye patterns of the
//! `cha_eyeset` list with their gag eyes (`HumanFace.ChangeEyesPtn`,
//! `SetGagEyesParameter`), the tears, the blush and the two tongues
//! (`HumanFace.UpdateVisible`, whose tear table shows the n-th tears at
//! level n, as Koikatsu's).

use super::lists::{category, key, Row};
use super::Install;
use crate::face::{EyeRow, GagLook, Rig};
use crate::loader::Loader;
use crate::scene::{Instance, Scene};
use std::sync::Arc;

/// Finds the parts of the face the rig shows and hides, and reads the eye
/// patterns.
pub(super) fn fill(
    rig: &mut Rig,
    loader: &mut Loader,
    install: &Install,
    scene: &Scene,
    head: &Instance,
    body: &Instance,
) {
    let renderer = |inst: &Instance, name: &str| {
        inst.renderers
            .iter()
            .copied()
            .find(|&r| scene.renderers[r].name == name)
    };
    rig.eye_base = scene.find(head.root, "n_eyebase");
    rig.pupils = scene.find(head.root, "n_hitomi");
    rig.tears = ["cf_O_namida_S", "cf_O_namida_M", "cf_O_namida_L"].map(|n| scene.find(head.root, n));
    rig.gags = ["cf_O_gag_eye_00", "cf_O_gag_eye_01", "cf_O_gag_eye_02"].map(|n| renderer(head, n));
    rig.face = renderer(head, "cf_O_face");
    rig.tongues = [
        renderer(head, "o_tango").into_iter().collect(),
        renderer(body, "o_tang").into_iter().collect(),
    ];
    let rows = install.lists.categories.get(&category::CHA_EYESET);
    for (&id, row) in rows.into_iter().flatten() {
        let Some(pattern) = row.int(key::EYES_PTN) else {
            continue;
        };
        let gag = row.int(key::EYE_OBJ_NO).unwrap_or(0);
        rig.eyesets.insert(
            id,
            EyeRow {
                pattern,
                base: row.int(key::EYE_BASE) == Some(1),
                pupils: row.int(key::EYE_HITOMI).unwrap_or(0) != 0,
                gag,
                expression: None,
                gag_look: (gag != 0).then(|| Arc::new(gag_look(loader, row))),
            },
        );
    }
}

fn gag_look(loader: &mut Loader, row: &Row) -> GagLook {
    let number = |keys: [i32; 2]| keys.map(|k| row.raw(k).and_then(|v| v.parse().ok()).unwrap_or(0.0));
    GagLook {
        pictures: [0, 1].map(|side| {
            let (bundle, name) = (row.get(key::GAG_TEX_AB[side])?, row.get(key::GAG_TEX[side])?);
            let image = loader.image_by_name(bundle, name, None);
            if image.is_none() {
                loader.warn(format!("texture {name} is not in {bundle}"));
            }
            image
        }),
        tiles: key::GAG_TILES.map(|k| tiles(row.raw(k).unwrap_or_default())),
        size_speed: number(key::GAG_SIZE_SPEED),
        size_width: number(key::GAG_SIZE_WIDTH),
        angle_speed: number(key::GAG_ANGLE_SPEED),
    }
}

/// `across/up/speed`.
fn tiles(text: &str) -> [f32; 3] {
    let mut parts = text.split('/').map(|p| p.trim().parse().unwrap_or(0.0));
    [0; 3].map(|_| parts.next().unwrap_or(0.0))
}

/// The eye patterns by the names given here, from the list's Japanese ones.
const EYES: [&str; 34] = [
    "Default",
    "Closed",
    "Smile",
    "Smile 2",
    "Smile, closed",
    "Angry",
    "Lonely",
    "Displeased",
    "Doubtful",
    "Smug",
    "Wink left",
    "Wink right",
    "Squeezed shut",
    "Flat line",
    "Cartoon crying",
    "Unimpressed",
    "Blank look",
    "Round eyes",
    "Swirls",
    "Ovals",
    "Sparkle",
    "Hearts",
    "Fire in the eyes",
    "Cartoon wink right",
    "Cartoon wink left",
    "Sparkling eyes",
    "Heart eyes",
    "Hearts, still",
    "Swirls, still",
    "Cat eyes",
    "Crossed out",
    "Blacked out",
    "Cartoon angry",
    "Tearful",
];

/// The eyebrow patterns, after the shapes they show.
const EYEBROWS: [&str; 11] = [
    "Default",
    "Happy",
    "Startled",
    "Angry",
    "Lowered",
    "Lonely",
    "Doubtful",
    "Fed up",
    "Troubled",
    "Wink left",
    "Wink right",
];

/// The mouth patterns, after the shapes they show.
const MOUTHS: [&str; 28] = [
    "Default",
    "Smile",
    "Smile, small",
    "Startled",
    "Startled, small",
    "Angry",
    "Angry, small",
    "Serious",
    "Serious, small",
    "Lonely",
    "Flustered",
    "Displeased",
    "Smug",
    "Tongue out",
    "Tongue out left",
    "Tongue out right",
    "Holding in the mouth",
    "Kiss",
    "Licking",
    "A",
    "I",
    "U",
    "E",
    "O",
    "Cat mouth",
    "Triangle",
    "Grin",
    "Licking, tongue out",
];

fn label(names: &[&'static str], n: i32) -> Option<&'static str> {
    usize::try_from(n).ok().and_then(|i| names.get(i)).copied()
}

pub fn eyebrow_label(pattern: i32) -> Option<&'static str> {
    label(&EYEBROWS, pattern)
}

pub fn eye_label(id: i32) -> Option<&'static str> {
    label(&EYES, id)
}

pub fn mouth_label(pattern: i32) -> Option<&'static str> {
    label(&MOUTHS, pattern)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::face_words::Kind;

    #[test]
    fn tiles_read_from_the_list() {
        assert_eq!(tiles("1/6/1"), [1.0, 6.0, 1.0]);
        assert_eq!(tiles(""), [0.0; 3]);
    }

    #[test]
    fn eye_patterns_show_the_gag_eyes_and_tears_wait_for_their_level() {
        let Ok(install) = Install::find() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let card = install.card("ill_Default_Female").expect("the maker's character");
        let mut chara =
            super::super::build::build(&install, &card, &super::super::build::Options::default()).expect("she builds");
        let rig = chara.face.clone().expect("the head has its face controllers");
        let shown = |scene: &Scene, r: usize| scene.renderers[r].enabled && scene.world().1[scene.renderers[r].node];
        let face = |eyes, tears| crate::face::Face {
            eyes: Kind::Eyes.of_aicomi(eyes),
            tears,
            ..Default::default()
        };
        let choices = [Kind::Eyebrows, Kind::Eyes, Kind::Mouth].map(|k| rig.choices(k).len());
        assert_eq!(choices, [EYEBROWS.len(), EYES.len(), MOUTHS.len()]);
        // The small movements of the eyes, but not while they are controlled.
        let gaze = chara.gaze.as_ref().expect("the head's look script");
        let front = gaze.states[0].saccades.expect("the first pattern has them");
        assert_eq!(
            (front.idle_rate, front.target_rate, front.angle),
            (45.0, 80.0, [1.5, 3.0])
        );
        assert!(gaze
            .states
            .iter()
            .all(|s| s.saccades.is_some() != (s.look_type == crate::gaze::LookType::Control)));
        let [gag, tears] = [rig.gags[0].unwrap(), {
            let at = rig.tears[1].unwrap();
            chara.scene.renderers.iter().position(|r| r.node == at).unwrap()
        }];
        let skin = |scene: &Scene| {
            let m = &scene.renderers[rig.face.unwrap()].materials[0];
            m.textures["_Create_jm_main_skin_head"].image.clone()
        };
        assert!(!shown(&chara.scene, gag) && !shown(&chara.scene, tears));
        let plain = skin(&chara.scene);

        rig.show(&mut chara.scene, Some(&face(0, 2)));
        assert!(shown(&chara.scene, tears));

        // The swirls: the right eye's turn the other way, and the eyes and
        // the tears are gone.
        rig.show(&mut chara.scene, Some(&face(18, 2)));
        assert!(shown(&chara.scene, gag) && !shown(&chara.scene, tears));
        let m = &chara.scene.renderers[gag].materials[0];
        assert_eq!((m.floats["_AngleSpeed"], m.floats["_AngleSpeedR"]), (1.0, -1.0));
        assert_eq!(m.textures["_MainTex"].image.name, "cf_t_gageye_06");
        assert_eq!(rig.skins.is_some(), !Arc::ptr_eq(&plain, &skin(&chara.scene)));

        // The hearts lie in the eyes, which stay.
        rig.show(&mut chara.scene, Some(&face(26, 0)));
        assert!(!shown(&chara.scene, gag) && shown(&chara.scene, rig.gags[1].unwrap()));
        assert!(chara.scene.nodes[rig.eye_base.unwrap()].active);

        rig.show(&mut chara.scene, None);
        assert!(!shown(&chara.scene, gag) && Arc::ptr_eq(&plain, &skin(&chara.scene)));
    }

    #[test]
    fn the_eye_settings_move_the_irises() {
        let Ok(install) = Install::find() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let card = install.card("ill_Default_Female").expect("the maker's character");
        let mut chara =
            super::super::build::build(&install, &card, &super::super::build::Options::default()).expect("she builds");
        let rig = chara.face.clone().expect("the head has its face controllers");
        let start = rig.start;
        let mut iris = |change: fn(&mut crate::face::Face), seconds: f32| {
            let mut face = start;
            change(&mut face);
            rig.show_at(&mut chara.scene, Some(&face), seconds);
            let of = |name: &str| {
                chara
                    .scene
                    .renderers
                    .iter()
                    .find_map(|r| {
                        let m = r.materials.first()?;
                        m.colors.contains_key("_Eye_position_add").then(|| m.clone())
                    })
                    .map(|m| {
                        m.colors
                            .get(name)
                            .copied()
                            .unwrap_or([m.floats.get(name).copied().unwrap_or(9.0); 4])
                    })
                    .unwrap()
            };
            [
                "_Eye_position_add",
                "_Pipil_size",
                "_Highlight_01_position",
                "_Highlight_power",
            ]
            .map(of)
        };
        let plain = iris(|_| {}, 0.0);
        let rolled = iris(|f| f.eye_y = 0.5, 0.0);
        assert!(rolled[0][3] < plain[0][3] - 0.05 && rolled[1] == plain[1]);
        let small = iris(|f| f.eye_small = 1.0, 0.0);
        let grown = small[0][0] / plain[0][0];
        assert!(grown > 1.1 && (small[1][0] / plain[1][0] - grown).abs() < 1e-4);
        let dull = iris(|f| f.hide_highlight = true, 0.0);
        assert_eq!((plain[3][0], dull[3][0]), (1.0, 0.0));
        assert_ne!(iris(|f| f.shaking = true, 1.0)[2], plain[2]);
        assert_eq!(iris(|_| {}, 0.0), plain, "all of it goes back");
    }
}
