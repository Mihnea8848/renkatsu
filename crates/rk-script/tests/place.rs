// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `map` and `place`: where the player can go, and where they are.

mod common;

use std::sync::Arc;

use common::trusted;
use rk_script::lint::ProjectNames;
use rk_script::ui::{Kind, Length, Node};
use rk_script::{replaced, Event, Interaction, Key, Names, Registry, Reply, Script, Story, StoryOptions, Ui};

const TOWN: &str = r#"define n = Character(None)
default found = False
default late = False
default secret = True
map "town" "town.png"
place "School" map "town" at (520, 230) icon "school" jump school
place "Lake" map "town" at (1750, 490) jump lake if found refuse n "Too late for [renkatsu.here()]." if late
place "Shrine" map "town" at (90, 90) jump shrine hidden if secret
place "Kitchen" jump kitchen

label start:
    "Home."
    map open "town"
    "Stayed."
    return
label school:
    "School, [renkatsu.here()]."
    $ found = True
    map open "town"
    "Never."
label lake:
    "Lake, [renkatsu.here()]."
    $ late = True
    $ secret = False
    jump kitchen
label shrine:
    "Shrine."
    return
label kitchen:
    place here "Kitchen"
    "Kitchen, [renkatsu.here()]."
    map open "town" noclose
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
        let reply = match event {
            Event::Interact { interaction, .. } => {
                lines.push(match interaction {
                    Interaction::Say { what, .. } => what,
                    Interaction::Menu { choices } => choices.join(" / "),
                    other => format!("{other:?}"),
                });
                replies.next()
            }
            Event::Saved(save) => {
                saves.push(save.unwrap());
                replies.next()
            }
            Event::Failed { error, .. } => {
                lines.push(error.to_string());
                continue;
            }
            _ => continue,
        };
        story.reply(reply.unwrap_or(Reply::Stop));
    }
    (lines, saves)
}

fn played(text: &str, replies: &[Reply]) -> Vec<String> {
    drive(Story::start(script(text), &trusted(), StoryOptions::default()), replies).0
}

const NEXT: Reply = Reply::Continue;

#[test]
fn the_player_goes_from_place_to_place() {
    let lines = played(
        TOWN,
        &[
            NEXT,
            Reply::Choose(0),
            NEXT,
            Reply::Choose(1),
            NEXT,
            NEXT,
            Reply::Choose(2),
            NEXT,
        ],
    );
    assert_eq!(
        lines,
        [
            "Home.",
            // The lake is closed, and nobody knows of the shrine.
            "School / Close",
            "School, School.",
            "School / Lake / Close",
            "Lake, Lake.",
            "Kitchen, Kitchen.",
            "School / Lake / Shrine",
            "Shrine.",
        ]
    );
}

#[test]
fn a_closed_map_goes_back_to_where_the_player_is() {
    assert_eq!(
        played(TOWN, &[NEXT, Reply::Choose(1)]),
        ["Home.", "School / Close", "Stayed."]
    );
    let lines = played(TOWN, &[NEXT, Reply::Choose(0), NEXT, Reply::Choose(2)]);
    assert_eq!(
        lines[2..],
        ["School, School.", "School / Lake / Close", "School, School."]
    );
}

#[test]
fn a_map_behind_a_map_closes_back_to_it() {
    let text = r#"define n = Character(None)
map "world"
map "town"
map "mall"
place "Town" map "world" jump town
place "Mall" map "town" jump mall
place "Bank" map "town" jump bank refuse n "Closed." if True
place "Shop" map "mall" jump shop
label start:
    map open "world"
    "Stayed, [renkatsu.here()]."
    return
label town:
    map open "town"
label mall:
    map open "mall"
label bank:
    pass
label shop:
    "Shop."
    map open "mall"
"#;
    let (world, town, mall) = ("Town / Close", "Mall / Bank / Close", "Shop / Close");
    let pick = Reply::Choose;
    let closing = [pick(0), pick(0), pick(1), pick(1), NEXT, pick(2), pick(1)];
    assert_eq!(
        played(text, &closing),
        [world, town, mall, town, "Closed.", town, world, "Stayed, None."]
    );
    // After a line the player is at the place, and goes back there.
    assert_eq!(
        played(text, &[pick(0), pick(0), pick(0), NEXT, pick(1)]),
        [world, town, mall, "Shop.", mall, "Shop."]
    );
}

