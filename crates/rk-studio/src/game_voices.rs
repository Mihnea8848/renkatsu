// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The Voice lines library, the window that copies the game's own voice
//! lines (`rk_chara::game_voices`) into the project: the personalities as
//! a tree at the left, each with its H and everyday situations, and the
//! lines of the one chosen at the right with their words, searched by
//! them. A line is tried from its play mark or a double click. The lines
//! chosen, else every line that shows, are imported.
//!
//! An imported line is the game's clip as a file of the project's
//! `Sounds/Voices/<personality>/<situation>` folder, an Ogg Vorbis file
//! as the game coded it, whose tags keep the words, the personality and
//! where it came from: the project plays it without the game. Such a
//! file goes on a character's Voice row as a line of the voice library
//! does, and on the scene's sound rows as any sound.
//!
//! The index is read on a thread of its own, from its cache once read.

use crate::state::{Look, State};
use crate::widgets::{self, hair_v};
use egui::{Align2, Pos2, Rect, Ui, Vec2};
use rk_chara::game_voices::{GameVoiceIndex, Line, Source, VoiceTags};
use rk_chara::translations::Translations;
use rk_vfs::Game;
use std::collections::HashSet;
use std::path::{Path, PathBuf};
use std::sync::mpsc::{channel, Receiver, TryRecvError};
use std::sync::Arc;

/// The folder of the project's sounds imported lines go in.
pub const VOICES: &str = "Voices";

/// From this many bytes an import asks first.
pub const LARGE: u64 = 50 << 20;

/// The game's own characters' names, by the number their folder has.
const CHARACTERS: [(i32, &str); 4] = [
    (-1, "School nurse"),
    (-2, "Maths teacher"),
    (-4, "Homeroom teacher"),
    (-5, "Idol"),
];

/// A personality's name: the Profile page's, or the game character's.
pub fn personality_name(number: i32) -> String {
    if let Some(name) = usize::try_from(number)
        .ok()
        .and_then(|n| crate::profile::PERSONALITIES.get(n))
    {
        return (*name).to_owned();
    }
    CHARACTERS.iter().find(|(n, _)| *n == number).map_or_else(
        || format!("Character {}", number.unsigned_abs()),
        |(_, s)| (*s).to_owned(),
    )
}

/// A line of the index: its personality, source, situation and place.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Pick {
    pub personality: usize,
    pub source: Source,
    pub situation: usize,
    pub line: usize,
}

impl Pick {
    pub fn line<'a>(&self, index: &'a GameVoiceIndex) -> Option<&'a Line> {
        let p = index.personalities.get(self.personality)?;
        p.situations(self.source).get(self.situation)?.lines.get(self.line)
    }

    /// What the line's file keeps of it.
    pub fn tags(&self, index: &GameVoiceIndex) -> Option<VoiceTags> {
        let p = index.personalities.get(self.personality)?;
        let situation = p.situations(self.source).get(self.situation)?;
        let line = situation.lines.get(self.line)?;
        Some(VoiceTags {
            text: line.text.clone(),
            personality: p.number,
            personality_name: personality_name(p.number),
            source: self.source,
            situation: situation.label.clone(),
            bundle: line.bundle.clone(),
            clip: line.clip.clone(),
        })
    }
}

/// What the tree has chosen: a personality, one of its sources, or one
/// of the source's situations.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub struct View {
    pub personality: Option<usize>,
    pub source: Option<Source>,
    pub situation: Option<usize>,
}

/// The lines a view holds, that a search leaves.
pub fn shown(index: &GameVoiceIndex, view: View, search: &str, tr: Option<&Translations>) -> Vec<Pick> {
    let wanted = search.trim().to_lowercase();
    let mut out = Vec::new();
    for (pi, p) in index.personalities.iter().enumerate() {
        if view.personality.is_some_and(|v| v != pi) {
            continue;
        }
        for source in Source::ALL {
            if view.source.is_some_and(|s| s != source) {
                continue;
            }
            for (si, s) in p.situations(source).iter().enumerate() {
                if view.situation.is_some_and(|v| v != si) {
                    continue;
                }
                for (li, line) in s.lines.iter().enumerate() {
                    let hit = wanted.is_empty()
                        || line.text.to_lowercase().contains(&wanted)
                        || line.clip.to_lowercase().contains(&wanted)
                        || line
                            .english_with(tr)
                            .is_some_and(|e| e.to_lowercase().contains(&wanted));
                    if hit {
                        out.push(Pick {
                            personality: pi,
                            source,
                            situation: si,
                            line: li,
                        });
                    }
                }
            }
        }
    }
    out
}

