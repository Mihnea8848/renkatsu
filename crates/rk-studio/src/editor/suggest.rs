// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What can be written at the cursor, in a list that Enter or Tab writes
//! from, with what the chosen one does beside it. While a call is being
//! written, its values are over the line.

use egui::text::{CCursor, CCursorRange, LayoutJob, TextFormat};
use egui::{Align2, Key, Modifiers, Pos2, Rect, Sense, Stroke, Ui, Vec2};
use rk_script::{complete, signature, Item, Offers, Registry, Signature, World};

use super::card::{self, Card, Paint};
use super::problems::Checked;
use super::{change, naming, text_id, File};
use crate::state::State;
use crate::widgets::{self, glyph};

/// How many rows are in sight.
const ROWS: usize = 10;
/// How long the list is there before what is chosen is explained, in
/// seconds.
const REST: f64 = 0.25;

/// What helps at the cursor.
#[derive(Default)]
pub struct Tips {
    list: Option<List>,
    hint: Option<Hint>,
    /// The character the cursor is at.
    at: usize,
    /// What was written from the list asks for more after it.
    again: bool,
    asked: bool,
}

struct List {
    offers: Offers,
    /// The character that what it replaces starts at, and the byte where
    /// that ends.
    start: usize,
    end: usize,
    /// The row that Enter writes. None while the line may be whole.
    chosen: Option<usize>,
    /// Brings the chosen row in sight.
    follow: bool,
    offset: f32,
    width: Option<f32>,
    since: f64,
    /// What the chosen one is, and the name it was looked up for.
    card: Option<Card>,
    told: Option<String>,
    /// Where the list and the explanation are.
    rects: [Option<Rect>; 2],
}

struct Hint {
    signature: Signature,
    /// The character its brackets open at.
    start: usize,
    rect: Option<Rect>,
}

impl Tips {
    /// There is a list, so that nothing else is explained.
    pub fn listed(&self) -> bool {
        self.list.is_some()
    }

    #[cfg(test)]
    pub fn names(&self) -> Vec<&str> {
        let items = self.list.iter().flat_map(|l| &l.offers.items);
        items.map(|i| i.name.as_str()).collect()
    }

    #[cfg(test)]
    pub fn hint(&self) -> Option<&str> {
        let s = &self.hint.as_ref()?.signature;
        Some(&s.code[s.lit.clone()])
    }

    #[cfg(test)]
    pub fn explains(&self) -> bool {
        self.list.as_ref().is_some_and(|l| l.card.is_some())
    }
}

/// The keys of the list, which go before those of the text. Returns
/// whether something was written.
pub fn keys(ui: &Ui, id: egui::Id, rel: &str, file: &mut File) -> bool {
    let tips = &mut file.tips;
    let helps = tips.list.is_some() || tips.hint.is_some();
    if helps && ui.input_mut(|i| i.consume_key(Modifiers::NONE, Key::Escape)) {
        if tips.list.take().is_none() {
            tips.hint = None;
        }
        ui.memory_mut(|m| m.request_focus(id));
        return false;
    }
    if !ui.is_enabled() || !ui.memory(|m| m.has_focus(id)) {
        return false;
    }
    if ui.input_mut(|i| i.consume_key(Modifiers::COMMAND, Key::Space)) {
        tips.asked = true;
    }
    let Some(list) = &mut tips.list else { return false };
    let last = list.offers.items.len() - 1;
    let mut write = None;
    ui.input_mut(|i| {
        // The list is not yet about what was typed in this same frame.
        if i.modifiers.any() || i.events.iter().any(|e| matches!(e, egui::Event::Text(_))) {
            return;
        }
        let mut go = |key, to: &dyn Fn(Option<usize>) -> usize| {
            while i.consume_key(Modifiers::NONE, key) {
                list.chosen = Some(to(list.chosen).min(last));
                list.follow = true;
            }
        };
        go(Key::ArrowDown, &|at| {
            at.map_or(0, |n| if n == last { 0 } else { n + 1 })
        });
        go(Key::ArrowUp, &|at| at.unwrap_or(0).checked_sub(1).unwrap_or(last));
        go(Key::PageDown, &|at| at.unwrap_or(0) + ROWS - 1);
        go(Key::PageUp, &|at| at.unwrap_or(0).saturating_sub(ROWS - 1));
        if list.chosen.is_some() && i.consume_key(Modifiers::NONE, Key::Enter)
            || i.consume_key(Modifiers::NONE, Key::Tab)
        {
            write = Some(list.chosen.unwrap_or(0));
        }
    });
    write.is_some_and(|n| accept(ui, rel, file, n))
}

