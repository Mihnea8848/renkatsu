// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Statements that a project adds with `renpy.register_statement`.

mod common;

use common::{alone, options, trusted, Played, Project};
use rk_script::{PyFailure, Reply, Story};

/// Plays a script with no other files.
fn play(name: &str, story: &str, replies: &[Reply]) -> Played {
    Project::new(name, &[]).play(story, replies)
}

fn lines(name: &str, story: &str) -> Vec<String> {
    let played = play(name, story, &[]);
    assert!(played.failure.is_none(), "{:?}", played.failure);
    played.lines
}

fn failure(name: &str, story: &str) -> PyFailure {
    play(name, story, &[]).failure.expect("the story did not fail")
}

/// The example of Ren'Py's documentation, `line`, in our words, and one
/// with a block of its own.
#[test]
fn a_statement_reads_its_line_and_its_block() {
    let _alone = alone();
    let story = r#"
python early:
    def read_line(l):
        who = l.simple_expression()
        what = l.rest()
        return (who, what)
    def say_line(o):
        who, what = o
        renpy.say(eval(who), eval(what))
    renpy.register_statement("line", parse=read_line, execute=say_line)

    def read_quest(l):
        name = l.require(l.name)
        reward = l.integer() if l.keyword("for") else "0"
        l.require(":")
        l.expect_eol()
        steps = []
        inside = l.subblock_lexer()
        while inside.advance():
            with inside.catch_error():
                if inside.keyword("step"):
                    steps.append(inside.require(inside.string))
                    inside.expect_eol()
                    inside.expect_noblock("step")
                else:
                    inside.error("A step is expected.")
        return dict(name=name, reward=int(reward), steps=steps)
    def run_quest(o):
        quests[o["name"]] = o["steps"]
        store.money += o["reward"]
    renkatsu.register_statement("add quest", block=True, parse=read_quest, execute=run_quest)

define e = Character("Eileen")
default quests = {}
default money = 1
label start:
    line e "Größe [money]" + "!"
    add quest rope for 20:
        step "Find a shop."
        step "Buy it."
    "[quests] [money]"
    return
"#;
    assert_eq!(
        lines("line", story),
        ["Größe 1!", "{'rope': ['Find a shop.', 'Buy it.']} 21"]
    );
}

#[test]
fn a_statement_may_hold_script() {
    let _alone = alone();
    let story = r#"
python early:
    def read_first(l):
        l.require(":")
        l.expect_eol()
        ways = []
        inside = l.subblock_lexer()
        while inside.advance():
            inside.require("when")
            condition = inside.require(inside.delimited_python, delim=":")
            inside.require(":")
            ways.append((condition, inside.subblock_lexer().renpy_block()))
        return ways
    def choose(ways):
        for condition, block in ways:
            if eval(condition):
                return block
    renpy.register_statement("first of", block=True, parse=read_first, next=choose)

    def read_times(l):
        times = l.require(l.simple_expression)
        l.require(":")
        return dict(times=times, left=None)
    def go_again(o, block):
        n = store.left.get(o["times"], eval(o["times"]))
        store.left[o["times"]] = n - 1
        return block if n > 0 else None
    renpy.register_statement("repeat", block="script", parse=read_times, next=go_again)

    def read_maybe(l):
        condition = l.require(l.simple_expression)
        return (condition, l.renpy_statement())
    renpy.register_statement("maybe", parse=read_maybe, next=lambda o: o[1] if eval(o[0]) else None)

default left = {}
default n = 2
label start:
    first of:
        when n == 1:
            "One."
        when n == 2:
            "Two."
            maybe n > 1 "More than one."
            maybe n > 2 "More than two."
            jump .inside
        when True:
            "Any."
            label .inside:
                "Inside."
    repeat 2:
        "Again."
    "Done."
    return
"#;
    // `repeat` goes on below after its block, as a `next` has it.
    assert_eq!(
        lines("script", story),
        ["Two.", "More than one.", "Inside.", "Again.", "Done."]
    );
}

#[test]
fn a_statement_has_its_label_and_its_return() {
    let _alone = alone();
    let story = r#"
python early:
    def read_scene(l):
        name = l.require(l.label_name)
        l.require(":")
        return name
    def after(name):
        store.done.append(name)
    renpy.register_statement("chapter", block="script", parse=read_scene, next=lambda name, block: block,
        label=lambda name: name, post_execute=after, post_label=lambda name: name + "_end")
default done = []
label start:
    jump second
    chapter first:
        "First."
    "[done]"
    return
    chapter second:
        "Second."
        jump first
"#;
    let played = play("label", story, &[Reply::Continue, Reply::Continue, Reply::Rollback]);
    assert_eq!(played.lines, ["Second.", "First.", "['first']", "First.", "['first']"]);
    // A label twice is told as for any other.
    let error = failure("twice", &story.replace("chapter second", "chapter first"));
    assert_eq!(error.line, 18);
    assert!(
        error.message.contains("The label 'first' is already on line 14"),
        "{}",
        error.message
    );
}

