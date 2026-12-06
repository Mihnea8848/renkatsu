// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The keys as marks to work on directly: drawn in the rows' lanes,
//! selected by a click, with Shift or in a box, dragged along the frames
//! (with Alt as copies, or scaled around the playhead), copied, pasted
//! and deleted. Each change is one step of the scene's history.

use super::time::Span;
use super::{frame_of, now, Drag, DragKind, KeyRef, Kind, Row};
use crate::scene::ObjectId;
use crate::sequence::{Track, VOICE};
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, glyph, hair_h};
use egui::{Align2, Color32, Id, Painter, Pos2, Rect, Sense, Stroke, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_chara::keys::{Ease, Key};
use std::collections::BTreeSet;

/// A diamond, the mark of a key.
pub fn diamond(p: &Painter, centre: Pos2, r: f32, fill: Color32, line: Color32) {
    p.add(egui::Shape::convex_polygon(
        vec![
            centre + Vec2::new(0.0, -r),
            centre + Vec2::new(r, 0.0),
            centre + Vec2::new(0.0, r),
            centre + Vec2::new(-r, 0.0),
        ],
        fill,
        Stroke::new(1.0, line),
    ));
}

/// What a mark of the graph is, beside a key.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Point {
    /// A key on the curve of an axis.
    Curve { axis: usize },
    /// A handle of the key's curve into the next key, on an axis: the one
    /// that leaves the key, or the one that comes into the next.
    Handle { leaves: bool, axis: usize },
}

/// A mark on the screen and the keys it stands for.
pub struct Mark {
    pub at: Pos2,
    pub keys: Vec<KeyRef>,
    /// What it is in the graph; none for a mark of the sheet.
    pub point: Option<Point>,
}

/// What the graph gives the pointer's work: the value at a height of the
/// screen, and the change a drag of its points and handles makes.
pub struct Curves<'a> {
    pub value_at: &'a dyn Fn(f32) -> f32,
}

/// A key of the scene's sequence.
pub fn key_of(st: &State, (object, name, frame): &KeyRef) -> Option<Key> {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    sequence
        .track(*object)?
        .list(name)?
        .iter()
        .find(|k| frame_of(k.time, fps) == *frame)
        .copied()
}

/// Where a mark of `frame` shows: moved with the drag while one of its
/// keys is selected and dragged.
fn shown(st: &State, frame: i32, selected: bool) -> f32 {
    match &st.anim.drag {
        Some(drag) if selected => drag.moved(frame, st.anim.snap),
        _ => frame as f32,
    }
}

/// Draws the rows' keys in their lanes, each lane the part of a row over
/// the time, and gives the marks drawn. `r` is a key's half size.
pub fn lanes(ui: &Ui, k: &Look, st: &State, span: &Span, lanes: &[(Rect, &Row)], r: f32) -> Vec<Mark> {
    let t = &k.t;
    let pointer = ui.input(|i| i.pointer.hover_pos());
    let copying = matches!(
        st.anim.drag,
        Some(Drag {
            kind: DragKind::Move { copy: true },
            ..
        })
    );
    let mut marks = Vec::new();
    for (i, (rect, row)) in lanes.iter().enumerate() {
        let p = ui.painter().with_clip_rect(rect.intersect(span.rect));
        match row.kind {
            Kind::Object => {
                p.rect_filled(*rect, 0.0, Theme::glass(t.header, 150));
            }
            Kind::Group | Kind::Layer | Kind::Baked => {
                p.rect_filled(*rect, 0.0, Color32::from_white_alpha(5));
            }
            _ if i % 2 == 1 => {
                p.rect_filled(*rect, 0.0, Color32::from_black_alpha(22));
            }
            _ => {}
        }
        hair_h(&p, rect.left(), rect.right(), rect.bottom() - 1.0, t.line);
        let y = rect.center().y;
        if row.kind == Kind::Clip {
            clip(ui, k, st, span, *rect, row.object);
            continue;
        }
        if row.kind == Kind::Sound {
            sounds(st, span, &p, *rect, row.object);
            continue;
        }
        if row.kind == Kind::Voice {
            voice_lengths(k, st, span, &p, *rect, row, r);
            voice_names(k, st, span, &p, *rect, row);
        }
        let summary = !matches!(row.kind, Kind::Channel | Kind::Voice);
        // A bone's keys hang on a line from its first to its last; a
        // line's own length shows instead.
        let bone = row.kind == Kind::Channel;
        if let (true, Some((first, _)), Some((last, _))) = (bone, row.marks.first(), row.marks.last()) {
            if last > first {
                p.rect_filled(
                    Rect::from_min_max(
                        Pos2::new(span.x(*first as f32), y - 1.0),
                        Pos2::new(span.x(*last as f32), y + 1.0),
                    ),
                    0.0,
                    Color32::from_white_alpha(26),
                );
            }
        }
        for (frame, names) in &row.marks {
            let keys: Vec<KeyRef> = names.iter().map(|n| (row.object, n.clone(), *frame)).collect();
            let chosen = keys.iter().filter(|key| st.anim.selected.contains(*key)).count();
            let centre = Pos2::new(span.x(shown(st, *frame, chosen > 0)) + 0.5, y);
            let under = pointer
                .is_some_and(|at| rect.contains(at) && (at.x - centre.x).abs() <= r + 2.0 && st.anim.drag.is_none());
            let size = if row.kind == Kind::Baked {
                r - 2.5
            } else if summary {
                r - 0.5
            } else {
                r
            } + if under { 1.0 } else { 0.0 };
            let (fill, line) = if chosen == keys.len() {
                (t.select_bright, Color32::WHITE)
            } else if chosen > 0 {
                (t.select_soft, t.select_bright)
            } else if summary {
                (t.text_dim, Color32::from_black_alpha(160))
            } else {
                (t.text, Color32::from_black_alpha(160))
            };
            if copying && chosen > 0 {
                // The key stays where it was while its copy is dragged.
                diamond(&p, Pos2::new(span.x(*frame as f32) + 0.5, y), size, t.text, line);
            }
            let held = !summary && keys.first().and_then(|key| key_of(st, key)).map(|key| key.ease) == Some(Ease::Step);
            if held {
                // A key that holds is a square.
                let square = Rect::from_center_size(centre, Vec2::splat(size * 1.5));
                p.rect_filled(square, 1.0, fill);
                p.rect_stroke(square, 1.0, Stroke::new(1.0, line), egui::StrokeKind::Outside);
            } else {
                diamond(&p, centre, size, fill, line);
            }
            marks.push(Mark {
                at: centre,
                keys,
                point: None,
            });
        }
    }
    marks
}

