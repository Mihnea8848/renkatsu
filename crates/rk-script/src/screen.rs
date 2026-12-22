// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Ren'Py's screen language, read into a tree (renpy/sl2/slparser.py and
//! sldisplayables.py, MIT, for the grammar). Every value stays Python
//! text; python/_rk_screen.py evaluates it when the screen shows.
//!
//! Renkatsu adds four style properties to what has a background:
//! `rounded` (the corners' radius), `border` and `border_color` (a line
//! along the edge) and `shadow` (x, y and a colour).

use std::collections::{HashMap, HashSet};
use std::sync::{Arc, OnceLock};

use crate::ast::{Arguments, PyCode};
use crate::lexer::{Lexer, PyExpr};
use crate::parser::{parse_arguments, require, require_str, PResult};

/// What a screen shows.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct ScreenBody {
    /// The `tag` clause: showing a screen replaces one with the same tag.
    pub tag: Option<String>,
    pub block: Block,
}

/// Properties and children, in the order they are written.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Block {
    pub keywords: Vec<(String, PyExpr)>,
    pub children: Vec<Item>,
}

/// A statement of the screen language.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Item {
    pub file: Arc<str>,
    pub line: u32,
    pub kind: ItemKind,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ItemKind {
    /// Something shown, such as `textbutton`, or a key or a timer.
    Element {
        name: &'static str,
        positional: Vec<PyExpr>,
        block: Block,
        /// `as name`
        variable: Option<String>,
    },
    /// `if`, or `showif`, whose blocks show one by one. The entry with no
    /// condition is `else`. The properties of an `if` block are those of
    /// the statement it is in.
    If {
        entries: Vec<(Option<PyExpr>, Block)>,
        showif: bool,
    },
    For {
        /// The loop's variables, as Python text: `i` or `(a, b)`.
        target: String,
        index: Option<PyExpr>,
        items: PyExpr,
        block: Block,
    },
    Break,
    Continue,
    Python(PyCode),
    /// A screen variable's first value.
    Default {
        name: String,
        value: PyExpr,
    },
    Use {
        target: UseTarget,
        arguments: Option<Arguments>,
        id: Option<PyExpr>,
        block: Option<Block>,
        variable: Option<String>,
    },
    /// Where the block of a `use` goes in the used screen.
    Transclude,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum UseTarget {
    Name(String),
    Expression(PyExpr),
}

/// How many children an element takes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Children {
    None,
    /// One, or several placed as in a `fixed`. Takes `has`.
    One,
    Many,
}

/// What a statement accepts.
struct Spec {
    name: &'static str,
    positional: usize,
    children: Children,
    keywords: HashSet<String>,
}

const STYLE_PREFIXES: &[&str] = &[
    "",
    "insensitive_",
    "hover_",
    "idle_",
    "activate_",
    "selected_",
    "selected_insensitive_",
    "selected_hover_",
    "selected_idle_",
    "selected_activate_",
];

const POSITION: &str = "anchor xanchor yanchor pos xpos ypos align xalign yalign offset xoffset yoffset maximum \
    xmaximum ymaximum minimum xminimum yminimum area clipping xfill yfill xcenter ycenter xycenter xsize ysize \
    xysize alt debug";
const TEXT: &str = "antialias vertical black_color bold color drop_shadow drop_shadow_color emoji_font first_indent \
    font font_features size hyperlink_functions italic justify kerning language layout line_leading \
    line_overlap_split line_spacing minwidth min_width newline_indent outlines outline_scaling prefer_emoji \
    rest_indent ruby_style shaper slow_cps slow_cps_multiplier slow_abortable strikethrough textalign textshader \
    text_align text_y_fudge underline hinting adjust_spacing mipmap axis instance";
const MARGIN: &str = "left_margin right_margin bottom_margin top_margin xmargin ymargin margin";
const WINDOW: &str = "background foreground size_group modal left_margin right_margin bottom_margin top_margin \
    xmargin ymargin margin left_padding right_padding top_padding bottom_padding xpadding ypadding padding \
    rounded border border_color shadow";
