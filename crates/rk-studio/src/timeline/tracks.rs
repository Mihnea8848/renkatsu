// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Timeline panel: one bar with the transport, the frame, auto-key,
//! snapping, the onion skin, the loop range, the keys' tools, Focus and
//! the filter; under it the tracks beside their cards and keys, or beside
//! the selected keys' curves while the Graph switch is on; the zoom in
//! the corner by the ruler and the bar that scrolls along the bottom.
//! With a card open in depth (`depth`): the strip of her cards on top,
//! the card's own clock on the ruler with the pass stepper in its corner,
//! the card's rows, and the chosen bone's curves docked under them.

use super::time::{self, RULER};
use super::{cards, depth, graph, sheet, Cells, Kind, Row};
use crate::panels::toolbar;
use crate::scene::ObjectId;
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, hair_h, hair_v, icon_button};
use egui::{Align2, Id, Pos2, Rect, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

/// The list's width.
const NAMES: f32 = 270.0;
/// A key's half size.
const KEY: f32 = 6.5;

/// The least width the bar's search keeps; the bar's other parts give
/// way first.
const SEARCH_LEAST: f32 = 150.0;

/// How the bar fits a narrow panel: whether the End and fps captions
/// show, and whether the loop range, the scale and Graph switches and
/// Focus sit in the bar or in its ··· menu.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Fit {
    pub captions: bool,
    pub tools: bool,
}

/// How the bar fits `room` points left after the transport, the frame
/// and the switches, where the tools that may move take `tools`, the
/// captions `captions` and the rest of the right end `rest`.
pub fn fit(room: f32, tools: f32, captions: f32, rest: f32) -> Fit {
    let need = rest + SEARCH_LEAST;
    Fit {
        captions: room >= need + tools + captions,
        tools: room >= need + tools,
    }
}

