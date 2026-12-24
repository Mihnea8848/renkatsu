// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The clock of the game: its times and days, what moves it on, and who is
//! where at which time.
//!
//! ```text
//! clock slots "Morning" "Noon" "Evening" "Night"
//! clock schedule hana:
//!     "Morning" "Beach" on "Sunday"
//!     "Morning" "Courtyard" at spot("Bench")
//!     any "Home" if hana_moved_in
//!
//! label home:
//!     clock advance
//!     clock set "Night" day 3
//!     clock next day
//! ```

use std::collections::BTreeSet;

use crate::ast::{Ast, NodeKind, Value};
use crate::help;
use crate::lexer::{Lexer, PyExpr};
use crate::lint::{expr, literal, missing_of, Missing};
use crate::parser::{self, PResult};
use crate::renkatsu::{dict, options, simple, tag, text, with_options};
use crate::stage::MapTime;
use crate::statements::ParseFn;

pub(crate) const LIGHTS: &[&str] = &["day", "evening", "night"];
/// Those of a clock that names none (_rk_clock.py).
const DAYS: &[&str] = &[
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];
/// The times of a clock that has hours and names none, and the hours of a
/// day of 24 they start at (_rk_clock.py).
const PARTS: [(&str, u32); 3] = [("Day", 6), ("Evening", 17), ("Night", 20)];
pub(crate) const VARIABLES: &[&str] = &["time", "day", "weekday", "hour", "minute"];
pub(crate) const OPTIONS: &[&str] = &["at", "on", "if"];
pub(crate) const UNITS: &[&str] = &["hours", "minutes"];
const NO_HOURS: &str = "The clock has no hours. Give each time of clock slots its start, such as from 8:00.";

/// Those that run at init time, as `define` does.
pub(crate) const DECLARATIONS: [(&str, ParseFn); 5] = [
    ("clock hours", parse_hours),
    ("clock slots", parse_slots),
    ("clock days", parse_days),
    ("clock variables", parse_variables),
    ("clock schedule", parse_schedule),
];

pub(crate) const MOVES: [(&str, ParseFn); 3] = [
    ("clock advance", parse_advance),
    ("clock set", parse_set),
    ("clock next day", parse_next_day),
];

/// A list has its places as keys.
fn list(values: Vec<Value>) -> Value {
    let keyed = values.into_iter().enumerate();
    Value::Dict(keyed.map(|(i, v)| (i.to_string(), v)).collect())
}

/// `13:30` as the text "13:30", or None if something else follows.
fn hour(l: &mut Lexer<'_>) -> PResult<Option<Value>> {
    l.skip_whitespace();
    let (start, at) = (l.checkpoint(), l.pos());
    let Some(hour) = l.integer() else { return Ok(None) };
    if !l.match_str(":") {
        l.revert(start);
        return Ok(None);
    }
    let written = format!("{hour}:{}", l.integer().unwrap_or_default());
    match minutes(&written) {
        Some(_) => Ok(Some(Value::Expr(PyExpr {
            text: format!("\"{written}\""),
            ..l.expr(at, l.pos())
        }))),
        None => Err(l.error_before("An hour is written with two digits of minutes, such as 8:05.")),
    }
}

/// The minutes from the start of the day to `13:30`.
fn minutes(hour: &str) -> Option<u32> {
    let (h, m) = hour.split_once(':')?;
    let digits = |s: &str| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit());
    if !digits(h) || !digits(m) || m.len() != 2 {
        return None;
    }
    let m = m.parse().ok().filter(|m| *m < 60)?;
    h.parse::<u32>().ok()?.checked_mul(60)?.checked_add(m)
}

/// An hour, or the name of a time.
fn time(l: &mut Lexer<'_>) -> PResult<Value> {
    match hour(l)? {
        Some(hour) => Ok(hour),
        None => simple(l, "time"),
    }
}

fn parse_hours(l: &mut Lexer<'_>) -> PResult<Value> {
    let hours = l.integer().and_then(|n| n.parse::<u16>().ok()).filter(|n| *n > 0);
    let hours = parser::require(l, hours, "number of hours in a day")?;
    l.expect_eol()?;
    Ok(dict(vec![("hours", text(&hours.to_string()))]))
}

