// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The box that explains a word of a script: how it is written, what it
//! does, its parts, an example, and where the scripts give it. A problem
//! there is explained first, with the changes that put it right.

use std::ops::Range;

use egui::text::{LayoutJob, TextFormat};
use egui::{Pos2, Rect, Sense, Stroke, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_script::reference::{Entry, Kind};
use rk_script::{topic, About, Fix, Given, Gives, Item, Offered, Registry, Space, Token};

use super::look::{snippet, Style};
use super::problems::Mark;
use crate::content;
use crate::state::{Look, State};
use crate::widgets::{self, flat_button, glyph};

/// How wide the box is at most, and how tall before it scrolls.
pub const WIDTH: f32 = 460.0;
const TALL: f32 = 420.0;
/// The room beside its text, and over and under it.
pub const SIDE: f32 = 12.0;
const ENDS: f32 = 8.0;

/// What a code line is a piece of, so that it has the right colours.
#[derive(Clone, Copy, Default)]
enum Inside {
    #[default]
    Script,
    Screen,
    Python,
    Said,
}

impl Inside {
    /// What stands around the line then.
    fn around(self) -> (&'static str, &'static str) {
        match self {
            Inside::Script => ("", ""),
            Inside::Screen => ("screen a():\n    ", ""),
            Inside::Python => ("$ ", ""),
            Inside::Said => ("x \"", "\""),
        }
    }
}

/// What the box tells about a word.
#[derive(Default)]
pub struct Card {
    glyph: &'static str,
    /// The kind of thing it is, coloured as in the text.
    kind: &'static str,
    token: Option<Token>,
    code: String,
    inside: Inside,
    /// The code tells how a word is written, with words in the place of
    /// what goes there.
    usage: bool,
    pub(super) about: String,
    note: &'static str,
    parts: Vec<(String, String)>,
    /// The part the word is.
    part: Option<usize>,
    example: String,
    /// The script and the line that give the name.
    place: Option<(String, u32)>,
    uses: Option<usize>,
    /// The file of a picture of it.
    pub picture: Option<std::path::PathBuf>,
    pub texture: Option<egui::TextureHandle>,
    /// Who the picture is of.
    person: Option<Person>,
}

/// Who a character is, and what the scripts can use of them.
#[derive(Default)]
struct Person {
    name: String,
    pub(super) about: String,
    has: Vec<(String, String)>,
}

impl Card {
    /// Reads its picture, when that is there.
    pub fn load(&mut self, ui: &Ui, st: &mut State) {
        if self.texture.is_none() {
            let picture = self.picture.as_ref();
            self.texture = picture.and_then(|p| st.library.thumb(ui.ctx(), p).cloned());
        }
    }
}

/// What was picked in the box.
pub enum Pick {
    Fix(Fix),
    /// A script, and a line counted from 1.
    Go(String, u32),
    /// Every place that the name is used.
    Uses,
}

/// How a word of the language is shown: its picture, what it is called,
/// its colour, and what it is written in.
fn entry_kind(kind: Kind) -> (&'static str, &'static str, Token, Inside) {
    match kind {
        Kind::Statement => (icon::TERMINAL, "Statement", Token::Keyword, Inside::Script),
        Kind::Screen => (icon::BROWSER, "Screen element", Token::Keyword, Inside::Screen),
        Kind::Property => (icon::SLIDERS_HORIZONTAL, "Property", Token::Parameter, Inside::Screen),
        Kind::Tag => (icon::TEXT_AA, "Text tag", Token::Tag, Inside::Said),
        Kind::Function => (icon::FUNCTION, "Function", Token::Function, Inside::Python),
        Kind::Type => (icon::CUBE, "Class", Token::Type, Inside::Python),
        Kind::Action => (icon::CURSOR_CLICK, "Button action", Token::Type, Inside::Python),
        Kind::Value => (icon::BRACKETS_CURLY, "Value", Token::Constant, Inside::Python),
        Kind::Word => (icon::CODE, "Python", Token::Control, Inside::Python),
    }
}

/// How something offered while typing is shown.
pub fn offered_kind(offered: &Offered, given: &[Given]) -> (&'static str, &'static str, Token) {
    use crate::kinds::Kind as Held;
    match offered {
        Offered::Word(Some(entry), Some(_)) => (icon::SLIDERS_HORIZONTAL, entry_kind(entry.kind).1, Token::Parameter),
        Offered::Word(Some(entry), None) => {
            let (glyph, name, token, _) = entry_kind(entry.kind);
            (glyph, name, token)
        }
        Offered::Word(None, _) => (icon::CODE, "", Token::Name),
        Offered::Given(i) => given.get(*i).map_or((icon::CODE, "", Token::Name), |g| kind(g.gives)),
        Offered::Local => (icon::BRACKETS_CURLY, "Variable", Token::Name),
        Offered::Parameter => (icon::SLIDERS_HORIZONTAL, "Parameter", Token::Parameter),
        Offered::Attribute => (icon::SMILEY, "Look", Token::Image),
        Offered::Scene => (Held::Scene.glyph(), "Scene", Token::Image),
        Offered::Picture => (icon::IMAGE, "Picture", Token::Image),
        Offered::Sound => (icon::MUSIC_NOTE, "Sound", Token::Sound),
        Offered::Pose => (Held::Pose.glyph(), "Pose", Token::String),
        Offered::Animation => (Held::Animation.glyph(), "Animation", Token::String),
        Offered::Camera => (Held::Camera.glyph(), "Camera", Token::String),
        Offered::Light => (Held::Light.glyph(), "Light", Token::String),
        Offered::Door => (icon::DOOR, "Door", Token::String),
        Offered::Prop => (Held::Item.glyph(), "Item", Token::String),
        Offered::Marker => (icon::BOOKMARK_SIMPLE, "Marker", Token::String),
        Offered::Time => (icon::CLOCK, "Time", Token::String),
        Offered::Place => (Held::Flag.glyph(), "Place", Token::String),
        Offered::Card => (Held::Character.glyph(), "Character", Token::String),
    }
}

/// What there is to tell about something offered while typing.
pub fn offered(st: &mut State, item: &Item) -> Option<Card> {
    let (glyph, kind, token) = offered_kind(&item.offered, &st.story.checked.given);
    let mut card = match &item.offered {
        Offered::Word(entry, part) => from_entry((*entry)?, *part),
        Offered::Given(i) => with_picture(st, st.story.checked.given.get(*i)?),
        Offered::Scene => {
            let rel = crate::story::scene_names(&st.project).remove(&item.name)?;
            scene(st, &rel)
        }
        Offered::Sound => sound(st, &item.name)?,
        Offered::Picture => picture(st, &item.name)?,
        Offered::Card => Card {
            code: item.name.clone(),
            inside: Inside::Python,
            picture: Some(st.project.root.join(&item.name)),
            person: Some(person(st, &item.name)),
            ..Card::default()
        },
        Offered::Parameter if !item.detail.is_empty() => Card {
            code: item.insert.clone(),
            inside: Inside::Python,
            about: item.detail.clone(),
            ..Card::default()
        },
        _ => return None,
    };
    if card.kind.is_empty() {
        (card.glyph, card.kind, card.token) = (glyph, kind, Some(token));
    }
    // It goes when the list does, so it leads nowhere.
    (card.place, card.uses) = (None, None);
    Some(card)
}

fn from_entry(entry: &Entry, part: Option<&str>) -> Card {
    let (glyph, kind, token, inside) = entry_kind(entry.kind);
    let own = |(name, about): &(&str, &str)| ((*name).to_owned(), (*about).to_owned());
    Card {
        glyph,
        kind,
        token: Some(token),
        code: entry.usage.join("\n"),
        inside,
        usage: true,
        about: entry.about.to_owned(),
        note: entry.note.unwrap_or_default(),
        parts: entry.parts.iter().map(own).collect(),
        part: part.and_then(|part| entry.parts.iter().position(|p| p.0 == part)),
        example: entry.example.trim_end().to_owned(),
        ..Card::default()
    }
}

/// A kind of name: its picture, what it is called and its colour.
pub fn kind(gives: Gives) -> (&'static str, &'static str, Token) {
    match gives {
        Gives::Label => (icon::BOOKMARK_SIMPLE, "Label", Token::Label),
        Gives::Character => (icon::USER, "Character", Token::Speaker),
        Gives::Variable => (icon::BRACKETS_CURLY, "Variable", Token::Name),
        Gives::Constant => (icon::BRACKETS_CURLY, "Constant", Token::Name),
        Gives::Function => (icon::FUNCTION, "Function", Token::Function),
        Gives::Class => (icon::CUBE, "Class", Token::Type),
        Gives::Screen => (icon::BROWSER, "Screen", Token::Name),
        Gives::Transform => (icon::ARROWS_OUT_CARDINAL, "Transform", Token::Name),
        Gives::Style => (icon::PALETTE, "Style", Token::Name),
        Gives::Image => (icon::IMAGE, "Picture", Token::Image),
        Gives::Statement => (icon::TERMINAL, "Statement", Token::Keyword),
        Gives::Actor => (icon::PERSON, "Actor", Token::Speaker),
        Gives::Module => (icon::FILE_PY, "Python file", Token::Type),
    }
}

fn from_given(given: &Given) -> Card {
    let (glyph, kind, token) = kind(given.gives);
    let python = matches!(given.gives, Gives::Function | Gives::Class) || rk_script::is_python(&given.file);
    Card {
        glyph,
        kind,
        token: Some(token),
        code: given.code.clone(),
        inside: if python { Inside::Python } else { Inside::Script },
        about: given.about.clone(),
        place: Some((given.file.clone(), given.line)),
        uses: Some(given.uses),
        ..Card::default()
    }
}

/// A name the scripts give, and the character it is.
fn with_picture(st: &State, found: &Given) -> Card {
    let mut card = from_given(found);
    if found.gives == Gives::Image {
        let mut files = found
            .code
            .split(['"', '\''])
            .filter(|f| rk_script::lint::is_picture_file(f));
        if let Some(shown) = files.next().and_then(|f| picture(st, f)) {
            (card.about, card.picture, card.person) = (shown.about, shown.picture, shown.person);
        }
        return card;
    }
    let tag = quoted(&found.code, "image").unwrap_or(&found.name);
    let given = &st.story.checked.given;
    let Some(actor) = given.iter().find(|g| g.gives == Gives::Actor && g.name == tag) else {
        return card;
    };
    let Some(file) = quoted(&actor.code, "card") else {
        return card;
    };
    let mut person = person(st, file);
    let text = st.story.checked.texts.get(&actor.file).map_or("", String::as_str);
    let mut lines = text.lines().skip(actor.line as usize - 1);
    let deep = |l: &str| l.len() - l.trim_start().len();
    let base = lines.next().map_or(0, deep);
    let block: Vec<&str> = lines
        .take_while(|l| l.trim().is_empty() || deep(l) > base)
        .map(str::trim)
        .collect();
    for (word, title) in [("expression", "Expressions"), ("outfit", "Outfits"), ("pose", "Poses")] {
        let named = block.iter().filter_map(|l| l.strip_prefix(word)?.strip_prefix(' '));
        let names: Vec<&str> = named.filter_map(|l| l.split(['=', ' ']).next()).collect();
        if !names.is_empty() {
            person.has.push((title.to_owned(), some(&names)));
        }
    }
    let speaks = given.iter().filter(|g| g.gives == Gives::Character);
    let speaks: Vec<&str> = speaks
        .filter(|g| quoted(&g.code, "image") == Some(tag))
        .map(|g| g.name.as_str())
        .collect();
    if found.gives == Gives::Actor {
        if !speaks.is_empty() {
            person.has.push(("Speaks as".to_owned(), some(&speaks)));
        }
        // The rest of its lines are told by the names.
        card.code = actor.code.lines().next().unwrap_or_default().to_owned();
    }
    card.picture = Some(st.project.root.join(file));
    card.person = Some(person);
    card
}

/// Who a character file is of.
fn person(st: &State, file: &str) -> Person {
    use crate::profile::{Profile, CLUBS, PERSONALITIES};
    let mut person = Person::default();
    if let Ok(card) = rk_card::Card::load(st.project.root.join(file)) {
        let p = Profile::read(&card.parameter);
        person.name = format!("{} {}", p.last_name, p.first_name).trim().to_owned();
        let of = |list: &[&'static str], n: i64| usize::try_from(n).ok().and_then(|n| list.get(n).copied());
        let about = [
            of(&PERSONALITIES, p.personality).filter(|_| !p.male),
            of(&CLUBS, p.club),
        ];
        person.about = about.into_iter().flatten().collect::<Vec<_>>().join(", ");
    }
    if let Some(name) = st.project.character_name(file) {
        person.name = name.to_owned();
    }
    if person.name.is_empty() {
        person.name = content::leaf(file).to_owned();
    }
    person
}

/// The first of some names.
fn some(names: &[&str]) -> String {
    let more = names.len().saturating_sub(8);
    let mut text = names[..names.len() - more].join(", ");
    if more > 0 {
        text += &format!(" and {more} more");
    }
    text
}

/// The text in quotes after `before`.
fn quoted<'a>(code: &'a str, before: &str) -> Option<&'a str> {
    let rest = code.split_once(before)?.1.trim_start_matches([' ', '=']);
    let quote = rest.chars().next().filter(|c| matches!(c, '"' | '\''))?;
    rest[1..].split(quote).next()
}