/// Draws the panel.
pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    toolbar(ui, k, |ui| {
        time::transport(ui, k, st);
        time::frame_field(ui, k, st);
        time::gap(ui, k);
        time::switches(ui, k, st);
        let f = k.field();
        let space = ui.spacing().item_spacing.x;
        let divider = 9.0 + space;
        let range = time::range(st).map_or(0.0, |_| 2.0 * (40.0 + space));
        let tools = 3.0 * divider + 5.0 * (f + space) + range;
        let captions = ["End", "fps"]
            .iter()
            .map(|c| widgets::text_width(ui, c, k.font()) + 4.0 + space)
            .sum::<f32>();
        let rest = (52.0 + 40.0 + 2.0 * space) + divider + 2.0 * (f + space) + space + 8.0;
        let fits = fit(ui.available_width(), tools, captions, rest);
        if fits.tools {
            time::gap(ui, k);
            time::range_and_marker(ui, k, st);
            time::gap(ui, k);
            time::scale_switch(ui, k, st);
            if icon_button(ui, k, icon::CHART_LINE, st.anim.graph)
                .on_hover_text("Graph")
                .clicked()
            {
                st.anim.graph = !st.anim.graph;
            }
            time::gap(ui, k);
            if icon_button(ui, k, icon::SELECTION_FOREGROUND, st.anim.focus)
                .on_hover_text("Focus")
                .clicked()
            {
                st.anim.focus = !st.anim.focus;
            }
        }
        ui.add_space((ui.available_width() - 420.0).max(4.0));
        time::length_fields(ui, k, st, fits.captions);
        time::gap(ui, k);
        let room = (ui.available_width() - 2.0 * f - 8.0).max(60.0);
        time::filter(ui, k, st, room);
        super::more_menu(ui, k, st, !fits.tools);
    });
    super::voice::picker(ui.ctx(), k, st);
    super::sound::picker(ui.ctx(), k, st);
    super::cards::prune(st);
    depth::sync(st);
    keys(ui, st);
    let t = &k.t;
    let cells = Cells { row: k.d.row + 6.0 };
    let area = ui.available_rect_before_wrap();
    ui.allocate_rect(area, egui::Sense::hover());
    let p = ui.painter().with_clip_rect(area);
    hair_h(&p, area.left(), area.right(), area.top(), t.line);
    let split = area.left() + NAMES.min(area.width() * 0.45);
    // The bar that scrolls and zooms along the bottom; the rest above it.
    let bar = Rect::from_min_max(Pos2::new(area.left(), area.bottom() - time::SCROLL), area.max);
    let body = Rect::from_min_max(area.min, Pos2::new(area.right(), bar.top()));
    let id = ui.id().with("timeline");
    // A card open in depth: the strip of her cards slides in on top, and
    // out again when the scene comes back.
    let inside = st.anim.open.as_ref().map(|o| (o.object, o.card));
    let last = Id::new("rk timeline depth of");
    if let Some((object, _)) = inside {
        ui.data_mut(|d| d.insert_temp(last, object));
    }
    let depth_of: Option<crate::scene::ObjectId> = ui.data(|d| d.get_temp(last));
    let opened = widgets::eased_on(ui.ctx(), id.with("depth"), inside.is_some(), 0.2);
    let head = (depth::STRIP * opened).round();
    // What the rows show changed: they fade in.
    let shows = Id::new("rk timeline depth shows");
    let fade = id.with("depth fade");
    if ui.data(|d| d.get_temp::<Option<u32>>(shows)) != Some(inside.map(|(_, c)| c)) {
        ui.data_mut(|d| d.insert_temp(shows, inside.map(|(_, c)| c)));
        widgets::eased_jump(ui.ctx(), fade, 1.0);
    }
    let fade = widgets::eased(ui.ctx(), fade, 0.0, 0.22);
    let ruler = Rect::from_min_max(
        Pos2::new(split + 1.0, body.top() + 1.0 + head),
        Pos2::new(body.right(), body.top() + 1.0 + head + RULER),
    );
    let corner = Rect::from_min_max(Pos2::new(body.left(), ruler.top()), Pos2::new(split, ruler.bottom()));
    p.rect_filled(corner, 0.0, t.header);
    hair_h(&p, corner.left(), corner.right(), corner.bottom() - 1.0, t.divider);
    if let (Some(object), true) = (depth_of, head >= 1.0) {
        let top = body.top() + 1.0;
        let left = Rect::from_min_max(Pos2::new(body.left(), top), Pos2::new(split, top + head));
        let right = Rect::from_min_max(Pos2::new(split, top), Pos2::new(body.right(), top + head));
        depth::strip(ui, k, st, left, right, object, id.with("strip"));
    }
    let timed = Rect::from_min_max(ruler.min, body.max);
    let span = time::span(ui, st, timed);
    time::ruler(ui, k, st, &span, ruler, id.with("ruler"));
    // In a card the corner's right end steps through its passes.
    let stepper = widgets::eased_on(ui.ctx(), id.with("stepper"), st.anim.open.is_some(), 0.2);
    let zoom = Rect::from_min_max(
        corner.min,
        Pos2::new(corner.right() - (depth::STEPPER * stepper).round(), corner.bottom()),
    );
    time::zoom_corner(ui, k, st, &span, zoom, id.with("zoom"));
    if st.anim.open.is_some() {
        let at = Rect::from_min_max(Pos2::new(zoom.right(), corner.top()), corner.max);
        depth::stepper(ui, k, st, at, id.with("pass"));
    }
    time::scrollbar(ui, k, st, &span, bar, split, id.with("scroll"));
    super::sound::ease_rows(ui.ctx(), st, id);
    super::follow_selection(st);
    let rows = super::rows(st);
    let lens = depth::lens(st);
    // Rows fold and open with a glide.
    for row in &rows {
        if let Some(open) = row.open {
            let fold = row.fold();
            let shown = widgets::eased_on(ui.ctx(), id.with(("fold", fold.as_str())), open, 0.18);
            st.anim.folding.insert(fold, shown);
        }
    }
    let mut below = Rect::from_min_max(Pos2::new(body.left(), ruler.bottom()), body.max);
    let whole = below;
    if rows.is_empty() {
        p.text(below.center(), Align2::CENTER_CENTER, "No keys", k.font(), t.text_dim);
        hair_v(&p, split, body.top(), body.bottom(), t.divider);
        time::overlay(ui, k, st, &span, ruler, body.bottom());
        return;
    }
    // The object whose curves show: the selected one, or the first.
    let object = st
        .doc
        .selected
        .filter(|id| rows.iter().any(|r| r.object == *id))
        .or_else(|| rows.iter().map(|r| r.object).find(|o| st.doc.scene().get(*o).is_some()))
        .unwrap_or(rows[0].object);
    // Only the scene's sound, none of it used: the rows say so beneath.
    let bare = rows
        .iter()
        .all(|r| matches!(r.kind, Kind::SoundGroup | Kind::SoundLine));
    if bare && rows.len() == 1 {
        p.text(
            Pos2::new(
                below.center().x,
                below.top() + (below.height() + cells.height(&rows[0])) / 2.0,
            ),
            Align2::CENTER_CENTER,
            "No keys",
            k.font(),
            t.text_dim,
        );
    }
    let graphed = st.anim.graph;
    // In a card the chosen bone's curves dock under its keys, behind a
    // divider that is dragged to share the height.
    let docks = lens.is_some() && !graphed && !graph::plotted(st, object).is_empty();
    let room = (whole.height() - 3.0 * cells.row).max(0.0);
    let wanted = st
        .anim
        .open
        .as_ref()
        .map_or(0.0, |o| o.curves)
        .clamp(60.0f32.min(room), room);
    let docked = widgets::eased(
        ui.ctx(),
        id.with("dock"),
        if docks { wanted + depth::DIVIDER } else { 0.0 },
        0.2,
    )
    .round();
    below.max.y -= docked;
    let dock = Rect::from_min_max(Pos2::new(whole.left(), below.bottom()), whole.max);
    // With Focus on, the rows of the other objects go dim.
    let focused = st.doc.selected.filter(|_| st.anim.focus && lens.is_none());
    let list = if graphed {
        Rect::from_min_max(below.min, Pos2::new(split, below.bottom()))
    } else {
        below
    };
    ui.scope_builder(UiBuilder::new().max_rect(list), |ui| {
        ui.set_clip_rect(list.intersect(ui.clip_rect()));
        egui::ScrollArea::vertical()
            .id_salt(id.with("rows"))
            .auto_shrink(false)
            .show(ui, |ui| {
                let mut lanes: Vec<(Rect, &Row)> = Vec::new();
                let mut veils: Vec<(Rect, f32)> = Vec::new();
                // Each track's head and how far down its rows reach, for the
                // head to stay in sight while its rows scroll under it.
                let mut heads: Vec<(&Row, Rect, f32)> = Vec::new();
                for row in &rows {
                    let height = (cells.height(row) * row.shown).round();
                    if height < 1.0 {
                        continue;
                    }
                    let size = Vec2::new(ui.available_width(), height);
                    let (rect, _) = ui.allocate_exact_size(size, egui::Sense::hover());
                    if matches!(row.kind, Kind::Object | Kind::SoundGroup) {
                        heads.push((row, rect, rect.bottom()));
                    } else if let Some(head) = heads.last_mut() {
                        head.2 = rect.bottom();
                    }
                    let away = focused.is_some_and(|f| f != row.object);
                    let dim = widgets::eased_on(ui.ctx(), id.with(("dim", row.object.0)), away, 0.2);
                    if !ui.is_rect_visible(rect) {
                        continue;
                    }
                    let name = Rect::from_min_max(rect.min, Pos2::new(split, rect.bottom()));
                    if row.shown < 1.0 {
                        // Half folded: drawn whole, seen through its share.
                        let whole = Rect::from_min_size(name.min, Vec2::new(name.width(), cells.height(row)));
                        let mut part = ui.new_child(UiBuilder::new().max_rect(whole));
                        part.set_clip_rect(name.intersect(ui.clip_rect()));
                        super::name_cell(&mut part, k, st, row, whole);
                    } else {
                        super::name_cell(ui, k, st, row, name);
                    }
                    if dim > 0.0 {
                        veils.push((if graphed { name } else { rect }, dim));
                    }
                    if !graphed {
                        lanes.push((Rect::from_min_max(Pos2::new(split + 1.0, rect.top()), rect.max), row));
                    }
                }
                if !graphed {
                    let marks = sheet::lanes(ui, k, st, &span, &lanes, KEY);
                    let mut drawn = Vec::new();
                    for (rect, row) in lanes.iter().filter(|(_, r)| r.kind == Kind::Clip) {
                        match &lens {
                            // The open card alone, one pass of it.
                            Some(lens) => depth::clip_lane(ui, k, st, &span, *rect, lens),
                            None => drawn.extend(cards::draw(ui, k, st, &span, *rect, row.object)),
                        }
                    }
                    for (rect, row) in lanes.iter().filter(|(_, r)| r.kind == Kind::SoundLine) {
                        if let Some(line) = crate::sequence::SoundRow::of(row.object) {
                            drawn.extend(super::sound::draw(ui, k, st, &span, *rect, line));
                        }
                    }
                    cards::links(ui, k, st, &span, &drawn);
                    super::voice::tips(ui, st, &span, &lanes, KEY);
                    let of_kind = |kind: Kind| -> Vec<(Rect, ObjectId)> {
                        lanes
                            .iter()
                            .filter(|(_, r)| r.kind == kind)
                            .map(|(rect, r)| (*rect, r.object))
                            .collect()
                    };
                    let voices = of_kind(Kind::Voice);
                    // The cards' own menus and drops are the scene's.
                    let clips = if lens.is_some() {
                        Vec::new()
                    } else {
                        of_kind(Kind::Clip)
                    };
                    let mut empties = clips.clone();
                    empties.extend(of_kind(Kind::SoundLine));
                    let boxes: Vec<(Rect, u32)> = drawn.iter().map(|d| (d.rect, d.id)).collect();
                    let over = Rect::from_min_max(Pos2::new(split + 1.0, below.top()), below.max);
                    sheet::interact(
                        ui,
                        k,
                        st,
                        &span,
                        over,
                        id.with("keys"),
                        &marks,
                        KEY,
                        None,
                        &voices,
                        &empties,
                        &boxes,
                    );
                    cards::interact(ui, k, st, &span, &drawn);
                    // An animation from the library lands on a character's
                    // Animation row, or on her folded line.
                    let mut targets = clips.clone();
                    targets.extend(
                        lanes
                            .iter()
                            .filter(|(_, r)| r.kind == Kind::Object)
                            .filter_map(|(rect, r)| {
                                let character = matches!(
                                    st.doc.scene().get(r.object).map(|o| &o.content),
                                    Some(crate::scene::Content::Character { .. })
                                );
                                (character && r.open == Some(false)).then_some((*rect, r.object))
                            }),
                    );
                    cards::drop(ui, k, st, &span, &targets);
                    // A sound from Content lands on a sound row, or on the
                    // group's line for the Sounds row.
                    let sounds: Vec<(Rect, crate::sequence::SoundRow)> = lanes
                        .iter()
                        .filter_map(|(rect, r)| match r.kind {
                            Kind::SoundLine => crate::sequence::SoundRow::of(r.object).map(|l| (*rect, l)),
                            Kind::SoundGroup => Some((*rect, crate::sequence::SoundRow::Sounds)),
                            _ => None,
                        })
                        .collect();
                    super::sound::drop(ui, k, st, &span, &sounds);
                }
                let veil = ui.painter().with_clip_rect(ui.clip_rect());
                for (rect, dim) in veils {
                    veil.rect_filled(rect, 0.0, Theme::glass(t.panel, (185.0 * dim) as u8));
                }
                sticky_head(ui, k, st, &heads, split, graphed);
            });
    });
    if graphed {
        let curves = Rect::from_min_max(Pos2::new(split + 1.0, below.top()), below.max);
        graph::show(ui, k, st, &span, curves, object, id.with("graph"));
    }
    if docked >= 1.0 {
        docked_curves(ui, k, st, &span, dock, split, object, id.with("dock"));
    }
    if fade > 0.004 {
        let veil = Rect::from_min_max(Pos2::new(body.left(), ruler.top()), body.max);
        p.rect_filled(veil, 0.0, Theme::glass(t.panel, (230.0 * fade) as u8));
    }
    cards::drag_frame(ui, st, &span);
    cards::snap_line(
        ui,
        k,
        st,
        &span,
        Rect::from_min_max(Pos2::new(split + 1.0, below.top()), below.max),
    );
    hair_v(&p, split, body.top(), body.bottom(), t.divider);
    time::overlay(ui, k, st, &span, ruler, body.bottom());
}

