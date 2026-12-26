// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The time of day, the weather and the event in the row over the viewport,
//! each with its menu: what there is one under the other, and for the times
//! the hours of the story's clock over them.

use egui::text::{CCursor, CCursorRange};
use egui::{Align2, Color32, Pos2, Rect, Response, Sense, Stroke, StrokeKind, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::day_bar::{clock_text, DayBar};
use crate::daytime_edit::COLOURS;
use crate::daytime_page::Page;
use crate::daytimes::{self, Category, Time};
use crate::hint::{self, Hint, Link};
use crate::scene::MapTime;
use crate::state::{Look, State};
use crate::widgets::{self, elided_text, glyph, hair_h, label};

/// The sign of what the time of day decides, in all scenes.
pub const SIGN: &str = icon::SUN_HORIZON;
pub const COLOUR: Color32 = Color32::from_rgb(0xa8, 0x8c, 0xe0);
/// The sign of what a scene has of its own for a time.
pub const OWN: &str = icon::MAP_PIN_AREA;

/// How the studio shows a category.
pub struct Group {
    pub sign: &'static str,
    pub color: Color32,
    pub title: &'static str,
    /// The scene without any.
    pub none: &'static str,
    pub new: &'static str,
    width: f32,
    about: &'static str,
}

pub const fn group(category: Category) -> Group {
    match category {
        Category::Time => Group {
            sign: SIGN,
            color: COLOUR,
            title: "Time of day",
            none: "Default",
            new: "New time of day",
            width: 262.0,
            about: "The time the scene is shown at. Changes to the map, the lights and the effects are kept for this time. Everything else in the scene is the same at all times.",
        },
        Category::Weather => Group {
            sign: icon::CLOUD_RAIN,
            color: Color32::from_rgb(0x6a, 0xb0, 0xd8),
            title: "Weather",
            none: "None",
            new: "New weather",
            width: 184.0,
            about: "The weather the scene is shown in. It goes over the time of day and changes only what it sets. Changes to the map, the lights and the effects are kept for this weather after it is chosen here.",
        },
        Category::Event => Group {
            sign: icon::FILM_SLATE,
            color: Color32::from_rgb(0xd8, 0xb4, 0x5a),
            title: "Event",
            none: "None",
            new: "New event",
            width: 184.0,
            about: "Something that happens in the story, such as a blackout. It goes over the time of day and the weather and changes only what it sets.",
        },
    }
}

pub const ROW: f32 = 24.0;
/// Where the signs of a row stand, and its words.
pub const DOT: f32 = 13.0;
pub const WORDS: f32 = 26.0;

/// The three buttons, once the project has any time, weather or event.
pub fn buttons(ui: &mut Ui, k: &Look, st: &mut State, narrow: bool) {
    let all = st.daytimes.times(&st.doc);
    if all.is_empty() {
        return;
    }
    st.doc.times.settle(&all);
    crate::bar::between(ui, k);
    for category in Category::ALL {
        button(ui, k, st, category, &of(&all, category), narrow);
    }
}

pub fn of(all: &[Time], category: Category) -> Vec<Time> {
    all.iter().filter(|t| t.category == category).cloned().collect()
}

fn button(ui: &mut Ui, k: &Look, st: &mut State, category: Category, times: &[Time], narrow: bool) {
    let group = group(category);
    let chosen = st.doc.times.picked(category);
    let start = times
        .iter()
        .find(|t| Some(t.name.as_str()) == chosen)
        .and_then(|t| t.start);
    let unused = category != Category::Time && chosen.is_none();
    let step = crate::bar::Step {
        sign: (group.sign, if unused { k.t.text_dim } else { group.color }),
        name: if unused { "" } else { chosen.unwrap_or(group.none) },
        side: &start.filter(|_| !narrow).map_or_else(String::new, clock_text),
        dot: false,
        caret: !unused,
    };
    let resp = step.show(ui, k);
    hint::on(&resp, k, || about(st, category, times));
    popup(k, st, &resp, category, times);
}

/// The switch between the three, with their signs and if there is room for
/// them the names. Returns whether one was clicked.
pub fn categories(ui: &mut Ui, k: &Look, rect: Rect, chosen: &mut Category, names: bool) -> bool {
    widgets::boxed(ui.painter(), rect, k.radius(), k.t.input, k.t.border);
    let wide = rect.width() / Category::ALL.len() as f32;
    let mut clicked = false;
    for (i, category) in Category::ALL.into_iter().enumerate() {
        let left = (rect.left() + i as f32 * wide).round();
        let cell = Rect::from_min_size(Pos2::new(left, rect.top()), Vec2::new(wide.round(), rect.height()));
        let resp = ui.interact(cell, ui.id().with(("category", i)), Sense::click());
        if resp.clicked() {
            *chosen = category;
            clicked = true;
        }
        let on = *chosen == category;
        let group = group(category);
        let (sign, text) = match on {
            true => (group.color, k.t.text_bright),
            false if resp.hovered() => (k.t.text, k.t.text),
            false => (k.t.text_dim, k.t.text_dim),
        };
        let p = ui.painter();
        if on {
            let radius = (k.radius() - 1.0).max(0.0);
            p.rect_filled(cell.shrink(2.0), radius, k.t.control);
        }
        if !names {
            glyph(p, k, cell.center(), group.sign, 14.0, sign);
            resp.on_hover_text(group.title);
            continue;
        }
        let title = p.layout_no_wrap(group.title.to_owned(), k.font(), text);
        let left = cell.center().x - (title.size().x + 20.0) / 2.0;
        glyph(p, k, Pos2::new(left + 7.0, cell.center().y), group.sign, 14.0, sign);
        p.galley(
            Pos2::new(left + 20.0, cell.center().y - title.size().y / 2.0),
            title,
            text,
        );
    }
    clicked
}

/// The menu of a category under what was clicked.
pub fn popup(k: &Look, st: &mut State, resp: &Response, category: Category, times: &[Time]) {
    // A click beside what is open for one of the times shuts only that.
    let closing = match st.daytime_menu.open {
        Open::Nothing => egui::PopupCloseBehavior::CloseOnClickOutside,
        _ => egui::PopupCloseBehavior::IgnoreClicks,
    };
    let shown = egui::Popup::menu(resp)
        .close_behavior(closing)
        .frame(egui::Frame::menu(&resp.ctx.global_style()).inner_margin(egui::Margin::ZERO))
        .show(|ui| menu(ui, k, st, category, times))
        .is_some();
    if shown == (st.daytime_menu.shown == Some(resp.id)) || st.project_settings_open {
        return;
    }
    // This one was closed before the wait was over, or another one by this.
    let menu = std::mem::take(&mut st.daytime_menu);
    if let Some((category, name, _)) = menu.clicked {
        st.doc.times.pick(category, Some(name));
    }
    st.daytime_menu.shown = shown.then_some(resp.id);
}

fn about(st: &State, category: Category, times: &[Time]) -> Hint {
    let group = group(category);
    let chosen = st.doc.times.picked(category).unwrap_or(group.none);
    let hours = hours(times, chosen).map(|(from, to)| format!(", {} to {}", clock_text(from), clock_text(to)));
    let hint = Hint::new(group.sign, group.title, group.about)
        .tint(group.color)
        .fact("Now", format!("{chosen}{}", hours.unwrap_or_default()));
    match &st.daytimes.clock.place {
        Some((file, line)) if category == Category::Time => {
            let name = file.rsplit('/').next().unwrap_or(file);
            hint.link("Clock", name, Link::Script(file.to_string(), *line))
        }
        _ => hint,
    }
}

/// From when to when a time of the clock is; the last goes on until the
/// first of the next day.
pub fn hours(times: &[Time], name: &str) -> Option<(u32, u32)> {
    let starts: Vec<(&str, u32)> = times.iter().filter_map(|t| Some((t.name.as_str(), t.start?))).collect();
    let at = starts.iter().position(|(n, _)| *n == name)?;
    Some((starts[at].1, starts[(at + 1) % starts.len()].1))
}

/// How long the menu waits after a click on a time, in seconds: a second
/// one renames it, and to show a time can take long.
const STAYS: f64 = 0.3;

/// What is open over the list of the times.
#[derive(Default)]
pub struct Menu {
    pub open: Open,
    /// What the open menu is under.
    shown: Option<egui::Id>,
    /// The time that was clicked, and when.
    clicked: Option<(Category, String, f64)>,
}

#[derive(Default)]
pub enum Open {
    #[default]
    Nothing,
    /// What can be done with a time, at a place on the screen.
    Actions(String, Pos2),
    Colour(String, Pos2),
    /// The name being typed, for one that has a name or for a new one of the
    /// category.
    Name(Option<String>, Category, String),
}

fn menu(ui: &mut Ui, k: &Look, st: &mut State, category: Category, times: &[Time]) {
    let group = group(category);
    ui.set_width(group.width);
    ui.spacing_mut().item_spacing.y = 0.0;
    let clicked = st.daytime_menu.clicked.as_ref().map(|c| c.1.clone());
    let chosen = clicked.or_else(|| st.doc.times.picked(category).map(str::to_owned));
    let now = ui.input(|i| i.time);
    let mut next = None;
    if category == Category::Time {
        next = day(ui, k, st, times, chosen.as_deref()).map(Some);
    }
    ui.add_space(5.0);
    let room = ui.ctx().content_rect().bottom() - ui.cursor().top() - BELOW - 8.0;
    let height = room.max(FEWEST * ROW);
    next = list(ui, k, st, times, chosen.as_deref(), Some(group.none), height).or(next);
    ui.add_space(4.0);
    let line = ui.max_rect().shrink2(Vec2::new(5.0, 0.0));
    hair_h(ui.painter(), line.left(), line.right(), ui.cursor().top(), k.t.divider);
    ui.add_space(5.0);
    foot(ui, k, st, category, chosen);
    ui.add_space(5.0);
    if st.project_settings_open {
        ui.close();
    }
    match next {
        Some(Some(name)) => st.daytime_menu.clicked = Some((category, name, now)),
        Some(None) => {
            st.daytime_menu.clicked = None;
            st.doc.times.pick(category, None);
            ui.close();
        }
        None => {}
    }
    if !matches!(st.daytime_menu.open, Open::Nothing) {
        st.daytime_menu.clicked = None;
    }
    let left = st.daytime_menu.clicked.as_ref().map(|c| STAYS - (now - c.2));
    match left {
        Some(left) if left > 0.0 => ui.ctx().request_repaint_after_secs(left as f32),
        Some(_) => {
            let clicked = st.daytime_menu.clicked.take();
            st.doc.times.pick(category, clicked.map(|c| c.1));
            ui.close();
        }
        None => {}
    }
}

/// The last line of a menu: one more of the category, and at the right the
/// panel with all values and the settings.
fn foot(ui: &mut Ui, k: &Look, st: &mut State, category: Category, chosen: Option<String>) {
    let line = ui.max_rect();
    let y = ui.cursor().top() + ROW / 2.0;
    let cell = |x: f32| Rect::from_center_size(Pos2::new(line.right() - x, y), Vec2::splat(22.0));
    let (values, settings) = (cell(42.0), cell(18.0));
    ui.scope(|ui| {
        ui.set_max_width(values.left() - line.left());
        new(ui, k, st, category);
    });
    let button = |rect, sign, text| {
        let resp = ui.interact(rect, ui.id().with(text), Sense::click());
        widgets::icon_cell(ui, k, rect, &resp, sign, false);
        resp.on_hover_text(text).clicked()
    };
    let values = button(values, SIGN, "Values over the day");
    if button(settings, icon::SLIDERS_HORIZONTAL, "Settings") {
        open_page(st, category, chosen);
    } else if values {
        crate::daytime_tab::open(st, category, None);
        ui.close();
    }
}

/// The line that makes one more of a category.
pub fn new(ui: &mut Ui, k: &Look, st: &mut State, category: Category) {
    if !action(ui, k, icon::PLUS, group(category).new) {
        return;
    }
    name_new(st, category);
}

/// Whether a name, a colour or the actions of a time are not already open
/// in one of the menus or on the settings page.
pub fn is_free(st: &State) -> bool {
    st.daytime_menu.shown.is_none() && !st.project_settings_open
}

/// Asks for the name of one more of a category.
pub fn name_new(st: &mut State, category: Category) {
    match st.daytimes_full(category) {
        Some(why) => st.say_wrong(why),
        None => st.daytime_menu.open = Open::Name(None, category, st.free_daytime_name(category)),
    }
}

/// Opens the settings page of the times, at one of them.
fn open_page(st: &mut State, category: Category, name: Option<String>) {
    st.daytime_page = Page {
        category,
        name,
        at: None,
    };
    st.project_settings_page = crate::project_settings::TIMES_OF_DAY;
    st.project_settings_open = true;
}

/// The day of the clock over the list. Returns the time that was clicked.
pub fn day(ui: &mut Ui, k: &Look, st: &State, times: &[Time], chosen: Option<&str>) -> Option<String> {
    st.daytimes.clock.length?;
    let bar = DayBar::new(st, times, 1.0);
    let size = Vec2::new(ui.available_width(), bar.height());
    let (rect, resp) = ui.allocate_exact_size(size, Sense::click());
    let now = times.iter().position(|t| Some(t.name.as_str()) == chosen);
    bar.show(ui, k, st, rect, &resp, now);
    let pos = resp.interact_pointer_pos().filter(|_| resp.clicked())?;
    bar.at(rect, pos).map(|i| times[i].name.clone())
}

/// How many rows of times stay in sight on the settings page, and at least
/// in the menu.
pub const ROWS: f32 = 10.0;
const FEWEST: f32 = 4.0;
/// What the menu has under its times.
const BELOW: f32 = 14.0 + ROW;

/// The rows, which scroll when they are higher than `height`.
pub fn list(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    times: &[Time],
    chosen: Option<&str>,
    none: Option<&str>,
    height: f32,
) -> Option<Option<String>> {
    egui::ScrollArea::vertical()
        .id_salt("times of day")
        .max_height(height)
        .auto_shrink([false, true])
        .show(ui, |ui| rows(ui, k, st, times, chosen, none))
        .inner
}

/// The times one under the other, first the scene without any if that has a
/// name, `none`. Returns the one that was clicked, None for no time.
fn rows(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    times: &[Time],
    chosen: Option<&str>,
    none: Option<&str>,
) -> Option<Option<String>> {
    let mut next = None;
    if let Some(none) = none {
        if row(ui, k, st, Err(none), chosen.is_none()).0.clicked() {
            next = Some(None);
        }
    }
    for time in times {
        if matches!(&st.daytime_menu.open, Open::Name(Some(own), ..) if *own == time.name) {
            name_row(ui, k, st, tint(st, time));
            continue;
        }
        let on = chosen == Some(&time.name);
        let (resp, edit) = row(ui, k, st, Ok(time), on);
        if on {
            widgets::follow(ui, ui.id().with("chosen"), &time.name, resp.rect);
        }
        let at = match (edit, resp.secondary_clicked()) {
            (Some(at), _) => Some(at),
            (_, true) => resp.interact_pointer_pos(),
            _ => None,
        };
        if let Some(at) = at {
            st.daytime_menu.open = Open::Actions(time.name.clone(), at);
        } else if resp.double_clicked() || resp.triple_clicked() {
            // The click that opened the menu may count as the first of three.
            st.daytime_menu.open = Open::Name(Some(time.name.clone()), time.category, time.name.clone());
        } else if resp.clicked() {
            next = Some(Some(time.name.clone()));
        }
    }
    if matches!(st.daytime_menu.open, Open::Name(None, ..)) {
        name_row(ui, k, st, k.t.text_dim);
    }
    over(ui, k, st, times);
    next
}

/// A line under the times that does something. Returns whether it was
/// clicked.
pub fn action(ui: &mut Ui, k: &Look, sign: &str, text: &str) -> bool {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), Sense::click());
    let rect = rect.shrink2(Vec2::new(5.0, 0.0));
    lit(ui, k, rect, &resp);
    let color = if resp.hovered() { k.t.text_bright } else { k.t.text };
    let y = rect.center().y;
    glyph(
        ui.painter(),
        k,
        Pos2::new(rect.left() + DOT, y),
        sign,
        14.0,
        k.t.text_dim,
    );
    label(ui.painter(), k, Pos2::new(rect.left() + WORDS, y), text, color);
    resp.clicked()
}