/// The sizes of the lines to import, measured on a thread.
#[derive(Default)]
struct Measure {
    /// What was measured or is being.
    key: u64,
    incoming: Option<Receiver<u64>>,
    bytes: Option<u64>,
}

/// The Voice lines library.
pub struct VoiceShelf {
    index: Option<Arc<GameVoiceIndex>>,
    /// The thread that reads the index, while it does.
    incoming: Option<Receiver<GameVoiceIndex>>,
    game: Option<Arc<Game>>,
    /// Personalities and their sources unfolded in the tree.
    open: HashSet<(usize, Option<Source>)>,
    view: View,
    pub search: String,
    /// The lines that show, for the view and search they were made for.
    shown: Vec<Pick>,
    shown_for: Option<(View, String, bool)>,
    pub chosen: HashSet<Pick>,
    /// Where a Shift click's range starts.
    anchor: Option<Pick>,
    /// The line tried, while it plays.
    trial: Option<rk_audio::SourceId>,
    measure: Measure,
}

impl VoiceShelf {
    /// Opens the library: at once with the index read before, else
    /// reading it on a thread (at once in a scripted run).
    pub fn open(st: &mut State) -> VoiceShelf {
        let mods = st.project.mods_dir();
        let game = st.games.shared(&mods).ok();
        let mut shelf = VoiceShelf {
            index: None,
            incoming: None,
            game: game.clone(),
            open: HashSet::new(),
            view: View::default(),
            search: String::new(),
            shown: Vec::new(),
            shown_for: None,
            chosen: HashSet::new(),
            anchor: None,
            trial: None,
            measure: Measure::default(),
        };
        if let Some((at, index)) = &st.game_voice_index {
            if *at == mods {
                shelf.take(index.clone());
                return shelf;
            }
        }
        let Some(game) = game else {
            shelf.take(Arc::new(GameVoiceIndex::default()));
            return shelf;
        };
        if st.scripted {
            let index = Arc::new(GameVoiceIndex::load(&game));
            st.game_voice_index = Some((mods, index.clone()));
            shelf.take(index);
            return shelf;
        }
        let (send, receive) = channel();
        let spawned = std::thread::Builder::new().name("voice lines".into()).spawn(move || {
            let _ = send.send(GameVoiceIndex::load(&game));
        });
        shelf.incoming = spawned.is_ok().then_some(receive);
        shelf
    }

    fn take(&mut self, index: Arc<GameVoiceIndex>) {
        // The first personality open on its H lines.
        if !index.personalities.is_empty() {
            self.open.insert((0, None));
            self.view = View {
                personality: Some(0),
                source: None,
                situation: None,
            };
        }
        self.index = Some(index);
        self.shown_for = None;
    }

    /// Takes the index once read. Gives whether it is still being read.
    fn advance(&mut self, st: &mut State) -> bool {
        let Some(incoming) = self.incoming.take() else {
            return false;
        };
        match incoming.try_recv() {
            Ok(index) => {
                let index = Arc::new(index);
                st.game_voice_index = Some((st.project.mods_dir(), index.clone()));
                self.take(index);
                false
            }
            Err(TryRecvError::Empty) => {
                self.incoming = Some(incoming);
                true
            }
            Err(TryRecvError::Disconnected) => false,
        }
    }

