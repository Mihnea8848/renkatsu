// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The look a game has until its project makes its own: `gui.rks` and
//! `screens.rks`, written in the same language a project's screens are.
//! They load before the project's scripts, and a project's screen takes
//! the place of ours with the same name.

use std::io;
use std::path::Path;

/// The built-in files, each with its name and its text.
pub const FILES: &[(&str, &str)] = &[
    ("Renkatsu/gui.rks", include_str!("gui/gui.rks")),
    ("Renkatsu/screens.rks", include_str!("gui/screens.rks")),
];

/// The looks to pick from, the first being the usual one.
pub const THEMES: &[&str] = &["round dark", "round light", "boxed dark", "boxed light"];

/// How `pick` marks what can be clicked, the first being the usual one.
pub const MARKS: &[&str] = &["round sticker", "speech bubble", "slanted tag", "comic caption"];

/// When what can be clicked is outlined: things of the scene, and
/// characters. Each is one of [`crate::pick::HIGHLIGHTS`].
pub const HIGHLIGHTS: [&str; 2] = ["always", "hover"];

/// How that looks: a line around it, or light over it. The first is the
/// usual one.
pub const HIGHLIGHT_LOOKS: &[&str] = &["sticker", "veil"];

/// What shows of it behind other things ([`crate::ui::Behind`]).
pub const BEHIND: &[&str] = &["hidden", "fainter", "visible"];

/// How the places on a map look, the first being the usual one.
pub const PLACES: &[&str] = &["banner", "pill", "sticker", "outline"];

/// The accent colour of a new project.
pub const ACCENT: &str = "#f08d00";

/// The pictures the built-in screens use, by the name they give it.
pub fn picture(file: &str) -> Option<&'static [u8]> {
    (file == "Renkatsu/shade.webp").then_some(include_bytes!("gui/shade.webp"))
}

/// Where [`customise`] puts the files, in a project.
pub const COPIES: &[&str] = &["Story/gui.rks", "Story/screens.rks"];

/// Whether a project has files where [`customise`] would put ours.
pub fn customised(project: &Path) -> bool {
    COPIES.iter().any(|c| project.join(c).exists())
}

/// Copies the built-in files into a project's `Story` folder, for its
/// developer to change. It never writes over a file.
pub fn customise(project: &Path) -> io::Result<()> {
    if let Some(there) = COPIES.iter().find(|c| project.join(c).exists()) {
        return Err(io::Error::new(
            io::ErrorKind::AlreadyExists,
            format!("{there} is already there."),
        ));
    }
    std::fs::create_dir_all(project.join("Story"))?;
    for (copy, (_, text)) in COPIES.iter().zip(FILES) {
        std::fs::write(project.join(copy), text)?;
    }
    Ok(())
}
