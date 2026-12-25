// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! How each system learns of an installed program: its menu, its desktop
//! and, on Windows, its list of installed apps. Everything is for the user
//! who runs the installer.

#[cfg(windows)]
mod windows;
#[cfg(windows)]
pub use windows::{calm, leave_folder, System};

#[cfg(not(windows))]
mod linux;
#[cfg(not(windows))]
pub use linux::{calm, System};

/// Where Renkatsu Studio can be started from.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Shortcuts {
    pub menu: bool,
    pub desktop: bool,
}
