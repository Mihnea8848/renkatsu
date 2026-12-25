// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Times of day: what the map, its lights, the effects and the background
//! sound are like at dusk, at night or in a storm.
//!
//! One holds only the values it changes. The project has one file for each
//! in `Times of Day`, named as the time is in the story's clock, and a
//! scene can have changes of its own for the same time, which go over the
//! project's. A weather or an event is the same in a file of its own, over
//! the time that shows, and can have other values at some of the times.
//! Values are kept by the names they have in a scene's file, so
//! that both files read alike and a new value needs no code here but its
//! name in `GROUPS`.

use std::collections::{BTreeMap, HashSet};
use std::path::{Path, PathBuf};

use anyhow::{Context, Result};
use rk_script::sound::Sounds;
use serde::{Deserialize, Serialize};
use toml::{Table, Value};

use crate::project::{self, Project};
use crate::scene::{Content, Document, Effect, MapTime, Object, ObjectId, Scene};
use crate::scene_keys;
use crate::sequence::Sequence;
use crate::state::Playback;
use crate::story_sound::{Background, StorySound};

pub const EXTENSION: &str = "rkdaytime";

const FORMAT: u32 = 1;

/// Whether an effect or a light is on: its object's eye, not one of its
/// values.
const ON: &str = "on";
/// The row for it where values are listed.
pub const SHOWN: &str = "Shown";

/// In place of a value a scene may leave out: a fog without a colour of its
/// own has the map's.
pub const NONE: &str = "none";

/// A value a time of day can change, and the rows of Properties that show
/// it.
type Field = (&'static str, &'static [&'static str]);

/// The values a time of day can change, by the group they are in: the map,
/// and each effect by its type.
const GROUPS: [(&str, &[Field]); 7] = [
    (
        MAP,
        &[
            ("time", &["Map light"]),
            ("light_intensity", &["Light intensity"]),
            ("filter_decay", &["Filter decay"]),
            ("sun", &["Sun heading", "Sun elevation"]),
        ],
    ),
    (
        "color_filter",
        &[(ON, &[]), ("filter", &["Filter"]), ("blend", &["Blend"])],
    ),
    (
        "bloom",
        &[
            (ON, &[]),
            ("intensity", &["Intensity"]),
            ("threshold", &["Threshold"]),
            ("spread", &["Spread"]),
        ],
    ),
    (
        "ambient_occlusion",
        &[(ON, &[]), ("intensity", &["Intensity"]), ("radius", &["Radius"])],
    ),
    (
        "vignette",
        &[(ON, &[]), ("intensity", &["Intensity"]), ("blur", &["Blur"])],
    ),
    (
        "fog",
        &[
            (ON, &[]),
            ("color", &["Colour"]),
            ("height", &["Height", "Mist height"]),
            ("start_distance", &["Start distance"]),
            ("visibility", &["Visibility"]),
            ("mist", &["Ground mist", "Mist visibility"]),
        ],
    ),
    (
        "sun_shafts",
        &[
            (ON, &[]),
            ("threshold", &["Sky brightness"]),
            ("color", &["Ray colour"]),
        ],
    ),
];
pub const MAP: &str = "map";
const LIGHT: &[Field] = &[(ON, &[]), ("color", &["Colour"]), ("intensity", &["Intensity"])];

/// What a set of changes is for. One of each shows at once, each over those
/// before it.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Category {
    #[default]
    Time,
    Weather,
    Event,
}

impl Category {
    pub const ALL: [Category; 3] = [Category::Time, Category::Weather, Category::Event];

    /// How the studio's words have it.
    pub fn word(self) -> &'static str {
        match self {
            Category::Time => "time",
            Category::Weather => "weather",
            Category::Event => "event",
        }
    }
}

/// What a time of day changes.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Changes {
    /// None in a file that does not say: see `Daytimes::category`.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub category: Option<Category>,
    /// The colour the time is shown in, as `#rrggbb`. It changes nothing.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub color: Option<String>,
    #[serde(skip_serializing_if = "Sound::is_default")]
    pub sound: Sound,
    /// A scene's lights, by their object's number.
    #[serde(skip_serializing_if = "BTreeMap::is_empty")]
    pub lights: BTreeMap<String, Table>,
    /// What a weather or an event changes only at some times, by their names.
    #[serde(skip_serializing_if = "BTreeMap::is_empty")]
    pub at: BTreeMap<String, Changes>,
    #[serde(flatten)]
    pub groups: BTreeMap<String, Table>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Sound {
    /// A sound file of the project that plays over and over, such as
    /// crickets; empty for silence where the project has one.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub background: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub volume: Option<f32>,
}

impl Sound {
    fn is_default(&self) -> bool {
        *self == Sound::default()
    }

    /// The background sound of several layers, the last the strongest.
    pub fn of(layers: &[&Changes]) -> Option<(String, f32)> {
        let last = |get: fn(&Sound) -> Option<String>| layers.iter().rev().find_map(|c| get(&c.sound));
        let file = last(|s| s.background.clone()).filter(|f| !f.is_empty())?;
        let volume = layers.iter().rev().find_map(|c| c.sound.volume).unwrap_or(1.0);
        Some((file, volume.clamp(0.0, 1.0)))
    }
}

impl Changes {
    /// Puts the values on a scene. An effect the scene lacks is added, and
    /// its object's id given back. `wrong` gets what does not fit, as in a
    /// file edited by hand.
    pub fn apply(&self, scene: &mut Scene, wrong: &mut Vec<String>) -> Vec<ObjectId> {
        let mut added = Vec::new();
        for (group, values) in &self.groups {
            let Some((_, fields)) = GROUPS.iter().find(|g| g.0 == group) else {
                wrong.push(format!("a time of day has no part '{group}'"));
                continue;
            };
            let mut ids: Vec<ObjectId> = scene
                .objects()
                .iter()
                .filter(|o| group_of(&o.content) == Some(group))
                .map(|o| o.id)
                .collect();
            if ids.is_empty() && values.get(ON) != Some(&Value::Boolean(false)) {
                if let Some(effect) = Effect::all().into_iter().find(|e| effect_type(e) == group) {
                    ids.push(scene.add(effect.label(), Content::Effect { effect }, None));
                    added.extend(&ids);
                }
            }
            for id in ids {
                if let Some(object) = scene.get_mut(id) {
                    change(object, group, values, fields, wrong);
                }
            }
        }
        for (id, values) in &self.lights {
            let light = id.parse().ok().and_then(|id| scene.get_mut(ObjectId(id)));
            if let Some(light) = light.filter(|o| matches!(o.content, Content::Light { .. })) {
                change(light, "light", values, LIGHT, wrong);
            }
        }
        added
    }

    /// What it has for an object.
    fn values(&self, object: &Object) -> Option<&Table> {
        match object.content {
            Content::Light { .. } => self.lights.get(&object.id.0.to_string()),
            _ => self.groups.get(group_of(&object.content)?),
        }
    }

    fn values_mut(&mut self, object: &Object) -> Option<&mut Table> {
        Some(match object.content {
            Content::Light { .. } => self.lights.entry(object.id.0.to_string()).or_default(),
            _ => self.groups.entry(group_of(&object.content)?.to_owned()).or_default(),
        })
    }

    /// The values of a group that it has, by the rows that show them.
    pub fn rows(&self, group: &str) -> Vec<&'static str> {
        let Some(values) = self.groups.get(group) else {
            return Vec::new();
        };
        let set = fields(group).iter().filter(|(field, _)| values.contains_key(*field));
        set.flat_map(rows_of).copied().collect()
    }

    /// Takes over what an edit of a group's sample changed of the values it
    /// has.
    pub fn edited(&mut self, group: &str, before: &Object, after: &Object) {
        let tables = [before, after].map(|o| Table::try_from(&o.content));
        let [Ok(old), Ok(new)] = tables else { return };
        for (field, held) in self.groups.get_mut(group).into_iter().flatten() {
            let value = value_of(after, &new, field);
            if value != value_of(before, &old, field) {
                *held = value;
            }
        }
    }

    /// Gives it the value a row shows, as the sample has it.
    pub fn put(&mut self, group: &str, row: &str, sample: &Object) {
        let Ok(table) = Table::try_from(&sample.content) else {
            return;
        };
        if let Some((field, _)) = fields(group).iter().find(|f| rows_of(f).contains(&row)) {
            self.set(group, field, value_of(sample, &table, field));
        }
    }

    fn set(&mut self, group: &str, field: &str, value: Value) {
        let values = self.groups.entry(group.to_owned()).or_default();
        values.insert(field.to_owned(), value);
    }

    /// Takes the value a row shows back out.
    pub fn remove(&mut self, group: &str, row: &str) {
        let field = fields(group).iter().find(|f| rows_of(f).contains(&row));
        if let (Some((field, _)), Some(values)) = (field, self.groups.get_mut(group)) {
            values.remove(*field);
        }
    }

    /// An object of a group with these values, over those the scene has:
    /// what an effect is like that the scene lacks is as a new one.
    pub fn sample(&self, scene: &Scene, group: &str) -> Option<Object> {
        let known = scene.objects().iter().find(|o| group_of(&o.content) == Some(group));
        let mut object = known.cloned().or_else(|| {
            let content = match group {
                MAP => Content::map(Default::default(), MapTime::Day),
                _ => Content::Effect {
                    effect: Effect::all().into_iter().find(|e| effect_type(e) == group)?,
                },
            };
            let mut new = Scene::new();
            let id = new.add("", content, None);
            new.get(id).cloned()
        })?;
        if let Some(values) = self.groups.get(group) {
            change(&mut object, group, values, fields(group), &mut Vec::new());
        }
        Some(object)
    }

    fn tidy(&mut self) {
        self.groups.retain(|_, set| !set.is_empty());
        self.lights.retain(|_, set| !set.is_empty());
        self.at.retain(|_, changes| {
            changes.tidy();
            *changes != Changes::default()
        });
    }

    /// How many values it sets, those for only one of the times aside.
    pub fn count(&self) -> usize {
        let tables = self.groups.values().chain(self.lights.values());
        let sound = [self.sound.background.is_some(), self.sound.volume.is_some()];
        tables.map(Table::len).sum::<usize>() + sound.into_iter().filter(|s| *s).count()
    }

    /// The part for one of the times, or for all day.
    pub fn part_mut(&mut self, at: Option<&str>) -> &mut Changes {
        match at {
            Some(time) => entry(&mut self.at, time),
            None => self,
        }
    }

    pub fn part(&self, at: Option<&str>) -> Option<&Changes> {
        at.map_or(Some(self), |time| find(&self.at, time))
    }

    fn sets(&self, object: &Object, field: &str) -> bool {
        self.values(object).is_some_and(|v| v.contains_key(field))
    }

    /// The colour it gives the fog, as bytes.
    pub fn fog_colour(&self) -> Option<[u8; 3]> {
        let color: [f32; 3] = self.groups.get("fog")?.get("color")?.clone().try_into().ok()?;
        Some(crate::widgets::to_bytes(color))
    }

    /// The light it gives the map.
    pub fn map_time(&self) -> Option<MapTime> {
        self.groups.get(MAP)?.get("time")?.clone().try_into().ok()
    }

    /// Follows a sound file that moved, as `Scene::retarget`.
    pub fn retarget(&mut self, to: &dyn Fn(&str) -> Option<String>) -> bool {
        let new = self.sound.background.as_deref().and_then(to);
        let moved = new.is_some();
        self.sound.background = new.or(self.sound.background.take());
        self.at.values_mut().fold(moved, |moved, c| c.retarget(to) || moved)
    }
}

