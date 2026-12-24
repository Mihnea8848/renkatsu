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
pub(crate) const VARIABLES: &[&str] = &["time", "day", "weekday"];
pub(crate) const OPTIONS: &[&str] = &["at", "on", "if"];

/// Those that run at init time, as `define` does.
pub(crate) const DECLARATIONS: [(&str, ParseFn); 4] = [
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

/// `"Dusk" evening`.
fn slot(l: &mut Lexer<'_>) -> PResult<Value> {
    let name = simple(l, "name of a time")?;
    let light = LIGHTS.iter().find(|w| l.keyword(w));
    Ok(dict(vec![
        ("name", name),
        ("light", light.map_or(Value::None, |w| text(w))),
    ]))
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

/// `"Morning" "Courtyard" at spot("Bench") on "Monday" "Friday" if met`.
fn row(l: &mut Lexer<'_>) -> PResult<Value> {
    let time = match l.keyword("any") {
        true => Value::None,
        false => simple(l, "time")?,
    };
    let mut fields = vec![("time", time), ("place", simple(l, "place")?)];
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

fn parse_advance(l: &mut Lexer<'_>) -> PResult<Value> {
    let by = match l.eol() {
        true => Value::None,
        false => simple(l, "number of times")?,
    };
    l.expect_eol()?;
    Ok(dict(vec![("by", by)]))
}

/// `clock set "Night"`, `clock set day 3`, `clock set "Night" day 3`.
fn parse_set(l: &mut Lexer<'_>) -> PResult<Value> {
    let mut fields = Vec::new();
    if l.here() != Some("day") {
        fields.push(("time", simple(l, "time")?));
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

/// The names a script gives its times and days. None if code makes some of
/// them.
pub(crate) struct Names {
    pub times: Option<BTreeSet<String>>,
    pub days: Option<BTreeSet<String>>,
}

impl Names {
    pub fn read(ast: &Ast) -> Names {
        let mut names = Names {
            times: Some(BTreeSet::new()),
            days: None,
        };
        let mut own_days = false;
        for node in &ast.nodes {
            let NodeKind::User(u) = &node.kind else { continue };
            match u.name.join(" ").as_str() {
                "clock slots" => {
                    let slots = fields(u.parsed.get("slots"));
                    names.times = slots.map(|s| Some(literal(expr(s.get("name"))?)?.to_owned())).collect();
                }
                "clock days" => {
                    own_days = true;
                    let days = fields(u.parsed.get("days"));
                    names.days = days.map(|d| Some(literal(expr(Some(d))?)?.to_owned())).collect();
                }
                _ => {}
            }
        }
        if !own_days {
            names.days = Some(DAYS.iter().map(|d| (*d).to_owned()).collect());
        }
        names
    }

    pub fn check(&self, name: &str, p: &Value) -> Vec<Missing> {
        let none = self.times.as_ref().is_some_and(BTreeSet::is_empty);
        if none && MOVES.iter().any(|(m, _)| *m == name) {
            let message = "The clock has no times yet. Name them with clock slots.".to_owned();
            return vec![Missing::new(message, "", [])];
        }
        let time = |p: &Value| {
            let times = self.times.as_ref()?;
            missing_of("clock", p, "time", "time", times)
        };
        if name == "clock set" {
            return time(p).into_iter().collect();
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

fn fields(value: Option<&Value>) -> impl Iterator<Item = &Value> {
    let fields = match value {
        Some(Value::Dict(fields)) => fields.as_slice(),
        _ => &[],
    };
    fields.iter().map(|(_, v)| v)
}
