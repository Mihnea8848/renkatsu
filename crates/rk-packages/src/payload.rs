// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the installer carries: a zip of the files to install, appended to
//! the installer program by the release workflow, followed by its length
//! and a mark, so that one file is the whole download.
//!
//! ```text
//! [installer program][zip][zip length, u64 little endian][MARK]
//! ```

use anyhow::{bail, Context, Result};
use std::io::{Cursor, Read, Seek, SeekFrom};
use std::path::{Path, PathBuf};

/// The last eight bytes of an installer that carries files.
pub const MARK: &[u8; 8] = b"RKPAYLD1";

/// The zip at the end of `bytes`, when there is one.
pub fn find(bytes: &[u8]) -> Option<&[u8]> {
    let n = bytes.len();
    if n < 16 || &bytes[n - 8..] != MARK {
        return None;
    }
    let len = u64::from_le_bytes(bytes[n - 16..n - 8].try_into().ok()?) as usize;
    let end = n - 16;
    let start = end.checked_sub(len)?;
    Some(&bytes[start..end])
}

/// Appends a zip to an installer program, as the release workflow does.
pub fn append(program: &[u8], zip: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(program.len() + zip.len() + 16);
    out.extend_from_slice(program);
    out.extend_from_slice(zip);
    out.extend_from_slice(&(zip.len() as u64).to_le_bytes());
    out.extend_from_slice(MARK);
    out
}

/// One file of the payload.
pub struct File {
    /// Its path inside the payload, with forward slashes.
    pub path: String,
    pub bytes: Vec<u8>,
    pub executable: bool,
}

/// Reads every file of a payload zip.
pub fn files(zip: &[u8]) -> Result<Vec<File>> {
    let mut archive = zip::ZipArchive::new(Cursor::new(zip)).context("reading the installer's files")?;
    let mut out = Vec::new();
    for i in 0..archive.len() {
        let mut entry = archive.by_index(i)?;
        if entry.is_dir() {
            continue;
        }
        let Some(path) = entry.enclosed_name() else {
            bail!("the installer holds a file with an unsafe name: {:?}", entry.name_raw());
        };
        let path = path.to_string_lossy().replace('\\', "/");
        let executable = entry.unix_mode().is_some_and(|m| m & 0o111 != 0);
        let mut bytes = Vec::with_capacity(entry.size() as usize);
        entry.read_to_end(&mut bytes)?;
        out.push(File {
            path,
            bytes,
            executable,
        });
    }
    Ok(out)
}

/// A stretch of a file read as if it were the whole: the zip at the end
/// of an installer.
pub struct Window<R> {
    inner: R,
    start: u64,
    len: u64,
    pos: u64,
}

impl<R: Read + Seek> Read for Window<R> {
    fn read(&mut self, buf: &mut [u8]) -> std::io::Result<usize> {
        let left = self.len.saturating_sub(self.pos);
        let n = (buf.len() as u64).min(left) as usize;
        if n == 0 {
            return Ok(0);
        }
        self.inner.seek(SeekFrom::Start(self.start + self.pos))?;
        let read = self.inner.read(&mut buf[..n])?;
        self.pos += read as u64;
        Ok(read)
    }
}

impl<R: Read + Seek> Seek for Window<R> {
    fn seek(&mut self, to: SeekFrom) -> std::io::Result<u64> {
        let pos = match to {
            SeekFrom::Start(n) => n as i128,
            SeekFrom::End(n) => self.len as i128 + n as i128,
            SeekFrom::Current(n) => self.pos as i128 + n as i128,
        };
        if pos < 0 {
            return Err(std::io::Error::new(
                std::io::ErrorKind::InvalidInput,
                "seek before the start of the payload",
            ));
        }
        self.pos = pos as u64;
        Ok(self.pos)
    }
}

/// The payload zip at the end of the installer `program`, read from the
/// file as it is needed: an installer carrying Renkatsu's built-in
/// content is too big to read whole.
pub fn open(program: &Path) -> Result<zip::ZipArchive<Window<std::io::BufReader<std::fs::File>>>> {
    let mut file = std::fs::File::open(program).with_context(|| format!("reading {}", program.display()))?;
    let size = file.seek(SeekFrom::End(0))?;
    let mut tail = [0u8; 16];
    if size >= 16 {
        file.seek(SeekFrom::Start(size - 16))?;
        file.read_exact(&mut tail)?;
    }
    if size < 16 || &tail[8..] != MARK {
        bail!("this installer carries no Renkatsu files; download it again from the releases page");
    }
    let len = u64::from_le_bytes(tail[..8].try_into().unwrap_or_default());
    let start = (size - 16)
        .checked_sub(len)
        .context("the installer's files are cut short; download it again")?;
    let window = Window {
        inner: std::io::BufReader::new(file),
        start,
        len,
        pos: 0,
    };
    zip::ZipArchive::new(window).context("reading the installer's files")
}

/// The payload of the running installer (see [`open`]).
pub fn own() -> Result<zip::ZipArchive<Window<std::io::BufReader<std::fs::File>>>> {
    let exe: PathBuf = std::env::current_exe().context("finding the installer program")?;
    open(&exe)
}

/// Writes every file of a payload below `dir`, one at a time, and gives
/// how many there were.
pub fn extract<R: Read + Seek>(archive: &mut zip::ZipArchive<R>, dir: &Path) -> Result<usize> {
    let mut count = 0;
    for i in 0..archive.len() {
        let mut entry = archive.by_index(i)?;
        if entry.is_dir() {
            continue;
        }
        let Some(path) = entry.enclosed_name() else {
            bail!("the installer holds a file with an unsafe name: {:?}", entry.name_raw());
        };
        let path = path.to_string_lossy().replace('\\', "/");
        let executable = entry.unix_mode().is_some_and(|m| m & 0o111 != 0);
        write_from(dir, &path, &mut entry, executable)?;
        count += 1;
    }
    Ok(count)
}

