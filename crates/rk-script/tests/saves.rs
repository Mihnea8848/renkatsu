// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Saves: a story saved at one place goes on from there when loaded, also
//! after the script changed, and a save can not run code.

mod common;

use std::sync::Arc;

use rk_script::{Event, Interaction, Reply, SaveFile, SaveMeta, Script, StmtId, Story, StoryOptions, Trusted};

fn trusted() -> Trusted {
    Trusted::assume("tests")
}

fn script(text: &str) -> Arc<Script> {
    let script = common::load([("game/script.rks", text)]);
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    Arc::new(script)
}

/// Plays a story, answering with `replies`, then Continue and each menu's
/// first choice. Returns the say lines and menus it showed, and the saves
/// it made.
fn drive(story: Story, replies: &[Reply]) -> (Vec<String>, Vec<Vec<u8>>) {
    let mut replies = replies.iter().cloned();
    let mut out = Vec::new();
    let mut saves = Vec::new();
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { interaction, .. } => {
                let answer = match interaction {
                    Interaction::Menu { .. } => Reply::Choose(0),
                    _ => Reply::Continue,
                };
                out.push(match interaction {
                    Interaction::Say { who, what, .. } => format!("{}: {what}", who.as_deref().unwrap_or("-")),
                    Interaction::Menu { choices } => format!("menu {choices:?}"),
                    Interaction::Pause { .. } => "pause".into(),
                    Interaction::Timeline { until } => format!("timeline wait {until:?}"),
                    Interaction::Screen { name } => format!("screen {name}"),
                    Interaction::With { seconds } => format!("with {seconds}"),
                });
                story.reply(replies.next().unwrap_or(answer));
            }
            Event::Saved(save) => {
                saves.push(save.expect("the save failed"));
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Loaded { fallback } => out.push(format!("loaded {fallback:?}")),
            Event::Picture { .. } => {}
            Event::Load { file } => out.push(format!("load {}", file.file_name().unwrap().display())),
            Event::Frame(_) => {}
            Event::RolledBack => out.push("rolled back".into()),
            Event::Ended { .. } => out.push("ended".into()),
            Event::Failed { error, .. } => out.push(format!("failed: {}", error.message)),
        }
    }
    (out, saves)
}

/// Plays `text` from the start: Continue `before` times, then saves and
/// stops. Returns the save.
fn save_after(text: &str, before: usize) -> Vec<u8> {
    let mut replies = vec![Reply::Continue; before];
    replies.extend([Reply::Save, Reply::Stop]);
    let (told, saves) = drive(
        Story::start(script(text), &trusted(), StoryOptions::default()),
        &replies,
    );
    assert_eq!(saves.len(), 1, "{told:?}");
    saves.into_iter().next().unwrap()
}

fn load(text: &str, save: &[u8]) -> Vec<String> {
    drive(
        Story::load(script(text), save, &trusted(), StoryOptions::default()).unwrap(),
        &[],
    )
    .0
}

const STORY: &str = r#"init python:
    class Bag(object):
        def __init__(self):
            self.things = []
        def add(self, thing):
            self.things.append(thing)
default points = 0
default bag = Bag()
default seen = {"start"}
label start:
    $ points += 1
    $ bag.add("key")
    "One. [points] [bag.things]"
    call trip
    "Home. [points] [bag.things] [seen]"
    return
label trip:
    $ points += 10
    $ bag.add("map")
    $ seen.add("trip")
    "Trip. [points] [bag.things]"
    $ points += 100
    "Still away. [points]"
    return
"#;

#[test]
fn a_loaded_save_goes_on_where_it_was_saved() {
    let (full, _) = drive(Story::start(script(STORY), &trusted(), StoryOptions::default()), &[]);
    assert_eq!(full.len(), 5, "{full:?}");
    // Saved at "Still away.", inside the call.
    let save = save_after(STORY, 2);
    let meta = SaveFile::from_bytes(&save).unwrap().meta;
    assert_eq!(meta.line, "\"Still away. [points]\"");
    assert_eq!(meta.python, "3.12.16");
    let loaded = load(STORY, &save);
    assert_eq!(loaded[0], "loaded Exact");
    // The rest plays as it did, the call returning to "Home.". A set's
    // order can differ between runs.
    let same = |lines: &[String]| -> Vec<String> {
        lines
            .iter()
            .map(|l| l.replace("{'trip', 'start'}", "{'start', 'trip'}"))
            .collect()
    };
    assert_eq!(same(&loaded[1..]), same(&full[2..]), "{loaded:?}");
    // Ren'Py shows a set made in script code this way too.
    assert!(
        loaded[2].starts_with("-: Home. 111 ['key', 'map'] RevertableSet({"),
        "{loaded:?}"
    );
    assert!(loaded[2].contains("'trip'"), "{loaded:?}");
}

