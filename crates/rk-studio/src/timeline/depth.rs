// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A card open in depth: the Timeline shows that one animation alone, on
//! the card's own clock (one pass of its clip, at the clip's own speed),
//! while the viewport keeps showing the whole scene. Her cards lie as a
//! strip on top, to switch between; under the ruler are the card's rows
//! and keys, and under those the chosen bone's curves.
//!
//! The keys made here are the card's own (`CardLayer::keys`), so they
//! come round with every pass and move with the card; a premade clip's
//! file is never written. A card of keys alone (`Card::keyed`) is made
//! and keyed here. Cards and their layers are Renkatsu's own: the game
//! holds one animation per character.

use super::card_edit::{self, Clip};
use super::cards;
use super::time::Span;
use crate::scene::{Content, ObjectId};
use crate::sequence::{Card, Pass};
use crate::state::{Look, Playback, State};
use crate::theme::Theme;
use crate::widgets::{self, glyph, hair_h, hair_v};
use egui::{Align2, Color32, Id, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, Vec2};
use egui_phosphor::regular as icon;

/// The height of the strip of her cards.
pub const STRIP: f32 = 34.0;
/// The width the pass stepper takes of the ruler's corner.
pub const STEPPER: f32 = 78.0;
/// The height of the divider over the docked curves.
pub const DIVIDER: f32 = 5.0;
/// How long a card of keys alone starts out, in seconds.
const NEW_SECONDS: f32 = 2.0;

/// The card the panel is open on.
#[derive(Debug, Clone, PartialEq)]
pub struct Open {
    pub card: u32,
    pub object: ObjectId,
    /// The pass of the card shown, held while the scene's time is in it.
    pub pass: usize,
    /// The scene view's time (`Anim::fit`, `px`, `first`), to go back to.
    pub view: (bool, f32, f32),
    /// The height of the docked curves.
    pub curves: f32,
}

/// The open card and where the scene's time is on its clock.
#[derive(Debug, Clone, PartialEq)]
pub struct Lens {
    /// The card, without its layer: its keys stay in the sequence.
    pub card: Card,
    /// Whether the card has a layer, and whether its baked clip is on.
    pub edited: bool,
    pub baked: bool,
    pub object: ObjectId,
    pub pass: Pass,
    /// The pass shown, and how many the card shows any of.
    pub index: usize,
    pub count: usize,
    /// Seconds into the pass shown.
    pub seconds: f32,
    pub fps: f32,
}

impl Lens {
    /// The playhead's frame on the card's clock.
    pub fn frame(&self) -> f32 {
        self.seconds * self.fps
    }

    /// The scene's time where the pass shown is `clock` seconds in.
    pub fn scene_time(&self, clock: f32) -> f32 {
        self.card.start + self.card.seconds_at(self.pass, self.index, clock)
    }

    /// The seconds of the pass shown that the card plays: less than the
    /// whole pass where the card starts or ends inside it.
    pub fn played(&self) -> (f32, f32) {
        let from = self.card.seconds_at(self.pass, self.index, 0.0);
        let to = self.card.seconds_at(self.pass, self.index, self.pass.seconds);
        (
            self.card.clock_in(self.pass, self.index, from),
            self.card.clock_in(self.pass, self.index, to),
        )
    }

    /// The scene's times the pass shown starts and ends at.
    pub fn range(&self) -> (f32, f32) {
        (self.scene_time(0.0), self.scene_time(self.pass.seconds))
    }
}

/// One pass of a card's clock, from what is known of its clip.
pub fn pass_of(st: &State, object: ObjectId, card: &Card) -> Option<Pass> {
    let clip = cards::clip_of(st, object, card);
    card.pass(clip.map(|c: Clip| (c.fixed, c.loops, c.pass)))
}

/// Where the scene's time `clock` is on an open card's clock: the pass
/// held while the time is within it (so its end is not the next one's
/// start), else the pass under the time.
pub fn lens_of(open: &Open, card: &Card, pass: Pass, clock: f32, fps: f32) -> Lens {
    let count = card.passes(pass);
    let into = clock - card.start;
    let held = open.pass.min(count - 1);
    let slack = 1e-4;
    let (from, to) = (
        card.seconds_at(pass, held, 0.0),
        card.seconds_at(pass, held, pass.seconds),
    );
    let index = if into >= from - slack && into <= to + slack {
        held
    } else {
        card.clock(pass, into).0
    };
    Lens {
        card: Card {
            layer: None,
            clip: card.clip.clone(),
            sound: None,
            ..*card
        },
        edited: card.layer.is_some(),
        baked: card.baked_on().is_some(),
        object: open.object,
        pass,
        index,
        count,
        seconds: card.clock_in(pass, index, into),
        fps,
    }
}

