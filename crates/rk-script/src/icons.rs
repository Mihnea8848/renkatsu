// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The icons for places and events that come with Renkatsu. They are a
//! font, `game-icons.ttf`, which `tools/gen_game_icons.py` makes from the
//! same list.

const LIST: &str = include_str!("icons.txt");

/// What a game that shows them has to say.
pub const CREDITS: &str = "Icons by Delapouite, Lorc and Caro Asercion from https://game-icons.net, \
made into a font, under CC BY 3.0: https://creativecommons.org/licenses/by/3.0/";

/// Their names.
pub fn icons() -> impl Iterator<Item = &'static str> {
    LIST.lines().filter_map(|line| line.split(' ').next())
}

/// The letter of the font that shows it.
pub fn letter(name: &str) -> Option<char> {
    let at = icons().position(|i| i == name)?;
    char::from_u32(0xE900 + at as u32)
}
