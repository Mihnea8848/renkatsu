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
// p0.x: bit s set when texture slot s is bound; p0.y: bit s when it tiles.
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

// The main light's shadow map is not sampled here: the shadow term comes
// from Renkatsu's shadow mask, and the coordinate stays inside the map.
const AC_SHADOW_COORD: vec4<f32> = vec4<f32>(0.5, 0.5, 0.5, 1.0);
// LightShadows, of which the programs read _MainLightShadowParams: a
// strength of one.
const AC_LIGHT_SHADOWS: vec4<f32> = vec4<f32>(1.0, 0.0, 0.0, 0.0);

// The clip position the vertex program hands over (its second output),
// from the pixel's place: the programs only turn it back into the place
// on screen.
fn ac_clip(i: VsOut) -> vec4<f32> {
    let w = 1.0 / i.clip.w;
    let ndc = i.clip.xy / g.screen.xy * 2.0 - 1.0;
    return vec4<f32>(ndc * w, i.clip.z * w, w);
}

fn ac_light_color() -> vec4<f32> {
    return vec4<f32>(g.light_color.rgb, 1.0);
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
    return g.sh[k];
}

// UnityPerDraw read with a computed index: the additional lights' indices,
// of which there are none.
fn ac_per_draw(k: i32) -> vec4<f32> {
    return vec4<f32>(0.0);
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
    if (((u32(m.p0.y) >> slot) & 1u) != 0u) {
        return textureSample(t, wrap_samp, uv);
    }
    return textureSample(t, samp, uv);
}

fn ac_sample_bias(t: texture_2d<f32>, slot: u32, uv: vec2<f32>, unbound: vec4<f32>, bias: f32) -> vec4<f32> {
    if (((u32(m.p0.x) >> slot) & 1u) == 0u) {
        return unbound;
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
