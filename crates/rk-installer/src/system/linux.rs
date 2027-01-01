// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! ```text
//! ~/.local/share/renkatsu/app/         the programs, unless chosen otherwise
//! ~/.local/bin/                        links to the programs
//! ~/.local/share/applications/         the application menu entry
//! ~/.local/share/icons/hicolor/...     the icon
//! ~/Desktop/renkatsu.desktop           the desktop icon
//! ```

use super::Shortcuts;
use crate::icon;
use anyhow::{Context, Result};
use rk_packages::update::RECORD;
use std::os::unix::fs::PermissionsExt;
use std::path::{Path, PathBuf};

/// The programs, which get a link in the user's `bin` folder.
const PROGRAMS: [&str; 3] = ["renkatsu", "renkatsu-player", "rk"];
const UNINSTALL: &str = "uninstall.sh";

pub struct System {
    app: PathBuf,
    bin: PathBuf,
    entry: PathBuf,
    icon: PathBuf,
    desktop: PathBuf,
}

fn folder(variable: &str) -> Option<PathBuf> {
    std::env::var_os(variable).filter(|d| !d.is_empty()).map(PathBuf::from)
}

impl System {
    pub fn user() -> Option<System> {
        let home = folder("HOME")?;
        let data = folder("XDG_DATA_HOME").unwrap_or_else(|| home.join(".local/share"));
        let config = folder("XDG_CONFIG_HOME").unwrap_or_else(|| home.join(".config"));
        let desktop = std::fs::read_to_string(config.join("user-dirs.dirs"))
            .ok()
            .and_then(|text| desktop_of(&text, &home))
            .unwrap_or_else(|| home.join("Desktop"));
        Some(System::under(&home, &data, &desktop))
    }

    pub fn under(home: &Path, data: &Path, desktop: &Path) -> System {
        System {
            app: data.join("renkatsu/app"),
            bin: home.join(".local/bin"),
            entry: data.join("applications/renkatsu.desktop"),
            icon: data.join("icons/hicolor/256x256/apps/renkatsu.png"),
            desktop: desktop.join("renkatsu.desktop"),
        }
    }

    pub fn default_folder(&self) -> PathBuf {
        self.app.clone()
    }

    /// The folder of an installed Renkatsu, which the links lead to.
    pub fn existing(&self) -> Option<PathBuf> {
        std::fs::read_link(self.bin.join(PROGRAMS[0]))
            .ok()
            .and_then(|program| Some(program.parent()?.to_owned()))
            .into_iter()
            .chain([self.app.clone()])
            .find(|app| app.join(UNINSTALL).is_file() && crate::install::holds_renkatsu(app))
    }

    pub fn shortcuts(&self) -> Shortcuts {
        Shortcuts {
            menu: self.entry.is_file(),
            desktop: self.desktop.is_file(),
        }
    }

    /// Nothing else installs Renkatsu here.
    pub fn take_over(&self) -> Result<()> {
        Ok(())
    }

    /// Files that belong in the program folder, written before it is moved
    /// to its place, `app`.
    pub fn prepare(&self, staged: &Path, app: &Path) -> Result<()> {
        let script = staged.join(UNINSTALL);
        std::fs::write(&script, self.uninstall_script(app))?;
        make_executable(&script)
    }

    pub fn register(&self, app: &Path, shortcuts: Shortcuts) -> Result<()> {
        std::fs::create_dir_all(&self.bin).with_context(|| format!("creating {}", self.bin.display()))?;
        for name in PROGRAMS.iter().filter(|name| app.join(name).is_file()) {
            let link = self.bin.join(name);
            let _ = std::fs::remove_file(&link);
            std::os::unix::fs::symlink(app.join(name), &link).with_context(|| format!("linking {}", link.display()))?;
        }
        std::fs::create_dir_all(self.icon.parent().unwrap_or(&self.icon))?;
        std::fs::copy(icon::path(app)?, &self.icon).with_context(|| format!("writing {}", self.icon.display()))?;
        self.show_icon();
        for (wanted, file) in [(shortcuts.menu, &self.entry), (shortcuts.desktop, &self.desktop)] {
            if !wanted {
                let _ = std::fs::remove_file(file);
                continue;
            }
            std::fs::create_dir_all(file.parent().unwrap_or(file))?;
            std::fs::write(file, desktop_entry(&app.join("renkatsu")))
                .with_context(|| format!("writing {}", file.display()))?;
            make_executable(file)?;
        }
        Ok(())
    }

    /// Desktops remember a theme's pictures until its folder is newer, and
    /// a running Plasma until it is told.
    fn show_icon(&self) {
        if let Some(theme) = self.icon.ancestors().nth(3) {
            let _ = std::fs::File::open(theme).and_then(|f| f.set_modified(std::time::SystemTime::now()));
        }
        let _ = std::process::Command::new("dbus-send")
            .args(["--session", "--type=signal", "/KIconLoader"])
            .args(["org.kde.KIconLoader.iconChanged", "int32:0"])
            .output();
    }

