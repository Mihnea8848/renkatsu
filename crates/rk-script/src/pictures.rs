// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The 2D pictures of a story as the host draws them, at one moment
//! (`python/_rk_pictures.py` makes them). How each part of a transform
//! changes a picture follows Ren'Py (renpy/display/accelerator.pyx, MIT).

use serde::{Deserialize, Serialize};

/// All pictures of the game, with the 3D view as one of them.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Pictures {
    pub look: Look,
    /// The size places are measured in: `config.screen_width` and
    /// `config.screen_height`.
    pub size: [f32; 2],
    /// `scene` closed the 3D scene: only characters show in the view.
    #[serde(default)]
    pub flat: bool,
    /// Seconds until they look different; None while they stay.
    #[serde(default)]
    pub next: Option<f64>,
    /// Files they may show later.
    #[serde(default)]
    pub soon: Vec<String>,
}

/// A place or a size: pixels, and a part of the space there is.
pub type Length = [f32; 2];

/// Something with its place among others.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Placed {
    /// xpos, ypos, xanchor, yanchor.
    pub at: [Length; 4],
    #[serde(default)]
    pub offset: [f32; 2],
    /// Where it comes from, on its way to its own place: `part` of the way
    /// is done.
    #[serde(default)]
    pub from: Option<Spot>,
    #[serde(default = "whole")]
    pub part: f32,
    /// The image tag it is shown under.
    #[serde(default)]
    pub tag: Option<String>,
    pub of: Look,
}

/// The place of a [`Placed`] alone.
#[derive(Clone, Copy, Debug, PartialEq, Deserialize, Serialize)]
pub struct Spot {
    pub at: [Length; 4],
    #[serde(default)]
    pub offset: [f32; 2],
}

#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
#[serde(tag = "is", rename_all = "snake_case")]
pub enum Look {
    Nothing {
        #[serde(default)]
        size: [f32; 2],
    },
    /// The 3D view, as big as the screen.
    Scene,
    /// A picture file of the project.
    Image {
        file: String,
    },
    /// One colour, as big as the space there is.
    Color {
        color: [f32; 4],
    },
    /// What a screen can show: a text, a frame.
    Screen {
        node: Box<crate::ui::Node>,
    },
    /// Several, the lowest first, as big as the space there is or `size`.
    Fixed {
        of: Vec<Placed>,
        #[serde(default)]
        size: Option<[f32; 2]>,
    },
    /// From one picture to another.
    Mix {
        old: Box<Look>,
        new: Box<Look>,
        part: f32,
    },
    Transform(Box<Turned>),
}

/// A picture changed by a transform, in the order of these fields.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Turned {
    pub of: Look,
    /// The space its child gets.
    #[serde(default)]
    pub xsize: Option<Length>,
    #[serde(default)]
    pub ysize: Option<Length>,
    /// How often it repeats, across and down.
    #[serde(default)]
    pub tile: Option<[u32; 2]>,
    /// Degrees of a turn around it, as a panorama.
    #[serde(default)]
    pub pan: Option<[Option<f32>; 2]>,
    /// Left, top, width, height.
    #[serde(default)]
    pub crop: Option<[Length; 4]>,
    /// Left, top, right, bottom.
    #[serde(default)]
    pub corners: Option<[Length; 4]>,
    #[serde(default)]
    pub fit: Option<Fit>,
    #[serde(default)]
    pub maxsize: Option<[f32; 2]>,
    /// Below 0 it is mirrored.
    #[serde(default = "same")]
    pub zoom: [f32; 2],
    /// Degrees, clockwise. Its box is as big as it can get at any angle,
    /// or only as big as it is now where it is `tight`.
    #[serde(default)]
    pub rotate: Option<f32>,
    #[serde(default)]
    pub tight: bool,
    /// Its anchor turns with it.
    #[serde(default)]
    pub anchored: bool,
    /// Turns in space about its middle, row by row.
    #[serde(default)]
    pub turn: Option<[f32; 16]>,
    /// Any change of its points, about `matrix_at` or its middle.
    #[serde(default)]
    pub matrix: Option<[f32; 16]>,
    #[serde(default)]
    pub matrix_at: Option<[Length; 2]>,
    /// How soft it is, in pixels.
    #[serde(default)]
    pub blur: f32,
    /// Changes red, green, blue and alpha, row by row.
    #[serde(default)]
    pub color: Option<[f32; 16]>,
    #[serde(default = "whole")]
    pub alpha: f32,
    /// 1 adds its light to what is under it.
    #[serde(default)]
    pub additive: f32,
    /// Its pixels stay sharp squares.
    #[serde(default)]
    pub nearest: bool,
}

/// How a picture takes the size its transform gives.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Deserialize, Serialize)]
#[serde(rename_all = "kebab-case")]
pub enum Fit {
    Contain,
    Cover,
    Fill,
    ScaleDown,
    ScaleUp,
}

fn whole() -> f32 {
    1.0
}

fn same() -> [f32; 2] {
    [1.0; 2]
}
