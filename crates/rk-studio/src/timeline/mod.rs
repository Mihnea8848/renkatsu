// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Timeline: the scene's sequence on one clock, a track an object. A
//! character's track opens into her cards (`cards`), her clips baked to
//! keys and the keys by hand, then the parts of her body and their bones;
//! a folded track shows her cards as thin bars on its line. The Graph
//! switch shows the selected keys' curves in the sheet's place. A card
//! opens in depth (`depth`): the panel then shows that card alone, on its
//! own clock, and the keys worked on are its layer's. What they share is
//! here: the rows, where the keys are, and what the panel remembers.

pub mod card_edit;
pub mod cards;
pub mod depth;
pub mod graph;
pub mod sheet;
pub mod sound;
pub mod time;
pub mod tracks;
pub mod trail;
pub mod voice;

use crate::scene::{Content, ObjectId};
use crate::sequence::{SoundRow, BAKED, SOUND_GROUP, VOICE};
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, glyph, hair_h};
use egui::{Color32, Id, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_chara::keys::Key;
use std::collections::{BTreeMap, BTreeSet};

/// A key: whose, of which bone or value (`baked/BONE` for a key of the
/// baked clip), and on which frame.
pub type KeyRef = (ObjectId, String, i32);

/// What a drag on the keys does.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum DragKind {
    /// Moves the selected keys, or copies of them.
    Move { copy: bool },
    /// Scales the selected keys' times around the playhead.
    Scale,
    /// Selects the keys in a box, from this corner.
    Select(Pos2),
    /// Moves the selected keys of a curve along the frames and, on the
    /// axis its point is of, in value.
    Point { axis: usize },
    /// Moves a handle of a key's curve into the next key: the one that
    /// leaves the key, or the one that comes into the next.
    Handle { leaves: bool, axis: usize },
}

/// A drag on the keys: the frame it began on and the one it is over.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Drag {
    pub kind: DragKind,
    pub from: f32,
    pub to: f32,
    /// The playhead's frame when the drag began.
    pub pivot: f32,
}

impl Drag {
    /// Where a selected key of `frame` shows while the drag lasts.
    pub fn moved(&self, frame: i32, snap: bool) -> f32 {
        let at = match self.kind {
            DragKind::Move { .. } => frame as f32 + (self.to - self.from),
            DragKind::Scale => {
                let reach = self.from - self.pivot;
                if reach.abs() < 0.5 {
                    frame as f32
                } else {
                    self.pivot + (frame as f32 - self.pivot) * (self.to - self.pivot) / reach
                }
            }
            // The graph's drags change the keys as they go.
            _ => return frame as f32,
        };
        if snap {
            at.round()
        } else {
            at
        }
    }
}

/// The sequence, the selection and the pointer's place a drag of the
/// graph began with: each frame the drag is made again from them.
pub type DragFrom = (crate::sequence::Sequence, BTreeSet<KeyRef>, Pos2);

/// What the Timeline remembers.
pub struct Anim {
    /// The time shown: fitted to the panel, or `px` points a frame from
    /// the frame `first`.
    pub fit: bool,
    pub px: f32,
    pub first: f32,
    /// The rows opened or shut against how they start.
    pub toggled: BTreeSet<String>,
    /// Only the bones and values with keys are listed.
    pub keyed_only: bool,
    pub selected: BTreeSet<KeyRef>,
    pub drag: Option<Drag>,
    pub drag_from: Option<DragFrom>,
    /// The key whose handle is dragged.
    pub handle: Option<KeyRef>,
    /// The values the graph shows from and to, held while its points are
    /// dragged.
    pub frozen: Option<(f32, f32)>,
    /// An edit of a bone, an IK target or a value sets its key at the
    /// playhead.
    pub auto_key: bool,
    /// Dragged keys show on whole frames as they go.
    pub snap: bool,
    /// Ghosts of the poses this many frames either side.
    pub onion: bool,
    pub onion_frames: f32,
    /// Lines through the scene where the chosen bones go.
    pub trail: bool,
    /// The trails' places, kept until what they come from changes.
    pub trails: Option<trail::Trails>,
    /// Curves in place of the sheet.
    pub graph: bool,
    /// Drags scale the keys around the playhead.
    pub scale: bool,
    /// The keys copied: each bone's, by its frames after the first.
    pub clipboard: Vec<(String, i32, Key)>,
    /// The row chosen in the list when it is not the posed bone's own: a
    /// value's or a baked bone's, with the bone chosen when it was.
    pub value: Option<(String, Option<String>)>,
    /// The cards selected, by their numbers.
    pub cards: BTreeSet<u32>,
    /// The drag of cards under way.
    pub card_drag: Option<card_edit::Drag>,
    /// The time the dragged cards last snapped to.
    pub snapped: Option<f32>,
    /// The rows of the objects other than the selected one go dim.
    pub focus: bool,
    /// How open each folding row shows while it folds or opens, by what
    /// its fold is remembered by: 0 shut, 1 open.
    pub folding: BTreeMap<String, f32>,
    /// The card open in depth: the panel shows it alone, on its clock.
    pub open: Option<depth::Open>,
    /// The objects whose rows opened as they were selected: they stay
    /// open, whatever is selected after, until folded by hand.
    pub met: BTreeSet<ObjectId>,
    /// The object selected when the rows were last listed.
    pub was_selected: Option<ObjectId>,
}

impl Default for Anim {
    fn default() -> Self {
        Anim {
            fit: true,
            px: 4.0,
            first: 0.0,
            toggled: BTreeSet::new(),
            keyed_only: false,
            selected: BTreeSet::new(),
            drag: None,
            drag_from: None,
            handle: None,
            frozen: None,
            auto_key: false,
            snap: true,
            onion: false,
            onion_frames: 3.0,
            trail: false,
            trails: None,
            graph: false,
            scale: false,
            clipboard: Vec::new(),
            value: None,
            cards: BTreeSet::new(),
            card_drag: None,
            snapped: None,
            focus: false,
            folding: BTreeMap::new(),
            open: None,
            met: BTreeSet::new(),
            was_selected: None,
        }
    }
}

/// The frame a key at `time` lies on.
pub fn frame_of(time: f32, fps: f32) -> i32 {
    (time * fps).round() as i32
}

/// The playhead goes to `time`, on the frames, and holds the scene there.
/// With a card open in depth the time is of its clock, and the scene
/// goes to where the pass shown is that far in.
pub fn go_to(st: &mut State, time: f32) {
    if let Some(lens) = depth::lens(st) {
        st.clock = lens.scene_time(time);
        if let Some(open) = &mut st.anim.open {
            open.pass = lens.index;
        }
        st.playback = crate::state::Playback::Paused;
        return;
    }
    st.clock = st.doc.scene().sequence.snap(time);
    st.playback = crate::state::Playback::Paused;
}

/// The seconds the panel's time shows: the sequence's length, or one
/// pass of the card open in depth.
pub fn length(st: &State) -> f32 {
    match depth::lens(st) {
        Some(lens) => lens.pass.seconds,
        None => st.doc.scene().sequence.length,
    }
}

