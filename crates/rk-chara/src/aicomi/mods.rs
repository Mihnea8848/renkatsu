// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: GPL-3.0-or-later

//! Items from AiComi's mod archives (`sardines/**/*.stp`), as the SardineTail
//! plugin adds them to the game's lists.
//!
//! An archive is a zip named `<package>-<version>.stp`. A folder below a
//! category's name (`co_top/...`) is an item once the files in it and in the
//! folders above say everything the category asks for (`mod_items.txt`):
//! `values.json` has fields by name, and a picture is named after the field
//! it fills. The folder's path is the item's name in the package.
//!
//! The rows get numbers of their own when they are read, so a card names an
//! item by package and path. The plugin keeps those names in a zip inside
//! the card's picture (`AicomiCard::extension`). Cards from before that have
//! the fixed number an item once had; `hardmig.json` in the archive lists
//! those.

use super::lists::{Lists, Row};
use crate::needed_mods::{self, Needed};
use rayon::prelude::*;
use rk_card::aicomi::{AicomiCard, AicomiCoordinate, AicomiOutfit};
use rk_card::Value;
use serde_json::Value as Json;
use std::borrow::Cow;
use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};
use std::io::{Read, Write};
use std::path::{Path, PathBuf};

/// `ModInfo.MIN_ID`: the first number given to an item of an archive.
const FIRST_ID: i32 = 1_000_000_000;
/// The garments as a card's names have them, in the order of `parts`.
pub const CLOTHES: [&str; 8] = ["top", "bot", "bra", "shorts", "gloves", "panst", "socks", "shoes"];
/// The plugin's file in a card's extension, and the one it wrote before
/// version 4.
const NAMES: [&str; 2] = ["SardineTail/mods.json", "Aicomi.SardineTail/modifications.json"];
/// What a bundle field holds while the item's pictures are loose files.
const NO_BUNDLE: &str = "sardinetail.unity3d";

/// A package's version as .NET's `Version` compares it: parts that are not
/// given come before 0.
type Version = [i32; 4];

fn version(text: &str) -> Option<Version> {
    let mut out = [-1; 4];
    let parts: Vec<&str> = text.trim().split('.').collect();
    if !(2..=4).contains(&parts.len()) {
        return None;
    }
    for (o, p) in out.iter_mut().zip(parts) {
        *o = p.trim().parse().ok().filter(|n| *n >= 0)?;
    }
    Some(out)
}

/// The package and the version an archive's name gives.
pub fn package_of(file: &Path) -> Option<(String, String)> {
    let (package, v) = file.file_stem()?.to_str()?.rsplit_once('-')?;
    version(v)?;
    Some((package.to_owned(), v.trim().to_owned()))
}

/// The archives the game would use: the newest of each package.
pub fn newest(files: Vec<PathBuf>) -> Vec<PathBuf> {
    let mut best: BTreeMap<String, (Option<Version>, PathBuf)> = BTreeMap::new();
    for file in files {
        let Some((package, v)) = package_of(&file) else {
            continue;
        };
        let v = version(&v);
        if best.get(&package).is_none_or(|(have, _)| *have <= v) {
            best.insert(package, (v, file));
        }
    }
    best.into_values().map(|(_, file)| file).collect()
}

#[derive(Clone, Copy, PartialEq)]
enum Kind {
    Text,
    Bundle,
    Asset,
    Image,
}

struct Field {
    name: &'static str,
    key: i32,
    kind: Kind,
    /// The fields that name something in this bundle.
    holds: Vec<&'static str>,
    default: Option<&'static str>,
}

struct Category {
    number: i32,
    name: &'static str,
    fields: Vec<Field>,
}