/// The clip a character plays, as a strip under her keys: a block each
/// pass, named, dimmed while its baked keys play in its place.
fn clip(ui: &Ui, k: &Look, st: &State, span: &Span, rect: Rect, id: ObjectId) {
    let t = &k.t;
    // The card under the playhead, else her first, until cards are drawn
    // each on its own.
    let Some(clip) = st.doc.scene().animation_at(id, st.clock) else {
        return;
    };
    let read = st.live.as_ref().and_then(|l| l.built(id)).and_then(|b| b.animation);
    let (fixed, loops, seconds) = read.unwrap_or((false, true, 0.0));
    let end = span.frames as f32;
    let pass = if fixed || seconds <= 0.0 {
        end
    } else {
        (seconds / clip.speed.abs().max(0.01) * span.fps).max(1.0)
    };
    let off = st
        .doc
        .scene()
        .sequence
        .track(id)
        .is_some_and(|t| t.baked_on().is_some());
    let tint = crate::kinds::Kind::Animation.color();
    let (fill, line, text) = if off {
        (Theme::glass(tint, 22), Theme::glass(tint, 70), t.text_dim)
    } else {
        (Theme::glass(tint, 70), Theme::glass(tint, 200), t.text_bright)
    };
    let p = ui.painter().with_clip_rect(rect.intersect(span.rect));
    let mut from = -(clip.start.rem_euclid(1.0)) * pass;
    let mut n = 0;
    while from < end && n < 2000 {
        let to = if loops || clip.force_loop {
            from + pass
        } else {
            end.max(from + pass)
        };
        let block = Rect::from_min_max(
            Pos2::new(span.x(from.max(0.0)), rect.top() + 3.0),
            Pos2::new(span.x(to.min(end)), rect.bottom() - 4.0),
        );
        if block.width() > 2.0 && block.right() > rect.left() && block.left() < rect.right() {
            let block = block.shrink2(Vec2::new(0.5, 0.0));
            p.rect_filled(block, 3.0, fill);
            p.rect_stroke(block, 3.0, Stroke::new(1.0, line), egui::StrokeKind::Inside);
            let inner = p.with_clip_rect(block.shrink2(Vec2::new(4.0, 0.0)).intersect(span.rect));
            let mark = if n == 0 { icon::FILM_REEL } else { icon::REPEAT };
            glyph(
                &inner,
                k,
                Pos2::new(block.left() + 12.0, block.center().y),
                mark,
                12.0,
                text,
            );
            if n == 0 {
                inner.text(
                    Pos2::new(block.left() + 22.0, block.center().y),
                    Align2::LEFT_CENTER,
                    &clip.name,
                    k.small(),
                    text,
                );
            }
            if !(loops || clip.force_loop) && to > from + pass {
                // Past its end the clip holds its last frame.
                let hold = span.x(from + pass);
                p.rect_filled(
                    Rect::from_min_max(
                        Pos2::new(hold, block.top() + 1.0),
                        Pos2::new(hold + 1.0, block.bottom() - 1.0),
                    ),
                    0.0,
                    line,
                );
            }
        }
        from = to;
        n += 1;
    }
}

