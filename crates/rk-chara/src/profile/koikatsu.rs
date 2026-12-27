// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the numbers and keys of a Koikatsu card's `Parameter` block mean
//! in the shared lists. Its numbers are named by the game's own lists
//! (`etcetra/list/config` for personalities, `action/list/clubinfo` for
//! clubs), and scenes were once saved with them.

use super::{set, Entry, Profile, BLOOD_TYPES, CLUBS, H_TRAITS, LIKES, REFUSES, TRAITS, WEAK_POINTS};
use rk_card::{map_get, Value};

/// How many of the shared personalities are this game's: the first ones,
/// in its order.
pub const PERSONALITIES: usize = 39;

/// Likewise for its clubs.
const CLUB_COUNT: usize = 6;

/// The keys of the card's `attribute`, `denial` and `awnser` (as the game
/// spells it) blocks.
const KEYS: [(&str, &str); 32] = [
    ("harapeko", "always_hungry"),
    ("donkan", "oblivious"),
    ("dokusyo", "bookworm"),
    ("ongaku", "music_lover"),
    ("kappatu", "lively"),
    ("friendly", "friendly"),
    ("kireizuki", "neat_freak"),
    ("taida", "lazy"),
    ("sinsyutu", "elusive"),
    ("hitori", "loner"),
    ("undo", "athletic"),
    ("majime", "serious"),
    ("hinnyo", "weak_bladder"),
    ("choroi", "easily_swayed"),
    ("bitch", "promiscuous"),
    ("mutturi", "secretly_lewd"),
    ("ukemi", "passive"),
    ("likeGirls", "likes_girls"),
    ("kiss", "kissing"),
    ("aibu", "caressing"),
    ("anal", "anal"),
    ("massage", "massage"),
    ("notCondom", "no_condom"),
    ("animal", "animals"),
    ("eat", "eating"),
    ("cook", "cooking"),
    ("exercise", "exercise"),
    ("study", "studying"),
    ("fashionable", "fashion"),
    ("blackCoffee", "black_coffee"),
    ("spicy", "spicy_food"),
    ("sweet", "sweets"),
];

/// The shared word for a key, or the key itself when it has none.
pub fn word(key: &str) -> String {
    KEYS.iter().find(|(k, _)| *k == key).map_or(key, |(_, w)| w).to_owned()
}

fn at(list: &[Entry], n: i64) -> Option<String> {
    let entry = usize::try_from(n).ok().and_then(|n| list.get(n))?;
    Some(entry.0.to_owned())
}

/// A personality added to the game, or one of its own characters', keeps
/// its number: there may be recordings for it.
pub fn personality(n: i64) -> String {
    at(&super::PERSONALITIES[..PERSONALITIES], n).unwrap_or_else(|| n.to_string())
}

pub fn blood_type(n: i64) -> String {
    at(&BLOOD_TYPES, n).unwrap_or_default()
}

pub fn club(n: i64) -> String {
    at(&CLUBS[..CLUB_COUNT], n).unwrap_or_else(|| n.to_string())
}

/// The game's touch areas in the order `HandCtrl` maps them, the breasts
/// twice: the breasts themselves, and the nipples, which it tells apart by
/// the object on the area. -1 is none.
pub fn weak_point(n: i64) -> String {
    at(&WEAK_POINTS, n).unwrap_or_default()
}

/// Reads a card's `Parameter` block. The game's maker gives a man no
/// personality and no club, so a first one there says nothing about him.
pub fn read(param: &Value) -> Profile {
    let mut p = about(param);
    let int = |key| map_get(param, key).and_then(Value::as_i64);
    let chosen = |key| int(key).filter(|n| *n != 0 || !p.male);
    p.personality = chosen("personality").map(personality).unwrap_or_default();
    p.club = chosen("clubActivities").map(club).unwrap_or_default();
    p.stats = ["aggressive", "diligence", "kindness"].map(|key| int(key).unwrap_or(0));
    p.weak_point = int("weakPoint").map(weak_point).unwrap_or_default();
    // The traits of both pages are in one block.
    for word in ticked(param, "attribute") {
        if H_TRAITS.iter().any(|(w, _)| *w == word) {
            set(&H_TRAITS, &mut p.h_traits, &word, true);
        } else {
            set(&TRAITS, &mut p.traits, &word, true);
        }
    }
    for word in ticked(param, "denial") {
        set(&REFUSES, &mut p.refuses, &word, true);
    }
    for word in ticked(param, "awnser") {
        set(&LIKES, &mut p.likes, &word, true);
    }
    p
}

