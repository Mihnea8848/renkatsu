// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Finds the Python that tools/python/fetch.sh unpacked, and makes the
//! crate's tests and examples find its library when they run.

use std::env;
use std::path::{Path, PathBuf};

fn main() {
    // PyO3 links the Python this file describes; tools/python/fetch.sh
    // writes it, with the Python's folder in HOME beside it.
    println!("cargo:rerun-if-env-changed=PYO3_CONFIG_FILE");
    let Some(config) = env::var_os("PYO3_CONFIG_FILE") else {
        panic!(
            "The story scripts need the Python that tools/python/fetch.sh downloads, \
             with PYO3_CONFIG_FILE set as it says. Without it PyO3 would link \
             whatever Python is installed."
        );
    };
    let home_file = Path::new(&config).with_file_name("HOME");
    println!("cargo:rerun-if-changed={}", home_file.display());
    let home = std::fs::read_to_string(&home_file)
        .unwrap_or_else(|e| panic!("{}: {e}. Run tools/python/fetch.sh.", home_file.display()));
    let home = home.trim();
    // Where the Python standard library is, for builds run in place.
    println!("cargo:rustc-env=RK_PYTHON_HOME={home}");
    // For the build scripts of programs that link this crate: link
    // arguments given here reach only this crate's own tests.
    println!("cargo:home={home}");

    match env::var("CARGO_CFG_TARGET_OS").unwrap().as_str() {
        "linux" => println!("cargo:rustc-link-arg=-Wl,-rpath,{home}/lib"),
        "windows" => {
            // Windows looks for DLLs next to the program: copy them to
            // where the tests and examples are built.
            let out = PathBuf::from(env::var("OUT_DIR").unwrap());
            let profile = out.ancestors().nth(3).unwrap();
            for dir in [profile.to_path_buf(), profile.join("deps"), profile.join("examples")] {
                std::fs::create_dir_all(&dir).unwrap();
                for dll in ["python3.dll", "python312.dll"] {
                    copy_if_changed(&Path::new(home).join(dll), &dir.join(dll));
                }
            }
        }
        _ => {}
    }
}

fn copy_if_changed(from: &Path, to: &Path) {
    let same = std::fs::metadata(to)
        .ok()
        .zip(std::fs::metadata(from).ok())
        .is_some_and(|(a, b)| a.len() == b.len());
    if !same {
        std::fs::copy(from, to).unwrap_or_else(|e| panic!("copying {}: {e}", from.display()));
    }
}
