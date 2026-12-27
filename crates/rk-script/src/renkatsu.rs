// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Renkatsu's own statements, registered as creator-defined statements
//! the way Ren'Py registers `play` and `pause`.
//!
//! Each parses into a `Value::Dict`. Names of things in the scene (a
//! camera, a light, a pose) are simple expressions, usually a quoted name,
//! so a script may compute them; character tags, clothing slots and face
//! values are plain words, checked here. The syntax is in
//! notes/research/renpy-checks/3-game-export-ide.md, section 2.3.

use crate::ast::Value;
use crate::clock;
use crate::help;
use crate::hud;
use crate::lexer::Lexer;
use crate::parser::{self, PResult};
use crate::place;
use crate::statements::{BlockKind, Registry, StatementDef};

/// The words that start Renkatsu statements. None of them can be the
/// name of a speaking character.
pub const STATEMENTS: &[&str] = &[
    "actor",
    "clothes",
    "pose",
    "animate",
    "face",
    "look",
    "shot",
    "light",
    "door",
    "prop",
    "map",
    "map open",
    "map time",
    "place",
    "place here",
    "hud button",
    "hud show",
    "hud hide",
    "daytime",
    "weather",
    "event",
    "clock hours",
    "clock slots",
    "clock days",
    "clock variables",
    "clock schedule",
    "clock advance",
    "clock set",
    "clock next day",
    "pick",
    "timeline play",
    "timeline wait",
    "timeline loop",
    "timeline stop",
    "timeline seek",
];

/// The clothing slots, in the game's order (scene.rs, `clothes`).
pub const CLOTHING_SLOTS: &[&str] = &[
    "top",
    "bottom",
    "bra",
    "underwear",
    "gloves",
    "pantyhose",
    "socks",
    "shoes",
    "outdoor_shoes",
];

/// The face values `face` sets (rk_chara::face::Face; `open` is the eyes'
/// slider).
pub const FACE_VALUES: &[&str] = &[
    "eyebrows",
    "eyes",
    "mouth",
    "open",
    "mouth_open",
    "blink",
    "tears",
    "blush",
    "hide_highlight",
    "eye_y",
    "eye_small",
    "shaking",
    "tongue",
];

pub(crate) fn text(s: &str) -> Value {
    Value::Text(s.to_string())
}

pub(crate) fn dict(fields: Vec<(&str, Value)>) -> Value {
    Value::Dict(fields.into_iter().map(|(k, v)| (k.to_string(), v)).collect())
}

pub(crate) fn simple(l: &mut Lexer<'_>, what: &str) -> PResult<Value> {
    let e = l.simple_expression(false, true, false)?;
    parser::require(l, e, what).map(Value::Expr)
}

/// A character's image tag.
pub(crate) fn tag(l: &mut Lexer<'_>) -> PResult<Value> {
    let n = l.image_name_component();
    parser::require(l, n, "image tag").map(text)
}

/// One of `words`, or an error naming them.
fn one_of(l: &mut Lexer<'_>, words: &[&str]) -> PResult<Value> {
    for w in words {
        if l.keyword(w) {
            return Ok(text(w));
        }
    }
    Err(help::choice(l, words))
}

/// Options after the statement's main part: `option value` pairs, or
/// single words, until the end of the line.
pub(crate) fn options(l: &mut Lexer<'_>, valued: &[&str], flags: &[&str]) -> PResult<Vec<(String, Value)>> {
    let mut out: Vec<(String, Value)> = Vec::new();
    while !l.eol() {
        let found = valued
            .iter()
            .map(|w| (w, true))
            .chain(flags.iter().map(|w| (w, false)))
            .find(|(w, _)| l.keyword(w));
        let Some((word, has_value)) = found else {
            let mut all: Vec<&str> = valued.to_vec();
            all.extend(flags);
            return Err(help::choice(l, &all));
        };
        if out.iter().any(|(k, _)| k == *word) {
            return Err(l.error_before(format!("'{word}' is given twice.")));
        }
        let value = if has_value {
            simple(l, &format!("value for '{word}'"))?
        } else {
            Value::Bool(true)
        };
        out.push((word.to_string(), value));
    }
    Ok(out)
}

pub(crate) fn with_options(mut fields: Vec<(&str, Value)>, options: Vec<(String, Value)>) -> Value {
    let mut out: Vec<(String, Value)> = fields.drain(..).map(|(k, v)| (k.to_string(), v)).collect();
    out.extend(options);
    Value::Dict(out)
}

