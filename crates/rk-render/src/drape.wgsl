// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// The cloth solver for skirts and dresses: `rk_chara::physics::drape::run`
// on the GPU, one invocation per point, and the pass that puts a garment's
// vertices on the solved nets. The rules and their sources are told there;
// this file follows it sum by sum.

struct Sub {
    // The floor's way up and how far along it the floor is.
    floor: vec4<f32>,
    // How the cloth moved with the character before this frame.
    carry: mat4x4<f32>,
    h: f32,
    damp: f32,
    fade: f32,
    // How far off a map triangle a point is given its plane.
    reach: f32,
    // The boundary between substeps this one starts at.
    boundary: u32,
    slots: u32,
    shells: u32,
    // 1 arms, 2 floor, 4 map, 8 reset, 16 carry, 32 lid.
    flags: u32,
    points: u32,
    triangles: u32,
    friction: vec2<f32>,
    thickness: f32,
    // How much of its way from where it rests a point keeps in a substep.
    keep: f32,
    // How far off a cell of its own cloth a point is given it.
    own_reach: f32,
    // How much of a point's `prop` is there.
    lift: f32,
    // How much of the way to its neighbours' speed a point's goes in a
    // substep.
    calm: f32,
    // How far the character is moved through the scene in a substep: cloth
    // that lies on the floor or the map goes along.
    along_x: f32,
    along_y: f32,
    along_z: f32,
    // How much of the opening under the hips is closed.
    room: f32,
}

struct Point {
    rest: vec3<f32>,
    gap: f32,
    gap_out: f32,
    allow: f32,
    tether: f32,
    inner: f32,
    anchor: u32,
    // Bit 0: fixed. Bit 1: the cell it is the first corner of has cloth.
    // From bit 8: its net.
    bits: u32,
    turn: f32,
    // How far it rests outside the lid.
    over: f32,
    around: vec4<u32>,
    // Its net's first point, columns and rows.
    grid: vec4<u32>,
    // The points next to it, as `around`, one cell to each side.
    near: vec4<u32>,
    // What the garment's make props it up by, in the waist's space, and
    // how far out of the net its outermost layer rests.
    prop: vec4<f32>,
}

struct Pose {
    m: mat4x4<f32>,
    inv: mat4x4<f32>,
}

struct Bound {
    // The vertex and the three points of the net it is bound to.
    at: vec4<u32>,
    // How much of each point, and how much it follows the net.
    bary: vec4<f32>,
    // Where it rests on the net, and how far outside the lid.
    place: vec4<f32>,
    normal: vec4<f32>,
    tangent: vec4<f32>,
}

@group(0) @binding(0) var<uniform> sub: Sub;
// Places with how much each is pressed, speeds, and per point two of
// `next`: its predicted place and where it was when the substep began.
@group(0) @binding(1) var<storage, read_write> pos: array<vec4<f32>>;
@group(0) @binding(2) var<storage, read_write> vel: array<vec4<f32>>;
@group(0) @binding(3) var<storage, read_write> next: array<vec4<f32>>;
@group(0) @binding(4) var<storage, read> points: array<Point>;
// Per point 8 links (to, rest, soft, buckle) and 6 hinges of two each
// (a, b, rest, soft; axis, axis, side), floats as bits.
@group(0) @binding(5) var<storage, read> topo: array<vec4<u32>>;
// Per shell 5 x 4 floats, the lid's behind the others', then every
// shell's thicknesses.
@group(0) @binding(6) var<storage, read> body: array<f32>;
// Per boundary and slot.
@group(0) @binding(7) var<storage, read> poses: array<Pose>;
// Per point four planes of the map, then the four triangles of its own
// cloth it may meet, as numbers, -1 for none.
@group(0) @binding(8) var<storage, read_write> planes: array<vec4<f32>>;
// Three corners per triangle.
@group(0) @binding(9) var<storage, read> triangles: array<vec4<f32>>;
// Per point: the place it is drawn at, round and inner, down and outer, and
// how sharply the net bends towards its outside and its inside there.
@group(0) @binding(10) var<storage, read_write> frames: array<vec4<f32>>;
@group(0) @binding(11) var<storage, read> bound: array<Bound>;
@group(0) @binding(12) var<storage, read_write> out: array<f32>;

const NONE: u32 = 0xffffffffu;
const LINKS: u32 = 8u;
const HINGES: u32 = 6u;
const PER_POINT: u32 = 20u;
const MAP_PLANES: u32 = 4u;
const FOUND: u32 = 5u;
const OWN: u32 = 4u;
const OWN_NEAR: f32 = 0.01;
const OWN_PIECE: u32 = 4u;
const OWN_SPAN: f32 = 0.15;
const BODY_PLANES: u32 = 16u;
const PUSH_LEAST: f32 = 1e-9;
const ANGLES: u32 = 24u;
const SHELL: u32 = 20u;
const TAU: f32 = 6.2831855;
const GRAVITY: f32 = 9.81;
const FASTEST: f32 = 4.0;
const LEAVE: f32 = 0.3;
const RIM: f32 = 0.01;
const PART_OWN: f32 = 0.1;
const STAND_OFF: f32 = 0.008;
const BENT: vec2<f32> = vec2<f32>(0.005, 0.015);
const EASE: f32 = 0.01;
const LET_GO: vec2<f32> = vec2<f32>(1.15, 1.35);
const PINCHED: f32 = -0.2;
const REST: f32 = 0.2;
const SIDES: f32 = 0.9;
const NEAR: f32 = 0.02;
const LID_REACH: f32 = 0.12;
const HINGE_LEAST: f32 = 30.0;
const HINGE_SKEW: vec2<f32> = vec2<f32>(0.2, 0.5);
// How round the net is between its points and the most it stands off its
// flat triangles by, over a triangle's side: `ROUND` and `BULGE` in
// `net.rs`.
const ROUND: f32 = 0.75;
const BULGE: f32 = 0.15;
const VERTEX_GAP: f32 = 0.003;
// How much further out a vertex at `VERTEX_GAP` goes, to leave room for
// the layers under it.
const LAYERS: f32 = 0.0015;
// How fast the push out of the skin comes in with how much a vertex
// follows the net.
const SKIN_FROM: f32 = 10.0;
// The hips end at the crotch, below which only the thighs are: pushed out
// by the whole of the hips just above and by nothing below, the cloth had
// a step there over a thigh swung forward.
const OPEN: f32 = 0.25;
// The hips go on above a thigh.
const ABOVE: f32 = 0.12;
const ACROSS: f32 = 1.4142135;
// As `ACROSS` and `LIKE` of the twin.
const LIKE: f32 = 0.866;
// Vectors per point in `frames`.
const FRAME: u32 = 4u;