/// The groups of values all scenes can have changed, with their names.
pub fn groups() -> impl Iterator<Item = (&'static str, &'static str)> {
    GROUPS.iter().map(|(group, _)| {
        let effect = Effect::all().into_iter().find(|e| effect_type(e) == *group);
        (*group, effect.map_or("Map", |e| e.label()))
    })
}

/// The first row of every value of a group.
pub fn values_of(group: &str) -> impl Iterator<Item = &'static str> {
    fields(group).iter().map(|f| rows_of(f)[0])
}

fn fields(group: &str) -> &'static [Field] {
    GROUPS.iter().find(|g| g.0 == group).map_or(&[], |g| g.1)
}

/// The rows that show a value. The eye of an object has none in Properties.
fn rows_of((field, rows): &Field) -> &'static [&'static str] {
    match *field {
        ON => &[SHOWN],
        _ => rows,
    }
}

fn effect_type(effect: &Effect) -> &'static str {
    match effect {
        Effect::ColorFilter { .. } => "color_filter",
        Effect::Bloom { .. } => "bloom",
        Effect::AmbientOcclusion { .. } => "ambient_occlusion",
        Effect::Vignette { .. } => "vignette",
        Effect::Fog { .. } => "fog",
        Effect::DepthOfField { .. } => "depth_of_field",
        Effect::SunShafts { .. } => "sun_shafts",
    }
}

fn group_of(content: &Content) -> Option<&'static str> {
    match content {
        Content::Map { .. } => Some(MAP),
        Content::Effect { effect } => Some(effect_type(effect)),
        _ => None,
    }
}

/// What of an object a time of day can change; None for nothing.
fn fields_of(object: &Object) -> Option<&'static [Field]> {
    if matches!(object.content, Content::Light { .. }) {
        return Some(LIGHT);
    }
    let group = group_of(&object.content)?;
    GROUPS.iter().find(|g| g.0 == group).map(|g| g.1)
}

/// The value of an object that a row of Properties shows.
fn field_of(object: &Object, row: &str) -> Option<&'static str> {
    let field = fields_of(object)?.iter().find(|f| rows_of(f).contains(&row));
    field.map(|(field, _)| *field)
}

/// The rows of an object whose values a time of day can change.
#[cfg(test)]
pub fn rows_for(object: &Object) -> Vec<&'static str> {
    let fields = fields_of(object).unwrap_or_default();
    fields.iter().flat_map(rows_of).copied().collect()
}

/// Whether a time of day can change something of an object.
pub fn can_change(object: &Object) -> bool {
    fields_of(object).is_some()
}

fn change(object: &mut Object, group: &str, values: &Table, fields: &[Field], wrong: &mut Vec<String>) {
    for (field, value) in values {
        if !fields.iter().any(|(name, _)| name == field) {
            wrong.push(format!("{group} has no value '{field}' a time of day can change"));
        } else if let (ON, Some(on)) = (field.as_str(), value.as_bool()) {
            object.visible = on;
        } else if let Some(content) = with(&object.content, field, value) {
            object.content = content;
        } else {
            wrong.push(format!("{group}: {field} can not be {value}"));
        }
    }
}

/// An object's value as the files have it.
fn value_of(object: &Object, content: &Table, field: &str) -> Value {
    if field == ON {
        return Value::Boolean(object.visible);
    }
    let values = content.get("effect").and_then(Value::as_table).unwrap_or(content);
    values.get(field).cloned().map_or(Value::from(NONE), short)
}

/// A number as short as the scene's file has it: 0.9, not
/// 0.8999999761581421.
pub fn short(value: Value) -> Value {
    match value {
        Value::Float(f) => Value::Float((f as f32).to_string().parse().unwrap_or(f)),
        Value::Array(all) => Value::Array(all.into_iter().map(short).collect()),
        other => other,
    }
}

/// Takes what an edit from `before` to `edited` changed of a time's values
/// out of `edited`, which gets them back as the scene has them, `made`.
/// What the Timeline moves stays an edit of the scene, for its keys.
fn split(sequence: &Sequence, made: &Object, before: &Object, edited: &mut Object) -> Table {
    let mut taken = Table::new();
    let tables = [made, before, &*edited].map(|o| Table::try_from(&o.content));
    let (Some(fields), [Ok(made_values), Ok(before_values), Ok(edited_values)]) = (fields_of(made), tables) else {
        return taken;
    };
    for (field, _) in fields {
        if scene_keys::has_field(sequence, made, field) {
            continue;
        }
        let value = value_of(edited, &edited_values, field);
        if value != value_of(before, &before_values, field) {
            taken.insert((*field).to_owned(), value);
        }
        if *field == ON {
            edited.visible = made.visible;
        } else if let Some(content) = with(&edited.content, field, &value_of(made, &made_values, field)) {
            edited.content = content;
        }
    }
    taken
}

/// The content with one of its values replaced, or None if it does not fit.
fn with(content: &Content, field: &str, value: &Value) -> Option<Content> {
    if field == ON {
        return None;
    }
    let mut table = Table::try_from(content).ok()?;
    let values = match content {
        Content::Effect { .. } => table.get_mut("effect")?.as_table_mut()?,
        _ => &mut table,
    };
    if value.as_str() == Some(NONE) {
        values.remove(field);
    } else {
        values.insert(field.to_owned(), value.clone());
    }
    table.try_into().ok()
}

/// A time of day of the project, as its file has it.
#[derive(Debug, Clone, PartialEq)]
pub struct Daytime {
    pub name: String,
    /// Its file, from the project's folder.
    pub file: String,
    pub changes: Changes,
}

#[derive(Serialize, Deserialize)]
struct File {
    format: u32,
    #[serde(flatten)]
    changes: Changes,
}

pub fn read(path: &Path) -> Result<Changes> {
    let text = std::fs::read_to_string(path).with_context(|| format!("reading {}", path.display()))?;
    let file: File = toml::from_str(&text).with_context(|| format!("reading {}", path.display()))?;
    anyhow::ensure!(file.format <= FORMAT, "{} was made by a newer Renkatsu", path.display());
    Ok(file.changes)
}

pub fn write(path: &Path, changes: &Changes) -> Result<()> {
    let file = File {
        format: FORMAT,
        changes: changes.clone(),
    };
    let text = toml::to_string_pretty(&file).context("writing the time of day")?;
    std::fs::write(path, text).with_context(|| format!("writing {}", path.display()))
}

pub fn is_file(path: &Path) -> bool {
    path.is_file() && path.extension().is_some_and(|e| e.eq_ignore_ascii_case(EXTENSION))
}

/// The files of the project's times, in order.
pub fn files(project: &Project) -> Vec<PathBuf> {
    let mut files = Vec::new();
    project::files_below(&project.folder(project::DAYTIMES), &mut files);
    files.retain(|p| is_file(p));
    files.sort();
    files
}

/// Whether two names are of one time: a file's may have other capitals, and
/// lacks the characters file systems refuse.
pub fn same(a: &str, b: &str) -> bool {
    let plain = |name: &str| project::file_name(name).to_lowercase();
    plain(a) == plain(b)
}

/// What a document has of the project's times of day beside its scene.
#[derive(Debug, Clone)]
pub struct Times {
    /// By their names, with changes that are not saved.
    pub project: BTreeMap<String, Changes>,
    /// Their files as they are on the disk.
    saved: Vec<Daytime>,
    /// The time that shows; None for the scene as it was made.
    pub chosen: Option<String>,
    pub weather: Option<String>,
    pub event: Option<String>,
    /// Which of the three an edit is for.
    pub editing: Category,
    /// Whether an edit of a weather or an event is only for the time that
    /// shows, or for all day.
    pub only_now: bool,
    /// Whether an edit is for the open scene only, or for all scenes.
    pub here: bool,
    /// The light the story's clock gives the map at each of its times,
    /// below all other changes.
    lights: BTreeMap<String, Changes>,
}

impl Default for Times {
    fn default() -> Times {
        Times {
            project: BTreeMap::new(),
            saved: Vec::new(),
            chosen: None,
            weather: None,
            event: None,
            editing: Category::Time,
            only_now: false,
            here: true,
            lights: BTreeMap::new(),
        }
    }
}

impl Times {
    /// As they are on the disk.
    pub fn as_saved(&self) -> Times {
        Times {
            project: self.saved.iter().map(|d| (d.name.clone(), d.changes.clone())).collect(),
            ..self.clone()
        }
    }

    /// The files to write, with what goes in them; None for one to delete.
    pub fn unsaved(&self) -> Vec<(String, Option<Changes>)> {
        let mut files = Vec::new();
        for (name, changes) in &self.project {
            match self.saved.iter().find(|d| d.name == *name) {
                Some(d) if d.changes == *changes => {}
                Some(d) => files.push((d.file.clone(), Some(changes.clone()))),
                None => files.push((file_of(name), Some(changes.clone()))),
            }
        }
        let gone = self.saved.iter().filter(|d| !self.project.contains_key(&d.name));
        files.extend(gone.map(|d| (d.file.clone(), None)));
        files
    }

    pub fn colour(&self, name: &str) -> Option<[f32; 3]> {
        crate::widgets::hex_color(find(&self.project, name)?.color.as_ref()?)
    }