/// `actor sumire:` with `card`, `expression NAME = ...`, `outfit NAME = ...`
/// and `pose NAME = ...` lines.
fn parse_actor(l: &mut Lexer<'_>) -> PResult<Value> {
    let tag = tag(l)?;
    if l.has_block() {
        parser::require_str(l, ":")?;
    }
    l.expect_eol()?;
    let mut card = Value::None;
    let mut attributes: Vec<(String, Value)> = Vec::new();
    if l.has_block() {
        let mut b = l.subblock_lexer(false);
        while b.advance() {
            if b.keyword("card") {
                card = simple(&mut b, "card")?;
            } else {
                let kind = one_of(&mut b, &["expression", "outfit", "pose"])?;
                let name = b.image_name_component();
                let name = parser::require(&b, name, "attribute name")?.to_string();
                parser::require_str(&mut b, "=")?;
                let value = Value::Expr(b.rest());
                if attributes.iter().any(|(n, _)| *n == name) {
                    return Err(b.error(format!("The attribute '{name}' is already declared above.")));
                }
                attributes.push((name, dict(vec![("kind", kind), ("value", value)])));
                continue;
            }
            b.expect_eol()?;
        }
    }
    Ok(dict(vec![
        ("tag", tag),
        ("card", card),
        ("attributes", Value::Dict(attributes)),
    ]))
}

/// `clothes sumire top half`, `clothes sumire all on`.
fn parse_clothes(l: &mut Lexer<'_>) -> PResult<Value> {
    let tag = tag(l)?;
    let mut slots = vec!["all"];
    slots.extend(CLOTHING_SLOTS);
    let slot = one_of(l, &slots)?;
    let state = one_of(l, &["on", "half", "off"])?;
    l.expect_eol()?;
    Ok(dict(vec![("tag", tag), ("slot", slot), ("state", state)]))
}

/// `pose sumire "Sit" [blend 0.3]`.
fn parse_pose(l: &mut Lexer<'_>) -> PResult<Value> {
    let tag = tag(l)?;
    let pose = simple(l, "pose")?;
    let options = options(l, &["blend"], &[])?;
    Ok(with_options(vec![("tag", tag), ("pose", pose)], options))
}

/// `animate sumire "Wave" [loop|once] [speed 1.0] [blend 0.2]`,
/// `animate sumire stop`.
fn parse_animate(l: &mut Lexer<'_>) -> PResult<Value> {
    let tag = tag(l)?;
    if l.keyword("stop") {
        l.expect_eol()?;
        return Ok(dict(vec![("tag", tag), ("stop", Value::Bool(true))]));
    }
    let clip = simple(l, "clip")?;
    let options = options(l, &["speed", "blend"], &["loop", "once"])?;
    if options.iter().any(|(k, _)| k == "loop") && options.iter().any(|(k, _)| k == "once") {
        return Err(l.error("An animation plays with 'loop' or 'once', not both."));
    }
    Ok(with_options(vec![("tag", tag), ("clip", clip)], options))
}

/// `face sumire eyes 3 mouth 5 blush 0.5`.
fn parse_face(l: &mut Lexer<'_>) -> PResult<Value> {
    let tag = tag(l)?;
    let values = options(l, FACE_VALUES, &[])?;
    if values.is_empty() {
        return Err(help::choice(l, FACE_VALUES));
    }
    Ok(dict(vec![("tag", tag), ("values", Value::Dict(values))]))
}

/// `look sumire at camera`, `look sumire at aoi neck`, `look sumire away`.
fn parse_look(l: &mut Lexer<'_>) -> PResult<Value> {
    let tag = tag(l)?;
    if l.keyword("away") {
        l.expect_eol()?;
        return Ok(dict(vec![("tag", tag), ("away", Value::Bool(true))]));
    }
    parser::require_str(l, "at")?;
    let target = if l.keyword("camera") {
        text("camera")
    } else if let Some(other) = l.image_name_component() {
        dict(vec![("tag", text(other))])
    } else {
        simple(l, "target")?
    };
    let options = options(l, &[], &["eyes", "neck"])?;
    Ok(with_options(vec![("tag", tag), ("at", target)], options))
}

/// `shot "Cam A"`, `shot "Cam B" move 1.5 [ease]`, `shot "Cam A" fov 35`,
/// `shot free`, `shot lock`.
fn parse_shot(l: &mut Lexer<'_>) -> PResult<Value> {
    for word in ["free", "lock"] {
        if l.keyword(word) {
            l.expect_eol()?;
            return Ok(dict(vec![(word, Value::Bool(true))]));
        }
    }
    let camera = simple(l, "camera")?;
    let options = options(l, &["move", "fov"], &["ease"])?;
    Ok(with_options(vec![("camera", camera)], options))
}

/// `light "Key light" intensity 0.5 color "#ffd" [over 1.0]`,
/// `light "Lamp" off`, `light group "Room" off`.
fn parse_light(l: &mut Lexer<'_>) -> PResult<Value> {
    let group = l.keyword("group");
    let name = simple(l, "light")?;
    let options = options(l, &["intensity", "color", "over"], &["on", "off"])?;
    if options.iter().any(|(k, _)| k == "on") && options.iter().any(|(k, _)| k == "off") {
        return Err(l.error("A light is 'on' or 'off', not both."));
    }
    if options.iter().all(|(k, _)| k == "over") {
        return Err(help::choice(l, &["on", "off", "intensity", "color"]));
    }
    Ok(with_options(
        vec![("light", name), ("group", Value::Bool(group))],
        options,
    ))
}

/// `door "Hall door" open`, `door "Hall door" close [now]`.
fn parse_door(l: &mut Lexer<'_>) -> PResult<Value> {
    let door = simple(l, "door")?;
    let state = one_of(l, &["open", "close"])?;
    let options = options(l, &[], &["now"])?;
    Ok(with_options(vec![("door", door), ("state", state)], options))
}

