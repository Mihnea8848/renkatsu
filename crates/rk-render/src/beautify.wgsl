// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AiComi's screen effects: `Hidden/Kronnect/Beautify` as the game compiled
// it. Each function follows the pass named above it. The game's rows count
// from the bottom and ours from the top, so its "up" is minus v here.

struct Fx {
    // xy: texel size of the pass's source. zw: which way a blur goes.
    src: vec4f,
    // Camera near and far, the game camera's far, free.
    depth: vec4f,
    // _Sharpen: strength, depth threshold, clamp, relaxation.
    sharpen: vec4f,
    // _Params: sepia, daltonize, middle and half of the sharpened depths.
    params: vec4f,
    // _AntialiasData: strength, depth threshold, depth attenuation, spread.
    antialias: vec4f,
    // _Bloom.x and .w: intensity and threshold. y: the brightest a pixel
    // counts. z: 1 when the threshold works on the brightest channel.
    bloom: vec4f,
    // _BloomDepthThreshold, _BloomNearThreshold, _BloomSpread, free.
    bloom2: vec4f,
    // _FXColor: exposure before and brightness after the tone curve, the
    // brightest input, how much of the colour table.
    tone: vec4f,
    // _ColorBoost.xyz: brightness, contrast, saturation. w: the AgX curve's
    // gamma, or 0 for the fitted ACES curve.
    boost: vec4f,
    // _VignettingData: centre, height scale and where it is full. The
    // centre's v counts from the top.
    vignette: vec4f,
    // Where the vignette starts, its fade, the width scale, 1 when it is on.
    vignette2: vec4f,
    // _Vignetting: its colour, linear.
    vignette_color: vec4f,
}

@group(0) @binding(0) var<uniform> fx: Fx;
@group(0) @binding(1) var main_tex: texture_2d<f32>;
@group(0) @binding(2) var other_tex: texture_2d<f32>;
@group(0) @binding(3) var depth_tex: texture_depth_2d;
@group(0) @binding(4) var samp: sampler;
@group(0) @binding(5) var lut_tex: texture_2d<f32>;

struct FxOut {
    @builtin(position) pos: vec4f,
    @location(0) uv: vec2f,
}

@vertex
fn vs_fx(@builtin(vertex_index) i: u32) -> FxOut {
    let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
    var out: FxOut;
    out.pos = vec4f(p * 2.0 - 1.0, 0.0, 1.0);
    out.uv = vec2f(p.x, 1.0 - p.y);
    return out;
}

fn read(uv: vec2f) -> vec4f {
    return textureSampleLevel(main_tex, samp, uv, 0.0);
}

fn luma(c: vec3f) -> f32 {
    return dot(c, vec3f(0.299, 0.587, 0.114));
}

fn brightest(c: vec3f) -> f32 {
    return max(c.r, max(c.g, c.b));
}

// Linear01Depth: eye depth over the game camera's far plane. Where nothing
// was drawn it is 1.
fn depth01(uv: vec2f) -> f32 {
    let size = vec2i(textureDimensions(depth_tex));
    let p = clamp(vec2i(floor(uv * vec2f(size))), vec2i(0), size - vec2i(1));
    let z = textureLoad(depth_tex, p, 0);
    if z >= 1.0 {
        return 1.0;
    }
    let near = fx.depth.x;
    let far = fx.depth.y;
    return near * far / (far - z * (far - near)) / fx.depth.z;
}

// ---- Bloom ----

struct Weighted {
    sum: vec4f,
    weight: f32,
}

// One tap of the averages that keep single bright pixels from flickering:
// the brighter it is, the less it counts.
fn tap(at: Weighted, c: vec4f) -> Weighted {
    let w = 1.0 / (c.a + 1.0);
    return Weighted(at.sum + c * w, at.weight + w);
}

fn bright(uv: vec2f, atten: f32) -> vec4f {
    let c = clamp(read(uv).rgb, vec3f(0.0), vec3f(fx.bloom.y)) * atten;
    return vec4f(c, brightest(c));
}

