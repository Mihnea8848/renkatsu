// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Keys of the scene's objects beside a character's bones: where an
//! object is, how it is turned and sized, a light's continuous values and
//! how wet a character is. They live among the keys of the object's track
//! (`crate::sequence::Track::keys`), under names of their own
//! (`object/position`, `light/intensity`), each value held in the place of
//! a bone edit: a place, a size, a colour or two angles in its `pos`, a
//! turn in its `rot`. Every one of them eases.
//!
//! Playing drives the objects by their keys: each frame, before the
//! picture, their values become the keys' at the clock (`drive`). An
//! edit of a keyed value sets its key at the playhead (`key_edit`), so
//! that what shows is what plays.

use crate::scene::{Content, LightKind, Object, Scene};
use crate::sequence::Sequence;
#[cfg(test)]
use glam::Quat;
use glam::Vec3;
use rk_chara::keys;
use rk_chara::pose::BoneEdit;

/// A value of an object that takes keys.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Prop {
    Position,
    Rotation,
    Scale,
    Intensity,
    Color,
    Range,
    SpotAngle,
    /// A character light's two angles.
    Angles,
    Sweat,
    Wetness,
}

impl Prop {
    pub const ALL: [Prop; 10] = [
        Prop::Position,
        Prop::Rotation,
        Prop::Scale,
        Prop::Intensity,
        Prop::Color,
        Prop::Range,
        Prop::SpotAngle,
        Prop::Angles,
        Prop::Sweat,
        Prop::Wetness,
    ];

