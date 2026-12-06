// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! FMOD's FSB5 sound bank, the form Unity 5 stores an AudioClip's samples
//! in. Read as the files hold it: a header, a bit field and chunks for
//! each subsound, a name table, then the sample data. Koikatsu's clips are
//! version 1 with one subsound each.

use crate::{format, Result};

/// How the samples of a bank are coded.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Mode {
    Pcm16,
    ImaAdpcm,
    Vorbis,
    Other(u32),
}

impl Mode {
    fn from_u32(v: u32) -> Mode {
        match v {
            2 => Mode::Pcm16,
            7 => Mode::ImaAdpcm,
            15 => Mode::Vorbis,
            v => Mode::Other(v),
        }
    }

    pub fn number(self) -> u32 {
        match self {
            Mode::Pcm16 => 2,
            Mode::ImaAdpcm => 7,
            Mode::Vorbis => 15,
            Mode::Other(v) => v,
        }
    }

    pub fn name(self) -> &'static str {
        match self.number() {
            1 => "PCM8",
            2 => "PCM16",
            3 => "PCM24",
            4 => "PCM32",
            5 => "PCM float",
            6 => "GameCube ADPCM",
            7 => "IMA ADPCM",
            8 => "VAG",
            9 => "HEVAG",
            10 => "XMA",
            11 => "MPEG",
            12 => "CELT",
            13 => "AT9",
            14 => "XWMA",
            15 => "Vorbis",
            _ => "unknown",
        }
    }
}

