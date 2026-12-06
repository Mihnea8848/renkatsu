// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The scene's Sound group on the Timeline: its Music, Ambience and
//! Sounds rows of sound cards (`scene_sound`), each card drawn with its
//! fades as slanted edges, which its top corners drag; the sound picker
//! that chooses a sound of the game's lists or of the project by list,
//! category or search, tries it and places it; the rows' and cards' menus
//! and a sound dragged in from Content. Moving, trimming, snapping,
//! rippling and the rest are the cards' own (`cards`, `card_edit`).

use super::card_edit;
use super::cards::{self, Drawn};
use super::time::Span;
use crate::scene_sound::{self, SOUNDS};
use crate::sequence::{Card, SoundClip, SoundRow, SoundSource};
use crate::state::{Look, State};
use crate::theme::Theme;
use crate::widgets::{self, glyph, hair_v};
use egui::{Align2, Color32, Id, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, UiBuilder, Vec2};
use egui_phosphor::regular as icon;
use rk_chara::studio_sounds::List;

/// The picker's width, its lists' height and its categories' width.
const WIDTH: f32 = 620.0;
const LISTS: f32 = 300.0;
const CATEGORIES: f32 = 230.0;

/// The colour of sound cards.
pub fn tint() -> Color32 {
    crate::kinds::Kind::Sound.color()
}

/// A row's mark.
pub fn row_glyph(row: SoundRow) -> &'static str {
    match row {
        SoundRow::Music => icon::MUSIC_NOTES,
        SoundRow::Ambience => icon::WIND,
        SoundRow::Sounds => icon::WAVEFORM,
    }
}

/// Where the picker puts the sound chosen.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Target {
    /// Right after the row's last card ends.
    Next,
    /// At a time, in seconds.
    At(f32),
    /// In place of a card's sound.
    Change(u32),
}

/// What the picker lists: one of the game's lists, or the project's own
/// sounds.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Tab {
    Game(List),
    Project,
}

const TABS: [(Tab, &str); 4] = [
    (Tab::Game(List::Music), "Music"),
    (Tab::Game(List::Ambience), "Ambience"),
    (Tab::Game(List::Effects), "Effects"),
    (Tab::Project, "Project sounds"),
];

/// The list a row's sounds come from first.
fn tab_of(row: SoundRow) -> Tab {
    match row {
        SoundRow::Music => Tab::Game(List::Music),
        SoundRow::Ambience => Tab::Game(List::Ambience),
        SoundRow::Sounds => Tab::Game(List::Effects),
    }
}

/// The row a list's sounds go to when the picker was opened for none.
fn row_of(tab: Tab) -> SoundRow {
    match tab {
        Tab::Game(List::Music) => SoundRow::Music,
        Tab::Game(List::Ambience) => SoundRow::Ambience,
        _ => SoundRow::Sounds,
    }
}

/// The Timeline's sound picker, while it is open.
#[derive(Debug, Clone)]
pub struct Picker {
    /// The row a sound goes to; it follows the list while `free`.
    pub row: SoundRow,
    pub free: bool,
    pub target: Target,
    pub tab: Tab,
    pub category: Option<String>,
    pub chosen: Option<SoundSource>,
    pub search: String,
    pub searched: String,
    /// Where it opened: its left edge, and the row it keeps clear of.
    pub at: Pos2,
    pub anchor: Rect,
    pub opened: u64,
    /// Where it was drawn last, for a press outside it to close it.
    pub rect: Option<Rect>,
    pub reveal: bool,
}

/// A sound the picker lists.
#[derive(Debug, Clone, PartialEq)]
pub struct Item {
    pub source: SoundSource,
    pub name: String,
    pub category: String,
    pub looping: bool,
    pub volume: f32,
    /// One of the voice loops of a personality, listed under its name.
    pub voice: bool,
}

/// Opens the picker for a row (none: the group's, which follows the
/// list), beside `anchor` on the screen with its left edge at `at`.
pub fn open(st: &mut State, ctx: &egui::Context, row: Option<SoundRow>, target: Target, at: Pos2, anchor: Rect) {
    let last = st
        .scene_sound
        .picker
        .as_ref()
        .map(|p| p.tab)
        .or(st.scene_sound.last_tab);
    let changed = match target {
        Target::Change(id) => st.doc.scene().sequence.card(id).and_then(|(o, c)| {
            let row = SoundRow::of(o)?;
            Some((row, c.sound.as_ref()?.source.clone()))
        }),
        _ => None,
    };
    let (row, free) = match (changed.as_ref().map(|c| c.0), row) {
        (Some(r), _) | (None, Some(r)) => (r, false),
        (None, None) => (last.map_or(SoundRow::Sounds, row_of), true),
    };
    let tab = match &changed {
        Some((_, SoundSource::File(_))) => Tab::Project,
        _ if free => last.unwrap_or(tab_of(row)),
        _ => tab_of(row),
    };
    st.scene_sound.picker = Some(Picker {
        row,
        free,
        target,
        tab,
        category: None,
        chosen: changed.map(|c| c.1),
        search: String::new(),
        searched: String::new(),
        at,
        anchor,
        opened: ctx.cumulative_pass_nr(),
        rect: None,
        reveal: true,
    });
}

/// The personality whose voice loops a 3D sound category holds: the
/// first thirty from 41, the later ones where the game's expansions put
/// them.
fn personality_of(category: i32) -> Option<usize> {
    let p = match category {
        41..=70 => category - 41,
        88..=91 => category - 58,
        97..=100 => category - 63,
        103 => 38,
        _ => return None,
    };
    Some(p as usize)
}

/// The sounds of a list, in order.
fn items(st: &mut State, tab: Tab) -> Vec<Item> {
    match tab {
        Tab::Game(list) => {
            let Some(library) = scene_sound::library(st) else {
                return Vec::new();
            };
            library
                .of(list)
                .map(|s| {
                    let personality = personality_of(s.category);
                    let category = match personality {
                        // The voice loops of each personality, by its name.
                        Some(p) => crate::profile::PERSONALITIES
                            .get(p)
                            .map_or_else(String::new, |n| (*n).to_owned()),
                        None => library.categories.get(&s.category).cloned().unwrap_or_default(),
                    };
                    Item {
                        source: SoundSource::Game {
                            bundle: s.clip.bundle.clone(),
                            clip: s.clip.name.clone(),
                        },
                        name: s.name.clone(),
                        category,
                        looping: s.looping,
                        volume: s.volume,
                        voice: personality.is_some(),
                    }
                })
                .collect()
        }
        Tab::Project => {
            let mut files = Vec::new();
            crate::project::files_below(&st.project.folder(SOUNDS), &mut files);
            let mut out: Vec<Item> = files
                .iter()
                .filter_map(|p| crate::project::relative_to(&st.project.root, p))
                .filter(|rel| scene_sound::is_sound_file(rel))
                .map(|rel| {
                    let folder = crate::content::parent(&rel).to_owned();
                    Item {
                        name: crate::content::stem(&rel).to_owned(),
                        category: folder,
                        looping: false,
                        volume: 1.0,
                        voice: false,
                        source: SoundSource::File(rel),
                    }
                })
                .collect();
            out.sort_by(|a, b| (&a.category, &a.name).cmp(&(&b.category, &b.name)));
            out
        }
    }
}