fn categories() -> &'static [Category] {
    static TABLE: std::sync::OnceLock<Vec<Category>> = std::sync::OnceLock::new();
    TABLE.get_or_init(|| {
        let mut lines = include_str!("mod_items.txt").lines().filter(|l| !l.starts_with('#'));
        let keys: HashMap<&str, i32> = (lines.next().unwrap_or_default().split(' ').skip(1))
            .filter_map(|k| k.split_once('='))
            .filter_map(|(k, n)| Some((k, n.parse().ok()?)))
            .collect();
        let field = |text: &'static str| {
            let (text, default) = match text.split_once('=') {
                Some((t, d)) => (t, Some(d)),
                None => (text, None),
            };
            let (text, holds) = match text.split_once('>') {
                Some((t, h)) => (t, h.split(',').collect()),
                None => (text, Vec::new()),
            };
            let (name, kind) = match text.split_once(':') {
                Some((n, "asset")) => (n, Kind::Asset),
                Some((n, _)) => (n, Kind::Image),
                None if holds.is_empty() => (text, Kind::Text),
                None => (text, Kind::Bundle),
            };
            Field {
                name,
                key: keys[name],
                kind,
                default: default.or((kind == Kind::Bundle).then_some(NO_BUNDLE)),
                holds,
            }
        };
        lines
            .filter_map(|line| {
                let mut words = line.split(' ');
                Some(Category {
                    number: words.next()?.parse().ok()?,
                    name: words.next()?,
                    fields: words.map(field).collect(),
                })
            })
            .collect()
    })
}

/// An item by its package's name and its own.
#[derive(Clone, Debug)]
struct Named {
    package: String,
    item: String,
    version: Version,
}

impl Named {
    /// `ModInfo` as a card has it.
    fn read(v: &Json) -> Option<Self> {
        Some(Self {
            package: v["PkgId"].as_str()?.to_owned(),
            item: v["ModId"].as_str()?.to_owned(),
            version: v["PkgVersion"].as_str().and_then(version).unwrap_or([-1; 4]),
        })
    }
}

/// What one archive says.
#[derive(Default)]
struct Archive {
    file: PathBuf,
    package: String,
    /// Category, name in the package, row.
    items: Vec<(i32, String, Row)>,
    /// The fixed number an item had, by category.
    numbers: Vec<((i32, i32), Named)>,
    /// Names changed since a version.
    renamed: BTreeMap<Version, HashMap<String, String>>,
}

type Given = Vec<(String, String)>;

impl Archive {
    fn read(file: &Path) -> Option<Self> {
        let (package, _) = package_of(file)?;
        let mut zip = zip::ZipArchive::new(std::io::BufReader::new(std::fs::File::open(file).ok()?)).ok()?;
        let names: Vec<String> = zip.file_names().flatten().map(|n| n.into_owned()).collect();
        let mut texts = HashMap::new();
        for name in names.iter().filter(|n| n.to_lowercase().ends_with(".json")) {
            let mut bytes = Vec::new();
            if zip.by_name(name).ok()?.read_to_end(&mut bytes).is_ok() {
                let bytes = bytes.strip_prefix(b"\xef\xbb\xbf").unwrap_or(&bytes);
                if let Ok(json) = serde_json::from_slice::<Json>(bytes) {
                    texts.insert(name.clone(), json);
                }
            }
        }
        Some(Self::of(file, package, &names, &texts))
    }

    fn of(file: &Path, package: String, names: &[String], texts: &HashMap<String, Json>) -> Self {
        let mut out = Self {
            file: file.to_owned(),
            package,
            ..Default::default()
        };
        let files: Vec<Vec<&str>> = names
            .iter()
            .filter(|n| !n.ends_with('/'))
            .map(|n| n.split('/').collect())
            .collect();
        for category in categories() {
            let mut roots: Vec<&str> = Vec::new();
            for f in &files {
                if f.len() > 1 && f[0].eq_ignore_ascii_case(category.name) && !roots.contains(&f[0]) {
                    roots.push(f[0]);
                }
            }
            let all: HashSet<&str> = names.iter().map(String::as_str).collect();
            for root in roots {
                let below: Vec<&[&str]> = files.iter().filter(|f| f[0] == root).map(Vec::as_slice).collect();
                let folder = Folder {
                    file,
                    category,
                    all: &all,
                    texts,
                };
                folder.walk(1, &below, &Vec::new(), &mut out.items);
            }
        }
        for (category, items) in object(texts.get("hardmig.json")) {
            let Some(category) = categories().iter().find(|c| c.name.eq_ignore_ascii_case(category)) else {
                continue;
            };
            for (number, item) in object(Some(items)) {
                let (Ok(number), Some(name)) = (number.parse(), item["ModId"].as_str()) else {
                    continue;
                };
                let named = Named {
                    package: out.package.clone(),
                    item: name.to_owned(),
                    version: item["Version"].as_str().and_then(version).unwrap_or([-1; 4]),
                };
                out.numbers.push(((category.number, number), named));
            }
        }
        for (since, names) in object(texts.get("softmig.json")) {
            let Some(since) = version(since) else { continue };
            let names = object(Some(names)).filter_map(|(a, b)| Some((a.clone(), b.as_str()?.to_owned())));
            out.renamed.insert(since, names.collect());
        }
        out
    }
}

