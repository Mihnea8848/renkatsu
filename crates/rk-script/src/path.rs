// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The way through a story to one of its lines, for a game that starts
//! there. Ren'Py's warp (renpy/warp.py) goes back from the line by the
//! statements closest above it. Here the way is the shortest one from the
//! story's start, so it always begins there when the line can be reached.

use std::collections::{HashMap, HashSet, VecDeque};

use crate::ast::{NodeId, NodeKind, Value};
use crate::script::Script;

/// How to get to a statement from every other one.
pub(crate) struct Way {
    to: NodeId,
    /// For each statement it can be reached from: how many statements away
    /// it is, and the one to go on to.
    from: HashMap<NodeId, (usize, NodeId)>,
}

impl Script {
    /// The statement a story played from a line of a file starts at: the
    /// one on that line, or the next one for an empty line or a choice.
    /// None where there is no story, such as in an `init` block or a
    /// screen.
    pub fn statement_at(&self, file: &str, line: u32) -> Option<NodeId> {
        let index = self.files.binary_search_by(|f| (*f.name).cmp(file)).ok()?;
        let story = self.story(index);
        let starts = |id: &NodeId| self.ast.get(*id).loc.line;
        if let Some(on) = story.iter().find(|id| starts(id) == line) {
            return Some(*on);
        }
        let text = self.files[index].source.lines().nth(line.checked_sub(1)? as usize);
        let text = text.unwrap_or_default().trim();
        let before = story.iter().rev().find(|id| starts(id) < line).copied();
        let after = story.iter().find(|id| starts(id) > line).copied();
        if text.is_empty() || text.starts_with('#') {
            return after.or(before);
        }
        // A choice, or `else`: what it leads to.
        if let Some(after) = after.filter(|_| text.ends_with(':')) {
            let opens = |id: &NodeId| {
                let node = self.ast.get(*id);
                let branches = matches!(
                    node.kind,
                    NodeKind::Menu { .. } | NodeKind::Pick { .. } | NodeKind::If { .. }
                );
                let blocks = self.ast.child_blocks(*id);
                branches && node.loc.line < line && blocks.iter().any(|b| b.first() == Some(&after))
            };
            if story.iter().any(opens) {
                return Some(after);
            }
        }
        // The rest of a statement of several lines, unless something that
        // is not story came in between.
        let before = before?;
        let known: HashSet<NodeId> = story.iter().copied().collect();
        let mut all = Vec::new();
        self.walk(&self.tops[index], &mut all, &|_| true);
        let between = |id: &NodeId| (starts(&before) + 1..=line).contains(&starts(id)) && !known.contains(id);
        (!all.iter().any(between)).then_some(before)
    }

    /// The statements of a file that run as the story, in reading order.
    fn story(&self, file: usize) -> Vec<NodeId> {
        let mut out = Vec::new();
        self.walk(&self.tops[file], &mut out, &|kind| {
            !matches!(
                kind,
                NodeKind::Init { .. }
                    | NodeKind::EarlyPython { .. }
                    | NodeKind::Translate { .. }
                    | NodeKind::TranslateBlock { .. }
                    | NodeKind::TranslateString { .. }
                    | NodeKind::Screen { .. }
                    | NodeKind::Style { .. }
                    | NodeKind::Testcase { .. }
                    | NodeKind::Rpy { .. }
            )
        });
        // Every file ends with a return that is not written.
        out.retain(|id| {
            let node = self.ast.get(*id);
            !matches!(node.kind, NodeKind::Return { .. }) || node.loc.text.starts_with("return")
        });
        out
    }

    fn walk(&self, block: &[NodeId], out: &mut Vec<NodeId>, keep: &impl Fn(&NodeKind) -> bool) {
        for id in block {
            if keep(&self.ast.get(*id).kind) {
                out.push(*id);
                for inner in self.ast.child_blocks(*id) {
                    self.walk(inner, out, keep);
                }
            }
        }
    }

