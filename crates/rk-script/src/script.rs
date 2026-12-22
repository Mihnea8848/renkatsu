// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A project's script: all its files, with one label namespace over all
//! of them, as in Ren'Py. `jump` and `call` name a label, never a file.
//!
//! Files load in the order of their names, as Ren'Py loads its own. A
//! label defined twice is an error, as in Ren'Py (renpy/script.py); so is
//! a say line `id` used twice.

use std::collections::HashMap;

use crate::ast::{Ast, NodeId, NodeKind};
use crate::ids::StmtId;
use crate::lint::{self, ProjectNames};
use crate::parser::parse_file;
use crate::renkatsu::STATEMENTS;
use crate::source::Diagnostic;
use crate::statements::Registry;
use crate::ScriptFile;

/// A project's script files, read and indexed.
#[derive(Debug)]
pub struct Script {
    pub ast: Ast,
    /// The files, in the order of their names.
    pub files: Vec<ScriptFile>,
    /// Each file's statements, in the same order.
    pub tops: Vec<Vec<NodeId>>,
    labels: HashMap<String, NodeId>,
    ids: HashMap<StmtId, NodeId>,
    /// Errors from reading the files and from indexing them.
    pub diagnostics: Vec<Diagnostic>,
}

impl Script {
    /// Reads and indexes `files`, each a name and its text. Names are as
    /// the project shows them, such as `Story/start.rks`.
    pub fn load<N, S>(files: impl IntoIterator<Item = (N, S)>, registry: &Registry) -> Script
    where
        N: Into<String>,
        S: AsRef<str>,
    {
        let mut files: Vec<(String, S)> = files.into_iter().map(|(n, s)| (n.into(), s)).collect();
        files.sort_by(|a, b| a.0.cmp(&b.0));

        let mut script = Script {
            ast: Ast::default(),
            files: Vec::new(),
            tops: Vec::new(),
            labels: HashMap::new(),
            ids: HashMap::new(),
            diagnostics: Vec::new(),
        };
        for (name, source) in files {
            let file = ScriptFile::read(&name, source.as_ref());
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

    fn index(&mut self) {
        let order = self.reading_order();
        // Labels first. Statements under a label defined twice are not
        // reported again for their ids.
        let mut twice = std::collections::HashSet::new();
        for &id in &order {
            let node = self.ast.get(id);
            let NodeKind::Label { name, .. } = &node.kind else {
                continue;
            };
            if let Some(old) = self.labels.get(name) {
                let old = &self.ast.get(*old).loc;
                self.diagnostics.push(Diagnostic {
                    file: node.loc.file.clone(),
                    line: node.loc.line,
                    span: node.loc.span,
                    message: format!(
                        "The label {name} is defined twice, at File \"{}\", line {} and File \"{}\", line {}.",
                        old.file, old.line, node.loc.file, node.loc.line
                    ),
                });
                twice.insert(name.clone());
                continue;
            }
            self.labels.insert(name.clone(), id);
            self.ids.insert(node.id.clone(), id);
        }
        for &id in &order {
            let node = self.ast.get(id);
            if matches!(node.kind, NodeKind::Label { .. }) {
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
                    } => format!("The say id {i}"),
                    _ => format!("The statement id {}", node.id),
                };
                self.diagnostics.push(Diagnostic {
                    file: node.loc.file.clone(),
                    line: node.loc.line,
                    span: node.loc.span,
                    message: format!(
                        "{what} is used twice, at File \"{}\", line {} and File \"{}\", line {}.",
                        old.file, old.line, node.loc.file, node.loc.line
                    ),
                });
                continue;
            }
            self.ids.insert(node.id.clone(), id);
        }
    }

    /// The label named `name`.
    pub fn label(&self, name: &str) -> Option<NodeId> {
        self.labels.get(name).copied()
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
        self.lint_with(None)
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
        self.lint_with(Some(names))
    }

    fn lint_with(&self, names: Option<&ProjectNames>) -> Vec<Diagnostic> {
        let actors = lint::actors(&self.ast);
        let images = lint::images(&self.ast);
        let mut out = Vec::new();
        for node in &self.ast.nodes {
            let messages = match &node.kind {
                NodeKind::User(u) if STATEMENTS.contains(&u.name.join(" ").as_str()) => {
                    Some(lint::check(u, &actors, names))
                }
                NodeKind::Show { imspec, .. } => Some(lint::check_show(imspec, &actors)),
                NodeKind::Scene {
                    imspec: Some(imspec), ..
                } => Some(
                    names
                        .and_then(|n| lint::check_scene(imspec, &images, n))
                        .into_iter()
                        .collect(),
                ),
                _ => None,
            };
            if let Some(messages) = messages {
                for message in messages {
                    out.push(Diagnostic {
                        file: node.loc.file.clone(),
                        line: node.loc.line,
                        span: node.loc.span,
                        message,
                    });
                }
                continue;
            }
            let message = match &node.kind {
                NodeKind::Jump {
                    target,
                    expression: None,
                    ..
                } if !self.has_label(target) => {
                    format!("The jump is to nonexistent label '{target}'.")
                }
                NodeKind::Call {
                    target,
                    expression: None,
                    ..
                } if !self.has_label(target) => {
                    format!("The call is to nonexistent label '{target}'.")
                }
                _ => continue,
            };
            out.push(Diagnostic {
                file: node.loc.file.clone(),
                line: node.loc.line,
                span: node.loc.span,
                message,
            });
        }
        out
    }
}
