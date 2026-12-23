// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Playing stories headless: a driver answers every interaction and
//! writes down what the story sent.

use std::sync::Arc;

use rk_script::{Command, Event, Interaction, Registry, Reply, Script, Story, StoryOptions, Trusted};

/// Plays `files` to the end, choosing menu items from `choices` in turn,
/// and returns what happened, one line per thing shown.
fn trusted() -> Trusted {
    Trusted::assume("tests")
}

fn play(files: &[(&str, &str)], choices: &[usize]) -> Vec<String> {
    let mut choices = choices.iter();
    drive(files, |interaction| match interaction {
        Interaction::Menu { .. } => Reply::Choose(*choices.next().expect("more menus than choices")),
        _ => Reply::Continue,
    })
}

/// Plays `files` to the end, answering each interaction with the next of
/// `replies`, then Continue.
fn play_replies(files: &[(&str, &str)], replies: &[Reply]) -> Vec<String> {
    let mut replies = replies.iter().cloned();
    drive(files, |_| replies.next().unwrap_or(Reply::Continue))
}

fn drive(files: &[(&str, &str)], mut answer: impl FnMut(&Interaction) -> Reply) -> Vec<String> {
    let script = Script::load(files.iter().copied(), &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let story = Story::start(Arc::new(script), &trusted(), StoryOptions::default());
    let mut out = Vec::new();
    let show = |commands: Vec<Command>, out: &mut Vec<String>| {
        for c in commands {
            out.push(match c {
                Command::Say { who, what, .. } => format!("show {}: {what}", who.as_deref().unwrap_or("-")),
                Command::Statement { name, line, .. } => format!("{name}: {line}"),
                Command::Sound(c) => format!("sound on {}", c.channel),
            });
        }
    };
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact {
                commands,
                interaction,
                at,
                roll_forward,
                fixed,
                changes,
                ..
            } => {
                assert!(!at.is_empty());
                show(commands, &mut out);
                let reply = answer(&interaction);
                let mut line = match &interaction {
                    Interaction::Say { who, what, properties } => {
                        let mut line = format!("say {}: {what}", who.as_deref().unwrap_or("-"));
                        for (k, v) in properties {
                            line += &format!(" {k}={v}");
                        }
                        line
                    }
                    Interaction::Menu { choices } => match &reply {
                        Reply::Choose(i) => format!("menu {choices:?} -> {i}"),
                        _ => format!("menu {choices:?}"),
                    },
                    Interaction::Pause { seconds } => format!("pause {seconds:?}"),
                    Interaction::Timeline { until } => format!("timeline wait {until:?}"),
                    Interaction::Screen { name } => format!("screen {name}"),
                    Interaction::With { seconds } => format!("with {seconds}"),
                };
                if !changes.is_empty() {
                    let of = changes.iter().map(|(layer, c)| format!("{layer:?} in {}", c.seconds()));
                    line += &format!(" ({})", of.collect::<Vec<_>>().join(", "));
                }
                if let Some(was) = roll_forward {
                    line += &format!(" (was {was:?})");
                }
                if fixed {
                    line += " fixed";
                }
                match reply {
                    Reply::Rollback => line += " <- back",
                    Reply::RollForward => line += " -> forward",
                    _ => {}
                }
                out.push(line);
                story.reply(reply);
            }
            Event::Frame(_) => {}
            Event::RolledBack => out.push("rolled back".into()),
            Event::Picture { .. } => {}
            Event::Load { file } => panic!("loads {}", file.display()),
            Event::Saved(_) | Event::Loaded { .. } => unreachable!("no saves here"),
            Event::Ended { commands, .. } => {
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
    window show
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
        "sound on music",
        "window show: window show",
        "say -: Done: True.",
        "ended",
    ];
    assert_eq!(out, expected);
}

#[test]
fn leaving_by_the_menu_jumps() {
    let out = play(&[("game/script.rks", STORY)], &[1]);
    assert_eq!(out[6], "menu [\"Add a point\", \"Leave\"] -> 1");
    assert_eq!(out[7], "sound on music");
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
    let story = Story::start(Arc::new(script), &trusted(), StoryOptions::default());
    for _ in 0..3 {
        assert!(matches!(story.next_event(), Some(Event::Interact { .. })));
        story.reply(Reply::Continue);
    }
    assert!(matches!(story.next_event(), Some(Event::Interact { .. })));
    // Dropping the story stops it and waits for its thread.
    drop(story);
}

const ROLLBACK: &str = r#"default points = 0
default items = []
label start:
    "One."
    $ points += 1
    $ items.append("a")
    "Two. [points] [items]"
    menu:
        "A":
            $ points += 10
            $ items.append("b")
            "Chose A. [points] [items]"
        "B":
            "Chose B. [points] [items]"
    "End. [points] [items]"
"#;

#[test]
fn rollback_undoes_store_and_object_changes() {
    use Reply::*;
    let out = play_replies(
        &[("game/script.rks", ROLLBACK)],
        &[
            Continue,
            Continue,
            Choose(0),
            Rollback,
            Rollback,
            Continue,
            Choose(1),
            Continue,
        ],
    );
    let expected = [
        "say -: One.",
        "say -: Two. 1 ['a']",
        "menu [\"A\", \"B\"] -> 0",
        "say -: Chose A. 11 ['a', 'b'] <- back",
        "rolled back",
        // Back at the menu: points and the list are as they were there.
        "menu [\"A\", \"B\"] (was Choose(0)) <- back",
        "rolled back",
        "say -: Two. 1 ['a'] (was Continue)",
        "menu [\"A\", \"B\"] -> 1",
        "say -: Chose B. 1 ['a']",
        "say -: End. 1 ['a']",
        "ended",
    ];
    assert_eq!(out, expected);
}

#[test]
fn rollback_at_the_start_asks_again() {
    let out = play_replies(&[("game/script.rks", ROLLBACK)], &[Reply::Rollback, Reply::Continue]);
    assert_eq!(&out[..3], ["say -: One. <- back", "say -: One.", "say -: Two. 1 ['a']"]);
}

#[test]
fn rollback_goes_back_through_calls_and_jumps() {
    let script = r#"default trail = []
label start:
    $ trail.append("start")
    call sub("x")
    "Back. [trail] [_return]"
    jump other
label sub(word):
    $ trail.append(word)
    "In sub. [word]"
    return word * 2
label other:
    $ trail.append("other")
    "Other. [trail]"
"#;
    use Reply::*;
    let out = play_replies(
        &[("game/script.rks", script)],
        &[Continue, Continue, Rollback, Rollback, Continue, Continue],
    );
    let expected = [
        "say -: In sub. x",
        "say -: Back. ['start', 'x'] xx",
        "say -: Other. ['start', 'x', 'other'] <- back",
        "rolled back",
        "say -: Back. ['start', 'x'] xx (was Continue) <- back",
        "rolled back",
        // Inside the call again, with its parameter, and returning works.
        "say -: In sub. x (was Continue)",
        "say -: Back. ['start', 'x'] xx",
        "say -: Other. ['start', 'x', 'other']",
        "ended",
    ];
    assert_eq!(out, expected);
}

#[test]
fn script_code_can_block_rollback_and_use_random() {
    let script = r#"label start:
    $ first = renpy.random.randint(1, 1000000)
    "Roll. [first]"
    $ renpy.block_rollback()
    "Blocked."
    "After."
"#;
    use Reply::*;
    let out = play_replies(
        &[("game/script.rks", script)],
        &[Continue, Continue, Rollback, Rollback, Continue],
    );
    assert_eq!(
        &out[1..5],
        [
            "say -: Blocked.",
            "say -: After. <- back",
            "rolled back",
            "say -: Blocked. (was Continue) <- back"
        ]
    );
    // Blocked: the same line again.
    assert_eq!(out[5], "say -: Blocked. (was Continue)");
}

#[test]
fn random_numbers_repeat_after_rollback() {
    let script = "label start:\n    \"Start.\"\n    $ n = renpy.random.randint(1, 1000000000)\n    \"Roll. [n]\"\n";
    use Reply::*;
    let out = play_replies(
        &[("game/script.rks", script)],
        &[Continue, Rollback, Continue, Continue],
    );
    assert_eq!(out[2], "rolled back");
    let first = out[1].trim_end_matches(" <- back");
    // The same number. No roll-forward mark: answering normally at "Start."
    // drops the roll-forward list, as in Ren'Py.
    assert_eq!(out[4], first, "{out:?}");
}

#[test]
fn fixed_rollback_keeps_the_answers_given() {
    let script = r#"label start:
    menu:
        "A":
            "Chose A."
        "B":
            "Chose B."
    $ renpy.fix_rollback()
    "After."
"#;
    use Reply::*;
    let out = play_replies(
        &[("game/script.rks", script)],
        &[Choose(0), Continue, Rollback, Rollback, Choose(1), Continue, Continue],
    );
    let expected = [
        "menu [\"A\", \"B\"] -> 0",
        "say -: Chose A.",
        "say -: After. <- back",
        "rolled back",
        "say -: Chose A. (was Continue) fixed <- back",
        "rolled back",
        // B is clicked, but the answer is fixed: A again.
        "menu [\"A\", \"B\"] -> 1 (was Choose(0)) fixed",
        "say -: Chose A. (was Continue) fixed",
        "say -: After.",
        "ended",
    ];
    assert_eq!(out, expected);
}

#[test]
fn the_host_can_roll_forward() {
    let script = "label start:\n    \"A.\"\n    menu:\n        \"X\":\n            pass\n        \"Y\":\n            pass\n    \"C.\"\n";
    use Reply::*;
    let out = play_replies(
        &[("game/script.rks", script)],
        &[
            Continue,
            Choose(1),
            Rollback,
            Rollback,
            RollForward,
            RollForward,
            RollForward,
            Continue,
        ],
    );
    let expected = [
        "say -: A.",
        "menu [\"X\", \"Y\"] -> 1",
        "say -: C. <- back",
        "rolled back",
        "menu [\"X\", \"Y\"] (was Choose(1)) <- back",
        "rolled back",
        "say -: A. (was Continue) -> forward",
        // Forward again with the answer kept: Y.
        "menu [\"X\", \"Y\"] (was Choose(1)) -> forward",
        // Nothing kept here: asked again.
        "say -: C. -> forward",
        "say -: C.",
        "ended",
    ];
    assert_eq!(out, expected);
}

#[test]
fn say_lines_take_arguments_and_a_transition() {
    let script = r##"define e = Character("Eileen", who_color="#f00")
label start:
    e "Hi." with dissolve
    e "Green." (what_color="#0f0")
    "Quiet." (interact=False)
    "Shown."
    "Plain." with None
"##;
    let out = play(&[("game/script.rks", script)], &[]);
    let expected = [
        "say Eileen: Hi. who_color='#f00' (All in 0.5)",
        "say Eileen: Green. what_color='#0f0' who_color='#f00'",
        "show -: Quiet.",
        "say -: Shown.",
        "say -: Plain.",
        "ended",
    ];
    assert_eq!(out, expected);
}

#[test]
fn persistent_data_is_kept_between_runs() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("rk-persistent-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let file = dir.join("persistent");
    let script = r#"default persistent.runs = 0
label start:
    $ persistent.runs += 1
    $ persistent.names = ["run"] * persistent.runs
    "Run [persistent.runs]. [persistent.names]"
"#;
    let run = || {
        let script = Script::load([("game/script.rks", script)], &Registry::renkatsu());
        let options = StoryOptions {
            persistent: Some(file.clone()),
            ..Default::default()
        };
        let story = Story::start(Arc::new(script), &trusted(), options);
        let mut said = Vec::new();
        while let Some(event) = story.next_event() {
            match event {
                Event::Interact {
                    interaction: Interaction::Say { what, .. },
                    ..
                } => {
                    said.push(what);
                    story.reply(Reply::Continue);
                }
                Event::Ended { .. } => break,
                other => panic!("{other:?}"),
            }
        }
        said
    };
    assert_eq!(run(), ["Run 1. ['run']"]);
    assert_eq!(run(), ["Run 2. ['run', 'run']"]);
    // Data that does not load starts afresh, and is not saved over.
    std::fs::write(&file, b"cos\nsystem\n(S'echo pwned'\ntR.").unwrap();
    assert_eq!(run(), ["Run 1. ['run']"]);
    assert_eq!(std::fs::read(&file).unwrap(), b"cos\nsystem\n(S'echo pwned'\ntR.");
    std::fs::remove_dir_all(&dir).unwrap();
}

/// Plays `text` from a line: what the first two interactions say, and the
/// `n` of the store as the last one shows it.
fn from_line(text: &str, line: u32) -> Vec<String> {
    let script = Script::load([("a.rks", text)], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let options = StoryOptions {
        from_line: Some(("a.rks".into(), line)),
        ..Default::default()
    };
    let story = Story::start(Arc::new(script), &trusted(), options);
    let mut out = Vec::new();
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact {
                interaction, commands, ..
            } => {
                if out.is_empty() {
                    assert_eq!(commands, []);
                }
                match interaction {
                    Interaction::Say { what, .. } => out.push(what),
                    other => out.push(format!("{other:?}")),
                }
                story.reply(Reply::Continue);
            }
            Event::Ended { .. } => break,
            Event::Failed { error, .. } => {
                out.push(error.to_string());
                break;
            }
            other => panic!("{other:?}"),
        }
    }
    out
}

