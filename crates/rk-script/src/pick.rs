// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! `pick:` lets the player click on things in a scene or a picture. It has
//! the shape of `menu:` and its rules:
//!
//! ```text
//! pick kitchen:
//!     hana caption "Talk" if morning:
//!         jump talk
//!     "Hall door" mark exit:
//!         jump hall
//!     "Window" area (1200, 200, 300, 420):
//!         "It rains."
//! ```

use crate::ast::{Loc, NodeKind, PickItem, PickTarget, Rollback};
use crate::help;
use crate::lexer::Lexer;
use crate::parser::{self, PResult, Parsed, Parser};

/// What a mark tells of a click. The first four are those of a hotspot
/// (scene.rs, HotspotMark).
pub const MARKS: &[&str] = &["talk", "look", "exit", "use", "none"];

/// When something to pick is outlined. A hotspot (scene.rs, HotspotHighlight)
/// and Project Settings have the same.
pub const HIGHLIGHTS: &[&str] = &["always", "hover", "never"];

pub(crate) const OPTIONS: &[&str] = &["caption", "mark", "highlight", "area"];

pub(crate) fn pick_statement(p: &mut Parser<'_>, l: &mut Lexer<'_>, loc: Loc) -> PResult<Parsed> {
    let label = l.label_name_declare();
    if let Some(label) = &label {
        l.set_global_label(label);
    }
    parser::require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("pick statement")?;
    let mut items = Vec::new();
    let mut b = l.subblock_lexer(false);
    while b.advance() {
        items.push(item(p, &mut b)?);
    }
    l.advance();
    let pick = p.push(&loc, NodeKind::Pick { items });
    p.ast.get_mut(pick).rollback = Rollback::Force;
    Ok(p.labelled(&loc, label, vec![pick]))
}

fn item(p: &mut Parser<'_>, l: &mut Lexer<'_>) -> PResult<PickItem> {
    let start = l.pos();
    let target = match l.image_name_component() {
        Some(_) => PickTarget::Tag(l.expr(start, l.pos())),
        None => {
            let name = l.simple_expression(false, true, false)?;
            PickTarget::Name(parser::require(l, name, "name of something to pick")?)
        }
    };
    let mut item = PickItem {
        target,
        caption: None,
        mark: None,
        highlight: None,
        area: None,
        condition: None,
        block: Vec::new(),
    };
    while l.here().is_some_and(|w| !matches!(w, ":" | "if")) {
        let Some(option) = OPTIONS.iter().find(|o| l.keyword(o)) else {
            return Err(help::choice(l, &[OPTIONS, &["if"]].concat()));
        };
        let twice = match *option {
            "caption" => item.caption.is_some(),
            "mark" => item.mark.is_some(),
            "highlight" => item.highlight.is_some(),
            _ => item.area.is_some(),
        };
        if twice {
            return Err(l.error_before(format!("'{option}' is given twice.")));
        }
        let words = match *option {
            "mark" => Some((MARKS, &mut item.mark)),
            "highlight" => Some((HIGHLIGHTS, &mut item.highlight)),
            _ => None,
        };
        if let Some((words, chosen)) = words {
            let Some(word) = words.iter().find(|m| l.keyword(m)) else {
                return Err(help::choice(l, words));
            };
            *chosen = Some((*word).to_owned());
            continue;
        }
        let value = l.simple_expression(false, true, false)?;
        let value = Some(parser::require(l, value, &format!("value for '{option}'"))?);
        match *option {
            "caption" => item.caption = value,
            _ => item.area = value,
        }
    }
    if l.keyword("if") {
        item.condition = Some(parser::read_condition(p, l)?);
    }
    parser::require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block("pick item")?;
    item.block = p.parse_sub_block(l, false);
    Ok(item)
}