fn lit(ui: &Ui, k: &Look, rect: Rect, resp: &Response) {
    let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
    ui.painter()
        .rect_filled(rect, k.radius(), k.t.row_hover.gamma_multiply(lit));
}

/// The row of a time whose name is being typed.
pub fn name_row(ui: &mut Ui, k: &Look, st: &mut State, color: Color32) {
    let Open::Name(own, category, text) = &st.daytime_menu.open else {
        return;
    };
    let (own, category, mut text) = (own.clone(), *category, text.clone());
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), Sense::hover());
    let rect = rect.shrink2(Vec2::new(5.0, 0.0));
    let dot = Pos2::new(rect.left() + DOT, rect.center().y);
    ui.painter().circle_filled(dot, 4.0, color);
    let field = rect.with_min_x(rect.left() + WORDS - 5.0).shrink2(Vec2::new(0.0, 2.0));
    let wrong = st.wrong_daytime_name(own.as_deref(), &text);
    let edge = if wrong.is_some() { k.t.stop } else { k.t.select };
    ui.painter().rect_filled(field, k.radius(), k.t.input);
    ui.painter()
        .rect_stroke(field, k.radius(), Stroke::new(1.0, edge), StrokeKind::Inside);
    let id = ui.id().with(("daytime name", &own));
    let inner = field.shrink2(Vec2::new(4.0, 0.0));
    let edit = ui.new_child(egui::UiBuilder::new().max_rect(inner)).put(
        inner,
        egui::TextEdit::singleline(&mut text)
            .id(id)
            .frame(egui::Frame::NONE)
            .margin(egui::Margin::ZERO)
            .vertical_align(egui::Align::Center)
            .font(k.font())
            .text_color(k.t.text_bright),
    );
    let first = !edit.has_focus() && !edit.lost_focus();
    let (entered, left) = ui.input_mut(|i| {
        let left = i.consume_key(egui::Modifiers::NONE, egui::Key::Escape);
        (i.key_pressed(egui::Key::Enter), left)
    });
    let done = left || edit.lost_focus() && !(entered && wrong.is_some());
    if first || edit.lost_focus() && !done {
        edit.request_focus();
    }
    if first {
        ui.scroll_to_rect(rect, None);
        let mut state = egui::TextEdit::load_state(ui.ctx(), id).unwrap_or_default();
        let all = CCursorRange::two(CCursor::new(0), CCursor::new(text.chars().count()));
        state.cursor.set_char_range(Some(all));
        state.store(ui.ctx(), id);
    }
    if let Some(why) = wrong.as_ref().filter(|_| !done) {
        edit.show_tooltip_text(why);
    }
    if !done {
        st.daytime_menu.open = Open::Name(own, category, text);
        return;
    }
    st.daytime_menu.open = Open::Nothing;
    if left || wrong.is_some() {
        return;
    }
    match own {
        Some(own) => st.rename_daytime(ui.ctx(), &own, &text),
        None => st.new_daytime(category, &text),
    }
}

