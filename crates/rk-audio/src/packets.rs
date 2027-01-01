// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Sounds that are kept as packets, each of a known number of frames: Ogg
//! Vorbis, Ogg Opus and FLAC. What plays is found by the packet it is in.

use std::io::Cursor;

use lewton::audio::{get_decoded_sample_count, read_audio_packet_generic, PreviousWindowRight};
use lewton::header::{IdentHeader, SetupHeader};
use lewton::samples::InterleavedSamples;
use opus_pure::OpusDecoder;

use crate::vorbis::{last_granule, ogg_packets, read_vorbis};
use crate::{format, Result};

/// Opus always decodes at this rate.
const OPUS_RATE: u32 = 48_000;
/// Frames that an Opus decoder reads before what it gives is right: 200 ms.
/// RFC 7845 asks for 80 at least, which leaves it a few percent off.
const OPUS_LEAD: i64 = 9600;

pub(crate) struct Packets {
    codec: Codec,
    pub rate: u32,
    pub channels: usize,
    /// The sound's length in frames.
    pub frames: i64,
    data: Vec<Vec<u8>>,
    /// The first frame each packet gives, and the end.
    pub starts: Vec<i64>,
}

enum Codec {
    Vorbis(Box<(IdentHeader, SetupHeader)>),
    Opus { gain: f32 },
    Flac { scale: f32 },
}

/// What a decoder keeps from one packet to the next.
pub(crate) enum State {
    Vorbis(PreviousWindowRight),
    Opus(Option<Box<OpusDecoder>>),
    Flac,
}

/// Reads an Ogg stream of Vorbis or Opus.
pub(crate) fn open_ogg(bytes: &[u8]) -> Result<Packets> {
    let packets = ogg_packets(bytes)?;
    match packets.first() {
        Some(head) if head.starts_with(b"OpusHead") => open_opus(packets, last_granule(bytes)),
        Some(head) if head.starts_with(b"\x01vorbis") => open_vorbis(packets, last_granule(bytes)),
        _ => Err(format("Ogg: it holds neither Vorbis nor Opus")),
    }
}

fn open_vorbis(packets: Vec<Vec<u8>>, granule: Option<u64>) -> Result<Packets> {
    let (ident, setup, data) = read_vorbis(packets)?;
    // The first packet only begins the overlap.
    let frames = data.iter().enumerate().map(|(i, packet)| match i {
        0 => 0,
        _ => get_decoded_sample_count(&ident, &setup, packet).unwrap_or(0) as i64,
    });
    let starts = starts(0, frames);
    let end = *starts.last().unwrap();
    Ok(Packets {
        rate: ident.audio_sample_rate,
        channels: ident.audio_channels as usize,
        // The last page's granule position cuts the last block where the
        // sound ends.
        frames: granule.map_or(end, |g| end.min(g as i64)),
        codec: Codec::Vorbis(Box::new((ident, setup))),
        data,
        starts,
    })
}

fn open_opus(mut data: Vec<Vec<u8>>, granule: Option<u64>) -> Result<Packets> {
    let head = data.first().filter(|h| h.len() >= 19 && data.len() > 2);
    let head = head.ok_or_else(|| format("Opus: it has no sound"))?;
    let channels = head[9] as usize;
    if !(1..=2).contains(&channels) {
        return Err(format(format!(
            "Opus: {channels} channels are not supported, only one or two"
        )));
    }
    let skip = i64::from(u16::from_le_bytes([head[10], head[11]]));
    let gain = f32::from(i16::from_le_bytes([head[16], head[17]])) / 256.0;
    data.drain(..2);
    // What is before the sound itself comes before its frame 0.
    let starts = starts(-skip, data.iter().map(|p| opus_frames(p)));
    let end = *starts.last().unwrap();
    Ok(Packets {
        codec: Codec::Opus {
            gain: 10f32.powf(gain / 20.0),
        },
        rate: OPUS_RATE,
        channels,
        frames: granule.map_or(end, |g| end.min(g as i64 - skip)).max(0),
        data,
        starts,
    })
}

