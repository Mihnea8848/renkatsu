// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The docked panels and Unity's default layout: the viewport large at the
//! top left, Outliner over Properties on the right, Content, Console and
//! Timeline along the bottom. The Outliner shows the scene model's tree,
//! the Content panel the cards on disk and the Console the editor's log.

use crate::design::{Tabs, Tree};
use crate::editor::Place as StoryPlace;
use crate::kinds::Kind;
use crate::properties;
use crate::scene::{ObjectId, Place};
use crate::state::{Command, Look, State};
use crate::viewport;
use crate::widgets::{self, bar_divider, flat_button, glyph, hair_h, hair_v, icon_button, label};
use egui::{Align, Align2, Color32, Layout, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, UiBuilder, Vec2};
use egui_dock::{DockState, NodeIndex, TabViewer};
use egui_phosphor::regular as icon;
use std::path::PathBuf;

#[derive(Debug, Clone, Copy, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
pub enum Panel {
    Viewport,
    Outliner,
    Properties,
    Content,
    Console,
    Timeline,
    TimesOfDay,
    Story,
}

impl Panel {
    pub const ALL: [Panel; 8] = [
        Panel::Viewport,
        Panel::Outliner,
        Panel::Properties,
        Panel::Content,
        Panel::Console,
        Panel::Timeline,
        Panel::TimesOfDay,
        Panel::Story,
    ];

    pub fn title(self) -> &'static str {
        match self {
            Panel::Viewport => "Viewport",
            Panel::Outliner => "Outliner",
            Panel::Properties => "Properties",
            Panel::Content => "Content",
            Panel::Console => "Console",
            Panel::Timeline => "Timeline",
            Panel::TimesOfDay => "Times of Day",
            Panel::Story => "Story",
        }
    }

    pub fn glyph(self) -> &'static str {
        match self {
            Panel::Viewport => icon::CUBE_FOCUS,
            Panel::Outliner => icon::TREE_STRUCTURE,
            Panel::Properties => icon::SLIDERS_HORIZONTAL,
            Panel::Content => icon::FOLDER_SIMPLE,
            Panel::Console => icon::TERMINAL_WINDOW,
            Panel::Timeline => icon::FILM_STRIP,
            Panel::TimesOfDay => icon::SUN_HORIZON,
            Panel::Story => icon::BOOK_OPEN_TEXT,
        }
    }
}

/// Where the panels' layout is kept between runs: beside the settings.
fn layout_path() -> Option<PathBuf> {
    Some(crate::settings::Settings::path()?.with_file_name("layout.toml"))
}

/// The layout the panels were left in, when it was kept and still shows
/// the viewport.
pub fn saved_layout() -> Option<DockState<Panel>> {
    read_layout(&std::fs::read_to_string(layout_path()?).ok()?)
}

/// A tab of a kept layout: `None` for a panel there is no longer, such as
/// the Animator.
struct Kept(Option<Panel>);

impl<'de> serde::Deserialize<'de> for Kept {
    fn deserialize<D: serde::Deserializer<'de>>(d: D) -> Result<Self, D::Error> {
        let name = String::deserialize(d)?;
        Ok(Kept(Panel::ALL.into_iter().find(|p| format!("{p:?}") == name)))
    }
}

/// A kept layout without the panels there are no longer, when it still
/// shows the viewport.
fn read_layout(text: &str) -> Option<DockState<Panel>> {
    let kept: DockState<Kept> = toml::from_str(text).ok()?;
    let mut dock = kept.filter_map_tabs(|tab| tab.0);
    // A group whose shown tab was dropped shows its first.
    for (_, leaf) in dock.iter_leaves_mut() {
        if leaf.active.0 >= leaf.tabs.len() {
            leaf.active = egui_dock::TabIndex(0);
        }
    }
    dock.find_tab(&Panel::Viewport).is_some().then_some(dock)
}

/// Keeps the panels' layout for the next run.
pub fn save_layout(dock: &DockState<Panel>) -> anyhow::Result<()> {
    let path = layout_path().ok_or_else(|| anyhow::anyhow!("no configuration folder"))?;
    if let Some(dir) = path.parent() {
        std::fs::create_dir_all(dir)?;
    }
    // TOML, as it keeps the sizes not set yet (NaN), which JSON cannot.
    std::fs::write(&path, toml::to_string(dock)?)?;
    Ok(())
}

/// Unity's arrangement, with the viewport given as much room as the side
/// and bottom panels can spare.
/// `share` is the viewport's share of the height.
pub fn default_layout(bottom: Panel, share: f32) -> DockState<Panel> {
    let mut state = DockState::new(vec![Panel::Viewport]);
    let surface = state.main_surface_mut();
    let [left, right] = surface.split_right(NodeIndex::root(), 0.795, vec![Panel::Outliner]);
    surface.split_below(right, 0.30, vec![Panel::Properties]);
    // The Console opens from the status bar.
    let mut tabs = vec![Panel::Content, Panel::Timeline, Panel::TimesOfDay];
    if bottom == Panel::Console {
        tabs.insert(1, Panel::Console);
    }
    let active = tabs.iter().position(|p| *p == bottom).unwrap_or(0);
    let [top, below] = surface.split_below(left, share, tabs);
    let path = |node| egui_dock::NodePath {
        surface: egui_dock::SurfaceIndex::main(),
        node,
    };
    if let Ok(leaf) = state.leaf_mut(path(below)) {
        let _ = leaf.set_active_tab(active);
    }
    state.set_focused_node_and_surface(path(top));
    state
}

/// Opens a panel that is not shown, as Window in the menu row does.
pub fn open(state: &mut DockState<Panel>, panel: Panel) {
    if state.find_tab(&panel).is_none() {
        state.push_to_focused_leaf(panel);
    }
}

/// Brings a panel forward, and opens it among the bottom ones if it is shut.
pub fn open_below(state: &mut DockState<Panel>, panel: Panel) {
    if state.find_tab(&panel).is_none() {
        let below = [Panel::Content, Panel::Timeline];
        if let Some(tab) = below.iter().find_map(|p| state.find_tab(p)) {
            state.set_focused_node_and_surface(tab.node_path());
        }
        state.push_to_focused_leaf(panel);
    }
    if let Some(tab) = state.find_tab(&panel) {
        let _ = state.set_active_tab(tab);
    }
}

/// Where the Story panel is, when it is somewhere it may be: a tab with
/// the viewport, or as tall as the viewport and right beside it.
fn story_place(dock: &DockState<Panel>, share: f32) -> Option<StoryPlace> {
    let story = dock.find_tab(&Panel::Story)?;
    let viewport = dock.find_tab(&Panel::Viewport)?;
    if story.surface != viewport.surface {
        return None;
    }
    if story.node == viewport.node {
        return Some(StoryPlace {
            over: true,
            right: false,
            share,
        });
    }
    let split = story.node.parent()?;
    let above = std::iter::successors(viewport.node.parent(), |n| n.parent());
    let egui_dock::Node::Horizontal(sizes) = &dock[story.surface][split] else {
        return None;
    };
    let right = story.node.is_right();
    above.into_iter().any(|n| n == split).then_some(StoryPlace {
        over: false,
        right,
        share: if right { 1.0 - sizes.fraction } else { sizes.fraction },
    })
}

