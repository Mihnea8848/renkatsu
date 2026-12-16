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
        vec![(
            "game/a.rpy".into(),
            3,
            "The jump is to nonexistent label 'nowhere'.".into()
        )]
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
            "The label start is defined twice, at File \"game/a.rpy\", line 1 and File \"game/b.rpy\", line 1.",
            "The say id same is used twice, at File \"game/a.rpy\", line 2 and File \"game/b.rpy\", line 2.",
        ]
    );
}
