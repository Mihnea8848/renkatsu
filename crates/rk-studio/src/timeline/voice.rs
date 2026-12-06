// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A character's Voice row: the line picker that chooses a line of her
//! personality by category or search, tries it and places it, the row's
//! repeat mode, and the lines' names over their keys.

use super::{time::Span, Row};
use crate::scene::ObjectId;
use crate::sequence::VOICE;
use crate::state::{Look, State};
use crate::voices::{Picker, Target};
use crate::widgets::{self, glyph};
use egui::{Align2, Id, Pos2, Rect, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;
use rk_chara::voices::{category_label, Repeat, VoiceLine};

/// The picker's width, its lists' height and its categories' width.
const WIDTH: f32 = 620.0;
const LISTS: f32 = 300.0;
const CATEGORIES: f32 = 230.0;
/// The room the picker leaves between itself and its row.
const GAP: f32 = 4.0;

/// Opens the line picker for a character beside her Voice row, `row` on
/// the screen, its left edge at `at`: on the line keyed there for
/// `Change`, else on the line last chosen.
pub fn open(st: &mut State, ctx: &egui::Context, object: ObjectId, target: Target, at: Pos2, row: Rect) {
    let mut chosen = st.voices.browse.get(&object).map(|e| (e.category, e.number));
    if let Target::Change(frame) = target {
        let keyed = key_at(st, object, frame);
        if let Some(line) = keyed.and_then(|k| st.voices.library_ref()?.by_clip(&k.clip_ref()).cloned()) {
            chosen = Some((line.category, line.number));
            st.voices.browse.insert(
                object,
                crate::scene::VoiceEntry {
                    group: line.group,
                    category: line.category,
                    number: line.number,
                },
            );
        }
    }
    st.voices.picker = Some(Picker {
        object,
        target,
        category: chosen.map(|c| c.0),
        line: chosen.map(|c| c.1),
        search: String::new(),
        searched: String::new(),
        at,
        row,
        opened: ctx.cumulative_pass_nr(),
        rect: None,
        reveal: true,
    });
}

/// Where the picker of `size` goes for its `row`, within `bounds`: its
/// left edge at `x` as far as it fits, under the row when there is room
/// there, else over it; when neither has room, on the side with more,
/// as far from the row as the bounds let it.
pub fn placement(size: Vec2, x: f32, row: Rect, bounds: Rect) -> Pos2 {
    let x = x.min(bounds.right() - size.x).max(bounds.left());
    let below = row.bottom() + GAP;
    let above = row.top() - GAP - size.y;
    let y = if below + size.y <= bounds.bottom() {
        below
    } else if above >= bounds.top() {
        above
    } else if bounds.bottom() - row.bottom() >= row.top() - bounds.top() {
        (bounds.bottom() - size.y).max(bounds.top())
    } else {
        bounds.top()
    };
    Pos2::new(x, y)
}

/// The line keyed on a character's frame.
pub fn key_at(st: &State, object: ObjectId, frame: i32) -> Option<crate::sequence::VoiceKey> {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    sequence
        .track(object)?
        .voice
        .iter()
        .find(|k| super::frame_of(k.time, fps) == frame)
        .cloned()
}

/// The one voice key of a character that is selected, by its frame.
pub fn selected_key(st: &State, object: ObjectId) -> Option<i32> {
    let mut keys = st
        .anim
        .selected
        .iter()
        .filter(|(o, name, _)| *o == object && name == VOICE);
    match (keys.next(), keys.next()) {
        (Some(key), None) => Some(key.2),
        _ => None,
    }
}

/// The name of a keyed line: its number and English, or its clip's name
/// while the library does not have it.
pub fn key_label(st: &State, key: &crate::sequence::VoiceKey) -> String {
    st.voices
        .library_ref()
        .and_then(|l| l.by_clip(&key.clip_ref()))
        .map_or_else(|| key.clip.clone(), VoiceLine::label)
}

/// What a repeat mode is called.
fn repeat_name(repeat: Repeat) -> &'static str {
    match repeat {
        Repeat::None => "Off",
        Repeat::All => "All",
        Repeat::One => "One",
    }
}

