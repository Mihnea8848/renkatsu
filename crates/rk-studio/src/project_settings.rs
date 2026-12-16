// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Project Settings window under Edit: how the open project plays as
//! a game, kept in its project file and saved as soon as it changes. The
//! user's own settings are in Preferences.

use crate::project::{GameSettings, Project};
use crate::properties::{row, section, section_end};
use crate::state::{Look, State};
use crate::widgets::{self, Marker};
use egui::{Rect, RichText, Sense, Ui, Vec2};

/// How the window is laid out, of the three offered.
#[derive(Debug, Clone, Copy, PartialEq, Eq, clap::ValueEnum)]
pub enum SettingsLook {
    /// Headings and plain controls, as Preferences has.
    Plain,
    /// The Properties panel's boxed sections and rows.
    Rows,
    /// A list of pages at the left, the page's rows at the right.
    Pages,
}

static LOOK: std::sync::atomic::AtomicU8 = std::sync::atomic::AtomicU8::new(1);

pub fn set_look(look: SettingsLook) {
    LOOK.store(look as u8, std::sync::atomic::Ordering::Relaxed);
}

fn look() -> SettingsLook {
    match LOOK.load(std::sync::atomic::Ordering::Relaxed) {
        0 => SettingsLook::Plain,
        2 => SettingsLook::Pages,
        _ => SettingsLook::Rows,
    }
}

/// The window's pages, with the section each is folded by in `Rows`.
const PAGES: [(&str, usize); 4] = [("Game", 26), ("Window", 27), ("Text and sound", 28), ("Import", 29)];

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    if !st.project_settings_open || st.project.is_none() {
        st.project_settings_open = false;
        return;
    }
    let mut open = true;
    let before = st.project.file.clone();
    let scenes = st.project.scenes();
    let width = if look() == SettingsLook::Pages { 620.0 } else { 480.0 };
    widgets::window(ctx, k, "Project Settings", width, &mut open, |ui| match look() {
        SettingsLook::Plain => plain(ui, k, st, &scenes),
        SettingsLook::Rows => {
            for (i, (title, index)) in PAGES.into_iter().enumerate() {
                if section(ui, k, st, index, title) {
                    page(ui, k, st, i, &scenes);
                    section_end(ui, k);
                }
            }
        }
        SettingsLook::Pages => pages(ui, k, st, &scenes),
    });
    st.project_settings_open = open;
    if st.project.file != before && !st.scripted {
        if let Err(e) = st.project.save() {
            st.log.error(format!("Could not save the project settings: {e:#}"));
        }
    }
}

/// One page's rows.
fn page(ui: &mut Ui, k: &Look, st: &mut State, page: usize, scenes: &[String]) {
    let id = ui.id().with(("project settings", page));
    let file = &mut st.project.file;
    let game = &mut file.game;
    match page {
        0 => {
            text_row(ui, k, id, "Version", &mut game.version);
            text_row(ui, k, id, "Save folder", &mut game.save_folder);
            row(ui, k, "Start scene", None, |ui, rect| {
                scene_field(ui, k, rect, id.with("start"), game, &file.scene, scenes);
            });
        }
        1 => {
            row(ui, k, "Size", None, |ui, rect| {
                let half = (rect.width() - 4.0) / 2.0;
                for (i, (value, low)) in game.window.iter_mut().zip([320, 240]).enumerate() {
                    let cell = Rect::from_min_size(
                        rect.min + Vec2::new(i as f32 * (half + 4.0), 0.0),
                        Vec2::new(half, rect.height()),
                    );
                    whole(ui, k, cell, id.with(("size", i)), value, low, 7680);
                }
            });
            row(ui, k, "Full screen", None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("full"), &mut game.fullscreen, "At start");
            });
        }
        2 => {
            row(ui, k, "Text speed", None, |ui, rect| {
                whole(ui, k, rect, id.with("speed"), &mut game.text_speed, 0, 400);
            });
            for (i, name) in ["Music", "Sounds", "Voices"].into_iter().enumerate() {
                row(ui, k, name, None, |ui, rect| {
                    let mut shown = game.volumes[i] as f32;
                    widgets::slider(ui, k, rect, id.with(name), &mut shown, (0.0, 100.0), 1.0, 0);
                    game.volumes[i] = shown.round().clamp(0.0, 100.0) as u32;
                });
            }
        }
        _ => {
            row(ui, k, "Zipmods", None, |ui, rect| {
                let on = &mut file.ask_before_copying_mods;
                widgets::checkbox(ui, k, rect, id.with("mods"), on, "Ask before copying");
            });
        }
    }
}

fn text_row(ui: &mut Ui, k: &Look, id: egui::Id, name: &str, value: &mut String) {
    row(ui, k, name, None, |ui, rect| {
        if let Some(typed) = widgets::text_field(ui, k, rect, id.with(name), value, "") {
            let typed = typed.trim();
            if !typed.is_empty() {
                *value = typed.to_owned();
            }
        }
    });
}

