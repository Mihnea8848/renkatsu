// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The player program, run as the studio runs it.

use std::path::{Path, PathBuf};
use std::process::Command;

use rk_script::{Event, Interaction, Message, RemoteStory, Reply};

const PLAYER: &str = env!("CARGO_BIN_EXE_renkatsu-player");

/// A small project with a story and two scenes, one in a subfolder.
fn project(name: &str, story: &str) -> PathBuf {
    let root = std::env::temp_dir().join(format!("renkatsu-player-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&root);
    std::fs::create_dir_all(root.join("Story/chapter")).unwrap();
    std::fs::create_dir_all(root.join("Scenes/Town")).unwrap();
    std::fs::write(
        root.join("P.rkproj"),
        "format = 4\nname = \"P\"\nscene = \"Scenes/Classroom.rkscene\"\n",
    )
    .unwrap();
    std::fs::write(
        root.join("Scenes/Classroom.rkscene"),
        "format = 4\nname = \"Classroom\"\nnext_id = 1\n",
    )
    .unwrap();
    std::fs::write(
        root.join("Scenes/Town/Market.rkscene"),
        "format = 4\nname = \"Market\"\nnext_id = 1\n",
    )
    .unwrap();
    std::fs::write(root.join("Story/script.rks"), story).unwrap();
    std::fs::write(root.join("Story/box.rks"), "define config.window = \"hide\"\n").unwrap();
    std::fs::write(
        root.join("Story/chapter/two.rks"),
        "label two:\n    \"Chapter two.\"\n    return\n",
    )
    .unwrap();
    root
}

fn player(root: &Path, args: &[&str]) -> Command {
    let mut command = Command::new(PLAYER);
    command.arg("--project").arg(root).args(args);
    command
}

const STORY: &str = "\
label start:
    scene market
    \"In the market.\"
    menu:
        \"Go on\":
            call two
        \"Stay\":
            \"Stayed.\"
    \"The end.\"
";

#[test]
fn headless_tells_every_line_and_stops_at_a_label() {
    let root = project("headless", STORY);
    // The text box comes and goes by itself, which is not told.
    std::fs::remove_file(root.join("Story/box.rks")).unwrap();
    let run = player(&root, &["--headless", "--trust-once"]).output().unwrap();
    assert!(run.status.success(), "{}", String::from_utf8_lossy(&run.stderr));
    assert_eq!(
        String::from_utf8_lossy(&run.stdout),
        "-: In the market.\nmenu [\"Go on\", \"Stay\"] -> 0\n-: Chapter two.\n-: The end.\nended\n"
    );
    let run = player(&root, &["--headless", "--trust-once", "--until", "two"])
        .output()
        .unwrap();
    assert!(run.status.success());
    assert!(String::from_utf8_lossy(&run.stdout).ends_with("reached two\n"));
    // A label it never reaches is an error.
    let run = player(&root, &["--headless", "--trust-once", "--until", "three"])
        .output()
        .unwrap();
    assert!(!run.status.success());
}

#[test]
fn a_project_not_trusted_does_not_run() {
    let root = project("untrusted", STORY);
    let run = player(&root, &["--headless"])
        .env("XDG_CONFIG_HOME", root.join("config"))
        .env("APPDATA", root.join("config"))
        .output()
        .unwrap();
    assert!(!run.status.success());
    assert!(String::from_utf8_lossy(&run.stderr).contains("is not trusted"));
}

#[test]
fn the_studio_runs_a_story_in_the_player() {
    let root = project("host", STORY);
    let mut story = RemoteStory::start(player(&root, &["--host", "--trust-once"])).unwrap();
    let mut lines = Vec::new();
    while let Some(message) = story.next_message() {
        match message {
            Message::Event(Event::Interact { interaction, stage, .. }) => {
                // The scene in a subfolder is a scene, not a 2D image.
                assert_eq!(stage.scene.as_deref(), Some("market"));
                let reply = match &interaction {
                    Interaction::Menu { .. } => Reply::Choose(1),
                    _ => Reply::Continue,
                };
                lines.push(format!("{interaction:?}"));
                story.reply(&reply);
            }
            Message::Event(Event::Ended { .. }) => break,
            other => panic!("{other:?}"),
        }
    }
    assert_eq!(lines.len(), 4, "{lines:?}");
    assert!(lines[2].contains("Stayed."));
}

#[test]
fn a_story_with_errors_says_why_over_the_link() {
    let root = project("broken", "label start:\n    \"Unclosed\n");
    let story = RemoteStory::start(player(&root, &["--host", "--trust-once"])).unwrap();
    match story.next_message() {
        Some(Message::Error(why)) => assert!(why.contains("the story has errors"), "{why}"),
        other => panic!("{other:?}"),
    }
}

#[test]
fn a_story_starts_at_a_label_and_its_prints_come_beside_the_link() {
    let root = project(
        "from",
        "label splashscreen:\n    \"Splash.\"\nlabel start:\n    \"Start.\"\nlabel later:\n    $ print(\"hello from the script\")\n    \"Later.\"\n",
    );
    let mut story = RemoteStory::start(player(&root, &["--host", "--trust-once", "--from", "later"])).unwrap();
    let (mut said, mut printed) = (Vec::new(), Vec::new());
    // The prints come on a stream of their own, so in no set order.
    while let Some(message) = story.next_message() {
        match message {
            Message::Event(Event::Interact { interaction, .. }) => {
                if let Interaction::Say { what, .. } = interaction {
                    said.push(what);
                }
                story.reply(&Reply::Continue);
            }
            Message::Printed(line) => printed.push(line),
            Message::Event(Event::Ended { .. }) => {}
            other => panic!("{other:?}"),
        }
    }
    assert_eq!(said, ["Later."]);
    assert_eq!(printed, ["hello from the script"]);
}

/// What the story shows next, with its keys.
fn next(story: &RemoteStory) -> (Interaction, Vec<rk_script::ui::KeyAction>, Option<PathBuf>) {
    let mut loads = None;
    loop {
        match story.next_message() {
            Some(Message::Event(Event::Interact { interaction, ui, .. })) => return (interaction, ui.keys, loads),
            Some(Message::Event(Event::Load { file })) => loads = Some(file),
            Some(Message::Event(Event::Picture { .. } | Event::Loaded { .. })) => {}
            other => panic!("{other:?}"),
        }
    }
}

fn press(story: &mut RemoteStory, keys: &[rk_script::ui::KeyAction], name: &str) {
    let key = keys.iter().find(|k| k.key == name).expect("no such key");
    story.reply(&Reply::Act {
        action: key.action,
        value: None,
    });
}

#[test]
fn a_save_goes_on_in_a_player_of_its_own() {
    let root = project("load", STORY);
    let saves = root.join("saves");
    let saves = saves.to_str().unwrap();
    let mut story = RemoteStory::start(player(&root, &["--host", "--trust-once", "--saves", saves])).unwrap();
    next(&story);
    story.reply(&Reply::Continue);
    let (interaction, keys, _) = next(&story);
    assert!(matches!(interaction, Interaction::Menu { .. }));
    press(&mut story, &keys, "K_F5");
    next(&story);
    story.reply(&Reply::Choose(1));
    let (_, keys, _) = next(&story);
    press(&mut story, &keys, "K_F9");
    // It asks first; its Escape is the question's No, so the file is
    // loaded as the studio would.
    let (interaction, _, loads) = next(&story);
    assert!(format!("{interaction:?}").contains("Stayed.") && loads.is_none());

    let file = Path::new(saves).join("quick-1.rksave");
    let file = file.to_str().unwrap();
    let args = ["--host", "--trust-once", "--saves", saves, "--load", file];
    let loaded = RemoteStory::start(player(&root, &args)).unwrap();
    assert!(matches!(next(&loaded).0, Interaction::Menu { .. }));

    std::fs::write(file, "not a save").unwrap();
    let loaded = RemoteStory::start(player(&root, &args)).unwrap();
    match loaded.next_message() {
        Some(Message::Error(why)) => assert!(why.contains("could not be loaded"), "{why}"),
        other => panic!("{other:?}"),
    }
}

#[test]
fn a_game_opens_with_its_main_menu() {
    let root = project(
        "menu",
        &format!("label splashscreen:\n    \"Splash.\"\n    return\n{STORY}"),
    );
    let args = ["--host", "--trust-once", "--menu"];
    let opens = |args: &[&str]| {
        let story = RemoteStory::start(player(&root, args)).unwrap();
        match story.next_message() {
            Some(Message::Event(Event::Interact { interaction, ui, .. })) => {
                (matches!(interaction, Interaction::Screen { .. }), ui)
            }
            other => panic!("{other:?}"),
        }
    };
    assert!(!opens(&args).0);
    let (menu, ui) = opens(&[&args[..], &["--again"]].concat());
    assert!(menu && ui.main_menu);
    // The project's name and volumes.
    assert_eq!(ui.texts()[0], "P");
    assert_eq!((ui.volumes.of("music"), ui.volumes.of("voice")), (0.8, 1.0));
}

#[test]
fn a_project_with_a_statement_and_a_map_plays_to_its_end() {
    let story = r#"
map "street"
place "Shop" map "street" jump shop if not coins
place "Home" map "street" jump home
default coins = 0
label start:
    map open "street" noclose
label shop:
    earn 5
    jump start
label home:
    "Here are [coins] coins."
"#;
    let root = project("statement", story);
    std::fs::create_dir_all(root.join("Scripts")).unwrap();
    std::fs::write(
        root.join("Scripts/earn.py"),
        r#"
import renpy, store

def earn(n):
    store.coins += int(n)

renpy.register_statement("earn", parse=lambda l: l.require(l.integer), execute=earn)
"#,
    )
    .unwrap();
    let run = player(&root, &["--headless", "--trust-once"]).output().unwrap();
    assert!(run.status.success(), "{}", String::from_utf8_lossy(&run.stderr));
    let told = String::from_utf8_lossy(&run.stdout);
    assert!(told.ends_with("-: Here are 5 coins.\nended\n"), "{told}");
    std::fs::remove_dir_all(&root).unwrap();
}