    /// Its name among the keys.
    pub fn key(self) -> &'static str {
        match self {
            Prop::Position => "object/position",
            Prop::Rotation => "object/rotation",
            Prop::Scale => "object/scale",
            Prop::Intensity => "light/intensity",
            Prop::Color => "light/color",
            Prop::Range => "light/range",
            Prop::SpotAngle => "light/spot_angle",
            Prop::Angles => "light/angles",
            Prop::Sweat => "skin/sweat",
            Prop::Wetness => "skin/wetness",
        }
    }

    /// The value a key name is of, if any.
    pub fn of_key(name: &str) -> Option<Prop> {
        Prop::ALL.into_iter().find(|p| p.key() == name)
    }

    /// The name shown.
    pub fn label(self) -> &'static str {
        match self {
            Prop::Position => "Position",
            Prop::Rotation => "Rotation",
            Prop::Scale => "Scale",
            Prop::Intensity => "Intensity",
            Prop::Color => "Colour",
            Prop::Range => "Range",
            Prop::SpotAngle => "Spot angle",
            Prop::Angles => "Angles",
            Prop::Sweat => "Sweat",
            Prop::Wetness => "Wetness",
        }
    }

    /// The part of the Timeline's list it is under.
    pub fn group(self) -> &'static str {
        match self {
            Prop::Position | Prop::Rotation | Prop::Scale => "Transform",
            Prop::Sweat | Prop::Wetness => "Skin",
            _ => "Light",
        }
    }

    /// What each of its curves is called; a turn's are the bones'.
    pub fn axes(self) -> &'static [&'static str] {
        match self {
            Prop::Position => &["Position X", "Position Y", "Position Z"],
            Prop::Rotation => &["Rotation X", "Rotation Y", "Rotation Z"],
            Prop::Scale => &["Scale X", "Scale Y", "Scale Z"],
            Prop::Color => &["Red", "Green", "Blue"],
            Prop::Angles => &["Angle X", "Angle Y"],
            Prop::Intensity | Prop::Range | Prop::SpotAngle | Prop::Sweat | Prop::Wetness => &["Value"],
        }
    }

    /// Whether an object has it: what its Properties show and that moves
    /// in a scene.
    pub fn of(self, object: &Object) -> bool {
        let light = match &object.content {
            Content::Light { light, .. } => Some(*light),
            _ => None,
        };
        let placed = matches!(
            object.content,
            Content::Character { .. } | Content::Item | Content::MapPiece { .. }
        );
        match self {
            Prop::Position => {
                placed
                    || matches!(object.content, Content::Camera { .. } | Content::Flag { .. })
                    || matches!(light, Some(LightKind::Point | LightKind::Spot))
            }
            Prop::Rotation => {
                placed
                    || matches!(object.content, Content::Camera { .. } | Content::Flag { .. })
                    || light.is_some_and(|l| l != LightKind::Character)
            }
            Prop::Scale => placed,
            Prop::Intensity | Prop::Color => light.is_some(),
            Prop::Range => matches!(light, Some(LightKind::Point | LightKind::Spot)),
            Prop::SpotAngle => light == Some(LightKind::Spot),
            Prop::Angles => light == Some(LightKind::Character),
            Prop::Sweat | Prop::Wetness => matches!(object.content, Content::Character { .. }),
        }
    }

    /// Every value an object has.
    pub fn all_of(object: &Object) -> Vec<Prop> {
        Prop::ALL.into_iter().filter(|p| p.of(object)).collect()
    }

    /// Its value in an object, as a key holds it.
    pub fn get(self, object: &Object) -> BoneEdit {
        let t = &object.transform;
        let vector = |v: Vec3| BoneEdit {
            pos: v,
            ..BoneEdit::default()
        };
        let light = match &object.content {
            Content::Light {
                angles,
                intensity,
                color,
                range,
                spot_angle,
                ..
            } => Some((*angles, *intensity, *color, *range, *spot_angle)),
            _ => None,
        };
        let (angles, intensity, color, range, spot) = light.unwrap_or_default();
        let (sweaty, wet) = match &object.content {
            Content::Character { sweat, wetness, .. } => (*sweat, *wetness),
            _ => (0.0, 0.0),
        };
        match self {
            Prop::Position => vector(Vec3::from(t.position)),
            Prop::Rotation => BoneEdit {
                rot: t.quat(),
                ..BoneEdit::default()
            },
            Prop::Scale => vector(Vec3::from(t.scale)),
            Prop::Intensity => rk_chara::channels::as_edit(intensity),
            Prop::Color => vector(Vec3::from(color)),
            Prop::Range => rk_chara::channels::as_edit(range),
            Prop::SpotAngle => rk_chara::channels::as_edit(spot),
            Prop::Angles => vector(Vec3::new(angles[0], angles[1], 0.0)),
            Prop::Sweat => rk_chara::channels::as_edit(sweaty),
            Prop::Wetness => rk_chara::channels::as_edit(wet),
        }
    }

    /// Gives it a value in an object.
    pub fn set(self, object: &mut Object, edit: BoneEdit) {
        let t = &mut object.transform;
        match self {
            Prop::Position => t.position = crate::scene::clean(edit.pos),
            Prop::Rotation => {
                let (y, x, z) = edit.rot.normalize().to_euler(glam::EulerRot::YXZ);
                t.rotation = crate::scene::clean(Vec3::new(x, y, z) * (180.0 / std::f32::consts::PI));
            }
            Prop::Scale => t.scale = crate::scene::clean(edit.pos),
            _ => {}
        }
        let value = rk_chara::channels::of_edit(edit);
        if let Content::Character { sweat, wetness, .. } = &mut object.content {
            match self {
                Prop::Sweat => *sweat = value.clamp(0.0, 1.0),
                Prop::Wetness => *wetness = value.clamp(0.0, 1.0),
                _ => {}
            }
        }
        let Content::Light {
            angles,
            intensity,
            color,
            range,
            spot_angle,
            ..
        } = &mut object.content
        else {
            return;
        };
        match self {
            Prop::Intensity => *intensity = value.max(0.0),
            Prop::Color => *color = edit.pos.clamp(Vec3::ZERO, Vec3::splat(8.0)).to_array(),
            Prop::Range => *range = value.max(0.0),
            Prop::SpotAngle => *spot_angle = value.clamp(1.0, 179.0),
            Prop::Angles => *angles = [edit.pos.x, edit.pos.y],
            _ => {}
        }
    }

    /// Whether two of its values look the same.
    fn same(self, a: BoneEdit, b: BoneEdit) -> bool {
        match self {
            Prop::Rotation => a.rot.angle_between(b.rot) < 1e-4,
            _ => a.pos.abs_diff_eq(b.pos, 1e-5),
        }
    }

    /// Whether an edit changed it, by the numbers as typed.
    fn changed(self, was: &Object, now: &Object) -> bool {
        match self {
            Prop::Position => was.transform.position != now.transform.position,
            Prop::Rotation => was.transform.rotation != now.transform.rotation,
            Prop::Scale => was.transform.scale != now.transform.scale,
            _ => self.get(was) != self.get(now),
        }
    }
}