/// Puts a sound on a row as a card: at `t` (in the gap there, or after
/// the card there) or right after the row's last card, as long as the
/// sound for one that plays once and to the scene's end for a loop, as
/// far as the next card lets it. Its number, when there was room.
pub fn add(
    sequence: &mut crate::sequence::Sequence,
    row: SoundRow,
    at: Option<f32>,
    item: &Item,
    seconds: Option<f32>,
) -> Option<u32> {
    let fps = sequence.fps.max(1.0);
    let frame = 1.0 / fps;
    let on_frame = |t: f32| ((t * fps).round() / fps).max(0.0);
    let cards = sequence.sounds(row);
    let last_end = cards.iter().map(Card::end).fold(0.0, f32::max);
    let mut t = on_frame(at.unwrap_or(last_end));
    // On a card: after it, and after the cards that follow it end to end.
    while let Some(under) = cards.iter().find(|c| c.start <= t + 1e-4 && t < c.end() - 1e-4) {
        t = on_frame(under.end());
    }
    let (_, next) = card_edit::gap_at(sequence, row.object(), t + 1e-4)?;
    let sound = seconds.filter(|s| *s > 0.0).unwrap_or(10.0);
    let mut length = if item.looping && sequence.length - t >= 1.0 {
        sequence.length - t
    } else {
        sound
    };
    if let Some(next) = next {
        length = length.min(next - t);
    }
    let length = (length * fps).round() / fps;
    if length < frame * 0.5 {
        return None;
    }
    let clip = SoundClip {
        source: item.source.clone(),
        looping: item.looping,
        volume: item.volume,
        fade_out: 0.0,
    };
    let card = Card::sound(0, t, length, &item.name, clip);
    Some(sequence.put_card(row.object(), row.name(), card))
}

/// Gives a card another sound: where and how long it plays stay.
pub fn replace(sequence: &mut crate::sequence::Sequence, id: u32, item: &Item) {
    for card in sequence.tracks.iter_mut().flat_map(|t| &mut t.cards) {
        if card.id == id {
            if let Some(sound) = &mut card.sound {
                sound.source = item.source.clone();
                card.clip.name = item.name.clone();
                card.clip_in = 0.0;
            }
        }
    }
}

/// Changes the sequence as one step of the history.
fn edit(st: &mut State, change: impl FnOnce(&mut crate::sequence::Sequence)) {
    let mut sequence = st.doc.scene().sequence.clone();
    change(&mut sequence);
    sequence.tidy();
    st.doc.end_gesture();
    st.doc.edit_sequence(sequence, false);
    cards::prune(st);
}

/// Places an item as the picker's target says; gives the card's number.
fn place(st: &mut State, row: SoundRow, target: Target, item: &Item) -> Option<u32> {
    let seconds = scene_sound::seconds(st, &item.source);
    let mut made = None;
    match target {
        Target::Change(id) => {
            edit(st, |s| replace(s, id, item));
            made = Some(id);
        }
        Target::Next => edit(st, |s| made = add(s, row, None, item, seconds)),
        Target::At(t) => edit(st, |s| made = add(s, row, Some(t), item, seconds)),
    }
    match made {
        Some(id) => cards::select(st, id, false),
        None => st.say("No room on the row".to_owned()),
    }
    made
}

/// What the picker's place button says, with the playhead at `here`
/// seconds.
fn place_name(target: Target, fps: f32, here: f32) -> String {
    match target {
        Target::Next => "Add at end".to_owned(),
        Target::At(t) if ((t - here) * fps).abs() < 0.5 => "Add at playhead".to_owned(),
        Target::At(t) => format!("Add at {}", (t * fps).round() as i32),
        Target::Change(_) => "Change".to_owned(),
    }
}

/// What a category of a list is called in the picker: the game's name
/// for it, but one that is the list's own name reads "General".
fn category_name(tab: Tab, name: &str) -> String {
    let list = TABS.iter().find(|(t, _)| *t == tab).map_or("", |(_, n)| *n);
    if name.is_empty() {
        SOUNDS.to_owned()
    } else if name.eq_ignore_ascii_case(list) {
        "General".to_owned()
    } else {
        name.to_owned()
    }
}

/// A row of the picker's lists: its name, and its length at the right.
/// The voice picker's rows are these too.
pub(super) fn list_row(
    ui: &mut Ui,
    k: &Look,
    text: &str,
    after: &str,
    right: &str,
    on: bool,
    id: Id,
) -> (Rect, egui::Response) {
    let (rect, _) = ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row), Sense::hover());
    let resp = ui.interact(rect, id, Sense::click());
    let hover = widgets::eased_on(ui.ctx(), id.with("hover"), resp.hovered(), 0.12);
    let chosen = widgets::eased_on(ui.ctx(), id.with("on"), on, 0.12);
    let fill = Theme::glass(k.t.hover, (255.0 * hover) as u8).lerp_to_gamma(k.t.select, chosen);
    ui.painter().rect_filled(rect, k.radius(), fill);
    let (color, dim) = if on {
        (k.t.text_bright, k.t.text)
    } else {
        (k.t.text, k.t.text_dim)
    };
    let p = ui.painter();
    let mut end = rect.right() - rect.height() - 4.0;
    if !right.is_empty() {
        let at = p.text(
            Pos2::new(end, rect.center().y),
            Align2::RIGHT_CENTER,
            right,
            k.small(),
            dim,
        );
        end = at.left() - 8.0;
    }
    let names = p.with_clip_rect(Rect::from_min_max(rect.min, Pos2::new(end, rect.bottom())).shrink(1.0));
    let name = names.text(
        Pos2::new(rect.left() + 8.0, rect.center().y),
        Align2::LEFT_CENTER,
        text,
        k.font(),
        color,
    );
    if !after.is_empty() {
        names.text(
            Pos2::new(name.right() + 8.0, rect.center().y),
            Align2::LEFT_CENTER,
            after,
            k.small(),
            dim,
        );
    }
    (rect, resp)
}