/// Where the sounds of a character's clip fall, in seconds from the
/// scene's start: each cue of the clip's state once a pass, as the clip's
/// blocks pass, moved with the clip's start and speed.
pub fn sound_times(st: &State, id: ObjectId, end: f32) -> Vec<f32> {
    // The card under the playhead, else her first, until cards are drawn
    // each on its own.
    let Some(clip) = st.doc.scene().animation_at(id, st.clock) else {
        return Vec::new();
    };
    let (Some(points), Some((fixed, loops, seconds))) = (
        st.cues.points(id),
        st.live.as_ref().and_then(|l| l.built(id)).and_then(|b| b.animation),
    ) else {
        return Vec::new();
    };
    if fixed {
        return Vec::new();
    }
    let pass = seconds / clip.speed.abs().max(0.01);
    rk_chara::sound_cues::times(points, clip.start, pass, loops || clip.force_loop, end)
}

/// The sounds of a character's clip as `sound_times` places them, each
/// with its sound's name.
pub fn sound_marks(st: &State, id: ObjectId, end: f32) -> Vec<(f32, String)> {
    // The card under the playhead, else her first, until cards are drawn
    // each on its own.
    let Some(clip) = st.doc.scene().animation_at(id, st.clock) else {
        return Vec::new();
    };
    let (Some(points), Some(names), Some((fixed, loops, seconds))) = (
        st.cues.points(id),
        st.cues.point_names(id),
        st.live.as_ref().and_then(|l| l.built(id)).and_then(|b| b.animation),
    ) else {
        return Vec::new();
    };
    if fixed {
        return Vec::new();
    }
    let pass = seconds / clip.speed.abs().max(0.01);
    let mut out: Vec<(f32, String)> = points
        .iter()
        .zip(names)
        .flat_map(|(at, name)| {
            rk_chara::sound_cues::times(&[*at], clip.start, pass, loops || clip.force_loop, end)
                .into_iter()
                .map(move |t| (t, name.clone()))
        })
        .collect();
    out.sort_by(|a, b| a.0.total_cmp(&b.0));
    out
}

/// The sounds a clip plays, as ticks in the row under it. They are made
/// from the game's list each time, so they cannot be picked or moved;
/// they go dim while the clip's baked keys play or her sounds are muted.
fn sounds(st: &State, span: &Span, p: &Painter, rect: Rect, id: ObjectId) {
    let off = st
        .doc
        .scene()
        .sequence
        .track(id)
        .is_some_and(|t| t.baked_on().is_some())
        || crate::voices::settings(st, id).sounds_off;
    let tint = crate::kinds::Kind::Animation.color();
    let color = if off {
        Theme::glass(tint, 70)
    } else {
        Theme::glass(tint, 230)
    };
    let fps = span.fps.max(1.0);
    let tick = (rect.height() * 0.5).max(6.0);
    for time in sound_times(st, id, span.frames as f32 / fps) {
        let x = span.x(time * fps).round() + 0.5;
        let bar = Rect::from_center_size(Pos2::new(x, rect.center().y), Vec2::new(2.0, tick));
        p.rect_filled(bar, 1.0, color);
    }
}

/// How long each line of a character's Voice row lasts, as a faint band
/// from its key, and where the row's repeat says it again, as dim marks.
fn voice_lengths(k: &Look, st: &State, span: &Span, p: &Painter, rect: Rect, row: &Row, r: f32) {
    let Some(track) = st.doc.scene().sequence.track(row.object) else {
        return;
    };
    let fps = span.fps.max(1.0);
    let tint = crate::kinds::Kind::Animation.color();
    let seconds = |key: &crate::sequence::VoiceKey| crate::voices::known_seconds(st, row.object, &key.clip_ref());
    let half = (rect.height() * 0.3).round();
    let band = |from: f32, lasts: f32| {
        Rect::from_min_max(
            Pos2::new(span.x(from * fps), rect.center().y - half),
            Pos2::new(span.x((from + lasts) * fps), rect.center().y + half),
        )
    };
    // A line is heard until it ends or the next one stops it.
    for (i, key) in track.voice.iter().enumerate() {
        if let Some(lasts) = seconds(key) {
            let next = track.voice.get(i + 1).map_or(f32::MAX, |k| k.time - key.time);
            p.rect_filled(band(key.time, lasts.min(next)), 3.0, Theme::glass(tint, 38));
        }
    }
    // The repeats, as far as the sequence goes.
    let every = crate::voices::repeats(&track.voice, track.voice_repeat, seconds);
    let end = st.doc.scene().sequence.length;
    for (key, every) in track.voice.iter().zip(every) {
        let Some(every) = every else { continue };
        let mut time = key.time + every;
        let mut n = 0;
        while time <= end && n < 2000 {
            if let Some(lasts) = seconds(key) {
                p.rect_filled(band(time, lasts), 3.0, Theme::glass(tint, 16));
            }
            let at = Pos2::new(span.x(time * fps) + 0.5, rect.center().y);
            diamond(
                p,
                at,
                r - 1.5,
                Theme::glass(k.t.text_dim, 70),
                Theme::glass(k.t.text_dim, 120),
            );
            time += every;
            n += 1;
        }
    }
}

