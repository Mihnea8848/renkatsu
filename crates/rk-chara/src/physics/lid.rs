// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The lid: what holds a skirt under a jacket or a loose shirt worn over
//! it. Renkatsu's own, not the game's.
//!
//! A garment that shares the skirt's bones is on the skirt's net and
//! moves with it. One that only follows the body is nothing the cloth
//! knows of, and a skirt that swings up comes out through it. The lid is
//! a body shell (`shell.rs`) turned inside out: a table round the line
//! through the hips of how far off the garment's innermost cloth is, by
//! height and direction, measured again in the pose of each frame. The
//! cloth is kept inside it.
//!
//! Past the garment's edge, below its hem and at an open front, the lid
//! goes on a little and widens, so that cloth which swings up from below
//! is led under the hem. Where a limb goes on outwards from under the
//! garment, as the thighs of a wearer who sits, the cloth goes with it
//! and the lid opens.

use super::shell::{bones_of, measure, Patch, Place, Shell, Take, WorldShell, ANGLES};
use super::world;
use crate::scene::{Part, Scene};
use glam::{Mat4, Vec3};
use std::collections::HashMap;

/// Heights the lid is measured at.
const STATIONS: usize = 16;
/// The lid where there is none, in metres: further out than any skirt.
const OPEN: f32 = 0.6;
/// How far past the garment's edge the lid goes on as it is, how much
/// further it goes widening by as much as it goes, in metres, and how
/// fast it widens from there.
const STRAIGHT: f32 = 0.01;
const LEAD: f32 = 0.04;
const AWAY: f32 = 20.0;
/// Where a limb is looked for that comes out through the lid: how far
/// past it, and how near the skin counts, in metres. On the lid itself
/// only what is through it: a hip is always close under a jacket. How
/// much the lid opens for each metre it is that deep in.
const COMES_OUT: [(f32, f32); 3] = [(0.0, 0.0), (0.04, 0.02), (0.08, 0.02)];
const GIVE: f32 = 8.0;
/// A thigh raised so far, as the cosine of its angle from straight down,
/// begins to take the cloth out from under the hem along with it, and
/// does wholly: from 50 to 70 degrees. A runner's stay below it.
const RAISED: [f32; 2] = [0.64, 0.34];
/// A skirt that is made to stand out from under the hem further than the
/// lid leads, by this many metres, is not led there at all; by less, the
/// less so.
const FLARES: f32 = 0.03;
/// A piece of a garment is over the skirt when more than this share of
/// it, where the skirt is, rests outside the skirt.
const MOSTLY: f32 = 0.6;
/// The fewest vertices of a piece there: scraps of a seam are none.
const PIECE: usize = 24;
/// Cloth of such a piece that rests further than this inside the skirt,
/// or further than that off it, is no part of the lid.
const INSIDE: f32 = 0.005;
const FAR_OFF: f32 = 0.15;

/// The garments over a character's skirts.
#[derive(Debug, Clone)]
pub struct Lid {
    /// The table, as it is with the body as it was fitted.
    pub shell: Shell,
    /// The body shell it goes with, whose node it is on.
    pub slot: usize,
    /// The body shells of the thighs.
    thighs: Vec<usize>,
    /// By direction, how much of the way it leads under the hem is not
    /// there, the skirt being made to stand out further.
    flares: [f32; ANGLES],
    worn: Vec<Worn>,
}

/// One garment's part of it.
#[derive(Debug, Clone)]
struct Worn {
    renderer: usize,
    /// The mesh it was found on, by address.
    mesh: usize,
    bones: Vec<(usize, Mat4)>,
    patch: Patch,
    /// What the last measurement met.
    met: Met,
}

/// What lies in the table's directions: how far off the innermost cloth
/// is at each place, and in each direction the lowest edge, as its height
/// in steps of the table and how far off it is.
#[derive(Debug, Clone)]
struct Met {
    cells: Vec<f32>,
    hem: [(f32, f32); ANGLES],
}

impl Met {
    fn nothing() -> Self {
        Met {
            cells: vec![f32::MAX; STATIONS * ANGLES],
            hem: [(f32::MAX, 0.0); ANGLES],
        }
    }

