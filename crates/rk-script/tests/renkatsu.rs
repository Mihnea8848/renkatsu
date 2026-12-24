// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The grammar and lint of Renkatsu's own statements.

use rk_script::ast::Value;
use rk_script::{parse_file, Ast, NodeKind, ParsedFile, ProjectNames, Registry, Script, ScriptFile};

fn parse(src: &str) -> (Ast, ParsedFile) {
    let file = ScriptFile::read("game/t.rks", src);
    let mut ast = Ast::default();
    let parsed = parse_file(&mut ast, &Registry::renkatsu(), &file);
    (ast, parsed)
}

/// The one statement `line` parses to, written short: each field as
/// `key=value`, expressions as their text.
fn parsed(line: &str) -> String {
    let (ast, p) = parse(line);
    assert!(p.diagnostics.is_empty(), "{line}: {:?}", p.diagnostics);
    let node = ast
        .nodes
        .iter()
        .find_map(|n| match &n.kind {
            NodeKind::User(u) => Some(u.parsed.clone()),
            _ => None,
        })
        .unwrap();
    short(&node)
}

fn short(v: &Value) -> String {
    match v {
        Value::None | Value::Own(_) => "None".into(),
        Value::Bool(b) => b.to_string(),
        Value::Text(t) => t.clone(),
        Value::Expr(e) => e.text.clone(),
        Value::Arguments(_) => "(...)".into(),
        Value::Dict(fields) => {
            let inner: Vec<String> = fields.iter().map(|(k, v)| format!("{k}={}", short(v))).collect();
            format!("{{{}}}", inner.join(" "))
        }
    }
}

fn error(line: &str) -> String {
    let (_, p) = parse(line);
    assert_eq!(p.diagnostics.len(), 1, "{line}");
    p.diagnostics[0].message.clone()
}

#[test]
fn each_statement_parses_its_arguments() {
    let cases = [
        ("clothes sumire top half", "{tag=sumire slot=top state=half}"),
        ("clothes sumire all on", "{tag=sumire slot=all state=on}"),
        ("pose sumire \"Sit\" blend 0.3", "{tag=sumire pose=\"Sit\" blend=0.3}"),
        (
            "animate sumire \"Wave\" loop speed 1.5",
            "{tag=sumire clip=\"Wave\" loop=true speed=1.5}",
        ),
        ("animate sumire stop", "{tag=sumire stop=true}"),
        ("face sumire eyes 3 blush 0.5", "{tag=sumire values={eyes=3 blush=0.5}}"),
        ("look sumire at camera", "{tag=sumire at=camera}"),
        ("look sumire at aoi neck", "{tag=sumire at={tag=aoi} neck=true}"),
        ("look sumire away", "{tag=sumire away=true}"),
        ("shot \"Cam B\" move 1.5 ease", "{camera=\"Cam B\" move=1.5 ease=true}"),
        ("shot free", "{free=true}"),
        (
            "light \"Key\" intensity 0.5 color \"#ffd\" over 1.0",
            "{light=\"Key\" group=false intensity=0.5 color=\"#ffd\" over=1.0}",
        ),
        ("light group \"Room\" off", "{light=\"Room\" group=true off=true}"),
        (
            "door \"Hall door\" close now",
            "{door=\"Hall door\" state=close now=true}",
        ),
        ("prop \"Chair\" hide", "{prop=\"Chair\" state=hide}"),
        (
            "prop \"Vase\" move spot(\"Table\") over 1.0",
            "{prop=\"Vase\" move=spot(\"Table\") over=1.0}",
        ),
        ("map time evening", "{time=evening}"),
        ("daytime \"Storm\" over 3.0", "{time=\"Storm\" over=3.0}"),
        ("daytime off over 1.0", "{off=true over=1.0}"),
        ("daytime weather[0]", "{time=weather[0]}"),
        (
            "timeline play \"enter\" to \"kiss\" wait",
            "{from=\"enter\" to=\"kiss\" wait=true}",
        ),
        ("timeline wait", "{until=None}"),
        ("timeline wait 2.0", "{until=2.0}"),
        ("timeline loop \"idle\"", "{from=\"idle\" loop=true}"),
        ("timeline stop rest", "{then=rest}"),
        ("timeline stop", "{then=hold}"),
        ("timeline seek \"after\"", "{marker=\"after\"}"),
        // Names may be computed.
        ("shot cameras[n]", "{camera=cameras[n]}"),
    ];
    for (line, want) in cases {
        assert_eq!(parsed(&format!("label a:\n    {line}\n")), want, "{line}");
    }
}

