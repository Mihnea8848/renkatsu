// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Project Settings window under Edit: how the open project plays as
//! a game, kept in its project file and saved as soon as it changes. The
//! user's own settings are in Preferences.

use crate::project::{GameSettings, Project};
use crate::properties::row;
use crate::state::{Look, State};
use crate::widgets::{self, glyph, hair_h, hair_v, Marker};
use egui::{Pos2, Rect, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

/// How a page's rows are set out, of the two offered.
#[derive(Debug, Clone, Copy, PartialEq, Eq, clap::ValueEnum)]
pub enum SettingsLook {
    /// In a boxed section, as the Properties panel has them.
    Boxed,
    /// Divided by lines, with no box.
    Lined,
}

static LOOK: std::sync::atomic::AtomicU8 = std::sync::atomic::AtomicU8::new(0);

pub fn set_look(look: SettingsLook) {
    LOOK.store(look as u8, std::sync::atomic::Ordering::Relaxed);
}

/// The window's pages: name and icon.
const PAGES: [(&str, &str); 4] = [
    ("Game", icon::GAME_CONTROLLER),
    ("Window", icon::APP_WINDOW),
    ("Text and sound", icon::SPEAKER_HIGH),
    ("Import", icon::DOWNLOAD_SIMPLE),
];

/// The page list's width, and the body's height, the same on every page.
const LIST: f32 = 176.0;
const HEIGHT: f32 = 260.0;
/// The window's margins, as `widgets::window` sets them.
const MARGIN: Vec2 = Vec2::new(18.0, 14.0);

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    if !st.project_settings_open || st.project.is_none() {
        st.project_settings_open = false;
        return;
    }
    let mut open = true;
    let before = st.project.file.clone();
    let scenes = st.project.scenes();
    widgets::window(ctx, k, "Project Settings", 640.0, &mut open, |ui| {
        pages(ui, k, st, &scenes)
    });
    st.project_settings_open = open;
    if st.project.file != before && !st.scripted {
        if let Err(e) = st.project.save() {
            st.log.error(format!("Could not save the project settings: {e:#}"));
        }
    }
}

/// One page's rows.
fn page(ui: &mut Ui, k: &Look, st: &mut State, page: usize, scenes: &[String], lined: bool) {
    let id = ui.id().with(("project settings", page));
    let file = &mut st.project.file;
    let game = &mut file.game;
    match page {
        0 => {
            text_row(ui, k, lined, id, "Version", &mut game.version);
            text_row(ui, k, lined, id, "Save folder", &mut game.save_folder);
            ruled(ui, k, lined, "Start scene", None, |ui, rect| {
                scene_field(ui, k, rect, id.with("start"), game, &file.scene, scenes);
            });
        }
        1 => {
            ruled(ui, k, lined, "Size", None, |ui, rect| {
                let half = (rect.width() - 4.0) / 2.0;
                for (i, (value, low)) in game.window.iter_mut().zip([320, 240]).enumerate() {
                    let cell = Rect::from_min_size(
                        rect.min + Vec2::new(i as f32 * (half + 4.0), 0.0),
                        Vec2::new(half, rect.height()),
                    );
                    whole(ui, k, cell, id.with(("size", i)), value, low, 7680);
                }
            });
            ruled(ui, k, lined, "Full screen", None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("full"), &mut game.fullscreen, "At start");
            });
        }
        2 => {
            ruled(ui, k, lined, "Text speed", None, |ui, rect| {
                whole(ui, k, rect, id.with("speed"), &mut game.text_speed, 0, 400);
            });
            for (i, name) in ["Music", "Sounds", "Voices"].into_iter().enumerate() {
                ruled(ui, k, lined, name, None, |ui, rect| {
                    let mut shown = game.volumes[i] as f32;
                    widgets::slider(ui, k, rect, id.with(name), &mut shown, (0.0, 100.0), 1.0, 0);
                    game.volumes[i] = shown.round().clamp(0.0, 100.0) as u32;
                });
            }
        }
        _ => {
            ruled(ui, k, lined, "Zipmods", None, |ui, rect| {
                let on = &mut file.ask_before_copying_mods;
                widgets::checkbox(ui, k, rect, id.with("mods"), on, "Ask before copying");
            });
        }
    }
}

