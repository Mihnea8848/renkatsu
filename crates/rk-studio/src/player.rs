// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `renkatsu-player`, the game. It plays a project in a window of its own
//! (`crate::window`), runs its story for a window that shows it
//! (`--host`), or tells each line with no window and no one to answer
//! (`--headless`). Each story is a process of its own, so it starts with a
//! fresh Python.

use std::io::Write;
use std::path::{Path, PathBuf};

use anyhow::{Context, Result};
use clap::Parser;
use rk_script::{
    Event, Interaction, Message, Opening, Registry, Reply, Script, Story, StoryOptions, TrustList, Trusted,
};

use crate::game::Entry;
use crate::project::Project;

#[derive(Parser, Debug)]
#[command(name = "renkatsu-player", version, about = "Plays a Renkatsu game.")]
struct Cli {
    /// The project, by its folder or its project file.
    #[arg(long)]
    project: PathBuf,
    /// Run this story file in place of the project's `Story` folder.
    #[arg(long)]
    script: Option<PathBuf>,
    /// Run the story for the studio: messages on standard output, replies
    /// on standard input.
    #[arg(long, conflicts_with = "headless")]
    host: bool,
    /// Run the story with no window, telling each line on standard output.
    /// Menus take their first choice.
    #[arg(long)]
    headless: bool,
    /// With `--headless`: stop once the story reaches this label.
    #[arg(long, requires = "headless")]
    until: Option<String>,
    /// Start at this label in place of `start`.
    #[arg(long, value_name = "LABEL")]
    from: Option<String>,
    /// Start at this line of a story file, such as `Story/script.rks:12`,
    /// passing what leads there.
    #[arg(long, value_name = "FILE:LINE", value_parser = place, conflicts_with_all = ["from", "load", "menu"])]
    from_line: Option<(String, u32)>,
    /// Trust the project for this run only, as saying yes to the trust
    /// question once does.
    #[arg(long)]
    trust_once: bool,
    /// The game shows on a phone, whose screens a project may make
    /// differently (`renpy.variant("small")`).
    #[arg(long)]
    small: bool,
    /// The folder of the player's saves, with `persistent` among them.
    #[arg(long, value_name = "DIR")]
    saves: Option<PathBuf>,
    /// Begin with the main menu, which starts the story.
    #[arg(long, conflicts_with_all = ["from", "load"])]
    menu: bool,
    /// The splash screen was seen: begin with the main menu right away.
    #[arg(long, requires = "menu")]
    again: bool,
    /// Go on from this save.
    #[arg(long, value_name = "FILE", conflicts_with = "from")]
    load: Option<PathBuf>,
    /// The game shows in a window of its own, which can fill the screen.
    #[arg(long, requires = "host")]
    window: bool,
    /// The window's size in pixels, such as 1280x720, in place of the
    /// project's.
    #[arg(long, value_name = "SIZE", value_parser = size, conflicts_with_all = ["host", "headless"])]
    size: Option<[u32; 2]>,
    /// The studio opened the window: it holds and closes it on standard
    /// input, and reads its Console's lines on standard output.
    #[arg(long, hide = true)]
    studio: bool,
    /// The scene open in the studio, and the file that has it as it is
    /// there, changes not saved among it.
    #[arg(long, hide = true, requires = "scene_copy")]
    scene: Option<String>,
    #[arg(long, hide = true, requires = "scene")]
    scene_copy: Option<PathBuf>,
    /// The hotspots of the scene open in the studio, changes not saved among
    /// them, as JSON (`rk_script::Hotspots`).
    #[arg(long, hide = true, requires = "host")]
    hotspots: Option<String>,
    /// Play with no one there: save a picture of each thing the story
    /// waits for in this folder, clicking at these points in turn.
    #[arg(long, hide = true, value_name = "DIR")]
    game_shots: Option<PathBuf>,
    #[arg(long, hide = true, value_parser = crate::parse_click, requires = "game_shots")]
    click: Vec<crate::Click>,
}

pub fn place(text: &str) -> Result<(String, u32), String> {
    text.rsplit_once(':')
        .and_then(|(file, line)| Some((file.to_owned(), line.parse().ok()?)))
        .ok_or_else(|| "a line looks like Story/script.rks:12".to_owned())
}

fn size(text: &str) -> Result<[u32; 2], String> {
    text.split_once('x')
        .and_then(|(w, h)| Some([w.parse().ok()?, h.parse().ok()?]))
        .ok_or_else(|| "a size looks like 1280x720".to_owned())
}

/// The program that runs a story, beside the one running now.
pub fn program() -> PathBuf {
    let name = format!("renkatsu-player{}", std::env::consts::EXE_SUFFIX);
    std::env::current_exe()
        .ok()
        .and_then(|exe| Some(exe.parent()?.join(&name)))
        .unwrap_or_else(|| PathBuf::from(name))
}

/// A command that runs the project at `root` for the window that shows it
/// (`--host`).
pub fn host(root: &Path) -> std::process::Command {
    let mut command = command(root);
    command.arg("--host");
    command
}

