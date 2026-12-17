// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Lint of Renkatsu's statements: character tags against `actor`
//! declarations, and names of things in the scene against the project.
//!
//! A name is checked only when the script gives it as a plain string
//! literal; a computed name is left to run time.

use std::collections::{BTreeMap, BTreeSet};

use crate::ast::{Ast, ImageSpec, NodeKind, UserStatement, Value};
use crate::lexer::PyExpr;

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
pub(crate) fn check_show(imspec: &ImageSpec, actors: &Actors) -> Vec<String> {
    let Some(declared) = imspec.name.first().and_then(|tag| actors.get(tag)) else {
        return Vec::new();
    };
    imspec.name[1..]
        .iter()
        .map(|a| a.trim_start_matches('-'))
        .filter(|a| !declared.contains(*a))
        .map(|a| format!("The actor {} has no attribute '{a}'.", imspec.name[0]))
        .collect()
}

/// Problems in a `scene`: a name that is no scene of the project and no
/// image. `black` is Ren'Py's own.
pub(crate) fn check_scene(imspec: &ImageSpec, images: &BTreeSet<String>, names: &ProjectNames) -> Option<String> {
    if imspec.expression.is_some() {
        return None;
    }
    let name = imspec.name.join(" ");
    let known =
        name == "black" || names.scenes.contains(&name) || names.images.contains(&name) || images.contains(&name);
    (!known).then(|| format!("The project has no scene or image named '{name}'."))
}

fn missing(p: &Value, field: &str, kind: &str, set: &BTreeSet<String>) -> Option<String> {
    let n = expr(p.get(field)).and_then(literal)?;
    (!set.contains(n)).then(|| format!("The project has no {kind} named '{n}'."))
}

/// Problems in one Renkatsu statement, as messages.
pub(crate) fn check(u: &UserStatement, actors: &Actors, names: Option<&ProjectNames>) -> Vec<String> {
    let mut out = Vec::new();
    let name = u.name.join(" ");
    let p = &u.parsed;
    if name != "actor" {
        if let Some(tag) = text(p.get("tag")) {
            if !actors.contains_key(tag) {
                out.push(format!("'{tag}' is not declared with an actor statement."));
            }
        }
    }
    if name == "look" {
        if let Some(other) = p.get("at").and_then(|at| text(at.get("tag"))) {
            if !actors.contains_key(other) {
                out.push(format!("'{other}' is not declared with an actor statement."));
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
