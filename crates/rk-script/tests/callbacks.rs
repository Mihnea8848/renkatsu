// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The functions a story gives to be told what happens in the game.

mod common;

use common::{alone, options, play, trusted, Played, Project};
use rk_script::{Ending, Event, Opening, Reply, Story, StoryOptions};

/// `note` writes down what a function is told, in `told`.
const HEAD: &str = "\
default told = []
init python:
    def note(*args):
        store.told.append(\" \".join(str(a) for a in args))
";

fn fine(played: Played) -> Vec<String> {
    if let Some(e) = &played.failure {
        panic!("{}:{}: {}\n{}", e.file, e.line, e.message, e.traceback);
    }
    played.lines
}

fn with(name: &str, story: &str, replies: &[Reply], change: impl Fn(&mut StoryOptions)) -> Vec<String> {
    let _alone = alone();
    let project = Project::new(name, &[]);
    let mut options = options(&project.0);
    change(&mut options);
    let script = project.script(&format!("{HEAD}{story}"));
    fine(play(Story::start(script, &trusted(), options), replies))
}

fn run(name: &str, story: &str) -> Vec<String> {
    with(name, story, &[], |_| {})
}

#[test]
fn the_start_and_labels_are_told() {
    let story = "\
define config.start_callbacks = [lambda: note('started', store.main_menu)]
define config.after_default_callbacks = [lambda: note('defaults')]
define config.label_callback = lambda name, abnormal: note(name, abnormal)
define config.label_callbacks = [lambda name, abnormal: note('too', name)]
label start:
    call inner from after_inner
    jump last
label inner:
    return
label last:
    pass
label below:
    \"[told]\"
";
    let told = "['defaults', 'started False', 'start True', 'too start', 'inner True', 'too inner', \
                'after_inner False', 'too after_inner', 'last True', 'too last', 'below False', 'too below']";
    assert_eq!(run("labels", story), [told]);
    let from = |label: &'static str| move |o: &mut StoryOptions| o.from = Some(label.into());
    assert_eq!(
        with("labels-from", story, &[], from("below")),
        ["['defaults', 'started False', 'below True', 'too below']"]
    );
    // On the way to a line too, as what they do is part of the story.
    let at = |o: &mut StoryOptions| o.from_line = Some(("Story/script.rks".into(), 19));
    assert_eq!(with("labels-line", story, &[], at), [told]);
}

#[test]
fn a_function_told_of_the_start_can_say_things_and_go_elsewhere() {
    let story = |does: &str| {
        format!(
            "init python:\n    def begins():\n        renpy.say(None, 'First.')\n        {does}\n    \
             config.start_callbacks.append(begins)\nlabel start:\n    \"Start.\"\n    return\nlabel other:\n    \
             \"Other.\"\n    return\n"
        )
    };
    assert_eq!(run("begins", &story("pass")), ["First.", "Start."]);
    assert_eq!(run("begins-jump", &story("renpy.jump('other')")), ["First.", "Other."]);
    assert_eq!(
        run("begins-call", &story("renpy.call('other')")),
        ["First.", "Other.", "Start."]
    );
    // Going back in it says it again.
    let back = [Reply::Continue, Reply::Rollback];
    assert_eq!(
        with("begins-back", &story("renpy.say(None, 'Second.')"), &back, |_| {}),
        ["First.", "Second.", "First.", "Second.", "Start."]
    );
}

#[test]
fn a_label_s_function_can_go_elsewhere() {
    let story = "\
init python:
    def reached(name, abnormal):
        if name == 'closed':
            renpy.jump('garden')
    config.label_callbacks.append(reached)
label start:
    jump closed
label closed:
    \"Closed.\"
label garden:
    \"The garden.\"
";
    assert_eq!(run("closed", story), ["The garden."]);
}

#[test]
fn scenes_statements_and_python_are_told() {
    let story = "\
define config.scene_callbacks = [lambda layer: note('scene', layer, renkatsu.current_scene())]
define config.statement_callbacks = [lambda name: note(name)]
define config.python_callbacks = [lambda: note('ran')]
label start:
    scene school yard
    $ a = 1
    $ renkatsu.scene('school yard')
    if a:
        pass
    menu:
        \"Which?\"
        \"[told]\":
            pass
    pause 1
    \"[told]\"
";
    let replies = [Reply::Choose(0)];
    let played = with("scenes", story, &replies, |o| {
        o.scenes = ["school yard".to_owned()].into()
    });
    let first = "['label', 'scene', 'scene master school yard', 'python', 'ran', 'python', \
                 'scene master school yard', 'ran', 'if', 'pass', 'menu-with-caption', 'pass', 'pause', 'say']";
    assert_eq!(played.last().unwrap(), first);
}

#[test]
fn what_is_said_can_be_changed_and_is_told() {
    let story = "\
init python:
    def arguments(who, *args, **kwargs):
        note(who.name, kwargs.get('interact'))
        kwargs['what_suffix'] = '!'
        return args, kwargs
    def choices(*args, **kwargs):
        note(args, sorted(kwargs))
        return (), {}
    config.say_arguments_callback = arguments
    config.menu_arguments_callback = choices
    config.say_menu_text_filter = lambda text: text.replace('...', '\u{2026}')
    config.history_callbacks.append(lambda entry: note(entry.what))
define r = Character('Rin')
label start:
    r \"Well...\"
    menu (1, two=2):
        \"Go...\":
            pass
    $ config.say_arguments_callback = None
    \"[told]\"
";
    let replies = [Reply::Continue, Reply::Choose(0)];
    let lines = with("said", story, &replies, |_| {});
    assert_eq!(lines[0], "Well\u{2026}");
    assert_eq!(lines[1], "['Rin True', 'Well\u{2026}!', \"(1,) ['two']\"]");
}

/// What a character's function was told, for a line answered with these.
fn heard(name: &str, line: &str, replies: &[Reply]) -> Vec<String> {
    let story = format!(
        "\
init python:
    def hears(event, interact=True, what='', start=None, end=None, delay=None, last_segment=None, who='', **kwargs):
        note(event, who, start, end, delay, last_segment)
define r = Character('Rin', callback=hears, cb_who='rin')
label start:
    {line}
    $ told = '; '.join(told)
    \"[told!q]\"
"
    );
    let lines = with(name, &story, replies, |_| {});
    lines.last().unwrap().split("; ").map(str::to_owned).collect()
}

#[test]
fn a_line_is_told_as_it_appears() {
    let whole = [
        "begin rin None None None None",
        "show rin 0 3 None True",
        "show_done rin 0 3 None True",
        "slow_done rin 0 3 None True",
        "end rin None None None None",
    ];
    assert_eq!(heard("line", "r \"Hi.\"", &[]), whole);
    // The game tells when it is all there; that is told once.
    let shown = |part, whole| Reply::Shown { part, whole };
    assert_eq!(
        heard(
            "line-shown",
            "r \"Hi.\"",
            &[shown(0, true), shown(0, true), Reply::Continue]
        ),
        whole
    );
    // In parts, whatever the game tells of.
    let parts = [
        "begin rin None None None None",
        "show rin 0 3 None False",
        "show_done rin 0 3 None False",
        "slow_done rin 0 3 None False",
        "show rin 3 13 0.5 False",
        "show_done rin 3 13 0.5 False",
        "slow_done rin 3 13 0.5 False",
        "show rin 13 25 None True",
        "show_done rin 13 25 None True",
        "slow_done rin 13 25 None True",
        "end rin None None None None",
    ];
    let line = "r \"One{w} {b}two{w=0.5}{/b}.\"";
    let every = [
        shown(0, true),
        shown(1, false),
        shown(1, true),
        shown(2, false),
        shown(2, true),
    ];
    let some = [shown(1, true), shown(7, true)];
    for (i, replies) in [&every[..], &some, &[]].into_iter().enumerate() {
        assert_eq!(heard(&format!("parts-{i}"), line, replies), parts, "{replies:?}");
    }
    // Nothing waits before {fast}.
    let fast = heard("fast", "r \"One{w} two{fast}!{nw}\"", &[]);
    assert_eq!(fast[1], "show rin 10 21 0 True");
    assert_eq!(fast.len(), 5);
}

#[test]
fn every_line_is_told_and_the_game_is_asked_to_follow_it() {
    let _alone = alone();
    let story = format!(
        "{HEAD}\
init python:
    def every(event, **kwargs):
        if event == 'slow_done':
            store.done += 1
            renkatsu.scene('yard')
    config.all_character_callbacks.append(every)
default done = 0
label start:
    \"One.\"
    \"Done [done].\"
"
    );
    let project = Project::new("follow", &[]);
    let story = Story::start(project.script(&story), &trusted(), options(&project.0));
    let mut got = Vec::new();
    let mut told = false;
    while let Some(event) = story.next_event() {
        if let Event::Interact {
            follows, again, stage, ..
        } = event
        {
            got.push((follows, again, stage.scene.is_some()));
            told = !told;
            story.reply(match told {
                true => Reply::Shown { part: 0, whole: true },
                false => Reply::Continue,
            });
        }
    }
    // What its function did shows at once.
    assert_eq!(got[..2], [(true, false, false), (true, true, false)]);
    assert_eq!(got.len(), 4);
}

#[test]
fn what_they_did_goes_back_with_the_story() {
    let story = "\
default rooms = 0
init python:
    def reached(name, abnormal):
        store.rooms += 1
    config.label_callbacks.append(reached)
label start:
    \"In [rooms].\"
label hall:
    \"In [rooms].\"
    \"Still [rooms].\"
";
    let replies = [Reply::Continue, Reply::Rollback, Reply::Continue];
    assert_eq!(
        with("back", story, &replies, |_| {}),
        ["In 1.", "In 2.", "In 1.", "In 2.", "Still 2."]
    );
}

#[test]
fn loading_and_saving_are_told() {
    let _alone = alone();
    let story = format!(
        "{HEAD}\
default loads = 0
init python:
    def loaded():
        store.loads += 1
        note('loaded')
    config.after_load_callbacks.append(loaded)
    config.start_callbacks.append(lambda: note('started'))
    config.save_json_callbacks.append(lambda info: info.update(chapter=3))
    config.save_callbacks.append(lambda slot: note('saved', slot))
label start:
    \"One.\"
    $ renpy.save('1-1')
    \"[told]\"
    \"Loaded [loads].\"
"
    );
    let project = Project::new("loads", &[]);
    let options = || StoryOptions {
        saves: Some(project.0.join("saves")),
        ..options(&project.0)
    };
    let start = Story::start(project.script(&story), &trusted(), options());
    let played = play(start, &[Reply::Continue, Reply::Save, Reply::Continue]);
    let save = played.saves[0].clone().unwrap();
    assert_eq!(fine(played), ["One.", "['started', 'saved 1-1']", "Loaded 0."]);
    // It goes on from the statement after the last answer, which saves again.
    let again = Story::load(project.script(&story), &save, &trusted(), options()).unwrap();
    assert_eq!(
        fine(play(again, &[])),
        ["['started', 'loaded', 'saved 1-1']", "Loaded 1."]
    );
    let info = rk_script::SaveFile::from_bytes(&save).unwrap().meta.info;
    assert_eq!(info["chapter"], 3);
}

#[test]
fn quitting_is_told_and_an_error_there_does_not_stop_it() {
    let _alone = alone();
    let story = "\
init python:
    def quits():
        persistent.quit = (persistent.quit or 0) + 1
        raise Exception('no')
    config.quit_callbacks.append(quits)
label start:
    \"Quit [persistent.quit].\"
    $ renpy.quit()
";
    let project = Project::new("quits", &[]);
    for told in ["Quit None.", "Quit 1."] {
        let mut options = options(&project.0);
        options.persistent = Some(project.0.join("persistent"));
        let game = Story::start(project.script(story), &trusted(), options);
        assert!(matches!(game.next_event(), Some(Event::Interact { interaction, .. })
            if format!("{interaction:?}").contains(told)));
        game.reply(Reply::Continue);
        assert!(matches!(
            game.next_event(),
            Some(Event::Ended { how: Ending::Quit, .. })
        ));
        drop(game);
    }
}

#[test]
fn waiting_is_told_before_the_screens_are_made() {
    let story = "\
default waits = 0
default starts = 0
init python:
    def waits_again():
        store.waits += 1
    def waits_first():
        store.starts += 1
    config.interact_callbacks.append(waits_again)
    config.start_interact_callbacks.append(waits_first)
label start:
    \"One.\"
    pause
    \"[starts] [waits]\"
";
    // An answer that changes nothing lets the game wait again.
    let replies = [Reply::RollForward, Reply::Continue];
    assert_eq!(with("waits", story, &replies, |_| {}), ["One.", "One.", "2 3"]);
}

#[test]
fn the_main_menu_comes_after_the_start_is_told() {
    let story = "\
define config.start_callbacks = [lambda: note('started')]
label splashscreen:
    \"[told]\"
    return
label main_menu:
    return
label start:
    \"[told]\"
";
    let lines = with("menu", story, &[], |o| o.opening = Opening::Game);
    assert_eq!(lines, ["['started']", "['started']"]);
}
