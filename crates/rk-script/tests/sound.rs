// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What a story lets hear.

mod common;

use common::{alone, options, trusted, Project};
use rk_script::runtime::Command;
use rk_script::sound::{Heard, Next, SoundChange, Track};
use rk_script::{Event, Interaction, Opening, Reply, Story};

const FILES: &[(&str, &str)] = &[
    ("Sounds/theme.ogg", ""),
    ("Sounds/rain.wav", ""),
    ("Sounds/Night/Owl.ogg", ""),
    ("Sounds/notes.txt", ""),
];

fn names(tracks: &[Track]) -> String {
    let one = |t: &Track| {
        let file = t.file.as_deref().map_or("silence", |f| f.trim_start_matches("Sounds/"));
        let mut words = file.to_owned();
        for (word, value) in [
            ("from", Some(t.from).filter(|f| *f != 0.0)),
            ("to", t.to),
            ("loop", t.again),
        ] {
            words += &value.map(|v| format!(" {word} {v}")).unwrap_or_default();
        }
        if t.volume != 1.0 {
            words += &format!(" at {}", t.volume);
        }
        words
    };
    tracks.iter().map(one).collect::<Vec<_>>().join(", ")
}

fn next(n: &Next) -> String {
    let mut out = format!("[{}]", names(&n.tracks));
    if !n.again.is_empty() {
        out += &format!(" then [{}]", names(&n.again));
    }
    if n.fade_in != 0.0 {
        out += &format!(" in {}", n.fade_in);
    }
    out
}

/// What each interaction has done, and what it leaves to loop.
struct Told {
    did: Vec<String>,
    loops: String,
    text: String,
}

struct Player {
    story: Story,
}

impl Player {
    fn new(project: &Project, text: &str) -> Player {
        let script = project.script(text);
        let story = Story::start(script, &trusted(), options(&project.0));
        Player { story }
    }

    fn next(&self) -> Option<Told> {
        loop {
            match self.story.next_event()? {
                Event::Interact {
                    commands,
                    stage,
                    interaction,
                    ..
                } => {
                    let did = commands.iter().filter_map(|c| {
                        let Command::Sound(c) = c else { return None };
                        let what = match &c.change {
                            SoundChange::Play { fade_out, next: n } if *fade_out == 0.016 => {
                                format!("play {}", next(n))
                            }
                            SoundChange::Play { fade_out, next: n } => format!("play {} out {fade_out}", next(n)),
                            SoundChange::Queue { clear, next: n } => {
                                format!("queue{} {}", if *clear { " only" } else { "" }, next(n))
                            }
                            SoundChange::Stop { fade_out } => format!("stop out {fade_out}"),
                            SoundChange::Volume { volume, over } => format!("volume {volume} over {over}"),
                            SoundChange::Pan { pan, over } => format!("pan {pan} over {over}"),
                        };
                        Some(format!("{}: {what}", c.channel))
                    });
                    let loops = stage.sound.channels.iter().map(|(name, c)| {
                        let paused = if c.paused { " paused" } else { "" };
                        format!("{name}: {} ({} {}){paused}", names(&c.looped), c.mixer, c.volume)
                    });
                    return Some(Told {
                        did: did.collect(),
                        loops: loops.collect::<Vec<_>>().join("; "),
                        text: match interaction {
                            Interaction::Say { what, .. } => what,
                            other => format!("{other:?}"),
                        },
                    });
                }
                Event::Failed { error, .. } => panic!("{}:{}\n{}", error.file, error.line, error.traceback),
                Event::Ended { .. } => return None,
                _ => {}
            }
        }
    }

    fn go_on(&self) -> Option<Told> {
        self.story.reply(Reply::Continue);
        self.next()
    }

    fn hears(&self, heard: &[(&str, &str, f64, f64)]) {
        let heard = heard.iter().map(|(channel, name, at, length)| Heard {
            channel: channel.to_string(),
            name: name.to_string(),
            at: *at,
            length: *length,
        });
        self.story.reply(Reply::Heard(heard.collect()));
    }
}

fn did(name: &str, story: &str) -> Vec<String> {
    let _alone = alone();
    let project = Project::new(name, FILES);
    let player = Player::new(&project, &format!("label start:{story}    \"End.\"\n"));
    player.next().unwrap().did
}

