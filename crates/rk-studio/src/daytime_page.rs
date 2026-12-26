// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The page of the times of day in Project Settings: the day, the tree of
//! the times, the weathers and the events, and beside it all that the
//! chosen one changes in every scene.

use egui::{Align2, Pos2, Rect, ScrollArea, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

use crate::day_bar::clock_text;
use crate::daytime_boxes::look;
use crate::daytime_edit::COLOURS;
use crate::daytime_menu;
use crate::daytime_slots::{project_parts, Part, Rows, Set, Slot, BACKGROUND, VOLUME};
use crate::daytime_tab::{day, none};
use crate::daytime_tree::{self, Chosen, Click};
use crate::daytime_value::{Row, TAKE_OUT};
use crate::daytimes::{self, Category, Time, MAP, SHOWN};
use crate::hint::{self, Hint};
use crate::project::{GameSettings, SOUNDS};
use crate::project_settings::{beside_title, ruled};
use crate::properties::{found, row, searched};
use crate::scene_sound::is_sound_file;
use crate::state::{Look, State};
use crate::widgets::{self, glyph, hair_h, hair_v};

pub const ALL_DAY: &str = "All day";

const TREE: f32 = 190.0;
const GAP: f32 = 6.0;
const TITLE: f32 = 30.0;

/// What the page is open at.
#[derive(Debug, Default, PartialEq)]
pub struct Page {
    pub category: Category,
    pub name: Option<String>,
    /// The time of day whose values of a weather or an event are shown; None
    /// for those of all day.
    pub at: Option<String>,
}

pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    let all = st.daytimes.times(&st.doc);
    let times = daytime_menu::of(&all, Category::Time);
    follow(st, &all, &times);
    if !searched(ui).is_empty() {
        ruled(ui, k, "Fade", None, |ui, rect| fade(ui, k, st, rect));
        if let Some(time) = shown(st, &all) {
            fields(ui, k, st, time);
            values(ui, k, st, time, None);
        }
        return;
    }
    let title = beside_title(ui, k);
    let field = title.with_min_x(title.right() - 64.0);
    explained(ui, k, field, "Fade");
    fade(ui, k, st, field);
    let words = Pos2::new(field.left() - 9.0, field.center().y);
    let p = ui.painter();
    p.text(
        field.right_center() - Vec2::new(8.0, 0.0),
        Align2::RIGHT_CENTER,
        "s",
        k.font(),
        k.t.text_dim,
    );
    p.text(words, Align2::RIGHT_CENTER, "Fade", k.font(), k.t.text_dim);

    let left = ui.cursor().min;
    let size = Vec2::new(ui.available_width(), (ui.clip_rect().bottom() - left.y).max(200.0));
    let (area, _) = ui.allocate_exact_size(size, Sense::hover());
    let names: Vec<String> = st.daytime_page.name.iter().cloned().collect();
    let at = st.daytime_page.at.clone();
    let chosen = Chosen {
        category: st.daytime_page.category,
        names: &names,
        at: at.as_deref(),
        part: None,
        settings: true,
    };
    let mut clicked = None;
    let mut top = area.top();
    if !times.is_empty() {
        let (high, click) = day(ui, k, st, area, &times, &chosen);
        (top, clicked) = (top + high, click);
    }
    let body = area.with_min_y(top);
    let (tree, right) = body.split_left_right_at_x(area.left() + TREE);
    let click = daytime_tree::show(ui, k, st, tree, &all, &chosen);
    clicked = click.or(clicked);
    hair_h(ui.painter(), area.left(), area.right(), top, k.t.line);
    hair_v(ui.painter(), tree.right(), top, area.bottom(), k.t.line);

    let part = clicked.as_ref().and_then(|c| c.part);
    if let Some(Click { category, name, at, .. }) = clicked {
        st.daytime_page = Page {
            category,
            name: Some(name),
            at,
        };
        ui.ctx().request_repaint();
    }
    if let Some(time) = shown(st, &all) {
        let right = right.with_min_x(right.left() + 12.0).with_min_y(top + 10.0);
        let line = right.with_max_y(right.top() + k.field());
        head(ui, k, st, line, time);
        let mut below = ui.new_child(UiBuilder::new().max_rect(right.with_min_y(line.bottom() + 4.0)));
        below.spacing_mut().item_spacing.y = 0.0;
        ScrollArea::vertical()
            .id_salt((&time.name, &st.daytime_page.at))
            .auto_shrink(false)
            .show(&mut below, |ui| values(ui, k, st, time, part));
    } else {
        let text = none(st.daytime_page.category);
        let p = ui.painter();
        p.text(right.center(), Align2::CENTER_CENTER, text, k.font(), k.t.text_dim);
    }
}

