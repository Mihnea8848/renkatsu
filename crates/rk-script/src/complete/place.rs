// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What fits in a `place` or a `hud button` line.

use super::{find, Collect, Kind, Offered};
use crate::icons::icons;
use crate::index::Gives;
use crate::{hud, place};

impl Collect<'_> {
    /// The names in quotes that may come after an option.
    pub(super) fn place_names(&mut self, option: &str, open: Option<&str>) {
        let project = self.world.project;
        match option {
            "map" => self.quoted(&project.maps, Offered::Map, open),
            "icon" | "badge" => {
                let icons = icons().map(str::to_owned).collect();
                self.quoted(&icons, Offered::Icon, open);
                if let Some(files) = &project.pictures {
                    self.quoted(files, Offered::Picture, open);
                }
            }
            _ => {}
        }
    }

    /// What comes after `words`. Returns whether it is one of a few names.
    pub(super) fn place_clause(&mut self, source: &str, at: usize, statement: &str, words: &[&str]) -> bool {
        let entry = find(Kind::Statement, statement);
        let options = if statement == "place" {
            place::OPTIONS
        } else {
            hud::OPTIONS
        };
        let before = words.last().copied().unwrap_or_default();
        self.place_names(before, None);
        match before {
            "" | "at" | "zoom" | "locked" | "key" => return false,
            "map" | "icon" => return true,
            "jump" | "call" => {
                self.labels("");
                return true;
            }
            "hidden" => {
                self.words(&["if"], entry);
                return true;
            }
            "refuse" => {
                self.given(&[Gives::Character], 0);
                return true;
            }
            "if" => {
                self.code(source, at, false);
                return false;
            }
            _ => {}
        }
        let option = words.iter().rfind(|w| options.contains(w));
        let owns = matches!(option, Some(&("badge" | "refuse")));
        let leads = hud::LEADS.iter().any(|w| words.contains(w)) && statement != "place";
        let taken = |o: &&str| words.contains(o) || leads && hud::LEADS.contains(o);
        let left = options.iter().filter(|o| !taken(o) || owns && **o == "if");
        self.words(&left.copied().collect::<Vec<_>>(), entry);
        if option == Some(&"if") {
            self.code(source, at, false);
            return false;
        }
        true
    }
}
