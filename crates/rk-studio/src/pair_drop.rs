// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! An animation of the project dropped on a character: on a Timeline row,
//! on her row in the Outliner or on her in the viewport.
//!
//! A part of an H position is the whole position when dropped: the
//! character it lands on plays a part made for their sex, and other
//! characters of the scene play the other parts over the same time,
//! however many there are, the cards one group, one step of the history.
//! Which parts belong together comes from the game's data each file keeps
//! ([`crate::animations::same_h_animation`]). A part goes to a character
//! of its sex who is snapped together with those in it, else to one
//! already playing it there, else to who is left when there are no more
//! than the parts need; with more, a small list asks, and a part nobody
//! can play stays empty. Held Alt drops the dragged part alone. The other
//! parts, when the project lacks them, are copied in from what is
//! installed beside the dragged one.

use crate::scene::{Animation, Content, ObjectId};
use crate::sequence::{Card, Sequence};
use crate::state::{Look, State};
use crate::timeline::card_edit;
use egui::{Align2, Pos2, Sense, Vec2};
use rk_chara::dan_look::{Pairing, Part};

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

/// A part of a dropped position that has no character yet.
#[derive(Debug, Clone, PartialEq)]
pub struct Role {
    pub animation: Animation,
    pub female: bool,
}

/// A drop that casts the parts of a position: who has one already and
/// what is left.
pub struct Casting {
    pub target: ObjectId,
    pub place: Place,
    pub mine: Animation,
    pub given: Vec<(ObjectId, Animation)>,
    pub rest: Vec<Role>,
    /// Where it was let go, which the list opens at.
    pub at: Pos2,
    /// It was let go on the Timeline, whose card it selects.
    pub timeline: bool,
}

/// A drop waiting for the character who plays the first part left.
pub struct Pending {
    pub casting: Casting,
    pub candidates: Vec<ObjectId>,
}

/// The card of `object` that plays over `card`'s time: the one under its
/// start, else the first that overlaps.
fn over(sequence: &Sequence, object: ObjectId, card: &Card) -> Option<Card> {
    let cards = sequence.cards(object).iter();
    let mut overlapping = cards.filter(|c| c.start < card.end() && c.end() > card.start);
    let first = overlapping.clone().find(|c| c.start <= card.start);
    first.or_else(|| overlapping.next()).cloned()
}

/// Puts the dropped-on character's part on their track, and the other
/// parts on the others' over the same time: onto the card there, else as
/// a new card; the cards become one group. Returns the target's card and
/// the others'.
pub fn put(
    sequence: &mut Sequence,
    target: (ObjectId, &str),
    place: Place,
    mine: Animation,
    others: Vec<(ObjectId, &str, Animation)>,
) -> Option<(u32, Vec<u32>)> {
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
    let card = sequence.card(id)?.1.clone();
    let mut theirs = Vec::new();
    for (who, name, animation) in others {
        let made = match over(sequence, who, &card) {
            Some(c) => {
                card_edit::replace(sequence, c.id, animation.clip);
                Some(c.id)
            }
            None => card_edit::add(sequence, who, name, card.start, card.length, animation),
        };
        theirs.extend(made);
    }
    if !theirs.is_empty() {
        let mut all = vec![id];
        all.extend(&theirs);
        // The first whose time has room on every row leads.
        all.iter().any(|&lead| card_edit::group(sequence, &all, lead));
    }
    sequence.tidy();
    Some((id, theirs))
}

