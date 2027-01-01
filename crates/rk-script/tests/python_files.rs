// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What an editor knows of a project's own Python files: their names
//! across all of the project, and what can be written in them.

use rk_script::{complete, highlight, index, signature, topic, About, Names, ProjectNames, Registry, World};

const STORY: &str = r##"default points = 0
default quest = None
init python:
    import quests
    from tools.dice import roll, SIDES as sides
    def begin():
        quest = quests.Quest("Find")
        return roll(sides)
label start:
    $ quests.begin("Find the cat", reward=5)
    $ quests.beginn("x")
    "You have [quests.total] quests."
    $ roll(6)
    return
"##;
const QUESTS: &str = r##"# Copyright (c) 2026 Someone
"""The quests of the game. Looks for quests in the list."""

import random
import renpy
import store
from . import tools
from tools.dice import roll as throw

# How many there are.
total: int = 0
names = [
    "a",
]


class Quest:
    """Something to do."""

    def __init__(self, title, reward=1):
        self.title = title


def begin(title, reward=1):
    """Starts a quest.

    Not twice."""
    global total
    total += 1
    points = "[points] {b}"
    store.points += throw(sides=2)
    renpy.notify(f"{title}")
    return Quest(title)


async def later():
    begin("Later")
"##;
const DICE: &str = "SIDES = 6\n\n\ndef roll(sides=SIDES):\n    return sides\n\n\ndef _own():\n    pass\n";
const FILES: [(&str, &str); 3] = [
    ("Scripts/quests.py", QUESTS),
    ("Scripts/tools/dice.py", DICE),
    ("Story/script.rks", STORY),
];

fn text(file: &str) -> &'static str {
    FILES.iter().find(|f| f.0 == file).unwrap().1
}

fn at(file: &str, before: &str, word: &str) -> usize {
    let text = text(file);
    let from = text.find(before).unwrap_or_else(|| panic!("no {before}"));
    from + text[from..].find(word).unwrap()
}

/// Where the name `word` after `before` is given, and how often it is used.
#[track_caller]
fn given(file: &str, before: &str, word: &str) -> String {
    let registry = Registry::renkatsu();
    let names = Names::read(FILES, &registry);
    let at = at(file, before, word);
    let name = names.in_file(file, at).expect("a name");
    assert_eq!(names.at(file, text(file), at, &registry).as_ref(), Some(name));
    let uses = names.uses(&name.key).count();
    match names.given(&name.key) {
        Some((file, span)) => {
            let line = text(file)[..span.start as usize].matches('\n').count() + 1;
            format!("{file}:{line} x{uses}")
        }
        None => format!("nowhere x{uses}"),
    }
}

#[test]
fn a_name_is_followed_from_a_story_to_the_python_file_and_back() {
    let story = "Story/script.rks";
    let quests = "Scripts/quests.py";
    let dice = "Scripts/tools/dice.py";
    // The definition, `quests.begin(` and `begin(` in the file itself.
    for (file, before) in [
        (story, "$ quests.begin("),
        (quests, "def begin"),
        (quests, "begin(\"Later"),
    ] {
        assert_eq!(given(file, before, "begin"), "Scripts/quests.py:24 x3", "{before}");
    }
    // A function of the story with the same name is another one.
    assert_eq!(given(story, "def begin", "begin"), "Story/script.rks:6 x1");
    assert_eq!(given(story, "import quests", "quests"), "Scripts/quests.py:1 x5");
    assert_eq!(given(story, "= quests.Quest", "Quest"), "Scripts/quests.py:17 x3");
    assert_eq!(given(story, "[quests.total]", "total"), "Scripts/quests.py:11 x4");
    // Imported by itself, also under another name.
    assert_eq!(given(story, "$ roll(6)", "roll"), "Scripts/tools/dice.py:4 x7");
    assert_eq!(given(quests, "+= throw", "throw"), "Scripts/tools/dice.py:4 x7");
    assert_eq!(given(story, "roll(sides)", "sides"), "Scripts/tools/dice.py:1 x5");
    // What it is given by its name.
    assert_eq!(given(story, "reward=5", "reward"), "Scripts/quests.py:24 x2");
    assert_eq!(given(quests, "throw(sides", "sides"), "Scripts/tools/dice.py:4 x3");
    // The story's names are in `store`, and nowhere else.
    assert_eq!(given(quests, "store.points", "points"), "Story/script.rks:1 x2");
    assert_eq!(given(quests, "points = \"", "points"), "Scripts/quests.py:30 x1");
    assert_eq!(given(dice, "=SIDES", "SIDES"), "Scripts/tools/dice.py:1 x5");
    // What a string or a comment says is no name.
    let names = Names::read(FILES, &Registry::renkatsu());
    for (before, word) in [("Looks for", "quests"), ("[points]", "points"), ("How many", "there")] {
        assert!(names.in_file(quests, at(quests, before, word)).is_none(), "{before}");
    }
}

