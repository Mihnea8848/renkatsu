// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! How a script is drawn: its colours, its size, and its lines laid out
//! one by one, so that a change lays out only the lines it touches.

use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::hash::{DefaultHasher, Hash, Hasher};
use std::sync::Arc;

use egui::text::{LayoutJob, TextFormat};
use egui::{Color32, FontId, Galley, Ui};
use rk_script::{highlight, Registry, Token};
use serde::{Deserialize, Serialize};

/// The text size a script starts with, and how far it goes.
pub const SIZE: f32 = 14.0;
pub const SIZES: std::ops::RangeInclusive<f32> = 9.0..=32.0;

/// The colours of the characters, by the name that speaks.
pub type Speakers = BTreeMap<String, Color32>;

/// The sets of colours a script is written in.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default, Serialize, Deserialize)]
#[serde(rename_all = "kebab-case")]
pub enum ScriptColors {
    #[default]
    ScriptPage,
    Studio,
    Quiet,
    Vivid,
}

impl ScriptColors {
    pub const ALL: [ScriptColors; 4] = [
        ScriptColors::ScriptPage,
        ScriptColors::Studio,
        ScriptColors::Quiet,
        ScriptColors::Vivid,
    ];

    pub fn label(self) -> &'static str {
        match self {
            ScriptColors::ScriptPage => "Script page",
            ScriptColors::Studio => "Studio",
            ScriptColors::Quiet => "Quiet",
            ScriptColors::Vivid => "Vivid",
        }
    }

    pub fn color(self, token: Token) -> Color32 {
        // The kinds and their hues follow what code editors have in common:
        // yellow functions, teal classes, pale green numbers, violet for
        // the words that decide what comes next.
        let [page, studio, quiet, vivid]: [u32; 4] = match token {
            Token::Keyword => [0x7fa6cf, 0x6cb0f5, 0x8f9aa8, 0x5fa8e6],
            Token::Control => [0xc295c8, 0xc48fd6, 0xa9b4c2, 0xd187dc],
            Token::Speaker => [0xf2a94b, 0xf2a94b, 0xf0a040, 0xf07f8a],
            Token::Name => [0xffffff, 0xa6d5fa, 0xd0d0d0, 0x9cdcfe],
            Token::Label => [0xffffff, 0xe6d38a, 0xe8e8e8, 0xf0d070],
            Token::Function => [0xdcd3a0, 0xdcdcaa, 0xc0c0c0, 0xe6e08a],
            Token::Type => [0x7cc4ae, 0x4ec9b0, 0xc0c0c0, 0x3fd6b4],
            Token::Parameter => [0xa5b9c9, 0x9cc4dc, 0x9a9a9a, 0x8fcbe8],
            Token::Constant => [0x6fbfe0, 0x4fc1ff, 0xb0b0b0, 0x4fc1ff],
            Token::Image => [0x8cc79c, 0x7fd0a0, 0xc4ccd4, 0x86d98f],
            Token::Sound => [0xdb9db8, 0xe59cc0, 0xc4ccd4, 0xf08fc0],
            Token::Dialogue => [0xeccaa6, 0xdedede, 0xf4f4f4, 0xe6a784],
            Token::String => [0xc4c4c4, 0xc4c4c4, 0xb0b0b0, 0xc98f70],
            Token::Tag => [0xa995d6, 0xb39ae6, 0x7d8590, 0xb9a0f0],
            Token::Field => [0x74cfb8, 0x74cfb8, 0x7d8590, 0x6fd0c8],
            Token::Number => [0xb5cea8, 0xb5cea8, 0xb0b0b0, 0xb5e08c],
            Token::Comment => [0x7c7c7c, 0x8a8a8a, 0x6e6e6e, 0x6d9a5b],
        };
        let hex = match self {
            ScriptColors::ScriptPage => page,
            ScriptColors::Studio => studio,
            ScriptColors::Quiet => quiet,
            ScriptColors::Vivid => vivid,
        };
        Color32::from_rgb((hex >> 16) as u8, (hex >> 8) as u8, hex as u8)
    }
}

