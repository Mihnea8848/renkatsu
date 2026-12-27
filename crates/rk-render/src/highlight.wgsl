// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// The outline of what is highlighted: the pixels just outside the
// silhouette drawn into `mask`, a depth texture cleared to 1. The silhouette
// itself takes the fill.

struct Params {
    color: vec4<f32>,
    fill: vec4<f32>,
    // The outline's width in pixels, and 1 where what stands in front hides
    // the silhouette.
    width: vec4<f32>,
}

@group(0) @binding(0) var mask: texture_depth_2d;
@group(0) @binding(1) var<uniform> params: Params;
@group(0) @binding(2) var scene: texture_depth_2d;
@group(0) @binding(3) var nearest_texel: sampler;

@vertex
fn vs_main(@builtin(vertex_index) i: u32) -> @builtin(position) vec4<f32> {
    // One triangle over the whole target.
    let uv = vec2<f32>(f32((i << 1u) & 2u), f32(i & 2u));
    return vec4<f32>(uv * 2.0 - 1.0, 0.0, 1.0);
}

fn inside(p: vec2<i32>, size: vec2<i32>) -> bool {
    let q = clamp(p, vec2<i32>(0), size - vec2<i32>(1));
    let depth = textureLoad(mask, q, 0);
    if params.width.y == 0.0 || depth == 1.0 {
        return depth < 1.0;
    }
    // Two parts in a thousand of its distance, for the rounding.
    let front = textureLoad(scene, q, 0);
    return depth <= front + (1.0 - front) * 0.002;
}

// Whether anything is drawn within `r` pixels, or one more, looking at four
// at a time: most of a picture is empty.
fn anything_near(p: vec2<i32>, size: vec2<i32>, r: i32) -> bool {
    for (var y = -r; y <= r; y += 2) {
        for (var x = -r; x <= r; x += 2) {
            let corner = (vec2<f32>(p + vec2<i32>(x, y)) + 1.0) / vec2<f32>(size);
            if any(textureGather(mask, nearest_texel, corner) < vec4<f32>(1.0)) {
                return true;
            }
        }
    }
    return false;
}

@fragment
fn fs_main(@builtin(position) pos: vec4<f32>) -> @location(0) vec4<f32> {
    let size = vec2<i32>(textureDimensions(mask));
    let p = vec2<i32>(pos.xy);
    if inside(p, size) {
        return params.fill;
    }
    let r = i32(ceil(params.width.x));
    if !anything_near(p, size, r) {
        discard;
    }
    var nearest = 1e9;
    for (var y = -r; y <= r; y++) {
        for (var x = -r; x <= r; x++) {
            let away = f32(x * x + y * y);
            if away < nearest && inside(p + vec2<i32>(x, y), size) {
                nearest = away;
            }
        }
    }
    let edge = clamp(params.width.x + 0.5 - sqrt(nearest), 0.0, 1.0);
    return vec4<f32>(params.color.rgb, params.color.a * edge);
}

@group(0) @binding(0) var<uniform> view_proj: mat4x4<f32>;

@vertex
fn vs_shape(@location(0) at: vec3<f32>) -> @builtin(position) vec4<f32> {
    return view_proj * vec4<f32>(at, 1.0);
}
