// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Project Settings window under Edit: how the open project plays as
//! a game, kept in its project file and saved as soon as it changes. The
//! user's own settings are in Editor Preferences.

use crate::dialogs::Pick;
use crate::hint::{self, on_off, Hint, Link};
use crate::project::{GameSettings, Picture, Project};
use crate::properties::{found, row, searching, sub};
use crate::state::{Look, State};
use crate::widgets::{self, glyph, hair_h, hair_v, Marker};
use egui::{Pos2, Rect, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;
use std::path::Path;

/// The window's pages: name and icon.
const PAGES: [(&str, &str); 7] = [
    ("Project", icon::CUBE),
    ("Game", icon::GAME_CONTROLLER),
    ("Window", icon::MONITOR),
    ("User Interface", icon::APP_WINDOW),
    ("Text and Sound", icon::SPEAKER_HIGH),
    ("Times of Day", crate::daytime_menu::SIGN),
    ("Import", icon::DOWNLOAD_SIMPLE),
];
/// Where the times of day are among them.
pub const TIMES_OF_DAY: usize = 5;

/// The body's size, the page list's part of its width, and what a settings
/// window leaves free above and below itself where that is too tall.
const WIDTH: f32 = 860.0;
const HEIGHT: f32 = 660.0;
const LIST: f32 = 200.0;
const FREE: f32 = 170.0;
/// The window's margins, as `widgets::modal_window` sets them.
const MARGIN: Vec2 = Vec2::new(18.0, 14.0);

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    if !st.project_settings_open || st.project.is_none() {
        st.project_settings_open = false;
        return;
    }
    let before = st.project.file.clone();
    let scenes = st.project.scenes();
    let mut chosen = st.project_settings_page;
    let open = settings_window(ctx, k, "Project Settings", &PAGES, &mut chosen, |ui, i| {
        let own = rk_script::gui::customised(&st.project.root);
        hint::rows(
            ui,
            Some(match i {
                0 => about_project,
                _ if own => about_own,
                _ => about,
            }),
        );
        match i {
            0 => project_page(ui, k, st),
            _ => page(ui, k, st, i, &scenes),
        }
        hint::rows(ui, None);
    });
    st.project_settings_page = chosen;
    st.project_settings_open = open;
    if st.project.file != before && !st.scripted {
        if let Err(e) = st.project.save() {
            st.log.error(format!("Could not save the project settings: {e:#}"));
        }
    }
}

/// The project's own page. Its "Name" is not that of a time of day.
fn about_project(name: &str) -> Option<Hint> {
    Some(match name {
        "Name" => Hint::new(
            icon::TEXT_T,
            name,
            "The name of the project, as the home page and the title of the window show it.",
        ),
        "Icon" => Hint::new(icon::IMAGE_SQUARE, name, "The small picture of the project."),
        "Cover" => Hint::new(
            icon::IMAGE,
            name,
            "The large picture of the project, for its card on the home page and for the loading screen.",
        ),
        _ => return None,
    })
}

/// As `about`, for a project with screens of its own.
fn about_own(name: &str) -> Option<Hint> {
    if name != "Screens" {
        return about(name);
    }
    let hint = Hint::new(
        icon::BROWSERS,
        name,
        "The game uses the project's own copies of the built-in screens.",
    );
    let files = rk_script::gui::COPIES.iter().zip(["Files", ""]);
    Some(files.fold(hint, |hint, (file, name)| {
        hint.link(
            name,
            file.trim_start_matches("Story/"),
            Link::Script((*file).to_owned(), 1),
        )
    }))
}

