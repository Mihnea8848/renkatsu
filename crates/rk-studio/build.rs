// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Lets the program find Python's library when it starts: in the python
//! folder beside it, as a release ships it, or in the folder it was built
//! against; its tests use the latter. Windows finds the DLLs beside the
//! program instead.

fn main() {
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("linux") {
        println!("cargo:rustc-link-arg=-Wl,-rpath,$ORIGIN/python/lib");
        if let Ok(home) = std::env::var("DEP_RK_PYTHON_HOME") {
            println!("cargo:rustc-link-arg=-Wl,-rpath,{home}/lib");
        }
    }
}
