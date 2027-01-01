// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Keys of poses by hand in the studio: what a bone shows and where its
//! edits go. A bone with keys shows its keys at the playhead, and an edit
//! of it sets its key there, as an animation editor's auto key does; a
//! bone without keys shows and takes its edit in the pose layer. So what
//! shows is what plays.
//!
//! While a card is open in depth in the Timeline (`timeline::depth`), the
//! keys of its character are the card's own, on the card's clock: they
//! are set, moved and deleted in its layer, and come round with every
//! pass. The scene's own keys stay as they are, over them.

use crate::scene::{Content, ObjectId};
use crate::sequence::Track;
use crate::state::State;
use rk_chara::keys;
use rk_chara::pose::BoneEdit;

/// The time the Timeline's keys are set at: the scene's clock on the
/// sequence's frames, or the open card's clock on them.
pub fn now(st: &State) -> f32 {
    match crate::timeline::depth::lens(st) {
        Some(lens) => lens.frame().round() / st.doc.scene().sequence.fps.max(1.0),
        None => st.doc.scene().sequence.snap(st.clock),
    }
}

/// The card whose layer takes a character's keys: the one open in depth,
/// when it is hers.
pub fn within(st: &State, id: ObjectId) -> Option<u32> {
    st.anim.open.as_ref().filter(|o| o.object == id).map(|o| o.card)
}

/// The time a character's keys are set at: the open card's clock for its
/// character, the scene's for the others.
fn at(st: &State, id: ObjectId) -> f32 {
    match within(st, id) {
        Some(_) => now(st),
        None => st.doc.scene().sequence.snap(st.clock),
    }
}

fn track(st: &State, id: ObjectId) -> Option<&Track> {
    st.doc.scene().sequence.track(id)
}

/// The keys a character's edits go to: the open card's, else the
/// track's.
fn keys_of(st: &State, id: ObjectId) -> Option<&keys::Keys> {
    track(st, id)?.keys_in(within(st, id))
}

/// The keys of the card that shows for a character, with the seconds of
/// its clock, where it has any.
fn card_keys(st: &State, id: ObjectId) -> Option<(&keys::Keys, f32)> {
    let shown = st.doc.scene().sequence.shown_at(id, st.clock)?;
    let layer = shown.card.layer.as_ref().filter(|l| !l.keys.is_empty())?;
    if let Some(lens) = crate::timeline::depth::lens(st).filter(|l| l.card.id == shown.card.id) {
        return Some((&layer.keys, lens.seconds));
    }
    let pass = crate::timeline::depth::pass_of(st, id, shown.card)?;
    Some((&layer.keys, shown.card.clock(pass, shown.seconds).1))
}

/// Whether a bone of a character has keys where her edits go: in the
/// open card, else on her track or in the card that shows.
pub fn keyed(st: &State, id: ObjectId, bone: &str) -> bool {
    if within(st, id).is_some() {
        return keys_of(st, id).is_some_and(|k| k.contains_key(bone));
    }
    track(st, id).is_some_and(|t| t.keys.contains_key(bone))
        || card_keys(st, id).is_some_and(|(k, _)| k.contains_key(bone))
}

/// The edit a bone shows: its keys' at the playhead, or the pose layer's.
/// An IK target (`ik/LeftHand`) shows its place and turn as an edit.
pub fn shown(st: &State, id: ObjectId, bone: &str) -> BoneEdit {
    // An object's value shows as its keys drive it.
    if let Some(prop) = crate::scene_keys::Prop::of_key(bone) {
        return st.doc.shown(id).map(|o| prop.get(&o)).unwrap_or_default();
    }
    if let Some(edit) = track(st, id)
        .and_then(|t| t.keys.get(bone))
        .and_then(|list| keys::sample_named(bone, list, st.clock))
    {
        return edit;
    }
    // The keys of the card that shows, on its own clock.
    if let Some(edit) = card_keys(st, id)
        .and_then(|(k, clock)| Some((k.get(bone)?, clock)))
        .and_then(|(list, clock)| keys::sample_named(bone, list, clock))
    {
        return edit;
    }
    if let Some(channel) = rk_chara::channels::Channel::of_key(bone) {
        let start = st
            .live
            .as_ref()
            .and_then(|l| l.face_rig(id))
            .map(|r| r.start)
            .unwrap_or_default();
        let layer = match st.doc.scene().get(id).map(|o| &o.content) {
            Some(Content::Character {
                pose_layer: Some(l), ..
            }) => (**l).clone(),
            _ => Default::default(),
        };
        return rk_chara::channels::as_edit(channel.get(&layer, &start));
    }
    match st.doc.scene().get(id).map(|o| &o.content) {
        Some(Content::Character {
            pose_layer: Some(l), ..
        }) => match rk_chara::pose::ik_key_target(bone) {
            Some(target) => l.ik.get(target).map(|t| t.as_edit()).unwrap_or_default(),
            None => l.fk.get(bone).copied().unwrap_or_default(),
        },
        _ => BoneEdit::default(),
    }
}