/// A whole number in a number field, kept between `low` and `high`.
fn whole(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, value: &mut u32, low: u32, high: u32) {
    let mut shown = *value as f32;
    widgets::number_to(ui, k, rect, id, &mut shown, Marker::None, true, 1.0, 0);
    *value = (shown.round().max(0.0) as u32).clamp(low, high);
}

/// The scene the game starts in, chosen from the project's scenes.
fn scene_field(
    ui: &mut Ui,
    k: &Look,
    rect: Rect,
    id: egui::Id,
    game: &mut GameSettings,
    open: &str,
    scenes: &[String],
) {
    let chosen = if game.start_scene.is_empty() {
        open.to_owned()
    } else {
        game.start_scene.clone()
    };
    let shown = if chosen.is_empty() {
        "None"
    } else {
        Project::scene_name(&chosen)
    };
    let resp = widgets::dropdown_field(ui, k, rect, id, shown);
    egui::Popup::menu(&resp).show(|ui| {
        for scene in scenes {
            if widgets::check_item(ui, k, *scene == chosen, Project::scene_name(scene), "").clicked() {
                game.start_scene = scene.clone();
            }
        }
    });
}

/// The pages listed at the left; the chosen one's rows at the right.
fn pages(ui: &mut Ui, k: &Look, st: &mut State, scenes: &[String]) {
    let t = &k.t;
    ui.horizontal_top(|ui| {
        ui.vertical(|ui| {
            ui.set_width(150.0);
            for (i, (title, _)) in PAGES.into_iter().enumerate() {
                let (rect, resp) = ui.allocate_exact_size(Vec2::new(150.0, k.d.row + 4.0), Sense::click());
                let on = st.project_settings_page == i;
                if on || resp.hovered() {
                    let fill = if on { t.control } else { t.hover };
                    ui.painter().rect_filled(rect, k.radius(), fill);
                }
                let color = if on { t.text_bright } else { t.text };
                widgets::label(ui.painter(), k, rect.left_center() + Vec2::new(10.0, 0.0), title, color);
                if resp.clicked() {
                    st.project_settings_page = i;
                }
            }
        });
        ui.add_space(8.0);
        ui.vertical(|ui| {
            ui.set_min_height(PAGES.len() as f32 * (k.d.row + 4.0) + 40.0);
            let shown = st.project_settings_page.min(PAGES.len() - 1);
            ui.label(
                RichText::new(PAGES[shown].0)
                    .font(k.bold(k.d.text))
                    .color(t.text_bright),
            );
            ui.add_space(4.0);
            page(ui, k, st, shown, scenes);
        });
    });
}

/// Headings and plain controls, as Preferences has.
fn plain(ui: &mut Ui, k: &Look, st: &mut State, scenes: &[String]) {
    let t = &k.t;
    let heading = |ui: &mut Ui, text: &str| {
        ui.add_space(8.0);
        ui.label(RichText::new(text).font(k.bold(k.d.text)).color(t.text_bright));
        ui.add_space(4.0);
    };
    let file = &mut st.project.file;
    let game = &mut file.game;
    heading(ui, "Game");
    ui.horizontal(|ui| {
        ui.label("Version");
        ui.text_edit_singleline(&mut game.version);
    });
    ui.horizontal(|ui| {
        ui.label("Save folder");
        ui.text_edit_singleline(&mut game.save_folder);
    });
    let chosen = if game.start_scene.is_empty() {
        file.scene.clone()
    } else {
        game.start_scene.clone()
    };
    ui.horizontal(|ui| {
        ui.label("Start scene");
        egui::ComboBox::from_id_salt("start scene")
            .selected_text(Project::scene_name(&chosen))
            .width(240.0)
            .show_ui(ui, |ui| {
                for scene in scenes {
                    ui.selectable_value(&mut game.start_scene, scene.clone(), Project::scene_name(scene));
                }
            });
    });
    heading(ui, "Window");
    ui.horizontal(|ui| {
        ui.label("Size");
        ui.add(egui::DragValue::new(&mut game.window[0]).range(320..=7680));
        ui.add(egui::DragValue::new(&mut game.window[1]).range(240..=4320));
    });
    ui.checkbox(&mut game.fullscreen, "Full screen at start");
    heading(ui, "Text and sound");
    ui.horizontal(|ui| {
        ui.label("Text speed");
        ui.add(egui::DragValue::new(&mut game.text_speed).range(0..=400));
    });
    for (i, name) in ["Music", "Sounds", "Voices"].into_iter().enumerate() {
        ui.add(egui::Slider::new(&mut game.volumes[i], 0..=100).text(name));
    }
    heading(ui, "Import");
    ui.checkbox(&mut file.ask_before_copying_mods, "Ask before copying zipmods");
}