// A vertex: floats, and where the posed fields sit, as in skin.wgsl.
const STRIDE: u32 = 22u;
const NORMAL: u32 = 3u;
const TANGENT: u32 = 18u;

fn normalize_or_zero(v: vec3<f32>) -> vec3<f32> {
    let len = length(v);
    if len > 0.0 {
        let rcp = 1.0 / len;
        if rcp < 3.4e38 {
            return v * rcp;
        }
    }
    return vec3<f32>(0.0);
}

fn point_of(m: mat4x4<f32>, p: vec3<f32>) -> vec3<f32> {
    return (m * vec4<f32>(p, 1.0)).xyz;
}

fn vector_of(m: mat4x4<f32>, v: vec3<f32>) -> vec3<f32> {
    return (m * vec4<f32>(v, 0.0)).xyz;
}

fn fixed(i: u32) -> bool {
    return (points[i].bits & 1u) != 0u;
}

fn light(i: u32) -> f32 {
    return select(1.0, 0.0, fixed(i));
}

// Where point `i` is predicted to be, and where it was when the substep
// began.
fn ahead(i: u32) -> vec3<f32> {
    return next[i * 2u].xyz;
}

fn was(i: u32) -> vec3<f32> {
    return next[i * 2u + 1u].xyz;
}

// The corners of triangle `id` of the cloth: twice a cell's first point,
// plus one for the cell's second triangle.
fn corners(id: u32) -> vec3<u32> {
    let j = id / 2u;
    let g = points[j].grid;
    let c = (j - g.x) % g.y;
    let r = (j - g.x) / g.y;
    let right = g.x + r * g.y + (c + 1u) % g.y;
    if (id & 1u) == 0u {
        return vec3<u32>(j, right, j + g.y);
    }
    return vec3<u32>(right, right + g.y, j + g.y);
}

fn round_apart(a: u32, b: u32, cols: u32) -> u32 {
    let d = (a + cols - b % cols) % cols;
    return min(d, cols - d);
}

fn rows_apart(a: u32, b: u32) -> u32 {
    return max(a, b) - min(a, b);
}

// Whether the cell at point `j` is of one piece with point `i` of the
// same net.
fn own_piece(i: u32, j: u32) -> bool {
    let g = points[i].grid;
    let ci = (i - g.x) % g.y;
    let ri = (i - g.x) / g.y;
    let cj = (j - g.x) % g.y;
    let rj = (j - g.x) / g.y;
    let dc = min(round_apart(ci, cj, g.y), round_apart(ci, cj + 1u, g.y));
    let dr = min(rows_apart(ri, rj), rows_apart(ri, rj + 1u));
    return max(dc, dr) <= OWN_PIECE;
}

// The cloth's normal at a hinge and how much it is to be trusted.
fn hinge_normal(a0: vec3<f32>, a1: vec3<f32>, a: vec3<f32>, b: vec3<f32>) -> vec4<f32> {
    let u = a1 - a0;
    let v = b - a;
    let n = cross(u, v);
    let sine = length(n) / max(length(u) * length(v), 1e-12);
    let trust = clamp((sine - HINGE_SKEW.x) / (HINGE_SKEW.y - HINGE_SKEW.x), 0.0, 1.0);
    return vec4<f32>(normalize_or_zero(n), trust);
}

// The point above `i` in its column, where that is cloth that moves.
fn above(i: u32) -> u32 {
    let g = points[i].grid;
    if i >= g.x + g.y && !fixed(i - g.y) {
        return i - g.y;
    }
    return NONE;
}

// The pose of slot `k` at the substep's start (0) or end (1).
fn pose_at(end: u32, k: u32) -> u32 {
    return (sub.boundary + end) * sub.slots + k;
}

fn waist_at(end: u32, i: u32) -> u32 {
    return pose_at(end, sub.shells + (points[i].bits >> 8u));
}

fn shell_vec(k: u32, row: u32) -> vec3<f32> {
    let o = k * SHELL + row * 4u;
    return vec3<f32>(body[o], body[o + 1u], body[o + 2u]);
}

fn shell_num(k: u32, row: u32) -> f32 {
    return body[k * SHELL + row * 4u + 3u];
}

fn shell_outside(k: u32) -> bool {
    return (u32(shell_num(k, 2u)) & 4u) != 0u;
}

// A shell's thickness `t` of the way along its line at `angle` round it.
fn radius(k: u32, t: f32, angle: f32) -> f32 {
    let stations = u32(shell_num(k, 0u));
    let first = u32(shell_num(k, 1u));
    let s = clamp(t, 0.0, 1.0) * f32(stations - 1u);
    let s0 = min(u32(s), stations - 1u);
    let s1 = min(s0 + 1u, stations - 1u);
    let fs = s - f32(s0);
    let turn = (angle - floor(angle / TAU) * TAU) / TAU * f32(ANGLES);
    let a0 = u32(turn) % ANGLES;
    let a1 = (a0 + 1u) % ANGLES;
    let fa = turn - floor(turn);
    let n0 = body[first + s0 * ANGLES + a0];
    let n1 = body[first + s0 * ANGLES + a1];
    let f0 = body[first + s1 * ANGLES + a0];
    let f1 = body[first + s1 * ANGLES + a1];
    let near = n0 + (n1 - n0) * fa;
    let far = f0 + (f1 - f0) * fa;
    return near + (far - near) * fs;
}

struct OnShell {
    ok: bool,
    on: vec3<f32>,
    dir: vec3<f32>,
    dist: f32,
    r: f32,
    // For what is drawn: how much of it is there, which comes in from
    // nothing over `OPEN` of its line from an open end and over `ABOVE`
    // before a closed one, and how thick it is without a step there.
    whole: f32,
    even: f32,
}