/// A row's play mark, which tries its sound: it eases in while the row
/// is chosen or under the pointer, and lights under the pointer. Gives
/// the mark's response. `why` greys it with the reason.
pub(super) fn play_mark(ui: &mut Ui, k: &Look, row: Rect, id: Id, shown: bool, why: Option<&str>) -> egui::Response {
    let mark = Rect::from_center_size(
        Pos2::new(row.right() - row.height() / 2.0, row.center().y),
        Vec2::splat(row.height()),
    );
    let play = ui
        .interact(mark, id.with("try"), Sense::click())
        .on_hover_text(why.unwrap_or("Try"));
    let can = why.is_none();
    let seen = widgets::eased_on(ui.ctx(), id.with("mark"), shown || play.hovered(), 0.12);
    let lit = widgets::eased_on(ui.ctx(), id.with("mark lit"), can && play.hovered(), 0.12);
    if lit > 0.0 {
        ui.painter().rect_filled(
            mark.shrink(2.0),
            k.radius(),
            Theme::glass(k.t.control, (255.0 * lit) as u8),
        );
    }
    if seen > 0.0 {
        let ink = if can {
            k.t.text.lerp_to_gamma(k.t.text_bright, lit)
        } else {
            k.t.text_dim
        };
        glyph(
            ui.painter(),
            k,
            mark.center(),
            icon::PLAY,
            12.0,
            Theme::glass(ink, (255.0 * seen) as u8),
        );
    }
    play
}

/// A search that changed the list chooses its first sound, unless the
/// chosen one is still in it.
fn follow_search(pk: &mut Picker, shown: &[&Item]) {
    if pk.search == pk.searched {
        return;
    }
    pk.searched = pk.search.clone();
    if !shown.iter().any(|i| Some(&i.source) == pk.chosen.as_ref()) {
        pk.chosen = shown.first().map(|i| i.source.clone());
    }
    pk.reveal = true;
}

/// Up or Down to the sound before or after the chosen one.
fn step(pk: &mut Picker, shown: &[&Item], down: bool) {
    let at = shown.iter().position(|i| Some(&i.source) == pk.chosen.as_ref());
    let next = match (at, down) {
        (None, _) => 0,
        (Some(i), true) => (i + 1).min(shown.len().saturating_sub(1)),
        (Some(i), false) => i.saturating_sub(1),
    };
    if let Some(item) = shown.get(next) {
        pk.chosen = Some(item.source.clone());
        pk.reveal = true;
    }
}

/// A sound's length as the picker shows it.
fn length_text(seconds: Option<f32>) -> String {
    match seconds {
        Some(s) if s >= 60.0 => format!("{}:{:02}", (s / 60.0) as i32, (s % 60.0) as i32),
        Some(s) => format!("{s:.1} s"),
        None => String::new(),
    }
}

/// A press outside the picker closes it, and goes no further.
pub fn swallow_outside(st: &mut State, menus_open: bool, input: &mut egui::RawInput) {
    let Some(rect) = st.scene_sound.picker.as_ref().and_then(|p| p.rect) else {
        return;
    };
    let mut close = false;
    input.events.retain(|e| match e {
        egui::Event::PointerButton { pos, pressed: true, .. } if !menus_open && !rect.contains(*pos) => {
            close = true;
            false
        }
        _ => true,
    });
    if close {
        st.scene_sound.picker = None;
        scene_sound::stop_trial(st);
    }
}

