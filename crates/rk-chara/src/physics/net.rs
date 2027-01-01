// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Advanced Skirt Physics' cloth net: an invisible grid of points per
//! skirt that every layer of the garment follows, so that a long dress can
//! fold and drape where the game's few stiff chains stand out like boards.
//! Renkatsu's own, not the game's.
//!
//! - The net is built at load from the skirt's chains as they rest: the
//!   chains go round the waist, with columns between each two that
//!   follow the skirt's round shape and rows down them, `SPACING` apart,
//!   and on past the chains' ends as far as the cloth hangs.
//! - It remembers the shape it settles to under gravity at load
//!   (`settle`), bends by angle (`Bend`) and moves among a body that is
//!   taken from one frame's pose to the next within the step (`Body`).
//!   What follows on targets is older.
//! - Each frame its target is where the chains put the skirt after the
//!   game's step and the Advanced pass: every point rides the chain bones
//!   on either side of it, as the mesh is skinned to them.
//! - An XPBD solver moves the net from there: it does not stretch or get
//!   shorter, gives way round the skirt when pushed together, resists
//!   bending, falls under gravity and collides with the body's shells
//!   (`shell`), the floor and the map with friction; the middles of its
//!   links collide with the body too, so that a limb does not come
//!   through a cell.
//! - An arm or a hand is outside the skirt: cloth inside one leaves it
//!   towards the body, and so stays under a hand that lies on a lap.
//! - The net is kept out of itself (`own_pass`): each point off every
//!   cell that is not its own piece of cloth, on the side it was on
//!   when the step began.
//! - The target's shape is held where it hangs down and nothing is in
//!   its way. Where the chains stick out, or the body, the floor or the
//!   map is in the way of the target, the cloth from there down is free:
//!   gravity has it, and only a pull across gravity keeps it over the
//!   ground its target is over.
//! - Every vertex weighted to the chains is bound to the rest net: its
//!   place, normal and tangent in the frame of the net's surface there.
//!   Each frame it is put back in that frame on the moved net. What the
//!   game's skinning adds to that on the target is added too, and fades
//!   as the net leaves the target: a net on its target leaves the mesh
//!   exactly as the game skins it, a net away from it gives cloth.

use super::cloth::{rest_on, Nearby, Obstacles, Surfaces};
use super::shell::{Shell, WorldShell};
use super::{world, Bone, Particle};
use crate::scene::{DrawMesh, Scene, Skinning};
use glam::{Mat3, Mat4, Quat, Vec3, Vec4};
use rk_unityfs::objects::Mesh;
use std::borrow::Cow;
use std::sync::Arc;

/// How far apart the net's points are, down the skirt and round its
/// hem: the rows and the columns between each two chains are as many as
/// it takes. Every constant of the solver is a length, a time or a
/// property of the cloth, so that the spacing changes how fine the folds
/// are and not how the cloth behaves.
pub(super) const SPACING: f32 = 0.043;
/// The same for the solver on the GPU (`drape`), which carries four times
/// the points: with `SPACING` a hem gathered in the lap of a kneeling
/// character had too few of them to fold by, folded inside out and never
/// came to rest (14 mm a frame at worst, 6 mm with this). The user's Unity
/// demos have their skirts' points 2 cm apart.
pub(super) const SPACING_GPU: f32 = 0.0215;
/// The fewest and the most rows, and the most columns between each two
/// chains.
const ROWS: (usize, usize) = (6, 64);
const BETWEEN: usize = 12;
/// Solver steps per frame.
const SUBSTEPS: u32 = 8;
const GRAVITY: Vec3 = Vec3::new(0.0, -9.81, 0.0);
/// How far the innermost layer of the garment keeps off the skin and
/// the floor.
const THICKNESS: f32 = 0.006;
/// How far a vertex on the net is kept off the skin after it is put
/// there.
const VERTEX_GAP: f32 = 0.003;
/// How much of what a layer stands off the net by goes where the net is
/// pressed on something, and how much of being pressed is left a step
/// after the net came off.
const FLATTEN: f32 = 0.8;
const PRESSED_FADE: f32 = 0.7;
/// The most a layer's own distance from the net changes how deep the net
/// may go.
const LAYER: f32 = 0.03;
/// How far a point may leave its target, as a share of its way down from
/// the waist.
const REACH: f32 = 1.5;
/// How far down from the waist the net is fixed to the body: the top of
/// a skirt sits on the hips and only what hangs below them is cloth.
const FIXED: f32 = 0.06;
/// The skirt's memory of its shape: each link down the skirt is turned
/// back towards its rest direction, as the waist carries it, as hard as
/// it takes to hold this length of cloth out level, at the top of the
/// free cloth and at the hem. Gravity and the body do the rest.
const RESTORE: (f32, f32) = (0.2, 0.04);
/// How much heavier a point pressed on something is than a free one,
/// less one: the cloth next to it does not pull it off the body.
const HEAVY: f32 = 3.0;
/// A point is caught between two things when the pushes it got add up to
/// less than this share of their lengths.
const PINCH: f32 = 0.5;
/// Compliances of the lengths along and across and of the diagonals when
/// pulled apart.
const STRETCH: f32 = 0.0;
const SHEAR: f32 = 1e-6;
/// The cloth's bending length down the skirt and round it: a strip this
/// long held out level by one end droops to a curve of about twice this
/// radius (bending stiffness over weight per area = g times its cube).
const BEND: f32 = 0.04;
const BEND_ACROSS: f32 = 0.06;
/// The tightest the cloth folds, as the radius of the fold.
const FOLD: f32 = 0.012;
/// The link length the compliances below were found with: a link of
/// another length takes them by its square, as the weight of the cloth
/// it carries and its own give go.
const LINK: f32 = 0.043;
/// Compliance of a length across or a diagonal pushed together: the net
/// gives way round the skirt, where real cloth closes into folds smaller
/// than a cell, and its bending keeps it smooth.
const SQUEEZE: f32 = 0.1;
/// The same down the skirt: cloth does not get shorter, it buckles.
const SQUEEZE_DOWN: f32 = 1e-5;
/// The least share of its length a link is pushed together to, across
/// and down: the net does not fold onto itself.
const LEAST: f32 = 0.4;
const LEAST_DOWN: f32 = 0.8;
/// How much longer than at rest a length across may get when the chains
/// spread: a little, so that a standing skirt follows them, and no more,
/// so that splayed chains do not make cloth.
const SLACK: f32 = 1.15;
/// Friction on the limbs and on the floor (Coulomb): cloth stays on a
/// hip or a thigh and slides out flat on the floor.
const FRICTION: f32 = 0.5;
const FLOOR_FRICTION: f32 = 0.05;
/// How fast the net's own motion dies away, per second.
const DAMPING: f32 = 3.0;
/// The fastest a point of the net goes, in metres per second: what a
/// collision throws it out of does not send it flying.
const FASTEST: f32 = 4.0;
/// Rows whose reach is below this do not collide: near the waist the
/// target wins over a rough fit of the hips.
const TIGHT: f32 = 0.02;
/// A part of the body that moves further than this in one step, as seen
/// from the waist, starts the net again.
const JUMP: f32 = 0.25;
/// How far a point of the net and a cell it is not next to may have
/// gone through each other within one step and still be put back: more
/// than the fastest point goes in a step, less than a cell.
const CROSSED: f32 = 0.02;
/// Points and cells this many links apart or fewer do not collide: they
/// are the same piece of cloth, which its lengths and bends keep apart.
const OWN: usize = 2;
/// Vertices closer to the rest net than `NEAR` follow it fully, ones
/// further than `FAR` keep their skinned place (flaps, ribbons). What
/// hangs down past the hem is as far as it is beside it (`Net::off`).
const NEAR: f32 = 0.05;
const FAR: f32 = 0.12;

/// Steps the body is moved into its pose over when a net starts, and
/// the time each stands for.
const WARM_UP: u32 = 40;
const WARM_UP_STEP: f32 = 1.0 / 60.0;
/// Steps a net is left to hang for when it is settled, and its bending
/// length round the skirt meanwhile: far shorter than when it runs, so
/// that the ring closes in as cloth falling into folds does.
const SETTLE_STEPS: u32 = 180;
const SETTLE_BEND: f32 = 0.02;
/// How much a skirt stands out, from limp (0, it hangs as soft cloth) to
/// full (1, it keeps the shape it was drawn in). To become a setting per
/// garment.
const FLUFF: f32 = 0.0;

/// The turn of `m`, whatever else it does: a body's bones, scaled by
/// different amounts one after another, are skewed as well, and then what
/// glam takes for the turn is none.
pub(super) fn turn(m: &Mat4) -> Quat {
    let x = m.x_axis.truncate().normalize_or(Vec3::X);
    let y = m.y_axis.truncate();
    let y = (y - x * y.dot(x)).normalize_or(x.any_orthonormal_vector());
    Quat::from_mat3(&Mat3::from_cols(x, y, x.cross(y))).normalize()
}

/// The way from one transform to another: the place and the size go
/// straight, the turn the short way round. Both ends come out as they
/// went in, skewed ones too: put together again from size and turn
/// alone, a waist jumped by centimetres and back within each frame, which
/// threw its skirt about.
pub(super) struct Passage {
    turns: [Quat; 2],
    sizes: [Mat3; 2],
    places: [Vec4; 2],
}

impl Passage {
    pub(super) fn new(from: &Mat4, to: &Mat4) -> Self {
        let turns = [turn(from), turn(to)];
        let rest = |m: &Mat4, r: Quat| Mat3::from_quat(r.inverse()) * Mat3::from_mat4(*m);
        Self {
            turns,
            sizes: [rest(from, turns[0]), rest(to, turns[1])],
            places: [from.w_axis, to.w_axis],
        }
    }

    /// The transform `f` of the way.
    pub(super) fn at(&self, f: f32) -> Mat4 {
        let ([r0, r1], [s0, s1]) = (self.turns, self.sizes);
        let mut out = Mat4::from_mat3(Mat3::from_quat(r0.slerp(r1, f)) * (s0 + (s1 - s0) * f));
        out.w_axis = self.places[0].lerp(self.places[1], f);
        out
    }
}

pub(super) fn between(from: &Mat4, to: &Mat4, f: f32) -> Mat4 {
    Passage::new(from, to).at(f)
}

/// The kinds of link, which give its compliance and its length.
/// Bits per point of `Net::open`: no cloth to the next point round the
/// skirt, and none at the point at all.
pub(super) const OPEN_ROUND: u8 = 1;
pub(super) const OPEN_POINT: u8 = 2;
const DOWN: u8 = 0;
const ACROSS: u8 = 1;
pub(super) const DIAGONAL: u8 = 2;

/// The links of a ring grid: each pair of points whose distance is kept,
/// with its kind.
fn links(cols: usize, rows: usize) -> Vec<(u32, u32, u8)> {
    let at = |c: usize, r: usize| (r * cols + (c % cols)) as u32;
    let mut links = Vec::new();
    for r in 0..rows {
        for c in 0..cols {
            if r + 1 < rows {
                links.push((at(c, r), at(c, r + 1), DOWN));
            }
            links.push((at(c, r), at(c + 1, r), ACROSS));
            if r + 1 < rows {
                links.push((at(c, r), at(c + 1, r + 1), DIAGONAL));
                links.push((at(c + 1, r), at(c, r + 1), DIAGONAL));
            }
        }
    }
    links
}

/// A bend of the net at a point: the angle between the links to its two
/// neighbours along a column (`round` false) or a row, measured round
/// the line through two more points (`axis`).
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Bend {
    pub ends: [u32; 2],
    pub at: u32,
    pub axis: [u32; 2],
    pub round: bool,
}

/// The bends of a ring grid: one down the skirt and one round it per
/// point that has both neighbours that way. `open` cuts the ring where
/// the garment has no cloth (see `Net::open`).
fn bends(cols: usize, rows: usize, open: &[u8]) -> Vec<Bend> {
    let at = |c: usize, r: usize| (r * cols + (c % cols)) as u32;
    let joined = |i: u32, way: u8| open.get(i as usize).is_none_or(|o| o & way == 0);
    let mut bends = Vec::new();
    for r in 0..rows {
        for c in 0..cols {
            let (here, next, last) = (at(c, r), at(c + 1, r), at(c + cols - 1, r));
            if !joined(here, OPEN_POINT) {
                continue;
            }
            // Cloth to the next point round the skirt, and from the last.
            let (on, back) = (joined(here, OPEN_ROUND), joined(last, OPEN_ROUND));
            if r >= 1 && r + 1 < rows && joined(at(c, r - 1), OPEN_POINT) && joined(at(c, r + 1), OPEN_POINT) {
                let axis = match (on, back) {
                    (true, false) => [here, next],
                    (false, true) => [last, here],
                    _ => [last, next],
                };
                bends.push(Bend {
                    ends: [at(c, r - 1), at(c, r + 1)],
                    at: here,
                    axis,
                    round: false,
                });
            }
            if on && back {
                let (up, down) = (r.saturating_sub(1), (r + 1).min(rows - 1));
                let down = if joined(at(c, down), OPEN_POINT) { down } else { r };
                let up = if joined(at(c, up), OPEN_POINT) { up } else { r };
                if up != down {
                    bends.push(Bend {
                        ends: [last, next],
                        at: here,
                        axis: [at(c, up), at(c, down)],
                        round: true,
                    });
                }
            }
        }
    }
    bends
}

/// The angle a bend is at, with the line it is measured round and the
/// two links as seen along that line. None where the net is too crumpled
/// to tell.
fn bend_angle(pos: &[Vec3], b: &Bend) -> Option<(f32, Vec3, [Vec3; 2], [Vec3; 2])> {
    let here = pos[b.at as usize];
    let (d1, d2) = (here - pos[b.ends[0] as usize], pos[b.ends[1] as usize] - here);
    let along = d1 + d2;
    let axis = pos[b.axis[1] as usize] - pos[b.axis[0] as usize];
    let len = along.length_squared();
    if len < 1e-12 {
        return None;
    }
    let a = (axis - along * (axis.dot(along) / len)).normalize_or_zero();
    if a == Vec3::ZERO {
        return None;
    }
    let (e1, e2) = (d1 - a * d1.dot(a), d2 - a * d2.dot(a));
    if e1.length_squared() < 1e-12 || e2.length_squared() < 1e-12 {
        return None;
    }
    Some((e1.cross(e2).dot(a).atan2(e1.dot(e2)), a, [e1, e2], [d1, d2]))
}

/// One bend at rest: its angle, how easily it gives (XPBD compliance for
/// points of weight one) and the most it may fold either way.
#[derive(Debug, Clone, Copy)]
pub struct BendRest {
    pub angle: f32,
    pub compliance: f32,
    pub most: f32,
}

/// One pass over the bends, in `order`: each is turned towards its rest angle by its
/// stiffness, and back to the tightest fold when it is past it.
fn bends_pass(bends: &[Bend], order: &[u32], rest: &[Option<BendRest>], light: &[f32], pos: &mut [Vec3], h: f32) {
    for &k in order {
        let (b, rest) = (&bends[k as usize], &rest[k as usize]);
        let Some(rest) = rest else { continue };
        let (i0, i1, i2) = (b.ends[0] as usize, b.at as usize, b.ends[1] as usize);
        let (w0, w1, w2) = (light[i0], light[i1], light[i2]);
        if w0 + w1 + w2 == 0.0 {
            continue;
        }
        for limit in [false, true] {
            let Some((angle, a, [e1, e2], [d1, d2])) = bend_angle(pos, b) else {
                break;
            };
            let (off, alpha) = if limit {
                if angle.abs() <= rest.most {
                    break;
                }
                (angle - rest.most.copysign(angle), 0.0)
            } else {
                (angle - rest.angle, rest.compliance / (h * h))
            };
            // The turn of each link per move of its end. By the whole
            // link's length, not its length as seen along the line: a
            // link that comes to lie along the line is then not flung.
            let (g0, g2) = (a.cross(e1) / d1.length_squared(), a.cross(e2) / d2.length_squared());
            let g1 = -(g0 + g2);
            let sum = w0 * g0.length_squared() + w1 * g1.length_squared() + w2 * g2.length_squared();
            // One pass per step gives as a spring of the points' own
            // weight over the step squared would on top of the bend's
            // own give: that much is taken off it, so that the cloth is
            // as stiff as it is meant to be however fine the net.
            let give = alpha.max(sum);
            if give < 1e-12 {
                break;
            }
            let lambda = -off / give;
            pos[i0] += g0 * (lambda * w0);
            pos[i1] += g1 * (lambda * w1);
            pos[i2] += g2 * (lambda * w2);
        }
    }
}

/// The triangles of a ring grid, two per cell, in the order of
/// `cloth` (`cols` per row, `rows - 1` rows) for the cells it has
/// cloth in; every cell without it.
fn triangles(cols: usize, rows: usize, cloth: Option<&[bool]>) -> Vec<[u32; 3]> {
    let at = |c: usize, r: usize| (r * cols + c % cols) as u32;
    let mut out = Vec::new();
    for r in 0..rows - 1 {
        for c in 0..cols {
            if cloth.is_some_and(|cells| !cells[r * cols + c]) {
                continue;
            }
            out.push([at(c, r), at(c + 1, r), at(c + 1, r + 1)]);
            out.push([at(c, r), at(c + 1, r + 1), at(c, r + 1)]);
        }
    }
    out
}

/// What `own_pass` needs of the net besides its points.
struct Own<'a> {
    cols: usize,
    cells: &'a [[u32; 3]],
    /// Per point: how far the cloth's layers reach on the inside of the
    /// net and on its outside, and which way the net's surface faces.
    gap: &'a [f32],
    gap_out: &'a [f32],
    outward: f32,
    /// Per point: its lightness (0 does not move) and whether it takes
    /// no part at all.
    light: &'a [f32],
    out: &'a [bool],
    /// The cells stay as they were when the pass began and only the
    /// points move (`Scheme::AtOnce`).
    cells_stay: bool,
}

