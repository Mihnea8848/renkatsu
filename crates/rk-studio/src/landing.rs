// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The launcher's News page: the newest post large over the earlier ones,
//! and an opened one whole beside the list. The news come from
//! `rk_packages::news`.

use crate::news_pictures::{Pictures, State};
use crate::pages::{self, button, font, place, BOX, CARD, GAP as APART, GROUND, QUIET};
use crate::selector::{self, answer, mix, Act, Selector};
use crate::state::Look;
use crate::widgets::{arrival, glyph};
use egui::text::{LayoutJob, TextFormat};
use egui::{Align2, Color32, CornerRadius, FontId, Pos2, Rect, Sense, Ui, Vec2};
use egui_phosphor::regular as icon;
use rk_packages::news::{Kind, Language, Picture, Post};

/// The key of a scroll a screenshot asks for, taken once a post is open.
pub const SCROLL_START: &str = "news scroll start";
const PAD: f32 = 24.0;
/// The widest a post's text runs, for lines that read well.
const MEASURE: f32 = 760.0;
/// The size of a post's text.
const BODY: f32 = 13.5;
const BODY_LINE: f32 = 21.0;
const WORDS: Color32 = Color32::from_gray(0xd0);
/// The space between paragraphs, and around a picture.
const GAP: f32 = 11.0;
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

/// Text over several lines, `tall` apart, cut after `rows` of them.
fn text(
    ui: &Ui,
    text: &str,
    font: FontId,
    tall: f32,
    color: Color32,
    width: f32,
    rows: usize,
) -> std::sync::Arc<egui::Galley> {
    let format = TextFormat {
        font_id: font,
        color,
        line_height: Some(tall),
        ..Default::default()
    };
    let mut job = LayoutJob::single_section(text.to_owned(), format);
    job.wrap.max_width = width;
    job.wrap.max_rows = rows;
    ui.painter().layout_job(job)
}

/// The first picture of a post.
fn first_picture(post: &Post) -> Option<Picture> {
    let mut paragraphs = post.body_in(Language::default()).split("\n\n");
    paragraphs.find_map(rk_packages::news::picture)
}

