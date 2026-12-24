// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `clock`: times and days, and who is where.

mod common;

use common::{options, trusted, Played, Project};
use rk_script::stage::MapTime;
use rk_script::{Registry, Reply, Script, Story};

const CLOCK: &str = r#"clock slots "Morning" "Noon" "Evening" "Night"
define n = Character(None)
actor hana
actor rin
"#;

fn told(name: &str, story: &str) -> Vec<String> {
    let played = play(name, &format!("{CLOCK}{story}"), &[]);
    assert_eq!(played.failure, None);
    played.lines
}

fn play(name: &str, story: &str, replies: &[Reply]) -> Played {
    let project = Project::new(name, &[]);
    let mut options = options(&project.0);
    options.scenes = ["yard".to_owned()].into();
    common::play(Story::start(project.script(story), &trusted(), options), replies)
}

fn fails(name: &str, story: &str) -> String {
    play(name, story, &[]).failure.expect("it fails").message
}

#[test]
fn the_clock_moves_through_times_and_days() {
    let now = r#"n "[renkatsu.clock.time] [daytime] [day] [weekday]""#;
    let lines = told(
        "clock-moves",
        &format!(
            r#"label start:
    {now}
    clock advance
    {now}
    clock advance 3
    {now}
    clock set "Night"
    {now}
    clock advance 5
    {now}
    clock set day 7
    {now}
    clock next day
    {now}
    clock set "Evening" day 2
    {now}
    $ daytime += 1
    {now}
    $ renkatsu.clock.advance()
    {now}
"#
        ),
    );
    assert_eq!(
        lines,
        [
            "Morning 0 1 Monday",
            "Noon 1 1 Monday",
            "Morning 0 2 Tuesday",
            "Night 3 2 Tuesday",
            "Morning 0 4 Thursday",
            "Morning 0 7 Sunday",
            "Morning 0 8 Monday",
            "Evening 2 2 Tuesday",
            "Night 3 2 Tuesday",
            "Morning 0 3 Wednesday",
        ]
    );
}

#[test]
fn a_game_names_its_times_days_and_variables() {
    let played = play(
        "clock-names",
        r#"clock slots:
    "Dawn" evening
    "Dusk"
clock days "One" "Two"
clock variables time "timebar" day "Day" weekday "weekbar"
default Day = 4
label start:
    clock advance
    "[timebar] [Day] [weekbar]"
    clock advance
    "[timebar] [Day] [weekbar]"
"#,
        &[],
    );
    assert_eq!(played.failure, None);
    assert_eq!(played.lines, ["1 4 Two", "0 5 One"]);
}

#[test]
fn the_game_is_told_of_every_change() {
    let lines = told(
        "clock-told",
        r#"init python:
    def heard():
        store.heard += 1
define config.clock_callbacks += [heard]
default heard = 0
label start:
    clock advance
    "Then [heard] [daytime]."
    $ renkatsu.clock.advance()
    "And [heard] [daytime]."
    clock advance 0
    return
label on_clock:
    "It is [renkatsu.clock.time]."
    if daytime == 2:
        clock advance
    return
"#,
    );
    assert_eq!(lines, ["It is Noon.", "Then 1 1.", "It is Evening.", "And 3 3."]);
}

#[test]
fn a_schedule_tells_who_is_where() {
    let lines = told(
        "clock-where",
        r#"default met = False
clock schedule hana:
    "Morning" "Beach" on "Saturday" "Sunday"
    "Morning" "Courtyard" at spot("Bench")
    any "Home" if met and day < 9
clock schedule rin:
    "Morning" "Courtyard"
label start:
    $ w = renkatsu.where
    "[w('hana')] [w('hana', day=6)] [w('hana', 'Night')]"
    $ met = True
    "[w('hana', 'Night')] [w('hana', 'Night', day=9)] [day]"
    $ both = ", ".join(renkatsu.who("courtyard"))
    "[both]"
    $ renkatsu.locate("rin", "Beach")
    "[w('rin')] [w('rin', day=2)]"
    clock next day
    "[w('rin')]"
    $ renkatsu.locate(renkatsu.actor("rin"), None)
    "[w('rin')]"
"#,
    );
    assert_eq!(
        lines,
        [
            "Courtyard Beach None",
            "Home None 1",
            "hana, rin",
            "Beach Courtyard",
            "Courtyard",
            "None",
        ]
    );
}

#[test]
fn the_scene_follows_the_clock() {
    let story = format!(
        r#"{CLOCK}clock schedule hana:
    "Morning" "Yard" at spot("Bench")
    "Evening" "Hall" at spot("Door")
label start:
    scene yard
    show hana
    "One."
    clock set "Evening"
    "Two."
    map time night
    "Three."
    scene yard
    show hana
    "Four."
    clock next day
    "Five."
"#
    );
    let played = play("clock-scene", &story, &[]);
    assert_eq!(played.failure, None);
    let times: Vec<_> = played.stages.iter().map(|s| s.map_time).collect();
    use MapTime::{Day, Evening, Night};
    assert_eq!(times, [Day, Evening, Night, Evening, Day].map(Some));
    let at: Vec<_> = played.stages.iter().map(|s| s.characters[0].at.as_deref()).collect();
    assert_eq!(at, [Some("Bench"), Some("Bench"), Some("Bench"), None, None]);
}