/// Gives a bone an edit: its key at the playhead when it has keys, else
/// the pose layer's. With `held` it joins the step of a drag.
pub fn write(st: &mut State, id: ObjectId, bone: &str, edit: BoneEdit, held: bool) {
    if keyed(st, id, bone) || st.anim.auto_key {
        let (at, card) = (at(st, id), within(st, id));
        let mut sequence = st.doc.scene().sequence.clone();
        let near = sequence.near();
        let name = st.doc.scene().get(id).map(|o| o.name.clone()).unwrap_or_default();
        if let Some(all) = sequence.track_mut(id, &name).keys_in_mut(card) {
            keys::set(all, bone, at, edit, near);
        }
        st.doc.edit_sequence(sequence, held);
        return;
    }
    let Some(mut object) = st.doc.scene().get(id).cloned() else {
        return;
    };
    let Content::Character { pose_layer, .. } = &mut object.content else {
        return;
    };
    let layer = pose_layer.get_or_insert_with(Default::default);
    if let Some(target) = rk_chara::pose::ik_key_target(bone) {
        if let Some(t) = layer.ik.get_mut(target) {
            *t = rk_chara::pose::IkTarget::of_edit(edit);
        }
    } else if edit.is_identity() {
        layer.fk.remove(bone);
    } else {
        layer.fk.insert(bone.to_owned(), edit);
    }
    if layer.is_empty() {
        *pose_layer = None;
    }
    st.doc.edit(object, held);
}

/// Gives many bones and IK targets their edits as one step of the
/// history, as `write` gives one: keyed ones at the playhead, the others
/// in the pose layer. `change` edits the character first, for what goes
/// with them (an animation taken off, FK switched on).
pub fn write_many(
    st: &mut State,
    id: ObjectId,
    edits: Vec<(String, BoneEdit)>,
    change: impl FnOnce(&mut Content, &mut crate::sequence::Sequence),
) {
    let Some(mut object) = st.doc.scene().get(id).cloned() else {
        return;
    };
    let mut sequence = st.doc.scene().sequence.clone();
    change(&mut object.content, &mut sequence);
    let Content::Character { pose_layer, .. } = &mut object.content else {
        return;
    };
    let (at, card) = (at(st, id), within(st, id));
    let near = sequence.near();
    let layer = pose_layer.get_or_insert_with(Default::default);
    for (bone, edit) in edits {
        if keyed(st, id, &bone) || st.anim.auto_key {
            if let Some(all) = sequence.track_mut(id, &object.name).keys_in_mut(card) {
                keys::set(all, &bone, at, edit, near);
            }
        } else if let Some(target) = rk_chara::pose::ik_key_target(&bone) {
            if let Some(t) = layer.ik.get_mut(target) {
                *t = rk_chara::pose::IkTarget::of_edit(edit);
            }
        } else if edit.is_identity() {
            layer.fk.remove(&bone);
        } else {
            layer.fk.insert(bone, edit);
        }
    }
    if layer.is_empty() {
        *pose_layer = None;
    }
    // The character's change and the keys' make one step.
    st.doc.edit(object, true);
    st.doc.edit_sequence(sequence, true);
    st.doc.end_gesture();
}

/// The bones a character has keys for, not her IK targets.
pub fn keyed_bones(st: &State, id: ObjectId) -> Vec<String> {
    keys_of(st, id)
        .map(|k| {
            k.keys()
                .filter(|b| rk_chara::pose::ik_key_target(b).is_none() && !crate::scene_keys::is_scene_key(b))
                .cloned()
                .collect()
        })
        .unwrap_or_default()
}

