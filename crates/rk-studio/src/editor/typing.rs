// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What Tab, Enter, Backspace and Ctrl+/ do in a story file. Blocks are
//! made of spaces there, and a tab is an error.
//!
//! Selections are two places in the text, counted in characters: where
//! it starts and where the cursor is, in either order.

/// A selection: its fixed end and the end that moves.
pub type Selection = (usize, usize);

/// How far a block goes in.
pub const STEP: usize = 4;

/// Where a character is in the text, in bytes.
fn byte(text: &str, at: usize) -> usize {
    text.char_indices().nth(at).map_or(text.len(), |c| c.0)
}

/// Where the line around a byte starts.
fn line_start(text: &str, at: usize) -> usize {
    text[..at].rfind('\n').map_or(0, |n| n + 1)
}

/// The spaces a line starts with.
fn spaces(line: &str) -> usize {
    line.len() - line.trim_start_matches(' ').len()
}

/// The starts of the lines a selection touches, in bytes. A line it only
/// reaches the start of is left out.
fn lines(text: &str, (a, b): Selection) -> Vec<usize> {
    let (from, to) = (byte(text, a.min(b)), byte(text, a.max(b)));
    let mut starts = vec![line_start(text, from)];
    let more = text[from..to].match_indices('\n').map(|(i, _)| from + i + 1);
    starts.extend(more.filter(|s| *s < to));
    starts
}

