// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The cards on a character's Animation row: drawn one row high in the
//! kind's colour with their name, a notch a pass, how many passes and
//! small marks; selected by a click, with Shift or in a box; moved,
//! trimmed and stretched by a drag that snaps to what is near; given to
//! and taken from the library; and their menus. Every edit goes through
//! `card_edit`, one step of the history each.

use super::card_edit::{self, Clip, Drag, Grip};
use super::now;
use super::time::Span;
use crate::scene::ObjectId;
use crate::sequence::{After, Card, Sequence};
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, glyph, hair_h, hair_v};
use egui::{Align2, Color32, Id, Painter, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, Vec2};
use egui_phosphor::regular as icon;

/// How long a card takes to settle where it is put, in seconds.
const SETTLE: f32 = 0.14;
/// The points either end of a card that trim it.
const EDGE: f32 = 6.0;
/// The points within which an edge snaps.
const REACH: f32 = 8.0;
/// The least of a card's name that stays in sight before the marks at
/// its right end give way.
const NAME_KEPT: f32 = 36.0;
/// The room a mark at a card's right end takes.
const MARK: f32 = 15.0;

/// A card as drawn this frame.
#[derive(Debug, Clone, Copy)]
pub struct Drawn {
    pub rect: Rect,
    pub id: u32,
}

/// What is known of a card's clip: the clip read for it, else what its
/// file says of itself.
pub fn clip_of(st: &State, object: ObjectId, card: &Card) -> Option<Clip> {
    if card.is_sound() {
        return sound_clip(card);
    }
    // A card of keys alone: its layer's length, over and over.
    if card.is_keyed() {
        return card.pass(None).map(|pass| Clip {
            pass: pass.seconds,
            loops: true,
            fixed: false,
        });
    }
    let read = st.live.as_ref().and_then(|l| l.card_clip(object, card));
    let (fixed, loops, pass) = match read {
        Some(read) => read,
        None => {
            let meta = st.animations.of(&card.clip)?.meta.as_ref()?;
            (meta.is_static(), meta.loops, meta.seconds)
        }
    };
    Some(Clip {
        pass,
        loops: loops || card.clip.force_loop,
        fixed,
    })
}

/// What the edits know of a sound card's sound: a pass of one second
/// that does not start over, so that its clip-in is in seconds and a
/// trim keeps the sound under the rest of the card.
pub fn sound_clip(card: &Card) -> Option<Clip> {
    card.is_sound().then_some(Clip {
        pass: 1.0,
        loops: false,
        fixed: false,
    })
}

/// The clip of a card of the scene's sequence, found by its number.
fn clip_by_id(st: &State, sequence: &Sequence, card: &Card) -> Option<Clip> {
    let (object, _) = sequence.card(card.id)?;
    clip_of(st, object, card)
}

/// The seconds of the playhead.
fn playhead(st: &State) -> f32 {
    now(st) / st.doc.scene().sequence.fps.max(1.0)
}

/// What the edges of cards snap to: the edges of the cards that stay,
/// the playhead, the markers, the keys and the lines, the start and the
/// end. Nothing while snapping is off.
fn snaps(st: &State, going: &[u32], rippled: &[(ObjectId, f32)]) -> Vec<f32> {
    if !st.anim.snap {
        return Vec::new();
    }
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let mut out = vec![0.0, sequence.length, playhead(st)];
    out.extend(sequence.markers.iter().map(|m| m.frame as f32 / fps));
    for track in &sequence.tracks {
        let cards = track.cards.iter().filter(|c| !going.contains(&c.id));
        out.extend(cards.flat_map(|c| [c.start, c.end()]));
        // The keys and lines a ripple moves along are no mark to snap to.
        let from = rippled
            .iter()
            .find(|(o, _)| *o == track.object)
            .map_or(f32::MAX, |r| r.1);
        let staying = |t: &f32| *t < from - sequence.near();
        out.extend(rk_chara::keys::times(&track.keys).into_iter().filter(staying));
        out.extend(track.voice.iter().map(|k| k.time).filter(staying));
    }
    out
}

/// Changes the sequence as one step of the history, and forgets the
/// selected cards that are gone.
fn edit(st: &mut State, change: impl FnOnce(&mut Sequence)) {
    let mut sequence = st.doc.scene().sequence.clone();
    change(&mut sequence);
    sequence.tidy();
    st.doc.end_gesture();
    st.doc.edit_sequence(sequence, false);
    prune(st);
}

/// Forgets the selected cards the sequence no longer has.
pub fn prune(st: &mut State) {
    let sequence = &st.doc.scene().sequence;
    let gone: Vec<u32> = st
        .anim
        .cards
        .iter()
        .copied()
        .filter(|id| sequence.card(*id).is_none())
        .collect();
    for id in gone {
        st.anim.cards.remove(&id);
    }
}

/// Selects a card: alone, or with Shift added to the selection or taken
/// out of it. Its character becomes the selected object, and Properties
/// shows the card: on the page the user is on when that page can, else
/// on the Animation page.
pub fn select(st: &mut State, id: u32, shift: bool) {
    if shift {
        if !st.anim.cards.remove(&id) {
            st.anim.cards.insert(id);
        }
    } else {
        st.anim.cards.clear();
        st.anim.selected.clear();
        st.anim.cards.insert(id);
    }
    if let Some((object, _)) = st.doc.scene().sequence.card(id) {
        // A sound card is the scene's, not an object's: Properties shows
        // the card alone.
        if crate::sequence::SoundRow::of(object).is_some() {
            st.doc.selected = None;
        } else {
            st.doc.selected = Some(object);
            if !crate::properties::shows_cards(st) {
                st.property_tab = crate::properties::ANIMATION_PAGE;
            }
        }
    }
}

/// The selected card of a character that Properties shows: one alone,
/// or the first of hers.
pub fn shown_card(st: &State, object: ObjectId) -> Option<Card> {
    let sequence = &st.doc.scene().sequence;
    let cards = sequence.cards(object);
    cards.iter().find(|c| st.anim.cards.contains(&c.id)).cloned()
}

/// Takes the selected cards away.
pub fn delete_selected(st: &mut State) {
    let ids: Vec<u32> = st.anim.cards.iter().copied().collect();
    edit(st, |s| card_edit::delete(s, &ids));
    st.anim.cards.clear();
}

/// Copies the selected cards into the gaps after them; the copies are
/// selected.
pub fn duplicate_selected(st: &mut State) {
    let ids: Vec<u32> = st.anim.cards.iter().copied().collect();
    let mut made = Vec::new();
    edit(st, |s| made = card_edit::duplicate(s, &ids));
    if !made.is_empty() {
        st.anim.cards = made.into_iter().collect();
    }
}