const PICKER: &str = "daytime colour";

/// What can be done with a time, or its colour, over the list.
pub fn over(ui: &mut Ui, k: &Look, st: &mut State, times: &[Time]) {
    let (Open::Actions(name, at) | Open::Colour(name, at)) = &st.daytime_menu.open else {
        return;
    };
    let (name, at) = (name.clone(), *at);
    let Some(time) = times.iter().find(|t| t.name == name) else {
        st.daytime_menu.open = Open::Nothing;
        return;
    };
    let was = matches!(st.daytime_menu.open, Open::Colour(..));
    let mut next = None;
    let shown = egui::Area::new(egui::Id::new(("daytime actions", was)))
        .kind(egui::UiKind::Menu)
        .order(egui::Order::Tooltip)
        .fixed_pos(at)
        .show(ui.ctx(), |ui| {
            egui::containers::menu::menu_style(ui.style_mut());
            egui::Frame::menu(ui.style()).show(ui, |ui| match was {
                true => colour(ui, k, st, time),
                false => {
                    ui.set_max_width(210.0);
                    ui.with_layout(egui::Layout::top_down_justified(egui::Align::LEFT), |ui| {
                        next = actions(ui, k, st, time, at);
                    });
                }
            });
        });
    let id = egui::Id::new(PICKER);
    let finer = widgets::picker_closing(ui.ctx(), id) == egui::PopupCloseBehavior::IgnoreClicks;
    let outside = ui.input(|i| {
        let at = i.pointer.interact_pos().unwrap_or_default();
        i.pointer.any_pressed() && !shown.response.rect.contains(at)
    });
    let left = ui.input_mut(|i| i.consume_key(egui::Modifiers::NONE, egui::Key::Escape));
    if let Some(next) = next {
        st.daytime_menu.open = next;
    } else if left || outside && !finer {
        st.daytime_menu.open = Open::Nothing;
    }
}