// Where `l`, in shell `k`'s own space, is on the shell.
fn on_shell(k: u32, l: vec3<f32>) -> OnShell {
    var o: OnShell;
    o.ok = false;
    let a = shell_vec(k, 0u);
    let axis = shell_vec(k, 1u) - a;
    let caps = u32(shell_num(k, 2u));
    let len2 = max(dot(axis, axis), 1e-12);
    var t = dot(l - a, axis) / len2;
    if (t < 0.0 && (caps & 1u) == 0u) || (t > 1.0 && (caps & 2u) == 0u) {
        return o;
    }
    o.whole = select(smoothstep(0.0, OPEN, t), smoothstep(-ABOVE, 0.0, t), (caps & 1u) != 0u);
    let beyond = t < 0.0 || t > 1.0;
    t = clamp(t, 0.0, 1.0);
    o.on = a + axis * t;
    let off = l - o.on;
    o.dist = length(off);
    if o.dist < 1e-6 {
        return o;
    }
    o.dir = off / o.dist;
    o.r = radius(k, t, atan2(dot(off, shell_vec(k, 3u)), dot(off, shell_vec(k, 2u))));
    o.even = o.r;
    if beyond {
        let up = dot(o.dir, axis);
        o.r = select(body[k * SHELL + 16u], body[k * SHELL + 17u], t > 0.5);
        o.even = mix(o.even, o.r, up * up / len2);
    }
    o.ok = true;
    return o;
}

// A point beside the opening under the hips: how far along the hips from it
// it is, below 0 outside, the hips' length, the way out to the rim and how
// far inside the skin it is.
struct Beside {
    ok: bool,
    along: f32,
    len: f32,
    out: vec3<f32>,
    inside: f32,
}

fn beside(k: u32, l: vec3<f32>) -> Beside {
    var b: Beside;
    b.ok = (u32(shell_num(k, 2u)) & 5u) == 0u && sub.room > 0.0;
    if !b.ok {
        return b;
    }
    let a = shell_vec(k, 0u);
    let axis = shell_vec(k, 1u) - a;
    b.len = max(length(axis), 1e-6);
    let t = dot(l - a, axis) / (b.len * b.len);
    let off = l - a - axis * t;
    b.along = t * b.len;
    b.out = normalize_or_zero(off);
    b.inside = radius(k, t, atan2(dot(off, shell_vec(k, 3u)), dot(off, shell_vec(k, 2u)))) - length(off);
    return b;
}

// The pose slot of the lid, the shell behind the others.
fn lid_slot() -> u32 {
    return u32(shell_num(sub.shells, 3u));
}

struct Plane {
    n: vec3<f32>,
    d: f32,
    moved: vec3<f32>,
    pushed: f32,
}

// How a frame begins: every point where it rests, or moved with the
// character.
@compute @workgroup_size(64)
fn cs_begin(@builtin(global_invocation_id) id: vec3<u32>) {
    let i = id.x;
    if i >= sub.points {
        return;
    }
    if (sub.flags & 8u) != 0u {
        pos[i] = vec4<f32>(point_of(poses[waist_at(0u, i)].m, points[i].rest), 0.0);
        vel[i] = vec4<f32>(0.0);
    } else if (sub.flags & 16u) != 0u {
        pos[i] = vec4<f32>(point_of(sub.carry, pos[i].xyz), pos[i].w);
        vel[i] = vec4<f32>(vector_of(sub.carry, vel[i].xyz), 0.0);
    }
}

// The closest point of a triangle to `p` (Ericson 5.1.5).
fn closest(p: vec3<f32>, a: vec3<f32>, b: vec3<f32>, c: vec3<f32>) -> vec3<f32> {
    let ab = b - a;
    let ac = c - a;
    let ap = p - a;
    let d1 = dot(ab, ap);
    let d2 = dot(ac, ap);
    if d1 <= 0.0 && d2 <= 0.0 {
        return a;
    }
    let bp = p - b;
    let d3 = dot(ab, bp);
    let d4 = dot(ac, bp);
    if d3 >= 0.0 && d4 <= d3 {
        return b;
    }
    let vc = d1 * d4 - d3 * d2;
    if vc <= 0.0 && d1 >= 0.0 && d3 <= 0.0 {
        return a + ab * (d1 / (d1 - d3));
    }
    let cp = p - c;
    let d5 = dot(ab, cp);
    let d6 = dot(ac, cp);
    if d6 >= 0.0 && d5 <= d6 {
        return c;
    }
    let vb = d5 * d2 - d1 * d6;
    if vb <= 0.0 && d2 >= 0.0 && d6 <= 0.0 {
        return a + ac * (d2 / (d2 - d6));
    }
    let va = d3 * d6 - d5 * d4;
    if va <= 0.0 && (d4 - d3) >= 0.0 && (d5 - d6) >= 0.0 {
        return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)));
    }
    let denom = 1.0 / (va + vb + vc);
    return a + ab * (vb * denom) + ac * (vc * denom);
}