/// Keeps the cloth out of itself: each point of the net off every cell
/// that is not its own piece of cloth, on the side of it the point was
/// on when the step began (`old`). A point that went through a cell
/// within the step is put back; one that is only too near is moved off.
/// The cells are looked up in a grid of boxes round the net.
fn own_pass(own: &Own, old: &[Vec3], pos: &mut [Vec3]) {
    let Own { cols, cells, .. } = *own;
    if cells.is_empty() {
        return;
    }
    // The furthest any pair is kept apart, and the boxes: as big as a
    // cell of the net with that around it.
    let widest = own.gap.iter().chain(own.gap_out).copied().fold(THICKNESS, f32::max) + THICKNESS;
    let (mut lo, mut hi) = (Vec3::splat(f32::MAX), Vec3::splat(f32::MIN));
    let mut longest = 0.0f32;
    for t in cells {
        let [a, b, c] = t.map(|i| pos[i as usize]);
        lo = lo.min(a).min(b).min(c);
        hi = hi.max(a).max(b).max(c);
        longest = longest.max((b - a).length()).max((c - a).length());
    }
    let reach = widest.max(CROSSED);
    let lo = lo - Vec3::splat(reach);
    let size = (hi + Vec3::splat(reach) - lo).max(Vec3::splat(1e-3));
    let side = longest.max(reach).max(size.max_element() / 32.0);
    let dims = (size / side).ceil().as_uvec3().max(glam::UVec3::ONE);
    let (nx, ny, nz) = (dims.x as usize, dims.y as usize, dims.z as usize);
    let box_of = |p: Vec3| {
        let q = ((p - lo) / side)
            .floor()
            .as_ivec3()
            .clamp(glam::IVec3::ZERO, dims.as_ivec3() - 1);
        (q.x as usize, q.y as usize, q.z as usize)
    };
    // Each cell goes in every box its own box (grown by the reach)
    // touches: counted, then filled.
    let spans: Vec<Span> = cells
        .iter()
        .map(|t| {
            let [a, b, c] = t.map(|i| pos[i as usize]);
            let grow = Vec3::splat(reach);
            (box_of(a.min(b).min(c) - grow), box_of(a.max(b).max(c) + grow))
        })
        .collect();
    let mut first = vec![0u32; nx * ny * nz + 1];
    type Span = ((usize, usize, usize), (usize, usize, usize));
    #[inline]
    fn each(span: &Span, nx: usize, ny: usize, mut f: impl FnMut(usize)) {
        let ((x0, y0, z0), (x1, y1, z1)) = *span;
        for z in z0..=z1 {
            for y in y0..=y1 {
                for x in x0..=x1 {
                    f((z * ny + y) * nx + x);
                }
            }
        }
    }
    for span in &spans {
        each(span, nx, ny, |b| first[b + 1] += 1);
    }
    for b in 0..nx * ny * nz {
        first[b + 1] += first[b];
    }
    let mut filled = first.clone();
    let mut held = vec![0u32; first[nx * ny * nz] as usize];
    for (t, span) in spans.iter().enumerate() {
        each(span, nx, ny, |b| {
            held[filled[b] as usize] = t as u32;
            filled[b] += 1;
        });
    }
    // Which way each cell faced when the step began.
    let faced: Vec<Vec3> = cells
        .iter()
        .map(|t| {
            let [a, b, c] = t.map(|i| old[i as usize]);
            (b - a).cross(c - a).normalize_or_zero()
        })
        .collect();
    // The cells as they were when the pass began, where they stay.
    let began: Option<Vec<Vec3>> = own.cells_stay.then(|| pos.to_vec());
    // The column and the row of each point.
    let place: Vec<(usize, usize)> = (0..pos.len()).map(|i| (i % cols, i / cols)).collect();
    for i in 0..pos.len() {
        if own.out[i] {
            continue;
        }
        let (ci, ri) = place[i];
        let (x, y, z) = box_of(pos[i]);
        let b = (z * ny + y) * nx + x;
        for &t in &held[first[b] as usize..first[b + 1] as usize] {
            // The point's own piece of cloth: a cell with a corner `OWN`
            // links or fewer from it, round the skirt and down it.
            let tri = cells[t as usize].map(|k| k as usize);
            let own_piece = tri.iter().any(|&k| {
                let (ck, rk) = place[k];
                let round = ci.abs_diff(ck);
                round.min(cols - round) <= OWN && ri.abs_diff(rk) <= OWN
            });
            if own_piece {
                continue;
            }
            let [a, b, c] = tri.map(|k| began.as_ref().map_or(pos[k], |all| all[k]));
            let p = pos[i];
            // The side the point was on when the step began.
            let was = (old[i] - old[tri[0]]).dot(faced[t as usize]);
            // A point far off the cell's plane that stayed on its side
            // of it: told without a square root.
            let across = (b - a).cross(c - a);
            let rough = (p - a).dot(across);
            if rough * rough > 1.1 * reach * reach * across.length_squared() && was * rough > 0.0 {
                continue;
            }
            let n = across.normalize_or_zero();
            let off = (p - a).dot(n);
            let [oa, ob, oc] = tri.map(|k| old[k]);
            let crossed = was * off < 0.0 && off.abs() < CROSSED && was.abs() < CROSSED;
            // How far apart the two are kept: the layers of the cloth
            // on that side of the cell, and one more thickness.
            let outside = if crossed { was } else { off } * own.outward > 0.0;
            let gaps = if outside { own.gap_out } else { own.gap };
            let keep = (gaps[tri[0]] + gaps[tri[1]] + gaps[tri[2]]).max(3.0 * THICKNESS) / 3.0 + THICKNESS;
            if !crossed && off.abs() >= keep {
                continue;
            }
            let bary = closest_on_triangle(p, a, b, c);
            let q = a * bary[0] + b * bary[1] + c * bary[2];
            let (way, short) = if crossed {
                // Through the cell itself, not past its edge.
                let through = bary.iter().all(|&w| w > 0.0) && {
                    let ob = closest_on_triangle(old[i], oa, ob, oc);
                    ob.iter().all(|&w| w > 0.0)
                };
                if !through {
                    continue;
                }
                let way = n * was.signum();
                (way, keep - (p - q).dot(way))
            } else {
                let d = p - q;
                let dist = d.length();
                if dist >= keep {
                    continue;
                }
                (if dist > 1e-6 { d / dist } else { n * off.signum() }, keep - dist)
            };
            let w = own.light[i];
            let ws = [own.light[tri[0]], own.light[tri[1]], own.light[tri[2]]];
            let sum = w + ws[0] * bary[0] * bary[0] + ws[1] * bary[1] * bary[1] + ws[2] * bary[2] * bary[2];
            if sum < 1e-9 {
                continue;
            }
            let push = way * (short / sum);
            pos[i] += push * w;
            if began.is_none() {
                for k in 0..3 {
                    pos[tri[k]] -= push * (ws[k] * bary[k]);
                }
            }
        }
    }
}

/// One step of a net's solver: everything it needs besides the net's
/// state, worked out by `Net::prepare`. The CPU solver (`run`) and the
/// one on the GPU take the same.
#[derive(Debug, Clone)]
pub struct Step {
    pub cols: usize,
    pub rows: usize,
    /// Points from the first on that are fixed to the body.
    pub fixed: usize,
    /// The time one of `subs` stands for, and what is left of a point's
    /// speed after it.
    pub h: f32,
    pub damping: f32,
    /// Pairs of points whose distance is kept, with the kind of link.
    pub links: Arc<Vec<(u32, u32, u8)>>,
    /// The links by colour: no two of one colour share a point.
    pub link_colours: Arc<Vec<Vec<u32>>>,
    pub lengths: Vec<f32>,
    /// Per kind of link: its compliance pulled apart and pushed together
    /// and the least share of its length it is pushed to.
    pub kinds: [(f32, f32, f32); 3],
    pub bends: Arc<Vec<Bend>>,
    /// The bends by colour: none of one colour moves a point another of
    /// it moves or reads.
    pub bend_colours: Arc<Vec<Vec<u32>>>,
    pub bend_rest: Vec<Option<BendRest>>,
    /// The cloth as triangles.
    pub cells: Arc<Vec<[u32; 3]>>,
    pub gap: Arc<Vec<f32>>,
    pub gap_out: Arc<Vec<f32>>,
    pub outward: f32,
    /// Per point: how far from the top of its column it may get, how far
    /// its link from above is turned back per step, its lightness,
    /// whether it sits too tight on the hips to collide, whether it has
    /// no cloth, and whether the cloth's own cells leave it alone.
    pub tether: Vec<f32>,
    pub hold: Vec<f32>,
    pub light: Vec<f32>,
    pub tight: Vec<bool>,
    pub none: Vec<bool>,
    pub apart_from: Vec<bool>,
    /// The target at the start of the step and at its end.
    pub before: Vec<Vec3>,
    pub target: Vec<Vec3>,
    /// The floor where there is no map: a point of it and the way up.
    pub floor: Option<(Vec3, Vec3)>,
    pub subs: Vec<Sub>,
    /// The map near the net.
    pub(super) surfaces: Option<Arc<Surfaces>>,
}

/// One of the solver's steps within a frame.
#[derive(Debug, Clone)]
pub struct Sub {
    /// How far through the frame its end is, from 0 to 1.
    pub k: f32,
    /// How the waist carries the net over it.
    pub carry: Option<Mat4>,
    /// The body's shells the net may meet, each with how it moved over
    /// this step.
    pub shells: Vec<(WorldShell, Mat4)>,
}

/// What a solver moves: the net's points, their speeds and how much each
/// is pressed on something.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct State {
    pub pos: Vec<Vec3>,
    pub vel: Vec<Vec3>,
    pub pressed: Vec<f32>,
}

/// The order a solver takes the links, the bends and the cloth's own
/// cells in.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Scheme {
    /// One after another, each seeing what the ones before it did.
    InTurn,
    /// As the GPU does: links and bends colour by colour (those of one
    /// colour touch no point of each other, so they can go at once), and
    /// each point kept off the cloth's own cells as they were when the
    /// pass began, the cells themselves not moved.
    AtOnce,
}

/// Something that runs a net's steps in place of `run`, as the GPU does.
pub trait Solver: Send {
    fn run(&mut self, step: &Step, state: &mut State);
    /// Whether it rests the net on the map within its steps; a solver
    /// that does not has it done once after each step.
    fn rests_on_map(&self) -> bool;
}

/// The CPU solver in one of its orders, as a `Solver`.
#[derive(Debug, Clone, Copy)]
pub struct OnCpu(pub Scheme);

impl Solver for OnCpu {
    fn run(&mut self, step: &Step, state: &mut State) {
        run(step, state, self.0);
    }

    fn rests_on_map(&self) -> bool {
        true
    }
}

/// A solver shared by the nets it runs.
#[derive(Clone)]
pub struct SharedSolver(pub Arc<std::sync::Mutex<dyn Solver>>);

impl SharedSolver {
    pub fn new(solver: impl Solver + 'static) -> Self {
        SharedSolver(Arc::new(std::sync::Mutex::new(solver)))
    }
}

impl std::fmt::Debug for SharedSolver {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str("SharedSolver")
    }
}

/// Colours things that move points so that those of one colour can go
/// at once: none of them moves a point that another of them moves or
/// reads. `moved` and `read` give the points of each. Taken in order,
/// each gets the first colour that is free for it.
fn colours(
    count: usize,
    points: usize,
    moved: impl Fn(usize) -> Vec<u32>,
    read: impl Fn(usize) -> Vec<u32>,
) -> Vec<Vec<u32>> {
    // Per point: the colours that move it and the colours that read it.
    let mut moving = vec![0u64; points];
    let mut reading = vec![0u64; points];
    let mut out: Vec<Vec<u32>> = Vec::new();
    for i in 0..count {
        let (m, r) = (moved(i), read(i));
        let mut taken = 0u64;
        for &p in &m {
            taken |= moving[p as usize] | reading[p as usize];
        }
        for &p in &r {
            taken |= moving[p as usize];
        }
        let colour = (!taken).trailing_zeros().min(63) as usize;
        for &p in &m {
            moving[p as usize] |= 1 << colour;
        }
        for &p in &r {
            reading[p as usize] |= 1 << colour;
        }
        if out.len() <= colour {
            out.resize(colour + 1, Vec::new());
        }
        out[colour].push(i as u32);
    }
    out
}

/// The links by colour.
fn link_colours(links: &[(u32, u32, u8)], points: usize) -> Vec<Vec<u32>> {
    colours(links.len(), points, |i| vec![links[i].0, links[i].1], |_| Vec::new())
}

/// The bends by colour.
fn bend_colours(bends: &[Bend], points: usize) -> Vec<Vec<u32>> {
    colours(
        bends.len(),
        points,
        |i| vec![bends[i].ends[0], bends[i].at, bends[i].ends[1]],
        |i| bends[i].axis.to_vec(),
    )
}

/// Rests each column of the net on the map, as `rest_on`, and marks the
/// points it moved as pressed.
fn rest_columns(step: &Step, surfaces: &Surfaces, column: &mut [Vec3], state: &mut State) {
    let cols = step.cols;
    for c in 0..cols {
        for (r, p) in column.iter_mut().enumerate() {
            *p = state.pos[r * cols + c];
        }
        rest_on(column, surfaces);
        for (r, p) in column.iter().enumerate() {
            let i = r * cols + c;
            if step.none[i] {
                continue;
            }
            let pushed = *p - state.pos[i];
            let far = pushed.length();
            if far > 1e-6 {
                state.pressed[i] = 1.0;
            }
            state.pos[i] = *p;
        }
    }
}

/// Runs one step of the solver on the CPU.
pub fn run(step: &Step, state: &mut State, scheme: Scheme) {
    let (cols, rows, fixed, h) = (step.cols, step.rows, step.fixed, step.h);
    let substeps = step.subs.len();
    let (none, light, tether) = (&step.none, &step.light, &step.tether);
    let (links, lengths, kinds) = (&step.links[..], &step.lengths[..], &step.kinds);
    let surfaces = step.surfaces.as_deref().filter(|s| !s.is_empty());
    // The order the links and the bends are taken in.
    let in_turn = |count: usize, colours: &[Vec<u32>]| -> Vec<u32> {
        match scheme {
            Scheme::InTurn => (0..count as u32).collect(),
            Scheme::AtOnce => colours.iter().flatten().copied().collect(),
        }
    };
    let link_order = in_turn(links.len(), &step.link_colours);
    let bend_order = in_turn(step.bends.len(), &step.bend_colours);
    let mut loose = light.clone();
    let mut column = vec![Vec3::ZERO; rows];
    let mut caught = vec![false; cols * rows];
    let mut aim = vec![Vec3::ZERO; cols * rows];
    for (at, sub) in step.subs.iter().enumerate() {
        let k = sub.k;
        if let Some(moved) = &sub.carry {
            for p in &mut state.pos {
                *p = moved.transform_point3(*p);
            }
            for v in &mut state.vel {
                *v = moved.transform_vector3(*v);
            }
        }
        let body = &sub.shells;
        // The way to the body from a place: to the line of the part
        // of it whose skin is nearest.
        let inwards = |p: Vec3| -> Option<Vec3> {
            body.iter()
                .filter(|(s, _)| !s.outside)
                .filter_map(|(s, _)| s.towards(p))
                .min_by(|a, b| a.1.total_cmp(&b.1))
                .map(|(way, _)| way)
        };
        for ((a, b), t) in aim.iter_mut().zip(&step.before).zip(&step.target) {
            *a = b.lerp(*t, k);
        }
        let old = state.pos.clone();
        state.pos[..fixed].copy_from_slice(&aim[..fixed]);
        for (i, (p, v)) in state.pos.iter_mut().zip(&mut state.vel).enumerate().skip(fixed) {
            if none[i] {
                *p = aim[i];
                continue;
            }
            *v = (*v + GRAVITY * h) * step.damping;
            *p += *v * h;
        }
        lengths_pass(links, &link_order, lengths, kinds, light, &mut state.pos, h);
        bends_pass(&step.bends, &bend_order, &step.bend_rest, light, &mut state.pos, h);
        loose.copy_from_slice(light);
        caught.fill(false);
        for i in fixed..cols * rows {
            if none[i] {
                continue;
            }
            // No further from the top of its column than the cloth
            // is long.
            let top = state.pos[i % cols];
            let off = state.pos[i] - top;
            let far = off.length();
            if far > tether[i] && far > 1e-9 {
                state.pos[i] = top + off * (tether[i] / far);
            }
            // The link from the point above is turned back towards
            // its rest direction.
            let above = i - cols;
            let want = state.pos[above] + (aim[i] - aim[above]);
            let turned = (want - state.pos[i]) * step.hold[i];
            state.pos[i] += turned;
            if step.tight[i] {
                continue;
            }
            let gap = step.gap[i];
            // The deepest thing the point was pushed out of: its
            // direction, how far it pushed, its friction and where
            // the point would be now had it gone along with it.
            let mut touch: Option<(Vec3, f32, f32, Vec3)> = None;
            // Every push the point got, added up as moves and as
            // lengths: where they cancel it is caught between two
            // things. And where those things would have taken it,
            // added up.
            let (mut pushes, mut effort) = (Vec3::ZERO, 0.0f32);
            let (mut taken, mut takers) = (Vec3::ZERO, 0.0f32);
            for (s, moved) in body {
                let from = state.pos[i];
                // An arm or a hand is outside the skirt: the cloth
                // leaves it on the body's side, wherever in it the
                // cloth is. Pushed straight away from the arm's
                // line, cloth over that line would come out on top
                // of a hand that lies on a lap.
                let pushed = if !s.outside {
                    s.push_out(&mut state.pos[i], gap)
                } else if s.depth(from, step.gap_out[i]) <= 0.0 {
                    None
                } else if let Some(way) = inwards(from) {
                    s.push_along(&mut state.pos[i], step.gap_out[i], way)
                } else {
                    s.push_out(&mut state.pos[i], step.gap_out[i])
                };
                if let Some((n, depth)) = pushed {
                    let with = moved.transform_point3(old[i]);
                    pushes += state.pos[i] - from;
                    effort += (state.pos[i] - from).length();
                    taken += with;
                    takers += 1.0;
                    if touch.is_none_or(|t| depth > t.1) {
                        touch = Some((n, depth, FRICTION, with));
                    }
                }
            }
            if let Some((origin, up)) = step.floor {
                let height = (state.pos[i] - origin).dot(up) - gap.max(0.0);
                if height < 0.0 {
                    state.pos[i] -= up * height;
                    pushes -= up * height;
                    effort -= height;
                    taken += old[i];
                    takers += 1.0;
                    if touch.is_none_or(|t| -height > t.1) {
                        touch = Some((up, -height, FLOOR_FRICTION, old[i]));
                    }
                }
            }
            if at + 1 == substeps {
                let now: f32 = if touch.is_some() { 1.0 } else { 0.0 };
                state.pressed[i] = now.max(state.pressed[i] * PRESSED_FADE);
            }
            loose[i] = if touch.is_some() { 0.0 } else { light[i] };
            // Cloth caught between two things that push against each
            // other (the body and the floor under it, two thighs, a
            // calf on a thigh, a hand on a lap) stays between them:
            // pushed out of one and then the other it would be walked
            // along between them step after step, out from under a
            // lying body and up to the waist. It goes where they take
            // it, half each. Only the floor still has its way.
            caught[i] = effort > 1e-6 && pushes.length() < effort * PINCH;
            if caught[i] {
                state.pos[i] = taken / takers.max(1.0);
                if let Some((origin, up)) = step.floor {
                    let height = (state.pos[i] - origin).dot(up) - gap.max(0.0);
                    if height < 0.0 {
                        state.pos[i] -= up * height;
                    }
                }
                continue;
            }
            // Friction: a touching point loses as much of its slide
            // over what it touches as the push holds (Coulomb), all
            // of it when it barely slides.
            if let Some((n, depth, friction, with)) = touch {
                let slide = state.pos[i] - with;
                let along = slide - n * slide.dot(n);
                let len = along.length();
                if len > 1e-9 {
                    state.pos[i] -= along * (friction * depth / len).min(1.0);
                }
            }
        }
        // The cloth between two points is kept out of the body too,
        // by its middle: a limb does not come through a cell.
        for &l in &link_order {
            let (a, b, kind) = links[l as usize];
            if kind != DOWN && kind != ACROSS {
                continue;
            }
            let (a, b) = (a as usize, b as usize);
            let (wa, wb) = (
                if step.tight[a] { 0.0 } else { 1.0 },
                if step.tight[b] { 0.0 } else { 1.0 },
            );
            if wa + wb == 0.0 || caught[a] || caught[b] {
                continue;
            }
            let gap = (step.gap[a] + step.gap[b]) * 0.5;
            for (s, _) in body {
                let middle = (state.pos[a] + state.pos[b]) * 0.5;
                let mut out = middle;
                let gap_out = (step.gap_out[a] + step.gap_out[b]) * 0.5;
                let pushed = if !s.outside {
                    s.push_out(&mut out, gap)
                } else if s.depth(middle, gap_out) <= 0.0 {
                    None
                } else if let Some(way) = inwards(middle) {
                    s.push_along(&mut out, gap_out, way)
                } else {
                    s.push_out(&mut out, gap_out)
                };
                if pushed.is_some() {
                    let push = (out - middle) * (2.0 / (wa + wb));
                    state.pos[a] += push * wa;
                    state.pos[b] += push * wb;
                }
            }
        }
        if let Some(surfaces) = surfaces {
            rest_columns(step, surfaces, &mut column, state);
        }
        // The cloth is kept out of itself. What lies on the body
        // stays there; cloth caught between two things is theirs.
        own_pass(
            &Own {
                cols,
                cells: &step.cells,
                gap: &step.gap,
                gap_out: &step.gap_out,
                outward: step.outward,
                light: &loose,
                out: &step.apart_from,
                cells_stay: scheme == Scheme::AtOnce,
            },
            &old,
            &mut state.pos,
        );
        // The lengths again: what the body pushed apart is brought
        // back together, which keeps the cloth from turning inside
        // out.
        // What the body pushed stays where it was pushed to: the
        // cloth next to it comes to it.
        lengths_pass(links, &link_order, lengths, kinds, &loose, &mut state.pos, h);
        for (i, ((v, p), o)) in state.vel.iter_mut().zip(&state.pos).zip(&old).enumerate().skip(fixed) {
            *v = if none[i] {
                Vec3::ZERO
            } else {
                ((*p - *o) / h).clamp_length_max(FASTEST)
            };
        }
    }
}

