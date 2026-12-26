// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What an AiComi card says about who its character is, in the lists every
//! character shares. The numbers are those of the game's own lists
//! (`g/scr/conf` for personalities, `g/scr/pp` for the rest), matched to
//! the shared entries by their Japanese names.

use crate::profile::{self, Profile, H_TRAITS, LIKES, TRAITS};
use rk_card::aicomi::AicomiCard;
use rk_card::{map_get, Value};

pub(crate) const PERSONALITIES: [&str; 25] = [
    "cheerful",
    "gentle",
    "easygoing",
    "optimistic",
    "gyaru",
    "cool",
    "delinquent",
    "shy",
    "quirky",
    "otaku",
    "boyish_speech",
    "yamato_nadeshiko",
    "glamorous",
    "old_fashioned",
    "tomboy",
    "teasing",
    "tsundere",
    "ojousama",
    "cheeky",
    "lazy",
    "innocent",
    "serious",
    "show_off",
    "quiet",
    "excited",
];

const CLUBS: [&str; 7] = [
    "community_service",
    "language",
    "archaeology",
    "track",
    "swimming",
    "subculture",
    "going_home",
];

/// `individuality`, a flag for each. Those of the H page are in
/// [`H_TRAITS`].
const INDIVIDUALITY: [&str; 18] = [
    "always_hungry",
    "easily_swayed",
    "bookworm",
    "shy_in_love",
    "friendly",
    "neat_freak",
    "elusive",
    "loner",
    "serious",
    "love_talk",
    "chatty",
    "team_player",
    "laid_back",
    "gets_lonely",
    "lazy",
    "likes_girls",
    "loves_h",
    "secretly_lewd",
];

/// `hobby`, three answers; -1 is none.
const HOBBIES: [&str; 12] = [
    "handicrafts",
    "reading",
    "gaming",
    "chatting",
    "watching_sports",
    "walks",
    "sweets",
    "naps",
    "music",
    "shopping",
    "houseplants",
    "saving_money",
];

/// `erogenousZone`; the first is none.
const WEAK_POINTS: [&str; 7] = ["", "mouth", "breasts", "nipples", "crotch", "anus", "bottom"];

fn at(list: &[&str], n: Option<i64>) -> String {
    let word = n.and_then(|n| usize::try_from(n).ok()).and_then(|n| list.get(n));
    word.map_or_else(String::new, |w| (*w).to_owned())
}

/// Reads a card. A man's zeros say nothing about his personality and his
/// club: they are what a new card starts with.
pub fn read(card: &AicomiCard) -> Profile {
    let mut p = profile::koikatsu::about(&card.parameter);
    let personality = map_get(&card.parameter, "personality").and_then(Value::as_i64);
    p.personality = at(&PERSONALITIES, chosen(&p, personality));
    if crate::recordings::recorded_first(&p.personality) {
        p.voice = format!("{}_2", p.personality);
    }
    if let Some(game) = card.block("GameParameter_AC") {
        read_game(&game, &mut p);
    }
    p
}

fn chosen(p: &Profile, n: Option<i64>) -> Option<i64> {
    n.filter(|n| *n != 0 || !p.male)
}

fn read_game(game: &Value, p: &mut Profile) {
    let int = |key| map_get(game, key).and_then(Value::as_i64);
    let array = |v: Option<&Value>| v.and_then(Value::as_array).cloned().unwrap_or_default();
    p.club = at(&CLUBS, chosen(p, int("clubActivities")));
    p.weak_point = at(&WEAK_POINTS, int("erogenousZone"));
    let flags = array(map_get(game, "individuality"));
    for (word, _) in INDIVIDUALITY
        .iter()
        .zip(&flags)
        .filter(|(_, on)| on.as_bool() == Some(true))
    {
        if H_TRAITS.iter().any(|(w, _)| w == word) {
            profile::set(&H_TRAITS, &mut p.h_traits, word, true);
        } else {
            profile::set(&TRAITS, &mut p.traits, word, true);
        }
    }
    let hobbies = array(map_get(game, "hobby").and_then(|h| map_get(h, "answer")));
    for hobby in hobbies {
        let word = at(&HOBBIES, hobby.as_i64());
        if !word.is_empty() {
            profile::set(&LIKES, &mut p.likes, &word, true);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::profile::Entry;

    #[test]
    fn every_number_has_a_word_of_the_shared_lists() {
        let has = |list: &[Entry], word: &str| list.iter().any(|(w, _)| *w == word);
        assert!(PERSONALITIES.iter().all(|w| has(&profile::PERSONALITIES, w)));
        assert!(CLUBS.iter().all(|w| has(&profile::CLUBS, w)));
        assert!(INDIVIDUALITY.iter().all(|w| has(&TRAITS, w) || has(&H_TRAITS, w)));
        assert!(HOBBIES.iter().all(|w| has(&LIKES, w)));
        assert!(WEAK_POINTS[1..].iter().all(|w| has(&profile::WEAK_POINTS, w)));
    }

    #[test]
    fn reads_the_games_block() {
        let map = |pairs: Vec<(&str, Value)>| Value::Map(pairs.into_iter().map(|(k, v)| (Value::from(k), v)).collect());
        let ints = |n: &[i64]| Value::Array(n.iter().map(|n| Value::from(*n)).collect());
        let flags = (0..18).map(|i| Value::from([4, 9, 17].contains(&i))).collect();
        let game = map(vec![
            ("clubActivities", Value::from(3)),
            ("erogenousZone", Value::from(3)),
            ("individuality", Value::Array(flags)),
            ("hobby", map(vec![("answer", ints(&[6, -1, 0]))])),
        ]);
        let mut p = Profile::default();
        read_game(&game, &mut p);
        assert_eq!((p.club.as_str(), p.weak_point.as_str()), ("track", "nipples"));
        assert_eq!(p.traits, ["friendly", "love_talk"]);
        assert_eq!(p.h_traits, ["secretly_lewd"]);
        assert_eq!(p.likes, ["sweets", "handicrafts"]);
        // A card that says nothing sets nothing.
        let mut none = Profile::default();
        read_game(&Value::Nil, &mut none);
        assert_eq!(none, Profile::default());
    }
}