    /// The statements that may run after one, as far as the script tells,
    /// the likeliest first.
    fn after(&self, id: NodeId) -> Vec<NodeId> {
        let node = self.ast.get(id);
        let first = |blocks: Vec<&[NodeId]>| blocks.iter().filter_map(|b| b.first().copied()).collect::<Vec<_>>();
        match &node.kind {
            NodeKind::Jump {
                target,
                expression: None,
                ..
            } => self.label(target).into_iter().collect(),
            NodeKind::Call {
                target,
                expression: None,
                ..
            } => self.label(target).into_iter().chain(node.next).collect(),
            NodeKind::Menu { items, .. } => {
                let mut out = first(self.ast.child_blocks(id));
                // With no choice to take, the story goes on.
                if items.iter().all(|i| i.block.is_none()) {
                    out.extend(node.next);
                }
                out
            }
            NodeKind::Pick { .. } => {
                let buttons = crate::hud::leads(&self.ast).into_iter().filter_map(|l| self.label(l));
                first(self.ast.child_blocks(id)).into_iter().chain(buttons).collect()
            }
            NodeKind::If { entries } => {
                let mut out = first(self.ast.child_blocks(id));
                if entries.iter().all(|(condition, _)| condition.is_some()) {
                    out.extend(node.next);
                }
                out
            }
            // Its `next` function chooses.
            NodeKind::User(u) if matches!(u.parsed, Value::Own(_)) => {
                let mut out: Vec<NodeId> = node.next.into_iter().collect();
                out.extend(first(self.ast.child_blocks(id)));
                out
            }
            NodeKind::User(u) if u.name == ["map", "open"] => {
                let labels = crate::place::leads(&self.ast, u).into_iter();
                labels.filter_map(|l| self.label(l)).chain(node.next).collect()
            }
            NodeKind::While { .. } => {
                let mut out = first(self.ast.child_blocks(id));
                out.extend(node.next);
                out
            }
            _ => node.next.into_iter().collect(),
        }
    }

    /// The ways to a statement.
    pub(crate) fn way_to(&self, to: NodeId) -> Way {
        let story: Vec<NodeId> = (0..self.files.len()).flat_map(|f| self.story(f)).collect();
        let mut into: HashMap<NodeId, Vec<NodeId>> = HashMap::new();
        for &id in &story {
            for next in self.after(id) {
                into.entry(next).or_default().push(id);
            }
        }
        let mut from: HashMap<NodeId, (usize, NodeId)> = HashMap::from([(to, (0, to))]);
        let mut left = VecDeque::from([to]);
        while let Some(at) = left.pop_front() {
            let far = from[&at].0 + 1;
            for &id in into.get(&at).into_iter().flatten() {
                from.entry(id).or_insert_with(|| {
                    left.push_back(id);
                    (far, at)
                });
            }
        }
        // Of the choices that are as near, the first.
        let near: Vec<(NodeId, NodeId)> = from
            .iter()
            .filter(|(id, _)| **id != to)
            .filter_map(|(id, (far, _))| {
                let next = self.after(*id).into_iter();
                let best = next.min_by_key(|n| from.get(n).map_or(usize::MAX, |f| f.0))?;
                (from.get(&best)?.0 + 1 == *far).then_some((*id, best))
            })
            .collect();
        for (id, next) in near {
            from.entry(id).and_modify(|f| f.1 = next);
        }
        Way { to, from }
    }