/// The lines of a character's Voice row, each named beside its key, as
/// far as the next key leaves room.
fn voice_names(k: &Look, st: &State, span: &Span, p: &Painter, rect: Rect, row: &Row) {
    let Some(track) = st.doc.scene().sequence.track(row.object) else {
        return;
    };
    let fps = span.fps.max(1.0);
    let xs: Vec<f32> = track.voice.iter().map(|key| span.x(key.time * fps)).collect();
    for (i, key) in track.voice.iter().enumerate() {
        let text = super::voice::key_label(st, key);
        let left = xs[i] + 8.0;
        let right = xs.get(i + 1).map_or(rect.right(), |x| x - 8.0);
        if right - left < 12.0 {
            continue;
        }
        let clip = Rect::from_min_max(Pos2::new(left, rect.top()), Pos2::new(right, rect.bottom()));
        p.with_clip_rect(clip.intersect(p.clip_rect())).text(
            Pos2::new(left, rect.center().y),
            Align2::LEFT_CENTER,
            &text,
            k.small(),
            k.t.text_dim,
        );
    }
}

/// The ease the selected keys share.
pub fn ease_of(st: &State) -> Option<Ease> {
    let mut eases = st
        .anim
        .selected
        .iter()
        .filter_map(|key| key_of(st, key))
        .map(|k| k.ease);
    let first = eases.next()?;
    eases.all(|e| e == first).then_some(first)
}

/// Changes the scene's sequence as one step of the history; `change`
/// gets the sequence and its frames a second.
fn edit(st: &mut State, held: bool, change: impl FnOnce(&mut crate::sequence::Sequence, f32)) {
    let mut sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    change(&mut sequence, fps);
    sequence.tidy();
    st.doc.edit_sequence(sequence, held);
}

/// Puts a key on a frame of a bone's keys, over any key there.
pub(super) fn put(list: &mut Vec<Key>, mut key: Key, frame: i32, fps: f32) {
    key.time = frame as f32 / fps;
    list.retain(|k| frame_of(k.time, fps) != frame);
    let at = list.partition_point(|k| k.time < key.time);
    list.insert(at, key);
}

/// Gives the selected keys this ease.
pub fn set_ease(st: &mut State, ease: Ease) {
    let selected = st.anim.selected.clone();
    edit(st, false, |sequence, fps| {
        for (object, name, frame) in &selected {
            if let Some(key) = key_mut(sequence, &(*object, name.clone(), *frame), fps) {
                key.ease = ease;
            }
        }
    });
}

/// Moves the selected keys, each to the frame `to` gives for its own, or
/// puts copies of them there. The moved keys stay selected.
pub fn retime(st: &mut State, to: impl Fn(i32) -> i32, copy: bool) {
    retime_held(st, to, copy, false);
}

/// As `retime`; with `held` the change joins the step of a drag.
pub fn retime_held(st: &mut State, to: impl Fn(i32) -> i32, copy: bool, held: bool) {
    let selected = st.anim.selected.clone();
    let mut next = BTreeSet::new();
    edit(st, held, |sequence, fps| {
        let last = frame_of(sequence.length, fps);
        for track in &mut sequence.tracks {
            let mut lifted = Vec::new();
            let mut voices = Vec::new();
            let owner = track.object;
            for (_, name, frame) in selected.iter().filter(|key| key.0 == owner) {
                // A keyed line moves in the track's voice.
                if name == VOICE {
                    let Some(at) = track.voice.iter().position(|k| frame_of(k.time, fps) == *frame) else {
                        continue;
                    };
                    let key = if copy {
                        track.voice[at].clone()
                    } else {
                        track.voice.remove(at)
                    };
                    voices.push((to(*frame).clamp(0, last), key));
                    continue;
                }
                let Some(list) = track.list_mut(name) else { continue };
                let Some(at) = list.iter().position(|k| frame_of(k.time, fps) == *frame) else {
                    continue;
                };
                let key = if copy { list[at] } else { list.remove(at) };
                lifted.push((name.clone(), to(*frame).clamp(0, last), key));
            }
            for (name, frame, key) in lifted {
                if let Some(list) = track.list_mut(&name) {
                    put(list, key, frame, fps);
                    next.insert((track.object, name, frame));
                }
            }
            for (frame, key) in voices.drain(..) {
                track.put_voice(key, frame, fps);
                next.insert((track.object, VOICE.to_owned(), frame));
            }
        }
    });
    st.anim.selected = next;
}

