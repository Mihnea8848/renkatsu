// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Packages in the studio: the list that downloads, installs, checks and
//! removes them, in the Packages window and on the launcher's Content page.
//!
//! Packages belong to the user, not to a project: they are installed
//! once, in Renkatsu's data folder, and every project builds its
//! characters from them. The work on them runs on a thread of its own,
//! so the window keeps drawing and can stop it.

use crate::dialogs::Pick;
use crate::state::{Look, State};
use crate::widgets::hair_h;
use egui::{Color32, Pos2, Rect, Sense, Stroke, StrokeKind, Ui, Vec2};
use rk_packages::{size_text, Installed, Known, Stage, Store, Task};
use std::path::{Path, PathBuf};
use std::sync::mpsc::{channel, Receiver, TryRecvError};
use std::sync::Arc;

/// A package that is installed, with what the list shows of it.
#[derive(Debug, Clone)]
pub struct Row {
    pub package: Installed,
    /// Bytes on disk, counted once when the list is read.
    pub size: u64,
}

/// Work on a package that is under way.
struct Job {
    /// The package's name, for the progress line.
    name: String,
    task: Arc<Task>,
    /// What to say when it is done, or what went wrong.
    result: Receiver<Result<String, String>>,
}

#[derive(Default)]
pub struct Packages {
    /// The Packages window shows.
    pub open: bool,
    /// The import window, while it shows.
    pub browser: Option<crate::card_import::Browser>,
    store: Option<Store>,
    pub installed: Vec<Row>,
    known: Vec<Known>,
    job: Option<Job>,
    /// The built-in content waiting packed was looked for.
    builtin_checked: bool,
    /// What the last piece of work said, and whether it failed.
    pub note: Option<(String, bool)>,
    /// What a check found wrong, one line per file.
    problems: Vec<String>,
    /// The packages changed since the editor last looked.
    changed: bool,
    /// A package file the user picked, to install at the next frame.
    pub picked: Option<PathBuf>,
}

/// What the project selector shows of the packages.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Offer {
    /// Starter Content: Characters & Clothing is installed.
    pub starter: bool,
    /// Bytes its download takes, when Renkatsu knows where to get it.
    pub download: Option<u64>,
    /// The work under way, as a line of text.
    pub busy: Option<String>,
}

/// The names cards show under: each card's character name, or its file
/// name where the card has none or shares its name with another card,
/// as the game's extras all carry the default character's name.
pub fn card_names(cards: &[(String, Option<String>)]) -> Vec<String> {
    let named = |name: &Option<String>| name.clone().filter(|n| !n.trim().is_empty());
    cards
        .iter()
        .map(|(stem, name)| match named(name) {
            Some(name)
                if cards
                    .iter()
                    .filter(|(_, other)| named(other).as_ref() == Some(&name))
                    .count()
                    == 1 =>
            {
                name
            }
            _ => stem.clone(),
        })
        .collect()
}

impl Packages {
    /// The user's packages, read from disk.
    pub fn new() -> Packages {
        let mut packages = Packages {
            store: Store::user().ok(),
            known: rk_packages::known(),
            ..Default::default()
        };
        packages.refresh();
        packages.changed = false;
        packages
    }

    /// Reads the installed packages again.
    pub fn refresh(&mut self) {
        self.installed = self
            .store
            .as_ref()
            .map(Store::installed)
            .unwrap_or_default()
            .into_iter()
            .map(|package| Row {
                size: package.size(),
                package,
            })
            .collect();
        self.changed = true;
        crate::templates::refresh();
    }

    /// Whether the packages changed since this was last asked.
    pub fn take_changed(&mut self) -> bool {
        std::mem::take(&mut self.changed)
    }

    pub fn find(&self, id: &str) -> Option<&Row> {
        self.installed.iter().find(|r| r.package.manifest.id == id)
    }

    /// The card new projects start with, from the first package that
    /// names one.
    pub fn default_card(&self) -> Option<PathBuf> {
        self.installed.iter().find_map(|r| r.package.default_card())
    }

