// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The questions the editor asks before it goes on: whether to copy a
//! card's mods into the project, what to do with unsaved changes, where a
//! new project goes. One is open at a time, over the dimmed window. The system's own file dialogs, which pick the cards and
//! folders, are here too.

use crate::mods::{count_text, size_text, Plan};
use crate::project;
use crate::state::{Look, State};
use egui::{Align, Layout, RichText, Ui};
use std::path::PathBuf;
use std::sync::mpsc::{channel, Receiver, TryRecvError};

/// A card on its way into the project.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Import {
    /// The card, anywhere on disk.
    pub path: PathBuf,
    /// Put its character in the scene once it is in the project.
    pub place: bool,
    /// Ask before copying mods, unless the project says not to.
    pub ask: bool,
    /// The name it goes by in the project; the card's own when `None`.
    pub name: Option<String>,
    /// The character a new project starts with: once it is in, the
    /// project is saved as where it starts.
    pub first: bool,
}

/// An import that waits for the user's word on its mods.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PendingImport {
    pub import: Import,
    /// The name the character will show under.
    pub title: String,
    pub plan: Plan,
    /// GUIDs the card names that are not installed.
    pub missing: Vec<String>,
    pub dont_ask: bool,
}

/// What was asked for when unsaved changes stood in the way.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum After {
    New,
    /// Open a project: this one, or the one the user picks.
    Open(Option<PathBuf>),
    /// Close the project and show the project selector.
    Selector,
    Quit,
    /// Open another of the project's scenes, named relative to it.
    OpenScene(String),
    /// Make a new scene and open it.
    NewScene,
    /// Add a template's content, by its place in `templates::list`, and
    /// open the first scene it made.
    AddTemplate(usize),
}

/// The name and place of a new project, or of a copy of the open one.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ProjectForm {
    /// The form saves a copy of the open project rather than a new one.
    pub save_as: bool,
    pub name: String,
    /// The folder the project's own folder goes into.
    pub folder: PathBuf,
    /// The template a new project starts from, by its place in
    /// `templates::list`.
    pub template: usize,
    pub problem: Option<String>,
}

impl ProjectForm {
    /// The form of a new project: in the projects folder, under the first
    /// name that is free there.
    pub fn new() -> ProjectForm {
        let folder = project::home().unwrap_or_default();
        let name = project::free_folder(&folder, "Untitled project")
            .file_name()
            .map_or("Untitled project".to_owned(), |n| n.to_string_lossy().into_owned());
        ProjectForm {
            save_as: false,
            name,
            folder,
            template: 0,
            problem: None,
        }
    }

    /// The folder the project will have.
    pub fn root(&self) -> PathBuf {
        self.folder.join(project::file_name(&self.name))
    }

