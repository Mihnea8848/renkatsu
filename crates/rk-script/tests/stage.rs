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

/// A short line per stage: the scene, then each character.
fn brief(stage: &Stage) -> String {
    let mut out = format!("scene={}", stage.scene.as_deref().unwrap_or("-"));
    for c in &stage.characters {
        let face: Vec<String> = c.face.iter().map(|(k, v)| format!("{k}:{v}")).collect();
        out += &format!(
            " | {}[{}] face{{{}}} outfit={} pose={} card={}",
            c.tag,
            c.attributes.join(" "),
            face.join(","),
            c.outfit.map_or("-".into(), |o| o.to_string()),
            c.pose.as_deref().unwrap_or("-"),
            c.card.as_deref().unwrap_or("-"),
        );
    }
    out
}

const ACTORS: &str = r#"define s = Character("Sumire", image="sumire")
define a = Character("Aoi")
actor sumire:
    card "Characters/Sumire.png"
    expression happy = face(eyes=3, mouth=5)
    expression sad = face(eyes=7)
    outfit uniform = 1
    pose sit = "Sit"
"#;

fn run(body: &str, replies: &[Reply]) -> Result<Vec<String>, String> {
    let src = format!("{ACTORS}label start:\n{body}");
    let script = Script::load([("game/script.rks", src.as_str())], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let options = StoryOptions {
        scenes: ["great hall".to_string()].into(),
        ..Default::default()
    };
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), options);
    let mut replies = replies.iter().cloned();
    let mut out = Vec::new();
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { stage, interaction, .. } => {
                let what = match interaction {
                    rk_script::Interaction::Say { what, .. } => what,
                    i => format!("{i:?}"),
                };
                out.push(format!("{what} {}", brief(&stage)));
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Ended { .. } => break,
            Event::Failed { error, .. } => return Err(error.message),
            _ => {}
        }
    }
    Ok(out)
}

#[test]
fn scene_show_and_hide_change_the_stage() {
    let body = r#"    scene great hall
    show sumire happy uniform
    "One."
    show sumire sad
    "Two."
    show sumire -uniform sit
    "Three."
    hide sumire
    "Four."
    show sumire
    scene black
    "Five."
    scene expression "Scenes/Night/Roof.rkscene"
    "Six."
"#;
    let card = "card=Characters/Sumire.png";
    assert_eq!(
        run(body, &[]).unwrap(),
        [
            format!("One. scene=great hall | sumire[happy uniform] face{{eyes:3,mouth:5}} outfit=1 pose=- {card}"),
            format!("Two. scene=great hall | sumire[sad uniform] face{{eyes:7}} outfit=1 pose=- {card}"),
            format!("Three. scene=great hall | sumire[sad sit] face{{eyes:7}} outfit=- pose=Sit {card}"),
            "Four. scene=great hall".to_string(),
            // A 2D image closes the 3D scene and what was on stage.
            "Five. scene=-".to_string(),
            "Six. scene=Scenes/Night/Roof.rkscene".to_string(),
        ]
    );
}

#[test]
fn say_attributes_change_the_speaker() {
    let body = r#"    show sumire happy uniform
    s sad "One."
    s @ happy sit "Two."
    "Three."
    hide sumire
    s happy "Four."
    show sumire
    "Five."
"#;
    let card = "card=Characters/Sumire.png";
    assert_eq!(
        run(body, &[]).unwrap(),
        [
            format!("One. scene=- | sumire[sad uniform] face{{eyes:7}} outfit=1 pose=- {card}"),
            format!("Two. scene=- | sumire[happy uniform sit] face{{eyes:3,mouth:5}} outfit=1 pose=Sit {card}"),
            // `@` attributes last one line.
            format!("Three. scene=- | sumire[sad uniform] face{{eyes:7}} outfit=1 pose=- {card}"),
            // Off stage, the attributes wait for the next show.
            "Four. scene=-".to_string(),
            format!("Five. scene=- | sumire[happy] face{{eyes:3,mouth:5}} outfit=- pose=- {card}"),
        ]
    );
}

#[test]
fn show_rolls_back() {
    let body = "    show sumire happy\n    \"One.\"\n    show sumire sad\n    \"Two.\"\n";
    let out = run(body, &[Reply::Continue, Reply::Rollback]).unwrap();
    assert_eq!(out.len(), 4);
    assert_eq!(out[2], out[0]);
    assert!(out[2].contains("sumire[happy]"), "{}", out[2]);
}

#[test]
fn wrong_attributes_stop_the_story() {
    assert_eq!(
        run("    show sumire angry\n", &[]).unwrap_err(),
        "Exception: The actor sumire has no attribute 'angry'."
    );
    assert_eq!(
        run("    a happy \"Hi.\"\n", &[]).unwrap_err(),
        "Exception: Say has image attributes ('happy',), but there's no image tag associated with the speaking character."
    );
    assert_eq!(
        run("    show sumire as other\n", &[]).unwrap_err(),
        "Exception: The actor sumire can not be shown as other."
    );
}