/// Slanted lines over a held stretch.
fn hatch(p: &Painter, rect: Rect, color: Color32) {
    if rect.width() < 2.0 {
        return;
    }
    let p = p.with_clip_rect(rect.intersect(p.clip_rect()));
    let h = rect.height();
    let mut x = rect.left() - h;
    while x < rect.right() {
        p.line_segment(
            [Pos2::new(x, rect.bottom()), Pos2::new(x + h, rect.top())],
            Stroke::new(1.0, color),
        );
        x += 6.0;
    }
    hair_h(&p, rect.left(), rect.right(), rect.top(), color);
    hair_h(&p, rect.left(), rect.right(), rect.bottom() - 1.0, color);
}

/// The colour of a card's kind: a clip that moves, or one pose held.
/// A card's colour: a card of keys alone has its own.
pub(super) fn tint_of(card: &Card, clip: Option<Clip>) -> Color32 {
    if card.is_keyed() {
        crate::kinds::Kind::Light.color()
    } else {
        tint(clip)
    }
}

fn tint(clip: Option<Clip>) -> Color32 {
    if clip.is_some_and(|c| c.fixed) {
        crate::kinds::Kind::Scene.color()
    } else {
        crate::kinds::Kind::Animation.color()
    }
}

/// The id a card's eased looks are kept by.
pub(super) fn card_id(id: u32) -> Id {
    Id::new(("rk timeline card", id))
}

/// Where a card shows, in frames, eased to where it is.
pub(super) fn eased_span(ui: &Ui, card: &Card, fps: f32) -> (f32, f32) {
    let id = card_id(card.id);
    let from = widgets::eased(ui.ctx(), id.with("from"), card.start * fps, SETTLE);
    let to = widgets::eased(ui.ctx(), id.with("to"), card.end() * fps, SETTLE);
    (from, to)
}

/// How much a card is drawn wider than it is while it eases to a new
/// length.
pub(super) fn scale_of(card: &Card, from: f32, to: f32, fps: f32) -> f32 {
    (to - from) / (card.length * fps).max(1e-3)
}

/// "×3", or "×2.5" and "×2.25" for a part pass: two places at most, as
/// Properties shows the repeats, and none that end in a nought.
pub(super) fn times(repeats: f32) -> String {
    let text = format!("{repeats:.2}");
    let text = text.trim_end_matches('0').trim_end_matches('.');
    format!("\u{00d7}{text}")
}

/// Where the parts of a card's label go along it: the name from `left`,
/// and from `right` leftwards the repeat label (`times`, its width, when
/// it has one) then `marks` small marks, each only while the name keeps
/// `NAME_KEPT` points (or all of itself, when shorter) clear of it.
#[derive(Debug, Clone, PartialEq)]
pub(super) struct Label {
    /// How far the name may run before it is cut short.
    pub name_room: f32,
    /// The right end of the repeat label, when it shows.
    pub times_at: Option<f32>,
    /// The centre of each mark that shows, in the order given.
    pub marks: Vec<f32>,
}

pub(super) fn label_layout(left: f32, right: f32, name_w: f32, times: Option<f32>, marks: usize) -> Label {
    let kept = left + name_w.min(NAME_KEPT);
    let mut x = right;
    let mut times_at = None;
    let mut shown = Vec::new();
    let mut room = true;
    if let Some(w) = times {
        if x - w - 4.0 >= kept {
            times_at = Some(x);
            x -= w + 9.0;
        } else {
            room = false;
        }
    }
    for _ in 0..marks {
        if !room || x - MARK + 3.0 < kept {
            break;
        }
        shown.push(x - 5.0);
        x -= MARK;
    }
    // The name runs up to what shows at the right, or to the end.
    let end = if times_at.is_some() || !shown.is_empty() {
        x + 2.0
    } else {
        right + 3.0
    };
    Label {
        name_room: (end - left).max(0.0),
        times_at,
        marks: shown,
    }
}

/// How long a pass's notch at the top and at the bottom of a card `height`
/// high is, so that it stays clear of a name `text` high in its middle.
pub(super) fn notch_length(height: f32, text: f32) -> f32 {
    ((height - text) * 0.5 - 1.5).clamp(2.0, 4.0)
}

