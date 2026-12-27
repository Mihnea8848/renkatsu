// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The pages, each drawn at its place in the window.

use crate::art::{self, Art};
use crate::choices::SCRIPT_COLORS;
use crate::icon as icons;
use crate::look::*;
use crate::motion::{Age, Way};
use crate::setup::{open_page, Page, Setup, SIZE};
use crate::work::{Outcome, Progress, Step};
use crate::REPOSITORY;
use egui::{pos2, vec2, Align2, Color32, Pos2, Rect, Stroke, StrokeKind, TextureHandle, Ui, WidgetType};
use egui_phosphor::regular as icon;
use rk_packages::size_text;

const LICENSE: &str = include_str!("../../../LICENSE");
// Drafts: both texts need a lawyer's eye before a release shows them.
const TERMS: &str = include_str!("../text/terms.md");
const ADULT_TERMS: &str = include_str!("../text/adult-content.md");

const SUPPORT: &str = "https://ko-fi.com/mihnea8848";

const LEFT: f32 = 32.0;
const WIDTH: f32 = SIZE.x - 2.0 * LEFT;

const ACCENTS: [Color32; 6] = [
    SELECT,
    Color32::from_rgb(0xf0, 0x50, 0x9a),
    Color32::from_rgb(0x7c, 0x5e, 0xe6),
    Color32::from_rgb(0xf0, 0x8d, 0x00),
    Color32::from_rgb(0x1f, 0xa8, 0x70),
    Color32::from_rgb(0x8a, 0x8a, 0x8a),
];

/// What the footer of a page offers.
struct Footer {
    note: String,
    /// Shows the note as a problem.
    problem: bool,
    ready: bool,
}

impl Setup {
    pub fn draw(&mut self, ui: &mut Ui, age: Age, leaving: Option<Way>) {
        match self.page {
            Page::Start => self.start(ui, age),
            Page::Installing => self.installing(ui, age),
            Page::Finished => self.finished(ui, age),
            _ => self.form(ui, age, leaving),
        }
    }

    fn start(&mut self, ui: &mut Ui, age: Age) {
        let logo = at(130.0, 122.0, 640.0, 187.0);
        age.pop(0.0, 520.0, 0.9)
            .show(ui, logo.center(), |ui| picture(ui, &self.art.logo, logo));
        age.rise(220.0, 380.0)
            .show(ui, Pos2::ZERO, |ui| slogan(ui, &self.art, self.calm));
        let now = ui.input(|i| i.time);
        age.rise(360.0, 320.0).show(ui, Pos2::ZERO, |ui| {
            let express = at(213.0, 478.0, 230.0, 42.0);
            if button(ui, express, "Express Installation", true, self.agreed).clicked() {
                self.express = true;
                self.next(now);
            }
            let custom = express.translate(vec2(244.0, 0.0));
            if button(ui, custom, "Custom Installation", false, self.agreed).clicked() {
                self.express = false;
                self.next(now);
            }
        });
        age.rise(430.0, 320.0).show(ui, Pos2::ZERO, |ui| {
            let (say, name) = ("I have read and agree to the", "Terms and Conditions");
            let wide = |t: &str| ui.painter().layout_no_wrap(t.into(), font(14.0), TEXT).size().x;
            let (a, b) = (wide(say), wide(name));
            let x = (SIZE.x - (26.0 + a + 4.0 + b)) / 2.0;
            check(ui, x, 550.0, &mut self.agreed, say, Tick::Free);
            if link(ui, pos2(x + 30.0 + a, 550.0), name, 14.0).clicked() {
                self.terms = true;
            }
        });
        age.come(520.0, 320.0, vec2(0.0, 0.0)).show(ui, Pos2::ZERO, |ui| {
            let version = concat!("Version ", env!("CARGO_PKG_VERSION"));
            text(ui, pos2(LEFT, 652.0), Align2::LEFT_CENTER, version, font(13.0), DIM);
            let owner = "Copyright © 2026 Renkatsu Development Team";
            text(
                ui,
                pos2(SIZE.x - LEFT, 652.0),
                Align2::RIGHT_CENTER,
                owner,
                font(13.0),
                DIM,
            );
        });
    }