/// Puts the Story panel over the viewport or beside it, in front.
fn put_story(dock: &mut DockState<Panel>, place: StoryPlace) {
    if let Some(tab) = dock.find_tab(&Panel::Story) {
        dock.remove_tab(tab);
    }
    let Some(viewport) = dock.find_tab(&Panel::Viewport) else {
        return;
    };
    let rest = 1.0 - place.share.clamp(0.2, 0.8);
    let tree = &mut dock[viewport.surface];
    match (place.over, place.right) {
        (true, _) => {
            if let Ok(leaf) = tree.leaf_mut(viewport.node) {
                leaf.append_tab(Panel::Story);
            }
        }
        (_, true) => {
            tree.split_right(viewport.node, rest, vec![Panel::Story]);
        }
        (_, false) => {
            tree.split_left(viewport.node, rest, vec![Panel::Story]);
        }
    }
    if let Some(tab) = dock.find_tab(&Panel::Story) {
        let _ = dock.set_active_tab(tab);
        dock.set_focused_node_and_surface(tab.node_path());
    }
}

/// Keeps the Story panel with the viewport: a script is written while
/// looking at the scene, or takes the scene's place, and never sits in a
/// low or narrow panel. Returns whether it was moved back from elsewhere.
pub fn settle_story(dock: &mut DockState<Panel>, story: &mut crate::editor::Story) -> bool {
    let asked = std::mem::take(&mut story.asked);
    if !asked && dock.find_tab(&Panel::Story).is_none() {
        story.placed = false;
        return false;
    }
    let found = story_place(dock, story.place.share);
    match found {
        // Asked for where it already is: it only comes forward.
        Some(place) if !asked || place.over == story.place.over => {
            // Over the viewport it keeps the side it comes back to.
            story.place = StoryPlace {
                right: if place.over { story.place.right } else { place.right },
                ..place
            };
            story.placed = true;
            if asked {
                if let Some(tab) = dock.find_tab(&Panel::Story) {
                    let _ = dock.set_active_tab(tab);
                }
            }
            false
        }
        _ => {
            put_story(dock, story.place);
            !asked && std::mem::replace(&mut story.placed, true)
        }
    }
}

/// The docking style of a design: square tabs, thin dividers.
pub fn dock_style(ui: &Ui, k: &Look) -> egui_dock::Style {
    let t = &k.t;
    let mut style = egui_dock::Style::from_egui(ui.style().as_ref());
    let underline = k.d.tabs == Tabs::Underline;
    let bar = if underline { t.panel } else { t.well };
    style.tab_bar.bg_fill = bar;
    style.tab_bar.height = k.d.tab_height;
    style.tab_bar.corner_radius = egui::CornerRadius::ZERO;
    style.tab_bar.hline_color = if underline { t.line } else { bar };
    style.tab.hline_below_active_tab_name = underline;
    style.tab.spacing = 0.0;
    style.tab.tab_body.corner_radius = egui::CornerRadius::ZERO;
    style.tab.tab_body.stroke = Stroke::NONE;
    style.tab.tab_body.inner_margin = egui::Margin::ZERO;
    style.tab.tab_body.bg_fill = t.panel;
    let lit = if underline { t.panel } else { t.row_hover };
    for (state, fill, text) in [
        (&mut style.tab.active, t.panel, t.text_bright),
        (&mut style.tab.focused, t.panel, t.text_bright),
        (&mut style.tab.inactive, bar, t.text_dim),
        (&mut style.tab.hovered, lit, t.text),
        (&mut style.tab.active_with_kb_focus, t.panel, t.text_bright),
        (&mut style.tab.focused_with_kb_focus, t.panel, t.text_bright),
        (&mut style.tab.inactive_with_kb_focus, bar, t.text_dim),
    ] {
        state.corner_radius = egui::CornerRadius::ZERO;
        state.bg_fill = fill;
        state.outline_color = Color32::TRANSPARENT;
        state.text_color = text;
    }
    style.separator.width = k.d.separator;
    style.separator.extra_interact_width = 4.0;
    style.separator.color_idle = t.divider;
    style.separator.color_hovered = t.select;
    style.separator.color_dragged = t.select;
    style.main_surface_border_stroke = Stroke::NONE;
    style.main_surface_border_rounding = egui::CornerRadius::ZERO;
    style.overlay.selection_color = crate::theme::Theme::glass(t.select, 90);
    style
}

pub struct Viewer<'a> {
    pub k: &'a Look,
    pub st: &'a mut State,
    /// The tab shown in each group of tabs.
    pub active: Vec<Panel>,
    /// The panel that has the focus.
    pub focused: Panel,
    /// Where each tab's title was drawn this frame.
    pub tab_rects: Vec<(Panel, Rect)>,
}

impl TabViewer for Viewer<'_> {
    type Tab = Panel;

    fn id(&mut self, tab: &mut Panel) -> egui::Id {
        egui::Id::new(tab.title())
    }

    fn title(&mut self, tab: &mut Panel) -> egui::WidgetText {
        let k = self.k;
        let format = |font: egui::FontId| egui::TextFormat {
            font_id: font,
            color: Color32::PLACEHOLDER,
            valign: Align::Center,
            ..Default::default()
        };
        let mut job = egui::text::LayoutJob::default();
        if k.d.tab_icons {
            job.append(tab.glyph(), 2.0, format(k.icons(15.0)));
            job.append(tab.title(), 6.0, format(k.font()));
        } else {
            job.append(tab.title(), 4.0, format(k.font()));
        }
        job.append(" ", 0.0, format(k.font()));
        job.into()
    }

    fn ui(&mut self, ui: &mut Ui, tab: &mut Panel) {
        ui.spacing_mut().item_spacing = Vec2::ZERO;
        // The panel last clicked in is the one keys such as F2 act in.
        if ui.rect_contains_pointer(ui.max_rect()) && ui.input(|i| i.pointer.any_pressed()) {
            self.st.focus = *tab;
        }
        let header = self.viewport_header(ui);
        let (k, st) = (self.k, &mut *self.st);
        // A game plays on a copy: nothing done to it would last. The
        // scripts are no part of that.
        if st.game.is_some() && !matches!(tab, Panel::Viewport | Panel::Console | Panel::Story) {
            ui.disable();
        }
        match tab {
            Panel::Viewport => viewport::show(ui, k, st, header),
            Panel::Outliner => outliner(ui, k, st),
            Panel::Properties => properties::show(ui, k, st),
            Panel::Content => crate::content_panel::show(ui, k, st),
            Panel::Console => console(ui, k, st),
            Panel::Timeline => crate::timeline::tracks::show(ui, k, st),
            Panel::TimesOfDay => crate::daytime_tab::show(ui, k, st),
            Panel::Story => crate::editor::show(ui, k, st),
        }
    }

    fn on_tab_button(&mut self, tab: &mut Panel, response: &egui::Response) {
        self.tab_rects.push((*tab, response.rect));
        if !self.active.contains(tab) {
            return;
        }
        let t = &self.k.t;
        let color = if self.focused == *tab { t.select } else { t.hover };
        let r = response.rect;
        let line = match self.k.d.tabs {
            Tabs::Filled => return,
            Tabs::TopLine => Rect::from_min_max(r.min, Pos2::new(r.right(), r.top() + 2.0)),
            Tabs::Underline => Rect::from_min_max(
                Pos2::new(r.left() + 10.0, r.bottom() - 3.0),
                Pos2::new(r.right() - 10.0, r.bottom() - 1.0),
            ),
        };
        response
            .ctx
            .layer_painter(response.layer_id)
            .rect_filled(line, 0.0, color);
    }

    /// Every panel but the viewport closes; the Window menu opens it again.
    fn is_closeable(&self, tab: &Panel) -> bool {
        *tab != Panel::Viewport
    }

    fn scroll_bars(&self, _tab: &Panel) -> [bool; 2] {
        [false, false]
    }
}