    pub fn busy(&self) -> bool {
        self.job.is_some()
    }

    /// The work that is under way: the package's name and its task.
    pub fn task(&self) -> Option<(&str, &Arc<Task>)> {
        self.job.as_ref().map(|job| (job.name.as_str(), &job.task))
    }

    /// What the project selector shows.
    pub fn offer(&self) -> Offer {
        let id = rk_packages::STARTER_CHARACTERS;
        Offer {
            starter: self.find(id).is_some(),
            download: self.known.iter().find(|k| k.id == id).map(Known::size),
            busy: self.job.as_ref().map(|job| progress_text(&job.task)),
        }
    }

    fn run(
        &mut self,
        name: &str,
        ctx: &egui::Context,
        work: impl FnOnce(&Store, &Task) -> anyhow::Result<String> + Send + 'static,
    ) {
        if self.job.is_some() {
            return;
        }
        let Some(store) = self.store.clone() else {
            self.note = Some(("No data folder is known to keep packages in".to_owned(), true));
            return;
        };
        let task = Arc::new(Task::new());
        let (send, result) = channel();
        let (theirs, ctx) = (task.clone(), ctx.clone());
        std::thread::spawn(move || {
            let done = work(&store, &theirs).map_err(|e| format!("{e:#}"));
            let _ = send.send(done);
            ctx.request_repaint();
        });
        self.note = None;
        self.problems.clear();
        self.job = Some(Job {
            name: name.to_owned(),
            task,
            result,
        });
    }

    /// Downloads a known package and installs it.
    pub fn download(&mut self, id: &str, ctx: &egui::Context) {
        let Some(known) = self.known.iter().find(|k| k.id == id).cloned() else {
            self.note = Some((format!("Renkatsu does not know where to download {id}"), true));
            return;
        };
        let name = known.name.clone();
        self.run(&name, ctx, move |store, task| {
            let installed = rk_packages::download::fetch(&known, store, task)?;
            Ok(format!(
                "{} {} is installed",
                installed.manifest.name, installed.manifest.version
            ))
        });
    }

    /// Unpacks the built-in content a download carries packed beside the
    /// programs, as a portable copy has it at its first start; the
    /// installers unpack it themselves.
    pub fn unpack_builtin(&mut self, ctx: &egui::Context) {
        let Some(dir) = rk_core::content_dir() else { return };
        if rk_packages::update::pending(&dir).is_empty() {
            return;
        }
        self.run("Built-in content", ctx, move |_, task| {
            let done = rk_packages::update::install_pending(&dir, task)?;
            let names: Vec<String> = done.iter().map(|i| i.manifest.name.clone()).collect();
            Ok(format!("The built-in content of {} is unpacked", names.join(" and ")))
        });
    }

    /// Installs a package from a file the user picked.
    pub fn install(&mut self, file: &Path, ctx: &egui::Context) {
        let file = file.to_owned();
        let name = file.file_name().unwrap_or_default().to_string_lossy().into_owned();
        self.run(&name, ctx, move |store, task| {
            let installed = store.install(&file, task)?;
            Ok(format!(
                "{} {} is installed",
                installed.manifest.name, installed.manifest.version
            ))
        });
    }

    fn verify(&mut self, id: &str, ctx: &egui::Context) {
        let Some(name) = self.find(id).map(|r| r.package.manifest.name.clone()) else {
            return;
        };
        let id = id.to_owned();
        self.run(&name.clone(), ctx, move |store, task| {
            let problems = store.verify(&id, task)?;
            if problems.is_empty() {
                Ok(format!("{name} is sound"))
            } else {
                anyhow::bail!("{name} is damaged; install it again\n{}", problems.join("\n"))
            }
        });
    }

