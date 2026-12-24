// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Places in a script file, errors, and the character classes Ren'Py's
//! regular expressions use.

use std::fmt;
use std::sync::Arc;

/// A range of bytes in a script file's source.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub struct Span {
    pub start: u32,
    pub end: u32,
}

impl Span {
    pub fn new(start: usize, end: usize) -> Span {
        Span {
            start: start as u32,
            end: end as u32,
        }
    }

    pub fn at(offset: usize) -> Span {
        Span::new(offset, offset)
    }
}

/// An error in a script, with where it is.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Diagnostic {
    pub file: Arc<str>,
    /// The line number, counted from 1.
    pub line: u32,
    /// Where in the file's source the error points.
    pub span: Span,
    pub message: String,
    /// The script reads, but something it names is missing.
    pub warning: bool,
    /// Changes that may put it right, the likeliest first.
    pub fixes: Vec<Fix>,
}

impl Diagnostic {
    pub fn new(file: Arc<str>, line: u32, span: Span, message: impl Into<String>) -> Diagnostic {
        Diagnostic {
            file,
            line,
            span,
            message: message.into(),
            warning: false,
            fixes: Vec::new(),
        }
    }
}

/// A change to a file's source.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Fix {
    /// What it does, in a few words.
    pub label: String,
    /// The places it changes, in order, with their new text.
    pub edits: Vec<(Span, String)>,
}

impl Fix {
    pub fn new(label: impl Into<String>, span: Span, text: impl Into<String>) -> Fix {
        Fix {
            label: label.into(),
            edits: vec![(span, text.into())],
        }
    }

    /// The source with the change made. A change that no longer fits the
    /// source leaves it as it is.
    pub fn apply(&self, source: &str) -> String {
        let mut out = String::with_capacity(source.len() + 16);
        let mut at = 0;
        for (span, text) in &self.edits {
            let Some(kept) = source.get(at..span.start as usize) else {
                return source.to_owned();
            };
            out += kept;
            out += text;
            at = span.end as usize;
        }
        match source.get(at..) {
            Some(rest) => out + rest,
            None => source.to_owned(),
        }
    }
}

impl fmt::Display for Diagnostic {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "File \"{}\", line {}: {}", self.file, self.line, self.message)
    }
}

impl std::error::Error for Diagnostic {}

/// The line and column (both counted from 1, the column in characters) of
/// a byte offset in `source`.
pub fn line_col(source: &str, offset: usize) -> (u32, u32) {
    let offset = offset.min(source.len());
    let before = &source[..offset];
    let line = before.matches('\n').count() as u32 + 1;
    let line_start = before.rfind('\n').map_or(0, |i| i + 1);
    let col = before[line_start..].chars().count() as u32 + 1;
    (line, col)
}

/// Python's `\s` on text: Unicode white space, plus the four ASCII
/// separators Python counts as space and Rust does not.
pub fn is_py_space(c: char) -> bool {
    c.is_whitespace() || ('\u{1c}'..='\u{1f}').contains(&c)
}

/// Python's `\w` on text: letters, digits and the underscore.
pub fn is_word_char(c: char) -> bool {
    c.is_alphanumeric() || c == '_'
}

/// Python's `str.strip()`: the range of `text` without white space at
/// either end.
pub fn py_strip_range(text: &str, start: usize, end: usize) -> (usize, usize) {
    let s = &text[start..end];
    let trimmed_start = s.len() - s.trim_start_matches(is_py_space).len();
    let trimmed_end = s.trim_end_matches(is_py_space).len();
    if trimmed_end <= trimmed_start {
        return (start, start);
    }
    (start + trimmed_start, start + trimmed_end)
}
