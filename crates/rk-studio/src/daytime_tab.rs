// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Times of Day panel: every value that changes over the day, by the
//! object it is of, under the bar of the day; or those of a weather or an
//! event, all day and at some of the times.

use std::collections::HashSet;

use egui::scroll_area::ScrollBarVisibility;
use egui::{Align, Color32, Pos2, Rect, Response, ScrollArea, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

use crate::day_bar::{ink, DayBar};
use crate::daytime_menu::{self, group, OWN};
use crate::daytime_value::{light_sign, places, when, words, Row, Shown, TAKE_OUT};
use crate::daytimes::{At, Category, Over, Set, Slot, Source, Time};
use crate::scene::ObjectId;
use crate::state::{Look, State};
use crate::widgets::{self, elided_text, glyph, hair_h, hair_v};

const NAMES: f32 = 320.0;
const FIELD: f32 = 110.0;
const HEAD: f32 = 26.0;
const ROW: f32 = 28.0;
/// What a time takes at least, on average. More of them scroll sideways.
const SLOT: f32 = 84.0;
const ASIDE: f32 = 120.0;
const BAR: f32 = 10.0;
/// Between the fields over the names.
const GAP: f32 = 4.0;
const SIGN_CELL: f32 = 30.0;

#[derive(Default)]
pub struct Tab {
    /// What it shows.
    view: Category,
    /// What was edited last, which it follows.
    edited: Option<Category>,
    folded: HashSet<ObjectId>,
    across: f32,
    /// Where `across` glides to.
    toward: Option<f32>,
    /// The chosen time it last brought into sight.
    seen: Option<String>,
    row: Option<(ObjectId, &'static str)>,
    pub asked: bool,
}

/// Opens the panel, at a row of an object if one is given.
pub fn open(st: &mut State, category: Category, row: Option<(ObjectId, &'static str)>) {
    view(st, category);
    let tab = &mut st.daytime_tab;
    tab.asked = true;
    tab.row = row;
    if let Some((object, _)) = row {
        tab.folded.remove(&object);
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

/// The part of the panel right of the names, where the day is.
struct Day<'a> {
    /// The rows' values, in the order of the slots.
    slots: Vec<Slot<'a>>,
    bar: DayBar<'a>,
    /// What is in sight of it.
    sight: egui::Rangef,
    /// All of it, scrolled.
    all: egui::Rangef,
    now: Option<usize>,
}

impl Day<'_> {
    /// Where each time in sight stands on a line of the panel.
    fn on(&self, line: Rect) -> impl Iterator<Item = (usize, Rect)> + '_ {
        let area = Rect::from_x_y_ranges(self.all, line.y_range());
        let places = self.bar.spans.iter().map(move |s| (s.time, self.bar.place(area, s)));
        places.filter(|(_, place)| place.x_range().intersects(self.sight))
    }

    fn at(&self, line: Rect, pos: Pos2) -> Option<usize> {
        self.bar.at(Rect::from_x_y_ranges(self.all, line.y_range()), pos)
    }

    /// The blocks of a row on a line: one for each time, but only one where a
    /// weather or an event has the same for all day.
    fn pieces(&self, line: Rect, values: &[At], place: Set) -> Vec<Piece> {
        let first = values.len() - self.bar.times.len();
        let all_day = values.first().filter(|_| first > 0);
        let mut pieces: Vec<Piece> = Vec::new();
        for (time, rect) in self.on(line) {
            let source = values[first + time].source(all_day, place);
            let on = self.now == Some(time);
            if let Some(last) = pieces.last_mut() {
                let touch = rect.left() - last.place.right() < 2.0;
                if source == Source::AllDay && last.source == source && touch {
                    last.place.max.x = rect.right();
                    last.on |= on;
                    continue;
                }
            }
            pieces.push(Piece {
                place: rect,
                id: time,
                value: first + time,
                source,
                on,
            });
        }
        if let Some(value) = all_day.filter(|_| self.bar.times.is_empty()) {
            // Without any time there is only all day.
            pieces.push(Piece {
                place: Rect::from_x_y_ranges(self.sight, line.y_range()),
                id: 0,
                value: 0,
                source: match value.source(None, place) {
                    Source::Own => Source::AllDay,
                    below => below,
                },
                on: true,
            });
        }
        pieces
    }

    fn clip(&self, ui: &Ui, line: Rect) -> Rect {
        Rect::from_x_y_ranges(self.sight, line.y_range()).intersect(ui.clip_rect())
    }

    fn tint(&self, ui: &Ui, k: &Look, line: Rect) {
        let p = ui.painter().with_clip_rect(self.clip(ui, line));
        if let Some((_, place)) = self.on(line).find(|(time, _)| Some(*time) == self.now) {
            p.rect_filled(place, 0.0, k.t.select_soft.gamma_multiply(0.55));
        }
    }
}

pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    let known = st.daytimes.times(&st.doc);
    let times = daytime_menu::of(&known, Category::Time);
    let area = ui.available_rect_before_wrap();
    ui.allocate_rect(area, Sense::hover());
    if known.is_empty() {
        nothing(ui, k, area, "No times of day");
        return;
    }
    let edited = st.doc.edited_category();
    if edited.is_some() && edited != st.daytime_tab.edited {
        view(st, edited.unwrap_or_default());
    }
    let category = st.daytime_tab.view;
    let picked = st.doc.times.picked(category).map(str::to_owned);

    let split = area.left() + NAMES.min(area.width() * 0.45).round();
    let sight = egui::Rangef::new(split + 1.0, area.right());
    let clock = st.daytimes.clock.times.len();
    let aside = times.len().saturating_sub(clock) as f32 * ASIDE;
    let wide = sight.span().max(clock as f32 * SLOT + aside);
    let hours = if clock == 0 { 0.0 } else { 1.0 - aside / wide };
    let bar = DayBar::new(st, &times, hours);
    let now = times.iter().position(|t| Some(t.name.as_str()) == st.doc.daytime());
    let furthest = wide - sight.span();
    scroll(ui, st, &bar, now, wide, sight, furthest);
    let start = sight.min - st.daytime_tab.across;
    let all = egui::Rangef::new(start, start + wide);
    let name = picked.as_deref().unwrap_or_default();
    let slots = Slot::over(category, name, &times);
    let day = Day {
        slots,
        bar,
        sight,
        all,
        now,
    };

    let high = day.bar.height().max(2.0 * k.field() + 3.0 * GAP);
    let (head, body) = area.split_top_bottom_at_y(area.top() + high);
    let (names, over) = head.split_left_right_at_x(split);
    ui.painter().rect_filled(head, 0.0, k.t.header);
    top(ui, k, st, names.shrink2(Vec2::new(8.0, 0.0)), &known);
    let over = over.with_min_y(over.bottom() - day.bar.height());
    let resp = ui.interact(over, ui.id().with("day"), Sense::click());
    let mut inner = ui.new_child(UiBuilder::new().max_rect(over));
    inner.set_clip_rect(over.intersect(ui.clip_rect()));
    let line = Rect::from_x_y_ranges(all, over.y_range());
    day.bar.show(&inner, k, st, line, &resp, now);
    if resp.clicked() {
        let time = resp.interact_pointer_pos().and_then(|at| day.bar.at(line, at));
        if let Some(time) = time {
            st.doc.times.show_at(category, &times[time].name);
        }
    }

    let body = body.with_max_y(body.bottom() - if furthest > 0.5 { BAR } else { 0.0 });
    let any = known.iter().any(|t| t.category == category);
    let empty = match category {
        _ if picked.is_some() => None,
        Category::Time => None,
        Category::Weather if any => Some("No weather chosen"),
        Category::Weather => Some("No weathers"),
        Category::Event if any => Some("No event chosen"),
        Category::Event => Some("No events"),
    };
    let changes = match empty {
        Some(_) => Vec::new(),
        None => st.doc.changes_over(&day.slots),
    };
    if changes.is_empty() {
        nothing(ui, k, body, empty.unwrap_or("No values change over the day"));
    } else {
        day.tint(ui, k, body);
        rows(ui, k, st, &day, body, changes);
    }
    hair_h(ui.painter(), area.left(), area.right(), body.top(), k.t.divider);
    hair_v(ui.painter(), split, area.top(), area.bottom(), k.t.divider);
    if furthest > 0.5 {
        let line = Rect::from_x_y_ranges(sight, egui::Rangef::new(body.bottom(), area.bottom()));
        scroll_bar(ui, st, line, wide);
    }
    st.daytime_tab.row = None;
}

/// Over the names: what is shown, and where edits of it go.
fn top(ui: &mut Ui, k: &Look, st: &mut State, area: Rect, known: &[Time]) {
    let line = |i: f32| {
        let y = area.center().y + (i - 0.5) * (k.field() + GAP);
        Rect::from_center_size(Pos2::new(area.center().x, y), Vec2::new(area.width(), k.field()))
    };
    let (switch, choice) = line(0.0).split_left_right_at_x(area.left() + 3.0 * SIGN_CELL);
    signs(ui, k, st, switch);
    let category = st.daytime_tab.view;
    let name = st.doc.times.picked(category).unwrap_or(group(category).none);
    let choice = choice.with_min_x(choice.left() + GAP);
    let name = crate::properties::elided(ui, name, k.font(), choice.width() - 32.0);
    let resp = widgets::dropdown_field(ui, k, choice, ui.id().with("shown"), &name);
    daytime_menu::popup(k, st, &resp, category, &daytime_menu::of(known, category));
    if category == Category::Time {
        places(ui, k, st, line(1.0));
        return;
    }
    let (place, time) = line(1.0).split_left_right_at_fraction(0.56);
    places(ui, k, st, place.with_max_x(place.right() - GAP / 2.0));
    when(ui, k, st, time.with_min_x(time.left() + GAP / 2.0));
}

/// The switch between the times, the weather and the event.
fn signs(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect) {
    widgets::boxed(ui.painter(), rect, k.radius(), k.t.input, k.t.border);
    for (i, category) in Category::ALL.into_iter().enumerate() {
        let left = rect.left() + i as f32 * SIGN_CELL;
        let cell = Rect::from_min_size(Pos2::new(left, rect.top()), Vec2::new(SIGN_CELL, rect.height()));
        let resp = ui.interact(cell, ui.id().with(("view", i)), Sense::click());
        if resp.clicked() {
            view(st, category);
        }
        let on = st.daytime_tab.view == category;
        let group = group(category);
        let color = match on {
            true => group.color,
            false if resp.hovered() => k.t.text,
            false => k.t.text_dim,
        };
        if on {
            let radius = (k.radius() - 1.0).max(0.0);
            ui.painter().rect_filled(cell.shrink(2.0), radius, k.t.control);
        }
        glyph(ui.painter(), k, cell.center(), group.sign, 14.0, color);
        resp.on_hover_text(group.title);
    }
}

fn nothing(ui: &Ui, k: &Look, area: Rect, text: &str) {
    let center = egui::Align2::CENTER_CENTER;
    ui.painter().text(area.center(), center, text, k.font(), k.t.text_dim);
}

/// Moves the day sideways: by the wheel, and to a time that was chosen
/// elsewhere.
fn scroll(ui: &Ui, st: &mut State, bar: &DayBar, now: Option<usize>, wide: f32, sight: egui::Rangef, furthest: f32) {
    let shown = st.doc.daytime().map(str::to_owned);
    let tab = &mut st.daytime_tab;
    if tab.seen != shown {
        tab.seen = shown;
        let all = Rect::from_min_size(Pos2::ZERO, Vec2::new(wide, 1.0));
        let span = bar.spans.iter().find(|s| Some(s.time) == now);
        if let Some(place) = span.map(|s| bar.place(all, s)) {
            let (least, most) = (place.right() - sight.span(), place.left());
            if tab.across < least || tab.across > most {
                tab.toward = Some(place.center().x - sight.span() / 2.0);
            }
        }
    }
    if ui.rect_contains_pointer(Rect::from_x_y_ranges(sight, ui.max_rect().y_range())) {
        let moved = ui.input(|i| i.smooth_scroll_delta().x);
        if moved != 0.0 {
            tab.across -= moved;
            tab.toward = None;
        }
    }
    if let Some(toward) = tab.toward.map(|t| t.clamp(0.0, furthest)) {
        let part = 1.0 - (-18.0 * ui.input(|i| i.stable_dt).min(0.1)).exp();
        tab.across += (toward - tab.across) * part;
        if (toward - tab.across).abs() < 0.5 {
            tab.across = toward;
            tab.toward = None;
        }
        ui.ctx().request_repaint();
    }
    tab.across = tab.across.clamp(0.0, furthest);
}

fn scroll_bar(ui: &mut Ui, st: &mut State, line: Rect, wide: f32) {
    let mut child = ui.new_child(UiBuilder::new().max_rect(line));
    // It is seen without the pointer on it: nothing else tells of more.
    let bar = &mut child.spacing_mut().scroll;
    bar.dormant_handle_opacity = 0.5;
    bar.floating_width = 5.0;
    let shown = ScrollArea::horizontal()
        .id_salt("across")
        .scroll_bar_visibility(ScrollBarVisibility::AlwaysVisible)
        .horizontal_scroll_offset(st.daytime_tab.across)
        .show(&mut child, |ui| ui.allocate_space(Vec2::new(wide, 1.0)));
    let across = shown.state.offset.x;
    if (across - st.daytime_tab.across).abs() > 0.5 {
        st.daytime_tab.across = across;
        st.daytime_tab.toward = None;
    }
}

fn rows(ui: &mut Ui, k: &Look, st: &mut State, day: &Day, body: Rect, changes: Vec<Over>) {
    let mut child = ui.new_child(UiBuilder::new().max_rect(body));
    child.spacing_mut().item_spacing = Vec2::ZERO;
    ScrollArea::vertical()
        .id_salt("values")
        .auto_shrink(false)
        .show(&mut child, |ui| {
            for (id, values) in changes {
                let Some(object) = st.doc.scene().get(id).cloned() else {
                    continue;
                };
                if !object_row(ui, k, st, day, &object) {
                    continue;
                }
                for (name, values) in values {
                    let row = Row::new(st, &object, name);
                    value_row(ui, k, st, day, &row, &values);
                }
            }
        });
}

/// The line of an object. Returns whether its values are shown.
fn object_row(ui: &mut Ui, k: &Look, st: &mut State, day: &Day, object: &crate::scene::Object) -> bool {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), HEAD), Sense::click());
    let names = rect.with_max_x(day.sight.min - 1.0);
    let y = rect.center().y;
    let fold = Rect::from_center_size(Pos2::new(rect.left() + 14.0, y), Vec2::splat(20.0));
    let folding = ui.interact(fold, resp.id.with("fold"), Sense::click());
    let folded = &mut st.daytime_tab.folded;
    if folding.clicked() || resp.double_clicked() {
        let open = folded.remove(&object.id);
        if !open {
            folded.insert(object.id);
        }
    }
    let open = !folded.contains(&object.id);
    if resp.clicked() {
        st.doc.selected = Some(object.id);
    }
    let on = st.doc.selected == Some(object.id);
    let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
    let p = ui.painter();
    p.rect_filled(rect, 0.0, k.t.header);
    day.tint(ui, k, rect);
    p.rect_filled(names, 0.0, k.t.row_hover.gamma_multiply(lit));
    if on {
        p.rect_filled(names, 0.0, k.t.select_soft);
    }
    let sign = if open { icon::CARET_DOWN } else { icon::CARET_RIGHT };
    let color = if folding.hovered() {
        k.t.text_bright
    } else {
        k.t.text_dim
    };
    glyph(p, k, fold.center(), sign, 11.0, color);
    let at = Pos2::new(rect.left() + 34.0, y);
    glyph(p, k, at, object.content.glyph(), 14.0, object.kind().color());
    let words = Pos2::new(rect.left() + 48.0, y);
    let room = names.right() - words.x - 8.0;
    elided_text(p, words, &object.name, k.font(), k.t.text_bright, room);
    hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.divider);
    open
}