/// Reads a FLAC file, which may have a tag before it.
pub(crate) fn open_flac(bytes: &[u8]) -> Result<Packets> {
    let bytes = &bytes[id3_len(bytes)..];
    let mut at = 4;
    let mut info = None;
    loop {
        let head = bytes
            .get(at..at + 4)
            .ok_or_else(|| format("FLAC: its headers are cut off"))?;
        let size = u32::from_be_bytes([0, head[1], head[2], head[3]]) as usize;
        if head[0] & 0x7f == 0 {
            info = bytes.get(at + 4..at + 4 + size.min(18)).filter(|i| i.len() == 18);
        }
        at += 4 + size;
        if head[0] & 0x80 != 0 {
            break;
        }
    }
    let info = info.ok_or_else(|| format("FLAC: it does not say what it holds"))?;
    let word = u64::from_be_bytes(info[10..18].try_into().unwrap());
    let rate = (word >> 44) as u32;
    let channels = ((word >> 41) & 7) as usize + 1;
    let bits = ((word >> 36) & 31) as u32 + 1;
    let total = (word & 0xF_FFFF_FFFF) as i64;
    let least = u32::from_be_bytes([0, info[4], info[5], info[6]]) as usize;

    // Where the frames are: each header tells its place and has a check.
    let mut found: Vec<(usize, i64)> = Vec::new();
    let mut frames = Vec::new();
    while let Some(next) = bytes.get(at..).and_then(|b| b.iter().position(|b| *b == 0xff)) {
        at += next;
        let place = found.last().map(|(_, number)| number);
        match flac_header(&bytes[at..]) {
            Some(h) if place.is_none_or(|n| h.number == n + if h.by_frame { 1 } else { *frames.last().unwrap() }) => {
                found.push((at, h.number));
                frames.push(h.size);
                at += least.max(2);
            }
            _ => at += 1,
        }
    }
    if found.is_empty() || rate == 0 {
        return Err(format("FLAC: it has no sound"));
    }
    let ends = found.iter().skip(1).map(|f| f.0).chain([bytes.len()]);
    let data = found.iter().zip(ends).map(|(f, end)| bytes[f.0..end].to_vec());
    let starts = starts(0, frames.into_iter());
    let end = *starts.last().unwrap();
    Ok(Packets {
        codec: Codec::Flac {
            scale: 1.0 / (1u64 << (bits - 1)) as f32,
        },
        rate,
        channels,
        frames: if total > 0 { end.min(total) } else { end },
        data: data.collect(),
        starts,
    })
}

struct FlacHeader {
    /// Frames of sound in it.
    size: i64,
    /// Which frame it is, or which sample it begins with.
    number: i64,
    by_frame: bool,
}

fn flac_header(b: &[u8]) -> Option<FlacHeader> {
    let by_frame = match b.get(..4)? {
        [0xff, 0xf8, ..] => true,
        [0xff, 0xf9, ..] => false,
        _ => return None,
    };
    // A number written as UTF-8 writes a letter, but longer.
    let extra = match b.get(4)?.leading_ones() {
        0 => 0,
        n @ 2..=7 => n as usize - 1,
        _ => return None,
    };
    let mut number = i64::from(b[4]) & (0x7f >> if extra > 0 { extra + 1 } else { 0 });
    for byte in b.get(5..5 + extra)? {
        if byte & 0xc0 != 0x80 {
            return None;
        }
        number = number << 6 | i64::from(byte & 0x3f);
    }
    let mut at = 5 + extra;
    let size = match b[2] >> 4 {
        1 => 192,
        n @ 2..=5 => 576 << (n - 2),
        6 => {
            at += 1;
            i64::from(*b.get(at - 1)?) + 1
        }
        7 => {
            at += 2;
            i64::from(u16::from_be_bytes([*b.get(at - 2)?, *b.get(at - 1)?])) + 1
        }
        n @ 8..=15 => 256 << (n - 8),
        _ => return None,
    };
    at += match b[2] & 15 {
        12 => 1,
        13 | 14 => 2,
        15 => return None,
        _ => 0,
    };
    let crc = b.get(..at)?.iter().fold(0u8, |crc, byte| {
        (0..8).fold(crc ^ byte, |c, _| if c & 0x80 != 0 { c << 1 ^ 7 } else { c << 1 })
    });
    (crc == *b.get(at)?).then_some(FlacHeader { size, number, by_frame })
}