    /// The lines that show, made again when the view or search changed.
    fn refresh_shown(&mut self, tr: Option<&Translations>) {
        let key = (self.view, self.search.trim().to_lowercase(), tr.is_some());
        if self.shown_for.as_ref() == Some(&key) {
            return;
        }
        self.shown = self
            .index
            .as_ref()
            .map(|i| shown(i, self.view, &self.search, tr))
            .unwrap_or_default();
        self.shown_for = Some(key);
    }

    /// The lines an import copies: those chosen, else all that show, in
    /// the order they show.
    pub fn to_import(&self) -> Vec<Pick> {
        if self.chosen.is_empty() {
            self.shown.clone()
        } else {
            self.shown.iter().filter(|p| self.chosen.contains(p)).copied().collect()
        }
    }

    /// Measures the lines to import on a thread when they changed, and
    /// takes the size once measured.
    fn measure(&mut self, picks: &[Pick]) {
        use std::hash::{Hash, Hasher};
        let mut h = std::collections::hash_map::DefaultHasher::new();
        picks.hash(&mut h);
        let key = h.finish();
        if key != self.measure.key {
            self.measure = Measure {
                key,
                incoming: None,
                bytes: None,
            };
            if let (Some(game), Some(index)) = (self.game.clone(), self.index.clone()) {
                let lines: Vec<Line> = picks.iter().filter_map(|p| p.line(&index).cloned()).collect();
                let (send, receive) = channel();
                let spawned = std::thread::Builder::new().name("voice sizes".into()).spawn(move || {
                    let total = lines
                        .iter()
                        .map(|l| rk_chara::game_voices::clip_bytes(&game, l).unwrap_or(0))
                        .sum();
                    let _ = send.send(total);
                });
                self.measure.incoming = spawned.is_ok().then_some(receive);
            } else {
                self.measure.bytes = Some(0);
            }
        }
        if let Some(incoming) = &self.measure.incoming {
            if let Ok(bytes) = incoming.try_recv() {
                self.measure.bytes = Some(bytes);
                self.measure.incoming = None;
            }
        }
    }

    /// A click on a line: it alone is chosen; with Ctrl it is added or
    /// taken away; with Shift the lines from the last one clicked.
    fn click(&mut self, pick: Pick, command: bool, shift: bool) {
        match (shift, self.anchor) {
            (true, Some(anchor)) => {
                let at = |p: Pick| self.shown.iter().position(|s| *s == p);
                if let (Some(a), Some(b)) = (at(anchor), at(pick)) {
                    if !command {
                        self.chosen.clear();
                    }
                    let (a, b) = (a.min(b), a.max(b));
                    self.chosen.extend(self.shown[a..=b].iter().copied());
                }
            }
            _ if command => {
                if !self.chosen.remove(&pick) {
                    self.chosen.insert(pick);
                }
                self.anchor = Some(pick);
            }
            _ => {
                self.chosen.clear();
                self.chosen.insert(pick);
                self.anchor = Some(pick);
            }
        }
    }

    fn set_view(&mut self, view: View) {
        if self.view != view {
            self.view = view;
            self.chosen.clear();
            self.anchor = None;
        }
    }
}

/// Tries a line: its clip plays on the voices' bus, through a pause; the
/// one tried before stops.
fn try_line(st: &mut State, shelf: &mut VoiceShelf, line: &Line) {
    if let Some(id) = shelf.trial.take() {
        st.audio.stop(id);
    }
    let Some(game) = shelf.game.clone() else { return };
    match st.cues.clips.get(&game, &line.clip_ref()) {
        Ok(Some(clip)) => {
            let params = rk_audio::PlayParams {
                through_pause: true,
                ..rk_audio::PlayParams::new(rk_audio::Bus::Voices)
            };
            shelf.trial = st.audio.play(clip, params);
        }
        Ok(None) => {}
        Err(e) => st.log.warn(e),
    }
}

pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    let Some(mut shelf) = st.game_voices.take() else {
        return;
    };
    let t = k.t;
    crate::translations::ensure(st);
    if shelf.advance(st) || st.translations.pending() {
        ctx.request_repaint();
    }
    let reading = shelf.incoming.is_some();
    shelf.refresh_shown(st.translations.get().as_deref());
    let picks = shelf.to_import();
    shelf.measure(&picks);
    if shelf.measure.incoming.is_some() {
        ctx.request_repaint();
    }
    let typing = ctx.egui_wants_keyboard_input();
    let mut close = ctx.input(|i| i.key_pressed(egui::Key::Escape)) && !typing;
    if !typing && ctx.input_mut(|i| i.consume_key(egui::Modifiers::COMMAND, egui::Key::A)) {
        shelf.chosen = shelf.shown.iter().copied().collect();
    }
    let mut import = false;
    let mut tried: Option<Line> = None;
    close |= crate::packages::veil(ctx, "voice lines");
    let window = crate::packages::placed(ctx, Vec2::new(1084.0, 640.0), Vec2::new(720.0, 420.0));
    egui::Area::new(egui::Id::new("voice lines"))
        .order(egui::Order::Foreground)
        .fixed_pos(window.min)
        .show(ctx, |ui| {
            ui.set_min_size(window.size());
            let (frame, closed) = crate::packages::frame(ui, k, window, "Import voice lines", "");
            close |= closed;
            let (head, body, foot) = (frame.head, frame.body, frame.foot);
            let search = Rect::from_min_size(
                Pos2::new(head.right() - 52.0 - 260.0, head.center().y - k.field() / 2.0),
                Vec2::new(260.0, k.field()),
            );
            let mut child = ui.new_child(egui::UiBuilder::new().max_rect(search));
            widgets::search(&mut child, k, &mut shelf.search, "Search", 260.0);
            let tree = Rect::from_min_max(body.min, Pos2::new(body.left() + crate::sources::COLUMN, body.bottom()));
            ui.painter().rect_filled(tree, 0.0, t.well);
            hair_v(ui.painter(), tree.right(), tree.top(), tree.bottom(), t.line);
            let list = Rect::from_min_max(Pos2::new(tree.right() + 1.0, body.top()), body.max);
            let empty = shelf.index.as_ref().is_none_or(|i| i.is_empty());
            if empty {
                if reading {
                    ui.painter().text(
                        Pos2::new(list.center().x, list.top() + 58.0),
                        Align2::CENTER_CENTER,
                        "Reading the voice lines",
                        k.font(),
                        t.text_dim,
                    );
                }
            } else {
                tree_pane(ui, k, &mut shelf, tree);
                tried = lines_pane(ui, k, st, &mut shelf, list);
            }

            // The foot: how many lines an import copies and their size,
            // and the buttons.
            let n = picks.len();
            let text = match n {
                0 => String::new(),
                1 => "1 line".to_owned(),
                n => format!("{n} lines"),
            };
            let size = shelf.measure.bytes.map_or_else(String::new, crate::mods::size_text);
            let p = ui.painter();
            let end = p
                .text(
                    Pos2::new(foot.left() + 20.0, foot.center().y),
                    Align2::LEFT_CENTER,
                    &text,
                    k.font(),
                    t.text,
                )
                .right();
            p.text(
                Pos2::new(end + 12.0, foot.center().y),
                Align2::LEFT_CENTER,
                if n > 0 { size.as_str() } else { "" },
                k.font(),
                t.text_dim,
            );
            let add_rect = Rect::from_min_size(
                Pos2::new(foot.right() - 20.0 - 104.0, foot.center().y - 15.0),
                Vec2::new(104.0, 30.0),
            );
            let cancel_rect = add_rect.translate(Vec2::new(-104.0 - 8.0, 0.0));
            if crate::selector::button(ui, k, cancel_rect, "Cancel", false, true) {
                close = true;
            }
            let caption = if shelf.chosen.is_empty() {
                "Import all"
            } else {
                "Import"
            };
            let ready = n > 0 && !st.project.is_none() && shelf.measure.bytes.is_some();
            if crate::selector::button(ui, k, add_rect, caption, true, ready) {
                import = true;
            }
        });
    if let Some(line) = tried {
        try_line(st, &mut shelf, &line);
    }
    if close || import {
        if let Some(id) = shelf.trial.take() {
            st.audio.stop(id);
        }
    }
    if import {
        if let Some(pending) = pending(&shelf, &picks) {
            if pending.bytes >= LARGE {
                st.modal = Some(crate::dialogs::Modal::VoiceImport(pending));
            } else {
                start_import(st, pending);
            }
        }
        return;
    }
    if !close {
        st.game_voices = Some(shelf);
    }
}

