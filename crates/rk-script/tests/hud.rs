// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `hud button`: the time and the buttons that show while the player picks
//! something.

mod common;

use std::sync::Arc;

use common::trusted;
use rk_script::lint::ProjectNames;
use rk_script::ui::{Kind, Node};
use rk_script::{Event, Interaction, Reply, Script, Story, StoryOptions, Ui};

const HOUSE: &str = r#"clock slots "Morning" "Evening"
default things = 0
default late = False
map "town"
place "Park" map "town" jump park
place "Lake" map "town" jump park refuse "Too cold." if True
hud button "Map" map "town" if not late
hud button "Bag" key "b" badge if things call bag
hud button "Wait" call wait
hud button "Leave" jump leave

label start:
    "Home."
    pick house:
        "Window":
            "It rains."
    jump house
label bag:
    "[things] things."
    $ things += 1
    return
label wait:
    clock advance
    return
label park:
    "The park, [renkatsu.here()]."
    $ late = True
    hud hide
    jump house
label leave:
    "Gone."
    return
"#;

fn script(text: &str) -> Arc<Script> {
    let script = common::load([("a.rks", text)]);
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    Arc::new(script)
}

fn walk<'a>(node: &'a Node, see: &mut impl FnMut(&'a Node)) {
    see(node);
    node.children.iter().for_each(|child| walk(child, see));
}

fn texts(node: &Node) -> Vec<&str> {
    let mut out = Vec::new();
    walk(node, &mut |n| {
        if let Kind::Text { text, .. } = &n.kind {
            out.push(text.as_str());
        }
    });
    out
}

/// What the time and the buttons say.
fn hud(ui: &Ui) -> Vec<&str> {
    let hud = ui.screens.iter().filter(|s| s.name == "pick_hud");
    hud.flat_map(|s| &s.children).flat_map(texts).collect()
}

/// A story that is played by what is clicked.
struct Game {
    story: Story,
    ui: Box<Ui>,
    asked: Interaction,
}

impl Game {
    fn new(text: &str) -> Game {
        Game::of(Story::start(script(text), &trusted(), StoryOptions::default()))
    }

    fn of(story: Story) -> Game {
        let (ui, asked) = Game::next(&story);
        Game { story, ui, asked }
    }

    fn next(story: &Story) -> (Box<Ui>, Interaction) {
        loop {
            match story.next_event() {
                Some(Event::Interact { ui, interaction, .. }) => return (ui, interaction),
                Some(Event::Failed { error, .. }) => panic!("{error}"),
                None => panic!("the story is over"),
                _ => {}
            }
        }
    }

    fn reply(&mut self, reply: Reply) -> &mut Game {
        self.story.reply(reply);
        (self.ui, self.asked) = Game::next(&self.story);
        self
    }

    fn click(&mut self, name: &str) -> &mut Game {
        let mut action = None;
        for node in self.ui.screens.iter().flat_map(|s| &s.children) {
            walk(node, &mut |n| {
                if texts(n).contains(&name) {
                    action = n.button.as_ref().and_then(|b| b.action).or(action);
                }
            });
        }
        let action = action.unwrap_or_else(|| panic!("no button {name} at {}", self.asks()));
        self.reply(Reply::Act { action, value: None })
    }

    fn asks(&self) -> String {
        match &self.asked {
            Interaction::Say { what, .. } => what.clone(),
            Interaction::Menu { choices } => choices.join(" / "),
            other => format!("{other:?}"),
        }
    }
}

const NEXT: Reply = Reply::Continue;

#[test]
fn the_buttons_show_while_the_player_picks() {
    let mut game = Game::new(HOUSE);
    assert_eq!(hud(&game.ui), [""; 0]);
    game.reply(NEXT);
    assert_eq!(game.asks(), "Window");
    assert_eq!(
        hud(&game.ui),
        ["Morning", "Monday, day 1", "Map", "Bag", "Wait", "Leave"]
    );
    game.reply(Reply::Choose(0));
    assert_eq!((game.asks().as_str(), hud(&game.ui).len()), ("It rains.", 0));
}

