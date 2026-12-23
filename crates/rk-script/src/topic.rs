// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What a place in a script is about: the word there, and where to look
//! for its explanation. As the colours do, it reads the text by itself.

use crate::complete::is_movement;
use crate::highlight::{highlight, Token};
use crate::lint::is_picture_file;
use crate::reference::{find, in_code, property, Entry, Kind};
use crate::source::{is_word_char, Span};
use crate::statements::Registry;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum About {
    /// A word of the language.
    Language,
    /// A name the scripts give, such as a variable, a character or a
    /// function.
    Name,
    Label,
    /// What `scene` opens: words with single spaces.
    Scene,
    /// A sound file.
    Sound,
    /// A picture's file.
    Picture,
    /// A statement of the project's own.
    Statement,
}

/// The word at a place.
#[derive(Clone, Debug)]
pub struct Topic {
    pub span: Span,
    pub about: About,
    pub name: String,
    /// What the language says of it, or of the statement or function it is
    /// a part of. A name of the scripts goes first.
    pub entry: Option<&'static Entry>,
    /// The part of the entry it is.
    pub part: Option<&'static str>,
}

/// The first words of a line that name its statement.
fn statement<'a>(line: &'a str, registry: &Registry) -> (Vec<&'a str>, usize) {
    let mut words = Vec::new();
    let mut rest = line.trim_start();
    let mut end = line.len() - rest.len();
    if rest.starts_with('$') {
        return (vec!["$"], end + 1);
    }
    while words.len() < 4 {
        let length = rest.find(|c| !is_word_char(c)).unwrap_or(rest.len());
        if length == 0 {
            break;
        }
        words.push(&rest[..length]);
        rest = rest[length..].trim_start_matches(' ');
    }
    let count = match words.first() {
        Some(&("elif" | "else")) => 1,
        _ => registry.statement_words(&words),
    };
    words.truncate(count);
    if let Some(last) = words.last() {
        end = last.as_ptr() as usize - line.as_ptr() as usize + last.len();
    }
    (words, end)
}

/// The first word of each line that the line at `start` is under, the
/// nearest first.
pub(crate) fn above(source: &str, start: usize) -> Vec<&str> {
    let indent = |line: &str| line.len() - line.trim_start_matches(' ').len();
    let line = source[start..].split('\n').next().unwrap_or_default();
    let mut depth = indent(line);
    let mut out = Vec::new();
    for line in source[..start].trim_end_matches('\n').rsplit('\n') {
        if depth == 0 {
            break;
        }
        let text = line.trim();
        if text.is_empty() || text.starts_with('#') || indent(line) >= depth {
            continue;
        }
        depth = indent(line);
        out.push(text);
    }
    out
}

pub(crate) fn first_word(line: &str) -> &str {
    let line = line.trim_start();
    if line.starts_with('$') {
        return "$";
    }
    &line[..line.find(|c| !is_word_char(c)).unwrap_or(line.len())]
}

/// The word at `at` with the names before its dots, as in `renpy.notify`.
fn dotted(source: &str, at: usize) -> Option<Span> {
    let after = source[at..].find(|c| !is_word_char(c)).map_or(source.len(), |n| at + n);
    let head = &source[..at];
    let part = |c: char| is_word_char(c) || c == '.';
    let before = head.char_indices().rev().take_while(|(_, c)| part(*c)).last();
    let start = before.map_or(at, |(i, _)| i);
    let text = &source[start..after];
    let first = text.chars().next()?;
    (start < after && !first.is_ascii_digit()).then(|| Span::new(start, after))
}

/// The function whose brackets `at` is in.
fn call(source: &str, line: usize, at: usize) -> Option<&str> {
    let mut depth = 0;
    // A call may have begun some lines above.
    let from = source[..line].rmatch_indices('\n').nth(20).map_or(0, |(i, _)| i);
    for (i, c) in source[from..at].char_indices().rev() {
        match c {
            ')' | ']' | '}' => depth += 1,
            '(' if depth == 0 => {
                let name = dotted(source, from + i)?;
                return Some(&source[name.start as usize..name.end as usize]);
            }
            '(' | '[' | '{' => depth -= 1,
            _ => {}
        }
    }
    None
}