fn about(name: &str) -> Option<Hint> {
    let hint = |sign, text| Hint::new(sign, name, text);
    let d = GameSettings::default();
    let volume = |i: usize| format!("{}%", d.volumes[i]);
    Some(match name {
        "Version" => hint(icon::TAG, "The version of the game, as its players see it.").fact("Default", d.version),
        "Save folder" => hint(
            icon::FLOPPY_DISK,
            "The name of the folder that holds the saves on a player's computer. Once the game is out, another name leaves the saves made so far behind.",
        )
        .fact("Default", "The project's name"),
        "Start scene" => hint(
            icon::FLAG,
            "The scene that is open when a new game starts.",
        ),
        "Size" => hint(icon::FRAME_CORNERS, "The width and height of the game's window, in pixels.")
            .fact("Default", format!("{} × {}", d.window[0], d.window[1]))
            .fact(
                "Range",
                format!("{} × {} to {LARGEST} × {LARGEST}", SMALLEST[0], SMALLEST[1]),
            ),
        "Full screen" => hint(
            icon::ARROWS_OUT,
            "Starts the game in full screen. Players can switch to a window in the game's settings.",
        )
        .fact("Default", on_off(d.fullscreen)),
        "Theme" => hint(
            icon::PALETTE,
            "The look of the built-in screens, such as the text box, the choices, the menus and the settings.",
        )
        .fact("Default", capital(&d.theme)),
        "Accent" => hint(
            icon::PAINT_BUCKET,
            "The colour that stands out in the built-in screens: buttons under the pointer, sliders and marks.",
        )
        .fact("Default", ACCENTS[0].0),
        "Marks" => hint(
            icon::HAND_POINTING,
            "The look of what marks a place or a character the player can pick.",
        )
        .fact("Default", capital(&d.marks)),
        "Highlight" => hint(
            icon::SELECTION,
            "How what the player can pick stands out: with a line around it, or with light over it.",
        )
        .fact("Default", capital(&d.highlight_look)),
        "Behind things" => hint(
            icon::STACK,
            "What shows of a highlight where something else stands in front: nothing, a faint part, or all of it.",
        )
        .fact("Default", capital(&d.highlight_behind)),
        "Highlight objects" => hint(
            icon::CUBE,
            "When things the player can pick are highlighted: always, only under the pointer, or never. A hotspot can have its own choice in Properties.",
        )
        .fact("Default", capital(&d.highlights[0]))
        .fact("Script", "highlight always"),
        "Highlight characters" => hint(
            icon::USER,
            "When characters the player can pick are highlighted: always, only under the pointer, or never.",
        )
        .fact("Default", capital(&d.highlights[1]))
        .fact("Script", "highlight never"),
        "Places" => hint(
            icon::MAP_PIN,
            "The look of the places on the game's map.",
        )
        .fact("Default", capital(&d.places)),
        "Place size" => hint(
            icon::ARROWS_OUT_SIMPLE,
            "The size of all places on the game's map, with their icons and names. A place can have a zoom of its own in the script.",
        )
        .fact("Default", format!("{}%", d.place_size))
        .fact("Range", "50% to 200%"),
        "Clock" => hint(
            icon::CLOCK,
            "Shows the time of day, the weekday and the day at the top of the screen while the player can pick something, in a game that has a clock.",
        )
        .fact("Default", "On")
        .fact("Script", "clock slots"),
        "Button size" => hint(
            icon::ARROWS_OUT_SIMPLE,
            "The size of the clock and of the buttons beside it, with their icons and names.",
        )
        .fact("Default", format!("{}%", d.hud_size))
        .fact("Range", "50% to 200%")
        .fact("Script", "hud button"),
        "Screens" => hint(
            icon::BROWSERS,
            "Copies the built-in screens into the Story folder, where they can be changed. The game uses the copies from then on.",
        )
        .fact("Files", "gui.rks, screens.rks"),
        "Text speed" => hint(
            icon::TEXT_AA,
            "How many characters of a line appear in a second. At 0 the line is there at once. Players can change it in the game's settings.",
        )
        .fact("Default", d.text_speed.to_string())
        .fact("Range", "0 to 400"),
        "Music" => hint(
            icon::MUSIC_NOTES,
            "The volume of music until the player changes it in the game's settings.",
        )
        .fact("Default", volume(0))
        .fact("Range", "0% to 100%"),
        "Sounds" => hint(
            icon::SPEAKER_HIGH,
            "The volume of sounds until the player changes it in the game's settings.",
        )
        .fact("Default", volume(1))
        .fact("Range", "0% to 100%"),
        "Voices" => hint(
            icon::MICROPHONE,
            "The volume of voices until the player changes it in the game's settings.",
        )
        .fact("Default", volume(2))
        .fact("Range", "0% to 100%"),
        "Zipmods" => hint(
            icon::PACKAGE,
            "Before an import copies mods into the project, lists them with their size and waits for an answer.",
        )
        .fact("Default", "On"),
        _ => return crate::daytime_page::about(name),
    })
}

/// The project itself: its name and the pictures the home page shows.
fn project_page(ui: &mut Ui, k: &Look, st: &mut State) {
    let id = ui.id().with("project page");
    text_row(ui, k, id, "Name", &mut st.project.file.name);
    let (icon, cover) = (st.project.file.icon.clone(), st.project.file.cover.clone());
    for (which, name, file) in [(Picture::Icon, "Icon", icon), (Picture::Cover, "Cover", cover)] {
        let file = file.map(|f| st.project.root.join(f));
        match picture_row(ui, k, id.with(name), name, file.as_deref()) {
            Some(PictureAsk::Choose) => {
                let what = match which {
                    Picture::Icon => Pick::Icon,
                    Picture::Cover => Pick::Cover,
                };
                st.pick(what, None, ui.ctx());
            }
            Some(PictureAsk::Remove) => {
                if let Err(e) = st.project.set_picture(which, None) {
                    st.log.error(format!("The picture could not be removed: {e:#}"));
                }
            }
            None => {}
        }
    }
}

