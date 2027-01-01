// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the keys do to the text of a story file. Blocks are made of
//! spaces there, and a tab is an error.
//!
//! Selections are two places in the text, counted in characters: where
//! it starts and where the cursor is, in either order.

use rk_script::source::is_word_char;
use rk_script::Inside;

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
/// a colon or between brackets, whose end goes on a line of its own.
pub fn enter(text: &mut String, selection: Selection) -> Selection {
    let (from, to) = (selection.0.min(selection.1), selection.0.max(selection.1));
    let (a, b) = (byte(text, from), byte(text, to));
    let before = &text[line_start(text, a)..a];
    let step = if before.trim_end().ends_with(':') && !before.trim_start().starts_with('#') {
        STEP
    } else {
        0
    };
    let base = spaces(before);
    let open = before.chars().next_back().and_then(closer).filter(|c| !is_quote(*c));
    if open.is_some() && text[b..].chars().next() == open {
        let new = format!("\n{}", " ".repeat(base + STEP));
        text.replace_range(a..b, &format!("{new}\n{}", " ".repeat(base)));
        return (from + new.len(), from + new.len());
    }
    let new = format!("\n{}", " ".repeat(base + step));
    text.replace_range(a..b, &new);
    (from + new.len(), from + new.len())
}

fn is_quote(c: char) -> bool {
    matches!(c, '"' | '\'' | '`')
}

/// What ends what `c` begins.
fn closer(c: char) -> Option<char> {
    match c {
        '(' => Some(')'),
        '[' => Some(']'),
        '{' => Some('}'),
        c if is_quote(c) => Some(c),
        _ => None,
    }
}

/// Puts `new` in the place of the selection.
pub fn insert(text: &mut String, selection: Selection, new: &str) -> Selection {
    let from = selection.0.min(selection.1);
    text.replace_range(byte(text, from)..byte(text, selection.0.max(selection.1)), new);
    let at = from + new.chars().count();
    (at, at)
}

/// A quote or a bracket typed: its other end comes along, goes around
/// what is selected, or is stepped over when it is there. None when it is
/// typed as any other character.
pub fn pair(text: &mut String, selection: Selection, c: char, inside: Inside) -> Option<Selection> {
    let (from, to) = (selection.0.min(selection.1), selection.0.max(selection.1));
    let (a, b) = (byte(text, from), byte(text, to));
    let end = closer(c);
    if from != to {
        let end = end?;
        text.insert(b, end);
        text.insert(a, c);
        return Some((selection.0 + 1, selection.1 + 1));
    }
    if inside == Inside::Comment {
        return None;
    }
    let (before, after) = (&text[..a], text[a..].chars().next());
    if after == Some(c) {
        let line = &text[line_start(text, a)..];
        let line = line.split('\n').next().unwrap_or_default();
        let count = |c: char| line.matches(c).count();
        let over = match c {
            ')' => count(')') >= count('('),
            ']' => count(']') >= count('['),
            '}' => count('}') >= count('{'),
            c => inside == Inside::Quotes(c),
        };
        if over {
            return Some((from + 1, from + 1));
        }
    }
    let end = end?;
    let free = match (after, inside) {
        (None, _) => true,
        (Some(q), Inside::Quotes(own)) if q == own => true,
        (Some(q), _) => q.is_whitespace() || ")]}:,;.=".contains(q),
    };
    if is_quote(c) {
        if inside != Inside::Code || !free {
            return None;
        }
        // The third one begins a text over some lines.
        if before.ends_with(&String::from(c).repeat(2)) {
            text.insert_str(a, &String::from(c).repeat(4));
            return Some((from + 1, from + 1));
        }
        // `f"..."` and the like, but nothing at the end of another word.
        let word = &before[before.trim_end_matches(is_word_char).len()..];
        if !matches!(word.to_lowercase().as_str(), "" | "f" | "r" | "b" | "u" | "rb" | "fr") {
            return None;
        }
    } else if !free || inside != Inside::Code && c == '(' {
        // What is said may have a lone bracket.
        return None;
    }
    text.insert(a, end);
    text.insert(a, c);
    Some((from + 1, from + 1))
}

/// Backspace between a quote or a bracket and its end takes both.
pub fn unpair(text: &mut String, selection: Selection, inside: Inside) -> Option<Selection> {
    let at = byte(text, selection.1);
    let before = text[..at].chars().next_back()?;
    let end = closer(before)?;
    let own = !is_quote(before) || inside == Inside::Quotes(before);
    if selection.0 != selection.1 || !text[at..].starts_with(end) || !own {
        return None;
    }
    text.replace_range(at - 1..at + 1, "");
    Some((selection.1 - 1, selection.1 - 1))
}

/// Backspace and Delete: what is selected, or what `way` goes over.
pub fn erase(text: &mut String, selection: Selection, way: Way, words: bool) -> Selection {
    let selection = match selection.0 == selection.1 {
        true => (selection.1, step(text, selection.1, way, words)),
        false => selection,
    };
    insert(text, selection, "")
}