    fn of(patch: &Patch, places: &[Place]) -> Self {
        let mut met = Met::nothing();
        patch.hits(places, |at, r| met.cells[at] = met.cells[at].min(r));
        let ways = patch.ways();
        let (e1, e2) = (patch.shell.e1, patch.shell.e2);
        // Which of the table's directions each vertex is past.
        let step = std::f32::consts::TAU / ANGLES as f32;
        let round: Vec<f32> = places
            .iter()
            .map(|(p, ..)| {
                let off = *p - patch.shell.a;
                off.dot(e2).atan2(off.dot(e1)).rem_euclid(std::f32::consts::TAU) / step
            })
            .collect();
        for t in &patch.triangles {
            for (i, j) in [(0, 1), (1, 2), (2, 0)] {
                let (i, j) = (t[i] as usize, t[j] as usize);
                let (mut lo, mut hi) = (round[i].min(round[j]), round[i].max(round[j]));
                if hi - lo > ANGLES as f32 * 0.5 {
                    (lo, hi) = (hi, lo + ANGLES as f32);
                }
                for k in lo.ceil() as usize..=hi.floor() as usize {
                    let k = k % ANGLES;
                    // The edge crosses the plane through the line and
                    // this direction.
                    let across = ways[(k + ANGLES / 4) % ANGLES];
                    let (a, b) = (places[i].0 - patch.shell.a, places[j].0 - patch.shell.a);
                    let (da, db) = (a.dot(across), b.dot(across));
                    let f = if (da - db).abs() > 1e-9 {
                        (da / (da - db)).clamp(0.0, 1.0)
                    } else {
                        0.0
                    };
                    let height = places[i].1 + (places[j].1 - places[i].1) * f;
                    if height < met.hem[k].0 {
                        met.hem[k] = (height, a.lerp(b, f).dot(ways[k]));
                    }
                }
            }
        }
        met
    }

    /// Both together: the inner cloth and the lower hem.
    fn with(&mut self, other: &Met) {
        for (a, b) in self.cells.iter_mut().zip(&other.cells) {
            *a = a.min(*b);
        }
        for (a, b) in self.hem.iter_mut().zip(&other.hem) {
            if b.0 < a.0 {
                *a = *b;
            }
        }
    }

    /// The table, in the same lengths, where heights are `rise` apart and
    /// one metre is `metre` long: what was met, and the way it goes on
    /// where nothing was. `free` tells how much of that is not to be
    /// there, by direction.
    fn table(&self, rise: f32, metre: f32, free: &[f32; ANGLES]) -> Vec<f32> {
        // How far off the edge each place is, and how far off the line
        // the edge is there.
        let mut from: Vec<(f32, f32)> = self
            .cells
            .iter()
            .enumerate()
            .map(|(i, &r)| {
                if r < f32::MAX {
                    return (0.0, r);
                }
                // A direction that ran along a seam between two triangles
                // may have met neither: it lies between two that did.
                let (s, k) = (i / ANGLES, i % ANGLES);
                let at = |k: usize| self.cells[s * ANGLES + k % ANGLES];
                let up = |s: usize| self.cells.get(s * ANGLES + k).copied().unwrap_or(f32::MAX);
                [
                    (at(k + ANGLES - 1), at(k + 1)),
                    (if s > 0 { up(s - 1) } else { f32::MAX }, up(s + 1)),
                ]
                .into_iter()
                .find(|(a, b)| a.max(*b) < f32::MAX)
                .map_or((f32::MAX, 0.0), |(a, b)| (0.0, (a + b) * 0.5))
            })
            .collect();
        for (k, &(height, r)) in self.hem.iter().enumerate() {
            for s in 0..STATIONS {
                // A height the hem is right at may be missed by a hair.
                let below = height - s as f32;
                if height < f32::MAX && below > -0.01 && from[s * ANGLES + k].0 == f32::MAX {
                    from[s * ANGLES + k] = ((below * rise).max(0.0), r);
                }
            }
        }
        // The nearest edge of any direction, handed on from place to place.
        let nearer = |from: &mut Vec<(f32, f32)>, to: usize, by: usize, far: f32| {
            let (d, r) = from[by];
            if d < f32::MAX && d + far + r < from[to].0 + from[to].1 {
                from[to] = (d + far, r);
            }
        };
        for _ in 0..2 {
            for i in 0..STATIONS * ANGLES {
                let (s, k) = (i / ANGLES, i % ANGLES);
                for turn in [ANGLES - 1, 1] {
                    let by = s * ANGLES + (k + turn) % ANGLES;
                    let far = from[by].1 * std::f32::consts::TAU / ANGLES as f32;
                    nearer(&mut from, i, by, far);
                }
                if s > 0 {
                    nearer(&mut from, i, i - ANGLES, rise);
                }
            }
            for i in (0..(STATIONS - 1) * ANGLES).rev() {
                nearer(&mut from, i, i + ANGLES, rise);
            }
        }
        from.iter()
            .enumerate()
            .map(|(i, &(d, r))| {
                if d == f32::MAX {
                    OPEN * metre
                } else {
                    let free = free[i % ANGLES] * (d / (STRAIGHT * metre)).min(1.0) * OPEN * metre;
                    let d = (d - STRAIGHT * metre).max(0.0);
                    (r + free + d + (d - LEAD * metre).max(0.0) * AWAY).min(OPEN * metre)
                }
            })
            .collect()
    }
}