/// A character's colour, lighter when it is too dark to read here.
pub fn readable([r, g, b]: [u8; 3]) -> Color32 {
    let light = |c: Color32| 0.299 * f32::from(c.r()) + 0.587 * f32::from(c.g()) + 0.114 * f32::from(c.b());
    let color = Color32::from_rgb(r, g, b);
    let short = (120.0 - light(color)) / (255.0 - light(color)).max(1.0);
    if short > 0.0 {
        color.lerp_to_gamma(Color32::WHITE, short)
    } else {
        color
    }
}

/// What a text is drawn with.
#[derive(Clone, Copy)]
pub struct Style<'a> {
    pub colors: ScriptColors,
    pub size: f32,
    /// The colour of text that is nothing special.
    pub plain: Color32,
    pub speakers: &'a Speakers,
}

impl Style<'_> {
    pub fn font(&self) -> FontId {
        FontId::monospace(self.size)
    }

    pub fn row(&self) -> f32 {
        (self.size * 1.72).round()
    }

    /// Tells one look from another.
    fn key(&self, width: f32, scale: f32) -> u64 {
        let mut h = DefaultHasher::new();
        (self.colors, self.plain, self.speakers).hash(&mut h);
        [self.size, width, scale].map(f32::to_bits).hash(&mut h);
        h.finish()
    }
}

/// What the editor draws around a line.
#[derive(Clone, Copy)]
pub struct Line {
    /// The spaces it starts with; an empty line has those of the next.
    pub indent: usize,
    pub label: bool,
    pub blank: bool,
    /// It is in a block that is folded.
    pub hidden: bool,
}

/// A text as it is drawn.
#[derive(Default)]
pub struct Laid {
    key: u64,
    galley: Option<Arc<Galley>>,
    pub lines: Vec<Line>,
    /// The width of a character.
    pub letter: f32,
    /// The lines laid out, by what they hold.
    known: HashMap<u64, Arc<Galley>>,
    /// The lines whose blocks are folded.
    folds: BTreeSet<usize>,
    /// The folds changed since the last layout.
    refolded: bool,
}

impl Laid {
    /// The text laid out for a width, as it was when nothing changed.
    pub fn get(&mut self, ui: &Ui, text: &str, registry: &Registry, style: &Style<'_>, width: f32) -> Arc<Galley> {
        let scale = ui.ctx().pixels_per_point();
        let key = style.key(width, scale);
        if let Some(galley) = &self.galley {
            if self.key == key && !self.refolded && galley.job.text == text {
                return galley.clone();
            }
            if !self.folds.is_empty() {
                self.folds = moved(&self.folds, &galley.job.text, text);
            }
        }
        self.refolded = false;
        if self.key != key {
            self.known.clear();
        }
        self.key = key;
        self.letter = ui.fonts_mut(|f| f.glyph_width(&style.font(), ' '));
        self.lines = text.split('\n').map(Line::of).collect();
        // An empty line is in the block of the line after it.
        let mut after = 0;
        for line in self.lines.iter_mut().rev() {
            if line.blank {
                line.indent = after;
            }
            after = line.indent;
        }
        let folds = std::mem::take(&mut self.folds);
        self.folds = folds.into_iter().filter(|l| self.folds_at(*l)).collect();
        for fold in &self.folds {
            for n in block(&self.lines, *fold) {
                self.lines[n].hidden = true;
            }
        }
        let spans = highlight(text, registry);
        let mut next = 0;
        let mut rows = Vec::new();
        let mut known = HashMap::new();
        let mut start = 0;
        for (n, line) in text.split('\n').enumerate() {
            let end = start + line.len();
            // The pieces in this line; one may go on over several.
            let mut pieces = Vec::new();
            while let Some((span, token)) = spans.get(next) {
                let (from, to) = (span.start as usize, span.end as usize);
                if from >= end {
                    break;
                }
                if to > start {
                    pieces.push((from.max(start) - start, to.min(end) - start, *token));
                }
                if to > end {
                    break;
                }
                next += 1;
            }
            let indent = line.len() - line.trim_start_matches(' ').len();
            let hidden = self.lines[n].hidden;
            let mut h = DefaultHasher::new();
            (line, &pieces, hidden).hash(&mut h);
            let hash = h.finish();
            let row = known
                .get(&hash)
                .or_else(|| self.known.get(&hash))
                .cloned()
                .unwrap_or_else(|| match hidden {
                    true => flat(ui, line),
                    false => lay(ui, line, &pieces, style, width, indent as f32 * self.letter),
                });
            known.insert(hash, row.clone());
            rows.push(row);
            start = end + 1;
        }
        self.known = known;
        // A job without a section counts as empty and would not be drawn.
        let whole = LayoutJob::single_section(text.to_owned(), TextFormat::simple(style.font(), style.plain));
        let galley = Arc::new(Galley::concat(Arc::new(whole), &rows, scale));
        self.galley = Some(galley.clone());
        galley
    }

