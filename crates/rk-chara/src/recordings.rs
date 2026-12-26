// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The voices characters speak and breathe with. A voice is the recordings
//! of one personality, and any character can have any of them. Some
//! personalities were recorded twice, by two actresses: the second is a
//! voice of its own, `tomboy_2`.
//!
//! In a running program a voice is a number, the one its files go by; a
//! scene or a card keeps its word.

use crate::aicomi::profile::PERSONALITIES as AICOMI;
use crate::profile::{self, Profile, PERSONALITIES};

/// Where a voice's files are, and what is said of a position in them.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Set {
    Koikatsu,
    Aicomi,
}

/// AiComi's voices are numbered from here, clear of the personalities mods
/// add to Koikatsu.
const FROM_AICOMI: i64 = 10_000;

/// AiComi's own characters, whose folders are `c-1` to `c-3`.
const STAFF: [(&str, &str); 3] = [
    ("teacher", "Teacher"),
    ("cafe_clerk", "Cafe clerk"),
    ("librarian", "Librarian"),
];

const RECORDED: usize = profile::koikatsu::PERSONALITIES;

impl Set {
    /// The set of a voice, and its number there.
    pub fn of(voice: i64) -> (Set, i64) {
        let n = voice - FROM_AICOMI;
        if n >= -(STAFF.len() as i64) {
            (Set::Aicomi, n)
        } else {
            (Set::Koikatsu, voice)
        }
    }

    /// The voice of a number in this set.
    pub fn voice(self, number: i64) -> i64 {
        match self {
            Set::Koikatsu => number,
            Set::Aicomi => FROM_AICOMI + number,
        }
    }
}

/// The folder a voice's files are in, in its set: `c07`, or `c-1` for one
/// of a game's own characters.
pub fn folder(voice: i64) -> String {
    crate::breath::personality_name(Set::of(voice).1)
}

fn aicomi_personality(n: i64) -> Option<&'static str> {
    AICOMI.get(usize::try_from(n).ok()?).copied()
}

/// Whether Koikatsu has recordings of a personality.
pub(crate) fn recorded_first(word: &str) -> bool {
    PERSONALITIES[..RECORDED].iter().any(|(w, _)| *w == word)
}

/// The word a voice is saved as.
pub fn word(voice: i64) -> String {
    match Set::of(voice) {
        (Set::Koikatsu, n) => {
            let known = usize::try_from(n).ok().and_then(|n| PERSONALITIES[..RECORDED].get(n));
            known.map_or_else(|| n.to_string(), |(w, _)| (*w).to_owned())
        }
        (Set::Aicomi, n) => match aicomi_personality(n) {
            Some(w) if recorded_first(w) => format!("{w}_2"),
            Some(w) => w.to_owned(),
            None => STAFF
                .get((-1 - n) as usize)
                .map_or_else(String::new, |(w, _)| (*w).to_owned()),
        },
    }
}

/// The voice of a word, or of a number an older scene has.
pub fn voice(word: &str) -> Option<i64> {
    let koikatsu = PERSONALITIES[..RECORDED].iter().position(|(w, _)| *w == word);
    let aicomi = || {
        let staff = STAFF.iter().position(|(w, _)| *w == word).map(|n| -1 - n as i64);
        let of = |w: &str| AICOMI.iter().position(|a| *a == w).map(|n| n as i64);
        staff
            .or_else(|| of(word.strip_suffix("_2").unwrap_or(word)))
            .map(|n| Set::Aicomi.voice(n))
    };
    koikatsu.map(|n| n as i64).or_else(aicomi).or_else(|| word.parse().ok())
}

/// The name a voice shows; none for one only its files name.
pub fn name(voice: i64) -> Option<String> {
    let named = |word: &str| profile::name(&PERSONALITIES, word);
    match Set::of(voice) {
        (Set::Koikatsu, n) => Some(PERSONALITIES[..RECORDED].get(usize::try_from(n).ok()?)?.1.to_owned()),
        (Set::Aicomi, n) => match aicomi_personality(n) {
            Some(w) if recorded_first(w) => Some(format!("{} (2)", named(w))),
            Some(w) => Some(named(w)),
            None => STAFF.get((-1 - n) as usize).map(|(_, n)| (*n).to_owned()),
        },
    }
}