/// A post's text: its date, its title, and what follows but its first
/// picture, which stands over it. Returns whether the title was clicked,
/// which opens the page it has.
fn post_ui(ui: &mut Ui, k: &Look, post: &Post, first: Option<&Picture>, pictures: &mut Pictures) -> bool {
    let t = &k.t;
    let language = Language::default();
    let width = ui.available_width().min(MEASURE);
    let mut top = post.long_day();
    if let Some(author) = &post.author {
        top = format!("{top}, {author}");
    }
    let (line, _) = ui.allocate_exact_size(Vec2::new(width, 19.0), Sense::hover());
    selector::line(ui, line.left_center(), width, &top, font(k, 11.5), QUIET);
    ui.add_space(3.0);
    let title = ui
        .painter()
        .layout(post.title_in(language).to_owned(), k.bold(21.0), t.text_bright, width);
    let (title_rect, _) = ui.allocate_exact_size(Vec2::new(width, title.size().y), Sense::hover());
    ui.add_space(9.0);
    let blocks: Vec<Block> = post
        .body_in(language)
        .split("\n\n")
        .filter(|paragraph| first.is_none() || rk_packages::news::picture(paragraph).as_ref() != first)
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
                None => text(ui, paragraph, font(k, BODY), BODY_LINE, WORDS, width, usize::MAX),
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
            Block::Text(galley) => p.galley(Pos2::new(text.left(), y), galley, WORDS),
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
pub fn post_picture(ui: &Ui, k: &Look, post: &Post, rect: Rect, round: CornerRadius, pictures: &mut Pictures) {
    let t = &k.t;
    let p = ui.painter();
    p.rect_filled(rect, round, t.input);
    if let Some(picture) = first_picture(post) {
        if let State::Ready(shown) = pictures.get(ui.ctx(), &picture.url) {
            let size = Vec2::new(shown.size[0] as f32, shown.size[1] as f32);
            let uv = selector::cover_uv(size, rect.size());
            let filled = egui::epaint::RectShape::filled(rect, round, Color32::WHITE);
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

/// The page: the overview, or the open post.
pub fn news(ui: &mut Ui, k: &Look, main: Rect, width: f32, sel: &mut Selector, now: u64) -> Option<Act> {
    let (head, body) = pages::split(main, width);
    let github = place(ui, k, head.right_center(), icon::GITHUB_LOGO, "GitHub");
    let clicked = button(ui, k, github, icon::GITHUB_LOGO, "GitHub", false, true).clicked();
    let mut act = clicked.then(|| Act::OpenUrl(crate::home::REPOSITORY.to_owned()));
    let mut at = head.left_center();
    let open = sel.post.filter(|n| *n < sel.news.len());
    if open.is_some() {
        let back = Rect::from_center_size(at + Vec2::new(16.0, 0.0), Vec2::splat(32.0));
        let escape = ui.input_mut(|i| i.consume_key(egui::Modifiers::NONE, egui::Key::Escape));
        if button(ui, k, back, icon::ARROW_LEFT, "", false, true).clicked() || escape {
            sel.post = None;
        }
        at.x += 44.0;
    }
    pages::title(ui, k, at, "News");
    if sel.news.is_empty() {
        pages::only(ui, k, body, icon::NEWSPAPER, "No news");
        return act;
    }
    let full = ui.opacity();
    let id = ui.id().with(("news part", open.is_some()));
    ui.multiply_opacity(arrival(ui.ctx(), id, 0.18));
    match open {
        Some(open) => act = act.or(article(ui, k, body, sel, open, now)),
        None => overview(ui, k, body.with_max_y(main.bottom()), sel, now),
    }
    ui.set_opacity(full);
    act
}

/// The newest post large, and the earlier ones as pictures under it.
fn overview(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, now: u64) {
    const BETWEEN: Vec2 = Vec2::new(14.0, 18.0);
    let today = rk_packages::news::today(now);
    let language = Language::default();
    let bright = k.t.text_bright;
    let columns = (((area.width() + BETWEEN.x) / 254.0) as usize).clamp(3, 4);
    let wide = (area.width() + BETWEEN.x) / columns as f32 - BETWEEN.x;
    let first = pages::between(area.width(), 232.0, 270.0);
    let tall = pages::between(area.width(), 116.0, 128.0);
    let titles: Vec<_> = sel.news[1..]
        .iter()
        .map(|post| text(ui, post.title_in(language), k.bold(13.0), 19.0, bright, wide - 4.0, 2))
        .collect();
    let rows: Vec<f32> = titles
        .chunks(columns)
        .map(|row| row.iter().map(|t| t.size().y).fold(0.0, f32::max) + tall + 27.0)
        .collect();
    let height = first + rows.iter().map(|r| r + BETWEEN.y).sum::<f32>() + 26.0;
    let mut opened = None;
    let whole = area.with_max_x(area.right() + 12.0);
    selector::scroll(ui, whole, "news overview", height, |ui, inner| {
        let inner = inner.with_max_x(area.right());
        let post = &sel.news[0];
        let rect = inner.with_max_y(inner.top() + first);
        let resp = ui.interact(rect, ui.id().with("newest"), Sense::click());
        let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
        ui.painter()
            .rect_filled(rect, BOX, mix(GROUND, Color32::from_gray(0x20), hover));
        let share = egui::remap_clamp(inner.width(), 776.0..=1213.0, 0.54..=0.52);
        let picture = rect.with_max_x((rect.left() + rect.width() * share).round());
        let round = CornerRadius {
            nw: BOX as u8,
            sw: BOX as u8,
            ..CornerRadius::ZERO
        };
        post_picture(ui, k, post, picture, round, &mut sel.pictures);
        let words = Rect::from_min_max(picture.right_top(), rect.max).shrink2(Vec2::new(22.0, 20.0));
        let day = Pos2::new(words.left(), words.top() + 9.5);
        ui.painter()
            .text(day, Align2::LEFT_CENTER, post.day(&today), font(k, 11.5), QUIET);
        let title = text(
            ui,
            post.title_in(language),
            k.bold(19.0),
            27.0,
            bright,
            words.width(),
            2,
        );
        let y = words.top() + 21.0;
        let below = y + title.size().y + 8.0;
        ui.painter().galley(Pos2::new(words.left(), y), title, bright);
        let read = place(ui, k, Pos2::new(0.0, words.bottom() - 16.0), icon::CARET_RIGHT, "Read");
        let read = read.translate(Vec2::new(words.left() - read.left(), 0.0));
        let lines = ((read.top() - 12.0 - below) / 19.0).max(1.0) as usize;
        let summary = text(
            ui,
            post.summary_in(language),
            font(k, 13.0),
            19.0,
            WORDS,
            words.width(),
            lines,
        );
        ui.painter().galley(Pos2::new(words.left(), below), summary, WORDS);
        if button(ui, k, read, icon::CARET_RIGHT, "Read", false, true).clicked() || resp.clicked() {
            opened = Some(0);
        }

        let mut top = rect.bottom() + BETWEEN.y;
        for (n, title) in titles.into_iter().enumerate() {
            let (row, column) = (n / columns, n % columns);
            if n > 0 && column == 0 {
                top += rows[row - 1] + BETWEEN.y;
            }
            let at = Pos2::new(inner.left() + column as f32 * (wide + BETWEEN.x), top);
            let cell = Rect::from_min_size(at, Vec2::new(wide, rows[row]));
            if !ui.is_rect_visible(cell) {
                continue;
            }
            let post = &sel.news[n + 1];
            let resp = ui.interact(cell, ui.id().with(("post", n)), Sense::click());
            let (hover, _) = answer(ui, resp.id, resp.hovered(), false);
            let picture = cell.with_max_y(top + tall);
            post_picture(ui, k, post, picture, CornerRadius::same(CARD as u8), &mut sel.pictures);
            crate::home::outline(ui, k, picture, CARD, hover);
            let at = Pos2::new(cell.left() + 2.0, picture.bottom() + 8.0);
            let day = at + Vec2::new(0.0, title.size().y + 9.5);
            ui.painter().galley(at, title, bright);
            ui.painter()
                .text(day, Align2::LEFT_CENTER, post.day(&today), font(k, 11.5), QUIET);
            if resp.clicked() {
                opened = Some(n + 1);
            }
        }
    });
    sel.post = opened;
}

/// Every post in a list, and the open one whole beside it.
fn article(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, open: usize, now: u64) -> Option<Act> {
    let today = rk_packages::news::today(now);
    let list = area.with_max_x(area.left() + pages::between(area.width(), 262.0, 310.0));
    let page = area.with_min_x(list.right() + APART);
    for rect in [list, page] {
        ui.painter().rect_filled(rect, BOX, GROUND);
    }
    let rows = pages::Rows {
        chosen: Some(open),
        tall: 60.0,
    };
    selector::scroll(ui, list, "news list", rows.height(sel.news.len()), |ui, inner| {
        rows.field(ui, inner);
        for (n, post) in sel.news.iter().enumerate() {
            let resp = rows.row(ui, inner, n);
            let row = resp.rect;
            let picture = Rect::from_min_size(row.min + Vec2::new(8.0, 8.0), Vec2::new(70.0, 44.0));
            post_picture(ui, k, post, picture, 5.into(), &mut sel.pictures);
            let left = picture.right() + 11.0;
            let bold = if n == open { k.bold(12.5) } else { font(k, 12.5) };
            let title = post.title_in(Language::default());
            let title = text(ui, title, bold, 16.0, k.t.text_bright, row.right() - 8.0 - left, 2);
            let y = row.center().y - (title.size().y + 16.0) / 2.0;
            let day = Pos2::new(left, y + title.size().y + 8.0);
            ui.painter().galley(Pos2::new(left, y), title, k.t.text_bright);
            ui.painter()
                .text(day, Align2::LEFT_CENTER, post.day(&today), font(k, 11.5), QUIET);
            if resp.clicked() {
                sel.post = Some(n);
            }
        }
    });

    let post = &sel.news[open];
    let first = first_picture(post);
    let pictures = &mut sel.pictures;
    let full = ui.opacity();
    ui.multiply_opacity(arrival(ui.ctx(), ui.id().with(("article", open)), 0.18));
    let mut column = ui.new_child(egui::UiBuilder::new().max_rect(page));
    let mut scroll = egui::ScrollArea::vertical().auto_shrink(false).id_salt(("news", open));
    if let Some(y) = ui.data_mut(|d| d.remove_temp::<f32>(egui::Id::new(SCROLL_START))) {
        scroll = scroll.vertical_scroll_offset(y);
    }
    let clicked = scroll.show(&mut column, |ui| {
        ui.spacing_mut().item_spacing.y = 0.0;
        if let Some(first) = &first {
            head_picture(ui, k, first, page, pictures);
        }
        ui.add_space(18.0);
        let clicked = ui.horizontal(|ui| {
            ui.add_space(PAD);
            ui.vertical(|ui| {
                ui.set_max_width((page.width() - 2.0 * PAD).min(MEASURE));
                post_ui(ui, k, post, first.as_ref(), pictures)
            })
        });
        ui.add_space(PAD);
        clicked.inner.inner
    });
    pages::round_off(ui, k, page);
    ui.set_opacity(full);
    post.url.clone().filter(|_| clicked.inner).map(Act::OpenUrl)
}

/// The first picture of a post over its text, as wide as the page and
/// whole unless it would leave too little room for the text.
fn head_picture(ui: &mut Ui, k: &Look, picture: &Picture, page: Rect, pictures: &mut Pictures) {
    let state = pictures.get(ui.ctx(), &picture.url);
    let shape = match &state {
        State::Failed => return,
        State::Loading => 9.0 / 16.0,
        State::Ready(shown) => shown.size[1] as f32 / shown.size[0].max(1) as f32,
    };
    let tall = (page.width() * shape).min(page.height() * 0.6).round();
    let (rect, _) = ui.allocate_exact_size(Vec2::new(page.width(), tall), Sense::hover());
    let p = ui.painter();
    p.rect_filled(rect, 0.0, k.t.input);
    if let State::Ready(shown) = &state {
        let size = Vec2::new(shown.size[0] as f32, shown.size[1] as f32);
        let (texture, next) = shown.frame(ui.input(|i| i.time));
        let filled = egui::epaint::RectShape::filled(rect, 0.0, Color32::WHITE);
        p.add(filled.with_texture(texture.id(), selector::cover_uv(size, rect.size())));
        if let Some(next) = next {
            ui.ctx().request_repaint_after(std::time::Duration::from_secs_f32(next));
        }
    }
    if !picture.caption.is_empty() {
        ui.add_space(8.0);
        let (line, _) = ui.allocate_exact_size(Vec2::new(page.width(), 17.0), Sense::hover());
        let at = line.left_center() + Vec2::new(PAD, 0.0);
        selector::line(ui, at, page.width() - 2.0 * PAD, &picture.caption, font(k, 11.5), QUIET);
    }
}