fn value_row(ui: &mut Ui, k: &Look, st: &mut State, day: &Day, row: &Row, values: &[At]) {
    let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), ROW), Sense::click());
    let asked = st.daytime_tab.row == Some((row.object, row.name));
    let glow = resp.id.with("asked");
    if asked {
        ui.scroll_to_rect(rect, Some(Align::Center));
        widgets::eased_jump(ui.ctx(), glow, 1.0);
    }
    if !ui.is_rect_visible(rect) {
        return;
    }
    let names = rect.with_max_x(day.sight.min - 1.0);
    let glow = widgets::eased(ui.ctx(), glow, 0.0, 1.2);
    let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
    let p = ui.painter();
    p.rect_filled(names, 0.0, k.t.row_hover.gamma_multiply(lit));
    p.rect_filled(names, 0.0, k.t.select_soft.gamma_multiply(glow));
    hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, k.t.divider);
    if resp.clicked() {
        st.doc.selected = Some(row.object);
    }
    let y = rect.center().y;
    let right = names.right() - TAKE_OUT;
    let field = Rect::from_center_size(Pos2::new(right - FIELD / 2.0, y), Vec2::new(FIELD, k.field()));
    let words = Pos2::new(rect.left() + 34.0, y);
    let room = field.left() - words.x - 8.0;
    elided_text(p, words, row.name, k.font(), k.t.text, room);

    let place = row.place(st);
    let clip = day.clip(ui, rect);
    let category = st.daytime_tab.view;
    let only_now = st.doc.times.only_now;
    for piece in &day.pieces(rect, values, place) {
        let slot = piece.place.shrink2(Vec2::new(1.0, 3.0));
        let over = ui.interact(slot.intersect(clip), resp.id.with(piece.id), Sense::click());
        let at = &values[piece.value];
        let block = Block {
            row,
            shown: row.at(at, place).0,
            set: piece.source != Source::Below,
            own: at.set[1] && place == Set::Here && !row.light,
            off: row.off(at, place),
            // What the field at the left edits.
            on: match piece.source {
                Source::AllDay => !only_now,
                _ => piece.on && (category == Category::Time || only_now),
            },
        };
        block.paint(ui, k, &over, slot, clip);
        let under = over.interact_pointer_pos().or(over.hover_pos());
        let time = under.and_then(|pos| day.at(rect, pos));
        if over.clicked() {
            if let Some(time) = time {
                st.doc.times.show_at(category, &day.bar.times[time].name);
            }
            if piece.source != Source::Below && category != Category::Time {
                st.doc.times.only_now = piece.source == Source::Own;
            }
        }
        let time = time.map_or("", |i| &day.bar.times[i].name);
        let when = if piece.source == Source::AllDay {
            "All day"
        } else {
            time
        };
        over.on_hover_text_at_pointer(format!("{when}  {}", block.words()));
    }
    let edited = match category {
        Category::Time => day.now,
        _ if only_now => Some(day.now.map_or(0, |i| i + 1)),
        _ => Some(0),
    };
    if let Some(edited) = edited {
        row.field(ui, k, st, day.slots[edited], &values[edited], field);
    }
}

