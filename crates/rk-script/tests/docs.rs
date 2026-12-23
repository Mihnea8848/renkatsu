// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The scripts in the documentation are right.

use rk_script::{Registry, Script};

#[test]
fn the_scripts_in_the_docs_can_be_read() {
    let text = include_str!("../../../docs/stories.md").replace("\r\n", "\n");
    let blocks: Vec<&str> = text
        .split("```renpy\n")
        .skip(1)
        .filter_map(|b| b.split("```").next())
        .collect();
    assert_eq!(blocks.len(), 4);
    let rows = text.lines().filter_map(|l| l.strip_prefix("| `")?.split('`').next());
    let table: String = rows.map(|r| format!("    {r}\n")).collect();
    let table = format!("label start:\n{table}");
    for block in blocks.into_iter().chain([table.as_str()]) {
        let script = Script::load([("docs.rks", block)], &Registry::renkatsu());
        assert!(script.diagnostics.is_empty(), "{block}\n{:?}", script.diagnostics);
        let codes: Vec<_> = script.python().into_iter().map(|p| p.code).collect();
        let slips = rk_script::mistakes::read(&codes).unwrap();
        assert!(slips.iter().all(Option::is_none), "{block}\n{slips:?}");
    }
}
