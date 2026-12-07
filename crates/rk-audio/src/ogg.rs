// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Ogg Vorbis files made from FSB5 Vorbis clips without coding them
//! again: the bank's audio packets go into Ogg pages as they are, after
//! the three headers FMOD leaves out or keeps by CRC (`vorbis`). The
//! comment header carries tags, which travel with the file when it is
//! renamed or moved. Each page's granule position is the sample count at
//! its last packet's end, as a player seeks by it; the last page's is the
//! clip's length, which cuts the last block where the bank ends.

use crate::fsb5::{vorbis_packets, Bank, Mode};
use crate::vorbis::{ident_header, setup_header};
use crate::{format, Error, Result};
use lewton::audio::get_decoded_sample_count;
use lewton::header::{read_header_ident, read_header_setup};

/// The vendor the comment header names.
const VENDOR: &str = "Renkatsu";

/// The stream's serial number; a file holds one stream.
const SERIAL: u32 = 0x524B_5643;

/// A page is closed once its body passes this many bytes.
const PAGE_BODY: usize = 4096;

/// The CRC Ogg pages carry: polynomial 0x04C11DB7, no reflection, from 0.
fn crc32(b: &[u8]) -> u32 {
    b.iter().fold(0u32, |mut crc, &byte| {
        crc ^= u32::from(byte) << 24;
        for _ in 0..8 {
            crc = if crc & 0x8000_0000 != 0 {
                (crc << 1) ^ 0x04C1_1DB7
            } else {
                crc << 1
            };
        }
        crc
    })
}

/// Lays packets out in pages.
struct Pager {
    out: Vec<u8>,
    sequence: u32,
    segments: Vec<u8>,
    body: Vec<u8>,
    /// The granule of the last packet that ended on the page.
    granule: Option<u64>,
    /// The page starts inside a packet.
    continued: bool,
    /// No page was written yet.
    first: bool,
}

impl Pager {
    fn new() -> Pager {
        Pager {
            out: Vec::new(),
            sequence: 0,
            segments: Vec::new(),
            body: Vec::new(),
            granule: None,
            continued: false,
            first: true,
        }
    }

    /// Writes the page gathered so far.
    fn flush(&mut self, last: bool, next_continues: bool) {
        if self.segments.is_empty() && !last {
            return;
        }
        let mut flags = 0u8;
        if self.continued {
            flags |= 1;
        }
        if self.first {
            flags |= 2;
        }
        if last {
            flags |= 4;
        }
        let start = self.out.len();
        self.out.extend_from_slice(b"OggS");
        self.out.push(0);
        self.out.push(flags);
        self.out
            .extend_from_slice(&self.granule.map_or(u64::MAX, |g| g).to_le_bytes());
        self.out.extend_from_slice(&SERIAL.to_le_bytes());
        self.out.extend_from_slice(&self.sequence.to_le_bytes());
        self.out.extend_from_slice(&[0; 4]);
        self.out.push(self.segments.len() as u8);
        self.out.extend_from_slice(&self.segments);
        self.out.extend_from_slice(&self.body);
        let crc = crc32(&self.out[start..]);
        self.out[start + 22..start + 26].copy_from_slice(&crc.to_le_bytes());
        self.sequence += 1;
        self.segments.clear();
        self.body.clear();
        self.granule = None;
        self.continued = next_continues;
        self.first = false;
    }

    /// Adds a packet that ends at `granule`.
    fn push(&mut self, packet: &[u8], granule: u64) {
        let mut rest = packet;
        loop {
            if self.segments.len() == 255 {
                self.flush(false, true);
            }
            let take = rest.len().min(255);
            self.segments.push(take as u8);
            self.body.extend_from_slice(&rest[..take]);
            rest = &rest[take..];
            if take < 255 {
                break;
            }
        }
        self.granule = Some(granule);
    }
}

/// A Vorbis comment header holding `tags` as `KEY=value`.
fn comment_header(tags: &[(&str, &str)]) -> Vec<u8> {
    let mut h = b"\x03vorbis".to_vec();
    h.extend_from_slice(&(VENDOR.len() as u32).to_le_bytes());
    h.extend_from_slice(VENDOR.as_bytes());
    h.extend_from_slice(&(tags.len() as u32).to_le_bytes());
    for (key, value) in tags {
        let field = format!("{}={value}", key.to_ascii_uppercase());
        h.extend_from_slice(&(field.len() as u32).to_le_bytes());
        h.extend_from_slice(field.as_bytes());
    }
    h.push(1);
    h
}