/// A key of a sequence, to change it.
pub fn key_mut<'a>(
    sequence: &'a mut crate::sequence::Sequence,
    (object, name, frame): &KeyRef,
    fps: f32,
) -> Option<&'a mut Key> {
    let track: &mut Track = sequence.tracks.iter_mut().find(|t| t.object == *object)?;
    track
        .list_mut(name)?
        .iter_mut()
        .find(|k| frame_of(k.time, fps) == *frame)
}

/// Changes the selected keys' edits, each by `change`, as part of a
/// drag's step.
pub fn set_edits(st: &mut State, change: impl Fn(&KeyRef, rk_chara::pose::BoneEdit) -> rk_chara::pose::BoneEdit) {
    let selected = st.anim.selected.clone();
    edit(st, true, |sequence, fps| {
        for at in &selected {
            if let Some(key) = key_mut(sequence, at, fps) {
                key.edit = change(at, key.edit);
            }
        }
    });
}

/// Deletes the selected keys.
pub fn delete(st: &mut State) {
    let selected = std::mem::take(&mut st.anim.selected);
    edit(st, false, |sequence, fps| {
        for (object, name, frame) in &selected {
            if let Some(track) = sequence.tracks.iter_mut().find(|t| t.object == *object) {
                if name == VOICE {
                    track.voice.retain(|k| frame_of(k.time, fps) != *frame);
                } else if let Some(list) = track.list_mut(name) {
                    list.retain(|k| frame_of(k.time, fps) != *frame);
                }
            }
        }
    });
}

/// Copies the selected keys, each by its frames after the first of them.
pub fn copy(st: &mut State) {
    let Some(first) = st.anim.selected.iter().map(|key| key.2).min() else {
        return;
    };
    st.anim.clipboard = st
        .anim
        .selected
        .iter()
        .filter_map(|key| Some((key.1.clone(), key.2 - first, key_of(st, key)?)))
        .collect();
}

/// Pastes the copied keys on a character from the playhead on; keys
/// copied from one bone go to `onto` when it is given.
pub fn paste(st: &mut State, object: ObjectId, onto: Option<&str>) {
    let copied = st.anim.clipboard.clone();
    if copied.is_empty() {
        return;
    }
    let here = now(st).round() as i32;
    let one = copied.iter().all(|(name, ..)| *name == copied[0].0);
    let owner = st.doc.scene().get(object).map(|o| o.name.clone()).unwrap_or_default();
    let mut next = BTreeSet::new();
    edit(st, false, |sequence, fps| {
        let last = frame_of(sequence.length, fps);
        let track = sequence.track_mut(object, &owner);
        for (name, after, key) in copied {
            let name = match onto {
                Some(onto) if one => onto.to_owned(),
                _ => name,
            };
            let frame = (here + after).clamp(0, last);
            if let Some(list) = track.list_mut(&name) {
                put(list, key, frame, fps);
                next.insert((object, name, frame));
            }
        }
    });
    st.anim.selected = next;
}

/// Keys just chosen open the Animation page of Properties, as a click on
/// one does.
fn keys_chosen(st: &mut State) {
    if !st.anim.selected.is_empty() {
        st.property_tab = 1;
    }
}

