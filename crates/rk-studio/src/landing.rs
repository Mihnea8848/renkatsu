// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The news page of the project selector: every post in a list, and one of
//! them whole. The news come from `rk_packages::news`.

use crate::news_pictures::{Pictures, State};
use crate::selector::{self, Act, Selector};
use crate::state::Look;
use crate::widgets::{glyph, hair_h, hair_v};
use egui::{Align2, Color32, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_packages::news::{Kind, Language, Picture, Post};

/// The key of a scroll a screenshot asks for, taken once a post is open.
pub const SCROLL_START: &str = "news scroll start";
const PAD: f32 = 28.0;
/// The widest a post's text runs, for lines that read well.
const MEASURE: f32 = 760.0;
/// The size of a post's text.
const BODY: f32 = 14.0;
/// The space between paragraphs, and around a picture.
const GAP: f32 = 10.0;
const PICTURE_GAP: f32 = 22.0;
/// The tallest a picture shows, so that a tall one leaves room for the
/// text around it; less where the page shows less, so that a picture is
/// always seen whole with its caption.
const TALLEST: f32 = 540.0;
const TALLEST_OF_VIEW: f32 = 0.85;

/// A paragraph of a post as the page lays it out.
enum Block {
    Text(std::sync::Arc<egui::Galley>),
    Picture(Picture, Option<std::sync::Arc<egui::Galley>>),
}

/// The size a picture shows at in a column `width` wide: its own size,
/// smaller to fit the column and `TALLEST`, never larger; a frame of the
/// column's width while it loads; nothing when it could not be had.
fn picture_size(state: &State, width: f32, tallest: f32, points_per_pixel: f32) -> Option<Vec2> {
    match state {
        State::Loading => Some(Vec2::new(width, (width * 9.0 / 16.0).min(tallest).round())),
        State::Failed => None,
        State::Ready(shown) => {
            let natural = Vec2::new(shown.size[0] as f32, shown.size[1] as f32) * points_per_pixel;
            let scale = (width / natural.x).min(tallest / natural.y).min(1.0);
            Some((natural * scale).round())
        }
    }
}

/// A post shown whole: its date, its title, its text and its pictures.
/// Returns whether its title was clicked, which opens the page it has.
fn post_ui(ui: &mut Ui, k: &Look, post: &Post, today: &str, pictures: &mut Pictures) -> bool {
    let t = &k.t;
    let language = Language::default();
    let width = ui.available_width().min(MEASURE);
    // The date, with the mark of a release or a post.
    let (mark, tint) = match post.kind {
        Kind::Release => (icon::TAG, t.select_bright),
        Kind::Post => (icon::NEWSPAPER, t.text_dim),
    };
    let (line, _) = ui.allocate_exact_size(Vec2::new(width, 20.0), Sense::hover());
    let p = ui.painter();
    glyph(p, k, Pos2::new(line.left() + 8.0, line.center().y), mark, 14.0, tint);
    let date = p.text(
        Pos2::new(line.left() + 24.0, line.center().y),
        Align2::LEFT_CENTER,
        post.day(today),
        k.small(),
        t.text_dim,
    );
    if let Some(author) = &post.author {
        let dot = Pos2::new(date.right() + 8.0, line.center().y);
        p.circle_filled(dot, 1.5, t.text_dim);
        p.text(
            Pos2::new(dot.x + 8.0, line.center().y),
            Align2::LEFT_CENTER,
            author,
            k.small(),
            t.text,
        );
    }
    ui.add_space(6.0);
    let title = ui
        .painter()
        .layout(post.title_in(language).to_owned(), k.bold(24.0), t.text_bright, width);
    let (title_rect, _) = ui.allocate_exact_size(Vec2::new(width, title.size().y), Sense::hover());
    ui.add_space(12.0);
    let font = egui::FontId::proportional(BODY);
    let blocks: Vec<Block> = post
        .body_in(language)
        .split("\n\n")
        .map(|paragraph| {
            if let Some(picture) = rk_packages::news::picture(paragraph) {
                let caption = (!picture.caption.is_empty()).then(|| {
                    ui.painter()
                        .layout(picture.caption.clone(), k.small(), t.text_dim, width)
                });
                return Block::Picture(picture, caption);
            }
            Block::Text(match paragraph.strip_prefix(rk_packages::news::HEADING) {
                Some(heading) => ui
                    .painter()
                    .layout(heading.to_owned(), k.bold(BODY + 3.0), t.text_bright, width),
                None => ui.painter().layout(paragraph.to_owned(), font.clone(), t.text, width),
            })
        })
        .collect();
    // Where each block goes, from the top of the text: a picture has more
    // room around it than a paragraph, and its caption under it.
    let per_pixel = 1.0 / ui.ctx().pixels_per_point();
    let tallest = TALLEST
        .min((ui.clip_rect().height() * TALLEST_OF_VIEW).max(160.0))
        .round();
    let mut sizes: Vec<Option<Vec2>> = Vec::with_capacity(blocks.len());
    let mut full: f32 = 0.0;
    let mut after: f32 = 0.0;
    for block in &blocks {
        let (size, gap) = match block {
            Block::Text(g) => (Some(g.size()), GAP),
            Block::Picture(picture, caption) => {
                let state = pictures.get(ui.ctx(), &picture.url);
                let size = picture_size(&state, width, tallest, per_pixel);
                let tall = size.map(|s| s.y + caption.as_ref().map_or(0.0, |c| 8.0 + c.size().y));
                (tall.map(|h| Vec2::new(width, h)), PICTURE_GAP)
            }
        };
        if let Some(size) = size {
            if full > 0.0 {
                full += after.max(gap);
            }
            full += size.y;
            after = gap;
        }
        sizes.push(size);
    }
    let (text, _) = ui.allocate_exact_size(Vec2::new(width, full), Sense::hover());
    let p = ui.painter().with_clip_rect(text.intersect(ui.clip_rect()));
    let mut y = text.top();
    let mut after = 0.0;
    let mut first = true;
    for (block, size) in blocks.into_iter().zip(sizes) {
        let Some(size) = size else { continue };
        let gap = if matches!(block, Block::Text(_)) {
            GAP
        } else {
            PICTURE_GAP
        };
        if !first {
            y += f32::max(after, gap);
        }
        first = false;
        after = gap;
        match block {
            Block::Text(galley) => p.galley(Pos2::new(text.left(), y), galley, t.text),
            Block::Picture(picture, caption) => {
                let state = pictures.get(ui.ctx(), &picture.url);
                let shown = picture_size(&state, width, tallest, per_pixel).unwrap_or(size);
                // A picture narrower than the column sits in its middle.
                let at = Rect::from_min_size(Pos2::new((text.left() + (width - shown.x) / 2.0).round(), y), shown);
                picture_ui(ui, &p, k, &state, at);
                if let Some(caption) = caption {
                    let x = (text.left() + (width - caption.size().x) / 2.0).round();
                    p.galley(Pos2::new(x, at.bottom() + 8.0), caption, t.text_dim);
                }
            }
        }
        y += size.y;
    }
    let page = post.url.is_some();
    let sense = if page { Sense::click() } else { Sense::hover() };
    let resp = ui.interact(title_rect, ui.id().with("news title"), sense);
    let live = page && resp.hovered();
    if live {
        ui.ctx().set_cursor_icon(egui::CursorIcon::PointingHand);
    }
    let color = if live { t.select_bright } else { t.text_bright };
    ui.painter().galley(title_rect.min, title, color);
    resp.clicked()
}

/// A picture in its place: rounded like the panels, with a hairline round
/// it; a quiet frame while it loads. A moving one asks for its next frame.
fn picture_ui(ui: &Ui, p: &egui::Painter, k: &Look, state: &State, at: Rect) {
    let t = &k.t;
    let round = k.radius() + 2.0;
    match state {
        State::Loading => {
            p.rect_filled(at, round, t.input);
            glyph(p, k, at.center(), icon::IMAGE, 28.0, t.text_dim.gamma_multiply(0.5));
        }
        State::Ready(shown) => {
            let (texture, next) = shown.frame(ui.input(|i| i.time));
            p.add(egui::Shape::Rect(
                egui::epaint::RectShape::filled(at, round, egui::Color32::WHITE)
                    .with_texture(texture.id(), Rect::from_min_max(Pos2::ZERO, Pos2::new(1.0, 1.0))),
            ));
            if let Some(next) = next {
                ui.ctx().request_repaint_after(std::time::Duration::from_secs_f32(next));
            }
        }
        State::Failed => return,
    }
    p.rect_stroke(at, round, egui::Stroke::new(1.0, t.border), egui::StrokeKind::Inside);
}

/// The first picture of a post, filling `rect`; the mark of its kind when
/// it has none.
pub fn post_picture(ui: &Ui, k: &Look, post: &Post, rect: Rect, pictures: &mut Pictures) {
    let t = &k.t;
    let p = ui.painter();
    p.rect_filled(rect, k.radius(), t.input);
    let mut paragraphs = post.body_in(Language::default()).split("\n\n");
    if let Some(picture) = paragraphs.find_map(rk_packages::news::picture) {
        if let State::Ready(shown) = pictures.get(ui.ctx(), &picture.url) {
            let size = Vec2::new(shown.size[0] as f32, shown.size[1] as f32);
            let uv = selector::cover_uv(size, rect.size());
            let filled = egui::epaint::RectShape::filled(rect, k.radius(), Color32::WHITE);
            p.add(filled.with_texture(shown.frame(0.0).0.id(), uv));
        }
        return;
    }
    let mark = match post.kind {
        Kind::Release => icon::TAG,
        Kind::Post => icon::NEWSPAPER,
    };
    glyph(p, k, rect.center(), mark, 20.0, t.text_dim);
}

/// The width of the list of posts, and the height of a row in it.
const LIST: f32 = 262.0;
const ROW: f32 = 54.0;

/// The news page: every post in a list, and the chosen one whole.
pub fn news(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, now: u64) -> Option<Act> {
    let t = &k.t;
    let today = rk_packages::news::today(now);
    let list = Rect::from_min_size(area.min, Vec2::new(LIST, area.height()));
    ui.painter().rect_filled(list, 0.0, t.menu);
    hair_v(ui.painter(), list.right() - 1.0, list.top(), list.bottom(), t.divider);
    if sel.news.is_empty() {
        let c = Pos2::new(list.right() + (area.right() - list.right()) / 2.0, area.top() + 120.0);
        ui.painter()
            .text(c, Align2::CENTER_CENTER, "No news", k.bold(15.0), t.text);
        return None;
    }
    let chosen = sel.post.min(sel.news.len() - 1);
    let height = sel.news.len() as f32 * ROW;
    selector::scroll(ui, list, "news list", height, |ui, inner| {
        for (n, post) in sel.news.iter().enumerate() {
            let at = inner.min + Vec2::new(0.0, n as f32 * ROW);
            let rect = Rect::from_min_size(at, Vec2::new(LIST - 1.0, ROW));
            let resp = ui.interact(rect, ui.id().with(("post", n)), Sense::click());
            let (hover, on) = selector::answer(ui, resp.id, resp.hovered(), n == chosen);
            let p = ui.painter();
            let lit = hover.max(on);
            p.rect_filled(rect, 0.0, selector::mix(Color32::TRANSPARENT, t.row_hover, lit));
            let edge = rect.with_max_x(rect.left() + 2.0);
            p.rect_filled(edge, 0.0, t.select.gamma_multiply(on));
            hair_h(p, rect.left(), rect.right(), rect.bottom() - 1.0, t.line);
            let x = rect.left() + 20.0;
            let y = rect.center().y;
            let title = post.title_in(Language::default());
            let color = selector::mix(t.text, t.text_bright, lit);
            selector::line(ui, Pos2::new(x, y - 9.0), LIST - 34.0, title, k.font(), color);
            let day = post.day(&today);
            selector::line(ui, Pos2::new(x, y + 10.0), 200.0, &day, k.small(), t.text_dim);
            if resp.clicked() {
                sel.post = n;
            }
        }
    });

    let post = &sel.news[chosen];
    let page = area.with_min_x(list.right());
    let mut column = ui.new_child(egui::UiBuilder::new().max_rect(page));
    let mut scroll = egui::ScrollArea::vertical()
        .auto_shrink(false)
        .id_salt(("news", chosen));
    if let Some(y) = ui.data_mut(|d| d.remove_temp::<f32>(egui::Id::new(SCROLL_START))) {
        scroll = scroll.vertical_scroll_offset(y);
    }
    let pictures = &mut sel.pictures;
    let clicked = scroll.show(&mut column, |ui| {
        ui.add_space(20.0);
        let clicked = ui.horizontal(|ui| {
            ui.add_space(((page.width() - MEASURE) / 2.0).max(PAD).round());
            ui.vertical(|ui| {
                ui.set_max_width((page.width() - 2.0 * PAD).min(MEASURE));
                post_ui(ui, k, post, &today, pictures)
            })
        });
        ui.add_space(PAD);
        clicked.inner.inner
    });
    post.url.clone().filter(|_| clicked.inner).map(Act::OpenUrl)
}
