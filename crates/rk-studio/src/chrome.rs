// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The parts of the window around the docked panels: the title bar; the
//! menu row with the scene's play controls and the command search; the status
//! bar; and, in the design that keeps the viewport clean, the mode rail at
//! the window's left edge.

use crate::design::{Overlays, TitleBar};
use crate::keymap::Action;
use crate::kinds::Kind;
use crate::modes::{pipeline, MODES, TOOLS};
use crate::panels::{self, Panel};
use crate::scene::SoundPlacement;
use crate::settings::{Runs, Simulation};
use crate::state::{Command, Look, Playback, Rail, State};
use crate::timeline::time::{play_shape, playing, press, Press};
use crate::viewport::{self, RailShape};
use crate::widgets::{self, flat_button, glyph, hair_h, hair_v, label};
use egui::{Align, Align2, Color32, Layout, Pos2, Rect, Sense, Stroke, Ui, UiBuilder, Vec2};
use egui_dock::DockState;
use egui_phosphor::regular as icon;

const APP: &str = "Renkatsu Studio";

/// The window's title for the desktop: the project, the scene and a mark
/// for unsaved changes.
pub fn window_title(st: &State) -> String {
    if st.project.is_none() {
        return APP.to_owned();
    }
    format!(
        "{} - {}{} - {APP}",
        st.project.file.name,
        st.project.open_scene_name(&st.doc.scene().name),
        if st.unsaved() { " *" } else { "" }
    )
}

/// The application's mark, centred on `center`. Returns its rectangle.
fn mark(ui: &Ui, k: &Look, center: Pos2) -> Rect {
    let rect = Rect::from_center_size(center, Vec2::splat(18.0));
    ui.painter().rect_filled(rect, 2.0, k.t.accent);
    ui.painter().text(
        rect.center() + Vec2::new(0.5, 0.0),
        Align2::CENTER_CENTER,
        "R",
        k.bold(13.0),
        k.t.input,
    );
    rect
}

/// The project and the scene as breadcrumbs from `x`, with the dot of
/// unsaved changes after the scene. `project` leaves the project out when
/// it is already named elsewhere.
/// Returns the span of the scene's name.
fn breadcrumbs(ui: &Ui, k: &Look, st: &State, mut x: f32, y: f32, project: bool) -> (f32, f32) {
    let t = &k.t;
    let p = ui.painter();
    if project {
        x = label(p, k, Pos2::new(x, y), &st.project.file.name, t.text_dim);
        glyph(p, k, Pos2::new(x + 9.0, y + 0.5), icon::CARET_RIGHT, 9.0, t.text_dim);
        x += 18.0;
    }
    let from = x;
    let name = st.project.open_scene_name(&st.doc.scene().name);
    let mut x = label(p, k, Pos2::new(x, y), name, t.text);
    // Unsaved changes: one of the few places for the orange.
    if st.dirty() {
        p.circle_filled(Pos2::new(x + 9.0, y + 0.5), 3.0, t.accent);
        x += 12.0;
    }
    (from, x)
}

/// The project's scenes, the open one checked, and a new one.
pub fn scene_menu(ui: &mut Ui, k: &Look, st: &mut State) {
    let mut chosen = None;
    for rel in st.project.scenes() {
        let on = rel == st.project.file.scene;
        if widgets::check_item(ui, k, on, crate::project::Project::scene_name(&rel), "").clicked() {
            chosen = Some(Command::OpenScene(rel.clone()));
        }
    }
    ui.separator();
    if widgets::check_item(ui, k, false, "New scene", "").clicked() {
        chosen = Some(Command::NewScene);
    }
    if let Some(command) = chosen {
        ui.close();
        st.ask(command, ui.ctx());
    }
}

/// The card imported last, in a notice in the corner the work's notices
/// stack from, which offers to put its character in the scene.
pub fn import_notice(ctx: &egui::Context, k: &Look, st: &mut State) {
    /// How long it stays, in seconds.
    const STAYS: f32 = 8.0;
    let Some((name, file, since)) = st.offered.clone() else {
        return;
    };
    let left = STAYS - since.elapsed().as_secs_f32();
    if left <= 0.0 {
        st.offered = None;
        return;
    }
    let t = &k.t;
    let full = ctx.content_rect();
    let size = Vec2::new(300.0, 74.0);
    let rect = Rect::from_min_size(
        Pos2::new(
            full.right() - 12.0 - size.x,
            full.bottom() - k.d.status_height - 12.0 - size.y,
        ),
        size,
    );
    egui::Area::new(egui::Id::new("import notice"))
        .order(egui::Order::Foreground)
        .fixed_pos(rect.min)
        .show(ctx, |ui| {
            // It fades over its last half second.
            ui.set_opacity((left / 0.5).min(1.0));
            ui.allocate_rect(rect, Sense::hover());
            let p = ui.painter().clone();
            p.rect_filled(
                rect.translate(Vec2::new(0.0, 2.0)).expand(1.0),
                0.0,
                Color32::from_black_alpha(70),
            );
            widgets::boxed(&p, rect, 0.0, t.menu, t.border);
            let y = rect.top() + 19.0;
            glyph(&p, k, Pos2::new(rect.left() + 18.0, y), icon::CHECK, 14.0, t.play);
            label(
                &p,
                k,
                Pos2::new(rect.left() + 34.0, y),
                &format!("Imported {name}"),
                t.text_bright,
            );
            let cross = Rect::from_center_size(Pos2::new(rect.right() - 16.0, y), Vec2::splat(20.0));
            let resp = ui.interact(cross, ui.id().with("cross"), Sense::click());
            let tint = if resp.hovered() { t.text_bright } else { t.text_dim };
            glyph(&p, k, cross.center(), icon::X, 12.0, tint);
            if resp.clicked() {
                st.offered = None;
            }
            let button = Rect::from_min_size(Pos2::new(rect.left() + 34.0, rect.top() + 36.0), Vec2::new(120.0, 26.0));
            if crate::selector::button(ui, k, button, "Add to scene", true, true) {
                st.offered = None;
                st.run(Command::AddCard(file.clone()));
            }
        });
    ctx.request_repaint();
}