/// The length of an ID3 tag at the start of a file, 0 if there is none.
pub(crate) fn id3_len(b: &[u8]) -> usize {
    if !b.starts_with(b"ID3") || b.len() < 10 {
        return 0;
    }
    let size = b[6..10].iter().fold(0, |n, b| n << 7 | usize::from(b & 0x7f));
    let foot = if b[5] & 0x10 != 0 { 10 } else { 0 };
    (10 + size + foot).min(b.len())
}

/// The frames an Opus packet holds, by its first bytes (RFC 6716, 3.1).
fn opus_frames(packet: &[u8]) -> i64 {
    let Some(toc) = packet.first() else { return 0 };
    let config = usize::from(toc >> 3);
    let one = match config {
        0..=11 => [480, 960, 1920, 2880][config & 3],
        12..=15 => [480, 960][config & 1],
        _ => [120, 240, 480, 960][config & 3],
    };
    one * match toc & 3 {
        0 => 1,
        1 | 2 => 2,
        _ => i64::from(packet.get(1).map_or(0, |b| b & 0x3f)),
    }
}

fn starts(first: i64, frames: impl Iterator<Item = i64>) -> Vec<i64> {
    let mut starts = vec![first];
    for n in frames {
        starts.push(starts.last().unwrap() + n);
    }
    starts
}

impl Packets {
    /// Bytes it takes.
    pub fn bytes(&self) -> usize {
        let one = |p: &Vec<u8>| p.len() + std::mem::size_of::<Vec<u8>>() + 8;
        self.data.iter().map(one).sum()
    }

    pub fn len(&self) -> usize {
        self.data.len()
    }

    /// A decoder that begins at any packet.
    pub fn state(&self) -> State {
        match &self.codec {
            Codec::Vorbis(_) => State::Vorbis(PreviousWindowRight::new()),
            Codec::Opus { .. } => State::Opus(OpusDecoder::new(OPUS_RATE as i32, self.channels).ok().map(Box::new)),
            Codec::Flac { .. } => State::Flac,
        }
    }

    /// The packet a new decoder has to begin with for `packet` to be right.
    pub fn lead(&self, packet: usize) -> usize {
        match &self.codec {
            Codec::Vorbis(_) => packet.saturating_sub(1),
            Codec::Opus { .. } => {
                let from = self.starts[packet] - OPUS_LEAD;
                self.starts.partition_point(|s| *s <= from).saturating_sub(1)
            }
            Codec::Flac { .. } => packet,
        }
    }

    /// Decodes a packet to the end of `out`. A broken one adds nothing.
    pub fn decode(&self, packet: usize, state: &mut State, out: &mut Vec<f32>) {
        let data = &self.data[packet];
        match (&self.codec, state) {
            (Codec::Vorbis(headers), State::Vorbis(window)) => {
                let got = read_audio_packet_generic::<InterleavedSamples<f32>>(&headers.0, &headers.1, data, window);
                out.extend(got.into_iter().flat_map(|g| g.samples));
            }
            (Codec::Opus { gain }, State::Opus(Some(decoder))) => {
                let was = out.len();
                let frames = opus_frames(data) as usize;
                out.resize(was + frames * self.channels, 0.0);
                // An empty packet would repeat the one before.
                if !data.is_empty() && decoder.decode(data, frames, &mut out[was..]).is_err() {
                    out[was..].fill(0.0);
                }
                out[was..].iter_mut().for_each(|s| *s *= gain);
            }
            (Codec::Flac { scale }, _) => {
                let mut reader = claxon::frame::FrameReader::new(Cursor::new(data));
                if let Ok(Some(block)) = reader.read_next_or_eof(Vec::new()) {
                    let channels = block.channels();
                    for i in 0..block.duration() {
                        out.extend((0..channels).map(|c| block.sample(c, i) as f32 * scale));
                    }
                }
            }
            _ => {}
        }
    }
}
