// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The game's screens: what the story sends to draw, and what its actions
//! do.

mod common;

use std::path::{Path, PathBuf};
use std::sync::Arc;

use rk_script::ui::{Kind, Length, Node, Ui};
use rk_script::{gui, Advance, Ending, Event, Interaction, Opening, Reply, Script, Story, StoryOptions, Trusted};

/// A story, and the interaction it waits in.
struct Playing {
    story: Story,
    interaction: Interaction,
    ui: Ui,
    again: bool,
    advance: Option<Advance>,
    /// The pictures asked for, and the save to load.
    pictures: Vec<PathBuf>,
    loads: Option<PathBuf>,
    scene: Option<String>,
}

impl Playing {
    fn start(source: &str) -> Playing {
        Playing::with(source, StoryOptions::default())
    }

    fn with(source: &str, options: StoryOptions) -> Playing {
        let script = script(&[("Story/start.rks", source)]);
        let story = Story::start(Arc::new(script), &Trusted::assume("tests"), options);
        Playing::wait(story)
    }

    fn wait(story: Story) -> Playing {
        let mut playing = Playing {
            story,
            interaction: Interaction::Pause { seconds: None },
            ui: Ui::default(),
            again: false,
            advance: None,
            pictures: Vec::new(),
            loads: None,
            scene: None,
        };
        playing.next();
        playing
    }

    fn next(&mut self) {
        loop {
            match self.story.next_event() {
                // The text box of Ren'Py's own files comes and goes.
                Some(Event::Interact {
                    interaction: Interaction::With { .. },
                    ..
                }) => self.story.reply(Reply::Advance),
                Some(Event::Interact {
                    interaction,
                    ui,
                    again,
                    advance,
                    stage,
                    ..
                }) => {
                    self.scene = stage.scene.clone();
                    self.interaction = interaction;
                    self.ui = *ui;
                    self.again = again;
                    self.advance = advance.map(|a| *a);
                    return;
                }
                Some(Event::Picture { file, .. }) => self.pictures.push(file),
                Some(Event::Load { file }) => self.loads = Some(file),
                Some(Event::RolledBack | Event::Loaded { .. } | Event::Saved(Ok(_))) => {}
                other => panic!("{other:?}"),
            }
        }
    }

    fn reply(&mut self, reply: Reply) {
        self.story.reply(reply);
        self.next();
    }

    /// Clicks the button with this text in it.
    fn click(&mut self, text: &str) {
        let action = self.button(text).unwrap_or_else(|| panic!("{text} takes no clicks"));
        self.act(action, None);
    }

    fn act(&mut self, action: usize, value: Option<&str>) {
        let value = value.map(str::to_owned);
        self.reply(Reply::Act { action, value });
    }

    fn button(&self, text: &str) -> Option<usize> {
        find(&self.ui, &|n| n.button.is_some() && texts(n).contains(&text))
            .unwrap_or_else(|| panic!("no button {text} in {:?}", self.ui.texts()))
            .button
            .as_ref()
            .unwrap()
            .action
    }

    fn text(&self, text: &str) -> &Node {
        find(
            &self.ui,
            &|n| matches!(&n.kind, Kind::Text { text: t, .. } if t == text),
        )
        .unwrap_or_else(|| panic!("no text {text} in {:?}", self.ui.texts()))
    }

    fn screens(&self) -> Vec<&str> {
        self.ui.screens.iter().map(|s| s.name.as_str()).collect()
    }
}

fn script(files: &[(&str, &str)]) -> Script {
    let script = common::load(files.iter().copied());
    assert!(script.diagnostics.is_empty(), "{:#?}", script.diagnostics);
    script
}

fn walk<'a>(node: &'a Node, out: &mut Vec<&'a Node>) {
    out.push(node);
    for child in &node.children {
        walk(child, out);
    }
}

fn texts(node: &Node) -> Vec<&str> {
    let mut all = Vec::new();
    walk(node, &mut all);
    all.iter()
        .filter_map(|n| match &n.kind {
            Kind::Text { text, .. } => Some(text.as_str()),
            _ => None,
        })
        .collect()
}

fn find<'a>(ui: &'a Ui, wanted: &dyn Fn(&Node) -> bool) -> Option<&'a Node> {
    let mut all = Vec::new();
    for node in ui.screens.iter().flat_map(|s| &s.children) {
        walk(node, &mut all);
    }
    all.into_iter().find(|n| wanted(n))
}

/// The one element of a kind.
fn kind<'a>(ui: &'a Ui, wanted: &dyn Fn(&Kind) -> bool) -> &'a Kind {
    &find(ui, &|n| wanted(&n.kind)).expect("no such element").kind
}

#[test]
fn the_built_in_files_read() {
    script(gui::FILES);
}

#[test]
fn a_line_shows_the_say_screen() {
    let mut p = Playing::start(
        "define e = Character(\"Sumire\", who_color=\"#f00\", what_size=40)\n\
         label start:\n    $ mood = \"a [b] c\"\n    e \"I feel [mood].\"\n    \"Nobody speaks.\"\n",
    );
    assert_eq!(p.screens(), ["say", "quick_menu"]);
    assert_eq!(p.ui.texts(), ["Sumire", "I feel a [b] c."]);
    // The plate behind the name is red.
    assert_eq!(p.text("Sumire").style.color, Some([255; 4]));
    assert_eq!(p.text("I feel a [b] c.").style.size, Some(40.0));
    p.reply(Reply::Continue);
    assert_eq!(p.ui.texts(), ["Nobody speaks."]);
    assert_eq!(p.text("Nobody speaks.").style.size, Some(33.0));
}

#[test]
fn a_choice_is_a_button() {
    let mut p = Playing::start(
        "label start:\n    menu:\n        \"Where to?\"\n        \"Left\":\n            \"You went left.\"\n        \
         \"Right\":\n            \"You went right.\"\n",
    );
    assert_eq!(p.screens(), ["say", "choice", "quick_menu"]);
    assert_eq!(p.ui.texts(), ["Where to?", "Left", "Right"]);
    p.click("Right");
    assert_eq!(p.ui.texts(), ["You went right."]);
    // Back, and forward again the same way.
    p.reply(Reply::Rollback);
    assert_eq!(p.ui.texts(), ["Where to?", "Left", "Right"]);
    p.reply(Reply::RollForward);
    assert_eq!(p.ui.texts(), ["You went right."]);
}

