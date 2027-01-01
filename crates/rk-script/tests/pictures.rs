// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! 2D pictures in a story: which show, where, in which order, and how
//! they move.

mod common;

use common::{alone, options, trusted, Project};
use rk_script::pictures::{Look, Pictures, Placed};
use rk_script::{Event, Interaction, Reply, Story, StoryOptions};

const FILES: &[(&str, &str)] = &[
    ("Story/images/bg room.png", ""),
    ("Story/images/bg yard.png", ""),
    ("Story/images/eileen happy.png", ""),
    ("Story/images/eileen sad.png", ""),
    ("Story/images/eileen happy hat.png", ""),
    ("Story/images/lucy.png", ""),
    ("Story/images/sun.png", ""),
];

/// A number without what a float adds to it.
fn n(v: f32) -> String {
    let s = format!("{:.2}", v);
    let s = s.trim_end_matches('0').trim_end_matches('.');
    if s == "-0" { "0" } else { s }.to_owned()
}

fn list(v: &[f32]) -> String {
    v.iter().map(|v| n(*v)).collect::<Vec<_>>().join(",")
}

/// A place in pixels of a 1000 by 100 screen, and the anchor.
fn at(p: &[[f32; 2]; 4], offset: [f32; 2]) -> String {
    let x = p[0][0] + p[0][1] * 1000.0 + offset[0];
    let y = p[1][0] + p[1][1] * 100.0 + offset[1];
    let anchor = |a: [f32; 2]| if a[0] != 0.0 { format!("{}px", n(a[0])) } else { n(a[1]) };
    format!("{},{} {} {}", n(x), n(y), anchor(p[2]), anchor(p[3]))
}

fn placed(p: &Placed) -> String {
    let mut out = format!("{} @ {}", look(&p.of), at(&p.at, p.offset));
    if let Some(from) = &p.from {
        out += &format!(" <{} {}", n(p.part), at(&from.at, from.offset));
    }
    out
}

fn look(l: &Look) -> String {
    match l {
        Look::Nothing { .. } => "-".into(),
        Look::Scene => "3D".into(),
        Look::Image { file } => file.trim_start_matches("Story/images/").trim_end_matches(".png").into(),
        Look::Color { color } => format!("#{}", list(color)),
        Look::Screen { node } => format!("{:?}", node.kind),
        Look::Fixed { of, .. } => format!("[{}]", of.iter().map(placed).collect::<Vec<_>>().join("; ")),
        Look::Mix { old, new, part } => format!("({} to {} {})", look(old), look(new), n(*part)),
        Look::Transform(t) => {
            let mut out = look(&t.of);
            let mut add = |what: &str, v: String| out += &format!(" {what}={v}");
            if t.alpha != 1.0 {
                add("alpha", n(t.alpha));
            }
            if t.zoom != [1.0; 2] {
                add("zoom", list(&t.zoom));
            }
            if let Some(r) = t.rotate {
                add("rotate", n(r));
            }
            if t.blur != 0.0 {
                add("blur", n(t.blur));
            }
            if let Some(c) = &t.crop {
                add("crop", list(&c.concat()));
            }
            if let (Some(x), Some(y)) = (t.xsize, t.ysize) {
                add("size", list(&[x[0], x[1], y[0], y[1]]));
            }
            if let Some(m) = &t.color {
                add("color", list(m));
            }
            if let Some(m) = &t.matrix {
                add("matrix", list(m));
            }
            out
        }
    }
}

struct Player {
    story: Story,
    pictures: Option<Box<Pictures>>,
    failed: Option<String>,
}

impl Player {
    fn new(project: &Project, story: &str) -> Player {
        Player::of(Story::start(project.script(story), &trusted(), with_scenes(project)))
    }

    fn of(story: Story) -> Player {
        Player {
            story,
            pictures: None,
            failed: None,
        }
    }

    fn next(&mut self) -> String {
        loop {
            match self.story.next_event().unwrap() {
                Event::Interact { interaction, stage, .. } => {
                    self.pictures = stage.pictures;
                    return match interaction {
                        Interaction::Say { what, .. } => what,
                        Interaction::With { seconds } => format!("with {seconds}"),
                        other => format!("{other:?}"),
                    };
                }
                Event::Failed { error, .. } => {
                    self.failed = Some(error.message.clone());
                    return format!("failed: {}\n{}", error.message, error.traceback);
                }
                Event::Ended { .. } => return "ended".into(),
                _ => {}
            }
        }
    }