    fn remove(&mut self, id: &str, ctx: &egui::Context) {
        let Some(name) = self.find(id).map(|r| r.package.manifest.name.clone()) else {
            return;
        };
        let id = id.to_owned();
        self.run(&name.clone(), ctx, move |store, task| {
            // One step: a removal is not stopped halfway.
            task.begin(Stage::Removing, 0);
            store.remove(&id)?;
            Ok(format!("{name} is removed"))
        });
    }

    /// Takes the result of the work under way, once it is done.
    pub fn poll(&mut self) {
        let Some(job) = &self.job else { return };
        let result = match job.result.try_recv() {
            Ok(result) => result,
            Err(TryRecvError::Empty) => return,
            Err(TryRecvError::Disconnected) => Err("the work stopped without a word".to_owned()),
        };
        let cancelled = job.task.cancelled();
        self.job = None;
        match result {
            Ok(text) => self.note = Some((text, false)),
            Err(_) if cancelled => self.note = Some(("Stopped".to_owned(), false)),
            Err(text) => {
                let mut lines = text.lines();
                self.note = Some((lines.next().unwrap_or_default().to_owned(), true));
                self.problems = lines.map(str::to_owned).collect();
            }
        }
        self.refresh();
    }

    /// Opens the window that imports characters, on the installed
    /// packages and on Koikatsu when its folder is set.
    pub fn browse(&mut self, game: Option<&rk_core::Config>) {
        let packages: Vec<Installed> = self.installed.iter().map(|r| r.package.clone()).collect();
        self.browser = Some(crate::card_import::Browser::new(&packages, game));
    }
}

/// The stage of some work and how far it is: "Downloading 120 MB of 850 MB".
fn progress_text(task: &Task) -> String {
    let (stage, done, total) = task.progress();
    match stage {
        Stage::Waiting | Stage::Removing => stage.label().to_owned(),
        _ if total == 0 => stage.label().to_owned(),
        _ => format!(
            "{} {} of {}",
            stage.label(),
            size_text(done.min(total)),
            size_text(total)
        ),
    }
}

/// What the user asked of the packages.
pub(crate) enum Ask {
    Download(String),
    Verify(String),
    Remove(String),
    /// Pick a package's file to install.
    File,
    /// Stop the work under way.
    Stop,
}

/// The editor dims behind a window drawn like the project selector, and
/// takes no clicks. Returns whether the dimmed part was clicked.
pub(crate) fn veil(ctx: &egui::Context, id: &str) -> bool {
    let screen = ctx.content_rect();
    // The veil is a layer below the windows (Middle; they and their popups
    // are Foreground), so a click on it, which brings it to the front of
    // its own order, can never lift it over the window it belongs to.
    let layer = egui::LayerId::new(egui::Order::Middle, egui::Id::new((id, "veil")));
    let opening = !ctx.memory(|m| m.areas().visible_last_frame(&layer));
    let clicked = egui::Area::new(layer.id)
        .order(egui::Order::Middle)
        .fixed_pos(screen.min)
        .show(ctx, |ui| {
            let (rect, resp) = ui.allocate_exact_size(screen.size(), Sense::click());
            ui.painter().rect_filled(rect, 0.0, Color32::from_black_alpha(120));
            resp.clicked()
        })
        .inner;
    // Above whatever else sits in the middle order when it opens.
    if opening {
        ctx.move_to_top(layer);
    }
    clicked
}

/// The parts of such a window: its header, body and foot.
pub(crate) struct Frame {
    pub head: Rect,
    pub body: Rect,
    pub foot: Rect,
}

const HEAD: f32 = 52.0;
const FOOT: f32 = 56.0;

