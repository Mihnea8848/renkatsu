// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The home page of the project selector, with the last projects, the news
//! and the links, and the page that shows a post whole. The news come from
//! `rk_packages::news`.

use crate::brand::{self, Art};
use crate::news_pictures::{Pictures, State};
use crate::selector::{self, Act, Selector, Tab};
use crate::settings::Mascot;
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
fn post_picture(ui: &Ui, k: &Look, post: &Post, rect: Rect, pictures: &mut Pictures) {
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

/// The width of the column with the news and the links.
const NEWS: f32 = 312.0;
/// How far below the page's top the projects and the news begin; the logo
/// and the mascot are over them.
const PROJECTS_TOP: f32 = 176.0;
const NEWS_TOP: f32 = 274.0;
const POST: f32 = 60.0;
const LINK: f32 = 34.0;
const BUTTON: f32 = 44.0;

const REPOSITORY: &str = "https://github.com/Mihnea8848/renkatsu";
const LINKS: [(Option<Art>, &str, &str); 3] = [
    (None, "Getting started", "https://github.com/Mihnea8848/renkatsu#usage"),
    (Some(Art::GitHub), "Star on GitHub", REPOSITORY),
    (Some(Art::KoFi), "Support on Ko-fi", "https://ko-fi.com/mihnea8848"),
];

fn links_height() -> f32 {
    LINKS.len() as f32 * (LINK + 4.0) - 4.0
}

/// The home page. `now` is the time in seconds since 1970.
pub fn home(ui: &mut Ui, k: &Look, main: Rect, sel: &mut Selector, now: u64, mascot: Mascot) -> Option<Act> {
    brand::art(ui, k, main, Art::Backdrop);
    brand::shade(ui.painter(), main, 80);
    let wide = (main.width() - 2.0 * PAD).min(1400.0);
    let left = (main.center().x - wide / 2.0).round();
    let bottom = main.bottom() - PAD;
    let top = if sel.news.is_empty() {
        bottom - links_height() - 56.0
    } else {
        main.top() + NEWS_TOP
    };
    let news = Rect::from_min_max(Pos2::new(left + wide - NEWS, top), Pos2::new(left + wide, bottom));
    let work = Rect::from_min_max(
        Pos2::new(left, main.top() + PROJECTS_TOP),
        Pos2::new(news.left() - 16.0, bottom),
    );
    brand::whole(ui, Pos2::new(left + 4.0, main.top() + 24.0), Art::Logo);
    brand::whole(ui, Pos2::new(left + 12.0, main.top() + 132.0), Art::Slogan);
    let figure = Art::Mascot(mascot.shown());
    let size = brand::size(ui, figure);
    let x = (news.center().x - size.x / 2.0).min(main.right() - size.x - 8.0);
    brand::whole(ui, Pos2::new(x.round(), news.top() - size.y), figure);

    let act = projects(ui, k, work, sel, now);
    act.or(news_and_links(ui, k, news, sel, now))
}

/// The last projects, the newest one large, over the two buttons.
fn projects(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, now: u64) -> Option<Act> {
    let t = &k.t;
    let mut act = None;
    let gap = 12.0;
    let top = area.bottom() - BUTTON;
    let half = ((area.width() - gap) / 2.0).floor();
    let place = |n: f32| Rect::from_min_size(Pos2::new(area.left() + n * (half + gap), top), Vec2::new(half, BUTTON));
    if wide_button(ui, k, place(0.0), icon::PLUS, "New project", "Ctrl+N") {
        sel.show_tab(Tab::New);
    }
    if wide_button(ui, k, place(1.0), icon::FOLDER_OPEN, "Open project", "Ctrl+O") {
        act = Some(Act::OpenOther);
    }

    let last: Vec<_> = sel.entries.iter().filter(|e| !e.missing).take(4).cloned().collect();
    let mut bottom = top - 14.0;
    if last.len() > 1 {
        let width = ((area.width() - 2.0 * gap) / 3.0).floor();
        let height = (width * 9.0 / 16.0).min(area.height() * 0.24).round() + 40.0;
        for (n, entry) in last[1..].iter().enumerate() {
            let at = Pos2::new(area.left() + n as f32 * (width + gap), bottom - height);
            let rect = Rect::from_min_size(at, Vec2::new(width, height));
            let resp = ui.interact(rect, ui.id().with(("last project", n)), Sense::click());
            let (hover, _) = selector::answer(ui, resp.id, resp.hovered(), false);
            let picture = rect.with_max_y(rect.bottom() - 40.0);
            selector::project_picture(ui, k, sel, entry, picture, hover);
            let caption = rect.with_min_y(picture.bottom());
            ui.painter()
                .rect_filled(caption, 0.0, selector::mix(t.menu, t.control, hover));
            let x = rect.left() + 10.0;
            let room = width - 20.0;
            let y = picture.bottom();
            let opened = selector::ago(now, entry.opened);
            selector::line(ui, Pos2::new(x, y + 13.0), room, &entry.name, k.font(), t.text_bright);
            selector::line(ui, Pos2::new(x, y + 29.0), room, &opened, k.small(), t.text_dim);
            frame(ui, k, rect);
            if resp.clicked() {
                act = Some(Act::Open(entry.root.clone()));
            }
            selector::entry_menu(&resp, entry, &mut act);
        }
        bottom -= height + gap;
    }

    let rect = area.with_max_y(bottom);
    let resp = ui.interact(rect, ui.id().with("last project, large"), Sense::click());
    let (hover, _) = selector::answer(ui, resp.id, resp.hovered(), false);
    let button = Rect::from_min_size(rect.max - Vec2::new(126.0, 50.0), Vec2::new(112.0, 34.0));
    let at = Pos2::new(rect.left() + 16.0, button.center().y);
    let room = button.left() - at.x - 12.0;
    let Some(entry) = last.first() else {
        ui.painter().rect_filled(rect, 0.0, t.menu);
        glyph(ui.painter(), k, rect.center(), icon::CUBE, 44.0, t.border);
        frame(ui, k, rect);
        selector::line(ui, at, room, "No projects yet", k.bold(19.0), t.text_bright);
        if selector::button(ui, k, button, "New project", true, true) || resp.clicked() {
            sel.show_tab(Tab::New);
        }
        return act;
    };
    selector::project_picture(ui, k, sel, entry, rect, hover);
    brand::shade(ui.painter(), rect.with_min_y(rect.bottom() - 110.0), 220);
    frame(ui, k, rect);
    let name = at - Vec2::new(0.0, 9.0);
    selector::line(ui, name, room, &entry.name, k.bold(19.0), t.text_bright);
    let opened = selector::ago(now, entry.opened);
    selector::line(ui, at + Vec2::new(0.0, 13.0), room, &opened, k.small(), t.text);
    selector::entry_menu(&resp, entry, &mut act);
    if selector::button(ui, k, button, "Continue", true, true) || resp.clicked() {
        act = Some(Act::Open(entry.root.clone()));
    }
    act
}

fn frame(ui: &Ui, k: &Look, rect: Rect) {
    let stroke = egui::Stroke::new(1.0, k.t.divider);
    ui.painter().rect_stroke(rect, 0.0, stroke, egui::StrokeKind::Inside);
}

fn wide_button(ui: &mut Ui, k: &Look, rect: Rect, mark: &str, text: &str, keys: &str) -> bool {
    let t = &k.t;
    let resp = ui.interact(rect, ui.id().with(("home button", text)), Sense::click());
    let (hover, _) = selector::answer(ui, resp.id, resp.hovered(), false);
    let p = ui.painter();
    p.rect_filled(rect, k.radius(), selector::mix(t.menu, t.control, hover));
    let y = rect.center().y;
    let x = rect.left();
    glyph(p, k, Pos2::new(x + 23.0, y), mark, 16.0, t.text_bright);
    let left = Align2::LEFT_CENTER;
    p.text(Pos2::new(x + 42.0, y), left, text, k.font(), t.text_bright);
    let end = Pos2::new(rect.right() - 14.0, y);
    p.text(end, Align2::RIGHT_CENTER, keys, k.small(), t.text_dim);
    resp.clicked()
}

/// The newest posts over the links. Without news only the links are there.
fn news_and_links(ui: &mut Ui, k: &Look, area: Rect, sel: &mut Selector, now: u64) -> Option<Act> {
    let t = &k.t;
    let mut act = None;
    let inner = area.shrink(14.0);
    let links = inner.bottom() - links_height();
    ui.painter().rect_filled(area, k.radius(), t.menu.gamma_multiply(0.95));
    let head = Pos2::new(inner.left(), area.top() + 21.0);
    let title = |text: &str| {
        ui.painter()
            .text(head, Align2::LEFT_CENTER, text, k.bold(15.0), t.text_bright);
    };
    if sel.news.is_empty() {
        title("Renkatsu");
    } else {
        title("Renkatsu News");
        let all = Rect::from_min_max(
            Pos2::new(inner.right() - 60.0, head.y - 12.0),
            Pos2::new(inner.right(), head.y + 12.0),
        );
        let resp = ui.interact(all, ui.id().with("all news"), Sense::click());
        let (hover, _) = selector::answer(ui, resp.id, resp.hovered(), false);
        let color = selector::mix(t.select_bright, t.text_bright, hover);
        let end = all.right_center();
        ui.painter()
            .text(end, Align2::RIGHT_CENTER, "All news", k.font(), color);
        if resp.clicked() {
            sel.show_tab(Tab::News);
        }
    }
    let today = rk_packages::news::today(now);
    let first = area.top() + 42.0;
    let room = ((links - first) / POST).floor() as usize;
    for (n, post) in sel.news.iter().take(room).enumerate() {
        let at = Pos2::new(inner.left(), first + n as f32 * POST);
        let rect = Rect::from_min_size(at, Vec2::new(inner.width(), 50.0));
        let resp = ui.interact(rect, ui.id().with(("home post", n)), Sense::click());
        let (hover, _) = selector::answer(ui, resp.id, resp.hovered(), false);
        let picture = Rect::from_min_size(at, Vec2::new(86.0, 50.0));
        post_picture(ui, k, post, picture, &mut sel.pictures);
        let mut job = egui::text::LayoutJob::simple(
            post.title_in(Language::default()).to_owned(),
            k.font(),
            selector::mix(t.text_bright, t.select_bright, hover),
            rect.right() - picture.right() - 11.0,
        );
        job.wrap.max_rows = 2;
        let title = ui.painter().layout_job(job);
        let at = Pos2::new(picture.right() + 11.0, rect.top() - 2.0);
        let below = at + Vec2::new(0.0, title.size().y + 1.0);
        ui.painter().galley(at, title, t.text_bright);
        ui.painter()
            .text(below, Align2::LEFT_TOP, post.day(&today), k.small(), t.text_dim);
        if resp.clicked() {
            sel.post = n;
            sel.tab = Tab::News;
        }
    }
    for (n, (art, text, url)) in LINKS.into_iter().enumerate() {
        let rect = Rect::from_min_size(
            Pos2::new(inner.left(), links + n as f32 * (LINK + 4.0)),
            Vec2::new(inner.width(), LINK),
        );
        let resp = ui.interact(rect, ui.id().with(("link", n)), Sense::click());
        let (hover, _) = selector::answer(ui, resp.id, resp.hovered(), false);
        ui.painter()
            .rect_filled(rect, k.radius(), selector::mix(t.control, t.hover, hover));
        let y = rect.center().y;
        let mark = Pos2::new(rect.left() + 24.0, y);
        match art {
            Some(art) => brand::whole(ui, mark - brand::size(ui, art) / 2.0, art),
            None => glyph(ui.painter(), k, mark, icon::BOOK_OPEN, 18.0, t.text_bright),
        }
        let p = ui.painter();
        let start = Pos2::new(rect.left() + 46.0, y);
        p.text(start, Align2::LEFT_CENTER, text, k.font(), t.text_bright);
        let end = Pos2::new(rect.right() - 18.0, y);
        glyph(p, k, end, icon::ARROW_SQUARE_OUT, 14.0, t.text_dim);
        if resp.clicked() {
            act = Some(Act::OpenUrl(url.to_owned()));
        }
    }
    act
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
