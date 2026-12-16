// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The one clock of the animation panels: the frames shown, zoomed and
//! scrolled the same in every panel, their ruler with the loop range and
//! the markers, the playhead, and the bar's transport and switches.

use super::{frame_of, now};
use crate::state::{Look, Playback, State};
use crate::theme::Theme;
use crate::widgets::{self, bar_divider, glyph, hair_h, hair_v, icon_button, label};
use egui::{Align2, Color32, Id, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_chara::keys::Ease;

/// Room left and right of the frames, so the first and last key show whole.
pub const PAD: f32 = 14.0;
/// The ruler's height.
pub const RULER: f32 = 24.0;
/// The height of the bar along the bottom that scrolls and zooms.
pub const SCROLL: f32 = 18.0;
/// The most points a frame takes.
const MOST: f32 = 80.0;
/// How long the shown time takes to glide to a zoom asked for.
const GLIDE: f32 = 0.2;

/// The frames a panel shows across `rect`.
#[derive(Debug, Clone, Copy)]
pub struct Span {
    pub rect: Rect,
    /// Points a frame.
    pub px: f32,
    /// The frame at the left end.
    pub first: f32,
    pub fps: f32,
    /// The sequence's last frame.
    pub frames: i32,
}

impl Span {
    pub fn x(&self, frame: f32) -> f32 {
        (self.rect.left() + PAD + (frame - self.first) * self.px).round()
    }

    pub fn frame(&self, x: f32) -> f32 {
        (x - self.rect.left() - PAD) / self.px + self.first
    }

    /// The frames between two numbers of the ruler, and between ticks.
    pub fn steps(&self) -> (i32, i32) {
        let major = [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 5000]
            .into_iter()
            .find(|s| *s as f32 * self.px >= 56.0)
            .unwrap_or(10000);
        let minor = match major {
            1 | 2 => 1,
            5 => 1,
            s => s / 5,
        };
        (major, minor)
    }
}

/// What the shown time is eased by.
fn glide_id() -> Id {
    Id::new("rk timeline span")
}

/// The next shown time follows at once, without a glide: for a drag
/// that scrolls or zooms.
fn follow(ui: &Ui) {
    ui.data_mut(|d| d.insert_temp(glide_id().with("follow"), true));
}

/// The frames shown across `rect`, after this frame's zooming (Ctrl and
/// the wheel), panning (the middle button, or the wheel sideways) and
/// fitting (Home). A zoom asked for by a button glides there; the wheel
/// and drags follow at once.
pub fn span(ui: &Ui, st: &mut State, rect: Rect) -> Span {
    let fps = st.doc.scene().sequence.fps.max(1.0);
    let frames = super::place(st).last.max(1);
    let fit = ((rect.width() - 2.0 * PAD) / frames as f32).max(0.02);
    let (mut px, mut first) = if st.anim.fit {
        (fit, 0.0)
    } else {
        (st.anim.px, st.anim.first)
    };
    if ui.rect_contains_pointer(rect) {
        let (zoom, wheel, middle, moved, at) = ui.input(|i| {
            (
                i.zoom_delta(),
                i.smooth_scroll_delta.x,
                i.pointer.middle_down(),
                i.pointer.delta().x,
                i.pointer.hover_pos(),
            )
        });
        let mut changed = false;
        if let Some(at) = at.filter(|_| (zoom - 1.0).abs() > 1e-4) {
            let under = (at.x - rect.left() - PAD) / px + first;
            px = (px * zoom).clamp(fit * 0.5, 80.0);
            first = under - (at.x - rect.left() - PAD) / px;
            changed = true;
        }
        let pan = wheel + if middle { moved } else { 0.0 };
        if pan != 0.0 {
            first -= pan / px;
            changed = true;
        }
        if changed {
            st.anim.fit = false;
            st.anim.px = px;
            st.anim.first = first;
            follow(ui);
        }
    }
    let ctx = ui.ctx();
    let id = glide_id();
    if ui.data_mut(|d| d.remove_temp::<bool>(id.with("follow"))).is_some() {
        widgets::eased_jump(ctx, id.with("px"), px);
        widgets::eased_jump(ctx, id.with("first"), first);
    }
    let px = widgets::eased(ctx, id.with("px"), px, GLIDE);
    let first = widgets::eased(ctx, id.with("first"), first, GLIDE);
    Span {
        rect,
        px,
        first,
        fps,
        frames,
    }
}

/// The frames that fill the lanes at `px` points a frame.
fn shown_frames(span: &Span, px: f32) -> f32 {
    (span.rect.width() - 2.0 * PAD) / px.max(1e-3)
}

/// Zooms to `px` points a frame, the playhead staying where it is when
/// it shows, else the middle of the time shown.
fn zoom_to(st: &mut State, span: &Span, px: f32) {
    let fit = (shown_frames(span, 1.0) / span.frames as f32).max(0.02);
    let px = px.clamp(fit * 0.5, MOST);
    let here = now(st);
    let x = span.x(here);
    let (anchor, at) = if x >= span.rect.left() && x <= span.rect.right() {
        (here, x)
    } else {
        let mid = span.rect.center().x;
        (span.frame(mid), mid)
    };
    st.anim.fit = false;
    st.anim.px = px;
    st.anim.first = anchor - (at - span.rect.left() - PAD) / px;
}

/// The zoom in the corner beside the ruler: a button that fits the
/// scene, and a slider between minus and plus that scales the time.
pub fn zoom_corner(ui: &mut Ui, k: &Look, st: &mut State, span: &Span, corner: Rect, id: Id) {
    let t = &k.t;
    let cy = corner.center().y - 1.0;
    let p = ui.painter().with_clip_rect(corner);
    let fit_at = Rect::from_center_size(Pos2::new(corner.left() + 16.0, cy), Vec2::splat(20.0));
    let fit = ui.interact(fit_at, id.with("fit"), Sense::click()).on_hover_text("Fit");
    widgets::icon_cell(ui, k, fit_at, &fit, icon::ARROWS_OUT_LINE_HORIZONTAL, st.anim.fit);
    if fit.clicked() {
        st.anim.fit = true;
    }
    hair_v(
        &p,
        corner.left() + 31.0,
        corner.top() + 5.0,
        corner.bottom() - 6.0,
        t.border,
    );
    let least = (shown_frames(span, 1.0) / span.frames as f32).max(0.02) * 0.5;
    let reach = (MOST / least).ln().max(1e-3);
    let along = |px: f32| ((px / least).ln() / reach).clamp(0.0, 1.0);
    let px_at = |u: f32| least * (u.clamp(0.0, 1.0) * reach).exp();
    for (x, mark, step) in [
        (corner.left() + 46.0, icon::MINUS, 1.0 / 1.4),
        (corner.right() - 15.0, icon::PLUS, 1.4),
    ] {
        let at = Rect::from_center_size(Pos2::new(x, cy), Vec2::splat(18.0));
        let resp = ui.interact(at, id.with(mark), Sense::click());
        let color = if resp.hovered() { t.text_bright } else { t.text_dim };
        glyph(&p, k, at.center(), mark, 11.0, color);
        if resp.clicked() {
            zoom_to(st, span, span.px * step);
        }
    }
    let track = Rect::from_min_max(
        Pos2::new(corner.left() + 60.0, corner.top()),
        Pos2::new(corner.right() - 30.0, corner.bottom() - 2.0),
    );
    if track.width() < 12.0 {
        return;
    }
    let resp = ui
        .interact(track, id.with("slider"), Sense::click_and_drag())
        .on_hover_text("Zoom");
    if let Some(at) = resp.interact_pointer_pos().filter(|_| resp.dragged() || resp.clicked()) {
        let u = (at.x - track.left() - 4.0) / (track.width() - 8.0);
        zoom_to(st, span, px_at(u));
        if resp.dragged() {
            follow(ui);
        }
    }
    // The shared slider's track, its handle where the zoom is.
    let y = track.center().y.round();
    let x = (track.left() + 4.0 + along(span.px) * (track.width() - 8.0)).round();
    let groove = Rect::from_min_max(Pos2::new(track.left(), y - 2.0), Pos2::new(track.right(), y + 2.0));
    widgets::boxed(&p, groove, 1.0, t.input, t.border);
    p.rect_filled(
        Rect::from_min_max(Pos2::new(groove.left() + 1.0, y - 1.0), Pos2::new(x, y + 1.0)),
        0.0,
        t.text_dim,
    );
    let lit = widgets::eased_on(ui.ctx(), id.with("lit"), resp.hovered() || resp.dragged(), 0.12);
    p.rect_filled(
        Rect::from_center_size(Pos2::new(x, y), Vec2::new(8.0, 14.0)),
        2.0,
        t.text.lerp_to_gamma(t.text_bright, lit),
    );
}

/// The bar along the bottom: the time shown as a thumb in the whole
/// scene, dragged to scroll, its ends dragged to zoom; a click beside it
/// goes there, a double click fits the scene.
pub fn scrollbar(ui: &mut Ui, k: &Look, st: &mut State, span: &Span, bar: Rect, split: f32, id: Id) {
    let t = &k.t;
    let p = ui.painter().with_clip_rect(bar);
    p.rect_filled(bar, 0.0, t.header);
    hair_h(&p, bar.left(), bar.right(), bar.top(), t.divider);
    let y = bar.center().y + 0.5;
    let groove = Rect::from_min_max(Pos2::new(split + 6.0, y - 6.0), Pos2::new(bar.right() - 6.0, y + 6.0));
    if groove.width() < 30.0 {
        return;
    }
    widgets::boxed(&p, groove, 3.0, t.input, t.border);
    let seen = shown_frames(span, span.px);
    let (from, to) = (span.first, span.first + seen);
    let (low, high) = (from.min(0.0), to.max(span.frames as f32));
    let whole = (high - low).max(1.0);
    let inner = groove.shrink(1.0);
    let x_of = |f: f32| inner.left() + (f - low) / whole * inner.width();
    let thumb = Rect::from_min_max(
        Pos2::new(x_of(from), inner.top()),
        Pos2::new(x_of(to).max(x_of(from) + 18.0), inner.bottom()),
    );
    let grip = 8.0f32.min(thumb.width() / 3.0);
    let ends = [
        Rect::from_min_max(thumb.min, Pos2::new(thumb.left() + grip, thumb.bottom())),
        Rect::from_min_max(Pos2::new(thumb.right() - grip, thumb.top()), thumb.max),
    ];
    let back = ui.interact(groove, id.with("groove"), Sense::click());
    let body = ui.interact(thumb, id.with("thumb"), Sense::click_and_drag());
    let left = ui
        .interact(ends[0], id.with("from"), Sense::drag())
        .on_hover_cursor(egui::CursorIcon::ResizeHorizontal);
    let right = ui
        .interact(ends[1], id.with("to"), Sense::drag())
        .on_hover_cursor(egui::CursorIcon::ResizeHorizontal);
    let per = whole / inner.width().max(1.0);
    let room = shown_frames(span, 1.0);
    if body.dragged() {
        st.anim.fit = false;
        st.anim.px = span.px;
        st.anim.first = span.first + body.drag_delta().x * per;
        follow(ui);
    }
    for (resp, start) in [(&left, true), (&right, false)] {
        if resp.dragged() {
            let moved = resp.drag_delta().x * per;
            let (a, b) = if start { (from + moved, to) } else { (from, to + moved) };
            if b - a >= 2.0 {
                st.anim.fit = false;
                st.anim.px = (room / (b - a)).clamp(0.02, MOST);
                st.anim.first = a;
                follow(ui);
            }
        }
    }
    if body.double_clicked() {
        st.anim.fit = true;
    } else if back.clicked() {
        if let Some(at) = back.interact_pointer_pos() {
            let centre = low + (at.x - inner.left()) / inner.width() * whole;
            st.anim.fit = false;
            st.anim.px = span.px;
            st.anim.first = centre - seen / 2.0;
        }
    }
    let lit = widgets::eased_on(
        ui.ctx(),
        id.with("lit"),
        body.hovered() || body.dragged() || left.hovered() || right.hovered() || left.dragged() || right.dragged(),
        0.12,
    );
    p.rect_filled(thumb, 2.0, t.control.lerp_to_gamma(t.hover, lit));
    for end in ends {
        p.rect_filled(end, 2.0, t.text_dim.lerp_to_gamma(t.text, lit));
    }
}

/// Moves the playhead to a frame, within the sequence.
pub fn go_to(st: &mut State, frame: f32) {
    let sequence = &st.doc.scene().sequence;
    let time = frame.max(0.0) / sequence.fps.max(1.0);
    st.solo = None;
    super::go_to(st, time);
}

/// The ruler: the frames' numbers, the loop range with its two ends to
/// drag, and the markers. A click or a drag moves the playhead.
pub fn ruler(ui: &mut Ui, k: &Look, st: &mut State, span: &Span, rect: Rect, id: Id) {
    let t = &k.t;
    let p = ui.painter().with_clip_rect(rect);
    p.rect_filled(rect, 0.0, t.header);
    hair_h(&p, rect.left(), rect.right(), rect.bottom() - 1.0, t.divider);
    if let Some((from, to)) = range(st) {
        let band = Rect::from_min_max(
            Pos2::new(span.x(from as f32), rect.top()),
            Pos2::new(span.x(to as f32) + 1.0, rect.bottom() - 1.0),
        );
        p.rect_filled(band, 0.0, Theme::glass(t.select, 70));
    }
    let (major, minor) = span.steps();
    let from = (span.frame(rect.left()).floor() as i32).max(0) / minor * minor;
    let to = (span.frame(rect.right()).ceil() as i32).min(span.frames);
    let mut f = from;
    while f <= to {
        let x = span.x(f as f32);
        let whole = f % major == 0;
        hair_v(
            &p,
            x,
            rect.bottom() - if whole { 9.0 } else { 4.0 },
            rect.bottom() - 1.0,
            if whole { t.text_dim } else { t.hover },
        );
        if whole {
            p.text(
                Pos2::new(x + 4.0, rect.top() + 9.0),
                Align2::LEFT_CENTER,
                f.to_string(),
                k.small(),
                t.text_dim,
            );
        }
        f += minor;
    }
    let scrub = ui.interact(rect, id, Sense::click_and_drag());
    if scrub.clicked() || scrub.dragged() {
        if let Some(at) = scrub.interact_pointer_pos() {
            go_to(st, span.frame(at.x).clamp(0.0, span.frames as f32));
        }
    }
    let at = id.with("menu frame");
    if scrub.secondary_clicked() {
        if let Some(pos) = scrub.interact_pointer_pos() {
            let frame = (span.frame(pos.x).round() as i32).clamp(0, span.frames);
            ui.data_mut(|d| d.insert_temp(at, frame));
        }
    }
    // In a card the empty ruler leads back: a double click, or its menu.
    if scrub.double_clicked() && st.anim.open.is_some() {
        super::depth::close(st);
    }
    scrub.context_menu(|ui| {
        if st.anim.open.is_some() {
            super::depth::ruler_items(ui, k, st);
            return;
        }
        let frame: i32 = ui.data(|d| d.get_temp(at)).unwrap_or(0);
        here_items(ui, k, st, frame);
    });
    // The loop range's ends, each a bracket to drag.
    if let Some((from, to)) = range(st) {
        for end in 0..2 {
            let frame = if end == 0 { from } else { to };
            let x = span.x(frame as f32);
            let grip = Rect::from_min_max(Pos2::new(x - 5.0, rect.top()), Pos2::new(x + 6.0, rect.bottom()));
            let resp = ui
                .interact(grip, id.with(("range", end)), Sense::drag())
                .on_hover_cursor(egui::CursorIcon::ResizeHorizontal);
            if let Some(at) = resp.interact_pointer_pos().filter(|_| resp.dragged()) {
                let at = (span.frame(at.x).round() as i32).clamp(0, span.frames);
                let next = if end == 0 {
                    [at.min(to - 1), to]
                } else {
                    [from, at.max(from + 1)]
                };
                edit(st, true, |sequence| sequence.loop_range = Some(next));
            }
            let color = if resp.hovered() || resp.dragged() {
                Color32::WHITE
            } else {
                t.select_bright
            };
            p.rect_filled(
                Rect::from_min_max(
                    Pos2::new(x - 1.0, rect.top() + 2.0),
                    Pos2::new(x + 1.0, rect.bottom() - 1.0),
                ),
                0.0,
                color,
            );
            let lip = if end == 0 { 5.0 } else { -5.0 };
            for y in [rect.top() + 2.0, rect.bottom() - 3.0] {
                p.rect_filled(
                    Rect::from_two_pos(Pos2::new(x, y), Pos2::new(x + lip, y + 2.0)),
                    0.0,
                    color,
                );
            }
        }
    }
    // The markers: a flag and its name, to drag along the frames; a right
    // click names it or takes it away.
    // The markers are on the scene's clock: not shown in a card.
    let markers = if st.anim.open.is_some() {
        Vec::new()
    } else {
        st.doc.scene().sequence.markers.clone()
    };
    let mut next = markers.clone();
    let mut jump = None;
    for (i, marker) in markers.iter().enumerate() {
        let x = span.x(marker.frame as f32);
        let end = p
            .text(
                Pos2::new(x + 19.0, rect.top() + 9.0),
                Align2::LEFT_CENTER,
                &marker.name,
                k.small(),
                t.accent,
            )
            .right();
        glyph(
            &p,
            k,
            Pos2::new(x + 8.0, rect.top() + 9.0),
            marker.kind.glyph(),
            12.0,
            t.accent,
        );
        let flag = Rect::from_min_max(Pos2::new(x - 2.0, rect.top()), Pos2::new(end + 2.0, rect.top() + 16.0));
        let resp = ui.interact(flag, id.with(("marker", i)), Sense::click_and_drag());
        if resp.clicked() {
            jump = Some(marker.frame);
        }
        if let Some(at) = resp.interact_pointer_pos().filter(|_| resp.dragged()) {
            next[i].frame = (span.frame(at.x).round() as i32).clamp(0, span.frames);
        }
        resp.context_menu(|ui| {
            ui.set_min_width(160.0);
            ui.add(egui::TextEdit::singleline(&mut next[i].name).desired_width(150.0));
            ui.separator();
            for kind in crate::sequence::MarkerKind::ALL {
                if widgets::check_item(ui, k, next[i].kind == kind, kind.label(), "").clicked() {
                    next[i].kind = kind;
                    ui.close();
                }
            }
            ui.separator();
            if widgets::menu_item(ui, k, icon::TRASH, "Delete marker", "", true) {
                next[i].frame = -1;
                ui.close();
            }
        });
    }
    if next != markers {
        next.retain(|m| m.frame >= 0);
        edit(st, true, |sequence| sequence.markers = next);
    }
    if let Some(frame) = jump {
        go_to(st, frame as f32);
    }
}

/// Over the rows, from the ruler down: the time outside the sequence and
/// the loop range dimmed, the markers' lines, and the playhead with its
/// frame.
pub fn overlay(ui: &Ui, k: &Look, st: &State, span: &Span, ruler: Rect, bottom: f32) {
    let t = &k.t;
    let rows = Rect::from_min_max(
        Pos2::new(ruler.left(), ruler.bottom()),
        Pos2::new(ruler.right(), bottom),
    );
    let p = ui
        .painter()
        .with_clip_rect(Rect::from_min_max(ruler.min, Pos2::new(ruler.right(), bottom)));
    let shade = |from: f32, to: f32, alpha: u8| {
        let (from, to) = (from.max(rows.left()), to.min(rows.right()));
        if to > from {
            p.rect_filled(
                Rect::from_min_max(Pos2::new(from, rows.top()), Pos2::new(to, rows.bottom())),
                0.0,
                Color32::from_black_alpha(alpha),
            );
        }
    };
    shade(rows.left(), span.x(0.0), 70);
    shade(span.x(span.frames as f32) + 1.0, rows.right(), 70);
    if let Some((from, to)) = range(st) {
        shade(span.x(0.0), span.x(from as f32), 50);
        shade(span.x(to as f32) + 1.0, span.x(span.frames as f32) + 1.0, 50);
        for frame in [from, to] {
            hair_v(
                &p,
                span.x(frame as f32),
                rows.top(),
                rows.bottom(),
                Theme::glass(t.select_bright, 120),
            );
        }
    }
    // In a card: the part of the pass shown that the card does not play.
    if let Some(lens) = super::depth::lens(st) {
        let (from, to) = lens.played();
        shade(span.x(0.0), span.x(from * span.fps), 50);
        shade(span.x(to * span.fps) + 1.0, span.x(span.frames as f32) + 1.0, 50);
    }
    let markers = &st.doc.scene().sequence.markers;
    for marker in markers.iter().filter(|_| st.anim.open.is_none()) {
        hair_v(
            &p,
            span.x(marker.frame as f32),
            ruler.top() + 16.0,
            rows.bottom(),
            Theme::glass(t.accent, 110),
        );
    }
    // The onion skin's reach, either side of the playhead.
    let at = now(st);
    let x = span.x(at);
    if st.anim.onion {
        let reach = st.anim.onion_frames.round();
        let band = Rect::from_min_max(
            Pos2::new(span.x(at - reach), ruler.bottom() - 4.0),
            Pos2::new(span.x(at + reach) + 1.0, ruler.bottom() - 1.0),
        );
        p.rect_filled(band, 1.0, Theme::glass(t.play, 200));
    }
    hair_v(&p, x, ruler.top() + 4.0, rows.bottom(), t.select);
    let text = format!("{}", at.round() as i32);
    let galley = p.layout_no_wrap(text, k.small(), Color32::WHITE);
    let head = Rect::from_center_size(
        Pos2::new(x + 0.5, ruler.top() + 9.0),
        Vec2::new(galley.size().x + 10.0, 15.0),
    );
    p.rect_filled(head, 3.0, t.select);
    p.galley(head.center() - galley.size() / 2.0, galley, Color32::WHITE);
}

/// The frames of the selected object's keys, or of every key.
fn key_frames(st: &State) -> Vec<i32> {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let own = st.doc.selected.and_then(|id| sequence.track(id));
    let place = super::place(st);
    let mut frames: Vec<i32> = sequence
        .tracks
        .iter()
        .filter(|t| own.is_none_or(|o| o.object == t.object))
        .filter_map(|t| t.keys_in(place.card(t.object)))
        .flat_map(rk_chara::keys::times)
        .map(|time| frame_of(time, fps))
        .collect();
    frames.sort_unstable();
    frames.dedup();
    frames
}

/// The transport: to the start, from key to key, play and stop, and loop.
pub fn transport(ui: &mut Ui, k: &Look, st: &mut State) {
    if icon_button(ui, k, icon::SKIP_BACK, false)
        .on_hover_text("Go to start")
        .clicked()
    {
        let start = range(st).map_or(0, |(from, _)| from);
        go_to(st, start as f32);
    }
    let here = now(st).round() as i32;
    if icon_button(ui, k, icon::CARET_LINE_LEFT, false)
        .on_hover_text("Previous key")
        .clicked()
    {
        if let Some(frame) = key_frames(st).into_iter().rev().find(|f| *f < here) {
            go_to(st, frame as f32);
        }
    }
    play_and_stop(ui, k, st);
    if icon_button(ui, k, icon::CARET_LINE_RIGHT, false)
        .on_hover_text("Next key")
        .clicked()
    {
        if let Some(frame) = key_frames(st).into_iter().find(|f| *f > here) {
            go_to(st, frame as f32);
        }
    }
    if icon_button(ui, k, icon::REPEAT, st.loop_sequence)
        .on_hover_text("Loop")
        .clicked()
    {
        st.loop_sequence = !st.loop_sequence;
    }
}

/// One press of a play control. The top bar, the transports and the keys
/// all go through [`press`], so they agree on what it does.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Press {
    Play,
    Pause,
    /// Play while nothing plays, pause while something does.
    Toggle,
    Stop,
}