/// One sound of a bank.
#[derive(Debug, Clone, PartialEq)]
pub struct Subsound {
    pub rate: u32,
    pub channels: u16,
    /// Frames (samples per channel) the sound holds.
    pub frames: u64,
    /// Byte range of its data in the bank.
    pub data: std::ops::Range<usize>,
    /// The CRC32 of the Vorbis setup header the data was coded with.
    pub vorbis_crc: Option<u32>,
    /// Loop start and end in frames, when the bank names one.
    pub looped: Option<(u32, u32)>,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Bank {
    pub version: u32,
    pub mode: Mode,
    pub subsounds: Vec<Subsound>,
}

fn u32_at(b: &[u8], at: usize) -> Result<u32> {
    b.get(at..at + 4)
        .map(|s| u32::from_le_bytes(s.try_into().unwrap()))
        .ok_or_else(|| format("FSB5: unexpected end of data"))
}

fn u64_at(b: &[u8], at: usize) -> Result<u64> {
    b.get(at..at + 8)
        .map(|s| u64::from_le_bytes(s.try_into().unwrap()))
        .ok_or_else(|| format("FSB5: unexpected end of data"))
}

/// The rate a subsound's frequency index stands for (vgmstream's table).
fn rate_of(index: u64) -> u32 {
    match index {
        1 => 8_000,
        2 => 11_000,
        3 => 11_025,
        4 => 16_000,
        5 => 22_050,
        6 => 24_000,
        7 => 32_000,
        8 => 44_100,
        9 => 48_000,
        10 => 96_000,
        _ => 44_100,
    }
}

/// Chunk types after a subsound's bit field.
const CHUNK_CHANNELS: u32 = 1;
const CHUNK_FREQUENCY: u32 = 2;
const CHUNK_LOOP: u32 = 3;
const CHUNK_VORBISDATA: u32 = 11;

impl Bank {
    pub fn parse(b: &[u8]) -> Result<Bank> {
        if b.get(..4) != Some(b"FSB5") {
            return Err(format("not an FSB5 bank"));
        }
        let version = u32_at(b, 4)?;
        let count = u32_at(b, 8)? as usize;
        let sample_headers = u32_at(b, 12)? as usize;
        let names = u32_at(b, 16)? as usize;
        let data_size = u32_at(b, 20)? as usize;
        let mode = Mode::from_u32(u32_at(b, 24)?);
        // Version 0 has one more word in its header.
        let header = if version == 0 { 0x40 } else { 0x3C };
        let data_start = header + sample_headers + names;
        let data_end = (data_start + data_size).min(b.len());
        if data_start > b.len() {
            return Err(format("FSB5: data starts past the end"));
        }
        let mut at = header;
        let mut found = Vec::with_capacity(count);
        let mut offsets = Vec::with_capacity(count);
        for _ in 0..count {
            let bits = u64_at(b, at)?;
            at += 8;
            let mut more = bits & 1 != 0;
            let mut rate = rate_of((bits >> 1) & 0xF);
            let mut channels = match (bits >> 5) & 3 {
                0 => 1,
                1 => 2,
                2 => 6,
                _ => 8,
            };
            let offset = (((bits >> 7) & 0x07FF_FFFF) << 5) as usize;
            let frames = (bits >> 34) & 0x3FFF_FFFF;
            let (mut vorbis_crc, mut looped) = (None, None);
            while more {
                let c = u32_at(b, at)?;
                at += 4;
                more = c & 1 != 0;
                let size = ((c >> 1) & 0xFF_FFFF) as usize;
                let kind = (c >> 25) & 0x7F;
                let body = b
                    .get(at..at + size)
                    .ok_or_else(|| format("FSB5: chunk runs past the end"))?;
                match kind {
                    CHUNK_CHANNELS if size >= 1 => channels = body[0] as u16,
                    CHUNK_FREQUENCY if size >= 4 => rate = u32_at(body, 0)?,
                    CHUNK_LOOP if size >= 8 => looped = Some((u32_at(body, 0)?, u32_at(body, 4)?)),
                    CHUNK_VORBISDATA if size >= 4 => vorbis_crc = Some(u32_at(body, 0)?),
                    _ => {}
                }
                at += size;
            }
            offsets.push(offset);
            found.push(Subsound {
                rate,
                channels,
                frames,
                data: 0..0,
                vorbis_crc,
                looped,
            });
        }
        if at > header + sample_headers {
            return Err(format("FSB5: sample headers run past their size"));
        }
        for i in 0..found.len() {
            let start = data_start + offsets[i];
            let end = offsets.get(i + 1).map_or(data_end, |o| data_start + o).min(data_end);
            if start > end {
                return Err(format("FSB5: subsound data out of order"));
            }
            found[i].data = start..end;
        }
        Ok(Bank {
            version,
            mode,
            subsounds: found,
        })
    }
}

/// The Vorbis packets of a subsound's data: each a little-endian `u16`
/// length and the packet, until a length of 0 or 0xFFFF or the end.
pub fn vorbis_packets(data: &[u8]) -> impl Iterator<Item = &[u8]> {
    let mut at = 0usize;
    std::iter::from_fn(move || {
        let len = u16::from_le_bytes(data.get(at..at + 2)?.try_into().unwrap()) as usize;
        if len == 0 || len == 0xFFFF {
            return None;
        }
        let packet = data.get(at + 2..at + 2 + len)?;
        at += 2 + len;
        Some(packet)
    })
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;

    /// A version 1 bank with one subsound, chunks as given (type, body),
    /// and `data` as its sample data.
    pub fn bank(
        mode: u32,
        rate_index: u64,
        stereo: bool,
        frames: u64,
        chunks: &[(u32, Vec<u8>)],
        data: &[u8],
    ) -> Vec<u8> {
        let mut headers = Vec::new();
        let bits = (!chunks.is_empty() as u64) | (rate_index << 1) | ((stereo as u64) << 5) | (frames << 34);
        headers.extend_from_slice(&bits.to_le_bytes());
        for (i, (kind, body)) in chunks.iter().enumerate() {
            let more = (i + 1 < chunks.len()) as u32;
            headers.extend_from_slice(&(more | ((body.len() as u32) << 1) | (kind << 25)).to_le_bytes());
            headers.extend_from_slice(body);
        }
        let mut b = b"FSB5".to_vec();
        for v in [1, 1, headers.len() as u32, 0, data.len() as u32, mode] {
            b.extend_from_slice(&v.to_le_bytes());
        }
        b.resize(0x3C, 0);
        b.extend_from_slice(&headers);
        b.extend_from_slice(data);
        b
    }

    fn packets(list: &[&[u8]], end: u16) -> Vec<u8> {
        let mut d = Vec::new();
        for p in list {
            d.extend_from_slice(&(p.len() as u16).to_le_bytes());
            d.extend_from_slice(p);
        }
        d.extend_from_slice(&end.to_le_bytes());
        d.extend_from_slice(b"junk after the end");
        d
    }

    #[test]
    fn bit_field_and_chunks() {
        let mut vorbis = 0x6d39_bf3eu32.to_le_bytes().to_vec();
        vorbis.extend_from_slice(&[1, 0, 0, 0, 2, 0, 0, 0]);
        let mut looped = 10u32.to_le_bytes().to_vec();
        looped.extend_from_slice(&900u32.to_le_bytes());
        let b = bank(
            15,
            8,
            true,
            23_445,
            &[(CHUNK_LOOP, looped), (CHUNK_VORBISDATA, vorbis)],
            &[1, 2, 3],
        );
        let bank = Bank::parse(&b).unwrap();
        assert_eq!(bank.version, 1);
        assert_eq!(bank.mode, Mode::Vorbis);
        let s = &bank.subsounds[0];
        assert_eq!((s.rate, s.channels, s.frames), (44_100, 2, 23_445));
        assert_eq!(s.vorbis_crc, Some(0x6d39_bf3e));
        assert_eq!(s.looped, Some((10, 900)));
        assert_eq!(&b[s.data.clone()], &[1, 2, 3]);
    }

    #[test]
    fn rates_and_mono() {
        let b = bank(2, 5, false, 207_583, &[], &[]);
        let s = &Bank::parse(&b).unwrap().subsounds[0];
        assert_eq!((s.rate, s.channels, s.frames), (22_050, 1, 207_583));
        let b = bank(2, 9, true, 1, &[], &[]);
        assert_eq!(Bank::parse(&b).unwrap().subsounds[0].rate, 48_000);
    }

    #[test]
    fn packet_walk_stops_at_both_ends() {
        let data = packets(&[b"abc", b"de"], 0);
        assert_eq!(vorbis_packets(&data).collect::<Vec<_>>(), vec![&b"abc"[..], b"de"]);
        let data = packets(&[b"x"], 0xFFFF);
        assert_eq!(vorbis_packets(&data).count(), 1);
        // A length past the end stops too.
        assert_eq!(vorbis_packets(&[9, 0, 1]).count(), 0);
    }

    #[test]
    fn refuses_other_data() {
        assert!(Bank::parse(b"OggS....").is_err());
        let mut b = bank(15, 8, true, 1, &[(CHUNK_VORBISDATA, vec![0; 4])], &[]);
        b.truncate(0x3C + 6);
        assert!(Bank::parse(&b).is_err());
    }
}