/// Keeps the page at what there is: one can be moved, renamed or deleted
/// while it is open.
fn follow(st: &mut State, all: &[Time], times: &[Time]) {
    if let Some(category) = shown(st, all).map(|t| t.category) {
        st.daytime_page.category = category;
    } else {
        let category = st.daytime_page.category;
        let picked = st.doc.times.picked(category);
        let mut names = all.iter().filter(|t| t.category == category).map(|t| &t.name);
        let first = names.clone().next();
        let name = names.find(|n| Some(n.as_str()) == picked).or(first).cloned();
        st.daytime_page.name = name;
    }
    let layered = st.daytime_page.category != Category::Time;
    let known = |at: &String| layered && times.iter().any(|t| t.name == *at);
    st.daytime_page.at = st.daytime_page.at.take().filter(known);
}

fn shown<'a>(st: &State, all: &'a [Time]) -> Option<&'a Time> {
    let name = st.daytime_page.name.as_ref()?;
    all.iter().find(|t| t.name == *name)
}

/// Explains a field that has no name beside it.
fn explained(ui: &Ui, k: &Look, rect: Rect, name: &'static str) {
    let resp = ui.interact(rect, ui.id().with(("about", name)), Sense::hover());
    if resp.contains_pointer() {
        if let Some(about) = about(name) {
            hint::on(&resp, k, || about);
        }
    }
}

fn fade(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect) {
    let seconds = &mut st.project.file.game.daytime_fade;
    let id = ui.id().with("fade");
    widgets::number_to(ui, k, rect, id, seconds, widgets::Marker::None, true, 0.05, 1);
    *seconds = seconds.clamp(0.0, 10.0);
}

/// The colour, the name, the hour and the button to the viewport on one
/// line.
fn head(ui: &mut Ui, k: &Look, st: &mut State, line: Rect, time: &Time) {
    let (colour, rest) = line.split_left_right_at_x(line.left() + 24.0);
    let button = rest.with_min_x(rest.right() - 134.0);
    let mut end = button.left() - GAP;
    explained(ui, k, colour, "Colour");
    colour_field(ui, k, st, colour, time);
    if time.category == Category::Time {
        let wide = if time.start.is_some() { 58.0 } else { 116.0 };
        let hour = rest.with_max_x(end).with_min_x(end - wide);
        explained(ui, k, hour, "Starts at");
        hour_field(ui, k, st, hour, time);
        end = hour.left() - GAP;
    }
    let name = rest.with_min_x(rest.left() + 4.0).with_max_x(end);
    explained(ui, k, name, "Name");
    name_field(ui, k, st, name, time);
    explained(ui, k, button, "Values");
    viewport(ui, k, st, button, time);
}

/// The same as rows, for a search.
fn fields(ui: &mut Ui, k: &Look, st: &mut State, time: &Time) {
    ruled(ui, k, "Name", None, |ui, rect| name_field(ui, k, st, rect, time));
    ruled(ui, k, "Colour", None, |ui, rect| colour_field(ui, k, st, rect, time));
    if time.category == Category::Time {
        ruled(ui, k, "Starts at", None, |ui, rect| hour_field(ui, k, st, rect, time));
    }
    ruled(ui, k, "Values", None, |ui, rect| viewport(ui, k, st, rect, time));
}