#[test]
fn the_look_comes_from_the_settings_and_the_script() {
    let line = "label start:\n    \"Hi.\"\n";
    let window = |p: &Playing| find(&p.ui, &|n| n.id == "window").unwrap().style.clone();
    let icon = |p: &Playing| {
        find(&p.ui, &|n| matches!(n.kind, Kind::Icon { .. }))
            .unwrap()
            .style
            .color
    };
    let p = Playing::start(line);
    assert_eq!(window(&p).rounded, Some([30.0; 4]));
    assert_eq!(icon(&p), Some([0xf0, 0x8d, 0, 255]));

    let options = StoryOptions {
        theme: Some("boxed light".into()),
        accent: Some("#112233".into()),
        ..Default::default()
    };
    let p = Playing::with(line, options.clone());
    assert_eq!(window(&p).rounded, Some([4.0; 4]));
    assert_eq!(icon(&p), Some([0x11, 0x22, 0x33, 255]));

    // The script's own accent wins, and what is made from it follows.
    let own = "define gui.accent_color = \"#804020\"\nstyle say_window:\n    rounded 12\n\
               define e = Character(\"E\")\nlabel start:\n    e \"Hi.\"\n";
    let p = Playing::with(own, options);
    assert_eq!(window(&p).rounded, Some([12.0; 4]));
    assert_eq!(window(&p).border, Some(1.0));
    assert_eq!(icon(&p), Some([0x80, 0x40, 0x20, 255]));
    assert_eq!(p.text("E").style.color, Some([0x60, 0x30, 0x18, 255]));
}

#[test]
fn a_project_replaces_a_screen() {
    let p = Playing::start(
        "screen say(who, what):\n    text \"[who]: [what]\" id \"what\"\nlabel start:\n    \"Bob\" \"Hello.\"\n",
    );
    assert_eq!(p.ui.texts(), ["Bob: Hello."]);
}

const COUNTER: &str = r#"
default total = 0
screen counter(step, title="Counter"):
    default clicks = 0
    modal True
    vbox:
        label title
        text "[clicks] of [total]"
        for i, name in enumerate(["Add", "Skip", "Never"]):
            if name == "Skip":
                continue
            textbutton "[name] [i]":
                action [SetScreenVariable("clicks", clicks + 1), SetVariable("total", total + step)]
                sensitive name != "Never"
        textbutton "Done" action Return(clicks)
        textbutton "Leave" action Jump("left")
label start:
    call screen counter(5)
    "You clicked [_return] times, for [total]."
    return
label left:
    "You left."
"#;

#[test]
fn a_called_screen_keeps_its_variables() {
    let mut p = Playing::start(COUNTER);
    assert_eq!(p.interaction, Interaction::Screen { name: "counter".into() });
    assert_eq!(p.ui.texts(), ["Counter", "0 of 0", "Add 0", "Never 2", "Done", "Leave"]);
    assert!(p.ui.screens[0].modal && !p.again);
    assert_eq!(p.button("Never 2"), None);
    p.click("Add 0");
    assert!(p.again);
    p.click("Add 0");
    assert_eq!(p.ui.texts()[1], "2 of 10");
    p.click("Done");
    assert_eq!(p.ui.texts(), ["You clicked 2 times, for 10."]);
    p.reply(Reply::Rollback);
    assert_eq!(p.ui.texts()[1], "0 of 0");
    p.click("Leave");
    assert_eq!(p.ui.texts(), ["You left."]);
}

const SHOWN: &str = r#"
default name = "Aki"
screen badge(text_shown, size=20):
    zorder -1
    frame:
        style_prefix "badge"
        text text_shown size size
screen panel():
    default open = False
    use section("One", 1):
        text "inside [name]"
    use section("Two", 2):
        if open:
            text "open"
        textbutton "Toggle" action ToggleScreenVariable("open")
screen section(title, number):
    default count = number
    vbox:
        textbutton title action SetLocalVariable("count", count + 10)
        text "[count]"
        transclude
label start:
    show screen badge("first")
    "One."
    show screen badge("second", size=30)
    show screen panel
    "Two."
    hide screen badge
    "Three."
"#;

#[test]
fn shown_screens_stay_and_roll_back() {
    let mut p = Playing::start(SHOWN);
    assert_eq!(p.screens(), ["badge", "say", "quick_menu"]);
    assert_eq!(p.text("first").style.size, Some(20.0));
    p.reply(Reply::Continue);
    assert_eq!(p.screens(), ["badge", "panel", "say", "quick_menu"]);
    assert_eq!(p.text("second").style.size, Some(30.0));
    let panel = |p: &Playing| p.ui.texts().into_iter().skip(1).map(str::to_owned).collect::<Vec<_>>();
    assert_eq!(panel(&p), ["One", "1", "inside Aki", "Two", "2", "Toggle", "Two."]);
    p.click("Toggle");
    p.click("Two");
    assert_eq!(
        panel(&p),
        ["One", "1", "inside Aki", "Two", "12", "open", "Toggle", "Two."]
    );
    p.reply(Reply::Continue);
    // A save keeps them, with their variables.
    p.story.reply(Reply::Save);
    let Some(Event::Saved(Ok(save))) = p.story.next_event() else {
        panic!("no save")
    };
    let script = script(&[("Story/start.rks", SHOWN)]);
    let loaded = Story::load(
        Arc::new(script),
        &save,
        &Trusted::assume("tests"),
        StoryOptions::default(),
    );
    let loaded = Playing::wait(loaded.unwrap());
    assert_eq!(loaded.ui.texts(), p.ui.texts());

    assert_eq!(p.screens(), ["panel", "say", "quick_menu"]);
    assert_eq!(p.ui.texts()[4], "12");
    p.reply(Reply::Rollback);
    assert_eq!(p.screens(), ["badge", "panel", "say", "quick_menu"]);
    p.reply(Reply::Rollback);
    assert_eq!(p.screens(), ["badge", "say", "quick_menu"]);
    assert_eq!(p.ui.texts(), ["first", "One."]);
}