    /// Whether a line has a block that can be folded.
    pub fn folds_at(&self, line: usize) -> bool {
        let next = self.lines.get(line + 1);
        let own = self.lines.get(line).filter(|l| !l.blank);
        own.is_some_and(|own| next.is_some_and(|n| n.indent > own.indent))
    }

    pub fn folded(&self, line: usize) -> bool {
        self.folds.contains(&line)
    }

    /// The lines of the block of a line.
    pub fn block(&self, line: usize) -> std::ops::Range<usize> {
        block(&self.lines, line)
    }

    /// The line whose block a line is in, for the outermost that is folded.
    pub fn over(&self, line: usize) -> Option<usize> {
        self.folds.iter().copied().find(|f| self.block(*f).contains(&line))
    }

    /// Folds the block of a line, or opens it.
    pub fn toggle(&mut self, line: usize) {
        if !self.folds.remove(&line) && self.folds_at(line) {
            self.folds.insert(line);
        }
        self.refolded = true;
    }

    /// Opens every block that hides a line.
    pub fn reveal(&mut self, line: usize) {
        let lines = &self.lines;
        self.folds.retain(|f| !block(lines, *f).contains(&line));
        self.refolded = true;
    }

    /// Folds every block that is in no other.
    pub fn fold_all(&mut self) {
        let all = (0..self.lines.len()).filter(|n| self.lines[*n].indent == 0 && self.folds_at(*n));
        self.folds = all.collect();
        self.refolded = true;
    }

    pub fn open_all(&mut self) {
        self.folds.clear();
        self.refolded = true;
    }

    /// The line whose block is folded from a line: its own, or else the
    /// one it is in.
    pub fn header(&self, line: usize) -> Option<usize> {
        if self.folds_at(line) && !self.folded(line) {
            return Some(line);
        }
        let own = self.lines.get(line)?.indent;
        (0..line)
            .rev()
            .find(|n| !self.lines[*n].blank && self.lines[*n].indent < own)
    }
}

impl Line {
    fn of(line: &str) -> Line {
        Line {
            indent: line.len() - line.trim_start_matches(' ').len(),
            label: line.starts_with("label ") && line.trim_end().ends_with(':'),
            blank: line.trim().is_empty(),
            hidden: false,
        }
    }
}

/// The lines after one that are further in.
fn block(lines: &[Line], line: usize) -> std::ops::Range<usize> {
    let Some(own) = lines.get(line) else { return 0..0 };
    let count = lines[line + 1..].iter().take_while(|l| l.indent > own.indent).count();
    line + 1..line + 1 + count
}

/// The folded lines, where they are after a change of the text.
fn moved(folds: &BTreeSet<usize>, old: &str, new: &str) -> BTreeSet<usize> {
    let lines = |t: &str| t.matches('\n').count() + 1;
    let (before, after) = (lines(old), lines(new));
    let same = old.split('\n').zip(new.split('\n')).take_while(|(a, b)| a == b).count();
    let end = old
        .rsplit('\n')
        .zip(new.rsplit('\n'))
        .take_while(|(a, b)| a == b)
        .count();
    let end = end.min(before.min(after) - same.min(before.min(after)));
    let keep = |line: &usize| match *line {
        line if line < same || before == after => Some(line),
        line if line >= before - end => Some(line + after - before),
        _ => None,
    };
    folds.iter().filter_map(keep).collect()
}