#[test]
fn a_story_starts_at_a_line_as_if_it_was_played_to_there() {
    let text = r#"default n = 0
default who = "?"
label start:
    $ n += 1
    "Never seen."
    pause
    call set_up("Aki")
    if n > 5:
        $ n = 100
    else:
        $ n += 10
    while n < 1000:
        $ n += 5000
        "Loop [n]"
    $ missing.thing()
    menu:
        "One":
            $ n += 100
            jump far
        "Two":
            "Two [n]"
    return
label set_up(name):
    $ who = name
    menu:
        "Yes":
            $ n += 1000
    return
label far:
    "Far [n] [who]"
    return
"#;
    // The call added 1000 and gave the name, and the condition, which is
    // true then, set 100.
    assert_eq!(from_line(text, 21), ["Two 100"]);
    assert_eq!(from_line(text, 30), ["Far 200 Aki"]);
    // Inside the called label it returns to where the call was.
    assert!(from_line(text, 24)[0].starts_with("Menu"));
    assert_eq!(from_line(text, 5)[0], "Never seen.");
    assert!(from_line(text, 1)[0].contains("line 1: The story can not start here"));
    let warp = format!("{text}label after_warp:\n    $ n = 7\n    return\n");
    assert_eq!(from_line(&warp, 30), ["Far 7 Aki"]);
}