/// Where the keys the panel works on are: on the objects' tracks, or for
/// the character of the card open in depth, in that card's layer.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Place {
    open: Option<(ObjectId, u32)>,
    /// The last frame of the time shown.
    pub last: i32,
}

impl Place {
    /// The card that holds an object's keys, when one does
    /// (`Track::list_in`).
    pub fn card(&self, object: ObjectId) -> Option<u32> {
        self.open.filter(|(o, _)| *o == object).map(|(_, c)| c)
    }
}

/// Where the panel's keys are now.
pub fn place(st: &State) -> Place {
    let fps = st.doc.scene().sequence.fps.max(1.0);
    Place {
        open: st.anim.open.as_ref().map(|o| (o.object, o.card)),
        last: frame_of(length(st), fps),
    }
}

/// The playhead on the scene's clock, in seconds, on a frame.
pub fn playhead(st: &State) -> f32 {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    (st.clock.clamp(0.0, sequence.length) * fps).round() / fps
}

/// The playhead's frame, of the character playing alone while one does;
/// with a card open in depth, the frame of its clock.
pub fn now(st: &State) -> f32 {
    if let Some(lens) = depth::lens(st) {
        return lens.frame();
    }
    let sequence = &st.doc.scene().sequence;
    let time = if st.solo.is_some() { st.solo_time } else { st.clock };
    time.clamp(0.0, sequence.length) * sequence.fps.max(1.0)
}

/// What a row of the lists is.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    /// An object of the scene: all its keys.
    Object,
    /// The premade clip a character plays.
    Clip,
    /// The sounds the clip plays, made from the game's list: shown, not
    /// edited.
    Sound,
    /// The lines a character says, keyed.
    Voice,
    /// The clip baked to keys of its own, as a layer in its place.
    Baked,
    /// The keys made by hand, as a layer over the clip.
    Layer,
    /// A part of the body: its bones' keys.
    Group,
    /// A bone, an IK target or a value.
    Channel,
    /// The scene's own sound: the head of its rows.
    SoundGroup,
    /// One of the scene's sound rows: Music, Ambience or Sounds.
    SoundLine,
}

/// A row: what it is, and its keys by frame, each with the bones and
/// values that have one there.
pub struct Row {
    pub kind: Kind,
    pub object: ObjectId,
    pub name: String,
    pub label: String,
    pub glyph: &'static str,
    pub tint: Option<Color32>,
    pub depth: usize,
    /// Whether it is open, for a row that folds.
    pub open: Option<bool>,
    pub marks: Vec<(i32, Vec<String>)>,
    /// How much of its height shows: less than 1 while the row above it
    /// folds or opens.
    pub shown: f32,
    /// Its height against a row's: less than 1 for an empty sound row.
    pub thick: f32,
}

impl Row {
    /// What its fold is remembered by.
    pub fn fold(&self) -> String {
        match self.kind {
            Kind::Object => self.object.0.to_string(),
            Kind::SoundGroup => "sound".to_owned(),
            _ => format!("{}/{}", self.object.0, self.name),
        }
    }

    /// Whether it is of the baked clip.
    pub fn baked(&self) -> bool {
        self.kind == Kind::Baked || self.name.starts_with(BAKED)
    }
}

/// The parts of the body the bones and values are listed under.
pub const GROUPS: [&str; 11] = [
    "Transform",
    "Light",
    "Face",
    "Head",
    "Torso",
    "Arms",
    "Hands",
    "Legs",
    "IK",
    "Skin",
    "Other",
];

/// The part of the body a bone belongs to.
pub fn part(bone: &str) -> &'static str {
    let Some(rest) = bone
        .get(5..)
        .filter(|_| bone.get(..5).is_some_and(|p| p.eq_ignore_ascii_case("cf_j_")))
    else {
        return "Other";
    };
    // Only the joints with a name of their own have a part; the helper
    // bones between them, and the skirt's, are listed apart.
    if crate::bones::pose_label(bone) == bone {
        return "Other";
    }
    let name = rest.trim_end_matches("_L").trim_end_matches("_R");
    let is = |list: &[&str]| list.iter().any(|p| name.starts_with(p));
    if is(&["neck", "head"]) {
        "Head"
    } else if is(&["thumb", "index", "middle", "ring", "little"]) {
        "Hands"
    } else if is(&["shoulder", "arm", "forearm", "hand"]) {
        "Arms"
    } else if is(&["thigh", "leg", "foot", "toes"]) {
        "Legs"
    } else {
        "Torso"
    }
}

/// One of a character's rows to be: the part it is listed under, its name
/// among the keys, the name shown and its icon.
type Listed = (&'static str, String, String, &'static str);

/// An object's values that take keys, as rows: where it is, and a
/// light's own (`crate::scene_keys`).
fn props(st: &State, id: ObjectId) -> Vec<Listed> {
    use crate::scene_keys::Prop;
    let Some(object) = st.doc.scene().get(id) else {
        return Vec::new();
    };
    Prop::all_of(object)
        .into_iter()
        .map(|p| {
            let mark = match p {
                Prop::Position => icon::ARROWS_OUT_CARDINAL,
                Prop::Rotation => icon::ARROWS_CLOCKWISE,
                Prop::Scale => icon::ARROWS_OUT,
                _ => icon::SLIDERS_HORIZONTAL,
            };
            (p.group(), p.key().to_owned(), p.label().to_owned(), mark)
        })
        .collect()
}

/// A character's bones, IK targets and values that take keys, and where
/// she is; another object's values.
fn channels(st: &State, id: ObjectId) -> Vec<Listed> {
    use rk_chara::channels::Channel;
    let within = place(st).card(id);
    let character = matches!(
        st.doc.scene().get(id).map(|o| &o.content),
        Some(Content::Character { .. })
    );
    if !character {
        return props(st, id);
    }
    let keys = st.doc.scene().sequence.track(id).and_then(|t| t.keys_in(within));
    let keyed = |name: &str| keys.is_some_and(|k| k.contains_key(name));
    // Where she is goes on the scene's clock, never in a card.
    let mut out = if within.is_none() { props(st, id) } else { Vec::new() };
    for channel in Channel::all() {
        let (group, label) = match channel {
            Channel::Hand(0) => ("Hands", "Left hand pattern".to_owned()),
            Channel::Hand(_) => ("Hands", "Right hand pattern".to_owned()),
            Channel::Skin(_) => ("Skin", channel.label()),
            _ => ("Face", channel.label()),
        };
        out.push((group, channel.key(), label, icon::SLIDERS_HORIZONTAL));
    }
    let layer = match st.doc.scene().get(id).map(|o| &o.content) {
        Some(Content::Character {
            pose_layer: Some(l), ..
        }) => Some(l),
        _ => None,
    };
    let ik_ready = layer.is_some_and(|l| l.ik_on && l.ik.len() == rk_chara::pose::IK_TARGETS);
    for target in 0..rk_chara::pose::IK_TARGETS {
        let name = rk_chara::pose::ik_key(target);
        if keyed(&name) || ik_ready && layer.is_some_and(|l| l.ik_group_on(target)) {
            let label = rk_chara::pose::ik_label(target).trim_end_matches(" (IK)").to_owned();
            out.push(("IK", name, label, icon::TARGET));
        }
    }
    let fk_on = layer.is_some_and(|l| l.fk_on);
    let joints = st.live.as_ref().and_then(|l| l.joints(id)).unwrap_or_default();
    let mut listed = BTreeSet::new();
    for (_, name) in &joints {
        if fk_on || keyed(name) {
            listed.insert(name.clone());
            out.push((part(name), name.clone(), crate::bones::pose_label(name), icon::BONE));
        }
    }
    // Keys of bones the built character does not list still show.
    for name in keys.into_iter().flat_map(|k| k.keys()) {
        let bone = Channel::of_key(name).is_none()
            && rk_chara::pose::ik_key_target(name).is_none()
            && !crate::scene_keys::is_scene_key(name);
        if bone && !listed.contains(name) {
            out.push((part(name), name.clone(), crate::bones::pose_label(name), icon::BONE));
        }
    }
    out
}

