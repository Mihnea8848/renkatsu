// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

use anyhow::{anyhow, Context, Result};
use rk_unityfs::class;
use std::path::Path;

/// Decodes one AudioClip of a bundle to a 16-bit WAV file, stretched to
/// `tempo` at its own pitch when that is not 1.
pub fn decode(bundle: &str, clip: &str, out: &Path, tempo: f32) -> Result<()> {
    let game = rk_vfs::Game::open_user(&[])?;
    let obj = game
        .assets
        .find(bundle, clip, Some(class::AUDIO_CLIP), None)
        .ok_or_else(|| anyhow!("no audio clip {clip} in {bundle}"))?;
    let (header, bytes) = game.assets.audio_bytes(&obj)?;
    let mut decoded = rk_audio::decode(&bytes).with_context(|| format!("decoding {clip}"))?;
    if rk_audio::stretch::stretches(tempo) {
        let started = std::time::Instant::now();
        let stretched = rk_audio::stretch::stretch(&decoded, tempo);
        let took = started.elapsed().as_secs_f64() * 1000.0;
        println!(
            "stretched to tempo {tempo}: {:.3} s to {:.3} s in {took:.2} ms ({:.2} ms per second made)",
            decoded.seconds(),
            stretched.seconds(),
            took / f64::from(stretched.seconds().max(1e-6))
        );
        decoded = stretched;
    }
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
        ..rk_audio::Listener::default()
    };
    // Without the characters, his bones a little to the left of hers.
    let place = |a: &rk_chara::sound_cues::Anchor| match a.who {
        Who::Male(_) => [-0.1, 0.8, 0.0],
        Who::Female(_) => [0.1, 0.8, 0.0],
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
        ..rk_audio::Listener::default()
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

/// Plays the female half of H animations one after the other on a silent
/// engine, as cards on a track end to end: her breathing by state through
/// a voice slot, as the game's H scenes pick it, and the position's sound
/// effects, by each card's speed (`@SPEED` after an animation) and
/// stretched to it at their own pitch when `follow` is on; lists when
/// each breath starts.
#[allow(clippy::too_many_arguments)]
pub fn breath(
    animations: &[String],
    follow: bool,
    personality: &str,
    which: usize,
    experience: &str,
    voice_rate: f32,
    seconds: f32,
    seed: u64,
    out: Option<&Path>,
) -> Result<()> {
    use rk_audio::{Engine, SourceId};
    use rk_chara::breath::{Breather, Conditions, Experience, Frame, Heroine, Rng};
    use rk_chara::recordings::{self, Set};
    use rk_chara::sound_cues::{steps, tempo, Clips, CueList, EngineSink, Player, Who};
    use rk_chara::voices::{pitch, VoiceSlot};
    let experience = match experience {
        "first-time" => Experience::FirstTime,
        "inexperienced" => Experience::Inexperienced,
        "experienced" => Experience::Experienced,
        "very" => Experience::Very,
        other => anyhow::bail!("{other}: the experience is first-time, inexperienced, experienced or very"),
    };
    if animations.is_empty() {
        anyhow::bail!("name at least one animation as GROUP/CATEGORY/NUMBER");
    }
    let game = rk_vfs::Game::open_user(&[])?;
    let library = rk_chara::animations::Library::read(&game);
    let mut halves = rk_chara::dan_look::Halves::read(&game);
    halves.add_aicomi(&game);
    // Each animation: its state, half, one pass in seconds, the cue list.
    let mut parts = Vec::new();
    for spec in animations {
        let (spec, speed) = match spec.split_once('@') {
            Some((spec, speed)) => (spec, speed.parse::<f32>().with_context(|| format!("{speed}: a speed"))?),
            None => (spec.as_str(), 1.0),
        };
        let numbers: Vec<i32> = spec.split('/').filter_map(|n| n.parse().ok()).collect();
        let [group, category, number] = numbers[..] else {
            anyhow::bail!("{spec}: an animation is named as GROUP/CATEGORY/NUMBER[@SPEED]");
        };
        let entry = library
            .find(group, category, number)
            .ok_or_else(|| anyhow!("CharaStudio's list has no animation {spec}"))?;
        let half = halves
            .of(&entry.position_controller())
            .filter(|h| h.female)
            .ok_or_else(|| anyhow!("{} is not the female half of an H position", entry.name))?
            .clone();
        let motion = rk_chara::motion::load(
            &game,
            &entry.bundle,
            &entry.controller,
            &entry.state,
            entry.over(),
            &Default::default(),
        )?;
        let pass = motion.duration() / if motion.speed > 0.0 { motion.speed } else { 1.0 };
        let cues = if half.sounds.is_empty() {
            CueList::default()
        } else {
            CueList::read(&game, &half.sounds)
        };
        println!(
            "{} ({}, {}): mode {}, position {}, one pass {:.3} s, speed {speed}",
            entry.name, entry.override_controller, entry.state, half.position.0, half.position.1, pass
        );
        parts.push((entry.state.clone(), half, pass, motion.loops(), cues, speed));
    }
    let voice = recordings::voice(personality).ok_or_else(|| anyhow!("{personality}: no such voice"))?;
    let pitch = pitch(voice_rate);
    let listener = rk_audio::Listener {
        position: [0.0, 1.0, 1.5],
        right: [1.0, 0.0, 0.0],
        ..rk_audio::Listener::default()
    };
    let head = [0.1, 1.0, 0.0];
    let place = |a: &rk_chara::sound_cues::Anchor| match a.who {
        Who::Male(_) => [-0.1, 0.8, 0.0],
        Who::Female(_) => [0.1, 0.8, 0.0],
        Who::Map => [0.0; 3],
    };
    let mut engine = Engine::null();
    engine.set_listener(listener);
    let mut clips = Clips::default();
    let mut player: Player<u8, SourceId> = Player::new();
    let mut slot = VoiceSlot::default();
    let mut her = Breather::default();
    let mut rng = Rng::new(seed);
    let mut lists = std::collections::HashMap::new();
    let fps = 60.0;
    let rate = 48_000;
    let frames = (seconds * fps).round() as usize;
    let share = seconds / parts.len() as f32;
    let (mut samples, mut made, mut effects, mut breaths) = (Vec::new(), 0usize, 0usize, 0usize);
    let mut problems = Vec::new();
    let mut last = None;
    for frame in 0..=frames {
        let time = frame as f32 / fps;
        let mut sink = EngineSink {
            engine: &mut engine,
            game: &game,
            clips: &mut clips,
            place,
            tempo: 1.0,
            draw: 0,
            shorts: false,
            problems: Vec::new(),
        };
        // The stretches of time this frame plays, each on the card under
        // its end, from the card's start when the card started within it.
        for step in steps(last, time, (0.0, seconds)) {
            if step.cut {
                player.stop(&mut sink);
            }
            let at = ((step.to / share) as usize).min(parts.len() - 1);
            let (state, half, pass, loops, cues, speed) = &parts[at];
            let start = at as f32 * share;
            let point = |since: f32| {
                let normalized = if *pass > 0.0 { since * speed / pass } else { 0.0 };
                if *loops {
                    normalized.rem_euclid(1.0)
                } else {
                    normalized.clamp(0.0, 1.0)
                }
            };
            let (old, now) = (point(step.from.max(start) - start), point(step.to - start));
            sink.tempo = tempo(*speed, follow);
            for cue in player.cross(0, &half.sounds, cues, state, old, now, &mut sink) {
                effects += 1;
                println!(
                    "{time:7.3} s  {:<12} sound  {} at {} (tempo {})",
                    state, cue.clip.name, cue.at, sink.tempo
                );
            }
        }
        last = Some(time);
        problems.append(&mut sink.problems);
        let at = ((time / share) as usize).min(parts.len() - 1);
        let (state, half, pass, loops, _, speed) = &parts[at];
        let known = half.known_to(Set::of(voice).0);
        let lists = lists.entry((known.mode, known.id)).or_insert_with(|| {
            let started = std::time::Instant::now();
            let read = rk_chara::breath::Lists::read(&game, voice, known);
            println!(
                "lists of ({}, {}) read in {:.0?}",
                known.mode,
                known.id,
                started.elapsed()
            );
            read
        });
        let f = Frame {
            lists,
            state,
            pass: if *loops {
                ((time - at as f32 * share) * speed / pass.max(1e-3)) as i32
            } else {
                0
            },
            conditions: Conditions::scene(lists.known.voices, which),
            heroine: Heroine::of(experience),
            speaking: slot.is_playing(&engine),
            dt: 1.0 / fps,
        };
        if let Some(pick) = her.tick(&f, &mut rng) {
            match clips.get(&game, &pick.breath.clip_ref()) {
                Ok(Some(clip)) => {
                    let length = clip.seconds() / pitch;
                    if slot.play(&mut engine, clip, pick.breath.clip_ref(), pitch, head) {
                        breaths += 1;
                        println!(
                            "{time:7.3} s  {:<12} breath {:>3} (group {}, column {}{}) {} {:.2} s  {}",
                            state,
                            pick.breath.id,
                            pick.breath.group,
                            pick.column,
                            if pick.linked { ", linked" } else { "" },
                            pick.breath.clip,
                            length,
                            pick.breath.text
                        );
                    }
                }
                Ok(None) => {}
                Err(e) => problems.push(e),
            }
        }
        let until = (((frame + 1) as f64 / fps as f64) * rate as f64).round() as usize;
        let until = until.min((seconds as f64 * rate as f64).round() as usize);
        if until > made {
            let mut block = vec![0.0; (until - made) * 2];
            engine.render(&mut block, 2, rate);
            samples.extend_from_slice(&block);
            made = until;
        }
    }
    for p in &problems {
        eprintln!("{p}");
    }
    println!("{breaths} breaths and {effects} sound effects in {seconds} s ({personality}, {experience:?}, pitch {pitch:.4})");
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