/// Draws a character's cards in the lane of her Animation row, and the
/// gaps between them where her last pose holds. Gives the cards drawn.
pub fn draw(ui: &Ui, k: &Look, st: &State, span: &Span, lane: Rect, object: ObjectId) -> Vec<Drawn> {
    let t = &k.t;
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let cards = sequence.cards(object);
    let p = ui.painter().with_clip_rect(lane.intersect(span.rect));
    let (top, bottom) = (lane.top() + 3.0, lane.bottom() - 4.0);
    let pointer = ui.input(|i| i.pointer.hover_pos()).filter(|at| lane.contains(*at));
    let busy = st.anim.card_drag.is_some() || st.anim.drag.is_some();
    let baked = sequence.track(object).is_some_and(|t| t.baked_on().is_some());
    let muted_sounds = crate::voices::settings(st, object).sounds_off;
    let spans: Vec<(f32, f32)> = cards.iter().map(|c| eased_span(ui, c, fps)).collect();
    let mut out = Vec::new();
    for (n, card) in cards.iter().enumerate() {
        let (from, to) = spans[n];
        let (x0, x1) = (span.x(from) + 0.5, span.x(to) - 0.5);
        let rect = Rect::from_min_max(Pos2::new(x0, top), Pos2::new(x1.max(x0 + 2.0), bottom));
        let clip = clip_of(st, object, card);
        let tint = tint_of(card, clip);
        let dim = card.off || baked;
        let id = card_id(card.id);
        // Its last pose holds until the next card, or the end.
        if card.after == After::Hold && !card.off {
            let next = cards[n + 1..].iter().position(|c| !c.off).map(|i| spans[n + 1 + i].0);
            let until = next.unwrap_or(span.frames as f32);
            if until > to {
                let held = Rect::from_min_max(
                    Pos2::new(x1 + 1.0, top + 2.0),
                    Pos2::new(span.x(until) - 1.5, bottom - 2.0),
                );
                hatch(&p, held, Theme::glass(tint, 60));
            }
        }
        if rect.right() < lane.left() || rect.left() > lane.right() {
            out.push(Drawn { rect, id: card.id });
            continue;
        }
        let hovered = !busy && pointer.is_some_and(|at| rect.contains(at));
        let hover = widgets::eased_on(ui.ctx(), id.with("hover"), hovered, 0.12);
        let chosen = widgets::eased_on(ui.ctx(), id.with("chosen"), st.anim.cards.contains(&card.id), 0.15);
        let (fill, line, text) = if dim {
            (Theme::glass(tint, 22), Theme::glass(tint, 70), t.text_dim)
        } else {
            let lit = (70.0 + 22.0 * hover) as u8;
            (Theme::glass(tint, lit), Theme::glass(tint, 200), t.text_bright)
        };
        // A blend in: the left edge slants over the time it takes.
        let blend = widgets::eased(ui.ctx(), id.with("blend"), card.blend_in * fps, SETTLE);
        let slant = (blend * span.px * scale_of(card, from, to, fps)).min(rect.width() * 0.5);
        if slant > 1.0 {
            p.add(egui::Shape::convex_polygon(
                vec![
                    Pos2::new(rect.left() + slant, rect.top()),
                    rect.right_top(),
                    rect.right_bottom(),
                    rect.left_bottom(),
                ],
                fill,
                Stroke::new(1.0, line),
            ));
        } else {
            p.rect_filled(rect, 3.0, fill);
            p.rect_stroke(rect, 3.0, Stroke::new(1.0, line), StrokeKind::Inside);
        }
        let scale = scale_of(card, from, to, fps);
        let at_seconds = |s: f32| span.x(from + s * fps * scale);
        let notch = notch_length(rect.height(), k.small().size);
        // A notch at each pass; where a clip that plays once ends, a line
        // and its last frame held to the card's end.
        let mut repeats = 1.0;
        if let Some(c) = clip.filter(|c| !c.fixed && c.pass > 0.0 && card.speed > 0.0) {
            let pass = c.pass / card.speed;
            repeats = card.length / pass;
            if c.loops {
                let mut k_ = card.clip_in.floor() + 1.0;
                let room = pass * fps * span.px;
                let mut n_ = 0;
                while room >= 3.0 && n_ < 4000 {
                    let s = (k_ - card.clip_in) * pass;
                    if s >= card.length - 0.5 / fps {
                        break;
                    }
                    if s > 0.5 / fps {
                        let x = at_seconds(s);
                        hair_v(&p, x, rect.top() + 1.0, rect.top() + 1.0 + notch, line);
                        hair_v(&p, x, rect.bottom() - 1.0 - notch, rect.bottom() - 1.0, line);
                    }
                    k_ += 1.0;
                    n_ += 1;
                }
            } else {
                repeats = 1.0;
                let s = (1.0 - card.clip_in) * pass;
                if s > 0.0 && s < card.length - 0.5 / fps {
                    let x = at_seconds(s);
                    hair_v(&p, x, rect.top() + 1.0, rect.bottom() - 1.0, line);
                    hatch(
                        &p,
                        Rect::from_min_max(
                            Pos2::new(x + 1.0, rect.top() + 1.0),
                            Pos2::new(rect.right() - 1.0, rect.bottom() - 1.0),
                        ),
                        Theme::glass(tint, 45),
                    );
                }
            }
        }
        // The name at the left, what it holds at the right; each end stays
        // in sight while that end of the card is scrolled off.
        let inner = p.with_clip_rect(rect.shrink2(Vec2::new(2.0, 0.0)).intersect(p.clip_rect()));
        let y = rect.center().y;
        let left = (rect.left() + slant + 4.0).max((lane.left() + 2.0).min(rect.right() - 60.0));
        let right = rect.right().min(lane.right()) - 7.0;
        let mark = if card.is_keyed() {
            icon::DIAMONDS_FOUR
        } else if clip.is_some_and(|c| c.fixed) {
            icon::PAUSE
        } else {
            icon::FILM_REEL
        };
        glyph(&inner, k, Pos2::new(left + 7.0, y), mark, 12.0, text);
        let sounds = st.cues.card_points(card.id).is_some();
        let speaker = if muted_sounds {
            icon::SPEAKER_SLASH
        } else {
            icon::SPEAKER_HIGH
        };
        let marks: Vec<&str> = [
            (card.off, icon::EYE_SLASH),
            (sounds, speaker),
            (card.layer.is_some(), icon::PENCIL_SIMPLE),
            (card.group.is_some(), icon::LINK_SIMPLE),
        ]
        .into_iter()
        .filter_map(|(has, mark)| has.then_some(mark))
        .collect();
        let times_text = (repeats > 1.005).then(|| times(repeats));
        let width = |s: &str| p.layout_no_wrap(s.to_owned(), k.small(), text).size().x;
        let label = label_layout(
            left + 17.0,
            right,
            width(&card.clip.name),
            times_text.as_deref().map(width),
            marks.len(),
        );
        widgets::elided_text(
            &inner,
            Pos2::new(left + 17.0, y),
            &card.clip.name,
            k.small(),
            text,
            label.name_room,
        );
        if let (Some(at), Some(t_)) = (label.times_at, &times_text) {
            inner.text(Pos2::new(at, y), Align2::RIGHT_CENTER, t_, k.small(), text);
        }
        for (x, mark) in label.marks.iter().zip(&marks) {
            glyph(&inner, k, Pos2::new(*x, y), mark, 11.0, Theme::glass(text, 190));
        }
        if chosen > 0.0 {
            let alpha = (255.0 * chosen) as u8;
            p.rect_stroke(
                rect,
                3.0,
                Stroke::new(1.5, Theme::glass(t.select_bright, alpha)),
                StrokeKind::Outside,
            );
        }
        if hover > 0.0 && rect.width() > 2.0 * EDGE + 4.0 {
            // The corner that sets the blend in.
            let alpha = (220.0 * hover) as u8;
            let corner = Pos2::new(rect.left() + slant.max(1.0), rect.top() + 1.0);
            p.add(egui::Shape::convex_polygon(
                vec![corner, corner + Vec2::new(7.0, 0.0), corner + Vec2::new(0.0, 7.0)],
                Theme::glass(t.text_bright, alpha),
                Stroke::NONE,
            ));
            // The handles that trim it.
            for x in [rect.left() + 2.0, rect.right() - 5.0] {
                p.rect_filled(
                    Rect::from_min_max(Pos2::new(x, rect.top() + 4.0), Pos2::new(x + 3.0, rect.bottom() - 4.0)),
                    1.0,
                    Theme::glass(t.text_bright, alpha),
                );
            }
        }
        out.push(Drawn { rect, id: card.id });
    }
    out
}

/// A character's cards as thin bars on the line of her folded row.
pub fn bars(ui: &Ui, st: &State, span: &Span, p: &Painter, rect: Rect, object: ObjectId) {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let y = rect.center().y;
    for card in sequence.cards(object) {
        let (from, to) = eased_span(ui, card, fps);
        let bar = Rect::from_min_max(
            Pos2::new(span.x(from) + 0.5, y - 5.0),
            Pos2::new((span.x(to) - 0.5).max(span.x(from) + 2.0), y + 5.0),
        );
        let alpha = if card.off { 40 } else { 130 };
        let tint = tint_of(card, clip_of(st, object, card));
        p.rect_filled(bar, 2.0, Theme::glass(tint, alpha));
    }
}