/// Whether a folding row is open: as it starts, unless it was toggled.
fn is_open(st: &State, fold: &str, starts: bool) -> bool {
    starts != st.anim.toggled.contains(fold)
}

/// Before the rows are listed: an object just selected opens her rows,
/// and they stay open when the selection moves on (to another object, a
/// sound card or nothing), until her fold is clicked.
pub fn follow_selection(st: &mut State) {
    let now = st.doc.selected;
    if now == st.anim.was_selected {
        return;
    }
    st.anim.was_selected = now;
    if let Some(id) = now {
        st.anim.met.insert(id);
        st.anim.toggled.remove(&id.0.to_string());
    }
}

/// The rows of the scene's keys: each object with keys and the selected
/// character, opened into her clip, its baked keys and the keys by hand,
/// each layer into the parts of her body and their bones.
pub fn rows(st: &State) -> Vec<Row> {
    let scene = st.doc.scene();
    let fps = scene.sequence.fps.max(1.0);
    // A card open in depth: its character's rows alone, its keys.
    let open = st.anim.open.as_ref().map(|o| (o.object, o.card));
    let mut ids: Vec<ObjectId> = scene
        .sequence
        .tracks
        .iter()
        .map(|t| t.object)
        .filter(|id| scene.get(*id).is_some() && open.is_none_or(|(o, _)| o == *id))
        .collect();
    if let Some(chosen) = st.doc.selection().filter(|o| {
        let keyable =
            matches!(o.content, Content::Character { .. }) || crate::scene_keys::Prop::ALL.iter().any(|p| p.of(o));
        keyable && open.is_none()
    }) {
        if !ids.contains(&chosen.id) {
            ids.push(chosen.id);
        }
    }
    let needle = st.timeline_search.trim().to_lowercase();
    let narrowed = !needle.is_empty() || st.anim.keyed_only;
    // How open a folding row shows: eased by the panel while it changes.
    let opening = |fold: &str, open: bool| {
        let to = if open { 1.0 } else { 0.0 };
        st.anim.folding.get(fold).copied().unwrap_or(to)
    };
    let alone = ids.len() == 1;
    let mut out = Vec::new();
    for id in ids {
        let Some(object) = scene.get(id) else { continue };
        let track = scene.sequence.track(id);
        let within = open.map(|(_, card)| card);
        let inside = within.and_then(|card| track?.cards.iter().find(|c| c.id == card));
        let frames = |name: &str| -> Vec<i32> {
            track
                .and_then(|t| t.list_in(within, name))
                .map(|l| l.iter().map(|k| frame_of(k.time, fps)).collect())
                .unwrap_or_default()
        };
        let found = |name: &str, label: &str| {
            needle.is_empty() || label.to_lowercase().contains(&needle) || name.to_lowercase().contains(&needle)
        };
        let list: Vec<Listed> = channels(st, id)
            .into_iter()
            .filter(|(_, name, label, _)| {
                found(name, label)
                    && (!st.anim.keyed_only
                        || track
                            .and_then(|t| t.keys_in(within))
                            .is_some_and(|k| k.contains_key(name)))
            })
            .collect();
        let merged = |names: &mut dyn Iterator<Item = &String>| -> Vec<(i32, Vec<String>)> {
            let mut by: BTreeMap<i32, Vec<String>> = BTreeMap::new();
            for name in names {
                for frame in frames(name) {
                    by.entry(frame).or_default().push(name.clone());
                }
            }
            by.into_iter().collect()
        };
        let all = merged(&mut list.iter().map(|c| &c.1));
        // A character's keyed lines, in her row and a row of their own.
        let character = matches!(object.content, Content::Character { .. });
        let voice_frames: Vec<i32> = track
            .map(|t| t.voice.iter().map(|k| frame_of(k.time, fps)).collect())
            .unwrap_or_default();
        // Her lines are on the scene's clock: not listed in a card.
        let voice_row =
            character && within.is_none() && found(VOICE, "Voice") && (!st.anim.keyed_only || !voice_frames.is_empty());
        let mut with_voice = all.clone();
        if voice_row && !voice_frames.is_empty() {
            let mut by: BTreeMap<i32, Vec<String>> = with_voice.into_iter().collect();
            for &frame in &voice_frames {
                by.entry(frame).or_default().push(VOICE.to_owned());
            }
            with_voice = by.into_iter().collect();
        }
        let kind = object.kind();
        let mut row = Row {
            kind: Kind::Object,
            object: id,
            name: String::new(),
            label: object.name.clone(),
            glyph: kind.glyph(),
            tint: Some(kind.color()),
            depth: 0,
            open: None,
            marks: with_voice,
            shown: 1.0,
            thick: 1.0,
        };
        let starts = alone || st.doc.selected == Some(id) || st.anim.met.contains(&id);
        let open = is_open(st, &row.fold(), starts);
        row.open = Some(open);
        let folded = if within.is_some() {
            1.0
        } else {
            opening(&row.fold(), open)
        };
        // In a card her own line is the strip of her cards above.
        if within.is_none() {
            out.push(row);
        }
        if folded <= 0.001 {
            continue;
        }
        let first = out.len();
        // Her cards, each on its own, on one row; their sounds under it.
        if character {
            out.push(Row {
                kind: Kind::Clip,
                object: id,
                name: "clip".to_owned(),
                label: inside.map_or("Animation".to_owned(), |c| c.clip.name.clone()),
                glyph: if inside.is_some_and(|c| c.is_keyed()) {
                    icon::DIAMONDS_FOUR
                } else {
                    icon::FILM_REEL
                },
                tint: Some(crate::kinds::Kind::Animation.color()),
                depth: 1,
                open: None,
                marks: Vec::new(),
                shown: 1.0,
                thick: 1.0,
            });
            let cards = scene.sequence.cards(id);
            if within.is_none() && cards.iter().any(|c| st.cues.card_points(c.id).is_some()) {
                out.push(Row {
                    kind: Kind::Sound,
                    object: id,
                    name: "sound".to_owned(),
                    label: "Sound".to_owned(),
                    glyph: if crate::voices::settings(st, id).sounds_off {
                        icon::SPEAKER_SLASH
                    } else {
                        icon::SPEAKER_HIGH
                    },
                    tint: None,
                    depth: 2,
                    open: None,
                    marks: Vec::new(),
                    shown: 1.0,
                    thick: 1.0,
                });
            }
        }
        if voice_row {
            out.push(Row {
                kind: Kind::Voice,
                object: id,
                name: VOICE.to_owned(),
                label: "Voice".to_owned(),
                glyph: icon::MICROPHONE,
                tint: None,
                depth: 1,
                open: None,
                marks: voice_frames.iter().map(|&f| (f, vec![VOICE.to_owned()])).collect(),
                shown: 1.0,
                thick: 1.0,
            });
        }
        // A layer's rows: the parts of the body with any of `list`, each
        // open into its bones.
        let groups = |out: &mut Vec<Row>, list: &[Listed], prefix: &str, starts_open: bool| {
            for group in GROUPS {
                let members: Vec<_> = list.iter().filter(|c| c.0 == group).collect();
                if members.is_empty() {
                    continue;
                }
                let marks = merged(&mut members.iter().map(|c| &c.1));
                let mut head = Row {
                    kind: Kind::Group,
                    object: id,
                    name: format!("{prefix}{group}"),
                    label: group.to_owned(),
                    glyph: "",
                    tint: None,
                    depth: 2,
                    open: None,
                    marks,
                    shown: 1.0,
                    thick: 1.0,
                };
                let open = narrowed || is_open(st, &head.fold(), starts_open && !head.marks.is_empty());
                head.open = Some(open);
                let unfolded = if narrowed { 1.0 } else { opening(&head.fold(), open) };
                out.push(head);
                if unfolded <= 0.001 {
                    continue;
                }
                for (_, name, label, mark) in members {
                    out.push(Row {
                        kind: Kind::Channel,
                        object: id,
                        name: name.clone(),
                        label: label.clone(),
                        glyph: mark,
                        tint: None,
                        depth: 3,
                        open: None,
                        marks: frames(name).into_iter().map(|f| (f, vec![name.clone()])).collect(),
                        shown: unfolded,
                        thick: 1.0,
                    });
                }
            }
        };
        let baked = match inside {
            Some(card) => card.layer.as_ref().and_then(|l| l.baked.as_ref()),
            None => track.and_then(|t| t.baked.as_ref()),
        };
        if let Some(baked) = baked {
            let list: Vec<Listed> = baked
                .keys
                .keys()
                .map(|bone| {
                    let label = crate::bones::pose_label(bone);
                    (part(bone), format!("{BAKED}{bone}"), label, icon::BONE)
                })
                .filter(|(_, name, label, _)| found(name, label))
                .collect();
            let mut layer = Row {
                kind: Kind::Baked,
                object: id,
                name: "baked".to_owned(),
                label: "Baked keys".to_owned(),
                glyph: icon::DIAMONDS_FOUR,
                tint: None,
                depth: 1,
                open: None,
                marks: merged(&mut list.iter().map(|c| &c.1)),
                shown: 1.0,
                thick: 1.0,
            };
            let open = is_open(st, &layer.fold(), false);
            layer.open = Some(open);
            let unfolded = opening(&layer.fold(), open);
            out.push(layer);
            if unfolded > 0.001 {
                let at = out.len();
                groups(&mut out, &list, BAKED, false);
                out[at..].iter_mut().for_each(|r| r.shown *= unfolded);
            }
        }
        // Another object's values stand right under it.
        if !character {
            let at = out.len();
            groups(&mut out, &list, "", true);
            out[at..].iter_mut().for_each(|r| r.depth -= 1);
            out[first..].iter_mut().for_each(|r| r.shown *= folded);
            continue;
        }
        let mut layer = Row {
            kind: Kind::Layer,
            object: id,
            name: "keys".to_owned(),
            label: "Keys".to_owned(),
            glyph: icon::DIAMOND,
            tint: None,
            depth: 1,
            open: None,
            marks: all,
            shown: 1.0,
            thick: 1.0,
        };
        let open = is_open(st, &layer.fold(), true);
        layer.open = Some(open);
        let unfolded = opening(&layer.fold(), open);
        out.push(layer);
        if unfolded > 0.001 {
            let at = out.len();
            groups(&mut out, &list, "", true);
            out[at..].iter_mut().for_each(|r| r.shown *= unfolded);
        }
        out[first..].iter_mut().for_each(|r| r.shown *= folded);
        if within.is_some() {
            // No line of hers above them: the rows start at the edge.
            out[first..]
                .iter_mut()
                .for_each(|r| r.depth = r.depth.saturating_sub(1));
        }
    }
    // The scene's own sound, under the objects: its group, and a row for
    // each kind of sound it plays.
    if open.is_none() {
        let mut head = Row {
            kind: Kind::SoundGroup,
            object: SOUND_GROUP,
            name: String::new(),
            label: "Sound".to_owned(),
            glyph: icon::SPEAKER_HIGH,
            tint: Some(sound::tint()),
            depth: 0,
            open: None,
            marks: Vec::new(),
            shown: 1.0,
            thick: 1.0,
        };
        let unfolded = is_open(st, &head.fold(), true);
        head.open = Some(unfolded);
        let folded = opening(&head.fold(), unfolded);
        out.push(head);
        // Each of its rows shows while it is open: thin while empty.
        for (row, full) in SoundRow::ALL.into_iter().zip(sound::wanted(st)) {
            if folded <= 0.001 {
                break;
            }
            let full = st
                .anim
                .folding
                .get(&sound::shown_key(row))
                .copied()
                .unwrap_or(if full { 1.0 } else { 0.0 });
            out.push(Row {
                kind: Kind::SoundLine,
                object: row.object(),
                name: row.name().to_owned(),
                label: row.name().to_owned(),
                glyph: sound::row_glyph(row),
                tint: Some(sound::tint()),
                depth: 1,
                open: None,
                marks: Vec::new(),
                shown: folded,
                thick: sound::THIN + (1.0 - sound::THIN) * full,
            });
        }
    }
    out
}