/// Paints the window's panels and its header, and says whether its close
/// cell was clicked.
pub(crate) fn frame(ui: &mut Ui, k: &Look, window: Rect, title: &str, under: &str) -> (Frame, bool) {
    let t = &k.t;
    let head = Rect::from_min_size(window.min, Vec2::new(window.width(), HEAD));
    let foot = Rect::from_min_max(Pos2::new(window.left(), window.bottom() - FOOT), window.max);
    let body = Rect::from_min_max(head.left_bottom(), foot.right_top());
    let p = ui.painter();
    p.rect_filled(window, 0.0, t.panel);
    p.rect_filled(foot, 0.0, t.header);
    hair_h(p, head.left(), head.right(), head.bottom() - 1.0, t.line);
    hair_h(p, foot.left(), foot.right(), foot.top(), t.divider);
    p.rect_stroke(window, 0.0, Stroke::new(1.0, t.border), StrokeKind::Outside);
    // Without a line under it, the title stands in the middle.
    let lift = if under.is_empty() { 0.0 } else { 8.0 };
    p.text(
        Pos2::new(head.left() + 20.0, head.center().y - lift),
        egui::Align2::LEFT_CENTER,
        title,
        k.bold(15.0),
        t.text_bright,
    );
    p.text(
        Pos2::new(head.left() + 20.0, head.center().y + 10.0),
        egui::Align2::LEFT_CENTER,
        under,
        k.small(),
        t.text_dim,
    );
    let cell = Rect::from_center_size(Pos2::new(head.right() - 26.0, head.center().y), Vec2::splat(28.0));
    let x = ui.interact(cell, ui.id().with((title, "close")), Sense::click());
    if x.hovered() {
        ui.painter().rect_filled(cell, k.radius(), t.control);
    }
    crate::widgets::glyph(
        ui.painter(),
        k,
        cell.center(),
        egui_phosphor::regular::X,
        14.0,
        if x.hovered() { t.text_bright } else { t.text_dim },
    );
    (Frame { head, body, foot }, x.clicked())
}

/// The window's place: centred, as large as `want` where the screen allows.
pub(crate) fn placed(ctx: &egui::Context, want: Vec2, least: Vec2) -> Rect {
    let screen = ctx.content_rect();
    let size = Vec2::new(
        (screen.width() - 80.0).clamp(least.x, want.x),
        (screen.height() - 80.0).clamp(least.y, want.y),
    );
    Rect::from_center_size(screen.center(), size)
}

/// Where the columns of the list start, from its left.
const NAME: f32 = 12.0;
const VERSION: f32 = 300.0;
const SIZE: f32 = 400.0;
/// The heights of the list's header and of a row.
pub(crate) const COLUMNS: f32 = 28.0;
pub(crate) const ROW: f32 = 44.0;

/// One package in the list: its name, version and size, and the buttons
/// that act on it.
fn package_row(ui: &mut Ui, k: &Look, rect: Rect, known: Option<&Known>, row: Option<&Row>, free: bool) -> Option<Ask> {
    let t = &k.t;
    let manifest = row.map(|r| &r.package.manifest);
    // What the list Renkatsu ships says comes first, so that a package
    // reads the same installed or not.
    let (id, name, about) = match (known, manifest) {
        (Some(n), _) => (&n.id, &n.name, &n.description),
        (None, Some(m)) => (&m.id, &m.name, &m.description),
        (None, None) => return None,
    };
    let newer = known.zip(manifest).filter(|(n, m)| {
        rk_packages::manifest::version_key(&n.version) > rk_packages::manifest::version_key(&m.version)
    });
    let version = match (newer, manifest, known) {
        (Some((n, m)), ..) => format!("{} → {}", m.version, n.version),
        (None, Some(m), _) => m.version.clone(),
        (None, None, n) => n.map(|n| n.version.clone()).unwrap_or_default(),
    };
    let size = row.map_or_else(|| known.map_or(0, Known::size), |r| r.size);

    let y = rect.center().y;
    let at = |x: f32| Pos2::new(rect.left() + x, y);
    hair_h(ui.painter(), rect.left(), rect.right(), rect.bottom() - 1.0, t.line);
    let color = if row.is_some() { t.text_bright } else { t.text };
    crate::selector::line(ui, at(NAME), VERSION - NAME - 12.0, name, k.font(), color);
    let color = if newer.is_some() { t.accent } else { t.text };
    crate::selector::line(ui, at(VERSION), SIZE - VERSION - 8.0, &version, k.font(), color);
    crate::selector::line(ui, at(SIZE), 80.0, &size_text(size), k.font(), t.text);
    if !about.is_empty() {
        let named = rect.with_max_x(rect.left() + VERSION);
        ui.interact(named, ui.id().with(("package", id)), Sense::hover())
            .on_hover_text(about);
    }

    let mut right = rect.right() - 8.0;
    let mut place = |text: &str, primary: bool| {
        let place = Rect::from_min_size(Pos2::new(right - 78.0, y - 14.0), Vec2::new(78.0, 28.0));
        right -= 84.0;
        crate::selector::button(ui, k, place, text, primary, free)
    };
    let mut ask = None;
    if row.is_none() {
        if place("Download", true) {
            ask = Some(Ask::Download(id.clone()));
        }
        return ask;
    }
    if place("Remove", false) {
        ask = Some(Ask::Remove(id.clone()));
    }
    if place("Verify", false) {
        ask = Some(Ask::Verify(id.clone()));
    }
    if newer.is_some() && place("Update", true) {
        ask = Some(Ask::Download(id.clone()));
    }
    ask
}

