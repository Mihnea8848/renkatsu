// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Memory that was freed goes back to the system. Glibc keeps it: after a
//! few scenes that was more than all that is in use. Windows returns large
//! blocks by itself.

#[cfg(all(target_os = "linux", target_env = "gnu"))]
mod glibc {
    use std::ffi::c_int;

    extern "C" {
        fn mallopt(what: c_int, value: c_int) -> c_int;
        fn malloc_trim(pad: usize) -> c_int;
    }

    /// `M_MMAP_THRESHOLD` and `M_TRIM_THRESHOLD` of malloc.h.
    const MAP_FROM: c_int = -3;
    const TRIM_FROM: c_int = -1;

    pub fn set_up() {
        // SAFETY: both only set a number, before other threads run.
        unsafe {
            mallopt(MAP_FROM, 1 << 20);
            // The first alone would make it trim after every frame.
            mallopt(TRIM_FROM, 64 << 20);
        }
    }

    pub fn give_back() {
        // It takes a while, and other threads go on meanwhile.
        // SAFETY: it may be called at any time, from any thread.
        std::thread::spawn(|| unsafe { malloc_trim(0) });
    }
}

#[cfg(not(all(target_os = "linux", target_env = "gnu")))]
mod glibc {
    pub fn set_up() {}
    pub fn give_back() {}
}

pub use glibc::{give_back, set_up};