/// Whether a key name is of an object's value rather than of a
/// character's bone, target or face.
pub fn is_scene_key(name: &str) -> bool {
    Prop::of_key(name).is_some()
}

/// An object's values that have keys, with their keys.
fn keyed<'a>(sequence: &'a Sequence, object: &Object) -> Vec<(Prop, &'a [keys::Key])> {
    let Some(track) = sequence.track(object.id) else {
        return Vec::new();
    };
    Prop::ALL
        .into_iter()
        .filter_map(|p| Some((p, track.keys.get(p.key())?.as_slice())))
        .filter(|(p, list)| !list.is_empty() && p.of(object))
        .collect()
}

/// Gives every object with keys its keys' values at `time`. Returns
/// whether any value changed.
pub fn drive(scene: &mut Scene, time: f32) -> bool {
    let mut changed = false;
    let (objects, sequence) = scene.objects_driven();
    for object in objects {
        for (prop, list) in keyed(sequence, object) {
            let Some(edit) = keys::sample(list, time) else { continue };
            if !prop.same(prop.get(object), edit) {
                prop.set(object, edit);
                changed = true;
            }
        }
    }
    changed
}

/// Whether a scene has any key of an object's value.
pub fn any(scene: &Scene) -> bool {
    scene
        .sequence
        .tracks
        .iter()
        .any(|t| t.keys.keys().any(|name| is_scene_key(name)))
}

fn has(sequence: &Sequence, id: crate::scene::ObjectId, prop: Prop) -> bool {
    sequence
        .track(id)
        .is_some_and(|t| t.keys.get(prop.key()).is_some_and(|l| !l.is_empty()))
}

/// Whether a light's value, by its name in the scene's file, has keys.
pub fn has_field(sequence: &Sequence, object: &Object, field: &str) -> bool {
    let prop = match field {
        "intensity" => Prop::Intensity,
        "color" => Prop::Color,
        _ => return false,
    };
    prop.of(object) && has(sequence, object.id, prop)
}

/// Gives `object` the values with keys as `made` has them.
pub fn keep_keyed(sequence: &Sequence, made: &Object, object: &mut Object) {
    for (prop, _) in keyed(sequence, made) {
        prop.set(object, prop.get(made));
    }
}

/// Sets the keys at `time` of the values an edit changed: those with keys,
/// and with `auto` every one. Returns whether it set any.
pub fn key_edit(sequence: &mut Sequence, was: &Object, now: &Object, time: f32, auto: bool) -> bool {
    let near = sequence.near();
    let mut any = false;
    for prop in Prop::all_of(now) {
        if !prop.changed(was, now) {
            continue;
        }
        if has(sequence, now.id, prop) || auto {
            keys::set(
                &mut sequence.track_mut(now.id, &now.name).keys,
                prop.key(),
                time,
                prop.get(now),
                near,
            );
            any = true;
        }
    }
    any
}

