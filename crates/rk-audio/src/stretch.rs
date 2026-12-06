// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A clip played slower or faster at the pitch it was recorded at.
//!
//! Renkatsu's own, not the game's: the game never changes the length of
//! a sound. The method is overlap-add with a waveform match (WSOLA):
//! stretches of the clip are copied as recorded, and where the copy has
//! to jump back (slower) or ahead (faster) to keep to the tempo, the
//! place to go on from is searched around the wanted one for the best
//! match with what would have come next, and the two are faded across.
//! A sound's attacks (sudden rises of loudness, found when the source
//! starts) are kept whole: no jump is made on one, none is played twice
//! and none is skipped, as long as the copy stays near its tempo.
//!
//! It runs as the source plays: frames are made as the mixer asks for
//! them, a stretch at a time.

use crate::clip::Decoded;

/// The slowest and fastest a clip is stretched to.
pub const TEMPO_MIN: f32 = 0.25;
pub const TEMPO_MAX: f32 = 4.0;

/// Seconds copied between two jumps.
const STRETCH: f64 = 0.024;
/// Seconds two stretches are faded across.
const LAP: f64 = 0.012;
/// Seconds around the wanted place the match is searched in.
const SEEK: f64 = 0.012;
/// Seconds of one block of the loudness the attacks are found in.
const BLOCK: f64 = 0.005;
/// Seconds after an attack's start that are part of it.
const ATTACK: f64 = 0.015;
/// Seconds the copy may be off its tempo to keep an attack whole.
const DRIFT: f64 = 0.200;
/// How much louder than the 20 ms before it a block is on an attack.
const RISE: f32 = 8.0;
/// Seconds around the wanted place the last stretch is matched in.
const END_SEEK: f64 = 0.002;

/// Whether a tempo changes a clip's length.
pub fn stretches(tempo: f32) -> bool {
    tempo.is_finite() && (tempo.clamp(TEMPO_MIN, TEMPO_MAX) - 1.0).abs() > 1e-3
}

/// One source's stretch, between the frames the mixer asks for.
pub struct Stretcher {
    tempo: f64,
    /// The clip starts over at its end.
    looping: bool,
    /// The clip's frames and channels.
    n: i64,
    ch: usize,
    stretch: usize,
    lap: usize,
    seek: i64,
    block: i64,
    attack: i64,
    drift: i64,
    end_seek: i64,
    /// Where the attacks start, in the clip's frames, in order.
    onsets: Vec<i64>,
    /// Where the clip was started.
    start: i64,
    /// The clip's frame the next frame made is copied from.
    s: i64,
    /// Frames left to copy before the next jump is thought of.
    left: usize,
    /// The last stretch is on: it runs to the clip's end.
    last: bool,
    /// Frames made so far, and how many there are in all for a clip that
    /// ends.
    made: i64,
    total: Option<i64>,
    /// The frames made and not yet forgotten, interleaved, and the
    /// number of the first.
    out: Vec<f32>,
    base: i64,
    /// What the search reads: the place sought in, and what came next.
    window: Vec<f32>,
    template: Vec<f32>,
}

impl Stretcher {
    /// A stretch of `clip` from `start` (in its frames) at `tempo`: 0.5
    /// lasts twice as long.
    pub fn new(clip: &Decoded, tempo: f32, looping: bool, start: f64) -> Stretcher {
        let tempo = if tempo.is_finite() { tempo } else { 1.0 };
        let tempo = f64::from(tempo.clamp(TEMPO_MIN, TEMPO_MAX));
        let rate = f64::from(clip.rate.max(1));
        let frames = |seconds: f64| (seconds * rate).round().max(1.0) as i64;
        let n = clip.frames() as i64;
        let start = (start.max(0.0) as i64).min(n);
        let ch = clip.channels.max(1) as usize;
        let (stretch, lap, seek) = (frames(STRETCH) as usize, frames(LAP) as usize, frames(SEEK));
        let total = (!looping).then(|| ((n - start) as f64 / tempo).round() as i64);
        let out = Vec::with_capacity((4 * stretch + 4096) * ch);
        Stretcher {
            tempo,
            looping,
            n,
            ch,
            stretch,
            lap,
            seek,
            block: frames(BLOCK),
            attack: frames(ATTACK),
            drift: frames(DRIFT),
            end_seek: frames(END_SEEK),
            onsets: onsets(clip, frames(BLOCK) as usize),
            start,
            s: start,
            left: stretch,
            last: false,
            made: 0,
            total,
            out,
            base: 0,
            window: vec![0.0; 2 * seek as usize + 1 + lap],
            template: vec![0.0; lap],
        }
    }

