// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AiComi's character shaders (AC/skin_body and the rest): what the pixel
// programs of aicomi_gen.wgsl read from the engine, and which program a
// material runs. Those programs are the game's own, instruction by
// instruction; this file stands in for Unity around them.
//
// The material uniform holds UnityPerMaterial as the game lays it out: its
// first 24 vectors in `ext`, the next in color1, color2, color3, shadow,
// over1, over2 and over3 (aicomi.rs fills them from aicomi_gen.rs).
// p0.x: bit s set when texture slot s is bound; p0.y: bit s when it tiles;
// p0.z: bit s when it has no smaller levels.
// line: where the drawn object is in the world (unity_ObjectToWorld's last
// column). object: the rows of unity_WorldToObject.

const AC_FIRST: u32 = 96u;
const AC_SKIN_BODY: u32 = 96u;
const AC_SKIN_HEAD: u32 = 97u;
const AC_CLOTH: u32 = 98u;
const AC_HAIR: u32 = 99u;
const AC_HAIR_OUTLINE: u32 = 100u;
const AC_EYE: u32 = 101u;
const AC_EYEBROW: u32 = 102u;
const AC_EYELASH_UP: u32 = 103u;
const AC_EYELID: u32 = 104u;
const AC_NAIL: u32 = 105u;
const AC_ACS: u32 = 106u;

// The generated programs take the main light's shadow from `ac_main_shadow`,
// so their own coordinate stays inside the map.
const AC_SHADOW_COORD: vec4<f32> = vec4<f32>(0.5, 0.5, 0.5, 1.0);
// LightShadows, of which the programs read _MainLightShadowParams: a
// strength of one.
const AC_LIGHT_SHADOWS: vec4<f32> = vec4<f32>(1.0, 0.0, 0.0, 0.0);

// How much of a tent, `reach` texels to each side of its middle, lies left
// of x. The game's filters weigh each texel by the area of the tent over it.
fn ac_tent(x: f32, reach: f32) -> f32 {
    let t = clamp(x / reach, -1.0, 1.0);
    return 0.5 + t - 0.5 * t * abs(t);
}

// The shadow map around a place in it, by the filter of a softness (URP's
// SampleShadowmapFiltered).
fn ac_soft(at: vec3<f32>, softness: i32) -> f32 {
    let texel = ls.texel[0].xy;
    var lit = 0.0;
    if (softness == 0) {
        lit = textureSampleCompareLevel(lamp_atlas, lamp_compare, at.xy, at.z);
    } else if (softness == 1) {
        for (var k = 0; k < 4; k++) {
            let side = vec2<f32>(f32(k & 1), f32(k >> 1u)) - 0.5;
            lit += 0.25 * textureSampleCompareLevel(lamp_atlas, lamp_compare, at.xy + side * texel, at.z);
        }
    } else {
        // Pairs of texels share one bilinear comparison: three to a side
        // for the tent of five texels, four for the one of seven.
        let taps = softness + 1;
        let reach = f32(taps) - 0.5;
        let place = at.xy * ls.texel[0].zw;
        let base = floor(place + 0.5);
        let off = place - base;
        var weight: array<vec2<f32>, 4>;
        var tap: array<vec2<f32>, 4>;
        for (var k = 0; k < taps; k++) {
            // The pair's left texel, from its left edge.
            let edge = f32(2 * k - taps);
            for (var axis = 0; axis < 2; axis++) {
                let o = off[axis];
                let middle = ac_tent(edge + 1.0 - o, reach);
                let left = middle - ac_tent(edge - o, reach);
                let right = ac_tent(edge + 2.0 - o, reach) - middle;
                weight[k][axis] = left + right;
                tap[k][axis] = edge + 0.5 + right / max(left + right, 1e-9);
            }
        }
        for (var y = 0; y < taps; y++) {
            for (var x = 0; x < taps; x++) {
                let uv = (base + vec2<f32>(tap[x].x, tap[y].y)) * texel;
                lit += weight[x].x * weight[y].y * textureSampleCompareLevel(lamp_atlas, lamp_compare, uv, at.z);
            }
        }
    }
    return lit;
}

