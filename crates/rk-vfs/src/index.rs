// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Scan of the game's `abdata` folder and every zipmod, cached on disk.
//!
//! The index records where each bundle lives (a loose file or an entry in a
//! zipmod), which internal file names (CABs) the game bundles contain so
//! cross-bundle references can be followed, and every item list.

use anyhow::{Context, Result};
use rayon::prelude::*;
use rk_core::Config;
use rk_unityfs::{class, Bundle, SerializedFile};
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::io::Read;
use std::path::{Path, PathBuf};
use std::time::UNIX_EPOCH;

const CACHE_VERSION: u32 = 10;
const GAME_NAMES: [&str; 3] = ["koikatsu", "koikatu", "コイカツ"];

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
pub struct ModInfo {
    /// Path of the zipmod relative to the game directory.
    pub path: String,
    pub guid: String,
    pub name: String,
    pub version: String,
    pub author: String,
    pub website: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum MigrationKind {
    /// One item moved to another mod and ID.
    Migrate,
    /// Every item of the old mod now lives under the new GUID.
    MigrateAll,
    /// Forget the old GUID and treat the IDs as game items.
    StripAll,
}

/// A shader a zipmod offers to MaterialEditor, from its manifest's
/// `<MaterialEditor><Shader>` entries.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct MeShader {
    pub name: String,
    /// Bundle path under `abdata`, normalised.
    pub bundle: String,
    /// Asset name inside the bundle; MaterialEditor loads by shader name without one.
    pub asset: Option<String>,
    /// Queue the entry forces on materials that switch to it.
    pub queue: Option<i32>,
    pub mod_idx: Option<u32>,
    /// Values MaterialEditor sets when a material switches to the shader:
    /// property name without the underscore, type and value, as written.
    #[serde(default)]
    pub defaults: Vec<(String, String, String)>,
}

/// Reads the MaterialEditor shader entries of a manifest.
fn me_shaders(root: roxmltree::Node) -> Vec<MeShader> {
    root.children()
        .filter(|c| c.has_tag_name("MaterialEditor"))
        .flat_map(|m| m.children())
        .filter(|c| c.has_tag_name("Shader"))
        .filter_map(|c| {
            let attr = |n: &str| c.attribute(n).map(str::trim).filter(|v| !v.is_empty());
            Some(MeShader {
                name: attr("Name")?.to_string(),
                bundle: norm(attr("AssetBundle")?),
                asset: attr("Asset").map(str::to_string),
                queue: attr("RenderQueue").and_then(|q| q.parse().ok()),
                mod_idx: None,
                defaults: c
                    .children()
                    .filter(|p| p.has_tag_name("Property"))
                    .filter_map(|p| {
                        let attr = |n: &str| p.attribute(n).map(str::trim).filter(|v| !v.is_empty());
                        Some((
                            attr("Name")?.to_string(),
                            attr("Type")?.to_string(),
                            attr("DefaultValue")?.to_string(),
                        ))
                    })
                    .collect(),
            })
        })
        .collect()
}

/// A manifest record redirecting items that used to belong to another mod.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Migration {
    pub kind: MigrationKind,
    pub guid_old: String,
    pub guid_new: String,
    pub category: i32,
    pub id_old: i32,
    pub id_new: i32,
}

/// An item list: one category of selectable things (tops, hair, pupils...).
#[derive(Debug, Clone, Default, Serialize, Deserialize)]
pub struct ListData {
    /// Index into [`Index::mods`]; `None` for the game's own lists.
    pub mod_idx: Option<u32>,
    pub category: i32,
    pub distribution: i32,
    pub keys: Vec<String>,
    pub rows: Vec<Vec<String>>,
}

/// One of CharaStudio's list sheets that a zipmod brings as a CSV file
/// under `abdata/studio/info/`, the way Sideloader takes them: the file is
/// named as the game names the sheet in its own bundles
/// (`AnimeGroup_...`, `AnimeCategory_<n>_<group>`,
/// `Anime_<n>_<group>_<category>`, `Map_<name>`) and holds the same rows.
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
pub struct StudioSheet {
    /// Index into [`Index::mods`].
    pub mod_idx: Option<u32>,
    /// The folder under `studio/info` the file is in.
    pub folder: String,
    /// The file's name without its extension.
    pub name: String,
    pub rows: Vec<Vec<String>>,
}

/// The text of a list file: UTF-16 with a byte order mark, as spreadsheet
/// programs save it, or UTF-8.
pub fn decode_text(bytes: &[u8]) -> String {
    let wide = |big: bool| {
        let units: Vec<u16> = bytes[2..]
            .chunks_exact(2)
            .map(|c| {
                if big {
                    u16::from_be_bytes([c[0], c[1]])
                } else {
                    u16::from_le_bytes([c[0], c[1]])
                }
            })
            .collect();
        String::from_utf16_lossy(&units)
    };
    match bytes {
        [0xff, 0xfe, ..] => wide(false),
        [0xfe, 0xff, ..] => wide(true),
        _ => String::from_utf8_lossy(bytes).trim_start_matches('\u{feff}').to_owned(),
    }
}

/// The rows of a CSV text: cells apart by commas, a cell in double quotes
/// may hold commas, and two double quotes inside one stand for one.
pub fn csv_rows(text: &str) -> Vec<Vec<String>> {
    text.lines()
        .map(|line| {
            let mut cells = vec![String::new()];
            let mut quoted = false;
            let mut chars = line.trim_end_matches('\r').chars().peekable();
            while let Some(c) = chars.next() {
                match c {
                    '"' if quoted && chars.peek() == Some(&'"') => {
                        chars.next();
                        cells.last_mut().expect("never empty").push('"');
                    }
                    '"' => quoted = !quoted,
                    ',' if !quoted => cells.push(String::new()),
                    c => cells.last_mut().expect("never empty").push(c),
                }
            }
            cells
        })
        .collect()
}

