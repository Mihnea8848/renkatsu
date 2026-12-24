// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// Sweat and water on skin, hair and clothes, laid over the lit colour of
// every character's materials in every pipeline. It started from AiComi's
// (`_AseIntensity`, `_NureIntensity` of its pixel programs), whose sweat can
// hardly be seen and whose shine is one hard patch; this look is Renkatsu's.
// m.wet: sweat, water, and the kind of surface: 1 for the body, or one of
// these.

const WET_FACE: f32 = 2.0;
const WET_CLOTH: f32 = 3.0;
const WET_HAIR: f32 = 4.0;
const WET_LINE: f32 = 5.0;

// Four random numbers for a cell, 0 to 1, by the PCG4D hash of Jarzynski and
// Olano. In whole numbers: neighbours have to agree on a cell to the last bit.
fn wet_hash(cell: vec2<f32>) -> vec4<f32> {
    let c = vec2<u32>(vec2<i32>(cell));
    var v = vec4<u32>(c, c.x ^ c.y, c.x + c.y) * 1664525u + 1013904223u;
    v += v.yzxy * v.wxyz;
    v ^= v >> vec4<u32>(16u);
    v += v.yzxy * v.wxyz;
    return vec4<f32>(v >> vec4<u32>(8u)) / 16777216.0;
}

// Smooth noise, 0 to 1.
fn wet_noise(p: vec2<f32>) -> f32 {
    let cell = floor(p);
    let f = smoothstep(vec2<f32>(0.0), vec2<f32>(1.0), p - cell);
    let low = mix(wet_hash(cell).x, wet_hash(cell + vec2<f32>(1.0, 0.0)).x, f.x);
    let high = mix(wet_hash(cell + vec2<f32>(0.0, 1.0)).x, wet_hash(cell + vec2<f32>(1.0, 1.0)).x, f.x);
    return mix(low, high, f.y);
}

// The way a light shines from and its colour: 0 the main one, then the lamps.
struct WetLight {
    way: vec3<f32>,
    colour: vec3<f32>,
};

fn wet_light(k: u32, world: vec3<f32>) -> WetLight {
    if (k == 0u) {
        return WetLight(normalize(g.light_dir.xyz), g.light_color.rgb * g.lamp_info.y * 0.9 + 0.1);
    }
    let fall = lamp_fall(world, k - 1u);
    return WetLight(normalize(fall.xyz), g.lamps[(k - 1u) * 3u + 1u].rgb * fall.w);
}

// Straight down along a surface; short where it lies flat.
fn down_along(n: vec3<f32>) -> vec3<f32> {
    return n * n.y - vec3<f32>(0.0, 1.0, 0.0);
}

// A film of water: a small bright core in a wide soft glow, on the side that
// faces the light. Water runs down, which draws the light out that way. The
// higher `tight`, the smaller the core; `glow` is the share of the glow.
fn wet_film(n: vec3<f32>, view: vec3<f32>, world: vec3<f32>, tight: f32, glow: f32) -> vec3<f32> {
    let down = down_along(n);
    var sum = vec3<f32>(0.0);
    for (var k = 0u; k <= u32(g.lamp_info.x); k++) {
        let light = wet_light(k, world);
        let half_way = normalize(light.way + view);
        let near = max(dot(n, normalize(half_way - 0.75 * dot(half_way, down) * down)), 0.0);
        let faces = smoothstep(-0.1, 0.4, dot(n, light.way));
        sum += light.colour * faces * mix(pow(near, tight), pow(near, 18.0), glow);
    }
    return sum;
}

fn wet_edge(n: vec3<f32>, view: vec3<f32>) -> f32 {
    return pow(1.0 - clamp(dot(n, view), 0.0, 1.0), 4.0);
}

fn wet_line(colour: vec3<f32>) -> vec3<f32> {
    let soaked = max(m.wet.x * 0.3, m.wet.y);
    return colour * select(1.0, 1.0 - 0.3 * soaked, m.wet.z >= WET_CLOTH);
}

fn wet_cloth(i: VsOut, n: vec3<f32>, view: vec3<f32>, colour: vec3<f32>) -> vec3<f32> {
    let water = m.wet.y;
    let dark = mix(0.62, 0.9, wet_edge(n, view));
    let c = colour * mix(1.0, dark, max(m.wet.x * 0.3, water));
    // Cloth holds water unevenly.
    let held = mix(0.6, 1.0, smoothstep(0.25, 0.75, wet_noise(i.uv0 * 14.0) * 0.65 + wet_noise(i.uv0 * 45.0) * 0.35));
    let shine = wet_film(n, view, i.world, 45.0, 0.3) * held * 0.25 + wet_edge(n, view) * 0.1;
    return c + water * shine;
}

// Wet hair clings together in locks, each with a thin line of light across
// the strands. Strands run along v.
fn wet_hair(i: VsOut, n: vec3<f32>, view: vec3<f32>, colour: vec3<f32>) -> vec3<f32> {
    let water = m.wet.y;
    let c = colour * mix(1.0, 0.65, max(m.wet.x * 0.3, water));
    let lock = wet_noise(vec2<f32>(i.uv0.x * 60.0, i.uv0.y * 2.0));
    let thin = wet_noise(vec2<f32>(i.uv0.x * 170.0, i.uv0.y * 3.0));
    let along = normalize(i.bitangent - n * dot(n, i.bitangent) + n * (lock - 0.5) * 0.5);
    var sum = vec3<f32>(0.0);
    for (var k = 0u; k <= u32(g.lamp_info.x); k++) {
        let light = wet_light(k, i.world);
        let lean = dot(along, normalize(light.way + view));
        let across = sqrt(max(1.0 - lean * lean, 0.0));
        let faces = smoothstep(-0.2, 0.5, dot(n, light.way));
        sum += light.colour * faces * (0.7 * pow(across, 160.0) * smoothstep(0.3, 0.7, thin) + 0.3 * pow(across, 24.0) * lock);
    }
    let tint = mix(vec3<f32>(1.0), colour / max(max(colour.r, max(colour.g, colour.b)), 0.001), 0.3);
    return c + water * (sum * tint * 0.4 + wet_edge(n, view) * 0.08);
}

