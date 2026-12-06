// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A scene's sequence: what changes in it over time, in a file of its own
//! (`.rkseq`, TOML text) beside the scene, which names it. A character's
//! track holds the keys of her pose by hand (`rk_chara::keys`); maps'
//! objects, lights, cameras and effects get tracks of their own later.
//! The game's premade animations stay `.rkanim` files: a sequence keys
//! over them, never in them.
//!
//! What a character plays is cards on her track (`Card`): each puts a
//! clip on a stretch of the scene's time. Every animation is a card; a
//! scene from before cards reads as one card per character over the
//! whole scene (`Scene::adopt_animations`). Cards are Renkatsu's own:
//! CharaStudio holds one animation per character. The game fixes only
//! the time inside a clip (`Motion::normalized`) and that states change
//! by a cut.

use crate::scene::{ClipRef, ObjectId};
use anyhow::{Context, Result};
use rk_chara::keys::Keys;
use rk_chara::voices::Repeat;
use serde::{Deserialize, Serialize};
use std::path::Path;

/// The extension of a sequence file.
pub const EXTENSION: &str = "rkseq";
/// The newest version of the sequence files this build reads, and the
/// one it writes for a sequence with cards. A sequence without cards is
/// written as version 1, which Renkatsu 0.3 and older read.
pub const FORMAT: u32 = 2;
/// The version of the keys files (`KeysFile`) this build writes.
pub const KEYS_FORMAT: u32 = 1;

fn ten() -> f32 {
    10.0
}

fn thirty() -> f32 {
    30.0
}

fn one() -> f32 {
    1.0
}

fn is_zero(value: &f32) -> bool {
    *value == 0.0
}

fn is_false(value: &bool) -> bool {
    !*value
}

fn is_true(value: &bool) -> bool {
    *value
}

/// What a character shows in the gap after a card, until the next one.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum After {
    /// The card's last pose, held.
    #[default]
    Hold,
    /// The character as built, with no animation.
    Rest,
}

impl After {
    fn is_hold(&self) -> bool {
        *self == After::Hold
    }
}

/// The edits made in a card, on the clip's own time (seconds of one pass
/// at the clip's own speed), so that they come round with every pass.
/// The baked clip poses her in the clip's place while it is on; the keys
/// are read and written, and nothing plays them yet.
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
pub struct CardLayer {
    #[serde(default, skip_serializing_if = "Keys::is_empty")]
    pub keys: Keys,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub baked: Option<BakedClip>,
}

/// A clip on a stretch of a character's track.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Card {
    /// Its number, which no other card of the sequence has.
    pub id: u32,
    /// Seconds from the sequence's start, on a frame.
    pub start: f32,
    /// Seconds it lasts on the scene's clock, on a frame.
    pub length: f32,
    /// Where the clip is at the card's start, in passes
    /// (`Animation::start`).
    #[serde(default, skip_serializing_if = "is_zero")]
    pub clip_in: f32,
    /// How fast the clip plays; 1 is its own speed.
    #[serde(default = "one")]
    pub speed: f32,
    #[serde(default, skip_serializing_if = "After::is_hold")]
    pub after: After,
    /// Seconds the pose blends in from what showed before; 0 is a cut,
    /// as the game changes states (`Before`).
    #[serde(default, skip_serializing_if = "is_zero")]
    pub blend_in: f32,
    /// Cards with one group are one position of a pair: they start, last
    /// and play as one.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub group: Option<u32>,
    /// Switched off: skipped, as if it were a gap.
    #[serde(default, skip_serializing_if = "is_false")]
    pub off: bool,
    /// Whether the animation's sound effects are stretched in time to
    /// the card's speed, at their own pitch (`rk_audio::stretch`); off,
    /// they play as recorded, as the game plays them at any speed.
    /// Voices, breathing and the scene's sounds are never stretched.
    #[serde(default = "yes", skip_serializing_if = "is_true")]
    pub sound_follows_speed: bool,
    pub clip: ClipRef,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub layer: Option<CardLayer>,
}

impl Card {
    /// A card of an animation from `start` for `length` seconds.
    pub fn new(id: u32, start: f32, length: f32, animation: crate::scene::Animation) -> Card {
        Card {
            id,
            start,
            length,
            clip_in: animation.start,
            speed: animation.speed,
            after: After::Hold,
            blend_in: 0.0,
            group: None,
            off: false,
            sound_follows_speed: true,
            clip: animation.clip,
            layer: None,
        }
    }

    pub fn end(&self) -> f32 {
        self.start + self.length
    }

    /// The card's clip and how it is played, as one animation.
    pub fn animation(&self) -> crate::scene::Animation {
        crate::scene::Animation {
            clip: self.clip.clone(),
            speed: self.speed,
            start: self.clip_in,
        }
    }

    /// Where the clip is `seconds` into the card, in passes: the game's
    /// normalized time (`Motion::normalized`) from the card's clip-in.
    pub fn normalized(&self, motion: &rk_chara::motion::Motion, seconds: f32) -> f32 {
        motion.normalized(self.clip_in, seconds, self.speed)
    }

    /// The point of a pass that shows `seconds` into the card.
    pub fn phase(&self, motion: &rk_chara::motion::Motion, seconds: f32) -> f32 {
        motion.phase(self.normalized(motion, seconds), self.clip.force_loop)
    }

    /// How many passes of a clip the card holds, where one pass at the
    /// clip's own speed takes `pass` seconds.
    pub fn repeats(&self, pass: f32) -> f32 {
        if pass > 0.0 {
            self.length * self.speed / pass
        } else {
            0.0
        }
    }

    /// The share of the card's own pose `seconds` into it while it blends
    /// in: from 0 at its start to 1 at the blend's end, eased in and out
    /// (smoothstep). 1 with no blend, which is a cut.
    pub fn blend_weight(&self, seconds: f32) -> f32 {
        if self.blend_in <= 0.0 {
            return 1.0;
        }
        let x = (seconds / self.blend_in).clamp(0.0, 1.0);
        x * x * (3.0 - 2.0 * x)
    }

    /// The card's baked clip while it poses her in the clip's place.
    pub fn baked_on(&self) -> Option<&Keys> {
        let baked = self.layer.as_ref()?.baked.as_ref()?;
        baked.on.then_some(&baked.keys)
    }