/// Writes one of the list.
pub fn accept(ui: &Ui, rel: &str, file: &mut File, n: usize) -> bool {
    let Some(list) = file.tips.list.take() else {
        return false;
    };
    let Some(item) = list.offers.items.get(n) else {
        return false;
    };
    let (from, to) = (list.offers.from, list.end + item.over);
    if file.text.get(from..to).is_none() {
        return false;
    }
    let mut text = file.text.clone();
    text.replace_range(from..to, &item.insert);
    let at = list.start + item.insert.chars().count() - item.back;
    change(ui.ctx(), rel, file, text, Some((at, at)));
    file.tips.again = item.back > 0 || item.insert.ends_with([' ', '=']);
    ui.memory_mut(|m| m.request_focus(text_id(rel)));
    true
}

/// What was typed in this frame.
pub struct Typed {
    text: String,
    erased: bool,
}

impl Typed {
    pub fn read(ui: &Ui) -> Typed {
        ui.input(|i| {
            let mut text = String::new();
            for e in &i.events {
                if let egui::Event::Text(t) = e {
                    text += t;
                }
            }
            Typed {
                text,
                erased: i.key_pressed(Key::Backspace),
            }
        })
    }
}

/// Goes along with the text and its cursor.
pub fn follow(
    ui: &Ui,
    (id, rel): (egui::Id, &str),
    file: &mut File,
    (registry, checked): (&Registry, &Checked),
    cursor: Option<CCursorRange>,
    changed: bool,
    typed: &Typed,
) {
    let tips = &mut file.tips;
    let one = file.others.is_empty();
    let cursor = cursor
        .filter(|c| one && c.primary == c.secondary)
        .map(|c| c.primary.index.0);
    let pointer = ui.input(|i| i.pointer.hover_pos());
    let rects = tips.list.iter().flat_map(|l| l.rects.iter().flatten());
    let over = pointer.is_some_and(|p| rects.into_iter().any(|r| r.contains(p)));
    let Some(at) = cursor.filter(|_| over || ui.memory(|m| m.has_focus(id))) else {
        *tips = Tips::default();
        return;
    };
    let (again, asked) = (std::mem::take(&mut tips.again), std::mem::take(&mut tips.asked));
    let moved = std::mem::replace(&mut tips.at, at) != at || changed;
    let typed_now = again || changed && !typed.text.is_empty();
    if !(moved || typed_now || asked) {
        return;
    }
    let text = file.text.as_str();
    let byte = naming::byte(text, at);
    let world = World {
        given: &checked.given,
        names: &checked.names,
        project: &checked.holds,
        registry,
        file: rel,
    };
    let count = |from: usize| at - text[from..byte].chars().count();
    let was = tips.list.take();
    if asked || typed_now || typed.erased && changed && was.is_some() {
        let offers = complete(text, byte, &world, asked);
        tips.list = offers.map(|offers| {
            let start = count(offers.from);
            let sure = asked || offers.needed || start < at;
            let was = was.filter(|w| w.start == start);
            let now = ui.input(|i| i.time);
            List {
                chosen: sure.then_some(0),
                start,
                end: byte,
                follow: true,
                offset: 0.0,
                width: None,
                since: was.as_ref().map_or(now, |w| w.since),
                rects: was.as_ref().map_or([None; 2], |w| w.rects),
                card: was.and_then(|w| w.card),
                told: None,
                offers,
            }
        });
    }
    if tips.hint.is_some() || asked || again || typed.text.contains(['(', ',']) {
        let was = tips.hint.take();
        tips.hint = signature(text, byte, &world).map(|signature| Hint {
            start: count(signature.at),
            rect: was.and_then(|w| w.rect),
            signature,
        });
    }
    ui.ctx().request_repaint();
}

/// Looks up what the chosen one does.
pub fn tell(ui: &Ui, st: &mut State, file: &mut File) {
    let Some(list) = &mut file.tips.list else { return };
    let Some(item) = list.chosen.and_then(|n| list.offers.items.get(n)) else {
        list.card = None;
        return;
    };
    if list.told.as_ref() != Some(&item.name) {
        list.told = Some(item.name.clone());
        list.card = card::offered(st, item);
    }
    if let Some(card) = &mut list.card {
        card.load(ui, st);
    }
}

/// Where the text at the cursor is drawn.
pub struct Anchors {
    list: Option<Rect>,
    hint: Option<(f32, Rect)>,
}

