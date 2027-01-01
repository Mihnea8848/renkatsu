// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The places of a game and the maps they are on: `map "town" "town.png"`
//! and `place "School" map "town" ... jump school` say what there is,
//! `place here "School"` tells where the player is, and `map open "town"`
//! lets the player choose where to go. python/_rk_place.py runs them.

use std::collections::{BTreeMap, BTreeSet};

use crate::ast::{Ast, NodeKind, UserStatement, Value};
use crate::clock::Edit;
use crate::help;
use crate::icons::icons;
use crate::lexer::{Lexer, PyExpr};
use crate::lint::{expr, inside, is_picture_file, literal, missing_of, Media, Missing};
use crate::parser::{self, PResult};
use crate::renkatsu::{dict, options, simple, text, with_options};
use crate::script::Script;
use crate::source::Span;
use crate::statements::ParseFn;
use crate::ui::Length;

/// Those that run at init time, as `define` does.
pub(crate) const DECLARATIONS: [(&str, ParseFn); 2] = [("map", parse_map), ("place", parse_place)];

pub(crate) const MOVES: [(&str, ParseFn); 2] = [("place here", parse_here), ("map open", parse_open)];

pub(crate) const OPTIONS: &[&str] = &[
    "map", "at", "zoom", "icon", "color", "badge", "locked", "hidden", "refuse", "jump", "if",
];

/// `map "town" "town.png"`.
fn parse_map(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut fields = vec![("name", simple(l, "name of a map")?)];
    if !l.eol() {
        fields.push(("picture", simple(l, "picture")?));
    }
    l.expect_eol()?;
    l.expect_noblock("map")?;
    Ok(dict(fields))
}

/// `place "Lake" map "town" at (750, 820) icon "beach" jump lake if found
/// refuse e "Too cold." if winter`. An `if` right after `badge`, `hidden` or
/// `refuse` is theirs, any other is that of the place.
fn parse_place(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut fields = vec![("name", simple(l, "name of a place")?)];
    l.expect_noblock("place")?;
    while !l.eol() {
        let option = OPTIONS.iter().find(|w| l.keyword(w));
        let option = *option.ok_or_else(|| help::choice(l, OPTIONS))?;
        if fields.iter().any(|(k, _)| *k == option) {
            return Err(l.error_before(format!("'{option}' is given twice.")));
        }
        let value = match option {
            "at" => simple(l, "place for 'at'")?,
            "jump" => {
                let label = l.label_name();
                text(&parser::require(l, label, "label")?)
            }
            "if" => condition(l, OPTIONS)?,
            "badge" => badge(l, OPTIONS)?,
            "hidden" => {
                parser::require_str(l, "if")?;
                condition(l, OPTIONS)?
            }
            "refuse" => {
                let line = refusal(l)?;
                on_condition(l, line, OPTIONS)?
            }
            _ => simple(l, &format!("value for '{option}'"))?,
        };
        fields.push((option, value));
    }
    let has = |option: &str| fields.iter().any(|(k, _)| *k == option);
    if has("map") && !has("jump") {
        return Err(l.missing("A place on a map leads to a label: 'jump' and its name"));
    }
    if let Some(alone) = ["at", "color", "locked"].iter().find(|o| has(o) && !has("map")) {
        return Err(l.error_before(format!("'{alone}' is for a place on a map. Name the map with 'map'.")));
    }
    if has("zoom") && !has("at") {
        return Err(l.error_before("'zoom' is for a place with a position. Give it one with 'at (x, y)'.".to_owned()));
    }
    Ok(dict(fields))
}

/// `badge`, `badge "love"`, `badge if ready`, among the options of a place or
/// a button.
pub(crate) fn badge(l: &mut Lexer<'_>, options: &[&str]) -> PResult<Value> {
    let icon = match l.eol() || l.here().is_some_and(|w| options.contains(&w)) {
        true => vec![],
        false => vec![("icon", simple(l, "icon")?)],
    };
    on_condition(l, icon, options)
}

/// `"Too cold."` or `e "Too cold."`.
fn refusal(l: &mut Lexer<'_>) -> PResult<Vec<(&'static str, Value)>> {
    let mut fields = Vec::new();
    if !is_text(l) {
        let who = l.say_expression()?;
        fields.push(("who", Value::Expr(parser::require(l, who, "line in quotes")?)));
        if !is_text(l) {
            return Err(l.missing("The line in quotes"));
        }
    }
    fields.push(("line", simple(l, "line in quotes")?));
    Ok(fields)
}

fn is_text(l: &mut Lexer<'_>) -> bool {
    let start = l.checkpoint();
    let found = l.string().is_some();
    l.revert(start);
    found
}