/// The voices a character may speak with, her own first. There are none of
/// a man.
pub fn of(who: &Profile) -> Vec<i64> {
    if who.male || who.personality.is_empty() {
        return Vec::new();
    }
    let own = voice(&who.voice).filter(|v| speaks(*v, &who.personality));
    let second = || voice(&format!("{}_2", who.personality));
    let mut all: Vec<i64> = own.into_iter().chain(voice(&who.personality)).chain(second()).collect();
    let mut seen = std::collections::HashSet::new();
    all.retain(|v| seen.insert(*v));
    all
}

/// Whether a voice's clips are among the content.
pub fn has_clips(game: &rk_vfs::Game, voice: i64) -> bool {
    let folder = folder(voice);
    if Set::of(voice).0 == Set::Aicomi {
        return crate::aicomi::voices::has_clips(game, &folder);
    }
    let of = format!("sound/data/pcm/{folder}/");
    game.assets.index.bundles.keys().any(|b| b.starts_with(&of))
}

/// Every voice that has a name, a personality's second after its first.
pub fn all() -> Vec<i64> {
    let aicomi = |w: &str| AICOMI.iter().position(|a| *a == w).map(|n| Set::Aicomi.voice(n as i64));
    let of = |(n, (w, _)): (usize, &profile::Entry)| [(n < RECORDED).then_some(n as i64), aicomi(w)];
    let staff = (1..=STAFF.len() as i64).map(|n| Set::Aicomi.voice(-n));
    PERSONALITIES
        .iter()
        .enumerate()
        .flat_map(of)
        .flatten()
        .chain(staff)
        .collect()
}

/// A voice in a file, by its word.
pub mod saved {
    use serde::{Deserialize, Deserializer, Serializer};

    #[derive(Deserialize)]
    #[serde(untagged)]
    enum Saved {
        Number(i64),
        Word(String),
    }

    pub fn serialize<S: Serializer>(voice: &Option<i64>, s: S) -> Result<S::Ok, S::Error> {
        s.serialize_str(&voice.map(super::word).unwrap_or_default())
    }

    /// Before, it was a number.
    pub fn deserialize<'de, D: Deserializer<'de>>(d: D) -> Result<Option<i64>, D::Error> {
        Ok(match Saved::deserialize(d)? {
            Saved::Number(n) => Some(n),
            Saved::Word(w) => super::voice(&w),
        })
    }
}

/// Whether a voice is of this personality.
pub fn speaks(voice: i64, personality: &str) -> bool {
    match Set::of(voice) {
        (Set::Koikatsu, _) => word(voice) == personality,
        (Set::Aicomi, n) => aicomi_personality(n) == Some(personality),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_voice_comes_back_from_its_word() {
        let all = (0..RECORDED as i64)
            .chain((-3..AICOMI.len() as i64).map(|n| Set::Aicomi.voice(n)))
            .chain([-4, 77]);
        let mut words = std::collections::HashSet::new();
        for v in all {
            assert_eq!(voice(&word(v)), Some(v), "{}", word(v));
            assert!(words.insert(word(v)));
        }
        assert_eq!(voice("nobody"), None);
    }

    #[test]
    fn a_character_keeps_her_own_voice_until_her_personality_changes() {
        let mut who = Profile {
            personality: "tomboy".into(),
            voice: "tomboy_2".into(),
            ..Profile::default()
        };
        assert_eq!(of(&who), [Set::Aicomi.voice(14), 7]);
        who.voice.clear();
        assert_eq!(of(&who), [7, Set::Aicomi.voice(14)]);
        who.voice = "tomboy_2".into();
        who.personality = "sexy".into();
        assert_eq!(of(&who), [0]);
        who.personality = "tsundere".into();
        assert_eq!(of(&who), [Set::Aicomi.voice(16)]);
        who.male = true;
        assert!(of(&who).is_empty());
        assert_eq!(all().len(), RECORDED + AICOMI.len() + STAFF.len());
    }

    #[test]
    fn a_personality_recorded_twice_has_two_voices() {
        let second = Set::Aicomi.voice(14);
        assert_eq!((word(second).as_str(), folder(second).as_str()), ("tomboy_2", "c14"));
        assert_eq!(name(second).as_deref(), Some("Tomboy (2)"));
        assert!(speaks(second, "tomboy") && speaks(voice("tomboy").unwrap(), "tomboy"));
        assert_eq!(name(voice("cheerful").unwrap()).as_deref(), Some("Cheerful"));
        assert_eq!(folder(voice("librarian").unwrap()), "c-3");
    }
}