const BUTTON: &str = "sound hover_sound activate_sound mouse focus_mask child keyboard_focus keyboard_focus_insets \
    key_events";
const BUTTON_WORDS: &str = "action clicked hovered unhovered alternate selected sensitive keysym alternate_keysym";
const BAR: &str = "bar_vertical bar_invert bar_resizing left_gutter right_gutter top_gutter bottom_gutter left_bar \
    right_bar top_bar bottom_bar base_bar thumb thumb_align thumb_shadow thumb_offset mouse unscrollable \
    keyboard_focus rounded";
const BAR_WORDS: &str = "adjustment range value changed hovered unhovered released action";
const BOX: &str = "box_align box_justify box_layout box_wrap box_wrap_spacing box_reverse justify order_reverse \
    spacing first_spacing fit_first xfit yfit";
const TRANSFORM: &str = "additive alpha around align alignaround anchor angle blend blur corner1 corner2 crop \
    crop_relative debug delay events fit gl_anisotropic gl_blend_func gl_color_mask gl_cull_face gl_depth gl_drawable_resolution \
    gl_mipmap gl_pixel_perfect gl_texture_scaling gl_texture_wrap maxsize matrixanchor matrixcolor matrixtransform mesh mesh_pad \
    nearest offset orientation perspective point_to poi pos radius rotate rotate_pad shader show_cancels_hide size subpixel \
    transform_anchor xalign xanchor xanchoraround xaround xcenter xoffset xpan xpos xsize xtile xycenter \
    xysize xzoom yalign yanchor yanchoraround yaround ycenter yoffset ypan ypos ysize ytile yzoom zoom zpos zzoom \
    xrotate yrotate zrotate";
const VIEWPORT_WORDS: &str = "child_size mousewheel arrowkeys pagekeys draggable edgescroll xadjustment yadjustment \
    xinitial yinitial scrollbars spacing transpose";
const COMMON: &str = "at id style style_group style_prefix style_suffix focus default default_focus tooltip \
    group_alt extra_alt";
const ALWAYS: &str = "arguments properties prefer_screen_to_id after_text";

impl Spec {
    /// `words` are keywords as they are; `styles` are style properties, in
    /// every state; `prefixed` are style properties of a part, such as
    /// `text_`.
    fn new(
        name: &'static str,
        positional: usize,
        children: Children,
        words: &[&str],
        styles: &[&str],
        prefixed: &[(&str, &str)],
    ) -> Spec {
        let mut keywords: HashSet<String> = words
            .iter()
            .flat_map(|w| w.split_whitespace())
            .map(str::to_string)
            .collect();
        let all = styles.iter().map(|s| ("", *s)).chain(prefixed.iter().copied());
        for (part, styles) in all {
            for style in styles.split_whitespace() {
                keywords.extend(STYLE_PREFIXES.iter().map(|state| format!("{part}{state}{style}")));
            }
        }
        Spec {
            name,
            positional,
            children,
            keywords,
        }
    }

    /// An element with the properties all share.
    fn element(
        name: &'static str,
        positional: usize,
        children: Children,
        words: &[&str],
        styles: &[&str],
        prefixed: &[(&str, &str)],
    ) -> Spec {
        let words: Vec<&str> = words.iter().copied().chain([COMMON, ALWAYS]).collect();
        let styles: Vec<&str> = styles.iter().copied().chain([POSITION]).collect();
        Spec::new(name, positional, children, &words, &styles, prefixed)
    }
}