impl Viewer<'_> {
    /// The free part of the tab row above the viewport, for the designs
    /// that put the selection bar there.
    fn viewport_header(&self, ui: &Ui) -> Option<Rect> {
        if !self.k.d.overlays.bar_in_header() {
            return None;
        }
        let body = ui.available_rect_before_wrap();
        let row = Rect::from_min_max(
            Pos2::new(body.left(), body.top() - self.k.d.tab_height),
            Pos2::new(body.right(), body.top() - 1.0),
        );
        let tabs_end = self
            .tab_rects
            .iter()
            .filter(|(_, r)| row.contains(r.center()))
            .map(|(_, r)| r.right())
            .fold(row.left(), f32::max);
        let free = Rect::from_min_max(Pos2::new(tabs_end + 4.0, row.top()), row.max);
        (free.width() > 240.0).then_some(free)
    }
}

/// How long something dragged waits over a tab before the tab opens.
const SPRING: f64 = 0.5;

/// Spring-loaded tabs: something dragged (a file from Content, say) and
/// held over the tab of a panel that is not shown opens that panel after
/// a moment, so the drag can go on into it. The tab fills as it waits.
pub fn spring_tabs(
    ctx: &egui::Context,
    k: &Look,
    dock: &mut DockState<Panel>,
    rects: &[(Panel, Rect)],
    active: &[Panel],
) {
    let id = egui::Id::new("rk spring tab");
    let pointer = ctx.input(|i| i.pointer.hover_pos());
    let dragging = egui::DragAndDrop::has_any_payload(ctx);
    let over = pointer
        .filter(|_| dragging)
        .and_then(|at| {
            rects
                .iter()
                .find(|(panel, r)| r.contains(at) && !active.contains(panel))
        })
        .copied();
    let now = ctx.input(|i| i.time);
    let waiting: Option<(Panel, f64)> = ctx.data(|d| d.get_temp(id));
    let since = match (over, waiting) {
        (Some((panel, _)), Some((was, since))) if was == panel => since,
        (Some((panel, _)), _) => {
            ctx.data_mut(|d| d.insert_temp(id, (panel, now)));
            now
        }
        (None, _) => {
            ctx.data_mut(|d| d.remove::<(Panel, f64)>(id));
            return;
        }
    };
    let Some((panel, rect)) = over else { return };
    let along = ((now - since) / SPRING).clamp(0.0, 1.0) as f32;
    // The tab fills from the left while it waits.
    let fill = Rect::from_min_max(rect.min, Pos2::new(rect.left() + rect.width() * along, rect.max.y));
    ctx.layer_painter(egui::LayerId::new(egui::Order::Foreground, id))
        .rect_filled(fill, 0.0, crate::theme::Theme::glass(k.t.select, 70));
    if along >= 1.0 {
        if let Some(tab) = dock.find_tab(&panel) {
            let _ = dock.set_active_tab(tab);
        }
        ctx.data_mut(|d| d.remove::<(Panel, f64)>(id));
    } else {
        ctx.request_repaint();
    }
}

/// A row of controls across the top of a panel. Returns its rectangle.
pub fn toolbar(ui: &mut Ui, k: &Look, add: impl FnOnce(&mut Ui)) -> Rect {
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row + 10.0), Sense::hover());
    let mut row = ui.new_child(
        UiBuilder::new()
            .max_rect(rect.shrink2(Vec2::new(8.0, 0.0)))
            .layout(Layout::left_to_right(Align::Center)),
    );
    row.spacing_mut().item_spacing.x = 4.0;
    add(&mut row);
    rect
}

/// A type colour lightened so it stays readable on the selection colour.
fn on_selection(color: Color32) -> Color32 {
    let mix = |c: u8| (u16::from(c) + (255 - u16::from(c)) * 7 / 10) as u8;
    Color32::from_rgb(mix(color.r()), mix(color.g()), mix(color.b()))
}

/// An object dragged in the Outliner, to move it in the tree.
#[derive(Debug, Clone, Copy)]
struct DragObject(ObjectId);

/// A card dragged out of the Content panel, to add its character.
#[derive(Debug, Clone)]
pub struct DragCard(pub PathBuf);

/// What was dropped on `rect` this frame, when it is a `T`.
pub fn dropped<T: std::any::Any + Send + Sync>(ui: &Ui, rect: Rect) -> Option<std::sync::Arc<T>> {
    if ui.rect_contains_pointer(rect) && ui.input(|i| i.pointer.any_released()) {
        egui::DragAndDrop::take_payload::<T>(ui.ctx())
    } else {
        None
    }
}

/// Whether a `T` is being dragged over `rect`.
pub fn dragged_over<T: std::any::Any + Send + Sync>(ui: &Ui, rect: Rect) -> bool {
    ui.rect_contains_pointer(rect) && egui::DragAndDrop::has_payload_of_type::<T>(ui.ctx())
}

/// One row of the Outliner. The scene itself is the first row and has no
/// object.
struct Row {
    depth: usize,
    id: Option<ObjectId>,
    kind: Kind,
    /// The icon and the type: the kind's, or the light's or effect's.
    glyph: &'static str,
    label: &'static str,
    /// The icon's colour: the kind's, blue for a man.
    color: Color32,
    name: String,
    /// The object's own visibility switch.
    visible: bool,
    /// Whether it shows, which also takes the folders around it.
    shown: bool,
    parent: bool,
    folded: bool,
    /// The bone of its parent the object is attached to, as it is shown.
    bone: Option<String>,
    /// How many map pieces a folder of them holds.
    count: Option<usize>,
}

/// What a frame of the Outliner asks for, carried out once it is drawn.
// A few live for one frame, so the size of the largest costs nothing.
#[allow(clippy::large_enum_variant)]
enum Act {
    Select(Option<ObjectId>),
    /// Add an object to the selection, or take it out.
    Toggle(ObjectId),
    /// Select an object unless it is one of several selected, before a
    /// command that acts on the selection.
    Keep(ObjectId),
    Fold(Option<ObjectId>),
    Eye(ObjectId),
    Rename(ObjectId),
    Renamed(ObjectId, String),
    Move(ObjectId, Place),
    Run(Command),
    /// An animation of the project let go on a character, where, and
    /// whether alone (Alt held).
    Animate(ObjectId, String, Pos2, bool),
}