impl Anchors {
    pub fn of(file: &File, galley: &egui::Galley, origin: Pos2) -> Anchors {
        let place = |n: usize| galley.pos_from_cursor(CCursor::new(n)).translate(origin.to_vec2());
        let tips = &file.tips;
        let hint = tips.hint.as_ref().map(|h| {
            let (open, row) = (place(h.start), place(tips.at));
            // Of a call over some lines, the line being written.
            let x = if open.top() == row.top() {
                open.left()
            } else {
                row.left()
            };
            (x, row)
        });
        Anchors {
            list: tips.list.as_ref().map(|l| place(l.start)),
            hint,
        }
    }
}

/// Draws the list and the call's values. Returns the row that was clicked.
pub fn show(ui: &Ui, paint: &Paint<'_>, checked: &Checked, file: &mut File, at: &Anchors, body: Rect) -> Option<usize> {
    let screen = ui.ctx().content_rect();
    let id = ui.id().with("suggest");
    let in_sight = |r: &Rect| body.contains(r.center());
    let mut taken = None;
    if let (Some(hint), Some((x, row))) = (&mut file.tips.hint, at.hint.filter(|h| in_sight(&h.1))) {
        let above = row.top() - screen.top() > 70.0;
        let rect = values(ui, paint, id, &hint.signature, x, row, above);
        hint.rect = Some(rect);
        taken = Some((rect, above));
    }
    let list = file.tips.list.as_mut()?;
    let word = at.list.filter(in_sight)?;
    let tall = ROWS.min(list.offers.items.len()) as f32 * ROW + 10.0;
    let below = screen.bottom() - word.bottom() > tall.max(240.0) || word.top() - screen.top() < tall;
    // Clear of the call's values.
    let y = match (below, taken) {
        (true, Some((r, false))) => r.bottom() + 2.0,
        (true, _) => word.bottom() + 2.0,
        (false, Some((r, true))) => r.top() - 2.0,
        (false, _) => word.top() - 2.0,
    };
    let edge = |x: f32| {
        (
            Pos2::new(x, y),
            if below { Align2::LEFT_TOP } else { Align2::LEFT_BOTTOM },
        )
    };
    // Its names stand under what is typed.
    let (place, pivot) = edge(word.left() - NAME);
    let shown = egui::Area::new(id.with("list"))
        .order(egui::Order::Foreground)
        .fixed_pos(place)
        .pivot(pivot)
        .constrain(true)
        .show(ui.ctx(), |ui| {
            let frame = egui::Frame::popup(ui.style()).inner_margin(egui::Margin::symmetric(0, 4));
            frame.show(ui, |ui| rows(ui, paint, checked, list)).inner
        });
    let rect = shown.response.rect;
    list.rects = [Some(rect), None];
    let rested = ui.input(|i| i.time) - list.since;
    if rested < REST {
        ui.ctx().request_repaint_after_secs((REST - rested) as f32);
        return shown.inner;
    }
    let Some(card) = &list.card else { return shown.inner };
    let wide = card::WIDTH + 2.0 * card::SIDE + 6.0;
    let x = if rect.right() + wide < screen.right() {
        rect.right() + 4.0
    } else if rect.left() - wide > screen.left() {
        rect.left() - wide
    } else {
        return shown.inner;
    };
    let (place, pivot) = edge(x);
    let beside = egui::Area::new(id.with(("card", card.texture.is_some())))
        .order(egui::Order::Foreground)
        .fixed_pos(place)
        .pivot(pivot)
        .constrain(true)
        .show(ui.ctx(), |ui| {
            let frame = egui::Frame::popup(ui.style()).inner_margin(egui::Margin::symmetric(card::SIDE as i8, 0));
            frame.show(ui, |ui| paint.show(ui, "", &[], Some(card), false));
        });
    list.rects[1] = Some(beside.response.rect);
    shown.inner
}

const ROW: f32 = 24.0;
/// Where the names start.
const NAME: f32 = 31.0;