    /// How many frames the stretched clip has; none for a loop, which
    /// has no end.
    pub fn frames(&self) -> Option<u64> {
        self.total.map(|t| t.max(0) as u64)
    }

    /// Where the attacks were found, in the clip's frames.
    pub fn onsets(&self) -> &[i64] {
        &self.onsets
    }

    /// A frame made, by its number; silence outside what is kept.
    pub fn at(&self, k: i64, channel: usize) -> f32 {
        if k < self.base || k >= self.made {
            return 0.0;
        }
        self.out[(k - self.base) as usize * self.ch + channel.min(self.ch - 1)]
    }

    /// Makes frames until the one numbered `upto` is there, or the clip
    /// ended.
    pub fn ensure(&mut self, clip: &Decoded, upto: i64) {
        while self.made <= upto && self.total.is_none_or(|t| self.made < t) {
            self.make(clip);
        }
    }

    /// Forgets the frames before `before`, which are not asked for again.
    pub fn forget(&mut self, before: i64) {
        let drop = (before.min(self.made) - self.base).max(0) as usize;
        if drop >= 2048 {
            self.out.drain(..drop * self.ch);
            self.base += drop as i64;
        }
    }

    /// The clip's sample at a frame: a loop reads round, another is
    /// silent outside.
    fn input(&self, clip: &Decoded, k: i64, channel: usize) -> f32 {
        let k = if self.looping { k.rem_euclid(self.n) } else { k };
        if k < 0 || k >= self.n {
            0.0
        } else {
            clip.samples[k as usize * self.ch + channel]
        }
    }

    /// The channels of a frame as one.
    fn mono(&self, clip: &Decoded, k: i64) -> f32 {
        let sum: f32 = (0..self.ch).map(|c| self.input(clip, k, c)).sum();
        sum / self.ch as f32
    }

    /// The last attack that starts before `x`.
    fn onset_before(&self, x: i64) -> Option<i64> {
        let last = *self.onsets.last()?;
        if !self.looping {
            let i = self.onsets.partition_point(|&t| t < x);
            return (i > 0).then(|| self.onsets[i - 1]);
        }
        let (round, within) = (x.div_euclid(self.n), x.rem_euclid(self.n));
        let i = self.onsets.partition_point(|&t| t < within);
        Some(if i > 0 {
            round * self.n + self.onsets[i - 1]
        } else {
            (round - 1) * self.n + last
        })
    }

    /// The first attack that starts at `x` or after.
    fn onset_from(&self, x: i64) -> Option<i64> {
        let first = *self.onsets.first()?;
        if !self.looping {
            let i = self.onsets.partition_point(|&t| t < x);
            return self.onsets.get(i).copied();
        }
        let (round, within) = (x.div_euclid(self.n), x.rem_euclid(self.n));
        let i = self.onsets.partition_point(|&t| t < within);
        Some(match self.onsets.get(i) {
            Some(t) => round * self.n + t,
            None => (round + 1) * self.n + first,
        })
    }

