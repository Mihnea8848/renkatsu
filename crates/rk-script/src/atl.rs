// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! ATL, the language `transform`, `image` and `show` blocks move pictures
//! with. It has the grammar of Ren'Py's (atl.py, MIT). The story's Python
//! runs it (python/_rk_atl.py).

use pyo3::prelude::*;
use pyo3::types::{PyList, PyTuple};

use crate::ast::Loc;
use crate::lexer::{Lexer, PyExpr};
use crate::parser::PResult;
use crate::source::Diagnostic;

/// How a value goes from what it was to what it becomes.
pub const WARPERS: &[&str] = &[
    "linear",
    "ease",
    "easein",
    "easeout",
    "pause",
    "instant",
    "ease_quad",
    "easein_quad",
    "easeout_quad",
    "ease_cubic",
    "easein_cubic",
    "easeout_cubic",
    "ease_quart",
    "easein_quart",
    "easeout_quart",
    "ease_quint",
    "easein_quint",
    "easeout_quint",
    "ease_expo",
    "easein_expo",
    "easeout_expo",
    "ease_circ",
    "easein_circ",
    "easeout_circ",
    "ease_back",
    "easein_back",
    "easeout_back",
    "ease_elastic",
    "easein_elastic",
    "easeout_elastic",
    "ease_bounce",
    "easein_bounce",
    "easeout_bounce",
];

/// The statements that begin with a word of their own.
pub const STATEMENTS: &[&str] = &[
    "repeat",
    "block",
    "contains",
    "parallel",
    "choice",
    "on",
    "time",
    "function",
    "event",
    "pass",
    "animation",
    "warp",
    "clockwise",
    "counterclockwise",
    "circles",
    "knot",
];

/// A block of ATL.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Atl {
    /// The line it starts on.
    pub line: u32,
    /// `animation`: it keeps the time of the picture's tag.
    pub animation: bool,
    pub steps: Vec<Step>,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Step {
    Repeat(Option<PyExpr>),
    Block(Atl),
    Contains(PyExpr),
    /// `contains:` blocks, one after the other: pictures over each other.
    Children(Vec<Atl>),
    Parallel(Vec<Atl>),
    /// Each block with how likely it is.
    Choice(Vec<(Option<PyExpr>, Atl)>),
    /// Each block with the events it answers.
    On(Vec<(Vec<String>, Atl)>),
    Time(PyExpr),
    Function(PyExpr),
    Event(String),
    /// A line of values, a wait, a picture or another transform.
    Line(Box<Moves>),
}

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Moves {
    pub line: u32,
    pub warper: Option<String>,
    /// `warp function seconds`
    pub warp: Option<PyExpr>,
    pub seconds: Option<PyExpr>,
    pub values: Vec<(String, PyExpr)>,
    /// Pictures, transforms or waits, each with its `with`.
    pub expressions: Vec<(PyExpr, Option<PyExpr>)>,
    /// Values with the points they pass, the last being where they end.
    pub splines: Vec<(String, Vec<PyExpr>)>,
    pub turns: Option<&'static str>,
    pub circles: Option<PyExpr>,
}

/// Properties that set others as well.
const SETS: &[(&str, &[&str])] = &[
    ("alignaround", &["xaround", "yaround", "xanchoraround", "yanchoraround"]),
    ("align", &["xanchor", "yanchor", "xpos", "ypos"]),
    ("anchor", &["xanchor", "yanchor"]),
    ("angle", &["xpos", "ypos"]),
    ("anchorangle", &["xangle", "yangle"]),
    ("around", &["xaround", "yaround", "xanchoraround", "yanchoraround"]),
    ("offset", &["xoffset", "yoffset"]),
    ("pos", &["xpos", "ypos"]),
    ("radius", &["xpos", "ypos"]),
    ("anchorradius", &["xanchor", "yanchor"]),
    ("size", &["xsize", "ysize"]),
    ("xalign", &["xpos", "xanchor"]),
    ("xcenter", &["xpos", "xanchor"]),
    ("xycenter", &["xpos", "ypos", "xanchor", "yanchor"]),
    ("xysize", &["xsize", "ysize"]),
    ("yalign", &["ypos", "yanchor"]),
    ("ycenter", &["ypos", "yanchor"]),
];

