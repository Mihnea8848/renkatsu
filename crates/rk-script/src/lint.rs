// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Lint of Renkatsu's statements: character tags against `actor`
//! declarations, and names of things in the scene against the project.
//!
//! A name is checked only when the script gives it as a plain string
//! literal; a computed name is left to run time.

use std::collections::{BTreeMap, BTreeSet};

use crate::ast::{Ast, ImageSpec, NodeKind, PickItem, PickTarget, UserStatement, Value};
use crate::atl::{Atl, Step};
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
    /// The clock's times and days, which the script itself names
    /// (Script::clock_names).
    pub times: BTreeSet<String>,
    /// Those that the project or a scene has changes for, the clock's or
    /// not: `daytime` takes both.
    pub daytimes: BTreeSet<String>,
    /// What `weather` and `event` take.
    pub weathers: BTreeSet<String>,
    pub events: BTreeSet<String>,
    pub days: BTreeSet<String>,
    /// The places and the maps, which the script names too
    /// (Script::place_names).
    pub places: BTreeSet<String>,
    pub maps: BTreeSet<String>,
    /// The characters' files, as `card` takes them.
    pub cards: BTreeSet<String>,
    /// The sound files, by the names `play` takes; none are checked without.
    pub sounds: Option<BTreeSet<String>>,
    /// The picture files in `Story`, as they are named from there; none are
    /// checked without.
    pub pictures: Option<BTreeSet<String>>,
    /// The project's Python files, which may add pictures and sounds.
    pub python: Vec<String>,
}

/// The text of a plain string literal, or None for any other expression.
pub fn literal(e: &PyExpr) -> Option<&str> {
    let t = e.text.trim();
    let quote = t.chars().next().filter(|c| *c == '"' || *c == '\'')?;
    let inner = t.strip_prefix(quote)?.strip_suffix(quote)?;
    (t.len() >= 2 && !inner.contains(quote) && !inner.contains('\\')).then_some(inner)
}

/// The string literals of an expression that is one, or a list of them,
/// each with where it is, if that is known.
fn literals(e: &PyExpr) -> Vec<(&str, Option<Span>)> {
    let t = e.text.as_str();
    if let Some(one) = literal(e) {
        return vec![(one, inside(e))];
    }
    let list = t.starts_with('[') && t.ends_with(']') || t.starts_with('(') && t.ends_with(')');
    if !list || t.contains(['\\', '#', '+', '%']) {
        return Vec::new();
    }
    let known = (e.span.end - e.span.start) as usize == t.len();
    let start = e.span.start as usize;
    let mut out = Vec::new();
    let mut at = 1;
    while let Some(open) = t[at..].find(['"', '\'']).map(|n| at + n + 1) {
        let quote = &t[open - 1..open];
        let Some(close) = t[open..].find(quote).map(|n| open + n) else {
            break;
        };
        // An f-string or a call is worked out by the game.
        if t[..open - 1].ends_with([' ', '\n', ',', '[', '(']) {
            out.push((&t[open..close], known.then(|| Span::new(start + open, start + close))));
        }
        at = close + 1;
    }
    match t[1..t.len() - 1].contains(['(', '[']) {
        true => Vec::new(),
        false => out,
    }
}

fn text(v: Option<&Value>) -> Option<&str> {
    match v {
        Some(Value::Text(t)) => Some(t),
        _ => None,
    }
}

