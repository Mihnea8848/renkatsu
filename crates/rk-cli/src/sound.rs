// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

use anyhow::{anyhow, Context, Result};
use rk_unityfs::class;
use std::path::Path;

/// Decodes one AudioClip of a bundle to a 16-bit WAV file.
pub fn decode(bundle: &str, clip: &str, out: &Path) -> Result<()> {
    let game = rk_vfs::Game::open_user(&[])?;
    let obj = game
        .assets
        .find(bundle, clip, Some(class::AUDIO_CLIP), None)
        .ok_or_else(|| anyhow!("no audio clip {clip} in {bundle}"))?;
    let (header, bytes) = game.assets.audio_bytes(&obj)?;
    let decoded = rk_audio::decode(&bytes).with_context(|| format!("decoding {clip}"))?;
    std::fs::write(out, rk_audio::wav::encode(&decoded)).with_context(|| format!("writing {}", out.display()))?;
    // On the 16-bit scale, as FMOD's own decode gives it.
    let (mut peak, mut sum) = (0i32, 0f64);
    for &s in decoded.samples.iter() {
        let i = rk_audio::wav::to_i16(s) as i32;
        peak = peak.max(i.abs());
        sum += (i * i) as f64;
    }
    let rms = (sum / decoded.samples.len().max(1) as f64).sqrt();
    println!(
        "{}: {} frames, {} ch, {} Hz, {:.3} s (clip says {:.3} s); RMS {:.2}, peak {} (16-bit)",
        header.name,
        decoded.frames(),
        decoded.channels,
        decoded.rate,
        decoded.seconds(),
        header.length,
        rms,
        peak,
    );
    Ok(())
}

/// Plays an H animation's sound effects on a silent engine, from where a
/// viewer 1.5 m in front of the pair hears them, and lists what fired.
pub fn cues(animation: &str, seconds: f32, out: Option<&Path>) -> Result<()> {
    use rk_chara::sound_cues::{mixdown, CueList, Who};
    let game = rk_vfs::Game::open_user(&[])?;
    let numbers: Vec<i32> = animation.split('/').filter_map(|n| n.parse().ok()).collect();
    let [group, category, number] = numbers[..] else {
        anyhow::bail!("{animation}: an animation is named as GROUP/CATEGORY/NUMBER");
    };
    let library = rk_chara::animations::Library::read(&game);
    let entry = library
        .find(group, category, number)
        .ok_or_else(|| anyhow!("CharaStudio's list has no animation {animation}"))?;
    let halves = rk_chara::dan_look::Halves::read(&game);
    let half = halves
        .of(&entry.override_controller)
        .filter(|h| !h.sounds.is_empty())
        .ok_or_else(|| anyhow!("{} is not an H position with sounds", entry.name))?;
    let list = CueList::read(&game, &half.sounds);
    let motion = rk_chara::motion::load(
        &game,
        &entry.bundle,
        &entry.controller,
        &entry.state,
        entry.over(),
        &Default::default(),
    )?;
    let pass = motion.duration() / if motion.speed > 0.0 { motion.speed } else { 1.0 };
    println!(
        "{} ({}, {}): list {}, one pass {:.3} s",
        entry.name, entry.override_controller, entry.state, half.sounds, pass
    );
    let listener = rk_audio::Listener {
        position: [0.0, 1.0, 1.5],
        right: [1.0, 0.0, 0.0],
    };
    // Without the characters, his bones a little to the left of hers.
    let place = |a: &rk_chara::sound_cues::Anchor| match a.who {
        Who::Male => [-0.1, 0.8, 0.0],
        Who::Female => [0.1, 0.8, 0.0],
        Who::Map => [0.0; 3],
    };
    let rate = 48_000;
    let (fired, samples, problems) = mixdown(
        &game,
        &list,
        &entry.state,
        pass,
        motion.loops(),
        seconds,
        60.0,
        rate,
        listener,
        place,
    );
    for p in &problems {
        eprintln!("{p}");
    }
    for f in &fired {
        println!(
            "{:7.3} s  {:<8} at {:<5} {:?} {}",
            f.time, f.cue.clip.name, f.cue.at, f.cue.anchor.who, f.cue.anchor.bone
        );
    }
    println!("{} sounds in {seconds} s", fired.len());
    if let Some(out) = out {
        let mix = rk_audio::Decoded {
            rate,
            channels: 2,
            samples: samples.into(),
        };
        std::fs::write(out, rk_audio::wav::encode(&mix)).with_context(|| format!("writing {}", out.display()))?;
        println!("wrote {}", out.display());
    }
    Ok(())
}

