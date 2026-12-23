// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! An animation of the project dropped on a character: on a Timeline row,
//! on her row in the Outliner or on her in the viewport.
//!
//! A half of an H position is the whole position when dropped: the
//! character it lands on plays the half of her sex, and a character of
//! the other sex plays the other half over the same time, the two cards
//! one group, one step of the history. Which halves pair comes from the
//! game's data each file keeps ([`crate::animations::same_h_animation`]).
//! The partner is the character she is snapped to, else the one already
//! playing the other half there, else the only one of that sex; with
//! several, a small list asks which, and with none she plays her half
//! alone. Held Alt drops the dragged half alone. The other half, when the
//! project lacks it, is copied in from what is installed beside the
//! dragged one.

use crate::scene::{Animation, Content, ObjectId};
use crate::sequence::{Card, Sequence};
use crate::state::{Look, State};
use crate::timeline::card_edit;
use egui::{Align2, Pos2, Sense, Vec2};

/// Where the dropped-on character's half goes on her track.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Place {
    /// At a time of the Timeline: the card under it takes the animation,
    /// else a new card of `length` starts there.
    At { t: f32, length: f32, under: Option<u32> },
    /// At the playhead, as an animation applied from a list: the card
    /// under it, else her first, takes it, and one without cards gets one
    /// over the whole scene.
    Playhead(f32),
}

/// A drop waiting for its partner to be picked.
pub struct Pending {
    pub target: ObjectId,
    pub place: Place,
    pub mine: Animation,
    pub theirs: Animation,
    pub candidates: Vec<ObjectId>,
    /// Where it was let go, which the list opens at.
    pub at: Pos2,
    /// It was let go on the Timeline, whose card it selects.
    pub timeline: bool,
}

/// The card of `object` that plays over `card`'s time: the one under its
/// start, else the first that overlaps.
fn over(sequence: &Sequence, object: ObjectId, card: &Card) -> Option<Card> {
    let cards = sequence.cards(object).iter();
    let mut overlapping = cards.filter(|c| c.start < card.end() && c.end() > card.start);
    let first = overlapping.clone().find(|c| c.start <= card.start);
    first.or_else(|| overlapping.next()).cloned()
}

/// Puts the dropped-on character's half on her track, and with a partner
/// the other half on his over the same time: onto his card there, else
/// as a new card; the two cards become one group. Returns her card and
/// his, when he got one.
pub fn put(
    sequence: &mut Sequence,
    target: (ObjectId, &str),
    place: Place,
    mine: Animation,
    partner: Option<(ObjectId, &str, Animation)>,
) -> Option<(u32, Option<u32>)> {
    let id = match place {
        Place::At { under: Some(id), .. } => {
            card_edit::replace(sequence, id, mine.clip);
            id
        }
        Place::At { t, length, under: None } => card_edit::add(sequence, target.0, target.1, t, length, mine)?,
        Place::Playhead(t) => {
            sequence.set_animation(target.0, target.1, t, Some(mine));
            sequence.card_for(target.0, t)?.id
        }
    };
    let Some((him, name, theirs)) = partner else {
        return Some((id, None));
    };
    let card = sequence.card(id)?.1.clone();
    let his = match over(sequence, him, &card) {
        Some(c) => {
            card_edit::replace(sequence, c.id, theirs.clip);
            Some(c.id)
        }
        None => card_edit::add(sequence, him, name, card.start, card.length, theirs),
    };
    if let Some(his) = his {
        let pair = [id, his];
        if !card_edit::group(sequence, &pair, id) {
            card_edit::group(sequence, &pair, his);
        }
    }
    sequence.tidy();
    Some((id, his))
}

/// Whether a character of the scene is a woman, by her card.
fn female(st: &State, id: ObjectId) -> Option<bool> {
    match &st.doc.scene().get(id)?.content {
        Content::Character { card, .. } => Some(!st.library.characters.iter().any(|c| c.file == *card && c.male)),
        _ => None,
    }
}