/// One skirt's net.
#[derive(Debug, Clone)]
pub struct Net {
    cols: usize,
    rows: usize,
    /// How many cells to each side the directions of its surface are
    /// taken over (`beside`): as far as `SPACING`, however fine the net.
    /// A garment's own corners are no closer together, and one given the
    /// directions of folds finer than itself had faces turned over.
    span: usize,
    /// The node the skirt hangs from, whose motion the net is carried by,
    /// and its world matrix at the step before.
    waist: usize,
    waist_before: Mat4,
    /// Per point: how far it may leave the target.
    reach: Vec<f32>,
    /// Pairs of points whose distance is kept, with the kind of link.
    links: Vec<(u32, u32, u8)>,
    /// The angles that are kept.
    bends: Vec<Bend>,
    /// The cloth as triangles, two per cell that has cloth: what the
    /// net's own points are kept out of.
    cells: Vec<[u32; 3]>,
    /// The links and the bends by colour (`colours`).
    link_colours: Arc<Vec<Vec<u32>>>,
    bend_colours: Arc<Vec<Vec<u32>>>,
    /// What runs the net's steps in place of `run`.
    solver: Option<SharedSolver>,
    /// Every node of the skirt's chains, which vertices are bound by.
    pub(super) chain_nodes: Vec<usize>,
    /// The net as it was built, in the world.
    rest: Vec<Vec3>,
    /// The same in the space of the waist node.
    rest_on_waist: Vec<Vec3>,
    /// The shape the net remembers, in the space of the waist node: the
    /// rest shape, or what it settled to under gravity (`settle`).
    shape_on_waist: Vec<Vec3>,
    /// The rest shape carried by the waist now, which gives the cloth
    /// its lengths.
    full: Vec<Vec3>,
    /// Whether the net is being settled: no memory, soft round the
    /// skirt.
    settling: bool,
    pos: Vec<Vec3>,
    vel: Vec<Vec3>,
    /// Where the game's chains put the net, which it aims for.
    target: Vec<Vec3>,
    /// Per point: how far off the skin the net is kept, which puts the
    /// innermost layer bound there `THICKNESS` off it.
    gap: Vec<f32>,
    /// Per point: the same for what lies on the outside of the skirt
    /// (an arm, a hand), by the outermost layer bound there.
    gap_out: Vec<f32>,
    /// 1 when the net's surface (round cross down) faces out, else -1.
    outward: f32,
    /// Rows from the waist down that are fixed to the body.
    fixed: usize,
    /// Per point: where the garment has no cloth (`OPEN_ROUND`,
    /// `OPEN_POINT`), as with the two flaps of a slit dress, whose net
    /// is a ring all the same. Empty when it has cloth all round.
    open: Vec<u8>,
    /// Per point: whether it is pressed on something, 0 to 1, which
    /// fades over a few steps.
    pressed: Vec<f32>,
    /// Per point: how far its link from above is turned back to its
    /// rest direction per step; 1 for a fixed point.
    hold: Vec<f32>,
    /// Per body shell: its node's place as fitted, in the waist's space.
    pub(super) shell_rest: Vec<Mat4>,
    /// Per body shell: its middle at the step before, in the waist's
    /// space.
    shell_before: Vec<Vec3>,
    /// Per body shell: its node's place in the world at the step before,
    /// which the body is moved on from within a step.
    shell_was: Vec<Mat4>,
    /// The target of the frame before, which the steps move from.
    before: Vec<Vec3>,
    /// Whether `pos` holds a net that ran; otherwise it starts on the
    /// target.
    ready: bool,
    /// Whether the skirt ran this frame.
    active: bool,
    nearby: Nearby,
}

/// A net as it was built, for `drape`.
pub(super) struct NetPart<'a> {
    pub cols: usize,
    pub rows: usize,
    pub span: usize,
    pub fixed: usize,
    pub waist: usize,
    pub rest: &'a [Vec3],
    pub rest_on_waist: &'a [Vec3],
    pub open: &'a [u8],
    pub links: &'a [(u32, u32, u8)],
    pub bends: &'a [Bend],
    pub gap: &'a [f32],
    pub gap_out: &'a [f32],
    pub outward: f32,
}

/// Where the particles of a chain rest, as `Cloth::begin` takes them.
fn chain_rest(scene: &Scene, ps: &[Particle]) -> Option<Vec<Vec3>> {
    let mut points = Vec::with_capacity(ps.len());
    for (i, p) in ps.iter().enumerate() {
        let parent = i.checked_sub(1).and_then(|pi| ps[pi].node);
        points.push(match (p.node, parent) {
            (Some(n), _) => world(scene, n).w_axis.truncate(),
            (None, Some(pn)) => world(scene, pn).transform_point3(p.end_offset),
            (None, None) => return None,
        });
    }
    Some(points)
}

/// The place `share` of the way down a polyline by length, as the segment
/// it is on and how far along that segment.
fn along(points: &[Vec3], share: f32) -> (usize, f32) {
    let lengths: Vec<f32> = points.windows(2).map(|w| (w[1] - w[0]).length()).collect();
    let total: f32 = lengths.iter().sum();
    let mut want = share * total;
    for (i, &l) in lengths.iter().enumerate() {
        if want <= l || i + 1 == lengths.len() {
            return (i, if l > 0.0 { (want / l).clamp(0.0, 1.0) } else { 0.0 });
        }
        want -= l;
    }
    (0, 0.0)
}

/// The body a net moves among during one step.
enum Body<'a> {
    /// As it is.
    Still(&'a [WorldShell]),
    /// The shells with their nodes' places in the world at the start of
    /// the step and at its end: the body is moved from one to the other
    /// over the solver's steps, so that a fast limb pushes the cloth as
    /// fast as it goes and not all at once.
    Moving {
        shells: &'a [Shell],
        from: &'a [Mat4],
        to: &'a [Mat4],
    },
}

impl Body<'_> {
    /// Where each shell's node is `k` of the way through the step; none
    /// for a body that stays as it is.
    fn places(&self, k: f32) -> Option<Vec<Mat4>> {
        match self {
            Body::Still(_) => None,
            Body::Moving { from, to, .. } => Some(
                from.iter()
                    .zip(*to)
                    .map(|(a, b)| if a == b { *b } else { between(a, b, k) })
                    .collect(),
            ),
        }
    }

    /// The body with its shells' nodes at `places`.
    fn at(&self, places: Option<&[Mat4]>) -> Cow<'_, [WorldShell]> {
        match (self, places) {
            (Body::Moving { shells, .. }, Some(places)) => {
                Cow::Owned(shells.iter().zip(places).map(|(s, m)| s.in_world(m)).collect())
            }
            (Body::Still(bodies), _) => Cow::Borrowed(bodies),
            (Body::Moving { .. }, None) => Cow::Owned(Vec::new()),
        }
    }
}

/// The strips of bones a skirt hangs on, round the body.
pub(super) struct Strips {
    /// The node that carries them all.
    pub waist: usize,
    pub nodes: Vec<usize>,
    /// Where each strip's joints rest, from the waist down.
    pub lines: Vec<Vec<Vec3>>,
}

impl Strips {
    /// The Koikatsu chains `ring` (indices into `bones`).
    pub(super) fn of_chains(scene: &Scene, bones: &[Bone], ring: &[usize]) -> Option<Strips> {
        // Not a bone that a card has flattened to nothing, which has no way
        // back out of its space.
        let waist = ring.iter().find_map(|&b| {
            let Bone::Dynamic(d) = &bones[b] else { return None };
            let on = scene.nodes[d.particles.first()?.node?].parent?;
            (world(scene, on).determinant().abs() > 1e-6).then_some(on)
        })?;
        let (mut nodes, mut lines) = (Vec::new(), Vec::new());
        for &b in ring {
            let Bone::Dynamic(d) = &bones[b] else { return None };
            lines.push(chain_rest(scene, &d.particles)?);
            nodes.extend(d.particles.iter().filter_map(|p| p.node));
        }
        Some(Strips { waist, nodes, lines })
    }

    /// `rows` of joints that hang on `waist`.
    pub(super) fn of_joints(scene: &Scene, waist: usize, rows: &[Vec<usize>]) -> Strips {
        let line = |row: &Vec<usize>| row.iter().map(|&n| world(scene, n).w_axis.truncate()).collect();
        Strips {
            waist,
            nodes: rows.concat(),
            lines: rows.iter().map(line).collect(),
        }
    }

    pub(super) fn longest(&self) -> usize {
        self.lines.iter().map(Vec::len).max().unwrap_or(0)
    }
}

impl Net {
    /// How far `p` is from its nearest place on the net at rest, but for
    /// how far it hangs down past the hem.
    fn off(&self, p: Vec3, corners: [u32; 3], bary: [f32; 3]) -> f32 {
        let hem = self.cols * (self.rows - 1);
        let on: Vec3 = corners.iter().zip(bary).map(|(&c, w)| self.rest[c as usize] * w).sum();
        let by = p - on;
        if corners.iter().zip(bary).any(|(&c, w)| (c as usize) < hem && w > 1e-4) {
            return by.length();
        }
        let above = |c: usize| self.rest[c - self.cols];
        let on_hem = corners.iter().zip(bary).filter(|(&c, _)| c as usize >= hem);
        let past = (on - on_hem.map(|(&c, w)| above(c as usize) * w).sum::<Vec3>()).normalize_or_zero();
        (by - past * by.dot(past).max(0.0)).length()
    }

    /// The net of the skirt on `strips`, as they rest now, with its points
    /// `spacing` apart.
    pub(super) fn build(scene: &Scene, strips: &Strips, spacing: f32) -> Option<Net> {
        struct Chain {
            points: Vec<Vec3>,
        }
        if strips.lines.len() < 3 || strips.lines.iter().any(|l| l.len() < 2) {
            return None;
        }
        let waist = strips.waist;
        let mut chain_nodes = strips.nodes.clone();
        let mut chains: Vec<Chain> = strips.lines.iter().map(|l| Chain { points: l.clone() }).collect();
        // The waist's axis: through the middle of the chains' tops, along
        // the way they hang.
        let n = chains.len() as f32;
        let centre = chains.iter().map(|c| c.points[0]).sum::<Vec3>() / n;
        let up = chains
            .iter()
            .map(|c| c.points[0] - *c.points.last().expect("two or more"))
            .sum::<Vec3>()
            .normalize_or_zero();
        if up == Vec3::ZERO {
            return None;
        }
        let flat = |p: Vec3| {
            let d = p - centre;
            d - up * d.dot(up)
        };
        // Round the waist in order, whatever the chains are numbered.
        let side = up.any_orthonormal_vector();
        let ahead = up.cross(side);
        let angle = |c: &Chain| {
            let d = flat(*c.points.last().expect("two or more"));
            d.dot(ahead).atan2(d.dot(side))
        };
        chains.sort_by(|a, b| angle(a).total_cmp(&angle(b)));

        // As many rows and columns as put the points `spacing` apart
        // down the skirt and round its hem.
        let length = chains
            .iter()
            .map(|c| c.points.windows(2).map(|w| (w[1] - w[0]).length()).sum::<f32>())
            .sum::<f32>()
            / n;
        let round: f32 = (0..chains.len())
            .map(|j| {
                let hem = |c: &Chain| *c.points.last().expect("two or more");
                (hem(&chains[j]) - hem(&chains[(j + 1) % chains.len()])).length()
            })
            .sum();
        // The garment may hang past the ends of its chains: the net
        // goes on straight below them as far as the cloth does.
        chain_nodes.sort_unstable();
        chain_nodes.dedup();
        let ends: Vec<(Vec3, Vec3)> = chains
            .iter()
            .map(|c| {
                let end = *c.points.last().expect("two or more");
                (end, (end - c.points[c.points.len() - 2]).normalize_or_zero())
            })
            .collect();
        let past = past_the_ends(scene, &chain_nodes, &ends);
        let (between, rows) = grid(length + past, round / n, spacing);
        let cols = chains.len() * (between + 1);
        let mut rest = vec![Vec3::ZERO; cols * rows];
        for r in 0..rows {
            let share = r as f32 / (rows - 1) as f32;
            let places: Vec<Vec3> = chains
                .iter()
                .zip(&ends)
                .map(|(c, &(end, on))| {
                    let own: f32 = c.points.windows(2).map(|w| (w[1] - w[0]).length()).sum();
                    let down = share * (own + past);
                    if down > own {
                        return end + on * (down - own);
                    }
                    let (seg, t) = along(&c.points, down / own.max(1e-6));
                    c.points[seg].lerp(c.points[seg + 1], t)
                })
                .collect();
            for (j, &pa) in places.iter().enumerate() {
                let pb = places[(j + 1) % places.len()];
                for m in 0..=between {
                    let f = m as f32 / (between + 1) as f32;
                    // Round the waist axis: the angle, the distance from
                    // the axis and the height go from one chain to the next.
                    let (fa, fb) = (flat(pa), flat(pb));
                    let (ha, hb) = ((pa - centre).dot(up), (pb - centre).dot(up));
                    let p = if fa.length() > 1e-4 && fb.length() > 1e-4 {
                        let turn = Quat::IDENTITY.slerp(Quat::from_rotation_arc(fa.normalize(), fb.normalize()), f);
                        let radius = fa.length() + (fb.length() - fa.length()) * f;
                        centre + up * (ha + (hb - ha) * f) + turn * fa.normalize() * radius
                    } else {
                        pa.lerp(pb, f)
                    };
                    rest[r * cols + j * (between + 1) + m] = p;
                }
            }
        }
        // How far each point may go: from nothing at the waist, `REACH` of
        // the way down.
        let mut reach = vec![0.0; cols * rows];
        for c in 0..cols {
            let mut down = 0.0;
            for r in 1..rows {
                down += (rest[r * cols + c] - rest[(r - 1) * cols + c]).length();
                reach[r * cols + c] = REACH * down;
            }
        }
        let links = links(cols, rows);
        let bends = bends(cols, rows, &[]);
        let fixed = fixed_rows(&reach, cols, rows);
        let rest_on_waist: Vec<Vec3> = {
            let back = world(scene, waist).inverse();
            rest.iter().map(|&p| back.transform_point3(p)).collect()
        };
        Some(Net {
            cols,
            rows,
            span: (SPACING / spacing).round().max(1.0) as usize,
            waist,
            waist_before: world(scene, waist),
            shape_on_waist: rest_on_waist.clone(),
            rest_on_waist,
            full: rest.clone(),
            settling: false,
            reach,
            cells: triangles(cols, rows, None),
            link_colours: Arc::new(link_colours(&links, cols * rows)),
            bend_colours: Arc::new(bend_colours(&bends, cols * rows)),
            solver: None,
            links,
            bends,
            chain_nodes,
            pos: rest.clone(),
            vel: vec![Vec3::ZERO; rest.len()],
            target: rest.clone(),
            gap: vec![THICKNESS; rest.len()],
            gap_out: vec![THICKNESS; rest.len()],
            outward: outward(&rest, cols, rows),
            fixed,
            open: Vec::new(),
            hold: vec![0.0; rest.len()],
            pressed: vec![0.0; rest.len()],
            shell_rest: Vec::new(),
            shell_before: Vec::new(),
            shell_was: Vec::new(),
            before: rest.clone(),
            rest,
            ready: false,
            active: false,
            nearby: Nearby::default(),
        })
    }

