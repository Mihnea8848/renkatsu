// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Templates: what a project starts with, and what can be added to one
//! later. A template is a manifest, `template.toml`, naming the scenes it
//! makes and the game settings it starts with; a template of the user's
//! own, or of a package, is a folder holding the manifest and the files it
//! copies. Four come with Renkatsu; the user's are in the `templates` folder
//! beside the settings file. No project has a type: a template only adds.

use crate::project::{GameSettings, Project, SCENES, SCENE_EXTENSION, STORY};
use crate::scene::Scene;
use anyhow::{Context, Result};
use serde::Deserialize;
use std::path::{Path, PathBuf};

/// The manifest's name inside a template folder.
pub const MANIFEST: &str = "template.toml";
/// The picture a template folder may hold, shown when choosing it.
pub const PREVIEW: &str = "preview.png";

/// The templates that come with Renkatsu.
pub const BUILT_IN: [&str; 4] = [
    include_str!("../templates/ready.toml"),
    include_str!("../templates/novel.toml"),
    include_str!("../templates/lights.toml"),
    include_str!("../templates/empty.toml"),
];

/// The files of the Visual novel template.
const NOVEL: [(&str, &str); 5] = [
    ("Story/script.rks", include_str!("../templates/novel/script.rks")),
    (
        "Poses/Standing.rkpose",
        include_str!("../templates/novel/Standing.rkpose"),
    ),
    (
        "Scenes/Bedroom.rkscene",
        include_str!("../templates/novel/Bedroom.rkscene"),
    ),
    (
        "Scenes/Courtyard.rkscene",
        include_str!("../templates/novel/Courtyard.rkscene"),
    ),
    (
        "Scenes/Library.rkscene",
        include_str!("../templates/novel/Library.rkscene"),
    ),
];

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Template {
    pub name: String,
    #[serde(default)]
    pub description: String,
    /// Its symbol, by name: `user`, `light`, `empty`, `book` or
    /// `walk`.
    #[serde(default)]
    pub icon: String,
    /// The name of the project the home page makes of it.
    #[serde(default)]
    pub sample: String,
    /// The scenes it makes, in order; the first is where a new project
    /// starts.
    #[serde(default, rename = "scene")]
    pub scenes: Vec<TemplateScene>,
    /// What the default character is called in its story, when it has one.
    #[serde(default)]
    pub character: Option<String>,
    /// The maps of its scenes. What is not installed is left out.
    #[serde(default, rename = "map")]
    pub maps: Vec<TemplateMap>,
    /// Project settings a new project takes over the defaults.
    #[serde(default)]
    pub game: toml::Table,
    /// The folder of a template of the user's own, whose files it copies.
    #[serde(skip)]
    pub folder: Option<PathBuf>,
    /// The files of one that comes with Renkatsu, by their place in the
    /// project.
    #[serde(skip)]
    pub files: &'static [(&'static str, &'static str)],
}

/// A map of the game, or of Starter Content, around a scene.
#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct TemplateMap {
    pub scene: String,
    /// The map's bundle.
    pub bundle: String,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct TemplateScene {
    pub name: String,
    /// The default character stands in it, when there is one.
    #[serde(default)]
    pub default_character: bool,
    /// It has no light and no effects either.
    #[serde(default)]
    pub empty: bool,
    /// Where the default character stands, and how.
    #[serde(default)]
    pub stage: Option<Stage>,
}

/// The place the default character stands in: a map of the game, or of
/// Starter Content, her pose and the view of her. What is not installed is
/// left out.
#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Stage {
    /// The map's bundle.
    pub map: String,
    pub time: crate::scene::MapTime,
    pub at: [f32; 3],
    /// Where she faces, in degrees around the vertical axis.
    pub turn: f32,
    pub eye: [f32; 3],
    pub target: [f32; 3],
    pub pose: StagePose,
    pub layer: rk_chara::pose::Layer,
}

/// An animation of the game's list.
#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct StagePose {
    pub name: String,
    pub group: String,
    pub category: String,
    pub bundle: String,
    pub controller: String,
    pub state: String,
}

impl TemplateScene {
    /// The scene as the home page shows it before it is made.
    pub fn summary(&self) -> crate::project::SceneSummary {
        let map = self.stage.as_ref().and_then(|s| Path::new(&s.map).file_stem());
        crate::project::SceneSummary {
            file: String::new(),
            name: self.name.clone(),
            saved: 0,
            characters: usize::from(self.default_character),
            length: None,
            map: map.map(|m| crate::bones::capitalised(&m.to_string_lossy())),
            picture: None,
            place: crate::project::ScenePlace::First,
        }
    }
}