/// The link between the cards of a group, a pair's position: a thin
/// line down from each card to its partner's on the rows below, brighter
/// while one of them is selected.
pub fn links(ui: &Ui, k: &Look, st: &State, span: &Span, drawn: &[Drawn]) {
    let sequence = &st.doc.scene().sequence;
    let mut groups: Vec<(u32, Vec<(Rect, u32)>)> = Vec::new();
    for d in drawn {
        let Some((_, card)) = sequence.card(d.id) else { continue };
        let Some(group) = card.group else { continue };
        match groups.iter_mut().find(|(g, _)| *g == group) {
            Some((_, rects)) => rects.push((d.rect, d.id)),
            None => groups.push((group, vec![(d.rect, d.id)])),
        }
    }
    let p = ui.painter().with_clip_rect(span.rect.intersect(ui.clip_rect()));
    let tint = crate::kinds::Kind::Animation.color();
    for (group, mut rects) in groups {
        if rects.len() < 2 {
            continue;
        }
        rects.sort_by(|a, b| a.0.top().total_cmp(&b.0.top()));
        let chosen = rects.iter().any(|(_, id)| st.anim.cards.contains(id));
        let lit = widgets::eased_on(ui.ctx(), Id::new(("rk timeline link", group)), chosen, 0.15);
        let color = if lit > 0.0 {
            Theme::glass(k.t.select_bright, (70.0 + 130.0 * lit) as u8)
        } else {
            Theme::glass(tint, 110)
        };
        for pair in rects.windows(2) {
            let (above, below) = (pair[0].0, pair[1].0);
            let x = above.left().max(below.left()) + 4.0;
            if x > above.right() - 2.0 || x > below.right() - 2.0 {
                continue;
            }
            hair_v(&p, x, above.bottom(), below.top(), color);
            for y in [above.bottom(), below.top()] {
                p.circle_filled(Pos2::new(x + 0.5, y), 1.5, color);
            }
        }
    }
}

/// The pointer's work on the cards drawn: a click selects (Shift adds or
/// takes out), a double click opens an animation card in depth and
/// brings a sound card's Properties forward, a drag of the body moves the
/// selected cards (Alt moves copies), a drag of an edge trims (Alt
/// stretches the speed instead), a drag of a top corner sets the blend
/// or the fades, and the right button opens the card's menu.
pub fn interact(ui: &mut Ui, k: &Look, st: &mut State, span: &Span, drawn: &[Drawn]) {
    let fps = st.doc.scene().sequence.fps.max(1.0);
    let (shift, alt, origin) = ui.input(|i| (i.modifiers.shift, i.modifiers.alt, i.pointer.press_origin()));
    for card in drawn {
        if card.rect.right() < span.rect.left() || card.rect.left() > span.rect.right() {
            continue;
        }
        let id = card_id(card.id);
        let body = ui
            .interact(card.rect, id.with("body"), Sense::click_and_drag())
            .on_hover_cursor(egui::CursorIcon::Grab);
        let edge = EDGE.min(card.rect.width() / 3.0);
        let starts = Rect::from_min_max(card.rect.min, Pos2::new(card.rect.left() + edge, card.rect.bottom()));
        let ends = Rect::from_min_max(Pos2::new(card.rect.right() - edge, card.rect.top()), card.rect.max);
        let start = ui
            .interact(starts, id.with("start"), Sense::click_and_drag())
            .on_hover_cursor(egui::CursorIcon::ResizeHorizontal);
        let end = ui
            .interact(ends, id.with("end"), Sense::click_and_drag())
            .on_hover_cursor(egui::CursorIcon::ResizeHorizontal);
        // The top of the left edge, where it slants, sets the blend in;
        // a sound card's top right corner its fade out.
        let this = st.doc.scene().sequence.card(card.id).map(|(_, c)| c.clone());
        let sound = this.as_ref().and_then(|c| c.sound.clone());
        let slant = this.as_ref().map_or(0.0, |c| c.blend_in * fps * span.px);
        let slant = slant.min(card.rect.width() * if sound.is_some() { 1.0 } else { 0.5 });
        let corner = Rect::from_min_max(
            Pos2::new(card.rect.left() + slant - 3.0, card.rect.top() - 2.0),
            Pos2::new(
                card.rect.left() + slant + edge + 3.0,
                card.rect.top() + card.rect.height() * 0.4,
            ),
        );
        let blend = ui
            .interact(corner, id.with("blend"), Sense::click_and_drag())
            .on_hover_cursor(egui::CursorIcon::ResizeNwSe)
            .on_hover_text(if sound.is_some() { "Fade in" } else { "Blend in" });
        let fade = sound.as_ref().map(|s| {
            let out = (s.fade_out * fps * span.px).min(card.rect.width());
            let corner = Rect::from_min_max(
                Pos2::new(card.rect.right() - out - edge - 3.0, card.rect.top() - 2.0),
                Pos2::new(
                    card.rect.right() - out + 3.0,
                    card.rect.top() + card.rect.height() * 0.4,
                ),
            );
            ui.interact(corner, id.with("fade out"), Sense::click_and_drag())
                .on_hover_cursor(egui::CursorIcon::ResizeNeSw)
                .on_hover_text("Fade out")
        });
        let mut grips = vec![
            (&body, Grip::Body),
            (&start, Grip::Start),
            (&end, Grip::End),
            (&blend, Grip::Blend),
        ];
        if let Some(fade) = &fade {
            grips.push((fade, Grip::Fade));
        }
        for (resp, grip) in grips {
            if resp.drag_started_by(egui::PointerButton::Primary) {
                if !st.anim.cards.contains(&card.id) {
                    select(st, card.id, shift);
                }
                let at = origin.unwrap_or(card.rect.center());
                begin(st, grip, card.id, span.frame(at.x) / fps, alt);
            }
            if resp.clicked() {
                select(st, card.id, shift);
            }
            // A double click opens the card in depth; a sound card's is
            // selected and its Properties come forward (its sound changes
            // from its menu and its Sound field).
            if resp.double_clicked() {
                match &sound {
                    Some(_) => {
                        select(st, card.id, false);
                        st.show_section = Some(crate::properties::SOUND_SECTION);
                    }
                    None => super::depth::open(st, card.id),
                }
            }
            if resp.secondary_clicked() && !st.anim.cards.contains(&card.id) {
                select(st, card.id, false);
            }
            resp.context_menu(|ui| {
                ui.set_min_width(200.0);
                if sound.is_some() {
                    super::sound::card_items(ui, k, st, card.id, card.rect);
                } else {
                    card_items(ui, k, st, card.id);
                }
            });
        }
    }
}

/// Starts a drag of cards.
fn begin(st: &mut State, grip: Grip, lead: u32, at: f32, alt: bool) {
    let sequence = st.doc.scene().sequence.clone();
    let ids = match grip {
        Grip::Body => {
            let mut chosen: Vec<u32> = st.anim.cards.iter().copied().collect();
            if !chosen.contains(&lead) {
                chosen.push(lead);
            }
            card_edit::with_groups(&sequence, &chosen)
        }
        _ => sequence.with_group(lead),
    };
    st.anim.card_drag = Some(Drag {
        grip,
        lead,
        ids,
        copy: alt && grip == Grip::Body,
        // A sound card is never stretched.
        stretch: alt
            && matches!(grip, Grip::Start | Grip::End)
            && sequence.card(lead).is_some_and(|(_, c)| !c.is_sound()),
        ripple: false,
        from: sequence,
        grab: at,
    });
    st.doc.end_gesture();
}

