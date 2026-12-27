// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A project's script: all its files, with one label namespace over all
//! of them, as in Ren'Py. `jump` and `call` name a label, never a file.
//!
//! Files load in the order of their names, as Ren'Py loads its own. A
//! label defined twice is an error, as in Ren'Py (renpy/script.py); so is
//! a say line `id` used twice.

use std::collections::{BTreeSet, HashMap};
use std::sync::{Arc, OnceLock};

use crate::ast::{Ast, Loc, NodeId, NodeKind};
use crate::help::closest;
use crate::ids::StmtId;
use crate::line_ids::{line_ids, LineId};
use crate::lint::{self, Missing, ProjectNames};
use crate::own::{self, OwnStatement};
use crate::parser::parse_file;
use crate::source::{is_word_char, Diagnostic, Fix, Span};
use crate::statements::Registry;
use crate::ScriptFile;

/// A project's script files, read and indexed.
#[derive(Clone, Debug)]
pub struct Script {
    pub ast: Ast,
    /// The files, in the order of their names.
    pub files: Vec<ScriptFile>,
    /// Each file's statements, in the same order.
    pub tops: Vec<Vec<NodeId>>,
    labels: HashMap<String, NodeId>,
    ids: HashMap<StmtId, NodeId>,
    /// The names Ren'Py gives the lines, made when first asked for.
    lines: OnceLock<HashMap<NodeId, LineId>>,
    /// The statements the project adds.
    pub own: Vec<OwnStatement>,
    /// Errors from reading the files and from indexing them.
    pub diagnostics: Vec<Diagnostic>,
}

impl Script {
    /// Reads and indexes `files`, each a name and its text. Names are as
    /// the project shows them, such as `Story/start.rks`. Python files
    /// among them (`.py`) are only looked at for the statements they add.
    pub fn load<N, S>(files: impl IntoIterator<Item = (N, S)>, registry: &Registry) -> Script
    where
        N: Into<String>,
        S: AsRef<str>,
    {
        let mut files: Vec<(String, S)> = files.into_iter().map(|(n, s)| (n.into(), s)).collect();
        files.sort_by(|a, b| a.0.cmp(&b.0));
        let (python, files): (Vec<_>, Vec<_>) = files.into_iter().partition(|(name, _)| name.ends_with(".py"));

        let mut script = Script {
            ast: Ast::default(),
            files: Vec::new(),
            tops: Vec::new(),
            labels: HashMap::new(),
            ids: HashMap::new(),
            lines: OnceLock::new(),
            own: Vec::new(),
            diagnostics: Vec::new(),
        };
        let read = files
            .into_iter()
            .map(|(name, source)| ScriptFile::read(&name, source.as_ref()));
        let files: Vec<ScriptFile> = read.collect();
        for file in &files {
            own::in_script(file, &mut script.own, &mut script.diagnostics);
        }
        for (name, source) in &python {
            let (name, source) = (Arc::from(name.as_str()), source.as_ref());
            own::in_python(&name, source, 0..source.len(), &mut script.own, &mut script.diagnostics);
        }
        let with_own;
        let registry = if script.own.is_empty() {
            registry
        } else {
            with_own = registry.with_own(&script.own);
            &with_own
        };
        for file in files {
            let parsed = parse_file(&mut script.ast, registry, &file);
            script.diagnostics.extend(parsed.diagnostics);
            script.files.push(file);
            script.tops.push(parsed.top);
        }
        script.index();
        script
    }

    /// The nodes in reading order: file by file, each statement before
    /// the blocks inside it.
    pub(crate) fn reading_order(&self) -> Vec<NodeId> {
        fn walk(ast: &Ast, block: &[NodeId], out: &mut Vec<NodeId>) {
            for id in block {
                out.push(*id);
                for b in ast.child_blocks(*id) {
                    walk(ast, b, out);
                }
            }
        }
        let mut out = Vec::with_capacity(self.ast.nodes.len());
        for top in &self.tops {
            walk(&self.ast, top, &mut out);
        }
        out
    }