enum PictureAsk {
    Choose,
    Remove,
}

/// A picture of the project, with the buttons that choose and remove it.
fn picture_row(ui: &mut Ui, k: &Look, id: egui::Id, name: &str, file: Option<&Path>) -> Option<PictureAsk> {
    let mut ask = None;
    ruled(ui, k, name, None, |ui, rect| {
        let shown = file.and_then(|f| texture(ui.ctx(), f));
        let mut left = rect.left();
        if let Some(shown) = &shown {
            let size = shown.size_vec2() * (rect.height() / shown.size_vec2().y);
            let picture = Rect::from_min_size(rect.min, size);
            ui.painter()
                .image(shown.id(), picture, crate::selector::WHOLE, egui::Color32::WHITE);
            left = picture.right() + 6.0;
        }
        let mut choose = rect.with_min_x(left);
        if file.is_some() {
            let remove = choose.with_min_x(rect.right() - 78.0);
            choose.max.x = remove.left() - 4.0;
            if widgets::action_button(ui, k, remove, id.with("remove"), None, "Remove", true).clicked() {
                ask = Some(PictureAsk::Remove);
            }
        }
        let text = if file.is_some() { "Change" } else { "Choose" };
        if widgets::action_button(ui, k, choose, id.with("choose"), Some(icon::IMAGE), text, true).clicked() {
            ask = Some(PictureAsk::Choose);
        }
    });
    ask
}

/// The texture of a picture file, read again when the file changes.
pub(crate) fn texture(ctx: &egui::Context, file: &Path) -> Option<egui::TextureHandle> {
    let written = std::fs::metadata(file).ok()?.modified().ok()?;
    let id = egui::Id::new(("project picture", file));
    let known = ctx.data(|d| d.get_temp::<(std::time::SystemTime, egui::TextureHandle)>(id));
    if let Some((_, texture)) = known.filter(|(of, _)| *of == written) {
        return Some(texture);
    }
    let picture = crate::library::picture(file)?;
    let texture = ctx.load_texture(file.display().to_string(), picture, crate::library::SHRUNK);
    ctx.data_mut(|d| d.insert_temp(id, (written, texture.clone())));
    Some(texture)
}