/// A command that plays the project at `root` in a window of its own.
pub fn command(root: &Path) -> std::process::Command {
    let mut command = quiet(&program());
    command.arg("--project").arg(root);
    command
}

/// A command for a program that shows no window of its own.
pub fn quiet(program: &Path) -> std::process::Command {
    #[cfg_attr(not(windows), allow(unused_mut))]
    let mut command = std::process::Command::new(program);
    // Windows would open a console for it.
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        command.creation_flags(CREATE_NO_WINDOW);
    }
    command
}

/// The file listing the projects the user trusts, beside `renkatsu.toml`.
pub fn trust_file() -> Option<PathBuf> {
    Some(rk_core::Config::user_file()?.with_file_name("trusted-projects.toml"))
}

pub fn main() -> Result<()> {
    // The studio asks, with no project to play.
    if std::env::args_os().nth(1).is_some_and(|a| a == READ_PYTHON) {
        return read_python();
    }
    if std::env::args_os().nth(1).is_some_and(|a| a == READ_STATEMENTS) {
        return read_statements();
    }
    let cli = Cli::parse();
    if !cli.host && !cli.headless {
        crate::memory::set_up();
        return window(cli);
    }
    let story = match start(&cli) {
        Ok(story) => story,
        Err(e) if cli.host => {
            // The studio reads the reason from the link.
            let _ = rk_script::remote::send(&mut std::io::stdout().lock(), &Message::Error(format!("{e:#}")));
            std::process::exit(1);
        }
        Err(e) => return Err(e),
    };
    if cli.host {
        rk_script::remote::serve(&story, std::io::stdin().lock(), std::io::stdout().lock())?;
        Ok(())
    } else {
        headless(&story, cli.until.as_deref())
    }
}

/// Asks for what is wrong with the Python on standard input, as JSON, and
/// nothing else. None of it is run.
pub const READ_PYTHON: &str = "--read-python";

fn read_python() -> Result<()> {
    let codes: Vec<rk_script::Code> = serde_json::from_reader(std::io::stdin().lock())?;
    let slips = rk_script::mistakes::read(&codes).map_err(anyhow::Error::msg)?;
    serde_json::to_writer(std::io::stdout().lock(), &slips)?;
    Ok(())
}

/// Asks what the project's own code says of the statements it adds, for
/// the scripts on standard input. That code runs, if the user trusts the
/// project.
pub const READ_STATEMENTS: &str = "--read-statements";

fn read_statements() -> Result<()> {
    let ask: crate::editor::statements::Ask = serde_json::from_reader(std::io::stdin().lock())?;
    let (project, _, _) = Project::open(&ask.project)?;
    let trusted = trusted(&project.root)?;
    let script = Script::load(ask.files, &Registry::renkatsu());
    let options = StoryOptions {
        print_to_stderr: true,
        ..options(&project)
    };
    // As much room as a story has.
    let read = std::thread::spawn(move || rk_script::read_statements(script, &trusted, &options, ask.lint));
    let read = read
        .join()
        .map_err(|_| anyhow::anyhow!("the statements were not read"))?;
    serde_json::to_writer(std::io::stdout().lock(), &read)?;
    Ok(())
}

fn hotspots(project: &Project) -> rk_script::Hotspots {
    let read = |(name, rel): (String, String)| Some((name, crate::story::hotspots(&project.read_scene_at(&rel).ok()?)));
    crate::story::scene_names(project)
        .into_iter()
        .filter_map(read)
        .collect()
}

/// What every story of a project starts with.
fn options(project: &Project) -> StoryOptions {
    StoryOptions {
        scenes: crate::story::scene_names(project).into_keys().collect(),
        root: Some(project.root.clone()),
        theme: Some(project.file.game.theme.clone()),
        accent: Some(project.file.game.accent.clone()),
        marks: Some(project.file.game.marks.clone()),
        highlights: Some(project.file.game.highlights.clone()),
        highlight_look: Some(project.file.game.highlight_look.clone()),
        highlight_behind: Some(project.file.game.highlight_behind.clone()),
        places: Some(project.file.game.places.clone()),
        place_size: Some(project.file.game.place_size),
        hud_clock: Some(project.file.game.hud_clock),
        hud_size: Some(project.file.game.hud_size),
        developer: true,
        text_speed: project.file.game.text_speed,
        volumes: Some(project.file.game.volumes),
        name: project.file.name.clone(),
        version: project.file.game.version.clone(),
        fullscreen: project.file.game.fullscreen,
        ..Default::default()
    }
}

/// Plays the project in a window of its own.
fn window(cli: Cli) -> Result<()> {
    if cli.script.is_some() {
        anyhow::bail!("--script needs --headless");
    }
    let entry = match (cli.load, cli.from) {
        _ if cli.from_line.is_some() => {
            let (file, line) = cli.from_line.unwrap_or_default();
            Entry::Line(file, line)
        }
        (Some(file), _) => Entry::Save(file),
        (None, Some(label)) => Entry::Label(label),
        (None, None) if cli.again => Entry::MainMenu,
        (None, None) => Entry::Start,
    };
    crate::window::run(crate::window::Options {
        project: cli.project,
        scene: cli.scene.zip(cli.scene_copy),
        entry,
        once: cli.trust_once,
        saves: cli.saves,
        size: cli.size,
        studio: cli.studio,
        shots: cli
            .game_shots
            .map(|dir| (dir, cli.click.iter().map(crate::game::Hand::of).collect())),
    })
}

