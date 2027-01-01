// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The controls, in the look of the editor's Properties.

use egui::{
    pos2, vec2, Align2, Color32, FontFamily, FontId, Id, Pos2, Rect, Response, Sense, Stroke, StrokeKind,
    TextureHandle, Ui, Vec2, WidgetInfo, WidgetType,
};
use egui_phosphor::regular as icon;
use std::sync::Arc;

// The editor's colours, from rk-studio's theme.
pub const INPUT: Color32 = Color32::from_rgb(0x0f, 0x0f, 0x0f);
pub const WELL: Color32 = Color32::from_rgb(0x15, 0x15, 0x15);
pub const MENU: Color32 = Color32::from_rgb(0x1c, 0x1c, 0x1c);
pub const PANEL: Color32 = Color32::from_rgb(0x24, 0x24, 0x24);
pub const HEADER: Color32 = Color32::from_rgb(0x2f, 0x2f, 0x2f);
pub const CONTROL: Color32 = Color32::from_rgb(0x38, 0x38, 0x38);
pub const HOVER: Color32 = Color32::from_rgb(0x57, 0x57, 0x57);
pub const BORDER: Color32 = Color32::from_rgb(0x3a, 0x3a, 0x3a);
pub const LINE: Color32 = Color32::from_rgb(0x1b, 0x1b, 0x1b);
pub const DIVIDER: Color32 = Color32::from_rgb(0x0b, 0x0b, 0x0b);
pub const TEXT: Color32 = Color32::from_rgb(0xc8, 0xc8, 0xc8);
pub const BRIGHT: Color32 = Color32::from_rgb(0xf2, 0xf2, 0xf2);
pub const DIM: Color32 = Color32::from_rgb(0x8c, 0x8c, 0x8c);
pub const OFF: Color32 = Color32::from_rgb(0x6c, 0x6c, 0x6c);
pub const SELECT: Color32 = Color32::from_rgb(0x00, 0x70, 0xe0);
pub const SELECT_BRIGHT: Color32 = Color32::from_rgb(0x4c, 0xa2, 0xff);
pub const PLAY: Color32 = Color32::from_rgb(0x5f, 0xc2, 0x4a);
pub const STOP: Color32 = Color32::from_rgb(0xdc, 0x48, 0x40);

const SEMIBOLD: &str = "semibold";
const ICONS: &str = "phosphor";

pub fn font(size: f32) -> FontId {
    FontId::proportional(size)
}

pub fn bold(size: f32) -> FontId {
    FontId::new(size, FontFamily::Name(SEMIBOLD.into()))
}

pub fn icons(size: f32) -> FontId {
    FontId::new(size, FontFamily::Name(ICONS.into()))
}

pub fn fonts() -> egui::FontDefinitions {
    let mut fonts = egui::FontDefinitions::default();
    let mut add = |name: &str, bytes: &'static [u8]| {
        fonts
            .font_data
            .insert(name.to_owned(), Arc::new(egui::FontData::from_static(bytes)));
    };
    add(
        "interface",
        include_bytes!("../../rk-studio/assets/fonts/OpenSans-Regular.ttf"),
    );
    add(
        "interface-semibold",
        include_bytes!("../../rk-studio/assets/fonts/OpenSans-SemiBold.ttf"),
    );
    fonts
        .font_data
        .insert(ICONS.into(), Arc::new(egui_phosphor::Variant::Regular.font_data()));
    let fallback = fonts.families[&FontFamily::Proportional].clone();
    let before = |name: &str| {
        std::iter::once(name.to_owned())
            .chain(fallback.iter().cloned())
            .collect()
    };
    fonts.families.insert(FontFamily::Proportional, before("interface"));
    fonts
        .families
        .insert(FontFamily::Name(SEMIBOLD.into()), before("interface-semibold"));
    fonts
        .families
        .insert(FontFamily::Name(ICONS.into()), vec![ICONS.into()]);
    fonts
}

