// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What fits in the statements of the clock and the lines under them.

use super::{find, Collect, Kind, Offered};
use crate::clock::{LIGHTS, OPTIONS, UNITS, VARIABLES};
use crate::reference::Entry;

/// The statement of the clock that a line under these ones belongs to.
pub(super) fn block(above: &[&str]) -> Option<&'static str> {
    let mut words = above.first()?.trim_start().split([' ', ':']);
    match (words.next()?, words.next()?) {
        ("clock", "slots") => Some("clock slots"),
        ("clock", "schedule") => Some("clock schedule"),
        _ => None,
    }
}

impl Collect<'_> {
    /// The names in quotes that may come after `words`.
    pub(super) fn clock_names(&mut self, statement: &str, words: &[&str], open: Option<&str>) {
        let project = self.world.project;
        let words = match by_hours(words) {
            true if words.len() < HOURS => return,
            true => &words[HOURS - 1..],
            false => words,
        };
        match statement {
            "clock set" if words.is_empty() => self.quoted(&project.times, Offered::Time, open),
            "clock schedule" if words.is_empty() => self.quoted(&project.times, Offered::Time, open),
            "clock schedule" if words.len() == 1 => {
                self.quoted(&project.scenes, Offered::Scene, open);
                self.quoted(&project.places, Offered::Place, open);
            }
            "clock schedule" if last_option(words) == Some("on") => self.quoted(&project.days, Offered::Time, open),
            _ => {}
        }
    }

    /// The names `daytime` takes: the clock's times, then the others.
    pub(super) fn daytimes(&mut self, open: Option<&str>) {
        let project = self.world.project;
        self.quoted(&project.times, Offered::Time, open);
        let clock: Vec<_> = project.times.iter().map(|t| t.to_lowercase()).collect();
        let others = project.daytimes.iter().filter(|t| !clock.contains(&t.to_lowercase()));
        self.quoted(&others.cloned().collect(), Offered::Time, open);
    }

    /// What comes after `words` in a line under one of the statements.
    /// Returns whether it is one of a few names.
    pub(super) fn clock_line(&mut self, source: &str, at: usize, statement: &'static str, words: &[&str]) -> bool {
        let entry = find(Kind::Statement, statement);
        if statement == "clock slots" {
            if !words.is_empty() {
                self.slot(words, entry);
            }
            return !words.is_empty();
        }
        self.clock_names(statement, words, None);
        let words = match by_hours(words) {
            true if words.len() < HOURS => {
                if words.len() == 2 {
                    self.words(&["to"], entry);
                }
                return true;
            }
            true => &words[HOURS - 1..],
            false => words,
        };
        match (words.len(), last_option(words)) {
            (0, _) => self.words(&["any"], entry),
            (1, _) => {}
            (_, Some("if")) => {
                self.code(source, at, false);
                return false;
            }
            (_, Some("at")) if words.last() == Some(&"at") => self.places(),
            (_, Some("on")) if words.last() == Some(&"on") => {}
            _ => {
                let left: Vec<_> = OPTIONS.iter().copied().filter(|o| !words.contains(o)).collect();
                self.words(&left, entry);
            }
        }
        true
    }

    /// The same after `words` of the statements themselves.
    pub(super) fn clock_clause(&mut self, statement: &str, words: &[&str]) -> bool {
        let entry = find(Kind::Statement, statement);
        self.clock_names(statement, words, None);
        let quoted = words.last().is_some_and(|w| w.starts_with(['"', '\'']));
        match statement {
            "clock slots" if !words.is_empty() => {
                let name = words.iter().rposition(|w| w.starts_with(['"', '\'']));
                self.slot(&words[name.unwrap_or(0)..], entry);
            }
            "clock advance" if words.len() == 1 => self.words(UNITS, entry),
            "clock variables" if words.len().is_multiple_of(2) => {
                let left: Vec<_> = VARIABLES.iter().copied().filter(|v| !words.contains(v)).collect();
                self.words(&left, entry);
            }
            "clock schedule" if words.is_empty() => {
                self.items.clear();
                self.tags(false);
            }
            "clock set" if words.is_empty() || quoted => self.parts(entry, words),
            _ => return false,
        }
        true
    }

    /// What may follow the name of a time, the first of `words`.
    fn slot(&mut self, words: &[&str], entry: Option<&'static Entry>) {
        if !words.iter().any(|w| LIGHTS.contains(w)) {
            self.words(LIGHTS, entry);
        }
        if !words.contains(&"from") {
            self.words(&["from"], entry);
        }
    }
}

/// `8:00 to 12:30` is this many words, and one time.
const HOURS: usize = 5;

fn by_hours(words: &[&str]) -> bool {
    words
        .first()
        .is_some_and(|w| w.starts_with(|c: char| c.is_ascii_digit()))
}

fn last_option<'a>(words: &[&'a str]) -> Option<&'a str> {
    words.iter().rev().find(|w| OPTIONS.contains(w)).copied()
}