struct Beads {
    // How the water leans here, along the skin.
    lean: vec3<f32>,
    cover: f32,
};

// Where a step along u and along v leads in the world, and the size of a
// pixel there. The texture is stretched over nose and neck; beads are not.
struct Skin {
    u: vec3<f32>,
    v: vec3<f32>,
    pixel: f32,
};

fn skin_at(i: VsOut) -> Skin {
    let px = dpdx(i.world);
    let py = dpdy(i.world);
    let tx = dpdx(i.uv0);
    let ty = dpdy(i.uv0);
    let area = tx.x * ty.y - ty.x * tx.y;
    let over = select(0.0, 1.0 / area, abs(area) > 1e-14);
    return Skin((px * ty.y - py * tx.y) * over, (py * tx.x - px * ty.x) * over, min(length(px), length(py)));
}

// Beads of water, one to a cell of a grid turned by `turn`, up to `widest`
// metres in radius. Each swells, slips down and is gone, on its own clock.
// `amount` is the share of cells with a bead.
fn wet_beads(uv: vec2<f32>, skin: Skin, down: vec3<f32>, scale: f32, turn: f32, widest: f32, amount: f32) -> Beads {
    let spin = mat2x2<f32>(cos(turn), sin(turn), -sin(turn), cos(turn));
    let at = spin * uv * scale;
    let r = wet_hash(floor(at) + floor(turn * 170.0));
    let room = min(length(skin.u), length(skin.v)) / scale;
    let life = fract(g.screen.z * mix(0.02, 0.05, r.y) + r.z);
    let size = min(widest * mix(0.35, 1.0, r.y * r.y), room * 0.24) * smoothstep(0.0, 0.3, life) * (1.0 - smoothstep(0.9, 1.0, life));
    if (r.x > amount || size < 1e-5) {
        return Beads(vec3<f32>(0.0), 0.0);
    }
    let slip = smoothstep(0.55, 0.95, life) * r.y;
    let cell = (fract(at) - 0.5 - (r.zw - 0.5) * 0.24) * spin / scale;
    var d = skin.u * cell.x + skin.v * cell.y - down * slip * room * 0.15;
    // A slipping bead draws a tail.
    d += down * max(-dot(d, down), 0.0) * 0.6 * slip;
    let far = length(d) / size;
    let soft = skin.pixel * 0.7 / size;
    let cover = (1.0 - smoothstep(1.0 - soft, 1.0 + soft, far)) * clamp(1.5 - soft, 0.0, 1.0);
    return Beads(d / size * cover, cover);
}

fn wet_skin(i: VsOut, n: vec3<f32>, view: vec3<f32>, colour: vec3<f32>) -> vec3<f32> {
    let sweat = m.wet.x;
    let water = m.wet.y;
    let face = m.wet.z == WET_FACE;
    let film = max(sweat * 0.8, water);
    // Runs down in uneven streaks.
    let held = mix(0.5, 1.0, wet_noise(i.uv0 * select(24.0, 9.0, face)));
    var c = colour * mix(vec3<f32>(1.0), vec3<f32>(0.97, 0.9, 0.87), film);
    c += film * (wet_film(n, view, i.world, 120.0, 0.5) * held * 0.4 + wet_edge(n, view) * 0.12);

    let scale = select(36.0, 12.0, face);
    let skin = skin_at(i);
    let down = down_along(normalize(i.normal));
    let widest = select(0.0034, 0.0032, face);
    let amount = max(sweat * sweat * 0.75 + sweat * 0.1, water * 0.6) * select(1.0, 0.6, face);
    let large = wet_beads(i.uv0, skin, down, scale, 0.5, widest, amount);
    let small = wet_beads(i.uv0, skin, down, scale * 2.3, 1.9, widest * 0.45, amount * 0.8);
    let cover = max(large.cover, small.cover);
    let side = select(small.lean, large.lean, large.cover >= small.cover);
    let bead = normalize(n + side * 1.1);
    let toward = normalize(g.light_dir.xyz);
    // Light gathers on the far side of a bead and leaves its rim darker.
    let through = clamp(-dot(side, toward), -1.0, 1.0);
    let glint = smoothstep(0.93, 0.985, dot(bead, normalize(toward + view)));
    let rim = smoothstep(0.45, 1.0, length(side));
    c *= 1.0 + cover * (0.3 * through - 0.08 - 0.22 * rim);
    c += cover * glint * (g.light_color.rgb * g.lamp_info.y * 0.9 + 0.1) * 0.8;
    return c;
}

fn wet_surface(i: VsOut, colour: vec3<f32>) -> vec3<f32> {
    if (m.wet.z == WET_LINE) {
        return wet_line(colour);
    }
    let view = normalize(g.eye.xyz - i.world);
    // Shaders without a normal map leave none.
    let n = normalize(select(i.normal, arp.n, dot(arp.n, arp.n) > 0.25));
    var c: vec3<f32>;
    if (m.wet.z == WET_CLOTH) {
        c = wet_cloth(i, n, view, colour);
    } else if (m.wet.z == WET_HAIR) {
        c = wet_hair(i, n, view, colour);
    } else {
        c = wet_skin(i, n, view, colour);
    }
    return clamp(c, vec3<f32>(0.0), vec3<f32>(1.0));
}
