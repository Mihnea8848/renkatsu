// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The channels a story plays on, as Ren'Py has them: each plays one sound
//! at a time, with those queued behind it, and starts over with what
//! loops. They have volumes of their own: the scene's do not touch them.

use std::collections::{BTreeMap, VecDeque};
use std::sync::Arc;

use crate::mixer::{cubic, TAP};
use crate::sound::{Reader, Sound};

/// Seconds a change of the player's volume takes, so that it does not click.
const GLIDE: f32 = 0.03;

/// A sound, or a part of it, to play on a channel.
#[derive(Clone)]
pub struct Part {
    pub sound: Arc<Sound>,
    /// Seconds into the sound.
    pub from: f64,
    pub to: Option<f64>,
    pub gain: f32,
    /// Seconds it takes to rise from silence.
    pub fade_in: f32,
    /// What the host knows it by.
    pub tag: u64,
}

impl Part {
    pub fn new(sound: Arc<Sound>, tag: u64) -> Part {
        Part {
            sound,
            from: 0.0,
            to: None,
            gain: 1.0,
            fade_in: 0.0,
            tag,
        }
    }

    /// Its frames in the sound.
    fn span(&self) -> (f64, f64) {
        let rate = f64::from(self.sound.rate());
        let end = self.sound.frames() as f64;
        let to = self.to.map_or(end, |t| (t * rate).min(end));
        ((self.from * rate).max(0.0), to)
    }

    fn is_empty(&self) -> bool {
        let (from, to) = self.span();
        to - from < 1.0
    }
}

/// A value on its way to another.
#[derive(Clone, Copy)]
struct Ramp {
    now: f32,
    to: f32,
    /// Seconds left.
    left: f32,
}

impl Ramp {
    fn at(value: f32) -> Ramp {
        Ramp {
            now: value,
            to: value,
            left: 0.0,
        }
    }

    fn go(&mut self, to: f32, seconds: f32) {
        self.to = to;
        self.left = seconds.max(0.0);
        if self.left == 0.0 {
            self.now = to;
        }
    }

    fn step(&mut self, seconds: f32) -> f32 {
        if self.left > 0.0 {
            let part = (seconds / self.left).min(1.0);
            self.now += (self.to - self.now) * part;
            self.left -= seconds;
            if self.left <= 0.0 {
                self.now = self.to;
            }
        }
        self.now
    }
}

struct Playing {
    part: Part,
    reader: Reader,
    at: f64,
    end: f64,
    /// Seconds it has played.
    played: f32,
}

/// What a channel plays: the tag of the part, where it is in its sound,
/// and how long the whole sound is, in seconds.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Status {
    pub tag: u64,
    pub at: f64,
    pub length: f64,
}

pub struct Channel {
    now: Option<Playing>,
    next: VecDeque<Part>,
    /// What plays again and again once nothing is queued.
    again: Vec<Part>,
    /// While the sound fades out: what it goes on with if it ends first.
    fading: Vec<Part>,
    out: Option<Ramp>,
    volume: Ramp,
    pan: Ramp,
    level: Ramp,
    paused: bool,
    /// The last samples of what plays, and where the next goes, once
    /// someone listens.
    tap: Option<Box<([f32; TAP], usize)>>,
}

impl Default for Channel {
    fn default() -> Channel {
        Channel {
            now: None,
            next: VecDeque::new(),
            again: Vec::new(),
            fading: Vec::new(),
            out: None,
            volume: Ramp::at(1.0),
            pan: Ramp::at(0.0),
            level: Ramp::at(1.0),
            paused: false,
            tap: None,
        }
    }
}

impl Channel {
    /// The last [`TAP`] samples of what plays, in any order, as loud as
    /// its file is: no volume changes them. `None` while nothing plays.
    pub fn listen(&mut self) -> Option<[f32; TAP]> {
        let tap = self.tap.get_or_insert_with(|| Box::new(([0.0; TAP], 0)));
        (self.now.is_some() && !self.paused).then_some(tap.0)
    }

    /// Fades out what plays over `seconds`, and forgets what was queued.
    /// With `tight`, a loop goes round while it fades.
    pub fn stop(&mut self, seconds: f32, tight: bool) {
        self.next.clear();
        let again = std::mem::take(&mut self.again);
        if self.now.is_none() {
            return;
        }
        match &self.out {
            // The one that ends first.
            Some(out) if out.left <= seconds => {}
            Some(out) => {
                let mut out = *out;
                out.go(0.0, seconds);
                self.out = Some(out);
            }
            None => {
                let mut out = Ramp::at(1.0);
                out.go(0.0, seconds);
                self.out = Some(out);
                self.fading = if tight { again } else { Vec::new() };
            }
        }
        if seconds <= 0.0 {
            self.end();
        }
    }

