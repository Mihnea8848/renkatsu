// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Cards edited by hand, as sums over a sequence: moved, trimmed and
//! stretched by a drag and snapped to what is near, split, duplicated,
//! fitted to their passes, added and taken away. No edit lays two cards
//! of a track over each other: a card goes as far as the gap it is in
//! lets it. A drag is made again each frame from the sequence as it was
//! when it began, so that it ends as one step of the history.

use crate::scene::{ClipRef, ObjectId};
use crate::sequence::{Card, Sequence};

/// What is known of a card's clip: from the clip read for it, else from
/// what its file says of itself.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Clip {
    /// Seconds one pass takes at the clip's own speed.
    pub pass: f32,
    /// It starts over at its end, by itself or made to.
    pub loops: bool,
    /// It holds one pose.
    pub fixed: bool,
}

/// Where a card was taken by the pointer.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Grip {
    Body,
    Start,
    End,
}

/// A drag of cards.
#[derive(Debug, Clone, PartialEq)]
pub struct Drag {
    pub grip: Grip,
    /// The card taken.
    pub lead: u32,
    /// The cards that go with it: for a move every selected card, for an
    /// edge the one taken, each with its group's.
    pub ids: Vec<u32>,
    /// A move leaves the cards where they were and takes copies (Alt).
    pub copy: bool,
    /// An edge changes the speed and keeps the passes (Alt).
    pub stretch: bool,
    /// The sequence as it was when the drag began.
    pub from: Sequence,
    /// Seconds under the pointer when it began.
    pub grab: f32,
}

const FAR: f32 = 1.0e9;

/// Shifts in seconds, as closed ranges in order.
type Shifts = Vec<(f32, f32)>;

/// The shifts that put a stretch of `start`..`end` into a gap between
/// `others` (start and end of each, in order), none before the scene's
/// start.
fn fits(start: f32, end: f32, others: &[(f32, f32)], slack: f32) -> Shifts {
    let mut out = Vec::new();
    let mut free = 0.0f32;
    for &(s, e) in others {
        if s - free >= end - start - slack {
            out.push((free - start, s - end));
        }
        free = free.max(e);
    }
    out.push((free - start, FAR));
    out
}

/// The shifts both allow.
fn both(a: &Shifts, b: &Shifts) -> Shifts {
    let mut out = Vec::new();
    for &(a0, a1) in a {
        for &(b0, b1) in b {
            let (lo, hi) = (a0.max(b0), a1.min(b1));
            if lo <= hi {
                out.push((lo, hi));
            }
        }
    }
    out.sort_by(|x, y| x.0.total_cmp(&y.0));
    out
}

/// The shift of `shifts` nearest to `want`, on a frame.
fn nearest(shifts: &Shifts, want: f32, fps: f32) -> Option<f32> {
    let (lo, hi) = shifts
        .iter()
        .min_by(|a, b| distance(**a, want).total_cmp(&distance(**b, want)))
        .copied()?;
    let at = want.clamp(lo, hi);
    let on = (at * fps).round() / fps;
    if (lo - 1e-4..=hi + 1e-4).contains(&on) {
        return Some(on);
    }
    let (down, up) = ((at * fps).floor() / fps, (at * fps).ceil() / fps);
    [down, up]
        .into_iter()
        .find(|x| (lo - 1e-4..=hi + 1e-4).contains(x))
        .or(Some(at))
}

fn distance((lo, hi): (f32, f32), x: f32) -> f32 {
    if x < lo {
        lo - x
    } else if x > hi {
        x - hi
    } else {
        0.0
    }
}

/// The cards of a track that do not go: start and end of each, in order.
fn staying(sequence: &Sequence, object: ObjectId, going: &[u32]) -> Vec<(f32, f32)> {
    let cards = sequence.cards(object).iter().filter(|c| !going.contains(&c.id));
    cards.map(|c| (c.start, c.end())).collect()
}

/// Every card of the ids, with whose it is.
fn cards_of(sequence: &Sequence, ids: &[u32]) -> Vec<(ObjectId, Card)> {
    let cards = sequence
        .tracks
        .iter()
        .flat_map(|t| t.cards.iter().map(move |c| (t.object, c)));
    cards
        .filter(|(_, c)| ids.contains(&c.id))
        .map(|(o, c)| (o, c.clone()))
        .collect()
}

