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
    // `fs_own`. x: 1 for a colour filter, with its exposure and blend.
    own: vec4f,
}

@group(0) @binding(0) var<uniform> fx: Fx;
@group(0) @binding(1) var main_tex: texture_2d<f32>;
@group(0) @binding(2) var other_tex: texture_2d<f32>;
@group(0) @binding(3) var depth_tex: texture_depth_2d;
@group(0) @binding(4) var samp: sampler;
@group(0) @binding(5) var lut_tex: texture_2d<f32>;
@group(0) @binding(6) var own_tex: texture_2d<f32>;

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

// Pass 2, "Main Beautify Pass (core)", with BEAUTIFY_BLOOM, _COLOR_TWEAKS,
// _EDGE_AA and _SHARPEN, and _ACES_FITTED_TONEMAP or _AGX_TONEMAP, _LUT and
// _VIGNETTING.
// This is what comes ahead of the tone curve.
fn picture(uv: vec2f, source: vec4f) -> vec3f {
    let t = fx.src.xy;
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

    let l = luma(c);
    c = pulled(c, fx.params.y);

    let contrast = clamp(fx.sharpen.w / (most - least), 0.0, 1.0);
    let flat = clamp(fx.sharpen.y / edge, 0.0, 1.0);
    let raise = clamp((l * 2.0 - least - most) * contrast * flat * fx.sharpen.x, -fx.sharpen.z, fx.sharpen.z);
    let sharpened = select(0.0, 1.0, abs(depth_left - fx.params.z) < fx.params.w);
    c *= raise * sharpened + 1.0;

    c += textureSampleLevel(other_tex, samp, uv, 0.0).rgb * fx.bloom.x;
    return c;
}

fn framed(uv: vec2f, lit: vec3f) -> vec3f {
    var c = lit;
    if fx.vignette2.w > 0.5 {
        let d = (uv - fx.vignette.xy) * vec2f(fx.vignette2.z, fx.vignette.z);
        let full = fx.vignette.w;
        let clear = clamp((dot(d, d) - full) / (fx.vignette2.x - full), 0.0, 1.0);
        let shaded = mix(fx.vignette_color.rgb, c, clamp(clear - fx.vignette2.y, 0.0, 1.0));
        c = mix(c, shaded, fx.vignette_color.a);
    }
    return c;
}

@fragment
fn fs_main(in: FxOut) -> @location(0) vec4f {
    let source = read(in.uv);
    let c = finished(lut_tex, samp, picture(in.uv, source), fx.tone, fx.boost, fx.params.x);
    return vec4f(framed(in.uv, c), source.a);
}

// The same picture for the characters that have colours of their own:
// `fx.own` says whose, and `own_tex` where they are.
@fragment
fn fs_own(in: FxOut) -> @location(0) vec4f {
    var c = picture(in.uv, read(in.uv));
    if fx.own.x > 0.5 {
        c = filtered(lut_tex, samp, c * fx.own.y, fx.own.z);
    } else {
        c = finished(lut_tex, samp, c, fx.tone, fx.boost, fx.params.x);
    }
    return vec4f(framed(in.uv, c), textureSampleLevel(own_tex, samp, in.uv, 0.0).a);
}
