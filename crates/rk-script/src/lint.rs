// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Lint of Renkatsu's statements: character tags against `actor`
//! declarations, and names of things in the scene against the project.
//!
//! A name is checked only when the script gives it as a plain string
//! literal; a computed name is left to run time.

use std::collections::{BTreeMap, BTreeSet};

use crate::ast::{Ast, ImageSpec, NodeKind, UserStatement, Value};
use crate::help::closest;
use crate::lexer::PyExpr;
use crate::source::{is_word_char, Span};

/// The names a project's scenes hold, as the host reads them. Statements
/// may name things of any scene, so each set holds them all.
#[derive(Clone, Debug, Default)]
pub struct ProjectNames {
    /// Scene names, as `scene` takes them (StoryOptions::scenes).
    pub scenes: BTreeSet<String>,
    /// 2D images defined outside the script, such as files in
    /// `game/images`, by name.
    pub images: BTreeSet<String>,
    pub cameras: BTreeSet<String>,
    pub lights: BTreeSet<String>,
    pub light_groups: BTreeSet<String>,
    pub doors: BTreeSet<String>,
    pub props: BTreeSet<String>,
    /// Timeline markers.
    pub markers: BTreeSet<String>,
    pub poses: BTreeSet<String>,
    pub animations: BTreeSet<String>,
    /// Where someone can stand: what `spot` takes.
    pub spots: BTreeSet<String>,
    /// The characters' files, as `card` takes them.
    pub cards: BTreeSet<String>,
    /// The sound files, by the names `play` takes; none are checked without.
    pub sounds: Option<BTreeSet<String>>,
}

/// The text of a plain string literal, or None for any other expression.
pub fn literal(e: &PyExpr) -> Option<&str> {
    let t = e.text.trim();
    let quote = t.chars().next().filter(|c| *c == '"' || *c == '\'')?;
    let inner = t.strip_prefix(quote)?.strip_suffix(quote)?;
    (t.len() >= 2 && !inner.contains(quote) && !inner.contains('\\')).then_some(inner)
}

fn text(v: Option<&Value>) -> Option<&str> {
    match v {
        Some(Value::Text(t)) => Some(t),
        _ => None,
    }
}

fn expr(v: Option<&Value>) -> Option<&PyExpr> {
    match v {
        Some(Value::Expr(e)) => Some(e),
        _ => None,
    }
}

/// A name in a statement that is nowhere.
pub(crate) struct Missing {
    pub message: String,
    pub name: String,
    /// Where it is in the source, when it is known.
    pub span: Option<Span>,
    /// The name likely meant.
    pub near: Option<String>,
}

impl Missing {
    fn new<'a>(message: String, name: &str, among: impl IntoIterator<Item = &'a String>) -> Missing {
        Missing {
            message,
            name: name.to_owned(),
            span: None,
            near: closest(name, among.into_iter().map(String::as_str)).map(str::to_owned),
        }
    }
}

/// Speakers that the script language has by itself.
const SPEAKERS: &[&str] = &[
    "adv",
    "centered",
    "extend",
    "name_only",
    "narrator",
    "nvl",
    "nvl_narrator",
    "vcentered",
];

/// The names that may speak: those defined, and every word of the
/// script's Python, which may define more. Nothing when it takes in names
/// that only running it would tell.
pub(crate) fn speakers(ast: &Ast) -> Option<BTreeSet<String>> {
    let mut names: BTreeSet<String> = SPEAKERS.iter().map(|s| s.to_string()).collect();
    for node in &ast.nodes {
        match &node.kind {
            NodeKind::Define { name, .. } | NodeKind::Default { name, .. } => {
                names.insert(name.clone());
            }
            NodeKind::Python { code, .. } | NodeKind::EarlyPython { code, .. } => {
                if code.source.contains("import *") {
                    return None;
                }
                let words = code.source.split(|c| !is_word_char(c));
                names.extend(words.filter(|w| !w.is_empty()).map(str::to_owned));
            }
            NodeKind::Label {
                parameters: Some(p), ..
            } => {
                names.extend(p.parameters.iter().map(|p| p.name.clone()));
            }
            _ => {}
        }
    }
    names.extend(actors(ast).into_keys());
    Some(names)
}

