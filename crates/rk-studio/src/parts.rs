// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! What a hotspot is on: the furniture in its space. The meshes of a map
//! hold a whole room, so they are taken apart where their triangles do not
//! touch.

use std::collections::HashMap;
use std::sync::Arc;

use glam::{Mat4, Vec2, Vec3};

use crate::scene::{FlagShape, ObjectId};

/// How much of a part a space has to hold.
const HELD: f32 = 0.5;

/// How much of one has to be between those, and how near to them that is, in
/// metres.
const AMONG: f32 = 0.9;
const NEXT_TO: f32 = 0.04;

/// Where a flag is, and how large.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Space {
    pub shape: FlagShape,
    /// A box's sides, or a sphere's radius first.
    pub size: Vec3,
    pub world: Mat4,
}

impl Space {
    fn half(&self) -> Vec3 {
        match self.shape {
            FlagShape::Box => self.size * 0.5,
            FlagShape::Sphere => Vec3::splat(self.size.x),
            FlagShape::Point => Vec3::ZERO,
        }
    }

    /// From the world to the flag, which a scale does not change.
    fn inverse(&self) -> Mat4 {
        let (_, turn, at) = self.world.to_scale_rotation_translation();
        Mat4::from_rotation_translation(turn, at).inverse()
    }

    /// Whether some of a mesh may be in it.
    pub fn near(&self, mesh: &Mesh) -> bool {
        let to = self.inverse() * mesh.world;
        let (low, high) = (Vec3::from(mesh.bounds.0), Vec3::from(mesh.bounds.1));
        let (mut a, mut b) = (Vec3::INFINITY, Vec3::NEG_INFINITY);
        for i in 0..8 {
            let pick = |bit: usize, axis: usize| if i & bit == 0 { low[axis] } else { high[axis] };
            let at = to.transform_point3(Vec3::new(pick(1, 0), pick(2, 1), pick(4, 2)));
            (a, b) = (a.min(at), b.max(at));
        }
        self.shape != FlagShape::Point && a.cmple(self.half()).all() && b.cmpge(-self.half()).all()
    }
}

/// What a flag is on, for as long as nothing around it moves.
pub struct Found {
    pub flag: ObjectId,
    /// Three points each, in the world.
    pub triangles: Arc<Vec<[f32; 3]>>,
    space: Space,
    from: Vec<(usize, Mat4)>,
}

impl Found {
    pub fn new(flag: ObjectId, space: Space, near: &[Mesh]) -> Found {
        Found {
            flag,
            triangles: Arc::new(within(&space, near)),
            space,
            from: near.iter().map(Mesh::key).collect(),
        }
    }

    pub fn still(&self, space: &Space, near: &[Mesh]) -> bool {
        self.space == *space && self.from.iter().copied().eq(near.iter().map(Mesh::key))
    }
}

pub struct Mesh<'a> {
    pub positions: &'a [[f32; 3]],
    pub indices: &'a [u32],
    pub bounds: ([f32; 3], [f32; 3]),
    pub world: Mat4,
}

impl Mesh<'_> {
    fn key(&self) -> (usize, Mat4) {
        (self.positions.as_ptr() as usize, self.world)
    }

    /// The part each triangle belongs to.
    fn parts(&self) -> Vec<usize> {
        let mut same: HashMap<[u32; 3], usize> = HashMap::new();
        let points: Vec<usize> = self
            .positions
            .iter()
            .enumerate()
            .map(|(i, p)| *same.entry(p.map(|v| (v + 0.0).to_bits())).or_insert(i))
            .collect();
        let mut up: Vec<usize> = (0..points.len()).collect();
        let point = |i: u32| points[i as usize];
        for t in self.indices.chunks_exact(3) {
            let first = top(&mut up, point(t[0]));
            for i in &t[1..] {
                let other = top(&mut up, point(*i));
                up[other] = first;
            }
        }
        let first = self.indices.chunks_exact(3).map(|t| point(t[0]));
        first.map(|p| top(&mut up, p)).collect()
    }
}

fn top(up: &mut [usize], mut i: usize) -> usize {
    while up[i] != i {
        up[i] = up[up[i]];
        i = up[i];
    }
    i
}

