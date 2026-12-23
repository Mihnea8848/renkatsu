// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the editor does with the names in a script: going to where one is
//! given and back, showing its uses, renaming it, and the outline of all
//! that the scripts give.

use std::collections::BTreeMap;

use egui::{Align2, Key, Modifiers, Pos2, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_script::{Given, Gives, Names, Registry, Space, Token};

use super::problems::Checked;
use super::{find, text_id, File, Help};
use crate::state::{Look, State};
use crate::widgets::{flat_button, glyph, menu_item, search};
use crate::Command;

/// What was asked about the name at a character.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum What {
    Go,
    Uses,
    Rename,
}

/// A place in a script to select, in characters.
pub type Target = (String, usize, usize);

/// The name under the pointer.
#[derive(Clone, Copy, PartialEq)]
pub struct Link {
    pub from: usize,
    pub to: usize,
    /// There is somewhere to go to.
    pub goes: bool,
    named: bool,
    renames: bool,
}

/// The places left by going to others.
#[derive(Default)]
pub struct Trail {
    back: Vec<(String, usize)>,
    ahead: Vec<(String, usize)>,
}

impl Trail {
    /// Remembers a place that is being left.
    pub fn leave(&mut self, rel: &str, at: usize) {
        self.ahead.clear();
        let place = (rel.to_owned(), at);
        if self.back.last() != Some(&place) {
            self.back.push(place);
        }
        if self.back.len() > 100 {
            self.back.remove(0);
        }
    }

    pub fn can_go(&self, back: bool) -> bool {
        !if back { &self.back } else { &self.ahead }.is_empty()
    }

    /// The place before the one at `at`, or after it.
    pub fn go(&mut self, back: bool, rel: &str, at: usize) -> Option<Target> {
        let (from, to) = if back {
            (&mut self.back, &mut self.ahead)
        } else {
            (&mut self.ahead, &mut self.back)
        };
        let (place, point) = from.pop()?;
        to.push((rel.to_owned(), at));
        Some((place, point, point))
    }
}

pub fn byte(text: &str, at: usize) -> usize {
    text.char_indices().nth(at).map_or(text.len(), |c| c.0)
}

/// What can be done with the word at some characters.
pub fn link(checked: &Checked, registry: &Registry, (rel, text): (&str, &str), (from, to): (usize, usize)) -> Link {
    let names = &checked.names;
    let name = names.at(rel, text, byte(text, from), registry);
    let key = name.as_ref().map(|n| &n.key);
    Link {
        from,
        to,
        goes: key.is_some_and(|k| k.space == Space::Scene || names.given(k).is_some() || checked.made(k).is_some()),
        named: key.is_some(),
        renames: key.is_some_and(|k| {
            let own = k.name.rsplit('.').next().unwrap_or_default();
            names.refuses(k, own, registry).is_none()
        }),
    }
}

/// The keys that ask about the name at the cursor.
pub fn keys(ui: &Ui, rel: &str) -> Option<What> {
    if !ui.memory(|m| m.has_focus(text_id(rel))) {
        return None;
    }
    let pressed = |modifiers, key| ui.input_mut(|i| i.consume_key(modifiers, key));
    if pressed(Modifiers::SHIFT, Key::F12) {
        Some(What::Uses)
    } else if pressed(Modifiers::NONE, Key::F12) {
        Some(What::Go)
    } else {
        pressed(Modifiers::NONE, Key::F2).then_some(What::Rename)
    }
}

/// The menu of the word under the right button.
pub fn menu(ui: &mut Ui, k: &Look, link: Option<Link>) -> Option<What> {
    let mut asked = None;
    let on = |f: fn(&Link) -> bool| link.as_ref().is_some_and(f);
    for (glyph, text, keys, enabled, what) in [
        (
            icon::ARROW_SQUARE_OUT,
            "Go to definition",
            "F12",
            on(|l| l.goes),
            What::Go,
        ),
        (icon::LIST, "All uses", "Shift+F12", on(|l| l.named), What::Uses),
        (icon::PENCIL_SIMPLE, "Rename", "F2", on(|l| l.renames), What::Rename),
    ] {
        if menu_item(ui, k, glyph, text, keys, enabled) {
            asked = Some(what);
        }
    }
    asked
}

