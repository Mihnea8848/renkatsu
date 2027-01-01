// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the game's screens show, as the story sends it to the host with
//! each interaction. The story's Python evaluated every value
//! (python/_rk_screen.py makes this as JSON); the host lays it out and
//! draws it, and answers with the number of the action the player chose
//! ([`crate::Reply::Act`]).

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};

/// The screens shown, the lowest first.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Ui {
    /// The size sizes are measured in: `config.screen_width` and
    /// `config.screen_height`.
    pub size: [f32; 2],
    pub screens: Vec<Screen>,
    /// What the keys do that no screen takes, such as `rollback`.
    pub keys: Vec<KeyAction>,
    /// The game menu is open: the game is held behind it.
    pub menu: bool,
    /// The main menu, or a page over it: the story has not begun.
    pub main_menu: bool,
    /// The player picks a place on a map.
    pub map: bool,
    /// How loud the player wants the game.
    pub volumes: Volumes,
    /// Whether the game fills the screen; none where it has no window of
    /// its own.
    pub fullscreen: Option<bool>,
}

/// The player's volumes, from 0 to 1, by mixer: "music", "sfx", "voice"
/// and those the story adds. A mixer that is not here is at 1.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
pub struct Volumes(pub BTreeMap<String, f32>);

impl Volumes {
    pub fn of(&self, mixer: &str) -> f32 {
        self.0.get(mixer).copied().unwrap_or(1.0)
    }
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Screen {
    pub name: String,
    /// Which showing of the screen this is: another number for each.
    pub serial: u64,
    /// Clicks and keys do not reach what is under it.
    pub modal: bool,
    /// It goes with the interaction, so no transition starts from it.
    pub passing: bool,
    pub children: Vec<Node>,
    pub keys: Vec<KeyAction>,
    pub timers: Vec<Timer>,
}

/// `key "K_x" action ...`
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct KeyAction {
    pub key: String,
    pub action: usize,
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Timer {
    pub seconds: f64,
    pub action: usize,
    pub repeat: bool,
}

/// Something shown, with what is in it.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Node {
    pub kind: Kind,
    #[serde(skip_serializing_if = "String::is_empty")]
    pub id: String,
    pub style: Box<Style>,
    /// The style while the pointer is on it, or on the button it is in,
    /// where that looks different.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub hover: Option<Box<Style>>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub button: Option<Button>,
    /// It lies over this, in place of where its style puts it.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub over: Option<Over>,
    /// The place on a map whose position it has.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub pin: Option<String>,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub children: Vec<Node>,
    /// It shows once the line is there whole, and a click goes on.
    #[serde(skip_serializing_if = "is_false")]
    pub after_text: bool,
}

/// What a `hotspot` lies over.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Over {
    pub thing: Thing,
    /// The colour of its outline under the pointer.
    #[serde(default)]
    pub highlight: Option<Color>,
    /// That of its outline before.
    #[serde(default)]
    pub idle_highlight: Option<Color>,
    /// What is laid over it under the pointer.
    #[serde(default)]
    pub highlight_fill: Option<Color>,
    /// That before.
    #[serde(default)]
    pub idle_highlight_fill: Option<Color>,
    /// The colour of a thin line around the outline.
    #[serde(default)]
    pub highlight_edge: Option<Color>,
    #[serde(default)]
    pub highlight_behind: Behind,
}

/// What shows of a highlight where something else stands in front.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Deserialize, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum Behind {
    #[default]
    Hidden,
    Fainter,
    Visible,
}

/// Something the player can point at.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum Thing {
    /// An actor on stage, or a picture shown.
    Tag(String),
    /// An object of the 3D scene.
    Name(String),
    /// A part of the screen: left, top, width and height.
    Area([Length; 4]),
}

