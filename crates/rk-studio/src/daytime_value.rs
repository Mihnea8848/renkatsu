// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! One value of the scene at a time of day: what it is, and its field.

use egui::{Color32, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use toml::Value;

use crate::daytime_page::ALL_DAY;
use crate::daytimes::{short, At, Set, Slot, NONE, SHOWN};
use crate::map_menu::own_sun;
use crate::properties::FINE;
use crate::scene::{Content, MapTime, Object, ObjectId, FILTERS};
use crate::state::{Look, State};
use crate::widgets::{self, glyph, Marker};

/// A row of Properties whose value times of day can change.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Row {
    pub object: ObjectId,
    pub name: &'static str,
    pub kind: Kind,
    /// Whether it is of a light, which is one scene's.
    pub light: bool,
    /// The map's own sun.
    sun: [f32; 2],
}

impl Row {
    pub fn new(st: &State, object: &Object, name: &'static str) -> Row {
        Row {
            object: object.id,
            name,
            kind: kind(object, name),
            light: matches!(object.content, Content::Light { .. }),
            sun: own_sun(st),
        }
    }

    /// Where an edit of it goes.
    pub fn place(&self, st: &State) -> Set {
        match self.light || st.doc.times.here {
            true => Set::Here,
            false => Set::Everywhere,
        }
    }

    /// What it shows for a place, and whether the time sets it there.
    pub fn at(&self, at: &At, place: Set) -> (Shown, bool) {
        let (value, set) = match place {
            Set::Everywhere => (&at.all, at.set[0]),
            Set::Here => (&at.here, at.set[1]),
        };
        (read(self.kind, self.name, value, self.sun), set)
    }

    /// Whether it is a number that is switched off, as without mist. The
    /// sun is never: it stands where the map has it.
    pub fn off(&self, at: &At, place: Set) -> bool {
        let value = if place == Set::Here { &at.here } else { &at.all };
        let number = matches!(self.kind, Kind::Number(..)) && !self.name.starts_with("Sun ");
        number && value.as_str() == Some(NONE)
    }

