// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A face's patterns as words. Each kind of head numbers its eyebrow, eye
//! and mouth patterns its own way, so a face made on one goes to another by
//! what its patterns show: the same one, or the closest the head has.

use crate::face::{self, Face, Rig};
use serde::{Deserialize, Serialize};

/// The names of a face's patterns.
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
pub struct Words {
    pub eyebrows: String,
    pub eyes: String,
    pub mouth: String,
}

/// More patterns than any head has.
const MOST: i32 = 64;

/// Which patterns are alike is judged by eye, from both heads side by side.
type Near = [(&'static str, &'static [&'static str])];

const EYEBROWS: &Near = &[
    ("Bored", &["Lowered"]),
    ("Cross left", &["Angry"]),
    ("Cross right", &["Angry"]),
    ("Dejected", &["Lonely"]),
    ("Doubtful", &["Uneasy"]),
    ("Doubtful left", &["Doubtful"]),
    ("Doubtful right", &["Doubtful"]),
    ("Fed up", &["Thinking left"]),
    ("Lonely", &["Dejected"]),
    ("Lowered", &["Bored"]),
    ("Serious", &["Angry"]),
    ("Startled", &["Surprised"]),
    ("Surprised", &["Startled"]),
    ("Thinking left", &["Fed up"]),
    ("Thinking right", &["Fed up"]),
    ("Uneasy", &["Doubtful"]),
];

const EYES: &Near = &[
    ("Aching", &["Lonely"]),
    ("Bored", &["Displeased"]),
    ("Cartoon angry", &["Shut tight"]),
    ("Cartoon closed", &["Squeezed shut"]),
    ("Cartoon wink", &["Cartoon wink left"]),
    ("Cartoon wink left", &["Left shut tight", "Cartoon wink"]),
    ("Cartoon wink right", &["Right shut tight", "Cartoon wink"]),
    ("Crying", &["Tearful"]),
    ("Dejected", &["Lonely"]),
    ("Disgusted", &["Displeased"]),
    ("Displeased", &["Bored"]),
    ("Doubtful", &["Thinking"]),
    ("Flat line", &["Flat lines"]),
    ("Flat lines", &["Flat line"]),
    ("Flustered", &["Default"]),
    ("Hearts, still", &["Hearts"]),
    ("Left shut tight", &["Cartoon wink left"]),
    ("Left shut tight 2", &["Cartoon wink left"]),
    ("Lonely", &["Sad"]),
    ("Pained", &["Displeased"]),
    ("Right shut tight", &["Cartoon wink right"]),
    ("Right shut tight 2", &["Cartoon wink right"]),
    ("Sad", &["Lonely"]),
    ("Serious", &["Angry"]),
    ("Shut tight", &["Squeezed shut"]),
    ("Shut tight 2", &["Squeezed shut"]),
    ("Shy", &["Lonely"]),
    ("Slight smile", &["Smile 2"]),
    ("Smile 2", &["Slight smile"]),
    ("Sparkle", &["Stars"]),
    ("Sparkling eyes", &["Stars"]),
    ("Squeezed shut", &["Shut tight"]),
    ("Stars", &["Sparkle"]),
    ("Swirls", &["Swirls 1"]),
    ("Swirls 1", &["Swirls"]),
    ("Swirls 2", &["Swirls"]),
    ("Swirls 3", &["Swirls"]),
    ("Swirls, still", &["Swirls 1"]),
    ("Tearful", &["Crying"]),
    ("Thinking", &["Doubtful"]),
    ("Troubled", &["Lonely"]),
    ("Unimpressed", &["Bored"]),
];

const MOUTHS: &Near = &[
    ("A", &["A, large"]),
    ("A, large", &["A"]),
    ("A, small", &["A"]),
    ("Angry 2", &["Angry"]),
    ("Angry, small", &["Angry 2"]),
    ("Cartoon grin", &["Grin"]),
    ("Disgusted", &["Displeased"]),
    ("E", &["E, large"]),
    ("E, large", &["E"]),
    ("E, small", &["E"]),
    ("Excited", &["Smile"]),
    ("Excited, small", &["Smile, small"]),
    ("Excited, smaller", &["Smile, small"]),
    ("Fed up", &["Displeased"]),
    ("Grin", &["Cartoon grin"]),
    ("Happy", &["Smile"]),
    ("Happy, small", &["Smile, small"]),
    ("Happy, smaller", &["Smile, small"]),
    ("I", &["I, large"]),
    ("I, large", &["I"]),
    ("I, small", &["I"]),
    ("Licking, tongue out", &["Licking"]),
    ("N, large", &["Default"]),
    ("N, small", &["Default"]),
    ("O", &["O, large"]),
    ("O, large", &["O"]),
    ("O, small", &["O"]),
    ("Open, tongue out", &["Tongue out"]),
    ("Serious 2", &["Serious, small"]),
    ("Serious, small", &["Serious 2"]),
    ("Smile, small", &["Happy, small"]),
    ("Startled", &["Surprised"]),
    ("Startled, small", &["Surprised, small"]),
    ("Surprised", &["Startled"]),
    ("Surprised, small", &["Startled, small"]),
    ("Tongue out left", &["Tongue out"]),
    ("Tongue out right", &["Tongue out"]),
    ("U", &["U, large"]),
    ("U, large", &["U"]),
    ("U, small", &["U"]),
];

fn closest(word: &str, near: &Near, name: impl Fn(i32) -> Option<&'static str>) -> Option<i32> {
    let find = |word: &str| (0..MOST).find(|n| name(*n) == Some(word));
    find(word).or_else(|| {
        let (_, others) = near.iter().find(|(of, _)| *of == word)?;
        others.iter().find_map(|other| find(other))
    })
}

impl Words {
    /// The patterns of a face in Koikatsu's numbers, as its plugins' presets
    /// have them.
    pub fn of_koikatsu(face: &Face) -> Self {
        let word = |name: Option<&str>| name.unwrap_or_default().to_owned();
        Self {
            eyebrows: word(face::eyebrow_label(face.eyebrows)),
            eyes: word(face::eye_label(face.eyes)),
            mouth: word(face::mouth_label(face.mouth)),
        }
    }

    /// The patterns of a face on `rig`'s head.
    pub fn of(rig: &Rig, face: &Face) -> Self {
        let word = |name: Option<&str>| name.unwrap_or_default().to_owned();
        Self {
            eyebrows: word(rig.eyebrow_name(face.eyebrows)),
            eyes: word(rig.eye_name(face.eyes)),
            mouth: word(rig.mouth_name(face.mouth)),
        }
    }

    /// `face` with these patterns in the numbers of `rig`'s head. One no
    /// word is known for keeps its number.
    pub fn on(&self, rig: &Rig, face: Face) -> Face {
        let number = |word: &str, near, own: i32, name: &dyn Fn(i32) -> Option<&'static str>| {
            if word.is_empty() || name(own) == Some(word) {
                return own;
            }
            closest(word, near, name).unwrap_or(0)
        };
        Face {
            eyebrows: number(&self.eyebrows, EYEBROWS, face.eyebrows, &|n| rig.eyebrow_name(n)),
            eyes: number(&self.eyes, EYES, face.eyes, &|n| rig.eye_name(n)),
            mouth: number(&self.mouth, MOUTHS, face.mouth, &|n| rig.mouth_name(n)),
            ..face
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::aicomi::face as aicomi;

    type Name = fn(i32) -> Option<&'static str>;

    #[test]
    fn every_pattern_has_its_like_on_the_other_head() {
        let tables: [(&Near, Name, Name); 3] = [
            (EYEBROWS, face::eyebrow_label, aicomi::eyebrow_label),
            (EYES, face::eye_label, aicomi::eye_label),
            (MOUTHS, face::mouth_label, aicomi::mouth_label),
        ];
        // What neither has anything like shows as the default.
        let plain = [
            "Happy",
            "Smug",
            "Upright lines",
            "Blank look",
            "Round eyes",
            "Ovals",
            "Cat eyes",
            "Crossed out",
            "Blacked out",
        ];
        for (near, koikatsu, aicomi) in tables {
            for (from, to) in [(koikatsu, aicomi), (aicomi, koikatsu)] {
                for word in (0..MOST).filter_map(from) {
                    let found = closest(word, near, to);
                    assert!(found.is_some() || plain.contains(&word), "{word}");
                }
            }
            for (word, others) in near {
                let known = |w: &str| (0..MOST).any(|n| koikatsu(n) == Some(w) || aicomi(n) == Some(w));
                assert!(known(word) && others.iter().all(|w| known(w)), "{word}");
            }
        }
    }
}
