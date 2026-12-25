// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The row over the viewport: the open scene, the time of day it shows
//! and the selected object as a path from the left, and what can be done
//! with the object at the right end. What finds no room there goes in a
//! menu.

use egui::{Color32, Pos2, Rect, Response, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

use crate::daytime_menu;
use crate::hint::{self, Hint, Link};
use crate::kinds::Kind;
use crate::properties::elided;
use crate::scene::{Content, LightKind, MapTime, Object};
use crate::state::{Command, Look, State};
use crate::widgets::{self, glyph, label};

/// Below this width the names give way to the icons.
const NARROW: f32 = 600.0;
const SIDE: f32 = 8.0;
/// Between two actions.
const GAP: f32 = 2.0;
const SIGN: f32 = 14.0;
/// The most room a name of the path takes.
const NAME: f32 = 220.0;
const CARET: f32 = 10.0;

/// The colour of a light in the bar, for its menu to know its picker.
const LIGHT_COLOUR: &str = "light colour";

pub fn show(ui: &mut Ui, k: &Look, st: &mut State, bar: Rect) {
    let inner = bar.shrink2(Vec2::new(SIDE, 0.0));
    let narrow = bar.width() < NARROW;
    let mut row = ui.new_child(
        UiBuilder::new()
            .max_rect(inner)
            .layout(egui::Layout::left_to_right(egui::Align::Center)),
    );
    row.set_clip_rect(row.clip_rect().intersect(inner));
    row.spacing_mut().item_spacing.x = 0.0;
    if !st.project.is_none() {
        let name = st.project.open_scene_name(&st.doc.scene().name).to_owned();
        let step = Step {
            sign: (Kind::Scene.glyph(), k.t.text),
            name: if narrow { "" } else { &name },
            side: "",
            dot: st.dirty(),
            caret: true,
        };
        let resp = step.show(&mut row, k);
        hint::on(&resp, k, || about_scene(st));
        egui::Popup::menu(&resp).show(|ui| crate::chrome::scene_menu(ui, k, st));
        daytime_menu::buttons(&mut row, k, st, narrow);
    }
    let Some(object) = st.doc.selection_shown() else {
        return;
    };
    between(&mut row, k);
    let color = st.library.color_of(&object.content);
    let (rect, _) = row.allocate_exact_size(Vec2::new(SIGN + 7.0, k.field()), Sense::hover());
    glyph(
        row.painter(),
        k,
        Pos2::new(rect.left() + SIGN / 2.0, rect.center().y),
        object.content.glyph(),
        SIGN,
        color,
    );
    let name = elided(&row, &object.name, k.bold(k.d.text), NAME);
    text(&mut row, &name, k.bold(k.d.text), k.t.text_bright);
    let kind = object.content.label();
    if !narrow && kind != object.name {
        row.add_space(6.0);
        text(&mut row, kind, k.font(), k.t.text_dim);
    }
    let from = row.min_rect().right() + 16.0;
    let mut acts = ui.new_child(UiBuilder::new().max_rect(inner.with_min_x(from.min(inner.right()))));
    acts.set_clip_rect(acts.clip_rect().intersect(acts.max_rect()));
    actions(&mut acts, k, st, &object);
}

fn about_scene(st: &State) -> Hint {
    let hint = Hint::new(
        Kind::Scene.glyph(),
        "Scene",
        "The open scene. The menu opens another scene of the project or makes a new one. A dot after the name means there are changes to save.",
    );
    match st.project.file.scene.as_str() {
        "" => hint,
        file => hint.link("File", file, Link::File(file.into())),
    }
}

fn text(ui: &mut Ui, text: &str, font: egui::FontId, color: Color32) {
    let galley = ui.painter().layout_no_wrap(text.to_owned(), font, color);
    let (rect, _) = ui.allocate_exact_size(galley.size().ceil(), Sense::hover());
    ui.painter().galley(rect.min, galley, color);
}

/// The arrow from one step of the path to the next.
pub fn between(ui: &mut Ui, k: &Look) {
    let (rect, _) = ui.allocate_exact_size(Vec2::new(19.0, k.field()), Sense::hover());
    glyph(ui.painter(), k, rect.center(), icon::CARET_RIGHT, 11.0, k.t.text_dim);
}

/// A step of the path that opens a menu.
pub struct Step<'a> {
    pub sign: (&'a str, Color32),
    pub name: &'a str,
    /// Dimmed after the name.
    pub side: &'a str,
    /// The orange of unsaved changes.
    pub dot: bool,
    /// The arrow of a menu; without it only the sign may stand there.
    pub caret: bool,
}

impl Step<'_> {
    pub fn show(&self, ui: &mut Ui, k: &Look) -> Response {
        let p = ui.painter().clone();
        let name = elided(ui, self.name, k.font(), NAME);
        let [name, side] = [&name, self.side]
            .map(|s| (!s.is_empty()).then(|| p.layout_no_wrap(s.to_owned(), k.font(), Color32::PLACEHOLDER)));
        let wide = |g: &Option<std::sync::Arc<egui::Galley>>| g.as_ref().map_or(0.0, |g| g.size().x.ceil() + 6.0);
        let dot = if self.dot { 12.0 } else { 0.0 };
        let words = wide(&name) + wide(&side) + dot + if self.caret { CARET } else { -6.0 };
        let w = 5.0 + SIGN + 5.0 + if words > 0.0 { 7.0 + words } else { 0.0 };
        let (rect, resp) = ui.allocate_exact_size(Vec2::new(w, k.field()), Sense::click());
        hovered(ui, k, rect, &resp);
        let y = rect.center().y;
        let mut x = rect.left() + 5.0;
        glyph(&p, k, Pos2::new(x + SIGN / 2.0, y), self.sign.0, SIGN, self.sign.1);
        x += SIGN + 7.0;
        for (galley, color) in [(name, k.t.text_bright), (side, k.t.text_dim)] {
            let w = wide(&galley);
            if let Some(galley) = galley {
                p.galley(Pos2::new(x, y - galley.size().y / 2.0), galley, color);
            }
            x += w;
        }
        if self.dot {
            p.circle_filled(Pos2::new(x + 3.0, y + 0.5), 3.0, k.t.accent);
        }
        x += dot;
        if !self.caret {
            return resp;
        }
        glyph(
            &p,
            k,
            Pos2::new(x + CARET / 2.0, y + 1.0),
            widgets::caret_of(&resp),
            CARET,
            k.t.text_dim,
        );
        resp
    }
}