pub(crate) fn expr(v: Option<&Value>) -> Option<&PyExpr> {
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
    pub fn new<'a>(message: String, name: &str, among: impl IntoIterator<Item = &'a String>) -> Missing {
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

/// Pictures the game has by itself.
const PICTURES: &[&str] = &["black", "text"];
/// The channels every story has.
const CHANNELS: &[&str] = &["music", "sound", "audio", "voice"];
const PICTURE_ENDS: &[&str] = &[".png", ".jpg", ".jpeg", ".webp"];

pub fn is_picture_file(name: &str) -> bool {
    let name = name.to_lowercase();
    PICTURE_ENDS.iter().any(|end| name.ends_with(end))
}

/// The pictures and sounds that a script may name.
pub(crate) struct Media<'a> {
    names: Option<&'a ProjectNames>,
    /// The attributes that pictures have, by tag. None if Python may make
    /// more of them.
    pictures: Option<BTreeMap<String, BTreeSet<String>>>,
    /// What `hide` may take away. None if Python may show things.
    shown: Option<BTreeSet<String>>,
    /// The names that `play` takes without quotes. None if they are not all
    /// known.
    audio: Option<BTreeSet<String>>,
    channels: BTreeSet<String>,
    clock: crate::clock::Names,
    places: crate::place::Names,
}

impl<'a> Media<'a> {
    pub fn read(ast: &Ast, actors: &Actors, names: Option<&'a ProjectNames>, known: Option<&BTreeSet<String>>) -> Self {
        let own = ast.nodes.iter().filter_map(|n| match &n.kind {
            NodeKind::Python { code, .. } | NodeKind::EarlyPython { code, .. } => Some(code.source.as_ref()),
            _ => None,
        });
        let files = names.iter().flat_map(|n| n.python.iter().map(String::as_str));
        let python: Vec<&str> = own.chain(files).collect();
        let says = |words: &[&str]| python.iter().any(|c| words.iter().any(|w| c.contains(w)));

        let mut pictures = BTreeMap::<String, BTreeSet<String>>::new();
        let files = names.iter().flat_map(|n| n.images.iter().cloned());
        let all = images(ast).into_iter().chain(files);
        for name in all.chain(PICTURES.iter().map(|p| (*p).to_owned())) {
            let mut words = name.split_whitespace().map(str::to_owned);
            if let Some(tag) = words.next() {
                pictures.entry(tag).or_default().extend(words);
            }
        }
        let mut shown: BTreeSet<String> = pictures.keys().chain(actors.keys()).cloned().collect();
        let mut layered = false;
        for node in &ast.nodes {
            match &node.kind {
                NodeKind::Show { imspec, .. }
                | NodeKind::Scene {
                    imspec: Some(imspec), ..
                } => {
                    shown.extend(imspec.tag.clone());
                    // `show expression` is known by its code.
                    shown.extend(imspec.expression.iter().map(|e| e.text.clone()));
                }
                NodeKind::User(u) => layered |= u.name == ["layeredimage"],
                _ => {}
            }
        }
        let more = layered || says(&["image(", "copy_images", "adjust_attributes", "attribute_callbacks"]);

        let sounds = names.and_then(|n| n.sounds.as_ref());
        let audio = sounds.zip(known).filter(|_| !says(&["audio."])).map(|(files, known)| {
            let stem = |f: &String| {
                let file = f.rsplit('/').next().unwrap_or(f);
                file.rsplit_once('.').map_or(file, |s| s.0).to_lowercase()
            };
            let files = files.iter().map(stem).filter(|s| s.chars().all(is_word_char));
            let defined = ast.nodes.iter().filter_map(|n| match &n.kind {
                NodeKind::Define { store, name, .. } | NodeKind::Default { store, name, .. } => {
                    (store.ends_with("audio")).then(|| name.clone())
                }
                _ => None,
            });
            files.chain(defined).chain(known.iter().cloned()).collect()
        });

        let mut channels: BTreeSet<String> = CHANNELS.iter().map(|c| (*c).to_owned()).collect();
        for code in python.iter().filter(|c| c.contains("_channel")) {
            channels.extend(code.split(['"', '\'']).map(str::to_owned));
        }
        Media {
            names,
            pictures: names.filter(|_| !more).map(|_| pictures),
            shown: names
                .filter(|_| !more && !says(&["renpy.show", "renpy.scene"]))
                .map(|_| shown),
            audio,
            channels,
            clock: crate::clock::Names::read(ast),
            places: crate::place::Names::read(ast),
        }
    }