// The planes of the map each point may meet this frame.
@compute @workgroup_size(64)
fn cs_find(@builtin(global_invocation_id) id: vec3<u32>) {
    let i = id.x;
    if i >= sub.points {
        return;
    }
    // The nearest four, kept in order in plain variables: FXC (Direct3D
    // on Windows) cannot write a local array or vector at an index known
    // only as the shader runs.
    var b0 = vec4<f32>(0.0);
    var b1 = vec4<f32>(0.0);
    var b2 = vec4<f32>(0.0);
    var b3 = vec4<f32>(0.0);
    var f0 = 3.4e38;
    var f1 = 3.4e38;
    var f2 = 3.4e38;
    var f3 = 3.4e38;
    if (sub.flags & 4u) != 0u && !fixed(i) {
        let p = pos[i].xyz;
        for (var t = 0u; t < sub.triangles; t++) {
            let a = triangles[t * 3u].xyz;
            let b = triangles[t * 3u + 1u].xyz;
            let c = triangles[t * 3u + 2u].xyz;
            var front = cross(b - a, c - a);
            let area = length(front);
            if area < 1e-12 {
                continue;
            }
            front = front / area;
            let height = dot(p - a, front);
            if height < -sub.thickness || height > sub.reach {
                continue;
            }
            let q = closest(p, a, b, c);
            let off = p - q;
            var dist = length(off);
            if dist > sub.reach {
                continue;
            }
            let along = length(off - front * height);
            var n = front;
            if !(along < 1e-5 || dist < 1e-6) {
                n = off / dist;
            }
            if dot(n, front) < 0.0 {
                continue;
            }
            dist = dot(p - q, n);
            // With four kept, one that faces as a nearer one does is
            // left out, and the farthest kept that does goes.
            if f3 < 3.4e38 {
                if (f0 <= dist && dot(b0.xyz, n) > LIKE) || (f1 <= dist && dot(b1.xyz, n) > LIKE)
                    || (f2 <= dist && dot(b2.xyz, n) > LIKE) || (f3 <= dist && dot(b3.xyz, n) > LIKE) {
                    continue;
                }
                let spare3 = dot(b3.xyz, b0.xyz) > LIKE || dot(b3.xyz, b1.xyz) > LIKE || dot(b3.xyz, b2.xyz) > LIKE
                    || (dist < f3 && dot(b3.xyz, n) > LIKE);
                let spare2 = dot(b2.xyz, b0.xyz) > LIKE || dot(b2.xyz, b1.xyz) > LIKE || (dist < f2 && dot(b2.xyz, n) > LIKE);
                let spare1 = dot(b1.xyz, b0.xyz) > LIKE || (dist < f1 && dot(b1.xyz, n) > LIKE);
                if spare3 {
                    f3 = 3.4e38;
                    b3 = vec4<f32>(0.0);
                } else if spare2 {
                    f2 = f3;
                    b2 = b3;
                    f3 = 3.4e38;
                    b3 = vec4<f32>(0.0);
                } else if spare1 {
                    f1 = f2;
                    b1 = b2;
                    f2 = f3;
                    b2 = b3;
                    f3 = 3.4e38;
                    b3 = vec4<f32>(0.0);
                }
            }
            // In after the nearer ones and those as near, the farthest out.
            if dist < f3 {
                f3 = dist;
                b3 = vec4<f32>(n, dot(q, n));
                if f3 < f2 {
                    let f = f2;
                    f2 = f3;
                    f3 = f;
                    let b = b2;
                    b2 = b3;
                    b3 = b;
                    if f2 < f1 {
                        let f = f1;
                        f1 = f2;
                        f2 = f;
                        let b = b1;
                        b1 = b2;
                        b2 = b;
                        if f1 < f0 {
                            let f = f0;
                            f0 = f1;
                            f1 = f;
                            let b = b0;
                            b0 = b1;
                            b1 = b;
                        }
                    }
                }
            }
        }
    }
    planes[i * FOUND] = b0;
    planes[i * FOUND + 1u] = b1;
    planes[i * FOUND + 2u] = b2;
    planes[i * FOUND + 3u] = b3;
    // Its own cloth near it.
    var m0 = -1.0;
    var m1 = -1.0;
    var m2 = -1.0;
    var m3 = -1.0;
    var a0 = 3.4e38;
    var a1 = 3.4e38;
    var a2 = 3.4e38;
    var a3 = 3.4e38;
    if !fixed(i) {
        let p = pos[i].xyz;
        let g = points[i].grid;
        let cells = g.y * (max(g.z, 1u) - 1u);
        for (var j = g.x; j < g.x + cells; j++) {
            if (points[j].bits & 2u) == 0u || own_piece(i, j) {
                continue;
            }
            if length(pos[j].xyz - p) > sub.own_reach + OWN_SPAN {
                continue;
            }
            // The nearer half of each cell: with both, four kept were two
            // cells, too little cloth to lie on.
            {
                let one = corners(j * 2u);
                let two = corners(j * 2u + 1u);
                let d1 = length(p - closest(p, pos[one.x].xyz, pos[one.y].xyz, pos[one.z].xyz));
                let d2 = length(p - closest(p, pos[two.x].xyz, pos[two.y].xyz, pos[two.z].xyz));
                let id = j * 2u + select(0u, 1u, d2 < d1);
                let dist = min(d1, d2);
                if dist < a3 && dist <= sub.own_reach {
                    a3 = dist;
                    m3 = f32(id);
                    if a3 < a2 {
                        let a = a2;
                        a2 = a3;
                        a3 = a;
                        let m = m2;
                        m2 = m3;
                        m3 = m;
                        if a2 < a1 {
                            let a = a1;
                            a1 = a2;
                            a2 = a;
                            let m = m1;
                            m1 = m2;
                            m2 = m;
                            if a1 < a0 {
                                let a = a0;
                                a0 = a1;
                                a1 = a;
                                let m = m0;
                                m0 = m1;
                                m1 = m;
                            }
                        }
                    }
                }
            }
        }
    }
    planes[i * FOUND + MAP_PLANES] = vec4<f32>(m0, m1, m2, m3);
}

@compute @workgroup_size(64)
fn cs_predict(@builtin(global_invocation_id) id: vec3<u32>) {
    let i = id.x;
    if i >= sub.points {
        return;
    }
    next[i * 2u + 1u] = pos[i];
    if fixed(i) {
        next[i * 2u] = vec4<f32>(point_of(poses[waist_at(1u, i)].m, points[i].rest), 0.0);
    } else {
        let fall = vec3<f32>(0.0, -GRAVITY, 0.0);
        let prop = vector_of(poses[waist_at(1u, i)].m, points[i].prop.xyz);
        var around = vec3<f32>(0.0);
        var count = 0.0;
        for (var s = 0u; s < LINKS; s++) {
            let to = topo[i * PER_POINT + s].x;
            if to != NONE {
                around += vel[to].xyz;
                count += 1.0;
            }
        }
        var own = vel[i].xyz;
        if count > 0.0 {
            own += (around / count - own) * sub.calm;
        }
        let v = (own + (fall + prop * sub.lift) * sub.h) * sub.damp;
        next[i * 2u] = vec4<f32>(pos[i].xyz + v * sub.h, 0.0);
    }
}