/// The ids with the cards of their groups, each once.
pub fn with_groups(sequence: &Sequence, ids: &[u32]) -> Vec<u32> {
    let mut out: Vec<u32> = Vec::new();
    for id in ids {
        for id in sequence.with_group(*id) {
            if !out.contains(&id) {
                out.push(id);
            }
        }
    }
    out
}

/// `want` moved onto the nearest of `snaps` that one of `edges` (moved by
/// `want`) comes within `reach` of, and the time it snapped to.
fn snap(want: f32, edges: &[f32], snaps: &[f32], reach: f32) -> (f32, Option<f32>) {
    let mut best: Option<(f32, f32)> = None;
    for edge in edges {
        for s in snaps {
            let off = s - (edge + want);
            if off.abs() <= reach && best.is_none_or(|(b, _)| off.abs() < b.abs()) {
                best = Some((off, *s));
            }
        }
    }
    match best {
        Some((off, at)) => (want + off, Some(at)),
        None => (want, None),
    }
}

/// The point of a card's clip `seconds` after its start, in passes.
fn clip_in_after(card: &Card, clip: Option<Clip>, seconds: f32) -> f32 {
    match clip {
        Some(clip) if !clip.fixed && clip.pass > 0.0 => {
            let at = card.clip_in + seconds * card.speed / clip.pass;
            if clip.loops {
                at.rem_euclid(1.0)
            } else {
                at
            }
        }
        _ => card.clip_in,
    }
}

/// The sequence the drag makes with the pointer at `to` seconds, and the
/// time it snapped to. The edges are drawn to `snaps` within `reach`
/// seconds.
pub fn dragged(
    drag: &Drag,
    to: f32,
    snaps: &[f32],
    reach: f32,
    clip: &dyn Fn(&Card) -> Option<Clip>,
) -> (Sequence, Option<f32>) {
    let from = &drag.from;
    let fps = from.fps.max(1.0);
    let frame = 1.0 / fps;
    let slack = frame * 0.25;
    let want = to - drag.grab;
    let going = cards_of(from, &drag.ids);
    let Some((_, lead)) = going.iter().find(|(_, c)| c.id == drag.lead).or(going.first()).cloned() else {
        return (from.clone(), None);
    };
    let mut sequence = from.clone();
    let (shift, at) = match drag.grip {
        Grip::Body => {
            let edges: Vec<f32> = going.iter().flat_map(|(_, c)| [c.start, c.end()]).collect();
            let (snapped, at) = snap(want, &edges, snaps, reach);
            // A copy leaves the cards it is of where they are, in its way.
            let stays: &[u32] = if drag.copy { &[] } else { &drag.ids };
            let mut shifts: Shifts = vec![(-FAR, FAR)];
            for (object, card) in &going {
                let others = staying(from, *object, stays);
                shifts = both(&shifts, &fits(card.start, card.end(), &others, slack));
            }
            let Some(shift) = nearest(&shifts, snapped, fps) else {
                return (from.clone(), None);
            };
            if drag.copy {
                let free = sequence.free_card_id();
                let mut group = sequence
                    .tracks
                    .iter()
                    .flat_map(|t| &t.cards)
                    .filter_map(|c| c.group)
                    .max()
                    .unwrap_or(0)
                    + 1;
                let mut groups: Vec<(u32, u32)> = Vec::new();
                for (free, (object, card)) in (free..).zip(&going) {
                    let mut copy = card.clone();
                    copy.id = free;
                    copy.start += shift;
                    if let Some(was) = card.group {
                        let new = match groups.iter().find(|(g, _)| *g == was) {
                            Some((_, new)) => *new,
                            None => {
                                groups.push((was, group));
                                group += 1;
                                group - 1
                            }
                        };
                        copy.group = Some(new);
                    }
                    if let Some(track) = sequence.tracks.iter_mut().find(|t| t.object == *object) {
                        track.cards.push(copy);
                    }
                }
            } else {
                for card in sequence.tracks.iter_mut().flat_map(|t| &mut t.cards) {
                    if drag.ids.contains(&card.id) {
                        card.start += shift;
                    }
                }
            }
            (shift - snapped, at)
        }
        Grip::End => {
            let (snapped, at) = snap(want, &[lead.end()], snaps, reach);
            let (mut lo, mut hi) = (-FAR, FAR);
            for (object, card) in &going {
                let next = staying(from, *object, &drag.ids)
                    .into_iter()
                    .filter(|(s, _)| *s >= card.end() - slack)
                    .map(|(s, _)| s)
                    .fold(FAR, f32::min);
                lo = lo.max(card.start + frame - card.end());
                hi = hi.min(next - card.end());
            }
            let Some(shift) = nearest(&vec![(lo, hi.max(lo))], snapped, fps) else {
                return (from.clone(), None);
            };
            for card in sequence.tracks.iter_mut().flat_map(|t| &mut t.cards) {
                if drag.ids.contains(&card.id) {
                    let length = (card.length + shift).max(frame);
                    if drag.stretch && length > 0.0 {
                        card.speed *= card.length / length;
                    }
                    card.length = length;
                }
            }
            (shift - snapped, at)
        }
        Grip::Start => {
            let (snapped, at) = snap(want, &[lead.start], snaps, reach);
            let (mut lo, mut hi) = (-FAR, FAR);
            for (object, card) in &going {
                let before = staying(from, *object, &drag.ids)
                    .into_iter()
                    .filter(|(_, e)| *e <= card.start + slack)
                    .map(|(_, e)| e)
                    .fold(0.0, f32::max);
                lo = lo.max(before - card.start);
                hi = hi.min(card.length - frame);
            }
            let Some(shift) = nearest(&vec![(lo, hi.max(lo))], snapped, fps) else {
                return (from.clone(), None);
            };
            for card in sequence.tracks.iter_mut().flat_map(|t| &mut t.cards) {
                if drag.ids.contains(&card.id) {
                    let length = (card.length - shift).max(frame);
                    if drag.stretch {
                        card.speed *= card.length / length;
                    } else {
                        // The picture under the rest of the card stays.
                        card.clip_in = clip_in_after(card, clip(card), shift);
                    }
                    card.start += shift;
                    card.length = length;
                }
            }
            (shift - snapped, at)
        }
    };
    sequence.tidy();
    // The snap shows only where the card went to it.
    (sequence, at.filter(|_| shift.abs() < frame * 0.5))
}

