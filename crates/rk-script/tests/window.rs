// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The text box between lines, and stories told on a page.

mod common;

use common::{alone, options, trusted, Project};
use rk_script::ui::Ui;
use rk_script::{Event, Interaction, LoadFallback, Reply, Story, StoryOptions};

/// What waits, and the texts of the box and the menu: `say[A]` is a box with
/// a line, and `say[]` one without.
fn seen(interaction: &Interaction, ui: &Ui) -> String {
    let kind = match interaction {
        Interaction::Say { .. } => "line".to_owned(),
        Interaction::Menu { .. } => "menu".to_owned(),
        Interaction::Pause { .. } => "pause".to_owned(),
        Interaction::With { seconds } => format!("with {seconds}"),
        Interaction::Screen { name } => format!("screen {name}"),
        Interaction::Timeline { .. } => "timeline".to_owned(),
    };
    let texts = |name: &str| {
        let screens = ui.screens.iter().filter(|s| s.name == name).cloned().collect();
        let only = Ui { screens, ..ui.clone() };
        let all = only.texts().into_iter().filter(|t| !t.is_empty());
        all.map(|t| t.to_string()).collect::<Vec<_>>()
    };
    let mut out = kind;
    for s in &ui.screens {
        if matches!(s.name.as_str(), "say" | "nvl" | "choice") {
            let stays = if s.passing { "" } else { "+" };
            out += &format!(" {}{stays}[{}]", s.name, texts(&s.name).join("|"));
        }
    }
    out
}

struct Played {
    seen: Vec<String>,
    save: Option<Vec<u8>>,
}

/// Plays a story to its end, with these answers first and then going on.
fn run(story: Story, replies: &[Reply]) -> Played {
    let mut replies = replies.iter().cloned();
    let mut played = Played {
        seen: Vec::new(),
        save: None,
    };
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { interaction, ui, .. } => {
                played.seen.push(seen(&interaction, &ui));
                let on = match interaction {
                    Interaction::Menu { .. } => Reply::Choose(0),
                    Interaction::With { .. } => Reply::Advance,
                    _ => Reply::Continue,
                };
                story.reply(replies.next().unwrap_or(on));
            }
            Event::Saved(save) => {
                played.save = Some(save.unwrap());
                story.reply(replies.next().unwrap_or(Reply::Continue));
            }
            Event::Loaded { fallback } => assert_eq!(fallback, LoadFallback::Exact),
            Event::Failed { error, .. } => panic!("{}\n{}", error.message, error.traceback),
            Event::Ended { .. } => return played,
            _ => {}
        }
        assert!(played.seen.len() < 60, "{:?}", played.seen);
    }
    played
}

fn told(name: &str, story: &str, replies: &[Reply]) -> Vec<String> {
    let _alone = alone();
    let project = Project::new(name, &[]);
    run(
        Story::start(project.script(story), &trusted(), choices(&project)),
        replies,
    )
    .seen
}

fn choices(project: &Project) -> StoryOptions {
    options(&project.0)
}

#[test]
fn the_box_stays_between_lines_while_it_is_shown() {
    let story = "\
define config.window = 'hide'
label start:
    \"One.\"
    pause
    window show
    pause
    \"Two.\"
    pause
    $ renpy.pause(1.0)
    window hide dissolve
    pause
    \"Three.\"
    pause
";
    assert_eq!(
        told("box-stays", story, &[]),
        [
            "line say[One.]",
            "pause",
            "with 0.2 say+[]",
            "pause say+[]",
            "line say+[Two.]",
            "pause say+[]",
            "pause say+[]",
            "with 0.5",
            "pause",
            "line say[Three.]",
            "pause",
        ]
    );
}

#[test]
fn window_auto_follows_the_statements() {
    let story = "\
define config.window = 'auto'
define config.window_show_transition = Dissolve(0.2)
define config.window_hide_transition = Dissolve(0.3)
define e = Character('Eva')
label start:
    pause
    e \"One.\"
    $ x = 1
    pause
    scene
    pause
    e \"Two.\"
    menu:
        \"Go\":
            pass
    menu:
        \"Well?\"
        \"Go\":
            pass
    window hide None
    pause
    window auto
    \"Three.\"
    window auto hide
    pause
    window auto show
    pause
";
    assert_eq!(
        told("box-auto", story, &[]),
        [
            "pause",
            "with 0.2 say+[]",
            "line say+[Eva|One.]",
            "pause say+[]",
            "with 0.3",
            "pause",
            "with 0.2 say+[]",
            "line say+[Eva|Two.]",
            "with 0.3",
            "menu choice[Go]",
            "with 0.2 say+[]",
            "menu say+[Well?] choice[Go]",
            "pause",
            "with 0.2 say+[]",
            "line say+[Three.]",
            "with 0.3",
            "pause",
            "with 0.2 say+[]",
            "pause say+[]",
        ]
    );
}

#[test]
fn a_menu_keeps_the_line_someone_says_in_it() {
    let story = "\
define config.window = 'auto'
define config.window_hide_transition = Dissolve(0.3)
define e = Character('Eva')
label start:
    pause
    e \"One.\"
    menu:
        e \"Two?\"

        \"Go\":
            pass
";
    assert_eq!(
        told("menu-said", story, &[]),
        [
            "pause",
            "with 0.2 say+[]",
            "line say+[Eva|One.]",
            "menu say+[Eva|Two?] choice[Go]",
        ]
    );
}