// Pass 10, "Bloom extract luminance with antiflicker", with
// BEAUTIFY_BLOOM_USE_DEPTH, with and without BEAUTIFY_BLOOM_PROP_THRESHOLDING.
@fragment
fn fs_bright(in: FxOut) -> @location(0) vec4f {
    let t = fx.src.xy;
    let depth = depth01(in.uv);
    let atten = max(1.0 - depth * fx.bloom2.x, 0.0) * min(depth / fx.bloom2.y, 1.0);
    var a = Weighted(vec4f(0.0), 0.0);
    a = tap(a, bright(in.uv + vec2f(t.x, 0.0), atten));
    a = tap(a, bright(in.uv - vec2f(0.0, t.y), atten));
    a = tap(a, bright(in.uv - vec2f(t.x, 0.0), atten));
    a = tap(a, bright(in.uv + vec2f(0.0, t.y), atten));
    let threshold = fx.bloom.w;
    let c = a.sum / a.weight;
    if fx.bloom.z < 0.5 {
        return vec4f(max(c.rgb - threshold, vec3f(0.0)), c.a);
    }
    let knee = clamp(c.a - threshold * 0.5, 0.0, threshold);
    let soft = knee * knee * 0.5 / (threshold + 1e-4);
    let k = max(soft, c.a - threshold) / max(c.a, 1e-4);
    return vec4f(c.rgb * k, c.a);
}

fn around(uv: vec2f) -> vec4f {
    let t = fx.src.xy;
    var a = Weighted(vec4f(0.0), 0.0);
    a = tap(a, read(uv + vec2f(t.x, 0.0)));
    a = tap(a, read(uv - vec2f(0.0, t.y)));
    a = tap(a, read(uv - vec2f(t.x, 0.0)));
    a = tap(a, read(uv + vec2f(0.0, t.y)));
    return a.sum / a.weight;
}

// Pass 8, "Resample".
@fragment
fn fs_down(in: FxOut) -> @location(0) vec4f {
    return around(in.uv);
}

// Passes 5 and 6, "Blur horizontally" and "Blur vertically".
@fragment
fn fs_blur(in: FxOut) -> @location(0) vec4f {
    let step = fx.src.xy * fx.src.zw;
    let near = step * 1.3846154;
    let far = step * 3.2307692;
    return read(in.uv) * 0.22702703
        + (read(in.uv - near) + read(in.uv + near)) * 0.31621623
        + (read(in.uv - far) + read(in.uv + far)) * 0.07027027;
}

// Pass 9, "Combine resample": the smaller picture over the next larger one.
@fragment
fn fs_combine(in: FxOut) -> @location(0) vec4f {
    let small = around(in.uv);
    let large = textureSampleLevel(other_tex, samp, in.uv, 0.0);
    let spread = fx.bloom2.z;
    if spread <= 0.5 {
        return large + small * (spread * 2.0);
    }
    return mix(large + small, small, spread * 2.0 - 1.0);
}

// ---- The picture ----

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
fn table(c: vec3f) -> vec3f {
    let size = vec2f(textureDimensions(lut_tex));
    let last = size.y - 1.0;
    let g = clamp(c, vec3f(0.0), vec3f(1.0)) * last;
    let slice = floor(g.b);
    let across = (g.r + 0.5) / size.x;
    let v = (g.g + 0.5) / size.y;
    let low = textureSampleLevel(lut_tex, samp, vec2f(across + slice / size.y, v), 0.0).rgb;
    let high = textureSampleLevel(lut_tex, samp, vec2f(across + (slice + 1.0) / size.y, v), 0.0).rgb;
    return mix(low, high, g.b - slice);
}