#[test]
fn a_place_refuses_with_a_line_and_the_map_shows_again() {
    let text = TOWN.replace(
        "default found = False\ndefault late = False",
        "default found = True\ndefault late = True",
    );
    let replies = [
        NEXT,
        Reply::Choose(1),
        NEXT,
        Reply::Choose(1),
        Reply::Rollback,
        Reply::Choose(0),
    ];
    let lines = played(&text, &replies);
    assert_eq!(
        lines,
        [
            "Home.",
            "School / Lake / Close",
            "Too late for None.",
            "School / Lake / Close",
            "Too late for None.",
            "School / Lake / Close",
            "School, School."
        ]
    );
}

#[test]
fn a_map_that_leads_nowhere_can_be_closed() {
    let text = "map \"town\"\nplace \"Lake\" map \"town\" jump lake if False\nlabel start:\n    map open \"town\" noclose\n    \"Over.\"\n    return\nlabel lake:\n    return\n";
    assert_eq!(played(text, &[Reply::Choose(0)]), ["Close", "Over."]);
}

#[test]
fn where_the_player_is_rolls_back() {
    let text = r#"place "Hall"
place "Attic"
label start:
    "[renkatsu.here()]"
    place here "Hall"
    "[renkatsu.here()]"
    $ renkatsu.place_here("Attic")
    "[renkatsu.here()]"
    $ renkatsu.place_here(None)
    "[renkatsu.here()]"
"#;
    let lines = played(text, &[NEXT, NEXT, Reply::Rollback, NEXT, NEXT]);
    assert_eq!(lines, ["None", "Hall", "Attic", "Hall", "Attic", "None"]);
}

#[test]
fn a_save_has_where_the_player_is() {
    let start = Story::start(script(TOWN), &trusted(), StoryOptions::default());
    let replies = [NEXT, Reply::Choose(0), NEXT, Reply::Save, Reply::Stop];
    let (_, saves) = drive(start, &replies);
    let story = Story::load(script(TOWN), &saves[0], &trusted(), StoryOptions::default()).unwrap();
    let (lines, _) = drive(story, &[Reply::Choose(2)]);
    assert_eq!(lines, ["School / Lake / Close", "School, School."]);
}

#[test]
fn a_save_from_before_a_place_was_renamed_goes_on() {
    let start = Story::start(script(TOWN), &trusted(), StoryOptions::default());
    let (_, saves) = drive(start, &[NEXT, Reply::Choose(0), NEXT, Reply::Save, Reply::Stop]);
    let renamed = script(&TOWN.replace("place \"School\"", "place \"Academy\""));
    let story = Story::load(renamed, &saves[0], &trusted(), StoryOptions::default()).unwrap();
    let (lines, _) = drive(story, &[Reply::Choose(2)]);
    assert_eq!(lines, ["Academy / Lake / Close", "Never."]);
}

#[test]
fn a_story_starts_at_a_line_behind_a_map() {
    let line = 1 + TOWN.lines().position(|l| l.contains("Lake, ")).unwrap() as u32;
    let options = StoryOptions {
        from_line: Some(("a.rks".into(), line)),
        ..Default::default()
    };
    let (lines, _) = drive(Story::start(script(TOWN), &trusted(), options), &[]);
    assert_eq!(lines, ["Lake, None."]);
}

#[test]
fn python_opens_a_map_as_the_statement_does() {
    let text = TOWN
        .replace(
            "    map open \"town\"\n    \"Stayed.\"",
            "    $ renkatsu.map_open(\"town\", close=False)",
        )
        .replace(
            "default found = False\ndefault late = False",
            "default found = True\ndefault late = True",
        );
    let lines = played(&text, &[NEXT, Reply::Choose(1), NEXT, Reply::Choose(0)]);
    assert_eq!(
        lines[1..],
        [
            "School / Lake",
            "Too late for None.",
            "School / Lake",
            "School, School."
        ]
    );
}

