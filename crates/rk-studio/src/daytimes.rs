// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Times of day: what the map, its lights, the effects and the background
//! sound are like at dusk, at night or in a storm.
//!
//! One holds only the values it changes. The project has one file for each
//! in `Times of Day`, named as the time is in the story's clock, and a
//! scene can have changes of its own for the same time, which go over the
//! project's. Values are kept by the names they have in a scene's file, so
//! that both files read alike and a new value needs no code here but its
//! name in `GROUPS`.

use std::collections::{BTreeMap, HashMap, HashSet};
use std::path::{Path, PathBuf};

use anyhow::{Context, Result};
use egui::TextureHandle;
use rk_script::sound::{Channel, Sounds};
use serde::{Deserialize, Serialize};
use toml::{Table, Value};

use crate::project::{self, Project};
use crate::scene::{Content, Document, Effect, MapTime, Object, ObjectId, Scene};
use crate::state::{Playback, State};
use crate::story_sound::{self, StorySound};

pub const EXTENSION: &str = "rkdaytime";

const FORMAT: u32 = 1;

/// Whether an effect or a light is on: its object's eye, not one of its
/// values.
const ON: &str = "on";

/// In place of a value a scene may leave out: a fog without a colour of its
/// own has the map's.
const NONE: &str = "none";

/// The values a time of day can change, by the group they are in: the map,
/// and each effect by its type.
const GROUPS: [(&str, &[&str]); 7] = [
    (MAP, &["time", "light_intensity", "filter_decay", "sun"]),
    ("color_filter", &[ON, "filter", "blend"]),
    ("bloom", &[ON, "intensity", "threshold", "spread"]),
    ("ambient_occlusion", &[ON, "intensity", "radius"]),
    ("vignette", &[ON, "intensity", "blur"]),
    ("fog", &[ON, "color", "height", "start_distance", "visibility", "mist"]),
    ("sun_shafts", &[ON, "threshold", "color"]),
];
const MAP: &str = "map";
const LIGHT: &[&str] = &[ON, "color", "intensity"];

/// What a time of day changes.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct Changes {
    #[serde(skip_serializing_if = "Sound::is_default")]
    pub sound: Sound,
    /// A scene's lights, by their object's number.
    #[serde(skip_serializing_if = "BTreeMap::is_empty")]
    pub lights: BTreeMap<String, Table>,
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
        moved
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

