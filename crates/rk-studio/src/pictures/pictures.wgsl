// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// Draws the 2D pictures of a game. Colours are as the screen shows them,
// times their opacity.

struct Corner {
    @location(0) at: vec2<f32>,
    @location(1) uv: vec2<f32>,
    // What it does with the picture, below.
    @location(2) does: f32,
    // Changes red, green, blue and alpha, row by row. A blur has its step
    // and its width here.
    @location(3) r: vec4<f32>,
    @location(4) g: vec4<f32>,
    @location(5) b: vec4<f32>,
    @location(6) a: vec4<f32>,
};

struct Out {
    @builtin(position) at: vec4<f32>,
    @location(0) uv: vec2<f32>,
    @location(1) @interpolate(flat) does: f32,
    @location(2) @interpolate(flat) r: vec4<f32>,
    @location(3) @interpolate(flat) g: vec4<f32>,
    @location(4) @interpolate(flat) b: vec4<f32>,
    @location(5) @interpolate(flat) a: vec4<f32>,
};

@group(0) @binding(0) var smooth_: sampler;
@group(0) @binding(1) var picture: texture_2d<f32>;

@vertex
fn vs(v: Corner) -> Out {
    return Out(vec4<f32>(v.at, 0.0, 1.0), v.uv, v.does, v.r, v.g, v.b, v.a);
}

fn linear_(c: vec3<f32>) -> vec3<f32> {
    return select(pow((c + 0.055) / 1.055, vec3<f32>(2.4)), c / 12.92, c <= vec3<f32>(0.04045));
}

fn shown(c: vec3<f32>) -> vec3<f32> {
    return select(1.055 * pow(c, vec3<f32>(1.0 / 2.4)) - 0.055, c * 12.92, c <= vec3<f32>(0.0031308));
}

@fragment
fn fs(v: Out) -> @location(0) vec4<f32> {
    let there = textureSample(picture, smooth_, v.uv);
    var c = there;
    switch u32(v.does + 0.5) {
        // As it is.
        case 0u: {}
        // Its pixels stay squares.
        case 1u: {
            let size = vec2<f32>(textureDimensions(picture));
            c = textureLoad(picture, vec2<i32>(clamp(v.uv * size, vec2<f32>(0.0), size - 1.0)), 0);
        }
        // The 3D view, which nothing shows through.
        case 2u: {
            c.a = 1.0;
        }
        // The 3D view with only characters in it. Its soft edges were mixed
        // with nothing in linear light.
        case 3u: {
            if c.a > 0.0 && c.a < 1.0 {
                c = vec4<f32>(shown(min(linear_(c.rgb) / c.a, vec3<f32>(1.0))) * c.a, c.a);
            }
        }
        // One way of a blur.
        default: {
            var sum = vec4<f32>(0.0);
            var weight = 0.0;
            let reach = i32(ceil(v.r.z * 3.0));
            for (var i = -reach; i <= reach; i++) {
                let far = f32(i) / v.r.z;
                let w = exp(-0.5 * far * far);
                sum += textureSampleLevel(picture, smooth_, v.uv + v.r.xy * f32(i), 0.0) * w;
                weight += w;
            }
            return sum / weight;
        }
    }
    return vec4<f32>(dot(v.r, c), dot(v.g, c), dot(v.b, c), dot(v.a, c));
}