    /// The script kept with the programs that takes them away again.
    fn uninstall_script(&self, app: &Path) -> String {
        let quoted = |path: &Path| format!("'{}'", path.display().to_string().replace('\'', r"'\''"));
        let mut text = String::from("#!/bin/sh\n# Removes Renkatsu. Projects, settings and packages are kept.\n");
        for file in PROGRAMS
            .map(|name| self.bin.join(name))
            .iter()
            .chain([&self.entry, &self.icon, &self.desktop])
        {
            text += &format!("rm -f {}\n", quoted(file));
        }
        text += &format!(
            "cd {app} || exit 1\nwhile IFS= read -r name; do\n    [ -n \"$name\" ] && rm -rf -- \"./$name\"\n\
             done <{RECORD}\nrm -f {RECORD}\ncd / && rmdir {app} 2>/dev/null\n",
            app = quoted(app)
        );
        text + "echo \"Renkatsu is uninstalled. Projects, settings and packages were kept.\"\n"
    }
}

/// The desktop folder named by the desktop's `user-dirs.dirs` file.
fn desktop_of(text: &str, home: &Path) -> Option<PathBuf> {
    let value = text
        .lines()
        .find_map(|l| l.trim().strip_prefix("XDG_DESKTOP_DIR="))?
        .trim()
        .trim_matches('"');
    let path = match value.strip_prefix("$HOME") {
        Some(rest) => home.join(rest.trim_start_matches('/')),
        None => PathBuf::from(value),
    };
    (path.is_absolute() && path != home).then_some(path)
}

fn desktop_entry(program: &Path) -> String {
    format!(
        "[Desktop Entry]\nType=Application\nName=Renkatsu Studio\nGenericName=Visual novel studio\n\
         Comment=Create scenes, stories and games with anime characters\nExec=\"{}\"\nIcon=renkatsu\n\
         Terminal=false\nCategories=Graphics;3DGraphics;\nStartupWMClass=renkatsu\n",
        program.display()
    )
}

fn make_executable(file: &Path) -> Result<()> {
    std::fs::set_permissions(file, std::fs::Permissions::from_mode(0o755))?;
    Ok(())
}

/// Whether the desktop's animations are switched off.
pub fn calm() -> bool {
    let kde = folder("XDG_CONFIG_HOME")
        .or_else(|| Some(folder("HOME")?.join(".config")))
        .and_then(|dir| std::fs::read_to_string(dir.join("kdeglobals")).ok())
        .is_some_and(|text| {
            text.lines()
                .filter_map(|l| l.strip_prefix("AnimationDurationFactor="))
                .any(|v| v.trim().parse() == Ok(0.0))
        });
    let gnome = || {
        std::process::Command::new("gsettings")
            .args(["get", "org.gnome.desktop.interface", "enable-animations"])
            .output()
            .is_ok_and(|o| o.stdout.starts_with(b"false"))
    };
    kde || gnome()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::install::{tests::scratch, Staged};

    #[test]
    fn the_desktop_folder_comes_from_the_desktop_settings() {
        let home = Path::new("/home/someone");
        let text = "XDG_DESKTOP_DIR=\"$HOME/Schreibtisch\"\nXDG_DOCUMENTS_DIR=\"$HOME/Documents\"\n";
        assert_eq!(desktop_of(text, home), Some(home.join("Schreibtisch")));
        assert_eq!(desktop_of("XDG_DESKTOP_DIR=\"$HOME/\"", home), None);
        assert_eq!(desktop_of("", home), None);
    }

    #[test]
    fn an_installation_is_found_again_and_the_script_takes_it_away() {
        let root = scratch("linux");
        let system = System::under(&root, &root.join("data"), &root.join("Desktop"));
        assert_eq!(system.existing(), None);
        let app = root.join("It's here/Renkatsu");
        let staged = Staged::begin(&app).unwrap();
        for name in PROGRAMS.iter().chain(&["LICENSE"]) {
            std::fs::write(staged.folder().join(name), name).unwrap();
        }
        system.prepare(staged.folder(), &app).unwrap();
        icon::write(staged.folder(), 2).unwrap();
        std::fs::create_dir_all(system.icon.parent().unwrap()).unwrap();
        std::fs::write(&system.icon, "an earlier icon").unwrap();
        staged.place().unwrap();
        let both = Shortcuts {
            menu: true,
            desktop: true,
        };
        system.register(&app, both).unwrap();
        assert_eq!(system.existing(), Some(app.clone()));
        assert_eq!(system.shortcuts(), both);
        assert_eq!(icon::chosen(&app), Some(2));
        let shown = std::fs::read(&system.icon).unwrap();
        assert_eq!(shown, include_bytes!("../../assets/icons/renka-eye.png"));
        let entry = std::fs::read_to_string(&system.entry).unwrap();
        assert!(entry.contains(&format!("Exec=\"{}\"", app.join("renkatsu").display())));
        for name in PROGRAMS {
            assert_eq!(std::fs::read_link(system.bin.join(name)).unwrap(), app.join(name));
        }
        let menu = Shortcuts { desktop: false, ..both };
        system.register(&app, menu).unwrap();
        assert_eq!(system.shortcuts(), menu);

        std::fs::write(app.join("notes.txt"), "mine").unwrap();
        let run = std::process::Command::new("sh")
            .arg(app.join(UNINSTALL))
            .output()
            .unwrap();
        assert!(run.status.success());
        assert_eq!(std::fs::read_dir(&app).unwrap().count(), 1);
        // `exists` would also be false for a link left behind.
        assert!(PROGRAMS.iter().all(|n| system.bin.join(n).symlink_metadata().is_err()));
        assert!(!system.entry.exists() && !system.icon.exists());
        assert_eq!(system.existing(), None);
        let _ = std::fs::remove_dir_all(&root);
    }
}
