// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Vorbis decoding of FSB5 clips. FMOD keeps only the audio packets and
//! names the setup header by its CRC32; the identification header is
//! rebuilt from the bank's values and the setup header is one of the four
//! the game's clips use, kept here. Plain Ogg Vorbis streams, which a few
//! mods put where a bank belongs, are read too.

use crate::{format, Error, Result};
use lewton::audio::{read_audio_packet_generic, PreviousWindowRight};
use lewton::header::{read_header_ident, read_header_setup, IdentHeader, SetupHeader};
use lewton::samples::InterleavedSamples;

/// The Vorbis setup headers Koikatsu's clips are coded with, by CRC32.
/// Copied byte for byte from the game's `CharaStudio.exe` (the same bytes
/// are in `Koikatu.exe`, 22,817,280 bytes each), where FMOD keeps them, at
/// file offsets 18,911,824, 18,925,712, 18,949,552 and 19,007,024. The
/// lengths are those vgmstream's `vorbis_codebooks_fsb.h` gives for these
/// CRCs. Voices use `8d00698d`; effects and music the other three.
const SETUP_HEADERS: [(u32, &[u8]); 4] = [
    (0x8d00_698d, include_bytes!("setup/8d00698d.bin")),
    (0x8c95_7fd1, include_bytes!("setup/8c957fd1.bin")),
    (0xd6e0_bbd4, include_bytes!("setup/d6e0bbd4.bin")),
    (0x6d39_bf3e, include_bytes!("setup/6d39bf3e.bin")),
];

/// The setup header a bank names, when it is one of the four.
pub fn setup_header(crc: u32) -> Option<&'static [u8]> {
    SETUP_HEADERS.iter().find(|(c, _)| *c == crc).map(|(_, b)| *b)
}

/// The identification header FMOD leaves out: the channels and rate of
/// the bank, no bitrates, and the block sizes 256 and 2048 every FSB5
/// Vorbis stream is coded with.
pub fn ident_header(channels: u16, rate: u32) -> Vec<u8> {
    let mut h = b"\x01vorbis".to_vec();
    h.extend_from_slice(&0u32.to_le_bytes());
    h.push(channels as u8);
    h.extend_from_slice(&rate.to_le_bytes());
    h.extend_from_slice(&[0; 12]);
    h.push(0xB8);
    h.push(1);
    h
}

fn vorbis_error(e: impl std::fmt::Debug) -> Error {
    Error::Vorbis(format!("{e:?}"))
}

/// Decodes audio packets in order to interleaved samples between -1 and 1,
/// keeping everything from the first sample and cutting the end at
/// `frames` when given (the last block decodes past the clip's end).
fn decode_packets<'a>(
    ident: &IdentHeader,
    setup: &SetupHeader,
    packets: impl Iterator<Item = &'a [u8]>,
    frames: Option<u64>,
) -> Result<Vec<f32>> {
    let channels = ident.audio_channels as usize;
    let mut out = Vec::with_capacity(frames.map_or(0, |f| f as usize * channels));
    let mut pwr = PreviousWindowRight::new();
    for p in packets {
        let got: InterleavedSamples<f32> =
            read_audio_packet_generic(ident, setup, p, &mut pwr).map_err(vorbis_error)?;
        out.extend_from_slice(&got.samples);
    }
    if let Some(f) = frames {
        out.truncate(f as usize * channels);
    }
    Ok(out)
}

/// Decodes one FSB5 Vorbis subsound's data.
pub fn decode_fsb(data: &[u8], channels: u16, rate: u32, frames: u64, crc: u32) -> Result<Vec<f32>> {
    let setup = setup_header(crc).ok_or(Error::NoSetup(crc))?;
    let ident = read_header_ident(&ident_header(channels, rate)).map_err(vorbis_error)?;
    let setup =
        read_header_setup(setup, ident.audio_channels, (ident.blocksize_0, ident.blocksize_1)).map_err(vorbis_error)?;
    decode_packets(&ident, &setup, crate::fsb5::vorbis_packets(data), Some(frames))
}

/// The packets of an Ogg stream's first logical stream, in order.
pub(crate) fn ogg_packets(b: &[u8]) -> Result<Vec<Vec<u8>>> {
    let mut packets = Vec::new();
    let mut part = Vec::new();
    let mut serial = None;
    let mut at = 0;
    while at + 27 <= b.len() {
        if &b[at..at + 4] != b"OggS" {
            return Err(format("Ogg: page out of step"));
        }
        let this = u32::from_le_bytes(b[at + 14..at + 18].try_into().unwrap());
        let segments = b[at + 26] as usize;
        let lacing = b
            .get(at + 27..at + 27 + segments)
            .ok_or_else(|| format("Ogg: page runs past the end"))?;
        let mut body = at + 27 + segments;
        let keep = *serial.get_or_insert(this) == this;
        for &l in lacing {
            let seg = b
                .get(body..body + l as usize)
                .ok_or_else(|| format("Ogg: page runs past the end"))?;
            body += l as usize;
            if keep {
                part.extend_from_slice(seg);
                if l < 255 {
                    packets.push(std::mem::take(&mut part));
                }
            }
        }
        at = body;
    }
    Ok(packets)
}