    /// Makes the next frames: the rest of the stretch being copied, or
    /// the jump to the next one.
    fn make(&mut self, clip: &Decoded) {
        let room = self.total.map_or(i64::MAX, |t| t - self.made);
        if self.left > 0 {
            let count = (self.left as i64).min(room).max(0) as usize;
            for i in 0..count as i64 {
                for c in 0..self.ch {
                    let v = self.input(clip, self.s + i, c);
                    self.out.push(v);
                }
            }
            self.s += count as i64;
            self.made += count as i64;
            self.left -= count;
            return;
        }
        let s = self.s;
        let wanted = self.start + (self.made as f64 * self.tempo).round() as i64;
        let (lap, seek) = (self.lap as i64, self.seek);
        // The last stretch ends where the clip does.
        if room <= self.stretch as i64 + lap {
            self.last = true;
            let end = self.n - room;
            if (end - s).abs() <= self.end_seek || room <= lap {
                self.left = room.max(1) as usize;
            } else {
                self.jump(clip, (end - self.end_seek).max(0), end + self.end_seek);
                self.left = (room - lap).max(1) as usize;
            }
            return;
        }
        let near = (s - wanted).abs() < self.drift;
        // A clip that ends is never read past its end: the last place a
        // stretch may start, and whether the copy may go on as it is.
        let fits = |from: i64, frames: i64| self.looping || from + frames <= self.n;
        // No jump on an attack: it is copied whole first.
        let on_attack = self
            .onset_from(s - self.block)
            .is_some_and(|t| t < s + lap + self.block);
        if near && on_attack && fits(s, self.block) {
            self.left = self.block as usize;
            return;
        }
        let (mut lo, mut hi) = (wanted - seek, wanted + seek);
        if near && wanted <= s {
            // Back: not onto an attack already played.
            if let Some(t) = self.onset_before(s) {
                lo = lo.max(t + self.attack);
                if lo > hi {
                    hi = (lo + seek).min(s - lap);
                }
            }
        } else if near {
            // Ahead: not over an attack still to come.
            if let Some(t) = self.onset_from(s + lap) {
                hi = hi.min(t - self.block - lap);
                if hi < lo {
                    lo = (hi - seek).max(s);
                }
            }
        }
        let on = fits(s, self.stretch as i64);
        if !self.looping {
            let end = self.n - self.stretch as i64;
            (lo, hi) = (lo.max(0), hi.min(end));
            if !on {
                lo = lo.min(hi).max(0);
            }
        }
        if on && (lo > hi || (lo <= s && s <= hi)) {
            // What comes next is as good a place as any: copied on.
            self.left = self.stretch;
            return;
        }
        self.jump(clip, lo, hi);
        self.left = self.stretch - self.lap;
    }

    /// Jumps to the place between `lo` and `hi` that best matches what
    /// would have come next, fading from the one to the other over the
    /// lap.
    fn jump(&mut self, clip: &Decoded, lo: i64, hi: i64) {
        let lap = self.lap;
        let hi = hi.min(lo + 2 * self.seek).max(lo);
        let places = (hi - lo) as usize + 1;
        let mut template = std::mem::take(&mut self.template);
        let mut window = std::mem::take(&mut self.window);
        for (i, v) in template.iter_mut().enumerate() {
            *v = self.mono(clip, self.s + i as i64);
        }
        for (i, v) in window.iter_mut().take(places + lap - 1).enumerate() {
            *v = self.mono(clip, lo + i as i64);
        }
        let dot = |a: &[f32], b: &[f32]| -> f32 { a.iter().zip(b).map(|(x, y)| x * y).sum() };
        let own = dot(&template, &template);
        let mut energy = dot(&window[..lap], &window[..lap]);
        let (mut best, mut best_score, mut best_energy) = (0usize, f32::MIN, 0.0f32);
        for j in 0..places {
            let score = dot(&window[j..j + lap], &template) / (energy + 1e-9).sqrt();
            if score > best_score {
                (best, best_score, best_energy) = (j, score, energy);
            }
            if j + 1 < places {
                energy += window[j + lap] * window[j + lap] - window[j] * window[j];
                energy = energy.max(0.0);
            }
        }
        // How alike the two are, 1 for the same: what keeps the fade as
        // loud as its ends.
        let alike = if own > 1e-9 && best_energy > 1e-9 {
            (best_score / own.sqrt()).clamp(0.0, 1.0)
        } else {
            1.0
        };
        self.template = template;
        self.window = window;
        let to = lo + best as i64;
        for i in 0..lap as i64 {
            let x = (i as f32 + 0.5) / lap as f32;
            let a = 0.5 - 0.5 * (std::f32::consts::PI * x).cos();
            let b = 1.0 - a;
            let gain = 1.0 / (a * a + b * b + 2.0 * a * b * alike).sqrt();
            for c in 0..self.ch {
                let v = b * self.input(clip, self.s + i, c) + a * self.input(clip, to + i, c);
                self.out.push(v * gain);
            }
        }
        self.s = to + lap as i64;
        self.made += lap as i64;
    }
}

