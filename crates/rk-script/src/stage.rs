// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The stage: what the story has set on the 3D scene, as the host gets it
//! after a rollback or a load, to show at once.
//!
//! The story keeps it in its store (python/_rk_stage.py), so rollback and
//! saves keep it with the story's variables.

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Stage {
    /// The `.rkscene` shown: its name as `scene` takes it, or its path
    /// from `scene expression`. None while no 3D scene is open.
    pub scene: Option<String>,
    /// Characters on stage, in the order they were shown.
    pub characters: Vec<OnStage>,
    /// The camera the story cut or moved to.
    pub shot: Option<Shot>,
    /// Lights the story changed, by name.
    pub lights: BTreeMap<String, Light>,
    /// Light groups the story changed, by name.
    pub light_groups: BTreeMap<String, Light>,
    /// Whether each door the story moved is open.
    pub doors: BTreeMap<String, bool>,
    pub props: BTreeMap<String, Prop>,
    pub map_time: Option<MapTime>,
    /// The clock's time of day, or the one the story put in its place;
    /// None without a clock.
    pub daytime: Option<Daytime>,
    /// A time that the clock lacks, such as a storm, which the story put
    /// over that one.
    pub daytime_over: Option<String>,
    /// The project's weather and event that the story shows, by name.
    pub weather: Option<String>,
    pub event: Option<String>,
    pub timeline: Option<TimelinePlay>,
    pub sound: crate::sound::Sounds,
    /// None while there are none and the 3D view shows as it is.
    pub pictures: Option<Box<crate::pictures::Pictures>>,
}

/// A character on stage.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct OnStage {
    /// Its image tag, as in `show sumire`.
    pub tag: String,
    /// The actor's card, or None to find the character by its tag: the
    /// scene's character object of that name, then the project's.
    pub card: Option<String>,
    /// The outfit (coordinate) number, or None for the character's own.
    pub outfit: Option<i64>,
    /// The place it was shown at (`show ... at spot("Door")`), by name;
    /// None for where the scene has it.
    pub at: Option<String>,
    /// Image attributes, as in `show sumire happy`.
    pub attributes: Vec<String>,
    /// Clothing slots the story set.
    pub clothes: BTreeMap<String, Clothing>,
    pub pose: Option<String>,
    /// A clip played outside the Timeline.
    pub animation: Option<Animation>,
    /// Raw face values by name.
    pub face: BTreeMap<String, f64>,
    /// What the eyes and neck follow; None for their own way.
    pub look: Option<Look>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Deserialize, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Clothing {
    On,
    Half,
    Off,
}

#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Animation {
    pub name: String,
    pub looping: bool,
    pub speed: f64,
}

/// Where a character looks.
#[derive(Clone, Debug, PartialEq, Eq, Deserialize, Serialize)]
pub struct Look {
    /// "camera", or the tag of a character.
    pub at: String,
    pub eyes: bool,
    pub neck: bool,
}

/// A camera view.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Shot {
    /// The camera object, by name; None before the story picked one.
    pub camera: Option<String>,
    /// The field of view in degrees, or None for the camera's own.
    pub fov: Option<f64>,
    /// The player may orbit the view.
    pub free: bool,
}

/// What the story set on a light or a light group; None is the scene's
/// own.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Light {
    pub on: Option<bool>,
    pub intensity: Option<f64>,
    /// Linear 0 to 1, as `#rrggbb` reads.
    pub color: Option<[f64; 3]>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Deserialize, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum MapTime {
    Day,
    Evening,
    Night,
}

#[derive(Clone, Debug, PartialEq, Eq, Deserialize, Serialize)]
pub struct Daytime {
    /// As the script names it.
    pub name: String,
    /// The light the map has then where neither the scene nor the project
    /// gives this time another.
    pub light: MapTime,
}

#[derive(Clone, Debug, Default, PartialEq, Eq, Deserialize, Serialize)]
#[serde(default)]
pub struct Prop {
    pub shown: bool,
    /// The place it was moved to, by name.
    pub at: Option<String>,
}

/// The Timeline section the story plays.
#[derive(Clone, Debug, PartialEq, Eq, Deserialize, Serialize)]
pub struct TimelinePlay {
    /// The marker it plays from.
    pub section: String,
    /// The marker it stops at, or None for the next one.
    pub to: Option<String>,
    pub looping: bool,
    /// False once it ended or was stopped with `hold`.
    pub playing: bool,
}

impl Stage {
    /// Reads the JSON python/_rk_stage.py's snapshot writes.
    pub fn from_json(json: &str) -> Result<Stage, String> {
        serde_json::from_str(json).map_err(|e| format!("the stage could not be read: {e}"))
    }
}
