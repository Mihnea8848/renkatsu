// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The link a story in another process talks over.

use std::sync::Arc;

use rk_script::remote::{project_sources, serve};
use rk_script::{Event, Interaction, Message, Registry, Script, Story, StoryOptions, Trusted};

fn messages(output: &[u8]) -> Vec<Message> {
    String::from_utf8_lossy(output)
        .lines()
        .map(|line| serde_json::from_str(line).unwrap())
        .collect()
}

#[test]
fn serve_sends_events_and_reads_a_reply_after_each_wait() {
    let script = Script::load(
        [(
            "s.rks",
            "actor c:\n    card \"c.png\"\nlabel start:\n    scene room\n    show c\n    \"Hi.\"\n    menu:\n        \"A\":\n            \"Took A.\"\n        \"B\":\n            \"Took B.\"\n",
        )],
        &Registry::renkatsu(),
    );
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let options = StoryOptions {
        scenes: ["room".to_string()].into(),
        ..Default::default()
    };
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), options);
    let replies = "\"Continue\"\n{\"Choose\":1}\n\"Save\"\n\"Continue\"\n";
    let mut output = Vec::new();
    serve(&story, replies.as_bytes(), &mut output).unwrap();
    let got = messages(&output);
    let says: Vec<String> = got
        .iter()
        .filter_map(|m| match m {
            Message::Event(Event::Interact {
                interaction: Interaction::Say { what, .. },
                ..
            }) => Some(what.clone()),
            _ => None,
        })
        .collect();
    // A save waits for the next reply in the same place.
    assert_eq!(says, ["Hi.", "Took B."]);
    // The stage comes whole through the link.
    let Message::Event(Event::Interact { stage, .. }) = &got[0] else {
        panic!("{:?}", got[0])
    };
    assert_eq!(
        (stage.scene.as_deref(), stage.characters[0].tag.as_str()),
        (Some("room"), "c")
    );
    assert!(got
        .iter()
        .any(|m| matches!(m, Message::Event(Event::Saved(Ok(bytes))) if !bytes.is_empty())));
    assert!(matches!(got.last(), Some(Message::Event(Event::Ended { .. }))));
}

#[test]
fn a_closed_link_stops_the_story() {
    let script = Script::load(
        [("s.rks", "label start:\n    \"One.\"\n    \"Two.\"\n")],
        &Registry::renkatsu(),
    );
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
    let mut output = Vec::new();
    serve(&story, &b""[..], &mut output).unwrap();
    assert_eq!(messages(&output).len(), 1);
}

#[test]
fn a_projects_story_is_every_rks_file_under_story() {
    let root = std::env::temp_dir().join(format!("rk-script-sources-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&root);
    std::fs::create_dir_all(root.join("Story/b")).unwrap();
    std::fs::write(root.join("Story/b/two.rks"), "2").unwrap();
    std::fs::write(root.join("Story/one.rks"), "1").unwrap();
    std::fs::write(root.join("Story/notes.txt"), "x").unwrap();
    let names: Vec<String> = project_sources(&root).unwrap().into_iter().map(|(n, _)| n).collect();
    assert_eq!(names, ["Story/b/two.rks", "Story/one.rks"]);
    assert!(project_sources(&root.join("none")).unwrap().is_empty());
}

#[test]
fn a_scene_is_played_from_the_label_that_opens_it_soonest() {
    let script = Script::load(
        [(
            "s.rks",
            "label start:\n    scene room\n    \"Hi.\"\n    scene great hall\n    \"Hall.\"\nlabel hall:\n    if True:\n        scene great hall\n    \"Hall again.\"\n",
        )],
        &Registry::renkatsu(),
    );
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    assert_eq!(script.label_showing("room"), Some("start"));
    assert_eq!(script.label_showing("great hall"), Some("hall"));
    assert_eq!(script.label_showing("garden"), None);
}