/// The repeat modes in the order a click goes through them.
const REPEATS: [Repeat; 3] = [Repeat::None, Repeat::All, Repeat::One];

/// The Voice row's buttons at its right end: add a line after the last,
/// and the row's repeat mode. Gives whether one was clicked. `cell` is
/// the row's name cell.
pub fn row_buttons(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    row: &Row,
    cell: Rect,
    id: Id,
    slot: impl Fn(usize) -> Rect,
) -> bool {
    let mut handled = false;
    let add = slot(0);
    if super::row_button(ui, k, add, id.with("add line"), icon::PLUS, false, "Add line at end") {
        let ctx = ui.ctx().clone();
        open(
            st,
            &ctx,
            row.object,
            Target::Next,
            Pos2::new(add.left(), cell.bottom()),
            cell,
        );
        handled = true;
    }
    let repeat = crate::voices::repeat_of(st, row.object);
    let mark = if repeat == Repeat::One {
        icon::REPEAT_ONCE
    } else {
        icon::REPEAT
    };
    let tip = format!("Repeat: {}", repeat_name(repeat));
    if super::row_button(ui, k, slot(1), id.with("repeat"), mark, repeat != Repeat::None, &tip) {
        let at = REPEATS.iter().position(|r| *r == repeat).unwrap_or(0);
        crate::voices::set_repeat(st, row.object, REPEATS[(at + 1) % REPEATS.len()]);
        handled = true;
    }
    handled
}

/// The Voice row's menu: adding a line at the end or at the playhead,
/// changing the selected one or the one under the playhead, the repeat
/// mode, the Voice section of Properties and deleting the lines. `cell`
/// is the row's name cell.
pub fn row_items(ui: &mut Ui, k: &Look, st: &mut State, object: ObjectId, cell: Rect) {
    let at = ui.ctx().input(|i| i.pointer.latest_pos()).unwrap_or_default();
    let at = Pos2::new(at.x, cell.bottom());
    let ctx = ui.ctx().clone();
    if widgets::menu_item(ui, k, icon::PLUS, "Add line at end", "", true) {
        open(st, &ctx, object, Target::Next, at, cell);
    }
    if widgets::menu_item(ui, k, icon::PLUS, "Add line at playhead", "", true) {
        let here = super::now(st).round() as i32;
        open(st, &ctx, object, Target::At(here), at, cell);
    }
    let target = selected_key(st, object).or_else(|| crate::voices::line_at_playhead(st, object));
    if widgets::menu_item(ui, k, icon::SWAP, "Change line", "", target.is_some()) {
        if let Some(frame) = target {
            open(st, &ctx, object, Target::Change(frame), at, cell);
        }
    }
    let repeat = crate::voices::repeat_of(st, object);
    widgets::menu_sub(ui, k, icon::REPEAT, "Repeat", |ui| {
        for mode in REPEATS {
            if widgets::check_item(ui, k, repeat == mode, repeat_name(mode), "").clicked() {
                crate::voices::set_repeat(st, object, mode);
                ui.close();
            }
        }
    });
    if widgets::menu_item(ui, k, icon::SLIDERS_HORIZONTAL, "Voice settings", "", true) {
        st.doc.selected = Some(object);
        st.property_tab = 1;
        st.property_search.clear();
        st.show_section = Some(crate::properties::VOICE_SECTION);
    }
    ui.separator();
    let any = st
        .doc
        .scene()
        .sequence
        .track(object)
        .is_some_and(|t| !t.voice.is_empty());
    if widgets::menu_item(ui, k, icon::TRASH, "Delete all lines", "", any) {
        let mut sequence = st.doc.scene().sequence.clone();
        if let Some(track) = sequence.tracks.iter_mut().find(|t| t.object == object) {
            track.voice.clear();
        }
        st.anim.selected.retain(|key| !(key.0 == object && key.1 == VOICE));
        st.doc.edit_sequence(sequence, false);
    }
}