/// The card open in depth, with the scene's time on its clock. A clip
/// not known yet shows as one pass the card's length.
pub fn lens(st: &State) -> Option<Lens> {
    let open = st.anim.open.as_ref()?;
    let sequence = &st.doc.scene().sequence;
    let (object, card) = sequence.card(open.card)?;
    let pass = pass_of(st, object, card).unwrap_or(Pass {
        seconds: card.length * card.speed.max(1e-4),
        loops: false,
        from: 0.0,
    });
    Some(lens_of(open, card, pass, st.clock, sequence.fps.max(1.0)))
}

/// Opens a card in depth, or switches to it from another: the panel
/// shows it alone, the playhead stays where it is when it is inside the
/// card and comes into it when not, and its character is the one worked
/// on. A card of keys alone puts the editor in the Pose mode, with
/// forward kinematics on, so that her bones and their keys show.
pub fn open(st: &mut State, id: u32) {
    let sequence = &st.doc.scene().sequence;
    let frame = 1.0 / sequence.fps.max(1.0);
    let Some((object, card)) = sequence.card(id).map(|(o, c)| (o, c.clone())) else {
        return;
    };
    // A sound card has no animation to open.
    if card.is_sound() {
        return;
    }
    if st.anim.open.as_ref().is_some_and(|o| o.card == id) {
        return;
    }
    let (view, curves) = match &st.anim.open {
        Some(was) => (was.view, was.curves),
        None => ((st.anim.fit, st.anim.px, st.anim.first), 150.0),
    };
    st.anim.open = Some(Open {
        card: id,
        object,
        pass: 0,
        view,
        curves,
    });
    st.anim.fit = true;
    st.anim.selected.clear();
    st.anim.drag = None;
    st.anim.card_drag = None;
    st.anim.cards = [id].into_iter().collect();
    st.doc.selected = Some(object);
    // A character playing alone hands her time to the scene's playhead.
    if st.solo.take().is_some() {
        st.clock = st.solo_time;
    }
    if card.is_keyed() {
        pose_by_hand(st, object);
    }
    // The playhead comes into the card.
    let end = (card.end() - frame).max(card.start);
    if st.clock < card.start || st.clock > card.end() {
        st.clock = st.clock.clamp(card.start, end);
        if st.playback == Playback::Stopped {
            st.playback = Playback::Paused;
        }
    }
    sync(st);
}

/// The Pose mode, and forward kinematics on for a character whose pose by
/// hand has it off: what keying her bones in a card needs.
fn pose_by_hand(st: &mut State, object: ObjectId) {
    if let Some(pose) = crate::modes::MODES.iter().position(|m| m.name == "Pose") {
        if st.mode != pose {
            st.mode = pose;
            st.palette_open = true;
        }
    }
    let fk = matches!(
        st.doc.scene().get(object).map(|o| &o.content),
        Some(Content::Character { pose_layer: Some(l), .. }) if l.fk_on
    );
    if !fk && st.doc.selected == Some(object) {
        crate::viewport::edit_fk_layer(st, |l| l.fk_on = true);
    }
}

/// Goes back to the scene: its time as it was shown, the playhead on a
/// frame of it.
pub fn close(st: &mut State) {
    let Some(open) = st.anim.open.take() else { return };
    (st.anim.fit, st.anim.px, st.anim.first) = open.view;
    st.anim.selected.clear();
    st.anim.drag = None;
    if st.playback != Playback::Playing {
        st.clock = st.doc.scene().sequence.snap(st.clock);
    }
}

/// Each frame: a card that is gone (deleted, or undone) closes the view,
/// and the pass under the playhead is the one held.
pub fn sync(st: &mut State) {
    let Some(open) = &st.anim.open else { return };
    let owner = st.doc.scene().sequence.card(open.card).map(|(o, _)| o);
    if owner != Some(open.object) {
        close(st);
        return;
    }
    if let Some(index) = lens(st).map(|l| l.index) {
        if let Some(open) = &mut st.anim.open {
            open.pass = index;
        }
    }
}

/// Goes `by` passes on in the open card, the playhead staying where it
/// is in the pass.
pub fn step_pass(st: &mut State, by: i32) {
    let Some(lens) = lens(st) else { return };
    let index = (lens.index as i32 + by).clamp(0, lens.count as i32 - 1) as usize;
    if index == lens.index {
        return;
    }
    let at = lens.card.start + lens.card.seconds_at(lens.pass, index, lens.seconds);
    if let Some(open) = &mut st.anim.open {
        open.pass = index;
    }
    st.clock = at;
    if st.playback == Playback::Playing {
        st.playback = Playback::Paused;
    }
}

