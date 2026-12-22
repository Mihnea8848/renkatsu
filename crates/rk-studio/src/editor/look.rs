// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! How a script is drawn: its colours, its size, and its lines laid out
//! one by one, so that a change lays out only the lines it touches.

use std::collections::{BTreeMap, HashMap};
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

    fn color(self, token: Token) -> Color32 {
        let [keyword, speaker, name, dialogue, string, tag, field, number, comment] = match self {
            ScriptColors::ScriptPage => [
                0x7fa6cf, 0xf2a94b, 0xffffff, 0xeccaa6, 0xc4c4c4, 0xa995d6, 0x74cfb8, 0x9fcf8a, 0x7c7c7c,
            ],
            ScriptColors::Studio => [
                0x6cb0f5, 0xf2a94b, 0xe6d38a, 0xdedede, 0xc4c4c4, 0xb39ae6, 0x74cfb8, 0x9fcf8a, 0x8a8a8a,
            ],
            ScriptColors::Quiet => [
                0x8f9aa8, 0xf0a040, 0xd0d0d0, 0xf4f4f4, 0xb0b0b0, 0x7d8590, 0x7d8590, 0xb0b0b0, 0x6e6e6e,
            ],
            ScriptColors::Vivid => [
                0xc78be0, 0x62b6ff, 0xf0d070, 0xe6a784, 0xc98f70, 0x6fd0c8, 0x6fd0c8, 0xa8d48c, 0x6d9a5b,
            ],
        };
        let hex: u32 = match token {
            Token::Keyword => keyword,
            Token::Speaker => speaker,
            Token::Name => name,
            Token::Dialogue => dialogue,
            Token::String => string,
            Token::Tag => tag,
            Token::Field => field,
            Token::Number => number,
            Token::Comment => comment,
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
}

impl Laid {
    /// The text laid out for a width, as it was when nothing changed.
    pub fn get(&mut self, ui: &Ui, text: &str, registry: &Registry, style: &Style<'_>, width: f32) -> Arc<Galley> {
        let scale = ui.ctx().pixels_per_point();
        let key = style.key(width, scale);
        if let Some(galley) = &self.galley {
            if self.key == key && galley.job.text == text {
                return galley.clone();
            }
        }
        if self.key != key {
            self.known.clear();
        }
        self.key = key;
        self.letter = ui.fonts_mut(|f| f.glyph_width(&style.font(), ' '));
        self.lines.clear();
        let spans = highlight(text, registry);
        let mut next = 0;
        let mut rows = Vec::new();
        let mut known = HashMap::new();
        let mut start = 0;
        for line in text.split('\n') {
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
            self.lines.push(Line {
                indent,
                label: line.starts_with("label ") && line.trim_end().ends_with(':'),
            });
            let mut h = DefaultHasher::new();
            (line, &pieces).hash(&mut h);
            let hash = h.finish();
            let row = known
                .get(&hash)
                .or_else(|| self.known.get(&hash))
                .cloned()
                .unwrap_or_else(|| lay(ui, line, &pieces, style, width, indent as f32 * self.letter));
            known.insert(hash, row.clone());
            rows.push(row);
            start = end + 1;
        }
        // An empty line is in the block of the line after it.
        let mut after = 0;
        for (line, text) in self.lines.iter_mut().rev().zip(text.rsplit('\n')) {
            if text.trim().is_empty() {
                line.indent = after;
            }
            after = line.indent;
        }
        self.known = known;
        // A job without a section counts as empty and would not be drawn.
        let whole = LayoutJob::single_section(text.to_owned(), TextFormat::simple(style.font(), style.plain));
        let galley = Arc::new(Galley::concat(Arc::new(whole), &rows, scale));
        self.galley = Some(galley.clone());
        galley
    }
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
        let own = (*token == Token::Speaker).then(|| style.speakers.get(text)).flatten();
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
