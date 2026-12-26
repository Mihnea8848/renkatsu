// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The values of a time of day, a weather or an event, in a box for each
//! thing they are of. What it changes is bright, the rest is as the scene
//! has it.

use egui::{Align, Color32, Pos2, Rect, ScrollArea, Sense, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

use crate::daytime_menu::OWN;
use crate::daytime_slots::{At, Part, Rows, Set, Slot};
use crate::daytime_value::{Row, Shown, TAKE_OUT};
use crate::daytimes::SHOWN;
use crate::kinds::Kind;
use crate::scene::ObjectId;
use crate::state::{Look, State};
use crate::widgets::{self, elided_text, glyph};

const TITLE: f32 = 28.0;
const ROW: f32 = 25.0;
const FOOT: f32 = 6.0;
const GAP: f32 = 8.0;
const PAD: f32 = 11.0;
const NAMES: f32 = 110.0;
/// A box is at least this wide.
const NARROW: f32 = 270.0;
const WIDE: f32 = 640.0;
const ASIDE: f32 = 176.0;

pub struct PartLook {
    pub name: String,
    pub sign: &'static str,
    pub color: Color32,
}

pub fn look(st: &State, part: Part) -> PartLook {
    let object = match part {
        Part::Object(id) => st.doc.scene().get(id).cloned(),
        _ => st.doc.part_object(part),
    };
    match object {
        Some(object) => PartLook {
            sign: object.content.glyph(),
            color: object.kind().color(),
            name: object.name,
        },
        None => PartLook {
            name: "Sound".to_owned(),
            sign: Kind::Sound.glyph(),
            color: Kind::Sound.color(),
        },
    }
}

/// The value of a part that tells the most, where there is room for one.
pub struct Brief {
    pub words: String,
    pub colour: Option<Color32>,
}

/// The first row that one of the slots changes, else the first of all.
pub fn telling(rows: &Rows, place: Set) -> usize {
    let changed = |shown: bool| {
        let row =
            |(name, values): &(&str, Vec<At>)| (*name == SHOWN) == shown && values.iter().any(|v| v.changed(place));
        rows.iter().position(row)
    };
    let first = || rows.iter().position(|(name, _)| *name != SHOWN);
    changed(false).or_else(|| changed(true)).or_else(first).unwrap_or(0)
}

pub fn brief(st: &State, slot: Slot, part: Part) -> Brief {
    let object = st.doc.part_object(part);
    let rows = st.doc.part_over(&[slot], part);
    let place = place(st, part, object.as_ref());
    let Some((name, values)) = rows.get(telling(&rows, place)) else {
        return Brief {
            words: String::new(),
            colour: None,
        };
    };
    brief_of(&Row::new(st, part, object.as_ref(), name), &values[0], place)
}

pub fn brief_of(row: &Row, at: &At, place: Set) -> Brief {
    let colour = match row.shown(at, place) {
        Shown::Colour(Some(color)) => {
            let [r, g, b] = widgets::to_bytes(color);
            Some(Color32::from_rgb(r, g, b))
        }
        _ => None,
    };
    Brief {
        words: row.words(at, place),
        colour,
    }
}

fn place(st: &State, part: Part, object: Option<&crate::scene::Object>) -> Set {
    Row::new(st, part, object, SHOWN).place(st)
}

/// What the boxes are of, and which are there beside those with changes.
pub struct Asked<'a> {
    pub slots: &'a [Slot<'a>],
    /// The only one to show, if one is chosen.
    pub part: Option<Part>,
    pub opened: &'a [Part],
    /// The row to go to.
    pub row: Option<(ObjectId, &'static str)>,
}

struct Group {
    part: Part,
    look: PartLook,
    rows: Vec<(Row, Vec<At>)>,
    /// How many rows stand beside each other.
    columns: usize,
}

impl Group {
    fn lines(&self) -> usize {
        self.rows.len().div_ceil(self.columns)
    }

    fn height(&self) -> f32 {
        TITLE + self.lines() as f32 * ROW + FOOT
    }
}