/// The drag of cards under way, once a frame: the cards go where the
/// pointer takes them, snapped, as part of one step of the history, and
/// stay when it is let go. Escape calls it off.
pub fn drag_frame(ui: &Ui, st: &mut State, span: &Span) {
    let Some(mut drag) = st.anim.card_drag.clone() else {
        return;
    };
    let (down, pos, escape, shift) = ui.input(|i| {
        (
            i.pointer.primary_down(),
            i.pointer.latest_pos(),
            i.key_pressed(egui::Key::Escape),
            i.modifiers.shift,
        )
    });
    // Shift held ripples: what follows on the rows moves with the edit.
    if drag.ripple != shift {
        drag.ripple = shift;
        if let Some(d) = &mut st.anim.card_drag {
            d.ripple = shift;
        }
    }
    if escape {
        st.doc.cancel_gesture();
        st.anim.card_drag = None;
        st.anim.snapped = None;
        return;
    }
    if let Some(pos) = pos {
        let fps = drag.from.fps.max(1.0);
        let to = span.frame(pos.x) / fps;
        let reach = REACH / (span.px * fps).max(1e-3);
        let (rippled, rows) = card_edit::rippling(&drag);
        let mut stays: Vec<u32> = if drag.copy { Vec::new() } else { drag.ids.clone() };
        stays.extend(rippled);
        let snaps = snaps(st, &stays, &rows);
        let clip = |c: &Card| clip_by_id(st, &drag.from, c);
        let (next, at) = card_edit::dragged(&drag, to, &snaps, reach, &clip);
        st.anim.snapped = at;
        if drag.copy {
            let before: Vec<u32> = drag.from.tracks.iter().flat_map(|t| &t.cards).map(|c| c.id).collect();
            let made: Vec<u32> = next
                .tracks
                .iter()
                .flat_map(|t| &t.cards)
                .map(|c| c.id)
                .filter(|id| !before.contains(id))
                .collect();
            if !made.is_empty() {
                st.anim.cards = made.into_iter().collect();
            }
        }
        st.doc.edit_sequence(next, true);
    }
    if !down {
        st.anim.card_drag = None;
        st.anim.snapped = None;
        st.doc.end_gesture();
        prune(st);
    }
}

/// The line where the dragged cards snapped, over the rows.
pub fn snap_line(ui: &Ui, k: &Look, st: &State, span: &Span, rows: Rect) {
    let id = Id::new("rk timeline snap");
    let shown = widgets::eased_on(ui.ctx(), id, st.anim.snapped.is_some(), 0.12);
    if let Some(at) = st.anim.snapped {
        ui.data_mut(|d| d.insert_temp(id.with("at"), at));
    }
    let at: Option<f32> = st.anim.snapped.or_else(|| ui.data(|d| d.get_temp(id.with("at"))));
    if let (Some(at), true) = (at, shown > 0.0) {
        let x = span.x(at * span.fps);
        let p = ui.painter().with_clip_rect(rows);
        hair_v(
            &p,
            x,
            rows.top(),
            rows.bottom(),
            Theme::glass(k.t.accent, (200.0 * shown) as u8),
        );
    }
}

/// An animation of the library dragged over a character's rows: a ghost
/// card where it would go, and let go, a card there, or the card under
/// it given that animation.
pub fn drop(ui: &Ui, k: &Look, st: &mut State, span: &Span, lanes: &[(Rect, ObjectId)]) {
    let file = egui::DragAndDrop::payload::<crate::content_panel::DragFile>(ui.ctx())
        .filter(|f| crate::content::top(&f.0) == crate::project::ANIMATIONS && !crate::sequence::is_keys(&f.0));
    let pos = ui.input(|i| i.pointer.hover_pos());
    let (Some(file), Some(pos)) = (file, pos) else { return };
    let Some(&(lane, object)) = lanes.iter().find(|(r, _)| r.contains(pos)) else {
        return;
    };
    let Some(item) = st.animations.find(&file.0) else {
        return;
    };
    let animation = item.reference();
    let clip = item.meta.as_ref().map(|m| Clip {
        pass: m.seconds,
        loops: m.loops || animation.clip.force_loop,
        fixed: m.is_static(),
    });
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let t = (span.frame(pos.x).round() / fps).max(0.0);
    let under = sequence
        .cards(object)
        .iter()
        .find(|c| c.start <= t && t < c.end())
        .map(|c| c.id);
    let length = card_edit::first_length(clip, fps);
    let (from, to) = match under.and_then(|id| sequence.card(id)) {
        Some((_, c)) => (c.start, c.end()),
        None => {
            let next = card_edit::gap_at(sequence, object, t).and_then(|g| g.1);
            (t, next.map_or(t + length, |n| (t + length).min(n)))
        }
    };
    let ghost = Rect::from_min_max(
        Pos2::new(span.x(from * fps), lane.top() + 3.0),
        Pos2::new(span.x(to * fps).max(span.x(from * fps) + 4.0), lane.bottom() - 4.0),
    );
    let shown = widgets::eased_on(ui.ctx(), Id::new("rk timeline drop"), true, 0.12);
    let p = ui.painter().with_clip_rect(span.rect);
    let tint = tint(clip);
    p.rect_filled(ghost, 3.0, Theme::glass(tint, (60.0 * shown) as u8));
    p.rect_stroke(
        ghost,
        3.0,
        Stroke::new(1.5, Theme::glass(k.t.select_bright, (255.0 * shown) as u8)),
        StrokeKind::Outside,
    );
    p.with_clip_rect(ghost.intersect(span.rect)).text(
        Pos2::new(ghost.left() + 8.0, ghost.center().y),
        Align2::LEFT_CENTER,
        &animation.clip.name,
        k.small(),
        k.t.text_bright,
    );
    if !ui.input(|i| i.pointer.any_released()) {
        return;
    }
    egui::DragAndDrop::clear_payload(ui.ctx());
    let name = st.doc.scene().get(object).map(|o| o.name.clone()).unwrap_or_default();
    let mut sequence = st.doc.scene().sequence.clone();
    let made = match under {
        Some(id) => {
            card_edit::replace(&mut sequence, id, animation.clip);
            Some(id)
        }
        None => card_edit::add(&mut sequence, object, &name, t, length, animation),
    };
    // Half of an H position: the partner takes the other half, the two
    // cards are one group and the pair is snapped, all one step.
    let snap = made.and_then(|id| pair_up(st, &mut sequence, id));
    sequence.tidy();
    st.doc.end_gesture();
    st.doc.edit_sequence(sequence, true);
    if let Some((her, him)) = snap {
        st.snap(her, him);
    }
    st.doc.end_gesture();
    prune(st);
    if let Some(id) = made {
        select(st, id, false);
    }
}

