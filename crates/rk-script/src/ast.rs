// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Statement nodes, as Ren'Py's `renpy/ast.py` has them. Nodes live in an
//! arena ([`Ast`]) and point at the node that runs after them
//! ([`Node::next`]), which [`Ast::chain_block`] sets by Ren'Py's rules.
//!
//! Python stays text ([`PyExpr`], [`PyCode`]). Blocks in languages that
//! later phases read (tests, layered images) are kept as their lines ([`RawBlock`]).

use std::sync::Arc;

use crate::atl::Atl;
use crate::blocks::Line;
use crate::ids::StmtId;
use crate::lexer::PyExpr;
use crate::screen::ScreenBody;
use crate::source::Span;

/// A node's index in its [`Ast`].
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct NodeId(pub u32);

/// Where a statement is.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Loc {
    pub file: Arc<str>,
    /// The line it starts on, counted from 1.
    pub line: u32,
    /// Its first logical line in the source.
    pub span: Span,
    /// That line's text, without indentation or comments.
    pub text: Arc<str>,
}

/// Python code to run with `exec`, as a `$` line or a `python:` block.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PyCode {
    pub source: String,
    pub file: Arc<str>,
    /// The file line that the code's first line is on.
    pub line: u32,
}

/// Lines kept for a later phase to read.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct RawBlock {
    pub lines: Vec<Line>,
}

impl RawBlock {
    pub fn is_empty(&self) -> bool {
        self.lines.is_empty()
    }
}

/// How rollback treats a statement, as Ren'Py's `Node.rollback`.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Rollback {
    #[default]
    Normal,
    /// Always a rollback point, even when the statement before is not.
    Force,
    Never,
}

/// A parameter's kind, as Python's `inspect.Parameter`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ParamKind {
    PositionalOnly,
    PositionalOrKeyword,
    /// `*args`
    VarPositional,
    KeywordOnly,
    /// `**kwargs`
    VarKeyword,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Parameter {
    pub name: String,
    pub kind: ParamKind,
    pub default: Option<PyExpr>,
}

/// The parameters of a label, transform or screen.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Signature {
    pub parameters: Vec<Parameter>,
}

/// The arguments of a call, as Ren'Py's `ArgumentInfo`.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Arguments {
    /// Each argument with its keyword, if it has one.
    pub arguments: Vec<(Option<String>, PyExpr)>,
    /// Indexes of `*` arguments.
    pub starred: Vec<usize>,
    /// Indexes of `**` arguments.
    pub doublestarred: Vec<usize>,
}

/// What `show`, `scene` and `hide` name.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct ImageSpec {
    /// The image name's words; one Python expression with `expression`.
    pub name: Vec<String>,
    pub expression: Option<PyExpr>,
    pub tag: Option<String>,
    pub at_list: Vec<PyExpr>,
    pub layer: Option<String>,
    pub zorder: Option<PyExpr>,
    pub behind: Vec<String>,
}

/// One choice or caption of a menu.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct MenuItem {
    pub label: String,
    /// The `if` condition; none means always shown.
    pub condition: Option<PyExpr>,
    /// The choice's block; none for a caption.
    pub block: Option<Vec<NodeId>>,
    pub arguments: Option<Arguments>,
}

/// Something the player can pick, in a `pick`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PickItem {
    pub target: PickTarget,
    pub caption: Option<PyExpr>,
    /// One of [`crate::renkatsu::MARKS`].
    pub mark: Option<String>,
    /// One of [`crate::pick::HIGHLIGHTS`].
    pub highlight: Option<String>,
    /// Its place in a 2D picture: `(x, y, width, height)`.
    pub area: Option<PyExpr>,
    pub condition: Option<PyExpr>,
    pub block: Vec<NodeId>,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PickTarget {
    /// An actor or a shown picture.
    Tag(PyExpr),
    /// A thing of the scene, by its name.
    Name(PyExpr),
}

impl PickTarget {
    pub fn text(&self) -> &str {
        match self {
            PickTarget::Tag(e) | PickTarget::Name(e) => &e.text,
        }
    }
}

/// A value a creator-defined statement's parser returns, standing in for
/// the Python object Ren'Py's parse functions return.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Value {
    None,
    Bool(bool),
    Text(String),
    Expr(PyExpr),
    Arguments(Arguments),
    Dict(Vec<(String, Value)>),
    /// The line of a statement of the project's own, whose `parse` reads it
    /// when the story starts.
    Own(OwnPlace),
}

/// Where the reading of a project's own statement goes on.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct OwnPlace {
    /// The byte of the line after the statement's words.
    pub at: usize,
    /// It is under `init`.
    pub init: bool,
    /// The global label that `.local` names in it belong to.
    pub within: Option<String>,
}

