// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The stage rolls back and saves with the story, and the host gets it
//! whole after a rollback or a load.

use std::collections::BTreeMap;
use std::sync::Arc;

use rk_script::stage::{Animation, Clothing, Light, OnStage, Prop, TimelinePlay};
use rk_script::{Event, Registry, Reply, Script, Stage, Story, StoryOptions, Trusted};

const STORY: &str = r#"label start:
    $ _stage.scene = "kitchen"
    $ sumire = _stage.character("sumire")
    $ sumire.attributes = ("happy",)
    $ sumire.clothes["top"] = "half"
    "One."
    $ _stage.scene = "garden"
    $ sumire.pose = "Sit"
    $ sumire.animation = ("Wave", True)
    $ sumire.face["blush"] = 0.5
    $ sumire.look = "camera"
    $ _stage.shot = "Cam B"
    $ _stage.lights["Lamp"] = (False, (("power", 2),))
    $ _stage.doors["Hall door"] = 1
    $ _stage.props["Vase"] = (False, None)
    $ _stage.map_time = "evening"
    $ _stage.timeline = ("enter", False, True)
    "Two."
"#;

fn script() -> Arc<Script> {
    let script = Script::load([("game/script.rks", STORY)], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    Arc::new(script)
}

/// Answers with `replies`, then Continue; gives the stage of each
/// interaction and the saves made.
fn drive(story: Story, replies: &[Reply]) -> (Vec<Stage>, Vec<Vec<u8>>) {
    let mut replies = replies.iter().cloned();
    let (mut stages, mut saves) = (Vec::new(), Vec::new());
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { stage, .. } => {
                stages.push(*stage);
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Saved(save) => {
                saves.push(save.unwrap());
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::RolledBack | Event::Loaded { .. } => {}
            Event::Ended { .. } => break,
            Event::Failed { error, .. } => panic!("{error}"),
        }
    }
    (stages, saves)
}

fn at_one() -> Stage {
    Stage {
        scene: Some("kitchen".into()),
        characters: vec![OnStage {
            tag: "sumire".into(),
            attributes: vec!["happy".into()],
            clothes: BTreeMap::from([("top".into(), Clothing::Half)]),
            ..Default::default()
        }],
        ..Default::default()
    }
}

fn at_two() -> Stage {
    let mut stage = at_one();
    stage.scene = Some("garden".into());
    let sumire = &mut stage.characters[0];
    sumire.pose = Some("Sit".into());
    sumire.animation = Some(Animation {
        name: "Wave".into(),
        looping: true,
    });
    sumire.face = BTreeMap::from([("blush".into(), 0.5)]);
    sumire.look = Some("camera".into());
    stage.shot = Some("Cam B".into());
    stage.lights = BTreeMap::from([(
        "Lamp".into(),
        Light {
            on: false,
            values: BTreeMap::from([("power".into(), 2.0)]),
        },
    )]);
    stage.doors = BTreeMap::from([("Hall door".into(), 1.0)]);
    stage.props = BTreeMap::from([("Vase".into(), Prop { shown: false, at: None })]);
    stage.map_time = Some("evening".into());
    stage.timeline = Some(TimelinePlay {
        section: "enter".into(),
        looping: false,
        playing: true,
    });
    stage
}

#[test]
fn the_stage_rolls_back_with_the_story() {
    let story = Story::start(script(), &Trusted::assume("tests"), StoryOptions::default());
    let (stages, _) = drive(story, &[Reply::Continue, Reply::Rollback]);
    // Back at "One.": what was set after it is gone, nested changes too.
    assert_eq!(stages, [at_one(), at_two(), at_one(), at_two()]);
}

#[test]
fn the_stage_saves_and_loads_with_the_story() {
    let story = Story::start(script(), &Trusted::assume("tests"), StoryOptions::default());
    let (_, saves) = drive(story, &[Reply::Continue, Reply::Save, Reply::Stop]);
    let story = Story::load(script(), &saves[0], &Trusted::assume("tests"), StoryOptions::default()).unwrap();
    let (stages, _) = drive(story, &[Reply::Rollback]);
    // Loaded at "Two." with the whole stage, then rolled back to "One.".
    assert_eq!(stages, [at_two(), at_one(), at_two()]);
}