/// Where a cursor goes.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Way {
    Left,
    Right,
    Up,
    Down,
    Home,
    End,
}

/// The place a step away from a character, over a word with `words`.
pub fn step(text: &str, at: usize, way: Way, words: bool) -> usize {
    let b = byte(text, at);
    let start = line_start(text, b);
    let line = |start: usize| text[start..].split('\n').next().unwrap_or_default();
    let count = |t: &str| t.chars().count();
    let column = count(&text[start..b]);
    let word = |chars: &mut dyn Iterator<Item = char>| {
        let mut n = 0;
        let mut on = false;
        for c in chars {
            if on && !is_word_char(c) || c == '\n' && n > 0 {
                break;
            }
            on |= is_word_char(c);
            n += 1;
        }
        n
    };
    match way {
        Way::Left if words => at - word(&mut text[..b].chars().rev()),
        Way::Right if words => at + word(&mut text[b..].chars()),
        Way::Left => at.saturating_sub(1),
        Way::Right => at + usize::from(b < text.len()),
        Way::Home if words => 0,
        Way::End if words => count(text),
        // The first letter, and then where the line starts.
        Way::Home => {
            let first = spaces(line(start));
            at - column + if column == first { 0 } else { first }
        }
        Way::End => at + count(&line(start)[b - start..]),
        Way::Up if start == 0 => 0,
        Way::Up => {
            let above = count(line(line_start(text, start - 1)));
            at - column - 1 - above + column.min(above)
        }
        Way::Down => {
            let end = at + count(&line(start)[b - start..]);
            match text[b..].find('\n') {
                Some(n) => end + 1 + column.min(count(line(b + n + 1))),
                None => end,
            }
        }
    }
}

/// The characters of the lines of a selection, their last line break
/// included when there is one.
pub fn whole(text: &str, selection: Selection) -> Selection {
    let starts = lines(text, selection);
    let last = starts[starts.len() - 1];
    let end = text[last..].find('\n').map_or(text.len(), |n| last + n + 1);
    let from = text[..starts[0]].chars().count();
    (from, from + text[starts[0]..end].chars().count())
}

/// Ctrl+Shift+K: the lines of the selection go.
pub fn delete_lines(text: &mut String, selection: Selection) -> Selection {
    let (from, to) = whole(text, selection);
    let (a, b) = (byte(text, from), byte(text, to));
    // The last line takes the break before it along.
    let last = !text[a..b].ends_with('\n') && a > 0;
    text.replace_range(a - usize::from(last)..b, "");
    let at = from.min(text.chars().count());
    let start = text[..byte(text, at)].chars().rev().take_while(|c| *c != '\n').count();
    (at - start, at - start)
}

/// Alt+Up and Alt+Down: the lines of the selection change places with the
/// one before or after them. With `copy`, a copy of them comes there.
pub fn move_lines(text: &mut String, selection: Selection, down: bool, copy: bool) -> Selection {
    let (from, to) = whole(text, selection);
    let (a, b) = (byte(text, from), byte(text, to));
    let own = text[a..b].trim_end_matches('\n').to_owned();
    let open = !text[a..b].ends_with('\n');
    let count = own.chars().count() + 1;
    let by = |n: isize| {
        let go = |at: usize| at.checked_add_signed(n).unwrap_or(0);
        (go(selection.0), go(selection.1))
    };
    if copy {
        text.insert_str(a, &format!("{own}\n"));
        return if down { by(count as isize) } else { selection };
    }
    if down {
        if open {
            return selection;
        }
        let end = text[b..].find('\n').map_or(text.len(), |n| b + n);
        // The empty end of the text is no line.
        if b == text.len() {
            return selection;
        }
        let next = text[b..end].to_owned();
        text.replace_range(a..end, &format!("{next}\n{own}"));
        by(next.chars().count() as isize + 1)
    } else {
        if a == 0 {
            return selection;
        }
        let before = line_start(text, a - 1);
        let over = text[before..a - 1].to_owned();
        let end = if open { b } else { b - 1 };
        text.replace_range(before..end, &format!("{own}\n{over}"));
        by(-(over.chars().count() as isize + 1))
    }
}

/// Ctrl+Enter: a new line after the one the cursor is in.
pub fn line_after(text: &mut String, selection: Selection) -> Selection {
    let end = step(text, selection.1, Way::End, false);
    enter(text, (end, end))
}