/// Every element, by its statement.
fn elements() -> &'static HashMap<&'static str, Spec> {
    static ELEMENTS: OnceLock<HashMap<&'static str, Spec>> = OnceLock::new();
    ELEMENTS.get_or_init(|| {
        use Children::{Many, None, One};
        let in_text: &[(&str, &str)] = &[("text_", POSITION), ("text_", TEXT)];
        let around: &[(&str, &str)] = &[
            ("side_", "spacing"),
            ("side_", POSITION),
            ("scrollbar_", POSITION),
            ("scrollbar_", BAR),
            ("vscrollbar_", POSITION),
            ("vscrollbar_", BAR),
            ("viewport_", POSITION),
        ];
        let mut all = vec![
            Spec::element("null", 0, None, &["width height"], &[], &[]),
            Spec::element("text", 1, None, &["slow slow_done substitute scope safe"], &[TEXT], &[]),
            Spec::element("hbox", 0, Many, &[], &[BOX], &[]),
            Spec::element("vbox", 0, Many, &[], &[BOX], &[]),
            Spec::element("fixed", 0, Many, &[], &[BOX], &[]),
            Spec::element(
                "grid",
                2,
                Many,
                &["transpose allow_underfull right_to_left bottom_to_top"],
                &["spacing xspacing yspacing", MARGIN],
                &[],
            ),
            Spec::element("side", 1, Many, &[], &["spacing"], &[]),
            Spec::element("window", 0, One, &[], &[WINDOW], &[]),
            Spec::element("frame", 0, One, &[], &[WINDOW], &[]),
            Spec::element("key", 1, None, &["action activate_sound capture"], &[], &[]),
            Spec::element("timer", 1, None, &["action repeat modal"], &[], &[]),
            Spec::element(
                "input",
                0,
                None,
                &["length allow exclude copypaste prefix suffix changed pixel_width value mask caret_blink multiline \
                    action arrowkeys safe"],
                &["caret", TEXT],
                &[],
            ),
            Spec::element("button", 0, One, &[BUTTON_WORDS], &[WINDOW, BUTTON], &[]),
            Spec::element(
                "imagebutton",
                0,
                None,
                &[
                    "auto idle hover insensitive selected_idle selected_hover selected_insensitive image_style",
                    BUTTON_WORDS,
                ],
                &[WINDOW, BUTTON],
                &[],
            ),
            Spec::element(
                "textbutton",
                1,
                None,
                &["text_style substitute scope text_safe", BUTTON_WORDS],
                &[WINDOW, BUTTON],
                in_text,
            ),
            Spec::element(
                "label",
                1,
                None,
                &["text_style substitute text_safe"],
                &[WINDOW],
                in_text,
            ),
            Spec::element("bar", 0, None, &[BAR_WORDS], &[BAR], &[]),
            Spec::element("vbar", 0, None, &[BAR_WORDS], &[BAR], &[]),
            Spec::element("viewport", 0, One, &[VIEWPORT_WORDS], &[], around),
            Spec::element(
                "vpgrid",
                0,
                Many,
                &["rows cols allow_underfull", VIEWPORT_WORDS],
                &["spacing xspacing yspacing", MARGIN],
                around,
            ),
            Spec::element(
                "imagemap",
                0,
                Many,
                &["ground hover insensitive idle selected_hover selected_idle selected_insensitive auto alpha cache"],
                &[BOX],
                &[],
            ),
            Spec::element("hotspot", 1, One, &[BUTTON_WORDS], &[WINDOW, BUTTON], &[]),
            Spec::element("hotbar", 1, None, &["adjustment range value"], &[BAR], &[]),
            Spec::new("transform", 0, One, &["at id", ALWAYS], &[TRANSFORM], &[]),
            Spec::new("add", 1, None, &["at id alt", ALWAYS], &[TRANSFORM], &[]),
            Spec::new("image", 1, None, &["at id alt", ALWAYS], &[TRANSFORM], &[]),
            Spec::element(
                "drag",
                0,
                One,
                &["activated drag_name draggable droppable drag_raise dragging dragged dropped drop_allowable \
                    drag_handle drag_joined drag_offscreen clicked hovered unhovered snapped focus_mask mouse_drop \
                    alternate"],
                &["child sound"],
                &[],
            ),
            Spec::element("draggroup", 0, Many, &["min_overlap"], &[], &[]),
            Spec::element("mousearea", 0, None, &["hovered unhovered"], &["focus_mask"], &[]),
            Spec::element("on", 1, None, &["action"], &[], &[]),
            Spec::element(
                "nearrect",
                0,
                One,
                &["rect prefer_top preferred_side invert_offsets"],
                &[],
                &[],
            ),
            Spec::element("dismiss", 0, None, &["action modal keysym"], &["sound"], &[]),
            Spec::element("areapicker", 0, One, &["rows cols position changed finished persist"], &[], &[]),
            Spec::element("icon", 1, None, &[], &["color size"], &[]),
        ];
        // Ren'Py's statement for the place its input method shows words.
        all.push(Spec::element("_ime_candidates_placer", 0, One, &[], &[], &[]));
        all.into_iter().map(|s| (s.name, s)).collect()
    })
}