/// The rows of the list. Returns the one clicked.
fn rows(ui: &mut Ui, paint: &Paint<'_>, checked: &Checked, list: &mut List) -> Option<usize> {
    let (k, t) = (paint.k, &paint.k.t);
    let looks = |item: &Item| {
        let (glyph, kind, token) = card::offered_kind(&item.offered, &checked.given);
        let local = matches!(item.offered, rk_script::Offered::Local | rk_script::Offered::Attribute);
        let detail = if kind.is_empty() || local {
            item.detail.as_str()
        } else {
            kind
        };
        (glyph, detail.to_owned(), paint.style.colors.color(token))
    };
    let items = &list.offers.items;
    let width = *list.width.get_or_insert_with(|| {
        let of = |item: &Item| {
            let name = widgets::text_width(ui, &item.name, k.mono());
            name + widgets::text_width(ui, &looks(item).1, k.font())
        };
        let widest = items.iter().map(of).fold(0.0, f32::max);
        (NAME + widest + 40.0).clamp(230.0, 460.0)
    });
    ui.set_width(width);
    ui.spacing_mut().item_spacing = Vec2::ZERO;
    let tall = ROWS.min(items.len()) as f32 * ROW;
    let mut scroll = egui::ScrollArea::vertical().max_height(tall).min_scrolled_height(tall);
    if std::mem::take(&mut list.follow) {
        let top = list.chosen.unwrap_or(0) as f32 * ROW;
        list.offset = list.offset.clamp((top + ROW - tall).max(0.0), top);
        scroll = scroll.vertical_scroll_offset(list.offset);
    }
    let mut clicked = None;
    let out = scroll.show_rows(ui, ROW, items.len(), |ui, seen| {
        for n in seen {
            let item = &items[n];
            let (rect, resp) = ui.allocate_exact_size(Vec2::new(width, ROW), Sense::click());
            let row = rect.shrink2(Vec2::new(4.0, 0.0));
            let on = list.chosen == Some(n);
            if on {
                ui.painter().rect_filled(row, k.radius(), t.select_soft);
            } else if resp.hovered() {
                ui.painter().rect_filled(row, k.radius(), t.row_hover);
            }
            let (mark, detail, color) = looks(item);
            let y = rect.center().y;
            let p = ui.painter();
            glyph(p, k, Pos2::new(rect.left() + 18.0, y), mark, 14.0, color);
            let detail = p.layout_no_wrap(detail, k.font(), t.text_dim);
            let edge = rect.right() - 14.0 - detail.size().x;
            let mut job = LayoutJob {
                wrap: egui::text::TextWrapping::truncate_at_width(edge - 12.0 - rect.left() - NAME),
                ..Default::default()
            };
            for (i, c) in item.name.chars().enumerate() {
                let color = match item.lit.contains(&i) {
                    true => t.accent,
                    false if on => t.text_bright,
                    false => t.text,
                };
                job.append(c.encode_utf8(&mut [0; 4]), 0.0, TextFormat::simple(k.mono(), color));
            }
            let name = p.layout_job(job);
            let at = |x: f32, g: &egui::Galley| Pos2::new(x, y - g.size().y / 2.0);
            p.galley(at(rect.left() + NAME, &name), name, t.text);
            p.galley(at(edge, &detail), detail, t.text_dim);
            if resp.clicked() {
                clicked = Some(n);
            }
        }
    });
    list.offset = out.state.offset.y;
    clicked
}

/// How the call being written goes, with the value at the cursor marked
/// and what that is for.
fn values(ui: &Ui, paint: &Paint<'_>, id: egui::Id, s: &Signature, x: f32, row: Rect, above: bool) -> Rect {
    let t = &paint.k.t;
    let (place, pivot) = if above {
        (Pos2::new(x, row.top() - 2.0), Align2::LEFT_BOTTOM)
    } else {
        (Pos2::new(x, row.bottom() + 2.0), Align2::LEFT_TOP)
    };
    let area = egui::Area::new(id.with("values"))
        .order(egui::Order::Foreground)
        .fixed_pos(place)
        .pivot(pivot)
        .constrain(true);
    let shown = area.show(ui.ctx(), |ui| {
        let frame = egui::Frame::popup(ui.style()).inner_margin(egui::Margin::symmetric(10, 5));
        frame.show(ui, |ui| {
            ui.spacing_mut().item_spacing = Vec2::new(0.0, 2.0);
            let galley = paint.python(ui, &s.code);
            let (rect, _) = ui.allocate_exact_size(galley.size(), Sense::hover());
            if !s.lit.is_empty() {
                let at = |byte: usize| {
                    let n = s.code[..byte].chars().count();
                    galley.pos_from_cursor(CCursor::new(n)).translate(rect.min.to_vec2())
                };
                let (from, to) = (at(s.lit.start), at(s.lit.end));
                if from.top() == to.top() {
                    let lit = Rect::from_min_max(from.left_top(), to.right_bottom());
                    let back = lit.expand2(Vec2::new(2.0, 0.0));
                    ui.painter().rect_filled(back, 3.0, t.select_soft);
                    let edge = Stroke::new(1.5, t.accent);
                    ui.painter().hline(back.x_range(), back.bottom(), edge);
                }
            }
            ui.painter().galley(rect.min, galley, t.text);
            if !s.about.is_empty() {
                let text = egui::RichText::new(&s.about).font(paint.k.font()).color(t.text_dim);
                ui.set_max_width(card::WIDTH);
                ui.label(text);
            }
        });
    });
    shown.response.rect
}