/// The window's title bar: a strip of its own above the menu row, which
/// moves the window when dragged, maximises or restores it on a double
/// click, and carries the window's buttons at its right end. What else it
/// shows depends on the variant.
pub fn title_bar(ui: &mut Ui, k: &Look, st: &State) {
    let t = &k.t;
    let rect = ui.max_rect();
    let title = ui.interact(rect, ui.id().with("title bar"), Sense::click_and_drag());
    if title.drag_started_by(egui::PointerButton::Primary) {
        ui.ctx().send_viewport_cmd(egui::ViewportCommand::StartDrag);
    }
    if title.double_clicked() {
        let maximized = ui.input(|i| i.viewport().maximized.unwrap_or(false));
        ui.ctx().send_viewport_cmd(egui::ViewportCommand::Maximized(!maximized));
    }

    let slim = st.title_bar == TitleBar::C;
    let mut right = ui.new_child(
        UiBuilder::new()
            .max_rect(rect)
            .layout(Layout::right_to_left(Align::Center)),
    );
    window_buttons(&mut right, k, if slim { 38.0 } else { 46.0 });

    let y = rect.center().y;
    if st.project.is_none() || st.opening.is_some() {
        // No project is open yet: the application's name alone.
        let eye = Rect::from_center_size(Pos2::new(rect.left() + 19.0, y), Vec2::splat(20.0));
        crate::brand::whole(ui, eye, crate::brand::Art::Eye(st.settings.mascot.shown()));
        let p = ui.painter();
        let at = Pos2::new(rect.left() + 38.0, y);
        let bright = Color32::from_gray(0xf3);
        let name = p.text(at, Align2::LEFT_CENTER, "Renkatsu", k.bold(13.0), bright);
        let at = Pos2::new(name.right() + 4.0, y);
        let font = egui::FontId::new(13.0, k.font().family);
        p.text(at, Align2::LEFT_CENTER, "Studio", font, Color32::from_gray(0xc9));
        return;
    }
    let rest = format!(" - {APP}");
    let project_name = st.project.file.name.as_str();
    match st.title_bar {
        TitleBar::A => {
            mark(ui, k, Pos2::new(rect.left() + 21.0, y));
            let w = widgets::text_width(ui, project_name, k.font()) + widgets::text_width(ui, &rest, k.font());
            let p = ui.painter();
            let x = label(
                p,
                k,
                Pos2::new((rect.center().x - w / 2.0).round(), y),
                project_name,
                t.text,
            );
            label(p, k, Pos2::new(x, y), &rest, t.text_dim);
        }
        TitleBar::B => {
            let m = mark(ui, k, Pos2::new(rect.left() + 21.0, y));
            let p = ui.painter();
            let x = p
                .text(
                    Pos2::new(m.right() + 10.0, y),
                    Align2::LEFT_CENTER,
                    APP,
                    k.bold(k.d.text),
                    t.text_bright,
                )
                .right();
            hair_v(p, x + 12.0, y - 7.0, y + 7.0, t.border);
            breadcrumbs(ui, k, st, x + 25.0, y, true);
        }
        TitleBar::C => {
            ui.painter().text(
                Pos2::new(rect.center().x.round(), y),
                Align2::CENTER_CENTER,
                format!("{project_name}{rest}"),
                k.small(),
                t.text_dim,
            );
        }
    }
}

/// The menu row under the title bar: the menus, the scene, the physics
/// play controls in the centre, the command search and the layout menu.
/// Sets `reset` when the layout should return to default.
pub fn menu_row(ui: &mut Ui, k: &Look, st: &mut State, dock: &mut DockState<Panel>, reset: &mut bool) {
    let t = &k.t;
    let rect = ui.max_rect();
    hair_h(ui.painter(), rect.left(), rect.right(), rect.bottom() - 1.0, t.divider);

    // The slim title bar has no room for the mark, so it stays here. In the
    // design with the rail in the window, it sits over the rail's icons.
    let mut start = rect.left() + 6.0;
    if st.title_bar == TitleBar::C {
        let mark_x = if k.d.overlays == Overlays::Header {
            (window_rail_width(k, st) / 2.0).floor()
        } else {
            21.0
        };
        let m = mark(ui, k, Pos2::new(rect.left() + mark_x, rect.center().y));
        start = m.right() + mark_x - 9.0 - 4.0;
    }
    // The scene's play controls and the game's are centred as one row. What
    // a game adds while it plays goes to the right of it, so that no button
    // moves away under the pointer.
    let story = crate::game::playing(st) || crate::game::has_story(st, ui.input(|i| i.time));
    let game_width = if story { crate::game::BAR } else { 0.0 };
    let from = -(play_width(st) + game_width) / 2.0;
    let from = ui.ctx().animate_value_with_time(ui.id().with("play row"), from, 0.18);
    let from = Pos2::new((rect.center().x + from).round(), rect.center().y);
    let limit = from.x - 24.0;
    let mut left = ui.new_child(
        UiBuilder::new()
            .max_rect(Rect::from_min_max(
                Pos2::new(start, rect.top() - 2.0),
                Pos2::new(limit, rect.bottom() - 3.0),
            ))
            .layout(Layout::left_to_right(Align::Center)),
    );
    left.spacing_mut().item_spacing.x = 2.0;
    left.spacing_mut().button_padding = Vec2::new(8.0, 4.0);
    // The menus work on the scene being edited, which a game puts aside.
    let game = st.game.is_some();
    if game {
        left.disable();
    }
    egui::MenuBar::new().ui(&mut left, |ui| {
        menus(ui, k, st, dock, reset);
    });

    let mut scene = ui.new_child(UiBuilder::new().max_rect(rect));
    if game {
        scene.disable();
    }
    play_group(&mut scene, k, st, from);
    let mut end = from + Vec2::new(play_width(st), 0.0);
    if story {
        end.x = crate::game::bar(ui, k, st, end);
    }

    let mut right = ui.new_child(
        UiBuilder::new()
            .max_rect(Rect::from_min_max(
                Pos2::new(end.x + 14.0, rect.top()),
                Pos2::new(rect.right() - 8.0, rect.bottom() - 1.0),
            ))
            .layout(Layout::right_to_left(Align::Center)),
    );
    right.spacing_mut().item_spacing.x = 6.0;
    let resp = flat_button(&mut right, k, Some(icon::LAYOUT), "Layout", true, false);
    egui::Popup::menu(&resp).show(|ui| {
        if ui.button("Reset layout").clicked() {
            *reset = true;
            ui.close();
        }
    });
    if game {
        right.disable();
    }
    let w = (right.available_width() - 8.0).clamp(120.0, 260.0);
    let resp = widgets::search(&mut right, k, &mut st.command_search, "Search", w);
    if right
        .ctx()
        .data_mut(|d| d.remove_temp::<bool>(egui::Id::new(FOCUS_SEARCH)))
        == Some(true)
    {
        resp.request_focus();
    }
    let resp = if resp.has_focus() {
        resp
    } else {
        let keys = st.keys.text(Action::FocusSearch);
        let what = "Commands, objects and characters";
        resp.on_hover_text(if keys.is_empty() {
            what.to_owned()
        } else {
            format!("{what} ({keys})")
        })
    };
    command_results(right.ctx(), k, st, &resp);
}

