// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! A change of a scene's light that takes time, as when a game's evening
//! comes. The scene itself has its new values at once; what is drawn glides
//! to them from the old ones, while characters and camera go on.
//!
//! The light baked into a map and a table of colours can not glide. The
//! game fades from the old picture to the new one instead.

use glam::Vec3;
use rk_render::effects::StudioEffects;

use crate::scene::{sun_angles, Content, LightKind, ObjectId, Scene};

/// How a scene is lit.
#[derive(Clone)]
pub struct Lit {
    effects: StudioEffects,
    map: Option<MapLit>,
    lights: Vec<LightLit>,
}

#[derive(Clone)]
struct MapLit {
    intensity: f32,
    decay: f32,
    /// The sun's heading and elevation in degrees, once a map is drawn.
    sun: Option<[f32; 2]>,
}

#[derive(Clone)]
struct LightLit {
    id: ObjectId,
    shown: bool,
    /// It lights characters by itself: another in its place can not blend
    /// with it.
    alone: bool,
    color: [f32; 3],
    intensity: f32,
}

impl Lit {
    /// `sun` is the way to the map's own sun, for a map that keeps it.
    pub fn of(scene: &Scene, effects: StudioEffects, sun: Option<[f32; 3]>) -> Lit {
        let mut lit = Lit {
            effects,
            map: None,
            lights: Vec::new(),
        };
        for o in scene.objects() {
            match &o.content {
                Content::Map {
                    light_intensity,
                    filter_decay,
                    sun: turned,
                    ..
                } if lit.map.is_none() => {
                    lit.map = Some(MapLit {
                        intensity: *light_intensity,
                        decay: *filter_decay,
                        sun: turned.or_else(|| sun.map(|s| sun_angles(Vec3::from(s)))),
                    });
                }
                Content::Light {
                    light,
                    color,
                    intensity,
                    ..
                } => lit.lights.push(LightLit {
                    id: o.id,
                    shown: scene.shown(o.id),
                    alone: *light == LightKind::Character,
                    color: *color,
                    intensity: *intensity,
                }),
                _ => {}
            }
        }
        lit
    }

    /// Whether what is drawn can go from this to `to` bit by bit.
    pub fn glides_to(&self, to: &Lit) -> bool {
        let swapped = |l: &LightLit| l.alone && to.light(l.id).is_some_and(|t| t.shown != l.shown);
        self.effects.toward(&to.effects, 0.0).is_some() && !self.lights.iter().any(swapped)
    }

    fn light(&self, id: ObjectId) -> Option<&LightLit> {
        self.lights.iter().find(|l| l.id == id)
    }
}

/// A change that goes on.
pub struct Glide {
    from: Lit,
    seconds: f32,
    passed: f32,
}

impl Glide {
    pub fn new(from: Lit, seconds: f32) -> Glide {
        Glide {
            from,
            seconds,
            passed: 0.0,
        }
    }

    pub fn pass(&mut self, seconds: f32) {
        self.passed += seconds;
    }

    pub fn over(&self) -> bool {
        self.passed >= self.seconds
    }