/// `prop "Chair" hide`, `prop "Vase" move spot("Table") [over 1.0]`.
fn parse_prop(l: &mut Lexer<'_>) -> PResult<Value> {
    let prop = simple(l, "prop")?;
    let mut fields = vec![("prop", prop)];
    if l.keyword("move") {
        fields.push(("move", simple(l, "place")?));
    } else {
        fields.push(("state", one_of(l, &["show", "hide"])?));
    }
    let options = options(l, &["over"], &[])?;
    Ok(with_options(fields, options))
}

/// `map time evening`.
fn parse_map_time(l: &mut Lexer<'_>) -> PResult<Value> {
    let time = one_of(l, &["day", "evening", "night"])?;
    l.expect_eol()?;
    Ok(dict(vec![("time", time)]))
}

/// `daytime "Dusk" [over 3.0]`, `daytime off [over 1.0]`.
fn parse_daytime(l: &mut Lexer<'_>) -> PResult<Value> {
    parse_shown(l, "time", "time of day")
}

/// `weather "Rain" [over 3.0]`, `weather off [over 1.0]`.
fn parse_weather(l: &mut Lexer<'_>) -> PResult<Value> {
    parse_shown(l, "weather", "weather")
}

/// `event "Blackout" [over 3.0]`, `event off [over 1.0]`.
fn parse_event(l: &mut Lexer<'_>) -> PResult<Value> {
    parse_shown(l, "event", "event")
}

fn parse_shown(l: &mut Lexer<'_>, field: &'static str, kind: &str) -> PResult<Value> {
    let shown = match l.keyword("off") {
        true => ("off", Value::Bool(true)),
        false => (field, simple(l, kind)?),
    };
    let options = options(l, &["over"], &[])?;
    Ok(with_options(vec![shown], options))
}

/// `timeline play "enter" [to "kiss"] [loop] [wait]`.
fn parse_timeline_play(l: &mut Lexer<'_>) -> PResult<Value> {
    let from = simple(l, "marker")?;
    let options = options(l, &["to"], &["loop", "wait"])?;
    Ok(with_options(vec![("from", from)], options))
}

/// `timeline wait`, `timeline wait 2.0`, `timeline wait "kiss"`: to the
/// section's end, for seconds, or to a marker.
fn parse_timeline_wait(l: &mut Lexer<'_>) -> PResult<Value> {
    let seconds = match l.simple_expression(false, true, false)? {
        Some(e) => Value::Expr(e),
        None => Value::None,
    };
    l.expect_eol()?;
    Ok(dict(vec![("until", seconds)]))
}

/// `timeline loop "idle"`.
fn parse_timeline_loop(l: &mut Lexer<'_>) -> PResult<Value> {
    let from = simple(l, "marker")?;
    l.expect_eol()?;
    Ok(dict(vec![("from", from), ("loop", Value::Bool(true))]))
}

/// `timeline stop [hold|rest]`.
fn parse_timeline_stop(l: &mut Lexer<'_>) -> PResult<Value> {
    let then = if l.eol() {
        text("hold")
    } else {
        one_of(l, &["hold", "rest"])?
    };
    l.expect_eol()?;
    Ok(dict(vec![("then", then)]))
}

/// `timeline seek "after_kiss"`.
fn parse_timeline_seek(l: &mut Lexer<'_>) -> PResult<Value> {
    let marker = simple(l, "marker")?;
    l.expect_eol()?;
    Ok(dict(vec![("marker", marker)]))
}

pub(crate) fn add_statements(r: &mut Registry) {
    r.add_builtin("pick", crate::pick::pick_statement);
    let parsers: [(&str, crate::statements::ParseFn); 19] = [
        ("actor", parse_actor),
        ("clothes", parse_clothes),
        ("pose", parse_pose),
        ("animate", parse_animate),
        ("face", parse_face),
        ("look", parse_look),
        ("shot", parse_shot),
        ("light", parse_light),
        ("door", parse_door),
        ("prop", parse_prop),
        ("map time", parse_map_time),
        ("daytime", parse_daytime),
        ("weather", parse_weather),
        ("event", parse_event),
        ("timeline play", parse_timeline_play),
        ("timeline wait", parse_timeline_wait),
        ("timeline loop", parse_timeline_loop),
        ("timeline stop", parse_timeline_stop),
        ("timeline seek", parse_timeline_seek),
    ];
    let declarations = [&clock::DECLARATIONS[..], &place::DECLARATIONS, &hud::DECLARATIONS].concat();
    let moves = [&clock::MOVES[..], &place::MOVES, &hud::MOVES].concat();
    for (name, parse) in parsers.into_iter().chain(declarations.iter().copied()).chain(moves) {
        debug_assert!(STATEMENTS.contains(&name));
        let mut def = StatementDef::new(name, parse);
        if name == "actor" || declarations.iter().any(|(d, _)| *d == name) {
            // As `define` and `image` are.
            def.block = BlockKind::Possible;
            def.init = true;
        }
        r.register(def);
    }
}