/// Whether anything plays: the scene, or a character playing alone.
pub fn playing(st: &State) -> bool {
    st.playback == Playback::Playing || st.solo.is_some()
}

/// Does what a press of a play control does. A character playing alone
/// counts as playing: pause ends her turn and holds her frame, play ends
/// it and plays the scene, and stop ends it and stops the scene.
pub fn press(st: &mut State, press: Press) {
    let playing = playing(st);
    match press {
        Press::Stop => {
            st.solo = None;
            st.playback = Playback::Stopped;
        }
        Press::Play => {
            st.solo = None;
            st.playback = Playback::Playing;
        }
        Press::Pause | Press::Toggle if playing => match st.solo {
            Some(id) => super::toggle_solo(st, id),
            None => st.playback = Playback::Paused,
        },
        Press::Pause if st.playback == Playback::Stopped => {}
        Press::Pause | Press::Toggle => st.playback = Playback::Playing,
    }
}

/// The shapes of the play controls, the same wherever they are drawn: a
/// triangle, two bars, a square.
pub fn play_shape(p: &egui::Painter, c: Pos2, shape: Press, scale: f32, color: Color32) {
    let c = c.round();
    match shape {
        Press::Play | Press::Toggle => {
            p.add(egui::Shape::convex_polygon(
                vec![
                    c + Vec2::new(-5.0, -7.0) * scale,
                    c + Vec2::new(7.0, 0.0) * scale,
                    c + Vec2::new(-5.0, 7.0) * scale,
                ],
                color,
                egui::Stroke::NONE,
            ));
        }
        Press::Pause => {
            for dx in [-5.0, 1.5] {
                p.rect_filled(
                    Rect::from_min_size(c + Vec2::new(dx, -6.0) * scale, Vec2::new(3.5, 12.0) * scale),
                    0.5,
                    color,
                );
            }
        }
        Press::Stop => {
            p.rect_filled(Rect::from_center_size(c, Vec2::splat(11.0 * scale)), 1.5, color);
        }
    }
}

