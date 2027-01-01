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
//!
//! The scene's own sound is on scene-level tracks: Music, Ambience and
//! Sounds (`SoundRow`), cards of a sound each (`SoundClip`), held as
//! tracks of objects the scene does not have, so that every edit of
//! cards works on them too. Their file keeps them apart (`[[sound]]`).
//! A sound card plays at its own speed always.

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

fn is_one(value: &f32) -> bool {
    *value == 1.0
}

/// The scene's own rows of sounds, each a track of cards that play on a
/// bus of their own.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum SoundRow {
    Music,
    Ambience,
    Sounds,
}

/// The line of the Sound group on the Timeline, which the rows fold
/// under: an object the scene does not have, as the rows are.
pub const SOUND_GROUP: ObjectId = ObjectId(u64::MAX - 8);

impl SoundRow {
    pub const ALL: [SoundRow; 3] = [SoundRow::Music, SoundRow::Ambience, SoundRow::Sounds];

    /// The object its track is of.
    pub fn object(self) -> ObjectId {
        ObjectId(u64::MAX - 1 - self as u64)
    }

    /// The row whose track an object's is.
    pub fn of(object: ObjectId) -> Option<SoundRow> {
        SoundRow::ALL.into_iter().find(|r| r.object() == object)
    }

    pub fn name(self) -> &'static str {
        match self {
            SoundRow::Music => "Music",
            SoundRow::Ambience => "Ambience",
            SoundRow::Sounds => "Sounds",
        }
    }

    /// The volume of the scene it plays at.
    pub fn bus(self) -> rk_audio::Bus {
        match self {
            SoundRow::Music => rk_audio::Bus::Music,
            SoundRow::Ambience => rk_audio::Bus::Ambience,
            SoundRow::Sounds => rk_audio::Bus::Effects,
        }
    }
}

/// Where a sound card's sound is.
#[derive(Debug, Clone, PartialEq, Eq, Hash, Serialize, Deserialize)]
pub enum SoundSource {
    /// A clip of the game's, as CharaStudio's lists name it
    /// (`rk_chara::studio_sounds`).
    Game { bundle: String, clip: String },
    /// A file of the project's `Sounds` folder, relative to the project
    /// with forward slashes.
    File(String),
}

impl SoundSource {
    /// What it is known by in a cache.
    pub fn key(&self) -> String {
        match self {
            SoundSource::Game { bundle, clip } => format!("{bundle}/{clip}"),
            SoundSource::File(file) => format!("file:{file}"),
        }
    }
}

/// What a card of the scene's sound rows plays and how: its sound,
/// whether it starts over at its end (else it plays once and is silent
/// for the rest of the card), its volume and the seconds it fades out
/// over. It fades in over the card's `blend_in`; `clip_in` is where in
/// the sound it starts, in seconds.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct SoundClip {
    pub source: SoundSource,
    #[serde(default, skip_serializing_if = "is_false")]
    pub looping: bool,
    #[serde(default = "one", skip_serializing_if = "is_one")]
    pub volume: f32,
    #[serde(default, skip_serializing_if = "is_zero")]
    pub fade_out: f32,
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
/// go over it, under the scene's own keys (`keys_shown`). With `length`
/// and `keys` it is what a keys file holds (`KeysFile`), so a card's
/// animation can be saved as one.
#[derive(Debug, Clone, PartialEq, Default, Serialize, Deserialize)]
pub struct CardLayer {
    /// Seconds one pass lasts for a card of keys alone (`Card::keyed`),
    /// which has no clip to say it; 0 for a card with a clip.
    #[serde(default, skip_serializing_if = "is_zero")]
    pub length: f32,
    #[serde(default, skip_serializing_if = "Keys::is_empty")]
    pub keys: Keys,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub baked: Option<BakedClip>,
}

impl CardLayer {
    /// Whether it says nothing.
    fn is_empty(&self) -> bool {
        self.length == 0.0 && self.keys.is_empty() && self.baked.is_none()
    }
}

