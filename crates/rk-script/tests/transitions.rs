// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `with` and the transitions: what the host is told to show, and when the
//! story waits for it.

mod common;

use common::{alone, options, trusted, Project};
use rk_script::transition::{Change, Changes, Layer, Mask, Pattern};
use rk_script::ui::KeyAction;
use rk_script::{Ending, Event, Interaction, Reply, Story, StoryOptions};

const FILES: &[(&str, &str)] = &[
    ("Story/images/iris.png", ""),
    ("Scenes/Room.rkscene", ""),
    ("Scenes/Yard.rkscene", ""),
];

/// A transition in a few words.
fn told(change: &Change) -> String {
    match change {
        Change::Old => "old".into(),
        Change::New => "new".into(),
        Change::Color { color } => format!("{color:?}"),
        Change::Picture { file, .. } => file.clone(),
        Change::Rest { seconds, of } => format!("rest {seconds} {}", told(of)),
        Change::Dissolve { seconds, from, to, .. } => format!("dissolve {seconds} {} {}", told(from), told(to)),
        Change::Shape { seconds, from, to, .. } => format!("shape {seconds} {} {}", told(from), told(to)),
        Change::Pixellate { steps, .. } => format!("pixellate {steps}"),
        Change::Move { under, over, .. } => format!("move {} over {}", told(&over.of), told(&under.of)),
        Change::Shake { seconds, .. } => format!("shake {seconds}"),
        Change::Series { parts } => format!("[{}]", parts.iter().map(told).collect::<Vec<_>>().join(", ")),
    }
}

struct Player {
    story: Story,
    changes: Changes,
    stage: String,
    keys: Vec<KeyAction>,
    ended: Option<(Ending, Option<Box<Change>>)>,
}

fn with_scenes(project: &Project) -> StoryOptions {
    StoryOptions {
        scenes: ["Room", "Yard"].map(String::from).into(),
        ..options(&project.0)
    }
}

impl Player {
    fn new(project: &Project, story: &str) -> Player {
        Player {
            story: Story::start(project.script(story), &trusted(), with_scenes(project)),
            changes: Changes::new(),
            stage: String::new(),
            keys: Vec::new(),
            ended: None,
        }
    }

    /// The next thing the story waits for, and the transitions it comes
    /// with.
    fn next(&mut self) -> String {
        loop {
            match self.story.next_event().unwrap() {
                Event::Interact {
                    interaction,
                    changes,
                    stage,
                    ui,
                    ..
                } => {
                    let mut line = match interaction {
                        Interaction::Say { what, .. } => what,
                        Interaction::With { seconds } => format!("with {seconds}"),
                        Interaction::Menu { .. } => "menu".into(),
                        Interaction::Screen { name } => name,
                        other => format!("{other:?}"),
                    };
                    if ui.menu {
                        line += " (held)";
                    }
                    for (layer, change) in &changes {
                        line += &format!(" | {layer:?}: {}", told(change));
                    }
                    self.stage = stage.scene.clone().unwrap_or_default();
                    self.changes = changes;
                    self.keys = ui.keys;
                    return line;
                }
                Event::Failed { error, .. } => panic!("{}:{}\n{}", error.file, error.line, error.traceback),
                Event::Ended { how, change, .. } => {
                    self.ended = Some((how, change));
                    return "ended".into();
                }
                _ => {}
            }
        }
    }

    fn after(&mut self, reply: Reply) -> String {
        self.story.reply(reply);
        self.next()
    }

    fn act(&mut self, key: &str) -> String {
        let action = self.keys.iter().find(|k| k.key == key).unwrap().action;
        self.after(Reply::Act { action, value: None })
    }
}

fn all(name: &str, story: &str) -> Vec<String> {
    let _alone = alone();
    let project = Project::new(name, FILES);
    let mut player = Player::new(&project, story);
    let mut out = vec![player.next()];
    while out.last().unwrap() != "ended" {
        let reply = match out.last().unwrap().starts_with("with") {
            true => Reply::Advance,
            false if out.last().unwrap().starts_with("menu") => Reply::Choose(0),
            false => Reply::Continue,
        };
        out.push(player.after(reply));
    }
    out
}

