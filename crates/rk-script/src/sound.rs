// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What a story lets hear. A looping sound is part of the stage, so it
//! comes back after a rollback or a load; the others are only commands.
//! python/_rk_sound.py makes both.

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};

/// What the stage keeps of the story's channels.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Sounds {
    /// By name. A channel that is not here loops nothing.
    pub channels: BTreeMap<String, Channel>,
    /// The actor who says what plays on the channel `voice`.
    pub speaker: Option<String>,
    /// Seconds for a loop to come in and go out where no command says so:
    /// after a rollback, a load, or when a menu has music of its own.
    pub fade_in: f64,
    pub fade_out: f64,
}

impl Default for Sounds {
    fn default() -> Sounds {
        Sounds {
            channels: BTreeMap::new(),
            speaker: None,
            fade_in: 0.0,
            // Ren'Py's `config.fadeout_audio`: too short to hear.
            fade_out: 0.016,
        }
    }
}

#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Channel {
    pub mixer: String,
    /// What plays over and over, one after the other.
    pub looped: Vec<Track>,
    /// It goes round while it fades out.
    pub tight: bool,
    pub volume: f64,
    /// From -1, left, to 1, right.
    pub pan: f64,
    pub paused: bool,
}

impl Default for Channel {
    fn default() -> Channel {
        Channel {
            mixer: "sfx".into(),
            looped: Vec::new(),
            tight: false,
            volume: 1.0,
            pan: 0.0,
            paused: false,
        }
    }
}

/// A sound file, or a part of it.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Track {
    /// As the script names it, such as `<from 2>theme.ogg`.
    pub name: String,
    /// Its file, from the project's folder. None is silence, `to` long.
    pub file: Option<String>,
    /// Seconds into the file.
    pub from: f64,
    pub to: Option<f64>,
    /// Where it starts when it comes round again, if not at `from`.
    pub again: Option<f64>,
    pub volume: f64,
    /// Starts where the sound of this channel is.
    pub sync: Option<String>,
}

/// Something to do on a channel now.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct SoundCommand {
    pub channel: String,
    pub mixer: String,
    #[serde(flatten)]
    pub change: SoundChange,
}

#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
#[serde(tag = "does", rename_all = "lowercase")]
pub enum SoundChange {
    /// Fades out what plays, then plays `tracks`, then `again` over and
    /// over.
    Play {
        fade_out: f64,
        #[serde(flatten)]
        next: Next,
    },
    /// The same without ending what plays. `clear`: what was queued before
    /// is forgotten.
    Queue {
        clear: bool,
        #[serde(flatten)]
        next: Next,
    },
    Stop {
        fade_out: f64,
    },
    /// The channel's own volume.
    Volume {
        volume: f64,
        over: f64,
    },
    Pan {
        pan: f64,
        over: f64,
    },
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(default)]
pub struct Next {
    pub tracks: Vec<Track>,
    pub again: Vec<Track>,
    /// Seconds the first takes to rise from silence.
    pub fade_in: f64,
    pub tight: bool,
    /// Starts together with the others that say so.
    pub together: bool,
}

/// What plays on a channel, as the host hears it.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
pub struct Heard {
    pub channel: String,
    /// The track's name.
    pub name: String,
    /// Seconds into the file, and how long the file is.
    pub at: f64,
    pub length: f64,
}
