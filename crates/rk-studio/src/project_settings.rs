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

/// The window's pages: name and icon.
const PAGES: [(&str, &str); 5] = [
    ("Game", icon::GAME_CONTROLLER),
    ("Window", icon::MONITOR),
    ("User Interface", icon::APP_WINDOW),
    ("Text and Sound", icon::SPEAKER_HIGH),
    ("Import", icon::DOWNLOAD_SIMPLE),
];

/// The page list's width, and the body's height, the same on every page.
const LIST: f32 = 176.0;
const HEIGHT: f32 = 440.0;
/// The window's margins, as `widgets::modal_window` sets them.
const MARGIN: Vec2 = Vec2::new(18.0, 14.0);

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    if !st.project_settings_open || st.project.is_none() {
        st.project_settings_open = false;
        return;
    }
    let mut open = true;
    let before = st.project.file.clone();
    let scenes = st.project.scenes();
    let mut chosen = st.project_settings_page;
    widgets::modal_window(ctx, k, "Project Settings", 640.0, &mut open, |ui| {
        paged(ui, k, &PAGES, &mut chosen, |ui, i| page(ui, k, st, i, &scenes));
    });
    st.project_settings_page = chosen;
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
    let root = st.project.root.clone();
    let mut customise = false;
    let mut show_files = false;
    let file = &mut st.project.file;
    let game = &mut file.game;
    match page {
        0 => {
            text_row(ui, k, id, "Version", &mut game.version);
            text_row(ui, k, id, "Save folder", &mut game.save_folder);
            ruled(ui, k, "Start scene", None, |ui, rect| {
                scene_field(ui, k, rect, id.with("start"), game, &file.scene, scenes);
            });
        }
        1 => {
            ruled(ui, k, "Size", None, |ui, rect| {
                let half = (rect.width() - 4.0) / 2.0;
                for (i, (value, low)) in game.window.iter_mut().zip([320, 240]).enumerate() {
                    let cell = Rect::from_min_size(
                        rect.min + Vec2::new(i as f32 * (half + 4.0), 0.0),
                        Vec2::new(half, rect.height()),
                    );
                    whole(ui, k, cell, id.with(("size", i)), value, low, 7680);
                }
            });
            ruled(ui, k, "Full screen", None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("full"), &mut game.fullscreen, "At start");
            });
        }
        2 => {
            ruled(ui, k, "Theme", None, |ui, rect| {
                named_field(ui, k, rect, id.with("theme"), &mut game.theme, rk_script::gui::THEMES);
            });
            ruled(ui, k, "Accent", None, |ui, rect| {
                let mut color = widgets::hex_color(&game.accent).unwrap_or([1.0; 3]);
                let before = color;
                widgets::color_field_from(ui, k, rect, id.with("accent"), &mut color, &ACCENTS);
                if color != before {
                    game.accent = widgets::color_hex(color);
                }
            });
            ruled(ui, k, "Marks", None, |ui, rect| {
                named_field(ui, k, rect, id.with("marks"), &mut game.marks, rk_script::gui::MARKS);
            });
            ruled(ui, k, "Screens", None, |ui, rect| {
                let own = rk_script::gui::customised(&root);
                let (sign, text) = match own {
                    true => (icon::FOLDER_OPEN, "Show files"),
                    false => (icon::PENCIL_SIMPLE, "Customise"),
                };
                let clicked = widgets::action_button(ui, k, rect, id.with("screens"), Some(sign), text, true).clicked();
                customise = clicked && !own;
                show_files = clicked && own;
            });
        }
        3 => {
            ruled(ui, k, "Text speed", None, |ui, rect| {
                whole(ui, k, rect, id.with("speed"), &mut game.text_speed, 0, 400);
            });
            for (i, name) in ["Music", "Sounds", "Voices"].into_iter().enumerate() {
                ruled(ui, k, name, None, |ui, rect| {
                    let mut shown = game.volumes[i] as f32;
                    widgets::slider(ui, k, rect, id.with(name), &mut shown, (0.0, 100.0), 1.0, 0);
                    game.volumes[i] = shown.round().clamp(0.0, 100.0) as u32;
                });
            }
        }
        _ => {
            ruled(ui, k, "Zipmods", None, |ui, rect| {
                let on = &mut file.ask_before_copying_mods;
                widgets::checkbox(ui, k, rect, id.with("mods"), on, "Ask before copying");
            });
        }
    }
    if customise {
        match rk_script::gui::customise(&root) {
            Ok(()) => {
                st.story_seen = None;
                st.refresh_content();
                st.say("The screens are in the Story folder");
            }
            Err(e) => {
                st.log.error(format!("The screens could not be copied: {e}"));
                st.say("The screens could not be copied");
            }
        }
    }
    if show_files {
        if let Err(e) = crate::content::reveal(&root.join(crate::project::STORY)) {
            st.log.error(format!("The Story folder could not be shown: {e:#}"));
        }
    }
}