#[test]
fn a_script_that_saves_goes_on_after_the_last_answer() {
    let text = "label start:\n    \"One.\"\n    pause 1.0\n    pause 2.0\n    $ renpy.save('1-1')\n    \"Two.\"\n";
    let folder = std::env::temp_dir().join(format!("rk-script-saves-{}", std::process::id()));
    let options = || StoryOptions {
        saves: Some(folder.clone()),
        ..StoryOptions::default()
    };
    drive(Story::start(script(text), &trusted(), options()), &[]);
    let save = std::fs::read(folder.join("1-1.rksave")).unwrap();
    let load = |text: &str| drive(Story::load(script(text), &save, &trusted(), options()).unwrap(), &[]).0;
    // Pauses that end by themselves are played again.
    assert_eq!(load(text), ["loaded Exact", "pause", "pause", "-: Two.", "ended"]);
    // Without the pause before it, it goes on where it was saved.
    let changed = text.replace("    pause 2.0\n", "");
    assert_eq!(load(&changed), ["loaded Exact", "-: Two.", "ended"]);
    std::fs::remove_dir_all(&folder).unwrap();
}

#[test]
fn rollback_works_after_a_load() {
    let save = save_after(STORY, 2);
    let (out, _) = drive(
        Story::load(script(STORY), &save, &trusted(), StoryOptions::default()).unwrap(),
        &[Reply::Rollback],
    );
    assert_eq!(
        out[..4],
        [
            "loaded Exact",
            "-: Still away. 111",
            "rolled back",
            "-: Trip. 11 ['key', 'map']"
        ]
    );
}

#[test]
fn an_edited_line_goes_on_from_the_line_before() {
    let save = save_after(STORY, 2);
    // The loaded story goes on from the statement after the last answer:
    // a change there or after it is simply played.
    let edited = STORY.replace("\"Still away. [points]\"", "\"Still far away. [points]\"");
    assert_eq!(load(&edited, &save)[..2], ["loaded Exact", "-: Still far away. 111"]);
    // That statement is gone: back at "Trip.", with the points it had there.
    let edited = STORY.replace("$ points += 100", "$ points += 200");
    assert_eq!(
        load(&edited, &save)[..3],
        ["loaded Earlier", "-: Trip. 11 ['key', 'map']", "-: Still away. 211"]
    );
}

#[test]
fn new_defaults_run_after_a_load_and_old_ones_do_not() {
    let save = save_after(STORY, 2);
    let edited = STORY
        .replace("default points = 0", "default points = 0\ndefault coins = 5")
        .replace("\"Home. [points]", "\"Home. [coins] [points]");
    let out = load(&edited, &save);
    assert!(out[2].starts_with("-: Home. 5 111 "), "{out:?}");
}

#[test]
fn after_load_runs_before_the_story_goes_on() {
    let save = save_after(STORY, 2);
    let edited = format!("{STORY}label after_load:\n    \"Welcome back. [points]\"\n    return\n");
    // after_load runs before `$ points += 100` runs again.
    assert_eq!(
        load(&edited, &save)[..3],
        ["loaded Exact", "-: Welcome back. 11", "-: Still away. 111"]
    );
}

#[test]
fn a_rewritten_label_starts_again() {
    // The log has an entry at the label itself: Ren'Py's rule goes back there.
    let text = "label start:\n    \"A.\"\n    $ x = 1\n    \"B. [x]\"\n";
    let save = save_after(text, 1);
    let out = load("label start:\n    \"A2.\"\n    $ x = 2\n    \"B2. [x]\"\n", &save);
    assert_eq!(out, ["loaded Earlier", "-: A2.", "-: B2. 2", "ended"]);
    // Reached by a jump, with everything before it gone: the label starts again.
    // The state is the newest entry's, from before `$ x = 5` ran.
    let text = "label start:\n    $ x = 0\n    \"A.\"\n    $ x = 5\n    jump next\nlabel next:\n    $ x += 1\n    \"B. [x]\"\n";
    let save = save_after(text, 1);
    let out = load("label next:\n    $ x += 2\n    \"B2. [x]\"\n", &save);
    assert_eq!(out, ["loaded LabelStart", "-: B2. 2", "ended"]);
}