fn screen_spec() -> &'static Spec {
    static SPEC: OnceLock<Spec> = OnceLock::new();
    SPEC.get_or_init(|| {
        let words = "modal zorder variant predict style_group style_prefix layer sensitive roll_forward";
        Spec::new("screen", 0, Children::Many, &[words], &[], &[])
    })
}

fn use_spec() -> &'static Spec {
    static SPEC: OnceLock<Spec> = OnceLock::new();
    SPEC.get_or_init(|| Spec::new("use", 0, Children::Many, &["style_prefix style_group"], &[], &[]))
}

/// A loop's block, which has no properties.
fn loop_spec() -> &'static Spec {
    static SPEC: OnceLock<Spec> = OnceLock::new();
    SPEC.get_or_init(|| Spec::new("for", 0, Children::Many, &[], &[], &[]))
}

/// What a block may hold besides children and its statement's properties.
#[derive(Clone, Copy)]
struct Place<'s> {
    /// The statement the block's properties and children belong to.
    spec: &'s Spec,
    /// `break` and `continue` work here.
    in_loop: bool,
}

/// The clauses of a statement that are not properties.
#[derive(Default)]
struct Clauses {
    tag: Option<String>,
    variable: Option<String>,
}

/// Reads the rest of a `screen` statement, after its name and parameters.
pub(crate) fn parse_body(l: &mut Lexer<'_>) -> PResult<ScreenBody> {
    let mut body = ScreenBody::default();
    let mut clauses = Clauses::default();
    let place = Place {
        spec: screen_spec(),
        in_loop: false,
    };
    contents(l, place, &mut body.block, &mut clauses, false)?;
    body.tag = clauses.tag;
    Ok(body)
}

/// The rest of a statement's line and its block (parse_contents). With
/// `layout`, after `has`, the lines that follow belong to it too.
fn contents(
    l: &mut Lexer<'_>,
    place: Place<'_>,
    block: &mut Block,
    clauses: &mut Clauses,
    layout: bool,
) -> PResult<()> {
    let name = place.spec.name;
    let mut seen = HashSet::new();
    let has_block = loop {
        if l.match_str(":") {
            l.expect_eol()?;
            l.expect_block(name)?;
            break true;
        }
        if l.eol() {
            l.expect_noblock(name)?;
            break false;
        }
        let atl = property(
            l,
            place,
            block,
            clauses,
            &mut seen,
            "expected a keyword argument, colon, or end of line.",
        )?;
        if atl {
            // The ATL took the block.
            break false;
        }
    };
    if has_block {
        lines(&mut l.subblock_lexer(false), place, block, clauses, &mut seen)?;
    }
    if layout {
        lines(l, place, block, clauses, &mut seen)?;
    }
    Ok(())
}

/// A block of an `if`, a loop or a `use`, after the colon.
fn block_of(l: &mut Lexer<'_>, place: Place<'_>) -> PResult<Block> {
    l.expect_eol()?;
    l.expect_block(place.spec.name)?;
    let mut block = Block::default();
    let mut seen = HashSet::new();
    lines(
        &mut l.subblock_lexer(false),
        place,
        &mut block,
        &mut Clauses::default(),
        &mut seen,
    )?;
    Ok(block)
}