    pub fn picked(&self, category: Category) -> Option<&str> {
        match category {
            Category::Time => self.chosen.as_deref(),
            Category::Weather => self.weather.as_deref(),
            Category::Event => self.event.as_deref(),
        }
    }

    fn pick_mut(&mut self, category: Category) -> &mut Option<String> {
        match category {
            Category::Time => &mut self.chosen,
            Category::Weather => &mut self.weather,
            Category::Event => &mut self.event,
        }
    }

    /// Shows one of them, which edits are for from then on, or none.
    pub fn pick(&mut self, category: Category, name: Option<String>) {
        if name.is_some() {
            self.editing = category;
        }
        *self.pick_mut(category) = name;
    }

    /// Shows a time while something of `category` is edited, which goes on
    /// being it.
    pub fn show_at(&mut self, category: Category, time: &str) {
        self.chosen = Some(time.to_owned());
        self.editing = category;
    }

    /// Puts what was picked where it belongs, after a move from one category
    /// to another.
    pub fn settle(&mut self, all: &[Time]) {
        for category in Category::ALL {
            let Some(name) = self.picked(category).map(str::to_owned) else {
                continue;
            };
            let Some(time) = all.iter().find(|t| same(&t.name, &name) && t.category != category) else {
                continue;
            };
            *self.pick_mut(category) = None;
            *self.pick_mut(time.category) = Some(name);
            if self.editing == category {
                self.editing = time.category;
            }
        }
    }

    fn shows(&self) -> Shows<'_> {
        Shows {
            times: self.chosen.as_deref().into_iter().collect(),
            over: [Category::Weather, Category::Event]
                .into_iter()
                .filter_map(|c| self.picked(c))
                .collect(),
        }
    }

    /// Its file on the disk, if it has one.
    pub fn file(&self, name: &str) -> Option<&str> {
        let saved = self.saved.iter().find(|d| same(&d.name, name));
        saved.map(|d| d.file.as_str())
    }

    pub fn rename(&mut self, old: &str, new: &str) {
        rename(&mut self.project, old, new);
        for d in self.saved.iter_mut().filter(|d| same(&d.name, old)) {
            d.file = moved(&d.file, new);
            d.name = new.to_owned();
        }
        for picked in Category::ALL {
            if let Some(name) = self.pick_mut(picked).as_mut().filter(|n| same(n, old)) {
                *name = new.to_owned();
            }
        }
    }

    /// Takes the files as they are on the disk now. What was changed and
    /// not saved stays.
    fn take(&mut self, files: Vec<Daytime>) {
        let mut deleted = HashSet::new();
        for old in std::mem::replace(&mut self.saved, files) {
            match self.project.get(&old.name) {
                Some(changes) if *changes == old.changes => {
                    self.project.remove(&old.name);
                }
                Some(_) => {}
                None => {
                    deleted.insert(old.name);
                }
            }
        }
        for new in self.saved.iter().filter(|d| !deleted.contains(&d.name)) {
            self.project
                .entry(new.name.clone())
                .or_insert_with(|| new.changes.clone());
        }
    }
}

/// The file of a new time of day.
fn file_of(name: &str) -> String {
    format!("{}/{}.{EXTENSION}", project::DAYTIMES, project::file_name(name))
}

/// A time's file with another name, in the folder it is in.
pub fn moved(file: &str, name: &str) -> String {
    let folder = file.rsplit_once('/').map_or("", |(folder, _)| folder);
    format!("{folder}/{}.{EXTENSION}", project::file_name(name))
}

/// Gives a time's changes another name, also in the weathers and events that
/// have values for it. Returns whether there were some.
pub fn rename(times: &mut BTreeMap<String, Changes>, old: &str, new: &str) -> bool {
    let mut some = rename_key(times, old, new);
    for changes in times.values_mut() {
        some |= rename_key(&mut changes.at, old, new);
    }
    some
}

fn rename_key(times: &mut BTreeMap<String, Changes>, old: &str, new: &str) -> bool {
    let Some(known) = times.keys().find(|n| same(n, old)).cloned() else {
        return false;
    };
    let changes = times.remove(&known).unwrap_or_default();
    times.insert(new.to_owned(), changes);
    known != new
}

/// Gives a time another name in the files of weathers and events that have
/// values for it.
pub fn rename_inside(project: &Project, old: &str, new: &str) -> Result<()> {
    for path in files(project) {
        // One that can not be read is told of when the project is.
        let Ok(mut changes) = read(&path) else { continue };
        if rename_key(&mut changes.at, old, new) {
            write(&path, &changes)?;
        }
    }
    Ok(())
}

/// Writes files of times of day in the project at `root`, and moves those
/// to delete to its trash.
pub fn write_all(root: &Path, files: &[(String, Option<Changes>)]) -> Result<()> {
    for (file, changes) in files {
        let path = root.join(file);
        let Some(changes) = changes else {
            if path.exists() {
                crate::content::to_trash(root, file)?;
            }
            continue;
        };
        if let Some(dir) = path.parent() {
            std::fs::create_dir_all(dir)?;
        }
        // One that a newer Renkatsu made is not written over.
        if path.exists() {
            read(&path)?;
        }
        write(&path, changes)?;
    }
    Ok(())
}

/// Where a value that a time of day changes is changed.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Set {
    Everywhere,
    Here,
}

/// Where a value can be set: at a time, or in a weather or an event for all
/// day or only at one of the times.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Slot<'a> {
    pub category: Category,
    pub name: &'a str,
    pub at: Option<&'a str>,
}

impl<'a> From<&'a str> for Slot<'a> {
    fn from(name: &'a str) -> Slot<'a> {
        Slot {
            category: Category::Time,
            name,
            at: None,
        }
    }
}

impl<'a> Slot<'a> {
    /// The times themselves, or all day and then each time of a weather or
    /// an event.
    pub fn over(category: Category, name: &'a str, times: &'a [Time]) -> Vec<Slot<'a>> {
        let each = times.iter().map(|t| t.name.as_str());
        if category == Category::Time {
            return each.map(Slot::from).collect();
        }
        let slot = |at| Slot { category, name, at };
        std::iter::once(None).chain(each.map(Some)).map(slot).collect()
    }
}

/// Changes that count where a value is looked up.
struct Layer<'a> {
    changes: &'a Changes,
    place: Set,
    /// Whether they are those of the slot itself, not from below it.
    own: bool,
}

/// A value of an object in each slot; `made` is the object as the scene has
/// it.
fn field_over(slots: &[Vec<Layer>], object: &Object, made: &Table, field: &str) -> Vec<At> {
    let made = value_of(object, made, field);
    let at = |layers: &Vec<Layer>| {
        let (mut all, mut here, mut set) = (&made, &made, [false; 2]);
        for layer in layers {
            let Some(value) = layer.changes.values(object).and_then(|v| v.get(field)) else {
                continue;
            };
            here = value;
            if layer.place == Set::Everywhere {
                all = value;
            }
            set[layer.place as usize] |= layer.own;
        }
        At {
            all: all.clone(),
            here: here.clone(),
            set,
        }
    };
    slots.iter().map(at).collect()
}