    /// `scene`, which is lit as `to`, with the light it has by now, and its
    /// effects.
    pub fn at(&self, scene: &Scene, to: &Lit) -> (Scene, StudioEffects) {
        let part = (self.passed / self.seconds).clamp(0.0, 1.0);
        let mix = |a: f32, b: f32| a + (b - a) * part;
        let mut scene = scene.clone();
        let map = scene
            .objects()
            .iter()
            .find(|o| matches!(o.content, Content::Map { .. }))
            .map(|o| o.id);
        if let (Some(id), Some(a), Some(b)) = (map, &self.from.map, &to.map) {
            if let Some(Content::Map {
                light_intensity,
                filter_decay,
                sun,
                ..
            }) = scene.get_mut(id).map(|o| &mut o.content)
            {
                *light_intensity = mix(a.intensity, b.intensity);
                *filter_decay = mix(a.decay, b.decay);
                if let (Some(a), Some(b), true) = (a.sun, b.sun, a.sun != b.sun) {
                    // The short way round.
                    let turn = (b[0] - a[0] + 180.0).rem_euclid(360.0) - 180.0;
                    *sun = Some([(a[0] + turn * part).rem_euclid(360.0), mix(a[1], b[1])]);
                }
            }
        }
        for light in &to.lights {
            let Some(was) = self.from.light(light.id) else { continue };
            let Some(object) = scene.get_mut(light.id) else {
                continue;
            };
            let strength = |l: &LightLit| if l.shown { l.intensity } else { 0.0 };
            if was.shown {
                object.visible = true;
            }
            if let Content::Light { color, intensity, .. } = &mut object.content {
                *intensity = mix(strength(was), strength(light));
                // One that was off comes on in its new colour.
                *color = match (was.shown, light.shown) {
                    (true, true) => std::array::from_fn(|i| mix(was.color[i], light.color[i])),
                    (true, false) => was.color,
                    (false, _) => light.color,
                };
            }
        }
        let effects = self.from.effects.toward(&to.effects, part);
        (scene, effects.unwrap_or_else(|| to.effects.clone()))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::MapTime;

    fn lit(scene: &Scene) -> Lit {
        Lit::of(scene, StudioEffects::default(), Some([0.0, 1.0, 0.0]))
    }

    fn half_way(from: &Scene, to: &Scene) -> Scene {
        let mut glide = Glide::new(lit(from), 2.0);
        glide.pass(1.0);
        assert!(!glide.over());
        glide.at(to, &lit(to)).0
    }

    fn lamp(scene: &Scene, id: ObjectId) -> (f32, [f32; 3]) {
        match scene.get(id).unwrap().content {
            Content::Light { intensity, color, .. } if scene.shown(id) => (intensity, color),
            _ => (0.0, [0.0; 3]),
        }
    }

    fn set(scene: &mut Scene, id: ObjectId, strong: f32, tint: [f32; 3]) {
        if let Content::Light { intensity, color, .. } = &mut scene.get_mut(id).unwrap().content {
            (*intensity, *color) = (strong, tint);
        }
    }

    #[test]
    fn lights_glide_and_come_on_and_go_out_by_and_by() {
        let mut from = Scene::new();
        let id = from.add("Lamp", Content::light_of(LightKind::Point), None);
        set(&mut from, id, 1.0, [1.0, 0.0, 0.0]);
        let mut to = from.clone();
        set(&mut to, id, 2.0, [0.0, 0.0, 1.0]);
        assert_eq!(lamp(&half_way(&from, &to), id), (1.5, [0.5, 0.0, 0.5]));

        let mut off = to.clone();
        off.get_mut(id).unwrap().visible = false;
        assert_eq!(lamp(&half_way(&from, &off), id), (0.5, [1.0, 0.0, 0.0]));
        assert_eq!(lamp(&half_way(&off, &to), id), (1.0, [0.0, 0.0, 1.0]));
        assert!(lit(&from).glides_to(&lit(&off)));
    }

    #[test]
    fn one_character_light_does_not_glide_into_another() {
        let mut from = Scene::new();
        let id = from.add("Rim", Content::light(), None);
        let mut to = from.clone();
        to.get_mut(id).unwrap().visible = false;
        assert!(!lit(&from).glides_to(&lit(&to)));
        from.get_mut(id).unwrap().visible = false;
        assert!(lit(&from).glides_to(&lit(&to)));
    }

    #[test]
    fn the_sun_takes_the_short_way_round() {
        let turned = |angles: [f32; 2], strong: f32| {
            let mut scene = Scene::new();
            let id = scene.add("Court", Content::map("Maps/Court.rkmap".into(), MapTime::Day), None);
            if let Content::Map {
                sun, light_intensity, ..
            } = &mut scene.get_mut(id).unwrap().content
            {
                (*sun, *light_intensity) = (Some(angles), strong);
            }
            scene
        };
        let half = half_way(&turned([350.0, 10.0], 1.0), &turned([30.0, 40.0], 0.5));
        assert_eq!(half.map_light(), 0.75);
        let [heading, elevation] = sun_angles(Vec3::from(half.map_sun().unwrap()));
        assert!((heading - 10.0).abs() < 0.01 && (elevation - 25.0).abs() < 0.01);
    }
}
