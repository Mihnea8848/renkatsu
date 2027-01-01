// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! One value of the scene at a time of day: what it is, and its field.

use egui::{Color32, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use toml::Value;

use crate::daytime_page::{background, ALL_DAY};
use crate::daytime_slots::{At, Part, Set, Slot, BACKGROUND, VOLUME};
use crate::daytimes::{short, NONE, SHOWN};
use crate::map_menu::own_sun;
use crate::properties::FINE;
use crate::scene::{Content, MapTime, Object, FILTERS};
use crate::state::{Look, State};
use crate::widgets::{self, glyph, Marker};

/// A row whose value times of day can change.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Row {
    pub part: Part,
    pub name: &'static str,
    pub kind: Kind,
    /// Whether it is of a light, which is one scene's.
    pub light: bool,
    /// Where an edit of it goes.
    pub place: Set,
    /// The map's own sun.
    sun: [f32; 2],
}

impl Row {
    /// A row of an object, or without one of the background sound.
    pub fn new(st: &State, place: Set, part: Part, object: Option<&Object>, name: &'static str) -> Row {
        let light = object.is_some_and(|o| matches!(o.content, Content::Light { .. }));
        Row {
            part,
            name,
            kind: object.map_or_else(|| sound_kind(name), |o| kind(o, name)),
            light,
            place: if light { Set::Here } else { place },
            sun: own_sun(st),
        }
    }

    pub fn shown(&self, at: &At) -> Shown {
        read(self.kind, self.name, at.value(self.place), self.sun)
    }

    /// Its value in a word or two.
    pub fn words(&self, at: &At) -> String {
        // The sun is never off: it stands where the map has it.
        let number = matches!(self.kind, Kind::Number(..)) && !self.name.starts_with("Sun ");
        if number && at.value(self.place).as_str() == Some(NONE) {
            return "Off".to_owned();
        }
        words(self.kind, &self.shown(at))
    }

    /// Its field for one or more slots, with the button that takes the
    /// value out at the right of `rect`.
    pub fn field(&self, ui: &mut Ui, k: &Look, st: &mut State, slots: &[Slot], values: &[At], rect: Rect) {
        let (Some(slot), Some(first)) = (slots.first(), values.first()) else {
            return;
        };
        let place = self.place;
        let mixed = values.iter().any(|at| at.value(place) != first.value(place));
        let id = ui
            .id()
            .with((self.part, self.name, slot.name, slot.at, place == Set::Here));
        let mut old = self.shown(first);
        if let (Shown::Number(n), Kind::Number(low, high, _)) = (&mut old, self.kind) {
            *n = n.clamp(low, high);
        }
        let mut new = old.clone();
        let mut child = ui.new_child(egui::UiBuilder::new().max_rect(rect));
        if !values.iter().all(|at| at.changed(place)) {
            // As it comes from the time in all scenes, or from the scene.
            child.set_opacity(0.5);
        }
        let picked = editor(&mut child, k, st, rect, id, self.kind, &mut new, mixed);
        if picked || new != old {
            let held = ui.input(|i| i.pointer.any_down());
            for (i, (slot, at)) in slots.iter().zip(values).enumerate() {
                let value = write(self.kind, self.name, at.value(place), &new, self.sun);
                // All of them are one step of the history.
                let held = held || i + 1 < slots.len();
                st.doc.set_at(*slot, self.part, self.name, place, Some(value), held);
            }
        }
        let button = Pos2::new(rect.right() + TAKE_OUT / 2.0, rect.center().y);
        let set = values.iter().any(|at| at.set[place as usize]);
        if set && widgets::take_out(ui, k, id.with("take out"), button) {
            for (i, slot) in slots.iter().enumerate() {
                let more = i + 1 < slots.len();
                st.doc.set_at(*slot, self.part, self.name, place, None, more);
            }
        }
    }
}

/// How wide the button beside a field is.
pub const TAKE_OUT: f32 = 22.0;