/// The triangles of what is in `space`, out of the meshes near it. Furniture
/// is made of boards and handles that do not touch: those the space holds
/// most of, and then all that is between them, such as the books of a
/// shelf. Where there is none, as in the middle of a wall, a box cuts it out.
fn within(space: &Space, meshes: &[Mesh]) -> Vec<[f32; 3]> {
    let (half, inverse) = (space.half(), space.inverse());
    let mut parts: Vec<Part> = Vec::new();
    for mesh in meshes {
        let to = inverse * mesh.world;
        let at: Vec<Vec3> = mesh
            .positions
            .iter()
            .map(|p| to.transform_point3(Vec3::from(*p)))
            .collect();
        let mut places: HashMap<usize, usize> = HashMap::new();
        for (t, part) in mesh.indices.chunks_exact(3).zip(mesh.parts()) {
            let place = *places.entry(part).or_insert_with(|| {
                parts.push(Part::default());
                parts.len() - 1
            });
            parts[place].add([0, 1, 2].map(|i| at[t[i] as usize]));
        }
    }
    let held: Vec<&Part> = parts.iter().filter(|p| p.share(-half, half) >= HELD).collect();
    let mut found = Vec::new();
    if held.is_empty() {
        if space.shape == FlagShape::Box {
            let triangles = parts.iter().flat_map(|p| p.corners.chunks_exact(3));
            triangles.for_each(|t| clip([t[0], t[1], t[2]], half, &mut found));
        }
    } else {
        let low = held.iter().fold(Vec3::INFINITY, |low, p| low.min(p.low)) - NEXT_TO;
        let high = held.iter().fold(Vec3::NEG_INFINITY, |high, p| high.max(p.high)) + NEXT_TO;
        let among = parts.iter().filter(|p| p.share(low, high) >= AMONG);
        found.extend(among.flat_map(|p| &p.corners));
        close_gaps(&mut found);
    }
    let back = inverse.inverse();
    found.into_iter().map(|p| back.transform_point3(p).to_array()).collect()
}

/// How finely `close_gaps` looks, over the longest side.
const CELLS: f32 = 320.0;

/// How flat something is for `close_gaps`, its depth to its next side.
const FLAT: f32 = 0.4;

/// Fills what can be seen through in something flat but is closed all
/// around, as above the books of a shelf, so that the outline goes only
/// around the whole.
fn close_gaps(corners: &mut Vec<Vec3>) {
    let low = corners.iter().copied().fold(Vec3::INFINITY, Vec3::min);
    let high = corners.iter().copied().fold(Vec3::NEG_INFINITY, Vec3::max);
    let size = high - low;
    let axis = (0..3).min_by(|a, b| size[*a].total_cmp(&size[*b])).unwrap_or(0);
    let (u, v) = ((axis + 1) % 3, (axis + 2) % 3);
    if size[axis] > size[u].min(size[v]) * FLAT {
        return;
    }
    let cell = (size.max_element() / CELLS).max(0.002);
    let mut fills = Vec::new();
    // One free cell around it all.
    let wide = ((high[u] - low[u]) / cell) as usize + 3;
    let tall = ((high[v] - low[v]) / cell) as usize + 3;
    let flat = |p: Vec3| Vec2::new((p[u] - low[u]) / cell + 1.0, (p[v] - low[v]) / cell + 1.0);
    let mut taken = vec![false; wide * tall];
    for t in corners.chunks_exact(3) {
        cover([flat(t[0]), flat(t[1]), flat(t[2])], wide, &mut taken);
    }
    let mut open = vec![0];
    while let Some(at) = open.pop() {
        if std::mem::replace(&mut taken[at], true) {
            continue;
        }
        let (x, y) = (at % wide, at / wide);
        open.extend((x > 0).then(|| at - 1));
        open.extend((x + 1 < wide).then_some(at + 1));
        open.extend((y > 0).then(|| at - wide));
        open.extend((y + 1 < tall).then_some(at + wide));
    }
    let corner = |x: usize, y: usize| {
        let mut p = (low + high) / 2.0;
        p[u] = low[u] + (x as f32 - 1.0) * cell;
        p[v] = low[v] + (y as f32 - 1.0) * cell;
        p
    };
    for y in 0..tall {
        let mut x = 0;
        while x < wide {
            let from = x;
            while x < wide && !taken[y * wide + x] {
                x += 1;
            }
            if x > from {
                let [a, b, c, d] = [corner(from, y), corner(x, y), corner(x, y + 1), corner(from, y + 1)];
                fills.extend([a, b, c, a, c, d]);
            }
            x += 1;
        }
    }
    corners.extend(fills);
}

