// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What fits in the lines of a `pick`.

use super::{find, Collect, Kind, Offered};
use crate::pick::{HIGHLIGHTS, MARKS, OPTIONS};
use crate::topic::first_word;

/// Whether a line under these ones is something to pick.
pub(super) fn is_item(above: &[&str]) -> bool {
    above.first().is_some_and(|l| first_word(l) == "pick")
}

impl Collect<'_> {
    pub(super) fn pick_names(&mut self, open: Option<&str>) {
        let project = self.world.project;
        self.quoted(&project.spots, Offered::Place, open);
        self.quoted(&project.props, Offered::Prop, open);
    }

    /// What comes after `words`. Returns whether it is one of a few names.
    pub(super) fn pick_item(&mut self, source: &str, at: usize, words: &[&str]) -> bool {
        let entry = find(Kind::Statement, "pick");
        match words.last() {
            None => {
                self.tags(true);
                self.pick_names(None);
            }
            Some(&"mark") => self.words(MARKS, entry),
            Some(&"highlight") => self.words(HIGHLIGHTS, entry),
            Some(&("caption" | "area")) => return false,
            _ if words.contains(&"if") => {
                self.code(source, at, false);
                return false;
            }
            _ => self.words(
                &[OPTIONS, &["if"]]
                    .concat()
                    .into_iter()
                    .filter(|w| !words.contains(w))
                    .collect::<Vec<_>>(),
                entry,
            ),
        }
        true
    }
}