fn object(v: Option<&Json>) -> impl Iterator<Item = (&String, &Json)> {
    v.and_then(Json::as_object).into_iter().flatten()
}

/// The folders of one category in one archive.
struct Folder<'a> {
    file: &'a Path,
    category: &'static Category,
    all: &'a HashSet<&'a str>,
    texts: &'a HashMap<String, Json>,
}

impl Folder<'_> {
    /// Reads the folder that the first `depth` parts of `files` name. What
    /// the folders above say holds here too, unless said anew.
    fn walk(&self, depth: usize, files: &[&[&str]], above: &Given, out: &mut Vec<(i32, String, Row)>) {
        let Some(first) = files.first() else { return };
        let mut given = above.clone();
        for f in files.iter().filter(|f| f.len() == depth + 1) {
            let (path, name) = (f.join("/"), f[depth]);
            if name.eq_ignore_ascii_case("values.json") {
                let values = object(self.texts.get(&path));
                given.extend(values.filter_map(|(k, v)| Some((k.clone(), v.as_str()?.to_owned()))));
            } else if let Some(stem) = name.len().checked_sub(4).and_then(|n| name.get(..n)) {
                let png = name[stem.len()..].eq_ignore_ascii_case(".png");
                let field =
                    (self.category.fields.iter()).find(|x| x.kind == Kind::Image && x.name.eq_ignore_ascii_case(stem));
                if let (true, Some(field)) = (png, field) {
                    given.push((field.name.to_owned(), path));
                }
            }
        }
        let folder = first[..depth].join("/");
        let mut own = given.clone();
        own.push(("Name".to_owned(), first[depth - 1].to_owned()));
        if let Some(row) = self.row(&own) {
            out.push((self.category.number, folder, row));
            return;
        }
        let mut below: Vec<(&str, Vec<&[&str]>)> = Vec::new();
        for f in files.iter().filter(|f| f.len() > depth + 1) {
            match below.iter_mut().find(|(n, _)| *n == f[depth]) {
                Some((_, list)) => list.push(f),
                None => below.push((f[depth], vec![f])),
            }
        }
        for (_, files) in below {
            self.walk(depth + 1, &files, &given, out);
        }
    }

    /// The row, when nothing it needs is missing.
    fn row(&self, given: &Given) -> Option<Row> {
        let mut said: HashMap<&str, &str> = HashMap::new();
        for field in &self.category.fields {
            let value = given.iter().rev().find(|(k, _)| k.eq_ignore_ascii_case(field.name));
            let value = value.map(|(_, v)| v.trim()).or(field.default)?;
            said.insert(field.name, if value.is_empty() { "0" } else { value });
        }
        let mut row = Row::default();
        for field in &self.category.fields {
            let value = said[field.name];
            // A file of the archive is asked for by the archive's name too,
            // as two mods can have a file of the same name.
            let own = field.kind == Kind::Bundle || field.kind == Kind::Image;
            let value = match own && self.all.contains(value) {
                true => rk_vfs::in_archive(self.file, value),
                false => value.to_owned(),
            };
            row.values.insert(field.key, value);
        }
        debug_assert!(self
            .category
            .fields
            .iter()
            .all(|f| f.holds.iter().all(|h| said.contains_key(h))));
        Some(row)
    }
}