/// The values of an object at each time, by the row that shows them.
pub type Over = (ObjectId, Vec<(&'static str, Vec<At>)>);

/// A value at a time of day.
#[derive(Debug, Clone, PartialEq)]
pub struct At {
    /// As all scenes have it that do not change it themselves.
    pub all: Value,
    pub here: Value,
    /// Whether the time changes it in all scenes, and in the open one.
    pub set: [bool; 2],
}

/// Where a value comes from that a weather or an event has at a time.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Source {
    /// Set for just this time.
    Own,
    AllDay,
    /// From what is below: the time, or the scene.
    Below,
}

impl At {
    /// `all_day` is the value of the same weather or event for all day.
    pub fn source(&self, all_day: Option<&At>, place: Set) -> Source {
        for place in [Set::Here, Set::Everywhere].into_iter().filter(|p| *p <= place) {
            if self.set[place as usize] {
                return Source::Own;
            }
            if all_day.is_some_and(|a| a.set[place as usize]) {
                return Source::AllDay;
            }
        }
        Source::Below
    }
}

/// An object at the time that shows. The scene itself stays as it was
/// made, so what reads or edits a value for the user goes through here.
impl Document {
    /// The time that shows, unless the scene keeps its look all day.
    pub fn daytime(&self) -> Option<&str> {
        self.times.chosen.as_deref().filter(|_| self.scene().follows_daytimes)
    }

    /// All that changes the scene by what shows, the weakest first, as in a
    /// game, with the name each is from.
    fn named_layers(&self) -> Vec<(&str, &Changes)> {
        let light = self.daytime().and_then(|n| Some((n, find(&self.times.lights, n)?)));
        light
            .into_iter()
            .chain(layers(&self.times.project, self.scene(), &self.times.shows()))
            .collect()
    }

    pub fn daytime_layers(&self) -> Vec<&Changes> {
        self.named_layers().into_iter().map(|l| l.1).collect()
    }

    /// Whether a time, a weather or an event shows.
    fn is_changed(&self) -> bool {
        let shows = self.times.shows();
        self.scene().follows_daytimes && !(shows.times.is_empty() && shows.over.is_empty())
    }

    /// Which of those that show edits are for.
    pub fn edited_category(&self) -> Option<Category> {
        let first = std::iter::once(self.times.editing);
        let mut order = first.chain(Category::ALL).filter(|_| self.scene().follows_daytimes);
        order.find(|c| self.times.picked(*c).is_some())
    }

    /// The time, weather or event that edits are for.
    pub fn edited(&self) -> Option<&str> {
        self.times.picked(self.edited_category()?)
    }

    /// The part of a weather or an event for the time that shows, if it
    /// sets the value there.
    fn set_now(&self, name: &str, object: &Object, field: &str) -> Option<&str> {
        let now = self.daytime()?;
        let places = [&self.times.project, &self.scene().daytimes];
        let sets = |place| find(place, name)?.part(Some(now)).filter(|c| c.sets(object, field));
        places.into_iter().any(|p| sets(p).is_some()).then_some(now)
    }

    /// Where a change of a value goes: to what it comes from, if that is
    /// over the one that is edited, as the change would not show there.
    fn target(&self, object: &Object, field: &str) -> Option<Target> {
        let edited = self.edited_category()?;
        let of = |category| {
            let name = self.times.picked(category)?;
            let now = self.set_now(name, object, field).filter(|_| category != Category::Time);
            let all = [&self.times.project, &self.scene().daytimes];
            let set = now.is_some() || all.iter().any(|p| find(p, name).is_some_and(|c| c.sets(object, field)));
            Some((name, now, set))
        };
        let over = Category::ALL.into_iter().rev().take_while(|c| *c > edited);
        let (name, now) = match over.filter_map(of).find(|o| o.2) {
            Some((name, now, _)) => (name, now),
            None => {
                let (name, now, _) = of(edited)?;
                let only = self.times.only_now && edited != Category::Time;
                (name, now.or(self.daytime().filter(|_| only)))
            }
        };
        Some(Target {
            name: name.to_owned(),
            at: now.map(str::to_owned),
        })
    }

    /// The value a row of Properties shows of an object, at any time.
    #[cfg(test)]
    pub fn value_at<'a>(&self, slot: impl Into<Slot<'a>>, id: ObjectId, row: &str) -> Option<At> {
        self.values_over(&[slot.into()], id, row)?.pop()
    }

    /// The value a row of Properties shows of an object, in each slot.
    pub fn values_over(&self, slots: &[Slot], id: ObjectId, row: &str) -> Option<Vec<At>> {
        let object = self.scene().get(id)?;
        let made = Table::try_from(&object.content).ok()?;
        let layers: Vec<_> = slots.iter().map(|s| self.layers(*s)).collect();
        Some(field_over(&layers, object, &made, field_of(object, row)?))
    }

    /// The values that are set in one of the slots or not the same in all,
    /// by the object they are of and the row that shows them.
    pub fn changes_over(&self, slots: &[Slot]) -> Vec<Over> {
        let layers: Vec<_> = slots.iter().map(|s| self.layers(*s)).collect();
        let of = |object: &Object| {
            let fields = fields_of(object)?;
            let made = Table::try_from(&object.content).ok()?;
            let mut rows = Vec::new();
            for field in fields {
                let values = field_over(&layers, object, &made, field.0);
                if values.iter().any(|v| v.set != [false; 2] || v.all != values[0].all) {
                    rows.extend(rows_of(field).iter().map(|row| (*row, values.clone())));
                }
            }
            // The two are one value, which Properties names after the mist.
            let mist = value_of(object, &made, "mist") != Value::from(NONE);
            let mist = mist || rows.iter().any(|(row, _)| *row == "Ground mist");
            rows.retain(|(row, _)| *row != if mist { "Height" } else { "Mist height" });
            (!rows.is_empty()).then_some((object.id, rows))
        };
        let mut objects: Vec<&Object> = self.scene().objects().iter().collect();
        objects.sort_by_key(|o| match o.content {
            Content::Map { .. } => 0,
            Content::Effect { .. } => 1,
            _ => 2,
        });
        objects.into_iter().filter_map(of).collect()
    }

    /// What counts in a slot, the weakest first.
    fn layers<'a>(&'a self, slot: Slot) -> Vec<Layer<'a>> {
        let places = [
            (Set::Everywhere, &self.times.project),
            (Set::Here, &self.scene().daytimes),
        ];
        let mut layers = Vec::new();
        let mut add = |changes: Option<&'a Changes>, place, own| {
            layers.extend(changes.map(|changes| Layer { changes, place, own }));
        };
        let time = match slot.category {
            Category::Time => Some(slot.name),
            _ => slot.at.or(self.times.chosen.as_deref()),
        };
        if let Some(time) = time {
            add(find(&self.times.lights, time), Set::Everywhere, false);
            for (place, of) in places {
                add(find(of, time), place, slot.category == Category::Time);
            }
        }
        for category in [Category::Weather, Category::Event] {
            let own = category == slot.category;
            let name = if own {
                Some(slot.name)
            } else {
                self.times.picked(category)
            };
            let Some(name) = name.filter(|_| category <= slot.category) else {
                continue;
            };
            for (place, of) in places {
                let changes = find(of, name);
                add(changes, place, own && slot.at.is_none());
                if !own || slot.at.is_some() {
                    add(changes.and_then(|c| find(&c.at, time?)), place, own);
                }
            }
        }
        layers
    }

    /// The slot that edits are for.
    #[cfg(test)]
    pub fn edited_slot(&self) -> Option<Slot<'_>> {
        let category = self.edited_category()?;
        let only = self.times.only_now && category != Category::Time;
        Some(Slot {
            category,
            name: self.times.picked(category)?,
            at: self.daytime().filter(|_| only),
        })
    }

    /// Gives a slot a value, or takes it out of the slot with None.
    pub fn set_at<'a>(
        &mut self,
        slot: impl Into<Slot<'a>>,
        id: ObjectId,
        row: &str,
        place: Set,
        value: Option<Value>,
        held: bool,
    ) {
        let slot = slot.into();
        let Some(object) = self.scene().get(id).cloned() else {
            return;
        };
        let Some(field) = field_of(&object, row) else { return };
        self.one_step(held, |doc| {
            let times = match place {
                Set::Everywhere => &mut doc.times.project,
                Set::Here => doc.daytimes_mut(),
            };
            let changes = entry(times, slot.name);
            if let Some(values) = changes.part_mut(slot.at).values_mut(&object) {
                match value {
                    Some(value) => values.insert(field.to_owned(), value),
                    None => values.remove(field),
                };
            }
            changes.tidy();
            doc.daytimes_mut().retain(|_, changes| *changes != Changes::default());
        });
    }

    /// An object with the values it has at the time.
    pub fn shown(&self, id: ObjectId) -> Option<Object> {
        let made = self.scene().get(id)?;
        let mut object = made.clone();
        let Some(fields) = fields_of(made) else {
            return Some(object);
        };
        for values in self.daytime_layers().iter().filter_map(|l| l.values(made)) {
            change(&mut object, "", values, fields, &mut Vec::new());
        }
        scene_keys::keep_keyed(&self.scene().sequence, made, &mut object);
        Some(object)
    }

    pub fn selection_shown(&self) -> Option<Object> {
        self.shown(self.selected?)
    }

    /// Whether an object's own eye is open at the time.
    pub fn visible(&self, id: ObjectId) -> bool {
        let Some(made) = self.scene().get(id) else {
            return false;
        };
        let layers = self.daytime_layers();
        let mut said = layers.iter().rev().filter_map(|l| l.values(made)?.get(ON)?.as_bool());
        said.next().unwrap_or(made.visible)
    }

    /// The rows of Properties whose values what shows changes, by which of
    /// the three, and where.
    pub fn daytime_rows(&self, object: &Object) -> Vec<(&'static str, Category, Set)> {
        let Some(fields) = fields_of(object).filter(|_| self.is_changed()) else {
            return Vec::new();
        };
        let now = self.daytime();
        let set = |field: &str| {
            Category::ALL.into_iter().rev().find_map(|category| {
                let name = self.times.picked(category)?;
                let has = |place| {
                    let changes: &Changes = find(place, name)?;
                    let sets = changes.sets(object, field) || changes.part(now)?.sets(object, field);
                    sets.then_some(())
                };
                let here = has(&self.scene().daytimes).map(|_| Set::Here);
                let set = here.or(has(&self.times.project).map(|_| Set::Everywhere))?;
                Some((category, set))
            })
        };
        let mut rows = Vec::new();
        for (field, shown) in fields {
            if scene_keys::has_field(&self.scene().sequence, object, field) {
                continue;
            }
            if let Some((category, set)) = set(field) {
                rows.extend(shown.iter().map(|row| (*row, category, set)));
            }
        }
        rows
    }

    /// `edit` for an object that was shown as `before`: what the time can
    /// change goes to the time, all else to the scene.
    pub fn edit_shown(&mut self, before: &Object, mut edited: Object, held: bool) -> bool {
        let values = match self.scene().get(edited.id) {
            Some(made) if self.is_changed() => split(&self.scene().sequence, made, before, &mut edited),
            _ => Table::new(),
        };
        if values.is_empty() {
            return self.edit_scene(edited, held);
        }
        self.one_step(held, |doc| {
            doc.edit_scene(edited, true);
            doc.change_daytime(before, values);
        });
        true
    }

    /// Opens or shuts the eyes of several objects as one step of the
    /// history, at the time for what it can change.
    pub fn switch(&mut self, ids: &[ObjectId], on: bool) -> bool {
        let change: Vec<Object> = ids
            .iter()
            .filter(|id| self.visible(**id) != on)
            .filter_map(|id| self.shown(*id))
            .collect();
        if change.is_empty() {
            return false;
        }
        self.end_gesture();
        self.one_step(false, |doc| {
            for before in change {
                let edited = Object {
                    visible: on,
                    ..before.clone()
                };
                doc.edit_shown(&before, edited, true);
            }
        });
        true
    }

    /// Changes what a time does in all scenes, as a step of the history.
    pub fn edit_daytime(&mut self, name: &str, held: bool, edit: impl FnOnce(&mut Changes)) {
        let known = find(&self.times.project, name).cloned();
        let mut changes = known.clone().unwrap_or_default();
        edit(&mut changes);
        changes.tidy();
        if known.as_ref() != Some(&changes) {
            self.one_step(held, |doc| *entry(&mut doc.times.project, name) = changes);
        }
    }

    /// Deletes what the project and the open scene have for a time.
    pub fn delete_daytime(&mut self, name: &str) {
        self.end_gesture();
        self.one_step(false, |doc| {
            doc.times.project.retain(|n, _| !same(n, name));
            doc.daytimes_mut().retain(|n, _| !same(n, name));
        });
        for picked in Category::ALL {
            self.times.pick_mut(picked).take_if(|c| same(c, name));
        }
    }

    fn change_daytime(&mut self, object: &Object, values: Table) {
        // A light is one scene's.
        let here = self.times.here || matches!(object.content, Content::Light { .. });
        for (field, value) in values {
            let Some(Target { name, at }) = self.target(object, &field) else {
                continue;
            };
            let own = entry(self.daytimes_mut(), &name);
            if here {
                if let Some(own) = own.part_mut(at.as_deref()).values_mut(object) {
                    own.insert(field, value);
                }
                continue;
            }
            // This scene is one of all the scenes.
            for part in [None, at.as_deref()] {
                if let Some(own) = own.part_mut(part).values_mut(object) {
                    own.remove(&field);
                }
            }
            let all = entry(&mut self.times.project, &name).part_mut(at.as_deref());
            if let Some(all) = all.values_mut(object) {
                all.insert(field, value);
            }
        }
        self.daytimes_mut().retain(|_, changes| {
            changes.tidy();
            *changes != Changes::default()
        });
    }
}