/// What a click does. A button with no `action` takes no clicks.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Button {
    pub action: Option<usize>,
    /// For the right mouse button.
    pub alternate: Option<usize>,
    pub hovered: Option<usize>,
    pub unhovered: Option<usize>,
    pub keys: Vec<String>,
    /// Keys that work while it is under the pointer or chosen.
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub on_focus: Vec<KeyAction>,
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(tag = "is", rename_all = "snake_case")]
pub enum Kind {
    #[default]
    Null,
    /// Text with Ren'Py's tags (`{b}`) still in it.
    Text {
        text: String,
        /// It appears letter by letter, at this many a second. At 0 it is
        /// there at once, but its `{w}` and `{p}` still wait.
        #[serde(default, skip_serializing_if = "Option::is_none")]
        slow: Option<f64>,
    },
    /// A picture, by its path in the project. That of a save is by its
    /// whole path, with when it was `made`: it may be there a moment later,
    /// and another one take its place.
    Image {
        file: String,
        #[serde(default, skip_serializing_if = "Option::is_none")]
        made: Option<u64>,
        /// The part of it that shows: left, top, width and height.
        #[serde(default, skip_serializing_if = "Option::is_none")]
        crop: Option<[Length; 4]>,
        /// How it takes the space it gets, where not in its own size.
        #[serde(default, skip_serializing_if = "Option::is_none")]
        fit: Option<Fit>,
    },
    /// A picture stretched to the space it gets, but for its borders:
    /// left, top, right, bottom.
    Frame {
        file: String,
        borders: [f32; 4],
        tile: bool,
    },
    Solid {
        color: Color,
    },
    /// As large as the space there is.
    Plate(Box<Plate>),
    /// One of the symbols that come with Renkatsu.
    Icon {
        name: String,
    },
    /// Children over each other, each where its style places it.
    Fixed,
    Horizontal,
    Vertical,
    Grid {
        cols: usize,
        rows: usize,
        transpose: bool,
    },
    /// A background and margins around one child, or several as in a
    /// fixed. Buttons are windows too.
    Window,
    /// A bar, with the action a new value goes to.
    Bar {
        value: f64,
        range: f64,
        action: Option<usize>,
    },
    /// A part of something larger, to scroll in.
    Viewport {
        /// Where it starts, from 0 to 1 or in pixels.
        x: Length,
        y: Length,
        wheel: bool,
        draggable: bool,
        /// The styles of the scrollbars shown.
        across: Option<Box<Scrollbar>>,
        down: Option<Box<Scrollbar>>,
        /// The space between it and its scrollbars.
        gap: f32,
        /// The size its child is given, where not the viewport's own.
        child: [Option<f32>; 2],
    },
    /// A line the player types.
    Input {
        text: String,
        length: Option<usize>,
        allow: Option<String>,
        exclude: Option<String>,
        prefix: String,
        suffix: String,
        mask: Option<String>,
        /// Gets the text at each change.
        changed: Option<usize>,
        /// Gets the text at Enter.
        entered: Option<usize>,
    },
    /// Its child, faded and sized.
    Transform {
        alpha: f32,
        zoom: [f32; 2],
    },
}

#[derive(Clone, Copy, Debug, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum Fit {
    /// All of it shows.
    Contain,
    /// It leaves no room, and its middle shows.
    Cover,
    /// It stretches.
    Fill,
}

/// A box with a line around it, dots over it and a tail. Its lengths are
/// pixels.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Plate {
    pub color: Color,
    pub line: f32,
    pub line_color: Color,
    pub radius: f32,
    /// How far its top edge is to the right of its foot.
    pub slant: f32,
    pub tail: Option<Tail>,
    pub dots: Option<Dots>,
    pub shadow: Option<(f32, f32, Color)>,
}

/// The point at the foot of a speech bubble.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Tail {
    /// Where along the box it is.
    pub at: Length,
    pub width: f32,
    pub height: f32,
    /// How far its tip is to the right.
    pub lean: f32,
}

/// Dots that get larger and less clear along a way: none at `from`, all
/// covered at `to`, both measured from where the way enters the box.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Dots {
    pub color: Color,
    /// From one to the next.
    pub size: f32,
    /// In degrees: 0 to the right, 90 down.
    pub angle: f32,
    pub from: Length,
    pub to: Length,
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Scrollbar {
    pub style: Style,
    pub hover: Option<Style>,
}

/// Red, green, blue and alpha, from 0 to 255.
pub type Color = [u8; 4];

/// Pixels, or a part of the space there is, as Ren'Py's whole numbers and
/// fractions.
#[derive(Clone, Copy, Debug, PartialEq, Deserialize, Serialize)]
#[serde(untagged)]
pub enum Length {
    Pixels(i64),
    Part(f64),
    /// `absolute(1.5)`: pixels that are not whole.
    Absolute([f64; 1]),
}

impl Default for Length {
    fn default() -> Length {
        Length::Pixels(0)
    }
}

impl Length {
    /// In pixels, out of `space`.
    pub fn of(self, space: f32) -> f32 {
        match self {
            Length::Pixels(p) => p as f32,
            Length::Part(p) => (p * space as f64) as f32,
            Length::Absolute([p]) => p as f32,
        }
    }
}