/// Where a block stands, and whose value it has.
struct Piece {
    place: Rect,
    id: usize,
    value: usize,
    source: Source,
    /// Whether the time that shows is in it.
    on: bool,
}

/// How a value is drawn.
struct Block<'a> {
    row: &'a Row,
    shown: Shown,
    /// Whether the time sets it, or it is as below.
    set: bool,
    /// Whether the open scene has its own.
    own: bool,
    off: bool,
    on: bool,
}

impl Block<'_> {
    fn words(&self) -> String {
        match self.off {
            true => "Off".to_owned(),
            false => words(self.row.kind, self.shown),
        }
    }

    fn paint(&self, ui: &Ui, k: &Look, over: &Response, rect: Rect, clip: Rect) {
        let p = ui.painter().with_clip_rect(clip);
        let lit = ui.ctx().animate_bool_with_time(over.id, over.hovered(), 0.12);
        let mut color = if self.set { k.t.text } else { k.t.text_dim };
        let edge = match self.on {
            true => k.t.select,
            false => k.t.border.lerp_to_gamma(k.t.text_dim, lit),
        };
        let mut left = rect.left() + 7.0;
        let y = rect.center().y;
        match self.shown {
            Shown::Colour(Some(value)) => {
                let [r, g, b] = widgets::to_bytes(value);
                let value = Color32::from_rgb(r, g, b);
                if self.set {
                    widgets::boxed(&p, rect, 2.0, value, if self.on { edge } else { value });
                    color = ink(value);
                } else {
                    let size = Vec2::new(16.0, rect.height() - 10.0);
                    let swatch = Rect::from_center_size(Pos2::new(left + 8.0, y), size);
                    p.rect_filled(swatch.intersect(rect), 2.0, value.gamma_multiply(0.6));
                    left += 22.0;
                }
            }
            _ if self.set => widgets::boxed(&p, rect, 2.0, k.t.input, edge),
            _ => {}
        }
        if !self.set {
            p.rect_filled(rect, 2.0, k.t.row_hover.gamma_multiply(lit));
        }
        if let (Shown::Choice(light), true) = (self.shown, self.row.kind.is_map_light()) {
            let (sign, tint) = light_sign(light);
            let tint = tint.gamma_multiply(if self.set { 1.0 } else { 0.5 });
            glyph(
                &p.with_clip_rect(clip.intersect(rect)),
                k,
                Pos2::new(left + 7.0, y),
                sign,
                14.0,
                tint,
            );
            left += 20.0;
        }
        // What a slot scrolled half away holds stays in sight.
        let left = left.max(clip.left() + left - rect.left());
        let text = self.words();
        let sign = if self.own { 18.0 } else { 0.0 };
        let room = rect.right() - left - 5.0 - sign;
        let end = elided_text(&p, Pos2::new(left, y), &text, k.font(), color, room).right();
        if self.own && room > 0.0 {
            let tint = match self.shown {
                Shown::Colour(Some(_)) => color,
                _ => k.t.select_bright,
            };
            glyph(&p, k, Pos2::new(end + 12.0, y), OWN, 13.0, tint);
        }
    }
}