/// `"Dusk" evening from 18:30`.
fn slot(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut fields = vec![("name", simple(l, "name of a time")?)];
    loop {
        let (field, value) = if let Some(light) = LIGHTS.iter().find(|w| l.keyword(w)) {
            ("light", text(light))
        } else if l.keyword("from") {
            let start = hour(l)?;
            ("from", parser::require(l, start, "hour, such as 8:00,")?)
        } else {
            return Ok(dict(fields));
        };
        if fields.iter().any(|(k, _)| *k == field) {
            return Err(l.error_before(format!(
                "The {} is given twice.",
                if field == "from" { "start" } else { field }
            )));
        }
        fields.push((field, value));
    }
}

/// The times of a day, on the line or one on each line under it.
fn parse_slots(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut slots = Vec::new();
    if l.match_str(":") {
        l.expect_eol()?;
        l.expect_block("clock slots")?;
        let mut b = l.subblock_lexer(false);
        while b.advance() {
            slots.push(slot(&mut b)?);
            b.expect_eol()?;
        }
    } else {
        l.expect_noblock("clock slots")?;
        slots.push(slot(l)?);
        while !l.eol() {
            slots.push(slot(l)?);
        }
    }
    Ok(dict(vec![("slots", list(slots))]))
}

fn parse_days(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut days = vec![simple(l, "name of a day")?];
    while !l.eol() {
        days.push(simple(l, "name of a day")?);
    }
    Ok(dict(vec![("days", list(days))]))
}

/// `clock variables time "timebar" day "Day"`.
fn parse_variables(l: &mut Lexer<'_>) -> PResult<Value> {
    let named = options(l, VARIABLES, &[])?;
    if named.is_empty() {
        return Err(help::choice(l, VARIABLES));
    }
    Ok(Value::Dict(named))
}

fn parse_schedule(l: &mut Lexer<'_>) -> PResult<Value> {
    let tag = tag(l)?;
    parser::require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("clock schedule")?;
    let mut rows = Vec::new();
    let mut b = l.subblock_lexer(false);
    while b.advance() {
        rows.push(row(&mut b)?);
    }
    Ok(dict(vec![("tag", tag), ("rows", list(rows))]))
}

/// `"Morning" "Courtyard" at spot("Bench") on "Monday" "Friday" if met`, or
/// with hours, `8:00 to 12:30 "Courtyard"`.
fn row(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut fields = Vec::new();
    if l.keyword("any") {
        fields.push(("time", Value::None));
    } else if let Some(from) = hour(l)? {
        parser::require_str(l, "to")?;
        let to = hour(l)?;
        fields.push(("time", from));
        fields.push(("to", parser::require(l, to, "hour, such as 17:30,")?));
    } else {
        fields.push(("time", simple(l, "time")?));
    }
    fields.push(("place", simple(l, "place")?));
    while !l.eol() {
        let option = OPTIONS.iter().find(|w| l.keyword(w));
        let option = *option.ok_or_else(|| help::choice(l, OPTIONS))?;
        if fields.iter().any(|(k, _)| *k == option) {
            return Err(l.error_before(format!("'{option}' is given twice.")));
        }
        let value = match option {
            "at" => simple(l, "place for 'at'")?,
            "if" => Value::Expr(condition(l)?),
            _ => {
                let mut days = vec![simple(l, "name of a day")?];
                while l.here().is_some_and(|w| !OPTIONS.contains(&w)) {
                    days.push(simple(l, "name of a day")?);
                }
                list(days)
            }
        };
        fields.push((option, value));
    }
    Ok(dict(fields))
}

/// The rest of the line.
fn condition(l: &mut Lexer<'_>) -> PResult<PyExpr> {
    if l.eol() {
        return Err(l.missing("The condition"));
    }
    let e = l.rest();
    match help::equals(l, &e) {
        Some(d) => Err(d),
        None => Ok(e),
    }
}

