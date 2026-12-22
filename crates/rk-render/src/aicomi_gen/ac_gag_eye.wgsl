// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/sub/texture_animation, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

fn ac_gag_eye(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v2 = vec4<f32>(i.world, 1.0);
    let v3 = vec4<f32>(i.tangent, 0.0);
    let v4 = vec4<f32>(i.normal, 0.0);
    let v5 = vec4<f32>(i.bitangent, 0.0);
    let v6 = vec4<f32>(i.uv0, i.uv1);
    let v7 = i.color;
    var o0 = vec4<f32>(0.0);
    var r0 = vec4<f32>(0.0);
    var r0i = vec4<i32>(0i);
    var r1 = vec4<f32>(0.0);
    var r1i = vec4<i32>(0i);
    var r2 = vec4<f32>(0.0);
    var r2i = vec4<i32>(0i);
    var r3 = vec4<f32>(0.0);
    var r3i = vec4<i32>(0i);
    var r4 = vec4<f32>(0.0);
    var r4i = vec4<i32>(0i);
    var r5 = vec4<f32>(0.0);
    var r5i = vec4<i32>(0i);
    // 17: mov r0.x, v3.x
    r0i.x = bitcast<i32>(v3.x);
    // 18: mov r0.y, v5.x
    r0.y = v5.x;
    // 19: mov r0.z, v4.x
    r0.z = v4.x;
    // 20: mov r1.x, v3.y
    r1i.x = bitcast<i32>(v3.y);
    // 21: mov r1.y, v5.y
    r1.y = v5.y;
    // 22: mov r1.z, v4.y
    r1i.z = bitcast<i32>(v4.y);
    // 23: add r2.xyz, -v2.xyzx, cb0[20].xyzx
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r2.x = t1.x;
    r2.y = t1.y;
    r2.z = t1.z;
    // 24: mul r1.xyz, r1.xyzx, r2.y
    let t2 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * r2.yyy;
    r1i.x = bitcast<i32>(t2.x);
    r1.y = t2.y;
    r1i.z = bitcast<i32>(t2.z);
    // 25: mad r0.xyz, r0.xyzx, r2.x, r1.xyzx
    let t3 = vec3<f32>(bitcast<f32>(r0i.x), r0.y, r0.z) * r2.xxx + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t3.x);
    r0.y = t3.y;
    r0.z = t3.z;
    // 26: mov r1.x, v3.z
    r1i.x = bitcast<i32>(v3.z);
    // 27: mov r1.y, v5.z
    r1.y = v5.z;
    // 28: mov r1.z, v4.z
    r1i.z = bitcast<i32>(v4.z);
    // 29: mad r0.xyz, r1.xyzx, r2.z, r0.xyzx
    let t4 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * r2.zzz + vec3<f32>(bitcast<f32>(r0i.x), r0.y, r0.z);
    r0i.x = bitcast<i32>(t4.x);
    r0.y = t4.y;
    r0.z = t4.z;
    // 30: dp3 r0.w, r0.xyzx, r0.xyzx
    r0.w = dot(vec3<f32>(bitcast<f32>(r0i.x), r0.y, r0.z), vec3<f32>(bitcast<f32>(r0i.x), r0.y, r0.z));
    // 31: max r0.w, r0.w, l(1.17549435e-38)
    r0.w = max(r0.w, 1.1754944e-38);
    // 32: rsq r0.w, r0.w
    r0.w = inverseSqrt(r0.w);
    // 33: mul r0.xyz, r0.w, r0.xyzx
    let t5 = r0.www * vec3<f32>(bitcast<f32>(r0i.x), r0.y, r0.z);
    r0i.x = bitcast<i32>(t5.x);
    r0.y = t5.y;
    r0.z = t5.z;
    // 34: dp3 r0.w, r0.xyzx, r0.xyzx
    r0.w = dot(vec3<f32>(bitcast<f32>(r0i.x), r0.y, r0.z), vec3<f32>(bitcast<f32>(r0i.x), r0.y, r0.z));
    // 35: rsq r0.w, r0.w
    r0.w = inverseSqrt(r0.w);
    // 36: mul r0.xy, r0.w, r0.xyxx
    let t6 = r0.ww * vec2<f32>(bitcast<f32>(r0i.x), r0.y);
    r0i.x = bitcast<i32>(t6.x);
    r0.y = t6.y;
    // 37: mad r0.z, r0.z, r0.w, l(4.19999987e-01)
    r0.z = r0.z * r0.w + 0.42;
    // 38: div r0.xy, r0.xyxx, r0.z
    let t7 = vec2<f32>(bitcast<f32>(r0i.x), r0.y) / r0.zz;
    r0i.x = bitcast<i32>(t7.x);
    r0.y = t7.y;
    // 39: mul r0.zw, cb0[19].x, cb1[3].yyyz
    let t8 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).xx * m.ext[3].yz;
    r0.z = t8.x;
    r0.w = t8.y;
    // 40: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 6.28318548e+00, 1.00000000e+01)
    let t9 = r0.zw * vec2<f32>(6.2831855, 10.0);
    r0.z = t9.x;
    r0.w = t9.y;
    // 41: sincos r0.w, null, r0.w
    let sc41_sin = sin(r0.w);
    r0.w = sc41_sin;
    // 42: sincos r1.x, r2.x, r0.z
    let sc42_sin = sin(r0.z);
    let sc42_cos = cos(r0.z);
    let t10 = sc42_sin;
    r1i.x = bitcast<i32>(t10);
    r2.x = sc42_cos;
    // 43: add r0.z, r0.w, l(1.00000000e+00)
    r0.z = r0.w + 1.0;
    // 44: mul r0.z, r0.z, cb1[3].w
    r0.z = r0.z * m.ext[3].w;
    // 45: mad r0.z, r0.z, l(3.00000000e+00), l(1.00000000e+00)
    r0.z = r0.z * 3.0 + 1.0;
    // 46: mul r0.w, r0.z, l(-5.00000000e-01)
    r0.w = r0.z * -0.5;
    // 47: mad r0.zw, v6.xxxy, r0.z, r0.w
    let t11 = v6.xy * r0.zz + r0.ww;
    r0.z = t11.x;
    r0.w = t11.y;
    // 48: mul r1.y, cb0[19].x, cb1[4].x
    r1.y = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * m.ext[4].x;
    // 49: mul r1.y, r1.y, l(6.28318548e+00)
    r1.y = r1.y * 6.2831855;
    // 50: sincos r3.x, r4.x, r1.y
    let sc50_sin = sin(r1.y);
    let sc50_cos = cos(r1.y);
    r3.x = sc50_sin;
    let t12 = sc50_cos;
    r4i.x = bitcast<i32>(t12);
    // 51: mov r5.z, r3.x
    r5.z = r3.x;
    // 52: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 53: mov r5.x, -r3.x
    r5.x = (-r3.x);
    // 54: dp2 r3.y, r0.zwzz, r5.xyxx
    r3.y = dot(r0.zw, vec2<f32>(r5.x, bitcast<f32>(r5i.y)));
    // 55: dp2 r3.x, r0.zwzz, r5.yzyy
    r3.x = dot(r0.zw, vec2<f32>(bitcast<f32>(r5i.y), r5.z));
    // 56: mad r0.zw, r0.xxxy, l(0.00000000e+00, 0.00000000e+00, -9.99999940e-02, -9.99999940e-02), r3.xxxy
    let t13 = vec2<f32>(bitcast<f32>(r0i.x), r0.y) * vec2<f32>(-0.099999994, -0.099999994) + r3.xy;
    r0.z = t13.x;
    r0.w = t13.y;
    // 57: add_sat r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t14 = saturate(r0.zw + vec2<f32>(0.5, 0.5));
    r0.z = t14.x;
    r0.w = t14.y;
    // 58: mul r1.y, cb0[19].x, l(9.00000000e+00)
    r1.y = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * 9.0;
    // 59: mul r1.z, r1.y, cb1[1].z
    let t15 = r1.y * m.ext[1].z;
    r1i.z = bitcast<i32>(t15);
    // 60: mul r1.y, r1.y, cb1[0].z
    r1.y = r1.y * m.ext[0].z;
    // 61: round_ni r2.yz, cb1[1].xxyx
    let t16 = floor(m.ext[1].xy);
    r2.y = t16.x;
    r2.z = t16.y;
    // 62: mul r1.w, r2.z, r2.y
    let t17 = r2.z * r2.y;
    r1i.w = bitcast<i32>(t17);
    // 63: div r1.z, r1.z, r1.w
    let t18 = bitcast<f32>(r1i.z) / bitcast<f32>(r1i.w);
    r1i.z = bitcast<i32>(t18);
    // 64: ge r2.w, r1.z, -r1.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r1i.z) >= (-bitcast<f32>(r1i.z)));
    // 65: frc r1.z, |r1.z|
    let t19 = fract(abs(bitcast<f32>(r1i.z)));
    r1i.z = bitcast<i32>(t19);
    // 66: movc r1.z, r2.w, r1.z, -r1.z
    let t20 = select((-bitcast<f32>(r1i.z)), bitcast<f32>(r1i.z), (r2i.w != i32(0i)));
    r1i.z = bitcast<i32>(t20);
    // 67: mul r1.z, r1.w, r1.z
    let t21 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t21);
    // 68: round_ni r1.z, r1.z
    let t22 = floor(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t22);
    // 69: lt r2.w, r1.z, l(0.00000000e+00)
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r1i.z) < 0.0);
    // 70: and r1.w, r1.w, r2.w
    r1i.w = r1i.w & r2i.w;
    // 71: add r1.z, r1.w, r1.z
    let t23 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t23);
    // 72: div r1.w, r1.z, r2.y
    let t24 = bitcast<f32>(r1i.z) / r2.y;
    r1i.w = bitcast<i32>(t24);
    // 73: ge r2.w, r1.w, -r1.w
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r1i.w) >= (-bitcast<f32>(r1i.w)));
    // 74: frc r1.w, |r1.w|
    let t25 = fract(abs(bitcast<f32>(r1i.w)));
    r1i.w = bitcast<i32>(t25);
    // 75: movc r1.w, r2.w, r1.w, -r1.w
    let t26 = select((-bitcast<f32>(r1i.w)), bitcast<f32>(r1i.w), (r2i.w != i32(0i)));
    r1i.w = bitcast<i32>(t26);
    // 76: mul r1.w, r2.y, r1.w
    let t27 = r2.y * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t27);
    // 77: round_ne r1.w, r1.w
    let t28 = round(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t28);
    // 78: add r1.z, -r1.w, r1.z
    let t29 = (-bitcast<f32>(r1i.w)) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t29);
    // 79: div r1.z, r1.z, r2.y
    let t30 = bitcast<f32>(r1i.z) / r2.y;
    r1i.z = bitcast<i32>(t30);
    // 80: div r1.z, r1.z, r2.z
    let t31 = bitcast<f32>(r1i.z) / r2.z;
    r1i.z = bitcast<i32>(t31);
    // 81: ge r2.w, r1.z, -r1.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r1i.z) >= (-bitcast<f32>(r1i.z)));
    // 82: frc r1.z, |r1.z|
    let t32 = fract(abs(bitcast<f32>(r1i.z)));
    r1i.z = bitcast<i32>(t32);
    // 83: movc r1.z, r2.w, r1.z, -r1.z
    let t33 = select((-bitcast<f32>(r1i.z)), bitcast<f32>(r1i.z), (r2i.w != i32(0i)));
    r1i.z = bitcast<i32>(t33);
    // 84: mul r1.z, r2.z, r1.z
    let t34 = r2.z * bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t34);
    // 85: round_ne r1.z, r1.z
    let t35 = round(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t35);
    // 86: add r2.w, r2.z, l(-1.00000000e+00)
    let t36 = r2.z + -1.0;
    r2i.w = bitcast<i32>(t36);
    // 87: div r2.yz, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00), r2.yyzy
    let t37 = vec2<f32>(1.0, 1.0) / r2.yz;
    r2.y = t37.x;
    r2.z = t37.y;
    // 88: add r1.z, -r1.z, r2.w
    let t38 = (-bitcast<f32>(r1i.z)) + bitcast<f32>(r2i.w);
    r1i.z = bitcast<i32>(t38);
    // 89: mul r3.xy, r1.wzww, r2.yzyy
    let t39 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z)) * r2.yz;
    r3.x = t39.x;
    r3.y = t39.y;
    // 90: mad r0.zw, r0.zzzw, r2.yyyz, r3.xxxy
    let t40 = r0.zw * r2.yz + r3.xy;
    r0.z = t40.x;
    r0.w = t40.y;
    // 91: sample_b_indexable(texture2d) r3.xyzw, r0.zwzz, t0.xyzw, s1, l(-1.00000000e+00)
    r3 = ac_sample_bias(main_tex, 0u, r0.zw, vec4<f32>(0.0), -1.0).xyzw;
    // 92: mul r0.z, cb0[19].x, cb1[2].w
    r0.z = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * m.ext[2].w;
    // 93: mul r0.z, r0.z, l(1.00000000e+01)
    r0.z = r0.z * 10.0;
    // 94: sincos r0.z, null, r0.z
    let sc94_sin = sin(r0.z);
    r0.z = sc94_sin;
    // 95: add r0.z, r0.z, l(1.00000000e+00)
    r0.z = r0.z + 1.0;
    // 96: mul r0.z, r0.z, cb1[3].x
    r0.z = r0.z * m.ext[3].x;
    // 97: mad r0.z, r0.z, l(3.00000000e+00), l(1.00000000e+00)
    r0.z = r0.z * 3.0 + 1.0;
    // 98: mul r0.w, r0.z, l(-5.00000000e-01)
    r0.w = r0.z * -0.5;
    // 99: mad r0.zw, v6.xxxy, r0.z, r0.w
    let t41 = v6.xy * r0.zz + r0.ww;
    r0.z = t41.x;
    r0.w = t41.y;
    // 100: mov r4.z, r1.x
    r4i.z = r1i.x;
    // 101: mov r4.y, r2.x
    r4.y = r2.x;
    // 102: mov r4.x, -r1.x
    let t42 = (-bitcast<f32>(r1i.x));
    r4i.x = bitcast<i32>(t42);
    // 103: dp2 r2.y, r0.zwzz, r4.xyxx
    r2.y = dot(r0.zw, vec2<f32>(bitcast<f32>(r4i.x), r4.y));
    // 104: dp2 r2.x, r0.zwzz, r4.yzyy
    r2.x = dot(r0.zw, vec2<f32>(r4.y, bitcast<f32>(r4i.z)));
    // 105: mad r0.xy, r0.xyxx, l(-9.99999940e-02, -9.99999940e-02, 0.00000000e+00, 0.00000000e+00), r2.xyxx
    let t43 = vec2<f32>(bitcast<f32>(r0i.x), r0.y) * vec2<f32>(-0.099999994, -0.099999994) + r2.xy;
    r0i.x = bitcast<i32>(t43.x);
    r0.y = t43.y;
    // 106: add_sat r0.xy, r0.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t44 = saturate(vec2<f32>(bitcast<f32>(r0i.x), r0.y) + vec2<f32>(0.5, 0.5));
    r0i.x = bitcast<i32>(t44.x);
    r0.y = t44.y;
    // 107: round_ni r0.zw, cb1[0].xxxy
    let t45 = floor(m.ext[0].xy);
    r0.z = t45.x;
    r0.w = t45.y;
    // 108: mul r1.x, r0.w, r0.z
    let t46 = r0.w * r0.z;
    r1i.x = bitcast<i32>(t46);
    // 109: div r1.y, r1.y, r1.x
    r1.y = r1.y / bitcast<f32>(r1i.x);
    // 110: ge r1.z, r1.y, -r1.y
    r1i.z = select(i32(0i), i32(-1i), r1.y >= (-r1.y));
    // 111: frc r1.y, |r1.y|
    r1.y = fract(abs(r1.y));
    // 112: movc r1.y, r1.z, r1.y, -r1.y
    r1.y = select((-r1.y), r1.y, (r1i.z != i32(0i)));
    // 113: mul r1.y, r1.x, r1.y
    r1.y = bitcast<f32>(r1i.x) * r1.y;
    // 114: round_ni r1.y, r1.y
    r1.y = floor(r1.y);
    // 115: lt r1.z, r1.y, l(0.00000000e+00)
    r1i.z = select(i32(0i), i32(-1i), r1.y < 0.0);
    // 116: and r1.x, r1.x, r1.z
    r1i.x = r1i.x & r1i.z;
    // 117: add r1.x, r1.x, r1.y
    let t47 = bitcast<f32>(r1i.x) + r1.y;
    r1i.x = bitcast<i32>(t47);
    // 118: div r1.y, r1.x, r0.z
    r1.y = bitcast<f32>(r1i.x) / r0.z;
    // 119: ge r1.z, r1.y, -r1.y
    r1i.z = select(i32(0i), i32(-1i), r1.y >= (-r1.y));
    // 120: frc r1.y, |r1.y|
    r1.y = fract(abs(r1.y));
    // 121: movc r1.y, r1.z, r1.y, -r1.y
    r1.y = select((-r1.y), r1.y, (r1i.z != i32(0i)));
    // 122: mul r1.y, r0.z, r1.y
    r1.y = r0.z * r1.y;
    // 123: round_ne r1.y, r1.y
    r1.y = round(r1.y);
    // 124: add r1.x, -r1.y, r1.x
    let t48 = (-r1.y) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t48);
    // 125: div r1.x, r1.x, r0.z
    let t49 = bitcast<f32>(r1i.x) / r0.z;
    r1i.x = bitcast<i32>(t49);
    // 126: div r1.x, r1.x, r0.w
    let t50 = bitcast<f32>(r1i.x) / r0.w;
    r1i.x = bitcast<i32>(t50);
    // 127: ge r1.z, r1.x, -r1.x
    r1i.z = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= (-bitcast<f32>(r1i.x)));
    // 128: frc r1.x, |r1.x|
    let t51 = fract(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t51);
    // 129: movc r1.x, r1.z, r1.x, -r1.x
    let t52 = select((-bitcast<f32>(r1i.x)), bitcast<f32>(r1i.x), (r1i.z != i32(0i)));
    r1i.x = bitcast<i32>(t52);
    // 130: mul r1.x, r0.w, r1.x
    let t53 = r0.w * bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t53);
    // 131: round_ne r1.x, r1.x
    let t54 = round(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t54);
    // 132: add r1.z, r0.w, l(-1.00000000e+00)
    let t55 = r0.w + -1.0;
    r1i.z = bitcast<i32>(t55);
    // 133: div r0.zw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00), r0.zzzw
    let t56 = vec2<f32>(1.0, 1.0) / r0.zw;
    r0.z = t56.x;
    r0.w = t56.y;
    // 134: add r1.x, -r1.x, r1.z
    let t57 = (-bitcast<f32>(r1i.x)) + bitcast<f32>(r1i.z);
    r1i.x = bitcast<i32>(t57);
    // 135: mul r2.xy, r0.zwzz, r1.yxyy
    let t58 = r0.zw * vec2<f32>(r1.y, bitcast<f32>(r1i.x));
    r2.x = t58.x;
    r2.y = t58.y;
    // 136: mad r0.xy, r0.xyxx, r0.zwzz, r2.xyxx
    let t59 = vec2<f32>(bitcast<f32>(r0i.x), r0.y) * r0.zw + r2.xy;
    r0i.x = bitcast<i32>(t59.x);
    r0.y = t59.y;
    // 137: sample_b_indexable(texture2d) r0.xyzw, r0.xyxx, t1.xyzw, s0, l(-1.00000000e+00)
    let t60 = ac_sample_bias(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.x), r0.y), vec4<f32>(0.0), -1.0).xyzw;
    r0i.x = bitcast<i32>(t60.x);
    r0.y = t60.y;
    r0.z = t60.z;
    r0.w = t60.w;
    // 138: add r1.xyzw, -r0.xyzw, r3.xyzw
    let t61 = (-vec4<f32>(bitcast<f32>(r0i.x), r0.y, r0.z, r0.w)) + r3.xyzw;
    r1i.x = bitcast<i32>(t61.x);
    r1.y = t61.y;
    r1i.z = bitcast<i32>(t61.z);
    r1i.w = bitcast<i32>(t61.w);
    // 139: mad r0.xyzw, cb1[4].y, r1.xyzw, r0.xyzw
    let t62 = m.ext[4].yyyy * vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec4<f32>(bitcast<f32>(r0i.x), r0.y, r0.z, r0.w);
    r0i.x = bitcast<i32>(t62.x);
    r0.y = t62.y;
    r0.z = t62.z;
    r0.w = t62.w;
    // 140: add r1.xyzw, -r0.xyzw, r3.xyzw
    let t63 = (-vec4<f32>(bitcast<f32>(r0i.x), r0.y, r0.z, r0.w)) + r3.xyzw;
    r1i.x = bitcast<i32>(t63.x);
    r1.y = t63.y;
    r1i.z = bitcast<i32>(t63.z);
    r1i.w = bitcast<i32>(t63.w);
    // 141: mad r0.xyzw, v7.x, r1.xyzw, r0.xyzw
    let t64 = v7.xxxx * vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec4<f32>(bitcast<f32>(r0i.x), r0.y, r0.z, r0.w);
    r0i.x = bitcast<i32>(t64.x);
    r0.y = t64.y;
    r0.z = t64.z;
    r0.w = t64.w;
    // 142: add r1.x, r0.w, l(-1.00000005e-03)
    let t65 = r0.w + -0.001;
    r1i.x = bitcast<i32>(t65);
    // 143: mov o0.xyzw, r0.xyzw
    o0 = vec4<f32>(bitcast<f32>(r0i.x), r0.y, r0.z, r0.w);
    // 144: lt r0.x, r1.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) < 0.0);
    // 145: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 146: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_gag_eye(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Its caster cuts nothing.
fn ac_cut(i: VsOut) {
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return vec4<f32>(0.0);
}
