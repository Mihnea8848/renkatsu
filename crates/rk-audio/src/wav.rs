// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! WAV files: written as 16-bit PCM to listen to a decoded clip, and
//! read in the common kinds (8, 16, 24 and 32-bit PCM, 32 and 64-bit
//! float) for the sounds a project brings in.

use crate::clip::Decoded;
use crate::{format, Result};

/// A sample between -1 and 1 as a 16-bit one, clamped only here. Cut
/// towards zero, as FMOD's own conversion does: the first sample of a
/// voice that is not 0 is then where FMOD's is.
pub fn to_i16(s: f32) -> i16 {
    (s * 32768.0).clamp(-32768.0, 32767.0) as i16
}

/// The clip as a WAV file's bytes.
pub fn encode(clip: &Decoded) -> Vec<u8> {
    let channels = clip.channels as u32;
    let data = clip.samples.len() as u32 * 2;
    let mut b = Vec::with_capacity(44 + data as usize);
    b.extend_from_slice(b"RIFF");
    b.extend_from_slice(&(36 + data).to_le_bytes());
    b.extend_from_slice(b"WAVEfmt ");
    b.extend_from_slice(&16u32.to_le_bytes());
    b.extend_from_slice(&1u16.to_le_bytes());
    b.extend_from_slice(&(channels as u16).to_le_bytes());
    b.extend_from_slice(&clip.rate.to_le_bytes());
    b.extend_from_slice(&(clip.rate * channels * 2).to_le_bytes());
    b.extend_from_slice(&((channels * 2) as u16).to_le_bytes());
    b.extend_from_slice(&16u16.to_le_bytes());
    b.extend_from_slice(b"data");
    b.extend_from_slice(&data.to_le_bytes());
    for &s in clip.samples.iter() {
        b.extend_from_slice(&to_i16(s).to_le_bytes());
    }
    b
}

/// The clip as a WAV file's bytes with `tags` after the samples, as
/// `KEY=value` lines in the comment of a `LIST` `INFO` chunk.
pub fn encode_tagged(clip: &Decoded, tags: &[(&str, &str)]) -> Vec<u8> {
    let mut b = encode(clip);
    if tags.is_empty() {
        return b;
    }
    let mut text: String = tags
        .iter()
        .map(|(k, v)| format!("{}={}\n", k.to_ascii_uppercase(), v.replace('\n', " ")))
        .collect();
    text.push('\0');
    if text.len() % 2 == 1 {
        text.push('\0');
    }
    let size = 4 + 8 + text.len() as u32;
    b.extend_from_slice(b"LIST");
    b.extend_from_slice(&size.to_le_bytes());
    b.extend_from_slice(b"INFOICMT");
    b.extend_from_slice(&(text.len() as u32).to_le_bytes());
    b.extend_from_slice(text.as_bytes());
    let riff = b.len() as u32 - 8;
    b[4..8].copy_from_slice(&riff.to_le_bytes());
    b
}

/// The tags `encode_tagged` wrote, keys upper case.
pub fn tags(b: &[u8]) -> Vec<(String, String)> {
    let mut at = 12;
    while at + 8 <= b.len() {
        let size = u32::from_le_bytes([b[at + 4], b[at + 5], b[at + 6], b[at + 7]]) as usize;
        let body = &b[at + 8..(at + 8 + size).min(b.len())];
        if &b[at..at + 4] == b"LIST" && body.starts_with(b"INFO") {
            let mut i = 4;
            while i + 8 <= body.len() {
                let n = u32::from_le_bytes([body[i + 4], body[i + 5], body[i + 6], body[i + 7]]) as usize;
                let text = &body[i + 8..(i + 8 + n).min(body.len())];
                if &body[i..i + 4] == b"ICMT" {
                    return String::from_utf8_lossy(text)
                        .trim_end_matches('\0')
                        .lines()
                        .filter_map(|l| l.split_once('='))
                        .map(|(k, v)| (k.to_ascii_uppercase(), v.to_owned()))
                        .collect();
                }
                i += 8 + n + (n & 1);
            }
        }
        at += 8 + size + (size & 1);
    }
    Vec::new()
}

