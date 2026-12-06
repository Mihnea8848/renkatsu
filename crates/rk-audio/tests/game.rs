// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Decodes clips of the installed game and compares them with FMOD's own
//! decode of the same clips (numbers in notes/research/sound-backend-plan.md,
//! 1.3). Skips without a game folder.

use rk_audio::wav::to_i16;
use rk_unityfs::class;

fn clip(game: &rk_vfs::Game, bundle: &str, name: &str) -> (rk_unityfs::objects::AudioClip, rk_audio::Decoded) {
    let obj = game
        .assets
        .find(bundle, name, Some(class::AUDIO_CLIP), None)
        .unwrap_or_else(|| panic!("no {name} in {bundle}"));
    let (header, bytes) = game.assets.audio_bytes(&obj).unwrap();
    (header, rk_audio::decode(&bytes).unwrap())
}

fn rms_peak(samples: &[f32]) -> (f64, i32) {
    let i: Vec<i32> = samples.iter().map(|&s| to_i16(s) as i32).collect();
    let rms = (i.iter().map(|&x| (x * x) as f64).sum::<f64>() / i.len() as f64).sqrt();
    (rms, i.iter().map(|x| x.abs()).max().unwrap_or(0))
}

#[test]
fn game_clips_decode_as_fmod_does() {
    let Ok(cfg) = rk_core::Config::load() else { return };
    let game = rk_vfs::Game::open(&cfg).unwrap();

    // An effect, its samples in the .resource file beside the bundle.
    let (header, d) = clip(&game, "sound/data/se/h/00/00_00.unity3d", "khse_04");
    assert_eq!(header.resource.as_ref().unwrap().offset, 322_912);
    assert_eq!((d.frames(), d.channels, d.rate), (23_445, 2, 44_100));
    assert!((d.seconds() - header.length).abs() < 1e-3);
    let first: Vec<i32> = d.samples[..6].iter().map(|&s| to_i16(s) as i32).collect();
    for (got, want) in first.iter().zip([-16, -23, -32, -34, -28, -30]) {
        assert!((got - want).abs() <= 2, "first samples {first:?}");
    }
    let (rms, peak) = rms_peak(&d.samples);
    eprintln!("khse_04: RMS {rms:.2} (FMOD 208.47), peak {peak} (FMOD 1587)");
    assert!((rms - 208.47).abs() <= 1.0);
    assert!((peak - 1587).abs() <= 2);

    // A voice, its samples in a node of the same bundle.
    let (header, d) = clip(&game, "sound/data/pcm/c00/h/00_00.unity3d", "h_hh_00_02_117");
    assert!(header.resource.as_ref().unwrap().path.starts_with("archive:/"));
    assert_eq!((d.frames(), d.channels, d.rate), (207_583, 1, 22_050));
    let nonzero = d.samples.iter().position(|&s| to_i16(s) != 0).unwrap();
    let (rms, _) = rms_peak(&d.samples);
    eprintln!("h_hh_00_02_117: first non-zero {nonzero} (FMOD 547), RMS {rms:.2} (FMOD 8806.07)");
    assert_eq!(nonzero, 547);
    assert!((rms - 8806.07).abs() <= 1.0);
}

/// Opens the system's default output and lets the device's callback run a
/// short silent clip to its end. Needs a sound device, so it runs only when
/// asked: `cargo test -p rk-audio -- --ignored`.
#[test]
#[ignore]
fn default_device_runs_the_mixer() {
    let mut engine = rk_audio::Engine::new(None);
    engine.set_volumes(rk_audio::Volumes {
        master: 0.0,
        ..Default::default()
    });
    let clip = std::sync::Arc::new(rk_audio::Decoded {
        rate: 48_000,
        channels: 1,
        samples: vec![0.0; 4_800].into(),
    });
    let id = engine
        .play(clip, rk_audio::PlayParams::new(rk_audio::Bus::Effects))
        .unwrap();
    assert!(engine.is_open(), "{:?}", engine.poll());
    std::thread::sleep(std::time::Duration::from_millis(600));
    assert!(!engine.is_playing(id), "the device did not pull samples");
    assert!(engine.poll().is_none());
    for d in rk_audio::output_devices() {
        eprintln!("{} ({})", d.name, d.id);
    }
}
