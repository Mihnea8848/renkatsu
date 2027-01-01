// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the setup knows, and the way from page to page.

use crate::art::Art;
use crate::choices::{Choices, Offered, OFFERED};
use crate::look::*;
use crate::motion::Age;
use crate::news::News;
use crate::system::{self, Shortcuts, System};
use crate::work::{Carried, Job, Outcome, Plan};
use crate::{install, REPOSITORY};
use egui::{pos2, vec2, Align2, Id, Pos2, Rect, Sense, Ui, Vec2, ViewportCommand};
use egui_phosphor::regular as icon;
use rk_packages::{Known, Store};
use std::path::PathBuf;

pub const SIZE: Vec2 = vec2(900.0, 680.0);

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Page {
    Start,
    License,
    Options,
    Appearance,
    Adult,
    Installing,
    Finished,
}

impl Page {
    /// Whether the page fills the window, without a header and a footer.
    pub fn whole(self) -> bool {
        matches!(self, Page::Start | Page::Installing | Page::Finished)
    }
}

/// A piece of Starter Content on the options page.
pub struct Starter {
    pub known: Known,
    pub wanted: bool,
    /// Whether this version of it is installed already.
    pub have: bool,
}

/// What happens when the setup is finished.
#[derive(Default)]
pub struct After {
    pub start: bool,
    pub guide: bool,
    pub notes: bool,
}

pub struct Setup {
    /// This program, which carries the files.
    program: PathBuf,
    pub art: Art,
    pub news: News,
    pub offered: Offered,
    pub calm: bool,
    pub page: Page,
    /// When the page came, in egui's time.
    came: Option<f64>,
    leaving: Option<(Page, f64)>,
    pub forward: bool,
    pub express: bool,
    pub agreed: bool,
    pub terms: bool,
    pub read: bool,
    pub accepted: bool,
    pub folder: String,
    pub existing: Option<PathBuf>,
    pub carried: Carried,
    pub starter: Vec<Starter>,
    pub shortcuts: Shortcuts,
    pub choices: Choices,
    pub of_age: bool,
    pub adult_agreed: bool,
    space: Option<(String, Option<u64>)>,
    pub job: Option<Job>,
    pub outcome: Option<Outcome>,
    pub after: After,
    closing: bool,
}

impl Setup {
    pub fn new(ctx: &egui::Context) -> Setup {
        let system = System::user();
        let existing = system.as_ref().and_then(System::existing);
        let folder = existing
            .clone()
            .or_else(|| Some(system.as_ref()?.default_folder()))
            .unwrap_or_default();
        let shortcuts = match (&system, &existing) {
            (Some(system), Some(_)) => system.shortcuts(),
            _ => Shortcuts {
                menu: true,
                desktop: true,
            },
        };
        let store = Store::user().ok();
        let starter = rk_packages::index::known()
            .into_iter()
            .map(|known| {
                let found = store.as_ref().and_then(|s| s.find(&known.id));
                let have = found.as_ref().is_some_and(|i| i.manifest.version == known.version);
                let outdated = found.is_some() && !have;
                Starter {
                    wanted: outdated || (existing.is_none() && !have && known.id == "starter-characters"),
                    have,
                    known,
                }
            })
            .collect();
        let mut setup = Setup::with(ctx, OFFERED, system::calm());
        setup.folder = folder.display().to_string();
        setup.choices = Choices::load(existing.as_deref());
        setup.existing = existing;
        setup.shortcuts = shortcuts;
        setup.starter = starter;
        setup.carried = Carried::of(&setup.program).unwrap_or_default();
        setup
    }

    /// A setup that knows nothing of the system.
    pub fn with(ctx: &egui::Context, offered: Offered, calm: bool) -> Setup {
        style(ctx);
        let now = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map_or(0, |d| d.as_secs());
        Setup {
            program: std::env::current_exe().unwrap_or_default(),
            art: Art::load(ctx),
            news: News::load(ctx, now),
            offered,
            calm,
            page: Page::Start,
            came: None,
            leaving: None,
            forward: true,
            express: false,
            agreed: false,
            terms: false,
            read: false,
            accepted: false,
            folder: String::new(),
            existing: None,
            carried: Carried::default(),
            starter: Vec::new(),
            shortcuts: Shortcuts {
                menu: true,
                desktop: true,
            },
            choices: Choices::default(),
            of_age: false,
            adult_agreed: false,
            space: None,
            job: None,
            outcome: None,
            after: After {
                start: true,
                ..After::default()
            },
            closing: false,
        }
    }

