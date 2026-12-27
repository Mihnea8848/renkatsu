// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A project as one file: a zip of its folder.

use crate::jobs::Progress;
use crate::project::{self, Project, ProjectFile};
use anyhow::{Context, Result};
use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::time::{Duration, SystemTime, UNIX_EPOCH};
use zip::write::SimpleFileOptions;
use zip::{CompressionMethod, DateTime, ZipArchive, ZipWriter};

pub const EXTENSION: &str = "rkprojz";

/// What is packed already and only gets slower to read when packed again.
const PACKED: [&str; 9] = ["png", "jpg", "jpeg", "webp", "ogg", "mp3", "flac", "zip", "zipmod"];

fn extension(path: &Path) -> String {
    path.extension().unwrap_or_default().to_string_lossy().to_lowercase()
}

pub fn is_archive(path: &Path) -> bool {
    [EXTENSION, "zip"].contains(&extension(path).as_str())
}

/// Writes the project in `root` to `out`, all but its trash.
pub fn write(root: &Path, out: &Path, progress: &Progress) -> Result<()> {
    let part = out.with_extension(format!("{EXTENSION}.part"));
    let done = pack(root, out, &part, progress)
        .and_then(|()| std::fs::rename(&part, out).with_context(|| format!("writing {}", out.display())));
    if done.is_err() {
        let _ = std::fs::remove_file(&part);
    }
    done
}

fn pack(root: &Path, out: &Path, part: &Path, progress: &Progress) -> Result<()> {
    let mut files = Vec::new();
    project::files_below(root, &mut files);
    let trash = root.join(crate::content::TRASH);
    files.retain(|f| !f.starts_with(&trash) && f != out && f != part);
    files.sort();
    let mut total = 0;
    for file in &files {
        total += std::fs::metadata(file)
            .with_context(|| format!("reading {}", file.display()))?
            .len();
    }
    let to = std::fs::File::create(part).with_context(|| format!("writing {}", part.display()))?;
    let mut zip = ZipWriter::new(std::io::BufWriter::new(to));
    let mut done = 0;
    for file in &files {
        let name = project::relative_to(root, file).context("a file outside the project")?;
        progress.step(&name);
        let mut from = std::fs::File::open(file).with_context(|| format!("reading {}", file.display()))?;
        let method = match PACKED.contains(&extension(file).as_str()) {
            true => CompressionMethod::Stored,
            false => CompressionMethod::Deflated,
        };
        let changed = from.metadata()?.modified().ok().and_then(zip_time);
        let options = SimpleFileOptions::default()
            .compression_method(method)
            .last_modified_time(changed.unwrap_or_default())
            .large_file(true);
        zip.start_file(name, options)?;
        copy(&mut from, &mut zip, &mut done, total, progress)?;
    }
    zip.finish()?.flush()?;
    Ok(())
}