/// The style properties the host draws with, under Ren'Py's names. None
/// is the property's default.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
#[rustfmt::skip]
pub struct Style {
    // Place and size.
    #[serde(skip_serializing_if = "Option::is_none")] pub xpos: Option<Length>,
    #[serde(skip_serializing_if = "Option::is_none")] pub ypos: Option<Length>,
    #[serde(skip_serializing_if = "Option::is_none")] pub xanchor: Option<Length>,
    #[serde(skip_serializing_if = "Option::is_none")] pub yanchor: Option<Length>,
    #[serde(skip_serializing_if = "Option::is_none")] pub xoffset: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub yoffset: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub xminimum: Option<Length>,
    #[serde(skip_serializing_if = "Option::is_none")] pub yminimum: Option<Length>,
    #[serde(skip_serializing_if = "Option::is_none")] pub xmaximum: Option<Length>,
    #[serde(skip_serializing_if = "Option::is_none")] pub ymaximum: Option<Length>,
    #[serde(skip_serializing_if = "is_false")] pub xfill: bool,
    #[serde(skip_serializing_if = "is_false")] pub yfill: bool,
    #[serde(skip_serializing_if = "is_false")] pub clipping: bool,
    // Windows and buttons.
    #[serde(skip_serializing_if = "Option::is_none")] pub background: Option<Box<Node>>,
    #[serde(skip_serializing_if = "Option::is_none")] pub foreground: Option<Box<Node>>,
    #[serde(skip_serializing_if = "Option::is_none")] pub child: Option<Box<Node>>,
    /// Left, top, right, bottom.
    #[serde(skip_serializing_if = "Option::is_none")] pub margin: Option<[Length; 4]>,
    #[serde(skip_serializing_if = "Option::is_none")] pub padding: Option<[Length; 4]>,
    /// The corners' radius: top left, top right, bottom right, bottom left.
    #[serde(skip_serializing_if = "Option::is_none")] pub rounded: Option<[f32; 4]>,
    #[serde(skip_serializing_if = "Option::is_none")] pub border: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub border_color: Option<Color>,
    /// To the side, down, its colour and how soft it is.
    #[serde(skip_serializing_if = "Option::is_none")] pub shadow: Option<(f32, f32, Color, f32)>,
    /// How large a button is drawn, about its middle.
    #[serde(skip_serializing_if = "Option::is_none")] pub zoom: Option<f32>,
    /// Windows of one group are all as large as the largest.
    #[serde(skip_serializing_if = "Option::is_none")] pub size_group: Option<String>,
    // Boxes and grids.
    #[serde(skip_serializing_if = "Option::is_none")] pub spacing: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub first_spacing: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub xspacing: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub yspacing: Option<f32>,
    #[serde(skip_serializing_if = "is_false")] pub box_wrap: bool,
    #[serde(skip_serializing_if = "Option::is_none")] pub box_wrap_spacing: Option<f32>,
    #[serde(skip_serializing_if = "is_false")] pub box_reverse: bool,
    #[serde(skip_serializing_if = "is_false")] pub xfit: bool,
    #[serde(skip_serializing_if = "is_false")] pub yfit: bool,
    // Text.
    #[serde(skip_serializing_if = "Option::is_none")] pub font: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")] pub size: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub color: Option<Color>,
    #[serde(skip_serializing_if = "is_false")] pub bold: bool,
    #[serde(skip_serializing_if = "is_false")] pub italic: bool,
    #[serde(skip_serializing_if = "is_false")] pub underline: bool,
    #[serde(skip_serializing_if = "is_false")] pub strikethrough: bool,
    #[serde(skip_serializing_if = "Option::is_none")] pub kerning: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub text_align: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub line_leading: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub line_spacing: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub min_width: Option<f32>,
    /// `layout "nobreak"`: text stays on one line.
    #[serde(skip_serializing_if = "is_false")] pub nobreak: bool,
    /// Each outline's size, colour and place.
    #[serde(skip_serializing_if = "Vec::is_empty")] pub outlines: Vec<(f32, Color, f32, f32)>,
    // Bars.
    #[serde(skip_serializing_if = "Option::is_none")] pub fore_bar: Option<Box<Node>>,
    #[serde(skip_serializing_if = "Option::is_none")] pub aft_bar: Option<Box<Node>>,
    #[serde(skip_serializing_if = "Option::is_none")] pub thumb: Option<Box<Node>>,
    #[serde(skip_serializing_if = "Option::is_none")] pub thumb_offset: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub fore_gutter: Option<f32>,
    #[serde(skip_serializing_if = "Option::is_none")] pub aft_gutter: Option<f32>,
    #[serde(skip_serializing_if = "is_false")] pub bar_vertical: bool,
    #[serde(skip_serializing_if = "is_false")] pub bar_invert: bool,
    /// What a scrollbar with nothing to scroll does: "hide" or
    /// "insensitive".
    #[serde(skip_serializing_if = "Option::is_none")] pub unscrollable: Option<String>,
}

fn is_false(b: &bool) -> bool {
    !b
}

impl Ui {
    /// Reads what the story's Python wrote.
    pub(crate) fn from_json(json: &str) -> Result<Ui, String> {
        serde_json::from_str(json).map_err(|e| format!("The screens could not be read: {e}"))
    }

    /// What the hotspots lie over.
    pub fn things(&self) -> Vec<&Thing> {
        fn walk<'a>(node: &'a Node, out: &mut Vec<&'a Thing>) {
            out.extend(node.over.as_ref().map(|o| &o.thing));
            node.children.iter().for_each(|c| walk(c, out));
        }
        let mut out = Vec::new();
        let nodes = self.screens.iter().flat_map(|s| &s.children);
        nodes.for_each(|n| walk(n, &mut out));
        out
    }

    /// Every text shown, for a host with no window.
    pub fn texts(&self) -> Vec<&str> {
        fn walk<'a>(node: &'a Node, out: &mut Vec<&'a str>) {
            if let Kind::Text { text, .. } = &node.kind {
                out.push(text);
            }
            for child in &node.children {
                walk(child, out);
            }
        }
        let mut out = Vec::new();
        for node in self.screens.iter().flat_map(|s| &s.children) {
            walk(node, &mut out);
        }
        out
    }
}
