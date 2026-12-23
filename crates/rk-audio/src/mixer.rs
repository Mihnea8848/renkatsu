// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The mixer: the sources that play, each on one of the scene's buses,
//! rendered into a buffer of any rate and channel count. It owns no
//! device, so tests and offline renders drive it the same as the speakers.

use crate::clip::Decoded;
use crate::stretch::Stretcher;
use std::sync::Arc;

/// Samples a source's tap keeps, as many as Unity's `GetOutputData` gives
/// the game's lip sync.
pub const TAP: usize = 1024;

/// Which of the scene's volumes a source goes by, under the master.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Bus {
    Effects,
    Voices,
    Music,
    Ambience,
}

/// The scene's volumes, each from 0 to 1.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Volumes {
    pub master: f32,
    pub effects: f32,
    pub voices: f32,
    pub music: f32,
    pub ambience: f32,
}

impl Default for Volumes {
    fn default() -> Volumes {
        Volumes {
            master: 1.0,
            effects: 1.0,
            voices: 1.0,
            music: 1.0,
            ambience: 1.0,
        }
    }
}

impl Volumes {
    pub fn of(&self, bus: Bus) -> f32 {
        self.master
            * match bus {
                Bus::Effects => self.effects,
                Bus::Voices => self.voices,
                Bus::Music => self.music,
                Bus::Ambience => self.ambience,
            }
    }
}

/// How a positioned source fades with distance, as Unity's AudioSource
/// rolloff modes.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Rolloff {
    /// `min / distance` past the minimum distance, held at the maximum.
    Logarithmic,
    /// Full at the minimum distance, silent at the maximum.
    Linear,
}

/// Where a source is, for sound that comes from a place in the scene.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Spatial {
    pub position: [f32; 3],
    pub min_distance: f32,
    pub max_distance: f32,
    pub rolloff: Rolloff,
}

/// Where the sound is heard from: the camera, with its right-hand
/// direction for the pan and the direction it looks in.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Listener {
    pub position: [f32; 3],
    pub right: [f32; 3],
    pub forward: [f32; 3],
}

impl Default for Listener {
    fn default() -> Listener {
        Listener {
            position: [0.0; 3],
            right: [1.0, 0.0, 0.0],
            forward: [0.0, 0.0, -1.0],
        }
    }
}

/// How positioned sources are placed around the listener.
///
/// `Game` follows Unity's AudioSource settings as the game has them: the
/// source's rolloff and an equal-power pan between the two speakers.
/// `Improved` is Renkatsu's own: an inverse-distance fade as loud as
/// the game at 1 m and up to twice as loud closer, so a few steps of the
/// camera are heard, and the cues of a head for
/// both ears (the time and level difference, the far ear's shadow and a
/// duller sound from behind), so a voice comes from where she is.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Placement {
    #[default]
    Game,
    Improved,
}

/// A window of time a source plays in, with fades at its ends: a card
/// of the scene's sound tracks. The times are seconds of the window,
/// which go by as the output plays, at any pitch or tempo.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Envelope {
    /// Where in the window the source starts: playback started inside it.
    pub at: f32,
    /// Seconds the window lasts; the source ends at its end.
    pub length: f32,
    /// Seconds it takes to rise from silence at the window's start.
    pub fade_in: f32,
    /// Seconds it takes to fall to silence at the window's end.
    pub fade_out: f32,
}