/// The packages Renkatsu knows, then the others that are installed, and
/// what a check found wrong. Returns where the list ends.
pub(crate) fn list(ui: &mut Ui, k: &Look, packages: &Packages, area: Rect, free: bool) -> (f32, Option<Ask>) {
    let t = &k.t;
    let head = Rect::from_min_size(area.min, Vec2::new(area.width(), COLUMNS));
    ui.painter().rect_filled(head, 0.0, t.header);
    for (x, text) in [(NAME, "Name"), (VERSION, "Version"), (SIZE, "Size")] {
        let at = Pos2::new(head.left() + x, head.center().y);
        ui.painter()
            .text(at, egui::Align2::LEFT_CENTER, text, k.small(), t.text);
    }
    let known = |id: &str| packages.known.iter().any(|n| n.id == id);
    let others = packages.installed.iter().filter(|r| !known(&r.package.manifest.id));
    let rows = packages
        .known
        .iter()
        .map(|n| (Some(n), packages.find(&n.id)))
        .chain(others.map(|r| (None, Some(r))));
    let mut ask = None;
    let mut y = head.bottom();
    for (known, row) in rows {
        let rect = Rect::from_min_size(Pos2::new(area.left(), y), Vec2::new(area.width(), ROW));
        ask = package_row(ui, k, rect, known, row, free).or(ask);
        y += ROW;
    }
    if packages.job.is_none() && !packages.problems.is_empty() {
        const SHOWN: usize = 6;
        let mut lines: Vec<String> = packages.problems.iter().take(SHOWN).cloned().collect();
        if packages.problems.len() > SHOWN {
            lines.push(format!("and {} more", packages.problems.len() - SHOWN));
        }
        y += 14.0;
        for text in lines {
            let at = Pos2::new(area.left() + NAME, y);
            crate::selector::line(ui, at, area.width() - 2.0 * NAME, &text, k.small(), t.text_dim);
            y += 16.0;
        }
    }
    (y, ask)
}

