// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Statement ids: the names saves and rollback use for a place in the
//! script. They come from the script's text alone, so every checkout of a
//! project gives the same ids, with no side file to keep.
//!
//! Ren'Py names statements by file, compile time and a counter, kept in
//! its `.rpyc` files and matched by a diff on recompile. Here an id is
//! made the way Ren'Py makes translation ids: the label the statement is
//! under, a hash of the statement, and how many identical statements come
//! before it under that label.
//!
//! - A label's id is its name. So is that of the label a `call ... from`
//!   makes, which pins the place a call returns to.
//! - A say line with `id` uses that id.
//! - Any other statement: `label:hash:n`. Before the file's first label the
//!   label part is `@` and the file's name.
//!
//! Editing a statement gives it a new id. Adding or removing other lines
//! keeps every other id, unless an identical statement under the same
//! label is added or removed before it.
//!
//! The label a statement is under follows Ren'Py's translation rule: the
//! last label met in reading order, leaving out hidden labels and labels
//! whose names start with an underscore.

use std::collections::HashMap;
use std::fmt;
use std::sync::Arc;

use sha2::{Digest, Sha256};

use crate::ast::{Ast, NodeId, NodeKind};

/// A statement's id. See the module notes for its forms.
#[derive(Clone, Debug, Default, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct StmtId(Arc<str>);

impl StmtId {
    pub fn new(s: &str) -> StmtId {
        StmtId(Arc::from(s))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }

    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
    }

    /// The label part, for ids made from content: the label the statement
    /// is under, or `@` and a file name. None for labels and pinned ids.
    pub fn label(&self) -> Option<&str> {
        let mut parts = self.0.rsplitn(3, ':');
        let (_n, _hash, label) = (parts.next()?, parts.next()?, parts.next()?);
        Some(label)
    }
}

impl serde::Serialize for StmtId {
    fn serialize<S: serde::Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        s.serialize_str(&self.0)
    }
}

impl<'de> serde::Deserialize<'de> for StmtId {
    fn deserialize<D: serde::Deserializer<'de>>(d: D) -> Result<StmtId, D::Error> {
        Ok(StmtId(Arc::from(String::deserialize(d)?)))
    }
}

impl fmt::Display for StmtId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Text with every run of white space made one space, so that indenting
/// or rewrapping a statement keeps its id.
fn normalize(s: &str) -> String {
    s.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// What is hashed for a statement: its kind and the text that tells it
/// apart from others of its kind.
fn key(ast: &Ast, id: NodeId) -> String {
    let node = ast.get(id);
    let line = normalize(&node.loc.text);
    let (kind, content) = match &node.kind {
        NodeKind::Say {
            who,
            what,
            attributes,
            temporary_attributes,
            ..
        } => (
            "say",
            format!(
                "{}\0{}\0{}\0{}",
                who.as_ref().map_or("", |w| w.text.as_str()),
                attributes.as_deref().unwrap_or_default().join(" "),
                temporary_attributes.as_deref().unwrap_or_default().join(" "),
                what
            ),
        ),
        NodeKind::Menu { items, .. } => (
            "menu",
            items.iter().map(|i| i.label.as_str()).collect::<Vec<_>>().join("\0"),
        ),
        NodeKind::Pick { items } => (
            "pick",
            items.iter().map(|i| i.target.text()).collect::<Vec<_>>().join("\0"),
        ),
        NodeKind::If { entries } => (
            "if",
            entries
                .iter()
                .map(|(c, _)| c.as_ref().map_or("else", |c| c.text.as_str()))
                .collect::<Vec<_>>()
                .join("\0"),
        ),
        NodeKind::Python { code, .. } => ("python", normalize(&code.source)),
        NodeKind::EarlyPython { code, .. } => ("early python", normalize(&code.source)),
        // The pair a `with` clause makes, apart from a with statement.
        NodeKind::With { expr: None, .. } => ("with before", line),
        NodeKind::With { .. } => ("with", line),
        // The pass after a call.
        NodeKind::Pass => ("pass", line),
        NodeKind::Return { .. } => ("return", line),
        NodeKind::Post { .. } => ("post", line),
        NodeKind::EndTranslate => ("end translate", line),
        NodeKind::TranslateString { old, .. } => ("translate string", normalize(&old.text)),
        _ => ("statement", line),
    };
    format!("{kind}\0{content}")
}

fn hash(key: &str) -> String {
    let digest = Sha256::digest(key.as_bytes());
    digest[..6].iter().map(|b| format!("{b:02x}")).collect()
}

struct Assigner<'a> {
    ast: &'a mut Ast,
    context: String,
    counts: HashMap<(String, String), u32>,
}

impl Assigner<'_> {
    fn walk(&mut self, block: &[NodeId]) {
        for id in block {
            let node = self.ast.get(*id);
            let pinned = match &node.kind {
                NodeKind::Label { name, hide, .. } => {
                    if !hide && !name.starts_with('_') {
                        self.context = name.clone();
                    }
                    Some(name.clone())
                }
                NodeKind::User(_) | NodeKind::Post { .. } => node.kind.label().map(str::to_owned),
                NodeKind::Say {
                    identifier: Some(i), ..
                } => Some(format!("id:{i}")),
                _ => None,
            };
            let id_text = match pinned {
                Some(p) => p,
                None => {
                    let h = hash(&key(self.ast, *id));
                    let n = self.counts.entry((self.context.clone(), h.clone())).or_insert(0);
                    let text = format!("{}:{h}:{n}", self.context);
                    *n += 1;
                    text
                }
            };
            self.ast.get_mut(*id).id = StmtId::new(&id_text);
            let blocks: Vec<Vec<NodeId>> = self.ast.child_blocks(*id).into_iter().map(|b| b.to_vec()).collect();
            for b in blocks {
                self.walk(&b);
            }
        }
    }
}

/// Gives every node of a file's statements (`top`) its id.
pub fn assign_ids(ast: &mut Ast, top: &[NodeId], file: &str) {
    let mut a = Assigner {
        ast,
        context: format!("@{file}"),
        counts: HashMap::new(),
    };
    a.walk(top);
}
