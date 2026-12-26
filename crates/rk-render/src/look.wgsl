// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// How each game finishes its colours: CharaStudio's colour filter and
// AiComi's tone curve. effects.wgsl and beautify.wgsl both have it, as a
// character keeps its own game's in either pipeline.

fn luma(c: vec3f) -> f32 {
    return dot(c, vec3f(0.299, 0.587, 0.114));
}

fn brightest(c: vec3f) -> f32 {
    return max(c.r, max(c.g, c.b));
}

// ---- Amplify Color ----

// A texel of the blend cache. Hidden/Amplify Color/BlendCache (program 0)
// fades the table to the neutral one (CreateDefaultLut, bytes cut down)
// by the blend amount, into an eight bit target.
fn blend_texel(lut: texture_2d<f32>, blend: f32, p: vec2i, size: vec2i) -> vec3f {
    let q = vec2u(clamp(p, vec2i(0), size - 1));
    let table = textureLoad(lut, q, 0).rgb;
    let neutral = vec3f(vec3u(q.x % 32u, q.y, q.x / 32u) * 255u / 31u) / 255.0;
    return floor((table + blend * (neutral - table)) * 255.0 + 0.5) / 255.0;
}

// The blend cache read with its bilinear, clamped sampler.
fn blend_cache(lut: texture_2d<f32>, blend: f32, uv: vec2f) -> vec3f {
    let size = vec2i(textureDimensions(lut));
    let p = uv * vec2f(size) - 0.5;
    let p0 = floor(p);
    let w = p - p0;
    let i = vec2i(p0);
    let low = mix(blend_texel(lut, blend, i, size), blend_texel(lut, blend, i + vec2i(1, 0), size), w.x);
    let high = mix(blend_texel(lut, blend, i + vec2i(0, 1), size), blend_texel(lut, blend, i + vec2i(1, 1), size), w.x);
    return mix(low, high, w.y);
}

// Hidden/Amplify Color/Base: a linear colour looked up in the 32-slice
// table, in gamma space.
fn filtered(lut: texture_2d<f32>, samp: sampler, c: vec3f, blend: f32) -> vec3f {
    let lin = max(c, vec3f(0.0));
    let g = saturate(pow(lin, vec3f(0.416666657)) * 1.055 - 0.055);
    let blue = g.b * 31.0;
    let f = fract(blue);
    let slice = blue - f;
    let uv0 = vec2f(g.r * 0.0302734375 + 0.00048828125 + slice * 0.03125, g.g * 0.96875 + 0.015625);
    var a: vec3f;
    var b: vec3f;
    if blend == 0.0 {
        a = textureSampleLevel(lut, samp, uv0, 0.0).rgb;
        b = textureSampleLevel(lut, samp, uv0 + vec2f(0.03125, 0.0), 0.0).rgb;
    } else {
        a = blend_cache(lut, blend, uv0);
        b = blend_cache(lut, blend, uv0 + vec2f(0.03125, 0.0));
    }
    let t = mix(a, b, f);
    return t * (t * (t * 0.305306017 + 0.682171106) + 0.0125228781);
}

// ---- Beautify ----

// The colours pulled apart by `amount`, brightness kept.
fn pulled(from_: vec3f, amount: f32) -> vec3f {
    var c = from_;
    let l = luma(c);
    let rest = 1.0 - clamp(c, vec3f(0.0), vec3f(1.0));
    c *= 1.0 + c * rest.yxx * rest.zzy * amount;
    c *= l / (luma(c) + 1e-4);
    return c;
}

fn fitted_aces(c: vec3f) -> vec3f {
    let v = vec3f(
        dot(vec3f(0.59719002, 0.35457998, 0.04823), c),
        dot(vec3f(0.076, 0.90833998, 0.01566), c),
        dot(vec3f(0.0284, 0.13383, 0.83776998), c),
    );
    let w = (v * (v + 0.024578599) - 9.0537003e-05) / (v * (v * 0.98372901 + 0.432951) + 0.23808099);
    return vec3f(
        dot(vec3f(1.60475, -0.53108001, -0.07367), w),
        dot(vec3f(-0.10208, 1.10813, -0.00605), w),
        dot(vec3f(-0.00327, -0.07276, 1.07602), w),
    );
}