/// What there is to tell about the byte `at` of a text, and the bytes it
/// is about.
pub fn card(st: &mut State, text: &str, at: usize) -> Option<(Range<usize>, Card)> {
    let rel = st.story.open.clone().unwrap_or_default();
    let topic = topic(text, at, st.story.registry.of(&rel))?;
    let span = topic.span.start as usize..topic.span.end as usize;
    let given = |name: &str, gives: &[Gives]| {
        let all = st.story.checked.given.iter();
        let mut named = all.filter(|g| g.name == name && (gives.is_empty() || gives.contains(&g.gives)));
        named.next()
    };
    let card = match topic.about {
        About::Language => from_entry(topic.entry?, topic.part),
        About::Statement => with_picture(st, given(&topic.name, &[Gives::Statement])?),
        About::Label => from_given(given(&topic.name, &[Gives::Label])?),
        About::Sound => sound(st, &topic.name)?,
        About::Picture => picture(st, &topic.name)?,
        About::Scene => match crate::story::scene_names(&st.project).remove(&topic.name) {
            Some(rel) => scene(st, &rel),
            None => match given(&topic.name, &[Gives::Image]) {
                Some(found) => with_picture(st, found),
                None => picture(st, &topic.name)?,
            },
        },
        About::Name => {
            if let Some(card) = local(st, &rel, text, at) {
                return Some((span, card));
            }
            let checked = &st.story.checked;
            let key = checked.names.at(&rel, text, at, &st.story.registry).map(|n| n.key);
            let module = key.as_ref().filter(|k| k.space == Space::Module);
            if let Some(key) = module {
                let own = checked.given.iter().find(|g| g.key == *key);
                return own.map(|own| (span, with_picture(st, own)));
            }
            // The story's names are not known by themselves in Python files.
            let apart = key.is_some_and(|k| k.scope.is_some_and(|s| s.starts_with("module ")));
            if apart {
                return topic.entry.map(|entry| (span, from_entry(entry, topic.part)));
            }
            // Of `points.total`, what is known is `points`.
            let owner = topic.name.split('.').next().unwrap_or_default();
            let found = given(&topic.name, &[]).or_else(|| {
                let first = given(owner, &[]);
                first.or_else(|| {
                    let mut all = st.story.checked.given.iter();
                    all.find(|g| g.gives == Gives::Image && g.name.split(' ').next() == Some(owner))
                })
            });
            match (found, topic.entry) {
                // A setting of the game, which the project only fills.
                (_, Some(entry)) if topic.name.starts_with("config.") => from_entry(entry, topic.part),
                (Some(found), _) => with_picture(st, found),
                (None, Some(entry)) => from_entry(entry, topic.part),
                (None, None) => picture(st, &shown(text, &span))?,
            }
        }
    };
    Some((span, card))
}