    /// The terms over the start page.
    pub fn terms_window(&mut self, ui: &mut Ui) {
        let shade = at(0.0, 34.0, SIZE.x, SIZE.y - 34.0);
        ui.interact(shade, egui::Id::new("shade"), egui::Sense::click());
        ui.painter().rect_filled(shade, 0.0, Color32::from_black_alpha(150));
        let window = at(130.0, 90.0, 640.0, 520.0);
        ui.painter()
            .rect(window, 3.0, PANEL, Stroke::new(1.0, BORDER), StrokeKind::Inside);
        let title = window.min + vec2(20.0, 26.0);
        text(
            ui,
            title,
            Align2::LEFT_CENTER,
            "Terms and Conditions",
            bold(16.0),
            BRIGHT,
        );
        let paper = at(150.0, 140.0, 600.0, 404.0);
        well(ui, paper, "terms", 11, |ui| document(ui, TERMS, 13.5, 20.0, 9.0));
        let done = button(ui, at(638.0, 562.0, 112.0, 32.0), "OK", true, true).clicked();
        if done || ui.input(|i| i.key_pressed(egui::Key::Escape)) {
            self.terms = false;
        }
    }

    /// The pages with a header and a footer.
    fn form(&mut self, ui: &mut Ui, age: Age, leaving: Option<Way>) {
        let mut way = age.come(0.0, 260.0, vec2(if self.forward { 30.0 } else { -30.0 }, 0.0));
        let title = match self.page {
            Page::License => "License Agreement",
            Page::Options => "Installation Options",
            Page::Appearance => "Editor Appearance",
            _ => "Adult Content",
        };
        let mut head = age.come(0.0, 220.0, vec2(0.0, 0.0));
        head.opacity = 0.35 + 0.65 * head.opacity;
        head.show(ui, Pos2::ZERO, |ui| {
            text(ui, pos2(LEFT, 65.0), Align2::LEFT_CENTER, title, bold(20.0), BRIGHT);
            picture(ui, &self.art.icon, at(828.0, 45.0, 40.0, 40.0));
        });
        let line = Stroke::new(1.0, BORDER);
        ui.painter().hline(LEFT..=SIZE.x - LEFT, 95.5, line);
        if let Some(leaving) = leaving {
            way = leaving;
        }
        let footer = way.show(ui, Pos2::ZERO, |ui| match self.page {
            Page::License => self.license(ui),
            Page::Options => self.options(ui, age),
            Page::Appearance => self.appearance(ui, age),
            _ => self.adult(ui),
        });

        ui.painter().hline(0.0..=SIZE.x, 620.5, line);
        let now = ui.input(|i| i.time);
        let color = if footer.problem {
            STOP
        } else {
            Color32::from_rgb(0x9a, 0x9a, 0x9a)
        };
        text(
            ui,
            pos2(LEFT, 650.0),
            Align2::LEFT_CENTER,
            footer.note,
            font(14.0),
            color,
        );
        if button(ui, at(516.0, 634.0, 112.0, 32.0), "Back", false, true).clicked() {
            self.back(now);
        }
        let next = if self.last_before_installing() {
            "Install"
        } else {
            "Next"
        };
        if button(ui, at(636.0, 634.0, 112.0, 32.0), next, true, footer.ready).clicked() {
            self.next(now);
        }
        if button(ui, at(756.0, 634.0, 112.0, 32.0), "Cancel", false, true).clicked() {
            self.close(ui.ctx());
        }
    }

    fn license(&mut self, ui: &mut Ui) -> Footer {
        let end = well(ui, at(LEFT, 110.0, WIDTH, 440.0), "license", 11, |ui| {
            document(ui, LICENSE, 13.5, 20.0, 9.0);
        });
        self.read |= end;
        let tick = if self.read { Tick::Free } else { Tick::Waiting };
        let say = "I have read and accept the License Agreement";
        check(ui, LEFT, 576.0, &mut self.accepted, say, tick);
        let (note, problem) = match (self.read, self.express.then(|| self.folder_problem()).flatten()) {
            (false, _) => ("Scroll to the end of the agreement to continue", false),
            (true, Some(problem)) => (problem, true),
            (true, None) => ("", false),
        };
        Footer {
            note: note.into(),
            problem,
            ready: self.accepted && !problem,
        }
    }

