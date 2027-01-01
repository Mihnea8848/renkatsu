// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! Finer copies of the skirts' meshes, for Advanced Skirt Physics on the
//! GPU to draw. A long dress in the game has a corner every 5 to 10 cm,
//! coarser than its cloth, so none of the cloth's folds would show. The
//! new corners are put on the round shape the mesh is shaded as, not on
//! its flat faces.

use glam::{Vec3, Vec4};
use rk_unityfs::objects::{BlendShapeVertex, BoneWeight, Mesh};
use std::collections::HashMap;

/// Edges with both ends on cloth that are longer than this are halved, in
/// metres where the cloth was made. Cloth folds nearly flat, a few
/// millimetres from one side to the other, and a mesh with corners 12 mm
/// apart ran along such a fold in teeth.
pub(super) const LONGEST: f32 = 0.006;
/// What an edge's length down the skirt counts for: folds run that way,
/// so less is enough.
const DOWN: f32 = 0.4;
/// A mesh is not split any further once it has this many vertices.
const MOST: usize = 60_000;

/// The most a halved edge is rounded by, over its length: an arc of 45
/// degrees.
const ROUNDEST: f32 = 0.1;
/// The cosine of how far apart the directions of vertices at one place
/// may be for the surface to be round there, not creased.
const CREASE: f32 = 0.85;

/// How a vertex rests: its place, normal and tangent.
pub(super) type Rest = [Vec3; 3];
/// A new vertex: the two it is halfway between and how it rests.
pub(super) type Made = ([u32; 2], Rest);

/// The mesh with every edge halved, again and again, that has both ends
/// on cloth and is longer than `longest`; `rest` is how each vertex
/// rests and `cloth` whether it is on cloth. Also how each new one rests
/// and the two it is halfway between, which come before it. `None` when
/// nothing is split.
///
/// Whether an edge is halved and where its middle goes depends on its two
/// ends alone, so the faces on both sides of it agree, across seams too,
/// where a mesh has every vertex twice: no gap opens. With one end on
/// cloth being enough, a face with an edge off it would be halved
/// without end.
pub(super) fn split(mesh: &Mesh, rest: &[Rest], cloth: &[bool], longest: f32) -> Option<(Mesh, Vec<Made>)> {
    let mut out = mesh.clone();
    let mut rest = rest.to_vec();
    let mut cloth = cloth.to_vec();
    // Which way the surface faces at each vertex, as it rests and in the
    // mesh; nothing at a crease.
    let mut faces = round(rest.iter().map(|r| (r[0], r[1])));
    let mut own = if mesh.normals.len() == mesh.positions.len() {
        let all = mesh.positions.iter().zip(&mesh.normals);
        round(all.map(|(p, n)| (Vec3::from(*p), Vec3::from(*n).normalize_or_zero())))
    } else {
        vec![Vec3::ZERO; mesh.positions.len()]
    };
    let mut made: Vec<Made> = Vec::new();
    loop {
        let mut middles: HashMap<[u32; 2], u32> = HashMap::new();
        let mut indices = Vec::with_capacity(out.indices.len() * 2);
        let first = rest.len();
        let at = |v: u32| rest[v as usize][0];
        let mut submeshes = out.submeshes.clone();
        for sub in &mut submeshes {
            let from = sub.first_index as usize;
            let part = &out.indices[from..from + sub.index_count as usize];
            sub.first_index = indices.len() as u32;
            if sub.topology != 0 {
                indices.extend_from_slice(part);
                continue;
            }
            for tri in part.chunks_exact(3) {
                let t = [tri[0], tri[1], tri[2]];
                let middle = [0, 1, 2].map(|k| {
                    let (a, b) = (t[k], t[(k + 1) % 3]);
                    let whole = !(cloth[a as usize] && cloth[b as usize]) || length(at(a), at(b)) <= longest;
                    if whole {
                        return None;
                    }
                    let next = (first + middles.len()) as u32;
                    Some(*middles.entry([a.min(b), a.max(b)]).or_insert(next))
                });
                push(&mut indices, t, middle, t.map(at));
            }
            sub.index_count = indices.len() as u32 - sub.first_index;
        }
        if middles.is_empty() || first + middles.len() > MOST {
            break;
        }
        let mut new = vec![[0u32; 2]; middles.len()];
        for (edge, i) in middles {
            new[i as usize - first] = edge;
        }
        let mut places = Vec::with_capacity(new.len());
        for &[a, b] in &new {
            let (i, j) = (a as usize, b as usize);
            let (p, q) = (rest[i], rest[j]);
            let half: Rest = [
                between(p[0], q[0], faces[i], faces[j]),
                ((p[1] + q[1]) / 2.0).normalize_or(p[1]),
                ((p[2] + q[2]) / 2.0).normalize_or(p[2]),
            ];
            let of = |v: usize| Vec3::from(out.positions[v]);
            places.push(between(of(i), of(j), own[i], own[j]));
            let halfway = |of: &[Vec3]| {
                // Opposite ways are the two sides of one sheet.
                let other = if of[i].dot(of[j]) < 0.0 { -of[j] } else { of[j] };
                if of[i] == Vec3::ZERO || other == Vec3::ZERO {
                    of[i] + other
                } else {
                    (of[i] + other).normalize_or_zero()
                }
            };
            let (face, in_mesh) = (halfway(&faces), halfway(&own));
            faces.push(face);
            own.push(in_mesh);
            rest.push(half);
            cloth.push(true);
            made.push(([a, b], half));
        }
        grow(&mut out, &new, &places);
        out.indices = indices;
        out.submeshes = submeshes;
    }
    (!made.is_empty()).then_some((out, made))
}