#[test]
fn actor_blocks_declare_attributes() {
    let src = "actor sumire:\n    card \"Characters/Sumire.png\"\n    expression happy = face(eyes=3, mouth=5)\n    outfit uniform = 0\n    pose sit = \"Sit\"\n";
    assert_eq!(
        parsed(src),
        "{tag=sumire card=\"Characters/Sumire.png\" attributes={happy={kind=expression value=face(eyes=3, mouth=5)} uniform={kind=outfit value=0} sit={kind=pose value=\"Sit\"}}}"
    );
    // A declaration, run at init time wherever it is written.
    let (ast, _) = parse(&format!("label a:\n    {}", src.replace('\n', "\n    ")));
    assert!(ast.nodes.iter().any(|n| matches!(&n.kind, NodeKind::Init { block, .. }
        if matches!(&ast.get(block[0]).kind, NodeKind::User(u) if u.name == ["actor"]))));
}

#[test]
fn mistakes_are_reported() {
    let cases = [
        ("clothes sumire hat off", "'hat' is not one of the choices here: all, top, bottom, bra, underwear, gloves, pantyhose, socks, shoes, outdoor_shoes."),
        ("clothes sumire top gone", "'gone' is not one of the choices here: on, half, off."),
        ("pose sumire \"Sit\" fast", "Only 'blend' may come here, not 'fast'."),
        ("pose sumire \"Sit\" blend 0.3 blend 0.4", "'blend' is given twice."),
        ("animate sumire \"Wave\" loop once", "An animation plays with 'loop' or 'once', not both."),
        ("face sumire", "One of these is missing here: eyebrows, eyes, mouth, open, mouth_open, blink, tears, blush, hide_highlight, eye_y, eye_small, shaking, tongue."),
        ("face sumire smile 1", "'smile' is not one of the choices here: eyebrows, eyes, mouth, open, mouth_open, blink, tears, blush, hide_highlight, eye_y, eye_small, shaking, tongue."),
        ("look sumire camera", "'at' is expected here, not 'camera'."),
        ("light \"Lamp\" on off", "A light is 'on' or 'off', not both."),
        ("light \"Lamp\" over 1.0", "One of these is missing here: on, off, intensity, color."),
        ("door \"Hall door\" ajar", "'ajar' is not one of the choices here: open, close."),
        ("timeline stop now", "'now' is not one of the choices here: hold, rest."),
        ("map time dawn", "'dawn' is not one of the choices here: day, evening, night."),
        ("daytime", "The time of day is missing here."),
        ("daytime \"Storm\" slowly", "Only 'over' may come here, not 'slowly'."),
        ("daytime = 2", "The time of day is expected here, not '='."),
        ("shot", "The camera is missing here."),
    ];
    for (line, want) in cases {
        assert_eq!(error(&format!("label a:\n    {line}\n")), want, "{line}");
    }
    assert_eq!(
        error("actor sumire:\n    hat red = 1\n"),
        "'hat' is not one of the choices here: expression, outfit, pose."
    );
    assert_eq!(
        error("actor sumire:\n    pose sit = 1\n    pose sit = 2\n"),
        "The attribute 'sit' is already declared above."
    );
}

