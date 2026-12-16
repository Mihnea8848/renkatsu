// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The statement parser. `data/story.rpy` uses every day-one story
//! statement; Ren'Py 8.3.4's own parser gives the same 106 nodes for it
//! (compared once by hand with the dump_nodes example).

use rk_script::ast::{NodeKind, Rollback, Value};
use rk_script::statements::StatementDef;
use rk_script::{parse_file, Ast, NodeId, ParsedFile, Registry, ScriptFile};

fn parse(src: &str, registry: &Registry) -> (Ast, ParsedFile) {
    let file = ScriptFile::read("game/t.rpy", src);
    let mut ast = Ast::default();
    let parsed = parse_file(&mut ast, registry, &file);
    (ast, parsed)
}

fn messages(p: &ParsedFile) -> Vec<(u32, String)> {
    p.diagnostics.iter().map(|d| (d.line, d.message.clone())).collect()
}

/// The first node, in tree order, that `pick` accepts.
fn find(ast: &Ast, block: &[NodeId], pick: &dyn Fn(&NodeKind) -> bool) -> Option<NodeId> {
    for id in block {
        if pick(&ast.get(*id).kind) {
            return Some(*id);
        }
        for b in ast.child_blocks(*id) {
            if let Some(found) = find(ast, b, pick) {
                return Some(found);
            }
        }
    }
    None
}

fn label<'a>(ast: &'a Ast, top: &[NodeId], name: &str) -> (NodeId, &'a [NodeId]) {
    let id = find(ast, top, &|k| matches!(k, NodeKind::Label { name: n, .. } if n == name)).unwrap();
    match &ast.get(id).kind {
        NodeKind::Label { block, .. } => (id, block),
        _ => unreachable!(),
    }
}

#[test]
fn the_story_parses_without_errors() {
    let src = include_str!("data/story.rpy");
    for registry in [Registry::renpy(), Registry::renkatsu()] {
        let (ast, parsed) = parse(src, &registry);
        assert!(parsed.diagnostics.is_empty(), "{:?}", messages(&parsed));
        assert_eq!(ast.nodes.len(), 106, "as many as Ren'Py makes");
    }
}

#[test]
fn nodes_chain_as_in_ren_py() {
    let (ast, parsed) = parse(include_str!("data/story.rpy"), &Registry::renpy());
    let (start, block) = label(&ast, &parsed.top, "start");
    // A label runs its block, then what follows the label.
    assert_eq!(ast.get(start).next, Some(block[0]));
    let (local, _) = label(&ast, &parsed.top, "start.local");
    assert_eq!(ast.get(*block.last().unwrap()).next, None, "the block ends in return");

    // A while block loops back to the while.
    let w = find(&ast, block, &|k| matches!(k, NodeKind::While { .. })).unwrap();
    let NodeKind::While { block: body, .. } = &ast.get(w).kind else {
        unreachable!()
    };
    assert_eq!(ast.get(*body.last().unwrap()).next, Some(w));

    // A jump goes nowhere by chaining; the menu choice's block ends at
    // the statement after the menu.
    let menu = find(&ast, block, &|k| matches!(k, NodeKind::Menu { .. })).unwrap();
    let NodeKind::Menu { items, has_caption, .. } = &ast.get(menu).kind else {
        unreachable!()
    };
    assert!(has_caption);
    assert_eq!(items.len(), 4);
    let jump = items[1].block.as_ref().unwrap()[0];
    assert!(matches!(&ast.get(jump).kind, NodeKind::Jump { target, .. } if target == "start.local"));
    assert_eq!(ast.get(jump).next, None);
    let call_block = items[3].block.as_ref().unwrap();
    assert_eq!(call_block.len(), 3, "call, its from label, pass");
    assert_eq!(ast.get(*call_block.last().unwrap()).next, ast.get(menu).next);
    assert!(ast.get(local).next.is_some());
}