@compute @workgroup_size(64)
fn cs_solve(@builtin(global_invocation_id) id: vec3<u32>) {
    let i = id.x;
    if i >= sub.points {
        return;
    }
    let h = sub.h;
    let x0 = pos[i].xyz;
    let y = ahead(i);
    if fixed(i) {
        vel[i] = vec4<f32>((y - x0) / h, 0.0);
        pos[i] = vec4<f32>(y, pos[i].w);
        return;
    }
    let p = points[i];
    // 1. Lengths.
    var sum = vec3<f32>(0.0);
    var count = 0.0;
    var drawn = 1.0;
    for (var s = 0u; s < LINKS; s++) {
        let link = topo[i * PER_POINT + s];
        if link.x == NONE {
            continue;
        }
        let d = y - ahead(link.x);
        let len = length(d);
        if len < 1e-9 {
            continue;
        }
        let c = len - bitcast<f32>(link.y);
        let w = light(link.x);
        drawn = max(drawn, len / bitcast<f32>(link.y));
        if c > 0.0 {
            sum -= d * (c / (len * (1.0 + w + bitcast<f32>(link.z) / (h * h))));
        } else {
            sum += d * (min(bitcast<f32>(link.w) * h * h, -c / (1.0 + w)) / len);
        }
        count += 1.0;
    }
    var x = y;
    if count > 0.0 {
        x += sum / count;
    }
    // 2. Bends.
    var bend = vec3<f32>(0.0);
    for (var s = 0u; s < HINGES; s++) {
        let hinge = topo[i * PER_POINT + LINKS + s * 2u];
        if hinge.x == NONE {
            continue;
        }
        let more = topo[i * PER_POINT + LINKS + s * 2u + 1u];
        let ya = ahead(hinge.x);
        let yb = ahead(hinge.y);
        let middle = s < 2u;
        var d = ya - (y + yb) * 0.5;
        var weights = light(hinge.x) + (1.0 + light(hinge.y)) * 0.25;
        var share = -0.5;
        if middle {
            d = y - (ya + yb) * 0.5;
            weights = 1.0 + (light(hinge.x) + light(hinge.y)) * 0.25;
            share = 1.0;
        }
        var len = length(d);
        if len < 1e-9 && more.x == NONE {
            continue;
        }
        // Where the offset is to be: along the cloth's normal on the
        // side the fold was made on, or where it is now at the length it
        // had.
        let rest = bitcast<f32>(hinge.z);
        var aim = vec3<f32>(0.0);
        if len >= 1e-9 {
            aim = d * (abs(rest) / len);
        }
        if more.x != NONE {
            var found = hinge_normal(ahead(more.x), ahead(more.y), ya, yb);
            if !middle {
                found = hinge_normal(ahead(more.x), ahead(more.y), y, yb);
                found = vec4<f32>(found.xyz * bitcast<f32>(more.z), found.w);
            }
            aim = aim * (1.0 - found.w) + found.xyz * (rest * found.w);
        }
        d = d - aim;
        len = length(d);
        if len < 1e-9 {
            continue;
        }
        let soft = max(bitcast<f32>(hinge.w) / (h * h), HINGE_LEAST);
        bend -= d * (share / (weights + soft));
    }
    x += bend;
    // 3. The tether.
    if p.anchor != NONE {
        let top = ahead(p.anchor);
        let d = x - top;
        let len = length(d);
        if len > p.tether {
            x = top + d * (p.tether / len);
        }
    }
    // What stands by itself goes back to where it rests.
    if sub.keep < 1.0 {
        let home = point_of(poses[waist_at(1u, i)].m, p.rest);
        x = home + (x - home) * sub.keep;
    }
    // 4. Contact: the lid, which gives way to all else.
    var lid: Plane;
    lid.n = vec3<f32>(0.0);
    lid.d = 0.0;
    lid.moved = vec3<f32>(0.0);
    lid.pushed = 0.0;
    if (sub.flags & 32u) != 0u {
        let fin = poses[pose_at(1u, lid_slot())].m;
        let scale = length(fin[0].xyz);
        let l = point_of(poses[pose_at(0u, lid_slot())].inv, x0);
        let o = on_shell(sub.shells, l);
        let most = max(o.r * scale - p.gap_out + p.over, 0.0);
        let began = o.dist * scale - most;
        if o.ok && began >= -NEAR && began < LID_REACH {
            lid.n = -normalize_or_zero(vector_of(fin, o.dir));
            lid.d = dot(point_of(fin, o.on), lid.n) - most - max(began - LEAVE * h, 0.0);
            lid.moved = point_of(fin, l) - x0;
        }
    }
    // The planes of the body near the point.
    let up = above(i);
    // Further off the more the wearer is bent there, and slowly so.
    let hung = point_of(poses[waist_at(0u, i)].m, p.rest);
    let bent = STAND_OFF * clamp((length(x0 - hung) - BENT.x) / (BENT.y - BENT.x), 0.0, 1.0);
    var held: array<Plane, 22>;
    var bodies = 0u;
    for (var k = 0u; k < sub.shells; k++) {
        let outside = shell_outside(k);
        if bodies == BODY_PLANES || (outside && (sub.flags & 1u) == 0u) {
            continue;
        }
        let start = poses[pose_at(0u, k)];
        let fin = poses[pose_at(1u, k)].m;
        let scale = length(fin[0].xyz);
        let l = point_of(start.inv, x0);
        let b = beside(k, l);
        if b.ok {
            let reach = (p.gap + NEAR) / scale;
            let at = point_of(fin, l);
            // The plane that closes the opening.
            let low = (1.0 - sub.room) * b.len - b.along;
            if low >= 0.0 && low < reach && b.inside > max(b.along, 0.0) + (p.allow + RIM) / scale {
                let a = shell_vec(k, 0u);
                let c = shell_vec(k, 1u);
                var plane: Plane;
                plane.n = normalize_or_zero(vector_of(fin, a - c));
                plane.d = dot(point_of(fin, mix(c, a, sub.room)), plane.n) + p.gap
                    - max(p.gap - low * scale - LEAVE * h, 0.0);
                plane.moved = at - x0;
                plane.pushed = 0.0;
                held[bodies] = plane;
                bodies += 1u;
                if bodies == BODY_PLANES {
                    continue;
                }
            }
            // Past the rim it goes in no faster than the sides push it out.
            if b.along < 0.0 && b.along >= -reach && b.inside > -reach {
                var plane: Plane;
                plane.n = normalize_or_zero(vector_of(fin, b.out));
                plane.d = dot(at, plane.n) + min(b.inside, 0.0) * scale - LEAVE * h;
                plane.moved = at - x0;
                plane.pushed = 0.0;
                held[bodies] = plane;
                bodies += 1u;
                continue;
            }
        }
        let o = on_shell(k, l);
        if !o.ok {
            continue;
        }
        let gap = select(p.gap - p.allow, p.gap_out, outside);
        var skin = o.r * scale + gap;
        if !outside {
            skin += clamp(o.dist * scale - skin + EASE * h, 0.0, bent);
        }
        let began = skin - o.dist * scale;
        if began < -NEAR {
            continue;
        }
        let moved = point_of(fin, l) - x0;
        var plane: Plane;
        plane.n = normalize_or_zero(vector_of(fin, o.dir));
        plane.moved = moved;
        plane.pushed = 0.0;
        plane.d = dot(point_of(fin, o.on), plane.n) + skin;
        if !outside {
            // Out of a limb slowly, and towards the point it hangs from
            // where the limb came between.
            plane.d -= max(began - LEAVE * h, 0.0);
            if up != NONE {
                let ou = on_shell(k, point_of(start.inv, was(up)));
                if ou.ok && length((l - o.on) + ou.dir * ou.dist) < ACROSS * o.r {
                    plane.n = normalize_or_zero(vector_of(fin, ou.dir));
                    plane.d = min(dot(point_of(fin, o.on), plane.n) + skin, dot(point_of(fin, l), plane.n) + LEAVE * h);
                }
            }
        }
        if outside && began > 0.0 {
            var clear = 3.4e38;
            var way = vec3<f32>(0.0);
            for (var j = 0u; j < sub.shells; j++) {
                if shell_outside(j) {
                    continue;
                }
                let at = poses[pose_at(0u, j)];
                let lt = point_of(at.inv, x0);
                let ta = shell_vec(j, 0u);
                let axis = shell_vec(j, 1u) - ta;
                let along = clamp(dot(lt - ta, axis) / max(dot(axis, axis), 1e-12), 0.0, 1.0);
                let off = lt - (ta + axis * along);
                let far = length(off);
                if far < 1e-6 {
                    continue;
                }
                let thick = radius(j, along, atan2(dot(off, shell_vec(j, 3u)), dot(off, shell_vec(j, 2u))));
                let c = (far - thick) * length(at.m[0].xyz);
                if c < clear {
                    clear = c;
                    way = normalize_or_zero(vector_of(at.m, -off));
                }
            }
            if clear < 3.4e38 {
                let off = vector_of(start.m, l - o.on);
                let along = dot(off, way);
                // No further than there is room to the skin.
                let far = min(-along + sqrt(max(along * along + skin * skin - dot(off, off), 0.0)), max(clear - p.gap, 0.0));
                plane.n = way;
                plane.d = dot(x0 + way * far + moved, way);
            }
        }
        held[bodies] = plane;
        bodies += 1u;
    }
    // Its own cloth, where each cell near it is as the substep begins.
    let mine = planes[i * FOUND + MAP_PLANES];
    for (var s = 0u; s < OWN; s++) {
        if mine[s] < 0.0 || bodies == BODY_PLANES {
            continue;
        }
        let at = corners(u32(mine[s]));
        let a0 = was(at.x);
        let n0 = normalize_or_zero(cross(was(at.y) - a0, was(at.z) - a0));
        let height = dot(x0 - a0, n0);
        let off = x0 - closest(x0, a0, was(at.y), was(at.z));
        if all_zero(n0) || height == 0.0 || abs(height) > sub.thickness + OWN_NEAR
            || length(off - n0 * height) > sub.thickness {
            continue;
        }
        let nrm = n0 * sign(height);
        let deep = sub.thickness - dot(x - a0, nrm);
        if deep > 0.0 {
            var plane: Plane;
            plane.n = nrm;
            plane.d = dot(x, nrm) + min(deep * 0.5, max(abs(height) - dot(x - a0, nrm), 0.0) + PART_OWN * h);
            plane.moved = vec3<f32>(0.0);
            plane.pushed = 0.0;
            held[bodies] = plane;
            bodies += 1u;
        }
    }
    // What cannot give way: the floor and the map.
    var total = bodies;
    let along = vec3<f32>(sub.along_x, sub.along_y, sub.along_z);
    if (sub.flags & 2u) != 0u {
        var plane: Plane;
        plane.n = sub.floor.xyz;
        plane.d = sub.floor.w + p.gap;
        plane.moved = along - plane.n * dot(along, plane.n);
        plane.pushed = 0.0;
        held[total] = plane;
        total += 1u;
    }
    if (sub.flags & 4u) != 0u {
        for (var k = 0u; k < MAP_PLANES; k++) {
            let m = planes[i * FOUND + k];
            if all_zero(m.xyz) {
                continue;
            }
            var plane: Plane;
            plane.n = m.xyz;
            plane.d = m.w + p.gap;
            plane.moved = along - plane.n * dot(along, plane.n);
            plane.pushed = 0.0;
            held[total] = plane;
            total += 1u;
        }
    }
    // Pinched between two of the body's, the point is let go as its links
    // are drawn out.
    var hold = 1.0;
    if drawn > LET_GO.x {
        var most = sub.thickness;
        var way = vec3<f32>(0.0);
        for (var k = 0u; k < bodies; k++) {
            let c = dot(x, held[k].n) - held[k].d;
            if c < most {
                most = c;
                way = held[k].n;
            }
        }
        for (var k = 0u; k < bodies; k++) {
            if dot(x, held[k].n) - held[k].d < sub.thickness && dot(held[k].n, way) < PINCHED {
                hold = clamp((LET_GO.y - drawn) / (LET_GO.y - LET_GO.x), 0.0, 1.0);
            }
        }
    }
    // Two rounds: the body's planes averaged, then the ground's.
    let free = x;
    for (var turn = 0u; turn < 2u; turn++) {
        let c = dot(x, lid.n) - lid.d;
        if c < 0.0 {
            x -= lid.n * c;
            lid.pushed -= c;
        }
        for (var half = 0u; half < 2u; half++) {
            let lo = select(0u, bodies, half == 1u);
            let hi = select(bodies, total, half == 1u);
            var push = vec3<f32>(0.0);
            var pushes = 0.0;
            for (var k = lo; k < hi; k++) {
                let c = dot(x, held[k].n) - held[k].d;
                if c < 0.0 {
                    push += held[k].n * (c * c);
                    pushes -= c;
                }
            }
            if pushes > 0.0 {
                for (var k = lo; k < hi; k++) {
                    let c = dot(x, held[k].n) - held[k].d;
                    if c < 0.0 {
                        held[k].pushed += c * c / pushes;
                    }
                }
                x += push / pushes * select(1.0, hold, half == 0u);
            }
        }
    }
    // 5. Friction, against each thing that pushed.
    let push = x - free;
    held[total] = lid;
    total += 1u;
    var rub = vec3<f32>(0.0);
    var rubs = 0.0;
    var first = vec3<f32>(0.0);
    var sides = false;
    var carried = vec3<f32>(0.0);
    for (var k = 0u; k < total; k++) {
        if held[k].pushed <= 0.0 {
            continue;
        }
        if rubs == 0.0 {
            first = held[k].n;
        }
        sides = sides || dot(first, held[k].n) < SIDES;
        rubs += held[k].pushed;
        carried += held[k].moved * held[k].pushed;
        let slid = x - x0 - held[k].moved;
        let across = slid - held[k].n * dot(slid, held[k].n);
        let far = length(across);
        if far < 1e-9 {
            continue;
        }
        if far < sub.friction.x * held[k].pushed {
            rub -= across * held[k].pushed;
        } else {
            rub -= across * (min(sub.friction.y * held[k].pushed / far, 1.0) * held[k].pushed);
        }
    }
    if rubs > 0.0 {
        x += rub / rubs;
    }
    // Being pushed gives the point no speed of its own: the way the
    // contacts moved it, it ends no faster than what pushed it goes, or
    // than it went that way before.
    var v = (x - x0) / h;
    let far = length(push);
    if rubs > 0.0 && far > PUSH_LEAST {
        let way = push / far;
        let base = carried / (rubs * h);
        let away = dot(v - base, way);
        if away > 0.0 {
            let before = dot((y - x0) / h - base, way);
            v -= way * (away - clamp(before, 0.0, away));
        }
    }
    // What is held from more than one side keeps to it.
    if sides {
        let base = carried / (rubs * h);
        let slip = v - base;
        v = base + slip * smoothstep(0.0, REST, length(slip));
    }
    let speed = length(v);
    if speed > FASTEST {
        v *= FASTEST / speed;
    }
    vel[i] = vec4<f32>(v, 0.0);
    pos[i] = vec4<f32>(x, select(pos[i].w * sub.fade, 1.0, rubs > 0.0));
}