/// Changes the lines of a selection, from the last to the first. `change`
/// gets a line and says how many bytes go at which place in it and what
/// comes there instead. The selection stays on the same text.
fn change_lines(
    text: &mut String,
    selection: Selection,
    change: impl Fn(&str) -> Option<(usize, usize, &'static str)>,
) -> Selection {
    let mut ends = [byte(text, selection.0), byte(text, selection.1)];
    for start in lines(text, selection).into_iter().rev() {
        let end = text[start..].find('\n').map_or(text.len(), |n| start + n);
        let Some((at, gone, new)) = change(&text[start..end]) else {
            continue;
        };
        let at = start + at;
        text.replace_range(at..at + gone, new);
        for e in &mut ends {
            if *e >= at + gone {
                *e = *e - gone + new.len();
            } else if *e > at {
                *e = at;
            }
        }
    }
    let count = |b: usize| text[..b].chars().count();
    (count(ends[0]), count(ends[1]))
}

/// Tab: spaces up to the next step, or the selected lines one step in.
pub fn indent(text: &mut String, selection: Selection) -> Selection {
    if selection.0 != selection.1 {
        return change_lines(text, selection, |line| {
            (!line.trim().is_empty()).then_some((0, 0, "    "))
        });
    }
    let at = byte(text, selection.1);
    let column = text[line_start(text, at)..at].chars().count();
    let add = STEP - column % STEP;
    text.insert_str(at, &"    "[..add]);
    (selection.1 + add, selection.1 + add)
}

/// Shift+Tab: the lines of the selection one step out.
pub fn outdent(text: &mut String, selection: Selection) -> Selection {
    change_lines(text, selection, |line| match spaces(line) {
        0 => None,
        n => Some((0, (n - 1) % STEP + 1, "")),
    })
}

/// Enter: a line as far in as the one before, and one step further after
/// a colon.
pub fn enter(text: &mut String, selection: Selection) -> Selection {
    let (from, to) = (selection.0.min(selection.1), selection.0.max(selection.1));
    let (a, b) = (byte(text, from), byte(text, to));
    let before = &text[line_start(text, a)..a];
    let step = if before.trim_end().ends_with(':') && !before.trim_start().starts_with('#') {
        STEP
    } else {
        0
    };
    let new = format!("\n{}", " ".repeat(spaces(before) + step));
    text.replace_range(a..b, &new);
    (from + new.len(), from + new.len())
}

/// Backspace among the spaces a line starts with: one step out. None
/// anywhere else, where it takes one character.
pub fn backspace(text: &mut String, selection: Selection) -> Option<Selection> {
    if selection.0 != selection.1 {
        return None;
    }
    let at = byte(text, selection.1);
    let before = &text[line_start(text, at)..at];
    if before.is_empty() || spaces(before) != before.len() {
        return None;
    }
    let gone = (before.len() - 1) % STEP + 1;
    text.replace_range(at - gone..at, "");
    Some((selection.1 - gone, selection.1 - gone))
}

/// Ctrl+/: makes the lines of the selection comments, or takes the marks
/// away when all of them are comments.
pub fn comment(text: &mut String, selection: Selection) -> Selection {
    let line = |start: usize| text[start..].lines().next().unwrap_or("");
    let all = lines(text, selection)
        .into_iter()
        .map(line)
        .filter(|l| !l.trim().is_empty())
        .all(|l| l.trim_start().starts_with('#'));
    change_lines(text, selection, |line| {
        let at = spaces(line);
        let rest = &line[at..];
        match (rest.is_empty(), all) {
            (true, _) => None,
            (_, false) => Some((at, 0, "# ")),
            (_, true) => Some((at, if rest.starts_with("# ") { 2 } else { 1 }, "")),
        }
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Runs an edit on a text whose cursor is `|` and whose selection
    /// starts at `^`, and writes the outcome the same way.
    fn run(text: &str, edit: impl Fn(&mut String, Selection) -> Selection) -> String {
        let place = |mark: char| {
            text.chars()
                .filter(|c| *c == mark || !"^|".contains(*c))
                .position(|c| c == mark)
        };
        let cursor = place('|').unwrap();
        let start = place('^').unwrap_or(cursor);
        let mut plain: String = text.chars().filter(|c| !"^|".contains(*c)).collect();
        let (a, b) = edit(&mut plain, (start, cursor));
        let mut out: Vec<char> = plain.chars().collect();
        out.insert(b, '|');
        if a != b {
            out.insert(if a > b { a + 1 } else { a }, '^');
        }
        out.into_iter().collect()
    }

    #[test]
    fn tab_goes_to_the_next_step() {
        assert_eq!(run("a|", indent), "a   |");
        assert_eq!(run("    |b", indent), "        |b");
        assert_eq!(run("é ^a\n\nb|", indent), "    é ^a\n\n    b|");
        assert_eq!(run("^a\n|b", indent), "    ^a\n|b");
    }

    #[test]
    fn shift_tab_goes_back_a_step() {
        assert_eq!(run("      a|", outdent), "    a|");
        assert_eq!(run("  |  a", outdent), "|a");
        assert_eq!(run("a|", outdent), "a|");
        assert_eq!(run("    ^a\n        b|", outdent), "^a\n    b|");
    }

    #[test]
    fn enter_keeps_the_block() {
        assert_eq!(run("label start:|", enter), "label start:\n    |");
        assert_eq!(run("    r \"Hé\"|", enter), "    r \"Hé\"\n    |");
        assert_eq!(run("    # note:|", enter), "    # note:\n    |");
        assert_eq!(run("    a^bc|d", enter), "    a\n    |d");
        assert_eq!(run("  |  a", enter), "  \n  |  a");
    }

    #[test]
    fn backspace_takes_a_step_of_spaces() {
        let back = |text: &mut String, s| backspace(text, s).unwrap_or((99, 99));
        assert_eq!(run("        |a", back), "    |a");
        assert_eq!(run("      |", back), "    |");
        assert!(backspace(&mut "    a".to_owned(), (5, 5)).is_none());
        assert!(backspace(&mut "a\n".to_owned(), (2, 2)).is_none());
        assert!(backspace(&mut "    ".to_owned(), (0, 4)).is_none());
    }

    #[test]
    fn a_comment_comes_and_goes() {
        let text = "    ^a\n\n        b|";
        let commented = run(text, comment);
        assert_eq!(commented, "    # ^a\n\n        # b|");
        assert_eq!(run(&commented, comment), text);
        assert_eq!(run("#a|", comment), "a|");
    }
}