/// What a change goes to: a time, a weather or an event, and for the last
/// two the time it is only for.
struct Target {
    name: String,
    at: Option<String>,
}

pub fn find<'a>(times: &'a BTreeMap<String, Changes>, name: &str) -> Option<&'a Changes> {
    times.iter().find(|(n, _)| same(n, name)).map(|(_, c)| c)
}

/// The changes of a time, by the name it has there already.
fn entry<'a>(times: &'a mut BTreeMap<String, Changes>, name: &str) -> &'a mut Changes {
    let known = times.keys().find(|n| same(n, name)).cloned();
    times.entry(known.unwrap_or_else(|| name.to_owned())).or_default()
}

/// What shows at once, by name.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Shows<'a> {
    /// The time of day, and in a game one that the clock lacks over it.
    pub times: Vec<&'a str>,
    /// The weather, and the event over it.
    pub over: Vec<&'a str>,
}

/// What changes a scene, the weakest first, with the name each is from: of
/// each the project's below the scene's own, and those for all day below
/// those for the time. None where the scene keeps its look all day.
pub fn layers<'a>(
    project: &'a BTreeMap<String, Changes>,
    scene: &'a Scene,
    shows: &Shows<'a>,
) -> Vec<(&'a str, &'a Changes)> {
    let mut layers = Vec::new();
    if !scene.follows_daytimes {
        return layers;
    }
    let places = [project, &scene.daytimes];
    for name in &shows.times {
        layers.extend(places.iter().filter_map(|p| Some((*name, find(p, name)?))));
    }
    for name in &shows.over {
        for changes in places.iter().filter_map(|p| find(p, name)) {
            layers.push((*name, changes));
            layers.extend(shows.times.iter().filter_map(|t| Some((*name, find(&changes.at, t)?))));
        }
    }
    layers
}

/// A time of day as the studio lists it.
#[derive(Debug, Clone, PartialEq)]
pub struct Time {
    pub name: String,
    pub category: Category,
    /// The minute it starts at, by the story's clock.
    pub start: Option<u32>,
    /// The light the clock gives it.
    pub light: MapTime,
    /// Whether the open scene has changes of its own for it.
    pub own: bool,
}

/// How the studio shows the scene at a time of day.
#[derive(Default)]
pub struct Daytimes {
    /// The story's clock, as its scripts have it.
    pub clock: rk_script::Clock,
    shown: Option<Shown>,
    sound: StorySound,
    sounds: bool,
    said: HashSet<String>,
}

/// The scene at the chosen time, and what it was made from.
struct Shown {
    from: Scene,
    layers: Vec<Changes>,
    time: Option<f32>,
    scene: Scene,
}

impl Daytimes {
    pub fn set_clock(&mut self, clock: rk_script::Clock, times: &mut Times) {
        self.clock = clock;
        let light = |time: rk_script::stage::MapTime| {
            let mut changes = Changes::default();
            if let Ok(value) = Value::try_from(crate::story::map_time(time)) {
                changes.set(MAP, "time", value);
            }
            changes
        };
        let clock = &self.clock.times;
        times.lights = clock.iter().map(|t| (t.name.clone(), light(t.light))).collect();
    }

    /// Reads the project's files again, and gives what is wrong with them.
    pub fn refresh(&mut self, project: &Project, times: &mut Times) -> Vec<String> {
        self.set_clock(crate::editor::clock(project), times);
        let mut all: Vec<Daytime> = Vec::new();
        self.sound.set_root(&project.root);
        let mut wrong = Vec::new();
        for path in files(project) {
            let name = path.file_stem().unwrap_or_default().to_string_lossy().into_owned();
            let file = project::relative_to(&project.root, &path).unwrap_or_default();
            if let Some(other) = all.iter().find(|d| same(&d.name, &name)) {
                wrong.push(format!("{file} is not used: {} is for the same time", other.file));
                continue;
            }
            match read(&path) {
                Ok(changes) => all.push(Daytime { name, file, changes }),
                Err(e) => wrong.push(format!("{e:#}")),
            }
        }
        wrong.extend(all.iter().filter_map(|d| {
            let near = self.meant(&d.name, &all)?;
            Some(format!(
                "{} is for a time the clock does not have. Did you mean '{near}'?",
                d.file
            ))
        }));
        times.take(all);
        wrong
    }

    /// The clock's time that a file's name was likely meant to be, if none
    /// of the files is for that one.
    fn meant(&self, name: &str, files: &[Daytime]) -> Option<&str> {
        let clock = || self.clock.times.iter().map(|t| t.name.as_str());
        let near = rk_script::help::closest(name, clock().filter(|_| !clock().any(|t| same(t, name))))?;
        (!files.iter().any(|d| same(&d.name, near))).then_some(near)
    }

    /// What a name is for. A file that does not say it is for a weather, if
    /// the clock has times but not this one.
    pub fn category(&self, doc: &Document, name: &str) -> Category {
        let clock = &self.clock.times;
        if clock.iter().any(|t| same(&t.name, name)) {
            return Category::Time;
        }
        let said = find(&doc.times.project, name).and_then(|c| c.category);
        said.unwrap_or(match clock.is_empty() {
            true => Category::Time,
            false => Category::Weather,
        })
    }

    /// Every time there is: the clock's in the order of the day, then those
    /// only the story switches to, with the weathers and the events.
    pub fn times(&self, doc: &Document) -> Vec<Time> {
        let scene = doc.scene();
        let own = |name: &str| scene.daytimes.keys().any(|n| same(n, name));
        let mut times: Vec<Time> = self
            .clock
            .times
            .iter()
            .map(|t| Time {
                own: own(&t.name),
                name: t.name.clone(),
                category: Category::Time,
                start: t.start,
                light: crate::story::map_time(t.light),
            })
            .collect();
        for name in doc.times.project.keys().chain(scene.daytimes.keys()) {
            if !times.iter().any(|t| same(&t.name, name)) {
                times.push(Time {
                    name: name.clone(),
                    category: self.category(doc, name),
                    start: None,
                    light: MapTime::Day,
                    own: own(name),
                });
            }
        }
        times.sort_by_key(|t| t.category);
        times
    }

    /// Brings the shown scene in line with the edited one and the chosen
    /// time. Gives what is wrong with the time's values, once each.
    pub fn follow(&mut self, doc: &Document) -> Vec<String> {
        if !doc.is_changed() {
            self.shown = None;
            return Vec::new();
        }
        let (from, time) = (doc.scene(), doc.driven_at());
        let named = doc.named_layers();
        let layers: Vec<Changes> = named.iter().map(|l| l.1.clone()).collect();
        let mut wrong = Vec::new();
        let same = |s: &Shown| s.time == time && s.layers == layers && s.from == *from;
        if !self.shown.as_ref().is_some_and(same) {
            let mut scene = from.clone();
            for (name, layer) in named {
                let mut why = Vec::new();
                layer.apply(&mut scene, &mut why);
                wrong.extend(why.into_iter().map(|w| format!("{name}: {w}")));
            }
            // What the Timeline moves, it moves at any time of day.
            if let Some(time) = time {
                scene_keys::drive(&mut scene, time);
            }
            self.shown = Some(Shown {
                from: from.clone(),
                layers,
                time,
                scene,
            });
        }
        wrong.retain(|w| self.said.insert(w.clone()));
        wrong
    }

    /// The background sound of the chosen time, while the scene plays.
    pub fn hear(&mut self, audio: &mut rk_audio::Engine, playback: Playback) -> Vec<String> {
        let layers: Vec<&Changes> = self.shown.iter().flat_map(|s| &s.layers).collect();
        let background = Sound::of(&layers).filter(|_| playback != Playback::Stopped);
        // A game has the channel for itself.
        let sounded = std::mem::replace(&mut self.sounds, background.is_some());
        if background.is_none() && !sounded {
            return Vec::new();
        }
        let background = Background {
            sound: background,
            paused: playback == Playback::Paused,
        };
        self.sound.set_background(background, 0.0);
        self.sound.apply(audio, &[], &Sounds::default());
        self.sound.tick(audio, &Default::default(), false, true)
    }

    /// The scene to show for the edited one, `scene`.
    pub fn over<'a>(&'a self, scene: &'a Scene) -> &'a Scene {
        self.shown.as_ref().map_or(scene, |s| &s.scene)
    }