/// The Outliner's rows: the scene, then its objects in tree order, without
/// what is folded away. A search lists every object that matches instead.
fn rows(st: &State) -> Vec<Row> {
    let scene = st.doc.scene();
    let search = st.scene_search.trim().to_lowercase();
    let mut rows = vec![Row {
        depth: 0,
        id: None,
        kind: Kind::Scene,
        glyph: Kind::Scene.glyph(),
        label: Kind::Scene.label(),
        color: Kind::Scene.color(),
        name: st.project.open_scene_name(&scene.name).to_owned(),
        visible: true,
        shown: true,
        parent: !scene.objects().is_empty(),
        folded: st.scene_folded,
        bone: None,
        count: None,
    }];
    let mut hide_below: Option<usize> = st.scene_folded.then_some(0);
    for (depth, id) in scene.rows() {
        let Some(object) = scene.get(id) else { continue };
        let depth = depth + 1;
        if search.is_empty() {
            if hide_below.is_some_and(|d| depth > d) {
                continue;
            }
            hide_below = st.folded.contains(&id).then_some(depth);
        } else if !object.name.to_lowercase().contains(&search) {
            continue;
        }
        rows.extend(object_row(st, depth, id));
    }
    rows
}

/// The Outliner row of one object.
fn object_row(st: &State, depth: usize, id: ObjectId) -> Option<Row> {
    let scene = st.doc.scene();
    let object = scene.get(id)?;
    Some(Row {
        depth,
        id: Some(id),
        kind: object.kind(),
        glyph: object.content.glyph(),
        label: object.content.label(),
        color: st.library.color_of(&object.content),
        name: object.name.clone(),
        visible: st.doc.visible(id),
        shown: st.doc.visible(id) && object.parent.is_none_or(|p| scene.shown(p)),
        parent: scene.has_children(id),
        folded: st.folded.contains(&id),
        bone: object.bone.as_deref().map(|bone| crate::bones::label(bone).to_owned()),
        count: pieces_in(scene, id),
    })
}

/// How many map pieces a folder holds, when it holds map pieces only.
fn pieces_in(scene: &crate::scene::Scene, id: crate::scene::ObjectId) -> Option<usize> {
    let object = scene.get(id)?;
    if object.kind() != Kind::Folder {
        return None;
    }
    let children = scene.children(Some(id));
    let all = !children.is_empty()
        && children.iter().all(|c| {
            matches!(
                scene.get(*c).map(|o| &o.content),
                Some(crate::scene::Content::MapPiece { .. } | crate::scene::Content::MapDoor { .. })
            )
        });
    all.then_some(children.len())
}

