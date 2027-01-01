// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The home page of the launcher: the logo and the mascot over two boxes,
//! the last project with its scenes and the newest posts.

use crate::brand::{self, Art};
use crate::landing::post_picture;
use crate::pages::{GROUND, QUIET};
use crate::project::{ScenePlace, SceneSummary};
use crate::selector::{self, answer, line, mix, Act, Arrive, Entry, Sample, Selector, Tab};
use crate::settings::Mascot;
use crate::state::Look;
use crate::widgets::{eased, eased_on, glyph, hair_h, text_width};
use egui::epaint::{RectShape, TextShape};
use egui::{Align2, Color32, CornerRadius, Pos2, Rect, Sense, Stroke, StrokeKind, TextureHandle, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_packages::news::Language;

const RULE: Color32 = Color32::from_rgb(0x2b, 0x2b, 0x2b);
pub(crate) const BLUE: Color32 = Color32::from_rgb(0x4f, 0x8f, 0xd0);
const TITLE: f32 = 13.0;
const SMALL: f32 = 11.5;

pub(crate) const REPOSITORY: &str = "https://github.com/Mihnea8848/renkatsu";
const SUPPORT: &str = "https://ko-fi.com/mihnea8848";
/// The two links, with the space around them.
const LINKS: f32 = 98.0;

/// The page. `width` is the window's, side column included, and `now` the
/// time in seconds since 1970.
pub fn page(ui: &mut Ui, k: &Look, main: Rect, width: f32, sel: &mut Selector, now: u64, who: Mascot) -> Option<Act> {
    let ctx = ui.ctx().clone();
    let id = ui.id();
    brand::backdrop(ui, main, who, drift(ui, main));
    let pad = if width >= 1000.0 { 28.0 } else { 20.0 };
    let pad = eased(&ctx, id.with("pad"), pad, STEP);
    let area = main.shrink2(Vec2::new(pad, 0.0)).with_max_y(main.bottom() - pad);
    let head = (main.height() * 0.39).clamp(190.0, 400.0).round();
    let news_width = (area.width() * 0.402).clamp(286.0, 420.0).round();
    let work = area
        .with_min_y(area.top() + head)
        .with_max_x(area.right() - news_width - 16.0);
    let mut news = area.with_min_y(area.top() + head).with_min_x(area.right() - news_width);
    let some = eased_on(&ctx, id.with("news"), !sel.news.is_empty(), STEP);
    news.min.y = egui::lerp(news.bottom() - LINKS - 8.0..=news.top(), some);

    let logo = Art::Logo(who);
    let tall = brand::tall(ui, logo);
    let wide = work.width().min((head - 50.0) / tall).min(780.0);
    let middle = Pos2::new(work.center().x, main.top() + head / 2.0);
    let full = ui.opacity();
    let come = sel.opening(&ctx, 0.0, 0.2);
    ui.multiply_opacity(come);
    let size = Vec2::new(wide, wide * tall) * (0.94 + 0.06 * come);
    brand::whole(ui, Rect::from_center_size(middle, size), logo);
    ui.set_opacity(full);

    let come = sel.opening(&ctx, 0.04, 0.26);
    let below = Vec2::new(0.0, 12.0 * (1.0 - come));
    let edge = news.top() + below.y;
    let clip = ui.clip_rect();
    ui.set_clip_rect(clip.with_max_y(clip.bottom().min(edge + 4.0)));
    let place = main.with_max_y(area.top() + head);
    let hopped = mascot(ui, sel, who, place, news.center().x);
    ui.set_clip_rect(clip);

    ui.multiply_opacity(come);
    let (work, news) = (work.translate(below), news.translate(below));
    for rect in [work, news] {
        ui.painter().rect_filled(rect, 5.0, GROUND);
    }
    let act = projects(ui, k, work, sel, now, who);
    let act = act.or(newest(ui, k, news, sel, now, who));
    ui.set_opacity(full);
    hopped.or(act)
}

/// How long what changes in steps takes as the window is resized.
const STEP: f32 = 0.2;

/// How far the symbols behind the page are off their place: a little
/// against the pointer.
fn drift(ui: &Ui, main: Rect) -> Vec2 {
    let ctx = ui.ctx();
    if selector::secs(ctx, STEP) <= 0.0 {
        return Vec2::ZERO;
    }
    let pointer = ctx.pointer_latest_pos().map_or(Vec2::ZERO, |at| {
        let off = (at - main.center()) / main.size();
        off.clamp(Vec2::splat(-0.5), Vec2::splat(0.5)) * -14.0
    });
    let id = ui.id().with("drift");
    Vec2::new(
        eased(ctx, id.with("x"), pointer.x, 0.5),
        eased(ctx, id.with("y"), pointer.y, 0.5),
    )
}

/// Where a hop is `age` seconds after the click: how far up, as a share of
/// the mascot's place, how tall she is drawn, and whether she has the next
/// pose yet. `None` once she has landed.
fn hop(age: f32) -> Option<(f32, f32, bool)> {
    const CROUCH: f32 = 0.06;
    const RISE: f32 = 0.11;
    const FALL: f32 = 0.12;
    const SETTLE: f32 = 0.09;
    let out = |x: f32| 1.0 - (1.0 - x) * (1.0 - x);
    let mut t = age;
    if t < CROUCH {
        let x = out(t / CROUCH);
        return Some((-0.06 * x, 1.0 - 0.03 * x, false));
    }
    t -= CROUCH;
    if t < RISE {
        let x = out(t / RISE);
        return Some((egui::lerp(-0.06..=0.042, x), egui::lerp(0.97..=1.006, x), true));
    }
    t -= RISE;
    if t < FALL {
        let x = 1.0 - (t / FALL).powi(2);
        return Some((0.042 * x, 1.0 + 0.006 * x, true));
    }
    t -= FALL;
    let x = (std::f32::consts::PI * t / SETTLE).sin();
    (t < SETTLE).then_some((-0.012 * x, 1.0 - 0.012 * x, true))
}

/// The mascot, standing behind the box at the bottom of `place` around
/// `x`. She rises as the window opens, and hops into another pose when she
/// is clicked.
fn mascot(ui: &mut Ui, sel: &mut Selector, who: Mascot, place: Rect, x: f32) -> Option<Act> {
    let ctx = ui.ctx().clone();
    let moving = selector::secs(&ctx, 1.0) > 0.0;
    let state = sel.hop.filter(|_| moving).map(|(old, age)| (old, hop(age)));
    let (up, tall, pose) = match state {
        Some((old, Some((up, tall, changed)))) => {
            ctx.request_repaint();
            (up, tall, if changed { sel.pose } else { old })
        }
        _ => {
            sel.hop = None;
            (0.0, 1.0, sel.pose)
        }
    };
    let art = Art::Mascot(who, pose);
    let space = place.height() - 12.0;
    // An eighth of her is below the box's edge, for the hop to show.
    let height = space * 1.125;
    let wide = height / brand::tall(ui, art);
    let middle = x.min(place.right() - wide / 2.0 - 8.0);
    let size = Vec2::new(wide / tall.sqrt(), height * tall);
    let hidden = 1.1 * space * (1.0 - sel.opening(&ctx, 0.14, 0.38));
    let top = place.bottom() - space * tall - up * space + hidden;
    let rect = Rect::from_min_size(Pos2::new(middle - size.x / 2.0, top), size);
    brand::whole(ui, rect, art);

    let resp = ui.interact(rect.with_max_y(place.bottom()), ui.id().with("mascot"), Sense::click());
    let over = resp
        .hover_pos()
        .is_some_and(|at| brand::covers(ui, art, (at - rect.min) / rect.size()));
    if !over {
        return None;
    }
    ctx.set_cursor_icon(egui::CursorIcon::PointingHand);
    // Decoded now, so that the hop does not wait for it.
    brand::texture(ui, Art::Mascot(who, sel.next_pose));
    if !resp.clicked() {
        return None;
    }
    sel.hop = Some((sel.pose, 0.0));
    sel.new_pose();
    ctx.request_repaint();
    Some(Act::Chirp)
}

/// The box of the projects from its top: the last project, its cards, and
/// the rows under them.
struct Shares {
    card: Vec2,
    gap: f32,
    rows: usize,
    /// The height all rows have together.
    rest: f32,
    /// The box is so low that a row has one line of text.
    low: bool,
}

impl Shares {
    /// The heights of a row and of its picture with `rows` of them.
    fn row(&self, rows: f32) -> (f32, f32) {
        let row = (self.rest / rows).min(74.0);
        (row, if self.low { 28.0 } else { (row - 12.0).min(56.0).round() })
    }
}

const HEAD: f32 = 66.0;
const LIST_HEAD: f32 = 42.0;
const SIDES: f32 = 14.0;

fn shares(size: Vec2, others: bool) -> Shares {
    let gap = if size.x > 620.0 { 12.0 } else { 10.0 };
    let width = (size.x - 2.0 * SIDES - 2.0 * gap) / 3.0;
    let least = if size.y > 330.0 { 112.0 } else { 58.0 };
    let height = (width * 0.98)
        .min(size.y * 0.4)
        .round()
        .min(size.y - HEAD - LIST_HEAD - 16.0 - least);
    let rest = size.y - HEAD - height - 12.0 - LIST_HEAD - 4.0;
    let low = size.y < 330.0 && !others;
    Shares {
        card: Vec2::new(width, height),
        gap,
        rows: if low { 2 } else { (rest / 56.0).max(1.0) as usize },
        rest,
        low,
    }
}

fn projects(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, now: u64, who: Mascot) -> Option<Act> {
    let mut entries: Vec<Entry> = sel.entries.iter().filter(|e| !e.missing).cloned().collect();
    let others = entries.split_off(entries.len().min(1));
    let shares = shares(area.size(), !others.is_empty());
    let inner = area.shrink2(Vec2::new(SIDES, 0.0));
    let mut act = None;
    let mut top = area.top();
    let sample = sel.sample.take().filter(|_| entries.is_empty());
    if let Some(root) = entries.first().map(|e| Some(&e.root)).or(sample.as_ref().map(|_| None)) {
        let head = inner.with_max_y(top + HEAD);
        act = match (entries.first(), &sample) {
            (Some(entry), _) => last_project(ui, k, head, sel, entry, now),
            (None, Some(sample)) => sample_head(ui, k, head, sel, sample),
            (None, None) => None,
        };
        let first = Rect::from_min_size(Pos2::new(inner.left(), top + HEAD), shares.card);
        let last = sample.as_ref().map_or_else(|| sel.scenes.clone(), |s| s.scenes.clone());
        // A project without a saved scene has two things to do, which share
        // the width.
        let q = (shares.card.y / 131.0).clamp(1.0, 1.4);
        let count = if last.is_empty() { 2 } else { 3 };
        let wide = (inner.width() + shares.gap) / count as f32 - shares.gap;
        let cards = (0..count).map(|n| {
            let aside = Vec2::new(n as f32 * (wide + shares.gap), 0.0);
            Rect::from_min_size(first.min + aside, Vec2::new(wide, first.height()))
        });
        let picture = sample.as_ref().map(|s| sample_picture(ui, sel, s, wide));
        let arrive = scenes(ui, k, cards, q, sel, &last, picture.flatten(), now, who);
        act = act.or(arrive.and_then(|arrive| match (root, &sample) {
            (Some(root), _) => Some(Act::Open(root.clone(), arrive)),
            (None, Some(sample)) => open_sample(sel, sample, arrive),
            (None, None) => None,
        }));
        // The last project opens at its last scene, the first card.
        if sel.grow.is_none() && !last.is_empty() && act.is_some() {
            sel.grow = Some(Rect::from_min_size(first.min, Vec2::new(wide, first.height())));
        }
        top = first.bottom() + 12.0;
        hair_h(ui.painter(), inner.left(), inner.right(), top, RULE);
    }

    let title = if others.is_empty() {
        "Get started"
    } else {
        "Other projects"
    };
    let y = top + LIST_HEAD / 2.0 + 0.5;
    let at = Pos2::new(inner.left(), y);
    ui.painter()
        .text(at, Align2::LEFT_CENTER, title, k.bold(TITLE), k.t.text_bright);
    let end = Pos2::new(inner.right(), y);
    if !others.is_empty() {
        if more(ui, k, end, "All projects") {
            sel.show_tab(Tab::Recent);
        }
    } else if shares.rows < 3 && more(ui, k, end, "Import project") {
        act = Some(Act::Import);
    }
    let rows = others.iter().map(Row::Project);
    let rows = rows.chain([Row::Create, Row::Starter, Row::Import]);
    // While a row comes or goes the others make room for it.
    let count = eased(ui.ctx(), ui.id().with("rows"), shares.rows as f32, STEP);
    let (row_height, tile) = shares.row(count);
    let (clip, full) = (ui.clip_rect(), ui.opacity());
    ui.set_clip_rect(clip.intersect(area));
    for (n, row) in rows.take(count.ceil() as usize).enumerate() {
        let at = Pos2::new(inner.left(), top + LIST_HEAD + n as f32 * row_height);
        let rect = Rect::from_min_size(at, Vec2::new(inner.width(), row_height));
        ui.set_opacity(full * (count - n as f32).min(1.0));
        if n > 0 {
            let rule = Color32::from_rgb(0x26, 0x26, 0x26);
            hair_h(ui.painter(), rect.left(), rect.right(), rect.top(), rule);
        }
        act = act.or(list_row(ui, k, rect, tile, sel, row, now));
    }
    ui.set_clip_rect(clip);
    ui.set_opacity(full);
    if sample.is_some() {
        sel.sample = sample;
    }
    act
}

/// The picture of the sample: its own, else the one Renkatsu has of its
/// ready scene.
pub(crate) fn sample_picture(ui: &Ui, sel: &mut Selector, sample: &Sample, across: f32) -> Option<TextureHandle> {
    match sample.picture() {
        Some(file) => sel.thumb(ui.ctx(), &file, across),
        None => brand::texture(ui, Art::ReadyScene),
    }
}

/// Makes the sample, or shows where to get what it lacks.
pub(crate) fn open_sample(sel: &mut Selector, sample: &Sample, arrive: Arrive) -> Option<Act> {
    if sample.ready {
        return Some(Act::Sample(arrive));
    }
    sel.show_tab(Tab::Content);
    None
}

fn sample_head(ui: &mut Ui, k: &Look, rect: Rect, sel: &mut Selector, sample: &Sample) -> Option<Act> {
    let picture = sample_picture(ui, sel, sample, 2.0 * ICON);
    let text = if sample.ready { "Open sample" } else { "Get content" };
    let clicked = head(ui, k, rect, picture, sample.name(), &sample.about, text);
    clicked.then(|| open_sample(sel, sample, Arrive::Last)).flatten()
}

/// The last project's name, what it holds, and the button that opens it.
fn last_project(ui: &mut Ui, k: &Look, rect: Rect, sel: &mut Selector, entry: &Entry, now: u64) -> Option<Act> {
    let mut act = None;
    let resp = ui.interact(
        rect.with_max_x(rect.right() - BUTTON.x - 8.0),
        ui.id().with("last project"),
        Sense::click(),
    );
    selector::entry_menu(&resp, entry, &mut act);
    let picture = entry.icon.as_ref().or(entry.picture.as_ref());
    let picture = picture.and_then(|file| sel.thumb(ui.ctx(), file, 2.0 * ICON));
    let mut about = selector::contents(entry.scenes, entry.characters);
    if entry.opened > 0 {
        let ago = selector::ago(now, entry.opened);
        about = format!("{about}, {}", ago.replace("Just", "just").replace("Yest", "yest"));
    }
    if head(ui, k, rect, picture, &entry.name, &about, "Continue") {
        act = Some(Act::Open(entry.root.clone(), Arrive::Last));
    }
    act
}

const BUTTON: Vec2 = Vec2::new(108.0, 34.0);
/// The square picture beside a project's name; a wide one shows its middle.
const ICON: f32 = 42.0;

/// The top of the box: a project's picture, its name, a line about it, and
/// the button that opens it. Returns whether that was clicked.
fn head(
    ui: &mut Ui,
    k: &Look,
    rect: Rect,
    texture: Option<TextureHandle>,
    name: &str,
    about: &str,
    text: &str,
) -> bool {
    let y = rect.center().y;
    let button = Rect::from_min_size(Pos2::new(rect.right() - BUTTON.x, y - BUTTON.y / 2.0), BUTTON);
    let picture = Rect::from_min_size(Pos2::new(rect.left(), y - ICON / 2.0), Vec2::splat(ICON));
    match texture {
        Some(texture) => {
            let uv = selector::cover_uv(texture.size_vec2(), picture.size());
            ui.painter()
                .add(RectShape::filled(picture, 5.0, Color32::WHITE).with_texture(texture.id(), uv));
        }
        None => {
            ui.painter().rect_filled(picture, 5.0, RULE);
            glyph(ui.painter(), k, picture.center(), icon::CUBE, 20.0, QUIET);
        }
    }
    let left = picture.right() + 12.0;
    let room = button.left() - 12.0 - left;
    line(ui, Pos2::new(left, y - 9.5), room, name, k.bold(17.0), k.t.text_bright);
    line(ui, Pos2::new(left, y + 9.5), room, about, small(k), QUIET);

    let resp = ui.interact(button, ui.id().with("continue"), Sense::click());
    let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
    let p = ui.painter();
    p.rect_filled(button, 3.0, mix(k.t.select, k.t.select_bright, hover));
    p.text(
        button.center(),
        Align2::CENTER_CENTER,
        text,
        k.bold(TITLE),
        Color32::WHITE,
    );
    resp.clicked()
}

fn small(k: &Look) -> egui::FontId {
    egui::FontId::new(SMALL, k.font().family)
}

/// The cards of a project: its last scenes, and what there is to do in the
/// places they leave. They are drawn `q` times their first size. `stand_in`
/// is the picture of a scene without one.
#[allow(clippy::too_many_arguments)]
fn scenes(
    ui: &mut Ui,
    k: &Look,
    cards: impl Iterator<Item = Rect>,
    q: f32,
    sel: &mut Selector,
    last: &[SceneSummary],
    stand_in: Option<TextureHandle>,
    now: u64,
    who: Mascot,
) -> Option<Arrive> {
    let new = Plain {
        icon: icon::PLUS,
        name: "New scene",
        about: &["Map, characters, lights", "Map, characters"],
        color: brand::colors(who).1,
        symbols: [
            icon::MAP_TRIFOLD,
            icon::USER,
            icon::LIGHTBULB,
            icon::CAMERA,
            icon::FILM_STRIP,
            icon::MUSIC_NOTES,
            icon::TREE,
            icon::SUN,
        ],
    };
    let settings = Plain {
        icon: icon::SLIDERS_HORIZONTAL,
        name: "Project settings",
        about: &["Name, icon, cover"],
        color: BLUE,
        symbols: [
            icon::IMAGE,
            icon::TAG,
            icon::PALETTE,
            icon::SPEAKER_HIGH,
            icon::TEXT_AA,
            icon::TRANSLATE,
            icon::GAME_CONTROLLER,
            icon::IMAGE,
        ],
    };
    let mut plain = [(new, Arrive::NewScene), (settings, Arrive::Settings)].into_iter();
    let mut chosen = None;
    for (n, rect) in cards.enumerate() {
        let resp = ui.interact(rect, ui.id().with(("card", n)), Sense::click());
        let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
        let arrive = match last.get(n) {
            Some(scene) => {
                let own = scene
                    .picture
                    .as_ref()
                    .and_then(|file| sel.thumb(ui.ctx(), file, rect.width()));
                scene_card(ui, k, rect, q, own.or(stand_in.clone()), scene, now, who, hover);
                Some(Arrive::Scene(scene.file.clone()))
            }
            None => plain.next().map(|(card, arrive)| {
                plain_card(ui, k, rect, q, &card, hover);
                arrive
            }),
        };
        outline(ui, k, rect, 4.0, hover);
        if resp.clicked() {
            sel.grow = last.get(n).map(|_| rect);
            chosen = arrive;
        }
    }
    chosen
}

pub(crate) fn outline(ui: &Ui, k: &Look, rect: Rect, round: f32, shown: f32) {
    let stroke = Stroke::new(2.0, k.t.select.gamma_multiply(shown));
    ui.painter().rect_stroke(rect, round, stroke, StrokeKind::Outside);
}

/// Darkens a card towards its bottom: `stops` are heights from 0 to 1
/// with how dark it is there, from 0 to 1.
pub(crate) fn darken(ui: &Ui, rect: Rect, round: CornerRadius, gray: u8, stops: [(f32, f32); 3]) {
    let id = egui::Id::new(("card shade", gray));
    let known = ui.data(|d| d.get_temp::<egui::TextureHandle>(id));
    let ramp = known.unwrap_or_else(|| {
        let pixels = (0..256)
            .map(|y| {
                let y = y as f32 / 255.0;
                let [a, b, c] = stops;
                let (from, to) = if y < b.0 { (a, b) } else { (b, c) };
                let dark = egui::remap_clamp(y, from.0..=to.0, from.1..=to.1);
                Color32::from_rgba_unmultiplied(gray, gray, gray, (dark * 255.0).round() as u8)
            })
            .collect();
        let image = egui::ColorImage::new([1, 256], pixels);
        let made = ui.ctx().load_texture("card shade", image, egui::TextureOptions::LINEAR);
        ui.data_mut(|d| d.insert_temp(id, made.clone()));
        made
    });
    ui.painter()
        .add(RectShape::filled(rect, round, Color32::WHITE).with_texture(ramp.id(), selector::WHOLE));
}

/// How large the words and labels of a card `q` times its first size are:
/// a small card has smaller ones than its picture alone would ask for.
fn lettering(q: f32) -> f32 {
    egui::remap_clamp(q, 1.0..=1.4, 0.86..=1.0)
}

#[allow(clippy::too_many_arguments)]
fn scene_card(
    ui: &Ui,
    k: &Look,
    rect: Rect,
    q: f32,
    picture: Option<TextureHandle>,
    scene: &SceneSummary,
    now: u64,
    who: Mascot,
    hover: f32,
) {
    let p = ui.painter().with_clip_rect(rect.intersect(ui.clip_rect()));
    p.rect_filled(rect, 4.0, RULE);
    match picture {
        Some(texture) => {
            let uv = selector::cover_uv(texture.size_vec2(), rect.size());
            let uv = uv.scale_from_center(1.0 / (1.0 + 0.03 * hover));
            p.add(RectShape::filled(rect, 4.0, Color32::WHITE).with_texture(texture.id(), uv));
        }
        None => {
            let at = Pos2::new(rect.center().x, rect.top() + rect.height() * 0.4);
            glyph(&p, k, at, icon::FILM_SLATE, 28.0 * q, k.t.text_dim);
        }
    }
    darken(ui, rect, 4.into(), 0, [(0.42, 0.0), (0.68, 0.6), (1.0, 0.88)]);

    let (sign, color) = match scene.place {
        ScenePlace::Broken => (icon::WARNING, Color32::from_rgb(0xf0, 0xb4, 0x29)),
        ScenePlace::First => (icon::FLAG_CHECKERED, Color32::from_rgb(0x2d, 0xbd, 0x76)),
        ScenePlace::Told => (icon::SCROLL, Color32::from_rgb(0xf2, 0x8c, 0x28)),
        ScenePlace::Loose => (icon::MAP_PIN_AREA, brand::colors(who).1),
    };
    let f = lettering(q);
    let size = Vec2::new(26.0, 29.0 + 3.0 * hover) * q * f;
    let label = Rect::from_min_size(Pos2::new(rect.right() - 9.0 * q - size.x, rect.top()), size);
    let round = CornerRadius {
        nw: 0,
        ne: 0,
        sw: (6.0 * q).round() as u8,
        se: (6.0 * q).round() as u8,
    };
    let shadow = egui::Shadow {
        offset: [0, 1],
        blur: 4,
        spread: 0,
        color: Color32::from_black_alpha(115),
    };
    p.add(shadow.as_shape(label, round));
    p.rect_filled(label, round, color);
    let at = label.center_top() + Vec2::new(0.0, (13.5 + 2.0 * hover) * q * f);
    p.text(at, Align2::CENTER_CENTER, sign, k.filled(15.0 * q * f), Color32::WHITE);

    let left = rect.left() + 9.0 * q;
    let z = (1.0 + (q - 1.0) * 0.7) * f;
    let y = rect.bottom() - 7.0 * q - 8.0 * z;
    let name = Pos2::new(left, y - 8.0 * z - 9.5 * q * f);
    let room = rect.right() - 8.0 * q - left;
    line(ui, name, room, &scene.name, k.bold(14.5 * q * f), Color32::WHITE);

    let font = egui::FontId::new(SMALL * z, k.font().family);
    let light = Color32::from_rgb(0xe2, 0xe2, 0xe2);
    let ago = match scene.saved {
        0 => String::new(),
        saved => selector::ago_short(now, saved),
    };
    let mut free = room - text_width(ui, &ago, font.clone());
    let mut facts = vec![(icon::USER, scene.characters.to_string())];
    let length = scene.length.map(|s| {
        let s = s.round() as u32;
        (icon::FILM_STRIP, format!("{}:{:02}", s / 60, s % 60))
    });
    let map = scene.map.clone().map(|name| (icon::MAP_TRIFOLD, name));
    let wide = |text: &str| 26.0 * z + text_width(ui, text, font.clone());
    free -= wide(&facts[0].1);
    for (first, fact) in [(false, length), (true, map)] {
        let Some(fact) = fact.filter(|(_, text)| wide(text) <= free + 5.0 * z) else {
            continue;
        };
        free -= wide(&fact.1);
        facts.insert(if first { 0 } else { facts.len() }, fact);
    }
    let mut x = left;
    for (sign, text) in facts {
        let at = Pos2::new(x + 6.5 * z, y);
        let quiet = Color32::from_rgb(0xc9, 0xc9, 0xc9);
        p.text(at, Align2::CENTER_CENTER, sign, k.filled(13.0 * z), quiet);
        let at = Pos2::new(x + 17.0 * z, y);
        x = p.text(at, Align2::LEFT_CENTER, text, font.clone(), light).right() + 9.0 * z;
    }
    let end = Pos2::new(rect.right() - 8.0 * q, y);
    p.text(
        end,
        Align2::RIGHT_CENTER,
        ago,
        font,
        Color32::from_rgb(0xcf, 0xcf, 0xcf),
    );
}

/// A card that is no scene: what it does on a round button, over faint
/// symbols of what it is about.
struct Plain {
    icon: &'static str,
    name: &'static str,
    /// The longest that fits is shown.
    about: &'static [&'static str],
    color: Color32,
    symbols: [&'static str; 8],
}

/// A number from 0 to 1 that is always the same for a place.
fn scatter(x: i32, y: i32, which: i32) -> f32 {
    let mix = |n: i32, by: i32| n.wrapping_mul(by);
    let n = mix(x, 374_761_393) ^ mix(y, 668_265_263) ^ mix(which, 1_274_126_177);
    let n = mix(n ^ (n >> 13), 1_103_515_245);
    ((n ^ (n >> 16)) & 0xffff) as f32 / 65_535.0
}

/// The ground of a card that is no scene: faint symbols, and a round
/// button `down` the card from its top.
#[allow(clippy::too_many_arguments)]
pub(crate) fn stamp(
    ui: &Ui,
    k: &Look,
    rect: Rect,
    down: f32,
    q: f32,
    sign: &str,
    symbols: &[&str; 8],
    color: Color32,
    hover: f32,
) {
    let p = ui.painter().with_clip_rect(rect.intersect(ui.clip_rect()));
    p.rect_filled(rect, 4.0, Color32::from_rgb(0x23, 0x23, 0x23));
    let middle = Pos2::new(rect.center().x, rect.top() + rect.height() * down);
    // Every second row lies half a step aside, and the button takes the
    // place of one symbol, so that the pattern has no hole around it.
    let step = Vec2::new(38.0, 35.0) * q;
    let reach = (rect.size() / step / 2.0).ceil() + Vec2::splat(1.0);
    for y in -reach.y as i32..=reach.y as i32 + 1 {
        for x in -reach.x as i32..=reach.x as i32 {
            if (x, y) == (0, 0) {
                continue;
            }
            let aside = if y % 2 == 0 { 0.0 } else { 0.5 };
            let jitter = Vec2::new(scatter(x, y, 1) - 0.5, scatter(x, y, 2) - 0.5) * 6.0 * q;
            let at = middle + Vec2::new(x as f32 + aside, y as f32) * step + jitter;
            let size = (16.0 + 2.0 * (scatter(x, y, 3) * 3.0).round()) * q;
            let color = color.gamma_multiply(0.13 + 0.11 * scatter(x, y, 4));
            let symbol = symbols[(x + 3 * y).rem_euclid(8) as usize];
            let galley = p.layout_no_wrap(symbol.to_owned(), k.filled(size), color);
            let turn = (scatter(x, y, 5) - 0.5) * 44_f32.to_radians();
            let corner = at - galley.size() / 2.0;
            p.add(TextShape::new(corner, galley, color).with_angle_and_anchor(turn, Align2::CENTER_CENTER));
        }
    }
    p.circle_filled(middle, (21.0 + hover) * q, mix(color, Color32::WHITE, 0.15 * hover));
    glyph(&p, k, middle, sign, 22.0 * q, Color32::WHITE);
}

fn plain_card(ui: &Ui, k: &Look, rect: Rect, q: f32, card: &Plain, hover: f32) {
    stamp(ui, k, rect, 0.4, q, card.icon, &card.symbols, card.color, hover);
    let p = ui.painter().with_clip_rect(rect.intersect(ui.clip_rect()));
    darken(ui, rect, 4.into(), 20, [(0.45, 0.0), (0.7, 0.55), (1.0, 0.9)]);

    let f = lettering(q);
    let z = (1.0 + (q - 1.0) * 0.7) * f;
    let y = rect.bottom() - 7.0 * q - 8.0 * z;
    let x = rect.center().x;
    let name = Pos2::new(x, y - 8.0 * z - 9.5 * q * f);
    p.text(
        name,
        Align2::CENTER_CENTER,
        card.name,
        k.bold(14.5 * q * f),
        Color32::WHITE,
    );
    let font = egui::FontId::new(SMALL * z, k.font().family);
    let room = rect.width() - 20.0 * q;
    if let Some(about) = card.about.iter().find(|a| text_width(ui, a, font.clone()) <= room) {
        let light = Color32::from_rgb(0xe2, 0xe2, 0xe2);
        p.text(Pos2::new(x, y), Align2::CENTER_CENTER, about, font, light);
    }
}

/// A row of the list under the cards.
enum Row<'a> {
    Project(&'a Entry),
    Create,
    Starter,
    Import,
}

fn list_row(ui: &mut Ui, k: &Look, rect: Rect, tile: f32, sel: &mut Selector, row: Row, now: u64) -> Option<Act> {
    let mut act = None;
    let id = match &row {
        Row::Project(entry) => ui.id().with(("row", &entry.root)),
        Row::Create => ui.id().with("create"),
        Row::Starter => ui.id().with("starter"),
        Row::Import => ui.id().with("import"),
    };
    let resp = ui.interact(rect, id, Sense::click());
    let over = ui.rect_contains_pointer(rect);
    let (hover, _) = answer(ui, resp.id, over, false);
    let field = rect.expand2(Vec2::new(8.0, -2.0));
    ui.painter()
        .rect_filled(field, 4.0, mix(Color32::TRANSPARENT, k.t.panel, hover));
    let y = rect.center().y;
    let size = Vec2::new((tile * 1.78).round(), tile);
    let picture = Rect::from_min_size(Pos2::new(rect.left(), (y - tile / 2.0).round()), size);
    let (name, about, sign) = match &row {
        Row::Project(entry) => (
            entry.name.as_str(),
            selector::contents(entry.scenes, entry.characters),
            None,
        ),
        Row::Create => (
            "Create a New Project",
            "With a ready scene, only lights, or empty".to_owned(),
            Some(icon::PLUS),
        ),
        Row::Starter => (
            "Explore Starter Content",
            "Sample projects, characters, maps, animations".to_owned(),
            Some(icon::CUBE),
        ),
        Row::Import => (
            "Import project from file",
            "A project exported from Renkatsu".to_owned(),
            Some(icon::FILE_ARROW_DOWN),
        ),
    };
    let mut right = rect.right();
    match &row {
        Row::Project(entry) => {
            selector::project_picture(ui, k, sel, entry, picture, 3.into(), 1.0);
            selector::entry_menu(&resp, entry, &mut act);
            right = menu_button(ui, k, Pos2::new(right + 5.0, y), entry, hover, &mut act) - 4.0;
            let ago = selector::ago(now, entry.opened);
            let at = Pos2::new(right, y);
            right = ui.painter().text(at, Align2::RIGHT_CENTER, ago, small(k), QUIET).left();
        }
        _ => {
            ui.painter().rect_filled(picture, 4.0, RULE);
            let size = if tile > 30.0 { 22.0 } else { 16.0 };
            let color = Color32::from_rgb(0xb9, 0xb9, 0xb9);
            glyph(ui.painter(), k, picture.center(), sign.unwrap_or_default(), size, color);
            right -= 7.0;
            let color = Color32::from_rgb(0x9a, 0x9a, 0x9a);
            let at = Pos2::new(right + 2.0 * hover, y);
            glyph(ui.painter(), k, at, icon::CARET_RIGHT, 14.0, color);
            right -= 7.0;
        }
    }
    let left = picture.right() + 14.0;
    let room = right - 14.0 - left;
    let bright = k.t.text_bright;
    if tile > 30.0 {
        line(ui, Pos2::new(left, y - 8.5), room, name, k.bold(TITLE), bright);
        line(ui, Pos2::new(left, y + 8.5), room, &about, small(k), QUIET);
    } else {
        line(ui, Pos2::new(left, y), room, name, k.bold(TITLE), bright);
    }
    if resp.clicked() {
        match row {
            Row::Project(entry) => {
                sel.grow = Some(picture);
                return Some(Act::Open(entry.root.clone(), Arrive::Last));
            }
            Row::Create => return Some(Act::New),
            Row::Starter => sel.show_tab(Tab::Content),
            Row::Import => return Some(Act::Import),
        }
    }
    act
}

/// The dots at the end of a project's row, with its menu. Returns where
/// they begin.
fn menu_button(ui: &mut Ui, k: &Look, end: Pos2, entry: &Entry, lit: f32, act: &mut Option<Act>) -> f32 {
    let rect = Rect::from_min_max(end - Vec2::new(20.0, 14.0), end + Vec2::new(0.0, 14.0));
    let resp = ui.interact(rect, ui.id().with(("menu", &entry.root)), Sense::click());
    let open = egui::Popup::is_id_open(ui.ctx(), egui::Popup::default_response_id(&resp));
    let (hover, _) = answer(ui, resp.id, resp.hovered() || open, false);
    let color = mix(Color32::from_gray(0x77), k.t.text_bright, (0.4 * lit).max(hover));
    glyph(ui.painter(), k, rect.center(), icon::DOTS_THREE_VERTICAL, 18.0, color);
    egui::Popup::menu(&resp).show(|ui| selector::entry_items(ui, entry, act));
    rect.left()
}

/// The button that opens the page with all of something, ending at `end`.
fn more(ui: &mut Ui, k: &Look, end: Pos2, text: &str) -> bool {
    let font = egui::FontId::new(12.0, k.font().family);
    let wide = text_width(ui, text, font.clone());
    let rect = Rect::from_min_max(end - Vec2::new(wide + 46.0, 15.0), end + Vec2::new(0.0, 15.0));
    let resp = ui.interact(rect, ui.id().with(text), Sense::click());
    let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
    let p = ui.painter();
    p.rect_filled(rect, 4.0, mix(Color32::from_gray(0x30), k.t.select, hover));
    let color = mix(Color32::from_gray(0xdc), Color32::WHITE, hover);
    p.text(
        rect.left_center() + Vec2::new(14.0, 0.0),
        Align2::LEFT_CENTER,
        text,
        font,
        color,
    );
    let at = rect.right_center() + Vec2::new(2.0 * hover - 17.0, 0.0);
    let color = mix(Color32::from_gray(0x9a), Color32::WHITE, hover);
    glyph(p, k, at, icon::CARET_RIGHT, 12.0, color);
    resp.clicked()
}

/// The newest posts over the links. Without news only the links are there.
fn newest(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, now: u64, who: Mascot) -> Option<Act> {
    let bright = k.t.text_bright;
    let inner = area.shrink2(Vec2::new(SIDES, 0.0));
    if !sel.news.is_empty() {
        let y = area.top() + 22.0;
        let p = ui.painter();
        let at = Pos2::new(inner.left() + 9.5, y);
        let paper = Color32::from_gray(0xd9);
        p.text(at, Align2::CENTER_CENTER, icon::NEWSPAPER, k.filled(19.0), paper);
        let at = Pos2::new(inner.left() + 28.0, y);
        p.text(at, Align2::LEFT_CENTER, "Renkatsu News", k.bold(15.0), bright);
        if more(ui, k, Pos2::new(inner.right(), y), "All news") {
            sel.show_tab(Tab::News);
        }
    }
    let today = rk_packages::news::today(now);
    let room = area.height() - 44.0 - LINKS;
    let count = ((room / 66.0) as usize).clamp(1, 6);
    let count = eased(ui.ctx(), ui.id().with("posts"), count as f32, STEP);
    let height = room / count;
    let most = if area.width() < 400.0 { 98.0 } else { 128.0 };
    let wide = ((height - 12.0) / 0.57).min(most).round();
    let mut opened = None;
    let (clip, full) = (ui.clip_rect(), ui.opacity());
    ui.set_clip_rect(clip.intersect(area.with_max_y(area.bottom() - LINKS)));
    for (n, post) in sel.news.iter().take(count.ceil() as usize).enumerate() {
        ui.set_opacity(full * (count - n as f32).min(1.0));
        let at = Pos2::new(inner.left(), area.top() + 44.0 + n as f32 * height);
        let rect = Rect::from_min_size(at, Vec2::new(inner.width(), height));
        let resp = ui.interact(rect, ui.id().with(("post", n)), Sense::click());
        let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
        let size = Vec2::new(wide, (wide * 0.57).round());
        let picture = Rect::from_min_size(Pos2::new(rect.left(), (rect.center().y - size.y / 2.0).round()), size);
        post_picture(ui, k, post, picture, k.t.radius.into(), &mut sel.pictures);
        let left = picture.right() + 12.0;
        let format = egui::TextFormat {
            font_id: k.bold(TITLE),
            color: mix(bright, k.t.select_bright, hover),
            line_height: Some(17.0),
            ..Default::default()
        };
        let text = post.title_in(Language::default()).to_owned();
        let mut job = egui::text::LayoutJob::single_section(text, format);
        job.wrap.max_width = rect.right() - left;
        job.wrap.max_rows = 2;
        let title = ui.painter().layout_job(job);
        let under = if n < sel.unread { 20.0 } else { 17.0 };
        let at = Pos2::new(left, rect.center().y - (title.size().y + under) / 2.0);
        let day = at + Vec2::new(0.0, title.size().y + under / 2.0);
        ui.painter().galley(at, title, bright);
        let day = ui
            .painter()
            .text(day, Align2::LEFT_CENTER, post.day(&today), small(k), QUIET);
        if n < sel.unread {
            new_mark(ui, Pos2::new(day.right() + 7.0, day.center().y), who);
        }
        if resp.clicked() {
            opened = Some(n);
        }
    }

    ui.set_clip_rect(clip);
    ui.set_opacity(full);
    if let Some(post) = opened {
        sel.show_tab(Tab::News);
        sel.post = Some(post);
    }

    let mut act = None;
    let links = [
        (Art::GitHub, "Star us on GitHub!", icon::STAR, 0xf5c542, REPOSITORY),
        (Art::KoFi, "Support us on Ko-fi!", icon::HEART, 0xff5c8a, SUPPORT),
    ];
    for (n, (art, text, sign, color, url)) in links.into_iter().enumerate() {
        let top = area.bottom() - 92.0 + n as f32 * 42.0;
        let rect = Rect::from_min_size(Pos2::new(area.left() + 13.0, top), Vec2::new(area.width() - 26.0, 36.0));
        let resp = ui.interact(rect, ui.id().with(("link", n)), Sense::click());
        let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
        ui.painter().rect_filled(rect, 4.0, mix(RULE, k.t.control, hover));
        let y = rect.center().y;
        let mark = Vec2::new(20.0, 20.0 * brand::tall(ui, art));
        brand::whole(ui, Rect::from_center_size(Pos2::new(rect.left() + 22.0, y), mark), art);
        let p = ui.painter();
        let at = Pos2::new(rect.left() + 43.0, y);
        p.text(at, Align2::LEFT_CENTER, text, k.bold(TITLE), Color32::from_gray(0xf0));
        let [_, r, g, b] = u32::to_be_bytes(color);
        let at = Pos2::new(rect.right() - 19.5, y);
        p.text(
            at,
            Align2::CENTER_CENTER,
            sign,
            k.filled(15.0),
            Color32::from_rgb(r, g, b),
        );
        if resp.clicked() {
            act = Some(Act::OpenUrl(url.to_owned()));
        }
    }
    act
}

/// How high each letter of the new mark is: they rise one after another
/// once a round. Only the window that is worked in moves.
fn wave(ctx: &egui::Context) -> [f32; 3] {
    const ROUND: f64 = 7.2;
    const APART: f32 = 0.25;
    const LASTS: f32 = 1.4;
    if selector::secs(ctx, 1.0) <= 0.0 || ctx.input(|i| i.viewport().focused) == Some(false) {
        return [0.0; 3];
    }
    let time = ctx.input(|i| i.time) % ROUND;
    let still = f64::from(2.0 * APART + LASTS);
    if time < still {
        ctx.request_repaint();
    } else {
        ctx.request_repaint_after_secs((ROUND - time) as f32);
    }
    [0.0, 1.0, 2.0].map(|n| {
        let x = ((time as f32 - APART * n) / LASTS).clamp(0.0, 1.0);
        1.25 * (1.0 - (std::f32::consts::TAU * x).cos())
    })
}

/// "new" in round lines, from its left end.
fn new_mark(ui: &Ui, at: Pos2, who: Mascot) {
    const SIZE: f32 = 0.8;
    const N: &[&[[f32; 2]]] = &[&[[0.0, 0.0], [0.0, -9.0], [7.4, -9.0], [7.4, 0.0]]];
    const E: &[&[[f32; 2]]] = &[&[
        [7.6, 0.0],
        [0.0, 0.0],
        [0.0, -9.0],
        [7.6, -9.0],
        [7.6, -4.5],
        [0.0, -4.5],
    ]];
    const W: &[&[[f32; 2]]] = &[
        &[[0.0, -9.0], [0.0, 0.0], [10.8, 0.0], [10.8, -9.0]],
        &[[5.4, 0.0], [5.4, -7.0]],
    ];
    let shades = match who {
        Mascot::Renka => [0x8a6cf0, 0xb19bff, 0x9a7ff5],
        _ => [0xff4b82, 0xff7ca6, 0xff5b90],
    };
    let letters = [(N, 1.3), (E, 12.5), (W, 23.9)].into_iter().zip(shades);
    for (((letter, x), shade), up) in letters.zip(wave(ui.ctx())) {
        let [_, r, g, b] = u32::to_be_bytes(shade);
        let color = Color32::from_rgb(r, g, b);
        for stroke in letter {
            let points: Vec<Pos2> = rounded(stroke)
                .into_iter()
                .map(|p| at + (p + Vec2::new(x, 4.5)) * SIZE - Vec2::new(0.0, up))
                .collect();
            for end in [points[0], points[points.len() - 1]] {
                ui.painter().circle_filled(end, 1.25 * SIZE, color);
            }
            ui.painter()
                .add(egui::Shape::line(points, Stroke::new(2.5 * SIZE, color)));
        }
    }
}

/// A line through some points with its corners rounded; the last corner of
/// the e, where its bar begins, stays as it is.
fn rounded(points: &[[f32; 2]]) -> Vec<Vec2> {
    const ROUND: f32 = 3.0;
    let at = |n: usize| Vec2::from(points[n]);
    let mut line = vec![at(0)];
    for n in 1..points.len() - 1 {
        let (before, corner, after) = (at(n - 1), at(n), at(n + 1));
        if n == 4 {
            line.push(corner);
            continue;
        }
        let from = corner + (before - corner).normalized() * ROUND;
        let to = corner + (after - corner).normalized() * ROUND;
        for step in 0..=6 {
            let t = step as f32 / 6.0;
            line.push(from * (1.0 - t) * (1.0 - t) + corner * 2.0 * t * (1.0 - t) + to * t * t);
        }
    }
    line.push(at(points.len() - 1));
    line
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_hop_has_no_jumps_and_ends_where_it_began() {
        let mut last = (0.0, 1.0);
        for n in 0..=380 {
            let (up, tall, _) = hop(n as f32 / 1000.0).unwrap_or((0.0, 1.0, true));
            assert!((up - last.0).abs() < 0.004 && (tall - last.1).abs() < 0.002, "{n}");
            last = (up, tall);
        }
        assert!(hop(0.381).is_none() && last.0.abs() < 0.001);
        assert!(!hop(0.05).unwrap().2 && hop(0.07).unwrap().2);
    }

    #[test]
    fn the_projects_fill_their_box_at_every_size() {
        for (size, card, rows, row) in [
            (Vec2::new(448.0, 367.0), 131.0, 2, 56.0),
            (Vec2::new(777.0, 445.0), 178.0, 2, 71.5),
            (Vec2::new(424.0, 314.0), 123.0, 2, 33.5),
        ] {
            let shares = shares(size, false);
            assert_eq!(
                (shares.card.y, shares.rows, shares.row(rows as f32).0),
                (card, rows, row)
            );
        }
        for y in 280..900 {
            for x in [330.0, 448.0, 700.0, 1100.0] {
                for others in [false, true] {
                    let s = shares(Vec2::new(x, y as f32), others);
                    let (row, tile) = s.row(s.rows as f32);
                    let used = HEAD + s.card.y + 12.0 + LIST_HEAD + s.rows as f32 * row;
                    assert!(used <= y as f32 && s.card.y > 90.0 && tile < row);
                }
            }
        }
    }
}