/// Draws the sound picker while it is open: a search and the list
/// (Music, Ambience, Effects, the project's sounds), the list's
/// categories beside their sounds (each with its length), a sound tried
/// from its play mark or Try, and the chosen one placed by Add (Change
/// for a card's), a double click or Enter; it stays open for the next.
/// Up and Down move through the sounds; Escape closes it, as a press
/// outside it does. The project's list imports a file into `Sounds`.
pub fn picker(ctx: &egui::Context, k: &Look, st: &mut State) {
    let Some(mut pk) = st.scene_sound.picker.clone() else {
        return;
    };
    let all = items(st, pk.tab);
    // The categories, the personalities' voice loops after the rest.
    let mut categories: Vec<String> = Vec::new();
    let mut voices: Vec<String> = Vec::new();
    for item in &all {
        let list = if item.voice { &mut voices } else { &mut categories };
        if !list.contains(&item.category) {
            list.push(item.category.clone());
        }
    }
    let first_voice = categories.len();
    categories.extend(voices);
    if pk.category.as_ref().is_none_or(|c| !categories.contains(c)) {
        pk.category = pk
            .chosen
            .as_ref()
            .and_then(|s| all.iter().find(|i| i.source == *s))
            .map(|i| i.category.clone())
            .or_else(|| categories.first().cloned());
    }
    let wanted = pk.search.trim().to_lowercase();
    let shown: Vec<&Item> = if wanted.is_empty() {
        all.iter()
            .filter(|i| Some(&i.category) == pk.category.as_ref())
            .collect()
    } else {
        all.iter()
            .filter(|i| i.name.to_lowercase().contains(&wanted) || i.category.to_lowercase().contains(&wanted))
            .collect()
    };
    follow_search(&mut pk, &shown);
    if pk.chosen.as_ref().is_none_or(|c| !shown.iter().any(|i| i.source == *c)) && wanted.is_empty() {
        if let Some(first) = shown.first() {
            if pk.chosen.as_ref().is_none_or(|c| !all.iter().any(|i| i.source == *c)) {
                pk.chosen = Some(first.source.clone());
            }
        }
    }
    let (up, down, enter) = ctx.input_mut(|i| {
        (
            i.consume_key(egui::Modifiers::NONE, egui::Key::ArrowUp),
            i.consume_key(egui::Modifiers::NONE, egui::Key::ArrowDown),
            i.consume_key(egui::Modifiers::NONE, egui::Key::Enter),
        )
    });
    if up || down {
        step(&mut pk, &shown, down);
    }
    let chosen = shown
        .iter()
        .find(|i| Some(&i.source) == pk.chosen.as_ref())
        .map(|i| (*i).clone());
    let mut try_item: Option<Item> = None;
    let mut stop_try = false;
    let mut place_item: Option<Item> = enter.then(|| chosen.clone()).flatten();
    let mut import = false;
    let trying = scene_sound::trying(st);
    let first_pass = ctx.cumulative_pass_nr() <= pk.opened + 1;
    let fps = st.doc.scene().sequence.fps.max(1.0);
    let here = super::playhead(st);
    let mut search_id = None;
    let id = Id::new("sound picker");
    let size = ctx
        .memory(|m| m.area_rect(id))
        .map_or(Vec2::new(WIDTH + 12.0, LISTS + 2.0 * k.field() + 36.0), |r| r.size());
    let screen = ctx.content_rect();
    let bounds = screen.with_max_y(screen.bottom() - k.d.status_height);
    let pos = super::voice::placement(size, pk.at.x, pk.anchor, bounds);
    // It eases in where it opens.
    let shown_at = widgets::eased_on(ctx, id.with(("in", pk.opened)), true, 0.15);
    let shown_area = egui::Area::new(id)
        .order(egui::Order::Foreground)
        .fixed_pos(pos + Vec2::new(0.0, 6.0 * (1.0 - shown_at)))
        .constrain(false)
        .show(ctx, |ui| {
            ui.set_opacity(shown_at);
            egui::Frame::popup(ui.style()).show(ui, |ui| {
                ui.set_width(WIDTH);
                ui.spacing_mut().item_spacing.y = 6.0;
                // The search, the list to show and the way to bring a file
                // into the project's sounds, on every list.
                let (head, _) = ui.allocate_exact_size(Vec2::new(WIDTH, k.field()), Sense::hover());
                let import_w = 96.0;
                let at = Rect::from_min_max(Pos2::new(head.right() - import_w, head.top()), head.max);
                if widgets::action_button(
                    ui,
                    k,
                    at,
                    id.with("import"),
                    Some(icon::DOWNLOAD_SIMPLE),
                    "Import",
                    true,
                )
                .clicked()
                {
                    import = true;
                }
                let combo = Rect::from_min_max(
                    Pos2::new(at.left() - 4.0 - (CATEGORIES - import_w - 4.0).max(120.0), head.top()),
                    Pos2::new(at.left() - 4.0, head.bottom()),
                );
                let search_rect = Rect::from_min_max(head.min, Pos2::new(combo.left() - 6.0, head.bottom()));
                let mut field = ui.new_child(UiBuilder::new().max_rect(search_rect));
                let search = widgets::search(&mut field, k, &mut pk.search, "Search", search_rect.width());
                // It takes the keys as it opens; after that only a click
                // puts them there, so that undo reaches the scene.
                if first_pass {
                    search.request_focus();
                }
                search_id = Some(search.id);
                let names: Vec<&str> = TABS.iter().map(|(_, n)| *n).collect();
                let at = TABS.iter().position(|(t, _)| *t == pk.tab).unwrap_or(0);
                let mut picked = at;
                widgets::combo(ui, k, combo, id.with("list"), &mut picked, &names);
                if picked != at {
                    pk.tab = TABS[picked].0;
                    pk.category = None;
                    pk.search.clear();
                    pk.searched.clear();
                    if pk.free {
                        pk.row = row_of(pk.tab);
                    }
                }
                let (body, _) = ui.allocate_exact_size(Vec2::new(WIDTH, LISTS), Sense::hover());
                let left = Rect::from_min_size(body.min, Vec2::new(CATEGORIES, LISTS));
                let right = Rect::from_min_max(Pos2::new(left.right() + 6.0, body.top()), body.max);
                widgets::boxed(ui.painter(), left, k.radius(), k.t.input, k.t.border);
                widgets::boxed(ui.painter(), right, k.radius(), k.t.input, k.t.border);
                let mut child = ui.new_child(UiBuilder::new().max_rect(left.shrink(3.0)));
                egui::ScrollArea::vertical()
                    .id_salt(id.with(("categories", picked)))
                    .auto_shrink(false)
                    .show(&mut child, |ui| {
                        ui.spacing_mut().item_spacing.y = 0.0;
                        for (n, name) in categories.iter().enumerate() {
                            // The personalities' voice loops under a heading
                            // of their own.
                            if n == first_voice {
                                if n > 0 {
                                    ui.add_space(4.0);
                                }
                                let (rect, _) =
                                    ui.allocate_exact_size(Vec2::new(ui.available_width(), k.d.row), Sense::hover());
                                ui.painter().text(
                                    Pos2::new(rect.left() + 8.0, rect.center().y),
                                    Align2::LEFT_CENTER,
                                    "Personalities",
                                    k.small(),
                                    k.t.text_dim,
                                );
                            }
                            let on = wanted.is_empty() && pk.category.as_ref() == Some(name);
                            let shown_name = category_name(pk.tab, name);
                            if list_row(ui, k, &shown_name, "", "", on, id.with(("category", name)))
                                .1
                                .clicked()
                            {
                                pk.category = Some(name.clone());
                                pk.chosen = all.iter().find(|i| i.category == *name).map(|i| i.source.clone());
                                pk.search.clear();
                                pk.searched.clear();
                            }
                        }
                    });
                let mut child = ui.new_child(UiBuilder::new().max_rect(right.shrink(3.0)));
                egui::ScrollArea::vertical()
                    .id_salt(id.with(("sounds", picked, pk.category.clone().filter(|_| wanted.is_empty()))))
                    .auto_shrink(false)
                    .show(&mut child, |ui| {
                        ui.spacing_mut().item_spacing.y = 0.0;
                        if shown.is_empty() {
                            ui.add_space(6.0);
                            let text = match pk.tab {
                                Tab::Project if wanted.is_empty() => "No sounds in the project",
                                Tab::Game(_) if all.is_empty() => "The game's sounds are not read",
                                _ => "No sounds",
                            };
                            ui.label(egui::RichText::new(text).color(k.t.text_dim));
                        }
                        for item in &shown {
                            let on = Some(&item.source) == pk.chosen.as_ref();
                            let row_id = id.with(("sound", item.source.key()));
                            let category = if wanted.is_empty() {
                                String::new()
                            } else {
                                category_name(pk.tab, &item.category)
                            };
                            let next = Rect::from_min_size(ui.cursor().min, Vec2::new(ui.available_width(), k.d.row));
                            let length = if ui.is_rect_visible(next) {
                                length_text(scene_sound::seconds(st, &item.source))
                            } else {
                                String::new()
                            };
                            let (rect, resp) = list_row(ui, k, &item.name, &category, &length, on, row_id);
                            if on && pk.reveal {
                                ui.scroll_to_rect(rect, Some(egui::Align::Center));
                            }
                            let play = play_mark(ui, k, rect, row_id, on || resp.hovered(), None);
                            if resp.clicked() || resp.double_clicked() || play.clicked() {
                                pk.chosen = Some(item.source.clone());
                            }
                            if play.clicked() {
                                try_item = Some((*item).clone());
                            }
                            if resp.double_clicked() {
                                place_item = Some((*item).clone());
                            }
                        }
                    });
                let (foot, _) = ui.allocate_exact_size(Vec2::new(WIDTH, k.field()), Sense::hover());
                let w: f32 = 120.0;
                // The place button is as wide as its longest name, so it
                // keeps one width as the playhead moves.
                let name = place_name(pk.target, fps, here);
                let wide = [name.as_str(), "Add at playhead"]
                    .iter()
                    .map(|t| {
                        ui.painter()
                            .layout_no_wrap((*t).to_owned(), k.font(), k.t.text)
                            .size()
                            .x
                    })
                    .fold(0.0, f32::max);
                let put_w = w.max((wide + 20.0 + 20.0).ceil());
                let put = Rect::from_min_size(
                    Pos2::new(foot.right() - put_w, foot.top()),
                    Vec2::new(put_w, foot.height()),
                );
                let test =
                    Rect::from_min_size(Pos2::new(put.left() - 4.0 - w, foot.top()), Vec2::new(w, foot.height()));
                let ready = chosen.is_some();
                let (mark, text) = if trying {
                    (icon::STOP, "Stop")
                } else {
                    (icon::PLAY, "Try")
                };
                if widgets::action_button(ui, k, test, id.with("try"), Some(mark), text, ready || trying).clicked() {
                    if trying {
                        stop_try = true;
                    } else {
                        try_item = chosen.clone();
                    }
                }
                let mark = match pk.target {
                    Target::Change(_) => icon::SWAP,
                    _ => icon::PLUS,
                };
                if widgets::action_button(ui, k, put, id.with("place"), Some(mark), &name, ready).clicked() {
                    place_item = chosen.clone();
                }
            });
        });
    pk.reveal = false;
    pk.rect = Some(shown_area.response.rect);
    if stop_try {
        scene_sound::stop_trial(st);
    }
    if let Some(item) = try_item {
        scene_sound::try_sound(st, &item.source, pk.row);
    }
    if import {
        st.ask(crate::state::Command::ImportSoundFile, ctx);
    }
    // Added, the card is selected and the picker stays for the next; the
    // keys go back to the scene, for undo.
    if let Some(item) = place_item {
        place(st, pk.row, pk.target, &item);
        if let Some(search) = search_id {
            ctx.memory_mut(|m| m.surrender_focus(search));
        }
    }
    st.scene_sound.last_tab = Some(pk.tab);
    let close = ctx.input(|i| i.key_pressed(egui::Key::Escape));
    if close {
        scene_sound::stop_trial(st);
        st.scene_sound.picker = None;
    } else if st.scene_sound.picker.is_some() {
        st.scene_sound.picker = Some(pk);
    }
}