#[test]
fn a_lost_label_goes_to_the_load_failed_label() {
    let save = save_after("label start:\n    \"A.\"\n    \"B.\"\n", 1);
    let edited = "define config.load_failed_label = \"recover\"\nlabel begin:\n    \"New.\"\nlabel recover:\n    \"Recovered.\"\n";
    assert_eq!(load(edited, &save), ["loaded FailedLabel", "-: Recovered.", "ended"]);
    let out = load("label begin:\n    \"New.\"\n", &save);
    assert_eq!(out.len(), 1, "{out:?}");
    assert!(
        out[0].starts_with("failed: Exception: Couldn't find a place to stop rolling back"),
        "{out:?}"
    );
}

/// A save holding `pickle` as its state.
fn forged(pickle: &[u8]) -> Vec<u8> {
    SaveFile {
        meta: SaveMeta {
            statement: StmtId::new("start"),
            line: String::new(),
            renkatsu: String::new(),
            python: String::new(),
            info: Default::default(),
        },
        state: pickle.to_vec(),
    }
    .to_bytes()
}

#[test]
fn a_save_can_not_run_code() {
    let text = "init python:\n    def helper():\n        return 1\nlabel start:\n    \"A.\"\n";
    let cases: [(&[u8], &str); 5] = [
        // os.system("echo pwned"), as a pickle made with pickle.dumps would.
        (b"\x80\x04\x95\x1e\x00\x00\x00\x00\x00\x00\x00\x8c\x02os\x94\x8c\x06system\x94\x93\x94\x8c\necho pwned\x94\x85\x94R\x94.", "a save may not use os.system"),
        // builtins.eval, in protocol 0.
        (b"cbuiltins\neval\n(S'1'\ntR.", "a save may not use builtins.eval"),
        // A function the story defined: it may be named, never called.
        (b"cstore\nhelper\n(tR.", "a save may not call"),
        // Something a store variable points to, not defined there.
        (b"cstore\nrenpy\n.", "a save may not use store.renpy"),
        // Allowed values, but not a save.
        (b"\x80\x04K\x01.", "this is not a Renkatsu save"),
    ];
    for (pickle, message) in cases {
        let out = load(text, &forged(pickle));
        assert_eq!(out.len(), 1, "{out:?}");
        assert!(out[0].contains(message), "{out:?}");
    }
    assert!(Story::load(script(text), b"not a save", &trusted(), StoryOptions::default()).is_err());
}

/// A story whose second line uses values set before the first, one of them
/// by a save someone else made.
fn story_with(value: &str, line: &str) -> String {
    format!(
        "init python:\n    def ran():\n        global runs\n        runs += 1\n        return \"ran\"\ndefault runs = 0\n\
         label start:\n    $ value = {value}\n    \"A.\"\n    \"B.\"\n    {line}\n    \"Runs [runs].\"\n    return\n"
    )
}

