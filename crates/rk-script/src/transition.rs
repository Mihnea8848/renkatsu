// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! How one picture changes into the next, as the story describes it to the
//! host (`python/_rk_transition.py` makes it). What each kind looks like
//! follows Ren'Py (renpy/display/transition.py, MIT).

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};

/// What a transition changes.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Deserialize, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum Layer {
    /// The picture of the scene.
    Picture,
    /// The screens over it.
    Screens,
    /// Both, as one picture.
    All,
}

/// The transitions an interaction shows with.
pub type Changes = BTreeMap<Layer, Change>;

/// A picture that changes: a transition between two others, or, at the
/// ends of the tree, one of those it starts from.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
#[serde(tag = "does", rename_all = "snake_case")]
pub enum Change {
    /// What showed before.
    Old,
    /// What shows from now on.
    New,
    Color {
        color: [f32; 4],
    },
    /// A picture file of the project, repeated at its own size if `tile`.
    Picture {
        file: String,
        #[serde(default)]
        tile: bool,
    },
    /// Shows `of` for a while.
    Rest {
        seconds: f64,
        of: Box<Change>,
    },
    Dissolve {
        seconds: f64,
        from: Box<Change>,
        to: Box<Change>,
        #[serde(default)]
        pace: Pace,
    },
    /// A dissolve that comes first where `by` is light, or dark with
    /// `reverse`. `ramp` is how soft its edge is, up to 256.
    Shape {
        seconds: f64,
        from: Box<Change>,
        to: Box<Change>,
        by: Mask,
        ramp: f32,
        reverse: bool,
        #[serde(default)]
        pace: Pace,
    },
    /// Squares grow over `from` in `steps`, and shrink again over `to`.
    Pixellate {
        seconds: f64,
        steps: u32,
        from: Box<Change>,
        to: Box<Change>,
    },
    /// Parts of two pictures move, one over the other.
    Move {
        seconds: f64,
        under: Part,
        over: Part,
    },
    /// The picture moves from `start` to `end` in each `period`.
    Shake {
        seconds: f64,
        of: Box<Change>,
        start: [f32; 2],
        end: [f32; 2],
        /// Which of those are parts of the screen, not pixels.
        parts: [bool; 4],
        period: f64,
        /// To the end and back in a period.
        bounce: bool,
        repeat: bool,
        #[serde(default)]
        pace: Pace,
    },
    /// One after the other.
    Series {
        parts: Vec<Change>,
    },
}

/// What shapes a dissolve.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
#[serde(untagged)]
pub enum Mask {
    /// One of Renkatsu's own.
    Pattern { pattern: Pattern },
    /// A picture file of the project, over the whole screen, or repeated at
    /// its own size if `tile`.
    File {
        file: String,
        #[serde(default)]
        tile: bool,
    },
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Deserialize, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum Pattern {
    Blinds,
    Squares,
}

/// A part of a picture that moves, in parts of the screen: which part at
/// the start and at the end (x, y, width, height), and where that is.
#[derive(Clone, Debug, PartialEq, Deserialize, Serialize)]
pub struct Part {
    pub of: Box<Change>,
    pub crop: [[f32; 4]; 2],
    pub at: [[f32; 2]; 2],
}

/// How far along it is at even steps of its time; empty for an even pace.
#[derive(Clone, Debug, Default, PartialEq, Deserialize, Serialize)]
#[serde(transparent)]
pub struct Pace(pub Vec<f32>);

impl Pace {
    /// How far along a transition is after a part of its time.
    pub fn at(&self, part: f64) -> f32 {
        let part = part.clamp(0.0, 1.0);
        let Some(last) = self.0.len().checked_sub(1).filter(|last| *last > 0) else {
            return part as f32;
        };
        let at = part * last as f64;
        let from = (at as usize).min(last - 1);
        let (a, b) = (self.0[from], self.0[from + 1]);
        a + (b - a) * (at - from as f64) as f32
    }
}

impl Change {
    /// How long it takes.
    pub fn seconds(&self) -> f64 {
        match self {
            Change::Old | Change::New | Change::Color { .. } | Change::Picture { .. } => 0.0,
            Change::Rest { seconds, .. }
            | Change::Dissolve { seconds, .. }
            | Change::Shape { seconds, .. }
            | Change::Pixellate { seconds, .. }
            | Change::Move { seconds, .. }
            | Change::Shake { seconds, .. } => *seconds,
            Change::Series { parts } => parts.iter().map(Change::seconds).sum(),
        }
    }

    /// The part of a series that shows after `t` seconds, and its own time.
    pub fn part(parts: &[Change], mut t: f64) -> Option<(&Change, f64)> {
        let last = parts.len().checked_sub(1)?;
        for part in &parts[..last] {
            if t < part.seconds() {
                return Some((part, t));
            }
            t -= part.seconds();
        }
        Some((&parts[last], t))
    }

    /// Whether the new picture shows after `t` seconds, so that it has to
    /// be there.
    pub fn needs_new(&self, t: f64) -> bool {
        match self {
            Change::New => true,
            Change::Old | Change::Color { .. } | Change::Picture { .. } => false,
            Change::Rest { of, .. } | Change::Shake { of, .. } => of.needs_new(t),
            Change::Dissolve { seconds, from, to, .. } | Change::Shape { seconds, from, to, .. } => {
                to.needs_new(t) || t < *seconds && from.needs_new(t)
            }
            Change::Pixellate { seconds, from, to, .. } => match t < seconds / 2.0 {
                true => from.needs_new(t),
                false => to.needs_new(t),
            },
            Change::Move { under, over, .. } => under.of.needs_new(t) || over.of.needs_new(t),
            Change::Series { parts } => Change::part(parts, t).is_some_and(|(part, t)| part.needs_new(t)),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn dissolve(seconds: f64, from: Change, to: Change) -> Change {
        Change::Dissolve {
            seconds,
            from: Box::new(from),
            to: Box::new(to),
            pace: Pace::default(),
        }
    }

    #[test]
    fn a_fade_needs_the_new_picture_only_in_its_second_half() {
        let black = Change::Color {
            color: [0.0, 0.0, 0.0, 1.0],
        };
        let fade = Change::Series {
            parts: vec![
                dissolve(0.5, Change::Old, black.clone()),
                dissolve(0.5, black, Change::New),
            ],
        };
        assert_eq!(fade.seconds(), 1.0);
        assert!(!fade.needs_new(0.0) && !fade.needs_new(0.49));
        assert!(fade.needs_new(0.5) && fade.needs_new(2.0));
        assert!(dissolve(0.5, Change::Old, Change::New).needs_new(0.0));
    }

    #[test]
    fn a_pace_is_read_between_its_steps() {
        assert_eq!(Pace::default().at(0.25), 0.25);
        let slow = Pace(vec![0.0, 0.1, 1.0]);
        assert_eq!(
            [0.0, 0.25, 0.5, 1.0, 3.0].map(|p| slow.at(p)),
            [0.0, 0.05, 0.1, 1.0, 1.0]
        );
        assert!((slow.at(0.75) - 0.55).abs() < 1e-6);
    }
}
