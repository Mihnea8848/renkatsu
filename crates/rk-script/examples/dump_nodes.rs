// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Prints the statement nodes of script files as JSON, one file per line:
//! `{"file": ..., "nodes": [[class, line, depth, key], ...]}`, with Ren'Py's
//! class names and a few fields of each node. Used to compare with the
//! parse Ren'Py keeps in its `.rpyc` files.
//!
//! cargo run -p rk-script --example dump_nodes -- FILE...

use rk_script::ast::NodeKind;
use rk_script::lexer::PyExpr;
use rk_script::{parse_file, Ast, NodeId, Registry, ScriptFile};
use serde_json::{json, Value as J};

fn e(x: &Option<PyExpr>) -> J {
    x.as_ref().map_or(J::Null, |x| json!(x.text))
}

fn or_true(x: &Option<PyExpr>) -> J {
    x.as_ref().map_or(json!("True"), |x| json!(x.text))
}

fn node(ast: &Ast, id: NodeId) -> (&'static str, J) {
    match &ast.get(id).kind {
        NodeKind::Say {
            who,
            what,
            with,
            attributes,
            identifier,
            ..
        } => ("Say", json!([e(who), what, e(with), attributes, identifier])),
        NodeKind::Label { name, hide, .. } => ("Label", json!([name, hide])),
        NodeKind::Jump { target, expression, .. } => ("Jump", json!([target, expression.is_some()])),
        NodeKind::Call { target, expression, .. } => ("Call", json!([target, expression.is_some()])),
        NodeKind::Define {
            store,
            name,
            operator,
            expr,
            ..
        } => ("Define", json!([store, name, operator, expr.text])),
        NodeKind::Default { store, name, expr } => ("Default", json!([store, name, expr.text])),
        NodeKind::Python { code, store, hide } => ("Python", json!([code.source, store, hide])),
        NodeKind::EarlyPython { code, store, hide } => ("EarlyPython", json!([code.source, store, hide])),
        NodeKind::Show { imspec, .. } => ("Show", json!([imspec.name])),
        NodeKind::Hide { imspec } => ("Hide", json!([imspec.name])),
        NodeKind::Scene { imspec, layer, .. } => ("Scene", json!([imspec.as_ref().map(|i| &i.name), layer])),
        NodeKind::With { expr, paired } => ("With", json!([e(expr).as_str().unwrap_or("None"), e(paired)])),
        NodeKind::Init { priority, .. } => ("Init", json!([priority])),
        NodeKind::Menu { items, set, with, .. } => (
            "Menu",
            json!([
                items.iter().map(|i| &i.label).collect::<Vec<_>>(),
                items.iter().map(|i| or_true(&i.condition)).collect::<Vec<_>>(),
                e(set),
                e(with)
            ]),
        ),
        NodeKind::Pick { items } => (
            "Pick",
            json!([items.iter().map(|i| i.target.text()).collect::<Vec<_>>()]),
        ),
        NodeKind::If { entries } => (
            "If",
            json!([entries.iter().map(|(c, _)| or_true(c)).collect::<Vec<_>>()]),
        ),
        NodeKind::While { condition, .. } => ("While", json!([condition.text])),
        NodeKind::Return { expr } => ("Return", json!([e(expr)])),
        NodeKind::Image { name, expr, .. } => ("Image", json!([name, e(expr)])),
        NodeKind::Transform { store, name, .. } => ("Transform", json!([store, name])),
        NodeKind::Screen { name, .. } => ("Screen", json!([name])),
        NodeKind::Style {
            name,
            parent,
            properties,
            ..
        } => {
            let mut keys: Vec<&String> = properties.iter().map(|(k, _)| k).collect();
            keys.sort();
            ("Style", json!([name, parent, keys]))
        }
        NodeKind::Translate {
            identifier, language, ..
        } => ("Translate", json!([identifier, language])),
        NodeKind::User(u) => ("UserStatement", json!([u.line])),
        NodeKind::Post { .. } => ("PostUserStatement", json!([])),
        NodeKind::Rpy { feature } => ("RPY", json!([["python", feature]])),
        NodeKind::Pass => ("Pass", json!([])),
        NodeKind::ShowLayer { .. } => ("ShowLayer", json!([])),
        NodeKind::Camera { .. } => ("Camera", json!([])),
        NodeKind::EndTranslate => ("EndTranslate", json!([])),
        NodeKind::TranslateString { .. } => ("TranslateString", json!([])),
        NodeKind::TranslateBlock { early, .. } => (
            if *early {
                "TranslateEarlyBlock"
            } else {
                "TranslateBlock"
            },
            json!([]),
        ),
        NodeKind::Testcase { .. } => ("Testcase", json!([])),
    }
}

fn walk(ast: &Ast, block: &[NodeId], depth: usize, out: &mut Vec<J>) {
    for id in block {
        let (class, key) = node(ast, *id);
        out.push(json!([class, ast.get(*id).loc.line, depth, key]));
        for b in ast.child_blocks(*id) {
            walk(ast, b, depth + 1, out);
        }
    }
}

fn main() {
    let registry = Registry::renpy();
    for path in std::env::args().skip(1) {
        let source = std::fs::read_to_string(&path).expect("read the file");
        let file = ScriptFile::read(&path, &source);
        let mut ast = Ast::default();
        let parsed = parse_file(&mut ast, &registry, &file);
        for d in &parsed.diagnostics {
            eprintln!("{d}");
        }
        let mut out = Vec::new();
        walk(&ast, &parsed.top, 0, &mut out);
        println!("{}", json!({ "file": path, "nodes": out }));
    }
}