/// Whether a file under `abdata` is one of the Studio list sheets kept:
/// the lists of animations, CharaStudio's own (`anime...`) and the H
/// scenes' (`hanime_...`), which the game reads into the same list.
/// `handanime_` names the hand shapes, which are not animations.
fn studio_sheet(inner: &str) -> Option<(String, String)> {
    let rest = inner.strip_prefix("studio/info/")?.strip_suffix(".csv")?;
    let (folder, name) = rest.rsplit_once('/').unwrap_or(("", rest));
    (name.starts_with("anime") || name.starts_with("hanime_") || name.starts_with("map_"))
        .then(|| (folder.to_owned(), name.to_owned()))
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct BundleLoc {
    /// `None`: `path` is relative to `abdata`. `Some`: entry name inside that zipmod.
    pub mod_idx: Option<u32>,
    /// For a loose file, the `abdata` folder it is in, as an index into
    /// [`Index::roots`].
    #[serde(default)]
    pub root: u32,
    pub path: String,
}

/// Where content is read from. Any part may be missing, but not all of
/// the game, the built-in content and the packages.
#[derive(Debug, Clone, Default)]
pub struct Sources {
    /// The user's Koikatsu install.
    pub game: Option<Config>,
    /// Koikatsu's vanilla character content built into Renkatsu, as its
    /// package folder. Its `abdata` is read after the game's, so that a
    /// chosen game and its mods win and the built-in content fills in
    /// what the install lacks.
    pub builtin: Option<PathBuf>,
    /// Installed packages, as their folders; their `abdata` folders are
    /// read after the game's.
    pub packages: Vec<PathBuf>,
    /// Folders of zipmods outside the game, such as a project's own.
    pub mods: Vec<PathBuf>,
}

impl Sources {
    /// What this user has: the Koikatsu folder when one is chosen, the
    /// content built into Renkatsu, the installed packages, and the given
    /// folders of mods.
    pub fn detect(mods: &[PathBuf]) -> Sources {
        Sources {
            game: Config::load().ok(),
            builtin: rk_core::builtin_koikatsu(),
            packages: rk_core::package_roots(),
            mods: mods.to_vec(),
        }
    }
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub(crate) struct FileStamp {
    size: u64,
    mtime: u64,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
struct ZipScan {
    stamp: FileStamp,
    /// `None` when the archive is unreadable or not meant for this game.
    info: Option<ModInfo>,
    skipped: Option<String>,
    bundles: Vec<(String, String)>,
    /// Loose PNG textures: key (see `png_key`) and entry name.
    #[serde(default)]
    pngs: Vec<(String, String)>,
    /// Shaders the manifest offers to MaterialEditor.
    #[serde(default)]
    shaders: Vec<MeShader>,
    lists: Vec<ListData>,
    migrations: Vec<Migration>,
    /// Studio's animation lists.
    #[serde(default)]
    studio: Vec<StudioSheet>,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
struct GameScan {
    stamp: FileStamp,
    cabs: Vec<String>,
    lists: Vec<ListData>,
}

#[derive(Default, Serialize, Deserialize)]
struct Cache {
    version: u32,
    game_dir: String,
    game: HashMap<String, GameScan>,
    zips: HashMap<String, ZipScan>,
}

#[derive(Debug, Default)]
pub struct Index {
    /// The Koikatsu install; empty when content comes from packages alone.
    pub game_dir: PathBuf,
    /// The `abdata` folders loose bundles are read from: the game's first
    /// when there is one, then each installed package's.
    pub roots: Vec<PathBuf>,
    pub mods: Vec<ModInfo>,
    /// Virtual path under `abdata` (lowercase, forward slashes) to its
    /// sources, zipmods first.
    pub bundles: HashMap<String, Vec<BundleLoc>>,
    /// Loose PNG files in zipmods that stand in for a texture of a bundle,
    /// by `png_key`. The first mod that has one wins, as in Sideloader.
    pub pngs: HashMap<String, BundleLoc>,
    /// MaterialEditor shaders offered by zipmods, by shader name. A later
    /// mod replaces an earlier one, as MaterialEditor does.
    pub me_shaders: HashMap<String, MeShader>,
    /// Lowercase CAB name to the game bundle's virtual path.
    pub cabs: HashMap<String, String>,
    pub lists: Vec<ListData>,
    /// Studio's animation lists that zipmods bring as CSV files, in the
    /// order of the mods.
    pub studio_sheets: Vec<StudioSheet>,
    pub migrations: Vec<Migration>,
    pub skipped: Vec<(String, String)>,
    /// AiComi's mod archives (`.stp`) in the packages and the folders of
    /// mods. They are only listed here: AiComi's content reads them.
    pub archives: Vec<PathBuf>,
}

pub(crate) fn stamp(p: &Path) -> FileStamp {
    let Ok(md) = p.metadata() else {
        return FileStamp::default();
    };
    let mtime = md
        .modified()
        .ok()
        .and_then(|t| t.duration_since(UNIX_EPOCH).ok())
        .map(|d| d.as_secs())
        .unwrap_or(0);
    FileStamp { size: md.len(), mtime }
}

fn same(a: &FileStamp, b: &FileStamp) -> bool {
    a.size == b.size && a.mtime == b.mtime
}

fn rel(root: &Path, p: &Path) -> String {
    p.strip_prefix(root).unwrap_or(p).to_string_lossy().replace('\\', "/")
}

pub fn norm(path: &str) -> String {
    path.replace('\\', "/").trim_start_matches('/').to_lowercase()
}

/// How a file of a mod archive is asked for when it must be that archive's:
/// the archive's file name, a colon and the path in it.
pub fn in_archive(archive: &Path, path: &str) -> String {
    let name = archive.file_name().unwrap_or_default().to_string_lossy();
    format!("{name}:{path}")
}

/// Key of a loose PNG that Sideloader serves in place of the texture `name`
/// in the bundle `vpath`: the bundle path without its extension, a slash and
/// the texture name, all lower case.
pub fn png_key(vpath: &str, name: &str) -> String {
    let dir = norm(vpath);
    let dir = dir.strip_suffix(".unity3d").unwrap_or(&dir);
    format!("{dir}/{}", name.to_lowercase())
}

/// `ChaListData` as the game stores it in list bundles (MessagePack).
#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct ChaListData {
    #[serde(default)]
    category_no: i32,
    #[serde(default)]
    distribution_no: i32,
    #[serde(default)]
    lst_key: Vec<String>,
    #[serde(default)]
    dict_list: HashMap<i32, Vec<String>>,
}

fn scan_game_bundle(path: &Path, is_list: bool) -> Result<GameScan> {
    let b = Bundle::open(path)?;
    let mut scan = GameScan {
        stamp: stamp(path),
        ..Default::default()
    };
    for n in &b.nodes {
        if n.is_serialized() {
            scan.cabs.push(n.path.to_lowercase());
        }
    }
    if is_list {
        for n in b.nodes.iter().filter(|n| n.is_serialized()) {
            let f = SerializedFile::parse(b.read_node(n)?)?;
            let mut texts: Vec<_> = f.objects_of(class::TEXT_ASSET).collect();
            texts.sort_by_key(|o| o.path_id);
            for o in texts {
                let v = f.read(o)?;
                let Some(bytes) = v.bytes("m_Script") else { continue };
                let Ok(d) = rmp_serde::from_slice::<ChaListData>(bytes) else {
                    continue;
                };
                let mut rows: Vec<(i32, Vec<String>)> = d.dict_list.into_iter().collect();
                rows.sort_by_key(|(k, _)| *k);
                scan.lists.push(ListData {
                    mod_idx: None,
                    category: d.category_no,
                    distribution: d.distribution_no,
                    keys: d.lst_key,
                    rows: rows.into_iter().map(|(_, r)| r).collect(),
                });
            }
        }
    }
    Ok(scan)
}

/// Sideloader's CSV list layout: category, distribution, file path, keys, rows.
fn parse_csv_list(text: &str) -> Option<ListData> {
    let text = text.trim_start_matches('\u{feff}');
    let mut lines = text.lines();
    let first = |l: &str| l.split(',').next().unwrap_or("").trim().to_string();
    let category = first(lines.next()?).parse().ok()?;
    let distribution = first(lines.next()?).parse().unwrap_or(0);
    let _file_path = lines.next()?;
    let keys: Vec<String> = lines.next()?.trim().split(',').map(|s| s.trim().to_string()).collect();
    let mut rows = Vec::new();
    for l in lines {
        let l = l.trim();
        if !l.contains(',') {
            break;
        }
        rows.push(l.split(',').map(|s| s.to_string()).collect());
    }
    Some(ListData {
        mod_idx: None,
        category,
        distribution,
        keys,
        rows,
    })
}

fn scan_zipmod(path: &Path) -> ZipScan {
    let mut scan = ZipScan {
        stamp: stamp(path),
        ..Default::default()
    };
    let run = |scan: &mut ZipScan| -> Result<()> {
        let mut zip = zip::ZipArchive::new(std::io::BufReader::new(std::fs::File::open(path)?))?;
        let mut manifest = String::new();
        zip.by_name("manifest.xml")
            .context("no manifest.xml")?
            .read_to_string(&mut manifest)?;
        let doc = roxmltree::Document::parse(manifest.trim_start_matches('\u{feff}')).context("manifest.xml")?;
        let root = doc.root_element();
        let field = |name: &str| {
            root.children()
                .find(|c| c.has_tag_name(name))
                .and_then(|c| c.text())
                .unwrap_or("")
                .trim()
                .to_string()
        };
        let games: Vec<String> = root
            .children()
            .filter(|c| c.has_tag_name("game"))
            .filter_map(|c| c.text())
            .map(|t| t.trim().to_lowercase())
            .filter(|t| !t.is_empty())
            .collect();
        if !games.is_empty() && !games.iter().any(|g| GAME_NAMES.contains(&g.as_str())) {
            scan.skipped = Some(format!("made for {}", games.join(", ")));
            return Ok(());
        }
        let guid = field("guid");
        anyhow::ensure!(!guid.is_empty(), "manifest has no guid");
        scan.shaders = me_shaders(root);
        for info in root
            .children()
            .filter(|c| c.has_tag_name("migrationInfo"))
            .flat_map(|m| m.children())
        {
            if !info.has_tag_name("info") {
                continue;
            }
            let attr = |n: &str| info.attribute(n).map(str::trim).filter(|v| !v.is_empty());
            let kind = match attr("migrationType") {
                Some("MigrateAll") => MigrationKind::MigrateAll,
                Some("StripAll") => MigrationKind::StripAll,
                _ => MigrationKind::Migrate,
            };
            let Some(guid_old) = attr("guidOld") else { continue };
            let mut m = Migration {
                kind,
                guid_old: guid_old.to_string(),
                guid_new: attr("guidNew").unwrap_or(&guid).to_string(),
                category: 0,
                id_old: 0,
                id_new: 0,
            };
            if kind == MigrationKind::Migrate {
                let (Some(cat), Some(old), Some(new)) = (
                    attr("category").and_then(crate::cat::from_name),
                    attr("idOld").and_then(|v| v.parse().ok()),
                    attr("idNew").and_then(|v| v.parse().ok()),
                ) else {
                    continue;
                };
                (m.category, m.id_old, m.id_new) = (cat, old, new);
            }
            scan.migrations.push(m);
        }
        scan.info = Some(ModInfo {
            path: String::new(),
            guid,
            name: field("name"),
            version: field("version"),
            author: field("author"),
            website: field("website"),
        });
        let names: Vec<String> = zip
            .file_names()
            .filter_map(|n| n.ok())
            .map(|n| n.into_owned())
            .collect();
        for name in names {
            let lower = norm(&name);
            let Some(inner) = lower.strip_prefix("abdata/") else {
                continue;
            };
            if lower.ends_with(".unity3d") {
                scan.bundles.push((inner.to_string(), name.clone()));
            } else if let Some(key) = inner.strip_suffix(".png") {
                scan.pngs.push((key.to_string(), name.clone()));
            } else if inner.starts_with("list/characustom/") && lower.ends_with(".csv") {
                let mut text = String::new();
                if zip.by_name(&name)?.read_to_string(&mut text).is_ok() {
                    if let Some(l) = parse_csv_list(&text) {
                        scan.lists.push(l);
                    }
                }
            } else if let Some((folder, _)) = studio_sheet(inner) {
                let mut bytes = Vec::new();
                if zip.by_name(&name)?.read_to_end(&mut bytes).is_ok() {
                    // The name keeps the case the file has.
                    let file = name.rsplit('/').next().unwrap_or(&name);
                    scan.studio.push(StudioSheet {
                        mod_idx: None,
                        folder,
                        name: file[..file.len() - ".csv".len()].to_owned(),
                        rows: csv_rows(&decode_text(&bytes)),
                    });
                }
            }
        }
        Ok(())
    };
    if let Err(e) = run(&mut scan) {
        scan.info = None;
        scan.skipped = Some(format!("{e:#}"));
    }
    scan
}

/// What a zipmod's manifest says about it, or `None` when the file is no
/// zipmod for this game. `path` is the path given.
pub fn mod_info(path: &Path) -> Option<ModInfo> {
    let mut info = scan_zipmod(path).info?;
    info.path = path.to_string_lossy().into_owned();
    Some(info)
}

/// Orders manifest versions the loose way mods use them (`v1.3.3`, `1.10`).
pub fn version_key(v: &str) -> Vec<u64> {
    v.split(|c: char| !c.is_ascii_digit())
        .filter(|s| !s.is_empty())
        .filter_map(|s| s.parse().ok())
        .collect()
}

fn cache_path(game_dir: &Path) -> PathBuf {
    cache_file(game_dir, "index")
}

/// A cache file for this game folder: `<kind>-<hash of the path>.bin`.
pub fn cache_file(game_dir: &Path, kind: &str) -> PathBuf {
    let base = std::env::var_os("XDG_CACHE_HOME")
        .map(PathBuf::from)
        .or_else(|| std::env::var_os("LOCALAPPDATA").map(PathBuf::from))
        .or_else(|| std::env::var_os("HOME").map(|h| PathBuf::from(h).join(".cache")))
        .unwrap_or_else(std::env::temp_dir);
    // Stable, dependency-free hash of the game path.
    let mut h = 0xcbf29ce484222325u64;
    for b in game_dir.to_string_lossy().bytes() {
        h = (h ^ b as u64).wrapping_mul(0x100000001b3);
    }
    base.join("renkatsu").join(format!("{kind}-{h:016x}.bin"))
}

/// What the zipmods of one folder outside the game hold, remembered in a
/// cache file of that folder's own so that the game's cache stays as it is
/// whichever folders are searched with it.
#[derive(Default, Serialize, Deserialize)]
struct ExtraCache {
    version: u32,
    zips: HashMap<String, ZipScan>,
}

/// Scans the bundles under an `abdata` folder into `known`, which holds
/// what was scanned before: only files that changed are read again, and
/// files that are gone are forgotten. Says whether `known` changed.
fn scan_tree(abdata: &Path, known: &mut HashMap<String, GameScan>) -> bool {
    let mut files = Vec::new();
    rk_core::walk_files(abdata, "unity3d", &mut files);
    let todo: Vec<&PathBuf> = files
        .iter()
        .filter(|p| !known.get(&rel(abdata, p)).is_some_and(|s| same(&s.stamp, &stamp(p))))
        .collect();
    let scanned: Vec<(String, GameScan)> = todo
        .par_iter()
        .map(|p| {
            let key = rel(abdata, p);
            let is_list = norm(&key).starts_with("list/characustom/");
            let scan = scan_game_bundle(p, is_list).unwrap_or_else(|_| GameScan {
                stamp: stamp(p),
                ..Default::default()
            });
            (key, scan)
        })
        .collect();
    let mut dirty = !scanned.is_empty();
    known.extend(scanned);
    let live: std::collections::HashSet<String> = files.iter().map(|p| rel(abdata, p)).collect();
    let before = known.len();
    known.retain(|k, _| live.contains(k));
    dirty |= before != known.len();
    dirty
}

/// What the bundles of one installed package hold, remembered in a cache
/// file of the package's own.
#[derive(Default, Serialize, Deserialize)]
struct PackageCache {
    version: u32,
    files: HashMap<String, GameScan>,
}

/// The scans of the bundles of the package in `dir`, by path under its
/// `abdata` folder.
fn scan_package(dir: &Path, abdata: &Path) -> HashMap<String, GameScan> {
    scan_package_with(abdata, &cache_file(dir, "package"))
}

/// As `scan_package`, with the cache file named.
fn scan_package_with(abdata: &Path, file: &Path) -> HashMap<String, GameScan> {
    let mut cache: PackageCache = std::fs::read(file)
        .ok()
        .and_then(|b| rmp_serde::from_slice(&b).ok())
        .filter(|c: &PackageCache| c.version == CACHE_VERSION)
        .unwrap_or_default();
    cache.version = CACHE_VERSION;
    if scan_tree(abdata, &mut cache.files) {
        if let Some(parent) = file.parent() {
            std::fs::create_dir_all(parent).ok();
        }
        if let Ok(bytes) = rmp_serde::to_vec(&cache) {
            std::fs::write(file, bytes).ok();
        }
    }
    cache.files
}

/// The scans of the zipmods under `dir`, by absolute path, rescanning only
/// the files that changed.
fn scan_extra(dir: &Path) -> HashMap<String, ZipScan> {
    let file = cache_file(dir, "mods");
    let mut cache: ExtraCache = std::fs::read(&file)
        .ok()
        .and_then(|b| rmp_serde::from_slice(&b).ok())
        .filter(|c: &ExtraCache| c.version == CACHE_VERSION)
        .unwrap_or_default();
    cache.version = CACHE_VERSION;
    let mut zips = Vec::new();
    for ext in ["zipmod", "zip"] {
        rk_core::walk_files(dir, ext, &mut zips);
    }
    let key = |p: &PathBuf| p.to_string_lossy().into_owned();
    let todo: Vec<&PathBuf> = zips
        .iter()
        .filter(|p| !cache.zips.get(&key(p)).is_some_and(|s| same(&s.stamp, &stamp(p))))
        .collect();
    let scanned: Vec<(String, ZipScan)> = todo.par_iter().map(|p| (key(p), scan_zipmod(p))).collect();
    let live: std::collections::HashSet<String> = zips.iter().map(key).collect();
    let before = cache.zips.len();
    let mut dirty = !scanned.is_empty();
    cache.zips.extend(scanned);
    cache.zips.retain(|k, _| live.contains(k));
    dirty |= before != cache.zips.len();
    if dirty {
        if let Some(parent) = file.parent() {
            std::fs::create_dir_all(parent).ok();
        }
        if let Ok(bytes) = rmp_serde::to_vec(&cache) {
            std::fs::write(&file, bytes).ok();
        }
    }
    cache.zips
}

impl Index {
    /// Loads the cached index, rescanning only files that changed.
    pub fn load(cfg: &Config) -> Result<Self> {
        Self::load_with(cfg, &[])
    }

    /// As [`Index::load`], and searches the zipmods of `extra` folders, such
    /// as a project's own, together with the game's. They are listed under
    /// their absolute paths and take part in the same choice by GUID and
    /// version as the game's.
    pub fn load_with(cfg: &Config, extra: &[PathBuf]) -> Result<Self> {
        Self::load_sources(&Sources {
            game: Some(cfg.clone()),
            builtin: rk_core::builtin_koikatsu(),
            packages: Vec::new(),
            mods: extra.to_vec(),
        })
    }

    /// Loads the index of everything `sources` names: the game when there
    /// is one, the built-in content, the installed packages, and the zipmods of the game and of
    /// the folders of mods. Each is scanned once and remembered in a cache
    /// file of its own, so adding or removing a package or a project
    /// leaves the others' caches as they are.
    pub fn load_sources(sources: &Sources) -> Result<Self> {
        anyhow::ensure!(
            sources.game.is_some() || sources.builtin.is_some() || !sources.packages.is_empty(),
            "there is nothing to build characters from: no Koikatsu folder is chosen, this Renkatsu carries no \
             built-in content and no package is installed"
        );
        let mut trees = Vec::new();
        let mut zips = HashMap::new();
        let mut archives = Vec::new();
        let mut game_dir = PathBuf::new();
        if let Some(cfg) = &sources.game {
            let cache = Self::scan_game(cfg)?;
            game_dir = cfg.game_dir.clone();
            trees.push((cfg.abdata(), cache.game));
            zips = cache.zips;
        }
        for package in sources.builtin.iter().chain(&sources.packages) {
            let abdata = package.join("abdata");
            if abdata.is_dir() {
                let files = scan_package(package, &abdata);
                trees.push((abdata, files));
            }
        }
        // A package's zipmods count as the game's own would: Sideloader's
        // rules choose between them and every other copy of a mod.
        for package in &sources.packages {
            let mods = package.join("mods");
            if mods.is_dir() {
                zips.extend(scan_extra(&mods));
                rk_core::walk_files(&mods, "stp", &mut archives);
            }
        }
        for dir in &sources.mods {
            zips.extend(scan_extra(dir));
            rk_core::walk_files(dir, "stp", &mut archives);
        }
        archives.sort();
        Ok(Self {
            archives,
            ..Self::build(game_dir, trees, zips)
        })
    }

    /// An index of a few loose bundles alone, each answering to the
    /// virtual path it had in the game: what a project's own copy of a map
    /// is read from, with no game or package behind it. A file that cannot
    /// be read is left out.
    pub fn of_bundles(bundles: &[(String, PathBuf)]) -> Self {
        let mut idx = Index::default();
        for (vpath, file) in bundles {
            let (Some(dir), Some(name)) = (file.parent(), file.file_name()) else {
                continue;
            };
            let Ok(scan) = scan_game_bundle(file, false) else {
                continue;
            };
            let vpath = norm(vpath);
            for cab in scan.cabs {
                idx.cabs.entry(cab).or_insert_with(|| vpath.clone());
            }
            idx.roots.push(dir.to_owned());
            idx.bundles.entry(vpath).or_default().push(BundleLoc {
                mod_idx: None,
                root: idx.roots.len() as u32 - 1,
                path: name.to_string_lossy().into_owned(),
            });
        }
        idx
    }

    /// Adds the bundles inside mod archives (zip files), each answering to
    /// its path in the archive, after what has that path already. An
    /// archive that cannot be read is left out.
    pub fn add_archives(&mut self, archives: &[PathBuf]) {
        for file in archives {
            let zip = std::fs::File::open(file)
                .ok()
                .and_then(|f| zip::ZipArchive::new(std::io::BufReader::new(f)).ok());
            let Some(zip) = zip else {
                self.skipped
                    .push((file.display().to_string(), "not a readable archive".to_owned()));
                continue;
            };
            let mod_idx = self.mods.len() as u32;
            let mut any = false;
            let names = zip.file_names().flatten().map(|n| n.into_owned());
            for name in names {
                let lower = name.to_lowercase();
                let own = in_archive(file, &name);
                let loc = BundleLoc {
                    mod_idx: Some(mod_idx),
                    root: 0,
                    path: name,
                };
                if lower.ends_with(".unity3d") {
                    any = true;
                    self.bundles.entry(norm(&own)).or_default().push(loc.clone());
                    self.bundles.entry(norm(&lower)).or_default().push(loc);
                } else if lower.ends_with(".png") {
                    any = true;
                    self.pngs.insert(png_key("", &own), loc);
                }
            }
            if any {
                self.mods.push(ModInfo {
                    path: file.to_string_lossy().into_owned(),
                    ..ModInfo::default()
                });
            }
        }
    }

    /// The game's bundles and zipmods, from its cache where they did not
    /// change.
    fn scan_game(cfg: &Config) -> Result<Cache> {
        let cache_file = cache_path(&cfg.game_dir);
        let mut cache: Cache = std::fs::read(&cache_file)
            .ok()
            .and_then(|b| rmp_serde::from_slice(&b).ok())
            .filter(|c: &Cache| c.version == CACHE_VERSION && c.game_dir == cfg.game_dir.to_string_lossy())
            .unwrap_or_default();
        cache.version = CACHE_VERSION;
        cache.game_dir = cfg.game_dir.to_string_lossy().into_owned();

        // Game bundles.
        let mut dirty = scan_tree(&cfg.abdata(), &mut cache.game);

        // Zipmods.
        let mut zips = Vec::new();
        for ext in ["zipmod", "zip"] {
            rk_core::walk_files(&cfg.mods(), ext, &mut zips);
        }
        let todo: Vec<&PathBuf> = zips
            .iter()
            .filter(|p| {
                !cache
                    .zips
                    .get(&rel(&cfg.game_dir, p))
                    .is_some_and(|s| same(&s.stamp, &stamp(p)))
            })
            .collect();
        let scanned: Vec<(String, ZipScan)> = todo
            .par_iter()
            .map(|p| (rel(&cfg.game_dir, p), scan_zipmod(p)))
            .collect();
        dirty |= !scanned.is_empty();
        cache.zips.extend(scanned);
        let live: std::collections::HashSet<String> = zips.iter().map(|p| rel(&cfg.game_dir, p)).collect();
        let before = cache.zips.len();
        cache.zips.retain(|k, _| live.contains(k));
        dirty |= before != cache.zips.len();

        if dirty {
            if let Some(dir) = cache_file.parent() {
                std::fs::create_dir_all(dir).ok();
            }
            std::fs::write(&cache_file, rmp_serde::to_vec(&cache)?).ok();
        }
        Ok(cache)
    }

    /// Puts the scans together. `trees` are the `abdata` folders in the
    /// order they answer: the game's first, then each package's. `zips`
    /// are the zipmods by path.
    fn build(
        game_dir: PathBuf,
        trees: Vec<(PathBuf, HashMap<String, GameScan>)>,
        zips: HashMap<String, ZipScan>,
    ) -> Self {
        let mut idx = Index {
            game_dir,
            ..Default::default()
        };

        // Game files, in path order so "first list wins" matches the game.
        // A bundle path belongs to the first folder that has it: the game
        // before the packages, as the user's own install is what they see
        // in the game, and a package before the next. A package's copy of a
        // bundle the game has is not read at all, nor are the lists in it.
        for (root, (abdata, files)) in trees.into_iter().enumerate() {
            idx.roots.push(abdata);
            let mut files: Vec<_> = files.into_iter().collect();
            files.sort_by_key(|g| norm(&g.0));
            for (path, scan) in files {
                let vpath = norm(&path);
                if idx.bundles.contains_key(&vpath) {
                    continue;
                }
                for cab in scan.cabs {
                    idx.cabs.entry(cab).or_insert_with(|| vpath.clone());
                }
                idx.bundles.entry(vpath).or_default().push(BundleLoc {
                    mod_idx: None,
                    root: root as u32,
                    path,
                });
                idx.lists.extend(scan.lists);
            }
        }

        // Zipmods: one per GUID, the highest version wins.
        let mut zips: Vec<_> = zips.into_iter().collect();
        zips.sort_by(|a, b| a.0.cmp(&b.0));
        let mut best: HashMap<String, usize> = HashMap::new();
        for (i, (path, scan)) in zips.iter().enumerate() {
            match &scan.info {
                Some(info) => {
                    let slot = best.entry(info.guid.clone()).or_insert(i);
                    let cur = zips[*slot].1.info.as_ref().unwrap();
                    if *slot != i && version_key(&info.version) >= version_key(&cur.version) {
                        idx.skipped
                            .push((zips[*slot].0.clone(), format!("superseded by {path}")));
                        *slot = i;
                    } else if *slot != i {
                        idx.skipped
                            .push((path.clone(), format!("superseded by {}", zips[*slot].0)));
                    }
                }
                None => idx
                    .skipped
                    .push((path.clone(), scan.skipped.clone().unwrap_or_default())),
            }
        }
        let keep: std::collections::HashSet<usize> = best.values().copied().collect();
        for (i, (path, scan)) in zips.into_iter().enumerate() {
            if !keep.contains(&i) {
                continue;
            }
            let mod_idx = idx.mods.len() as u32;
            let mut info = scan.info.unwrap();
            info.path = path;
            idx.mods.push(info);
            for (vpath, entry) in scan.bundles {
                idx.bundles.entry(vpath).or_default().insert(
                    0,
                    BundleLoc {
                        mod_idx: Some(mod_idx),
                        root: 0,
                        path: entry,
                    },
                );
            }
            for (key, entry) in scan.pngs {
                idx.pngs.entry(key).or_insert(BundleLoc {
                    mod_idx: Some(mod_idx),
                    root: 0,
                    path: entry,
                });
            }
            for mut sh in scan.shaders {
                sh.mod_idx = Some(mod_idx);
                idx.me_shaders.insert(sh.name.clone(), sh);
            }
            idx.migrations.extend(scan.migrations);
            for mut l in scan.lists {
                l.mod_idx = Some(mod_idx);
                idx.lists.push(l);
            }
            for mut sheet in scan.studio {
                sheet.mod_idx = Some(mod_idx);
                idx.studio_sheets.push(sheet);
            }
        }
        // Sideloader searches the zipmods that share a bundle path in the
        // order of their GUIDs and takes the first one holding the asset;
        // the game's own file only answers when none does.
        let mods = &idx.mods;
        for locs in idx.bundles.values_mut() {
            locs.sort_by_cached_key(|l| search_key(l.mod_idx.map(|m| mods[m as usize].guid.as_str())));
        }
        idx
    }
}

/// Where a bundle source comes in Sideloader's search: zipmods by GUID,
/// then the game. Sideloader sorts GUIDs with .NET's default string order,
/// which compares letters before case; lowercase then ordinal is close.
fn search_key(guid: Option<&str>) -> (bool, String, String) {
    match guid {
        Some(g) => (false, g.to_lowercase(), g.to_string()),
        None => (true, String::new(), String::new()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn zipmods_are_searched_by_guid_before_the_game() {
        let mut keys = [
            search_key(None),
            search_key(Some("moderchan.TongueTexture")),
            search_key(Some("Face Fixes")),
        ];
        keys.sort();
        assert_eq!(keys[0].2, "Face Fixes");
        assert_eq!(keys[1].2, "moderchan.TongueTexture");
        assert!(keys[2].0);
    }

    #[test]
    fn a_mod_outside_the_game_takes_part_in_the_choice_by_version() {
        let zip = |guid: &str, version: &str| ZipScan {
            info: Some(ModInfo {
                guid: guid.to_string(),
                version: version.to_string(),
                ..Default::default()
            }),
            ..Default::default()
        };
        let mut cache = Cache::default();
        // The game's mods are listed relative to it, a project's in full.
        for (path, guid, version) in [
            ("mods/hair.zipmod", "hair", "1.0"),
            ("/project/mods/hair.zipmod", "hair", "1.1"),
            ("mods/top.zipmod", "top", "v2.0"),
            ("/project/mods/top.zipmod", "top", "v1.9"),
            ("/project/mods/only.zipmod", "only", "1"),
        ] {
            cache.zips.insert(path.to_string(), zip(guid, version));
        }
        let idx = Index::build(PathBuf::from("/game"), Vec::new(), cache.zips);
        let file = |guid: &str| {
            let info = idx.mods.iter().find(|m| m.guid == guid).unwrap();
            idx.game_dir.join(&info.path)
        };
        assert_eq!(idx.mods.len(), 3);
        assert_eq!(file("hair"), Path::new("/project/mods/hair.zipmod"));
        assert_eq!(file("top"), Path::new("/game/mods/top.zipmod"));
        assert_eq!(file("only"), Path::new("/project/mods/only.zipmod"));
        assert_eq!(idx.skipped.len(), 2);
    }

    #[test]
    fn bundles_in_mod_archives_answer_to_their_path() {
        let dir = std::env::temp_dir().join(format!("rk-archives-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let (good, bad) = (dir.join("good.stp"), dir.join("bad.stp"));
        let mut zip = zip::ZipWriter::new(std::fs::File::create(&good).unwrap());
        for name in ["chara/Item.unity3d", "values.json", "mt_eye/1/Tex.png"] {
            zip.start_file(name, zip::write::SimpleFileOptions::default()).unwrap();
        }
        zip.finish().unwrap();
        std::fs::write(&bad, b"no archive").unwrap();
        let mut idx = Index::build(PathBuf::from("/game"), Vec::new(), HashMap::new());
        idx.add_archives(&[bad, good]);
        std::fs::remove_dir_all(&dir).unwrap();
        assert_eq!((idx.bundles.len(), idx.mods.len(), idx.skipped.len()), (2, 1, 1));
        for asked in ["chara/Item.unity3d", "good.stp:chara/Item.unity3d"] {
            let found = &idx.bundles[&norm(asked)][0];
            assert_eq!((found.mod_idx, found.path.as_str()), (Some(0), "chara/Item.unity3d"));
        }
        assert!(idx.pngs.contains_key(&png_key("", "good.stp:mt_eye/1/Tex.png")));
    }

    /// A scanned bundle that holds one serialized file and maybe one list.
    fn scanned(cab: &str, list: Option<i32>) -> GameScan {
        GameScan {
            cabs: vec![cab.to_string()],
            lists: list
                .map(|category| ListData {
                    category,
                    ..Default::default()
                })
                .into_iter()
                .collect(),
            ..Default::default()
        }
    }

    fn tree(root: &str, files: &[(&str, GameScan)]) -> (PathBuf, HashMap<String, GameScan>) {
        (
            PathBuf::from(root),
            files.iter().map(|(p, s)| (p.to_string(), s.clone())).collect(),
        )
    }

    #[test]
    fn the_game_answers_before_packages_and_zipmods_before_both() {
        let game = tree(
            "/game/abdata",
            &[
                ("chara/oo_base.unity3d", scanned("cab-base-game", None)),
                ("list/characustom/00.unity3d", scanned("cab-list-game", Some(105))),
            ],
        );
        let starter = tree(
            "/packages/starter-characters/abdata",
            &[
                ("Chara/oo_base.unity3d", scanned("cab-base-starter", None)),
                ("chara/co_top_50.unity3d", scanned("cab-top-starter", None)),
                ("list/characustom/00.unity3d", scanned("cab-list-starter", Some(106))),
                ("list/characustom/50.unity3d", scanned("cab-list-50", Some(107))),
            ],
        );
        let maps = tree(
            "/packages/starter-maps/abdata",
            &[
                ("chara/co_top_50.unity3d", scanned("cab-top-maps", None)),
                ("map/school.unity3d", scanned("cab-school", None)),
            ],
        );
        let zips = HashMap::from([(
            "/project/Mods/top.zipmod".to_string(),
            ZipScan {
                info: Some(ModInfo {
                    guid: "some.top".to_string(),
                    ..Default::default()
                }),
                bundles: vec![(
                    "chara/co_top_50.unity3d".to_string(),
                    "abdata/chara/co_top_50.unity3d".to_string(),
                )],
                ..Default::default()
            },
        )]);
        let idx = Index::build(PathBuf::from("/game"), vec![game, starter, maps], zips);
        assert_eq!(idx.roots.len(), 3);
        let sources = |vpath: &str| -> Vec<(Option<u32>, u32)> {
            idx.bundles[vpath].iter().map(|l| (l.mod_idx, l.root)).collect()
        };
        // The game's own file, and nothing of the package's copy.
        assert_eq!(sources("chara/oo_base.unity3d"), [(None, 0)]);
        assert_eq!(idx.cabs["cab-base-game"], "chara/oo_base.unity3d");
        assert!(!idx.cabs.contains_key("cab-base-starter"));
        // What the game lacks comes from the first package that has it,
        // and a zipmod at the same path is searched before it.
        assert_eq!(sources("chara/co_top_50.unity3d"), [(Some(0), 0), (None, 1)]);
        assert!(!idx.cabs.contains_key("cab-top-maps"));
        assert_eq!(sources("map/school.unity3d"), [(None, 2)]);
        // Lists follow their bundles: the package's copy of a list bundle
        // the game has adds nothing.
        let mut categories: Vec<i32> = idx.lists.iter().map(|l| l.category).collect();
        categories.sort();
        assert_eq!(categories, [105, 107]);
    }

    #[test]
    fn packages_alone_make_an_index() {
        let starter = tree(
            "/packages/starter-characters/abdata",
            &[("chara/oo_base.unity3d", scanned("cab-base", Some(100)))],
        );
        let idx = Index::build(PathBuf::new(), vec![starter], HashMap::new());
        assert_eq!(idx.game_dir, PathBuf::new());
        assert_eq!(idx.roots, [PathBuf::from("/packages/starter-characters/abdata")]);
        assert_eq!(idx.bundles["chara/oo_base.unity3d"][0].root, 0);
        assert_eq!(idx.lists.len(), 1);
        assert!(idx.mods.is_empty());
        // With neither a game nor a package there is nothing to index.
        assert!(Index::load_sources(&Sources::default()).is_err());
    }

    #[test]
    fn the_built_in_content_answers_before_packages() {
        let dir = std::env::temp_dir().join(format!("renkatsu-vfs-builtin-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let builtin = dir.join("content").join("koikatsu");
        let package = dir.join("packages").join("starter-characters");
        for root in [&builtin, &package] {
            std::fs::create_dir_all(root.join("abdata/chara")).unwrap();
            std::fs::write(root.join("abdata/chara/a.unity3d"), b"a").unwrap();
        }
        let idx = Index::load_sources(&Sources {
            builtin: Some(builtin.clone()),
            packages: vec![package.clone()],
            ..Sources::default()
        })
        .unwrap();
        assert_eq!(idx.roots, [builtin.join("abdata"), package.join("abdata")]);
        assert_eq!(idx.bundles["chara/a.unity3d"][0].root, 0);
        // The built-in content alone is enough to build from.
        let alone = Index::load_sources(&Sources {
            builtin: Some(builtin.clone()),
            ..Sources::default()
        })
        .unwrap();
        assert_eq!(alone.roots, [builtin.join("abdata")]);
        for root in [&builtin, &package] {
            let _ = std::fs::remove_file(cache_file(root, "package"));
        }
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_packages_bundles_are_scanned_once_and_followed_when_they_change() {
        let dir = std::env::temp_dir().join(format!("renkatsu-vfs-package-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let abdata = dir.join("pack").join("abdata");
        std::fs::create_dir_all(abdata.join("chara")).unwrap();
        // Not real bundles: they are listed all the same, with nothing in them.
        std::fs::write(abdata.join("chara/a.unity3d"), b"a").unwrap();
        std::fs::write(abdata.join("chara/b.unity3d"), b"b").unwrap();
        let cache = dir.join("cache").join("package.bin");
        let first = scan_package_with(&abdata, &cache);
        let mut names: Vec<&String> = first.keys().collect();
        names.sort();
        assert_eq!(names, ["chara/a.unity3d", "chara/b.unity3d"]);
        assert!(cache.is_file());
        let written = std::fs::metadata(&cache).unwrap().modified().unwrap();
        // Nothing changed: the cache answers and is left alone.
        assert_eq!(scan_package_with(&abdata, &cache).len(), 2);
        assert_eq!(std::fs::metadata(&cache).unwrap().modified().unwrap(), written);
        // A file that went is forgotten.
        std::fs::remove_file(abdata.join("chara/b.unity3d")).unwrap();
        assert_eq!(scan_package_with(&abdata, &cache).len(), 1);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_zipmods_manifest_is_read_on_its_own() {
        use std::io::Write;
        let dir = std::env::temp_dir().join(format!("renkatsu-vfs-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("hair.zipmod");
        let mut zip = zip::ZipWriter::new(std::fs::File::create(&path).unwrap());
        let stored = zip::write::SimpleFileOptions::default().compression_method(zip::CompressionMethod::Stored);
        zip.start_file("manifest.xml", stored).unwrap();
        zip.write_all(b"<manifest><guid>some.hair</guid><version>v1.2</version><name>Hair</name></manifest>")
            .unwrap();
        zip.finish().unwrap();
        let info = mod_info(&path).unwrap();
        assert_eq!((info.guid.as_str(), info.version.as_str()), ("some.hair", "v1.2"));
        assert_eq!(Path::new(&info.path), path);
        std::fs::write(dir.join("broken.zipmod"), b"not a zip").unwrap();
        assert!(mod_info(&dir.join("broken.zipmod")).is_none());
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn manifest_shaders_are_read() {
        let xml = r#"<manifest><guid>x</guid><MaterialEditor>
            <Shader Name="xukmi/HairFrontPlus" AssetBundle="chara/xukmi/shaders/vanillaplus.unity3d" Asset="a_HairFrontPlus">
              <Property Name="DetailMask" Type="Texture" />
            </Shader>
            <Shader Name="Queued" AssetBundle="Chara\q.unity3d" RenderQueue="2450" />
            <Shader AssetBundle="no_name.unity3d" />
        </MaterialEditor></manifest>"#;
        let doc = roxmltree::Document::parse(xml).unwrap();
        let got = me_shaders(doc.root_element());
        assert_eq!(got.len(), 2);
        assert_eq!(got[0].name, "xukmi/HairFrontPlus");
        assert_eq!(got[0].bundle, "chara/xukmi/shaders/vanillaplus.unity3d");
        assert_eq!(got[0].asset.as_deref(), Some("a_HairFrontPlus"));
        assert_eq!(got[0].queue, None);
        assert_eq!(got[1].bundle, "chara/q.unity3d");
        assert_eq!(got[1].queue, Some(2450));
    }

    #[test]
    fn png_keys_drop_the_bundle_extension() {
        assert_eq!(
            png_key("Sideloader/mt_eyeline_down_00.unity3d", "Madevil_Mai"),
            "sideloader/mt_eyeline_down_00/madevil_mai"
        );
        assert_eq!(png_key("\\chara\\a.unity3d", "t"), "chara/a/t");
        assert_eq!(png_key("chara/noext", "t"), "chara/noext/t");
    }

    #[test]
    fn csv_list_follows_sideloader_layout() {
        let text = "\u{feff}122\r\n0\r\nAssets/list.bytes\r\nID,Kind,Name,MainAB\r\n501,1,Hair A,chara/a.unity3d\r\n506,1,Hair B,chara/b.unity3d\r\n\r\nignored,after,blank\r\n";
        let l = parse_csv_list(text).unwrap();
        assert_eq!(l.category, 122);
        assert_eq!(l.distribution, 0);
        assert_eq!(l.keys, ["ID", "Kind", "Name", "MainAB"]);
        assert_eq!(l.rows.len(), 2);
        assert_eq!(l.rows[1][2], "Hair B");
    }

    #[test]
    fn studio_sheets_are_csv_files_under_studio_info() {
        assert_eq!(
            studio_sheet("studio/info/masculine/anime_00_6549_65490.csv"),
            Some(("masculine".to_owned(), "anime_00_6549_65490".to_owned()))
        );
        assert_eq!(
            studio_sheet("studio/info/animegroup_x.csv"),
            Some((String::new(), "animegroup_x".to_owned()))
        );
        // The H scenes' lists are animations too.
        assert_eq!(
            studio_sheet("studio/info/x/hanime_00_01_100.csv"),
            Some(("x".to_owned(), "hanime_00_01_100".to_owned()))
        );
        // So are the map lists.
        assert_eq!(
            studio_sheet("studio/info/darksoldier/map_ds_01.csv"),
            Some(("darksoldier".to_owned(), "map_ds_01".to_owned()))
        );
        // Item lists, the hand shapes and files elsewhere are not kept.
        assert_eq!(studio_sheet("studio/info/x/itemlist_00_01.csv"), None);
        assert_eq!(studio_sheet("studio/info/x/handanime_00_00.csv"), None);
        assert_eq!(studio_sheet("list/characustom/anime_00.csv"), None);
        assert_eq!(studio_sheet("studio/info/x/anime_00_1_2.unity3d"), None);
    }

    #[test]
    fn list_text_is_read_in_either_encoding() {
        let wide: Vec<u8> = [0xff, 0xfe]
            .into_iter()
            .chain("1,名前\r\n".encode_utf16().flat_map(u16::to_le_bytes))
            .collect();
        assert_eq!(decode_text(&wide), "1,名前\r\n");
        assert_eq!(decode_text("\u{feff}2,b".as_bytes()), "2,b");
        assert_eq!(
            csv_rows("0,6549,\"Stand, left\",\"say \"\"hi\"\"\"\r\n,,\n"),
            [vec!["0", "6549", "Stand, left", "say \"hi\""], vec!["", "", ""]]
        );
    }

    #[test]
    fn csv_list_rejects_garbage() {
        assert!(parse_csv_list("not a number\n0\npath\nID\n").is_none());
        assert!(parse_csv_list("").is_none());
    }

    #[test]
    fn versions_compare_numerically() {
        assert!(version_key("v1.10") > version_key("v1.9"));
        assert!(version_key("2") > version_key("1.6.5"));
        assert_eq!(version_key("rev21.2"), vec![21, 2]);
        assert!(version_key("") < version_key("0.1"));
    }

    #[test]
    fn paths_are_normalised() {
        assert_eq!(norm("Chara\\Mod\\A.unity3d"), "chara/mod/a.unity3d");
        assert_eq!(norm("/abdata/x"), "abdata/x");
    }
}
