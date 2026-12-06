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
