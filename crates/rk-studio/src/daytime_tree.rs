// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The times of day, the weathers and the events as a tree, each with what
//! it changes.

use egui::{Color32, Pos2, Rect, Response, ScrollArea, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

use crate::day_bar::clock_text;
use crate::daytime_boxes::{brief, look};
use crate::daytime_menu::{self, group, tint, Open};
use crate::daytime_slots::{project_parts, Part, Set, Slot};
use crate::daytimes::{same, Category, Time};
use crate::state::{Look, State};
use crate::widgets::{self, elided_text, glyph};

const ROW: f32 = 24.0;
const CARET: f32 = 13.0;
const DOT: f32 = 29.0;
const WORDS: f32 = 41.0;
/// Beside the right edge.
const END: f32 = 10.0;

/// What is chosen in the tree.
pub struct Chosen<'a> {
    pub category: Category,
    /// The first is the one whose values are listed.
    pub names: &'a [String],
    /// The time that a weather or an event is chosen for; None for all day.
    pub at: Option<&'a str>,
    pub part: Option<Part>,
    /// Whether it is in the project's settings, which are for all scenes.
    pub settings: bool,
}

impl Chosen<'_> {
    /// Whether names are typed and actions open here, not in a menu or on
    /// the settings page over the panel.
    fn free(&self, st: &State) -> bool {
        self.settings || daytime_menu::is_free(st)
    }

    fn place(&self, st: &State) -> Set {
        match self.settings {
            true => Set::Everywhere,
            false => st.doc.times.place(),
        }
    }
}

/// What was clicked.
pub struct Click {
    pub category: Category,
    pub name: String,
    pub at: Option<String>,
    pub part: Option<Part>,
    /// Whether it goes to what is chosen already.
    pub add: bool,
}

pub fn show(ui: &mut Ui, k: &Look, st: &mut State, area: Rect, known: &[Time], chosen: &Chosen) -> Option<Click> {
    ui.painter().rect_filled(area, 0.0, k.t.header);
    let mut child = ui.new_child(UiBuilder::new().id_salt("daytime tree").max_rect(area));
    child.set_clip_rect(area.intersect(ui.clip_rect()));
    child.spacing_mut().item_spacing = Vec2::ZERO;
    let parts = match chosen.settings {
        true => project_parts(),
        false => st.doc.parts(),
    };
    let mut clicked = None;
    ScrollArea::vertical().auto_shrink(false).show(&mut child, |ui| {
        ui.add_space(3.0);
        for category in Category::ALL {
            let times = daytime_menu::of(known, category);
            if !heading(ui, k, st, category) {
                continue;
            }
            for time in &times {
                let click = entry(ui, k, st, time, known, &parts, chosen);
                clicked = clicked.take().or(click);
            }
            let new = matches!(&st.daytime_menu.open, Open::Name(None, of, _) if *of == category);
            if new && chosen.free(st) {
                naming(ui, k, st, k.t.text_dim);
            }
            ui.add_space(3.0);
        }
        if chosen.free(st) {
            daytime_menu::over(ui, k, st, known);
        }
    });
    clicked
}

fn line(ui: &mut Ui, sense: Sense) -> (Rect, Response) {
    ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), sense)
}

fn lit(ui: &Ui, k: &Look, rect: Rect, resp: &Response, on: bool) {
    let hover = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
    let chosen = ui.ctx().animate_bool_with_time(resp.id.with("chosen"), on, 0.12);
    let p = ui.painter();
    p.rect_filled(rect, 0.0, k.t.row_hover.gamma_multiply(hover));
    p.rect_filled(rect, 0.0, k.t.select_soft.gamma_multiply(chosen));
}

