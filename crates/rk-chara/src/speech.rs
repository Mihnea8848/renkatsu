// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Mouth shapes from the sound of a voice, as AiComi has them by uLipSync:
//! the last 64 ms of a voice are compared with patterns of its vowels, and
//! the mouth goes to the shape of the closest.
//!
//! Ported from `uLipSync.LipSyncJob.Execute` and `uLipSyncBlendShape` of
//! uLipSync (<https://github.com/hecomi/uLipSync>), Copyright (c) 2021
//! hecomi, MIT License: `LICENSES/MIT-uLipSync.txt`.

use rk_unityfs::{UObject, UValue};
use std::f32::consts::{PI, TAU};

/// The list of the voices' profiles (`preset_lipsync`), by personality.
const PROFILES: i32 = 700;
/// Its keys for the bundle and the asset.
const BUNDLE: i32 = 0x1f;
const ASSET: i32 = 0x20;

/// How wide the low pass falls off, in Hz.
const FALL_OFF: f32 = 500.0;
const PRE_EMPHASIS: f32 = 0.97;

/// What a voice's vowels sound like (`uLipSync.Profile`).
#[derive(Debug, Clone, PartialEq)]
pub struct Profile {
    /// Samples it listens to at `rate`; a power of two.
    samples: usize,
    rate: u32,
    channels: usize,
    /// Several can be of one vowel.
    patterns: Vec<(String, Vec<f32>)>,
}

impl Profile {
    /// The profile of a personality.
    pub fn of(install: &crate::aicomi::Install, personality: i32) -> Option<Profile> {
        let row = install.lists.get(PROFILES, personality)?;
        let asset = install
            .game
            .assets
            .find(row.get(BUNDLE)?, row.get(ASSET)?, None, None)?;
        Self::read(&asset.read().ok()?)
    }

    fn read(o: &UObject) -> Option<Profile> {
        let count = |name: &str| o.i64(name).and_then(|n| usize::try_from(n).ok());
        let pattern = |m: &UValue| {
            let m = m.as_object()?;
            let taken: Vec<Vec<f32>> = m
                .array("mfccCalibrationDataList")?
                .iter()
                .filter_map(|t| t.as_object()?.array("array")?.iter().map(|x| x.as_f32()).collect())
                .collect();
            let long = taken.first()?.len();
            let mean = |i: usize| taken.iter().map(|t| t[i]).sum::<f32>() / taken.len() as f32;
            Some((m.str("name")?.to_owned(), (0..long).map(mean).collect()))
        };
        Some(Profile {
            samples: count("sampleCount").filter(|n| n.is_power_of_two())?,
            rate: count("targetSampleRate")? as u32,
            channels: count("melFilterBankChannels")?,
            patterns: o.array("mfccs")?.iter().filter_map(pattern).collect(),
        })
    }

    /// How many of a voice's last samples at `rate` it listens to.
    pub fn samples_at(&self, rate: u32) -> usize {
        (self.samples as f32 * (rate as f32 / self.rate as f32)).ceil() as usize
    }

    /// The vowel that `sound`, one channel at `rate`, is closest to. None
    /// for a sound of another length than `samples_at`.
    pub fn vowel(&self, sound: &[f32], rate: u32) -> Option<&str> {
        if rate < self.rate || sound.len() != self.samples_at(rate) {
            return None;
        }
        let heard = self.features(sound, rate);
        let mut best = (-1.0, 0);
        for (i, (_, pattern)) in self.patterns.iter().enumerate() {
            let apart: f32 = heard.iter().zip(pattern).map(|(a, b)| (a - b).powi(2)).sum();
            let score = 10f32.powf(-(apart / pattern.len() as f32).sqrt());
            if score > best.0 {
                best = (score, i);
            }
        }
        self.patterns.get(best.1).map(|(name, _)| name.as_str())
    }

