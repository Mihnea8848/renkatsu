// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Sound for Renkatsu: the game's audio clips read and decoded (FSB5 banks
//! holding Vorbis or 16-bit PCM), a mixer with the scene's volume buses,
//! and the output to the speakers. The mixer has no device of its own, so
//! it runs the same in tests, in scripted runs and behind the speakers.

pub mod channel;
pub mod clip;
pub mod fsb5;
pub mod mixer;
pub mod ogg;
pub mod output;
mod packets;
pub mod sound;
pub mod stretch;
pub mod vorbis;
pub mod wav;

pub use channel::{Channel, Channels, Part, Status};
pub use clip::{decode, ClipCache, Decoded};
pub use mixer::{Bus, Envelope, Listener, Mixer, Placement, PlayParams, Rolloff, SourceId, Spatial, Volumes, TAP};
pub use output::{output_devices, Engine, OutputDevice};
pub use sound::Sound;

#[derive(Debug, thiserror::Error)]
pub enum Error {
    #[error("{0}")]
    Format(String),
    #[error("FSB5 sound in mode {0} ({1}) is not supported yet")]
    Unsupported(u32, &'static str),
    #[error("no Vorbis setup header with CRC {0:#010x}")]
    NoSetup(u32),
    #[error("Vorbis: {0}")]
    Vorbis(String),
    #[error("sound output: {0}")]
    Output(String),
}

pub type Result<T> = std::result::Result<T, Error>;

fn format(what: impl Into<String>) -> Error {
    Error::Format(what.into())
}