    /// Its field for one slot, with the button that takes the value out at
    /// the right of `rect`.
    pub fn field(&self, ui: &mut Ui, k: &Look, st: &mut State, slot: Slot, at: &At, rect: Rect) {
        let place = self.place(st);
        let (shown, set) = self.at(at, place);
        let id = ui
            .id()
            .with((self.object, self.name, slot.name, slot.at, place == Set::Here));
        let mut new = shown;
        let mut child = ui.new_child(egui::UiBuilder::new().max_rect(rect));
        if !set {
            // As it comes from the time in all scenes, or from the scene.
            child.set_opacity(0.6);
        }
        editor(&mut child, k, rect, id, self.kind, &mut new);
        if new != shown {
            let held = ui.input(|i| i.pointer.any_down());
            let old = if place == Set::Here { &at.here } else { &at.all };
            let new = write(self.kind, self.name, old, new, self.sun);
            st.doc.set_at(slot, self.object, self.name, place, Some(new), held);
        }
        let button = Pos2::new(rect.right() + TAKE_OUT / 2.0, rect.center().y);
        if set && widgets::take_out(ui, k, id.with("take out"), button) {
            st.doc.set_at(slot, self.object, self.name, place, None, false);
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
}

impl Kind {
    pub fn is_map_light(self) -> bool {
        matches!(self, Kind::Choice(names) if names == LIGHTS)
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Shown {
    Number(f32),
    Colour(Option<[f32; 3]>),
    Switch(bool),
    Choice(usize),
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
        Kind::Choice(names) => Shown::Choice(match row {
            "Map light" => {
                let light = value.clone().try_into::<MapTime>().unwrap_or_default();
                MapTime::ALL.iter().position(|t| *t == light).unwrap_or(0)
            }
            "Filter" => value.as_integer().map_or(0, |f| f as usize + 1),
            _ => (number(value).unwrap_or(0.0) * (names.len() - 1) as f32).round() as usize,
        }),
    }
}

/// What a value becomes when its field shows `shown`.
fn write(kind: Kind, row: &str, old: &Value, shown: Shown, sun: [f32; 2]) -> Value {
    let float = |n: f32| short(Value::from(f64::from(n)));
    match (shown, kind) {
        (Shown::Number(n), _) => match row {
            "Sun heading" => Value::from(vec![float(n), float(angles(old, sun)[1])]),
            "Sun elevation" => Value::from(vec![float(angles(old, sun)[0]), float(n)]),
            _ => float(n),
        },
        (Shown::Colour(Some(color)), _) => Value::from(color.map(float).to_vec()),
        (Shown::Switch(on), _) if row == SHOWN => Value::from(on),
        (Shown::Switch(true), _) => float(MIST),
        (Shown::Colour(None) | Shown::Switch(false), _) => Value::from(NONE),
        (Shown::Choice(chosen), Kind::Choice(names)) => match row {
            "Map light" => Value::try_from(MapTime::ALL[chosen]).unwrap_or_else(|_| old.clone()),
            "Filter" => chosen
                .checked_sub(1)
                .map_or(Value::from(NONE), |f| Value::from(f as i64)),
            _ => float(chosen as f32 / (names.len() - 1) as f32),
        },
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

/// A value in words, for where it has no field.
pub fn words(kind: Kind, shown: Shown) -> String {
    match (shown, kind) {
        (Shown::Number(n), Kind::Number(_, _, places)) => format!("{n:.places$}"),
        (Shown::Colour(Some(color)), _) => {
            let [r, g, b] = widgets::to_bytes(color);
            format!("{r:02X}{g:02X}{b:02X}")
        }
        (Shown::Colour(None), _) => MAPS_OWN.to_owned(),
        (Shown::Switch(on), _) => if on { "On" } else { "Off" }.to_owned(),
        (Shown::Choice(i), Kind::Choice(names)) => names[i].to_owned(),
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

fn lights(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, chosen: &mut usize) {
    widgets::boxed(ui.painter(), rect, k.radius(), k.t.input, k.t.border);
    let wide = (rect.width() - 2.0) / LIGHTS.len() as f32;
    for (i, name) in LIGHTS.iter().enumerate() {
        let corner = Pos2::new((rect.left() + 1.0 + i as f32 * wide).round(), rect.top() + 1.0);
        let cell = Rect::from_min_size(corner, Vec2::new(wide.round(), rect.height() - 2.0));
        let resp = ui.interact(cell, id.with(i), Sense::click()).on_hover_text(*name);
        if resp.clicked() {
            *chosen = i;
        }
        let on = *chosen == i;
        if on {
            let radius = (k.radius() - 1.0).max(0.0);
            ui.painter().rect_filled(cell.shrink(1.0), radius, k.t.control);
        }
        let (sign, color) = light_sign(i);
        let color = match (on, resp.hovered()) {
            (true, _) => color,
            (_, true) => k.t.text,
            _ => k.t.text_dim,
        };
        glyph(ui.painter(), k, cell.center(), sign, 14.0, color);
    }
}

fn editor(ui: &mut Ui, k: &Look, rect: Rect, id: egui::Id, kind: Kind, shown: &mut Shown) {
    match (shown, kind) {
        (Shown::Number(n), Kind::Number(low, high, places)) => {
            let speed = ((high - low) / 300.0).max(FINE);
            let before = *n;
            widgets::number_to(ui, k, rect, id, n, Marker::None, true, speed, places);
            if *n != before {
                *n = n.clamp(low, high);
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
        }
        (Shown::Switch(on), _) => widgets::checkbox(ui, k, rect, id, on, ""),
        (Shown::Choice(chosen), _) if kind.is_map_light() => lights(ui, k, rect, id, chosen),
        (Shown::Choice(chosen), Kind::Choice(names)) => widgets::combo(ui, k, rect, id, chosen, names),
        _ => {}
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::daytimes;
    use crate::scene::{Effect, Scene};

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
                    (kind, shown),
                    (Kind::Number(..), Shown::Number(_))
                        | (Kind::Colour(_), Shown::Colour(_))
                        | (Kind::Switch, Shown::Switch(_))
                        | (Kind::Choice(_), Shown::Choice(_))
                );
                assert!(fits, "{row} of {}", object.name);
                if kind == Kind::Colour(None) {
                    assert_ne!(shown, Shown::Colour(None), "{row} of {}", object.name);
                }
                let written = write(kind, row, &value, shown, sun);
                assert_eq!(read(kind, row, &written, sun), shown, "{row} of {}", object.name);
                read_ones += 1;
            }
        }
        assert!(read_ones > 30, "{read_ones}");
    }
}