    /// The name Ren'Py gives a say line.
    pub fn line_id(&self, id: NodeId) -> Option<&LineId> {
        let all = || self.tops.iter().flat_map(|top| line_ids(&self.ast, top)).collect();
        self.lines.get_or_init(all).get(&id)
    }

    fn index(&mut self) {
        let order = self.reading_order();
        // Labels first. Statements under a label defined twice are not
        // reported again for their ids.
        let mut twice = std::collections::HashSet::new();
        let labels = order.iter().filter_map(|id| self.ast.get(*id).kind.label());
        let labels = labels.map(str::to_owned);
        let names: std::collections::HashSet<String> = labels.collect();
        for &id in &order {
            let node = self.ast.get(id);
            let Some(name) = node.kind.label() else {
                continue;
            };
            if let Some(old) = self.labels.get(name) {
                let old = &self.ast.get(*old).loc;
                let place = if old.file == node.loc.file {
                    format!("on line {}", old.line)
                } else {
                    format!("in {}, line {}", old.file, old.line)
                };
                let span = self.place(&node.loc, name);
                let message = format!("The label '{name}' is already {place}.");
                let mut d = Diagnostic::new(node.loc.file.clone(), node.loc.line, span, message);
                let free = (2..)
                    .map(|n| format!("{name}_{n}"))
                    .find(|n| !names.contains(n.as_str()));
                if let Some(free) = free {
                    d.fixes.push(Fix::new(format!("Rename it to '{free}'"), span, free));
                }
                self.diagnostics.push(d);
                twice.insert(name.to_owned());
                continue;
            }
            self.labels.insert(name.to_owned(), id);
            self.ids.insert(node.id.clone(), id);
        }
        for &id in &order {
            let node = self.ast.get(id);
            if node.kind.label().is_some() {
                continue;
            }
            if let Some(old) = self.ids.get(&node.id) {
                if node.id.label().is_some_and(|l| twice.contains(l)) {
                    continue;
                }
                let old = &self.ast.get(*old).loc;
                let what = match &node.kind {
                    NodeKind::Say {
                        identifier: Some(i), ..
                    } => format!("The id '{i}'"),
                    _ => format!("The statement's id '{}'", node.id),
                };
                self.diagnostics.push(Diagnostic::new(
                    node.loc.file.clone(),
                    node.loc.line,
                    node.loc.span,
                    format!("{what} is already used in {}, line {}.", old.file, old.line),
                ));
                continue;
            }
            self.ids.insert(node.id.clone(), id);
        }
    }

    /// Chains, names and indexes the statements again, once the project's
    /// own statements have read what is in them. Returns what is wrong
    /// with them now.
    pub(crate) fn read_again(&mut self) -> Vec<Diagnostic> {
        for (file, top) in self.files.iter().zip(&self.tops) {
            self.ast.chain_block(top, None);
            crate::ids::assign_ids(&mut self.ast, top, &file.name);
        }
        self.labels.clear();
        self.ids.clear();
        let before = std::mem::take(&mut self.diagnostics);
        self.index();
        std::mem::replace(&mut self.diagnostics, before)
    }

    /// The label named `name`.
    pub fn label(&self, name: &str) -> Option<NodeId> {
        self.labels.get(name).copied()
    }

    pub(crate) fn labels(&self) -> impl Iterator<Item = (&str, NodeId)> {
        self.labels.iter().map(|(name, id)| (name.as_str(), *id))
    }

    pub fn has_label(&self, name: &str) -> bool {
        self.labels.contains_key(name)
    }

    /// All label names.
    pub fn label_names(&self) -> impl Iterator<Item = &str> {
        self.labels.keys().map(String::as_str)
    }

    /// The statement with the id `id`.
    pub fn node(&self, id: &StmtId) -> Option<NodeId> {
        self.ids.get(id).copied()
    }