#[test]
fn every_clause_reaches_the_host() {
    let story = "
    play music \"theme.ogg\" fadein 1.5 fadeout 2
    play music \"Sounds/theme.ogg\" noloop volume 0.5
    queue music [\"night/owl.ogg\", \"theme.ogg\"]
    play sound \"rain.wav\"
    play sound \"rain.wav\" loop
    stop music fadeout 3.0
    play sound \"rain.wav\" channel \"music\"
    stop sound
";
    assert_eq!(
        did("clauses", story),
        [
            "music: play [theme.ogg] then [theme.ogg] in 1.5 out 2",
            "music: play [theme.ogg at 0.5]",
            "music: queue [Night/Owl.ogg, theme.ogg] then [Night/Owl.ogg, theme.ogg]",
            "sound: play [rain.wav]",
            "sound: play [rain.wav] then [rain.wav]",
            "music: stop out 3",
            "music: play [rain.wav] then [rain.wav]",
            "sound: stop out 0.016",
        ]
    );
}

#[test]
fn a_name_holds_the_part_to_play() {
    let story = "
    play music \"<from 2 to 8.5 loop 4>theme.ogg\"
    play music [\"<silence 1.5>\", \"<volume .5>theme.ogg\"]
    play sound \"nowhere.ogg\"
";
    assert_eq!(
        did("parts", story),
        [
            "music: play [theme.ogg from 2 to 8.5 loop 4] then [theme.ogg from 2 to 8.5 loop 4]",
            "music: play [silence to 1.5, theme.ogg at 0.5] then [silence to 1.5, theme.ogg at 0.5]",
            "sound: play [nowhere.ogg]",
        ]
    );
}

#[test]
fn sounds_have_names_and_stories_have_channels() {
    let _alone = alone();
    let project = Project::new("names", FILES);
    let story = "\
define audio.wind = \"rain.wav\"
define audio.rain = \"theme.ogg\"
init python:
    renpy.music.register_channel(\"ambience\", \"ambience\", loop=True, file_prefix=\"Night/\", file_suffix=\".ogg\")
    renpy.music.alias_channel(\"ambience\", \"far\")
label start:
    play ambience \"owl\"
    play music theme
    queue music [wind, rain]
    $ mixers = renpy.music.get_all_mixers()
    \"[mixers]\"
    play audio \"rain.wav\"
    play audio \"rain.wav\"
    $ renpy.play(\"theme.ogg\")
    stop far
    \"Two.\"
    stop audio
    \"Three.\"
";
    let player = Player::new(&project, story);
    let one = player.next().unwrap();
    assert_eq!(
        one.did,
        [
            "ambience: play [Night/Owl.ogg] then [Night/Owl.ogg]",
            "music: play [theme.ogg] then [theme.ogg]",
            "music: queue [rain.wav, theme.ogg] then [rain.wav, theme.ogg]",
        ]
    );
    assert_eq!(one.text, "['music', 'sfx', 'voice', 'ambience']");
    assert_eq!(
        one.loops,
        "ambience: Night/Owl.ogg (ambience 1); music: rain.wav, theme.ogg (music 1)"
    );
    let two = player.go_on().unwrap();
    assert_eq!(
        two.did,
        [
            "audio 0: play [rain.wav]",
            "audio 1: play [rain.wav]",
            "audio 2: play [theme.ogg]",
            "ambience: stop out 0.016"
        ]
    );
    // The first is over: only the others are there to stop.
    player.hears(&[("audio 1", "rain.wav", 0.5, 1.0), ("audio 2", "theme.ogg", 0.5, 9.0)]);
    let three = player.go_on().unwrap();
    assert_eq!(three.did, ["audio 1: stop out 0.016", "audio 2: stop out 0.016"]);
}

#[test]
fn the_story_knows_what_plays() {
    let _alone = alone();
    let project = Project::new("playing", FILES);
    let story = "\
label start:
    play music \"theme.ogg\"
    $ now = (renpy.music.get_playing(), renpy.music.is_playing(), renpy.sound.is_playing())
    \"[now]\"
    play music \"theme.ogg\" if_changed
    $ at = (renpy.music.get_pos() >= 12.5, renpy.music.get_duration(), renpy.sound.get_playing())
    \"[at]\"
    play music [\"theme.ogg\", \"rain.wav\"] if_changed fadein 2
    \"Longer.\"
    play music \"rain.wav\" if_changed
    $ known = (renpy.music.playable(\"RAIN.wav\"), renpy.music.playable(\"no.ogg\"), renpy.music.get_loop())
    \"[known]\"
";
    let player = Player::new(&project, story);
    assert_eq!(player.next().unwrap().text, "('theme.ogg', True, False)");
    player.hears(&[("music", "theme.ogg", 12.5, 60.0)]);
    let same = player.go_on().unwrap();
    assert_eq!(same.text, "(True, 60.0, None)");
    assert_eq!(same.did, ["music: queue only [] then [theme.ogg]"]);
    player.hears(&[("music", "theme.ogg", 14.0, 60.0)]);
    let longer = player.go_on().unwrap();
    assert_eq!(
        longer.did,
        ["music: queue only [theme.ogg, rain.wav] then [theme.ogg, rain.wav]"]
    );
    player.hears(&[("music", "theme.ogg", 15.0, 60.0)]);
    let other = player.go_on().unwrap();
    assert_eq!(other.did, ["music: play [rain.wav] then [rain.wav]"]);
    assert_eq!(other.text, "(True, False, ['rain.wav'])");
}

#[test]
fn what_loops_comes_back_and_what_does_not_stays_away() {
    let _alone = alone();
    let project = Project::new("back", FILES);
    let story = "\
label start:
    play music \"theme.ogg\" volume 0.5
    \"One.\"
    play sound \"rain.wav\"
    play music \"rain.wav\"
    $ renpy.music.set_volume(0.25, delay=2)
    $ renpy.music.set_pan(-1, 0, \"sound\")
    $ renpy.music.set_pause(True)
    \"Two.\"
    stop music
    \"Three.\"
";
    let player = Player::new(&project, story);
    let first = "music: theme.ogg at 0.5 (music 1)";
    assert_eq!(player.next().unwrap().loops, first);
    let two = player.go_on().unwrap();
    let second = "music: rain.wav (music 0.25) paused; sound:  (sfx 1)";
    assert_eq!(two.loops, second);
    assert_eq!(two.did[2..], ["music: volume 0.25 over 2", "sound: pan -1 over 0"]);
    player.story.reply(Reply::Save);
    let save = loop {
        if let Event::Saved(save) = player.story.next_event().unwrap() {
            break save.unwrap();
        }
    };
    player.story.reply(Reply::Rollback);
    let back = player.next().unwrap();
    assert_eq!(back.loops, first);
    assert_eq!(back.did, ["music: play [theme.ogg at 0.5] then [theme.ogg at 0.5]"]);
    // Only its own music goes on while the player goes back.
    player.hears(&[("music", "theme.ogg", 3.0, 60.0)]);
    let again = player.go_on().unwrap();
    assert_eq!(again.loops, second);
    // A save, loaded in a new story.
    let story = Story::load(project.script(story), &save, &trusted(), options(&project.0)).unwrap();
    let player = Player { story };
    let there = player.next().unwrap();
    assert_eq!(there.loops, second);
    let three = player.go_on().unwrap();
    assert_eq!(three.loops, "music:  (music 0.25); sound:  (sfx 1)");
}

#[test]
fn the_menus_have_music_of_their_own() {
    let _alone = alone();
    let project = Project::new("menus", FILES);
    let story = "\
define config.main_menu_music = \"theme.ogg\"
define config.game_menu_music = \"night/owl.ogg\"
screen main_menu():
    textbutton \"Start\" action Start()
screen save():
    textbutton \"Back\" action Return()
screen play_it():
    textbutton \"Play\" action Play(\"music\", \"rain.wav\")
label start:
    play music \"rain.wav\"
    \"One.\"
    call screen play_it
";
    let mut options = options(&project.0);
    options.opening = Opening::Game;
    let player = Player {
        story: Story::start(project.script(story), &trusted(), options),
    };
    assert_eq!(player.next().unwrap().loops, "music: theme.ogg (music 1)");
    let act = |action| {
        player.story.reply(Reply::Act { action, value: None });
        player.next().unwrap()
    };
    let one = act(0);
    assert_eq!(
        (one.text.as_str(), one.loops.as_str()),
        ("One.", "music: rain.wav (music 1)")
    );
}

#[test]
fn a_wrong_sound_is_explained() {
    let _alone = alone();
    let project = Project::new("wrong", FILES);
    let fails = |line: &str| -> String {
        let story = Story::start(
            project.script(&format!("label start:\n    {line}\n    \"End.\"\n")),
            &trusted(),
            options(&project.0),
        );
        while let Some(event) = story.next_event() {
            match event {
                Event::Failed { error, .. } => return error.traceback,
                Event::Interact { .. } => story.reply(Reply::Continue),
                _ => {}
            }
        }
        String::new()
    };
    assert!(
        fails("play musc \"theme.ogg\"").contains("There is no sound channel 'musc'. There are: sound, voice, music")
    );
    assert!(fails("play music 4").contains("A sound is given by its file name, not 4"));
    assert!(fails("play music \"<from x>theme.ogg\"").contains("has 'x' after 'from', which takes a number"));
}
