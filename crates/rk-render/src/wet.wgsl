// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// Sweat and water on skin, hair and clothes, laid over the lit colour of
// every character's materials in every pipeline. It started from AiComi's
// (`_AseIntensity`, `_NureIntensity` of its pixel programs), whose sweat can
// hardly be seen and whose shine is one hard patch; this look is Renkatsu's.
// m.wet: sweat, water, the kind of surface (1 for the body, or one of these)
// and how many metres one turn of the texture covers.

const WET_FACE: f32 = 2.0;
const WET_CLOTH: f32 = 3.0;
const WET_HAIR: f32 = 4.0;
const WET_LINE: f32 = 5.0;

fn wet_kind() -> f32 {
    return floor(m.wet.z);
}

// Where the drops of this character lie in the hash.
fn wet_seed() -> f32 {
    return floor(fract(m.wet.z) * 4096.0);
}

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
    return colour * select(1.0, 1.0 - 0.3 * soaked, wet_kind() >= WET_CLOTH);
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
    let r = wet_hash(floor(at) + floor(turn * 170.0) + wet_seed());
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

// Drops running down a surface, each with a thin trail behind it. They keep to
// lanes along u or v, whichever leads down here, and are up to `widest` metres
// in radius; `amount` is the share of places in a lane that hold a drop.
fn wet_runs(i: VsOut, skin: Skin, down: vec3<f32>, widest: f32, amount: f32) -> Beads {
    let lane_width = 0.021;
    let at = i.uv0 * m.wet.w;
    let ways = array<vec3<f32>, 2>(skin.u / max(length(skin.u), 1e-5), skin.v / max(length(skin.v), 1e-5));
    // Metres on the skin to one in the lanes, which run through the texture.
    let stretch = vec2<f32>(length(skin.u), length(skin.v)) / m.wet.w;
    var out = Beads(vec3<f32>(0.0), 0.0);
    for (var k = 0; k < 2; k++) {
        let flow = dot(down, ways[k]);
        let steep = smoothstep(0.45, 0.8, abs(flow));
        if (steep == 0.0) {
            continue;
        }
        let along = at[k] * sign(flow);
        let across = at[1 - k];
        let lane = floor(across / lane_width);
        let r = wet_hash(vec2<f32>(lane, f32(k) * 97.0 + wet_seed()));
        let reach = mix(0.14, 0.3, r.x);
        // Drops halt and run on, never at a steady beat.
        let clock = g.screen.z * mix(0.4, 1.4, r.y);
        let gone = clock + 0.5 * sin(clock) + 0.26 * sin(1.7 * clock + r.w * 6.28);
        let run = (along - 0.025 * gone) / reach + r.z;
        let cell = vec2<f32>(lane, floor(run));
        let own = wet_hash(cell + vec2<f32>(wet_seed(), 311.0));
        if (own.x > amount) {
            continue;
        }
        let more = wet_hash(cell + vec2<f32>(wet_seed(), 977.0));
        let size = min(widest * mix(0.35, 1.0, own.y * own.y), 0.25 * lane_width * stretch[1 - k]);
        let middle = (lane + 0.5 + (own.z - 0.5) * 0.4) * lane_width + 0.0016 * sin(along * mix(35.0, 85.0, more.w) + own.w * 6.28);
        let aside = (across - middle) * stretch[1 - k];
        let below = (fract(run) - mix(0.5, 0.9, more.x)) * reach;
        let head = vec2<f32>(aside, below * stretch[k] * select(mix(0.5, 0.85, more.y), 1.0, below > 0.0)) / size;
        let soft = skin.pixel * 0.7 / size;
        let drop = 1.0 - smoothstep(1.0 - soft, 1.0 + soft, length(head));
        let left = clamp(1.0 + below / (mix(0.1, 0.5, more.y) * reach), 0.0, 1.0) * step(below, 0.0);
        let thin = aside / (size * 0.5 * left + 1e-6);
        let trail = (1.0 - smoothstep(1.0 - 2.0 * soft, 1.0 + 2.0 * soft, abs(thin))) * left * 0.45;
        let cover = max(drop, trail) * steep * clamp(1.6 - soft, 0.0, 1.0);
        if (cover > out.cover) {
            let lean = select(vec2<f32>(clamp(thin, -1.0, 1.0), 0.0), head, drop >= trail);
            out = Beads((ways[1 - k] * lean.x + ways[k] * sign(flow) * lean.y) * cover, cover * mix(0.35, 0.8, more.z));
        }
    }
    return out;
}