/// A transport's play and stop, in the top bar's shapes but grey: the top
/// bar's green and red lead. Play turns into pause while anything plays.
fn play_and_stop(ui: &mut Ui, k: &Look, st: &mut State) {
    let t = &k.t;
    let playing = playing(st);
    let running = playing || st.playback != Playback::Stopped;
    let tips = [
        st.keys
            .tip(if playing { "Pause" } else { "Play" }, crate::keymap::Action::PlayPause),
        st.keys.tip("Stop", crate::keymap::Action::Stop),
    ];
    for (i, tip) in tips.into_iter().enumerate() {
        let (rect, resp) = ui.allocate_exact_size(Vec2::splat(k.field()), Sense::click());
        let resp = resp.on_hover_text(tip);
        if resp.hovered() {
            ui.painter().rect_filled(rect, k.radius(), t.control);
        }
        let plain = if resp.hovered() { t.text_bright } else { t.text };
        let (shape, color) = match (i, playing) {
            (0, false) => (Press::Play, plain),
            (0, true) => (Press::Pause, plain),
            _ if !running => (Press::Stop, Theme::glass(t.text_dim, 150)),
            _ => (Press::Stop, plain),
        };
        play_shape(ui.painter(), rect.center(), shape, 0.8, color);
        if resp.clicked() {
            press(st, if i == 0 { Press::Toggle } else { Press::Stop });
        }
    }
}

