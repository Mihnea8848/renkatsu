// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Preferences window under Edit: the user's own settings, saved as
//! soon as they change.

use crate::editor::{ScriptColors, SIZES};
use crate::project_settings::{paged, ruled};
use crate::settings::{FrameRate, Mascot, Runs, Simulation};
use crate::state::{Look, State};
use crate::widgets::{self, Marker};
use egui::{Rect, Ui};
use egui_phosphor::regular as icon;

/// The window's pages: name and icon.
const PAGES: [(&str, &str); 6] = [
    ("General", icon::GEAR_SIX),
    ("Games", icon::FOLDER_OPEN),
    ("Viewport", icon::MONITOR),
    ("In-Editor Simulation", icon::PERSON_SIMPLE_RUN),
    ("Sound", icon::SPEAKER_HIGH),
    ("Script Editor", icon::CODE),
];

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    if !st.preferences_open {
        return;
    }
    let mut open = true;
    let before = st.settings.clone();
    let mut chosen = st.preferences_page;
    widgets::modal_window(ctx, k, "Preferences", 640.0, &mut open, |ui| {
        paged(ui, k, &PAGES, &mut chosen, |ui, i| page(ui, k, st, i));
    });
    st.preferences_page = chosen;
    let asks = |s: &crate::settings::Settings| (s.check_updates, s.show_news);
    if asks(&st.settings) != asks(&before) {
        st.fetch_feed();
    }
    if st.settings.audio_device != before.audio_device {
        st.audio.set_device(st.settings.audio_device.clone());
    }
    if st.settings != before && !st.scripted {
        if let Err(e) = st.settings.save() {
            eprintln!("could not save the settings: {e:#}");
        }
    }
    st.preferences_open = open;
    if !open {
        st.audio_devices = None;
    }
}