/// Marks the cells a triangle covers the middle of.
fn cover(t: [Vec2; 3], wide: usize, taken: &mut [bool]) {
    let area = (t[1] - t[0]).perp_dot(t[2] - t[0]);
    if area.abs() < 1e-6 {
        return;
    }
    let low = t[0].min(t[1]).min(t[2]);
    let high = t[0].max(t[1]).max(t[2]);
    for y in (low.y - 0.5).ceil() as usize..(high.y + 0.5).floor() as usize {
        for x in (low.x - 0.5).ceil() as usize..(high.x + 0.5).floor() as usize {
            let p = Vec2::new(x as f32 + 0.5, y as f32 + 0.5);
            let side = |a: Vec2, b: Vec2| (b - a).perp_dot(p - a) / area;
            // A little over its edge, so that neighbours leave no slit.
            if side(t[0], t[1]).min(side(t[1], t[2])).min(side(t[2], t[0])) >= -1e-4 {
                taken[y * wide + x] = true;
            }
        }
    }
}

/// Triangles that touch, seen from the flag.
struct Part {
    corners: Vec<Vec3>,
    low: Vec3,
    high: Vec3,
}

impl Default for Part {
    fn default() -> Part {
        Part {
            corners: Vec::new(),
            low: Vec3::INFINITY,
            high: Vec3::NEG_INFINITY,
        }
    }
}

impl Part {
    fn add(&mut self, triangle: [Vec3; 3]) {
        for p in triangle {
            self.low = self.low.min(p);
            self.high = self.high.max(p);
        }
        self.corners.extend(triangle);
    }

    /// How much of the room it takes is between two corners.
    fn share(&self, low: Vec3, high: Vec3) -> f32 {
        // What is flat takes a little room too.
        let (from, to) = (self.low - 0.005, self.high + 0.005);
        let shared = (to.min(high) - from.max(low)).max(Vec3::ZERO);
        (shared / (to - from)).element_product()
    }
}

