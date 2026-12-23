// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Where the things a story lets the player pick are on the game's screen,
//! and which of them is under the pointer.

use egui::{Pos2, Rect, Vec2};
use glam::Vec3;
use rk_script::ui::{Length, Thing};

use crate::gizmo::View;
use crate::live::Live;
use crate::pictures::Board;
use crate::scene::{Content, FlagShape, ObjectId, Scene};
use crate::story;

/// The radius of a flag that is a place alone, in metres.
const POINT: f32 = 0.12;

/// The things of one frame.
#[derive(Clone, Default)]
pub struct Spots {
    /// Each with the box around what shows of it, none where nothing does.
    found: Vec<(Thing, Option<Rect>)>,
    under: Option<Thing>,
}

impl Spots {
    #[cfg(test)]
    pub fn of(found: Vec<(Thing, Option<Rect>)>, under: Option<Thing>) -> Spots {
        Spots { found, under }
    }

    pub fn rect(&self, thing: &Thing) -> Option<Rect> {
        self.found.iter().find(|(t, _)| t == thing)?.1
    }

    pub fn under(&self, thing: &Thing) -> bool {
        self.under.as_ref() == Some(thing)
    }

    /// Those that are nowhere, in the order they were asked for.
    pub fn lost(&self, thing: &Thing) -> Option<(usize, usize)> {
        let lost: Vec<&Thing> = self.found.iter().filter(|f| f.1.is_none()).map(|f| &f.0).collect();
        Some((lost.iter().position(|t| *t == thing)?, lost.len()))
    }
}

/// The game's picture as the player sees it.
pub struct Sight<'a> {
    pub live: Option<&'a Live>,
    pub scene: &'a Scene,
    /// The 2D pictures, while there are any.
    pub board: Option<&'a Board>,
    /// Where all of it is.
    pub screen: Rect,
    /// Points to a pixel of the game's own screen.
    pub unit: f32,
    pub pixels_per_point: f32,
}

/// What is in front where two are under the pointer.
#[derive(Clone, Copy, PartialEq, PartialOrd)]
enum Depth {
    /// By how many pictures lie over it.
    Picture(usize),
    /// By how far it is, in metres.
    World(f32),
    Area,
}

impl Sight<'_> {
    pub fn find(&self, things: &[&Thing], pointer: Option<Pos2>) -> Spots {
        let mut spots = Spots::default();
        let mut first: Option<Depth> = None;
        for thing in things {
            let (rect, depth) = match thing {
                Thing::Area(area) => self.area(area, pointer),
                Thing::Tag(tag) => match self.picture(tag, pointer) {
                    Some(found) => found,
                    None => self.object(story::actor(self.scene, tag), pointer),
                },
                Thing::Name(name) => self.object(story::pickable(self.scene, name), pointer),
            };
            let rect = rect.map(|r| r.intersect(self.screen)).filter(|r| r.is_positive());
            if let Some(depth) = depth.filter(|d| rect.is_some() && first.is_none_or(|f| *d < f)) {
                first = Some(depth);
                spots.under = Some((*thing).clone());
            }
            spots.found.push(((*thing).clone(), rect));
        }
        spots
    }

    /// A place in the pixels of the 2D pictures, in the window's points.
    fn point(&self, pixels: glam::Vec2) -> Pos2 {
        self.screen.min + Vec2::new(pixels.x, pixels.y) / self.pixels_per_point
    }

    fn pixels(&self, at: Pos2) -> glam::Vec2 {
        let at = (at - self.screen.min) * self.pixels_per_point;
        glam::Vec2::new(at.x, at.y)
    }

    fn area(&self, area: &[Length; 4], pointer: Option<Pos2>) -> (Option<Rect>, Option<Depth>) {
        // Over 2D pictures it is measured as they are.
        let (from, size, unit) = match self.board.and_then(Board::own_screen) {
            Some((from, size, unit)) => (
                self.point(from),
                Vec2::new(size.x, size.y),
                unit / self.pixels_per_point,
            ),
            None => (self.screen.min, self.screen.size() / self.unit, self.unit),
        };
        let [x, y, w, h] = area;
        let at = Vec2::new(x.of(size.x), y.of(size.y));
        let size = Vec2::new(w.of(size.x), h.of(size.y));
        let rect = Rect::from_min_size(from + at * unit, size * unit);
        (Some(rect), pointer.filter(|p| rect.contains(*p)).map(|_| Depth::Area))
    }

    /// None if no picture has the tag.
    fn picture(&self, tag: &str, pointer: Option<Pos2>) -> Option<(Option<Rect>, Option<Depth>)> {
        let shown = self.board?.find(tag, pointer.map(|p| self.pixels(p)))?;
        let rect = Rect::from_min_max(self.point(shown.min), self.point(shown.max));
        Some((Some(rect), shown.under.map(Depth::Picture)))
    }

    fn object(&self, id: Option<ObjectId>, pointer: Option<Pos2>) -> (Option<Rect>, Option<Depth>) {
        let (Some(id), Some(live)) = (id.filter(|id| self.scene.shown(*id)), self.live) else {
            return (None, None);
        };
        let view = View::of(&live.cam.orbit.camera(), self.screen);
        // The 2D pictures may show the 3D view smaller, or moved.
        let turned = self.board.and_then(Board::scene_at);
        let full = glam::Vec2::new(self.screen.width(), self.screen.height());
        let to = |at: Pos2| match &turned {
            Some(m) => {
                let part = (at - self.screen.min) / self.screen.size();
                self.point(m.transform_point2(glam::Vec2::new(part.x, part.y)))
            }
            None => at,
        };
        let back = |at: Pos2| match &turned {
            Some(m) => {
                let part = m.inverse().transform_point2(self.pixels(at)) * full;
                self.screen.min + Vec2::new(part.x, part.y)
            }
            None => at,
        };
        let ray = pointer.map(|p| view.ray(back(p)));
        let mut rect = Rect::NOTHING;
        let mut each = |world: Vec3| {
            if let Some(at) = view.screen(world) {
                rect.extend_with(to(at));
            }
        };
        let far = match self.scene.get(id).map(|o| &o.content) {
            Some(Content::Flag { shape, size, .. }) => {
                let m = self.scene.world(id);
                flag(*shape, Vec3::from(*size), m, ray, &mut each)
            }
            _ => {
                live.around(self.scene, id).into_iter().for_each(&mut each);
                // Hair and clothes reach further than the joints.
                let near = rect.expand2(rect.size() * 0.25);
                let on = ray.filter(|_| pointer.is_some_and(|p| near.contains(p)));
                on.and_then(|(origin, dir)| live.meets(self.scene, id, origin, dir))
            }
        };
        (rect.is_finite().then_some(rect), far.map(Depth::World))
    }
}