/// The switch between the open scene and all of them, for where edits go.
pub fn places(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect) {
    let scene = st.project.open_scene_name(&st.doc.scene().name).to_owned();
    let scene = crate::properties::elided(ui, &scene, k.font(), rect.width() / 2.0 - 12.0);
    let mut chosen = usize::from(!st.doc.times.here);
    let id = ui.id().with("edit in");
    widgets::segmented(ui, k, rect, id, &mut chosen, &[&scene, "All scenes"]);
    st.doc.times.here = chosen == 0;
}

/// The switch between all day and the time that shows, for where edits of a
/// weather or an event go.
pub fn when(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect) {
    let id = ui.id().with("edit when");
    let Some(now) = st.doc.daytime() else {
        widgets::segmented(ui, k, rect, id, &mut 0, &[ALL_DAY]);
        return;
    };
    let now = crate::properties::elided(ui, now, k.font(), rect.width() / 2.0 - 12.0);
    let mut chosen = usize::from(st.doc.times.only_now);
    widgets::segmented(ui, k, rect, id, &mut chosen, &[ALL_DAY, &now]);
    st.doc.times.only_now = chosen == 1;
}

/// What a value is, for its field.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Kind {
    Number(f32, f32, usize),
    /// A colour; with one to start from where the map has its own.
    Colour(Option<[f32; 3]>),
    Switch,
    Choice(&'static [&'static str]),
    SoundFile,
}

impl Kind {
    pub fn is_map_light(self) -> bool {
        matches!(self, Kind::Choice(names) if names == LIGHTS)
    }
}

#[derive(Debug, Clone, PartialEq)]
pub enum Shown {
    Number(f32),
    Colour(Option<[f32; 3]>),
    Switch(bool),
    Choice(usize),
    SoundFile(String),
}

const MAPS_OWN: &str = "Map's own";
const LIGHTS: [&str; 3] = ["Day", "Evening", "Night"];
const FILTER: [&str; FILTERS.len() + 1] = {
    let mut names = [MAPS_OWN; FILTERS.len() + 1];
    let mut i = 0;
    while i < FILTERS.len() {
        names[i + 1] = FILTERS[i];
        i += 1;
    }
    names
};
const DECAY: [&str; 5] = ["None", "25%", "50%", "75%", "100%"];
/// How far one sees in mist that is switched on.
const MIST: f32 = 6.0;

pub fn kind(object: &Object, row: &str) -> Kind {
    match (&object.content, row) {
        (_, "Map light") => Kind::Choice(&LIGHTS),
        (_, "Filter decay") => Kind::Choice(&DECAY),
        (_, "Filter") => Kind::Choice(&FILTER),
        (_, "Ground mist" | SHOWN) => Kind::Switch,
        (_, "Sun heading") => Kind::Number(0.0, 359.0, 0),
        (_, "Sun elevation") => Kind::Number(-90.0, 90.0, 0),
        (Content::Light { .. }, "Colour") | (_, "Sky brightness") => Kind::Colour(None),
        (_, "Colour") => Kind::Colour(Some(crate::scene::FOG_COLOUR)),
        (_, "Ray colour") => Kind::Colour(Some([1.0; 3])),
        (Content::Light { .. }, _) => Kind::Number(0.0, 8.0, 2),
        (Content::Effect { effect }, _) => {
            let (low, high) = effect.range(row);
            Kind::Number(low, high, 2)
        }
        _ => Kind::Number(0.0, 1.0, 2),
    }
}

fn sound_kind(row: &str) -> Kind {
    match row {
        VOLUME => Kind::Number(0.0, 1.0, 2),
        _ => Kind::SoundFile,
    }
}