fn change(object: &mut Object, group: &str, values: &Table, fields: &[&str], wrong: &mut Vec<String>) {
    for (field, value) in values {
        if !fields.contains(&field.as_str()) {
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

/// A time of day of the project.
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

/// Whether two names are of one time: a file's may have other capitals, and
/// lacks the characters file systems refuse.
pub fn same(a: &str, b: &str) -> bool {
    let plain = |name: &str| project::file_name(name).to_lowercase();
    plain(a) == plain(b)
}

/// The layers of a time over a scene, the project's below the scene's own;
/// none where the scene keeps its look all day.
pub fn layers<'a>(project: &'a [Daytime], scene: &'a Scene, name: &str) -> Vec<&'a Changes> {
    if !scene.follows_daytimes {
        return Vec::new();
    }
    let shared = project.iter().find(|d| same(&d.name, name)).map(|d| &d.changes);
    let own = scene.daytimes.iter().find(|(n, _)| same(n, name)).map(|(_, c)| c);
    shared.into_iter().chain(own).collect()
}

/// A time of day as the studio lists it.
#[derive(Debug, Clone, PartialEq)]
pub struct Time {
    pub name: String,
    /// The minute it starts at, by the story's clock.
    pub start: Option<u32>,
    /// The light the clock gives it.
    pub light: MapTime,
    /// Whether the open scene has changes of its own for it.
    pub own: bool,
}

/// The project's times of day, and the one the studio shows the scene at.
#[derive(Default)]
pub struct Daytimes {
    pub all: Vec<Daytime>,
    /// None shows the scene as it was made.
    pub chosen: Option<String>,
    /// The story's clock, as its scripts have it.
    pub clock: rk_script::Clock,
    /// A small picture of the scene at each time, by its file.
    pictures: HashMap<PathBuf, Option<TextureHandle>>,
    /// The chosen time has no picture of how it looks now.
    pub due: bool,
    shown: Option<Shown>,
    sound: StorySound,
    sounds: bool,
    said: HashSet<String>,
}

const PICTURE: [u32; 2] = [144, 80];

fn picture_file(project: &Project, name: Option<&str>) -> PathBuf {
    let scene = project::file_name(&project.file.scene);
    let time = name.map_or_else(|| "none".to_owned(), |n| format!("at {}", project::file_name(n)));
    project.root.join(format!(".renkatsu/daytimes/{scene}/{time}.png"))
}

/// Shows the scene at another time, or with None as it was made.
pub fn choose(st: &mut State, name: Option<String>) {
    st.daytimes.chosen = name;
    st.daytimes.due = true;
}

/// Takes the picture of the chosen time that is due, once all of the scene
/// is there.
pub fn take_picture(st: &mut State) {
    let Some(live) = st
        .live
        .as_mut()
        .filter(|live| st.daytimes.due && st.game.is_none() && !live.arriving())
    else {
        return;
    };
    st.daytimes.due = false;
    if st.project.is_none() {
        return;
    }
    let path = picture_file(&st.project, st.daytimes.chosen.as_deref());
    let scene = st.daytimes.over(st.doc.scene());
    let taken = live
        .picture(scene, PICTURE, [0.22, 0.22, 0.23, 1.0])
        .and_then(|pixels| project::write_picture(&path, PICTURE, &pixels));
    match taken {
        Ok(()) => drop(st.daytimes.pictures.remove(&path)),
        Err(e) => st.log.warn(format!("The picture of the time of day: {e:#}")),
    }
}

/// The scene at the chosen time, and what it was made from.
struct Shown {
    from: Scene,
    layers: Vec<Changes>,
    time: Option<f32>,
    scene: Scene,
}

impl Daytimes {
    /// Reads the project's files again, and gives what is wrong with them.
    pub fn refresh(&mut self, project: &Project) -> Vec<String> {
        let mut files = Vec::new();
        project::files_below(&project.folder(project::DAYTIMES), &mut files);
        files.retain(|p| is_file(p));
        files.sort();
        self.clock = crate::editor::clock(project);
        self.all.clear();
        self.sound.set_root(&project.root);
        let mut wrong = Vec::new();
        for path in files {
            let name = path.file_stem().unwrap_or_default().to_string_lossy().into_owned();
            let file = project::relative_to(&project.root, &path).unwrap_or_default();
            if let Some(other) = self.all.iter().find(|d| same(&d.name, &name)) {
                wrong.push(format!("{file} is not used: {} is for the same time", other.file));
                continue;
            }
            match read(&path) {
                Ok(changes) => self.all.push(Daytime { name, file, changes }),
                Err(e) => wrong.push(format!("{e:#}")),
            }
        }
        wrong
    }

    /// Every time there is: the clock's in the order of the day, then those
    /// only the story switches to.
    pub fn times(&self, scene: &Scene) -> Vec<Time> {
        let own = |name: &str| scene.daytimes.keys().any(|n| same(n, name));
        let mut times: Vec<Time> = self
            .clock
            .times
            .iter()
            .map(|t| Time {
                own: own(&t.name),
                name: t.name.clone(),
                start: t.start,
                light: crate::story::map_time(t.light),
            })
            .collect();
        for name in self.all.iter().map(|d| &d.name).chain(scene.daytimes.keys()) {
            if !times.iter().any(|t| same(&t.name, name)) {
                times.push(Time {
                    name: name.clone(),
                    start: None,
                    light: MapTime::Day,
                    own: own(name),
                });
            }
        }
        times
    }

    /// The picture of the open scene at a time, once it was taken.
    pub fn picture(&mut self, ctx: &egui::Context, project: &Project, name: Option<&str>) -> Option<TextureHandle> {
        let path = picture_file(project, name);
        let read = |path: &PathBuf| {
            let image = image::open(path).ok()?.into_rgba8();
            let size = [image.width() as usize, image.height() as usize];
            let image = egui::ColorImage::from_rgba_unmultiplied(size, image.as_raw());
            Some(ctx.load_texture(path.to_string_lossy(), image, crate::library::SHRUNK))
        };
        self.pictures.entry(path).or_insert_with_key(read).clone()
    }

    /// Brings the shown scene in line with the edited one and the chosen
    /// time, unless a `game` plays. Gives what is wrong with the time's
    /// values, once each.
    pub fn follow(&mut self, doc: &Document, game: bool) -> Vec<String> {
        let Some(name) = self.chosen.as_ref().filter(|_| !game) else {
            self.shown = None;
            return Vec::new();
        };
        let (from, time) = (doc.scene(), doc.driven_at());
        let layers: Vec<Changes> = layers(&self.all, from, name).into_iter().cloned().collect();
        let mut wrong = Vec::new();
        let same = |s: &Shown| s.time == time && s.layers == layers && s.from == *from;
        if !self.shown.as_ref().is_some_and(same) {
            let mut scene = from.clone();
            for layer in &layers {
                layer.apply(&mut scene, &mut wrong);
            }
            // What the Timeline moves, it moves at any time of day.
            if let Some(time) = time {
                crate::scene_keys::drive(&mut scene, time);
            }
            self.shown = Some(Shown {
                from: from.clone(),
                layers,
                time,
                scene,
            });
        }
        wrong.retain(|w| self.said.insert(w.clone()));
        wrong.into_iter().map(|w| format!("{name}: {w}")).collect()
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
        let channels = story_sound::background(&background).into_iter().map(|(name, channel)| {
            let paused = playback == Playback::Paused;
            (name, Channel { paused, ..channel })
        });
        let sounds = Sounds {
            channels: channels.collect(),
            ..Default::default()
        };
        self.sound.apply(audio, &[], &sounds);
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
        times.all = vec![file("Blackout"), file("dusk"), file("Storm")];
        let mut scene = Scene::new();
        scene.daytimes.insert("Dusk".to_owned(), Changes::default());
        scene.daytimes.insert("Fair".to_owned(), Changes::default());
        let listed = times.times(&scene);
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
            for field in fields {
                assert!(has(content, field), "{group} {field}");
            }
        }
        let light = &scene.get(light).unwrap().content;
        assert!(LIGHT.iter().all(|field| has(light, field)));
    }

    #[test]
    fn a_scene_goes_over_the_project_or_keeps_its_look() {
        let (mut scene, ..) = scene();
        let project = [Daytime {
            name: "Red_ moon".into(),
            file: String::new(),
            changes: changes(
                "[sound]\nbackground = \"Sounds/crickets.ogg\"\nvolume = 0.5\n[bloom]\nintensity = 2\nthreshold = 0.25",
            ),
        }];
        scene
            .daytimes
            .insert("Red: Moon".into(), changes("[bloom]\nintensity = 3"));
        let at = |scene: &Scene, name: &str| {
            let (mut now, layers) = (scene.clone(), layers(&project, scene, name));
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
        let mut times = Daytimes::default();
        let wrong = times.refresh(&project);
        assert_eq!(times.all.len(), 1);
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
        times.refresh(&project);
        for sound in [&own.sound, &times.all[0].changes.sound] {
            assert_eq!(sound.background.as_deref(), Some("Sounds/Night/dusk.ogg"));
        }
        assert_eq!(times.all[0].changes.groups, dusk.groups);
        // The game's own window has them from its start too.
        let st = crate::state::State::new(project, back);
        assert_eq!(st.daytimes.all, times.all);
        let _ = std::fs::remove_dir_all(&root);
    }

    #[test]
    fn the_studio_shows_a_chosen_time_and_leaves_the_scene_alone() {
        let (mut scene, ..) = scene();
        scene.daytimes.insert("Dusk".into(), changes("[bloom]\nintensity = 3"));
        let doc = Document::new(scene);
        let mut times = Daytimes::default();
        times.follow(&doc, false);
        assert_eq!(times.over(doc.scene()), doc.scene());
        times.chosen = Some("Dusk".into());
        times.follow(&doc, false);
        assert_eq!(bloom(times.over(doc.scene())).0, 3.0);
        assert_ne!(bloom(doc.scene()).0, 3.0);
        times.follow(&doc, true);
        assert_eq!(times.over(doc.scene()), doc.scene());
    }
}