/// The marks' pointer work over `area`: a click selects a mark's keys
/// (Shift adds), a drag from a mark moves the selected keys along the
/// frames (Alt copies, and the scale switch scales around the playhead),
/// a drag from empty time selects in a box, and the right button opens
/// the keys' menu, with the line picker's items over a Voice row of
/// `voices`. `reach` is how far from a mark's centre counts.
#[allow(clippy::too_many_arguments)]
pub fn interact(
    ui: &mut Ui,
    k: &Look,
    st: &mut State,
    span: &Span,
    area: Rect,
    id: Id,
    marks: &[Mark],
    reach: f32,
    curves: Option<&Curves>,
    voices: &[(Rect, ObjectId)],
) {
    let resp = ui.interact(area, id, Sense::click_and_drag());
    let hit = |at: Pos2| {
        marks
            .iter()
            .filter(|m| (m.at.x - at.x).abs() <= reach + 2.0 && (m.at.y - at.y).abs() <= reach + 4.0)
            .min_by(|a, b| {
                a.at.distance_sq(at)
                    .partial_cmp(&b.at.distance_sq(at))
                    .unwrap_or(std::cmp::Ordering::Equal)
            })
    };
    let (shift, alt, origin, pointer) = ui.input(|i| {
        (
            i.modifiers.shift,
            i.modifiers.alt,
            i.pointer.press_origin(),
            i.pointer.latest_pos(),
        )
    });
    // A mark picked: its bone becomes the chosen one.
    let pick = |st: &mut State, mark: &Mark| {
        if let [(object, name, _)] = mark
            .keys
            .as_slice()
            .iter()
            .filter(|key| key.1 != VOICE)
            .collect::<Vec<_>>()[..]
        {
            super::choose(st, *object, name);
        } else if let Some((object, ..)) = mark.keys.first() {
            st.doc.selected = Some(*object);
        }
        st.property_tab = 1;
    };
    if resp.drag_started_by(egui::PointerButton::Primary) {
        let from = origin.or(pointer).unwrap_or(area.center());
        match hit(from) {
            Some(mark) => {
                let handle = matches!(mark.point, Some(Point::Handle { .. }));
                if !handle && !mark.keys.iter().all(|key| st.anim.selected.contains(key)) {
                    if !shift {
                        st.anim.selected.clear();
                    }
                    st.anim.selected.extend(mark.keys.iter().cloned());
                }
                if !handle {
                    pick(st, mark);
                }
                let kind = match mark.point {
                    Some(Point::Handle { leaves, axis }) => DragKind::Handle { leaves, axis },
                    _ if st.anim.scale => DragKind::Scale,
                    Some(Point::Curve { axis }) => DragKind::Point { axis },
                    None => DragKind::Move { copy: alt },
                };
                // A drag of the graph changes the keys as it goes, each
                // frame from how they were when it began.
                if matches!(kind, DragKind::Point { .. } | DragKind::Handle { .. }) {
                    let sequence = st.doc.scene().sequence.clone();
                    st.anim.drag_from = Some((sequence, st.anim.selected.clone(), from));
                    st.anim.handle = mark.keys.first().cloned();
                }
                let frame = span.frame(from.x);
                st.anim.drag = Some(Drag {
                    kind,
                    from: frame,
                    to: frame,
                    pivot: now(st).round(),
                });
            }
            None => {
                if !shift {
                    st.anim.selected.clear();
                }
                st.anim.drag = Some(Drag {
                    kind: DragKind::Select(from),
                    from: 0.0,
                    to: 0.0,
                    pivot: 0.0,
                });
            }
        }
    }
    if let (Some(drag), Some(at)) = (st.anim.drag.as_mut(), pointer) {
        drag.to = span.frame(at.x);
        let kind = drag.kind;
        if let (DragKind::Point { .. } | DragKind::Handle { .. }, Some(curves)) = (kind, curves) {
            super::graph::drag(st, span, kind, at, curves);
        }
        if let DragKind::Select(from) = kind {
            let reach = Rect::from_two_pos(from, at).intersect(area);
            let p = ui.painter().with_clip_rect(area);
            p.rect_filled(reach, 0.0, Theme::glass(k.t.select, 40));
            p.rect_stroke(
                reach,
                0.0,
                Stroke::new(1.0, k.t.select_bright),
                egui::StrokeKind::Inside,
            );
        }
    }
    let down = ui.input(|i| i.pointer.primary_down());
    if st.anim.drag.is_some() && (resp.drag_stopped() || !down && !resp.dragged()) {
        let drag = st.anim.drag.take().unwrap_or(Drag {
            kind: DragKind::Scale,
            from: 0.0,
            to: 0.0,
            pivot: 0.0,
        });
        match drag.kind {
            DragKind::Select(from) => {
                let reach = Rect::from_two_pos(from, pointer.unwrap_or(from)).expand(2.0);
                for mark in marks.iter().filter(|m| reach.contains(m.at)) {
                    st.anim.selected.extend(mark.keys.iter().cloned());
                }
                keys_chosen(st);
            }
            DragKind::Move { copy } => {
                let moved = |frame: i32| drag.moved(frame, true) as i32;
                if copy || moved(0) != 0 {
                    retime(st, moved, copy);
                }
            }
            DragKind::Scale => retime(st, |frame| drag.moved(frame, true) as i32, false),
            DragKind::Point { .. } | DragKind::Handle { .. } => {
                st.anim.drag_from = None;
                st.anim.handle = None;
                st.anim.frozen = None;
            }
        }
    }
    if resp.clicked() {
        match resp.interact_pointer_pos().and_then(hit) {
            Some(mark) => {
                let all = mark.keys.iter().all(|key| st.anim.selected.contains(key));
                if shift && all {
                    for key in &mark.keys {
                        st.anim.selected.remove(key);
                    }
                } else {
                    if !shift {
                        st.anim.selected.clear();
                    }
                    st.anim.selected.extend(mark.keys.iter().cloned());
                    pick(st, mark);
                }
            }
            None if !shift => st.anim.selected.clear(),
            None => {}
        }
    }
    if resp.double_clicked() {
        if let Some(frame) = resp
            .interact_pointer_pos()
            .and_then(hit)
            .and_then(|m| m.keys.first())
            .map(|key| key.2)
        {
            super::time::go_to(st, frame as f32);
        }
    }
    let at = id.with("menu at");
    if resp.secondary_clicked() {
        if let Some(pos) = resp.interact_pointer_pos() {
            let mark = hit(pos);
            if let Some(mark) = mark {
                if !mark.keys.iter().all(|key| st.anim.selected.contains(key)) {
                    st.anim.selected = mark.keys.iter().cloned().collect();
                }
                keys_chosen(st);
            }
            let frame = mark
                .and_then(|m| m.keys.first())
                .map(|key| key.2)
                .unwrap_or_else(|| (span.frame(pos.x).round() as i32).clamp(0, span.frames));
            let voice = voices.iter().find(|(r, _)| r.contains(pos)).map(|(r, o)| (*o, *r));
            ui.data_mut(|d| d.insert_temp(at, (mark.is_some(), frame, voice, pos)));
        }
    }
    let all: Vec<KeyRef> = marks.iter().flat_map(|m| m.keys.iter().cloned()).collect();
    resp.context_menu(|ui| {
        ui.set_min_width(190.0);
        let (on_key, frame, voice, pos): (bool, i32, Option<(ObjectId, Rect)>, Pos2) =
            ui.data(|d| d.get_temp(at)).unwrap_or((false, 0, None, Pos2::ZERO));
        if let Some((object, lane)) = voice {
            let ctx = ui.ctx().clone();
            let keyed = on_key && st.anim.selected.contains(&(object, VOICE.to_owned(), frame));
            let (mark, text, target) = if keyed {
                (
                    icon::SWAP,
                    "Change line".to_owned(),
                    crate::voices::Target::Change(frame),
                )
            } else {
                (
                    icon::PLUS,
                    format!("Add line at {frame}"),
                    crate::voices::Target::At(frame),
                )
            };
            if widgets::menu_item(ui, k, mark, &text, "", true) {
                super::voice::open(st, &ctx, object, target, pos, lane);
            }
            ui.separator();
        }
        if on_key {
            key_items(ui, k, st, &all);
        } else {
            empty_items(ui, k, st, frame, &all);
        }
    });
}