/// The line of a category. Returns whether what it has is shown.
fn heading(ui: &mut Ui, k: &Look, st: &mut State, category: Category) -> bool {
    let group = group(category);
    let (rect, resp) = line(ui, Sense::click());
    let open = resp.id.with("shut");
    let mut shut = ui.data(|d| d.get_temp::<bool>(open)).unwrap_or(false);
    let plus = Rect::from_center_size(Pos2::new(rect.right() - END - 6.0, rect.center().y), Vec2::splat(20.0));
    let add = ui.interact(plus, resp.id.with("add"), Sense::click());
    if resp.clicked() {
        shut = !shut;
    }
    if add.clicked() {
        shut = false;
        daytime_menu::name_new(st, category);
    }
    ui.data_mut(|d| d.insert_temp(open, shut));
    lit(ui, k, rect, &resp, false);
    let y = rect.center().y;
    let title = match category {
        Category::Time => "Times of day",
        Category::Weather => "Weather",
        Category::Event => "Events",
    };
    let p = ui.painter();
    glyph(
        p,
        k,
        Pos2::new(rect.left() + CARET + 2.0, y),
        group.sign,
        14.0,
        group.color,
    );
    let color = if resp.hovered() { k.t.text } else { k.t.text_dim };
    let words = Pos2::new(rect.left() + DOT, y);
    widgets::label(p, k, words, title, color);
    widgets::icon_cell(ui, k, plus, &add, icon::PLUS, false);
    add.on_hover_text(group.new);
    !shut
}

/// A time with what it changes, if it is open.
fn entry(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    time: &Time,
    known: &[Time],
    parts: &[Part],
    chosen: &Chosen,
) -> Option<Click> {
    let named = matches!(&st.daytime_menu.open, Open::Name(Some(own), ..) if *own == time.name);
    if named && chosen.free(st) {
        naming(ui, k, st, tint(st, time));
        return None;
    }
    let mine = chosen.category == time.category;
    let place = chosen.names.iter().position(|n| mine && same(n, &time.name));
    let (rect, resp) = line(ui, Sense::click());
    let toggled = resp.id.with("toggled");
    let mut open = ui
        .data(|d| d.get_temp::<bool>(toggled))
        .unwrap_or(place == Some(0) && chosen.names.len() == 1);
    if !open && place.is_none() && !ui.is_rect_visible(rect) {
        return None;
    }
    let changed = st.doc.changed_parts(&time.name, parts, chosen.place(st));
    let layered = time.category != Category::Time;
    let at = chosen.at.filter(|_| place == Some(0));
    let mut times = match layered {
        true => st.doc.times_with_values(&time.name, known, chosen.place(st)),
        false => Vec::new(),
    };
    if let Some(at) = at.filter(|at| !times.iter().any(|t| same(&t.name, at))) {
        times = known
            .iter()
            .filter(|t| times.contains(t) || same(&t.name, at))
            .collect();
    }
    let click = |at: Option<&Time>, part: Option<Part>, add: bool| Click {
        category: time.category,
        name: time.name.clone(),
        at: at.map(|t| t.name.clone()),
        part,
        add,
    };

    let any = !changed.is_empty() || !times.is_empty();
    let y = rect.center().y;
    let caret = Rect::from_center_size(Pos2::new(rect.left() + CARET, y), Vec2::new(22.0, ROW));
    let caret_resp = ui.interact(caret, resp.id.with("caret"), Sense::click());
    let mut clicked = None;
    if any && caret_resp.clicked() {
        open = !open;
        ui.data_mut(|d| d.insert_temp(toggled, open));
    } else if resp.clicked() {
        let add = ui.input(|i| i.modifiers.command);
        if !add {
            ui.data_mut(|d| d.remove::<bool>(toggled));
        }
        clicked = Some(click(None, None, add));
    }
    if resp.double_clicked() {
        st.daytime_menu.open = Open::Name(Some(time.name.clone()), time.category, time.name.clone());
    } else if let Some(at) = resp.interact_pointer_pos().filter(|_| resp.secondary_clicked()) {
        st.daytime_menu.open = Open::Actions(time.name.clone(), at);
    }

    let on = place.is_some() && at.is_none() && chosen.part.is_none();
    lit(ui, k, rect, &resp, on || place.is_some_and(|p| p > 0));
    if place == Some(0) {
        widgets::follow(ui, ui.id().with("chosen"), &time.name, rect);
    }
    let shows = st.doc.times.picked(time.category) == Some(&time.name);
    let mut right = rect.right() - END;
    if layered && shows && !chosen.settings {
        let eye = Rect::from_center_size(Pos2::new(right - 6.0, y), Vec2::splat(20.0));
        let resp = ui.interact(eye, resp.id.with("eye"), Sense::click());
        widgets::icon_cell(ui, k, eye, &resp, icon::EYE, false);
        if resp.clicked() {
            st.doc.times.pick(time.category, None);
        }
        resp.on_hover_text("Hide");
        right = eye.left() - 4.0;
    }
    let p = ui.painter();
    if any {
        let sign = if open { icon::CARET_DOWN } else { icon::CARET_RIGHT };
        let color = if caret_resp.hovered() {
            k.t.text_bright
        } else {
            k.t.text_dim
        };
        glyph(p, k, caret.center(), sign, 10.0, color);
    }
    p.circle_filled(Pos2::new(rect.left() + DOT, y), 4.0, tint(st, time));
    if !open && !chosen.settings {
        for part in changed.iter().rev().take(MOST_SIGNS) {
            glyph(
                p,
                k,
                Pos2::new(right - 6.0, y),
                look(st, *part).sign,
                12.0,
                k.t.text_dim,
            );
            right -= 17.0;
        }
    }
    let color = if place.is_some() || (shows && !chosen.settings) {
        k.t.text_bright
    } else {
        k.t.text
    };
    let start = time.start.map(clock_text).unwrap_or_default();
    let hour = p.layout_no_wrap(start, k.font(), k.t.text_dim);
    let words = Pos2::new(rect.left() + WORDS, y);
    let room = right - words.x - hour.size().x - 12.0;
    let end = elided_text(p, words, &time.name, k.font(), color, room).right();
    let left = match chosen.settings {
        true => right - hour.size().x,
        false => end + 8.0,
    };
    p.galley(Pos2::new(left, y - hour.size().y / 2.0), hour, k.t.text_dim);
    if !open {
        return clicked;
    }

    let slot = Slot {
        category: time.category,
        name: &time.name,
        at: None,
    };
    for part in changed {
        let on = place == Some(0) && at.is_none() && chosen.part == Some(part);
        if part_row(ui, k, st, slot, (part, chosen.place(st)), on) {
            clicked = Some(click(None, Some(part), false));
        }
    }
    for of in times {
        let on = at.is_some_and(|at| same(at, &of.name));
        let (rect, resp) = line(ui, Sense::click());
        lit(ui, k, rect, &resp, on);
        if on {
            widgets::follow(ui, ui.id().with("chosen at"), &of.name, rect);
        }
        let y = rect.center().y;
        let p = ui.painter();
        p.circle_filled(Pos2::new(rect.left() + WORDS + 7.0, y), 4.0, tint(st, of));
        let color = if on { k.t.text_bright } else { k.t.text };
        let words = Pos2::new(rect.left() + WORDS + 20.0, y);
        let room = rect.right() - END - words.x;
        elided_text(p, words, &format!("at {}", of.name), k.font(), color, room);
        if resp.clicked() {
            clicked = Some(click(Some(of), None, false));
        }
    }
    clicked
}