/// The part of a triangle in a box around the origin.
fn clip(triangle: [Vec3; 3], half: Vec3, out: &mut Vec<Vec3>) {
    let mut shape = triangle.to_vec();
    for axis in 0..3 {
        for side in [-1.0, 1.0] {
            let depth = |p: Vec3| half[axis] - side * p[axis];
            let mut kept = Vec::with_capacity(shape.len() + 1);
            for (i, &a) in shape.iter().enumerate() {
                let b = shape[(i + 1) % shape.len()];
                let (da, db) = (depth(a), depth(b));
                if da >= 0.0 {
                    kept.push(a);
                }
                if (da >= 0.0) != (db >= 0.0) {
                    kept.push(a.lerp(b, da / (da - db)));
                }
            }
            shape = kept;
        }
    }
    for i in 2..shape.len() {
        out.extend([shape[0], shape[i - 1], shape[i]]);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A box from `low` to `high`, as twelve triangles.
    fn solid(low: Vec3, high: Vec3, positions: &mut Vec<[f32; 3]>, indices: &mut Vec<u32>) {
        let first = positions.len() as u32;
        for i in 0..8 {
            let pick = |bit: usize, axis: usize| if i & bit == 0 { low[axis] } else { high[axis] };
            positions.push([pick(1, 0), pick(2, 1), pick(4, 2)]);
        }
        for [a, b, c, d] in [
            [0, 1, 3, 2],
            [4, 6, 7, 5],
            [0, 4, 5, 1],
            [2, 3, 7, 6],
            [0, 2, 6, 4],
            [1, 5, 7, 3],
        ] {
            indices.extend([a, b, c, a, c, d].map(|i| first + i));
        }
    }

    /// A floor with two shelves, in one mesh as in the game's maps.
    fn room(space: &Space) -> Vec<Vec3> {
        let (mut positions, mut indices) = (Vec::new(), Vec::new());
        for (low, high) in [
            ([-5.0, -0.1, -5.0], [5.0, 0.0, 5.0]),
            // Two boards with books between them.
            ([1.0, 0.0, 1.0], [1.05, 2.0, 1.4]),
            ([1.95, 0.0, 1.0], [2.0, 2.0, 1.4]),
            ([1.1, 0.02, 1.1], [1.4, 0.2, 1.3]),
            ([3.0, 0.0, 1.0], [4.0, 2.0, 1.4]),
        ] {
            solid(low.into(), high.into(), &mut positions, &mut indices);
        }
        let mesh = Mesh {
            positions: &positions,
            indices: &indices,
            bounds: ([-5.0, -0.1, -5.0], [5.0, 2.0, 5.0]),
            world: Mat4::from_translation(Vec3::Y),
        };
        let near: Vec<Mesh> = [mesh].into_iter().filter(|m| space.near(m)).collect();
        within(space, &near).into_iter().map(Vec3::from).collect()
    }

    fn space(size: Vec3, at: Vec3) -> Space {
        Space {
            shape: FlagShape::Box,
            size,
            world: Mat4::from_translation(at),
        }
    }

    fn bounds(points: &[Vec3]) -> (Vec3, Vec3) {
        let low = points.iter().copied().fold(Vec3::INFINITY, Vec3::min);
        (low, points.iter().copied().fold(Vec3::NEG_INFINITY, Vec3::max))
    }

    fn close(a: Vec3, b: Vec3) -> bool {
        a.distance(b) < 1e-4
    }

    #[test]
    fn a_box_too_large_or_too_small_takes_the_whole_shelf_and_no_floor() {
        for height in [1.3, 2.6] {
            let found = room(&space(Vec3::new(1.4, height, 1.0), Vec3::new(1.5, 2.2, 1.2)));
            let books = |p: &&Vec3| (1.1..=1.4).contains(&p.x) && p.y <= 1.2001;
            assert_eq!(found.iter().filter(books).count(), 36);
            let (low, high) = bounds(&found);
            assert!(close(low, Vec3::new(1.0, 1.0, 1.0)) && close(high, Vec3::new(2.0, 3.0, 1.4)));
        }
    }

    #[test]
    fn what_shows_through_is_closed_but_not_what_is_beside() {
        let (mut positions, mut indices) = (Vec::new(), Vec::new());
        // A frame with a foot, seen along z.
        for (low, high) in [
            ([0.0, 1.0], [2.0, 1.1]),
            ([0.0, 1.9], [2.0, 2.0]),
            ([0.0, 1.0], [0.1, 2.0]),
            ([1.9, 1.0], [2.0, 2.0]),
            ([0.0, 0.0], [0.1, 1.0]),
        ] {
            let [low, high] = [(low, 0.0), (high, 0.3)].map(|([x, y], z)| Vec3::new(x, y, z));
            solid(low, high, &mut positions, &mut indices);
        }
        let mut corners: Vec<Vec3> = indices.iter().map(|i| Vec3::from(positions[*i as usize])).collect();
        let before = corners.len();
        close_gaps(&mut corners);
        let (low, high) = bounds(&corners[before..]);
        assert!(low.distance(Vec3::new(0.1, 1.1, 0.15)) < 0.02, "{low}");
        assert!(high.distance(Vec3::new(1.9, 1.9, 0.15)) < 0.02, "{high}");
    }

    #[test]
    fn a_box_on_part_of_something_cuts_it_out() {
        let found = room(&space(Vec3::new(0.5, 0.5, 1.0), Vec3::new(3.5, 2.0, 1.2)));
        let (low, high) = bounds(&found);
        assert!(close(low, Vec3::new(3.25, 1.75, 1.0)) && close(high, Vec3::new(3.75, 2.25, 1.4)));
    }

    #[test]
    fn nothing_there_is_nothing() {
        assert!(room(&space(Vec3::ONE, Vec3::new(-3.0, 3.0, 0.0))).is_empty());
        let point = Space {
            shape: FlagShape::Point,
            ..space(Vec3::splat(9.0), Vec3::Y)
        };
        assert!(room(&point).is_empty());
    }
}