fn actions(ui: &mut Ui, k: &Look, st: &mut State, time: &Time, at: Pos2) -> Option<Open> {
    let mut next = None;
    let name = || time.name.clone();
    if widgets::menu_item(ui, k, icon::PENCIL_SIMPLE, "Rename", "", true) {
        next = Some(Open::Name(Some(name()), time.category, name()));
    }
    if widgets::menu_item(ui, k, icon::PALETTE, "Colour", "", true) {
        next = Some(Open::Colour(name(), at));
    }
    if !st.project_settings_open
        && widgets::menu_item(ui, k, icon::SLIDERS_HORIZONTAL, "Open in Project Settings", "", true)
    {
        open_page(st, time.category, Some(name()));
        next = Some(Open::Nothing);
    }
    // One of the clock's is the script's.
    if time.start.is_none() && !st.daytimes.clock.times.iter().any(|t| t.name == time.name) {
        for to in Category::ALL.into_iter().filter(|c| *c != time.category) {
            let (sign, title) = (group(to).sign, group(to).title);
            if widgets::menu_item(ui, k, sign, &format!("Move to {title}"), "", true) {
                st.move_daytime(&time.name, to);
                next = Some(Open::Nothing);
            }
        }
        ui.separator();
        if widgets::menu_item(ui, k, icon::TRASH, "Delete", "", true) {
            st.doc.delete_daytime(&time.name);
            next = Some(Open::Nothing);
        }
    }
    next
}

