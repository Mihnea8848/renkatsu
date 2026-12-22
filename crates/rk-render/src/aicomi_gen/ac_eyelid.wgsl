// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/eyelid, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_eyelid_icb = array<vec4<f32>, 16>(
    vec4<f32>(1.0, 0.0, 0.0, 0.0),
    vec4<f32>(9.0, 0.0, 0.0, 0.0),
    vec4<f32>(3.0, 0.0, 0.0, 0.0),
    vec4<f32>(11.0, 0.0, 0.0, 0.0),
    vec4<f32>(13.0, 0.0, 0.0, 0.0),
    vec4<f32>(5.0, 0.0, 0.0, 0.0),
    vec4<f32>(15.0, 0.0, 0.0, 0.0),
    vec4<f32>(7.0, 0.0, 0.0, 0.0),
    vec4<f32>(4.0, 0.0, 0.0, 0.0),
    vec4<f32>(12.0, 0.0, 0.0, 0.0),
    vec4<f32>(2.0, 0.0, 0.0, 0.0),
    vec4<f32>(10.0, 0.0, 0.0, 0.0),
    vec4<f32>(16.0, 0.0, 0.0, 0.0),
    vec4<f32>(8.0, 0.0, 0.0, 0.0),
    vec4<f32>(14.0, 0.0, 0.0, 0.0),
    vec4<f32>(6.0, 0.0, 0.0, 0.0),
);
fn ac_eyelid(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v4 = vec4<f32>(i.uv1, ac_view_depth(i), 0.0);
    var o0 = vec4<f32>(0.0);
    var r0 = vec4<f32>(0.0);
    var r0i = vec4<i32>(0i);
    var r1 = vec4<f32>(0.0);
    var r1i = vec4<i32>(0i);
    var r2 = vec4<f32>(0.0);
    var r2i = vec4<i32>(0i);
    var r3 = vec4<f32>(0.0);
    var r3i = vec4<i32>(0i);
    // 31: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t1 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t1.x;
    r0i.z = t1.y;
    // 32: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 33: mul r0.xyz, r0.xyzx, v1.xywx
    let t2 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 34: mul r0.w, r0.y, l(5.00000000e-01)
    let t3 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t3);
    // 35: add r0.xy, r0.z, r0.xwxx
    let t4 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    // 36: div r0.xy, r0.xyxx, v1.w
    let t5 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    // 37: mad r0.z, -r0.y, cb0[22].y, cb0[22].y
    let t6 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.z = bitcast<i32>(t6);
    // 38: mul r0.xy, r0.xyxx, cb0[22].xyxx
    let t7 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 39: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 40: movc r0.y, r0.w, r0.z, r0.y
    r0i.y = select(r0i.y, r0i.z, (r0i.w != i32(0i)));
    // 41: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t8 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 42: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 43: frc r0.y, |r0.y|
    let t9 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t9);
    // 44: movc r0.y, r0.z, r0.y, -r0.y
    let t10 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t10);
    // 45: mul r0.y, r0.y, l(4.00000000e+00)
    let t11 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t11);
    // 46: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 47: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 48: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 49: frc r0.x, |r0.x|
    let t12 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t12);
    // 50: movc r0.x, r0.z, r0.x, -r0.x
    let t13 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t13);
    // 51: mul r0.x, r0.x, l(4.00000000e+00)
    let t14 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t14);
    // 52: ftoi r0.x, r0.x
    r0i.x = i32(bitcast<f32>(r0i.x));
    // 53: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 54: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t15 = 0.0625 * ac_eyelid_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t15);
    // 55: mul_sat r0.y, cb1[3].x, l(1.00001001e+00)
    let t16 = saturate(m.ext[3].x * 1.00001);
    r0i.y = bitcast<i32>(t16);
    // 56: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 57: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 58: mad r0.yz, cb1[2].yyzy, l(0.00000000e+00, 2.39999995e-01, -2.00000003e-01, 0.00000000e+00), v4.xxyx
    let t17 = m.ext[2].yz * vec2<f32>(0.24, -0.2) + v4.xy;
    r0i.y = bitcast<i32>(t17.x);
    r0i.z = bitcast<i32>(t17.y);
    // 59: add r0.yz, r0.yyzy, l(0.00000000e+00, -1.19999997e-01, 1.00000001e-01, 0.00000000e+00)
    let t18 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(-0.12, 0.1);
    r0i.y = bitcast<i32>(t18.x);
    r0i.z = bitcast<i32>(t18.y);
    // 60: mad r1.xy, cb1[2].xwxx, l(1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00), l(7.50000000e-01, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t19 = m.ext[2].xw * vec2<f32>(0.1, -0.1) + vec2<f32>(0.75, 0.05);
    r1.x = t19.x;
    r1.y = t19.y;
    // 61: mad r0.w, r1.x, l(-2.00000000e+00), l(2.00000000e+00)
    let t20 = r1.x * -2.0 + 2.0;
    r0i.w = bitcast<i32>(t20);
    // 62: mul r1.x, r1.y, l(6.28318548e+00)
    r1.x = r1.y * 6.2831855;
    // 63: sincos r1.x, r2.x, r1.x
    let sc63_sin = sin(r1.x);
    let sc63_cos = cos(r1.x);
    r1.x = sc63_sin;
    r2.x = sc63_cos;
    // 64: add r1.y, r0.w, r0.w
    r1.y = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    // 65: add r0.w, -r0.w, l(5.00000000e-01)
    let t21 = (-bitcast<f32>(r0i.w)) + 0.5;
    r0i.w = bitcast<i32>(t21);
    // 66: mad r0.yz, r1.y, r0.yyzy, r0.w
    let t22 = r1.yy * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t22.x);
    r0i.z = bitcast<i32>(t22.y);
    // 67: add r0.yz, r0.yyzy, l(0.00000000e+00, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t23 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(-0.5, -0.5);
    r0i.y = bitcast<i32>(t23.x);
    r0i.z = bitcast<i32>(t23.y);
    // 68: mov r3.z, r1.x
    r3.z = r1.x;
    // 69: mov r3.y, r2.x
    r3.y = r2.x;
    // 70: mov r3.x, -r1.x
    r3.x = (-r1.x);
    // 71: dp2 r1.y, r0.yzyy, r3.xyxx
    r1.y = dot(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), r3.xy);
    // 72: dp2 r1.x, r0.yzyy, r3.yzyy
    r1.x = dot(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), r3.yz);
    // 73: add r0.yz, r1.xxyx, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t24 = r1.xy + vec2<f32>(0.5, 0.5);
    r0i.y = bitcast<i32>(t24.x);
    r0i.z = bitcast<i32>(t24.y);
    // 74: sample_b_indexable(texture2d) r0.y, r0.yzyy, t0.xyzw, s0, l(-3.00000000e+00)
    let t25 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0), -3.0).y;
    r0i.y = bitcast<i32>(t25);
    // 75: min r0.x, r0.x, r0.y
    let t26 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t26);
    // 76: add r0.y, v4.z, -cb0[21].y
    let t27 = v4.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r0i.y = bitcast<i32>(t27);
    // 77: mul_sat r0.y, r0.y, l(8.33333358e-02)
    let t28 = saturate(bitcast<f32>(r0i.y) * 0.083333336);
    r0i.y = bitcast<i32>(t28);
    // 78: add r0.y, -r0.y, l(1.00000000e+00)
    let t29 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t29);
    // 79: mul r0.x, r0.y, r0.x
    let t30 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t30);
    // 80: mov_sat r0.y, cb0[58].x
    let t31 = saturate(vec4<f32>(0.0).x);
    r0i.y = bitcast<i32>(t31);
    // 81: mad r0.y, r0.y, l(-2.00000000e+00), l(1.00000000e+00)
    let t32 = bitcast<f32>(r0i.y) * -2.0 + 1.0;
    r0i.y = bitcast<i32>(t32);
    // 82: min r0.x, r0.y, r0.x
    let t33 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t33);
    // 83: add r0.y, -r0.x, l(1.00000000e+00)
    let t34 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.y = bitcast<i32>(t34);
    // 84: mov_sat r1.xyz, cb1[1].xyzx
    let t35 = saturate(m.ext[1].xyz);
    r1.x = t35.x;
    r1.y = t35.y;
    r1.z = t35.z;
    // 85: mad o0.xyz, r1.xyzx, r0.x, r0.y
    let t36 = r1.xyz * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    o0.x = t36.x;
    o0.y = t36.y;
    o0.z = t36.z;
    // 86: mov o0.w, r0.x
    let t37 = bitcast<f32>(r0i.x);
    o0.w = t37;
    // 87: mov oDepth, v0.z
    // 88: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    let c = ac_eyelid(i, front, ac_main_shadow(i));
    return vec4<f32>(mix(vec3<f32>(1.0), c.rgb, c.a), c.a);
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    return v.pos;
}