fn outliner(ui: &mut Ui, k: &Look, st: &mut State) {
    let t = &k.t;
    toolbar(ui, k, |ui| {
        if k.d.tree == Tree::Plain {
            let resp = flat_button(ui, k, Some(icon::PLUS), "", true, false).on_hover_text("Add to the scene");
            egui::Popup::menu(&resp).show(|ui| add_items(ui, k, st));
        }
        let w = ui.available_width() - k.field() - 4.0;
        widgets::search(ui, k, &mut st.scene_search, "Search", w);
        let resp = icon_button(ui, k, icon::FOLDER_SIMPLE_PLUS, false).on_hover_text("Add a folder");
        if resp.clicked() {
            st.run(Command::Add(Kind::Folder));
        }
    });

    let eye_w = 28.0;
    let type_w = 92.0;
    if k.d.tree == Tree::Columns {
        let (head, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), 22.0), Sense::hover());
        let p = ui.painter();
        p.rect_filled(head, 0.0, t.header);
        glyph(
            p,
            k,
            Pos2::new(head.left() + eye_w / 2.0, head.center().y),
            icon::EYE,
            13.0,
            t.text_dim,
        );
        hair_v(p, head.left() + eye_w, head.top() + 4.0, head.bottom() - 4.0, t.hover);
        let caption = |x: f32, text: &str| {
            p.text(
                Pos2::new(x, head.center().y),
                Align2::LEFT_CENTER,
                text,
                k.small(),
                t.text,
            );
        };
        caption(head.left() + eye_w + 10.0, "Name");
        hair_v(p, head.right() - type_w, head.top() + 4.0, head.bottom() - 4.0, t.hover);
        caption(head.right() - type_w + 10.0, "Type");
    }

    let footer = if k.d.tree == Tree::Columns { 24.0 } else { 0.0 };
    let indent = if k.d.tree == Tree::Guides { 16.0 } else { 14.0 };
    let rows = rows(st);
    let mut acts: Vec<Act> = Vec::new();
    let area = ui.available_rect_before_wrap();
    let area = area.with_max_y(area.bottom() - footer);
    egui::ScrollArea::vertical()
        .auto_shrink(false)
        .max_height(area.height())
        .show(ui, |ui| {
            for row in &rows {
                let (rect, resp) =
                    ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row), Sense::click_and_drag());
                let adding = ui.input(|i| i.modifiers.command);
                match row.id {
                    Some(id) if resp.clicked() && adding => acts.push(Act::Toggle(id)),
                    _ if resp.clicked() || resp.drag_started() => acts.push(Act::Select(row.id)),
                    _ => {}
                }
                let selected = row.id.is_some_and(|id| st.doc.is_selected(id));
                let hovered = ui.rect_contains_pointer(rect);
                let p = ui.painter().clone();
                if selected {
                    p.rect_filled(rect, 0.0, t.select);
                } else if hovered {
                    p.rect_filled(rect, 0.0, t.row_hover);
                }
                let y = rect.center().y;
                let text = if selected {
                    Color32::WHITE
                } else if !row.shown {
                    t.text_dim
                } else {
                    t.text
                };
                let faint = if selected { on_selection(t.select) } else { t.text_dim };

                if row.id.is_none() {
                    resp.context_menu(|ui| {
                        if let Some(command) = scene_menu(ui, k, st) {
                            acts.push(Act::Select(None));
                            acts.push(Act::Run(command));
                        }
                    });
                }
                if let Some(id) = row.id {
                    resp.dnd_set_drag_payload(DragObject(id));
                    // Right-click selects the row first, so its menu acts
                    // on it (a selection it is part of stays).
                    if resp.secondary_clicked() {
                        acts.push(Act::Keep(id));
                    }
                    if resp.double_clicked() {
                        acts.push(Act::Rename(id));
                    }
                    resp.context_menu(|ui| {
                        if let Some(command) = object_menu(ui, k, st, row) {
                            acts.push(Act::Keep(id));
                            acts.push(Act::Run(command));
                        }
                    });
                    // An animation or a pose of the project dropped on a
                    // character.
                    if row.kind == Kind::Character {
                        if let Some(file) = resp.dnd_release_payload::<crate::content_panel::DragFile>() {
                            if st.animations.find(&file.0).is_some() {
                                acts.push(Act::Select(Some(id)));
                                let at = ui.input(|i| i.pointer.interact_pos()).unwrap_or(rect.center());
                                let alone = ui.input(|i| i.modifiers.alt);
                                acts.push(Act::Animate(id, file.0.clone(), at, alone));
                            } else if file.0.to_lowercase().ends_with(".rkpose") {
                                acts.push(Act::Select(Some(id)));
                                acts.push(Act::Run(Command::LoadPose(file.0.clone())));
                            } else if crate::sequence::is_keys(&file.0) {
                                acts.push(Act::Select(Some(id)));
                                acts.push(Act::Run(Command::LoadKeys(file.0.clone())));
                            } else if crate::content::top(&file.0) == crate::project::OUTFITS {
                                acts.push(Act::Select(Some(id)));
                                acts.push(Act::Run(Command::PutOn(file.0.clone())));
                            }
                        }
                    }

                    // Visibility: a column, or a button at the right edge.
                    let eye = match k.d.tree {
                        Tree::Columns => Rect::from_min_size(rect.min, Vec2::new(eye_w, rect.height())),
                        _ => Rect::from_min_max(Pos2::new(rect.right() - 28.0, rect.top()), rect.max),
                    };
                    let eye_resp = ui
                        .interact(eye, ui.id().with(("eye", id)), Sense::click())
                        .on_hover_text(if row.visible { "Hide" } else { "Show" });
                    if eye_resp.clicked() {
                        acts.push(Act::Eye(id));
                    }
                    let show_eye = match k.d.tree {
                        Tree::Plain => hovered || !row.visible,
                        _ => true,
                    };
                    if show_eye {
                        let g = if row.visible { icon::EYE } else { icon::EYE_CLOSED };
                        let color = if eye_resp.hovered() { text } else { faint };
                        glyph(&p, k, eye.center(), g, 13.0, color);
                    }
                }

                let x0 = rect.left() + if k.d.tree == Tree::Columns { eye_w + 4.0 } else { 6.0 };
                if k.d.tree == Tree::Guides {
                    // A line down from each object this one lies in.
                    let line = if selected {
                        Color32::from_white_alpha(50)
                    } else {
                        t.border
                    };
                    for level in 1..=row.depth {
                        hair_v(
                            &p,
                            (x0 + level as f32 * indent - 9.0).floor(),
                            rect.top(),
                            rect.bottom(),
                            line,
                        );
                    }
                }
                let x = x0 + row.depth as f32 * indent;
                if row.parent {
                    let fold = Rect::from_center_size(Pos2::new(x + 7.0, y), Vec2::new(16.0, rect.height()));
                    let fold_resp = ui.interact(fold, ui.id().with(("fold", row.id)), Sense::click());
                    if fold_resp.clicked() {
                        acts.push(Act::Fold(row.id));
                    }
                    let g = if row.folded {
                        icon::CARET_RIGHT
                    } else {
                        icon::CARET_DOWN
                    };
                    let color = if fold_resp.hovered() { text } else { faint };
                    glyph(&p, k, Pos2::new(x + 7.0, y), g, 10.0, color);
                }
                let tint = if selected { on_selection(row.color) } else { row.color };
                glyph(&p, k, Pos2::new(x + 24.0, y), row.glyph, 15.0, tint);
                let name_end = match k.d.tree {
                    Tree::Columns => rect.right() - type_w,
                    _ => rect.right() - 28.0,
                };
                match &mut st.renaming {
                    Some((id, name)) if row.id == Some(*id) => {
                        let field = Rect::from_min_max(
                            Pos2::new(x + 32.0, rect.top() + 1.0),
                            Pos2::new(name_end - 2.0, rect.bottom() - 1.0),
                        );
                        p.rect_filled(field, k.radius(), t.input);
                        p.rect_stroke(field, k.radius(), Stroke::new(1.0, t.select), StrokeKind::Inside);
                        let edit = ui.put(
                            field.shrink2(Vec2::new(4.0, 0.0)),
                            egui::TextEdit::singleline(name)
                                .frame(egui::Frame::NONE)
                                .margin(egui::Margin::ZERO)
                                .font(k.font())
                                .text_color(t.text_bright),
                        );
                        if ui.input(|i| i.key_pressed(egui::Key::Escape)) {
                            acts.push(Act::Renamed(*id, String::new()));
                        } else if edit.lost_focus() {
                            acts.push(Act::Renamed(*id, name.clone()));
                        } else if !edit.has_focus() {
                            edit.request_focus();
                        }
                    }
                    _ => {
                        let clip = Rect::from_min_max(rect.min, Pos2::new(name_end - 4.0, rect.bottom()));
                        let p = p.with_clip_rect(clip);
                        let end = label(&p, k, Pos2::new(x + 36.0, y), &row.name, text);
                        if let Some(bone) = &row.bone {
                            p.text(Pos2::new(end + 8.0, y), Align2::LEFT_CENTER, bone, k.small(), faint);
                        } else if let Some(n) = row.count {
                            p.text(
                                Pos2::new(end + 8.0, y),
                                Align2::LEFT_CENTER,
                                n.to_string(),
                                k.small(),
                                faint,
                            );
                        }
                    }
                }
                if k.d.tree == Tree::Columns {
                    p.text(
                        Pos2::new(rect.right() - type_w + 10.0, y),
                        Align2::LEFT_CENTER,
                        row.label,
                        k.font(),
                        faint,
                    );
                }

                // An object dragged over this row: where letting go puts it.
                if let Some(dragged) = resp.dnd_hover_payload::<DragObject>() {
                    let at = ui.input(|i| i.pointer.interact_pos()).map_or(y, |pos| pos.y);
                    let part = (at - rect.top()) / rect.height();
                    let place = match (row.id, row.kind) {
                        (None, _) => Place::Into(None),
                        // On a folder it goes into it, on anything else it
                        // is attached to it.
                        (Some(id), _) if (0.25..=0.75).contains(&part) => Place::Into(Some(id)),
                        (Some(id), _) if part < 0.5 => Place::Before(id),
                        (Some(id), _) => Place::After(id),
                    };
                    if st.doc.scene().can_place(dragged.0, place) {
                        let top = ui
                            .painter()
                            .clone()
                            .with_layer_id(egui::LayerId::new(egui::Order::Foreground, ui.id().with("drop")));
                        match place {
                            Place::Into(_) => {
                                top.rect_stroke(rect, 0.0, Stroke::new(1.0, t.select_bright), StrokeKind::Inside);
                            }
                            Place::Before(_) => hair_h(&top, x + 16.0, rect.right(), rect.top(), t.select_bright),
                            Place::After(_) => {
                                hair_h(&top, x + 16.0, rect.right(), rect.bottom() - 1.0, t.select_bright)
                            }
                        }
                        if ui.input(|i| i.pointer.any_released()) {
                            acts.push(Act::Move(dragged.0, place));
                        }
                    }
                }
            }
        });
    if dragged_over::<DragCard>(ui, area) {
        ui.painter()
            .rect_stroke(area, 0.0, Stroke::new(1.0, t.select_bright), StrokeKind::Inside);
    }
    if let Some(card) = dropped::<DragCard>(ui, area) {
        acts.push(Act::Run(Command::AddCard(card.0.clone())));
    }

    for act in acts {
        match act {
            Act::Select(id) => st.doc.selected = id,
            Act::Toggle(id) => st.doc.toggle_selected(id),
            Act::Keep(id) => {
                // The object that was clicked leads what is selected.
                let mut all = vec![id];
                if st.doc.is_selected(id) {
                    all.extend(st.doc.selected_all().into_iter().filter(|other| *other != id));
                }
                st.doc.select_many(&all);
            }
            Act::Fold(None) => st.scene_folded = !st.scene_folded,
            Act::Fold(Some(id)) => {
                if !st.folded.remove(&id) {
                    st.folded.insert(id);
                }
            }
            Act::Eye(id) => {
                let visible = st.doc.visible(id);
                st.doc.switch(&[id], !visible);
            }
            Act::Rename(id) => {
                st.doc.selected = Some(id);
                st.run(Command::Rename);
            }
            Act::Renamed(id, name) => {
                st.doc.rename(id, &name);
                st.renaming = None;
            }
            Act::Move(id, place) => {
                // What is dragged takes the rest of the selection along.
                let all = if st.doc.is_selected(id) {
                    st.doc.selected_all()
                } else {
                    vec![id]
                };
                if st.doc.place_many(&all, place) > 0 {
                    if let Place::Into(Some(parent)) = place {
                        st.folded.remove(&parent);
                    }
                }
            }
            Act::Run(command) => st.ask(command, ui.ctx()),
            Act::Animate(id, rel, at, alone) => {
                let place = crate::pair_drop::Place::Playhead(st.clock);
                crate::pair_drop::dropped(st, id, &rel, place, at, alone, false);
            }
        }
    }

    if footer > 0.0 {
        let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), footer), Sense::hover());
        let p = ui.painter();
        hair_h(p, rect.left(), rect.right(), rect.top(), t.line);
        let chosen = match st.doc.selected_all().len() {
            0 => String::new(),
            n => format!(", {n} selected"),
        };
        p.text(
            Pos2::new(rect.left() + 10.0, rect.center().y),
            Align2::LEFT_CENTER,
            format!("{} objects{chosen}", st.doc.scene().objects().len()),
            k.small(),
            t.text_dim,
        );
    }
}