#[test]
fn the_old_words_keep_their_meaning() {
    let text = r#"init python:
    def map(a):
        return "mine %s" % a
default place = 3
screen map():
    text "Own"
label start:
    map time evening
    "[map(1)] [place]"
    jump map
label map:
    call screen map
"#;
    let lines = played(text, &[NEXT]);
    assert_eq!(lines[0], "mine 1 3");
    assert!(lines[1].contains("map"), "{lines:?}");
}

#[test]
fn a_pin_the_story_keeps_is_saved() {
    let text = r#"default kept = None
screen place_map(name, picture, items, close):
    $ renpy.store.kept = items[0]
    textbutton "Go" action items[0].action
map "town" "town.png"
place "School" map "town" at (520, 230) jump school
label start:
    map open "town"
label school:
    "[kept.name] at [kept.at[0]]."
"#;
    let story = Story::start(script(text), &trusted(), StoryOptions::default());
    let mut saved = None;
    while let Some(event) = story.next_event() {
        story.reply(match event {
            Event::Interact { ui, .. } if ui.map => {
                let action = ui.screens[0].children[0].button.as_ref().and_then(|b| b.action);
                Reply::Act {
                    action: action.unwrap(),
                    value: None,
                }
            }
            Event::Interact { .. } => Reply::Save,
            Event::Saved(save) => {
                saved = Some(save.unwrap());
                Reply::Stop
            }
            Event::Failed { error, .. } => panic!("{error}"),
            _ => continue,
        });
    }
    let story = Story::load(script(text), &saved.unwrap(), &trusted(), StoryOptions::default()).unwrap();
    assert_eq!(drive(story, &[]).0, ["School at 520."]);
}

#[test]
fn a_project_draws_its_own_map() {
    let text = r#"screen place_map(name, picture, items, close):
    text "[name] [picture] [close]"
    for i in items:
        if i.action:
            textbutton i.caption action i.action
        else:
            text i.caption
        text "[i.at] [i.icon] [i.badge] [i.here] [i.people]"
clock slots "Morning" "Night"
actor hana
clock schedule hana:
    any "Lake"
map "town" "town_[renkatsu.clock.time].png"
place "Kitchen" map "town" at (1, 2) icon "home" badge "love" jump kitchen
place "Lake" map "town" badge jump lake
place "Attic" map "town" badge if False jump lake if False
place "Cellar" map "town" locked "Too dark" jump lake if False
label start:
    place here "Kitchen"
    map open "town" noclose
label kitchen:
    return
label lake:
    "Lake."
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
        assert_eq!(
            ui.texts(),
            [
                "town town_Morning.png None",
                "Kitchen",
                "(1, 2) home love True []",
                "Lake",
                "(320, 950) None quest False ['hana']",
                "?????",
                "(960, 950) None None False []",
                "Too dark",
                "(1600, 950) None None False []",
            ]
        );
        let mut buttons = ui.screens[0].children.iter().filter_map(|n| n.button.as_ref());
        let action = buttons.nth(1).and_then(|b| b.action).unwrap();
        story.reply(Reply::Act { action, value: None });
    }
    assert_eq!(said, ["Lake."]);
}

fn problem(line: &str) -> String {
    let script = Script::load([("a.rks", line)], &Registry::renkatsu());
    let d = script.diagnostics.first().expect("a problem");
    d.message.clone()
}