/// Why a character cannot try a line now, if she cannot.
pub fn try_blocked(st: &State, object: ObjectId) -> Option<&'static str> {
    if !st.doc.scene().sound.play {
        Some("Scene sounds are off")
    } else if st.live.as_ref().and_then(|l| l.built(object)).is_none() {
        Some("Not loaded yet")
    } else {
        None
    }
}

/// The lines' full names on hover over their keys in the Voice rows, and
/// the sounds' names over their ticks in the Sound rows.
pub fn tips(ui: &mut Ui, st: &State, span: &Span, lanes: &[(Rect, &Row)], reach: f32) {
    let fps = span.fps.max(1.0);
    let tip = |ui: &mut Ui, rect: &Rect, x: f32, id: Id, text: &str| {
        let at = Rect::from_center_size(Pos2::new(x, rect.center().y), Vec2::new(reach * 2.0, rect.height()));
        if rect.intersects(at) {
            ui.interact(at, id, Sense::hover()).on_hover_text(text);
        }
    };
    for (rect, row) in lanes {
        match row.kind {
            super::Kind::Voice => {
                let Some(track) = st.doc.scene().sequence.track(row.object) else {
                    continue;
                };
                for key in &track.voice {
                    let id = ui.id().with(("voice tip", row.object.0, key.clip.as_str()));
                    tip(ui, rect, span.x(key.time * fps), id, &key_label(st, key));
                }
            }
            super::Kind::Sound => {
                let end = span.frames as f32 / fps;
                for (n, (time, name)) in super::sheet::sound_marks(st, row.object, end).iter().enumerate() {
                    let x = span.x(time * fps).round() + 0.5;
                    if x < rect.left() - reach || x > rect.right() + reach {
                        continue;
                    }
                    tip(ui, rect, x, ui.id().with(("sound tip", row.object.0, n)), name);
                }
            }
            _ => {}
        }
    }
}

/// A row of the picker's lists: a name, a dim word after it and a dim
/// one at its right, filled while chosen or under the pointer.
fn list_row(ui: &mut Ui, k: &Look, text: &str, after: &str, right: &str, on: bool, id: Id) -> (Rect, egui::Response) {
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row), Sense::hover());
    let resp = ui.interact(rect, id, Sense::click());
    if on || resp.hovered() {
        ui.painter()
            .rect_filled(rect, k.radius(), if on { k.t.select } else { k.t.hover });
    }
    let (color, dim) = if on {
        (k.t.text_bright, k.t.text)
    } else {
        (k.t.text, k.t.text_dim)
    };
    let p = ui.painter();
    // The right end leaves room for a play mark.
    let mut end = rect.right() - rect.height() - 4.0;
    if !right.is_empty() {
        let at = p.text(
            Pos2::new(end, rect.center().y),
            Align2::RIGHT_CENTER,
            right,
            k.small(),
            dim,
        );
        end = at.left() - 8.0;
    }
    let names = p.with_clip_rect(Rect::from_min_max(rect.min, Pos2::new(end, rect.bottom())).shrink(1.0));
    let name = names.text(
        Pos2::new(rect.left() + 8.0, rect.center().y),
        Align2::LEFT_CENTER,
        text,
        k.font(),
        color,
    );
    if !after.is_empty() {
        names.text(
            Pos2::new(name.right() + 8.0, rect.center().y),
            Align2::LEFT_CENTER,
            after,
            k.small(),
            dim,
        );
    }
    (rect, resp)
}

/// A line's length as the picker shows it.
fn length_text(seconds: Option<f32>) -> String {
    seconds.map_or_else(String::new, |s| format!("{s:.1} s"))
}

/// What the picker's place button says for where the line goes.
fn place_name(target: Target) -> String {
    match target {
        Target::Next => "Add at end".to_owned(),
        Target::At(frame) => format!("Add at {frame}"),
        Target::Change(_) => "Change".to_owned(),
    }
}

/// Whether a line is the one the picker has chosen.
fn is_chosen(pk: &Picker, line: &VoiceLine) -> bool {
    pk.category == Some(line.category) && pk.line == Some(line.number)
}