const PAGES: &str = "\
define e = Character('Eva', kind=nvl)
define config.window = 'hide'
default n = 0
label start:
    e \"One.\"
    nvl_narrator \"Two.\"
    pause
    $ n = renpy.random.randint(1, 1)
    e \"Three\"
    extend \", and more.\"
    menu (nvl=True):
        \"Left\":
            pass
        \"Right\":
            pass
    nvl clear
    e \"Four.\"
    \"In the box.\"
    e \"Five.\"
";

#[test]
fn lines_fill_a_page_until_it_is_cleared() {
    let expected = [
        "line nvl[Eva|One.]",
        "line nvl[Eva|One.|Two.]",
        "pause",
        "line nvl[Eva|One.|Two.|Eva|Three]",
        "line nvl[Eva|One.|Two.|Eva|Three{fast}, and more.]",
        "menu nvl[Eva|One.|Two.|Eva|Three{fast}, and more.|Left|Right]",
        "line nvl[Eva|Four.]",
        "line say[In the box.]",
        "line nvl[Eva|Four.|Eva|Five.]",
    ];
    assert_eq!(told("page", PAGES, &[]), expected);
    // Back to the second line, and on again.
    let back = Reply::Rollback;
    let go = Reply::Continue;
    let seen = told("page-back", PAGES, &[go.clone(), go, back]);
    assert_eq!(seen[..4], [expected[0], expected[1], expected[2], expected[1]]);
    assert_eq!(seen[4..], expected[2..]);
}

#[test]
fn a_page_comes_back_with_a_save() {
    let _alone = alone();
    let project = Project::new("page-save", &[]);
    let start = Story::start(project.script(PAGES), &trusted(), choices(&project));
    let replies = [
        Reply::Continue,
        Reply::Continue,
        Reply::Continue,
        Reply::Save,
        Reply::Stop,
    ];
    let played = run(start, &replies);
    let save = played.save.unwrap();
    let again = Story::load(project.script(PAGES), &save, &trusted(), choices(&project)).unwrap();
    assert_eq!(run(again, &[]).seen, told_from(&played.seen, 3));
}

#[test]
fn a_page_that_went_with_its_line_fades_from_sight() {
    let story = "\
define config.window = 'hide'
label start:
    nvl_narrator \"One.\"
    nvl hide dissolve
    \"Two.\"
";
    assert_eq!(
        told("page-fades", story, &[]),
        ["line nvl[One.]", "with 0 nvl+[One.]", "with 0.5", "line say[Two.]"]
    );
}

/// The rest of the page story from a line on, as it is told without a save.
fn told_from(seen: &[String], line: usize) -> Vec<String> {
    let mut all = seen[line..line + 1].to_vec();
    all.extend(
        [
            "line nvl[Eva|One.|Two.|Eva|Three{fast}, and more.]",
            "menu nvl[Eva|One.|Two.|Eva|Three{fast}, and more.|Left|Right]",
            "line nvl[Eva|Four.]",
            "line say[In the box.]",
            "line nvl[Eva|Four.|Eva|Five.]",
        ]
        .map(String::from),
    );
    all
}

#[test]
fn a_page_stays_and_goes_as_the_box_does() {
    let story = "\
define narrator = nvl_narrator
define menu = nvl_menu
define config.window = 'auto'
define config.nvl_list_length = 2
define box = Character(None, kind=adv)
define alone = Character('Ada', kind=nvl, clear=True)
label start:
    \"One.\"
    \"Two.\"
    pause
    \"Three.\"
    menu:
        \"Well?\"
        \"Go\":
            pass
    nvl hide dissolve
    pause
    nvl show dissolve
    box \"Box.\"
    alone \"Last.\"
    \"New.\"
";
    assert_eq!(
        told("page-auto", story, &[]),
        [
            "with 0",
            "with 0.2 nvl+[]",
            "line nvl+[One.]",
            "line nvl+[One.|Two.]",
            "pause nvl+[One.|Two.]",
            "line nvl+[Two.|Three.]",
            "menu nvl+[Three.|Well?|Go]",
            "with 0.5",
            "pause",
            "with 0.5 nvl+[Three.|Well?]",
            "line say+[Box.]",
            "line nvl+[Well?|Ada|Last.]",
            "line nvl+[New.]",
        ]
    );
}

#[test]
fn a_menu_on_the_page_keeps_it_in_sight() {
    let story = "\
define config.window = 'auto'
label start:
    nvl_narrator \"One.\"
    menu (nvl=True):
        \"Go\":
            pass
    nvl_narrator \"Two.\"
";
    let seen = told("page-menu", story, &[]);
    assert_eq!(
        seen[2..],
        ["line nvl+[One.]", "menu nvl+[One.|Go]", "line nvl+[One.|Two.]"]
    );
}

#[test]
fn modes_bring_transitions_between_the_box_and_the_page() {
    let story = "\
define e = Character('Eva', kind=nvl)
define config.adv_nvl_transition = dissolve
define config.nvl_adv_transition = Dissolve(0.3)
default seen = []
init python:
    config.mode_callbacks.append(lambda new, old: store.seen.append(new))
    def own(items, **kwargs):
        store.seen.append('own')
        return items[-1][1]
label start:
    \"One.\"
    e \"Two.\"
    \"Three.\"
    $ menu = own
    menu:
        \"Go\":
            \"No.\"
        \"Stay\":
            \"[seen] [renpy.get_mode()]\"
";
    assert_eq!(
        told("page-modes", story, &[]),
        [
            "line say[One.]",
            "with 0.5 nvl+[]",
            "line nvl+[Eva|Two.]",
            "with 0.3 say+[]",
            "line say+[Three.]",
            "line say+[['say', 'nvl', 'say', 'own'] say]",
        ]
    );
}