/// Whether a loose picture repeats (`CategoryExtension.WrapMode`): its name
/// can say so, else its category does.
pub fn repeats(name: &str) -> bool {
    let path = name.split_once(".stp:").map_or(name, |(_, p)| p);
    let file = path.rsplit('/').next().unwrap_or(path);
    if file.starts_with("Repeat") {
        return true;
    }
    const REPEATING: [&str; 15] = [
        "bo_body",
        "bo_head",
        "co_bra",
        "co_top",
        "co_bot",
        "co_gloves",
        "co_shorts",
        "co_panst",
        "co_shoes",
        "co_socks",
        "mt_body_detail",
        "mt_face_detail",
        "mt_pattern",
        "mt_sunburn",
        "mt_eyeshadow",
    ];
    let folder = path.split('/').next().unwrap_or("");
    !file.starts_with("Clamp") && REPEATING.contains(&folder)
}

struct Package {
    file: PathBuf,
    ids: HashMap<String, i32>,
    renamed: BTreeMap<Version, HashMap<String, String>>,
}

/// The items of every archive, by name.
#[derive(Default)]
pub struct ModItems {
    packages: HashMap<String, Package>,
    numbers: HashMap<(i32, i32), Named>,
}

impl ModItems {
    /// Reads the archives and adds their rows to `lists`.
    pub fn read(files: &[PathBuf], lists: &mut Lists) -> Self {
        let archives: Vec<Option<Archive>> = files.par_iter().map(|f| Archive::read(f)).collect();
        Self::of(archives.into_iter().flatten(), lists)
    }

    fn of(archives: impl Iterator<Item = Archive>, lists: &mut Lists) -> Self {
        let mut out = Self::default();
        let mut next: HashMap<i32, i32> = HashMap::new();
        for archive in archives {
            let mut ids = HashMap::new();
            for (category, name, mut row) in archive.items {
                let id = next.entry(category).or_insert(FIRST_ID);
                row.values.insert(super::lists::key::ID, id.to_string());
                lists.categories.entry(category).or_default().insert(*id, row);
                ids.insert(name, *id);
                *id += 1;
            }
            out.numbers.extend(archive.numbers);
            let (file, renamed) = (archive.file, archive.renamed);
            out.packages.insert(archive.package, Package { file, ids, renamed });
        }
        out
    }

    /// The item the card means with `id` and the name its extension has for
    /// it; `None` for one of the game's own.
    fn named(&self, category: i32, id: i32, named: &Json) -> Option<Named> {
        let old = self.numbers.get(&(category, id)).cloned();
        old.or_else(|| Named::read(named))
    }

    /// The number of the item's row (`ModPackage.ToId`).
    fn id(&self, named: &Named) -> Result<i32, String> {
        let Some(package) = self.packages.get(&named.package) else {
            return Err(format!("the mod {} is not installed", named.package));
        };
        let mut item = named.item.as_str();
        for (since, names) in &package.renamed {
            if *since > named.version {
                item = names.get(item).map_or(item, String::as_str);
            }
        }
        let found = package.ids.get(item).copied();
        found.ok_or_else(|| format!("the mod {} has no {item}", named.package))
    }