    /// The sound's mel cepstrum without its first entry, the loudness.
    fn features(&self, sound: &[f32], rate: u32) -> Vec<f32> {
        let mut data = sound.to_vec();
        low_pass(&mut data, rate as f32, (self.rate / 2) as f32);
        let mut data = down_sample(&data, rate, self.rate);
        data.resize(self.samples, 0.0);
        for i in (1..data.len()).rev() {
            data[i] -= PRE_EMPHASIS * data[i - 1];
        }
        let last = (data.len() - 1) as f32;
        for (i, x) in data.iter_mut().enumerate() {
            *x *= 0.54 - 0.46 * (i as f32 / last * TAU).cos();
        }
        let loudest = data.iter().fold(0.0f32, |m, x| m.max(x.abs()));
        if loudest >= f32::EPSILON {
            data.iter_mut().for_each(|x| *x /= loudest);
        }
        let mel: Vec<f32> = mel_bank(&spectrum(&data), self.rate as f32, self.channels)
            .into_iter()
            .map(|x| 10.0 * x.log10())
            .collect();
        let step = PI / mel.len() as f32;
        let entry = |i: usize| {
            let wave = |j: usize| ((j as f32 + 0.5) * i as f32 * step).cos();
            mel.iter().enumerate().map(|(j, x)| x * wave(j)).sum()
        };
        let long = self.patterns.first().map_or(0, |(_, p)| p.len());
        (1..=long).map(entry).collect()
    }
}

/// uLipSync adds the filtered sound to the sound it was given instead of
/// replacing it. The profiles were recorded that way, so it stays.
fn low_pass(data: &mut [f32], rate: f32, cutoff: f32) {
    let (pass, range) = ((cutoff - FALL_OFF) / rate, FALL_OFF / rate);
    let mut long = (3.1 / range).round() as usize;
    // An odd one would divide by zero in its middle.
    long += long % 2;
    let weigh = |i: usize| {
        let x = TAU * pass * (i as f32 - (long - 1) as f32 * 0.5);
        2.0 * pass * x.sin() / x
    };
    let weights: Vec<f32> = (0..long).map(weigh).collect();
    let sound = data.to_vec();
    for (i, x) in data.iter_mut().enumerate() {
        *x += weights
            .iter()
            .zip(sound[..=i].iter().rev())
            .map(|(w, s)| w * s)
            .sum::<f32>();
    }
}

fn down_sample(data: &[f32], from: u32, to: u32) -> Vec<f32> {
    if from == to {
        return data.to_vec();
    }
    if from.is_multiple_of(to) {
        return data.iter().step_by((from / to) as usize).copied().collect();
    }
    let step = from as f32 / to as f32;
    let at = |i: usize| {
        let x = i as f32 * step;
        let near = (x as usize).min(data.len() - 1);
        let next = data[(near + 1).min(data.len() - 1)];
        data[near] + (next - data[near]) * (x - near as f32)
    };
    (0..(data.len() as f32 / step).round() as usize).map(at).collect()
}

/// The strength of each frequency (a radix-2 FFT).
fn spectrum(data: &[f32]) -> Vec<f32> {
    let n = data.len();
    let bits = n.trailing_zeros();
    let mut bins: Vec<[f32; 2]> = (0..n)
        .map(|i| [data[i.reverse_bits() >> (usize::BITS - bits)], 0.0])
        .collect();
    let mut half = 1;
    while half < n {
        for (k, turn) in (0..half).map(|k| (k, -PI * k as f32 / half as f32)) {
            let (sin, cos) = turn.sin_cos();
            for a in (k..n).step_by(half * 2) {
                let ([ar, ai], [br, bi]) = (bins[a], bins[a + half]);
                let (r, i) = (br * cos - bi * sin, br * sin + bi * cos);
                bins[a] = [ar + r, ai + i];
                bins[a + half] = [ar - r, ai - i];
            }
        }
        half *= 2;
    }
    bins.into_iter().map(|[r, i]| r.hypot(i)).collect()
}

