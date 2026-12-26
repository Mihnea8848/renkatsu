// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What the look does to AiComi's eyes: `EyeLookMaterialControll.Update`
//! moves each iris on its material, and `FaceBlendShape.OnLateUpdate`
//! lowers the lids of eyes that look down or aside. Where the eyes look is
//! `crate::gaze`'s. The face settings that Koikatsu's plugins gave the
//! irises (the roll, the size, the shaking highlights) work here as there.

use super::materials::EyeRanges;
use crate::eye_control::OPEN_MAX_LIMIT;
use crate::face::{shake_factor, Face};
use crate::gaze::EyeLook;
use crate::scene::{Instance, Scene};
use rk_unityfs::UValue;
use rk_vfs::Assets;

/// The look's rates, sideways for the left and right eye and upward, from
/// -1 to 1.
type Rates = ([f32; 2], f32);

const HIGHLIGHTS: [&str; 3] = [
    "_Highlight_01_position",
    "_Highlight_02_position",
    "_Highlight_03_position",
];

#[derive(Debug, Clone)]
struct Iris {
    renderer: usize,
    ranges: EyeRanges,
    /// What the card made of the material: `_Eye_position`'s scale, the
    /// pupil's `_Pipil_size` and the highlights' places.
    scale: [f32; 2],
    pupil: [f32; 4],
    highlights: [[f32; 4]; 3],
}

/// Values of the head prefab's scripts.
#[derive(Debug, Clone, Default)]
pub struct Look {
    irises: Vec<Iris>,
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
                look.irises.extend(renderer.map(|renderer| Iris {
                    renderer,
                    ranges,
                    scale: [1.0; 2],
                    pupil: [1.0, 1.0, 0.0, 0.0],
                    highlights: [[2.0, 2.0, 0.0, 0.0]; 3],
                }));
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

    /// Keeps where the card put the irises, once their materials are
    /// filled in.
    pub fn keep_places(&mut self, scene: &Scene) {
        for iris in &mut self.irises {
            let Some(m) = scene.renderers[iris.renderer].materials.first() else {
                continue;
            };
            if let Some(eye) = m.colors.get("_Eye_position") {
                iris.scale = [eye[0], eye[1]];
            }
            if let Some(size) = m.colors.get("_Pipil_size") {
                iris.pupil = *size;
            }
            for (place, name) in iris.highlights.iter_mut().zip(HIGHLIGHTS) {
                *place = m.colors.get(name).copied().unwrap_or(*place);
            }
        }
    }

    /// Places the irises for the look's rates and the face's settings, with
    /// shaking highlights where they are `seconds` after they began.
    pub fn place_irises(&self, scene: &mut Scene, rates: Option<Rates>, face: &Face, seconds: f32) {
        let small = face.eye_small.clamp(0.0, 1.0);
        let roll = face.eye_y.clamp(0.0, 0.5);
        for iris in &self.irises {
            let Some(m) = scene.renderers[iris.renderer].materials.first_mut() else {
                continue;
            };
            // The plugins add to the iris texture's scale and take the roll
            // from its offset; this shader wants a factor on the scale, and
            // the place in the eye's own coordinates.
            let grown = iris.scale.map(|s| (s + small) / s);
            let mut add = iris.ranges.gaze(rates.unwrap_or(self.ahead));
            add[0] *= grown[0];
            add[1] *= grown[1];
            add[3] -= roll / (iris.scale[1] + small);
            m.set_color("_Eye_position_add", add);
            // `_Eye_position_add` scales the highlights but not the pupil.
            let [w, h, z, last] = iris.pupil;
            m.set_color("_Pipil_size", [w * grown[0], h * grown[1], z, last]);
            // `HideEyeHighlight`.
            m.set_float("_Highlight_power", if face.hide_highlight { 0.0 } else { 1.0 });
            // The game keeps a switch for shaking eyes and never moves them
            // by it, so they shake by Koikatsu's rule.
            let shake = match face.shaking {
                true => shake_factor(seconds, usize::from(iris.ranges.right)),
                false => [1.0; 2],
            };
            for (place, name) in iris.highlights.iter().zip(HIGHLIGHTS) {
                let [w, h] = [0, 1].map(|i| 1.0 + (place[i] - 1.0) * shake[i]);
                m.set_color(name, [w, h, place[2], place[3]]);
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