    fn options(&mut self, ui: &mut Ui, age: Age) -> Footer {
        const NAME: f32 = 226.0;
        let folders = 1 + usize::from(self.offered.projects);
        let parts = 1 + usize::from(!self.carried.packed.is_empty());
        let rows = folders + parts + self.starter.len() + 2;
        let tall = 4.0 * 31.0 + rows as f32 * 36.0;
        let mut list = List::new(ui, 110.0 + ((496.0 - tall) / 2.0).max(0.0), tall, NAME, age);

        list.group(ui, 31.0, "Studio Folders", "");
        let mut folder = |ui: &mut Ui, name: &str, path: &mut String| {
            list.row(ui, 36.0, |ui, _, value| {
                text(
                    ui,
                    value.left_center() - vec2(NAME - 28.0, 0.0),
                    Align2::LEFT_CENTER,
                    name,
                    font(14.0),
                    TEXT,
                );
                let field = Rect::from_center_size(value.center(), vec2(value.width() - 24.0, 24.0));
                if folder(ui, field, name, path) {
                    let start = std::path::Path::new(path.as_str());
                    let start = start.ancestors().find(|p| p.is_dir()).unwrap_or(start);
                    if let Some(new) = rfd::FileDialog::new()
                        .set_title(name)
                        .set_directory(start)
                        .pick_folder()
                    {
                        *path = new.display().to_string();
                    }
                }
            });
        };
        folder(ui, "Installation folder", &mut self.folder);
        if self.offered.projects {
            folder(ui, "Projects folder", &mut self.choices.projects);
        }

        list.group(ui, 31.0, "Studio Components", "Required");
        let studio = "The editor, the player that runs finished games, and the command line tools";
        list.choice(
            ui,
            &mut true,
            "Renkatsu Studio",
            studio,
            &size_text(self.carried.programs),
            Tick::Fixed,
        );
        if !self.carried.packed.is_empty() {
            let content = "Bodies, faces, hair, clothes and accessories that characters are built from";
            let size = size_text(self.carried.content());
            list.choice(ui, &mut true, "Character parts", content, &size, Tick::Fixed);
        }

        list.group(ui, 31.0, "Starter Content", "Downloaded during the installation");
        for starter in &mut self.starter {
            let about = match starter.known.id.as_str() {
                "starter-characters" => "The characters of Koikatsu with their outfits, as cards for new scenes",
                "starter-poses" => "Sitting, standing, talking, walking, dancing and fighting, moving and still",
                "starter-maps" => "42 places with their furniture, from classrooms and a pool to a park and a train",
                _ => &starter.known.description,
            };
            let name = crate::work::short_name(&starter.known);
            if starter.have {
                list.choice(ui, &mut true, name, about, "Installed", Tick::Fixed);
            } else {
                let size = size_text(starter.known.installed_size);
                list.choice(ui, &mut starter.wanted, name, about, &size, Tick::Free);
            }
        }

        list.group(ui, 31.0, "Application Shortcuts", "");
        let menu = "Lists Renkatsu Studio with the other installed programs";
        list.choice(ui, &mut self.shortcuts.menu, "Application menu", menu, "", Tick::Free);
        let desktop = "Places an icon on the desktop that opens the project selector";
        list.choice(ui, &mut self.shortcuts.desktop, "Desktop icon", desktop, "", Tick::Free);

        let problem = self.folder_problem();
        let mut note = format!("Required: {}", size_text(self.needed()));
        if let Some(free) = self.available() {
            note += &format!("     Available: {}", size_text(free));
        }
        Footer {
            note: problem.map_or(note, str::to_owned),
            problem: problem.is_some(),
            ready: problem.is_none(),
        }
    }