/// Unpacks a project into a free folder below `home` and returns that
/// folder. Its files may lie in a folder of their own in the archive.
pub fn read(file: &Path, home: &Path, progress: &Progress) -> Result<PathBuf> {
    let from = std::fs::File::open(file).with_context(|| format!("reading {}", file.display()))?;
    let mut zip = ZipArchive::new(std::io::BufReader::new(from)).context("the file is damaged or is no project")?;
    let mut files = Vec::new();
    for i in 0..zip.len() {
        let entry = zip.by_index(i)?;
        if !entry.is_dir() {
            let name = entry
                .enclosed_name()
                .context("the file holds a path outside the project")?;
            files.push((i, name, entry.size()));
        }
    }
    let (at, top) = files
        .iter()
        .filter(|(_, name, _)| extension(name) == project::EXTENSION)
        .min_by_key(|(_, name, _)| name.components().count())
        .map(|(i, name, _)| (*i, name.parent().unwrap_or(Path::new("")).to_owned()))
        .context("the file holds no project")?;
    let mut text = String::new();
    zip.by_index(at)?.read_to_string(&mut text)?;
    let mut settings = ProjectFile::read(&text)?;

    std::fs::create_dir_all(home).with_context(|| format!("creating {}", home.display()))?;
    let staging = project::free_folder(home, ".importing");
    let unpacked = (|| -> Result<PathBuf> {
        let total = files.iter().map(|(_, _, size)| size).sum();
        let mut done = 0;
        for (i, name, _) in &files {
            let Ok(name) = name.strip_prefix(&top) else { continue };
            progress.step(&name.to_string_lossy());
            let target = staging.join(name);
            std::fs::create_dir_all(target.parent().unwrap_or(&staging))?;
            let mut to = std::fs::File::create(&target).with_context(|| format!("writing {}", target.display()))?;
            let mut entry = zip.by_index(*i)?;
            copy(&mut entry, &mut to, &mut done, total, progress)?;
            if let Some(changed) = entry.last_modified() {
                to.set_modified(file_time(changed))?;
            }
        }
        let root = project::free_folder(home, &project::file_name(&settings.name));
        let folder = root.file_name().unwrap_or_default().to_string_lossy();
        if folder != project::file_name(&settings.name) {
            settings.name = folder.into_owned();
        }
        Project {
            root: staging.clone(),
            file: settings,
        }
        .save()?;
        std::fs::rename(&staging, &root).with_context(|| format!("creating {}", root.display()))?;
        Ok(root)
    })();
    if unpacked.is_err() {
        let _ = std::fs::remove_dir_all(&staging);
    }
    unpacked
}

fn copy(from: &mut impl Read, to: &mut impl Write, done: &mut u64, total: u64, progress: &Progress) -> Result<()> {
    let mut buffer = vec![0; 1 << 18];
    loop {
        let n = from.read(&mut buffer)?;
        if n == 0 {
            return Ok(());
        }
        to.write_all(&buffer[..n])?;
        *done += n as u64;
        progress.set_bytes(*done, total);
        progress.check()?;
    }
}

/// A time as zip files write it, in steps of two seconds.
fn zip_time(time: SystemTime) -> Option<DateTime> {
    let seconds = time.duration_since(UNIX_EPOCH).ok()?.as_secs();
    let day = rk_packages::news::today(seconds);
    let mut day = day.split('-').map(|n| n.parse::<u16>().ok());
    let (year, month, date) = (day.next()??, day.next()??, day.next()??);
    let [hour, minute, second] = [seconds / 3600 % 24, seconds / 60 % 60, seconds % 60].map(|n| n as u8);
    DateTime::from_date_and_time(year, month as u8, date as u8, hour, minute, second).ok()
}