/// The scene's times playing stays between while a card is open: the
/// pass shown, over and over, so an edit is seen coming round.
pub fn play_range(st: &State) -> Option<(f32, f32)> {
    let (from, to) = lens(st)?.range();
    (to - from > 1e-3).then_some((from, to))
}

/// Makes a card of keys alone for a character at `t`, in the gap there,
/// with her pose by hand as its first key, and opens it. Returns its
/// number, or None where a card is in the way.
pub fn new_animation(st: &mut State, object: ObjectId, t: f32) -> Option<u32> {
    let mut sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    let frame = 1.0 / fps;
    let t = ((t * fps).round() / fps).max(0.0);
    let room = match card_edit::gap_at(&sequence, object, t) {
        Some((_, next)) => next.map_or(NEW_SECONDS, |n| NEW_SECONDS.min(n - t)),
        None => 0.0,
    };
    if room < frame {
        st.say("A card is here");
        return None;
    }
    let keyed = sequence.cards(object).iter().filter(|c| c.is_keyed()).count();
    let name = format!("Animation {}", keyed + 1);
    let mut card = Card::keyed(0, t, room, room, &name);
    // The pose by hand as it shows now is where the animation starts.
    let near = sequence.near();
    if let Some(layer) = &mut card.layer {
        for bone in pose_names(st, object) {
            let edit = crate::keying::shown(st, object, &bone);
            rk_chara::keys::set(&mut layer.keys, &bone, 0.0, edit, near);
        }
    }
    let owner = st.doc.scene().get(object).map(|o| o.name.clone()).unwrap_or_default();
    let id = sequence.put_card(object, &owner, card);
    st.doc.end_gesture();
    // Forward kinematics comes on in the same step, for her bones' keys
    // to show and pose her.
    if let Some(mut her) = st.doc.scene().get(object).cloned() {
        if let Content::Character { pose_layer, .. } = &mut her.content {
            let layer = pose_layer.get_or_insert_with(Default::default);
            if !layer.fk_on {
                layer.fk_on = true;
                st.doc.edit(her, true);
            }
        }
    }
    st.doc.edit_sequence(sequence, false);
    st.clock = t;
    if st.playback != Playback::Paused {
        st.playback = Playback::Paused;
    }
    open(st, id);
    Some(id)
}

/// The bones and, while IK is on, the targets a character's pose by hand
/// holds an edit for.
fn pose_names(st: &State, object: ObjectId) -> Vec<String> {
    match st.doc.scene().get(object).map(|o| &o.content) {
        Some(Content::Character {
            pose_layer: Some(l), ..
        }) => {
            let mut all: Vec<String> = l.fk.keys().cloned().collect();
            if l.ik_on && l.ik.len() == rk_chara::pose::IK_TARGETS {
                all.extend((0..rk_chara::pose::IK_TARGETS).map(rk_chara::pose::ik_key));
            }
            all
        }
        _ => Vec::new(),
    }
}

/// Sets how many frames one pass of the open card of keys lasts. A card
/// that was one pass long stays one pass long.
pub fn set_pass_frames(st: &mut State, frames: i32) {
    let Some(lens) = lens(st).filter(|l| l.card.is_keyed()) else {
        return;
    };
    let mut sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    let seconds = frames.max(1) as f32 / fps;
    let id = lens.card.id;
    if let Some(card) = sequence
        .tracks
        .iter_mut()
        .flat_map(|t| &mut t.cards)
        .find(|c| c.id == id)
    {
        let whole = (card.length * card.speed - lens.pass.seconds).abs() < 0.5 / fps;
        card.layer.get_or_insert_with(Default::default).length = seconds;
        if whole {
            card.length = seconds / card.speed.max(1e-4);
        }
    }
    sequence.tidy();
    st.doc.edit_sequence(sequence, true);
}

/// What the ruler offers in a card: the way back, and the passes.
pub fn ruler_items(ui: &mut Ui, k: &Look, st: &mut State) {
    if widgets::menu_item(ui, k, icon::ARROW_LEFT, "Back to scene", "Esc", true) {
        close(st);
        ui.close();
        return;
    }
    let Some(lens) = lens(st) else { return };
    if lens.count > 1 {
        ui.separator();
        if widgets::menu_item(ui, k, icon::CARET_LEFT, "Previous pass", "", lens.index > 0) {
            step_pass(st, -1);
            ui.close();
        }
        if widgets::menu_item(ui, k, icon::CARET_RIGHT, "Next pass", "", lens.index + 1 < lens.count) {
            step_pass(st, 1);
            ui.close();
        }
    }
}