    /// Checks the script as Ren'Py's lint does: `jump` and `call` to
    /// labels that do not exist, Renkatsu statements naming characters no
    /// `actor` declares, and `show` of an actor with attributes it lacks.
    pub fn lint(&self) -> Vec<Diagnostic> {
        self.lint_with(None).0
    }

    /// The label to start at to play from `scene` (its name in lower
    /// case): the one that opens the scene soonest, the first in the
    /// script among equals.
    pub fn label_showing(&self, scene: &str) -> Option<&str> {
        // How many statements into the label the scene shows, and where the
        // label is in the script.
        let mut best: Option<(usize, NodeId, &str)> = None;
        for (name, id) in &self.labels {
            let Some(at) = self.first_scene(*id, scene) else {
                continue;
            };
            if best.is_none_or(|b| (at, *id) < (b.0, b.1)) {
                best = Some((at, *id, name));
            }
        }
        best.map(|(_, _, name)| name)
    }

    /// How many statements of `label`, with those inside its blocks, come
    /// before the one that shows `scene`.
    fn first_scene(&self, label: NodeId, scene: &str) -> Option<usize> {
        let mut left: Vec<NodeId> = vec![label];
        let mut count = 0;
        while let Some(id) = left.pop() {
            match &self.ast.get(id).kind {
                NodeKind::Label { .. } if id != label => continue,
                NodeKind::Scene { imspec: Some(spec), .. } if spec.name.join(" ").eq_ignore_ascii_case(scene) => {
                    return Some(count)
                }
                _ => {}
            }
            count += 1;
            for block in self.ast.child_blocks(id).into_iter().rev() {
                left.extend(block.iter().rev());
            }
        }
        None
    }

    /// The tags the script's `actor` blocks declare.
    pub fn actor_tags(&self) -> std::collections::BTreeSet<String> {
        lint::actors(&self.ast).into_keys().collect()
    }

    /// [`Script::lint`], and names of scenes, cameras, lights, doors,
    /// props, markers, poses and animations the project does not have.
    pub fn lint_project(&self, names: &ProjectNames) -> Vec<Diagnostic> {
        self.lint_with(Some(names)).0
    }

    /// The labels that are not in the script, but that the project's own
    /// statements may make: each with what is wrong if they do not.
    pub fn unsure_labels(&self) -> Vec<(String, Diagnostic)> {
        self.lint_with(None).1
    }

    /// Whether one of the project's own statements may make labels.
    fn makes_labels(&self) -> bool {
        // A line that could not be read may be one of them.
        if !self.diagnostics.is_empty() && self.own.iter().any(OwnStatement::makes_labels) {
            return true;
        }
        self.ast.nodes.iter().any(|node| {
            let NodeKind::User(user) = &node.kind else { return false };
            let own = self.own.iter().rev().find(|o| user.name.iter().eq(o.name.split(' ')));
            own.is_some_and(|o| o.makes_labels() || o.raw() && self.holds_label(&node.loc))
        })
    }

    /// Whether a line with `label` is under a statement.
    fn holds_label(&self, loc: &Loc) -> bool {
        let source = self.source(&loc.file);
        let before = source.get(..loc.span.start as usize).unwrap_or_default();
        let text = &source[before.rfind('\n').map_or(0, |n| n + 1)..];
        let indent = |line: &str| line.len() - line.trim_start().len();
        let mut lines = text.lines();
        let base = lines.next().map_or(0, indent);
        lines
            .take_while(|l| l.trim().is_empty() || indent(l) > base)
            .any(|l| l.trim_start().starts_with("label "))
    }

    /// The source of a file.
    pub(crate) fn source(&self, file: &str) -> &str {
        let at = self.files.binary_search_by(|f| (*f.name).cmp(file));
        at.map_or("", |i| &self.files[i].source)
    }

