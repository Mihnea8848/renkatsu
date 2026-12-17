// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Reads real Ren'Py scripts: every `.rpy` file under the folder that
//! `RK_RENPY_DIR` names, such as the `renpy` folder of a Ren'Py game or
//! SDK. None may give an error, with Ren'Py's statements alone or with
//! Renkatsu's added, and together they make one project with no label
//! or id defined twice and no jump to a missing label. Skips when the
//! variable is not set, as in CI.

use std::path::{Path, PathBuf};

use rk_script::{parse_file, Ast, Registry, ScriptFile};

fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
    walk_ext(dir, "rpy", out);
}

fn walk_ext(dir: &Path, ext: &str, out: &mut Vec<PathBuf>) {
    let Ok(rd) = std::fs::read_dir(dir) else { return };
    for e in rd.flatten() {
        let p = e.path();
        if p.is_dir() {
            walk_ext(&p, ext, out);
        } else if p.extension().is_some_and(|e| e == ext) {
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

#[test]
fn ren_py_scripts_load_as_one_project() {
    let Some(dir) = std::env::var_os("RK_RENPY_DIR") else {
        eprintln!("RK_RENPY_DIR is not set, skipping");
        return;
    };
    // With Ren'Py's modules (.rpym) that hold labels the scripts call.
    // The ones in `_layout` are alternatives to each other: a game loads
    // one, and loading all of them rightly defines labels twice.
    let mut paths = Vec::new();
    walk(Path::new(&dir), &mut paths);
    let mut modules = Vec::new();
    walk_ext(Path::new(&dir), "rpym", &mut modules);
    paths.extend(
        modules
            .into_iter()
            .filter(|p| !p.components().any(|c| c.as_os_str() == "_layout")),
    );
    let files: Vec<(String, String)> = paths
        .iter()
        .map(|p| (p.to_string_lossy().into_owned(), std::fs::read_to_string(p).unwrap()))
        .collect();
    let script = rk_script::Script::load(files, &Registry::renpy());
    let errors: Vec<String> = script.diagnostics.iter().map(|d| d.to_string()).collect();
    assert!(errors.is_empty(), "{}", errors.join("\n"));
    let lint: Vec<String> = script.lint().iter().map(|d| d.to_string()).collect();
    // The one report: a call to a label a game may add, which Ren'Py
    // guards with `if renpy.has_label("hide_windows")`.
    assert_eq!(lint.len(), 1, "{}", lint.join("\n"));
    assert!(lint[0].ends_with("The call is to nonexistent label 'hide_windows'."));
    eprintln!("{} files, {} labels", script.files.len(), script.label_names().count());
}
