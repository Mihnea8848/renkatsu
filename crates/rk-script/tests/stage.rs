// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The stage rolls back and saves with the story, and the host gets it
//! whole after a rollback or a load.

use std::collections::BTreeMap;
use std::sync::Arc;

use rk_script::stage::{Animation, Clothing, Light, Look, MapTime, OnStage, Prop, Shot, TimelinePlay};
use rk_script::{Event, Registry, Reply, Script, Stage, Story, StoryOptions, Trusted};

const STORY: &str = r#"label start:
    $ _stage.scene = "kitchen"
    $ sumire = _stage.character("sumire")
    $ sumire.attributes = ("happy",)
    $ sumire.clothes["top"] = "half"
    "One."
    $ _stage.scene = "garden"
    $ sumire.pose = "Sit"
    $ sumire.animation = ("Wave", True, 1.0)
    $ sumire.face["blush"] = 0.5
    $ sumire.look = ("camera", True, True)
    $ _stage.shot = ("Cam B", None, False)
    $ _stage.lights["Lamp"] = (False, 2.0, None)
    $ _stage.doors["Hall door"] = True
    $ _stage.props["Vase"] = (False, None)
    $ _stage.map_time = "evening"
    $ _stage.timeline = ("enter", None, False, True)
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
            Event::RolledBack | Event::Loaded { .. } | Event::Picture { .. } | Event::Load { .. } | Event::Frame(_) => {
            }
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
        speed: 1.0,
    });
    sumire.face = BTreeMap::from([("blush".into(), 0.5)]);
    sumire.look = Some(Look {
        at: "camera".into(),
        eyes: true,
        neck: true,
    });
    stage.shot = Some(Shot {
        camera: Some("Cam B".into()),
        ..Default::default()
    });
    stage.lights = BTreeMap::from([(
        "Lamp".into(),
        Light {
            on: Some(false),
            intensity: Some(2.0),
            color: None,
        },
    )]);
    stage.doors = BTreeMap::from([("Hall door".into(), true)]);
    stage.props = BTreeMap::from([("Vase".into(), Prop { shown: false, at: None })]);
    stage.map_time = Some(MapTime::Evening);
    stage.timeline = Some(TimelinePlay {
        section: "enter".into(),
        to: None,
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

/// The stage at the story's last line.
fn last_stage(body: &str) -> Result<Stage, String> {
    let src = format!("{ACTORS}label start:\n{body}    \"End.\"\n");
    let script = Script::load([("game/script.rks", src.as_str())], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
    let mut last = None;
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { stage, .. } => {
                last = Some(*stage);
                story.reply(Reply::Continue);
            }
            Event::Ended { .. } => break,
            Event::Failed { error, .. } => return Err(error.message),
            _ => {}
        }
    }
    Ok(last.unwrap())
}

#[test]
fn character_statements_change_the_stage() {
    let body = r#"    show sumire happy
    clothes sumire all half
    clothes sumire top off
    pose sumire "Stand" blend 0.3
    animate sumire "Wave" loop speed 2
    face sumire blush 0.5 eyes 4
    look sumire at camera eyes
"#;
    let stage = last_stage(body).unwrap();
    let s = &stage.characters[0];
    let mut clothes: BTreeMap<String, Clothing> = rk_script::renkatsu::CLOTHING_SLOTS
        .iter()
        .map(|slot| (slot.to_string(), Clothing::Half))
        .collect();
    clothes.insert("top".into(), Clothing::Off);
    assert_eq!(s.clothes, clothes);
    assert_eq!(s.pose.as_deref(), Some("Stand"));
    assert_eq!(
        s.animation,
        Some(Animation {
            name: "Wave".into(),
            looping: true,
            speed: 2.0
        })
    );
    // Over the expression's values.
    assert_eq!(
        s.face,
        BTreeMap::from([("blush".into(), 0.5), ("eyes".into(), 4.0), ("mouth".into(), 5.0)])
    );
    assert_eq!(
        s.look,
        Some(Look {
            at: "camera".into(),
            eyes: true,
            neck: false
        })
    );

    let body = "    show sumire\n    animate sumire \"Wave\"\n    animate sumire stop\n    look sumire at camera\n    look sumire away\n    $ who = \"aoi\"\n    pose sumire who.title()\n";
    let stage = last_stage(body).unwrap();
    let s = &stage.characters[0];
    assert_eq!((&s.animation, &s.look, s.pose.as_deref()), (&None, &None, Some("Aoi")));
}

#[test]
fn character_statements_check_their_values() {
    let cases = [
        (
            "    clothes sumire top off\n",
            "Exception: sumire is not on stage. Show it first.",
        ),
        (
            "    show sumire\n    pose sumire 3\n",
            "TypeError: a pose is given by its name, not 3.",
        ),
        (
            "    show sumire\n    animate sumire \"Wave\" speed \"fast\"\n",
            "TypeError: speed takes a number, not 'fast'.",
        ),
        (
            "    show sumire\n    face sumire blush \"red\"\n",
            "TypeError: face() takes numbers, not 'red' for blush.",
        ),
    ];
    for (body, want) in cases {
        assert_eq!(last_stage(body).unwrap_err(), want, "{body}");
    }
}

#[test]
fn commands_carry_the_values_to_blend_by() {
    let src = format!(
        "{ACTORS}label start:\n    show sumire\n    $ t = 0.25\n    pose sumire \"Sit\" blend t * 2\n    \"End.\"\n"
    );
    let script = Script::load([("game/script.rks", src.as_str())], &Registry::renkatsu());
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
    let Some(Event::Interact { commands, .. }) = story.next_event() else {
        panic!()
    };
    let values: Vec<String> = commands
        .iter()
        .map(|c| match c {
            rk_script::Command::Statement { name, values, .. } => format!("{name} {values}"),
            c => format!("{c:?}"),
        })
        .collect();
    assert_eq!(
        values,
        [
            r#"show {"at":null,"attributes":[],"tag":"sumire"}"#,
            r#"pose {"blend":0.5,"pose":"Sit","tag":"sumire"}"#
        ]
    );
    story.reply(Reply::Stop);
}

#[test]
fn world_statements_change_the_stage() {
    let body = r##"    shot "Cam A" fov 35
    shot free
    light "Key" intensity 0.5 color "#ff8000" over 1.0
    light "Key" off
    light group "Room" on color (0, 0.5, 1)
    door "Hall door" open
    door "Back door" close now
    prop "Chair" hide
    prop "Vase" move "Table" over 1.0
    map time night
"##;
    let stage = last_stage(body).unwrap();
    assert_eq!(
        stage.shot,
        Some(Shot {
            camera: Some("Cam A".into()),
            fov: Some(35.0),
            free: true
        })
    );
    assert_eq!(
        stage.lights,
        BTreeMap::from([(
            "Key".into(),
            Light {
                on: Some(false),
                intensity: Some(0.5),
                color: Some([1.0, 128.0 / 255.0, 0.0])
            }
        )])
    );
    assert_eq!(
        stage.light_groups,
        BTreeMap::from([(
            "Room".into(),
            Light {
                on: Some(true),
                intensity: None,
                color: Some([0.0, 0.5, 1.0])
            }
        )])
    );
    assert_eq!(
        stage.doors,
        BTreeMap::from([("Back door".into(), false), ("Hall door".into(), true)])
    );
    assert_eq!(
        stage.props,
        BTreeMap::from([
            ("Chair".into(), Prop { shown: false, at: None }),
            (
                "Vase".into(),
                Prop {
                    shown: true,
                    at: Some("Table".into())
                }
            ),
        ])
    );
    assert_eq!(stage.map_time, Some(MapTime::Night));

    // A cut ends free orbit and the field of view it had; lock ends orbit.
    let stage = last_stage("    shot \"Cam A\" fov 35\n    shot free\n    shot \"Cam B\"\n").unwrap();
    assert_eq!(
        stage.shot,
        Some(Shot {
            camera: Some("Cam B".into()),
            fov: None,
            free: false
        })
    );
    let stage = last_stage("    shot free\n    shot lock\n").unwrap();
    assert_eq!(stage.shot, Some(Shot::default()));

    // A new scene opens as saved.
    let mut stage = last_stage("    door \"Hall door\" open\n    scene black\n").unwrap();
    assert!(stage.pictures.take().is_some_and(|p| p.flat));
    assert_eq!(stage, Stage::default());
}

#[test]
fn world_statements_check_their_values() {
    let cases = [
        (
            "    shot \"Cam A\" fov 200\n",
            "ValueError: fov is from 1 to 179 degrees, not 200.0.",
        ),
        ("    shot 3\n", "TypeError: a camera is given by its name, not 3."),
        (
            "    light \"Key\" intensity -1\n",
            "ValueError: intensity can not be below 0, not -1.0.",
        ),
        (
            "    light \"Key\" color \"red\"\n",
            "TypeError: a color is \"#rgb\", \"#rrggbb\" or three numbers from 0 to 1, not 'red'.",
        ),
        (
            "    light group 1 off\n",
            "TypeError: a light group is given by its name, not 1.",
        ),
        (
            "    prop \"Vase\" move 3\n",
            "TypeError: a place is given by spot(name) or its name, not 3.",
        ),
    ];
    for (body, want) in cases {
        assert_eq!(last_stage(body).unwrap_err(), want, "{body}");
    }
}

/// Each interaction with the Timeline as the host gets it.
fn timeline(body: &str, replies: &[Reply]) -> Result<Vec<String>, String> {
    let src = format!("label start:\n{body}");
    let script = Script::load([("game/script.rks", src.as_str())], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
    let mut replies = replies.iter().cloned();
    let mut out = Vec::new();
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { stage, interaction, .. } => {
                let what = match interaction {
                    rk_script::Interaction::Say { what, .. } => what,
                    rk_script::Interaction::Timeline { until } => format!("wait {until:?}"),
                    i => format!("{i:?}"),
                };
                let t = match &stage.timeline {
                    None => "-".to_string(),
                    Some(t) => format!(
                        "{}{}{}{}",
                        t.section,
                        t.to.as_ref().map_or(String::new(), |to| format!(" to {to}")),
                        if t.looping { " loop" } else { "" },
                        if t.playing { " playing" } else { " held" },
                    ),
                };
                out.push(format!("{what} | {t}"));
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
fn timeline_statements_play_and_wait() {
    let body = r#"    timeline play "enter" to "kiss"
    "One."
    timeline wait
    "Two."
    timeline loop "idle"
    timeline wait "blink"
    timeline wait 1.5
    timeline play "kiss" wait
    "Three."
    timeline loop "idle"
    timeline stop
    timeline seek "after"
    "Four."
    timeline stop rest
    timeline wait
    "Five."
"#;
    assert_eq!(
        timeline(body, &[]).unwrap(),
        [
            "One. | enter to kiss playing",
            "wait End | enter to kiss playing",
            // Waiting for the end leaves it ended.
            "Two. | enter to kiss held",
            "wait Marker(\"blink\") | idle loop playing",
            "wait Seconds(1.5) | idle loop playing",
            "wait End | kiss playing",
            "Three. | kiss held",
            "Four. | after to after loop held",
            // Nothing plays, so there is nothing to wait for.
            "Five. | -",
        ]
    );
}

#[test]
fn rollback_to_a_wait_plays_the_section_again() {
    let body = "    timeline play \"enter\"\n    timeline wait\n    \"One.\"\n";
    assert_eq!(
        timeline(body, &[Reply::Continue, Reply::Rollback]).unwrap(),
        [
            "wait End | enter playing",
            "One. | enter held",
            "wait End | enter playing",
            "One. | enter held",
        ]
    );
}

#[test]
fn timeline_waits_that_never_end_stop_the_story() {
    assert_eq!(
        timeline("    timeline loop \"idle\"\n    timeline wait\n", &[]).unwrap_err(),
        "Exception: A looping section does not end. Wait for seconds or a marker."
    );
    assert_eq!(
        timeline("    timeline wait \"kiss\"\n", &[]).unwrap_err(),
        "Exception: No section plays, so the marker 'kiss' is never reached."
    );
    assert_eq!(
        timeline("    timeline wait -1\n", &[]).unwrap_err(),
        "ValueError: timeline wait can not wait below 0 seconds."
    );
}

/// The stage after each line of a Python story, short.
fn python_story(code: &str) -> Result<Stage, String> {
    let body: String = code.lines().map(|l| format!("    {l}\n")).collect();
    last_stage(&format!(
        "    python:\n{}",
        body.replace("\n    ", "\n        ").replacen("    ", "        ", 1)
    ))
}

#[test]
fn the_renkatsu_module_twins_the_statements() {
    let statements = r##"    scene great hall
    show sumire happy uniform at spot("Door")
    clothes sumire top half
    pose sumire "Sit" blend 0.3
    animate sumire "Wave" loop speed 2
    face sumire blush 0.5
    look sumire at camera neck
    shot "Cam A" fov 35
    light "Key" off color "#ff8000"
    light group "Room" on
    door "Hall door" open
    prop "Vase" move spot("Table")
    prop "Chair" hide
    map time evening
    timeline loop "idle"
"##;
    let twins = r##"a = renkatsu.actor("sumire")
renkatsu.scene("great hall")
a.show("happy", "uniform", at=spot("Door"))
a.clothes("top", "half")
a.pose("Sit", blend=0.3)
a.animate("Wave", loop=True, speed=2)
a.face(blush=0.5)
a.look("camera", neck=True)
renkatsu.shot("Cam A", fov=35)
renkatsu.light("Key").set(on=False, color="#ff8000")
renkatsu.light_group("Room").on()
renkatsu.door("Hall door").open()
renkatsu.prop("Vase").move(spot("Table"))
renkatsu.prop("Chair").hide()
renkatsu.map_time("evening")
renkatsu.timeline.loop("idle")
"##;
    let by_statements = last_stage(statements);
    let by_twins = python_story(twins);
    assert_eq!(by_twins, by_statements);
    // The scene needs StoryOptions::scenes, which last_stage leaves empty.
    let stage = by_twins.unwrap();
    assert_eq!(stage.characters[0].at.as_deref(), Some("Door"));
    assert_eq!(stage.props["Vase"].at.as_deref(), Some("Table"));
}

#[test]
fn twins_wait_and_query_the_timeline() {
    let body = r#"    $ renkatsu.timeline.play("enter", to="kiss")
    $ playing = renkatsu.timeline.playing
    $ renkatsu.timeline.wait()
    "[renkatsu.timeline.section] [playing] [renkatsu.timeline.playing]"
    $ renkatsu.timeline.play("kiss", wait=True)
    $ renkatsu.timeline.stop(rest=True)
    "[renkatsu.timeline.section]"
"#;
    assert_eq!(
        timeline(body, &[]).unwrap(),
        [
            "wait End | enter to kiss playing",
            "enter True False | enter to kiss held",
            "wait End | kiss playing",
            "None | -",
        ]
    );
}

#[test]
fn twins_check_their_values() {
    let cases = [
        ("renkatsu.actor(\"sumire\").clothes(\"hat\", \"off\")", "ValueError: a clothing slot is one of all, top, bottom, bra, underwear, gloves, pantyhose, socks, shoes, outdoor_shoes, not 'hat'."),
        ("renkatsu.actor(\"aoi\").show()", "Exception: No actor is declared with the tag aoi."),
        ("renkatsu.light(\"Key\").set()", "ValueError: a light needs on, off, intensity or color."),
        ("renkatsu.map_time(\"dawn\")", "ValueError: the map time is one of day, evening, night, not 'dawn'."),
        ("renkatsu.shot()", "TypeError: shot() needs a camera, or free=True or False."),
    ];
    for (code, want) in cases {
        assert_eq!(python_story(code).unwrap_err(), want, "{code}");
    }
}

#[test]
fn renkatsu_objects_survive_saves() {
    let body = "    $ a = renkatsu.actor(\"sumire\")\n    $ where = spot(\"Door\")\n    $ lamp = renkatsu.light(\"Lamp\", group=True)\n    $ t = renkatsu.timeline\n    \"Saved.\"\n    $ a.show(\"happy\", at=where)\n    $ lamp.off()\n    $ t.loop(\"idle\")\n    \"Loaded.\"\n";
    let src = format!("{ACTORS}label start:\n{body}");
    let script = Arc::new(Script::load([("game/script.rks", src.as_str())], &Registry::renkatsu()));
    let story = Story::start(script.clone(), &Trusted::assume("tests"), StoryOptions::default());
    let (_, saves) = drive(story, &[Reply::Save, Reply::Stop]);
    let story = Story::load(script, &saves[0], &Trusted::assume("tests"), StoryOptions::default()).unwrap();
    let (stages, _) = drive(story, &[]);
    let last = stages.last().unwrap();
    assert_eq!(last.characters[0].at.as_deref(), Some("Door"));
    assert_eq!(last.light_groups["Lamp"].on, Some(false));
    assert_eq!(last.timeline.as_ref().map(|t| t.section.as_str()), Some("idle"));
}