    /// Nothing but its clip, speed and clip-in is set: what a scene from
    /// before cards says of an animation.
    fn is_bare(&self) -> bool {
        self.after == After::Hold
            && self.blend_in == 0.0
            && self.group.is_none()
            && !self.off
            && self.sound_follows_speed
            && self.layer.is_none()
    }
}

/// What a character's track shows at a time (`Sequence::shown_at`).
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Shown<'a> {
    pub card: &'a Card,
    /// Seconds into the card: the time under it, 0 before the first
    /// card, its length while its last pose is held.
    pub seconds: f32,
}

impl Shown<'_> {
    /// The point of a pass of the card's clip that shows.
    pub fn phase(&self, motion: &rk_chara::motion::Motion) -> f32 {
        self.card.phase(motion, self.seconds)
    }
}

/// What a card blends in from, at a point of its blend: what showed
/// before it, and the share of the card's own pose. Renkatsu's own: the
/// game cuts from one state to the next.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Before<'a> {
    /// The card before at its point: played on where it ends at the
    /// card's start (a clip that plays once holds its end), its last pose
    /// held over a gap. None where the gap left her at rest.
    pub shown: Option<Shown<'a>>,
    pub weight: f32,
}

/// What blends into the card a track shows (`cards` its cards, `shown`
/// what it shows), while it blends in: nothing past the blend, with no
/// blend, and for her first card, which nothing showed before.
pub fn before<'a>(cards: &'a [Card], shown: Shown<'a>, near: f32) -> Option<Before<'a>> {
    let card = shown.card;
    if card.blend_in <= 0.0 || shown.seconds >= card.blend_in || shown.seconds < 0.0 {
        return None;
    }
    let earlier = cards
        .iter()
        .filter(|c| !c.off && c.id != card.id && c.start < card.start);
    let last = earlier.max_by(|a, b| a.start.total_cmp(&b.start))?;
    let shows = if last.end() >= card.start - near {
        Some(Shown {
            card: last,
            seconds: card.start - last.start + shown.seconds,
        })
    } else if last.after == After::Hold {
        Some(Shown {
            card: last,
            seconds: last.length,
        })
    } else {
        None
    };
    Some(Before {
        shown: shows,
        weight: card.blend_weight(shown.seconds),
    })
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Sequence {
    pub format: u32,
    /// Seconds it lasts.
    #[serde(default = "ten")]
    pub length: f32,
    /// Frames a second, which keys are set on.
    #[serde(default = "thirty")]
    pub fps: f32,
    /// The frames playing stays between, when it loops a part.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub loop_range: Option<[i32; 2]>,
    #[serde(default, rename = "track", skip_serializing_if = "Vec::is_empty")]
    pub tracks: Vec<Track>,
    /// Named frames, in order.
    #[serde(default, rename = "marker", skip_serializing_if = "Vec::is_empty")]
    pub markers: Vec<Marker>,
}

/// A named frame of the sequence.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Marker {
    pub frame: i32,
    pub name: String,
}

fn yes() -> bool {
    true
}

/// A character's premade clip sampled into keys of its own: while `on`
/// they pose her in the clip's place, each an edit over the bones as
/// loaded, and the keys by hand go over them as they go over the clip.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct BakedClip {
    #[serde(default = "yes")]
    pub on: bool,
    #[serde(default)]
    pub keys: Keys,
}

/// The prefix of a baked bone's name where the two layers' keys are
/// told apart by name: `baked/cf_j_neck`.
pub const BAKED: &str = "baked/";

/// The keys of one object of the scene.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Track {
    pub object: ObjectId,
    /// Its name when the track was made, for whoever reads the file.
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub name: String,
    /// What the character plays, in time order, never two at a time.
    #[serde(default, rename = "card", skip_serializing_if = "Vec::is_empty")]
    pub cards: Vec<Card>,
    #[serde(default)]
    pub keys: Keys,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub baked: Option<BakedClip>,
    /// The lines the character says, in time order: each plays through
    /// her voice when playback reaches it.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub voice: Vec<VoiceKey>,
    /// How the lines come round again (`rk_studio::voices::repeats`).
    #[serde(default, skip_serializing_if = "is_off")]
    pub voice_repeat: Repeat,
}

fn is_off(repeat: &Repeat) -> bool {
    *repeat == Repeat::None
}

/// The name voice keys go by among a track's keys, where the Timeline
/// works on keys by name.
pub const VOICE: &str = "voice";

/// A line said at a time: a clip of CharaStudio's voice library.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct VoiceKey {
    /// Seconds from the sequence's start, on a frame.
    pub time: f32,
    pub bundle: String,
    pub clip: String,
}

impl VoiceKey {
    pub fn clip_ref(&self) -> rk_chara::sound_cues::ClipRef {
        rk_chara::sound_cues::ClipRef {
            bundle: self.bundle.clone(),
            name: self.clip.clone(),
        }
    }
}

impl Track {
    /// The keys a name is of: the baked clip's for `baked/BONE`, else the
    /// keys by hand, with the name as the keys know it.
    pub fn list(&self, name: &str) -> Option<&Vec<rk_chara::keys::Key>> {
        match name.strip_prefix(BAKED) {
            Some(bone) => self.baked.as_ref()?.keys.get(bone),
            None => self.keys.get(name),
        }
    }

    /// As `list`, to change the keys; a name without keys gets a list.
    pub fn list_mut(&mut self, name: &str) -> Option<&mut Vec<rk_chara::keys::Key>> {
        match name.strip_prefix(BAKED) {
            Some(bone) => Some(self.baked.as_mut()?.keys.entry(bone.to_owned()).or_default()),
            None => Some(self.keys.entry(name.to_owned()).or_default()),
        }
    }

    /// Puts a line on a frame, over any line there, in time order.
    pub fn put_voice(&mut self, mut key: VoiceKey, frame: i32, fps: f32) {
        let fps = fps.max(1.0);
        key.time = frame as f32 / fps;
        self.voice.retain(|k| (k.time * fps).round() as i32 != frame);
        let at = self.voice.partition_point(|k| k.time < key.time);
        self.voice.insert(at, key);
    }