#[test]
fn bars_and_inputs_give_their_value() {
    let mut p = Playing::start(
        "default volume = 3\nscreen mixer():\n    bar value VariableValue(\"volume\", 10)\n    \
         text \"[volume]\"\n    key \"K_x\" action Return(\"x\")\n    timer 2.5 action Return(\"late\")\n\
         label start:\n    call screen mixer\n    $ name = renpy.input(\"Who are you?\", default=\"Aki\", length=8)\n    \
         \"[name], [volume], [_return]\"\n",
    );
    let &Kind::Bar { value, range, action } = kind(&p.ui, &|k| matches!(k, Kind::Bar { .. })) else {
        unreachable!()
    };
    assert_eq!((value, range), (3.0, 10.0));
    p.act(action.unwrap(), Some("7.2"));
    assert_eq!(p.ui.texts(), ["7"]);
    let screen = &p.ui.screens[0];
    assert_eq!((screen.timers[0].seconds, screen.timers[0].repeat), (2.5, false));
    assert_eq!(screen.keys[0].key, "K_x");
    let action = screen.keys[0].action;
    p.act(action, None);

    assert_eq!(p.ui.texts(), ["Who are you?"]);
    let Kind::Input {
        text, length, entered, ..
    } = kind(&p.ui, &|k| matches!(k, Kind::Input { .. }))
    else {
        unreachable!()
    };
    assert_eq!((text.as_str(), *length), ("Aki", Some(8)));
    let entered = entered.unwrap();
    p.act(entered, Some("[1/0]"));
    assert_eq!(p.ui.texts(), ["[1/0], 7, x"]);
}

/// Text from a variable may come from the player or a save, so it only
/// takes plain names, never code.
#[test]
fn text_from_a_variable_runs_no_code() {
    let p = Playing::start(
        "default a = \"[b] and [__import__('os').getcwd()]\"\ndefault b = \"bee\"\ndefault c = \"say [b!u]\"\n\
         screen s():\n    text a\n    text c\n    text \"[1 + 1]\"\nlabel start:\n    call screen s\n",
    );
    assert_eq!(p.ui.texts(), ["[b] and [__import__('os').getcwd()]", "say BEE", "2"]);
}

#[test]
fn a_menu_may_name_its_screen() {
    let mut p = Playing::start(
        "screen cards(items, heading):\n    text heading\n    for i in items:\n        \
         textbutton \"[i.caption] ([i.kwargs[cost]])\" action i.action\n\
         label start:\n    $ cost = \"cost\"\n    menu (screen=\"cards\", heading=\"Shop\"):\n        \"Tea\" (cost=2):\n            \
         \"Tea it is.\"\n        \"Cake\" (cost=5):\n            \"Cake it is.\"\n",
    );
    assert_eq!(p.ui.texts(), ["Shop", "Tea (2)", "Cake (5)"]);
    p.click("Cake (5)");
    assert_eq!(p.ui.texts(), ["Cake it is."]);
}

#[test]
fn an_error_in_a_screen_says_where() {
    let script = script(&[(
        "Story/start.rks",
        "screen s():\n    vbox:\n        text \"a\"\n        text missing\nlabel start:\n    call screen s\n",
    )]);
    let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
    let Some(Event::Failed { error, .. }) = story.next_event() else {
        panic!("it should fail")
    };
    assert_eq!((error.file.as_str(), error.line), ("Story/start.rks", 4), "{error:?}");
    assert!(error.message.contains("missing"), "{error:?}");
}

#[test]
fn styles_settle_as_in_ren_py() {
    let p = Playing::start(
        "style button:\n    hover_background \"#111\"\n    background \"#222\"\n    padding (1, 2)\n    align (0.5, 1.0)\n\
         style big_button is button:\n    selected_background \"#333\"\n    xpadding 9\n\
         style big_button_text:\n    size 50\nscreen s():\n    style_prefix \"big\"\n    \
         textbutton \"a\" action Return() selected False\n    textbutton \"b\" action Return() selected True text_size 10\n\
         label start:\n    call screen s\n",
    );
    let fill = |s: &rk_script::ui::Style| match &s.background.as_ref().unwrap().kind {
        Kind::Solid { color } => color[0],
        other => panic!("{other:?}"),
    };
    let button = |t: &str| find(&p.ui, &|n| n.button.is_some() && texts(n) == [t]).unwrap();
    let (a, b) = (button("a"), button("b"));
    assert_eq!((fill(&a.style), fill(a.hover.as_ref().unwrap())), (0x22, 0x11));
    assert_eq!(fill(&b.style), 0x33);
    assert!(b.hover.is_none());
    let px = Length::Pixels;
    assert_eq!(a.style.padding, Some([px(9), px(2), px(9), px(2)]));
    assert_eq!(
        (a.style.xpos, a.style.yanchor),
        (Some(Length::Part(0.5)), Some(Length::Part(1.0)))
    );
    assert_eq!(p.text("a").style.size, Some(50.0));
    assert_eq!(p.text("b").style.size, Some(10.0));
}

/// A project that has its own full copy of our files, as Customise makes
/// it, looks the same until it is changed.
#[test]
fn a_customised_project_looks_the_same() {
    let start = ("Story/start.rks", "label start:\n    \"Bob\" \"Hi.\"\n");
    let copies = [
        (gui::COPIES[0], gui::FILES[0].1),
        (gui::COPIES[1], gui::FILES[1].1),
        start,
    ];
    let show = |files: &[(&str, &str)]| {
        let story = Story::start(
            Arc::new(script(files)),
            &Trusted::assume("tests"),
            StoryOptions {
                theme: Some("boxed dark".into()),
                ..Default::default()
            },
        );
        Playing::wait(story).ui
    };
    assert_eq!(show(&copies), show(&[start]));
}