fn all_zero(v: vec3<f32>) -> bool {
    return v.x == 0.0 && v.y == 0.0 && v.z == 0.0;
}

// Where the drawn cloth runs at each point, for `cs_frames`.
@compute @workgroup_size(64)
fn cs_ease(@builtin(global_invocation_id) id: vec3<u32>) {
    if id.x < sub.points {
        frames[id.x * FRAME] = vec4<f32>(drawn(id.x), 0.0);
    }
}

fn eased(i: u32) -> vec3<f32> {
    return frames[i * FRAME].xyz;
}

// Each point with the directions round the skirt and down it there, for
// the vertices bound to it.
@compute @workgroup_size(64)
fn cs_frames(@builtin(global_invocation_id) id: vec3<u32>) {
    let i = id.x;
    if i >= sub.points {
        return;
    }
    let p = points[i];
    // The directions are taken together with those of the points around:
    // layers stand off the net by more than its folds are wide, and where
    // they turned at once from one point to the next they crossed, which
    // showed as ragged lines and black patches along a fold.
    let a = p.around;
    let ring = (2.0 * round_at(i) + round_at(a.x) + round_at(a.y) + round_at(a.z) + round_at(a.w)) / 6.0;
    let down = (2.0 * down_at(i) + down_at(a.x) + down_at(a.y) + down_at(a.z) + down_at(a.w)) / 6.0;
    frames[i * FRAME + 1u] = vec4<f32>(ring, p.inner);
    frames[i * FRAME + 2u] = vec4<f32>(down, p.prop.w);
    // How sharply the net bends here and at the points next to it, round
    // the skirt and down it, towards the side its normal points to and
    // towards the other. The hem's row, which has none below it, takes
    // the row's above.
    let face = normalize_or_zero(cross(ring, down));
    var most = bends(i, face);
    most = max(most, bends(p.around.x, face));
    most = max(most, bends(p.around.y, face));
    most = max(most, bends(p.around.z, face));
    most = max(most, bends(p.around.w, face));
    if p.around.w == i && i >= p.grid.x + 2u * p.grid.y {
        most = max(most, bends(i - p.grid.y, face));
    }
    frames[i * FRAME + 3u] = vec4<f32>(most, 0.0, 0.0);
}