    /// Forgets what is queued, not what plays.
    pub fn clear_queue(&mut self) {
        self.next.clear();
        self.again.clear();
    }

    /// Plays these after what plays and what is queued, then `again` over
    /// and over.
    pub fn queue(&mut self, parts: impl IntoIterator<Item = Part>, again: Vec<Part>) {
        self.next.extend(parts.into_iter().filter(|p| !p.is_empty()));
        self.set_again(again);
    }

    /// What plays over and over once the queue is empty.
    pub fn set_again(&mut self, mut again: Vec<Part>) {
        again.retain(|p| !p.is_empty());
        self.again = again;
    }

    /// The story's volume of this channel.
    pub fn set_volume(&mut self, volume: f32, seconds: f32) {
        self.volume.go(volume.max(0.0), seconds);
    }

    /// From -1, left, to 1, right.
    pub fn set_pan(&mut self, pan: f32, seconds: f32) {
        self.pan.go(pan.clamp(-1.0, 1.0), seconds);
    }

    /// The player's volume.
    pub fn set_level(&mut self, level: f32) {
        if self.level.to != level {
            let seconds = if self.now.is_some() { GLIDE } else { 0.0 };
            self.level.go(level.max(0.0), seconds);
        }
    }

    pub fn set_paused(&mut self, paused: bool) {
        self.paused = paused;
    }

    /// Whether nothing plays or waits.
    pub fn is_idle(&self) -> bool {
        self.now.is_none() && self.next.is_empty() && self.again.is_empty()
    }

    /// Whether what plays fades out.
    pub fn is_ending(&self) -> bool {
        self.out.is_some()
    }

    /// What plays, or plays next. A sound that fades out is over.
    pub fn status(&self) -> Option<Status> {
        if let Some(p) = self.now.as_ref().filter(|_| self.out.is_none()) {
            return Some(Status {
                tag: p.part.tag,
                at: p.at / f64::from(p.part.sound.rate().max(1)),
                length: p.part.sound.seconds(),
            });
        }
        let part = self.next.front().or(self.again.first())?;
        Some(Status {
            tag: part.tag,
            at: part.from,
            length: part.sound.seconds(),
        })
    }

    fn end(&mut self) {
        self.now = None;
        self.out = None;
        self.fading.clear();
    }

    /// The sound that plays now, begun if it has to be.
    fn playing(&mut self) -> Option<&Playing> {
        if self.now.is_none() {
            let part = if self.out.is_some() && !self.fading.is_empty() {
                let part = self.fading.remove(0);
                self.fading.push(part.clone());
                part
            } else {
                self.out = None;
                self.fading.clear();
                if self.next.is_empty() {
                    self.next.extend(self.again.iter().cloned());
                }
                self.next.pop_front()?
            };
            let (at, end) = part.span();
            let reader = Reader::new(part.sound.clone());
            self.now = Some(Playing {
                part,
                reader,
                at,
                end,
                played: 0.0,
            });
        }
        self.now.as_ref()
    }

