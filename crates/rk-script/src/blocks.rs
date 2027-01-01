// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The second pass: blocks, as Ren'Py's `group_logical_lines`
//! (renpy/lexer.py) makes them. Each line owns the more deeply indented
//! lines that follow it. Only spaces indent.
//!
//! Ren'Py stops at an indentation error. This pass reports it, keeps the
//! line at the level it is in, and goes on.

use std::sync::Arc;

use crate::lines::{LogicalLine, TextMap};
use crate::source::{Diagnostic, Fix, Span};

/// A logical line with its block.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Line {
    /// The source line it starts on, counted from 1.
    pub number: u32,
    /// How many spaces indent it.
    pub indent: u32,
    full: String,
    /// The source range, without a trailing comment or spaces.
    pub span: Span,
    map: TextMap,
    /// The lines indented under it.
    pub block: Vec<Line>,
}

impl Line {
    /// The text without its indentation.
    pub fn text(&self) -> &str {
        &self.full[self.indent as usize..]
    }

    /// The source offset of byte `offset` in [`Line::text`].
    pub fn source_offset(&self, offset: usize) -> usize {
        self.map.to_source(offset + self.indent as usize)
    }

    /// The source range of `start..end` in [`Line::text`].
    pub fn source_span(&self, start: usize, end: usize) -> Span {
        Span::new(self.source_offset(start), self.source_offset(end))
    }
}

fn indent_of(text: &str) -> u32 {
    (text.len() - text.trim_start_matches(' ').len()) as u32
}

/// Groups logical lines into blocks. Errors go to `diags`.
pub fn group(file: &Arc<str>, lines: Vec<LogicalLine>, diags: &mut Vec<Diagnostic>) -> Vec<Line> {
    let mut lines = lines.into_iter().peekable();
    if let Some(first) = lines.peek() {
        if indent_of(&first.text) != 0 {
            let start = first.span.start as usize;
            let span = Span::new(start, start + indent_of(&first.text) as usize);
            let message = "The first line of a script cannot be indented.";
            let mut d = Diagnostic::new(file.clone(), first.number, span, message);
            d.fixes.push(Fix::new("Remove the indentation", span, ""));
            diags.push(d);
        }
    }
    group_core(file, &mut lines, 0, diags)
}

fn group_core(
    file: &Arc<str>,
    lines: &mut std::iter::Peekable<std::vec::IntoIter<LogicalLine>>,
    min_depth: u32,
    diags: &mut Vec<Diagnostic>,
) -> Vec<Line> {
    let mut out = Vec::new();
    let mut depth: Option<u32> = None;
    while let Some(next) = lines.peek() {
        let line_depth = indent_of(&next.text);
        if line_depth < min_depth {
            break;
        }
        let depth = *depth.get_or_insert(line_depth);
        if depth != line_depth {
            let start = next.span.start as usize;
            let span = Span::new(start, start + line_depth as usize);
            let message = "This line does not line up with the ones before it.";
            let mut d = Diagnostic::new(file.clone(), next.number, span, message);
            d.fixes.push(Fix::new("Line it up", span, " ".repeat(depth as usize)));
            diags.push(d);
        }
        let l = lines.next().unwrap();
        let block = group_core(file, lines, depth + 1, diags);
        out.push(Line {
            number: l.number,
            indent: line_depth,
            full: l.text,
            span: l.span,
            map: l.map,
            block,
        });
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::lines::logical_lines;

    fn tree(lines: &[Line], depth: usize, out: &mut String) {
        for l in lines {
            out.push_str(&format!("{}{}:{}\n", "  ".repeat(depth), l.number, l.text()));
            tree(&l.block, depth + 1, out);
        }
    }

    fn read(src: &str) -> (String, Vec<Diagnostic>) {
        let file: Arc<str> = Arc::from("t.rpy");
        let mut diags = Vec::new();
        let logical = logical_lines(&file, src, &mut diags);
        let lines = group(&file, logical, &mut diags);
        let mut out = String::new();
        tree(&lines, 0, &mut out);
        (out, diags)
    }

    #[test]
    fn blocks_nest_by_indent() {
        let (t, d) =
            read("label a:\n    \"x\"\n    menu:\n        \"y\":\n            pass\n    return\nlabel b:\n  pass\n");
        assert!(d.is_empty());
        assert_eq!(
            t,
            "1:label a:\n  2:\"x\"\n  3:menu:\n    4:\"y\":\n      5:pass\n  6:return\n7:label b:\n  8:pass\n"
        );
    }

    #[test]
    fn a_mismatch_is_reported_and_kept() {
        let (t, d) = read("label a:\n    x\n  y\nz\n");
        assert_eq!(d.len(), 1);
        assert_eq!(d[0].line, 3);
        assert_eq!(t, "1:label a:\n  2:x\n  3:y\n4:z\n");
    }

    #[test]
    fn spans_point_into_the_source() {
        let src = "label a:\n    jump b # c\n";
        let file: Arc<str> = Arc::from("t.rpy");
        let mut diags = Vec::new();
        let lines = group(&file, logical_lines(&file, src, &mut diags), &mut diags);
        let l = &lines[0].block[0];
        let s = l.source_span(5, 6);
        assert_eq!(&src[s.start as usize..s.end as usize], "b");
        assert_eq!(&src[l.span.start as usize..l.span.end as usize], "    jump b");
    }
}