    /// The card with the numbers of its rows in place of the ones it was
    /// saved with, and what is missing for it.
    pub fn resolve<'a>(&self, card: &'a AicomiCard) -> (Cow<'a, AicomiCard>, Vec<String>) {
        let (card, swap) = self.swap(card);
        (card, swap.missing)
    }

    /// The same for an outfit file, without what is missing.
    pub fn resolve_outfit(&self, file: &AicomiOutfit) -> AicomiCoordinate {
        self.swap_outfit(file).0
    }

    pub fn needed_by_outfit(&self, file: &AicomiOutfit) -> Needed {
        self.files_of(self.swap_outfit(file).1.packages)
    }

    fn swap_outfit(&self, file: &AicomiOutfit) -> (AicomiCoordinate, Swap<'_>) {
        let mut swap = Swap::new(self);
        let mut coordinate = file.coordinate.clone();
        swap.outfit(&mut coordinate, &outfit_names(file.extension.as_deref(), None));
        (coordinate, swap)
    }

    /// The archives the card's items come from.
    pub fn needed(&self, card: &AicomiCard) -> Needed {
        self.files_of(self.swap(card).1.packages)
    }

    fn files_of(&self, packages: BTreeSet<String>) -> Needed {
        let mut out = Needed::default();
        for package in packages {
            match self.packages.get(&package).and_then(|p| needed_mods::read(&p.file)) {
                Some(file) => out.mods.push(file),
                None => out.missing.push(package),
            }
        }
        out
    }

    fn swap<'a>(&self, card: &'a AicomiCard) -> (Cow<'a, AicomiCard>, Swap<'_>) {
        let mut swap = Swap::new(self);
        let names = card.extension.as_deref().and_then(card_names).unwrap_or(Json::Null);
        if names.is_null() && self.numbers.is_empty() {
            return (Cow::Borrowed(card), swap);
        }
        let mut card = card.clone();
        swap.card(&mut card, &names);
        (Cow::Owned(card), swap)
    }
}

/// The names in a card's or an outfit file's extension.
fn card_names(extension: &[u8]) -> Option<Json> {
    let mut zip = zip::ZipArchive::new(std::io::Cursor::new(extension)).ok()?;
    let files: Vec<String> = zip.file_names().flatten().map(|n| n.into_owned()).collect();
    NAMES.iter().find_map(|want| {
        let name = files.iter().find(|f| f.replace('\\', "/") == *want)?;
        let mut text = Vec::new();
        zip.by_name(name).ok()?.read_to_end(&mut text).ok()?;
        serde_json::from_slice(&text).ok()
    })
}

/// One outfit's names among a card's. The older file has them by name.
fn names_of_outfit(names: &Json, outfit: usize) -> &Json {
    const OUTFITS: [&str; 4] = ["Formal", "Casual", "Swimsuit", "Fest"];
    match &names["Coordinates"][outfit.to_string()] {
        Json::Null => &names["Coordinates"][OUTFITS.get(outfit).copied().unwrap_or("")],
        found => found,
    }
}

/// The names of the outfit with that number in a card's extension, or the
/// ones in an outfit file's.
pub fn outfit_names(extension: Option<&[u8]>, outfit: Option<usize>) -> Json {
    let names = extension.and_then(card_names).unwrap_or(Json::Null);
    match outfit {
        Some(n) => names_of_outfit(&names, n).clone(),
        None => names,
    }
}

/// Gives one of the card's outfits these names.
pub fn set_outfit_names(card: &mut AicomiCard, outfit: usize, new: Json) {
    let old = card.extension.as_deref().and_then(card_names).unwrap_or(Json::Null);
    let mut names = old.clone();
    names["Coordinates"] = (0..card.coordinates.len())
        .map(|n| (n.to_string(), names_of_outfit(&old, n).clone()))
        .collect();
    names["Coordinates"][outfit.to_string()] = new;
    card.extension = Some(packed_names(&names));
}

/// An extension with these names.
pub fn packed_names(names: &Json) -> Vec<u8> {
    let mut zip = zip::ZipWriter::new(std::io::Cursor::new(Vec::new()));
    let written = zip
        .start_file(NAMES[0], zip::write::SimpleFileOptions::default())
        .and_then(|()| Ok(zip.write_all(names.to_string().as_bytes())?))
        .and_then(|()| zip.finish());
    written.expect("a zip in memory is written").into_inner()
}

fn field<'a>(v: &'a mut Value, key: &str) -> Option<&'a mut Value> {
    match v {
        Value::Map(m) => m.iter_mut().find(|(k, _)| k.as_str() == Some(key)).map(|(_, v)| v),
        _ => None,
    }
}