/// Sets keys on a frame for the selected character, as the K key does at
/// the playhead.
fn set_key_at(st: &mut State, frame: i32) {
    let Some(id) = st.doc.selected else { return };
    super::time::go_to(st, frame as f32);
    let bones = crate::keying::bones_to_key(st, id);
    crate::keying::set_keys(st, id, &bones);
}

/// The menu of the selected keys, with ways to go to them and to widen
/// the selection.
fn key_items(ui: &mut Ui, k: &Look, st: &mut State, all: &[KeyRef]) {
    let any = !st.anim.selected.is_empty();
    // A line has no curve: its keys alone take no interpolation.
    let lines_only = any && st.anim.selected.iter().all(|key| key.1 == VOICE);
    ui.add_enabled_ui(!lines_only, |ui| {
        widgets::menu_sub(ui, k, icon::BEZIER_CURVE, "Interpolation", |ui| {
            let current = ease_of(st);
            for (ease, name, _) in super::time::EASES {
                if widgets::check_item(ui, k, current == Some(ease), name, "").clicked() {
                    set_ease(st, ease);
                    ui.close();
                }
            }
        });
    });
    // A line selected alone can be tried.
    let mut lines = st.anim.selected.iter().filter(|key| key.1 == VOICE);
    let line = match (lines.next(), lines.next()) {
        (Some((object, _, frame)), None) => super::voice::key_at(st, *object, *frame).map(|key| (*object, key)),
        _ => None,
    };
    if let Some((object, key)) = line {
        let blocked = super::voice::try_blocked(st, object);
        if widgets::menu_item_why(
            ui,
            k,
            icon::PLAY,
            "Try line",
            "",
            blocked.is_none(),
            blocked.unwrap_or(""),
        ) {
            crate::voices::try_line(st, object, &key.clip_ref());
        }
    }
    let first = st.anim.selected.iter().map(|key| key.2).min();
    if widgets::menu_item(ui, k, icon::CROSSHAIR, "Go to key", "", first.is_some()) {
        if let Some(frame) = first {
            super::time::go_to(st, frame as f32);
        }
        ui.close();
    }
    widgets::menu_sub(ui, k, icon::SELECTION_ALL, "Select", |ui| {
        let frames: BTreeSet<i32> = st.anim.selected.iter().map(|key| key.2).collect();
        let bones: BTreeSet<(ObjectId, String)> = st.anim.selected.iter().map(|key| (key.0, key.1.clone())).collect();
        let pick = |keep: &dyn Fn(&KeyRef) -> bool| all.iter().filter(|key| keep(key)).cloned().collect();
        let mut next: Option<BTreeSet<KeyRef>> = None;
        if widgets::menu_item(ui, k, icon::COLUMNS, "Same frame", "", any) {
            next = Some(pick(&|key| frames.contains(&key.2)));
        }
        if widgets::menu_item(ui, k, icon::ROWS, "Same bone", "", any) {
            next = Some(pick(&|key| bones.contains(&(key.0, key.1.clone()))));
        }
        if widgets::menu_item(ui, k, icon::SELECTION_ALL, "All keys", "", !all.is_empty()) {
            next = Some(all.iter().cloned().collect());
        }
        if let Some(next) = next {
            st.anim.selected = next;
            keys_chosen(st);
            ui.close();
        }
    });
    ui.separator();
    if widgets::menu_item(ui, k, icon::COPY, "Copy", "Ctrl+C", any) {
        copy(st);
        ui.close();
    }
    let target = st.doc.selected.filter(|_| !st.anim.clipboard.is_empty());
    if widgets::menu_item(ui, k, icon::CLIPBOARD, "Paste", "Ctrl+V", target.is_some()) {
        if let Some(id) = target {
            paste(st, id, None);
        }
        ui.close();
    }
    if widgets::menu_item(
        ui,
        k,
        icon::COPY,
        "Duplicate",
        "Ctrl+D",
        any && st.doc.selected.is_some(),
    ) {
        copy(st);
        if let Some(id) = st.doc.selected {
            paste(st, id, None);
        }
        ui.close();
    }
    if widgets::menu_item(ui, k, icon::ARROWS_HORIZONTAL, "Move to playhead", "", any) {
        let first = st.anim.selected.iter().map(|key| key.2).min().unwrap_or(0);
        let by = now(st).round() as i32 - first;
        retime(st, |frame| frame + by, false);
        ui.close();
    }
    ui.separator();
    if widgets::menu_item(ui, k, icon::TRASH, "Delete", "Delete", any) {
        delete(st);
        ui.close();
    }
}