    /// Notes where the body's shells are around the net as it rests:
    /// call in the pose both were made in.
    pub(super) fn fitted(&mut self, scene: &Scene, shells: &[Shell]) {
        let back = world(scene, self.waist).inverse();
        self.shell_rest = shells.iter().map(|s| back * world(scene, s.node)).collect();
        self.settle(scene, shells);
    }

    /// Lets the net hang from its fixed top under gravity in the pose it
    /// was built in, round the body, and takes what it comes to as the
    /// shape it remembers. The cloth keeps its lengths: an A-line cut
    /// then hangs in closer than it was drawn, as soft cloth does, and
    /// still opens to its full width when something spreads it.
    fn settle(&mut self, scene: &Scene, shells: &[Shell]) {
        let waist = world(scene, self.waist);
        self.shape_on_waist.clone_from(&self.rest_on_waist);
        self.aim(&waist);
        self.pos.clone_from(&self.target);
        self.before.clone_from(&self.target);
        self.vel.fill(Vec3::ZERO);
        self.pressed.fill(0.0);
        let bodies: Vec<WorldShell> = shells.iter().map(|s| s.in_world(&world(scene, s.node))).collect();
        self.settling = true;
        self.waist_before = waist;
        for _ in 0..SETTLE_STEPS {
            self.advance(&Body::Still(&bodies), &waist, None, None, false, WARM_UP_STEP);
        }
        self.settling = false;
        let back = waist.inverse();
        self.shape_on_waist = self.pos.iter().map(|&p| back.transform_point3(p)).collect();
        self.vel.fill(Vec3::ZERO);
        self.pressed.fill(0.0);
        self.ready = false;
    }

    /// Has `solver` run the net's steps from now on; none for `run`.
    pub(super) fn solve_with(&mut self, solver: Option<SharedSolver>) {
        self.solver = solver;
    }

    /// What the GPU solver (`drape`) takes from the net: its grid, where
    /// it rests and what its points are joined by.
    pub(super) fn part(&self) -> NetPart<'_> {
        NetPart {
            cols: self.cols,
            rows: self.rows,
            span: self.span,
            fixed: self.fixed,
            waist: self.waist,
            rest: &self.rest,
            rest_on_waist: &self.rest_on_waist,
            open: &self.open,
            links: &self.links,
            bends: &self.bends,
            gap: &self.gap,
            gap_out: &self.gap_out,
            outward: self.outward,
        }
    }

    /// Its cloth as it rests, as triangles in the world.
    pub(super) fn resting_cloth(&self) -> impl Iterator<Item = [Vec3; 3]> + '_ {
        self.cells.iter().map(|t| t.map(|k| self.rest[k as usize]))
    }

    /// Its points, their speeds and how much each is pressed.
    pub(super) fn state(&self) -> (Vec<Vec3>, Vec<Vec3>, Vec<f32>) {
        (self.pos.clone(), self.vel.clone(), self.pressed.clone())
    }

    /// Its columns and rows.
    pub(super) fn size(&self) -> (usize, usize) {
        (self.cols, self.rows)
    }

    /// Starts the net again on its target at the next step.
    pub(super) fn reset(&mut self) {
        self.ready = false;
    }

    /// Moves the net with the character, as `Physics::carry`.
    pub(super) fn carry(&mut self, moved: Mat4) {
        for p in self.pos.iter_mut().chain(&mut self.target).chain(&mut self.before) {
            *p = moved.transform_point3(*p);
        }
        for v in &mut self.vel {
            *v = moved.transform_vector3(*v);
        }
        self.waist_before = moved * self.waist_before;
        for m in &mut self.shell_was {
            *m = moved * *m;
        }
    }

    /// Where the net rests now: its rest shape, carried by the waist.
    /// Nothing of the game's chains is read: they only gave the net its
    /// layout when it was built.
    fn aim(&mut self, waist: &Mat4) {
        for (t, r) in self.target.iter_mut().zip(&self.shape_on_waist) {
            *t = waist.transform_point3(*r);
        }
        for (t, r) in self.full.iter_mut().zip(&self.rest_on_waist) {
            *t = waist.transform_point3(*r);
        }
    }

    /// One frame of `dt` seconds, after the chains moved. `active` false
    /// leaves the skirt as the chains put it. `shells` is the body as it
    /// was fitted and `bodies` the same in the world now.
    #[allow(clippy::too_many_arguments)]
    pub(super) fn step(
        &mut self,
        scene: &Scene,
        active: bool,
        shells: &[Shell],
        bodies: &[WorldShell],
        floor: Option<(Vec3, Vec3)>,
        obstacles: Option<&Arc<Obstacles>>,
        dt: f32,
    ) {
        self.active = active;
        if !active {
            self.ready = false;
            return;
        }
        let waist = world(scene, self.waist);
        self.aim(&waist);
        // A limb that jumped, as when a pose is put on at once, would
        // go through the cloth: the net starts again.
        let back = waist.inverse();
        let places: Vec<Vec3> = bodies.iter().map(|s| back.transform_point3(s.centre())).collect();
        let jumped = places.len() == self.shell_before.len()
            && places
                .iter()
                .zip(&self.shell_before)
                .any(|(p, b)| (*p - *b).length_squared() > JUMP * JUMP);
        self.shell_before = places;
        let now: Vec<Mat4> = shells.iter().map(|s| world(scene, s.node)).collect();
        if !self.ready || jumped {
            self.start(scene, &waist, shells);
            self.shell_was.clone_from(&now);
        }
        if dt > 0.0 {
            // The net goes along with the waist (in `advance`): only the
            // motion relative to it is simulated, so that a turn of the
            // whole body does not leave the skirt behind.
            let was = self.shell_was.clone();
            let body = if now.len() == bodies.len() && was.len() == now.len() {
                Body::Moving {
                    shells,
                    from: &was,
                    to: &now,
                }
            } else {
                Body::Still(bodies)
            };
            self.advance(&body, &waist, floor, obstacles, true, dt);
        }
        self.shell_was = now;
        self.waist_before = waist;
        self.before.clone_from(&self.target);
    }

    /// Starts the net again in the pose the body is in now. The net
    /// begins as it rests on the waist, with the body as it was fitted
    /// around it, and the body is then moved into its pose over
    /// `WARM_UP` steps: the legs carry the cloth with them as they would
    /// have, so that it ends up on the right side of them whatever the
    /// pose, which a net put straight on its target does not.
    fn start(&mut self, scene: &Scene, waist: &Mat4, shells: &[Shell]) {
        for (p, r) in self.pos.iter_mut().zip(&self.shape_on_waist) {
            *p = waist.transform_point3(*r);
        }
        let cols = self.cols;
        self.pos[..cols].copy_from_slice(&self.target[..cols]);
        self.before.clone_from(&self.target);
        self.vel.fill(Vec3::ZERO);
        self.pressed.fill(0.0);
        self.waist_before = *waist;
        self.ready = true;
        let steps = WARM_UP;
        if shells.len() != self.shell_rest.len() {
            return;
        }
        let back = waist.inverse();
        let ends: Vec<(Mat4, Mat4)> = shells
            .iter()
            .zip(&self.shell_rest)
            .map(|(s, rest)| (*rest, back * world(scene, s.node)))
            .collect();
        let place = |f: f32| -> Vec<Mat4> { ends.iter().map(|(from, to)| *waist * between(from, to, f)).collect() };
        let mut from = place(0.0);
        for k in 1..=steps {
            let to = place(k as f32 / steps as f32);
            let body = Body::Moving {
                shells,
                from: &from,
                to: &to,
            };
            // The pose is taken in the air: the floor and the map are
            // there from the first step after it. With them there all
            // along, a body that lies down slides its legs off the cloth
            // they lay on. The arms and hands are left out too: each
            // part of the body goes its own straight way here, and an
            // arm on such a way would sweep the cloth along with it.
            // They push it in from the first step after.
            self.advance(&body, waist, None, None, false, WARM_UP_STEP);
            from = to;
        }
    }

    /// Moves the net on by `dt` seconds towards its target among the
    /// `body` (its arms and hands only `with_arms`), while the waist goes
    /// from where it was (`waist_before`) to `waist` and carries the net
    /// along. The step is worked out here (`prepare`) and run by the
    /// net's solver: `run` on the CPU, or the one it was given
    /// (`Net::solve_with`).
    #[allow(clippy::too_many_arguments)]
    fn advance(
        &mut self,
        body: &Body,
        waist: &Mat4,
        floor: Option<(Vec3, Vec3)>,
        obstacles: Option<&Arc<Obstacles>>,
        with_arms: bool,
        dt: f32,
    ) {
        let step = self.prepare(body, waist, floor, obstacles, with_arms, dt);
        let mut state = State {
            pos: std::mem::take(&mut self.pos),
            vel: std::mem::take(&mut self.vel),
            pressed: std::mem::take(&mut self.pressed),
        };
        match &self.solver {
            None => run(&step, &mut state, Scheme::InTurn),
            Some(solver) => {
                let mut solver = solver.0.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                solver.run(&step, &mut state);
                // A solver that leaves the map out has the net put on
                // it once, after the step.
                if !solver.rests_on_map() {
                    if let Some(surfaces) = step.surfaces.as_deref().filter(|s| !s.is_empty()) {
                        let mut column = vec![Vec3::ZERO; step.rows];
                        rest_columns(&step, surfaces, &mut column, &mut state);
                    }
                }
            }
        }
        self.pos = state.pos;
        self.vel = state.vel;
        self.pressed = state.pressed;
    }

    /// Everything one step of the solver needs, worked out from the net
    /// as it is and the body's and the waist's way over the step.
    fn prepare(
        &mut self,
        body: &Body,
        waist: &Mat4,
        floor: Option<(Vec3, Vec3)>,
        obstacles: Option<&Arc<Obstacles>>,
        with_arms: bool,
        dt: f32,
    ) -> Step {
        let (cols, rows) = (self.cols, self.rows);
        // The lengths the net keeps. The cloth's own are the rest
        // shape's (across the skirt no more than a little over the ones
        // it was built with); the lengths over one point, which keep its
        // bends, are those of the shape it remembers.
        let slack = SLACK;
        let lengths: Vec<f32> = self
            .links
            .iter()
            .map(|&(a, b, kind)| {
                let (a, b) = (a as usize, b as usize);
                let full = (self.full[a] - self.full[b]).length();
                match kind {
                    DOWN => full,
                    _ => full.min((self.rest[a] - self.rest[b]).length() * slack),
                }
            })
            .collect();
        // How far down the skirt each point is from the waist: it gets no
        // further from the top of its column than that.
        let mut tether = vec![0.0f32; cols * rows];
        for i in cols..cols * rows {
            tether[i] = tether[i - cols] + (self.full[i] - self.full[i - cols]).length();
        }
        // Per kind of link: the compliance pulled apart and pushed
        // together, and the least share of its length it is pushed to.
        let squeeze = SQUEEZE;
        let squeeze_down = SQUEEZE_DOWN;
        let bend = BEND;
        let bend_across = if self.settling {
            // Fluffier cloth is stiffer round the skirt while it
            // settles, up to as stiff as when it runs: it then stands
            // out as it was drawn.
            let fluff = FLUFF.clamp(0.0, 1.0);
            let limp = SETTLE_BEND;
            limp * (BEND_ACROSS / limp).powf(fluff * fluff)
        } else {
            BEND_ACROSS
        };
        let (least, least_down) = (LEAST, LEAST_DOWN);
        let kinds = [
            (STRETCH, squeeze_down, least_down),
            (STRETCH, squeeze, least),
            (SHEAR, squeeze, least),
        ];
        // The angles the net keeps are those of the shape it remembers.
        // A bend gives by the square of its links' length over the
        // cube of the cloth's bending length, which makes a strip of it
        // droop the same however many points it is made of.
        let fold = FOLD;
        let bend_rest: Vec<Option<BendRest>> = self
            .bends
            .iter()
            .map(|b| {
                let (angle, ..) = bend_angle(&self.target, b)?;
                let here = self.target[b.at as usize];
                let len = ((here - self.target[b.ends[0] as usize]).length()
                    + (here - self.target[b.ends[1] as usize]).length())
                    * 0.5;
                let length = if b.round { bend_across } else { bend };
                Some(BendRest {
                    angle,
                    compliance: len * len / (GRAVITY.length() * length.powi(3)),
                    most: (len / fold).min(2.6).max(angle.abs() + 0.3),
                })
            })
            .collect();
        let substeps = SUBSTEPS;

        // What the net may meet: the body and the map near it.
        let (mut lo, mut hi) = (Vec3::splat(f32::MAX), Vec3::splat(f32::MIN));
        for (p, t) in self.pos.iter().zip(&self.target) {
            lo = lo.min(*p).min(*t);
            hi = hi.max(*p).max(*t);
        }
        let reach = self.reach.iter().copied().fold(0.0, f32::max);
        let (lo, hi) = (lo - Vec3::splat(reach + 0.1), hi + Vec3::splat(reach + 0.1));
        let near = |s: &WorldShell| {
            let (slo, shi) = s.bounds();
            slo.cmple(hi).all() && shi.cmpge(lo).all()
        };
        self.nearby.refresh(obstacles, lo, hi);
        // The waist's way over this step, which the net is carried along
        // bit by bit: all at once it would be thrown into the floor or
        // a seat and bounce off it.
        let waist_from = self.waist_before;
        let carried = waist_from != *waist;
        let mut waist_at = waist_from;
        let mut places_before = body.places(0.0);

        // The skirt's memory of its shape: how far each link down it is
        // turned back to its rest direction per step, from the top of
        // the free cloth to the hem.
        let restore = if self.settling {
            (0.0, 0.0)
        } else {
            (RESTORE.0, RESTORE.1)
        };
        let fixed = self.fixed * cols;
        let h = dt / substeps as f32;
        // Points the garment has no cloth at stay on the target, out of
        // everything's way.
        let none: Vec<bool> = (0..cols * rows)
            .map(|i| self.open.get(i).is_some_and(|o| o & OPEN_POINT != 0))
            .collect();
        let mut hold = std::mem::take(&mut self.hold);
        hold.resize(cols * rows, 0.0);
        for (i, k) in hold.iter_mut().enumerate() {
            let hem = tether[(rows - 1) * cols + i % cols].max(1e-6);
            *k = if i < fixed {
                1.0
            } else {
                // Per step a link is turned by the share that holds
                // that length of cloth: g times the length times the
                // step squared, over its own length squared.
                let held = restore.0 + (restore.1 - restore.0) * (tether[i] / hem);
                let link = (tether[i] - tether[i - cols]).max(1e-4);
                (GRAVITY.length() * held * h * h / (link * link)).min(0.5)
            };
        }
        self.hold.clone_from(&hold);
        // A point pressed on something is heavier.
        let heavy = HEAVY;
        let light: Vec<f32> = (0..cols * rows)
            .map(|i| {
                if i < fixed || none[i] {
                    0.0
                } else {
                    1.0 / (1.0 + heavy * self.pressed[i])
                }
            })
            .collect();
        // Points the cloth's own cells do not move: the fixed top, where
        // there is no cloth, and the rows that sit on the hips.
        let apart_from: Vec<bool> = (0..cols * rows)
            .map(|i| i < fixed || none[i] || self.reach[i] < TIGHT)
            .collect();
        let mut subs = Vec::with_capacity(substeps as usize);
        for step in 0..substeps {
            let k = (step + 1) as f32 / substeps as f32;
            let carry = carried.then(|| {
                let next = if step + 1 == substeps {
                    *waist
                } else {
                    between(&waist_from, waist, k)
                };
                let moved = next * waist_at.inverse();
                waist_at = next;
                moved
            });
            // The body now, and how each part of it moved over this
            // step: what lies on a limb goes along with it.
            let places = body.places(k);
            let bodies = body.at(places.as_deref());
            let moves: Vec<Mat4> = match (&places, &places_before) {
                (Some(now), Some(before)) => now
                    .iter()
                    .zip(before)
                    .map(|(n, b)| if n == b { Mat4::IDENTITY } else { *n * b.inverse() })
                    .collect(),
                _ => vec![Mat4::IDENTITY; bodies.len()],
            };
            places_before = places;
            let shells: Vec<(WorldShell, Mat4)> = bodies
                .iter()
                .zip(&moves)
                .filter(|(s, _)| (!s.outside || with_arms) && near(s))
                .map(|(s, m)| (s.clone(), *m))
                .collect();
            subs.push(Sub { k, carry, shells });
        }
        Step {
            cols,
            rows,
            fixed,
            h,
            damping: (-DAMPING * h).exp(),
            links: Arc::new(self.links.clone()),
            link_colours: self.link_colours.clone(),
            lengths,
            kinds,
            bends: Arc::new(self.bends.clone()),
            bend_colours: self.bend_colours.clone(),
            bend_rest,
            cells: Arc::new(self.cells.clone()),
            gap: Arc::new(self.gap.clone()),
            gap_out: Arc::new(self.gap_out.clone()),
            outward: self.outward,
            tether,
            hold,
            light,
            tight: self.reach.iter().map(|&r| r < TIGHT).collect(),
            none,
            apart_from,
            before: self.before.clone(),
            target: self.target.clone(),
            floor,
            subs,
            surfaces: Some(self.nearby.surfaces.clone()),
        }
    }

    /// The net and its target for drawing, with the directions along
    /// their surfaces at each point.
    fn shape(&self) -> NetShape {
        NetShape {
            active: self.active && self.ready,
            pos: frames(&self.pos, self.cols, self.rows, &self.open, self.span),
            target: frames(&self.target, self.cols, self.rows, &self.open, self.span),
            inner: self.gap.iter().map(|g| (THICKNESS - g) * self.outward).collect(),
            pressed: self.pressed.clone(),
        }
    }
}