    /// The baked clip's keys while they pose the character.
    pub fn baked_on(&self) -> Option<&Keys> {
        self.baked.as_ref().filter(|b| b.on).map(|b| &b.keys)
    }

    /// Whether the track holds nothing but cards.
    fn only_cards(&self) -> bool {
        self.keys.is_empty() && self.baked.is_none() && self.voice.is_empty() && is_off(&self.voice_repeat)
    }

    /// The one card of a track that plays one animation over a whole
    /// sequence of `length` seconds and says nothing else of it: what a
    /// scene from before cards holds.
    pub fn spanning(&self, length: f32, near: f32) -> Option<&Card> {
        match &self.cards[..] {
            [card] if card.is_bare() && card.start.abs() <= near && card.end() >= length - near => Some(card),
            _ => None,
        }
    }
}

impl Default for Sequence {
    fn default() -> Sequence {
        Sequence {
            format: FORMAT,
            length: ten(),
            fps: thirty(),
            loop_range: None,
            tracks: Vec::new(),
            markers: Vec::new(),
        }
    }
}

impl Sequence {
    /// The track of an object, when it has one.
    pub fn track(&self, object: ObjectId) -> Option<&Track> {
        self.tracks.iter().find(|t| t.object == object)
    }

    /// The track of an object, made when it has none yet.
    pub fn track_mut(&mut self, object: ObjectId, name: &str) -> &mut Track {
        let at = match self.tracks.iter().position(|t| t.object == object) {
            Some(at) => at,
            None => {
                self.tracks.push(Track {
                    object,
                    name: name.to_owned(),
                    cards: Vec::new(),
                    keys: Keys::new(),
                    baked: None,
                    voice: Vec::new(),
                    voice_repeat: Repeat::None,
                });
                self.tracks.len() - 1
            }
        };
        &mut self.tracks[at]
    }

    /// The cards of an object, in time order.
    pub fn cards(&self, object: ObjectId) -> &[Card] {
        self.track(object).map_or(&[], |t| &t.cards)
    }

    /// A number no card has yet.
    pub fn free_card_id(&self) -> u32 {
        let used = self.tracks.iter().flat_map(|t| &t.cards).map(|c| c.id).max();
        used.map_or(1, |id| id + 1)
    }

    /// The card by its number, and whose it is.
    pub fn card(&self, id: u32) -> Option<(ObjectId, &Card)> {
        self.tracks
            .iter()
            .find_map(|t| t.cards.iter().find(|c| c.id == id).map(|c| (t.object, c)))
    }

    fn card_mut(&mut self, id: u32) -> Option<&mut Card> {
        self.tracks.iter_mut().flat_map(|t| &mut t.cards).find(|c| c.id == id)
    }

    /// The numbers of the cards that go with a card: its group's, or its
    /// own alone.
    pub fn with_group(&self, id: u32) -> Vec<u32> {
        let Some(group) = self.card(id).and_then(|(_, c)| c.group) else {
            return vec![id];
        };
        let cards = self.tracks.iter().flat_map(|t| &t.cards);
        cards.filter(|c| c.group == Some(group)).map(|c| c.id).collect()
    }

    /// Whether a card of a sequence reaches its end. Such a card plays on
    /// past the end, where the clock of a scene with nothing but whole
    /// animations runs on (`timed`).
    fn reaches_end(&self, card: &Card) -> bool {
        card.end() >= self.length - self.near()
    }

    /// The card under a time on an object's track: the one that started
    /// at or before it and has not ended. A card switched off is a gap.
    pub fn card_at(&self, object: ObjectId, t: f32) -> Option<&Card> {
        let cards = self.cards(object).iter().filter(|c| !c.off);
        cards
            .filter(|c| c.start <= t && (t < c.end() || self.reaches_end(c)))
            .max_by(|a, b| a.start.total_cmp(&b.start))
    }