/// Returns a part that the user wants values of.
pub fn show(ui: &mut Ui, k: &Look, st: &mut State, area: Rect, asked: &Asked) -> Option<Part> {
    let (mut groups, mut rest) = (Vec::new(), Vec::new());
    for part in st.doc.parts() {
        if asked.part.is_some_and(|p| p != part) {
            continue;
        }
        let object = st.doc.part_object(part);
        let rows = st.doc.part_over(asked.slots, part);
        let look = look(st, part);
        let place = place(st, part, object.as_ref());
        let changed = rows.iter().any(|(_, values)| values.iter().any(|v| v.changed(place)));
        let wanted = asked.part.is_some() || asked.opened.contains(&part);
        if !changed && !wanted {
            rest.push((part, look));
            continue;
        }
        let row = |(name, values)| (Row::new(st, part, object.as_ref(), name), values);
        let rows = rows.into_iter().map(row).collect();
        groups.push(Group {
            part,
            look,
            rows,
            columns: 1,
        });
    }

    let (main, aside) = match rest.is_empty() {
        true => (area, None),
        false => {
            let (main, aside) = area.split_left_right_at_x(area.right() - ASIDE.min(area.width() * 0.4));
            (main, Some(aside.with_min_x(aside.left() + GAP)))
        }
    };
    if groups.is_empty() {
        let center = egui::Align2::CENTER_CENTER;
        ui.painter()
            .text(main.center(), center, "No values", k.font(), k.t.text_dim);
    }
    // One alone has all the room.
    let alone = groups.len() == 1;
    if let (true, Some(group)) = (alone, groups.first_mut()) {
        let fit = (main.width() / NARROW) as usize;
        group.columns = fit.min(group.rows.len().div_ceil(2)).clamp(1, 3);
    }
    let mut child = ui.new_child(UiBuilder::new().id_salt("boxes").max_rect(main));
    ScrollArea::vertical().auto_shrink(false).show(&mut child, |ui| {
        let heights: Vec<f32> = groups.iter().map(Group::height).collect();
        let mut places = places(main.width(), &heights);
        if let (true, Some(place)) = (alone, places.first_mut()) {
            let wide = groups[0].columns as f32 * WIDE;
            *place = place.with_max_x(wide.min(main.width()));
        }
        let high = places.iter().map(|r| r.bottom()).fold(0.0, f32::max);
        let (all, _) = ui.allocate_exact_size(Vec2::new(main.width(), high), Sense::hover());
        for (group, at) in groups.iter().zip(places) {
            let rect = at.translate(all.min.to_vec2());
            if asked.row.is_some() || ui.is_rect_visible(rect) {
                boxed(ui, k, st, rect, group, asked);
            }
        }
    });
    aside.and_then(|aside| unchanged(ui, k, aside, rest))
}

/// Where boxes of these heights go: as many side by side as fit, and each
/// further one where there is the most room.
fn places(width: f32, heights: &[f32]) -> Vec<Rect> {
    let fit = ((width + GAP) / (NARROW + GAP)).floor() as usize;
    let count = fit.clamp(1, heights.len().max(1));
    let wide = ((width + GAP) / count as f32 - GAP).min(WIDE).floor();
    let mut columns = vec![0.0; count];
    let place = |height: &f32| {
        let mut column = 0;
        for i in 1..count {
            if columns[i] < columns[column] {
                column = i;
            }
        }
        let at = Pos2::new(column as f32 * (wide + GAP), columns[column]);
        columns[column] += height + GAP;
        Rect::from_min_size(at, Vec2::new(wide, *height))
    };
    heights.iter().map(place).collect()
}

fn boxed(ui: &mut Ui, k: &Look, st: &mut State, rect: Rect, group: &Group, asked: &Asked) {
    let p = ui.painter();
    widgets::boxed(p, rect, k.radius() + 1.0, k.t.header, k.t.border);
    let y = rect.top() + TITLE / 2.0 + 1.0;
    glyph(
        p,
        k,
        Pos2::new(rect.left() + PAD + 7.0, y),
        group.look.sign,
        15.0,
        group.look.color,
    );
    let words = Pos2::new(rect.left() + PAD + 22.0, y);
    let room = rect.right() - words.x - PAD;
    elided_text(p, words, &group.look.name, k.bold(k.d.text), k.t.text_bright, room);
    for (i, (row, values)) in group.rows.iter().enumerate() {
        let (column, line) = (i / group.lines(), i % group.lines());
        let size = Vec2::new(rect.width() / group.columns as f32, ROW);
        let corner = Vec2::new(column as f32 * size.x, TITLE + line as f32 * ROW);
        let line = Rect::from_min_size(rect.min + corner, size);
        let here =
            matches!((group.part, asked.row), (Part::Object(id), Some((of, name))) if id == of && row.name == name);
        value(ui, k, st, line, row, values, asked.slots, here);
    }
}