fn agx(c: vec3f, gamma: f32) -> vec3f {
    let v = vec3f(
        dot(vec3f(0.84247905, 0.078433603, 0.079223745), c),
        dot(vec3f(0.042328242, 0.87846863, 0.079166129), c),
        dot(vec3f(0.042375654, 0.078433603, 0.879143), c),
    );
    // The floor stands for the logarithm of black, which the clamp catches.
    let stops = clamp(log2(max(v, vec3f(1e-12))), vec3f(-12.47393), vec3f(4.0260692)) + 12.47393;
    let x = stops * 0.060606066;
    let x2 = x * x;
    let x4 = x2 * x2;
    let y = 15.5 * x4 * x2 - 40.14 * x4 * x + 31.96 * x4 - 6.868 * x2 * x + 0.4298 * x2
        + 0.0072181821 * stops - 0.00232;
    let w = vec3f(
        dot(vec3f(1.196879, -0.098020881, -0.099029742), y),
        dot(vec3f(-0.052896854, 1.1519032, -0.098961174), y),
        dot(vec3f(-0.052971635, -0.098043449, 1.1510737), y),
    );
    return pow(max(w, vec3f(0.0)), vec3f(gamma));
}

fn to_gamma(c: vec3f) -> vec3f {
    let high = pow(max(c, vec3f(1e-9)), vec3f(0.41666666)) * 1.055 - 0.055;
    return select(high, c * 12.92321, c <= vec3f(0.0031308));
}

fn to_linear(c: vec3f) -> vec3f {
    let high = pow(abs(c + 0.055) * 0.94786733, vec3f(2.4));
    return select(high, c * 0.077399381, c <= vec3f(0.04045));
}

// The table is a strip of slices: red across a slice, green up it and blue
// from slice to slice. Our images keep the game's rows, bottom first.
fn table(lut: texture_2d<f32>, samp: sampler, c: vec3f) -> vec3f {
    let size = vec2f(textureDimensions(lut));
    let last = size.y - 1.0;
    let g = clamp(c, vec3f(0.0), vec3f(1.0)) * last;
    let slice = floor(g.b);
    let across = (g.r + 0.5) / size.x;
    let v = (g.g + 0.5) / size.y;
    let low = textureSampleLevel(lut, samp, vec2f(across + slice / size.y, v), 0.0).rgb;
    let high = textureSampleLevel(lut, samp, vec2f(across + (slice + 1.0) / size.y, v), 0.0).rgb;
    return mix(low, high, g.b - slice);
}

// The tone curve and the colour steps after it. `tone` and `boost` are
// beautify.wgsl's.
fn finished(lut: texture_2d<f32>, samp: sampler, lit: vec3f, tone: vec4f, boost: vec4f, old: f32) -> vec3f {
    var c = lit * tone.x;
    if boost.w > 0.0 {
        c = clamp(agx(c, boost.w) * tone.y, vec3f(0.0), vec3f(1.0));
    } else {
        c = fitted_aces(c) * tone.y;
    }
    if tone.w > 0.0 {
        let g = to_gamma(c);
        c = to_linear(mix(g, table(lut, samp, g), tone.w));
    }
    let sepia = vec3f(
        dot(c, vec3f(0.393, 0.769, 0.189)),
        dot(c, vec3f(0.349, 0.686, 0.168)),
        dot(c, vec3f(0.272, 0.534, 0.131)),
    );
    c = mix(c, sepia, old);
    let vivid = clamp(brightest(c) - min(c.r, min(c.g, c.b)), 0.0, 1.0);
    c *= 1.0 + (1.0 - vivid) * boost.z * (c - luma(c));
    return ((c - 0.5) * boost.y + 0.5) * boost.x;
}