/// Does what was asked about the name at a character. Returns where to go.
pub fn act(
    ui: &Ui,
    st: &mut State,
    rel: &str,
    file: &mut File,
    texts: &BTreeMap<String, String>,
    (at, what): (usize, What),
) -> Option<Target> {
    let all = texts.iter().map(|(rel, t)| (rel.as_str(), t.as_str()));
    let names = Names::read(all, &st.story.registry);
    let place = byte(&file.text, at);
    let name = names.in_file(rel, place).cloned();
    let Some(name) = name else {
        if what == What::Go {
            file.help = Some(Help::new(at, at + 1, true));
        }
        return None;
    };
    let key = &name.key;
    if what == What::Rename {
        let own = key.name.rsplit('.').next().unwrap_or_default();
        if let Some(why) = names.refuses(key, own, &st.story.registry) {
            st.say(why);
            return None;
        }
    }
    if what == What::Go {
        if key.space == Space::Scene {
            if let Some(scene) = crate::story::scene_names(&st.project).remove(&key.name) {
                st.ask(Command::OpenScene(scene), ui.ctx());
                return None;
            }
        }
        match names.given(key) {
            // Where it is given already, its uses are what is left to see.
            Some((other, span)) if other == rel && span == name.span => {}
            Some((other, span)) => {
                let text = texts.get(other)?;
                let before = |b: u32| text[..b as usize].chars().count();
                st.story.trail.leave(rel, at);
                return Some((other.to_owned(), before(span.start), before(span.end)));
            }
            None => {
                let made = st.story.checked.made(key).filter(|g| texts.contains_key(&g.file));
                if let Some((other, line)) = made.map(|g| (g.file.clone(), g.line)) {
                    let text = &texts[&other];
                    let at_line = super::start_of(text, line as usize - 1);
                    st.story.trail.leave(rel, at);
                    return Some((other, at_line, at_line));
                }
                // A word of the language: what it does is in its box.
                file.help = Some(Help::new(at, at + 1, true));
                return None;
            }
        }
    }
    file.help = None;
    let story = &mut st.story;
    story
        .find
        .name(key.clone(), what == What::Rename, &names, texts, &story.registry);
    None
}

/// The parts of an outline, in the order shown.
const KINDS: &[(&str, &[Gives])] = &[
    ("Labels", &[Gives::Label]),
    ("Statements", &[Gives::Statement]),
    ("Characters", &[Gives::Character, Gives::Actor]),
    ("Variables", &[Gives::Variable, Gives::Constant]),
    ("Functions", &[Gives::Function, Gives::Class]),
    ("Screens", &[Gives::Screen, Gives::Style]),
    ("Pictures", &[Gives::Image, Gives::Transform]),
];

/// The outline being looked through.
#[derive(Default)]
pub struct Outline {
    pub query: String,
    /// The row that Enter goes to.
    row: usize,
    /// It was just opened.
    pub fresh: bool,
}

/// What an outline shows: the names of the script `rel` by kind, then those
/// of the others by script.
fn rows<'a>(given: &'a [Given], rel: &'a str, query: &str) -> Vec<(&'a str, Vec<&'a Given>)> {
    let query = query.trim().to_lowercase();
    let fits = |g: &&Given| query.is_empty() || g.name.to_lowercase().contains(&query);
    let mut out: Vec<(&str, Vec<&Given>)> = Vec::new();
    for (title, kinds) in KINDS {
        let own = given.iter().filter(|g| g.file == rel && kinds.contains(&g.gives));
        out.push((title, own.filter(fits).collect()));
    }
    for g in given.iter().filter(|g| g.file != rel).filter(fits) {
        match out[KINDS.len()..].iter_mut().find(|o| o.0 == g.file) {
            Some((_, list)) => list.push(g),
            None => out.push((&g.file, vec![g])),
        }
    }
    out.retain(|o| !o.1.is_empty());
    for (_, list) in &mut out {
        list.sort_by_key(|g| g.line);
    }
    out
}