fn lines(
    l: &mut Lexer<'_>,
    place: Place<'_>,
    block: &mut Block,
    clauses: &mut Clauses,
    seen: &mut HashSet<String>,
) -> PResult<()> {
    let top = place.spec.name == "screen";
    while l.advance() {
        // A screen's docstring.
        if top && l.python_string()? {
            l.expect_eol()?;
            l.expect_noblock("docstring")?;
            continue;
        }
        if l.keyword("has") {
            if place.spec.children != Children::One {
                return Err(l.error("The has statement is not allowed here."));
            }
            let shown = |i: &Item| !matches!(i.kind, ItemKind::Python(_) | ItemKind::Default { .. });
            if block.children.iter().any(shown) {
                return Err(l.error("The has statement may not be given after a child has been supplied."));
            }
            match statement(l, place, true)? {
                Some(Some(item)) => block.children.push(item),
                _ => return Err(l.error("Has expects a child statement.")),
            }
            continue;
        }
        let state = l.checkpoint();
        if let Some(item) = statement(l, place, false)? {
            block.children.extend(item);
            continue;
        }
        l.revert(state);
        while !l.eol() {
            let expected = "expected a keyword argument or child statement.";
            if property(l, place, block, clauses, seen, expected)? {
                break;
            }
            l.expect_noblock(place.spec.name)?;
        }
    }
    Ok(())
}

/// A property with its value, or a clause. True for `at transform:`, whose
/// ATL is the block of the line.
fn property(
    l: &mut Lexer<'_>,
    place: Place<'_>,
    block: &mut Block,
    clauses: &mut Clauses,
    seen: &mut HashSet<String>,
    expected: &str,
) -> PResult<bool> {
    let spec = place.spec;
    let Some(name) = l.word() else {
        return Err(l.error(expected));
    };
    let once = |l: &Lexer<'_>, slot: &Option<String>| match slot {
        Some(_) => Err(l.error(format!("{name} may only appear once in a {} statement.", spec.name))),
        None => Ok(()),
    };
    if name == "tag" && spec.name == "screen" {
        once(l, &clauses.tag)?;
        let w = l.word();
        clauses.tag = Some(require(l, w, "word")?.to_string());
        return Ok(false);
    }
    if name == "as" && elements().contains_key(spec.name) {
        once(l, &clauses.variable)?;
        let w = l.word();
        clauses.variable = Some(require(l, w, "word")?.to_string());
        return Ok(false);
    }
    if !spec.keywords.contains(name) {
        let known = elements().contains_key(name) || STATEMENTS.contains(&name);
        return Err(l.error(if name == "break" || name == "continue" {
            format!("The {name} statement may only appear inside a for statement, or an if statement inside a for statement.")
        } else if known {
            format!("The {name} statement is not a valid child of the {} statement.", spec.name)
        } else {
            unknown(spec, name)
        }));
    }
    if name == "at" {
        let state = l.checkpoint();
        if l.keyword("transform") && l.match_str(":") {
            l.expect_eol()?;
            l.expect_block("ATL block")?;
            // Screens do not move yet: what the ATL ends at is not read.
            return Ok(true);
        }
        l.revert(state);
    }
    if !seen.insert(name.to_string()) {
        return Err(l.error(format!(
            "keyword argument '{name}' appears more than once in a {} statement.",
            spec.name
        )));
    }
    let Some(value) = l.comma_expression()? else {
        return Err(l.error(format!("the {name} keyword argument was not given a value.")));
    };
    block.keywords.push((name.to_string(), value));
    Ok(false)
}

/// The statements that are not elements.
const STATEMENTS: &[&str] = &[
    "if",
    "showif",
    "for",
    "python",
    "default",
    "use",
    "transclude",
    "pass",
    "has",
];