/// Keys `bones` at the playhead, each with the edit it shows, as one step.
pub fn set_keys(st: &mut State, id: ObjectId, bones: &[String]) {
    let (at, card) = (at(st, id), within(st, id));
    let edits: Vec<(String, BoneEdit)> = bones.iter().map(|b| (b.clone(), shown(st, id, b))).collect();
    let mut sequence = st.doc.scene().sequence.clone();
    let near = sequence.near();
    let scene_at = sequence.snap(st.clock);
    let name = st.doc.scene().get(id).map(|o| o.name.clone()).unwrap_or_default();
    // An object's values are on the scene's clock, never in a card.
    let (objects, bones): (Vec<_>, Vec<_>) = edits.into_iter().partition(|(b, _)| crate::scene_keys::is_scene_key(b));
    let track = sequence.track_mut(id, &name);
    for (bone, edit) in objects {
        keys::set(&mut track.keys, &bone, scene_at, edit, near);
    }
    if let Some(all) = track.keys_in_mut(card) {
        for (bone, edit) in bones {
            keys::set(all, &bone, at, edit, near);
        }
    }
    st.doc.edit_sequence(sequence, false);
}

/// Sets an object value's key at the playhead with the value it shows,
/// or takes it away when it has one there, as one step.
pub fn toggle_prop(st: &mut State, id: ObjectId, prop: crate::scene_keys::Prop) {
    let at = st.doc.scene().sequence.snap(st.clock);
    let has = track(st, id)
        .and_then(|t| t.keys.get(prop.key()))
        .is_some_and(|l| l.iter().any(|k| (k.time - at).abs() <= st.doc.scene().sequence.near()));
    if has {
        delete_key_at(st, id, prop.key(), at);
    } else {
        set_keys(st, id, &[prop.key().to_owned()]);
    }
}

/// Takes away the keys of `bones` at the playhead, as one step. Returns
/// whether there were any.
pub fn delete_keys(st: &mut State, id: ObjectId, bones: &[String]) -> bool {
    let (at, card) = (at(st, id), within(st, id));
    let mut sequence = st.doc.scene().sequence.clone();
    let near = sequence.near();
    let Some(track) = sequence.tracks.iter_mut().find(|t| t.object == id) else {
        return false;
    };
    let Some(all) = track.keys_in_mut(card) else {
        return false;
    };
    let mut any = false;
    for bone in bones {
        any |= keys::remove(all, bone, at, near);
    }
    if any {
        sequence.tidy();
        st.doc.edit_sequence(sequence, false);
    }
    any
}

/// Changes a character's keys as one step of the history; `change`
/// returns whether it changed anything.
fn change_keys(st: &mut State, id: ObjectId, change: impl FnOnce(&mut keys::Keys, f32) -> bool) -> bool {
    let card = within(st, id);
    change_keys_in(st, id, card, change)
}

/// Changes the keys of a character's track, or of the card `card`, as one
/// step of the history.
fn change_keys_in(
    st: &mut State,
    id: ObjectId,
    card: Option<u32>,
    change: impl FnOnce(&mut keys::Keys, f32) -> bool,
) -> bool {
    let mut sequence = st.doc.scene().sequence.clone();
    let near = sequence.near();
    let Some(track) = sequence.tracks.iter_mut().find(|t| t.object == id) else {
        return false;
    };
    let Some(all) = track.keys_in_mut(card) else {
        return false;
    };
    if !change(all, near) {
        return false;
    }
    sequence.tidy();
    st.doc.edit_sequence(sequence, false)
}

/// Takes away a bone's key at `time`.
pub fn delete_key_at(st: &mut State, id: ObjectId, bone: &str, time: f32) {
    let card = within(st, id).filter(|_| !crate::scene_keys::is_scene_key(bone));
    change_keys_in(st, id, card, |all, near| keys::remove(all, bone, time, near));
}

/// Takes away every key of a bone.
pub fn delete_bone_keys(st: &mut State, id: ObjectId, bone: &str) {
    let card = within(st, id).filter(|_| !crate::scene_keys::is_scene_key(bone));
    change_keys_in(st, id, card, |all, _| all.remove(bone).is_some());
}

/// Takes away every key of a character.
pub fn clear_keys(st: &mut State, id: ObjectId) {
    change_keys(st, id, |all, _| {
        let had = !all.is_empty();
        all.clear();
        had
    });
}

/// Sets a value's key (`rk_chara::channels`) at the playhead. With `held`
/// it joins the step of a drag.
pub fn write_value(st: &mut State, id: ObjectId, name: &str, value: f32, held: bool) {
    let (at, card) = (at(st, id), within(st, id));
    let mut sequence = st.doc.scene().sequence.clone();
    let near = sequence.near();
    let object = st.doc.scene().get(id).map(|o| o.name.clone()).unwrap_or_default();
    let edit = rk_chara::channels::as_edit(value);
    if let Some(all) = sequence.track_mut(id, &object).keys_in_mut(card) {
        keys::set(all, name, at, edit, near);
    }
    st.doc.edit_sequence(sequence, held);
}

