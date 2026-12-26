// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! How things on a page come in: faded, moved or scaled into place.

use egui::emath::TSTransform;
use egui::{Pos2, Ui, Vec2};

/// The curve of a movement, as the two inner points of a cubic Bézier.
type Curve = [f32; 4];

pub const OUT: Curve = [0.22, 0.8, 0.3, 1.0];
/// Goes a little past the end and comes back.
pub const POP: Curve = [0.2, 1.5, 0.4, 1.0];
const IN: Curve = [0.42, 0.0, 1.0, 1.0];

fn ease([x1, y1, x2, y2]: Curve, x: f32) -> f32 {
    if x <= 0.0 || x >= 1.0 {
        return x.clamp(0.0, 1.0);
    }
    let at = |a: f32, b: f32, t: f32| {
        let u = 1.0 - t;
        3.0 * u * u * t * a + 3.0 * u * t * t * b + t * t * t
    };
    let (mut low, mut high) = (0.0, 1.0);
    for _ in 0..16 {
        let mid = (low + high) / 2.0;
        if at(x1, x2, mid) < x {
            low = mid;
        } else {
            high = mid;
        }
    }
    at(y1, y2, low)
}

/// Where a thing is on its way in or out.
#[derive(Debug, Clone, Copy)]
pub struct Way {
    pub opacity: f32,
    pub shift: Vec2,
    pub scale: f32,
}

impl Way {
    /// Draws `add` on its way; a scale keeps `center` in place.
    pub fn show<R>(self, ui: &mut Ui, center: Pos2, add: impl FnOnce(&mut Ui) -> R) -> R {
        let shift = self.shift + center.to_vec2() * (1.0 - self.scale);
        ui.scope(|ui| {
            ui.multiply_opacity(self.opacity);
            ui.with_visual_transform(TSTransform::new(shift, self.scale), add).inner
        })
        .inner
    }
}

/// The time since a page came, in seconds. Endless when the system asks
/// for calm, so everything is in place at once.
#[derive(Debug, Clone, Copy)]
pub struct Age(pub f32);

impl Age {
    pub fn part(self, delay: f32, long: f32, curve: Curve) -> f32 {
        ease(curve, (self.0 * 1000.0 - delay) / long)
    }

    /// Fades in from `from` away; times in milliseconds.
    pub fn come(self, delay: f32, long: f32, from: Vec2) -> Way {
        let t = self.part(delay, long, OUT);
        Way {
            opacity: t,
            shift: from * (1.0 - t),
            scale: 1.0,
        }
    }

    pub fn rise(self, delay: f32, long: f32) -> Way {
        self.come(delay, long, Vec2::new(0.0, 10.0))
    }

    pub fn pop(self, delay: f32, long: f32, from: f32) -> Way {
        let t = self.part(delay, long, POP);
        Way {
            opacity: t.min(1.0),
            shift: Vec2::ZERO,
            scale: from + (1.0 - from) * t,
        }
    }

    /// Fades out towards `to`.
    pub fn leave(self, long: f32, to: Vec2) -> Way {
        let t = self.part(0.0, long, IN);
        Way {
            opacity: 1.0 - t,
            shift: to * t,
            scale: 1.0,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn movements_start_and_end_in_place() {
        for curve in [OUT, POP, IN] {
            assert_eq!(ease(curve, 0.0), 0.0);
            assert_eq!(ease(curve, 1.0), 1.0);
        }
        assert!(ease(POP, 0.6) > 1.0);
        let way = Age(f32::INFINITY).rise(500.0, 300.0);
        assert_eq!((way.opacity, way.shift), (1.0, Vec2::ZERO));
    }
}