/// Checks that a payload zip reads and names only safe paths, without
/// unpacking it.
pub fn check(zip: &[u8]) -> Result<usize> {
    let mut archive = zip::ZipArchive::new(Cursor::new(zip)).context("reading the installer's files")?;
    for i in 0..archive.len() {
        let entry = archive.by_index_raw(i)?;
        if entry.enclosed_name().is_none() {
            bail!("the installer holds a file with an unsafe name: {:?}", entry.name_raw());
        }
    }
    Ok(archive.len())
}

/// Writes a payload file below `dir`.
pub fn write(dir: &Path, file: &File) -> Result<PathBuf> {
    write_from(dir, &file.path, &mut file.bytes.as_slice(), file.executable)
}

/// Writes what `from` reads as the payload file `path` below `dir`.
fn write_from(dir: &Path, path: &str, from: &mut dyn Read, executable: bool) -> Result<PathBuf> {
    let target = dir.join(path);
    if let Some(parent) = target.parent() {
        std::fs::create_dir_all(parent).with_context(|| format!("creating {}", parent.display()))?;
    }
    // A running program cannot be overwritten in place, but it can be
    // replaced: write beside it and rename.
    let temporary = target.with_extension("new");
    let mut out = std::fs::File::create(&temporary).with_context(|| format!("writing {}", target.display()))?;
    std::io::copy(from, &mut out).with_context(|| format!("writing {}", target.display()))?;
    drop(out);
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        let mode = if executable { 0o755 } else { 0o644 };
        std::fs::set_permissions(&temporary, std::fs::Permissions::from_mode(mode))?;
    }
    #[cfg(not(unix))]
    let _ = executable;
    // Windows will not rename over a running program, but lets it be
    // moved aside first; the old copy goes at the next update.
    #[cfg(windows)]
    if target.exists() {
        let old = target.with_extension("old");
        let _ = std::fs::remove_file(&old);
        let _ = std::fs::rename(&target, &old);
    }
    std::fs::rename(&temporary, &target).with_context(|| format!("writing {}", target.display()))?;
    Ok(target)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Write;

    fn zip_of(files: &[(&str, &[u8], u32)]) -> Vec<u8> {
        let mut out = Cursor::new(Vec::new());
        {
            let mut zip = zip::ZipWriter::new(&mut out);
            for (name, bytes, mode) in files {
                let options = zip::write::SimpleFileOptions::default().unix_permissions(*mode);
                zip.start_file(*name, options).unwrap();
                zip.write_all(bytes).unwrap();
            }
            zip.finish().unwrap();
        }
        out.into_inner()
    }

    // The installer is for Linux: file modes and desktop paths are Unix ones.
    #[cfg(unix)]
    #[test]
    fn a_payload_is_found_after_the_program_and_read_back() {
        let zip = zip_of(&[("renkatsu", b"app", 0o755), ("LICENSES/OFL-1.1.txt", b"ofl", 0o644)]);
        let installer = append(b"program bytes", &zip);
        assert_eq!(find(&installer), Some(&zip[..]));
        let files = files(find(&installer).unwrap()).unwrap();
        assert_eq!(files.len(), 2);
        assert_eq!((files[0].path.as_str(), files[0].executable), ("renkatsu", true));
        assert_eq!(
            (files[1].path.as_str(), files[1].executable),
            ("LICENSES/OFL-1.1.txt", false)
        );
        assert_eq!(files[1].bytes, b"ofl");
        // A program without a payload, or a short or damaged end, has none.
        assert_eq!(find(b"program bytes"), None);
        assert_eq!(find(b"RKPAYLD1"), None);
        let mut broken = installer.clone();
        let n = broken.len();
        broken[n - 16..n - 8].copy_from_slice(&u64::MAX.to_le_bytes());
        assert_eq!(find(&broken), None);
    }

    #[cfg(unix)]
    #[test]
    fn an_installer_file_is_unpacked_without_reading_it_whole() {
        let dir = std::env::temp_dir().join(format!("rk-installer-stream-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let zip = zip_of(&[
            ("renkatsu", b"app", 0o755),
            ("content/koikatsu/abdata/chara/a.unity3d", b"bundle", 0o644),
        ]);
        let installer = dir.join("installer");
        std::fs::write(&installer, append(b"program bytes", &zip)).unwrap();
        assert_eq!(check(&zip).unwrap(), 2);
        let out = dir.join("app");
        assert_eq!(extract(&mut open(&installer).unwrap(), &out).unwrap(), 2);
        assert_eq!(
            std::fs::read(out.join("content/koikatsu/abdata/chara/a.unity3d")).unwrap(),
            b"bundle"
        );
        use std::os::unix::fs::PermissionsExt;
        assert_eq!(
            std::fs::metadata(out.join("renkatsu")).unwrap().permissions().mode() & 0o777,
            0o755
        );
        // A program without a payload has none.
        std::fs::write(&installer, b"program bytes").unwrap();
        assert!(open(&installer).is_err());
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn written_files_replace_the_old_ones() {
        let dir = std::env::temp_dir().join(format!("rk-installer-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let file = |bytes: &[u8]| File {
            path: "bin/renkatsu".to_owned(),
            bytes: bytes.to_vec(),
            executable: true,
        };
        let target = write(&dir, &file(b"one")).unwrap();
        write(&dir, &file(b"two")).unwrap();
        assert_eq!(std::fs::read(&target).unwrap(), b"two");
        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            assert_eq!(std::fs::metadata(&target).unwrap().permissions().mode() & 0o777, 0o755);
        }
        let _ = std::fs::remove_dir_all(&dir);
    }
}