fn unknown(spec: &Spec, name: &str) -> String {
    let mut text = format!(
        "'{name}' is not a keyword argument or valid child of the {} statement.",
        spec.name
    );
    let mut words: Vec<&str> = spec.keywords.iter().map(String::as_str).collect();
    if spec.children != Children::None {
        words.extend(elements().keys());
        words.extend(STATEMENTS);
    }
    words.sort_unstable();
    let nearest = words.into_iter().map(|w| (distance(name, w), w)).min();
    if let Some((_, near)) = nearest.filter(|(d, _)| *d <= 2 && *d < name.len()) {
        text += &format!(" Did you mean: '{near}'?");
    }
    text
}

/// How many letters to add, drop or change to turn `a` into `b`.
fn distance(a: &str, b: &str) -> usize {
    let b: Vec<char> = b.chars().collect();
    let mut row: Vec<usize> = (0..=b.len()).collect();
    for (i, x) in a.chars().enumerate() {
        let mut before = std::mem::replace(&mut row[0], i + 1);
        for (j, y) in b.iter().enumerate() {
            let change = before + usize::from(x != *y);
            before = row[j + 1];
            row[j + 1] = change.min(before + 1).min(row[j] + 1);
        }
    }
    row[b.len()]
}

/// A child statement. The outer option is none when the line is not one;
/// the inner is none for `pass`.
fn statement(l: &mut Lexer<'_>, place: Place<'_>, layout: bool) -> PResult<Option<Option<Item>>> {
    let file = l.file().clone();
    let line = l.number();
    let item = |kind| {
        Ok(Some(Some(Item {
            file: file.clone(),
            line,
            kind,
        })))
    };
    let takes = place.spec.children != Children::None;
    if takes && l.match_str("$") {
        let code = l.rest();
        l.expect_noblock("one-line python")?;
        return item(ItemKind::Python(PyCode {
            source: code.text,
            file: file.clone(),
            line,
        }));
    }
    let Some(word) = l.word() else { return Ok(None) };
    // An element with no children may still hold `if` and `pass`.
    if !takes && !matches!(word, "if" | "pass") {
        return Ok(None);
    }
    if let Some(spec) = elements().get(word) {
        // `image` and `at` are names of properties too.
        if place.spec.keywords.contains(word) && !matches!(word, "text" | "image" | "icon") {
            return Ok(None);
        }
        return item(element(l, spec, layout)?);
    }
    if !(STATEMENTS.contains(&word) || place.in_loop && matches!(word, "break" | "continue")) {
        return Ok(None);
    }
    // `default` is a property of an input too.
    if word == "default" && place.spec.keywords.contains("default") {
        let state = l.checkpoint();
        let variable = l.word().is_some() && l.match_str("=") && !l.match_str("=");
        l.revert(state);
        if !variable {
            return Ok(None);
        }
    }
    if layout {
        return Err(l.error(format!(
            "The {word} statement cannot be used as a container for the has statement."
        )));
    }
    let end = |l: &mut Lexer<'_>| {
        l.expect_eol()?;
        l.expect_noblock(&format!("{word} statement"))
    };
    match word {
        "pass" => {
            end(l)?;
            Ok(Some(None))
        }
        "break" => {
            end(l)?;
            item(ItemKind::Break)
        }
        "continue" => {
            end(l)?;
            item(ItemKind::Continue)
        }
        "transclude" => {
            end(l)?;
            item(ItemKind::Transclude)
        }
        "python" => {
            require_str(l, ":")?;
            l.expect_eol()?;
            l.expect_block("python block")?;
            let source = l.python_block();
            let first = l.subblock().first().map_or(line + 1, |b| b.number);
            item(ItemKind::Python(PyCode {
                source,
                file: file.clone(),
                line: first,
            }))
        }
        "default" => {
            let w = l.word();
            let name = require(l, w, "word")?.to_string();
            require_str(l, "=")?;
            let value = l.rest();
            l.expect_noblock("default statement")?;
            item(ItemKind::Default { name, value })
        }
        "if" | "showif" => {
            let showif = word == "showif";
            // `showif` blocks hold children of their own.
            let inside = match showif {
                true => Place {
                    spec: loop_spec(),
                    ..place
                },
                false => place,
            };
            let condition = l.python_expression()?;
            require_str(l, ":")?;
            let mut entries = vec![(Some(condition), block_of(l, inside)?)];
            loop {
                let state = l.checkpoint();
                if !l.advance() {
                    break;
                }
                if l.keyword("elif") {
                    let condition = l.python_expression()?;
                    require_str(l, ":")?;
                    entries.push((Some(condition), block_of(l, inside)?));
                } else if l.keyword("else") {
                    require_str(l, ":")?;
                    entries.push((None, block_of(l, inside)?));
                    break;
                } else {
                    l.revert(state);
                    break;
                }
            }
            item(ItemKind::If { entries, showif })
        }
        "for" => {
            l.skip_whitespace();
            let start = l.pos();
            pattern(l)?;
            let target = l.text()[start..l.pos()].trim().to_string();
            let index = if l.keyword("index") {
                let e = l.say_expression()?;
                Some(require(l, e, "say_expression")?)
            } else {
                None
            };
            if !l.keyword("in") {
                return Err(l.error("expected 'in' not found."));
            }
            let items = l.python_expression()?;
            require_str(l, ":")?;
            let inside = Place {
                spec: loop_spec(),
                in_loop: true,
            };
            let block = block_of(l, inside)?;
            item(ItemKind::For {
                target,
                index,
                items,
                block,
            })
        }
        "use" => {
            let target = if l.keyword("expression") {
                let e = l.simple_expression(false, true, false)?;
                let e = require(l, e, "simple_expression")?;
                l.keyword("pass");
                UseTarget::Expression(e)
            } else {
                let w = l.word();
                UseTarget::Name(require(l, w, "word")?.to_string())
            };
            let arguments = parse_arguments(l)?;
            let (mut id, mut variable) = (None, None);
            loop {
                if l.keyword("id") {
                    let e = l.simple_expression(false, true, false)?;
                    id = Some(require(l, e, "simple_expression")?);
                } else if l.keyword("as") {
                    let w = l.word();
                    variable = Some(require(l, w, "word")?.to_string());
                } else {
                    break;
                }
            }
            let block = if l.match_str(":") {
                let inside = Place {
                    spec: use_spec(),
                    in_loop: false,
                };
                Some(block_of(l, inside)?)
            } else {
                end(l)?;
                None
            };
            item(ItemKind::Use {
                target,
                arguments,
                id,
                block,
                variable,
            })
        }
        _ => Ok(None),
    }
}