// AC/eyelid, the line pass, pixel program.
const ac_eyelid_line_icb = array<vec4<f32>, 16>(
    vec4<f32>(1.0, 0.0, 0.0, 0.0),
    vec4<f32>(9.0, 0.0, 0.0, 0.0),
    vec4<f32>(3.0, 0.0, 0.0, 0.0),
    vec4<f32>(11.0, 0.0, 0.0, 0.0),
    vec4<f32>(13.0, 0.0, 0.0, 0.0),
    vec4<f32>(5.0, 0.0, 0.0, 0.0),
    vec4<f32>(15.0, 0.0, 0.0, 0.0),
    vec4<f32>(7.0, 0.0, 0.0, 0.0),
    vec4<f32>(4.0, 0.0, 0.0, 0.0),
    vec4<f32>(12.0, 0.0, 0.0, 0.0),
    vec4<f32>(2.0, 0.0, 0.0, 0.0),
    vec4<f32>(10.0, 0.0, 0.0, 0.0),
    vec4<f32>(16.0, 0.0, 0.0, 0.0),
    vec4<f32>(8.0, 0.0, 0.0, 0.0),
    vec4<f32>(14.0, 0.0, 0.0, 0.0),
    vec4<f32>(6.0, 0.0, 0.0, 0.0),
);
fn ac_eyelid_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v4 = vec4<f32>(i.uv1, 0.0, 0.0);
    var o0 = vec4<f32>(0.0);
    var r0 = vec4<f32>(0.0);
    var r0i = vec4<i32>(0i);
    var r1 = vec4<f32>(0.0);
    var r1i = vec4<i32>(0i);
    var r2 = vec4<f32>(0.0);
    var r2i = vec4<i32>(0i);
    var r3 = vec4<f32>(0.0);
    var r3i = vec4<i32>(0i);
    // 29: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t1 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t1.x;
    r0i.z = t1.y;
    // 30: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 31: mul r0.xyz, r0.xyzx, v1.xywx
    let t2 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 32: mul r0.w, r0.y, l(5.00000000e-01)
    let t3 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t3);
    // 33: add r0.xy, r0.z, r0.xwxx
    let t4 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    // 34: div r0.xy, r0.xyxx, v1.w
    let t5 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    // 35: mad r0.z, -r0.y, cb0[22].y, cb0[22].y
    let t6 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.z = bitcast<i32>(t6);
    // 36: mul r0.xy, r0.xyxx, cb0[22].xyxx
    let t7 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 37: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 38: movc r0.y, r0.w, r0.z, r0.y
    r0i.y = select(r0i.y, r0i.z, (r0i.w != i32(0i)));
    // 39: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t8 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 40: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 41: frc r0.y, |r0.y|
    let t9 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t9);
    // 42: movc r0.y, r0.z, r0.y, -r0.y
    let t10 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t10);
    // 43: mul r0.y, r0.y, l(4.00000000e+00)
    let t11 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t11);
    // 44: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 45: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 46: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 47: frc r0.x, |r0.x|
    let t12 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t12);
    // 48: movc r0.x, r0.z, r0.x, -r0.x
    let t13 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t13);
    // 49: mul r0.x, r0.x, l(4.00000000e+00)
    let t14 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t14);
    // 50: ftoi r0.x, r0.x
    r0i.x = i32(bitcast<f32>(r0i.x));
    // 51: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 52: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t15 = 0.0625 * ac_eyelid_line_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t15);
    // 53: mul_sat r0.y, cb1[3].x, l(1.00001001e+00)
    let t16 = saturate(m.ext[3].x * 1.00001);
    r0i.y = bitcast<i32>(t16);
    // 54: ge r0.x, r0.y, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 55: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 56: mad r0.yz, cb1[2].yyzy, l(0.00000000e+00, 2.39999995e-01, -2.00000003e-01, 0.00000000e+00), v4.xxyx
    let t17 = m.ext[2].yz * vec2<f32>(0.24, -0.2) + v4.xy;
    r0i.y = bitcast<i32>(t17.x);
    r0i.z = bitcast<i32>(t17.y);
    // 57: add r0.yz, r0.yyzy, l(0.00000000e+00, -1.19999997e-01, 1.00000001e-01, 0.00000000e+00)
    let t18 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(-0.12, 0.1);
    r0i.y = bitcast<i32>(t18.x);
    r0i.z = bitcast<i32>(t18.y);
    // 58: mad r1.xy, cb1[2].xwxx, l(1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00), l(7.50000000e-01, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t19 = m.ext[2].xw * vec2<f32>(0.1, -0.1) + vec2<f32>(0.75, 0.05);
    r1.x = t19.x;
    r1.y = t19.y;
    // 59: mad r0.w, r1.x, l(-2.00000000e+00), l(2.00000000e+00)
    let t20 = r1.x * -2.0 + 2.0;
    r0i.w = bitcast<i32>(t20);
    // 60: mul r1.x, r1.y, l(6.28318548e+00)
    r1.x = r1.y * 6.2831855;
    // 61: sincos r1.x, r2.x, r1.x
    let sc61_sin = sin(r1.x);
    let sc61_cos = cos(r1.x);
    r1.x = sc61_sin;
    r2.x = sc61_cos;
    // 62: add r1.y, r0.w, r0.w
    r1.y = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    // 63: add r0.w, -r0.w, l(5.00000000e-01)
    let t21 = (-bitcast<f32>(r0i.w)) + 0.5;
    r0i.w = bitcast<i32>(t21);
    // 64: mad r0.yz, r1.y, r0.yyzy, r0.w
    let t22 = r1.yy * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t22.x);
    r0i.z = bitcast<i32>(t22.y);
    // 65: add r0.yz, r0.yyzy, l(0.00000000e+00, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t23 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(-0.5, -0.5);
    r0i.y = bitcast<i32>(t23.x);
    r0i.z = bitcast<i32>(t23.y);
    // 66: mov r3.z, r1.x
    r3.z = r1.x;
    // 67: mov r3.y, r2.x
    r3.y = r2.x;
    // 68: mov r3.x, -r1.x
    r3.x = (-r1.x);
    // 69: dp2 r1.y, r0.yzyy, r3.xyxx
    r1.y = dot(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), r3.xy);
    // 70: dp2 r1.x, r0.yzyy, r3.yzyy
    r1.x = dot(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), r3.yz);
    // 71: add r0.yz, r1.xxyx, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t24 = r1.xy + vec2<f32>(0.5, 0.5);
    r0i.y = bitcast<i32>(t24.x);
    r0i.z = bitcast<i32>(t24.y);
    // 72: sample_b_indexable(texture2d) r0.y, r0.yzyy, t0.yxzw, s0, l(-3.00000000e+00)
    let t25 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0), -3.0).x;
    r0i.y = bitcast<i32>(t25);
    // 73: min o0.w, r0.x, r0.y
    let t26 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    o0.w = t26;
    // 74: mov_sat r0.x, cb0[58].x
    let t27 = saturate(vec4<f32>(0.0).x);
    r0i.x = bitcast<i32>(t27);
    // 75: add r0.yzw, cb0[59].xxyz, -cb1[0].xxyz
    let t28 = vec4<f32>(0.0).xyz + (-m.ext[0].xyz);
    r0i.y = bitcast<i32>(t28.x);
    r0i.z = bitcast<i32>(t28.y);
    r0i.w = bitcast<i32>(t28.z);
    // 76: mad o0.xyz, r0.x, r0.yzwy, cb1[0].xyzx
    let t29 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + m.ext[0].xyz;
    o0.x = t29.x;
    o0.y = t29.y;
    o0.z = t29.z;
    // 77: ret
    return o0;
}

// Its caster cuts nothing.
fn ac_cut(i: VsOut) {
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    let c = ac_eyelid_line(i, false, ac_main_shadow(i));
    if (c.a < 0.5) { discard; }
    return c;
}
