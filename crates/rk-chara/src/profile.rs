// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Who a character is besides looks: name, personality, birthday, club,
//! traits and likes. The lists are Renkatsu's own and the same for every
//! character, whatever card it came from and whether a man or a woman;
//! each importer says which of them a card's numbers mean. A value is kept
//! as a word of its list, an empty word is one that is not set, and a
//! trait or a like of the user's own is kept as it was typed.

pub mod koikatsu;

use serde::{Deserialize, Serialize};

/// A word of a list and the name it shows.
pub type Entry = (&'static str, &'static str);

/// The first [`koikatsu::PERSONALITIES`] are in the order that game counts
/// them, which is also how its recordings are numbered.
pub const PERSONALITIES: [Entry; 53] = [
    ("sexy", "Sexy"),
    ("ojousama", "Ojousama"),
    ("haughty", "Haughty"),
    ("kouhai", "Kouhai"),
    ("mysterious", "Mysterious"),
    ("weirdo", "Weirdo"),
    ("yamato_nadeshiko", "Yamato Nadeshiko"),
    ("tomboy", "Tomboy"),
    ("pure", "Pure"),
    ("simple", "Simple"),
    ("delusional", "Delusional"),
    ("motherly", "Motherly"),
    ("big_sister", "Big sister"),
    ("gyaru", "Gyaru"),
    ("delinquent", "Delinquent"),
    ("wild", "Wild"),
    ("wannabe", "Wannabe"),
    ("contrary", "Contrary"),
    ("unlucky", "Unlucky"),
    ("bookish", "Bookish"),
    ("timid", "Timid"),
    ("classic_heroine", "Classic heroine"),
    ("trendy", "Trendy"),
    ("otaku", "Otaku"),
    ("yandere", "Yandere"),
    ("lazy", "Lazy"),
    ("quiet", "Quiet"),
    ("stubborn", "Stubborn"),
    ("archaic_speech", "Archaic speech"),
    ("frank_and_cool", "Frank and cool"),
    ("easygoing", "Easygoing"),
    ("strong_willed", "Strong-willed"),
    ("sincere", "Sincere"),
    ("glamorous", "Glamorous"),
    ("returnee", "Returnee"),
    ("dialect_speaker", "Dialect speaker"),
    ("teasing", "Teasing"),
    ("emotionless", "Emotionless"),
    ("meticulous", "Meticulous"),
    ("cheerful", "Cheerful"),
    ("gentle", "Gentle"),
    ("optimistic", "Optimistic"),
    ("cool", "Cool"),
    ("shy", "Shy"),
    ("quirky", "Quirky"),
    ("boyish_speech", "Boyish speech"),
    ("old_fashioned", "Old-fashioned"),
    ("tsundere", "Tsundere"),
    ("cheeky", "Cheeky"),
    ("innocent", "Innocent"),
    ("serious", "Serious"),
    ("show_off", "Show-off"),
    ("excited", "Excited"),
];

pub const BLOOD_TYPES: [Entry; 4] = [("a", "A"), ("b", "B"), ("o", "O"), ("ab", "AB")];

pub const CLUBS: [Entry; 10] = [
    ("going_home", "Going-home club"),
    ("swimming", "Swimming club"),
    ("manga", "Manga club"),
    ("cheerleading", "Cheerleading club"),
    ("tea_ceremony", "Tea ceremony club"),
    ("track", "Track club"),
    ("community_service", "Community service club"),
    ("language", "Language club"),
    ("archaeology", "Archaeology club"),
    ("subculture", "Subculture club"),
];

pub const MONTHS: [&str; 12] = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
];

pub const TRAITS: [Entry; 18] = [
    ("always_hungry", "Always hungry"),
    ("oblivious", "Oblivious"),
    ("bookworm", "Bookworm"),
    ("music_lover", "Music lover"),
    ("lively", "Lively"),
    ("friendly", "Friendly"),
    ("neat_freak", "Neat freak"),
    ("lazy", "Lazy"),
    ("elusive", "Elusive"),
    ("loner", "Loner"),
    ("athletic", "Athletic"),
    ("serious", "Serious"),
    ("shy_in_love", "Shy in love"),
    ("love_talk", "Likes love talk"),
    ("chatty", "Chatty"),
    ("team_player", "Team player"),
    ("laid_back", "Laid-back"),
    ("gets_lonely", "Gets lonely"),
];