#[test]
fn mistakes_are_told() {
    assert_eq!(
        problem("place \"A\" mapp \"town\"\n"),
        "'mapp' is not one of the choices here: map, at, zoom, icon, color, badge, locked, hidden, refuse, jump, if. Did you mean 'map'?"
    );
    assert_eq!(problem("place \"A\" jump a jump b\n"), "'jump' is given twice.");
    assert!(problem("place \"A\" map \"town\"\n").contains("leads to a label"));
    assert!(problem("place \"A\" at (1, 2)\n").contains("'at' is for a place on a map"));
    assert!(problem("place \"A\" map \"b\" zoom 2 jump a\n").contains("Give it one with 'at (x, y)'"));
    assert!(problem("place \"A\" hidden night\n").contains("if"));
    assert!(problem("place \"A\" map \"b\" jump a refuse e if late\n").contains("The line in quotes"));
    assert!(problem("place \"A\" jump a if time = 3\n").contains("=="));
    assert!(problem("place \"A\"\n    jump a\n").contains("takes no lines under it"));
    let fails = |text: &str| played(&format!("{text}\nlabel start:\n    \"Hi.\"\n"), &[]).remove(0);
    assert!(fails("place \"A\"\nplace \"A\"").contains("'A' is given twice"));
    assert!(fails("place \"A\" map \"town\" jump start").contains("There is no map 'town'"));
    assert!(fails("map \"town\"\nplace \"A\" map \"town\" at 3 jump start").contains("(x, y)"));
    let none = "map \"town\"\nplace \"A\" map \"town\" at (1, 2) zoom 0 jump start";
    assert!(fails(none).contains("a number above 0"));
}

#[test]
fn names_the_project_lacks_are_found_on_their_line() {
    let text = r#"map "town" "twon.png"
map "Town hall"
place "School" map "town" at (1, 2) icon "scool" jump school
place "Lake" map "twn" badge "Icons/bell.png" jump lake
place "Park" map "town" jump start
place "Park" jump start
label start:
    place here "Shcool"
    map open "towns"
label lake:
    pass
"#;
    let names = ProjectNames {
        pictures: Some(["town.png", "Icons/ball.png"].map(String::from).into()),
        ..Default::default()
    };
    let script = script(text);
    let found = script.lint_project(&names);
    let said: Vec<String> = found.iter().map(|d| format!("{}: {}", d.line, d.message)).collect();
    assert_eq!(
        said,
        [
            "1: The project has no picture file 'twon.png'. Did you mean 'town.png'?",
            "3: There is no icon named 'scool'. Did you mean 'school'?",
            "3: No label is named 'school'.",
            "4: The project has no map named 'twn'. Did you mean 'town'?",
            "4: The project has no picture file 'Icons/bell.png'. Did you mean 'Icons/ball.png'?",
            "5: The project has more than one place named 'Park'.",
            "5: The map 'town' does not show this place, as it has no position: 'at (x, y)'.",
            "6: The project has more than one place named 'Park'.",
            "8: The project has no place named 'Shcool'. Did you mean 'School'?",
            "9: The project has no map named 'towns'. Did you mean 'town'?",
        ]
    );
    // The label, not the icon or the name before it.
    let label = &found[2];
    let at = text.find("jump school").unwrap() + 5;
    assert_eq!(label.span.start as usize, at);
    assert_eq!(label.fixes.len(), 1, "{:?}", label.fixes);
    let (places, maps) = script.place_names();
    assert_eq!(Vec::from_iter(places), ["Lake", "Park", "School"]);
    assert_eq!(Vec::from_iter(maps), ["Town hall", "town"]);
}

#[test]
fn a_place_and_a_map_are_renamed_everywhere() {
    let text = r#"map "town"
place "Old town" map "town" jump town
label town:
    place here "Old town"
    if renkatsu.here() == "Old town" or renkatsu.here() in ("Lake", "Old town"):
        map open "town"
    $ renkatsu.place_here("Old town")
    $ renkatsu.map_open("town")
    "town"
"#;
    let registry = Registry::renkatsu();
    let names = Names::read([("a.rks", text)], &registry);
    let renamed = |key: &Key, new: &str| {
        let spans = names.places(key, "a.rks", text);
        (spans.len(), replaced(text, &spans, new))
    };
    let (count, new) = renamed(&Key::place("Old town"), "Harbour");
    assert_eq!((count, new), (5, text.replace("Old town", "Harbour")));
    let (count, new) = renamed(&Key::map("town"), "city");
    assert_eq!(count, 4);
    assert!(new.contains("jump town\nlabel town:"), "{new}");
    assert!(new.contains("map_open(\"city\")\n    \"town\""), "{new}");
    let why = |new: &str| names.refuses(&Key::place("Old town"), new, &registry);
    assert_eq!(why("The harbour"), None);
    assert!(why("a \"b\"").unwrap().contains("quotes"));
}