/// A name that only a function or a screen knows.
fn local(st: &State, rel: &str, text: &str, at: usize) -> Option<Card> {
    let registry = &st.story.registry;
    let names = rk_script::Names::read([(rel, text)], registry);
    let key = &names.in_file(rel, at)?.key;
    let scope = key.scope.as_deref().filter(|_| key.space == Space::Code)?;
    let (_, span) = names.given(key)?;
    let start = text[..span.start as usize].rfind('\n').map_or(0, |n| n + 1);
    let code = text[start..].split('\n').next().unwrap_or_default().trim();
    let owner = match scope.split_once(' ') {
        Some((_, name)) => name,
        None => scope.rsplit('.').next().unwrap_or(scope),
    };
    Some(Card {
        glyph: icon::BRACKETS_CURLY,
        kind: "Variable",
        code: code.to_owned(),
        inside: Inside::Python,
        about: format!("Only in {owner}."),
        uses: Some(names.uses(key).count() - 1),
        ..Card::default()
    })
}

/// What the statement of a line is, for a problem that is on no word.
pub fn line_card(st: &State, text: &str, at: usize) -> Option<Card> {
    let start = text[..at].rfind('\n').map_or(0, |n| n + 1);
    let first = start + text[start..].len() - text[start..].trim_start_matches(' ').len();
    let rel = st.story.open.as_deref().unwrap_or_default();
    let topic = topic(text, first, st.story.registry.of(rel))?;
    Some(from_entry(topic.entry?, None))
}

