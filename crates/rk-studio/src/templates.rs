// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Templates: what a project starts with, and what can be added to one
//! later. A template is a manifest, `template.toml`, naming the scenes it
//! makes and the game settings it starts with; a template of the user's
//! own is a folder holding the manifest and the files it copies. Studio
//! and Blank come with Renkatsu; the user's are in the `templates` folder
//! beside the settings file. No project has a type: a template only adds.

use crate::project::{GameSettings, Project, SCENES, SCENE_EXTENSION};
use anyhow::{Context, Result};
use serde::Deserialize;
use std::path::{Path, PathBuf};

/// The manifest's name inside a template folder.
pub const MANIFEST: &str = "template.toml";
/// The picture a template folder may hold, shown when choosing it.
pub const PREVIEW: &str = "preview.png";

/// The templates that come with Renkatsu.
const BUILT_IN: [&str; 2] = [
    include_str!("../templates/studio.toml"),
    include_str!("../templates/blank.toml"),
];

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Template {
    pub name: String,
    #[serde(default)]
    pub description: String,
    /// Its symbol, by name: `user`, `light`, `book` or `walk`.
    #[serde(default)]
    pub icon: String,
    /// The scenes it makes, in order; the first is where a new project
    /// starts.
    #[serde(default, rename = "scene")]
    pub scenes: Vec<TemplateScene>,
    /// Project settings a new project takes over the defaults.
    #[serde(default)]
    pub game: toml::Table,
    /// The folder of a template of the user's own, whose files it copies.
    #[serde(skip)]
    pub folder: Option<PathBuf>,
}

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct TemplateScene {
    pub name: String,
    /// The default character stands in it, when there is one.
    #[serde(default)]
    pub default_character: bool,
}

impl Template {
    pub fn glyph(&self) -> &'static str {
        use egui_phosphor::regular as icon;
        match self.icon.as_str() {
            "user" => icon::USER,
            "light" => icon::LIGHTBULB,
            "book" => icon::BOOK_OPEN_TEXT,
            "walk" => icon::PERSON_SIMPLE_WALK,
            _ => icon::FOLDER_SIMPLE,
        }
    }

    /// Whether it needs the default character, which comes from the game
    /// or from Starter Content.
    pub fn wants_default_character(&self) -> bool {
        self.scenes.iter().any(|s| s.default_character)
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

/// Where "Add template" is offered, of the two looks offered.
#[derive(Debug, Clone, Copy, PartialEq, Eq, clap::ValueEnum)]
pub enum AddLook {
    /// A submenu of the File menu.
    Menu,
    /// A window of its own, opened from the File menu.
    Window,
}

static ADD_LOOK: std::sync::atomic::AtomicU8 = std::sync::atomic::AtomicU8::new(0);

pub fn set_add_look(look: AddLook) {
    ADD_LOOK.store(look as u8, std::sync::atomic::Ordering::Relaxed);
}

pub fn add_look() -> AddLook {
    if ADD_LOOK.load(std::sync::atomic::Ordering::Relaxed) == 1 {
        AddLook::Window
    } else {
        AddLook::Menu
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
            p.text(
                Pos2::new(rect.left() + 40.0, rect.center().y + 10.0),
                egui::Align2::LEFT_CENTER,
                &template.description,
                k.small(),
                t.text_dim,
            );
            let button = egui::Rect::from_center_size(
                Pos2::new(rect.right() - 45.0, rect.center().y),
                Vec2::new(90.0, k.field()),
            );
            if widgets::action_button(ui, k, button, ui.id().with(("add template", i)), None, "Add", true).clicked() {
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

/// Every template: those that come with Renkatsu, then the user's, by
/// name. A folder whose manifest cannot be read is left out.
pub fn all() -> Vec<Template> {
    let mut list: Vec<Template> = BUILT_IN
        .iter()
        .map(|text| toml::from_str(text).expect("a template that comes with Renkatsu reads"))
        .collect();
    if let Some(folder) = user_folder() {
        list.extend(in_folder(&folder));
    }
    list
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
    /// Files the project had already, which were kept as they were.
    pub kept: Vec<String>,
}

impl Project {
    /// Adds a template's content: its files, where the project has none of
    /// the same name, and its scenes, under free names.
    pub fn add_template(&mut self, template: &Template) -> Result<Added> {
        let mut added = Added::default();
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
                    added.scenes.push(rel);
                }
            }
        }
        for scene in &template.scenes {
            let rel = self.create_scene(SCENES, &scene.name)?;
            if scene.default_character && added.character_scene.is_none() {
                added.character_scene = Some(rel.clone());
            }
            added.scenes.push(rel);
        }
        Ok(added)
    }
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
        assert_eq!(names, ["Studio scene", "Blank"]);
        let studio: Template = toml::from_str(BUILT_IN[0]).unwrap();
        assert!(studio.wants_default_character());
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
            "name = \"Novel\"\nicon = \"book\"\n[[scene]]\nname = \"Room\"\n[game]\nwindow = [1280, 720]\n",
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
        let added = project.add_template(novel).unwrap();
        assert_eq!(added.scenes, ["Scenes/Room.rkscene"]);
        assert_eq!(added.kept, ["Story/notes.txt"]);
        assert_eq!(added.character_scene, None);
        let read = |rel: &str| std::fs::read_to_string(project.root.join(rel)).unwrap();
        assert_eq!(read("Story/notes.txt"), "mine");
        assert_eq!(read("Story/script.rks"), "label start:\n");
        assert!(!project.root.join(MANIFEST).exists() && !project.root.join(PREVIEW).exists());
        // Added again, its scene takes a free name and nothing is copied.
        let again = project.add_template(novel).unwrap();
        assert_eq!(again.scenes, ["Scenes/Room 2.rkscene"]);
        assert_eq!(again.kept, ["Story/notes.txt", "Story/script.rks"]);
        let _ = std::fs::remove_dir_all(&home);
    }
}