/// The library's H animation meta of a clip.
fn h_meta<'a>(st: &'a State, clip: &crate::scene::ClipRef) -> Option<&'a rk_chara::animation_file::Meta> {
    st.animations.of(clip)?.meta.as_ref().filter(|m| m.h)
}

/// Whether two clips are the two halves of one H animation.
fn halves(st: &State, a: &crate::scene::ClipRef, b: &crate::scene::ClipRef) -> bool {
    h_meta(st, a)
        .zip(h_meta(st, b))
        .is_some_and(|(a, b)| crate::animations::same_h_animation(a, b))
}

/// The other half of an H animation, from the library.
fn other_half(st: &State, clip: &crate::scene::ClipRef) -> Option<crate::scene::Animation> {
    let mine = h_meta(st, clip)?;
    let items = st.animations.items.iter();
    let item = items.filter(|i| {
        i.meta
            .as_ref()
            .is_some_and(|m| crate::animations::same_h_animation(mine, m))
    });
    item.map(|i| i.reference()).next()
}

/// Whether one character is snapped onto the other, either way.
fn snapped(st: &State, a: ObjectId, b: ObjectId) -> bool {
    let scene = st.doc.scene();
    let onto = |x: ObjectId, y: ObjectId| scene.get(x).is_some_and(|o| o.parent == Some(y) && o.bone.is_none());
    onto(a, b) || onto(b, a)
}

/// An H animation's card just put on a character's row makes a position
/// of the pair: her partner (the character snapped to her or she to, else
/// the one whose card there plays the other half) plays the other half
/// over the same time, and the two cards are one group. The partner, when
/// the pair is still to be snapped.
fn pair_up(st: &State, sequence: &mut Sequence, id: u32) -> Option<(ObjectId, ObjectId)> {
    let (her, card) = sequence.card(id).map(|(o, c)| (o, c.clone()))?;
    h_meta(st, &card.clip)?;
    let scene = st.doc.scene();
    let characters: Vec<ObjectId> = scene
        .objects()
        .iter()
        .filter(|o| o.id != her && matches!(o.content, crate::scene::Content::Character { .. }))
        .map(|o| o.id)
        .collect();
    let over = |s: &Sequence, who: ObjectId| -> Option<Card> {
        let cards = s.cards(who).iter();
        let mut overlapping = cards.filter(|c| c.start < card.end() && c.end() > card.start);
        let first = overlapping.clone().find(|c| c.start <= card.start);
        first.or_else(|| overlapping.next()).cloned()
    };
    let him = characters.iter().copied().find(|o| snapped(st, her, *o)).or_else(|| {
        let plays = |o: &ObjectId| over(sequence, *o).is_some_and(|c| halves(st, &card.clip, &c.clip));
        characters.iter().copied().find(plays)
    })?;
    let his = match over(sequence, him) {
        Some(c) => {
            if !halves(st, &card.clip, &c.clip) {
                let other = other_half(st, &card.clip)?;
                card_edit::replace(sequence, c.id, other.clip);
            }
            c.id
        }
        None => {
            let other = other_half(st, &card.clip)?;
            let name = scene.get(him).map(|o| o.name.clone()).unwrap_or_default();
            card_edit::add(sequence, him, &name, card.start, card.length, other)?
        }
    };
    let pair = [id, his];
    if !card_edit::group(sequence, &pair, id) && !card_edit::group(sequence, &pair, his) {
        return None;
    }
    (!snapped(st, her, him)).then_some((her, him))
}

/// Makes the cards of a snapped pair that play the two halves of one H
/// animation over the same time into groups. Whether any was made.
pub fn group_halves(st: &State, sequence: &mut Sequence, a: ObjectId, b: ObjectId) -> bool {
    let mut made = false;
    let mine: Vec<Card> = sequence.cards(a).to_vec();
    for card in mine {
        let theirs = sequence.cards(b).iter().find(|c| {
            c.start < card.end()
                && c.end() > card.start
                && (c.group.is_none() || c.group != card.group)
                && halves(st, &card.clip, &c.clip)
        });
        let Some(his) = theirs.map(|c| c.id) else { continue };
        let pair = [card.id, his];
        made |= card_edit::group(sequence, &pair, his) || card_edit::group(sequence, &pair, card.id);
    }
    made
}

/// Bakes one pass of a card's clip to keys of the card's own, which pose
/// her in the clip's place on that card. One step of the history.
/// Whether the clip was read to bake.
pub(super) fn bake_card(st: &mut State, id: u32) -> bool {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let Some((owner, card)) = sequence.card(id).map(|(o, c)| (o, c.clone())) else {
        return false;
    };
    let Some(keys) = st.live.as_mut().and_then(|l| l.bake_card(owner, &card, fps)) else {
        return false;
    };
    let frames = rk_chara::keys::times(&keys).len();
    edit(st, |s| {
        if let Some(c) = s.tracks.iter_mut().flat_map(|t| &mut t.cards).find(|c| c.id == id) {
            c.layer.get_or_insert_with(Default::default).baked = Some(crate::sequence::BakedClip { on: true, keys });
        }
    });
    st.say(format!("Baked {frames} frames"));
    true
}

