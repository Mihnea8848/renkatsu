// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A project's own Python files, imported by its story.

mod common;

use common::{alone, options, trusted, Project};
use rk_script::{Event, Reply, Story};

const BAG: &str = "\
import store

class Bag:
    def __init__(self):
        self.items = []

    def add(self, item):
        self.items.append(item)
        store.added += 1
        return self

def empty():
    return {'bag': Bag(), 'seen': []}
";

const STORY: &str = "\
init python:
    import bag
    from shop.prices import price
    import old.stock
default added = 0
default mine = bag.empty()
label start:
    $ mine['bag'].add('rope')
    $ mine['seen'].append(1)
    \"[mine['bag'].items] [mine['seen']] [added]\"
    $ mine['bag'].add('lamp')
    $ mine['seen'].append(2)
    \"[mine['bag'].items] [mine['seen']] [added]\"
    \"[price] [old.stock.LEFT]\"
    return
";

fn bag(name: &str) -> Project {
    Project::new(
        name,
        &[
            ("Scripts/bag.py", BAG),
            ("Scripts/shop/__init__.py", "from .numbers import base\n"),
            ("Scripts/shop/numbers.py", "base = 3\n"),
            ("Scripts/shop/prices.py", "from . import base\nprice = base * 2\n"),
            // A folder of modules beside the story's files.
            ("Story/old/stock.py", "LEFT = 7\n"),
        ],
    )
}

#[test]
fn a_story_imports_the_projects_python_files() {
    let _alone = alone();
    let project = bag("import");
    let played = project.play(STORY, &[Reply::Continue, Reply::Rollback]);
    assert!(played.failure.is_none(), "{:?}", played.failure);
    // The second line goes back to the first, and what the module's own
    // class and list held goes back with it.
    let (one, two) = ("['rope'] [1] 1", "['rope', 'lamp'] [1, 2] 2");
    assert_eq!(played.lines, [one, two, one, two, "6 7"]);
    // Nothing is left in the project's folder.
    assert!(!project.0.join("Scripts/__pycache__").exists());
}

#[test]
fn a_save_holds_what_a_module_made() {
    let _alone = alone();
    let project = bag("save");
    let mut played = project.play(STORY, &[Reply::Continue, Reply::Save, Reply::Stop]);
    let save = played.saves.remove(0).unwrap();
    // The module changed meanwhile. As in Ren'Py, what ran since the last
    // line runs again after a load, now with the new code.
    project.write("Scripts/bag.py", &BAG.replace("added += 1", "added += 10"));
    let loaded = project.load(STORY, &save).unwrap();
    assert!(loaded.failure.is_none(), "{:?}", loaded.failure);
    assert_eq!(loaded.lines, ["['rope', 'lamp'] [1, 2] 11", "6 7"]);
    let again = project.play(STORY, &[]);
    assert_eq!(again.lines[1], "['rope', 'lamp'] [1, 2] 20");
}

#[test]
fn an_error_tells_the_line_in_the_file() {
    let _alone = alone();
    let project = Project::new("errors", &[("Scripts/sums.py", "def half(n):\n\n    return n / 0\n")]);
    let story = "label start:\n    python:\n        import sums\n        sums.half(4)\n    return\n";
    let error = project.play(story, &[]).failure.unwrap();
    assert_eq!((error.file.as_str(), error.line), ("Scripts/sums.py", 3));
    assert!(error.message.starts_with("ZeroDivisionError"), "{}", error.message);
    assert!(error.traceback.contains("return n / 0"), "{}", error.traceback);
    // One that can not be read tells its own line too.
    project.write("Scripts/sums.py", "def half(n):\n    return n /\n");
    let error = project.play(story, &[]).failure.unwrap();
    assert_eq!((error.file.as_str(), error.line), ("Scripts/sums.py", 2));
    // The name has to be written as the file is.
    let error = project.play(&story.replace("sums", "Sums"), &[]).failure.unwrap();
    assert_eq!((error.file.as_str(), error.line), ("Story/script.rks", 3));
    assert_eq!(error.message, "ModuleNotFoundError: No module named 'Sums'");
}

#[test]
fn packages_from_elsewhere_stay_as_they_are() {
    let _alone = alone();
    let project = Project::new(
        "packages",
        &[(
            "Scripts/python-packages/plainly/__init__.py",
            "from .inner import Thing\nplain = type([]) is list\n",
        )],
    );
    project.write("Scripts/python-packages/plainly/inner.py", "class Thing:\n    pass\n");
    let story = "\
init python:
    import plainly
default thing = None
label start:
    \"[plainly.plain]\"
    $ thing = plainly.Thing()
    \"Saved.\"
    return
";
    let mut played = project.play(story, &[Reply::Continue, Reply::Save, Reply::Stop]);
    assert_eq!(played.lines[0], "True");
    // A save takes classes only from the project's own code, and says so
    // before the player counts on it.
    let refused = played.saves.remove(0).unwrap_err();
    assert!(refused.contains("a save can not hold plainly.inner.Thing"), "{refused}");
}

#[test]
#[ignore = "a measurement"]
fn a_large_save_is_made_soon() {
    let _alone = alone();
    let project = Project::new(
        "large",
        &[(
            "Scripts/thing.py",
            "class Thing:\n    def __init__(self, n):\n        self.n = [n]\n",
        )],
    );
    let story = "init python:\n    import thing\ndefault all = []\nlabel start:\n    $ all = [thing.Thing(i) for i in range(20000)]\n    \"One.\"\n    return\n";
    let story = Story::start(project.script(story), &trusted(), options(&project.0));
    let mut asked = None;
    while let Some(event) = story.next_event() {
        match event {
            Event::Interact { .. } if asked.is_none() => {
                asked = Some(std::time::Instant::now());
                story.reply(Reply::Save);
            }
            Event::Saved(save) => {
                println!("{} KB in {:?}", save.unwrap().len() / 1024, asked.unwrap().elapsed());
                story.reply(Reply::Stop);
            }
            _ => {}
        }
    }
}