impl Net {
    /// Tells the net which of its cells the garment has cloth in
    /// (`cols` per row, `rows - 1` rows): links through the others go,
    /// and points with no cloth round them stay out of the way. A slit
    /// dress is two flaps then, not a tube.
    fn cover(&mut self, cells: &[bool]) {
        let (cols, rows) = (self.cols, self.rows);
        if cells.iter().all(|&c| c) {
            return;
        }
        let cell = |c: usize, r: isize| r >= 0 && (r as usize) < rows - 1 && cells[r as usize * cols + c % cols];
        let mut open = vec![0u8; cols * rows];
        for r in 0..rows {
            for c in 0..cols {
                let i = r * cols + c;
                let last = (c + cols - 1) % cols;
                let r = r as isize;
                if !cell(c, r - 1) && !cell(c, r) {
                    open[i] |= OPEN_ROUND;
                }
                if !cell(c, r - 1) && !cell(c, r) && !cell(last, r - 1) && !cell(last, r) {
                    open[i] |= OPEN_POINT;
                }
            }
        }
        // The fixed rows stay whole: they sit on the body.
        for o in &mut open[..self.fixed * cols] {
            *o = 0;
        }
        let round = |i: u32| open[i as usize] & OPEN_ROUND == 0;
        let point = |i: u32| open[i as usize] & OPEN_POINT == 0;
        self.links.retain(|&(a, b, kind)| match kind {
            ACROSS => round(a),
            DOWN => point(a) && point(b),
            // A diagonal lies in one cell: `a` is in its upper row, at
            // its first column or the one after.
            _ => {
                let (ca, ra) = (a as usize % cols, a as usize / cols);
                let first = if (b as usize % cols) == (ca + 1) % cols {
                    ca
                } else {
                    (ca + cols - 1) % cols
                };
                cells[ra * cols + first]
            }
        });
        self.bends = bends(cols, rows, &open);
        self.link_colours = Arc::new(link_colours(&self.links, cols * rows));
        self.bend_colours = Arc::new(bend_colours(&self.bends, cols * rows));
        self.cells = triangles(cols, rows, Some(cells));
        self.open = open;
    }
}

/// The most a garment is taken to hang past the ends of its chains.
const PAST: f32 = 0.4;

/// How far the cloth weighted to `chain_nodes` hangs past the ends of
/// the chains: `ends` gives each chain's end and the way it points
/// there. The furthest vertex counts, each measured from the end
/// nearest to it.
fn past_the_ends(scene: &Scene, chain_nodes: &[usize], ends: &[(Vec3, Vec3)]) -> f32 {
    let (world, _) = scene.world();
    let mut past = 0.0f32;
    for r in &scene.renderers {
        if !r.skinned || r.mesh.skin.is_empty() || r.mesh.positions.is_empty() {
            continue;
        }
        let ours: Vec<bool> = r
            .bones
            .iter()
            .map(|b| b.is_some_and(|n| chain_nodes.binary_search(&n).is_ok()))
            .collect();
        if !ours.iter().any(|&o| o) {
            continue;
        }
        let positions = scene.draw_mesh(r, &world).positions();
        for (sv, p) in r.mesh.skin.iter().zip(&positions) {
            let share: f32 = (0..4)
                .filter(|&k| ours.get(sv.bones[k] as usize).copied().unwrap_or(false))
                .map(|k| sv.weights[k])
                .sum();
            if share <= 0.5 {
                continue;
            }
            let p = Vec3::from(*p);
            let Some(&(end, on)) = ends
                .iter()
                .min_by(|a, b| (a.0 - p).length_squared().total_cmp(&(b.0 - p).length_squared()))
            else {
                continue;
            };
            past = past.max(past_one(p, end, on));
        }
    }
    past.min(PAST)
}

/// How far past a chain's `end` the point `p` is, along the way `on` the
/// chain points there.
fn past_one(p: Vec3, end: Vec3, on: Vec3) -> f32 {
    (p - end).dot(on).max(0.0)
}

/// How many columns between each two chains and how many rows put the
/// points of a net `spacing` apart: `length` is the skirt's length and
/// `round` the distance between two chains at the hem.
fn grid(length: f32, round: f32, spacing: f32) -> (usize, usize) {
    let between = ((round / spacing).round() as usize).clamp(1, BETWEEN + 1) - 1;
    let rows = ((length / spacing).round() as usize + 1).clamp(ROWS.0, ROWS.1);
    (between, rows)
}

/// The cells of a net (`cols` per row, `rows - 1` rows) that a triangle
/// of a mesh bound to it lies in, added to `cells`. `on_net` gives each
/// bound vertex's place on the net as a column and a row with fractions.
fn covered(cells: &mut [bool], cols: usize, indices: &[u32], on_net: &std::collections::HashMap<u32, [f32; 2]>) {
    let rows = cells.len() / cols;
    for t in indices.chunks_exact(3) {
        let (Some(a), Some(b), Some(c)) = (on_net.get(&t[0]), on_net.get(&t[1]), on_net.get(&t[2])) else {
            continue;
        };
        // Columns go round: the other two are taken the short way from
        // the first.
        let near = |u: f32| a[0] + (u - a[0] + cols as f32 * 0.5).rem_euclid(cols as f32) - cols as f32 * 0.5;
        let us = [a[0], near(b[0]), near(c[0])];
        let vs = [a[1], b[1], c[1]];
        // The triangle's box on the net, a little smaller so that one
        // that only touches a cell's side does not count for it.
        let lo = |x: [f32; 3]| x.iter().copied().fold(f32::MAX, f32::min) + 0.05;
        let hi = |x: [f32; 3]| x.iter().copied().fold(f32::MIN, f32::max) - 0.05;
        let (u0, u1) = (lo(us).floor() as i64, hi(us).max(lo(us)).floor() as i64);
        let (v0, v1) = (lo(vs).floor() as i64, hi(vs).max(lo(vs)).floor() as i64);
        for v in v0.max(0)..=v1.min(rows as i64 - 1) {
            for u in u0..=u1 {
                cells[v as usize * cols + u.rem_euclid(cols as i64) as usize] = true;
            }
        }
    }
}

/// How many rows from the waist down are fixed: those within `FIXED` of
/// it down the skirt, the waist's own always.
fn fixed_rows(reach: &[f32], cols: usize, rows: usize) -> usize {
    let within = FIXED * REACH;
    (1..rows)
        .take_while(|&r| reach[r * cols..(r + 1) * cols].iter().all(|&d| d <= within))
        .count()
        + 1
}

/// One pass over the links, in `order`: each is brought to its length,
/// by the lightness of its two ends.
fn lengths_pass(
    links: &[(u32, u32, u8)],
    order: &[u32],
    lengths: &[f32],
    kinds: &[(f32, f32, f32); 3],
    light: &[f32],
    pos: &mut [Vec3],
    h: f32,
) {
    for &l in order {
        let ((a, b, kind), len) = (links[l as usize], lengths[l as usize]);
        let (a, b) = (a as usize, b as usize);
        let (pulled, pushed, least) = kinds[kind as usize];
        let (wa, wb) = (light[a], light[b]);
        let d = pos[a] - pos[b];
        let dist = d.length();
        if dist <= 1e-9 || wa + wb == 0.0 {
            continue;
        }
        // Pushed together a link gives way, down to a share of its
        // length.
        let (compliance, len) = if dist >= len {
            (pulled, len)
        } else if dist < len * least {
            (0.0, len * least)
        } else {
            (pushed, len)
        };
        let alpha = compliance * (len / LINK).powi(2) / (h * h);
        let lambda = -(dist - len) / (wa + wb + alpha);
        let n = d / dist;
        pos[a] += n * (lambda * wa);
        pos[b] -= n * (lambda * wb);
    }
}

/// Whether a ring grid's surface (round cross down) faces away from the
/// line through the middles of its rows: 1, or -1 when it faces it.
fn outward(points: &[Vec3], cols: usize, rows: usize) -> f32 {
    let mut sum = 0.0;
    for r in 0..rows {
        let row = &points[r * cols..(r + 1) * cols];
        let middle = row.iter().sum::<Vec3>() / cols as f32;
        let below = (r + 1).min(rows - 1);
        let above = r.saturating_sub(1);
        for c in 0..cols {
            let round = row[(c + 1) % cols] - row[(c + cols - 1) % cols];
            let down = points[below * cols + c] - points[above * cols + c];
            sum += round.cross(down).normalize_or_zero().dot(row[c] - middle);
        }
    }
    if sum < 0.0 {
        -1.0
    } else {
        1.0
    }
}

/// The points the directions of a net's surface at point `i` are taken
/// between, `span` cells to each side: round the skirt, down it, and what
/// the first is to be multiplied by.
pub(super) fn beside(i: usize, cols: usize, rows: usize, open: &[u8], span: usize) -> ([usize; 2], [usize; 2], f32) {
    let (c, r) = (i % cols, i / cols);
    let at = |c: usize, r: usize| r * cols + c % cols;
    // Whether there is cloth from the point in column `c` to the next.
    let joined = |c: usize| open.get(at(c, r)).is_none_or(|o| o & OPEN_ROUND == 0);
    // Round the skirt as far as there is cloth: at the edge of a slit
    // only on its own side.
    let next = (0..span).take_while(|&k| joined(c + k)).count();
    let last = (0..span).take_while(|&k| joined(c + cols * span - k - 1)).count();
    let (next, last) = if next + last == 0 { (span, span) } else { (next, last) };
    let round = [at(c + cols * span - last, r), at(c + next, r)];
    let turn = (2 * span) as f32 / (next + last) as f32;
    // Down it as far as there is cloth too: a point without any stays
    // with the waist, and a hem that took its direction from one stuck
    // out in spikes. The hem's row takes twice as many rows up: a cell
    // tucked under at the hem does not turn the surface over.
    let cloth = |r: usize| open.get(at(c, r)).is_none_or(|o| o & OPEN_POINT == 0);
    let above = |far: usize| r - (1..=far.min(r)).take_while(|&k| cloth(r - k)).count();
    let below = (1..=span).take_while(|&k| r + k < rows && cloth(r + k)).count();
    let down = if below == 0 && rows > 2 {
        [at(c, above(2 * span)), i]
    } else {
        [at(c, above(span)), at(c, r + below)]
    };
    (round, down, turn)
}

/// The points next to point `i` round the skirt and down it, the point
/// itself where there is no cloth on one side.
pub(super) fn next_to(i: usize, cols: usize, rows: usize, open: &[u8]) -> [usize; 4] {
    let ([a, b], [c, d], _) = beside(i, cols, rows, open, 1);
    [a, b, c, d]
}

/// The points of a grid as the drawn cloth runs: without the ripples of
/// one cell to the next, all wider folds as they are. `drawn` in
/// `drape.wgsl` does the same.
fn eased(points: &[Vec3], cols: usize, rows: usize, open: &[u8]) -> Vec<Vec3> {
    let near: Vec<[usize; 4]> = (0..cols * rows).map(|i| next_to(i, cols, rows, open)).collect();
    // Round the skirt, then down it.
    (0..2).fold(points.to_vec(), |points, way| {
        let sides = |i: usize| (near[i][2 * way], near[i][2 * way + 1]);
        let edge = |i: usize| sides(i).0 == i || sides(i).1 == i;
        let bend = |i: usize| {
            let (a, b) = sides(i);
            if edge(i) {
                Vec3::ZERO
            } else {
                points[a] + points[b] - points[i] * 2.0
            }
        };
        (0..points.len())
            .map(|i| {
                let (a, b) = sides(i);
                if edge(i) {
                    points[i]
                } else {
                    points[i] - (bend(a) + bend(b) - bend(i) * 2.0) / 16.0
                }
            })
            .collect()
    })
}

/// Each point of a grid with the directions round the waist and down
/// the skirt there, taken `span` cells to each side.
fn frames(points: &[Vec3], cols: usize, rows: usize, open: &[u8], span: usize) -> Vec<[Vec3; 3]> {
    (0..cols * rows)
        .map(|i| {
            let (round, down, turn) = beside(i, cols, rows, open, span);
            [
                points[i],
                (points[round[1]] - points[round[0]]) * turn,
                points[down[1]] - points[down[0]],
            ]
        })
        .collect()
}

/// A garment vertex bound to a net: the triangle of the rest net it is
/// nearest to, where on it, and how much it follows the net.
#[derive(Debug, Clone, Copy)]
pub struct Bound {
    pub vertex: u32,
    pub net: u32,
    pub corners: [u32; 3],
    pub bary: [f32; 3],
    pub weight: f32,
    /// The vertex as it rests, in the frame of the rest net's surface
    /// there: its place, normal and tangent.
    pub local: [Vec3; 3],
}

/// The bound vertices of one renderer.
#[derive(Debug, Clone)]
pub struct Binding {
    pub renderer: usize,
    /// The mesh it was bound for, by address.
    pub mesh: usize,
    /// A finer copy of the mesh, which `vertices` are of and which is
    /// drawn in its place (`split`).
    pub fine: Option<Arc<Mesh>>,
    pub vertices: Vec<Bound>,
}

/// Closest point of the triangle `a b c` to `p`, as weights of its corners
/// (Ericson, Real-Time Collision Detection 5.1.5).
fn closest_on_triangle(p: Vec3, a: Vec3, b: Vec3, c: Vec3) -> [f32; 3] {
    let (ab, ac, ap) = (b - a, c - a, p - a);
    let (d1, d2) = (ab.dot(ap), ac.dot(ap));
    if d1 <= 0.0 && d2 <= 0.0 {
        return [1.0, 0.0, 0.0];
    }
    let bp = p - b;
    let (d3, d4) = (ab.dot(bp), ac.dot(bp));
    if d3 >= 0.0 && d4 <= d3 {
        return [0.0, 1.0, 0.0];
    }
    let vc = d1 * d4 - d3 * d2;
    if vc <= 0.0 && d1 >= 0.0 && d3 <= 0.0 {
        let v = d1 / (d1 - d3);
        return [1.0 - v, v, 0.0];
    }
    let cp = p - c;
    let (d5, d6) = (ab.dot(cp), ac.dot(cp));
    if d6 >= 0.0 && d5 <= d6 {
        return [0.0, 0.0, 1.0];
    }
    let vb = d5 * d2 - d1 * d6;
    if vb <= 0.0 && d2 >= 0.0 && d6 <= 0.0 {
        let w = d2 / (d2 - d6);
        return [1.0 - w, 0.0, w];
    }
    let va = d3 * d6 - d5 * d4;
    if va <= 0.0 && (d4 - d3) >= 0.0 && (d5 - d6) >= 0.0 {
        let w = (d4 - d3) / ((d4 - d3) + (d5 - d6));
        return [0.0, 1.0 - w, w];
    }
    let denom = 1.0 / (va + vb + vc);
    let (v, w) = (vb * denom, vc * denom);
    [1.0 - v - w, v, w]
}

/// The triangle nearest to `p`, how far it is and where on it.
fn nearest(p: Vec3, points: &[Vec3], triangles: &[[u32; 3]]) -> Option<(f32, [u32; 3], [f32; 3])> {
    let mut best: Option<(f32, [u32; 3], [f32; 3])> = None;
    for tri in triangles {
        let [a, b, c] = tri.map(|i| points[i as usize]);
        let bary = closest_on_triangle(p, a, b, c);
        let d = (p - (a * bary[0] + b * bary[1] + c * bary[2])).length_squared();
        if best.is_none_or(|(least, ..)| d < least) {
            best = Some((d, *tri, bary));
        }
    }
    best.map(|(d, tri, bary)| (d.sqrt(), tri, bary))
}