fn colour(ui: &mut Ui, k: &Look, st: &mut State, time: &Time) {
    let [r, g, b, _] = tint(st, time).to_array();
    let before = [r, g, b].map(|c| f32::from(c) / 255.0);
    let mut color = before;
    widgets::color_picker_from(ui, k, egui::Id::new(PICKER), &mut color, &COLOURS);
    if color != before {
        let held = ui.input(|i| i.pointer.any_down());
        set_colour(st, &time.name, color, held);
    }
}

pub fn set_colour(st: &mut State, name: &str, color: [f32; 3], held: bool) {
    st.doc
        .edit_daytime(name, held, |c| c.color = Some(widgets::color_hex(color)));
}

/// The colour a time is known by: its own, else its fog's, else its
/// light's.
pub fn tint(st: &State, time: &Time) -> Color32 {
    if let Some(own) = st.doc.times.colour(&time.name) {
        let [r, g, b] = widgets::to_bytes(own);
        return Color32::from_rgb(r, g, b);
    }
    let shows = daytimes::Shows {
        times: vec![&time.name],
        ..Default::default()
    };
    let layers = daytimes::layers(&st.doc.times.project, st.doc.scene(), &shows);
    if let Some([r, g, b]) = layers.iter().rev().find_map(|l| l.1.fog_colour()) {
        return Color32::from_rgb(r, g, b);
    }
    light_colour(layers.iter().rev().find_map(|l| l.1.map_time()).unwrap_or(time.light))
}

