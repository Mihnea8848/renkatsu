// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// The lines around what is highlighted: the pixels just outside the
// silhouette drawn into `mask`, a depth texture cleared to 1. The silhouette
// itself takes the fill.

struct Params {
    color: vec4<f32>,
    // The colour of the second line, around the first.
    edge: vec4<f32>,
    fill: vec4<f32>,
    // The widths of the two lines in pixels, and how much shows of both and
    // of the fill where something else stands in front.
    sizes: vec4<f32>,
    // The near and the far plane of the camera, and how far in front something
    // may stand and still touch it.
    camera: vec4<f32>,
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

// Whether the silhouette is at a pixel, hidden or not.
fn there(p: vec2<i32>, size: vec2<i32>) -> bool {
    return textureLoad(mask, clamp(p, vec2<i32>(0), size - vec2<i32>(1)), 0) < 1.0;
}

// Whether nothing stands in front of the silhouette at a pixel it is at.
fn shows(p: vec2<i32>, size: vec2<i32>) -> bool {
    let q = clamp(p, vec2<i32>(0), size - vec2<i32>(1));
    let front = textureLoad(scene, q, 0);
    // Two parts in a thousand of its distance, for the rounding.
    return textureLoad(mask, q, 0) <= front + (1.0 - front) * 0.002;
}

// How far away a depth is.
fn away(depth: f32) -> f32 {
    let near = params.camera.x;
    let far = params.camera.y;
    return near * far / (far - depth * (far - near));
}

// Whether what hides the silhouette at a pixel touches it, as the frame of a
// door does.
fn touched(p: vec2<i32>, size: vec2<i32>) -> bool {
    let q = clamp(p, vec2<i32>(0), size - vec2<i32>(1));
    return away(textureLoad(mask, q, 0)) - away(textureLoad(scene, q, 0)) < params.camera.z;
}

// Whether the silhouette ends behind what hides it at `p`, going on from a
// pixel `from` that shows: a frame, and not something that lies on it.
fn ends(p: vec2<i32>, from_pixel: vec2<i32>, size: vec2<i32>) -> bool {
    let way = normalize(vec2<f32>(p - from_pixel)) * 4.0;
    var at = vec2<f32>(p);
    for (var i = 0; i < 24; i++) {
        at += way;
        let q = vec2<i32>(at);
        if !there(q, size) {
            return true;
        }
        if shows(q, size) {
            return false;
        }
    }
    return true;
}

// How much of the line stands beside a pixel that shows. What is seen only
// through a gap, as between the legs of a chair, has none: it would be a speck.
fn strength(p: vec2<i32>, size: vec2<i32>) -> f32 {
    var all = 0.0;
    var seen = 0.0;
    let step = max(i32(params.sizes.x + params.sizes.y) / 2, 1);
    for (var y = -3; y <= 3; y++) {
        for (var x = -3; x <= 3; x++) {
            let q = p + vec2<i32>(x, y) * step;
            if there(q, size) {
                all += 1.0;
                seen += f32(shows(q, size));
            }
        }
    }
    return smoothstep(0.15, 0.35, seen / max(all, 1.0));
}

// The line at a distance from its edge.
fn line_at(d: f32) -> vec4<f32> {
    let line = params.sizes.x;
    let covers = clamp(line + params.sizes.y + 0.5 - d, 0.0, 1.0);
    let color = mix(params.edge, params.color, clamp(line + 0.5 - d, 0.0, 1.0));
    return vec4<f32>(color.rgb, color.a * covers);
}

@fragment
fn fs_main(@builtin(position) pos: vec4<f32>) -> @location(0) vec4<f32> {
    let size = vec2<i32>(textureDimensions(mask));
    let p = vec2<i32>(pos.xy);
    let behind = params.sizes.z;
    let whole = behind >= 1.0;
    let inside = there(p, size);
    if inside && (whole || shows(p, size)) {
        return params.fill;
    }
    var hidden = vec4<f32>(0.0);
    if inside {
        hidden = vec4<f32>(params.fill.rgb, params.fill.a * behind);
    }
    if params.color.a == 0.0 || inside && !touched(p, size) {
        return hidden;
    }
    // The nearest pixel of the silhouette, and the nearest of it that shows.
    // Four at a time.
    let r = i32(ceil(params.sizes.x + params.sizes.y));
    var any_away = 1e9;
    var shown_away = 1e9;
    var at = p;
    for (var y = -r; y <= r; y += 2) {
        for (var x = -r; x <= r; x += 2) {
            let q = p + vec2<i32>(x, y);
            let uv = (vec2<f32>(q) + 1.0) / vec2<f32>(size);
            let depth = textureGather(mask, nearest_texel, uv);
            if all(depth == vec4<f32>(1.0)) {
                continue;
            }
            let front = textureGather(scene, nearest_texel, uv);
            let free = depth <= front + (1.0 - front) * 0.002;
            var by = array<vec2<i32>, 4>(vec2<i32>(0, 1), vec2<i32>(1, 1), vec2<i32>(1, 0), vec2<i32>(0, 0));
            for (var i = 0; i < 4; i++) {
                if depth[i] == 1.0 {
                    continue;
                }
                let way = vec2<f32>(vec2<i32>(x, y) + by[i]);
                let d = dot(way, way);
                any_away = min(any_away, d);
                if free[i] && d < shown_away {
                    shown_away = d;
                    at = q + by[i];
                }
            }
        }
    }
    if whole {
        return line_at(sqrt(any_away));
    }
    var line = vec4<f32>(0.0);
    if shown_away < 1e9 && (!inside || ends(p, at, size)) {
        line = line_at(sqrt(shown_away));
        line.a *= strength(at, size);
    }
    var weak = hidden;
    if !inside {
        weak = line_at(sqrt(any_away));
        weak.a *= behind;
    }
    if line.a >= weak.a {
        return line;
    }
    return weak;
}

@group(0) @binding(0) var<uniform> view_proj: mat4x4<f32>;

@vertex
fn vs_shape(@location(0) at: vec3<f32>) -> @builtin(position) vec4<f32> {
    return view_proj * vec4<f32>(at, 1.0);
}