#[allow(clippy::too_many_arguments)]
fn value(ui: &mut Ui, k: &Look, st: &mut State, line: Rect, row: &Row, values: &[At], slots: &[Slot], here: bool) {
    let place = row.place(st);
    let glow = ui.id().with((row.part, row.name));
    if here {
        ui.scroll_to_rect(line, Some(Align::Center));
        widgets::eased_jump(ui.ctx(), glow, 1.0);
    }
    let glow = widgets::eased(ui.ctx(), glow, 0.0, 1.2);
    let p = ui.painter();
    p.rect_filled(
        line.shrink2(Vec2::new(1.0, 0.0)),
        0.0,
        k.t.select_soft.gamma_multiply(glow),
    );
    let y = line.center().y;
    let names = NAMES.min(line.width() * 0.4);
    let words = Pos2::new(line.left() + PAD, y);
    let changed = values.iter().all(|at| at.changed(place));
    let color = if changed { k.t.text } else { k.t.text_dim };
    let own = values.iter().any(|at| at.set[1]) && !row.light;
    let room = names - if own { 18.0 } else { 6.0 };
    let end = elided_text(p, words, row.name, k.font(), color, room).right();
    if own {
        glyph(p, k, Pos2::new(end + 9.0, y), OWN, 13.0, k.t.select_bright);
    }
    let field = Rect::from_x_y_ranges(
        words.x + names..=line.right() - TAKE_OUT - 4.0,
        y - k.field() / 2.0..=y + k.field() / 2.0,
    );
    row.field(ui, k, st, slots, values, field);
}

/// The parts without a change. Returns one that was clicked.
fn unchanged(ui: &mut Ui, k: &Look, area: Rect, parts: Vec<(Part, PartLook)>) -> Option<Part> {
    let mut clicked = None;
    let mut child = ui.new_child(UiBuilder::new().id_salt("unchanged").max_rect(area));
    child.spacing_mut().item_spacing = Vec2::ZERO;
    ScrollArea::vertical().auto_shrink(false).show(&mut child, |ui| {
        let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), TITLE - 3.0), Sense::hover());
        let title = Pos2::new(rect.left() + 6.0, rect.center().y);
        widgets::label(ui.painter(), k, title, "Not changed", k.t.text_dim);
        for (part, look) in parts {
            let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), 24.0), Sense::click());
            let lit = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
            let p = ui.painter();
            p.rect_filled(rect, k.radius(), k.t.row_hover.gamma_multiply(lit));
            let ink = k.t.text_dim.lerp_to_gamma(k.t.text_bright, lit);
            let y = rect.center().y;
            glyph(p, k, Pos2::new(rect.left() + 13.0, y), look.sign, 14.0, ink);
            let plus = Pos2::new(rect.right() - 13.0, y);
            let words = Pos2::new(rect.left() + 27.0, y);
            elided_text(p, words, &look.name, k.font(), ink, plus.x - words.x - 12.0);
            glyph(p, k, plus, icon::PLUS, 12.0, ink);
            if resp.clicked() {
                clicked = Some(part);
            }
        }
    });
    clicked
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn boxes_go_side_by_side_and_then_where_there_is_room() {
        let at = |width, heights: &[f32]| -> Vec<_> {
            let places = places(width, heights);
            places.iter().map(|r| (r.left(), r.top())).collect()
        };
        assert!(at(900.0, &[]).is_empty());
        let three = places(900.0, &[100.0, 200.0, 50.0]);
        assert!(three.iter().all(|r| r.top() == 0.0) && three[2].right() <= 900.0);
        // The fourth goes under the lowest one.
        let four = at(900.0, &[100.0, 200.0, 50.0, 60.0]);
        assert_eq!(four[3], (four[2].0, 50.0 + GAP));
        assert_eq!(at(200.0, &[10.0, 10.0]), [(0.0, 0.0), (0.0, 10.0 + GAP)]);
        // One alone is not drawn out over the whole panel.
        assert_eq!(places(1600.0, &[10.0])[0].width(), WIDE);
    }
}
