// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Create a New Project window: what the project starts with, its
//! name and its place.

use crate::brand::{self, Art};
use crate::dialogs::{Choice, ProjectForm};
use crate::selector::{answer, cover_uv, ease_out, line, mix, secs, shown_path};
use crate::state::Look;
use crate::templates::Template;
use crate::widgets::{self, glyph, hair_h, text_width};
use egui::epaint::RectShape;
use egui::{Align2, Color32, CornerRadius, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

/// The room at the sides, and between two cards.
const SIDE: f32 = 25.0;
const GAP: f32 = 12.0;
/// The height of the window beside the space for the picture.
const REST: f32 = 287.0;
/// The seconds the window takes to come, its rows one after another.
const COME: f32 = 0.45;

const QUIET: Color32 = Color32::from_rgb(0x98, 0x98, 0x98);
const LABEL: Color32 = Color32::from_rgb(0xc4, 0xc4, 0xc4);

/// How far the window has come in, from 0 to 1. It starts over when the
/// window was not there the frame before.
fn arrival(ctx: &egui::Context) -> f32 {
    let id = egui::Id::new("new project arrival");
    let (now, frame) = (ctx.input(|i| i.time), ctx.cumulative_frame_nr());
    let known = ctx.data(|d| d.get_temp::<(f64, u64)>(id));
    let since = known
        .filter(|(_, last)| last + 1 >= frame)
        .map_or(now, |(since, _)| since);
    ctx.data_mut(|d| d.insert_temp(id, (since, frame)));
    let time = secs(ctx, COME);
    let come = if time > 0.0 { (now - since) as f32 / time } else { 1.0 };
    if come < 1.0 {
        ctx.request_repaint();
    }
    come.min(1.0)
}

/// Draws the window. `free` is false while a system dialog is open.
pub(crate) fn show(ctx: &egui::Context, k: &Look, form: &mut ProjectForm, free: bool) -> Choice {
    let come = arrival(ctx);
    let box_come = ease_out(come / 0.7);
    let window = ctx.content_rect();
    let size = Vec2::new(
        (window.width() - 70.0).min(900.0),
        REST + (window.height() - 376.0).clamp(90.0, 214.0).round(),
    );
    let modal = egui::Modal::new(egui::Id::new("new project"))
        .frame(egui::Frame::NONE)
        .backdrop_color(Color32::from_black_alpha((158.0 * box_come) as u8));
    let shown = modal.show(ctx, |ui| {
        let (rect, _) = ui.allocate_exact_size(size, Sense::hover());
        let grown = 0.965 + 0.035 * box_come;
        let middle = rect.center().to_vec2();
        let aside = middle * (1.0 - grown) + Vec2::new(0.0, 14.0 * (1.0 - box_come));
        ctx.set_transform_layer(ui.layer_id(), egui::emath::TSTransform::new(aside, grown));
        ui.set_opacity(box_come);
        body(ui, k, rect, form, come, free)
    });
    match shown.inner {
        Choice::Wait if free && shown.should_close() => Choice::Cancel,
        choice => choice,
    }
}

fn body(ui: &mut Ui, k: &Look, rect: Rect, form: &mut ProjectForm, come: f32, free: bool) -> Choice {
    let mut choice = Choice::Wait;
    let p = ui.painter();
    let shadow = egui::Shadow {
        offset: [0, 14],
        blur: 48,
        spread: 0,
        color: Color32::from_black_alpha(140),
    };
    p.add(shadow.as_shape(rect, 5.0));
    widgets::boxed(
        p,
        rect,
        5.0,
        Color32::from_rgb(0x21, 0x21, 0x21),
        Color32::from_rgb(0x36, 0x36, 0x36),
    );
    let (left, right) = (rect.left() + SIDE, rect.right() - SIDE);
    let title = Pos2::new(left, rect.top() + 27.5);
    p.text(
        title,
        Align2::LEFT_CENTER,
        "Create a New Project",
        k.bold(17.0),
        k.t.text_bright,
    );
    let rule = Color32::from_rgb(0x2e, 0x2e, 0x2e);
    hair_h(p, rect.left() + 1.0, rect.right() - 1.0, rect.top() + 54.0, rule);
    let close = Rect::from_center_size(Pos2::new(right - 8.0, title.y), Vec2::splat(28.0));
    let resp = ui.interact(close, ui.id().with("close"), Sense::click());
    let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
    let p = ui.painter();
    p.rect_filled(close, 3.0, mix(Color32::TRANSPARENT, k.t.control, hover));
    let cross = mix(Color32::from_rgb(0xa5, 0xa5, 0xa5), Color32::WHITE, hover);
    glyph(p, k, close.center(), icon::X, 16.0, cross);
    if resp.clicked() {
        choice = Choice::Cancel;
    }

    let y = rect.top() + 80.5;
    let font = egui::FontId::new(14.0, k.font().family);
    p.text(
        Pos2::new(left, y),
        Align2::LEFT_CENTER,
        "What should it start with?",
        font,
        k.t.text,
    );
    let templates = crate::templates::list();
    let own = templates.get(crate::templates::BUILT_IN.len()..).unwrap_or_default();
    if !own.is_empty() {
        own_templates(ui, k, Pos2::new(right, y), form, own);
    }

    let cards = Rect::from_min_max(
        Pos2::new(left, rect.top() + 101.0),
        Pos2::new(right, rect.bottom() - REST + 160.0),
    );
    let picture = cards.with_max_x(left + (cards.height() * 16.0 / 9.0).min(cards.width() - 270.0));
    preview(ui, picture, form, &templates);
    let high = (cards.height() - 2.0 * GAP) / 3.0;
    for (n, template) in templates.iter().take(crate::templates::BUILT_IN.len()).enumerate() {
        let come = ease_out((come - 0.25 - 0.1 * n as f32) / 0.45);
        let row = Rect::from_min_size(
            Pos2::new(picture.right() + GAP, cards.top() + n as f32 * (high + GAP)),
            Vec2::new(right - picture.right() - GAP, high),
        );
        let mut ui = ui.new_child(UiBuilder::new().max_rect(row.translate(Vec2::new(12.0 * (1.0 - come), 0.0))));
        ui.multiply_opacity(come);
        start(&mut ui, k, form, n, template);
    }

    // The name and the place share a row.
    let row = Rect::from_min_size(Pos2::new(left, cards.bottom() + 19.0), Vec2::new(right - left, 34.0));
    let y = row.center().y;
    let browse = row.with_min_x(right - 70.0);
    let (name_w, place_w) = (
        text_width(ui, "Name", k.font()) + 13.0,
        text_width(ui, "Location", k.font()) + 13.0,
    );
    let field = (browse.left() - 12.0 - left - name_w - 22.0 - place_w) / 2.0;
    let name = Rect::from_min_size(Pos2::new(left + name_w, row.top()), Vec2::new(field, 34.0));
    let place = Rect::from_min_size(Pos2::new(browse.left() - 12.0 - field, row.top()), name.size());
    for (x, text) in [(left, "Name"), (place.left() - place_w, "Location")] {
        ui.painter()
            .text(Pos2::new(x, y), Align2::LEFT_CENTER, text, k.font(), LABEL);
    }
    let well = Color32::from_rgb(0x14, 0x14, 0x14);
    let edge = Color32::from_rgb(0x3a, 0x3a, 0x3a);
    let id = ui.id().with("name");
    let focused = ui.memory(|m| m.has_focus(id));
    widgets::boxed(ui.painter(), name, 3.0, well, if focused { k.t.select } else { edge });
    let typed = ui.put(
        name.shrink2(Vec2::new(12.0, 6.0)),
        egui::TextEdit::singleline(&mut form.name)
            .id(id)
            .frame(egui::Frame::NONE)
            .vertical_align(egui::Align::Center)
            .desired_width(f32::INFINITY),
    );
    if free && ui.memory(|m| m.focused().is_none()) {
        typed.request_focus();
    }
    if typed.changed() {
        form.problem = None;
    }
    let resp = ui.interact(place, ui.id().with("place"), Sense::click());
    widgets::boxed(ui.painter(), place, 3.0, well, edge);
    line(
        ui,
        Pos2::new(place.left() + 12.0, y),
        place.width() - 24.0,
        &shown_path(&form.folder),
        k.font(),
        Color32::from_rgb(0xb5, 0xb5, 0xb5),
    );
    if press(ui, k, browse, "Browse", false, free) || (free && resp.clicked()) {
        choice = Choice::Browse;
    }

    let top = row.bottom() + 18.0;
    let create = Rect::from_min_size(Pos2::new(right - 120.0, top), Vec2::new(120.0, 36.0));
    let cancel = Rect::from_min_size(Pos2::new(create.left() - 97.0, top), Vec2::new(87.0, 36.0));
    if let Some(problem) = &form.problem {
        let at = Pos2::new(left, create.center().y);
        line(ui, at, cancel.left() - 16.0 - left, problem, k.font(), k.t.accent);
    }
    if press(ui, k, cancel, "Cancel", false, true) {
        choice = Choice::Cancel;
    }
    let entered = free && form.ready() && ui.input(|i| i.key_pressed(egui::Key::Enter));
    if press(ui, k, create, "Create", true, free && form.ready()) || entered {
        choice = Choice::Accept;
    }
    choice
}

/// A button of the window, in bold.
fn press(ui: &mut Ui, k: &Look, rect: Rect, text: &str, primary: bool, enabled: bool) -> bool {
    let sense = if enabled { Sense::click() } else { Sense::hover() };
    let resp = ui.interact(rect, ui.id().with(text), sense);
    let (hover, _) = answer(ui, resp.id, enabled && resp.hovered(), false);
    let t = &k.t;
    let quiet = mix(Color32::from_rgb(0x30, 0x30, 0x30), t.hover, hover);
    let (fill, color) = match (enabled, primary) {
        (false, _) => (t.header, t.text_dim),
        (true, true) => (mix(t.select, t.select_bright, hover), Color32::WHITE),
        (true, false) => (quiet, Color32::from_rgb(0xee, 0xee, 0xee)),
    };
    ui.painter().rect_filled(rect, 3.0, fill);
    let at = rect.center();
    ui.painter()
        .text(at, Align2::CENTER_CENTER, text, k.bold(k.font().size), color);
    resp.clicked()
}

/// What the project starts with, as a picture. Another choice fades in
/// over the one before.
fn preview(ui: &Ui, rect: Rect, form: &ProjectForm, templates: &[Template]) {
    let chosen = form.template;
    let id = ui.id().with("preview");
    let (last, before) = ui.data(|d| d.get_temp(id)).unwrap_or((chosen, chosen));
    let before = if last == chosen { before } else { last };
    ui.data_mut(|d| d.insert_temp(id, (chosen, before)));
    let shown = |n: usize| {
        ui.ctx()
            .animate_bool_with_time(id.with(n), n == chosen, secs(ui.ctx(), 0.2))
    };
    ui.painter().rect_filled(rect, 4.0, Color32::from_rgb(0x1a, 0x1a, 0x1a));
    for (n, seen) in [(before, 1.0), (chosen, shown(chosen))] {
        let own = templates.get(n).and_then(Template::preview);
        let texture = match own.and_then(|file| crate::project_settings::texture(ui.ctx(), &file)) {
            None if n == 0 => brand::texture(ui, Art::ReadyScene),
            None => Some(ground(ui.ctx())),
            texture => texture,
        };
        let Some(texture) = texture else { continue };
        let can = templates.get(n).is_none_or(|t| form.can_make(t));
        let light = if can { 255 } else { 90 };
        let tint = Color32::from_gray(light).gamma_multiply(if before == chosen { 1.0 } else { seen });
        let uv = cover_uv(texture.size_vec2(), rect.size());
        let shape = RectShape::filled(rect, CornerRadius::same(4), tint);
        ui.painter().add(shape.with_texture(texture.id(), uv));
    }
    shown(before);
    ui.painter().rect_stroke(
        rect,
        4.0,
        Stroke::new(1.0, Color32::from_rgb(0x38, 0x38, 0x38)),
        StrokeKind::Outside,
    );
}

/// The ground of a scene with nothing on it, as the viewport shows it.
fn ground(ctx: &egui::Context) -> egui::TextureHandle {
    let id = egui::Id::new("empty scene");
    if let Some(texture) = ctx.data(|d| d.get_temp::<egui::TextureHandle>(id)) {
        return texture;
    }
    let size = crate::project::THUMBNAIL_SIZE;
    let pixels = crate::grid_pass::ground_picture(&crate::live::Live::studio_view(), size, [0.22, 0.22, 0.23, 1.0]);
    let picture = egui::ColorImage::from_rgba_unmultiplied(size.map(|n| n as usize), &pixels);
    let texture = ctx.load_texture("empty scene", picture, egui::TextureOptions::LINEAR);
    ctx.data_mut(|d| d.insert_temp(id, texture.clone()));
    texture
}

/// One of the three starts: a row with its name and what it holds.
fn start(ui: &mut Ui, k: &Look, form: &mut ProjectForm, n: usize, template: &Template) {
    let rect = ui.max_rect();
    let can = form.can_make(template);
    let sense = if can { Sense::click() } else { Sense::hover() };
    let resp = ui.interact(rect, ui.id().with(("start", n)), sense);
    if resp.clicked() {
        form.template = n;
    }
    let (hover, on) = answer(ui, resp.id, can && resp.hovered(), form.template == n);
    let p = ui.painter();
    p.rect_filled(rect, 4.0, mix(Color32::from_rgb(0x28, 0x28, 0x28), k.t.control, hover));
    let bright = |color| if can { color } else { QUIET };
    let sign = Pos2::new(rect.left() + 30.0, rect.center().y);
    glyph(
        p,
        k,
        sign,
        template.glyph(),
        24.0,
        bright(Color32::from_rgb(0xc9, 0xc9, 0xc9)),
    );
    let about = match can {
        true => template.description.clone(),
        false => "Requires Koikatsu or Starter Content.".to_owned(),
    };
    let font = egui::FontId::new(12.5, k.font().family);
    let left = rect.left() + 58.0;
    let about = p.layout(about, font, QUIET, rect.right() - 14.0 - left);
    let top = rect.center().y - (21.0 + about.size().y) / 2.0;
    p.text(
        Pos2::new(left, top + 9.0),
        Align2::LEFT_CENTER,
        &template.name,
        k.bold(14.5),
        bright(Color32::WHITE),
    );
    p.galley(Pos2::new(left, top + 21.0), about, QUIET);
    let edge = mix(Color32::from_rgb(0x38, 0x38, 0x38), k.t.select, on);
    p.rect_stroke(rect, 4.0, Stroke::new(1.0 + on, edge), StrokeKind::Outside);
}

/// The templates of the user's own, in a menu that ends at `right`.
fn own_templates(ui: &mut Ui, k: &Look, right: Pos2, form: &mut ProjectForm, own: &[Template]) {
    let first = crate::templates::BUILT_IN.len();
    let chosen = form.template.checked_sub(first).and_then(|n| own.get(n));
    let rect = Rect::from_min_size(right - Vec2::new(200.0, 13.0), Vec2::new(200.0, 26.0));
    let shown = chosen.map_or("Own templates", |t| t.name.as_str());
    let resp = widgets::dropdown_field(ui, k, rect, ui.id().with("own templates"), shown);
    egui::Popup::menu(&resp).show(|ui| {
        for (n, template) in own.iter().enumerate() {
            let can = form.can_make(template);
            let on = form.template == first + n;
            let resp = widgets::check_item(ui, k, on, &template.name, "");
            if resp.clicked() && can {
                form.template = first + n;
            }
            let picture = template.preview();
            if let Some(picture) = picture.and_then(|p| crate::project_settings::texture(ui.ctx(), &p)) {
                resp.on_hover_ui(|ui| {
                    ui.add(egui::Image::new(&picture).max_width(220.0));
                });
            }
        }
    });
}
