// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Prints the lines and blocks of script files as JSON, one file per
//! line: `{"file": ..., "lines": [[number, text, [block...]], ...]}`.
//! Used to compare with Ren'Py's own lexer on the same files.
//!
//! cargo run -p rk-script --example dump_lines -- FILE...

use rk_script::{Line, ScriptFile};
use serde_json::{json, Value};

fn tree(lines: &[Line]) -> Value {
    Value::Array(
        lines
            .iter()
            .map(|l| json!([l.number, l.text(), tree(&l.block)]))
            .collect(),
    )
}

fn main() {
    for path in std::env::args().skip(1) {
        let source = std::fs::read_to_string(&path).expect("read the file");
        let file = ScriptFile::read(&path, &source);
        for d in &file.diagnostics {
            eprintln!("{d}");
        }
        println!("{}", json!({ "file": path, "lines": tree(&file.lines) }));
    }
}