/// A line that takes no room. Its characters are there, so that places
/// in the text are where the text box expects them.
fn flat(ui: &Ui, line: &str) -> Arc<Galley> {
    let mut job = LayoutJob::single_section(
        line.to_owned(),
        TextFormat {
            font_id: FontId::monospace(1.0),
            color: Color32::TRANSPARENT,
            line_height: Some(0.0),
            ..Default::default()
        },
    );
    job.wrap.max_width = f32::INFINITY;
    job.keep_trailing_whitespace = true;
    ui.fonts_mut(|f| f.layout_job(job))
}

/// A few lines of code on their own, coloured as if they stood between
/// `around`, with the letters in `lit` marked as new.
pub fn snippet(
    ui: &Ui,
    registry: &Registry,
    style: &Style<'_>,
    around: (&str, &str),
    text: &str,
    lit: std::ops::Range<usize>,
    width: f32,
) -> Arc<Galley> {
    let whole = format!("{}{text}{}", around.0, around.1);
    let before = around.0.len();
    let size = style.size.min(14.0) - 0.5;
    let mut job = LayoutJob::default();
    job.wrap.max_width = width;
    let mut put = |from: usize, to: usize, color: Color32| {
        // Cut where the marked letters begin and end.
        let cuts = [from, lit.start.clamp(from, to), lit.end.clamp(from, to), to];
        for (n, cut) in cuts.windows(2).enumerate().filter(|(_, c)| c[0] < c[1]) {
            let background = if n == 1 {
                Color32::from_rgb(38, 74, 48)
            } else {
                Color32::TRANSPARENT
            };
            let format = TextFormat {
                font_id: FontId::monospace(size),
                color,
                background,
                line_height: Some((size * 1.5).round()),
                valign: egui::Align::Center,
                ..Default::default()
            };
            job.append(&text[cut[0]..cut[1]], 0.0, format);
        }
    };
    let mut at = 0;
    for (span, token) in highlight(&whole, registry) {
        let from = (span.start as usize).max(before) - before;
        let to = (span.end as usize).max(before) - before;
        let (from, to) = (from.min(text.len()), to.min(text.len()));
        if from >= to {
            continue;
        }
        put(at, from, style.plain);
        let own = matches!(token, Token::Speaker | Token::Image)
            .then(|| style.speakers.get(&text[from..to]))
            .flatten();
        put(from, to, own.copied().unwrap_or(style.colors.color(token)));
        at = to;
    }
    put(at, text.len(), style.plain);
    ui.fonts_mut(|f| f.layout_job(job))
}

/// One line laid out. Where it does not fit, it goes on below as far in
/// as it starts.
fn lay(
    ui: &Ui,
    line: &str,
    pieces: &[(usize, usize, Token)],
    style: &Style<'_>,
    width: f32,
    indent: f32,
) -> Arc<Galley> {
    let format = |color| TextFormat {
        font_id: style.font(),
        color,
        line_height: Some(style.row()),
        valign: egui::Align::Center,
        ..Default::default()
    };
    let mut job = LayoutJob {
        keep_trailing_whitespace: true,
        ..Default::default()
    };
    job.wrap.max_width = width;
    let mut at = 0;
    for (from, to, token) in pieces {
        if *from > at {
            job.append(&line[at..*from], 0.0, format(style.plain));
        }
        let text = &line[*from..*to];
        let own = matches!(token, Token::Speaker | Token::Image)
            .then(|| style.speakers.get(text))
            .flatten();
        job.append(text, 0.0, format(own.copied().unwrap_or(style.colors.color(*token))));
        at = *to;
    }
    if at < line.len() || line.is_empty() {
        job.append(&line[at..], 0.0, format(style.plain));
    }
    let galley = ui.fonts_mut(|f| f.layout_job(job.clone()));
    if galley.rows.len() < 2 || indent <= 0.0 || indent > width * 0.5 {
        return galley;
    }
    job.wrap.max_width = width - indent;
    let mut galley = (*ui.fonts_mut(|f| f.layout_job(job))).clone();
    for row in galley.rows.iter_mut().skip(1) {
        row.pos.x += indent;
    }
    Arc::new(galley)
}