    /// What an object's track shows at a time. Under a card, the card.
    /// In the gap after a card, its last pose held, or nothing where the
    /// card leaves the character at rest. Before the first card, the
    /// first card at its start. Nothing for a track without cards.
    pub fn shown_at(&self, object: ObjectId, t: f32) -> Option<Shown<'_>> {
        if let Some(card) = self.card_at(object, t) {
            return Some(Shown {
                card,
                seconds: t - card.start,
            });
        }
        let on = || self.cards(object).iter().filter(|c| !c.off);
        let left = on().filter(|c| c.start <= t).max_by(|a, b| a.start.total_cmp(&b.start));
        match left {
            Some(card) if card.after == After::Hold => Some(Shown {
                card,
                seconds: card.length,
            }),
            Some(_) => None,
            None => {
                let first = on().min_by(|a, b| a.start.total_cmp(&b.start))?;
                Some(Shown {
                    card: first,
                    seconds: 0.0,
                })
            }
        }
    }

    /// The card Properties shows for an object at a time: the one under
    /// it, else her first.
    pub fn card_for(&self, object: ObjectId, t: f32) -> Option<&Card> {
        self.card_at(object, t).or_else(|| self.cards(object).first())
    }

    /// Whether the sequence times anything: keys, lines, a baked clip, or
    /// cards other than one whole animation per character. The clock of a
    /// scene that times nothing runs on past its end, as it did before
    /// cards.
    pub fn timed(&self) -> bool {
        let near = self.near();
        self.tracks
            .iter()
            .any(|t| !t.only_cards() || (!t.cards.is_empty() && t.spanning(self.length, near).is_none()))
    }

    /// Puts a card on an object's track and returns its number. The cards
    /// it overlaps make room (`tidy`).
    pub fn put_card(&mut self, object: ObjectId, name: &str, mut card: Card) -> u32 {
        if card.id == 0 || self.card(card.id).is_some() {
            card.id = self.free_card_id();
        }
        let id = card.id;
        // Last among the cards that start with it, so that it is the one
        // that stays.
        self.track_mut(object, name).cards.push(card);
        self.tidy();
        id
    }

    /// Sets what an object plays at a time: the card under it, else its
    /// first, takes the animation, and an object without cards gets one
    /// over the whole sequence. None takes that card away.
    pub fn set_animation(&mut self, object: ObjectId, name: &str, t: f32, animation: Option<crate::scene::Animation>) {
        let card = self.card_for(object, t).map(|c| (c.id, c.speed));
        match (card, animation) {
            (Some((card, _)), None) => self.remove_card(card),
            (None, None) => {}
            (None, Some(animation)) => {
                self.put_card(object, name, Card::new(0, 0.0, self.length, animation));
            }
            (Some((card, speed)), Some(animation)) => {
                if animation.speed != speed {
                    self.set_speed(card, animation.speed);
                }
                if let Some(card) = self.card_mut(card) {
                    card.clip = animation.clip;
                    card.clip_in = animation.start;
                }
            }
        }
    }

    /// Takes a card, and its group's, off the sequence.
    pub fn remove_card(&mut self, id: u32) {
        let gone = self.with_group(id);
        for track in &mut self.tracks {
            track.cards.retain(|c| !gone.contains(&c.id));
        }
        self.tidy();
    }

    /// Sets the speed of a card and its group's. The passes it holds
    /// stay, so its length changes with the speed; it ends at the latest
    /// where the next card starts. A card that is its track's one whole
    /// animation keeps the whole scene.
    pub fn set_speed(&mut self, id: u32, speed: f32) {
        let (near, length) = (self.near(), self.length);
        let fps = self.fps.max(1.0);
        let ids = self.with_group(id);
        for track in &mut self.tracks {
            let whole = track.spanning(length, near).is_some();
            for card in track.cards.iter_mut().filter(|c| ids.contains(&c.id)) {
                if !whole && speed > 0.0 && card.speed > 0.0 {
                    let kept = card.length * card.speed / speed;
                    card.length = (kept * fps).round().max(1.0) / fps;
                }
                card.speed = speed;
            }
        }
        self.tidy();
    }

    /// Sets how many passes a card and its group's hold, which sets their
    /// length: `pass` is the seconds one pass takes at the clip's own
    /// speed.
    pub fn set_repeats(&mut self, id: u32, repeats: f32, pass: f32) {
        let fps = self.fps.max(1.0);
        for id in self.with_group(id) {
            if let Some(card) = self.card_mut(id) {
                if card.speed > 0.0 && pass > 0.0 && repeats > 0.0 {
                    card.length = (repeats * pass / card.speed * fps).round().max(1.0) / fps;
                }
            }
        }
        self.tidy();
    }

    /// Sets how long the sequence lasts. A character's one whole
    /// animation stays over the whole scene.
    pub fn set_length(&mut self, length: f32) {
        let near = self.near();
        let was = self.length;
        for track in &mut self.tracks {
            if track.spanning(was, near).is_some() {
                track.cards[0].length = length - track.cards[0].start;
            }
        }
        self.length = length;
    }

    /// Puts the cards in order: every card its own number, a group's
    /// cards at one start, length, clip-in and speed (its lowest
    /// number's), each track's by their starts with none over the next
    /// (a card ends where the next one starts, and goes when nothing of
    /// it is left). Drops the tracks left without cards or keys.
    pub fn tidy(&mut self) {
        let frame = 1.0 / self.fps.max(1.0);
        let mut seen: Vec<u32> = Vec::new();
        let mut free = self.free_card_id();
        for card in self.tracks.iter_mut().flat_map(|t| &mut t.cards) {
            if card.id == 0 || seen.contains(&card.id) {
                card.id = free;
                free += 1;
            }
            seen.push(card.id);
        }
        let mut leads: Vec<(u32, Card)> = Vec::new();
        for card in self.tracks.iter().flat_map(|t| &t.cards) {
            let Some(group) = card.group else { continue };
            match leads.iter_mut().find(|(g, _)| *g == group) {
                Some((_, lead)) if lead.id > card.id => *lead = card.clone(),
                Some(_) => {}
                None => leads.push((group, card.clone())),
            }
        }
        for track in &mut self.tracks {
            for card in &mut track.cards {
                let lead = leads.iter().find(|(g, _)| Some(*g) == card.group);
                if let Some((_, lead)) = lead {
                    card.start = lead.start;
                    card.length = lead.length;
                    card.clip_in = lead.clip_in;
                    card.speed = lead.speed;
                    card.off = lead.off;
                }
            }
            track.cards.sort_by(|a, b| a.start.total_cmp(&b.start));
            for at in 0..track.cards.len().saturating_sub(1) {
                let next = track.cards[at + 1].start;
                let card = &mut track.cards[at];
                card.length = card.length.min(next - card.start);
            }
            track.cards.retain(|c| c.length >= frame * 0.5);
            track.keys.retain(|_, list| !list.is_empty());
            if let Some(baked) = &mut track.baked {
                baked.keys.retain(|_, list| !list.is_empty());
            }
        }
        self.tracks.retain(|t| !t.only_cards() || !t.cards.is_empty());
    }

    /// The sequence as it is written: version 1 without cards, so that
    /// an older Renkatsu still reads it.
    fn written(&self) -> Sequence {
        let cards = self.tracks.iter().any(|t| !t.cards.is_empty());
        Sequence {
            format: if cards { FORMAT } else { 1 },
            ..self.clone()
        }
    }

    /// `seconds` on the nearest frame, within the sequence.
    pub fn snap(&self, seconds: f32) -> f32 {
        let fps = self.fps.max(1.0);
        ((seconds * fps).round() / fps).clamp(0.0, self.length.max(0.0))
    }

    /// Half a frame: keys closer than this are at the same time.
    pub fn near(&self) -> f32 {
        0.5 / self.fps.max(1.0)
    }

    pub fn read(path: &Path) -> Result<Sequence> {
        let text = std::fs::read_to_string(path).with_context(|| format!("reading {}", path.display()))?;
        let sequence: Sequence = toml::from_str(&text).with_context(|| format!("reading {}", path.display()))?;
        anyhow::ensure!(
            sequence.format <= FORMAT,
            "{} was saved by a newer Renkatsu",
            path.display()
        );
        Ok(Sequence {
            format: FORMAT,
            ..sequence
        })
    }

    pub fn write(&self, path: &Path) -> Result<()> {
        let text = toml::to_string_pretty(&self.written()).context("writing the sequence")?;
        std::fs::write(path, text).with_context(|| format!("writing {}", path.display()))
    }
}