/// The rows of a page of the game's settings.
fn page(ui: &mut Ui, k: &Look, st: &mut State, page: usize, scenes: &[String]) {
    if page == TIMES_OF_DAY {
        return crate::daytime_page::show(ui, k, st);
    }
    let id = ui.id().with(("project settings", page));
    let root = st.project.root.clone();
    let mut customise = false;
    let mut show_files = false;
    let file = &mut st.project.file;
    let game = &mut file.game;
    match page {
        1 => {
            text_row(ui, k, id, "Version", &mut game.version);
            text_row(ui, k, id, "Save folder", &mut game.save_folder);
            ruled(ui, k, "Start scene", None, |ui, rect| {
                scene_field(ui, k, rect, id.with("start"), game, &file.scene, scenes);
            });
        }
        2 => {
            ruled(ui, k, "Size", None, |ui, rect| {
                let half = (rect.width() - 4.0) / 2.0;
                for (i, (value, low)) in game.window.iter_mut().zip(SMALLEST).enumerate() {
                    let cell = Rect::from_min_size(
                        rect.min + Vec2::new(i as f32 * (half + 4.0), 0.0),
                        Vec2::new(half, rect.height()),
                    );
                    whole(ui, k, cell, id.with(("size", i)), value, low, LARGEST);
                }
            });
            ruled(ui, k, "Full screen", None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("full"), &mut game.fullscreen, "At start");
            });
        }
        3 => {
            sub(ui, k, "General");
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
            sub(ui, k, "Interaction");
            ruled(ui, k, "Marks", None, |ui, rect| {
                named_field(ui, k, rect, id.with("marks"), &mut game.marks, rk_script::gui::MARKS);
            });
            ruled(ui, k, "Highlight", None, |ui, rect| {
                let looks = rk_script::gui::HIGHLIGHT_LOOKS;
                named_field(ui, k, rect, id.with("highlight"), &mut game.highlight_look, looks);
            });
            ruled(ui, k, "Behind things", None, |ui, rect| {
                let behind = rk_script::gui::BEHIND;
                named_field(ui, k, rect, id.with("behind"), &mut game.highlight_behind, behind);
            });
            for (name, chosen) in ["Highlight objects", "Highlight characters"]
                .iter()
                .zip(&mut game.highlights)
            {
                ruled(ui, k, name, None, |ui, rect| {
                    named_field(ui, k, rect, id.with(name), chosen, rk_script::pick::HIGHLIGHTS);
                });
            }
            sub(ui, k, "Map");
            ruled(ui, k, "Places", None, |ui, rect| {
                named_field(ui, k, rect, id.with("places"), &mut game.places, rk_script::gui::PLACES);
            });
            percent(ui, k, id, "Place size", &mut game.place_size);
            sub(ui, k, "Clock and buttons");
            ruled(ui, k, "Clock", None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("clock"), &mut game.hud_clock, "Show");
            });
            percent(ui, k, id, "Button size", &mut game.hud_size);
        }
        4 => {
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

/// A size from half to twice the usual one.
fn percent(ui: &mut Ui, k: &Look, id: egui::Id, name: &str, value: &mut u32) {
    ruled(ui, k, name, None, |ui, rect| {
        let mut shown = *value as f32;
        widgets::slider(ui, k, rect, id.with(name), &mut shown, (50.0, 200.0), 1.0, 0);
        *value = shown.round().clamp(50.0, 200.0) as u32;
    });
}

/// The window's sizes, in pixels.
const SMALLEST: [u32; 2] = [320, 240];
const LARGEST: u32 = 7680;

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

fn capital(name: &str) -> String {
    let mut letters = name.chars();
    let first = letters.next().map(|c| c.to_uppercase().to_string());
    first.unwrap_or_default() + letters.as_str()
}

/// One of `names`, shown with a capital.
fn named_field(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, chosen: &mut String, names: &[&str]) {
    let resp = widgets::dropdown_field(ui, k, rect, id, &capital(chosen));
    egui::Popup::menu(&resp).show(|ui| {
        for name in names {
            if widgets::check_item(ui, k, chosen == name, &capital(name), "").clicked() {
                *chosen = (*name).to_owned();
            }
        }
    });
}

pub(crate) fn text_row(ui: &mut Ui, k: &Look, id: egui::Id, name: &str, value: &mut String) {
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
    if !found(ui, name) {
        return;
    }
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

/// A settings window over the editor, of one size for every page: its
/// pages listed at the left on the darker well, and at the right a search
/// over the chosen page, whose rows `body` draws. A search shows the rows
/// it finds on every page. Returns whether the window stays open.
pub(crate) fn settings_window(
    ctx: &egui::Context,
    k: &Look,
    title: &str,
    pages: &[(&str, &str)],
    chosen: &mut usize,
    body: impl FnMut(&mut Ui, usize),
) -> bool {
    let id = egui::Id::new((title, "search"));
    let mut search = ctx.data(|d| d.get_temp::<String>(id)).unwrap_or_default();
    let mut open = true;
    widgets::modal_window(ctx, k, title, WIDTH, &mut open, |ui| {
        paged(ui, k, pages, chosen, &mut search, body);
    });
    if !open {
        search.clear();
    }
    ctx.data_mut(|d| d.insert_temp(id, search));
    open
}

fn paged(
    ui: &mut Ui,
    k: &Look,
    pages: &[(&str, &str)],
    chosen: &mut usize,
    search: &mut String,
    mut body: impl FnMut(&mut Ui, usize),
) {
    let t = &k.t;
    let height = HEIGHT.min(ui.ctx().content_rect().height() - FREE).max(240.0);
    let (area, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), height), Sense::hover());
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
        let on = *chosen == i && search.is_empty();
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
            search.clear();
        }
    }
    let shown = (*chosen).min(pages.len() - 1);
    let right = Rect::from_min_max(Pos2::new(list.right() + 16.0, area.top()), area.max);
    let mut page_ui = ui.new_child(UiBuilder::new().max_rect(right));
    let ui = &mut page_ui;
    ui.spacing_mut().item_spacing.y = 0.0;
    widgets::search(ui, k, search, "Search", right.width());
    ui.add_space(8.0);
    let query = search.trim();
    egui::ScrollArea::vertical()
        .id_salt((shown, query.is_empty()))
        .auto_shrink(false)
        .show(ui, |ui| {
            if query.is_empty() {
                page_head(ui, k, pages[shown]);
                searching(ui, "", "", |ui| body(ui, shown));
                return;
            }
            let mut any = false;
            for (i, page) in pages.iter().enumerate() {
                // Whether a page has rows is known once they are drawn, so
                // its title goes by the frame before.
                let id = ui.id().with(("page found", i));
                let had = ui.data(|d| d.get_temp::<bool>(id)).unwrap_or(false);
                if had {
                    page_head(ui, k, *page);
                }
                let has = searching(ui, query, page.0, |ui| body(ui, i)) > 0;
                if had {
                    ui.add_space(12.0);
                }
                if has != had {
                    ui.data_mut(|d| d.insert_temp(id, has));
                    ui.ctx().request_repaint();
                }
                any |= has;
            }
            if !any {
                let at = ui.cursor().min + Vec2::new(8.0, k.d.row / 2.0);
                widgets::label(ui.painter(), k, at, "No matches", t.text_dim);
            }
        });
}