/// The background of what is pressed, only under the pointer or with its
/// menu open.
fn hovered(ui: &Ui, k: &Look, rect: Rect, resp: &Response) {
    let open = egui::Popup::is_id_open(ui.ctx(), egui::Popup::default_response_id(resp));
    let on = ui
        .ctx()
        .animate_bool_with_time(resp.id.with("lit"), resp.hovered() || open, 0.12);
    ui.painter()
        .rect_filled(rect, k.radius(), k.t.control.gamma_multiply(on));
}

/// What can be done with an object from the bar.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Act {
    Map,
    MapLight,
    Walls,
    LightType,
    LightColour,
    Shadows,
    AttachedTo,
    Add,
    HideAll,
}

/// What an action is set to.
#[derive(Clone, Debug, PartialEq)]
enum Set {
    Nothing,
    To(String),
    Colour([f32; 3]),
}

impl Act {
    fn of(object: &Object) -> &'static [Act] {
        match object.content {
            Content::Map { .. } => &[Act::Map, Act::MapLight, Act::Walls],
            Content::Light { .. } => &[Act::LightType, Act::LightColour, Act::Shadows],
            Content::Item => &[Act::AttachedTo],
            Content::Folder => &[Act::Add, Act::HideAll],
            _ => &[],
        }
    }

    fn name(self) -> &'static str {
        match self {
            Act::Map => "Map",
            Act::MapLight => "Light",
            Act::Walls => "Walls",
            Act::LightType => "Type",
            Act::LightColour => "Colour",
            Act::Shadows => "Shadows",
            Act::AttachedTo => "Attached to",
            Act::Add => "Add",
            Act::HideAll => "Hide all",
        }
    }

    fn sign(self) -> &'static str {
        match self {
            Act::Map => Kind::Map.glyph(),
            Act::MapLight => icon::SUN,
            Act::Walls => icon::WALL,
            Act::LightType => icon::LIGHTBULB,
            Act::LightColour => icon::PALETTE,
            Act::Shadows => icon::CIRCLE_HALF,
            Act::AttachedTo => icon::LINK,
            Act::Add => icon::PLUS,
            Act::HideAll => icon::EYE_SLASH,
        }
    }

    fn about(self) -> Hint {
        let row = match self {
            Act::Map => Some("Map"),
            Act::MapLight => Some("Map light"),
            Act::Walls => Some("Hide walls"),
            _ => None,
        };
        if let Some(hint) = row.and_then(crate::map_menu::about) {
            return hint;
        }
        let text = match self {
            Act::LightType => {
                "What the light shines on and from where. A directional light comes from one side, as the sun does. \
                 A point light shines all around it, a spot light in a cone."
            }
            Act::LightColour => "The colour the light gives to what it shines on.",
            Act::Shadows => "Whether what stands in this light casts a shadow.",
            Act::AttachedTo => {
                "The character or object this one moves with. A character can hold it at one of the bones."
            }
            Act::Add => "Adds something to this folder.",
            _ => "Hides everything in this folder. While all of it is hidden, a click shows it again.",
        };
        Hint::new(self.sign(), self.name(), text)
    }

    /// Whether it opens a menu; else a click does it.
    fn opens(self) -> bool {
        self != Act::HideAll
    }

    fn set(self, st: &mut State, object: &Object) -> Set {
        let to = |s: &str| Set::To(s.to_owned());
        match (&object.content, self) {
            (Content::Map { map, .. }, Act::Map) => {
                let file = st.map_pictures.sidecar(&st.project.resolve(map));
                to(file.as_ref().map_or("None", |f| &f.name))
            }
            (Content::Map { time, .. }, Act::MapLight) => to(time.label()),
            (Content::Map { hide_walls, .. }, Act::Walls) => to(walls(*hide_walls)),
            (Content::Light { light, .. }, Act::LightType) => to(light.label()),
            (Content::Light { color, .. }, Act::LightColour) => Set::Colour(*color),
            (Content::Light { shadows, .. }, Act::Shadows) => to(shades(*shadows)),
            (_, Act::AttachedTo) => {
                let parent = object.parent.and_then(|id| st.doc.scene().get(id));
                to(parent.filter(|o| o.kind() != Kind::Folder).map_or("None", |o| &o.name))
            }
            _ => Set::Nothing,
        }
    }
}