/// What the character at the byte `at` is about.
pub fn topic(source: &str, at: usize, registry: &Registry) -> Option<Topic> {
    let start = source[..at].rfind('\n').map_or(0, |n| n + 1);
    let end = source[at..].find('\n').map_or(source.len(), |n| at + n);
    let line = &source[start..end];
    let above = above(source, start);
    let under = |words: &[&str]| above.iter().any(|l| words.contains(&first_word(l)));
    let python = registry.is_python();
    let in_screen = !python && under(&["screen"]);
    // Read from the nearest line that is under nothing: what a line is
    // depends on the lines it is under.
    let top = above
        .last()
        .map_or(start, |l| l.as_ptr() as usize - source.as_ptr() as usize);
    // What a Python file says at its start may be long.
    let top = if python { 0 } else { top };
    let spans = highlight(&source[top..end], registry);
    let inside = |s: &Span| top + (s.start as usize) <= at && at < top + s.end as usize;
    let piece = spans.iter().find(|(s, _)| inside(s));
    let token = piece.map(|p| p.1);
    let whole = piece.map(|(s, _)| Span::new(top + s.start as usize, top + s.end as usize));
    let text = |s: Span| &source[s.start as usize..s.end as usize];

    let language = |span: Span, entry: &'static Entry, part: Option<&str>| {
        let part = part.and_then(|p| entry.part_name(p));
        Some(Topic {
            span,
            about: About::Language,
            name: text(span).to_owned(),
            entry: Some(entry),
            part,
        })
    };
    let named = |span: Span, about: About, name: &str| {
        Some(Topic {
            span,
            about,
            name: name.to_owned(),
            entry: in_code(name),
            part: None,
        })
    };

    match (token, whole) {
        (Some(Token::String), Some(span)) if is_picture_file(text(span).trim_matches(['"', '\''])) => {
            return named(span, About::Picture, text(span).trim_matches(['"', '\'']));
        }
        (Some(Token::Comment | Token::Dialogue | Token::String | Token::Number), _) => return None,
        (Some(Token::Tag), Some(span)) => {
            let name = text(span).trim_start_matches(['{', '/']);
            let name = &name[..name.find(['=', '}']).unwrap_or(name.len())];
            return language(span, find(Kind::Tag, name)?, None);
        }
        (Some(Token::Field), Some(span)) => {
            let inner = text(span).trim_start_matches('[');
            let length = inner.find(|c| !is_word_char(c) && c != '.').unwrap_or(inner.len());
            let from = span.start as usize + 1;
            return named(Span::new(from, from + length), About::Name, &inner[..length]);
        }
        (Some(Token::Sound), Some(span)) if text(span).starts_with(['"', '\'']) => {
            return named(span, About::Sound, text(span).trim_matches(['"', '\'']));
        }
        (Some(Token::Label), Some(span)) => return named(span, About::Label, text(span)),
        _ => {}
    }
    let word = dotted(source, at).filter(|_| source[at..].starts_with(is_word_char));
    if word.is_none() && !source[at..].starts_with('$') {
        return None;
    }
    let span = word.unwrap_or(Span::new(at, at + 1));
    let name = text(span);
    // The word alone, without what is before its dot.
    let own = name.rsplit('.').next().unwrap_or(name);

    if token == Some(Token::Parameter) {
        let function = call(source, start, at)?;
        let entry = in_code(function)?;
        if entry.part(own).is_some() {
            return language(span, entry, Some(own));
        }
        return language(
            span,
            property(own.trim_start_matches("what_").trim_start_matches("who_"))?,
            None,
        );
    }
    if in_screen {
        let first = first_word(line);
        let here = at < start + line.len() - line.trim_start().len() + first.len();
        let entry = find(Kind::Screen, first);
        // A property is on a line of its own, or after what it is for.
        let holder = if entry.is_some() {
            Some(first)
        } else {
            above.first().map(|l| first_word(l))
        };
        let holder = holder.and_then(|w| find(Kind::Screen, w).or_else(|| find(Kind::Statement, w)));
        if let (true, Some(entry)) = (here, entry) {
            return language(span, entry, None);
        }
        if call(source, start, at).is_none() && !name.contains('.') {
            if let Some(holder) = holder.filter(|e| e.part(name).is_some()) {
                return language(span, holder, Some(name));
            }
            if let Some(entry) = property(name) {
                return language(span, entry, None);
            }
        }
        return named(span, About::Name, name);
    }
    if python || under(&["python", "init"]) && above.iter().any(|l| l.contains("python")) {
        return named(span, About::Name, name);
    }

    // What moves a picture, in its block or a transform's.
    if !python && above.iter().any(|l| is_movement(l)) && call(source, start, at).is_none() {
        let entry = find(Kind::Statement, "transform")?;
        if entry.part(name).is_some() {
            return language(span, entry, Some(name));
        }
        if crate::screen::is_transform_property(name) {
            return language(span, property(name)?, None);
        }
        if crate::atl::WARPERS.contains(&name) {
            return language(span, entry, Some("linear"));
        }
        return named(span, About::Name, name);
    }

    let (words, words_end) = statement(line, registry);
    let joined = words.join(" ");
    let own = registry.own_named(&joined).is_some();
    if own && at < start + words_end {
        let first = start + line.len() - line.trim_start().len();
        return Some(Topic {
            span: Span::new(first, start + words_end),
            about: About::Statement,
            name: joined,
            entry: None,
            part: None,
        });
    }
    if !words.is_empty() && at < start + words_end {
        let first = start + line.len() - line.trim_start().len();
        return language(
            Span::new(first, start + words_end),
            find(Kind::Statement, &joined)?,
            None,
        );
    }
    match token {
        Some(Token::Image) if matches!(joined.as_str(), "scene" | "image") => {
            let all = spans
                .iter()
                .filter(|(s, t)| *t == Token::Image && top + s.start as usize >= start);
            let all: Vec<Span> = all
                .map(|(s, _)| Span::new(top + s.start as usize, top + s.end as usize))
                .collect();
            let names: Vec<&str> = all.iter().map(|s| text(*s)).collect();
            let whole = Span::new(all.first()?.start as usize, all.last()?.end as usize);
            named(whole, About::Scene, &names.join(" "))
        }
        // What a word means there, only the project knows.
        Some(Token::Keyword) if own => None,
        Some(Token::Keyword | Token::Control) => {
            // A word inside a statement, such as `at`, is a part of it; in
            // a line someone says there is only `with`.
            let of = find(Kind::Statement, &joined).filter(|e| e.part(name).is_some());
            match (of, in_code(name)) {
                (Some(of), _) => language(span, of, Some(name)),
                (None, Some(entry)) => language(span, entry, None),
                _ => language(span, find(Kind::Statement, name)?, None),
            }
        }
        // Plain words of a statement that is not Python, such as `open`.
        None if !matches!(
            joined.as_str(),
            "$" | "define" | "default" | "return" | "if" | "elif" | "while"
        ) && call(source, start, at).is_none() =>
        {
            match find(Kind::Statement, &joined).filter(|e| e.part(name).is_some()) {
                Some(of) => language(span, of, Some(name)),
                None => named(span, About::Name, name),
            }
        }
        _ => named(span, About::Name, name),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const STORY: &str = r##"define r = Character("Rin", color="#f80")
label start:
    scene school yard with dissolve
    show rin happy at spot("Door")
    play music "Sounds/a.ogg" fadein 1.0
    r "It is {b}[points]{/b}." with fade
    $ renpy.notify("Hi")
    $ config.scene_callbacks = []
    timeline play "a" to "b"
    face rin eyes 3
    if points > 3 and not late:
        jump gate
init python:
    def twice(n):
        return n * 2
screen shop():
    frame:
        padding (4, 4)
        textbutton "Leave" action Jump("gate") text_hover_color "#fff"
"##;

    /// What is told at the first letter of `word` after `before`.
    fn told(before: &str, word: &str) -> String {
        let at = STORY.find(before).unwrap();
        let at = at + STORY[at..].find(word).unwrap();
        let Some(t) = topic(STORY, at, &Registry::renkatsu()) else {
            return "nothing".to_owned();
        };
        let entry = t.entry.map(|e| format!("{:?} {}", e.kind, e.names[0]));
        let word = &STORY[t.span.start as usize..t.span.end as usize];
        format!(
            "{word}: {:?} {} {}",
            t.about,
            entry.unwrap_or_default(),
            t.part.unwrap_or_default()
        )
    }

    #[test]
    fn each_word_leads_to_its_explanation() {
        let cases = [
            ("define r", "define", "define: Language Statement define "),
            ("define r", "r ", "r: Name  "),
            ("Character", "Character", "Character: Name Type Character "),
            ("Character", "color", "color: Language Type Character color"),
            ("Character", "Rin", "nothing"),
            ("label start", "start", "start: Label  "),
            ("scene school", "yard", "school yard: Scene  "),
            ("scene school", "with", "with: Language Statement scene with"),
            ("scene school", "dissolve", "dissolve: Name Value dissolve "),
            ("show rin", "rin", "rin: Name  "),
            ("show rin", "at", "at: Language Statement show at"),
            ("show rin", "spot", "spot: Name Function spot "),
            ("play music", "music", "play music: Language Statement play music "),
            ("play music", "\"Sounds", "\"Sounds/a.ogg\": Sound  "),
            ("play music", "fadein", "fadein: Language Statement play music fadein"),
            ("r \"It", "r", "r: Name  "),
            ("r \"It", "It", "nothing"),
            ("r \"It", "{b}", "{b}: Language Tag b "),
            ("r \"It", "{/b}", "{/b}: Language Tag b "),
            ("r \"It", "[points", "points: Name  "),
            ("$ renpy", "$", "$: Language Statement $ "),
            ("$ renpy", "notify", "renpy.notify: Name Function renpy.notify "),
            ("$ renpy", "renpy", "renpy: Name Value renpy "),
            (
                "$ config",
                "scene_callbacks",
                "config.scene_callbacks: Name Value config.scene_callbacks ",
            ),
            (
                "timeline play",
                "play",
                "timeline play: Language Statement timeline play ",
            ),
            ("timeline play", "to", "to: Language Statement timeline play to"),
            ("face rin", "eyes", "eyes: Language Statement face eyes"),
            ("if points", "points", "points: Name  "),
            ("if points", "and", "and: Language Word and "),
            ("jump gate", "gate", "gate: Label  "),
            ("def twice", "def", "def: Name Word def "),
            ("def twice", "twice", "twice: Name  "),
            ("screen shop", "shop", "shop: Name  "),
            ("    frame:", "frame", "frame: Language Screen frame "),
            ("padding", "padding", "padding: Language Screen frame padding"),
            ("textbutton", "action", "action: Language Screen textbutton action"),
            ("textbutton", "Jump", "Jump: Name Action Jump "),
            (
                "text_hover",
                "text_hover_color",
                "text_hover_color: Language Property color ",
            ),
        ];
        for (before, word, expected) in cases {
            assert_eq!(told(before, word), expected, "at {word} in {before}");
        }
    }

    #[test]
    fn a_movement_and_a_picture_are_told() {
        let story = "transform sway:\n    ease_back 0.6 rotate 8\n    parallel:\n        linear 1.0 blur 3\nimage moon = \"images/moon.png\"\nlabel a:\n    show moon at sway:\n        xalign 0.5\n    r \"moon.png\"\n";
        for (word, expected) in [
            (
                "ease_back",
                "ease_back: Statement transform linear, ease, easein, easeout",
            ),
            ("rotate", "rotate: Property rotate "),
            ("parallel", "parallel: Statement transform parallel"),
            ("linear", "linear: Statement transform linear, ease, easein, easeout"),
            ("blur", "blur: Property blur "),
            ("xalign", "xalign: Property align "),
            ("\"images", "\"images/moon.png\": Picture"),
            ("at sway", "at: Statement show at"),
        ] {
            let t = topic(story, story.find(word).unwrap(), &Registry::renkatsu()).unwrap();
            let span = &story[t.span.start as usize..t.span.end as usize];
            let found = match (t.about, t.entry) {
                (About::Language, Some(e)) => format!("{:?} {} {}", e.kind, e.names[0], t.part.unwrap_or_default()),
                (about, _) => format!("{about:?}"),
            };
            assert_eq!(format!("{span}: {found}"), expected);
        }
        // What someone says is only words.
        let said = story.rfind("moon.png").unwrap();
        assert!(topic(story, said, &Registry::renkatsu()).is_none());
    }
}