/// What this game and AiComi write alike: the names, the birthday, the
/// blood type and the pitch.
pub fn about(param: &Value) -> Profile {
    let int = |key| map_get(param, key).and_then(Value::as_i64);
    let text = |key| {
        let text = map_get(param, key).and_then(Value::as_str).unwrap_or("");
        text.trim().to_owned()
    };
    let pitch = map_get(param, "voiceRate").and_then(Value::as_f64).unwrap_or(0.5);
    Profile {
        last_name: text("lastname"),
        first_name: text("firstname"),
        nickname: text("nickname"),
        male: int("sex") == Some(0),
        pitch: (pitch.clamp(0.0, 1.0) * 100.0).round() as f32,
        birth_month: int("birthMonth").unwrap_or(0),
        birth_day: int("birthDay").unwrap_or(0),
        blood_type: int("bloodType").map(blood_type).unwrap_or_default(),
        ..Profile::default()
    }
}

/// The words for the keys that are true in a block of the card.
fn ticked(param: &Value, block: &str) -> Vec<String> {
    let Some(Value::Map(pairs)) = map_get(param, block) else {
        return Vec::new();
    };
    let on = pairs.iter().filter(|(_, v)| v.as_bool() == Some(true));
    on.filter_map(|(k, _)| k.as_str().map(word)).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_key_has_a_word_of_its_list() {
        let lists = [&TRAITS[..], &H_TRAITS, &REFUSES, &LIKES];
        for (key, word) in KEYS {
            assert!(lists.iter().any(|l| l.iter().any(|(w, _)| *w == word)), "{key}");
        }
        assert_eq!(word("somethingNew"), "somethingNew");
    }

    #[test]
    fn numbers_are_the_games() {
        assert_eq!(personality(8), "pure");
        assert_eq!(personality(28), "archaic_speech");
        assert_eq!(personality(38), "meticulous");
        // Not the next one of the shared list, which is another game's.
        assert_eq!(personality(39), "39");
        assert_eq!(personality(-1), "-1");
        assert_eq!(club(5), "track");
        assert_eq!(club(6), "6");
        assert_eq!(blood_type(3), "ab");
        assert_eq!(weak_point(-1), "");
    }

    #[test]
    fn reads_a_parameter_block() {
        let map = |pairs: Vec<(&str, Value)>| Value::Map(pairs.into_iter().map(|(k, v)| (Value::from(k), v)).collect());
        let param = |sex: i64, n: i64| {
            map(vec![
                ("lastname", Value::from("春野")),
                ("firstname", Value::from("千佳")),
                ("nickname", Value::from("ちかりん")),
                ("sex", Value::from(sex)),
                ("personality", Value::from(2 * n)),
                ("bloodType", Value::from(2)),
                ("birthMonth", Value::from(5)),
                ("birthDay", Value::from(17)),
                ("clubActivities", Value::from(n)),
                ("voiceRate", Value::from(0.5)),
                (
                    "attribute",
                    map(vec![
                        ("majime", Value::from(true)),
                        ("dokusyo", Value::from(true)),
                        ("undo", Value::from(false)),
                        ("mutturi", Value::from(true)),
                    ]),
                ),
                (
                    "denial",
                    map(vec![("kiss", Value::from(true)), ("anal", Value::from(false))]),
                ),
                ("weakPoint", Value::from(2)),
                ("awnser", map(vec![("sweet", Value::from(true))])),
                ("kindness", Value::from(3)),
            ])
        };
        let p = read(&param(1, 4));
        assert_eq!((p.last_name.as_str(), p.first_name.as_str()), ("春野", "千佳"));
        assert!(!p.male);
        assert_eq!((p.personality.as_str(), p.club.as_str()), ("pure", "tea_ceremony"));
        assert_eq!((p.blood_type.as_str(), p.birth_month, p.birth_day), ("o", 5, 17));
        assert_eq!(p.pitch, 50.0);
        assert_eq!(p.traits, ["bookworm", "serious"]);
        assert_eq!(p.h_traits, ["secretly_lewd"]);
        assert_eq!(p.refuses, ["kissing"]);
        assert_eq!(p.weak_point, "crotch");
        assert_eq!(p.likes, ["sweets"]);
        assert_eq!(p.stats, [0, 0, 3]);
        // A man's first personality and club are none; a card that gives
        // him others means them.
        let first = read(&param(0, 0));
        assert!(first.male && first.personality.is_empty() && first.club.is_empty());
        assert_eq!(first.traits, p.traits);
        assert_eq!(read(&param(1, 0)).personality, "sexy");
        assert_eq!(read(&param(0, 4)).club, "tea_ceremony");
        // Nor does a card with no such block.
        let none = read(&Value::Map(Vec::new()));
        assert_eq!(none, Profile::default());
    }
}
