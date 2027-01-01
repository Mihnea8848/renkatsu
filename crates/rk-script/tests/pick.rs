// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `pick`: things in a scene or a picture to click on.

mod common;

use std::sync::Arc;

use common::trusted;
use rk_script::lint::ProjectNames;
use rk_script::ui::Behind;
use rk_script::{Event, Interaction, Registry, Reply, Script, Story, StoryOptions};

const KITCHEN: &str = r#"define e = Character("E")
actor hana
default morning = True
default who = "Hana"

label start:
    show hana
    pick kitchen:
        hana caption "Talk to [who]" if morning:
            $ morning = False
            e "Hello."
            jump kitchen
        "Fridge" mark use:
            e "Milk."
        "Window" area (1200, 200, 300, 420) if not morning:
            e "Rain."
    e "Over."
    return
"#;

fn script(text: &str) -> Arc<Script> {
    let script = common::load([("a.rks", text)]);
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    Arc::new(script)
}

/// What a story waits for, one after the other, and the saves it made.
fn drive(story: Story, replies: &[Reply]) -> (Vec<String>, Vec<Vec<u8>>) {
    let mut replies = replies.iter().cloned();
    let (mut lines, mut saves) = (Vec::new(), Vec::new());
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { interaction, .. } => {
                lines.push(match interaction {
                    Interaction::Say { what, .. } => what,
                    Interaction::Menu { choices } => choices.join(" / "),
                    other => format!("{other:?}"),
                });
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Saved(save) => {
                saves.push(save.unwrap());
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Failed { error, .. } => lines.push(error.to_string()),
            _ => {}
        }
    }
    (lines, saves)
}

fn played(text: &str, replies: &[Reply]) -> Vec<String> {
    drive(Story::start(script(text), &trusted(), StoryOptions::default()), replies).0
}

#[test]
fn the_player_picks_and_its_lines_run() {
    let lines = played(KITCHEN, &[Reply::Choose(0), Reply::Continue, Reply::Choose(1)]);
    assert_eq!(
        lines,
        ["Talk to Hana / Fridge", "Hello.", "Fridge / Window", "Rain.", "Over."]
    );
}

#[test]
fn what_is_not_shown_can_not_be_picked() {
    let hidden = KITCHEN.replace("    show hana\n", "");
    assert_eq!(played(&hidden, &[Reply::Choose(0)]), ["Fridge", "Milk.", "Over."]);
    // With nothing to pick the story goes on, as after an empty menu.
    let none = "actor hana\nlabel start:\n    pick:\n        hana:\n            \"Hi.\"\n    \"Over.\"\n";
    assert_eq!(played(none, &[]), ["Over."]);
}

#[test]
fn a_pick_rolls_back_and_forward() {
    let replies = [
        Reply::Choose(0),
        Reply::Rollback,
        Reply::RollForward,
        Reply::Rollback,
        Reply::Choose(1),
    ];
    assert_eq!(
        played(KITCHEN, &replies),
        [
            "Talk to Hana / Fridge",
            "Hello.",
            "Talk to Hana / Fridge",
            "Hello.",
            "Talk to Hana / Fridge",
            "Milk.",
            "Over."
        ]
    );
}

#[test]
fn a_game_saved_at_a_pick_waits_there_again() {
    let start = Story::start(script(KITCHEN), &trusted(), StoryOptions::default());
    let (_, saves) = drive(start, &[Reply::Save, Reply::Stop]);
    let story = Story::load(script(KITCHEN), &saves[0], &trusted(), StoryOptions::default()).unwrap();
    let (lines, _) = drive(story, &[Reply::Choose(1)]);
    assert_eq!(lines, ["Talk to Hana / Fridge", "Milk.", "Over."]);
}

#[test]
fn a_story_starts_at_a_line_in_a_pick() {
    let line = 1 + KITCHEN.lines().position(|l| l.contains("Milk")).unwrap() as u32;
    let options = StoryOptions {
        from_line: Some(("a.rks".into(), line)),
        ..Default::default()
    };
    let (lines, _) = drive(Story::start(script(KITCHEN), &trusted(), options), &[]);
    assert_eq!(lines, ["Milk.", "Over."]);
}