/// The bone, IK target or value chosen in the lists, among the selected
/// character's keys.
pub fn chosen(st: &State) -> Option<String> {
    if let Some(target) = st.pose_ik {
        return Some(rk_chara::pose::ik_key(target));
    }
    match &st.anim.value {
        Some((name, with)) if *with == st.pose_bone => Some(name.clone()),
        _ => st.pose_bone.clone(),
    }
}

/// Chooses a row's bone, IK target or value, and its character.
pub fn choose(st: &mut State, object: ObjectId, name: &str) {
    st.doc.selected = Some(object);
    st.anim.value = None;
    if let Some(target) = rk_chara::pose::ik_key_target(name) {
        st.pose_ik = Some(target);
        st.pose_bone = None;
    } else if rk_chara::channels::Channel::of_key(name).is_some() || crate::scene_keys::is_scene_key(name) {
        st.pose_ik = None;
        st.anim.value = Some((name.to_owned(), st.pose_bone.clone()));
    } else {
        // A baked bone's row chooses the bone, and stays the row chosen.
        let bone = name.strip_prefix(BAKED).unwrap_or(name);
        st.pose_bone = Some(bone.to_owned());
        st.pose_ik = None;
        st.property_tab = 1;
        if bone != name {
            st.anim.value = Some((name.to_owned(), st.pose_bone.clone()));
        }
    }
}