/// The foot under the list: the work under way with its bar, or the last
/// result, or where packages are kept; and Install from a file.
pub(crate) fn foot(ui: &mut Ui, k: &Look, packages: &Packages, foot: Rect, free: bool) -> Option<Ask> {
    let t = &k.t;
    let y = foot.center().y;
    let button = Rect::from_min_size(Pos2::new(foot.right() - 170.0, y - 15.0), Vec2::new(150.0, 30.0));
    let left = foot.left() + 20.0;
    let room = button.left() - 20.0 - left;
    let Some(job) = &packages.job else {
        let (text, color) = match (&packages.note, &packages.store) {
            (Some((text, failed)), _) => (text.clone(), if *failed { t.accent } else { t.text }),
            (None, Some(store)) => (format!("Packages are kept in {}", store.dir.display()), t.text_dim),
            (None, None) => (String::new(), t.text_dim),
        };
        crate::selector::line(ui, Pos2::new(left, y), room, &text, k.font(), color);
        let clicked = crate::selector::button(ui, k, button, "Install from a file", false, free);
        return clicked.then_some(Ask::File);
    };
    let (_, done, total) = job.task.progress();
    let fraction = done as f32 / total.max(1) as f32;
    let text = format!("{}: {}", job.name, progress_text(&job.task));
    crate::selector::line(ui, Pos2::new(left, y - 7.0), room, &text, k.font(), t.text);
    let bar = Rect::from_min_size(Pos2::new(left, y + 9.0), Vec2::new(room, 4.0));
    ui.painter().rect_filled(bar, 0.0, t.input);
    let done = bar.with_max_x(bar.left() + bar.width() * fraction.clamp(0.0, 1.0));
    ui.painter().rect_filled(done, 0.0, t.select);
    // The numbers move while the work goes on.
    ui.ctx().request_repaint_after(std::time::Duration::from_millis(100));
    let clicked = crate::selector::button(ui, k, button, "Stop", false, !job.task.cancelled());
    clicked.then_some(Ask::Stop)
}

pub(crate) fn act(st: &mut State, ask: Ask, ctx: &egui::Context) {
    match ask {
        Ask::Download(id) => st.packages.download(&id, ctx),
        Ask::Verify(id) => st.packages.verify(&id, ctx),
        Ask::Remove(id) => st.packages.remove(&id, ctx),
        Ask::File => st.pick(Pick::Package, None, ctx),
        Ask::Stop => {
            if let Some(job) = &st.packages.job {
                job.task.cancel();
            }
        }
    }
}