const MOST_SIGNS: usize = 5;

/// A line of what a time changes, with its most telling value.
fn part_row(ui: &mut Ui, k: &Look, st: &State, slot: Slot, (part, place): (Part, Set), on: bool) -> bool {
    let (rect, resp) = line(ui, Sense::click());
    lit(ui, k, rect, &resp, on);
    let look = look(st, part);
    let y = rect.center().y;
    let p = ui.painter();
    glyph(
        p,
        k,
        Pos2::new(rect.left() + WORDS + 7.0, y),
        look.sign,
        14.0,
        look.color,
    );
    let value = brief(st, slot, part, place);
    let right = rect.right() - END;
    let end = match value.colour {
        Some(color) => {
            let swatch = Rect::from_center_size(Pos2::new(right - 7.0, y), Vec2::splat(14.0));
            p.rect_filled(swatch, 2.0, color);
            swatch.left()
        }
        None => {
            let room = rect.width() * 0.35;
            let words = crate::properties::elided(ui, &value.words, k.font(), room);
            let at = egui::Align2::RIGHT_CENTER;
            p.text(Pos2::new(right, y), at, words, k.font(), k.t.text_dim).left()
        }
    };
    let color = if on || resp.hovered() {
        k.t.text_bright
    } else {
        k.t.text
    };
    let words = Pos2::new(rect.left() + WORDS + 20.0, y);
    elided_text(p, words, &look.name, k.font(), color, end - words.x - 6.0);
    resp.clicked()
}

fn naming(ui: &mut Ui, k: &Look, st: &mut State, color: Color32) {
    let (rect, _) = line(ui, Sense::hover());
    let inner = rect.with_min_x(rect.left() + WORDS - daytime_menu::WORDS - 5.0);
    let mut inner = ui.new_child(UiBuilder::new().id_salt("name").max_rect(inner));
    daytime_menu::name_row(&mut inner, k, st, color);
}