/// How far along a ray a flag's space begins. `each` gets the points around
/// that space.
fn flag(
    shape: FlagShape,
    size: Vec3,
    world: glam::Mat4,
    ray: Option<(Vec3, Vec3)>,
    each: &mut dyn FnMut(Vec3),
) -> Option<f32> {
    let (_, turn, at) = world.to_scale_rotation_translation();
    let half = match shape {
        FlagShape::Box => size * 0.5,
        FlagShape::Sphere => Vec3::splat(size.x),
        FlagShape::Point => Vec3::splat(POINT),
    };
    if shape == FlagShape::Box {
        for i in 0..8 {
            let side = |bit: usize| if i & bit == 0 { -1.0 } else { 1.0 };
            each(at + turn * (half * Vec3::new(side(1), side(2), side(4))));
        }
    } else {
        let ring = |k: usize| (k as f32 / 16.0 * std::f32::consts::TAU).sin_cos();
        for (a, b) in [(Vec3::X, Vec3::Y), (Vec3::X, Vec3::Z), (Vec3::Y, Vec3::Z)] {
            (0..16).map(ring).for_each(|(s, c)| each(at + (a * c + b * s) * half.x));
        }
    }
    let (origin, dir) = ray?;
    let back = turn.inverse();
    let (origin, dir) = (back * (origin - at), back * dir);
    if shape == FlagShape::Box {
        let inv = dir.recip();
        let (a, b) = ((-half - origin) * inv, (half - origin) * inv);
        let (near, far) = (a.min(b).max_element(), a.max(b).min_element());
        (far >= near.max(0.0)).then_some(near.max(0.0))
    } else {
        let middle = -origin.dot(dir);
        let aside = (origin + dir * middle).length_squared();
        let reach = (half.x * half.x - aside).max(-1.0);
        (reach >= 0.0 && middle + reach.sqrt() >= 0.0).then(|| (middle - reach.sqrt()).max(0.0))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_area_is_a_part_of_the_screen() {
        let scene = Scene::new();
        let sight = Sight {
            live: None,
            scene: &scene,
            board: None,
            screen: Rect::from_min_size(Pos2::new(100.0, 50.0), Vec2::new(960.0, 540.0)),
            unit: 0.5,
            pixels_per_point: 1.0,
        };
        let area = |x: i64, w: f64| {
            Thing::Area([
                Length::Pixels(x),
                Length::Part(0.5),
                Length::Part(w),
                Length::Pixels(200),
            ])
        };
        let (left, right) = (area(200, 0.25), area(1800, 0.5));
        let gone = Thing::Name("Door".to_owned());
        let spots = sight.find(&[&left, &right, &gone], Some(Pos2::new(210.0, 330.0)));
        assert_eq!(
            spots.rect(&left),
            Some(Rect::from_min_size(Pos2::new(200.0, 320.0), Vec2::new(240.0, 100.0)))
        );
        assert!(spots.under(&left) && !spots.under(&right));
        // What is past the edge does not count.
        assert_eq!(spots.rect(&right).map(|r| r.width()), Some(60.0));
        assert_eq!((spots.lost(&left), spots.lost(&gone)), (None, Some((0, 1))));
    }

    #[test]
    fn a_ray_meets_a_flags_space() {
        let at = glam::Mat4::from_translation(Vec3::new(0.0, 1.0, 5.0));
        let ray = |x: f32| Some((Vec3::new(x, 1.0, 0.0), Vec3::Z));
        let far = |shape, x| flag(shape, Vec3::new(2.0, 1.0, 1.0), at, ray(x), &mut |_| {});
        assert_eq!(far(FlagShape::Box, 0.9), Some(4.5));
        assert_eq!(far(FlagShape::Box, 1.1), None);
        assert_eq!(far(FlagShape::Sphere, 0.0), Some(3.0));
        assert_eq!(far(FlagShape::Sphere, 2.1), None);
        assert_eq!(far(FlagShape::Point, 0.0), Some(5.0 - POINT));
        let behind = Some((Vec3::new(0.0, 1.0, 20.0), Vec3::Z));
        assert_eq!(flag(FlagShape::Sphere, Vec3::ONE, at, behind, &mut |_| {}), None);
    }
}