fn walls(hidden: bool) -> &'static str {
    match hidden {
        true => "Hidden",
        false => "Shown",
    }
}

fn shades(on: bool) -> &'static str {
    match on {
        true => "On",
        false => "Off",
    }
}

/// Ready to be drawn: an action, what it is set to and its width.
struct Button {
    act: Act,
    set: Set,
    width: f32,
}

impl Button {
    fn new(ui: &Ui, k: &Look, act: Act, set: Set) -> Button {
        let wide = |s: &str| widgets::text_width(ui, s, k.font()).ceil() + 6.0;
        let value = match &set {
            Set::Nothing => 0.0,
            Set::To(value) => wide(value),
            Set::Colour(_) => 25.0,
        };
        let caret = if act.opens() { CARET } else { -6.0 };
        Button {
            width: SIDE + wide(act.name()) + value + caret + SIDE,
            act,
            set,
        }
    }

    fn show(&self, ui: &Ui, k: &Look, rect: Rect) -> Response {
        let resp = ui.interact(rect, ui.id().with(self.act.name()), Sense::click());
        hovered(ui, k, rect, &resp);
        let p = ui.painter();
        let y = rect.center().y;
        let name = if self.set == Set::Nothing {
            k.t.text
        } else {
            k.t.text_dim
        };
        let mut x = label(p, k, Pos2::new(rect.left() + SIDE, y), self.act.name(), name).ceil() + 6.0;
        match &self.set {
            Set::Nothing => {}
            Set::To(value) => x = label(p, k, Pos2::new(x, y), value, k.t.text_bright).ceil() + 6.0,
            Set::Colour(color) => {
                let swatch = Rect::from_center_size(Pos2::new(x + 9.0, y), Vec2::new(18.0, 12.0));
                let [r, g, b] = widgets::to_bytes(*color);
                p.rect_filled(swatch, 2.0, Color32::from_rgb(r, g, b));
                x += 25.0;
            }
        }
        if self.act.opens() {
            glyph(
                p,
                k,
                Pos2::new(x + CARET / 2.0, y + 1.0),
                widgets::caret_of(&resp),
                CARET,
                k.t.text_dim,
            );
        }
        resp
    }
}