/// The outline of the scripts, in a menu. Returns the script and the line
/// chosen, counted from 1.
pub fn outline(ui: &mut Ui, k: &Look, st: &mut State, rel: &str, label: &str) -> Option<(String, u32)> {
    const WIDTH: f32 = 320.0;
    let t = &k.t;
    let colors = st.settings.script_colors;
    let story = &mut st.story;
    let resp = search(ui, k, &mut story.outline.query, "Find a name", WIDTH);
    if std::mem::take(&mut story.outline.fresh) {
        story.outline.query.clear();
        resp.request_focus();
    }
    let groups = rows(&story.checked.given, rel, &story.outline.query);
    let all: Vec<&Given> = groups.iter().flat_map(|g| g.1.iter().copied()).collect();
    let row = &mut story.outline.row;
    let mut moved = false;
    if resp.changed() {
        *row = 0;
        moved = true;
    }
    let (up, down, enter) = ui.input(|i| {
        let pressed = |key| i.key_pressed(key);
        (pressed(Key::ArrowUp), pressed(Key::ArrowDown), pressed(Key::Enter))
    });
    if up || down {
        *row = if down { *row + 1 } else { row.saturating_sub(1) };
        moved = true;
    }
    *row = (*row).min(all.len().saturating_sub(1));
    let mut chosen = all.get(*row).filter(|_| enter).copied();
    let high = k.d.row - 2.0;
    ui.add_space(4.0);
    ui.spacing_mut().item_spacing.y = 0.0;
    let mut n = 0;
    egui::ScrollArea::vertical().max_height(440.0).show(ui, |ui| {
        if all.is_empty() {
            ui.label(egui::RichText::new("Nothing found").font(k.font()).color(t.text_dim));
        }
        for (title, list) in &groups {
            let (rect, _) = ui.allocate_exact_size(Vec2::new(WIDTH, high), Sense::hover());
            let title = title.strip_prefix("Story/").unwrap_or(title);
            let at = Pos2::new(rect.left() + 6.0, rect.center().y + 1.0);
            ui.painter().text(at, Align2::LEFT_CENTER, title, k.small(), t.text_dim);
            for g in list {
                let (rect, resp) = ui.allocate_exact_size(Vec2::new(WIDTH, high), Sense::click());
                let p = ui.painter();
                if n == *row {
                    p.rect_filled(rect, k.radius(), t.control);
                    if moved {
                        ui.scroll_to_rect(rect, None);
                    }
                } else if resp.hovered() {
                    p.rect_filled(rect, k.radius(), t.row_hover);
                }
                let (picture, _, token) = super::card::kind(g.gives);
                let y = rect.center().y;
                // A label inside another goes under it.
                let inside = if g.name.starts_with('.') { 16.0 } else { 0.0 };
                let x = rect.left() + 8.0 + inside;
                glyph(p, k, Pos2::new(x + 8.0, y), picture, 14.0, colors.color(token));
                let here = g.file == rel && g.gives == Gives::Label && g.name == label;
                let color = if here { t.select_bright } else { t.text };
                p.text(Pos2::new(x + 24.0, y), Align2::LEFT_CENTER, &g.name, k.mono(), color);
                let at = Pos2::new(rect.right() - 8.0, y);
                p.text(at, Align2::RIGHT_CENTER, g.line, k.small(), t.text_dim);
                if resp.clicked() {
                    chosen = Some(g);
                }
                n += 1;
            }
        }
    });
    let chosen = chosen.map(|g| (g.file.clone(), g.line));
    if chosen.is_some() {
        ui.close();
    }
    chosen
}

