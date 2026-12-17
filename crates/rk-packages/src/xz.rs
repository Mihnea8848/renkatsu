// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The second form of the package archive, made to be as small as
//! possible to download: every file is its own xz stream (LZMA2 at its
//! highest preset), so that files are packed and unpacked side by side,
//! and an index at the end names them with their SHA-256.
//!
//! ```text
//! [MAGIC][xz stream of each file, in path order][xz stream of the index]
//! [index offset, u64 LE][index length, u64 LE][MAGIC]
//! ```
//!
//! Unity bundles go in with their data stored plain, which xz shrinks
//! several times better than the LZ4 blocks they come in, and are
//! installed with it in LZ4HC blocks of 128 KB, which stay small on disk
//! and load fast. Their objects never change: both forms are checked
//! against the source while packing, and the installed form against the
//! downloaded one while installing.

use crate::hash::{sha256_file, Hasher};
use crate::Task;
use anyhow::{bail, ensure, Context, Result};
use rayon::prelude::*;
use rk_unityfs::write::{same_data, write_lz4hc, write_plain};
use rk_unityfs::Bundle;
use serde::{Deserialize, Serialize};
use std::io::{BufReader, BufWriter, Read, Seek, SeekFrom, Write};
use std::path::{Path, PathBuf};

/// The first and the last eight bytes of an archive of this form.
pub const MAGIC: &[u8; 8] = b"RKPKXZ\x02\0";

/// xz's highest preset: level 9, extreme.
fn preset() -> u32 {
    9 | liblzma::stream::PRESET_EXTREME
}

/// One file of the archive.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Entry {
    pub path: String,
    /// Where its stream starts in the archive.
    pub offset: u64,
    /// The bytes of its stream.
    pub packed: u64,
    /// Its bytes as stored in the archive, unpacked.
    pub size: u64,
    /// SHA-256 of those bytes.
    pub sha256: String,
    /// A Unity bundle stored plain, installed in LZ4HC blocks.
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub bundle: bool,
    /// Its bytes once installed.
    pub installed: u64,
}

#[derive(Serialize, Deserialize)]
struct Index {
    #[serde(rename = "file")]
    files: Vec<Entry>,
}

/// Whether `file` starts as an archive of this form.
pub fn is_xz(file: &Path) -> bool {
    let mut head = [0u8; 8];
    std::fs::File::open(file)
        .and_then(|mut f| f.read_exact(&mut head))
        .is_ok()
        && &head == MAGIC
}