/// Whether two properties of one line set the same thing.
fn conflict(a: &str, b: &str) -> bool {
    let pair = |x, y| (a, b) == (x, y) || (b, a) == (x, y);
    if a == b {
        return true;
    }
    if pair("radius", "angle") || pair("anchorradius", "anchorangle") {
        return false;
    }
    let sets = |name: &str| SETS.iter().find(|(n, _)| *n == name).map_or(&[][..], |(_, s)| *s);
    let (of_a, of_b) = (sets(a), sets(b));
    of_a.contains(&b) || of_b.contains(&a) || of_a.iter().any(|p| of_b.contains(p))
}

/// Whether a word is a property of a transform.
pub fn is_property(name: &str) -> bool {
    matches!(name, "_reset" | "fps")
        || crate::screen::is_transform_property(name)
        || ["u_", "gl_texture_wrap_", "gl_texture_scaling_"]
            .iter()
            .any(|start| name.starts_with(start))
}

/// Reads the block under the lexer's line. What is wrong but can be read
/// goes to `errors`.
pub(crate) fn parse(l: &Lexer<'_>, loc: &Loc, errors: &mut Vec<Diagnostic>) -> PResult<Atl> {
    let mut inner = l.subblock_lexer(false);
    block(&mut inner, loc.line, errors)
}

fn need(l: &mut Lexer<'_>, what: &str) -> PResult<PyExpr> {
    match l.simple_expression(false, true, false)? {
        Some(e) => Ok(e),
        None => Err(l.missing(what)),
    }
}

fn under(l: &mut Lexer<'_>, what: &str, errors: &mut Vec<Diagnostic>) -> PResult<Atl> {
    crate::parser::require_str(l, ":")?;
    l.expect_eol()?;
    l.expect_block(what)?;
    let line = l.number();
    block(&mut l.subblock_lexer(false), line, errors)
}

fn block(l: &mut Lexer<'_>, line: u32, errors: &mut Vec<Diagnostic>) -> PResult<Atl> {
    l.advance();
    let mut animation = false;
    // `pass` keeps two blocks of one kind apart.
    let mut steps: Vec<Option<Step>> = Vec::new();
    while !l.eob {
        let mut deeper = false;
        let step = if l.keyword("repeat") {
            Some(Step::Repeat(l.simple_expression(false, true, false)?))
        } else if l.keyword("block") {
            deeper = true;
            Some(Step::Block(under(l, "block", errors)?))
        } else if l.keyword("contains") {
            match l.simple_expression(false, true, false)? {
                Some(e) => Some(Step::Contains(e)),
                None => {
                    deeper = true;
                    Some(Step::Children(vec![under(l, "contains", errors)?]))
                }
            }
        } else if l.keyword("parallel") {
            deeper = true;
            Some(Step::Parallel(vec![under(l, "parallel", errors)?]))
        } else if l.keyword("choice") {
            deeper = true;
            let chance = l.simple_expression(false, true, false)?;
            Some(Step::Choice(vec![(chance, under(l, "choice", errors)?)]))
        } else if l.keyword("on") {
            deeper = true;
            let mut names = Vec::new();
            loop {
                match l.word() {
                    Some(name) => names.push(name.to_owned()),
                    None if names.is_empty() => return Err(l.missing("An event such as show or hide")),
                    None => break,
                }
                if !l.match_str(",") {
                    break;
                }
            }
            Some(Step::On(vec![(names, under(l, "on", errors)?)]))
        } else if l.keyword("time") {
            Some(Step::Time(need(l, "A time in seconds")?))
        } else if l.keyword("function") {
            Some(Step::Function(need(l, "A function")?))
        } else if l.keyword("event") {
            match l.word() {
                Some(name) => Some(Step::Event(name.to_owned())),
                None => return Err(l.missing("The event's name")),
            }
        } else if l.keyword("pass") {
            None
        } else if l.keyword("animation") {
            animation = true;
            if !l.eol() {
                return Err(crate::help::too_much(l));
            }
            l.expect_noblock("animation")?;
            l.advance();
            continue;
        } else {
            let (moves, has_block) = moves(l, errors)?;
            deeper = has_block;
            Some(Step::Line(Box::new(moves)))
        };
        if !deeper {
            l.expect_noblock("this line")?;
        }
        steps.push(step);
        if l.eol() {
            l.advance();
        } else if !l.match_str(",") {
            return Err(crate::help::too_much(l));
        }
    }
    Ok(Atl {
        line,
        animation,
        steps: joined(steps),
    })
}