/// Whether a character of the scene is a woman, by her card.
fn female(st: &State, id: ObjectId) -> Option<bool> {
    match &st.doc.scene().get(id)?.content {
        Content::Character { card, .. } => Some(!st.library.characters.iter().any(|c| c.file == *card && c.male)),
        _ => None,
    }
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

/// Whether a file came out of AiComi, whose lists are read apart.
fn of_aicomi(meta: &rk_chara::animation_file::Meta) -> bool {
    meta.bundle.starts_with(rk_chara::aicomi::animations::PREFIX)
}

/// Another part of the position of a dragged one copied in from what is
/// installed, beside it: its file, relative to the project.
fn copy_part(st: &mut State, rel: &str, part: &Part) -> Option<String> {
    let meta = st.animations.find(rel)?.meta.clone()?;
    let mine = meta.pairing()?;
    let game = st.content()?;
    let library = match st.live.as_mut() {
        Some(live) if of_aicomi(&meta) => live.whole_library(&game),
        Some(live) => live.h_library(&game),
        None if of_aicomi(&meta) => std::sync::Arc::new(rk_chara::animations::Library::read(&game)),
        None => std::sync::Arc::new(rk_chara::animations::Library::of_koikatsu(&game)),
    };
    let entry = library.entries.iter().find(|e| {
        e.h && e.state == meta.state
            && e.blended() == meta.blended()
            && e.position_controller().eq_ignore_ascii_case(&part.controller)
    })?;
    // The others of this part: the dragged one and its others.
    let mut others = vec![Part {
        controller: mine.position.clone(),
        female: mine.female,
    }];
    others.extend(mine.others.iter().filter(|p| *p != part).cloned());
    others.sort_by_key(|p| !p.female);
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
        half: Some(Pairing {
            position: part.controller.clone(),
            female: part.female,
            others,
        }),
    };
    let folder = crate::content::parent(rel).to_owned();
    let ties = st.animations.ties(&st.project);
    let done = crate::animations::import(&st.project, Some(&game), &[pick], &folder, false, &ties);
    for problem in &done.problems {
        st.log.error(format!("Not imported: {problem}"));
    }
    let file = done.files.into_iter().next()?;
    st.animations.refresh(&st.project);
    resolve(st);
    Some(file)
}

/// An animation of the project let go on a character. `alone` drops the
/// dragged part alone. Returns the target's card, unless a list now asks
/// who plays another part.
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
        return finish(st, target, place, dragged, Vec::new());
    }
    resolve(st);
    let Some(item) = st.animations.find(rel).cloned() else {
        return finish(st, target, place, dragged, Vec::new());
    };
    let Some(pairing) = item.meta.as_ref().and_then(|m| m.pairing()) else {
        return finish(st, target, place, dragged, Vec::new());
    };
    let mut roles = vec![Role {
        animation: dragged.clone(),
        female: pairing.female,
    }];
    for part in &pairing.others {
        let animation = match st.animations.part(&item, part) {
            Some(other) => Some(other.reference()),
            None => copy_part(st, rel, part).and_then(|f| st.animations.find(&f).map(|i| i.reference())),
        };
        roles.extend(animation.map(|animation| Role {
            animation,
            female: part.female,
        }));
    }
    // A part of the target's sex to them, the dragged one first.
    let mine = roles.iter().position(|r| Some(r.female) == her_sex);
    let mine = roles.remove(mine.unwrap_or(0));
    // Those of the other sex first: the target is snapped onto one.
    roles.sort_by_key(|r| Some(r.female) == her_sex);
    cast(
        st,
        Casting {
            target,
            place,
            mine: mine.animation,
            given: Vec::new(),
            rest: roles,
            at,
            timeline,
        },
    )
}

/// Gives the parts left to characters of the scene, and carries the drop
/// out once each has one or nobody can take it. Returns the target's
/// card, unless a list now asks.
pub fn cast(st: &mut State, mut casting: Casting) -> Option<u32> {
    while let Some(role) = casting.rest.first() {
        let scene = st.doc.scene();
        let taken = |o: ObjectId| o == casting.target || casting.given.iter().any(|(g, _)| *g == o);
        let candidates: Vec<ObjectId> = scene
            .objects()
            .iter()
            .map(|o| o.id)
            .filter(|&o| !taken(o) && female(st, o) == Some(role.female))
            .collect();
        let bound = |o: ObjectId| {
            let mut those = casting.given.iter().map(|(g, _)| *g);
            scene.bound(o, casting.target) || those.any(|g| scene.bound(o, g))
        };
        let plays = |o: ObjectId| {
            let t = match casting.place {
                Place::At { t, .. } | Place::Playhead(t) => t,
            };
            scene.sequence.card_at(o, t).is_some_and(|c| {
                let a = st.animations.of(&c.clip).and_then(|i| i.meta.as_ref());
                let b = st.animations.of(&role.animation.clip).and_then(|i| i.meta.as_ref());
                a.zip(b)
                    .is_some_and(|(a, b)| a.state == b.state && a.position == b.position)
            })
        };
        // Enough parts for everyone who is left: nothing to ask.
        let parts = casting.rest.iter().filter(|r| r.female == role.female).count();
        let find = |test: &dyn Fn(ObjectId) -> bool| candidates.iter().copied().find(|&o| test(o));
        let chosen = find(&|o| bound(o) && plays(o))
            .or_else(|| find(&bound))
            .or_else(|| find(&plays))
            .or_else(|| find(&|_| candidates.len() <= parts));
        match chosen {
            Some(who) => {
                let role = casting.rest.remove(0);
                casting.given.push((who, role.animation));
            }
            None if candidates.is_empty() => {
                casting.rest.remove(0);
            }
            None => {
                st.pair_pick = Some(Pending { casting, candidates });
                return None;
            }
        }
    }
    finish(st, casting.target, casting.place, casting.mine, casting.given)
}

