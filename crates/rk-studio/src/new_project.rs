// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Create a New Project window: what the project starts with, its
//! name and its place.

use crate::brand::{self, Art};
use crate::dialogs::{Choice, ProjectForm};
use crate::home::stamp;
use crate::selector::{answer, cover_uv, ease_out, line, mix, secs, shown_path};
use crate::settings::Mascot;
use crate::state::Look;
use crate::widgets::{self, glyph, hair_h, text_width};
use egui::epaint::RectShape;
use egui::{Align2, Color32, CornerRadius, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;

/// The room at the sides, and between two cards.
const SIDE: f32 = 25.0;
const GAP: f32 = 12.0;
/// The height without the pictures of the cards, and of a card's text.
const REST: f32 = 287.0;
const CAPTION: f32 = 59.0;
/// The seconds the window takes to come, its cards one after another.
const COME: f32 = 0.45;

const QUIET: Color32 = Color32::from_rgb(0x98, 0x98, 0x98);
const LABEL: Color32 = Color32::from_rgb(0xc4, 0xc4, 0xc4);

const LIGHTS: [&str; 8] = [
    icon::LIGHTBULB,
    icon::SUN,
    icon::LAMP,
    icon::FLASHLIGHT,
    icon::SPARKLE,
    icon::LIGHTBULB,
    icon::LAMP,
    icon::SUN,
];
const ANYTHING: [&str; 8] = [
    icon::MAP_TRIFOLD,
    icon::USER,
    icon::LIGHTBULB,
    icon::FILM_STRIP,
    icon::TREE,
    icon::CAMERA,
    icon::MUSIC_NOTES,
    icon::SUN,
];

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
pub(crate) fn show(ctx: &egui::Context, k: &Look, form: &mut ProjectForm, who: Mascot, free: bool) -> Choice {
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
        body(ui, k, rect, form, who, come, free)
    });
    match shown.inner {
        Choice::Wait if free && shown.should_close() => Choice::Cancel,
        choice => choice,
    }
}

fn body(ui: &mut Ui, k: &Look, rect: Rect, form: &mut ProjectForm, who: Mascot, come: f32, free: bool) -> Choice {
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

    let wide = (right - left - 2.0 * GAP) / 3.0;
    let cards = Rect::from_min_size(
        Pos2::new(left, rect.top() + 101.0),
        Vec2::new(wide, rect.height() - REST + CAPTION),
    );
    for n in 0..crate::templates::BUILT_IN.len() {
        let come = ease_out((come - 0.25 - 0.12 * n as f32) / 0.45);
        let aside = Vec2::new(n as f32 * (wide + GAP), 12.0 * (1.0 - come));
        let mut ui = ui.new_child(UiBuilder::new().max_rect(cards.translate(aside)));
        ui.multiply_opacity(come);
        start(&mut ui, k, form, n, who);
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

/// One of the three starts: a picture over its name and what it holds.
fn start(ui: &mut Ui, k: &Look, form: &mut ProjectForm, n: usize, who: Mascot) {
    let rect = ui.max_rect();
    let can = n != 0 || form.character;
    let sense = if can { Sense::click() } else { Sense::hover() };
    let resp = ui.interact(rect, ui.id().with(("start", n)), sense);
    if resp.clicked() {
        form.template = n;
    }
    let (hover, on) = answer(ui, resp.id, can && resp.hovered(), form.template == n);
    let picture = rect.with_max_y(rect.bottom() - CAPTION);
    let caption = rect.with_min_y(picture.bottom());
    let (up, down) = (
        CornerRadius {
            nw: 4,
            ne: 4,
            sw: 0,
            se: 0,
        },
        CornerRadius {
            nw: 0,
            ne: 0,
            sw: 4,
            se: 4,
        },
    );
    let (name, about) = match n {
        0 => {
            if let Some(texture) = brand::texture(ui, Art::ReadyScene) {
                let seen = texture.size_vec2();
                let mut uv = cover_uv(seen, picture.size());
                // She stands right of the picture's middle.
                uv = uv.translate(Vec2::new((1.0 - uv.width()) * 0.14, 0.0));
                uv = uv.scale_from_center(1.0 / (1.0 + 0.03 * hover));
                let light = Color32::from_gray(if can { 255 } else { 90 });
                ui.painter()
                    .add(RectShape::filled(picture, up, light).with_texture(texture.id(), uv));
            }
            let about = match (form.character, form.map) {
                (false, _) => "Needs Koikatsu or Starter Content",
                (true, false) => "Posed character, lights",
                (true, true) => "Map, posed character, lights",
            };
            ("Ready scene", about)
        }
        1 => {
            let color = brand::colors(who).1;
            stamp(ui, k, picture, 0.5, 1.25, icon::LIGHTBULB, &LIGHTS, color, hover);
            ("Only lights", "No map or character")
        }
        _ => {
            let blue = crate::home::BLUE;
            stamp(ui, k, picture, 0.5, 1.25, icon::FILE_DASHED, &ANYTHING, blue, hover);
            ("Empty", "Nothing in the scene")
        }
    };
    let p = ui.painter();
    let fill = Color32::from_rgb(0x2d, 0x2d, 0x2d);
    p.rect_filled(caption, down, mix(fill, k.t.control, hover));
    let x = rect.center().x;
    p.text(
        Pos2::new(x, caption.top() + 19.5),
        Align2::CENTER_CENTER,
        name,
        k.bold(14.5),
        if can { Color32::WHITE } else { QUIET },
    );
    let font = egui::FontId::new(12.5, k.font().family);
    p.text(
        Pos2::new(x, caption.top() + 38.5),
        Align2::CENTER_CENTER,
        about,
        font,
        QUIET,
    );
    let edge = mix(Color32::from_rgb(0x38, 0x38, 0x38), k.t.select, on);
    p.rect_stroke(rect, 4.0, Stroke::new(1.0 + on, edge), StrokeKind::Outside);
}

/// The templates of the user's own, in a menu that ends at `right`.
fn own_templates(ui: &mut Ui, k: &Look, right: Pos2, form: &mut ProjectForm, own: &[crate::templates::Template]) {
    let first = crate::templates::BUILT_IN.len();
    let chosen = form.template.checked_sub(first).and_then(|n| own.get(n));
    let rect = Rect::from_min_size(right - Vec2::new(200.0, 13.0), Vec2::new(200.0, 26.0));
    let shown = chosen.map_or("Own templates", |t| t.name.as_str());
    let resp = widgets::dropdown_field(ui, k, rect, ui.id().with("own templates"), shown);
    egui::Popup::menu(&resp).show(|ui| {
        for (n, template) in own.iter().enumerate() {
            let can = form.character || !template.wants_default_character();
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