/// `clock advance`, `clock advance 2`, `clock advance 45 minutes`,
/// `clock advance 1:30`.
fn parse_advance(l: &mut Lexer<'_>) -> PResult<Value> {
    if l.eol() {
        return Ok(dict(vec![]));
    }
    if let Some(span) = hour(l)? {
        l.expect_eol()?;
        return Ok(dict(vec![("minutes", span)]));
    }
    let by = simple(l, "number of times")?;
    let unit = [("hour", "hours"), ("minute", "minutes")]
        .into_iter()
        .find(|(one, many)| l.keyword(many) || l.keyword(one));
    l.expect_eol()?;
    Ok(dict(vec![(unit.map_or("by", |(_, many)| many), by)]))
}

/// `clock set "Night"`, `clock set 13:30`, `clock set day 3`, `clock set "Night" day 3`.
fn parse_set(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut fields = Vec::new();
    if l.here() != Some("day") {
        fields.push(("time", time(l)?));
    }
    let day = options(l, &["day"], &[])?;
    Ok(with_options(fields, day))
}

fn parse_next_day(l: &mut Lexer<'_>) -> PResult<Value> {
    l.expect_eol()?;
    Ok(Value::None)
}

/// A schedule's fields with its conditions as functions, for they count
/// when someone asks, not when the game starts.
pub(crate) fn asked_later(value: &Value) -> Value {
    let Value::Dict(fields) = value else {
        return value.clone();
    };
    let fields = fields.iter().map(|(k, v)| {
        let v = match v {
            Value::Expr(e) if k == "if" => Value::Expr(PyExpr {
                text: format!("lambda: ({})", e.text),
                ..e.clone()
            }),
            v => asked_later(v),
        };
        (k.clone(), v)
    });
    Value::Dict(fields.collect())
}

/// The clock of a game, as far as its scripts write it out.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Clock {
    /// In the order of the day.
    pub times: Vec<ClockTime>,
    /// The minutes of a day; None for a clock without hours.
    pub length: Option<u32>,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ClockTime {
    pub name: String,
    /// The minute of the day it starts at, on a clock with hours.
    pub start: Option<u32>,
    pub light: MapTime,
}

impl Clock {
    pub fn read(ast: &Ast) -> Clock {
        let (times, length) = times(ast);
        Clock {
            times: times.into_iter().flatten().collect(),
            length,
        }
    }
}

/// The times of the clock, None for each that code names, and the minutes
/// of its day.
fn times(ast: &Ast) -> (Vec<Option<ClockTime>>, Option<u32>) {
    let (mut times, mut length) = (Vec::new(), None);
    for node in &ast.nodes {
        let NodeKind::User(u) = &node.kind else { continue };
        match u.name.join(" ").as_str() {
            "clock slots" => {
                for slot in fields(u.parsed.get("slots")) {
                    if slot.get("from").is_some() {
                        length.get_or_insert(24 * 60);
                    }
                    let name = expr(slot.get("name")).and_then(literal);
                    times.push(name.map(|name| ClockTime {
                        name: name.to_owned(),
                        start: slot.get("from").and_then(start),
                        light: light(slot.get("light").and_then(written).unwrap_or(name)),
                    }));
                }
            }
            "clock hours" => {
                let hours = u.parsed.get("hours").and_then(written);
                length = hours.and_then(|h| h.parse::<u32>().ok()).map(|h| h * 60);
            }
            _ => {}
        }
    }
    if let (Some(length), true) = (length, times.is_empty()) {
        times.extend(PARTS.map(|(name, hour)| {
            Some(ClockTime {
                name: name.to_owned(),
                start: Some(hour * length / 24),
                light: light(name),
            })
        }));
    }
    (times, length)
}

/// The light a time has by its name, as _rk_clock.py finds it.
fn light(name: &str) -> MapTime {
    let name = name.to_lowercase();
    match name.contains("evening") {
        true => MapTime::Evening,
        false if name.contains("night") => MapTime::Night,
        false => MapTime::Day,
    }
}

/// The names a script gives its times and days. None if code makes some of
/// them.
pub(crate) struct Names {
    pub times: Option<BTreeSet<String>>,
    pub days: Option<BTreeSet<String>>,
    /// The minutes of a day, if the clock has hours.
    length: Option<u32>,
}