    fn path(&self) -> Vec<Page> {
        use Page::*;
        let mut path = vec![Start, License];
        if !self.express {
            path.extend([Options, Appearance]);
        }
        if self.offered.adult {
            path.push(Adult);
        }
        path.extend([Installing, Finished]);
        path
    }

    /// The page before (-1) or after (1) this one.
    fn neighbour(&self, by: isize) -> Page {
        let path = self.path();
        let at = path.iter().position(|p| *p == self.page).unwrap_or(0);
        path[at.saturating_add_signed(by).min(path.len() - 1)]
    }

    pub fn next(&mut self, now: f64) {
        let next = self.neighbour(1);
        self.go(next, true, now);
    }

    pub fn back(&mut self, now: f64) {
        let back = self.neighbour(-1);
        self.go(back, false, now);
    }

    pub fn go(&mut self, page: Page, forward: bool, now: f64) {
        if self.leaving.is_none() && page != self.page {
            self.forward = forward;
            self.leaving = Some((page, now));
        }
    }

    /// Shows a page at once, for a picture of it.
    #[cfg(test)]
    pub fn open(&mut self, page: Page) {
        self.page = page;
    }

    pub fn last_before_installing(&self) -> bool {
        self.neighbour(1) == Page::Installing
    }

    pub fn wanted(&self) -> impl Iterator<Item = &Known> {
        self.starter.iter().filter(|s| s.wanted && !s.have).map(|s| &s.known)
    }

    pub fn app(&self) -> PathBuf {
        install::own_folder(&PathBuf::from(self.folder.trim()))
    }

    pub fn needed(&self) -> u64 {
        self.carried.needs(self.wanted())
    }

    /// The space free where the folder is.
    pub fn available(&mut self) -> Option<u64> {
        if self.space.as_ref().is_none_or(|(folder, _)| *folder != self.folder) {
            let free = install::free_space(&PathBuf::from(self.folder.trim()));
            self.space = Some((self.folder.clone(), free));
        }
        self.space.as_ref().and_then(|s| s.1)
    }