/// The flag the Search key leaves for the top bar to read.
const FOCUS_SEARCH: &str = "focus-command-search";

/// Has the top bar put the cursor in its search field on its next draw.
pub fn focus_search(ctx: &egui::Context) {
    ctx.data_mut(|d| d.insert_temp(egui::Id::new(FOCUS_SEARCH), true));
}

/// One thing the search box found: what it is called, where it belongs,
/// its key, and what picking it does.
struct Found {
    glyph: &'static str,
    color: egui::Color32,
    name: String,
    keys: String,
    pick: Pick,
}

enum Pick {
    Action(crate::keymap::Action),
    Object(crate::scene::ObjectId),
    Card(std::path::PathBuf),
}

/// What the search box finds, under it while it is being typed in: the
/// commands, the scene's objects and the project's characters.
fn command_results(ctx: &egui::Context, k: &Look, st: &mut State, resp: &egui::Response) {
    use crate::keymap::{Group, ACTIONS};
    let query = st.command_search.trim().to_lowercase();
    if !resp.has_focus() || query.is_empty() {
        return;
    }
    let mut groups: Vec<(&str, Vec<Found>)> = Vec::new();
    let commands: Vec<Found> = ACTIONS
        .iter()
        .filter(|d| d.group != Group::Fly && d.name.to_lowercase().contains(&query))
        .map(|d| Found {
            glyph: "",
            color: k.t.text_dim,
            name: d.name.to_owned(),
            keys: st.keys.text(d.action),
            pick: Pick::Action(d.action),
        })
        .collect();
    groups.push(("Commands", commands));
    {
        let scene = st.doc.scene();
        let objects: Vec<Found> = scene
            .objects()
            .iter()
            .filter(|o| o.name.to_lowercase().contains(&query))
            .map(|o| Found {
                glyph: o.content.glyph(),
                color: st.library.color_of(&o.content),
                name: o.name.clone(),
                keys: String::new(),
                pick: Pick::Object(o.id),
            })
            .collect();
        groups.push(("In the scene", objects));
        let cards: Vec<Found> = st
            .library
            .characters
            .iter()
            .filter(|c| c.name.to_lowercase().contains(&query))
            .map(|c| Found {
                glyph: crate::kinds::Kind::Character.glyph(),
                color: if c.male {
                    crate::kinds::Kind::MALE
                } else {
                    crate::kinds::Kind::Character.color()
                },
                name: c.name.clone(),
                keys: "Add to scene".to_owned(),
                pick: Pick::Card(c.file.clone()),
            })
            .collect();
        groups.push(("Characters", cards));
    }
    groups.retain(|(_, list)| !list.is_empty());
    let total: usize = groups.iter().map(|(_, l)| l.len()).sum();
    // The highlighted one moves with the arrow keys; Enter picks it.
    let at_id = egui::Id::new("command search at");
    let mut at = ctx.data(|d| d.get_temp::<usize>(at_id)).unwrap_or(0);
    ctx.input(|i| {
        if i.key_pressed(egui::Key::ArrowDown) {
            at += 1;
        }
        if i.key_pressed(egui::Key::ArrowUp) {
            at = at.saturating_sub(1);
        }
    });
    at = at.min(total.saturating_sub(1));
    let enter = ctx.input(|i| i.key_pressed(egui::Key::Enter));
    let rect = resp.rect;
    let width = rect.width().max(320.0);
    let mut picked = None;
    egui::Area::new(egui::Id::new("command search results"))
        .order(egui::Order::Foreground)
        .fixed_pos(egui::Pos2::new(rect.right() - width, rect.bottom() + 4.0))
        .show(ctx, |ui| {
            egui::Frame::popup(ui.style()).show(ui, |ui| {
                ui.set_width(width - 12.0);
                if total == 0 {
                    ui.label(egui::RichText::new("No results").color(k.t.text_dim));
                    return;
                }
                let mut n = 0;
                for (heading, list) in &groups {
                    ui.label(egui::RichText::new(*heading).font(k.small()).color(k.t.text_dim));
                    for found in list.iter().take(8) {
                        let on = n == at;
                        let (row, hit) = ui
                            .allocate_exact_size(egui::Vec2::new(ui.available_width(), k.d.row), egui::Sense::click());
                        if on || hit.hovered() {
                            ui.painter()
                                .rect_filled(row, k.radius(), if on { k.t.select } else { k.t.hover });
                        }
                        let mut x = row.left() + 8.0;
                        if !found.glyph.is_empty() {
                            widgets::glyph(
                                ui.painter(),
                                k,
                                egui::Pos2::new(x + 7.0, row.center().y),
                                found.glyph,
                                14.0,
                                found.color,
                            );
                            x += 22.0;
                        }
                        let text = if on { k.t.text_bright } else { k.t.text };
                        widgets::label(ui.painter(), k, egui::Pos2::new(x, row.center().y), &found.name, text);
                        ui.painter().text(
                            egui::Pos2::new(row.right() - 8.0, row.center().y),
                            egui::Align2::RIGHT_CENTER,
                            &found.keys,
                            k.small(),
                            k.t.text_dim,
                        );
                        if hit.clicked() || (on && enter) {
                            picked = Some(n);
                        }
                        n += 1;
                    }
                    ui.add_space(4.0);
                }
            });
        });
    ctx.data_mut(|d| d.insert_temp(at_id, at));
    let Some(picked) = picked else { return };
    let Some(found) = groups.iter().flat_map(|(_, l)| l.iter().take(8)).nth(picked) else {
        return;
    };
    match &found.pick {
        Pick::Action(action) => st.act(*action, ctx),
        Pick::Object(id) => {
            st.doc.select_many(&[*id]);
            st.focus_pending = Some(*id);
        }
        Pick::Card(card) => st.run(crate::state::Command::AddCard(card.clone())),
    }
    st.command_search.clear();
    resp.surrender_focus();
}

