// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// Makes one picture out of two, for the transitions of a game. Colours are
// as the screen shows them, times their opacity.

struct Step {
    // What it does; how far along it is; pixels to a pixel of the game's
    // own screen; how soft a shaped dissolve's edge is, from 0 to 1.
    does: f32, part: f32, unit: f32, ramp: f32,
    size: vec2<f32>, tile: vec2<f32>,
    // Whether the first picture is seen through, whether a mask comes dark
    // first, and which pattern a mask is.
    solid: f32, reverse: f32, pattern: f32, block: f32,
    // Which part of each picture shows, and where; of a mask, which part.
    crop_a: vec4<f32>,
    crop_b: vec4<f32>,
    at: vec4<f32>,
};

@group(0) @binding(0) var<uniform> s: Step;
@group(0) @binding(1) var smooth_: sampler;
@group(0) @binding(2) var a: texture_2d<f32>;
@group(0) @binding(3) var b: texture_2d<f32>;
@group(0) @binding(4) var mask: texture_2d<f32>;

@vertex
fn vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4<f32> {
    let corner = vec2<f32>(f32((i << 1u) & 2u), f32(i & 2u));
    return vec4<f32>(corner * 2.0 - 1.0, 0.0, 1.0);
}

fn from_a(uv: vec2<f32>) -> vec4<f32> {
    let c = textureSampleLevel(a, smooth_, uv, 0.0);
    return vec4<f32>(c.rgb, max(c.a, s.solid));
}

fn from_b(uv: vec2<f32>) -> vec4<f32> {
    return textureSampleLevel(b, smooth_, uv, 0.0);
}

// A picture that repeats is read again past its end.
fn fract_past(uv: vec2<f32>) -> vec2<f32> {
    return select(uv, fract(uv), s.crop_a.zw > vec2<f32>(1.0));
}

fn over(top: vec4<f32>, under: vec4<f32>) -> vec4<f32> {
    return top + under * (1.0 - top.a);
}

fn within(p: vec2<f32>, size: vec2<f32>) -> bool {
    return all(p >= vec2<f32>(0.0)) && all(p < size);
}

fn shaped(uv: vec2<f32>, pixel: vec2<f32>) -> f32 {
    // Tiles of 50 pixels, light at the left, or at the bottom right.
    let tile = fract(pixel / (50.0 * s.unit));
    var m: f32;
    if s.pattern == 1.0 {
        m = 1.0 - tile.x;
    } else if s.pattern == 2.0 {
        m = (tile.x + tile.y) * 0.5;
    } else if s.tile.x > 0.0 {
        m = textureSampleLevel(mask, smooth_, fract(pixel / (s.tile * s.unit)), 0.0).r;
    } else {
        m = textureSampleLevel(mask, smooth_, s.at.xy + uv * s.at.zw, 0.0).r;
    }
    return select(m, 1.0 - m, s.reverse > 0.0);
}

@fragment
fn fs(@builtin(position) at: vec4<f32>) -> @location(0) vec4<f32> {
    let uv = at.xy / s.size;
    switch u32(s.does) {
        // One over the other.
        case 0u: {
            return over(from_b(s.crop_b.xy + uv * s.crop_b.zw), from_a(fract_past(s.crop_a.xy + uv * s.crop_a.zw)));
        }
        case 1u: {
            return mix(from_a(uv), from_b(uv), s.part);
        }
        case 2u: {
            let gone = shaped(uv, at.xy) - 1.0 + (1.0 + s.ramp) * s.part;
            return mix(from_a(uv), from_b(uv), clamp(gone / s.ramp, 0.0, 1.0));
        }
        // The mean of each square.
        case 3u: {
            let corner = floor(at.xy / s.block) * s.block;
            var sum = vec4<f32>(0.0);
            for (var y = 0; y < 8; y++) {
                for (var x = 0; x < 8; x++) {
                    let p = corner + (vec2<f32>(f32(x), f32(y)) + 0.5) * s.block / 8.0;
                    sum += from_a(min(p, s.size - 0.5) / s.size);
                }
            }
            return sum / 64.0;
        }
        // A part of the second over a part of the first.
        case 4u: {
            var color = vec4<f32>(0.0);
            let pa = uv - s.at.xy;
            if within(pa, s.crop_a.zw) {
                color = from_a(s.crop_a.xy + pa);
            }
            let pb = uv - s.at.zw;
            if within(pb, s.crop_b.zw) {
                color = over(from_b(s.crop_b.xy + pb), color);
            }
            return color;
        }
        // The picture somewhere else; its edges go on where it left.
        default: {
            return from_a(uv - s.at.xy);
        }
    }
}
