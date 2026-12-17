// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Writing a bundle again: the same nodes and the same data, in new
//! blocks.
//!
//! Renkatsu's built-in content is packed with its bundles' data stored
//! plain, which the package's own compression shrinks far better than
//! Unity's LZ4 blocks do, and is installed with the data in LZ4HC blocks
//! of 128 KB, which keep it small on disk and are read a block at a time.
//! The objects never change: [`same_data`] checks a written bundle against
//! its source.

use crate::bundle::Bundle;
use crate::{Error, Result};
use rayon::prelude::*;
use std::io::{Seek, SeekFrom, Write};

/// The size of a block of data, as Unity makes them.
pub const BLOCK: usize = 128 * 1024;
/// UnityFS's mark for an LZ4HC block.
const LZ4HC: u16 = 3;
/// LZ4HC's level: 9 is within 3% of the highest, 12, and several times
/// faster.
const LEVEL: i32 = 9;
/// How many blocks are compressed together, one a thread.
const BATCH: usize = 64;

/// The block table and directory, with the header before them, as a
/// bundle of `file_size` bytes whose data lies in `blocks`
/// (uncompressed size, stored size, flags) holds them.
fn header(b: &Bundle, file_size: u64, blocks: &[(u32, u32, u16)]) -> Vec<u8> {
    let mut info = vec![0u8; 16];
    info.extend_from_slice(&(blocks.len() as u32).to_be_bytes());
    for &(size, stored, flags) in blocks {
        info.extend_from_slice(&size.to_be_bytes());
        info.extend_from_slice(&stored.to_be_bytes());
        info.extend_from_slice(&flags.to_be_bytes());
    }
    info.extend_from_slice(&(b.nodes.len() as u32).to_be_bytes());
    for n in &b.nodes {
        info.extend_from_slice(&n.offset.to_be_bytes());
        info.extend_from_slice(&n.size.to_be_bytes());
        info.extend_from_slice(&n.flags.to_be_bytes());
        info.extend_from_slice(n.path.as_bytes());
        info.push(0);
    }
    // The table is kept uncompressed, right after the header; whether it
    // has a directory and pads the data to 16 bytes stays as it was.
    let flags = b.flags & (0x40 | 0x200);
    let mut h = Vec::with_capacity(info.len() + 128);
    h.extend_from_slice(b"UnityFS\0");
    h.extend_from_slice(&b.format.to_be_bytes());
    for text in [&b.player_version, &b.unity_version] {
        h.extend_from_slice(text.as_bytes());
        h.push(0);
    }
    h.extend_from_slice(&file_size.to_be_bytes());
    h.extend_from_slice(&(info.len() as u32).to_be_bytes());
    h.extend_from_slice(&(info.len() as u32).to_be_bytes());
    h.extend_from_slice(&flags.to_be_bytes());
    if b.format >= 7 {
        h.resize(h.len().next_multiple_of(16), 0);
    }
    h.extend_from_slice(&info);
    if flags & 0x200 != 0 {
        h.resize(h.len().next_multiple_of(16), 0);
    }
    h
}

/// The sizes of the blocks `size` bytes of data are cut into.
fn cut(size: u64) -> Vec<u32> {
    let mut out = Vec::with_capacity(size.div_ceil(BLOCK as u64) as usize);
    let mut left = size;
    while left > 0 {
        let n = left.min(BLOCK as u64);
        out.push(n as u32);
        left -= n;
    }
    out
}

/// Writes `b` with its data stored plain, and gives the bytes written.
pub fn write_plain(b: &Bundle, out: &mut dyn Write) -> Result<u64> {
    let size = b.data_size();
    let blocks: Vec<(u32, u32, u16)> = cut(size).into_iter().map(|n| (n, n, 0)).collect();
    let total = header(b, 0, &blocks).len() as u64 + size;
    out.write_all(&header(b, total, &blocks))?;
    b.each_block(&mut |data| Ok(out.write_all(data)?))?;
    Ok(total)
}

/// Writes `b` with its data in LZ4HC blocks of 128 KB, each compressed on
/// a thread of its own, and gives the bytes written. A block LZ4HC does
/// not shrink is stored plain.
pub fn write_lz4hc<W: Write + Seek>(b: &Bundle, out: &mut W) -> Result<u64> {
    let sizes = cut(b.data_size());
    let start = out.stream_position()?;
    // The header has the same length whatever the sizes in it: it is
    // written once to make room and again when they are known.
    let room = vec![(0, 0, 0); sizes.len()];
    out.write_all(&header(b, 0, &room))?;
    let mut table = Vec::with_capacity(sizes.len());
    let mut pending: Vec<u8> = Vec::with_capacity(BLOCK * BATCH);
    let mut flush = |pending: &mut Vec<u8>, out: &mut W, all: bool| -> Result<()> {
        let full = if all {
            pending.len()
        } else {
            pending.len() / BLOCK * BLOCK
        };
        let packed: Vec<std::io::Result<(u32, Vec<u8>, u16)>> = pending[..full]
            .par_chunks(BLOCK)
            .map(|chunk| {
                let small =
                    lz4::block::compress(chunk, Some(lz4::block::CompressionMode::HIGHCOMPRESSION(LEVEL)), false)?;
                Ok(if small.len() < chunk.len() {
                    (chunk.len() as u32, small, LZ4HC)
                } else {
                    (chunk.len() as u32, chunk.to_vec(), 0)
                })
            })
            .collect();
        for block in packed {
            let (size, bytes, flags) = block?;
            out.write_all(&bytes)?;
            table.push((size, bytes.len() as u32, flags));
        }
        pending.drain(..full);
        Ok(())
    };
    b.each_block(&mut |mut data| {
        while !data.is_empty() {
            let take = data.len().min(BLOCK * BATCH - pending.len());
            pending.extend_from_slice(&data[..take]);
            data = &data[take..];
            if pending.len() == BLOCK * BATCH {
                flush(&mut pending, out, false)?;
            }
        }
        Ok(())
    })?;
    flush(&mut pending, out, true)?;
    if table.len() != sizes.len() {
        return Err(Error::Format(
            "the bundle's data did not cut into the blocks counted".into(),
        ));
    }
    let end = out.stream_position()?;
    out.seek(SeekFrom::Start(start))?;
    out.write_all(&header(b, end - start, &table))?;
    out.seek(SeekFrom::Start(end))?;
    Ok(end - start)
}