/// The files Ren'Py makes for a new project, when it is installed:
/// `RK_RENPY_GAME` names a game folder with `gui.rpy` and `screens.rpy`.
#[test]
fn ren_pys_own_screens_show() {
    let Some(game) = std::env::var_os("RK_RENPY_GAME") else {
        return;
    };
    let game = Path::new(&game);
    let read = |name: &str| std::fs::read_to_string(game.join(name)).unwrap();
    let (g, s, o) = (read("gui.rpy"), read("screens.rpy"), read("options.rpy"));
    let start = "define e = Character(\"Eileen\", color=\"#c8ffc8\")\nlabel start:\n    e \"Hi.\"\n    menu:\n        \
                 \"One\":\n            pass\n        \"Two\":\n            pass\n    \
                 $ renpy.notify(\"Noted.\")\n    $ renpy.input(\"Name?\")\n";
    let script = script(&[
        ("Story/gui.rks", &g),
        ("Story/screens.rks", &s),
        ("Story/options.rks", &o),
        ("Story/start.rks", start),
    ]);
    let playing = Arc::new(script);
    let story = Story::start(playing.clone(), &Trusted::assume("tests"), StoryOptions::default());
    let mut p = Playing::wait(story);
    assert_eq!(p.screens(), ["say", "quick_menu"]);
    assert_eq!(p.ui.texts()[..2], ["Eileen", "Hi."]);
    // Its buttons are as wide as their words: our sizes are not theirs.
    let button = find(&p.ui, &|n| n.button.is_some()).unwrap();
    assert_eq!((texts(button), button.style.xminimum), (vec!["Back"], None));
    p.click("History");
    assert!(p.ui.menu && p.ui.texts().contains(&"Hi."), "{:?}", p.ui.texts());
    p.click("Return");
    assert!(!p.ui.menu);
    p.reply(Reply::Continue);
    p.click("Two");
    assert!(p.ui.texts().contains(&"Name?"), "{:?}", p.ui.texts());
    assert!(p.ui.texts().contains(&"Noted."), "{:?}", p.ui.texts());

    // Every other screen there shows too. Buttons of what comes later
    // (saves, preferences) are there, but take no clicks.
    for screen in [
        "main_menu",
        "navigation",
        "about",
        "save",
        "load",
        "preferences",
        "history",
        "help",
        "confirm(\"Sure?\", Return(), Return())",
        "skip_indicator",
        "nvl([], [])",
    ] {
        let start = format!("label start:\n    call screen {screen}\n");
        let script = self::script(&[
            ("Story/gui.rks", &g),
            ("Story/screens.rks", &s),
            ("Story/options.rks", &o),
            ("Story/start.rks", &start),
        ]);
        let story = Story::start(Arc::new(script), &Trusted::assume("tests"), StoryOptions::default());
        match story.next_event() {
            Some(Event::Interact { .. }) => {}
            other => panic!("{screen}: {other:?}"),
        }
    }

    // Its save screen saves, asks with its own question, and loads.
    let (dir, options) = saving("stock");
    let mut p = Playing::wait(Story::start(playing, &Trusted::assume("tests"), options));
    p.click("Save");
    p.slot(1);
    assert!(dir.join("1-1.rksave").is_file());
    p.click("Load");
    p.slot(1);
    assert!(p.screens().contains(&"confirm"));
    p.click("Yes");
    assert_eq!(p.loads, Some(dir.join("1-1.rksave")));
}

#[test]
fn a_gui_of_the_projects_own_has_none_of_our_styles() {
    // Ren'Py's stock files style `window`, not `say_window`, and count
    // on nothing else having styled it.
    let own = "\
init offset = -2
init python:
    gui.init(1280, 720)
screen say(who, what):
    style_prefix \"say\"
    window:
        id \"window\"
        text what id \"what\"
style window:
    ysize 185
label start:
    \"Hello.\"
";
    let playing = Playing::start(own);
    assert_eq!(playing.ui.size, [1280.0, 720.0]);
    let window = find(&playing.ui, &|n| n.kind == Kind::Window).unwrap();
    assert_eq!(
        window.style.margin.map(|m| m.map(|l| l.of(100.0))).unwrap_or_default(),
        [0.0; 4]
    );
    assert_eq!(window.style.rounded, None);
    assert_eq!(window.style.yoffset.unwrap_or_default(), 0.0);
}

#[test]
fn a_name_can_be_read_on_its_plate() {
    let look = |character: &str, theme: &str| {
        let source =
            format!("define gui.theme = \"{theme}\"\ndefine e = {character}\nlabel start:\n    e \"Hello.\"\n");
        let playing = Playing::start(&source);
        let name = |n: &Node| matches!(&n.kind, Kind::Text { .. }) && format!("{n:?}").contains("Eileen");
        let plate = find(&playing.ui, &|n| n.kind == Kind::Window && n.children.iter().any(name)).unwrap();
        let text = plate.children.iter().find(|n| name(n)).unwrap();
        (format!("{:?}", plate.style.background), text.style.color)
    };
    let round = "round dark";
    let (plain, white) = look("Character(\"Eileen\")", round);
    let (orange, on_orange) = look("Character(\"Eileen\", color=\"#f08d00\")", round);
    let (pale, on_pale) = look("Character(\"Eileen\", color=\"#c8ffc8\")", round);
    assert_eq!(on_orange, white);
    assert_ne!(on_pale, white);
    assert_ne!(pale, plain);
    assert_ne!(pale, orange);
    // A boxed look has no plate, so the name itself has the colour.
    let (none, own) = look("Character(\"Eileen\", color=\"#c8ffc8\")", "boxed dark");
    assert_eq!(none, "None");
    assert_eq!(format!("{own:?}"), "Some([200, 255, 200, 255])");
}

