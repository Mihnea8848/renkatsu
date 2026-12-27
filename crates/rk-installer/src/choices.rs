// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What is chosen on the pages and how the studio gets to know it: through
//! its settings file.

use crate::icon;
use anyhow::{Context, Result};
use std::path::{Path, PathBuf};
use toml::{Table, Value};

/// The script editor's colours, by their names in the settings file.
pub const SCRIPT_COLORS: [(&str, &str); 4] = [
    ("Script page", "script-page"),
    ("Studio", "studio"),
    ("Quiet", "quiet"),
    ("Vivid", "vivid"),
];

/// The mascots by their names in the settings file. A random one is chosen
/// in the studio only.
const MASCOTS: [&str; 3] = ["katsumi", "renka", "random"];

#[derive(Debug, Clone, PartialEq)]
pub struct Choices {
    /// Where new projects go; empty for the usual folder.
    pub projects: String,
    /// Places in the lists of the page.
    pub mascot: usize,
    pub logo: usize,
    pub icon: usize,
    pub accent: usize,
    /// In percent.
    pub interface_size: f32,
    pub hover_help: bool,
    pub script_colors: usize,
    pub script_size: f32,
    /// `None` until one of the two is chosen.
    pub adult: Option<bool>,
}

impl Default for Choices {
    fn default() -> Choices {
        Choices {
            projects: String::new(),
            mascot: 0,
            logo: 0,
            icon: 0,
            accent: 0,
            interface_size: 100.0,
            hover_help: true,
            script_colors: 0,
            script_size: 14.0,
            adult: None,
        }
    }
}

/// The pages and rows whose choices the studio follows. The others wait
/// here until it does.
#[derive(Debug, Clone, Copy)]
pub struct Offered {
    pub projects: bool,
    pub branding: bool,
    /// The studio's logo is the mascot's.
    pub logo: bool,
    pub interface: bool,
    pub adult: bool,
}

pub const OFFERED: Offered = Offered {
    projects: false,
    branding: true,
    logo: false,
    interface: false,
    adult: false,
};

fn settings_file() -> Option<PathBuf> {
    let folder = |variable: &str| std::env::var_os(variable).filter(|d| !d.is_empty()).map(PathBuf::from);
    let dir = if cfg!(windows) {
        folder("APPDATA")?.join("Renkatsu")
    } else {
        folder("XDG_CONFIG_HOME")
            .or_else(|| Some(folder("HOME")?.join(".config")))?
            .join("renkatsu")
    };
    Some(dir.join("studio.toml"))
}

fn read(file: &Path) -> Table {
    std::fs::read_to_string(file)
        .ok()
        .and_then(|text| text.parse().ok())
        .unwrap_or_default()
}

/// The usual folder for projects: `Renkatsu` in the documents folder.
pub fn usual_projects() -> Option<PathBuf> {
    let home = PathBuf::from(std::env::var_os(if cfg!(windows) { "USERPROFILE" } else { "HOME" })?);
    let config = std::env::var_os("XDG_CONFIG_HOME").map_or_else(|| home.join(".config"), PathBuf::from);
    let documents = std::fs::read_to_string(config.join("user-dirs.dirs"))
        .ok()
        .and_then(|text| {
            let line = text.lines().find_map(|l| l.trim().strip_prefix("XDG_DOCUMENTS_DIR="))?;
            let value = line.trim_matches('"');
            Some(match value.strip_prefix("$HOME/") {
                Some(rest) => home.join(rest),
                None => PathBuf::from(value),
            })
        })
        .filter(|dir| dir.is_absolute())
        .unwrap_or_else(|| home.join("Documents"));
    Some(documents.join("Renkatsu"))
}

impl Choices {
    /// The defaults, or what the studio installed in `app` is set to.
    pub fn load(app: Option<&Path>) -> Choices {
        let mut choices = Choices::default();
        if let Some(file) = settings_file() {
            choices.take(&read(&file));
        }
        if let Some(icon) = app.and_then(icon::chosen) {
            choices.icon = icon;
        }
        if choices.projects.is_empty() {
            choices.projects = usual_projects().map(|p| p.display().to_string()).unwrap_or_default();
        }
        choices
    }

    fn take(&mut self, table: &Table) {
        let name = |key: &str| table.get(key).and_then(Value::as_str);
        if let Some(n) = name("script_colors").and_then(|v| SCRIPT_COLORS.iter().position(|c| c.1 == v)) {
            self.script_colors = n;
        }
        if let Some(size) = table.get("script_size").and_then(Value::as_float) {
            self.script_size = size as f32;
        }
        if let Some(n) = name("mascot").and_then(|v| MASCOTS.iter().position(|m| *m == v)) {
            self.mascot = n;
            self.icon = if n < 2 { icon::of_mascot(0, n) } else { 0 };
        }
        if let Some(folder) = name("projects_folder") {
            self.projects = folder.to_owned();
        }
    }

    fn put(&self, table: &mut Table) {
        table.insert("script_colors".into(), SCRIPT_COLORS[self.script_colors].1.into());
        table.insert("script_size".into(), f64::from(self.script_size).into());
        if OFFERED.branding {
            table.insert("mascot".into(), MASCOTS[self.mascot].into());
        }
        if !OFFERED.projects {
            return;
        }
        let usual = usual_projects().map(|p| p.display().to_string());
        if self.projects.is_empty() || Some(&self.projects) == usual.as_ref() {
            table.remove("projects_folder");
        } else {
            table.insert("projects_folder".into(), self.projects.clone().into());
        }
    }

    /// Writes the choices into the studio's settings; everything else in
    /// there stays.
    pub fn save(&self) -> Result<()> {
        let file = settings_file().context("no settings folder is known")?;
        self.save_to(&file)
    }

    fn save_to(&self, file: &Path) -> Result<()> {
        let mut table = read(file);
        self.put(&mut table);
        if let Some(dir) = file.parent() {
            std::fs::create_dir_all(dir)?;
        }
        std::fs::write(file, toml::to_string(&table)?).with_context(|| format!("writing {}", file.display()))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn choices_go_into_the_settings_and_leave_the_others_alone() {
        let dir = crate::install::tests::scratch("choices");
        let file = dir.join("studio.toml");
        std::fs::write(&file, "show_news = false\nscript_size = 11.0\n").unwrap();
        let mut choices = Choices::default();
        choices.take(&read(&file));
        assert_eq!(choices.script_size, 11.0);
        choices.script_colors = 2;
        choices.mascot = 1;
        choices.icon = 2;
        choices.save_to(&file).unwrap();

        let table = read(&file);
        assert_eq!(table["show_news"].as_bool(), Some(false));
        assert_eq!(table["script_colors"].as_str(), Some("quiet"));
        assert_eq!(table["mascot"].as_str(), Some("renka"));
        let mut again = Choices::default();
        again.take(&table);
        assert_eq!(again, choices);
        let _ = std::fs::remove_dir_all(&dir);
    }
}