#[test]
fn what_a_python_file_does_not_give_is_told() {
    let names = Names::read(FILES, &Registry::renkatsu());
    let told: Vec<String> = names
        .missing(FILES)
        .iter()
        .map(|d| {
            let fixes: Vec<&str> = d.fixes.iter().map(|f| f.label.as_str()).collect();
            format!("{}:{} {} {fixes:?}", d.file, d.line, d.message)
        })
        .collect();
    assert_eq!(
        told,
        ["Story/script.rks:11 'beginn' is not in Scripts/quests.py. Did you mean 'begin'? [\"Change to 'begin'\"]"]
    );

    // One that makes its names as it runs may have any.
    let open = format!("{QUESTS}def __getattr__(name):\n    return 1\n");
    let names = Names::read([FILES[1], FILES[2], (FILES[0].0, &open)], &Registry::renkatsu());
    assert!(names.missing(FILES).is_empty());
}

#[test]
fn new_names_have_to_fit_in_python_files_too() {
    let registry = Registry::renkatsu();
    let names = Names::read(FILES, &registry);
    let refuses = |file: &str, before: &str, word: &str, new: &str| {
        let key = &names.in_file(file, at(file, before, word)).unwrap().key;
        names.refuses(key, new, &registry)
    };
    let quests = "Scripts/quests.py";
    assert_eq!(refuses(quests, "def begin", "begin", "start_one"), None);
    assert!(refuses(quests, "def begin", "begin", "total").is_some());
    assert!(refuses(quests, "def begin", "begin", "class").is_some());
    // The story has a `quest`, but only knows this one as `quests.begin`.
    assert_eq!(refuses(quests, "def begin", "begin", "quest"), None);
    // The story uses it alone, and has a `points` already.
    assert!(refuses("Scripts/tools/dice.py", "def roll", "roll", "points").is_some());
    assert!(refuses("Story/script.rks", "import quests", "quests", "tasks").is_some());
}

#[test]
fn python_files_are_in_the_index_with_what_they_say_of_themselves() {
    let registry = Registry::renkatsu();
    let names = Names::read(FILES, &registry);
    let all = index(FILES, &names, &registry);
    let told: Vec<String> = all
        .iter()
        .filter(|g| g.file.ends_with(".py"))
        .map(|g| format!("{:?} {} {} {}", g.gives, g.name, g.line, g.about))
        .collect();
    assert_eq!(
        told,
        [
            "Module quests 1 The quests of the game. Looks for quests in the list.",
            "Class Quest 17 Something to do.",
            "Function begin 24 Starts a quest.",
            "Function later 36 ",
            "Variable total 11 How many there are.",
            "Variable names 12 ",
            "Module tools.dice 1 ",
            "Function roll 4 ",
            "Function _own 8 ",
            "Variable SIDES 1 ",
        ]
    );
    let names = all.iter().find(|g| g.name == "names").unwrap();
    assert_eq!(names.code, "names = [\n    \"a\",\n]");
}

