// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// ARP on a Koikatsu material. Koikatsu's shader has worked out the surface
// (`ArpSurface` in toon.wgsl), and the AiComi program of the same kind of
// surface lights it. That program reads its own material from here: the
// values are constants or `arp_material` sets them, and the textures are
// `arp_texture`, both written by aicomi.rs for the program in use.

const ARP: bool = true;

// Koikatsu's colour, for the program to take as its material's.
var<private> arp_color: vec3<f32>;

// How much of the face's normal is evened out here.
var<private> arp_front: f32;

// AC/skin_head's `n * _multiply + n * _multiply2`, along the face's axes.
fn arp_even(n: vec3<f32>) -> vec3<f32> {
    let a = m.object[0].xyz;
    let b = m.object[1].xyz;
    let c = m.object[2].xyz;
    let e = vec3<f32>(dot(a, n), dot(b, n), dot(c, n)) * vec3<f32>(1.0, 0.25, 1.5);
    return a * e.x + b * e.y + c * e.z;
}

// The part of a Koikatsu face that AiComi evens out on its own: what is seen
// from the front, up to the ears and just under the edge of the jaw. AiComi
// has it painted (`_Detail_mask_02`, blue); this is that boundary carried
// over by place and normal to the texture layout all Koikatsu faces share.
fn arp_face(uv: vec2<f32>) -> f32 {
    let at = abs(uv - vec2<f32>(0.5, 0.511)) / vec2<f32>(0.329, select(0.377, 0.281, uv.y > 0.511));
    let far = pow(pow(at.x, 2.26) + pow(at.y, 2.26), 1.0 / 2.26);
    return 1.0 - smoothstep(0.856, 1.125, far);
}

// The surface lit by AiComi's program. `surface` is the colour as if fully
// lit, and its alpha, which stays.
fn arp_lit(i: VsOut, front: bool, surface: vec4<f32>) -> vec4<f32> {
    arp_color = clamp(surface.rgb, vec3<f32>(0.0), vec3<f32>(1.0));
    var j = i;
    // Shaders without a normal map leave none.
    if (dot(arp.n, arp.n) > 0.25) {
        j.normal = arp.n;
    }
    arp_front = arp_face(i.uv0);
    arp_material();
    let lit = ac_forward(j, front).rgb + arp.glow;
    return vec4<f32>(mix(lit, arp.shine.rgb, arp.shine.a), surface.a);
}

// The tint AiComi gives a surface's shade, from the surface's own colour
// (AC/cloth's pixel program, instructions 366 to 408): its hue, more vivid
// where the colour is, and a cold white for greys. AC/hair has a colour of
// the card's in its place, which a Koikatsu card does not have.
fn arp_shade_tint(c: vec3<f32>) -> vec3<f32> {
    let hsv = rgb_to_hsv(c);
    let vivid = clamp((hsv.z * -0.400000006 + 1.20000005) * min(hsv.z * 50.0, 1.0) * (hsv.y * 0.5 + 0.5), 0.0, 1.0);
    let hue = hsv_to_rgb(vec3<f32>(fract(hsv.x + 0.99000001), vivid, 1.0));
    return mix(vec3<f32>(0.402771592, 0.653496385, 0.977401912), hue * 0.980000019, clamp(hsv.y * 2.0, 0.0, 1.0));
}

// Columns of unity_ObjectToWorld, of which the programs read the last, the
// object's place: where the world-to-object rows give zero.
fn ac_object_to_world(k: i32) -> vec4<f32> {
    let a = m.object[0];
    let b = m.object[1];
    let c = m.object[2];
    let x = cross(b.xyz, c.xyz);
    let at = -(x * a.w + cross(c.xyz, a.xyz) * b.w + cross(a.xyz, b.xyz) * c.w) / dot(a.xyz, x);
    return select(vec4<f32>(0.0), vec4<f32>(at, 1.0), k == 3);
}

fn ac_sample(t: texture_2d<f32>, slot: u32, uv: vec2<f32>, unbound: vec4<f32>) -> vec4<f32> {
    return arp_texture(slot, unbound);
}

fn ac_sample_bias(t: texture_2d<f32>, slot: u32, uv: vec2<f32>, unbound: vec4<f32>, bias: f32) -> vec4<f32> {
    return arp_texture(slot, unbound);
}

fn ac_sample_level(t: texture_2d<f32>, slot: u32, uv: vec2<f32>, unbound: vec4<f32>, level: f32) -> vec4<f32> {
    return arp_texture(slot, unbound);
}