/// The head of the track whose rows are scrolled under the top: drawn
/// again at the top, over them, until its last row pushes it up and away.
fn sticky_head(ui: &mut Ui, k: &Look, st: &mut State, heads: &[(&Row, Rect, f32)], split: f32, graphed: bool) {
    let top = ui.clip_rect().top();
    let Some(&(row, rect, bottom)) = heads
        .iter()
        .find(|(_, r, b)| r.top() < top - 0.5 && *b > top + r.height())
    else {
        return;
    };
    let y = top.min(bottom - rect.height());
    let pinned = Rect::from_min_size(Pos2::new(rect.left(), y), rect.size());
    let p = ui.painter().with_clip_rect(ui.clip_rect());
    p.rect_filled(pinned, 0.0, k.t.panel);
    if !graphed {
        let lane = Rect::from_min_max(Pos2::new(split + 1.0, pinned.top()), pinned.max);
        p.rect_filled(lane, 0.0, Theme::glass(k.t.header, 150));
    }
    hair_h(&p, pinned.left(), pinned.right(), pinned.bottom() - 1.0, k.t.divider);
    let name = Rect::from_min_max(pinned.min, Pos2::new(split, pinned.bottom()));
    let mut cell = ui.new_child(UiBuilder::new().id_salt("rk timeline sticky head").max_rect(name));
    cell.set_clip_rect(name.intersect(ui.clip_rect()));
    super::name_cell(&mut cell, k, st, row, name);
}