/// Moves a card, and its group's, to start at `start`, or as near as the
/// gaps let it.
pub fn move_to(sequence: &mut Sequence, id: u32, start: f32) {
    let Some((_, card)) = sequence.card(id) else { return };
    let grab = card.start;
    let drag = Drag {
        grip: Grip::Body,
        lead: id,
        ids: sequence.with_group(id),
        copy: false,
        stretch: false,
        from: sequence.clone(),
        grab,
    };
    *sequence = dragged(&drag, start, &[], 0.0, &|_| None).0;
}

/// Makes a card, and its group's, last `length` seconds, or as long as
/// the gap after it lets it.
pub fn set_length(sequence: &mut Sequence, id: u32, length: f32) {
    let Some((_, card)) = sequence.card(id) else { return };
    let grab = card.end();
    let to = card.start + length;
    let drag = Drag {
        grip: Grip::End,
        lead: id,
        ids: sequence.with_group(id),
        copy: false,
        stretch: false,
        from: sequence.clone(),
        grab,
    };
    *sequence = dragged(&drag, to, &[], 0.0, &|_| None).0;
}

/// Ends a card, and its group's, at `end` by changing its speed: its
/// passes stay. As far as the gap after it lets it.
pub fn stretch_to(sequence: &mut Sequence, id: u32, end: f32) {
    let Some((_, card)) = sequence.card(id) else { return };
    let grab = card.end();
    let drag = Drag {
        grip: Grip::End,
        lead: id,
        ids: sequence.with_group(id),
        copy: false,
        stretch: true,
        from: sequence.clone(),
        grab,
    };
    *sequence = dragged(&drag, end, &[], 0.0, &|_| None).0;
}

/// Whether a card can be cut at `t`: a frame of it either side.
pub fn can_split(card: &Card, t: f32, fps: f32) -> bool {
    let frame = 1.0 / fps.max(1.0);
    t >= card.start + frame - 1e-4 && t <= card.end() - frame + 1e-4
}