/// The pieces a mesh falls into, vertices in one place being one: the
/// number of each vertex's.
fn pieces(positions: &[Vec3], indices: &[u32]) -> Vec<usize> {
    fn root(of: &mut [usize], mut i: usize) -> usize {
        while of[i] != i {
            of[i] = of[of[i]];
            i = of[i];
        }
        i
    }
    let mut of: Vec<usize> = Vec::with_capacity(positions.len());
    let mut at: HashMap<[i32; 3], usize> = HashMap::new();
    for (i, p) in positions.iter().enumerate() {
        of.push(*at.entry((*p * 1e4).round().as_ivec3().to_array()).or_insert(i));
    }
    for t in indices.chunks_exact(3) {
        if t.iter().any(|&i| i as usize >= of.len()) {
            continue;
        }
        let first = root(&mut of, t[0] as usize);
        for &i in &t[1..] {
            let other = root(&mut of, i as usize);
            of[other] = first;
        }
    }
    (0..of.len()).map(|i| root(&mut of, i)).collect()
}

impl Lid {
    /// Finds what is worn over the skirts whose cloth rests as `skirts`
    /// (triangles in the world), with the body as it is fitted. `bound`
    /// tells the renderers that are on the skirts' nets themselves. None
    /// where nothing is.
    pub(super) fn find(
        scene: &Scene,
        shells: &[Shell],
        skirts: &[[Vec3; 3]],
        bound: &dyn Fn(usize) -> bool,
    ) -> Option<Lid> {
        let slot = shells.iter().position(|s| !s.outside && s.caps == [false, false])?;
        let hips = &shells[slot];
        let m = world(scene, hips.node);
        let inv = m.inverse();
        let scale = m.x_axis.truncate().length().max(f32::EPSILON);
        let (a, b) = (m.transform_point3(hips.a), m.transform_point3(hips.b));
        let across = m.transform_vector3(hips.e1);
        let (e1, e2, radii) = measure(a, b, across, STATIONS, skirts, &[], Take::Last, OPEN)?;
        let shell_of = |radii: Vec<f32>| Shell {
            node: hips.node,
            a: hips.a,
            b: hips.b,
            e1: inv.transform_vector3(e1).normalize_or_zero(),
            e2: inv.transform_vector3(e2).normalize_or_zero(),
            stations: STATIONS,
            radii: radii.into(),
            caps: [false, false],
            outside: false,
        };
        let skirt = shell_of(radii.iter().map(|r| r / scale).collect()).in_world(&m);
        let axis = b - a;
        // The top of the skirt, along the line.
        let along = |p: Vec3| (p - a).dot(axis) / axis.length_squared().max(1e-12);
        let top = skirts.iter().flatten().map(|p| along(*p)).fold(f32::MIN, f32::max);
        let empty = shell_of(vec![0.0; STATIONS * ANGLES]);
        let (all, _) = scene.world();
        let mut worn = Vec::new();
        for (ri, r) in scene.renderers.iter().enumerate() {
            if !matches!(r.part, Part::Clothes(_)) || !r.skinned || r.mesh.skin.is_empty() || bound(ri) {
                continue;
            }
            let draw = scene.draw_mesh(r, &all);
            let positions: Vec<Vec3> = draw.positions().into_iter().map(Vec3::from).collect();
            // How far out of the skirt each vertex rests, where the skirt
            // is.
            let out: Vec<Option<f32>> = positions
                .iter()
                .map(|&p| {
                    let t = along(p);
                    let off = p - (a + axis * t);
                    let r = skirt.radius(t, off.dot(e2).atan2(off.dot(e1)));
                    (-1.0..=top.min(1.0)).contains(&t).then(|| off.length() - r)
                })
                .collect();
            let of = pieces(&positions, &r.mesh.indices);
            let mut votes: HashMap<usize, (usize, usize)> = HashMap::new();
            for (piece, out) in of.iter().zip(&out) {
                if let Some(out) = out.filter(|o| *o < FAR_OFF) {
                    let vote = votes.entry(*piece).or_default();
                    vote.0 += usize::from(out > 0.0);
                    vote.1 += 1;
                }
            }
            let on: Vec<bool> = positions
                .iter()
                .zip(of.iter().zip(&out))
                .map(|(&p, (piece, out))| {
                    let over = votes
                        .get(piece)
                        .is_some_and(|&(over, all)| all >= PIECE && over as f32 > MOSTLY * all as f32);
                    // Above the skirt a piece that is over it goes on.
                    over && out.map_or((0.0..=1.2).contains(&along(p)), |o| (-INSIDE..FAR_OFF).contains(&o))
                })
                .collect();
            let mut slots = Vec::new();
            let patch = Patch::of(r, &draw.base_positions, &empty, 0, &on, &mut slots);
            if patch.triangles.is_empty() {
                continue;
            }
            if let Some(bones) = bones_of(r, &slots) {
                worn.push(Worn {
                    renderer: ri,
                    mesh: std::sync::Arc::as_ptr(&r.mesh) as *const u8 as usize,
                    bones,
                    patch,
                    met: Met::nothing(),
                });
            }
        }
        if worn.is_empty() {
            return None;
        }
        let mut lid = Lid {
            shell: empty,
            slot,
            // A thigh's shell starts below its own node.
            thighs: (0..shells.len())
                .filter(|&k| !shells[k].outside && shells[k].caps == [true, true] && shells[k].a.length() > 1e-4)
                .collect(),
            flares: [0.0; ANGLES],
            worn,
        };
        // As it rests: with all that may be worn, shown or not.
        let mut met = Met::nothing();
        for w in &mut lid.worn {
            w.measure(scene, &inv);
            met.with(&w.met);
        }
        let table = met.table(lid.rise(), 1.0 / scale, &[0.0; ANGLES]);
        for (i, (&r, &skirt)) in table.iter().zip(&radii).enumerate() {
            if met.cells[i] == f32::MAX && r * scale < OPEN {
                let out = ((skirt - r * scale) / FLARES).clamp(0.0, 1.0);
                lid.flares[i % ANGLES] = lid.flares[i % ANGLES].max(out);
            }
        }
        lid.shell.radii = met.table(lid.rise(), 1.0 / scale, &lid.flares).into();
        Some(lid)
    }

