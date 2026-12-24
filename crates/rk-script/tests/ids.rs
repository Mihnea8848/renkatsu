// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Statement ids, the label index and lint.

use rk_script::{Registry, Script, StmtId};

fn load(files: &[(&str, &str)]) -> Script {
    Script::load(files.iter().copied(), &Registry::renpy())
}

/// The ids of the statements whose line is `text`, in reading order.
fn ids_of(script: &Script, text: &str) -> Vec<StmtId> {
    script
        .ast
        .nodes
        .iter()
        .filter(|n| &*n.loc.text == text)
        .map(|n| n.id.clone())
        .collect()
}

fn one_id(script: &Script, text: &str) -> StmtId {
    let ids = ids_of(script, text);
    assert_eq!(ids.len(), 1, "{text}: {ids:?}");
    ids[0].clone()
}

const V1: &str = r#"define e = Character("Eileen")
label start:
    e "One."
    e "Two."
    menu:
        "A":
            "In A."
        "B":
            jump end
    $ points = 1
    jump end
label end:
    "The end."
    return
"#;

/// V1 with lines added, removed and changed around the ones kept.
const V2: &str = r#"define e = Character("Eileen")
define f = Character("Fred")
label start:
    f "New first line."
    e "One."
    e "Two, changed."
    $ added = True
    menu:
        "A":
            "In A."
        "B":
            jump end
    if True:
        $ points = 1
    jump end
label middle:
    "Added label."
label end:
    "The end."
    return
"#;

#[test]
fn ids_survive_edits_elsewhere() {
    let v1 = load(&[("game/script.rpy", V1)]);
    let v2 = load(&[("game/script.rpy", V2)]);
    assert!(v1.diagnostics.is_empty() && v2.diagnostics.is_empty());
    for kept in ["e \"One.\"", "\"In A.\"", "\"The end.\"", "menu:", "jump end", "return"] {
        assert_eq!(ids_of(&v1, kept), ids_of(&v2, kept), "{kept}");
    }
    // Moved into an if block, under the same label: the same id.
    assert_eq!(one_id(&v1, "$ points = 1"), one_id(&v2, "$ points = 1"));
    // An edited line gets a new id, and the old one is gone.
    let two = one_id(&v1, "e \"Two.\"");
    assert_ne!(two, one_id(&v2, "e \"Two, changed.\""));
    assert!(v2.node(&two).is_none());
    assert!(v1.node(&two).is_some());
}

#[test]
fn ids_name_their_label() {
    let s = load(&[("game/script.rpy", V1)]);
    assert_eq!(one_id(&s, "label start:").as_str(), "start");
    let one = one_id(&s, "e \"One.\"");
    assert_eq!(one.label(), Some("start"));
    assert!(one.as_str().ends_with(":0"));
    assert_eq!(one_id(&s, "\"The end.\"").label(), Some("end"));
    // Before the first label, the file names the statement. A define
    // outside init makes two nodes: the init block and the define.
    let define = ids_of(&s, "define e = Character(\"Eileen\")");
    assert_eq!(define.len(), 2);
    assert!(define.iter().all(|id| id.label() == Some("@game/script.rpy")));
    assert_ne!(define[0], define[1]);
    // Moving a line to another label gives it a new id.
    let moved = load(&[(
        "game/script.rpy",
        &V1.replace("    \"The end.\"\n", "")
            .replace("    e \"One.\"\n", "    e \"One.\"\n    \"The end.\"\n"),
    )]);
    assert_ne!(one_id(&moved, "\"The end.\""), one_id(&s, "\"The end.\""));
}

#[test]
fn identical_lines_are_counted() {
    let s = load(&[(
        "t.rpy",
        "label a:\n    \"...\"\n    e \"x\"\n    \"...\"\nlabel b:\n    \"...\"\n",
    )]);
    let ids = ids_of(&s, "\"...\"");
    assert_eq!(ids.len(), 3);
    assert_eq!(ids[0].label(), Some("a"));
    assert!(ids[0].as_str().ends_with(":0") && ids[1].as_str().ends_with(":1"));
    assert_eq!(
        &ids[0].as_str()[..ids[0].as_str().len() - 1],
        &ids[1].as_str()[..ids[1].as_str().len() - 1]
    );
    assert!(ids[2].as_str().starts_with("b:") && ids[2].as_str().ends_with(":0"));
}

#[test]
fn ids_pinned_by_hand_win() {
    let s = load(&[(
        "t.rpy",
        "label a:\n    e \"Hi.\" id a_hello\n    call b from _call_b_1\n    \"After.\"\nlabel b:\n    return\n",
    )]);
    assert!(s.diagnostics.is_empty(), "{:?}", s.diagnostics);
    assert_eq!(one_id(&s, "e \"Hi.\" id a_hello").as_str(), "id:a_hello");
    // The call makes a label for its return place; labels starting with
    // an underscore do not change the label of what follows.
    let call_ids = ids_of(&s, "call b from _call_b_1");
    assert_eq!(call_ids.len(), 3, "call, label, pass");
    assert_eq!(call_ids[1].as_str(), "_call_b_1");
    assert_eq!(s.label("_call_b_1"), s.node(&call_ids[1]));
    assert_eq!(one_id(&s, "\"After.\"").label(), Some("a"));
    // Every node has an id, and it finds the node.
    for (i, n) in s.ast.nodes.iter().enumerate() {
        assert!(!n.id.is_empty());
        assert_eq!(s.node(&n.id).map(|id| id.0 as usize), Some(i), "{}", n.id);
    }
}