    pub fn folder_problem(&mut self) -> Option<&'static str> {
        if !PathBuf::from(self.folder.trim()).is_absolute() {
            return Some("The installation folder needs a full path");
        }
        let needed = self.needed();
        self.available()
            .is_some_and(|free| free < needed)
            .then_some("Not enough free space")
    }

    fn start_work(&mut self, ctx: &egui::Context) {
        let Some(system) = System::user() else {
            let why = "The home folder is not known.".to_owned();
            (self.job, self.outcome) = (None, Some(Outcome::Failed(why)));
            return;
        };
        let plan = Plan {
            system,
            from: self.program.clone(),
            app: self.app(),
            starter: self.wanted().cloned().collect(),
            shortcuts: self.shortcuts,
            icon: self.choices.icon,
            choices: (!self.express).then(|| self.choices.clone()),
        };
        self.outcome = None;
        let ctx = ctx.clone();
        self.job = Some(Job::start(plan, self.carried.clone(), move || ctx.request_repaint()));
    }

    /// Ends the setup, after the work has stopped when there is some.
    pub fn close(&mut self, ctx: &egui::Context) {
        if let Some(job) = self.job.as_ref().filter(|j| j.outcome().is_none()) {
            job.cancel();
            self.closing = true;
        } else {
            ctx.send_viewport_cmd(ViewportCommand::Close);
        }
    }

    pub fn finish(&mut self, ctx: &egui::Context) {
        if matches!(self.outcome, Some(Outcome::Done(_))) {
            let version = env!("CARGO_PKG_VERSION");
            if self.after.guide {
                open_page(&format!("{REPOSITORY}/tree/main/docs"));
            }
            if self.after.notes {
                open_page(&format!("{REPOSITORY}/releases/tag/v{version}"));
            }
            if self.after.start {
                let app = self.app();
                let started = std::process::Command::new(app.join(install::PROGRAM))
                    .current_dir(&app)
                    .spawn();
                if let Err(e) = started {
                    eprintln!("could not start Renkatsu Studio: {e}");
                }
            }
        }
        self.close(ctx);
    }

    /// Moves on when a page has left and when the work has ended.
    fn step(&mut self, ctx: &egui::Context, now: f64) {
        if let Some((next, since)) = self.leaving {
            let long = match self.page.whole() || next.whole() {
                _ if self.calm => 0.0,
                true => 0.195,
                false => 0.125,
            };
            if now - since >= long {
                self.leaving = None;
                self.page = next;
                self.came = Some(now);
                if next == Page::Installing {
                    self.start_work(ctx);
                }
            }
        }
        let ended = match &self.job {
            Some(job) => job.outcome(),
            None => self.outcome.clone(),
        };
        if self.page == Page::Installing && ended.is_some() {
            if self.closing {
                ctx.send_viewport_cmd(ViewportCommand::Close);
            }
            // A post that is being read may be read to its end.
            if ended != Some(Outcome::Cancelled) && self.news.reading {
                ctx.request_repaint_after(std::time::Duration::from_millis(200));
            } else {
                self.outcome = ended;
                self.go(Page::Finished, true, now);
            }
        }
    }

    pub fn show(&mut self, ui: &mut Ui) {
        let ctx = ui.ctx().clone();
        let now = ctx.input(|i| i.time);
        self.step(&ctx, now);
        let came = *self.came.get_or_insert(now);
        let age = Age(if self.calm { f32::INFINITY } else { (now - came) as f32 });
        if age.0 < 1.2 || self.leaving.is_some() {
            ctx.request_repaint();
        }

        let window = Rect::from_min_size(Pos2::ZERO, SIZE);
        ui.painter().rect_filled(window, 0.0, PANEL);
        let forth = if self.forward { 1.0 } else { -1.0 };
        match self.leaving {
            Some((next, since)) => {
                let gone = Age((now - since) as f32);
                if self.page.whole() || next.whole() {
                    gone.leave(200.0, Vec2::ZERO)
                        .show(ui, window.center(), |ui| self.draw(ui, age, None));
                } else {
                    self.draw(ui, age, Some(gone.leave(130.0, vec2(-24.0 * forth, 0.0))));
                }
            }
            None => self.draw(ui, age, None),
        }
        self.title_bar(ui);
        if self.terms {
            self.terms_window(ui);
        }
    }

    fn title_bar(&mut self, ui: &mut Ui) {
        let bar = at(0.0, 0.0, SIZE.x, 34.0);
        ui.painter().rect_filled(bar, 0.0, INPUT);
        if ui.interact(bar, Id::new("title bar"), Sense::drag()).drag_started() {
            ui.ctx().send_viewport_cmd(ViewportCommand::StartDrag);
        }
        picture(ui, &self.art.icon_small, at(10.0, 6.0, 22.0, 22.0));
        let name = text(
            ui,
            pos2(40.0, 17.0),
            Align2::LEFT_CENTER,
            "Renkatsu",
            bold(14.0),
            BRIGHT,
        );
        let after = pos2(name.right() + 4.0, 17.0);
        text(ui, after, Align2::LEFT_CENTER, "Studio Setup", font(14.0), TEXT);
        let x = at(SIZE.x - 40.0, 0.0, 40.0, 34.0);
        let resp = ui.interact(x, Id::new("close"), Sense::click());
        resp.widget_info(|| egui::WidgetInfo::labeled(egui::WidgetType::Button, true, "Close"));
        let hot = ui.ctx().animate_bool_with_time(resp.id, resp.hovered(), 0.12);
        ui.painter().rect_filled(x, 0.0, STOP.gamma_multiply(hot));
        text(
            ui,
            x.center(),
            Align2::CENTER_CENTER,
            icon::X,
            icons(14.0),
            mix(DIM, BRIGHT, hot),
        );
        if resp.clicked() {
            self.close(ui.ctx());
        }
    }
}

pub fn open_page(url: &str) {
    let program = if cfg!(windows) { "explorer" } else { "xdg-open" };
    if let Err(e) = std::process::Command::new(program).arg(url).spawn() {
        eprintln!("could not open {url}: {e}");
    }
}

impl eframe::App for Setup {
    fn ui(&mut self, ui: &mut Ui, _frame: &mut eframe::Frame) {
        self.show(ui);
    }
}