/// The arrows to the places before and after, once there are any.
pub fn arrows(ui: &mut Ui, k: &Look, trail: &Trail) -> Option<bool> {
    if !trail.can_go(true) && !trail.can_go(false) {
        return None;
    }
    let mut asked = None;
    for (glyph, back, hint) in [
        (icon::ARROW_LEFT, true, "Back (Alt+Left)"),
        (icon::ARROW_RIGHT, false, "Forward (Alt+Right)"),
    ] {
        let button = ui.add_enabled_ui(trail.can_go(back), |ui| {
            let button = flat_button(ui, k, Some(glyph), "", false, false);
            button.on_hover_text(hint)
        });
        if button.inner.clicked() {
            asked = Some(back);
        }
    }
    asked
}

/// Alt with an arrow, or the buttons on the side of the mouse.
pub fn arrow_keys(ui: &Ui, rel: &str, over: bool) -> Option<bool> {
    let focus = ui.memory(|m| m.has_focus(text_id(rel)));
    ui.input_mut(|i| {
        let side = |button| over && i.pointer.button_pressed(button);
        if side(egui::PointerButton::Extra1) {
            return Some(true);
        }
        if side(egui::PointerButton::Extra2) {
            return Some(false);
        }
        if focus && i.consume_key(Modifiers::ALT, Key::ArrowLeft) {
            return Some(true);
        }
        (focus && i.consume_key(Modifiers::ALT, Key::ArrowRight)).then_some(false)
    })
}

/// The kind of a name and the picture for it, for the row that renames it.
pub fn picture(names: &[Given], key: &rk_script::Key) -> (&'static str, Option<Token>) {
    match names.iter().find(|g| g.key == *key) {
        Some(g) => {
            let (glyph, _, token) = super::card::kind(g.gives);
            (glyph, Some(token))
        }
        None => (icon::BRACKETS_CURLY, None),
    }
}

/// The character the cursor is at.
pub fn cursor(ui: &Ui, rel: &str) -> usize {
    find::selection(ui, text_id(rel)).map_or(0, |s| s.0)
}

/// How many places there are, in words.
pub fn count(places: usize, scripts: usize) -> String {
    let places = match places {
        1 => "1 place".to_owned(),
        n => format!("{n} places"),
    };
    match scripts {
        0 | 1 => places,
        n => format!("{places} in {n} scripts"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_outline_has_this_script_first() {
        let a = "label start:\n    pass\nlabel .inside:\n    pass\ndefault points = 0\n";
        let b = "label gate:\n    pass\ndefine r = Character(\"Rin\")\n";
        let texts = [("Story/a.rks", a), ("Story/b.rks", b)];
        let registry = Registry::renkatsu();
        let given = rk_script::index(texts, &Names::read(texts, &registry), &registry);
        let told = |query: &str| -> Vec<String> {
            let rows = rows(&given, "Story/a.rks", query);
            rows.iter()
                .map(|(title, list)| {
                    let names: Vec<&str> = list.iter().map(|g| g.name.as_str()).collect();
                    format!("{title}: {}", names.join(" "))
                })
                .collect()
        };
        assert_eq!(
            told(""),
            ["Labels: start .inside", "Variables: points", "Story/b.rks: gate r"]
        );
        assert_eq!(told("GAT"), ["Story/b.rks: gate"]);
        assert!(told("nobody").is_empty());
    }

    #[test]
    fn a_trail_goes_back_and_ahead() {
        let mut trail = Trail::default();
        trail.leave("a", 5);
        trail.leave("b", 7);
        assert_eq!(trail.go(true, "c", 1), Some(("b".to_owned(), 7, 7)));
        assert_eq!(trail.go(true, "b", 7), Some(("a".to_owned(), 5, 5)));
        assert_eq!(trail.go(true, "a", 5), None);
        assert_eq!(trail.go(false, "a", 5), Some(("b".to_owned(), 7, 7)));
        // Going somewhere else forgets what was ahead.
        trail.leave("b", 7);
        assert!(!trail.can_go(false));
        assert!(trail.can_go(true));
    }
}