#[test]
fn labels_are_shared_by_all_files() {
    let s = load(&[
        ("game/b.rpy", "label two:\n    jump one\n"),
        (
            "game/a.rpy",
            "label one:\n    call two\n    jump nowhere\n    jump expression \"x\"\n",
        ),
    ]);
    assert!(s.diagnostics.is_empty(), "{:?}", s.diagnostics);
    assert_eq!(&*s.files[0].name, "game/a.rpy", "files load in name order");
    assert!(s.has_label("one") && s.has_label("two"));
    let lint: Vec<_> = s
        .lint()
        .into_iter()
        .map(|d| (d.file.to_string(), d.line, d.message))
        .collect();
    assert_eq!(
        lint,
        vec![("game/a.rpy".into(), 3, "No label is named 'nowhere'.".into())]
    );
}

#[test]
fn labels_and_say_ids_may_not_repeat() {
    let s = load(&[
        ("game/a.rpy", "label start:\n    e \"x\" id same\n"),
        ("game/b.rpy", "label start:\n    e \"y\" id same\n"),
    ]);
    let m: Vec<_> = s.diagnostics.iter().map(|d| d.message.as_str()).collect();
    assert_eq!(
        m,
        vec![
            "The label 'start' is already in game/a.rpy, line 1.",
            "The id 'same' is already used in game/a.rpy, line 2.",
        ]
    );
}

/// The names Ren'Py gives the lines of `text`, with the other one after a
/// slash.
fn line_names(text: &str) -> Vec<String> {
    let script = load(&[("script.rks", text)]);
    let errors: Vec<String> = script.diagnostics.iter().map(|d| d.to_string()).collect();
    assert_eq!(errors, Vec::<String>::new());
    (0..script.ast.nodes.len())
        .filter_map(|n| script.line_id(rk_script::ast::NodeId(n as u32)))
        .map(|l| {
            let other = l.other.as_ref().map(|o| format!("/{o}")).unwrap_or_default();
            format!("{}{other}", l.name)
        })
        .collect()
}

#[test]
fn lines_have_the_names_ren_py_gives_them() {
    // md5 of each line as Ren'Py writes it, made with Python's hashlib.
    let story = "\
label start:
    e \"Hello.\"
    e   \"Hello.\"
    e happy @ blush \"A \\\"b\\\"\\ \\ \\ c\" nointeract (what_size=30, *a) with fade
label .part:
    if x:
        \"Hi.\"
label _other:
    e \"Hello.\"
label end:
    e \"Named.\" id my_line
";
    assert_eq!(
        line_names(story),
        [
            "start_4e73b00f",
            "start_4e73b00f_1",
            "start_db6d4a1b",
            "start_part_60dfd40c",
            "start_part_4e73b00f/_other_4e73b00f",
            "my_line/end_6128df1e",
        ]
    );
}

/// The lines a game of Ren'Py was translated from have their names here.
/// `RK_RENPY_GAME` names a game folder with a `tl` folder.
#[test]
fn the_lines_of_a_translated_game_have_their_names() {
    let Some(game) = std::env::var_os("RK_RENPY_GAME") else {
        eprintln!("RK_RENPY_GAME is not set, skipping");
        return;
    };
    let read = |dir: std::path::PathBuf| -> Vec<(String, String)> {
        let mut out = Vec::new();
        let mut dirs = vec![dir];
        while let Some(dir) = dirs.pop() {
            for path in std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()) {
                if path.is_dir() && !path.ends_with("tl") {
                    dirs.push(path);
                } else if path.extension().is_some_and(|e| e == "rpy") {
                    let text = std::fs::read_to_string(&path).unwrap();
                    out.push((path.to_string_lossy().into_owned(), text));
                }
            }
        }
        out
    };
    let game = std::path::PathBuf::from(game);
    let script = Script::load(read(game.clone()), &Registry::renpy());
    let ours: std::collections::HashSet<&str> = (0..script.ast.nodes.len())
        .filter_map(|n| script.line_id(rk_script::ast::NodeId(n as u32)))
        .map(|l| l.name.as_str())
        .collect();
    for language in std::fs::read_dir(game.join("tl")).unwrap() {
        let language = language.unwrap().path();
        let texts = read(language.clone());
        let names = texts.iter().flat_map(|(_, text)| text.lines()).filter_map(|line| {
            let words: Vec<&str> = line.split_whitespace().collect();
            let name = words.get(2)?.strip_suffix(':')?;
            (words[0] == "translate" && !["strings", "style", "python"].contains(&name)).then_some(name)
        });
        let names: Vec<&str> = names.collect();
        let missing: Vec<&&str> = names.iter().filter(|n| !ours.contains(**n)).collect();
        // A translation may be of an older script.
        assert!(
            missing.len() * 10 <= names.len(),
            "{}: {} of {} lines, such as {:?}",
            language.display(),
            missing.len(),
            names.len(),
            missing[0]
        );
    }
}
