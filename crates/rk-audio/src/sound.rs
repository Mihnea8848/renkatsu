// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A sound file kept as it is and decoded while it plays, so that a long
//! song starts at once and takes little memory: Ogg Vorbis, Opus, MP3 and
//! FLAC. The others are decoded whole.

use std::io::Cursor;
use std::sync::Arc;

use crate::clip::Decoded;
use crate::packets::{self, Packets, State};
use crate::{format, Result};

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
    Packets(Box<Packets>),
    Mp3(Arc<[u8]>),
}

type Mp3 = nanomp3::Reader<Cursor<Arc<[u8]>>>;

/// How a sound file is written, by its first bytes.
#[derive(Clone, Copy, PartialEq, Eq)]
pub(crate) enum Format {
    Wav,
    Ogg,
    Flac,
    Mp3,
    Bank,
}

impl Format {
    pub fn of(bytes: &[u8]) -> Option<Format> {
        let inside = &bytes[packets::id3_len(bytes)..];
        Some(match bytes {
            _ if bytes.starts_with(b"RIFF") => Format::Wav,
            _ if bytes.starts_with(b"OggS") => Format::Ogg,
            _ if bytes.starts_with(b"FSB5") => Format::Bank,
            _ if inside.starts_with(b"fLaC") => Format::Flac,
            _ if nanomp3::detect(bytes) => Format::Mp3,
            _ => return None,
        })
    }
}

impl Sound {
    /// Reads a sound file: Ogg Vorbis, Opus, MP3, MP2, FLAC, WAV, or an
    /// FSB5 bank.
    pub fn open(bytes: &[u8]) -> Result<Sound> {
        let packets = match Format::of(bytes) {
            Some(Format::Ogg) => packets::open_ogg(bytes)?,
            Some(Format::Flac) => packets::open_flac(bytes)?,
            Some(Format::Mp3) => return Sound::open_mp3(bytes),
            Some(Format::Wav | Format::Bank) => return Ok(crate::decode(bytes)?.into()),
            None => return Err(format("save it as Opus, Ogg Vorbis, MP3, FLAC or WAV")),
        };
        Ok(Sound {
            rate: packets.rate,
            channels: packets.channels,
            frames: packets.frames,
            kind: Kind::Packets(Box::new(packets)),
        })
    }

    fn open_mp3(bytes: &[u8]) -> Result<Sound> {
        let bytes: Arc<[u8]> = bytes.into();
        let mp3 = Mp3::new(Cursor::new(bytes.clone())).map_err(|e| format(format!("MP3: {e}")))?;
        let channels = mp3.channels().ok_or_else(|| format("MP3: it has no sound"))?;
        Ok(Sound {
            rate: mp3.sample_rate(),
            channels: channels as usize,
            frames: mp3.total_samples().unwrap_or(0) as i64,
            kind: Kind::Mp3(bytes),
        })
    }

    /// The whole of it, decoded.
    pub(crate) fn decoded(self) -> Decoded {
        let (rate, frames, channels) = (self.rate, self.frames, self.channels.min(2));
        let mut reader = Reader::new(Arc::new(self));
        let samples = (0..frames).flat_map(|k| reader.frame(k).into_iter().take(channels));
        Decoded {
            rate,
            channels: channels as u16,
            samples: samples.collect::<Vec<f32>>().into(),
        }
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
            Kind::Packets(packets) => packets.bytes(),
            Kind::Mp3(bytes) => bytes.len(),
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
    decoder: Decoder,
    /// Decoded frames, from the frame `first`.
    samples: Vec<f32>,
    first: i64,
}

enum Decoder {
    None,
    /// With the packet to decode next.
    Packets(State, usize),
    /// None once it can not be read.
    Mp3(Option<Box<Mp3>>),
}

impl Reader {
    pub fn new(sound: Arc<Sound>) -> Reader {
        let (decoder, first) = match &sound.kind {
            Kind::Silence | Kind::Whole(_) => (Decoder::None, 0),
            Kind::Packets(p) => (Decoder::Packets(p.state(), 0), p.starts[0]),
            Kind::Mp3(bytes) => {
                // Its length is known already.
                let options = nanomp3::Options::default().skip_scan(true);
                let mp3 = Mp3::with_options(Cursor::new(bytes.clone()), options);
                (Decoder::Mp3(mp3.ok().map(Box::new)), 0)
            }
        };
        Reader {
            sound,
            decoder,
            samples: Vec::new(),
            first,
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
            Kind::Packets(packets) => {
                self.reach(packets, k);
                (&self.samples[..], (k - self.first) as usize * channels)
            }
            Kind::Mp3(_) => {
                self.reach_mp3(k);
                (&self.samples[..], (k - self.first) as usize * channels)
            }
        };
        let one = |c: usize| samples.get(at + c).copied().unwrap_or(0.0);
        match channels {
            1 => [one(0); 2],
            _ => [one(0), one(1)],
        }
    }

    /// The frame after the decoded ones.
    fn end(&self) -> i64 {
        self.first + (self.samples.len() / self.sound.channels) as i64
    }

    /// Lets go of the frames well before `k`.
    fn drop_before(&mut self, k: i64) {
        let old = (k - BEHIND - self.first).clamp(0, self.end() - self.first);
        self.samples.drain(..old as usize * self.sound.channels);
        self.first += old;
    }

    /// Decodes until the frame `k` is there.
    fn reach(&mut self, packets: &Packets, k: i64) {
        if (self.first..self.end()).contains(&k) {
            return;
        }
        let holds = packets.starts.partition_point(|s| *s <= k).saturating_sub(1);
        let Decoder::Packets(_, next) = self.decoder else {
            return;
        };
        // Not among the next few: starts over from a little before it.
        if k < self.first || holds > next + 4 {
            self.decoder = Decoder::Packets(packets.state(), packets.lead(holds));
            self.samples.clear();
            self.first = packets.starts[holds];
        } else {
            self.drop_before(k);
        }
        let Decoder::Packets(state, next) = &mut self.decoder else {
            return;
        };
        while *next <= holds && *next < packets.len() {
            let was = self.samples.len();
            packets.decode(*next, state, &mut self.samples);
            // Those before the first wanted only lead to it.
            let wanted = packets.starts[*next] >= self.first;
            let frames = packets.starts[*next + 1] - packets.starts[*next];
            let whole = was + if wanted { frames as usize * packets.channels } else { 0 };
            // A broken packet is silent.
            self.samples.resize(whole, 0.0);
            *next += 1;
        }
    }

    fn reach_mp3(&mut self, k: i64) {
        if (self.first..self.end()).contains(&k) {
            return;
        }
        let far = k < self.first || k > self.end() + 5000;
        match far {
            true => {
                self.samples.clear();
                self.first = k;
            }
            false => self.drop_before(k),
        }
        let channels = self.sound.channels;
        let Decoder::Mp3(mp3) = &mut self.decoder else { return };
        let mut wrong = far && mp3.as_mut().is_some_and(|m| m.seek(k as u64).is_err());
        while !wrong && self.samples.len() as i64 <= (k - self.first) * channels as i64 {
            match mp3.as_mut().map(|m| m.read_frame()) {
                Some(Ok(Some(samples))) => self.samples.extend_from_slice(samples),
                _ => wrong = true,
            }
        }
        if wrong {
            // Silent from here on.
            let whole = (k - self.first + 1) as usize * channels;
            self.samples.resize(whole.max(self.samples.len()), 0.0);
        }
    }
}