/// A loop's variables: a name, or names in a tuple.
fn pattern(l: &mut Lexer<'_>) -> PResult<()> {
    let mut any = false;
    loop {
        if l.match_str("(") {
            pattern(l)?;
            require_str(l, ")")?;
        } else if l.name().is_none() {
            break;
        }
        any = true;
        if !l.match_str(",") {
            break;
        }
    }
    match any {
        true => Ok(()),
        false => Err(l.error("expected variable or tuple pattern.")),
    }
}

fn element(l: &mut Lexer<'_>, spec: &'static Spec, layout: bool) -> PResult<ItemKind> {
    let mut positional = Vec::new();
    for _ in 0..spec.positional {
        match l.simple_expression(false, true, false)? {
            Some(e) => positional.push(e),
            None => break,
        }
    }
    let mut block = Block::default();
    let mut clauses = Clauses::default();
    let place = Place { spec, in_loop: false };
    let at = l.checkpoint();
    contents(l, place, &mut block, &mut clauses, layout)?;
    if positional.len() != spec.positional && !block.keywords.iter().any(|(k, _)| k == "arguments") {
        l.revert(at);
        return Err(l.error(format!(
            "{} statement expects {} positional arguments, got {}.",
            spec.name,
            spec.positional,
            positional.len()
        )));
    }
    Ok(ItemKind::Element {
        name: spec.name,
        positional,
        block,
        variable: clauses.variable,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ast::{Ast, NodeKind};
    use crate::{parse_file, Registry, ScriptFile};

    fn read(source: &str) -> Result<ScreenBody, String> {
        let file = ScriptFile::read("Story/a.rks", source);
        let mut ast = Ast::default();
        let parsed = parse_file(&mut ast, &Registry::renkatsu(), &file);
        if let Some(d) = parsed.diagnostics.first() {
            return Err(d.to_string());
        }
        ast.nodes
            .iter()
            .find_map(|n| match &n.kind {
                NodeKind::Screen { body, .. } => Some((**body).clone()),
                _ => None,
            })
            .ok_or_else(|| "no screen".into())
    }

    /// The tree as short text: names, properties, children.
    fn told(block: &Block) -> String {
        let mut out: Vec<String> = block.keywords.iter().map(|(k, v)| format!("{k}={}", v.text)).collect();
        for item in &block.children {
            out.push(match &item.kind {
                ItemKind::Element {
                    name,
                    positional,
                    block,
                    variable,
                } => {
                    let at: Vec<&str> = positional.iter().map(|p| p.text.as_str()).collect();
                    let named = variable.as_ref().map(|v| format!(" as {v}")).unwrap_or_default();
                    format!("{name}({}){named}[{}]", at.join(" "), told(block))
                }
                ItemKind::If { entries, .. } => entries
                    .iter()
                    .map(|(c, b)| format!("if {}[{}]", c.as_ref().map_or("-", |c| &c.text), told(b)))
                    .collect::<Vec<_>>()
                    .join(" "),
                ItemKind::For {
                    target, items, block, ..
                } => format!("for {target} in {}[{}]", items.text, told(block)),
                ItemKind::Python(code) => format!("${}@{}", code.source.trim(), code.line),
                ItemKind::Default { name, value } => format!("default {name}={}", value.text),
                ItemKind::Use { target, block, .. } => {
                    let UseTarget::Name(name) = target else { panic!() };
                    format!("use {name}[{}]", block.as_ref().map(told).unwrap_or_default())
                }
                other => format!("{other:?}").to_lowercase(),
            });
        }
        out.join(", ")
    }

    #[test]
    fn a_screen_reads_as_ren_py_reads_it() {
        let body = read(
            r##"screen shop(items, title="Shop"):
    tag menu
    zorder 10
    default chosen = None
    $ total = 0
    frame:
        style_prefix "shop" xalign 0.5
        has vbox
        spacing 4
        text title size 30
        for i, (name, cost) in items:
            if cost > 3:
                continue
            textbutton "[name]":
                action SetScreenVariable("chosen", i)
                if chosen == i:
                    text_bold True
                hover_background "#f80"
        python:
            a = 1
            b = 2
    use footer(1):
        text "x"
"##,
        )
        .unwrap();
        assert_eq!(body.tag.as_deref(), Some("menu"));
        assert_eq!(
            told(&body.block),
            "zorder=10, default chosen=None, $total = 0@5, frame()[style_prefix=\"shop\", xalign=0.5, \
             vbox()[spacing=4, text(title)[size=30], for i, (name, cost) in items[if cost > 3[continue], \
             textbutton(\"[name]\")[action=SetScreenVariable(\"chosen\", i), hover_background=\"#f80\", \
             if chosen == i[text_bold=True]]], $a = 1\nb = 2@20]], use footer[text(\"x\")[]]"
        );
    }

    #[test]
    fn mistakes_name_what_was_meant() {
        let wrong = |line: &str| read(&format!("screen a():\n    {line}\n")).unwrap_err();
        assert!(wrong("textbuton \"a\"").contains("Did you mean: 'textbutton'?"));
        assert!(wrong("text \"a\" colour \"#fff\"").contains("Did you mean: 'color'?"));
        assert!(wrong("text \"a\" size 3 size 4").contains("appears more than once"));
        assert!(wrong("grid 2:\n        text \"a\"").contains("grid statement expects 2 positional arguments, got 1."));
        assert!(wrong("break").contains("only appear inside a for statement"));
        assert!(wrong("text \"a\":\n        frame").contains("not a valid child of the text statement"));
    }
}