/// The traits of the H page, kept apart so that what a character is like
/// and what it is like in bed are two pages.
pub const H_TRAITS: [Entry; 7] = [
    ("weak_bladder", "Weak bladder"),
    ("easily_swayed", "Easily swayed"),
    ("promiscuous", "Promiscuous"),
    ("secretly_lewd", "Secretly lewd"),
    ("passive", "Passive"),
    ("likes_girls", "Likes girls"),
    ("loves_h", "Loves H"),
];

/// What a character will not do.
pub const REFUSES: [Entry; 5] = [
    ("kissing", "Kissing"),
    ("caressing", "Caressing"),
    ("anal", "Anal"),
    ("massage", "Massage"),
    ("no_condom", "Without a condom"),
];

/// Where a character is weakest.
pub const WEAK_POINTS: [Entry; 6] = [
    ("mouth", "Mouth"),
    ("breasts", "Breasts"),
    ("crotch", "Crotch"),
    ("anus", "Anus"),
    ("bottom", "Bottom"),
    ("nipples", "Nipples"),
];

pub const LIKES: [Entry; 20] = [
    ("animals", "Animals"),
    ("eating", "Eating"),
    ("cooking", "Cooking"),
    ("exercise", "Exercise"),
    ("studying", "Studying"),
    ("fashion", "Fashion"),
    ("black_coffee", "Black coffee"),
    ("spicy_food", "Spicy food"),
    ("sweets", "Sweets"),
    ("handicrafts", "Handicrafts"),
    ("reading", "Reading"),
    ("gaming", "Gaming"),
    ("chatting", "Chatting"),
    ("watching_sports", "Watching sports"),
    ("walks", "Walks"),
    ("naps", "Naps"),
    ("music", "Music"),
    ("shopping", "Shopping"),
    ("houseplants", "Houseplants"),
    ("saving_money", "Saving money"),
];

/// The name a word shows: its list's, `Number <n>` for a number no list
/// has a word for, or the word itself when it is the user's own.
pub fn name(list: &[Entry], word: &str) -> String {
    match list.iter().find(|(w, _)| *w == word) {
        Some((_, name)) => (*name).to_owned(),
        None if word.parse::<i64>().is_ok() => format!("Number {word}"),
        None => word.to_owned(),
    }
}

/// The word for something typed: the list's when it has that name,
/// whatever the capitals, else the text itself; none for no text.
pub fn word_for(list: &[Entry], typed: &str) -> Option<String> {
    let typed = typed.trim();
    let same = |name: &str| name.to_lowercase() == typed.to_lowercase();
    let listed = list.iter().find(|(_, name)| same(name)).map(|(w, _)| (*w).to_owned());
    listed.or_else(|| (!typed.is_empty()).then(|| typed.to_owned()))
}

/// Adds `word` to what a character has, or takes it away. Words stay in
/// their list's order, with the user's own after them, so that taking one
/// away and adding it again changes nothing.
pub fn set(list: &[Entry], has: &mut Vec<String>, word: &str, on: bool) {
    has.retain(|w| w != word);
    if on {
        has.push(word.to_owned());
        sort(list, has);
    }
}

fn sort(list: &[Entry], has: &mut [String]) {
    has.sort_by_key(|w| list.iter().position(|(l, _)| l == w).unwrap_or(list.len()));
}

/// The number of the recordings a personality speaks with; none for one
/// nothing was recorded for.
pub fn recordings(personality: &str) -> Option<i64> {
    let place = PERSONALITIES[..koikatsu::PERSONALITIES]
        .iter()
        .position(|(w, _)| *w == personality);
    place.map(|p| p as i64).or_else(|| personality.parse().ok())
}