/// What one file of a package is read from.
pub enum Input<'a> {
    File(&'a Path),
    Bytes(&'a [u8]),
}

/// Whether the file at `path` is a Unity bundle to store plain.
fn is_bundle(path: &str, input: &Input) -> bool {
    if !path.ends_with(".unity3d") {
        return false;
    }
    match input {
        Input::File(file) => {
            let mut head = [0u8; 8];
            std::fs::File::open(file)
                .and_then(|mut f| f.read_exact(&mut head))
                .is_ok()
                && Bundle::is_bundle(&head)
        }
        Input::Bytes(bytes) => Bundle::is_bundle(bytes),
    }
}

/// One file packed into a stream of its own in `work`.
struct Packed {
    entry: Entry,
    stream: PathBuf,
}

fn pack_one(n: usize, path: &str, input: &Input, work: &Path) -> Result<Packed> {
    let stream = work.join(format!("{n}.xz"));
    let plain = work.join(format!("{n}.plain"));
    let mut bundle = false;
    let mut installed = None;
    let mut source: Box<dyn Read> = match input {
        Input::File(file) if is_bundle(path, input) => {
            // The bundle with its data stored plain, and as it will be
            // installed: both must hold what the game's file holds.
            let original = Bundle::open(file).with_context(|| format!("reading {}", file.display()))?;
            let mut out = BufWriter::new(std::fs::File::create(&plain)?);
            write_plain(&original, &mut out)?;
            out.flush()?;
            drop(out);
            let stored = Bundle::open(&plain)?;
            ensure!(same_data(&original, &stored)?, "{path} changed when stored plain");
            let lz4 = work.join(format!("{n}.lz4"));
            let mut out = BufWriter::new(std::fs::File::create(&lz4)?);
            installed = Some(write_lz4hc(&stored, &mut out)?);
            out.flush()?;
            drop(out);
            ensure!(
                same_data(&original, &Bundle::open(&lz4)?)?,
                "{path} changed when stored in LZ4HC blocks"
            );
            std::fs::remove_file(&lz4)?;
            bundle = true;
            Box::new(BufReader::new(std::fs::File::open(&plain)?))
        }
        Input::File(file) => Box::new(BufReader::new(
            std::fs::File::open(file).with_context(|| format!("opening {}", file.display()))?,
        )),
        Input::Bytes(bytes) => Box::new(*bytes),
    };
    let encoder = liblzma::stream::Stream::new_easy_encoder(preset(), liblzma::stream::Check::Crc64)?;
    let mut xz = liblzma::write::XzEncoder::new_stream(BufWriter::new(std::fs::File::create(&stream)?), encoder);
    let mut hasher = Hasher::new();
    let mut size = 0u64;
    let mut buf = vec![0u8; 1 << 20];
    loop {
        let read = source.read(&mut buf)?;
        if read == 0 {
            break;
        }
        hasher.update(&buf[..read]);
        xz.write_all(&buf[..read])?;
        size += read as u64;
    }
    xz.finish()?.flush()?;
    drop(source);
    let _ = std::fs::remove_file(&plain);
    Ok(Packed {
        entry: Entry {
            path: path.to_owned(),
            offset: 0,
            packed: std::fs::metadata(&stream)?.len(),
            size,
            sha256: hasher.hex(),
            bundle,
            installed: installed.unwrap_or(size),
        },
        stream,
    })
}

/// Writes `files`, in the order given, as an archive at `out`, packing
/// `jobs` files at once. `done` hears each file finished, with its bytes.
/// Gives the index.
pub fn write(files: &[(String, Input)], out: &Path, jobs: usize, done: &(dyn Fn(u64) + Sync)) -> Result<Vec<Entry>> {
    let work = out.with_extension("packing");
    let _ = std::fs::remove_dir_all(&work);
    std::fs::create_dir_all(&work).with_context(|| format!("creating {}", work.display()))?;
    let pool = rayon::ThreadPoolBuilder::new().num_threads(jobs.max(1)).build()?;
    let packed: Vec<Result<Packed>> = pool.install(|| {
        files
            .par_iter()
            .enumerate()
            .map(|(n, (path, input))| {
                let packed = pack_one(n, path, input, &work).with_context(|| format!("packing {path}"))?;
                done(packed.entry.size);
                Ok(packed)
            })
            .collect()
    });
    let result = (|| -> Result<Vec<Entry>> {
        let mut archive =
            BufWriter::new(std::fs::File::create(out).with_context(|| format!("creating {}", out.display()))?);
        archive.write_all(MAGIC)?;
        let mut at = MAGIC.len() as u64;
        let mut entries = Vec::with_capacity(packed.len());
        for p in packed {
            let mut p = p?;
            let mut stream = std::fs::File::open(&p.stream)?;
            std::io::copy(&mut stream, &mut archive)?;
            p.entry.offset = at;
            at += p.entry.packed;
            let _ = std::fs::remove_file(&p.stream);
            entries.push(p.entry);
        }
        let index = toml::to_string(&Index { files: entries.clone() })?;
        let mut xz = liblzma::write::XzEncoder::new(Vec::new(), 9);
        xz.write_all(index.as_bytes())?;
        let index = xz.finish()?;
        archive.write_all(&index)?;
        archive.write_all(&at.to_le_bytes())?;
        archive.write_all(&(index.len() as u64).to_le_bytes())?;
        archive.write_all(MAGIC)?;
        archive.flush()?;
        Ok(entries)
    })();
    let _ = std::fs::remove_dir_all(&work);
    result
}

/// Reads the index of an archive.
pub fn read_index<R: Read + Seek>(r: &mut R) -> Result<Vec<Entry>> {
    let end = r.seek(SeekFrom::End(0))?;
    ensure!(end >= 32, "the package is cut short");
    let mut tail = [0u8; 24];
    r.seek(SeekFrom::Start(end - 24))?;
    r.read_exact(&mut tail)?;
    ensure!(&tail[16..] == MAGIC, "the package is cut short or damaged");
    let at = u64::from_le_bytes(tail[..8].try_into()?);
    let len = u64::from_le_bytes(tail[8..16].try_into()?);
    ensure!(
        at.checked_add(len) == Some(end - 24),
        "the package's index is out of place"
    );
    r.seek(SeekFrom::Start(at))?;
    let mut text = String::new();
    liblzma::read::XzDecoder::new(r.take(len)).read_to_string(&mut text)?;
    let index: Index = toml::from_str(&text).context("reading the package's index")?;
    for e in &index.files {
        ensure!(
            e.offset.checked_add(e.packed).is_some_and(|stop| stop <= at),
            "{} lies outside the package",
            e.path
        );
    }
    Ok(index.files)
}

/// Unpacks one file into `dir`, a bundle in LZ4HC blocks, and gives the
/// SHA-256 of what was installed.
pub fn unpack_one<R: Read + Seek>(r: &mut R, e: &Entry, dir: &Path, task: &Task) -> Result<String> {
    let target = dir.join(&e.path);
    if let Some(parent) = target.parent() {
        std::fs::create_dir_all(parent).with_context(|| format!("creating {}", parent.display()))?;
    }
    let first = if e.bundle {
        target.with_extension("plain")
    } else {
        target.clone()
    };
    r.seek(SeekFrom::Start(e.offset))?;
    let mut xz = liblzma::read::XzDecoder::new(BufReader::new(r.take(e.packed)));
    let mut out =
        BufWriter::new(std::fs::File::create(&first).with_context(|| format!("creating {}", first.display()))?);
    let mut hasher = Hasher::new();
    let mut size = 0u64;
    let mut buf = vec![0u8; 1 << 20];
    loop {
        let read = xz.read(&mut buf).with_context(|| format!("unpacking {}", e.path))?;
        if read == 0 {
            break;
        }
        hasher.update(&buf[..read]);
        out.write_all(&buf[..read])?;
        size += read as u64;
        task.add(read as u64)?;
    }
    out.flush()?;
    drop(out);
    let sum = hasher.hex();
    if size != e.size || sum != e.sha256 {
        bail!("{} is damaged: its checksum does not match", e.path);
    }
    if !e.bundle {
        return Ok(sum);
    }
    let plain = Bundle::open(&first).with_context(|| format!("reading {}", e.path))?;
    let mut out = BufWriter::new(std::fs::File::create(&target)?);
    write_lz4hc(&plain, &mut out)?;
    out.flush()?;
    drop(out);
    ensure!(
        same_data(&plain, &Bundle::open(&target)?)?,
        "{} changed when stored in LZ4HC blocks",
        e.path
    );
    drop(plain);
    std::fs::remove_file(&first)?;
    Ok(sha256_file(&target, None)?.0)
}

/// Files read one after another as one: the parts of an archive, read in
/// place, without putting them together first.
pub struct Parts {
    files: Vec<(std::fs::File, u64)>,
    len: u64,
    pos: u64,
}

impl Parts {
    pub fn open(paths: &[PathBuf]) -> Result<Parts> {
        let mut files = Vec::with_capacity(paths.len());
        let mut len = 0;
        for p in paths {
            let f = std::fs::File::open(p).with_context(|| format!("opening {}", p.display()))?;
            let size = f.metadata()?.len();
            len += size;
            files.push((f, size));
        }
        Ok(Parts { files, len, pos: 0 })
    }
}

impl Read for Parts {
    fn read(&mut self, buf: &mut [u8]) -> std::io::Result<usize> {
        let mut start = 0;
        for (f, size) in &mut self.files {
            if self.pos < start + *size {
                let at = self.pos - start;
                f.seek(SeekFrom::Start(at))?;
                let n = (buf.len() as u64).min(*size - at) as usize;
                let read = f.read(&mut buf[..n])?;
                self.pos += read as u64;
                return Ok(read);
            }
            start += *size;
        }
        Ok(0)
    }
}

impl Seek for Parts {
    fn seek(&mut self, to: SeekFrom) -> std::io::Result<u64> {
        let pos = match to {
            SeekFrom::Start(n) => n as i128,
            SeekFrom::End(n) => self.len as i128 + n as i128,
            SeekFrom::Current(n) => self.pos as i128 + n as i128,
        };
        if pos < 0 {
            return Err(std::io::Error::new(
                std::io::ErrorKind::InvalidInput,
                "seek before the start",
            ));
        }
        self.pos = pos as u64;
        Ok(self.pos)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn files_go_in_and_come_out_the_same_and_parts_read_as_one() {
        let dir = crate::scratch("xz");
        let big: Vec<u8> = (0..400_000u32).flat_map(|i| (i % 251).to_le_bytes()).collect();
        let on_disk = dir.join("big.bin");
        std::fs::write(&on_disk, &big).unwrap();
        let files = [
            ("a/big.bin".to_owned(), Input::File(&on_disk)),
            ("b/small.txt".to_owned(), Input::Bytes(b"small")),
            // Not a bundle inside, whatever its name: stored as it is.
            ("c/fake.unity3d".to_owned(), Input::Bytes(b"not a bundle")),
        ];
        let out = dir.join("test.rkpkg");
        let entries = write(&files, &out, 2, &|_| {}).unwrap();
        assert!(is_xz(&out));
        assert!(std::fs::metadata(&out).unwrap().len() < big.len() as u64 / 10);
        assert!(entries.iter().all(|e| !e.bundle));

        // Cut in three and read in place.
        let whole = std::fs::read(&out).unwrap();
        let third = whole.len() / 3;
        let mut parts = Vec::new();
        for (n, piece) in [&whole[..third], &whole[third..2 * third], &whole[2 * third..]]
            .iter()
            .enumerate()
        {
            let p = dir.join(format!("test.rkpkg.00{}", n + 1));
            std::fs::write(&p, piece).unwrap();
            parts.push(p);
        }
        let mut r = Parts::open(&parts).unwrap();
        let index = read_index(&mut r).unwrap();
        assert_eq!(index, entries);
        let installed = dir.join("installed");
        for e in &index {
            unpack_one(&mut r, e, &installed, &Task::new()).unwrap();
        }
        assert_eq!(std::fs::read(installed.join("a/big.bin")).unwrap(), big);
        assert_eq!(std::fs::read(installed.join("b/small.txt")).unwrap(), b"small");

        // A damaged byte is told.
        let mut bad = whole.clone();
        bad[MAGIC.len() + 40] ^= 0xff;
        std::fs::write(&out, &bad).unwrap();
        let mut r = std::fs::File::open(&out).unwrap();
        let e = &read_index(&mut r).unwrap()[0];
        assert!(unpack_one(&mut r, e, &dir.join("bad"), &Task::new()).is_err());
        let _ = std::fs::remove_dir_all(&dir);
    }
}
