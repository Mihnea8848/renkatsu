// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Stories on the studio's scene: what a story's stage holds, shown on
//! the loaded scene at once.
//!
//! Each time, what a story may change goes back to the scene as saved,
//! and the whole stage is put on it. So a rollback or a load shows its
//! state as well as playing forward does, and nothing is blended: the
//! live view takes the changed data on its next frame.

use std::collections::{BTreeMap, BTreeSet};
use std::path::{Path, PathBuf};

use glam::{Mat4, Vec3};
use rk_script::stage::{Clothing, OnStage, Stage};
use rk_script::ProjectNames;

use crate::content;
use crate::daytimes::{same, Category, Changes, Shows, Sound};
use crate::project::{Project, STORY};
use crate::scene::{Content, FlagKind, HotspotHighlight, MapTime, ObjectId, Scene};
use crate::state::{Playback, State};

/// A scene's name as `scene` takes it: the file's stem in lower case,
/// its words one space apart (`Scenes/Great hall.rkscene` is `great
/// hall`).
pub fn scene_name(relative: &str) -> String {
    let stem = Path::new(relative)
        .file_stem()
        .map(|s| s.to_string_lossy().to_lowercase())
        .unwrap_or_default();
    stem.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// The project's scenes by the name `scene` takes, to their files.
pub fn scene_names(project: &Project) -> BTreeMap<String, String> {
    project
        .scenes()
        .into_iter()
        .map(|rel| (scene_name(&rel), rel))
        .collect()
}

/// The scenes the project's stories show, by the name `scene` takes.
pub fn scenes_told(project: &Project) -> std::collections::BTreeSet<String> {
    let mut files = Vec::new();
    crate::project::files_below(&project.root.join(STORY), &mut files);
    let names = scene_names(project);
    let mut told = std::collections::BTreeSet::new();
    for text in files.iter().filter_map(|f| std::fs::read_to_string(f).ok()) {
        for line in text.lines() {
            let mut words = line.split_whitespace();
            if words.next() != Some("scene") {
                continue;
            }
            // `scene great hall with fade` shows `great hall`: the longest
            // name the line starts with.
            let mut name = String::new();
            let mut longest = None;
            for word in words {
                name.push_str(word.trim_end_matches(':'));
                if names.contains_key(&name.to_lowercase()) {
                    longest = Some(name.to_lowercase());
                }
                name.push(' ');
            }
            told.extend(longest);
        }
    }
    told
}

fn stem(relative: &str) -> String {
    Path::new(relative)
        .file_stem()
        .map(|s| s.to_string_lossy().into_owned())
        .unwrap_or_default()
}

/// The hotspots of a scene, as the story knows them.
pub fn hotspots(scene: &Scene) -> BTreeMap<String, rk_script::Hotspot> {
    let hotspot = |o: &crate::scene::Object| match &o.content {
        Content::Flag {
            flag,
            caption,
            mark,
            highlight,
            color,
            ..
        } if *flag == FlagKind::Hotspot => Some((
            o.name.clone(),
            rk_script::Hotspot {
                caption: caption.clone(),
                mark: mark.label().to_lowercase(),
                color: color.map(crate::widgets::color_hex),
                highlight: (*highlight != HotspotHighlight::Project).then(|| highlight.label().to_lowercase()),
            },
        )),
        _ => None,
    };
    scene.objects().iter().filter_map(hotspot).collect()
}

/// The names a story's lint checks, from all of the project's scenes.
pub fn project_names(project: &Project) -> ProjectNames {
    let mut names = ProjectNames::default();
    for (name, rel) in scene_names(project) {
        names.scenes.insert(name);
        let Ok(scene) = project.read_scene_at(&rel) else {
            continue;
        };
        for o in scene.objects() {
            if !matches!(
                o.content,
                Content::Folder | Content::Light { .. } | Content::MapPiece { .. }
            ) {
                names.spots.insert(o.name.clone());
            }
            let set = match &o.content {
                Content::Camera { .. } => &mut names.cameras,
                Content::Light { .. } => &mut names.lights,
                Content::MapDoor { .. } => &mut names.doors,
                Content::Item | Content::MapPiece { .. } => &mut names.props,
                _ => continue,
            };
            set.insert(o.name.clone());
        }
        names.light_groups.extend(scene.light_groups.iter().cloned());
        names.daytimes.extend(scene.daytimes.keys().cloned());
        names
            .markers
            .extend(scene.sequence.markers.iter().map(|m| m.name.clone()));
    }
    let characters = "Characters";
    let mut folders = vec![characters.to_owned()];
    folders.extend(content::folders(project, characters));
    let cards = folders.iter().flat_map(|f| content::files(project, f));
    names.cards = cards.filter(|f| f.to_lowercase().ends_with(".png")).collect();
    for path in crate::daytimes::files(project) {
        let name = path.file_stem().unwrap_or_default().to_string_lossy().into_owned();
        let category = crate::daytimes::read(&path).ok().and_then(|c| c.category);
        if matches!(category, Some(Category::Weather) | None) {
            names.weathers.insert(name.clone());
        }
        match category {
            Some(Category::Weather) => {}
            Some(Category::Event) => drop(names.events.insert(name)),
            _ => drop(names.daytimes.insert(name)),
        }
    }
    names.poses = crate::poses::scan(project).iter().map(|rel| stem(rel)).collect();
    names.animations = crate::animations::scan(project).into_iter().map(|a| a.name).collect();
    // Pictures and sounds, by the names the story finds them under.
    let mut sounds = BTreeSet::new();
    let mut pictures = BTreeSet::new();
    for top in [STORY, crate::scene_sound::SOUNDS, "audio"] {
        let mut folders = vec![top.to_owned()];
        folders.extend(content::folders(project, top));
        for rel in folders.iter().flat_map(|f| content::files(project, f)) {
            let inside = rel.strip_prefix("Story/");
            if crate::scene_sound::is_sound_file(&rel) {
                sounds.extend(inside.map(str::to_owned));
                sounds.insert(rel);
            } else if let Some(inside) = inside.filter(|i| rk_script::lint::is_picture_file(i)) {
                if inside.starts_with("images/") {
                    names.images.insert(scene_name(&rel));
                }
                pictures.insert(inside.to_owned());
            }
        }
    }
    names.sounds = Some(sounds);
    names.pictures = Some(pictures);
    let python = crate::editor::python_files(project).into_iter();
    names.python = python
        .filter_map(|rel| std::fs::read_to_string(project.root.join(rel)).ok())
        .collect();
    names
}

fn scenes_daytimes(project: &Project) -> BTreeSet<String> {
    let scenes = scene_names(project).into_iter();
    let scenes = scenes.filter_map(|(_, rel)| project.read_scene_at(&rel).ok());
    scenes.flat_map(|s| s.daytimes.into_keys()).collect()
}

/// The vertical field of view of a lens, on a full-frame sensor (24 mm
/// high).
fn fov_of(focal_length: f32) -> f32 {
    (2.0 * (12.0 / focal_length.max(1.0)).atan()).to_degrees()
}

/// What a story showed last, to tell when its scene changes.
#[derive(Default)]
pub struct StoryView {
    /// The scene file the story opened, by its path.
    scene: Option<Option<String>>,
    /// The scene that shows until then, if not the open one.
    first: Option<String>,
    /// The story plays as a game does; else its stage is held still, for
    /// a picture of it.
    game: Option<Playing>,
    /// The effects its time of day added to the scene.
    added: Vec<ObjectId>,
    /// The background sound of its time of day.
    pub background: Option<(String, f32)>,
    /// The times that the project's scenes have changes for, once asked.
    daytimes: Option<BTreeSet<String>>,
}

/// What a view that plays keeps.
struct Playing {
    /// The scene open in the editor, by its path and as it is there: its
    /// changes play too, saved or not.
    edited: (String, Scene),
    /// The path of the scene on show.
    shown: String,
    /// The scene's sequence while no part of its Timeline plays.
    rest: crate::sequence::Sequence,
    timeline: Option<rk_script::stage::TimelinePlay>,
    /// Where the part that plays ends, in seconds, unless it repeats.
    end: Option<f32>,
    /// The animation the story gave each character, and the clock it
    /// started at.
    began: BTreeMap<String, (String, f32)>,
}

/// Finds an object by name, among those `pick` accepts.
fn find(scene: &Scene, name: &str, pick: impl Fn(&Content) -> bool) -> Option<ObjectId> {
    let objects = scene.objects();
    objects
        .iter()
        .find(|o| o.name == name && pick(&o.content))
        .or_else(|| {
            objects
                .iter()
                .find(|o| o.name.eq_ignore_ascii_case(name) && pick(&o.content))
        })
        .map(|o| o.id)
}

/// The character of the scene that is an actor of the story.
pub fn actor(scene: &Scene, tag: &str) -> Option<ObjectId> {
    find(scene, tag, is_character)
}

/// The object of the scene that `pick` means by a name.
pub fn pickable(scene: &Scene, name: &str) -> Option<ObjectId> {
    find(scene, name, |c| !matches!(c, Content::Folder | Content::Light { .. }))
}

pub fn map_time(time: rk_script::stage::MapTime) -> MapTime {
    use rk_script::stage::MapTime as Said;
    match time {
        Said::Day => MapTime::Day,
        Said::Evening => MapTime::Evening,
        Said::Night => MapTime::Night,
    }
}

fn set_map_time(scene: &mut Scene, to: MapTime) {
    for id in scene.objects().iter().map(|o| o.id).collect::<Vec<_>>() {
        if let Some(Content::Map { time, .. }) = scene.get_mut(id).map(|o| &mut o.content) {
            *time = to;
        }
    }
}

fn is_character(c: &Content) -> bool {
    matches!(c, Content::Character { .. })
}

/// The slot index of each clothing slot, in the game's order.
fn slot_index(slot: &str) -> Option<usize> {
    rk_script::renkatsu::CLOTHING_SLOTS.iter().position(|s| *s == slot)
}

impl StoryView {
    /// A view of a game that plays in the studio, which starts on the
    /// scene open there, `scene` at the path `edited`.
    pub fn playing(st: &mut State, edited: String, scene: Scene) -> StoryView {
        let rest = st.show_story_scene(scene.clone(), true);
        StoryView {
            scene: None,
            first: None,
            added: Vec::new(),
            background: None,
            daytimes: None,
            game: Some(Playing {
                shown: edited.clone(),
                edited: (edited, scene),
                rest,
                timeline: None,
                end: None,
                began: BTreeMap::new(),
            }),
        }
    }

    /// The scene the game starts in, which shows until the story opens
    /// one.
    pub fn starts_in(mut self, rel: Option<String>) -> StoryView {
        self.first = rel;
        self
    }

    /// The path of the scene on show in a game.
    pub fn shown(&self) -> &str {
        self.game.as_ref().map_or("", |g| &g.shown)
    }

    /// Whether the scene on show is the one open in the editor.
    pub fn shows_edited(&self) -> bool {
        self.game.as_ref().is_some_and(|g| g.shown == g.edited.0)
    }

    /// The scene open in the editor as it was when the game started.
    pub fn edited(&self) -> Option<&Scene> {
        self.game.as_ref().map(|g| &g.edited.1)
    }

    /// Whether no part of the scene's Timeline plays or is held: the
    /// clock runs on without an end, for the animations that repeat.
    pub fn rests(&self) -> bool {
        self.game.as_ref().is_some_and(|g| g.timeline.is_none())
    }

    /// Where the part of the Timeline that plays ends, in seconds.
    pub fn end(&self) -> Option<f32> {
        self.game.as_ref()?.end
    }

    /// Opens a scene the story names, and gives whether it is another one
    /// than was on show.
    fn open(&mut self, st: &mut State, rel: Option<&String>, warnings: &mut Vec<String>) -> bool {
        self.added.clear();
        let edited = self.game.as_ref().map(|g| &g.edited).filter(|e| Some(&e.0) == rel);
        let scene = match (edited, rel) {
            (Some((_, scene)), _) => scene.clone(),
            (None, Some(rel)) => st.project.read_scene_at(rel).unwrap_or_else(|e| {
                warnings.push(format!("{rel} could not be read: {e:#}"));
                Scene::new()
            }),
            (None, None) => Scene::new(),
        };
        let Some(game) = self.game.as_mut() else {
            st.open_story_scene(scene);
            return true;
        };
        let rel = rel.cloned().unwrap_or_default();
        let same = game.shown == rel;
        game.rest = st.show_story_scene(scene, same);
        game.shown = rel;
        game.timeline = None;
        game.end = None;
        game.began.clear();
        !same
    }

    /// Shows `stage` on the studio's scene. `actors` are the tags the
    /// script declares: their characters show only while on stage. Gives
    /// what could not be shown, such as a camera the scene lacks. An
    /// animation or a part of the Timeline that `commands` start starts
    /// over, though it is the one that played already.
    pub fn apply(
        &mut self,
        st: &mut State,
        stage: &Stage,
        actors: &BTreeSet<String>,
        commands: &[rk_script::Command],
    ) -> Shown {
        let mut warnings = Vec::new();
        let (mut opened, mut changed) = (false, false);
        let names = scene_names(&st.project);
        let wanted = stage.scene.as_ref().and_then(|s| {
            if s.ends_with(".rkscene") {
                Some(s.clone())
            } else {
                let found = names.get(s).cloned();
                if found.is_none() {
                    warnings.push(format!("The project has no scene named '{s}'."));
                }
                found
            }
        });
        // Before the story's first `scene`, the open scene stays; a 2D
        // image's `scene` leaves it under the picture.
        let wanted = match &stage.scene {
            // It stays the scene the characters are lit in.
            None if flat(stage) && self.scene.is_some() => None,
            None => wanted.or_else(|| self.first.clone()),
            Some(_) => wanted,
        };
        if wanted.is_some() && self.scene.as_ref() != Some(&wanted) {
            changed = self.open(st, wanted.as_ref(), &mut warnings);
            opened = true;
            self.scene = Some(wanted);
        }

        // Everything a story changes, back as saved.
        let saved = st.saved.clone();
        let added = std::mem::take(&mut self.added);
        st.doc.change_now(|scene| {
            for id in added {
                scene.delete(id);
            }
            for o in saved.objects() {
                let resets = matches!(
                    o.content,
                    Content::Character { .. }
                        | Content::Light { .. }
                        | Content::Item
                        | Content::MapPiece { .. }
                        | Content::MapDoor { .. }
                        | Content::Map { .. }
                        | Content::Effect { .. }
                );
                if let (true, Some(now)) = (resets, scene.get_mut(o.id)) {
                    *now = o.clone();
                }
            }
            scene.sequence = match &self.game {
                Some(game) if stage.timeline.is_none() => game.rest.clone(),
                _ => saved.sequence.clone(),
            };
        });

        self.background = None;
        self.daytime(st, stage, &mut warnings);
        self.characters(st, stage, actors, &mut warnings);
        self.start_animations(st, stage, commands);
        self.world(st, stage, &mut warnings);
        if flat(stage) {
            alone(st, stage);
        }
        if opened && self.game.is_some() && stage.shot.as_ref().is_none_or(|s| s.camera.is_none()) {
            first_view(st);
        }
        let again =
            started(commands).any(|(name, _)| matches!(name, "timeline play" | "timeline loop" | "timeline seek"));
        self.timeline(st, stage, again, &mut warnings);
        Shown { warnings, changed }
    }

    /// In a game, an animation the story gives a character starts when it
    /// is given, on the clock that runs on.
    fn start_animations(&mut self, st: &mut State, stage: &Stage, commands: &[rk_script::Command]) {
        let Some(game) = self.game.as_mut() else { return };
        let clock = if game.timeline.is_some() && stage.timeline.is_none() {
            0.0
        } else {
            st.clock
        };
        game.began
            .retain(|tag, _| stage.characters.iter().any(|c| c.tag == *tag && c.animation.is_some()));
        for on in &stage.characters {
            let Some(a) = &on.animation else { continue };
            let again = started(commands).any(|(name, tag)| name == "animate" && tag == Some(on.tag.as_str()));
            let began = game.began.entry(on.tag.clone()).or_default();
            if again || began.0 != a.name || began.1 > clock {
                *began = (a.name.clone(), clock);
            }
            let start = began.1;
            let id = find(st.doc.scene(), &on.tag, is_character);
            if let (Some(id), None) = (id, &stage.timeline) {
                st.doc.change_now(|scene| {
                    if let Some(card) = scene.sequence.track_mut(id, &on.tag).cards.first_mut() {
                        card.start = start;
                        card.group = None;
                    }
                });
            }
        }
    }

    fn characters(&self, st: &mut State, stage: &Stage, actors: &BTreeSet<String>, warnings: &mut Vec<String>) {
        // Actors off stage are hidden.
        let shown: BTreeSet<&str> = stage.characters.iter().map(|c| c.tag.as_str()).collect();
        for tag in actors.iter().filter(|t| !shown.contains(t.as_str())) {
            if let Some(id) = find(st.doc.scene(), tag, is_character) {
                st.doc.change_now(|scene| {
                    if let Some(o) = scene.get_mut(id) {
                        o.visible = false;
                    }
                });
            }
        }
        let poses = crate::poses::scan(&st.project);
        let animations = crate::animations::scan(&st.project);
        for on in &stage.characters {
            let id = match find(st.doc.scene(), &on.tag, is_character) {
                Some(id) => id,
                None => match &on.card {
                    Some(card) => st.doc.add_character(&on.tag, PathBuf::from(card)),
                    None => {
                        warnings.push(format!("The scene has no character named '{}'.", on.tag));
                        continue;
                    }
                },
            };
            let pose = on.pose.as_ref().and_then(|name| {
                let rel = poses.iter().find(|rel| stem(rel).eq_ignore_ascii_case(name));
                match rel.map(|rel| crate::poses::read(&st.project.root.join(rel))) {
                    Some(Ok(pose)) => Some(pose),
                    Some(Err(e)) => {
                        warnings.push(format!("The pose '{name}' could not be read: {e:#}"));
                        None
                    }
                    None => {
                        warnings.push(format!("The project has no pose named '{name}'."));
                        None
                    }
                }
            });
            let animation = on.animation.as_ref().and_then(|a| {
                let item = animations.iter().find(|i| i.name.eq_ignore_ascii_case(&a.name));
                if item.is_none() {
                    warnings.push(format!("The project has no animation named '{}'.", a.name));
                }
                item.map(|i| {
                    let mut r = i.reference();
                    r.speed *= a.speed as f32;
                    r.clip.force_loop |= a.looping;
                    r
                })
            });
            let place = on.at.as_ref().and_then(|p| self.place(st.doc.scene(), p, warnings));
            let target = on.look.as_ref().filter(|l| l.at != "camera").and_then(|l| {
                let found = find(st.doc.scene(), &l.at, is_character);
                if found.is_none() {
                    warnings.push(format!("The scene has no character named '{}' to look at.", l.at));
                }
                found
            });
            if on.look.as_ref().is_some_and(|l| l.neck && l.at != "camera") {
                warnings.push(format!("{}: the neck can only follow the camera.", on.tag));
            }
            st.doc.change_now(|scene| {
                if let Some(base) = pose.as_ref().map(|p| p.base.clone()) {
                    scene.sequence.set_animation(id, "", 0.0, base);
                }
                if let Some(a) = animation {
                    scene.sequence.set_animation(id, "", 0.0, Some(a));
                }
                let Some(o) = scene.get_mut(id) else { return };
                o.visible = true;
                if let Some(t) = place {
                    o.transform.position = t.0;
                    o.transform.rotation = t.1;
                }
                if let Content::Character {
                    clothes,
                    outfit,
                    pose_layer,
                    ..
                } = &mut o.content
                {
                    if let Some(n) = on.outfit {
                        *outfit = n.max(0) as usize;
                    }
                    for (slot, state) in &on.clothes {
                        if let Some(i) = slot_index(slot) {
                            clothes[i] = match state {
                                Clothing::On => 0,
                                Clothing::Half => 1,
                                Clothing::Off => 3,
                            };
                        }
                    }
                    if let Some(p) = &pose {
                        *pose_layer = Some(Box::new(p.layer.clone()));
                    }
                    dress_layer(pose_layer, on, target);
                }
            });
        }
    }

    /// Where a place is, as a position and rotation to give an object:
    /// a top-level object's own, or else where it is in the world.
    fn place(&self, scene: &Scene, name: &str, warnings: &mut Vec<String>) -> Option<([f32; 3], [f32; 3])> {
        let Some(id) = find(scene, name, |c| !matches!(c, Content::Folder)) else {
            warnings.push(format!("The scene has no place named '{name}'."));
            return None;
        };
        let o = scene.get(id)?;
        if o.parent.is_none() {
            return Some((o.transform.position, o.transform.rotation));
        }
        let (_, _, at) = scene.world(id).to_scale_rotation_translation();
        Some((at.to_array(), o.transform.rotation))
    }

    /// Puts the time of day on the scene, and over it the weather and the
    /// event.
    fn daytime(&mut self, st: &mut State, stage: &Stage, warnings: &mut Vec<String>) {
        let scene = st.doc.scene();
        if !scene.follows_daytimes {
            return;
        }
        let shows = Shows {
            times: stage
                .daytime
                .iter()
                .map(|t| t.name.as_str())
                .chain(stage.daytime_over.as_deref())
                .collect(),
            over: [&stage.weather, &stage.event]
                .into_iter()
                .flatten()
                .map(String::as_str)
                .collect(),
        };
        let layers = crate::daytimes::layers(&st.doc.times.project, scene, &shows);
        self.background = Sound::of(&layers.iter().map(|l| l.1).collect::<Vec<_>>());
        let said = [
            ("time of day", &stage.daytime_over),
            ("weather", &stage.weather),
            ("event", &stage.event),
        ];
        let said = said
            .into_iter()
            .filter_map(|(kind, name)| Some((kind, name.as_deref()?)));
        let unknown: Vec<_> = said.filter(|(_, n)| !layers.iter().any(|l| l.0 == *n)).collect();
        let layers: Vec<(String, Changes)> = layers.into_iter().map(|(n, l)| (n.to_owned(), l.clone())).collect();
        st.doc.change_now(|scene| {
            if let Some(time) = &stage.daytime {
                set_map_time(scene, map_time(time.light));
            }
            for (name, layer) in &layers {
                let mut wrong = Vec::new();
                self.added.extend(layer.apply(scene, &mut wrong));
                warnings.extend(wrong.into_iter().map(|w| format!("{name}: {w}")));
            }
        });
        for (kind, name) in unknown {
            // Another scene may have changes for it, or its file none.
            let all = self.daytimes.get_or_insert_with(|| scenes_daytimes(&st.project));
            if !all.iter().any(|t| same(t, name)) {
                warnings.push(format!("The project has no {kind} named '{name}'."));
            }
        }
    }

    fn world(&self, st: &mut State, stage: &Stage, warnings: &mut Vec<String>) {
        let scene = st.doc.scene().clone();
        let mut lights: Vec<(ObjectId, &rk_script::stage::Light)> = Vec::new();
        for (name, light) in &stage.lights {
            match find(&scene, name, |c| matches!(c, Content::Light { .. })) {
                Some(id) => lights.push((id, light)),
                None => warnings.push(format!("The scene has no light named '{name}'.")),
            }
        }
        for (group, light) in &stage.light_groups {
            let members: Vec<ObjectId> = scene
                .objects()
                .iter()
                .filter(|o| matches!(&o.content, Content::Light { groups: Some(g), .. } if g.contains(group)))
                .map(|o| o.id)
                .collect();
            if members.is_empty() {
                warnings.push(format!("No light of the scene is in the group '{group}'."));
            }
            lights.extend(members.into_iter().map(|id| (id, light)));
        }
        let mut doors = Vec::new();
        for (name, open) in &stage.doors {
            match find(&scene, name, |c| matches!(c, Content::MapDoor { .. })) {
                Some(id) => doors.push((id, *open)),
                None => warnings.push(format!("The scene has no door named '{name}'.")),
            }
        }
        let mut props = Vec::new();
        for (name, prop) in &stage.props {
            match find(&scene, name, |c| matches!(c, Content::Item | Content::MapPiece { .. })) {
                Some(id) => {
                    let place = prop.at.as_ref().and_then(|p| self.place(&scene, p, warnings));
                    props.push((id, prop.shown, place));
                }
                None => warnings.push(format!("The scene has no prop named '{name}'.")),
            }
        }
        st.doc.change_now(|scene| {
            for (id, light) in lights {
                let Some(o) = scene.get_mut(id) else { continue };
                if let Some(on) = light.on {
                    o.visible = on;
                }
                if let Content::Light { intensity, color, .. } = &mut o.content {
                    if let Some(i) = light.intensity {
                        *intensity = i as f32;
                    }
                    if let Some(c) = light.color {
                        *color = c.map(|v| v as f32);
                    }
                }
            }
            for (id, open) in doors {
                if let Some(Content::MapDoor { open: now, .. }) = scene.get_mut(id).map(|o| &mut o.content) {
                    *now = open;
                }
            }
            for (id, shown, place) in props {
                let Some(o) = scene.get_mut(id) else { continue };
                o.visible = shown;
                if let Some((position, rotation)) = place {
                    o.transform.position = position;
                    o.transform.rotation = rotation;
                }
            }
            if let Some(time) = stage.map_time {
                set_map_time(scene, map_time(time));
            }
        });

        if let Some(shot) = &stage.shot {
            let camera = shot.camera.as_ref().and_then(|name| {
                let found = find(&scene, name, |c| matches!(c, Content::Camera { .. }));
                if found.is_none() {
                    warnings.push(format!("The scene has no camera named '{name}'."));
                }
                found
            });
            if let (Some(id), Some(live)) = (camera, st.live.as_mut()) {
                let lens = match scene.get(id).map(|o| &o.content) {
                    Some(Content::Camera { focal_length, .. }) => *focal_length,
                    _ => 35.0,
                };
                live.place_camera(&camera_at(scene.world(id), shot.fov.map_or(fov_of(lens), |f| f as f32)));
            }
        }
    }

    fn timeline(&mut self, st: &mut State, stage: &Stage, again: bool, warnings: &mut Vec<String>) {
        // A game's Timeline plays on from line to line until the story
        // says something else of it.
        let mut goes_on = false;
        if let Some(game) = self.game.as_mut() {
            goes_on = game.timeline == stage.timeline && !(again && stage.timeline.is_some());
            if !goes_on {
                game.timeline = stage.timeline.clone();
                game.end = None;
            }
            if stage.timeline.is_none() {
                if !goes_on {
                    st.clock = 0.0;
                }
                st.playback = Playback::Playing;
                st.loop_sequence = false;
                return;
            }
        }
        let Some(t) = &stage.timeline else {
            st.playback = Playback::Stopped;
            st.clock = 0.0;
            st.loop_sequence = false;
            return;
        };
        let sequence = &st.doc.scene().sequence;
        let frame_of = |name: &str| sequence.markers.iter().find(|m| m.name == name).map(|m| m.frame);
        let Some(from) = frame_of(&t.section) else {
            warnings.push(format!("The Timeline has no marker named '{}'.", t.section));
            // A story that waits for its end goes on.
            if let Some(game) = self.game.as_mut() {
                game.end = Some(st.clock);
            }
            return;
        };
        // The section ends at its `to`, or at the next marker, or at the
        // sequence's end.
        let next = sequence.markers.iter().map(|m| m.frame).filter(|f| *f > from).min();
        let end_frame = match &t.to {
            Some(to) => frame_of(to).unwrap_or_else(|| {
                warnings.push(format!("The Timeline has no marker named '{to}'."));
                from
            }),
            None => next.unwrap_or((sequence.length * sequence.fps).round() as i32),
        };
        let fps = sequence.fps.max(1.0);
        st.loop_sequence = t.looping;
        if t.looping {
            st.doc
                .change_now(|scene| scene.sequence.loop_range = Some([from, end_frame]));
        }
        if goes_on {
            return;
        }
        if let Some(game) = self.game.as_mut() {
            game.end = (t.playing && !t.looping).then_some(end_frame as f32 / fps);
        }
        // Playing starts the section; held shows its end at once.
        let at = if t.playing { from } else { end_frame };
        crate::timeline::go_to(st, at as f32 / fps);
        st.playback = if t.playing { Playback::Playing } else { Playback::Paused };
    }
}

/// Whether `scene` closed the 3D scene, for a picture or for nothing.
fn flat(stage: &Stage) -> bool {
    stage.pictures.as_ref().is_some_and(|p| p.flat)
}

/// Leaves only the characters on stage of a scene, and what lights them.
fn alone(st: &mut State, stage: &Stage) {
    let scene = st.doc.scene();
    let on: Vec<ObjectId> = stage
        .characters
        .iter()
        .filter_map(|c| find(scene, &c.tag, is_character))
        .collect();
    let around = |o: &crate::scene::Object| match &o.content {
        Content::Character { .. } => !on.contains(&o.id),
        Content::Item | Content::MapPiece { .. } | Content::MapDoor { .. } | Content::Map { .. } => true,
        _ => false,
    };
    let hidden: Vec<ObjectId> = scene.objects().iter().filter(|o| around(o)).map(|o| o.id).collect();
    st.doc.change_now(|scene| {
        for id in hidden {
            if let Some(o) = scene.get_mut(id) {
                o.visible = false;
            }
        }
    });
}

/// The names of the statements among commands, with the character each is
/// about.
fn started(commands: &[rk_script::Command]) -> impl Iterator<Item = (&str, Option<&str>)> {
    commands.iter().filter_map(|c| match c {
        rk_script::Command::Statement { name, values, .. } => Some((name.as_str(), values["tag"].as_str())),
        rk_script::Command::Say { .. } | rk_script::Command::Sound(_) => None,
    })
}

/// The seconds the light takes to change by what `commands` did; None when
/// they leave a change that goes on alone. `moved`: another time of day
/// shows, which takes the `usual` seconds if they do not say, and none if
/// they did not do it, as after a rollback.
pub fn fade(commands: &[rk_script::Command], moved: bool, usual: f64) -> Option<f64> {
    let each = commands.iter().filter_map(|c| {
        let rk_script::Command::Statement { name, values, .. } = c else {
            return None;
        };
        let over = values["over"].as_f64();
        match name.as_str() {
            "clock" | "daytime" | "weather" | "event" if moved => Some(over.unwrap_or(usual)),
            "light" => over.filter(|seconds| *seconds > 0.0),
            _ => None,
        }
    });
    each.reduce(f64::max).or(moved.then_some(0.0))
}

/// What came of showing a stage.
pub struct Shown {
    /// What could not be shown.
    pub warnings: Vec<String>,
    /// Another scene is on show, and builds.
    pub changed: bool,
}

/// The view of the scene's first camera.
pub fn first_camera(scene: &Scene) -> Option<rk_render::Camera> {
    scene.objects().iter().find_map(|o| match &o.content {
        Content::Camera { focal_length, .. } => Some(camera_at(scene.world(o.id), fov_of(*focal_length))),
        _ => None,
    })
}

/// The view a scene opens with in a game when the story names no camera:
/// its first camera's, or else one that frames its first character,
/// wherever the editor looked from.
fn first_view(st: &mut State) {
    let scene = st.doc.scene();
    let camera = first_camera(scene);
    let Some(live) = st.live.as_mut() else { return };
    match camera {
        Some(camera) => live.place_camera(&camera),
        None => live.frame_first(scene),
    }
}

/// Puts the story's face and gaze on a character's pose layer.
fn dress_layer(layer: &mut Option<Box<rk_chara::pose::Layer>>, on: &OnStage, target: Option<ObjectId>) {
    if on.face.is_empty() && on.look.is_none() {
        return;
    }
    let layer = layer.get_or_insert_with(Default::default);
    if !on.face.is_empty() {
        let mut face = layer.face.unwrap_or_default();
        for (name, v) in &on.face {
            let v = *v;
            match name.as_str() {
                "eyebrows" => face.eyebrows = v as i32,
                "eyes" => face.eyes = v as i32,
                "mouth" => face.mouth = v as i32,
                "open" => face.eyes_open = v as f32,
                "mouth_open" => face.mouth_open = v as f32,
                "blink" => face.blink = v != 0.0,
                "tears" => face.tears = v.clamp(0.0, 3.0) as u8,
                "blush" => face.blush = v as f32,
                "hide_highlight" => face.hide_highlight = v != 0.0,
                "eye_y" => face.eye_y = v as f32,
                "eye_small" => face.eye_small = v as f32,
                "shaking" => face.shaking = v != 0.0,
                "tongue" => face.tongue = v as f32,
                _ => {}
            }
        }
        layer.face = Some(face);
    }
    if let Some(look) = &on.look {
        // Studio's patterns: 1 looks at the camera; the eyes' object
        // pattern follows `eyes_target`.
        if look.eyes {
            match target {
                Some(id) => {
                    layer.eyes_look = Some(crate::live::EYES_ON_OBJECT);
                    layer.eyes_target = Some(id.0);
                }
                None => layer.eyes_look = Some(1),
            }
        }
        if look.neck && look.at == "camera" {
            layer.neck_look = Some(1);
        }
    }
}

/// A view from an object's place, along its +Z.
fn camera_at(world: Mat4, fov_y_deg: f32) -> rk_render::Camera {
    let (_, turn, eye) = world.to_scale_rotation_translation();
    let forward = turn * Vec3::Z;
    rk_render::Camera {
        eye,
        target: eye + forward,
        fov_y_deg,
        up: turn * Vec3::Y,
    }
}

/// A story run with no one to answer it, a picture saved at each
/// interaction: `renkatsu --story FILE --story-shots DIR`, to check a
/// story on the real scene (inside a headless compositor, so no window
/// shows). Menus take their first choice.
pub struct StoryRun {
    story: rk_script::RemoteStory,
    view: StoryView,
    actors: BTreeSet<String>,
    dir: PathBuf,
    phase: Phase,
    shot: u32,
    /// What the interaction pictured shows, for the run's log.
    line: String,
    reply: rk_script::Reply,
    log: Vec<String>,
}

enum Phase {
    Next,
    /// Frames left for the view to take the stage.
    Settle(u32),
    Capture,
    Done,
}

/// Frames the view gets to build and settle a changed stage.
const SETTLE_FRAMES: u32 = 40;

impl StoryRun {
    pub fn start(st: &State, file: &Path, dir: PathBuf) -> anyhow::Result<StoryRun> {
        use anyhow::Context;
        let text = std::fs::read_to_string(file).with_context(|| format!("reading {}", file.display()))?;
        let name = file
            .file_name()
            .map(|n| n.to_string_lossy().into_owned())
            .unwrap_or_default();
        let script = rk_script::Script::load([(name.as_str(), text.as_str())], &rk_script::Registry::renkatsu());
        let mut problems: Vec<String> = script.diagnostics.iter().map(|d| d.to_string()).collect();
        if !problems.is_empty() {
            anyhow::bail!("{} does not parse:\n{}", file.display(), problems.join("\n"));
        }
        problems.extend(
            script
                .lint_project(&project_names(&st.project))
                .iter()
                .map(|d| d.to_string()),
        );
        for p in &problems {
            eprintln!("lint: {p}");
        }
        std::fs::create_dir_all(&dir).with_context(|| format!("making {}", dir.display()))?;
        let actors = script.actor_tags();
        // The story runs in the player, a process of its own. The script
        // was named on the command line, which trusts it for this run.
        let mut command = std::process::Command::new(crate::player::program());
        command
            .arg("--host")
            .arg("--trust-once")
            .arg("--project")
            .arg(&st.project.root)
            .arg("--script")
            .arg(file);
        let story = rk_script::RemoteStory::start(command)
            .with_context(|| format!("starting {}", crate::player::program().display()))?;
        Ok(StoryRun {
            story,
            view: StoryView::default(),
            actors,
            dir,
            phase: Phase::Next,
            shot: 0,
            line: String::new(),
            reply: rk_script::Reply::Continue,
            log: problems.iter().map(|p| format!("lint: {p}")).collect(),
        })
    }

    /// Moves the run on by a frame. True once it is over.
    pub fn frame(&mut self, st: &mut State, ctx: &egui::Context) -> bool {
        use rk_script::{Event, Message};
        ctx.request_repaint();
        // Pictures wait for the builds a change starts.
        let building = match st.live.as_mut() {
            Some(live) => {
                live.patient = true;
                live.building()
            }
            None => false,
        };
        match self.phase {
            Phase::Done => return true,
            Phase::Next => match self.story.next_message() {
                Some(Message::Event(Event::Interact { stage, interaction, .. })) => {
                    for w in self.view.apply(st, &stage, &self.actors, &[]).warnings {
                        self.log.push(format!("warning: {w}"));
                    }
                    (self.line, self.reply) = crate::player::tell(&interaction);
                    self.phase = Phase::Settle(SETTLE_FRAMES);
                }
                Some(Message::Event(Event::Ended { .. })) | None => return self.finish("ended"),
                Some(Message::Event(Event::Failed { error, .. })) => return self.finish(&format!("failed: {error}")),
                Some(Message::Error(why)) => return self.finish(&format!("failed: {why}")),
                Some(Message::Printed(line)) => self.log.push(format!("printed: {line}")),
                Some(Message::Event(_)) => {}
            },
            Phase::Settle(_) if building => {}
            Phase::Settle(0) => {
                ctx.send_viewport_cmd(egui::ViewportCommand::Screenshot(Default::default()));
                self.phase = Phase::Capture;
            }
            Phase::Settle(n) => self.phase = Phase::Settle(n - 1),
            Phase::Capture => {
                let shot = ctx.input(|i| {
                    i.raw.events.iter().find_map(|e| match e {
                        egui::Event::Screenshot { image, .. } => Some(image.clone()),
                        _ => None,
                    })
                });
                if let Some(image) = shot {
                    self.shot += 1;
                    let path = self.dir.join(format!("{:03}.png", self.shot));
                    if let Err(e) = crate::save_png(&path, &image) {
                        self.log
                            .push(format!("warning: could not save {}: {e:#}", path.display()));
                    }
                    self.log.push(format!("{:03} {}", self.shot, self.line));
                    self.story.reply(&self.reply);
                    self.phase = Phase::Next;
                }
            }
        }
        false
    }

    fn finish(&mut self, how: &str) -> bool {
        self.phase = Phase::Done;
        self.log.push(how.to_string());
        let text = self.log.join("\n") + "\n";
        let path = self.dir.join("story.txt");
        if let Err(e) = std::fs::write(&path, &text) {
            eprintln!("could not write {}: {e}", path.display());
        }
        eprint!("{text}");
        true
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    use crate::scene::Document;
    use rk_script::stage::{Light, Look};

    fn studio() -> (State, ObjectId, ObjectId) {
        let mut doc = Document::new(Scene::new());
        let chan = doc.add_character("Chan", PathBuf::from("Characters/chan.png"));
        let door = doc.add("Door", Content::Item);
        doc.change_now(|scene| scene.get_mut(door).unwrap().transform.position = [1.0, 0.0, 2.0]);
        let st = State::new(Project::none(), doc.scene().clone());
        (st, chan, door)
    }

    #[test]
    fn a_change_of_light_takes_the_time_it_says_or_the_usual() {
        let did = |name: &str, values: serde_json::Value| rk_script::Command::Statement {
            id: Default::default(),
            name: name.into(),
            line: String::new(),
            values,
        };
        let null = || serde_json::Value::Null;
        let over = |seconds: f64| serde_json::json!({ "over": seconds });
        assert_eq!(fade(&[], false, 1.5), None);
        assert_eq!(fade(&[], true, 1.5), Some(0.0), "a rollback");
        assert_eq!(fade(&[did("show", over(2.0))], false, 1.5), None);
        assert_eq!(fade(&[did("clock", null())], true, 1.5), Some(1.5));
        assert_eq!(fade(&[did("clock", null())], false, 1.5), None, "ten minutes later");
        assert_eq!(fade(&[did("daytime", over(3.0))], true, 1.5), Some(3.0));
        assert_eq!(fade(&[did("clock", over(0.0))], true, 1.5), Some(0.0));
        assert_eq!(fade(&[did("light", null())], false, 1.5), None);
        assert_eq!(fade(&[did("light", over(1.0))], false, 1.5), Some(1.0));
    }

    #[test]
    fn a_stage_shows_on_the_scene_and_goes_back_as_saved() {
        let (mut st, chan, _) = studio();
        let key = find(st.doc.scene(), "Key light", |c| matches!(c, Content::Light { .. })).unwrap();
        let actors = BTreeSet::from(["chan".to_string()]);
        let stage = Stage {
            characters: vec![OnStage {
                tag: "chan".into(),
                clothes: BTreeMap::from([("top".into(), Clothing::Off), ("socks".into(), Clothing::Half)]),
                outfit: Some(2),
                face: BTreeMap::from([("blush".into(), 1.0), ("eyes".into(), 3.0)]),
                look: Some(Look {
                    at: "camera".into(),
                    eyes: true,
                    neck: true,
                }),
                at: Some("Door".into()),
                ..Default::default()
            }],
            lights: BTreeMap::from([(
                "Key light".into(),
                Light {
                    on: Some(false),
                    intensity: Some(2.0),
                    color: None,
                },
            )]),
            ..Default::default()
        };
        let mut view = StoryView::default();
        assert_eq!(view.apply(&mut st, &stage, &actors, &[]).warnings, Vec::<String>::new());
        let scene = st.doc.scene();
        let o = scene.get(chan).unwrap();
        assert!(o.visible);
        assert_eq!(o.transform.position, [1.0, 0.0, 2.0]);
        let Content::Character {
            clothes,
            outfit,
            pose_layer,
            ..
        } = &o.content
        else {
            panic!()
        };
        assert_eq!((clothes[0], clothes[6], *outfit), (3, 1, 2));
        let layer = pose_layer.as_ref().unwrap();
        let face = layer.face.unwrap();
        assert_eq!((face.blush, face.eyes), (1.0, 3));
        assert_eq!((layer.eyes_look, layer.neck_look), (Some(1), Some(1)));
        let key_light = scene.get(key).unwrap();
        assert!(!key_light.visible);
        assert!(matches!(key_light.content, Content::Light { intensity, .. } if intensity == 2.0));

        // Off stage, an actor hides; what the stage no longer says is back
        // as saved.
        let empty = Stage::default();
        view.apply(&mut st, &empty, &actors, &[]);
        let scene = st.doc.scene();
        let o = scene.get(chan).unwrap();
        assert!(!o.visible);
        let Content::Character {
            clothes,
            outfit,
            pose_layer,
            ..
        } = &o.content
        else {
            panic!()
        };
        assert_eq!((clothes[0], *outfit, pose_layer.is_none()), (0, 0, true));
        assert!(scene.get(key).unwrap().visible);
    }

    #[test]
    fn the_scene_looks_as_the_clock_says() {
        use rk_script::stage::{Daytime, MapTime as Said};
        let (mut st, ..) = studio();
        let map = st.doc.add("Yard", Content::map("Maps/Yard.rkmap".into(), MapTime::Day));
        st.doc.change_now(|scene| {
            let own = "[fog]\nvisibility = 20\n[sound]\nbackground = \"Sounds/rain.ogg\"";
            scene.daytimes.insert("Night".into(), toml::from_str(own).unwrap());
        });
        st.saved = st.doc.scene().clone();
        let shared = toml::from_str("[map]\nlight_intensity = 0.25").unwrap();
        st.doc.times.project.insert("night".into(), shared);
        let look = |st: &State| {
            let scene = st.doc.scene();
            let Content::Map {
                time, light_intensity, ..
            } = scene.get(map).unwrap().content
            else {
                panic!()
            };
            let fogs = scene.objects().iter().filter(|o| o.name == "Fog").count();
            (time, light_intensity, fogs)
        };
        let at = |name: &str, light, map_time| Stage {
            daytime: Some(Daytime {
                name: name.into(),
                light,
            }),
            map_time,
            ..Default::default()
        };
        let (mut view, none) = (StoryView::default(), BTreeSet::new());
        for _ in 0..2 {
            view.apply(&mut st, &at("Night", Said::Night, None), &none, &[]);
            assert_eq!(look(&st), (MapTime::Night, 0.25, 1));
            assert_eq!(view.background, Some(("Sounds/rain.ogg".into(), 1.0)));
        }
        view.apply(&mut st, &at("Night", Said::Night, Some(Said::Evening)), &none, &[]);
        assert_eq!(look(&st), (MapTime::Evening, 0.25, 1));
        view.apply(&mut st, &at("Dawn", Said::Evening, None), &none, &[]);
        assert_eq!((look(&st), &view.background), ((MapTime::Evening, 1.0, 0), &None));
        view.apply(&mut st, &Stage::default(), &none, &[]);
        assert_eq!(look(&st), (MapTime::Day, 1.0, 0));
    }

    #[test]
    fn a_time_without_hours_goes_over_the_clocks() {
        use rk_script::stage::{Daytime, MapTime as Said};
        let (mut st, ..) = studio();
        let map = st.doc.add("Yard", Content::map("Maps/Yard.rkmap".into(), MapTime::Day));
        st.saved = st.doc.scene().clone();
        let time = |text: &str| toml::from_str::<Changes>(text).unwrap();
        let night = "[map]\nlight_intensity = 0.25\n[fog]\nvisibility = 20\n[sound]\nbackground = \"Sounds/owl.ogg\"";
        let project = &mut st.doc.times.project;
        project.insert("Night".into(), time(night));
        project.insert(
            "Storm".into(),
            time("[fog]\nvisibility = 5\n[sound]\nbackground = \"Sounds/rain.ogg\""),
        );
        let at = |over: Option<&str>| Stage {
            daytime: Some(Daytime {
                name: "Night".into(),
                light: Said::Night,
            }),
            daytime_over: over.map(str::to_owned),
            ..Default::default()
        };
        let look = |st: &State| {
            let scene = st.doc.scene();
            let Content::Map {
                time, light_intensity, ..
            } = scene.get(map).unwrap().content
            else {
                panic!()
            };
            let fog: Vec<_> = scene.objects().iter().filter(|o| o.name == "Fog").collect();
            let fog = toml::Table::try_from(&fog[..1][0].content).unwrap().to_string();
            (time, light_intensity, fog)
        };
        let (mut view, none) = (StoryView::default(), BTreeSet::new());
        view.apply(&mut st, &at(None), &none, &[]);
        let calm = look(&st);
        let shown = view.apply(&mut st, &at(Some("storm")), &none, &[]);
        assert_eq!(shown.warnings, [""; 0]);
        let storm = look(&st);
        assert_eq!((storm.0, storm.1), (MapTime::Night, 0.25));
        assert_ne!(storm.2, calm.2);
        assert_eq!(view.background, Some(("Sounds/rain.ogg".into(), 1.0)));
        view.apply(&mut st, &at(None), &none, &[]);
        assert_eq!(
            (look(&st), view.background.clone().unwrap().0),
            (calm, "Sounds/owl.ogg".into())
        );
        let shown = view.apply(&mut st, &at(Some("Strom")), &none, &[]);
        assert_eq!(shown.warnings, ["The project has no time of day named 'Strom'."]);
        st.doc.change_now(|scene| scene.follows_daytimes = false);
        st.saved = st.doc.scene().clone();
        let shown = view.apply(&mut st, &at(Some("Storm")), &none, &[]);
        assert_eq!((shown.warnings.len(), &view.background), (0, &None));
        assert!(!st.doc.scene().objects().iter().any(|o| o.name == "Fog"));
    }

    #[test]
    fn weather_and_event_go_over_the_time_in_a_game() {
        use rk_script::stage::{Daytime, MapTime as Said};
        let (mut st, ..) = studio();
        let map = st.doc.add("Yard", Content::map("Maps/Yard.rkmap".into(), MapTime::Day));
        st.saved = st.doc.scene().clone();
        for (name, text) in [
            ("Night", "[map]\nlight_intensity = 0.25\n[sound]\nbackground = \"Sounds/owl.ogg\""),
            (
                "Rain",
                "[map]\nlight_intensity = 0.5\n[sound]\nbackground = \"Sounds/rain.ogg\"\n[at.Night.map]\nlight_intensity = 0.1",
            ),
            ("Blackout", "[map]\nlight_intensity = 0.0"),
        ] {
            st.doc.times.project.insert(name.into(), toml::from_str(text).unwrap());
        }
        let (mut view, none) = (StoryView::default(), BTreeSet::new());
        let mut look = |time: &str, weather: Option<&str>, event: Option<&str>| {
            let stage = Stage {
                daytime: Some(Daytime {
                    name: time.into(),
                    light: Said::Night,
                }),
                weather: weather.map(str::to_owned),
                event: event.map(str::to_owned),
                ..Default::default()
            };
            let shown = view.apply(&mut st, &stage, &none, &[]);
            let Content::Map { light_intensity, .. } = st.doc.scene().get(map).unwrap().content else {
                panic!()
            };
            let sound = view.background.clone().map(|b| b.0).unwrap_or_default();
            (light_intensity, sound, shown.warnings)
        };
        let (owl, rain) = ("Sounds/owl.ogg".to_owned(), "Sounds/rain.ogg".to_owned());
        assert_eq!(look("Night", None, None), (0.25, owl.clone(), vec![]));
        assert_eq!(look("Night", Some("rain"), None), (0.1, rain.clone(), vec![]));
        assert_eq!(look("Dawn", Some("Rain"), None), (0.5, rain.clone(), vec![]));
        assert_eq!(look("Night", Some("Rain"), Some("Blackout")), (0.0, rain, vec![]));
        let wrong = vec!["The project has no event named 'Blakout'.".to_owned()];
        assert_eq!(look("Night", None, Some("Blakout")), (0.25, owl, wrong));
    }

    #[test]
    fn missing_names_are_told() {
        let (mut st, _, _) = studio();
        let stage = Stage {
            characters: vec![OnStage {
                tag: "aoi".into(),
                ..Default::default()
            }],
            doors: BTreeMap::from([("Gate".into(), true)]),
            ..Default::default()
        };
        let warnings = StoryView::default()
            .apply(&mut st, &stage, &BTreeSet::new(), &[])
            .warnings;
        assert_eq!(
            warnings,
            [
                "The scene has no character named 'aoi'.",
                "The scene has no door named 'Gate'."
            ]
        );
    }

    #[test]
    fn scene_names_are_lower_case_stems() {
        assert_eq!(scene_name("Scenes/Great  hall.rkscene"), "great hall");
        assert_eq!(scene_name("Scenes/Night/Roof.rkscene"), "roof");
    }

    #[test]
    fn a_full_frame_lens_of_35_mm_sees_about_38_degrees() {
        assert!((fov_of(35.0) - 37.85).abs() < 0.01, "{}", fov_of(35.0));
    }

    #[test]
    fn a_game_starts_in_its_start_scene_and_the_main_menu_goes_back_there() {
        let (mut st, _, _) = studio();
        let scene = st.doc.scene().clone();
        let first = Some("Scenes/First.rkscene".to_owned());
        let mut view = StoryView::playing(&mut st, "Scenes/A.rkscene".into(), scene).starts_in(first);
        let none = BTreeSet::new();
        assert!(view.apply(&mut st, &Stage::default(), &none, &[]).changed);
        assert_eq!(view.shown(), "Scenes/First.rkscene");
        let hall = Stage {
            scene: Some("Scenes/Hall.rkscene".into()),
            ..Default::default()
        };
        view.apply(&mut st, &hall, &none, &[]);
        assert_eq!(view.shown(), "Scenes/Hall.rkscene");
        assert!(view.apply(&mut st, &Stage::default(), &none, &[]).changed);
        assert_eq!(view.shown(), "Scenes/First.rkscene");
    }

    #[test]
    fn in_a_game_the_timeline_plays_on_from_line_to_line() {
        let (mut st, _, _) = studio();
        let marker = |name: &str, frame| crate::sequence::Marker {
            name: name.into(),
            frame,
            kind: Default::default(),
        };
        let mut scene = st.doc.scene().clone();
        scene.sequence.markers = vec![marker("enter", 30), marker("kiss", 90)];
        let mut view = StoryView::playing(&mut st, "Scenes/A.rkscene".into(), scene);
        let none = BTreeSet::new();
        assert!(view.rests() && view.shows_edited());
        assert_eq!(st.playback, Playback::Playing);
        // With no Timeline the clock runs on under the lines.
        st.clock = 7.0;
        view.apply(&mut st, &Stage::default(), &none, &[]);
        assert_eq!(st.clock, 7.0);
        let stage = Stage {
            timeline: Some(rk_script::stage::TimelinePlay {
                section: "enter".into(),
                to: None,
                looping: false,
                playing: true,
            }),
            ..Default::default()
        };
        let play = [rk_script::Command::Statement {
            id: Default::default(),
            name: "timeline play".into(),
            line: String::new(),
            values: Default::default(),
        }];
        view.apply(&mut st, &stage, &none, &play);
        assert_eq!((st.clock, view.end(), view.rests()), (1.0, Some(3.0), false));
        st.clock = 2.0;
        view.apply(&mut st, &stage, &none, &[]);
        assert_eq!(st.clock, 2.0);
        // Played again, it starts over; and with none the scene rests.
        view.apply(&mut st, &stage, &none, &play);
        assert_eq!(st.clock, 1.0);
        view.apply(&mut st, &Stage::default(), &none, &[]);
        assert_eq!((st.clock, st.playback), (0.0, Playback::Playing));
        assert!(view.rests());
    }
}
