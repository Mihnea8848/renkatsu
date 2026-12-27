// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The launcher's Projects page: every project in a list, and the chosen
//! one with its scenes.

use crate::home::{open_sample, outline, sample_picture};
use crate::pages::{self, button, font, place, BOX, CARD, GAP, GROUND, INSET, QUIET};
use crate::project::SceneSummary;
use crate::selector::{self, answer, line, mix, Act, Arrive, Entry, Sample, Selector};
use crate::state::Look;
use crate::widgets::{arrival, glyph, text_width};
use egui::{Align2, Color32, CornerRadius, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;

const LIGHT: Color32 = Color32::from_rgb(0xd6, 0xd6, 0xd6);
/// The most scenes of a project that show.
pub(crate) const SCENES: usize = 4;

/// The page. `width` is the window's, `now` the time in seconds since
/// 1970, and `free` tells that no dialog is open over it.
pub fn page(ui: &mut Ui, k: &Look, main: Rect, width: f32, sel: &mut Selector, now: u64, free: bool) -> Option<Act> {
    let (head, body) = pages::split(main, width);
    let mut act = None;
    pages::title(ui, k, head.left_center(), "Projects");
    let import = place(ui, k, head.right_center(), icon::DOWNLOAD, "Import project");
    if button(ui, k, import, icon::DOWNLOAD, "Import project", false, true).clicked() {
        act = Some(Act::Import);
    }
    pages::search(ui, k, import.left_center() - Vec2::new(8.0, 0.0), &mut sel.search);

    let list = body.with_max_x(body.left() + pages::between(body.width(), 246.0, 300.0));
    let detail = body.with_min_x(list.right() + GAP);
    if let Some(sample) = sel.sample.take_if(|_| sel.entries.is_empty()) {
        ui.painter().rect_filled(list, BOX, GROUND);
        let rows = pages::Rows {
            chosen: Some(0),
            tall: ROW,
        };
        rows.field(ui, list);
        let row = rows.row(ui, list, 0).rect;
        let texture = sample_picture(ui, sel, &sample, thumb(row).width());
        pages::picture(ui, k, thumb(row), 5.into(), texture.as_ref(), icon::CUBE, 0.0);
        words(ui, k, row, sample.name(), true, "Sample project", QUIET);
        act = act.or(chosen(ui, k, detail, sel, Shown::Sample(&sample), now));
        sel.sample = Some(sample);
        return act;
    }
    let shown = sel.shown();
    let before = sel.selected;
    if free && act.is_none() {
        act = selector::keys(ui, sel, &shown);
    }
    if shown.is_empty() {
        let text = format!("No project matches \"{}\"", sel.search.trim());
        pages::only(ui, k, body, icon::MAGNIFYING_GLASS, &text);
        return act;
    }
    act = act.or(projects(ui, k, list, sel, &shown, now, sel.selected != before));
    if let Some(entry) = sel.chosen().cloned() {
        act = act.or(chosen(ui, k, detail, sel, Shown::Project(&entry), now));
        if sel.grow.is_none() && act.is_some() {
            sel.grow = Some(detail.with_max_y(detail.top() + detail.width() * 0.6));
        }
    }
    act
}

const ROW: f32 = 56.0;

fn thumb(row: Rect) -> Rect {
    let size = Vec2::new(66.0, 42.0);
    Rect::from_min_size(Pos2::new(row.left() + 8.0, row.center().y - size.y / 2.0), size)
}

/// The two lines of a row, beside its picture.
fn words(ui: &Ui, k: &Look, row: Rect, name: &str, on: bool, about: &str, color: Color32) {
    let at = Pos2::new(thumb(row).right() + 11.0, row.center().y);
    let room = row.right() - 8.0 - at.x;
    let bold = if on { k.bold(13.0) } else { font(k, 13.0) };
    line(ui, at - Vec2::new(0.0, 10.0), room, name, bold, k.t.text_bright);
    line(ui, at + Vec2::new(0.0, 9.0), room, about, font(k, 11.5), color);
}

/// The list. `follow` brings the chosen row into view.
fn projects(
    ui: &mut Ui,
    k: &Look,
    list: Rect,
    sel: &mut Selector,
    shown: &[usize],
    now: u64,
    follow: bool,
) -> Option<Act> {
    ui.painter().rect_filled(list, BOX, GROUND);
    let mut act = None;
    let rows = pages::Rows {
        chosen: shown.iter().position(|i| Some(*i) == sel.selected),
        tall: ROW,
    };
    let entries = sel.entries.clone();
    selector::scroll(ui, list, "projects", rows.height(shown.len()), |ui, inner| {
        rows.field(ui, inner);
        for (n, index) in shown.iter().copied().enumerate() {
            let entry = &entries[index];
            let resp = rows.row(ui, inner, n);
            if resp.clicked() || resp.secondary_clicked() {
                sel.selected = Some(index);
                sel.problem = None;
            }
            if resp.double_clicked() && !entry.missing {
                act = Some(Act::Open(entry.root.clone(), Arrive::Last));
            }
            selector::entry_menu(&resp, entry, &mut act);
            let on = sel.selected == Some(index);
            if on && follow {
                ui.scroll_to_rect(resp.rect.expand(INSET), None);
            }
            selector::project_picture(ui, k, sel, entry, thumb(resp.rect), 5.into(), 1.0);
            let (about, color) = match entry.missing {
                true => ("Missing".to_owned(), k.t.accent),
                false => (selector::ago(now, entry.opened), QUIET),
            };
            words(ui, k, resp.rect, &entry.name, on, &about, color);
        }
    });
    act
}

#[derive(Clone, Copy)]
enum Shown<'a> {
    Project(&'a Entry),
    Sample(&'a Sample),
}

/// The chosen project: its picture, its scenes and what there is to do.
fn chosen(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, shown: Shown, now: u64) -> Option<Act> {
    ui.painter().rect_filled(area, BOX, GROUND);
    let (texture, name, about, ago, scenes) = match shown {
        Shown::Project(e) => {
            let file = e.picture.as_ref().or(e.icon.as_ref()).filter(|_| !e.missing);
            let ago = match e.opened {
                0 => String::new(),
                opened => selector::ago(now, opened),
            };
            let about = match e.missing {
                true => String::new(),
                false => selector::contents(e.scenes, e.characters),
            };
            let texture = file.and_then(|file| sel.thumb(ui.ctx(), file, area.width()));
            (texture, e.name.as_str(), about, ago, sel.scenes_of(e))
        }
        Shown::Sample(s) => (
            sample_picture(ui, sel, s, area.width()),
            s.name(),
            s.about.clone(),
            String::new(),
            s.scenes.clone(),
        ),
    };
    let id = ui.id().with(("chosen", name));
    let full = ui.opacity();
    ui.multiply_opacity(arrival(ui.ctx(), id, 0.18));

    let inner = area.shrink2(Vec2::new(18.0, 0.0));
    let tall = egui::remap_clamp(area.width(), 514.0..=897.0, 88.0..=104.0).round();
    let picture = area.with_max_y(area.bottom() - tall - 109.0);
    let round = CornerRadius {
        nw: BOX as u8,
        ne: BOX as u8,
        ..CornerRadius::ZERO
    };
    let missing = matches!(shown, Shown::Project(e) if e.missing);
    let sign = if missing { icon::WARNING } else { icon::CUBE };
    pages::picture(ui, k, picture, round, texture.as_ref(), sign, 0.0);
    pages::shade(ui, picture, round);
    let y = picture.bottom() - 21.5;
    let ago = ui.painter().text(
        Pos2::new(inner.right(), y),
        Align2::RIGHT_CENTER,
        ago,
        font(k, 12.0),
        LIGHT,
    );
    let room = ago.left() - 12.0 - inner.left();
    line(ui, Pos2::new(inner.left(), y), room, &about, font(k, 12.0), LIGHT);
    let at = Pos2::new(inner.left(), y - 22.5);
    line(ui, at, inner.width(), name, k.bold(20.0), k.t.text_bright);

    // The scenes, beside the project's folder or what is wrong with it.
    let y = picture.bottom() + 23.5;
    let mut act = None;
    let mut left = inner.left();
    if !missing {
        let more = matches!(shown, Shown::Project(e) if e.scenes > fitting(inner.width()));
        let text = if more { "Latest scenes" } else { "Scenes" };
        let at = Pos2::new(left, y);
        let title = ui
            .painter()
            .text(at, Align2::LEFT_CENTER, text, k.bold(13.0), k.t.text_bright);
        left = title.right() + 20.0;
    }
    let (note, color) = match (&sel.problem, &shown) {
        (Some(problem), _) => (problem.clone(), k.t.accent),
        (None, Shown::Project(e)) if e.missing => (
            format!("No project is at {} any more", selector::shown_path(&e.root)),
            k.t.accent,
        ),
        (None, Shown::Project(e)) => (selector::shown_path(&e.root), QUIET),
        (None, Shown::Sample(_)) => (String::new(), QUIET),
    };
    let small = font(k, 11.5);
    let wide = text_width(ui, &note, small.clone()).min(inner.right() - left);
    let at = if missing { left } else { inner.right() - wide };
    line(ui, Pos2::new(at, y), wide + 1.0, &note, small, color);

    let arrive = |sel: &mut Selector, arrive: Arrive| match shown {
        Shown::Project(e) => Some(Act::Open(e.root.clone(), arrive)),
        Shown::Sample(s) => open_sample(sel, s, arrive),
    };
    if !missing {
        let row = Rect::from_min_size(
            Pos2::new(inner.left(), picture.bottom() + 43.0),
            Vec2::new(inner.width(), tall),
        );
        let stand_in = matches!(shown, Shown::Sample(_)).then_some(texture).flatten();
        if let Some(to) = cards(ui, k, row, sel, &scenes, stand_in) {
            act = arrive(sel, to);
        }
    }

    let y = area.bottom() - 34.0;
    let open = Rect::from_min_max(
        Pos2::new(inner.right() - 116.0, y - 16.0),
        Pos2::new(inner.right(), y + 16.0),
    );
    let text = match &shown {
        Shown::Sample(s) if s.ready => "Open sample",
        Shown::Sample(_) => "Get content",
        Shown::Project(_) => "Open",
    };
    if button(ui, k, open, "", text, true, !missing).clicked() {
        act = arrive(sel, Arrive::Last);
    }
    let first = |ui: &Ui, sign: &str, text: &str| {
        let place = place(ui, k, Pos2::new(0.0, y), sign, text);
        place.translate(Vec2::new(inner.left() - place.left(), 0.0))
    };
    match shown {
        Shown::Project(entry) if missing => {
            let at = first(ui, icon::X, "Remove from the list");
            if button(ui, k, at, icon::X, "Remove from the list", false, true).clicked() {
                act = Some(Act::Remove(entry.root.clone()));
            }
        }
        _ => {
            let at = first(ui, icon::GEAR, "Project settings");
            if button(ui, k, at, icon::GEAR, "Project settings", false, true).clicked() {
                act = arrive(sel, Arrive::Settings);
            }
            if let Shown::Project(entry) = shown {
                let at = Rect::from_min_size(at.right_top() + Vec2::new(8.0, 0.0), Vec2::new(34.0, 32.0));
                let dots = button(ui, k, at, icon::DOTS_THREE_VERTICAL, "", false, true);
                egui::Popup::menu(&dots).show(|ui| selector::entry_items(ui, entry, &mut act));
            }
        }
    }
    ui.set_opacity(full);
    act
}

/// The space between two scenes.
const APART: f32 = 10.0;

/// How many scenes fit in a row.
fn fitting(width: f32) -> usize {
    (((width + APART) / 146.0) as usize).clamp(2, SCENES)
}

/// The scenes saved last, and a place for a new one where there is room.
fn cards(
    ui: &mut Ui,
    k: &Look,
    row: Rect,
    sel: &mut Selector,
    scenes: &[SceneSummary],
    stand_in: Option<egui::TextureHandle>,
) -> Option<Arrive> {
    let count = fitting(row.width());
    let wide = (row.width() + APART) / count as f32 - APART;
    let mut chosen = None;
    let new = (scenes.len() < count).then_some(None);
    for (n, scene) in scenes.iter().take(count).map(Some).chain(new).enumerate() {
        let at = row.min + Vec2::new(n as f32 * (wide + APART), 0.0);
        let rect = Rect::from_min_size(at, Vec2::new(wide, row.height()));
        let resp = ui.interact(rect, ui.id().with(("scene", n)), Sense::click());
        let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
        let (name, arrive) = match scene {
            Some(scene) => {
                let own = scene.picture.as_ref().and_then(|file| sel.thumb(ui.ctx(), file, wide));
                let texture = own.or(stand_in.clone());
                let round = CornerRadius::same(CARD as u8);
                pages::picture(ui, k, rect, round, texture.as_ref(), icon::FILM_SLATE, hover);
                pages::shade(ui, rect, round);
                (scene.name.as_str(), Arrive::Scene(scene.file.clone()))
            }
            None => {
                let p = ui.painter();
                p.rect_filled(rect, CARD, Color32::from_gray(0x26));
                let at = Pos2::new(rect.center().x, rect.top() + rect.height() * 0.4);
                let color = mix(Color32::from_gray(0xb8), Color32::WHITE, hover);
                glyph(p, k, at, icon::PLUS, 22.0, color);
                ("New scene", Arrive::NewScene)
            }
        };
        let at = Pos2::new(rect.left() + 12.0, rect.bottom() - 17.5);
        line(ui, at, rect.width() - 24.0, name, k.bold(13.0), k.t.text_bright);
        outline(ui, k, rect, CARD, hover);
        if resp.clicked() {
            sel.grow = scene.map(|_| rect);
            chosen = Some(arrive);
        }
    }
    chosen
}
