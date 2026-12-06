// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Timeline panel: one bar with the transport, the frame, auto-key,
//! snapping, the onion skin, the loop range, the keys' tools, Focus and
//! the filter; under it the tracks beside their cards and keys, or beside
//! the selected keys' curves while the Graph switch is on; the zoom in
//! the corner by the ruler and the bar that scrolls along the bottom.

use super::time::{self, RULER};
use super::{cards, graph, sheet, Cells, Kind, Row};
use crate::panels::toolbar;
use crate::scene::ObjectId;
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, hair_h, hair_v, icon_button};
use egui::{Align2, Pos2, Rect, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

/// The list's width.
const NAMES: f32 = 270.0;
/// A key's half size.
const KEY: f32 = 6.5;

/// Draws the panel.
pub fn show(ui: &mut Ui, k: &Look, st: &mut State) {
    toolbar(ui, k, |ui| {
        time::transport(ui, k, st);
        time::frame_field(ui, k, st);
        time::gap(ui, k);
        time::switches(ui, k, st);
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
        if icon_button(ui, k, icon::CROSSHAIR_SIMPLE, st.anim.focus)
            .on_hover_text("Focus")
            .clicked()
        {
            st.anim.focus = !st.anim.focus;
        }
        ui.add_space((ui.available_width() - 420.0).max(4.0));
        time::length_fields(ui, k, st);
        time::gap(ui, k);
        let room = (ui.available_width() - 2.0 * k.field() - 8.0).max(60.0);
        time::filter(ui, k, st, room);
        super::more_menu(ui, k, st);
    });
    super::voice::picker(ui.ctx(), k, st);
    super::cards::prune(st);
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
    let ruler = Rect::from_min_max(
        Pos2::new(split + 1.0, body.top() + 1.0),
        Pos2::new(body.right(), body.top() + 1.0 + RULER),
    );
    let corner = Rect::from_min_max(Pos2::new(body.left(), ruler.top()), Pos2::new(split, ruler.bottom()));
    p.rect_filled(corner, 0.0, t.header);
    hair_h(&p, corner.left(), corner.right(), corner.bottom() - 1.0, t.divider);
    let timed = Rect::from_min_max(ruler.min, body.max);
    let span = time::span(ui, st, timed);
    let id = ui.id().with("timeline");
    time::ruler(ui, k, st, &span, ruler, id.with("ruler"));
    time::zoom_corner(ui, k, st, &span, corner, id.with("zoom"));
    time::scrollbar(ui, k, st, &span, bar, split, id.with("scroll"));
    let rows = super::rows(st);
    // Rows fold and open with a glide.
    for row in &rows {
        if let Some(open) = row.open {
            let fold = row.fold();
            let shown = widgets::eased_on(ui.ctx(), id.with(("fold", fold.as_str())), open, 0.18);
            st.anim.folding.insert(fold, shown);
        }
    }
    let below = Rect::from_min_max(Pos2::new(body.left(), ruler.bottom()), body.max);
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
        .unwrap_or(rows[0].object);
    let graphed = st.anim.graph;
    // With Focus on, the rows of the other objects go dim.
    let focused = st.doc.selected.filter(|_| st.anim.focus);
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
                for row in &rows {
                    let height = (cells.height(row) * row.shown).round();
                    if height < 1.0 {
                        continue;
                    }
                    let size = Vec2::new(ui.available_width(), height);
                    let (rect, _) = ui.allocate_exact_size(size, egui::Sense::hover());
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
                        drawn.extend(cards::draw(ui, k, st, &span, *rect, row.object));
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
                    let clips = of_kind(Kind::Clip);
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
                        &clips,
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
                }
                let veil = ui.painter().with_clip_rect(ui.clip_rect());
                for (rect, dim) in veils {
                    veil.rect_filled(rect, 0.0, Theme::glass(t.panel, (185.0 * dim) as u8));
                }
            });
    });
    if graphed {
        let curves = Rect::from_min_max(Pos2::new(split + 1.0, below.top()), below.max);
        graph::show(ui, k, st, &span, curves, object, id.with("graph"));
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