fn file_time(time: DateTime) -> SystemTime {
    // Howard Hinnant's algorithm, for a date of 1980 or later.
    let month = u64::from(time.month());
    let year = u64::from(time.year()) - u64::from(month <= 2);
    let of_year = (153 * ((month + 9) % 12) + 2) / 5 + u64::from(time.day()) - 1;
    let days = year * 365 + year / 4 - year / 100 + year / 400 + of_year - 719_468;
    let [h, m, s] = [time.hour(), time.minute(), time.second()].map(u64::from);
    UNIX_EPOCH + Duration::from_secs(days * 86_400 + h * 3600 + m * 60 + s)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("rk-archive-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn a_project_comes_back_from_its_file_as_it_was() {
        let dir = scratch("round");
        let root = dir.join("Town");
        Project::create(&root, "Town").unwrap();
        let old = UNIX_EPOCH + Duration::from_secs(1_709_210_096);
        for (rel, text) in [
            ("Scenes/Café/Hall.rkscene", "hall"),
            ("Mods/a.zipmod", "mod"),
            (".renkatsu/trash/gone.png", "gone"),
        ] {
            let file = root.join(rel);
            std::fs::create_dir_all(file.parent().unwrap()).unwrap();
            std::fs::write(&file, text).unwrap();
            std::fs::File::options()
                .write(true)
                .open(&file)
                .unwrap()
                .set_modified(old)
                .unwrap();
        }
        let file = dir.join("Town.rkprojz");
        write(&root, &file, &Progress::new(None)).unwrap();

        // Beside the one it was made from it takes a free name.
        let copy = read(&file, &dir, &Progress::new(None)).unwrap();
        assert_eq!(copy, dir.join("Town 2"));
        assert_eq!(project::summary(&copy).unwrap().name, "Town 2");
        let hall = copy.join("Scenes/Café/Hall.rkscene");
        assert_eq!(std::fs::read_to_string(&hall).unwrap(), "hall");
        assert_eq!(std::fs::metadata(&hall).unwrap().modified().unwrap(), old);
        assert!(copy.join("Mods/a.zipmod").exists() && !copy.join(".renkatsu/trash").exists());

        let away = read(&file, &dir.join("away"), &Progress::new(None)).unwrap();
        assert_eq!(project::summary(&away).unwrap().name, "Town");
        std::fs::remove_dir_all(&dir).unwrap();
    }

    fn zip_of(file: &Path, entries: &[(&str, &str)]) {
        let mut zip = ZipWriter::new(std::fs::File::create(file).unwrap());
        for (name, text) in entries {
            zip.start_file(*name, SimpleFileOptions::default()).unwrap();
            zip.write_all(text.as_bytes()).unwrap();
        }
        zip.finish().unwrap();
    }

    #[test]
    fn a_folder_zipped_by_hand_is_read_too() {
        let dir = scratch("hand");
        Project::create(&dir.join("Town"), "Town").unwrap();
        let text = std::fs::read_to_string(dir.join("Town/Town.rkproj")).unwrap();
        let file = dir.join("town.zip");
        zip_of(
            &file,
            &[("x/Town.rkproj", &text), ("x/Scenes/A.rkscene", "a"), ("y", "")],
        );
        let root = read(&file, &dir.join("home"), &Progress::new(None)).unwrap();
        assert!(root.join("Scenes/A.rkscene").exists() && !root.join("y").exists());
        std::fs::remove_dir_all(&dir).unwrap();
    }

    #[test]
    fn what_is_no_project_leaves_nothing_behind() {
        let dir = scratch("bad");
        Project::create(&dir.join("Town"), "Town").unwrap();
        let text = std::fs::read_to_string(dir.join("Town/Town.rkproj")).unwrap();
        let newer = text.replace(&format!("format = {}", project::FORMAT), "format = 999");
        let home = dir.join("home");
        for (name, entries) in [
            ("empty", vec![("a.txt", "a")]),
            ("escape", vec![("T.rkproj", text.as_str()), ("../out.txt", "out")]),
            ("newer", vec![("T.rkproj", newer.as_str())]),
        ] {
            let file = dir.join(format!("{name}.zip"));
            zip_of(&file, &entries);
            assert!(read(&file, &home, &Progress::new(None)).is_err(), "{name}");
        }
        std::fs::write(dir.join("cut.rkprojz"), "PK").unwrap();
        assert!(read(&dir.join("cut.rkprojz"), &home, &Progress::new(None)).is_err());

        let stopped = Progress::new(None);
        stopped.cancel();
        zip_of(&dir.join("good.zip"), &[("T.rkproj", &text)]);
        assert!(read(&dir.join("good.zip"), &home, &stopped).is_err());
        assert!(write(&dir.join("Town"), &dir.join("Town.rkprojz"), &stopped).is_err());
        assert!(!dir.join("out.txt").exists());
        assert_eq!(std::fs::read_dir(&home).map_or(0, |d| d.count()), 0);
        assert!(!std::fs::read_dir(&dir).unwrap().flatten().any(|e| {
            let name = e.file_name().to_string_lossy().into_owned();
            name.contains("part") || name == "Town.rkprojz"
        }));
        std::fs::remove_dir_all(&dir).unwrap();
    }
}