/// One pass of a card's own clock, the time its layer's keys are on.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Pass {
    /// Seconds a pass lasts at the clip's own speed.
    pub seconds: f32,
    /// It starts over at its end; else its end is held.
    pub loops: bool,
    /// Where the card starts in it, in passes (`Card::clip_in`).
    pub from: f32,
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
    /// The sound of a card of the scene's sound rows; none for a
    /// character's.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub sound: Option<SoundClip>,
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
            sound: None,
        }
    }

    /// A card of a sound named `name` from `start` for `length` seconds.
    pub fn sound(id: u32, start: f32, length: f32, name: &str, sound: SoundClip) -> Card {
        let animation = crate::scene::Animation {
            clip: ClipRef::keyed(name),
            speed: 1.0,
            start: 0.0,
        };
        Card {
            sound: Some(sound),
            ..Card::new(id, start, length, animation)
        }
    }

    /// Whether it is a card of the scene's sound rows.
    pub fn is_sound(&self) -> bool {
        self.sound.is_some()
    }

    /// The window a sound card plays in, from `at` seconds into it.
    pub fn envelope(&self, at: f32) -> rk_audio::Envelope {
        rk_audio::Envelope {
            at,
            length: self.length,
            fade_in: self.blend_in,
            fade_out: self.sound.as_ref().map_or(0.0, |s| s.fade_out),
        }
    }

    /// A card of keys alone, with no clip under them: its layer is the
    /// whole motion, one pass of it `pass` seconds long.
    pub fn keyed(id: u32, start: f32, length: f32, pass: f32, name: &str) -> Card {
        let animation = crate::scene::Animation {
            clip: ClipRef::keyed(name),
            speed: 1.0,
            start: 0.0,
        };
        Card {
            layer: Some(CardLayer {
                length: pass,
                ..CardLayer::default()
            }),
            ..Card::new(id, start, length, animation)
        }
    }

    /// Whether it is a card of keys alone.
    pub fn is_keyed(&self) -> bool {
        self.sound.is_none() && self.clip.is_keyed()
    }

    pub fn end(&self) -> f32 {
        self.start + self.length
    }

    /// One pass of the card's clock. `clip` is what is known of its clip:
    /// whether it holds one pose, whether it loops, and the seconds of a
    /// pass. A card of keys alone repeats its layer's length; a held pose
    /// has no passes, so its clock is the card's own time, once. None
    /// for a clip not known yet.
    pub fn pass(&self, clip: Option<(bool, bool, f32)>) -> Option<Pass> {
        let speed = self.speed.max(1e-4);
        if self.is_keyed() {
            let own = self.layer.as_ref().map_or(0.0, |l| l.length);
            let seconds = if own > 0.0 { own } else { self.length * speed };
            return Some(Pass {
                seconds,
                loops: true,
                from: self.clip_in,
            });
        }
        let (fixed, loops, seconds) = clip?;
        if fixed || seconds <= 0.0 {
            return Some(Pass {
                seconds: self.length * speed,
                loops: false,
                from: 0.0,
            });
        }
        Some(Pass {
            seconds,
            loops: loops || self.clip.force_loop,
            from: self.clip_in,
        })
    }

    /// How many passes the card shows any of.
    pub fn passes(&self, pass: Pass) -> usize {
        if !pass.loops || pass.seconds <= 0.0 {
            return 1;
        }
        let end = pass.from + self.length * self.speed / pass.seconds;
        ((end - 1e-4).ceil() - pass.from.floor()).max(1.0) as usize
    }

    /// The card's clock `seconds` into the card: which of its passes
    /// shows, and the seconds into that pass. At the card's end the last
    /// pass shows its end.
    pub fn clock(&self, pass: Pass, seconds: f32) -> (usize, f32) {
        if pass.seconds <= 0.0 {
            return (0, 0.0);
        }
        let at = pass.from + seconds.clamp(0.0, self.length) * self.speed / pass.seconds;
        if !pass.loops {
            return (0, at.clamp(0.0, 1.0) * pass.seconds);
        }
        let last = self.passes(pass) - 1;
        let index = ((at - pass.from.floor()).floor().max(0.0) as usize).min(last);
        (index, self.clock_in(pass, index, seconds))
    }

    /// The seconds into the pass `index` that show `seconds` into the
    /// card, held at the pass's ends outside it.
    pub fn clock_in(&self, pass: Pass, index: usize, seconds: f32) -> f32 {
        if pass.seconds <= 0.0 {
            return 0.0;
        }
        let at = pass.from + seconds.clamp(0.0, self.length) * self.speed / pass.seconds;
        let base = if pass.loops {
            pass.from.floor() + index as f32
        } else {
            0.0
        };
        ((at - base) * pass.seconds).clamp(0.0, pass.seconds)
    }

    /// The seconds into the card where its pass `index` is `clock`
    /// seconds in, kept within the card.
    pub fn seconds_at(&self, pass: Pass, index: usize, clock: f32) -> f32 {
        if pass.seconds <= 0.0 {
            return 0.0;
        }
        let base = if pass.loops {
            pass.from.floor() + index as f32
        } else {
            0.0
        };
        let at = base + clock.clamp(0.0, pass.seconds) / pass.seconds;
        ((at - pass.from) * pass.seconds / self.speed.max(1e-4)).clamp(0.0, self.length)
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
            && self.sound.is_none()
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

/// The keys by hand that pose a character at a time, by bone or value:
/// the keys of the card that shows, on its own clock (`pass` its pass,
/// when its clip is known), so they come round with every pass; over
/// them the track's own, on the scene's clock, where both key a name.
pub fn keys_shown(
    track: &Track,
    shown: Option<Shown>,
    time: f32,
    pass: Option<Pass>,
) -> std::collections::BTreeMap<String, rk_chara::pose::BoneEdit> {
    let mut at = std::collections::BTreeMap::new();
    if let (Some(shown), Some(pass)) = (shown, pass) {
        if let Some(layer) = shown.card.layer.as_ref().filter(|l| !l.keys.is_empty()) {
            let (_, clock) = shown.card.clock(pass, shown.seconds);
            at = rk_chara::keys::pose_at(&layer.keys, clock);
        }
    }
    at.extend(rk_chara::keys::pose_at(&track.keys, time));
    at
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(from = "SequenceFile", into = "SequenceFile")]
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

/// Seconds the sequence beside a scene file lasts, without reading its
/// tracks, which can be long.
pub fn length_of(scene: &std::path::Path) -> Option<f32> {
    use std::io::BufRead;
    let file = std::fs::File::open(scene.with_extension(EXTENSION)).ok()?;
    std::io::BufReader::new(file)
        .lines()
        .map_while(Result::ok)
        .take_while(|line| !line.starts_with('['))
        .find_map(|line| {
            line.strip_prefix("length")?
                .trim_start_matches([' ', '='])
                .trim()
                .parse()
                .ok()
        })
}

/// A sequence as its file holds it: the tracks of the scene's objects,
/// and its sound rows apart from them.
#[derive(Serialize, Deserialize)]
struct SequenceFile {
    format: u32,
    #[serde(default = "ten")]
    length: f32,
    #[serde(default = "thirty")]
    fps: f32,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    loop_range: Option<[i32; 2]>,
    #[serde(default, rename = "track", skip_serializing_if = "Vec::is_empty")]
    tracks: Vec<Track>,
    #[serde(default, rename = "sound", skip_serializing_if = "Vec::is_empty")]
    sounds: Vec<SoundTrackFile>,
    #[serde(default, rename = "marker", skip_serializing_if = "Vec::is_empty")]
    markers: Vec<Marker>,
}

/// A sound row in the file.
#[derive(Serialize, Deserialize)]
struct SoundTrackFile {
    row: SoundRow,
    #[serde(default, rename = "card", skip_serializing_if = "Vec::is_empty")]
    cards: Vec<SoundCardFile>,
}

/// A sound card in the file: a clip of the game's by `bundle` and
/// `clip`, or a project's `file`.
#[derive(Serialize, Deserialize)]
struct SoundCardFile {
    id: u32,
    start: f32,
    length: f32,
    /// Seconds into the sound it starts at.
    #[serde(default, skip_serializing_if = "is_zero")]
    clip_in: f32,
    name: String,
    #[serde(default, skip_serializing_if = "String::is_empty")]
    bundle: String,
    #[serde(default, skip_serializing_if = "String::is_empty")]
    clip: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    file: Option<String>,
    #[serde(default, rename = "loop", skip_serializing_if = "is_false")]
    looping: bool,
    #[serde(default = "one", skip_serializing_if = "is_one")]
    volume: f32,
    #[serde(default, skip_serializing_if = "is_zero")]
    fade_in: f32,
    #[serde(default, skip_serializing_if = "is_zero")]
    fade_out: f32,
    #[serde(default, skip_serializing_if = "is_false")]
    off: bool,
}

impl From<SequenceFile> for Sequence {
    fn from(file: SequenceFile) -> Sequence {
        let mut tracks: Vec<Track> = file
            .tracks
            .into_iter()
            .filter(|t| SoundRow::of(t.object).is_none() && t.object != SOUND_GROUP)
            .collect();
        for sound in file.sounds {
            let cards = sound.cards.into_iter().map(|c| {
                let source = match c.file {
                    Some(file) => SoundSource::File(file),
                    None => SoundSource::Game {
                        bundle: c.bundle,
                        clip: c.clip,
                    },
                };
                let clip = SoundClip {
                    source,
                    looping: c.looping,
                    volume: c.volume,
                    fade_out: c.fade_out,
                };
                Card {
                    clip_in: c.clip_in,
                    blend_in: c.fade_in,
                    off: c.off,
                    ..Card::sound(c.id, c.start, c.length, &c.name, clip)
                }
            });
            let row = sound.row;
            match tracks.iter_mut().find(|t| t.object == row.object()) {
                Some(track) => track.cards.extend(cards),
                None => tracks.push(Track {
                    object: row.object(),
                    name: row.name().to_owned(),
                    cards: cards.collect(),
                    keys: Keys::new(),
                    baked: None,
                    voice: Vec::new(),
                    voice_repeat: Repeat::None,
                }),
            }
        }
        Sequence {
            format: file.format,
            length: file.length,
            fps: file.fps,
            loop_range: file.loop_range,
            tracks,
            markers: file.markers,
        }
    }
}

impl From<Sequence> for SequenceFile {
    fn from(sequence: Sequence) -> SequenceFile {
        let mut tracks = Vec::new();
        let mut sounds = Vec::new();
        for track in sequence.tracks {
            let Some(row) = SoundRow::of(track.object) else {
                if track.object != SOUND_GROUP {
                    tracks.push(track);
                }
                continue;
            };
            let cards: Vec<SoundCardFile> = track
                .cards
                .into_iter()
                .filter_map(|c| {
                    let sound = c.sound?;
                    let (bundle, clip, file) = match sound.source {
                        SoundSource::Game { bundle, clip } => (bundle, clip, None),
                        SoundSource::File(file) => (String::new(), String::new(), Some(file)),
                    };
                    Some(SoundCardFile {
                        id: c.id,
                        start: c.start,
                        length: c.length,
                        clip_in: c.clip_in,
                        name: c.clip.name,
                        bundle,
                        clip,
                        file,
                        looping: sound.looping,
                        volume: sound.volume,
                        fade_in: c.blend_in,
                        fade_out: sound.fade_out,
                        off: c.off,
                    })
                })
                .collect();
            if !cards.is_empty() {
                sounds.push(SoundTrackFile { row, cards });
            }
        }
        sounds.sort_by_key(|s| s.row as u8);
        SequenceFile {
            format: sequence.format,
            length: sequence.length,
            fps: sequence.fps,
            loop_range: sequence.loop_range,
            tracks,
            sounds,
            markers: sequence.markers,
        }
    }
}

/// A named frame of the sequence.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Marker {
    pub frame: i32,
    pub name: String,
    /// What the frame means to a story; older files have plain cues.
    #[serde(default, skip_serializing_if = "MarkerKind::is_cue")]
    pub kind: MarkerKind,
}

