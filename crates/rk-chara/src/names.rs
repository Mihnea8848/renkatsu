// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! English for the names the games give their accessories, outfits and
//! default characters.

use std::collections::HashMap;
use std::sync::OnceLock;

/// The FNV-1a 64 hash of a text's UTF-8 bytes, which the tables of English
/// are keyed by.
pub fn fnv1a64(text: &str) -> u64 {
    text.bytes().fold(0xcbf2_9ce4_8422_2325, |h, b| {
        (h ^ u64::from(b)).wrapping_mul(0x0100_0000_01b3)
    })
}

/// A table of `hash<tab>English` lines.
pub(crate) fn table(text: &'static str) -> HashMap<u64, &'static str> {
    text.lines()
        .filter(|l| !l.starts_with('#'))
        .filter_map(|l| {
            let (hash, name) = l.split_once('\t')?;
            Some((u64::from_str_radix(hash.trim(), 16).ok()?, name.trim()))
        })
        .collect()
}

/// The English of a name, when there is one.
pub fn known(name: &str) -> Option<&'static str> {
    static NAMES: OnceLock<HashMap<u64, &'static str>> = OnceLock::new();
    let names = NAMES.get_or_init(|| table(include_str!("../data/names_en.tsv")));
    names.get(&fnv1a64(name.trim())).copied()
}

/// A name in English; one that is not in the table stays as it is.
pub fn english(name: &str) -> &str {
    known(name).unwrap_or(name.trim())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::aicomi::{self, lists::key};
    use rk_vfs::Game;

    fn japanese(text: &str) -> bool {
        text.chars()
            .any(|c| matches!(c, '\u{3040}'..='\u{30ff}' | '\u{3400}'..='\u{9fff}' | '\u{ff00}'..='\u{ffef}'))
    }

    #[test]
    fn names_are_english_where_the_table_has_them() {
        assert_eq!(english("麦わら帽子"), "Straw hat");
        assert_eq!(english(" 制服001 "), "Uniform 001");
        assert_eq!(english("My hat"), "My hat");
        assert_eq!(known("知らない"), None);
        let all = table(include_str!("../data/names_en.tsv"));
        assert!(all.values().all(|n| !n.is_empty() && !japanese(n)));
    }

    /// Skipped for a game that is missing.
    #[test]
    fn every_accessory_and_outfit_of_the_games_has_english() {
        const ACCESSORIES: std::ops::RangeInclusive<i32> = 121..=130;
        let mut names: Vec<String> = Vec::new();
        let mut files = Vec::new();
        if let Ok(game) = Game::open_user(&[]) {
            for category in ACCESSORIES {
                let ids = game.items.vanilla_ids(category);
                let items = ids.iter().filter_map(|id| game.items.vanilla(category, *id));
                names.extend(items.map(|i| i.name().to_owned()));
            }
        }
        if let Ok(install) = aicomi::shared() {
            for category in ACCESSORIES {
                let rows = install
                    .lists
                    .categories
                    .get(&category)
                    .into_iter()
                    .flat_map(|c| c.values());
                names.extend(rows.filter_map(|r| r.get(key::NAME)).map(str::to_owned));
            }
            rk_core::walk_files(&install.dir.join("DefaultData/0/coordinate"), "png", &mut files);
            names.extend(files.iter().map(|f| crate::import::Outfit::name_of(f).unwrap()));
        }
        let left: Vec<&str> = names.iter().map(|n| english(n)).filter(|n| japanese(n)).collect();
        assert!(left.is_empty(), "{} left: {:?}", left.len(), &left[..left.len().min(9)]);
    }
}