/// The name of the personality recordings of a number are of.
pub fn recorded(number: i64) -> Option<&'static str> {
    let place = usize::try_from(number).ok()?;
    PERSONALITIES[..koikatsu::PERSONALITIES].get(place).map(|(_, n)| *n)
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(from = "Stored")]
pub struct Profile {
    pub last_name: String,
    pub first_name: String,
    pub nickname: String,
    /// Whether the body is a man's; always the card's.
    #[serde(skip)]
    pub male: bool,
    /// A word of [`PERSONALITIES`].
    #[serde(skip_serializing_if = "String::is_empty")]
    pub personality: String,
    /// Voice pitch, 0 to 100.
    pub pitch: f32,
    /// 1 to 12, or 0 when not set.
    pub birth_month: i64,
    pub birth_day: i64,
    /// A word of [`BLOOD_TYPES`].
    #[serde(skip_serializing_if = "String::is_empty")]
    pub blood_type: String,
    /// A word of [`CLUBS`], or a club of the user's own.
    #[serde(skip_serializing_if = "String::is_empty")]
    pub club: String,
    /// Words of [`TRAITS`] and the user's own.
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub traits: Vec<String>,
    /// Words of [`H_TRAITS`] and the user's own.
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub h_traits: Vec<String>,
    /// Words of [`REFUSES`].
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub refuses: Vec<String>,
    /// A word of [`WEAK_POINTS`].
    #[serde(skip_serializing_if = "String::is_empty")]
    pub weak_point: String,
    /// Words of [`LIKES`] and the user's own.
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub likes: Vec<String>,
    /// Aggressiveness, diligence and kindness, -5 to 5, which Koikatsu's
    /// maker asks of men. Nothing shows or uses them; they are kept.
    #[serde(skip_serializing_if = "no_stats")]
    pub stats: [i64; 3],
    /// Read from a scene saved with that game's numbers, where a man's
    /// first personality and club say nothing (see [`Profile::of`]).
    #[serde(skip_serializing_if = "std::ops::Not::not")]
    pub numbered: bool,
}

fn no_stats(stats: &[i64; 3]) -> bool {
    *stats == [0; 3]
}

impl Default for Profile {
    fn default() -> Profile {
        Profile {
            last_name: String::new(),
            first_name: String::new(),
            nickname: String::new(),
            male: false,
            personality: String::new(),
            pitch: 50.0,
            birth_month: 0,
            birth_day: 0,
            blood_type: String::new(),
            club: String::new(),
            traits: Vec::new(),
            h_traits: Vec::new(),
            refuses: Vec::new(),
            weak_point: String::new(),
            likes: Vec::new(),
            stats: [0; 3],
            numbered: false,
        }
    }
}

impl Profile {
    /// This profile, as saved in a scene, for the character of a card.
    pub fn of(mut self, card: &Profile) -> Profile {
        self.male = card.male;
        if std::mem::take(&mut self.numbered) && self.male {
            // Number 0 of each.
            if self.personality == PERSONALITIES[0].0 {
                self.personality.clear();
            }
            if self.club == CLUBS[0].0 {
                self.club.clear();
            }
        }
        self
    }

    /// The days the birth month has, 31 when no month is set; February
    /// has 29.
    pub fn days(&self) -> i64 {
        match self.birth_month {
            2 => 29,
            4 | 6 | 9 | 11 => 30,
            _ => 31,
        }
    }
}

/// A profile as a scene file has it: today's words, or the numbers and
/// keys scenes were saved with before the lists were shared.
#[derive(Deserialize)]
#[serde(default)]
struct Stored {
    last_name: String,
    first_name: String,
    nickname: String,
    personality: Word,
    pitch: f32,
    birth_month: i64,
    birth_day: i64,
    blood_type: Word,
    club: Word,
    traits: Vec<String>,
    h_traits: Vec<String>,
    #[serde(alias = "denial")]
    refuses: Vec<String>,
    weak_point: Word,
    likes: Vec<String>,
    custom_traits: Vec<Custom>,
    custom_h_traits: Vec<Custom>,
    custom_likes: Vec<Custom>,
    stats: [i64; 3],
    numbered: bool,
}