/// A value as its field shows it. `sun` is the map's own.
fn read(kind: Kind, row: &str, value: &Value, sun: [f32; 2]) -> Shown {
    let none = value.as_str() == Some(NONE);
    match kind {
        Kind::Number(_, high, _) => Shown::Number(match row {
            "Sun heading" => angles(value, sun)[0],
            "Sun elevation" => angles(value, sun)[1],
            // Without fog or mist one sees as far as can be.
            _ => number(value).unwrap_or(high),
        }),
        Kind::Colour(_) => Shown::Colour(value.clone().try_into().ok()),
        Kind::Switch => Shown::Switch(value.as_bool().unwrap_or(!none)),
        Kind::SoundFile => Shown::SoundFile(value.as_str().unwrap_or_default().to_owned()),
        Kind::Choice(names) => Shown::Choice(match row {
            "Map light" => {
                let light = value.clone().try_into::<MapTime>().unwrap_or_default();
                MapTime::ALL.iter().position(|t| *t == light).unwrap_or(0)
            }
            // A file can have a number that is none of them.
            "Filter" => {
                let filter = value.as_integer().and_then(|f| usize::try_from(f).ok());
                filter.filter(|f| *f < names.len() - 1).map_or(0, |f| f + 1)
            }
            _ => (number(value).unwrap_or(0.0).clamp(0.0, 1.0) * (names.len() - 1) as f32).round() as usize,
        }),
    }
}

/// What a value becomes when its field shows `shown`.
fn write(kind: Kind, row: &str, old: &Value, shown: &Shown, sun: [f32; 2]) -> Value {
    let float = |n: f32| short(Value::from(f64::from(n)));
    match (shown, kind) {
        (Shown::Number(n), _) => match row {
            "Sun heading" => Value::from(vec![float(*n), float(angles(old, sun)[1])]),
            "Sun elevation" => Value::from(vec![float(angles(old, sun)[0]), float(*n)]),
            _ => float(*n),
        },
        (Shown::Colour(Some(color)), _) => Value::from(color.map(float).to_vec()),
        (Shown::Switch(on), _) if row == SHOWN => Value::from(*on),
        (Shown::Switch(true), _) => float(MIST),
        (Shown::Colour(None) | Shown::Switch(false), _) => Value::from(NONE),
        (Shown::Choice(chosen), Kind::Choice(names)) => match row {
            "Map light" => Value::try_from(MapTime::ALL[*chosen]).unwrap_or_else(|_| old.clone()),
            "Filter" => chosen
                .checked_sub(1)
                .map_or(Value::from(NONE), |f| Value::from(f as i64)),
            _ => float(*chosen as f32 / (names.len() - 1) as f32),
        },
        (Shown::SoundFile(file), _) => Value::from(file.as_str()),
        (Shown::Choice(_), _) => old.clone(),
    }
}

fn number(value: &Value) -> Option<f32> {
    let whole = value.as_integer().map(|n| n as f32);
    value.as_float().map(|n| n as f32).or(whole)
}

fn angles(value: &Value, sun: [f32; 2]) -> [f32; 2] {
    value.clone().try_into().unwrap_or(sun)
}

fn words(kind: Kind, shown: &Shown) -> String {
    match (shown, kind) {
        (Shown::Number(n), Kind::Number(_, _, places)) => format!("{n:.places$}"),
        (Shown::Colour(Some(color)), _) => {
            let [r, g, b] = widgets::to_bytes(*color);
            format!("{r:02X}{g:02X}{b:02X}")
        }
        (Shown::Colour(None), _) => MAPS_OWN.to_owned(),
        (Shown::Switch(on), _) => if *on { "On" } else { "Off" }.to_owned(),
        (Shown::Choice(i), Kind::Choice(names)) => names[*i].to_owned(),
        (Shown::SoundFile(file), _) => match std::path::Path::new(file).file_stem() {
            Some(name) => name.to_string_lossy().into_owned(),
            None => "None".to_owned(),
        },
        _ => String::new(),
    }
}

/// The sign of a light of the map, by its place in `LIGHTS`.
pub fn light_sign(light: usize) -> (&'static str, Color32) {
    match light {
        0 => (icon::SUN, Color32::from_rgb(0xe8, 0xc4, 0x6a)),
        1 => (icon::SUN_HORIZON, Color32::from_rgb(0xe8, 0x94, 0x5a)),
        _ => (icon::MOON, Color32::from_rgb(0x8c, 0x9c, 0xe0)),
    }
}

/// The sign of a light before its name.
const SIGN: f32 = 18.0;

