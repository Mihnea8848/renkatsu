// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// What AiComi's programs read from a material of AiComi's own: see the top of
// aicomi.wgsl for how its uniform is laid out.

const ARP: bool = false;

fn arp_lit(i: VsOut, front: bool, surface: vec4<f32>) -> vec4<f32> {
    return surface;
}

// Columns of unity_ObjectToWorld. The programs read the last one only,
// the object's place.
fn ac_object_to_world(k: i32) -> vec4<f32> {
    return select(vec4<f32>(0.0), vec4<f32>(m.line.xyz, 1.0), k == 3);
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

// The shadow caster passes of the shaders that cut pixels out, with what
// their pixel programs read: `ac_cut` is the program's own. The two vertex
// programs are for the two kinds of shadow map, as vs_caster and
// vs_caster_ac are.
fn ac_caster(v: VsIn, clip: vec4<f32>) -> VsOut {
    var o: VsOut;
    o.clip = clip;
    o.normal = v.normal;
    o.uv0 = v.uv0;
    o.uv1 = v.uv1;
    o.world = v.pos;
    o.tangent = v.tangent.xyz;
    o.bitangent = bitangent_of(v);
    return o;
}

@vertex
fn vs_cut(v: VsIn) -> VsOut {
    return ac_caster(v, caster_clip(v));
}

@vertex
fn vs_cut_ac(v: VsIn) -> VsOut {
    return ac_caster(v, caster_clip_ac(v));
}

@fragment
fn fs_cut(i: VsOut) {
    ac_cut(i);
}