/// The left column: the personalities, each with its sources and their
/// situations.
fn tree_pane(ui: &mut Ui, k: &Look, shelf: &mut VoiceShelf, column: Rect) {
    let Some(index) = shelf.index.clone() else { return };
    let mut child = ui.new_child(egui::UiBuilder::new().max_rect(column));
    child.set_clip_rect(column);
    egui::ScrollArea::vertical()
        .id_salt("voice tree")
        .auto_shrink(false)
        .show(&mut child, |ui| {
            ui.spacing_mut().item_spacing.y = 0.0;
            ui.add_space(6.0);
            for (pi, p) in index.personalities.iter().enumerate() {
                let name = personality_name(p.number);
                let open = shelf.open.contains(&(pi, None));
                let row = crate::sources::Row {
                    label: &name,
                    depth: 0,
                    count: Some(p.count(Source::H) + p.count(Source::Everyday)),
                    on: shelf.view
                        == View {
                            personality: Some(pi),
                            source: None,
                            situation: None,
                        },
                    open: Some(open),
                };
                let clicked = crate::sources::row(ui, k, &p.folder, row);
                if clicked.fold || (clicked.row && open && shelf.view.personality == Some(pi)) {
                    toggle(&mut shelf.open, (pi, None));
                } else if clicked.row {
                    shelf.open.insert((pi, None));
                }
                if clicked.row {
                    shelf.set_view(View {
                        personality: Some(pi),
                        source: None,
                        situation: None,
                    });
                }
                if !shelf.open.contains(&(pi, None)) {
                    continue;
                }
                for source in Source::ALL {
                    let situations = p.situations(source);
                    if situations.is_empty() {
                        continue;
                    }
                    let open = shelf.open.contains(&(pi, Some(source)));
                    let view = View {
                        personality: Some(pi),
                        source: Some(source),
                        situation: None,
                    };
                    let row = crate::sources::Row {
                        label: source.label(),
                        depth: 1,
                        count: Some(p.count(source)),
                        on: shelf.view == view,
                        open: Some(open),
                    };
                    let clicked = crate::sources::row(ui, k, &format!("{} {}", p.folder, source.label()), row);
                    if clicked.fold || (clicked.row && open && shelf.view == view) {
                        toggle(&mut shelf.open, (pi, Some(source)));
                    } else if clicked.row {
                        shelf.open.insert((pi, Some(source)));
                    }
                    if clicked.row {
                        shelf.set_view(view);
                    }
                    if !shelf.open.contains(&(pi, Some(source))) {
                        continue;
                    }
                    for (si, s) in situations.iter().enumerate() {
                        let view = View {
                            personality: Some(pi),
                            source: Some(source),
                            situation: Some(si),
                        };
                        let row = crate::sources::Row {
                            label: &s.label,
                            depth: 2,
                            count: Some(s.lines.len()),
                            on: shelf.view == view,
                            open: None,
                        };
                        let key = format!("{} {} {}", p.folder, source.label(), s.key);
                        if crate::sources::row(ui, k, &key, row).row {
                            shelf.set_view(view);
                        }
                    }
                }
            }
            ui.add_space(6.0);
        });
}

fn toggle<T: Eq + std::hash::Hash>(set: &mut HashSet<T>, key: T) {
    if !set.remove(&key) {
        set.insert(key);
    }
}