/// What a town shows as its map opens, in one look.
fn shown(text: &str, look: &str, developer: bool) -> Ui {
    opened(
        text,
        StoryOptions {
            places: Some(look.into()),
            accent: Some("#112233".into()),
            developer,
            ..StoryOptions::default()
        },
    )
}

fn opened(text: &str, options: StoryOptions) -> Ui {
    let story = Story::start(script(text), &trusted(), options);
    let ui = match story.next_event() {
        Some(Event::Interact { ui, .. }) => ui,
        other => panic!("{other:?}"),
    };
    story.reply(Reply::Stop);
    *ui
}

#[test]
fn the_icons_are_in_the_reference() {
    let text = include_str!("../src/reference.txt");
    let line = text.lines().find(|l| l.contains("The icons for places are"));
    let line = line.unwrap().replace(['.', ','], " ");
    for name in rk_script::icons::icons() {
        assert!(line.split(' ').any(|word| word == name), "{name}");
    }
}

/// The icons and pictures a screen shows, in their order.
fn icons(ui: &Ui) -> Vec<&str> {
    fn walk<'a>(node: &'a Node, out: &mut Vec<&'a str>) {
        match &node.kind {
            Kind::Icon { name } => out.push(name),
            Kind::Image { file, .. } => out.push(file),
            _ => {}
        }
        node.children.iter().for_each(|child| walk(child, out));
    }
    let mut out = Vec::new();
    let map = ui.screens.iter().find(|s| s.name == "place_map").unwrap();
    map.children.iter().for_each(|node| walk(node, &mut out));
    out
}

#[test]
fn a_place_shows_its_icon_or_the_project_s_own() {
    let dir = std::env::temp_dir().join(format!("renkatsu-icons-{}", std::process::id()));
    let images = dir.join("Story/images");
    std::fs::create_dir_all(images.join("icons")).unwrap();
    // The first is a background that only has the name of an icon.
    for name in ["park.png", "icons/gym.png", "lamp.png"] {
        std::fs::write(images.join(name), []).unwrap();
    }
    let text = r#"map "town"
place "Park" map "town" icon "park" badge jump open
place "Gym" map "town" icon "gym" badge "love" jump open
place "Shop" map "town" icon "lost.png" badge "lamp.png" jump open
label start:
    jump open
label open:
    map open "town"
"#;
    let options = StoryOptions {
        root: Some(dir.clone()),
        developer: true,
        ..StoryOptions::default()
    };
    let ui = opened(text, options);
    std::fs::remove_dir_all(&dir).unwrap();
    let own = "Story/images/icons/gym.png";
    assert_eq!(
        icons(&ui),
        [
            "park",
            "quest",
            own,
            "love",
            "image-broken-fill",
            "Story/images/lamp.png",
            "x"
        ]
    );
}

#[test]
fn a_running_game_takes_other_positions() {
    let town = r#"map "town"
place "School" map "town" jump school
place "Lake" map "town" jump school
label start:
    map open "town"
label school:
    "At [renkatsu.here()]."
"#;
    fn pins(ui: &Ui) -> Vec<(String, [Option<Length>; 2])> {
        let map = ui.screens.iter().find(|s| s.name == "place_map").unwrap();
        let all = map.children.iter();
        all.filter_map(|n| Some((n.pin.clone()?, [n.style.xpos, n.style.ypos])))
            .collect()
    }
    let story = Story::start(script(town), &trusted(), StoryOptions::default());
    let next = || match story.next_event() {
        Some(Event::Interact { ui, interaction, .. }) => (ui, interaction),
        other => panic!("{other:?}"),
    };
    let tell = |name: &str, at, moving| {
        let at = [(name.to_owned(), at)].into();
        story.reply(Reply::Places { at, moving });
    };
    let (ui, _) = next();
    assert!(ui.map);
    assert_eq!(pins(&ui), []);
    // While they move, rows are on the picture too.
    tell("Lake", None, true);
    let foot = |x| [Some(Length::Pixels(x)), Some(Length::Pixels(950))];
    let (school, lake) = ("School".to_owned(), "Lake".to_owned());
    assert_eq!(
        pins(&next().0),
        [(school.clone(), foot(480)), (lake.clone(), foot(1440))]
    );
    let at = [Length::Pixels(700), Length::Pixels(400)];
    tell("Lake", Some(at), false);
    assert_eq!(pins(&next().0), [(school, foot(960)), (lake, at.map(Some))]);
    // It is the same question still.
    story.reply(Reply::Choose(1));
    let (ui, said) = next();
    assert!(!ui.map);
    assert!(matches!(said, Interaction::Say { what, .. } if what == "At Lake."));
    story.reply(Reply::Stop);
}