    fn appearance(&mut self, ui: &mut Ui, age: Age) -> Footer {
        let (branding, interface) = (self.offered.branding, self.offered.interface);
        let mut tall = 29.0 + 2.0 * 33.0;
        tall += if branding { 29.0 + 90.0 + 66.0 } else { 0.0 };
        tall += if branding && self.offered.logo { 68.0 } else { 0.0 };
        tall += if interface { 29.0 + 3.0 * 33.0 } else { 0.0 };
        let mut list = List::new(ui, 110.0, tall, 214.0, age);
        let (art, c) = (&self.art, &mut self.choices);
        if branding {
            list.group(ui, 29.0, "Studio Branding", "");
            // Katsumi's column and Renka's, the same in all three rows
            let columns = [12.0, 315.0];
            let mut pair =
                |ui: &mut Ui, tall: f32, name: &str, chosen: &mut usize, all: [(&str, &TextureHandle); 2]| {
                    list.named(ui, tall, name, |ui, value| {
                        for (n, (tip, shown)) in all.into_iter().enumerate() {
                            let size = art::size(shown);
                            let left = value.left_center() + vec2(columns[n], -size.y / 2.0);
                            let rect = Rect::from_min_size(left, size);
                            if tile(ui, rect, tip, *chosen == n, |ui| picture(ui, shown, rect)) {
                                *chosen = n;
                            }
                        }
                    });
                };
            let mascots = [("Katsumi", &art.tile_katsumi), ("Renka", &art.tile_renka)];
            let before = c.mascot;
            pair(ui, 90.0, "Mascot", &mut c.mascot, mascots);
            if c.mascot != before {
                c.icon = icons::of_mascot(c.icon, c.mascot);
            }
            let logos = [
                ("Katsumi's logo", &art.tile_logo_katsumi),
                ("Renka's logo", &art.tile_logo_renka),
            ];
            if self.offered.logo {
                pair(ui, 68.0, "Logo", &mut c.logo, logos);
            }
            let icons = [
                ("Katsumi's eye", &art.tile_icon_katsumi_eye),
                ("Katsumi's symbol", &art.tile_icon_katsumi_symbol),
                ("Renka's eye", &art.tile_icon_renka_eye),
                ("Renka's symbol", &art.tile_icon_renka_symbol),
            ];
            list.named(ui, 66.0, "Program icon", |ui, value| {
                for (n, (tip, shown)) in icons.into_iter().enumerate() {
                    let left = value.left() + columns[n / 2] + 151.0 * (n % 2) as f32;
                    let rect = at(left, value.center().y - 26.0, 142.0, 52.0);
                    if tile(ui, rect, tip, c.icon == n, |ui| studio_window(ui, rect, shown)) {
                        c.icon = n;
                    }
                }
            });
        }
        if interface {
            list.group(ui, 29.0, "Interface Style", "");
            list.named(ui, 33.0, "Accent color", |ui, value| {
                for (n, color) in ACCENTS.into_iter().enumerate() {
                    let rect = at(
                        value.left() + 12.0 + 32.0 * n as f32,
                        value.center().y - 11.0,
                        22.0,
                        22.0,
                    );
                    let name = ["Blue", "Pink", "Purple", "Orange", "Green", "Gray"][n];
                    if swatch(ui, rect, name, color, c.accent == n) {
                        c.accent = n;
                    }
                }
            });
            list.named(ui, 33.0, "Interface size", |ui, value| {
                let left = value.left_center() + vec2(12.0, 0.0);
                slider(
                    ui,
                    left,
                    "Interface size",
                    &mut c.interface_size,
                    [75.0, 150.0],
                    5.0,
                    |v| format!("{v:.0} %"),
                );
            });
            list.named(ui, 33.0, "Hover help", |ui, value| {
                let say = "Explain buttons and settings on hover";
                check(
                    ui,
                    value.left() + 12.0,
                    value.center().y,
                    &mut c.hover_help,
                    say,
                    Tick::Free,
                );
            });
        }
        list.group(ui, 29.0, "Script Editor", "");
        list.named(ui, 33.0, "Text colors", |ui, value| {
            let rect = at(value.left() + 12.0, value.center().y - 12.0, 320.0, 24.0);
            dropdown(
                ui,
                rect,
                "Text colors",
                &mut c.script_colors,
                &SCRIPT_COLORS.map(|s| s.0),
            );
        });
        list.named(ui, 33.0, "Text size", |ui, value| {
            let left = value.left_center() + vec2(12.0, 0.0);
            slider(ui, left, "Text size", &mut c.script_size, [9.0, 32.0], 1.0, |v| {
                format!("{v:.0} px")
            });
        });
        if link(ui, pos2(LEFT, 650.0), "Reset to defaults", 14.0).clicked() {
            self.choices = crate::choices::Choices {
                projects: std::mem::take(&mut self.choices.projects),
                adult: self.choices.adult,
                ..Default::default()
            };
        }
        Footer {
            note: String::new(),
            problem: false,
            ready: true,
        }
    }

    fn adult(&mut self, ui: &mut Ui) -> Footer {
        let about =
            "Renkatsu Studio includes optional features that can be used to create content restricted to adults. \
                     They extend the animations, sounds, effects and character details available in the editor.";
        let off =
            "While these features are off, they are not shown in the editor and characters are displayed censored. \
                   Existing projects are not changed. The choice can be changed at any time in Preferences.";
        let y = paragraph(ui, pos2(LEFT, 110.0), WIDTH, about, 14.0, 21.0, TEXT);
        let y = paragraph(ui, pos2(LEFT, y + 8.0), WIDTH, off, 14.0, 21.0, TEXT) + 28.0;
        let chosen = self.choices.adult;
        if radio(
            ui,
            LEFT,
            y,
            chosen == Some(true),
            "Enable features for adult-restricted content",
        ) {
            self.choices.adult = Some(true);
        }
        if radio(ui, LEFT, y + 28.0, chosen == Some(false), "Keep these features off") {
            self.choices.adult = Some(false);
        }
        let shown = ui.ctx().animate_bool_with_time(
            egui::Id::new("adult terms"),
            chosen == Some(true),
            if self.calm { 0.0 } else { 0.22 },
        );
        if shown > 0.0 {
            let way = Way {
                opacity: shown,
                shift: vec2(0.0, 8.0 * (1.0 - shown)),
                scale: 1.0,
            };
            way.show(ui, Pos2::ZERO, |ui| {
                let top = y + 54.0;
                let place = at(LEFT, top, WIDTH, 264.0);
                well(ui, place, "adult terms", 6, |ui| {
                    document(ui, ADULT_TERMS, 13.5, 18.5, 1.0)
                });
                let age = "I am at least 18 years old and of legal age in my country";
                check(ui, LEFT, top + 284.0, &mut self.of_age, age, Tick::Free);
                let agree = "I have read and agree to the terms above";
                check(ui, LEFT, top + 312.0, &mut self.adult_agreed, agree, Tick::Free);
            });
        }
        Footer {
            note: String::new(),
            problem: false,
            ready: match self.choices.adult {
                Some(true) => self.of_age && self.adult_agreed,
                Some(false) => true,
                None => false,
            },
        }
    }