// The way round the skirt at point `i`, and down it.
fn round_at(i: u32) -> vec3<f32> {
    let p = points[i];
    return (eased(p.around.y) - eased(p.around.x)) * p.turn;
}

fn down_at(i: u32) -> vec3<f32> {
    let p = points[i];
    return eased(p.around.w) - eased(p.around.z);
}

// Where the drawn cloth runs at point `i`, as `eased` in `net.rs`: without
// the ripples of one cell to the next, which a mesh as fine as the net
// shows. What is wider than a few cells stays as it is, where a plain
// average would draw the cloth into the body.
fn drawn(i: u32) -> vec3<f32> {
    let n = points[i].near;
    let m = drawn_round(i);
    if n.z == i || n.w == i {
        return m;
    }
    return m - (between_rows(n.z) + between_rows(n.w) - 2.0 * between_rows(i)) / 16.0;
}

// The same round the skirt only.
fn drawn_round(i: u32) -> vec3<f32> {
    let n = points[i].near;
    if n.x == i || n.y == i {
        return pos[i].xyz;
    }
    let a = points[n.x].near;
    let b = points[n.y].near;
    return pos[i].xyz - (between(n.x, a.x, a.y) + between(n.y, b.x, b.y) - 2.0 * between(i, n.x, n.y)) / 16.0;
}

// As `between`, for the rows above and below point `i`.
fn between_rows(i: u32) -> vec3<f32> {
    let n = points[i].near;
    if n.z == i || n.w == i {
        return vec3<f32>(0.0);
    }
    return drawn_round(n.z) + drawn_round(n.w) - 2.0 * drawn_round(i);
}

// From twice point `i` to its neighbours `a` and `b` together; nothing
// where one is the point itself, at an edge of the net.
fn between(i: u32, a: u32, b: u32) -> vec3<f32> {
    if a == i || b == i {
        return vec3<f32>(0.0);
    }
    return pos[a].xyz + pos[b].xyz - 2.0 * pos[i].xyz;
}

// How sharply the net bends at point `j` towards `face` and away from
// it, the sharper of round the skirt and down it.
fn bends(j: u32, face: vec3<f32>) -> vec2<f32> {
    let q = points[j];
    let k_ring = dot(bend(j, q.around.x, q.around.y), face);
    let k_down = dot(bend(j, q.around.z, q.around.w), face);
    return vec2<f32>(max(max(k_ring, k_down), 0.0), max(max(-k_ring, -k_down), 0.0));
}

// The curvature of the net at point `i` between its neighbours `a` and
// `b`: one over the radius of the circle through the three (Menger),
// towards that circle's middle. Nothing where a neighbour is the point
// itself, at an edge of the net.
fn bend(i: u32, a: u32, b: u32) -> vec3<f32> {
    if a == i || b == i {
        return vec3<f32>(0.0);
    }
    let at = eased(i);
    let u = eased(a) - at;
    let v = eased(b) - at;
    let sides = length(u) * length(v) * length(u - v);
    if sides < 1e-12 {
        return vec3<f32>(0.0);
    }
    return normalize_or_zero(u + v) * (2.0 * length(cross(u, v)) / sides);
}

