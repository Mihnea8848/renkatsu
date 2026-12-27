// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The buttons that show with the time while the player picks something:
//! `hud button "Map" map "town"`, `hud button "Bag" key "b" call open_bag`.
//! `hud hide` and `hud show` are for all of it. python/_rk_hud.py runs them.

use crate::ast::{Ast, UserStatement, Value};
use crate::help;
use crate::lexer::Lexer;
use crate::lint::{expr, literal};
use crate::parser::{self, PResult};
use crate::place::{badge, condition, label, on, users};
use crate::renkatsu::{dict, simple, text};
use crate::statements::ParseFn;

/// Those that run at init time, as `define` does.
pub(crate) const DECLARATIONS: [(&str, ParseFn); 1] = [("hud button", parse_button)];

pub(crate) const MOVES: [(&str, ParseFn); 2] = [("hud show", parse_alone), ("hud hide", parse_alone)];

pub(crate) const OPTIONS: &[&str] = &["icon", "key", "badge", "map", "jump", "call", "if"];

/// What a button does. It has one of them.
pub(crate) const LEADS: [&str; 3] = ["map", "jump", "call"];

/// `hud button "Bag" icon "bag" key "b" badge if new_things call open_bag
/// if has_bag`.
fn parse_button(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut fields = vec![("name", simple(l, "name of a button")?)];
    l.expect_noblock("hud button")?;
    while !l.eol() {
        let option = OPTIONS.iter().find(|w| l.keyword(w));
        let option = *option.ok_or_else(|| help::choice(l, OPTIONS))?;
        if fields.iter().any(|(k, _)| *k == option) {
            return Err(l.error_before(format!("'{option}' is given twice.")));
        }
        let other = fields.iter().map(|(k, _)| *k).find(|k| LEADS.contains(k));
        if let (true, Some(other)) = (LEADS.contains(&option), other) {
            return Err(l.error_before(format!("A button has '{other}' or '{option}', not both.")));
        }
        let value = match option {
            "jump" | "call" => {
                let label = l.label_name();
                text(&parser::require(l, label, "label")?)
            }
            "if" => condition(l, OPTIONS)?,
            "badge" => badge(l, OPTIONS)?,
            _ => simple(l, &format!("value for '{option}'"))?,
        };
        fields.push((option, value));
    }
    if !fields.iter().any(|(k, _)| LEADS.contains(k)) {
        return Err(l.missing("What the button does: 'call' or 'jump' and a label, or 'map' and a map"));
    }
    Ok(dict(fields))
}

fn parse_alone(l: &mut Lexer<'_>) -> PResult<Value> {
    l.expect_eol()?;
    Ok(dict(vec![]))
}

pub(crate) fn is_button(u: &UserStatement) -> bool {
    u.name == ["hud", "button"]
}

/// The labels that the buttons lead to, some of them over a map.
pub(crate) fn leads(ast: &Ast) -> Vec<&str> {
    let buttons = || users(ast).filter(|u| is_button(u));
    let maps = buttons().filter_map(|u| expr(u.parsed.get("map")).and_then(literal));
    let labels = buttons().filter_map(|u| Some(label(u)?.1));
    labels.chain(maps.flat_map(|map| on(ast, map))).collect()
}

/// Whether a button calls the label, which then returns to the `pick`.
pub(crate) fn calls(ast: &Ast, name: &str) -> bool {
    users(ast).any(|u| is_button(u) && label(u) == Some(("call", name)))
}