/// The strip on top: the way back to the scene and whose cards these
/// are at the left, her cards over the scene's time at the right, the
/// open one lit. A click on another card switches to it. `object` is the
/// character whose strip it is, kept while the strip closes.
pub fn strip(ui: &mut Ui, k: &Look, st: &mut State, left: Rect, right: Rect, object: ObjectId, id: Id) {
    let t = &k.t;
    let whole = left.union(right);
    let p = ui.painter().with_clip_rect(whole);
    // A tone of its own and a divider under it: the scene's time here, the
    // card's on the ruler below, never read as one.
    p.rect_filled(whole, 0.0, t.well);
    hair_h(&p, whole.left(), whole.right(), whole.bottom() - 2.0, t.divider);
    hair_h(&p, whole.left(), whole.right(), whole.bottom() - 1.0, t.border);
    if whole.height() < 4.0 {
        return;
    }
    let y = whole.bottom() - STRIP / 2.0;
    // Back to the scene.
    let font = k.font();
    let text_w = widgets::text_width(ui, "Scene", font.clone());
    let back = Rect::from_min_size(
        Pos2::new(left.left() + 8.0, y - k.field() / 2.0),
        Vec2::new(text_w + 36.0, k.field()),
    );
    let resp = ui
        .interact(back.intersect(whole), id.with("back"), Sense::click())
        .on_hover_text("Back to scene");
    let lit = widgets::eased_on(ui.ctx(), id.with("back lit"), resp.hovered(), 0.12);
    widgets::boxed(&p, back, k.radius(), t.input.lerp_to_gamma(t.control, lit), t.border);
    let ink = t.text.lerp_to_gamma(t.text_bright, lit);
    glyph(&p, k, Pos2::new(back.left() + 14.0, y), icon::ARROW_LEFT, 13.0, ink);
    p.text(
        Pos2::new(back.left() + 26.0, y),
        Align2::LEFT_CENTER,
        "Scene",
        font,
        ink,
    );
    if resp.clicked() {
        close(st);
    }
    // Whose cards.
    if let Some(owner) = st.doc.scene().get(object) {
        let names = p.with_clip_rect(Rect::from_min_max(
            Pos2::new(back.right() + 6.0, whole.top()),
            Pos2::new(left.right() - 4.0, whole.bottom()),
        ));
        let kind = owner.kind();
        glyph(
            &names,
            k,
            Pos2::new(back.right() + 18.0, y),
            kind.glyph(),
            13.0,
            kind.color(),
        );
        names.text(
            Pos2::new(back.right() + 30.0, y),
            Align2::LEFT_CENTER,
            &owner.name,
            k.small(),
            t.text,
        );
    }
    // Her cards, over the scene's time.
    let sequence = st.doc.scene().sequence.clone();
    let cards = sequence.cards(object);
    let end = cards.iter().map(Card::end).fold(sequence.length, f32::max).max(0.1);
    let lane = Rect::from_min_max(
        Pos2::new(right.left() + 8.0, whole.bottom() - STRIP + 5.0),
        Pos2::new(right.right() - 8.0, whole.bottom() - 7.0),
    );
    if lane.width() < 20.0 {
        return;
    }
    let x_of = |seconds: f32| lane.left() + seconds / end * lane.width();
    let p = p.with_clip_rect(right.intersect(whole));
    let open = st.anim.open.as_ref().map(|o| o.card);
    let pointer = ui.input(|i| i.pointer.hover_pos());
    for card in cards {
        let cid = id.with(("card", card.id));
        let from = widgets::eased(ui.ctx(), cid.with("from"), x_of(card.start), 0.14);
        let to = widgets::eased(ui.ctx(), cid.with("to"), x_of(card.end()), 0.14);
        let rect = Rect::from_min_max(
            Pos2::new(from + 0.5, lane.top()),
            Pos2::new((to - 1.5).max(from + 3.0), lane.bottom()),
        );
        let resp = ui.interact(rect.intersect(whole), cid, Sense::click());
        let on = open == Some(card.id);
        let hovered = resp.hovered() || pointer.is_some_and(|at| rect.contains(at) && whole.contains(at));
        let hover = widgets::eased_on(ui.ctx(), cid.with("hover"), hovered, 0.12);
        let chosen = widgets::eased_on(ui.ctx(), cid.with("open"), on, 0.18);
        let tint = cards::tint_of(card, cards::clip_of(st, object, card));
        // The others stay back; the pointer brings one forward.
        let alpha = if card.off { 0.35 } else { 1.0 };
        let fill = (30.0 + 46.0 * chosen + 26.0 * hover) * alpha;
        let line = (90.0 + 130.0 * chosen.max(hover)) * alpha;
        p.rect_filled(rect, 3.0, Theme::glass(tint, fill as u8));
        p.rect_stroke(
            rect,
            3.0,
            Stroke::new(1.0, Theme::glass(tint, line as u8)),
            StrokeKind::Inside,
        );
        let inner = p.with_clip_rect(rect.shrink2(Vec2::new(3.0, 0.0)).intersect(p.clip_rect()));
        let ink = t.text_dim.lerp_to_gamma(t.text_bright, chosen.max(hover));
        let mark = if card.is_keyed() {
            icon::DIAMONDS_FOUR
        } else {
            icon::FILM_REEL
        };
        glyph(&inner, k, Pos2::new(rect.left() + 11.0, y), mark, 11.0, ink);
        let edited = card.layer.as_ref().is_some_and(|l| !l.keys.is_empty()) && rect.width() > 70.0;
        let room = rect.right() - 4.0 - (rect.left() + 20.0) - if edited { 16.0 } else { 0.0 };
        widgets::elided_text(
            &inner,
            Pos2::new(rect.left() + 20.0, y),
            &card.clip.name,
            k.small(),
            ink,
            room,
        );
        if edited {
            glyph(
                &inner,
                k,
                Pos2::new(rect.right() - 10.0, y),
                icon::PENCIL_SIMPLE,
                11.0,
                Theme::glass(ink, 190),
            );
        }
        if chosen > 0.0 {
            p.rect_stroke(
                rect,
                3.0,
                Stroke::new(1.5, Theme::glass(t.select_bright, (255.0 * chosen) as u8)),
                StrokeKind::Outside,
            );
        }
        if resp.clicked() {
            self::open(st, card.id);
        }
        let other = card.id;
        resp.context_menu(|ui| {
            if !on && widgets::menu_item(ui, k, icon::ARROW_SQUARE_IN, "Open", "", true) {
                self::open(st, other);
                ui.close();
            }
            if widgets::menu_item(ui, k, icon::ARROW_LEFT, "Back to scene", "Esc", true) {
                close(st);
                ui.close();
            }
        });
    }
    // Where the pass shown lies in the scene, and the scene's time.
    if let Some(lens) = lens(st) {
        let (from, to) = lens.range();
        let from = widgets::eased(ui.ctx(), id.with("pass from"), x_of(from), 0.14);
        let to = widgets::eased(ui.ctx(), id.with("pass to"), x_of(to), 0.14);
        p.rect_filled(
            Rect::from_min_max(
                Pos2::new(from, lane.bottom() + 1.0),
                Pos2::new(to.max(from + 2.0), lane.bottom() + 3.0),
            ),
            1.0,
            t.select_bright,
        );
    }
    let now = x_of(st.clock.clamp(0.0, end)).round();
    hair_v(&p, now, lane.top() - 2.0, lane.bottom() + 3.0, t.select);
}