/// A search that changed the list chooses its first line, unless the
/// chosen one is still in it, and shows it.
fn follow_search(pk: &mut Picker, shown: &[&VoiceLine]) {
    if pk.search == pk.searched {
        return;
    }
    pk.searched = pk.search.clone();
    if !shown.iter().any(|l| is_chosen(pk, l)) {
        if let Some(first) = shown.first() {
            pk.category = Some(first.category);
            pk.line = Some(first.number);
        }
    }
    pk.reveal = true;
}

/// Up (`down` false) or Down to the line before or after the chosen one,
/// among those that show.
fn step(pk: &mut Picker, shown: &[&VoiceLine], down: bool) {
    let at = shown.iter().position(|l| is_chosen(pk, l));
    let next = match (at, down) {
        (None, _) => 0,
        (Some(i), true) => (i + 1).min(shown.len().saturating_sub(1)),
        (Some(i), false) => i.saturating_sub(1),
    };
    if let Some(line) = shown.get(next) {
        pk.category = Some(line.category);
        pk.line = Some(line.number);
        pk.reveal = true;
    }
}

/// Draws the line picker while it is open: a search and the personality,
/// the categories of the personality beside their lines (each with its
/// length, and its category while searching), a line tried from its play
/// mark or Try, and the line chosen placed by Add (Change for a keyed
/// one), a double click or Enter; it stays open for the next. Up and
/// Down move through the lines; Escape closes it, as a press outside it
/// does (`voices::swallow_outside`). It keeps clear of its row and of
/// the status bar.
pub fn picker(ctx: &egui::Context, k: &Look, st: &mut State) {
    let Some(mut pk) = st.voices.picker.clone() else {
        return;
    };
    let library = crate::voices::library(st).filter(|l| !l.is_empty());
    let group = library
        .as_ref()
        .filter(|_| st.doc.scene().get(pk.object).is_some())
        .and_then(|l| crate::voices::group(st, pk.object, l));
    let (Some(library), Some(group)) = (library, group) else {
        st.voices.picker = None;
        return;
    };
    let groups: Vec<(i32, String)> = library
        .groups
        .iter()
        .filter(|(g, _)| library.categories(**g).next().is_some())
        .map(|(g, n)| (*g, crate::voices::group_name(*g, n)))
        .collect();
    let personality = crate::voices::personality(st, pk.object);
    let categories: Vec<(i32, String)> = library.categories(group).map(|(c, n)| (c, category_label(n))).collect();
    if !categories.iter().any(|(c, _)| Some(*c) == pk.category) {
        pk.category = categories.first().map(|c| c.0);
        pk.line = None;
    }
    // A line is always chosen: the category's first, until another is.
    let has_line = pk
        .category
        .zip(pk.line)
        .is_some_and(|(c, n)| library.line(group, c, n).is_some());
    if !has_line {
        pk.line = pk
            .category
            .and_then(|c| library.lines(group, c).next())
            .map(|l| l.number);
    }
    let wanted = pk.search.trim().to_lowercase();
    let shown: Vec<&VoiceLine> = if wanted.is_empty() {
        pk.category
            .map(|c| library.lines(group, c).collect())
            .unwrap_or_default()
    } else {
        categories
            .iter()
            .flat_map(|(c, _)| library.lines(group, *c))
            .filter(|l| l.label().to_lowercase().contains(&wanted) || l.text.to_lowercase().contains(&wanted))
            .collect()
    };
    follow_search(&mut pk, &shown);
    // Up and Down move through the lines, Enter places the chosen one;
    // taken before the search field sees them.
    let (up, down, enter) = ctx.input_mut(|i| {
        (
            i.consume_key(egui::Modifiers::NONE, egui::Key::ArrowUp),
            i.consume_key(egui::Modifiers::NONE, egui::Key::ArrowDown),
            i.consume_key(egui::Modifiers::NONE, egui::Key::Enter),
        )
    });
    if up || down {
        step(&mut pk, &shown, down);
    }
    // Only a line that shows can be placed or tried.
    let chosen = shown.iter().find(|l| is_chosen(&pk, l)).map(|l| (*l).clone());
    let blocked = try_blocked(st, pk.object);
    let mut try_line: Option<VoiceLine> = None;
    let mut place: Option<VoiceLine> = enter.then(|| chosen.clone()).flatten();
    let mut new_personality: Option<i64> = None;
    let first_pass = ctx.cumulative_pass_nr() <= pk.opened + 1;
    let id = Id::new("voice line picker");
    // Clear of its row and of the status bar.
    let size = ctx
        .memory(|m| m.area_rect(id))
        .map_or(Vec2::new(WIDTH + 12.0, LISTS + 2.0 * k.field() + 36.0), |r| r.size());
    let screen = ctx.content_rect();
    let bounds = screen.with_max_y(screen.bottom() - k.d.status_height);
    let pos = placement(size, pk.at.x, pk.row, bounds);
    let menus_open = egui::Popup::is_any_open(ctx);
    let shown_area = egui::Area::new(id)
        .order(egui::Order::Foreground)
        .fixed_pos(pos)
        .constrain(false)
        .show(ctx, |ui| {
            egui::Frame::popup(ui.style()).show(ui, |ui| {
                ui.set_width(WIDTH);
                ui.spacing_mut().item_spacing.y = 6.0;
                let combo_w = CATEGORIES;
                let (head, _) = ui.allocate_exact_size(Vec2::new(WIDTH, k.field()), Sense::hover());
                let search_rect = Rect::from_min_size(head.min, Vec2::new(WIDTH - combo_w - 6.0, head.height()));
                let combo = Rect::from_min_max(Pos2::new(head.right() - combo_w, head.top()), head.max);
                let mut field = ui.new_child(UiBuilder::new().max_rect(search_rect));
                let search = widgets::search(&mut field, k, &mut pk.search, "Search", search_rect.width());
                if first_pass || (!menus_open && !search.has_focus()) {
                    search.request_focus();
                }
                // The personality whose lines show; a male has none yet.
                let names: Vec<&str> = groups.iter().map(|(_, n)| n.as_str()).collect();
                let at = groups
                    .iter()
                    .position(|(g, _)| Some(i64::from(*g)) == personality)
                    .unwrap_or(usize::MAX);
                let mut picked = at;
                widgets::combo(ui, k, combo, id.with("personality"), &mut picked, &names);
                if picked != at {
                    new_personality = groups.get(picked).map(|(g, _)| i64::from(*g));
                }
                let (body, _) = ui.allocate_exact_size(Vec2::new(WIDTH, LISTS), Sense::hover());
                let left = Rect::from_min_size(body.min, Vec2::new(CATEGORIES, LISTS));
                let right = Rect::from_min_max(Pos2::new(left.right() + 6.0, body.top()), body.max);
                widgets::boxed(ui.painter(), left, k.radius(), k.t.input, k.t.border);
                widgets::boxed(ui.painter(), right, k.radius(), k.t.input, k.t.border);
                let mut child = ui.new_child(UiBuilder::new().max_rect(left.shrink(3.0)));
                egui::ScrollArea::vertical()
                    .id_salt(id.with("categories"))
                    .auto_shrink(false)
                    .show(&mut child, |ui| {
                        ui.spacing_mut().item_spacing.y = 0.0;
                        for (c, name) in &categories {
                            let on = wanted.is_empty() && pk.category == Some(*c);
                            if list_row(ui, k, name, "", "", on, id.with(("category", *c))).1.clicked() {
                                pk.category = Some(*c);
                                pk.line = library.lines(group, *c).next().map(|l| l.number);
                                pk.search.clear();
                                pk.searched.clear();
                            }
                        }
                    });
                let mut child = ui.new_child(UiBuilder::new().max_rect(right.shrink(3.0)));
                egui::ScrollArea::vertical()
                    .id_salt(id.with(("lines", pk.category.filter(|_| wanted.is_empty()))))
                    .auto_shrink(false)
                    .show(&mut child, |ui| {
                        ui.spacing_mut().item_spacing.y = 0.0;
                        if shown.is_empty() {
                            ui.add_space(6.0);
                            ui.label(egui::RichText::new("No lines").color(k.t.text_dim));
                        }
                        for line in &shown {
                            let on = is_chosen(&pk, line);
                            let label = line.label();
                            let row_id = id.with(("line", line.category, line.number));
                            // Its category while searching, and its length.
                            let category = if wanted.is_empty() {
                                ""
                            } else {
                                categories
                                    .iter()
                                    .find(|(c, _)| *c == line.category)
                                    .map_or("", |(_, n)| n.as_str())
                            };
                            let next = Rect::from_min_size(ui.cursor().min, Vec2::new(ui.available_width(), k.d.row));
                            let seen = ui.is_rect_visible(next);
                            let length = if seen {
                                length_text(crate::voices::line_seconds(st, pk.object, &line.clip_ref()))
                            } else {
                                String::new()
                            };
                            let (rect, resp) = list_row(ui, k, &label, category, &length, on, row_id);
                            if on && pk.reveal {
                                ui.scroll_to_rect(rect, Some(egui::Align::Center));
                            }
                            // Its play mark, under the pointer or while chosen.
                            let mark = Rect::from_center_size(
                                Pos2::new(rect.right() - rect.height() / 2.0, rect.center().y),
                                Vec2::splat(rect.height()),
                            );
                            let play = ui
                                .interact(mark, row_id.with("try"), Sense::click())
                                .on_hover_text(blocked.unwrap_or("Try"));
                            if on || resp.hovered() || play.hovered() {
                                let tint = match (blocked.is_none(), play.hovered()) {
                                    (false, _) => k.t.text_dim,
                                    (true, true) => k.t.text_bright,
                                    (true, false) => k.t.text,
                                };
                                if blocked.is_none() && play.hovered() {
                                    ui.painter().rect_filled(mark.shrink(2.0), k.radius(), k.t.control);
                                }
                                glyph(ui.painter(), k, mark.center(), icon::PLAY, 12.0, tint);
                            }
                            let wide = ui.painter().layout_no_wrap(label.clone(), k.font(), k.t.text).size().x
                                > rect.width() - rect.height() - 60.0;
                            if wide && !play.hovered() {
                                resp.clone().on_hover_text(&label);
                            }
                            let pick = resp.clicked() || resp.double_clicked() || play.clicked();
                            if pick {
                                pk.category = Some(line.category);
                                pk.line = Some(line.number);
                            }
                            if play.clicked() && blocked.is_none() {
                                try_line = Some((*line).clone());
                            }
                            if resp.double_clicked() {
                                place = Some((*line).clone());
                            }
                        }
                    });
                let (foot, _) = ui.allocate_exact_size(Vec2::new(WIDTH, k.field()), Sense::hover());
                let w = 120.0;
                let put = Rect::from_min_size(Pos2::new(foot.right() - w, foot.top()), Vec2::new(w, foot.height()));
                let test =
                    Rect::from_min_size(Pos2::new(put.left() - 4.0 - w, foot.top()), Vec2::new(w, foot.height()));
                let ready = chosen.is_some();
                let can_try = ready && blocked.is_none();
                let tried = widgets::action_button(ui, k, test, id.with("try"), Some(icon::PLAY), "Try", can_try);
                if let Some(why) = blocked {
                    tried.clone().on_hover_text(why);
                }
                if tried.clicked() && can_try {
                    try_line = chosen.clone();
                }
                let mark = match pk.target {
                    Target::Change(_) => icon::SWAP,
                    _ => icon::PLUS,
                };
                let name = place_name(pk.target);
                if widgets::action_button(ui, k, put, id.with("place"), Some(mark), &name, ready).clicked() {
                    place = chosen.clone();
                }
            });
        });
    pk.reveal = false;
    pk.rect = Some(shown_area.response.rect);
    if let Some(line) = try_line {
        crate::voices::try_line(st, pk.object, &line.clip_ref());
    }
    if let Some(p) = new_personality {
        crate::voices::set_personality(st, pk.object, p);
        pk.category = None;
        pk.line = None;
        pk.search.clear();
        pk.searched.clear();
    }
    if let Some(line) = place {
        let frame = crate::voices::place(st, pk.object, &line, pk.target);
        // It stays open for the next line: at the end, or in place of the
        // one just put on a frame.
        if let Target::At(_) = pk.target {
            pk.target = Target::Change(frame);
        }
    }
    let close = ctx.input(|i| i.key_pressed(egui::Key::Escape));
    st.voices.picker = if close { None } else { Some(pk) };
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_picker_keeps_clear_of_its_row_and_of_the_status_bar() {
        let bounds = Rect::from_min_max(Pos2::new(0.0, 0.0), Pos2::new(1600.0, 970.0));
        let size = Vec2::new(632.0, 380.0);
        // Room below a row high up: under it.
        let high = Rect::from_min_max(Pos2::new(0.0, 300.0), Pos2::new(270.0, 330.0));
        assert_eq!(placement(size, 100.0, high, bounds), Pos2::new(100.0, 334.0));
        // No room below a row near the bottom: over it, its foot clear.
        let low = Rect::from_min_max(Pos2::new(0.0, 704.0), Pos2::new(270.0, 734.0));
        let at = placement(size, 100.0, low, bounds);
        assert_eq!(at.y + size.y, 700.0);
        assert!(at.y + size.y <= low.top());
        // Never past the right edge, nor the bottom bound.
        let at = placement(size, 1500.0, high, bounds);
        assert_eq!(at.x, 1600.0 - 632.0);
        assert!(placement(size, 0.0, high, bounds).y + size.y <= bounds.bottom());
        // Room on neither side: the side with more, inside the bounds.
        let small = Rect::from_min_max(Pos2::new(0.0, 0.0), Pos2::new(800.0, 500.0));
        let middle = Rect::from_min_max(Pos2::new(0.0, 300.0), Pos2::new(270.0, 330.0));
        assert_eq!(placement(size, 0.0, middle, small).y, 0.0);
        let upper = Rect::from_min_max(Pos2::new(0.0, 100.0), Pos2::new(270.0, 130.0));
        assert_eq!(placement(size, 0.0, upper, small).y, 120.0);
    }

    fn line(category: i32, number: i32) -> VoiceLine {
        VoiceLine {
            group: 0,
            category,
            number,
            text: String::new(),
            bundle: String::new(),
            clip: format!("c{category}_{number}"),
        }
    }

    #[test]
    fn a_search_chooses_its_first_line_and_the_keys_move_through_it() {
        let mut pk = Picker {
            object: ObjectId(1),
            target: Target::Next,
            category: Some(0),
            line: Some(0),
            search: "kiss".to_owned(),
            searched: String::new(),
            at: Pos2::ZERO,
            row: Rect::NOTHING,
            opened: 0,
            rect: None,
            reveal: false,
        };
        let (a, b, c) = (line(2, 4), line(2, 7), line(5, 1));
        let shown = [&a, &b, &c];
        // General #1 is not among the results: the first result is chosen.
        follow_search(&mut pk, &shown);
        assert_eq!((pk.category, pk.line), (Some(2), Some(4)));
        assert!(pk.reveal);
        // Down and Up move among the results, and stop at their ends.
        step(&mut pk, &shown, true);
        step(&mut pk, &shown, true);
        step(&mut pk, &shown, true);
        assert_eq!((pk.category, pk.line), (Some(5), Some(1)));
        step(&mut pk, &shown, false);
        assert_eq!((pk.category, pk.line), (Some(2), Some(7)));
        // A longer search that keeps the chosen line keeps it.
        pk.search = "kiss m".to_owned();
        follow_search(&mut pk, &[&a, &b]);
        assert_eq!((pk.category, pk.line), (Some(2), Some(7)));
        // One that drops it chooses its own first.
        pk.search = "kiss me".to_owned();
        follow_search(&mut pk, &[&c]);
        assert!(is_chosen(&pk, &c));
    }

    #[test]
    fn the_place_button_says_where_the_line_goes() {
        assert_eq!(place_name(Target::Next), "Add at end");
        assert_eq!(place_name(Target::At(295)), "Add at 295");
        assert_eq!(place_name(Target::Change(30)), "Change");
        assert_eq!(length_text(Some(5.04)), "5.0 s");
        assert_eq!(length_text(None), "");
    }
}