/// Whether one character is snapped onto the other, either way.
fn snapped(st: &State, a: ObjectId, b: ObjectId) -> bool {
    let scene = st.doc.scene();
    let onto = |x: ObjectId, y: ObjectId| scene.get(x).is_some_and(|o| o.parent == Some(y) && o.bone.is_none());
    onto(a, b) || onto(b, a)
}

/// Makes sure every half of an H position in the project knows its
/// partner, working it out from what is installed for older files.
fn resolve(st: &mut State) {
    let unknown = st
        .animations
        .items
        .iter()
        .any(|i| i.meta.as_ref().is_some_and(|m| m.h && m.position.is_empty()));
    if !unknown {
        return;
    }
    let Some(halves) = crate::cues::halves(st) else { return };
    let game = st.content();
    let library = game.and_then(|g| st.live.as_mut().map(|l| l.h_library(&g)));
    st.animations.resolve(&halves, library.as_deref());
}

/// The other half of a dragged one copied in from what is installed,
/// beside it: its file, relative to the project.
fn copy_partner(st: &mut State, rel: &str) -> Option<String> {
    let meta = st.animations.find(rel)?.meta.clone()?;
    let pairing = meta.pairing()?;
    let halves = crate::cues::halves(st)?;
    let game = st.content()?;
    let library = match st.live.as_mut() {
        Some(live) => live.h_library(&game),
        None => std::sync::Arc::new(rk_chara::animations::Library::of_koikatsu(&game)),
    };
    let entry = library.entries.iter().find(|e| {
        e.h && e.state == meta.state
            && e.blended() == meta.blended()
            && e.position_controller().eq_ignore_ascii_case(&pairing.partner)
    })?;
    let pick = crate::animations::Pick {
        name: entry.name.clone(),
        group: library.group_name(entry.group),
        category: library.category_label(entry.group, entry.category),
        source: entry.source.label().to_owned(),
        h: Some(true),
        from: crate::animations::From::Installed {
            bundle: entry.bundle.clone(),
            controller: entry.controller.clone(),
            state: entry.state.clone(),
            over: [entry.override_bundle.clone(), entry.override_controller.clone()],
        },
        half: halves.pairing(&entry.position_controller()),
    };
    let folder = crate::content::parent(rel).to_owned();
    let done = crate::animations::import(&st.project, Some(&game), &[pick], &folder, false);
    for problem in &done.problems {
        st.log.error(format!("Not imported: {problem}"));
    }
    let file = done.files.into_iter().next()?;
    st.animations.refresh(&st.project);
    resolve(st);
    Some(file)
}

/// An animation of the project let go on a character. `alone` drops the
/// dragged half alone. Returns her card, unless a list now asks for the
/// partner.
pub fn dropped(
    st: &mut State,
    target: ObjectId,
    rel: &str,
    place: Place,
    at: Pos2,
    alone: bool,
    timeline: bool,
) -> Option<u32> {
    let item = st.animations.find(rel)?.clone();
    let dragged = item.reference();
    let h = item.meta.as_ref().is_some_and(|m| m.h);
    let her_sex = female(st, target);
    if alone || !h || her_sex.is_none() {
        return finish(st, target, place, dragged, None);
    }
    resolve(st);
    let Some(item) = st.animations.find(rel).cloned() else {
        return finish(st, target, place, dragged, None);
    };
    let Some(pairing) = item.meta.as_ref().and_then(|m| m.pairing()) else {
        return finish(st, target, place, dragged, None);
    };
    let other = match st.animations.partner(&item) {
        Some(other) => Some(other.reference()),
        None => copy_partner(st, rel).and_then(|f| st.animations.find(&f).map(|i| i.reference())),
    };
    let Some(other) = other else {
        return finish(st, target, place, dragged, None);
    };
    // Her half to her, whichever half was dragged.
    let (mine, theirs, partner_female) = if Some(pairing.female) == her_sex {
        (dragged, other, !pairing.female)
    } else {
        (other, dragged, pairing.female)
    };
    let scene = st.doc.scene();
    let candidates: Vec<ObjectId> = scene
        .objects()
        .iter()
        .map(|o| o.id)
        .filter(|&o| o != target && female(st, o) == Some(partner_female))
        .collect();
    let plays_theirs = |o: ObjectId| {
        let sequence = &st.doc.scene().sequence;
        let t = match place {
            Place::At { t, .. } | Place::Playhead(t) => t,
        };
        sequence.card_at(o, t).is_some_and(|c| {
            let a = st.animations.of(&c.clip).and_then(|i| i.meta.as_ref());
            let b = st.animations.of(&theirs.clip).and_then(|i| i.meta.as_ref());
            a.zip(b)
                .is_some_and(|(a, b)| a.state == b.state && a.position == b.position)
        })
    };
    let chosen = candidates
        .iter()
        .copied()
        .find(|&o| snapped(st, target, o))
        .or_else(|| candidates.iter().copied().find(|&o| plays_theirs(o)))
        .or_else(|| (candidates.len() == 1).then(|| candidates[0]));
    match (chosen, candidates.len()) {
        (Some(him), _) => finish(st, target, place, mine, Some((him, theirs))),
        (None, 0) => finish(st, target, place, mine, None),
        (None, _) => {
            st.pair_pick = Some(Pending {
                target,
                place,
                mine,
                theirs,
                candidates,
                at,
                timeline,
            });
            None
        }
    }
}