/// The lines that show, with their words: the English where Renkatsu
/// has it, else the game's; the situation after them where the list
/// spans several. Gives the line to try.
fn lines_pane(ui: &mut Ui, k: &Look, st: &State, shelf: &mut VoiceShelf, area: Rect) -> Option<Line> {
    let index = shelf.index.clone()?;
    let translations = st.translations.get();
    let t = k.t;
    let rect = area.shrink(6.0);
    let mut child = ui.new_child(egui::UiBuilder::new().max_rect(rect));
    child.set_clip_rect(rect);
    if shelf.shown.is_empty() {
        child.add_space(6.0);
        child.label(egui::RichText::new("No lines").color(t.text_dim));
        return None;
    }
    let several = shelf.view.situation.is_none() || !shelf.search.trim().is_empty();
    let blocked = (!st.doc.scene().sound.play).then_some("Scene sounds are off");
    let (command, shift) = child.input(|i| (i.modifiers.command, i.modifiers.shift));
    let mut tried = None;
    let mut clicked: Option<Pick> = None;
    let id = egui::Id::new("voice lines list");
    // The rows touch, which the rows shown are worked out by.
    child.spacing_mut().item_spacing.y = 0.0;
    egui::ScrollArea::vertical()
        .id_salt(("voice lines", shelf.view))
        .auto_shrink(false)
        .show_rows(&mut child, k.d.row, shelf.shown.len(), |ui, range| {
            ui.spacing_mut().item_spacing.y = 0.0;
            for pick in &shelf.shown[range] {
                let Some(line) = pick.line(&index) else { continue };
                let words = line.english_with(translations.as_deref()).unwrap_or(&line.text);
                let after = if several {
                    let p = &index.personalities[pick.personality];
                    let s = &p.situations(pick.source)[pick.situation];
                    if shelf.view.personality.is_some() {
                        s.label.clone()
                    } else {
                        format!("{} {}", personality_name(p.number), s.label)
                    }
                } else {
                    String::new()
                };
                let on = shelf.chosen.contains(pick);
                let row_id = id.with(pick);
                let (row, resp) = crate::timeline::sound::list_row(ui, k, words, &after, "", on, row_id);
                let play = crate::timeline::sound::play_mark(ui, k, row, row_id, on || resp.hovered(), blocked);
                if !play.hovered() && words != line.text {
                    resp.clone().on_hover_text(&line.text);
                }
                if resp.clicked() {
                    clicked = Some(*pick);
                }
                if (play.clicked() || resp.double_clicked()) && blocked.is_none() {
                    tried = Some(line.clone());
                }
            }
        });
    if let Some(pick) = clicked {
        shelf.click(pick, command, shift);
    }
    tried
}

/// An import waiting for its go-ahead: the lines with what their files
/// keep, and how much they take.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PendingVoices {
    pub lines: Vec<(Line, VoiceTags)>,
    pub bytes: u64,
}

fn pending(shelf: &VoiceShelf, picks: &[Pick]) -> Option<PendingVoices> {
    let index = shelf.index.as_ref()?;
    let lines: Vec<(Line, VoiceTags)> = picks
        .iter()
        .filter_map(|p| Some((p.line(index)?.clone(), p.tags(index)?)))
        .collect();
    (!lines.is_empty()).then(|| PendingVoices {
        lines,
        bytes: shelf.measure.bytes.unwrap_or(0),
    })
}

/// A name that is safe as a folder's.
fn folder_name(name: &str) -> String {
    name.chars()
        .map(|c| {
            if c.is_alphanumeric() || " -_".contains(c) {
                c
            } else {
                '_'
            }
        })
        .collect::<String>()
        .trim()
        .to_owned()
}

/// Where a line goes in the project, without its extension.
pub fn target(tags: &VoiceTags) -> String {
    format!(
        "{}/{VOICES}/{}/{}/{}",
        crate::scene_sound::SOUNDS,
        folder_name(&tags.personality_name),
        folder_name(&tags.situation),
        folder_name(&tags.clip)
    )
}

/// Writes one line's file into the project at `root`, unless the line
/// is there already. Gives its path in the project, and whether it was
/// written.
pub fn write_line(root: &Path, rel_stem: &str, bytes: &[u8], extension: &str) -> anyhow::Result<(String, bool)> {
    for e in crate::scene_sound::EXTENSIONS {
        let rel = format!("{rel_stem}.{e}");
        if root.join(&rel).is_file() {
            return Ok((rel, false));
        }
    }
    let rel = format!("{rel_stem}.{extension}");
    let path = root.join(&rel);
    if let Some(dir) = path.parent() {
        std::fs::create_dir_all(dir)?;
    }
    std::fs::write(&path, bytes)?;
    Ok((rel, true))
}

