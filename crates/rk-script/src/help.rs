// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Help with a script's errors: what was likely meant, and the changes
//! that put it right, for an editor to offer. Nothing here runs a script.

use std::sync::Arc;

use crate::highlight::CLAUSES;
use crate::lexer::{Lexer, PyExpr};
use crate::source::{is_word_char, Diagnostic, Fix, Span};
use crate::statements::Registry;

/// How many letters must change to turn `a` into `b`; two neighbours that
/// changed places count as one.
pub(crate) fn distance(a: &str, b: &str) -> usize {
    let (a, b): (Vec<char>, Vec<char>) = (a.chars().collect(), b.chars().collect());
    let mut before: Vec<usize> = Vec::new();
    let mut last: Vec<usize> = (0..=b.len()).collect();
    for i in 1..=a.len() {
        let mut row = vec![i; b.len() + 1];
        for j in 1..=b.len() {
            let change = last[j - 1] + usize::from(a[i - 1] != b[j - 1]);
            row[j] = change.min(last[j] + 1).min(row[j - 1] + 1);
            if i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] {
                row[j] = row[j].min(before[j - 2] + 1);
            }
        }
        before = std::mem::replace(&mut last, row);
    }
    last[b.len()]
}

/// The word that `word` was likely meant to be, if one is close enough.
pub fn closest<'a>(word: &str, among: impl IntoIterator<Item = &'a str>) -> Option<&'a str> {
    let lower = word.to_lowercase();
    let limit = match word.chars().count() {
        0..=2 => 0,
        3..=4 => 1,
        5..=8 => 2,
        _ => 3,
    };
    among
        .into_iter()
        .filter(|w| *w != word)
        .map(|w| (distance(&lower, &w.to_lowercase()), w))
        .filter(|(d, _)| *d <= limit)
        .min()
        .map(|(_, w)| w)
}

/// Adds the word likely meant to an error about the one at `span`.
pub(crate) fn suggest<'a>(mut d: Diagnostic, word: &str, among: impl IntoIterator<Item = &'a str>) -> Diagnostic {
    if let Some(near) = closest(word, among) {
        d.message += &format!(" Did you mean '{near}'?");
        d.fixes.insert(0, Fix::new(format!("Change to '{near}'"), d.span, near));
    }
    d
}

/// A word that is none of those that may be here.
pub(crate) fn choice(l: &Lexer<'_>, words: &[&str]) -> Diagnostic {
    let all = words.join(", ");
    match l.here() {
        None if words.len() == 1 => l.error(format!("'{all}' is missing here.")),
        None => l.error(format!("One of these is missing here: {all}.")),
        Some(word) if words.len() == 1 => suggest(
            l.error(format!("Only '{all}' may come here, not '{word}'.")),
            word,
            [words[0]],
        ),
        Some(word) => suggest(
            l.error(format!("'{word}' is not one of the choices here: {all}.")),
            word,
            words.iter().copied(),
        ),
    }
}

/// More on a line that is already complete.
pub(crate) fn too_much(l: &Lexer<'_>) -> Diagnostic {
    let word = l.here().unwrap_or_default();
    let d = l.error(format!("The statement is complete before '{word}'."));
    suggest(d, word, CLAUSES.iter().copied())
}

/// A colon that is not there.
pub(crate) fn colon(l: &Lexer<'_>) -> Diagnostic {
    let at = l.end();
    let mut d = l.error("This line needs a colon at its end.");
    d.span = at;
    d.fixes.push(Fix::new("Add the colon", at, ":"));
    d
}