pub fn style(ctx: &egui::Context) {
    ctx.set_fonts(fonts());
    let mut v = egui::Visuals::dark();
    v.override_text_color = Some(TEXT);
    v.panel_fill = PANEL;
    v.window_fill = MENU;
    v.extreme_bg_color = INPUT;
    v.window_stroke = Stroke::new(1.0, BORDER);
    v.menu_corner_radius = egui::CornerRadius::same(2);
    v.popup_shadow = egui::Shadow::NONE;
    v.selection.bg_fill = SELECT;
    v.selection.stroke = Stroke::new(1.0, BRIGHT);
    ctx.set_visuals(v);
    ctx.all_styles_mut(|s| {
        s.spacing.item_spacing = Vec2::ZERO;
        s.spacing.scroll = egui::style::ScrollStyle::floating();
        s.spacing.scroll.bar_width = 9.0;
        s.spacing.scroll.floating_width = 9.0;
        s.spacing.scroll.bar_outer_margin = 3.0;
        s.spacing.scroll.dormant_handle_opacity = 0.6;
        s.spacing.scroll.fade.strength = 0.0;
        s.interaction.selectable_labels = false;
    });
}

pub fn at(x: f32, y: f32, w: f32, h: f32) -> Rect {
    Rect::from_min_size(pos2(x, y), vec2(w, h))
}

pub fn mix(a: Color32, b: Color32, t: f32) -> Color32 {
    a.lerp_to_gamma(b, t)
}

/// Text on one line, with `pos` at its left, middle or right by `align`.
pub fn text(ui: &Ui, pos: Pos2, align: Align2, text: impl ToString, font: FontId, color: Color32) -> Rect {
    ui.painter().text(pos, align, text, font, color)
}

/// Text that breaks at `width`; gives where it ends.
pub fn paragraph(ui: &Ui, pos: Pos2, width: f32, text: &str, size: f32, line: f32, color: Color32) -> f32 {
    let galley = ui.painter().layout_job(job(text, font(size), line, color, width));
    let end = pos.y + galley.size().y;
    ui.painter().galley(pos, galley, color);
    end
}

pub fn job(text: &str, font: FontId, line: f32, color: Color32, width: f32) -> egui::text::LayoutJob {
    let mut job = egui::text::LayoutJob::default();
    job.wrap.max_width = width;
    job.append(
        text,
        0.0,
        egui::TextFormat {
            font_id: font,
            color,
            line_height: Some(line),
            valign: egui::Align::Center,
            ..Default::default()
        },
    );
    job
}

pub fn picture(ui: &Ui, texture: &TextureHandle, rect: Rect) {
    let uv = Rect::from_min_max(Pos2::ZERO, pos2(1.0, 1.0));
    ui.painter().image(texture.id(), rect, uv, Color32::WHITE);
}

/// A place that takes clicks, the space bar and Enter.
pub fn clickable(ui: &Ui, rect: Rect, name: &str, kind: WidgetType, enabled: bool, on: Option<bool>) -> Response {
    let sense = if enabled { Sense::click() } else { Sense::hover() };
    let resp = ui.interact(rect, Id::new(("setup", name)), sense);
    resp.widget_info(|| match on {
        Some(on) => WidgetInfo::selected(kind, enabled, on, name),
        None => WidgetInfo::labeled(kind, enabled, name),
    });
    if resp.has_focus() {
        ui.painter().rect_stroke(
            rect.expand(2.0),
            4.0,
            Stroke::new(1.0, SELECT_BRIGHT),
            StrokeKind::Outside,
        );
    }
    resp
}

fn eased(ui: &Ui, resp: &Response, what: &str, on: bool) -> f32 {
    ui.ctx().animate_bool_with_time(resp.id.with(what), on, 0.12)
}

pub fn button(ui: &Ui, rect: Rect, name: &str, primary: bool, enabled: bool) -> Response {
    let resp = clickable(ui, rect, name, WidgetType::Button, enabled, None);
    let hot = eased(ui, &resp, "hot", enabled && resp.hovered());
    let live = eased(ui, &resp, "live", enabled);
    let (fill, color) = if primary {
        (mix(SELECT, SELECT_BRIGHT, hot * 0.35), Color32::WHITE)
    } else {
        (mix(CONTROL, HOVER, hot * 0.6), mix(TEXT, BRIGHT, hot))
    };
    let off = Color32::from_rgb(0x2c, 0x2c, 0x2c);
    ui.painter().rect_filled(rect, 3.0, mix(off, fill, live));
    let size = if rect.height() > 40.0 { 15.0 } else { 14.0 };
    text(
        ui,
        rect.center(),
        Align2::CENTER_CENTER,
        name,
        font(size),
        mix(OFF, color, live),
    );
    resp
}