/// The character picked from the list takes the part it asked for.
pub fn picked(st: &mut State, pending: Pending, who: ObjectId) -> Option<u32> {
    let mut casting = pending.casting;
    let role = casting.rest.remove(0);
    casting.given.push((who, role.animation));
    cast(st, casting)
}

/// Carries a drop out as one step of the history: the cards, their group,
/// and everyone in it snapped together who was not.
pub fn finish(
    st: &mut State,
    target: ObjectId,
    place: Place,
    mine: Animation,
    others: Vec<(ObjectId, Animation)>,
) -> Option<u32> {
    let scene = st.doc.scene();
    let name_of = |id: ObjectId| scene.get(id).map(|o| o.name.clone()).unwrap_or_default();
    let name = name_of(target);
    let named: Vec<(ObjectId, String, Animation)> = others.into_iter().map(|(o, a)| (o, name_of(o), a)).collect();
    let everyone: Vec<ObjectId> = named.iter().map(|(o, ..)| *o).collect();
    let named = named.iter().map(|(o, n, a)| (*o, n.as_str(), a.clone())).collect();
    let mut sequence = scene.sequence.clone();
    let made = put(&mut sequence, (target, &name), place, mine, named);
    st.doc.end_gesture();
    st.doc.edit_sequence(sequence, true);
    if made.is_some() {
        // The target onto the first of them, then the rest onto the one
        // all of them hang from.
        for (i, &who) in everyone.iter().enumerate() {
            if st.doc.scene().bound(target, who) {
                continue;
            }
            match i {
                0 => st.snap_along(target, who),
                _ => st.snap_along(who, st.doc.scene().bond(target)),
            }
        }
    }
    st.doc.end_gesture();
    made.map(|(id, _)| id)
}

/// The small list that asks which character plays a part, while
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
    let mut clicked = None;
    let mut away = ctx.input(|i| i.key_pressed(egui::Key::Escape));
    let area = egui::Area::new(id)
        .order(egui::Order::Foreground)
        .fixed_pos(pending.casting.at + Vec2::new(4.0, 4.0))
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
                        clicked = Some(*o);
                    }
                }
            });
        });
    if area.response.clicked_elsewhere() {
        away = true;
    }
    if let Some(him) = clicked {
        let Some(p) = st.pair_pick.take() else { return };
        let timeline = p.casting.timeline;
        let made = picked(st, p, him);
        if let (true, Some(card)) = (timeline, made) {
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
            vec![(him, "Him", clip("Insertion M"))],
        )
        .unwrap();
        let his = his[0];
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
            Vec::new(),
        )
        .unwrap();
        assert!(his.is_empty());
        let (_, card) = alone.card(hers).unwrap();
        assert_eq!((card.start, card.length, card.group), (0.0, 10.0, None));

        // A partner with nothing there gets a card of his own.
        let (hers, his) = put(
            &mut alone,
            (her, "Her"),
            Place::Playhead(4.0),
            clip("Kiss F"),
            vec![(other, "Other", clip("Kiss M"))],
        )
        .unwrap();
        let (_, b) = alone.card(his[0]).unwrap();
        let (_, a) = alone.card(hers).unwrap();
        assert_eq!((b.clip.name.as_str(), b.start, b.length), ("Kiss M", 0.0, 10.0));
        assert!(a.group.is_some() && a.group == b.group);
    }
}