/// Minimise, maximise or restore, and close, at the title bar's right end,
/// flat as in Unreal; close turns red under the pointer. `width` is that of
/// one button.
fn window_buttons(ui: &mut Ui, k: &Look, width: f32) {
    let t = &k.t;
    let h = ui.available_height();
    let maximized = ui.input(|i| i.viewport().maximized.unwrap_or(false));
    let restore = if maximized { icon::CORNERS_IN } else { icon::SQUARE };
    let buttons = [
        (icon::X, "Close", egui::ViewportCommand::Close),
        (
            restore,
            if maximized { "Restore" } else { "Maximise" },
            egui::ViewportCommand::Maximized(!maximized),
        ),
        (icon::MINUS, "Minimise", egui::ViewportCommand::Minimized(true)),
    ];
    ui.spacing_mut().item_spacing.x = 0.0;
    for (i, (glyph_name, tip, command)) in buttons.into_iter().enumerate() {
        let (rect, resp) = ui.allocate_exact_size(Vec2::new(width, h), Sense::click());
        let resp = resp.on_hover_text(tip);
        let close = i == 0;
        let p = ui.painter();
        if resp.hovered() {
            let fill = if close {
                Color32::from_rgb(0xc4, 0x2b, 0x1c)
            } else {
                t.control
            };
            p.rect_filled(rect, 0.0, fill);
        }
        let color = if resp.hovered() { Color32::WHITE } else { t.text };
        glyph(p, k, rect.center(), glyph_name, 14.0, color);
        if resp.clicked() {
            ui.ctx().send_viewport_cmd(command);
        }
    }
}

/// The window's edges and corners resize it, now that the system frame is
/// gone; a thin border shows where the window ends while it is not
/// maximised.
pub fn window_edges(ctx: &egui::Context, k: &Look) {
    use egui::{CursorIcon, ResizeDirection as D};
    if ctx.input(|i| i.viewport().maximized.unwrap_or(false) || i.viewport().fullscreen.unwrap_or(false)) {
        return;
    }
    let screen = ctx.content_rect();
    let painter = ctx.layer_painter(egui::LayerId::new(
        egui::Order::Foreground,
        egui::Id::new("window border"),
    ));
    painter.rect_stroke(
        screen.shrink(0.5),
        0.0,
        Stroke::new(1.0, k.t.border),
        egui::StrokeKind::Inside,
    );
    let grip = 5.0;
    let corner = 12.0;
    let (l, r, top, b) = (screen.left(), screen.right(), screen.top(), screen.bottom());
    let zones = [
        (
            Rect::from_min_max(Pos2::new(l, top), Pos2::new(l + corner, top + corner)),
            D::NorthWest,
            CursorIcon::ResizeNorthWest,
        ),
        (
            Rect::from_min_max(Pos2::new(r - corner, top), Pos2::new(r, top + corner)),
            D::NorthEast,
            CursorIcon::ResizeNorthEast,
        ),
        (
            Rect::from_min_max(Pos2::new(l, b - corner), Pos2::new(l + corner, b)),
            D::SouthWest,
            CursorIcon::ResizeSouthWest,
        ),
        (
            Rect::from_min_max(Pos2::new(r - corner, b - corner), Pos2::new(r, b)),
            D::SouthEast,
            CursorIcon::ResizeSouthEast,
        ),
        (
            Rect::from_min_max(Pos2::new(l, top), Pos2::new(r, top + grip)),
            D::North,
            CursorIcon::ResizeNorth,
        ),
        (
            Rect::from_min_max(Pos2::new(l, b - grip), Pos2::new(r, b)),
            D::South,
            CursorIcon::ResizeSouth,
        ),
        (
            Rect::from_min_max(Pos2::new(l, top), Pos2::new(l + grip, b)),
            D::West,
            CursorIcon::ResizeWest,
        ),
        (
            Rect::from_min_max(Pos2::new(r - grip, top), Pos2::new(r, b)),
            D::East,
            CursorIcon::ResizeEast,
        ),
    ];
    let layer = egui::LayerId::new(egui::Order::Foreground, egui::Id::new("window edges"));
    for (i, (rect, direction, cursor)) in zones.into_iter().enumerate() {
        let resp = egui::Area::new(egui::Id::new(("window edge", i)))
            .order(egui::Order::Foreground)
            .fixed_pos(rect.min)
            .show(ctx, |ui| {
                ui.set_min_size(rect.size());
                ui.interact(
                    Rect::from_min_size(ui.min_rect().min, rect.size()),
                    ui.id(),
                    Sense::drag(),
                )
            })
            .inner;
        let _ = layer;
        if resp.hovered() || resp.dragged() {
            ctx.set_cursor_icon(cursor);
        }
        if resp.drag_started() {
            ctx.send_viewport_cmd(egui::ViewportCommand::BeginResize(direction));
        }
    }
}