impl Names {
    pub fn read(ast: &Ast) -> Names {
        let (times, length) = times(ast);
        let mut names = Names {
            times: times.into_iter().map(|t| Some(t?.name)).collect(),
            days: Some(DAYS.iter().map(|d| (*d).to_owned()).collect()),
            length,
        };
        for node in &ast.nodes {
            let NodeKind::User(u) = &node.kind else { continue };
            if u.name == ["clock", "days"] {
                let days = fields(u.parsed.get("days"));
                names.days = days.map(|d| Some(literal(expr(Some(d))?)?.to_owned())).collect();
            }
        }
        names
    }

    pub fn check(&self, name: &str, p: &Value) -> Vec<Missing> {
        let none = self.times.as_ref().is_some_and(BTreeSet::is_empty);
        if none && MOVES.iter().any(|(m, _)| *m == name) {
            let message = "The clock has no times yet. Name them with clock slots.".to_owned();
            return vec![Missing::new(message, "", [])];
        }
        let wrong = |message: String| Missing::new(message, "", []);
        // `last` is 1 for the end of some hours, which can be that of the day.
        let hour = |e: &PyExpr, last: u32| {
            let at = minutes(literal(e)?)?;
            let message = match self.length {
                None => NO_HOURS.to_owned(),
                Some(length) if at >= length + last => format!("The day ends at {}:00.", length / 60),
                Some(_) => return None,
            };
            Some(at_place(message, e))
        };
        let time = |p: &Value| {
            let given = expr(p.get("time"))?;
            let times = self.times.as_ref()?;
            match literal(given) {
                Some(name) if minutes(name).is_some() && !times.contains(name) => {
                    hour(given, 0).or_else(|| hour(expr(p.get("to"))?, 1))
                }
                _ => missing_of("clock", p, "time", "time", times),
            }
        };
        match name {
            "clock set" => {
                let number = expr(p.get("time"))
                    .map(|e| e.text.trim())
                    .filter(|t| t.parse::<u32>().is_ok());
                if let (Some(n), Some(_)) = (number, self.length) {
                    return vec![wrong(format!("An hour is written with its minutes: {n}:00."))];
                }
                return time(p).into_iter().collect();
            }
            "clock advance" => {
                let by_hours = p.get("hours").or(p.get("minutes")).is_some();
                return Vec::from_iter((by_hours && self.length.is_none()).then(|| wrong(NO_HOURS.to_owned())));
            }
            "clock slots" => {
                let starts = fields(p.get("slots")).map(|s| s.get("from").and_then(start));
                let starts: Vec<_> = starts.collect();
                let message = match self.length {
                    None => None,
                    Some(_) if starts.contains(&None) => {
                        Some("With hours, each time needs its start, such as from 8:00.".to_owned())
                    }
                    Some(_) if starts.windows(2).any(|w| w[0] >= w[1]) => {
                        Some("The times are in the order of the day, each with a later start.".to_owned())
                    }
                    Some(length) if starts.iter().flatten().any(|m| *m >= length) => {
                        Some(format!("The day ends at {}:00.", length / 60))
                    }
                    Some(_) => None,
                };
                return message.map(wrong).into_iter().collect();
            }
            _ => {}
        }
        let mut out = Vec::new();
        for row in fields(p.get("rows")) {
            out.extend(time(row));
            if let (Some(days), Some(Value::Dict(on))) = (&self.days, row.get("on")) {
                out.extend(
                    on.iter()
                        .filter_map(|(i, _)| missing_of("clock", row.get("on")?, i, "day", days)),
                );
            }
        }
        out
    }
}

/// Where a time of `clock slots` starts, in minutes.
fn start(value: &Value) -> Option<u32> {
    minutes(literal(expr(Some(value))?)?)
}

fn at_place(message: String, e: &PyExpr) -> Missing {
    Missing {
        span: Some(e.span),
        ..Missing::new(message, "", [])
    }
}

fn written(value: &Value) -> Option<&str> {
    match value {
        Value::Text(t) => Some(t),
        _ => None,
    }
}

fn fields(value: Option<&Value>) -> impl Iterator<Item = &Value> {
    let fields = match value {
        Some(Value::Dict(fields)) => fields.as_slice(),
        _ => &[],
    };
    fields.iter().map(|(_, v)| v)
}