/// How many of the actions of these widths fit beside each other, with
/// `more` left for the button of the others.
fn fitting(widths: &[f32], room: f32, more: f32) -> usize {
    let total = |n: usize| widths[..n].iter().sum::<f32>() + GAP * n.saturating_sub(1) as f32;
    if total(widths.len()) <= room {
        return widths.len();
    }
    (0..widths.len())
        .rev()
        .find(|n| *n == 0 || total(*n) + GAP + more <= room)
        .unwrap_or(0)
}

fn actions(ui: &mut Ui, k: &Look, st: &mut State, object: &Object) {
    let acts: Vec<Button> = Act::of(object)
        .iter()
        .map(|act| {
            let set = act.set(st, object);
            Button::new(ui, k, *act, set)
        })
        .collect();
    let room = ui.max_rect();
    let more = k.field();
    let widths: Vec<f32> = acts.iter().map(|b| b.width).collect();
    let fit = fitting(&widths, room.width(), more);
    let (shown, rest) = acts.split_at(fit);
    let mut right = room.right();
    let y = room.center().y;
    let mut place = |width: f32| {
        let rect = Rect::from_min_size(Pos2::new(right - width, y - more / 2.0), Vec2::new(width, more));
        right -= width + GAP;
        rect
    };
    if !rest.is_empty() && room.width() >= more {
        let rect = place(more);
        let resp = ui.interact(rect, ui.id().with("more actions"), Sense::click());
        hovered(ui, k, rect, &resp);
        glyph(ui.painter(), k, rect.center(), icon::DOTS_THREE, 16.0, k.t.text);
        hint::on(&resp, k, || {
            Hint::new(
                icon::DOTS_THREE,
                "More actions",
                "The actions of the selected object that do not fit in the bar.",
            )
        });
        egui::Popup::menu(&resp).show(|ui| {
            for Button { act, set, .. } in rest {
                if !act.opens() {
                    if widgets::menu_item(ui, k, act.sign(), act.name(), "", true) {
                        press(*act, st);
                    }
                    continue;
                }
                let value = match set {
                    Set::To(value) => value,
                    _ => "",
                };
                widgets::menu_sub_set(ui, k, act.sign(), act.name(), value, |ui| menu(*act, ui, k, st));
            }
        });
    }
    for button in shown.iter().rev() {
        let resp = button.show(ui, k, place(button.width));
        hint::on(&resp, k, || button.act.about());
        if !button.act.opens() {
            if resp.clicked() {
                press(button.act, st);
            }
            continue;
        }
        let mut popup = egui::Popup::menu(&resp);
        if button.act == Act::LightColour {
            popup = popup.close_behavior(widgets::picker_closing(ui.ctx(), LIGHT_COLOUR.into()));
        }
        popup.show(|ui| menu(button.act, ui, k, st));
    }
}

fn press(act: Act, st: &mut State) {
    if act == Act::HideAll {
        hide_folder(st);
    }
}

fn menu(act: Act, ui: &mut Ui, k: &Look, st: &mut State) {
    match act {
        Act::Map => maps(ui, k, st),
        Act::MapLight => map_light(ui, k, st),
        Act::Walls => choose(ui, k, st, [true, false], walls, |c| match c {
            Content::Map { hide_walls, .. } => Some(hide_walls),
            _ => None,
        }),
        Act::LightType => light_type(ui, k, st),
        Act::Shadows => shadows(ui, k, st),
        Act::LightColour => light_colour(ui, k, st),
        Act::AttachedTo => {
            let chosen = st
                .doc
                .selected
                .and_then(|id| crate::panels::attach_items(ui, k, st, id));
            if let Some((to, bone)) = chosen {
                st.run(Command::Attach(to, bone));
            }
        }
        // The same kinds the Outliner's own Add button offers.
        Act::Add => crate::panels::add_items(ui, k, st),
        Act::HideAll => {}
    }
}

