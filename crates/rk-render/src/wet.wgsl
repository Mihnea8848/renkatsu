// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AiComi's sweat (`_AseIntensity`) and water (`_NureIntensity`) on a
// Koikatsu material under KRP: what the pixel programs of AC/skin_body,
// AC/skin_head, AC/cloth and AC/hair do with them, over the colour
// Koikatsu's shader made. Under ARP those programs run themselves.
// m.wet: sweat, water, and the kind of surface.

const WET_BODY: f32 = 1.0;
const WET_FACE: f32 = 2.0;
const WET_CLOTH: f32 = 3.0;

// Half the squared distances to the two nearest drops. They sit in the cells
// of a grid, each on a slow path of its own.
fn wet_drops(at: vec2<f32>) -> vec2<f32> {
    var near = vec2<f32>(8.0);
    for (var y = -1.0; y <= 1.0; y += 1.0) {
        for (var x = -1.0; x <= 1.0; x += 1.0) {
            let cell = floor(at) + vec2<f32>(x, y);
            let seed = vec2<f32>(dot(cell, vec2<f32>(127.1, 311.7)), dot(cell, vec2<f32>(269.5, 183.3)));
            let path = fract(sin(seed) * 43758.547) * 6.2831 + 12.0 - 0.2 * g.screen.z;
            let d = fract(at) - vec2<f32>(x, y) - (sin(path) * 0.5 + 0.5);
            let half_square = dot(d, d) * 0.5;
            if (half_square < near.x) {
                near = vec2<f32>(half_square, near.x);
            } else if (half_square < near.y) {
                near.y = half_square;
            }
        }
    }
    return near;
}

// The shine of water: a highlight towards the light and a sheen at the edge.
fn wet_shine(n: vec3<f32>, view: vec3<f32>) -> f32 {
    let light = normalize(g.light_dir.xyz);
    let spot = clamp((dot(normalize(light + view), n) - 0.95) * 3.0, 0.0, 1.0);
    let sheen = clamp(0.15 - 0.3 * dot(normalize(light * 0.1 + view), n), 0.0, 1.0);
    return max(spot, sheen);
}

fn wet_surface(i: VsOut, colour: vec3<f32>) -> vec3<f32> {
    let sweat = m.wet.x;
    let water = m.wet.y;
    let view = normalize(g.eye.xyz - i.world);
    let up = normalize(i.normal);
    let lit = g.light_color.rgb * 0.8 + 0.2;
    // Shaders without a normal map leave none.
    var n = select(up, arp.n, dot(arp.n, arp.n) > 0.25);

    if (m.wet.z != WET_BODY && m.wet.z != WET_FACE) {
        let open = select(1.0 - arp.painted, (0.8 - arp.painted) / 0.6, m.wet.z == WET_CLOTH);
        let dark = clamp(0.95 - 0.35 * dot(n, view), 0.0, 1.0);
        let c = colour * mix(1.0, dark, max(sweat * 0.3, water));
        return clamp(c + water * wet_shine(n, view) * open * lit, vec3<f32>(0.0), vec3<f32>(1.0));
    }

    let face = m.wet.z == WET_FACE;
    var cover = 0.0;
    if (sweat > 0.0) {
        let height = object_position(i.world).y;
        let slide = select(-0.1, 0.5, face) * (height - i.uv0.y);
        let near = wet_drops(vec2<f32>(i.uv0.x, i.uv0.y + slide) * -20.0 - vec2<f32>(0.0, 0.2 * g.screen.z));
        let edge = clamp((near.x + near.y) * 2.0 - 0.5, 0.0, 1.0);
        let middle = max(0.3 - 600.0 * near.x, 0.0);
        let whole = select(max(0.75 - 600.0 * near.x, 0.0), clamp(2.0 - 600.0 * near.x, 0.0, 1.0), face);
        let drop = min(edge, min(whole + middle, 1.0));
        let area = select(1.0, 1.0 - clamp(1.0 - 1.2 * arp_face(i.uv0), 0.0, 1.0), face);
        let slope = (drop - min(edge, middle)) * select(3.0, 30.0, face) * area * sweat;
        cover = drop * area * sweat;
        n = normalize(mix(select(n, up, face), slope * (i.tangent + i.bitangent) + up, cover));
    }
    let shine = wet_shine(n, view);
    let film = shine * sweat * 0.5;
    let open = select(1.0, 1.0 - arp.painted, face);
    let added = mix(vec3<f32>(film), shine * open * lit, max(cover, water));
    let dark = clamp(1.0 - cover * (0.1 + 0.3 * dot(n, view) + 0.5 * cover), 0.0, 1.0);
    let c = colour * mix(1.0, dark, max(sweat * 0.3, water));
    return clamp(c + added, vec3<f32>(0.0), vec3<f32>(1.0));
}

// The part of a Koikatsu face that AiComi evens out on its own: what is seen
// from the front, up to the ears and just under the edge of the jaw. AiComi
// has it painted (`_Detail_mask_02`, blue); this is that boundary carried
// over by place and normal to the texture layout all Koikatsu faces share.
// Its sweat keeps to it too.
fn arp_face(uv: vec2<f32>) -> f32 {
    let at = abs(uv - vec2<f32>(0.5, 0.511)) / vec2<f32>(0.329, select(0.377, 0.281, uv.y > 0.511));
    let far = pow(pow(at.x, 2.26) + pow(at.y, 2.26), 1.0 / 2.26);
    return 1.0 - smoothstep(0.856, 1.125, far);
}
