// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The story script. `.rks` files follow Ren'Py's script language exactly,
//! plus Renkatsu's own statements.
//!
//! Reading a file takes Ren'Py's three passes: logical lines
//! ([`lines`]), indented blocks ([`blocks`]), then a cursor over each
//! block ([`lexer`]) that the statement parsers use. Python text is only
//! cut out, never parsed here.
//!
//! The parser ([`parser`]) turns blocks into statement nodes ([`ast`]),
//! with the statements a [`Registry`] knows, and gives each one an id
//! ([`ids`]) that saves use. A [`Script`] holds a project's files, with
//! one label namespace over all of them, and checks them ([`Script::lint`]).

pub mod ast;
pub mod atl;
pub mod blocks;
mod clock;
pub mod complete;
pub mod gui;
pub mod help;
pub mod highlight;
mod hud;
pub mod icons;
pub mod ids;
pub mod index;
pub mod lexer;
pub mod line_ids;
pub mod lines;
pub mod lint;
pub mod mistakes;
pub mod modules;
pub mod names;
pub mod own;
pub mod parser;
pub mod path;
pub mod pick;
pub mod pictures;
mod place;
pub mod py;
pub mod reference;
pub mod remote;
pub mod renkatsu;
pub mod runtime;
pub mod save;
pub mod screen;
pub mod script;
pub mod sound;
pub mod source;
pub mod stage;
pub mod statements;
pub mod topic;
pub mod transition;
pub mod trust;
pub mod ui;

use std::sync::Arc;

pub use ast::{Ast, Node, NodeId, NodeKind};
pub use blocks::Line;
pub use clock::{wrong_name as wrong_time_name, Clock, ClockTime, Edit};
pub use complete::{complete, inside, signature, Inside, Item, Offered, Offers, Signature, World};
pub use highlight::{highlight, speaker_colors, Token};
pub use ids::StmtId;
pub use index::{index, Given, Gives};
pub use lexer::{Lexer, PyExpr};
pub use lint::ProjectNames;
pub use mistakes::{Code, Piece, Slip};
pub use modules::is_python;
pub use names::{replaced, Key, Name, Names, Role, Space};
pub use own::OwnStatement;
pub use parser::{parse_file, ParsedFile};
pub use place::{position, Position};
pub use py::{PyError, PyFailure, PyRuntime};
pub use remote::{Message, RemoteStory};
pub use runtime::{
    read_statements, Advance, Command, Ending, Event, Hotspot, Hotspots, Interaction, LoadFallback, Opening,
    OwnProblem, OwnRead, Properties, Reply, Story, StoryOptions, TimelineWait,
};
pub use save::{SaveFile, SaveMeta};
pub use script::Script;
pub use source::{Diagnostic, Fix, Span};
pub use stage::Stage;
pub use statements::Registry;
pub use topic::{topic, About, Topic};
pub use trust::{TrustList, Trusted};
pub use ui::Ui;

/// One script file, split into its blocks of lines.
#[derive(Clone, Debug)]
pub struct ScriptFile {
    /// The file's name as the project shows it, such as `Story/start.rks`.
    pub name: Arc<str>,
    pub source: Arc<str>,
    /// The lines at the top level, each with its block.
    pub lines: Vec<Line>,
    /// Errors found while splitting. The lines that had none are kept.
    pub diagnostics: Vec<Diagnostic>,
}

impl ScriptFile {
    /// Splits `source` into logical lines and blocks.
    pub fn read(name: &str, source: &str) -> ScriptFile {
        let name: Arc<str> = Arc::from(name);
        let mut diagnostics = Vec::new();
        let logical = lines::logical_lines(&name, source, &mut diagnostics);
        let lines = blocks::group(&name, logical, &mut diagnostics);
        ScriptFile {
            name,
            source: Arc::from(source),
            lines,
            diagnostics,
        }
    }

    /// A cursor over the top-level block.
    pub fn lexer(&self) -> Lexer<'_> {
        Lexer::new(self.name.clone(), &self.lines)
    }
}
