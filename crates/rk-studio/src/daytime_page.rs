// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The page of the times of day in Project Settings: the day with its
//! times, and under them all that the chosen one changes in every scene.

use egui::{Sense, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::day_bar::clock_text;
use crate::daytime_edit::COLOURS;
use crate::daytime_menu::{self, Open};
use crate::daytimes::{self, Changes, Time, MAP, SHOWN};
use crate::hint::{self, Hint};
use crate::map_menu::{light_pictures, own_sun, sun_elevation, sun_heading};
use crate::project::{GameSettings, SOUNDS};
use crate::project_settings::ruled;
use crate::properties::{effect_rows, filter_decay_steps, found, listed, row, searched, time_pictures};
use crate::scene::{Content, MapTime, Object};
use crate::scene_sound::is_sound_file;
use crate::state::{Look, State};
use crate::widgets::{self, hair_h};

const BACKGROUND: &str = "Background";
const VOLUME: &str = "Volume";

pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    let times = st.daytimes.times(&st.doc);
    let known = |name: &Option<String>| name.as_ref().is_some_and(|n| times.iter().any(|t| t.name == *n));
    if !known(&st.daytime_page) {
        let first = times.first().map(|t| t.name.clone());
        st.daytime_page = st
            .doc
            .times
            .chosen
            .clone()
            .filter(|c| known(&Some(c.clone())))
            .or(first);
    }
    ruled(ui, k, "Fade", None, |ui, rect| {
        let seconds = &mut st.project.file.game.daytime_fade;
        widgets::slider(ui, k, rect, ui.id().with("fade"), seconds, (0.0, 10.0), 0.1, 1);
    });
    if searched(ui).is_empty() {
        ui.add_space(10.0);
        list(ui, k, st, &times);
        ui.add_space(8.0);
        let line = ui.max_rect();
        hair_h(ui.painter(), line.left(), line.right(), ui.cursor().top(), k.t.line);
    }
    let shown = st.daytime_page.clone();
    if let Some(time) = times.iter().find(|t| Some(&t.name) == shown.as_ref()) {
        chosen(ui, k, st, time);
    }
}

pub(crate) fn about(name: &str) -> Option<Hint> {
    let (sign, text) = match name {
        "Fade" => {
            let usual = GameSettings::default().daytime_fade;
            let hint = Hint::new(
                icon::CIRCLE_HALF,
                name,
                "How long light and sound take to change when the clock comes to another time. A script can give a change its own length: daytime \"Storm\" over 3.0.",
            );
            return Some(
                hint.fact("Default", format!("{usual} seconds"))
                    .fact("Range", "0 to 10 seconds"),
            );
        }
        "Name" => (
            icon::TEXT_T,
            "The name of the time in scripts and scenes. A new name is written to all of them.",
        ),
        "Colour" => (
            icon::PALETTE,
            "The colour of the time in the editor. It is not seen in the game.",
        ),
        "Starts at" => (
            icon::CLOCK,
            "The hour the time begins, written as 18:30. It lasts until the next time begins. A time without an hour is shown only when the story asks for it.",
        ),
        "Values" => (
            icon::SLIDERS_HORIZONTAL,
            "Closes this window and shows the open scene at this time. Values of the map and the effects changed there count for all scenes.",
        ),
        "Add" => (
            icon::PLUS,
            "Adds a value of the map, an effect or the sound for this time to change. Everything else stays as the scene has it.",
        ),
        BACKGROUND => (
            icon::SPEAKER_HIGH,
            "The sound that plays over and over at this time, such as birds or rain.",
        ),
        VOLUME => (icon::SPEAKER_LOW, "How loud the background sound is."),
        _ => return None,
    };
    Some(Hint::new(sign, name, text))
}

fn list(ui: &mut Ui, k: &Look, st: &mut State, times: &[Time]) {
    let shown = st.daytime_page.clone();
    let mut next = daytime_menu::day(ui, k, st, times, shown.as_deref());
    ui.add_space(5.0);
    let height = daytime_menu::ROWS * daytime_menu::ROW;
    if let Some(Some(name)) = daytime_menu::list(ui, k, st, times, shown.as_deref(), false, height) {
        next = Some(name);
    }
    if daytime_menu::action(ui, k, icon::PLUS, "New time of day") {
        st.daytime_menu.open = Open::Name(None, st.free_daytime_name());
    }
    if next.is_some() {
        st.daytime_page = next;
    }
}