/// A whole number in a field `width` wide. Returns the number when it was
/// changed.
fn whole(ui: &mut Ui, k: &Look, id: Id, value: i32, width: f32) -> Option<i32> {
    let (rect, _) = ui.allocate_exact_size(Vec2::new(width, k.field()), Sense::hover());
    whole_in(ui, k, rect, id, value)
}

/// A whole number in a field over `rect`, claimed already.
fn whole_in(ui: &mut Ui, k: &Look, rect: Rect, id: Id, value: i32) -> Option<i32> {
    let mut shown = value as f32;
    widgets::number_to(ui, k, rect, id, &mut shown, widgets::Marker::None, true, 0.25, 0);
    let next = shown.round() as i32;
    (next != value).then_some(next)
}

/// Dim words in a bar.
fn caption(ui: &mut Ui, k: &Look, text: &str) {
    let w = widgets::text_width(ui, text, k.font());
    let (rect, _) = ui.allocate_exact_size(Vec2::new(w + 4.0, k.field()), Sense::hover());
    label(
        ui.painter(),
        k,
        Pos2::new(rect.left() + 2.0, rect.center().y),
        text,
        k.t.text_dim,
    );
}

/// The playhead's frame, to type or drag, and the sequence's last.
pub fn frame_field(ui: &mut Ui, k: &Look, st: &mut State) {
    let here = now(st).round() as i32;
    if let Some(frame) = whole(ui, k, ui.id().with("anim frame"), here, 52.0) {
        let last = super::place(st).last;
        go_to(st, frame.clamp(0, last) as f32);
    }
    let last = super::place(st).last;
    caption(ui, k, &format!("/ {last}"));
}