    fn installing(&mut self, ui: &mut Ui, age: Age) {
        scene(
            ui,
            age,
            &self.art.katsumi_backdrop,
            &self.art.katsumi,
            at(460.0, 83.0, 440.0, 597.0),
            46.0,
        );
        let Some(job) = &self.job else { return };
        let progress = job.progress();
        let (left, right) = (48.0, 436.0);
        let line = |n: usize| age.rise(160.0 + 45.0 * n as f32, 320.0);
        line(0).show(ui, Pos2::ZERO, |ui| {
            text(
                ui,
                pos2(left, 94.0),
                Align2::LEFT_CENTER,
                "Installing Renkatsu Studio",
                bold(24.0),
                BRIGHT,
            );
        });
        let steps = [
            (Step::Programs, "Program files"),
            (Step::Content, "Character parts"),
            (Step::Starter, self.starter_name()),
            (Step::Shortcuts, "Shortcuts"),
        ];
        let mut y = 128.0;
        for (n, (step, name)) in steps.into_iter().filter(|s| job.has(s.0)).enumerate() {
            line(n + 1).show(ui, Pos2::ZERO, |ui| {
                step_mark(ui, pos2(left + 7.0, y + 16.5), step, &progress, self.calm);
                let color = match step.cmp(&progress.step) {
                    std::cmp::Ordering::Less => TEXT,
                    std::cmp::Ordering::Equal => BRIGHT,
                    std::cmp::Ordering::Greater => DIM,
                };
                text(
                    ui,
                    pos2(left + 28.0, y + 16.5),
                    Align2::LEFT_CENTER,
                    name,
                    font(14.0),
                    color,
                );
            });
            y += 33.0;
        }
        line(5).show(ui, Pos2::ZERO, |ui| {
            let (above, bar, below) = (y + 30.0, at(left, y + 51.0, 388.0, 12.0), y + 81.0);
            text(
                ui,
                pos2(left, above),
                Align2::LEFT_CENTER,
                &progress.label,
                font(14.0),
                TEXT,
            );
            let percent = format!("{:.0} %", (progress.part() * 100.0).floor());
            text(ui, pos2(right, above), Align2::RIGHT_CENTER, percent, font(14.0), TEXT);
            ui.painter()
                .rect(bar, 0.0, INPUT, Stroke::new(1.0, BORDER), StrokeKind::Inside);
            let inside = bar.shrink(1.0);
            let end = inside.left() + inside.width() * progress.part();
            ui.painter().rect_filled(inside.with_max_x(end), 0.0, SELECT);
            let bytes = format!("{} of {}", size_text(progress.done), size_text(progress.total));
            text(ui, pos2(left, below), Align2::LEFT_CENTER, bytes, font(14.0), DIM);
            let time = progress.left.map_or(String::new(), time_left);
            text(ui, pos2(right, below), Align2::RIGHT_CENTER, time, font(14.0), DIM);
        });
        line(7).show(ui, Pos2::ZERO, |ui| self.news.show(ui, left, y + 115.0, self.calm));
        let mut cancel = false;
        age.rise(460.0, 300.0).show(ui, Pos2::ZERO, |ui| {
            cancel = button(ui, at(left, 620.0, 112.0, 32.0), "Cancel", false, !job.stopping()).clicked();
        });
        if cancel {
            job.cancel();
        }
        if self.calm {
            ui.ctx().request_repaint_after(std::time::Duration::from_millis(250));
        } else {
            ui.ctx().request_repaint();
        }
    }