fn on_condition(l: &mut Lexer<'_>, mut fields: Vec<(&str, Value)>, options: &[&str]) -> PResult<Value> {
    if l.keyword("if") {
        fields.push(("if", condition(l, options)?));
    }
    Ok(dict(fields))
}

/// A condition up to the next of the `options`.
pub(crate) fn condition(l: &mut Lexer<'_>, options: &[&str]) -> PResult<Value> {
    let e = l.simple_expression(false, true, false)?;
    let e = e.ok_or_else(|| l.missing("The condition"))?;
    // The expression ends before a single `=`.
    let end = l.checkpoint();
    if l.match_str("=") {
        l.revert(end);
        let rest = l.rest();
        return Err(help::equals(l, &rest).unwrap_or_else(|| help::choice(l, options)));
    }
    Ok(Value::Expr(e))
}

fn parse_here(l: &mut Lexer<'_>) -> PResult<Value> {
    let name = simple(l, "name of a place")?;
    l.expect_eol()?;
    Ok(dict(vec![("name", name)]))
}

/// `map open "town" [noclose]`.
fn parse_open(l: &mut Lexer<'_>) -> PResult<Value> {
    let name = simple(l, "name of a map")?;
    let options = options(l, &[], &["noclose"])?;
    Ok(with_options(vec![("name", name)], options))
}

/// A place's fields with what counts later as functions: its conditions, and
/// who refuses, who may be defined further on.
pub(crate) fn asked_later(value: &Value) -> Value {
    let Value::Dict(fields) = value else {
        return value.clone();
    };
    let fields = fields.iter().map(|(k, v)| {
        let v = match v {
            Value::Expr(e) if matches!(k.as_str(), "if" | "hidden" | "who") => Value::Expr(PyExpr {
                text: format!("lambda: ({})", e.text),
                ..e.clone()
            }),
            v => asked_later(v),
        };
        (k.clone(), v)
    });
    Value::Dict(fields.collect())
}

/// Where a place is on its map, across and down.
pub type Position = [Length; 2];

/// `(520, 230)`, or None if it is not two plain numbers.
pub fn position(text: &str) -> Option<Position> {
    let (x, y) = text.trim().strip_prefix('(')?.strip_suffix(')')?.split_once(',')?;
    let number = |n: &str| {
        let n = n.trim();
        let whole = n.parse().map(Length::Pixels);
        whole
            .ok()
            .or_else(|| n.parse().ok().filter(|p: &f64| p.is_finite()).map(Length::Part))
    };
    Some([number(x)?, number(y)?])
}

impl Script {
    /// The places on maps with their positions, without those whose
    /// position the script calculates.
    pub fn positions(&self) -> BTreeMap<String, Option<Position>> {
        let on_maps = users(&self.ast).filter(|u| u.name == ["place"] && u.parsed.get("map").is_some());
        let read = |u: &UserStatement| {
            let name = literal(expr(u.parsed.get("name"))?)?;
            let at = match expr(u.parsed.get("at")) {
                Some(e) => Some(position(&e.text)?),
                None => None,
            };
            Some((name.to_owned(), at))
        };
        on_maps.filter_map(read).collect()
    }

    /// Writes the position `at` into the line of a place, or takes the one
    /// it has away. Gives the one it had, too, as it is written.
    pub fn place_at(&self, name: &str, at: Option<&str>) -> Option<(Edit, Option<String>)> {
        let is = |u: &&UserStatement| u.name == ["place"] && expr(u.parsed.get("name")).and_then(literal) == Some(name);
        let place = users(&self.ast).find(is)?;
        let had = expr(place.parsed.get("at"));
        let map = expr(place.parsed.get("map"))?;
        let (span, text) = match (had, at) {
            (Some(had), Some(at)) => (had.span, at.to_owned()),
            // From the end of what is before it.
            (Some(had), None) => {
                let file = self.files.iter().find(|f| f.name == had.file)?;
                let before = file.source[..had.span.start as usize].trim_end().strip_suffix("at")?;
                (Span::new(before.trim_end().len(), had.span.end as usize), String::new())
            }
            (None, Some(at)) => {
                let end = map.span.end as usize;
                (Span::new(end, end), format!(" at {at}"))
            }
            (None, None) => return None,
        };
        let file = map.file.clone();
        Some((Edit { file, span, text }, had.map(|h| h.text.clone())))
    }
}

/// The label a `place` or a `hud button` leads to, after the word before it.
pub(crate) fn label(u: &UserStatement) -> Option<(&'static str, &str)> {
    if u.name != ["place"] && !crate::hud::is_button(u) {
        return None;
    }
    ["jump", "call"].into_iter().find_map(|word| match u.parsed.get(word) {
        Some(Value::Text(label)) => Some((word, label.as_str())),
        _ => None,
    })
}