/// The members of the array under `key`, with their places.
fn members<'a>(v: &'a mut Value, key: &str) -> impl Iterator<Item = (usize, &'a mut Value)> {
    let list = field(v, key).and_then(|v| match v {
        Value::Array(a) => Some(a),
        _ => None,
    });
    list.into_iter().flatten().enumerate()
}

struct Swap<'a> {
    items: &'a ModItems,
    missing: Vec<String>,
    /// The packages of every item named, installed or not.
    packages: BTreeSet<String>,
}

impl<'a> Swap<'a> {
    fn new(items: &'a ModItems) -> Self {
        Self {
            items,
            missing: Vec::new(),
            packages: BTreeSet::new(),
        }
    }

    /// Replaces the number under `key`.
    fn put(&mut self, v: &mut Value, key: &str, category: i32, named: &Json) {
        let Some(slot) = field(v, key) else { return };
        let Some(id) = slot.as_i64().and_then(|n| i32::try_from(n).ok()) else {
            return;
        };
        let Some(named) = self.items.named(category, id, named) else {
            return;
        };
        self.packages.insert(named.package.clone());
        match self.items.id(&named) {
            Ok(new) => *slot = new.into(),
            Err(why) if !self.missing.contains(&why) => self.missing.push(why),
            Err(_) => {}
        }
    }

    fn card(&mut self, card: &mut AicomiCard, names: &Json) {
        self.put(&mut card.graphic, "RampID", 432, &names["Graphic"]);
        let (body, face) = (&names["Body"], &names["Face"]);
        for (key, category, name) in [
            ("detailId", 420, "Detail"),
            ("sunburnId", 422, "Sunburn"),
            ("nipId", 423, "Nip"),
            ("underhairId", 424, "Underhair"),
        ] {
            self.put(&mut card.body, key, category, &body[name]);
        }
        for (key, category, name) in [
            ("headId", 100, "Head"),
            ("detailId", 400, "Detail"),
            ("noseId", 414, "Nose"),
            ("lipLineId", 404, "LipLine"),
            ("eyebrowId", 406, "Eyebrows"),
            ("eyelidId", 418, "Eyelid"),
            ("eyelineDownId", 413, "EyelineDown"),
            ("eyelineUpId", 412, "EyelineUp"),
            ("whiteId", 407, "EyeWhite"),
        ] {
            self.put(&mut card.face, key, category, &face[name]);
        }
        if let Some(mole) = field(&mut card.face, "moleInfo") {
            self.put(mole, "ID", 415, &face["Mole"]);
            self.put(mole, "layoutID", 8, &face["MoleLayout"]);
        }
        for (i, eye) in members(&mut card.face, "pupil") {
            let names = &face["Eyes"][i.to_string()];
            self.put(eye, "id", 408, &names["Eye"]);
            self.put(eye, "overId", 417, &names["Pupil"]);
            self.put(eye, "gradMaskId", 409, &names["Gradation"]);
            for (n, light) in members(eye, "highlightInfos") {
                self.put(light, "id", 410, &names["Highlights"][n.to_string()]);
            }
        }
        for (i, outfit) in card.coordinates.iter_mut().enumerate() {
            self.outfit(outfit, names_of_outfit(names, i));
        }
    }