// How much of a lamp in the list its shadow leaves at a point: the tile of
// the map that faces it, as AdditionalLightRealtimeShadow has it.
fn ac_lamp_shadow(k: u32, world: vec3<f32>) -> f32 {
    let place = g.lamps[k * 3u];
    let directional = place.w < 0.5;
    let slot = select(i32(round((place.w - 1.0) * 0.5)), i32(round(-place.w)), directional) - 1;
    if (slot < 0 || m.info.w == 0u) {
        return 1.0;
    }
    let row = ls.ac_slots[slot];
    var tile = i32(row.x);
    if (directional) {
        // Renkatsu's own: the first cascade that holds the point.
        for (var c = 0; c < i32(row.y); c++) {
            let at = (ls.ac_tiles[tile + c] * vec4<f32>(world, 1.0)).xyz;
            // Its place in the tile, clear of the neighbours.
            let size = ls.texel[0].zw;
            let columns = i32(size.x / row.w);
            let start = vec2<f32>(f32((tile + c) % columns), f32((tile + c) / columns)) * row.w + vec2<f32>(0.0, size.x);
            let p = (at.xy * size - start) / row.w;
            if (all(abs(p - 0.5) < vec2<f32>(0.5 - 4.0 / row.w)) && at.z > 0.0 && at.z < 1.0) {
                return ac_soft(at, i32(row.z));
            }
        }
        return 1.0;
    }
    if (row.y > 1.0) {
        tile += cube_face(world - place.xyz);
    }
    let clip = ls.ac_tiles[tile] * vec4<f32>(world, 1.0);
    let at = clip.xyz / clip.w;
    if (at.z <= 0.0 || at.z >= 1.0) {
        return 1.0;
    }
    return ac_soft(at, i32(row.z));
}

// The main light's shadow on a pixel, 1 lit: the _SHADOWS_SOFT and
// _MAIN_LIGHT_SHADOWS_CASCADE part of the AC/... pixel programs. AiComi's
// draws have the light's shadow map where the others have the lamps' atlas,
// and `ls` holds `aicomi_shadow::Uniform`: the cascades' matrices, then their
// spheres; params: strength, softness (URP's quality), one over the map's
// side, the side.
fn ac_main_shadow(i: VsOut) -> f32 {
    // Out of the light's reach is wholly in its shadow.
    if (g.light_color.w == 0.0) {
        return 0.0;
    }
    if (g.shadow.z == 0.0 || m.info.w == 0u) {
        return 1.0;
    }
    // The first cascade whose sphere holds the pixel.
    var cascade = 4;
    for (var k = 3; k >= 0; k--) {
        let sphere = ls.view_proj[4][k];
        let d = i.world - sphere.xyz;
        if (dot(d, d) < sphere.w) {
            cascade = k;
        }
    }
    if (cascade == 4) {
        return 1.0;
    }
    let at = (ls.view_proj[cascade] * vec4<f32>(i.world, 1.0)).xyz;
    if (at.z <= 0.0 || at.z >= 1.0) {
        return 1.0;
    }
    return mix(1.0, ac_soft(at, i32(ls.params.y)), ls.params.x);
}

// The clip position the vertex program hands over (its second output),
// from the pixel's place: the programs only turn it back into the place
// on screen.
fn ac_clip(i: VsOut) -> vec4<f32> {
    let w = 1.0 / i.clip.w;
    let ndc = i.clip.xy / g.screen.xy * 2.0 - 1.0;
    return vec4<f32>(ndc * w, i.clip.z * w, w);
}

fn ac_light_color() -> vec4<f32> {
    return vec4<f32>(g.light_color.rgb * g.lamp_info.y, 1.0);
}

// The additional lights, which the programs read with a computed index:
// light `k`'s place at 0, colour at 256, falloff at 512, a spot's way at 768
// and layers at 1280. Each is handed over as a directional light that shines
// from where the lamp stands with what of it reaches this pixel, so a lamp
// fades alike on every character.
fn ac_add_light(i: VsOut, k: i32, part: i32) -> vec4<f32> {
    switch part {
        case 0: {
            return vec4<f32>(normalize(lamp_fall(i.world, u32(k)).xyz), 0.0);
        }
        case 256: {
            return vec4<f32>(g.lamps[u32(k) * 3u + 1u].rgb * lamp_fall(i.world, u32(k)).w * ac_lamp_shadow(u32(k), i.world), 1.0);
        }
        case 512: {
            return vec4<f32>(0.0, 0.0, 0.0, 1.0);
        }
        case 1280: {
            return vec4<f32>(1.0);
        }
        default: {
            return vec4<f32>(0.0);
        }
    }
}