    fn finished(&mut self, ui: &mut Ui, age: Age) {
        const X: f32 = 474.0;
        let done = matches!(self.outcome, Some(Outcome::Done(_)));
        let (renka, width) = if done {
            (&self.art.renka, 366.0)
        } else {
            (&self.art.renka_notes, 387.0)
        };
        scene(
            ui,
            age,
            &self.art.renka_backdrop,
            renka,
            at(0.0, 68.0, width, 612.0),
            -46.0,
        );
        let logo = at(X - 6.0, 92.0, 392.0, 114.5);
        age.pop(160.0, 520.0, 0.88)
            .show(ui, logo.center(), |ui| picture(ui, &self.art.logo, logo));
        let line = |n: usize| age.rise(160.0 + 45.0 * n as f32, 320.0);
        let version = env!("CARGO_PKG_VERSION");
        let (title, about) = match &self.outcome {
            Some(Outcome::Done(warnings)) if warnings.is_empty() => (
                "Installation complete",
                format!("Renkatsu Studio {version} is ready to use."),
            ),
            Some(Outcome::Done(warnings)) => ("Installation complete", warnings.join("\n")),
            Some(Outcome::Failed(why)) => ("Installation failed", format!("{}\n\n{why}", self.unchanged())),
            _ => ("Installation canceled", self.unchanged().to_owned()),
        };
        line(1).show(ui, Pos2::ZERO, |ui| {
            text(ui, pos2(X, 274.0), Align2::LEFT_CENTER, title, bold(24.0), BRIGHT);
        });
        let mut end = 0.0;
        line(2).show(ui, Pos2::ZERO, |ui| {
            end = paragraph(ui, pos2(X, 297.0), 386.0, &about, 14.0, 21.0, TEXT);
        });
        if done {
            line(3).show(ui, Pos2::ZERO, |ui| {
                let y = end.min(380.0) + 42.0;
                let after = &mut self.after;
                check(ui, X, y, &mut after.start, "Start Renkatsu Studio", Tick::Free);
                check(
                    ui,
                    X,
                    y + 28.0,
                    &mut after.guide,
                    "Open the getting started guide",
                    Tick::Free,
                );
                check(ui, X, y + 56.0, &mut after.notes, "Show the release notes", Tick::Free);
            });
        }
        let now = ui.input(|i| i.time);
        age.rise(460.0, 300.0).show(ui, Pos2::ZERO, |ui| {
            let place = at(X, 474.0, 386.0, 38.0);
            if done {
                if button(ui, place, "Finish", true, true).clicked() {
                    self.finish(ui.ctx());
                }
                return;
            }
            let half = place.with_max_x(place.center().x - 5.0);
            if button(ui, half, "Try Again", true, true).clicked() {
                self.go(Page::Installing, false, now);
            }
            if button(ui, half.translate(vec2(198.0, 0.0)), "Close", false, true).clicked() {
                self.finish(ui.ctx());
            }
        });
        let links = [
            ("Star on GitHub", &self.art.github, &self.art.chibi_star, REPOSITORY),
            ("Support on Ko-fi", &self.art.kofi, &self.art.chibi_mug, SUPPORT),
        ];
        for (n, (name, mark, chibi, url)) in links.into_iter().enumerate() {
            age.rise(520.0 + 60.0 * n as f32, 300.0).show(ui, Pos2::ZERO, |ui| {
                let rect = at(X + 198.0 * n as f32, 602.0, 188.0, 34.0);
                let resp = picture_button(ui, rect, name, mark);
                let hot = ui
                    .ctx()
                    .animate_bool_with_time(resp.id.with("chibi"), resp.hovered(), 0.28);
                let grown = vec2(188.0, 76.0) * (1.0 + if self.calm { 0.0 } else { 0.07 * hot });
                let feet = rect.center_top();
                picture(
                    ui,
                    chibi,
                    Rect::from_min_size(feet - vec2(grown.x / 2.0, grown.y), grown),
                );
                if resp.clicked() {
                    open_page(url);
                }
            });
        }
    }

    /// What is downloaded: by its name when it is one thing.
    fn starter_name(&self) -> &str {
        let mut wanted = self.wanted();
        match (wanted.next(), wanted.next()) {
            (Some(only), None) => crate::work::short_name(only),
            _ => "Starter Content",
        }
    }

    fn unchanged(&self) -> &'static str {
        if self.existing.is_some() {
            "The installed version was not changed."
        } else {
            "Nothing was installed."
        }
    }
}

fn time_left(seconds: f32) -> String {
    match seconds {
        s if s > 90.0 => format!("About {:.0} minutes left", (s / 60.0).round()),
        s if s > 25.0 => "About 1 minute left".into(),
        _ => "A few seconds left".into(),
    }
}

