// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A sound file kept as it is and decoded while it plays, so that a long
//! song starts at once and takes little memory. Only Ogg Vorbis is worth
//! that; the others are decoded whole.

use std::sync::Arc;

use lewton::audio::{get_decoded_sample_count, read_audio_packet_generic, PreviousWindowRight};
use lewton::header::{IdentHeader, SetupHeader};
use lewton::samples::InterleavedSamples;

use crate::clip::Decoded;
use crate::Result;

/// Frames kept before the one asked for last, for the interpolation.
const BEHIND: i64 = 4;

pub struct Sound {
    rate: u32,
    channels: usize,
    frames: i64,
    kind: Kind,
}

enum Kind {
    Silence,
    Whole(Arc<[f32]>),
    Ogg(Box<Ogg>),
}

pub(crate) struct Ogg {
    pub ident: IdentHeader,
    pub setup: SetupHeader,
    /// The audio packets.
    pub packets: Vec<Vec<u8>>,
    /// The first frame each packet gives, and the end.
    starts: Vec<i64>,
}

impl Ogg {
    pub fn new(ident: IdentHeader, setup: SetupHeader, packets: Vec<Vec<u8>>) -> Ogg {
        let mut starts = vec![0];
        for (i, packet) in packets.iter().enumerate() {
            // The first only begins the overlap.
            let frames = match i {
                0 => 0,
                _ => get_decoded_sample_count(&ident, &setup, packet).unwrap_or(0),
            };
            starts.push(starts[i] + frames as i64);
        }
        Ogg {
            ident,
            setup,
            packets,
            starts,
        }
    }
}

impl Sound {
    /// Reads a sound file: Ogg Vorbis, WAV, or an FSB5 bank.
    pub fn open(bytes: &[u8]) -> Result<Sound> {
        if bytes.starts_with(b"OggS") {
            let (ogg, frames) = crate::vorbis::open_ogg(bytes)?;
            let end = *ogg.starts.last().unwrap();
            return Ok(Sound {
                rate: ogg.ident.audio_sample_rate,
                channels: ogg.ident.audio_channels as usize,
                frames: frames.map_or(end, |f| end.min(f as i64)),
                kind: Kind::Ogg(Box::new(ogg)),
            });
        }
        Ok(crate::decode(bytes)?.into())
    }

    pub fn silence(seconds: f64) -> Sound {
        const RATE: u32 = 48_000;
        Sound {
            rate: RATE,
            channels: 1,
            frames: (seconds.max(0.0) * f64::from(RATE)) as i64,
            kind: Kind::Silence,
        }
    }

    pub fn rate(&self) -> u32 {
        self.rate
    }

    pub fn frames(&self) -> i64 {
        self.frames
    }

    pub fn seconds(&self) -> f64 {
        self.frames as f64 / f64::from(self.rate.max(1))
    }

    /// Bytes it takes.
    pub fn bytes(&self) -> usize {
        match &self.kind {
            Kind::Silence => 0,
            Kind::Whole(samples) => std::mem::size_of_val::<[f32]>(samples),
            Kind::Ogg(ogg) => ogg
                .packets
                .iter()
                .map(|p| p.len() + std::mem::size_of::<Vec<u8>>() + 8)
                .sum(),
        }
    }
}

impl From<Decoded> for Sound {
    fn from(clip: Decoded) -> Sound {
        Sound {
            rate: clip.rate,
            channels: clip.channels.max(1) as usize,
            frames: clip.frames() as i64,
            kind: Kind::Whole(clip.samples),
        }
    }
}

/// Reads the frames of a sound, best one after the other.
pub struct Reader {
    sound: Arc<Sound>,
    window: PreviousWindowRight,
    /// The packet to decode next.
    next: usize,
    /// Decoded frames, from the frame `first`.
    samples: Vec<f32>,
    first: i64,
}

impl Reader {
    pub fn new(sound: Arc<Sound>) -> Reader {
        Reader {
            sound,
            window: PreviousWindowRight::new(),
            next: 0,
            samples: Vec::new(),
            first: 0,
        }
    }

    pub fn sound(&self) -> &Arc<Sound> {
        &self.sound
    }

    /// The left and right samples of a frame; silence outside the sound.
    pub fn frame(&mut self, k: i64) -> [f32; 2] {
        if k < 0 || k >= self.sound.frames {
            return [0.0; 2];
        }
        let channels = self.sound.channels;
        let sound = self.sound.clone();
        let (samples, at) = match &sound.kind {
            Kind::Silence => return [0.0; 2],
            Kind::Whole(samples) => (&samples[..], k as usize * channels),
            Kind::Ogg(ogg) => {
                self.reach(ogg, channels, k);
                (&self.samples[..], (k - self.first) as usize * channels)
            }
        };
        let one = |c: usize| samples.get(at + c).copied().unwrap_or(0.0);
        match channels {
            1 => [one(0); 2],
            _ => [one(0), one(1)],
        }
    }

    /// Decodes until the frame `k` is there.
    fn reach(&mut self, ogg: &Ogg, channels: usize, k: i64) {
        let end = self.first + (self.samples.len() / channels) as i64;
        if (self.first..end).contains(&k) {
            return;
        }
        let holds = ogg.starts.partition_point(|s| *s <= k).saturating_sub(1);
        // Not among the next few: starts over from the packet before it.
        if k < self.first || holds > self.next + 4 {
            self.next = holds.saturating_sub(1);
            self.window = PreviousWindowRight::new();
            self.samples.clear();
            self.first = ogg.starts[holds];
        } else {
            let old = (k - BEHIND - self.first).clamp(0, end - self.first);
            self.samples.drain(..old as usize * channels);
            self.first += old;
        }
        while self.next <= holds && self.next < ogg.packets.len() {
            let got = read_audio_packet_generic::<InterleavedSamples<f32>>(
                &ogg.ident,
                &ogg.setup,
                &ogg.packets[self.next],
                &mut self.window,
            );
            // The packet before the first wanted gives none.
            if ogg.starts[self.next] >= self.first {
                let frames = ogg.starts[self.next + 1] - ogg.starts[self.next];
                let whole = self.samples.len() + frames as usize * channels;
                if let Ok(got) = got {
                    self.samples.extend_from_slice(&got.samples);
                }
                // A broken packet is silent.
                self.samples.resize(whole, 0.0);
            }
            self.next += 1;
        }
    }
}
