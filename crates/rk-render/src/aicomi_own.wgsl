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