/// Accent colours to start from, the usual one first.
const ACCENTS: [(&str, [u8; 3]); 7] = [
    ("Orange", [0xf0, 0x8d, 0x00]),
    ("Pink", [0xed, 0x5a, 0x9b]),
    ("Red", [0xd9, 0x4a, 0x4a]),
    ("Green", [0x3f, 0x9d, 0x5c]),
    ("Teal", [0x1f, 0x9c, 0xa6]),
    ("Blue", [0x3f, 0x7f, 0xe0]),
    ("Purple", [0x8a, 0x5c, 0xd6]),
];

/// One of `names`, shown with a capital.
fn named_field(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, chosen: &mut String, names: &[&str]) {
    let shown = |name: &str| {
        let mut letters = name.chars();
        let first = letters.next().map(|c| c.to_uppercase().to_string());
        first.unwrap_or_default() + letters.as_str()
    };
    let resp = widgets::dropdown_field(ui, k, rect, id, &shown(chosen));
    egui::Popup::menu(&resp).show(|ui| {
        for name in names {
            if widgets::check_item(ui, k, chosen == name, &shown(name), "").clicked() {
                *chosen = (*name).to_owned();
            }
        }
    });
}

fn text_row(ui: &mut Ui, k: &Look, id: egui::Id, name: &str, value: &mut String) {
    ruled(ui, k, name, None, |ui, rect| {
        if let Some(typed) = widgets::text_field(ui, k, rect, id.with(name), value, "") {
            let typed = typed.trim();
            if !typed.is_empty() {
                *value = typed.to_owned();
            }
        }
    });
}

/// A row of a settings page, with room above and below it and a line
/// under it.
pub(crate) fn ruled(ui: &mut Ui, k: &Look, name: &str, off: Option<&str>, add: impl FnOnce(&mut Ui, Rect)) {
    ui.add_space(4.0);
    row(ui, k, name, off, add);
    ui.add_space(4.0);
    let r = ui.max_rect();
    hair_h(ui.painter(), r.left(), r.right(), ui.cursor().top(), k.t.line);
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

/// A settings window's body: its pages listed at the left on the darker
/// well, with their icons, and the chosen page's title and rows, drawn by
/// `body`, at the right. The body keeps one height on every page.
pub(crate) fn paged(
    ui: &mut Ui,
    k: &Look,
    pages: &[(&str, &str)],
    chosen: &mut usize,
    body: impl FnOnce(&mut Ui, usize),
) {
    let t = &k.t;
    let (area, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), HEIGHT), Sense::hover());
    // The list reaches the window's edges, below its title.
    let list = Rect::from_min_max(
        area.min - MARGIN,
        Pos2::new(area.left() + LIST, area.bottom() + MARGIN.y),
    );
    let p = ui.painter();
    p.rect_filled(list, 0.0, t.well);
    hair_v(p, list.right(), list.top(), list.bottom(), t.line);
    let tall = k.d.row + 8.0;
    for (i, (title, sign)) in pages.iter().enumerate() {
        let item = Rect::from_min_size(
            Pos2::new(list.left() + 8.0, area.top() + i as f32 * (tall + 2.0)),
            Vec2::new(list.width() - 16.0, tall),
        );
        let resp = ui.interact(item, ui.id().with(("page", i)), Sense::click());
        let on = *chosen == i;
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
            *chosen = i;
        }
    }
    let shown = (*chosen).min(pages.len() - 1);
    let right = Rect::from_min_max(Pos2::new(list.right() + 16.0, area.top()), area.max);
    let mut page_ui = ui.new_child(UiBuilder::new().max_rect(right));
    let ui = &mut page_ui;
    ui.spacing_mut().item_spacing.y = 0.0;
    // The page's title, its icon before it, over the first line.
    let (head, _) = ui.allocate_exact_size(Vec2::new(right.width(), k.d.row + 10.0), Sense::hover());
    let (title, sign) = pages[shown];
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
    hair_h(ui.painter(), right.left(), right.right(), ui.cursor().top(), t.line);
    body(ui, shown);
}