#[test]
fn what_is_added_takes_a_size() {
    let source = "\
screen square():
    add Solid(\"#fff\") size (40, 30)
label start:
    show screen square
    \"Hello.\"
";
    let playing = Playing::start(source);
    let square = find(&playing.ui, &|n| matches!(n.kind, Kind::Solid { .. })).unwrap();
    assert_eq!(square.style.xmaximum, Some(Length::Pixels(40)));
    assert_eq!(square.style.ymaximum, Some(Length::Pixels(30)));
}

/// Says ten lines, with a choice among them.
const LINES: &str = r##"
define e = Character("Eileen", color="#c8ffc8")
label start:
    e "One {b}bold{/b}."
    e "Two."
    menu:
        e "Which?"
        "Left":
            e "Went left."
        "Right":
            e "Went right."
    "The end."
"##;

impl Playing {
    fn line(&self) -> &str {
        match &self.interaction {
            Interaction::Say { what, .. } => what,
            other => panic!("{other:?}"),
        }
    }

    /// Clicks the quick menu's button with this symbol.
    fn quick(&mut self, icon: &str) {
        let action = self.icon(icon).unwrap_or_else(|| panic!("{icon} takes no clicks"));
        self.act(action, None);
    }

    fn icon(&self, icon: &str) -> Option<usize> {
        fn holds(n: &Node, icon: &str) -> bool {
            n.children
                .iter()
                .any(|c| matches!(&c.kind, Kind::Icon { name } if name == icon))
        }
        find(&self.ui, &|n| n.button.is_some() && holds(n, icon))?
            .button
            .as_ref()?
            .action
    }

    fn key(&mut self, key: &str) {
        let action = self.ui.keys.iter().find(|k| k.key == key);
        let action = action.unwrap_or_else(|| panic!("no {key}")).action;
        self.act(action, None);
    }
}

#[test]
fn the_quick_menu_goes_back_and_forward() {
    let mut p = Playing::start(LINES);
    assert_eq!(p.icon("arrow-counter-clockwise"), None);
    // A button that does nothing now is dim.
    let shades: Vec<u8> = ["arrow-counter-clockwise", "list"]
        .iter()
        .map(|name| {
            let icon = find(&p.ui, &|n| matches!(&n.kind, Kind::Icon { name: n } if n == name));
            icon.unwrap().style.color.unwrap()[3]
        })
        .collect();
    assert_eq!(shades, [102, 255]);
    p.reply(Reply::Continue);
    assert_eq!(p.line(), "Two.");
    p.quick("arrow-counter-clockwise");
    assert_eq!(p.line(), "One {b}bold{/b}.");
    p.key("rollforward");
    assert_eq!(p.line(), "Two.");
    p.reply(Reply::Continue);
    p.click("Right");
    p.key("rollback");
    assert!(matches!(p.interaction, Interaction::Menu { .. }));
    // Forward again with the choice made before.
    p.key("rollforward");
    assert_eq!(p.line(), "Went right.");
    assert!(!p.ui.keys.iter().any(|k| k.key == "rollforward"));
}

#[test]
fn the_history_holds_the_game() {
    let mut p = Playing::start(LINES);
    p.reply(Reply::Continue);
    p.quick("list");
    assert!(p.ui.menu && p.again);
    assert_eq!(p.screens(), ["history"]);
    let said = |p: &Playing| p.ui.texts().iter().filter(|t| t.ends_with('.')).count();
    assert_eq!(
        p.ui.texts(),
        [
            "Eileen",
            "One {b}bold{/b}.",
            "Eileen",
            "Two.",
            "History",
            "Save",
            "Load",
            "Settings",
            "Main menu"
        ]
    );
    // A click beside it does nothing to the game.
    p.reply(Reply::Continue);
    assert_eq!(p.screens(), ["history"]);
    p.quick("x");
    assert_eq!((p.ui.menu, p.line()), (false, "Two."));
    p.quick("list");
    p.key("game_menu");
    assert!(!p.ui.menu);
    // Going back takes the line out of it.
    p.key("rollback");
    p.quick("list");
    assert_eq!(said(&p), 1);
}

#[test]
fn the_game_goes_on_by_itself() {
    let mut p = Playing::start("label start:\n    \"A line.\"\n    \"Cut off.{nw}\"\n    pause\n    \"The end.\"\n");
    assert_eq!(p.advance, None);
    p.quick("play");
    // 25 and 7 letters at 15 seconds for 250.
    let seconds = p.advance.unwrap().seconds;
    assert!((seconds - 1.92).abs() < 1e-9, "{seconds}");
    p.reply(Reply::Advance);
    assert_eq!(p.advance.unwrap().seconds, 0.0);
    p.reply(Reply::Advance);
    assert!(p.advance.is_some());
    p.quick("play");
    assert_eq!(p.advance, None);
}

#[test]
fn only_lines_read_before_are_skipped() {
    let dir = std::env::temp_dir().join(format!("renkatsu-skip-{}", std::process::id()));
    let options = || StoryOptions {
        persistent: Some(dir.join("persistent")),
        ..StoryOptions::default()
    };
    let mut p = Playing::with(LINES, options());
    assert_eq!(p.icon("fast-forward"), None);
    p.reply(Reply::Continue);
    p.reply(Reply::Continue);
    p.click("Left");
    p.story.reply(Reply::Stop);
    while p.story.next_event().is_some() {}
    drop(p);

    // The next game knows them.
    let mut p = Playing::with(LINES, options());
    p.quick("fast-forward");
    assert!(p.advance.unwrap().skipping);
    // A click only stops it.
    p.reply(Reply::Continue);
    assert_eq!((p.line(), p.advance), ("One {b}bold{/b}.", None));
    p.key("skip");
    p.reply(Reply::Advance);
    assert!(p.advance.unwrap().skipping);
    p.reply(Reply::Advance);
    // Choices are the player's.
    assert!(matches!(p.interaction, Interaction::Menu { .. }));
    assert_eq!(p.advance, None);
    p.click("Right");
    assert_eq!(p.icon("fast-forward"), None);
    std::fs::remove_dir_all(&dir).unwrap();
}

#[test]
fn a_line_appears_at_the_speed_the_player_likes() {
    let slow = |p: &Playing, text: &str| match &p.text(text).kind {
        Kind::Text { slow, .. } => *slow,
        _ => None,
    };
    let options = StoryOptions {
        text_speed: 40,
        ..StoryOptions::default()
    };
    let p = Playing::with("label start:\n    \"A line.\"\n", options.clone());
    assert_eq!(slow(&p, "A line."), Some(40.0));
    let p = Playing::with(
        "default preferences.text_cps = 0\nlabel start:\n    \"A line.\"\n",
        options.clone(),
    );
    assert_eq!(slow(&p, "A line."), Some(0.0));
    let mut p = Playing::with(LINES, options);
    p.reply(Reply::Continue);
    p.reply(Reply::Continue);
    // A menu's caption is there at once.
    assert_eq!(slow(&p, "Which?"), None);
}

const SAVED: &str = "define e = Character(\"Eileen\")\ndefault met = 0\nlabel start:\n    e \"One.\"\n    \
    $ met += 1\n    e \"Two.\"\n    menu:\n        \"Left\":\n            $ met += 10\n        \
    \"Right\":\n            pass\n    $ save_name = \"Later\"\n    e \"Met [met].\"\n";

/// A new folder for a test's saves, and a story that keeps its there.
fn saving(name: &str) -> (PathBuf, StoryOptions) {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("rk-saves-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let options = StoryOptions {
        saves: Some(dir.clone()),
        persistent: Some(dir.join("persistent")),
        ..StoryOptions::default()
    };
    (dir, options)
}

impl Playing {
    fn load(source: &str, file: &Path, options: StoryOptions) -> Playing {
        let script = script(&[("Story/start.rks", source)]);
        let save = std::fs::read(file).unwrap();
        Playing::wait(Story::load(Arc::new(script), &save, &Trusted::assume("tests"), options).unwrap())
    }

    /// The actions of the slots, by their order on the page.
    fn slots(&self) -> Vec<Option<usize>> {
        let mut all = Vec::new();
        for node in self.ui.screens.iter().flat_map(|s| &s.children) {
            walk(node, &mut all);
        }
        let grid = all
            .iter()
            .find(|n| matches!(n.kind, Kind::Grid { .. }))
            .expect("no slots");
        let action = |n: &Node| n.button.as_ref().and_then(|b| b.action);
        grid.children.iter().map(action).collect()
    }

    fn slot(&mut self, number: usize) {
        let action = self.slots()[number - 1].unwrap_or_else(|| panic!("slot {number} takes no clicks"));
        self.act(action, None);
    }
}

#[test]
fn a_game_is_saved_and_loaded_in_its_menu() {
    let (dir, options) = saving("menu");
    let mut p = Playing::with(SAVED, options.clone());
    p.reply(Reply::Continue);
    p.quick("floppy-disk");
    assert!(p.ui.menu);
    assert_eq!((p.screens(), p.slots().len()), (vec!["save"], 6));
    p.slot(2);
    assert!(dir.join("1-2.rksave").is_file());
    assert_eq!(p.pictures, [dir.join("1-2.png")]);
    // Its slot shows the picture, and when it was made.
    let back = |n: &Node| n.style.background.as_ref().map(|b| b.kind.clone());
    let picture = find(&p.ui, &|n| matches!(back(n), Some(Kind::Image { .. })));
    let Some(Some(Kind::Image { file, made, .. })) = picture.map(back) else {
        panic!("no picture")
    };
    assert_eq!(Path::new(&file), dir.join("1-2.png"));
    assert!(made.is_some());
    assert!(p.ui.texts().iter().any(|t| t.contains(", ")), "{:?}", p.ui.texts());

    // Nothing but the saved slot loads, once the player agrees.
    p.click("Load");
    let there: Vec<bool> = p.slots().iter().map(Option::is_some).collect();
    assert_eq!(there, [false, true, false, false, false, false]);
    p.slot(2);
    assert_eq!(p.screens(), ["load", "confirm"]);
    p.click("No");
    assert_eq!((p.screens(), p.loads.is_none()), (vec!["load"], true));
    p.slot(2);
    p.click("Yes");
    let file = p.loads.take().expect("nothing loads");
    let q = Playing::load(SAVED, &file, options);
    assert_eq!(q.ui.texts()[..2], ["Eileen", "Two."]);
    assert!(!q.ui.menu);
}

#[test]
fn saving_over_a_save_and_deleting_it_ask_first() {
    let (dir, options) = saving("over");
    let mut p = Playing::with(SAVED, options);
    p.quick("floppy-disk");
    p.slot(1);
    let first = std::fs::read(dir.join("1-1.rksave")).unwrap();
    p.key("game_menu");
    p.reply(Reply::Continue);
    p.quick("floppy-disk");
    p.slot(1);
    assert_eq!(p.screens(), ["save", "confirm"]);
    assert_eq!(std::fs::read(dir.join("1-1.rksave")).unwrap(), first);
    p.click("Yes");
    assert_eq!(p.screens(), ["save"]);
    assert_ne!(std::fs::read(dir.join("1-1.rksave")).unwrap(), first);

    std::fs::write(dir.join("1-1.png"), "a picture").unwrap();
    p.quick("trash");
    assert!(p.ui.texts().contains(&"Are you sure you want to delete this save?"));
    p.click("Yes");
    assert!(!dir.join("1-1.rksave").exists() && !dir.join("1-1.png").exists());
    // Other pages have slots of their own, and the page stays.
    p.click("3");
    p.slot(6);
    assert!(dir.join("3-6.rksave").is_file());
    p.key("game_menu");
    p.quick("folder-open");
    assert_eq!(p.slots().iter().flatten().count(), 1);
}

#[test]
fn the_game_saves_itself_at_choices_and_by_a_key() {
    let (dir, options) = saving("auto");
    let mut p = Playing::with(SAVED, options.clone());
    p.key("K_F5");
    assert!(dir.join("quick-1.rksave").is_file());
    assert!(p.ui.texts().contains(&"Progress saved"));
    p.reply(Reply::Continue);
    p.key("K_F5");
    assert!(dir.join("quick-2.rksave").is_file());
    p.reply(Reply::Continue);
    assert!(matches!(p.interaction, Interaction::Menu { .. }));
    assert!(dir.join("auto-1.rksave").is_file());
    p.key("K_F9");
    // The game waits while it asks.
    assert!(p.ui.menu && p.screens().contains(&"confirm"));
    p.reply(Reply::Continue);
    p.click("Yes");
    assert_eq!(p.loads.take(), Some(dir.join("quick-1.rksave")));
    let q = Playing::load(SAVED, &dir.join("quick-1.rksave"), options.clone());
    assert_eq!(q.ui.texts()[1], "Two.");

    // The save of the choice waits in it again, and is not made anew.
    let auto = dir.join("auto-1.rksave");
    let mut q = Playing::load(SAVED, &auto, options);
    assert!(matches!(q.interaction, Interaction::Menu { .. }));
    assert!(!dir.join("auto-2.rksave").exists());
    q.click("Left");
    assert_eq!(q.ui.texts()[1], "Met 11.");
    // `save_name` names the slot.
    q.quick("floppy-disk");
    q.slot(4);
    assert!(q.ui.texts().contains(&"Later"), "{:?}", q.ui.texts());
}

#[test]
fn a_broken_save_is_an_empty_slot() {
    let (dir, options) = saving("broken");
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("1-1.rksave"), "not a save").unwrap();
    std::fs::write(dir.join("1-2.rksave"), b"RKSAVE1\n\xff\xff\xff\xff").unwrap();
    let mut p = Playing::with(SAVED, options);
    p.quick("folder-open");
    assert_eq!(p.slots(), [None; 6]);
}