fn menus(ui: &mut Ui, k: &Look, st: &mut State, dock: &mut DockState<Panel>, reset: &mut bool) {
    // The menu bar resets the spacing; give the titles room again.
    ui.spacing_mut().button_padding = Vec2::new(7.0, 4.0);
    ui.spacing_mut().item_spacing.x = 0.0;
    let item = |ui: &mut Ui, text: &str, keys: &str| ui.add(egui::Button::new(text).shortcut_text(keys));
    ui.menu_button("File", |ui| {
        let mut chosen = None;
        let key = |action: Action| st.keys.text(action);
        for (text, keys, command) in [
            ("New project", key(Action::NewProject), Command::NewProject),
            ("Open project", key(Action::OpenProject), Command::OpenProject(None)),
            ("Save", key(Action::Save), Command::Save),
            ("Save as", key(Action::SaveAs), Command::SaveAs),
            ("Import project", String::new(), Command::ImportProject),
            ("Export project", String::new(), Command::ExportProject),
            ("Set project icon", String::new(), Command::SetIcon),
            ("Close project", String::new(), Command::ProjectSelector),
            ("Quit", key(Action::Quit), Command::Quit),
        ] {
            if matches!(text, "Save" | "Import project" | "Set project icon") {
                ui.separator();
            }
            if item(ui, text, &keys).clicked() {
                chosen = Some(command);
            }
            if text == "Open project" {
                ui.menu_button("Open recent", |ui| {
                    let recent: Vec<_> = st
                        .settings
                        .recent_projects
                        .iter()
                        .map(|r| r.path.clone())
                        .filter(|p| *p != st.project.root)
                        .collect();
                    if recent.is_empty() {
                        ui.label(egui::RichText::new("No other projects yet").color(k.t.text_dim));
                    }
                    for path in recent {
                        let name = path.file_name().unwrap_or_default().to_string_lossy().into_owned();
                        if ui.button(name).on_hover_text(path.display().to_string()).clicked() {
                            chosen = Some(Command::OpenProject(Some(path)));
                        }
                    }
                });
            }
            if text == "Open project" {
                ui.separator();
                if ui.button("New scene").clicked() {
                    chosen = Some(Command::NewScene);
                }
                ui.menu_button("Open scene", |ui| {
                    for rel in st.project.scenes() {
                        let on = rel == st.project.file.scene;
                        if widgets::check_item(ui, k, on, crate::project::Project::scene_name(&rel), "").clicked() {
                            chosen = Some(Command::OpenScene(rel.clone()));
                        }
                    }
                });
                if ui.button("Add template").clicked() {
                    st.add_template_open = true;
                    ui.close();
                }
            }
            if text == "Save as" {
                ui.separator();
                ui.menu_button("Import", |ui| {
                    for (text, keys, command) in [
                        ("Card", key(Action::ImportCard), Command::ImportCard),
                        ("From library", String::new(), Command::ImportFromPackage),
                        ("Animations from a file", String::new(), Command::ImportAnimationFile),
                        ("Animations from library", String::new(), Command::ImportAnimations),
                        ("Voice lines", String::new(), Command::GameVoices),
                    ] {
                        if item(ui, text, &keys).clicked() {
                            chosen = Some(command);
                        }
                    }
                });
            }
        }
        if let Some(command) = chosen {
            st.ask(command, ui.ctx());
            ui.close();
        }
    });
    ui.menu_button("Edit", |ui| {
        let chosen = st.doc.selected.is_some();
        let any = !st.doc.scene().objects().is_empty();
        for (text, enabled, action) in [
            ("Undo", st.doc.can_undo(), Action::Undo),
            ("Redo", st.doc.can_redo(), Action::Redo),
            ("Copy", chosen, Action::Copy),
            ("Cut", chosen, Action::Cut),
            ("Paste", !st.scene_clipboard.objects.is_empty(), Action::Paste),
            ("Duplicate", chosen, Action::Duplicate),
            ("Rename", chosen, Action::Rename),
            ("Hide or show", chosen, Action::ToggleHidden),
            ("Delete", chosen, Action::Delete),
            ("Select all", any, Action::SelectAll),
            ("Select none", chosen, Action::SelectNone),
        ] {
            if matches!(text, "Copy" | "Select all") {
                ui.separator();
            }
            let button = egui::Button::new(text).shortcut_text(st.keys.text(action));
            if ui.add_enabled(enabled, button).clicked() {
                st.act(action, ui.ctx());
                ui.close();
            }
        }
        ui.separator();
        let project = !st.project.is_none();
        if ui.add_enabled(project, egui::Button::new("Project Settings")).clicked() {
            st.project_settings_open = true;
            ui.close();
        }
        if item(ui, "Editor Preferences", &st.keys.text(Action::Preferences)).clicked() {
            st.preferences_open = true;
            ui.close();
        }
    });
    ui.menu_button("Add", |ui| panels::add_items(ui, k, st));
    ui.menu_button("View", |ui| {
        let key = |action: Action| st.keys.text(action);
        let (tools, maximise, palette, inputs, icons, spaces) = (
            key(Action::ViewportTools),
            key(Action::Maximise),
            key(Action::ModeTools),
            key(Action::ShowInputs),
            key(Action::ObjectIcons),
            key(Action::FlagSpaces),
        );
        if widgets::check_item(ui, k, !st.overlays_hidden, "Viewport tools", &tools).clicked() {
            st.overlays_hidden = !st.overlays_hidden;
        }
        if widgets::check_item(ui, k, st.maximised, "Maximise viewport", &maximise).clicked() {
            st.maximised = !st.maximised;
        }
        if widgets::check_item(ui, k, st.settings.show_inputs, "Show inputs", &inputs).clicked() {
            st.act(Action::ShowInputs, ui.ctx());
        }
        if widgets::check_item(ui, k, !st.icons_hidden, "Object icons", &icons).clicked() {
            st.icons_hidden = !st.icons_hidden;
        }
        if widgets::check_item(ui, k, st.settings.flag_spaces, "Flag spaces", &spaces).clicked() {
            st.act(Action::FlagSpaces, ui.ctx());
        }
        ui.separator();
        if widgets::check_item(ui, k, st.palette_open, "Mode tools", &palette).clicked() {
            st.palette_open = !st.palette_open;
        }
        if widgets::check_item(ui, k, st.rail == Rail::Named, "Mode names", "").clicked() {
            st.rail = if st.rail == Rail::Named {
                Rail::Icons
            } else {
                Rail::Named
            };
        }
        ui.separator();
        ui.label(egui::RichText::new("Modes").font(k.small()).color(k.t.text_dim));
        for (i, mode) in MODES.iter().enumerate() {
            let text = format!("{} mode", mode.name);
            let keys = st.keys.text(Action::Mode(i as u8));
            if widgets::check_item(ui, k, st.mode == i, &text, &keys).clicked() {
                st.mode = i;
                st.palette_open = true;
            }
        }
    });
    ui.menu_button("Window", |ui| {
        for panel in Panel::ALL {
            let found = dock.find_tab(&panel);
            if widgets::check_item(ui, k, found.is_some(), panel.title(), "").clicked() {
                // A panel already open comes to the front of its tabs.
                match found {
                    Some(path) => {
                        let _ = dock.set_active_tab(path);
                    }
                    None => panels::open(dock, panel),
                }
                ui.close();
            }
        }
        ui.separator();
        if item(ui, "Packages", &st.keys.text(Action::Packages)).clicked() {
            st.ask(Command::Packages, ui.ctx());
            ui.close();
        }
        ui.separator();
        if ui.button("Reset layout").clicked() {
            *reset = true;
            ui.close();
        }
    });
    ui.menu_button("Help", |ui| {
        if item(ui, "Keyboard shortcuts", &st.keys.text(Action::Shortcuts)).clicked() {
            st.shortcuts_open = true;
            ui.close();
        }
        ui.separator();
        if ui.button("Report a problem").clicked() {
            ui.ctx().open_url(egui::OpenUrl::new_tab(crate::about::ISSUES));
            ui.close();
        }
        if ui.button("Check for updates").clicked() {
            check_updates(st);
            ui.close();
        }
        ui.separator();
        if ui.button("About Renkatsu").clicked() {
            st.about_open = true;
            ui.close();
        }
    });
}