/// The spectrum in `channels` overlapping triangles, evenly wide to the ear.
fn mel_bank(spectrum: &[f32], rate: f32, channels: usize) -> Vec<f32> {
    let top = rate * 0.5;
    let bin = top / (spectrum.len() / 2) as f32;
    let width = 1127.0 * (top / 700.0 + 1.0).ln() / (channels + 1) as f32;
    let hz = |i: usize| 700.0 * ((i as f32 * width / 1127.0).exp() - 1.0);
    let channel = |n: usize| {
        let (low, middle, high) = (hz(n), hz(n + 1), hz(n + 2));
        let first = (low / bin).ceil() as usize + 1;
        let peak = (middle / bin).round() as usize;
        let share = |i: usize| {
            let f = i as f32 * bin;
            let height = if i < peak {
                (f - low) / (middle - low)
            } else {
                (high - f) / (high - middle)
            };
            height / ((high - low) * 0.5) * spectrum[i]
        };
        (first..=(high / bin).floor() as usize).map(share).sum()
    };
    (0..channels).map(channel).collect()
}

/// The shapes of one of a head's meshes for the vowels
/// (`uLipSyncBlendShape`).
#[derive(Debug, Clone, PartialEq)]
pub struct Shapes {
    /// The vowel, its blend shape if it has one, and how far that goes, 0
    /// to 1.
    shapes: Vec<(String, Option<usize>, f32)>,
    /// The loudness that begins to open the mouth and the one that opens it
    /// all the way, as powers of ten.
    volume: [f32; 2],
    /// Seconds.
    smoothness: f32,
}

impl Shapes {
    pub fn read(o: &UObject) -> Option<Shapes> {
        let scale = o.f32("maxBlendShapeValue")? / 100.0;
        let shape = |s: &UValue| {
            let s = s.as_object()?;
            let index = usize::try_from(s.i64("index")?).ok();
            Some((s.str("phoneme")?.to_owned(), index, s.f32("maxWeight")? * scale))
        };
        Some(Shapes {
            shapes: o.array("blendShapes")?.iter().filter_map(shape).collect(),
            volume: [o.f32("minVolume")?, o.f32("maxVolume")?],
            smoothness: o.f32("smoothness")?,
        })
    }
}

/// A value on its way (`Mathf.SmoothDamp`).
#[derive(Debug, Clone, Copy, Default, PartialEq)]
struct Damped {
    at: f32,
    speed: f32,
}

impl Damped {
    fn go(&mut self, to: f32, seconds: f32, dt: f32) {
        if dt <= 0.0 {
            return;
        }
        let omega = 2.0 / seconds.max(1e-4);
        let x = omega * dt;
        let left = 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x);
        let off = self.at - to;
        let step = (self.speed + omega * off) * dt;
        let now = to + (off + step) * left;
        *self = if (to - self.at > 0.0) == (now > to) {
            Damped { at: to, speed: 0.0 }
        } else {
            Damped {
                at: now,
                speed: (self.speed - omega * step) * left,
            }
        };
    }
}

/// How far a mouth is into each vowel, kept between frames.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Speech {
    open: Damped,
    /// The last one heard, which a mouth that closes stays in.
    vowel: String,
    shapes: Vec<Damped>,
}

impl Speech {
    /// The mesh's blend shapes and their weights, 0 to 1, `dt` seconds on.
    /// `heard` is the vowel and the voice's loudness (root mean square),
    /// none while it is silent. Shapes that are named twice add up.
    pub fn step(&mut self, shapes: &Shapes, heard: Option<(&str, f32)>, dt: f32) -> Vec<(usize, f32)> {
        self.shapes.resize_with(shapes.shapes.len(), Damped::default);
        if let Some((vowel, _)) = heard {
            vowel.clone_into(&mut self.vowel);
        }
        let [low, high] = shapes.volume;
        let open = heard.filter(|(_, loud)| *loud > 0.0).map_or(0.0, |(_, loud)| {
            ((loud.log10() - low) / (high - low).max(1e-4)).clamp(0.0, 1.0)
        });
        self.open.go(open, shapes.smoothness, dt);
        for (now, (vowel, ..)) in self.shapes.iter_mut().zip(&shapes.shapes) {
            now.go(f32::from(self.vowel == *vowel), shapes.smoothness, dt);
        }
        let all: f32 = self.shapes.iter().map(|s| s.at).sum();
        let mut out: Vec<(usize, f32)> = Vec::new();
        for (now, (_, index, most)) in self.shapes.iter_mut().zip(&shapes.shapes) {
            now.at = if all > 0.0 { now.at / all } else { 0.0 };
            let Some(index) = *index else { continue };
            let weight = now.at * most * self.open.at;
            match out.iter_mut().find(|(i, _)| *i == index) {
                Some((_, w)) => *w += weight,
                None => out.push((index, weight)),
            }
        }
        out
    }
}