/// A file just imported into the project's sounds: the open picker
/// shows and chooses it.
pub fn imported(st: &mut State, rel: &str) {
    if let Some(pk) = &mut st.scene_sound.picker {
        pk.tab = Tab::Project;
        pk.category = Some(crate::content::parent(rel).to_owned());
        pk.chosen = Some(SoundSource::File(rel.to_owned()));
        pk.search.clear();
        pk.searched.clear();
        pk.reveal = true;
    }
}

/// Draws the cards of a sound row in its lane: each in the sound colour
/// with its fades as slanted edges, its name, a notch where a looping
/// sound starts over or a line where one played once ends, and its
/// volume, loop and mute marks. Gives the cards drawn.
pub fn draw(ui: &Ui, k: &Look, st: &State, span: &Span, lane: Rect, row: SoundRow) -> Vec<Drawn> {
    let t = &k.t;
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let p = ui.painter().with_clip_rect(lane.intersect(span.rect));
    let (top, bottom) = (lane.top() + 3.0, lane.bottom() - 4.0);
    let pointer = ui.input(|i| i.pointer.hover_pos()).filter(|at| lane.contains(*at));
    let busy = st.anim.card_drag.is_some() || st.anim.drag.is_some();
    let tint = tint();
    let mut out = Vec::new();
    for card in sequence.sounds(row) {
        let Some(sound) = &card.sound else { continue };
        let (from, to) = cards::eased_span(ui, card, fps);
        let (x0, x1) = (span.x(from) + 0.5, span.x(to) - 0.5);
        let rect = Rect::from_min_max(Pos2::new(x0, top), Pos2::new(x1.max(x0 + 2.0), bottom));
        out.push(Drawn { rect, id: card.id });
        if rect.right() < lane.left() || rect.left() > lane.right() {
            continue;
        }
        let id = cards::card_id(card.id);
        let hovered = !busy && pointer.is_some_and(|at| rect.contains(at));
        let hover = widgets::eased_on(ui.ctx(), id.with("hover"), hovered, 0.12);
        let chosen = widgets::eased_on(ui.ctx(), id.with("chosen"), st.anim.cards.contains(&card.id), 0.15);
        let (fill, line, text) = if card.off {
            (Theme::glass(tint, 22), Theme::glass(tint, 70), t.text_dim)
        } else {
            let lit = (70.0 + 22.0 * hover) as u8;
            (Theme::glass(tint, lit), Theme::glass(tint, 200), t.text_bright)
        };
        let scale = cards::scale_of(card, from, to, fps);
        let px = span.px * scale;
        let fade_in = widgets::eased(ui.ctx(), id.with("blend"), card.blend_in * fps, 0.14) * px;
        let fade_out = widgets::eased(ui.ctx(), id.with("fade out"), sound.fade_out * fps, 0.14) * px;
        let (fade_in, fade_out) = (fade_in.min(rect.width()), fade_out.min(rect.width()));
        // The fades: the top edge reaches full height after the fade in
        // and leaves it at the fade out.
        let (left_top, right_top) = (rect.left() + fade_in, rect.right() - fade_out);
        if fade_in > 1.0 || fade_out > 1.0 {
            let (a, b) = if left_top <= right_top {
                (left_top, right_top)
            } else {
                let mid = (left_top + right_top) * 0.5;
                (mid, mid)
            };
            p.add(egui::Shape::convex_polygon(
                vec![
                    Pos2::new(a, rect.top()),
                    Pos2::new(b, rect.top()),
                    rect.right_bottom(),
                    rect.left_bottom(),
                ],
                fill,
                Stroke::new(1.0, line),
            ));
        } else {
            p.rect_filled(rect, 3.0, fill);
            p.rect_stroke(rect, 3.0, Stroke::new(1.0, line), StrokeKind::Inside);
        }
        // Where the sound starts over, or where one played once ends.
        if let Some(seconds) = scene_sound::known_seconds(st, &sound.source).filter(|s| *s > 0.0) {
            let at = |s: f32| span.x(from + s * fps * scale);
            let notch = cards::notch_length(rect.height(), k.small().size);
            if sound.looping {
                let room = seconds * fps * span.px;
                let mut k_ = (card.clip_in / seconds).floor() + 1.0;
                let mut n = 0;
                while room >= 3.0 && n < 2000 {
                    let s = k_ * seconds - card.clip_in;
                    if s >= card.length - 0.5 / fps {
                        break;
                    }
                    if s > 0.5 / fps {
                        let x = at(s);
                        hair_v(&p, x, rect.top() + 1.0, rect.top() + 1.0 + notch, line);
                        hair_v(&p, x, rect.bottom() - 1.0 - notch, rect.bottom() - 1.0, line);
                    }
                    k_ += 1.0;
                    n += 1;
                }
            } else {
                let s = seconds - card.clip_in;
                if s > 0.0 && s < card.length - 0.5 / fps {
                    let x = at(s);
                    hair_v(&p, x, rect.top() + 1.0, rect.bottom() - 1.0, line);
                    let rest = Rect::from_min_max(
                        Pos2::new(x + 1.0, rect.top() + 1.0),
                        Pos2::new(rect.right() - 1.0, rect.bottom() - 1.0),
                    );
                    p.rect_filled(rest, 0.0, Theme::glass(t.panel, 90));
                }
            }
        }
        // The name at the left, its volume and marks at the right, each end
        // in sight while that end is scrolled off; the name cut short
        // before them, and they give way before the name does.
        let inner = p.with_clip_rect(rect.shrink2(Vec2::new(2.0, 0.0)).intersect(p.clip_rect()));
        let y = rect.center().y;
        let left =
            (rect.left() + fade_in.min(rect.width() * 0.5) + 4.0).max((lane.left() + 2.0).min(rect.right() - 60.0));
        let right = (rect.right() - fade_out.min(rect.width() * 0.3)).min(lane.right()) - 7.0;
        glyph(&inner, k, Pos2::new(left + 7.0, y), row_glyph(row), 12.0, text);
        let volume =
            ((sound.volume - 1.0).abs() > 0.005).then(|| format!("{}%", (sound.volume * 100.0).round() as i32));
        let marks: Vec<&str> = [(card.off, icon::EYE_SLASH), (sound.looping, icon::REPEAT)]
            .into_iter()
            .filter_map(|(has, mark)| has.then_some(mark))
            .collect();
        let width = |s: &str| p.layout_no_wrap(s.to_owned(), k.small(), text).size().x;
        let label = cards::label_layout(
            left + 17.0,
            right,
            width(&card.clip.name),
            volume.as_deref().map(width),
            marks.len(),
        );
        widgets::elided_text(
            &inner,
            Pos2::new(left + 17.0, y),
            &card.clip.name,
            k.small(),
            text,
            label.name_room,
        );
        if let (Some(at), Some(v)) = (label.times_at, &volume) {
            inner.text(Pos2::new(at, y), Align2::RIGHT_CENTER, v, k.small(), text);
        }
        for (x, mark) in label.marks.iter().zip(&marks) {
            glyph(&inner, k, Pos2::new(*x, y), mark, 11.0, Theme::glass(text, 190));
        }
        if chosen > 0.0 {
            p.rect_stroke(
                rect,
                3.0,
                Stroke::new(1.5, Theme::glass(t.select_bright, (255.0 * chosen) as u8)),
                StrokeKind::Outside,
            );
        }
        if hover > 0.0 && rect.width() > 16.0 {
            // The corners that set the fades, and the handles that trim.
            let alpha = (220.0 * hover) as u8;
            let a = Pos2::new(left_top.max(rect.left() + 1.0), rect.top() + 1.0);
            let b = Pos2::new(right_top.min(rect.right() - 1.0), rect.top() + 1.0);
            p.add(egui::Shape::convex_polygon(
                vec![a, a + Vec2::new(7.0, 0.0), a + Vec2::new(0.0, 7.0)],
                Theme::glass(t.text_bright, alpha),
                Stroke::NONE,
            ));
            p.add(egui::Shape::convex_polygon(
                vec![b, b + Vec2::new(0.0, 7.0), b + Vec2::new(-7.0, 0.0)],
                Theme::glass(t.text_bright, alpha),
                Stroke::NONE,
            ));
            for x in [rect.left() + 2.0, rect.right() - 5.0] {
                p.rect_filled(
                    Rect::from_min_max(Pos2::new(x, rect.top() + 4.0), Pos2::new(x + 3.0, rect.bottom() - 4.0)),
                    1.0,
                    Theme::glass(t.text_bright, alpha),
                );
            }
        }
    }
    out
}