/// The pass stepper in the ruler's corner: the pass shown of how many,
/// between two arrows.
pub fn stepper(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect, id: Id) {
    let t = &k.t;
    let Some(lens) = lens(st) else { return };
    let p = ui.painter().with_clip_rect(rect);
    let y = rect.center().y - 1.0;
    hair_v(&p, rect.left(), rect.top() + 5.0, rect.bottom() - 6.0, t.border);
    let text = format!("{} / {}", lens.index + 1, lens.count);
    p.text(
        Pos2::new(rect.center().x + 1.0, y),
        Align2::CENTER_CENTER,
        text,
        k.small(),
        if lens.count > 1 { t.text } else { t.text_dim },
    );
    for (x, mark, by, tip) in [
        (rect.left() + 12.0, icon::CARET_LEFT, -1, "Previous pass"),
        (rect.right() - 11.0, icon::CARET_RIGHT, 1, "Next pass"),
    ] {
        let at = Rect::from_center_size(Pos2::new(x, y), Vec2::splat(18.0));
        let can = (lens.index as i32 + by) >= 0 && (lens.index as i32 + by) < lens.count as i32;
        let resp = ui.interact(at, id.with(mark), Sense::click());
        let resp = if can { resp.on_hover_text(tip) } else { resp };
        let lit = widgets::eased_on(ui.ctx(), id.with((mark, "lit")), can && resp.hovered(), 0.12);
        if lit > 0.0 {
            p.rect_filled(at, k.radius(), Theme::glass(t.control, (255.0 * lit) as u8));
        }
        let ink = if can {
            t.text_dim.lerp_to_gamma(t.text_bright, lit)
        } else {
            Theme::glass(t.text_dim, 90)
        };
        glyph(&p, k, at.center(), mark, 10.0, ink);
        if can && resp.clicked() {
            step_pass(st, by);
        }
    }
}