/// Only measures: `cargo test --release -- --ignored`.
#[test]
#[ignore = "measures"]
fn a_far_line_is_reached_soon() {
    let mut text = "default n = 0\nlabel start:\n".to_owned();
    for i in 0..5000 {
        text += &format!("    \"Line {i} [n]\"\n    $ n += 1\n");
    }
    text += "    \"There [n]\"\n";
    let lines = text.lines().count() as u32;
    let start = std::time::Instant::now();
    assert_eq!(from_line(&text, lines), ["There 5000"]);
    println!("{lines} lines: {:.0} ms", start.elapsed().as_secs_f64() * 1000.0);
}

#[test]
fn a_line_goes_on_with_extend() {
    let story = r##"
define r = Character("Rin")
default points = 1
default told = []
init python:
    def told_lines():
        return [entry.what for entry in _history_list]
label start:
    "Nobody waits."
    r "One [points]" (what_color="#f00")
    extend ", two"
    $ points = 2
    extend ", three." (what_color="#0f0")
    "[len(told_lines())] [told_lines()[1]]"
    extend " And on."
"##;
    let continued = play_replies(
        &[("a.rks", story)],
        &[Reply::Continue, Reply::Continue, Reply::Continue, Reply::Rollback],
    );
    let whole = "say Rin: One 2{fast}, two{fast}, three. what_color='#0f0'";
    assert_eq!(
        continued,
        [
            "say -: Nobody waits.",
            "say Rin: One 1 what_color='#f00'",
            "say Rin: One 1{fast}, two what_color='#f00'",
            &format!("{whole} <- back"),
            "rolled back",
            "say Rin: One 1{fast}, two what_color='#f00' (was Continue)",
            whole,
            "say -: 2 One 2{fast}, two{fast}, three.",
            "say -: 2 One 2{fast}, two{fast}, three.{fast} And on.",
            "ended",
        ]
    );
}