#[test]
fn a_called_label_returns_to_what_waits() {
    let mut game = Game::new(HOUSE);
    game.reply(NEXT).click("Bag");
    assert_eq!(game.asks(), "0 things.");
    game.reply(NEXT);
    assert_eq!(game.asks(), "Window");
    game.click("Bag");
    assert_eq!(game.asks(), "1 things.");
    // Back over the label and the button that led to it.
    game.reply(Reply::Rollback);
    assert_eq!(game.asks(), "Window");
    game.reply(Reply::Rollback);
    assert_eq!(game.asks(), "0 things.");
    game.reply(NEXT).click("Wait");
    assert_eq!((game.asks().as_str(), hud(&game.ui)[0]), ("Window", "Evening"));
    game.click("Leave");
    assert_eq!(game.asks(), "Gone.");
}

#[test]
fn a_map_opens_over_what_waits() {
    let mut game = Game::new(HOUSE);
    game.reply(NEXT).click("Map");
    assert_eq!(game.asks(), "Park / Lake / Close");
    // Closing it, or going back, shows the same thing again.
    game.click("Lake");
    assert_eq!(game.asks(), "Too cold.");
    game.reply(NEXT);
    assert_eq!(game.asks(), "Park / Lake / Close");
    game.reply(Reply::Choose(2));
    assert_eq!(game.asks(), "Window");
    game.click("Map").reply(Reply::Rollback);
    assert_eq!(game.asks(), "Window");
    game.click("Map").click("Park");
    assert_eq!(game.asks(), "The park, Park.");
    // The story has hidden them since.
    game.reply(NEXT);
    assert_eq!((game.asks().as_str(), hud(&game.ui).len()), ("Window", 0));
}

#[test]
fn a_map_runs_nothing_twice() {
    let story = r#"default n = 0
map "town"
place "Park" map "town" at (1, 1) jump start
hud button "Map" map "town"
hud button "Wait" jump wait

label start:
    pick:
        "Window" caption "Window":
            "[n] waits."
    return

label wait:
    $ n += 1
    jump start
"#;
    let mut game = Game::new(story);
    game.click("Wait").click("Map").reply(Reply::Choose(1));
    game.reply(Reply::Choose(0));
    assert_eq!(game.asks(), "1 waits.");
}

#[test]
fn a_save_over_a_map_goes_on_there() {
    let mut game = Game::new(HOUSE);
    game.reply(NEXT).click("Map");
    game.story.reply(Reply::Save);
    let save = loop {
        if let Some(Event::Saved(save)) = game.story.next_event() {
            break save.unwrap();
        }
    };
    let story = Story::load(script(HOUSE), &save, &trusted(), StoryOptions::default()).unwrap();
    let mut game = Game::of(story);
    assert_eq!(game.asks(), "Park / Lake / Close");
    game.reply(Reply::Choose(2));
    assert_eq!(game.asks(), "Window");
}

#[test]
fn a_story_starts_at_a_line_behind_a_button() {
    let line = |text: &str| HOUSE.lines().position(|l| l.contains(text)).unwrap() as u32 + 1;
    let begins = |text: &str| {
        let options = StoryOptions {
            from_line: Some(("a.rks".into(), line(text))),
            ..StoryOptions::default()
        };
        Game::of(Story::start(script(HOUSE), &trusted(), options))
    };
    let mut game = begins("[things] things.");
    assert_eq!(game.asks(), "0 things.");
    game.reply(NEXT);
    assert_eq!(game.asks(), "Window");
    assert_eq!(begins("The park").asks(), "The park, None.");
}

#[test]
fn what_a_button_shows() {
    let text = r#"hud button "Diary" badge "love" call open
hud button "Notes" icon "quests" badge if False call open
hud button "Cards" call open
label start:
    pick:
        "Window":
            pass
label open:
    return
"#;
    let game = Game::new(text);
    let mut icons = Vec::new();
    for node in game
        .ui
        .screens
        .iter()
        .filter(|s| s.name == "pick_hud")
        .flat_map(|s| &s.children)
    {
        walk(node, &mut |n| {
            if let Kind::Icon { name } = &n.kind {
                icons.push(name.as_str());
            }
        });
    }
    assert_eq!(icons, ["diary", "love", "quests"]);
    // Without a clock there is no time.
    assert_eq!(hud(&game.ui), ["Diary", "Notes", "Cards"]);
}