/// A line that is no statement and that nobody says. The lexer is at its
/// start.
pub(crate) fn no_statement(l: &mut Lexer<'_>, registry: &Registry) -> Diagnostic {
    l.set_pos(0);
    let Some(first) = l.here().map(str::to_owned) else {
        return l.error("This line is not a statement.");
    };
    let whole = l.error("");
    let text = l.text().trim();
    let after = text.strip_prefix(first.as_str()).unwrap_or_default().trim_start();
    if first.starts_with(['"', '\'', '`']) {
        l.set_pos(first.len());
        return too_much(l);
    }
    if !first.starts_with(is_word_char) {
        return l.error(format!("A line cannot start with '{first}'."));
    }
    if first == "else" || first == "elif" {
        return l.error(format!(
            "'{first}' belongs to an 'if' above it, with the same indentation, and there is none."
        ));
    }
    // `points += 1`, `points.append(2)`, `play()`.
    let rest = after.trim_start_matches(|c| is_word_char(c) || c == '.').trim_start();
    let name = after.starts_with('.') || rest.len() == after.len();
    let sets = ["=", "+=", "-=", "*=", "/=", "|="].iter().any(|s| rest.starts_with(s));
    if name && ((sets && !rest.starts_with("==")) || (rest.starts_with('(') && !text.ends_with(':'))) {
        let mut d = l.error("This is Python. A line of Python starts with '$'.");
        d.fixes
            .push(Fix::new("Add the '$'", Span::at(whole.span.start as usize), "$ "));
        return d;
    }
    if after == ":" {
        let mut d = l.error(format!("'{first}' is not a statement. Is it meant to be a label?"));
        let start = Span::at(whole.span.start as usize);
        d.fixes.push(Fix::new("Make it a label", start, "label "));
        return d;
    }
    let words = registry.first_words();
    let d = l.error(format!("'{first}' is not a statement."));
    if closest(&first, words.iter().copied()).is_some() {
        return suggest(d, &first, words);
    }
    if !after.is_empty() && !after.contains(['"', '\'', '`']) {
        let mut d = d;
        d.message += &format!(" If this is something '{first}' says, it needs quotes.");
        l.set_pos(first.len());
        let start = l.error("").span.start as usize;
        let edits = vec![(Span::at(start), "\"".to_owned()), (l.end(), "\"".to_owned())];
        d.fixes.push(Fix {
            label: "Put it in quotes".into(),
            edits,
        });
        return d;
    }
    d
}

/// A quote or a bracket that opens at `at` and is not closed.
pub(crate) fn not_closed(file: &Arc<str>, source: &str, line: u32, at: usize) -> Diagnostic {
    let c = source[at..].chars().next().unwrap_or('"');
    let (what, close) = match c {
        '(' => ("bracket", ")"),
        '[' => ("bracket", "]"),
        '{' => ("bracket", "}"),
        '\'' => ("quote", "'"),
        '`' => ("quote", "`"),
        _ => ("quote", "\""),
    };
    let triple = close.repeat(3);
    let close = if source[at..].starts_with(&triple) {
        &triple
    } else {
        close
    };
    let mut d = Diagnostic::new(
        file.clone(),
        line,
        Span::new(at, at + c.len_utf8()),
        format!("The {what} that opens here is not closed."),
    );
    let rest = source[at..].split('\n').next().unwrap_or_default().trim_end();
    // A colon at the end belongs to the statement, not to the text.
    let rest = rest.strip_suffix(':').filter(|r| r.len() > 1).unwrap_or(rest);
    d.fixes.push(Fix::new(
        format!("Add the closing {what}"),
        Span::at(at + rest.len()),
        close,
    ));
    d
}

/// Errors in a line that a text goes on from are likely about its quote,
/// which was not closed.
pub(crate) fn open_quotes(file: &crate::ScriptFile, diagnostics: &mut Vec<Diagnostic>) {
    fn find(lines: &[crate::Line], number: u32) -> Option<&crate::Line> {
        let at = lines.partition_point(|l| l.number <= number).checked_sub(1)?;
        let line = &lines[at];
        if line.number == number {
            return Some(line);
        }
        find(&line.block, number)
    }
    let mut last = None;
    diagnostics.retain_mut(|d| {
        let Some(line) = find(&file.lines, d.line) else {
            return true;
        };
        let start = line.span.start as usize;
        let text = &file.source[start..line.span.end as usize];
        let Some(open) = spanning(text).map(|n| start + n).filter(|n| *n < d.span.start as usize) else {
            return true;
        };
        let number = line.number + file.source[start..open].matches('\n').count() as u32;
        *d = not_closed(&file.name, &file.source, number, open);
        // One is enough for a line.
        last.replace(open) != Some(open)
    });
}

/// Where the first text in simple quotes that goes on over a line starts.
fn spanning(text: &str) -> Option<usize> {
    let mut chars = text.char_indices().peekable();
    while let Some((at, c)) = chars.next() {
        match c {
            '#' => while chars.next_if(|(_, c)| *c != '\n').is_some() {},
            '"' | '\'' | '`' => {
                let triple = String::from(c).repeat(3);
                if text[at..].starts_with(&triple) {
                    let end = text[at + 3..].find(&triple)? + at + 6;
                    while chars.next_if(|(i, _)| *i < end).is_some() {}
                    continue;
                }
                let mut over = false;
                while let Some((_, d)) = chars.next() {
                    match d {
                        '\\' => {
                            chars.next();
                        }
                        '\n' => over = true,
                        d if d == c => break,
                        _ => {}
                    }
                }
                if over {
                    return Some(at);
                }
            }
            _ => {}
        }
    }
    None
}