/// The context menu of an object in the Outliner. Returns what was chosen.
fn object_menu(ui: &mut Ui, k: &Look, st: &State, row: &Row) -> Option<Command> {
    use crate::keymap::Action;
    use widgets::{menu_item, menu_item_why};
    let key = |action: Action| st.keys.text(action);
    let mut command = None;
    let scene = st.doc.scene();
    let folder = row.kind == Kind::Folder;
    let character = row.kind == Kind::Character;
    let inside = row.id.and_then(|id| scene.get(id)).is_some_and(|o| o.parent.is_some());
    let focusable = row.id.is_some_and(|id| crate::state::focus_target(scene, id).is_some());
    let focus = key(Action::Focus);
    if menu_item_why(ui, k, icon::CROSSHAIR, "Focus", &focus, focusable, "Nothing to focus") {
        command = Some(Command::Focus);
    }
    if character {
        widgets::menu_sub(ui, k, Kind::Animation.glyph(), "Apply animation", |ui| {
            if let Some(chosen) = animation_items(ui, k, st, row.id) {
                command = Some(Command::Animate(chosen));
            }
        });
    }
    // Only what applies to the row is offered.
    if matches!(row.kind, Kind::Character | Kind::Map)
        && menu_item(ui, k, icon::FOLDER_SIMPLE, "Show in Content", "", true)
    {
        command = Some(Command::ShowInContent);
    }
    ui.separator();
    if menu_item(ui, k, icon::PENCIL_SIMPLE, "Rename", &key(Action::Rename), true) {
        command = Some(Command::Rename);
    }
    if menu_item(ui, k, icon::COPY, "Duplicate", &key(Action::Duplicate), true) {
        command = Some(Command::Duplicate);
    }
    if character && menu_item(ui, k, icon::IDENTIFICATION_CARD, "Save as a card", "", true) {
        command = row.id.map(Command::SaveCharacter);
    }
    if menu_item(ui, k, icon::COPY, "Copy", &key(Action::Copy), true) {
        command = Some(Command::Copy);
    }
    if menu_item(ui, k, icon::SCISSORS, "Cut", &key(Action::Cut), true) {
        command = Some(Command::Cut);
    }
    if menu_item_why(
        ui,
        k,
        icon::CLIPBOARD,
        "Paste",
        &key(Action::Paste),
        !st.scene_clipboard.objects.is_empty(),
        "Nothing copied",
    ) {
        command = Some(Command::Paste);
    }
    ui.separator();
    let eye = if row.visible { icon::EYE_SLASH } else { icon::EYE };
    let hide_text = if row.visible { "Hide" } else { "Show" };
    if menu_item(ui, k, eye, hide_text, &key(Action::ToggleHidden), true) {
        command = Some(Command::ToggleHidden);
    }
    if menu_item(ui, k, icon::EYE_CLOSED, "Hide others", "", true) {
        command = Some(Command::HideOthers);
    }
    let isolated = if st.isolated.is_empty() { "" } else { "On" };
    if menu_item(ui, k, icon::EYE, "Isolate", isolated, true) {
        command = Some(Command::Isolate);
    }
    ui.separator();
    if row.parent
        && menu_item(
            ui,
            k,
            icon::SELECTION_ALL,
            "Select children",
            &key(Action::SelectChildren),
            true,
        )
    {
        command = Some(Command::SelectChildren);
    }
    if folder
        && menu_item(
            ui,
            k,
            icon::FOLDER_SIMPLE_PLUS,
            "Add child folder",
            &key(Action::NewFolder),
            true,
        )
    {
        command = Some(Command::AddChildFolder);
    }
    widgets::menu_sub(ui, k, icon::LINK, "Attach to", |ui| {
        if let Some(id) = row.id {
            if let Some((to, bone)) = attach_items(ui, k, st, id) {
                command = Some(Command::Attach(to, bone));
            }
        }
    });
    if inside && menu_item(ui, k, icon::ARROW_BEND_LEFT_UP, "Detach", &key(Action::Unparent), true) {
        command = Some(Command::Unparent);
    }
    ui.separator();
    if menu_item(ui, k, icon::TRASH, "Delete", &key(Action::Delete), true) {
        command = Some(Command::Delete);
    }
    command
}

/// What an object can be attached to, as menu items: the other objects
/// of the scene, a character opening its main bones. The object takes
/// the rest of the selection along when it is part of it. Returns what
/// was chosen, with the bone when it was one.
pub fn attach_items(ui: &mut Ui, k: &Look, st: &State, id: ObjectId) -> Option<(ObjectId, Option<String>)> {
    let scene = st.doc.scene();
    let moving = if st.doc.is_selected(id) {
        st.doc.selected_all()
    } else {
        vec![id]
    };
    let fits = |to: ObjectId| {
        let place = Place::Into(Some(to));
        !moving.contains(&to) && moving.iter().all(|m| scene.can_place(*m, place))
    };
    // What the object is attached to now carries a mark.
    let now = scene.get(id).map(|o| (o.parent, o.bone.as_deref()));
    let mut chosen = None;
    let mut any = false;
    for (_, to) in scene.rows() {
        let Some(target) = scene.get(to).filter(|o| o.kind() != Kind::Folder && fits(to)) else {
            continue;
        };
        any = true;
        let on = now.is_some_and(|(parent, _)| parent == Some(to));
        if target.kind() == Kind::Character {
            widgets::menu_sub(ui, k, target.kind().glyph(), &target.name, |ui| {
                let bone = now.filter(|_| on).and_then(|(_, bone)| bone);
                if widgets::check_item(ui, k, on && bone.is_none(), "Origin", "").clicked() {
                    chosen = Some((to, None));
                }
                ui.separator();
                if let Some(name) = crate::bones::main_items(ui, k, bone) {
                    chosen = Some((to, Some(name.to_owned())));
                }
                if chosen.is_some() {
                    ui.close();
                }
            });
        } else if widgets::menu_item(ui, k, target.kind().glyph(), &target.name, "", true) {
            chosen = Some((to, None));
        }
    }
    if !any {
        widgets::menu_item(ui, k, "", "Nothing to attach to", "", false);
    }
    chosen
}