/// Whether a character's pose by hand has FK on.
fn fk_on(st: &State, id: ObjectId) -> bool {
    matches!(
        st.doc.scene().get(id).map(|o| &o.content),
        Some(Content::Character { pose_layer: Some(l), .. }) if l.fk_on
    )
}

/// Plays a character's keys alone, or no longer: paused where she is, so
/// that frame can be edited.
pub fn toggle_solo(st: &mut State, id: ObjectId) {
    if st.solo == Some(id) {
        let at = st.solo_time;
        st.solo = None;
        go_to(st, at);
    } else {
        st.solo = Some(id);
        st.solo_time = st.clock.clamp(0.0, st.doc.scene().sequence.length);
        if st.playback == crate::state::Playback::Playing {
            st.playback = crate::state::Playback::Paused;
        }
    }
}

/// Whether a character's clip is played by its baked keys instead, the
/// baked clip being on.
fn clip_replaced(sequence: &crate::sequence::Sequence, id: ObjectId) -> bool {
    let track = sequence.track(id);
    track.and_then(|t| t.baked.as_ref()).is_some_and(|b| b.on)
}

/// The card open in depth, when it is this character's.
fn open_card(st: &State, id: ObjectId) -> Option<&crate::sequence::Card> {
    let card = place(st).card(id)?;
    st.doc.scene().sequence.card(card).map(|(_, c)| c)
}

/// Whether the clip of a row plays no more: her baked keys are on, or
/// those of the card open in depth.
fn row_replaced(st: &State, id: ObjectId) -> bool {
    match open_card(st, id) {
        Some(card) => card.baked_on().is_some(),
        None => clip_replaced(&st.doc.scene().sequence, id),
    }
}

/// Whether the baked keys of a row pose her: her track's, or those of
/// the card open in depth.
fn baked_shown(st: &State, id: ObjectId) -> bool {
    match open_card(st, id) {
        Some(card) => card.baked_on().is_some(),
        None => st
            .doc
            .scene()
            .sequence
            .track(id)
            .is_some_and(|t| t.baked_on().is_some()),
    }
}

/// Whether a character plays a clip that is not baked to keys yet: in
/// depth, whether the open card's clip is not.
fn can_bake(st: &State, id: ObjectId) -> bool {
    if let Some(card) = open_card(st, id) {
        return !card.is_keyed() && card.layer.as_ref().is_none_or(|l| l.baked.is_none());
    }
    let clip = !st.doc.scene().sequence.cards(id).is_empty();
    clip && st.doc.scene().sequence.track(id).is_none_or(|t| t.baked.is_none())
}

/// Bakes a character's clip to keys of its own, a key each frame of the
/// sequence where the clip does not go straight: a layer that poses her
/// in the clip's place while it is on. The clip's file is not touched.
/// One step of the history. Returns whether she was built to bake.
pub fn bake(st: &mut State, id: ObjectId) -> bool {
    if let Some(card) = place(st).card(id) {
        return cards::bake_card(st, card);
    }
    if st.doc.scene().sequence.cards(id).is_empty() {
        return true;
    }
    let mut sequence = st.doc.scene().sequence.clone();
    let fps = sequence.fps.max(1.0);
    let times: Vec<f32> = (0..=frame_of(sequence.length, fps)).map(|f| f as f32 / fps).collect();
    let Some(keys) = st.live.as_mut().and_then(|l| l.bake_clip(id, &sequence, &times)) else {
        return false;
    };
    let name = st.doc.scene().get(id).map(|o| o.name.clone()).unwrap_or_default();
    sequence.track_mut(id, &name).baked = Some(crate::sequence::BakedClip { on: true, keys });
    st.doc.edit_sequence(sequence, false);
    st.log.info(format!("Baked {} frames of {name}", times.len()));
    st.say(format!("Baked {} frames", times.len()));
    true
}

/// Changes a character's baked clip as one step of the history; `false`
/// from `change` takes the layer away.
fn edit_baked(st: &mut State, id: ObjectId, change: impl FnOnce(&mut crate::sequence::BakedClip) -> bool) {
    let mut sequence = st.doc.scene().sequence.clone();
    let within = place(st).card(id);
    if let Some(track) = sequence.tracks.iter_mut().find(|t| t.object == id) {
        // The baked clip of the card open in depth, else the track's.
        let slot = match within {
            Some(card) => track
                .cards
                .iter_mut()
                .find(|c| c.id == card)
                .and_then(|c| c.layer.as_mut())
                .map(|l| &mut l.baked),
            None => Some(&mut track.baked),
        };
        if let Some(slot) = slot {
            if let Some(baked) = slot.as_mut() {
                if !change(baked) {
                    *slot = None;
                }
            }
        }
    }
    sequence.tidy();
    st.anim
        .selected
        .retain(|key| !(key.0 == id && key.1.starts_with(BAKED)));
    st.doc.edit_sequence(sequence, false);
}

/// How the lists are drawn: the rows' height.
#[derive(Clone, Copy)]
pub struct Cells {
    pub row: f32,
}

impl Cells {
    /// A row's height: taller for an object's, the head of its track.
    pub fn height(&self, row: &Row) -> f32 {
        if matches!(row.kind, Kind::Object | Kind::SoundGroup) {
            self.row + 6.0
        } else {
            (self.row * row.thick).round()
        }
    }
}

/// A small icon button at a row's right end. Returns whether it was
/// clicked.
fn row_button(ui: &mut Ui, k: &Look, at: Rect, id: Id, mark: &str, on: bool, tip: &str) -> bool {
    let resp = ui.interact(at, id, Sense::click()).on_hover_text(tip);
    let color = if on {
        k.t.select_bright
    } else if resp.hovered() {
        k.t.text_bright
    } else {
        k.t.text_dim
    };
    if on {
        widgets::boxed(ui.painter(), at, k.radius(), k.t.input, k.t.border);
    } else if resp.hovered() {
        ui.painter().rect_filled(at, k.radius(), k.t.control);
    }
    glyph(ui.painter(), k, at.center(), mark, 13.0, color);
    resp.clicked()
}