/// Where a clip's attacks start: the blocks at least `RISE` times as
/// loud as the 20 ms before them, no more than 30 dB under the loudest
/// block, and none within 30 ms of the one before.
fn onsets(clip: &Decoded, block: usize) -> Vec<i64> {
    let ch = clip.channels.max(1) as usize;
    let block = block.max(1);
    let loud: Vec<f32> = clip
        .samples
        .chunks(block * ch)
        .map(|b| {
            let sum: f32 = b
                .chunks(ch)
                .map(|f| {
                    let m = f.iter().sum::<f32>() / ch as f32;
                    m * m
                })
                .sum();
            sum / block as f32
        })
        .collect();
    let peak = loud.iter().copied().fold(0.0, f32::max);
    let floor = peak * 1e-3;
    let mut out: Vec<i64> = Vec::new();
    for (b, &e) in loud.iter().enumerate() {
        let before: f32 = (1..=4).map(|k| if b >= k { loud[b - k] } else { 0.0 }).sum::<f32>() / 4.0;
        let at = (b * block) as i64;
        let apart = out.last().is_none_or(|&t| at - t >= 6 * block as i64);
        if e > floor && e > RISE * before && e > 0.0 && apart {
            out.push(at);
        }
    }
    out
}

/// A whole clip stretched at once, as a source playing it to its end
/// gives it.
pub fn stretch(clip: &Decoded, tempo: f32) -> Decoded {
    let mut stretcher = Stretcher::new(clip, tempo, false, 0.0);
    let total = stretcher.total.unwrap_or(0);
    stretcher.ensure(clip, total);
    let ch = clip.channels.max(1) as usize;
    let mut samples = Vec::with_capacity(total as usize * ch);
    for k in 0..total {
        for c in 0..ch {
            samples.push(stretcher.at(k, c));
        }
    }
    Decoded {
        rate: clip.rate,
        channels: clip.channels,
        samples: samples.into(),
    }
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;

    const RATE: u32 = 48_000;

    fn mono(samples: Vec<f32>) -> Decoded {
        Decoded {
            rate: RATE,
            channels: 1,
            samples: samples.into(),
        }
    }

    fn sine(hz: f32, seconds: f32) -> Decoded {
        let n = (seconds * RATE as f32) as usize;
        mono(
            (0..n)
                .map(|i| 0.5 * (std::f32::consts::TAU * hz * i as f32 / RATE as f32).sin())
                .collect(),
        )
    }

    /// The pitch by the upward zero crossings: the mean spacing of those
    /// in the middle 80% of the clip, as a frequency.
    pub(crate) fn pitch(clip: &Decoded) -> f32 {
        let ch = clip.channels.max(1) as usize;
        let s: Vec<f32> = clip.samples.chunks(ch).map(|f| f[0]).collect();
        let (from, to) = (s.len() / 10, s.len() * 9 / 10);
        let mut crossings = Vec::new();
        for i in from.max(1)..to {
            if s[i - 1] < 0.0 && s[i] >= 0.0 {
                // Where the line between the two samples meets zero.
                crossings.push(i as f32 - s[i] / (s[i] - s[i - 1]));
            }
        }
        if crossings.len() < 2 {
            return 0.0;
        }
        let span = crossings[crossings.len() - 1] - crossings[0];
        (crossings.len() - 1) as f32 * clip.rate as f32 / span
    }

    /// The frequency that carries the most of a clip, looked for from
    /// `low` to `high` in steps of `step` Hz over its middle, and the
    /// mean of those frequencies by what each carries.
    pub(crate) fn peak(clip: &Decoded, low: f32, high: f32, step: f32) -> (f32, f32) {
        let ch = clip.channels.max(1) as usize;
        let s: Vec<f32> = clip.samples.chunks(ch).map(|f| f[0]).collect();
        let s = &s[s.len() / 10..s.len() * 9 / 10];
        let mut best = (0.0, 0.0f32);
        let (mut all, mut weighted) = (0.0f32, 0.0f32);
        let mut hz = low;
        while hz <= high {
            let w = std::f32::consts::TAU * hz / clip.rate as f32;
            let (mut re, mut im) = (0.0f32, 0.0f32);
            for (i, v) in s.iter().enumerate() {
                // A Hann window, so a tone's sides do not hide it.
                let h = 0.5 - 0.5 * (std::f32::consts::TAU * i as f32 / s.len() as f32).cos();
                re += v * h * (w * i as f32).cos();
                im += v * h * (w * i as f32).sin();
            }
            let power = re * re + im * im;
            if power > best.1 {
                best = (hz, power);
            }
            all += power;
            weighted += power * hz;
            hz += step;
        }
        (best.0, weighted / all.max(1e-30))
    }

    fn rms(s: &[f32]) -> f32 {
        (s.iter().map(|v| v * v).sum::<f32>() / s.len().max(1) as f32).sqrt()
    }

    #[test]
    fn a_sine_keeps_its_pitch_and_gets_its_length() {
        let clip = sine(440.0, 1.0);
        for tempo in [0.5, 0.75, 1.5, 2.0] {
            let out = stretch(&clip, tempo);
            let wanted = clip.seconds() / tempo;
            assert!(
                (out.seconds() - wanted).abs() / wanted < 0.01,
                "tempo {tempo}: {} s for {wanted} s",
                out.seconds()
            );
            let hz = pitch(&out);
            assert!((hz - 440.0).abs() < 2.0, "tempo {tempo}: {hz} Hz by its crossings");
            let (top, _) = peak(&out, 200.0, 900.0, 1.0);
            assert!((top - 440.0).abs() <= 2.0, "tempo {tempo}: the peak is at {top} Hz");
            // As loud as it was, with no holes at the jumps.
            let level = rms(&out.samples[out.samples.len() / 10..out.samples.len() * 9 / 10]);
            assert!((level - 0.3536).abs() < 0.02, "tempo {tempo}: RMS {level}");
            let window = RATE as usize / 100;
            let quietest = out.samples[window..out.samples.len() - 3 * window]
                .chunks(window)
                .map(rms)
                .fold(f32::MAX, f32::min);
            assert!(quietest > 0.3, "tempo {tempo}: a hole of RMS {quietest}");
        }
    }

    #[test]
    fn tempo_one_is_the_clip_itself() {
        let clip = sine(300.0, 0.5);
        assert!(!stretches(1.0) && !stretches(f32::NAN) && stretches(0.5) && stretches(2.0));
        let out = stretch(&clip, 1.0);
        assert_eq!(out.samples.len(), clip.samples.len());
        assert!(out.samples.iter().zip(clip.samples.iter()).all(|(a, b)| a == b));
    }

    /// Clicks that ring out: a burst of noise that falls off within
    /// 200 ms, every `every` seconds from a quarter of that in.
    fn clicks(seconds: f32, every: f32) -> Decoded {
        let n = (seconds * RATE as f32) as usize;
        let period = (every * RATE as f32) as usize;
        let mut seed = 0x2545_f491u32;
        let samples = (0..n)
            .map(|i| {
                seed ^= seed << 13;
                seed ^= seed >> 17;
                seed ^= seed << 5;
                let noise = seed as f32 / u32::MAX as f32 * 2.0 - 1.0;
                if i < period / 4 {
                    return 0.0;
                }
                let into = ((i - period / 4) % period) as f32 / RATE as f32;
                0.8 * noise * (-into * 25.0).exp()
            })
            .collect();
        mono(samples)
    }

    /// The attacks of a clip as the stretcher finds them.
    fn attacks(clip: &Decoded) -> Vec<i64> {
        onsets(clip, (BLOCK * clip.rate as f64).round() as usize)
    }

    #[test]
    fn attacks_are_found_and_played_once_each() {
        let clip = clicks(2.0, 0.5);
        let found = attacks(&clip);
        assert_eq!(found.len(), 4, "{found:?}");
        for tempo in [0.5, 0.7, 1.6] {
            let out = stretch(&clip, tempo);
            let wanted = clip.seconds() / tempo;
            assert!((out.seconds() - wanted).abs() / wanted < 0.01);
            let again = attacks(&out);
            assert_eq!(again.len(), 4, "tempo {tempo}: {again:?}");
            // Each where the tempo puts it, within the drift it may take.
            for (a, b) in found.iter().zip(&again) {
                let off = (*b as f32 - *a as f32 / tempo) / RATE as f32;
                assert!(off.abs() < 0.25, "tempo {tempo}: an attack {off} s off");
            }
        }
    }

    #[test]
    fn a_loop_goes_round_and_keeps_its_pitch() {
        let clip = sine(400.0, 0.25);
        let mut s = Stretcher::new(&clip, 0.5, true, 0.0);
        assert_eq!(s.frames(), None);
        let n = RATE as i64 * 2;
        let mut samples = Vec::new();
        for k in 0..n {
            s.ensure(&clip, k);
            samples.push(s.at(k, 0));
            s.forget(k - 2);
        }
        let hz = pitch(&mono(samples));
        assert!((hz - 400.0).abs() < 2.0, "{hz} Hz");
    }

    #[test]
    fn stereo_keeps_its_sides() {
        let n = RATE as usize / 2;
        let mut samples = Vec::new();
        for i in 0..n {
            let t = i as f32 / RATE as f32;
            samples.push(0.5 * (std::f32::consts::TAU * 330.0 * t).sin());
            samples.push(0.0);
        }
        let clip = Decoded {
            rate: RATE,
            channels: 2,
            samples: samples.into(),
        };
        let out = stretch(&clip, 0.5);
        assert_eq!(out.frames(), n * 2);
        let right: f32 = out.samples.chunks(2).map(|f| f[1].abs()).sum();
        let left: f32 = out.samples.chunks(2).map(|f| f[0].abs()).sum();
        assert!(right == 0.0 && left > 1000.0);
    }

    /// Real sounds of the game, slowed to half and sped to double: the
    /// length the tempo asks for, and the same pitch: by the mean
    /// frequency, and slowed by the strongest one too. The strongest of
    /// a sound at double speed and the rate of zero crossings are
    /// printed and not held to: these sounds are noise whose colour
    /// changes along them, an attack is kept whole and its tail is what
    /// is stretched or dropped, and a fade between two stretches of
    /// noise keeps the lows a little better than the highs. Skipped
    /// without the game.
    #[test]
    fn a_sound_of_the_game_keeps_its_pitch() {
        let Ok(game) = rk_vfs::Game::open_user(&[]) else {
            eprintln!("no game folder; skipped");
            return;
        };
        let bundle = "sound/data/se/h/00/00_00.unity3d";
        for name in ["khse_07", "khse_09"] {
            let Some(obj) = game
                .assets
                .find(bundle, name, Some(rk_unityfs::class::AUDIO_CLIP), None)
            else {
                eprintln!("no {name}; skipped");
                continue;
            };
            let (_, bytes) = game.assets.audio_bytes(&obj).unwrap();
            let clip = crate::decode(&bytes).unwrap();
            for tempo in [0.5f32, 2.0] {
                let started = std::time::Instant::now();
                let out = stretch(&clip, tempo);
                let took = started.elapsed().as_secs_f64() * 1000.0;
                let wanted = clip.seconds() / tempo;
                assert!(
                    (out.seconds() - wanted).abs() / wanted < 0.01,
                    "{name}: {} s for {wanted} s",
                    out.seconds()
                );
                let (was, is) = (pitch(&clip), pitch(&out));
                let ((top_was, mean_was), (top_is, mean_is)) =
                    (peak(&clip, 100.0, 8000.0, 25.0), peak(&out, 100.0, 8000.0, 25.0));
                eprintln!(
                    "{name} at {tempo}: {:.3} s to {:.3} s, peak {top_was:.0} Hz to {top_is:.0} Hz, mean {mean_was:.0} Hz to {mean_is:.0} Hz, crossings {was:.0} Hz to {is:.0} Hz, {:.2} ms per second made",
                    clip.seconds(),
                    out.seconds(),
                    took / f64::from(out.seconds())
                );
                assert!(
                    (mean_is - mean_was).abs() / mean_was < 0.15,
                    "{name}: mean {mean_was} Hz to {mean_is} Hz"
                );
                if tempo < 1.0 {
                    assert!(
                        (top_is - top_was).abs() / top_was < 0.10,
                        "{name}: peak {top_was} Hz to {top_is} Hz"
                    );
                }
            }
        }
    }
}
