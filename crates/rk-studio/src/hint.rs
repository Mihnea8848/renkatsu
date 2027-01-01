// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The box that explains a button or a value while the pointer rests on
//! it: a symbol and the name, what it does, and facts such as its default.

use std::path::PathBuf;

use egui::{Align2, Color32, CursorIcon, Id, Margin, Pos2, Rect, Response, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;

use crate::state::{Command, Look, State};
use crate::widgets::{glyph, hair_h, short_path, text_width};

const WIDTH: f32 = 296.0;
const MARGIN: i8 = 12;
/// The heights of the title and of a fact, and where a fact's value starts.
const TITLE: f32 = 22.0;
const FACT: f32 = 20.0;
const VALUE: f32 = 72.0;

/// The room for the symbol after a link.
const OPENS: f32 = 18.0;

/// What a click on a fact opens.
#[derive(Clone, Debug, PartialEq)]
pub enum Link {
    /// A script of the project, at a line.
    Script(String, u32),
    /// A file of the project, in Content.
    File(PathBuf),
    /// A folder, in the system's file manager.
    Folder(PathBuf),
}

struct Fact {
    name: &'static str,
    value: String,
    link: Option<Link>,
}

pub struct Hint {
    sign: &'static str,
    tint: Option<Color32>,
    title: String,
    text: &'static str,
    facts: Vec<Fact>,
}

impl Hint {
    pub fn new(sign: &'static str, title: impl Into<String>, text: &'static str) -> Hint {
        Hint {
            sign,
            tint: None,
            title: title.into(),
            text,
            facts: Vec::new(),
        }
    }

    pub fn tint(mut self, tint: Color32) -> Hint {
        self.tint = Some(tint);
        self
    }

    pub fn fact(self, name: &'static str, value: impl Into<String>) -> Hint {
        self.with(name, value.into(), None)
    }

    pub fn link(self, name: &'static str, value: impl Into<String>, link: Link) -> Hint {
        self.with(name, value.into(), Some(link))
    }

    fn with(mut self, name: &'static str, value: String, link: Option<Link>) -> Hint {
        self.facts.push(Fact { name, value, link });
        self
    }

    fn draw(&self, ui: &mut Ui, k: &Look) {
        let t = &k.t;
        let width = WIDTH - 2.0 * f32::from(MARGIN);
        let p = ui.painter().clone();
        let text = p.layout(self.text.to_owned(), k.font(), t.text, width);
        let facts: Vec<_> = self
            .facts
            .iter()
            .map(|fact| {
                let room = width - VALUE;
                let value = match fact.link {
                    None => p.layout(fact.value.clone(), k.font(), t.text_bright, room),
                    Some(_) => {
                        let short = short_path(&fact.value, room - OPENS, |s| text_width(ui, s, k.font()));
                        p.layout_no_wrap(short, k.font(), t.select_bright)
                    }
                };
                (fact, value)
            })
            .collect();
        let tall = |value: &egui::Galley| FACT.max(value.size().y + 3.0);
        let gap = if facts.is_empty() { 0.0 } else { 8.0 };
        let height = TITLE + text.size().y + gap + facts.iter().map(|(_, v)| tall(v)).sum::<f32>();
        let (rect, _) = ui.allocate_exact_size(Vec2::new(width, height), Sense::hover());

        let middle = rect.top() + 7.0;
        let tint = self.tint.unwrap_or(t.text);
        glyph(&p, k, Pos2::new(rect.left() + 7.0, middle), self.sign, 15.0, tint);
        p.text(
            Pos2::new(rect.left() + 21.0, middle),
            Align2::LEFT_CENTER,
            &self.title,
            k.bold(k.d.text),
            t.text_bright,
        );
        let mut y = rect.top() + TITLE;
        let below = y + text.size().y + gap;
        p.galley(Pos2::new(rect.left(), y), text, t.text);
        y = below;
        for (i, (fact, value)) in facts.into_iter().enumerate() {
            let next = y + tall(&value);
            p.text(
                Pos2::new(rect.left(), y),
                Align2::LEFT_TOP,
                fact.name,
                k.font(),
                t.text_dim,
            );
            let at = Pos2::new(rect.left() + VALUE, y);
            if let Some(link) = &fact.link {
                let words = Rect::from_min_size(at, value.size());
                follow_on_click(ui, k, words, ui.id().with(("link", i)), link);
            }
            p.galley(at, value, t.text_bright);
            y = next;
        }
    }
}

/// The symbol after a link whose words stand in `words`, its underline
/// while the pointer is on it, and its click.
fn follow_on_click(ui: &Ui, k: &Look, words: Rect, id: Id, link: &Link) {
    let color = k.t.select_bright;
    let all = words.with_max_x(words.right() + OPENS);
    let resp = ui
        .interact(all, id, Sense::click())
        .on_hover_cursor(CursorIcon::PointingHand);
    let sign = Pos2::new(words.right() + 10.0, words.center().y);
    glyph(ui.painter(), k, sign, icon::ARROW_SQUARE_OUT, 13.0, color);
    let lit = ui.ctx().animate_bool_with_time(id.with("lit"), resp.hovered(), 0.12);
    if lit > 0.0 {
        let line = color.gamma_multiply(lit);
        hair_h(ui.painter(), words.left(), words.right(), words.bottom() - 1.0, line);
    }
    if resp.clicked() {
        ui.data_mut(|d| d.insert_temp(Id::new(CLICKED), Some(link.clone())));
    }
}

const CLICKED: &str = "hint link clicked";

fn clicked(ctx: &egui::Context) -> Option<Link> {
    ctx.data_mut(|d| d.remove_temp::<Option<Link>>(Id::new(CLICKED)))
        .flatten()
}

/// Opens what a clicked link leads to.
pub fn follow(ctx: &egui::Context, st: &mut State) {
    let Some(link) = clicked(ctx) else { return };
    match link {
        Link::Script(file, line) => {
            st.project_settings_open = false;
            st.run(Command::ShowProblem(file, line));
        }
        Link::File(file) => st.show_file(file),
        Link::Folder(folder) => crate::preferences::show_folder(st, &folder),
    }
}

const HIDDEN: &str = "hints hidden";

/// Whether the boxes show at all.
pub fn show(ctx: &egui::Context, show: bool) {
    ctx.data_mut(|d| d.insert_temp(Id::new(HIDDEN), !show));
}

fn hidden(ctx: &egui::Context) -> bool {
    ctx.data(|d| d.get_temp(Id::new(HIDDEN))).unwrap_or(false)
}

/// Shows the box of `hint` while the pointer rests on `resp`.
pub fn on(resp: &Response, k: &Look, hint: impl FnOnce() -> Hint) {
    if hidden(&resp.ctx) {
        return;
    }
    let mut tooltip = egui::Tooltip::for_enabled(resp);
    let frame = egui::Frame::popup(&resp.ctx.global_style()).inner_margin(Margin::same(MARGIN));
    tooltip.popup = tooltip.popup.frame(frame).width(WIDTH);
    tooltip.show(|ui| hint().draw(ui, k));
}

/// What explains the rows of a page, by their names.
pub type Rows = fn(&str) -> Option<Hint>;

const ROWS: &str = "hints of rows";

/// Has the rows drawn from here on explained by `rows`. Returns what
/// explained them before, to be put back.
pub fn rows(ui: &Ui, rows: Option<Rows>) -> Option<Rows> {
    ui.data_mut(|d| std::mem::replace(d.get_temp_mut_or_default(Id::new(ROWS)), rows))
}

/// Explains the row `name`, whose name stands in `rect`; one that is `cut`
/// short there is shown whole if nothing explains it.
pub fn row(ui: &Ui, k: &Look, rect: Rect, name: &str, cut: bool) {
    let rows: Option<Rows> = ui.data(|d| d.get_temp(Id::new(ROWS))).flatten();
    let rows = rows.filter(|_| !hidden(ui.ctx()));
    if rows.is_none() && !cut {
        return;
    }
    let resp = ui.interact(rect, ui.id().with(("name", name)), Sense::hover());
    // The pointer leaves the name for a link in the box.
    if !resp.hovered() && !resp.is_tooltip_open() {
        return;
    }
    match rows.and_then(|rows| rows(name)) {
        Some(hint) => on(&resp, k, || hint),
        None if cut => {
            resp.on_hover_text(name);
        }
        None => {}
    }
}

pub fn on_off(on: bool) -> &'static str {
    match on {
        true => "On",
        false => "Off",
    }
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use std::cell::RefCell;

    thread_local! {
        static ASKED: RefCell<Vec<String>> = const { RefCell::new(Vec::new()) };
    }

    fn note(name: &str) -> Option<Hint> {
        ASKED.with_borrow_mut(|asked| asked.push(name.to_owned()));
        None
    }

    pub fn frame(
        ctx: &egui::Context,
        events: Vec<egui::Event>,
        time: f64,
        mut draw: impl FnMut(&mut Ui, &Look),
    ) -> Vec<(String, Pos2)> {
        let k = Look {
            t: crate::theme::THEME,
            d: crate::design::Design::D.spec(),
        };
        let input = egui::RawInput {
            screen_rect: Some(Rect::from_min_size(Pos2::ZERO, Vec2::new(800.0, 600.0))),
            time: Some(time),
            events,
            ..Default::default()
        };
        let mut out = ctx.run_ui(input, |ui| draw(ui, &k));
        out.textures_delta.clear();
        let texts = out.shapes.into_iter().filter_map(|s| match s.shape {
            egui::Shape::Text(text) => Some((text.galley.text().to_owned(), text.pos)),
            _ => None,
        });
        texts.collect()
    }

    /// The rows of a page that ask for a hint when the pointer goes down
    /// over their names.
    pub fn asked(mut draw: impl FnMut(&mut Ui, &Look)) -> Vec<String> {
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        ASKED.with_borrow_mut(Vec::clear);
        for step in 0..120 {
            let at = Pos2::new(30.0, step as f32 * 5.0);
            frame(
                &ctx,
                vec![egui::Event::PointerMoved(at)],
                f64::from(step) / 60.0,
                |ui, k| {
                    rows(ui, Some(note));
                    draw(ui, k);
                },
            );
        }
        let mut asked = ASKED.with_borrow(Vec::clone);
        asked.dedup();
        asked
    }

    #[test]
    fn a_row_is_explained_once_the_pointer_rests_on_its_name() {
        fn about(name: &str) -> Option<Hint> {
            (name == "Speed").then(|| Hint::new("", name, "How fast it goes.").fact("Default", "40"))
        }
        let shown_with = |help: bool, name: &str, cut: bool| {
            let ctx = egui::Context::default();
            show(&ctx, help);
            ctx.set_fonts(crate::fonts());
            let rect = Rect::from_min_size(Pos2::new(10.0, 10.0), Vec2::new(80.0, 20.0));
            let mut early = Vec::new();
            let mut texts = Vec::new();
            for step in 0..90 {
                let moved = (step == 0).then(|| egui::Event::PointerMoved(rect.center()));
                texts = frame(&ctx, moved.into_iter().collect(), f64::from(step) / 60.0, |ui, k| {
                    rows(ui, Some(about));
                    row(ui, k, rect, name, cut);
                });
                if step == 10 {
                    early = texts.clone();
                }
            }
            assert!(early.is_empty(), "not while the pointer passes");
            texts.into_iter().map(|(text, _)| text).collect::<Vec<_>>()
        };
        let shown = |name: &str, cut: bool| shown_with(true, name, cut);
        assert_eq!(
            shown("Speed", true),
            ["", "Speed", "How fast it goes.", "Default", "40"]
        );
        assert_eq!(shown("A long name", true), ["A long name"]);
        assert!(shown("Size", false).is_empty());
        let texts = shown_with(false, "Speed", true);
        assert_eq!(texts, ["Speed"], "a name cut short is still shown whole");
    }

    #[test]
    fn a_script_in_a_box_opens_with_a_click() {
        fn about(name: &str) -> Option<Hint> {
            let script = Link::Script("Story/script.rks".to_owned(), 3);
            Some(Hint::new("", name, "When it is.").link("Clock", "script.rks", script))
        }
        let ctx = egui::Context::default();
        ctx.set_fonts(crate::fonts());
        let rect = Rect::from_min_size(Pos2::new(10.0, 10.0), Vec2::new(80.0, 20.0));
        let mut time = 0.0;
        let mut step = |events| {
            time += 1.0 / 60.0;
            frame(&ctx, events, time, |ui, k| {
                rows(ui, Some(about));
                row(ui, k, rect, "Time", false);
            })
        };
        step(vec![egui::Event::PointerMoved(rect.center())]);
        let texts = (0..90).map(|_| step(Vec::new())).last().unwrap();
        let (_, at) = texts.iter().find(|(text, _)| text == "script.rks").unwrap();
        // Slowly down to it, over the gap between the name and the box.
        let to = *at + Vec2::splat(6.0);
        for i in 1..=30 {
            step(vec![egui::Event::PointerMoved(rect.center().lerp(to, i as f32 / 30.0))]);
        }
        for pressed in [true, false] {
            step(vec![egui::Event::PointerButton {
                pos: to,
                button: egui::PointerButton::Primary,
                pressed,
                modifiers: egui::Modifiers::NONE,
            }]);
        }
        assert_eq!(clicked(&ctx), Some(Link::Script("Story/script.rks".to_owned(), 3)));
        assert_eq!(clicked(&ctx), None);
    }
}