/// The names defined as characters.
pub(crate) fn characters(ast: &Ast) -> BTreeSet<String> {
    let nodes = ast.nodes.iter();
    let names = nodes.filter_map(|n| match &n.kind {
        NodeKind::Define { name, expr, .. } | NodeKind::Default { name, expr, .. }
            if expr.text.contains("Character(") =>
        {
            Some(name.clone())
        }
        _ => None,
    });
    names.collect()
}

/// Who speaks, when it is a plain name that nothing defines.
pub(crate) fn check_say(who: &PyExpr, known: &BTreeSet<String>, characters: &BTreeSet<String>) -> Option<Missing> {
    let name = who.text.as_str();
    let plain = name.chars().all(is_word_char) && name.starts_with(char::is_alphabetic);
    (plain && !known.contains(name)).then(|| Missing {
        span: Some(who.span),
        ..Missing::new(format!("No character is defined as '{name}'."), name, characters)
    })
}

/// The actors declared, by tag, with their attributes' names.
pub(crate) type Actors = BTreeMap<String, BTreeSet<String>>;

/// The tags `actor` statements declare, with their attributes.
pub(crate) fn actors(ast: &Ast) -> Actors {
    let mut actors = Actors::new();
    for node in &ast.nodes {
        if let NodeKind::User(u) = &node.kind {
            if let (true, Some(tag)) = (u.name == ["actor"], text(u.parsed.get("tag"))) {
                let names = match u.parsed.get("attributes") {
                    Some(Value::Dict(a)) => a.iter().map(|(n, _)| n.clone()).collect(),
                    _ => BTreeSet::new(),
                };
                actors.insert(tag.to_string(), names);
            }
        }
    }
    actors
}

/// The names `image` statements define, words joined by spaces.
pub(crate) fn images(ast: &Ast) -> BTreeSet<String> {
    ast.nodes
        .iter()
        .filter_map(|n| match &n.kind {
            NodeKind::Image { name, .. } => Some(name.join(" ")),
            _ => None,
        })
        .collect()
}

/// Problems in a `show` of an actor: attributes it does not declare.
pub(crate) fn check_show(imspec: &ImageSpec, actors: &Actors) -> Vec<Missing> {
    let Some(declared) = imspec.name.first().and_then(|tag| actors.get(tag)) else {
        return Vec::new();
    };
    imspec.name[1..]
        .iter()
        .map(|a| a.trim_start_matches('-'))
        .filter(|a| !declared.contains(*a))
        .map(|a| {
            Missing::new(
                format!("The actor {} has no attribute '{a}'.", imspec.name[0]),
                a,
                declared,
            )
        })
        .collect()
}

/// Problems in a `scene`: a name that is no scene of the project and no
/// image. `black` is Ren'Py's own.
pub(crate) fn check_scene(imspec: &ImageSpec, images: &BTreeSet<String>, names: &ProjectNames) -> Option<Missing> {
    if imspec.expression.is_some() {
        return None;
    }
    let name = imspec.name.join(" ");
    let known =
        name == "black" || names.scenes.contains(&name) || names.images.contains(&name) || images.contains(&name);
    (!known).then(|| {
        let all = names.scenes.iter().chain(&names.images).chain(images);
        Missing::new(format!("The project has no scene or image named '{name}'."), &name, all)
    })
}

fn missing(p: &Value, field: &str, kind: &str, set: &BTreeSet<String>) -> Option<Missing> {
    let e = expr(p.get(field))?;
    let n = literal(e)?;
    (!set.contains(n)).then(|| Missing {
        span: inside(e),
        ..Missing::new(format!("The project has no {kind} named '{n}'."), n, set)
    })
}

/// Where the text of a literal is, without its quotes.
fn inside(e: &PyExpr) -> Option<Span> {
    let (start, end) = (e.span.start as usize, e.span.end as usize);
    (end - start == e.text.len() && end > start + 1).then(|| Span::new(start + 1, end - 1))
}