/// Blocks of one kind after each other are one statement.
fn joined(steps: Vec<Option<Step>>) -> Vec<Step> {
    let mut out: Vec<Step> = Vec::new();
    let mut apart = true;
    for step in steps {
        let Some(step) = step else {
            apart = true;
            continue;
        };
        let step = match (out.last_mut().filter(|_| !apart), step) {
            (Some(Step::Children(old)), Step::Children(new)) | (Some(Step::Parallel(old)), Step::Parallel(new)) => {
                old.extend(new);
                continue;
            }
            (Some(Step::Choice(old)), Step::Choice(new)) => {
                old.extend(new);
                continue;
            }
            (Some(Step::On(old)), Step::On(new)) => {
                old.extend(new);
                continue;
            }
            (_, step) => step,
        };
        apart = false;
        out.push(step);
    }
    out
}

/// A line that begins with none of the statements' words, and whether it
/// went on in a block of its own.
fn moves(l: &mut Lexer<'_>, errors: &mut Vec<Diagnostic>) -> PResult<(Moves, bool)> {
    let mut out = Moves {
        line: l.number(),
        ..Moves::default()
    };
    let start = l.checkpoint();
    match l.name() {
        Some(w) if WARPERS.contains(&w) => {
            out.warper = Some(w.to_owned());
            out.seconds = Some(need(l, "How many seconds it takes")?);
        }
        Some("warp") => {
            out.warp = Some(need(l, "A function")?);
            out.seconds = Some(need(l, "How many seconds it takes")?);
        }
        _ => l.revert(start),
    }
    part(l, &mut out, errors)?;
    let moving = out.warper.is_some() || out.warp.is_some();
    if !moving || !l.match_str(":") {
        return Ok((out, false));
    }
    l.expect_eol()?;
    l.expect_block("ATL")?;
    let mut inner = l.subblock_lexer(false);
    while inner.advance() {
        inner.expect_noblock("ATL")?;
        part(&mut inner, &mut out, errors)?;
        inner.expect_eol()?;
    }
    Ok((out, true))
}

/// The values, pictures and words of one line.
fn part(l: &mut Lexer<'_>, out: &mut Moves, errors: &mut Vec<Diagnostic>) -> PResult<()> {
    let mut after_expression = false;
    loop {
        let was_expression = std::mem::take(&mut after_expression);
        if l.keyword("pass") {
            continue;
        }
        if l.keyword("clockwise") {
            out.turns = Some("clockwise");
            continue;
        }
        if l.keyword("counterclockwise") {
            out.turns = Some("counterclockwise");
            continue;
        }
        if l.keyword("circles") {
            out.circles = Some(need(l, "How many circles")?);
            continue;
        }
        l.skip_whitespace();
        let start = l.checkpoint();
        if let Some(name) = l.name().filter(|n| is_property(n)) {
            let twice = out.values.iter().find(|(old, _)| conflict(old, name));
            if let Some((old, _)) = twice {
                let after = l.checkpoint();
                l.revert(start);
                errors.push(match old == name {
                    true => l.error(format!("'{name}' is given twice.")),
                    false => l.error(format!("'{name}' and '{old}' set the same thing.")),
                });
                l.revert(after);
            }
            let value = need(l, "A value")?;
            let mut points = Vec::new();
            while l.keyword("knot") {
                points.push(need(l, "A value")?);
            }
            if points.is_empty() {
                out.values.push((name.to_owned(), value));
            } else {
                points.push(value);
                out.splines.push((name.to_owned(), points));
            }
            continue;
        }
        l.revert(start);
        let start = l.checkpoint();
        let Some(e) = l.simple_expression(false, true, false)? else {
            return Ok(());
        };
        if was_expression {
            l.revert(start);
            l.skip_whitespace();
            let word = l.here().unwrap_or_default();
            let known = WARPERS.iter().chain(STATEMENTS).copied();
            let known = known.chain(crate::screen::transform_properties());
            let wrong = l.error(format!("'{word}' is not a property of a transform."));
            return Err(crate::help::suggest(wrong, word, known));
        }
        after_expression = true;
        let with = match l.keyword("with") {
            true => Some(need(l, "A transition")?),
            false => None,
        };
        out.expressions.push((e, with));
    }
}