/// How long an edge counts as.
fn length(a: Vec3, b: Vec3) -> f32 {
    ((b - a) * Vec3::new(1.0, DOWN, 1.0)).length()
}

/// Which way the surface faces at each vertex, from all that are at the
/// same place; nothing where they disagree, at a crease.
fn round(all: impl Iterator<Item = (Vec3, Vec3)> + Clone) -> Vec<Vec3> {
    let key = |p: Vec3| (p * 1e5).round().as_ivec3().to_array();
    let mut at: HashMap<[i32; 3], (Vec3, Vec3, bool)> = HashMap::new();
    for (p, n) in all.clone() {
        let (sum, first, creased) = at.entry(key(p)).or_insert((Vec3::ZERO, n, false));
        // The inside of a garment is the outside again, facing the other
        // way.
        let same = first.dot(n);
        *creased |= same.abs() < CREASE;
        *sum += if same < 0.0 { -n } else { n };
    }
    all.map(|(p, _)| match at[&key(p)] {
        (_, _, true) => Vec3::ZERO,
        (sum, ..) => sum.normalize_or_zero(),
    })
    .collect()
}

/// The middle of the edge between `a` and `b` on a surface that faces
/// `n` and `m` there: of the cubic that leaves both ends along the
/// surface (Vlachos and others 2001, "Curved PN triangles").
fn between(a: Vec3, b: Vec3, n: Vec3, m: Vec3) -> Vec3 {
    let edge = b - a;
    let out = (m * edge.dot(m) - n * edge.dot(n)) / 8.0;
    (a + b) / 2.0 + out.clamp_length_max(edge.length() * ROUNDEST)
}