    fn outfit(&mut self, outfit: &mut AicomiCoordinate, names: &Json) {
        const HAIR: [&str; 4] = ["back", "front", "side", "option"];
        for (slot, part) in members(&mut outfit.clothes, "parts").take(CLOTHES.len()) {
            let names = &names["Clothes"][CLOTHES[slot]];
            self.put(part, "id", super::lists::category::CLOTHES[slot], &names["Part"]);
            self.paints(part, 421, None, names);
            for (n, color) in members(part, "colorInfo") {
                if let Some(pattern) = field(color, "patternInfo") {
                    self.put(pattern, "pattern", 430, &names["Patterns"][n.to_string()]);
                }
            }
        }
        for (slot, part) in members(&mut outfit.accessory, "parts") {
            let names = &names["Accessories"][slot.to_string()];
            let category = field(part, "type").and_then(|v| v.as_i64()).unwrap_or(0) as i32;
            self.put(part, "id", category, &names["Part"]);
            for (n, color) in members(part, "colorInfo") {
                self.put(color, "pattern", 430, &names["Patterns"][n.to_string()]);
            }
        }
        let hair = &names["Hairs"];
        self.put(&mut outfit.hair, "glossId", 433, &hair["HairGloss"]);
        for (slot, part) in members(&mut outfit.hair, "parts").take(HAIR.len()) {
            self.put(part, "id", 101 + slot as i32, &hair["Hairs"][HAIR[slot]]);
            let id = field(part, "id").cloned();
            if let (Some(bundle), Some(id)) = (field(part, "bundleId"), id) {
                *bundle = id;
            }
        }
        let face = &names["FaceMakeup"];
        self.put(&mut outfit.face_makeup, "eyeshadowId", 401, &face["Eyeshadow"]);
        self.put(&mut outfit.face_makeup, "cheekId", 402, &face["Cheek"]);
        self.put(&mut outfit.face_makeup, "lipId", 403, &face["Lip"]);
        self.paints(&mut outfit.face_makeup, 405, Some(7), face);
        let body = &names["BodyMakeup"];
        for (key, category, name) in [("nailInfo", 425, "Nail"), ("nailLegInfo", 426, "NailLeg")] {
            if let Some(nail) = field(&mut outfit.body_makeup, key) {
                self.put(nail, "ID", category, &body[name]);
            }
        }
        self.paints(&mut outfit.body_makeup, 421, Some(3), body);
    }