    /// Takes the bones' places after the characters followed the scene.
    pub fn set_poses(&mut self, poses: &crate::scene::Poses) {
        if let Some(shown) = &mut self.shown {
            shown.scene.set_poses(poses.clone());
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::kinds::Kind;

    fn changes(text: &str) -> Changes {
        toml::from_str(text).unwrap()
    }

    fn scene() -> (Scene, ObjectId, ObjectId) {
        let mut scene = Scene::new();
        let map = scene.add(
            "Courtyard",
            Content::map("Maps/Courtyard.rkmap".into(), MapTime::Day),
            None,
        );
        let light = scene.key_light().unwrap().id;
        (scene, map, light)
    }

    fn bloom(scene: &Scene) -> (f32, f32) {
        let found = scene.objects().iter().find_map(|o| match o.content {
            Content::Effect {
                effect: Effect::Bloom {
                    intensity, threshold, ..
                },
            } => Some((intensity, threshold)),
            _ => None,
        });
        found.unwrap()
    }

    #[test]
    fn the_clocks_times_come_before_those_without_hours() {
        let time = |name: &str, start| rk_script::ClockTime {
            name: name.to_owned(),
            start: Some(start),
            light: rk_script::stage::MapTime::Day,
        };
        let file = |name: &str| Daytime {
            name: name.to_owned(),
            file: format!("{name}.{EXTENSION}"),
            changes: Changes::default(),
        };
        let mut times = Daytimes::default();
        times.clock.times = vec![time("Morning", 480), time("Dusk", 1080)];
        let mut scene = Scene::new();
        scene.daytimes.insert("Dusk".to_owned(), Changes::default());
        scene.daytimes.insert("Fair".to_owned(), Changes::default());
        let mut doc = Document::new(scene);
        doc.times.take(vec![file("Blackout"), file("dusk"), file("Storm")]);
        let listed = times.times(&doc);
        let listed: Vec<_> = listed.iter().map(|t| (t.name.as_str(), t.start, t.own)).collect();
        assert_eq!(
            listed,
            [
                ("Morning", Some(480), false),
                ("Dusk", Some(1080), true),
                ("Blackout", None, false),
                ("Storm", None, false),
                ("Fair", None, true),
            ]
        );
    }

    /// A scene at dusk, for which the project has a light intensity.
    fn at_dusk() -> (Document, ObjectId, ObjectId) {
        let (scene, map, light) = scene();
        let mut doc = Document::new(scene);
        doc.times.take(vec![Daytime {
            name: "Dusk".into(),
            file: "Times of Day/Dusk.rkdaytime".into(),
            changes: changes("[map]\nlight_intensity = 0.8"),
        }]);
        doc.times.chosen = Some("dusk".into());
        (doc, map, light)
    }

    fn set_map(doc: &mut Document, map: ObjectId, held: bool, change: impl FnOnce(&mut f32, &mut Option<[f32; 2]>)) {
        let before = doc.shown(map).unwrap();
        let mut edited = before.clone();
        let Content::Map {
            light_intensity, sun, ..
        } = &mut edited.content
        else {
            panic!()
        };
        change(light_intensity, sun);
        doc.edit_shown(&before, edited, held);
    }

    /// The scene at dusk, with a rain that is darker then, and a blackout.
    fn in_the_rain() -> (Document, ObjectId) {
        let (mut doc, map, _) = at_dusk();
        let rain = "category = \"weather\"\n[map]\nlight_intensity = 0.5\n[at.Dusk.map]\nlight_intensity = 0.2";
        doc.times.project.insert("Rain".into(), changes(rain));
        doc.times.project.insert(
            "Blackout".into(),
            changes("category = \"event\"\n[map]\nlight_intensity = 0.0"),
        );
        doc.times.pick(Category::Weather, Some("rain".into()));
        (doc, map)
    }

    fn intensity(object: &Object) -> f32 {
        match object.content {
            Content::Map { light_intensity, .. } => light_intensity,
            _ => panic!(),
        }
    }

    #[test]
    fn an_event_goes_over_the_weather_and_that_over_the_time() {
        let (mut doc, map) = in_the_rain();
        let light = |doc: &Document| intensity(&doc.shown(map).unwrap());
        assert_eq!(light(&doc), 0.2);
        doc.times.chosen = Some("Dawn".into());
        assert_eq!(light(&doc), 0.5);
        doc.times.chosen = None;
        assert_eq!(light(&doc), 0.5);
        doc.times.pick(Category::Event, Some("Blackout".into()));
        assert_eq!(light(&doc), 0.0);
        doc.times.pick(Category::Event, None);
        doc.times.pick(Category::Weather, None);
        doc.times.chosen = Some("Dusk".into());
        assert_eq!(light(&doc), 0.8);

        // What the scene sets itself all day is over the project's at dusk.
        doc.times.pick(Category::Weather, Some("Rain".into()));
        let own = changes("[map]\nlight_intensity = 0.6");
        doc.change_now(|scene| drop(scene.daytimes.insert("Rain".into(), own)));
        assert_eq!(light(&doc), 0.6);
        doc.change_now(|scene| scene.follows_daytimes = false);
        assert_eq!((light(&doc), doc.edited_category()), (1.0, None));
    }

    #[test]
    fn an_edit_goes_where_it_shows() {
        let (mut doc, map) = in_the_rain();
        doc.times.here = false;
        let rain = |doc: &Document| {
            let rain = &doc.times.project["Rain"];
            let light = |c: &Changes| c.groups["map"].get("light_intensity").and_then(Value::as_float);
            (light(rain), rain.at.get("Dusk").and_then(light))
        };
        let near = |(all, dusk): (Option<f64>, Option<f64>), want: (f64, f64)| {
            (all.unwrap() - want.0).abs() < 1e-6 && (dusk.unwrap() - want.1).abs() < 1e-6
        };
        // The rain has a value for dusk, so one for all day would not show.
        set_map(&mut doc, map, false, |light, _| *light = 0.3);
        assert!(near(rain(&doc), (0.5, 0.3)));
        doc.times.chosen = Some("Dawn".into());
        set_map(&mut doc, map, false, |light, _| *light = 0.4);
        assert!(near(rain(&doc), (0.4, 0.3)));
        doc.times.only_now = true;
        set_map(&mut doc, map, false, |_, sun| *sun = Some([10.0, 20.0]));
        assert!(doc.times.project["Rain"].at["Dawn"].groups["map"].contains_key("sun"));

        // An event over the edited weather has the value.
        doc.times.pick(Category::Event, Some("Blackout".into()));
        doc.times.editing = Category::Weather;
        set_map(&mut doc, map, false, |light, _| *light = 0.1);
        assert_eq!(intensity(&doc.shown(map).unwrap()), 0.1);
        assert!(near(rain(&doc), (0.4, 0.3)));
        let rows = doc.daytime_rows(doc.scene().get(map).unwrap());
        assert!(rows.contains(&("Light intensity", Category::Event, Set::Everywhere)));

        // Without an event the last pick is edited, else what there is.
        doc.times.pick(Category::Event, None);
        assert_eq!(doc.edited_category(), Some(Category::Weather));
        doc.times.pick(Category::Weather, None);
        assert_eq!(doc.edited_category(), Some(Category::Time));
    }

    #[test]
    fn a_weather_has_values_for_all_day_and_for_a_time() {
        let (mut doc, map) = in_the_rain();
        let row = "Light intensity";
        fn rain(at: Option<&str>) -> Slot<'_> {
            Slot {
                category: Category::Weather,
                name: "Rain",
                at,
            }
        }
        let at = |doc: &Document, time: Option<&str>| {
            let (day, at) = (
                doc.value_at(rain(None), map, row).unwrap(),
                doc.value_at(rain(time), map, row).unwrap(),
            );
            let sources = [Set::Everywhere, Set::Here].map(|place| at.source(Some(&day), place));
            (at.all.as_float().unwrap(), at.here.as_float().unwrap(), sources)
        };
        use Source::*;
        assert_eq!(at(&doc, Some("Dusk")), (0.2, 0.2, [Own; 2]));
        assert_eq!(at(&doc, Some("Night")), (0.5, 0.5, [AllDay; 2]));
        assert_eq!(at(&doc, None).0, 0.5);

        // The scene's own for all day is over the project's at dusk.
        let value = |v: f64| Some(Value::from(v));
        doc.set_at(rain(None), map, row, Set::Here, value(0.6), false);
        assert_eq!(at(&doc, Some("Dusk")), (0.2, 0.6, [Own, AllDay]));
        doc.set_at(rain(Some("Dusk")), map, row, Set::Here, value(0.7), false);
        assert_eq!(at(&doc, Some("dusk")), (0.2, 0.7, [Own; 2]));
        doc.set_at(rain(Some("Dusk")), map, row, Set::Here, None, false);
        doc.set_at(rain(None), map, row, Set::Here, None, false);
        assert!(doc.scene().daytimes.is_empty());

        // Without a value of its own it is as the time has it.
        doc.set_at(rain(Some("Dusk")), map, row, Set::Everywhere, None, false);
        doc.set_at(rain(None), map, row, Set::Everywhere, None, false);
        assert_eq!(at(&doc, Some("Dusk")), (0.8, 0.8, [Below; 2]));
        assert_eq!(at(&doc, Some("Night")), (1.0, 1.0, [Below; 2]));
        assert!(doc.times.project["Rain"].at.is_empty());

        // An edit for all scenes shows, whatever the scene had.
        doc.set_at(rain(None), map, row, Set::Here, value(0.6), false);
        (doc.times.here, doc.times.only_now) = (false, true);
        assert_eq!(doc.edited_slot().unwrap().at, Some("dusk"));
        set_map(&mut doc, map, false, |light, _| *light = 0.3);
        assert_eq!(intensity(&doc.shown(map).unwrap()), 0.3);
        assert!(doc.scene().daytimes.is_empty());
    }

    #[test]
    fn a_time_keeps_its_values_in_the_weathers_under_a_new_name() {
        let (mut doc, _) = in_the_rain();
        doc.times.rename("dusk", "Sunset");
        assert!(doc.times.project["Rain"].at.contains_key("Sunset"));
        assert_eq!(doc.times.chosen.as_deref(), Some("Sunset"));
        doc.times.rename("Rain", "Shower");
        assert_eq!(doc.times.weather.as_deref(), Some("Shower"));

        let rain = &doc.times.project["Shower"];
        let text = toml::to_string_pretty(rain).unwrap();
        assert_eq!(changes(&text), *rain);
        assert!(!toml::to_string_pretty(&changes("[map]\nsun = [1.0, 2.0]"))
            .unwrap()
            .contains("category"));
        doc.delete_daytime("shower");
        assert_eq!(doc.times.weather, None);
    }

    #[test]
    fn a_file_without_a_category_and_an_hour_is_a_weather() {
        let (doc, _) = in_the_rain();
        let mut times = Daytimes::default();
        assert_eq!(times.category(&doc, "Dusk"), Category::Time);
        times.clock.times = vec![rk_script::ClockTime {
            name: "Dawn".into(),
            start: Some(300),
            light: rk_script::stage::MapTime::Day,
        }];
        let of = |name: &str| times.category(&doc, name);
        assert_eq!(
            ["dawn", "Dusk", "Rain", "Blackout"].map(of),
            [Category::Time, Category::Weather, Category::Weather, Category::Event]
        );
    }

    #[test]
    fn an_edit_goes_to_the_time_that_shows() {
        let (mut doc, map, light) = at_dusk();
        let made = doc.scene().clone();
        assert_eq!(
            doc.daytime_rows(made.get(map).unwrap()),
            [("Light intensity", Category::Time, Set::Everywhere)]
        );

        // A drag is one step, and what else the object has goes to the scene.
        set_map(&mut doc, map, true, |light, _| *light = 0.7);
        set_map(&mut doc, map, true, |light, _| *light = 0.6);
        doc.end_gesture();
        assert_eq!(doc.scene().get(map), made.get(map));
        assert_eq!(doc.scene().daytimes["dusk"], changes("[map]\nlight_intensity = 0.6"));
        assert!(doc.times.unsaved().is_empty());
        let before = doc.shown(map).unwrap();
        let mut moved = before.clone();
        moved.transform.position = [1.0, 0.0, 0.0];
        doc.edit_shown(&before, moved, false);
        assert_eq!(doc.scene().get(map).unwrap().transform.position, [1.0, 0.0, 0.0]);
        assert_eq!(doc.scene().get(map).unwrap().content, made.get(map).unwrap().content);
        doc.undo();
        doc.undo();
        assert_eq!(*doc.scene(), made);

        // For all scenes: this one no longer has its own.
        set_map(&mut doc, map, false, |light, _| *light = 0.6);
        doc.times.here = false;
        set_map(&mut doc, map, false, |light, sun| {
            (*light, *sun) = (0.5, Some([10.0, 20.0]))
        });
        assert!(doc.scene().daytimes.is_empty());
        let unsaved = doc.times.unsaved();
        assert_eq!(
            unsaved,
            [(
                "Times of Day/Dusk.rkdaytime".to_owned(),
                Some(changes("[map]\nlight_intensity = 0.5\nsun = [10.0, 20.0]"))
            )]
        );
        doc.undo();
        assert!(doc.times.unsaved().is_empty());
        assert_eq!(doc.scene().daytimes.len(), 1);
        doc.redo();
        assert_eq!(doc.times.unsaved(), unsaved);

        // A light is the scene's in any case, its eye as well.
        doc.switch(&[light], false);
        assert!(!doc.visible(light) && doc.scene().get(light).unwrap().visible);
        assert!(doc.scene().daytimes["dusk"].lights.contains_key(&light.0.to_string()));
        assert!(!doc.switch(&[light], false));
        doc.times.chosen = None;
        assert!(doc.visible(light));
        set_map(&mut doc, map, false, |light, _| *light = 0.4);
        assert_ne!(doc.scene().get(map), made.get(map));
    }

    #[test]
    fn a_value_is_read_and_set_at_any_time() {
        let (mut doc, map, light) = at_dusk();
        let row = "Light intensity";
        let at = |doc: &Document, time: &str| {
            let at = doc.value_at(time, map, row).unwrap();
            (at.all.as_float().unwrap(), at.here.as_float().unwrap(), at.set)
        };
        assert_eq!(at(&doc, "Dusk"), (0.8, 0.8, [true, false]));
        assert_eq!(at(&doc, "Night"), (1.0, 1.0, [false, false]));
        doc.set_at("Night", map, row, Set::Here, Some(Value::from(0.25)), false);
        doc.set_at("Dusk", map, row, Set::Everywhere, Some(Value::from(0.5)), false);
        assert_eq!(at(&doc, "Night"), (1.0, 0.25, [false, true]));
        assert_eq!(at(&doc, "Dusk"), (0.5, 0.5, [true, false]));
        // Taken out, the time is still one of the project's.
        doc.set_at("Night", map, row, Set::Here, None, false);
        doc.set_at("dusk", map, row, Set::Everywhere, None, false);
        assert!(doc.scene().daytimes.is_empty());
        assert_eq!(doc.times.project["Dusk"], Changes::default());
        assert_eq!(at(&doc, "Dusk"), (1.0, 1.0, [false, false]));
        doc.undo();
        assert_eq!(at(&doc, "Dusk"), (0.5, 0.5, [true, false]));

        doc.set_at("Dusk", light, "Intensity", Set::Here, Some(Value::from(2.0)), false);
        assert!(doc.scene().daytimes["Dusk"].lights.contains_key(&light.0.to_string()));
        assert_eq!(doc.value_at("Dusk", light, "Range"), None);
    }

    #[test]
    fn the_map_has_the_light_of_the_clock_unless_a_time_says_so() {
        let (mut doc, map, _) = at_dusk();
        let clock = rk_script::Clock {
            times: vec![rk_script::ClockTime {
                name: "Dusk".into(),
                light: rk_script::stage::MapTime::Evening,
                start: None,
            }],
            ..Default::default()
        };
        let mut times = Daytimes::default();
        times.set_clock(clock, &mut doc.times);
        let light = |doc: &Document| match doc.shown(map).unwrap().content {
            Content::Map { time, .. } => time,
            _ => panic!(),
        };
        assert_eq!(light(&doc), MapTime::Evening);
        assert!(times.follow(&doc).is_empty());
        let shown = &times.over(doc.scene()).get(map).unwrap().content;
        assert!(matches!(
            shown,
            Content::Map {
                time: MapTime::Evening,
                ..
            }
        ));
        let rows = doc.daytime_rows(doc.scene().get(map).unwrap());
        assert_eq!(
            rows,
            [("Light intensity", Category::Time, Set::Everywhere)],
            "the clock is not a change"
        );
        let night = Value::try_from(MapTime::Night).unwrap();
        doc.set_at("Dusk", map, "Map light", Set::Everywhere, Some(night), false);
        assert_eq!(light(&doc), MapTime::Night);
        doc.change_now(|scene| scene.follows_daytimes = false);
        assert_eq!(light(&doc), MapTime::Day);
    }

    #[test]
    fn what_changes_over_the_day_is_listed() {
        let mut scene = Scene::new();
        let fog = Effect::all().into_iter().find(|e| effect_type(e) == "fog").unwrap();
        let fog = scene.add("Fog", Content::Effect { effect: fog }, None);
        let map = scene.add("Map", Content::map(Default::default(), MapTime::Day), None);
        let mut doc = Document::new(scene);
        let times = ["Dusk", "Night"].map(|name| Time {
            name: name.to_owned(),
            category: Category::Time,
            start: None,
            light: MapTime::Day,
            own: false,
        });
        let slots = Slot::over(Category::Time, "", &times);
        assert!(doc.changes_over(&slots).is_empty());
        let mut set = |time, id, row, value| doc.set_at(time, id, row, Set::Everywhere, Some(value), false);
        set("Night", fog, SHOWN, Value::from(false));
        set("Night", fog, "Height", Value::from(4.0));
        set("Dusk", map, "Sun heading", Value::from(vec![90.0, 10.0]));
        let rows = |doc: &Document| -> Vec<_> {
            let of = |(id, rows): Over| (id, rows.into_iter().map(|r| r.0).collect::<Vec<_>>());
            doc.changes_over(&slots).into_iter().map(of).collect()
        };
        let sun = vec!["Sun heading", "Sun elevation"];
        assert_eq!(rows(&doc), [(map, sun.clone()), (fog, vec![SHOWN, "Height"])]);
        doc.set_at("Dusk", fog, "Ground mist", Set::Here, Some(Value::from(6.0)), false);
        let misty = vec![SHOWN, "Mist height", "Ground mist", "Mist visibility"];
        assert_eq!(rows(&doc), [(map, sun), (fog, misty)]);
    }

    #[test]
    fn a_scene_that_keeps_its_look_is_edited_itself() {
        let (mut scene, map, _) = scene();
        scene.follows_daytimes = false;
        let mut doc = Document::new(scene);
        doc.times.chosen = Some("Dusk".into());
        set_map(&mut doc, map, false, |light, _| *light = 0.4);
        assert!(doc.scene().daytimes.is_empty());
        assert_eq!(doc.shown(map).as_ref(), doc.scene().get(map));
    }

    #[test]
    fn values_are_put_in_a_time_and_taken_out_again() {
        let (scene, ..) = scene();
        let mut dusk = Changes::default();
        assert!(dusk.rows("map").is_empty());
        // As the scene has it, or as a new effect.
        for (group, row) in [("map", "Sun elevation"), ("map", "Light intensity"), ("bloom", SHOWN)] {
            let sample = dusk.sample(&scene, group).unwrap();
            dusk.put(group, row, &sample);
        }
        assert_eq!(
            dusk,
            changes("[map]\nsun = \"none\"\nlight_intensity = 1.0\n[bloom]\non = true")
        );
        assert_eq!(dusk.rows("map"), ["Light intensity", "Sun heading", "Sun elevation"]);
        let before = dusk.sample(&scene, "map").unwrap();
        let mut after = before.clone();
        let Content::Map {
            light_intensity,
            filter_decay,
            ..
        } = &mut after.content
        else {
            panic!()
        };
        // Only what is in the time changes there.
        (*light_intensity, *filter_decay) = (0.25, 0.75);
        dusk.edited("map", &before, &after);
        dusk.remove("map", "Sun heading");
        dusk.remove("bloom", SHOWN);
        dusk.tidy();
        assert_eq!(dusk, changes("[map]\nlight_intensity = 0.25"));
        for (group, _) in groups() {
            assert!(values_of(group).all(|row| !row.is_empty()));
        }
    }

    #[test]
    fn unsaved_times_stay_when_the_files_are_read_again() {
        let file = |name: &str, light: &str| Daytime {
            name: name.into(),
            file: format!("Times of Day/{name}.rkdaytime"),
            changes: changes(&format!("[map]\nlight_intensity = {light}")),
        };
        let (mut doc, map, _) = at_dusk();
        doc.times.here = false;
        set_map(&mut doc, map, false, |light, _| *light = 0.3);
        doc.times.take(vec![file("Dusk", "0.9"), file("Dawn", "0.5")]);
        let light = |doc: &Document, name: &str| doc.times.project[name].groups["map"]["light_intensity"].as_float();
        assert_eq!([light(&doc, "Dusk"), light(&doc, "Dawn")], [Some(0.3), Some(0.5)]);
        assert_eq!(doc.times.unsaved().len(), 1);
        assert_eq!(doc.times.as_saved().project["Dusk"], file("Dusk", "0.9").changes);

        let root = std::env::temp_dir().join(format!("renkatsu-daytimes-write-{}", std::process::id()));
        write_all(&root, &doc.times.unsaved()).unwrap();
        assert_eq!(
            read(&root.join("Times of Day/Dusk.rkdaytime")).unwrap(),
            doc.times.project["Dusk"]
        );
        std::fs::remove_dir_all(root).unwrap();
        doc.times.take(vec![file("Dawn", "0.6")]);
        assert_eq!(light(&doc, "Dawn"), Some(0.6));
    }

    #[test]
    fn a_keyed_value_stays_the_timelines() {
        let (mut doc, _, light) = at_dusk();
        let id = light.0;
        let own = changes(&format!("[lights.{id}]\nintensity = 0.5\ncolor = [1.0, 0.5, 0.25]"));
        doc.daytimes_mut().insert("Dusk".into(), own.clone());
        let mut sequence = doc.scene().sequence.clone();
        let object = doc.scene().get(light).unwrap().clone();
        let mut brighter = object.clone();
        let Content::Light { intensity, .. } = &mut brighter.content else {
            panic!()
        };
        *intensity += 1.0;
        scene_keys::key_edit(&mut sequence, &object, &brighter, 0.0, true);
        doc.edit_sequence(sequence, false);
        let before = doc.shown(light).unwrap();
        let (Content::Light { intensity: made, .. }, Content::Light { intensity, color, .. }) =
            (&object.content, &before.content)
        else {
            panic!()
        };
        assert_eq!((intensity, *color), (made, [1.0, 0.5, 0.25]));
        assert_eq!(doc.daytime_rows(&before), [("Colour", Category::Time, Set::Here)]);
        let mut edited = before.clone();
        let Content::Light { intensity, .. } = &mut edited.content else {
            panic!()
        };
        *intensity = 3.0;
        doc.edit_shown(&before, edited, false);
        assert_eq!(doc.scene().daytimes["Dusk"], own);
        assert_eq!(doc.shown(light).unwrap().content, {
            let mut content = before.content.clone();
            if let Content::Light { intensity, .. } = &mut content {
                *intensity = 3.0;
            }
            content
        });
    }

    #[test]
    fn a_time_changes_only_the_values_it_has() {
        let (mut scene, map, light) = scene();
        let was = scene.clone();
        let dusk = changes(&format!(
            r##"
            [map]
            time = "evening"
            light_intensity = 0.9
            sun = [250, 12.5]
            [bloom]
            intensity = 1.25
            [vignette]
            on = false
            [lights.{}]
            color = [1.0, 0.5, 0.25]
            "##,
            light.0
        ));
        let mut wrong = Vec::new();
        assert!(dusk.apply(&mut scene, &mut wrong).is_empty());
        assert_eq!(wrong, Vec::<String>::new());
        let Content::Map {
            map: file,
            time,
            light_intensity,
            filter_decay,
            sun,
            ..
        } = &scene.get(map).unwrap().content
        else {
            panic!()
        };
        assert_eq!(file.to_str(), Some("Maps/Courtyard.rkmap"));
        assert_eq!((*time, *light_intensity, *filter_decay), (MapTime::Evening, 0.9, 0.5));
        assert_eq!(*sun, Some([250.0, 12.5]));
        assert_eq!(bloom(&scene), (1.25, bloom(&was).1));
        let vignette = scene.objects().iter().find(|o| o.name == "Vignette").unwrap();
        assert!(!vignette.visible);
        let (now, then) = (&scene.get(light).unwrap().content, &was.get(light).unwrap().content);
        let values = |c: &Content| match c {
            Content::Light { color, intensity, .. } => (*color, *intensity),
            _ => panic!(),
        };
        assert_eq!(values(now), ([1.0, 0.5, 0.25], values(then).1));

        changes("[map]\nsun = \"none\"").apply(&mut scene, &mut wrong);
        assert!(matches!(
            scene.get(map).unwrap().content,
            Content::Map { sun: None, .. }
        ));
    }

    #[test]
    fn a_missing_effect_is_added_unless_it_is_off() {
        let (mut scene, ..) = scene();
        let effects = |s: &Scene| s.objects().iter().filter(|o| o.kind() == Kind::Effect).count();
        let before = effects(&scene);
        let mut wrong = Vec::new();
        assert!(changes("[fog]\non = false").apply(&mut scene, &mut wrong).is_empty());
        let fog = changes("[fog]\nvisibility = 30\ncolor = \"none\"");
        let added = fog.apply(&mut scene, &mut wrong);
        assert_eq!((added.len(), effects(&scene), wrong.len()), (1, before + 1, 0));
        let Content::Effect {
            effect: Effect::Fog { visibility, color, .. },
        } = scene.get(added[0]).unwrap().content
        else {
            panic!()
        };
        assert_eq!((visibility, color), (Some(30.0), None));
        assert!(fog.apply(&mut scene, &mut wrong).is_empty());
    }

    #[test]
    fn what_does_not_fit_is_told_and_the_rest_counts() {
        let (mut scene, ..) = scene();
        let mut wrong = Vec::new();
        let text = "[bloom]\nintensity = \"strong\"\nthreshold = 0.5\nglow = 1\non = 2\n[map]\nhide_walls = false\n[rain]\nfall = 1";
        changes(text).apply(&mut scene, &mut wrong);
        assert_eq!(
            wrong,
            [
                "bloom has no value 'glow' a time of day can change",
                "bloom: intensity can not be \"strong\"",
                "bloom: on can not be 2",
                "map has no value 'hide_walls' a time of day can change",
                "a time of day has no part 'rain'",
            ]
        );
        assert_eq!(bloom(&scene).1, 0.5);
    }

    #[test]
    fn every_value_named_is_one_a_scene_has() {
        let (mut scene, map, light) = scene();
        for effect in Effect::all() {
            scene.add(effect.label(), Content::Effect { effect }, None);
        }
        let has = |content: &Content, field: &str| {
            let odd = Value::String("no such value".into());
            field == ON || with(content, field, &odd).is_none()
        };
        for (group, fields) in GROUPS {
            let content = match group {
                MAP => &scene.get(map).unwrap().content,
                _ => {
                    let of = |o: &&Object| group_of(&o.content) == Some(group);
                    &scene.objects().iter().find(of).unwrap().content
                }
            };
            for (field, _) in fields {
                assert!(has(content, field), "{group} {field}");
            }
        }
        let light = &scene.get(light).unwrap().content;
        assert!(LIGHT.iter().all(|(field, _)| has(light, field)));
    }

    #[test]
    fn a_scene_goes_over_the_project_or_keeps_its_look() {
        let (mut scene, ..) = scene();
        let shared = changes(
            "[sound]\nbackground = \"Sounds/crickets.ogg\"\nvolume = 0.5\n[bloom]\nintensity = 2\nthreshold = 0.25",
        );
        let project = BTreeMap::from([("Red_ moon".to_owned(), shared)]);
        scene
            .daytimes
            .insert("Red: Moon".into(), changes("[bloom]\nintensity = 3"));
        let at = |scene: &Scene, name: &str| {
            let shows = Shows {
                times: vec![name],
                ..Default::default()
            };
            let layers: Vec<_> = layers(&project, scene, &shows).into_iter().map(|l| l.1).collect();
            let mut now = scene.clone();
            layers.iter().for_each(|l| drop(l.apply(&mut now, &mut Vec::new())));
            (bloom(&now), Sound::of(&layers))
        };
        let crickets = |volume| Some(("Sounds/crickets.ogg".to_owned(), volume));
        assert_eq!(at(&scene, "red: moon"), ((3.0, 0.25), crickets(0.5)));
        assert_eq!(at(&scene, "Dusk"), (bloom(&scene), None));
        let own = &mut scene.daytimes.get_mut("Red: Moon").unwrap().sound;
        own.volume = Some(0.0);
        assert_eq!(at(&scene, "Red: moon").1, crickets(0.0));
        scene.daytimes.get_mut("Red: Moon").unwrap().sound.background = Some(String::new());
        assert_eq!(at(&scene, "Red: moon").1, None);
        scene.follows_daytimes = false;
        assert_eq!(at(&scene, "Red: moon"), (bloom(&scene), None));
    }

    #[test]
    fn files_and_scenes_keep_the_changes() {
        let root = std::env::temp_dir().join(format!("renkatsu-daytimes-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&root);
        let mut project = Project::create(&root, "Days").unwrap();
        let folder = root.join(project::DAYTIMES);
        std::fs::create_dir_all(&folder).unwrap();
        let dusk = changes("[sound]\nbackground = \"Sounds/dusk.ogg\"\n[map]\nlight_intensity = 0.9");
        write(&folder.join("Dusk.rkdaytime"), &dusk).unwrap();
        std::fs::write(folder.join("Noon.rkdaytime"), "format = 1\nmap = 3").unwrap();
        std::fs::write(folder.join("dusk.RKDAYTIME"), "format = 1").ok();
        let (mut studio, mut times) = (Daytimes::default(), Times::default());
        let wrong = studio.refresh(&project, &mut times);
        assert_eq!(times.project.len(), 1);
        let noon = [("Times of Day/Noon.rkdaytime".to_owned(), Some(dusk.clone()))];
        assert!(write_all(&root, &noon).is_err(), "what can not be read stays");
        assert!(wrong.iter().any(|w| w.contains("Noon.rkdaytime")), "{wrong:?}");

        let (mut scene, _, light) = scene();
        scene.daytimes.insert(
            "Dusk".into(),
            changes(&format!("[lights.{}]\non = false\n[lights.999]\non = false", light.0)),
        );
        scene.daytimes.get_mut("Dusk").unwrap().sound.background = Some("Sounds/dusk.ogg".into());
        project.save_scene(&scene).unwrap();
        project
            .retarget(&|f| (f == "Sounds/dusk.ogg").then(|| "Sounds/Night/dusk.ogg".to_owned()))
            .unwrap();
        let back = project.read_scene_at(&project.file.scene).unwrap();
        let own = &back.daytimes["Dusk"];
        assert_eq!(own.lights.keys().collect::<Vec<_>>(), [&light.0.to_string()]);
        studio.refresh(&project, &mut times);
        for sound in [&own.sound, &times.project["Dusk"].sound] {
            assert_eq!(sound.background.as_deref(), Some("Sounds/Night/dusk.ogg"));
        }
        assert_eq!(times.project["Dusk"].groups, dusk.groups);
        // The game's own window has them from its start too.
        let st = crate::state::State::new(project, back);
        assert_eq!(st.doc.times.project, times.project);
        let _ = std::fs::remove_dir_all(&root);
    }

    #[test]
    fn the_studio_shows_a_chosen_time_and_leaves_the_scene_alone() {
        let (mut scene, ..) = scene();
        scene.daytimes.insert("Dusk".into(), changes("[bloom]\nintensity = 3"));
        let mut doc = Document::new(scene);
        let mut times = Daytimes::default();
        times.follow(&doc);
        assert_eq!(times.over(doc.scene()), doc.scene());
        doc.times.chosen = Some("Dusk".into());
        times.follow(&doc);
        assert_eq!(bloom(times.over(doc.scene())).0, 3.0);
        assert_ne!(bloom(doc.scene()).0, 3.0);
        doc.times.chosen = None;
        times.follow(&doc);
        assert_eq!(times.over(doc.scene()), doc.scene());
    }
}