/// Help, Check for updates: asks again, and says what is known now.
fn check_updates(st: &mut State) {
    if !st.settings.check_updates {
        st.log.info("Update checks are off in Editor Preferences");
        return;
    }
    st.fetch_feed();
    match &st.update {
        Some(release) => {
            let text = format!("Renkatsu {} is out: {}", release.version, release.url);
            st.log.info(text);
        }
        None => st.log.info("Checking for updates"),
    }
}

/// A button of the play controls, across.
const PLAY_CELL: f32 = 30.0;

/// How much of the menu row the play controls take, from one divider to
/// the other.
fn play_width(st: &State) -> f32 {
    let muted = if st.doc.scene().sound.play { 0.0 } else { 16.0 };
    PLAY_CELL * 3.0 + 2.0 * 3.0 + 20.0 + muted + 16.0
}

/// Unreal 5's play controls, in the middle of the menu row: flat icon buttons
/// with no box around them, a soft background only on hover or while
/// held, thin dividers either side of the group, and which physics moves
/// and the scene's sound behind a vertical three-dot button. Play is
/// green; pause and stop stay grey while nothing runs, and stop turns red
/// once it does.
/// A character playing alone counts as playing, as in the transports.
/// `from` is the middle of the divider before them.
fn play_group(ui: &mut Ui, k: &Look, st: &mut State, from: Pos2) {
    let t = &k.t;
    let cell = Vec2::new(PLAY_CELL, k.d.row + 2.0);
    let dots_w = 20.0;
    let gap = 2.0;
    // A small crossed speaker beside the dots while the scene is muted.
    let muted = !st.doc.scene().sound.play;
    let mute_w = if muted { 16.0 } else { 0.0 };
    let size = Vec2::new(play_width(st) - 16.0, cell.y);
    let group = Rect::from_min_size((from + Vec2::new(8.0, -size.y / 2.0)).round(), size);
    // While a game plays the scene's own controls rest.
    let game = st.game.is_some();
    let running = !game && (playing(st) || st.playback != Playback::Stopped);
    {
        let p = ui.painter();
        for x in [group.left() - 8.0, group.right() + 8.0] {
            hair_v(p, x, group.top() + 4.0, group.bottom() - 4.0, t.border);
        }
    }
    let tips = [
        st.keys.tip("Play", Action::PlayPause),
        st.keys.tip("Pause", Action::PlayPause),
        st.keys.tip("Stop", Action::Stop),
        "Simulation and sound".to_owned(),
    ];
    let mut x = group.left();
    for (i, tip) in tips.into_iter().enumerate() {
        let w = if i == 3 { dots_w } else { cell.x };
        let rect = Rect::from_min_size(Pos2::new(x, group.top()), Vec2::new(w, cell.y));
        x += w + gap;
        let resp = ui
            .interact(rect, ui.id().with(("play", i)), Sense::click())
            .on_hover_text(tip);
        if resp.clicked() {
            match i {
                0 => press(st, Press::Play),
                1 => press(st, Press::Pause),
                2 => press(st, Press::Stop),
                _ => {}
            }
        }
        let p = ui.painter();
        let held =
            !game && ((i == 0 && playing(st)) || (i == 1 && st.playback == Playback::Paused && st.solo.is_none()));
        if held {
            p.rect_filled(rect, k.radius(), t.control);
        } else if resp.hovered() {
            p.rect_filled(rect, k.radius(), t.hover);
        }
        let c = rect.center().round();
        let idle = t.text_dim;
        match i {
            0 => play_shape(p, c, Press::Play, 1.0, t.play),
            1 => play_shape(p, c, Press::Pause, 1.0, if running { t.text_bright } else { idle }),
            2 => play_shape(p, c, Press::Stop, 1.0, if running { t.stop } else { idle }),
            _ => {
                let color = if resp.hovered() { t.text_bright } else { idle };
                for dy in [-5.0, 0.0, 5.0] {
                    p.circle_filled(c + Vec2::new(0.0, dy), 1.6, color);
                }
                if muted {
                    let at = Rect::from_min_size(Pos2::new(rect.right(), rect.top()), Vec2::new(mute_w, rect.height()));
                    glyph(p, k, at.center(), icon::SPEAKER_SLASH, 12.0, idle);
                    ui.interact(at, ui.id().with("muted"), Sense::hover())
                        .on_hover_text("Scene sounds are off");
                }
                let menu = egui::Popup::menu(&resp).close_behavior(egui::PopupCloseBehavior::CloseOnClickOutside);
                // The devices are asked for again each time the menu opens.
                if !menu.is_open() && !st.preferences_open {
                    st.audio_devices = None;
                }
                menu.show(|ui| {
                    simulation_menu(ui, k, st);
                    ui.separator();
                    sound_menu(ui, k, st);
                });
            }
        }
    }
}

/// In-Editor Simulation in the play controls' menu: one row that opens
/// the choice for all and for each thing that moves by itself.
fn simulation_menu(ui: &mut Ui, k: &Look, st: &mut State) {
    let before = st.settings.simulation;
    let shown = before.all().map_or(Simulation::MIXED, Runs::label);
    let set = &mut st.settings.simulation;
    widgets::menu_sub_set(ui, k, icon::PERSON_SIMPLE_RUN, "In-Editor Simulation", shown, |ui| {
        simulation_rows(ui, k, set)
    });
    st.settings_changed |= *set != before;
}

pub(crate) fn simulation_rows(ui: &mut Ui, k: &Look, set: &mut Simulation) {
    let options = Runs::ALL.map(Runs::label);
    let at = |runs: Runs| Runs::ALL.iter().position(|r| *r == runs);
    let all = set.all().and_then(at);
    if let Some(i) = widgets::menu_choice(ui, k, Simulation::ALL, all, &options, Simulation::MIXED) {
        *set = Simulation::of(Runs::ALL[i]);
    }
    ui.separator();
    for (name, runs) in set.rows() {
        if let Some(i) = widgets::menu_choice(ui, k, name, at(*runs), &options, "") {
            *runs = Runs::ALL[i];
        }
    }
}