    /// Whether the form can be accepted.
    pub fn ready(&self) -> bool {
        !self.name.trim().is_empty()
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Modal {
    Import(PendingImport),
    VoiceImport(crate::game_voices::PendingVoices),
    Unsaved(After),
    Project(ProjectForm),
    SaveCharacter(crate::save_character::Form),
    /// Scenes, or folders of them, to move to the project's trash.
    DeleteScenes(Vec<String>),
    /// Whether to trust the project's story, before it is played: from
    /// the open scene when true, else from its start.
    Trust(crate::game::Begin),
}

/// What a system file dialog was opened for.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Pick {
    Card,
    /// A card whose character goes into the scene once imported.
    SceneCard,
    Project,
    /// The folder a new project goes into.
    Folder,
    /// The picture that becomes a project's icon.
    Icon,
    /// The user's Koikatsu install.
    GameFolder,
    /// The user's AiComi install.
    AicomiFolder,
    /// A package file to install.
    Package,
    /// An animation file or a zipmod to import animations from.
    Animation,
    /// A map file to copy into the project.
    Map,
    /// An outfit file to copy into the project.
    Outfit,
    /// A sound file to copy into the project.
    Sound,
}

/// A system file dialog that is open. It runs on a thread of its own, so
/// the window keeps drawing while the user chooses.
pub struct Picker {
    pub what: Pick,
    answer: Receiver<Option<PathBuf>>,
}

impl Picker {
    /// Opens the dialog, starting in `start` when that folder exists.
    pub fn open(what: Pick, start: Option<PathBuf>, ctx: &egui::Context) -> Picker {
        let (send, answer) = channel();
        let ctx = ctx.clone();
        std::thread::spawn(move || {
            let mut dialog = rfd::FileDialog::new().set_title(match what {
                Pick::Card => "Import card",
                Pick::SceneCard => "Character from a card",
                Pick::Project => "Open project",
                Pick::Folder => "Project location",
                Pick::Icon => "Project icon",
                Pick::GameFolder => "Koikatsu folder",
                Pick::AicomiFolder => "AiComi folder",
                Pick::Package => "Install package",
                Pick::Animation => "Import animations",
                Pick::Map => "Import map",
                Pick::Outfit => "Import outfit",
                Pick::Sound => "Import sound",
            });
            if let Some(dir) = start.filter(|d| d.is_dir()) {
                dialog = dialog.set_directory(dir);
            }
            let picked = match what {
                Pick::Card | Pick::SceneCard => dialog
                    .add_filter("Character cards", &["png", rk_chara::import::renkatsu::EXTENSION])
                    .pick_file(),
                Pick::Outfit => dialog.add_filter("Outfits", &["png"]).pick_file(),
                Pick::Sound => dialog.add_filter("Sounds", &crate::scene_sound::EXTENSIONS).pick_file(),
                Pick::Project => dialog
                    .add_filter("Renkatsu projects", &[crate::project::EXTENSION])
                    .pick_file(),
                Pick::Folder | Pick::GameFolder | Pick::AicomiFolder => dialog.pick_folder(),
                Pick::Icon => dialog.add_filter("PNG pictures", &["png"]).pick_file(),
                Pick::Animation => dialog
                    .add_filter(
                        "Animations and zipmods",
                        &[rk_chara::animation_file::EXTENSION, "zipmod"],
                    )
                    .pick_file(),
                Pick::Map => dialog
                    .add_filter("Renkatsu maps", &[rk_map::file::EXTENSION])
                    .pick_file(),
                // A package, or the first part of one that was cut into parts.
                Pick::Package => dialog
                    .add_filter("Renkatsu packages", &[rk_packages::EXTENSION, "001"])
                    .pick_file(),
            };
            let _ = send.send(picked);
            ctx.request_repaint();
        });
        Picker { what, answer }
    }