/// The sequence's length in frames and its frames a second, with their
/// captions while `captions` (else the fields name themselves on hover).
pub fn length_fields(ui: &mut Ui, k: &Look, st: &mut State, captions: bool) {
    // A field and its caption, or its name on hover where there is no
    // room for the caption.
    let field = |ui: &mut Ui, id: Id, value: i32, width: f32, name: &str, after: bool| {
        if captions && !after {
            caption(ui, k, name);
        }
        let (rect, _) = ui.allocate_exact_size(Vec2::new(width, k.field()), Sense::hover());
        let next = whole_in(ui, k, rect, id, value);
        if captions && after {
            caption(ui, k, name);
        }
        if !captions {
            ui.interact(rect, id.with("name"), Sense::hover()).on_hover_text(name);
        }
        next
    };
    // In a card: the last frame of its pass, which a card of keys alone
    // sets and a clip says.
    if let Some(lens) = super::depth::lens(st) {
        let last = super::place(st).last;
        let id = ui.id().with("anim pass end");
        let next = ui
            .add_enabled_ui(lens.card.is_keyed(), |ui| field(ui, id, last, 52.0, "End", false))
            .inner;
        if let Some(frames) = next {
            super::depth::set_pass_frames(st, frames);
        }
        return;
    }
    let sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    let frames = frame_of(sequence.length, fps);
    let next_frames = field(ui, ui.id().with("anim end"), frames, 52.0, "End", false);
    let next_fps = field(ui, ui.id().with("anim fps"), fps.round() as i32, 40.0, "fps", true);
    if next_frames.is_some() || next_fps.is_some() {
        let rate = next_fps.unwrap_or(fps.round() as i32).clamp(1, 240) as f32;
        let mut changed = sequence;
        changed.set_length((next_frames.unwrap_or(frames).max(1) as f32 / fps).clamp(0.1, 3600.0));
        changed.fps = rate;
        st.doc.edit_sequence(changed, true);
    }
}

