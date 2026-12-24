// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The kinds of sound file: each gives the same tone, from any place in it.

use rk_audio::sound::{Reader, Sound};
use std::sync::Arc;

/// How far two sounds are apart at the most, and on average.
fn apart(a: &[f32], b: &[f32]) -> (f32, f32) {
    let all = a.iter().zip(b).map(|(a, b)| (a - b).abs());
    let (most, sum) = all.fold((0.0f32, 0.0f64), |(m, s), d| (m.max(d), s + f64::from(d)));
    (most, (sum / a.len().max(1) as f64) as f32)
}

/// Frames read here and there are those read in order.
fn seeks(bytes: &[u8], name: &str) {
    let sound = Arc::new(Sound::open(bytes).unwrap());
    let frames = sound.frames();
    let mut reader = Reader::new(sound.clone());
    let all: Vec<[f32; 2]> = (0..frames).map(|k| reader.frame(k)).collect();
    let places = [0.8, 0.1, 0.5, 0.52, 0.499, 0.0, 0.93].map(|p| (frames as f64 * p) as i64);
    for from in places.into_iter().chain([frames - 100]) {
        let mut fresh = Reader::new(sound.clone());
        for reader in [&mut reader, &mut fresh] {
            for k in from..(from + 3000).min(frames) {
                let (got, want) = (reader.frame(k), all[k as usize]);
                // Opus takes a moment until it is the same to the last bit.
                let near = got.iter().zip(want).all(|(g, w)| (g - w).abs() < 0.004);
                assert!(near, "{name}: frame {k}, read from {from}: {got:?}, not {want:?}");
            }
        }
    }
    assert_eq!(reader.frame(-1), [0.0; 2]);
    assert_eq!(reader.frame(frames), [0.0; 2]);
}

#[test]
fn every_format_plays_from_anywhere() {
    let tone = rk_audio::decode(include_bytes!("tone.ogg")).unwrap();
    let files: [(&str, &[u8]); 4] = [
        ("opus", include_bytes!("tone.opus")),
        ("mp3", include_bytes!("tone.mp3")),
        ("mp2", include_bytes!("tone.mp2")),
        ("flac", include_bytes!("tone.flac")),
    ];
    seeks(include_bytes!("tone.ogg"), "ogg");
    for (name, bytes) in files {
        let sound = Sound::open(bytes).unwrap();
        assert!((sound.seconds() - 2.0).abs() < 0.1, "{name}: {} s", sound.seconds());
        assert!(sound.bytes() < 200_000, "{name}: {}", sound.bytes());
        seeks(bytes, name);
        let whole = rk_audio::decode(bytes).unwrap();
        assert_eq!(whole.channels, 2, "{name}");
        if name == "flac" {
            assert!(apart(&whole.samples, &tone.samples).0 < 0.0001);
        }
        // As loud as the tone it was made from.
        let loud = |s: &[f32]| (s.iter().map(|s| s * s).sum::<f32>() / s.len() as f32).sqrt();
        let (is, was) = (loud(&whole.samples), loud(&tone.samples));
        assert!((is / was - 1.0).abs() < 0.06, "{name}: {is}, not {was}");
        // Cut short or broken, it ends without a panic.
        for cut in [0, 3, 30, 200, bytes.len() / 2] {
            let _ = rk_audio::decode(&bytes[..cut]);
        }
        let mut broken = bytes.to_vec();
        broken.iter_mut().skip(300).step_by(97).for_each(|b| *b ^= 0x55);
        let _ = rk_audio::decode(&broken);
        // A tag in front is no part of the sound.
        if matches!(name, "flac" | "mp3") {
            let mut tagged = b"ID3\x04\0\0\0\0\x01\0".to_vec();
            tagged.extend([0; 128]);
            tagged.extend(bytes);
            assert_eq!(rk_audio::decode(&tagged).unwrap(), whole, "{name}");
        }
    }
    for other in [&b"notes"[..], b"", b"OggS", b"ID3", b"fLaC"] {
        assert!(Sound::open(other).is_err());
    }
}

/// Every file `x.mp3` in the folder `RK_SOUNDS` that has its samples as
/// ffmpeg reads them beside it, in `x.mp3.wav`.
#[test]
#[ignore = "needs a folder of sounds"]
fn sounds_are_as_ffmpeg_reads_them() {
    let Ok(folder) = std::env::var("RK_SOUNDS") else { return };
    let mut files: Vec<_> = std::fs::read_dir(folder).unwrap().map(|e| e.unwrap().path()).collect();
    files.sort();
    for path in files {
        let mut beside = path.clone().into_os_string();
        beside.push(".wav");
        let Ok(want) = std::fs::read(&beside) else { continue };
        let want = rk_audio::decode(&want).unwrap();
        let bytes = std::fs::read(&path).unwrap();
        let name = path.file_name().unwrap().to_string_lossy();
        let begun = std::time::Instant::now();
        let sound = Sound::open(&bytes).unwrap();
        let opened = begun.elapsed();
        let got = rk_audio::decode(&bytes).unwrap();
        let decoded = begun.elapsed() - opened;
        let (most, mean) = apart(&got.samples, &want.samples);
        println!(
            "{name}: {} Hz, {} frames, ffmpeg {} ({} Hz), apart {most:.5} at most, {mean:.6} on average; opened in {opened:.1?}, {:.0} times faster than it plays",
            got.rate, got.frames(), want.frames(), want.rate,
            sound.seconds() / decoded.as_secs_f64(),
        );
        seeks(&bytes, &name);
    }
}