#[test]
fn a_story_without_a_clock_keeps_its_scenes_and_variables() {
    let story = r#"actor hana
default day = "Friday"
label start:
    scene yard
    show hana
    $ renkatsu.locate("hana", "Yard")
    $ here = renkatsu.who()
    "[here] [day]"
"#;
    let played = play("clock-none", story, &[]);
    assert_eq!(played.failure, None);
    assert_eq!(played.lines, ["['hana'] Friday"]);
    assert_eq!(played.stages[0].map_time, None);
}

#[test]
fn a_wrong_clock_is_explained() {
    let clock = |line: &str| fails("clock-wrong", &format!("{CLOCK}label start:\n    {line}\n"));
    assert_eq!(
        clock("clock set \"Nihgt\""),
        "ValueError: The clock has no time 'Nihgt'. It has: Morning, Noon, Evening, Night."
    );
    assert!(clock("clock advance -1").contains("whole number of times"));
    assert!(clock("$ daytime = 'late'\n    \"One.\"").contains("a whole number in daytime, not 'late'"));
    assert_eq!(
        fails("clock-wrong", "label start:\n    clock advance\n"),
        "Exception: The clock has no times yet. Name them with clock slots."
    );
    assert!(fails(
        "clock-wrong",
        &format!("{CLOCK}clock slots \"A\"\nlabel start:\n    pause\n")
    )
    .contains("given twice"));
}

const WAY: &str = r#"label start:
    "One."
    clock advance
    "Two [daytime]."
    clock advance 3
    "Three [daytime] [day] [renkatsu.where('hana')]."
    return
label on_clock:
    $ seen += 1
    return
default seen = 0
clock schedule hana:
    any "Home" if seen > 1
"#;

#[test]
fn saves_and_rollback_have_the_time() {
    let story = format!("{CLOCK}{WAY}");
    let back = play("clock-saves", &story, &[Reply::Continue, Reply::Rollback]);
    assert_eq!(back.failure, None);
    assert_eq!(back.lines, ["One.", "Two 1.", "One.", "Two 1.", "Three 0 2 Home."]);

    let project = Project::new("clock-saves", &[]);
    let saved = project.play(&story, &[Reply::Continue, Reply::Save, Reply::Stop]);
    let loaded = project.load(&story, saved.saves[0].as_ref().unwrap()).unwrap();
    assert_eq!(loaded.failure, None);
    assert_eq!(loaded.lines, ["Two 1.", "Three 0 2 Home."]);
}

#[test]
fn a_story_played_from_a_line_has_its_time() {
    let story = format!("{CLOCK}{WAY}");
    let project = Project::new("clock-line", &[]);
    let line = 1 + story.lines().position(|l| l.contains("Three")).unwrap() as u32;
    let mut options = options(&project.0);
    options.from_line = Some(("Story/script.rks".into(), line));
    let played = common::play(Story::start(project.script(&story), &trusted(), options), &[]);
    assert_eq!(played.failure, None);
    assert_eq!(played.lines, ["Three 0 2 Home."]);
}

#[test]
fn mistakes_are_found_in_the_script() {
    let found = |text: &str| -> Vec<String> {
        let script = Script::load([("a.rks", text)], &Registry::renkatsu());
        let all = script.diagnostics.iter().cloned().chain(script.lint());
        all.map(|d| format!("{}: {}", d.line, d.message)).collect()
    };
    let wrong = r#"clock slots "Morning" "Night"
clock schedule hana:
    "Nihgt" "Home" on "Sunday" "Sundey"
label start:
    clock set "Noon" day 2
    clock set day 2
"#;
    assert_eq!(
        found(wrong),
        [
            "2: 'hana' is not declared with an actor statement.",
            "3: The clock has no time named 'Nihgt'. Did you mean 'Night'?",
            "3: The clock has no day named 'Sundey'. Did you mean 'Sunday'?",
            "5: The clock has no time named 'Noon'.",
        ]
    );
    assert_eq!(
        found("label start:\n    clock advance\n"),
        ["2: The clock has no times yet. Name them with clock slots."]
    );
    let row = |line: &str| {
        found(&format!(
            "actor hana\nclock slots \"A\"\nclock schedule hana:\n    {line}\n"
        ))
    };
    assert_eq!(
        row("any \"Home\" if x = 1"),
        ["4: '=' sets a value. To compare two values, use '=='."]
    );
    assert_eq!(row("any \"Home\" at \"B\" at \"C\""), ["4: 'at' is given twice."]);
    assert_eq!(
        row("any \"Home\" near \"B\""),
        ["4: 'near' is not one of the choices here: at, on, if."]
    );
    assert!(row("any")[0].contains("The place"));
}