/// The backdrop of a page and the mascot that comes in from the side.
fn scene(ui: &mut Ui, age: Age, backdrop: &TextureHandle, mascot: &TextureHandle, place: Rect, from: f32) {
    age.come(0.0, 800.0, vec2(0.0, 0.0))
        .show(ui, Pos2::ZERO, |ui| picture(ui, backdrop, at(0.0, 34.0, 900.0, 646.0)));
    age.come(120.0, 620.0, vec2(from, 0.0))
        .show(ui, Pos2::ZERO, |ui| picture(ui, mascot, place));
}

fn step_mark(ui: &Ui, center: Pos2, step: Step, progress: &Progress, calm: bool) {
    let done = step < progress.step;
    let shown = ui
        .ctx()
        .animate_bool_with_time(egui::Id::new(("step", step)), done, if calm { 0.0 } else { 0.24 });
    if done {
        let size = 14.0 * (0.4 + 0.6 * shown);
        text(
            ui,
            center,
            Align2::CENTER_CENTER,
            icon::CHECK,
            icons(size),
            PLAY.gamma_multiply(shown),
        );
    } else if step == progress.step {
        // Most of a circle, turning.
        let turn = if calm {
            0.0
        } else {
            (ui.input(|i| i.time) / 1.3).fract() as f32
        };
        let points = (0..=28)
            .map(|n| {
                let a = std::f32::consts::TAU * (turn + 0.8 * n as f32 / 28.0);
                center + 5.5 * vec2(a.cos(), a.sin())
            })
            .collect();
        ui.painter().line(points, Stroke::new(1.5, SELECT_BRIGHT));
    } else {
        let gray = Color32::from_rgb(0x4a, 0x4a, 0x4a);
        text(ui, center, Align2::CENTER_CENTER, icon::CIRCLE, icons(14.0), gray);
    }
}

/// The corner of the studio's window, with the icon it would have.
fn studio_window(ui: &Ui, rect: Rect, shown: &TextureHandle) {
    let bar = rect.with_max_y(rect.top() + 30.0);
    let round = |nw, sw| egui::CornerRadius { nw, ne: nw, sw, se: sw };
    ui.painter().rect_filled(bar, round(3, 0), INPUT);
    ui.painter()
        .rect_filled(rect.with_min_y(bar.bottom()), round(0, 3), HEADER);
    let middle = bar.left_center();
    let face = Rect::from_center_size(middle + vec2(18.0, 0.0), art::size(shown));
    picture(ui, shown, face);
    let name = text(
        ui,
        middle + vec2(34.0, 0.0),
        Align2::LEFT_CENTER,
        "Renkatsu",
        bold(12.0),
        BRIGHT,
    );
    let after = pos2(name.right() + 4.0, middle.y);
    text(ui, after, Align2::LEFT_CENTER, "Studio", font(12.0), TEXT);
    let mut x = rect.left() + 9.0;
    for menu in ["File", "Edit", "View"] {
        let place = pos2(x, bar.bottom() + 11.0);
        x = text(ui, place, Align2::LEFT_CENTER, menu, font(11.0), TEXT).right() + 10.0;
    }
}

fn swatch(ui: &Ui, rect: Rect, name: &str, color: Color32, on: bool) -> bool {
    let resp = clickable(ui, rect, name, WidgetType::RadioButton, true, Some(on));
    ui.painter().rect_filled(rect, 3.0, color);
    if on {
        let ring = Stroke::new(2.0, TEXT);
        ui.painter()
            .rect_stroke(rect.expand(2.0), 5.0, ring, StrokeKind::Outside);
    }
    resp.clicked()
}

/// A long text in a dark field that scrolls; gives whether its end shows.
fn well(ui: &mut Ui, rect: Rect, name: &str, margin: i8, add: impl FnOnce(&mut Ui)) -> bool {
    ui.painter()
        .rect(rect, 0.0, INPUT, Stroke::new(1.0, BORDER), StrokeKind::Inside);
    let mut inner = ui.new_child(egui::UiBuilder::new().max_rect(rect.shrink(1.0)));
    inner.set_clip_rect(rect.shrink(1.0).intersect(ui.clip_rect()));
    let out = egui::ScrollArea::vertical()
        .id_salt(name)
        .auto_shrink(false)
        .show(&mut inner, |ui| {
            egui::Frame::new()
                .inner_margin(egui::Margin {
                    left: 15,
                    right: 33,
                    top: margin,
                    bottom: margin / 2,
                })
                .show(ui, add);
        });
    out.state.offset.y + out.inner_rect.height() > out.content_size.y - 6.0
}

/// Groups of rows in the style of the editor's Properties, coming in one
/// after the other.
struct List {
    left: f32,
    y: f32,
    split: f32,
    age: Age,
    count: usize,
}