/// A row's name in the list: its fold, its icon and its name, and at its
/// right end what the row offers. A click chooses or folds it.
pub fn name_cell(ui: &mut Ui, k: &Look, st: &mut State, row: &Row, rect: Rect) {
    let t = &k.t;
    let id = ui
        .id()
        .with(("anim row", row.object.0, row.kind as u8, row.name.as_str()));
    let resp = ui.interact(rect, id, Sense::click());
    let on = match row.kind {
        Kind::Channel => st.doc.selected == Some(row.object) && chosen(st).as_deref() == Some(row.name.as_str()),
        _ => false,
    };
    let p = ui.painter().with_clip_rect(rect);
    let hover = widgets::eased_on(ui.ctx(), id.with("hover"), resp.hovered(), 0.12);
    let rest = match row.kind {
        Kind::Group | Kind::Layer | Kind::Baked => Theme::glass(t.header, 110),
        _ => Color32::TRANSPARENT,
    };
    let fill = match row.kind {
        _ if on => Some(t.select),
        Kind::Object | Kind::SoundGroup => Some(t.header),
        _ if hover > 0.0 => Some(rest.lerp_to_gamma(t.row_hover, hover)),
        _ => Some(rest),
    };
    if let Some(fill) = fill {
        p.rect_filled(rect, 0.0, fill);
    }
    let head = matches!(row.kind, Kind::Object | Kind::SoundGroup);
    if head {
        // A track's head: the object's colour down its left edge.
        p.rect_filled(
            Rect::from_min_max(rect.min, Pos2::new(rect.left() + 3.0, rect.bottom())),
            0.0,
            row.tint.unwrap_or(t.select),
        );
    }
    hair_h(&p, rect.left(), rect.right(), rect.bottom() - 1.0, t.line);
    let y = rect.center().y;
    let mut x = rect.left() + 10.0 + row.depth as f32 * 14.0;
    if let Some(open) = row.open {
        let arrow = if open { icon::CARET_DOWN } else { icon::CARET_RIGHT };
        glyph(&p, k, Pos2::new(x + 4.0, y), arrow, 10.0, t.text_dim);
    }
    x += 14.0;
    // A clip under its baked keys plays no more, and goes dim.
    let replaced = matches!(row.kind, Kind::Clip | Kind::Sound) && row_replaced(st, row.object);
    let (text, faint) = if on {
        (t.text_bright, Theme::glass(t.text_bright, 190))
    } else if replaced {
        (t.text_dim, t.text_dim)
    } else if head {
        (t.text_bright, t.text)
    } else {
        (t.text, t.text_dim)
    };
    if !row.glyph.is_empty() {
        let size = if head { 15.0 } else { 13.0 };
        let tint = row.tint.filter(|_| !replaced).unwrap_or(faint);
        glyph(&p, k, Pos2::new(x + 6.0, y), row.glyph, size, tint);
        x += 18.0;
    }
    let font = match row.kind {
        Kind::Object | Kind::SoundGroup | Kind::Group | Kind::Layer | Kind::Baked => k.bold(k.d.text),
        _ => k.font(),
    };
    p.text(Pos2::new(x, y), egui::Align2::LEFT_CENTER, &row.label, font, text);
    // What the row offers, at its right end.
    let side = 18.0;
    let slot = |n: usize| {
        Rect::from_center_size(
            Pos2::new(rect.right() - 14.0 - n as f32 * (side + 2.0), y),
            Vec2::splat(side),
        )
    };
    let mut handled = false;
    match row.kind {
        Kind::Object => {
            let alone = st.solo == Some(row.object);
            if matches!(
                st.doc.scene().get(row.object).map(|o| &o.content),
                Some(Content::Character { .. })
            ) && row_button(ui, k, slot(0), id.with("solo"), icon::USER_FOCUS, alone, "Play alone")
            {
                toggle_solo(st, row.object);
                handled = true;
            }
        }
        Kind::Clip => {
            if can_bake(st, row.object)
                && row_button(
                    ui,
                    k,
                    slot(0),
                    id.with("bake"),
                    icon::DIAMONDS_FOUR,
                    false,
                    "Bake to keys",
                )
            {
                bake(st, row.object);
                handled = true;
            }
        }
        Kind::Baked => {
            let shown = baked_shown(st, row.object);
            let eye = if shown { icon::EYE } else { icon::EYE_SLASH };
            let tip = if shown { "Play the clip" } else { "Play the baked keys" };
            if row_button(ui, k, slot(0), id.with("baked on"), eye, false, tip) {
                edit_baked(st, row.object, |baked| {
                    baked.on = !baked.on;
                    true
                });
                handled = true;
            }
            if row_button(
                ui,
                k,
                slot(1),
                id.with("unbake"),
                icon::TRASH,
                false,
                "Delete baked keys",
            ) {
                edit_baked(st, row.object, |_| false);
                handled = true;
            }
        }
        Kind::Channel if !row.baked() => {
            // The key at the playhead: full with one, hollow without.
            let here = now(st).round() as i32;
            let has = row.marks.iter().any(|(f, _)| *f == here);
            let at = slot(0);
            let mark = ui.interact(at, id.with("key"), Sense::click()).on_hover_text(if has {
                "Delete key"
            } else {
                "Set key"
            });
            let color = if has {
                t.accent
            } else if mark.hovered() {
                t.text_bright
            } else {
                t.border
            };
            let fill = if has { color } else { Color32::TRANSPARENT };
            sheet::diamond(ui.painter(), at.center(), 4.5, fill, color);
            if mark.clicked() {
                if has {
                    let time = crate::keying::now(st);
                    crate::keying::delete_key_at(st, row.object, &row.name, time);
                } else {
                    crate::keying::set_keys(st, row.object, std::slice::from_ref(&row.name));
                }
                handled = true;
            }
        }
        Kind::Voice => handled = voice::row_buttons(ui, k, st, row, rect, id, slot),
        Kind::SoundGroup | Kind::SoundLine => {
            let line = SoundRow::of(row.object);
            let tip = if line.is_some() { "Add at end" } else { "Add sound" };
            if row_button(ui, k, slot(0), id.with("add sound"), icon::PLUS, false, tip) {
                let target = match line {
                    Some(_) => sound::Target::Next,
                    None => sound::Target::At(playhead(st)),
                };
                let ctx = ui.ctx().clone();
                sound::open(st, &ctx, line, target, Pos2::new(rect.right() + 8.0, rect.top()), rect);
                handled = true;
            }
        }
        Kind::Channel | Kind::Sound => {}
        Kind::Layer | Kind::Group => {
            let count: usize = row.marks.iter().map(|(_, names)| names.len()).sum();
            if count > 0 {
                p.text(
                    Pos2::new(rect.right() - 10.0, y),
                    egui::Align2::RIGHT_CENTER,
                    count.to_string(),
                    k.small(),
                    t.text_dim,
                );
            }
        }
    }
    if resp.clicked() && !handled {
        let folds = resp
            .interact_pointer_pos()
            .is_some_and(|at| at.x < rect.left() + 26.0 + row.depth as f32 * 14.0);
        match row.kind {
            Kind::Object if !folds => st.doc.selected = Some(row.object),
            Kind::Channel => choose(st, row.object, &row.name),
            Kind::Clip | Kind::Sound | Kind::Voice => st.doc.selected = Some(row.object),
            Kind::SoundLine => {}
            _ => {
                let fold = row.fold();
                if !st.anim.toggled.remove(&fold) {
                    st.anim.toggled.insert(fold);
                }
            }
        }
    }
    let (object, name) = (row.object, row.name.clone());
    match row.kind {
        Kind::Channel if !row.baked() => resp.context_menu(|ui| {
            if widgets::menu_item(ui, k, icon::DIAMOND, "Set key", "", true) {
                crate::keying::set_keys(st, object, std::slice::from_ref(&name));
                ui.close();
            }
            let pasted = !st.anim.clipboard.is_empty();
            if widgets::menu_item(ui, k, icon::CLIPBOARD, "Paste keys", "", pasted) {
                sheet::paste(st, object, Some(&name));
                ui.close();
            }
            // A bone's or a target's pose, and what hangs from it, onto
            // its twin.
            if rk_chara::channels::Channel::of_key(&name).is_none() && !crate::scene_keys::is_scene_key(&name) {
                let (can, why) = if fk_on(st, object) {
                    (true, "")
                } else {
                    (false, "Forward kinematics is off")
                };
                if widgets::menu_item_why(ui, k, icon::COPY_SIMPLE, "Copy to other side", "", can, why) {
                    choose(st, object, &name);
                    crate::viewport::mirror(st, true);
                    ui.close();
                }
            }
            ui.separator();
            if widgets::menu_item(ui, k, icon::TRASH, "Delete keys", "", true) {
                crate::keying::delete_bone_keys(st, object, &name);
                ui.close();
            }
        }),
        Kind::Object | Kind::Clip => resp.context_menu(|ui| {
            if row.kind == Kind::Clip && place(st).card(object).is_some() {
                // The card open in depth: every bone posed gets a key.
                let bones = crate::keying::posed(st, object);
                if widgets::menu_item(ui, k, icon::DIAMOND, "Set keys", "", !bones.is_empty()) {
                    crate::keying::set_keys(st, object, &bones);
                    ui.close();
                }
            } else if row.kind == Kind::Clip {
                cards::row_items(ui, k, st, object);
                ui.separator();
            }
            if widgets::menu_item(ui, k, icon::DIAMONDS_FOUR, "Bake to keys", "", can_bake(st, object)) {
                bake(st, object);
                ui.close();
            }
            ui.separator();
            if widgets::menu_item(ui, k, icon::TRASH, "Clear keys", "", true) {
                crate::keying::clear_keys(st, object);
                ui.close();
            }
        }),
        Kind::Group | Kind::Layer => {
            let names: BTreeSet<String> = row.marks.iter().flat_map(|(_, n)| n.iter().cloned()).collect();
            let keys: BTreeSet<KeyRef> = row
                .marks
                .iter()
                .flat_map(|(f, n)| n.iter().map(move |name| (object, name.clone(), *f)))
                .collect();
            let names: Vec<String> = names.into_iter().filter(|n| !n.starts_with(BAKED)).collect();
            let any = !names.is_empty();
            let layer = row.kind == Kind::Layer;
            resp.context_menu(|ui| {
                // In a card its Keys row keys every bone posed as well.
                let mut to_key = names.clone();
                if layer && place(st).card(object).is_some() {
                    to_key.extend(crate::keying::posed(st, object));
                    to_key.sort();
                    to_key.dedup();
                }
                if widgets::menu_item(ui, k, icon::DIAMOND, "Set keys", "", !to_key.is_empty()) {
                    crate::keying::set_keys(st, object, &to_key);
                    ui.close();
                }
                if layer {
                    let (can, why) = if fk_on(st, object) {
                        (true, "")
                    } else {
                        (false, "Forward kinematics is off")
                    };
                    if widgets::menu_item_why(ui, k, icon::FLIP_HORIZONTAL, "Mirror pose", "", can, why) {
                        st.doc.selected = Some(object);
                        crate::viewport::mirror(st, false);
                        ui.close();
                    }
                }
                if widgets::menu_item(ui, k, icon::SELECTION_ALL, "Select keys", "", !keys.is_empty()) {
                    st.anim.selected = keys.clone();
                    ui.close();
                }
                ui.separator();
                if widgets::menu_item(ui, k, icon::TRASH, "Delete keys", "", any) {
                    for name in &names {
                        crate::keying::delete_bone_keys(st, object, name);
                    }
                    ui.close();
                }
            })
        }
        Kind::Voice => resp.context_menu(|ui| voice::row_items(ui, k, st, object, rect)),
        // A row adds at the playhead or at its end; the group, the same
        // for each of its rows.
        Kind::SoundGroup | Kind::SoundLine => resp.context_menu(|ui| {
            let at = Pos2::new(rect.right() + 8.0, rect.top());
            match SoundRow::of(object) {
                Some(line) => {
                    sound_add_items(ui, k, st, line, at, rect);
                    ui.separator();
                    sound::row_items(ui, k, st, line);
                }
                None => {
                    for line in SoundRow::ALL {
                        widgets::menu_sub(ui, k, sound::row_glyph(line), line.name(), |ui| {
                            sound_add_items(ui, k, st, line, at, rect);
                        });
                    }
                }
            }
        }),
        Kind::Sound => resp.context_menu(|ui| {
            let off = crate::voices::settings(st, object).sounds_off;
            if widgets::check_item(ui, k, off, "Mute sounds", "").clicked() {
                crate::voices::set_sounds_off(st, object, !off);
                ui.close();
            }
        }),
        Kind::Baked => resp.context_menu(|ui| {
            let shown = baked_shown(st, object);
            let text = if shown { "Play the clip" } else { "Play the baked keys" };
            if widgets::menu_item(ui, k, if shown { icon::EYE_SLASH } else { icon::EYE }, text, "", true) {
                edit_baked(st, object, |baked| {
                    baked.on = !baked.on;
                    true
                });
                ui.close();
            }
            ui.separator();
            if widgets::menu_item(ui, k, icon::TRASH, "Delete baked keys", "", true) {
                edit_baked(st, object, |_| false);
                ui.close();
            }
        }),
        _ => None,
    };
}