#[test]
fn a_game_with_no_place_for_saves_makes_none() {
    let mut p = Playing::start(SAVED);
    p.quick("floppy-disk");
    assert_eq!(p.slots(), [None; 6]);
}

const MENU: &str = "define e = Character(\"Eileen\")\ndefault met = 1\nlabel start:\n    e \"One.\"\n    \
                    $ met = 2\n    e \"Two.\"\n    e \"Three.\"\n    return\n";

/// The player's game: with its main menu, and a name.
fn game(options: &StoryOptions) -> StoryOptions {
    StoryOptions {
        opening: Opening::Game,
        name: "Shrine Days".into(),
        ..options.clone()
    }
}

impl Playing {
    /// How the game ended.
    fn end(&mut self) -> Ending {
        loop {
            match self.story.next_event() {
                Some(Event::Ended { how, .. }) => return how,
                Some(Event::Picture { .. }) => {}
                other => panic!("{other:?}"),
            }
        }
    }
}

#[test]
fn a_game_begins_with_its_main_menu() {
    let (dir, options) = saving("main");
    let source = format!("{MENU}label splashscreen:\n    \"A splash.\"\n    return\n");
    let mut p = Playing::with(&source, game(&options));
    assert_eq!(p.ui.texts()[0], "A splash.");
    assert!(!p.ui.main_menu);
    p.reply(Reply::Continue);
    assert!(p.ui.main_menu && !p.ui.menu && p.ui.keys.is_empty());
    assert_eq!(p.screens(), ["main_menu"]);
    assert_eq!(p.ui.texts(), ["Shrine Days", "New game", "Load", "Settings", "Quit"]);
    // A click beside the buttons does nothing.
    p.reply(Reply::Continue);
    assert_eq!(p.screens(), ["main_menu"]);
    // The pages over it have no game to go back to.
    p.click("Load");
    assert!(p.ui.main_menu && p.ui.menu);
    assert!(!p.ui.texts().contains(&"History") && !p.ui.texts().contains(&"Main menu"));
    p.key("game_menu");
    assert_eq!(p.screens(), ["main_menu"]);

    p.click("New game");
    assert_eq!((p.ui.texts()[1], p.ui.main_menu), ("One.", false));
    // Nothing to go back to before the first line.
    p.reply(Reply::Rollback);
    assert_eq!(p.ui.texts()[1], "One.");
    p.reply(Reply::Continue);
    p.quick("floppy-disk");
    p.click("Main menu");
    assert!(p
        .ui
        .texts()
        .contains(&"Are you sure you want to return to the main menu?\nUnsaved progress will be lost."));
    p.click("No");
    assert_eq!(p.screens(), ["save"]);
    p.click("Main menu");
    let yes = p.button("Yes").unwrap();
    p.story.reply(Reply::Act {
        action: yes,
        value: None,
    });
    assert_eq!(p.end(), Ending::MainMenu);
    assert!(dir.join("auto-1.rksave").is_file());

    // Back there, without the splash screen: the game goes on from where
    // it was left.
    let mut p = Playing::with(
        &source,
        StoryOptions {
            opening: Opening::MainMenu,
            ..game(&options)
        },
    );
    assert_eq!(p.ui.texts()[..3], ["Shrine Days", "Continue", "New game"]);
    p.click("Continue");
    let file = p.loads.take().expect("nothing loads");
    let mut q = Playing::load(&source, &file, options);
    assert_eq!(q.ui.texts()[1], "Two.");
    q.reply(Reply::Continue);
    q.story.reply(Reply::Continue);
    assert_eq!(q.end(), Ending::Over);

    let quit = p.button("Quit").unwrap();
    p.story.reply(Reply::Act {
        action: quit,
        value: None,
    });
    assert_eq!(p.end(), Ending::Quit);
}

