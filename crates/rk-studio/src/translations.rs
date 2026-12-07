// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The English of the game's voice lines from the install's translation
//! files (`rk_chara::translations`), read once on a thread of its own the
//! first time a list needs it.

use crate::state::State;
use rk_chara::translations::Translations;
use std::sync::{Arc, OnceLock};

/// The table, while it is read and once it is.
#[derive(Default)]
pub struct Job {
    slot: Arc<OnceLock<Arc<Translations>>>,
    started: bool,
}

impl Job {
    /// The table, once read.
    pub fn get(&self) -> Option<Arc<Translations>> {
        self.slot.get().cloned()
    }

    /// Whether it is being read still.
    pub fn pending(&self) -> bool {
        self.started && self.slot.get().is_none()
    }
}

/// Starts reading the table when it was not: on a thread, at once in a
/// scripted run.
pub fn ensure(st: &mut State) {
    if st.translations.started {
        return;
    }
    let Ok(game) = st.games.shared(&st.project.mods_dir()) else {
        return;
    };
    st.translations.started = true;
    let dir = game.assets.index.game_dir.clone();
    let slot = st.translations.slot.clone();
    if st.scripted {
        let _ = slot.set(Arc::new(Translations::load(&dir)));
        return;
    }
    let spawned = std::thread::Builder::new().name("translations".into()).spawn({
        let slot = slot.clone();
        move || {
            let _ = slot.set(Arc::new(Translations::load(&dir)));
        }
    });
    if spawned.is_err() {
        let _ = slot.set(Arc::new(Translations::default()));
    }
}