    /// The words of a `show` or a `scene` that no picture has.
    fn picture(&self, imspec: &ImageSpec, actors: &Actors) -> Vec<Missing> {
        let Some(pictures) = &self.pictures else {
            return Vec::new();
        };
        let Some(tag) = imspec.name.first().filter(|_| imspec.expression.is_none()) else {
            return Vec::new();
        };
        let Some(known) = pictures.get(tag) else {
            let all: BTreeSet<String> = pictures.keys().chain(actors.keys()).cloned().collect();
            let message = format!("The project has no character or picture named '{tag}'.");
            return vec![Missing::new(message, tag, &all)];
        };
        // `show text "Words"` ends with what it shows.
        if imspec.name.last().is_some_and(|w| w.ends_with(['"', '\''])) {
            return Vec::new();
        }
        let words = imspec.name[1..].iter().map(|w| w.trim_start_matches('-'));
        let words = words.filter(|w| !known.contains(*w));
        words
            .map(|w| Missing::new(format!("No picture of '{tag}' is named '{w}'."), w, known))
            .collect()
    }

    pub fn check_show(&self, imspec: &ImageSpec, actors: &Actors) -> Vec<Missing> {
        match imspec.name.first().is_some_and(|tag| actors.contains_key(tag)) {
            true => check_show(imspec, actors),
            false => self.picture(imspec, actors),
        }
    }

    pub fn check_hide(&self, imspec: &ImageSpec) -> Option<Missing> {
        let tag = imspec.name.first().filter(|_| imspec.expression.is_none())?;
        let shown = self.shown.as_ref().filter(|s| !s.contains(tag))?;
        Some(Missing::new(
            format!("Nothing in the story is shown as '{tag}'."),
            tag,
            shown,
        ))
    }

    /// What a `pick` names and nothing in the project is called. An area of
    /// a picture may have any name.
    pub fn check_pick(&self, items: &[PickItem]) -> Vec<Missing> {
        let items = items.iter().filter(|i| i.area.is_none());
        items
            .filter_map(|item| match &item.target {
                PickTarget::Tag(tag) => {
                    let shown = self.shown.as_ref().filter(|s| !s.contains(&tag.text))?;
                    let message = format!("The project has no character or picture named '{}'.", tag.text);
                    Some(Missing {
                        span: Some(tag.span),
                        ..Missing::new(message, &tag.text, shown)
                    })
                }
                PickTarget::Name(e) => {
                    let names = self.names?;
                    let name = literal(e).filter(|n| !names.spots.contains(*n) && !names.props.contains(*n))?;
                    let message = format!("No scene of the project has anything named '{name}'.");
                    Some(Missing {
                        span: inside(e),
                        ..Missing::new(message, name, names.spots.iter().chain(&names.props))
                    })
                }
            })
            .collect()
    }

    /// `scene` with a picture's words in another order, or with some of them.
    fn finds(&self, imspec: &ImageSpec) -> bool {
        self.pictures.is_none() || self.picture(imspec, &Actors::new()).is_empty()
    }

    /// A picture's file that is not there.
    pub fn check_file(&self, e: &PyExpr) -> Option<Missing> {
        let files = self.names?.pictures.as_ref()?;
        let file = literal(e).filter(|f| is_picture_file(f) && !f.contains(['[', '{']))?;
        let inside = file.strip_prefix("Story/").unwrap_or(file);
        if files.contains(inside) || files.contains(&format!("images/{inside}")) {
            return None;
        }
        // Another folder of the project: its files are not known here.
        let top = |f: &str| f.split_once('/').map(|s| s.0.to_owned());
        let folders: BTreeSet<_> = files.iter().filter_map(|f| top(f)).collect();
        if top(inside).is_some_and(|t| t != "images" && !folders.contains(&t)) {
            return None;
        }
        let mut found = Missing::new(format!("The project has no picture file '{file}'."), file, files);
        found.near = near_file(file, files).or(found.near);
        found.span = self::inside(e);
        Some(found)
    }

