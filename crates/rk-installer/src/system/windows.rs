// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! ```text
//! %LOCALAPPDATA%\Programs\Renkatsu    the programs, unless chosen otherwise
//! Start menu\Renkatsu Studio.lnk
//! Desktop\Renkatsu Studio.lnk
//! HKCU\...\Uninstall\Renkatsu Studio  the list of installed apps
//! ```

use super::Shortcuts;
use anyhow::{Context, Result};
use std::path::{Path, PathBuf};
use windows::core::{Interface, HSTRING};
use windows::Win32::System::Com::{
    CoCreateInstance, CoInitializeEx, IPersistFile, CLSCTX_INPROC_SERVER, COINIT_APARTMENTTHREADED,
};
use windows::Win32::UI::Shell::{IShellLinkW, ShellLink};
use winreg::enums::{HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE};
use winreg::RegKey;

const NAME: &str = "Renkatsu Studio";
const APPS: &str = r"Software\Microsoft\Windows\CurrentVersion\Uninstall";
const FOLDERS: &str = r"Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders";
/// The setup Renkatsu had up to 0.4.3, by the name Inno Setup gave it.
const EARLIER: &str = r"Software\Microsoft\Windows\CurrentVersion\Uninstall\{6F2E7C1A-4B8D-4E2F-9A57-3C1D8B0E5A21}_is1";
const UNINSTALL: &str = "uninstall.exe";

pub struct System {
    app: PathBuf,
    menu: PathBuf,
    desktop: PathBuf,
}

fn earlier() -> Option<RegKey> {
    [HKEY_CURRENT_USER, HKEY_LOCAL_MACHINE]
        .into_iter()
        .find_map(|root| RegKey::predef(root).open_subkey(EARLIER).ok())
}

fn apps() -> RegKey {
    RegKey::predef(HKEY_CURRENT_USER)
}

impl System {
    pub fn user() -> Option<System> {
        let folders = RegKey::predef(HKEY_CURRENT_USER).open_subkey(FOLDERS).ok()?;
        let folder = |name: &str| folders.get_value::<String, _>(name).ok().map(PathBuf::from);
        let link = format!("{NAME}.lnk");
        Some(System {
            app: PathBuf::from(std::env::var_os("LOCALAPPDATA")?).join(r"Programs\Renkatsu"),
            menu: folder("Programs")?.join(&link),
            desktop: folder("Desktop")?.join(&link),
        })
    }

    pub fn default_folder(&self) -> PathBuf {
        self.app.clone()
    }

    pub fn existing(&self) -> Option<PathBuf> {
        let key = apps().open_subkey(format!(r"{APPS}\{NAME}")).ok()?;
        let app = PathBuf::from(key.get_value::<String, _>("InstallLocation").ok()?);
        crate::install::holds_renkatsu(&app).then_some(app)
    }

    pub fn shortcuts(&self) -> Shortcuts {
        Shortcuts {
            menu: self.menu.is_file(),
            desktop: self.desktop.is_file(),
        }
    }

    /// Removes an installation of the earlier setup. One made for all users
    /// asks for permission.
    pub fn take_over(&self) -> Result<()> {
        let Some(key) = earlier() else { return Ok(()) };
        let command: String = key.get_value("UninstallString")?;
        let program = command.trim_matches('"').to_owned();
        std::process::Command::new(&program)
            .args(["/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART"])
            .status()
            .with_context(|| format!("starting {program}"))?;
        // It goes on in a copy of itself.
        for _ in 0..240 {
            if earlier().is_none() {
                return Ok(());
            }
            std::thread::sleep(std::time::Duration::from_millis(250));
        }
        anyhow::bail!("the earlier version of Renkatsu Studio is still installed")
    }

    /// The uninstaller is this program without the files it carries.
    pub fn prepare(&self, staged: &Path, _app: &Path) -> Result<()> {
        let program = std::env::current_exe()?;
        rk_packages::payload::program_alone(&program, &staged.join(UNINSTALL))?;
        std::fs::write(
            staged.join("renkatsu.ico"),
            include_bytes!("../../../../packaging/windows/renkatsu.ico"),
        )?;
        Ok(())
    }