    /// Paint layers, and the list of where one can go.
    fn paints(&mut self, of: &mut Value, category: i32, layouts: Option<i32>, names: &Json) {
        for (n, paint) in members(of, "paintInfos") {
            self.put(paint, "ID", category, &names["Paints"][n.to_string()]);
            if let Some(layouts) = layouts {
                self.put(paint, "layoutID", layouts, &names["Layouts"][n.to_string()]);
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::super::lists::key;
    use super::*;

    fn archive(file: &str, files: &[(&str, &str)]) -> Archive {
        let names: Vec<String> = files.iter().map(|(n, _)| n.to_string()).collect();
        let texts = files
            .iter()
            .filter_map(|(n, t)| Some((n.to_string(), serde_json::from_str(t).ok()?)))
            .collect();
        let file = Path::new(file);
        Archive::of(file, package_of(file).unwrap().0, &names, &texts)
    }

    fn ribbon() -> Archive {
        archive(
            "/mods/my-ribbons-1.2.0.stp",
            &[
                ("chara/ribbon.unity3d", ""),
                (
                    "ao_hair/values.json",
                    r#"{"MainAB":"chara/ribbon.unity3d","Parent":"a_n_hair_pony"}"#,
                ),
                ("ao_hair/Small/values.json", r#"{"MainData":"p_small"}"#),
                (
                    "ao_hair/Large/values.json",
                    r#"{"MainData":"p_large","Parent":"a_n_hair_pin"}"#,
                ),
                ("mt_eyebrow/1/EyebrowTex.png", ""),
                ("mt_eyebrow/2/ThumbTex.png", ""),
                (
                    "hardmig.json",
                    r#"{"ao_hair":{"900":{"ModId":"ao_hair/Small","Version":"0.0.0"}}}"#,
                ),
                ("softmig.json", r#"{"1.1.0":{"ao_hair/Tiny":"ao_hair/Small"}}"#),
            ],
        )
    }

    fn read(archive: Archive) -> (ModItems, Lists) {
        let mut lists = Lists::default();
        let items = ModItems::of([archive].into_iter(), &mut lists);
        (items, lists)
    }

    #[test]
    fn a_folder_is_an_item_once_everything_is_said() {
        let (items, lists) = read(ribbon());
        let ids = &items.packages["my-ribbons"].ids;
        // Two ribbons, one eyebrow; the folder with only a thumbnail is none.
        assert_eq!(ids.len(), 3);
        let small = lists.get(121, ids["ao_hair/Small"]).unwrap();
        assert_eq!(small.get(key::MAIN_DATA), Some("p_small"));
        assert_eq!(
            small.get(key::MAIN_AB),
            Some("my-ribbons-1.2.0.stp:chara/ribbon.unity3d")
        );
        assert_eq!(small.get(key::PARENT), Some("a_n_hair_pony"));
        let large = lists.get(121, ids["ao_hair/Large"]).unwrap();
        assert_eq!(large.get(key::PARENT), Some("a_n_hair_pin"));
        assert_eq!(large.get(key::NAME), Some("Large"));
    }

    #[test]
    fn a_loose_picture_is_named_with_its_archive() {
        let (items, lists) = read(ribbon());
        let brow = lists
            .get(406, items.packages["my-ribbons"].ids["mt_eyebrow/1"])
            .unwrap();
        let picture = brow.get(11).unwrap();
        assert_eq!(picture, "my-ribbons-1.2.0.stp:mt_eyebrow/1/EyebrowTex.png");
        assert!(brow.get(key::MAIN_AB).is_some());
        assert!(!repeats(picture));
        assert!(repeats("a-1.0.stp:mt_pattern/dots/MainTex.png"));
    }

    #[test]
    fn a_card_means_an_item_by_name_or_by_its_old_number() {
        let (items, _) = read(ribbon());
        let small = items.packages["my-ribbons"].ids["ao_hair/Small"];
        let by = |id, text: &str| {
            let named = items.named(121, id, &serde_json::from_str(text).unwrap());
            named.map_or(Ok(id), |named| items.id(&named))
        };
        assert_eq!(by(900, "null"), Ok(small));
        assert_eq!(by(12, "null"), Ok(12));
        let named = r#"{"PkgId":"my-ribbons","ModId":"ao_hair/Small","PkgVersion":"1.2.0"}"#;
        assert_eq!(by(1_000_000_007, named), Ok(small));
        let before = r#"{"PkgId":"my-ribbons","ModId":"ao_hair/Tiny","PkgVersion":"1.0.0"}"#;
        assert_eq!(by(1_000_000_007, before), Ok(small));
        assert!(by(1_000_000_007, r#"{"PkgId":"other","ModId":"ao_hair/x"}"#).is_err());
    }

    #[test]
    fn a_card_needs_the_archives_of_the_items_it_names() {
        let dir = std::env::temp_dir().join(format!("rk-needed-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let file = dir.join("my-ribbons-1.2.0.stp");
        std::fs::write(&file, b"four").unwrap();
        let (mut items, _) = read(ribbon());
        items.packages.get_mut("my-ribbons").unwrap().file = file.clone();
        let mut swap = Swap::new(&items);
        let named = |package: &str| serde_json::json!({"PkgId": package, "ModId": "x", "PkgVersion": "1.0"});
        let mut part = Value::Map(vec![("id".into(), 5.into())]);
        for names in [named("my-ribbons"), named("gone"), Json::Null] {
            swap.put(&mut part, "id", 122, &names);
        }
        let needed = items.files_of(swap.packages);
        std::fs::remove_dir_all(&dir).unwrap();
        assert_eq!(needed.missing, ["gone"]);
        let [found] = &needed.mods[..] else {
            panic!("one archive is needed, not {}", needed.mods.len())
        };
        assert_eq!((&found.path, found.size), (&file, 4));
        assert_eq!((found.guid.as_str(), found.version.as_str()), ("my-ribbons", "1.2.0"));
    }

    #[test]
    fn the_newest_archive_of_a_package_counts() {
        let files = ["a-1.0.0.stp", "a-1.10.0.stp", "a-1.9.stp", "b- 2.0.0.stp", "none.stp"];
        let got = newest(files.iter().map(PathBuf::from).collect());
        assert_eq!(got, [PathBuf::from("a-1.10.0.stp"), PathBuf::from("b- 2.0.0.stp")]);
    }
}