/// The open card in the lane of its own row: one pass as a bar over the
/// card's clock, the part the card plays of it full, the rest faint.
pub fn clip_lane(ui: &Ui, k: &Look, st: &State, span: &Span, lane: Rect, lens: &Lens) {
    let t = &k.t;
    let p = ui.painter().with_clip_rect(lane.intersect(span.rect));
    let (top, bottom) = (lane.top() + 3.0, lane.bottom() - 4.0);
    let clip = cards::clip_of(st, lens.object, &lens.card).filter(|_| !lens.card.is_keyed());
    let tint = cards::tint_of(&lens.card, clip);
    let rect = Rect::from_min_max(
        Pos2::new(span.x(0.0) + 0.5, top),
        Pos2::new(span.x(span.frames as f32) - 0.5, bottom),
    );
    let dim = lens.card.off || lens.baked;
    let (fill, line, ink) = if dim {
        (Theme::glass(tint, 22), Theme::glass(tint, 70), t.text_dim)
    } else {
        (Theme::glass(tint, 70), Theme::glass(tint, 200), t.text_bright)
    };
    p.rect_filled(rect, 3.0, Theme::glass(tint, 22));
    let (from, to) = lens.played();
    let played = Rect::from_min_max(
        Pos2::new(span.x(from * lens.fps) + 0.5, top),
        Pos2::new(span.x(to * lens.fps) - 0.5, bottom),
    );
    p.rect_filled(played.intersect(rect), 3.0, fill);
    p.rect_stroke(rect, 3.0, Stroke::new(1.0, line), StrokeKind::Inside);
    let inner = p.with_clip_rect(rect.shrink2(Vec2::new(2.0, 0.0)).intersect(p.clip_rect()));
    let y = rect.center().y;
    let left = rect.left().max(lane.left() + 2.0) + 4.0;
    let mark = if lens.card.is_keyed() {
        icon::DIAMONDS_FOUR
    } else {
        icon::FILM_REEL
    };
    glyph(&inner, k, Pos2::new(left + 7.0, y), mark, 12.0, ink);
    inner.text(
        Pos2::new(left + 17.0, y),
        Align2::LEFT_CENTER,
        &lens.card.clip.name,
        k.small(),
        ink,
    );
    let mut x = rect.right().min(lane.right()) - 7.0;
    for (has, mark) in [
        (lens.card.off, icon::EYE_SLASH),
        (lens.edited, icon::PENCIL_SIMPLE),
        (lens.card.group.is_some(), icon::LINK_SIMPLE),
    ] {
        if has {
            glyph(&inner, k, Pos2::new(x - 5.0, y), mark, 11.0, Theme::glass(ink, 190));
            x -= 15.0;
        }
    }
}