impl Template {
    pub fn glyph(&self) -> &'static str {
        use egui_phosphor::regular as icon;
        match self.icon.as_str() {
            "user" => icon::USER,
            "users" => icon::USERS,
            "light" => icon::LIGHTBULB,
            "book" => icon::BOOK_OPEN_TEXT,
            "walk" => icon::PERSON_SIMPLE_WALK,
            "empty" => icon::FILE,
            _ => icon::FOLDER_SIMPLE,
        }
    }

    pub fn sample_name(&self) -> &str {
        match self.sample.is_empty() {
            true => &self.name,
            false => &self.sample,
        }
    }

    /// Whether it needs the default character, which comes from the game
    /// or from Starter Content.
    pub fn wants_default_character(&self) -> bool {
        self.scenes.iter().any(|s| s.default_character)
    }

    /// Why it can not be added to a project: its scenes and its story only
    /// work together, and a game has one start.
    pub fn clash(&self, project: &Project) -> Option<String> {
        if self.files.is_empty() {
            return None;
        }
        if !crate::editor::scripts(project).is_empty() {
            return Some("The project has a story already.".to_owned());
        }
        let there = self.files.iter().find(|(rel, _)| project.root.join(rel).exists());
        there.map(|(rel, _)| format!("The project has {rel} already."))
    }

    /// Its picture, for a template folder that has one.
    pub fn preview(&self) -> Option<PathBuf> {
        self.folder.as_ref().map(|f| f.join(PREVIEW)).filter(|p| p.is_file())
    }

    /// The game settings a new project made from it starts with.
    pub fn game_settings(&self, base: &GameSettings) -> Result<GameSettings> {
        let mut table = toml::Table::try_from(base)?;
        table.extend(self.game.clone());
        table
            .try_into()
            .with_context(|| format!("the game settings of the template {}", self.name))
    }
}

/// The Add template window: each template with its description and an
/// Add button.
pub fn show_window(ctx: &egui::Context, k: &crate::state::Look, st: &mut crate::state::State) {
    use crate::widgets;
    use egui::{Pos2, Sense, Vec2};
    if !st.add_template_open {
        return;
    }
    let mut open = true;
    let mut chosen = None;
    let t = &k.t;
    widgets::modal_window(ctx, k, "Add template", 520.0, &mut open, |ui| {
        for (i, template) in list().iter().enumerate() {
            let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), 52.0), Sense::hover());
            let p = ui.painter();
            widgets::glyph(
                p,
                k,
                Pos2::new(rect.left() + 16.0, rect.center().y),
                template.glyph(),
                20.0,
                t.text,
            );
            p.text(
                Pos2::new(rect.left() + 40.0, rect.center().y - 9.0),
                egui::Align2::LEFT_CENTER,
                &template.name,
                k.bold(k.d.text),
                t.text_bright,
            );
            let clash = template.clash(&st.project);
            p.text(
                Pos2::new(rect.left() + 40.0, rect.center().y + 10.0),
                egui::Align2::LEFT_CENTER,
                clash.as_ref().unwrap_or(&template.description),
                k.small(),
                t.text_dim,
            );
            let button = egui::Rect::from_center_size(
                Pos2::new(rect.right() - 45.0, rect.center().y),
                Vec2::new(90.0, k.field()),
            );
            if widgets::action_button(
                ui,
                k,
                button,
                ui.id().with(("add template", i)),
                None,
                "Add",
                clash.is_none(),
            )
            .clicked()
            {
                chosen = Some(i);
            }
            widgets::hair_h(ui.painter(), rect.left(), rect.right(), rect.bottom(), t.line);
        }
    });
    st.add_template_open = open && chosen.is_none();
    if let Some(i) = chosen {
        st.ask(crate::state::Command::AddTemplate(i), ctx);
    }
}

static LIST: std::sync::Mutex<Vec<Template>> = std::sync::Mutex::new(Vec::new());

/// Every template, as last read: see `all`.
pub fn list() -> Vec<Template> {
    let mut list = LIST.lock().unwrap_or_else(|e| e.into_inner());
    if list.is_empty() {
        *list = all();
    }
    list.clone()
}

/// Reads the templates again, for one the user added or took away.
pub fn refresh() {
    *LIST.lock().unwrap_or_else(|e| e.into_inner()) = all();
}