impl Value {
    /// A field of a `Dict`.
    pub fn get(&self, key: &str) -> Option<&Value> {
        match self {
            Value::Dict(fields) => fields.iter().find(|(k, _)| k == key).map(|(_, v)| v),
            _ => None,
        }
    }
}

/// A creator-defined statement, such as `play`, `pause` or `pose`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct UserStatement {
    /// The words that start it, such as `["play", "music"]`.
    pub name: Vec<String>,
    /// Its logical line's text.
    pub line: String,
    /// The lines under it.
    pub block: RawBlock,
    pub parsed: Value,
    /// Its block read as script, for statements that take one.
    pub code_block: Option<Vec<NodeId>>,
    /// Its ATL block, for statements that take one.
    pub atl: Option<Arc<Atl>>,
    pub translatable: bool,
    pub init_priority: i32,
    /// What the project's own `parse` read as script (`renpy_block` and
    /// `renpy_statement`), known once the story starts.
    pub inner: Vec<Vec<NodeId>>,
    /// The node for its `post_execute`.
    pub post: Option<NodeId>,
    /// The label it makes.
    pub label: Option<String>,
}

/// What a node is.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum NodeKind {
    Say {
        who: Option<PyExpr>,
        what: String,
        with: Option<PyExpr>,
        attributes: Option<Vec<String>>,
        temporary_attributes: Option<Vec<String>>,
        interact: bool,
        arguments: Option<Arguments>,
        identifier: Option<String>,
    },
    Init {
        priority: i32,
        block: Vec<NodeId>,
    },
    Label {
        name: String,
        block: Vec<NodeId>,
        parameters: Option<Signature>,
        hide: bool,
    },
    Python {
        code: PyCode,
        hide: bool,
        store: String,
    },
    EarlyPython {
        code: PyCode,
        hide: bool,
        store: String,
    },
    Image {
        name: Vec<String>,
        expr: Option<PyExpr>,
        atl: Option<Arc<Atl>>,
    },
    Transform {
        store: String,
        name: String,
        atl: Arc<Atl>,
        parameters: Option<Signature>,
    },
    Show {
        imspec: ImageSpec,
        atl: Option<Arc<Atl>>,
    },
    ShowLayer {
        layer: String,
        at_list: Vec<PyExpr>,
        atl: Option<Arc<Atl>>,
    },
    Camera {
        layer: String,
        at_list: Vec<PyExpr>,
        atl: Option<Arc<Atl>>,
    },
    Scene {
        imspec: Option<ImageSpec>,
        layer: Option<String>,
        atl: Option<Arc<Atl>>,
    },
    Hide {
        imspec: ImageSpec,
    },
    /// A transition. `with x` after a statement becomes a pair: one before
    /// it with `expr` none and `paired` x, one after it with `expr` x.
    With {
        expr: Option<PyExpr>,
        paired: Option<PyExpr>,
    },
    Call {
        target: String,
        expression: Option<PyExpr>,
        arguments: Option<Arguments>,
        global_label: String,
    },
    Return {
        expr: Option<PyExpr>,
    },
    Menu {
        items: Vec<MenuItem>,
        set: Option<PyExpr>,
        with: Option<PyExpr>,
        has_caption: bool,
        arguments: Option<Arguments>,
    },
    Pick {
        items: Vec<PickItem>,
    },
    Jump {
        target: String,
        expression: Option<PyExpr>,
        global_label: String,
    },
    Pass,
    While {
        condition: PyExpr,
        block: Vec<NodeId>,
    },
    If {
        /// Each condition with its block; none is `else`.
        entries: Vec<(Option<PyExpr>, Vec<NodeId>)>,
    },
    User(Box<UserStatement>),
    /// What runs after a project's own statement and all in it.
    Post {
        of: NodeId,
        label: Option<String>,
    },
    Define {
        store: String,
        name: String,
        index: Option<PyExpr>,
        operator: String,
        expr: PyExpr,
    },
    Default {
        store: String,
        name: String,
        expr: PyExpr,
    },
    Screen {
        name: String,
        parameters: Option<Signature>,
        body: Box<ScreenBody>,
    },
    Translate {
        identifier: String,
        language: Option<String>,
        block: Vec<NodeId>,
    },
    EndTranslate,
    TranslateString {
        language: Option<String>,
        old: PyExpr,
        new: PyExpr,
        new_line: u32,
    },
    /// `translate x python:` (early) or `translate x style`.
    TranslateBlock {
        language: Option<String>,
        block: Vec<NodeId>,
        early: bool,
    },
    Style {
        name: String,
        parent: Option<String>,
        clear: bool,
        take: Option<String>,
        delattr: Vec<String>,
        variant: Option<PyExpr>,
        properties: Vec<(String, PyExpr)>,
    },
    /// A test. Its language is read in a later phase.
    Testcase {
        name: String,
        block: RawBlock,
    },
    /// `rpy python 3` and similar.
    Rpy {
        feature: String,
    },
}