/// The sound files that a `play`, a `queue` or a `voice` names and the
/// project does not have.
fn check_sounds(p: &Value, sounds: &BTreeSet<String>) -> Vec<Missing> {
    let Some(e) = expr(p.get("file")).or_else(|| expr(Some(p))) else {
        return Vec::new();
    };
    let Some(file) = literal(e) else { return Vec::new() };
    // `<loop 2.0>` before the name, and silence, are Ren'Py's. The game
    // finds a file without its folder, and whatever its letters are.
    let lower = file.to_lowercase();
    let named = |s: &String| {
        let s = s.to_lowercase();
        s == lower || ["sounds/", "audio/"].iter().any(|f| s.strip_prefix(f) == Some(&lower))
    };
    if let Some(kind) = [".m4a", ".aac", ".wma"].iter().find(|e| lower.ends_with(**e)) {
        return vec![Missing {
            span: inside(e),
            ..Missing::new(
                format!("The game does not play {kind} files. Save it as Opus, Ogg Vorbis, MP3, FLAC or WAV."),
                file,
                None::<&String>,
            )
        }];
    }
    if sounds.iter().any(named) || file.starts_with('<') || file.contains(['[', '{']) {
        return Vec::new();
    }
    let leaf = |f: &str| f.rsplit('/').next().unwrap_or(f).to_lowercase();
    let mut found = Missing::new(format!("The project has no sound file '{file}'."), file, sounds);
    let same = sounds.iter().find(|s| leaf(s) == leaf(file));
    found.near = same.cloned().or(found.near);
    found.span = inside(e);
    vec![found]
}

fn undeclared(tag: &str, actors: &Actors) -> Missing {
    Missing::new(
        format!("'{tag}' is not declared with an actor statement."),
        tag,
        actors.keys(),
    )
}

/// Problems in one of the registered statements.
pub(crate) fn check(u: &UserStatement, actors: &Actors, names: Option<&ProjectNames>) -> Vec<Missing> {
    let mut out = Vec::new();
    let name = u.name.join(" ");
    let p = &u.parsed;
    if matches!(p, Value::Own(_)) {
        return out;
    }
    if matches!(u.name[0].as_str(), "play" | "queue" | "voice") {
        // A channel of the project may put a folder before its names.
        let own = text(p.get("channel"))
            .is_some_and(|c| !["music", "sound", "audio", "voice"].contains(&c.trim_matches('\'')));
        let sounds = names.and_then(|n| n.sounds.as_ref()).filter(|_| !own);
        return sounds.map_or_else(Vec::new, |s| check_sounds(p, s));
    }
    if !crate::renkatsu::STATEMENTS.contains(&name.as_str()) {
        return out;
    }
    if name != "actor" {
        if let Some(tag) = text(p.get("tag")) {
            if !actors.contains_key(tag) {
                out.push(undeclared(tag, actors));
            }
        }
    }
    if name == "look" {
        if let Some(other) = p.get("at").and_then(|at| text(at.get("tag"))) {
            if !actors.contains_key(other) {
                out.push(undeclared(other, actors));
            }
        }
    }
    let Some(names) = names else {
        return out;
    };
    let mut want = |field: &str, kind: &str, set: &BTreeSet<String>| out.extend(missing(p, field, kind, set));
    match name.as_str() {
        "shot" => want("camera", "camera", &names.cameras),
        "light" if p.get("group") == Some(&Value::Bool(true)) => want("light", "light group", &names.light_groups),
        "light" => want("light", "light", &names.lights),
        "door" => want("door", "door", &names.doors),
        "prop" => want("prop", "prop", &names.props),
        "pose" => want("pose", "pose", &names.poses),
        "animate" => want("clip", "animation", &names.animations),
        "timeline play" => {
            want("from", "Timeline marker", &names.markers);
            want("to", "Timeline marker", &names.markers);
        }
        "timeline loop" => want("from", "Timeline marker", &names.markers),
        "timeline seek" => want("marker", "Timeline marker", &names.markers),
        "timeline wait" => want("until", "Timeline marker", &names.markers),
        "actor" => {
            if let Some(Value::Dict(attributes)) = p.get("attributes") {
                for (_, a) in attributes.iter().filter(|(_, a)| text(a.get("kind")) == Some("pose")) {
                    out.extend(missing(a, "value", "pose", &names.poses));
                }
            }
        }
        _ => {}
    }
    out
}