/// What a scene holds that a script can name.
fn scene(st: &mut State, rel: &str) -> Card {
    use crate::scene::Content;
    let mut parts: Vec<(String, String)> = Vec::new();
    if let Ok(scene) = st.project.read_scene_at(rel) {
        for (what, is) in [
            (
                "Characters",
                (|c| matches!(c, Content::Character { .. })) as fn(&Content) -> bool,
            ),
            ("Cameras", |c| matches!(c, Content::Camera { .. })),
            ("Lights", |c| matches!(c, Content::Light { .. })),
            ("Doors", |c| matches!(c, Content::MapDoor { .. })),
        ] {
            let names: Vec<&str> = scene
                .objects()
                .iter()
                .filter(|o| is(&o.content))
                .map(|o| o.name.as_str())
                .collect();
            if !names.is_empty() {
                parts.push((what.to_owned(), some(&names)));
            }
        }
    }
    Card {
        glyph: icon::MAP_TRIFOLD,
        kind: "Scene",
        token: Some(Token::Image),
        code: rel.to_owned(),
        inside: Inside::Python,
        person: Some(Person {
            has: parts,
            ..Person::default()
        }),
        picture: st.scene_picture(rel),
        ..Card::default()
    }
}

fn sound(st: &State, name: &str) -> Option<Card> {
    let places = [name.to_owned(), format!("Story/{name}")];
    let (rel, size) = places.into_iter().find_map(|rel| {
        let file = std::fs::metadata(st.project.root.join(&rel)).ok()?;
        Some((rel, file.len()))
    })?;
    Some(Card {
        glyph: icon::MUSIC_NOTE,
        kind: "Sound",
        token: Some(Token::Sound),
        about: format!("{:.1} MB", size as f64 / 1e6),
        code: rel,
        inside: Inside::Python,
        ..Card::default()
    })
}