/// Cuts a card, and its group's, in two at `t`: the second part plays on
/// from where the first stops, and is what the gap after it follows. The
/// new cards' numbers.
pub fn split(sequence: &mut Sequence, id: u32, t: f32, clip: &dyn Fn(&Card) -> Option<Clip>) -> Vec<u32> {
    let fps = sequence.fps.max(1.0);
    let t = (t * fps).round() / fps;
    let ids = sequence.with_group(id);
    if !cards_of(sequence, &ids).iter().all(|(_, c)| can_split(c, t, fps)) {
        return Vec::new();
    }
    let mut free = sequence.free_card_id();
    let group = sequence
        .tracks
        .iter()
        .flat_map(|t| &t.cards)
        .filter_map(|c| c.group)
        .max()
        .unwrap_or(0)
        + 1;
    let mut made = Vec::new();
    for track in &mut sequence.tracks {
        let mut parts = Vec::new();
        for card in track.cards.iter_mut().filter(|c| ids.contains(&c.id)) {
            let mut second = card.clone();
            second.id = free;
            free += 1;
            second.start = t;
            second.length = card.end() - t;
            second.clip_in = clip_in_after(card, clip(card), t - card.start);
            second.blend_in = 0.0;
            second.group = card.group.map(|_| group);
            card.length = t - card.start;
            made.push(second.id);
            parts.push(second);
        }
        track.cards.extend(parts);
    }
    sequence.tidy();
    made
}

/// Copies of cards, each with its group's, each put in the first gap
/// after it that holds it. The copies' numbers.
pub fn duplicate(sequence: &mut Sequence, ids: &[u32]) -> Vec<u32> {
    let mut made = Vec::new();
    let mut done: Vec<u32> = Vec::new();
    for id in ids {
        if done.contains(id) {
            continue;
        }
        let group = sequence.with_group(*id);
        done.extend(&group);
        let Some((_, card)) = sequence.card(*id) else { continue };
        let (start, length) = (card.start, card.length);
        let fps = sequence.fps.max(1.0);
        let slack = 0.25 / fps;
        let mut shifts: Shifts = vec![(length, FAR)];
        for (object, card) in cards_of(sequence, &group) {
            let others = staying(sequence, object, &[]);
            shifts = both(&shifts, &fits(card.start, card.end(), &others, slack));
        }
        let Some(shift) = shifts.first().map(|s| s.0) else {
            continue;
        };
        let before: Vec<u32> = sequence.tracks.iter().flat_map(|t| &t.cards).map(|c| c.id).collect();
        let drag = Drag {
            grip: Grip::Body,
            lead: *id,
            ids: group,
            copy: true,
            stretch: false,
            from: sequence.clone(),
            grab: start,
        };
        *sequence = dragged(&drag, start + shift, &[], 0.0, &|_| None).0;
        let cards = sequence.tracks.iter().flat_map(|t| &t.cards);
        made.extend(cards.map(|c| c.id).filter(|c| !before.contains(c)));
    }
    made
}

/// The length that ends a card on the end of a pass: the one it is in,
/// when it loops and does not end on one already.
pub fn completed_length(card: &Card, clip: Option<Clip>) -> Option<f32> {
    let clip = clip.filter(|c| c.loops && !c.fixed && c.pass > 0.0 && card.speed > 0.0)?;
    let ends = card.clip_in + card.length * card.speed / clip.pass;
    let whole = ends.ceil();
    let length = (whole - card.clip_in) * clip.pass / card.speed;
    (length - card.length > 1e-3).then_some(length)
}

/// The length of one pass of a card at its speed.
pub fn pass_length(card: &Card, clip: Option<Clip>) -> Option<f32> {
    let clip = clip.filter(|c| !c.fixed && c.pass > 0.0 && card.speed > 0.0)?;
    Some(clip.pass / card.speed)
}

/// The gap of a track a time is in: from the end of the card before it
/// (or the start) to the start of the next (or nothing).
pub fn gap_at(sequence: &Sequence, object: ObjectId, t: f32) -> Option<(f32, Option<f32>)> {
    let cards = sequence.cards(object);
    if cards.iter().any(|c| c.start <= t && t < c.end()) {
        return None;
    }
    let from = cards
        .iter()
        .filter(|c| c.end() <= t)
        .map(|c| c.end())
        .fold(0.0, f32::max);
    let to = cards.iter().filter(|c| c.start > t).map(|c| c.start).reduce(f32::min);
    Some((from, to))
}