    fn after(&mut self, reply: Reply) -> String {
        self.story.reply(reply);
        self.next()
    }

    /// Goes on after the interaction showed for some seconds.
    fn later(&mut self, seconds: f64) -> String {
        self.story.reply(Reply::Time(seconds));
        self.after(Reply::Continue)
    }

    /// How the pictures look after some seconds, and when they change.
    fn frame(&mut self, seconds: f64) -> String {
        self.story.reply(Reply::Frame(seconds));
        loop {
            match self.story.next_event().unwrap() {
                Event::Frame(pictures) => {
                    self.pictures = pictures;
                    return self.seen();
                }
                Event::Failed { error, .. } => panic!("{}\n{}", error.message, error.traceback),
                _ => {}
            }
        }
    }

    fn save(&mut self) -> Vec<u8> {
        self.story.reply(Reply::Save);
        loop {
            if let Event::Saved(save) = self.story.next_event().unwrap() {
                return save.unwrap();
            }
        }
    }

    fn seen(&self) -> String {
        match self.pictures.as_ref().map(|p| &p.look) {
            None => "none".into(),
            Some(Look::Fixed { of, .. }) => of
                .iter()
                .map(placed)
                .collect::<Vec<_>>()
                .join("; ")
                .replace("3D @ 0,0 0 0", "3D"),
            Some(other) => panic!("{other:?}"),
        }
    }
}

fn with_scenes(project: &Project) -> StoryOptions {
    StoryOptions {
        scenes: ["Room"].map(String::from).into(),
        ..options(&project.0)
    }
}

/// Plays a story to its end; what shows at each line.
fn all(name: &str, story: &str) -> Vec<String> {
    let _alone = alone();
    let project = Project::new(name, FILES);
    let mut player = Player::new(&project, story);
    let mut out = Vec::new();
    let mut line = player.next();
    while line != "ended" {
        assert!(!line.starts_with("failed"), "{line}");
        out.push(player.seen());
        line = player.after(Reply::Continue);
    }
    out
}

#[test]
fn pictures_show_at_their_places_and_hide() {
    let seen = all(
        "pic-places",
        "label start:
    \"none\"
    scene bg room
    \"one\"
    show eileen happy at left
    show lucy at right
    \"three\"
    show eileen sad
    \"changed\"
    hide lucy
    \"gone\"
    scene
    \"empty\"
    scene Room
    \"room\"
",
    );
    assert_eq!(
        seen,
        [
            "none",
            "bg room @ 500,100 0.5 1; 3D",
            "bg room @ 500,100 0.5 1; 3D; eileen happy @ 0,100 0 1; lucy @ 1000,100 1 1",
            "bg room @ 500,100 0.5 1; 3D; eileen sad @ 0,100 0 1; lucy @ 1000,100 1 1",
            "bg room @ 500,100 0.5 1; 3D; eileen sad @ 0,100 0 1",
            "3D",
            "none",
        ]
    );
}

#[test]
fn the_order_follows_zorder_behind_and_the_3d_view() {
    let seen = all(
        "pic-order",
        "actor sumire:
    card \"Characters/s.rkcard\"
label start:
    show eileen happy at left
    show lucy at right behind eileen
    \"behind\"
    show sun at topleft zorder 5
    show bg room as other at topleft
    \"high\"
    show lucy zorder 9
    \"higher\"
    show bg yard as far at topleft behind sumire
    show bg yard as low at topleft zorder -1
    \"back\"
",
    );
    let l = "lucy @ 1000,100 1 1";
    let e = "eileen happy @ 0,100 0 1";
    let s = "sun @ 0,0 0 0";
    let r = "bg room @ 0,0 0 0";
    let y = "bg yard @ 0,0 0 0";
    assert_eq!(seen[0], format!("3D; {l}; {e}"));
    assert_eq!(seen[1], format!("3D; {l}; {e}; {r}; {s}"));
    assert_eq!(seen[2], format!("3D; {e}; {r}; {s}; {l}"));
    assert_eq!(seen[3], format!("{y}; {y}; 3D; {e}; {r}; {s}; {l}"));
}

