// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the editor offers and where: the modes with their tools, the
//! transform tools, and the actions that fit each kind of selection. All
//! of it is placeholder data until the features exist.

use crate::scene::Look;
use egui_phosphor::regular as icon;

/// An icon and a name.
pub type Entry = (&'static str, &'static str);

pub struct Mode {
    pub glyph: &'static str,
    pub name: &'static str,
    /// The mode's tools in named sections.
    pub sections: &'static [(&'static str, &'static [Entry])],
}

/// A rendering pipeline: what turns the scene into the picture.
pub struct Pipeline {
    /// The abbreviation, for places with little room.
    pub short: &'static str,
    pub name: &'static str,
    /// Its name as a tool of the Light mode.
    pub tool: &'static str,
    /// What a scene picks with it; `None` for one that does not exist yet.
    pub look: Option<Look>,
}

/// The pipelines on offer, each for the whole scene. KRP reproduces
/// Koikatsu's picture and ARP AiComi's; RRP will be the project's own look
/// and does not exist yet.
pub const PIPELINES: [Pipeline; 3] = [
    Pipeline {
        short: "KRP",
        name: "Koikatsu Rendering Pipeline",
        tool: "KRP (Legacy)",
        look: Some(Look::Krp),
    },
    Pipeline {
        short: "ARP",
        name: "AiComi Rendering Pipeline",
        tool: "ARP",
        look: Some(Look::Arp),
    },
    Pipeline {
        short: "RRP",
        name: "Renkatsu Rendering Pipeline",
        tool: "RRP",
        look: None,
    },
];

/// The pipeline a scene is drawn with.
pub fn pipeline(look: Look) -> &'static Pipeline {
    PIPELINES.iter().find(|p| p.look == Some(look)).unwrap_or(&PIPELINES[0])
}

/// The tip of a pipeline that cannot be picked yet.
pub fn pipeline_missing(pipeline: &Pipeline) -> String {
    format!("The {} ({}) is not available yet", pipeline.name, pipeline.short)
}

pub const MODES: [Mode; 7] = [
    Mode {
        glyph: icon::CURSOR,
        name: "Select",
        sections: &[
            (
                "Pick",
                &[
                    (icon::CURSOR_CLICK, "Objects"),
                    (icon::SELECTION, "Box select"),
                    (icon::SELECTION_ALL, "All of this type"),
                ],
            ),
            (
                "Filter",
                &[
                    (icon::USER, "Characters"),
                    (icon::CUBE, "Items"),
                    (icon::LIGHTBULB, "Lights and cameras"),
                ],
            ),
        ],
    },
    Mode {
        glyph: icon::USER,
        name: "Character",
        sections: &[
            (
                "Card",
                &[
                    (icon::IDENTIFICATION_CARD, "Load card"),
                    (icon::SWAP, "Replace"),
                    (icon::ARROWS_COUNTER_CLOCKWISE, "Reload"),
                ],
            ),
            (
                "Wear",
                &[
                    (icon::COAT_HANGER, "Clothing"),
                    (icon::T_SHIRT, "Outfit"),
                    (icon::FILE_ARROW_DOWN, "Outfit file"),
                    (icon::SNEAKER, "Shoes"),
                    (icon::DIAMOND, "Accessories"),
                ],
            ),
            ("Face", &[(icon::SMILEY, "Expression"), (icon::EYE, "Gaze")]),
        ],
    },
    Mode {
        glyph: icon::PERSON_ARMS_SPREAD,
        name: "Pose",
        sections: &[
            (
                "Edit",
                &[
                    (icon::BONE, "Forward kinematics"),
                    (icon::TARGET, "Inverse kinematics"),
                    (icon::FLIP_HORIZONTAL, "Mirror pose"),
                    (icon::COPY_SIMPLE, "Copy to other side"),
                    (icon::FILM_STRIP, "Pose from animation"),
                ],
            ),
            (
                "Keys",
                &[
                    (icon::DIAMOND, "Set key"),
                    (icon::TRASH, "Delete key"),
                    (icon::DIAMONDS_FOUR, "New animation"),
                ],
            ),
            (
                "Library",
                &[
                    (icon::BOOKMARKS_SIMPLE, "Load pose"),
                    (icon::BOOKMARK_SIMPLE, "Save pose"),
                    (icon::ARROW_U_UP_LEFT, "Reset pose"),
                ],
            ),
            (
                "Body",
                &[
                    (icon::HAND, "Hands"),
                    (icon::SMILEY, "Expression"),
                    (icon::EYE, "Look at camera"),
                ],
            ),
        ],
    },
    Mode {
        glyph: icon::LIGHTBULB,
        name: "Light",
        sections: &[
            ("Lights", &[(icon::LIGHTBULB, "Add light"), (icon::SUN, "Key light")]),
            (
                "Effects",
                &[
                    (icon::CIRCLE_HALF, "Ambient occlusion"),
                    (icon::SPARKLE, "Bloom"),
                    (icon::APERTURE, "Depth of field"),
                ],
            ),
            (
                "Rendering pipeline",
                &[
                    (icon::PAINT_BRUSH, PIPELINES[0].tool),
                    (icon::PALETTE, PIPELINES[1].tool),
                    (icon::SPHERE, PIPELINES[2].tool),
                ],
            ),
        ],
    },
    // The map's own controls: its palette is drawn by map_menu.rs.
    Mode {
        glyph: icon::MAP_TRIFOLD,
        name: "Map",
        sections: &[],
    },
    Mode {
        glyph: icon::FILM_STRIP,
        name: "Animate",
        sections: &[
            (
                "Keys",
                &[
                    (icon::DIAMOND, "Set key"),
                    (icon::RECORD, "Auto key"),
                    (icon::TRASH, "Delete key"),
                ],
            ),
            (
                "Clips",
                &[(icon::FILM_REEL, "Load clip"), (icon::WAVEFORM, "Bake physics")],
            ),
            ("Show", &[(icon::GHOST, "Onion skin"), (icon::PATH, "Motion trail")]),
        ],
    },
    Mode {
        glyph: icon::FILM_SLATE,
        name: "Render",
        sections: &[
            (
                "Shots",
                &[
                    (icon::CAMERA_PLUS, "New shot from view"),
                    (icon::LIST_BULLETS, "Shot list"),
                ],
            ),
            (
                "Output",
                &[(icon::IMAGE, "Still"), (icon::VIDEO, "Video"), (icon::QUEUE, "Queue")],
            ),
            ("Ren'Py", &[(icon::EXPORT, "Export"), (icon::ARROWS_CLOCKWISE, "Sync")]),
        ],
    },
];

/// Modes that do not exist yet, shown greyed at the end of the rail:
/// playing the scene as a game, in first or third person, and playing
/// Ren'Py scripts.
pub const LATER: [Entry; 2] = [(icon::GAME_CONTROLLER, "Game"), (icon::BOOK_OPEN_TEXT, "Story")];

/// The transform tools of the floating strip: icon, name, and a key held
/// for it that the keymap does not list.
pub const TOOLS: [(&str, &str, &str); 6] = [
    (icon::HAND, "View", "Alt"),
    (icon::CURSOR, "Select", ""),
    (icon::ARROWS_OUT_CARDINAL, "Move", ""),
    (icon::ARROWS_CLOCKWISE, "Rotate", ""),
    (icon::ARROWS_OUT, "Scale", ""),
    (icon::BONE, "Pose", ""),
];