fn lights(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, chosen: &mut usize) {
    widgets::boxed(ui.painter(), rect, k.radius(), k.t.input, k.t.border);
    let wide = (rect.width() - 2.0) / LIGHTS.len() as f32;
    let longest = LIGHTS.map(|name| widgets::text_width(ui, name, k.font()));
    let named = longest.into_iter().fold(0.0, f32::max) + SIGN + 4.0 <= wide;
    for (i, name) in LIGHTS.iter().enumerate() {
        let corner = Pos2::new((rect.left() + 1.0 + i as f32 * wide).round(), rect.top() + 1.0);
        let cell = Rect::from_min_size(corner, Vec2::new(wide.round(), rect.height() - 2.0));
        let resp = ui.interact(cell, id.with(i), Sense::click());
        if resp.clicked() {
            *chosen = i;
        }
        let on = *chosen == i;
        if on {
            let radius = (k.radius() - 1.0).max(0.0);
            ui.painter().rect_filled(cell.shrink(1.0), radius, k.t.control);
        }
        let (sign, color) = light_sign(i);
        let (sign_color, color) = match (on, resp.hovered()) {
            (true, _) => (color, k.t.text_bright),
            (_, true) => (k.t.text, k.t.text),
            _ => (k.t.text_dim, k.t.text_dim),
        };
        let p = ui.painter();
        if !named {
            glyph(p, k, cell.center(), sign, 14.0, sign_color);
            resp.on_hover_text(*name);
            continue;
        }
        let text = p.layout_no_wrap((*name).to_owned(), k.font(), color);
        let left = cell.center().x - (SIGN + text.size().x) / 2.0;
        glyph(p, k, Pos2::new(left + 7.0, cell.center().y), sign, 14.0, sign_color);
        p.galley(
            Pos2::new(left + SIGN, cell.center().y - text.size().y / 2.0),
            text,
            color,
        );
    }
}

/// From this width on a number has a slider.
const SLIDER: f32 = 130.0;
/// Up to here a slider can be set to what is wanted.
const FAR: f32 = 400.0;
const MIXED: &str = "Mixed";

/// `mixed` is for several values that are not the same, of which `shown` is
/// the first. Returns whether one was picked for all of them.
#[allow(clippy::too_many_arguments)]
fn editor(
    ui: &mut Ui,
    k: &Look,
    st: &State,
    rect: Rect,
    id: egui::Id,
    kind: Kind,
    shown: &mut Shown,
    mixed: bool,
) -> bool {
    // Where the field has the value in words.
    let mut words = Some(rect);
    match (shown, kind) {
        (Shown::Number(n), Kind::Number(low, high, places)) => {
            let speed = ((high - low) / 300.0).max(FINE);
            if rect.width() >= SLIDER && high <= FAR {
                widgets::slider(ui, k, rect, id, n, (low, high), speed, places);
                words = Some(widgets::slider_box(rect));
            } else {
                widgets::number_to(ui, k, rect, id, n, Marker::None, true, speed, places);
                *n = n.clamp(low, high);
            }
            if ui.data(|d| d.get_temp::<String>(id.with("typing")).is_some()) {
                words = None;
            }
        }
        (Shown::Colour(color), Kind::Colour(own)) => {
            let mut field = rect;
            if let Some(start) = own {
                let button = rect.with_min_x(rect.right() - rect.height());
                field.max.x = button.left() - 3.0;
                let resp = ui
                    .interact(button, id.with("own"), Sense::click())
                    .on_hover_text(MAPS_OWN);
                widgets::icon_cell(ui, k, button, &resp, icon::MAP_TRIFOLD, color.is_none());
                let named = color
                    .is_none()
                    .then(|| ui.interact(field, id.with("name"), Sense::click()));
                if resp.clicked() || named.is_some_and(|r| r.clicked()) {
                    *color = if color.is_none() { Some(start) } else { None };
                }
            }
            match color {
                Some(color) => widgets::color_field(ui, k, field, id, color),
                None => widgets::value_box(ui, k, field, MAPS_OWN),
            }
            words = Some(field);
        }
        (Shown::Switch(on), _) => {
            widgets::checkbox(ui, k, rect, id, on, if mixed { MIXED } else { "" });
            words = None;
        }
        (Shown::Choice(chosen), _) if kind.is_map_light() => {
            let mut picked = if mixed { usize::MAX } else { *chosen };
            lights(ui, k, rect, id, &mut picked);
            return pick(chosen, picked, mixed);
        }
        (Shown::Choice(chosen), Kind::Choice(names)) => {
            let mut picked = if mixed { usize::MAX } else { *chosen };
            widgets::combo_or(ui, k, rect, id, &mut picked, names, MIXED);
            return pick(chosen, picked, mixed);
        }
        (Shown::SoundFile(file), _) => background(ui, k, st, rect, id.with(BACKGROUND), file),
        _ => {}
    }
    if let Some(field) = words.filter(|_| mixed) {
        // A dim field would let the value under it through.
        let opacity = ui.opacity();
        ui.set_opacity(1.0);
        ui.painter().rect_filled(field, k.radius(), k.t.header);
        ui.set_opacity(opacity);
        widgets::value_box(ui, k, field, MIXED);
    }
    false
}