/// The context menu of the scene's own row.
fn scene_menu(ui: &mut Ui, k: &Look, st: &State) -> Option<Command> {
    use crate::keymap::Action;
    use widgets::{menu_item, menu_item_why};
    let key = |action: Action| st.keys.text(action);
    let mut command = None;
    if menu_item(ui, k, icon::FOLDER_SIMPLE_PLUS, "Add folder", "", true) {
        command = Some(Command::AddChildFolder);
    }
    for (kind, text) in [(Kind::Light, "Add light"), (Kind::Camera, "Add camera")] {
        if menu_item(ui, k, kind.glyph(), text, "", true) {
            command = Some(Command::Add(kind));
        }
    }
    if menu_item(ui, k, Kind::Character.glyph(), "Add character from a card", "", true) {
        command = Some(Command::AddFromCard);
    }
    ui.separator();
    if menu_item_why(
        ui,
        k,
        icon::CLIPBOARD,
        "Paste",
        &key(Action::Paste),
        !st.scene_clipboard.objects.is_empty(),
        "Nothing copied",
    ) {
        command = Some(Command::Paste);
    }
    command
}

/// The project's animations as menu items, by the folders the user keeps
/// them in, with none first. Returns what was chosen: an animation, or
/// `Some(None)` for none. `of` is the character whose animation is marked.
pub fn animation_items(
    ui: &mut Ui,
    k: &Look,
    st: &State,
    of: Option<ObjectId>,
) -> Option<Option<crate::scene::Animation>> {
    animation_list(ui, k, st, of, true)
}

/// The animations as `animation_items` lists them, without its line for
/// a project that has none: for a menu that offers the way to the
/// library in its place.
pub fn animation_choices(
    ui: &mut Ui,
    k: &Look,
    st: &State,
    of: Option<ObjectId>,
) -> Option<Option<crate::scene::Animation>> {
    animation_list(ui, k, st, of, false)
}

fn animation_list(
    ui: &mut Ui,
    k: &Look,
    st: &State,
    of: Option<ObjectId>,
    say_none: bool,
) -> Option<Option<crate::scene::Animation>> {
    let worn = of
        .and_then(|id| st.doc.scene().sequence.card_for(id, st.clock))
        .map(|c| &c.clip);
    let worn_rel = worn.and_then(|a| st.animations.of(a)).map(|i| i.rel.as_str());
    let mut chosen = None;
    // A character is built in the T pose; the maker's pose is always on
    // offer too, without importing it.
    if widgets::check_item(ui, k, worn.is_none(), "T-pose", "").clicked() {
        chosen = Some(None);
        ui.close();
    }
    let maker = worn.is_some_and(|a| a.file.is_none() && a.is_maker_pose());
    if widgets::check_item(ui, k, maker, "Default pose", "Moving").clicked() {
        chosen = Some(Some(crate::scene::Animation::maker_pose()));
        ui.close();
    }
    // An animation the scene has that the project does not own.
    if let (Some(worn), None, false) = (worn, worn_rel, maker) {
        let text = format!("{} (not in the project)", worn.name);
        let _ = widgets::check_item(ui, k, true, &text, "");
    }
    if st.animations.items.is_empty() {
        if say_none {
            ui.separator();
            ui.label(egui::RichText::new("This project has no animations yet").color(k.t.text_dim));
        }
        return chosen;
    }
    egui::ScrollArea::vertical().max_height(420.0).show(ui, |ui| {
        let mut folder: Option<&str> = None;
        for item in &st.animations.items {
            if folder != Some(item.folder()) {
                folder = Some(item.folder());
                ui.separator();
                let name = match item.folder().strip_prefix(crate::project::ANIMATIONS) {
                    Some("") | None => crate::project::ANIMATIONS.to_owned(),
                    Some(rest) => rest.trim_start_matches('/').replace('/', " / "),
                };
                ui.label(egui::RichText::new(name).font(k.small()).color(k.t.text_dim));
            }
            let kind = match item.is_static() {
                Some(true) => "Static",
                Some(false) => "Moving",
                None => "Linked",
            };
            if widgets::check_item(ui, k, worn_rel == Some(item.rel.as_str()), &item.name, kind).clicked() {
                chosen = Some(Some(item.reference()));
                ui.close();
            }
        }
    });
    chosen
}

/// The kinds the Add menu offers, as menu items with the kind's icon,
/// then the kinds of light and the effects.
pub fn add_items(ui: &mut Ui, k: &Look, st: &mut State) {
    use crate::scene::{Content, Effect, LightKind};
    let job = |glyph: &str, color: Color32, text: &str| {
        let mut job = egui::text::LayoutJob::default();
        let format = |font, color| egui::TextFormat {
            font_id: font,
            color,
            valign: Align::Center,
            ..Default::default()
        };
        job.append(glyph, 0.0, format(k.icons(15.0), color));
        job.append(text, 8.0, format(k.font(), k.t.text));
        job
    };
    let item = |ui: &mut Ui, glyph: &str, color: Color32, text: &str, on: bool| {
        let resp = ui.add_enabled(on, egui::Button::new(job(glyph, color, text)));
        let clicked = resp.on_disabled_hover_text("Not available yet").clicked();
        if clicked {
            ui.close();
        }
        clicked
    };
    // Adding a map swaps the one the scene stands in.
    let has_map = st.doc.scene().objects().iter().any(|o| o.kind() == Kind::Map);
    for kind in [Kind::Character, Kind::Item, Kind::Camera, Kind::Map, Kind::Folder] {
        if kind == Kind::Character {
            // The project's own characters, then one from a card.
            let mut chosen = None;
            ui.menu_button(job(kind.glyph(), kind.color(), kind.label()), |ui| {
                let characters = &st.library.characters;
                if characters.is_empty() {
                    ui.label(egui::RichText::new("No characters yet").color(k.t.text_dim));
                }
                egui::ScrollArea::vertical().max_height(420.0).show(ui, |ui| {
                    for c in characters {
                        let color = if c.male { Kind::MALE } else { kind.color() };
                        if item(ui, kind.glyph(), color, &c.name, true) {
                            chosen = Some(Command::AddCard(c.file.clone()));
                        }
                    }
                });
                ui.separator();
                if item(ui, kind.glyph(), kind.color(), "Character from a card", true) {
                    chosen = Some(Command::AddFromCard);
                }
            });
            if let Some(command) = chosen {
                st.ask(command, ui.ctx());
            }
            continue;
        }
        let text = if kind == Kind::Map && has_map {
            "Change map"
        } else {
            kind.label()
        };
        // An item has no model to add yet.
        if item(ui, kind.glyph(), kind.color(), text, kind != Kind::Item) {
            st.run(Command::Add(kind));
        }
    }
    let heading = |ui: &mut Ui, name: &str| {
        ui.separator();
        ui.label(egui::RichText::new(name).font(k.small()).color(k.t.text_dim));
    };
    heading(ui, "Lights");
    for light in LightKind::ALL {
        if item(ui, light.glyph(), Kind::Light.color(), light.label(), true) {
            st.run(Command::AddContent(Content::light_of(light)));
        }
    }
    heading(ui, "Flags");
    for flag in crate::scene::FlagKind::ALL {
        if item(ui, flag.glyph(), Kind::Flag.color(), flag.label(), true) {
            st.run(Command::AddContent(Content::flag(flag)));
        }
    }
    heading(ui, "Effects");
    for effect in Effect::all() {
        if item(ui, effect.glyph(), Kind::Effect.color(), effect.label(), effect.drawn()) {
            st.run(Command::AddContent(Content::Effect { effect }));
        }
    }
}