// Their shadows: `_AdditionalShadowParams` says that they have none, as
// `ac_add_light` has taken them off already.
fn ac_add_shadow(k: i32, part: i32) -> vec4<f32> {
    return vec4<f32>(0.0, 0.0, 0.0, -1.0);
}

// Columns of unity_WorldToObject.
fn ac_world_to_object(k: i32) -> vec4<f32> {
    return vec4<f32>(m.object[0][k], m.object[1][k], m.object[2][k], select(0.0, 1.0, k == 3));
}

// Columns of unity_ObjectToWorld. The programs read the last one only,
// the object's place.
fn ac_object_to_world(k: i32) -> vec4<f32> {
    return select(vec4<f32>(0.0), vec4<f32>(m.line.xyz, 1.0), k == 3);
}

// The light's direction in the object's space, as AC/skin_head's vertex
// program hands it over.
fn ac_light_object() -> vec3<f32> {
    let l = g.light_dir.xyz;
    return vec3<f32>(dot(m.object[0].xyz, l), dot(m.object[1].xyz, l), dot(m.object[2].xyz, l));
}

// unity_SHAr to unity_SHC.
fn ac_sh(k: i32) -> vec4<f32> {
    return g.sh[k] * g.lamp_info.y;
}

// UnityPerDraw read with a computed index: the additional lights' indices,
// which count up.
fn ac_per_draw(k: i32) -> vec4<f32> {
    return vec4<f32>(0.0, 1.0, 2.0, 3.0) + 4.0 * f32(k - 12);
}

// Columns of unity_MatrixV.
fn ac_view_col(k: i32) -> vec4<f32> {
    return g.view[k];
}

fn ac_view_proj_col(k: i32) -> vec4<f32> {
    return g.view_proj[k];
}

// A material texture. An unbound one reads as the default its property
// names; a bound one with its own wrap mode.
fn ac_sample(t: texture_2d<f32>, slot: u32, uv: vec2<f32>, unbound: vec4<f32>) -> vec4<f32> {
    if (((u32(m.p0.x) >> slot) & 1u) == 0u) {
        return unbound;
    }
    if (((u32(m.p0.z) >> slot) & 1u) != 0u) {
        return ac_sample_level(t, slot, uv, unbound, 0.0);
    }
    if (((u32(m.p0.y) >> slot) & 1u) != 0u) {
        return textureSample(t, wrap_samp, uv);
    }
    return textureSample(t, samp, uv);
}

fn ac_sample_bias(t: texture_2d<f32>, slot: u32, uv: vec2<f32>, unbound: vec4<f32>, bias: f32) -> vec4<f32> {
    if (((u32(m.p0.x) >> slot) & 1u) == 0u) {
        return unbound;
    }
    if (((u32(m.p0.z) >> slot) & 1u) != 0u) {
        return ac_sample_level(t, slot, uv, unbound, 0.0);
    }
    if (((u32(m.p0.y) >> slot) & 1u) != 0u) {
        return textureSampleBias(t, wrap_samp, uv, bias);
    }
    return textureSampleBias(t, samp, uv, bias);
}

fn ac_sample_level(t: texture_2d<f32>, slot: u32, uv: vec2<f32>, unbound: vec4<f32>, level: f32) -> vec4<f32> {
    if (((u32(m.p0.x) >> slot) & 1u) == 0u) {
        return unbound;
    }
    if (((u32(m.p0.y) >> slot) & 1u) != 0u) {
        return textureSampleLevel(t, wrap_samp, uv, level);
    }
    return textureSampleLevel(t, samp, uv, level);
}

// How far a line reaches with distance: the clip w, at most 0.35.
fn ac_reach(pos: vec3<f32>) -> f32 {
    return min((g.view_proj * vec4<f32>(pos, 1.0)).w, 0.35);
}

// Distance in front of the camera, as the line passes carry it.
fn ac_view_depth(i: VsOut) -> f32 {
    return -(g.view * vec4<f32>(i.world, 1.0)).z;
}