fn pick(chosen: &mut usize, picked: usize, mixed: bool) -> bool {
    if picked == usize::MAX {
        return false;
    }
    *chosen = picked;
    mixed
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::daytimes;
    use crate::scene::{Effect, Scene};

    #[test]
    fn a_choice_a_file_gets_wrong_shows_all_the_same() {
        let text = |row, kind, value: Value| words(kind, &read(kind, row, &value, [0.0; 2]));
        for (filter, shows) in [
            (-1, MAPS_OWN),
            (0, FILTERS[0]),
            (16, FILTERS[16]),
            (17, MAPS_OWN),
            (i64::MAX, MAPS_OWN),
        ] {
            assert_eq!(text("Filter", Kind::Choice(&FILTER), filter.into()), shows, "{filter}");
        }
        for (decay, shows) in [(-2.0, DECAY[0]), (2.0, DECAY[DECAY.len() - 1]), (f64::NAN, DECAY[0])] {
            assert_eq!(
                text("Filter decay", Kind::Choice(&DECAY), decay.into()),
                shows,
                "{decay}"
            );
        }
    }

    /// Every row a mark can stand in has a value the window reads, and
    /// writes back as it was.
    #[test]
    fn every_value_can_be_shown_and_written() {
        let mut scene = Scene::new();
        scene.add("Map", Content::map(Default::default(), MapTime::Evening), None);
        for effect in Effect::all() {
            scene.add(effect.label(), Content::Effect { effect }, None);
        }
        let mist = Effect::Fog {
            color: None,
            height: 1.0,
            start_distance: 0.0,
            visibility: Some(20.0),
            mist: Some(MIST),
        };
        scene.add("Mist", Content::Effect { effect: mist }, None);
        let doc = crate::scene::Document::new(scene);
        let sun = [120.0, 30.0];
        let mut read_ones = 0;
        for object in doc.scene().objects() {
            for row in daytimes::rows_for(object) {
                let value = doc.value_at("Dusk", object.id, row).unwrap().here;
                let kind = kind(object, row);
                let shown = read(kind, row, &value, sun);
                let fits = matches!(
                    (kind, &shown),
                    (Kind::Number(..), Shown::Number(_))
                        | (Kind::Colour(_), Shown::Colour(_))
                        | (Kind::Switch, Shown::Switch(_))
                        | (Kind::Choice(_), Shown::Choice(_))
                );
                assert!(fits, "{row} of {}", object.name);
                if kind == Kind::Colour(None) {
                    assert_ne!(shown, Shown::Colour(None), "{row} of {}", object.name);
                }
                let written = write(kind, row, &value, &shown, sun);
                assert_eq!(read(kind, row, &written, sun), shown, "{row} of {}", object.name);
                read_ones += 1;
            }
        }
        assert!(read_ones > 30, "{read_ones}");
    }
}