/// The menu of a card: the cards selected with it, for what acts on
/// several.
pub fn card_items(ui: &mut Ui, k: &Look, st: &mut State, id: u32) {
    let sequence = st.doc.scene().sequence.clone();
    let Some((owner, card)) = sequence.card(id).map(|(o, c)| (o, c.clone())) else {
        ui.close();
        return;
    };
    let fps = sequence.fps.max(1.0);
    let frame = 1.0 / fps;
    let clip = clip_of(st, owner, &card);
    let here = playhead(st);
    let selected: Vec<u32> = if st.anim.cards.contains(&id) {
        st.anim.cards.iter().copied().collect()
    } else {
        vec![id]
    };
    if widgets::menu_item(ui, k, icon::ARROW_SQUARE_IN, "Open", "Enter", true) {
        super::depth::open(st, id);
        ui.close();
    }
    ui.separator();
    let unread = "The animation is not read yet";
    let next = sequence
        .cards(owner)
        .iter()
        .filter(|c| c.start >= card.end() - frame * 0.25 && c.id != id)
        .map(|c| c.start)
        .reduce(f32::min);
    // Split at the playhead.
    let (can, why) = if !card_edit::can_split(&card, here, fps) {
        (false, "The playhead is not over the card")
    } else if clip.is_none() {
        (false, unread)
    } else {
        (true, "")
    };
    if widgets::menu_item_why(ui, k, icon::SCISSORS, "Split at playhead", "", can, why) {
        edit(st, |s| {
            card_edit::split(s, id, here, &move |_| clip);
        });
    }
    if widgets::menu_item(ui, k, icon::COPY, "Duplicate", "Ctrl+D", true) {
        st.anim.cards = selected.iter().copied().collect();
        duplicate_selected(st);
    }
    ui.separator();
    // One pass, and the last pass made whole.
    let pass = card_edit::pass_length(&card, clip);
    let (can, why) = match (clip, pass) {
        (None, _) => (false, unread),
        (Some(_), None) => (false, "A static animation has no passes"),
        (_, Some(p)) if (p - card.length).abs() < frame * 0.5 => (false, "It is one pass already"),
        _ => (true, ""),
    };
    if widgets::menu_item_why(ui, k, icon::ARROWS_IN_LINE_HORIZONTAL, "Fit to one pass", "", can, why) {
        if let Some(pass) = pass {
            edit(st, |s| card_edit::set_length(s, id, pass));
        }
    }
    let whole = card_edit::completed_length(&card, clip);
    let (can, why) = match (clip, whole) {
        (None, _) => (false, unread),
        (Some(c), _) if c.fixed || !c.loops => (false, "The animation plays once"),
        (_, None) => (false, "It ends on a whole pass"),
        (_, Some(l)) if next.is_some_and(|n| card.start + l > n + frame * 0.25) => {
            (false, "No room before the next card")
        }
        _ => (true, ""),
    };
    if widgets::menu_item_why(ui, k, icon::ARROW_LINE_RIGHT, "Complete last pass", "", can, why) {
        if let Some(length) = whole {
            edit(st, |s| card_edit::set_length(s, id, length));
        }
    }
    match clip.filter(|c| c.loops && !c.fixed && c.pass > 0.0) {
        Some(c) => widgets::menu_sub(ui, k, icon::REPEAT, "Repeats", |ui| {
            let now = card.repeats(c.pass);
            for n in [1, 2, 3, 4, 5, 6, 8, 10] {
                let on = (now - n as f32).abs() < 0.05;
                if widgets::check_item(ui, k, on, &times(n as f32), "").clicked() {
                    edit(st, |s| s.set_repeats(id, n as f32, c.pass));
                    ui.close();
                }
            }
        }),
        None => {
            let why = if clip.is_none() {
                unread
            } else {
                "The animation does not loop"
            };
            widgets::menu_item_why(ui, k, icon::REPEAT, "Repeats", "", false, why);
        }
    }
    let (can, why) = if here <= card.start + frame * 0.5 {
        (false, "The playhead is before the card")
    } else if next.is_some_and(|n| here > n + frame * 0.25) {
        (false, "The playhead is past the next card")
    } else {
        (true, "")
    };
    if widgets::menu_item_why(
        ui,
        k,
        icon::ARROWS_OUT_LINE_HORIZONTAL,
        "Stretch to playhead",
        "",
        can,
        why,
    ) {
        edit(st, |s| card_edit::stretch_to(s, id, here));
    }
    ui.separator();
    widgets::menu_sub(ui, k, icon::PAUSE, "After", |ui| {
        for (after, name) in [(After::Hold, "Hold"), (After::Rest, "Rest")] {
            if widgets::check_item(ui, k, card.after == after, name, "").clicked() {
                edit(st, |s| {
                    let ids = card_edit::with_groups(s, &[id]);
                    for c in s.tracks.iter_mut().flat_map(|t| &mut t.cards) {
                        if ids.contains(&c.id) {
                            c.after = after;
                        }
                    }
                });
                ui.close();
            }
        }
    });
    // One pass of the clip as keys of the card's own.
    match card.layer.as_ref().and_then(|l| l.baked.as_ref()) {
        Some(_) => {
            if widgets::menu_item(ui, k, icon::X_CIRCLE, "Remove baked keys", "", true) {
                edit(st, |s| {
                    if let Some(c) = s.tracks.iter_mut().flat_map(|t| &mut t.cards).find(|c| c.id == id) {
                        if let Some(layer) = &mut c.layer {
                            layer.baked = None;
                        }
                    }
                });
            }
        }
        // A card of keys alone has no clip to bake.
        None if card.is_keyed() => {}
        None => {
            let (can, why) = if clip.is_none() { (false, unread) } else { (true, "") };
            if widgets::menu_item_why(ui, k, icon::FILM_STRIP, "Bake to keys", "", can, why) && !bake_card(st, id) {
                st.say("The animation is not read yet".to_owned());
            }
        }
    }
    if widgets::check_item(ui, k, card.off, "Mute", "").clicked() {
        let off = !card.off;
        edit(st, |s| card_edit::mute(s, &selected, off));
        ui.close();
    }
    widgets::menu_sub(ui, k, icon::SWAP, "Replace animation", |ui| {
        if let Some(Some(chosen)) = crate::panels::animation_items(ui, k, st, Some(owner)) {
            edit(st, |s| card_edit::replace(s, id, chosen.clip));
            ui.close();
        }
    });
    // A pair's position: the cards of several characters as one.
    if card.group.is_some() {
        if widgets::menu_item(ui, k, icon::LINK_BREAK, "Ungroup", "", true) {
            edit(st, |s| card_edit::ungroup(s, &selected));
        }
    } else {
        let mut trial = sequence.clone();
        let why = card_edit::group_problem(&sequence, &selected)
            .or_else(|| (!card_edit::group(&mut trial, &selected, id)).then_some("No room on a partner's row"));
        if widgets::menu_item_why(ui, k, icon::LINK_SIMPLE, "Group", "", why.is_none(), why.unwrap_or("")) {
            edit(st, |s| {
                card_edit::group(s, &selected, id);
            });
        }
    }
    ui.separator();
    if widgets::menu_item(ui, k, icon::TRASH, "Delete", "Del", true) {
        st.anim.cards = selected.iter().copied().collect();
        delete_selected(st);
    }
    if widgets::menu_item(ui, k, icon::ARROW_LINE_LEFT, "Ripple delete", "Shift+Del", true) {
        st.anim.cards = selected.iter().copied().collect();
        ripple_delete_selected(st);
    }
}

/// Takes the selected cards away and closes the time they took on their
/// rows.
pub fn ripple_delete_selected(st: &mut State) {
    let ids: Vec<u32> = st.anim.cards.iter().copied().collect();
    edit(st, |s| card_edit::ripple_delete(s, &ids));
    st.anim.cards.clear();
}