/// An Ogg Vorbis file of an FSB5 bank's first sound, with `tags` in its
/// comment header. Banks of other modes are refused.
pub fn from_fsb(bank_bytes: &[u8], tags: &[(&str, &str)]) -> Result<Vec<u8>> {
    let bank = Bank::parse(bank_bytes)?;
    if bank.mode != Mode::Vorbis {
        return Err(Error::Unsupported(bank.mode.number(), bank.mode.name()));
    }
    let s = bank.subsounds.first().ok_or_else(|| format("FSB5: no subsound"))?;
    let crc = s
        .vorbis_crc
        .ok_or_else(|| format("FSB5: Vorbis data without its setup CRC"))?;
    let setup_bytes = setup_header(crc).ok_or(Error::NoSetup(crc))?;
    let ident_bytes = ident_header(s.channels, s.rate);
    let vorbis = |e: lewton::header::HeaderReadError| Error::Vorbis(format!("{e:?}"));
    let ident = read_header_ident(&ident_bytes).map_err(vorbis)?;
    let setup = read_header_setup(
        setup_bytes,
        ident.audio_channels,
        (ident.blocksize_0, ident.blocksize_1),
    )
    .map_err(vorbis)?;
    let mut pager = Pager::new();
    pager.push(&ident_bytes, 0);
    pager.flush(false, false);
    pager.push(&comment_header(tags), 0);
    pager.push(setup_bytes, 0);
    pager.flush(false, false);
    let packets: Vec<&[u8]> = vorbis_packets(&bank_bytes[s.data.clone()]).collect();
    let mut granule = 0u64;
    for (i, packet) in packets.iter().enumerate() {
        // The first packet gives no samples; each after it gives the
        // overlap of its window with the one before.
        if i > 0 {
            let n = get_decoded_sample_count(&ident, &setup, packet).map_err(|e| Error::Vorbis(format!("{e:?}")))?;
            granule += n as u64;
        }
        let last = i + 1 == packets.len();
        let at = if last && s.frames > 0 {
            granule.min(s.frames)
        } else {
            granule
        };
        pager.push(packet, at);
        if last {
            pager.flush(true, false);
        } else if pager.body.len() >= PAGE_BODY {
            pager.flush(false, false);
        }
    }
    if packets.is_empty() {
        pager.flush(true, false);
    }
    Ok(pager.out)
}

/// The tags of an Ogg Vorbis file's comment header, keys upper case.
pub fn tags(b: &[u8]) -> Vec<(String, String)> {
    let Ok(packets) = crate::vorbis::ogg_packets(b) else {
        return Vec::new();
    };
    let Some(h) = packets.get(1).filter(|h| h.starts_with(b"\x03vorbis")) else {
        return Vec::new();
    };
    let u32_at =
        |at: usize| -> Option<usize> { Some(u32::from_le_bytes(h.get(at..at + 4)?.try_into().ok()?) as usize) };
    let mut out = Vec::new();
    let Some(vendor) = u32_at(7) else { return out };
    let mut at = 11 + vendor;
    let Some(count) = u32_at(at) else { return out };
    at += 4;
    for _ in 0..count {
        let Some(len) = u32_at(at) else { break };
        let Some(field) = h.get(at + 4..at + 4 + len) else {
            break;
        };
        at += 4 + len;
        if let Some((key, value)) = std::str::from_utf8(field).ok().and_then(|f| f.split_once('=')) {
            out.push((key.to_ascii_uppercase(), value.to_owned()));
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_page_crc_is_oggs() {
        // A known vector of the Ogg CRC (non-reflected 0x04C11DB7 from 0).
        assert_eq!(crc32(b"123456789"), 0x89A1_897F);
    }

    #[test]
    fn long_packets_span_pages_and_tags_read_back() {
        let mut pager = Pager::new();
        pager.push(&[1; 30], 0);
        pager.flush(false, false);
        let tags = [("title", "こんにちは"), ("renkatsu_origin", "a/b")];
        pager.push(&comment_header(&tags), 0);
        // A packet longer than one page's 255 segments holds.
        pager.push(&vec![7u8; 255 * 300], 0);
        pager.flush(true, false);
        let packets = crate::vorbis::ogg_packets(&pager.out).unwrap();
        assert_eq!(packets.len(), 3);
        assert_eq!(packets[2].len(), 255 * 300);
        assert_eq!(
            super::tags(&pager.out),
            [
                ("TITLE".to_owned(), "こんにちは".to_owned()),
                ("RENKATSU_ORIGIN".to_owned(), "a/b".to_owned())
            ]
        );
    }
}