/// The extension of a character's keys saved as an animation of the
/// project, to give to any character.
pub const KEYS_EXTENSION: &str = "rkkeys";

/// A character's keys as a file of their own, in the project's
/// Animations folder beside the game's premade animations.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct KeysFile {
    pub format: u32,
    #[serde(default = "ten")]
    pub length: f32,
    #[serde(default = "thirty")]
    pub fps: f32,
    #[serde(default)]
    pub keys: Keys,
}

impl KeysFile {
    pub fn read(path: &Path) -> Result<KeysFile> {
        let text = std::fs::read_to_string(path).with_context(|| format!("reading {}", path.display()))?;
        let file: KeysFile = toml::from_str(&text).with_context(|| format!("reading {}", path.display()))?;
        anyhow::ensure!(
            file.format <= KEYS_FORMAT,
            "{} was saved by a newer Renkatsu",
            path.display()
        );
        Ok(file)
    }

    pub fn write(&self, path: &Path) -> Result<()> {
        let text = toml::to_string_pretty(self).context("writing the keys")?;
        std::fs::write(path, text).with_context(|| format!("writing {}", path.display()))
    }
}

/// Whether a file of the project is a character's keys.
pub fn is_keys(rel: &str) -> bool {
    rel.to_lowercase().ends_with(&format!(".{KEYS_EXTENSION}"))
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_chara::pose::BoneEdit;

    #[test]
    fn a_sequence_is_written_and_read_back() {
        let mut s = Sequence::default();
        let edit = BoneEdit {
            rot: glam::Quat::from_rotation_x(0.5),
            ..BoneEdit::default()
        };
        let near = s.near();
        rk_chara::keys::set(
            &mut s.track_mut(ObjectId(7), "Renkatsu-Chan").keys,
            "cf_j_neck",
            1.0,
            edit,
            near,
        );
        s.track_mut(ObjectId(9), "Nobody");
        s.tidy();
        assert_eq!(s.tracks.len(), 1, "a track without keys goes");
        let dir = std::env::temp_dir().join(format!("renkatsu-sequence-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("Main.rkseq");
        s.write(&path).unwrap();
        assert_eq!(Sequence::read(&path).unwrap(), s);
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// A sequence as Renkatsu 0.3.0 wrote it, before the eases grew and
    /// the markers, the loop range and the baked clip came.
    const OLD: &str = r#"format = 1
length = 4.0
fps = 30.0

[[track]]
object = 75
name = "Rinka"

[track.keys]
cf_j_arm00_L = [{ time = 1.0, rot = [0.0, 0.0, 0.1736, 0.9848] }, { time = 3.0, rot = [0.0, 0.0, -0.1736, 0.9848], ease = "linear" }]
cf_j_neck = [{ time = 0.0 }, { time = 2.0, rot = [0.0, 0.2588, 0.0, 0.9659], ease = "step" }, { time = 4.0, pos = [0.0, 0.1, 0.0] }]
"#;

    #[test]
    fn an_older_sequence_reads_as_it_was_and_is_written_the_same() {
        use rk_chara::keys::{Ease, Key};
        let read: Sequence = toml::from_str(OLD).unwrap();
        assert_eq!((read.format, read.length, read.fps), (1, 4.0, 30.0));
        assert_eq!((read.loop_range, read.markers.len()), (None, 0));
        let track = &read.tracks[0];
        assert_eq!((track.object, track.name.as_str()), (ObjectId(75), "Rinka"));
        assert!(track.baked.is_none());
        let turned = |x, y, z, w| BoneEdit {
            rot: glam::Quat::from_xyzw(x, y, z, w),
            ..BoneEdit::default()
        };
        let key = |time, edit, ease| Key {
            time,
            edit,
            ease,
            handles: None,
        };
        assert_eq!(
            track.keys["cf_j_arm00_L"],
            [
                key(1.0, turned(0.0, 0.0, 0.1736, 0.9848), Ease::Smooth),
                key(3.0, turned(0.0, 0.0, -0.1736, 0.9848), Ease::Linear),
            ]
        );
        let lifted = BoneEdit {
            pos: glam::Vec3::new(0.0, 0.1, 0.0),
            ..BoneEdit::default()
        };
        assert_eq!(
            track.keys["cf_j_neck"],
            [
                key(0.0, BoneEdit::default(), Ease::Smooth),
                key(2.0, turned(0.0, 0.2588, 0.0, 0.9659), Ease::Step),
                key(4.0, lifted, Ease::Smooth),
            ]
        );
        // Written again it says nothing an older Renkatsu would not know.
        let written = toml::to_string_pretty(&read).unwrap();
        for new in ["handles", "marker", "loop_range", "baked", "ease_in", "bezier"] {
            assert!(!written.contains(new), "{new} in {written}");
        }
        assert_eq!(toml::from_str::<Sequence>(&written).unwrap(), read);
    }

    #[test]
    fn the_new_eases_handles_markers_range_and_baked_clip_come_back() {
        use rk_chara::keys::{Ease, Key};
        let mut s = Sequence {
            length: 4.0,
            loop_range: Some([15, 105]),
            ..Sequence::default()
        };
        s.markers.push(Marker {
            frame: 30,
            name: "Lean".to_owned(),
        });
        let turn = BoneEdit {
            rot: glam::Quat::from_rotation_y(0.4),
            ..BoneEdit::default()
        };
        let track = s.track_mut(ObjectId(7), "Rinka");
        track.keys.insert(
            "cf_j_head".to_owned(),
            [Ease::EaseIn, Ease::EaseOut, Ease::Bezier, Ease::Bezier]
                .into_iter()
                .enumerate()
                .map(|(i, ease)| Key {
                    time: i as f32,
                    edit: turn,
                    ease,
                    handles: (i == 3).then_some([0.2, 0.0, 0.5, 1.4]),
                })
                .collect(),
        );
        track.baked = Some(BakedClip {
            on: false,
            keys: Keys::from([("cf_j_hips".to_owned(), vec![Key::new(0.0, turn)])]),
        });
        let written = toml::to_string_pretty(&s).unwrap();
        for new in [
            "ease_in",
            "ease_out",
            "bezier",
            "handles",
            "loop_range",
            "Lean",
            "baked",
        ] {
            assert!(written.contains(new), "{new} not in {written}");
        }
        let read: Sequence = toml::from_str(&written).unwrap();
        assert_eq!(read, s);
        assert_eq!(read.tracks[0].list("baked/cf_j_hips").map(Vec::len), Some(1));
        assert!(read.tracks[0].baked_on().is_none(), "switched off");
        // A track left with only its baked clip stays.
        let mut only = read.clone();
        only.tracks[0].keys.clear();
        only.tidy();
        assert_eq!(only.tracks.len(), 1);
    }

    fn clip(name: &str) -> ClipRef {
        let mut animation = crate::scene::Animation::maker_pose();
        animation.name = name.to_owned();
        animation.state = name.to_owned();
        animation.clip
    }

    fn card(start: f32, length: f32, name: &str) -> Card {
        Card::new(0, start, length, clip(name).into())
    }

    /// A motion of one empty clip `seconds` long.
    fn motion(seconds: f32, loops: bool) -> rk_chara::motion::Motion {
        use rk_unityfs::animation::AnimationClip;
        let clip = AnimationClip::from_parts(Vec::new(), Vec::new(), (30.0, Vec::new()), Vec::new(), seconds, loops);
        rk_chara::motion::Motion::single(clip)
    }

    const HER: ObjectId = ObjectId(7);
    const HIM: ObjectId = ObjectId(8);

    /// Stand from 1 s to 3 s, a gap, Walk from 4 s to 6 s, a gap to the
    /// end at 10 s.
    fn two_cards() -> (Sequence, u32, u32) {
        let mut s = Sequence::default();
        let stand = s.put_card(HER, "Her", card(1.0, 2.0, "Stand"));
        let walk = s.put_card(HER, "Her", card(4.0, 2.0, "Walk"));
        (s, stand, walk)
    }

    #[test]
    fn the_card_under_a_time_is_the_one_that_started_and_has_not_ended() {
        let (mut s, stand, walk) = two_cards();
        let at = |s: &Sequence, t: f32| s.card_at(HER, t).map(|c| c.id);
        assert_eq!(at(&s, 0.5), None, "before the first");
        assert_eq!(at(&s, 1.0), Some(stand), "its start is its own");
        assert_eq!(at(&s, 2.9), Some(stand));
        assert_eq!(at(&s, 3.0), None, "its end is not");
        assert_eq!(at(&s, 4.0), Some(walk));
        assert_eq!(at(&s, 6.5), None);
        assert_eq!(s.card_at(HIM, 2.0), None, "a track without cards");
        // Two cards that touch: the cut belongs to the later one.
        let run = s.put_card(HER, "Her", card(3.0, 1.0, "Run"));
        assert_eq!(at(&s, 3.0), Some(run));
        assert_eq!(at(&s, 4.0), Some(walk));
        // A card switched off is a gap.
        s.tracks[0].cards[1].off = true;
        assert_eq!(at(&s, 3.5), None);
        // Properties shows the card under the time, else the first.
        assert_eq!(s.card_for(HER, 5.0).map(|c| c.id), Some(walk));
        assert_eq!(s.card_for(HER, 9.0).map(|c| c.id), Some(stand));
        assert_eq!(s.card_for(HIM, 9.0), None);
    }

    #[test]
    fn a_gap_holds_the_card_before_it_or_rests() {
        let (mut s, stand, walk) = two_cards();
        let shown = |s: &Sequence, t: f32| s.shown_at(HER, t).map(|at| (at.card.id, at.seconds));
        // Before the first card: the first card at its start.
        assert_eq!(shown(&s, 0.25), Some((stand, 0.0)));
        assert_eq!(shown(&s, 1.5), Some((stand, 0.5)));
        // The gap holds the end of the card on its left, at every time.
        assert_eq!(shown(&s, 3.0), Some((stand, 2.0)));
        assert_eq!(shown(&s, 3.9), Some((stand, 2.0)));
        assert_eq!(shown(&s, 8.0), Some((walk, 2.0)));
        // The pose held is the one the card ended on.
        let m = motion(1.5, true);
        let held = s.shown_at(HER, 3.5).unwrap().phase(&m);
        let end = s.card(stand).unwrap().1.phase(&m, 2.0);
        assert_eq!(held, end);
        assert!((held - (2.0f32 / 1.5).rem_euclid(1.0)).abs() < 1e-6);
        // A card that leaves her at rest shows nothing after it.
        s.card_mut(stand).unwrap().after = After::Rest;
        assert_eq!(shown(&s, 3.5), None);
        assert_eq!(shown(&s, 4.5), Some((walk, 0.5)));
        // A card switched off is skipped: the gap is the one before's.
        s.card_mut(stand).unwrap().after = After::Hold;
        s.card_mut(walk).unwrap().off = true;
        assert_eq!(shown(&s, 5.0), Some((stand, 2.0)));
        assert_eq!(s.shown_at(HIM, 1.0), None);
    }

    #[test]
    fn the_phase_under_a_card_is_the_games_time_from_the_cards_start() {
        let (mut s, stand, walk) = two_cards();
        {
            let c = s.card_mut(walk).unwrap();
            c.clip_in = 0.25;
            c.speed = 2.0;
        }
        let loops = motion(1.5, true);
        let once = motion(1.5, false);
        let phase = |s: &Sequence, t: f32, m: &rk_chara::motion::Motion| s.shown_at(HER, t).unwrap().phase(m);
        // At a card's start the clip is at its clip-in.
        assert_eq!(phase(&s, 1.0, &loops), 0.0);
        assert_eq!(phase(&s, 4.0, &loops), 0.25);
        // Inside: Motion::normalized with the card's start as the origin.
        for t in [4.0, 4.3, 5.0, 5.999] {
            let n = loops.normalized(0.25, t - 4.0, 2.0);
            assert_eq!(phase(&s, t, &loops), loops.phase(n, false), "at {t}");
            assert!((n - (0.25 + (t - 4.0) * 2.0 / 1.5)).abs() < 1e-5);
        }
        // Just before a card's end, and the cut to the next card.
        let run = s.put_card(HER, "Her", card(3.0, 1.0, "Run"));
        let before = phase(&s, 2.999, &loops);
        assert!((before - (1.999f32 / 1.5).rem_euclid(1.0)).abs() < 1e-5);
        assert_eq!(s.shown_at(HER, 3.0).map(|a| (a.card.id, a.seconds)), Some((run, 0.0)));
        assert_eq!(phase(&s, 3.0, &loops), 0.0);
        // A clip that does not loop holds its end, or starts over when
        // the card says so.
        assert_eq!(phase(&s, 2.9, &once), 1.0);
        s.card_mut(stand).unwrap().clip.force_loop = true;
        assert!((phase(&s, 2.9, &once) - (1.9f32 / 1.5).rem_euclid(1.0)).abs() < 1e-5);
        // The same time gives the same phase whatever was asked before.
        let first = phase(&s, 5.25, &loops);
        let _ = phase(&s, 1.25, &loops);
        assert_eq!(phase(&s, 5.25, &loops), first);
    }

    #[test]
    fn a_card_blends_in_from_what_showed_before() {
        let mut s = Sequence {
            length: 10.0,
            ..Sequence::default()
        };
        let first = s.put_card(
            ObjectId(7),
            "Her",
            Card::new(0, 0.0, 2.0, crate::scene::Animation::maker_pose()),
        );
        let mut card = Card::new(0, 2.0, 3.0, crate::scene::Animation::maker_pose());
        card.blend_in = 1.0;
        let second = s.put_card(ObjectId(7), "Her", card);
        let cards = s.cards(ObjectId(7));
        let shown = |seconds: f32| Shown {
            card: s.card(second).unwrap().1,
            seconds,
        };
        // Smoothstep: none of the new pose at the start, half at the middle,
        // all at the end, and nothing blends after.
        let at = |seconds: f32| before(cards, shown(seconds), 1e-3);
        assert_eq!(at(0.0).unwrap().weight, 0.0);
        assert!((at(0.5).unwrap().weight - 0.5).abs() < 1e-6);
        assert!((at(0.25).unwrap().weight - 0.15625).abs() < 1e-6);
        assert!(at(1.0).is_none());
        // From the card before, played on past its end.
        let from = at(0.5).unwrap().shown.unwrap();
        assert_eq!((from.card.id, from.seconds), (first, 2.5));
        // No blend is a cut, and the first card has nothing before it.
        let mut cut = s.card(second).unwrap().1.clone();
        cut.blend_in = 0.0;
        assert_eq!(cut.blend_weight(0.0), 1.0);
        let cut_shown = Shown {
            card: &cut,
            seconds: 0.0,
        };
        assert!(before(cards, cut_shown, 1e-3).is_none());
        let mut lead = s.card(first).unwrap().1.clone();
        lead.blend_in = 1.0;
        let lead_shown = Shown {
            card: &lead,
            seconds: 0.2,
        };
        assert!(before(cards, lead_shown, 1e-3).is_none());
        // Over a gap: the last pose held, or the character at rest.
        let mut gap = s.clone();
        crate::timeline::card_edit::move_to(&mut gap, second, 4.0);
        let cards = gap.cards(ObjectId(7));
        let after_gap = Shown {
            card: gap.card(second).unwrap().1,
            seconds: 0.5,
        };
        let held = before(cards, after_gap, 1e-3).unwrap().shown.unwrap();
        assert_eq!((held.card.id, held.seconds), (first, 2.0));
        for c in gap.tracks.iter_mut().flat_map(|t| &mut t.cards) {
            if c.id == first {
                c.after = After::Rest;
            }
        }
        let cards = gap.cards(ObjectId(7));
        let after_gap = Shown {
            card: gap.card(second).unwrap().1,
            seconds: 0.5,
        };
        assert_eq!(before(cards, after_gap, 1e-3).unwrap().shown, None);
    }

    #[test]
    fn the_cards_of_a_group_stay_in_step() {
        let mut s = Sequence::default();
        let mut hers = card(2.0, 4.0, "Her half");
        hers.group = Some(1);
        hers.clip_in = 0.5;
        hers.speed = 1.5;
        // His card comes in out of step.
        let mut his = card(2.5, 3.0, "His half");
        his.group = Some(1);
        let hers = s.put_card(HER, "Her", hers);
        let his = s.put_card(HIM, "Him", his);
        assert_eq!(s.with_group(his), [hers, his]);
        let m = motion(2.0 / 3.0, true);
        let together = |s: &Sequence| {
            for t in [0.0, 2.0, 2.4, 3.7, 5.99, 6.0, 9.0] {
                let (a, b) = (s.shown_at(HER, t).unwrap(), s.shown_at(HIM, t).unwrap());
                assert_eq!(a.seconds, b.seconds, "at {t}");
                assert_eq!(a.phase(&m), b.phase(&m), "at {t}");
            }
        };
        together(&s);
        assert_eq!(s.card(his).unwrap().1.start, 2.0);
        // A change to one is a change to both.
        s.set_speed(his, 3.0);
        together(&s);
        assert_eq!(s.card(hers).unwrap().1.speed, 3.0);
        assert_eq!(
            s.card(hers).unwrap().1.length,
            2.0,
            "the same passes at twice the speed"
        );
        s.set_repeats(hers, 3.0, 2.0 / 3.0);
        together(&s);
        // Taking one away takes the other.
        s.remove_card(hers);
        assert!(s.tracks.is_empty());
    }

    #[test]
    fn cards_never_overlap_and_keep_their_numbers() {
        let (mut s, stand, walk) = two_cards();
        // A card put over the end of one and the start of the next: the
        // one before ends where it starts, the later one stays whole.
        let run = s.put_card(HER, "Her", card(2.0, 2.5, "Run"));
        let cards: Vec<(u32, f32, f32)> = s.cards(HER).iter().map(|c| (c.id, c.start, c.length)).collect();
        assert_eq!(cards, [(stand, 1.0, 1.0), (run, 2.0, 2.0), (walk, 4.0, 2.0)]);
        assert!(stand != walk && walk != run && stand != run);
        // A card put where another starts takes its place.
        let sit = s.put_card(HER, "Her", card(2.0, 1.0, "Sit"));
        let ids: Vec<u32> = s.cards(HER).iter().map(|c| c.id).collect();
        assert_eq!(ids, [stand, sit, walk]);
        // Read with two cards of one number, the second gets a new one.
        s.tracks[0].cards[1].id = stand;
        s.tidy();
        let ids: Vec<u32> = s.cards(HER).iter().map(|c| c.id).collect();
        assert_eq!(ids[0], stand);
        assert!(ids[1] != stand && ids[1] != walk);
        // A track left with nothing goes.
        for id in ids {
            s.remove_card(id);
        }
        assert!(s.tracks.is_empty());
    }

    #[test]
    fn repeats_set_the_length_and_stay_when_the_speed_changes() {
        let (mut s, stand, walk) = two_cards();
        let pass = 0.5;
        assert_eq!(s.card(stand).unwrap().1.repeats(pass), 4.0);
        s.set_repeats(stand, 2.0, pass);
        assert_eq!(s.card(stand).unwrap().1.length, 1.0);
        // Half the speed: the same two passes take twice as long.
        s.set_speed(stand, 0.5);
        let c = s.card(stand).unwrap().1;
        assert_eq!((c.length, c.repeats(pass)), (2.0, 2.0));
        // Lengths land on frames.
        s.set_repeats(stand, 1.0, 0.71);
        let frames = s.card(stand).unwrap().1.length * s.fps;
        assert!((frames - frames.round()).abs() < 1e-3);
        // It ends at the latest where the next card starts.
        s.set_repeats(stand, 50.0, pass);
        assert_eq!(s.card(stand).unwrap().1.end(), s.card(walk).unwrap().1.start);
    }

    #[test]
    fn one_whole_animation_stays_over_the_whole_scene() {
        let mut s = Sequence::default();
        let id = s.put_card(HER, "Her", card(0.0, 10.0, "Stand"));
        assert!(s.tracks[0].spanning(s.length, s.near()).is_some());
        assert!(!s.timed(), "nothing is timed: the clock runs on");
        // Past the end it plays on, as before cards.
        let m = motion(1.5, true);
        let at = s.shown_at(HER, 25.0).unwrap();
        assert_eq!((at.card.id, at.seconds), (id, 25.0));
        assert_eq!(at.phase(&m), m.phase(m.normalized(0.0, 25.0, 1.0), false));
        // Its speed changes without shortening it, and it follows the
        // scene's length.
        s.set_speed(id, 2.0);
        assert_eq!(s.card(id).unwrap().1.length, 10.0);
        s.set_length(20.0);
        assert_eq!(s.card(id).unwrap().1.length, 20.0);
        s.set_length(4.0);
        assert_eq!(s.card(id).unwrap().1.length, 4.0);
        // A second card, or a key, and the sequence is timed.
        let (two, ..) = two_cards();
        assert!(two.timed());
        let near = s.near();
        rk_chara::keys::set(
            &mut s.track_mut(HER, "Her").keys,
            "cf_j_neck",
            1.0,
            BoneEdit::default(),
            near,
        );
        assert!(s.timed());
    }

    #[test]
    fn cards_are_written_as_version_two_and_read_back() {
        let (mut s, stand, walk) = two_cards();
        {
            let c = s.card_mut(walk).unwrap();
            c.clip_in = 0.25;
            c.speed = 0.5;
            c.after = After::Rest;
            c.blend_in = 0.2;
            c.group = Some(4);
            c.sound_follows_speed = false;
            c.clip.options = Some([0.25, 0.75]);
            c.layer = Some(CardLayer {
                keys: Keys::from([(
                    "cf_j_neck".to_owned(),
                    vec![rk_chara::keys::Key::new(0.5, BoneEdit::default())],
                )]),
                baked: None,
            });
        }
        s.card_mut(stand).unwrap().off = true;
        let dir = std::env::temp_dir().join(format!("renkatsu-cards-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("Main.rkseq");
        s.write(&path).unwrap();
        let text = std::fs::read_to_string(&path).unwrap();
        assert!(text.starts_with("format = 2"), "{text}");
        for said in [
            "[[track.card]]",
            "[track.card.clip]",
            "clip_in = 0.25",
            "after = \"rest\"",
            "blend_in",
            "group = 4",
            "off = true",
            "sound_follows_speed = false",
            "cf_j_neck",
        ] {
            assert!(text.contains(said), "{said} not in {text}");
        }
        // What a card leaves as it is made is not written.
        let plain = text.split("[[track.card]]").nth(1).unwrap();
        for unsaid in ["after", "blend_in", "group", "sound_follows_speed", "layer", "clip_in"] {
            assert!(!plain.contains(unsaid), "{unsaid} in {plain}");
        }
        assert_eq!(Sequence::read(&path).unwrap(), s);
        // Without cards the file is one an older Renkatsu reads.
        for track in &mut s.tracks {
            track.cards.clear();
        }
        let near = s.near();
        rk_chara::keys::set(
            &mut s.track_mut(HER, "Her").keys,
            "cf_j_neck",
            1.0,
            BoneEdit::default(),
            near,
        );
        s.write(&path).unwrap();
        let text = std::fs::read_to_string(&path).unwrap();
        assert!(text.starts_with("format = 1"), "{text}");
        assert!(!text.contains("card"), "{text}");
        assert_eq!(Sequence::read(&path).unwrap(), s);
        // A version this build does not know is refused.
        std::fs::write(&path, text.replace("format = 1", "format = 3")).unwrap();
        assert!(Sequence::read(&path).is_err());
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_version_one_sequence_reads_without_cards() {
        let read: Sequence = toml::from_str(OLD).unwrap();
        assert!(read.tracks[0].cards.is_empty());
        assert_eq!(read.card_at(ObjectId(75), 1.0), None);
        assert_eq!(read.shown_at(ObjectId(75), 1.0), None);
        assert!(read.timed(), "its keys are timed");
    }

    #[test]
    fn times_land_on_frames_within_the_sequence() {
        let s = Sequence::default();
        assert!((s.snap(1.01) - 1.0).abs() < 1e-6);
        assert!((s.snap(1.02) - 31.0 / 30.0).abs() < 1e-6);
        assert_eq!(s.snap(-3.0), 0.0);
        assert_eq!(s.snap(99.0), 10.0);
    }
}