fn lint(src: &str, names: Option<&ProjectNames>) -> Vec<String> {
    let script = Script::load([("game/script.rks", src)], &Registry::renkatsu());
    assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
    let found = match names {
        Some(names) => script.lint_project(names),
        None => script.lint(),
    };
    found.iter().map(|d| format!("{}: {}", d.line, d.message)).collect()
}

const STORY: &str = r#"actor sumire:
    pose sit = "Sit"
    pose lie = "Lie"
label start:
    pose sumire "Sit"
    clothes aoi top off
    look sumire at aoi
    shot "Cam A"
    shot "Cam Z"
    shot cameras[0]
    light "Lamp" off
    light group "Room" off
    door "Hall door" open
    prop "Vase" hide
    animate sumire "Dance"
    timeline play "enter" to "end"
    timeline seek "kiss"
"#;

#[test]
fn lint_finds_undeclared_characters() {
    assert_eq!(
        lint(STORY, None),
        [
            "6: 'aoi' is not declared with an actor statement.",
            "7: 'aoi' is not declared with an actor statement."
        ]
    );
}

#[test]
fn lint_finds_names_the_project_lacks() {
    let set = |names: &[&str]| names.iter().map(|n| n.to_string()).collect();
    let names = ProjectNames {
        cameras: set(&["Cam A"]),
        lights: set(&["Lamp"]),
        light_groups: set(&[]),
        doors: set(&["Hall door"]),
        props: set(&["Vase"]),
        markers: set(&["enter", "kiss"]),
        poses: set(&["Sit"]),
        animations: set(&["Wave"]),
        ..Default::default()
    };
    assert_eq!(
        lint(STORY, Some(&names)),
        [
            "3: The project has no pose named 'Lie'.",
            "6: 'aoi' is not declared with an actor statement.",
            "7: 'aoi' is not declared with an actor statement.",
            "9: The project has no camera named 'Cam Z'. Did you mean 'Cam A'?",
            "12: The project has no light group named 'Room'.",
            "15: The project has no animation named 'Dance'.",
            "16: The project has no Timeline marker named 'end'.",
        ]
    );
}

#[test]
fn lint_checks_scenes_and_show_attributes() {
    let src = "image cg one = \"cg1.png\"\nactor sumire:\n    pose sit = \"Sit\"\nlabel start:\n    scene great hall\n    scene black\n    scene cg one\n    scene bg two\n    scene roof\n    show sumire sit\n    show sumire -sit stand\n    show eileen happy\n";
    let names = ProjectNames {
        scenes: ["great hall".to_string()].into(),
        images: ["bg two".to_string()].into(),
        poses: ["Sit".to_string()].into(),
        ..Default::default()
    };
    assert_eq!(lint(src, None), ["11: The actor sumire has no attribute 'stand'."]);
    assert_eq!(
        lint(src, Some(&names)),
        [
            "9: The project has no scene or image named 'roof'.",
            "11: The actor sumire has no attribute 'stand'.",
            "12: The project has no character or picture named 'eileen'."
        ]
    );
}

#[test]
fn lint_checks_markers_waited_for() {
    let names = ProjectNames {
        markers: ["enter".to_string()].into(),
        ..Default::default()
    };
    let src = "label start:\n    timeline play \"enter\"\n    timeline wait \"enter\"\n    timeline wait \"blink\"\n    timeline wait 2\n";
    assert_eq!(
        lint(src, Some(&names)),
        ["4: The project has no Timeline marker named 'blink'."]
    );
}