#[test]
fn a_script_has_its_own_way_in() {
    // What `before_main_menu` shows is not the story's.
    let before = format!("{MENU}label before_main_menu:\n    scene hall\n    return\n");
    let options = StoryOptions {
        scenes: ["hall".to_owned()].into(),
        ..game(&StoryOptions::default())
    };
    let mut p = Playing::with(&before, options.clone());
    assert_eq!((p.screens(), p.scene.as_deref()), (vec!["main_menu"], Some("hall")));
    p.click("New game");
    assert_eq!(p.scene, None);

    // One that returns goes right to the story, and one of its own starts
    // it.
    let none = format!("{MENU}label main_menu:\n    return\n");
    let mut p = Playing::with(&none, options.clone());
    assert_eq!((p.ui.texts()[1], p.ui.main_menu), ("One.", false));
    p.reply(Reply::Continue);
    p.reply(Reply::Continue);
    p.story.reply(Reply::Continue);
    assert_eq!(p.end(), Ending::Over);
    let own = format!(
        "{MENU}screen title():\n    textbutton \"Go\" action Start()\nlabel main_menu:\n    call screen title\n"
    );
    let mut p = Playing::with(&own, options.clone());
    assert!(p.ui.main_menu);
    p.click("Go");
    assert_eq!((p.ui.texts()[1], p.ui.main_menu), ("One.", false));
    p.reply(Reply::Continue);
    p.reply(Reply::Continue);
    p.story.reply(Reply::Continue);
    assert_eq!(p.end(), Ending::Over);

    let quits = "label start:\n    \"Hi.\"\n    $ renpy.quit()\n    \"Never.\"\n";
    let mut p = Playing::with(quits, StoryOptions::default());
    p.story.reply(Reply::Continue);
    assert_eq!(p.end(), Ending::Quit);
}