/// What is offered at the end of `line`, put before `before` in a file.
fn offered(file: &str, before: &str, line: &str) -> Vec<String> {
    let registry = Registry::renkatsu();
    let names = Names::read(FILES, &registry);
    let given = index(FILES, &names, &registry);
    let world = World {
        given: &given,
        names: &names,
        project: &ProjectNames::default(),
        registry: registry.of(file),
        file,
    };
    let at = text(file).find(before).unwrap();
    let written = format!("{}{line}\n{}", &text(file)[..at], &text(file)[at..]);
    let found = complete(&written, at + line.len(), &world, false);
    let items = found.map(|o| o.items).unwrap_or_default();
    items.into_iter().map(|i| i.insert).collect()
}

#[test]
fn what_python_files_give_is_offered() {
    let story = "Story/script.rks";
    let quests = "Scripts/quests.py";
    let line = "    $ roll(6)";
    let call = |name: &str| format!("{name}()");
    assert_eq!(offered(story, line, "    $ quests.be"), [call("begin")]);
    let all = offered(story, line, "    $ quests.");
    for name in ["begin()", "Quest()", "total", "names", "later()"] {
        assert!(all.contains(&name.to_owned()), "{name} in {all:?}");
    }
    assert!(offered(story, line, "    $ rol").contains(&call("roll")));
    assert!(offered(story, line, "    $ que").contains(&"quests".to_owned()));
    assert_eq!(offered(story, line, "    $ from tools.dice import ro"), ["roll"]);
    assert_eq!(offered(story, line, "    $ from tools.dice im"), ["import "]);
    assert_eq!(offered(story, line, "    $ import too"), ["tools.dice"]);
    assert_eq!(
        offered(quests, "\n\nclass Quest", "from .tools.dice import SI"),
        ["SIDES"]
    );
    assert_eq!(offered(quests, "\n\nclass Quest", "from store import poi"), ["points"]);

    // The file's own names, but not the story's.
    let line = "    renpy.notify(f";
    assert!(offered(quests, line, "    tot").contains(&"total".to_owned()));
    assert!(offered(quests, line, "    thr").contains(&call("throw")));
    assert_eq!(offered(quests, line, "    store.poi"), ["points"]);
    assert!(!offered(quests, "    begin(\"Later", "    poi").contains(&"points".to_owned()));
    assert!(offered(quests, line, "    renpy.noti").contains(&call("notify")));
    // No statements of stories, and no text tags.
    assert!(!offered(quests, "\n\nclass Quest", "sce").contains(&"scene ".to_owned()));
    assert_eq!(offered(quests, line, "    a = \"{"), Vec::<String>::new());
}

#[test]
fn a_call_of_a_python_file_shows_what_it_takes() {
    let registry = Registry::renkatsu();
    let names = Names::read(FILES, &registry);
    let given = index(FILES, &names, &registry);
    let world = World {
        given: &given,
        names: &names,
        project: &ProjectNames::default(),
        registry: &registry,
        file: "Story/script.rks",
    };
    let at = at("Story/script.rks", "reward=5", "reward") + "reward=".len();
    let told = signature(STORY, at, &world).unwrap();
    assert_eq!(told.code, "begin(title, reward=1)");
    assert_eq!(&told.code[told.lit], "reward=1");
    assert_eq!(told.about, "Starts a quest.");
}

#[test]
fn a_python_file_is_coloured_as_python() {
    let registry = Registry::renkatsu();
    let of = |source: &str| {
        let spans = highlight(source, registry.of("a.py"));
        let told = spans
            .iter()
            .map(|(s, t)| format!("{t:?}:{}", &source[s.start as usize..s.end as usize]));
        told.collect::<Vec<_>>().join(" ")
    };
    assert_eq!(of("scene = 1"), "Number:1");
    assert_eq!(of("label start:\n"), "");
    assert_eq!(
        of("async def a():\n    return f\"{b}\" + \"{c} [d]\"\n"),
        "Keyword:async Keyword:def Function:a Control:return String:\" Tag:{b} String:\" String:\"{c} [d]\""
    );
    assert_eq!(of("a = 'b\nif c:\n"), "String:'b Control:if");

    let topic = topic(QUESTS, QUESTS.find("notify").unwrap(), registry.of("a.py")).unwrap();
    assert_eq!((topic.about, topic.name.as_str()), (About::Name, "renpy.notify"));
    assert!(topic.entry.is_some());
}