    /// Where a statement names `word`: after its first word, or the whole
    /// line when it is not there as written.
    fn place(&self, loc: &Loc, word: &str) -> Span {
        let start = loc.span.start as usize;
        let line = self.source(&loc.file).get(start..loc.span.end as usize);
        let Some(line) = line.filter(|_| !word.is_empty()) else {
            return loc.span;
        };
        let indent = line.len() - line.trim_start().len();
        let first = line[indent..].find(' ').map_or(indent, |n| indent + n);
        let found = line[first..].match_indices(word).find(|(at, _)| {
            let (before, after) = (&line[..first + at], &line[first + at + word.len()..]);
            !before.ends_with(is_word_char) && !after.starts_with(is_word_char)
        });
        match found {
            Some((at, _)) => Span::new(start + first + at, start + first + at + word.len()),
            None => Span::new(start + indent, loc.span.end as usize),
        }
    }

    /// The times and the days of the clock, as far as they are written in
    /// quotes.
    pub fn clock_names(&self) -> (BTreeSet<String>, BTreeSet<String>) {
        let names = crate::clock::Names::read(&self.ast);
        (names.times.unwrap_or_default(), names.days.unwrap_or_default())
    }

    /// The places and the maps, in the same way.
    pub fn place_names(&self) -> (BTreeSet<String>, BTreeSet<String>) {
        let names = crate::place::Names::read(&self.ast);
        (names.places(), names.maps())
    }

    pub fn clock(&self) -> crate::Clock {
        crate::Clock::read(&self.ast)
    }

    /// The names that a file with errors makes, read or not, so that one
    /// error does not make others.
    fn unread(&self, statement: &str) -> Vec<&str> {
        let broken = |f: &&ScriptFile| self.diagnostics.iter().any(|d| d.file == f.name);
        let lines = self.files.iter().filter(broken).flat_map(|f| f.source.lines());
        lines
            .filter_map(|l| l.trim_start().strip_prefix(statement))
            .filter_map(|l| l.trim_start().split(|c| !is_word_char(c) && c != '.').next())
            .collect()
    }