/// The bones a palette's key buttons act on: the chosen IK target or
/// bone, or every bone the character's pose has an edit or a key for and,
/// while IK is on, every target.
pub fn bones_to_key(st: &State, id: ObjectId) -> Vec<String> {
    if let Some(target) = st.pose_ik {
        return vec![rk_chara::pose::ik_key(target)];
    }
    if let Some(bone) = st.pose_bone.clone() {
        return vec![bone];
    }
    posed(st, id)
}

/// Every bone a character's pose has an edit or a key for and, while IK
/// is on, every target.
pub fn posed(st: &State, id: ObjectId) -> Vec<String> {
    let mut bones: Vec<String> = match st.doc.scene().get(id).map(|o| &o.content) {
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
    };
    if let Some(k) = keys_of(st, id) {
        bones.extend(k.keys().filter(|b| !crate::scene_keys::is_scene_key(b)).cloned());
    }
    bones.sort();
    bones.dedup();
    bones
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::project::Project;
    use crate::scene::Scene;
    use glam::Quat;

    fn turned(degrees: f32) -> BoneEdit {
        BoneEdit {
            rot: Quat::from_rotation_y(degrees.to_radians()),
            ..BoneEdit::default()
        }
    }

    #[test]
    fn the_first_key_of_a_light_has_what_shows_at_the_time() {
        use crate::scene_keys::Prop;
        let mut st = State::new(Project::none(), Scene::new());
        let light = st.doc.scene().key_light().unwrap().id;
        let dusk = toml::from_str(&format!("[lights.{}]\nintensity = 0.25", light.0)).unwrap();
        st.doc.daytimes_mut().insert("Dusk".to_owned(), dusk);
        st.doc.times.chosen = Some("Dusk".to_owned());
        let before = st.doc.shown(light).unwrap();
        toggle_prop(&mut st, light, Prop::Intensity);
        st.doc.drive(0.0);
        assert_eq!(st.doc.shown(light).unwrap(), before);
        assert_eq!(
            Prop::Intensity.get(&before),
            Prop::Intensity.get(st.doc.scene().get(light).unwrap())
        );
    }

    #[test]
    fn an_edit_of_a_keyed_bone_sets_its_key_and_others_go_in_the_pose() {
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        // Unkeyed: the pose layer takes it.
        write(&mut st, her, "cf_j_neck", turned(10.0), false);
        assert_eq!(shown(&st, her, "cf_j_neck"), turned(10.0));
        assert!(!keyed(&st, her, "cf_j_neck"));
        // Keyed at 1 s, then edited at 2 s: a second key, the pose layer
        // left as it was.
        st.clock = 1.0;
        set_keys(&mut st, her, &["cf_j_neck".to_owned()]);
        st.clock = 2.0;
        write(&mut st, her, "cf_j_neck", turned(40.0), false);
        let keys = &st.doc.scene().sequence.track(her).unwrap().keys["cf_j_neck"];
        assert_eq!(keys.iter().map(|k| k.time).collect::<Vec<_>>(), [1.0, 2.0]);
        assert!((shown(&st, her, "cf_j_neck").rot.dot(turned(40.0).rot).abs() - 1.0).abs() < 1e-6);
        let layer = match &st.doc.scene().get(her).unwrap().content {
            Content::Character { pose_layer, .. } => pose_layer.clone().unwrap(),
            _ => unreachable!(),
        };
        assert_eq!(layer.fk["cf_j_neck"], turned(10.0));
        // A key undoes like any edit, and a deleted key leaves no track.
        st.doc.undo();
        assert_eq!(st.doc.scene().sequence.track(her).unwrap().keys["cf_j_neck"].len(), 1);
        st.clock = 1.0;
        assert!(delete_keys(&mut st, her, &["cf_j_neck".to_owned()]));
        assert!(st.doc.scene().sequence.track(her).is_none());
    }

    #[test]
    fn keys_move_ease_paste_and_go() {
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        let neck = "cf_j_neck".to_owned();
        st.clock = 1.0;
        write(&mut st, her, &neck, turned(20.0), false);
        set_keys(&mut st, her, std::slice::from_ref(&neck));
        let list = |st: &State| st.doc.scene().sequence.track(her).map(|t| t.keys[&neck].clone());
        // Moved along the frames, keeping how it eases.
        st.anim.selected.insert((her, neck.clone(), 30));
        crate::timeline::sheet::set_ease(&mut st, keys::Ease::Step);
        crate::timeline::sheet::retime(&mut st, |_| 75, false);
        let moved = list(&st).unwrap();
        assert_eq!((moved.len(), moved[0].time, moved[0].ease), (1, 2.5, keys::Ease::Step));
        assert!(st.anim.selected.contains(&(her, neck.clone(), 75)), "still selected");
        // Copied, and pasted at the playhead on another bone.
        crate::timeline::sheet::copy(&mut st);
        st.clock = 0.5;
        crate::timeline::sheet::paste(&mut st, her, Some("cf_j_head"));
        assert_eq!(
            st.doc.scene().sequence.track(her).unwrap().keys["cf_j_head"][0].time,
            0.5
        );
        delete_key_at(&mut st, her, "cf_j_head", 0.5);
        assert!(!st
            .doc
            .scene()
            .sequence
            .track(her)
            .unwrap()
            .keys
            .contains_key("cf_j_head"));
        delete_bone_keys(&mut st, her, &neck);
        assert!(st.doc.scene().sequence.track(her).is_none());
        set_keys(&mut st, her, std::slice::from_ref(&neck));
        clear_keys(&mut st, her);
        assert!(st.doc.scene().sequence.tracks.is_empty());
    }

    #[test]
    fn an_ik_target_keys_like_a_bone() {
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        let mut object = st.doc.scene().get(her).unwrap().clone();
        if let Content::Character { pose_layer, .. } = &mut object.content {
            let layer = pose_layer.get_or_insert_with(Default::default);
            layer.ik_on = true;
            layer.ik = vec![
                rk_chara::pose::IkTarget {
                    pos: glam::Vec3::ZERO,
                    rot: Quat::IDENTITY,
                };
                rk_chara::pose::IK_TARGETS
            ];
        }
        st.doc.edit(object, false);
        let hand = rk_chara::pose::ik_key(3);
        st.pose_ik = Some(3);
        assert_eq!(bones_to_key(&st, her), std::slice::from_ref(&hand));
        st.clock = 1.0;
        set_keys(&mut st, her, std::slice::from_ref(&hand));
        st.clock = 2.0;
        let up = BoneEdit {
            pos: glam::Vec3::new(0.0, 0.3, 0.0),
            ..BoneEdit::default()
        };
        write(&mut st, her, &hand, up, false);
        assert_eq!(st.doc.scene().sequence.track(her).unwrap().keys[&hand].len(), 2);
        st.clock = 1.5;
        assert!((shown(&st, her, &hand).pos.y - 0.15).abs() < 1e-5, "half way, smooth");
        // The target in the pose layer is as it was.
        let layer = match &st.doc.scene().get(her).unwrap().content {
            Content::Character { pose_layer, .. } => pose_layer.clone().unwrap(),
            _ => unreachable!(),
        };
        assert_eq!(layer.ik[3].pos, glam::Vec3::ZERO);
    }

    #[test]
    fn many_edits_go_to_keys_or_the_pose_in_one_step() {
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        let neck = "cf_j_neck".to_owned();
        st.clock = 1.0;
        set_keys(&mut st, her, std::slice::from_ref(&neck));
        st.clock = 2.0;
        let steps = |st: &State| st.doc.scene().sequence.track(her).map_or(0, |t| t.keys[&neck].len());
        write_many(
            &mut st,
            her,
            vec![(neck.clone(), turned(30.0)), ("cf_j_head".to_owned(), turned(10.0))],
            |content, _| {
                if let Content::Character { pose_layer, .. } = content {
                    pose_layer.get_or_insert_with(Default::default).fk_on = true;
                }
            },
        );
        assert_eq!(steps(&st), 2, "the keyed neck has a key at the playhead");
        let layer = |st: &State| match &st.doc.scene().get(her).unwrap().content {
            Content::Character { pose_layer, .. } => pose_layer.clone(),
            _ => unreachable!(),
        };
        let now = layer(&st).unwrap();
        assert!(now.fk_on && now.fk["cf_j_head"] == turned(10.0) && !now.fk.contains_key(&neck));
        // One undo takes both back.
        st.doc.undo();
        assert_eq!(steps(&st), 1);
        assert!(layer(&st).is_none_or(|l| !l.fk.contains_key("cf_j_head")));
    }
}