/// Text from elsewhere, with the breaks and spaces of a story file.
pub fn clean(text: &str) -> String {
    text.replace("\r\n", "\n").replace('\r', "\n").replace('\t', "    ")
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

    /// What typing these characters makes of a text.
    fn typed(text: &str, chars: &str) -> String {
        let registry = rk_script::Registry::renkatsu();
        chars.chars().fold(text.to_owned(), |text, c| {
            run(&text, |text, s| {
                let at = byte(text, s.0.min(s.1));
                let inside = rk_script::inside(text, at, &registry);
                pair(text, s, c, inside).unwrap_or_else(|| insert(text, s, &c.to_string()))
            })
        })
    }

    #[test]
    fn quotes_and_brackets_close_themselves() {
        assert_eq!(typed("|", "f(\"a\", [1])"), "f(\"a\", [1])|");
        assert_eq!(typed("|", "f("), "f(|)");
        assert_eq!(
            typed("r |", "\"It's {b}[points]{/b} (so\" with"),
            "r \"It's {b}[points]{/b} (so\" with|"
        );
        assert_eq!(typed("r |", "\"[po"), "r \"[po|]\"");
        assert_eq!(typed("$ x = |", "\"\"\"a"), "$ x = \"\"\"a|\"\"\"");
        assert_eq!(typed("$ x = |", "f\"a"), "$ x = f\"a|\"");
        // Not before a word, after one, or in a comment.
        assert_eq!(typed("|word", "("), "(|word");
        assert_eq!(typed("# it|", "'s \"("), "# it's \"(|");
        assert_eq!(typed("$ a = f(g(1|)", ")"), "$ a = f(g(1)|)");
        // Around what is selected.
        assert_eq!(typed("a ^é b| c", "\""), "a \"^é b|\" c");
        assert_eq!(typed("|é b^ c", "("), "(|é b^) c");
        assert_eq!(typed("^a|", "x"), "x|");
    }

    #[test]
    fn a_pair_goes_with_its_start() {
        let back = |text: &mut String, s: Selection| {
            let inside = rk_script::inside(text, byte(text, s.1), &rk_script::Registry::renkatsu());
            unpair(text, s, inside).unwrap_or_else(|| erase(text, s, Way::Left, false))
        };
        assert_eq!(run("f(|)", back), "f|");
        assert_eq!(run("r \"|\"", back), "r |");
        assert_eq!(run("r \"a\"|\"b\"", back), "r \"a|\"b\"");
        assert_eq!(run("é|", back), "|");
        assert_eq!(run("f(|)", enter), "f(\n    |\n)");
        assert_eq!(run("a one_two |b", |t, s| erase(t, s, Way::Left, true)), "a |b");
        assert_eq!(run("a| one b", |t, s| erase(t, s, Way::Right, true)), "a| b");
    }

    #[test]
    fn lines_move_and_are_copied() {
        let go = |down, copy| move |text: &mut String, s: Selection| move_lines(text, s, down, copy);
        assert_eq!(run("a\n  b|é\nc", go(true, false)), "a\nc\n  b|é");
        assert_eq!(run("a\n  b|é\nc", go(false, false)), "  b|é\na\nc");
        assert_eq!(run("a\n^b\nc|\nd\n", go(true, false)), "a\nd\n^b\nc|\n");
        assert_eq!(run("a\nb|", go(false, false)), "b|\na");
        assert_eq!(run("a|\nb", go(false, false)), "a|\nb");
        assert_eq!(run("a\nb|\n", go(true, false)), "a\nb|\n");
        assert_eq!(run("a|b\nc", go(true, true)), "ab\na|b\nc");
        assert_eq!(run("a\nb|", go(true, true)), "a\nb\nb|");
        assert_eq!(run("a\n^b\nc|", go(false, true)), "a\n^b\nc|\nb\nc");
        assert_eq!(run("a\nb|b\nc", delete_lines), "a\n|c");
        assert_eq!(run("a\nbb|", delete_lines), "|a");
        assert_eq!(run("a|", delete_lines), "|");
        assert_eq!(run("label a:|x\nb", line_after), "label a:x\n|\nb");
        assert_eq!(whole("a\nbc\nd", (3, 3)), (2, 5));
    }

    #[test]
    fn a_cursor_goes_by_letters_words_and_lines() {
        let go = |way, words| {
            move |text: &mut String, s: Selection| {
                let at = step(text, s.1, way, words);
                (at, at)
            }
        };
        assert_eq!(run("aé bc|\nd", go(Way::Left, true)), "aé |bc\nd");
        assert_eq!(run("|aé bc\nd", go(Way::Right, true)), "aé| bc\nd");
        assert_eq!(run("ab|\n", go(Way::Right, true)), "ab\n|");
        assert_eq!(run("    ab|", go(Way::Home, false)), "    |ab");
        assert_eq!(run("    |ab", go(Way::Home, false)), "|    ab");
        assert_eq!(run("abc|d\nx\nabcd", go(Way::Down, false)), "abcd\nx|\nabcd");
        assert_eq!(run("ab\nx|\nabcd", go(Way::Up, false)), "a|b\nx\nabcd");
        assert_eq!(run("a|b", go(Way::Up, false)), "|ab");
        assert_eq!(run("a|b", go(Way::Down, false)), "ab|");
        assert_eq!(run("a|b\nc", go(Way::End, false)), "ab|\nc");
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