/// The names beside the docked curves: the bone or value, and a line
/// each axis in its colour.
pub fn legend(ui: &Ui, k: &Look, st: &State, rect: Rect, object: ObjectId) {
    let t = &k.t;
    let p = ui.painter().with_clip_rect(rect);
    p.rect_filled(rect, 0.0, t.well);
    let names = super::graph::plotted(st, object);
    let mut y = rect.top() + 16.0;
    for name in &names {
        let (label, axes) = super::graph::legend_of(name);
        p.text(
            Pos2::new(rect.left() + 24.0, y),
            Align2::LEFT_CENTER,
            label,
            k.bold(k.d.text),
            t.text_bright,
        );
        y += 20.0;
        let count = axes.len();
        for (axis, text) in axes.into_iter().enumerate() {
            let color: Color32 = if count == 1 { t.text_bright } else { t.axis[axis] };
            p.rect_filled(
                Rect::from_center_size(Pos2::new(rect.left() + 46.0, y), Vec2::splat(7.0)),
                1.5,
                color,
            );
            p.text(
                Pos2::new(rect.left() + 58.0, y),
                Align2::LEFT_CENTER,
                text,
                k.small(),
                t.text,
            );
            y += 18.0;
        }
        y += 4.0;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::keying;
    use crate::project::Project;
    use crate::scene::Scene;
    use glam::Quat;
    use rk_chara::pose::BoneEdit;

    const NECK: &str = "cf_j_neck";

    fn turned(degrees: f32) -> BoneEdit {
        BoneEdit {
            rot: Quat::from_rotation_y(degrees.to_radians()),
            ..BoneEdit::default()
        }
    }

    /// A character with a card of keys alone from 1 s, three passes of
    /// 2 s, and its number.
    fn keyed_scene() -> (State, ObjectId, u32) {
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        let mut sequence = st.doc.scene().sequence.clone();
        let id = sequence.put_card(her, "Her", Card::keyed(0, 1.0, 6.0, 2.0, "Wave"));
        st.doc.edit_sequence(sequence, false);
        (st, her, id)
    }

    fn layer_keys(st: &State, id: u32) -> rk_chara::keys::Keys {
        let (_, card) = st.doc.scene().sequence.card(id).unwrap();
        card.layer.as_ref().map(|l| l.keys.clone()).unwrap_or_default()
    }

    #[test]
    fn the_playhead_in_depth_is_on_the_cards_clock() {
        let (mut st, _, id) = keyed_scene();
        st.clock = 4.5;
        open(&mut st, id);
        let lens = lens(&st).unwrap();
        // 3.5 s into the card: the second pass, 1.5 s in.
        assert_eq!((lens.index, lens.count), (1, 3));
        assert!((lens.seconds - 1.5).abs() < 1e-5);
        assert_eq!(super::super::now(&st).round(), 45.0);
        assert_eq!(super::super::place(&st).last, 60);
        // The ruler's end is the end of the pass shown, not the next
        // pass's start.
        super::super::go_to(&mut st, 2.0);
        assert!((st.clock - 5.0).abs() < 1e-5);
        let lens = super::lens(&st).unwrap();
        assert_eq!(lens.index, 1);
        assert!((lens.seconds - 2.0).abs() < 1e-5);
        // A step goes a pass on and keeps the place in it.
        super::super::go_to(&mut st, 0.5);
        step_pass(&mut st, 1);
        assert!((st.clock - 5.5).abs() < 1e-5);
        assert_eq!(super::lens(&st).unwrap().index, 2);
        // Playing stays in the pass shown.
        assert_eq!(play_range(&st), Some((5.0, 7.0)));
    }

    #[test]
    fn opening_keeps_a_playhead_inside_the_card_and_brings_one_outside_in() {
        // Inside the card (1 s to 7 s): it stays.
        let (mut st, her, id) = keyed_scene();
        st.clock = 5.25;
        open(&mut st, id);
        assert_eq!(st.clock, 5.25);
        close(&mut st);
        // Before it: to its start.
        st.clock = 0.5;
        open(&mut st, id);
        assert_eq!(st.clock, 1.0);
        close(&mut st);
        // Playing alone, her own time is where it was.
        st.clock = 0.2;
        st.solo = Some(her);
        st.solo_time = 3.0;
        open(&mut st, id);
        assert_eq!((st.solo, st.clock), (None, 3.0));
    }

    #[test]
    fn a_card_of_keys_opens_in_the_pose_mode_with_fk_on() {
        let (mut st, her, id) = keyed_scene();
        open(&mut st, id);
        assert_eq!(crate::modes::MODES[st.mode].name, "Pose");
        let fk = matches!(
            st.doc.scene().get(her).map(|o| &o.content),
            Some(Content::Character { pose_layer: Some(l), .. }) if l.fk_on
        );
        assert!(fk);
    }

    #[test]
    fn edits_in_depth_go_to_the_card_and_undo() {
        let (mut st, her, id) = keyed_scene();
        // A key of the scene, made before the card is opened.
        st.clock = 0.5;
        st.anim.auto_key = true;
        keying::write(&mut st, her, "cf_j_head", turned(5.0), false);
        st.clock = 3.5;
        open(&mut st, id);
        // Auto-key writes into the open card, on its clock: 0.5 s into
        // the second pass.
        keying::write(&mut st, her, NECK, turned(30.0), false);
        let keys = layer_keys(&st, id);
        assert_eq!(keys[NECK].len(), 1);
        assert!((keys[NECK][0].time - 0.5).abs() < 1e-5);
        let track = st.doc.scene().sequence.track(her).unwrap();
        assert!(!track.keys.contains_key(NECK), "the scene's keys are left alone");
        assert!(track.keys.contains_key("cf_j_head"));
        assert!(keying::keyed(&st, her, NECK));
        assert!(
            !keying::keyed(&st, her, "cf_j_head"),
            "a scene key is not a key of the card"
        );
        // What shows is the card's key, in every pass.
        for clock in [1.5, 3.5, 5.5] {
            st.clock = clock;
            let shown = keying::shown(&st, her, NECK);
            assert!((shown.rot.dot(turned(30.0).rot).abs() - 1.0).abs() < 1e-5, "{clock}");
        }
        // Moved with the sheet's tools, deleted, and each undone.
        st.clock = 3.5;
        st.anim.selected.insert((her, NECK.to_owned(), 15));
        crate::timeline::sheet::retime(&mut st, |_| 45, false);
        assert!((layer_keys(&st, id)[NECK][0].time - 1.5).abs() < 1e-5);
        crate::timeline::sheet::delete(&mut st);
        assert!(layer_keys(&st, id).is_empty());
        st.doc.undo();
        assert!((layer_keys(&st, id)[NECK][0].time - 1.5).abs() < 1e-5);
        st.doc.undo();
        assert!((layer_keys(&st, id)[NECK][0].time - 0.5).abs() < 1e-5);
        st.doc.undo();
        assert!(layer_keys(&st, id).is_empty());
        sync(&mut st);
        assert!(st.anim.open.is_some(), "the card is still there");
        // Forward kinematics, which opening the card of keys switched on,
        // and the card itself undone: the view goes back to the scene.
        st.doc.undo();
        st.doc.undo();
        st.doc.undo();
        assert!(st.doc.scene().sequence.card(id).is_none());
        sync(&mut st);
        assert!(st.anim.open.is_none());
    }

    #[test]
    fn switching_cards_keeps_the_scene_view_to_go_back_to() {
        let (mut st, her, first) = keyed_scene();
        let mut sequence = st.doc.scene().sequence.clone();
        let second = sequence.put_card(her, "Her", Card::keyed(0, 8.0, 2.0, 1.0, "Nod"));
        st.doc.edit_sequence(sequence, false);
        (st.anim.fit, st.anim.px, st.anim.first) = (false, 7.0, 12.0);
        st.clock = 2.0;
        open(&mut st, first);
        st.anim.selected.insert((her, NECK.to_owned(), 3));
        (st.anim.fit, st.anim.px) = (false, 20.0);
        open(&mut st, second);
        let now = st.anim.open.clone().unwrap();
        assert_eq!((now.card, now.object, now.view), (second, her, (false, 7.0, 12.0)));
        assert!(st.anim.selected.is_empty(), "keys of the other card are not selected");
        assert!(st.anim.fit, "the card is fitted");
        assert!(st.clock >= 8.0 && st.clock < 10.0, "the playhead came into it");
        assert_eq!(lens(&st).unwrap().pass.seconds, 1.0);
        // Keys now go to the second card.
        st.anim.auto_key = true;
        keying::write(&mut st, her, NECK, turned(10.0), false);
        assert!(layer_keys(&st, first).is_empty());
        assert_eq!(layer_keys(&st, second)[NECK].len(), 1);
        close(&mut st);
        assert_eq!((st.anim.fit, st.anim.px, st.anim.first), (false, 7.0, 12.0));
        assert!(st.anim.open.is_none());
        // Back in the scene an edit of that bone keys the scene.
        keying::write(&mut st, her, NECK, turned(20.0), false);
        assert_eq!(layer_keys(&st, second)[NECK].len(), 1);
        assert!(st.doc.scene().sequence.track(her).unwrap().keys.contains_key(NECK));
    }

    #[test]
    fn a_new_animation_is_a_card_of_keys_with_the_pose_as_its_first() {
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        keying::write(&mut st, her, NECK, turned(15.0), false);
        let id = new_animation(&mut st, her, 3.0).unwrap();
        let (owner, card) = st.doc.scene().sequence.card(id).unwrap();
        assert_eq!(owner, her);
        assert!(card.is_keyed());
        assert_eq!((card.start, card.length), (3.0, NEW_SECONDS));
        let layer = card.layer.clone().unwrap();
        assert_eq!(layer.length, NEW_SECONDS);
        assert_eq!(layer.keys[NECK][0].time, 0.0);
        assert_eq!(layer.keys[NECK][0].edit, turned(15.0));
        assert_eq!(st.anim.open.as_ref().map(|o| o.card), Some(id));
        assert_eq!(st.clock, 3.0);
        // No second one over it.
        assert!(new_animation(&mut st, her, 3.5).is_none());
        // Its pass made longer takes the card with it.
        set_pass_frames(&mut st, 90);
        let (_, card) = st.doc.scene().sequence.card(id).unwrap();
        assert_eq!((card.length, card.layer.as_ref().unwrap().length), (3.0, 3.0));
        // One step back takes the card away.
        st.doc.end_gesture();
        st.doc.undo();
        st.doc.undo();
        assert!(st.doc.scene().sequence.card(id).is_none());
    }
}