/// The scene's sound in the play controls' menu: "Play scene sounds" as
/// a check item, the volumes (folded away while the sounds are off, and
/// greyed where nothing in the scene plays on them yet), "3D sound" (how
/// positioned sounds are placed, folded with the volumes), and the
/// output device, the same as Preferences sets. The switch, the volumes
/// and the placement are the scene's, saved with it and undone as its
/// other changes; the switch is a step of its own.
fn sound_menu(ui: &mut Ui, k: &Look, st: &mut State) {
    let t = &k.t;
    let mut sound = st.doc.scene().sound;
    ui.label(egui::RichText::new("Sound").font(k.small()).color(t.text_dim));
    let switched = widgets::check_item(ui, k, sound.play, "Play scene sounds", "").clicked();
    if switched {
        sound.play = !sound.play;
    }
    let off = (!sound.play).then_some("Scene sounds are off");
    // The volumes fold away while the sounds are off, and unfold again.
    let id = ui.id().with("volumes");
    let open = ui.ctx().animate_bool_with_time(id, sound.play, 0.18);
    if open > 0.0 {
        let width = 254.0;
        let full = ui
            .data(|d| d.get_temp::<f32>(id))
            .unwrap_or(6.0 * (k.field() + 4.0) + 8.0 + 6.0 * ui.spacing().item_spacing.y);
        let (shown, _) = ui.allocate_exact_size(Vec2::new(width, (full * open).round()), Sense::hover());
        let mut rows_ui =
            ui.new_child(UiBuilder::new().max_rect(Rect::from_min_size(shown.min, Vec2::new(width, full))));
        rows_ui.set_clip_rect(shown.intersect(ui.clip_rect()));
        let ui = &mut rows_ui;
        // Music and ambience come alive once a sound card plays them.
        let sequence = &st.doc.scene().sequence;
        let music = (!sequence.uses_bus(rk_audio::Bus::Music)).then_some("No music in the scene");
        let ambience = (!sequence.uses_bus(rk_audio::Bus::Ambience)).then_some("No ambience in the scene");
        let rows = [
            ("Master", &mut sound.master, None),
            ("Sounds", &mut sound.effects, None),
            ("Voices", &mut sound.voices, None),
            ("Music", &mut sound.music, music),
            ("Ambience", &mut sound.ambience, ambience),
        ];
        for (i, (name, value, unused)) in rows.into_iter().enumerate() {
            // Master stands apart from the volumes it scales.
            if i == 1 {
                ui.add_space(4.0);
            }
            let why = off.or(unused);
            let (rect, _) = ui.allocate_exact_size(Vec2::new(width, k.field() + 4.0), Sense::hover());
            let color = if why.is_some() { t.text_dim } else { t.text };
            label(
                ui.painter(),
                k,
                Pos2::new(rect.left() + 21.0, rect.center().y),
                name,
                color,
            );
            let track = Rect::from_min_max(
                Pos2::new(rect.left() + 96.0, rect.center().y - k.field() / 2.0),
                Pos2::new(rect.right() - 14.0, rect.center().y + k.field() / 2.0),
            );
            label(
                ui.painter(),
                k,
                Pos2::new(track.right() + 3.0, rect.center().y),
                "%",
                t.text_dim,
            );
            let before = (*value * 100.0).round();
            let mut percent = before;
            let mut slot = ui.new_child(UiBuilder::new().max_rect(track));
            if why.is_some() {
                slot.disable();
            }
            widgets::slider(
                &mut slot,
                k,
                track,
                ui.id().with(("volume", i)),
                &mut percent,
                (0.0, 100.0),
                1.0,
                0,
            );
            if let Some(why) = why {
                ui.interact(track, ui.id().with(("volume off", i)), Sense::hover())
                    .on_hover_text(why);
            }
            if percent != before && why.is_none() {
                *value = percent / 100.0;
            }
        }
        // How positioned sounds are placed: the game's way or Renkatsu's.
        ui.add_space(4.0);
        let (rect, _) = ui.allocate_exact_size(Vec2::new(width, k.field() + 4.0), Sense::hover());
        let color = if off.is_some() { t.text_dim } else { t.text };
        label(
            ui.painter(),
            k,
            Pos2::new(rect.left() + 21.0, rect.center().y),
            "3D sound",
            color,
        );
        let choice = Rect::from_min_max(
            Pos2::new(rect.left() + 96.0, rect.center().y - k.field() / 2.0),
            Pos2::new(rect.right() - 14.0, rect.center().y + k.field() / 2.0),
        );
        let options = SoundPlacement::ALL.map(SoundPlacement::label);
        let mut chosen = SoundPlacement::ALL
            .iter()
            .position(|p| *p == sound.placement)
            .unwrap_or(1);
        let mut slot = ui.new_child(UiBuilder::new().max_rect(choice));
        if off.is_some() {
            slot.disable();
        }
        widgets::segmented(&mut slot, k, choice, ui.id().with("3d sound"), &mut chosen, &options);
        if off.is_none() {
            sound.placement = SoundPlacement::ALL[chosen];
        }
        let used = ui.min_rect().height();
        ui.data_mut(|d| d.insert_temp(id, used));
    }
    widgets::menu_sub(ui, k, icon::SPEAKER_HIFI, "Output", |ui| output_items(ui, k, st));
    if switched {
        st.doc.switch_sound(sound.play);
    } else if sound != st.doc.scene().sound {
        let held = ui.input(|i| i.pointer.any_down());
        st.doc.edit_sound(sound, held);
    }
}

/// The output devices sound can play through, as Preferences, Sound,
/// Output offers them: the system's default first.
fn output_items(ui: &mut Ui, k: &Look, st: &mut State) {
    let devices = st.audio_devices.get_or_insert_with(rk_audio::output_devices).clone();
    let mut chosen = st.settings.audio_device.clone();
    if widgets::check_item(ui, k, chosen.is_none(), "System default", "").clicked() {
        chosen = None;
    }
    for d in &devices {
        if widgets::check_item(ui, k, chosen.as_ref() == Some(&d.id), &d.name, "").clicked() {
            chosen = Some(d.id.clone());
        }
    }
    if chosen != st.settings.audio_device {
        st.settings.audio_device = chosen.clone();
        st.audio.set_device(chosen);
        st.settings_changed = true;
        ui.close();
    }
}