impl List {
    fn new(ui: &Ui, top: f32, tall: f32, split: f32, age: Age) -> List {
        let edge = at(LEFT, top, WIDTH, tall + 1.0);
        ui.painter()
            .rect_stroke(edge, 0.0, Stroke::new(1.0, DIVIDER), StrokeKind::Inside);
        List {
            left: LEFT + 1.0,
            y: top + 1.0,
            split,
            age,
            count: 0,
        }
    }

    fn place(&mut self, tall: f32) -> (Rect, Way) {
        let rect = at(self.left, self.y, WIDTH - 2.0, tall);
        let way = self.age.come(16.0 * self.count as f32, 220.0, vec2(0.0, 0.0));
        self.y += tall;
        self.count += 1;
        (rect, way)
    }

    fn group(&mut self, ui: &mut Ui, tall: f32, name: &str, note: &str) {
        let (rect, way) = self.place(tall);
        way.show(ui, Pos2::ZERO, |ui| group(ui, rect, name, note));
    }

    /// A row; `add` gets the places of its name and its value.
    fn row(&mut self, ui: &mut Ui, tall: f32, add: impl FnOnce(&mut Ui, Rect, Rect)) {
        let (rect, way) = self.place(tall);
        let split = rect.left() + self.split;
        way.show(ui, Pos2::ZERO, |ui| {
            row(ui, rect, self.split);
            add(ui, rect.with_max_x(split), rect.with_min_x(split));
        });
    }

    fn named(&mut self, ui: &mut Ui, tall: f32, name: &str, add: impl FnOnce(&mut Ui, Rect)) {
        self.row(ui, tall, |ui, label, value| {
            text(
                ui,
                label.left_center() + vec2(28.0, 0.0),
                Align2::LEFT_CENTER,
                name,
                font(14.0),
                TEXT,
            );
            add(ui, value);
        });
    }

    /// A row with a box to tick, what it is about and its size.
    fn choice(&mut self, ui: &mut Ui, on: &mut bool, name: &str, about: &str, size: &str, tick: Tick) {
        self.row(ui, 36.0, |ui, label, value| {
            check(ui, label.left() + 28.0, label.center().y, on, name, tick);
            let quiet = Color32::from_rgb(0xa4, 0xa4, 0xa4);
            text(
                ui,
                value.left_center() + vec2(12.0, 0.0),
                Align2::LEFT_CENTER,
                about,
                font(13.5),
                quiet,
            );
            text(
                ui,
                value.right_center() - vec2(12.0, 0.0),
                Align2::RIGHT_CENTER,
                size,
                font(14.0),
                DIM,
            );
        });
    }
}

/// "All it takes is a story.": the letters of "story" rise one after the
/// other once a round, and the full stop goes through their colours.
fn slogan(ui: &Ui, art: &Art, calm: bool) {
    const ROUND: f64 = 7.2;
    const COLORS: [Color32; 6] = [
        Color32::from_rgb(0xff, 0x3f, 0x78),
        Color32::from_rgb(0xff, 0x96, 0x1c),
        Color32::from_rgb(0xff, 0xc5, 0x16),
        Color32::from_rgb(0x27, 0xcb, 0x84),
        Color32::from_rgb(0x18, 0xa0, 0xef),
        Color32::from_rgb(0x9d, 0x57, 0xff),
    ];
    let time = if calm {
        0.0
    } else {
        (ui.input(|i| i.time) % ROUND) as f32
    };
    let place = at(291.6, 334.0, 316.84, 40.74);
    let lift = |letter: usize| {
        let p = (time - 0.25 * letter as f32) / 1.4;
        let y = if p > 0.0 && p < 1.0 {
            -1.5 * (1.0 - (std::f32::consts::TAU * p).cos())
        } else {
            0.0
        };
        place.translate(vec2(0.0, y))
    };
    picture(ui, &art.words, place);
    for (n, letter) in art.story.iter().enumerate() {
        picture(ui, &letter[0], lift(n));
    }
    picture(ui, &art.stop_ink, place);
    for (n, letter) in art.story.iter().enumerate() {
        picture(ui, &letter[1], lift(n));
    }
    picture(ui, &art.stop_edge, place);
    let u = time / 1.2;
    let (i, f) = (u as usize % 6, u.fract());
    let color = mix(COLORS[i], COLORS[(i + 1) % 6], f * f * (3.0 - 2.0 * f));
    ui.painter().circle_filled(place.min + vec2(309.70, 28.58), 3.5, color);
    if !calm {
        ui.ctx().request_repaint();
    }
}
