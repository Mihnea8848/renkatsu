// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The voices lines are said with.

mod common;

use common::{alone, options, trusted, Project};
use rk_script::runtime::Command;
use rk_script::sound::{Heard, SoundChange};
use rk_script::ui::{Kind, Node};
use rk_script::{Advance, Event, Interaction, Reply, Story, Ui};

const FILES: &[(&str, &str)] = &[
    ("Sounds/one.ogg", ""),
    ("Sounds/two.ogg", ""),
    ("Sounds/Voice/start_4e73b00f.ogg", ""),
    ("Sounds/Voice/my_line.ogg", ""),
];

const MARY: &str = "\
actor mary:
    card \"Mary.png\"
define e = Character(\"Mary\", image=\"mary\", voice_tag=\"mary\")
define n = Character(\"Nobody\")
";

/// What the voice channel does with a line, and whose mouth moves.
struct Line {
    voice: String,
    advance: Option<Advance>,
    ui: Box<Ui>,
}

struct Player {
    story: Story,
}

impl Player {
    fn new(project: &Project, story: &str) -> Player {
        let script = project.script(&format!("{MARY}{story}"));
        Player {
            story: Story::start(script, &trusted(), options(&project.0)),
        }
    }

    fn next(&self) -> Option<Line> {
        loop {
            match self.story.next_event()? {
                Event::Interact {
                    commands,
                    stage,
                    interaction,
                    advance,
                    ui,
                    ..
                } => {
                    let mut voice = match interaction {
                        Interaction::Say { what, .. } => what,
                        Interaction::Menu { .. } => "menu".into(),
                        Interaction::Pause { .. } => "pause".into(),
                        other => format!("{other:?}"),
                    };
                    for command in &commands {
                        let Command::Sound(c) = command else { continue };
                        let interface = c.channel.starts_with("audio");
                        assert!(interface || (c.channel.as_str(), c.mixer.as_str()) == ("voice", "voice"));
                        voice += &match &c.change {
                            SoundChange::Play { next, .. } => {
                                let track = &next.tracks[0];
                                assert!(next.again.is_empty() && !next.together);
                                let file = track.file.as_deref().unwrap().trim_start_matches("Sounds/");
                                match track.volume == 1.0 {
                                    true => format!(" +{file}"),
                                    false => format!(" +{file} at {}", track.volume),
                                }
                            }
                            SoundChange::Stop { .. } => " stop".into(),
                            other => format!(" {other:?}"),
                        };
                    }
                    if let Some(speaker) = &stage.sound.speaker {
                        voice += &format!(" ({speaker})");
                    }
                    return Some(Line {
                        voice,
                        advance: advance.map(|a| *a),
                        ui,
                    });
                }
                Event::Failed { error, .. } => panic!("{}:{}\n{}", error.file, error.line, error.traceback),
                Event::Ended { .. } => return None,
                _ => {}
            }
        }
    }

    fn after(&self, reply: Reply) -> String {
        self.story.reply(reply);
        self.next().map_or("the end".into(), |l| l.voice)
    }

    /// Every line to the end, or to the first menu.
    fn all(&self) -> Vec<String> {
        let mut lines = vec![self.next().unwrap().voice];
        while !lines.last().unwrap().starts_with("menu") {
            match self.after(Reply::Continue) {
                end if end == "the end" => break,
                line => lines.push(line),
            }
        }
        lines
    }
}

fn all(name: &str, story: &str) -> Vec<String> {
    let _alone = alone();
    let project = Project::new(name, FILES);
    Player::new(&project, story).all()
}

#[test]
fn a_voice_plays_with_its_line_and_ends_with_the_next() {
    let story = "\
label start:
    voice \"one.ogg\"
    e \"A.\"
    e \"B.\"
    e \"C.\"
    voice \"two.ogg\"
    e \"D.\"
    voice sustain
    e \"E.\"
    extend \" F.\"
    pause
    voice \"one.ogg\"
    \"G.\"
    voice audio.two
    $ e(\"H.\")
    $ voice(\"one.ogg\", tag=\"mary\")
    n \"I.\"
";
    assert_eq!(
        all("line", story),
        [
            "A. +one.ogg (mary)",
            "B. stop",
            "C.",
            "D. +two.ogg (mary)",
            "E. (mary)",
            "E.{fast} F. (mary)",
            "pause stop",
            "G. +one.ogg",
            "H. +two.ogg (mary)",
            "I. +one.ogg (mary)",
        ]
    );
}

#[test]
fn a_menus_caption_keeps_its_voice() {
    let story = "\
label start:
    voice \"one.ogg\"
    e \"A.\"
    voice \"two.ogg\"
    menu:
        e \"Well?\"
        \"Yes\":
            pass
";
    assert_eq!(all("menu", story), ["A. +one.ogg (mary)", "menu +two.ogg (mary)"]);
}

#[test]
fn a_line_finds_its_voice_by_its_name() {
    let story = "\
define config.auto_voice = \"voice/{id}.ogg\"
label start:
    e \"Hello.\"
    e \"Other.\"
    e \"Named.\" id my_line
    voice \"one.ogg\"
    e \"Hello.\"
";
    let names = [
        "Hello. +Voice/start_4e73b00f.ogg (mary)",
        "Other. stop",
        "Named. +Voice/my_line.ogg (mary)",
        "Hello. +one.ogg (mary)",
    ];
    assert_eq!(all("auto", story), names);
    let story = story.replace("\"voice/{id}.ogg\"", "lambda line: \"voice/%s.ogg\" % line");
    assert_eq!(all("auto-function", &story), names);
}

#[test]
fn each_voice_has_its_volume() {
    let story = "\
label start:
    $ SetCharacterVolume(\"mary\", 0.5)()
    voice \"one.ogg\"
    e \"A.\"
    voice \"one.ogg\"
    n \"B.\"
    $ SetVoiceMute(\"mary\", True)()
    voice \"two.ogg\"
    e \"C.\"
    $ voice_replay()
    $ ToggleVoiceMute(\"mary\")()
    voice \"two.ogg\"
    e \"D.\"
    $ assert GetCharacterVolume(\"mary\") == 0.5 and GetCharacterVolume(\"n\") == 1.0
    $ PlayCharacterVoice(\"mary\", \"one.ogg\")()
    $ voice_sustain()
    e \"E.\"
";
    assert_eq!(
        all("volume", story),
        [
            "A. +one.ogg at 0.5 (mary)",
            "B. +one.ogg",
            "C. stop",
            "D. +two.ogg +two.ogg at 0.5 (mary)",
            "E. +one.ogg at 0.5 (mary)",
        ]
    );
}

#[test]
fn going_back_says_the_line_again() {
    let _alone = alone();
    let project = Project::new("back", FILES);
    let player = Player::new(
        &project,
        "label start:\n    voice \"one.ogg\"\n    e \"A.\"\n    e \"B.\"\n    e \"C.\"\n",
    );
    player.next();
    assert_eq!(player.after(Reply::Continue), "B. stop");
    assert_eq!(player.after(Reply::Rollback), "A. +one.ogg (mary)");
    assert_eq!(player.after(Reply::Continue), "B. stop");
    assert_eq!(player.after(Reply::Continue), "C.");
}

#[test]
fn the_history_knows_the_voices() {
    let story = "\
define config.history_length = 10
label start:
    voice \"one.ogg\"
    e \"A.\"
    e \"B.\"
    $ said = [(h.voice.filename, h.voice.tag) for h in _history_list]
    \"[said]\"
";
    let lines = all("history", story);
    assert_eq!(lines[2], "[('one.ogg', 'mary'), (None, 'mary')]");
}

#[test]
fn going_on_by_itself_waits_for_the_voice() {
    let _alone = alone();
    let project = Project::new("wait", FILES);
    let story = "\
init python:
    def told(event, info, **kwargs):
        events.append((event, info.filename))
    config.voice_callbacks.append(told)
define events = []
default preferences.afm_enable = True
label start:
    voice \"one.ogg\"
    e \"A.\"
    $ said = str(events)
    \"[said]\"
    $ preferences.wait_voice = False
    e \"C.\"
    $ preferences.afm_enable = False
    voice \"two.ogg\"
    e \"D.{nw=2}\"
    $ preferences.wait_voice = True
    e \"E.{nw}\"
";
    let player = Player::new(&project, story);
    let waits = |line: Option<Line>| line.unwrap().advance.unwrap().voice;
    assert_eq!(waits(player.next()), Some(0.5));
    // The voice ends before the player goes on.
    player.story.reply(Reply::Heard(vec![Heard {
        channel: "voice".into(),
        ..Default::default()
    }]));
    player.story.reply(Reply::Heard(Vec::new()));
    let line = player.after(Reply::Advance);
    assert_eq!(line, "[('play', 'one.ogg'), ('stop', 'one.ogg')]");
    player.story.reply(Reply::Advance);
    assert_eq!(waits(player.next()), None);
    player.story.reply(Reply::Advance);
    assert_eq!(waits(player.next()), None);
    player.story.reply(Reply::Advance);
    assert_eq!(waits(player.next()), Some(0.5));
}

#[test]
fn the_game_menu_ends_the_voice() {
    let _alone = alone();
    let project = Project::new("menus", FILES);
    let story = "\
label start:
    voice \"one.ogg\"
    e \"A.\"
    $ preferences.voice_after_game_menu = True
    voice \"one.ogg\"
    e \"B.\"
    e \"C.\"
";
    let player = Player::new(&project, story);
    let menu = |ui: &Ui| ui.keys.iter().find(|k| k.key == "game_menu").unwrap().action;
    let act = |action| Reply::Act { action, value: None };
    let line = player.next().unwrap();
    player.story.reply(act(menu(&line.ui)));
    let line = player.next().unwrap();
    assert_eq!(line.voice, "A. stop");
    // What is played in the menu goes on, and so does the game after it.
    player.story.reply(act(menu(&line.ui)));
    assert_eq!(player.next().unwrap().voice, "A.");
    player.story.reply(Reply::Continue);
    let line = player.next().unwrap();
    player.story.reply(act(menu(&line.ui)));
    assert_eq!(player.next().unwrap().voice, "B. (mary)");
}

/// The first button in a tree.
fn button(node: &Node) -> Option<&rk_script::ui::Button> {
    node.button.as_ref().or_else(|| node.children.iter().find_map(button))
}

#[test]
fn buttons_have_sounds() {
    let _alone = alone();
    let project = Project::new("buttons", FILES);
    let story = "\
style button:
    hover_sound \"one.ogg\"
screen asks():
    textbutton \"Yes\" action Return(3) activate_sound \"two.ogg\"
label start:
    call screen asks
    e \"[_return]\"
";
    let player = Player::new(&project, story);
    let line = player.next().unwrap();
    let button = line
        .ui
        .screens
        .iter()
        .flat_map(|s| &s.children)
        .find_map(button)
        .unwrap()
        .clone();
    let act = |action: Option<usize>| Reply::Act {
        action: action.unwrap(),
        value: None,
    };
    let screen = "Screen { name: \"asks\" }";
    assert_eq!(player.after(act(button.hovered)), format!("{screen} +one.ogg"));
    assert_eq!(player.after(act(button.action)), "3 +two.ogg");
}

#[test]
fn a_save_keeps_the_voice_of_its_line() {
    let _alone = alone();
    let project = Project::new("save", FILES);
    let story = format!(
        "{MARY}\
define config.history_length = 10
default settings = [PlayCharacterVoice(\"mary\", \"one.ogg\"), VoiceReplay(), ToggleVoiceMute(\"mary\"),
    SetVoiceMute(\"mary\", True), SetCharacterVolume(\"mary\", 0.5), SetCharacterVolume(\"mary\")]
label start:
    $ settings.append(1)
    voice \"one.ogg\"
    e \"A.\"
    voice \"two.ogg\"
    e \"B.\"
    $ said = [h.voice.filename for h in _history_list]
    \"[said] [len(settings)]\"
"
    );
    let saved = project
        .play(&story, &[Reply::Continue, Reply::Save])
        .saves
        .remove(0)
        .unwrap();
    let loaded = Story::load(project.script(&story), &saved, &trusted(), options(&project.0)).unwrap();
    let player = Player { story: loaded };
    assert_eq!(player.next().unwrap().voice, "B. +two.ogg (mary)");
    assert_eq!(player.after(Reply::Continue), "['one.ogg', 'two.ogg'] 7 stop");
}

#[test]
fn the_history_screen_plays_a_voice_again() {
    let _alone = alone();
    let project = Project::new("again", FILES);
    let story = "\
define config.history_length = 10
label start:
    $ SetCharacterVolume(\"mary\", 0.5)()
    voice \"one.ogg\"
    e \"A.\"
    e \"B.\"
    voice \"two.ogg\"
    \"C.\"
    $ ShowMenu(\"history\")()
    \"D.\"
";
    let player = Player::new(&project, story);
    let mut line = player.next().unwrap();
    while !line.ui.menu {
        player.story.reply(Reply::Continue);
        line = player.next().unwrap();
    }
    fn voices(node: &Node, found: &mut Vec<usize>) {
        let speaks = |c: &Node| matches!(&c.kind, Kind::Icon { name } if name == "speaker-high");
        if node.children.iter().any(speaks) {
            found.extend(node.button.as_ref().and_then(|b| b.action));
        }
        node.children.iter().for_each(|c| voices(c, found));
    }
    let mut found = Vec::new();
    for node in line.ui.screens.iter().flat_map(|s| &s.children) {
        voices(node, &mut found);
    }
    // The line without a voice has no button, the one nobody says has one.
    assert_eq!(found.len(), 2);
    let act = |action| Reply::Act { action, value: None };
    let heard = player.after(act(found[0]));
    assert!(heard.contains("+one.ogg at 0.5"), "{heard}");
    let heard = player.after(act(found[1]));
    assert!(heard.contains("+two.ogg"), "{heard}");
}
