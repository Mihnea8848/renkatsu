// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A clip decoded to samples, and a cache of the clips heard lately.

use crate::fsb5::{Bank, Mode};
use crate::{format, Error, Result};
use std::collections::HashMap;
use std::sync::Arc;

/// A sound as samples between -1 and 1, the channels interleaved.
#[derive(Debug, Clone, PartialEq)]
pub struct Decoded {
    pub rate: u32,
    pub channels: u16,
    pub samples: Arc<[f32]>,
}

impl Decoded {
    pub fn frames(&self) -> usize {
        self.samples.len() / self.channels.max(1) as usize
    }

    pub fn seconds(&self) -> f32 {
        self.frames() as f32 / self.rate.max(1) as f32
    }

    /// Bytes the samples take, for the cache's cap.
    pub fn bytes(&self) -> usize {
        self.samples.len() * std::mem::size_of::<f32>()
    }
}

/// Decodes an AudioClip's sample data as stored: an FSB5 bank (Vorbis or
/// 16-bit PCM), or a plain Ogg Vorbis stream; and a WAV file, as a
/// project's own sounds may be. FMOD's IMA ADPCM, which only some map and
/// ambience clips use, is refused for now.
pub fn decode(bytes: &[u8]) -> Result<Decoded> {
    if bytes.starts_with(b"RIFF") {
        return crate::wav::decode(bytes);
    }
    if bytes.starts_with(b"OggS") {
        let (channels, rate, samples) = crate::vorbis::decode_ogg(bytes)?;
        return Ok(Decoded {
            rate,
            channels,
            samples: samples.into(),
        });
    }
    let bank = Bank::parse(bytes)?;
    let s = bank.subsounds.first().ok_or_else(|| format("FSB5: no subsound"))?;
    let data = &bytes[s.data.clone()];
    let samples: Vec<f32> = match bank.mode {
        Mode::Vorbis => {
            let crc = s
                .vorbis_crc
                .ok_or_else(|| format("FSB5: Vorbis data without its setup CRC"))?;
            crate::vorbis::decode_fsb(data, s.channels, s.rate, s.frames, crc)?
        }
        Mode::Pcm16 => {
            let n = (s.frames as usize * s.channels as usize).min(data.len() / 2);
            data.chunks_exact(2)
                .take(n)
                .map(|c| i16::from_le_bytes([c[0], c[1]]) as f32 / 32768.0)
                .collect()
        }
        mode => return Err(Error::Unsupported(mode.number(), mode.name())),
    };
    Ok(Decoded {
        rate: s.rate,
        channels: s.channels,
        samples: samples.into(),
    })
}

/// Decoded clips by a key (such as bundle and clip name), the least
/// recently used dropped first once they pass a cap in bytes.
pub struct ClipCache {
    cap: usize,
    used: usize,
    clock: u64,
    clips: HashMap<String, (Arc<Decoded>, u64)>,
}

impl ClipCache {
    pub fn new(cap_bytes: usize) -> ClipCache {
        ClipCache {
            cap: cap_bytes,
            used: 0,
            clock: 0,
            clips: HashMap::new(),
        }
    }

    pub fn get(&mut self, key: &str) -> Option<Arc<Decoded>> {
        self.clock += 1;
        let clock = self.clock;
        self.clips.get_mut(key).map(|(clip, used)| {
            *used = clock;
            clip.clone()
        })
    }

    pub fn insert(&mut self, key: &str, clip: Arc<Decoded>) {
        self.clock += 1;
        if let Some((old, _)) = self.clips.remove(key) {
            self.used -= old.bytes();
        }
        self.used += clip.bytes();
        self.clips.insert(key.to_owned(), (clip, self.clock));
        while self.used > self.cap && self.clips.len() > 1 {
            let oldest = self
                .clips
                .iter()
                .filter(|(k, _)| k.as_str() != key)
                .min_by_key(|(_, (_, used))| *used)
                .map(|(k, _)| k.clone());
            let Some(oldest) = oldest else { break };
            if let Some((old, _)) = self.clips.remove(&oldest) {
                self.used -= old.bytes();
            }
        }
    }

    /// The cached clip, or the one `load` gives, kept.
    pub fn get_or_load(&mut self, key: &str, load: impl FnOnce() -> Result<Decoded>) -> Result<Arc<Decoded>> {
        if let Some(clip) = self.get(key) {
            return Ok(clip);
        }
        let clip = Arc::new(load()?);
        self.insert(key, clip.clone());
        Ok(clip)
    }

    pub fn len(&self) -> usize {
        self.clips.len()
    }

    pub fn is_empty(&self) -> bool {
        self.clips.is_empty()
    }

    pub fn bytes(&self) -> usize {
        self.used
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::fsb5::tests::bank;

    #[test]
    fn pcm16_decodes() {
        let data: Vec<u8> = [0i16, 16384, -32768, 32767]
            .iter()
            .flat_map(|s| s.to_le_bytes())
            .collect();
        let d = decode(&bank(2, 8, true, 2, &[], &data)).unwrap();
        assert_eq!((d.rate, d.channels, d.frames()), (44_100, 2, 2));
        assert_eq!(&d.samples[..3], &[0.0, 0.5, -1.0]);
    }

    #[test]
    fn ima_adpcm_is_refused() {
        let err = decode(&bank(7, 8, false, 10, &[], &[0; 36])).unwrap_err();
        assert!(matches!(err, Error::Unsupported(7, "IMA ADPCM")), "{err}");
        assert!(err.to_string().contains("not supported"));
    }

    fn clip(frames: usize) -> Arc<Decoded> {
        Arc::new(Decoded {
            rate: 100,
            channels: 1,
            samples: vec![0.0; frames].into(),
        })
    }

    #[test]
    fn cache_drops_the_least_recently_used() {
        // Room for two clips of 100 frames.
        let mut cache = ClipCache::new(800);
        cache.insert("a", clip(100));
        cache.insert("b", clip(100));
        assert!(cache.get("a").is_some());
        cache.insert("c", clip(100));
        assert!(cache.get("b").is_none());
        assert!(cache.get("a").is_some() && cache.get("c").is_some());
        assert_eq!(cache.bytes(), 800);
        // A clip larger than the cap is still kept, alone.
        cache.insert("d", clip(1000));
        assert_eq!(cache.len(), 1);
    }
}