#[test]
fn a_position_is_written_into_its_line() {
    let town = r#"map "town"
place "School" map "town" at (520, 230) icon "school" jump start
place "Lake" map "town" jump start if (1, 2)
place "Hill" map "town" at spot jump start
place "Kitchen" jump start
label start:
    pass
"#;
    let script = script(town);
    let whole = |x, y| Some([Length::Pixels(x), Length::Pixels(y)]);
    let known = [("Lake".to_owned(), None), ("School".to_owned(), whole(520, 230))];
    assert_eq!(script.positions(), known.into());
    let moved = |name, at| {
        let (edit, had) = script.place_at(name, at)?;
        let text = edit.apply(town);
        let line = text.lines().find(|l| l.contains(name)).unwrap().to_owned();
        Some((line, had))
    };
    assert_eq!(
        moved("School", Some("(9, 8)")),
        Some((
            r#"place "School" map "town" at (9, 8) icon "school" jump start"#.into(),
            Some("(520, 230)".into())
        ))
    );
    assert_eq!(
        moved("School", None).unwrap().0,
        r#"place "School" map "town" icon "school" jump start"#
    );
    assert_eq!(
        moved("Lake", Some("(9, 8)")),
        Some((r#"place "Lake" map "town" at (9, 8) jump start if (1, 2)"#.into(), None))
    );
    assert_eq!(moved("Kitchen", Some("(9, 8)")), None);
    assert_eq!(moved("Nowhere", Some("(9, 8)")), None);
}

#[test]
fn places_have_a_size_together_and_each_its_own() {
    fn walk(node: &Node, out: &mut Vec<f32>) {
        out.extend(node.style.zoom);
        node.children.iter().for_each(|n| walk(n, out));
    }
    let town = r#"map "town"
place "School" map "town" at (520, 230) jump school
place "Castle" map "town" at (1200, 500) zoom 1.5 jump school if False
label start:
    map open "town"
label school:
    pass
"#;
    let sizes = |place_size| {
        let options = StoryOptions {
            place_size,
            ..StoryOptions::default()
        };
        let mut out = Vec::new();
        let ui = opened(town, options);
        let map = ui.screens.iter().find(|s| s.name == "place_map").unwrap();
        map.children.iter().for_each(|n| walk(n, &mut out));
        out
    };
    assert_eq!(sizes(None), [1.0, 1.5]);
    assert_eq!(sizes(Some(80)), [0.8, 1.2]);
}

#[test]
fn every_look_shows_places_on_a_map_and_in_rows() {
    let on_map = r##"map "town"
place "School" map "town" at (520, 230) color "#3f78c9" badge jump school
place "Lake" map "town" at (1750, 490) jump school if False
label start:
    map open "town"
label school:
    pass
"##;
    let rows = on_map.replace("at (520, 230) ", "").replace("at (1750, 490) ", "");
    for look in rk_script::gui::PLACES {
        let ui = shown(on_map, look, true);
        let texts = ui.texts();
        assert!(texts.contains(&"Map not provided"), "{look}");
        for text in ["School", "?????"] {
            assert_eq!(texts.iter().filter(|t| **t == text).count(), 1, "{look} {text}");
        }
        assert!(icons(&ui).contains(&"quest"), "{look}");
        assert!(
            !shown(on_map, look, false).texts().contains(&"Map not provided"),
            "{look}"
        );
        let lost = on_map.replace("map \"town\"\n", "map \"town\" \"town.png\"\n");
        let told = "There is no town.png in the folder Story/images";
        assert!(shown(&lost, look, true).texts().contains(&told), "{look}");
        assert_eq!(shown(&rows, look, true).texts(), ["School", "?????"], "{look}");
    }
}