// The colour with beads of water on it. Light gathers on the far side of a
// bead and leaves its rim darker.
fn with_beads(colour: vec3<f32>, beads: Beads, n: vec3<f32>, view: vec3<f32>) -> vec3<f32> {
    let toward = normalize(g.light_dir.xyz);
    let through = clamp(-dot(beads.lean, toward), -1.0, 1.0);
    let glint = smoothstep(0.93, 0.985, dot(normalize(n + beads.lean * 1.1), normalize(toward + view)));
    let rim = smoothstep(0.45, 1.0, length(beads.lean));
    let c = colour * (1.0 + beads.cover * (0.3 * through - 0.08 - 0.22 * rim));
    return c + beads.cover * glint * (g.light_color.rgb * g.lamp_info.y * 0.9 + 0.1) * 0.8;
}

// How high the folds of clinging cloth stand, 0 to 1, at a place in metres.
// They are round, and the weight of the water draws them out along v, the way
// clothes hang.
fn wet_folds(at: vec2<f32>) -> f32 {
    let sway = (wet_noise(at * vec2<f32>(9.0, 6.0)) - 0.5) * 0.025;
    let bent = vec2<f32>(at.x + sway, at.y);
    return 0.75 * wet_noise(bent * vec2<f32>(26.0, 5.0)) + 0.25 * wet_noise(bent * vec2<f32>(58.0, 12.0) + 57.0);
}

fn wet_cloth(i: VsOut, n: vec3<f32>, view: vec3<f32>, colour: vec3<f32>) -> vec3<f32> {
    let water = m.wet.y;
    // The same relief and light stand out far more on dark cloth.
    let light = sqrt(dot(colour, vec3<f32>(0.2126, 0.7152, 0.0722)));
    let gentle = mix(0.45, 1.0, smoothstep(0.2, 0.65, light));
    let skin = skin_at(i);
    let at = i.uv0 * m.wet.w;
    let step = 0.002;
    let height = wet_folds(at);
    let rise = (vec2<f32>(wet_folds(at + vec2<f32>(step, 0.0)), wet_folds(at + vec2<f32>(0.0, step))) - height) / step;
    let slope = skin.u / max(length(skin.u), 1e-5) * rise.x + skin.v / max(length(skin.v), 1e-5) * rise.y;
    let bent = normalize(n - slope * 0.008 * gentle * water);

    // Dark cloth goes nearly black, white cloth grey.
    let dark = mix(0.42, 0.7, light * light) * mix(1.0 - 0.16 * gentle, 1.0, height);
    let c = colour * mix(1.0, dark, max(m.wet.x * 0.3, water));
    // Water gathers on the folds, and the weave dulls it a little.
    let held = mix(0.3, 1.0, smoothstep(0.3, 0.72, height)) * mix(0.8, 1.0, wet_noise(at * 420.0));
    let shine = wet_film(bent, view, i.world, 32.0, 0.3) * held * mix(0.13, 0.32, gentle);
    let soaked = c + water * (shine + wet_edge(n, view) * 0.04);
    let runs = wet_runs(i, skin, down_along(normalize(i.normal)), 0.0048, water * 0.75);
    return with_beads(soaked + runs.cover * 0.03, runs, n, view);
}

fn wet_skin(i: VsOut, n: vec3<f32>, view: vec3<f32>, colour: vec3<f32>) -> vec3<f32> {
    let sweat = m.wet.x;
    let water = m.wet.y;
    let face = wet_kind() == WET_FACE;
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
    c = with_beads(c, Beads(side, cover), n, view);
    return with_beads(c, wet_runs(i, skin, down, select(0.0038, 0.0022, face), water * select(0.6, 0.35, face)), n, view);
}

fn wet_surface(i: VsOut, colour: vec3<f32>) -> vec3<f32> {
    if (wet_kind() == WET_LINE) {
        return wet_line(colour);
    }
    let view = normalize(g.eye.xyz - i.world);
    // Shaders without a normal map leave none.
    let n = normalize(select(i.normal, arp.n, dot(arp.n, arp.n) > 0.25));
    var c: vec3<f32>;
    if (wet_kind() == WET_CLOTH) {
        c = wet_cloth(i, n, view, colour);
    } else if (wet_kind() == WET_HAIR) {
        c = wet_hair(i, n, view, colour);
    } else {
        c = wet_skin(i, n, view, colour);
    }
    return clamp(c, vec3<f32>(0.0), vec3<f32>(1.0));
}