#[test]
fn lint_checks_pictures_and_their_files() {
    let set = |names: &[&str]| names.iter().map(|n| n.to_string()).collect();
    let names = ProjectNames {
        images: set(&["rin smile", "rin angry", "bg street"]),
        pictures: Some(set(&["images/rin smile.png", "images/moon.png", "gui/logo.webp"])),
        ..Default::default()
    };
    let src = r##"image sun = "sun.png"
image moon = "moon.png"
image white = "#fff"
image logo:
    "gui/logo.webp"
    pause 1.0
    "gui/lago.webp"
transform t:
    xalign 0.5
label start:
    show rin smile at t
    show rin smil
    show rin -smile angry
    show ron
    show bg street:
        contains "Story/images/moon.png"
        contains "images/mon.png"
    show text "Hello"
    show expression "moon.png" as thing
    scene bg streat
    scene black
    hide rin
    hide thing
    hide rinn
"##;
    let found = [
        "1: The project has no picture file 'sun.png'.",
        "7: The project has no picture file 'gui/lago.webp'. Did you mean 'gui/logo.webp'?",
        "12: No picture of 'rin' is named 'smil'. Did you mean 'smile'?",
        "14: The project has no character or picture named 'ron'. Did you mean 'rin'?",
        "17: The project has no picture file 'images/mon.png'. Did you mean 'images/moon.png'?",
        "20: The project has no scene or image named 'bg streat'. Did you mean 'bg street'?",
        "24: Nothing in the story is shown as 'rinn'. Did you mean 'rin'?",
    ];
    assert_eq!(lint(src, Some(&names)), found);
    // Python that shows or names pictures may do so with any name.
    let python = ProjectNames {
        python: vec!["renpy.show(who)\nrenpy.image(name, file)\n".to_owned()],
        ..names.clone()
    };
    let files = [found[0], found[1], found[4]];
    let left: Vec<String> = lint(src, Some(&python));
    let left: Vec<&String> = left.iter().filter(|l| !l.starts_with("20:")).collect();
    assert_eq!(left, files);
    // Nothing is known of the project.
    assert_eq!(lint(src, None), [""; 0]);
}

#[test]
fn lint_checks_channels_names_and_lists_of_sounds() {
    let names = ProjectNames {
        sounds: Some(["Sounds/theme.ogg", "Sounds/bell.wav"].map(str::to_owned).into()),
        ..Default::default()
    };
    let src = r#"define audio.hall = "bell.wav"
default song = "theme.ogg"
init python:
    renpy.music.register_channel("rain", "sfx")
label start(tune=None):
    play music theme
    play music hall
    play music song
    play music tune
    play sound bel
    play music ["theme.ogg", "thema.ogg"]
    play music ["<loop 2>theme.ogg", "<silence .5>"]
    play music ["theme.ogg", names("a.ogg")]
    play rain "whatever.ogg"
    play musik theme
    stop muzic fadeout 1.0
    stop rain
"#;
    assert_eq!(
        lint(src, Some(&names)),
        [
            "10: The project has no sound named 'bel'. Did you mean 'bell'?",
            "11: The project has no sound file 'thema.ogg'. Did you mean 'Sounds/theme.ogg'?",
            "15: There is no sound channel named 'musik'. Did you mean 'music'?",
            "16: There is no sound channel named 'muzic'. Did you mean 'music'?",
        ]
    );
}

#[test]
fn lint_finds_sounds_as_the_game_does() {
    let src = "label start:\n    play music \"Theme.ogg\"\n    play sound \"sounds/bell.WAV\"\n    play audio [\"theme.ogg\"]\n    play music theme\n    play music \"<loop 2>theme.ogg\"\n    play ambience \"owl\"\n    play audio \"nothing.ogg\"\n    play music \"bel.wav\"\n    queue music \"theme.m4a\"\n    voice \"line.ogg\"\n";
    let names = ProjectNames {
        sounds: Some(["Sounds/theme.ogg", "Sounds/bell.wav"].map(str::to_owned).into()),
        ..Default::default()
    };
    assert_eq!(
        lint(src, Some(&names)),
        [
            "7: There is no sound channel named 'ambience'.",
            "8: The project has no sound file 'nothing.ogg'.",
            "9: The project has no sound file 'bel.wav'. Did you mean 'Sounds/bell.wav'?",
            "10: The game does not play .m4a files. Save it as Opus, Ogg Vorbis, MP3, FLAC or WAV.",
            "11: The project has no sound file 'line.ogg'.",
        ]
    );
}