/// The faces a triangle `t` is cut into, `middle` being the vertex halfway
/// along each of its sides that is halved.
fn push(out: &mut Vec<u32>, t: [u32; 3], middle: [Option<u32>; 3], at: [Vec3; 3]) {
    match middle.iter().flatten().count() {
        0 => out.extend(t),
        1 => {
            let k = middle.iter().position(Option::is_some).unwrap_or(0);
            let (a, b, c) = (t[k], t[(k + 1) % 3], t[(k + 2) % 3]);
            let m = middle[k].unwrap_or(a);
            out.extend([a, m, c, m, b, c]);
        }
        2 => {
            // `b` is the corner between the two halved sides; what is
            // left without it is cut the shorter way.
            let whole = middle.iter().position(Option::is_none).unwrap_or(0);
            let [i, j, k] = [(whole + 1) % 3, (whole + 2) % 3, whole];
            let (a, b, c) = (t[i], t[j], t[k]);
            let (m, n) = (middle[i].unwrap_or(a), middle[j].unwrap_or(b));
            out.extend([m, b, n]);
            let to_n = (at[i] - (at[j] + at[k]) / 2.0).length_squared();
            let to_m = (at[k] - (at[i] + at[j]) / 2.0).length_squared();
            if to_n <= to_m {
                out.extend([a, m, n, a, n, c]);
            } else {
                out.extend([a, m, c, m, n, c]);
            }
        }
        _ => {
            let [m, n, o] = middle.map(|v| v.unwrap_or_default());
            out.extend([t[0], m, o, m, t[1], n, o, n, t[2], m, n, o]);
        }
    }
}

/// Adds a vertex between each two of `new`, at `places`, to everything a
/// mesh has per vertex.
fn grow(mesh: &mut Mesh, new: &[[u32; 2]], places: &[Vec3]) {
    let count = mesh.positions.len();
    for (&[a, b], place) in new.iter().zip(places) {
        let (a, b) = (a as usize, b as usize);
        let half = |of: &Vec<[f32; 3]>| ((Vec3::from(of[a]) + Vec3::from(of[b])) / 2.0).to_array();
        if mesh.normals.len() >= count {
            // As long as the two it is between, for the shading to be even.
            let long = (Vec3::from(mesh.normals[a]).length() + Vec3::from(mesh.normals[b]).length()) / 2.0;
            let normal = Vec3::from(half(&mesh.normals)).normalize_or(Vec3::from(mesh.normals[a]));
            mesh.normals.push((normal * long).to_array());
        }
        if mesh.tangents.len() >= count {
            let (s, t) = (Vec4::from(mesh.tangents[a]), Vec4::from(mesh.tangents[b]));
            let way = (s + t).truncate().normalize_or(s.truncate());
            mesh.tangents.push(way.extend(s.w).to_array());
        }
        if mesh.colors.len() >= count {
            let color = (Vec4::from(mesh.colors[a]) + Vec4::from(mesh.colors[b])) / 2.0;
            mesh.colors.push(color.to_array());
        }
        for uv in &mut mesh.uv {
            if uv.len() >= count {
                uv.push([0, 1].map(|k| (uv[a][k] + uv[b][k]) / 2.0));
            }
        }
        if mesh.skin.len() >= count {
            let skin = blend(&mesh.skin[a], &mesh.skin[b]);
            mesh.skin.push(skin);
        }
        mesh.positions.push(place.to_array());
    }
    for shape in &mut mesh.blend_shapes {
        let moved: HashMap<u32, (Vec3, Vec3)> = shape
            .vertices
            .iter()
            .map(|v| (v.index, (Vec3::from(v.position), Vec3::from(v.normal))))
            .collect();
        for (i, [a, b]) in new.iter().enumerate() {
            let (a, b) = (moved.get(a), moved.get(b));
            if a.is_none() && b.is_none() {
                continue;
            }
            let ((p, n), (q, o)) = (a.copied().unwrap_or_default(), b.copied().unwrap_or_default());
            shape.vertices.push(BlendShapeVertex {
                index: (count + i) as u32,
                position: ((p + q) / 2.0).to_array(),
                normal: ((n + o) / 2.0).to_array(),
            });
        }
    }
}