    /// How far apart its heights are, in its own space.
    fn rise(&self) -> f32 {
        (self.shell.b - self.shell.a).length() / (STATIONS - 1) as f32
    }

    /// The table in the pose of `scene`, with the body's shells in the
    /// world as thick as they are in it; none while nothing of it is
    /// shown.
    pub(super) fn measure(&mut self, scene: &Scene, body: &[WorldShell]) -> Option<Vec<f32>> {
        let m = world(scene, self.shell.node);
        let inv = m.inverse();
        let mut met: Option<Met> = None;
        for w in &mut self.worn {
            if !w.shown(scene) {
                continue;
            }
            w.measure(scene, &inv);
            match &mut met {
                Some(met) => met.with(&w.met),
                None => met = Some(w.met.clone()),
            }
        }
        let scale = m.x_axis.truncate().length().max(f32::EPSILON);
        let ways = self.worn[0].patch.ways();
        // Below the hem it leaves the cloth on a raised thigh alone.
        let down = m.transform_vector3(self.shell.a - self.shell.b).normalize_or_zero();
        let mut free = self.flares;
        for thigh in self.thighs.iter().filter_map(|&k| body.get(k)) {
            let way = thigh.way();
            let raised = ((RAISED[0] - way.dot(down)) / (RAISED[0] - RAISED[1])).clamp(0.0, 1.0);
            let out = (way - down * way.dot(down)).normalize_or_zero();
            for (free, dir) in free.iter_mut().zip(&ways) {
                let near = m.transform_vector3(*dir).normalize_or_zero().dot(out);
                *free = free.max(raised * ((near + 0.2) / 0.4).clamp(0.0, 1.0));
            }
        }
        let mut table = met?.table(self.rise(), 1.0 / scale, &free);
        // It opens where a limb comes out.
        for (i, r) in table.iter_mut().enumerate() {
            if *r * scale >= OPEN {
                continue;
            }
            let on = self
                .shell
                .a
                .lerp(self.shell.b, (i / ANGLES) as f32 / (STATIONS - 1) as f32);
            let deep = COMES_OUT
                .iter()
                .map(|&(past, near)| {
                    let at = m.transform_point3(on + ways[i % ANGLES] * (*r + past / scale));
                    let inside = body.iter().filter(|s| !s.outside).map(|s| s.depth(at, near));
                    inside.fold(0.0, f32::max)
                })
                .fold(0.0, f32::max);
            *r = (*r + deep * GIVE / scale).min(OPEN / scale);
        }
        Some(table)
    }