#[test]
fn text_from_a_save_runs_no_code() {
    // What the other person's story put in the save, and the line of the
    // player's own story that uses it.
    let cases = [
        (r#"Character("[ran()]")"#, r#"value "Hi.""#),
        (r#"Character("ran()", dynamic=True)"#, r#"value "Hi.""#),
        (r#"Character("Ann").copy("[ran()]")"#, r#"value "Hi.""#),
        (r#""[ran()]""#, r#"$ Character(value)("Hi.")"#),
        (r#""ran()""#, r#"$ Character(value, dynamic=True)("Hi.")"#),
        (r#""[ran()]""#, r#""[value!i]""#),
        (r#""[ran()]""#, r#"$ narrator(value)"#),
        (r#""[ran()]""#, r#"$ renpy.say(None, value)"#),
        (r#""[ran()]""#, r#"$ narrator(renpy.substitute(value))"#),
        (r#""[ran()]""#, r#"$ renpy.display_menu([(value, 1)])"#),
    ];
    let mut ran = Vec::new();
    for (value, line) in cases {
        let save = save_after(&story_with(value, line), 1);
        let out = load(&story_with("None", line), &save);
        assert_eq!(out[..2], ["loaded Exact", "-: B."], "{line}");
        if out[out.len() - 2..] != ["-: Runs 0.", "ended"] {
            ran.push((value, line, out));
        }
    }
    assert!(ran.is_empty(), "{ran:#?}");
    // It shows as it is written.
    let line = "value \"Hi.\"";
    let save = save_after(&story_with(r#"Character("Ann [ran()]")"#, line), 1);
    assert_eq!(load(&story_with("None", line), &save)[2], "Ann [ran()]: Hi.");
}

#[test]
fn the_last_speaker_of_a_save_runs_no_code() {
    let story = |set: &str| {
        format!(
            "init python:\n    def ran():\n        global runs\n        runs += 1\n        return narrator\n    def fill():\n        {set}\ndefault runs = 0\n\
             default people = [Character(\"Ann\"), Character(\"Bea\")]\n\
             label start:\n    window show None\n    people[len(people) - 1] \"A.\"\n    $ fill()\n    pause\n    pause\n    extend \" More.\"\n    \"Runs [runs].\"\n    return\n"
        )
    };
    let theirs = story("store._last_say_who = 'ran()'");
    let ours = story("pass");
    let out = load(&ours, &save_after(&theirs, 2));
    assert_eq!(
        out[..],
        ["loaded Exact", "pause", "-: A.{fast} More.", "-: Runs 0.", "ended"]
    );
    // A speaker that a line of the story names goes on speaking.
    let out = load(&ours, &save_after(&ours, 2));
    assert_eq!(out[2], "Bea: A.{fast} More.");
}

#[test]
fn code_the_scripts_hold_runs_in_text_after_a_load_too() {
    let text = r#"init python:
    def shout(text, mark="!"):
        return text.upper() + mark
default who = "Ann"
default later = "[shout(who)] again"
label start:
    # It's a comment, with one quote.
    $ a = Character("[who.upper()]")
    $ b = Character("shout(who)", dynamic=True)
    $ c = Character("%s [shout( who )]" % "Miss")
    $ d = a.copy()
    $ e = Character('[shout(who, "\x3f")]')
    $ f = Character("""[shout(who, mark='"')]""")
    $ g = Character("[" + "who" + "]")
    "A."
    "B."
    a "Hi [who.lower()]."
    b "Hi [shout(\"you\")]."
    c "Hi [later!i]."
    d "Hi."
    e "Hi."
    f "Hi."
    g "Hi [len(who)=]."
    menu:
        "Go, [who.lower()]":
            return
"#;
    let expected = [
        "ANN: Hi ann.",
        "ANN!: Hi YOU!.",
        "Miss ANN!: Hi ANN! again.",
        "ANN: Hi.",
        "ANN?: Hi.",
        "ANN\": Hi.",
        "Ann: Hi len(who)=3.",
        "menu [\"Go, ann\"]",
        "ended",
    ];
    let (played, _) = drive(Story::start(script(text), &trusted(), StoryOptions::default()), &[]);
    assert_eq!(played[2..], expected);
    let out = load(text, &save_after(text, 1));
    assert_eq!(out[2..], expected);
}

#[test]
fn a_called_label_starting_again_still_returns() {
    let text = "label start:\n    \"A.\"\n    jump hub\nlabel hub:\n    call sub\n    \"Back in hub.\"\n    return\nlabel sub:\n    $ y = 1\n    \"In sub. [y]\"\n    return\n";
    let save = save_after(text, 1);
    // `start` is gone, and `sub` was rewritten: `sub` starts again, inside
    // the call made in `hub`.
    let edited = "label hub:\n    call sub\n    \"Back in hub.\"\n    return\nlabel sub:\n    $ y = 2\n    \"In sub. [y]\"\n    return\n";
    assert_eq!(
        load(edited, &save),
        ["loaded LabelStart", "-: In sub. 2", "-: Back in hub.", "ended"]
    );
}

#[test]
fn saves_drop_changes_only_no_rollback_objects_reach() {
    // `holder` does not roll back, so neither does its list once a save
    // has dropped the list's old states, as in Ren'Py. Loading goes back to
    // the start of the append lines: they run again, and only `mine` was
    // put back first. The append made after the load is new, so rollback
    // undoes that one.
    let text = "init python:\n    class Holder(NoRollback):\n        def __init__(self):\n            self.items = []\ndefault holder = Holder()\ndefault mine = []\nlabel start:\n    \"A. [holder.items] [mine]\"\n    $ holder.items.append(1)\n    $ mine.append(1)\n    \"B. [holder.items] [mine]\"\n";
    let save = save_after(text, 1);
    let out = drive(
        Story::load(script(text), &save, &trusted(), StoryOptions::default()).unwrap(),
        &[Reply::Rollback],
    )
    .0;
    assert_eq!(
        out[..4],
        ["loaded Exact", "-: B. [1, 1] [1]", "rolled back", "-: A. [1] []"]
    );
}
