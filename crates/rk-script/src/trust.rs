// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! "Trust this project?": a project's Python runs only after the user
//! trusted the project.
//!
//! Python can not be sandboxed, so running a project's story is as safe
//! as running a program its author made. Reading, editing and checking a
//! project never runs Python ([`crate::Script`] only parses). Running it
//! does, so [`crate::Story::start`] and [`crate::Story::load`] take a
//! [`Trusted`], which comes from the [`TrustList`] once the user said yes,
//! or from [`Trusted::assume`] for content Renkatsu itself ships.

use std::collections::BTreeSet;
use std::io;
use std::path::{Path, PathBuf};

/// Proof that the user trusts a project, or that Renkatsu does.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Trusted {
    project: Option<PathBuf>,
}

impl Trusted {
    /// For content that is part of Renkatsu, and for tests: say why, so
    /// every use can be found and checked.
    pub fn assume(_why: &'static str) -> Trusted {
        Trusted { project: None }
    }

    /// The trusted project folder; None for [`Trusted::assume`].
    pub fn project(&self) -> Option<&Path> {
        self.project.as_deref()
    }
}

/// The project folders the user trusts, kept in a file outside every
/// project (the app's config folder), so a project can not trust itself.
#[derive(Debug)]
pub struct TrustList {
    file: PathBuf,
    projects: BTreeSet<String>,
}

impl TrustList {
    /// Reads the list from `file`. A missing file is an empty list; a file
    /// that can not be read as a list is an error, so trust is never lost
    /// or widened without notice.
    pub fn load(file: impl Into<PathBuf>) -> io::Result<TrustList> {
        let file = file.into();
        let projects = match std::fs::read(&file) {
            Ok(bytes) => serde_json::from_slice::<Vec<String>>(&bytes)
                .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, format!("{}: {e}", file.display())))?
                .into_iter()
                .collect(),
            Err(e) if e.kind() == io::ErrorKind::NotFound => BTreeSet::new(),
            Err(e) => return Err(e),
        };
        Ok(TrustList { file, projects })
    }

    /// The token for `project` if the user trusts it, else None: then ask.
    pub fn check(&self, project: &Path) -> Option<Trusted> {
        let key = key(project).ok()?;
        self.projects.contains(&key).then(|| Trusted {
            project: Some(PathBuf::from(key)),
        })
    }

    /// The user said yes: trusts `project` from now on, saves the list and
    /// returns the token.
    pub fn trust(&mut self, project: &Path) -> io::Result<Trusted> {
        let key = key(project)?;
        self.projects.insert(key.clone());
        self.save()?;
        Ok(Trusted {
            project: Some(PathBuf::from(key)),
        })
    }

    /// Stops trusting `project`, and saves the list.
    pub fn revoke(&mut self, project: &Path) -> io::Result<()> {
        if let Ok(key) = key(project) {
            if self.projects.remove(&key) {
                self.save()?;
            }
        }
        Ok(())
    }

    /// The trusted folders, for a settings page.
    pub fn projects(&self) -> impl Iterator<Item = &str> {
        self.projects.iter().map(String::as_str)
    }

    fn save(&self) -> io::Result<()> {
        if let Some(dir) = self.file.parent() {
            std::fs::create_dir_all(dir)?;
        }
        let list: Vec<&String> = self.projects.iter().collect();
        let text = serde_json::to_string_pretty(&list).map_err(io::Error::other)?;
        // Write next to it, then rename: a crash never leaves half a list.
        let tmp = self.file.with_extension("tmp");
        std::fs::write(&tmp, text + "\n")?;
        std::fs::rename(&tmp, &self.file)
    }
}

/// The folder's full path, with links resolved, so two ways to name one
/// folder are one entry. Errors if the folder does not exist.
fn key(project: &Path) -> io::Result<String> {
    let path = std::fs::canonicalize(project)?;
    if !path.is_dir() {
        return Err(io::Error::new(io::ErrorKind::InvalidInput, "a project is a folder"));
    }
    path.into_os_string()
        .into_string()
        .map_err(|_| io::Error::new(io::ErrorKind::InvalidInput, "the project's path is not valid Unicode"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn trust_is_kept_per_folder_and_saved() {
        let root = std::env::temp_dir().join(format!("rk-trust-test-{}", std::process::id()));
        let project = root.join("game");
        let other = root.join("other");
        std::fs::create_dir_all(&project).unwrap();
        std::fs::create_dir_all(&other).unwrap();
        let file = root.join("config").join("trusted-projects.json");

        let mut list = TrustList::load(&file).unwrap();
        assert!(list.check(&project).is_none());
        let token = list.trust(&project).unwrap();
        // Another way to name the same folder.
        assert_eq!(list.check(&project.join("..").join("game")), Some(token));
        assert!(list.check(&other).is_none());

        let mut again = TrustList::load(&file).unwrap();
        assert!(again.check(&project).is_some());
        again.revoke(&project).unwrap();
        assert!(TrustList::load(&file).unwrap().check(&project).is_none());

        std::fs::write(&file, "not json").unwrap();
        assert!(TrustList::load(&file).is_err());
        assert!(list.trust(&root.join("missing")).is_err());
        std::fs::remove_dir_all(&root).unwrap();
    }
}