/// The turn a key of `Rotation` holds, from angles in degrees.
#[cfg(test)]
pub fn turn(angles: [f32; 3]) -> Quat {
    crate::scene::Transform {
        rotation: angles,
        ..Default::default()
    }
    .quat()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::kinds::Kind;
    use crate::scene::Scene;

    #[test]
    fn every_prop_round_trips_its_name_and_value() {
        let mut scene = Scene::new();
        let lamp = scene.add("Lamp", Content::light(), None);
        let girl = scene.add("Girl", Content::character("a.png".into()), None);
        let [mut light, mut character] = [lamp, girl].map(|id| scene.get(id).unwrap().clone());
        assert_eq!(light.kind(), Kind::Light);
        for prop in Prop::ALL {
            let wet = matches!(prop, Prop::Sweat | Prop::Wetness);
            let object = if wet { &mut character } else { &mut light };
            assert_eq!(Prop::of_key(prop.key()), Some(prop));
            let edit = match prop {
                Prop::Rotation => BoneEdit {
                    rot: turn([10.0, 20.0, 30.0]),
                    ..BoneEdit::default()
                },
                _ => BoneEdit {
                    pos: Vec3::new(2.0, 3.0, if prop == Prop::Angles { 0.0 } else { 4.0 }),
                    ..BoneEdit::default()
                },
            };
            prop.set(object, edit);
            let back = prop.get(object);
            match prop {
                Prop::Rotation => assert!(back.rot.angle_between(edit.rot) < 1e-3),
                Prop::Intensity | Prop::Range | Prop::SpotAngle => assert_eq!(back.pos.x, 2.0),
                _ if wet => assert_eq!(back.pos.x, 1.0, "no wetter than wet"),
                _ => assert_eq!(back.pos, edit.pos, "{}", prop.key()),
            }
        }
        assert!(!is_scene_key("cf_j_neck") && !is_scene_key("face/blush"));
    }

    fn state() -> crate::state::State {
        crate::state::State::new(crate::project::Project::none(), Scene::new())
    }

    fn x(st: &crate::state::State, id: crate::scene::ObjectId) -> f32 {
        st.doc.scene().get(id).unwrap().transform.position[0]
    }

    #[test]
    fn object_and_look_keys_are_written_and_read_back() {
        use crate::sequence::Sequence;
        use rk_chara::channels::{as_edit, Channel};
        let mut s = Sequence::default();
        let near = s.near();
        let id = crate::scene::ObjectId(4);
        let keys = &mut s.track_mut(id, "Lamp").keys;
        let place = BoneEdit {
            pos: Vec3::new(1.0, 2.0, 3.0),
            ..BoneEdit::default()
        };
        let turned = BoneEdit {
            rot: turn([0.0, 90.0, 0.0]),
            ..BoneEdit::default()
        };
        keys::set(keys, Prop::Position.key(), 0.5, place, near);
        keys::set(keys, Prop::Rotation.key(), 1.0, turned, near);
        keys::set(keys, Prop::Color.key(), 1.0, place, near);
        keys::set(keys, Prop::Intensity.key(), 2.0, as_edit(1.5), near);
        keys::set(keys, &Channel::EyesLook.key(), 1.0, as_edit(2.0), near);
        keys::set(keys, &Channel::EyesTarget.key(), 1.0, as_edit(7.0), near);
        keys.get_mut(Prop::Position.key()).unwrap()[0].ease = keys::Ease::Linear;
        let text = toml::to_string_pretty(&s.written()).unwrap();
        assert!(text.contains("\"object/position\"") && text.contains("\"look/eyes\""));
        let back: Sequence = toml::from_str(&text).unwrap();
        assert_eq!(back, s.written());
    }

    #[test]
    fn a_keyed_transform_plays_between_its_keys() {
        let mut st = state();
        let item = st.doc.add("Box", Content::Item);
        st.doc.selected = Some(item);
        // With auto key, each edit at the playhead keys what it changed.
        let edit_at = |st: &mut crate::state::State, time: f32, x: f32, turn: f32| {
            st.doc.drive_at(time, true);
            let mut object = st.doc.scene().get(item).unwrap().clone();
            object.transform.position[0] = x;
            object.transform.rotation[1] = turn;
            st.doc.edit(object, false);
        };
        edit_at(&mut st, 0.0, 1.0, 10.0);
        edit_at(&mut st, 2.0, 3.0, 90.0);
        let track = st.doc.scene().sequence.track(item).unwrap();
        assert_eq!(track.keys[Prop::Position.key()].len(), 2);
        assert_eq!(track.keys[Prop::Rotation.key()].len(), 2);
        assert!(!track.keys.contains_key(Prop::Scale.key()), "only what changed");
        // Half way the smooth ease is half way; outside the keys they hold.
        st.doc.drive_at(1.0, false);
        assert!((x(&st, item) - 2.0).abs() < 1e-4);
        let rotation = st.doc.scene().get(item).unwrap().transform.rotation;
        assert!((rotation[1] - 50.0).abs() < 1e-2, "{rotation:?}");
        st.doc.drive_at(0.5, false);
        let quarter = 1.0 + 2.0 * keys::Ease::Smooth.share(0.25);
        assert!((x(&st, item) - quarter).abs() < 1e-4);
        st.doc.drive_at(5.0, false);
        assert_eq!(x(&st, item), 3.0);
        // Driving is no change of the scene.
        assert!(!st.doc.scene().sequence.tracks.is_empty());
        st.saved = st.doc.scene().clone();
        st.doc.drive_at(1.0, false);
        assert!(!st.dirty());
    }

    #[test]
    fn an_edit_at_the_playhead_updates_its_key_and_undoes() {
        let mut st = state();
        let lamp = st.doc.add("Lamp", Content::light());
        let intensity = |st: &crate::state::State| match st.doc.scene().get(lamp).unwrap().content {
            Content::Light { intensity, .. } => intensity,
            _ => unreachable!(),
        };
        let set = |st: &mut crate::state::State, value: f32| {
            let mut object = st.doc.scene().get(lamp).unwrap().clone();
            if let Content::Light { intensity, .. } = &mut object.content {
                *intensity = value;
            }
            st.doc.edit(object, false);
        };
        // No keys and no auto key: the value alone changes.
        st.doc.drive_at(0.0, false);
        set(&mut st, 0.5);
        assert!(st.doc.scene().sequence.tracks.is_empty());
        // Keyed by its diamond at 0 s and 2 s.
        st.clock = 0.0;
        crate::keying::toggle_prop(&mut st, lamp, Prop::Intensity);
        st.clock = 2.0;
        st.doc.drive_at(2.0, false);
        set(&mut st, 2.5);
        let list =
            |st: &crate::state::State| st.doc.scene().sequence.track(lamp).unwrap().keys[Prop::Intensity.key()].clone();
        assert_eq!(list(&st).len(), 2, "the edit set a key at the playhead");
        // Edited again there: the same key takes it.
        set(&mut st, 4.0);
        let now = list(&st);
        assert_eq!((now.len(), rk_chara::channels::of_edit(now[1].edit)), (2, 4.0));
        st.doc.drive_at(1.0, false);
        assert!((intensity(&st) - 2.25).abs() < 1e-4);
        st.doc.undo();
        assert_eq!(rk_chara::channels::of_edit(list(&st)[1].edit), 2.5);
        // Its diamond at the playhead takes the key away.
        st.clock = 2.0;
        crate::keying::toggle_prop(&mut st, lamp, Prop::Intensity);
        assert_eq!(list(&st).len(), 1);
    }

    #[test]
    fn eyes_ease_open_and_where_she_looks_steps() {
        use rk_chara::channels::{of_edit, Channel};
        let mut st = state();
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        let (open, look) = (Channel::EyesOpen.key(), Channel::EyesLook.key());
        st.clock = 0.0;
        crate::keying::write_value(&mut st, her, &open, 0.0, false);
        crate::keying::write_value(&mut st, her, &look, 1.0, false);
        st.clock = 2.0;
        crate::keying::write_value(&mut st, her, &open, 1.0, false);
        crate::keying::write_value(&mut st, her, &look, 3.0, false);
        st.clock = 1.0;
        assert!((of_edit(crate::keying::shown(&st, her, &open)) - 0.5).abs() < 1e-4);
        st.clock = 1.95;
        assert_eq!(
            of_edit(crate::keying::shown(&st, her, &look)),
            1.0,
            "a look holds to its next key"
        );
        st.clock = 2.0;
        assert_eq!(of_edit(crate::keying::shown(&st, her, &look)), 3.0);
        // As playing gives them to her pose.
        let keys = &st.doc.scene().sequence.track(her).unwrap().keys;
        let mut layer = rk_chara::pose::Layer::default();
        layer.with_keys_from(keys::pose_at(keys, 1.0), &rk_chara::face::Face::default());
        assert_eq!(layer.eyes_look, Some(1));
        assert!((layer.face.unwrap().eyes_open - 0.5).abs() < 1e-4);
    }
}