/// Where a field can stand beside the title of a page, which was drawn just
/// before.
pub(crate) fn beside_title(ui: &Ui, k: &Look) -> Rect {
    let line = Pos2::new(ui.max_rect().right(), ui.cursor().top() - 6.0 - (k.d.row + 10.0) / 2.0);
    Rect::from_min_max(
        Pos2::new(line.x - 200.0, line.y - k.field() / 2.0),
        Pos2::new(line.x - 6.0, line.y + k.field() / 2.0),
    )
}

/// A page's title, its icon before it, over a line.
fn page_head(ui: &mut Ui, k: &Look, (title, sign): (&str, &str)) {
    let (head, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row + 10.0), Sense::hover());
    let p = ui.painter();
    glyph(
        p,
        k,
        Pos2::new(head.left() + 8.0, head.center().y),
        sign,
        16.0,
        k.t.text_bright,
    );
    p.text(
        Pos2::new(head.left() + 24.0, head.center().y),
        egui::Align2::LEFT_CENTER,
        title,
        k.bold(k.d.text + 2.0),
        k.t.text_bright,
    );
    ui.add_space(6.0);
    hair_h(ui.painter(), head.left(), head.right(), ui.cursor().top(), k.t.line);
}

#[cfg(test)]
mod tests {
    use super::*;

    fn look() -> Look {
        Look {
            t: crate::theme::THEME,
            d: crate::design::Design::D.spec(),
        }
    }

    /// The names of the rows a settings window shows for `search`.
    fn rows(search: &str) -> Vec<&'static str> {
        const ROWS: [&[&str]; 2] = [&["Version", "Save folder"], &["Size", "Full screen"]];
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        ctx.data_mut(|d| d.insert_temp(egui::Id::new(("Test", "search")), search.to_owned()));
        let mut shown = Vec::new();
        let mut out = ctx.run_ui(egui::RawInput::default(), |ui| {
            let pages = [("Game", icon::X), ("Window", icon::X)];
            let ctx = ui.ctx().clone();
            shown.clear();
            settings_window(&ctx, &look(), "Test", &pages, &mut 0, |ui, i| {
                for name in ROWS[i] {
                    ruled(ui, &look(), name, None, |_, _| shown.push(*name));
                }
            });
        });
        out.textures_delta.clear();
        shown
    }

    #[test]
    fn a_search_finds_settings_on_every_page() {
        assert_eq!(rows(""), ["Version", "Save folder"]);
        assert_eq!(rows("s"), ["Version", "Save folder", "Size", "Full screen"]);
        assert_eq!(rows("FULL "), ["Full screen"]);
        assert_eq!(rows("window"), ["Size", "Full screen"], "a page's title finds its rows");
        assert!(rows("nothing").is_empty());
    }

    #[test]
    fn every_project_setting_is_explained() {
        let mut st = State::new(Project::none(), crate::scene::Scene::new());
        let rows = hint::tests::asked(|ui, k| project_page(ui, k, &mut st));
        assert_eq!(rows, ["Name", "Icon", "Cover"]);
        assert!(rows.iter().all(|row| about_project(row).is_some()));
        assert_eq!(PAGES[TIMES_OF_DAY].0, "Times of Day");
        let others = |i: &usize| ![0, TIMES_OF_DAY].contains(i);
        for (i, (title, _)) in PAGES.iter().enumerate().filter(|(i, _)| others(i)) {
            let rows = hint::tests::asked(|ui, k| page(ui, k, &mut st, i, &[]));
            assert!(!rows.is_empty(), "{title}");
            for row in rows {
                assert!(about(&row).is_some(), "{title}: {row}");
            }
        }
        for row in ["Name", "Colour", "Starts at", "Values", "Add"] {
            assert!(about(row).is_some(), "{row}");
        }
    }
}