/// The Packages window of the editor. The launcher shows its Content page
/// instead.
pub fn show(ctx: &egui::Context, k: &Look, st: &mut State) {
    if !std::mem::replace(&mut st.packages.builtin_checked, true) {
        st.packages.unpack_builtin(ctx);
    }
    st.packages.poll();
    if let Some(file) = st.packages.picked.take() {
        st.packages.open = true;
        st.packages.install(&file, ctx);
    }
    if st.packages.take_changed() {
        st.packages_changed();
    }
    if !st.packages.open {
        return;
    }
    if let Some(selector) = &mut st.selector {
        selector.show_tab(crate::selector::Tab::Content);
        st.packages.open = false;
        return;
    }
    let mut close = ctx.input(|i| i.key_pressed(egui::Key::Escape)) | veil(ctx, "packages");
    let packages = &st.packages;
    let free = !packages.busy() && st.picker.is_none();
    let window = placed(ctx, Vec2::new(760.0, 520.0), Vec2::new(560.0, 380.0));
    let mut ask = None;
    egui::Area::new(egui::Id::new("packages"))
        .order(egui::Order::Foreground)
        .fixed_pos(window.min)
        .show(ctx, |ui| {
            ui.set_min_size(window.size());
            let (f, x) = frame(ui, k, window, "Packages", "");
            close |= x;
            let listed = list(ui, k, packages, f.body.shrink2(Vec2::new(20.0, 16.0)), free).1;
            ask = foot(ui, k, packages, f.foot, free).or(listed);
        });
    if let Some(ask) = ask {
        act(st, ask, ctx);
    }
    if close {
        st.packages.open = false;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A package with two cards, installed in a folder of its own.
    fn installed_in(home: &Path) -> Packages {
        let manifest = rk_packages::Manifest {
            format: rk_packages::FORMAT,
            id: rk_packages::STARTER_CHARACTERS.to_owned(),
            name: "Starter Content: Characters & Clothing".to_owned(),
            version: "1.0.0".to_owned(),
            kind: "starter-content".to_owned(),
            description: String::new(),
            requires_renkatsu: "0.1.0".to_owned(),
            source: String::new(),
            default_card: Some("cards/female/Default female.png".to_owned()),
            contents: Default::default(),
        };
        let mut pack = rk_packages::pack::Pack::new(manifest);
        // Not cards that read: they show under their file names.
        pack.add_bytes("cards/female/Default female.png", b"her card".to_vec())
            .unwrap();
        pack.add_bytes("cards/male/Story player.png", b"his card".to_vec())
            .unwrap();
        let archive = home.join("starter.rkpkg");
        pack.write(&archive, &mut |_| {}).unwrap();
        let store = Store::at(&home.join("packages"));
        store.install(&archive, &Task::new()).unwrap();
        let mut packages = Packages {
            store: Some(store),
            ..Default::default()
        };
        packages.refresh();
        packages
    }

    #[test]
    fn a_packages_cards_are_listed_and_imported_into_a_project() {
        let home = std::env::temp_dir().join(format!("renkatsu-studio-packages-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        std::fs::create_dir_all(&home).unwrap();
        let mut packages = installed_in(&home);
        assert!(packages.take_changed());
        assert!(packages.offer().starter);
        let root = home.join("packages").join(rk_packages::STARTER_CHARACTERS);
        let default = root.join("cards/female/Default female.png");
        assert_eq!(packages.default_card(), Some(default.clone()));

        packages.browse(None);
        let browser = packages.browser.as_mut().unwrap();
        assert_eq!(browser.sources.len(), 1);
        assert_eq!(browser.sources[0].name, "Starter Content: Characters & Clothing");
        browser.sources[0].advance(true);
        let cards = browser.sources[0].listing.cards.clone();
        let listed: Vec<&str> = cards.iter().map(|c| c.name.as_str()).collect();
        assert_eq!(listed, ["Default female", "Story player"]);

        // The card is copied into the project as one from disk is, and
        // the package keeps its own.
        let mut project = crate::project::Project::create(&home.join("P"), "P").unwrap();
        let file = project.import_card(&cards[0].path, "Renkatsu-Chan").unwrap();
        assert_eq!(file, "Characters/Default female.png");
        assert_eq!(std::fs::read(home.join("P").join(&file)).unwrap(), b"her card");
        assert!(default.is_file());
        assert_eq!(project.characters()[0].name, "Renkatsu-Chan");
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn new_projects_start_with_the_games_default_card_else_the_packages() {
        let home = std::env::temp_dir().join(format!("renkatsu-studio-default-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&home);
        let package = Some(home.join("packages/starter/cards/female/Default female.png"));
        // No game at all, or a game without its default card.
        assert_eq!(crate::state::default_card(None, package.clone()), package);
        assert_eq!(crate::state::default_card(None, None), None);
        let game = rk_core::Config {
            game_dir: home.join("Koikatsu"),
        };
        assert_eq!(crate::state::default_card(Some(&game), package.clone()), package);
        let cards = game.userdata().join("chara").join("female");
        std::fs::create_dir_all(&cards).unwrap();
        std::fs::write(cards.join("Simple.png"), b"card").unwrap();
        assert_eq!(
            crate::state::default_card(Some(&game), package),
            Some(cards.join("Simple.png"))
        );
        let _ = std::fs::remove_dir_all(&home);
    }

    #[test]
    fn namesakes_and_nameless_cards_show_under_their_file_names() {
        let card = |stem: &str, name: Option<&str>| (stem.to_owned(), name.map(str::to_owned));
        let names = card_names(&[
            card("Default female", Some("Haruno Chika")),
            card("Extra tia a", Some("Haruno Chika")),
            card("Story c-1", Some("Rina Robert")),
            card("Story c-2", Some("  ")),
            card("Not a card", None),
        ]);
        assert_eq!(
            names,
            [
                "Default female",
                "Extra tia a",
                "Rina Robert",
                "Story c-2",
                "Not a card"
            ]
        );
    }

    #[test]
    fn work_under_way_reads_as_a_stage_and_sizes() {
        let task = Task::new();
        assert_eq!(progress_text(&task), "Waiting");
        let offer = Packages::default().offer();
        assert_eq!(
            offer,
            Offer {
                starter: false,
                download: None,
                busy: None
            }
        );
    }
}