pub fn light_colour(light: MapTime) -> Color32 {
    match light {
        MapTime::Day => Color32::from_rgb(0x5f, 0xa8, 0xe0),
        MapTime::Evening => Color32::from_rgb(0xe8, 0xa0, 0x7c),
        MapTime::Night => Color32::from_rgb(0x5a, 0x66, 0xb4),
    }
}

/// One time, or the name of the scene without any. At its right end a button for what
/// can be done with it: where to open that, once it is clicked.
fn row(ui: &mut Ui, k: &Look, st: &State, time: Result<&Time, &str>, on: bool) -> (Response, Option<Pos2>) {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), Sense::click());
    let rect = rect.shrink2(Vec2::new(5.0, 0.0));
    let button = Rect::from_center_size(Pos2::new(rect.right() - 13.0, rect.center().y), Vec2::splat(20.0));
    let edit = time
        .ok()
        .map(|_| ui.interact(button, resp.id.with("edit"), Sense::click()));
    let over = resp.hovered() || edit.as_ref().is_some_and(Response::hovered);
    let lit = ui.ctx().animate_bool_with_time(resp.id, over, 0.12);
    let chosen = ui.ctx().animate_bool_with_time(resp.id.with("chosen"), on, 0.12);
    let p = ui.painter();
    p.rect_filled(rect, k.radius(), k.t.row_hover.gamma_multiply(lit));
    p.rect_filled(rect, k.radius(), k.t.select_soft.gamma_multiply(chosen));
    let y = rect.center().y;
    let dot = Pos2::new(rect.left() + DOT, y);
    match time {
        Ok(time) => p.circle_filled(dot, 4.0, tint(st, time)),
        Err(_) => p.circle_stroke(dot, 3.5, Stroke::new(1.0, k.t.text_dim)),
    };
    let color = if on || over { k.t.text_bright } else { k.t.text };
    let name = time.map_or_else(|none| none, |t| &t.name);
    let aside = if time.is_ok_and(|t| t.start.is_some()) {
        62.0
    } else {
        26.0
    };
    let room = button.left() - rect.left() - WORDS - aside;
    let end = elided_text(p, Pos2::new(rect.left() + WORDS, y), name, k.font(), color, room).right();
    let (Ok(time), Some(edit)) = (time, edit) else {
        return (resp, None);
    };
    if time.own {
        glyph(p, k, Pos2::new(end + 13.0, y), OWN, 13.0, k.t.text_dim);
    }
    if let Some(start) = time.start {
        // It makes room for the pencil.
        let right = egui::lerp(rect.right() - 10.0..=button.left() - 6.0, lit);
        let at = Pos2::new(right, y);
        p.text(at, Align2::RIGHT_CENTER, clock_text(start), k.font(), k.t.text_dim);
    }
    if edit.hovered() {
        p.rect_filled(button, k.radius(), k.t.hover);
    }
    let color = if edit.hovered() { k.t.text_bright } else { k.t.text };
    glyph(
        p,
        k,
        button.center(),
        icon::PENCIL_SIMPLE,
        13.0,
        color.gamma_multiply(lit),
    );
    let at = edit.clicked().then(|| button.right_top() + Vec2::new(8.0, 0.0));
    (resp, at)
}