/// The words after `show` or `hide` up to the one at `span`: the picture
/// they mean.
fn shown(text: &str, span: &Range<usize>) -> String {
    let start = text[..span.start].rfind('\n').map_or(0, |n| n + 1);
    let line = text[start..].split('\n').next().unwrap_or_default().trim();
    let words = line.strip_prefix("show ").or_else(|| line.strip_prefix("hide "));
    let mut words = words.unwrap_or_default().split([' ', ':']).filter(|w| !w.is_empty());
    let mut name: Vec<&str> = words.next().into_iter().collect();
    name.extend(words.take_while(|w| !rk_script::highlight::CLAUSES.contains(w)));
    match name.contains(&&text[span.clone()]) {
        true => name.join(" "),
        false => String::new(),
    }
}

/// A picture of the story, by its file or by the name its file gives it.
fn picture(st: &State, name: &str) -> Option<Card> {
    let root = &st.project.root;
    let files = st.story.checked.holds.pictures.as_ref()?;
    let file = if rk_script::lint::is_picture_file(name) {
        let inside = name.strip_prefix("Story/").unwrap_or(name);
        let places = [inside.to_owned(), format!("images/{inside}")];
        places.into_iter().find(|f| files.contains(f))?
    } else {
        let mut own = files.iter().filter(|f| f.starts_with("images/"));
        let words = |f: &str| crate::story::scene_name(f);
        // A word alone means the first picture that starts with it.
        let whole = own.clone().find(|f| words(f) == name);
        let first = || own.find(|f| words(f).split(' ').next() == Some(name));
        whole.or_else(first)?.clone()
    };
    let rel = format!("Story/{file}");
    let size = image::image_dimensions(root.join(&rel)).ok();
    Some(Card {
        glyph: icon::IMAGE,
        kind: "Picture",
        token: Some(Token::Image),
        about: size.map_or_else(String::new, |(w, h)| format!("{w} x {h}")),
        picture: Some(root.join(&rel)),
        person: Some(Person::default()),
        code: rel,
        inside: Inside::Python,
        ..Card::default()
    })
}

/// The line a change makes, and the letters in it that are new. A change
/// that adds whole lines shows those.
fn preview(text: &str, fix: &Fix) -> Option<(String, Range<usize>)> {
    let (span, new) = fix.edits.first()?;
    let start = span.start as usize;
    if new.trim().contains('\n') {
        let added = new.trim_matches('\n').to_owned();
        let all = 0..added.len();
        return Some((added, all));
    }
    let new_start = start + new.len() - new.trim_start_matches('\n').len();
    let changed = fix.apply(text);
    let from = changed.get(..new_start)?.rfind('\n').map_or(0, |n| n + 1);
    let line = changed[from..].split('\n').next()?;
    let indent = line.len() - line.trim_start().len();
    let at = |byte: usize| byte.saturating_sub(from + indent).min(line.len() - indent);
    let lit = at(new_start)..at(start + new.trim_end_matches('\n').len());
    Some((line.trim_start().to_owned(), lit))
}

/// Words that are written as they are in how a statement is written, apart
/// from those that start a clause.
const WRITTEN: &[&str] = &[
    "action", "away", "auto", "close", "default", "evening", "free", "group", "hold", "in", "is", "lock", "night",
    "open", "rest", "show", "stop", "value",
];

/// The pieces of how a word is written: the word itself, what is written as
/// it is, and what stands for something else.
fn usage(code: &str, token: Token) -> Vec<(Range<usize>, Option<Token>)> {
    let mut out: Vec<(Range<usize>, Option<Token>)> = Vec::new();
    let mut start = 0;
    for line in code.split('\n') {
        // What the line starts with is what it is about.
        let named = line.find([' ', '(', ':']).unwrap_or(line.len());
        let mut at = 0;
        while let Some(c) = line[at..].chars().next() {
            let word = |c: char| c.is_alphanumeric() || matches!(c, '_' | '.');
            let (end, token) = if let ('"', Some(n)) = (c, line[at + 1..].find('"')) {
                (at + n + 2, Some(Token::String))
            } else if matches!(c, '{' | '<') {
                let end = line[at..].find('}').map_or(line.len(), |n| at + n + 1);
                (end, Some(Token::Tag))
            } else if word(c) {
                let end = line[at..].find(|c| !word(c)).map_or(line.len(), |n| at + n);
                let text = &line[at..end];
                let written = rk_script::highlight::CLAUSES.contains(&text) || WRITTEN.contains(&text);
                let kind = if at < named {
                    token
                } else if written && token == Token::Keyword {
                    Token::Keyword
                } else if text.starts_with(|c: char| c.is_ascii_digit()) {
                    Token::Number
                } else {
                    Token::Parameter
                };
                (end, Some(kind))
            } else {
                (at + c.len_utf8(), None)
            };
            out.push((start + at..start + end, token));
            at = end;
        }
        start += line.len() + 1;
    }
    out
}