/// What a marker means to a story that plays the sequence.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum MarkerKind {
    /// A note for whoever edits the sequence.
    #[default]
    Cue,
    /// The start of a part a story plays: up to the next section.
    Section,
    /// A part that repeats until the story goes on.
    Loop,
    /// A moment a story can wait for.
    Signal,
}

impl MarkerKind {
    pub const ALL: [MarkerKind; 4] = [
        MarkerKind::Cue,
        MarkerKind::Section,
        MarkerKind::Loop,
        MarkerKind::Signal,
    ];

    fn is_cue(&self) -> bool {
        *self == MarkerKind::Cue
    }

    pub fn label(self) -> &'static str {
        match self {
            MarkerKind::Cue => "Cue",
            MarkerKind::Section => "Section",
            MarkerKind::Loop => "Loop",
            MarkerKind::Signal => "Signal",
        }
    }

    pub fn glyph(self) -> &'static str {
        use egui_phosphor::regular as icon;
        match self {
            MarkerKind::Cue => icon::FLAG_PENNANT,
            MarkerKind::Section => icon::BOOKMARK_SIMPLE,
            MarkerKind::Loop => icon::REPEAT,
            MarkerKind::Signal => icon::BELL_SIMPLE,
        }
    }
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

    /// The keys by hand of the track, or of one of its cards (its
    /// layer's, on the card's clock) when `card` names one.
    pub fn keys_in(&self, card: Option<u32>) -> Option<&Keys> {
        match card {
            Some(id) => Some(&self.cards.iter().find(|c| c.id == id)?.layer.as_ref()?.keys),
            None => Some(&self.keys),
        }
    }

    /// As `keys_in`, to change them; a card without a layer gets one.
    pub fn keys_in_mut(&mut self, card: Option<u32>) -> Option<&mut Keys> {
        match card {
            Some(id) => {
                let card = self.cards.iter_mut().find(|c| c.id == id)?;
                Some(&mut card.layer.get_or_insert_with(Default::default).keys)
            }
            None => Some(&mut self.keys),
        }
    }

    /// As `list`, among the track's keys or one of its cards': the card's
    /// baked clip for `baked/BONE`, else its layer's keys.
    pub fn list_in(&self, card: Option<u32>, name: &str) -> Option<&Vec<rk_chara::keys::Key>> {
        let Some(id) = card else { return self.list(name) };
        let layer = self.cards.iter().find(|c| c.id == id)?.layer.as_ref()?;
        match name.strip_prefix(BAKED) {
            Some(bone) => layer.baked.as_ref()?.keys.get(bone),
            None => layer.keys.get(name),
        }
    }

    /// As `list_in`, to change the keys; a name without keys gets a list.
    pub fn list_in_mut(&mut self, card: Option<u32>, name: &str) -> Option<&mut Vec<rk_chara::keys::Key>> {
        let Some(id) = card else { return self.list_mut(name) };
        let card = self.cards.iter_mut().find(|c| c.id == id)?;
        let layer = card.layer.get_or_insert_with(Default::default);
        match name.strip_prefix(BAKED) {
            Some(bone) => Some(layer.baked.as_mut()?.keys.entry(bone.to_owned()).or_default()),
            None => Some(layer.keys.entry(name.to_owned()).or_default()),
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

    /// Whether an object's shoes are off at a time, while the scene plays
    /// or is paused: under a card whose clip `takes_off` (a footjob
    /// position, as AnimationLoader takes the heroine's shoes off for
    /// one). Before and after the card, and once the scene stops, they
    /// are as the scene has them.
    pub fn shoes_off(&self, object: ObjectId, t: f32, stopped: bool, takes_off: impl FnOnce(&ClipRef) -> bool) -> bool {
        !stopped && self.card_at(object, t).is_some_and(|c| takes_off(&c.clip))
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

    /// What the sequence shows at its start, as one that times nothing: each
    /// object's first animation over the whole of it, which repeats, and
    /// its keys as they are at the start. A game shows a scene so while no
    /// part of the Timeline plays. The scene's own values (`scene_keys`)
    /// are left out, for the caller to set at the start.
    pub fn resting(&self) -> Sequence {
        let still = |keys: &Keys| -> Keys {
            keys.iter()
                .filter(|(name, _)| !crate::scene_keys::is_scene_key(name))
                .filter_map(|(name, list)| {
                    let edit = rk_chara::keys::sample_named(name, list, 0.0)?;
                    Some((name.clone(), vec![rk_chara::keys::Key::new(0.0, edit)]))
                })
                .collect()
        };
        let tracks = self.tracks.iter().filter_map(|t| {
            let shown = self.shown_at(t.object, 0.0).map(|s| s.card);
            let card = shown.filter(|c| !c.is_sound()).map(|c| {
                let mut card = c.clone();
                if let (true, Some(layer)) = (c.is_keyed(), card.layer.as_mut()) {
                    if layer.length == 0.0 {
                        layer.length = c.length * c.speed.max(1e-4);
                    }
                }
                card.start = 0.0;
                card.length = self.length;
                card.after = After::Hold;
                card.blend_in = 0.0;
                card
            });
            let track = Track {
                object: t.object,
                name: t.name.clone(),
                cards: card.into_iter().collect(),
                keys: still(&t.keys),
                baked: t.baked.as_ref().map(|b| BakedClip {
                    on: b.on,
                    keys: still(&b.keys),
                }),
                voice: Vec::new(),
                voice_repeat: Repeat::None,
            };
            (!track.cards.is_empty() || !track.keys.is_empty() || track.baked.is_some()).then_some(track)
        });
        Sequence {
            tracks: tracks.collect(),
            loop_range: None,
            ..self.clone()
        }
    }

    /// The cards of one of the scene's sound rows, in time order.
    pub fn sounds(&self, row: SoundRow) -> &[Card] {
        self.cards(row.object())
    }

    /// Whether any card of a sound row plays on a bus.
    pub fn uses_bus(&self, bus: rk_audio::Bus) -> bool {
        SoundRow::ALL
            .into_iter()
            .any(|r| r.bus() == bus && self.sounds(r).iter().any(|c| !c.off))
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
            for card in &mut track.cards {
                if let Some(layer) = &mut card.layer {
                    layer.keys.retain(|_, list| !list.is_empty());
                    if let Some(baked) = &mut layer.baked {
                        baked.keys.retain(|_, list| !list.is_empty());
                    }
                }
                if card.layer.as_ref().is_some_and(CardLayer::is_empty) {
                    card.layer = None;
                }
            }
            track.keys.retain(|_, list| !list.is_empty());
            if let Some(baked) = &mut track.baked {
                baked.keys.retain(|_, list| !list.is_empty());
            }
        }
        self.tracks.retain(|t| !t.only_cards() || !t.cards.is_empty());
    }

    /// The sequence as it is written: version 1 without cards, so that
    /// an older Renkatsu still reads it.
    pub(crate) fn written(&self) -> Sequence {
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
        for new in [
            "handles",
            "marker",
            "loop_range",
            "baked",
            "ease_in",
            "bezier",
            "[[sound",
        ] {
            assert!(!written.contains(new), "{new} in {written}");
        }
        assert_eq!(toml::from_str::<Sequence>(&written).unwrap(), read);
    }

    #[test]
    fn sound_cards_are_written_as_the_scene_s_rows_and_read_back() {
        let mut s = Sequence {
            length: 20.0,
            ..Sequence::default()
        };
        let music = SoundClip {
            source: SoundSource::Game {
                bundle: "sound/data/bgm/bgm_00.unity3d".to_owned(),
                clip: "bgm_00".to_owned(),
            },
            looping: true,
            volume: 0.8,
            fade_out: 2.0,
        };
        let mut card = Card::sound(0, 1.0, 15.0, "Title", music);
        card.blend_in = 3.0;
        card.clip_in = 4.5;
        s.put_card(SoundRow::Music.object(), "Music", card);
        let chime = SoundClip {
            source: SoundSource::File("Sounds/door.wav".to_owned()),
            looping: false,
            volume: 1.0,
            fade_out: 0.0,
        };
        let mut door = Card::sound(0, 6.0, 1.5, "door", chime);
        door.off = true;
        s.put_card(SoundRow::Sounds.object(), "Sounds", door);
        s.tidy();
        let written = toml::to_string_pretty(&s).unwrap();
        for line in [
            "[[sound]]",
            "row = \"music\"",
            "row = \"sounds\"",
            "[[sound.card]]",
            "file = \"Sounds/door.wav\"",
            "loop = true",
        ] {
            assert!(written.contains(line), "{line} not in {written}");
        }
        assert!(!written.contains("[[track]]"), "{written}");
        let read: Sequence = toml::from_str(&written).unwrap();
        assert_eq!(read, s);
        assert_eq!(read.sounds(SoundRow::Music)[0].sound.as_ref().unwrap().fade_out, 2.0);
        assert!(read.sounds(SoundRow::Sounds)[0].off);
        assert!(read.uses_bus(rk_audio::Bus::Music));
        assert!(!read.uses_bus(rk_audio::Bus::Ambience));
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
            kind: MarkerKind::Cue,
        });
        s.markers.push(Marker {
            frame: 60,
            name: "Door slams".to_owned(),
            kind: MarkerKind::Signal,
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
            "kind = \"signal\"",
        ] {
            assert!(written.contains(new), "{new} not in {written}");
        }
        // A cue, as every marker was before kinds, writes no kind.
        assert_eq!(written.matches("kind = ").count(), 1, "{written}");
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
    fn a_footjob_card_takes_the_shoes_off_for_its_time_alone() {
        let (s, _, _) = two_cards();
        let feet = |c: &ClipRef| c.state == "Walk";
        let off = |t: f32, stopped: bool| s.shoes_off(HER, t, stopped, feet);
        assert!(!off(2.0, false), "another card");
        assert!(off(4.0, false));
        assert!(off(5.9, false));
        assert!(!off(6.0, false), "its end gives them back");
        assert!(!off(6.5, false), "nor while its last pose is held");
        assert!(!off(5.0, true), "a stop gives them back");
        assert!(!s.shoes_off(HIM, 5.0, false, feet), "her card alone");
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
                length: 0.0,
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

    fn turned(degrees: f32) -> rk_chara::pose::BoneEdit {
        rk_chara::pose::BoneEdit {
            rot: glam::Quat::from_rotation_y(degrees.to_radians()),
            ..Default::default()
        }
    }

    fn close_to(a: rk_chara::pose::BoneEdit, b: rk_chara::pose::BoneEdit) -> bool {
        (a.rot.dot(b.rot).abs() - 1.0).abs() < 1e-5
    }

    #[test]
    fn a_cards_clock_counts_its_passes() {
        // A looping clip of 2 s passes at twice its speed, from a quarter
        // in, for 2.5 s: 5 s of clip, from 0.5 s to 5.5 s of it.
        let mut card = card(10.0, 2.5, "WLoop");
        card.speed = 2.0;
        card.clip_in = 0.25;
        let pass = card.pass(Some((false, true, 2.0))).unwrap();
        assert_eq!(pass.seconds, 2.0);
        assert_eq!(card.passes(pass), 3);
        let (index, clock) = card.clock(pass, 0.0);
        assert_eq!(index, 0);
        assert!((clock - 0.5).abs() < 1e-5);
        let (index, clock) = card.clock(pass, 1.0);
        assert_eq!(index, 1);
        assert!((clock - 0.5).abs() < 1e-5);
        // The card's end is the last pass's, not a pass after it.
        let (index, clock) = card.clock(pass, 2.5);
        assert_eq!(index, 2);
        assert!((clock - 1.5).abs() < 1e-5);
        // Back from the clock to the card, within the card.
        assert!((card.seconds_at(pass, 1, 0.5) - 1.0).abs() < 1e-5);
        assert_eq!(card.seconds_at(pass, 0, 0.0), 0.0);
        assert_eq!(card.seconds_at(pass, 2, 2.0), 2.5);
        // A pass's end shown as its end while it is the pass held.
        assert!((card.clock_in(pass, 0, 0.75) - 2.0).abs() < 1e-5);
        // A clip that plays once holds its end; a held pose has the
        // card's own time, once.
        let once = card.pass(Some((false, false, 2.0))).unwrap();
        assert_eq!(card.passes(once), 1);
        assert_eq!(card.clock(once, 2.0), (0, 2.0));
        let fixed = card.pass(Some((true, false, 0.03))).unwrap();
        assert_eq!((fixed.seconds, fixed.loops), (5.0, false));
        assert!(card.pass(None).is_none(), "a clip not read yet has no clock");
    }

    #[test]
    fn keys_in_a_card_come_round_with_every_pass() {
        let mut s = Sequence::default();
        let mut card = card(1.0, 6.0, "WLoop");
        let mut layer = CardLayer::default();
        rk_chara::keys::set(&mut layer.keys, "cf_j_neck", 0.0, turned(0.0), 0.01);
        rk_chara::keys::set(&mut layer.keys, "cf_j_neck", 1.0, turned(40.0), 0.01);
        rk_chara::keys::set(&mut layer.keys, "cf_j_neck", 2.0, turned(0.0), 0.01);
        card.layer = Some(layer);
        let id = s.put_card(HER, "Her", card);
        let pass = s.card(id).unwrap().1.pass(Some((false, true, 2.0)));
        let track = s.track(HER).unwrap();
        let at = |t: f32| keys_shown(track, s.shown_at(HER, t), t, pass);
        // The same pose a pass apart, in each of the three passes.
        for into in [0.5, 1.0, 1.5] {
            let first = at(1.0 + into)["cf_j_neck"];
            for pass in 1..3 {
                let again = at(1.0 + into + 2.0 * pass as f32)["cf_j_neck"];
                assert!(close_to(first, again), "{into} in pass {pass}");
            }
        }
        assert!(close_to(at(2.0)["cf_j_neck"], turned(40.0)));
        assert!(close_to(at(4.0)["cf_j_neck"], turned(40.0)));
        // Twice as fast, the keys come twice as often.
        let mut fast = s.clone();
        fast.set_speed(id, 2.0);
        let track = fast.track(HER).unwrap();
        let pose = keys_shown(track, fast.shown_at(HER, 1.5), 1.5, pass);
        assert!(close_to(pose["cf_j_neck"], turned(40.0)));
        // Before the clip is known nothing of the card's is posed.
        assert!(keys_shown(s.track(HER).unwrap(), s.shown_at(HER, 2.0), 2.0, None).is_empty());
        // A key of the scene on the same bone goes over the card's.
        let mut over = s.clone();
        rk_chara::keys::set(
            &mut over.track_mut(HER, "Her").keys,
            "cf_j_neck",
            2.0,
            turned(-10.0),
            0.01,
        );
        let track = over.track(HER).unwrap();
        let pose = keys_shown(track, over.shown_at(HER, 2.0), 2.0, pass);
        assert!(close_to(pose["cf_j_neck"], turned(-10.0)));
    }

    #[test]
    fn a_card_of_keys_alone_plays_its_keys() {
        let mut s = Sequence::default();
        let mut card = Card::keyed(0, 2.0, 3.0, 1.5, "Wave");
        assert!(card.is_keyed());
        let layer = card.layer.as_mut().unwrap();
        rk_chara::keys::set(&mut layer.keys, "cf_j_arm00_L", 0.0, turned(0.0), 0.01);
        rk_chara::keys::set(&mut layer.keys, "cf_j_arm00_L", 1.5, turned(60.0), 0.01);
        let id = s.put_card(HER, "Her", card);
        let card = s.card(id).unwrap().1.clone();
        // It needs no clip to know its pass, and repeats it.
        let pass = card.pass(None).unwrap();
        assert_eq!((pass.seconds, pass.loops, card.passes(pass)), (1.5, true, 2));
        let track = s.track(HER).unwrap();
        let at = |t: f32| keys_shown(track, s.shown_at(HER, t), t, Some(pass))["cf_j_arm00_L"];
        assert!(close_to(at(2.75), turned(30.0)));
        assert!(close_to(at(4.25), turned(30.0)));
        // Its last pose holds after it.
        assert!(close_to(at(6.0), turned(60.0)));
        // It is written and read back as it is, and tidying keeps its
        // layer while it has no keys yet.
        let text = toml::to_string_pretty(&s.written()).unwrap();
        let back: Sequence = toml::from_str(&text).unwrap();
        assert_eq!(back.card(id).unwrap().1, &card);
        let mut empty = Sequence::default();
        let id = empty.put_card(HER, "Her", Card::keyed(0, 0.0, 2.0, 2.0, "New"));
        empty.tidy();
        assert_eq!(empty.card(id).unwrap().1.layer.as_ref().map(|l| l.length), Some(2.0));
        // A layer of a clip's card left with nothing goes.
        let mut bare = Sequence::default();
        let mut clip_card = self::card(0.0, 2.0, "WLoop");
        clip_card.layer = Some(CardLayer::default());
        let id = bare.put_card(HER, "Her", clip_card);
        assert!(bare.card(id).unwrap().1.layer.is_none());
    }

    #[test]
    fn at_rest_the_first_animation_repeats_and_keys_hold_their_start() {
        let object = ObjectId(7);
        let clip = |name: &str| crate::scene::Animation {
            clip: ClipRef::keyed(name),
            speed: 1.0,
            start: 0.0,
        };
        let mut sequence = Sequence::default();
        sequence.put_card(object, "Chan", Card::new(0, 1.0, 2.0, clip("a")));
        sequence.put_card(object, "Chan", Card::new(0, 4.0, 2.0, clip("b")));
        let edit = |x: f32| rk_chara::pose::BoneEdit {
            pos: glam::Vec3::new(x, 0.0, 0.0),
            ..Default::default()
        };
        let keys = &mut sequence.track_mut(object, "Chan").keys;
        rk_chara::keys::set(keys, "cf_j_neck", 0.0, edit(1.0), 0.01);
        rk_chara::keys::set(keys, "cf_j_neck", 5.0, edit(3.0), 0.01);
        let rest = sequence.resting();
        let cards = rest.cards(object);
        assert_eq!((cards.len(), cards[0].clip.clone()), (1, clip("a").clip));
        // Long after the sequence's end it still plays.
        let shown = rest.shown_at(object, 100.0).unwrap();
        assert_eq!(shown.seconds, 100.0);
        let neck = &rest.track(object).unwrap().keys["cf_j_neck"];
        assert_eq!((neck.len(), neck[0].edit), (1, edit(1.0)));
    }
}