#[test]
fn python_picks_as_the_statement_does() {
    let text = r#"actor hana
label start:
    show hana
    $ items = [renkatsu.actor("hana"), renkatsu.target("Door", caption="Hall", mark="exit"), "Fridge"]
    $ chosen = renkatsu.pick(*items)
    "[chosen]"
    $ chosen = renkatsu.pick(*items)
    "[chosen]"
    $ renkatsu.pick(renkatsu.target("Door", mark="leave"))
"#;
    let lines = played(text, &[Reply::Choose(1), Reply::Continue, Reply::Choose(0)]);
    assert_eq!(
        lines[..4],
        ["Hana / Hall / Fridge", "Door", "Hana / Hall / Fridge", "hana"]
    );
    assert!(lines[4].contains("There is no mark 'leave'"), "{lines:?}");
}

#[test]
fn a_project_draws_its_own_pick() {
    let text = r#"screen pick(items):
    for i in items:
        if i.area:
            textbutton i.caption pos i.area[:2] xysize i.area[2:] action i.action
        else:
            text "[i.name] [i.mark]"
label start:
    pick:
        "Fridge" mark use:
            "Milk."
        "Window" area (10, 20, 30, 40) caption "Look":
            "Rain."
"#;
    let story = Story::start(script(text), &trusted(), StoryOptions::default());
    let mut said = Vec::new();
    while let Some(event) = story.next_event() {
        let Event::Interact { interaction, ui, .. } = event else {
            continue;
        };
        if let Interaction::Say { what, .. } = interaction {
            said.push(what);
            story.reply(Reply::Continue);
            continue;
        }
        assert_eq!(ui.texts(), ["Fridge use", "Look"]);
        let button = ui.screens[0].children.iter().find_map(|n| n.button.as_ref());
        let action = button.and_then(|b| b.action).unwrap();
        story.reply(Reply::Act { action, value: None });
    }
    assert_eq!(said, ["Rain."]);
}

fn problem(lines: &str) -> String {
    let text = format!("label start:\n    pick:\n{lines}");
    let script = Script::load([("a.rks", text.as_str())], &Registry::renkatsu());
    let d = script.diagnostics.first().expect("a problem");
    format!("{}: {}", d.line, d.message)
}

#[test]
fn mistakes_are_told() {
    let item = |s: &str| problem(&format!("        {s}\n            \"x\"\n"));
    assert_eq!(
        item("\"Door\" marks exit:"),
        "3: 'marks' is not one of the choices here: caption, mark, highlight, area, if. Did you mean 'mark'?"
    );
    assert_eq!(
        item("\"Door\" mark leave:"),
        "3: 'leave' is not one of the choices here: talk, look, exit, use, none."
    );
    assert_eq!(
        item("\"Door\" highlight on:"),
        "3: 'on' is not one of the choices here: always, hover, never."
    );
    assert_eq!(
        item("\"Door\" caption \"A\" caption \"B\":"),
        "3: 'caption' is given twice."
    );
    assert_eq!(item("\"Door\""), "3: This line needs a colon at its end.");
}

#[test]
fn names_the_project_lacks_are_found_on_their_line() {
    let names = ProjectNames {
        spots: ["Hall door", "Stove"].map(String::from).into(),
        props: ["Fridge".to_owned()].into(),
        ..Default::default()
    };
    let text = r#"actor hana
label start:
    pick:
        hanna:
            pass
        "Fridge":
            pass
        "Hall dor":
            pass
        "Anything" area (1, 2, 3, 4):
            pass
"#;
    let found = script(text).lint_project(&names);
    let found: Vec<String> = found.iter().map(|d| format!("{}: {}", d.line, d.message)).collect();
    assert_eq!(
        found,
        [
            "4: The project has no character or picture named 'hanna'. Did you mean 'hana'?",
            "8: No scene of the project has anything named 'Hall dor'. Did you mean 'Hall door'?",
        ]
    );
}