/// Everything the box is drawn with.
pub struct Paint<'a> {
    pub k: &'a Look,
    pub style: &'a Style<'a>,
    pub registry: &'a Registry,
}

impl Paint<'_> {
    fn code(&self, ui: &mut Ui, text: &str, inside: Inside, lit: Range<usize>, room: f32) {
        let galley = snippet(ui, self.registry, self.style, inside.around(), text, lit, room);
        let (rect, _) = ui.allocate_exact_size(Vec2::new(room, galley.size().y), Sense::hover());
        ui.painter().galley(rect.min, galley, self.k.t.text);
    }

    /// A piece of Python in its colours.
    pub fn python(&self, ui: &Ui, text: &str) -> std::sync::Arc<egui::Galley> {
        let around = Inside::Python.around();
        snippet(ui, self.registry, self.style, around, text, 0..0, WIDTH)
    }

    fn words(&self, ui: &mut Ui, text: &str, color: egui::Color32) {
        ui.label(egui::RichText::new(text).font(self.k.font()).color(color));
    }

    /// A line over the whole width of the box.
    fn line(&self, ui: &mut Ui) {
        let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), 9.0), Sense::hover());
        let x = rect.x_range().expand(SIDE);
        ui.painter()
            .hline(x, rect.center().y, Stroke::new(1.0, self.k.t.border));
    }

    /// A problem, and the changes that put it right, each with the line it
    /// makes. `focus` gives the first one the keyboard.
    fn problem(&self, ui: &mut Ui, text: &str, m: &Mark, focus: bool) -> Option<Fix> {
        let (k, t) = (self.k, &self.k.t);
        let mut picked = None;
        let color = if m.warning { t.accent } else { t.stop };
        ui.horizontal_top(|ui| {
            let (rect, _) = ui.allocate_exact_size(Vec2::new(16.0, k.d.text + 4.0), Sense::hover());
            let mark = if m.warning { icon::WARNING } else { icon::X_CIRCLE };
            glyph(ui.painter(), k, rect.center(), mark, 15.0, color);
            ui.vertical(|ui| self.words(ui, &m.message, t.text_bright));
        });
        for (i, fix) in m.fixes.iter().enumerate() {
            ui.add_space(2.0);
            let button = flat_button(ui, k, Some(icon::LIGHTBULB), &fix.label, false, true);
            if focus && i == 0 {
                button.request_focus();
            }
            if button.has_focus() {
                let edge = Stroke::new(1.0, t.accent);
                let inside = egui::StrokeKind::Inside;
                ui.painter().rect_stroke(button.rect, k.radius(), edge, inside);
            }
            if button.clicked() {
                picked = Some(fix.clone());
            }
            if let Some((line, lit)) = preview(text, fix) {
                self.well(ui, |ui| {
                    let room = ui.available_width();
                    self.code(ui, &line, Inside::Script, lit, room);
                });
            }
        }
        picked
    }

    /// Code on a darker ground.
    fn well(&self, ui: &mut Ui, add: impl FnOnce(&mut Ui)) {
        egui::Frame::new()
            .fill(self.k.t.input)
            .corner_radius(self.k.t.radius)
            .inner_margin(egui::Margin::symmetric(8, 5))
            .show(ui, |ui| {
                ui.set_width(ui.available_width());
                add(ui);
            });
    }

    /// A picture, with who it is of and what they have beside it. A scene
    /// has no name there.
    fn person(&self, ui: &mut Ui, person: &Person, texture: Option<&egui::TextureHandle>) {
        let (k, t) = (self.k, &self.k.t);
        ui.horizontal_top(|ui| {
            let mut room = WIDTH;
            if let Some(texture) = texture {
                let size = texture.size_vec2();
                let frame = match person.name.is_empty() {
                    true => size * (200.0 / size.x).min(140.0 / size.y),
                    false => Vec2::new(120.0, 140.0),
                };
                let (rect, _) = ui.allocate_exact_size(frame, Sense::hover());
                ui.painter().rect_filled(rect, k.radius(), t.input);
                // It fills the frame, from the head down.
                let scale = (frame.x / size.x).max(frame.y / size.y);
                let seen = frame / (size * scale);
                let from = Pos2::new((1.0 - seen.x) / 2.0, 0.0);
                egui::Image::new(texture)
                    .uv(Rect::from_min_size(from, seen))
                    .corner_radius(t.radius)
                    .paint_at(ui, rect);
                let edge = Stroke::new(1.0, t.border);
                let inside = egui::StrokeKind::Inside;
                ui.painter().rect_stroke(rect, k.radius(), edge, inside);
                ui.add_space(8.0);
                room -= frame.x + 14.0;
            }
            ui.vertical(|ui| {
                ui.set_max_width(room);
                ui.add_space(2.0);
                if !person.name.is_empty() {
                    let font = egui::FontId::proportional(k.d.text + 3.0);
                    ui.label(egui::RichText::new(&person.name).font(font).color(t.text_bright));
                    if !person.about.is_empty() {
                        self.words(ui, &person.about, t.text_dim);
                    }
                    ui.add_space(4.0);
                }
                self.parts(ui, &person.has, None);
            });
        });
        ui.add_space(3.0);
    }

    /// The name of a part, or of what follows, and the text beside it.
    fn parts(&self, ui: &mut Ui, parts: &[(String, String)], lit: Option<usize>) {
        let (k, t) = (self.k, &self.k.t);
        let widest = parts.iter().map(|(name, _)| widgets::text_width(ui, name, k.mono()));
        let column = widest.fold(0.0, f32::max).min(130.0) + 14.0;
        let room = ui.available_width() - column;
        for (i, (name, about)) in parts.iter().enumerate() {
            let on = lit == Some(i);
            let mut job = LayoutJob::simple(about.clone(), k.font(), if on { t.text_bright } else { t.text }, room);
            job.wrap.max_width = room;
            let galley = ui.fonts_mut(|f| f.layout_job(job));
            let size = Vec2::new(column + room, galley.size().y.max(k.d.text + 2.0));
            let (rect, _) = ui.allocate_exact_size(size, Sense::hover());
            if on {
                let back = rect.expand2(Vec2::new(5.0, 3.0));
                ui.painter().rect_filled(back, k.radius(), t.select_soft);
            }
            let color = self.style.colors.color(Token::Parameter);
            let line = galley.rows.first().map_or(rect.height(), |r| r.rect().height());
            let at = Pos2::new(rect.left(), rect.top() + line / 2.0);
            let job = LayoutJob::single_section(name.clone(), TextFormat::simple(k.mono(), color));
            let named = ui.fonts_mut(|f| f.layout_job(job));
            ui.painter()
                .galley(at - Vec2::new(0.0, named.size().y / 2.0), named, color);
            ui.painter().galley(rect.min + Vec2::new(column, 0.0), galley, t.text);
        }
    }

    /// Draws the box, and gives what was picked in it.
    pub fn show(&self, ui: &mut Ui, text: &str, marks: &[&Mark], card: Option<&Card>, focus: bool) -> Option<Pick> {
        let (k, t) = (self.k, &self.k.t);
        let mut picked = None;
        ui.set_max_width(WIDTH);
        ui.spacing_mut().item_spacing = Vec2::new(6.0, 5.0);
        egui::ScrollArea::vertical().max_height(TALL).show(ui, |ui| {
            if card.is_none() || !marks.is_empty() {
                ui.add_space(ENDS);
            }
            for (i, m) in marks.iter().enumerate() {
                if i > 0 {
                    self.line(ui);
                }
                let fix = self.problem(ui, text, m, focus && i == 0);
                picked = fix.map(Pick::Fix).or(picked.take());
            }
            let Some(card) = card else {
                ui.add_space(ENDS);
                return;
            };
            if !marks.is_empty() {
                ui.add_space(3.0);
            }
            self.head(ui, card);
            if !card.about.is_empty() {
                self.words(ui, &card.about, t.text);
            }
            if let Some(person) = &card.person {
                self.person(ui, person, card.texture.as_ref());
            } else if let Some(texture) = &card.texture {
                let size = texture.size_vec2();
                let scale = (WIDTH / size.x).min(150.0 / size.y).min(1.0);
                let (rect, _) = ui.allocate_exact_size(size * scale, Sense::hover());
                let whole = Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0));
                ui.painter().image(texture.id(), rect, whole, egui::Color32::WHITE);
            }
            if !card.note.is_empty() {
                ui.horizontal_top(|ui| {
                    let (rect, _) = ui.allocate_exact_size(Vec2::new(16.0, k.d.text + 4.0), Sense::hover());
                    glyph(ui.painter(), k, rect.center(), icon::INFO, 15.0, t.accent);
                    ui.vertical(|ui| self.words(ui, card.note, t.text));
                });
            }
            // A problem is explained shortly: how it is written, and an
            // example.
            if !card.parts.is_empty() && marks.is_empty() {
                ui.add_space(3.0);
                self.parts(ui, &card.parts, card.part);
            }
            if !card.example.is_empty() {
                ui.add_space(3.0);
                self.well(ui, |ui| {
                    let room = ui.available_width();
                    self.code(ui, &card.example, Inside::Script, 0..0, room);
                });
            }
            if let Some((file, line)) = &card.place {
                self.line(ui);
                ui.horizontal(|ui| {
                    let name = format!("{}:{line}", content::leaf(file));
                    if flat_button(ui, k, Some(icon::ARROW_SQUARE_OUT), &name, false, false).clicked() {
                        picked = Some(Pick::Go(file.clone(), *line));
                    }
                    let uses = match card.uses {
                        Some(0) => "Not used".to_owned(),
                        Some(1) => "Used once".to_owned(),
                        Some(n) => format!("Used {n} times"),
                        None => String::new(),
                    };
                    if card.uses.is_some_and(|n| n > 0) {
                        if flat_button(ui, k, Some(icon::LIST), &uses, false, false).clicked() {
                            picked = Some(Pick::Uses);
                        }
                    } else {
                        self.words(ui, &uses, t.text_dim);
                    }
                });
            }
            ui.add_space(ENDS - 3.0);
        });
        picked
    }

    /// What it is, and how it is written, on a band of its own.
    fn head(&self, ui: &mut Ui, card: &Card) {
        let t = &self.k.t;
        let band = ui.painter().add(egui::Shape::Noop);
        let top = ui.cursor().top();
        ui.add_space(4.0);
        self.written(ui, card);
        let rest = Vec2::new(WIDTH, 2.0);
        let (end, _) = ui.allocate_exact_size(rest, Sense::hover());
        let band_rect = Rect::from_x_y_ranges(end.x_range().expand(SIDE), top..=end.bottom());
        ui.painter()
            .set(band, egui::Shape::rect_filled(band_rect, 0.0, t.header));
        let edge = Stroke::new(1.0, t.border);
        ui.painter().hline(band_rect.x_range(), band_rect.bottom(), edge);
        ui.add_space(2.0);
    }

    fn written(&self, ui: &mut Ui, card: &Card) {
        let (k, t) = (self.k, &self.k.t);
        let color = card.token.map_or(t.text, |token| self.style.colors.color(token));
        let (rect, _) = ui.allocate_exact_size(Vec2::new(WIDTH, k.d.text + 4.0), Sense::hover());
        let y = rect.center().y;
        glyph(
            ui.painter(),
            k,
            Pos2::new(rect.left() + 8.0, y),
            card.glyph,
            15.0,
            color,
        );
        let at = Pos2::new(rect.left() + 22.0, y);
        ui.painter()
            .text(at, egui::Align2::LEFT_CENTER, card.kind, k.small(), t.text_dim);
        if !card.usage {
            return self.code(ui, &card.code, card.inside, 0..0, WIDTH);
        }
        let mut job = LayoutJob::default();
        job.wrap.max_width = WIDTH;
        let mut last = 0;
        let mut put = |text: &str, color| job.append(text, 0.0, TextFormat::simple(k.mono(), color));
        for (piece, token) in usage(&card.code, card.token.unwrap_or(Token::Keyword)) {
            put(&card.code[last..piece.start], t.text_dim);
            let color = token.map_or(t.text_dim, |token| self.style.colors.color(token));
            put(&card.code[piece.clone()], color);
            last = piece.end;
        }
        let galley = ui.fonts_mut(|f| f.layout_job(job));
        let (rect, _) = ui.allocate_exact_size(Vec2::new(WIDTH, galley.size().y), Sense::hover());
        ui.painter().galley(rect.min, galley, t.text);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_script::Span;

    #[test]
    fn a_change_shows_the_line_it_makes() {
        let text = "label a:\n    shwo rin\n    if x\n";
        let fix = Fix::new("", Span::new(13, 17), "show");
        assert_eq!(preview(text, &fix), Some(("show rin".to_owned(), 0..4)));
        let fix = Fix::new("", Span::at(30), ":");
        assert_eq!(preview(text, &fix), Some(("if x:".to_owned(), 4..5)));
        // Whole lines are shown as they are.
        let fix = Fix::new("", Span::at(31), "\nlabel b:\n    pass\n");
        assert_eq!(preview(text, &fix).unwrap().0, "label b:\n    pass");
    }

    #[test]
    fn how_a_word_is_written_tells_what_to_replace() {
        let told = |code: &str, token| -> Vec<(String, Token)> {
            let pieces = usage(code, token).into_iter();
            pieces.filter_map(|(r, t)| Some((code[r].to_owned(), t?))).collect()
        };
        let own = |all: &[(&str, Token)]| all.iter().map(|(s, t)| ((*s).to_owned(), *t)).collect::<Vec<_>>();
        use Token::{Function, Keyword, Parameter, Tag};
        assert_eq!(
            told("show name [at place]", Keyword),
            own(&[
                ("show", Keyword),
                ("name", Parameter),
                ("at", Keyword),
                ("place", Parameter)
            ])
        );
        assert_eq!(
            told("door \"Door\" open", Keyword),
            own(&[("door", Keyword), ("\"Door\"", Token::String), ("open", Keyword)])
        );
        assert_eq!(
            told("renpy.say(who, value)", Function),
            own(&[("renpy.say", Function), ("who", Parameter), ("value", Parameter)])
        );
        assert_eq!(told("{b}words{/b}", Tag)[0], ("{b}".to_owned(), Tag));
    }

    #[test]
    fn a_file_is_read_from_a_definition() {
        assert_eq!(
            quoted("define r = Character(\"R\", image=\"rin\")", "image"),
            Some("rin")
        );
        assert_eq!(
            quoted("actor rin:\n    card \"Characters/R.png\"", "card"),
            Some("Characters/R.png")
        );
        assert_eq!(quoted("actor rin:", "card"), None);
    }
}