#[test]
fn attributes_choose_the_image() {
    let _alone = alone();
    let project = Project::new("pic-attributes", FILES);
    let mut player = Player::new(
        &project,
        "define e = Character(\"Eileen\", image=\"eileen\")
label start:
    show eileen happy hat
    \"hat\"
    show eileen -hat
    \"no hat\"
    e sad \"sad\"
    e @ happy \"happy for now\"
    e \"sad again\"
    hide eileen
    e happy \"not there\"
    show eileen
    \"remembered\"
    $ told = (renpy.showing('eileen'), renpy.showing('eileen sad'), renpy.get_attributes('eileen'), renpy.has_image('eileen'), renpy.has_image('lucy', exact=True))
    \"[told]\"
    show eileen angry
    \"missing\"
",
    );
    let mut out = Vec::new();
    let mut line = player.next();
    while line != "ended" && !line.starts_with("failed") {
        out.push(
            format!("{line}: {}", player.seen())
                .replace(" @ 500,100 0.5 1", "")
                .replace("3D; ", ""),
        );
        line = player.after(Reply::Continue);
    }
    assert_eq!(line, "ended");
    assert_eq!(
        out[..8],
        [
            "hat: eileen happy hat",
            "no hat: eileen happy",
            "sad: eileen sad",
            "happy for now: eileen happy",
            "sad again: eileen sad",
            "not there: none",
            "remembered: eileen happy",
            "(True, False, (\\'happy\\',), True, True): eileen happy",
        ]
        .map(|s| s.replace("\\'", "'"))
    );
    assert!(out[8].contains("There is no image named eileen angry"), "{}", out[8]);
}

const MOVING: &str = "transform slide(t=2.0, far=100):
    xpos 0 ypos 0 xanchor 0 yanchor 0
    linear t xpos far

image blink:
    \"sun\"
    pause 1.0
    \"lucy\"
    pause 1.0
    repeat

transform out:
    on show:
        alpha 0.0
        linear 1.0 alpha 1.0
    on hide:
        linear 1.0 alpha 0.0

label start:
    show sun at slide
    \"slides\"
    show blink at topleft
    \"blinks\"
    hide sun
    hide blink
    show lucy at topleft, out
    \"comes\"
    hide lucy
    \"goes\"
    \"gone\"
    show eileen happy:
        xpos 0 ypos 0 xanchor 0 yanchor 0
        parallel:
            linear 1.0 xpos 100
        parallel:
            linear 1.0 zoom 2.0
    \"block\"
    show eileen sad
    \"goes on\"
    show eileen sad at slide(1.0, 200)
    \"from there\"
    show sun:
        xpos 0 ypos 0 xanchor 0 yanchor 0 rotate 0
        easein 1.0 rotate 90 alpha 0.5
        block:
            linear 1.0 xpos 10
            linear 1.0 xpos 0
            repeat 2
    \"repeats\"
";

#[test]
fn atl_moves_pictures_with_time() {
    let _alone = alone();
    let project = Project::new("pic-atl", FILES);
    let mut p = Player::new(&project, MOVING);
    let next = |p: &Player| p.pictures.as_ref().and_then(|p| p.next);

    assert_eq!(p.next(), "slides");
    assert_eq!(p.seen(), "3D; sun @ 0,0 0 0");
    assert_eq!(next(&p), Some(0.0));
    assert_eq!(p.frame(0.5), "3D; sun @ 25,0 0 0");
    assert_eq!(p.frame(1.0), "3D; sun @ 50,0 0 0");
    // Time goes on from line to line.
    assert_eq!(p.later(1.5), "blinks");
    assert_eq!(p.seen(), "3D; sun @ 75,0 0 0; sun @ 0,0 0 0");
    assert_eq!(p.frame(1.25), "3D; sun @ 100,0 0 0; lucy @ 0,0 0 0");
    let soon = next(&p).unwrap();
    assert!((soon - 0.75).abs() < 1e-3, "{soon}");
    assert_eq!(p.frame(2.5), "3D; sun @ 100,0 0 0; sun @ 0,0 0 0");

    assert_eq!(p.later(2.5), "comes");
    assert_eq!(p.seen(), "3D; lucy alpha=0 @ 0,0 0 0");
    assert_eq!(p.frame(0.25), "3D; lucy alpha=0.25 @ 0,0 0 0");
    assert_eq!(p.frame(1.0), "3D; lucy @ 0,0 0 0");
    assert_eq!(p.later(1.0), "goes");
    assert_eq!(p.seen(), "3D; lucy @ 0,0 0 0");
    assert_eq!(p.frame(0.5), "3D; lucy alpha=0.5 @ 0,0 0 0");
    assert_eq!(p.frame(1.5), "3D");
    assert_eq!(p.later(1.5), "gone");
    assert_eq!(p.seen(), "none");

    assert_eq!(p.later(0.0), "block");
    assert_eq!(p.frame(0.5), "3D; eileen happy zoom=1.5,1.5 @ 50,0 0 0");
    // Another image goes on in the same transform.
    assert_eq!(p.later(0.5), "goes on");
    assert_eq!(p.seen(), "3D; eileen sad zoom=1.5,1.5 @ 50,0 0 0");
    // A new transform starts from the old one's values.
    assert_eq!(p.later(0.25), "from there");
    assert_eq!(p.frame(1.0), "3D; eileen sad zoom=1.75,1.75 @ 200,0 0 0");

    assert_eq!(p.later(1.0), "repeats");
    let sun = |p: &mut Player, t: f64| p.frame(t).rsplit("; ").next().unwrap().to_owned();
    assert_eq!(sun(&mut p, 1.0), "sun alpha=0.5 rotate=90 @ 0,0 0 0");
    assert_eq!(sun(&mut p, 1.5), "sun alpha=0.5 rotate=90 @ 5,0 0 0");
    assert_eq!(sun(&mut p, 3.5), "sun alpha=0.5 rotate=90 @ 5,0 0 0");
    assert_eq!(sun(&mut p, 6.0), "sun alpha=0.5 rotate=90 @ 0,0 0 0");
    assert_eq!(next(&p), None);
}