fn name_field(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect, time: &Time) {
    let id = ui.id().with(("daytime name", &time.name));
    if let Some(typed) = widgets::text_field(ui, k, rect, id, &time.name, "") {
        st.rename_daytime(ui.ctx(), &time.name, &typed);
    }
}

fn colour_field(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect, time: &Time) {
    let [r, g, b, _] = daytime_menu::tint(st, time).to_array();
    let before = [r, g, b].map(|c| f32::from(c) / 255.0);
    let mut color = before;
    let id = ui.id().with(("daytime colour", &time.name));
    widgets::color_field_from(ui, k, rect, id, &mut color, &COLOURS);
    if color != before {
        let held = ui.input(|i| i.pointer.any_down());
        daytime_menu::set_colour(st, &time.name, color, held);
    }
}

fn hour_field(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect, time: &Time) {
    let start = time.start.map_or_else(String::new, clock_text);
    let id = ui.id().with(("daytime start", &time.name));
    let mut field = ui.new_child(UiBuilder::new().max_rect(rect));
    if st.daytime_span(&time.name).is_none() {
        field.disable();
        ui.interact(rect, id.with("off"), Sense::hover())
            .on_hover_text("The clock has no hours");
    }
    if let Some(typed) = widgets::text_field(&mut field, k, rect, id, &start, "Set by the story") {
        match minute(&typed) {
            Some(minute) => st.start_daytime(ui.ctx(), &time.name, minute),
            None => st.say_wrong("An hour is written as 18:30"),
        }
    }
}

fn viewport(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect, time: &Time) {
    let id = ui.id().with("edit in viewport");
    if !widgets::action_button(ui, k, rect, id, Some(icon::EYE), "Edit in viewport", true).clicked() {
        return;
    }
    let at = st.daytime_page.at.clone();
    st.doc.times.pick(time.category, Some(time.name.clone()));
    st.doc.times.here = false;
    st.doc.times.only_now = at.is_some();
    if let Some(at) = &at {
        st.doc.times.show_at(time.category, at);
    }
    st.project_settings_open = false;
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
            "The name in scripts and scenes. A new name is written to all of them.",
        ),
        "Colour" => (
            icon::PALETTE,
            "The colour in the editor. It is not seen in the game.",
        ),
        "Starts at" => (
            icon::CLOCK,
            "The hour the time begins, written as 18:30. It lasts until the next time begins. A time without an hour is shown only when the story asks for it.",
        ),
        "Values" => (
            icon::SLIDERS_HORIZONTAL,
            "Closes this window and shows the open scene with it. Values of the map and the effects changed there count for all scenes.",
        ),
        "Add" => (
            icon::PLUS,
            "Adds a value of the map, an effect or the sound to change. Everything else stays as the scene has it.",
        ),
        BACKGROUND => (
            icon::SPEAKER_HIGH,
            "The sound that plays over and over behind the scene, such as birds or rain.",
        ),
        VOLUME => (icon::SPEAKER_LOW, "How loud the background sound is."),
        _ => return None,
    };
    Some(Hint::new(sign, name, text))
}

/// `18:30`, `18.30` or `18` as minutes.
fn minute(text: &str) -> Option<u32> {
    let text = text.trim().replace('.', ":");
    let (hour, minute) = text.split_once(':').unwrap_or((&text, "0"));
    let minute = minute.parse::<u32>().ok().filter(|m| *m < 60)?;
    hour.parse::<u32>().ok()?.checked_mul(60)?.checked_add(minute)
}