/// Auto-key, snapping, the onion skin with its reach and the motion
/// trail.
pub fn switches(ui: &mut Ui, k: &Look, st: &mut State) {
    let record = icon_button(ui, k, icon::RECORD, st.anim.auto_key).on_hover_text("Auto-key");
    if st.anim.auto_key {
        glyph(ui.painter(), k, record.rect.center(), icon::RECORD, 16.0, k.t.stop);
    }
    if record.clicked() {
        st.anim.auto_key = !st.anim.auto_key;
    }
    if icon_button(ui, k, icon::MAGNET, st.anim.snap)
        .on_hover_text("Snap to frames")
        .clicked()
    {
        st.anim.snap = !st.anim.snap;
    }
    if icon_button(ui, k, icon::GHOST, st.anim.onion)
        .on_hover_text("Onion skin")
        .clicked()
    {
        st.anim.onion = !st.anim.onion;
    }
    if st.anim.onion {
        let reach = st.anim.onion_frames.round() as i32;
        if let Some(next) = whole(ui, k, ui.id().with("anim onion"), reach, 34.0) {
            st.anim.onion_frames = next.clamp(1, 30) as f32;
        }
    }
    if icon_button(ui, k, icon::PATH, st.anim.trail)
        .on_hover_text("Motion trail")
        .clicked()
    {
        st.anim.trail = !st.anim.trail;
    }
}

