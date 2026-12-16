// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Reading a project never runs its Python. This file has one test, so no
//! other test starts Python in its process first.

use std::sync::Arc;

use rk_script::{py, Event, Registry, Reply, Script, Story, StoryOptions, Trusted};

#[test]
fn reading_a_project_runs_no_python_and_running_it_does() {
    let marker =
        std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("rk-trust-marker-{}", std::process::id()));
    let _ = std::fs::remove_file(&marker);
    let path = marker.to_str().unwrap().replace('\\', "/");
    let text = format!(
        "init python:\n    open({path:?}, 'w').write('init')\ndefine e = Character(open({path:?}, 'a').write('define'))\nlabel start:\n    $ open({path:?}, 'a').write('start')\n    \"Hi.\"\n"
    );

    // Reading, indexing and checking the project.
    let script = Script::load([("game/script.rks", text.as_str())], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    assert!(script.lint().is_empty());
    assert!(script.has_label("start"));
    assert!(!py::is_started(), "reading a project started Python");
    assert!(!marker.exists(), "reading a project ran its Python");

    // Running it, trusted, does run it: the check above can fail.
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
    assert!(matches!(story.next_event(), Some(Event::Interact { .. })));
    story.reply(Reply::Stop);
    drop(story);
    assert_eq!(std::fs::read_to_string(&marker).unwrap(), "initdefinestart");
    std::fs::remove_file(&marker).unwrap();
}