    /// Adds its next frames to `out`.
    fn render(&mut self, out: &mut [f32], channels: usize, rate: u32) {
        if self.paused {
            return;
        }
        let second = 1.0 / rate as f32;
        let frames = out.len() / channels;
        for (i, o) in out.chunks_exact_mut(channels).enumerate() {
            if self.playing().is_none() {
                let rest = (frames - i) as f32 * second;
                self.volume.step(rest);
                self.pan.step(rest);
                return;
            }
            let p = self.now.as_mut().unwrap();
            let part = &p.part;
            let first = (part.from * f64::from(part.sound.rate())).max(0.0) as i64;
            let last = p.end.ceil() as i64 - 1;
            let mut four = [[0.0; 2]; 4];
            let k = p.at.floor() as i64;
            for (i, f) in four.iter_mut().enumerate() {
                // Held at its ends, so that a loop has no gap to fall in.
                *f = p.reader.frame((k + i as i64 - 1).clamp(first, last));
            }
            let side = |c: usize| cubic(|j| four[(j - k + 1) as usize][c], p.at);
            let (l, r) = (side(0), side(1));
            let rise = match part.fade_in > 0.0 {
                true => (p.played / part.fade_in).min(1.0),
                false => 1.0,
            };
            let mut gain = part.gain * rise;
            p.at += f64::from(part.sound.rate()) / f64::from(rate);
            p.played += second;
            let ended = p.at >= p.end;
            if let Some(tap) = &mut self.tap {
                let (samples, at) = &mut **tap;
                samples[*at] = 0.5 * (l + r) * rise;
                *at = (*at + 1) % TAP;
            }
            gain *= self.volume.step(second) * self.level.step(second);
            let mut over = false;
            if let Some(fall) = &mut self.out {
                gain *= fall.step(second);
                over = fall.left <= 0.0;
            }
            // As Ren'Py: towards one side only the other gets quieter.
            let pan = self.pan.step(second);
            let (l, r) = (l * gain * (1.0 - pan.max(0.0)), r * gain * (1.0 + pan.min(0.0)));
            match channels {
                1 => o[0] += 0.5 * (l + r),
                _ => {
                    o[0] += l;
                    o[1] += r;
                }
            }
            if over {
                self.end();
            } else if ended {
                self.now = None;
            }
        }
    }
}

/// The channels of a game, by name.
#[derive(Default)]
pub struct Channels {
    by_name: BTreeMap<String, Channel>,
    /// The game is paused.
    held: bool,
}

impl Channels {
    /// A channel, made when it is first asked for.
    pub fn get(&mut self, name: &str) -> &mut Channel {
        if !self.by_name.contains_key(name) {
            self.by_name.insert(name.to_owned(), Channel::default());
        }
        self.by_name.get_mut(name).unwrap()
    }

    pub fn hold(&mut self, held: bool) {
        self.held = held;
    }

    /// Silences and forgets them all.
    pub fn clear(&mut self) {
        self.by_name.clear();
        self.held = false;
    }

    pub fn is_idle(&self) -> bool {
        self.held || self.by_name.values().all(|c| c.paused || c.is_idle())
    }

