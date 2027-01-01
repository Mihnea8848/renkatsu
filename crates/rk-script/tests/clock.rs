// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `clock`: times and days, and who is where.

mod common;

use common::{options, trusted, Played, Project};
use rk_script::stage::{MapTime, Stage};
use rk_script::{replaced, Command, Event, Key, Names, Registry, Reply, Script, Story};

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
    let clock = |s: &Stage| s.daytime.as_ref().map(|d| (d.name.clone(), d.light));
    let times: Vec<_> = played.stages.iter().map(clock).collect();
    use MapTime::{Day, Evening, Night};
    let time = |name: &str, light| Some((name.to_string(), light));
    let (morning, evening) = (time("Morning", Day), time("Evening", Evening));
    assert_eq!(
        times,
        [morning.clone(), evening.clone(), evening.clone(), evening, morning]
    );
    // `map time` holds until the clock moves.
    let said: Vec<_> = played.stages.iter().map(|s| s.map_time).collect();
    assert_eq!(said, [None, None, Some(Night), None, None]);
    let at: Vec<_> = played.stages.iter().map(|s| s.characters[0].at.as_deref()).collect();
    assert_eq!(at, [Some("Bench"), Some("Bench"), Some("Bench"), None, None]);
}

#[test]
fn a_change_of_light_is_told_its_length_and_none_without_transitions() {
    let lines = "
    clock set \"Evening\"
    daytime \"Storm\" over 3.0
    daytime off
    light \"Lamp\" off over 2.0
    \"Now.\"
";
    let over = |name: &str, start: &str| -> Vec<Option<f64>> {
        let project = Project::new(name, &[]);
        let script = project.script(&format!("{CLOCK}label start:\n{start}{lines}"));
        let story = Story::start(script, &trusted(), options(&project.0));
        let Some(Event::Interact { commands, .. }) = story.next_event() else {
            panic!("no line")
        };
        story.reply(Reply::Stop);
        let told = commands.iter().filter_map(|c| match c {
            Command::Statement { values, .. } => Some(values["over"].as_f64()),
            _ => None,
        });
        told.collect()
    };
    assert_eq!(over("light-length", ""), [None, Some(3.0), None, Some(2.0)]);
    let off = "    $ preferences.transitions = 0\n";
    assert_eq!(over("light-at-once", off), [Some(0.0); 4]);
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
    assert_eq!((&played.stages[0].map_time, &played.stages[0].daytime), (&None, &None));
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

const HOURS: &str = r#"clock slots:
    "Dawn" from 5:00 evening
    "Work" from 8:30
    "Red moon" night from 22:00
actor hana
actor rin
"#;

#[test]
fn a_clock_with_hours_moves_by_minutes_and_times() {
    let now = r#""[renkatsu.clock.text] [renkatsu.clock.time] [daytime] [day] [weekday]""#;
    let moves = [
        "clock advance 45 minutes",
        "clock advance",
        "clock advance 1.5 hours",
        "clock advance 1:15",
        "clock set 23:50",
        "clock advance 20 minutes",
        "clock advance",
        "clock set 1:00 day 5",
        "clock next day",
        "clock next day",
        "clock set \"Red moon\"",
        "clock advance 2",
        "$ hour += 20",
        "$ renkatsu.clock.advance(hours=1, minutes=5)",
        "$ renkatsu.clock.set(\"6:05\", day=1)",
        "clock advance 0:00",
        "clock advance 0 minutes",
        "$ renkatsu.clock.advance(minutes=0)",
    ];
    let lines: String = moves.iter().map(|m| format!("    {m}\n    {now}\n")).collect();
    let played = play("clock-hours", &format!("{HOURS}label start:\n    {now}\n{lines}"), &[]);
    assert_eq!(played.failure, None);
    assert_eq!(
        played.lines,
        [
            "5:00 Dawn 0 1 Monday",
            "5:45 Dawn 0 1 Monday",
            "8:30 Work 1 1 Monday",
            "10:00 Work 1 1 Monday",
            "11:15 Work 1 1 Monday",
            "23:50 Red moon 2 1 Monday",
            "0:10 Red moon 2 2 Tuesday",
            "5:00 Dawn 0 2 Tuesday",
            "1:00 Red moon 2 5 Friday",
            "5:00 Dawn 0 5 Friday",
            "5:00 Dawn 0 6 Saturday",
            "22:00 Red moon 2 6 Saturday",
            "8:30 Work 1 7 Sunday",
            // What the game itself writes counts from the next move on.
            "4:30 Red moon 1 7 Sunday",
            "5:35 Dawn 0 8 Monday",
            "6:05 Dawn 0 1 Monday",
            "6:05 Dawn 0 1 Monday",
            "6:05 Dawn 0 1 Monday",
            "6:05 Dawn 0 1 Monday",
        ]
    );
}

#[test]
fn a_day_has_as_many_hours_as_the_game_says() {
    let story = r#"clock hours 48
define config.clock_callbacks += [lambda: None]
clock variables hour "h" minute "m"
default h = 47
label start:
    scene yard
    "[renkatsu.clock.text] [renkatsu.clock.time] [renkatsu.clock.times]"
    clock advance 61 minutes
    "[h] [m] [day]"
    clock set "Day"
    "[renkatsu.clock.text]"
    clock set "Evening"
    "[renkatsu.clock.text]"
"#;
    let played = play("clock-long", story, &[]);
    assert_eq!(played.failure, None);
    assert_eq!(
        played.lines,
        ["47:00 Night ['Day', 'Evening', 'Night']", "0 1 2", "12:00", "34:00"]
    );
    let lights: Vec<_> = played
        .stages
        .iter()
        .filter_map(|s| Some(s.daytime.as_ref()?.light))
        .collect();
    use MapTime::{Day, Evening, Night};
    assert_eq!(lights, [Night, Night, Day, Evening]);
}

#[test]
fn a_schedule_can_have_hours() {
    let story = format!(
        r#"{HOURS}clock schedule hana:
    8:30 to 12:00 "Office" on "Monday"
    22:00 to 6:00 "Bar" on "Friday"
    12:00 to 24:00 "Gym" on "Sunday"
    "Red moon" "Home"
clock schedule rin:
    "Red moon" "Bar" on "Friday"
label start:
    $ w = renkatsu.where
    "[w('hana', '8:30')] [w('hana', '11:59')] [w('hana', '12:00')] [w('hana', 'Work', day=2)]"
    "[w('hana', '23:00', 5)] [w('hana', '5:59', 6)] [w('hana', '1:00', 5)] [w('hana', '6:00', 6)] [w('hana', '23:59', 7)]"
    "[w('rin', '23:00', 5)] [w('rin', '4:00', 6)] [w('rin', '4:00', 5)]"
    $ renkatsu.locate("rin", "Shop")
    clock advance 30 minutes
    "[w('rin')]"
    clock advance
    "[w('rin')]"
"#
    );
    let played = play("clock-hours-where", &story, &[]);
    assert_eq!(played.failure, None);
    assert_eq!(
        played.lines,
        [
            "Office Office None None",
            "Bar Bar Home None Gym",
            "Bar Bar None",
            "Shop",
            "None"
        ]
    );
}

#[test]
fn saves_have_the_hour() {
    let story = format!("{HOURS}label start:\n    clock set 13:37\n    \"One.\"\n    \"[hour] [minute] [daytime]\"\n");
    let project = Project::new("clock-hours-saves", &[]);
    let saved = project.play(&story, &[Reply::Save, Reply::Stop]);
    let loaded = project.load(&story, saved.saves[0].as_ref().unwrap()).unwrap();
    assert_eq!(loaded.failure, None);
    assert_eq!(loaded.lines, ["One.", "13 37 1"]);
}

#[test]
fn wrong_hours_are_found_in_the_script() {
    let found = |text: &str| -> Vec<String> {
        let script = Script::load([("a.rks", text)], &Registry::renkatsu());
        let all = script.diagnostics.iter().cloned().chain(script.lint());
        all.map(|d| format!("{}: {}", d.line, d.message)).collect()
    };
    let none = "The clock has no hours. Give each time of clock slots its start, such as from 8:00.";
    assert_eq!(
        found("clock slots \"A\" \"B\"\nlabel start:\n    clock set 8:00\n    clock advance 5 minutes\n"),
        [format!("3: {none}"), format!("4: {none}")]
    );
    let slots = |line: &str| found(&format!("clock slots {line}\nlabel start:\n    clock set 25:00\n"));
    let late = "3: The day ends at 24:00.".to_owned();
    assert_eq!(slots("\"A\" from 1:00"), [late.as_str()]);
    assert_eq!(
        slots("\"A\" \"B\" from 1:00"),
        [
            "1: With hours, each time needs its start, such as from 8:00.".to_owned(),
            late.clone()
        ]
    );
    assert_eq!(
        slots("\"A\" from 2:00 \"B\" from 1:00")[0],
        "1: The times are in the order of the day, each with a later start."
    );
    assert!(
        slots("\"A\" from 8")[0].contains("The hour, such as 8:00, is"),
        "{:?}",
        slots("\"A\" from 8")
    );
    assert!(slots("\"A\" from 8:5")[0].contains("two digits"));
    assert_eq!(
        found("clock hours 30\nlabel start:\n    clock set 29:59\n    clock set 8\n    clock set \"Night\"\n    clock set \"7:00\"\n"),
        ["4: An hour is written with its minutes: 8:00."]
    );
    let row = |line: &str| {
        found(&format!(
            "actor hana\nclock hours 24\nclock schedule hana:\n    {line}\n"
        ))
    };
    assert_eq!(row("8:00 to 24:00 \"Home\""), [""; 0]);
    assert_eq!(row("8:00 to 24:01 \"Home\""), ["4: The day ends at 24:00."]);
    assert_eq!(row("8:00 \"Home\""), ["4: 'to' is expected here, not '\"Home\"'."]);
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

/// What each line of a story showed: the clock's time and its light, and
/// the time over it.
fn shown(played: &Played) -> Vec<String> {
    let one = |s: &Stage| {
        let clock = s.daytime.as_ref().map(|d| format!("{} {:?}", d.name, d.light));
        let map = s.map_time.map(|t| format!(" map {t:?}")).unwrap_or_default();
        format!(
            "{} | {}{map}",
            clock.unwrap_or_default(),
            s.daytime_over.as_deref().unwrap_or("-")
        )
    };
    played.stages.iter().map(one).collect()
}

#[test]
fn a_story_chooses_the_time_of_day() {
    let story = format!(
        r#"{CLOCK}label start:
    scene yard
    daytime "Storm" over 3.0
    "[renkatsu.clock.time] [daytime]"
    clock set "Evening"
    map time day
    "It goes on."
    scene yard
    daytime "night"
    "In place of the clock's."
    $ daytime += 1
    map time day
    daytime "Storm"
    "The map light stays."
    daytime "Noon"
    "Noon."
    $ renkatsu.daytime(None)
    "[renkatsu.clock.time]"
"#
    );
    let played = play("daytime-shown", &story, &[]);
    assert_eq!(played.failure, None);
    assert_eq!(
        (played.lines[0].as_str(), played.lines[5].as_str()),
        ("Morning 0", "Night")
    );
    assert_eq!(
        shown(&played),
        [
            "Morning Day | Storm",
            "Evening Evening | Storm map Day",
            "Night Night | -",
            "Night Night | Storm map Day",
            "Noon Day | -",
            "Night Night | -",
        ]
    );
    let no_clock = play(
        "daytime-alone",
        "label start:\n    daytime \"Storm\"\n    \"Rain.\"\n",
        &[],
    );
    assert_eq!(
        (no_clock.failure.as_ref(), shown(&no_clock)),
        (None, vec![" | Storm".to_owned()])
    );
    let wrong = fails("daytime-wrong", "label start:\n    daytime 3\n    \"No.\"\n");
    assert_eq!(wrong, "TypeError: a time of day is given by its name, not 3.");
}

#[test]
fn a_story_puts_a_weather_and_an_event_over_the_time() {
    let story = format!(
        r#"{CLOCK}label start:
    scene yard
    weather "Rain" over 3.0
    "One."
    event "Blackout"
    clock set "Evening"
    scene yard
    "Two."
    weather "Snow"
    event off over 1.0
    "Three."
    $ renkatsu.weather(None)
    $ renkatsu.event("Festival", over=0.5)
    "Four."
"#
    );
    let played = play("weather", &story, &[]);
    assert_eq!(played.failure, None);
    let shown = played.stages.iter().map(|s| (s.weather.as_deref(), s.event.as_deref()));
    assert_eq!(
        shown.collect::<Vec<_>>(),
        [
            (Some("Rain"), None),
            (Some("Rain"), Some("Blackout")),
            (Some("Snow"), None),
            (None, Some("Festival")),
        ]
    );
    let times = played.stages.iter().map(|s| s.daytime.as_ref().unwrap().name.as_str());
    assert_eq!(times.collect::<Vec<_>>(), ["Morning", "Evening", "Evening", "Evening"]);
    let wrong = fails("weather-wrong", "label start:\n    weather 3\n    \"No.\"\n");
    assert_eq!(wrong, "TypeError: a weather is given by its name, not 3.");
}

#[test]
fn weather_and_event_stay_free_as_variables() {
    let story = r#"default weather = "fine"
default event = 1
label start:
    $ weather = "wet"
    "It is [weather], [event]."
"#;
    let played = play("weather-names", story, &[]);
    assert_eq!((played.failure, played.lines), (None, vec!["It is wet, 1.".to_owned()]));
}

#[test]
fn saves_and_rollback_bring_the_time_of_day_back() {
    let story = format!("{CLOCK}label start:\n    \"Calm.\"\n    daytime \"Storm\"\n    \"Rain.\"\n    \"More.\"\n");
    let back = play("daytime-back", &story, &[Reply::Continue, Reply::Rollback]);
    let (calm, storm) = ("Morning Day | -", "Morning Day | Storm");
    assert_eq!(shown(&back)[..3], [calm, storm, calm]);
    let project = Project::new("daytime-saved", &[]);
    let saved = project.play(&story, &[Reply::Continue, Reply::Save, Reply::Stop]);
    let loaded = project.load(&story, saved.saves[0].as_ref().unwrap()).unwrap();
    assert_eq!(shown(&loaded), [storm, storm]);
}

#[test]
fn a_time_of_day_that_no_one_made_is_found() {
    let names = rk_script::ProjectNames {
        daytimes: ["Storm".to_owned()].into(),
        ..Default::default()
    };
    let found = |text: &str| -> Vec<String> {
        let all = loaded(text).lint_project(&names);
        all.iter().map(|d| format!("{}: {}", d.line, d.message)).collect()
    };
    let text = "clock slots \"Dawn\" \"Dusk\"\nlabel start:\n    daytime \"Dusk\"\n    daytime \"Strom\"\n    daytime off\n    daytime name\n";
    assert_eq!(
        found(text),
        ["4: The project has no time of day named 'Strom'. Did you mean 'Storm'?"]
    );
    let computed = "init python:\n    names = [\"A\"]\nclock slots names[0]\nlabel start:\n    daytime \"A\"\n";
    assert_eq!(found(computed), [""; 0]);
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

#[test]
fn the_studio_sees_the_times_in_the_order_of_the_day() {
    let clock = |text: &str| Script::load([("a.rks", text)], &Registry::renkatsu()).clock();
    let times = |text: &str| -> Vec<_> {
        let times = clock(text).times.into_iter();
        times.map(|t| (t.name, t.start, t.light)).collect()
    };
    use MapTime::{Day, Evening, Night};
    let time = |name: &str, start, light| (name.to_owned(), start, light);
    assert_eq!(
        times("clock slots \"Dawn\" evening from 5:30 \"Work\" from 8:00 \"Late night\" from 22:00\n"),
        [
            time("Dawn", Some(330), Evening),
            time("Work", Some(480), Day),
            time("Late night", Some(1320), Night)
        ]
    );
    assert_eq!(
        times("clock slots \"One\" \"Two\"\n"),
        [time("One", None, Day), time("Two", None, Day)]
    );
    let one = clock("clock slots \"One\"\n");
    assert_eq!((one.length, one.place), (None, Some(("a.rks".into(), 1))));
    let hours = clock("clock hours 48\n");
    assert_eq!((hours.length, hours.times[1].start), (Some(48 * 60), Some(34 * 60)));
    assert_eq!(clock("label start:\n    \"Hello.\"\n"), Default::default());
}

fn loaded(text: &str) -> Script {
    Script::load([("Story/start.rks", text)], &Registry::renkatsu())
}

#[test]
fn a_time_is_renamed_wherever_scripts_name_it() {
    let text = r#"clock slots:
    "Dawn" from 5:00
    'Dusk' from 18:00  # "Dusk"
clock schedule rin:
    "Dusk" "Dusk" on "Dusk"
label start:
    clock set "Dusk"
    daytime "Dusk" over 2.0
    $ renkatsu.daytime("Dusk")
    clock set 18:00
    "Dusk" "It is Dusk."
    if renkatsu.clock.time == "Dusk" or "Dusk" != renkatsu.clock.time:
        $ renkatsu.clock.set("Dusk", day=2)
    if renkatsu.clock.time not in ("Dawn", "Dusk") and place in ("Dusk",):
        $ renkatsu.where("rin", "Dusk")
        $ renkatsu.who("Dusk", time="Dusk")
        $ other("Dusk")
"#;
    let registry = Registry::renkatsu();
    let names = Names::read([("a.rks", text)], &registry);
    let key = Key::time("Dusk");
    let places = names.places(&key, "a.rks", text);
    let new = replaced(text, &places, "Rin's hour");
    let lines: Vec<&str> = new.lines().filter(|l| l.contains("Rin")).collect();
    assert_eq!(
        lines,
        [
            r#"    'Rin\'s hour' from 18:00  # "Dusk""#,
            r#"    "Rin's hour" "Dusk" on "Dusk""#,
            r#"    clock set "Rin's hour""#,
            r#"    daytime "Rin's hour" over 2.0"#,
            r#"    $ renkatsu.daytime("Rin's hour")"#,
            r#"    if renkatsu.clock.time == "Rin's hour" or "Rin's hour" != renkatsu.clock.time:"#,
            r#"        $ renkatsu.clock.set("Rin's hour", day=2)"#,
            r#"    if renkatsu.clock.time not in ("Dawn", "Rin's hour") and place in ("Dusk",):"#,
            r#"        $ renkatsu.where("rin", "Rin's hour")"#,
            r#"        $ renkatsu.who("Dusk", time="Rin's hour")"#,
        ]
    );
    let why = |new: &str| names.refuses(&key, new, &registry);
    assert_eq!(why("Rin's hour"), None);
    assert_eq!(why("dusk"), None, "other capitals");
    assert!(why("dawn").unwrap().contains("already has"));
    assert!(why("18:00").unwrap().contains("hour"));
    assert!(why("a \"b\"").unwrap().contains("quotes"));
}

#[test]
fn a_time_gets_its_hour_in_the_script() {
    let set = |text: &str, name: &str, minute: u32| {
        let new = loaded(text).time_starts(name, minute).unwrap().apply(text);
        let clock = loaded(&new).clock();
        let time = clock.times.iter().find(|t| t.name == name).unwrap();
        assert_eq!(time.start, Some(minute), "{new}");
        assert!(clock.times.windows(2).all(|w| w[0].start < w[1].start), "{new}");
        new
    };
    let line = "clock slots \"Dawn\" from 5:00 \"Dusk\" from 18:00 night\n";
    assert_eq!(
        set(line, "Dusk", 19 * 60 + 5),
        line.replace("18:00", "19:05"),
        "only the hour"
    );
    assert_eq!(
        set(line, "Noon", 720),
        "clock slots \"Dawn\" from 5:00 \"Noon\" from 12:00 \"Dusk\" from 18:00 night\n"
    );
    assert!(set(line, "Early", 60).starts_with("clock slots \"Early\" from 1:00 \"Dawn\""));
    assert!(set(line, "Late", 1380).ends_with("18:00 night \"Late\" from 23:00\n"));

    let block = "clock slots:\n    \"Dawn\" from 5:00  # early\n    \"Dusk\" from 18:00\nlabel start:\n    return\n";
    assert_eq!(
        set(block, "Noon", 720),
        block.replace("# early\n", "# early\n    \"Noon\" from 12:00\n")
    );
    assert_eq!(
        set(block, "Early", 60),
        block.replace("slots:\n", "slots:\n    \"Early\" from 1:00\n")
    );

    // A clock with hours alone has three times by itself.
    assert_eq!(
        set("clock hours 24\nlabel start:\n    return\n", "Noon", 720),
        "clock hours 24\nclock slots \"Day\" from 6:00 \"Noon\" from 12:00 \"Evening\" from 17:00 \"Night\" from \
         20:00\nlabel start:\n    return\n"
    );
    assert_eq!(
        set("# The story.\nlabel start:\n    return\n", "Noon", 720),
        "# The story.\nclock slots \"Noon\" from 12:00\nlabel start:\n    return\n"
    );
}

#[test]
fn a_renamed_time_keeps_its_light() {
    let text = "clock slots \"Lamps\" from 5:00 \"Dusk\" from 18:00 night\n";
    let light = |name: &str, had: &str| loaded(text).time_light(name, had).map(|e| e.apply(text));
    assert_eq!(
        light("Lamps", "Late evening").unwrap(),
        text.replace("\"Lamps\"", "\"Lamps\" evening")
    );
    assert_eq!(light("Lamps", "Noon"), None);
    assert_eq!(light("Dusk", "Evening"), None, "it has one of its own");

    let hours = "clock hours 24\n";
    assert_eq!(
        loaded(hours).name_part("Evening", "Dusk").unwrap().apply(hours),
        "clock hours 24\nclock slots \"Day\" from 6:00 \"Dusk\" evening from 17:00 \"Night\" from 20:00\n"
    );
    assert_eq!(loaded("label start:\n    return\n").name_part("Evening", "Dusk"), None);
}