/// Takes the gap a time is in out of a track: the cards after it, and
/// their groups', move back by its length. Whether there was room.
pub fn close_gap(sequence: &mut Sequence, object: ObjectId, t: f32) -> bool {
    let Some((from, Some(to))) = gap_at(sequence, object, t) else {
        return false;
    };
    let after: Vec<u32> = sequence
        .cards(object)
        .iter()
        .filter(|c| c.start >= to)
        .map(|c| c.id)
        .collect();
    let ids = with_groups(sequence, &after);
    let drag = Drag {
        grip: Grip::Body,
        lead: after[0],
        ids,
        copy: false,
        stretch: false,
        from: sequence.clone(),
        grab: to,
    };
    let (next, _) = dragged(&drag, from, &[], 0.0, &|_| None);
    let moved = next.card(after[0]).is_some_and(|(_, c)| (c.start - from).abs() < 1e-4);
    if moved {
        *sequence = next;
    }
    moved
}

/// How long a card of a clip just put on a track lasts: some seconds of
/// passes for one that loops, one pass for one that plays once.
pub fn first_length(clip: Option<Clip>, fps: f32) -> f32 {
    const SOME: f32 = 3.0;
    let frame = 1.0 / fps.max(1.0);
    let length = match clip {
        Some(c) if !c.fixed && c.pass > 0.0 && c.loops => (SOME / c.pass).ceil().max(1.0) * c.pass,
        Some(c) if !c.fixed && c.pass > 0.0 => c.pass,
        _ => SOME,
    };
    ((length / frame).round() * frame).max(frame)
}

/// Puts a card of an animation on a track at `t`, in the gap there, as
/// long as `length` or the gap. Its number, when there was room.
pub fn add(
    sequence: &mut Sequence,
    object: ObjectId,
    name: &str,
    t: f32,
    length: f32,
    animation: crate::scene::Animation,
) -> Option<u32> {
    let fps = sequence.fps.max(1.0);
    let t = ((t * fps).round() / fps).max(0.0);
    let (_, next) = gap_at(sequence, object, t)?;
    let length = next.map_or(length, |n| length.min(n - t));
    if length < 0.5 / fps {
        return None;
    }
    let card = Card::new(0, t, length, animation);
    Some(sequence.put_card(object, name, card))
}

/// Gives a card, and its group's, another clip; where and how long it
/// plays, its speed and its edits stay.
pub fn replace(sequence: &mut Sequence, id: u32, clip: ClipRef) {
    let ids = sequence.with_group(id);
    let Some((owner, _)) = sequence.card(id) else { return };
    for track in &mut sequence.tracks {
        for card in track.cards.iter_mut().filter(|c| ids.contains(&c.id)) {
            // A partner keeps the half of the position it plays.
            if track.object == owner {
                card.clip = clip.clone();
            }
        }
    }
    sequence.tidy();
}

/// Switches cards, and their groups', off or on.
pub fn mute(sequence: &mut Sequence, ids: &[u32], off: bool) {
    let ids = with_groups(sequence, ids);
    for card in sequence.tracks.iter_mut().flat_map(|t| &mut t.cards) {
        if ids.contains(&card.id) {
            card.off = off;
        }
    }
    sequence.tidy();
}