/// The chosen bone's curves under the keys of a card open in depth: a
/// divider to drag, the names at the left and the curves over the same
/// time as the keys.
#[allow(clippy::too_many_arguments)]
fn docked_curves(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    span: &time::Span,
    dock: Rect,
    split: f32,
    object: ObjectId,
    id: egui::Id,
) {
    let t = &k.t;
    let bar = Rect::from_min_max(dock.min, Pos2::new(dock.right(), dock.top() + depth::DIVIDER));
    let resp = ui
        .interact(
            bar.expand2(Vec2::new(0.0, 2.0)),
            id.with("divider"),
            egui::Sense::drag(),
        )
        .on_hover_cursor(egui::CursorIcon::ResizeVertical);
    if resp.dragged() {
        if let Some(open) = &mut st.anim.open {
            open.curves = (dock.height() - depth::DIVIDER - resp.drag_delta().y).max(60.0);
            // The divider follows the pointer at once.
            widgets::eased_jump(ui.ctx(), id, open.curves + depth::DIVIDER);
        }
    }
    let lit = widgets::eased_on(ui.ctx(), id.with("divider lit"), resp.hovered() || resp.dragged(), 0.12);
    let p = ui.painter().with_clip_rect(dock);
    p.rect_filled(bar, 0.0, t.header.lerp_to_gamma(t.select, lit));
    hair_h(&p, bar.left(), bar.right(), bar.top(), t.divider);
    hair_h(&p, bar.left(), bar.right(), bar.bottom() - 1.0, t.divider);
    let under = Rect::from_min_max(Pos2::new(dock.left(), bar.bottom()), dock.max);
    if under.height() < 2.0 {
        return;
    }
    let names = Rect::from_min_max(under.min, Pos2::new(split, under.bottom()));
    depth::legend(ui, k, st, names, object);
    let curves = Rect::from_min_max(Pos2::new(split + 1.0, under.top()), under.max);
    graph::show(ui, k, st, span, curves, object, id.with("graph"));
}