#[test]
fn mistakes_in_a_button_are_told() {
    let told = |line: &str| {
        let script = common::load([("a.rks", &format!("{line}\nlabel start:\n    return\n"))]);
        script
            .diagnostics
            .iter()
            .map(|d| d.message.clone())
            .collect::<Vec<_>>()
            .join(" ")
    };
    assert!(told("hud button \"Bag\"").contains("'call' or 'jump'"));
    assert!(told("hud button \"Bag\" jump start call start").contains("'jump' or 'call', not both"));
    assert!(told("hud button \"Bag\" color \"#fff\" call start").contains("icon"));
    assert_eq!(told("hud button \"Bag\" key \"b\" if True call start"), "");
}

#[test]
fn a_button_that_leads_nowhere_is_marked() {
    let text = r#"map "town"
place "Park" map "town" jump start
hud button "Map" map "twn"
hud button "Bag" icon "bga" call opne
label start:
    return
label open:
    return
"#;
    let script = script(text);
    let names = ProjectNames::default();
    let told: Vec<(u32, String, String)> = script
        .lint_project(&names)
        .iter()
        .map(|d| {
            let span = d.span.start as usize..d.span.end as usize;
            (d.line, text[span].to_owned(), d.fixes[0].edits[0].1.clone())
        })
        .collect();
    let mark = |line, wrong: &str, right: &str| (line, wrong.to_owned(), right.to_owned());
    assert_eq!(
        told,
        [mark(3, "twn", "town"), mark(4, "bga", "bag"), mark(4, "opne", "open")]
    );
}

const NOVEL: &str = include_str!("../../rk-studio/templates/novel/script.rks");

/// Goes on through what is said, and answers what it said.
fn talk(game: &mut Game) -> Vec<String> {
    let mut said = Vec::new();
    while !matches!(game.asked, Interaction::Menu { .. }) {
        if matches!(game.asked, Interaction::Say { .. }) {
            said.push(game.asks());
        }
        game.reply(NEXT);
    }
    said
}

fn pick(game: &mut Game, name: &str) -> Vec<String> {
    let there = game.asks();
    let n = there.split(" / ").position(|c| c == name);
    game.reply(Reply::Choose(n.unwrap_or_else(|| panic!("no {name} in {there}"))));
    talk(game)
}

#[test]
fn the_story_of_the_visual_novel_template_can_be_played() {
    let mut game = Game::new(NOVEL);
    assert_eq!(talk(&mut game).len(), 1);
    assert_eq!(hud(&game.ui), ["Morning", "Monday, day 1", "Map", "Wait"]);
    pick(&mut game, "Bookcase");
    assert_eq!(hud(&game.ui)[3], "Bag");
    game.click("Map").click("Library");
    assert_eq!(talk(&mut game), ["The library opens in the afternoon."]);
    game.click("Courtyard");
    assert_eq!(game.asks(), "Talk / Library");
    assert_eq!(pick(&mut game, "Talk"), ["Hello. Is that library book still at home?"]);
    pick(&mut game, "It goes back today.");
    game.click("Wait");
    // Aki has gone to the library, and so does the player.
    assert_eq!(game.asks(), "Library");
    pick(&mut game, "Library");
    assert_eq!(game.asks(), "Talk / Counter / Shelf / Courtyard");
    assert_eq!(pick(&mut game, "Counter"), ["The book is back in time."]);
    pick(&mut game, "Shelf");
    game.click("Bag");
    assert_eq!(talk(&mut game), ["A novel with a blue cover, for Aki."]);
    assert_eq!(pick(&mut game, "Talk").len(), 2);
    game.click("Wait").click("Map").click("Bedroom");
    game.reply(Reply::Choose(1));
    while !matches!(game.asked, Interaction::Say { .. }) {
        game.reply(NEXT);
    }
    assert_eq!(game.asks(), "The book is back in the library, and Aki has her novel.");
}