    /// The answer once the dialog closed: a path, or `None` when the user
    /// cancelled. `None` while it is still open.
    pub fn poll(&self) -> Option<Option<PathBuf>> {
        match self.answer.try_recv() {
            Ok(picked) => Some(picked),
            Err(TryRecvError::Empty) => None,
            Err(TryRecvError::Disconnected) => Some(None),
        }
    }
}

/// What the user chose in a dialog.
enum Choice {
    /// Nothing yet.
    Wait,
    Cancel,
    /// The first button: import, save, create.
    Accept,
    /// Go on without saving.
    Discard,
    /// Look for another folder.
    Browse,
}

const WIDTH: f32 = 460.0;

fn heading(ui: &mut Ui, k: &Look, text: &str) {
    ui.label(RichText::new(text).font(k.bold(k.d.text + 1.0)).color(k.t.text_bright));
    ui.add_space(6.0);
}

/// The buttons along a dialog's foot, the first one at the right.
fn buttons(ui: &mut Ui, names: &[(&str, bool)]) -> Option<usize> {
    let mut clicked = None;
    ui.add_space(10.0);
    ui.with_layout(Layout::right_to_left(Align::Center), |ui| {
        for (i, (name, enabled)) in names.iter().enumerate() {
            let button = egui::Button::new(*name).min_size(egui::Vec2::new(84.0, 24.0));
            if ui.add_enabled(*enabled, button).clicked() {
                clicked = Some(i);
            }
        }
    });
    clicked
}

fn import(ui: &mut Ui, k: &Look, pending: &mut PendingImport) -> Choice {
    let t = &k.t;
    heading(ui, k, &format!("Import {}", pending.title));
    let n = pending.plan.copy.len();
    ui.label(format!(
        "This card needs {} the project does not have: {}.",
        count_text(n),
        size_text(pending.plan.bytes())
    ));
    ui.add_space(6.0);
    egui::Frame::new()
        .fill(t.input)
        .inner_margin(egui::Margin::symmetric(8, 6))
        .show(ui, |ui| {
            egui::ScrollArea::vertical()
                .id_salt("mods to copy")
                .max_height(150.0)
                .auto_shrink([false, true])
                .show(ui, |ui| {
                    for m in &pending.plan.copy {
                        ui.horizontal(|ui| {
                            let file = m.path.file_name().unwrap_or_default().to_string_lossy();
                            let size = size_text(m.size);
                            ui.with_layout(Layout::right_to_left(Align::Center), |ui| {
                                ui.label(RichText::new(size).font(k.small()).color(t.text_dim));
                                ui.with_layout(Layout::left_to_right(Align::Center), |ui| {
                                    ui.add(egui::Label::new(RichText::new(file).font(k.small())).truncate())
                                        .on_hover_text(format!("{} {}", m.guid, m.version));
                                });
                            });
                        });
                    }
                });
        });
    if pending.plan.present > 0 {
        ui.add_space(6.0);
        let have = pending.plan.present;
        ui.label(
            RichText::new(format!(
                "{} it needs {} in the project already.",
                count_text(have),
                if have == 1 { "is" } else { "are" }
            ))
            .color(t.text_dim),
        );
    }
    if !pending.missing.is_empty() {
        ui.add_space(6.0);
        let lost = pending.missing.len();
        ui.label(
            RichText::new(format!(
                "{} {} not installed:",
                count_text(lost),
                if lost == 1 { "is" } else { "are" }
            ))
            .color(t.accent),
        );
        let shown: Vec<&str> = pending.missing.iter().take(6).map(String::as_str).collect();
        let mut text = shown.join(", ");
        if lost > shown.len() {
            text.push_str(&format!(" and {} more", lost - shown.len()));
        }
        ui.label(RichText::new(text).font(k.small()).color(t.text_dim));
    }
    ui.add_space(8.0);
    ui.checkbox(&mut pending.dont_ask, "Do not ask again for this project");
    match buttons(ui, &[("Cancel", true), ("Import", true)]) {
        Some(0) => Choice::Cancel,
        Some(_) => Choice::Accept,
        None => Choice::Wait,
    }
}

/// Asks before copying many voice lines into the project, as a card's
/// mods are asked for: how many and how much.
fn voice_import(ui: &mut Ui, k: &Look, pending: &crate::game_voices::PendingVoices) -> Choice {
    heading(ui, k, "Import voice lines");
    let n = pending.lines.len();
    ui.label(format!(
        "This copies {} into the project: {}.",
        if n == 1 {
            "1 line".to_owned()
        } else {
            format!("{n} lines")
        },
        size_text(pending.bytes)
    ));
    match buttons(ui, &[("Cancel", true), ("Import", true)]) {
        Some(0) => Choice::Cancel,
        Some(_) => Choice::Accept,
        None => Choice::Wait,
    }
}

/// Names what has unsaved changes.
fn changed(st: &State, scene: &str) -> String {
    let scripts: Vec<&str> = st.story.unsaved().map(crate::content::leaf).collect();
    let scripts = match scripts.as_slice() {
        [] => return scene.to_owned(),
        [one] => (*one).to_owned(),
        [one, two] if !st.dirty() => format!("{one} and {two}"),
        more => format!("{} scripts", more.len()),
    };
    if st.dirty() {
        format!("{scene} and {scripts}")
    } else {
        scripts
    }
}

/// `what` has the changes: the scene, scripts or both.
fn unsaved(ui: &mut Ui, k: &Look, what: &str) -> Choice {
    heading(ui, k, "Unsaved changes");
    ui.label(format!("Save the changes to {what}?"));
    match buttons(ui, &[("Cancel", true), ("Discard", true), ("Save", true)]) {
        Some(0) => Choice::Cancel,
        Some(1) => Choice::Discard,
        Some(_) => Choice::Accept,
        None => Choice::Wait,
    }
}

/// A story's Python can do anything a program can, so the first play of a
/// project asks.
fn trust(ui: &mut Ui, k: &Look, project: &str) -> Choice {
    heading(ui, k, &format!("Trust {project}?"));
    ui.label("Its story can run code on this computer. Only play it if you trust its author.");
    match buttons(ui, &[("Cancel", true), ("Trust and play", true)]) {
        Some(0) => Choice::Cancel,
        Some(_) => Choice::Accept,
        None => Choice::Wait,
    }
}

fn delete_scenes(ui: &mut Ui, k: &Look, items: &[String]) -> Choice {
    let names: Vec<&str> = items.iter().map(|i| crate::content::stem(i)).collect();
    let scenes = items
        .iter()
        .all(|i| crate::project::is_scene_file(std::path::Path::new(i)));
    let (title, what) = match (names.len(), scenes) {
        (1, true) => ("Delete scene".to_owned(), "its Timeline"),
        (1, false) => ("Delete folder".to_owned(), "the scenes in it"),
        (n, true) => (format!("Delete {n} scenes"), "their Timelines"),
        (n, false) => (format!("Delete {n} items"), "the scenes in them"),
    };
    heading(ui, k, &title);
    ui.label(format!("{} and {what} move to the project's trash.", and_list(&names)));
    match buttons(ui, &[("Cancel", true), ("Delete", true)]) {
        Some(0) => Choice::Cancel,
        Some(_) => Choice::Accept,
        None => Choice::Wait,
    }
}

/// Names joined as a sentence lists them: "A", "A and B", "A, B and C".
fn and_list(names: &[&str]) -> String {
    match names {
        [] => String::new(),
        [one] => (*one).to_owned(),
        [rest @ .., last] => format!("{} and {last}", rest.join(", ")),
    }
}

fn project_form(ui: &mut Ui, k: &Look, form: &mut ProjectForm) -> Choice {
    let t = &k.t;
    heading(ui, k, if form.save_as { "Save project as" } else { "New project" });
    let mut choice = Choice::Wait;
    egui::Grid::new("project form")
        .num_columns(2)
        .spacing([10.0, 8.0])
        .show(ui, |ui| {
            ui.label("Name");
            let name = ui.add(egui::TextEdit::singleline(&mut form.name).desired_width(WIDTH - 110.0));
            // The name is what the user came to type.
            if ui.memory(|m| m.focused().is_none()) {
                name.request_focus();
            }
            if name.lost_focus() && ui.input(|i| i.key_pressed(egui::Key::Enter)) && form.ready() {
                choice = Choice::Accept;
            }
            ui.end_row();
            ui.label("Location");
            ui.horizontal(|ui| {
                if ui.button("Browse").clicked() {
                    choice = Choice::Browse;
                }
                ui.add(egui::Label::new(RichText::new(form.folder.display().to_string()).color(t.text_dim)).truncate());
            });
            ui.end_row();
            if !form.save_as {
                ui.label("Template");
                ui.horizontal_wrapped(|ui| {
                    for (i, template) in crate::templates::list().iter().enumerate() {
                        ui.radio_value(&mut form.template, i, &template.name);
                    }
                });
                ui.end_row();
            }
        });
    ui.add_space(6.0);
    ui.label(
        RichText::new(format!("The project's folder will be {}", form.root().display()))
            .font(k.small())
            .color(t.text_dim),
    );
    if let Some(problem) = &form.problem {
        ui.add_space(4.0);
        ui.label(RichText::new(problem).color(t.accent));
    }
    let accept = if form.save_as { "Save" } else { "Create" };
    match buttons(ui, &[("Cancel", true), (accept, form.ready())]) {
        Some(0) => Choice::Cancel,
        Some(_) => Choice::Accept,
        None => choice,
    }
}

fn save_character(
    ui: &mut Ui,
    k: &Look,
    form: &mut crate::save_character::Form,
    pictures: &mut crate::save_character::Pictures,
) -> Choice {
    heading(ui, k, &format!("Save {}", form.title));
    crate::save_character::show(ui, k, form, pictures);
    match buttons(ui, &[("Cancel", true), ("Save", form.ready() && pictures.ready())]) {
        Some(0) => Choice::Cancel,
        Some(_) => Choice::Accept,
        None => Choice::Wait,
    }
}

/// Draws the open dialog and carries out what the user chose in it.
pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    let Some(mut modal) = st.modal.take() else { return };
    let scene = st.project.open_scene_name(&st.doc.scene().name).to_owned();
    let frame = egui::Frame::popup(&ctx.global_style()).inner_margin(egui::Margin::symmetric(16, 14));
    let shown = egui::Modal::new(egui::Id::new("dialog")).frame(frame).show(ctx, |ui| {
        ui.set_width(WIDTH);
        match &mut modal {
            Modal::Import(pending) => import(ui, k, pending),
            Modal::VoiceImport(pending) => voice_import(ui, k, pending),
            Modal::Unsaved(_) => unsaved(ui, k, &changed(st, &scene)),
            Modal::Project(form) => project_form(ui, k, form),
            Modal::SaveCharacter(form) => save_character(ui, k, form, &mut st.pictures),
            Modal::DeleteScenes(items) => delete_scenes(ui, k, items),
            Modal::Trust(_) => trust(ui, k, &st.project.file.name),
        }
    });
    let choice = match shown.inner {
        Choice::Wait if shown.should_close() => Choice::Cancel,
        other => other,
    };
    match (choice, modal) {
        (Choice::Wait, modal) => st.modal = Some(modal),
        (Choice::Cancel, _) => {}
        (Choice::Browse, modal) => {
            if let Modal::Project(form) = &modal {
                st.pick(Pick::Folder, Some(form.folder.clone()), ctx);
            }
            st.modal = Some(modal);
        }
        (Choice::Accept, Modal::Import(pending)) => st.confirm_import(pending),
        (Choice::Accept, Modal::VoiceImport(pending)) => crate::game_voices::start_import(st, pending),
        (Choice::Accept, Modal::Unsaved(after)) => {
            if st.save() {
                st.proceed(after, ctx);
            }
        }
        (Choice::Discard, Modal::Unsaved(after)) => st.proceed(after, ctx),
        (Choice::Accept, Modal::DeleteScenes(items)) => {
            for rel in items {
                st.file_op(crate::state::FileOp::Delete(rel));
            }
        }
        (Choice::Accept, Modal::Project(mut form)) => {
            let done = if form.save_as {
                st.save_as(&form.root(), form.name.trim())
            } else {
                st.new_project(&form.root(), form.name.trim(), form.template)
            };
            if let Err(e) = done {
                form.problem = Some(format!("{e:#}"));
                st.modal = Some(Modal::Project(form));
            }
        }
        (Choice::Accept, Modal::SaveCharacter(form)) => {
            if let Err(e) = crate::save_character::save(st, &form) {
                st.modal = Some(Modal::SaveCharacter(crate::save_character::failed(form, e)));
            }
        }
        (Choice::Accept, Modal::Trust(begin)) => crate::game::trust(st, begin),
        (Choice::Discard, _) => {}
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn names_are_listed_as_a_sentence() {
        assert_eq!(super::and_list(&["Hall"]), "Hall");
        assert_eq!(super::and_list(&["Hall", "Bath"]), "Hall and Bath");
        assert_eq!(super::and_list(&["Hall", "Bath", "Kitchen"]), "Hall, Bath and Kitchen");
    }
}