    /// Where the way to a statement begins: the story's start, or else a
    /// label the script itself never goes to, or the one the statement is
    /// under.
    pub(crate) fn way_from(&self, way: &Way) -> NodeId {
        if let Some(start) = self.label("start").filter(|s| way.reaches(*s)) {
            return start;
        }
        let story: Vec<NodeId> = (0..self.files.len()).flat_map(|f| self.story(f)).collect();
        let gone_to: HashSet<NodeId> = story.iter().flat_map(|id| self.after(*id)).collect();
        let label = |id: &&NodeId| matches!(self.ast.get(**id).kind, NodeKind::Label { .. }) && way.reaches(**id);
        let far = |id: &NodeId| way.from.get(id).map_or(usize::MAX, |f| f.0);
        let first = story.iter().filter(label).filter(|id| !gone_to.contains(id));
        if let Some(first) = first.min_by_key(|id| far(id)) {
            return *first;
        }
        let above = story.iter().take_while(|id| **id != way.to).filter(label);
        above.last().copied().unwrap_or(way.to)
    }
}

impl Way {
    pub fn reaches(&self, from: NodeId) -> bool {
        self.from.contains_key(&from)
    }

    /// The statement to go on to from one, on the shortest way.
    pub fn next(&self, at: NodeId) -> Option<NodeId> {
        self.from.get(&at).map(|f| f.1).filter(|_| at != self.to)
    }

    /// Whether the shortest way from a statement leads there without
    /// passing one of `passed` again.
    pub fn is_open(&self, from: NodeId, passed: &HashSet<NodeId>) -> bool {
        let mut at = from;
        loop {
            if passed.contains(&at) {
                return false;
            }
            match self.next(at) {
                Some(next) => at = next,
                None => return at == self.to,
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::statements::Registry;

    fn script(text: &str) -> Script {
        let script = Script::load([("a.rks", text)], &Registry::renkatsu());
        assert!(script.diagnostics.is_empty(), "{:?}", script.diagnostics);
        script
    }

    /// The line played from each line, 0 for none.
    fn lines(text: &str) -> Vec<u32> {
        let script = script(text);
        let line = |n| {
            let at = script.statement_at("a.rks", n)?;
            Some(script.ast.get(at).loc.line)
        };
        (1..=text.lines().count() as u32)
            .map(|n| line(n).unwrap_or(0))
            .collect()
    }

    #[test]
    fn each_line_starts_at_a_statement() {
        let text = "define a = 1\n\nlabel start:\n    # Hello.\n    \"One\"\n    python:\n        x = 1\n        y = 2\n\n    menu:\n        \"What now?\"\n        \"Go\":\n            \"Two\"\n        \"Stay\" if x:\n            \"Three\"\n    if x:\n        \"Four\"\n    else:\n        \"Five\"\n\ninit python:\n    z = 1\n";
        assert_eq!(
            lines(text),
            [0, 3, 3, 5, 5, 6, 6, 6, 10, 10, 10, 13, 13, 15, 15, 16, 17, 19, 19, 19, 0, 0]
        );
    }

    fn way(text: &str, line: u32) -> Vec<u32> {
        let script = script(text);
        let way = script.way_to(script.statement_at("a.rks", line).unwrap());
        let mut at = script.way_from(&way);
        let mut out = vec![script.ast.get(at).loc.line];
        while let Some(next) = way.next(at) {
            at = next;
            out.push(script.ast.get(at).loc.line);
        }
        out
    }

    #[test]
    fn the_way_goes_from_the_start_through_loops_and_calls() {
        // The hub is come back to from below and from above.
        let text = "label shop:\n    \"Shop\"\n    jump hub\nlabel start:\n    \"Hi\"\n    jump hub\nlabel hub:\n    menu:\n        \"Shop\":\n            jump shop\n        \"Talk\":\n            call talk\n            jump hub\nlabel talk:\n    \"Talk\"\n    return\nlabel alone:\n    \"Alone\"\n    jump under\nlabel under:\n    \"Under\"\n";
        assert_eq!(way(text, 2), [4, 5, 6, 7, 8, 10, 1, 2]);
        assert_eq!(way(text, 15), [4, 5, 6, 7, 8, 12, 14, 15]);
        // Nothing leads there from the start.
        assert_eq!(way(text, 21), [17, 18, 19, 20, 21]);
        assert_eq!(way(text, 4), [4]);
    }
}