/// The menu of empty time on a character's Animation row, at `t`
/// seconds.
pub fn empty_items(ui: &mut Ui, k: &Look, st: &mut State, object: ObjectId, t: f32) {
    let sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    let t = ((t * fps).round() / fps).max(0.0);
    let gap = card_edit::gap_at(&sequence, object, t);
    let name = st.doc.scene().get(object).map(|o| o.name.clone()).unwrap_or_default();
    if gap.is_some() {
        widgets::menu_sub(ui, k, icon::PLUS, "Add animation here", |ui| {
            // With none in the project yet, the way to the library.
            if st.animations.items.is_empty() {
                if widgets::menu_item(ui, k, icon::BOOKS, "Import from library", "", true) {
                    let ctx = ui.ctx().clone();
                    st.ask(crate::state::Command::ImportAnimations, &ctx);
                }
                ui.separator();
            }
            if let Some(Some(chosen)) = crate::panels::animation_choices(ui, k, st, Some(object)) {
                let clip = st
                    .animations
                    .of(&chosen.clip)
                    .and_then(|i| i.meta.as_ref())
                    .map(|m| Clip {
                        pass: m.seconds,
                        loops: m.loops || chosen.clip.force_loop,
                        fixed: m.is_static(),
                    });
                let length = card_edit::first_length(clip, fps);
                let mut made = None;
                edit(st, |s| made = card_edit::add(s, object, &name, t, length, chosen));
                if let Some(id) = made {
                    select(st, id, false);
                }
                ui.close();
            }
        });
        // An empty card of keys, opened to key her bones and targets.
        if widgets::menu_item(ui, k, icon::DIAMONDS_FOUR, "New animation", "", true) {
            super::depth::new_animation(st, object, t);
            ui.close();
        }
    } else {
        widgets::menu_item_why(ui, k, icon::PLUS, "Add animation here", "", false, "A card is here");
        widgets::menu_item_why(ui, k, icon::DIAMONDS_FOUR, "New animation", "", false, "A card is here");
    }
    let mut trial = sequence.clone();
    let (can, why) = match gap {
        Some((_, None)) | None => (false, "No card after the gap"),
        Some(_) if !card_edit::close_gap(&mut trial, object, t) => (false, "No room on a partner's row"),
        _ => (true, ""),
    };
    if widgets::menu_item_why(ui, k, icon::ARROWS_IN_LINE_HORIZONTAL, "Close gap", "", can, why) {
        edit(st, |s| {
            card_edit::close_gap(s, object, t);
        });
    }
    let after: Vec<u32> = sequence
        .cards(object)
        .iter()
        .filter(|c| c.start >= t)
        .map(|c| c.id)
        .collect();
    if widgets::menu_item(
        ui,
        k,
        icon::SELECTION_ALL,
        "Select cards after here",
        "",
        !after.is_empty(),
    ) {
        st.anim.cards = after.into_iter().collect();
        st.anim.selected.clear();
        st.doc.selected = Some(object);
    }
}

/// What the name of a character's Animation row adds to its menu.
pub fn row_items(ui: &mut Ui, k: &Look, st: &mut State, object: ObjectId) {
    let ids: Vec<u32> = st.doc.scene().sequence.cards(object).iter().map(|c| c.id).collect();
    if widgets::menu_item(ui, k, icon::SELECTION_ALL, "Select all cards", "", !ids.is_empty()) {
        st.anim.cards = ids.iter().copied().collect();
        st.anim.selected.clear();
        st.doc.selected = Some(object);
    }
    let all_off = !ids.is_empty() && st.doc.scene().sequence.cards(object).iter().all(|c| c.off);
    if widgets::check_item(ui, k, all_off, "Mute row", "").clicked() {
        edit(st, |s| card_edit::mute(s, &ids, !all_off));
        ui.close();
    }
}

/// The sounds of a character's cards, in seconds from the scene's start,
/// each with its sound's name: each card's cues once a pass of its clip,
/// moved with its start, clip-in and speed, within the card.
pub fn sound_marks(st: &State, object: ObjectId) -> Vec<(f32, String)> {
    let sequence = &st.doc.scene().sequence;
    let mut out = Vec::new();
    for card in sequence.cards(object).iter().filter(|c| !c.off) {
        let (Some((points, names)), Some(clip)) = (st.cues.card_points(card.id), clip_of(st, object, card)) else {
            continue;
        };
        if clip.fixed || card.speed <= 0.0 {
            continue;
        }
        let pass = clip.pass / card.speed;
        for (at, name) in points.iter().zip(names) {
            let times = rk_chara::sound_cues::times(&[*at], card.clip_in, pass, clip.loops, card.length);
            for time in times.into_iter().filter(|s| *s < card.length - 1e-4) {
                out.push((card.start + time, name.clone()));
            }
        }
    }
    out.sort_by(|a, b| a.0.total_cmp(&b.0));
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn repeats_read_with_two_places_at_most() {
        assert_eq!(times(3.0), "\u{00d7}3");
        assert_eq!(times(2.5), "\u{00d7}2.5");
        assert_eq!(times(2.25), "\u{00d7}2.25");
        assert_eq!(times(2.2), "\u{00d7}2.2");
        assert_eq!(times(2.999), "\u{00d7}3");
    }

    #[test]
    fn a_narrow_card_cuts_its_name_and_drops_its_marks_first() {
        // Room for all: the repeats at the right end, two marks before
        // them, the name up to the marks.
        let wide = label_layout(10.0, 300.0, 80.0, Some(20.0), 2);
        assert_eq!(wide.times_at, Some(300.0));
        assert_eq!(wide.marks.len(), 2);
        assert!(wide.name_room >= 80.0);
        assert!(10.0 + wide.name_room <= wide.marks[1] - 5.0);
        // Narrow: the marks and then the repeats give way, never the
        // first points of the name.
        let narrow = label_layout(10.0, 70.0, 80.0, Some(20.0), 2);
        assert_eq!(narrow.times_at, Some(70.0));
        assert!(narrow.marks.is_empty());
        assert!(10.0 + narrow.name_room <= 70.0 - 20.0);
        let tight = label_layout(10.0, 50.0, 80.0, Some(20.0), 2);
        assert_eq!((tight.times_at, tight.marks.len()), (None, 0));
        // Alone, the name takes the card to its end and is cut there.
        assert!((tight.name_room - 43.0).abs() < 1e-3);
        // A short name lets the marks stay closer.
        let short = label_layout(10.0, 60.0, 20.0, None, 2);
        assert_eq!(short.marks.len(), 2);
        assert!(short.marks[1] - 5.0 >= 30.0);
    }

    #[test]
    fn the_marks_keep_to_the_visible_end_of_a_card() {
        // A card that runs past the panel: its right end is the panel's.
        let rect_right = 2000.0_f32;
        let lane_right = 800.0_f32;
        let right = rect_right.min(lane_right) - 7.0;
        let label = label_layout(100.0, right, 60.0, Some(18.0), 1);
        assert_eq!(label.times_at, Some(793.0));
    }

    #[test]
    fn pass_notches_stay_clear_of_the_name() {
        // A card 19 points high with a name 11 high in its middle.
        let notch = notch_length(19.0, 11.0);
        assert!(1.0 + notch <= (19.0 - 11.0) / 2.0);
        assert_eq!(notch_length(40.0, 11.0), 4.0);
        assert_eq!(notch_length(12.0, 11.0), 2.0);
    }
}