/// A menu of the values one value of the selected object can have.
fn choose<T: Copy + PartialEq>(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    all: impl IntoIterator<Item = T>,
    name: impl Fn(T) -> &'static str,
    value: impl Fn(&mut Content) -> Option<&mut T>,
) {
    let Some(mut object) = st.doc.selection_shown() else {
        return;
    };
    let before = object.clone();
    let Some(now) = value(&mut object.content) else {
        return;
    };
    let was = *now;
    for one in all {
        if widgets::check_item(ui, k, one == was, name(one), "").clicked() {
            *now = one;
            ui.close();
        }
    }
    if *now != was {
        st.doc.edit_shown(&before, object, false);
    }
}

pub fn light_type(ui: &mut Ui, k: &Look, st: &mut State) {
    choose(ui, k, st, LightKind::ALL, LightKind::label, |c| match c {
        Content::Light { light, .. } => Some(light),
        _ => None,
    });
}

pub fn shadows(ui: &mut Ui, k: &Look, st: &mut State) {
    choose(ui, k, st, [true, false], shades, |c| match c {
        Content::Light { shadows, .. } => Some(shadows),
        _ => None,
    });
}

/// The project's maps, and the library for more.
fn maps(ui: &mut Ui, k: &Look, st: &mut State) {
    let Some(Content::Map { map, .. }) = st.doc.selection().map(|o| o.content.clone()) else {
        return;
    };
    for owned in crate::maps::in_project(&st.project.root) {
        let on = std::path::Path::new(&owned.file) == map.as_path();
        if widgets::check_item(ui, k, on, &owned.map.name, "").clicked() {
            ui.close();
            if !on {
                st.add_map(owned.file.into());
            }
        }
    }
    ui.separator();
    if widgets::menu_item(ui, k, icon::BOOKS, "Map library", "", true) {
        st.open_map_library();
    }
}

/// The lights the selected map was baked with.
fn map_light(ui: &mut Ui, k: &Look, st: &mut State) {
    let Some(Content::Map { map, .. }) = st.doc.selection().map(|o| &o.content) else {
        return;
    };
    let file = st.map_pictures.sidecar(&st.project.resolve(map));
    let has = file.map_or_else(Vec::new, |f| f.times.clone());
    let has = MapTime::ALL.into_iter().filter(|t| has.contains(t));
    choose(ui, k, st, has, MapTime::label, |c| match c {
        Content::Map { time, .. } => Some(time),
        _ => None,
    });
}

fn light_colour(ui: &mut Ui, k: &Look, st: &mut State) {
    let Some(mut object) = st.doc.selection_shown() else {
        return;
    };
    let before = object.clone();
    let Content::Light { color, .. } = &mut object.content else {
        return;
    };
    widgets::color_picker(ui, k, LIGHT_COLOUR.into(), color);
    if object != before {
        let held = ui.input(|i| i.pointer.any_down());
        st.doc.edit_shown(&before, object, held);
    }
}

/// Hides everything in the selected folder, or shows it all again once
/// none of it is left showing, as one step of the history.
fn hide_folder(st: &mut State) {
    let Some(folder) = st.doc.selected else { return };
    let inside = st.doc.scene().children(Some(folder));
    let showing = inside.iter().any(|id| st.doc.visible(*id));
    st.doc.switch(&inside, !showing);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn actions_without_room_go_in_the_menu() {
        let widths = [100.0, 80.0, 60.0];
        assert_eq!(fitting(&widths, 244.0, 22.0), 3);
        assert_eq!(fitting(&widths, 243.0, 22.0), 2);
        assert_eq!(fitting(&widths, 205.0, 22.0), 1);
        assert_eq!(fitting(&widths, 50.0, 22.0), 0);
        assert_eq!(fitting(&[], 0.0, 22.0), 0);
    }
}