    /// The files that a block of movements shows.
    pub fn check_atl(&self, atl: &Atl) -> Vec<Missing> {
        let mut out = Vec::new();
        for step in &atl.steps {
            match step {
                Step::Contains(e) => out.extend(self.check_file(e)),
                Step::Line(moves) => out.extend(moves.expressions.iter().filter_map(|(e, _)| self.check_file(e))),
                Step::Block(a) => out.extend(self.check_atl(a)),
                Step::Children(all) | Step::Parallel(all) => all.iter().for_each(|a| out.extend(self.check_atl(a))),
                Step::Choice(all) => all.iter().for_each(|(_, a)| out.extend(self.check_atl(a))),
                Step::On(all) => all.iter().for_each(|(_, a)| out.extend(self.check_atl(a))),
                _ => {}
            }
        }
        out
    }

    /// Problems in `play`, `queue`, `stop` and `voice`.
    fn check_sound(&self, statement: &str, p: &Value) -> Vec<Missing> {
        let channel = p.get("channel");
        let channel = text(channel).map(|c| c.trim_matches(['"', '\'']));
        if statement != "voice" {
            let plain = channel.filter(|c| !c.is_empty() && c.chars().all(is_word_char) && *c != "None");
            if let Some(c) = plain.filter(|c| self.names.is_some() && !self.channels.contains(*c)) {
                let message = format!("There is no sound channel named '{c}'.");
                return vec![Missing::new(message, c, &self.channels)];
            }
        }
        if statement == "stop" {
            return Vec::new();
        }
        let Some(e) = expr(p.get("file")).or_else(|| expr(Some(p))) else {
            return Vec::new();
        };
        if let Some(audio) = &self.audio {
            let name = e.text.trim();
            let plain = name.chars().all(is_word_char) && name.starts_with(|c: char| c.is_alphabetic());
            if plain && !audio.contains(name) && !matches!(name, "None" | "True" | "False") {
                return vec![Missing {
                    span: Some(e.span),
                    ..Missing::new(format!("The project has no sound named '{name}'."), name, audio)
                }];
            }
        }
        // A channel of the project may put a folder before its names.
        let own = channel.is_some_and(|c| !CHANNELS.contains(&c));
        let sounds = self.names.and_then(|n| n.sounds.as_ref()).filter(|_| !own);
        sounds.map_or_else(Vec::new, |s| check_sounds(e, s))
    }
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
pub(crate) fn check_scene(
    imspec: &ImageSpec,
    images: &BTreeSet<String>,
    media: &Media<'_>,
    names: &ProjectNames,
) -> Option<Missing> {
    if imspec.expression.is_some() {
        return None;
    }
    let name = imspec.name.join(" ");
    let known =
        name == "black" || names.scenes.contains(&name) || names.images.contains(&name) || images.contains(&name);
    (!known && !media.finds(imspec)).then(|| {
        let all = names.scenes.iter().chain(&names.images).chain(images);
        Missing::new(format!("The project has no scene or image named '{name}'."), &name, all)
    })
}

fn missing(p: &Value, field: &str, kind: &str, set: &BTreeSet<String>) -> Option<Missing> {
    missing_of("project", p, field, kind, set)
}

pub(crate) fn missing_of(whose: &str, p: &Value, field: &str, kind: &str, set: &BTreeSet<String>) -> Option<Missing> {
    let e = expr(p.get(field))?;
    let n = literal(e)?;
    (!set.contains(n)).then(|| Missing {
        span: inside(e),
        ..Missing::new(format!("The {whose} has no {kind} named '{n}'."), n, set)
    })
}

/// Where the text of a literal is, without its quotes.
pub(crate) fn inside(e: &PyExpr) -> Option<Span> {
    let (start, end) = (e.span.start as usize, e.span.end as usize);
    (end - start == e.text.len() && end > start + 1).then(|| Span::new(start + 1, end - 1))
}

/// The file likely meant, whatever folder it is in.
fn near_file(file: &str, files: &BTreeSet<String>) -> Option<String> {
    let leaf = |f: &str| f.rsplit('/').next().unwrap_or(f).to_lowercase();
    let wanted = leaf(file);
    let leaves: Vec<String> = files.iter().map(|f| leaf(f)).collect();
    let near = match leaves.contains(&wanted) {
        true => wanted.as_str(),
        false => closest(&wanted, leaves.iter().map(String::as_str))?,
    };
    files.iter().find(|f| leaf(f) == near).cloned()
}

/// The sound files that a `play`, a `queue` or a `voice` names and the
/// project does not have.
fn check_sounds(e: &PyExpr, sounds: &BTreeSet<String>) -> Vec<Missing> {
    let all = literals(e).into_iter();
    all.filter_map(|(file, span)| check_sound_file(file, span, sounds))
        .collect()
}

fn check_sound_file(file: &str, span: Option<Span>, sounds: &BTreeSet<String>) -> Option<Missing> {
    // `<loop 2.0>` before the name, and silence, are Ren'Py's. The game
    // finds a file without its folder, and whatever its letters are.
    let whole = file;
    let file = match file.strip_prefix('<').and_then(|f| f.split_once('>')) {
        Some((_, rest)) => rest,
        None => file,
    };
    let span = span.map(|s| Span::new(s.start as usize + whole.len() - file.len(), s.end as usize));
    if file.is_empty() || file.contains(['[', '{', '<']) {
        return None;
    }
    let lower = file.to_lowercase();
    let named = |s: &String| {
        let s = s.to_lowercase();
        s == lower || ["sounds/", "audio/"].iter().any(|f| s.strip_prefix(f) == Some(&lower))
    };
    if let Some(kind) = [".m4a", ".aac", ".wma"].iter().find(|e| lower.ends_with(**e)) {
        return Some(Missing {
            span,
            ..Missing::new(
                format!("The game does not play {kind} files. Save it as Opus, Ogg Vorbis, MP3, FLAC or WAV."),
                file,
                None::<&String>,
            )
        });
    }
    if sounds.iter().any(named) {
        return None;
    }
    let mut found = Missing::new(format!("The project has no sound file '{file}'."), file, sounds);
    found.near = near_file(file, sounds).or(found.near);
    found.span = span;
    Some(found)
}

fn undeclared(tag: &str, actors: &Actors) -> Missing {
    Missing::new(
        format!("'{tag}' is not declared with an actor statement."),
        tag,
        actors.keys(),
    )
}

/// Problems in one of the registered statements.
pub(crate) fn check(u: &UserStatement, actors: &Actors, media: &Media<'_>) -> Vec<Missing> {
    let mut out = Vec::new();
    let name = u.name.join(" ");
    let p = &u.parsed;
    if matches!(p, Value::Own(_)) {
        return out;
    }
    if matches!(u.name[0].as_str(), "play" | "queue" | "stop" | "voice") {
        return media.check_sound(&u.name[0], p);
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
    if u.name[0] == "clock" {
        out.extend(media.clock.check(&name, p));
    }
    out.extend(media.places.check(&name, p, media));
    let Some(names) = media.names else {
        return out;
    };
    let mut want = |field: &str, kind: &str, set: &BTreeSet<String>| out.extend(missing(p, field, kind, set));
    match name.as_str() {
        "shot" => want("camera", "camera", &names.cameras),
        "light" if p.get("group") == Some(&Value::Bool(true)) => want("light", "light group", &names.light_groups),
        "light" => want("light", "light", &names.lights),
        "daytime" => {
            if let Some(times) = &media.clock.times {
                want("time", "time of day", &times.union(&names.daytimes).cloned().collect());
            }
        }
        "weather" => want("weather", "weather", &names.weathers),
        "event" => want("event", "event", &names.events),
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