fn heading(ui: &mut Ui, k: &Look, st: &State, part: Part, asked: bool) {
    if !searched(ui).is_empty() {
        return;
    }
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), TITLE), Sense::hover());
    if asked {
        ui.scroll_to_rect(rect, Some(egui::Align::TOP));
    }
    let look = look(st, part);
    let name = match part {
        Part::Group(group) => daytimes::groups().find(|g| g.0 == group).map_or("", |g| g.1),
        _ => &look.name,
    };
    let y = rect.center().y + 2.0;
    let p = ui.painter();
    glyph(p, k, Pos2::new(rect.left() + 8.0, y), look.sign, 15.0, look.color);
    let words = Pos2::new(rect.left() + 23.0, y);
    p.text(words, Align2::LEFT_CENTER, name, k.bold(k.d.text), k.t.text_bright);
    hair_h(p, rect.left(), rect.right() - GAP, rect.bottom() - 1.0, k.t.line);
    ui.add_space(3.0);
}

/// All that the time changes, `asked` in sight.
fn values(ui: &mut Ui, k: &Look, st: &mut State, time: &Time, asked: Option<Part>) {
    let at = st.daytime_page.at.clone();
    let slot = Slot {
        category: time.category,
        name: &time.name,
        at: at.as_deref(),
    };
    let mut left = Vec::new();
    for part in project_parts() {
        let object = st.doc.part_object(part);
        let rows = st.doc.part_over(&[slot], part);
        let (set, unset): (Vec<_>, Vec<_>) = rows.into_iter().partition(|(_, values)| values[0].set[0]);
        left.push((part, unset));
        if set.is_empty() {
            continue;
        }
        heading(ui, k, st, part, asked == Some(part));
        let map = (part == Part::Group(MAP)).then_some(crate::map_menu::about as hint::Rows);
        let before = hint::rows(ui, map.or(Some(about)));
        for (name, values) in set {
            let value = Row::new(st, Set::Everywhere, part, object.as_ref(), name);
            row(ui, k, name, None, |ui, rect| {
                let rect = rect.with_max_x(rect.right() - TAKE_OUT);
                value.field(ui, k, st, &[slot], &values, rect);
            });
        }
        hint::rows(ui, before);
    }
    if found(ui, "Add") {
        add(ui, k, st, slot, left);
    }
}

pub fn background(ui: &mut Ui, k: &Look, st: &State, rect: egui::Rect, id: egui::Id, file: &mut String) {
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
fn add(ui: &mut Ui, k: &Look, st: &mut State, slot: Slot, left: Vec<(Part, Rows)>) {
    ui.add_space(8.0);
    let (line, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), daytime_menu::ROW), Sense::hover());
    let button = line.with_max_x(line.left() + 118.0);
    let resp = ui.interact(button, ui.id().with("add a value"), Sense::click());
    let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
    let p = ui.painter();
    p.rect_filled(button, k.radius(), k.t.row_hover.gamma_multiply(lit));
    let ink = k.t.text_dim.lerp_to_gamma(k.t.text_bright, lit);
    glyph(
        p,
        k,
        Pos2::new(button.left() + 8.0, button.center().y),
        icon::PLUS,
        13.0,
        ink,
    );
    widgets::label(
        p,
        k,
        Pos2::new(button.left() + 23.0, button.center().y),
        "Add a value",
        ink,
    );
    if let Some(about) = about("Add") {
        hint::on(&resp, k, || about);
    }
    let mut picked = None;
    egui::Popup::menu(&resp).show(|ui| {
        for (part, rows) in &left {
            if rows.is_empty() {
                continue;
            }
            let name = match part {
                Part::Group(group) => daytimes::groups().find(|g| g.0 == *group).map_or("", |g| g.1),
                _ => "Sound",
            };
            widgets::menu_sub(ui, k, look(st, *part).sign, name, |ui| {
                for (row, values) in rows {
                    if widgets::menu_item(ui, k, "", row, "", true) {
                        picked = Some((*part, *row, values[0].all.clone()));
                    }
                }
            });
        }
    });
    if let Some((part, row, value)) = picked {
        // It is there to be seen, so an effect starts switched on.
        let value = if row == SHOWN { true.into() } else { value };
        st.doc.set_at(slot, part, row, Set::Everywhere, Some(value), false);
    }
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