    /// How far each of `points`, resting there in the world, is outside
    /// the lid grown by nothing and shrunk by its own `gap`: cloth that
    /// was made to come out so far may.
    pub(super) fn outside(&self, scene: &Scene, points: impl Iterator<Item = (Vec3, f32)>) -> Vec<f32> {
        let m = world(scene, self.shell.node);
        let lid = self.shell.in_world(&m);
        let (a, b) = (m.transform_point3(self.shell.a), m.transform_point3(self.shell.b));
        let (e1, e2) = (
            m.transform_vector3(self.shell.e1).normalize_or_zero(),
            m.transform_vector3(self.shell.e2).normalize_or_zero(),
        );
        points
            .map(|(p, gap)| {
                let t = (p - a).dot(b - a) / (b - a).length_squared().max(1e-12);
                let off = p - (a + (b - a) * t);
                (off.length() + gap - lid.radius(t, off.dot(e2).atan2(off.dot(e1)))).max(0.0)
            })
            .collect()
    }
}

impl Worn {
    /// Whether it is worn now, and still the mesh it was.
    fn shown(&self, scene: &Scene) -> bool {
        scene.renderers.get(self.renderer).is_some_and(|r| {
            r.enabled
                && std::sync::Arc::as_ptr(&r.mesh) as *const u8 as usize == self.mesh
                && std::iter::successors(Some(r.node), |&n| scene.nodes[n].parent).all(|n| scene.nodes[n].active)
        })
    }

