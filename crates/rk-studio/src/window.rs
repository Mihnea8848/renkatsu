// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The player's own window: the game alone, drawn as the studio's viewport
//! draws it (`crate::game`).

use std::io::{BufRead, Write};
use std::path::PathBuf;
use std::sync::mpsc::{channel, Receiver, TryRecvError};

use anyhow::Result;
use eframe::wgpu;
use egui::{Key, Modifiers, ViewportCommand};

use crate::game::{self, Entry, Run};
use crate::project::Project;
use crate::state::State;
use crate::{popup, theme, Look};

/// What the window plays, and how.
pub struct Options {
    pub project: PathBuf,
    /// The scene open in the studio, by its path in the project, and the
    /// file that has it as it is there.
    pub scene: Option<(String, PathBuf)>,
    pub entry: Entry,
    pub once: bool,
    pub saves: Option<PathBuf>,
    /// The window's size in pixels, none for the project's.
    pub size: Option<[u32; 2]>,
    /// The studio opened it, holds it and reads what it tells.
    pub studio: bool,
    /// Play with no one there, and save a picture of each thing the story
    /// waits for in this folder, clicking at these points.
    pub shots: Option<(PathBuf, Vec<(egui::Pos2, bool)>)>,
}

/// What the studio asks.
enum Asked {
    Pause(bool),
    Close,
}

struct Window {
    look: Look,
    state: State,
    asked: Option<Receiver<Asked>>,
    run: Option<Run>,
    /// How many lines of the log were told.
    /// The game's turns as they were told last.
    turns: usize,
    told: usize,
    /// The size it opens with, until it has it.
    size: Option<[u32; 2]>,
    /// Whether it fills the screen, as last asked of the desktop.
    fullscreen: bool,
    /// The game is over, and the window closes.
    closing: bool,
    studio: bool,
}

/// The size of a window `size` pixels large on a display with `scale`
/// pixels a point: smaller, in the same shape, where that has no room.
fn fitted(size: [u32; 2], scale: f32, monitor: Option<egui::Vec2>) -> egui::Vec2 {
    let size = egui::Vec2::new(size[0].max(240) as f32, size[1].max(240) as f32) / scale;
    // Room for a title bar and the desktop's panels.
    let room = monitor.filter(|m| m.min_elem() > 0.0).map_or(size, |m| m * 0.9);
    size * (room.x / size.x).min(room.y / size.y).min(1.0)
}

impl Window {
    fn new(cc: &eframe::CreationContext, options: &Options) -> Result<Window> {
        let look = Look {
            t: theme::THEME,
            d: crate::design::Design::D.spec(),
        };
        cc.egui_ctx.set_fonts(crate::fonts());
        cc.egui_ctx.all_styles_mut(|s| look.t.apply(s, look.d.text));

        let (mut project, mut scene, note) = Project::open(&options.project)?;
        if let Some((rel, copy)) = &options.scene {
            scene = project.read_scene_at(&copy.to_string_lossy())?;
            project.file.scene = rel.clone();
        }
        let size = options.size.unwrap_or(project.file.game.window);
        let mut state = State::new(project, scene);
        if let Some(note) = note {
            state.log.warn(note);
        }
        // The user's settings, read and never written from here.
        state.settings = crate::settings::Settings::load();
        state.settings.game_size = size;
        state.settings.game_sound = true;
        state.own_window = true;
        state.saves_in = options.saves.clone();
        state.scripted = options.shots.is_some();
        if !state.scripted {
            state.audio = rk_audio::Engine::new(state.settings.audio_device.clone());
        }
        state.jobs.wake = Some(cc.egui_ctx.clone());
        if let Some(render_state) = cc.wgpu_render_state.as_ref() {
            let mut live = crate::live::Live::new(render_state)?;
            if state.scripted {
                live.cam.glide_time = 0.0;
                live.patient = true;
            }
            state.live = Some(live);
        }
        game::launch_at(&mut state, options.entry.clone(), options.once);
        let run = match &options.shots {
            Some((dir, clicks)) => Some(Run::playing(dir.clone(), clicks.clone())?),
            None => None,
        };
        Ok(Window {
            look,
            state,
            asked: options.studio.then(|| listen(cc.egui_ctx.clone())),
            run,
            told: 0,
            turns: 0,
            size: Some(size).filter(|_| options.shots.is_none()),
            fullscreen: false,
            closing: false,
            studio: options.studio,
        })
    }

    /// Does what the studio asks.
    fn hear(&mut self) {
        while let Some(asked) = self.asked.as_ref().map(Receiver::try_recv) {
            match asked {
                Ok(Asked::Pause(hold)) => {
                    if self.state.game.as_ref().is_some_and(|g| g.paused() != hold) {
                        game::pause(&mut self.state);
                    }
                }
                Ok(Asked::Close) | Err(TryRecvError::Disconnected) => {
                    self.asked = None;
                    game::stop(&mut self.state, true);
                }
                Err(TryRecvError::Empty) => break,
            }
        }
    }

    /// Tells the log's new lines: to the studio, or to the terminal.
    fn tell(&mut self) {
        let mut out = std::io::stdout().lock();
        let turns = self.state.story.playing.turns;
        if self.studio && std::mem::replace(&mut self.turns, turns) != turns {
            let at = self.state.story.playing.place.as_ref();
            let _ = out.write_all(popup::place(at).as_bytes());
        }
        let failure = self.state.story.playing.failure.take().filter(|_| self.studio);
        // The studio tells it in its own way.
        let told = failure.as_ref().map(|e| e.to_string());
        let new = self.state.log.lines[self.told..].iter();
        for (level, _, text) in new.filter(|l| told.as_ref() != Some(&l.2)) {
            // A studio that is gone reads nothing.
            let _ = match self.studio {
                true => out.write_all(popup::line(*level, text).as_bytes()),
                false => writeln!(out, "{text}"),
            };
        }
        if let Some(e) = &failure {
            let _ = out.write_all(popup::failure(e).as_bytes());
        }
        let _ = out.flush();
        self.told = self.state.log.lines.len();
    }
}