/// A button that shows a picture before its name.
pub fn picture_button(ui: &Ui, rect: Rect, name: &str, picture_: &TextureHandle) -> Response {
    let resp = clickable(ui, rect, name, WidgetType::Button, true, None);
    let hot = eased(ui, &resp, "hot", resp.hovered());
    ui.painter().rect_filled(rect, 3.0, mix(CONTROL, HOVER, hot * 0.6));
    let galley = ui
        .painter()
        .layout_no_wrap(name.to_owned(), font(14.0), mix(TEXT, BRIGHT, hot));
    let mark = crate::art::size(picture_);
    let left = rect.center().x - (mark.x + 8.0 + galley.size().x) / 2.0;
    picture(
        ui,
        picture_,
        Rect::from_min_size(pos2(left, rect.center().y - mark.y / 2.0), mark),
    );
    let y = rect.center().y - galley.size().y / 2.0;
    ui.painter().galley(pos2(left + mark.x + 8.0, y), galley, TEXT);
    resp
}

/// A small square button with a symbol.
pub fn symbol_button(ui: &Ui, rect: Rect, name: &str, symbol: &str, enabled: bool) -> Response {
    let resp = clickable(ui, rect, name, WidgetType::Button, enabled, None);
    let hot = eased(ui, &resp, "hot", enabled && resp.hovered());
    ui.painter().rect_filled(rect, 3.0, mix(CONTROL, HOVER, hot * 0.6));
    let color = if enabled { mix(TEXT, BRIGHT, hot) } else { OFF };
    text(ui, rect.center(), Align2::CENTER_CENTER, symbol, icons(14.0), color);
    resp
}

pub fn link(ui: &Ui, pos: Pos2, name: &str, size: f32) -> Response {
    let galley = ui.painter().layout_no_wrap(name.to_owned(), font(size), SELECT_BRIGHT);
    let rect = Rect::from_min_size(pos2(pos.x, pos.y - galley.size().y / 2.0), galley.size());
    let resp = clickable(ui, rect, name, WidgetType::Link, true, None).on_hover_cursor(egui::CursorIcon::PointingHand);
    if resp.hovered() {
        ui.painter()
            .hline(rect.x_range(), rect.bottom() - 2.0, Stroke::new(1.0, SELECT_BRIGHT));
    }
    ui.painter().galley(rect.min, galley, SELECT_BRIGHT);
    resp
}

/// How a check box stands.
#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Tick {
    Free,
    /// Always on.
    Fixed,
    /// Not yet to be ticked.
    Waiting,
}

/// A check box with its text, `y` at its middle. A click on the text
/// counts too.
pub fn check(ui: &Ui, x: f32, y: f32, on: &mut bool, name: &str, tick: Tick) -> Response {
    let color = if tick == Tick::Waiting { OFF } else { TEXT };
    let galley = ui.painter().layout_no_wrap(name.to_owned(), font(14.0), color);
    let rect = at(x, y - 13.0, 26.0 + galley.size().x, 26.0);
    let resp = clickable(ui, rect, name, WidgetType::Checkbox, tick == Tick::Free, Some(*on));
    if resp.clicked() {
        *on = !*on;
    }
    let shown = eased(ui, &resp, "on", *on);
    let (fill, edge) = match tick {
        Tick::Fixed => (HOVER, HOVER),
        _ => (SELECT, SELECT),
    };
    let rest = if tick == Tick::Waiting {
        BORDER
    } else {
        Color32::from_rgb(0x5c, 0x5c, 0x5c)
    };
    let square = at(x, y - 8.0, 16.0, 16.0);
    ui.painter().rect(
        square,
        2.0,
        mix(INPUT, fill, shown),
        Stroke::new(1.0, mix(rest, edge, shown)),
        StrokeKind::Inside,
    );
    let c = square.center();
    let mark = Color32::WHITE.gamma_multiply(shown);
    ui.painter().line(
        vec![c + vec2(-3.9, 0.2), c + vec2(-1.1, 3.0), c + vec2(3.9, -3.0)],
        Stroke::new(2.0, mark),
    );
    let at = pos2(x + 26.0, y - galley.size().y / 2.0);
    ui.painter().galley(at, galley, color);
    resp
}

pub fn radio(ui: &Ui, x: f32, y: f32, on: bool, name: &str) -> bool {
    let galley = ui.painter().layout_no_wrap(name.to_owned(), font(14.0), TEXT);
    let rect = at(x, y - 13.0, 27.0 + galley.size().x, 26.0);
    let resp = clickable(ui, rect, name, WidgetType::RadioButton, true, Some(on));
    let shown = eased(ui, &resp, "on", on);
    let c = pos2(x + 8.5, y);
    ui.painter()
        .circle(c, 8.0, INPUT, Stroke::new(1.0, Color32::from_rgb(0x6a, 0x6a, 0x6a)));
    ui.painter().circle_filled(c, 4.5 * shown, SELECT_BRIGHT);
    ui.painter()
        .galley(pos2(x + 27.0, y - galley.size().y / 2.0), galley, TEXT);
    resp.clicked()
}