/// The bones halfway between two vertices: the four that weigh most.
fn blend(a: &BoneWeight, b: &BoneWeight) -> BoneWeight {
    let mut all: Vec<(u32, f32)> = Vec::with_capacity(8);
    for s in [a, b] {
        for (&bone, &w) in s.bones.iter().zip(&s.weights).filter(|(_, &w)| w > 0.0) {
            match all.iter_mut().find(|(b, _)| *b == bone) {
                Some((_, sum)) => *sum += w / 2.0,
                None => all.push((bone, w / 2.0)),
            }
        }
    }
    let whole: f32 = all.iter().map(|(_, w)| w).sum();
    all.sort_by(|x, y| y.1.total_cmp(&x.1).then(x.0.cmp(&y.0)));
    all.truncate(4);
    let kept: f32 = all.iter().map(|(_, w)| w).sum();
    let mut out = BoneWeight {
        weights: [0.0; 4],
        bones: [0; 4],
    };
    for (k, (bone, w)) in all.into_iter().enumerate() {
        out.bones[k] = bone;
        out.weights[k] = w * whole / kept;
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use rk_unityfs::objects::{BlendShape, SubMesh};

    /// A strip of cloth 10 cm by 4 cm whose two squares meet at a seam:
    /// the middle's vertices are there twice.
    fn strip() -> (Mesh, Vec<Rest>) {
        let x = [0.0, 0.05, 0.05, 0.1];
        let positions: Vec<[f32; 3]> = x.iter().flat_map(|&x| [[x, 0.0, 0.0], [x, 0.04, 0.0]]).collect();
        let at = positions.iter().map(|p| [Vec3::from(*p), Vec3::Z, Vec3::X]).collect();
        let n = positions.len();
        let mesh = Mesh {
            uv: [
                positions.iter().map(|p| [p[0] * 10.0, p[1]]).collect(),
                Vec::new(),
                Vec::new(),
                Vec::new(),
            ],
            normals: vec![[0.0, 0.0, 1.0]; n],
            skin: (0..n as u32)
                .map(|i| BoneWeight {
                    weights: [0.75, 0.25, 0.0, 0.0],
                    bones: [i, 9, 0, 0],
                })
                .collect(),
            positions,
            indices: vec![0, 2, 1, 1, 2, 3, 4, 6, 5, 5, 6, 7],
            submeshes: vec![
                SubMesh {
                    first_index: 0,
                    index_count: 6,
                    topology: 0,
                },
                SubMesh {
                    first_index: 6,
                    index_count: 6,
                    topology: 0,
                },
            ],
            blend_shapes: vec![BlendShape {
                name: "s".into(),
                vertices: vec![BlendShapeVertex {
                    index: 0,
                    position: [0.0, 0.0, 1.0],
                    normal: [0.0; 3],
                }],
                full_weight: 100.0,
            }],
            ..Default::default()
        };
        (mesh, at)
    }

    fn area(m: &Mesh, sub: &SubMesh) -> f32 {
        m.indices[sub.first_index as usize..][..sub.index_count as usize]
            .chunks_exact(3)
            .map(|t| {
                let [a, b, c] = [t[0], t[1], t[2]].map(|i| Vec3::from(m.positions[i as usize]));
                (b - a).cross(c - a).z / 2.0
            })
            .sum()
    }

    #[test]
    fn long_edges_are_halved_and_the_seam_stays_closed() {
        let (mesh, at) = strip();
        let (fine, parents) = split(&mesh, &at, &[true; 8], 0.012).unwrap();
        let n = fine.positions.len();
        assert_eq!(n, 8 + parents.len());
        assert_eq!([fine.normals.len(), fine.uv[0].len(), fine.skin.len()], [n; 3]);
        assert!(parents
            .iter()
            .enumerate()
            .all(|(i, (p, _))| p.iter().all(|&v| (v as usize) < 8 + i)));
        for t in fine.indices.chunks_exact(3) {
            for k in 0..3 {
                let [a, b] = [t[k], t[(k + 1) % 3]].map(|i| Vec3::from(fine.positions[i as usize]));
                assert!(length(a, b) <= 0.012);
            }
        }
        // Both halves are as large as before and face the same way, the
        // pictures on them did not move, and both have the same points
        // along the seam.
        let mut seams = Vec::new();
        for sub in &fine.submeshes {
            assert!((area(&fine, sub) - 0.002).abs() < 1e-6);
            let mut seam: Vec<i32> = fine.indices[sub.first_index as usize..][..sub.index_count as usize]
                .iter()
                .map(|&i| fine.positions[i as usize])
                .filter(|p| (p[0] - 0.05).abs() < 1e-6)
                .map(|p| (p[1] * 1e6).round() as i32)
                .collect();
            seam.sort_unstable();
            seam.dedup();
            seams.push(seam);
        }
        assert!(seams[0].len() > 2 && seams[0] == seams[1], "{seams:?}");
        for (p, uv) in fine.positions.iter().zip(&fine.uv[0]) {
            assert!((p[0] * 10.0 - uv[0]).abs() < 1e-5);
        }
        assert!(fine
            .skin
            .iter()
            .all(|s| (s.weights.iter().sum::<f32>() - 1.0).abs() < 1e-5));
        assert!(fine.blend_shapes[0].vertices.len() > 1);
    }

    #[test]
    fn what_is_not_on_cloth_or_short_stays() {
        let (mesh, at) = strip();
        assert!(split(&mesh, &at, &[false; 8], 0.012).is_none());
        assert!(split(&mesh, &at, &[true; 8], 0.2).is_none());
        // An edge with one end on cloth stays whole, and the halving ends.
        let mut cloth = [true; 8];
        cloth[0] = false;
        let (fine, parents) = split(&mesh, &at, &cloth, 0.012).unwrap();
        assert!(parents.iter().all(|(p, _)| p[0] != 0));
        assert!(fine.positions.len() < 200, "{}", fine.positions.len());
    }

    #[test]
    fn a_round_skirt_is_split_round_and_a_crease_stays_sharp() {
        // A tube of eight flat sides, as a skirt is, and its inside.
        let side = |i: usize| {
            let a = i as f32 * std::f32::consts::FRAC_PI_4;
            Vec3::new(a.cos(), 0.0, a.sin())
        };
        let mut rest: Vec<Rest> = Vec::new();
        for sign in [1.0, -1.0] {
            for y in [0.0, 0.1] {
                rest.extend((0..8).map(|i| [side(i) * 0.1 + Vec3::Y * y, side(i) * sign, Vec3::Y]));
            }
        }
        let indices: Vec<u32> = (0..2u32)
            .flat_map(|s| (0..8u32).map(move |i| (s * 16 + i, s * 16 + (i + 1) % 8)))
            .flat_map(|(a, b)| [a, b, a + 8, b, b + 8, a + 8])
            .collect();
        let mesh = |rest: &[Rest]| Mesh {
            positions: rest.iter().map(|r| r[0].to_array()).collect(),
            normals: rest.iter().map(|r| r[1].to_array()).collect(),
            submeshes: vec![SubMesh {
                first_index: 0,
                index_count: indices.len() as u32,
                topology: 0,
            }],
            indices: indices.clone(),
            ..Default::default()
        };
        let far = |p: Vec3| Vec3::new(p.x, 0.0, p.z).length();
        let (fine, made) = split(&mesh(&rest), &rest, &[true; 32], 0.012).unwrap();
        for (_, [p, ..]) in &made {
            assert!((far(*p) - 0.1).abs() < 0.001, "{} from the middle", far(*p));
        }
        for p in &fine.positions {
            assert!((far(Vec3::from(*p)) - 0.1).abs() < 0.001);
        }
        // The same with a face's own direction at every corner: creases.
        let mut sharp: Vec<Rest> = Vec::new();
        let mut at = indices.clone();
        for (k, quad) in indices.chunks_exact(6).enumerate() {
            let way = (rest[quad[0] as usize][1] + rest[quad[1] as usize][1]).normalize();
            for (n, &i) in quad.iter().enumerate() {
                at[k * 6 + n] = sharp.len() as u32;
                sharp.push([rest[i as usize][0], way, Vec3::Y]);
            }
        }
        let creased = Mesh {
            indices: at,
            ..mesh(&sharp)
        };
        let (_, made) = split(&creased, &sharp, &vec![true; sharp.len()], 0.012).unwrap();
        let flat = 0.1 * (std::f32::consts::FRAC_PI_8).cos();
        assert!(made.iter().any(|(_, [p, ..])| (far(*p) - flat).abs() < 1e-5));
        assert!(made.iter().all(|(_, [p, ..])| far(*p) < 0.1 + 1e-5));
    }
}