fn text_row(ui: &mut Ui, k: &Look, lined: bool, id: egui::Id, name: &str, value: &mut String) {
    ruled(ui, k, lined, name, None, |ui, rect| {
        if let Some(typed) = widgets::text_field(ui, k, rect, id.with(name), value, "") {
            let typed = typed.trim();
            if !typed.is_empty() {
                *value = typed.to_owned();
            }
        }
    });
}

/// A row of the page, with a line under it when the rows are lined.
fn ruled(ui: &mut Ui, k: &Look, lined: bool, name: &str, off: Option<&str>, add: impl FnOnce(&mut Ui, Rect)) {
    row(ui, k, name, off, add);
    if lined {
        let r = ui.max_rect();
        hair_h(ui.painter(), r.left(), r.right(), ui.cursor().top(), k.t.line);
    }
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

/// The pages listed at the left, on the darker well, and the chosen
/// page's rows at the right.
fn pages(ui: &mut Ui, k: &Look, st: &mut State, scenes: &[String]) {
    let t = &k.t;
    let (body, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), HEIGHT), Sense::hover());
    // The list reaches the window's edges, below its title.
    let list = Rect::from_min_max(
        body.min - MARGIN,
        Pos2::new(body.left() + LIST, body.bottom() + MARGIN.y),
    );
    let p = ui.painter();
    p.rect_filled(list, 0.0, t.well);
    hair_v(p, list.right(), list.top(), list.bottom(), t.line);
    let tall = k.d.row + 8.0;
    for (i, (title, sign)) in PAGES.into_iter().enumerate() {
        let item = Rect::from_min_size(
            Pos2::new(list.left() + 8.0, body.top() + i as f32 * (tall + 2.0)),
            Vec2::new(list.width() - 16.0, tall),
        );
        let resp = ui.interact(item, ui.id().with(("page", i)), Sense::click());
        let on = st.project_settings_page == i;
        let p = ui.painter();
        if on {
            p.rect_filled(item, k.radius(), t.select);
        } else if resp.hovered() {
            p.rect_filled(item, k.radius(), t.row_hover);
        }
        let tint = if on { t.text_bright } else { t.text_dim };
        glyph(p, k, Pos2::new(item.left() + 16.0, item.center().y), sign, 14.0, tint);
        let color = if on { t.text_bright } else { t.text };
        widgets::label(p, k, Pos2::new(item.left() + 32.0, item.center().y), title, color);
        if resp.clicked() {
            st.project_settings_page = i;
        }
    }
    let shown = st.project_settings_page.min(PAGES.len() - 1);
    let right = Rect::from_min_max(Pos2::new(list.right() + 16.0, body.top()), body.max);
    let mut page_ui = ui.new_child(UiBuilder::new().max_rect(right));
    let ui = &mut page_ui;
    ui.spacing_mut().item_spacing.y = 0.0;
    // The page's title, its icon before it.
    let (head, _) = ui.allocate_exact_size(Vec2::new(right.width(), k.d.row + 10.0), Sense::hover());
    let (title, sign) = PAGES[shown];
    glyph(
        ui.painter(),
        k,
        Pos2::new(head.left() + 8.0, head.center().y),
        sign,
        16.0,
        t.text_bright,
    );
    ui.painter().text(
        Pos2::new(head.left() + 24.0, head.center().y),
        egui::Align2::LEFT_CENTER,
        title,
        k.bold(k.d.text + 2.0),
        t.text_bright,
    );
    ui.add_space(6.0);
    let top = ui.cursor().top();
    let boxed = LOOK.load(std::sync::atomic::Ordering::Relaxed) == 0;
    if boxed {
        ui.add_space(5.0);
    }
    page(ui, k, st, shown, scenes, !boxed);
    if boxed {
        ui.add_space(5.0);
        let frame = Rect::from_min_max(
            Pos2::new(right.left(), top),
            Pos2::new(right.right(), ui.cursor().top()),
        );
        ui.painter().rect_stroke(
            frame,
            k.radius(),
            egui::Stroke::new(1.0, t.border),
            egui::StrokeKind::Inside,
        );
    } else {
        hair_h(ui.painter(), right.left(), right.right(), top, t.line);
    }
}