/// The Sound group's cards as thin bars on its folded line.
pub fn bars(ui: &Ui, st: &State, span: &Span, p: &egui::Painter, rect: Rect) {
    let sequence = &st.doc.scene().sequence;
    let fps = sequence.fps.max(1.0);
    let y = rect.center().y;
    for row in SoundRow::ALL {
        for card in sequence.sounds(row) {
            let (from, to) = cards::eased_span(ui, card, fps);
            let bar = Rect::from_min_max(
                Pos2::new(span.x(from) + 0.5, y - 5.0),
                Pos2::new((span.x(to) - 0.5).max(span.x(from) + 2.0), y + 5.0),
            );
            let alpha = if card.off { 40 } else { 130 };
            p.rect_filled(bar, 2.0, Theme::glass(tint(), alpha));
        }
    }
}

/// The menu of a sound card: the cards selected with it, for what acts
/// on several.
pub fn card_items(ui: &mut Ui, k: &Look, st: &mut State, id: u32, rect: Rect) {
    let sequence = st.doc.scene().sequence.clone();
    let Some((owner, card)) = sequence.card(id).map(|(o, c)| (o, c.clone())) else {
        ui.close();
        return;
    };
    let (Some(row), Some(sound)) = (SoundRow::of(owner), card.sound.clone()) else {
        ui.close();
        return;
    };
    let fps = sequence.fps.max(1.0);
    let here = st.clock;
    let selected: Vec<u32> = if st.anim.cards.contains(&id) {
        st.anim.cards.iter().copied().collect()
    } else {
        vec![id]
    };
    if widgets::menu_item(ui, k, icon::SWAP, "Change sound", "", true) {
        let ctx = ui.ctx().clone();
        open(
            st,
            &ctx,
            Some(row),
            Target::Change(id),
            Pos2::new(rect.left(), rect.bottom()),
            rect,
        );
        ui.close();
    }
    if widgets::menu_item(ui, k, icon::PLAY, "Try", "", true) {
        scene_sound::try_sound(st, &sound.source, row);
        ui.close();
    }
    ui.separator();
    let can = card_edit::can_split(&card, here, fps);
    let why = if can { "" } else { "The playhead is not over the card" };
    if widgets::menu_item_why(ui, k, icon::SCISSORS, "Split at playhead", "", can, why) {
        edit(st, |s| {
            card_edit::split(s, id, here, &|c| cards::sound_clip(c));
        });
    }
    if widgets::menu_item(ui, k, icon::COPY, "Duplicate", "Ctrl+D", true) {
        st.anim.cards = selected.iter().copied().collect();
        cards::duplicate_selected(st);
    }
    let seconds = scene_sound::known_seconds(st, &sound.source);
    let rest = seconds.map(|s| s - card.clip_in).filter(|s| *s > 0.0);
    let (can, why) = match rest {
        None => (false, "The sound is not read yet"),
        Some(r) if (r - card.length).abs() < 0.5 / fps => (false, "It is as long as its sound"),
        _ => (true, ""),
    };
    if widgets::menu_item_why(ui, k, icon::ARROWS_IN_LINE_HORIZONTAL, "Fit to sound", "", can, why) {
        if let Some(rest) = rest {
            edit(st, |s| {
                card_edit::set_length(s, id, (rest * fps).round().max(1.0) / fps)
            });
        }
    }
    ui.separator();
    if widgets::check_item(ui, k, sound.looping, "Loop", "").clicked() {
        let on = !sound.looping;
        edit(st, |s| each_sound(s, &selected, |_, c| c.looping = on));
        ui.close();
    }
    widgets::menu_sub(ui, k, icon::SPEAKER_HIGH, "Volume", |ui| {
        for percent in [100, 75, 50, 25] {
            let on = (sound.volume * 100.0 - percent as f32).abs() < 0.5;
            if widgets::check_item(ui, k, on, &format!("{percent}%"), "").clicked() {
                edit(st, |s| {
                    each_sound(s, &selected, |_, c| c.volume = percent as f32 / 100.0)
                });
                ui.close();
            }
        }
    });
    if widgets::check_item(ui, k, card.off, "Mute", "").clicked() {
        let off = !card.off;
        edit(st, |s| card_edit::mute(s, &selected, off));
        ui.close();
    }
    ui.separator();
    if widgets::menu_item(ui, k, icon::TRASH, "Delete", "Del", true) {
        st.anim.cards = selected.iter().copied().collect();
        cards::delete_selected(st);
    }
    if widgets::menu_item(ui, k, icon::ARROW_LINE_LEFT, "Ripple delete", "Shift+Del", true) {
        st.anim.cards = selected.iter().copied().collect();
        cards::ripple_delete_selected(st);
    }
}