fn console(ui: &mut Ui, k: &Look, st: &mut State) {
    let t = &k.t;
    let levels = [
        (icon::INFO, "Information", t.text_dim),
        (icon::WARNING, "Warnings", t.accent),
        (icon::X_CIRCLE, "Errors", t.stop),
    ];
    toolbar(ui, k, |ui| {
        if flat_button(ui, k, Some(icon::BROOM), "Clear", false, false).clicked() {
            st.log.lines.clear();
        }
        bar_divider(ui, k);
        for (i, (g, name, _)) in levels.iter().enumerate() {
            let problems = st.story.problems().filter(|(_, d)| i == 2 - usize::from(d.warning));
            let count = st.log.lines.iter().filter(|l| l.0 == i).count() + problems.count();
            if flat_button(ui, k, Some(g), &format!("{name}  {count}"), false, st.levels[i]).clicked() {
                st.levels[i] = !st.levels[i];
            }
        }
        ui.with_layout(Layout::right_to_left(Align::Center), |ui| {
            widgets::search(ui, k, &mut st.console_search, "Search", 240.0);
        });
    });
    let body = ui.available_rect_before_wrap();
    ui.painter().rect_filled(body, 0.0, t.input);
    let mut area = ui.new_child(UiBuilder::new().max_rect(body));
    area.set_clip_rect(body.intersect(ui.clip_rect()));
    let search = st.console_search.trim().to_lowercase();
    let mut go = None;
    egui::ScrollArea::vertical()
        .auto_shrink(false)
        .stick_to_bottom(true)
        .show(&mut area, |ui| {
            ui.add_space(4.0);
            let row = |ui: &mut Ui, level: usize, start: &str, text: &str, sense: Sense| {
                let shown = search.is_empty() || format!("{start} {text}").to_lowercase().contains(&search);
                if !st.levels[level] || !shown {
                    return false;
                }
                let (rect, resp) = ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row - 2.0), sense);
                let p = ui.painter();
                if ui.rect_contains_pointer(rect) {
                    p.rect_filled(rect, 0.0, t.well);
                }
                let y = rect.center().y;
                let (mark, _, tint) = levels[level];
                glyph(p, k, Pos2::new(rect.left() + 18.0, y), mark, 14.0, tint);
                let at = Pos2::new(rect.left() + 32.0, y);
                let x = p.text(at, Align2::LEFT_CENTER, start, k.mono(), t.text_dim).right();
                let color = if level == 0 { t.text } else { tint };
                p.text(Pos2::new(x + 12.0, y), Align2::LEFT_CENTER, text, k.mono(), color);
                resp.clicked()
            };
            for (level, time, text) in &st.log.lines {
                row(ui, *level, time, text, Sense::hover());
            }
            // What is wrong with the scripts now: a click goes there.
            for (rel, d) in st.story.problems() {
                let place = format!("{}:{}", rel.strip_prefix("Story/").unwrap_or(rel), d.line);
                if row(ui, 2 - usize::from(d.warning), &place, &d.message, Sense::click()) {
                    go = Some(Command::ShowProblem(rel.to_owned(), d.line));
                }
            }
        });
    if let Some(command) = go {
        st.run(command);
    }
    ui.allocate_rect(body, Sense::hover());
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_kept_layout_comes_back_as_it_was() {
        // The Console opens from the status bar; a layout kept with it
        // docked still comes back.
        assert!(default_layout(Panel::Content, 0.75).find_tab(&Panel::Console).is_none());
        let mut dock = default_layout(Panel::Console, 0.75);
        let console = dock.find_tab(&Panel::Console).unwrap();
        dock.set_active_tab(console).unwrap();
        let text = toml::to_string(&dock).unwrap();
        let back: DockState<Panel> = toml::from_str(&text).unwrap();
        assert_eq!(toml::to_string(&back).unwrap(), text);
        assert!(back.find_tab(&Panel::Viewport).is_some());
        assert_eq!(toml::to_string(&read_layout(&text).unwrap()).unwrap(), text);
    }

    #[test]
    fn a_kept_layout_loses_the_animator() {
        // The Animator panel is gone: a layout kept with it shown comes
        // back without it, the group showing its first tab.
        let text = toml::to_string(&default_layout(Panel::Content, 0.75)).unwrap();
        let old = text.replace(
            "\"Timeline\", \"TimesOfDay\"], active = 0",
            "\"Timeline\", \"TimesOfDay\", \"Animator\"], active = 3",
        );
        assert_ne!(old, text);
        let dock = read_layout(&old).unwrap();
        let (_, leaf) = dock
            .iter_leaves()
            .find(|(_, l)| l.tabs.contains(&Panel::Content))
            .unwrap();
        assert_eq!(leaf.tabs, [Panel::Content, Panel::Timeline, Panel::TimesOfDay]);
        assert_eq!(leaf.active.0, 0);
    }

    #[test]
    fn the_story_stays_with_the_viewport() {
        let mut dock = default_layout(Panel::Content, 0.75);
        let mut story = crate::editor::Story::default();
        assert!(!settle_story(&mut dock, &mut story));
        assert!(dock.find_tab(&Panel::Story).is_none());
        // Opened from the Window menu while another panel has the focus.
        let content = dock.find_tab(&Panel::Content).unwrap();
        dock.set_focused_node_and_surface(content.node_path());
        open(&mut dock, Panel::Story);
        assert!(!settle_story(&mut dock, &mut story));
        let beside = |dock: &DockState<Panel>| story_place(dock, 0.5).unwrap();
        assert_eq!(beside(&dock), StoryPlace::default());
        // Dropped among the bottom panels, on Properties or in a window.
        for target in [Panel::Content, Panel::Properties] {
            let to = dock.find_tab(&target).unwrap();
            let from = dock.find_tab(&Panel::Story).unwrap();
            dock.move_tab(from, (to.node_path(), egui_dock::TabInsert::Append));
            assert!(settle_story(&mut dock, &mut story), "{target:?}");
            assert_eq!(beside(&dock), StoryPlace::default());
        }
        let from = dock.find_tab(&Panel::Story).unwrap();
        dock.detach_tab(from, Rect::from_min_size(Pos2::ZERO, Vec2::splat(300.0)));
        assert!(settle_story(&mut dock, &mut story));
        assert_eq!(beside(&dock), StoryPlace::default());
        // The other side and the viewport's own tabs are fine.
        let to = dock.find_tab(&Panel::Viewport).unwrap();
        let from = dock.find_tab(&Panel::Story).unwrap();
        let right = egui_dock::TabInsert::Split(egui_dock::Split::Right);
        dock.move_tab(from, (to.node_path(), right));
        assert!(!settle_story(&mut dock, &mut story));
        assert!(story.place.right && !story.place.over);
        story.place.over = true;
        story.asked = true;
        assert!(!settle_story(&mut dock, &mut story));
        assert!(beside(&dock).over);
        // And back to the side it was on.
        story.place.over = false;
        story.asked = true;
        settle_story(&mut dock, &mut story);
        assert!(beside(&dock).right);
        // The other panels are all still there.
        for panel in [
            Panel::Viewport,
            Panel::Outliner,
            Panel::Properties,
            Panel::Content,
            Panel::Timeline,
        ] {
            assert!(dock.find_tab(&panel).is_some(), "{panel:?}");
        }
    }
}