/// The folder the user's own templates are in.
pub fn user_folder() -> Option<PathBuf> {
    crate::settings::Settings::path().and_then(|p| p.parent().map(|d| d.join("templates")))
}

/// Every template: those that come with Renkatsu, then the user's and
/// those of packages, by name. A folder whose manifest cannot be read is
/// left out. The ready scene is the one of its package once that is there.
pub fn all() -> Vec<Template> {
    let mut list: Vec<Template> = BUILT_IN
        .iter()
        .map(|text| toml::from_str(text).expect("a template that comes with Renkatsu reads"))
        .collect();
    list[1].files = &NOVEL;
    if let Some(folder) = user_folder() {
        list.extend(in_folder(&folder));
    }
    let packages = rk_packages::store::Store::user().map(|s| s.installed());
    from_packages(&mut list, packages.unwrap_or_default());
    list
}

/// Adds the templates of packages to the list, the ready scene in the
/// place of the one that comes with Renkatsu.
fn from_packages(list: &mut Vec<Template>, packages: Vec<rk_packages::store::Installed>) {
    for package in packages {
        let found = in_folder(&package.dir.join(rk_packages::manifest::folder::TEMPLATES));
        if package.manifest.id == rk_packages::READY_SCENE {
            list.splice(..found.len().min(1), found.into_iter().take(1));
        } else {
            list.extend(found);
        }
    }
}

/// The templates in the folders below `folder`, by name.
pub fn in_folder(folder: &Path) -> Vec<Template> {
    let mut found: Vec<Template> = std::fs::read_dir(folder)
        .into_iter()
        .flatten()
        .flatten()
        .filter_map(|entry| {
            let dir = entry.path();
            let text = std::fs::read_to_string(dir.join(MANIFEST)).ok()?;
            let mut template: Template = toml::from_str(&text).ok()?;
            template.folder = Some(dir);
            Some(template)
        })
        .collect();
    found.sort_by_key(|t| crate::content::natural(&t.name));
    found
}

/// What adding a template did to a project.
#[derive(Debug, Default, PartialEq)]
pub struct Added {
    /// The scenes it made or copied, relative to the project; the first is
    /// where a new project starts.
    pub scenes: Vec<String>,
    /// The scene the default character goes in.
    pub character_scene: Option<String>,
    /// The maps of those scenes, by the names these have in the project.
    pub maps: Vec<TemplateMap>,
    /// Files the project had already, which were kept as they were.
    pub kept: Vec<String>,
}

impl Project {
    /// Adds a template's content: its files, where the project has none of
    /// the same name, and its scenes, under free names. Without a
    /// `character` its story goes on without one.
    pub fn add_template(&mut self, template: &Template, character: bool) -> Result<Added> {
        let mut added = Added::default();
        // The scenes as the template names them, and as they were saved.
        let mut named: Vec<(String, String)> = Vec::new();
        for (rel, text) in template.files {
            let target = self.root.join(rel);
            if let Some(dir) = target.parent() {
                std::fs::create_dir_all(dir).with_context(|| format!("creating {}", dir.display()))?;
            }
            let story = rel.starts_with(STORY);
            let text = if story && !character {
                alone(text)
            } else {
                (*text).to_owned()
            };
            std::fs::write(&target, text).with_context(|| format!("writing {rel}"))?;
            if rel.starts_with(SCENES) {
                named.push(((*rel).to_owned(), (*rel).to_owned()));
            }
        }
        if let Some(folder) = &template.folder {
            let mut files = Vec::new();
            walk(folder, folder, &mut files)?;
            files.sort();
            for rel in files {
                if rel == MANIFEST || rel == PREVIEW {
                    continue;
                }
                let target = self.root.join(&rel);
                if target.exists() {
                    added.kept.push(rel);
                    continue;
                }
                if let Some(dir) = target.parent() {
                    std::fs::create_dir_all(dir).with_context(|| format!("creating {}", dir.display()))?;
                }
                std::fs::copy(folder.join(&rel), &target).with_context(|| format!("copying {rel}"))?;
                if rel.starts_with(&format!("{SCENES}/")) && rel.ends_with(&format!(".{SCENE_EXTENSION}")) {
                    named.push((rel.clone(), rel));
                }
            }
        }
        for scene in &template.scenes {
            let holds = if scene.empty { Scene::empty() } else { Scene::new() };
            let rel = self.create_scene_with(SCENES, &scene.name, holds)?;
            if scene.default_character && added.character_scene.is_none() {
                added.character_scene = Some(rel.clone());
            }
            named.push((format!("{SCENES}/{}.{SCENE_EXTENSION}", scene.name), rel));
        }
        // A scene the project had already keeps the map it has.
        let map = |m: &TemplateMap| {
            let (_, scene) = named.iter().rev().find(|(name, _)| *name == m.scene)?;
            Some(TemplateMap {
                scene: scene.clone(),
                bundle: m.bundle.clone(),
            })
        };
        added.maps = template.maps.iter().filter_map(map).collect();
        added.scenes = named.into_iter().map(|(_, rel)| rel).collect();
        Ok(added)
    }
}