// How far off the net what stands off it by `off` is drawn where the net
// bends by `bend` towards it: no further than the fold's radius.
fn in_fold(off: f32, bend: f32) -> f32 {
    let tight = off * bend;
    return off / sqrt(sqrt(1.0 + tight * tight * tight * tight));
}

// Puts a skinned mesh's bound vertices on the nets: each where it rests
// in the frame of the net's surface, by how much it follows the net,
// then out of the body and above the floor.
@compute @workgroup_size(64)
fn cs_dress(@builtin(global_invocation_id) id: vec3<u32>) {
    if id.x >= arrayLength(&bound) {
        return;
    }
    let b = bound[id.x];
    let weight = b.bary.w;
    if weight <= 0.0 {
        return;
    }
    var at = vec4<f32>(0.0);
    var ring = vec4<f32>(0.0);
    var down = vec4<f32>(0.0);
    var folds = vec2<f32>(0.0);
    for (var k = 0u; k < 3u; k++) {
        let c = b.at[k + 1u] * FRAME;
        at += frames[c] * b.bary[k];
        ring += frames[c + 1u] * b.bary[k];
        down += frames[c + 2u] * b.bary[k];
        folds += frames[c + 3u].xy * b.bary[k];
    }
    // Between its points the net is round, as `rounded` in `net.rs`: its
    // flat triangles show as teeth along a sharp fold.
    var bulge = vec3<f32>(0.0);
    for (var k = 0u; k < 3u; k++) {
        let c = b.at[k + 1u] * FRAME;
        let face = normalize_or_zero(cross(frames[c + 1u].xyz, frames[c + 2u].xyz));
        bulge -= face * (dot(at.xyz - frames[c].xyz, face) * b.bary[k]);
    }
    let side = length(frames[b.at.y * FRAME].xyz - frames[b.at.w * FRAME].xyz);
    bulge *= ROUND * min(1.0, BULGE * side / max(length(bulge) * ROUND, 1e-9));
    at = vec4<f32>(at.xyz + bulge, at.w);
    let e1 = normalize_or_zero(down.xyz);
    let e3 = normalize_or_zero(cross(ring.xyz, down.xyz));
    let e2 = cross(e3, e1);
    // Where the net is folded flat its surface has no direction: the
    // vertex stays as it was skinned.
    if abs(dot(e1, cross(e2, e3))) < 0.5 {
        return;
    }
    let o = b.at.x * STRIDE;
    let skinned = vec3<f32>(out[o], out[o + 1u], out[o + 2u]);
    let skinned_n = vec3<f32>(out[o + NORMAL], out[o + NORMAL + 1u], out[o + NORMAL + 2u]);
    let skinned_t = vec3<f32>(out[o + TANGENT], out[o + TANGENT + 1u], out[o + TANGENT + 2u]);
    var off = b.place.z;
    // A layer that stands off the net further than the net's fold is
    // round turns inside out on the inside of the fold: its faces flip
    // while their normals do not, and the outline shows through as
    // black triangles. The furthest layer on each side stands off no
    // further than the fold's radius there, and the others move with it:
    // drawn in one by one, the lining comes through. In a wider fold a
    // layer stays where it is; drawn in by a little it shows as ripples.
    // Only away from the body. On it the net's dips are the body's, the
    // net may be under the skin by what its layers stand off it, and a
    // layer drawn in let a thigh show through the lap of a sitting
    // dress: nothing within the cloth's thickness of the skin, all of
    // it from twice that.
    var under = -1.0;
    for (var k = 0u; k < sub.shells; k++) {
        if shell_outside(k) {
            continue;
        }
        let pose = poses[pose_at(0u, k)];
        let scale = length(pose.m[0].xyz);
        let s = on_shell(k, point_of(pose.inv, at.xyz));
        if s.ok {
            under = max(under, (s.r - s.dist) * scale);
        }
    }
    let away = clamp((-under - sub.thickness) / sub.thickness, 0.0, 1.0);
    let far = max(max(ring.w, down.w), 0.0);
    let near = min(min(ring.w, down.w), 0.0);
    off -= away * (far - in_fold(far, folds.x) + near - in_fold(near, folds.y));
    let moved = at.xyz + e1 * b.place.x + e2 * b.place.y + e3 * off;
    var p = mix(skinned, moved, weight);
    let n = normalize_or_zero(mix(skinned_n, e1 * b.normal.x + e2 * b.normal.y + e3 * b.normal.z, weight));
    let t = normalize_or_zero(mix(skinned_t, e1 * b.tangent.x + e2 * b.tangent.y + e3 * b.tangent.z, weight));
    // Under what is worn over it, as the points, and then out of the body.
    if (sub.flags & 32u) != 0u {
        let pose = poses[pose_at(0u, lid_slot())];
        let scale = length(pose.m[0].xyz);
        let s = on_shell(sub.shells, point_of(pose.inv, p));
        let out_of = s.dist * scale - max(s.r * scale - VERTEX_GAP + b.place.w, 0.0);
        if s.ok && out_of > 0.0 && out_of < LID_REACH {
            p -= normalize_or_zero(vector_of(pose.m, s.dir)) * (out_of * weight);
        }
    }
    for (var k = 0u; k < sub.shells; k++) {
        if shell_outside(k) {
            continue;
        }
        let pose = poses[pose_at(0u, k)];
        let scale = length(pose.m[0].xyz);
        let s = on_shell(k, point_of(pose.inv, p));
        if !s.ok {
            continue;
        }
        // Near the waistband the gap goes, but not the push: a bent hip
        // comes through there too.
        // What was further out stays further out: stopped at one distance,
        // a lining comes through the cloth over it.
        let high = (s.dist - s.even) * scale - VERTEX_GAP * weight;
        let soft = 2.0 * LAYERS * weight;
        let push = (sqrt(high * high + soft * soft) - high) * 0.5;
        p += normalize_or_zero(vector_of(pose.m, s.dir)) * (push * min(weight * SKIN_FROM, 1.0) * s.whole);
    }
    if (sub.flags & 2u) != 0u {
        let height = dot(p, sub.floor.xyz) - sub.floor.w;
        if height < VERTEX_GAP {
            p += sub.floor.xyz * ((VERTEX_GAP - height) * weight);
        }
    }
    out[o] = p.x;
    out[o + 1u] = p.y;
    out[o + 2u] = p.z;
    out[o + NORMAL] = n.x;
    out[o + NORMAL + 1u] = n.y;
    out[o + NORMAL + 2u] = n.z;
    out[o + TANGENT] = t.x;
    out[o + TANGENT + 1u] = t.y;
    out[o + TANGENT + 2u] = t.z;
}
