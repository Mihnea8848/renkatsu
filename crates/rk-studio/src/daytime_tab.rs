// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Times of Day panel: the tree of the times, the weathers and the
//! events at the left, and beside it the bar of the day over the values of
//! the chosen one.

use egui::{Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::day_bar::{clock_text, ink, Chosen as Lit, DayBar};
use crate::daytime_boxes::{self, brief_of, look, telling, Asked};
use crate::daytime_menu::{self, tint};
use crate::daytime_page::ALL_DAY;
use crate::daytime_slots::{Part, Slot, Source};
use crate::daytime_tree::{self, Chosen, Click};
use crate::daytime_value::{places, Row};
use crate::daytimes::{same, Category, Time};
use crate::scene::ObjectId;
use crate::state::{Look, State};
use crate::widgets::{elided_text, glyph, hair_h, hair_v};

const TREE: f32 = 236.0;
const TITLE: f32 = 32.0;
const LANE: f32 = 26.0;
const PAD: f32 = 10.0;
/// What a time without an hour takes on the bar.
const ASIDE: f32 = 120.0;
const PLACES: f32 = 200.0;

#[derive(Default)]
pub struct Tab {
    /// What it shows.
    view: Category,
    /// What was edited last, which it follows.
    edited: Option<Category>,
    /// A time, and others whose values are edited together with its.
    several: Option<(String, Vec<String>)>,
    /// The only part whose values are shown.
    part: Option<Part>,
    /// The parts that are shown without a change, and for what.
    opened: (Vec<String>, Vec<Part>),
    row: Option<(ObjectId, &'static str)>,
    pub asked: bool,
}

/// Opens the panel, at a row of an object if one is given.
pub fn open(st: &mut State, category: Category, row: Option<(ObjectId, &'static str)>) {
    view(st, category);
    let tab = &mut st.daytime_tab;
    tab.asked = true;
    tab.row = row;
    if row.is_some() {
        tab.part = None;
    }
}

/// Shows the times, the weather or the event, and makes edits be for it.
fn view(st: &mut State, category: Category) {
    if st.doc.times.picked(category).is_some() {
        st.doc.times.editing = category;
    }
    st.daytime_tab.view = category;
    st.daytime_tab.edited = st.doc.edited_category();
}

pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    let known = st.daytimes.times(&st.doc);
    let times = daytime_menu::of(&known, Category::Time);
    let area = ui.available_rect_before_wrap();
    ui.allocate_rect(area, Sense::hover());
    let edited = st.doc.edited_category();
    if edited.is_some() && edited != st.daytime_tab.edited {
        view(st, edited.unwrap_or_default());
    }
    let category = st.daytime_tab.view;
    let names = chosen(st, &times);
    let only_now = category != Category::Time && st.doc.times.only_now;
    let at = st.doc.daytime().filter(|_| only_now).map(str::to_owned);

    let (tree, main) = area.split_left_right_at_x(area.left() + TREE.min(area.width() * 0.4).round());
    let main = main.with_min_x(main.left() + 1.0);
    let chosen = Chosen {
        category,
        names: &names,
        at: at.as_deref(),
        part: st.daytime_tab.part,
        settings: false,
    };
    let click = daytime_tree::show(ui, k, st, tree, &known, &chosen);
    hair_v(ui.painter(), tree.right(), area.top(), area.bottom(), k.t.divider);

    let mut top = main.top();
    if !times.is_empty() {
        let (high, click) = day(ui, k, st, main, &times, &chosen);
        top += high;
        if let Some(click) = click {
            let selected = st.doc.selected;
            choose(st, click);
            st.doc.selected = selected;
        }
    }
    hair_h(ui.painter(), main.left(), main.right(), top, k.t.divider);
    let body = main.with_min_y(top + 1.0);
    if names.is_empty() {
        let empty = none(category);
        let center = egui::Align2::CENTER_CENTER;
        ui.painter().text(body.center(), center, empty, k.font(), k.t.text_dim);
    } else {
        let (line, body) = body.split_top_bottom_at_y(body.top() + TITLE);
        title(
            ui,
            k,
            st,
            line.shrink2(Vec2::new(PAD, 0.0)),
            &known,
            &names,
            at.as_deref(),
        );
        let body = body.with_min_x(body.left() + PAD).with_max_x(body.right() - 4.0);
        values(ui, k, st, body, category, &names, at.as_deref());
    }
    if let Some(click) = click {
        choose(st, click);
    }
}

/// The names of what is chosen, first the one that shows.
fn chosen(st: &mut State, times: &[Time]) -> Vec<String> {
    let category = st.daytime_tab.view;
    let Some(shows) = st.doc.times.picked(category).map(str::to_owned) else {
        return Vec::new();
    };
    let tab = &mut st.daytime_tab;
    tab.several = tab
        .several
        .take()
        .filter(|(first, _)| category == Category::Time && *first == shows);
    let there = |name: &&String| times.iter().any(|t| t.name == **name);
    let others = tab.several.iter().flat_map(|s| &s.1).filter(there).cloned();
    std::iter::once(shows.clone()).chain(others).collect()
}

fn choose(st: &mut State, click: Click) {
    if click.add && click.category == Category::Time && st.daytime_tab.view == Category::Time {
        return also(st, click.name);
    }
    st.daytime_tab.several = None;
    st.daytime_tab.part = click.part;
    if let Some(Part::Object(id)) = click.part {
        st.doc.selected = Some(id);
    }
    st.doc.times.only_now = click.at.is_some();
    st.doc.times.pick(click.category, Some(click.name));
    if let Some(at) = click.at {
        st.doc.times.show_at(click.category, &at);
    }
    view(st, click.category);
}

/// Edits one more time together with those that are chosen, or no longer.
fn also(st: &mut State, name: String) {
    let several = st.daytime_tab.several.take();
    let Some(shows) = st.doc.times.chosen.clone() else {
        st.doc.times.pick(Category::Time, Some(name));
        return;
    };
    let mut others = several.map_or_else(Vec::new, |s| s.1);
    let mut first = shows;
    if name == first {
        if others.is_empty() {
            return;
        }
        first = others.remove(0);
        st.doc.times.pick(Category::Time, Some(first.clone()));
    } else if others.contains(&name) {
        others.retain(|n| *n != name);
    } else {
        others.push(name);
    }
    st.daytime_tab.several = Some((first, others)).filter(|s| !s.1.is_empty());
}

/// What is said where none of a category is chosen.
pub fn none(category: Category) -> &'static str {
    match category {
        Category::Time => "No time of day chosen",
        Category::Weather => "No weather chosen",
        Category::Event => "No event chosen",
    }
}

/// The bar of the day, and under it over the whole day the part that is
/// chosen. Returns its height, and what was clicked.
pub fn day(ui: &mut Ui, k: &Look, st: &State, area: Rect, times: &[Time], chosen: &Chosen) -> (f32, Option<Click>) {
    let (category, names, at) = (chosen.category, chosen.names, chosen.at);
    let clock = st.daytimes.clock.times.len();
    let aside = times.len().saturating_sub(clock) as f32 * ASIDE;
    let hours = match clock {
        0 => 0.0,
        _ => 1.0 - (aside / area.width()).min(0.5),
    };
    let bar = DayBar::new(st, times, hours).outlined();
    let lane = chosen.part.filter(|_| !names.is_empty());
    let high = bar.height() + if lane.is_some() { LANE } else { 0.0 };
    let rect = area.with_max_y(area.top() + high);
    let resp = ui.interact(rect, ui.id().with("day"), Sense::click());
    let place = |name: &str| times.iter().position(|t| same(&t.name, name));
    let layered = category != Category::Time;
    let lit: Vec<usize> = match layered {
        true => at.into_iter().filter_map(place).collect(),
        false => names.iter().filter_map(|n| place(n)).collect(),
    };
    let all_day = layered && at.is_none() && !names.is_empty();
    let arrow = bar.show_chosen(ui, k, st, rect, &resp, &Lit { times: &lit, all_day });
    if let Some(part) = lane {
        let line = rect.with_min_y(rect.bottom() - LANE);
        over_the_day(ui, k, st, line, &bar, (category, &names[0]), part);
    }
    let pointed = resp.interact_pointer_pos().filter(|_| resp.clicked());
    let clicked = arrow.or_else(|| bar.at(rect, pointed?));
    let Some(time) = clicked else {
        return (high, None);
    };
    let name = times[time].name.clone();
    let part = chosen.part;
    let click = match layered && !names.is_empty() {
        // The chosen one again is all day.
        true => Click {
            category,
            name: names[0].clone(),
            at: Some(name).filter(|_| arrow.is_some() || !lit.contains(&time)),
            part,
            add: false,
        },
        false => Click {
            category: Category::Time,
            name,
            at: None,
            part,
            add: arrow.is_none() && ui.input(|i| i.modifiers.command),
        },
    };
    (high, Some(click))
}

/// The most telling value of a part at each time.
#[allow(clippy::too_many_arguments)]
fn over_the_day(
    ui: &Ui,
    k: &Look,
    st: &State,
    line: Rect,
    bar: &DayBar,
    (category, name): (Category, &str),
    part: Part,
) {
    let slots = Slot::over(category, name, bar.times);
    let rows = st.doc.part_over(&slots, part);
    let object = st.doc.part_object(part);
    let place = Row::new(st, st.doc.times.place(), part, object.as_ref(), "").place;
    let Some((name, values)) = rows.get(telling(&rows, place)) else {
        return;
    };
    let row = Row::new(st, place, part, object.as_ref(), name);
    let p = ui.painter();
    p.rect_filled(line, 0.0, k.t.well);
    let (all_day, values) = values.split_at(slots.len() - bar.times.len());
    for span in &bar.spans {
        let at = &values[span.time];
        let rect = bar.place(line, span).shrink2(Vec2::new(1.0, 2.0));
        let value = brief_of(&row, at);
        let changed = at.source(all_day.first(), place) != Source::Below;
        let part = if changed { 1.0 } else { 0.5 };
        let (fill, text) = match value.colour {
            Some(color) => (color.gamma_multiply(part), ink(color)),
            None => (k.t.input, k.t.text.gamma_multiply(part)),
        };
        p.rect_filled(rect, 2.0, fill);
        if value.colour.is_none() || rect.width() > 60.0 {
            let words = Pos2::new(rect.left() + 6.0, rect.center().y);
            elided_text(p, words, &value.words, k.small(), text, rect.width() - 10.0);
        }
    }
}

/// What is chosen, and at the right the scenes that edits are for.
fn title(ui: &mut Ui, k: &Look, st: &mut State, line: Rect, known: &[Time], names: &[String], at: Option<&str>) {
    let y = line.center().y;
    let wide = PLACES.min(line.width() * 0.5);
    let switch = Rect::from_min_size(
        Pos2::new(line.right() - wide, y - k.field() / 2.0),
        Vec2::new(wide, k.field()),
    );
    places(ui, k, st, switch);
    let mut x = line.left() + 6.0;
    let p = ui.painter();
    let shown: Vec<&Time> = known.iter().filter(|t| names.contains(&t.name)).collect();
    for time in shown.iter().take(6) {
        p.circle_filled(Pos2::new(x, y), 4.0, tint(st, time));
        x += 11.0;
    }
    let right = switch.left() - 12.0;
    let bold = k.bold(k.d.text);
    let text = shown.iter().map(|t| t.name.as_str()).collect::<Vec<_>>().join(", ");
    let end = elided_text(p, Pos2::new(x, y), &text, bold.clone(), k.t.text_bright, right - x);
    let mut x = end.right();
    if let Some(part) = st.daytime_tab.part {
        let resp = ui.interact(end.expand(3.0), ui.id().with("all of it"), Sense::click());
        if resp.clicked() {
            st.daytime_tab.part = None;
        }
        resp.on_hover_text("All values");
        let p = ui.painter();
        glyph(p, k, Pos2::new(x + 11.0, y), icon::CARET_RIGHT, 10.0, k.t.text_dim);
        let look = look(st, part);
        glyph(p, k, Pos2::new(x + 28.0, y), look.sign, 14.0, look.color);
        x += 41.0;
        x = elided_text(p, Pos2::new(x, y), &look.name, bold, k.t.text_bright, right - x).right();
    }
    let hours = |name: &str| {
        let (from, to) = daytime_menu::hours(known, name)?;
        Some(format!("{} to {}", clock_text(from), clock_text(to)))
    };
    let when = match at {
        Some(at) => match hours(at) {
            Some(hours) => format!("{at}, {hours}"),
            None => at.to_owned(),
        },
        None if st.daytime_tab.view != Category::Time => ALL_DAY.to_owned(),
        None if names.len() == 1 => hours(&names[0]).unwrap_or_default(),
        None => String::new(),
    };
    let words = Pos2::new(x + 10.0, y);
    elided_text(ui.painter(), words, &when, k.font(), k.t.text_dim, right - words.x);
}

fn values(ui: &mut Ui, k: &Look, st: &mut State, area: Rect, category: Category, names: &[String], at: Option<&str>) {
    let slots: Vec<Slot> = names.iter().map(|name| Slot { category, name, at }).collect();
    let key: Vec<String> = names.iter().map(String::as_str).chain(at).map(str::to_owned).collect();
    let tab = &mut st.daytime_tab;
    if tab.opened.0 != key {
        tab.opened = (key, Vec::new());
    }
    let row = tab.row.take();
    if let Some((object, _)) = row {
        tab.opened.1.push(object.into());
    }
    let opened = tab.opened.1.clone();
    let asked = Asked {
        slots: &slots,
        part: tab.part,
        opened: &opened,
        row,
    };
    let clicked = daytime_boxes::show(ui, k, st, area, &asked);
    st.daytime_tab.opened.1.extend(clicked);
}