#[test]
fn with_clauses_and_menus_make_ren_py_s_nodes() {
    let (ast, parsed) = parse(
        "label a:\n    show x with dissolve\n    menu m:\n        e \"Pick.\"\n        \"Yes\":\n            pass\n",
        &Registry::renpy(),
    );
    assert!(parsed.diagnostics.is_empty(), "{:?}", messages(&parsed));
    let (_, block) = label(&ast, &parsed.top, "a");
    let kinds: Vec<_> = block.iter().map(|id| &ast.get(*id).kind).collect();
    assert!(matches!(kinds[0], NodeKind::With { expr: None, paired: Some(p) } if p.text == "dissolve"));
    assert!(matches!(kinds[1], NodeKind::Show { .. }));
    assert!(matches!(kinds[2], NodeKind::With { expr: Some(e), paired: None } if e.text == "dissolve"));
    // A named menu: its label, the say line, the menu. The say line is
    // where rollback stops.
    assert!(matches!(kinds[3], NodeKind::Label { name, .. } if name == "m"));
    assert!(matches!(kinds[4], NodeKind::Say { interact: false, .. }));
    assert!(matches!(kinds[5], NodeKind::Menu { .. }));
    assert_eq!(ast.get(block[3]).rollback, Rollback::Normal);
    assert_eq!(ast.get(block[4]).rollback, Rollback::Force);
    assert_eq!(ast.get(block[5]).statement_start, Some(block[3]));
}

#[test]
fn a_bad_line_is_reported_and_the_rest_still_parses() {
    let (ast, parsed) = parse(
        "label a:\n    jump\n    e \"Fine.\"\n    show\n    menu:\n        \"Caption\"\n    e \"Also fine.\"\n",
        &Registry::renpy(),
    );
    let m = messages(&parsed);
    assert_eq!(
        m,
        vec![
            (2, "expected 'label_name' not found.".into()),
            (4, "expected 'image_name_component' not found.".into()),
            (5, "Menu does not contain any choices.".into()),
        ]
    );
    let (_, block) = label(&ast, &parsed.top, "a");
    let says = block
        .iter()
        .filter(|id| matches!(ast.get(**id).kind, NodeKind::Say { .. }))
        .count();
    assert_eq!(says, 2);
    assert_eq!(parsed.diagnostics[0].span.start as usize, "label a:\n    jump".len());
}

#[test]
fn renkatsu_statements_are_creator_defined() {
    let src = "label a:\n    pose sumire \"Sit\" blend 0.3\n    timeline play \"enter\" wait\n    actor sumire:\n        card \"sumire.png\"\n    map time night\n";
    let (ast, parsed) = parse(src, &Registry::renkatsu());
    assert!(parsed.diagnostics.is_empty(), "{:?}", messages(&parsed));
    let (_, block) = label(&ast, &parsed.top, "a");
    let users: Vec<_> = block
        .iter()
        .map(|id| match &ast.get(*id).kind {
            NodeKind::User(u) => (u.name.join(" "), u.parsed.clone(), u.block.lines.len()),
            k => panic!("{k:?}"),
        })
        .collect();
    assert_eq!(
        users,
        vec![
            ("pose".into(), Value::Text("sumire \"Sit\" blend 0.3".into()), 0),
            ("timeline play".into(), Value::Text("\"enter\" wait".into()), 0),
            ("actor".into(), Value::Text("sumire:".into()), 1),
            ("map time".into(), Value::Text("night".into()), 0),
        ]
    );
    // In plain Ren'Py, `pose` would be a speaker's name.
    let (_, parsed) = parse("label a:\n    pose \"Hi.\"\n", &Registry::renpy());
    assert!(parsed.diagnostics.is_empty());
}