/// The problem of a condition with `=` where `==` was meant.
pub(crate) fn equals(l: &Lexer<'_>, e: &PyExpr) -> Option<Diagnostic> {
    let at = e.span.start as usize + sets(&e.text)?;
    let mut d = l.error("'=' sets a value. To compare two values, use '=='.");
    d.span = Span::new(at, at + 1);
    d.fixes.push(Fix::new("Change to '=='", d.span, "=="));
    Some(d)
}

/// The place of that `=` in the text.
fn sets(condition: &str) -> Option<usize> {
    let mut depth = 0;
    let mut quote = None;
    let mut before = ' ';
    let mut chars = condition.char_indices().peekable();
    while let Some((at, c)) = chars.next() {
        match (quote, c) {
            (Some(_), '\\') => {
                chars.next();
            }
            (Some(q), c) if q == c => quote = None,
            (Some(_), _) => {}
            (None, '"' | '\'') => quote = Some(c),
            (None, '(' | '[' | '{') => depth += 1,
            (None, ')' | ']' | '}') => depth -= 1,
            (None, '=') if depth == 0 => {
                let twice = chars.next_if(|(_, c)| *c == '=').is_some();
                if !twice && !"<>!:=".contains(before) {
                    return Some(at);
                }
            }
            _ => {}
        }
        before = c;
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::Script;

    /// What is wrong with a script, where, and what the first fix makes of it.
    fn help(source: &str) -> Vec<(u32, String, String, Option<String>)> {
        let script = Script::load([("a.rks", source)], &Registry::renkatsu());
        let all = script.diagnostics.iter().cloned().chain(script.lint());
        all.map(|d| {
            let marked = source[d.span.start as usize..d.span.end as usize].to_owned();
            (
                d.line,
                d.message.clone(),
                marked,
                d.fixes.first().map(|f| f.apply(source)),
            )
        })
        .collect()
    }

    #[track_caller]
    fn check(source: &str, line: u32, message: &str, marked: &str, fixed: Option<&str>) {
        let all = help(source);
        assert_eq!(all.len(), 1, "{all:#?}");
        let (l, m, w, f) = &all[0];
        assert_eq!(
            (*l, m.as_str(), w.as_str(), f.as_deref()),
            (line, message, marked, fixed)
        );
        if let Some(fixed) = fixed {
            assert_eq!(help(fixed), [], "the fix leaves nothing wrong");
        }
    }

    #[test]
    fn a_word_close_to_a_statement_is_offered() {
        check(
            "label a:\n    shwo eileen happy\n",
            2,
            "'shwo' is not a statement. Did you mean 'show'?",
            "shwo",
            Some("label a:\n    show eileen happy\n"),
        );
        check(
            "label a:\n    play music \"a.ogg\" fadein 1 fadeuot 2\n",
            2,
            "The statement is complete before 'fadeuot'. Did you mean 'fadeout'?",
            "fadeuot",
            Some("label a:\n    play music \"a.ogg\" fadein 1 fadeout 2\n"),
        );
        assert_eq!(closest("r", ["e", "return"]), None);
        assert_eq!(closest("Start", ["start", "stark"]), Some("start"));
    }

    #[test]
    fn what_is_said_without_quotes_gets_them() {
        check(
            "define r = 1\nlabel a:\n    r Hello there!  # hi\n",
            3,
            "'r' is not a statement. If this is something 'r' says, it needs quotes.",
            "r",
            Some("define r = 1\nlabel a:\n    r \"Hello there!\"  # hi\n"),
        );
    }

    #[test]
    fn python_gets_its_dollar() {
        let message = "This is Python. A line of Python starts with '$'.";
        check(
            "label a:\n    points += 1\n",
            2,
            message,
            "points",
            Some("label a:\n    $ points += 1\n"),
        );
        check(
            "label a:\n    b.go(1)\n",
            2,
            message,
            "b",
            Some("label a:\n    $ b.go(1)\n"),
        );
    }

    #[test]
    fn a_missing_colon_is_added() {
        let message = "This line needs a colon at its end.";
        check("label a\n    pass\n", 1, message, "", Some("label a:\n    pass\n"));
        check(
            "if x > 1  # b\n    pass\n",
            1,
            message,
            "",
            Some("if x > 1:  # b\n    pass\n"),
        );
        check(
            "if x:\n    pass\nelse\n    pass\n",
            3,
            message,
            "",
            Some("if x:\n    pass\nelse:\n    pass\n"),
        );
        check(
            "start:\n    pass\n",
            1,
            "'start' is not a statement. Is it meant to be a label?",
            "start",
            Some("label start:\n    pass\n"),
        );
    }

    #[test]
    fn a_quote_left_open_is_found_where_it_opens() {
        let message = "The quote that opens here is not closed.";
        // The rest of the script is read all the same.
        check(
            "label a:\n    \"Hi.\n    jump b\nlabel b:\n    \"Yes.\"\n    return\n",
            2,
            message,
            "\"",
            Some("label a:\n    \"Hi.\"\n    jump b\nlabel b:\n    \"Yes.\"\n    return\n"),
        );
        check(
            "label a:\n    \"One.\"\n    \"Two.\n",
            3,
            message,
            "\"",
            Some("label a:\n    \"One.\"\n    \"Two.\"\n"),
        );
        check(
            "menu:\n    \"Go:\n        pass\n",
            2,
            message,
            "\"",
            Some("menu:\n    \"Go\":\n        pass\n"),
        );
        check(
            "$ a = go(1\nlabel b:\n    jump b\n",
            1,
            "The bracket that opens here is not closed.",
            "(",
            Some("$ a = go(1)\nlabel b:\n    jump b\n"),
        );
    }

    #[test]
    fn indentation_is_put_right() {
        check(
            "if x:\n\"Hi.\"\n",
            1,
            "The if statement needs lines under it, further in.",
            "",
            Some("if x:\n    \"Hi.\"\n"),
        );
        check(
            "label a:\n    \"Hi.\"\n        \"Yo.\"\n        \"Ho.\"\n",
            3,
            "This line is further in than the one above it, which takes no lines under it.",
            "\"Yo.\"",
            Some("label a:\n    \"Hi.\"\n    \"Yo.\"\n    \"Ho.\"\n"),
        );
        check(
            "label a:\n    \"Hi.\"\n  \"Yo.\"\n",
            3,
            "This line does not line up with the ones before it.",
            "  ",
            Some("label a:\n    \"Hi.\"\n    \"Yo.\"\n"),
        );
        check(
            "label a:\n\t\"Hi.\"\n",
            2,
            "This line has a tab. Scripts are indented with spaces.",
            "\t",
            Some("label a:\n    \"Hi.\"\n"),
        );
    }

    #[test]
    fn a_condition_compares() {
        check(
            "if a = \"=\" and b == 2:\n    pass\n",
            1,
            "'=' sets a value. To compare two values, use '=='.",
            "=",
            Some("if a == \"=\" and b == 2:\n    pass\n"),
        );
        assert_eq!(sets("a >= 1 and b != 2 or f(x=1)"), None);
    }

    #[test]
    fn names_that_are_nowhere_are_found_across_scripts() {
        let a = "label start:\n    jump gaet\n    r \"Hi.\"\n";
        let b = "define e = Character(\"E\")\nlabel gate:\n    e \"Hi.\"\n    return\n";
        let script = Script::load([("a.rks", a), ("b.rks", b)], &Registry::renkatsu());
        assert_eq!(script.diagnostics, []);
        let found = script.lint();
        let texts: Vec<_> = found.iter().map(|d| (&*d.file, d.line, d.message.as_str())).collect();
        assert_eq!(
            texts,
            [
                ("a.rks", 2, "No label is named 'gaet'. Did you mean 'gate'?"),
                ("a.rks", 3, "No character is defined as 'r'."),
            ]
        );
        assert!(found.iter().all(|d| d.warning));
        assert_eq!(found[0].fixes[0].apply(a), a.replace("gaet", "gate"));
        assert_eq!(found[0].fixes[1].apply(a), format!("{a}\nlabel gaet:\n    return\n"));
        assert_eq!(found[1].fixes[0].apply(a), format!("define r = Character(\"R\")\n{a}"));
    }
}