/// Changes the sound of each card of `ids`.
pub fn each_sound(sequence: &mut crate::sequence::Sequence, ids: &[u32], f: impl Fn(&Card, &mut SoundClip)) {
    for card in sequence.tracks.iter_mut().flat_map(|t| &mut t.cards) {
        if ids.contains(&card.id) {
            let shape = card.clone();
            if let Some(sound) = &mut card.sound {
                f(&shape, sound);
            }
        }
    }
}

/// The menu of empty time on a sound row at `t` seconds; `pos` and
/// `lane` place the picker.
pub fn empty_items(ui: &mut Ui, k: &Look, st: &mut State, row: SoundRow, t: f32, pos: Pos2, lane: Rect) {
    let fps = st.doc.scene().sequence.fps.max(1.0);
    let t = ((t * fps).round() / fps).max(0.0);
    let text = format!("Add sound at {}", (t * fps).round() as i32);
    if widgets::menu_item(ui, k, icon::PLUS, &text, "", true) {
        let ctx = ui.ctx().clone();
        open(
            st,
            &ctx,
            Some(row),
            Target::At(t),
            Pos2::new(pos.x, lane.bottom()),
            lane,
        );
        ui.close();
    }
    ui.separator();
    row_items(ui, k, st, row);
}

/// What a sound row's name adds to its menu.
pub fn row_items(ui: &mut Ui, k: &Look, st: &mut State, row: SoundRow) {
    let ids: Vec<u32> = st.doc.scene().sequence.sounds(row).iter().map(|c| c.id).collect();
    if widgets::menu_item(ui, k, icon::SELECTION_ALL, "Select all cards", "", !ids.is_empty()) {
        st.anim.cards = ids.iter().copied().collect();
        st.anim.selected.clear();
        st.doc.selected = None;
    }
    let all_off = !ids.is_empty() && st.doc.scene().sequence.sounds(row).iter().all(|c| c.off);
    if widgets::check_item(ui, k, all_off, "Mute row", "").clicked() {
        edit(st, |s| card_edit::mute(s, &ids, !all_off));
        ui.close();
    }
}

/// A sound of the project dragged from Content over the Sound group: a
/// ghost card where it would go, and let go, a card there. Over the
/// group's own line it goes to the Sounds row.
pub fn drop(ui: &Ui, k: &Look, st: &mut State, span: &Span, lanes: &[(Rect, SoundRow)]) {
    let file = egui::DragAndDrop::payload::<crate::content_panel::DragFile>(ui.ctx())
        .filter(|f| scene_sound::is_sound_file(&f.0));
    let pos = ui.input(|i| i.pointer.hover_pos());
    let (Some(file), Some(pos)) = (file, pos) else { return };
    let Some(&(lane, row)) = lanes.iter().find(|(r, _)| r.contains(pos)) else {
        return;
    };
    let source = SoundSource::File(file.0.clone());
    let item = Item {
        name: crate::content::stem(&file.0).to_owned(),
        category: String::new(),
        looping: false,
        volume: 1.0,
        voice: false,
        source: source.clone(),
    };
    let seconds = scene_sound::seconds(st, &source);
    let fps = st.doc.scene().sequence.fps.max(1.0);
    let t = (span.frame(pos.x).round() / fps).max(0.0);
    let mut trial = st.doc.scene().sequence.clone();
    let made = add(&mut trial, row, Some(t), &item, seconds);
    let Some((_, ghost_card)) = made.and_then(|id| trial.card(id)) else {
        return;
    };
    let (from, to) = (ghost_card.start, ghost_card.end());
    let ghost = Rect::from_min_max(
        Pos2::new(span.x(from * fps), lane.top() + 3.0),
        Pos2::new(span.x(to * fps).max(span.x(from * fps) + 4.0), lane.bottom() - 4.0),
    );
    let shown = widgets::eased_on(ui.ctx(), Id::new("rk timeline sound drop"), true, 0.12);
    let p = ui.painter().with_clip_rect(span.rect);
    p.rect_filled(ghost, 3.0, Theme::glass(tint(), (60.0 * shown) as u8));
    p.rect_stroke(
        ghost,
        3.0,
        Stroke::new(1.5, Theme::glass(k.t.select_bright, (255.0 * shown) as u8)),
        StrokeKind::Outside,
    );
    p.with_clip_rect(ghost.intersect(span.rect)).text(
        Pos2::new(ghost.left() + 8.0, ghost.center().y),
        Align2::LEFT_CENTER,
        &item.name,
        k.small(),
        k.t.text_bright,
    );
    if !ui.input(|i| i.pointer.any_released()) {
        return;
    }
    egui::DragAndDrop::clear_payload(ui.ctx());
    st.doc.end_gesture();
    st.doc.edit_sequence(trial, false);
    cards::prune(st);
    if let Some(id) = made {
        cards::select(st, id, false);
    }
}

/// The sound card selected on the Timeline, for Properties: the first
/// of the cards selected that is one.
pub fn selected_card(st: &State) -> Option<(SoundRow, Card)> {
    let sequence = &st.doc.scene().sequence;
    let mut ids: Vec<u32> = st.anim.cards.iter().copied().collect();
    ids.sort_unstable();
    ids.into_iter().find_map(|id| {
        let (object, card) = sequence.card(id)?;
        Some((SoundRow::of(object)?, card.clone()))
    })
}

/// The share of its height an empty sound row keeps.
pub const THIN: f32 = 0.62;

/// Which of the sound rows show at their full height: those with cards,
/// and all three while a sound is being chosen or dragged in from
/// Content. The others show thin.
pub fn wanted(st: &State) -> [bool; 3] {
    let choosing = st.scene_sound.picker.is_some() || st.scene_sound.dragging;
    let sequence = &st.doc.scene().sequence;
    SoundRow::ALL.map(|row| choosing || !sequence.sounds(row).is_empty())
}

/// What a sound row's share of its height is remembered by.
pub fn shown_key(row: SoundRow) -> String {
    format!("sound row/{}", row.name())
}

/// Eases the sound rows between thin and full as they empty and fill,
/// before the rows are listed.
pub fn ease_rows(ctx: &egui::Context, st: &mut State, id: Id) {
    st.scene_sound.dragging = dragging_sound(ctx);
    for (row, on) in SoundRow::ALL.into_iter().zip(wanted(st)) {
        let key = shown_key(row);
        let full = widgets::eased_on(ctx, id.with(("sound row", key.as_str())), on, 0.18);
        st.anim.folding.insert(key, full);
    }
}