    fn lint_with(&self, names: Option<&ProjectNames>) -> (Vec<Diagnostic>, Vec<(String, Diagnostic)>) {
        let made = !self.own.is_empty() && self.makes_labels();
        let mut unsure = Vec::new();
        let actors = lint::actors(&self.ast);
        let images = lint::images(&self.ast);
        let known = lint::speakers(&self.ast);
        let characters = lint::characters(&self.ast);
        let media = lint::Media::read(&self.ast, &actors, names, known.as_ref());
        let unread = self.unread("label ");
        let unread_pictures = [self.unread("image "), self.unread("show ")].concat();
        let unread_characters = self.unread("define ");
        let mut strangers = std::collections::HashSet::new();
        let mut out = Vec::new();
        for node in &self.ast.nodes {
            let mut create = None;
            // The label it goes to, if it is not in the script.
            let target = match &node.kind {
                NodeKind::Jump {
                    target,
                    expression: None,
                    ..
                }
                | NodeKind::Call {
                    target,
                    expression: None,
                    ..
                } => Some(target.as_str()),
                NodeKind::User(u) => crate::place::label(u).map(|(_, label)| label),
                _ => None,
            };
            let target = target.filter(|t| !self.has_label(t) && !unread.contains(t));
            let missing = match &node.kind {
                NodeKind::User(u) => lint::check(u, &actors, &media),
                NodeKind::Show { imspec, atl } => {
                    let mut found = media.check_show(imspec, &actors);
                    found.extend(atl.iter().flat_map(|a| media.check_atl(a)));
                    found
                }
                NodeKind::Pick { items } => media.check_pick(items),
                NodeKind::Hide { imspec } => media.check_hide(imspec).into_iter().collect(),
                NodeKind::Image { expr, atl, .. } => {
                    let mut found: Vec<Missing> = expr.iter().filter_map(|e| media.check_file(e)).collect();
                    found.extend(atl.iter().flat_map(|a| media.check_atl(a)));
                    found
                }
                NodeKind::Transform { atl, .. } => media.check_atl(atl),
                NodeKind::Scene {
                    imspec: Some(imspec), ..
                } => names
                    .and_then(|n| lint::check_scene(imspec, &images, &media, n))
                    .into_iter()
                    .collect(),
                NodeKind::Say { who: Some(who), .. } => {
                    let missing = known
                        .as_ref()
                        .and_then(|known| lint::check_say(who, known, &characters));
                    // Told once, not at every line they say.
                    let missing = missing.filter(|m| !unread_characters.contains(&m.name.as_str()));
                    let missing = missing.filter(|m| strangers.insert(m.name.clone()));
                    if let Some(m) = &missing {
                        create = Some(self.define_character(&node.loc.file, &m.name));
                    }
                    missing.into_iter().collect()
                }
                NodeKind::Jump { .. } | NodeKind::Call { .. } if target.is_some() => Vec::new(),
                _ => continue,
            };
            let missing = missing.into_iter().map(|m| (m, false));
            let no_label = target.map(|target| Missing {
                message: format!("No label is named '{target}'."),
                name: target.to_owned(),
                // A place often has the name of its label.
                span: match &node.kind {
                    NodeKind::User(u) => crate::place::label(u).map(|(word, _)| {
                        let end = self.place(&node.loc, &format!("{word} {target}")).end;
                        Span::new(end as usize - target.len(), end as usize)
                    }),
                    _ => None,
                },
                near: closest(target, self.label_names()).map(str::to_owned),
            });
            let pictures = matches!(
                node.kind,
                NodeKind::Show { .. } | NodeKind::Hide { .. } | NodeKind::Scene { .. }
            );
            for (m, jumps) in missing.chain(no_label.map(|m| (m, true))) {
                if jumps {
                    create = Some(self.add_label(&node.loc.file, &m.name));
                }
                if pictures && unread_pictures.contains(&m.name.as_str()) {
                    continue;
                }
                let span = m.span.unwrap_or_else(|| self.place(&node.loc, &m.name));
                // It may be further down than where the statement starts.
                let before = self.source(&node.loc.file).get(..span.start as usize);
                let line = before.map_or(node.loc.line, |b| b.matches('\n').count() as u32 + 1);
                let mut d = Diagnostic::new(node.loc.file.clone(), line, span, m.message);
                d.warning = true;
                if let Some(near) = m.near {
                    d.message += &format!(" Did you mean '{near}'?");
                    d.fixes.push(Fix::new(format!("Change to '{near}'"), span, near));
                }
                d.fixes.extend(create.take());
                if made && jumps {
                    unsure.push((m.name, d));
                } else {
                    out.push(d);
                }
            }
        }
        (out, unsure)
    }

    /// Adds a label at the end of a file.
    fn add_label(&self, file: &str, name: &str) -> Fix {
        let source = self.source(file);
        let end = if source.ends_with('\n') { "" } else { "\n" };
        Fix::new(
            format!("Add the label '{name}'"),
            Span::at(source.len()),
            format!("{end}\nlabel {name}:\n    return\n"),
        )
    }

    /// Defines a character above the first statement of a file.
    fn define_character(&self, file: &str, name: &str) -> Fix {
        let source = self.source(file);
        let mut at = 0;
        for line in source.split_inclusive('\n') {
            if !line.trim().is_empty() && !line.starts_with('#') {
                break;
            }
            at += line.len();
        }
        let mut shown = name.to_owned();
        if let Some(first) = shown.get_mut(..1) {
            first.make_ascii_uppercase();
        }
        Fix::new(
            format!("Define '{name}'"),
            Span::at(at),
            format!("define {name} = Character(\"{shown}\")\n"),
        )
    }
}