/// The loop range and a marker at the playhead.
pub fn range_and_marker(ui: &mut Ui, k: &Look, st: &mut State) {
    // The loop range and the markers are the scene's: a card open in
    // depth loops its pass.
    let scene = st.anim.open.is_none();
    ui.add_enabled_ui(scene, |ui| range_and_marker_of(ui, k, st));
}

fn range_and_marker_of(ui: &mut Ui, k: &Look, st: &mut State) {
    let on = range(st);
    if icon_button(ui, k, icon::BRACKETS_SQUARE, on.is_some())
        .on_hover_text("Loop range")
        .clicked()
    {
        let sequence = &st.doc.scene().sequence;
        let last = frame_of(sequence.length, sequence.fps.max(1.0));
        // The selected keys' reach, or the whole sequence.
        let frames: Vec<i32> = st.anim.selected.iter().map(|r| r.2).collect();
        let low = frames.iter().copied().min().unwrap_or(0);
        let high = frames.iter().copied().max().unwrap_or(last);
        let next = match on {
            Some(_) => None,
            None if high > low => Some([low, high]),
            None => Some([0, last]),
        };
        edit(st, false, |sequence| sequence.loop_range = next);
    }
    if let Some((from, to)) = range(st) {
        if let Some(next) = whole(ui, k, ui.id().with("anim in"), from, 40.0) {
            edit(st, true, |sequence| {
                sequence.loop_range = Some([next.clamp(0, to - 1), to])
            });
        }
        if let Some(next) = whole(ui, k, ui.id().with("anim out"), to, 40.0) {
            edit(st, true, |sequence| {
                sequence.loop_range = Some([from, next.max(from + 1)])
            });
        }
    }
    if icon_button(ui, k, icon::FLAG_PENNANT, false)
        .on_hover_text("Add marker")
        .clicked()
    {
        let here = now(st).round() as i32;
        add_marker(st, here);
    }
}

/// Puts a marker on a frame, unless one is there.
pub fn add_marker(st: &mut State, here: i32) {
    edit(st, false, |sequence| {
        if !sequence.markers.iter().any(|m| m.frame == here) {
            let name = format!("Marker {}", sequence.markers.len() + 1);
            sequence.markers.push(crate::sequence::Marker {
                frame: here,
                name,
                kind: Default::default(),
            });
            sequence.markers.sort_by_key(|m| m.frame);
        }
    });
}

/// Starts or ends the loop range on a frame; the other end stays, or is
/// the sequence's start or end when there is no range yet.
pub fn loop_end(st: &mut State, frame: i32, start: bool) {
    let sequence = &st.doc.scene().sequence;
    let last = frame_of(sequence.length, sequence.fps.max(1.0));
    let (from, to) = range(st).unwrap_or((0, last));
    let next = if start {
        [frame.min(to - 1).max(0), to]
    } else {
        [from, frame.max(from + 1)]
    };
    edit(st, false, |sequence| sequence.loop_range = Some(next));
}

/// What a frame of the time offers: a marker, the loop range's ends.
pub fn here_items(ui: &mut Ui, k: &Look, st: &mut State, frame: i32) {
    if widgets::menu_item(ui, k, icon::FLAG_PENNANT, "Add marker here", "", true) {
        add_marker(st, frame);
        ui.close();
    }
    if widgets::menu_item(ui, k, icon::BRACKETS_SQUARE, "Loop from here", "", true) {
        loop_end(st, frame, true);
        ui.close();
    }
    if widgets::menu_item(ui, k, icon::BRACKETS_SQUARE, "Loop to here", "", true) {
        loop_end(st, frame, false);
        ui.close();
    }
    if widgets::menu_item(ui, k, icon::X, "Clear loop range", "", range(st).is_some()) {
        edit(st, false, |sequence| sequence.loop_range = None);
        ui.close();
    }
}