impl Atl {
    /// The block as python/_rk_atl.py reads it.
    pub(crate) fn to_py<'py>(&self, py: Python<'py>, code: &Code<'_, 'py>) -> PyResult<Bound<'py, PyTuple>> {
        let steps = PyList::empty(py);
        for step in &self.steps {
            steps.append(step.to_py(py, code)?)?;
        }
        (self.line, self.animation, steps).into_pyobject(py)
    }

    /// Every piece of Python in it.
    pub fn code(&self) -> Vec<&PyExpr> {
        let mut out = Vec::new();
        self.walk(&mut out);
        out
    }

    fn walk<'a>(&'a self, out: &mut Vec<&'a PyExpr>) {
        for step in &self.steps {
            match step {
                Step::Repeat(e) => out.extend(e),
                Step::Contains(e) | Step::Time(e) | Step::Function(e) => out.push(e),
                Step::Event(_) => {}
                Step::Block(b) => b.walk(out),
                Step::Children(all) | Step::Parallel(all) => all.iter().for_each(|b| b.walk(out)),
                Step::Choice(all) => {
                    for (chance, b) in all {
                        out.extend(chance);
                        b.walk(out);
                    }
                }
                Step::On(all) => all.iter().for_each(|(_, b)| b.walk(out)),
                Step::Line(m) => {
                    out.extend(&m.warp);
                    out.extend(&m.seconds);
                    out.extend(m.values.iter().map(|(_, e)| e));
                    out.extend(m.splines.iter().flat_map(|(_, e)| e));
                    out.extend(&m.circles);
                    for (e, with) in &m.expressions {
                        out.push(e);
                        out.extend(with);
                    }
                }
            }
        }
    }
}

/// Makes Python of a piece of the script's.
pub(crate) type Code<'c, 'py> = dyn Fn(&PyExpr) -> PyResult<Bound<'py, PyAny>> + 'c;

impl Step {
    fn to_py<'py>(&self, py: Python<'py>, code: &Code<'_, 'py>) -> PyResult<Bound<'py, PyTuple>> {
        let optional = |e: &Option<PyExpr>| match e {
            Some(e) => code(e),
            None => Ok(py.None().into_bound(py)),
        };
        let blocks = |all: &[Atl]| -> PyResult<Bound<'py, PyList>> {
            let list = PyList::empty(py);
            for b in all {
                list.append(b.to_py(py, code)?)?;
            }
            Ok(list)
        };
        match self {
            Step::Repeat(times) => ("repeat", optional(times)?).into_pyobject(py),
            Step::Block(b) => ("block", b.to_py(py, code)?).into_pyobject(py),
            Step::Contains(e) => ("contains", code(e)?).into_pyobject(py),
            Step::Children(all) => ("children", blocks(all)?).into_pyobject(py),
            Step::Parallel(all) => ("parallel", blocks(all)?).into_pyobject(py),
            Step::Choice(all) => {
                let list = PyList::empty(py);
                for (chance, b) in all {
                    list.append((optional(chance)?, b.to_py(py, code)?))?;
                }
                ("choice", list).into_pyobject(py)
            }
            Step::On(all) => {
                let list = PyList::empty(py);
                for (names, b) in all {
                    list.append((names, b.to_py(py, code)?))?;
                }
                ("on", list).into_pyobject(py)
            }
            Step::Time(e) => ("time", code(e)?).into_pyobject(py),
            Step::Function(e) => ("function", code(e)?).into_pyobject(py),
            Step::Event(name) => ("event", name).into_pyobject(py),
            Step::Line(m) => {
                let values = PyList::empty(py);
                for (name, e) in &m.values {
                    values.append((name, code(e)?))?;
                }
                let expressions = PyList::empty(py);
                for (e, with) in &m.expressions {
                    expressions.append((code(e)?, optional(with)?))?;
                }
                let splines = PyList::empty(py);
                for (name, points) in &m.splines {
                    let list = PyList::empty(py);
                    for e in points {
                        list.append(code(e)?)?;
                    }
                    splines.append((name, list))?;
                }
                let how = (&m.warper, optional(&m.warp)?, optional(&m.seconds)?);
                (
                    "line",
                    m.line,
                    how,
                    values,
                    expressions,
                    splines,
                    m.turns,
                    optional(&m.circles)?,
                )
                    .into_pyobject(py)
            }
        }
    }
}