fn chosen(ui: &mut Ui, k: &Look, st: &mut State, time: &Time) {
    let id = ui.id().with(("time of day", &time.name));
    ruled(ui, k, "Name", None, |ui, rect| {
        if let Some(typed) = widgets::text_field(ui, k, rect, id.with("name"), &time.name, "") {
            st.rename_daytime(ui.ctx(), &time.name, &typed);
        }
    });
    ruled(ui, k, "Colour", None, |ui, rect| {
        let [r, g, b, _] = daytime_menu::tint(st, time).to_array();
        let before = [r, g, b].map(|c| f32::from(c) / 255.0);
        let mut color = before;
        widgets::color_field_from(ui, k, rect, id.with("colour"), &mut color, &COLOURS);
        if color != before {
            let held = ui.input(|i| i.pointer.any_down());
            daytime_menu::set_colour(st, &time.name, color, held);
        }
    });
    let off = st.daytime_span(&time.name).is_none();
    ruled(
        ui,
        k,
        "Starts at",
        off.then_some("The clock has no hours"),
        |ui, rect| {
            let start = time.start.map_or_else(String::new, clock_text);
            if let Some(typed) = widgets::text_field(ui, k, rect, id.with("start"), &start, "Set by the story") {
                match minute(&typed) {
                    Some(minute) => st.start_daytime(ui.ctx(), &time.name, minute),
                    None => st.say_wrong("An hour is written as 18:30"),
                }
            }
        },
    );
    ruled(ui, k, "Values", None, |ui, rect| {
        let sign = Some(icon::EYE);
        if widgets::action_button(ui, k, rect, id.with("viewport"), sign, "Edit in viewport", true).clicked() {
            st.doc.times.chosen = Some(time.name.clone());
            st.doc.times.here = false;
            st.project_settings_open = false;
        }
    });
    let before = daytimes::find(&st.doc.times.project, &time.name)
        .cloned()
        .unwrap_or_default();
    let mut changes = before.clone();
    for (group, name) in daytimes::groups() {
        values(ui, k, st, id.with(group), (group, name), &mut changes);
    }
    sound(ui, k, st, id, &mut changes);
    if found(ui, "Add") {
        ui.add_space(12.0);
        add(ui, k, st, id, &mut changes);
        ui.add_space(12.0);
    }
    if changes != before {
        let held = ui.input(|i| i.pointer.any_down());
        st.doc.edit_daytime(&time.name, held, |c| *c = changes);
    }
}

/// `18:30`, `18.30` or `18` as minutes.
fn minute(text: &str) -> Option<u32> {
    let text = text.trim().replace('.', ":");
    let (hour, minute) = text.split_once(':').unwrap_or((&text, "0"));
    let minute = minute.parse::<u32>().ok().filter(|m| *m < 60)?;
    hour.parse::<u32>().ok()?.checked_mul(60)?.checked_add(minute)
}

fn heading(ui: &mut Ui, k: &Look, name: &str) {
    if !searched(ui).is_empty() {
        return;
    }
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), 34.0), Sense::hover());
    let at = egui::Pos2::new(rect.left() + 16.0, rect.bottom() - 13.0);
    let p = ui.painter();
    p.text(at, egui::Align2::LEFT_CENTER, name, k.bold(k.d.text), k.t.text_bright);
    hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.line);
    ui.add_space(4.0);
}

/// What the time changes of the map or of an effect.
fn values(ui: &mut Ui, k: &Look, st: &mut State, id: egui::Id, (group, name): (&str, &str), changes: &mut Changes) {
    let rows = changes.rows(group);
    let Some(before) = changes.sample(st.doc.scene(), group).filter(|_| !rows.is_empty()) else {
        return;
    };
    let mut after = before.clone();
    heading(ui, k, name);
    let map = (group == MAP).then_some(crate::map_menu::about as hint::Rows);
    let explained = hint::rows(ui, map);
    let taken = listed(ui, rows, |ui| {
        if group != MAP {
            row(ui, k, SHOWN, None, |ui, rect| {
                widgets::checkbox(ui, k, rect, id.with("shown"), &mut after.visible, "");
            });
        }
        match &mut after.content {
            Content::Effect { effect } => effect_rows(ui, k, id, effect),
            _ => map_rows(ui, k, st, id, &mut after),
        }
    });
    hint::rows(ui, explained);
    changes.edited(group, &before, &after);
    if let Some(row) = taken {
        changes.remove(group, &row);
    }
}

