// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The numbers of a face's patterns. Every character takes Koikatsu's, so a
//! face means the same on all of them; what only AiComi's heads have counts
//! from [`AICOMI`]. Each head turns them into its own and shows the closest
//! pattern it has.

use crate::{aicomi, face};

pub const AICOMI: i32 = 1000;

/// More patterns than any head has.
const MOST: i32 = 64;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    Eyebrows,
    Eyes,
    Mouth,
}

type Name = fn(i32) -> Option<&'static str>;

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

impl Kind {
    fn koikatsu(self) -> Name {
        match self {
            Kind::Eyebrows => face::eyebrow_label,
            Kind::Eyes => face::eye_label,
            Kind::Mouth => face::mouth_label,
        }
    }

    fn aicomi(self) -> Name {
        match self {
            Kind::Eyebrows => aicomi::face::eyebrow_label,
            Kind::Eyes => aicomi::face::eye_label,
            Kind::Mouth => aicomi::face::mouth_label,
        }
    }

    fn near(self) -> &'static Near {
        match self {
            Kind::Eyebrows => EYEBROWS,
            Kind::Eyes => EYES,
            Kind::Mouth => MOUTHS,
        }
    }

    pub fn name(self, pattern: i32) -> Option<&'static str> {
        if pattern < AICOMI {
            self.koikatsu()(pattern)
        } else {
            self.aicomi()(pattern - AICOMI)
        }
    }

    /// The number everywhere of a pattern AiComi's heads number `own`.
    pub fn of_aicomi(self, own: i32) -> i32 {
        self.aicomi()(own)
            .and_then(|word| find(word, self.koikatsu()))
            .unwrap_or(AICOMI + own)
    }

    /// The number AiComi's heads have for a pattern or its closest.
    pub fn on_aicomi(self, pattern: i32) -> i32 {
        if pattern >= AICOMI {
            return pattern - AICOMI;
        }
        self.closest(pattern, self.aicomi())
    }

    /// The number Koikatsu's heads have for a pattern or its closest.
    pub fn on_koikatsu(self, pattern: i32) -> i32 {
        if pattern < AICOMI {
            return pattern;
        }
        self.closest(pattern, self.koikatsu())
    }

    fn closest(self, pattern: i32, name: Name) -> i32 {
        self.name(pattern)
            .and_then(|word| closest(word, self.near(), name))
            .unwrap_or(0)
    }
}

fn find(word: &str, name: Name) -> Option<i32> {
    (0..MOST).find(|n| name(*n) == Some(word))
}

fn closest(word: &str, near: &Near, name: Name) -> Option<i32> {
    find(word, name).or_else(|| {
        let (_, others) = near.iter().find(|(of, _)| *of == word)?;
        others.iter().find_map(|other| find(other, name))
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    const KINDS: [Kind; 3] = [Kind::Eyebrows, Kind::Eyes, Kind::Mouth];

    #[test]
    fn a_pattern_means_the_same_on_every_head() {
        assert_eq!(Kind::Mouth.name(21), Some("Licking"));
        assert_eq!(Kind::Mouth.on_koikatsu(21), 21);
        assert_eq!(aicomi::face::mouth_label(Kind::Mouth.on_aicomi(21)), Some("Licking"));
        for kind in KINDS {
            assert_eq!((kind.on_aicomi(0), kind.of_aicomi(0)), (0, 0));
            for own in (0..MOST).filter(|n| kind.aicomi()(*n).is_some()) {
                assert_eq!(kind.on_aicomi(kind.of_aicomi(own)), own, "{kind:?} {own}");
                assert_eq!(kind.name(kind.of_aicomi(own)), kind.aicomi()(own));
            }
        }
    }

    #[test]
    fn every_pattern_has_its_like_on_the_other_head() {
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
        for kind in KINDS {
            let (near, koikatsu, aicomi) = (kind.near(), kind.koikatsu(), kind.aicomi());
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
