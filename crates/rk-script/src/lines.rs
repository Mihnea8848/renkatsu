// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The first pass: logical lines, as Ren'Py's `list_logical_lines`
//! (renpy/lexer.py) makes them.
//!
//! A logical line ends at a newline that is outside brackets and strings,
//! and not after a backslash. Comments are dropped. Names that start with
//! two underscores are made private to the file, in code and in strings,
//! as Ren'Py does. Blank lines are left out.
//!
//! Ren'Py 8.6 also refuses ASCII control characters and a backslash that
//! is not followed by a newline, outside strings; so does this pass. Where
//! Ren'Py stops at the first error, this pass reports it and goes on, so
//! that an editor sees every error at once.

use std::sync::Arc;

use crate::source::{is_py_space, is_word_char, Diagnostic, Fix, Span};

/// Maps byte offsets in a logical line's text back to the source file.
///
/// The text is the source with comments and carriage returns left out and
/// private names renamed, so offsets move. Each piece of text records
/// where it came from; a renamed name maps to its start.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct TextMap {
    pieces: Vec<Piece>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Piece {
    text: u32,
    src: u32,
    text_len: u32,
    src_len: u32,
}

impl Piece {
    fn linear(&self) -> bool {
        self.text_len == self.src_len
    }
}

impl TextMap {
    fn push(&mut self, text: usize, src: usize, text_len: usize, src_len: usize) {
        if text_len == 0 {
            return;
        }
        let piece = Piece {
            text: text as u32,
            src: src as u32,
            text_len: text_len as u32,
            src_len: src_len as u32,
        };
        if let Some(last) = self.pieces.last_mut() {
            if last.linear()
                && piece.linear()
                && last.text + last.text_len == piece.text
                && last.src + last.src_len == piece.src
            {
                last.text_len += piece.text_len;
                last.src_len += piece.src_len;
                return;
            }
        }
        self.pieces.push(piece);
    }

    /// The source offset of byte `offset` in the text.
    pub fn to_source(&self, offset: usize) -> usize {
        let i = self.pieces.partition_point(|p| p.text as usize <= offset);
        let Some(p) = i.checked_sub(1).map(|i| self.pieces[i]) else {
            return self.pieces.first().map_or(0, |p| p.src as usize);
        };
        let d = offset - p.text as usize;
        if p.linear() {
            p.src as usize + d.min(p.src_len as usize)
        } else if d >= p.text_len as usize {
            (p.src + p.src_len) as usize
        } else {
            p.src as usize
        }
    }
}

/// One logical line.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LogicalLine {
    /// The source line it starts on, counted from 1.
    pub number: u32,
    /// The text, with its indentation, without its comment.
    pub text: String,
    /// The source range, without a trailing comment or spaces.
    pub span: Span,
    pub map: TextMap,
}

#[derive(Default)]
struct Builder {
    text: String,
    map: TextMap,
}

impl Builder {
    /// Adds source text unchanged.
    fn copy(&mut self, s: &str, src: usize) {
        self.map.push(self.text.len(), src, s.len(), s.len());
        self.text.push_str(s);
    }

    /// Adds text that stands for `src_len` bytes of source.
    fn replace(&mut self, s: &str, src: usize, src_len: usize) {
        self.map.push(self.text.len(), src, s.len(), src_len);
        self.text.push_str(s);
    }
}

/// The prefix that private names get in this file, as Ren'Py's
/// `munge_filename`: `_m1_` and the file's base name, with characters
/// that cannot be in a name written as hex.
pub fn munge_prefix(file_name: &str) -> String {
    let base = file_name.rsplit(['/', '\\']).next().unwrap_or(file_name);
    let stem = if let Some(s) = base.strip_suffix("_ren.py") {
        s
    } else {
        // Python's os.path.splitext: a leading dot is not an extension.
        match base.rfind('.') {
            Some(i) if base[..i].chars().any(|c| c != '.') => &base[..i],
            _ => base,
        }
    };
    let mut out = String::from("_m1_");
    for c in stem.chars() {
        match c {
            ' ' => out.push('_'),
            'a'..='z' | 'A'..='Z' | '0'..='9' | '_' => out.push(c),
            _ => out.push_str(&format!("{:#x}", c as u32)),
        }
    }
    out.push_str("__");
    out
}