#[test]
fn a_statement_runs_at_the_start() {
    let _alone = alone();
    let story = r#"
python early:
    order = []
    def read(l):
        return l.require(l.name)
    renpy.register_statement("item", parse=read, init=True, init_priority=lambda o: {"b": 5}.get(o, 1),
        execute=lambda o: order.append("run " + o))
    renpy.register_statement("place", parse=read, execute=lambda o: order.append("run " + o),
        execute_init=lambda o: order.append("init " + o), execute_default=lambda o: order.append("default " + o))
init 3 python:
    order.append("init block")
item b
item a
init:
    item c
label start:
    place d
    "[order]"
    item a
    "The end."
    return
"#;
    assert_eq!(
        lines("init", story),
        [
            "['init d', 'run a', 'run a', 'init block', 'run b', 'default d', 'run d']".to_owned(),
            "The end.".to_owned(),
        ]
        .map(|l| l.replace("'init d', 'run a', 'run a'", "'run c', 'init d', 'run a', 'run a'"))
    );
}

#[test]
fn errors_tell_the_line_of_the_story() {
    let _alone = alone();
    let story = r#"
python early:
    def read(l):
        if l.keyword("strict"):
            return l.simple_expression(expr=True)
        rv = l.require(l.simple_expression)
        l.expect_eol()
        return rv
    renpy.register_statement("give", parse=read, execute=lambda o: eval(o))
label start:
    "Hello."
    give LINE
    return
"#;
    let at = |line: &str| {
        let error = failure("errors", &story.replace("LINE", line));
        assert_eq!((error.file.as_str(), error.line), ("Story/script.rks", 12), "{error:?}");
        error.message
    };
    assert_eq!(at(""), "'simple_expression' is expected here.");
    assert!(at("a b").contains('b'));
    assert_eq!(at("nothing"), "NameError: name 'nothing' is not defined");
    assert!(at("strict (1 +)").starts_with("Python can not read this"));
    // One in the project's own code is told there.
    let error = failure("own", &story.replace("rv = l.require", "rv = l.nothing"));
    assert_eq!(error.line, 6, "{error:?}");
    assert!(error.message.starts_with("AttributeError"), "{}", error.message);
}

#[test]
fn a_python_file_may_add_statements() {
    let _alone = alone();
    let shop = "\
import renpy
import store

def read(l):
    return l.require(l.string)

def buy(what):
    store.bag.append(what)

renpy.register_statement('buy', parse=read, execute=buy)
";
    let project = Project::new("files", &[("Scripts/shop/words.py", shop)]);
    let story = "default bag = []\nlabel start:\n    buy \"rope\"\n    \"[bag]\"\n    buy \"lamp\"\n    \"[bag]\"\n    return\n";
    let mut played = project.play(story, &[Reply::Save, Reply::Continue, Reply::Rollback]);
    assert!(played.failure.is_none(), "{:?}", played.failure);
    assert_eq!(
        played.lines,
        ["['rope']", "['rope', 'lamp']", "['rope']", "['rope', 'lamp']"]
    );
    let loaded = project.load(story, &played.saves.remove(0).unwrap()).unwrap();
    assert_eq!(loaded.lines, ["['rope']", "['rope', 'lamp']"]);
}

#[test]
fn a_statement_may_take_the_place_of_a_built_in_one() {
    let _alone = alone();
    let story = r#"
python early:
    def read(l):
        return l.simple_expression()
    def wait(o):
        # What was read may be kept, in saves too.
        store.kept = o
        renpy.say(None, "Waits " + (o or "for you"))
    renpy.register_statement("pause", parse=read, execute=wait)
default kept = None
label start:
    pause 2.5
    pause
    "[kept]"
    pause
    return
"#;
    let project = Project::new("pause", &[]);
    let mut played = project.play(story, &[Reply::Save]);
    assert_eq!(played.lines, ["Waits 2.5", "Waits for you", "None", "Waits for you"]);
    let loaded = project.load(story, &played.saves.remove(0).unwrap()).unwrap();
    assert_eq!(loaded.lines, played.lines);
}

/// A story that starts at a line runs the statements on the way, except
/// those whose `warp` says no.
#[test]
fn statements_run_on_the_way_to_a_line() {
    let _alone = alone();
    let story = r#"
python early:
    def read(l):
        return l.require(l.name)
    def give(o):
        bag.append(o)
        renpy.say(None, "You get a " + o)
    renpy.register_statement("give", parse=read, execute=give)
    renpy.register_statement("show off", parse=read, execute=give, warp=lambda o: False)
    renpy.register_statement("offer", parse=read, execute=give, warp=lambda o: True)
    renpy.register_statement("part", block="script", next=lambda o, block: block)
default bag = []
label start:
    give rope
    show off lamp
    part:
        offer coin
        "In the part."
        "[bag]"
    return
"#;
    let project = Project::new("way", &[]);
    let mut options = options(&project.0);
    options.from_line = Some(("Story/script.rks".into(), 19));
    let played = common::play(Story::start(project.script(story), &trusted(), options), &[]);
    assert!(played.failure.is_none(), "{:?}", played.failure);
    assert_eq!(played.lines, ["['rope', 'coin']"]);
}

#[test]
fn a_mistake_in_adding_a_statement_is_told() {
    let _alone = alone();
    let tell = |code: &str| {
        let story = format!("python early:\n    {code}\nlabel start:\n    quest\n    return\n");
        failure("adding", &story).message
    };
    assert!(tell("if False: renpy.register_statement('quest')").contains("did not run"));
    let indirect = "renpy.register_statement('quest'); getattr(renpy, 'register_' + 'statement')('other')";
    assert!(tell(indirect).contains("write its name in quotes"));
}