/// Carries a drop out as one step of the history: her card, his and the
/// group, and the pair snapped together when it was not.
pub fn finish(
    st: &mut State,
    target: ObjectId,
    place: Place,
    mine: Animation,
    partner: Option<(ObjectId, Animation)>,
) -> Option<u32> {
    let scene = st.doc.scene();
    let name_of = |id: ObjectId| scene.get(id).map(|o| o.name.clone()).unwrap_or_default();
    let her_name = name_of(target);
    let his_name = partner.as_ref().map(|(id, _)| name_of(*id)).unwrap_or_default();
    let mut sequence = scene.sequence.clone();
    let partner_ref = partner.map(|(id, a)| (id, his_name.as_str(), a));
    let him = partner_ref.as_ref().map(|(id, ..)| *id);
    let made = put(&mut sequence, (target, &her_name), place, mine, partner_ref);
    st.doc.end_gesture();
    st.doc.edit_sequence(sequence, true);
    if let (Some(him), Some((_, Some(_)))) = (him, made) {
        if !snapped(st, target, him) {
            st.snap(target, him);
        }
    }
    st.doc.end_gesture();
    made.map(|(id, _)| id)
}

/// The small list that asks which character plays the other half, while
/// a drop waits for it. It eases in; a click elsewhere or Escape drops
/// nothing.
pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    let id = egui::Id::new("pair drop pick");
    let shown = crate::widgets::eased_on(ctx, id, st.pair_pick.is_some(), 0.15);
    let Some(pending) = st.pair_pick.as_ref() else { return };
    let rows: Vec<(ObjectId, String, egui::Color32)> = pending
        .candidates
        .iter()
        .filter_map(|&o| {
            let object = st.doc.scene().get(o)?;
            Some((o, object.name.clone(), st.library.color_of(&object.content)))
        })
        .collect();
    let mut picked = None;
    let mut away = ctx.input(|i| i.key_pressed(egui::Key::Escape));
    let area = egui::Area::new(id)
        .order(egui::Order::Foreground)
        .fixed_pos(pending.at + Vec2::new(4.0, 4.0))
        .show(ctx, |ui| {
            ui.set_opacity(shown);
            egui::Frame::popup(ui.style()).show(ui, |ui| {
                ui.set_width(180.0);
                ui.spacing_mut().item_spacing.y = 0.0;
                for (o, name, color) in &rows {
                    let (row, hit) = ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row), Sense::click());
                    let lit = crate::widgets::eased_on(ui.ctx(), id.with(o), hit.hovered(), 0.12);
                    if lit > 0.0 {
                        ui.painter().rect_filled(
                            row,
                            k.radius(),
                            crate::theme::Theme::glass(k.t.hover, (255.0 * lit) as u8),
                        );
                    }
                    let g = crate::kinds::Kind::Character.glyph();
                    crate::widgets::glyph(
                        ui.painter(),
                        k,
                        Pos2::new(row.left() + 15.0, row.center().y),
                        g,
                        14.0,
                        *color,
                    );
                    ui.painter().text(
                        Pos2::new(row.left() + 30.0, row.center().y),
                        Align2::LEFT_CENTER,
                        name,
                        k.font(),
                        k.t.text,
                    );
                    if hit.clicked() {
                        picked = Some(*o);
                    }
                }
            });
        });
    if area.response.clicked_elsewhere() {
        away = true;
    }
    if let Some(him) = picked {
        let Some(p) = st.pair_pick.take() else { return };
        let made = finish(st, p.target, p.place, p.mine, Some((him, p.theirs)));
        if let (true, Some(card)) = (p.timeline, made) {
            crate::timeline::cards::prune(st);
            crate::timeline::cards::select(st, card, false);
        }
    } else if away {
        st.pair_pick = None;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::ClipRef;

    fn clip(name: &str) -> Animation {
        ClipRef {
            name: name.to_owned(),
            file: Some(format!("Animations/{name}.rkanim")),
            bundle: String::new(),
            controller: String::new(),
            state: String::new(),
            override_bundle: String::new(),
            override_controller: String::new(),
            force_loop: false,
            options: None,
        }
        .into()
    }

    #[test]
    fn a_dropped_position_puts_both_halves_in_one_group() {
        let (her, him, other) = (ObjectId(1), ObjectId(2), ObjectId(3));
        let mut sequence = Sequence {
            length: 10.0,
            fps: 30.0,
            ..Default::default()
        };
        // He already plays something there; that card takes his half.
        card_edit::add(&mut sequence, him, "Him", 1.0, 6.0, clip("Wave")).unwrap();
        card_edit::add(&mut sequence, other, "Other", 0.0, 2.0, clip("Wave")).unwrap();
        let place = Place::At {
            t: 2.0,
            length: 3.0,
            under: None,
        };
        let (hers, his) = put(
            &mut sequence,
            (her, "Her"),
            place,
            clip("Insertion F"),
            Some((him, "Him", clip("Insertion M"))),
        )
        .unwrap();
        let his = his.expect("his card");
        let (_, a) = sequence.card(hers).unwrap();
        let (owner, b) = sequence.card(his).unwrap();
        assert_eq!(owner, him);
        assert_eq!(a.clip.name, "Insertion F");
        assert_eq!(b.clip.name, "Insertion M");
        assert!(a.group.is_some() && a.group == b.group, "one group");
        assert_eq!((b.start, b.length), (a.start, a.length), "over the same time");
        assert_eq!((a.start, a.length), (2.0, 3.0));
        // The one who is no partner keeps his own.
        assert_eq!(sequence.cards(other)[0].clip.name, "Wave");

        // Without a partner she plays her half alone, at the playhead.
        let mut alone = Sequence {
            length: 10.0,
            fps: 30.0,
            ..Default::default()
        };
        let (hers, his) = put(
            &mut alone,
            (her, "Her"),
            Place::Playhead(4.0),
            clip("Insertion F"),
            None,
        )
        .unwrap();
        assert_eq!(his, None);
        let (_, card) = alone.card(hers).unwrap();
        assert_eq!((card.start, card.length, card.group), (0.0, 10.0, None));

        // A partner with nothing there gets a card of his own.
        let (hers, his) = put(
            &mut alone,
            (her, "Her"),
            Place::Playhead(4.0),
            clip("Kiss F"),
            Some((other, "Other", clip("Kiss M"))),
        )
        .unwrap();
        let (_, b) = alone.card(his.unwrap()).unwrap();
        let (_, a) = alone.card(hers).unwrap();
        assert_eq!((b.clip.name.as_str(), b.start, b.length), ("Kiss M", 0.0, 10.0));
        assert!(a.group.is_some() && a.group == b.group);
    }
}