/// A picture to choose, with a blue frame when it is the chosen one and dimmed when it is not.
pub fn tile(ui: &Ui, rect: Rect, name: &str, on: bool, draw: impl FnOnce(&Ui)) -> bool {
    let resp = clickable(ui, rect, name, WidgetType::RadioButton, true, Some(on));
    let shown = eased(ui, &resp, "on", on);
    let hot = eased(ui, &resp, "hot", resp.hovered());
    ui.painter().rect_filled(rect, 3.0, mix(WELL, HEADER, hot));
    draw(ui);
    let dim = (1.0 - shown) * (1.0 - 0.7 * hot);
    ui.painter().rect_filled(rect, 3.0, PANEL.gamma_multiply(0.3 * dim));
    if shown > 0.0 {
        ui.painter().rect_stroke(
            rect,
            3.0,
            Stroke::new(2.0, SELECT.gamma_multiply(shown)),
            StrokeKind::Outside,
        );
    }
    resp.clicked()
}

/// A field for a folder, with the button that opens the folder dialog.
pub fn folder(ui: &mut Ui, rect: Rect, name: &str, path: &mut String) -> bool {
    let field = Rect::from_min_max(rect.min, pos2(rect.right() - 31.0, rect.bottom()));
    ui.painter()
        .rect(field, 3.0, INPUT, Stroke::new(1.0, BORDER), StrokeKind::Inside);
    let edit = egui::TextEdit::singleline(path)
        .id(Id::new(("setup", name)))
        .font(font(14.0))
        .text_color(TEXT)
        .frame(egui::Frame::NONE)
        .margin(egui::Margin::ZERO)
        .vertical_align(egui::Align::Center);
    ui.put(field.shrink2(vec2(8.0, 0.0)), edit);
    let browse = at(rect.right() - 26.0, rect.top(), 26.0, rect.height());
    symbol_button(ui, browse, &format!("{name}, choose"), icon::FOLDER_OPEN, true).clicked()
}

/// A value on a line, with its number in a field behind it.
pub fn slider(
    ui: &Ui,
    pos: Pos2,
    name: &str,
    value: &mut f32,
    range: [f32; 2],
    step: f32,
    shown: impl Fn(f32) -> String,
) {
    let line = at(pos.x, pos.y - 2.0, 246.0, 4.0);
    let resp = ui.interact(
        line.expand2(vec2(4.0, 9.0)),
        Id::new(("setup", name)),
        Sense::click_and_drag(),
    );
    if let Some(p) = resp.interact_pointer_pos() {
        let t = ((p.x - line.left()) / line.width()).clamp(0.0, 1.0);
        *value = ((range[0] + (range[1] - range[0]) * t) / step).round() * step;
    }
    if resp.has_focus() {
        let press = |key| ui.input(|i| i.num_presses(key)) as f32;
        *value += step * (press(egui::Key::ArrowRight) - press(egui::Key::ArrowLeft));
        *value = value.clamp(range[0], range[1]);
    }
    resp.widget_info(|| WidgetInfo::slider(true, *value as f64, name));
    let t = (*value - range[0]) / (range[1] - range[0]);
    let x = line.left() + line.width() * t;
    ui.painter().rect_filled(line, 2.0, INPUT);
    ui.painter()
        .rect_filled(line.with_max_x(x), 2.0, Color32::from_rgb(0x6a, 0x6a, 0x6a));
    let hot = eased(ui, &resp, "hot", resp.hovered() || resp.dragged() || resp.has_focus());
    ui.painter()
        .rect_filled(at(x - 3.5, pos.y - 8.0, 7.0, 16.0), 2.0, mix(TEXT, Color32::WHITE, hot));
    let field = at(line.right() + 14.0, pos.y - 12.0, 60.0, 24.0);
    ui.painter()
        .rect(field, 3.0, INPUT, Stroke::new(1.0, BORDER), StrokeKind::Inside);
    text(
        ui,
        field.left_center() + vec2(8.0, 0.0),
        Align2::LEFT_CENTER,
        shown(*value),
        font(14.0),
        TEXT,
    );
}