/// Renames private names inside a string, as Ren'Py does with
/// `config.munge_in_strings` on (its default): `__name` after a non-word
/// character becomes the file's prefix and `name`, unless `name` starts
/// with an underscore or holds two underscores in a row.
fn munge_in_string(s: &str, prefix: &str) -> Option<String> {
    if !s.contains("__") {
        return None;
    }
    let mut out = String::with_capacity(s.len());
    let mut changed = false;
    let mut i = 0;
    while i < s.len() {
        let rest = &s[i..];
        let at_boundary = s[..i].chars().next_back().is_none_or(|c| !is_word_char(c));
        if at_boundary && rest.starts_with("__") {
            let name_len = rest[2..].find(|c: char| !is_word_char(c)).unwrap_or(rest.len() - 2);
            if name_len > 0 {
                let name = &rest[2..2 + name_len];
                if name.contains("__") || name.starts_with('_') {
                    out.push_str(&rest[..2 + name_len]);
                } else {
                    out.push_str(prefix);
                    out.push_str(name);
                    changed = true;
                }
                i += 2 + name_len;
                continue;
            }
        }
        let c = rest.chars().next().unwrap();
        out.push(c);
        i += c.len_utf8();
    }
    changed.then_some(out)
}

/// Splits `source` into logical lines. Errors go to `diags`.
pub fn logical_lines(file: &Arc<str>, source: &str, diags: &mut Vec<Diagnostic>) -> Vec<LogicalLine> {
    let prefix = munge_prefix(file);
    let src_len = source.len();
    // Ren'Py adds two newlines, "to fix lousy editors".
    let data = format!("{source}\n\n");
    let b = data.as_bytes();
    let len = b.len();
    let char_at = |pos: usize| data[pos..].chars().next().unwrap();
    let mut error = |line: u32, pos: usize, message: &str| {
        let pos = pos.min(src_len);
        let end = data[pos..].chars().next().map_or(pos, |c| pos + c.len_utf8());
        let span = Span::new(pos, end.min(src_len));
        let mut d = Diagnostic::new(file.clone(), line, span, message);
        if data[pos..].starts_with('\t') {
            // Every tab the line starts with, or this one.
            let start = data[..pos].rfind('\n').map_or(0, |n| n + 1);
            let line = &data[start..];
            let blank = line.len() - line.trim_start_matches([' ', '\t']).len();
            let edits = if pos < start + blank {
                let tabs = line[..blank].match_indices('\t');
                tabs.map(|(n, _)| (Span::new(start + n, start + n + 1), "    ".to_owned()))
                    .collect()
            } else {
                vec![(span, " ".to_owned())]
            };
            d.fixes.push(Fix {
                label: "Use spaces".into(),
                edits,
            });
        }
        diags.push(d);
    };
    // The last line that was said to have a tab, and how often reading
    // went on after something left open.
    let mut tab = 0;
    let mut reopened = 0;
    let mut left_open = Vec::new();

    let mut out = Vec::new();
    let mut pos = if data.starts_with('\u{feff}') { 3 } else { 0 };
    let mut number = 1u32;

    while pos < len {
        let start_number = number;
        let line_start = pos;
        let mut line = Builder::default();
        let mut parendepth = 0u32;
        let mut endpos: Option<usize> = None;
        let mut terminated = false;
        // The brackets open here, and the first text in quotes that goes
        // on over a line, each with its line and its place.
        let mut open: Vec<(u32, usize)> = Vec::new();
        let mut text: Option<(u32, usize)> = None;

        while pos < len {
            let c = b[pos];

            if c == b'\t' {
                if tab != number {
                    error(number, pos, "This line has a tab. Scripts are indented with spaces.");
                }
                tab = number;
                line.replace(" ", pos, 1);
                pos += 1;
                continue;
            }

            if c == b'\n' && parendepth == 0 {
                if !line.text.chars().all(is_py_space) {
                    let mut end = endpos.unwrap_or(pos);
                    while end > line_start && matches!(b[end - 1], b' ' | b'\r') {
                        end -= 1;
                    }
                    out.push(LogicalLine {
                        number: start_number,
                        text: std::mem::take(&mut line.text),
                        span: Span::new(line_start.min(src_len), end.min(src_len)),
                        map: std::mem::take(&mut line.map),
                    });
                }
                pos += 1;
                number += 1;
                terminated = true;
                break;
            }

            if c == b'\n' {
                number += 1;
                endpos = None;
            }

            if c == b'\r' {
                pos += 1;
                continue;
            }

            if (c < 0x20 && c != b'\n') || c == 0x7f {
                error(number, pos, "There is a character here that does not show. Delete it.");
                pos += 1;
                continue;
            }

            // Backslash and newline join lines. A carriage return between
            // them is allowed too, which Ren'Py itself misses.
            if c == b'\\' {
                let after = if b.get(pos + 1) == Some(&b'\r') {
                    pos + 2
                } else {
                    pos + 1
                };
                if b.get(after) == Some(&b'\n') {
                    line.replace("\\\n", pos, after + 1 - pos);
                    pos = after + 1;
                    number += 1;
                    continue;
                }
                error(
                    number,
                    pos,
                    "A backslash outside quotes may only stand at the end of a line, to go on below.",
                );
            }

            if matches!(c, b'(' | b'[' | b'{') {
                parendepth += 1;
                open.push((number, pos));
            }
            if matches!(c, b')' | b']' | b'}') && parendepth > 0 {
                parendepth -= 1;
                open.pop();
            }

            if c == b'#' {
                endpos = Some(pos);
                while b[pos] != b'\n' {
                    pos += 1;
                }
                continue;
            }

            if matches!(c, b'"' | b'\'' | b'`') {
                let delim = c;
                let open_start = pos;
                let open_number = number;
                let mut closed = false;
                pos += 1;
                let triple = pos + 1 < len && b[pos] == delim && b[pos + 1] == delim;
                if triple {
                    pos += 2;
                }
                line.copy(&data[open_start..pos], open_start);

                let body_start = pos;
                let mut s = String::new();
                let mut escape = false;
                while pos < len {
                    let ch = char_at(pos);
                    if ch == '\n' {
                        number += 1;
                    }
                    if ch == '\r' {
                        pos += 1;
                        continue;
                    }
                    if escape {
                        escape = false;
                        pos += ch.len_utf8();
                        s.push(ch);
                        continue;
                    }
                    if ch as u32 == delim as u32 {
                        if !triple {
                            pos += 1;
                            s.push(ch);
                            closed = true;
                            break;
                        }
                        if pos + 2 < len && b[pos + 1] == delim && b[pos + 2] == delim {
                            pos += 3;
                            s.push_str(&data[pos - 3..pos]);
                            closed = true;
                            break;
                        }
                    }
                    if ch == '\\' {
                        escape = true;
                    }
                    s.push(ch);
                    pos += ch.len_utf8();
                }
                if text.is_none() && (!closed || (!triple && number > open_number)) {
                    text = Some((open_number, open_start));
                }
                let s = munge_in_string(&s, &prefix).unwrap_or(s);
                line.replace(&s, body_start, pos - body_start);
                continue;
            }

            // A word, a run of spaces, or one character, as Ren'Py's
            // match_logical_word: `__(\w+)|\w+| +|.`.
            let ch = char_at(pos);
            if is_word_char(ch) {
                let end = data[pos..].find(|c: char| !is_word_char(c)).map_or(len, |i| pos + i);
                let word = &data[pos..end];
                match word.strip_prefix("__") {
                    Some(rest) if !rest.is_empty() && !rest.contains("__") => {
                        line.replace(&format!("{prefix}{rest}"), pos, end - pos);
                    }
                    _ => line.copy(word, pos),
                }
                pos = end;
            } else if ch == ' ' {
                let end = data[pos..].find(|c: char| c != ' ').map_or(len, |i| pos + i);
                line.copy(&data[pos..end], pos);
                pos = end;
            } else {
                line.copy(&data[pos..pos + ch.len_utf8()], pos);
                pos += ch.len_utf8();
            }
        }

        if !terminated && !line.text.is_empty() {
            let first = open.first().copied().into_iter().chain(text).min();
            let (at_line, at) = first.unwrap_or((start_number, line_start));
            let d = crate::help::not_closed(file, source, at_line, at.min(src_len));
            if let Some((place, close)) = d.fixes[0].edits.first().filter(|_| at_line == start_number) {
                // It is read as if it were closed, so that the lines under
                // it still have the one they belong to.
                let place = place.start as usize;
                let end = data[place..].find('\n').map_or(place, |n| place + n);
                let mut closed = Builder::default();
                closed.copy(&data[line_start..place], line_start);
                closed.replace(close, place, 0);
                closed.copy(&data[place..end], place);
                out.push(LogicalLine {
                    number: start_number,
                    text: closed.text,
                    span: Span::new(line_start, end.min(src_len)),
                    map: closed.map,
                });
            }
            left_open.push(d);
            // The lines after it are read all the same.
            let next = data[at..].find('\n').map_or(len, |n| at + n + 1);
            if reopened < 50 && next < src_len {
                reopened += 1;
                pos = next;
                number = at_line + 1;
            }
        }
    }

    diags.extend(left_open);
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn lines(src: &str) -> (Vec<(u32, String)>, Vec<Diagnostic>) {
        let mut diags = Vec::new();
        let file: Arc<str> = Arc::from("game/script.rpy");
        let out = logical_lines(&file, src, &mut diags);
        (out.into_iter().map(|l| (l.number, l.text)).collect(), diags)
    }

    #[test]
    fn comments_and_blank_lines_go() {
        let (l, d) = lines("label start:  # here\n\n    # alone\n    \"Hi.\"\n");
        assert!(d.is_empty());
        assert_eq!(l, vec![(1, "label start:  ".into()), (4, "    \"Hi.\"".into())]);
    }

    #[test]
    fn brackets_and_strings_join_lines() {
        let (l, _) = lines("$ a = [1,\n  2] # c\n\"one\ntwo\"\n$ b = 1 + \\\n 2\n");
        assert_eq!(
            l,
            vec![
                (1, "$ a = [1,\n  2] ".into()),
                (3, "\"one\ntwo\"".into()),
                (5, "$ b = 1 + \\\n 2".into()),
            ]
        );
    }

    #[test]
    fn carriage_returns_go() {
        let (l, d) = lines("label a:\r\n    pass\r\n");
        assert!(d.is_empty());
        assert_eq!(l, vec![(1, "label a:".into()), (2, "    pass".into())]);
    }

    #[test]
    fn private_names_get_the_file_prefix() {
        let (l, _) = lines("$ __x = __init__ + \"__y [__z]\" + ___w\n");
        assert_eq!(
            l[0].1,
            "$ _m1_script__x = __init__ + \"_m1_script__y [_m1_script__z]\" + _m1_script___w"
        );
        assert_eq!(munge_prefix("game/my file-2.rpy"), "_m1_my_file0x2d2__");
        assert_eq!(munge_prefix("x_ren.py"), "_m1_x__");
    }

    #[test]
    fn errors_are_reported_and_reading_goes_on() {
        let (l, d) = lines("\tpass\nx \\ y\n$ a = (1,\n");
        let msgs: Vec<_> = d.iter().map(|d| (d.line, d.message.as_str())).collect();
        assert_eq!(msgs.len(), 3, "{msgs:?}");
        assert_eq!(msgs[0].0, 1);
        assert_eq!(msgs[1].0, 2);
        assert_eq!(msgs[2].0, 3);
        assert_eq!(l[0], (1, " pass".into()));
    }

    #[test]
    fn offsets_map_back_to_the_source() {
        let src = "label a: # c\r\n    \"__n\" __q\n";
        let mut diags = Vec::new();
        let out = logical_lines(&Arc::from("s.rpy"), src, &mut diags);
        let l = &out[1];
        let q = l.text.find("_m1_s__q").unwrap();
        assert_eq!(&src[l.map.to_source(q)..l.map.to_source(q) + 3], "__q");
        assert_eq!(l.map.to_source(4), src.find('"').unwrap());
        assert_eq!(&src[out[0].span.start as usize..out[0].span.end as usize], "label a:");
    }
}