fn start(cli: &Cli) -> Result<Story> {
    let (project, _, _) = Project::open(&cli.project)?;
    let sources = match &cli.script {
        Some(file) => {
            let text = std::fs::read_to_string(file).with_context(|| format!("reading {}", file.display()))?;
            vec![(display_name(file), text)]
        }
        None => rk_script::remote::project_sources(&project.root)
            .with_context(|| format!("reading the story in {}", project.root.display()))?,
    };
    if sources.is_empty() {
        anyhow::bail!(
            "{} has no story: its Story folder has no .rks file",
            project.root.display()
        );
    }
    let script = Script::load(sources, &Registry::renkatsu());
    if !script.diagnostics.is_empty() {
        let errors: Vec<String> = script.diagnostics.iter().map(|d| d.to_string()).collect();
        anyhow::bail!("the story has errors:\n{}", errors.join("\n"));
    }
    let trusted = if cli.trust_once {
        Trusted::assume("--trust-once: the user trusts the project for this run")
    } else {
        trusted(&project.root)?
    };
    let mut hotspots = hotspots(&project);
    if let Some(open) = &cli.hotspots {
        hotspots.extend(serde_json::from_str::<rk_script::Hotspots>(open).context("reading --hotspots")?);
    }
    let options = StoryOptions {
        hotspots,
        persistent: cli.saves.as_ref().map(|dir| dir.join("persistent")),
        saves: cli.saves.clone(),
        from: cli.from.clone(),
        from_line: cli.from_line.clone(),
        print_to_stderr: cli.host,
        small_touch: cli.small,
        window: cli.window,
        opening: match (cli.menu, cli.again) {
            (false, _) => Opening::Story,
            (true, false) => Opening::Game,
            (true, true) => Opening::MainMenu,
        },
        ..options(&project)
    };
    let script = std::sync::Arc::new(script);
    match &cli.load {
        Some(file) => {
            let save = std::fs::read(file).with_context(|| format!("reading {}", file.display()))?;
            Story::load(script, &save, &trusted, options)
                .map_err(|e| anyhow::anyhow!("{} could not be loaded: {e}", file.display()))
        }
        None => Ok(Story::start(script, &trusted, options)),
    }
}

fn trusted(root: &Path) -> Result<Trusted> {
    let file = trust_file().context("no configuration folder is known, so no project is trusted")?;
    let list = TrustList::load(&file).with_context(|| format!("reading {}", file.display()))?;
    list.check(root).with_context(|| {
        format!(
            "{} is not trusted to run its Python: trust it in Renkatsu, or run with --trust-once",
            root.display()
        )
    })
}

fn display_name(file: &Path) -> String {
    file.file_name()
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default()
}

/// Runs the story with no one to answer, a line for each interaction.
fn headless(story: &Story, until: Option<&str>) -> Result<()> {
    let mut out = std::io::stdout().lock();
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { at, interaction, .. } => {
                if let Some(label) = until {
                    let id = at.to_string();
                    if id == label || id.starts_with(&format!("{label}:")) {
                        writeln!(out, "reached {label}")?;
                        return Ok(());
                    }
                }
                let (line, reply) = tell(&interaction);
                // A transition, also the text box's own, is nothing to read.
                if !matches!(interaction, Interaction::With { .. }) {
                    writeln!(out, "{line}")?;
                }
                // Nothing plays, so no story waits for a sound to end.
                story.reply(Reply::Heard(Vec::new()));
                story.reply(reply);
            }
            Event::Ended { .. } => {
                if let Some(label) = until {
                    anyhow::bail!("the story ended without reaching {label}");
                }
                writeln!(out, "ended")?;
                return Ok(());
            }
            Event::Failed { error, .. } => anyhow::bail!("the story failed: {error}"),
            _ => {}
        }
    }
    Ok(())
}

/// An interaction as a line of text, and the answer a run with no one to
/// answer gives it.
pub fn tell(interaction: &Interaction) -> (String, Reply) {
    match interaction {
        Interaction::Say { who, what, .. } => (format!("{}: {what}", who.as_deref().unwrap_or("-")), Reply::Continue),
        Interaction::Menu { choices } => (format!("menu {choices:?} -> 0"), Reply::Choose(0)),
        Interaction::Pause { seconds } => (format!("pause {seconds:?}"), Reply::Continue),
        Interaction::Timeline { until } => (format!("timeline wait {until:?}"), Reply::Continue),
        Interaction::Screen { name } => (format!("screen {name}"), Reply::Continue),
        Interaction::With { seconds } => (format!("with {seconds}"), Reply::Advance),
    }
}