/// A sound row's ways to add a sound: at the playhead, or after its last
/// card. `at` and `anchor` place the picker.
fn sound_add_items(ui: &mut Ui, k: &Look, st: &mut State, line: SoundRow, at: Pos2, anchor: Rect) {
    let here = playhead(st);
    for (mark, text, target) in [
        (icon::PLUS, "Add at playhead", sound::Target::At(here)),
        (icon::ARROW_LINE_RIGHT, "Add at end", sound::Target::Next),
    ] {
        if widgets::menu_item(ui, k, mark, text, "", true) {
            let ctx = ui.ctx().clone();
            sound::open(st, &ctx, Some(line), target, at, anchor);
            ui.close();
        }
    }
}

/// What the keys take from the keyboard while the Timeline has the
/// focus: Delete, copy, paste and duplicate act on the
/// selected keys, and Home fits the time. Returns whether the action was
/// taken.
pub fn key_action(st: &mut State, action: crate::keymap::Action) -> bool {
    use crate::keymap::Action as A;
    use crate::panels::Panel;
    if st.focus != Panel::Timeline {
        return false;
    }
    match action {
        A::Delete if !st.anim.cards.is_empty() => {
            cards::delete_selected(st);
            if !st.anim.selected.is_empty() {
                sheet::delete(st);
            }
        }
        A::RippleDelete if !st.anim.cards.is_empty() => cards::ripple_delete_selected(st),
        A::Duplicate if !st.anim.cards.is_empty() => cards::duplicate_selected(st),
        A::Delete if !st.anim.selected.is_empty() => sheet::delete(st),
        A::Copy if !st.anim.selected.is_empty() => sheet::copy(st),
        A::Paste if !st.anim.clipboard.is_empty() => {
            if let Some(id) = st.doc.selected {
                sheet::paste(st, id, None);
            }
        }
        A::Duplicate if !st.anim.selected.is_empty() => {
            sheet::copy(st);
            if let Some(id) = st.doc.selected {
                sheet::paste(st, id, None);
            }
        }
        A::ResetView if st.focus == Panel::Timeline => st.anim.fit = true,
        _ => return false,
    }
    true
}