/// Binds every vertex weighted to a net's chains, in every renderer of
/// the scene whether shown or not, to the rest net. With `longest` the
/// meshes are split until no edge on cloth is longer.
pub(super) fn bind(scene: &Scene, nets: &mut [Net], longest: Option<f32>) -> Vec<Binding> {
    if nets.is_empty() {
        return Vec::new();
    }
    let (world, _) = scene.world();
    let mut of_net = vec![u32::MAX; scene.nodes.len()];
    for (k, net) in nets.iter().enumerate() {
        for &n in &net.chain_nodes {
            of_net[n] = k as u32;
        }
    }
    // A chain may leave out the last bones of its strip, which a longer
    // skirt has a use for: what hangs on them hangs on the skirt too.
    for n in 0..scene.nodes.len() {
        let above = std::iter::successors(Some(n), |&i| scene.nodes[i].parent);
        if let Some(net) = above.map(|i| of_net[i]).find(|&k| k != u32::MAX) {
            of_net[n] = net;
        }
    }
    // The rest nets' triangles, two per cell.
    let triangles: Vec<Vec<[u32; 3]>> = nets.iter().map(|net| triangles(net.cols, net.rows, None)).collect();
    // Per net point: how far out of the net the innermost layer bound
    // there is.
    let mut inner: Vec<Vec<f32>> = nets.iter().map(|n| vec![f32::MAX; n.rest.len()]).collect();
    let mut outer: Vec<Vec<f32>> = nets.iter().map(|n| vec![f32::MIN; n.rest.len()]).collect();
    let mut out: Vec<Binding> = Vec::new();
    // Per binding and vertex: its place, normal and tangent at rest,
    // which are put in the net's frame once the nets know where they
    // have cloth.
    let mut resting: Vec<Vec<[Vec3; 3]>> = Vec::new();
    // Per binding: how many of its vertices are the mesh's own.
    let mut owns: Vec<usize> = Vec::new();
    // Per net: the cells some bound triangle lies in.
    let mut cells: Vec<Vec<bool>> = nets.iter().map(|n| vec![false; n.cols * (n.rows - 1)]).collect();
    for (ri, r) in scene.renderers.iter().enumerate() {
        if !r.skinned || r.mesh.skin.is_empty() || r.mesh.positions.is_empty() {
            continue;
        }
        let slots: Vec<u32> = r.bones.iter().map(|b| b.map_or(u32::MAX, |n| of_net[n])).collect();
        if slots.iter().all(|&s| s == u32::MAX) {
            continue;
        }
        let draw = scene.draw_mesh(r, &world);
        let positions = draw.positions();
        let posed = draw.posed();
        let mut vertices: Vec<Bound> = Vec::new();
        let mut places = Vec::new();
        for (vi, (sv, p)) in r.mesh.skin.iter().zip(&positions).enumerate() {
            // The net the vertex is most weighted to, and by how much.
            let mut share = [0.0f32; 4];
            let mut nets_of = [u32::MAX; 4];
            for k in 0..4 {
                let net = slots.get(sv.bones[k] as usize).copied().unwrap_or(u32::MAX);
                if net == u32::MAX || sv.weights[k] <= 0.0 {
                    continue;
                }
                let slot = nets_of.iter().position(|&n| n == net || n == u32::MAX).unwrap_or(0);
                nets_of[slot] = net;
                share[slot] += sv.weights[k];
            }
            let Some(best) = (0..4)
                .filter(|&k| nets_of[k] != u32::MAX)
                .max_by(|&a, &b| share[a].total_cmp(&share[b]))
            else {
                continue;
            };
            let k = nets_of[best] as usize;
            let net = &nets[k];
            let p = Vec3::from(*p);
            let Some((_, corners, bary)) = nearest(p, &net.rest, &triangles[k]) else {
                continue;
            };
            let dist = net.off(p, corners, bary);
            let near = 1.0 - ((dist - NEAR) / (FAR - NEAR)).clamp(0.0, 1.0);
            let weight = share[best].min(1.0) * near;
            if weight <= 1e-3 {
                continue;
            }
            let t = posed.tangents[vi];
            places.push([p, Vec3::from(posed.normals[vi]), Vec3::new(t[0], t[1], t[2])]);
            vertices.push(Bound {
                vertex: vi as u32,
                net: k as u32,
                corners,
                bary,
                weight,
                local: [Vec3::ZERO; 3],
            });
        }
        for (k, net) in nets.iter().enumerate() {
            // Where on the net each vertex bound to it is.
            let cols = net.cols as i32;
            let on_net: std::collections::HashMap<u32, [f32; 2]> = vertices
                .iter()
                .filter(|b| b.net == k as u32)
                .map(|b| {
                    let first = (b.corners[0] as usize % net.cols) as i32;
                    let (mut u, mut v) = (0.0, 0.0);
                    for (&c, &w) in b.corners.iter().zip(&b.bary) {
                        let col = (c as usize % net.cols) as i32;
                        let col = first + (col - first + cols / 2).rem_euclid(cols) - cols / 2;
                        u += col as f32 * w;
                        v += (c as usize / net.cols) as f32 * w;
                    }
                    (b.vertex, [u, v])
                })
                .collect();
            covered(&mut cells[k], net.cols, &r.mesh.indices, &on_net);
        }
        if !vertices.is_empty() {
            let own = vertices.len();
            let fine = longest.and_then(|longest| {
                let rest: Vec<[Vec3; 3]> = (0..positions.len())
                    .map(|vi| {
                        let t = posed.tangents[vi];
                        [
                            Vec3::from(positions[vi]),
                            Vec3::from(posed.normals[vi]),
                            Vec3::new(t[0], t[1], t[2]),
                        ]
                    })
                    .collect();
                bind_between(&r.mesh, rest, longest, nets, &triangles, &mut vertices, &mut places)
            });
            owns.push(own);
            out.push(Binding {
                renderer: ri,
                mesh: Arc::as_ptr(&r.mesh) as *const u8 as usize,
                fine,
                vertices,
            });
            resting.push(places);
        }
    }
    // A net with no cloth in some of its cells is cut there, unless
    // nothing is bound to it at all.
    for (net, cells) in nets.iter_mut().zip(&cells) {
        if cells.iter().any(|&c| c) {
            net.cover(cells);
        }
    }
    // A vertex just past the last cell with cloth, at the hem or a slit,
    // is bound to that cell: the corners of the next stay with the waist.
    for (binding, places) in out.iter_mut().zip(&resting) {
        for (bound, &[p, ..]) in binding.vertices.iter_mut().zip(places) {
            let net = &nets[bound.net as usize];
            let none = |c: u32| net.open.get(c as usize).is_some_and(|o| o & OPEN_POINT != 0);
            if bound.corners.iter().any(|&c| none(c)) {
                if let Some((_, corners, bary)) = nearest(p, &net.rest, &net.cells) {
                    (bound.corners, bound.bary) = (corners, bary);
                }
            }
        }
    }
    // Each vertex in the frame of the rest net's surface where it is
    // bound.
    let rest_frames: Vec<Vec<[Vec3; 3]>> = nets
        .iter()
        .map(|n| frames(&n.rest, n.cols, n.rows, &n.open, n.span))
        .collect();
    let round_frames: Vec<Vec<[Vec3; 3]>> = nets.iter().map(round_frames).collect();
    for ((binding, places), &own) in out.iter_mut().zip(&resting).zip(&owns) {
        for (i, (bound, &[p, normal, tangent])) in binding.vertices.iter_mut().zip(places).enumerate() {
            let k = bound.net as usize;
            let (at, turn) = surface(&rest_frames[k], bound);
            let back = turn.transpose();
            let flat = back * (p - at);
            bound.local = if longest.is_some() {
                let back = surface(&round_frames[k], bound).1.transpose();
                let at = rounded(&round_frames[k], bound);
                [back * (p - at), back * normal, back * tangent]
            } else {
                [flat, back * normal, back * tangent]
            };
            // The cloth is kept off by the mesh's own corners.
            if i < own && bound.weight > 0.5 {
                let out_of = flat.z * nets[k].outward;
                for (&c, &w) in bound.corners.iter().zip(&bound.bary) {
                    if w > 0.2 {
                        inner[k][c as usize] = inner[k][c as usize].min(out_of);
                        outer[k][c as usize] = outer[k][c as usize].max(out_of);
                    }
                }
            }
        }
    }
    // The net is kept as far off the skin as puts its innermost layer
    // `THICKNESS` off it; a point with no layer takes its neighbours'.
    for ((net, inner), outer) in nets.iter_mut().zip(&inner).zip(&outer) {
        let usual = |all: &[f32]| {
            let known: Vec<f32> = all.iter().copied().filter(|d| d.abs() < f32::MAX).collect();
            if known.is_empty() {
                0.0
            } else {
                known.iter().sum::<f32>() / known.len() as f32
            }
        };
        let (usual_in, usual_out) = (usual(inner), usual(outer));
        for (gap, &d) in net.gap.iter_mut().zip(inner) {
            let d = if d < f32::MAX { d } else { usual_in };
            *gap = THICKNESS - d.clamp(-LAYER, LAYER);
        }
        // The same for the outermost layer, which an arm lies on.
        for (gap, &d) in net.gap_out.iter_mut().zip(outer) {
            let d = if d > f32::MIN { d } else { usual_out };
            *gap = THICKNESS + d.clamp(-LAYER, LAYER);
        }
    }
    out
}

/// The frames of a net's surface at rest as it is drawn, eased and each
/// with those around it, as `cs_frames` in `drape.wgsl`.
fn round_frames(n: &Net) -> Vec<[Vec3; 3]> {
    let points = eased(&n.rest, n.cols, n.rows, &n.open);
    let flat = frames(&points, n.cols, n.rows, &n.open, n.span);
    (0..flat.len())
        .map(|i| {
            let ([a, b], [c, d], _) = beside(i, n.cols, n.rows, &n.open, n.span);
            let mean = |k: usize| (flat[i][k] * 2.0 + flat[a][k] + flat[b][k] + flat[c][k] + flat[d][k]) / 6.0;
            [flat[i][0], mean(1), mean(2)]
        })
        .collect()
}

/// Where the vertices of a binding of the GPU's nets rest.
pub(super) fn resting(nets: &[Net], binding: &Binding) -> Vec<Vec3> {
    let frames: Vec<_> = nets.iter().map(round_frames).collect();
    binding
        .vertices
        .iter()
        .map(|b| {
            let points = &frames[b.net as usize];
            rounded(points, b) + surface(points, b).1 * b.local[0]
        })
        .collect()
}

/// Splits a mesh whose bound vertices are `vertices`, resting at
/// `places`, and binds the new ones too; `rest` is how every vertex of
/// the mesh rests. Returns the finer mesh.
fn bind_between(
    mesh: &Mesh,
    rest: Vec<[Vec3; 3]>,
    longest: f32,
    nets: &[Net],
    triangles: &[Vec<[u32; 3]>],
    vertices: &mut Vec<Bound>,
    places: &mut Vec<[Vec3; 3]>,
) -> Option<Arc<Mesh>> {
    let mut of: Vec<Option<(u32, f32)>> = vec![None; rest.len()];
    for b in vertices.iter() {
        of[b.vertex as usize] = Some((b.net, b.weight));
    }
    let cloth: Vec<bool> = of.iter().map(Option::is_some).collect();
    let (fine, made) = super::split::split(mesh, &rest, &cloth, longest)?;
    let looks: Vec<Near> = nets.iter().zip(triangles).map(|(n, t)| Near::new(&n.rest, t)).collect();
    for ([a, b], place) in made {
        let (a, b) = (a as usize, b as usize);
        let vertex = of.len() as u32;
        // On the net of the end that follows one more, by how much the
        // two do halfway.
        let weight = |of: Option<(u32, f32)>| of.map_or(0.0, |o| o.1);
        let (from, to) = (of[a], of[b]);
        let half = (weight(from) + weight(to)) / 2.0;
        let bound = if weight(from) >= weight(to) { from } else { to }.and_then(|(net, _)| {
            let k = net as usize;
            let (_, corners, bary) = looks[k].nearest(place[0], &nets[k].rest, &triangles[k])?;
            vertices.push(Bound {
                vertex,
                net,
                corners,
                bary,
                weight: half,
                local: [Vec3::ZERO; 3],
            });
            places.push(place);
            Some((net, half))
        });
        of.push(bound);
    }
    Some(Arc::new(fine))
}

/// A net's triangles by where they are, to find the nearest without
/// going through all of them.
struct Near {
    boxes: std::collections::HashMap<[i32; 3], Vec<u32>>,
}

impl Near {
    const SIDE: f32 = 0.04;

    fn cell(p: Vec3) -> [i32; 3] {
        (p / Self::SIDE).floor().as_ivec3().to_array()
    }

    fn new(points: &[Vec3], triangles: &[[u32; 3]]) -> Self {
        let mut boxes: std::collections::HashMap<[i32; 3], Vec<u32>> = Default::default();
        for (i, tri) in triangles.iter().enumerate() {
            let [a, b, c] = tri.map(|k| points[k as usize]);
            let (low, high) = (Self::cell(a.min(b).min(c)), Self::cell(a.max(b).max(c)));
            for x in low[0]..=high[0] {
                for y in low[1]..=high[1] {
                    for z in low[2]..=high[2] {
                        boxes.entry([x, y, z]).or_default().push(i as u32);
                    }
                }
            }
        }
        Near { boxes }
    }

    /// As `nearest`: what lies in the boxes round `p`'s own is enough
    /// when it is no further than the side of one; else all are asked.
    fn nearest(&self, p: Vec3, points: &[Vec3], triangles: &[[u32; 3]]) -> Option<(f32, [u32; 3], [f32; 3])> {
        let [x, y, z] = Self::cell(p);
        let mut close: Vec<u32> = Vec::new();
        for dx in -1..=1 {
            for dy in -1..=1 {
                for dz in -1..=1 {
                    close.extend(self.boxes.get(&[x + dx, y + dy, z + dz]).into_iter().flatten());
                }
            }
        }
        close.sort_unstable();
        close.dedup();
        let close: Vec<[u32; 3]> = close.into_iter().map(|i| triangles[i as usize]).collect();
        nearest(p, points, &close)
            .filter(|(d, ..)| *d <= Self::SIDE)
            .or_else(|| nearest(p, points, triangles))
    }
}

/// One net as drawn: each point with the directions round and down.
#[derive(Debug, Clone)]
pub struct NetShape {
    pub active: bool,
    pub pos: Vec<[Vec3; 3]>,
    pub target: Vec<[Vec3; 3]>,
    /// Per point: how far out of the net its innermost layer rests,
    /// along the surface's own third direction, and how much the net is
    /// pressed on something there, 0 to 1.
    pub inner: Vec<f32>,
    pub pressed: Vec<f32>,
}

/// The cloth nets of a character, for `Scene::pose` to put the bound
/// vertices on.
#[derive(Debug, Clone)]
pub struct ClothDraw {
    pub nets: Vec<NetShape>,
    pub bindings: Arc<Vec<Binding>>,
    /// The body in the world, which the vertices are kept out of.
    pub shells: Arc<Vec<WorldShell>>,
}

/// The place and the turn of a net's surface at a bound vertex.
fn surface(points: &[[Vec3; 3]], b: &Bound) -> (Vec3, Mat3) {
    let mut p = Vec3::ZERO;
    let (mut round, mut down) = (Vec3::ZERO, Vec3::ZERO);
    for (&c, &w) in b.corners.iter().zip(&b.bary) {
        let [q, r, d] = points[c as usize];
        p += q * w;
        round += r * w;
        down += d * w;
    }
    let e1 = down.normalize_or_zero();
    let e3 = round.cross(down).normalize_or_zero();
    let e2 = e3.cross(e1);
    (p, Mat3::from_cols(e1, e2, e3))
}

/// How round the net is between its points: the share of the way from its
/// flat triangles onto the planes through their corners (Boubekeur and
/// Alexa 2008, "Phong tessellation", whose value it is).
const ROUND: f32 = 0.75;
/// The most the round net stands off its flat triangles, over a side of
/// one.
const BULGE: f32 = 0.15;

/// Where a vertex is bound on the round surface through a net's points: what `cs_dress` in
/// `drape.wgsl` does for the cloth it draws.
fn rounded(points: &[[Vec3; 3]], b: &Bound) -> Vec3 {
    let (at, _) = surface(points, b);
    let mut bulge = Vec3::ZERO;
    for (&c, &w) in b.corners.iter().zip(&b.bary) {
        let [q, round, down] = points[c as usize];
        let face = round.cross(down).normalize_or_zero();
        bulge -= face * ((at - q).dot(face) * w);
    }
    let side = (points[b.corners[0] as usize][0] - points[b.corners[2] as usize][0]).length();
    at + (bulge * ROUND).clamp_length_max(BULGE * side)
}

/// Puts a bound vertex on its net. `skinned` is its place, normal and
/// tangent as the game skins it. The vertex goes where it rests in the
/// frame of the net's surface; what the skinning adds to that on the
/// target is added by how near the net still is to the target. Returns
/// the three, and how far the skinning is from the net's own carry.
fn carry(b: &Bound, net: &NetShape, skinned: [Vec3; 3]) -> Option<([Vec3; 3], f32)> {
    let (to, to_turn) = surface(&net.pos, b);
    let (from, from_turn) = surface(&net.target, b);
    if from_turn.determinant().abs() < 0.5 {
        return None;
    }
    // Where the net is folded flat its surface has no direction: the
    // vertex keeps the target's there, and is only moved along.
    let to_turn = if to_turn.determinant().abs() < 0.5 {
        from_turn
    } else {
        to_turn
    };
    let [p, n, t] = skinned;
    let [local, local_n, local_t] = b.local;
    // How far the game's skinning is from the net's own carry: nothing
    // of it is used, it is only told.
    let extra = p - (from + from_turn * local);
    // Cloth pressed on something lies flat on it: what the layers stand
    // off the net by, more than the innermost one, mostly goes.
    let (mut inner, mut pressed) = (0.0, 0.0);
    for (&c, &w) in b.corners.iter().zip(&b.bary) {
        inner += net.inner[c as usize] * w;
        pressed += net.pressed[c as usize] * w;
    }
    let mut local = local;
    local.z = inner + (local.z - inner) * (1.0 - FLATTEN * pressed);
    let moved = to + to_turn * local;
    let (cloth_n, cloth_t) = (to_turn * local_n, to_turn * local_t);
    Some((
        [
            p.lerp(moved, b.weight),
            n.lerp(cloth_n, b.weight).normalize_or_zero(),
            t.lerp(cloth_t, b.weight).normalize_or_zero(),
        ],
        extra.length(),
    ))
}

impl ClothDraw {
    pub(super) fn from_nets(nets: &[Net], bindings: &Arc<Vec<Binding>>, shells: &Arc<Vec<WorldShell>>) -> Self {
        ClothDraw {
            nets: nets.iter().map(Net::shape).collect(),
            bindings: bindings.clone(),
            shells: shells.clone(),
        }
    }

    /// Puts the vertices of renderer `ri` that are bound to a net on it:
    /// the mesh is skinned and pushed out on the CPU, and handed on as
    /// already in the world.
    pub fn dress(&self, ri: usize, d: &mut DrawMesh<'_>) {
        let Some(binding) = self.bindings.iter().find(|b| b.renderer == ri) else {
            return;
        };
        if binding.mesh != Arc::as_ptr(d.mesh) as *const u8 as usize
            || !matches!(d.skinning, Skinning::Bones { .. })
            || !binding
                .vertices
                .iter()
                .any(|b| self.nets.get(b.net as usize).is_some_and(|n| n.active))
        {
            return;
        }
        let push = d.push.take();
        let mut posed = d.posed();
        let mut extra: Vec<f32> = Vec::new();
        for b in &binding.vertices {
            let Some(net) = self.nets.get(b.net as usize).filter(|n| n.active) else {
                continue;
            };
            let vi = b.vertex as usize;
            let t = posed.tangents[vi];
            let skinned = [
                Vec3::from(posed.positions[vi]),
                Vec3::from(posed.normals[vi]),
                Vec3::new(t[0], t[1], t[2]),
            ];
            let Some(([p, n, tv], game)) = carry(b, net, skinned) else {
                continue;
            };
            extra.push(game);
            posed.positions[vi] = p.to_array();
            posed.normals[vi] = n.to_array();
            posed.tangents[vi] = [tv.x, tv.y, tv.z, t[3]];
        }
        // The vertices are kept out of the body itself, by their share
        // on the skirt's bones, and above the floor.
        if let Some(push) = &push {
            let floor_only = crate::scene::PushDraw {
                capsules: Vec::new(),
                floor: push.floor,
                skirt_slots: Vec::new(),
            };
            let vertex_gap = VERTEX_GAP;
            for (p, sv) in posed.positions.iter_mut().zip(&d.mesh.skin) {
                let share = push.share(sv.bones, sv.weights);
                if share <= 0.0 {
                    continue;
                }
                let from = Vec3::from(*p);
                let mut q = from;
                // Out of an arm or a hand towards the body, then out of
                // the body, which has the last word.
                for s in self.shells.iter().filter(|s| s.outside) {
                    if s.depth(q, vertex_gap) <= 0.0 {
                        continue;
                    }
                    let way = self
                        .shells
                        .iter()
                        .filter(|s| !s.outside)
                        .filter_map(|s| s.towards(q))
                        .min_by(|a, b| a.1.total_cmp(&b.1));
                    if let Some((way, _)) = way {
                        s.push_along(&mut q, vertex_gap, way);
                    }
                }
                for s in self.shells.iter().filter(|s| !s.outside) {
                    s.push_out(&mut q, vertex_gap);
                }
                *p = floor_only.apply(from.lerp(q, share), share).to_array();
            }
        }
        dress_posed(d, posed);
    }
}

