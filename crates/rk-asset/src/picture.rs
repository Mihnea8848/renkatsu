// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Named chunks inside a PNG picture, so that a file can be looked at
//! anywhere and still carry what it is a picture of.
//!
//! Each is a PNG chunk of type `rkCh`, which programs that do not know it
//! skip and keep: the length of the name (u8), the name, the packing (u8),
//! the unpacked length (u32) and the data. They stand before `IEND`.

use crate::{pack, Pack, Packing};
use anyhow::{ensure, Context, Result};
use std::collections::BTreeMap;

const SIGNATURE: [u8; 8] = *b"\x89PNG\r\n\x1a\n";
const CHUNK: [u8; 4] = *b"rkCh";
/// Most a chunk may unpack to.
const LIMIT: usize = 256 << 20;

/// The chunks of a PNG file: type, data and where each starts.
fn parts(png: &[u8]) -> impl Iterator<Item = ([u8; 4], &[u8], usize)> {
    let mut at = SIGNATURE.len();
    let whole = png.starts_with(&SIGNATURE);
    std::iter::from_fn(move || {
        let start = at;
        let head = png.get(at..at + 8).filter(|_| whole)?;
        let len = u32::from_be_bytes(head[..4].try_into().ok()?) as usize;
        let data = png.get(at + 8..(at + 8).checked_add(len)?)?;
        at += 12 + len;
        Some((head[4..].try_into().ok()?, data, start))
    })
}

/// `png` with `chunks` in it, in the place of those it had.
pub fn write(png: &[u8], chunks: &[(&str, &[u8])]) -> Result<Vec<u8>> {
    let mut out = SIGNATURE.to_vec();
    let mut put = |kind: [u8; 4], data: &[u8]| -> Result<()> {
        let mut crc = crc32fast::Hasher::new();
        crc.update(&kind);
        crc.update(data);
        out.extend(u32::try_from(data.len())?.to_be_bytes());
        out.extend(kind);
        out.extend(data);
        out.extend(crc.finalize().to_be_bytes());
        Ok(())
    };
    let mut ended = false;
    for (kind, data, _) in parts(png) {
        if kind == *b"IEND" {
            for (name, data) in chunks {
                let packed = pack(name, data, Pack::Auto)?;
                let mut body = vec![u8::try_from(name.len())?];
                body.extend(name.as_bytes());
                body.push(packed.packing.code());
                body.extend(u32::try_from(data.len())?.to_le_bytes());
                body.extend(&packed.data);
                put(CHUNK, &body)?;
            }
            put(kind, data)?;
            ended = true;
            break;
        }
        if kind != CHUNK {
            put(kind, data)?;
        }
    }
    ensure!(ended, "the picture is no whole PNG file");
    Ok(out)
}

/// Whether a file is a picture with chunks in it.
pub fn has_chunks(file: &[u8]) -> bool {
    parts(file).any(|(kind, ..)| kind == CHUNK)
}

/// The chunks in a picture, by name.
pub fn read(file: &[u8]) -> Result<BTreeMap<String, Vec<u8>>> {
    let own = parts(file).filter(|(kind, ..)| *kind == CHUNK);
    own.map(|(_, body, _)| chunk(body)).collect()
}

fn chunk(body: &[u8]) -> Result<(String, Vec<u8>)> {
    let short = || "a chunk of the file is cut short";
    let (&len, rest) = body.split_first().with_context(short)?;
    let (name, rest) = rest.split_at_checked(usize::from(len)).with_context(short)?;
    let name = String::from_utf8(name.to_vec())?;
    let (&packing, rest) = rest.split_first().with_context(short)?;
    let (size, data) = rest.split_first_chunk::<4>().with_context(short)?;
    let size = u32::from_le_bytes(*size) as usize;
    ensure!(size <= LIMIT, "{name} would unpack to {size} bytes");
    let data = match Packing::of(packing)? {
        Packing::Raw => data.to_vec(),
        Packing::Zstd => zstd::bulk::decompress(data, size).with_context(|| format!("unpacking {name}"))?,
    };
    ensure!(data.len() == size, "{name} is not as long as it says");
    Ok((name, data))
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The smallest picture: one grey pixel.
    fn pixel() -> Vec<u8> {
        let mut png = SIGNATURE.to_vec();
        for (kind, data) in [
            (b"IHDR", &[0, 0, 0, 1, 0, 0, 0, 1, 8, 0, 0, 0, 0][..]),
            (b"IDAT", &[0x78, 1, 1, 2, 0, 0xfd, 0xff, 0, 0, 0, 2, 0, 1][..]),
            (b"IEND", &[][..]),
        ] {
            png.extend((data.len() as u32).to_be_bytes());
            png.extend(kind);
            png.extend(data);
            png.extend([0; 4]);
        }
        png
    }

    #[test]
    fn chunks_come_back_as_they_went_in() {
        let long = vec![7; 5000];
        let file = write(&pixel(), &[("character", b"name"), ("card", &long)]).unwrap();
        assert!(has_chunks(&file) && file.len() < 1000);
        let chunks = read(&file).unwrap();
        assert_eq!(chunks["character"], b"name");
        assert_eq!(chunks["card"], long);
        // Writing again puts new ones in their place.
        let again = read(&write(&file, &[("card", b"other")]).unwrap()).unwrap();
        assert_eq!(again.len(), 1);
        assert_eq!(again["card"], b"other");
    }

    #[test]
    fn broken_files_are_errors_and_other_pictures_have_none() {
        assert!(!has_chunks(&pixel()) && read(&pixel()).unwrap().is_empty());
        assert!(!has_chunks(b"no picture") && write(b"no picture", &[]).is_err());
        let file = write(&pixel(), &[("card", &[7; 5000])]).unwrap();
        let at = parts(&file).find(|(kind, ..)| *kind == CHUNK).unwrap().2;
        assert!(write(&file[..at + 20], &[]).is_err());
        // A length that is not the data's.
        let mut wrong = file.clone();
        wrong[at + 8 + 1 + 4 + 1] ^= 1;
        assert!(read(&wrong).is_err());
    }
}
