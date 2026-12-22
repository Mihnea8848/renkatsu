// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the look does to AiComi's eyes: `EyeLookMaterialControll.Update`
//! moves each iris on its material, and `FaceBlendShape.OnLateUpdate`
//! lowers the lids of eyes that look down or aside. Where the eyes look is
//! `crate::gaze`'s.

use super::materials::EyeRanges;
use crate::eye_control::OPEN_MAX_LIMIT;
use crate::gaze::EyeLook;
use crate::scene::{Instance, Scene};
use rk_unityfs::UValue;
use rk_vfs::Assets;

/// The look's rates, sideways for the left and right eye and upward, from
/// -1 to 1.
type Rates = ([f32; 2], f32);

/// Values of the head prefab's scripts.
#[derive(Debug, Clone, Default)]
pub struct Look {
    /// Each iris's renderer and the ranges of its script.
    irises: Vec<(usize, EyeRanges)>,
    /// `EyeLookUpCorrect`, `EyeLookDownCorrect`, `EyeLookSideCorrect`.
    correct: [f32; 3],
    /// The rates of eyes looking straight ahead.
    ahead: Rates,
}

impl Look {
    pub fn read(assets: &Assets, head: &Instance, gaze: Option<&EyeLook>) -> Self {
        let mut look = Look {
            ahead: gaze.map_or(([0.0; 2], 0.0), |g| g.turned(0, 0.0, 0.0)),
            ..Default::default()
        };
        for (_, script) in &head.scripts {
            let Ok(o) = script.read() else { continue };
            if let Some(ranges) = EyeRanges::read(&o) {
                let renderer = o
                    .pptr("_renderer")
                    .and_then(|p| assets.deref(&script.file, p))
                    .and_then(|r| head.renderer_keys.get(&r.key()).copied());
                look.irises.extend(renderer.map(|r| (r, ranges)));
            }
            let correct = ["EyeLookUpCorrect", "EyeLookDownCorrect", "EyeLookSideCorrect"]
                .map(|name| o.get(name).and_then(UValue::as_f32));
            if let [Some(up), Some(down), Some(side)] = correct {
                look.correct = [up, down, side];
            }
        }
        look
    }

    /// How far the eyes open between blinks, for the card's limit.
    pub fn open_limit(&self, eyes_open_max: f32, rates: Option<Rates>) -> f32 {
        let (h, v) = rates.unwrap_or(self.ahead);
        let [up, down, side] = self.correct;
        let open_max = eyes_open_max.clamp(0.0, OPEN_MAX_LIMIT);
        let part = |most: f32, rate: f32| most * rate.abs().sqrt().min(1.0);
        let turned = if v > 0.0 { part(up, v) } else { -part(down, v) } - part(side, h[0]);
        (1.0 - up).min(open_max) + open_max * turned.max(-down.max(side)).min(up)
    }

    pub fn place_irises(&self, scene: &mut Scene, rates: Option<Rates>) {
        for (r, ranges) in &self.irises {
            if let Some(m) = scene.renderers[*r].materials.first_mut() {
                m.set_color("_Eye_position_add", ranges.gaze(rates.unwrap_or(self.ahead)));
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn looking_down_lowers_the_lids() {
        let look = Look {
            correct: [0.0, 0.33, 0.0],
            ..Default::default()
        };
        assert_eq!(look.open_limit(1.0, None), 0.92);
        assert_eq!(look.open_limit(1.0, Some(([0.0; 2], 0.5))), 0.92);
        let down = look.open_limit(1.0, Some(([0.0; 2], -0.25)));
        assert!((down - 0.92 * (1.0 - 0.165)).abs() < 1e-6);
    }

    /// The iris places a game capture holds for eyes turned 0.8904 degrees
    /// aside and 0.5005 down.
    #[test]
    fn the_irises_move_as_in_the_game() {
        let ranges = |right: bool, look: [f32; 2]| EyeRanges {
            right,
            size: [[0.0; 2]; 2],
            pupil: [[0.0; 2]; 2],
            highlight: [[0.0; 2]; 2],
            look: [look, [-0.07, 0.2]],
        };
        let rate = |min: f32, max: f32| (0.8904 - min) / (max - min) * 2.0 - 1.0;
        let rates = ([rate(-36.0, 23.0), rate(-23.0, 36.0)], -0.5005 / 25.0);
        let left = ranges(false, [-0.18, 0.05]).gaze(rates);
        let right = ranges(true, [-0.05, 0.18]).gaze(rates);
        assert!((left[2] + 0.03618985).abs() < 1e-5 && (left[3] - 0.0677025).abs() < 1e-5);
        assert!((right[2] - 0.04313218).abs() < 1e-5);
    }
}