/// Whether a sound file is being dragged from Content, for the rows to
/// show as places to drop it.
pub fn dragging_sound(ctx: &egui::Context) -> bool {
    egui::DragAndDrop::payload::<crate::content_panel::DragFile>(ctx).is_some_and(|f| scene_sound::is_sound_file(&f.0))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::sequence::Sequence;

    #[test]
    fn every_personality_has_its_voice_loops_category() {
        assert_eq!(personality_of(41), Some(0));
        assert_eq!(personality_of(70), Some(29));
        assert_eq!(personality_of(88), Some(30));
        assert_eq!(personality_of(91), Some(33));
        assert_eq!(personality_of(97), Some(34));
        assert_eq!(personality_of(100), Some(37));
        assert_eq!(personality_of(103), Some(38));
        assert_eq!(personality_of(40), None);
        assert_eq!(personality_of(-1), None);
        assert_eq!(personality_of(80), None);
        let last = crate::profile::PERSONALITIES.len() - 1;
        assert_eq!(crate::profile::PERSONALITIES[last], "Meticulous");
    }

    fn item(looping: bool) -> Item {
        Item {
            source: SoundSource::Game {
                bundle: "sound/data/bgm/bgm_00.unity3d".to_owned(),
                clip: "bgm_00".to_owned(),
            },
            name: "Title".to_owned(),
            category: String::new(),
            looping,
            volume: 0.8,
            voice: false,
        }
    }

    #[test]
    fn a_sound_goes_at_the_end_or_at_a_time_as_long_as_it_or_the_scene() {
        let mut s = Sequence::default();
        // A loop runs to the scene's end; it never stretches its sound.
        let music = add(&mut s, SoundRow::Music, Some(2.0), &item(true), Some(100.0)).unwrap();
        let (_, card) = s.card(music).unwrap();
        assert_eq!((card.start, card.length, card.speed), (2.0, 8.0, 1.0));
        assert_eq!(card.sound.as_ref().unwrap().volume, 0.8);
        // Once: as long as its sound, after the row's last card.
        let once = add(&mut s, SoundRow::Sounds, None, &item(false), Some(1.5)).unwrap();
        let next = add(&mut s, SoundRow::Sounds, None, &item(false), Some(1.5)).unwrap();
        assert_eq!(s.card(once).unwrap().1.start, 0.0);
        let (_, card) = s.card(next).unwrap();
        assert_eq!((card.start, card.length), (1.5, 1.5));
        // On a card: after it; up to the next card at most.
        let between = add(&mut s, SoundRow::Sounds, Some(0.5), &item(false), Some(5.0)).unwrap();
        assert_eq!(s.card(between).unwrap().1.start, 3.0);
        assert!(s
            .sounds(SoundRow::Sounds)
            .windows(2)
            .all(|w| w[0].end() <= w[1].start + 1e-4));
        // Changing the sound keeps the card where it is.
        let mut other = item(false);
        other.source = SoundSource::File("Sounds/bell.ogg".to_owned());
        other.name = "bell".to_owned();
        replace(&mut s, once, &other);
        let (_, card) = s.card(once).unwrap();
        assert_eq!((card.start, card.clip.name.as_str()), (0.0, "bell"));
    }

    fn state() -> State {
        State::new(crate::project::Project::none(), crate::scene::Scene::new())
    }

    #[test]
    fn a_rows_plus_opens_its_list_and_the_groups_the_last_one() {
        let mut st = state();
        let ctx = egui::Context::default();
        let at = (Pos2::ZERO, Rect::NOTHING);
        open(&mut st, &ctx, Some(SoundRow::Music), Target::Next, at.0, at.1);
        assert_eq!(st.scene_sound.picker.as_ref().unwrap().tab, Tab::Game(List::Music));
        open(&mut st, &ctx, Some(SoundRow::Ambience), Target::Next, at.0, at.1);
        assert_eq!(st.scene_sound.picker.as_ref().unwrap().tab, Tab::Game(List::Ambience));
        // Closed on the project's list, the group's + opens on it again.
        st.scene_sound.picker = None;
        st.scene_sound.last_tab = Some(Tab::Project);
        open(&mut st, &ctx, None, Target::At(0.0), at.0, at.1);
        let pk = st.scene_sound.picker.as_ref().unwrap();
        assert_eq!((pk.tab, pk.row, pk.free), (Tab::Project, SoundRow::Sounds, true));
        // With no list shown yet, the effects.
        st.scene_sound.picker = None;
        st.scene_sound.last_tab = None;
        open(&mut st, &ctx, None, Target::At(0.0), at.0, at.1);
        assert_eq!(st.scene_sound.picker.as_ref().unwrap().tab, Tab::Game(List::Effects));
    }

    #[test]
    fn adding_selects_the_new_card_and_the_next_add_goes_after_it() {
        let mut st = state();
        let target = Target::At(0.0);
        let first = place(&mut st, SoundRow::Sounds, target, &item(false)).unwrap();
        assert_eq!(st.anim.cards.iter().copied().collect::<Vec<_>>(), vec![first]);
        // The button still adds, at the same place: after the card there.
        assert_eq!(place_name(target, 30.0, 0.0), "Add at playhead");
        let second = place(&mut st, SoundRow::Sounds, target, &item(false)).unwrap();
        assert_ne!(first, second);
        assert_eq!(st.anim.cards.iter().copied().collect::<Vec<_>>(), vec![second]);
        let sequence = &st.doc.scene().sequence;
        assert!(sequence.card(second).unwrap().1.start >= sequence.card(first).unwrap().1.end() - 1e-4);
        // Each add is a step of its own.
        st.doc.undo();
        assert!(st.doc.scene().sequence.card(second).is_none());
        assert!(st.doc.scene().sequence.card(first).is_some());
    }

    #[test]
    fn the_place_button_and_lengths_read_as_they_should() {
        assert_eq!(place_name(Target::Next, 30.0, 0.0), "Add at end");
        assert_eq!(place_name(Target::At(0.0), 30.0, 0.0), "Add at playhead");
        assert_eq!(place_name(Target::At(2.0), 30.0, 2.0), "Add at playhead");
        assert_eq!(place_name(Target::At(2.0), 30.0, 0.0), "Add at 60");
        assert_eq!(place_name(Target::Change(3), 30.0, 0.0), "Change");
        // A category named as its list is the list's general one.
        assert_eq!(category_name(Tab::Game(List::Effects), "Effects"), "General");
        assert_eq!(category_name(Tab::Game(List::Effects), "Pure"), "Pure");
        assert_eq!(category_name(Tab::Project, ""), SOUNDS);
        assert_eq!(length_text(Some(5.04)), "5.0 s");
        assert_eq!(length_text(Some(125.0)), "2:05");
        assert_eq!(length_text(None), "");
    }
}