/// Lists CharaStudio's voice library, or plays lines of it as a play
/// list on a silent engine and prints when each starts and the mouth's
/// open rate through them.
pub fn voices(lines: &[String], voice_rate: f32, repeat: &str, seconds: Option<f32>, out: Option<&Path>) -> Result<()> {
    use rk_chara::voices::{category_label, mixdown, pitch, Repeat, VoiceLibrary};
    let game = rk_vfs::Game::open_user(&[])?;
    let library = VoiceLibrary::read(&game);
    if lines.is_empty() {
        for (group, name) in &library.groups {
            println!("{group:3} {name}");
            for (category, name) in library.categories(*group) {
                let count = library.lines(*group, category).count();
                println!("    {group}/{category:<3} {} ({count} lines)", category_label(name));
            }
        }
        println!("{} lines", library.len());
        return Ok(());
    }
    let mut list = Vec::new();
    for spec in lines {
        let numbers: Vec<i32> = spec.split('/').filter_map(|n| n.parse().ok()).collect();
        let [group, category, number] = numbers[..] else {
            anyhow::bail!("{spec}: a line is named as GROUP/CATEGORY/NUMBER");
        };
        let line = library
            .line(group, category, number)
            .ok_or_else(|| anyhow!("CharaStudio's library has no line {spec}"))?;
        list.push(line.clone());
    }
    let repeat = match repeat {
        "none" => Repeat::None,
        "all" => Repeat::All,
        "one" => Repeat::One,
        other => anyhow::bail!("{other}: the repeat is none, all or one"),
    };
    let pitch = pitch(voice_rate);
    // Until the list ends: the clips' lengths at the pitch, and a second.
    let seconds = match seconds {
        Some(s) => s,
        None => {
            let mut clips = rk_chara::sound_cues::Clips::default();
            let total: f32 = list
                .iter()
                .filter_map(|l| clips.get(&game, &l.clip_ref()).ok().flatten())
                .map(|c| c.seconds() / pitch)
                .sum();
            total + 1.0
        }
    };
    let listener = rk_audio::Listener {
        position: [0.0, 1.4, 1.0],
        right: [1.0, 0.0, 0.0],
    };
    let rate = 48_000;
    let run = mixdown(
        &game,
        &list,
        repeat,
        pitch,
        seconds,
        30.0,
        rate,
        listener,
        [0.0, 1.4, 0.0],
    );
    for p in &run.problems {
        eprintln!("{p}");
    }
    println!("pitch {pitch:.4}");
    for said in &run.said {
        println!(
            "{:7.3} s  {}/{}/{} ({:.2} s)  {} {}  {}",
            said.time,
            said.line.group,
            said.line.category,
            said.line.number,
            said.seconds,
            said.line.bundle,
            said.line.clip,
            said.line.text
        );
    }
    // The mouth by tenths of a second: the most it opened in each.
    println!("mouth open, the most in each 0.1 s:");
    for chunk in run.lip.chunks(3) {
        let most = chunk
            .iter()
            .filter_map(|(_, v)| *v)
            .fold(None, |m: Option<f32>, v| Some(m.map_or(v, |m| m.max(v))));
        match most {
            Some(v) => println!(
                "{:7.2} s  {v:.3} {}",
                chunk[0].0,
                "#".repeat((v * 40.0).round() as usize)
            ),
            None => println!("{:7.2} s  -", chunk[0].0),
        }
    }
    if let Some(out) = out {
        let mix = rk_audio::Decoded {
            rate,
            channels: 2,
            samples: run.samples.into(),
        };
        std::fs::write(out, rk_audio::wav::encode(&mix)).with_context(|| format!("writing {}", out.display()))?;
        println!("wrote {}", out.display());
    }
    Ok(())
}