/// Reads a WAV file's samples. Formats other than PCM and float, and
/// files without a `fmt ` or `data` chunk, are refused.
pub fn decode(b: &[u8]) -> Result<Decoded> {
    if b.len() < 12 || &b[..4] != b"RIFF" || &b[8..12] != b"WAVE" {
        return Err(format("WAV: not a RIFF WAVE file"));
    }
    let u16_at = |at: usize| u16::from_le_bytes([b[at], b[at + 1]]);
    let u32_at = |at: usize| u32::from_le_bytes([b[at], b[at + 1], b[at + 2], b[at + 3]]);
    // (format tag, channels, rate, bits)
    let mut fmt: Option<(u16, u16, u32, u16)> = None;
    let mut data: Option<&[u8]> = None;
    let mut at = 12;
    while at + 8 <= b.len() {
        let id = &b[at..at + 4];
        let size = u32_at(at + 4) as usize;
        let body = &b[at + 8..(at + 8 + size).min(b.len())];
        match id {
            b"fmt " if body.len() >= 16 => {
                let mut tag = u16_at(at + 8);
                // WAVE_FORMAT_EXTENSIBLE: the real tag opens its sub-format.
                if tag == 0xFFFE && body.len() >= 26 {
                    tag = u16_at(at + 8 + 24);
                }
                fmt = Some((tag, u16_at(at + 10), u32_at(at + 12), u16_at(at + 22)));
            }
            b"data" => data = Some(body),
            _ => {}
        }
        // Chunks are padded to an even size.
        at += 8 + size + (size & 1);
    }
    let (tag, channels, rate, bits) = fmt.ok_or_else(|| format("WAV: no fmt chunk"))?;
    let data = data.ok_or_else(|| format("WAV: no data chunk"))?;
    if channels == 0 || rate == 0 {
        return Err(format("WAV: no channels or no rate"));
    }
    let samples: Vec<f32> = match (tag, bits) {
        (1, 8) => data.iter().map(|&v| (v as f32 - 128.0) / 128.0).collect(),
        (1, 16) => data
            .chunks_exact(2)
            .map(|c| i16::from_le_bytes([c[0], c[1]]) as f32 / 32768.0)
            .collect(),
        (1, 24) => data
            .chunks_exact(3)
            .map(|c| (i32::from_le_bytes([0, c[0], c[1], c[2]]) >> 8) as f32 / 8_388_608.0)
            .collect(),
        (1, 32) => data
            .chunks_exact(4)
            .map(|c| i32::from_le_bytes([c[0], c[1], c[2], c[3]]) as f32 / 2_147_483_648.0)
            .collect(),
        (3, 32) => data
            .chunks_exact(4)
            .map(|c| f32::from_le_bytes([c[0], c[1], c[2], c[3]]))
            .collect(),
        (3, 64) => data
            .chunks_exact(8)
            .map(|c| f64::from_le_bytes(c.try_into().unwrap_or([0; 8])) as f32)
            .collect(),
        _ => return Err(format(format!("WAV: format {tag} with {bits} bits is not supported"))),
    };
    // Whole frames only.
    let whole = samples.len() / channels as usize * channels as usize;
    let mut samples = samples;
    samples.truncate(whole);
    Ok(Decoded {
        rate,
        channels,
        samples: samples.into(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tags_ride_after_the_samples() {
        let clip = Decoded {
            rate: 8000,
            channels: 1,
            samples: vec![0.0, 0.5, -0.5].into(),
        };
        let b = encode_tagged(&clip, &[("title", "声"), ("origin", "x/y")]);
        assert_eq!(decode(&b).unwrap().samples.len(), 3);
        assert_eq!(
            tags(&b),
            [
                ("TITLE".to_owned(), "声".to_owned()),
                ("ORIGIN".to_owned(), "x/y".to_owned())
            ]
        );
        assert!(tags(&encode(&clip)).is_empty());
    }

    #[test]
    fn what_is_written_reads_back() {
        let clip = Decoded {
            rate: 44_100,
            channels: 2,
            samples: vec![0.0, 0.5, -0.5, 0.25].into(),
        };
        let back = decode(&encode(&clip)).unwrap();
        assert_eq!((back.rate, back.channels, back.frames()), (44_100, 2, 2));
        for (a, b) in back.samples.iter().zip(clip.samples.iter()) {
            assert!((a - b).abs() < 1e-4);
        }
        // Through the decoder every sound goes by.
        assert_eq!(crate::decode(&encode(&clip)).unwrap(), back);
    }

    #[test]
    fn float_and_24_bit_files_and_odd_chunks_read() {
        let file = |tag: u16, bits: u16, data: &[u8]| {
            let mut b = Vec::new();
            b.extend_from_slice(b"RIFF");
            b.extend_from_slice(&0u32.to_le_bytes());
            b.extend_from_slice(b"WAVE");
            // A chunk of odd size first, padded.
            b.extend_from_slice(b"LIST");
            b.extend_from_slice(&3u32.to_le_bytes());
            b.extend_from_slice(&[1, 2, 3, 0]);
            b.extend_from_slice(b"fmt ");
            b.extend_from_slice(&16u32.to_le_bytes());
            b.extend_from_slice(&tag.to_le_bytes());
            b.extend_from_slice(&1u16.to_le_bytes());
            b.extend_from_slice(&8000u32.to_le_bytes());
            b.extend_from_slice(&0u32.to_le_bytes());
            b.extend_from_slice(&0u16.to_le_bytes());
            b.extend_from_slice(&bits.to_le_bytes());
            b.extend_from_slice(b"data");
            b.extend_from_slice(&(data.len() as u32).to_le_bytes());
            b.extend_from_slice(data);
            b
        };
        let float = decode(&file(3, 32, &0.75f32.to_le_bytes())).unwrap();
        assert_eq!(&*float.samples, &[0.75]);
        let deep = decode(&file(1, 24, &[0x00, 0x00, 0xC0])).unwrap();
        assert!((deep.samples[0] + 0.5).abs() < 1e-6);
        assert!(decode(&file(2, 4, &[0])).is_err(), "ADPCM is refused");
        assert!(decode(b"RIFF....WAVE").is_err(), "no chunks");
    }

    #[test]
    fn header_and_samples() {
        let clip = Decoded {
            rate: 22_050,
            channels: 1,
            samples: vec![0.0, 1.0, -1.0].into(),
        };
        let b = encode(&clip);
        assert_eq!(b.len(), 44 + 6);
        assert_eq!(&b[..4], b"RIFF");
        assert_eq!(u32::from_le_bytes(b[24..28].try_into().unwrap()), 22_050);
        assert_eq!(&b[44..], &[0, 0, 0xFF, 0x7F, 0, 0x80]);
    }
}
