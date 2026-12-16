// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Reads real Ren'Py scripts: every `.rpy` file under the folder that
//! `RK_RENPY_DIR` names, such as the `renpy` folder of a Ren'Py game or
//! SDK. None may give an error, with Ren'Py's statements alone or with
//! Renkatsu's added. Skips when the variable is not set, as in CI.

use std::path::{Path, PathBuf};

use rk_script::{parse_file, Ast, Registry, ScriptFile};

fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(rd) = std::fs::read_dir(dir) else { return };
    for e in rd.flatten() {
        let p = e.path();
        if p.is_dir() {
            walk(&p, out);
        } else if p.extension().is_some_and(|e| e == "rpy") {
            out.push(p);
        }
    }
}

#[test]
fn ren_py_scripts_read_without_errors() {
    let Some(dir) = std::env::var_os("RK_RENPY_DIR") else {
        eprintln!("RK_RENPY_DIR is not set, skipping");
        return;
    };
    let mut files = Vec::new();
    walk(Path::new(&dir), &mut files);
    files.sort();
    assert!(!files.is_empty(), "no .rpy files under {dir:?}");
    let mut errors = Vec::new();
    let mut lines = 0;
    let mut nodes = 0;
    let renpy = Registry::renpy();
    let renkatsu = Registry::renkatsu();
    for f in &files {
        let source = std::fs::read_to_string(f).unwrap();
        let file = ScriptFile::read(&f.to_string_lossy(), &source);
        fn count(l: &[rk_script::Line]) -> usize {
            l.iter().map(|l| 1 + count(&l.block)).sum()
        }
        lines += count(&file.lines);
        for registry in [&renpy, &renkatsu] {
            let mut ast = Ast::default();
            let parsed = parse_file(&mut ast, registry, &file);
            errors.extend(parsed.diagnostics.iter().map(|d| d.to_string()));
            nodes = ast.nodes.len();
        }
    }
    eprintln!(
        "{} files, {lines} logical lines, {nodes} nodes in the last",
        files.len()
    );
    assert!(errors.is_empty(), "{} errors:\n{}", errors.len(), errors.join("\n"));
}