fn map_rows(ui: &mut Ui, k: &Look, st: &mut State, id: egui::Id, object: &mut Object) {
    let Content::Map {
        time,
        light_intensity,
        filter_decay,
        sun,
        ..
    } = &mut object.content
    else {
        return;
    };
    // The open scene's map stands for all of them.
    let map = st.doc.scene().objects().iter().find_map(|o| match &o.content {
        Content::Map { map, .. } => Some(map.clone()),
        _ => None,
    });
    let pictures = map.map(|map| light_pictures(ui.ctx(), st, &map)).unwrap_or_default();
    if pictures.iter().any(Option::is_some) {
        time_pictures(ui, k, id.with("light"), time, &MapTime::ALL, &pictures);
    } else {
        row(ui, k, "Map light", None, |ui, rect| {
            let mut chosen = MapTime::ALL.iter().position(|t| t == time).unwrap_or(0);
            let names = MapTime::ALL.map(|t| t.label());
            widgets::segmented(ui, k, rect, id.with("light"), &mut chosen, &names);
            *time = MapTime::ALL[chosen];
        });
    }
    let was = sun.unwrap_or_else(|| own_sun(st));
    let mut angles = was;
    row(ui, k, "Sun heading", None, |ui, rect| {
        sun_heading(ui, k, rect, id.with("heading"), &mut angles, None);
    });
    row(ui, k, "Sun elevation", None, |ui, rect| {
        sun_elevation(ui, k, rect, id.with("elevation"), &mut angles);
    });
    if angles != was {
        *sun = Some(angles);
    }
    row(ui, k, "Light intensity", None, |ui, rect| {
        widgets::slider(ui, k, rect, id.with("intensity"), light_intensity, (0.0, 1.0), 0.005, 2);
    });
    row(ui, k, "Filter decay", None, |ui, rect| {
        filter_decay_steps(ui, k, rect, id.with("decay"), filter_decay);
    });
}

fn sound(ui: &mut Ui, k: &Look, st: &State, id: egui::Id, changes: &mut Changes) {
    let sound = &mut changes.sound;
    let mut rows = Vec::new();
    rows.extend(sound.background.is_some().then_some(BACKGROUND));
    rows.extend(sound.volume.is_some().then_some(VOLUME));
    if rows.is_empty() {
        return;
    }
    heading(ui, k, "Sound");
    let taken = listed(ui, rows, |ui| {
        if let Some(file) = &mut sound.background {
            row(ui, k, BACKGROUND, None, |ui, rect| {
                background(ui, k, st, rect, id, file)
            });
        }
        if let Some(volume) = &mut sound.volume {
            row(ui, k, VOLUME, None, |ui, rect| {
                widgets::slider(ui, k, rect, id.with(VOLUME), volume, (0.0, 1.0), 0.005, 2);
            });
        }
    });
    match taken.as_deref() {
        Some(BACKGROUND) => sound.background = None,
        Some(_) => sound.volume = None,
        None => {}
    }
}

fn background(ui: &mut Ui, k: &Look, st: &State, rect: egui::Rect, id: egui::Id, file: &mut String) {
    let name = |file: &str| match file {
        "" => "None".to_owned(),
        file => file.trim_start_matches("Sounds/").to_owned(),
    };
    let resp = widgets::dropdown_field(ui, k, rect, id.with(BACKGROUND), &name(file));
    egui::Popup::menu(&resp).show(|ui| {
        let folders = std::iter::once(SOUNDS.to_owned()).chain(crate::content::folders(&st.project, SOUNDS));
        let files = folders.flat_map(|f| crate::content::files(&st.project, &f));
        for other in std::iter::once(String::new()).chain(files.filter(|f| is_sound_file(f))) {
            if widgets::check_item(ui, k, other == *file, &name(&other), "").clicked() {
                *file = other;
            }
        }
    });
}

/// The values the time does not change yet, by what they are of.
fn add(ui: &mut Ui, k: &Look, st: &State, id: egui::Id, changes: &mut Changes) {
    row(ui, k, "Add", None, |ui, rect| {
        let resp = widgets::dropdown_field(ui, k, rect, id.with("add"), "Choose a value");
        egui::Popup::menu(&resp).show(|ui| {
            for (group, name) in daytimes::groups() {
                let set = changes.rows(group);
                let left: Vec<&str> = daytimes::values_of(group).filter(|v| !set.contains(v)).collect();
                if left.is_empty() {
                    continue;
                }
                let sign = match group {
                    MAP => crate::kinds::Kind::Map.glyph(),
                    _ => crate::kinds::Kind::Effect.glyph(),
                };
                widgets::menu_sub(ui, k, sign, name, |ui| {
                    for value in left {
                        if widgets::menu_item(ui, k, "", value, "", true) {
                            if let Some(sample) = changes.sample(st.doc.scene(), group) {
                                changes.put(group, value, &sample);
                            }
                        }
                    }
                });
            }
            let sound = &mut changes.sound;
            if sound.background.is_some() && sound.volume.is_some() {
                return;
            }
            widgets::menu_sub(ui, k, crate::kinds::Kind::Sound.glyph(), "Sound", |ui| {
                if sound.background.is_none() && widgets::menu_item(ui, k, "", BACKGROUND, "", true) {
                    sound.background = Some(String::new());
                }
                if sound.volume.is_none() && widgets::menu_item(ui, k, "", VOLUME, "", true) {
                    sound.volume = Some(1.0);
                }
            });
        });
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn hours_are_typed_in_more_than_one_way() {
        assert_eq!(
            [minute("18:30"), minute(" 6.05"), minute("7")],
            [Some(1110), Some(365), Some(420)]
        );
        assert_eq!([minute("18:60"), minute("late"), minute("")], [None; 3]);
    }
}