#[test]
fn ren_py_audio_and_screen_statements_parse_their_clauses() {
    let (ast, parsed) = parse(
        "label a:\n    play voice2 \"x.ogg\" fadein 1.0 loop\n    call screen pick(1) nopredict\n    window auto hide\n",
        &Registry::renpy(),
    );
    assert!(parsed.diagnostics.is_empty(), "{:?}", messages(&parsed));
    let (_, block) = label(&ast, &parsed.top, "a");
    let NodeKind::User(play) = &ast.get(block[0]).kind else {
        panic!()
    };
    assert_eq!(play.parsed.get("channel"), Some(&Value::Text("'voice2'".into())));
    assert_eq!(play.parsed.get("loop"), Some(&Value::Bool(true)));
    let NodeKind::User(screen) = &ast.get(block[1]).kind else {
        panic!()
    };
    assert_eq!(screen.parsed.get("predict"), Some(&Value::Bool(false)));
    assert!(matches!(screen.parsed.get("arguments"), Some(Value::Arguments(a)) if a.arguments.len() == 1));
    let NodeKind::User(window) = &ast.get(block[2]).kind else {
        panic!()
    };
    assert_eq!(window.parsed.get("hide"), Some(&Value::Text("False".into())));

    let (_, parsed) = parse("label a:\n    play music \"x.ogg\" fadein\n", &Registry::renpy());
    assert_eq!(messages(&parsed), vec![(2, "expected simple expression".into())]);
}

#[test]
fn labels_with_a_dot_may_be_declared_anywhere() {
    let (ast, parsed) = parse(
        "label a:\n    pass\nlabel b:\n    pass\nlabel a.x:\n    pass\n",
        &Registry::renpy(),
    );
    assert!(parsed.diagnostics.is_empty(), "{:?}", messages(&parsed));
    assert!(find(
        &ast,
        &parsed.top,
        &|k| matches!(k, NodeKind::Label { name, .. } if name == "a.x")
    )
    .is_some());
}

#[test]
fn init_and_define_priorities() {
    let (ast, parsed) = parse(
        "init offset = 5\ndefine 2 a = 1\ninit -1:\n    define b = 2\ninit call x\nIF True:\n    pass\n",
        &Registry::renpy(),
    );
    let inits: Vec<i32> = parsed
        .top
        .iter()
        .filter_map(|id| match &ast.get(*id).kind {
            NodeKind::Init { priority, .. } => Some(*priority),
            _ => None,
        })
        .collect();
    assert_eq!(inits, vec![7, 4]);
    let m = messages(&parsed);
    assert_eq!(m[0], (5, "init expects a block or statement".into()));
    assert!(m[1].1.starts_with("IF runs Python"));
}

#[test]
fn a_registered_statement_replaces_a_built_in_one() {
    let mut registry = Registry::renpy();
    registry.register(StatementDef::new("pass", |l| Ok(Value::Text(l.rest_statement()))));
    let (ast, parsed) = parse("label a:\n    pass now\n", &registry);
    assert!(parsed.diagnostics.is_empty(), "{:?}", messages(&parsed));
    let (_, block) = label(&ast, &parsed.top, "a");
    assert!(matches!(&ast.get(block[0]).kind, NodeKind::User(u) if u.parsed == Value::Text("now".into())));
}

#[test]
fn monologues_make_one_say_per_paragraph() {
    let (ast, parsed) = parse(
        "label a:\n    e \"\"\"\n    One.\n\n    {clear}\n\n    Two.\n    \"\"\"\n",
        &Registry::renpy(),
    );
    assert!(parsed.diagnostics.is_empty(), "{:?}", messages(&parsed));
    let (_, block) = label(&ast, &parsed.top, "a");
    let kinds: Vec<String> = block
        .iter()
        .map(|id| match &ast.get(*id).kind {
            NodeKind::Say { what, .. } => what.clone(),
            NodeKind::User(u) => u.name.join(" "),
            k => format!("{k:?}"),
        })
        .collect();
    assert_eq!(kinds, vec!["One.", "nvl clear", "Two."]);
}
