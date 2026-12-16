// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Playing stories headless: a driver answers every interaction and
//! writes down what the story sent.

use std::sync::Arc;

use rk_script::{Command, Event, Interaction, Registry, Reply, Script, Story};

/// Plays `files` to the end, choosing menu items from `choices` in turn,
/// and returns what happened, one line per thing shown.
fn play(files: &[(&str, &str)], choices: &[usize]) -> Vec<String> {
    let script = Script::load(files.iter().copied(), &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let story = Story::start(Arc::new(script));
    let mut choices = choices.iter();
    let mut out = Vec::new();
    let show = |commands: Vec<Command>, out: &mut Vec<String>| {
        for c in commands {
            out.push(match c {
                Command::Say { who, what } => format!("show {}: {what}", who.as_deref().unwrap_or("-")),
                Command::Statement { name, line, .. } => format!("{name}: {line}"),
            });
        }
    };
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact {
                commands,
                interaction,
                at,
            } => {
                assert!(!at.is_empty());
                show(commands, &mut out);
                let reply = match interaction {
                    Interaction::Say { who, what } => {
                        out.push(format!("say {}: {what}", who.as_deref().unwrap_or("-")));
                        Reply::Continue
                    }
                    Interaction::Menu { choices: items } => {
                        let i = *choices.next().expect("more menus than choices");
                        out.push(format!("menu {items:?} -> {i}"));
                        Reply::Choose(i)
                    }
                    Interaction::Pause { seconds } => {
                        out.push(format!("pause {seconds:?}"));
                        Reply::Continue
                    }
                };
                story.reply(reply);
            }
            Event::Ended { commands } => {
                show(commands, &mut out);
                out.push("ended".into());
            }
            Event::Failed { commands, error } => {
                show(commands, &mut out);
                out.push(format!("failed: {error}"));
            }
        }
    }
    out
}

const STORY: &str = r#"init -1 python:
    order = ["init -1"]
init python:
    order.append("init 0")
init -5 python:
    order = []
define e = Character("Eileen")
define s = Character("[player]")
default player = "Sumire"
default points = 0
default seen = set()

label splashscreen:
    "Splash. [order!r]"
    return

label start:
    scene bg room
    show eileen happy
    e "Hello, [player]. You have [points] points."
    s "It is me."
    menu choice:
        "What now?"
        "Add a point":
            $ points += 1
        "Add two" if points > 5:
            $ points += 2
        "Leave":
            jump finish
    "Points: [points]."
    $ count = 0
    while count < 2:
        menu:
            set seen
            "Red":
                $ count += 1
            "Blue":
                $ count += 1
    $ name = "outer"
    call greet("Ann", loud=True)
    "Back with [_return]. Name is [name]."
    $ renpy.call("greet", "Bob")
    "After a Python call: [_return]"
    $ target = "finish"
    jump expression target

label greet(name, loud=False):
    "Hi [name]! [loud]"
    pause 0.5
    return name.upper()

label finish:
    play music "theme.ogg"
    actor sumire smile
    $ ok = renpy.has_label("start") and not renpy.has_label("nope")
    "Done: [ok]."
    return
"#;

#[test]
fn a_story_plays_from_start_to_end() {
    let out = play(&[("game/script.rks", STORY)], &[0, 0, 0]);
    let expected = [
        "say -: Splash. ['init -1', 'init 0']",
        "scene: scene bg room",
        "show: show eileen happy",
        "say Eileen: Hello, Sumire. You have 0 points.",
        "say Sumire: It is me.",
        "show -: What now?",
        "menu [\"Add a point\", \"Leave\"] -> 0",
        "say -: Points: 1.",
        "menu [\"Red\", \"Blue\"] -> 0",
        "menu [\"Blue\"] -> 0",
        "say -: Hi Ann! True",
        "pause Some(0.5)",
        "say -: Back with ANN. Name is outer.",
        "say -: Hi Bob! False",
        "pause Some(0.5)",
        "say -: After a Python call: BOB",
        "play music: play music \"theme.ogg\"",
        "actor: actor sumire smile",
        "say -: Done: True.",
        "ended",
    ];
    assert_eq!(out, expected);
}

#[test]
fn leaving_by_the_menu_jumps() {
    let out = play(&[("game/script.rks", STORY)], &[1]);
    assert_eq!(out[6], "menu [\"Add a point\", \"Leave\"] -> 1");
    assert_eq!(out[7], "play music: play music \"theme.ogg\"");
    assert_eq!(out.last().unwrap(), "ended");
}

#[test]
fn files_share_labels_and_stores() {
    let out = play(
        &[
            (
                "game/a.rks",
                "define n = Character('Nao')\nlabel start:\n    call other\n    n \"[shared]\"\n",
            ),
            ("game/b.rks", "label other:\n    $ shared = 'from b'\n    return\n"),
        ],
        &[],
    );
    assert_eq!(out, ["say Nao: from b", "ended"]);
}

#[test]
fn jumps_from_python_are_not_caught_by_except() {
    let script = r#"label start:
    python:
        try:
            renpy.jump("b")
        except Exception:
            pass
    "Not reached."
label b:
    "In b."
"#;
    assert_eq!(play(&[("game/script.rks", script)], &[]), ["say -: In b.", "ended"]);
}

#[test]
fn errors_stop_the_story_at_their_line() {
    let out = play(
        &[("game/script.rks", "label start:\n    \"One.\"\n    jump nowhere\n")],
        &[],
    );
    assert_eq!(
        out,
        [
            "say -: One.",
            "failed: File \"game/script.rks\", line 3: could not find label 'nowhere'."
        ]
    );

    let out = play(
        &[("game/script.rks", "label start:\n    show x\n    $ y = undefined\n")],
        &[],
    );
    assert_eq!(
        out,
        [
            "show: show x",
            "failed: File \"game/script.rks\", line 3: NameError: name 'undefined' is not defined"
        ]
    );

    let out = play(&[("game/script.rks", "label begin:\n    return\n")], &[]);
    assert_eq!(
        out,
        ["failed: File \"game/script.rks\", line 0: could not find label 'start'."]
    );

    // A label with parameters needs its arguments.
    let out = play(
        &[("game/script.rks", "label start:\n    call f\nlabel f(x):\n    return\n")],
        &[],
    );
    assert_eq!(out.len(), 1);
    assert!(
        out[0].starts_with("failed: File \"game/script.rks\", line 3: TypeError: "),
        "{out:?}"
    );
}

#[test]
fn the_host_can_stop_a_story() {
    let script = Script::load(
        [("game/script.rks", "label start:\n    while True:\n        \"Again.\"\n")],
        &Registry::renpy(),
    );
    let story = Story::start(Arc::new(script));
    for _ in 0..3 {
        assert!(matches!(story.next_event(), Some(Event::Interact { .. })));
        story.reply(Reply::Continue);
    }
    assert!(matches!(story.next_event(), Some(Event::Interact { .. })));
    // Dropping the story stops it and waits for its thread.
    drop(story);
}