/// Copies the lines into the project on a thread, the import showing as
/// a job.
pub fn start_import(st: &mut State, pending: PendingVoices) {
    let Some(game) = st.games.shared(&st.project.mods_dir()).ok() else {
        return;
    };
    let root = st.project.root.clone();
    let total = pending.lines.len();
    let name = if total == 1 {
        "Importing a voice line".to_owned()
    } else {
        format!("Importing {total} voice lines")
    };
    st.jobs.spawn(
        &name,
        crate::jobs::Show::Notice,
        move |progress| {
            let mut written = 0usize;
            let mut problems = Vec::new();
            for (n, (line, tags)) in pending.lines.iter().enumerate() {
                if progress.cancelled() {
                    break;
                }
                progress.set(n as u64, total as u64);
                let stem = target(tags);
                let exists = crate::scene_sound::EXTENSIONS
                    .iter()
                    .any(|e| root.join(format!("{stem}.{e}")).is_file());
                if exists {
                    continue;
                }
                match rk_chara::game_voices::clip_file(&game, line, tags)
                    .and_then(|(bytes, ext)| write_line(&root, &stem, &bytes, ext))
                {
                    Ok((_, true)) => written += 1,
                    Ok(_) => {}
                    Err(e) => problems.push(format!("{}: {e:#}", line.clip)),
                }
            }
            progress.set(total as u64, total as u64);
            Ok((written, problems))
        },
        |st: &mut State, result: anyhow::Result<(usize, Vec<String>)>| match result {
            Ok((written, problems)) => {
                for p in problems.iter().take(5) {
                    st.log.warn(p.clone());
                }
                st.log.info(match written {
                    1 => "Imported 1 voice line".to_owned(),
                    n => format!("Imported {n} voice lines"),
                });
                st.voices.forget_imported();
                st.refresh_content();
            }
            Err(e) => st.log.warn(format!("The voice lines could not be imported: {e:#}")),
        },
    );
}

