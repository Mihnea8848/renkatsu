// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The program's icon in the menu and on the desktop. The chosen one lies
//! beside the programs under its own name: the next setup reads the choice
//! from it, and Windows, which remembers pictures by their path, never
//! shows an earlier one.

use anyhow::{Context, Result};
use std::path::{Path, PathBuf};

#[cfg(windows)]
macro_rules! file {
    ($name:literal) => {
        concat!($name, ".ico")
    };
}
#[cfg(not(windows))]
macro_rules! file {
    ($name:literal) => {
        concat!($name, ".png")
    };
}

macro_rules! icons {
    ($($name:literal),*) => {
        [$((file!($name), include_bytes!(concat!("../assets/icons/", file!($name))).as_slice())),*]
    };
}

/// The eye and the symbol of each mascot, in the mascots' order.
const ICONS: [(&str, &[u8]); 4] = icons!["katsumi-eye", "katsumi-symbol", "renka-eye", "renka-symbol"];

/// The icon of the same kind for another mascot.
pub fn of_mascot(icon: usize, mascot: usize) -> usize {
    2 * mascot + icon % 2
}

pub fn write(folder: &Path, icon: usize) -> Result<()> {
    let (name, bytes) = ICONS[icon];
    std::fs::write(folder.join(name), bytes).with_context(|| format!("writing {name}"))
}

/// The icon an installed Renkatsu has; none for versions before 0.5.0.
pub fn chosen(app: &Path) -> Option<usize> {
    ICONS.iter().position(|(name, _)| app.join(name).is_file())
}

pub fn path(app: &Path) -> Result<PathBuf> {
    let icon = chosen(app).with_context(|| format!("{} has no icon", app.display()))?;
    Ok(app.join(ICONS[icon].0))
}