/// The menu of a frame with no key under the pointer: keying and pasting
/// there, a marker and the loop range, selecting and fitting.
fn empty_items(ui: &mut Ui, k: &Look, st: &mut State, frame: i32, all: &[KeyRef]) {
    let character = st.doc.selected.is_some();
    if widgets::menu_item(ui, k, icon::DIAMOND, &format!("Set key at {frame}"), "", character) {
        set_key_at(st, frame);
        ui.close();
    }
    let target = st.doc.selected.filter(|_| !st.anim.clipboard.is_empty());
    if widgets::menu_item(
        ui,
        k,
        icon::CLIPBOARD,
        &format!("Paste at {frame}"),
        "",
        target.is_some(),
    ) {
        if let Some(id) = target {
            super::time::go_to(st, frame as f32);
            paste(st, id, None);
        }
        ui.close();
    }
    ui.separator();
    widgets::menu_sub(ui, k, icon::FLAG_PENNANT, "Marker and loop", |ui| {
        super::time::here_items(ui, k, st, frame)
    });
    ui.separator();
    if widgets::menu_item(ui, k, icon::SELECTION_ALL, "Select all keys", "", !all.is_empty()) {
        st.anim.selected = all.iter().cloned().collect();
        keys_chosen(st);
        ui.close();
    }
    if widgets::menu_item(ui, k, icon::ARROWS_OUT_LINE_HORIZONTAL, "Fit to view", "Home", true) {
        st.anim.fit = true;
        ui.close();
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_chara::pose::BoneEdit;

    fn key(time: f32) -> Key {
        Key {
            time,
            edit: BoneEdit::default(),
            ease: Ease::Linear,
            handles: None,
        }
    }

    #[test]
    fn a_key_put_on_a_frame_replaces_the_one_there() {
        let mut list = vec![key(0.0), key(1.0), key(2.0)];
        put(&mut list, key(0.0), 30, 30.0);
        let times: Vec<f32> = list.iter().map(|k| k.time).collect();
        assert_eq!(times, [0.0, 1.0, 2.0]);
        put(&mut list, key(0.0), 45, 30.0);
        assert_eq!(list.len(), 4);
        assert_eq!(list[2].time, 1.5);
    }
}