#[test]
fn with_waits_for_its_transition() {
    let story = "\
label start:
    \"A.\"
    scene Room with dissolve
    \"B.\"
    with Fade(0.5, 1, 0.25, color=\"#fff\")
    with None
    \"C.\"
    with Dissolve(0)
    \"D.\"
";
    let expected = [
        "A.",
        "with 0.5 | All: dissolve 0.5 old new",
        "B.",
        "with 1.75 | All: [dissolve 0.5 old [1.0, 1.0, 1.0, 1.0], rest 1 [1.0, 1.0, 1.0, 1.0], \
         dissolve 0.25 [1.0, 1.0, 1.0, 1.0] new]",
        "C.",
        "D.",
        "ended",
    ];
    assert_eq!(all("with", story), expected);
}

#[test]
fn a_transition_starts_from_what_with_none_left() {
    let _alone = alone();
    let project = Project::new("none", FILES);
    let story = "\
screen note():
    text \"Note\"
label start:
    \"A.\"
    scene Room
    show screen note with dissolve
    \"B.\"
    scene Yard
    with None
    scene Room
    \"C.\"
";
    let mut player = Player::new(&project, story);
    assert_eq!(player.next(), "A.");
    // The room shows before the note dissolves into it.
    assert_eq!(player.after(Reply::Continue), "with 0");
    assert_eq!(player.stage, "Room");
    // The game can be saved then too.
    player.story.reply(Reply::Save);
    assert!(matches!(player.story.next_event(), Some(Event::Saved(Ok(_)))));
    assert_eq!(player.after(Reply::Advance), "with 0.5 | All: dissolve 0.5 old new");
    assert_eq!(player.after(Reply::Advance), "B.");
    // With no transition after it nothing of the yard is seen.
    assert_eq!(player.after(Reply::Continue), "C.");
    assert_eq!(player.stage, "Room");
}

#[test]
fn lines_menus_and_screens_show_with_theirs() {
    let story = "\
screen asks():
    textbutton \"Yes\" action Return()
label start:
    \"A.\" with dissolve
    menu:
        with pixellate
        \"B\":
            pass
    call screen asks with vpunch
    show screen asks with wipeleft
    hide screen asks with pushup
    \"C.\"
";
    let expected = [
        "A. | All: dissolve 0.5 old new",
        "menu | All: pixellate 5",
        "asks | All: shake 0.275",
        "with 1 | All: move new over old",
        "with 1 | All: move new over old",
        "C.",
        "ended",
    ];
    assert_eq!(all("lines", story), expected);
}

#[test]
fn a_transition_is_what_a_function_makes_of_two_pictures() {
    let _alone = alone();
    let project = Project::new("made", FILES);
    let story = "\
init python:
    def slow(old_widget, new_widget):
        return Dissolve(3, old_widget=old_widget, new_widget=new_widget, time_warp=_warper.ease)
define iris = ImageDissolve(\"iris.png\", 1.0, 64, reverse=True)
define logo = MultipleTransition([False, Dissolve(0.5), \"iris.png\", Pause(1), \"iris.png\", dissolve, True])
define both = ComposeTransition(dissolve, before=blinds, after=slideright)
label start:
    with slow
    with iris
    with logo
    with both
    with {\"master\": dissolve, \"screens\": fade}
    \"A.\"
    with squares
";
    let mut player = Player::new(&project, story);
    assert_eq!(player.next(), "with 3 | All: dissolve 3 old new");
    let Change::Dissolve { pace, .. } = &player.changes[&Layer::All] else {
        panic!()
    };
    assert!(pace.at(0.25) < 0.2 && (pace.at(0.5) - 0.5).abs() < 1e-6, "{pace:?}");
    assert_eq!(player.after(Reply::Advance), "with 1 | All: shape 1 old new");
    let Change::Shape { by, ramp, reverse, .. } = &player.changes[&Layer::All] else {
        panic!()
    };
    let file = Mask::File {
        file: "Story/images/iris.png".into(),
        tile: false,
    };
    assert_eq!((by, *ramp, *reverse), (&file, 64.0, true));
    let logo = "Story/images/iris.png";
    assert_eq!(
        player.after(Reply::Advance),
        format!("with 2 | All: [dissolve 0.5 old {logo}, rest 1 {logo}, dissolve 0.5 {logo} new]")
    );
    assert_eq!(
        player.after(Reply::Advance),
        "with 0.5 | All: dissolve 0.5 shape 1 old new move new over old"
    );
    // Those of single layers do not hold the story.
    let line = player.after(Reply::Advance);
    assert!(
        line.starts_with("A. | Picture: dissolve 0.5 old new | Screens: [dissolve"),
        "{line}"
    );
    assert_eq!(player.after(Reply::Continue), "with 1 | All: shape 1 old new");
    let Change::Shape { by, .. } = &player.changes[&Layer::All] else {
        panic!()
    };
    assert_eq!(
        by,
        &Mask::Pattern {
            pattern: Pattern::Squares
        }
    );
}

#[test]
fn the_player_may_want_none_and_python_can_ask() {
    let story = "\
define seen = []
init python:
    def through(trans, paired):
        seen.append((trans, paired))
        return trans
define config.with_callback = through
label start:
    \"A.\"
    $ renpy.transition(dissolve)
    $ now = renpy.get_transition() is dissolve
    \"B. [now]\"
    $ early = renpy.with_statement(dissolve)
    \"C. [early]\"
    scene Room with fade
    $ last = seen[-2:] == [(None, fade), (fade, None)]
    \"D. [last]\"
    $ preferences.transitions = 0
    with dissolve
    $ renpy.with_statement(dissolve, always=True)
    \"E.\" with dissolve
";
    let expected = [
        "A.",
        "B. True | All: dissolve 0.5 old new",
        "with 0.5 | All: dissolve 0.5 old new",
        "C. False",
        "with 1 | All: [dissolve 0.5 old [0.0, 0.0, 0.0, 1.0], dissolve 0.5 [0.0, 0.0, 0.0, 1.0] new]",
        "D. True",
        "with 0.5 | All: dissolve 0.5 old new",
        "E.",
        "ended",
    ];
    assert_eq!(all("wants", story), expected);
}

#[test]
fn going_back_shows_at_once() {
    let _alone = alone();
    let project = Project::new("back", FILES);
    let story = "label start:\n    \"A.\"\n    with dissolve\n    \"B.\"\n    with dissolve\n    \"C.\"\n";
    let mut player = Player::new(&project, story);
    assert_eq!(player.next(), "A.");
    assert_eq!(player.after(Reply::Continue), "with 0.5 | All: dissolve 0.5 old new");
    // A click ends it early.
    assert_eq!(player.after(Reply::Continue), "B.");
    assert_eq!(player.after(Reply::Rollback), "A.");
    assert_eq!(player.after(Reply::Continue), "with 0.5 | All: dissolve 0.5 old new");
}

#[test]
fn the_last_transition_goes_to_the_main_menu() {
    let _alone = alone();
    let project = Project::new("end", FILES);
    let mut player = Player::new(
        &project,
        "define config.end_game_transition = dissolve\nlabel start:\n    \"A.\"\n",
    );
    player.next();
    assert_eq!(player.after(Reply::Continue), "ended");
    let (how, change) = player.ended.take().unwrap();
    assert_eq!((how, change.map(|c| c.seconds())), (Ending::Over, Some(0.5)));
}

#[test]
fn the_menus_have_theirs() {
    let _alone = alone();
    let project = Project::new("menus", FILES);
    let story = "\
define config.enter_transition = dissolve
define config.exit_transition = pixellate
label start:
    \"A.\"
";
    let mut player = Player::new(&project, story);
    assert_eq!(player.next(), "A.");
    assert_eq!(player.act("game_menu"), "A. (held) | All: dissolve 0.5 old new");
    assert_eq!(player.act("game_menu"), "A. | All: pixellate 5");
}

#[test]
fn a_wrong_transition_is_told_where_it_is() {
    let _alone = alone();
    for (n, (line, wrong)) in [
        ("with \"dissolve\"", "'dissolve' is not a transition."),
        ("with Dissolve(\"1\")", "The time of a transition is a number, not '1'."),
        ("with ImageDissolve(\"no.png\", 1)", "There is no picture 'no.png'."),
        (
            "with CropMove(1, \"sideways\")",
            "'sideways' is not a way this transition moves",
        ),
    ]
    .into_iter()
    .enumerate()
    {
        let project = Project::new(&format!("wrong{n}"), FILES);
        let story = Story::start(
            project.script(&format!("label start:\n    \"A.\"\n    {line}\n")),
            &trusted(),
            options(&project.0),
        );
        let error = loop {
            match story.next_event().unwrap() {
                Event::Interact { .. } => story.reply(Reply::Continue),
                Event::Failed { error, .. } => break error,
                _ => {}
            }
        };
        assert!(error.message.contains(wrong), "{}", error.message);
        assert_eq!(error.line, 3);
    }
}

#[test]
fn a_save_keeps_the_transitions_a_game_holds() {
    let _alone = alone();
    let project = Project::new("save", FILES);
    let story = "\
default mine = [dissolve, Fade(1, 0, 1, color=\"#fff\"), Dissolve(1, time_warp=_warper.easein), blinds, vpunch,
    MultipleTransition([False, dissolve, \"iris.png\", pixellate, True]), CropMove(1, \"irisin\"), PushMove(1, \"pushup\")]
define config.after_load_transition = pixellate
label start:
    $ mine.append(wipeleft)
    \"A.\"
    with mine[2]
    $ same = mine[0] == dissolve and mine[8] == wipeleft and mine[8] != wiperight
    \"[same]\"
";
    let saved = project.play(story, &[Reply::Save]).saves.remove(0).unwrap();
    let mut player = Player::new(&project, story);
    player.story = Story::load(project.script(story), &saved, &trusted(), with_scenes(&project)).unwrap();
    assert_eq!(player.next(), "A. | All: pixellate 5");
    assert_eq!(player.after(Reply::Continue), "with 1 | All: dissolve 1 old new");
    let Change::Dissolve { pace, .. } = &player.changes[&Layer::All] else {
        panic!()
    };
    assert!(pace.at(0.5) > 0.6, "{pace:?}");
    assert_eq!(player.after(Reply::Advance), "True");
}