/// The loop range, while playing stays in one.
pub fn range(st: &State) -> Option<(i32, i32)> {
    // A card open in depth shows its own clock, which the scene's range
    // is not on.
    if st.anim.open.is_some() {
        return None;
    }
    st.doc.scene().sequence.loop_range.map(|[from, to]| (from, to))
}

/// Changes the sequence's markers or loop range as one step of the
/// history, or with `held` as part of a drag's.
fn edit(st: &mut State, held: bool, change: impl FnOnce(&mut crate::sequence::Sequence)) {
    let mut sequence = st.doc.scene().sequence.clone();
    change(&mut sequence);
    st.doc.edit_sequence(sequence, held);
}

/// The eases a key may have, as the lists name them.
pub const EASES: [(Ease, &str, &str); 6] = [
    (Ease::Step, "Constant", icon::STAIRS),
    (Ease::Linear, "Linear", icon::LINE_SEGMENT),
    (Ease::EaseIn, "Ease in", icon::WAVE_SINE),
    (Ease::EaseOut, "Ease out", icon::WAVE_SINE),
    (Ease::Smooth, "Ease in-out", icon::WAVE_SINE),
    (Ease::Bezier, "Bezier", icon::BEZIER_CURVE),
];

/// The switch that makes drags scale the keys around the playhead.
pub fn scale_switch(ui: &mut Ui, k: &Look, st: &mut State) {
    if icon_button(ui, k, icon::ARROWS_OUT_LINE_HORIZONTAL, st.anim.scale)
        .on_hover_text("Scale around playhead")
        .clicked()
    {
        st.anim.scale = !st.anim.scale;
    }
}

/// Only the keyed rows, and the search, in what is left of the bar.
pub fn filter(ui: &mut Ui, k: &Look, st: &mut State, width: f32) {
    if icon_button(ui, k, icon::FUNNEL, st.anim.keyed_only)
        .on_hover_text("Keyed only")
        .clicked()
    {
        st.anim.keyed_only = !st.anim.keyed_only;
    }
    widgets::search(ui, k, &mut st.timeline_search, "Search", width);
}

/// A divider between a bar's groups.
pub fn gap(ui: &mut Ui, k: &Look) {
    bar_divider(ui, k);
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::project::Project;
    use crate::scene::{ObjectId, Scene};

    /// A scene with one character, and her id.
    fn scene() -> (State, ObjectId) {
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        (st, her)
    }

    /// The scene playing, then her playing alone, as her row's button
    /// starts it.
    fn alone(st: &mut State, her: ObjectId) {
        st.playback = Playback::Playing;
        st.clock = 0.25;
        super::super::toggle_solo(st, her);
        st.solo_time = 0.5;
    }

    #[test]
    fn a_character_alone_counts_as_playing() {
        let (mut st, her) = scene();
        assert!(!playing(&st));
        alone(&mut st, her);
        assert_eq!(st.playback, Playback::Paused);
        assert!(playing(&st));
    }

    #[test]
    fn stop_ends_everything_from_every_state() {
        for from in [Playback::Stopped, Playback::Playing, Playback::Paused] {
            let (mut st, _) = scene();
            st.playback = from;
            press(&mut st, Press::Stop);
            assert_eq!(st.playback, Playback::Stopped, "from {from:?}");
            assert!(!playing(&st));
        }
        // The top bar's stop, the transports' and the key all press Stop:
        // she stops playing alone too.
        let (mut st, her) = scene();
        alone(&mut st, her);
        press(&mut st, Press::Stop);
        assert_eq!(st.solo, None);
        assert_eq!(st.playback, Playback::Stopped);
        assert!(!playing(&st));
    }

    #[test]
    fn play_while_she_plays_alone_runs_one_clock() {
        let (mut st, her) = scene();
        alone(&mut st, her);
        press(&mut st, Press::Play);
        assert_eq!(st.solo, None);
        assert_eq!(st.playback, Playback::Playing);
    }

    #[test]
    fn pause_or_toggle_while_she_plays_alone_holds_her_frame() {
        for p in [Press::Pause, Press::Toggle] {
            let (mut st, her) = scene();
            alone(&mut st, her);
            let held = st.doc.scene().sequence.snap(0.5);
            press(&mut st, p);
            assert_eq!(st.solo, None, "{p:?}");
            assert_eq!(st.playback, Playback::Paused, "{p:?}");
            assert_eq!(st.clock, held, "{p:?}");
            assert!(!playing(&st));
        }
    }

    #[test]
    fn toggle_plays_and_pauses_the_scene() {
        let (mut st, _) = scene();
        press(&mut st, Press::Toggle);
        assert_eq!(st.playback, Playback::Playing);
        press(&mut st, Press::Toggle);
        assert_eq!(st.playback, Playback::Paused);
        press(&mut st, Press::Toggle);
        assert_eq!(st.playback, Playback::Playing);
    }

    #[test]
    fn pause_holds_resumes_and_does_nothing_while_stopped() {
        let (mut st, _) = scene();
        press(&mut st, Press::Pause);
        assert_eq!(st.playback, Playback::Stopped);
        press(&mut st, Press::Play);
        press(&mut st, Press::Pause);
        assert_eq!(st.playback, Playback::Paused);
        press(&mut st, Press::Pause);
        assert_eq!(st.playback, Playback::Playing);
    }
}
