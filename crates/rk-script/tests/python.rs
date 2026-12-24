// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Script code in the embedded Python.

use rk_script::ast::NodeKind;
use rk_script::{PyRuntime, Registry, Script};

const A: &str = r#"init python:
    def double(x):
        return x * 2

    def broken():
        return missing_name
init python in mystore:
    value = "kept apart"
label start:
    $ points = double(21)
    if points == 42 and mystore.value:
        "Right."
    python hide:
        hidden = 1
    python:
        a = 1

        b = a +
    if not_defined:
        pass
"#;

const B: &str = "label other:\n    $ x = 1\n    $ x = broken()\n";

/// The one node of the line `text` that `pick` accepts.
fn node<'a, T>(script: &'a Script, text: &str, pick: impl Fn(&'a NodeKind) -> Option<T>) -> T {
    let mut found: Vec<T> = script
        .ast
        .nodes
        .iter()
        .filter(|n| &*n.loc.text == text)
        .filter_map(|n| pick(&n.kind))
        .collect();
    assert_eq!(found.len(), 1, "{text}");
    found.pop().unwrap()
}

/// Runs the Python statement on the line `text`.
fn run(rt: &PyRuntime, script: &Script, text: &str) -> Result<(), rk_script::PyFailure> {
    let (code, hide, store) = node(script, text, |k| match k {
        NodeKind::Python { code, hide, store } => Some((code, *hide, store)),
        _ => None,
    });
    rt.exec(code, hide, store).map_err(|e| e.into_failure().unwrap())
}

/// Evaluates the first condition of the if statement on the line `text`.
fn condition(rt: &PyRuntime, script: &Script, text: &str) -> Result<bool, rk_script::PyFailure> {
    let expr = node(script, text, |k| match k {
        NodeKind::If { entries } => entries[0].0.as_ref(),
        _ => None,
    });
    rt.eval_bool(expr).map_err(|e| e.into_failure().unwrap())
}

fn load() -> (PyRuntime, Script) {
    let script = Script::load([("game/a.rks", A), ("game/b.rks", B)], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let rt = PyRuntime::new().unwrap();
    run(&rt, &script, "init python:").unwrap();
    run(&rt, &script, "init python in mystore:").unwrap();
    (rt, script)
}

#[test]
fn python_is_the_pinned_one_and_isolated() {
    let rt = PyRuntime::new().unwrap();
    assert_eq!(rt.repr("__import__('sys').version_info[:2]"), "(3, 12)");
    assert_eq!(rt.repr("__import__('sys').version_info >= (3, 12, 8)"), "True");
    assert_eq!(rt.repr("__import__('sys').flags.isolated"), "1");
    // The standard library loads, C modules included.
    assert_eq!(rt.repr("__import__('json').dumps([1])"), "'[1]'");
    assert_eq!(
        rt.repr("__import__('hashlib').sha256(b'').hexdigest()[:8]"),
        "'e3b0c442'"
    );
    assert_eq!(rt.repr("len(__import__('pickle').dumps(1)) > 0"), "True");
}

#[test]
fn statements_run_in_the_store() {
    let (rt, s) = load();
    run(&rt, &s, "$ points = double(21)").unwrap();
    assert_eq!(rt.repr("points"), "42");
    assert!(condition(&rt, &s, "if points == 42 and mystore.value:").unwrap());
    // `python hide` keeps its names to itself.
    run(&rt, &s, "python hide:").unwrap();
    assert_eq!(rt.repr("hidden"), "NameError: name 'hidden' is not defined");
    // A named store is apart from the main one.
    assert_eq!(rt.repr("mystore.value"), "'kept apart'");
    assert_eq!(rt.repr("value"), "NameError: name 'value' is not defined");
    // Stores of two runtimes are apart.
    let other = PyRuntime::new().unwrap();
    assert_eq!(other.repr("points"), "NameError: name 'points' is not defined");
    assert_eq!(rt.repr("points"), "42");
}

#[test]
fn errors_name_the_script_line() {
    let (rt, s) = load();
    // In a function from another file: the line in that function.
    let e = run(&rt, &s, "$ x = broken()").unwrap_err();
    assert_eq!((e.file.as_str(), e.line), ("game/a.rks", 6), "{e}");
    assert_eq!(e.message, "NameError: name 'missing_name' is not defined");
    assert!(e.traceback.contains("File \"game/b.rks\", line 3"), "{}", e.traceback);
    assert!(
        e.traceback.contains("File \"game/a.rks\", line 6, in broken"),
        "{}",
        e.traceback
    );
    // A syntax error on the fourth line of a python block.
    let e = run(&rt, &s, "python:").unwrap_err();
    assert_eq!((e.file.as_str(), e.line), ("game/a.rks", 18), "{e}");
    assert!(e.message.starts_with("SyntaxError: "), "{e}");
    // In a condition.
    let e = condition(&rt, &s, "if not_defined:").unwrap_err();
    assert_eq!(
        e.to_string(),
        "File \"game/a.rks\", line 19: NameError: name 'not_defined' is not defined"
    );
}

#[test]
fn expressions_may_span_lines() {
    let (rt, _script) = load();
    let expr = |text: &str| rk_script::PyExpr {
        text: text.into(),
        file: "game/a.rks".into(),
        line: 1,
        span: Default::default(),
    };
    // As Ren'Py's quote_eval: line ends outside strings join the lines,
    // and a triple-quoted string keeps its newline.
    assert!(rt
        .eval_bool(&expr("1 +\n2 == 3"))
        .map_err(|e| e.into_failure().unwrap())
        .unwrap());
    assert!(rt
        .eval_bool(&expr("'''a\nb''' == 'a' + chr(10) + 'b'"))
        .map_err(|e| e.into_failure().unwrap())
        .unwrap());
}

/// Python shares parts of its syntax trees between all the code it reads.
#[test]
fn an_error_in_a_method_call_tells_its_line_after_other_code() {
    let far = format!("label start:\n{}    $ x = len(str(4))\n", "    pass\n".repeat(60));
    let near = "label other:\n    $ x = 'a'.nothing(1)\n";
    let script = Script::load(
        [("game/a.rks", far.as_str()), ("game/b.rks", near)],
        &Registry::renkatsu(),
    );
    let rt = PyRuntime::new().unwrap();
    run(&rt, &script, "$ x = len(str(4))").unwrap();
    let error = run(&rt, &script, "$ x = 'a'.nothing(1)").unwrap_err();
    assert_eq!((error.file.as_str(), error.line), ("game/b.rks", 2));
}