    pub fn register(&self, app: &Path, shortcuts: Shortcuts) -> Result<()> {
        for (wanted, file) in [(shortcuts.menu, &self.menu), (shortcuts.desktop, &self.desktop)] {
            if wanted {
                link(file, app).with_context(|| format!("writing {}", file.display()))?;
            } else {
                let _ = std::fs::remove_file(file);
            }
        }
        let (key, _) = apps().create_subkey(format!(r"{APPS}\{NAME}"))?;
        let uninstall = format!("\"{}\" --uninstall", app.join(UNINSTALL).display());
        for (name, value) in [
            ("DisplayName", NAME.to_owned()),
            ("DisplayVersion", env!("CARGO_PKG_VERSION").to_owned()),
            ("DisplayIcon", app.join("renkatsu.ico").display().to_string()),
            ("Publisher", "Renkatsu Development Team".to_owned()),
            ("InstallLocation", app.display().to_string()),
            ("URLInfoAbout", crate::REPOSITORY.to_owned()),
            ("QuietUninstallString", format!("{uninstall} --silent")),
            ("UninstallString", uninstall),
        ] {
            key.set_value(name, &value)?;
        }
        for name in ["NoModify", "NoRepair"] {
            key.set_value(name, &1u32)?;
        }
        key.set_value("EstimatedSize", &((size_of(app) / 1024) as u32))?;
        Ok(())
    }

    /// Takes the shortcuts and the entry in the list of apps away.
    pub fn unregister(&self) -> Result<()> {
        let _ = std::fs::remove_file(&self.menu);
        let _ = std::fs::remove_file(&self.desktop);
        apps().delete_subkey_all(format!(r"{APPS}\{NAME}"))?;
        Ok(())
    }
}

fn size_of(folder: &Path) -> u64 {
    std::fs::read_dir(folder)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| match e.metadata() {
            Ok(m) if m.is_dir() => size_of(&e.path()),
            Ok(m) => m.len(),
            Err(_) => 0,
        })
        .sum()
}

/// Writes a shortcut that starts the studio.
fn link(file: &Path, app: &Path) -> Result<()> {
    let text = |path: &Path| HSTRING::from(path.as_os_str());
    // SAFETY: plain COM calls on objects made here, with strings that live
    // through each call.
    unsafe {
        let _ = CoInitializeEx(None, COINIT_APARTMENTTHREADED);
        let link: IShellLinkW = CoCreateInstance(&ShellLink, None, CLSCTX_INPROC_SERVER)?;
        link.SetPath(&text(&app.join("renkatsu.exe")))?;
        link.SetWorkingDirectory(&text(app))?;
        link.SetIconLocation(&text(&app.join("renkatsu.ico")), 0)?;
        link.cast::<IPersistFile>()?.Save(&text(file), true)?;
    }
    Ok(())
}

/// A running program cannot delete itself: the uninstaller goes on as a
/// copy in the temporary folder. Gives whether this is that copy.
pub fn leave_folder(app: &Path, silent: bool) -> Result<bool> {
    let program = std::env::current_exe()?;
    if !program.starts_with(app) {
        return Ok(true);
    }
    let copy = std::env::temp_dir().join("renkatsu-uninstall.exe");
    std::fs::copy(&program, &copy)?;
    let mut command = std::process::Command::new(copy);
    command.arg("--uninstall").current_dir(std::env::temp_dir());
    if silent {
        command.arg("--silent");
    }
    command.spawn()?;
    Ok(false)
}

/// Whether Windows' animations are switched off.
pub fn calm() -> bool {
    RegKey::predef(HKEY_CURRENT_USER)
        .open_subkey(r"Control Panel\Desktop\WindowMetrics")
        .and_then(|k| k.get_value::<String, _>("MinAnimate"))
        .is_ok_and(|v| v == "0")
}