    pub(crate) fn render(&mut self, out: &mut [f32], channels: usize, rate: u32) {
        if !self.held {
            for channel in self.by_name.values_mut() {
                channel.render(out, channels, rate);
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::Decoded;

    const RATE: u32 = 100;

    /// A sound of one value, at 100 frames a second.
    fn flat(value: f32, frames: usize) -> Arc<Sound> {
        Arc::new(Sound::from(Decoded {
            rate: RATE,
            channels: 1,
            samples: vec![value; frames].into(),
        }))
    }

    fn heard(c: &mut Channel, frames: usize) -> Vec<f32> {
        let mut out = vec![0.0; frames];
        c.render(&mut out, 1, RATE);
        out.iter().map(|s| (s * 1000.0).round() / 1000.0).collect()
    }

    fn part(value: f32, frames: usize, tag: u64) -> Part {
        Part::new(flat(value, frames), tag)
    }

    #[test]
    fn the_queue_plays_one_after_the_other_and_then_loops_without_a_gap() {
        let mut c = Channel::default();
        c.queue(
            [part(0.1, 3, 1), part(0.2, 2, 2)],
            vec![part(0.3, 2, 3), part(0.4, 1, 4)],
        );
        assert_eq!(c.status().unwrap().tag, 1);
        assert_eq!(heard(&mut c, 3), [0.1; 3]);
        assert_eq!(c.status().unwrap().tag, 2);
        assert_eq!(heard(&mut c, 9), [0.2, 0.2, 0.3, 0.3, 0.4, 0.3, 0.3, 0.4, 0.3]);
        assert!(!c.is_idle());
        c.stop(0.0, false);
        assert!(c.is_idle());
        assert_eq!(heard(&mut c, 2), [0.0; 2]);
    }

    #[test]
    fn it_is_heard_as_loud_as_the_file_is() {
        let mut c = Channel::default();
        assert_eq!(c.listen(), None);
        c.set_volume(0.1, 0.0);
        c.set_level(0.0);
        c.queue([part(0.5, 2 * TAP, 1)], vec![]);
        assert_eq!(heard(&mut c, TAP / 2), vec![0.0; TAP / 2]);
        let samples = c.listen().unwrap();
        assert_eq!(samples.iter().filter(|s| **s == 0.5).count(), TAP / 2);
        heard(&mut c, TAP);
        assert_eq!(c.listen(), Some([0.5; TAP]));
        c.set_paused(true);
        assert_eq!(c.listen(), None);
        c.set_paused(false);
        heard(&mut c, TAP);
        assert_eq!(c.listen(), None);
    }

    #[test]
    fn what_plays_fades_out_before_the_next_begins() {
        let mut c = Channel::default();
        c.queue([], vec![part(1.0, 10, 1)]);
        heard(&mut c, 5);
        c.stop(0.04, false);
        let next = Part {
            fade_in: 0.02,
            ..part(0.5, 10, 2)
        };
        c.queue([next], vec![]);
        assert_eq!(c.status().unwrap().tag, 2, "what fades out is over");
        assert_eq!(heard(&mut c, 7), [0.75, 0.5, 0.25, 0.0, 0.0, 0.25, 0.5]);
        // Not tight: the end of the sound ends the fade as well.
        let mut c = Channel::default();
        c.queue([], vec![part(1.0, 4, 1)]);
        heard(&mut c, 2);
        c.stop(0.1, false);
        assert_eq!(heard(&mut c, 4), [0.9, 0.8, 0.0, 0.0]);
        // Tight: it goes round until it is silent.
        let mut c = Channel::default();
        c.queue([], vec![part(1.0, 4, 1)]);
        heard(&mut c, 2);
        c.stop(0.05, true);
        assert_eq!(heard(&mut c, 6), [0.8, 0.6, 0.4, 0.2, 0.0, 0.0]);
        assert!(c.is_idle());
    }

    #[test]
    fn a_part_plays_from_and_to_its_seconds() {
        let sound = Arc::new(Sound::from(Decoded {
            rate: RATE,
            channels: 1,
            samples: (0..10).map(|i| i as f32 / 10.0).collect(),
        }));
        let part = Part {
            from: 0.02,
            to: Some(0.05),
            gain: 0.5,
            ..Part::new(sound.clone(), 7)
        };
        let mut c = Channel::default();
        c.queue([part.clone()], vec![]);
        assert_eq!(heard(&mut c, 5), [0.1, 0.15, 0.2, 0.0, 0.0]);
        // Nothing to play, over and over, is no reason to hang.
        let none = Part { to: Some(0.02), ..part };
        c.queue([none.clone()], vec![none]);
        assert!(c.is_idle());
        assert_eq!(heard(&mut c, 2), [0.0; 2]);
    }

    #[test]
    fn volume_and_pan_take_their_time_and_a_pause_holds() {
        let mut c = Channel::default();
        c.queue([], vec![part(1.0, 5, 1)]);
        c.set_volume(0.0, 0.04);
        assert_eq!(heard(&mut c, 5), [0.75, 0.5, 0.25, 0.0, 0.0]);
        c.set_volume(1.0, 0.0);
        c.set_pan(-0.5, 0.0);
        let mut out = [0.0; 2];
        c.render(&mut out, 2, RATE);
        assert_eq!(out, [1.0, 0.5]);
        c.set_paused(true);
        assert_eq!(heard(&mut c, 2), [0.0; 2]);
        let at = c.status().unwrap().at;
        c.set_paused(false);
        heard(&mut c, 1);
        assert!(c.status().unwrap().at > at);
    }

    /// The tone made for these tests: 2 seconds, stereo, 22050 Hz.
    const TONE: &[u8] = include_bytes!("../tests/tone.ogg");

    #[test]
    fn a_song_decoded_as_it_plays_is_the_song() {
        let whole = crate::decode(TONE).unwrap();
        let sound = Arc::new(Sound::open(TONE).unwrap());
        assert_eq!(sound.frames(), whole.frames() as i64);
        assert!(
            sound.bytes() * 8 < whole.bytes(),
            "{} of {}",
            sound.bytes(),
            whole.bytes()
        );
        let same = |reader: &mut Reader, k: i64| {
            let at = k as usize * 2;
            assert_eq!(reader.frame(k)[..], whole.samples[at..at + 2], "frame {k}");
        };
        let mut reader = Reader::new(sound.clone());
        for k in 0..sound.frames() {
            same(&mut reader, k);
        }
        // Anywhere, and back.
        for k in [30_000, 100, 20_000, 20_001, 19_990, 0, sound.frames() - 1] {
            same(&mut reader, k);
        }
        assert_eq!(reader.frame(-1), [0.0; 2]);
        assert_eq!(reader.frame(sound.frames()), [0.0; 2]);
    }
}