/// Whether `written` holds what `source` holds: the same nodes and the
/// same data, whatever blocks they are stored in. `written` is read a
/// piece at a time, which suits the blocks this module writes.
pub fn same_data(source: &Bundle, written: &Bundle) -> Result<bool> {
    let nodes = |b: &Bundle| -> Vec<(String, u64, u64, u32)> {
        b.nodes
            .iter()
            .map(|n| (n.path.clone(), n.offset, n.size, n.flags))
            .collect()
    };
    if nodes(source) != nodes(written) || source.data_size() != written.data_size() {
        return Ok(false);
    }
    const PIECE: usize = BLOCK * BATCH;
    let mut at = 0u64;
    let mut same = true;
    source.each_block(&mut |data| {
        for piece in data.chunks(PIECE) {
            if same && written.read_range(at, piece.len() as u64)? != piece {
                same = false;
            }
            at += piece.len() as u64;
        }
        Ok(())
    })?;
    Ok(same)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A small bundle of format `format`, its data in one LZ4 block.
    fn sample(format: u32, flags: u32) -> (Bundle, Vec<u8>) {
        let data: Vec<u8> = (0..300_000u32).flat_map(|i| ((i / 7) as u16).to_le_bytes()).collect();
        let packed = lz4_flex::block::compress(&data);
        let mut info = vec![0u8; 16];
        info.extend_from_slice(&1u32.to_be_bytes());
        info.extend_from_slice(&(data.len() as u32).to_be_bytes());
        info.extend_from_slice(&(packed.len() as u32).to_be_bytes());
        info.extend_from_slice(&3u16.to_be_bytes());
        info.extend_from_slice(&2u32.to_be_bytes());
        for (offset, size, node_flags, path) in [
            (0u64, 1000u64, 4u32, "CAB-0123"),
            (1000, data.len() as u64 - 1000, 0, "CAB-0123.resS"),
        ] {
            info.extend_from_slice(&offset.to_be_bytes());
            info.extend_from_slice(&size.to_be_bytes());
            info.extend_from_slice(&node_flags.to_be_bytes());
            info.extend_from_slice(path.as_bytes());
            info.push(0);
        }
        let mut h = b"UnityFS\0".to_vec();
        h.extend_from_slice(&format.to_be_bytes());
        h.extend_from_slice(b"5.x.x\0");
        h.extend_from_slice(b"2021.3.33f1\0");
        h.extend_from_slice(&0u64.to_be_bytes());
        h.extend_from_slice(&(info.len() as u32).to_be_bytes());
        h.extend_from_slice(&(info.len() as u32).to_be_bytes());
        h.extend_from_slice(&flags.to_be_bytes());
        if format >= 7 {
            h.resize(h.len().next_multiple_of(16), 0);
        }
        h.extend_from_slice(&info);
        if flags & 0x200 != 0 {
            h.resize(h.len().next_multiple_of(16), 0);
        }
        h.extend_from_slice(&packed);
        (Bundle::from_bytes(h).unwrap(), data)
    }

    #[test]
    fn a_bundle_written_again_holds_the_same_data() {
        for (format, flags) in [(6, 0x40), (7, 0x40), (8, 0x240)] {
            let (source, data) = sample(format, flags);
            let mut plain = Vec::new();
            let size = write_plain(&source, &mut plain).unwrap();
            assert_eq!(size, plain.len() as u64);
            let plain = Bundle::from_bytes(plain).unwrap();
            assert_eq!(plain.read_range(0, data.len() as u64).unwrap(), data);
            assert!(same_data(&source, &plain).unwrap());

            let mut packed = std::io::Cursor::new(Vec::new());
            let size = write_lz4hc(&plain, &mut packed).unwrap();
            let packed = packed.into_inner();
            assert_eq!(size, packed.len() as u64);
            assert!(packed.len() < data.len() / 2, "the data is compressed");
            let packed = Bundle::from_bytes(packed).unwrap();
            assert!(same_data(&source, &packed).unwrap());
            assert_eq!(packed.format, format);
            assert_eq!(packed.nodes[1].path, "CAB-0123.resS");
        }
    }

    #[test]
    fn a_different_byte_is_told() {
        let (source, _) = sample(7, 0x40);
        let mut plain = Vec::new();
        write_plain(&source, &mut plain).unwrap();
        let last = plain.len() - 1;
        plain[last] ^= 1;
        assert!(!same_data(&source, &Bundle::from_bytes(plain).unwrap()).unwrap());
    }
}