/// Decodes a plain Ogg Vorbis stream. Gives the channels, the rate and
/// the samples.
pub fn decode_ogg(b: &[u8]) -> Result<(u16, u32, Vec<f32>)> {
    let (ident, setup, packets, frames) = read_ogg(b)?;
    let samples = decode_packets(&ident, &setup, packets.iter().map(Vec::as_slice), frames)?;
    Ok((ident.audio_channels as u16, ident.audio_sample_rate, samples))
}

/// A plain Ogg Vorbis stream to decode as it plays, and its length in
/// frames when it tells it.
pub(crate) fn open_ogg(b: &[u8]) -> Result<(crate::sound::Ogg, Option<u64>)> {
    let (ident, setup, packets, frames) = read_ogg(b)?;
    Ok((crate::sound::Ogg::new(ident, setup, packets), frames))
}

/// The headers of a stream, its audio packets, and its length.
type Stream = (IdentHeader, SetupHeader, Vec<Vec<u8>>, Option<u64>);

fn read_ogg(b: &[u8]) -> Result<Stream> {
    let mut packets = ogg_packets(b)?;
    if packets.len() < 3 {
        return Err(format("Ogg: fewer than three header packets"));
    }
    let ident = read_header_ident(&packets[0]).map_err(vorbis_error)?;
    let setup = read_header_setup(
        &packets[2],
        ident.audio_channels,
        (ident.blocksize_0, ident.blocksize_1),
    )
    .map_err(vorbis_error)?;
    // The last page's granule position is the stream's length, which cuts
    // the last block where the sound ends.
    let frames = last_granule(b);
    packets.drain(..3);
    Ok((ident, setup, packets, frames))
}

/// The granule position of an Ogg stream's last page, when it has one.
fn last_granule(b: &[u8]) -> Option<u64> {
    let last = b.windows(4).rposition(|w| w == b"OggS")?;
    let granule = u64::from_le_bytes(b.get(last + 6..last + 14)?.try_into().ok()?);
    (granule != u64::MAX && granule > 0).then_some(granule)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// CRC32 as zlib computes it, which is how FMOD names the headers.
    fn crc32(b: &[u8]) -> u32 {
        let mut c = !0u32;
        for &x in b {
            c ^= x as u32;
            for _ in 0..8 {
                c = if c & 1 != 0 { (c >> 1) ^ 0xEDB8_8320 } else { c >> 1 };
            }
        }
        !c
    }

    #[test]
    fn kept_setup_headers_match_their_crc() {
        for (crc, bytes) in SETUP_HEADERS {
            assert_eq!(&bytes[..7], b"\x05vorbis");
            assert_eq!(crc32(bytes), crc, "{crc:#x}");
        }
    }

    #[test]
    fn rebuilt_headers_parse() {
        let ident = read_header_ident(&ident_header(2, 44_100)).unwrap();
        assert_eq!((ident.audio_channels, ident.audio_sample_rate), (2, 44_100));
        assert_eq!((ident.blocksize_0, ident.blocksize_1), (8, 11));
        // Each setup header is coded for the channels of its clips.
        for (crc, bytes) in SETUP_HEADERS {
            let fits: Vec<u8> = [1, 2]
                .into_iter()
                .filter(|&ch| read_header_setup(bytes, ch, (8, 11)).is_ok())
                .collect();
            eprintln!("{crc:#010x}: {fits:?} channels");
            assert!(!fits.is_empty(), "{crc:#x}");
        }
    }

    #[test]
    fn unknown_setup_is_refused() {
        assert!(matches!(decode_fsb(&[], 1, 22_050, 0, 1), Err(Error::NoSetup(1))));
    }

    #[test]
    fn ogg_pages_give_packets() {
        // Two pages: a 300-byte packet over two segments, then a short one.
        let page = |lacing: &[u8], body: &[u8]| {
            let mut p = b"OggS".to_vec();
            p.extend_from_slice(&[0; 10]);
            p.extend_from_slice(&7u32.to_le_bytes());
            p.extend_from_slice(&[0; 8]);
            p.push(lacing.len() as u8);
            p.extend_from_slice(lacing);
            p.extend_from_slice(body);
            p
        };
        let mut b = page(&[255, 45], &[1; 300]);
        b.extend(page(&[3], &[2; 3]));
        let got = ogg_packets(&b).unwrap();
        assert_eq!(got.len(), 2);
        assert_eq!((got[0].len(), got[1].len()), (300, 3));
    }
}
