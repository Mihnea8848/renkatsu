// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The stage: what the story has set on the 3D scene, as the host gets it
//! after a rollback or a load, to show at once.
//!
//! The story keeps it in its store (python/_rk_stage.py), so rollback and
//! saves keep it with the story's variables.

use std::collections::BTreeMap;

use serde::Deserialize;

#[derive(Clone, Debug, Default, PartialEq, Deserialize)]
#[serde(default)]
pub struct Stage {
    /// The `.rkscene` shown: its name as `scene` takes it, or its path
    /// from `scene expression`. None while no 3D scene is open.
    pub scene: Option<String>,
    /// Characters on stage, in the order they were shown.
    pub characters: Vec<OnStage>,
    /// The camera the story cut or moved to.
    pub shot: Option<String>,
    pub lights: BTreeMap<String, Light>,
    /// How open each door is, 0 to 1.
    pub doors: BTreeMap<String, f64>,
    pub props: BTreeMap<String, Prop>,
    pub map_time: Option<String>,
    pub timeline: Option<TimelinePlay>,
}

/// A character on stage.
#[derive(Clone, Debug, Default, PartialEq, Deserialize)]
#[serde(default)]
pub struct OnStage {
    /// Its image tag, as in `show sumire`.
    pub tag: String,
    /// The actor's card, or None to find the character by its tag: the
    /// scene's character object of that name, then the project's.
    pub card: Option<String>,
    /// The outfit (coordinate) number, or None for the character's own.
    pub outfit: Option<i64>,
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

#[derive(Clone, Copy, Debug, PartialEq, Eq, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Clothing {
    On,
    Half,
    Off,
}

#[derive(Clone, Debug, PartialEq, Deserialize)]
pub struct Animation {
    pub name: String,
    pub looping: bool,
    pub speed: f64,
}

/// Where a character looks.
#[derive(Clone, Debug, PartialEq, Eq, Deserialize)]
pub struct Look {
    /// "camera", or the tag of a character.
    pub at: String,
    pub eyes: bool,
    pub neck: bool,
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize)]
#[serde(default)]
pub struct Light {
    pub on: bool,
    pub values: BTreeMap<String, f64>,
}

#[derive(Clone, Debug, Default, PartialEq, Eq, Deserialize)]
#[serde(default)]
pub struct Prop {
    pub shown: bool,
    /// Where it was moved to, by name.
    pub at: Option<String>,
}

/// The Timeline section the story plays.
#[derive(Clone, Debug, PartialEq, Eq, Deserialize)]
pub struct TimelinePlay {
    pub section: String,
    pub looping: bool,
    pub playing: bool,
}

impl Stage {
    /// Reads the JSON python/_rk_stage.py's snapshot writes.
    pub fn from_json(json: &str) -> Result<Stage, String> {
        serde_json::from_str(json).map_err(|e| format!("the stage could not be read: {e}"))
    }
}
