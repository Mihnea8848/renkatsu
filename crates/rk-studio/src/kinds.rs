// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The kinds of object a scene and a project hold. Each has an icon and a
//! colour, the same in every list, bar and menu: the icon takes the colour
//! and the text beside it stays neutral.

use egui::Color32;
use egui_phosphor::regular as icon;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    Scene,
    Character,
    // A character's parts and scripts are not objects of the scene model
    // yet; their looks are settled here for when they are.
    Outfit,
    #[allow(dead_code)]
    Accessory,
    Item,
    Light,
    Camera,
    Map,
    /// A post-processing effect.
    Effect,
    Folder,
    /// An animation, as CharaStudio's Anime menu has them: a clip that
    /// plays on a character, which may hold one pose.
    Animation,
    /// A pose made by hand with FK and IK.
    Pose,
    #[allow(dead_code)]
    Script,
    /// A sound of the scene's own sound rows.
    Sound,
}

impl Kind {
    /// The type colour: muted, close to Unreal's class icons.
    pub fn color(self) -> Color32 {
        let [r, g, b] = match self {
            Kind::Scene => [0x8c, 0x93, 0x9c],
            Kind::Character => [0xc4, 0x7a, 0x93],
            Kind::Outfit => [0x9e, 0x86, 0xb8],
            Kind::Accessory => [0x8e, 0x88, 0xb8],
            Kind::Item => [0xb8, 0x8c, 0x5c],
            Kind::Light => [0xc8, 0xb0, 0x5a],
            Kind::Camera => [0x6a, 0x9c, 0xc0],
            Kind::Map => [0x78, 0xa8, 0x6c],
            Kind::Effect => [0xb0, 0x84, 0xc0],
            Kind::Folder => [0xa8, 0x96, 0x74],
            Kind::Animation => [0x5c, 0xa8, 0x98],
            Kind::Pose => [0x6c, 0xa0, 0xb4],
            Kind::Script => [0x84, 0x84, 0xc0],
            Kind::Sound => [0x96, 0x7e, 0xc8],
        };
        Color32::from_rgb(r, g, b)
    }

    /// A man's character: the character colour's blue twin, as his card
    /// is another type than a woman's.
    pub const MALE: Color32 = Color32::from_rgb(0x6c, 0x8e, 0xc8);

    /// The colour of a half of an H position: the character colour for
    /// the female's, its blue twin for the male's, as their cards show.
    pub fn half_color(female: bool) -> Color32 {
        if female {
            Kind::Character.color()
        } else {
            Kind::MALE
        }
    }

    pub fn glyph(self) -> &'static str {
        match self {
            Kind::Scene => scene_icon(),
            Kind::Character => icon::USER,
            Kind::Outfit => icon::T_SHIRT,
            Kind::Accessory => icon::DIAMOND,
            Kind::Item => icon::CUBE,
            Kind::Light => icon::LIGHTBULB,
            Kind::Camera => icon::VIDEO_CAMERA,
            Kind::Map => icon::MAP_TRIFOLD,
            Kind::Effect => icon::MAGIC_WAND,
            Kind::Folder => icon::FOLDER_SIMPLE,
            Kind::Animation => icon::PERSON_SIMPLE_RUN,
            Kind::Pose => icon::PERSON_ARMS_SPREAD,
            Kind::Script => icon::CODE,
            Kind::Sound => icon::SPEAKER_HIGH,
        }
    }

    /// The top-level folder a new object of the kind goes into, which
    /// keeps the Outliner in order.
    pub fn folder(self) -> Option<&'static str> {
        match self {
            Kind::Character => Some("Characters"),
            Kind::Item => Some("Items"),
            Kind::Light => Some("Lights"),
            Kind::Camera => Some("Cameras"),
            Kind::Map => Some("Map"),
            Kind::Effect => Some("Effects"),
            _ => None,
        }
    }

    pub fn label(self) -> &'static str {
        match self {
            Kind::Scene => "Scene",
            Kind::Character => "Character",
            Kind::Outfit => "Outfit",
            Kind::Accessory => "Accessories",
            Kind::Item => "Item",
            Kind::Light => "Light",
            Kind::Camera => "Camera",
            Kind::Map => "Map",
            Kind::Effect => "Effect",
            Kind::Folder => "Folder",
            Kind::Animation => "Animation",
            Kind::Pose => "Pose",
            Kind::Script => "Script",
            Kind::Sound => "Sound",
        }
    }
}

/// The scene's symbol while three are offered for comparison.
static SCENE_ICON: std::sync::atomic::AtomicU8 = std::sync::atomic::AtomicU8::new(0);

pub fn set_scene_icon(choice: crate::design::SceneIcon) {
    SCENE_ICON.store(choice as u8, std::sync::atomic::Ordering::Relaxed);
}

fn scene_icon() -> &'static str {
    match SCENE_ICON.load(std::sync::atomic::Ordering::Relaxed) {
        1 => icon::MOUNTAINS,
        2 => icon::FILM_SLATE,
        _ => icon::MAP_PIN_AREA,
    }
}