#[derive(Deserialize)]
#[serde(untagged)]
enum Word {
    Number(i64),
    Word(String),
}

impl Default for Word {
    fn default() -> Word {
        Word::Word(String::new())
    }
}

/// A trait or a like of the user's own, as it was saved before.
#[derive(Deserialize)]
struct Custom {
    name: String,
    on: bool,
}

impl Default for Stored {
    fn default() -> Stored {
        Stored {
            last_name: String::new(),
            first_name: String::new(),
            nickname: String::new(),
            personality: Word::default(),
            pitch: 50.0,
            birth_month: 0,
            birth_day: 0,
            blood_type: Word::default(),
            club: Word::default(),
            traits: Vec::new(),
            h_traits: Vec::new(),
            refuses: Vec::new(),
            weak_point: Word::default(),
            likes: Vec::new(),
            custom_traits: Vec::new(),
            custom_h_traits: Vec::new(),
            custom_likes: Vec::new(),
            stats: [0; 3],
            numbered: false,
        }
    }
}

impl From<Stored> for Profile {
    fn from(s: Stored) -> Profile {
        let numbered = s.numbered || matches!(s.personality, Word::Number(_));
        let word = |word: Word, of: fn(i64) -> String| match word {
            Word::Number(n) => of(n),
            Word::Word(w) => w,
        };
        // Before, one kept unticked was one the character did not have.
        let words = |list: &[Entry], keys: Vec<String>, own: Vec<Custom>| {
            let mut has: Vec<String> = keys.iter().map(|k| koikatsu::word(k)).collect();
            has.extend(own.into_iter().filter(|c| c.on).map(|c| c.name));
            sort(list, &mut has);
            has.dedup();
            has
        };
        Profile {
            last_name: s.last_name,
            first_name: s.first_name,
            nickname: s.nickname,
            male: false,
            personality: word(s.personality, koikatsu::personality),
            pitch: s.pitch,
            birth_month: s.birth_month,
            birth_day: s.birth_day,
            blood_type: word(s.blood_type, koikatsu::blood_type),
            club: word(s.club, koikatsu::club),
            traits: words(&TRAITS, s.traits, s.custom_traits),
            h_traits: words(&H_TRAITS, s.h_traits, s.custom_h_traits),
            refuses: words(&REFUSES, s.refuses, Vec::new()),
            weak_point: word(s.weak_point, koikatsu::weak_point),
            likes: words(&LIKES, s.likes, s.custom_likes),
            stats: s.stats,
            numbered,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_list_has_each_word_and_name_once() {
        let lists: [&[Entry]; 8] = [
            &PERSONALITIES,
            &BLOOD_TYPES,
            &CLUBS,
            &TRAITS,
            &H_TRAITS,
            &REFUSES,
            &WEAK_POINTS,
            &LIKES,
        ];
        for list in lists {
            for (i, (word, name)) in list.iter().enumerate() {
                assert!(list[..i].iter().all(|(w, n)| w != word && n != name), "{word}");
                assert!(word.chars().all(|c| c.is_ascii_lowercase() || c == '_'), "{word}");
            }
        }
        assert!(!TRAITS.iter().any(|t| H_TRAITS.iter().any(|h| h.0 == t.0)));
    }

    #[test]
    fn a_name_of_the_users_own_is_kept_as_typed() {
        assert_eq!(word_for(&LIKES, " Jazz "), Some("Jazz".into()));
        assert_eq!(word_for(&LIKES, "SWEETS"), Some("sweets".into()));
        assert_eq!(word_for(&LIKES, "  "), None);
        assert_eq!(name(&LIKES, "Jazz"), "Jazz");
        assert_eq!(name(&LIKES, "sweets"), "Sweets");
        assert_eq!(name(&PERSONALITIES, "45"), "Number 45");
    }

    #[test]
    fn taking_a_word_away_and_adding_it_again_changes_nothing() {
        let mut has = vec!["lazy".to_owned(), "chatty".into(), "Early riser".into()];
        let before = has.clone();
        set(&TRAITS, &mut has, "lazy", false);
        assert_eq!(has, ["chatty", "Early riser"]);
        set(&TRAITS, &mut has, "lazy", true);
        assert_eq!(has, before);
        set(&TRAITS, &mut has, "lazy", true);
        assert_eq!(has, before);
    }

    #[test]
    fn only_recorded_personalities_have_recordings() {
        assert_eq!(recordings("sexy"), Some(0));
        assert_eq!(recordings("meticulous"), Some(38));
        assert_eq!(recordings("45"), Some(45));
        assert_eq!(recordings("tsundere"), None);
        assert_eq!(recordings(""), None);
        assert_eq!(
            (recorded(38), recorded(39), recorded(-1)),
            (Some("Meticulous"), None, None)
        );
    }

    #[test]
    fn a_profile_survives_a_scene_file() {
        let p = Profile {
            first_name: "Yukie".into(),
            club: "archaeology".into(),
            personality: "tsundere".into(),
            traits: vec!["athletic".into(), "Early riser".into()],
            refuses: vec!["no_condom".into()],
            weak_point: "nipples".into(),
            likes: vec!["Jazz".into()],
            stats: [1, -2, 0],
            ..Profile::default()
        };
        let text = toml::to_string(&p).unwrap();
        assert!(text.contains("personality = \"tsundere\""), "{text}");
        // What is not set is not written.
        assert!(!text.contains("blood_type") && !text.contains("numbered"), "{text}");
        assert_eq!(toml::from_str::<Profile>(&text).unwrap(), p);
        assert_eq!(toml::from_str::<Profile>("").unwrap(), Profile::default());
    }

    /// As scenes were written up to 0.4.3.
    const NUMBERS: &str = r#"
        last_name = ""
        first_name = "Yukie"
        nickname = ""
        personality = 8
        pitch = 40.0
        birth_month = 5
        birth_day = 17
        blood_type = 2
        club = 3
        traits = ["undo", "dokusyo"]
        h_traits = ["ukemi"]
        denial = ["notCondom"]
        weak_point = 5
        likes = ["sweet"]
        stats = [0, 0, 0]
        [[custom_traits]]
        name = "Early riser"
        on = true
        [[custom_likes]]
        name = "Jazz"
        on = false
    "#;

    #[test]
    fn a_scene_saved_with_numbers_still_opens() {
        let old: Profile = toml::from_str(NUMBERS).unwrap();
        let p = old.clone().of(&Profile::default());
        assert_eq!((p.personality.as_str(), p.blood_type.as_str()), ("pure", "o"));
        assert_eq!((p.club.as_str(), p.weak_point.as_str()), ("cheerleading", "nipples"));
        assert_eq!(p.traits, ["bookworm", "athletic", "Early riser"]);
        assert_eq!(
            (p.h_traits, p.refuses),
            (vec!["passive".into()], vec!["no_condom".into()])
        );
        assert_eq!(p.likes, ["sweets"]);
        assert_eq!((p.pitch, p.birth_month, p.birth_day), (40.0, 5, 17));
        // A man's zeros there never meant a personality or a club, also
        // once the scene was saved again.
        let zeros = NUMBERS
            .replace("personality = 8", "personality = 0")
            .replace("club = 3", "club = 0");
        let old: Profile = toml::from_str(&zeros).unwrap();
        assert_eq!(old.clone().of(&Profile::default()).personality, "sexy");
        let man = Profile {
            male: true,
            ..Profile::default()
        };
        let again: Profile = toml::from_str(&toml::to_string(&old).unwrap()).unwrap();
        for p in [old, again] {
            let p = p.of(&man);
            assert!(p.male && p.personality.is_empty() && p.club.is_empty());
            assert_eq!(p.first_name, "Yukie");
        }
        // One he is given since is his.
        let given = Profile {
            personality: "lazy".into(),
            ..Profile::default()
        };
        assert_eq!(given.of(&man).personality, "lazy");
    }
}