/// The labels that the places on the map of a `map open` lead to.
pub(crate) fn leads<'a>(ast: &'a Ast, open: &UserStatement) -> Vec<&'a str> {
    let Some(map) = expr(open.parsed.get("name")).and_then(literal) else {
        return Vec::new();
    };
    on(ast, map)
}

/// The labels of the places on a map.
pub(crate) fn on<'a>(ast: &'a Ast, map: &str) -> Vec<&'a str> {
    let on_it = users(ast).filter(|u| u.name == ["place"] && expr(u.parsed.get("map")).and_then(literal) == Some(map));
    on_it.filter_map(|u| Some(label(u)?.1)).collect()
}

pub(crate) fn users(ast: &Ast) -> impl Iterator<Item = &UserStatement> {
    ast.nodes.iter().filter_map(|n| match &n.kind {
        NodeKind::User(u) => Some(&**u),
        _ => None,
    })
}

/// The names of all places and maps, as often as they are given. None if
/// code makes some of them.
pub(crate) struct Names {
    places: Option<Vec<String>>,
    maps: Option<Vec<String>>,
    /// The maps that have a place with a position.
    placed: BTreeSet<String>,
}

impl Names {
    pub fn read(ast: &Ast) -> Names {
        let all = |kind: &str| {
            let of_kind = users(ast).filter(|u| u.name == [kind]);
            of_kind
                .map(|u| Some(literal(expr(u.parsed.get("name"))?)?.to_owned()))
                .collect()
        };
        let placed = users(ast).filter(|u| u.name == ["place"] && u.parsed.get("at").is_some());
        Names {
            places: all("place"),
            maps: all("map"),
            placed: placed
                .filter_map(|u| literal(expr(u.parsed.get("map"))?))
                .map(str::to_owned)
                .collect(),
        }
    }

    pub fn places(&self) -> BTreeSet<String> {
        self.places.iter().flatten().cloned().collect()
    }

    pub fn maps(&self) -> BTreeSet<String> {
        self.maps.iter().flatten().cloned().collect()
    }

    pub fn check(&self, name: &str, p: &Value, media: &Media<'_>) -> Vec<Missing> {
        let mut out = Vec::new();
        match name {
            "map open" => out.extend(self.on_map(p, "name")),
            "place here" if self.places.is_some() => {
                out.extend(missing_of("project", p, "name", "place", &self.places()));
            }
            "map" => {
                out.extend(twice(p, "map", &self.maps));
                out.extend(expr(p.get("picture")).and_then(|e| media.check_file(e)));
            }
            "hud button" => {
                out.extend(self.on_map(p, "map"));
                out.extend(check_icons(p, media));
            }
            "place" => {
                out.extend(twice(p, "place", &self.places));
                out.extend(self.on_map(p, "map"));
                out.extend(self.unplaced(p));
                out.extend(check_icons(p, media));
            }
            _ => {}
        }
        out
    }

    /// A map that is not there.
    fn on_map(&self, p: &Value, field: &str) -> Option<Missing> {
        self.maps.as_ref()?;
        missing_of("project", p, field, "map", &self.maps())
    }

    /// A place that its map can not show, as others on it have a position.
    fn unplaced(&self, p: &Value) -> Option<Missing> {
        let map = literal(expr(p.get("map"))?)?;
        let e = expr(p.get("name"))?;
        if p.get("at").is_some() || !self.placed.contains(map) {
            return None;
        }
        let message = format!("The map '{map}' does not show this place, as it has no position: 'at (x, y)'.");
        Some(at_name(message, e))
    }
}

fn at_name(message: String, e: &PyExpr) -> Missing {
    Missing {
        span: inside(e),
        ..Missing::new(message, literal(e).unwrap_or_default(), [])
    }
}

fn twice(p: &Value, kind: &str, all: &Option<Vec<String>>) -> Option<Missing> {
    let e = expr(p.get("name"))?;
    let name = literal(e)?;
    let count = all.iter().flatten().filter(|n| *n == name).count();
    (count > 1).then(|| at_name(format!("The project has more than one {kind} named '{name}'."), e))
}

/// The icon and the badge of a place or a button, where they are not there.
fn check_icons(p: &Value, media: &Media<'_>) -> Vec<Missing> {
    let badge = p.get("badge").and_then(|b| b.get("icon"));
    let named = [p.get("icon"), badge].into_iter().filter_map(expr);
    named.filter_map(|e| check_icon(e, media)).collect()
}

fn check_icon(e: &PyExpr, media: &Media<'_>) -> Option<Missing> {
    let name = literal(e)?;
    if is_picture_file(name) {
        return media.check_file(e);
    }
    let icons: Vec<String> = icons().map(str::to_owned).collect();
    (!icons.iter().any(|i| i == name)).then(|| Missing {
        span: inside(e),
        ..Missing::new(format!("There is no icon named '{name}'."), name, &icons)
    })
}