pub fn status_bar(ui: &mut Ui, k: &Look, st: &mut State) {
    let t = &k.t;
    let rect = ui.max_rect();
    let p = ui.painter();
    hair_h(p, rect.left(), rect.right(), rect.top(), t.divider);
    let y = rect.center().y + 0.5;
    let small =
        |x: f32, align: Align2, text: &str, color: Color32| p.text(Pos2::new(x, y), align, text, k.small(), color);

    let (tool_glyph, tool, _) = TOOLS[st.tool];
    glyph(p, k, Pos2::new(rect.left() + 17.0, y), tool_glyph, 13.0, t.text);
    let mut x = small(rect.left() + 29.0, Align2::LEFT_CENTER, tool, t.text).right();
    let game = crate::game::playing(st).then(|| crate::game::paused(st));
    if game.is_some() || st.playback != Playback::Stopped {
        let text = match (game, st.playback) {
            (Some(false), _) => "Game playing",
            (Some(true), _) => "Game paused",
            (None, Playback::Playing) => "Scene playing",
            (None, _) => "Scene paused",
        };
        p.circle_filled(Pos2::new(x + 22.0, y), 3.0, t.accent);
        x = small(x + 31.0, Align2::LEFT_CENTER, text, t.text).right();
    }
    // The Console's switch: its icon, the warnings and errors counted and
    // the log's last line.
    let said = st.said.clone().and_then(|s| s.opacity().map(|o| (s, o)));
    x += 12.0;
    hair_v(p, x, rect.top() + 6.0, rect.bottom() - 5.0, t.border);
    let start = x + 6.0;
    let count = |level: usize| {
        let problems = st.story.problems().filter(|(_, d)| level == 2 - usize::from(d.warning));
        st.log.lines.iter().filter(|l| l.0 == level).count() + problems.count()
    };
    let color = if st.console_open { t.text_bright } else { t.text_dim };
    glyph(p, k, Pos2::new(start + 12.0, y), Panel::Console.glyph(), 14.0, color);
    x = start + 22.0;
    for (level, mark, tint) in [(1, icon::WARNING, t.accent), (2, icon::X_CIRCLE, t.stop)] {
        let n = count(level);
        if n > 0 {
            glyph(p, k, Pos2::new(x + 9.0, y), mark, 13.0, tint);
            x = small(x + 18.0, Align2::LEFT_CENTER, &n.to_string(), t.text).right() + 2.0;
        }
    }
    // Not the news the middle of the bar is saying.
    let news = said.as_ref().is_some_and(|(s, _)| s.lines == st.log.lines.len());
    if let Some(line) = st.log.lines.last().filter(|_| !news) {
        let tint = [t.text_dim, t.accent, t.stop][line.0.min(2)];
        let galley = p.layout_no_wrap(line.2.clone(), k.small(), tint);
        let room = rect.center().x - 190.0 - x - 6.0;
        let clip = Rect::from_min_max(Pos2::new(x, rect.top()), Pos2::new(x + room.max(0.0), rect.bottom()));
        p.with_clip_rect(clip)
            .galley(Pos2::new(x + 4.0, y - galley.size().y / 2.0), galley.clone(), tint);
        x += (galley.size().x + 4.0).min(room.max(0.0));
    }
    let hit = Rect::from_min_max(
        Pos2::new(start, rect.top() + 2.0),
        Pos2::new(x + 4.0, rect.bottom() - 1.0),
    );
    let resp = ui
        .interact(hit, ui.id().with("console switch"), Sense::click())
        .on_hover_text("Console");
    if resp.hovered() {
        p.rect_filled(hit, k.radius(), Color32::from_white_alpha(10));
    }
    if resp.clicked() {
        st.console_asked = true;
    }

    // The work in the background, in the middle of the bar.
    crate::jobs::status_line(ui, k, &st.jobs, rect);
    // What was just done, in the same place.
    if let Some((said, opacity)) = said {
        ui.ctx().request_repaint();
        let mut p = p.clone();
        p.set_opacity(opacity);
        let x = rect.center().x - 170.0;
        let (mark, tint) = match said.wrong {
            true => (icon::X_CIRCLE, t.stop),
            false => (icon::CHECK, t.play),
        };
        glyph(&p, k, Pos2::new(x, y), mark, 14.0, tint);
        p.text(
            Pos2::new(x + 12.0, y),
            Align2::LEFT_CENTER,
            &said.text,
            k.small(),
            t.text,
        );
    }

    let mut x = rect.right() - 12.0;
    // A newer Renkatsu, as the check at start found: a click installs it,
    // and once it is installed restarts into it.
    if let Some(release) = &st.update {
        let (text, color, busy) = match &st.updating {
            None => (format!("Renkatsu {} is out", release.version), t.accent, false),
            Some(u) if u.failed.is_some() => (u.text(), t.stop, false),
            Some(u) => (u.text(), if u.busy() { t.text_dim } else { t.accent }, u.busy()),
        };
        let r = small(x, Align2::RIGHT_CENTER, &text, color);
        let mut resp = ui.interact(r.expand(4.0), ui.id().with("update"), egui::Sense::click());
        if !busy && resp.hovered() {
            ui.ctx().set_cursor_icon(egui::CursorIcon::PointingHand);
        }
        resp = match st.updating.as_ref().and_then(|u| u.failed.clone()) {
            Some(why) => resp.on_hover_text(why),
            None if st.updating.is_none() => resp.on_hover_text("Install Update"),
            None => resp,
        };
        if resp.clicked() && !busy {
            st.update_clicked(ui.ctx());
        }
        x = r.left() - 12.0;
        hair_v(p, x, rect.top() + 6.0, rect.bottom() - 5.0, t.border);
        x -= 12.0;
    }
    for text in [
        if st.settings.frame_rate.continuous() && st.frame_time > 0.0 {
            format!("{:.0} fps", 1.0 / st.frame_time)
        } else {
            "Power saving".to_owned()
        },
        pipeline(st.doc.scene().look).name.to_owned(),
        match st
            .doc
            .scene()
            .objects()
            .iter()
            .filter(|o| o.kind() == Kind::Character)
            .count()
        {
            0 => "No characters".to_owned(),
            1 => "1 character".to_owned(),
            n => format!("{n} characters"),
        },
    ] {
        x = small(x, Align2::RIGHT_CENTER, &text, t.text_dim).left() - 12.0;
        hair_v(p, x, rect.top() + 6.0, rect.bottom() - 5.0, t.border);
        x -= 12.0;
    }
}

/// The mode rail as part of the window, down its left edge.
pub fn window_rail(ui: &mut Ui, k: &Look, st: &mut State) {
    let rect = ui.max_rect();
    hair_v(ui.painter(), rect.right() - 1.0, rect.top(), rect.bottom(), k.t.divider);
    let inner = Rect::from_min_max(rect.min, Pos2::new(rect.right() - 1.0, rect.bottom()));
    viewport::rail(ui, k, st, inner, RailShape::Stacked);
}

/// Width of the window rail, with its dividing line.
pub fn window_rail_width(k: &Look, st: &State) -> f32 {
    viewport::rail_width(k, st, RailShape::Stacked) + 1.0
}