#[test]
fn saves_and_rollback_bring_the_movement_back() {
    let _alone = alone();
    let project = Project::new("pic-saves", FILES);
    let mut p = Player::new(&project, MOVING);
    p.next();
    p.later(0.5);
    assert_eq!(p.frame(0.5), "3D; sun @ 50,0 0 0; sun @ 0,0 0 0");
    let save = p.save();
    assert_eq!(p.later(1.0), "comes");
    assert_eq!(p.after(Reply::Rollback), "blinks");
    assert_eq!(p.seen(), "3D; sun @ 25,0 0 0; sun @ 0,0 0 0");
    assert_eq!(p.frame(1.0), "3D; sun @ 75,0 0 0; lucy @ 0,0 0 0");
    assert_eq!(p.after(Reply::Rollback), "slides");
    assert_eq!(p.seen(), "3D; sun @ 0,0 0 0");
    drop(p);

    let story = Story::load(project.script(MOVING), &save, &trusted(), with_scenes(&project)).unwrap();
    let mut p = Player::of(story);
    assert_eq!(p.next(), "blinks");
    assert_eq!(p.seen(), "3D; sun @ 25,0 0 0; sun @ 0,0 0 0");
    assert_eq!(p.later(0.0), "comes");
    drop(p);

    // The script changed: what moved it is gone, and it still loads.
    let changed = MOVING
        .replace("transform slide(", "transform other(")
        .replace("at slide", "at other");
    let story = Story::load(project.script(&changed), &save, &trusted(), with_scenes(&project)).unwrap();
    let mut p = Player::of(story);
    let line = p.next();
    assert!(!line.starts_with("failed"), "{line}");
}

#[test]
fn layers_and_the_camera_move_all_under_them() {
    let _alone = alone();
    let project = Project::new("pic-layers", FILES);
    let mut p = Player::new(
        &project,
        "transform shake:
    xoffset 0
    linear 0.1 xoffset 10
    linear 0.1 xoffset 0
    repeat
label start:
    show lucy at topleft
    camera at shake
    \"shakes\"
    camera
    show layer master:
        blur 8
    \"soft\"
    show layer master
    scene onlayer overlay
    show sun onlayer overlay at topleft
    \"plain\"
",
    );
    assert_eq!(p.next(), "shakes");
    assert_eq!(p.frame(0.05), "[3D; lucy @ 0,0 0 0] @ 5,0 0 0");
    assert_eq!(p.later(0.05), "soft");
    assert_eq!(p.seen(), "[3D; lucy @ 0,0 0 0] blur=8 @ 0,0 0 0");
    assert_eq!(p.after(Reply::Continue), "plain");
    assert_eq!(p.seen(), "3D; lucy @ 0,0 0 0; sun @ 0,0 0 0");
}