/// Reads what the studio writes on standard input, until it ends.
fn listen(ctx: egui::Context) -> Receiver<Asked> {
    let (sender, asked) = channel();
    std::thread::spawn(move || {
        for line in std::io::stdin().lock().lines() {
            let Ok(line) = line else { break };
            let ask = match line.trim() {
                popup::PAUSE => Asked::Pause(true),
                popup::RESUME => Asked::Pause(false),
                _ => continue,
            };
            if sender.send(ask).is_err() {
                return;
            }
            ctx.request_repaint();
        }
        let _ = sender.send(Asked::Close);
        ctx.request_repaint();
    });
    asked
}

impl eframe::App for Window {
    fn raw_input_hook(&mut self, _ctx: &egui::Context, raw_input: &mut egui::RawInput) {
        if let Some(run) = self.run.as_mut() {
            run.input(raw_input);
        }
    }

    fn ui(&mut self, ui: &mut egui::Ui, _frame: &mut eframe::Frame) {
        let ctx = &ui.ctx().clone();
        // The display's scale is known from the first frame on.
        if let Some(size) = self.size.take() {
            let monitor = ctx.input(|i| i.viewport().monitor_size);
            ctx.send_viewport_cmd(ViewportCommand::InnerSize(fitted(
                size,
                ctx.pixels_per_point(),
                monitor,
            )));
        }
        self.hear();
        self.state.tick(ctx.input(|i| i.time));
        let fill =
            ctx.input_mut(|i| i.consume_key(Modifiers::NONE, Key::F11) || i.consume_key(Modifiers::ALT, Key::Enter));
        if fill {
            game::press(&mut self.state, "toggle_fullscreen");
        }
        // Closing the window quits as the game's own Quit does, which may
        // ask first. Closed again while it asks, it closes.
        if ctx.input(|i| i.viewport().close_requested()) && !self.closing && game::quit(&mut self.state) {
            ctx.send_viewport_cmd(ViewportCommand::CancelClose);
        }
        game::frame(ctx, &mut self.state);
        let k = self.look;
        egui::CentralPanel::default()
            .frame(egui::Frame::new().fill(egui::Color32::BLACK))
            .show(ui, |ui| {
                // Nothing of the scene is left to see as the window closes.
                if self.state.game.is_some() {
                    game::fill(ui, &k, &mut self.state);
                }
            });
        if let Some(fullscreen) = game::fullscreen(&self.state).filter(|f| *f != self.fullscreen) {
            self.fullscreen = fullscreen;
            if self.run.is_none() {
                ctx.send_viewport_cmd(ViewportCommand::Fullscreen(fullscreen));
            }
        }
        self.tell();
        if let Some(run) = self.run.as_mut() {
            if !run.frame(&mut self.state, ctx) {
                return;
            }
        }
        if self.state.game.is_none() && !self.closing {
            self.closing = true;
            ctx.send_viewport_cmd(ViewportCommand::Close);
        }
    }

    fn on_exit(&mut self) {
        game::stop(&mut self.state, true);
        self.tell();
    }
}

/// Opens the window, and returns once it is closed.
pub fn run(options: Options) -> Result<()> {
    let settings = crate::settings::Settings::load();
    let (project, _, _) = Project::open(&options.project)?;
    let [width, height] = options.size.unwrap_or(project.file.game.window);
    let mut native = eframe::NativeOptions {
        renderer: eframe::Renderer::Wgpu,
        viewport: egui::ViewportBuilder::default()
            .with_title(project.file.name.clone())
            .with_app_id("renkatsu-player")
            .with_inner_size([width as f32, height as f32])
            .with_min_inner_size([240.0, 240.0]),
        ..Default::default()
    };
    native.wgpu_options.surface.present_mode = if settings.frame_rate.vsync() {
        wgpu::PresentMode::AutoVsync
    } else {
        wgpu::PresentMode::AutoNoVsync
    };
    let mut error = None;
    eframe::run_native(
        "renkatsu-player",
        native,
        Box::new(|cc| match Window::new(cc, &options) {
            Ok(window) => Ok(Box::new(window)),
            Err(e) => {
                error = Some(e);
                Err("startup failed".into())
            }
        }),
    )
    .map_err(|e| error.take().unwrap_or_else(|| anyhow::anyhow!("{e}")))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_window_fits_its_display_in_its_own_shape() {
        let monitor = Some(egui::Vec2::new(1920.0, 1080.0));
        assert_eq!(fitted([1280, 720], 1.0, monitor), egui::Vec2::new(1280.0, 720.0));
        // Pixels, not points.
        assert_eq!(fitted([1280, 720], 2.0, monitor), egui::Vec2::new(640.0, 360.0));
        let phone = fitted([1080, 2340], 1.0, monitor);
        assert_eq!(phone.y.round(), 972.0);
        assert!((phone.x / phone.y - 1080.0 / 2340.0).abs() < 1e-3);
        assert_eq!(fitted([1920, 1080], 1.0, None), egui::Vec2::new(1920.0, 1080.0));
    }
}