/// A statement.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Node {
    pub loc: Loc,
    pub kind: NodeKind,
    /// The node that runs after this one and all it runs.
    pub next: Option<NodeId>,
    pub rollback: Rollback,
    /// The first node of the statement this node is part of, for
    /// statements that make several nodes, such as a named menu.
    pub statement_start: Option<NodeId>,
    /// The id saves name it by; set once the file is read.
    pub id: StmtId,
}

/// The nodes of one or more files.
#[derive(Clone, Debug, Default)]
pub struct Ast {
    pub nodes: Vec<Node>,
}

impl NodeKind {
    /// The label it makes.
    pub fn label(&self) -> Option<&str> {
        match self {
            NodeKind::Label { name, .. } => Some(name),
            NodeKind::User(u) => u.label.as_deref(),
            NodeKind::Post { label, .. } => label.as_deref(),
            _ => None,
        }
    }
}

impl Ast {
    pub fn push(&mut self, loc: Loc, kind: NodeKind) -> NodeId {
        let id = NodeId(self.nodes.len() as u32);
        self.nodes.push(Node {
            loc,
            kind,
            next: None,
            rollback: Rollback::Normal,
            statement_start: None,
            id: StmtId::default(),
        });
        id
    }

    pub fn get(&self, id: NodeId) -> &Node {
        &self.nodes[id.0 as usize]
    }

    pub fn get_mut(&mut self, id: NodeId) -> &mut Node {
        &mut self.nodes[id.0 as usize]
    }

    /// Chains each node of `block` to the one after it, and the last to
    /// `next`, as Ren'Py's `chain_block`.
    pub fn chain_block(&mut self, block: &[NodeId], next: Option<NodeId>) {
        for (i, id) in block.iter().enumerate() {
            self.chain(*id, block.get(i + 1).copied().or(next));
        }
    }

    /// Sets the node that runs after `id`, and chains the blocks inside it,
    /// by each node's own rule in Ren'Py.
    pub fn chain(&mut self, id: NodeId, next: Option<NodeId>) {
        let blocks: Vec<(Vec<NodeId>, Option<NodeId>)>;
        let own_next;
        match &self.get(id).kind {
            NodeKind::Init { block, .. } => {
                own_next = next;
                blocks = vec![(block.clone(), None)];
            }
            NodeKind::Label { block, .. } | NodeKind::Translate { block, .. } => {
                own_next = block.first().copied().or(next);
                blocks = vec![(block.clone(), next)];
            }
            NodeKind::Return { .. } | NodeKind::Jump { .. } => {
                own_next = None;
                blocks = Vec::new();
            }
            NodeKind::Menu { items, .. } => {
                own_next = next;
                blocks = items
                    .iter()
                    .filter_map(|i| i.block.clone())
                    .map(|b| (b, next))
                    .collect();
            }
            NodeKind::Pick { items } => {
                own_next = next;
                blocks = items.iter().map(|i| (i.block.clone(), next)).collect();
            }
            NodeKind::While { block, .. } => {
                own_next = next;
                blocks = vec![(block.clone(), Some(id))];
            }
            NodeKind::If { entries } => {
                own_next = next;
                blocks = entries.iter().map(|(_, b)| (b.clone(), next)).collect();
            }
            NodeKind::User(u) => {
                own_next = u.post.or(next);
                let inside = u.code_block.iter().chain(&u.inner).map(|b| (b.clone(), own_next));
                blocks = inside.chain(u.post.map(|post| (vec![post], next))).collect();
            }
            _ => {
                own_next = next;
                blocks = Vec::new();
            }
        }
        self.get_mut(id).next = own_next;
        for (block, next) in blocks {
            self.chain_block(&block, next);
        }
    }

    /// The blocks of script inside a node.
    pub fn child_blocks(&self, id: NodeId) -> Vec<&[NodeId]> {
        match &self.get(id).kind {
            NodeKind::Init { block, .. }
            | NodeKind::Label { block, .. }
            | NodeKind::Translate { block, .. }
            | NodeKind::TranslateBlock { block, .. }
            | NodeKind::While { block, .. } => vec![block],
            NodeKind::Menu { items, .. } => items.iter().filter_map(|i| i.block.as_deref()).collect(),
            NodeKind::Pick { items } => items.iter().map(|i| i.block.as_slice()).collect(),
            NodeKind::If { entries } => entries.iter().map(|(_, b)| b.as_slice()).collect(),
            NodeKind::User(u) => {
                let inside = u.code_block.iter().chain(&u.inner).map(Vec::as_slice);
                inside.chain(u.post.as_ref().map(std::slice::from_ref)).collect()
            }
            _ => Vec::new(),
        }
    }
}