#[test]
fn moving_transitions_bring_pictures_to_their_places() {
    let _alone = alone();
    let project = Project::new("pic-moves", FILES);
    let mut p = Player::new(
        &project,
        "label start:
    show lucy at topleft
    show sun at topleft
    \"before\"
    show lucy at topright
    with move
    \"after\"
    show eileen happy at topleft
    hide sun
    with MoveTransition(1.0, enter=offscreenleft, leave=offscreenright)
    \"swapped\"
    hide eileen
    with zoomout
    \"alone\"
",
    );
    assert_eq!(p.next(), "before");
    assert_eq!(p.after(Reply::Continue), "with 0.5");
    assert_eq!(p.frame(0.25), "3D; lucy @ 1000,0 1 0 <0.5 0,0 0 0; sun @ 0,0 0 0");
    assert_eq!(p.later(0.5), "after");
    assert_eq!(p.seen(), "3D; lucy @ 1000,0 1 0; sun @ 0,0 0 0");
    assert_eq!(p.after(Reply::Continue), "with 1");
    assert_eq!(
        p.frame(0.25),
        "3D; lucy @ 1000,0 1 0; sun @ 1000,100 0 1 <0.25 0,0 0 0; eileen happy @ 0,0 0 0 <0.25 0,100 1 1"
    );
    assert_eq!(p.later(1.0), "swapped");
    assert_eq!(p.after(Reply::Continue), "with 0.5");
    let seen = p.frame(0.25);
    assert!(seen.contains("eileen happy zoom=0.5"), "{seen}");
    assert_eq!(p.later(0.5), "alone");
    assert_eq!(p.seen(), "3D; lucy @ 1000,0 1 0");
}

#[test]
fn more_kinds_of_pictures() {
    let seen = all(
        "pic-kinds",
        "image both = Composite((300, 200), (10, 20), \"sun\", (30, 40), \"lucy\")
image night = Transform(\"bg room\", matrixcolor=TintMatrix(\"#0000ff\"))
image pick = ConditionSwitch(\"day\", \"sun\", \"True\", \"lucy\")
default day = True
define config.screen_width = 1000
define config.screen_height = 100
image words = ParameterizedText(xpos=5)
image snow = SnowBlossom(\"sun\", count=3, start=0)
label start:
    show both at topleft
    \"both\"
    scene night
    show pick at topleft
    \"night\"
    $ day = False
    \"picked\"
    scene black
    show expression \"#ff0000\" as red at topleft
    \"red\"
    scene
    show snow
    \"snow\"
    scene
    show text \"One, two\" at topleft
    show words \"Three\"
    \"text\"
    hide text
    \"hidden\"
",
    );
    assert_eq!(seen[0], "3D; [sun @ 10,20 0 0; lucy @ 30,40 0 0] @ 0,0 0 0");
    assert!(
        seen[1].starts_with("bg room color=0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,1 @ "),
        "{}",
        seen[1]
    );
    assert!(seen[1].ends_with("3D; sun @ 0,0 0 0"), "{}", seen[1]);
    assert!(seen[2].ends_with("3D; lucy @ 0,0 0 0"), "{}", seen[2]);
    assert_eq!(seen[3], "#0,0,0,1 @ 500,100 0.5 1; 3D; #1,0,0,1 @ 0,0 0 0");
    assert_eq!(seen[4].matches("sun @").count(), 3, "{}", seen[4]);
    assert!(seen[5].contains("One, two") && seen[5].contains("Three"), "{}", seen[5]);
    assert!(
        !seen[6].contains("One, two") && seen[6].contains("Three"),
        "{}",
        seen[6]
    );
}

#[test]
fn mistakes_are_told() {
    let _alone = alone();
    let project = Project::new("pic-mistakes", FILES);
    let fails = |story: &str| {
        let mut p = Player::new(&project, story);
        let line = p.next();
        p.failed.unwrap_or(line)
    };
    let said = fails("label start:\n    show lucy at 5\n    \"x\"\n");
    assert!(said.contains("shown at a transform, not 5"), "{said}");
    let said = fails("transform a(x):\n    xpos x\nlabel start:\n    show lucy at a\n    \"x\"\n");
    assert!(said.contains("needs a value for x"), "{said}");
    let said = fails("label start:\n    show lucy onlayer nowhere\n    \"x\"\n");
    assert!(said.contains("no layer named nowhere"), "{said}");
    let said = fails("actor s:\n    card \"a.rkcard\"\nlabel start:\n    show s:\n        xpos 5\n    \"x\"\n");
    assert!(said.contains("ATL moves pictures"), "{said}");
}