/// The project's imported lines: its sound files whose tags say where
/// they came from, by their paths in the project.
pub fn imported(root: &Path) -> Vec<(String, VoiceTags)> {
    fn walk(root: &Path, dir: &Path, out: &mut Vec<(String, VoiceTags)>) {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(dir)
            .into_iter()
            .flatten()
            .flatten()
            .map(|e| e.path())
            .collect();
        entries.sort();
        for path in entries {
            if path.is_dir() {
                walk(root, &path, out);
                continue;
            }
            let rel = path
                .strip_prefix(root)
                .unwrap_or(&path)
                .to_string_lossy()
                .replace('\\', "/");
            if !crate::scene_sound::is_sound_file(&rel) {
                continue;
            }
            if let Some(tags) = std::fs::read(&path).ok().and_then(|b| VoiceTags::of_file(&b)) {
                out.push((rel, tags));
            }
        }
    }
    let mut out = Vec::new();
    walk(root, &root.join(crate::scene_sound::SOUNDS), &mut out);
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_chara::game_voices::{Kind, Personality, Situation};

    fn index() -> GameVoiceIndex {
        let line = |clip: &str, text: &str| Line {
            bundle: "sound/data/pcm/c00/h/00_00.unity3d".to_owned(),
            clip: clip.to_owned(),
            text: text.to_owned(),
            kind: Kind::Voice,
            mode: 0,
            levels: 1,
            scenario: String::new(),
        };
        GameVoiceIndex {
            personalities: vec![
                Personality {
                    number: 0,
                    folder: "c00".to_owned(),
                    h: vec![
                        Situation {
                            key: "voice_00".to_owned(),
                            label: "General".to_owned(),
                            lines: vec![line("a", "ねぇ"), line("b", "もう")],
                        },
                        Situation {
                            key: "voice_01".to_owned(),
                            label: "Caress".to_owned(),
                            lines: vec![line("c", "ねぇ、もっと")],
                        },
                    ],
                    everyday: Vec::new(),
                },
                Personality {
                    number: -1,
                    folder: "c-1".to_owned(),
                    h: Vec::new(),
                    everyday: vec![Situation {
                        key: "school".to_owned(),
                        label: "School".to_owned(),
                        lines: vec![line("d", "おはよう")],
                    }],
                },
            ],
        }
    }

    #[test]
    fn views_and_searches_narrow_the_lines() {
        let index = index();
        assert_eq!(shown(&index, View::default(), "", None).len(), 4);
        let c00 = View {
            personality: Some(0),
            source: None,
            situation: None,
        };
        assert_eq!(shown(&index, c00, "", None).len(), 3);
        let caress = View {
            source: Some(Source::H),
            situation: Some(1),
            ..c00
        };
        let got = shown(&index, caress, "", None);
        assert_eq!(got.len(), 1);
        assert_eq!(got[0].line(&index).unwrap().clip, "c");
        assert_eq!(shown(&index, View::default(), "ねぇ", None).len(), 2);
        assert_eq!(shown(&index, c00, "おはよう", None).len(), 0);
    }

    #[test]
    fn clicks_choose_one_more_or_a_range() {
        let index = index();
        let mut shelf = VoiceShelf {
            index: Some(Arc::new(index.clone())),
            incoming: None,
            game: None,
            open: HashSet::new(),
            view: View::default(),
            search: String::new(),
            shown: Vec::new(),
            shown_for: None,
            chosen: HashSet::new(),
            anchor: None,
            trial: None,
            measure: Measure::default(),
        };
        shelf.refresh_shown(None);
        let all = shelf.shown.clone();
        // Nothing chosen: every line that shows goes.
        assert_eq!(shelf.to_import(), all);
        shelf.click(all[0], false, false);
        shelf.click(all[2], false, true);
        assert_eq!(shelf.to_import(), all[..3]);
        shelf.click(all[1], true, false);
        assert_eq!(shelf.to_import(), [all[0], all[2]]);
        shelf.click(all[3], false, false);
        assert_eq!(shelf.to_import(), [all[3]]);
        assert_eq!(personality_name(0), "Sexy");
        assert_eq!(personality_name(-1), "School nurse");
        assert_eq!(personality_name(-8), "Character 8");
    }

    #[test]
    fn an_imported_line_is_written_once_and_says_what_it_is() {
        let home = std::env::temp_dir().join(format!("renkatsu-voice-import-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        let project = crate::project::Project::create(&home.join("P"), "P").unwrap();
        let index = index();
        let pick = shown(&index, View::default(), "おはよう", None)[0];
        let tags = pick.tags(&index).unwrap();
        assert_eq!(tags.personality_name, "School nurse");
        let stem = target(&tags);
        assert_eq!(stem, "Sounds/Voices/School nurse/School/d");
        // A small Ogg file with the line's tags, as an import writes it.
        let clip = rk_audio::Decoded {
            rate: 8000,
            channels: 1,
            samples: vec![0.0; 800].into(),
        };
        let owned = tags.to_tags();
        let tag_refs: Vec<(&str, &str)> = owned.iter().map(|(k, v)| (*k, v.as_str())).collect();
        let bytes = rk_audio::wav::encode_tagged(&clip, &tag_refs);
        let (rel, wrote) = write_line(&project.root, &stem, &bytes, "wav").unwrap();
        assert!(wrote);
        assert_eq!(rel, "Sounds/Voices/School nurse/School/d.wav");
        // The second time it is there already.
        assert!(!write_line(&project.root, &stem, &bytes, "ogg").unwrap().1);
        let found = imported(&project.root);
        assert_eq!(found, [(rel.clone(), tags.clone())]);
        assert_eq!(
            crate::scene_sound::file_seconds(&std::fs::read(project.root.join(&rel)).unwrap()),
            Some(0.1)
        );
        let _ = std::fs::remove_dir_all(&home);
    }
}