/// The ··· menu of a character's keys: baked, saved, loaded and cleared;
/// with the bar's tools first while the bar is too narrow for them
/// (`tools`).
pub fn more_menu(ui: &mut Ui, k: &Look, st: &mut State, tools: bool) {
    let character = st
        .doc
        .selection()
        .filter(|o| matches!(o.content, Content::Character { .. }))
        .map(|o| o.id);
    let has_keys = character
        .and_then(|id| st.doc.scene().sequence.track(id))
        .is_some_and(|t| !t.keys.is_empty());
    let saved: Vec<String> = {
        let mut files = Vec::new();
        crate::project::files_below(&st.project.folder(crate::project::ANIMATIONS), &mut files);
        let mut rels: Vec<String> = files
            .iter()
            .filter_map(|f| crate::project::relative_to(&st.project.root, f))
            .filter(|r| crate::sequence::is_keys(r))
            .collect();
        rels.sort_by_key(|r| r.to_lowercase());
        rels
    };
    let more = ui
        .add_enabled_ui(character.is_some() || tools, |ui| {
            widgets::icon_button(ui, k, icon::DOTS_THREE, false)
        })
        .inner;
    egui::Popup::menu(&more)
        .close_behavior(egui::PopupCloseBehavior::CloseOnClickOutside)
        .show(|ui| {
            if tools {
                tool_items(ui, k, st);
                if character.is_some() {
                    ui.separator();
                }
            }
            let Some(id) = character else { return };
            if widgets::menu_item(ui, k, icon::DIAMONDS_FOUR, "Bake to keys", "", can_bake(st, id)) {
                bake(st, id);
                ui.close();
            }
            ui.separator();
            if widgets::menu_item(ui, k, icon::FLOPPY_DISK, "Save as animation", "", has_keys) {
                st.run(crate::state::Command::SaveKeys);
                ui.close();
            }
            widgets::menu_sub(ui, k, icon::FILM_REEL, "Load animation", |ui| {
                if saved.is_empty() {
                    widgets::menu_item(ui, k, icon::FILM_REEL, "No saved animations", "", false);
                }
                for rel in &saved {
                    if widgets::menu_item(ui, k, icon::FILM_REEL, crate::content::stem(rel), "", true) {
                        st.run(crate::state::Command::LoadKeys(rel.clone()));
                        ui.close();
                    }
                }
            });
            ui.separator();
            if widgets::menu_item(ui, k, icon::TRASH, "Clear keys", "", has_keys) {
                crate::keying::clear_keys(st, id);
                ui.close();
            }
        });
}

/// The bar's tools as menu items, for a bar too narrow to hold them: the
/// loop range, a marker, scaling around the playhead, Graph and Focus.
fn tool_items(ui: &mut Ui, k: &Look, st: &mut State) {
    let scene = st.anim.open.is_none();
    let why = "A card is open";
    let ranged = time::range(st).is_some();
    let range = ui
        .add_enabled_ui(scene, |ui| {
            widgets::check_item(ui, k, ranged, "Loop range", "").on_disabled_hover_text(why)
        })
        .inner;
    if range.clicked() {
        let sequence = &st.doc.scene().sequence;
        let last = frame_of(sequence.length, sequence.fps.max(1.0));
        let mut changed = sequence.clone();
        changed.loop_range = if ranged { None } else { Some([0, last]) };
        st.doc.edit_sequence(changed, false);
        ui.close();
    }
    if widgets::menu_item_why(ui, k, icon::FLAG_PENNANT, "Add marker", "", scene, why) {
        let here = now(st).round() as i32;
        time::add_marker(st, here);
    }
    let switches = [
        (st.anim.scale, "Scale around playhead"),
        (st.anim.graph, "Graph"),
        (st.anim.focus, "Focus"),
    ];
    for (n, (on, name)) in switches.into_iter().enumerate() {
        if widgets::check_item(ui, k, on, name, "").clicked() {
            match n {
                0 => st.anim.scale = !on,
                1 => st.anim.graph = !on,
                _ => st.anim.focus = !on,
            }
            ui.close();
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_clip_is_replaced_while_its_baked_keys_are_on() {
        use crate::sequence::{BakedClip, Sequence};
        let mut sequence = Sequence::default();
        let id = ObjectId(7);
        assert!(!clip_replaced(&sequence, id));
        sequence.track_mut(id, "Girl").baked = Some(BakedClip {
            on: true,
            keys: Default::default(),
        });
        assert!(clip_replaced(&sequence, id));
        sequence.track_mut(id, "Girl").baked.as_mut().unwrap().on = false;
        assert!(!clip_replaced(&sequence, id));
    }

    #[test]
    fn a_character_opened_by_her_selection_stays_open() {
        use crate::project::Project;
        use crate::scene::Scene;
        let mut st = State::new(Project::none(), Scene::new());
        let her = st.doc.add_character("Her", "Characters/her.png".into());
        let him = st.doc.add_character("Him", "Characters/him.png".into());
        let mut sequence = st.doc.scene().sequence.clone();
        for (id, name) in [(her, "Her"), (him, "Him")] {
            sequence.put_card(id, name, crate::sequence::Card::keyed(0, 0.0, 1.0, 1.0, "Wave"));
        }
        st.doc.edit_sequence(sequence, false);
        let open = |st: &State, id: ObjectId| {
            rows(st)
                .iter()
                .find(|r| r.kind == Kind::Object && r.object == id)
                .and_then(|r| r.open)
        };
        st.doc.selected = Some(her);
        follow_selection(&mut st);
        assert_eq!(open(&st, her), Some(true));
        // A sound card selected, or nothing: she stays open.
        st.doc.selected = None;
        follow_selection(&mut st);
        assert_eq!(open(&st, her), Some(true));
        // Another selected: both are open.
        st.doc.selected = Some(him);
        follow_selection(&mut st);
        assert_eq!((open(&st, her), open(&st, him)), (Some(true), Some(true)));
        // Folded by hand she stays folded, until she is selected again.
        st.anim.toggled.insert(her.0.to_string());
        follow_selection(&mut st);
        assert_eq!(open(&st, her), Some(false));
        st.doc.selected = Some(her);
        follow_selection(&mut st);
        assert_eq!(open(&st, her), Some(true));
    }

    #[test]
    fn bones_go_to_their_parts() {
        assert_eq!(part("cf_j_neck"), "Head");
        assert_eq!(part("cf_j_arm00_L"), "Arms");
        assert_eq!(part("cf_j_hand_R"), "Arms");
        assert_eq!(part("cf_j_index02_L"), "Hands");
        assert_eq!(part("cf_j_leg01_R"), "Legs");
        assert_eq!(part("cf_j_spine02"), "Torso");
        assert_eq!(part("cf_j_spinesk_00"), "Other");
        assert_eq!(part("cf_d_bust01_L"), "Other");
    }

    #[test]
    fn a_drag_moves_and_scales() {
        let mut drag = Drag {
            kind: DragKind::Move { copy: false },
            from: 10.0,
            to: 14.4,
            pivot: 0.0,
        };
        assert_eq!(drag.moved(30, true), 34.0);
        drag.kind = DragKind::Scale;
        drag.to = 20.0;
        assert_eq!(drag.moved(30, true), 60.0);
    }
}