/// How loud a sound is, its root mean square.
pub fn loudness(sound: &[f32]) -> f32 {
    (sound.iter().map(|s| s * s).sum::<f32>() / sound.len().max(1) as f32).sqrt()
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A voice at 220 Hz with a vowel's two lowest formants.
    fn sung(formants: [f32; 2], rate: u32, samples: usize) -> Vec<f32> {
        let strength = |f: f32| {
            formants
                .iter()
                .map(|c| 1.0 / (1.0 + ((f - c) / 90.0).powi(2)))
                .sum::<f32>()
                + 0.002
        };
        let at = |i: usize| {
            let t = i as f32 / rate as f32;
            let tone = |n: usize| {
                let f = 220.0 * n as f32;
                strength(f) * (TAU * f * t).sin() / n as f32
            };
            (1..33).map(tone).sum::<f32>()
        };
        (0..samples).map(at).collect()
    }

    #[test]
    fn a_spectrum_finds_its_tone() {
        let tone: Vec<f32> = (0..256).map(|i| (TAU * 20.0 * i as f32 / 256.0).cos()).collect();
        let bins = spectrum(&tone);
        let loudest = (0..128).max_by(|a, b| bins[*a].total_cmp(&bins[*b]));
        assert_eq!(loudest, Some(20));
        assert!((bins[20] - 128.0).abs() < 0.01 && bins[60] < 0.01);
    }

    #[test]
    fn a_mouth_takes_the_shape_it_hears_and_closes() {
        let shape = |v: &str, i| (v.to_owned(), i, 1.0);
        let shapes = Shapes {
            shapes: vec![
                shape("A", Some(34)),
                shape("I", Some(35)),
                shape("U", Some(34)),
                shape("N", None),
            ],
            volume: [-2.5, -1.5],
            smoothness: 0.06,
        };
        let mut speech = Speech::default();
        let mut run =
            |heard: Option<(&str, f32)>| (0..60).map(|_| speech.step(&shapes, heard, 1.0 / 60.0)).last().unwrap();
        let near = |got: Vec<(usize, f32)>, want: [f32; 2]| {
            assert_eq!(got.iter().map(|g| g.0).collect::<Vec<_>>(), [34, 35]);
            assert!(got.iter().zip(want).all(|(g, w)| (g.1 - w).abs() < 1e-3), "{got:?}");
        };
        near(run(Some(("A", 0.1))), [1.0, 0.0]);
        near(run(Some(("I", 0.01))), [0.0, 0.5]);
        near(run(Some(("U", 0.1))), [1.0, 0.0]);
        near(run(Some(("N", 0.1))), [0.0, 0.0]);
        near(run(Some(("A", 0.001))), [0.0, 0.0]);
        near(run(None), [0.0, 0.0]);
    }

    #[test]
    fn a_profile_hears_the_same_vowel_at_any_rate() {
        let Ok(install) = crate::aicomi::shared() else {
            eprintln!("skipped: no AiComi");
            return;
        };
        let profile = Profile::of(&install, 0).unwrap();
        for (vowel, pattern) in &profile.patterns {
            assert!("AIUEO".contains(vowel.as_str()) && pattern.len() == 12);
        }
        let hears = |rate: u32, formants| {
            let sound = sung(formants, rate, profile.samples_at(rate));
            profile.vowel(&sound, rate).unwrap().to_owned()
        };
        assert_eq!(hears(44_100, [900.0, 1500.0]), "A");
        assert_eq!(hears(44_100, [520.0, 900.0]), "O");
        for formants in [
            [900.0, 1500.0],
            [320.0, 2800.0],
            [380.0, 1400.0],
            [550.0, 2300.0],
            [520.0, 900.0],
        ] {
            assert_eq!(hears(44_100, formants), hears(48_000, formants));
        }
        assert_eq!(profile.vowel(&[0.0; 1000], 48_000), None);
    }
}