// Pass 2, "Main Beautify Pass (core)", with BEAUTIFY_BLOOM, _COLOR_TWEAKS,
// _EDGE_AA and _SHARPEN, and _ACES_FITTED_TONEMAP or _AGX_TONEMAP, _LUT and
// _VIGNETTING.
@fragment
fn fs_main(in: FxOut) -> @location(0) vec4f {
    let uv = in.uv;
    let t = fx.src.xy;
    let source = read(uv);
    let right = vec2f(t.x, 0.0);
    let up = vec2f(0.0, -t.y);
    let depth_down = depth01(uv - up);
    let depth_left = depth01(uv - right);
    let depth_right = depth01(uv + right);
    let depth_up = depth01(uv + up);
    let deepest = max(max(depth_down, depth_up), max(depth_left, depth_right));
    let nearest = min(min(depth_down, depth_up), min(depth_left, depth_right));
    let edge = deepest - nearest + 1e-6;
    let down_luma = luma(read(uv - up).rgb);
    let left_luma = luma(read(uv - right).rgb);
    let right_luma = luma(read(uv + right).rgb);
    let up_luma = luma(read(uv + up).rgb);
    let most = max(max(up_luma, down_luma), max(left_luma, right_luma));
    let least = min(min(up_luma, down_luma), min(left_luma, right_luma)) - 1e-6;

    // Edges between depths are smoothed along the edge.
    var c: vec3f;
    if edge > fx.antialias.y {
        let limit = vec2f(fx.antialias.w);
        let pull = vec2f(up_luma - down_luma, left_luma - right_luma) * fx.antialias.x;
        let fade = 1.0 - clamp(depth_up * fx.antialias.z, 0.0, 1.0);
        let along = clamp(pull, -limit, limit) * fade * vec2f(t.x, -t.y);
        let close = read(uv - along * 0.166667).rgb + read(uv + along * 0.166667).rgb;
        let wide = (close + read(uv - along * 0.5).rgb + read(uv + along * 0.5).rgb) * 0.25;
        let l = luma(wide);
        c = select(wide, close * 0.5, l < least || l > most);
    } else {
        c = clamp(source.rgb, vec3f(0.0), vec3f(fx.tone.z));
    }

    // Pull the colours apart, brightness kept.
    let l = luma(c);
    let rest = 1.0 - clamp(c, vec3f(0.0), vec3f(1.0));
    c *= 1.0 + c * rest.yxx * rest.zzy * fx.params.y;
    c *= l / (luma(c) + 1e-4);

    let contrast = clamp(fx.sharpen.w / (most - least), 0.0, 1.0);
    let flat = clamp(fx.sharpen.y / edge, 0.0, 1.0);
    let raise = clamp((l * 2.0 - least - most) * contrast * flat * fx.sharpen.x, -fx.sharpen.z, fx.sharpen.z);
    let sharpened = select(0.0, 1.0, abs(depth_left - fx.params.z) < fx.params.w);
    c *= raise * sharpened + 1.0;

    c += textureSampleLevel(other_tex, samp, uv, 0.0).rgb * fx.bloom.x;

    c *= fx.tone.x;
    if fx.boost.w > 0.0 {
        c = clamp(agx(c, fx.boost.w) * fx.tone.y, vec3f(0.0), vec3f(1.0));
    } else {
        c = fitted_aces(c) * fx.tone.y;
    }
    if fx.tone.w > 0.0 {
        let g = to_gamma(c);
        c = to_linear(mix(g, table(g), fx.tone.w));
    }

    let sepia = vec3f(
        dot(c, vec3f(0.393, 0.769, 0.189)),
        dot(c, vec3f(0.349, 0.686, 0.168)),
        dot(c, vec3f(0.272, 0.534, 0.131)),
    );
    c = mix(c, sepia, fx.params.x);
    let vivid = clamp(brightest(c) - min(c.r, min(c.g, c.b)), 0.0, 1.0);
    c *= 1.0 + (1.0 - vivid) * fx.boost.z * (c - luma(c));
    c = ((c - 0.5) * fx.boost.y + 0.5) * fx.boost.x;

    if fx.vignette2.w > 0.5 {
        let d = (uv - fx.vignette.xy) * vec2f(fx.vignette2.z, fx.vignette.z);
        let full = fx.vignette.w;
        let clear = clamp((dot(d, d) - full) / (fx.vignette2.x - full), 0.0, 1.0);
        let shaded = mix(fx.vignette_color.rgb, c, clamp(clear - fx.vignette2.y, 0.0, 1.0));
        c = mix(c, shaded, fx.vignette_color.a);
    }
    return vec4f(c, source.a);
}
