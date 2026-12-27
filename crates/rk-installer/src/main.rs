// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The setup of Renkatsu Studio for Linux and Windows: one program that
//! carries Renkatsu and installs it for the user who runs it.
//!
//! ```text
//! renkatsu-installer                                   the pages
//! renkatsu-installer --silent [--folder DIR] [--starter ID]...
//! renkatsu-installer --uninstall [--silent]            Windows only
//! renkatsu-installer --attach PAYLOAD.zip OUT          for the release workflow
//! ```

#![cfg_attr(windows, windows_subsystem = "windows")]

mod art;
mod choices;
mod icon;
mod install;
mod look;
mod motion;
mod news;
mod pages;
mod setup;
mod system;
#[cfg(test)]
mod tests;
mod work;

use anyhow::{bail, Context, Result};
use std::path::{Path, PathBuf};
use work::{Carried, Job, Outcome, Plan};

pub const REPOSITORY: &str = "https://github.com/Mihnea8848/renkatsu";

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let args: Vec<&str> = args.iter().map(String::as_str).collect();
    let done = match args[..] {
        [] => window(),
        ["--attach", zip, out] => attach(Path::new(zip), Path::new(out)),
        #[cfg(windows)]
        ["--uninstall"] => uninstall(false),
        #[cfg(windows)]
        ["--uninstall", "--silent"] => uninstall(true),
        ["--silent", ref options @ ..] => silent(options),
        _ => Err(anyhow::anyhow!("unknown options: {}", args.join(" "))),
    };
    if let Err(e) = done {
        eprintln!("{e:#}");
        std::process::exit(1);
    }
}

fn window() -> Result<()> {
    let options = eframe::NativeOptions {
        renderer: eframe::Renderer::Wgpu,
        viewport: egui::ViewportBuilder::default()
            .with_title("Renkatsu Studio Setup")
            .with_app_id("renkatsu-installer")
            .with_icon(eframe::icon_data::from_png_bytes(include_bytes!("../assets/icon.png"))?)
            .with_inner_size(setup::SIZE)
            .with_decorations(false)
            .with_resizable(false),
        centered: true,
        ..Default::default()
    };
    eframe::run_native(
        "Renkatsu Studio Setup",
        options,
        Box::new(|cc| Ok(Box::new(setup::Setup::new(&cc.egui_ctx)))),
    )
    .map_err(|e| anyhow::anyhow!("could not open the window: {e}"))
}

fn attach(zip: &Path, out: &Path) -> Result<()> {
    let count = rk_packages::payload::attach(&std::env::current_exe()?, zip, out)?;
    println!("{} carries {count} files", out.display());
    Ok(())
}

/// Installs without a window, for scripts: over an installed version, or
/// with the usual choices.
fn silent(options: &[&str]) -> Result<()> {
    let system = system::System::user().context("the home folder is not known")?;
    let existing = system.existing();
    let icon = choices::Choices::load(existing.as_deref()).icon;
    let mut plan = Plan {
        shortcuts: match existing {
            Some(_) => system.shortcuts(),
            None => system::Shortcuts {
                menu: true,
                desktop: true,
            },
        },
        app: existing.unwrap_or_else(|| system.default_folder()),
        system,
        from: std::env::current_exe()?,
        starter: Vec::new(),
        icon,
        choices: None,
    };
    let mut options = options.iter();
    while let Some(option) = options.next() {
        let value = options.next().with_context(|| format!("{option} needs a value"))?;
        match *option {
            "--folder" => plan.app = install::own_folder(&std::path::absolute(PathBuf::from(value))?),
            "--starter" => {
                let known = rk_packages::index::known().into_iter().find(|k| k.id == *value);
                plan.starter
                    .push(known.with_context(|| format!("{value} is not Starter Content"))?);
            }
            _ => bail!("unknown option: {option}"),
        }
    }
    let app = plan.app.clone();
    let carried = Carried::of(&plan.from)?;
    let job = Job::start(plan, carried, || {});
    let mut said = String::new();
    loop {
        let progress = job.progress();
        if progress.label != said {
            println!("{}", progress.label);
            said = progress.label;
        }
        match job.outcome() {
            None => std::thread::sleep(std::time::Duration::from_millis(100)),
            Some(Outcome::Done(warnings)) => {
                warnings.iter().for_each(|w| eprintln!("{w}"));
                println!("Renkatsu Studio is installed in {}", app.display());
                return Ok(());
            }
            Some(Outcome::Cancelled) => bail!("cancelled"),
            Some(Outcome::Failed(e)) => bail!("{e}"),
        }
    }
}

#[cfg(windows)]
fn uninstall(silent: bool) -> Result<()> {
    use rfd::{MessageButtons, MessageDialog, MessageDialogResult, MessageLevel};
    let say = |text: &str, level| {
        MessageDialog::new()
            .set_title("Renkatsu Studio")
            .set_description(text)
            .set_level(level)
    };
    let system = system::System::user().context("the home folder is not known")?;
    let Some(app) = system.existing() else {
        bail!("Renkatsu Studio is not installed");
    };
    if !silent && std::env::current_exe()?.starts_with(&app) {
        let question = "Remove Renkatsu Studio?\n\nProjects, settings and downloaded content are kept.";
        let answer = say(question, MessageLevel::Info)
            .set_buttons(MessageButtons::YesNo)
            .show();
        if answer != MessageDialogResult::Yes {
            return Ok(());
        }
    }
    if !system::leave_folder(&app, silent)? {
        return Ok(());
    }
    // The program that started this one needs a moment to end.
    let mut removed = install::remove(&app);
    for _ in 0..40 {
        if removed.is_ok() {
            break;
        }
        std::thread::sleep(std::time::Duration::from_millis(250));
        removed = install::remove(&app);
    }
    let done = removed.and_then(|()| system.unregister());
    if !silent {
        match &done {
            Ok(()) => say("Renkatsu Studio was removed.", MessageLevel::Info).show(),
            Err(e) => say(
                &format!("Renkatsu Studio could not be removed. It may still be running.\n\n{e:#}"),
                MessageLevel::Error,
            )
            .show(),
        };
    }
    done
}