/// One page's rows.
fn page(ui: &mut Ui, k: &Look, st: &mut State, page: usize) {
    let id = ui.id().with(("preferences", page));
    match page {
        0 => {
            let s = &mut st.settings;
            let checks = [
                ("Project selector", &mut s.show_project_selector, "Show at start"),
                ("Updates", &mut s.check_updates, "Check at start"),
                ("News", &mut s.show_news, "Show on the home page"),
            ];
            for (name, on, text) in checks {
                ruled(ui, k, name, None, |ui, rect| {
                    widgets::checkbox(ui, k, rect, id.with(name), on, text);
                });
            }
            ruled(ui, k, "Mascot", None, |ui, rect| {
                let mut chosen = Mascot::ALL.iter().position(|m| *m == s.mascot).unwrap_or(0);
                widgets::combo(
                    ui,
                    k,
                    rect,
                    id.with("mascot"),
                    &mut chosen,
                    &Mascot::ALL.map(Mascot::label),
                );
                s.mascot = Mascot::ALL[chosen];
            });
            ruled(ui, k, "Loading screen", None, |ui, rect| {
                let text = "Show the project's picture";
                widgets::checkbox(ui, k, rect, id.with("loading"), &mut s.loading_picture, text);
            });
            let mut open_folder = false;
            ruled(ui, k, "Settings folder", None, |ui, rect| {
                let button = rect.with_max_x(rect.left() + 90.0);
                open_folder = widgets::action_button(ui, k, button, id.with("folder"), None, "Open", true).clicked();
            });
            if open_folder {
                open_settings_folder(st);
            }
        }
        1 => {
            let koikatsu = rk_core::Config::load().ok().map(|c| c.game_dir);
            let folders = [
                ("Koikatsu folder", koikatsu, crate::dialogs::Pick::GameFolder),
                (
                    "AiComi folder",
                    rk_core::aicomi_dir(),
                    crate::dialogs::Pick::AicomiFolder,
                ),
            ];
            for (name, folder, pick) in folders {
                let mut browse = false;
                ruled(ui, k, name, None, |ui, rect| {
                    let w = 90.0;
                    let field = rect.with_max_x(rect.right() - w - 4.0);
                    let shown = folder.as_ref().map_or("None".to_owned(), |d| d.display().to_string());
                    widgets::value_box(ui, k, field, &shown);
                    let button = Rect::from_min_max(egui::pos2(field.right() + 4.0, rect.top()), rect.max);
                    browse = widgets::action_button(ui, k, button, id.with(name), None, "Browse", true).clicked();
                });
                if browse {
                    st.pick(pick, folder, ui.ctx());
                }
            }
        }
        2 => {
            let s = &mut st.settings;
            ruled(ui, k, "Smooth edges", None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("edges"), &mut s.smooth_edges, "On");
            });
            ruled(ui, k, "Flag spaces", None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("flags"), &mut s.flag_spaces, "Show all");
            });
            let restart = (s.frame_rate.vsync() != st.vsync_at_start).then_some("Applies after a restart");
            ruled(ui, k, "Frame rate", None, |ui, rect| {
                let mut chosen = FrameRate::ALL.iter().position(|r| *r == s.frame_rate).unwrap_or(0);
                let names = FrameRate::ALL.map(|r| r.label());
                widgets::combo(ui, k, rect, id.with("rate"), &mut chosen, &names);
                s.frame_rate = FrameRate::ALL[chosen];
            });
            if let Some(note) = restart {
                ui.add_space(6.0);
                ui.label(egui::RichText::new(note).color(k.t.accent));
            }
        }
        3 => {
            let s = &mut st.settings.simulation;
            let names = Runs::ALL.map(Runs::label);
            let at = |runs: Runs| Runs::ALL.iter().position(|r| *r == runs).unwrap_or(0);
            ruled(ui, k, Simulation::ALL, None, |ui, rect| {
                let mixed = names.len();
                let mut chosen = s.all().map_or(mixed, at);
                widgets::combo_or(ui, k, rect, id.with("all"), &mut chosen, &names, Simulation::MIXED);
                if chosen != mixed {
                    *s = Simulation::of(Runs::ALL[chosen]);
                }
            });
            for (name, runs) in s.rows() {
                ruled(ui, k, name, None, |ui, rect| {
                    let mut chosen = at(*runs);
                    widgets::combo(ui, k, rect, id.with(name), &mut chosen, &names);
                    *runs = Runs::ALL[chosen];
                });
            }
        }
        4 => {
            let devices = st.audio_devices.get_or_insert_with(rk_audio::output_devices).clone();
            let chosen = &mut st.settings.audio_device;
            ruled(ui, k, "Output", None, |ui, rect| {
                let mut names = vec!["System default"];
                names.extend(devices.iter().map(|d| d.name.as_str()));
                let mut at = chosen
                    .as_ref()
                    .and_then(|id| devices.iter().position(|d| &d.id == id))
                    .map_or(0, |i| i + 1);
                widgets::combo(ui, k, rect, id.with("output"), &mut at, &names);
                *chosen = at.checked_sub(1).map(|i| devices[i].id.clone());
            });
        }
        _ => {
            let s = &mut st.settings;
            ruled(ui, k, "Colours", None, |ui, rect| {
                let mut chosen = ScriptColors::ALL
                    .iter()
                    .position(|c| *c == s.script_colors)
                    .unwrap_or(0);
                let names = ScriptColors::ALL.map(ScriptColors::label);
                widgets::combo(ui, k, rect, id.with("colours"), &mut chosen, &names);
                s.script_colors = ScriptColors::ALL[chosen];
            });
            ruled(ui, k, "Text size", None, |ui, rect| {
                let mut size = s.script_size.round();
                let field = rect.with_max_x(rect.left() + 90.0);
                widgets::number_to(ui, k, field, id.with("size"), &mut size, Marker::None, true, 0.1, 0);
                if size.round() != s.script_size.round() {
                    s.script_size = size.round().clamp(*SIZES.start(), *SIZES.end());
                }
            });
        }
    }
}

/// Shows the folder the settings file is kept in, made first when
/// nothing was saved yet.
fn open_settings_folder(st: &mut State) {
    let Some(dir) = crate::settings::Settings::path().and_then(|p| p.parent().map(|d| d.to_path_buf())) else {
        st.log.error("No settings folder on this system");
        return;
    };
    let opened = std::fs::create_dir_all(&dir)
        .map_err(anyhow::Error::from)
        .and_then(|()| crate::content::reveal(&dir));
    if let Err(e) = opened {
        st.log.error(format!("Could not open {}: {e:#}", dir.display()));
    }
}