/// Takes cards, and their groups', off the sequence.
pub fn delete(sequence: &mut Sequence, ids: &[u32]) {
    for id in with_groups(sequence, ids) {
        sequence.remove_card(id);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::Animation;

    const HER: ObjectId = ObjectId(7);
    const HIM: ObjectId = ObjectId(8);

    fn animation(name: &str) -> Animation {
        let mut animation = Animation::maker_pose();
        animation.clip.name = name.to_owned();
        animation.clip.state = name.to_owned();
        animation.speed = 1.0;
        animation.start = 0.0;
        animation
    }

    /// Her cards at 0..2 (Kiss) and 4..7 (Walk), 30 frames a second.
    fn scene() -> (Sequence, u32, u32) {
        let mut s = Sequence {
            length: 10.0,
            ..Sequence::default()
        };
        let a = s.put_card(HER, "Her", Card::new(0, 0.0, 2.0, animation("Kiss")));
        let b = s.put_card(HER, "Her", Card::new(0, 4.0, 3.0, animation("Walk")));
        (s, a, b)
    }

    fn loops(pass: f32) -> impl Fn(&Card) -> Option<Clip> {
        move |_| {
            Some(Clip {
                pass,
                loops: true,
                fixed: false,
            })
        }
    }

    fn drag(s: &Sequence, grip: Grip, id: u32, grab: f32) -> Drag {
        Drag {
            grip,
            lead: id,
            ids: s.with_group(id),
            copy: false,
            stretch: false,
            from: s.clone(),
            grab,
        }
    }

    fn span(s: &Sequence, id: u32) -> (f32, f32) {
        let (_, c) = s.card(id).unwrap();
        (c.start, c.end())
    }

    fn near(a: f32, b: f32) -> bool {
        (a - b).abs() < 1e-3
    }

    #[test]
    fn a_moved_card_lands_on_a_frame_and_stops_at_its_neighbours() {
        let (s, a, b) = scene();
        let d = drag(&s, Grip::Body, a, 1.0);
        // Half a frame off lands on the frame.
        let (moved, _) = dragged(&d, 1.0 + 0.6 + 0.01, &[], 0.0, &|_| None);
        assert!(near(span(&moved, a).0, 0.6));
        // Into the next card: as far as it goes, not over it.
        let (moved, _) = dragged(&d, 4.0, &[], 0.0, &|_| None);
        assert_eq!(span(&moved, a), (2.0, 4.0));
        assert_eq!(span(&moved, b), (4.0, 7.0));
        // Never before the start.
        let (moved, _) = dragged(&d, -3.0, &[], 0.0, &|_| None);
        assert_eq!(span(&moved, a), (0.0, 2.0));
        // Far enough past the next card, it lands in the gap after it.
        let (moved, _) = dragged(&d, 1.0 + 7.5, &[], 0.0, &|_| None);
        assert!(near(span(&moved, a).0, 7.5));
        assert_eq!(moved.cards(HER)[0].id, b);
    }

    #[test]
    fn a_move_snaps_its_edges_to_what_is_near() {
        let (s, a, _) = scene();
        let d = drag(&s, Grip::Body, a, 1.0);
        // The end comes near 3.0 (the playhead): it goes there.
        let (moved, at) = dragged(&d, 1.0 + 0.93, &[3.0, 9.0], 0.1, &|_| None);
        assert_eq!(span(&moved, a), (1.0, 3.0));
        assert_eq!(at, Some(3.0));
        // Out of reach, it stays where it was let go.
        let (moved, at) = dragged(&d, 1.0 + 0.5, &[3.0], 0.1, &|_| None);
        assert!(near(span(&moved, a).0, 0.5));
        assert_eq!(at, None);
    }

    #[test]
    fn a_copy_leaves_the_card_and_lands_where_there_is_room() {
        let (s, a, _) = scene();
        let mut d = drag(&s, Grip::Body, a, 1.0);
        d.copy = true;
        // Let go where it would cover the card it is of: beside it.
        let (copied, _) = dragged(&d, 1.5, &[], 0.0, &|_| None);
        assert_eq!(copied.cards(HER).len(), 3);
        assert_eq!(span(&copied, a), (0.0, 2.0));
        let copy = copied.cards(HER)[1].clone();
        assert_eq!((copy.start, copy.end(), copy.clip.name.as_str()), (2.0, 4.0, "Kiss"));
    }

    #[test]
    fn the_end_trims_up_to_the_next_card() {
        let (s, a, b) = scene();
        let d = drag(&s, Grip::End, a, 2.0);
        let (trimmed, _) = dragged(&d, 3.0, &[], 0.0, &|_| None);
        assert_eq!(span(&trimmed, a), (0.0, 3.0));
        let (trimmed, _) = dragged(&d, 6.0, &[], 0.0, &|_| None);
        assert_eq!(span(&trimmed, a), (0.0, 4.0));
        // Never shorter than a frame.
        let (trimmed, _) = dragged(&d, -1.0, &[], 0.0, &|_| None);
        assert!(near(trimmed.card(a).unwrap().1.length, 1.0 / 30.0));
        // The last card trims on past the scene's end.
        let d = drag(&s, Grip::End, b, 7.0);
        let (trimmed, _) = dragged(&d, 12.0, &[], 0.0, &|_| None);
        assert_eq!(span(&trimmed, b), (4.0, 12.0));
    }

    #[test]
    fn the_start_trims_and_keeps_the_picture_under_the_rest() {
        let (s, _, b) = scene();
        let d = drag(&s, Grip::Start, b, 4.0);
        // One pass is 2 s: half a second in is a quarter pass.
        let (trimmed, _) = dragged(&d, 4.5, &[], 0.0, &loops(2.0));
        let card = trimmed.card(b).unwrap().1.clone();
        assert_eq!((card.start, card.end()), (4.5, 7.0));
        assert!(near(card.clip_in, 0.25));
        // Out past where it began: the clip-in goes back round.
        let (trimmed, _) = dragged(&d, 3.0, &[], 0.0, &loops(2.0));
        let card = trimmed.card(b).unwrap().1.clone();
        assert_eq!((card.start, card.end()), (3.0, 7.0));
        assert!(near(card.clip_in, 0.5));
        // Not past the card before it.
        let (trimmed, _) = dragged(&d, 1.0, &[], 0.0, &loops(2.0));
        assert_eq!(span(&trimmed, b), (2.0, 7.0));
    }

    #[test]
    fn an_edge_with_alt_stretches_the_speed_and_keeps_the_passes() {
        let (s, _, b) = scene();
        let mut d = drag(&s, Grip::End, b, 7.0);
        d.stretch = true;
        let (stretched, _) = dragged(&d, 10.0, &[], 0.0, &loops(1.0));
        let card = stretched.card(b).unwrap().1.clone();
        assert_eq!((card.start, card.length), (4.0, 6.0));
        assert!(near(card.speed, 0.5));
        assert!(near(card.repeats(1.0), 3.0));
        assert_eq!(card.clip_in, 0.0);
        let mut d = drag(&s, Grip::Start, b, 4.0);
        d.stretch = true;
        let (stretched, _) = dragged(&d, 5.5, &[], 0.0, &loops(1.0));
        let card = stretched.card(b).unwrap().1.clone();
        assert_eq!((card.start, card.length), (5.5, 1.5));
        assert!(near(card.speed, 2.0));
        assert!(near(card.repeats(1.0), 3.0));
    }

    #[test]
    fn a_split_plays_on_where_the_first_part_stops() {
        let (mut s, _, b) = scene();
        let made = split(&mut s, b, 5.0, &loops(2.0));
        assert_eq!(made.len(), 1);
        let first = s.card(b).unwrap().1.clone();
        let second = s.card(made[0]).unwrap().1.clone();
        assert_eq!((first.start, first.end()), (4.0, 5.0));
        assert_eq!((second.start, second.end()), (5.0, 7.0));
        assert!(near(second.clip_in, 0.5));
        // Not at an edge, nor outside the card.
        assert!(split(&mut s, b, 4.0, &loops(2.0)).is_empty());
        assert!(split(&mut s, b, 8.0, &loops(2.0)).is_empty());
    }

    #[test]
    fn a_pair_moves_trims_and_splits_as_one() {
        let (mut s, a, _) = scene();
        let his = s.put_card(HIM, "Him", Card::new(0, 0.0, 2.0, animation("Kiss m")));
        for id in [a, his] {
            let card = s
                .tracks
                .iter_mut()
                .flat_map(|t| &mut t.cards)
                .find(|c| c.id == id)
                .unwrap();
            card.group = Some(1);
        }
        let d = drag(&s, Grip::Body, a, 0.0);
        let (moved, _) = dragged(&d, 1.0, &[], 0.0, &|_| None);
        assert_eq!(span(&moved, a), (1.0, 3.0));
        assert_eq!(span(&moved, his), (1.0, 3.0));
        let d = drag(&moved, Grip::End, his, 3.0);
        let (mut trimmed, _) = dragged(&d, 3.5, &[], 0.0, &|_| None);
        assert_eq!(span(&trimmed, a), (1.0, 3.5));
        let made = split(&mut trimmed, a, 2.0, &loops(1.0));
        assert_eq!(made.len(), 2);
        let groups: Vec<_> = made.iter().map(|id| trimmed.card(*id).unwrap().1.group).collect();
        assert!(groups[0].is_some() && groups[0] == groups[1] && groups[0] != Some(1));
    }

    #[test]
    fn repeats_fit_and_complete_the_passes() {
        let (mut s, _, b) = scene();
        let clip = Some(Clip {
            pass: 1.2,
            loops: true,
            fixed: false,
        });
        let card = s.card(b).unwrap().1.clone();
        // 3 s of a 1.2 s pass is 2.5 passes: completed at 3.
        assert!(near(completed_length(&card, clip).unwrap(), 3.6));
        assert!(near(pass_length(&card, clip).unwrap(), 1.2));
        s.set_repeats(b, 2.0, 1.2);
        let card = s.card(b).unwrap().1.clone();
        assert!(near(card.length, 2.4));
        assert_eq!(completed_length(&card, clip), None);
        // A pose held has no passes.
        let fixed = Some(Clip {
            pass: 1.0,
            loops: false,
            fixed: true,
        });
        assert_eq!(completed_length(&card, fixed), None);
        assert_eq!(pass_length(&card, fixed), None);
    }

    #[test]
    fn copies_go_into_the_first_gap_that_holds_them() {
        let (mut s, a, b) = scene();
        // Kiss (2 s) fits between the cards; Walk (3 s) goes after Walk.
        let made = duplicate(&mut s, &[a, b]);
        assert_eq!(made.len(), 2);
        let spans: Vec<(f32, f32)> = s.cards(HER).iter().map(|c| (c.start, c.end())).collect();
        assert_eq!(spans, vec![(0.0, 2.0), (2.0, 4.0), (4.0, 7.0), (7.0, 10.0)]);
    }

    #[test]
    fn a_gap_closes_and_cards_are_added_into_gaps() {
        let (mut s, a, b) = scene();
        assert_eq!(gap_at(&s, HER, 3.0), Some((2.0, Some(4.0))));
        assert_eq!(gap_at(&s, HER, 1.0), None);
        assert_eq!(gap_at(&s, HER, 8.0), Some((7.0, None)));
        let added = add(&mut s, HER, "Her", 2.5, 5.0, animation("Wave")).unwrap();
        // As long as the gap leaves it.
        assert_eq!(span(&s, added), (2.5, 4.0));
        assert!(add(&mut s, HER, "Her", 1.0, 5.0, animation("Wave")).is_none());
        delete(&mut s, &[added]);
        assert!(close_gap(&mut s, HER, 3.0));
        assert_eq!(span(&s, a), (0.0, 2.0));
        assert_eq!(span(&s, b), (2.0, 5.0));
        assert!(!close_gap(&mut s, HER, 1.0));
    }

    #[test]
    fn no_edit_leaves_two_cards_over_each_other() {
        let (s, a, b) = scene();
        let clip = loops(1.0);
        let mut tries = Vec::new();
        for grip in [Grip::Body, Grip::Start, Grip::End] {
            for id in [a, b] {
                for to in [-5.0, 0.0, 1.7, 3.3, 4.1, 6.9, 9.0, 15.0] {
                    for (copy, stretch) in [(false, false), (true, false), (false, true)] {
                        let mut d = drag(&s, grip, id, s.card(id).unwrap().1.start);
                        d.copy = copy && grip == Grip::Body;
                        d.stretch = stretch;
                        tries.push(dragged(&d, to, &[2.0, 4.0], 0.2, &clip).0);
                    }
                }
            }
        }
        for t in &tries {
            let cards = t.cards(HER);
            for pair in cards.windows(2) {
                assert!(pair[0].end() <= pair[1].start + 1e-4, "{pair:?}");
            }
            assert!(cards.iter().all(|c| c.start >= 0.0 && c.length > 0.0));
        }
    }

    #[test]
    fn a_drag_is_one_step_of_the_history() {
        use crate::scene::{Document, Scene};
        let (s, a, _) = scene();
        let mut doc = Document::new(Scene::new());
        doc.edit_sequence(s.clone(), false);
        doc.end_gesture();
        let d = drag(&s, Grip::Body, a, 1.0);
        for to in [1.2, 1.5, 1.8, 2.0] {
            let (next, _) = dragged(&d, to, &[], 0.0, &|_| None);
            doc.edit_sequence(next, true);
        }
        doc.end_gesture();
        assert_eq!(span(&doc.scene().sequence, a), (1.0, 3.0));
        assert!(doc.undo());
        assert_eq!(doc.scene().sequence, s);
    }
}