/// The keys the panel takes itself while it has the focus and nothing is
/// typed: Enter opens the selected card in depth, Escape goes back to the
/// scene.
fn keys(ui: &Ui, st: &mut State) {
    if st.focus != crate::panels::Panel::Timeline || ui.ctx().memory(|m| m.focused().is_some()) {
        return;
    }
    if egui::Popup::is_any_open(ui.ctx()) || st.anim.drag.is_some() || st.anim.card_drag.is_some() {
        return;
    }
    let (enter, escape) = ui.input(|i| (i.key_pressed(egui::Key::Enter), i.key_pressed(egui::Key::Escape)));
    if escape && st.anim.open.is_some() {
        depth::close(st);
    } else if enter && st.anim.open.is_none() {
        let mut chosen = st.anim.cards.iter();
        if let (Some(&id), None) = (chosen.next(), chosen.next()) {
            depth::open(st, id);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_bar_gives_way_before_its_search_does() {
        // Tools 200, captions 50, the rest of the right end 200.
        let all = fit(800.0, 200.0, 50.0, 200.0);
        assert_eq!(
            all,
            Fit {
                captions: true,
                tools: true
            }
        );
        // The captions go first, then the tools move to the ··· menu.
        assert_eq!(
            fit(560.0, 200.0, 50.0, 200.0),
            Fit {
                captions: false,
                tools: true
            }
        );
        assert_eq!(
            fit(400.0, 200.0, 50.0, 200.0),
            Fit {
                captions: false,
                tools: false
            }
        );
        // Whatever goes, the search keeps its least width.
        let room: f32 = 560.0;
        assert!(room - 200.0 - 200.0 >= SEARCH_LEAST);
    }
}