/// The story of the Visual novel template for a project without a
/// character. A flag of the scene is clicked in place of her.
fn alone(story: &str) -> String {
    let card = "    card \"Characters/Aki.png\"\n";
    let hint = "    # Import a character and name its file here:\n    #     card \"Characters/Aki.png\"\n";
    let mut story = story.replacen(card, hint, 1);
    for (flag, place) in [("Path", "Courtyard"), ("Aisle", "Library")] {
        let talk = format!("\"{flag}\" caption \"Talk\" mark talk if renkatsu.where(\"aki\") == \"{place}\":");
        story = story.replacen("aki caption \"Talk\":", &talk, 1);
    }
    story
}

/// The files below `dir`, relative to `root`, with forward slashes.
fn walk(root: &Path, dir: &Path, files: &mut Vec<String>) -> Result<()> {
    for entry in std::fs::read_dir(dir).with_context(|| format!("reading {}", dir.display()))? {
        let path = entry?.path();
        if path.is_dir() {
            walk(root, &path, files)?;
        } else if let Ok(rel) = path.strip_prefix(root) {
            files.push(rel.to_string_lossy().replace('\\', "/"));
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_templates_that_come_with_renkatsu_read() {
        let names: Vec<String> = BUILT_IN
            .iter()
            .map(|t| toml::from_str::<Template>(t).unwrap().name)
            .collect();
        assert_eq!(names, ["Ready scene", "Visual novel", "Only lights", "Empty"]);
        let ready: Template = toml::from_str(BUILT_IN[0]).unwrap();
        assert!(ready.wants_default_character());
        assert!(ready.scenes[0].stage.is_some());
    }

    #[test]
    fn the_ready_scene_of_a_package_takes_the_first_place() {
        let home = std::env::temp_dir().join(format!("renkatsu-packaged-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        let package = |id: &str, template: &str| {
            let dir = home.join(id);
            let folder = dir.join("templates").join(template);
            std::fs::create_dir_all(&folder).unwrap();
            std::fs::write(folder.join(MANIFEST), format!("name = \"{template}\"\n")).unwrap();
            let manifest =
                format!("format = 1\nid = \"{id}\"\nname = \"{id}\"\nversion = \"1.0.0\"\nkind = \"custom\"\nrequires_renkatsu = \"0.4.0\"\n");
            std::fs::write(dir.join(rk_core::PACKAGE_FILE), manifest).unwrap();
            rk_packages::store::Installed::read(&dir).unwrap()
        };
        let mut list: Vec<Template> = BUILT_IN.iter().map(|t| toml::from_str(t).unwrap()).collect();
        let packages = vec![package("novels", "Novel"), package(rk_packages::READY_SCENE, "Shrine")];
        from_packages(&mut list, packages);
        let names: Vec<&str> = list.iter().map(|t| t.name.as_str()).collect();
        assert_eq!(names, ["Shrine", "Visual novel", "Only lights", "Empty", "Novel"]);
        assert!(list[0].folder.is_some() && !list[0].wants_default_character());
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn an_empty_project_has_nothing_in_its_scene() {
        let home = std::env::temp_dir().join(format!("renkatsu-empty-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        for (n, holds) in [(2, true), (3, false)] {
            let template: Template = toml::from_str(BUILT_IN[n]).unwrap();
            let mut project = Project::create(&home.join(&template.name), &template.name).unwrap();
            let added = project.add_template(&template, true).unwrap();
            let scene = project.read_scene_at(&added.scenes[0]).unwrap();
            assert_eq!(!scene.objects().is_empty(), holds, "{}", template.name);
        }
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn the_visual_novel_holds_all_that_its_story_names() {
        let home = std::env::temp_dir().join(format!("renkatsu-novel-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        let novel = Template {
            files: &NOVEL,
            ..toml::from_str(BUILT_IN[1]).unwrap()
        };
        for character in [true, false] {
            let mut project = Project::create(&home.join(character.to_string()), "N").unwrap();
            assert_eq!(novel.clash(&project), None);
            let added = project.add_template(&novel, character).unwrap();
            assert_eq!(added.scenes[0], "Scenes/Bedroom.rkscene");
            assert!(novel.maps.iter().all(|m| added.scenes.contains(&m.scene)));
            if character {
                std::fs::write(project.root.join("Characters/Aki.png"), "").unwrap();
            }
            let story = std::fs::read_to_string(project.root.join("Story/script.rks")).unwrap();
            let script = rk_script::Script::load([("script.rks", story.as_str())], &rk_script::Registry::renkatsu());
            assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
            let missing = script.lint_project(&crate::story::project_names(&project));
            assert!(missing.is_empty(), "{missing:?}");
            // The spots that take her place are in the scenes.
            for (scene, spot) in [("Courtyard", "Path"), ("Library", "Aisle")] {
                let scene = project.read_scene_at(&format!("Scenes/{scene}.rkscene")).unwrap();
                assert!(scene.objects().iter().any(|o| o.name == spot));
                assert_eq!(story.contains(&format!("\"{spot}\" caption \"Talk\"")), !character);
            }
            assert_eq!(novel.clash(&project).unwrap(), "The project has a story already.");
            std::fs::remove_file(project.root.join("Story/script.rks")).unwrap();
            assert!(novel.clash(&project).unwrap().contains("Standing.rkpose"));
        }
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn a_template_adds_its_files_and_scenes_and_keeps_what_is_there() {
        let home = std::env::temp_dir().join(format!("renkatsu-templates-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        // A template folder of the user's own.
        let folder = home.join("templates").join("Novel");
        std::fs::create_dir_all(folder.join("Story")).unwrap();
        std::fs::write(
            folder.join(MANIFEST),
            r#"name = "Novel"
icon = "book"
[[scene]]
name = "Room"
[[map]]
scene = "Scenes/Room.rkscene"
bundle = "room"
[[map]]
scene = "Scenes/Hall.rkscene"
bundle = "hall"
[[map]]
scene = "../Scenes/Room.rkscene"
bundle = "room"
[game]
window = [1280, 720]
"#,
        )
        .unwrap();
        std::fs::write(folder.join(PREVIEW), b"png").unwrap();
        std::fs::write(folder.join("Story").join("script.rks"), "label start:\n").unwrap();
        std::fs::write(folder.join("Story").join("notes.txt"), "theirs").unwrap();
        let found = in_folder(&home.join("templates"));
        assert_eq!(found.len(), 1);
        let novel = &found[0];
        assert_eq!(novel.preview(), Some(folder.join(PREVIEW)));
        let game = novel.game_settings(&GameSettings::default()).unwrap();
        assert_eq!((game.window, game.text_speed), ([1280, 720], 40));

        let mut project = Project::create(&home.join("P"), "P").unwrap();
        std::fs::create_dir_all(project.root.join("Story")).unwrap();
        std::fs::write(project.root.join("Story").join("notes.txt"), "mine").unwrap();
        let added = project.add_template(novel, true).unwrap();
        assert_eq!(added.scenes, ["Scenes/Room.rkscene"]);
        assert_eq!(added.kept, ["Story/notes.txt"]);
        assert_eq!(added.character_scene, None);
        // Only its own scenes get a map, by the names they have here.
        let map = |scene: &str| TemplateMap {
            scene: scene.to_owned(),
            bundle: "room".to_owned(),
        };
        assert_eq!(added.maps, [map("Scenes/Room.rkscene")]);
        let read = |rel: &str| std::fs::read_to_string(project.root.join(rel)).unwrap();
        assert_eq!(read("Story/notes.txt"), "mine");
        assert_eq!(read("Story/script.rks"), "label start:\n");
        assert!(!project.root.join(MANIFEST).exists() && !project.root.join(PREVIEW).exists());
        // Added again, its scene takes a free name and nothing is copied.
        let again = project.add_template(novel, true).unwrap();
        assert_eq!(again.scenes, ["Scenes/Room 2.rkscene"]);
        assert_eq!(again.maps, [map("Scenes/Room 2.rkscene")]);
        assert_eq!(again.kept, ["Story/notes.txt", "Story/script.rks"]);
        let _ = std::fs::remove_dir_all(&home);
    }
}
