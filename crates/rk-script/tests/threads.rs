// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Stories that start at the same moment in a process where Python was not
//! used yet. Alone in this file, so that nothing starts it before.

use std::sync::{Arc, Barrier};

use pyo3::types::PyAnyMethods;
use pyo3::Python;
use rk_script::{Event, Registry, Reply, Script, Story, StoryOptions, Trusted};

const STORY: &str = "default bag = [1]\nlabel start:\n    $ bag.append(2)\n    \"[bag]\"\n    \"Done.\"\n    return\n";

fn play() -> Vec<String> {
    let script = Script::load([("a.rks", STORY)], &Registry::renkatsu());
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
    let mut told = Vec::new();
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { .. } => {
                told.push("line".to_owned());
                story.reply(Reply::Continue);
            }
            Event::Failed { error, .. } => told.push(error.traceback),
            _ => {}
        }
    }
    told
}

#[test]
fn stories_can_start_at_the_same_moment() {
    // Python goes from one thread to another all the time, as it does by
    // chance on a slow computer.
    rk_script::py::start().unwrap();
    Python::attach(|py| {
        py.import("sys")
            .and_then(|sys| sys.call_method1("setswitchinterval", (1e-6,)))
            .unwrap();
    });
    let together = Barrier::new(8);
    std::thread::scope(|s| {
        let all: Vec<_> = (0..8)
            .map(|_| {
                s.spawn(|| {
                    together.wait();
                    play()
                })
            })
            .collect();
        for story in all {
            assert_eq!(story.join().unwrap(), ["line", "line"]);
        }
    });
}