/// Hands vertices already in the world to the renderer: one identity
/// matrix for all of them, and a culling box around them.
fn dress_posed(d: &mut DrawMesh<'_>, posed: crate::scene::Posed) {
    let (mut lo, mut hi) = (Vec3::splat(f32::MAX), Vec3::splat(f32::MIN));
    for p in &posed.positions {
        lo = lo.min(Vec3::from(*p));
        hi = hi.max(Vec3::from(*p));
    }
    if let Some(b) = &mut d.bounds {
        *b = [Vec3::from(b[0]).min(lo).to_array(), Vec3::from(b[1]).max(hi).to_array()];
    }
    d.base_positions = Cow::Owned(posed.positions);
    d.base_normals = Cow::Owned(posed.normals);
    d.base_tangents = Some(posed.tangents);
    d.skinning = Skinning::Rigid {
        matrix: Mat4::IDENTITY,
        normal: Mat4::IDENTITY,
    };
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::{Node, Trs};

    /// A scene of one node at the origin, and a net round the y axis that
    /// rides it: a cone from `top` wide at the waist to `hem` wide,
    /// `length` long.
    fn cone(cols: usize, rows: usize, top: f32, hem: f32, length: f32) -> (Scene, Net) {
        let mut scene = Scene::default();
        scene.nodes.push(Node {
            name: "waist".into(),
            parent: None,
            children: Vec::new(),
            local: Trs::default(),
            active: true,
        });
        let mut rest = Vec::new();
        for r in 0..rows {
            let f = r as f32 / (rows - 1) as f32;
            let radius = top + (hem - top) * f;
            for c in 0..cols {
                let a = c as f32 / cols as f32 * std::f32::consts::TAU;
                rest.push(Vec3::new(a.cos() * radius, 1.0 - f * length, a.sin() * radius));
            }
        }
        let mut reach = vec![0.0; cols * rows];
        for r in 1..rows {
            for c in 0..cols {
                reach[r * cols + c] = REACH * length * r as f32 / (rows - 1) as f32;
            }
        }
        let net = Net {
            cols,
            rows,
            span: 1,
            waist: 0,
            waist_before: Mat4::IDENTITY,
            reach,
            links: links(cols, rows),
            bends: bends(cols, rows, &[]),
            cells: triangles(cols, rows, None),
            link_colours: Arc::new(link_colours(&links(cols, rows), cols * rows)),
            bend_colours: Arc::new(bend_colours(&bends(cols, rows, &[]), cols * rows)),
            solver: None,
            chain_nodes: vec![0],
            pos: rest.clone(),
            vel: vec![Vec3::ZERO; rest.len()],
            target: rest.clone(),
            gap: vec![THICKNESS; rest.len()],
            gap_out: vec![THICKNESS; rest.len()],
            outward: outward(&rest, cols, rows),
            fixed: 1,
            open: Vec::new(),
            hold: vec![0.0; rest.len()],
            pressed: vec![0.0; rest.len()],
            shell_rest: Vec::new(),
            shell_before: Vec::new(),
            shell_was: Vec::new(),
            before: rest.clone(),
            rest_on_waist: rest.clone(),
            shape_on_waist: rest.clone(),
            full: rest.clone(),
            settling: false,
            rest,
            ready: false,
            active: false,
            nearby: Nearby::default(),
        };
        (scene, net)
    }

    fn run(scene: &Scene, net: &mut Net, bodies: &[WorldShell], floor: Option<(Vec3, Vec3)>, frames: u32) {
        for _ in 0..frames {
            net.step(scene, true, &[], bodies, floor, None, 1.0 / 60.0);
        }
    }

    /// A round limb from `a` to `b`.
    fn limb(a: Vec3, b: Vec3, radius: f32, outside: bool) -> WorldShell {
        let e1 = (b - a).any_orthonormal_vector();
        Shell {
            node: 0,
            a,
            b,
            e1,
            e2: (b - a).normalize().cross(e1),
            stations: 2,
            radii: vec![radius; 2 * super::super::shell::ANGLES].into(),
            caps: [true, true],
            outside,
        }
        .in_world(&Mat4::IDENTITY)
    }

    /// A tail that hangs on below the hem belongs to the cloth however
    /// long it is; what stands off to the side does not.
    #[test]
    fn a_tail_hangs_from_the_hem() {
        let (_, net) = cone(8, 5, 0.1, 0.1, 0.4);
        let cells = triangles(net.cols, net.rows, None);
        let off = |p: Vec3| {
            let (_, corners, bary) = nearest(p, &net.rest, &cells).unwrap();
            net.off(p, corners, bary)
        };
        assert!(off(Vec3::new(0.1, 0.3, 0.0)) < 1e-4);
        assert!((off(Vec3::new(0.25, 0.3, 0.0)) - 0.15).abs() < 1e-4);
        assert!((off(Vec3::new(0.25, 0.8, 0.0)) - 0.15).abs() < 1e-4);
    }

    #[test]
    fn a_hanging_net_stays_on_its_target() {
        let (scene, mut net) = cone(16, 8, 0.12, 0.16, 0.4);
        run(&scene, &mut net, &[], None, 120);
        for (p, t) in net.pos.iter().zip(&net.target) {
            assert!((*p - *t).length() < 0.03, "{p} is off {t}");
        }
    }

    #[test]
    fn a_settled_net_hangs_in_closer_and_keeps_its_cloth() {
        let (scene, mut net) = cone(16, 8, 0.12, 0.3, 0.4);
        net.settle(&scene, &[]);
        let (cols, rows) = (net.cols, net.rows);
        let radius = |points: &[Vec3], r: usize| {
            let row = &points[r * cols..(r + 1) * cols];
            row.iter().map(|p| Vec3::new(p.x, 0.0, p.z).length()).sum::<f32>() / cols as f32
        };
        // The fixed top stays, the hem comes in.
        assert!((radius(&net.shape_on_waist, 0) - 0.12).abs() < 1e-4);
        let hem = radius(&net.shape_on_waist, rows - 1);
        assert!(hem < 0.27, "the hem is still {hem} out");
        // The cloth is as long as it was.
        for c in 0..cols {
            for r in 1..rows {
                let (a, b) = (r * cols + c, (r - 1) * cols + c);
                let now = (net.shape_on_waist[a] - net.shape_on_waist[b]).length();
                let rest = (net.rest[a] - net.rest[b]).length();
                assert!((now - rest).abs() < rest * 0.1, "a link of {rest} is {now} long");
            }
        }
        // It then rests in that shape.
        run(&scene, &mut net, &[], None, 120);
        let after = radius(&net.pos, rows - 1);
        assert!((after - hem).abs() < 0.02, "the hem went from {hem} to {after}");
    }

    #[test]
    fn cloth_caught_between_a_limb_and_the_floor_stays_there() {
        // The skirt lies piled on the floor, and a limb comes to lie on
        // it, sunk into the floor.
        let (scene, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let floor = Some((Vec3::new(0.0, 0.75, 0.0), Vec3::Y));
        run(&scene, &mut net, &[], floor, 120);
        let before = net.pos.clone();
        let on_floor = |p: &Vec3| p.y < 0.75 + THICKNESS + 1e-3;
        let (i, at) = before
            .iter()
            .enumerate()
            .filter(|(_, p)| on_floor(p))
            .max_by(|a, b| a.1.z.total_cmp(&b.1.z))
            .expect("the hem lies on the floor");
        let lying = limb(Vec3::new(-0.5, 0.8, at.z), Vec3::new(0.5, 0.8, at.z), 0.09, false);
        run(&scene, &mut net, &[lying], floor, 60);
        assert!((net.pos[i] - *at).length() < 2e-3, "{at} crept to {}", net.pos[i]);
    }

    #[test]
    fn a_triangle_covers_the_cells_it_lies_in_and_goes_round_the_ring() {
        let cols = 8;
        let mut cells = vec![false; cols * 3];
        let on_net: std::collections::HashMap<u32, [f32; 2]> = [
            (0, [1.2, 0.2]),
            (1, [1.8, 0.3]),
            (2, [1.5, 0.9]),
            // Over the seam of the ring, in its last column and row.
            (3, [7.2, 2.2]),
            (4, [0.0, 2.5]),
            (5, [7.5, 2.9]),
        ]
        .into_iter()
        .collect();
        covered(&mut cells, cols, &[0, 1, 2, 3, 4, 5, 0, 1, 9], &on_net);
        let want: Vec<usize> = vec![1, 2 * cols + 7];
        let got: Vec<usize> = (0..cells.len()).filter(|&i| cells[i]).collect();
        assert_eq!(got, want);
    }

    #[test]
    fn a_net_with_no_cloth_on_one_side_is_two_edges_and_nothing_between() {
        let (scene, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let (cols, rows) = (net.cols, net.rows);
        // No cloth in columns 4 to 9 below the first row of cells.
        let mut cells = vec![true; cols * (rows - 1)];
        for r in 1..rows - 1 {
            for c in 4..10 {
                cells[r * cols + c] = false;
            }
        }
        let whole = net.links.len();
        net.cover(&cells);
        assert!(net.links.len() < whole);
        // Points 5 to 9 of the lower rows have none round them, and no
        // link is left to them; the edges at 4 and 10 are still cloth.
        let none = |i: usize| net.open[i] & OPEN_POINT != 0;
        for r in 2..rows {
            for c in 0..cols {
                assert_eq!(none(r * cols + c), (5..10).contains(&c), "column {c} row {r}");
            }
        }
        for &(a, b, _) in &net.links {
            assert!(!none(a as usize) && !none(b as usize) || (a as usize) < 2 * cols || (b as usize) < 2 * cols);
        }
        // The surface at an edge is told by its own side only.
        let f = frames(&net.rest, cols, rows, &net.open, net.span);
        let i = 4 * cols + 4;
        assert!((f[i][1] - (net.rest[i] - net.rest[i - 1]) * 2.0).length() < 1e-6);
        // A limb where there is no cloth moves nothing.
        run(&scene, &mut net, &[], None, 60);
        let free = net.pos.clone();
        let through = limb(Vec3::new(0.0, 0.7, 0.0), Vec3::new(-0.55, 0.7, 0.23), 0.03, false);
        net.reset();
        run(&scene, &mut net, &[through], None, 60);
        for (p, q) in net.pos.iter().zip(&free) {
            assert!((*p - *q).length() < 1e-3, "{q} moved to {p}");
        }
    }

    #[test]
    fn a_net_is_kept_off_the_floor_and_keeps_its_lengths() {
        // The floor is 15 cm above the hem.
        let (scene, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let floor = Some((Vec3::new(0.0, 0.75, 0.0), Vec3::Y));
        run(&scene, &mut net, &[], floor, 120);
        for p in &net.pos[net.cols..] {
            assert!(p.y >= 0.75 + THICKNESS - 1e-3, "{p} is under the floor");
        }
        for &(a, b, kind) in &net.links {
            if kind == DOWN || kind == ACROSS {
                let now = (net.pos[a as usize] - net.pos[b as usize]).length();
                let rest = (net.rest[a as usize] - net.rest[b as usize]).length();
                assert!(now < rest * 1.2, "a link of {rest} is {now} long");
            }
        }
    }

    #[test]
    fn a_limb_through_the_skirt_holds_it_out() {
        // A thigh sticks out level through the front of the skirt: the
        // net stays out of it.
        let (scene, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let thigh = limb(Vec3::new(0.0, 0.8, 0.0), Vec3::new(0.5, 0.8, 0.0), 0.07, false);
        run(&scene, &mut net, std::slice::from_ref(&thigh), None, 120);
        for p in net.pos.iter().skip(2 * net.cols) {
            assert!(thigh.depth(*p, 0.0) < 4e-3, "{p} is inside the thigh");
        }
        // The cloth over the thigh lies on it: it is pressed there, and
        // the hem at the back hangs free.
        assert!(net.pressed.iter().any(|&k| k > 0.5));
        assert!(net.pressed[net.cols * 7 + 8] < 0.5);
    }

    #[test]
    fn an_arm_in_the_wall_of_the_skirt_pushes_the_cloth_in() {
        // A forearm lies level in the front wall of the skirt, its line
        // a little outside the cloth: the cloth leaves it inwards.
        let (scene, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let radius_at = |y: f32| 0.12 + 0.08 * (1.0 - y) / 0.4;
        let arm = limb(
            Vec3::new(radius_at(0.8) - 0.01, 0.8, -0.2),
            Vec3::new(radius_at(0.8) - 0.01, 0.8, 0.2),
            0.03,
            true,
        );
        run(&scene, &mut net, std::slice::from_ref(&arm), None, 60);
        for (i, p) in net.pos.iter().enumerate().skip(2 * net.cols) {
            assert!(arm.depth(*p, 0.0) < 2e-3, "{p} is inside the arm");
            if (p.y - 0.8).abs() < 0.03 && p.z.abs() < 0.1 && p.x > 0.0 {
                assert!(p.x < radius_at(0.8) - 0.01, "point {i} at {p} went over the arm");
            }
        }
    }

    #[test]
    fn a_hand_on_a_lap_leaves_the_cloth_under_it() {
        // A thigh sticks out level through the front of the skirt and a
        // hand lies across it, half sunk into it: its line is under the
        // cloth that lies on the thigh. The cloth stays between the two
        // and does not come out on top of the hand.
        let (scene, mut net) = cone(32, 14, 0.12, 0.2, 0.4);
        let thigh = limb(Vec3::new(0.0, 0.8, 0.0), Vec3::new(0.5, 0.8, 0.0), 0.07, false);
        let hand = limb(Vec3::new(0.15, 0.87, -0.1), Vec3::new(0.15, 0.87, 0.1), 0.03, true);
        run(&scene, &mut net, &[thigh, hand], None, 120);
        let mut under = 0;
        for p in net.pos.iter().skip(2 * net.cols) {
            if (p.x - 0.15).abs() < 0.025 && p.z.abs() < 0.08 && p.y > 0.8 {
                assert!(p.y < 0.89, "{p} lies on the hand");
                under += 1;
            }
        }
        assert!(under > 0, "no cloth under the hand");
    }

    /// What `own_pass` needs of a net whose every point is free.
    fn own_of<'a>(net: &'a Net, light: &'a [f32], out: &'a [bool]) -> Own<'a> {
        Own {
            cols: net.cols,
            cells: &net.cells,
            gap: &net.gap,
            gap_out: &net.gap_out,
            outward: net.outward,
            light,
            out,
            cells_stay: false,
        }
    }

    /// A point of the far side of a cone and the middle of a cell of its
    /// near side with the way the cell faces.
    fn far_point_and_cell(net: &Net) -> (usize, Vec3, Vec3) {
        let i = 4 * net.cols + 8;
        let [a, b, c] = net.cells[2 * (4 * net.cols)].map(|k| net.pos[k as usize]);
        (i, (a + b + c) / 3.0, (b - a).cross(c - a).normalize())
    }

    #[test]
    fn a_point_that_went_through_the_cloth_within_a_step_is_put_back() {
        let (_, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let (i, middle, n) = far_point_and_cell(&net);
        let (light, out) = (vec![1.0; net.pos.len()], vec![false; net.pos.len()]);
        // It began 5 mm in front of the cell and is now 5 mm behind it.
        let mut old = net.pos.clone();
        old[i] = middle + n * 0.005;
        net.pos[i] = middle - n * 0.005;
        let mut pos = net.pos.clone();
        own_pass(&own_of(&net, &light, &out), &old, &mut pos);
        let [a, b, c] = net.cells[2 * (4 * net.cols)].map(|k| pos[k as usize]);
        let off = (pos[i] - a).dot((b - a).cross(c - a).normalize());
        assert!((off - 2.0 * THICKNESS).abs() < 1e-3, "it is {off} in front of the cell");
    }

    #[test]
    fn a_point_too_near_the_cloth_is_moved_off_it_on_its_own_side() {
        let (_, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let (i, middle, n) = far_point_and_cell(&net);
        let (light, out) = (vec![1.0; net.pos.len()], vec![false; net.pos.len()]);
        net.pos[i] = middle - n * 0.004;
        let mut pos = net.pos.clone();
        own_pass(&own_of(&net, &light, &out), &net.pos, &mut pos);
        let [a, b, c] = net.cells[2 * (4 * net.cols)].map(|k| pos[k as usize]);
        let off = (pos[i] - a).dot((b - a).cross(c - a).normalize());
        assert!((off + 2.0 * THICKNESS).abs() < 1e-3, "it is {off} in front of the cell");
        // A cell that cannot move leaves all of the way to the point.
        let mut light = vec![1.0; net.pos.len()];
        for k in net.cells[2 * (4 * net.cols)] {
            light[k as usize] = 0.0;
        }
        let mut pos = net.pos.clone();
        own_pass(&own_of(&net, &light, &out), &net.pos, &mut pos);
        assert!((pos[i] - (middle - n * 2.0 * THICKNESS)).length() < 1e-3);
    }

    #[test]
    fn a_fold_of_one_piece_of_cloth_is_left_to_its_lengths_and_bends() {
        // A point brought right onto a cell two links away, as in a
        // tight fold: nothing moves.
        let (_, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let [a, b, c] = net.cells[2 * (4 * net.cols)].map(|k| net.pos[k as usize]);
        let i = 4 * net.cols + 3;
        net.pos[i] = (a + b + c) / 3.0 + Vec3::splat(0.001);
        let (light, out) = (vec![1.0; net.pos.len()], vec![false; net.pos.len()]);
        let mut pos = net.pos.clone();
        own_pass(&own_of(&net, &light, &out), &net.pos, &mut pos);
        assert_eq!(pos, net.pos);
    }

    #[test]
    fn a_grid_puts_its_points_the_spacing_apart() {
        // 47 cm long, chains 17 cm apart at the hem, points 4.3 cm apart.
        assert_eq!(grid(0.47, 0.17, 0.043), (3, 12));
        // Half the spacing: twice the cells.
        assert_eq!(grid(0.47, 0.17, 0.0215), (7, 23));
        // Never fewer than the least, never more than the most.
        assert_eq!(grid(0.05, 0.01, 0.043), (0, ROWS.0));
        assert_eq!(grid(5.0, 5.0, 0.01), (BETWEEN, ROWS.1));
    }

    #[test]
    fn cloth_past_a_chains_end_is_measured_along_the_chain() {
        let (end, on) = (Vec3::new(0.0, 0.5, 0.2), Vec3::new(0.0, -0.8, 0.6));
        assert!((past_one(end + on * 0.1 + Vec3::X * 0.3, end, on) - 0.1).abs() < 1e-6);
        assert_eq!(past_one(end - on * 0.1, end, on), 0.0);
    }

    #[test]
    fn a_moving_body_is_part_of_the_way_there_within_a_step() {
        let (from, to) = ([Mat4::IDENTITY], [Mat4::from_translation(Vec3::X)]);
        let body = Body::Moving {
            shells: &[],
            from: &from,
            to: &to,
        };
        let places = body.places(0.25).expect("it moves");
        assert!((places[0].w_axis.x - 0.25).abs() < 1e-6);
        assert!(Body::Still(&[]).places(0.25).is_none());
    }

    #[test]
    fn cloth_on_a_limb_goes_along_with_it() {
        // A thigh sticks out level through the front of the skirt and
        // the cloth has come to rest on it. It then slides along its own
        // length by 2 cm over one frame: the cloth pressed on it goes
        // most of that way with it, where friction in the world's space
        // would have held it back.
        let (scene, mut net) = cone(16, 8, 0.12, 0.2, 0.4);
        let thigh = limb(Vec3::new(0.0, 0.8, 0.0), Vec3::new(0.5, 0.8, 0.0), 0.07, false);
        run(&scene, &mut net, std::slice::from_ref(&thigh), None, 120);
        let (i, at) = net
            .pos
            .iter()
            .copied()
            .enumerate()
            .filter(|&(i, _)| net.pressed[i] > 0.5)
            .max_by(|a, b| a.1.y.total_cmp(&b.1.y))
            .expect("cloth lies on the thigh");
        let shell = Shell {
            node: 0,
            a: Vec3::new(0.0, 0.8, 0.0),
            b: Vec3::new(0.5, 0.8, 0.0),
            e1: Vec3::Y,
            e2: Vec3::Z,
            stations: 2,
            radii: vec![0.07; 2 * crate::physics::shell::ANGLES].into(),
            caps: [true, true],
            outside: false,
        };
        let (from, to) = ([Mat4::IDENTITY], [Mat4::from_translation(Vec3::X * 0.02)]);
        let body = Body::Moving {
            shells: std::slice::from_ref(&shell),
            from: &from,
            to: &to,
        };
        net.advance(&body, &Mat4::IDENTITY, None, None, true, 1.0 / 60.0);
        let went = net.pos[i].x - at.x;
        assert!(went > 0.01, "the cloth went {went} of 0.02 with the thigh");
    }

    #[test]
    fn a_ring_cut_open_has_no_bend_across_the_cut() {
        // No cloth from column 1 to column 2, in every row.
        let (cols, rows) = (6, 4);
        let mut open = vec![0u8; cols * rows];
        for r in 0..rows {
            open[r * cols + 1] = OPEN_ROUND;
        }
        let b = bends(cols, rows, &open);
        // Columns 1 and 2 have a neighbour on one side only.
        assert!(!b
            .iter()
            .any(|b| b.round && (b.at as usize % cols == 1 || b.at as usize % cols == 2)));
        // Their bends down the skirt are measured round that one side.
        let down = b
            .iter()
            .find(|b| !b.round && b.at as usize == cols + 1)
            .expect("a bend");
        assert_eq!(down.axis, [cols as u32, cols as u32 + 1]);
        let down = b
            .iter()
            .find(|b| !b.round && b.at as usize == cols + 2)
            .expect("a bend");
        assert_eq!(down.axis, [cols as u32 + 2, cols as u32 + 3]);
    }

    #[test]
    fn directions_are_not_taken_from_points_without_cloth() {
        // The last row and column 5 have no cloth: they stay with the
        // waist, and a hem that took its direction from them stuck out.
        let (cols, rows) = (8, 6);
        let mut open = vec![0u8; cols * rows];
        for (i, o) in open.iter_mut().enumerate() {
            let (c, r) = (i % cols, i / cols);
            if r + 1 == rows || c == 5 {
                *o = OPEN_ROUND | OPEN_POINT;
            }
            if c == 4 {
                *o |= OPEN_ROUND;
            }
        }
        for i in (0..cols * rows).filter(|&i| open[i] & OPEN_POINT == 0) {
            let (round, down, _) = beside(i, cols, rows, &open, 2);
            for j in round.into_iter().chain(down) {
                assert!(open[j] & OPEN_POINT == 0, "{i} from {j}");
            }
            assert!(down[0] < down[1], "{i}: {down:?}");
        }
        // The last row with cloth is the hem, and takes twice as many
        // rows up.
        let hem = (rows - 2) * cols;
        assert_eq!(beside(hem, cols, rows, &open, 2).1, [0, hem]);
        // A vertex past the last cloth is on the nearest that is there.
        let points: Vec<Vec3> = (0..cols * rows)
            .map(|i| Vec3::new((i % cols) as f32, -((i / cols) as f32), 0.0))
            .collect();
        let (far, corners, bary) =
            nearest(Vec3::new(2.0, -4.5, 0.0), &points, &triangles(cols, 5, None)).expect("cloth");
        assert!((far - 0.5).abs() < 1e-6 && corners.iter().all(|&c| (c as usize) < 5 * cols));
        assert!((bary.iter().sum::<f32>() - 1.0).abs() < 1e-6);
    }

    #[test]
    fn the_way_between_two_places_turns_the_short_way() {
        let from = Mat4::from_translation(Vec3::X);
        let to = Mat4::from_rotation_translation(Quat::from_rotation_z(1.0), Vec3::new(3.0, 0.0, 0.0));
        let half = between(&from, &to, 0.5);
        let (_, turn, place) = half.to_scale_rotation_translation();
        assert!((place - Vec3::new(2.0, 0.0, 0.0)).length() < 1e-5);
        assert!(turn.angle_between(Quat::from_rotation_z(0.5)) < 1e-4);
    }

    /// Bones of a body made narrower than deep, bent, are skewed: they
    /// go from place to place without a jump at either end.
    #[test]
    fn a_skewed_bone_goes_its_way_without_a_jump() {
        let skew = |turned: f32| {
            Mat4::from_scale(Vec3::new(0.8, 1.1, 1.3))
                * Mat4::from_rotation_x(turned)
                * Mat4::from_scale(Vec3::new(1.2, 0.9, 1.0))
        };
        let (from, to) = (skew(0.60), skew(0.61));
        assert!(between(&from, &to, 0.0).abs_diff_eq(from, 1e-5));
        assert!(between(&from, &to, 1.0).abs_diff_eq(to, 1e-5));
        let far = |a: &Mat4, b: &Mat4| (a.transform_point3(Vec3::ONE) - b.transform_point3(Vec3::ONE)).length();
        let whole = far(&from, &to);
        for k in 0..8 {
            let at = |k: i32| between(&from, &to, k as f32 / 8.0);
            let step = far(&at(k), &at(k + 1));
            assert!((step - whole / 8.0).abs() < whole * 0.01, "{step} of {whole}");
        }
    }

    #[test]
    fn a_cone_round_the_y_axis_knows_which_way_is_out() {
        let (_, net) = cone(16, 8, 0.12, 0.2, 0.4);
        let (cols, rows, out) = (net.cols, net.rows, net.outward);
        for i in [cols * 3, cols * 3 + 5] {
            let (c, r) = (i % cols, i / cols);
            let round = net.rest[r * cols + (c + 1) % cols] - net.rest[r * cols + (c + cols - 1) % cols];
            let down = net.rest[(r + 1).min(rows - 1) * cols + c] - net.rest[(r - 1) * cols + c];
            let n = round.cross(down).normalize() * out;
            assert!(n.dot(Vec3::new(net.rest[i].x, 0.0, net.rest[i].z)) > 0.0);
        }
    }

    /// A flat net of one cell row, and a vertex bound a little off it.
    fn patch() -> (NetShape, Bound) {
        let points = [
            Vec3::new(0.0, 0.0, 0.0),
            Vec3::new(1.0, 0.0, 0.0),
            Vec3::new(2.0, 0.0, 0.0),
            Vec3::new(0.0, -1.0, 0.0),
            Vec3::new(1.0, -1.0, 0.0),
            Vec3::new(2.0, -1.0, 0.0),
        ];
        let shape = NetShape {
            active: true,
            pos: frames(&points, 3, 2, &[], 1),
            target: frames(&points, 3, 2, &[], 1),
            inner: vec![0.0; 6],
            pressed: vec![0.0; 6],
        };
        let mut bound = Bound {
            vertex: 0,
            net: 0,
            corners: [0, 1, 4],
            bary: [0.25, 0.25, 0.5],
            weight: 1.0,
            local: [Vec3::ZERO; 3],
        };
        let (at, turn) = surface(&shape.target, &bound);
        let back = turn.transpose();
        let rest = at + turn.z_axis * 0.02;
        bound.local = [back * (rest - at), back * turn.z_axis, back * turn.x_axis];
        (shape, bound)
    }

    #[test]
    fn drawn_cloth_loses_its_ripples_and_keeps_its_folds() {
        // A tube 15 cm across its middle with folds 12 cells wide, and
        // ripples from one point to the next on top.
        let (cols, rows) = (48, 12);
        let tube = |ripple: f32| -> Vec<Vec3> {
            (0..cols * rows)
                .map(|i| {
                    let (c, r) = (i % cols, i / cols);
                    let turn = c as f32 / cols as f32 * std::f32::consts::TAU;
                    let sign = if (c + r) % 2 == 0 { 1.0 } else { -1.0 };
                    let out = 0.15 + 0.01 * (4.0 * turn).cos() + ripple * sign;
                    Vec3::new(out * turn.cos(), r as f32 * -0.02, out * turn.sin())
                })
                .collect()
        };
        let smooth = tube(0.0);
        let drawn = eased(&tube(0.002), cols, rows, &[]);
        for (i, (a, b)) in drawn.iter().zip(&smooth).enumerate() {
            assert!((*a - *b).length() < 0.0002, "point {i} is {} off", (*a - *b).length());
        }
    }

    #[test]
    fn a_vertex_takes_its_rest_place_on_the_net_whatever_the_game_skins() {
        let (shape, bound) = patch();
        // The game's skinning, by the skirt's chains, puts the vertex
        // somewhere else than it rests on the net: the net wins.
        let (rest, rest_turn) = surface(&shape.target, &bound);
        let skinned = [Vec3::new(0.8, -0.4, 0.07), Vec3::Z, Vec3::X];
        let ([p, _, _], extra) = carry(&bound, &shape, skinned).expect("a frame");
        assert!((p - (rest + rest_turn.z_axis * 0.02)).length() < 1e-5, "{p}");
        assert!(extra > 0.01);
    }

    #[test]
    fn a_net_far_from_its_target_carries_the_vertex_as_it_rests_on_the_net() {
        let (mut shape, bound) = patch();
        // The net is moved and turned a quarter round x.
        let turn = Mat3::from_rotation_x(std::f32::consts::FRAC_PI_2);
        let moved: Vec<Vec3> = shape
            .target
            .iter()
            .map(|f| turn * f[0] + Vec3::new(0.0, 0.0, 1.0))
            .collect();
        shape.pos = frames(&moved, 3, 2, &[], 1);
        let (rest, rest_turn) = surface(&shape.target, &bound);
        let rest = rest + rest_turn.z_axis * 0.02;
        let skinned = [Vec3::new(0.8, -0.4, 0.3), Vec3::Z, Vec3::X];
        let ([p, n, _], _) = carry(&bound, &shape, skinned).expect("a frame");
        let want = turn * rest + Vec3::new(0.0, 0.0, 1.0);
        assert!((p - want).length() < 1e-5, "{p} is not {want}");
        assert!((n - turn * Vec3::Z).length().min((n + turn * Vec3::Z).length()) < 1e-5);
    }

    #[test]
    fn a_layer_on_a_net_pressed_on_something_lies_nearly_flat_on_it() {
        let (mut shape, bound) = patch();
        let moved: Vec<Vec3> = shape.target.iter().map(|f| f[0] + Vec3::new(0.0, 0.0, 1.0)).collect();
        shape.pos = frames(&moved, 3, 2, &[], 1);
        shape.pressed = vec![1.0; 6];
        let (rest, rest_turn) = surface(&shape.target, &bound);
        // The vertex rests 2 cm off the net; pressed, a fifth of that.
        let skinned = [rest + rest_turn.z_axis * 0.02, Vec3::Z, Vec3::X];
        let ([p, _, _], _) = carry(&bound, &shape, skinned).expect("a frame");
        let want = rest + Vec3::new(0.0, 0.0, 1.0) + rest_turn.z_axis * 0.02 * (1.0 - FLATTEN);
        assert!((p - want).length() < 1e-5, "{p} is not {want}");
    }

    #[test]
    fn the_hem_tucked_under_by_one_cell_keeps_its_side_up() {
        // Three rows; the last row is folded back under the second.
        let mut points = Vec::new();
        for y in [0.0, -1.0, -0.7] {
            for x in [0.0, 1.0, 2.0] {
                points.push(Vec3::new(x, y, 0.0));
            }
        }
        let f = frames(&points, 3, 3, &[], 1);
        assert!(f[7][2].y < 0.0, "the hem's way down is {}", f[7][2]);
    }

    /// A strip of cloth `length` long held out level by one end, made
    /// of points `spacing` apart, left to droop: how far its free end
    /// comes down. Three columns, so that the bends have a line to be
    /// measured round.
    fn droop(length: f32, spacing: f32, bending: f32) -> f32 {
        let rows = (length / spacing).round() as usize + 2;
        let cols = 3;
        let mut pos: Vec<Vec3> = (0..rows * cols)
            .map(|i| Vec3::new((i / cols) as f32 * spacing, 1.0, (i % cols) as f32 * spacing))
            .collect();
        let rest = pos.clone();
        // The ring's bends, less those round it: the strip is flat.
        let bends: Vec<Bend> = bends(cols, rows, &[]).into_iter().filter(|b| !b.round).collect();
        let bend_rest: Vec<Option<BendRest>> = bends
            .iter()
            .map(|_| {
                Some(BendRest {
                    angle: 0.0,
                    compliance: spacing * spacing / (9.81 * bending.powi(3)),
                    most: 3.0,
                })
            })
            .collect();
        let links = links(cols, rows);
        let lengths: Vec<f32> = links
            .iter()
            .map(|&(a, b, _)| (rest[a as usize] - rest[b as usize]).length())
            .collect();
        let kinds = [(0.0, 0.0, 1.0); 3];
        let light: Vec<f32> = (0..rows * cols).map(|i| if i < 2 * cols { 0.0 } else { 1.0 }).collect();
        let mut vel = vec![Vec3::ZERO; pos.len()];
        let h = 1.0 / 480.0;
        for _ in 0..480 * 6 {
            let old = pos.clone();
            for i in 2 * cols..pos.len() {
                vel[i] = (vel[i] + GRAVITY * h) * (-3.0 * h).exp();
                pos[i] += vel[i] * h;
            }
            let all = |n: usize| (0..n as u32).collect::<Vec<u32>>();
            lengths_pass(&links, &all(links.len()), &lengths, &kinds, &light, &mut pos, h);
            bends_pass(&bends, &all(bends.len()), &bend_rest, &light, &mut pos, h);
            for i in 0..pos.len() {
                vel[i] = (pos[i] - old[i]) / h;
            }
        }
        rest[pos.len() - 2].y - pos[pos.len() - 2].y
    }

    #[test]
    fn a_strip_held_out_droops_by_its_bending_length_at_any_spacing() {
        // A beam whose weight bends it a little: the end comes down by
        // its length to the fourth over eight times the bending length
        // cubed. Here 6 cm of cloth with a bending length of 6 cm. A
        // strip of few points is heavier at its end and bends in full at
        // the point it is held by, so it droops more than that, by about
        // the same at 2 cm and at 1 cm.
        let theory = 0.06f32.powi(4) / (8.0 * 0.06f32.powi(3));
        let (coarse, fine) = (droop(0.06, 0.02, 0.06), droop(0.06, 0.01, 0.06));
        assert!(coarse > theory && coarse < theory * 2.5, "{coarse} for {theory}");
        assert!((fine - coarse).abs() < coarse * 0.15, "{fine} for {coarse}");
        // Limp cloth hangs straight down from where it is held.
        let limp = droop(0.2, 0.02, 0.02);
        assert!(limp > 0.15, "{limp}");
    }

    #[test]
    fn links_join_each_point_to_its_neighbours_round_the_ring() {
        let l = links(4, 3);
        assert!(l.contains(&(3, 0, ACROSS)));
        assert!(l.contains(&(0, 4, DOWN)));
        assert!(!l.iter().any(|&(a, b, _)| a == b));
        // Per column: 2 down, 3 across, 4 diagonals.
        assert_eq!(l.len(), 4 * (2 + 3 + 4));
        // One bend down per column, at the middle row, and one round
        // per point.
        let b = bends(4, 3, &[]);
        assert_eq!(b.len(), 4 + 12);
        assert!(b.contains(&Bend {
            ends: [0, 8],
            at: 4,
            axis: [7, 5],
            round: false
        }));
    }
}