impl Envelope {
    /// The gain at `t` seconds of the window: a straight rise over the
    /// fade in and fall over the fade out, 0 outside it.
    pub fn gain(&self, t: f32) -> f32 {
        if t < 0.0 || t >= self.length {
            return 0.0;
        }
        let rise = if self.fade_in > 0.0 {
            (t / self.fade_in).min(1.0)
        } else {
            1.0
        };
        let fall = if self.fade_out > 0.0 {
            ((self.length - t) / self.fade_out).min(1.0)
        } else {
            1.0
        };
        rise * fall
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct PlayParams {
    pub bus: Bus,
    pub gain: f32,
    /// Speed and pitch together, 1 as recorded.
    pub pitch: f32,
    pub looping: bool,
    pub spatial: Option<Spatial>,
    /// Where it starts, in seconds of the clip as recorded.
    pub start: f32,
    /// Plays on while the others are held by a pause.
    pub through_pause: bool,
    /// Speed alone, at the pitch as recorded (`stretch`): 0.5 lasts
    /// twice as long. 1 is the clip as it is.
    pub tempo: f32,
    /// The window it plays in, when it has one.
    pub envelope: Option<Envelope>,
}

impl PlayParams {
    pub fn new(bus: Bus) -> PlayParams {
        PlayParams {
            bus,
            gain: 1.0,
            pitch: 1.0,
            looping: false,
            spatial: None,
            start: 0.0,
            through_pause: false,
            tempo: 1.0,
            envelope: None,
        }
    }

    pub fn looping(mut self) -> PlayParams {
        self.looping = true;
        self
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct SourceId(pub u64);

struct Source {
    id: SourceId,
    clip: Arc<Decoded>,
    params: PlayParams,
    /// Where it is in the clip, in the clip's frames; in the stretched
    /// clip's for one with a tempo.
    at: f64,
    /// What makes the frames of a source with a tempo.
    stretch: Option<Box<Stretcher>>,
    tap: Box<[f32; TAP]>,
    tap_at: usize,
    /// Frames it has played at the output's rate, for its envelope.
    played: u64,
    /// Its window is over.
    done: bool,
    /// Its ears, for a positioned source placed by `Placement::Improved`.
    ears: Option<Box<Binaural>>,
}

/// A sample at a fractional frame of what `get` gives by whole frames, by
/// cubic (Catmull-Rom) interpolation.
pub(crate) fn cubic(get: impl Fn(i64) -> f32, at: f64) -> f32 {
    let i = at.floor() as i64;
    let t = (at - i as f64) as f32;
    let (p0, p1, p2, p3) = (get(i - 1), get(i), get(i + 1), get(i + 2));
    p1 + 0.5 * t * (p2 - p0 + t * (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3 + t * (3.0 * (p1 - p2) + p3 - p0)))
}

impl Source {
    /// How many frames it plays before it ends or starts over; a
    /// stretched loop has no end.
    fn length(&self) -> f64 {
        match &self.stretch {
            Some(s) => s.frames().map_or(f64::INFINITY, |n| n as f64),
            None => self.clip.frames() as f64,
        }
    }

    /// The sample of a channel at a fractional frame. A loop reads across
    /// its end; a one-shot is silent outside the clip.
    fn sample(&mut self, channel: usize, at: f64) -> f32 {
        if let Some(stretch) = self.stretch.as_mut() {
            stretch.ensure(&self.clip, at.floor() as i64 + 2);
            return cubic(|k| stretch.at(k, channel), at);
        }
        let clip = &self.clip;
        let ch = clip.channels.max(1) as usize;
        let n = clip.frames() as i64;
        let looping = self.params.looping;
        let get = |k: i64| -> f32 {
            let k = if looping { k.rem_euclid(n) } else { k };
            if k < 0 || k >= n {
                0.0
            } else {
                clip.samples[k as usize * ch + channel]
            }
        };
        cubic(get, at)
    }
}

fn dot(a: [f32; 3], b: [f32; 3]) -> f32 {
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

/// Where a source is from the listener, and how far.
fn offset(s: &Spatial, l: &Listener) -> ([f32; 3], f32) {
    let d = [
        s.position[0] - l.position[0],
        s.position[1] - l.position[1],
        s.position[2] - l.position[2],
    ];
    (d, dot(d, d).sqrt())
}

/// The source's gain at `dist`, by its rolloff.
fn rolloff(s: &Spatial, dist: f32) -> f32 {
    let min = s.min_distance.max(1e-4);
    let max = s.max_distance.max(min);
    match s.rolloff {
        Rolloff::Logarithmic => min / dist.clamp(min, max),
        Rolloff::Linear if max <= min => (dist <= min) as u8 as f32,
        Rolloff::Linear => ((max - dist) / (max - min)).clamp(0.0, 1.0),
    }
}

/// Gain and left/right weights of a positioned source, placed as the game
/// does (`Placement::Game`).
fn place(s: &Spatial, l: &Listener) -> (f32, f32, f32) {
    let (d, dist) = offset(s, l);
    let gain = rolloff(s, dist);
    let pan = if dist > 1e-4 {
        (dot(d, l.right) / dist).clamp(-1.0, 1.0)
    } else {
        0.0
    };
    // Equal power across the two speakers.
    let angle = (pan + 1.0) * std::f32::consts::FRAC_PI_4;
    (gain, angle.cos(), angle.sin())
}

/// Up to this distance `Placement::Improved` is as loud as the game;
/// beyond it, half as loud at twice it, and never louder than the game.
const NEAR: f32 = 1.0;
/// The radius of a head and the speed of sound, for the time difference
/// between the ears (Woodworth's model: at most 0.66 ms, from the side).
const HEAD_RADIUS: f32 = 0.0875;
const SPEED_OF_SOUND: f32 = 343.0;
/// Frames of an ear's delay line: the time difference at 192 kHz fits.
const LINE: usize = 256;
/// Frames every ear is behind its source, for the interpolation to read
/// ahead of what was written.
const LATENCY: f32 = 2.0;
/// Level the far ear loses from the side (about 5 dB); the near ear keeps
/// the game's centred level, so no side is louder than the game.
const FAR_EAR: f32 = 0.45;
/// The far ear's low-pass from the side (the head's shadow).
const SHADOW_HZ: f32 = 1200.0;
/// The highs from behind: above `BACK_HZ`, down by `BACK_CUT` straight
/// behind (about 4 dB).
const BACK_HZ: f32 = 3000.0;
const BACK_CUT: f32 = 0.35;
/// How quickly the ears follow a move, in seconds: the levels and the
/// filters, then the delays, which are slower so a move bends no pitch.
const GLIDE: f32 = 0.02;
const DELAY_GLIDE: f32 = 0.04;

/// The coefficient of a one-pole low-pass at `hz`.
fn one_pole(hz: f32, rate: f32) -> f32 {
    1.0 - (-std::f32::consts::TAU * hz / rate).exp()
}

/// What `Placement::Improved` does to each ear (left, right): its gain,
/// its delay in frames and its low-pass, and the highs left from behind.
#[derive(Debug, Clone, Copy, Default, PartialEq)]
struct Ears {
    gain: [f32; 2],
    delay: [f32; 2],
    shadow: [f32; 2],
    back: f32,
}

impl Ears {
    fn of(s: &Spatial, l: &Listener, rate: f32) -> Ears {
        let (d, dist) = offset(s, l);
        // The game's level up to NEAR, inverse distance beyond it, and
        // never past the source's own fade.
        let gain = rolloff(s, dist).min(rolloff(s, NEAR) * NEAR / dist.max(NEAR));
        let (side, front) = if dist > 1e-4 {
            (
                (dot(d, l.right) / dist).clamp(-1.0, 1.0),
                (dot(d, l.forward) / dist).clamp(-1.0, 1.0),
            )
        } else {
            (0.0, 1.0)
        };
        let lateral = side.abs();
        let theta = lateral.asin();
        let itd = HEAD_RADIUS / SPEED_OF_SOUND * (theta + theta.sin()) * rate;
        // The ear away from the source: the left for one on the right.
        let far = usize::from(side <= 0.0);
        let near = 1 - far;
        // Centred, each ear as the game's equal-power pan gives it.
        let base = std::f32::consts::FRAC_1_SQRT_2 * gain;
        let mut ears = Ears {
            gain: [0.0; 2],
            delay: [LATENCY; 2],
            shadow: [1.0; 2],
            back: 1.0 - BACK_CUT * (-front).max(0.0),
        };
        ears.gain[near] = base;
        ears.gain[far] = base * (1.0 - FAR_EAR * lateral);
        ears.delay[far] = (LATENCY + itd).min((LINE - 3) as f32);
        ears.shadow[far] = 1.0 - (1.0 - one_pole(SHADOW_HZ, rate)) * lateral;
        ears
    }
}

/// A positioned source's two ears for `Placement::Improved`: a delay line,
/// the filters and where the ears are as they glide to a new place. Made
/// when the source starts, so the audio callback allocates nothing.
struct Binaural {
    line: [f32; LINE],
    at: usize,
    now: Ears,
    primed: bool,
    /// The low-pass the highs from behind are split off by.
    back_lp: f32,
    /// The ears' low-passes.
    lp: [f32; 2],
}

impl Binaural {
    fn new() -> Binaural {
        Binaural {
            line: [0.0; LINE],
            at: 0,
            now: Ears::default(),
            primed: false,
            back_lp: 0.0,
            lp: [0.0; 2],
        }
    }

    /// Starts again from silence, at the next place it is given.
    fn reset(&mut self) {
        *self = Binaural::new();
    }

    /// One frame of mono in, the two ears out, gliding toward `to` by `k`
    /// (`kd` for the delays).
    fn step(&mut self, x: f32, to: &Ears, k: f32, kd: f32, back_a: f32) -> (f32, f32) {
        if !self.primed {
            self.now = *to;
            self.primed = true;
        }
        let n = &mut self.now;
        for e in 0..2 {
            n.gain[e] += k * (to.gain[e] - n.gain[e]);
            n.shadow[e] += k * (to.shadow[e] - n.shadow[e]);
            n.delay[e] += kd * (to.delay[e] - n.delay[e]);
        }
        n.back += k * (to.back - n.back);
        self.back_lp += back_a * (x - self.back_lp);
        let x = self.back_lp + n.back * (x - self.back_lp);
        self.line[self.at] = x;
        let mut out = [0.0; 2];
        for (e, o) in out.iter_mut().enumerate() {
            let line = &self.line;
            let at = self.at as f64 - f64::from(n.delay[e]);
            let y = cubic(|i| line[(i & (LINE as i64 - 1)) as usize], at);
            self.lp[e] += n.shadow[e] * (y - self.lp[e]);
            *o = self.lp[e] * n.gain[e];
        }
        self.at = (self.at + 1) % LINE;
        (out[0], out[1])
    }
}

#[derive(Default)]
pub struct Mixer {
    sources: Vec<Source>,
    volumes: Volumes,
    listener: Listener,
    placement: Placement,
    paused: bool,
    /// The scene's "Play scene sounds": off, nothing starts.
    disabled: bool,
    next: u64,
    /// What a story plays, which none of the scene's settings touch.
    channels: crate::channel::Channels,
}

impl Mixer {
    pub fn new() -> Mixer {
        Mixer::default()
    }

    /// Starts a clip. Gives nothing while the scene's sounds are off.
    /// While paused, it starts once play resumes.
    pub fn play(&mut self, clip: Arc<Decoded>, params: PlayParams) -> Option<SourceId> {
        if self.disabled || clip.frames() == 0 {
            return None;
        }
        let at = f64::from(params.start.max(0.0)) * f64::from(clip.rate);
        if !params.looping && at >= clip.frames() as f64 {
            return None;
        }
        if params.envelope.is_some_and(|e| e.at >= e.length) {
            return None;
        }
        // A tempo: the clip is stretched from where it starts, as it plays.
        let stretch = crate::stretch::stretches(params.tempo)
            .then(|| Box::new(Stretcher::new(&clip, params.tempo, params.looping, at)));
        let at = if stretch.is_some() { 0.0 } else { at };
        self.next += 1;
        let id = SourceId(self.next);
        self.sources.push(Source {
            id,
            clip,
            params,
            at,
            stretch,
            tap: Box::new([0.0; TAP]),
            tap_at: 0,
            played: 0,
            done: false,
            ears: params.spatial.is_some().then(|| Box::new(Binaural::new())),
        });
        Some(id)
    }

    pub fn channels(&mut self) -> &mut crate::channel::Channels {
        &mut self.channels
    }

    pub fn stop(&mut self, id: SourceId) {
        self.sources.retain(|s| s.id != id);
    }

    /// Stops every source, loops too.
    pub fn stop_all(&mut self) {
        self.sources.clear();
    }

    /// Holds every source where it is.
    pub fn pause_all(&mut self) {
        self.paused = true;
    }

    pub fn resume_all(&mut self) {
        self.paused = false;
    }

    pub fn is_paused(&self) -> bool {
        self.paused
    }

    /// Switches the scene's sounds on or off; off stops what plays.
    pub fn set_enabled(&mut self, on: bool) {
        self.disabled = !on;
        if !on {
            self.stop_all();
        }
    }

    pub fn is_enabled(&self) -> bool {
        !self.disabled
    }

    pub fn set_volumes(&mut self, volumes: Volumes) {
        self.volumes = volumes;
    }

    pub fn volumes(&self) -> Volumes {
        self.volumes
    }

    pub fn set_listener(&mut self, listener: Listener) {
        self.listener = listener;
    }

    /// Places positioned sources as the game does or Renkatsu's own way.
    pub fn set_placement(&mut self, placement: Placement) {
        if placement != self.placement {
            self.placement = placement;
            for ears in self.sources.iter_mut().filter_map(|s| s.ears.as_mut()) {
                ears.reset();
            }
        }
    }

    pub fn placement(&self) -> Placement {
        self.placement
    }

    /// Moves a positioned source.
    pub fn set_position(&mut self, id: SourceId, position: [f32; 3]) {
        if let Some(sp) = self
            .sources
            .iter_mut()
            .find(|s| s.id == id)
            .and_then(|s| s.params.spatial.as_mut())
        {
            sp.position = position;
        }
    }

    pub fn is_playing(&self, id: SourceId) -> bool {
        self.sources.iter().any(|s| s.id == id)
    }

    /// Changes a source's gain and window as it plays; where it is stays.
    pub fn reshape(&mut self, id: SourceId, gain: f32, envelope: Option<Envelope>) {
        if let Some(s) = self.sources.iter_mut().find(|s| s.id == id) {
            s.params.gain = gain;
            s.params.envelope = envelope;
        }
    }

    /// How many sources play or wait in a pause.
    pub fn active(&self) -> usize {
        self.sources.len()
    }

    /// The last [`TAP`] samples a source gave, oldest first: its first
    /// channel at the output's rate, after its own gain and before the
    /// buses and the distance. `None` once it has ended.
    pub fn tap(&self, id: SourceId) -> Option<[f32; TAP]> {
        let s = self.sources.iter().find(|s| s.id == id)?;
        let mut out = [0.0; TAP];
        let (old, new) = s.tap.split_at(s.tap_at);
        out[..new.len()].copy_from_slice(new);
        out[new.len()..].copy_from_slice(old);
        Some(out)
    }

    /// Mixes the next `out.len() / channels` frames at `rate` into `out`,
    /// which is overwritten. While paused only the sources that play
    /// through a pause sound.
    pub fn render(&mut self, out: &mut [f32], channels: usize, rate: u32) {
        out.fill(0.0);
        if channels == 0 || rate == 0 {
            return;
        }
        let frames = out.len() / channels;
        let (volumes, listener, paused) = (self.volumes, self.listener, self.paused);
        let improved = self.placement == Placement::Improved;
        let hz = rate as f32;
        let k = 1.0 - (-1.0 / (GLIDE * hz)).exp();
        let kd = 1.0 - (-1.0 / (DELAY_GLIDE * hz)).exp();
        let back_a = one_pole(BACK_HZ, hz);
        for s in self.sources.iter_mut().filter(|s| !paused || s.params.through_pause) {
            let n = s.length();
            let ch = s.clip.channels.max(1) as usize;
            let step = s.params.pitch.max(0.0) as f64 * s.clip.rate as f64 / rate as f64;
            let bus = volumes.of(s.params.bus) * s.params.gain;
            let (place_gain, wl, wr) = match &s.params.spatial {
                Some(sp) if !improved => place(sp, &listener),
                _ => (1.0, 1.0, 1.0),
            };
            let to = match &s.params.spatial {
                Some(sp) if improved => Ears::of(sp, &listener, hz),
                _ => Ears::default(),
            };
            let envelope = s.params.envelope;
            for f in 0..frames {
                if !s.params.looping && s.at >= n {
                    break;
                }
                let shape = match &envelope {
                    Some(e) => {
                        let t = e.at as f64 + s.played as f64 / rate as f64;
                        if t >= e.length as f64 {
                            s.done = true;
                            break;
                        }
                        e.gain(t as f32)
                    }
                    None => 1.0,
                };
                s.played += 1;
                let (l, r) = if ch == 1 {
                    let m = s.sample(0, s.at);
                    (m, m)
                } else {
                    (s.sample(0, s.at), s.sample(1, s.at))
                };
                s.tap[s.tap_at] = l * s.params.gain;
                s.tap_at = (s.tap_at + 1) % TAP;
                let (l, r) = match (&s.params.spatial, s.ears.as_mut()) {
                    (Some(_), Some(ears)) if improved => ears.step(0.5 * (l + r), &to, k, kd, back_a),
                    (Some(_), _) => {
                        let m = 0.5 * (l + r) * place_gain;
                        (m * wl, m * wr)
                    }
                    _ => (l, r),
                };
                let o = &mut out[f * channels..(f + 1) * channels];
                let gain = bus * shape;
                if channels == 1 {
                    o[0] += 0.5 * (l + r) * gain;
                } else {
                    o[0] += l * gain;
                    o[1] += r * gain;
                }
                s.at += step;
                if s.params.looping && s.at >= n {
                    s.at -= n;
                }
            }
            let at = s.at.floor() as i64;
            if let Some(stretch) = s.stretch.as_mut() {
                stretch.forget(at - 1);
            }
        }
        self.sources
            .retain(|s| !s.done && (s.params.looping || s.at < s.length()));
        self.channels.render(out, channels, rate);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn clip(rate: u32, samples: Vec<f32>) -> Arc<Decoded> {
        Arc::new(Decoded {
            rate,
            channels: 1,
            samples: samples.into(),
        })
    }

    fn ones(rate: u32, frames: usize) -> Arc<Decoded> {
        clip(rate, vec![1.0; frames])
    }

    /// Renders mono until the mixer is empty; gives the frames rendered.
    fn run_out(m: &mut Mixer, rate: u32) -> usize {
        let mut buf = [0.0f32; 1];
        let mut n = 0;
        while m.active() > 0 && n < 10_000_000 {
            m.render(&mut buf, 1, rate);
            n += 1;
        }
        n
    }

    #[test]
    fn an_envelope_fades_its_ends_and_ends_the_source() {
        let mut m = Mixer::new();
        // A loop of ones in a window of 1 s, half a second of fade in and
        // a quarter of fade out, rendered at 100 frames a second.
        let envelope = Envelope {
            at: 0.0,
            length: 1.0,
            fade_in: 0.5,
            fade_out: 0.25,
        };
        let params = PlayParams {
            envelope: Some(envelope),
            ..PlayParams::new(Bus::Music).looping()
        };
        m.play(ones(100, 10), params).unwrap();
        let mut out = vec![0.0f32; 150];
        m.render(&mut out, 1, 100);
        assert!(out[0].abs() < 1e-6, "silent at the start");
        assert!((out[25] - 0.5).abs() < 1e-3, "half way up: {}", out[25]);
        assert!((out[60] - 1.0).abs() < 1e-3);
        assert!((out[90] - 0.4).abs() < 1e-3, "falling: {}", out[90]);
        assert!(out[100..].iter().all(|s| *s == 0.0), "nothing past the window");
        assert_eq!(m.active(), 0, "a loop ends with its window");
        // Started inside the window: the gain where it starts.
        let mut m = Mixer::new();
        let params = PlayParams {
            envelope: Some(Envelope { at: 0.25, ..envelope }),
            ..PlayParams::new(Bus::Music).looping()
        };
        m.play(ones(100, 10), params).unwrap();
        let mut out = vec![0.0f32; 100];
        m.render(&mut out, 1, 100);
        assert!((out[0] - 0.5).abs() < 1e-3);
        assert!(out[75..].iter().all(|s| *s == 0.0));
        // Started past its end: nothing.
        let params = PlayParams {
            envelope: Some(Envelope { at: 1.0, ..envelope }),
            ..PlayParams::new(Bus::Music)
        };
        assert!(Mixer::new().play(ones(100, 10), params).is_none());
    }

    #[test]
    fn one_shot_ends_and_frees_its_slot() {
        let mut m = Mixer::new();
        let id = m.play(ones(100, 50), PlayParams::new(Bus::Effects)).unwrap();
        let mut buf = vec![0.0; 80];
        m.render(&mut buf, 1, 100);
        assert!(buf[..49].iter().all(|&s| (s - 1.0).abs() < 1e-6));
        assert!(buf[51..].iter().all(|&s| s == 0.0));
        assert!(!m.is_playing(id));
        assert_eq!(m.active(), 0);
    }

    #[test]
    fn loop_wraps_without_a_gap() {
        let mut m = Mixer::new();
        // A ramp 0..9 looped plays 0..9, 0..9 with no silence between.
        let ramp: Vec<f32> = (0..10).map(|i| i as f32).collect();
        m.play(clip(100, ramp), PlayParams::new(Bus::Effects).looping());
        let mut buf = vec![0.0; 25];
        m.render(&mut buf, 1, 100);
        let want: Vec<f32> = (0..25).map(|i| (i % 10) as f32).collect();
        assert_eq!(buf, want);
        assert_eq!(m.active(), 1);
    }

    #[test]
    fn pause_holds_the_position() {
        let mut m = Mixer::new();
        let ramp: Vec<f32> = (0..100).map(|i| i as f32).collect();
        m.play(clip(100, ramp), PlayParams::new(Bus::Effects));
        let mut buf = vec![0.0; 10];
        m.render(&mut buf, 1, 100);
        m.pause_all();
        m.render(&mut buf, 1, 100);
        assert!(buf.iter().all(|&s| s == 0.0));
        m.resume_all();
        m.render(&mut buf, 1, 100);
        assert_eq!(buf[0], 10.0);
    }

    #[test]
    fn stop_all_clears_loops() {
        let mut m = Mixer::new();
        let a = m.play(ones(100, 10), PlayParams::new(Bus::Effects).looping()).unwrap();
        let b = m.play(ones(100, 10), PlayParams::new(Bus::Voices)).unwrap();
        m.stop(b);
        assert!(m.is_playing(a) && !m.is_playing(b));
        m.stop_all();
        assert_eq!(m.active(), 0);
        let mut buf = vec![1.0; 10];
        m.render(&mut buf, 1, 100);
        assert!(buf.iter().all(|&s| s == 0.0));
    }

    #[test]
    fn bus_volumes_scale() {
        let mut m = Mixer::new();
        m.set_volumes(Volumes {
            master: 0.5,
            voices: 0.5,
            music: 0.0,
            ..Volumes::default()
        });
        m.play(ones(100, 10), PlayParams::new(Bus::Voices));
        m.play(ones(100, 10), PlayParams::new(Bus::Music));
        let mut buf = vec![0.0; 4];
        m.render(&mut buf, 1, 100);
        assert!((buf[1] - 0.25).abs() < 1e-6);
        m.stop_all();
        m.play(
            ones(100, 10),
            PlayParams {
                gain: 0.5,
                ..PlayParams::new(Bus::Effects)
            },
        );
        m.render(&mut buf, 1, 100);
        assert!((buf[1] - 0.25).abs() < 1e-6);
    }

    #[test]
    fn a_source_starts_into_its_clip_and_one_plays_through_a_pause() {
        let mut m = Mixer::new();
        let ramp: Vec<f32> = (0..100).map(|i| i as f32).collect();
        // Half a second into a clip of 100 frames a second: frame 50 on.
        let held = m
            .play(
                clip(100, ramp.clone()),
                PlayParams {
                    start: 0.5,
                    ..PlayParams::new(Bus::Effects)
                },
            )
            .unwrap();
        let mut buf = vec![0.0; 3];
        m.render(&mut buf, 1, 100);
        assert_eq!(buf, [50.0, 51.0, 52.0]);
        // Past its end it does not start.
        let late = PlayParams {
            start: 2.0,
            ..PlayParams::new(Bus::Effects)
        };
        assert!(m.play(clip(100, ramp.clone()), late).is_none());
        // Paused: only the one that plays through it sounds.
        m.pause_all();
        let free = m
            .play(
                clip(100, vec![1.0; 3]),
                PlayParams {
                    through_pause: true,
                    ..PlayParams::new(Bus::Voices)
                },
            )
            .unwrap();
        m.render(&mut buf, 1, 100);
        assert_eq!(buf, [1.0; 3]);
        // The held one waits; the free one played out.
        assert!(m.is_playing(held) && !m.is_playing(free));
        m.resume_all();
        m.render(&mut buf, 1, 100);
        assert_eq!(buf, [53.0, 54.0, 55.0]);
    }

    #[test]
    fn sounds_off_starts_nothing() {
        let mut m = Mixer::new();
        m.play(ones(100, 10), PlayParams::new(Bus::Effects).looping());
        m.set_enabled(false);
        assert_eq!(m.active(), 0);
        assert!(m.play(ones(100, 10), PlayParams::new(Bus::Effects)).is_none());
        m.set_enabled(true);
        assert!(m.play(ones(100, 10), PlayParams::new(Bus::Effects)).is_some());
    }

    #[test]
    fn pitch_two_halves_the_length() {
        let mut m = Mixer::new();
        m.play(
            ones(1000, 1000),
            PlayParams {
                pitch: 2.0,
                ..PlayParams::new(Bus::Effects)
            },
        );
        assert_eq!(run_out(&mut m, 1000), 500);
    }

    #[test]
    fn a_tempo_changes_the_length_and_not_the_pitch() {
        let rate = 48_000;
        let tone: Vec<f32> = (0..rate)
            .map(|i| 0.5 * (std::f32::consts::TAU * 440.0 * i as f32 / rate as f32).sin())
            .collect();
        let mut m = Mixer::new();
        let params = PlayParams {
            tempo: 0.5,
            ..PlayParams::new(Bus::Effects)
        };
        m.play(clip(rate, tone.clone()), params);
        // In blocks, as a device asks for it.
        let mut heard = Vec::new();
        let mut block = vec![0.0; 480];
        while m.active() > 0 {
            m.render(&mut block, 1, rate);
            heard.extend_from_slice(&block);
        }
        let seconds = heard.len() as f32 / rate as f32;
        assert!((seconds - 2.0).abs() < 0.02, "{seconds} s");
        let made = Decoded {
            rate,
            channels: 1,
            samples: heard.into(),
        };
        let hz = crate::stretch::tests::pitch(&made);
        assert!((hz - 440.0).abs() < 2.0, "{hz} Hz");
        // A tempo of 1 is the clip as it is, sample for sample.
        m.play(clip(rate, tone.clone()), PlayParams::new(Bus::Effects));
        let mut plain = vec![0.0; 1000];
        m.render(&mut plain, 1, rate);
        assert!(plain.iter().zip(&tone).all(|(a, b)| (a - b).abs() < 1e-6));
    }

    #[test]
    fn rate_conversion_keeps_the_duration() {
        let mut m = Mixer::new();
        m.play(ones(22_050, 22_050), PlayParams::new(Bus::Voices));
        let n = run_out(&mut m, 48_000);
        assert!((n as i64 - 48_000).abs() <= 1, "{n}");
    }

    #[test]
    fn stereo_keeps_its_sides() {
        let mut m = Mixer::new();
        let c = Arc::new(Decoded {
            rate: 100,
            channels: 2,
            samples: vec![1.0, -1.0, 1.0, -1.0, 1.0, -1.0, 1.0, -1.0].into(),
        });
        m.play(c, PlayParams::new(Bus::Music));
        let mut buf = vec![0.0; 4];
        m.render(&mut buf, 2, 100);
        assert_eq!(&buf[..2], &[1.0, -1.0]);
    }

    #[test]
    fn tap_returns_the_last_1024_samples() {
        let mut m = Mixer::new();
        let ramp: Vec<f32> = (0..5000).map(|i| i as f32).collect();
        let id = m.play(clip(100, ramp), PlayParams::new(Bus::Voices)).unwrap();
        let mut buf = vec![0.0; 1500];
        m.render(&mut buf, 1, 100);
        let tap = m.tap(id).unwrap();
        let want: Vec<f32> = (1500 - TAP..1500).map(|i| i as f32).collect();
        assert_eq!(tap.to_vec(), want);
    }

    #[test]
    fn distance_fades_and_pans() {
        let far = Spatial {
            position: [10.0, 0.0, 0.0],
            min_distance: 1.0,
            max_distance: 10.0,
            rolloff: Rolloff::Linear,
        };
        let mut m = Mixer::new();
        m.play(
            ones(100, 10),
            PlayParams {
                spatial: Some(far),
                ..PlayParams::new(Bus::Effects)
            },
        );
        let mut buf = vec![0.0; 8];
        m.render(&mut buf, 2, 100);
        assert!(buf.iter().all(|&s| s.abs() < 1e-6), "{buf:?}");
        // Close on the right: full gain, all of it on the right speaker.
        m.stop_all();
        let near = Spatial {
            position: [0.5, 0.0, 0.0],
            ..far
        };
        m.play(
            ones(100, 10),
            PlayParams {
                spatial: Some(near),
                ..PlayParams::new(Bus::Effects)
            },
        );
        m.render(&mut buf, 2, 100);
        assert!(buf[2].abs() < 1e-6 && (buf[3] - 1.0).abs() < 1e-6, "{buf:?}");
        // Logarithmic: half at twice the minimum distance.
        let (g, _, _) = place(
            &Spatial {
                position: [0.0, 0.0, 2.0],
                rolloff: Rolloff::Logarithmic,
                ..far
            },
            &Listener::default(),
        );
        assert!((g - 0.5).abs() < 1e-6);
    }

    const RATE: u32 = 48_000;

    /// The game's placement of voices and the animations' sounds.
    fn voice_at(position: [f32; 3]) -> Spatial {
        Spatial {
            position,
            min_distance: 1.0,
            max_distance: 500.0,
            rolloff: Rolloff::Logarithmic,
        }
    }

    /// Renders `samples` (mono, at `RATE`) from `position` to stereo by
    /// `placement`; gives the left and right ears.
    fn heard(placement: Placement, position: [f32; 3], samples: Vec<f32>) -> (Vec<f32>, Vec<f32>) {
        let mut m = Mixer::new();
        m.set_placement(placement);
        let frames = samples.len();
        m.play(
            clip(RATE, samples),
            PlayParams {
                spatial: Some(voice_at(position)),
                ..PlayParams::new(Bus::Voices)
            },
        );
        let mut out = vec![0.0; frames * 2];
        m.render(&mut out, 2, RATE);
        (
            out.iter().step_by(2).copied().collect(),
            out.iter().skip(1).step_by(2).copied().collect(),
        )
    }

    fn rms(s: &[f32]) -> f32 {
        (s.iter().map(|x| x * x).sum::<f32>() / s.len() as f32).sqrt()
    }

    fn sine(hz: f32, frames: usize) -> Vec<f32> {
        (0..frames)
            .map(|i| (std::f32::consts::TAU * hz * i as f32 / RATE as f32).sin())
            .collect()
    }

    #[test]
    fn game_placement_keeps_the_old_gains() {
        assert_eq!(Mixer::new().placement(), Placement::Game);
        for position in [[0.5, 0.0, 0.0], [0.0, 0.0, -2.0], [-3.0, 1.0, 4.0], [0.0; 3]] {
            let (l, r) = heard(Placement::Game, position, vec![1.0; 64]);
            let (gain, wl, wr) = place(&voice_at(position), &Listener::default());
            assert!(l.iter().all(|&x| x == gain * wl), "{position:?}: {l:?}");
            assert!(r.iter().all(|&x| x == gain * wr), "{position:?}: {r:?}");
        }
    }

    #[test]
    fn improved_is_never_louder_than_the_game() {
        let level = |placement, p: [f32; 3]| {
            let (l, r) = heard(placement, p, vec![1.0; 4800]);
            (rms(&l[2400..]), rms(&r[2400..]))
        };
        for z in [0.01, 0.1, 0.3, 0.5, NEAR, 1.5, 2.0, 4.0, 10.0, 100.0] {
            // In front: as loud as the game up to NEAR, never louder.
            let (gl, gr) = level(Placement::Game, [0.0, 0.0, -z]);
            let (il, ir) = level(Placement::Improved, [0.0, 0.0, -z]);
            assert!(il <= gl * 1.001 && ir <= gr * 1.001, "{z}: {il} {ir} vs {gl} {gr}");
            if z <= NEAR {
                assert!((il - gl).abs() < 0.01 * gl, "{z}: {il} vs {gl}");
            }
            // To a side, no ear above the game's centred level.
            for p in [[z, 0.0, 0.0], [-z, 0.0, 0.0], [z, 0.0, z], [-z, 0.3, -z]] {
                let dist = (p[0] * p[0] + p[1] * p[1] + p[2] * p[2]).sqrt();
                let centred = rolloff(&voice_at(p), dist) * std::f32::consts::FRAC_1_SQRT_2;
                let (l, r) = level(Placement::Improved, p);
                assert!(
                    l <= centred * 1.001 && r <= centred * 1.001,
                    "{p:?}: {l} {r} vs {centred}"
                );
            }
        }
        // Beyond NEAR it still fades with distance.
        let (near, _) = level(Placement::Improved, [0.0, 0.0, -1.0]);
        let (far, _) = level(Placement::Improved, [0.0, 0.0, -2.0]);
        assert!((far - 0.5 * near).abs() < 0.01 * near, "{near} {far}");
    }

    #[test]
    fn the_far_ear_hears_later() {
        // A click on the right: the right ear first, the left by the
        // whole time difference of a head.
        let mut click = vec![0.0; 1200];
        click[600] = 1.0;
        let peak = |s: &[f32]| (0..s.len()).max_by(|&a, &b| s[a].abs().total_cmp(&s[b].abs())).unwrap();
        let (l, r) = heard(Placement::Improved, [1.0, 0.0, 0.0], click.clone());
        let itd = HEAD_RADIUS / SPEED_OF_SOUND * (std::f32::consts::FRAC_PI_2 + 1.0) * RATE as f32;
        let late = peak(&l) as f32 - peak(&r) as f32;
        assert!((late - itd).abs() <= 1.5, "{late} frames, want {itd}");
        // On the left, the other way round.
        let (l, r) = heard(Placement::Improved, [-1.0, 0.0, 0.0], click);
        assert!(peak(&r) > peak(&l) + 20);
    }

    #[test]
    fn the_head_shadows_the_highs_of_the_far_ear_and_from_behind() {
        let side = |hz| {
            let (l, r) = heard(Placement::Improved, [1.0, 0.0, 0.0], sine(hz, 9600));
            rms(&l[4800..]) / rms(&r[4800..])
        };
        let (low, high) = (side(200.0), side(8000.0));
        assert!(high < 0.6 * low, "far over near: {low} at 200 Hz, {high} at 8 kHz");
        // Straight ahead both ears hear the same.
        let (l, r) = heard(Placement::Improved, [0.0, 0.0, -1.0], sine(8000.0, 9600));
        assert!((rms(&l[4800..]) - rms(&r[4800..])).abs() < 1e-4);
        // Behind, the highs are duller than in front.
        let (behind, _) = heard(Placement::Improved, [0.0, 0.0, 1.0], sine(8000.0, 9600));
        assert!(rms(&behind[4800..]) < 0.8 * rms(&l[4800..]));
    }

    #[test]
    fn improved_has_no_nan_at_the_listener() {
        for placement in [Placement::Game, Placement::Improved] {
            let (l, r) = heard(placement, [0.0; 3], sine(440.0, 2000));
            assert!(l.iter().chain(&r).all(|x| x.is_finite()));
            assert!(rms(&l) > 0.1);
        }
    }

    #[test]
    fn a_move_glides_without_steps() {
        // A steady tone at the right ear, then she is behind on the left
        // and far away in one frame: the ears glide there.
        let mut m = Mixer::new();
        m.set_placement(Placement::Improved);
        let id = m
            .play(
                ones(RATE, 48_000),
                PlayParams {
                    spatial: Some(voice_at([0.2, 0.0, 0.0])),
                    ..PlayParams::new(Bus::Voices)
                },
            )
            .unwrap();
        let mut out = vec![0.0; 2 * 4800];
        m.render(&mut out, 2, RATE);
        let mut last = [out[out.len() - 2], out[out.len() - 1]];
        assert!(last[1] > 0.5, "{last:?}");
        m.set_position(id, [-3.0, 0.0, 2.0]);
        let mut biggest = 0.0f32;
        for _ in 0..20 {
            let mut block = vec![0.0; 2 * 480];
            m.render(&mut block, 2, RATE);
            for f in block.chunks(2) {
                biggest = biggest.max((f[0] - last[0]).abs()).max((f[1] - last[1]).abs());
                last = [f[0], f[1]];
            }
        }
        assert!(biggest < 4e-3, "a step of {biggest}");
        assert!(last[1] < 0.2, "it got there: {last:?}");
    }
}
