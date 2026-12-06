// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! 16-bit PCM WAV files, to listen to a decoded clip.

use crate::clip::Decoded;

/// A sample between -1 and 1 as a 16-bit one, clamped only here. Cut
/// towards zero, as FMOD's own conversion does: the first sample of a
/// voice that is not 0 is then where FMOD's is.
pub fn to_i16(s: f32) -> i16 {
    (s * 32768.0).clamp(-32768.0, 32767.0) as i16
}

/// The clip as a WAV file's bytes.
pub fn encode(clip: &Decoded) -> Vec<u8> {
    let channels = clip.channels as u32;
    let data = clip.samples.len() as u32 * 2;
    let mut b = Vec::with_capacity(44 + data as usize);
    b.extend_from_slice(b"RIFF");
    b.extend_from_slice(&(36 + data).to_le_bytes());
    b.extend_from_slice(b"WAVEfmt ");
    b.extend_from_slice(&16u32.to_le_bytes());
    b.extend_from_slice(&1u16.to_le_bytes());
    b.extend_from_slice(&(channels as u16).to_le_bytes());
    b.extend_from_slice(&clip.rate.to_le_bytes());
    b.extend_from_slice(&(clip.rate * channels * 2).to_le_bytes());
    b.extend_from_slice(&((channels * 2) as u16).to_le_bytes());
    b.extend_from_slice(&16u16.to_le_bytes());
    b.extend_from_slice(b"data");
    b.extend_from_slice(&data.to_le_bytes());
    for &s in clip.samples.iter() {
        b.extend_from_slice(&to_i16(s).to_le_bytes());
    }
    b
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn header_and_samples() {
        let clip = Decoded {
            rate: 22_050,
            channels: 1,
            samples: vec![0.0, 1.0, -1.0].into(),
        };
        let b = encode(&clip);
        assert_eq!(b.len(), 44 + 6);
        assert_eq!(&b[..4], b"RIFF");
        assert_eq!(u32::from_le_bytes(b[24..28].try_into().unwrap()), 22_050);
        assert_eq!(&b[44..], &[0, 0, 0xFF, 0x7F, 0, 0x80]);
    }
}