pub fn dropdown(ui: &Ui, rect: Rect, name: &str, value: &mut usize, names: &[&str]) {
    let resp = clickable(ui, rect, name, WidgetType::ComboBox, true, None);
    let hot = eased(ui, &resp, "hot", resp.hovered());
    ui.painter().rect_filled(rect, 3.0, mix(CONTROL, HOVER, hot * 0.6));
    text(
        ui,
        rect.left_center() + vec2(9.0, 0.0),
        Align2::LEFT_CENTER,
        names[*value],
        font(14.0),
        TEXT,
    );
    text(
        ui,
        rect.right_center() - vec2(9.0, 0.0),
        Align2::RIGHT_CENTER,
        icon::CARET_DOWN,
        icons(14.0),
        DIM,
    );
    egui::Popup::menu(&resp).width(rect.width()).show(|ui| {
        for (n, name) in names.iter().enumerate() {
            let (row, resp) = ui.allocate_exact_size(vec2(rect.width() - 12.0, 24.0), Sense::click());
            resp.widget_info(|| WidgetInfo::labeled(WidgetType::Button, true, *name));
            if n == *value || resp.hovered() {
                let fill = if n == *value { SELECT } else { HEADER };
                ui.painter().rect_filled(row, 2.0, fill);
            }
            text(
                ui,
                row.left_center() + vec2(8.0, 0.0),
                Align2::LEFT_CENTER,
                name,
                font(14.0),
                BRIGHT,
            );
            if resp.clicked() {
                *value = n;
            }
        }
    });
}

/// The header of a group of rows.
pub fn group(ui: &Ui, rect: Rect, name: &str, note: &str) {
    ui.painter().rect_filled(rect, 0.0, HEADER);
    ui.painter()
        .hline(rect.x_range(), rect.bottom() - 0.5, Stroke::new(1.0, LINE));
    let left = rect.left_center();
    text(
        ui,
        left + vec2(9.0, 0.0),
        Align2::LEFT_CENTER,
        icon::CARET_DOWN,
        icons(14.0),
        DIM,
    );
    text(
        ui,
        left + vec2(28.0, 0.0),
        Align2::LEFT_CENTER,
        name,
        bold(14.0),
        BRIGHT,
    );
    text(
        ui,
        rect.right_center() - vec2(12.0, 0.0),
        Align2::RIGHT_CENTER,
        note,
        font(13.0),
        DIM,
    );
}

/// The lines of a row: below it, and between its name and its value.
pub fn row(ui: &Ui, rect: Rect, split: f32) {
    let line = Stroke::new(1.0, LINE);
    ui.painter().hline(rect.x_range(), rect.bottom() - 0.5, line);
    ui.painter().vline(rect.left() + split - 0.5, rect.y_range(), line);
}

/// A text in the simple Markdown of the license: headings, paragraphs and
/// links, of which the names are shown.
pub fn document(ui: &mut Ui, text: &str, size: f32, line: f32, gap: f32) {
    let width = ui.available_width();
    for part in text.lines().map(str::trim).filter(|l| !l.is_empty()) {
        let heading = part.starts_with('#');
        let plain = plain(part);
        let (font, color) = if heading {
            (bold(size), BRIGHT)
        } else {
            (font(size), TEXT)
        };
        ui.label(job(&plain, font, line, color, width));
        if !heading {
            ui.add_space(gap);
        }
    }
}

fn plain(line: &str) -> String {
    let line = line.trim_start_matches('#').trim().trim_matches(['<', '>']);
    let mut out = String::new();
    let mut rest = line;
    while let Some((before, name, after)) = link_in(rest) {
        out += before;
        out += name;
        rest = after;
    }
    out += rest;
    let words: Vec<&str> = out.split_whitespace().collect();
    words.join(" ").replace(['*', '`'], "")
}

/// The first `[name](address)` of a line: what is before it, its name and
/// what is after it.
fn link_in(line: &str) -> Option<(&str, &str, &str)> {
    let middle = line.find("](")?;
    let open = line[..middle].rfind('[')?;
    let close = middle + line[middle..].find(')')?;
    Some((&line[..open], &line[open + 1..middle], &line[close + 1..]))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_text_loses_its_markdown() {
        assert_eq!(plain("## Copyright License"), "Copyright License");
        assert_eq!(plain("<https://example.org>"), "https://example.org");
        assert_eq!(
            plain("According to [Distribution License](#distribution-license) and **[New Works](#new)**."),
            "According to Distribution License and New Works."
        );
    }
}