impl Playing {
    /// The bars on show: what each is at, and what changes it.
    fn bars(&self) -> Vec<(f64, usize)> {
        let mut nodes = Vec::new();
        for s in &self.ui.screens {
            s.children.iter().for_each(|n| walk(n, &mut nodes));
        }
        let bar = |n: &&Node| match n.kind {
            Kind::Bar { value, range, action } => Some((value / range, action?)),
            _ => None,
        };
        nodes.iter().filter_map(bar).collect()
    }
}

#[test]
fn the_players_settings_are_kept() {
    let (_, mut options) = saving("settings");
    options.persistent = Some(options.saves.as_ref().unwrap().join("persistent"));
    options.volumes = Some([80, 60, 100]);
    options.text_speed = 40;
    let mut p = Playing::with(MENU, options.clone());
    let v = &p.ui.volumes;
    assert_eq!((v.of("music"), v.of("sfx"), v.of("voice")), (0.8, 0.6, 1.0));
    p.quick("gear-six");
    assert_eq!((p.screens(), p.bars().len()), (vec!["preferences"], 5));
    // The round look's knobs are round.
    let round = |n: &Node| {
        n.style
            .thumb
            .as_ref()
            .is_some_and(|t| t.style.rounded == Some([15.0; 4]))
    };
    assert!(find(&p.ui, &round).is_some());
    let (music, action) = p.bars()[0];
    assert!((music - 0.8).abs() < 1e-6);
    p.act(action, Some("0.25"));
    assert_eq!(p.ui.volumes.of("music"), 0.25);
    let speed = p.bars()[3].1;
    p.act(speed, Some("200"));
    p.click("Skip unread text");
    p.key("game_menu");
    // At once, and whatever it shows next.
    let slow = |p: &Playing| {
        find(
            &p.ui,
            &|n| matches!(n.kind, Kind::Text { slow: Some(s), .. } if s > 0.0),
        )
        .is_some()
    };
    assert!(!slow(&p));
    p.reply(Reply::Continue);
    p.reply(Reply::Continue);
    p.story.reply(Reply::Continue);
    assert_eq!(p.end(), Ending::Over);

    // The next time, with other volumes to begin with: what the player
    // chose stays, and the rest follows the project.
    options.volumes = Some([50, 50, 50]);
    let p = Playing::with(MENU, options.clone());
    let v = &p.ui.volumes;
    assert_eq!((v.of("music"), v.of("sfx"), v.of("voice")), (0.25, 0.5, 0.5));
    assert!(!slow(&p));
    let muted = format!("{MENU}label splashscreen:\n    $ preferences.set_mute(\"voice\", True)\n    return\n");
    let p = Playing::with(&muted, options);
    assert_eq!((p.ui.volumes.of("voice"), p.ui.volumes.of("sfx")), (0.0, 0.5));
}

#[test]
fn a_game_in_its_own_window_fills_the_screen_and_asks_before_it_closes() {
    let (_, mut options) = saving("window");
    options.persistent = Some(options.saves.as_ref().unwrap().join("persistent"));
    // In the viewport the choice is there, and takes no clicks.
    let mut p = Playing::with(MENU, options.clone());
    assert_eq!(p.ui.fullscreen, None);
    assert!(!p.ui.keys.iter().any(|k| k.key == "quit"));
    p.quick("gear-six");
    assert!(p.ui.texts().contains(&"Full screen") && p.button("Full screen").is_none());

    options.window = true;
    options.fullscreen = true;
    let mut p = Playing::with(MENU, game(&options));
    assert_eq!(p.ui.fullscreen, Some(true));
    p.key("toggle_fullscreen");
    assert_eq!(p.ui.fullscreen, Some(false));
    p.click("New game");
    p.key("quit");
    assert!(p.screens().contains(&"confirm"));
    p.click("No");
    p.quick("gear-six");
    p.key("quit");
    let yes = p.button("Yes").unwrap();
    p.story.reply(Reply::Act {
        action: yes,
        value: None,
    });
    assert_eq!(p.end(), Ending::Quit);
    // The next time as the player left it, and nothing to lose yet.
    let mut p = Playing::with(MENU, game(&options));
    assert_eq!(p.ui.fullscreen, Some(false));
    let quit = p.ui.keys.iter().find(|k| k.key == "quit").unwrap().action;
    p.story.reply(Reply::Act {
        action: quit,
        value: None,
    });
    assert_eq!(p.end(), Ending::Quit);
}

#[test]
fn a_game_saves_on_its_first_line() {
    let (_, options) = saving("first-line");
    let mut p = Playing::with(MENU, game(&options));
    p.click("New game");
    let first = p.ui.texts().join("|");
    p.story.reply(Reply::Save);
    let Some(Event::Saved(Ok(save))) = p.story.next_event() else {
        panic!("no save")
    };
    let script = script(&[("Story/start.rks", MENU)]);
    let loaded = Story::load(Arc::new(script), &save, &Trusted::assume("tests"), options);
    assert_eq!(Playing::wait(loaded.unwrap()).ui.texts().join("|"), first);
}