    /// Measures it in the space `inv` takes the world to, unless it is
    /// where it was.
    fn measure(&mut self, scene: &Scene, inv: &Mat4) {
        let now: Vec<Mat4> = self
            .patch
            .bones
            .iter()
            .map(|&b| {
                let (node, bind) = self.bones[b];
                *inv * world(scene, node) * bind
            })
            .collect();
        if self.patch.moved(&now) {
            self.met = Met::of(&self.patch, &self.patch.places(&now));
            self.patch.last = now;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A tube of cloth 0.1 off the y axis from a height of 0.1 up to 0.3,
    /// open towards x by `open` radians to each side, measured round the
    /// axis from 0 to 0.3.
    fn jacket(open: f32, free: &[f32; ANGLES]) -> Vec<f32> {
        let (a, b) = (Vec3::ZERO, Vec3::new(0.0, 0.3, 0.0));
        let (e1, e2) = (Vec3::X, Vec3::NEG_Z);
        let shell = Shell {
            node: 0,
            a,
            b,
            e1,
            e2,
            stations: STATIONS,
            radii: vec![0.0; STATIONS * ANGLES].into(),
            caps: [false, false],
            outside: false,
        };
        let (cols, rows) = (60, 10);
        let mut mesh = rk_unityfs::objects::Mesh::default();
        for r in 0..=rows {
            for c in 0..=cols {
                let angle = open + (std::f32::consts::TAU - 2.0 * open) * c as f32 / cols as f32;
                let up = 0.1 + 0.2 * r as f32 / rows as f32;
                let p = (e1 * angle.cos() + e2 * angle.sin()) * 0.1 + Vec3::Y * up;
                mesh.positions.push(p.to_array());
                mesh.skin.push(rk_unityfs::objects::BoneWeight {
                    weights: [1.0, 0.0, 0.0, 0.0],
                    bones: [0; 4],
                });
                if r < rows && c < cols {
                    let i = (r * (cols + 1) + c) as u32;
                    let up = i + cols as u32 + 1;
                    mesh.indices.extend([i, i + 1, up, up, i + 1, up + 1]);
                }
            }
        }
        let mut renderer = crate::scene::test_renderer("jacket", 0);
        renderer.bones = vec![Some(0)];
        renderer.mesh = std::sync::Arc::new(mesh);
        let on = vec![true; renderer.mesh.positions.len()];
        let patch = Patch::of(&renderer, &renderer.mesh.positions, &shell, 0, &on, &mut Vec::new());
        let met = Met::of(&patch, &patch.places(&[Mat4::IDENTITY]));
        met.table(0.3 / (STATIONS - 1) as f32, 1.0, free)
    }

    #[test]
    fn it_is_the_cloth_and_leads_under_its_hem() {
        let table = jacket(0.0, &[0.0; ANGLES]);
        // Heights are 2 cm apart and the hem is at the fifth.
        for (i, &r) in table.iter().enumerate() {
            let below = 0.1 - (i / ANGLES) as f32 * 0.02;
            if below < 0.005 {
                assert!((r - 0.1).abs() < 1e-3, "{i}: {r}");
            } else if below < LEAD {
                assert!((r - 0.1 - (below - STRAIGHT)).abs() < 1e-3, "{below} below: {r}");
            } else if below > 0.09 {
                assert!(r >= OPEN, "{below} below: {r}");
            }
        }
    }

    #[test]
    fn it_leads_nowhere_where_it_is_told() {
        let mut free = [0.0; ANGLES];
        free[7] = 1.0;
        let (all, some) = (jacket(0.0, &[0.0; ANGLES]), jacket(0.0, &free));
        for (i, (a, b)) in all.iter().zip(&some).enumerate() {
            // The hem is at the fifth height; from there up it holds.
            if i % ANGLES == 7 && i / ANGLES < 5 {
                assert!(*b >= OPEN, "{i}: {b}");
            } else {
                assert_eq!(a, b, "{i}");
            }
        }
    }

    #[test]
    fn it_is_open_where_the_garment_is() {
        let table = jacket(1.0, &[0.0; ANGLES]);
        let high = &table[12 * ANGLES..13 * ANGLES];
        assert!(high[0] > 0.3, "{}", high[0]);
        assert!((high[ANGLES / 2] - 0.1).abs() < 1e-3);
        // The way round to its edge is wider the further from it.
        assert!(high[3] > 0.1 && high[3] < high[2] && high[2] < high[1]);
    }

    #[test]
    fn pieces_are_told_apart_and_seams_are_not() {
        let at = |x: f32| Vec3::new(x, 0.0, 0.0);
        // Two triangles that meet in a doubled vertex, and one by itself.
        let positions = [0.0, 1.0, 2.0, 2.0, 3.0, 4.0, 7.0, 8.0, 9.0].map(at);
        let of = pieces(&positions, &[0, 1, 2, 3, 4, 5, 6, 7, 8]);
        assert!(of[..6].iter().all(|&p| p == of[0]));
        assert!(of[6] != of[0] && of[7] == of[6]);
    }
}
