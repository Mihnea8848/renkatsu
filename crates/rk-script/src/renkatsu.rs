// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Renkatsu's own statements, registered as creator-defined statements
//! the way Ren'Py registers `play` and `pause`.
//!
//! For now each keeps the rest of its line as text, and `actor` its
//! block. Their grammar comes with the stage, when they drive the scene.

use crate::ast::Value;
use crate::lexer::Lexer;
use crate::parser::PResult;
use crate::statements::{BlockKind, Registry, StatementDef};

/// The words that start Renkatsu statements. None of them can be the
/// name of a speaking character.
pub const STATEMENTS: &[&str] = &[
    "actor",
    "clothes",
    "pose",
    "animate",
    "face",
    "look",
    "shot",
    "light",
    "door",
    "prop",
    "map time",
    "timeline play",
    "timeline wait",
    "timeline loop",
    "timeline stop",
    "timeline seek",
];

fn parse_rest(l: &mut Lexer<'_>) -> PResult<Value> {
    Ok(Value::Text(l.rest_statement()))
}

pub(crate) fn add_statements(r: &mut Registry) {
    for name in STATEMENTS {
        let mut def = StatementDef::new(name, parse_rest);
        if *name == "actor" {
            def.block = BlockKind::Possible;
        }
        r.register(def);
    }
}