#[test]
fn what_the_script_leaves_out_comes_from_the_scene_and_the_characters() {
    let text = r##"define e = Character("Hana [n]", image="hana")
default n = "K."
actor hana
label start:
    scene kitchen
    show hana
    pick:
        hana:
            pass
        "fridge":
            pass
        "Door" mark exit highlight never:
            pass
        "Table":
            pass
    return
screen pick(items):
    for i in items:
        hotspot i:
            highlight "#f00"
            action i.action
            text "[i.caption]: [i.mark], [i.highlight]"
"##;
    let hotspot = |caption: &str, mark: &str| rk_script::Hotspot {
        caption: caption.into(),
        mark: mark.into(),
        color: None,
        highlight: Some("hover".into()),
    };
    let kitchen = [
        ("Fridge", hotspot("Something cold", "use")),
        ("Door", hotspot("Hall", "look")),
    ];
    let options = StoryOptions {
        scenes: ["kitchen".to_owned()].into(),
        hotspots: [("kitchen".to_owned(), kitchen.map(|(n, h)| (n.to_owned(), h)).into())].into(),
        ..StoryOptions::default()
    };
    let story = Story::start(script(text), &trusted(), options);
    let (interaction, ui) = match story.next_event() {
        Some(Event::Interact { interaction, ui, .. }) => (interaction, ui),
        other => panic!("{other:?}"),
    };
    assert_eq!(
        interaction,
        Interaction::Menu {
            choices: ["Hana K.", "Something cold", "Hall", "Table"].map(str::to_owned).into()
        }
    );
    assert_eq!(
        ui.texts(),
        [
            "Hana K.: talk, hover",
            "Something cold: use, hover",
            "Hall: exit, never",
            "Table: look, always"
        ]
    );
    let name = |n: &str| rk_script::ui::Thing::Name(n.to_owned());
    let things = [
        rk_script::ui::Thing::Tag("hana".into()),
        name("fridge"),
        name("Door"),
        name("Table"),
    ];
    assert_eq!(ui.things(), things.iter().collect::<Vec<_>>());
    story.reply(Reply::Stop);
}

#[test]
fn every_look_marks_things_in_their_own_colour() {
    let text = r##"define e = Character("Hana", image="hana", color="#e0559a")
actor hana
label start:
    scene kitchen
    show hana
    pick:
        hana:
            pass
        "Fridge":
            pass
        "Door":
            pass
"##;
    let fridge = rk_script::Hotspot {
        caption: "Something cold".into(),
        mark: "use".into(),
        color: Some("#2f9e6b".into()),
        highlight: Some("hover".into()),
    };
    for look in rk_script::gui::MARKS {
        let options = StoryOptions {
            scenes: ["kitchen".to_owned()].into(),
            hotspots: [("kitchen".to_owned(), [("Fridge".to_owned(), fridge.clone())].into())].into(),
            marks: Some((*look).into()),
            accent: Some("#112233".into()),
            ..StoryOptions::default()
        };
        let story = Story::start(script(text), &trusted(), options);
        let ui = match story.next_event() {
            Some(Event::Interact { ui, .. }) => ui,
            other => panic!("{look}: {other:?}"),
        };
        assert_eq!(ui.texts(), ["Hana", "Something cold", "Door"], "{look}");
        let nodes = ui.screens.iter().flat_map(|s| &s.children);
        let overs: Vec<_> = nodes.filter_map(|n| Some((n, n.over.as_ref()?))).collect();
        let white = Some([255; 4]);
        for ((node, over), (color, always)) in overs.iter().zip([
            ("[224,85,154,255]", false),
            ("[47,158,107,255]", false),
            ("[17,34,51,255]", true),
        ]) {
            assert!(serde_json::to_string(node).unwrap().contains(color), "{look} {color}");
            assert_eq!(over.idle_highlight, white.filter(|_| always), "{look} {color}");
            assert_eq!(
                (over.highlight, over.highlight_fill),
                (white, Some([255, 255, 255, 0x38]))
            );
            assert_eq!(over.idle_highlight_fill, None);
            assert_eq!(
                (over.highlight_edge.is_some(), over.highlight_behind),
                (true, Behind::Hidden)
            );
        }
        assert_eq!(overs.len(), 3);
        story.reply(Reply::Stop);
    }
}

#[test]
fn a_project_has_light_over_things_in_place_of_a_line() {
    let options = StoryOptions {
        highlight_look: Some("veil".into()),
        highlight_behind: Some("fainter".into()),
        ..StoryOptions::default()
    };
    let text = "label start:\n    pick:\n        \"Door\":\n            pass\n";
    let story = Story::start(script(text), &trusted(), options);
    let Some(Event::Interact { ui, .. }) = story.next_event() else {
        panic!("no screen")
    };
    let over = ui.screens[0].children.iter().find_map(|n| n.over.as_ref()).unwrap();
    assert_eq!((over.idle_highlight, over.highlight), (None, None));
    assert_eq!(over.idle_highlight_fill, Some([255, 255, 255, 0x29]));
    assert_eq!(over.highlight_fill, Some([255, 255, 255, 0x5c]));
    assert_eq!(over.highlight_behind, Behind::Fainter);
    story.reply(Reply::Stop);
}
