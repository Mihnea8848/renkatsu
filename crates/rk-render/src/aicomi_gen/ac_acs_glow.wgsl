// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_glow_icb = array<vec4<f32>, 19>(
    vec4<f32>(1.0, 0.0, 0.0, 0.0),
    vec4<f32>(0.0, 1.0, 0.0, 0.0),
    vec4<f32>(0.0, 0.0, 1.0, 0.0),
    vec4<f32>(0.0, 0.0, 0.0, 1.0),
    vec4<f32>(0.0, 0.0, 0.0, 9.0),
    vec4<f32>(0.0, 0.0, 0.0, 3.0),
    vec4<f32>(0.0, 0.0, 0.0, 11.0),
    vec4<f32>(0.0, 0.0, 0.0, 13.0),
    vec4<f32>(0.0, 0.0, 0.0, 5.0),
    vec4<f32>(0.0, 0.0, 0.0, 15.0),
    vec4<f32>(0.0, 0.0, 0.0, 7.0),
    vec4<f32>(0.0, 0.0, 0.0, 4.0),
    vec4<f32>(0.0, 0.0, 0.0, 12.0),
    vec4<f32>(0.0, 0.0, 0.0, 2.0),
    vec4<f32>(0.0, 0.0, 0.0, 10.0),
    vec4<f32>(0.0, 0.0, 0.0, 16.0),
    vec4<f32>(0.0, 0.0, 0.0, 8.0),
    vec4<f32>(0.0, 0.0, 0.0, 14.0),
    vec4<f32>(0.0, 0.0, 0.0, 6.0),
);
fn ac_acs_glow(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v4 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.uv0, i.uv1);
    let v6 = vec4<f32>(i.tangent, 0.0);
    let v7 = vec4<f32>(i.normal, 0.0);
    let v8 = vec4<f32>(i.bitangent, 0.0);
    let v9 = vec4<f32>(object_position(i.world), 1.0);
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
    var r6 = vec4<f32>(0.0);
    var r6i = vec4<i32>(0i);
    var r7 = vec4<f32>(0.0);
    var r7i = vec4<i32>(0i);
    var r8 = vec4<f32>(0.0);
    var r8i = vec4<i32>(0i);
    var r9 = vec4<f32>(0.0);
    var r9i = vec4<i32>(0i);
    var r10 = vec4<f32>(0.0);
    var r10i = vec4<i32>(0i);
    var r11 = vec4<f32>(0.0);
    var r11i = vec4<i32>(0i);
    var r12 = vec4<f32>(0.0);
    var r12i = vec4<i32>(0i);
    var r13 = vec4<f32>(0.0);
    var r13i = vec4<i32>(0i);
    var r14 = vec4<f32>(0.0);
    var r14i = vec4<i32>(0i);
    var r15 = vec4<f32>(0.0);
    var r15i = vec4<i32>(0i);
    var r16 = vec4<f32>(0.0);
    var r16i = vec4<i32>(0i);
    var r17 = vec4<f32>(0.0);
    var r17i = vec4<i32>(0i);
    var r18 = vec4<f32>(0.0);
    var r18i = vec4<i32>(0i);
    var r19 = vec4<f32>(0.0);
    var r19i = vec4<i32>(0i);
    var r20 = vec4<f32>(0.0);
    var r20i = vec4<i32>(0i);
    var r21 = vec4<f32>(0.0);
    var r21i = vec4<i32>(0i);
    var r22 = vec4<f32>(0.0);
    var r22i = vec4<i32>(0i);
    var r23 = vec4<f32>(0.0);
    var r23i = vec4<i32>(0i);
    var r24 = vec4<f32>(0.0);
    var r24i = vec4<i32>(0i);
    var r25 = vec4<f32>(0.0);
    var r25i = vec4<i32>(0i);
    var r26 = vec4<f32>(0.0);
    var r26i = vec4<i32>(0i);
    var r27 = vec4<f32>(0.0);
    var r27i = vec4<i32>(0i);
    var r28 = vec4<f32>(0.0);
    var r28i = vec4<i32>(0i);
    // 71: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 72: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 73: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 74: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 75: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0i.z = bitcast<i32>(t4.y);
    r0i.w = bitcast<i32>(t4.z);
    // 76: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 77: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), r0i.z, (r0i.x != i32(0i)));
    // 78: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 79: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0i.z = t5.y;
    // 80: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 81: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 82: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 83: add r0.xy, r0.z, r0.xwxx
    let t8 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 84: mul r2.x, cb4[24].z, cb4[24].y
    r2.x = m.color1.z * m.color1.y;
    // 85: mul r2.y, cb4[24].w, cb4[25].x
    r2.y = m.color1.w * m.color2.x;
    // 86: add r0.z, -cb4[25].y, cb4[25].z
    let t9 = (-m.color2.y) + m.color2.z;
    r0i.z = bitcast<i32>(t9);
    // 87: mad r2.xy, r2.xyxx, r0.z, cb4[25].y
    let t10 = r2.xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r2.x = t10.x;
    r2.y = t10.y;
    // 88: add r0.w, cb4[26].y, l(-5.00000000e-01)
    let t11 = m.color3.y + -0.5;
    r0i.w = bitcast<i32>(t11);
    // 89: mul r0.w, r0.w, l(6.28318548e+00)
    let t12 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t12);
    // 90: sincos r3.x, r4.x, r0.w
    let sc90_sin = sin(bitcast<f32>(r0i.w));
    let sc90_cos = cos(bitcast<f32>(r0i.w));
    let t13 = sc90_sin;
    r3i.x = bitcast<i32>(t13);
    let t14 = sc90_cos;
    r4i.x = bitcast<i32>(t14);
    // 91: mov r5.x, cb4[25].w
    r5i.x = bitcast<i32>(m.color2.w);
    // 92: mov r5.y, cb4[26].x
    r5i.y = bitcast<i32>(m.color3.x);
    // 93: add r2.zw, r5.xxxy, r5.xxxy
    let t15 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r2.z = t15.x;
    r2i.w = bitcast<i32>(t15.y);
    // 94: mad r2.zw, v5.xxxy, r2.xxxy, r2.zzzw
    let t16 = v5.xy * r2.xy + vec2<f32>(r2.z, bitcast<f32>(r2i.w));
    r2.z = t16.x;
    r2i.w = bitcast<i32>(t16.y);
    // 95: add r2.zw, r2.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t17 = vec2<f32>(r2.z, bitcast<f32>(r2i.w)) + vec2<f32>(-1.0, -1.0);
    r2.z = t17.x;
    r2i.w = bitcast<i32>(t17.y);
    // 96: mad r2.xy, r2.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r2.zwzz
    let t18 = r2.xy * vec2<f32>(-0.5, -0.5) + vec2<f32>(r2.z, bitcast<f32>(r2i.w));
    r2.x = t18.x;
    r2.y = t18.y;
    // 97: mov r5.x, -r3.x
    let t19 = (-bitcast<f32>(r3i.x));
    r5i.x = bitcast<i32>(t19);
    // 98: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 99: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 100: dp2 r3.x, r2.xyxx, r5.yzyy
    let t20 = dot(r2.xy, vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t20);
    // 101: dp2 r3.y, r2.xyxx, r5.xyxx
    let t21 = dot(r2.xy, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t21);
    // 102: add r2.xy, r3.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t22 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r2.x = t22.x;
    r2.y = t22.y;
    // 103: mov_sat r2.zw, r2.xxxy
    let t23 = saturate(r2.xy);
    r2.z = t23.x;
    r2i.w = bitcast<i32>(t23.y);
    // 104: frc r2.zw, r2.zzzw
    let t24 = fract(vec2<f32>(r2.z, bitcast<f32>(r2i.w)));
    r2.z = t24.x;
    r2i.w = bitcast<i32>(t24.y);
    // 105: add r2.zw, -r2.xxxy, r2.zzzw
    let t25 = (-r2.xy) + vec2<f32>(r2.z, bitcast<f32>(r2i.w));
    r2.z = t25.x;
    r2i.w = bitcast<i32>(t25.y);
    // 106: mad r2.xy, cb4[26].z, r2.zwzz, r2.xyxx
    let t26 = m.color3.zz * vec2<f32>(r2.z, bitcast<f32>(r2i.w)) + r2.xy;
    r2.x = t26.x;
    r2.y = t26.y;
    // 107: round_pi r2.zw, r2.xxxy
    let t27 = ceil(r2.xy);
    r2.z = t27.x;
    r2i.w = bitcast<i32>(t27.y);
    // 108: min r0.w, r2.w, r2.z
    let t28 = min(bitcast<f32>(r2i.w), r2.z);
    r0i.w = bitcast<i32>(t28);
    // 109: add r0.w, r0.w, l(-1.00000000e+00)
    let t29 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t29);
    // 110: mad r0.w, cb4[26].z, r0.w, l(1.00000000e+00)
    let t30 = m.color3.z * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t30);
    // 111: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t0.xyzw, s1
    let t31 = ac_sample(over5_tex, 9u, r2.xy, vec4<f32>(0.0)).xyzw;
    r2.x = t31.x;
    r2.y = t31.y;
    r2.z = t31.z;
    r2i.w = bitcast<i32>(t31.w);
    // 112: mad r3.xy, v5.xyxx, cb4[8].xyxx, cb4[8].zwzz
    let t32 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r3i.x = bitcast<i32>(t32.x);
    r3i.y = bitcast<i32>(t32.y);
    // 113: sample_indexable(texture2d) r3.xyzw, r3.xyxx, t1.xyzw, s2
    let t33 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(0.0)).xyzw;
    r3i.x = bitcast<i32>(t33.x);
    r3i.y = bitcast<i32>(t33.y);
    r3i.z = bitcast<i32>(t33.z);
    r3.w = t33.w;
    // 114: mul r0.w, r0.w, r2.w
    let t34 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t34);
    // 115: lt r1.w, r3.w, l(5.00000000e-01)
    r1i.w = select(i32(0i), i32(-1i), r3.w < 0.5);
    // 116: movc r1.w, r1.w, l(0), l(1.00000000e+00)
    r1i.w = select(bitcast<i32>(1.0), 0i, (r1i.w != i32(0i)));
    // 117: mul r0.w, r0.w, r1.w
    let t35 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t35);
    // 118: mul r2.w, r0.w, cb4[12].w
    let t36 = bitcast<f32>(r0i.w) * m.ext[12].w;
    r2i.w = bitcast<i32>(t36);
    // 119: mad r4.xyz, cb4[12].xyzx, r2.xyzx, -cb4[13].xyzx
    let t37 = m.ext[12].xyz * r2.xyz + (-m.ext[13].xyz);
    r4i.x = bitcast<i32>(t37.x);
    r4i.y = bitcast<i32>(t37.y);
    r4i.z = bitcast<i32>(t37.z);
    // 120: mad r4.xyz, r2.w, r4.xyzx, cb4[13].xyzx
    let t38 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + m.ext[13].xyz;
    r4i.x = bitcast<i32>(t38.x);
    r4i.y = bitcast<i32>(t38.y);
    r4i.z = bitcast<i32>(t38.z);
    // 121: ge r2.w, r2.y, r2.z
    r2i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 122: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 123: add r5.xy, -r2.zyzz, r2.yzyy
    let t39 = (-r2.zy) + r2.yz;
    r5i.x = bitcast<i32>(t39.x);
    r5i.y = bitcast<i32>(t39.y);
    // 124: mad r5.xy, r2.w, r5.xyxx, r2.zyzz
    let t40 = vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + r2.zy;
    r5i.x = bitcast<i32>(t40.x);
    r5i.y = bitcast<i32>(t40.y);
    // 125: ge r2.w, r2.x, r5.x
    r2i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r5i.x));
    // 126: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 127: mov r5.z, r2.x
    r5i.z = bitcast<i32>(r2.x);
    // 128: add r6.xyz, -r5.xyzx, r5.zyxz
    let t41 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r6i.x = bitcast<i32>(t41.x);
    r6i.y = bitcast<i32>(t41.y);
    r6i.z = bitcast<i32>(t41.z);
    // 129: mad r5.xyz, r2.w, r6.xyzx, r5.xyzx
    let t42 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t42.x);
    r5i.y = bitcast<i32>(t42.y);
    r5i.z = bitcast<i32>(t42.z);
    // 130: min r2.w, r5.y, r5.z
    let t43 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r2i.w = bitcast<i32>(t43);
    // 131: add r2.w, -r2.w, r5.x
    let t44 = (-bitcast<f32>(r2i.w)) + bitcast<f32>(r5i.x);
    r2i.w = bitcast<i32>(t44);
    // 132: add r3.w, r5.x, l(1.00000001e-10)
    r3.w = bitcast<f32>(r5i.x) + 1.0e-10;
    // 133: div r2.w, r2.w, r3.w
    let t45 = bitcast<f32>(r2i.w) / r3.w;
    r2i.w = bitcast<i32>(t45);
    // 134: mad_sat r2.w, r2.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t46 = saturate(bitcast<f32>(r2i.w) * 10.0 + -0.05);
    r2i.w = bitcast<i32>(t46);
    // 135: mul r2.w, r2.w, cb4[12].w
    let t47 = bitcast<f32>(r2i.w) * m.ext[12].w;
    r2i.w = bitcast<i32>(t47);
    // 136: mul r0.w, r0.w, r2.w
    let t48 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t48);
    // 137: add r2.xyz, r2.xyzx, -r4.xyzx
    let t49 = r2.xyz + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2.x = t49.x;
    r2.y = t49.y;
    r2.z = t49.z;
    // 138: mad r2.xyz, r0.w, r2.xyzx, r4.xyzx
    let t50 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r2.x = t50.x;
    r2.y = t50.y;
    r2.z = t50.z;
    // 139: add r2.xyz, r2.xyzx, -cb4[14].xyzx
    let t51 = r2.xyz + (-m.ext[14].xyz);
    r2.x = t51.x;
    r2.y = t51.y;
    r2.z = t51.z;
    // 140: add r2.w, cb4[13].w, -cb4[14].w
    let t52 = m.ext[13].w + (-m.ext[14].w);
    r2i.w = bitcast<i32>(t52);
    // 141: mad r2.xyzw, r3.x, r2.xyzw, cb4[14].xyzw
    let t53 = vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)) + m.ext[14].xyzw;
    r2.x = t53.x;
    r2.y = t53.y;
    r2.z = t53.z;
    r2i.w = bitcast<i32>(t53.w);
    // 142: mul r4.x, cb4[24].y, cb4[26].w
    let t54 = m.color1.y * m.color3.w;
    r4i.x = bitcast<i32>(t54);
    // 143: mul r4.y, cb4[24].w, cb4[27].x
    let t55 = m.color1.w * m.shadow.x;
    r4i.y = bitcast<i32>(t55);
    // 144: mad r3.xw, r4.xxxy, r0.z, cb4[25].y
    let t56 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r3i.x = bitcast<i32>(t56.x);
    r3.w = t56.y;
    // 145: add r0.w, cb4[27].w, l(-5.00000000e-01)
    let t57 = m.shadow.w + -0.5;
    r0i.w = bitcast<i32>(t57);
    // 146: mul r0.w, r0.w, l(6.28318548e+00)
    let t58 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t58);
    // 147: sincos r4.x, r5.x, r0.w
    let sc147_sin = sin(bitcast<f32>(r0i.w));
    let sc147_cos = cos(bitcast<f32>(r0i.w));
    let t59 = sc147_sin;
    r4i.x = bitcast<i32>(t59);
    let t60 = sc147_cos;
    r5i.x = bitcast<i32>(t60);
    // 148: add r4.yz, cb4[27].yyzy, cb4[27].yyzy
    let t61 = m.shadow.yz + m.shadow.yz;
    r4i.y = bitcast<i32>(t61.x);
    r4i.z = bitcast<i32>(t61.y);
    // 149: mad r4.yz, v5.xxyx, r3.xxwx, r4.yyzy
    let t62 = v5.xy * vec2<f32>(bitcast<f32>(r3i.x), r3.w) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.y = bitcast<i32>(t62.x);
    r4i.z = bitcast<i32>(t62.y);
    // 150: add r4.yz, r4.yyzy, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t63 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec2<f32>(-1.0, -1.0);
    r4i.y = bitcast<i32>(t63.x);
    r4i.z = bitcast<i32>(t63.y);
    // 151: mad r3.xw, r3.xxxw, l(-5.00000000e-01, 0.00000000e+00, 0.00000000e+00, -5.00000000e-01), r4.yyyz
    let t64 = vec2<f32>(bitcast<f32>(r3i.x), r3.w) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t64.x);
    r3.w = t64.y;
    // 152: mov r6.x, -r4.x
    let t65 = (-bitcast<f32>(r4i.x));
    r6i.x = bitcast<i32>(t65);
    // 153: mov r6.y, r5.x
    r6i.y = r5i.x;
    // 154: mov r6.z, r4.x
    r6i.z = r4i.x;
    // 155: dp2 r4.x, r3.xwxx, r6.yzyy
    let t66 = dot(vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r4i.x = bitcast<i32>(t66);
    // 156: dp2 r4.y, r3.xwxx, r6.xyxx
    let t67 = dot(vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r4i.y = bitcast<i32>(t67);
    // 157: add r3.xw, r4.xxxy, l(5.00000000e-01, 0.00000000e+00, 0.00000000e+00, 5.00000000e-01)
    let t68 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(0.5, 0.5);
    r3i.x = bitcast<i32>(t68.x);
    r3.w = t68.y;
    // 158: mov_sat r4.xy, r3.xwxx
    let t69 = saturate(vec2<f32>(bitcast<f32>(r3i.x), r3.w));
    r4i.x = bitcast<i32>(t69.x);
    r4i.y = bitcast<i32>(t69.y);
    // 159: frc r4.xy, r4.xyxx
    let t70 = fract(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r4i.x = bitcast<i32>(t70.x);
    r4i.y = bitcast<i32>(t70.y);
    // 160: add r4.xy, -r3.xwxx, r4.xyxx
    let t71 = (-vec2<f32>(bitcast<f32>(r3i.x), r3.w)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t71.x);
    r4i.y = bitcast<i32>(t71.y);
    // 161: mad r3.xw, cb4[28].x, r4.xxxy, r3.xxxw
    let t72 = m.over1.xx * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(bitcast<f32>(r3i.x), r3.w);
    r3i.x = bitcast<i32>(t72.x);
    r3.w = t72.y;
    // 162: round_pi r4.xy, r3.xwxx
    let t73 = ceil(vec2<f32>(bitcast<f32>(r3i.x), r3.w));
    r4i.x = bitcast<i32>(t73.x);
    r4i.y = bitcast<i32>(t73.y);
    // 163: min r0.w, r4.y, r4.x
    let t74 = min(bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r0i.w = bitcast<i32>(t74);
    // 164: add r0.w, r0.w, l(-1.00000000e+00)
    let t75 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t75);
    // 165: mad r0.w, cb4[28].x, r0.w, l(1.00000000e+00)
    let t76 = m.over1.x * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t76);
    // 166: sample_indexable(texture2d) r4.xyzw, r3.xwxx, t2.xyzw, s3
    let t77 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec4<f32>(0.0)).xyzw;
    r4i.x = bitcast<i32>(t77.x);
    r4i.y = bitcast<i32>(t77.y);
    r4i.z = bitcast<i32>(t77.z);
    r4.w = t77.w;
    // 167: mul r0.w, r0.w, r4.w
    let t78 = bitcast<f32>(r0i.w) * r4.w;
    r0i.w = bitcast<i32>(t78);
    // 168: mul r0.w, r1.w, r0.w
    let t79 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t79);
    // 169: mul r3.x, r0.w, cb4[6].w
    let t80 = bitcast<f32>(r0i.w) * m.ext[6].w;
    r3i.x = bitcast<i32>(t80);
    // 170: mad r5.xyz, cb4[6].xyzx, r4.xyzx, -cb4[7].xyzx
    let t81 = m.ext[6].xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-m.ext[7].xyz);
    r5i.x = bitcast<i32>(t81.x);
    r5i.y = bitcast<i32>(t81.y);
    r5i.z = bitcast<i32>(t81.z);
    // 171: mad r5.xyz, r3.x, r5.xyzx, cb4[7].xyzx
    let t82 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + m.ext[7].xyz;
    r5i.x = bitcast<i32>(t82.x);
    r5i.y = bitcast<i32>(t82.y);
    r5i.z = bitcast<i32>(t82.z);
    // 172: ge r3.x, r4.y, r4.z
    r3i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= bitcast<f32>(r4i.z));
    // 173: and r3.x, r3.x, l(1065353216)
    r3i.x = r3i.x & 1065353216i;
    // 174: add r6.xy, -r4.zyzz, r4.yzyy
    let t83 = (-vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y))) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t83.x);
    r6i.y = bitcast<i32>(t83.y);
    // 175: mad r6.xy, r3.x, r6.xyxx, r4.zyzz
    let t84 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y));
    r6i.x = bitcast<i32>(t84.x);
    r6i.y = bitcast<i32>(t84.y);
    // 176: ge r3.x, r4.x, r6.x
    r3i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r6i.x));
    // 177: and r3.x, r3.x, l(1065353216)
    r3i.x = r3i.x & 1065353216i;
    // 178: mov r6.z, r4.x
    r6i.z = r4i.x;
    // 179: add r7.xyz, -r6.xyzx, r6.zyxz
    let t85 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.y), bitcast<f32>(r6i.x));
    r7i.x = bitcast<i32>(t85.x);
    r7i.y = bitcast<i32>(t85.y);
    r7i.z = bitcast<i32>(t85.z);
    // 180: mad r6.xyz, r3.x, r7.xyzx, r6.xyzx
    let t86 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t86.x);
    r6i.y = bitcast<i32>(t86.y);
    r6i.z = bitcast<i32>(t86.z);
    // 181: min r3.x, r6.y, r6.z
    let t87 = min(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t87);
    // 182: add r3.x, -r3.x, r6.x
    let t88 = (-bitcast<f32>(r3i.x)) + bitcast<f32>(r6i.x);
    r3i.x = bitcast<i32>(t88);
    // 183: add r3.w, r6.x, l(1.00000001e-10)
    r3.w = bitcast<f32>(r6i.x) + 1.0e-10;
    // 184: div r3.x, r3.x, r3.w
    let t89 = bitcast<f32>(r3i.x) / r3.w;
    r3i.x = bitcast<i32>(t89);
    // 185: mad_sat r3.x, r3.x, l(1.00000000e+01), l(-5.00000007e-02)
    let t90 = saturate(bitcast<f32>(r3i.x) * 10.0 + -0.05);
    r3i.x = bitcast<i32>(t90);
    // 186: mul r3.x, r3.x, cb4[6].w
    let t91 = bitcast<f32>(r3i.x) * m.ext[6].w;
    r3i.x = bitcast<i32>(t91);
    // 187: mul r0.w, r0.w, r3.x
    let t92 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t92);
    // 188: add r4.xyz, r4.xyzx, -r5.xyzx
    let t93 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.x = bitcast<i32>(t93.x);
    r4i.y = bitcast<i32>(t93.y);
    r4i.z = bitcast<i32>(t93.z);
    // 189: mad r4.xyz, r0.w, r4.xyzx, r5.xyzx
    let t94 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t94.x);
    r4i.y = bitcast<i32>(t94.y);
    r4i.z = bitcast<i32>(t94.z);
    // 190: add r4.xyz, -r2.xyzx, r4.xyzx
    let t95 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t95.x);
    r4i.y = bitcast<i32>(t95.y);
    r4i.z = bitcast<i32>(t95.z);
    // 191: add r4.w, -r2.w, cb4[7].w
    r4.w = (-bitcast<f32>(r2i.w)) + m.ext[7].w;
    // 192: mad r2.xyzw, r3.y, r4.xyzw, r2.xyzw
    let t96 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w));
    r2.x = t96.x;
    r2.y = t96.y;
    r2.z = t96.z;
    r2i.w = bitcast<i32>(t96.w);
    // 193: mul r3.xy, cb4[24].ywyy, cb4[28].yzyy
    let t97 = m.color1.yw * m.over1.yz;
    r3i.x = bitcast<i32>(t97.x);
    r3i.y = bitcast<i32>(t97.y);
    // 194: mad r0.zw, r3.xxxy, r0.z, cb4[25].y
    let t98 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r0i.z = bitcast<i32>(t98.x);
    r0i.w = bitcast<i32>(t98.y);
    // 195: add r3.x, cb4[22].z, l(-5.00000000e-01)
    let t99 = m.ext[22].z + -0.5;
    r3i.x = bitcast<i32>(t99);
    // 196: mul r3.x, r3.x, l(6.28318548e+00)
    let t100 = bitcast<f32>(r3i.x) * 6.2831855;
    r3i.x = bitcast<i32>(t100);
    // 197: sincos r3.x, r4.x, r3.x
    let sc197_sin = sin(bitcast<f32>(r3i.x));
    let sc197_cos = cos(bitcast<f32>(r3i.x));
    let t101 = sc197_sin;
    r3i.x = bitcast<i32>(t101);
    let t102 = sc197_cos;
    r4i.x = bitcast<i32>(t102);
    // 198: mov r5.x, cb4[28].w
    r5i.x = bitcast<i32>(m.over1.w);
    // 199: mov r5.y, cb4[29].x
    r5i.y = bitcast<i32>(m.over2.x);
    // 200: add r3.yw, r5.xxxy, r5.xxxy
    let t103 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r3i.y = bitcast<i32>(t103.x);
    r3.w = t103.y;
    // 201: mad r3.yw, v5.xxxy, r0.zzzw, r3.yyyw
    let t104 = v5.xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r3i.y), r3.w);
    r3i.y = bitcast<i32>(t104.x);
    r3.w = t104.y;
    // 202: add r3.yw, r3.yyyw, l(0.00000000e+00, -1.00000000e+00, 0.00000000e+00, -1.00000000e+00)
    let t105 = vec2<f32>(bitcast<f32>(r3i.y), r3.w) + vec2<f32>(-1.0, -1.0);
    r3i.y = bitcast<i32>(t105.x);
    r3.w = t105.y;
    // 203: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01), r3.yyyw
    let t106 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r3i.y), r3.w);
    r0i.z = bitcast<i32>(t106.x);
    r0i.w = bitcast<i32>(t106.y);
    // 204: mov r5.x, -r3.x
    let t107 = (-bitcast<f32>(r3i.x));
    r5i.x = bitcast<i32>(t107);
    // 205: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 206: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 207: dp2 r3.x, r0.zwzz, r5.yzyy
    let t108 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t108);
    // 208: dp2 r3.y, r0.zwzz, r5.xyxx
    let t109 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t109);
    // 209: add r0.zw, r3.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t110 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t110.x);
    r0i.w = bitcast<i32>(t110.y);
    // 210: mov_sat r3.xy, r0.zwzz
    let t111 = saturate(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.x = bitcast<i32>(t111.x);
    r3i.y = bitcast<i32>(t111.y);
    // 211: frc r3.xy, r3.xyxx
    let t112 = fract(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r3i.x = bitcast<i32>(t112.x);
    r3i.y = bitcast<i32>(t112.y);
    // 212: add r3.xy, -r0.zwzz, r3.xyxx
    let t113 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y));
    r3i.x = bitcast<i32>(t113.x);
    r3i.y = bitcast<i32>(t113.y);
    // 213: mad r0.zw, cb4[29].z, r3.xxxy, r0.zzzw
    let t114 = m.over2.zz * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t114.x);
    r0i.w = bitcast<i32>(t114.y);
    // 214: round_pi r3.xy, r0.zwzz
    let t115 = ceil(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.x = bitcast<i32>(t115.x);
    r3i.y = bitcast<i32>(t115.y);
    // 215: min r3.x, r3.y, r3.x
    let t116 = min(bitcast<f32>(r3i.y), bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t116);
    // 216: add r3.x, r3.x, l(-1.00000000e+00)
    let t117 = bitcast<f32>(r3i.x) + -1.0;
    r3i.x = bitcast<i32>(t117);
    // 217: mad r3.x, cb4[29].z, r3.x, l(1.00000000e+00)
    let t118 = m.over2.z * bitcast<f32>(r3i.x) + 1.0;
    r3i.x = bitcast<i32>(t118);
    // 218: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t3.xyzw, s4
    let t119 = vec4<f32>(0.0).xyzw;
    r4i.x = bitcast<i32>(t119.x);
    r4i.y = bitcast<i32>(t119.y);
    r4i.z = bitcast<i32>(t119.z);
    r4.w = t119.w;
    // 219: mul r0.z, r3.x, r4.w
    let t120 = bitcast<f32>(r3i.x) * r4.w;
    r0i.z = bitcast<i32>(t120);
    // 220: mul r0.z, r1.w, r0.z
    let t121 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t121);
    // 221: mul r0.w, r0.z, cb4[4].w
    let t122 = bitcast<f32>(r0i.z) * m.ext[4].w;
    r0i.w = bitcast<i32>(t122);
    // 222: mad r3.xyw, cb4[4].xyxz, r4.xyxz, -cb4[5].xyxz
    let t123 = m.ext[4].xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-m.ext[5].xyz);
    r3i.x = bitcast<i32>(t123.x);
    r3i.y = bitcast<i32>(t123.y);
    r3.w = t123.z;
    // 223: mad r3.xyw, r0.w, r3.xyxw, cb4[5].xyxz
    let t124 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w) + m.ext[5].xyz;
    r3i.x = bitcast<i32>(t124.x);
    r3i.y = bitcast<i32>(t124.y);
    r3.w = t124.z;
    // 224: ge r0.w, r4.y, r4.z
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= bitcast<f32>(r4i.z));
    // 225: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 226: add r5.xy, -r4.zyzz, r4.yzyy
    let t125 = (-vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y))) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t125.x);
    r5i.y = bitcast<i32>(t125.y);
    // 227: mad r5.xy, r0.w, r5.xyxx, r4.zyzz
    let t126 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y));
    r5i.x = bitcast<i32>(t126.x);
    r5i.y = bitcast<i32>(t126.y);
    // 228: ge r0.w, r4.x, r5.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r5i.x));
    // 229: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 230: mov r5.z, r4.x
    r5i.z = r4i.x;
    // 231: add r6.xyz, -r5.xyzx, r5.zyxz
    let t127 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r6i.x = bitcast<i32>(t127.x);
    r6i.y = bitcast<i32>(t127.y);
    r6i.z = bitcast<i32>(t127.z);
    // 232: mad r5.xyz, r0.w, r6.xyzx, r5.xyzx
    let t128 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t128.x);
    r5i.y = bitcast<i32>(t128.y);
    r5i.z = bitcast<i32>(t128.z);
    // 233: min r0.w, r5.y, r5.z
    let t129 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r0i.w = bitcast<i32>(t129);
    // 234: add r0.w, -r0.w, r5.x
    let t130 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r5i.x);
    r0i.w = bitcast<i32>(t130);
    // 235: add r1.w, r5.x, l(1.00000001e-10)
    let t131 = bitcast<f32>(r5i.x) + 1.0e-10;
    r1i.w = bitcast<i32>(t131);
    // 236: div r0.w, r0.w, r1.w
    let t132 = bitcast<f32>(r0i.w) / bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t132);
    // 237: mad_sat r0.w, r0.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t133 = saturate(bitcast<f32>(r0i.w) * 10.0 + -0.05);
    r0i.w = bitcast<i32>(t133);
    // 238: mul r0.w, r0.w, cb4[4].w
    let t134 = bitcast<f32>(r0i.w) * m.ext[4].w;
    r0i.w = bitcast<i32>(t134);
    // 239: mul r0.z, r0.z, r0.w
    let t135 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t135);
    // 240: add r4.xyz, -r3.xywx, r4.xyzx
    let t136 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t136.x);
    r4i.y = bitcast<i32>(t136.y);
    r4i.z = bitcast<i32>(t136.z);
    // 241: mad r3.xyw, r0.z, r4.xyxz, r3.xyxw
    let t137 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w);
    r3i.x = bitcast<i32>(t137.x);
    r3i.y = bitcast<i32>(t137.y);
    r3.w = t137.z;
    // 242: add r4.xyz, -r2.xyzx, r3.xywx
    let t138 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w);
    r4i.x = bitcast<i32>(t138.x);
    r4i.y = bitcast<i32>(t138.y);
    r4i.z = bitcast<i32>(t138.z);
    // 243: add r4.w, -r2.w, cb4[5].w
    r4.w = (-bitcast<f32>(r2i.w)) + m.ext[5].w;
    // 244: mad r2.xyzw, r3.z, r4.xyzw, r2.xyzw
    let t139 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w));
    r2.x = t139.x;
    r2.y = t139.y;
    r2.z = t139.z;
    r2i.w = bitcast<i32>(t139.w);
    // 245: mad r0.zw, v5.xxxy, cb4[1].xxxy, cb4[1].zzzw
    let t140 = v5.xy * m.ext[1].xy + m.ext[1].zw;
    r0i.z = bitcast<i32>(t140.x);
    r0i.w = bitcast<i32>(t140.y);
    // 246: sample_b_indexable(texture2d) r3.xyzw, r0.zwzz, t4.xyzw, s5, cb4[22].w
    let t141 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[22].w).xyzw;
    r3i.x = bitcast<i32>(t141.x);
    r3i.y = bitcast<i32>(t141.y);
    r3i.z = bitcast<i32>(t141.z);
    r3.w = t141.w;
    // 247: mul r4.xyzw, r2.xyzw, r3.xyzw
    let t142 = vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)) * vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r4i.x = bitcast<i32>(t142.x);
    r4i.y = bitcast<i32>(t142.y);
    r4i.z = bitcast<i32>(t142.z);
    r4.w = t142.w;
    // 248: mad r0.zw, v5.xxxy, cb4[11].xxxy, cb4[11].zzzw
    let t143 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r0i.z = bitcast<i32>(t143.x);
    r0i.w = bitcast<i32>(t143.y);
    // 249: sample_indexable(texture2d) r2.xyz, r0.zwzz, t5.xywz, s7
    let t144 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r2.x = t144.x;
    r2.y = t144.y;
    r2.z = t144.z;
    // 250: mul r2.x, r2.x, r2.z
    r2.x = r2.x * r2.z;
    // 251: mad r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t145 = r2.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0i.z = bitcast<i32>(t145.x);
    r0i.w = bitcast<i32>(t145.y);
    // 252: dp2 r1.w, r0.zwzz, r0.zwzz
    let t146 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.w = bitcast<i32>(t146);
    // 253: min r1.w, r1.w, l(1.00000000e+00)
    let t147 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t147);
    // 254: add r1.w, -r1.w, l(1.00000000e+00)
    let t148 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t148);
    // 255: sqrt r1.w, r1.w
    let t149 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t149);
    // 256: max r1.w, r1.w, l(1.00000002e-16)
    let t150 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t150);
    // 257: mul r2.xy, r0.zwzz, cb4[29].w
    let t151 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * m.over2.ww;
    r2.x = t151.x;
    r2.y = t151.y;
    // 258: mov_sat r0.z, cb4[29].w
    let t152 = saturate(m.over2.w);
    r0i.z = bitcast<i32>(t152);
    // 259: add r0.w, r1.w, l(-1.00000000e+00)
    let t153 = bitcast<f32>(r1i.w) + -1.0;
    r0i.w = bitcast<i32>(t153);
    // 260: mad r2.z, r0.z, r0.w, l(1.00000000e+00)
    r2.z = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w) + 1.0;
    // 261: mov r3.x, v6.x
    r3i.x = bitcast<i32>(v6.x);
    // 262: mov r3.y, v8.x
    r3i.y = bitcast<i32>(v8.x);
    // 263: mov r3.z, v7.x
    r3i.z = bitcast<i32>(v7.x);
    // 264: dp3 r3.x, r3.xyzx, r2.xyzx
    let t154 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), r2.xyz);
    r3i.x = bitcast<i32>(t154);
    // 265: mov r5.x, v6.y
    r5i.x = bitcast<i32>(v6.y);
    // 266: mov r5.y, v8.y
    r5i.y = bitcast<i32>(v8.y);
    // 267: mov r5.z, v7.y
    r5i.z = bitcast<i32>(v7.y);
    // 268: dp3 r3.y, r5.xyzx, r2.xyzx
    let t155 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r2.xyz);
    r3i.y = bitcast<i32>(t155);
    // 269: mov r5.x, v6.z
    r5i.x = bitcast<i32>(v6.z);
    // 270: mov r5.y, v8.z
    r5i.y = bitcast<i32>(v8.z);
    // 271: mov r5.z, v7.z
    r5i.z = bitcast<i32>(v7.z);
    // 272: dp3 r3.z, r5.xyzx, r2.xyzx
    let t156 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r2.xyz);
    r3i.z = bitcast<i32>(t156);
    // 273: dp3 r0.z, r3.xyzx, r3.xyzx
    let t157 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.z = bitcast<i32>(t157);
    // 274: rsq r0.z, r0.z
    let t158 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t158);
    // 275: mul r5.xyz, r0.z, r3.xyzx
    let t159 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5i.x = bitcast<i32>(t159.x);
    r5i.y = bitcast<i32>(t159.y);
    r5i.z = bitcast<i32>(t159.z);
    // 276: mul r0.zw, r5.y, cb0[65].xxxy
    let t160 = vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * ac_view_col(1).xy;
    r0i.z = bitcast<i32>(t160.x);
    r0i.w = bitcast<i32>(t160.y);
    // 277: mad r0.zw, cb0[64].xxxy, r5.x, r0.zzzw
    let t161 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t161.x);
    r0i.w = bitcast<i32>(t161.y);
    // 278: mad r0.zw, cb0[66].xxxy, r5.z, r0.zzzw
    let t162 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t162.x);
    r0i.w = bitcast<i32>(t162.y);
    // 279: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t163 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t163.x);
    r0i.w = bitcast<i32>(t163.y);
    // 280: sample_indexable(texture2d) r6.xyzw, r0.zwzz, t6.xyzw, s9
    let t164 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t164.x);
    r6i.y = bitcast<i32>(t164.y);
    r6i.z = bitcast<i32>(t164.z);
    r6.w = t164.w;
    // 281: mul r2.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t165 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(0.95, 0.95, 0.95);
    r2.x = t165.x;
    r2.y = t165.y;
    r2.z = t165.z;
    // 282: sample_indexable(texture2d) r3.xyz, v5.xyxx, t7.xyzw, s10
    let t166 = ac_sample(over4_tex, 8u, v5.xy, vec4<f32>(1.0)).xyz;
    r3i.x = bitcast<i32>(t166.x);
    r3i.y = bitcast<i32>(t166.y);
    r3i.z = bitcast<i32>(t166.z);
    // 283: mul r1.w, r3.x, cb4[20].z
    let t167 = bitcast<f32>(r3i.x) * m.ext[20].z;
    r1i.w = bitcast<i32>(t167);
    // 284: mul_sat r1.w, r6.w, r1.w
    let t168 = saturate(r6.w * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t168);
    // 285: lt r7.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t169 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = t169.x;
    r7i.y = t169.y;
    r7i.z = t169.z;
    // 286: mad r8.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t170 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r2.xyz;
    r8i.x = bitcast<i32>(t170.x);
    r8i.y = bitcast<i32>(t170.y);
    r8i.z = bitcast<i32>(t170.z);
    // 287: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t171 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t171.x);
    r8i.y = bitcast<i32>(t171.y);
    r8i.z = bitcast<i32>(t171.z);
    // 288: add r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t172 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r6i.x = bitcast<i32>(t172.x);
    r6i.y = bitcast<i32>(t172.y);
    r6i.z = bitcast<i32>(t172.z);
    // 289: mad r6.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t173 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r2.xyz;
    r6i.x = bitcast<i32>(t173.x);
    r6i.y = bitcast<i32>(t173.y);
    r6i.z = bitcast<i32>(t173.z);
    // 290: movc r6.xyz, r7.xyzx, r8.xyzx, r6.xyzx
    let t174 = select(r6i.xyz, r8i.xyz, (r7i.xyz != vec3<i32>(0i)));
    r6i.x = t174.x;
    r6i.y = t174.y;
    r6i.z = t174.z;
    // 291: mad r6.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r6.xyzx
    let t175 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t175.x);
    r6i.y = bitcast<i32>(t175.y);
    r6i.z = bitcast<i32>(t175.z);
    // 292: mad_sat r6.xyz, r1.w, r6.xyzx, r2.xyzx
    let t176 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r2.xyz);
    r6i.x = bitcast<i32>(t176.x);
    r6i.y = bitcast<i32>(t176.y);
    r6i.z = bitcast<i32>(t176.z);
    // 293: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t8.xyzw, s8
    let t177 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t177.x);
    r7i.y = bitcast<i32>(t177.y);
    r7i.z = bitcast<i32>(t177.z);
    r7.w = t177.w;
    // 294: mul r3.xy, r3.yzyy, cb4[17].yzyy
    let t178 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * m.ext[17].yz;
    r3i.x = bitcast<i32>(t178.x);
    r3i.y = bitcast<i32>(t178.y);
    // 295: mul_sat r1.w, r7.w, r3.x
    let t179 = saturate(r7.w * bitcast<f32>(r3i.x));
    r1i.w = bitcast<i32>(t179);
    // 296: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t180 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = t180.x;
    r8i.y = t180.y;
    r8i.z = t180.z;
    // 297: mad r9.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t181 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r9i.x = bitcast<i32>(t181.x);
    r9i.y = bitcast<i32>(t181.y);
    r9i.z = bitcast<i32>(t181.z);
    // 298: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t182 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t182.x);
    r9i.y = bitcast<i32>(t182.y);
    r9i.z = bitcast<i32>(t182.z);
    // 299: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t183 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t183.x);
    r7i.y = bitcast<i32>(t183.y);
    r7i.z = bitcast<i32>(t183.z);
    // 300: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t184 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t184.x);
    r7i.y = bitcast<i32>(t184.y);
    r7i.z = bitcast<i32>(t184.z);
    // 301: movc r7.xyz, r8.xyzx, r9.xyzx, r7.xyzx
    let t185 = select(r7i.xyz, r9i.xyz, (r8i.xyz != vec3<i32>(0i)));
    r7i.x = t185.x;
    r7i.y = t185.y;
    r7i.z = t185.z;
    // 302: add r7.xyz, -r6.xyzx, r7.xyzx
    let t186 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t186.x);
    r7i.y = bitcast<i32>(t186.y);
    r7i.z = bitcast<i32>(t186.z);
    // 303: mad_sat r6.xyz, r1.w, r7.xyzx, r6.xyzx
    let t187 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t187.x);
    r6i.y = bitcast<i32>(t187.y);
    r6i.z = bitcast<i32>(t187.z);
    // 304: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t9.xyzw, s6
    let t188 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t188.x);
    r7i.y = bitcast<i32>(t188.y);
    r7i.z = bitcast<i32>(t188.z);
    r7.w = t188.w;
    // 305: mul_sat r0.z, r3.y, r7.w
    let t189 = saturate(bitcast<f32>(r3i.y) * r7.w);
    r0i.z = bitcast<i32>(t189);
    // 306: lt r3.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t190 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r3i.x = t190.x;
    r3i.y = t190.y;
    r3i.z = t190.z;
    // 307: mad r8.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t191 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r8i.x = bitcast<i32>(t191.x);
    r8i.y = bitcast<i32>(t191.y);
    r8i.z = bitcast<i32>(t191.z);
    // 308: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t192 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t192.x);
    r8i.y = bitcast<i32>(t192.y);
    r8i.z = bitcast<i32>(t192.z);
    // 309: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t193 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t193.x);
    r7i.y = bitcast<i32>(t193.y);
    r7i.z = bitcast<i32>(t193.z);
    // 310: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t194 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t194.x);
    r7i.y = bitcast<i32>(t194.y);
    r7i.z = bitcast<i32>(t194.z);
    // 311: movc r3.xyz, r3.xyzx, r8.xyzx, r7.xyzx
    let t195 = select(r7i.xyz, r8i.xyz, (r3i.xyz != vec3<i32>(0i)));
    r3i.x = t195.x;
    r3i.y = t195.y;
    r3i.z = t195.z;
    // 312: add r3.xyz, -r6.xyzx, r3.xyzx
    let t196 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t196.x);
    r3i.y = bitcast<i32>(t196.y);
    r3i.z = bitcast<i32>(t196.z);
    // 313: mad_sat r3.xyz, r0.z, r3.xyzx, r6.xyzx
    let t197 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r3i.x = bitcast<i32>(t197.x);
    r3i.y = bitcast<i32>(t197.y);
    r3i.z = bitcast<i32>(t197.z);
    // 314: mad r3.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r3.xyzx
    let t198 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t198.x);
    r3i.y = bitcast<i32>(t198.y);
    r3i.z = bitcast<i32>(t198.z);
    // 315: mad r2.xyz, cb4[17].w, r3.xyzx, r2.xyzx
    let t199 = m.ext[17].www * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r2.xyz;
    r2.x = t199.x;
    r2.y = t199.y;
    r2.z = t199.z;
    // 316: mad r0.zw, v5.xxxy, cb4[15].xxxy, cb4[15].zzzw
    let t200 = v5.xy * m.ext[15].xy + m.ext[15].zw;
    r0i.z = bitcast<i32>(t200.x);
    r0i.w = bitcast<i32>(t200.y);
    // 317: sample_indexable(texture2d) r0.zw, r0.zwzz, t10.ywxz, s11
    let t201 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xz;
    r0i.z = bitcast<i32>(t201.x);
    r0i.w = bitcast<i32>(t201.y);
    // 318: mul r0.z, r0.z, cb4[2].w
    let t202 = bitcast<f32>(r0i.z) * m.ext[2].w;
    r0i.z = bitcast<i32>(t202);
    // 319: add r3.xyz, -r2.xyzx, cb4[2].xyzx
    let t203 = (-r2.xyz) + m.ext[2].xyz;
    r3i.x = bitcast<i32>(t203.x);
    r3i.y = bitcast<i32>(t203.y);
    r3i.z = bitcast<i32>(t203.z);
    // 320: mad r2.xyz, r0.z, r3.xyzx, r2.xyzx
    let t204 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r2.xyz;
    r2.x = t204.x;
    r2.y = t204.y;
    r2.z = t204.z;
    // 321: dp3 r0.z, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t205 = dot(r2.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t205);
    // 322: add r3.xyz, -r2.xyzx, r0.z
    let t206 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3i.x = bitcast<i32>(t206.x);
    r3i.y = bitcast<i32>(t206.y);
    r3i.z = bitcast<i32>(t206.z);
    // 323: mad r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r2.xyzx
    let t207 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + r2.xyz;
    r3i.x = bitcast<i32>(t207.x);
    r3i.y = bitcast<i32>(t207.y);
    r3i.z = bitcast<i32>(t207.z);
    // 324: add r4.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t208 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r4i.x = bitcast<i32>(t208.x);
    r4i.y = bitcast<i32>(t208.y);
    r4i.z = bitcast<i32>(t208.z);
    // 325: dp3 r0.z, r4.xyzx, r4.xyzx
    let t209 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r0i.z = bitcast<i32>(t209);
    // 326: rsq r0.z, r0.z
    let t210 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t210);
    // 327: mul r4.xyz, r0.z, r4.xyzx
    let t211 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t211.x);
    r4i.y = bitcast<i32>(t211.y);
    r4i.z = bitcast<i32>(t211.z);
    // 328: dp3 r0.z, r4.xyzx, r5.xyzx
    let t212 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r0i.z = bitcast<i32>(t212);
    // 329: add r0.z, r0.z, l(1.00000000e+00)
    let t213 = bitcast<f32>(r0i.z) + 1.0;
    r0i.z = bitcast<i32>(t213);
    // 330: mad_sat r4.y, r0.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t214 = saturate(bitcast<f32>(r0i.z) * -0.5 + 1.0);
    r4i.y = bitcast<i32>(t214);
    // 331: mul r0.z, r4.y, l(5.00000000e-01)
    let t215 = bitcast<f32>(r4i.y) * 0.5;
    r0i.z = bitcast<i32>(t215);
    // 332: add r3.xyz, r3.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t216 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r3i.x = bitcast<i32>(t216.x);
    r3i.y = bitcast<i32>(t216.y);
    r3i.z = bitcast<i32>(t216.z);
    // 333: mad r3.xyz, r0.z, r3.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t217 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r3i.x = bitcast<i32>(t217.x);
    r3i.y = bitcast<i32>(t217.y);
    r3i.z = bitcast<i32>(t217.z);
    // 334: mul r3.xyz, r2.xyzx, r3.xyzx
    let t218 = r2.xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t218.x);
    r3i.y = bitcast<i32>(t218.y);
    r3i.z = bitcast<i32>(t218.z);
    // 335: mad r6.xyz, r3.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t219 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r6i.x = bitcast<i32>(t219.x);
    r6i.y = bitcast<i32>(t219.y);
    r6i.z = bitcast<i32>(t219.z);
    // 336: add r0.z, r6.y, r6.x
    let t220 = bitcast<f32>(r6i.y) + bitcast<f32>(r6i.x);
    r0i.z = bitcast<i32>(t220);
    // 337: add r0.z, r6.z, r0.z
    let t221 = bitcast<f32>(r6i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t221);
    // 338: mad r7.xyz, r0.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t222 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r7i.x = bitcast<i32>(t222.x);
    r7i.y = bitcast<i32>(t222.y);
    r7i.z = bitcast<i32>(t222.z);
    // 339: mad r0.z, r7.x, l(7.50000000e-01), l(1.00000000e+00)
    let t223 = bitcast<f32>(r7i.x) * 0.75 + 1.0;
    r0i.z = bitcast<i32>(t223);
    // 340: dp3 r1.w, v7.xyzx, v7.xyzx
    let t224 = dot(v7.xyz, v7.xyz);
    r1i.w = bitcast<i32>(t224);
    // 341: rsq r1.w, r1.w
    let t225 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t225);
    // 342: mul r8.xyz, r1.w, v7.xyzx
    let t226 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * v7.xyz;
    r8i.x = bitcast<i32>(t226.x);
    r8i.y = bitcast<i32>(t226.y);
    r8i.z = bitcast<i32>(t226.z);
    // 343: max r4.z, cb0[7].y, cb0[7].x
    let t227 = max(ac_light_color().y, ac_light_color().x);
    r4i.z = bitcast<i32>(t227);
    // 344: max r4.z, r4.z, cb0[7].z
    let t228 = max(bitcast<f32>(r4i.z), ac_light_color().z);
    r4i.z = bitcast<i32>(t228);
    // 345: add r4.z, r4.z, l(1.00000001e-07)
    let t229 = bitcast<f32>(r4i.z) + 1.0e-7;
    r4i.z = bitcast<i32>(t229);
    // 346: div r9.xyz, cb0[7].xyzx, r4.z
    let t230 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z));
    r9i.x = bitcast<i32>(t230.x);
    r9i.y = bitcast<i32>(t230.y);
    r9i.z = bitcast<i32>(t230.z);
    // 347: dp3 r6.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r6.w = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 348: mul_sat r6.w, r6.w, l(1.00000000e+01)
    r6.w = saturate(r6.w * 10.0);
    // 349: mad r7.x, r6.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t231 = r6.w * -2.0 + 3.0;
    r7i.x = bitcast<i32>(t231);
    // 350: mul r6.w, r6.w, r6.w
    r6.w = r6.w * r6.w;
    // 351: mul r6.w, r6.w, r7.x
    r6.w = r6.w * bitcast<f32>(r7i.x);
    // 352: dp3 r7.x, cb0[6].xyzx, cb0[6].xyzx
    let t232 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r7i.x = bitcast<i32>(t232);
    // 353: max r7.x, r7.x, l(1.17549435e-38)
    let t233 = max(bitcast<f32>(r7i.x), 1.1754944e-38);
    r7i.x = bitcast<i32>(t233);
    // 354: rsq r7.x, r7.x
    let t234 = inverseSqrt(bitcast<f32>(r7i.x));
    r7i.x = bitcast<i32>(t234);
    // 355: mul r10.xyz, r7.x, cb0[6].xyzx
    let t235 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r10.x = t235.x;
    r10.y = t235.y;
    r10.z = t235.z;
    // 356: min r6.w, r6.w, l(1.00000000e+00)
    r6.w = min(r6.w, 1.0);
    // 357: mad r11.xyz, cb0[6].xyzx, r7.x, -r1.xyzx
    let t236 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r11.x = t236.x;
    r11.y = t236.y;
    r11.z = t236.z;
    // 358: mad r11.xyz, r6.w, r11.xyzx, r1.xyzx
    let t237 = r6.www * r11.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r11.x = t237.x;
    r11.y = t237.y;
    r11.z = t237.z;
    // 359: dp3 r6.w, r11.xyzx, r5.xyzx
    r6.w = dot(r11.xyz, vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    // 360: mov_sat r7.w, r6.w
    r7.w = saturate(r6.w);
    // 361: mad r11.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t238 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r11.x = t238.x;
    r11.y = t238.y;
    // 362: sample_indexable(texture2d) r11.xyz, r11.xyxx, t11.xyzw, s13
    let t239 = ac_sample(detail_tex, 2u, r11.xy, vec4<f32>(0.0)).xyz;
    r11.x = t239.x;
    r11.y = t239.y;
    r11.z = t239.z;
    // 363: add r11.yw, -r11.yyyz, l(0.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t240 = (-r11.yz) + vec2<f32>(1.0, 1.0);
    r11.y = t240.x;
    r11.w = t240.y;
    // 364: max r12.xy, cb4[21].xyxx, l(1.00000005e-03, 9.99999978e-03, 0.00000000e+00, 0.00000000e+00)
    let t241 = max(m.ext[21].xy, vec2<f32>(0.001, 0.01));
    r12.x = t241.x;
    r12.y = t241.y;
    // 365: min r12.xy, r12.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t242 = min(r12.xy, vec2<f32>(1.0, 1.0));
    r12.x = t242.x;
    r12.y = t242.y;
    // 366: add r8.w, -r11.y, l(1.00000000e+00)
    r8.w = (-r11.y) + 1.0;
    // 367: mul r9.w, r12.x, r8.w
    r9.w = r12.x * r8.w;
    // 368: mul r10.w, r9.w, cb4[10].z
    r10.w = r9.w * m.ext[10].z;
    // 369: mov_sat r10.w, r10.w
    r10.w = saturate(r10.w);
    // 370: add r10.w, -r10.w, l(1.00000000e+00)
    r10.w = (-r10.w) + 1.0;
    // 371: mul r7.w, r7.w, r10.w
    r7.w = r7.w * r10.w;
    // 372: mul r7.w, r7.w, l(9.52381015e-01)
    r7.w = r7.w * 0.952381;
    // 373: sample_c_lz_indexable(texture2d) r12.z, v4.xyxx, t14.x, s0, v4.z
    r12.z = ac_shadow;
    // 374: add r12.w, -cb3[27].x, l(1.00000000e+00)
    let t243 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r12i.w = bitcast<i32>(t243);
    // 375: mad r12.z, r12.z, cb3[27].x, r12.w
    r12.z = r12.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r12i.w);
    // 376: ge r12.w, l(0.00000000e+00), v4.z
    r12i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 377: ge r13.x, v4.z, l(1.00000000e+00)
    r13i.x = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 378: or r12.w, r12.w, r13.x
    r12i.w = r12i.w | r13i.x;
    // 379: movc r12.z, r12.w, l(1.00000000e+00), r12.z
    r12.z = select(r12.z, 1.0, (r12i.w != i32(0i)));
    // 380: mul r12.z, r12.z, cb2[11].z
    r12.z = r12.z * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 381: sample_indexable(texture2d) r7.w, r7.w, t12.xzwy, s12
    r7.w = textureSampleLevel(lamp_tex, ramp_samp, r7.ww, 0.0).y;
    // 382: div r0.xy, r0.xyxx, v1.w
    let t244 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t244.x);
    r0i.y = bitcast<i32>(t244.y);
    // 383: min r12.w, cb0[11].x, cb2[11].y
    let t245 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r12i.w = bitcast<i32>(t245);
    // 384: ftoi r12.w, r12.w
    r12i.w = i32(bitcast<f32>(r12i.w));
    // 385: add r13.xyz, v2.xyzx, -cb0[20].xyzx
    let t246 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r13i.x = bitcast<i32>(t246.x);
    r13i.y = bitcast<i32>(t246.y);
    r13i.z = bitcast<i32>(t246.z);
    // 386: dp3 r13.x, r13.xyzx, r13.xyzx
    let t247 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t247);
    // 387: mad_sat r13.x, r13.x, cb3[31].x, cb3[31].y
    let t248 = saturate(bitcast<f32>(r13i.x) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r13i.x = bitcast<i32>(t248);
    // 388: mov r13.yzw, l(0, 0, 0, 0)
    let t249 = vec3<i32>(0i, 0i, 0i);
    r13i.y = t249.x;
    r13i.z = t249.y;
    r13i.w = t249.z;
    // 389: mov r14.x, l(0)
    r14i.x = 0i;
    // 390: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 391: uge r14.y, r14.x, r12.w
        r14i.y = select(i32(0i), i32(-1i), bitcast<u32>(r14i.x) >= bitcast<u32>(r12i.w));
        // 392: breakp_nz r14.y
        if (r14i.y != 0i) { break; }
        // 393: ushr r14.y, r14.x, l(2)
        r14i.y = bitcast<i32>(bitcast<u32>(r14i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 394: and r14.z, r14.x, l(3)
        r14i.z = r14i.x & 3i;
        // 395: dp4 r14.y, cb2[r14.y + 12].xyzw, icb[r14.z + 0].xyzw
        let t250 = dot(ac_per_draw(r14i.y + 12).xyzw, ac_acs_glow_icb[r14i.z + 0].xyzw);
        r14i.y = bitcast<i32>(t250);
        // 396: ftoi r14.y, r14.y
        r14i.y = i32(bitcast<f32>(r14i.y));
        // 397: mad r15.xyz, -v2.xyzx, cb1[r14.y + 0].w, cb1[r14.y + 0].xyzx
        let t251 = (-v2.xyz) * ac_add_light(i, r14i.y, 0).www + ac_add_light(i, r14i.y, 0).xyz;
        r15i.x = bitcast<i32>(t251.x);
        r15i.y = bitcast<i32>(t251.y);
        r15.z = t251.z;
        // 398: dp3 r14.z, r15.xyzx, r15.xyzx
        let t252 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z));
        r14i.z = bitcast<i32>(t252);
        // 399: max r14.z, r14.z, l(6.10351563e-05)
        let t253 = max(bitcast<f32>(r14i.z), 6.1035156e-5);
        r14i.z = bitcast<i32>(t253);
        // 400: rsq r14.w, r14.z
        let t254 = inverseSqrt(bitcast<f32>(r14i.z));
        r14i.w = bitcast<i32>(t254);
        // 401: mul r15.xyz, r14.w, r15.xyzx
        let t255 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z);
        r15i.x = bitcast<i32>(t255.x);
        r15i.y = bitcast<i32>(t255.y);
        r15.z = t255.z;
        // 402: rcp r14.w, r14.z
        let t256 = 1.0 / bitcast<f32>(r14i.z);
        r14i.w = bitcast<i32>(t256);
        // 403: mul r14.z, r14.z, cb1[r14.y + 512].x
        let t257 = bitcast<f32>(r14i.z) * ac_add_light(i, r14i.y, 512).x;
        r14i.z = bitcast<i32>(t257);
        // 404: mad r14.z, -r14.z, r14.z, l(1.00000000e+00)
        let t258 = (-bitcast<f32>(r14i.z)) * bitcast<f32>(r14i.z) + 1.0;
        r14i.z = bitcast<i32>(t258);
        // 405: max r14.z, r14.z, l(0.00000000e+00)
        let t259 = max(bitcast<f32>(r14i.z), 0.0);
        r14i.z = bitcast<i32>(t259);
        // 406: mul r14.z, r14.z, r14.z
        let t260 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t260);
        // 407: mul r14.z, r14.z, r14.w
        let t261 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.w);
        r14i.z = bitcast<i32>(t261);
        // 408: dp3 r14.w, cb1[r14.y + 768].xyzx, r15.xyzx
        let t262 = dot(ac_add_light(i, r14i.y, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z));
        r14i.w = bitcast<i32>(t262);
        // 409: mad_sat r14.w, r14.w, cb1[r14.y + 512].z, cb1[r14.y + 512].w
        let t263 = saturate(bitcast<f32>(r14i.w) * ac_add_light(i, r14i.y, 512).z + ac_add_light(i, r14i.y, 512).w);
        r14i.w = bitcast<i32>(t263);
        // 410: mul r14.w, r14.w, r14.w
        let t264 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t264);
        // 411: mul r14.z, r14.w, r14.z
        let t265 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t265);
        // 412: ftoi r14.w, cb3[r14.y + 33].w
        r14i.w = i32(ac_add_shadow(r14i.y, 33).w);
        // 413: ige r15.w, r14.w, l(0)
        r15i.w = select(i32(0i), i32(-1i), r14i.w >= 0i);
        // 414: if_nz r15.w
        if (r15i.w != 0i) {
            // 415: ne r15.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.y + 33].z
            r15i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r14i.y, 33).z);
            // 416: if_nz r15.w
            if (r15i.w != 0i) {
                // 417: ge r16.xyz, |r15.zzyz|, |r15.xyxx|
                let t266 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(r15.z, r15.z, bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.x = t266.x;
                r16i.y = t266.y;
                r16i.z = t266.z;
                // 418: and r15.w, r16.y, r16.x
                r15i.w = r16i.y & r16i.x;
                // 419: lt r16.xyw, -r15.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t267 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(r15.z, bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t267.x;
                r16i.y = t267.y;
                r16i.w = t267.z;
                // 420: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t268 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t268.x;
                r16i.y = t268.y;
                // 421: and r16.w, r16.w, l(1065353216)
                r16i.w = r16i.w & 1065353216i;
                // 422: movc r16.y, r16.z, r16.y, r16.w
                r16i.y = select(r16i.w, r16i.y, (r16i.z != i32(0i)));
                // 423: movc r15.w, r15.w, r16.x, r16.y
                r15i.w = select(r16i.y, r16i.x, (r15i.w != i32(0i)));
                // 424: round_z r16.x, cb3[r14.y + 33].w
                let t269 = trunc(ac_add_shadow(r14i.y, 33).w);
                r16i.x = bitcast<i32>(t269);
                // 425: add r15.w, r15.w, r16.x
                let t270 = bitcast<f32>(r15i.w) + bitcast<f32>(r16i.x);
                r15i.w = bitcast<i32>(t270);
                // 426: ftoi r14.w, r15.w
                r14i.w = i32(bitcast<f32>(r15i.w));
                // 427: endif
            }
            // 428: ishl r14.w, r14.w, l(2)
            r14i.w = r14i.w << (bitcast<u32>(2i) & u32(31u));
            // 429: mul r16.xyzw, v2.y, cb3[r14.w + 290].xyzw
            let t271 = v2.yyyy * ac_add_shadow(r14i.w, 290).xyzw;
            r16i.x = bitcast<i32>(t271.x);
            r16i.y = bitcast<i32>(t271.y);
            r16i.z = bitcast<i32>(t271.z);
            r16i.w = bitcast<i32>(t271.w);
            // 430: mad r16.xyzw, cb3[r14.w + 289].xyzw, v2.x, r16.xyzw
            let t272 = ac_add_shadow(r14i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t272.x);
            r16i.y = bitcast<i32>(t272.y);
            r16i.z = bitcast<i32>(t272.z);
            r16i.w = bitcast<i32>(t272.w);
            // 431: mad r16.xyzw, cb3[r14.w + 291].xyzw, v2.z, r16.xyzw
            let t273 = ac_add_shadow(r14i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t273.x);
            r16i.y = bitcast<i32>(t273.y);
            r16i.z = bitcast<i32>(t273.z);
            r16i.w = bitcast<i32>(t273.w);
            // 432: add r16.xyzw, r16.xyzw, cb3[r14.w + 292].xyzw
            let t274 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + ac_add_shadow(r14i.w, 292).xyzw;
            r16i.x = bitcast<i32>(t274.x);
            r16i.y = bitcast<i32>(t274.y);
            r16i.z = bitcast<i32>(t274.z);
            r16i.w = bitcast<i32>(t274.w);
            // 433: div r16.xyz, r16.xyzx, r16.w
            let t275 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t275.x);
            r16i.y = bitcast<i32>(t275.y);
            r16i.z = bitcast<i32>(t275.z);
            // 434: sample_c_lz_indexable(texture2d) r14.w, r16.xyxx, t15.x, s0, r16.z
            let t276 = 1.0;
            r14i.w = bitcast<i32>(t276);
            // 435: add r15.w, l(1.00000000e+00), -cb3[r14.y + 33].x
            let t277 = 1.0 + (-ac_add_shadow(r14i.y, 33).x);
            r15i.w = bitcast<i32>(t277);
            // 436: mad r14.w, r14.w, cb3[r14.y + 33].x, r15.w
            let t278 = bitcast<f32>(r14i.w) * ac_add_shadow(r14i.y, 33).x + bitcast<f32>(r15i.w);
            r14i.w = bitcast<i32>(t278);
            // 437: ge r15.w, l(0.00000000e+00), r16.z
            r15i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 438: ge r16.x, r16.z, l(1.00000000e+00)
            r16i.x = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 439: or r15.w, r15.w, r16.x
            r15i.w = r15i.w | r16i.x;
            // 440: movc r14.w, r15.w, l(1.00000000e+00), r14.w
            r14i.w = select(r14i.w, bitcast<i32>(1.0), (r15i.w != i32(0i)));
            // 441: else
        } else {
            // 442: mov r14.w, l(1.00000000e+00)
            r14i.w = bitcast<i32>(1.0);
            // 443: endif
        }
        // 444: add r15.w, -r14.w, l(1.00000000e+00)
        let t279 = (-bitcast<f32>(r14i.w)) + 1.0;
        r15i.w = bitcast<i32>(t279);
        // 445: mad r14.w, r13.x, r15.w, r14.w
        let t280 = bitcast<f32>(r13i.x) * bitcast<f32>(r15i.w) + bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t280);
        // 446: and r15.w, cb2[10].x, cb1[r14.y + 1280].x
        r15i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r14i.y, 1280).x);
        // 447: mul r14.z, r14.w, r14.z
        let t281 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z);
        r14i.z = bitcast<i32>(t281);
        // 448: mul r14.yzw, r14.z, cb1[r14.y + 256].xxyz
        let t282 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * ac_add_light(i, r14i.y, 256).xyz;
        r14i.y = bitcast<i32>(t282.x);
        r14i.z = bitcast<i32>(t282.y);
        r14i.w = bitcast<i32>(t282.z);
        // 449: dp3_sat r15.x, r5.xyzx, r15.xyzx
        let t283 = saturate(dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z)));
        r15i.x = bitcast<i32>(t283);
        // 450: mad r14.yzw, r14.yyzw, r15.x, r13.yyzw
        let t284 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
        r14i.y = bitcast<i32>(t284.x);
        r14i.z = bitcast<i32>(t284.y);
        r14i.w = bitcast<i32>(t284.z);
        // 451: movc r13.yzw, r15.w, r14.yyzw, r13.yyzw
        let t285 = select(r13i.yzw, r14i.yzw, (r15i.www != vec3<i32>(0i)));
        r13i.y = t285.x;
        r13i.z = t285.y;
        r13i.w = t285.z;
        // 452: iadd r14.x, r14.x, l(1)
        r14i.x = r14i.x + 1i;
        // 453: endloop
    }
    // 454: mov r14.xyzw, l(0, 0, 0, 0)
    r14i = vec4<i32>(0i, 0i, 0i, 0i);
    // 455: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 456: uge r15.x, r14.w, r12.w
        r15i.x = select(i32(0i), i32(-1i), bitcast<u32>(r14i.w) >= bitcast<u32>(r12i.w));
        // 457: breakp_nz r15.x
        if (r15i.x != 0i) { break; }
        // 458: ushr r15.x, r14.w, l(2)
        r15i.x = bitcast<i32>(bitcast<u32>(r14i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 459: and r15.y, r14.w, l(3)
        r15i.y = r14i.w & 3i;
        // 460: dp4 r15.x, cb2[r15.x + 12].xyzw, icb[r15.y + 0].xyzw
        let t286 = dot(ac_per_draw(r15i.x + 12).xyzw, ac_acs_glow_icb[r15i.y + 0].xyzw);
        r15i.x = bitcast<i32>(t286);
        // 461: ftoi r15.x, r15.x
        r15i.x = i32(bitcast<f32>(r15i.x));
        // 462: mad r15.yzw, -v2.xxyz, cb1[r15.x + 0].w, cb1[r15.x + 0].xxyz
        let t287 = (-v2.xyz) * ac_add_light(i, r15i.x, 0).www + ac_add_light(i, r15i.x, 0).xyz;
        r15i.y = bitcast<i32>(t287.x);
        r15.z = t287.y;
        r15i.w = bitcast<i32>(t287.z);
        // 463: dp3 r16.x, r15.yzwy, r15.yzwy
        let t288 = dot(vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)));
        r16i.x = bitcast<i32>(t288);
        // 464: max r16.x, r16.x, l(6.10351563e-05)
        let t289 = max(bitcast<f32>(r16i.x), 6.1035156e-5);
        r16i.x = bitcast<i32>(t289);
        // 465: rsq r16.y, r16.x
        let t290 = inverseSqrt(bitcast<f32>(r16i.x));
        r16i.y = bitcast<i32>(t290);
        // 466: mul r15.yzw, r15.yyzw, r16.y
        let t291 = vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y), bitcast<f32>(r16i.y));
        r15i.y = bitcast<i32>(t291.x);
        r15.z = t291.y;
        r15i.w = bitcast<i32>(t291.z);
        // 467: rcp r16.y, r16.x
        let t292 = 1.0 / bitcast<f32>(r16i.x);
        r16i.y = bitcast<i32>(t292);
        // 468: mul r16.x, r16.x, cb1[r15.x + 512].x
        let t293 = bitcast<f32>(r16i.x) * ac_add_light(i, r15i.x, 512).x;
        r16i.x = bitcast<i32>(t293);
        // 469: mad r16.x, -r16.x, r16.x, l(1.00000000e+00)
        let t294 = (-bitcast<f32>(r16i.x)) * bitcast<f32>(r16i.x) + 1.0;
        r16i.x = bitcast<i32>(t294);
        // 470: max r16.x, r16.x, l(0.00000000e+00)
        let t295 = max(bitcast<f32>(r16i.x), 0.0);
        r16i.x = bitcast<i32>(t295);
        // 471: mul r16.x, r16.x, r16.x
        let t296 = bitcast<f32>(r16i.x) * bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t296);
        // 472: mul r16.x, r16.x, r16.y
        let t297 = bitcast<f32>(r16i.x) * bitcast<f32>(r16i.y);
        r16i.x = bitcast<i32>(t297);
        // 473: dp3 r16.y, cb1[r15.x + 768].xyzx, r15.yzwy
        let t298 = dot(ac_add_light(i, r15i.x, 768).xyz, vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)));
        r16i.y = bitcast<i32>(t298);
        // 474: mad_sat r16.y, r16.y, cb1[r15.x + 512].z, cb1[r15.x + 512].w
        let t299 = saturate(bitcast<f32>(r16i.y) * ac_add_light(i, r15i.x, 512).z + ac_add_light(i, r15i.x, 512).w);
        r16i.y = bitcast<i32>(t299);
        // 475: mul r16.y, r16.y, r16.y
        let t300 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.y);
        r16i.y = bitcast<i32>(t300);
        // 476: mul r16.x, r16.y, r16.x
        let t301 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t301);
        // 477: ftoi r16.y, cb3[r15.x + 33].w
        r16i.y = i32(ac_add_shadow(r15i.x, 33).w);
        // 478: ige r16.z, r16.y, l(0)
        r16i.z = select(i32(0i), i32(-1i), r16i.y >= 0i);
        // 479: if_nz r16.z
        if (r16i.z != 0i) {
            // 480: ne r16.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r15.x + 33].z
            r16i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r15i.x, 33).z);
            // 481: if_nz r16.z
            if (r16i.z != 0i) {
                // 482: ge r17.xyz, |r15.wwzw|, |r15.yzyy|
                let t302 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), r15.z)) >= abs(vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.y))));
                r17i.x = t302.x;
                r17i.y = t302.y;
                r17i.z = t302.z;
                // 483: and r16.z, r17.y, r17.x
                r16i.z = r17i.y & r17i.x;
                // 484: lt r17.xyw, -r15.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t303 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.w), r15.z, bitcast<f32>(r15i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t303.x;
                r17i.y = t303.y;
                r17i.w = t303.z;
                // 485: movc r17.xy, r17.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t304 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r17i.x = t304.x;
                r17i.y = t304.y;
                // 486: and r16.w, r17.w, l(1065353216)
                r16i.w = r17i.w & 1065353216i;
                // 487: movc r16.w, r17.z, r17.y, r16.w
                r16i.w = select(r16i.w, r17i.y, (r17i.z != i32(0i)));
                // 488: movc r16.z, r16.z, r17.x, r16.w
                r16i.z = select(r16i.w, r17i.x, (r16i.z != i32(0i)));
                // 489: round_z r16.w, cb3[r15.x + 33].w
                let t305 = trunc(ac_add_shadow(r15i.x, 33).w);
                r16i.w = bitcast<i32>(t305);
                // 490: add r16.z, r16.z, r16.w
                let t306 = bitcast<f32>(r16i.z) + bitcast<f32>(r16i.w);
                r16i.z = bitcast<i32>(t306);
                // 491: ftoi r16.y, r16.z
                r16i.y = i32(bitcast<f32>(r16i.z));
                // 492: endif
            }
            // 493: ishl r16.y, r16.y, l(2)
            r16i.y = r16i.y << (bitcast<u32>(2i) & u32(31u));
            // 494: mul r17.xyzw, v2.y, cb3[r16.y + 290].xyzw
            let t307 = v2.yyyy * ac_add_shadow(r16i.y, 290).xyzw;
            r17i.x = bitcast<i32>(t307.x);
            r17i.y = bitcast<i32>(t307.y);
            r17i.z = bitcast<i32>(t307.z);
            r17i.w = bitcast<i32>(t307.w);
            // 495: mad r17.xyzw, cb3[r16.y + 289].xyzw, v2.x, r17.xyzw
            let t308 = ac_add_shadow(r16i.y, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t308.x);
            r17i.y = bitcast<i32>(t308.y);
            r17i.z = bitcast<i32>(t308.z);
            r17i.w = bitcast<i32>(t308.w);
            // 496: mad r17.xyzw, cb3[r16.y + 291].xyzw, v2.z, r17.xyzw
            let t309 = ac_add_shadow(r16i.y, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t309.x);
            r17i.y = bitcast<i32>(t309.y);
            r17i.z = bitcast<i32>(t309.z);
            r17i.w = bitcast<i32>(t309.w);
            // 497: add r17.xyzw, r17.xyzw, cb3[r16.y + 292].xyzw
            let t310 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + ac_add_shadow(r16i.y, 292).xyzw;
            r17i.x = bitcast<i32>(t310.x);
            r17i.y = bitcast<i32>(t310.y);
            r17i.z = bitcast<i32>(t310.z);
            r17i.w = bitcast<i32>(t310.w);
            // 498: div r16.yzw, r17.xxyz, r17.w
            let t311 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
            r16i.y = bitcast<i32>(t311.x);
            r16i.z = bitcast<i32>(t311.y);
            r16i.w = bitcast<i32>(t311.z);
            // 499: sample_c_lz_indexable(texture2d) r16.y, r16.yzyy, t15.x, s0, r16.w
            let t312 = 1.0;
            r16i.y = bitcast<i32>(t312);
            // 500: add r16.z, l(1.00000000e+00), -cb3[r15.x + 33].x
            let t313 = 1.0 + (-ac_add_shadow(r15i.x, 33).x);
            r16i.z = bitcast<i32>(t313);
            // 501: mad r16.y, r16.y, cb3[r15.x + 33].x, r16.z
            let t314 = bitcast<f32>(r16i.y) * ac_add_shadow(r15i.x, 33).x + bitcast<f32>(r16i.z);
            r16i.y = bitcast<i32>(t314);
            // 502: ge r16.z, l(0.00000000e+00), r16.w
            r16i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.w));
            // 503: ge r16.w, r16.w, l(1.00000000e+00)
            r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.w) >= 1.0);
            // 504: or r16.z, r16.w, r16.z
            r16i.z = r16i.w | r16i.z;
            // 505: movc r16.y, r16.z, l(1.00000000e+00), r16.y
            r16i.y = select(r16i.y, bitcast<i32>(1.0), (r16i.z != i32(0i)));
            // 506: else
        } else {
            // 507: mov r16.y, l(1.00000000e+00)
            r16i.y = bitcast<i32>(1.0);
            // 508: endif
        }
        // 509: add r16.z, -r16.y, l(1.00000000e+00)
        let t315 = (-bitcast<f32>(r16i.y)) + 1.0;
        r16i.z = bitcast<i32>(t315);
        // 510: mad r16.y, r13.x, r16.z, r16.y
        let t316 = bitcast<f32>(r13i.x) * bitcast<f32>(r16i.z) + bitcast<f32>(r16i.y);
        r16i.y = bitcast<i32>(t316);
        // 511: and r16.z, cb2[10].x, cb1[r15.x + 1280].x
        r16i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r15i.x, 1280).x);
        // 512: mul r16.x, r16.y, r16.x
        let t317 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t317);
        // 513: mul r16.xyw, r16.x, cb1[r15.x + 256].xyxz
        let t318 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) * ac_add_light(i, r15i.x, 256).xyz;
        r16i.x = bitcast<i32>(t318.x);
        r16i.y = bitcast<i32>(t318.y);
        r16i.w = bitcast<i32>(t318.z);
        // 514: dp3 r15.x, r15.yzwy, r5.xyzx
        let t319 = dot(vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
        r15i.x = bitcast<i32>(t319);
        // 515: mad r15.x, r15.x, l(5.00000000e-01), l(5.00000000e-01)
        let t320 = bitcast<f32>(r15i.x) * 0.5 + 0.5;
        r15i.x = bitcast<i32>(t320);
        // 516: mad r15.xyz, r15.x, r16.xywx, r14.xyzx
        let t321 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.w)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t321.x);
        r15i.y = bitcast<i32>(t321.y);
        r15.z = t321.z;
        // 517: movc r14.xyz, r16.z, r15.xyzx, r14.xyzx
        let t322 = select(r14i.xyz, vec3<i32>(r15i.x, r15i.y, bitcast<i32>(r15.z)), (r16i.zzz != vec3<i32>(0i)));
        r14i.x = t322.x;
        r14i.y = t322.y;
        r14i.z = t322.z;
        // 518: iadd r14.w, r14.w, l(1)
        r14i.w = r14i.w + 1i;
        // 519: endloop
    }
    // 520: add r14.xyz, -r13.yzwy, r14.xyzx
    let t323 = (-vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t323.x);
    r14i.y = bitcast<i32>(t323.y);
    r14i.z = bitcast<i32>(t323.z);
    // 521: mad r13.xyz, r14.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r13.yzwy
    let t324 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t324.x);
    r13i.y = bitcast<i32>(t324.y);
    r13i.z = bitcast<i32>(t324.z);
    // 522: log r14.xyz, r13.xyzx
    let t325 = log2(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r14i.x = bitcast<i32>(t325.x);
    r14i.y = bitcast<i32>(t325.y);
    r14i.z = bitcast<i32>(t325.z);
    // 523: mul r14.xyz, r14.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t326 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r14i.x = bitcast<i32>(t326.x);
    r14i.y = bitcast<i32>(t326.y);
    r14i.z = bitcast<i32>(t326.z);
    // 524: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t327 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r14i.x = bitcast<i32>(t327.x);
    r14i.y = bitcast<i32>(t327.y);
    r14i.z = bitcast<i32>(t327.z);
    // 525: min r14.xyz, r14.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t328 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r14i.x = bitcast<i32>(t328.x);
    r14i.y = bitcast<i32>(t328.y);
    r14i.z = bitcast<i32>(t328.z);
    // 526: mov_sat r13.xyz, r13.xyzx
    let t329 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r13i.x = bitcast<i32>(t329.x);
    r13i.y = bitcast<i32>(t329.y);
    r13i.z = bitcast<i32>(t329.z);
    // 527: add r13.xyz, r14.xyzx, r13.xyzx
    let t330 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t330.x);
    r13i.y = bitcast<i32>(t330.y);
    r13i.z = bitcast<i32>(t330.z);
    // 528: dp3 r12.w, r13.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t331 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r12i.w = bitcast<i32>(t331);
    // 529: add r13.w, -r7.w, l(1.00000000e+00)
    let t332 = (-r7.w) + 1.0;
    r13i.w = bitcast<i32>(t332);
    // 530: mad_sat r13.w, r12.z, r13.w, r12.w
    let t333 = saturate(r12.z * bitcast<f32>(r13i.w) + bitcast<f32>(r12i.w));
    r13i.w = bitcast<i32>(t333);
    // 531: add r14.xy, r13.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t334 = vec2<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) + vec2<f32>(-0.7, -0.3);
    r14i.x = bitcast<i32>(t334.x);
    r14i.y = bitcast<i32>(t334.y);
    // 532: mul_sat r14.xy, r14.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t335 = saturate(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r14i.x = bitcast<i32>(t335.x);
    r14i.y = bitcast<i32>(t335.y);
    // 533: mad r14.zw, r14.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t336 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.z = bitcast<i32>(t336.x);
    r14i.w = bitcast<i32>(t336.y);
    // 534: mul r14.xy, r14.xyxx, r14.xyxx
    let t337 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r14i.x = bitcast<i32>(t337.x);
    r14i.y = bitcast<i32>(t337.y);
    // 535: mul r14.xy, r14.xyxx, r14.zwzz
    let t338 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t338.x);
    r14i.y = bitcast<i32>(t338.y);
    // 536: min r14.xy, r14.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t339 = min(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)), vec2<f32>(1.0, 1.0));
    r14i.x = bitcast<i32>(t339.x);
    r14i.y = bitcast<i32>(t339.y);
    // 537: max r14.z, r7.w, r14.x
    let t340 = max(r7.w, bitcast<f32>(r14i.x));
    r14i.z = bitcast<i32>(t340);
    // 538: mad r15.xyz, r10.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t341 = r10.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r15i.x = bitcast<i32>(t341.x);
    r15i.y = bitcast<i32>(t341.y);
    r15.z = t341.z;
    // 539: max r15.xyz, r15.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t342 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z), vec3<f32>(-0.15, -0.15, -0.15));
    r15i.x = bitcast<i32>(t342.x);
    r15i.y = bitcast<i32>(t342.y);
    r15.z = t342.z;
    // 540: min r15.xyz, r15.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t343 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z), vec3<f32>(0.15, 0.15, 0.15));
    r15i.x = bitcast<i32>(t343.x);
    r15i.y = bitcast<i32>(t343.y);
    r15.z = t343.z;
    // 541: add r15.xyz, r1.xyzx, r15.xyzx
    let t344 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z);
    r15i.x = bitcast<i32>(t344.x);
    r15i.y = bitcast<i32>(t344.y);
    r15.z = t344.z;
    // 542: dp3 r14.w, r15.xyzx, r15.xyzx
    let t345 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z));
    r14i.w = bitcast<i32>(t345);
    // 543: max r14.w, r14.w, l(1.17549435e-38)
    let t346 = max(bitcast<f32>(r14i.w), 1.1754944e-38);
    r14i.w = bitcast<i32>(t346);
    // 544: rsq r14.w, r14.w
    let t347 = inverseSqrt(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t347);
    // 545: mul r15.xyz, r14.w, r15.xyzx
    let t348 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z);
    r15i.x = bitcast<i32>(t348.x);
    r15i.y = bitcast<i32>(t348.y);
    r15.z = t348.z;
    // 546: dp3 r14.w, r8.xyzx, r15.xyzx
    let t349 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), r15.z));
    r14i.w = bitcast<i32>(t349);
    // 547: add r15.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t350 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r15i.x = bitcast<i32>(t350.x);
    r15i.y = bitcast<i32>(t350.y);
    r15.z = t350.z;
    r15i.w = bitcast<i32>(t350.w);
    // 548: dp3 r15.y, r15.yzwy, r15.yzwy
    let t351 = dot(vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), r15.z, bitcast<f32>(r15i.w)));
    r15i.y = bitcast<i32>(t351);
    // 549: sqrt r15.y, r15.y
    let t352 = sqrt(bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t352);
    // 550: div_sat r15.x, r15.x, r15.y
    let t353 = saturate(bitcast<f32>(r15i.x) / bitcast<f32>(r15i.y));
    r15i.x = bitcast<i32>(t353);
    // 551: add r15.xz, r15.x, l(-5.00007629e-01, 0.00000000e+00, -7.49996185e-01, 0.00000000e+00)
    let t354 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r15i.x = bitcast<i32>(t354.x);
    r15.z = t354.y;
    // 552: mul r15.xz, r15.xxzx, l(4.00002337e+00, 0.00000000e+00, 3.99977875e+00, 0.00000000e+00)
    let t355 = vec2<f32>(bitcast<f32>(r15i.x), r15.z) * vec2<f32>(4.0000234, 3.9997787);
    r15i.x = bitcast<i32>(t355.x);
    r15.z = t355.y;
    // 553: mov_sat r15.x, r15.x
    let t356 = saturate(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t356);
    // 554: mul r15.w, r15.x, l(5.00000000e-01)
    let t357 = bitcast<f32>(r15i.x) * 0.5;
    r15i.w = bitcast<i32>(t357);
    // 555: max r15.z, r15.z, l(0.00000000e+00)
    r15.z = max(r15.z, 0.0);
    // 556: mad r15.x, -r15.x, l(5.00000000e-01), l(1.00000000e+00)
    let t358 = (-bitcast<f32>(r15i.x)) * 0.5 + 1.0;
    r15i.x = bitcast<i32>(t358);
    // 557: mad r15.x, r15.z, r15.x, r15.w
    let t359 = r15.z * bitcast<f32>(r15i.x) + bitcast<f32>(r15i.w);
    r15i.x = bitcast<i32>(t359);
    // 558: add r15.w, r15.x, l(5.49999997e-02)
    let t360 = bitcast<f32>(r15i.x) + 0.055;
    r15i.w = bitcast<i32>(t360);
    // 559: mul r15.zw, r15.xxxw, l(0.00000000e+00, 0.00000000e+00, 7.73993805e-02, 9.47867334e-01)
    let t361 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)) * vec2<f32>(0.07739938, 0.94786733);
    r15.z = t361.x;
    r15i.w = bitcast<i32>(t361.y);
    // 560: log r15.w, r15.w
    let t362 = log2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t362);
    // 561: mul r15.w, r15.w, l(2.40000010e+00)
    let t363 = bitcast<f32>(r15i.w) * 2.4;
    r15i.w = bitcast<i32>(t363);
    // 562: exp r15.w, r15.w
    let t364 = exp2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t364);
    // 563: ge r15.x, l(4.04499993e-02), r15.x
    r15i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r15i.x));
    // 564: movc r15.x, r15.x, r15.z, r15.w
    r15i.x = select(r15i.w, bitcast<i32>(r15.z), (r15i.x != i32(0i)));
    // 565: mad r15.z, -r15.x, l(-5.00000000e-01), r14.w
    r15.z = (-bitcast<f32>(r15i.x)) * -0.5 + bitcast<f32>(r14i.w);
    // 566: mad r15.w, -r15.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t365 = (-bitcast<f32>(r15i.x)) * -0.5 + 1.0;
    r15i.w = bitcast<i32>(t365);
    // 567: div r15.z, r15.z, r15.w
    r15.z = r15.z / bitcast<f32>(r15i.w);
    // 568: add r15.w, r15.z, l(2.00000003e-01)
    let t366 = r15.z + 0.2;
    r15i.w = bitcast<i32>(t366);
    // 569: mul r15.zw, r15.zzzw, l(0.00000000e+00, 0.00000000e+00, 7.69230783e-01, 7.69230783e-01)
    let t367 = vec2<f32>(r15.z, bitcast<f32>(r15i.w)) * vec2<f32>(0.7692308, 0.7692308);
    r15.z = t367.x;
    r15i.w = bitcast<i32>(t367.y);
    // 570: max r16.xyz, r9.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t368 = max(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r16i.x = bitcast<i32>(t368.x);
    r16i.y = bitcast<i32>(t368.y);
    r16i.z = bitcast<i32>(t368.z);
    // 571: min r16.xyz, r16.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t369 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r16i.x = bitcast<i32>(t369.x);
    r16i.y = bitcast<i32>(t369.y);
    r16i.z = bitcast<i32>(t369.z);
    // 572: dp3 r16.w, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t370 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.w = bitcast<i32>(t370);
    // 573: ge r17.x, r16.y, r16.z
    r17i.x = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 574: and r17.x, r17.x, l(1065353216)
    r17i.x = r17i.x & 1065353216i;
    // 575: add r17.yz, -r16.zzyz, r16.yyzy
    let t371 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17i.y = bitcast<i32>(t371.x);
    r17i.z = bitcast<i32>(t371.y);
    // 576: mad r17.xy, r17.x, r17.yzyy, r16.zyzz
    let t372 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.x)) * vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y));
    r17i.x = bitcast<i32>(t372.x);
    r17i.y = bitcast<i32>(t372.y);
    // 577: ge r17.w, r16.x, r17.x
    r17i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r17i.x));
    // 578: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 579: mov r17.z, r16.x
    r17i.z = r16i.x;
    // 580: add r18.xyz, -r17.xyzx, r17.zyxz
    let t373 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    r18.x = t373.x;
    r18.y = t373.y;
    r18.z = t373.z;
    // 581: mad r17.xyz, r17.w, r18.xyzx, r17.xyzx
    let t374 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * r18.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t374.x);
    r17i.y = bitcast<i32>(t374.y);
    r17i.z = bitcast<i32>(t374.z);
    // 582: min r17.y, r17.y, r17.z
    let t375 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.y = bitcast<i32>(t375);
    // 583: add r17.y, -r17.y, r17.x
    let t376 = (-bitcast<f32>(r17i.y)) + bitcast<f32>(r17i.x);
    r17i.y = bitcast<i32>(t376);
    // 584: add r17.x, r17.x, l(1.00000001e-10)
    let t377 = bitcast<f32>(r17i.x) + 1.0e-10;
    r17i.x = bitcast<i32>(t377);
    // 585: div r17.x, r17.y, r17.x
    let t378 = bitcast<f32>(r17i.y) / bitcast<f32>(r17i.x);
    r17i.x = bitcast<i32>(t378);
    // 586: mad r16.w, r16.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t379 = bitcast<f32>(r16i.w) * -0.3 + 0.3;
    r16i.w = bitcast<i32>(t379);
    // 587: max r4.z, r4.z, l(0.00000000e+00)
    let t380 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t380);
    // 588: max r16.w, r4.z, r16.w
    let t381 = max(bitcast<f32>(r4i.z), bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t381);
    // 589: mul r16.xyz, r16.w, r16.xyzx
    let t382 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t382.x);
    r16i.y = bitcast<i32>(t382.y);
    r16i.z = bitcast<i32>(t382.z);
    // 590: mad r16.w, r17.x, l(2.50000000e-01), l(1.00000000e+00)
    let t383 = bitcast<f32>(r17i.x) * 0.25 + 1.0;
    r16i.w = bitcast<i32>(t383);
    // 591: mul r16.xyz, r16.w, r16.xyzx
    let t384 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t384.x);
    r16i.y = bitcast<i32>(t384.y);
    r16i.z = bitcast<i32>(t384.z);
    // 592: log r17.yzw, r16.xxyz
    let t385 = log2(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r17i.y = bitcast<i32>(t385.x);
    r17i.z = bitcast<i32>(t385.y);
    r17i.w = bitcast<i32>(t385.z);
    // 593: mul r18.xyz, r17.yzwy, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t386 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r18.x = t386.x;
    r18.y = t386.y;
    r18.z = t386.z;
    // 594: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t387 = max(r18.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r18.x = t387.x;
    r18.y = t387.y;
    r18.z = t387.z;
    // 595: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t388 = min(r18.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r18.x = t388.x;
    r18.y = t388.y;
    r18.z = t388.z;
    // 596: mov_sat r16.xyz, r16.xyzx
    let t389 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t389.x);
    r16i.y = bitcast<i32>(t389.y);
    r16i.z = bitcast<i32>(t389.z);
    // 597: add r18.xyz, r18.xyzx, r16.xyzx
    let t390 = r18.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r18.x = t390.x;
    r18.y = t390.y;
    r18.z = t390.z;
    // 598: dp3 r16.w, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t391 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r16i.w = bitcast<i32>(t391);
    // 599: mad r13.w, r13.w, l(6.99999988e-01), l(3.00000012e-01)
    let t392 = bitcast<f32>(r13i.w) * 0.7 + 0.3;
    r13i.w = bitcast<i32>(t392);
    // 600: mad r16.w, r16.w, l(8.00000012e-01), l(2.00000003e-01)
    let t393 = bitcast<f32>(r16i.w) * 0.8 + 0.2;
    r16i.w = bitcast<i32>(t393);
    // 601: mul r13.w, r13.w, r16.w
    let t394 = bitcast<f32>(r13i.w) * bitcast<f32>(r16i.w);
    r13i.w = bitcast<i32>(t394);
    // 602: min r19.xy, r13.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t395 = min(vec2<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)), vec2<f32>(1.0, 10.0));
    r19.x = t395.x;
    r19.y = t395.y;
    // 603: sample_indexable(texture2d) r13.w, r15.w, t12.xzwy, s12
    let t396 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)), 0.0).y;
    r13i.w = bitcast<i32>(t396);
    // 604: mad_sat r13.w, r13.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t397 = saturate(bitcast<f32>(r13i.w) * 1.2 + -0.3);
    r13i.w = bitcast<i32>(t397);
    // 605: sample_indexable(texture2d) r15.z, r15.z, t12.xzyw, s12
    r15.z = textureSampleLevel(lamp_tex, ramp_samp, r15.zz, 0.0).y;
    // 606: mov_sat r15.z, r15.z
    r15.z = saturate(r15.z);
    // 607: add r15.w, -r19.x, l(1.00000000e+00)
    let t398 = (-r19.x) + 1.0;
    r15i.w = bitcast<i32>(t398);
    // 608: max r15.w, r14.z, r15.w
    let t399 = max(bitcast<f32>(r14i.z), bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t399);
    // 609: add r15.z, -r13.w, r15.z
    r15.z = (-bitcast<f32>(r13i.w)) + r15.z;
    // 610: mad r13.w, r15.w, r15.z, r13.w
    let t400 = bitcast<f32>(r15i.w) * r15.z + bitcast<f32>(r13i.w);
    r13i.w = bitcast<i32>(t400);
    // 611: mul r8.xyz, r8.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t401 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(1.0, -1.1, 1.0);
    r8i.x = bitcast<i32>(t401.x);
    r8i.y = bitcast<i32>(t401.y);
    r8i.z = bitcast<i32>(t401.z);
    // 612: dp3 r8.x, r8.xyzx, r1.xyzx
    let t402 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.x = bitcast<i32>(t402);
    // 613: add r8.yz, r6.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t403 = r6.ww + vec2<f32>(0.5, 1.0);
    r8i.y = bitcast<i32>(t403.x);
    r8i.z = bitcast<i32>(t403.y);
    // 614: add_sat r8.y, r8.y, r8.y
    let t404 = saturate(bitcast<f32>(r8i.y) + bitcast<f32>(r8i.y));
    r8i.y = bitcast<i32>(t404);
    // 615: add r15.z, -cb4[21].z, l(1.00000000e+00)
    r15.z = (-m.ext[21].z) + 1.0;
    // 616: mad_sat r8.w, -r8.w, r12.x, l(1.00000000e+00)
    r8.w = saturate((-r8.w) * r12.x + 1.0);
    // 617: min r12.x, r8.w, r15.z
    r12.x = min(r8.w, r15.z);
    // 618: mad r1.w, v7.y, r1.w, l(1.00000000e+00)
    let t405 = v7.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t405);
    // 619: mul_sat r1.w, r1.w, l(5.00000000e-01)
    let t406 = saturate(bitcast<f32>(r1i.w) * 0.5);
    r1i.w = bitcast<i32>(t406);
    // 620: add r15.z, -r14.z, l(1.00000000e+00)
    r15.z = (-bitcast<f32>(r14i.z)) + 1.0;
    // 621: max r1.w, r1.w, r15.z
    let t407 = max(bitcast<f32>(r1i.w), r15.z);
    r1i.w = bitcast<i32>(t407);
    // 622: mul r1.w, r13.w, r1.w
    let t408 = bitcast<f32>(r13i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t408);
    // 623: add r8.x, r8.x, l(6.00000024e-01)
    let t409 = bitcast<f32>(r8i.x) + 0.6;
    r8i.x = bitcast<i32>(t409);
    // 624: mad_sat r8.x, r8.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t410 = saturate(bitcast<f32>(r8i.x) * -4.1666665 + 5.0);
    r8i.x = bitcast<i32>(t410);
    // 625: mul r1.w, r1.w, r8.x
    let t411 = bitcast<f32>(r1i.w) * bitcast<f32>(r8i.x);
    r1i.w = bitcast<i32>(t411);
    // 626: mul r1.w, r8.y, r1.w
    let t412 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t412);
    // 627: mul r8.x, r12.x, r1.w
    let t413 = r12.x * bitcast<f32>(r1i.w);
    r8i.x = bitcast<i32>(t413);
    // 628: mul r0.z, r0.z, r8.x
    let t414 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.x);
    r0i.z = bitcast<i32>(t414);
    // 629: mul r0.z, r1.w, r0.z
    let t415 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t415);
    // 630: mad r20.xyzw, r19.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r20 = r19.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 631: add r1.w, r19.y, l(-1.00000000e+00)
    let t416 = r19.y + -1.0;
    r1i.w = bitcast<i32>(t416);
    // 632: mul r1.w, r1.w, l(1.11111112e-01)
    let t417 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t417);
    // 633: max r1.w, r1.w, l(0.00000000e+00)
    let t418 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t418);
    // 634: add r19.yzw, -r20.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t419 = (-r20.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r19.y = t419.x;
    r19.z = t419.y;
    r19.w = t419.z;
    // 635: mad r19.yzw, r1.w, r19.yyzw, r20.xxyz
    let t420 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r19.yzw + r20.xyz;
    r19.y = t420.x;
    r19.z = t420.y;
    r19.w = t420.z;
    // 636: add_sat r19.yzw, r7.y, r19.yyzw
    let t421 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + r19.yzw);
    r19.y = t421.x;
    r19.z = t421.y;
    r19.w = t421.z;
    // 637: mad r20.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r5.xyzx
    let t422 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r20.x = t422.x;
    r20.y = t422.y;
    r20.z = t422.z;
    // 638: dp3 r1.w, r20.xyzx, r20.xyzx
    let t423 = dot(r20.xyz, r20.xyz);
    r1i.w = bitcast<i32>(t423);
    // 639: max r1.w, r1.w, l(1.17549435e-38)
    let t424 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t424);
    // 640: rsq r1.w, r1.w
    let t425 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t425);
    // 641: mul r20.xyz, r1.w, r20.xyzx
    let t426 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r20.xyz;
    r20.x = t426.x;
    r20.y = t426.y;
    r20.z = t426.z;
    // 642: dp3 r1.w, r10.xyzx, r20.xyzx
    let t427 = dot(r10.xyz, r20.xyz);
    r1i.w = bitcast<i32>(t427);
    // 643: add r1.w, r1.w, l(3.00000000e+00)
    let t428 = bitcast<f32>(r1i.w) + 3.0;
    r1i.w = bitcast<i32>(t428);
    // 644: mul_sat r1.w, r1.w, l(2.50000000e-01)
    let t429 = saturate(bitcast<f32>(r1i.w) * 0.25);
    r1i.w = bitcast<i32>(t429);
    // 645: mad r20.xyz, r18.xyzx, r1.w, -r19.yzwy
    let t430 = r18.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-r19.yzw);
    r20.x = t430.x;
    r20.y = t430.y;
    r20.z = t430.z;
    // 646: mad r20.xyz, r19.x, r20.xyzx, r19.yzwy
    let t431 = r19.xxx * r20.xyz + r19.yzw;
    r20.x = t431.x;
    r20.y = t431.y;
    r20.z = t431.z;
    // 647: mad r1.w, r6.w, l(8.00000012e-01), r5.y
    let t432 = r6.w * 0.8 + bitcast<f32>(r5i.y);
    r1i.w = bitcast<i32>(t432);
    // 648: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t433 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t433);
    // 649: mul r1.w, r10.w, r1.w
    let t434 = r10.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t434);
    // 650: mul_sat r7.y, r9.w, cb4[21].w
    let t435 = saturate(r9.w * m.ext[21].w);
    r7i.y = bitcast<i32>(t435);
    // 651: mul r7.w, r7.w, cb4[10].x
    r7.w = r7.w * m.ext[10].x;
    // 652: sample_indexable(texture2d) r1.w, r1.w, t12.xywz, s12
    let t436 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t436);
    // 653: mul r1.w, r1.w, cb4[10].y
    let t437 = bitcast<f32>(r1i.w) * m.ext[10].y;
    r1i.w = bitcast<i32>(t437);
    // 654: max r1.w, r1.w, r7.w
    let t438 = max(bitcast<f32>(r1i.w), r7.w);
    r1i.w = bitcast<i32>(t438);
    // 655: max r7.w, r9.w, l(0.00000000e+00)
    r7.w = max(r9.w, 0.0);
    // 656: mul_sat r7.w, r7.w, cb4[10].w
    r7.w = saturate(r7.w * m.ext[10].w);
    // 657: max r1.w, r1.w, r7.w
    let t439 = max(bitcast<f32>(r1i.w), r7.w);
    r1i.w = bitcast<i32>(t439);
    // 658: max r1.w, r7.y, r1.w
    let t440 = max(bitcast<f32>(r7i.y), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t440);
    // 659: add r7.w, r1.w, r14.x
    r7.w = bitcast<f32>(r1i.w) + bitcast<f32>(r14i.x);
    // 660: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 661: mov_sat r21.xyz, r20.xyzx
    let t441 = saturate(r20.xyz);
    r21.x = t441.x;
    r21.y = t441.y;
    r21.z = t441.z;
    // 662: mad r22.xyz, r21.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t442 = r21.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r22.x = t442.x;
    r22.y = t442.y;
    r22.z = t442.z;
    // 663: dp3 r8.x, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t443 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t443);
    // 664: add r23.xyz, -r22.xyzx, r8.x
    let t444 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r23.x = t444.x;
    r23.y = t444.y;
    r23.z = t444.z;
    // 665: mad r22.xyz, r23.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t445 = r23.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r22.xyz;
    r22.x = t445.x;
    r22.y = t445.y;
    r22.z = t445.z;
    // 666: mad r23.xyz, r21.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t446 = r21.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r23.x = t446.x;
    r23.y = t446.y;
    r23.z = t446.z;
    // 667: dp3 r8.x, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t447 = dot(r23.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t447);
    // 668: add r24.xyz, -r23.xyzx, r8.x
    let t448 = (-r23.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r24.x = t448.x;
    r24.y = t448.y;
    r24.z = t448.z;
    // 669: mad r23.xyz, r24.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r23.xyzx
    let t449 = r24.xyz * vec3<f32>(0.3, 0.3, 0.3) + r23.xyz;
    r23.x = t449.x;
    r23.y = t449.y;
    r23.z = t449.z;
    // 670: add r23.xyz, -r22.xyzx, r23.xyzx
    let t450 = (-r22.xyz) + r23.xyz;
    r23.x = t450.x;
    r23.y = t450.y;
    r23.z = t450.z;
    // 671: mad r22.xyz, r14.z, r23.xyzx, r22.xyzx
    let t451 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * r23.xyz + r22.xyz;
    r22.x = t451.x;
    r22.y = t451.y;
    r22.z = t451.z;
    // 672: mad r23.xyz, r9.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t452 = r9.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r23.x = t452.x;
    r23.y = t452.y;
    r23.z = t452.z;
    // 673: mov_sat r23.x, r23.x
    r23.x = saturate(r23.x);
    // 674: mad r8.x, r23.x, l(5.00000000e-01), l(5.00000000e-01)
    let t453 = r23.x * 0.5 + 0.5;
    r8i.x = bitcast<i32>(t453);
    // 675: mul r24.xyz, r8.x, r13.xyzx
    let t454 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r24.x = t454.x;
    r24.y = t454.y;
    r24.z = t454.z;
    // 676: mul_sat r8.y, cb4[16].w, l(8.99999976e-01)
    let t455 = saturate(m.ext[16].w * 0.9);
    r8i.y = bitcast<i32>(t455);
    // 677: add r10.w, r8.y, l(5.00000000e-01)
    r10.w = bitcast<f32>(r8i.y) + 0.5;
    // 678: min r10.w, r10.w, l(1.00000000e+00)
    r10.w = min(r10.w, 1.0);
    // 679: add r12.x, r4.z, l(-1.00000000e+00)
    r12.x = bitcast<f32>(r4i.z) + -1.0;
    // 680: add_sat r13.w, -r12.x, l(1.00000000e+00)
    let t456 = saturate((-r12.x) + 1.0);
    r13i.w = bitcast<i32>(t456);
    // 681: and r14.z, v10.x, l(1065353216)
    r14i.z = select(0i, -1i, front) & 1065353216i;
    // 682: mul r0.z, r0.z, r14.z
    let t457 = bitcast<f32>(r0i.z) * bitcast<f32>(r14i.z);
    r0i.z = bitcast<i32>(t457);
    // 683: mad r13.xyz, r13.xyzx, r8.x, r22.xyzx
    let t458 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) + r22.xyz;
    r13i.x = bitcast<i32>(t458.x);
    r13i.y = bitcast<i32>(t458.y);
    r13i.z = bitcast<i32>(t458.z);
    // 684: mul r13.xyz, r0.z, r13.xyzx
    let t459 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t459.x);
    r13i.y = bitcast<i32>(t459.y);
    r13i.z = bitcast<i32>(t459.z);
    // 685: mul r13.xyz, r10.w, r13.xyzx
    let t460 = r10.www * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t460.x);
    r13i.y = bitcast<i32>(t460.y);
    r13i.z = bitcast<i32>(t460.z);
    // 686: add r22.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t461 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r22.x = t461.x;
    r22.y = t461.y;
    r22.z = t461.z;
    // 687: dp3 r0.z, r22.xyzx, r22.xyzx
    let t462 = dot(r22.xyz, r22.xyz);
    r0i.z = bitcast<i32>(t462);
    // 688: sqrt r0.z, r0.z
    let t463 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t463);
    // 689: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t464 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t464);
    // 690: max r0.z, r0.z, l(0.00000000e+00)
    let t465 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t465);
    // 691: mul r13.xyz, r0.z, r13.xyzx
    let t466 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t466.x);
    r13i.y = bitcast<i32>(t466.y);
    r13i.z = bitcast<i32>(t466.z);
    // 692: max r0.z, r13.w, r14.y
    let t467 = max(bitcast<f32>(r13i.w), bitcast<f32>(r14i.y));
    r0i.z = bitcast<i32>(t467);
    // 693: mul r13.xyz, r0.z, r13.xyzx
    let t468 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t468.x);
    r13i.y = bitcast<i32>(t468.y);
    r13i.z = bitcast<i32>(t468.z);
    // 694: mul_sat r13.xyz, r13.xyzx, cb0[7].xyzx
    let t469 = saturate(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * ac_light_color().xyz);
    r13i.x = bitcast<i32>(t469.x);
    r13i.y = bitcast<i32>(t469.y);
    r13i.z = bitcast<i32>(t469.z);
    // 695: mul r15.zw, r8.y, l(0.00000000e+00, 0.00000000e+00, -6.00000024e-01, 8.00000012e-01)
    let t470 = vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec2<f32>(-0.6, 0.8);
    r15.z = t470.x;
    r15i.w = bitcast<i32>(t470.y);
    // 696: mad r8.x, r8.y, l(6.70000017e-01), l(3.30000013e-01)
    let t471 = bitcast<f32>(r8i.y) * 0.67 + 0.33;
    r8i.x = bitcast<i32>(t471);
    // 697: dp3 r10.w, r5.xyzx, r1.xyzx
    r10.w = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 698: add r13.w, -r10.w, l(1.00000000e+00)
    let t472 = (-r10.w) + 1.0;
    r13i.w = bitcast<i32>(t472);
    // 699: max r13.w, r13.w, l(9.99999975e-05)
    let t473 = max(bitcast<f32>(r13i.w), 0.0001);
    r13i.w = bitcast<i32>(t473);
    // 700: mul r16.w, r13.w, r13.w
    let t474 = bitcast<f32>(r13i.w) * bitcast<f32>(r13i.w);
    r16i.w = bitcast<i32>(t474);
    // 701: mul r18.w, r13.w, r16.w
    let t475 = bitcast<f32>(r13i.w) * bitcast<f32>(r16i.w);
    r18i.w = bitcast<i32>(t475);
    // 702: mul r18.w, r18.w, l(2.50000000e-01)
    let t476 = bitcast<f32>(r18i.w) * 0.25;
    r18i.w = bitcast<i32>(t476);
    // 703: min r4.x, r18.w, l(1.00000000e+00)
    let t477 = min(bitcast<f32>(r18i.w), 1.0);
    r4i.x = bitcast<i32>(t477);
    // 704: movc r18.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r18i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 705: mul r4.xy, r4.xyxx, r18.w
    let t478 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w));
    r4i.x = bitcast<i32>(t478.x);
    r4i.y = bitcast<i32>(t478.y);
    // 706: mul r22.xy, r4.xyxx, r8.x
    let t479 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r22.x = t479.x;
    r22.y = t479.y;
    // 707: ge r18.w, r2.y, r2.z
    r18i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 708: and r18.w, r18.w, l(1065353216)
    r18i.w = r18i.w & 1065353216i;
    // 709: mov r25.xy, r2.zyzz
    let t480 = r2.zy;
    r25.x = t480.x;
    r25.y = t480.y;
    // 710: mov r25.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t481 = vec2<f32>(-1.0, 0.6666667);
    r25.z = t481.x;
    r25.w = t481.y;
    // 711: add r26.xy, r2.yzyy, -r25.xyxx
    let t482 = r2.yz + (-r25.xy);
    r26.x = t482.x;
    r26.y = t482.y;
    // 712: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t483 = vec2<f32>(1.0, -1.0);
    r26.z = t483.x;
    r26.w = t483.y;
    // 713: mad r25.xyzw, r18.w, r26.xyzw, r25.xyzw
    r25 = vec4<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w)) * r26.xyzw + r25.xyzw;
    // 714: ge r18.w, r2.x, r25.x
    r18i.w = select(i32(0i), i32(-1i), r2.x >= r25.x);
    // 715: and r18.w, r18.w, l(1065353216)
    r18i.w = r18i.w & 1065353216i;
    // 716: mov r26.xyz, r25.xywx
    let t484 = r25.xyw;
    r26.x = t484.x;
    r26.y = t484.y;
    r26.z = t484.z;
    // 717: mov r26.w, r2.x
    r26.w = r2.x;
    // 718: mov r25.xyw, r26.wywx
    let t485 = r26.wyx;
    r25.x = t485.x;
    r25.y = t485.y;
    r25.w = t485.z;
    // 719: add r25.xyzw, -r26.xyzw, r25.xyzw
    r25 = (-r26.xyzw) + r25.xyzw;
    // 720: mad r25.xyzw, r18.w, r25.xyzw, r26.xyzw
    r25 = vec4<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w)) * r25.xyzw + r26.xyzw;
    // 721: min r18.w, r25.y, r25.w
    let t486 = min(r25.y, r25.w);
    r18i.w = bitcast<i32>(t486);
    // 722: add r18.w, -r18.w, r25.x
    let t487 = (-bitcast<f32>(r18i.w)) + r25.x;
    r18i.w = bitcast<i32>(t487);
    // 723: add r21.w, -r25.y, r25.w
    r21.w = (-r25.y) + r25.w;
    // 724: mad r22.z, r18.w, l(6.00000000e+00), l(1.00000001e-10)
    r22.z = bitcast<f32>(r18i.w) * 6.0 + 1.0e-10;
    // 725: div r21.w, r21.w, r22.z
    r21.w = r21.w / r22.z;
    // 726: add r21.w, r21.w, r25.z
    r21.w = r21.w + r25.z;
    // 727: add r22.z, r25.x, l(1.00000001e-10)
    r22.z = r25.x + 1.0e-10;
    // 728: div r18.w, r18.w, r22.z
    let t488 = bitcast<f32>(r18i.w) / r22.z;
    r18i.w = bitcast<i32>(t488);
    // 729: mul r22.z, r25.x, l(5.00000000e+01)
    r22.z = r25.x * 50.0;
    // 730: mov_sat r22.z, r22.z
    r22.z = saturate(r22.z);
    // 731: mad r22.w, r18.w, l(5.00000000e-01), l(5.00000000e-01)
    r22.w = bitcast<f32>(r18i.w) * 0.5 + 0.5;
    // 732: mul r22.z, r22.z, r22.w
    r22.z = r22.z * r22.w;
    // 733: mad r22.w, r25.x, l(-4.00000006e-01), l(1.20000005e+00)
    r22.w = r25.x * -0.4 + 1.2;
    // 734: mul_sat r22.z, r22.w, r22.z
    r22.z = saturate(r22.w * r22.z);
    // 735: add r25.xyz, |r21.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t489 = abs(r21.www) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r25.x = t489.x;
    r25.y = t489.y;
    r25.z = t489.z;
    // 736: frc r25.xyz, r25.xyzx
    let t490 = fract(r25.xyz);
    r25.x = t490.x;
    r25.y = t490.y;
    r25.z = t490.z;
    // 737: mad r25.xyz, r25.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t491 = r25.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r25.x = t491.x;
    r25.y = t491.y;
    r25.z = t491.z;
    // 738: add_sat r25.xyz, |r25.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t492 = saturate(abs(r25.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r25.x = t492.x;
    r25.y = t492.y;
    r25.z = t492.z;
    // 739: add r25.xyz, r25.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t493 = r25.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r25.x = t493.x;
    r25.y = t493.y;
    r25.z = t493.z;
    // 740: mad r25.xyz, r22.z, r25.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t494 = r22.zzz * r25.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r25.x = t494.x;
    r25.y = t494.y;
    r25.z = t494.z;
    // 741: add_sat r18.w, r18.w, r18.w
    let t495 = saturate(bitcast<f32>(r18i.w) + bitcast<f32>(r18i.w));
    r18i.w = bitcast<i32>(t495);
    // 742: mad r25.xyz, r25.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t496 = r25.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r25.x = t496.x;
    r25.y = t496.y;
    r25.z = t496.z;
    // 743: mad r25.xyz, r18.w, r25.xyzx, -r19.yzwy
    let t497 = vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w)) * r25.xyz + (-r19.yzw);
    r25.x = t497.x;
    r25.y = t497.y;
    r25.z = t497.z;
    // 744: mad r22.zw, r19.x, l(0.00000000e+00, 0.00000000e+00, 2.00000003e-01, -8.99999976e-01), l(0.00000000e+00, 0.00000000e+00, 4.00000006e-01, 1.00000000e+00)
    let t498 = r19.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.z = t498.x;
    r22.w = t498.y;
    // 745: add r6.w, r6.w, r20.w
    r6.w = r6.w + r20.w;
    // 746: add r18.w, -r22.z, l(1.00000000e+00)
    let t499 = (-r22.z) + 1.0;
    r18i.w = bitcast<i32>(t499);
    // 747: mul r6.w, r6.w, r18.w
    r6.w = r6.w * bitcast<f32>(r18i.w);
    // 748: add r18.w, r20.w, r20.w
    let t500 = r20.w + r20.w;
    r18i.w = bitcast<i32>(t500);
    // 749: div r6.w, r6.w, r18.w
    r6.w = r6.w / bitcast<f32>(r18i.w);
    // 750: add_sat r6.w, r6.w, r22.z
    r6.w = saturate(r6.w + r22.z);
    // 751: min r6.w, r19.x, r6.w
    r6.w = min(r19.x, r6.w);
    // 752: add r25.xyz, r25.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t501 = r25.xyz + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r25.x = t501.x;
    r25.y = t501.y;
    r25.z = t501.z;
    // 753: mad r25.xyz, r6.w, r25.xyzx, r19.yzwy
    let t502 = r6.www * r25.xyz + r19.yzw;
    r25.x = t502.x;
    r25.y = t502.y;
    r25.z = t502.z;
    // 754: dp2 r6.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    r6.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z)));
    // 755: dp3 r18.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t503 = dot(r25.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r18i.w = bitcast<i32>(t503);
    // 756: mad r15.z, r9.w, l(-5.00000000e-01), r15.z
    r15.z = r9.w * -0.5 + r15.z;
    // 757: add r6.w, r6.w, r15.z
    r6.w = r6.w + r15.z;
    // 758: add r6.w, r6.w, l(3.00000012e-01)
    r6.w = r6.w + 0.3;
    // 759: add r26.xyz, -r25.xyzx, r18.w
    let t504 = (-r25.xyz) + vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w));
    r26.x = t504.x;
    r26.y = t504.y;
    r26.z = t504.z;
    // 760: mad r25.xyz, r6.w, r26.xyzx, r25.xyzx
    let t505 = r6.www * r26.xyz + r25.xyz;
    r25.x = t505.x;
    r25.y = t505.y;
    r25.z = t505.z;
    // 761: mov r5.w, l(1.00000000e+00)
    r5.w = 1.0;
    // 762: dp4 r26.x, cb2[25].xyzw, r5.xyzw
    r26.x = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    // 763: dp4 r26.y, cb2[26].xyzw, r5.xyzw
    r26.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    // 764: dp4 r26.z, cb2[27].xyzw, r5.xyzw
    r26.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    // 765: mul r27.xyzw, r5.yzzx, r5.xyzz
    r27 = vec4<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.x)) * vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z));
    // 766: dp4 r28.x, cb2[28].xyzw, r27.xyzw
    r28.x = dot(ac_sh(3).xyzw, r27.xyzw);
    // 767: dp4 r28.y, cb2[29].xyzw, r27.xyzw
    r28.y = dot(ac_sh(4).xyzw, r27.xyzw);
    // 768: dp4 r28.z, cb2[30].xyzw, r27.xyzw
    r28.z = dot(ac_sh(5).xyzw, r27.xyzw);
    // 769: mul r5.w, r5.y, r5.y
    r5.w = bitcast<f32>(r5i.y) * bitcast<f32>(r5i.y);
    // 770: mad r5.w, r5.x, r5.x, -r5.w
    r5.w = bitcast<f32>(r5i.x) * bitcast<f32>(r5i.x) + (-r5.w);
    // 771: mad r27.xyz, cb2[31].xyzx, r5.w, r28.xyzx
    let t506 = ac_sh(6).xyz * r5.www + r28.xyz;
    r27.x = t506.x;
    r27.y = t506.y;
    r27.z = t506.z;
    // 772: add r26.xyz, r26.xyzx, r27.xyzx
    let t507 = r26.xyz + r27.xyz;
    r26.x = t507.x;
    r26.y = t507.y;
    r26.z = t507.z;
    // 773: max r26.xyz, r26.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t508 = max(r26.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r26.x = t508.x;
    r26.y = t508.y;
    r26.z = t508.z;
    // 774: dp3 r5.w, r26.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(r26.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 775: add r27.xyz, -r26.xyzx, r5.w
    let t509 = (-r26.xyz) + r5.www;
    r27.x = t509.x;
    r27.y = t509.y;
    r27.z = t509.z;
    // 776: mad_sat r26.xyz, r27.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r26.xyzx
    let t510 = saturate(r27.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r26.xyz);
    r26.x = t510.x;
    r26.y = t510.y;
    r26.z = t510.z;
    // 777: mad r5.w, -r9.w, cb4[10].z, l(1.00000000e+00)
    r5.w = (-r9.w) * m.ext[10].z + 1.0;
    // 778: max r5.w, r5.w, l(7.50000000e-01)
    r5.w = max(r5.w, 0.75);
    // 779: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 780: max r17.yzw, r17.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t511 = max(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r17i.y = bitcast<i32>(t511.x);
    r17i.z = bitcast<i32>(t511.y);
    r17i.w = bitcast<i32>(t511.z);
    // 781: min r17.yzw, r17.yyzw, l(0.00000000e+00, 9.90000000e+01, 9.90000000e+01, 9.90000000e+01)
    let t512 = min(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r17i.y = bitcast<i32>(t512.x);
    r17i.z = bitcast<i32>(t512.y);
    r17i.w = bitcast<i32>(t512.z);
    // 782: add r16.xyz, r16.xyzx, r17.yzwy
    let t513 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r16i.x = bitcast<i32>(t513.x);
    r16i.y = bitcast<i32>(t513.y);
    r16i.z = bitcast<i32>(t513.z);
    // 783: max r6.w, r16.y, r16.x
    r6.w = max(bitcast<f32>(r16i.y), bitcast<f32>(r16i.x));
    // 784: max r6.w, r16.z, r6.w
    r6.w = max(bitcast<f32>(r16i.z), r6.w);
    // 785: min r6.w, r6.w, l(2.09999990e+00)
    r6.w = min(r6.w, 2.1);
    // 786: add r6.w, r6.w, l(-1.00000000e+00)
    r6.w = r6.w + -1.0;
    // 787: mad r6.w, r6.w, l(4.54545438e-01), l(5.00000000e-01)
    r6.w = r6.w * 0.45454544 + 0.5;
    // 788: max r6.w, r6.w, l(5.00000000e-01)
    r6.w = max(r6.w, 0.5);
    // 789: mad r16.xyz, r26.xyzx, r5.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t514 = r26.xyz * r5.www + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t514.x);
    r16i.y = bitcast<i32>(t514.y);
    r16i.z = bitcast<i32>(t514.z);
    // 790: mad r16.xyz, r6.w, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t515 = r6.www * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t515.x);
    r16i.y = bitcast<i32>(t515.y);
    r16i.z = bitcast<i32>(t515.z);
    // 791: add r5.w, -r23.y, r23.z
    r5.w = (-r23.y) + r23.z;
    // 792: mad r17.yzw, r16.xxyz, r5.w, r23.y
    let t516 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r5.www + r23.yyy;
    r17i.y = bitcast<i32>(t516.x);
    r17i.z = bitcast<i32>(t516.y);
    r17i.w = bitcast<i32>(t516.z);
    // 793: mul r23.xyz, r4.z, r9.xyzx
    let t517 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r23.x = t517.x;
    r23.y = t517.y;
    r23.z = t517.z;
    // 794: max r5.w, r23.y, r23.x
    r5.w = max(r23.y, r23.x);
    // 795: max r5.w, r23.z, r5.w
    r5.w = max(r23.z, r5.w);
    // 796: mul r5.w, r4.z, r5.w
    r5.w = bitcast<f32>(r4i.z) * r5.w;
    // 797: max r5.w, r5.w, l(0.00000000e+00)
    r5.w = max(r5.w, 0.0);
    // 798: min r5.w, r5.w, l(2.00000000e+00)
    r5.w = min(r5.w, 2.0);
    // 799: mad r23.xyz, r25.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t518 = r25.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r23.x = t518.x;
    r23.y = t518.y;
    r23.z = t518.z;
    // 800: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 801: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    r5.w = r5.w * 0.25 + 0.5;
    // 802: add r25.xyz, r17.yzwy, -r23.xyzx
    let t519 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + (-r23.xyz);
    r25.x = t519.x;
    r25.y = t519.y;
    r25.z = t519.z;
    // 803: mad r23.xyz, r5.w, r25.xyzx, r23.xyzx
    let t520 = r5.www * r25.xyz + r23.xyz;
    r23.x = t520.x;
    r23.y = t520.y;
    r23.z = t520.z;
    // 804: mad r4.xy, -r8.x, r4.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t521 = (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x))) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(1.0, 1.0);
    r4i.x = bitcast<i32>(t521.x);
    r4i.y = bitcast<i32>(t521.y);
    // 805: mad r25.xy, r9.w, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t522 = r9.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r25.x = t522.x;
    r25.y = t522.y;
    // 806: add r5.w, -r25.x, l(1.00000000e+00)
    r5.w = (-r25.x) + 1.0;
    // 807: mad r16.xyz, r16.xyzx, r5.w, r25.x
    let t523 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r5.www + r25.xxx;
    r16i.x = bitcast<i32>(t523.x);
    r16i.y = bitcast<i32>(t523.y);
    r16i.z = bitcast<i32>(t523.z);
    // 808: dp3 r5.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 809: add r25.xzw, -r16.xxyz, r5.w
    let t524 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + r5.www;
    r25.x = t524.x;
    r25.z = t524.y;
    r25.w = t524.z;
    // 810: mad_sat r16.xyz, r25.y, r25.xzwx, r16.xyzx
    let t525 = saturate(r25.yyy * r25.xzw + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t525.x);
    r16i.y = bitcast<i32>(t525.y);
    r16i.z = bitcast<i32>(t525.z);
    // 811: mul r5.w, r19.x, r7.w
    r5.w = r19.x * r7.w;
    // 812: mul r5.w, r8.y, r5.w
    r5.w = bitcast<f32>(r8i.y) * r5.w;
    // 813: mul r6.w, r5.w, l(7.50000000e-01)
    r6.w = r5.w * 0.75;
    // 814: mad r5.w, -r5.w, l(7.50000000e-01), l(1.00000000e+00)
    r5.w = (-r5.w) * 0.75 + 1.0;
    // 815: add r7.w, -r7.w, l(1.00000000e+00)
    r7.w = (-r7.w) + 1.0;
    // 816: add r8.x, r12.w, r7.w
    let t526 = bitcast<f32>(r12i.w) + r7.w;
    r8i.x = bitcast<i32>(t526);
    // 817: min r8.x, r8.x, l(1.00000000e+00)
    let t527 = min(bitcast<f32>(r8i.x), 1.0);
    r8i.x = bitcast<i32>(t527);
    // 818: add r8.x, r8.x, l(-1.00000000e+00)
    let t528 = bitcast<f32>(r8i.x) + -1.0;
    r8i.x = bitcast<i32>(t528);
    // 819: mad r8.x, r15.w, r8.x, l(1.00000000e+00)
    let t529 = bitcast<f32>(r15i.w) * bitcast<f32>(r8i.x) + 1.0;
    r8i.x = bitcast<i32>(t529);
    // 820: mad r7.y, r7.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t530 = bitcast<f32>(r7i.y) * -0.7 + 1.0;
    r7i.y = bitcast<i32>(t530);
    // 821: min r7.y, r7.y, r8.x
    let t531 = min(bitcast<f32>(r7i.y), bitcast<f32>(r8i.x));
    r7i.y = bitcast<i32>(t531);
    // 822: mul r7.y, r19.x, r7.y
    let t532 = r19.x * bitcast<f32>(r7i.y);
    r7i.y = bitcast<i32>(t532);
    // 823: add r25.xyz, -r23.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t533 = (-r23.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r25.x = t533.x;
    r25.y = t533.y;
    r25.z = t533.z;
    // 824: mad r25.xyz, r7.y, r25.xyzx, r23.xyzx
    let t534 = vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * r25.xyz + r23.xyz;
    r25.x = t534.x;
    r25.y = t534.y;
    r25.z = t534.z;
    // 825: mov_sat r17.xyzw, r17.xyzw
    let t535 = saturate(vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r17i.x = bitcast<i32>(t535.x);
    r17i.y = bitcast<i32>(t535.y);
    r17i.z = bitcast<i32>(t535.z);
    r17i.w = bitcast<i32>(t535.w);
    // 826: add r20.xyz, r20.xyzx, -r21.xyzx
    let t536 = r20.xyz + (-r21.xyz);
    r20.x = t536.x;
    r20.y = t536.y;
    r20.z = t536.z;
    // 827: mad r20.xyz, r14.y, r20.xyzx, r21.xyzx
    let t537 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) * r20.xyz + r21.xyz;
    r20.x = t537.x;
    r20.y = t537.y;
    r20.z = t537.z;
    // 828: max r7.y, r18.y, r18.x
    let t538 = max(r18.y, r18.x);
    r7i.y = bitcast<i32>(t538);
    // 829: max r7.y, r18.z, r7.y
    let t539 = max(r18.z, bitcast<f32>(r7i.y));
    r7i.y = bitcast<i32>(t539);
    // 830: min r15.zw, r7.y, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+01, 7.00000000e+00)
    let t540 = min(vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)), vec2<f32>(10.0, 7.0));
    r15.z = t540.x;
    r15i.w = bitcast<i32>(t540.y);
    // 831: mad r18.xyz, r17.yzwy, r22.w, r20.xyzx
    let t541 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * r22.www + r20.xyz;
    r18.x = t541.x;
    r18.y = t541.y;
    r18.z = t541.z;
    // 832: dp3 r7.y, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t542 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t542);
    // 833: add r8.x, r15.z, l(-1.00000000e+00)
    let t543 = r15.z + -1.0;
    r8i.x = bitcast<i32>(t543);
    // 834: add r20.xyz, -r18.xyzx, r7.y
    let t544 = (-r18.xyz) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r20.x = t544.x;
    r20.y = t544.y;
    r20.z = t544.z;
    // 835: mad r20.xyz, -r8.x, r20.xyzx, r18.xyzx
    let t545 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x))) * r20.xyz + r18.xyz;
    r20.x = t545.x;
    r20.y = t545.y;
    r20.z = t545.z;
    // 836: min r4.z, r4.z, l(1.00000000e+00)
    let t546 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t546);
    // 837: dp3 r7.y, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t547 = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t547);
    // 838: add r26.xyz, -r21.xyzx, r7.y
    let t548 = (-r21.xyz) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r26.x = t548.x;
    r26.y = t548.y;
    r26.z = t548.z;
    // 839: mad r26.xyz, r4.z, r26.xyzx, r21.xyzx
    let t549 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r26.xyz + r21.xyz;
    r26.x = t549.x;
    r26.y = t549.y;
    r26.z = t549.z;
    // 840: dp2 r4.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    let t550 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z)));
    r4i.z = bitcast<i32>(t550);
    // 841: add r7.y, r17.x, r15.w
    let t551 = bitcast<f32>(r17i.x) + bitcast<f32>(r15i.w);
    r7i.y = bitcast<i32>(t551);
    // 842: add r4.z, r4.z, r7.y
    let t552 = bitcast<f32>(r4i.z) + bitcast<f32>(r7i.y);
    r4i.z = bitcast<i32>(t552);
    // 843: add r4.z, r4.z, l(-8.00000012e-01)
    let t553 = bitcast<f32>(r4i.z) + -0.8;
    r4i.z = bitcast<i32>(t553);
    // 844: mad r4.z, r4.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t554 = bitcast<f32>(r4i.z) * -0.16129033 + 1.0;
    r4i.z = bitcast<i32>(t554);
    // 845: max r4.z, r4.z, l(3.30000013e-01)
    let t555 = max(bitcast<f32>(r4i.z), 0.33);
    r4i.z = bitcast<i32>(t555);
    // 846: min r4.z, r4.z, l(1.00000000e+00)
    let t556 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t556);
    // 847: dp3 r7.y, r9.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t557 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r7i.y = bitcast<i32>(t557);
    // 848: add r9.xyz, r17.yzwy, r26.xyzx
    let t558 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + r26.xyz;
    r9i.x = bitcast<i32>(t558.x);
    r9i.y = bitcast<i32>(t558.y);
    r9i.z = bitcast<i32>(t558.z);
    // 849: mul_sat r9.xyz, r4.z, r9.xyzx
    let t559 = saturate(vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t559.x);
    r9i.y = bitcast<i32>(t559.y);
    r9i.z = bitcast<i32>(t559.z);
    // 850: mul r4.z, r19.x, r17.x
    let t560 = r19.x * bitcast<f32>(r17i.x);
    r4i.z = bitcast<i32>(t560);
    // 851: mul_sat r4.z, r7.y, r4.z
    let t561 = saturate(bitcast<f32>(r7i.y) * bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t561);
    // 852: add r17.xyz, -r9.xyzx, r19.yzwy
    let t562 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + r19.yzw;
    r17i.x = bitcast<i32>(t562.x);
    r17i.y = bitcast<i32>(t562.y);
    r17i.z = bitcast<i32>(t562.z);
    // 853: mad r9.xyw, r4.z, r17.yzyx, r9.yzyx
    let t563 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.x)) + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.x));
    r9i.x = bitcast<i32>(t563.x);
    r9i.y = bitcast<i32>(t563.y);
    r9.w = t563.z;
    // 854: ge r4.z, r9.x, r9.y
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r9i.x) >= bitcast<f32>(r9i.y));
    // 855: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 856: mov r17.xy, r9.yxyy
    let t564 = r9i.yx;
    r17i.x = t564.x;
    r17i.y = t564.y;
    // 857: mov r17.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t565 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r17i.z = t565.x;
    r17i.w = t565.y;
    // 858: add r26.xy, r9.xyxx, -r17.xyxx
    let t566 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + (-vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)));
    r26.x = t566.x;
    r26.y = t566.y;
    // 859: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t567 = vec2<f32>(1.0, -1.0);
    r26.z = t567.x;
    r26.w = t567.y;
    // 860: mad r17.xyzw, r4.z, r26.xyzw, r17.xyzw
    let t568 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t568.x);
    r17i.y = bitcast<i32>(t568.y);
    r17i.z = bitcast<i32>(t568.z);
    r17i.w = bitcast<i32>(t568.w);
    // 861: ge r4.z, r9.w, r17.x
    r4i.z = select(i32(0i), i32(-1i), r9.w >= bitcast<f32>(r17i.x));
    // 862: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 863: mov r9.xyz, r17.xywx
    let t569 = r17i.xyw;
    r9i.x = t569.x;
    r9i.y = t569.y;
    r9i.z = t569.z;
    // 864: mov r17.xyw, r9.wywx
    let t570 = vec3<i32>(bitcast<i32>(r9.w), r9i.y, r9i.x);
    r17i.x = t570.x;
    r17i.y = t570.y;
    r17i.w = t570.z;
    // 865: add r17.xyzw, -r9.xyzw, r17.xyzw
    let t571 = (-vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w)) + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t571.x);
    r17i.y = bitcast<i32>(t571.y);
    r17i.z = bitcast<i32>(t571.z);
    r17i.w = bitcast<i32>(t571.w);
    // 866: mad r9.xyzw, r4.z, r17.xyzw, r9.xyzw
    let t572 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w);
    r9i.x = bitcast<i32>(t572.x);
    r9i.y = bitcast<i32>(t572.y);
    r9i.z = bitcast<i32>(t572.z);
    r9.w = t572.w;
    // 867: min r4.z, r9.y, r9.w
    let t573 = min(bitcast<f32>(r9i.y), r9.w);
    r4i.z = bitcast<i32>(t573);
    // 868: add r4.z, -r4.z, r9.x
    let t574 = (-bitcast<f32>(r4i.z)) + bitcast<f32>(r9i.x);
    r4i.z = bitcast<i32>(t574);
    // 869: add r7.y, -r9.y, r9.w
    let t575 = (-bitcast<f32>(r9i.y)) + r9.w;
    r7i.y = bitcast<i32>(t575);
    // 870: mad r8.x, r4.z, l(6.00000000e+00), l(1.00000001e-10)
    let t576 = bitcast<f32>(r4i.z) * 6.0 + 1.0e-10;
    r8i.x = bitcast<i32>(t576);
    // 871: div r7.y, r7.y, r8.x
    let t577 = bitcast<f32>(r7i.y) / bitcast<f32>(r8i.x);
    r7i.y = bitcast<i32>(t577);
    // 872: add r7.y, r7.y, r9.z
    let t578 = bitcast<f32>(r7i.y) + bitcast<f32>(r9i.z);
    r7i.y = bitcast<i32>(t578);
    // 873: add r8.x, r9.x, l(1.00000001e-10)
    let t579 = bitcast<f32>(r9i.x) + 1.0e-10;
    r8i.x = bitcast<i32>(t579);
    // 874: div r4.z, r4.z, r8.x
    let t580 = bitcast<f32>(r4i.z) / bitcast<f32>(r8i.x);
    r4i.z = bitcast<i32>(t580);
    // 875: ge r8.x, r18.y, r18.z
    r8i.x = select(i32(0i), i32(-1i), r18.y >= r18.z);
    // 876: and r8.x, r8.x, l(1065353216)
    r8i.x = r8i.x & 1065353216i;
    // 877: add r9.y, -r18.z, r18.y
    let t581 = (-r18.z) + r18.y;
    r9i.y = bitcast<i32>(t581);
    // 878: mad r8.x, r8.x, r9.y, r18.z
    let t582 = bitcast<f32>(r8i.x) * bitcast<f32>(r9i.y) + r18.z;
    r8i.x = bitcast<i32>(t582);
    // 879: ge r9.y, r18.x, r8.x
    r9i.y = select(i32(0i), i32(-1i), r18.x >= bitcast<f32>(r8i.x));
    // 880: and r9.y, r9.y, l(1065353216)
    r9i.y = r9i.y & 1065353216i;
    // 881: add r9.z, -r8.x, r18.x
    let t583 = (-bitcast<f32>(r8i.x)) + r18.x;
    r9i.z = bitcast<i32>(t583);
    // 882: mad r8.x, r9.y, r9.z, r8.x
    let t584 = bitcast<f32>(r9i.y) * bitcast<f32>(r9i.z) + bitcast<f32>(r8i.x);
    r8i.x = bitcast<i32>(t584);
    // 883: min r8.x, r9.x, r8.x
    let t585 = min(bitcast<f32>(r9i.x), bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t585);
    // 884: add r9.xyz, |r7.y|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t586 = abs(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r9i.x = bitcast<i32>(t586.x);
    r9i.y = bitcast<i32>(t586.y);
    r9i.z = bitcast<i32>(t586.z);
    // 885: frc r9.xyz, r9.xyzx
    let t587 = fract(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t587.x);
    r9i.y = bitcast<i32>(t587.y);
    r9i.z = bitcast<i32>(t587.z);
    // 886: mad r9.xyz, r9.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t588 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r9i.x = bitcast<i32>(t588.x);
    r9i.y = bitcast<i32>(t588.y);
    r9i.z = bitcast<i32>(t588.z);
    // 887: add_sat r9.xyz, |r9.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t589 = saturate(abs(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r9i.x = bitcast<i32>(t589.x);
    r9i.y = bitcast<i32>(t589.y);
    r9i.z = bitcast<i32>(t589.z);
    // 888: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t590 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t590.x);
    r9i.y = bitcast<i32>(t590.y);
    r9i.z = bitcast<i32>(t590.z);
    // 889: mad r9.xyz, r4.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t591 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t591.x);
    r9i.y = bitcast<i32>(t591.y);
    r9i.z = bitcast<i32>(t591.z);
    // 890: min r1.w, r1.w, l(1.00000000e+00)
    let t592 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t592);
    // 891: mul r4.z, r12.x, l(5.00000000e-01)
    let t593 = r12.x * 0.5;
    r4i.z = bitcast<i32>(t593);
    // 892: max r4.z, r4.z, l(0.00000000e+00)
    let t594 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t594);
    // 893: min r4.z, r4.z, l(5.00000000e-01)
    let t595 = min(bitcast<f32>(r4i.z), 0.5);
    r4i.z = bitcast<i32>(t595);
    // 894: mad_sat r7.y, r8.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t596 = saturate(bitcast<f32>(r8i.z) * -0.5 + 1.0);
    r7i.y = bitcast<i32>(t596);
    // 895: add r1.w, r1.w, -r7.y
    let t597 = bitcast<f32>(r1i.w) + (-bitcast<f32>(r7i.y));
    r1i.w = bitcast<i32>(t597);
    // 896: mad_sat r1.w, r4.z, r1.w, r7.y
    let t598 = saturate(bitcast<f32>(r4i.z) * bitcast<f32>(r1i.w) + bitcast<f32>(r7i.y));
    r1i.w = bitcast<i32>(t598);
    // 897: mov_sat r12.x, r12.x
    r12.x = saturate(r12.x);
    // 898: mul r4.z, r12.x, r14.x
    let t599 = r12.x * bitcast<f32>(r14i.x);
    r4i.z = bitcast<i32>(t599);
    // 899: max r1.w, r1.w, r4.z
    let t600 = max(bitcast<f32>(r1i.w), bitcast<f32>(r4i.z));
    r1i.w = bitcast<i32>(t600);
    // 900: mad r9.xyz, r8.x, r9.xyzx, -r20.xyzx
    let t601 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + (-r20.xyz);
    r9i.x = bitcast<i32>(t601.x);
    r9i.y = bitcast<i32>(t601.y);
    r9i.z = bitcast<i32>(t601.z);
    // 901: mad r9.xyz, r1.w, r9.xyzx, r20.xyzx
    let t602 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r20.xyz;
    r9i.x = bitcast<i32>(t602.x);
    r9i.y = bitcast<i32>(t602.y);
    r9i.z = bitcast<i32>(t602.z);
    // 902: mad r1.w, r15.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t603 = bitcast<f32>(r15i.x) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t603);
    // 903: add_sat r4.z, r14.w, l(2.00000003e-01)
    let t604 = saturate(bitcast<f32>(r14i.w) + 0.2);
    r4i.z = bitcast<i32>(t604);
    // 904: add r4.z, r1.w, r4.z
    let t605 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t605);
    // 905: mul r4.z, r4.z, l(-4.00000006e-01)
    let t606 = bitcast<f32>(r4i.z) * -0.4;
    r4i.z = bitcast<i32>(t606);
    // 906: add r1.w, r1.w, r1.w
    let t607 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t607);
    // 907: div r1.w, r4.z, r1.w
    let t608 = bitcast<f32>(r4i.z) / bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t608);
    // 908: add_sat r1.w, r1.w, l(4.00000006e-01)
    let t609 = saturate(bitcast<f32>(r1i.w) + 0.4);
    r1i.w = bitcast<i32>(t609);
    // 909: mul r1.w, r7.z, r1.w
    let t610 = bitcast<f32>(r7i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t610);
    // 910: mul r1.w, r14.z, r1.w
    let t611 = bitcast<f32>(r14i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t611);
    // 911: mul r1.w, r8.y, r1.w
    let t612 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t612);
    // 912: mul r1.w, r8.w, r1.w
    let t613 = r8.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t613);
    // 913: mul r4.z, r0.z, r1.w
    let t614 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w);
    r4i.z = bitcast<i32>(t614);
    // 914: mad r8.xyz, r19.yzwy, r22.x, r4.x
    let t615 = r19.yzw * r22.xxx + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r8i.x = bitcast<i32>(t615.x);
    r8i.y = bitcast<i32>(t615.y);
    r8i.z = bitcast<i32>(t615.z);
    // 915: mad r14.xyw, r23.xyxz, r22.y, r4.y
    let t616 = r23.xyz * r22.yyy + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y));
    r14i.x = bitcast<i32>(t616.x);
    r14i.y = bitcast<i32>(t616.y);
    r14i.w = bitcast<i32>(t616.z);
    // 916: mul r8.xyz, r8.xyzx, r14.xywx
    let t617 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r8i.x = bitcast<i32>(t617.x);
    r8i.y = bitcast<i32>(t617.y);
    r8i.z = bitcast<i32>(t617.z);
    // 917: mad r14.xyw, r16.xyxz, r6.w, r5.w
    let t618 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r6.www + r5.www;
    r14i.x = bitcast<i32>(t618.x);
    r14i.y = bitcast<i32>(t618.y);
    r14i.w = bitcast<i32>(t618.z);
    // 918: mul r8.xyz, r8.xyzx, r14.xywx
    let t619 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r8i.x = bitcast<i32>(t619.x);
    r8i.y = bitcast<i32>(t619.y);
    r8i.z = bitcast<i32>(t619.z);
    // 919: mul r8.xyz, r25.xyzx, r8.xyzx
    let t620 = r25.xyz * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t620.x);
    r8i.y = bitcast<i32>(t620.y);
    r8i.z = bitcast<i32>(t620.z);
    // 920: mad r8.xyz, r8.xyzx, r9.xyzx, r24.xyzx
    let t621 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r24.xyz;
    r8i.x = bitcast<i32>(t621.x);
    r8i.y = bitcast<i32>(t621.y);
    r8i.z = bitcast<i32>(t621.z);
    // 921: lt r4.x, l(5.00000000e-01), r4.z
    r4i.x = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r4i.z));
    // 922: mad r0.z, r1.w, r0.z, l(-5.00000000e-01)
    let t622 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z) + -0.5;
    r0i.z = bitcast<i32>(t622);
    // 923: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t623 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t623);
    // 924: add r9.xyz, -r21.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t624 = (-r21.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t624.x);
    r9i.y = bitcast<i32>(t624.y);
    r9i.z = bitcast<i32>(t624.z);
    // 925: mad r9.xyz, -r0.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t625 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t625.x);
    r9i.y = bitcast<i32>(t625.y);
    r9i.z = bitcast<i32>(t625.z);
    // 926: add r0.z, r4.z, r4.z
    let t626 = bitcast<f32>(r4i.z) + bitcast<f32>(r4i.z);
    r0i.z = bitcast<i32>(t626);
    // 927: mul r14.xyw, r21.xyxz, r0.z
    let t627 = r21.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r14i.x = bitcast<i32>(t627.x);
    r14i.y = bitcast<i32>(t627.y);
    r14i.w = bitcast<i32>(t627.z);
    // 928: movc_sat r4.xyz, r4.x, r9.xyzx, r14.xywx
    let t628 = saturate(select(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), (r4i.xxx != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t628.x);
    r4i.y = bitcast<i32>(t628.y);
    r4i.z = bitcast<i32>(t628.z);
    // 929: mad r4.xyz, r6.xyzx, r8.xyzx, r4.xyzx
    let t629 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t629.x);
    r4i.y = bitcast<i32>(t629.y);
    r4i.z = bitcast<i32>(t629.z);
    // 930: add r4.xyz, r4.xyzx, r13.xyzx
    let t630 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r4i.x = bitcast<i32>(t630.x);
    r4i.y = bitcast<i32>(t630.y);
    r4i.z = bitcast<i32>(t630.z);
    // 931: min r0.z, r12.w, l(1.00000000e+00)
    let t631 = min(bitcast<f32>(r12i.w), 1.0);
    r0i.z = bitcast<i32>(t631);
    // 932: max r0.z, r0.z, l(9.80000019e-01)
    let t632 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t632);
    // 933: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t633 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t633.x);
    r4i.y = bitcast<i32>(t633.y);
    r4i.z = bitcast<i32>(t633.z);
    // 934: min r4.xyz, r0.z, r4.xyzx
    let t634 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = bitcast<i32>(t634.x);
    r4i.y = bitcast<i32>(t634.y);
    r4i.z = bitcast<i32>(t634.z);
    // 935: mad r6.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r10.xyzx
    let t635 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r10.xyz;
    r6i.x = bitcast<i32>(t635.x);
    r6i.y = bitcast<i32>(t635.y);
    r6i.z = bitcast<i32>(t635.z);
    // 936: dp3 r0.z, r6.xyzx, r6.xyzx
    let t636 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r0i.z = bitcast<i32>(t636);
    // 937: max r0.z, r0.z, l(1.17549435e-38)
    let t637 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t637);
    // 938: rsq r0.z, r0.z
    let t638 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t638);
    // 939: mul r6.xyz, r0.z, r6.xyzx
    let t639 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t639.x);
    r6i.y = bitcast<i32>(t639.y);
    r6i.z = bitcast<i32>(t639.z);
    // 940: dp3 r0.z, -r6.xyzx, r1.xyzx
    let t640 = dot((-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t640);
    // 941: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t641 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t641);
    // 942: add r6.xyz, r1.w, -cb0[7].xyzx
    let t642 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-ac_light_color().xyz);
    r6i.x = bitcast<i32>(t642.x);
    r6i.y = bitcast<i32>(t642.y);
    r6i.z = bitcast<i32>(t642.z);
    // 943: mad_sat r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t643 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r6i.x = bitcast<i32>(t643.x);
    r6i.y = bitcast<i32>(t643.y);
    r6i.z = bitcast<i32>(t643.z);
    // 944: mad r3.xyz, r3.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t644 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r3i.x = bitcast<i32>(t644.x);
    r3i.y = bitcast<i32>(t644.y);
    r3i.z = bitcast<i32>(t644.z);
    // 945: dp3 r1.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t645 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t645);
    // 946: add r8.xyz, -r3.xyzx, r1.w
    let t646 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r8i.x = bitcast<i32>(t646.x);
    r8i.y = bitcast<i32>(t646.y);
    r8i.z = bitcast<i32>(t646.z);
    // 947: add_sat r3.xyz, r3.xyzx, -r8.xyzx
    let t647 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))));
    r3i.x = bitcast<i32>(t647.x);
    r3i.y = bitcast<i32>(t647.y);
    r3i.z = bitcast<i32>(t647.z);
    // 948: dp3 r1.w, v9.xyzx, r1.xyzx
    let t648 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t648);
    // 949: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t649 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t649);
    // 950: mul r0.z, r0.z, cb4[19].w
    let t650 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t650);
    // 951: mul r6.xyz, r6.xyzx, r0.z
    let t651 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r6i.x = bitcast<i32>(t651.x);
    r6i.y = bitcast<i32>(t651.y);
    r6i.z = bitcast<i32>(t651.z);
    // 952: mul r3.xyz, r3.xyzx, r6.xyzx
    let t652 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t652.x);
    r3i.y = bitcast<i32>(t652.y);
    r3i.z = bitcast<i32>(t652.z);
    // 953: max r0.z, r10.w, r1.w
    let t653 = max(r10.w, bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t653);
    // 954: add r0.z, r0.z, l(5.00000000e-01)
    let t654 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t654);
    // 955: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t655 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t655);
    // 956: mul r0.z, r0.z, r12.z
    let t656 = bitcast<f32>(r0i.z) * r12.z;
    r0i.z = bitcast<i32>(t656);
    // 957: mad r3.xyz, r3.xyzx, r0.z, r4.xyzx
    let t657 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t657.x);
    r3i.y = bitcast<i32>(t657.y);
    r3i.z = bitcast<i32>(t657.z);
    // 958: mad r0.z, cb4[19].x, l(8.00000012e-01), l(2.00000003e-01)
    let t658 = m.ext[19].x * 0.8 + 0.2;
    r0i.z = bitcast<i32>(t658);
    // 959: add r4.xyz, -r2.xyzx, cb4[16].xyzx
    let t659 = (-r2.xyz) + m.ext[16].xyz;
    r4i.x = bitcast<i32>(t659.x);
    r4i.y = bitcast<i32>(t659.y);
    r4i.z = bitcast<i32>(t659.z);
    // 960: mad r4.xyz, r0.z, r4.xyzx, r2.xyzx
    let t660 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r2.xyz;
    r4i.x = bitcast<i32>(t660.x);
    r4i.y = bitcast<i32>(t660.y);
    r4i.z = bitcast<i32>(t660.z);
    // 961: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t661 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t661.x);
    r4i.y = bitcast<i32>(t661.y);
    r4i.z = bitcast<i32>(t661.z);
    // 962: min r4.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t662 = min(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r4i.x = bitcast<i32>(t662.x);
    r4i.y = bitcast<i32>(t662.y);
    r4i.z = bitcast<i32>(t662.z);
    // 963: add r6.xyz, r3.xyzx, -r4.xyzx
    let t663 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r6i.x = bitcast<i32>(t663.x);
    r6i.y = bitcast<i32>(t663.y);
    r6i.z = bitcast<i32>(t663.z);
    // 964: mad r6.xyz, r4.w, r6.xyzx, r4.xyzx
    let t664 = r4.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t664.x);
    r6i.y = bitcast<i32>(t664.y);
    r6i.z = bitcast<i32>(t664.z);
    // 965: add r6.xyz, -r3.xyzx, r6.xyzx
    let t665 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t665.x);
    r6i.y = bitcast<i32>(t665.y);
    r6i.z = bitcast<i32>(t665.z);
    // 966: mad r3.xyz, cb4[19].y, r6.xyzx, r3.xyzx
    let t666 = m.ext[19].yyy * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t666.x);
    r3i.y = bitcast<i32>(t666.y);
    r3i.z = bitcast<i32>(t666.z);
    // 967: mad r4.xyz, r11.x, r4.xyzx, -r3.xyzx
    let t667 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r4i.x = bitcast<i32>(t667.x);
    r4i.y = bitcast<i32>(t667.y);
    r4i.z = bitcast<i32>(t667.z);
    // 968: mad r3.xyz, r11.x, r4.xyzx, r3.xyzx
    let t668 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t668.x);
    r3i.y = bitcast<i32>(t668.y);
    r3i.z = bitcast<i32>(t668.z);
    // 969: mul r0.z, r16.w, r16.w
    let t669 = bitcast<f32>(r16i.w) * bitcast<f32>(r16i.w);
    r0i.z = bitcast<i32>(t669);
    // 970: mul r0.z, r0.z, r13.w
    let t670 = bitcast<f32>(r0i.z) * bitcast<f32>(r13i.w);
    r0i.z = bitcast<i32>(t670);
    // 971: mul r0.z, r0.z, cb4[21].y
    let t671 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t671);
    // 972: mad r1.xyz, cb0[6].xyzx, r7.x, r1.xyzx
    let t672 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t672.x);
    r1i.y = bitcast<i32>(t672.y);
    r1i.z = bitcast<i32>(t672.z);
    // 973: dp3 r1.w, r1.xyzx, r1.xyzx
    let t673 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t673);
    // 974: rsq r1.w, r1.w
    let t674 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t674);
    // 975: mul r1.xyz, r1.w, r1.xyzx
    let t675 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t675.x);
    r1i.y = bitcast<i32>(t675.y);
    r1i.z = bitcast<i32>(t675.z);
    // 976: dp3 r1.x, r1.xyzx, r5.xyzx
    let t676 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r1i.x = bitcast<i32>(t676);
    // 977: add r1.x, r1.x, l(1.00000000e+00)
    let t677 = bitcast<f32>(r1i.x) + 1.0;
    r1i.x = bitcast<i32>(t677);
    // 978: mul r1.x, r1.x, l(5.00000000e-01)
    let t678 = bitcast<f32>(r1i.x) * 0.5;
    r1i.x = bitcast<i32>(t678);
    // 979: mad r1.y, cb4[18].w, l(2.50000000e-01), l(7.50000000e-01)
    let t679 = m.ext[18].w * 0.25 + 0.75;
    r1i.y = bitcast<i32>(t679);
    // 980: mov_sat r4.xyz, cb0[7].xyzx
    let t680 = saturate(ac_light_color().xyz);
    r4i.x = bitcast<i32>(t680.x);
    r4i.y = bitcast<i32>(t680.y);
    r4i.z = bitcast<i32>(t680.z);
    // 981: mul r5.xyz, r0.z, r4.xyzx
    let t681 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t681.x);
    r5i.y = bitcast<i32>(t681.y);
    r5i.z = bitcast<i32>(t681.z);
    // 982: mul r5.xyz, r5.xyzx, cb4[21].y
    let t682 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * m.ext[21].yyy;
    r5i.x = bitcast<i32>(t682.x);
    r5i.y = bitcast<i32>(t682.y);
    r5i.z = bitcast<i32>(t682.z);
    // 983: mul r0.z, r12.y, l(5.12000000e+02)
    let t683 = r12.y * 512.0;
    r0i.z = bitcast<i32>(t683);
    // 984: log r1.x, |r1.x|
    let t684 = log2(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t684);
    // 985: mul r0.z, r0.z, r1.x
    let t685 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t685);
    // 986: exp r0.z, r0.z
    let t686 = exp2(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t686);
    // 987: mul r0.z, r0.z, cb4[21].y
    let t687 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t687);
    // 988: mul r0.z, r0.z, l(3.00000000e+00)
    let t688 = bitcast<f32>(r0i.z) * 3.0;
    r0i.z = bitcast<i32>(t688);
    // 989: mul r1.xzw, r4.xxyz, r0.z
    let t689 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t689.x);
    r1i.z = bitcast<i32>(t689.y);
    r1i.w = bitcast<i32>(t689.z);
    // 990: mul_sat r1.xzw, r7.w, r1.xxzw
    let t690 = saturate(r7.www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t690.x);
    r1i.z = bitcast<i32>(t690.y);
    r1i.w = bitcast<i32>(t690.z);
    // 991: mad_sat r1.xzw, r5.xxyz, r7.w, r1.xxzw
    let t691 = saturate(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r7.www + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t691.x);
    r1i.z = bitcast<i32>(t691.y);
    r1i.w = bitcast<i32>(t691.z);
    // 992: add r0.z, -r1.y, l(1.00000000e+00)
    let t692 = (-bitcast<f32>(r1i.y)) + 1.0;
    r0i.z = bitcast<i32>(t692);
    // 993: add r4.x, -r0.z, r11.y
    let t693 = (-bitcast<f32>(r0i.z)) + r11.y;
    r4i.x = bitcast<i32>(t693);
    // 994: mul r4.x, r4.x, cb4[18].w
    let t694 = bitcast<f32>(r4i.x) * m.ext[18].w;
    r4i.x = bitcast<i32>(t694);
    // 995: add r0.z, -r0.z, r1.y
    let t695 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t695);
    // 996: div r0.z, r4.x, r0.z
    let t696 = bitcast<f32>(r4i.x) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t696);
    // 997: add r0.z, -r0.z, l(1.00000000e+00)
    let t697 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t697);
    // 998: mul r1.xyz, r0.z, r1.xzwx
    let t698 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t698.x);
    r1i.y = bitcast<i32>(t698.y);
    r1i.z = bitcast<i32>(t698.z);
    // 999: mad r1.xyz, r1.xyzx, r14.z, r3.xyzx
    let t699 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t699.x);
    r1i.y = bitcast<i32>(t699.y);
    r1i.z = bitcast<i32>(t699.z);
    // 1000: add r3.xyz, -r1.xyzx, r2.xyzx
    let t700 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r2.xyz;
    r3i.x = bitcast<i32>(t700.x);
    r3i.y = bitcast<i32>(t700.y);
    r3i.z = bitcast<i32>(t700.z);
    // 1001: mad r1.xyz, cb4[18].z, r3.xyzx, r1.xyzx
    let t701 = m.ext[18].zzz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t701.x);
    r1i.y = bitcast<i32>(t701.y);
    r1i.z = bitcast<i32>(t701.z);
    // 1002: mad r0.z, cb4[18].y, r11.w, r11.z
    let t702 = m.ext[18].y * r11.w + r11.z;
    r0i.z = bitcast<i32>(t702);
    // 1003: mad r3.x, cb0[19].x, cb4[18].x, v5.x
    let t703 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * m.ext[18].x + v5.x;
    r3i.x = bitcast<i32>(t703);
    // 1004: mad r3.y, cb0[19].x, cb4[17].x, v5.y
    let t704 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * m.ext[17].x + v5.y;
    r3i.y = bitcast<i32>(t704);
    // 1005: sample_indexable(texture2d) r1.w, r3.xyxx, t13.yzwx, s14
    let t705 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0)).x;
    r1i.w = bitcast<i32>(t705);
    // 1006: min r0.z, r0.z, r1.w
    let t706 = min(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t706);
    // 1007: dp3 r1.w, r2.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t707 = dot(r2.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r1i.w = bitcast<i32>(t707);
    // 1008: mad r1.w, r1.w, l(-6.00000000e+00), l(1.00000000e+01)
    let t708 = bitcast<f32>(r1i.w) * -6.0 + 10.0;
    r1i.w = bitcast<i32>(t708);
    // 1009: mad r1.w, cb4[29].y, r1.w, l(1.00000000e+00)
    let t709 = m.over2.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t709);
    // 1010: max r1.w, r1.w, l(1.00000000e+00)
    let t710 = max(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t710);
    // 1011: min r1.w, r1.w, l(9.90000000e+01)
    let t711 = min(bitcast<f32>(r1i.w), 99.0);
    r1i.w = bitcast<i32>(t711);
    // 1012: mul r2.xyz, r1.w, r2.xyzx
    let t712 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r2.xyz;
    r2.x = t712.x;
    r2.y = t712.y;
    r2.z = t712.z;
    // 1013: mul_sat r1.w, cb4[29].y, l(9.99824047e+00)
    let t713 = saturate(m.over2.y * 9.99824);
    r1i.w = bitcast<i32>(t713);
    // 1014: mul r3.x, r1.w, l(7.73993805e-02)
    let t714 = bitcast<f32>(r1i.w) * 0.07739938;
    r3i.x = bitcast<i32>(t714);
    // 1015: add r3.y, r1.w, l(5.49999997e-02)
    let t715 = bitcast<f32>(r1i.w) + 0.055;
    r3i.y = bitcast<i32>(t715);
    // 1016: mul r3.y, r3.y, l(9.47867334e-01)
    let t716 = bitcast<f32>(r3i.y) * 0.94786733;
    r3i.y = bitcast<i32>(t716);
    // 1017: log r3.y, r3.y
    let t717 = log2(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t717);
    // 1018: mul r3.y, r3.y, l(2.40000010e+00)
    let t718 = bitcast<f32>(r3i.y) * 2.4;
    r3i.y = bitcast<i32>(t718);
    // 1019: exp r3.y, r3.y
    let t719 = exp2(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t719);
    // 1020: ge r1.w, l(4.04499993e-02), r1.w
    r1i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r1i.w));
    // 1021: movc r1.w, r1.w, r3.x, r3.y
    r1i.w = select(r3i.y, r3i.x, (r1i.w != i32(0i)));
    // 1022: mul r1.w, r0.z, r1.w
    let t720 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t720);
    // 1023: mad r2.xyz, r0.z, r2.xyzx, -r1.xyzx
    let t721 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r2.xyz + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r2.x = t721.x;
    r2.y = t721.y;
    r2.z = t721.z;
    // 1024: mad o0.xyz, r1.w, r2.xyzx, r1.xyzx
    let t722 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t722.x;
    o0.y = t722.y;
    o0.z = t722.z;
    // 1025: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t723 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t723.x);
    r0i.z = bitcast<i32>(t723.y);
    // 1026: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1027: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t724 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t724);
    // 1028: movc r0.y, r1.x, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r1i.x != i32(0i)));
    // 1029: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t725 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t725.x);
    r0i.y = bitcast<i32>(t725.y);
    // 1030: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1031: frc r0.x, |r0.x|
    let t726 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t726);
    // 1032: movc r0.x, r0.z, r0.x, -r0.x
    let t727 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t727);
    // 1033: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1034: frc r0.y, |r0.y|
    let t728 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t728);
    // 1035: movc r0.y, r0.z, r0.y, -r0.y
    let t729 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t729);
    // 1036: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t730 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t730.x);
    r0i.y = bitcast<i32>(t730.y);
    // 1037: ftoi r0.xy, r0.xyxx
    let t731 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t731.x;
    r0i.y = t731.y;
    // 1038: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1039: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1040: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t732 = 0.0625 * ac_acs_glow_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t732);
    // 1041: mul_sat r0.y, cb4[22].x, l(1.00001001e+00)
    let t733 = saturate(m.ext[22].x * 1.00001);
    r0i.y = bitcast<i32>(t733);
    // 1042: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1043: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 1044: sample_l_indexable(texture2d) r0.z, v5.xyxx, t4.xywz, s5, cb4[22].w
    let t734 = ac_sample_level(main_tex, 0u, v5.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t734);
    // 1045: add r0.w, -r0.w, l(1.00000000e+00)
    let t735 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t735);
    // 1046: mul r0.w, r0.w, cb4[23].z
    let t736 = bitcast<f32>(r0i.w) * m.ext[23].z;
    r0i.w = bitcast<i32>(t736);
    // 1047: sqrt r0.w, r0.w
    let t737 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t737);
    // 1048: add_sat r0.w, r0.w, cb4[19].z
    let t738 = saturate(bitcast<f32>(r0i.w) + m.ext[19].z);
    r0i.w = bitcast<i32>(t738);
    // 1049: mad r1.x, r15.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t739 = bitcast<f32>(r15i.y) * -0.06666667 + 1.0;
    r1i.x = bitcast<i32>(t739);
    // 1050: max r1.x, r1.x, l(0.00000000e+00)
    let t740 = max(bitcast<f32>(r1i.x), 0.0);
    r1i.x = bitcast<i32>(t740);
    // 1051: mul r0.w, r0.w, r1.x
    let t741 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t741);
    // 1052: mul r1.x, r0.w, l(1.00000005e-03)
    let t742 = bitcast<f32>(r0i.w) * 0.001;
    r1i.x = bitcast<i32>(t742);
    // 1053: mov r1.y, l(0)
    r1i.y = 0i;
    // 1054: add r5.xyzw, r1.xyyx, v5.xyxy
    let t743 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.x)) + v5.xyxy;
    r5i.x = bitcast<i32>(t743.x);
    r5i.y = bitcast<i32>(t743.y);
    r5i.z = bitcast<i32>(t743.z);
    r5.w = t743.w;
    // 1055: sample_b_indexable(texture2d) r2.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    r2.x = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    // 1056: sample_b_indexable(texture2d) r2.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    // 1057: max r2.x, r2.y, r2.x
    r2.x = max(r2.y, r2.x);
    // 1058: mad r2.yz, r0.w, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), v5.xxyx
    let t744 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.y = t744.x;
    r2.z = t744.y;
    // 1059: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, r2.yz, vec4<f32>(1.0), m.ext[22].w).w;
    // 1060: mov r1.zw, -r1.x
    let t745 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r1i.z = bitcast<i32>(t745.x);
    r1i.w = bitcast<i32>(t745.y);
    // 1061: add r5.xyzw, r1.xzwy, v5.xyxy
    let t746 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.y)) + v5.xyxy;
    r5i.x = bitcast<i32>(t746.x);
    r5i.y = bitcast<i32>(t746.y);
    r5i.z = bitcast<i32>(t746.z);
    r5.w = t746.w;
    // 1062: sample_b_indexable(texture2d) r1.z, r5.xyxx, t4.xywz, s5, cb4[22].w
    let t747 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.z = bitcast<i32>(t747);
    // 1063: max r1.z, r1.z, r2.y
    let t748 = max(bitcast<f32>(r1i.z), r2.y);
    r1i.z = bitcast<i32>(t748);
    // 1064: max r1.z, r1.z, r2.x
    let t749 = max(bitcast<f32>(r1i.z), r2.x);
    r1i.z = bitcast<i32>(t749);
    // 1065: sample_b_indexable(texture2d) r1.w, r5.zwzz, t4.xyzw, s5, cb4[22].w
    let t750 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t750);
    // 1066: mad r5.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v5.xyxy
    let t751 = vec4<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v5.xyxy;
    r5i.x = bitcast<i32>(t751.x);
    r5i.y = bitcast<i32>(t751.y);
    r5i.z = bitcast<i32>(t751.z);
    r5.w = t751.w;
    // 1067: sample_b_indexable(texture2d) r1.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    let t752 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.x = bitcast<i32>(t752);
    // 1068: max r1.x, r1.x, r1.w
    let t753 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t753);
    // 1069: sample_b_indexable(texture2d) r1.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    let t754 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.y = bitcast<i32>(t754);
    // 1070: mad r2.xy, -r0.w, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v5.xyxx
    let t755 = (-vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.x = t755.x;
    r2.y = t755.y;
    // 1071: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s5, cb4[22].w
    let t756 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t756);
    // 1072: max r1.y, r1.w, r1.y
    let t757 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t757);
    // 1073: max r1.x, r1.y, r1.x
    let t758 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t758);
    // 1074: max r1.x, r1.x, r1.z
    let t759 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t759);
    // 1075: max r1.x, r0.z, r1.x
    let t760 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t760);
    // 1076: add r1.x, r1.x, l(-3.00000012e-01)
    let t761 = bitcast<f32>(r1i.x) + -0.3;
    r1i.x = bitcast<i32>(t761);
    // 1077: mul_sat r1.x, r1.x, l(2.50000000e+00)
    let t762 = saturate(bitcast<f32>(r1i.x) * 2.5);
    r1i.x = bitcast<i32>(t762);
    // 1078: add r0.w, r0.w, r0.w
    let t763 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t763);
    // 1079: min r0.w, r0.w, l(1.00000000e+00)
    let t764 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t764);
    // 1080: add r1.x, -r0.z, r1.x
    let t765 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t765);
    // 1081: mad r0.z, r0.w, r1.x, r0.z
    let t766 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t766);
    // 1082: mad r0.z, -r2.w, r3.w, r0.z
    let t767 = (-bitcast<f32>(r2i.w)) * r3.w + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t767);
    // 1083: mad r0.z, cb4[19].y, r0.z, r4.w
    let t768 = m.ext[19].y * bitcast<f32>(r0i.z) + r4.w;
    r0i.z = bitcast<i32>(t768);
    // 1084: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t769 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t769);
    // 1085: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1086: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 1087: add r0.x, -r0.z, r0.x
    let t770 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t770);
    // 1088: mad r0.x, cb4[20].x, r0.x, r0.z
    let t771 = m.ext[20].x * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t771);
    // 1089: min r0.x, r0.x, r0.z
    let t772 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t772);
    // 1090: mul r0.x, r0.x, cb4[20].y
    let t773 = bitcast<f32>(r0i.x) * m.ext[20].y;
    r0i.x = bitcast<i32>(t773);
    // 1091: min r0.x, r0.x, r0.y
    let t774 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t774);
    // 1092: max r0.y, cb4[20].w, l(1.09999999e-02)
    let t775 = max(m.ext[20].w, 0.011);
    r0i.y = bitcast<i32>(t775);
    // 1093: min r0.y, r0.y, l(1.00000000e+00)
    let t776 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t776);
    // 1094: add r0.z, r0.x, l(-8.99999961e-03)
    let t777 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t777);
    // 1095: round_pi r0.z, r0.z
    let t778 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t778);
    // 1096: min r0.x, r0.z, r0.x
    let t779 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t779);
    // 1097: add r0.y, -r0.y, r0.x
    let t780 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t780);
    // 1098: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1099: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1100: mov o0.w, r0.x
    let t781 = bitcast<f32>(r0i.x);
    o0.w = t781;
    // 1101: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs_glow(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    return v.pos;
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sd = m.ext[15];
    let lw = m.ext[23].w * m.ext[23].z * m.color1.x;
    let w = (1.0 - ac_sample_level(line_tex, 3u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0), 0.0).b) * lw * 0.006;
    return v.pos + v.normal * w * reach;
}

// AC/acs, the line pass, pixel program.
const ac_acs_glow_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_glow_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v4 = vec4<f32>(i.uv0, ac_view_depth(i), 0.0);
    let v5 = vec4<f32>(i.tangent, 0.0);
    let v6 = vec4<f32>(i.normal, 0.0);
    let v7 = vec4<f32>(i.bitangent, 0.0);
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
    var r6 = vec4<f32>(0.0);
    var r6i = vec4<i32>(0i);
    var r7 = vec4<f32>(0.0);
    var r7i = vec4<i32>(0i);
    // 53: add r0.xy, cb2[27].yzyy, cb2[27].yzyy
    let t1 = m.shadow.yz + m.shadow.yz;
    r0.x = t1.x;
    r0i.y = bitcast<i32>(t1.y);
    // 54: mul r1.x, cb2[24].y, cb2[26].w
    let t2 = m.color1.y * m.color3.w;
    r1i.x = bitcast<i32>(t2);
    // 55: mul r1.y, cb2[24].w, cb2[27].x
    let t3 = m.color1.w * m.shadow.x;
    r1i.y = bitcast<i32>(t3);
    // 56: add r0.z, -cb2[25].y, cb2[25].z
    r0.z = (-m.color2.y) + m.color2.z;
    // 57: mad r1.xy, r1.xyxx, r0.z, cb2[25].y
    let t4 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * r0.zz + m.color2.yy;
    r1i.x = bitcast<i32>(t4.x);
    r1i.y = bitcast<i32>(t4.y);
    // 58: mad r0.xy, v4.xyxx, r1.xyxx, r0.xyxx
    let t5 = v4.xy * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t5.x;
    r0i.y = bitcast<i32>(t5.y);
    // 59: add r0.xy, r0.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t6 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) + vec2<f32>(-1.0, -1.0);
    r0.x = t6.x;
    r0i.y = bitcast<i32>(t6.y);
    // 60: mad r0.xy, r1.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r0.xyxx
    let t7 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t7.x;
    r0i.y = bitcast<i32>(t7.y);
    // 61: add r0.w, cb2[27].w, l(-5.00000000e-01)
    let t8 = m.shadow.w + -0.5;
    r0i.w = bitcast<i32>(t8);
    // 62: mul r0.w, r0.w, l(6.28318548e+00)
    let t9 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t9);
    // 63: sincos r1.x, r2.x, r0.w
    let sc63_sin = sin(bitcast<f32>(r0i.w));
    let sc63_cos = cos(bitcast<f32>(r0i.w));
    let t10 = sc63_sin;
    r1i.x = bitcast<i32>(t10);
    let t11 = sc63_cos;
    r2i.x = bitcast<i32>(t11);
    // 64: mov r3.z, r1.x
    r3i.z = r1i.x;
    // 65: mov r3.y, r2.x
    r3i.y = r2i.x;
    // 66: mov r3.x, -r1.x
    let t12 = (-bitcast<f32>(r1i.x));
    r3i.x = bitcast<i32>(t12);
    // 67: dp2 r1.y, r0.xyxx, r3.xyxx
    let t13 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r1i.y = bitcast<i32>(t13);
    // 68: dp2 r1.x, r0.xyxx, r3.yzyy
    let t14 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t14);
    // 69: add r0.xy, r1.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t15 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(0.5, 0.5);
    r0.x = t15.x;
    r0i.y = bitcast<i32>(t15.y);
    // 70: mov_sat r1.xy, r0.xyxx
    let t16 = saturate(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r1i.x = bitcast<i32>(t16.x);
    r1i.y = bitcast<i32>(t16.y);
    // 71: frc r1.xy, r1.xyxx
    let t17 = fract(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.x = bitcast<i32>(t17.x);
    r1i.y = bitcast<i32>(t17.y);
    // 72: add r1.xy, -r0.xyxx, r1.xyxx
    let t18 = (-vec2<f32>(r0.x, bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t18.x);
    r1i.y = bitcast<i32>(t18.y);
    // 73: mad r0.xy, cb2[28].x, r1.xyxx, r0.xyxx
    let t19 = m.over1.xx * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t19.x;
    r0i.y = bitcast<i32>(t19.y);
    // 74: sample_indexable(texture2d) r1.xyzw, r0.xyxx, t2.xyzw, s3
    let t20 = ac_sample(over6_tex, 10u, vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r1i.x = bitcast<i32>(t20.x);
    r1i.y = bitcast<i32>(t20.y);
    r1.z = t20.z;
    r1i.w = bitcast<i32>(t20.w);
    // 75: round_pi r0.xy, r0.xyxx
    let t21 = ceil(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r0.x = t21.x;
    r0i.y = bitcast<i32>(t21.y);
    // 76: min r0.x, r0.y, r0.x
    r0.x = min(bitcast<f32>(r0i.y), r0.x);
    // 77: add r0.x, r0.x, l(-1.00000000e+00)
    r0.x = r0.x + -1.0;
    // 78: mad r0.x, cb2[28].x, r0.x, l(1.00000000e+00)
    r0.x = m.over1.x * r0.x + 1.0;
    // 79: mul r0.x, r0.x, r1.w
    r0.x = r0.x * bitcast<f32>(r1i.w);
    // 80: ge r0.y, r1.y, r1.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.y) >= r1.z);
    // 81: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 82: add r2.xy, -r1.zyzz, r1.yzyy
    let t22 = (-vec2<f32>(r1.z, bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.y), r1.z);
    r2i.x = bitcast<i32>(t22.x);
    r2i.y = bitcast<i32>(t22.y);
    // 83: mad r2.xy, r0.y, r2.xyxx, r1.zyzz
    let t23 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(r1.z, bitcast<f32>(r1i.y));
    r2i.x = bitcast<i32>(t23.x);
    r2i.y = bitcast<i32>(t23.y);
    // 84: ge r0.y, r1.x, r2.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r2i.x));
    // 85: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 86: mov r2.z, r1.x
    r2i.z = r1i.x;
    // 87: add r3.xyz, -r2.xyzx, r2.zyxz
    let t24 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r3i.x = bitcast<i32>(t24.x);
    r3i.y = bitcast<i32>(t24.y);
    r3i.z = bitcast<i32>(t24.z);
    // 88: mad r2.xyz, r0.y, r3.xyzx, r2.xyzx
    let t25 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t25.x);
    r2i.y = bitcast<i32>(t25.y);
    r2i.z = bitcast<i32>(t25.z);
    // 89: min r0.y, r2.y, r2.z
    let t26 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0i.y = bitcast<i32>(t26);
    // 90: add r0.y, -r0.y, r2.x
    let t27 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r2i.x);
    r0i.y = bitcast<i32>(t27);
    // 91: add r0.w, r2.x, l(1.00000001e-10)
    let t28 = bitcast<f32>(r2i.x) + 1.0e-10;
    r0i.w = bitcast<i32>(t28);
    // 92: div r0.y, r0.y, r0.w
    let t29 = bitcast<f32>(r0i.y) / bitcast<f32>(r0i.w);
    r0i.y = bitcast<i32>(t29);
    // 93: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t30 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t30);
    // 94: mul r0.y, r0.y, cb2[6].w
    let t31 = bitcast<f32>(r0i.y) * m.ext[6].w;
    r0i.y = bitcast<i32>(t31);
    // 95: mad r2.xy, v4.xyxx, cb2[8].xyxx, cb2[8].zwzz
    let t32 = v4.xy * m.ext[8].xy + m.ext[8].zw;
    r2i.x = bitcast<i32>(t32.x);
    r2i.y = bitcast<i32>(t32.y);
    // 96: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t1.xyzw, s2
    let t33 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r2i.x = bitcast<i32>(t33.x);
    r2i.y = bitcast<i32>(t33.y);
    r2i.z = bitcast<i32>(t33.z);
    r2i.w = bitcast<i32>(t33.w);
    // 97: lt r0.w, r2.w, l(5.00000000e-01)
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) < 0.5);
    // 98: movc r0.w, r0.w, l(0), l(1.00000000e+00)
    r0i.w = select(bitcast<i32>(1.0), 0i, (r0i.w != i32(0i)));
    // 99: mul r0.x, r0.w, r0.x
    r0.x = bitcast<f32>(r0i.w) * r0.x;
    // 100: mul r0.y, r0.x, r0.y
    let t34 = r0.x * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t34);
    // 101: mul r0.x, r0.x, cb2[6].w
    r0.x = r0.x * m.ext[6].w;
    // 102: mad r3.xyz, cb2[6].xyzx, r1.xyzx, -cb2[7].xyzx
    let t35 = m.ext[6].xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + (-m.ext[7].xyz);
    r3i.x = bitcast<i32>(t35.x);
    r3i.y = bitcast<i32>(t35.y);
    r3i.z = bitcast<i32>(t35.z);
    // 103: mad r3.xyz, r0.x, r3.xyzx, cb2[7].xyzx
    let t36 = r0.xxx * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + m.ext[7].xyz;
    r3i.x = bitcast<i32>(t36.x);
    r3i.y = bitcast<i32>(t36.y);
    r3i.z = bitcast<i32>(t36.z);
    // 104: add r1.xyz, r1.xyzx, -r3.xyzx
    let t37 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t37.x);
    r1i.y = bitcast<i32>(t37.y);
    r1.z = t37.z;
    // 105: mad r1.xyz, r0.y, r1.xyzx, r3.xyzx
    let t38 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t38.x);
    r1i.y = bitcast<i32>(t38.y);
    r1.z = t38.z;
    // 106: mov r0.x, cb2[25].w
    r0.x = m.color2.w;
    // 107: mov r0.y, cb2[26].x
    r0i.y = bitcast<i32>(m.color3.x);
    // 108: add r0.xy, r0.xyxx, r0.xyxx
    let t39 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t39.x;
    r0i.y = bitcast<i32>(t39.y);
    // 109: mul r3.x, cb2[24].z, cb2[24].y
    let t40 = m.color1.z * m.color1.y;
    r3i.x = bitcast<i32>(t40);
    // 110: mul r3.y, cb2[24].w, cb2[25].x
    let t41 = m.color1.w * m.color2.x;
    r3i.y = bitcast<i32>(t41);
    // 111: mad r3.xy, r3.xyxx, r0.z, cb2[25].y
    let t42 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * r0.zz + m.color2.yy;
    r3i.x = bitcast<i32>(t42.x);
    r3i.y = bitcast<i32>(t42.y);
    // 112: mad r0.xy, v4.xyxx, r3.xyxx, r0.xyxx
    let t43 = v4.xy * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t43.x;
    r0i.y = bitcast<i32>(t43.y);
    // 113: add r0.xy, r0.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t44 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) + vec2<f32>(-1.0, -1.0);
    r0.x = t44.x;
    r0i.y = bitcast<i32>(t44.y);
    // 114: mad r0.xy, r3.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r0.xyxx
    let t45 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t45.x;
    r0i.y = bitcast<i32>(t45.y);
    // 115: add r1.w, cb2[26].y, l(-5.00000000e-01)
    let t46 = m.color3.y + -0.5;
    r1i.w = bitcast<i32>(t46);
    // 116: mul r1.w, r1.w, l(6.28318548e+00)
    let t47 = bitcast<f32>(r1i.w) * 6.2831855;
    r1i.w = bitcast<i32>(t47);
    // 117: sincos r3.x, r4.x, r1.w
    let sc117_sin = sin(bitcast<f32>(r1i.w));
    let sc117_cos = cos(bitcast<f32>(r1i.w));
    let t48 = sc117_sin;
    r3i.x = bitcast<i32>(t48);
    let t49 = sc117_cos;
    r4i.x = bitcast<i32>(t49);
    // 118: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 119: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 120: mov r5.x, -r3.x
    let t50 = (-bitcast<f32>(r3i.x));
    r5i.x = bitcast<i32>(t50);
    // 121: dp2 r3.y, r0.xyxx, r5.xyxx
    let t51 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t51);
    // 122: dp2 r3.x, r0.xyxx, r5.yzyy
    let t52 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t52);
    // 123: add r0.xy, r3.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t53 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r0.x = t53.x;
    r0i.y = bitcast<i32>(t53.y);
    // 124: mov_sat r3.xy, r0.xyxx
    let t54 = saturate(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r3i.x = bitcast<i32>(t54.x);
    r3i.y = bitcast<i32>(t54.y);
    // 125: frc r3.xy, r3.xyxx
    let t55 = fract(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r3i.x = bitcast<i32>(t55.x);
    r3i.y = bitcast<i32>(t55.y);
    // 126: add r3.xy, -r0.xyxx, r3.xyxx
    let t56 = (-vec2<f32>(r0.x, bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y));
    r3i.x = bitcast<i32>(t56.x);
    r3i.y = bitcast<i32>(t56.y);
    // 127: mad r0.xy, cb2[26].z, r3.xyxx, r0.xyxx
    let t57 = m.color3.zz * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t57.x;
    r0i.y = bitcast<i32>(t57.y);
    // 128: sample_indexable(texture2d) r3.xyzw, r0.xyxx, t0.xyzw, s1
    let t58 = ac_sample(over5_tex, 9u, vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
    r3i.x = bitcast<i32>(t58.x);
    r3i.y = bitcast<i32>(t58.y);
    r3i.z = bitcast<i32>(t58.z);
    r3.w = t58.w;
    // 129: round_pi r0.xy, r0.xyxx
    let t59 = ceil(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r0.x = t59.x;
    r0i.y = bitcast<i32>(t59.y);
    // 130: min r0.x, r0.y, r0.x
    r0.x = min(bitcast<f32>(r0i.y), r0.x);
    // 131: add r0.x, r0.x, l(-1.00000000e+00)
    r0.x = r0.x + -1.0;
    // 132: mad r0.x, cb2[26].z, r0.x, l(1.00000000e+00)
    r0.x = m.color3.z * r0.x + 1.0;
    // 133: mul r0.x, r0.x, r3.w
    r0.x = r0.x * r3.w;
    // 134: mul r0.x, r0.w, r0.x
    r0.x = bitcast<f32>(r0i.w) * r0.x;
    // 135: ge r0.y, r3.y, r3.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r3i.y) >= bitcast<f32>(r3i.z));
    // 136: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 137: add r4.xy, -r3.zyzz, r3.yzyy
    let t60 = (-vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r4i.x = bitcast<i32>(t60.x);
    r4i.y = bitcast<i32>(t60.y);
    // 138: mad r4.xy, r0.y, r4.xyxx, r3.zyzz
    let t61 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r4i.x = bitcast<i32>(t61.x);
    r4i.y = bitcast<i32>(t61.y);
    // 139: ge r0.y, r3.x, r4.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r4i.x));
    // 140: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 141: mov r4.z, r3.x
    r4i.z = r3i.x;
    // 142: add r5.xyz, -r4.xyzx, r4.zyxz
    let t62 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r5i.x = bitcast<i32>(t62.x);
    r5i.y = bitcast<i32>(t62.y);
    r5i.z = bitcast<i32>(t62.z);
    // 143: mad r4.xyz, r0.y, r5.xyzx, r4.xyzx
    let t63 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t63.x);
    r4i.y = bitcast<i32>(t63.y);
    r4i.z = bitcast<i32>(t63.z);
    // 144: min r0.y, r4.y, r4.z
    let t64 = min(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.y = bitcast<i32>(t64);
    // 145: add r0.y, -r0.y, r4.x
    let t65 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r4i.x);
    r0i.y = bitcast<i32>(t65);
    // 146: add r1.w, r4.x, l(1.00000001e-10)
    let t66 = bitcast<f32>(r4i.x) + 1.0e-10;
    r1i.w = bitcast<i32>(t66);
    // 147: div r0.y, r0.y, r1.w
    let t67 = bitcast<f32>(r0i.y) / bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t67);
    // 148: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t68 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t68);
    // 149: mul r0.y, r0.y, cb2[12].w
    let t69 = bitcast<f32>(r0i.y) * m.ext[12].w;
    r0i.y = bitcast<i32>(t69);
    // 150: mul r0.y, r0.x, r0.y
    let t70 = r0.x * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t70);
    // 151: mul r0.x, r0.x, cb2[12].w
    r0.x = r0.x * m.ext[12].w;
    // 152: mad r4.xyz, cb2[12].xyzx, r3.xyzx, -cb2[13].xyzx
    let t71 = m.ext[12].xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[13].xyz);
    r4i.x = bitcast<i32>(t71.x);
    r4i.y = bitcast<i32>(t71.y);
    r4i.z = bitcast<i32>(t71.z);
    // 153: mad r4.xyz, r0.x, r4.xyzx, cb2[13].xyzx
    let t72 = r0.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + m.ext[13].xyz;
    r4i.x = bitcast<i32>(t72.x);
    r4i.y = bitcast<i32>(t72.y);
    r4i.z = bitcast<i32>(t72.z);
    // 154: add r3.xyz, r3.xyzx, -r4.xyzx
    let t73 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r3i.x = bitcast<i32>(t73.x);
    r3i.y = bitcast<i32>(t73.y);
    r3i.z = bitcast<i32>(t73.z);
    // 155: mad r3.xyz, r0.y, r3.xyzx, r4.xyzx
    let t74 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t74.x);
    r3i.y = bitcast<i32>(t74.y);
    r3i.z = bitcast<i32>(t74.z);
    // 156: add r3.xyz, r3.xyzx, -cb2[14].xyzx
    let t75 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[14].xyz);
    r3i.x = bitcast<i32>(t75.x);
    r3i.y = bitcast<i32>(t75.y);
    r3i.z = bitcast<i32>(t75.z);
    // 157: add r3.w, cb2[13].w, -cb2[14].w
    r3.w = m.ext[13].w + (-m.ext[14].w);
    // 158: mad r3.xyzw, r2.x, r3.xyzw, cb2[14].xyzw
    let t76 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) + m.ext[14].xyzw;
    r3i.x = bitcast<i32>(t76.x);
    r3i.y = bitcast<i32>(t76.y);
    r3i.z = bitcast<i32>(t76.z);
    r3.w = t76.w;
    // 159: add r1.xyz, r1.xyzx, -r3.xyzx
    let t77 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t77.x);
    r1i.y = bitcast<i32>(t77.y);
    r1.z = t77.z;
    // 160: add r1.w, -r3.w, cb2[7].w
    let t78 = (-r3.w) + m.ext[7].w;
    r1i.w = bitcast<i32>(t78);
    // 161: mad r1.xyzw, r2.y, r1.xyzw, r3.xyzw
    let t79 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z, bitcast<f32>(r1i.w)) + vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r1i.x = bitcast<i32>(t79.x);
    r1i.y = bitcast<i32>(t79.y);
    r1.z = t79.z;
    r1i.w = bitcast<i32>(t79.w);
    // 162: mul r0.xy, cb2[24].ywyy, cb2[28].yzyy
    let t80 = m.color1.yw * m.over1.yz;
    r0.x = t80.x;
    r0i.y = bitcast<i32>(t80.y);
    // 163: mad r0.xy, r0.xyxx, r0.z, cb2[25].y
    let t81 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) * r0.zz + m.color2.yy;
    r0.x = t81.x;
    r0i.y = bitcast<i32>(t81.y);
    // 164: mov r2.x, cb2[28].w
    r2i.x = bitcast<i32>(m.over1.w);
    // 165: mov r2.y, cb2[29].x
    r2i.y = bitcast<i32>(m.over2.x);
    // 166: add r2.xy, r2.xyxx, r2.xyxx
    let t82 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t82.x);
    r2i.y = bitcast<i32>(t82.y);
    // 167: mad r2.xy, v4.xyxx, r0.xyxx, r2.xyxx
    let t83 = v4.xy * vec2<f32>(r0.x, bitcast<f32>(r0i.y)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t83.x);
    r2i.y = bitcast<i32>(t83.y);
    // 168: add r2.xy, r2.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t84 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(-1.0, -1.0);
    r2i.x = bitcast<i32>(t84.x);
    r2i.y = bitcast<i32>(t84.y);
    // 169: mad r0.xy, r0.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r2.xyxx
    let t85 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r0.x = t85.x;
    r0i.y = bitcast<i32>(t85.y);
    // 170: add r0.z, cb2[22].z, l(-5.00000000e-01)
    r0.z = m.ext[22].z + -0.5;
    // 171: mul r0.z, r0.z, l(6.28318548e+00)
    r0.z = r0.z * 6.2831855;
    // 172: sincos r2.x, r3.x, r0.z
    let sc172_sin = sin(r0.z);
    let sc172_cos = cos(r0.z);
    let t86 = sc172_sin;
    r2i.x = bitcast<i32>(t86);
    let t87 = sc172_cos;
    r3i.x = bitcast<i32>(t87);
    // 173: mov r4.z, r2.x
    r4i.z = r2i.x;
    // 174: mov r4.y, r3.x
    r4i.y = r3i.x;
    // 175: mov r4.x, -r2.x
    let t88 = (-bitcast<f32>(r2i.x));
    r4i.x = bitcast<i32>(t88);
    // 176: dp2 r2.y, r0.xyxx, r4.xyxx
    let t89 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r2i.y = bitcast<i32>(t89);
    // 177: dp2 r2.x, r0.xyxx, r4.yzyy
    let t90 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2i.x = bitcast<i32>(t90);
    // 178: add r0.xy, r2.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t91 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(0.5, 0.5);
    r0.x = t91.x;
    r0i.y = bitcast<i32>(t91.y);
    // 179: mov_sat r2.xy, r0.xyxx
    let t92 = saturate(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r2i.x = bitcast<i32>(t92.x);
    r2i.y = bitcast<i32>(t92.y);
    // 180: frc r2.xy, r2.xyxx
    let t93 = fract(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    r2i.x = bitcast<i32>(t93.x);
    r2i.y = bitcast<i32>(t93.y);
    // 181: add r2.xy, -r0.xyxx, r2.xyxx
    let t94 = (-vec2<f32>(r0.x, bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t94.x);
    r2i.y = bitcast<i32>(t94.y);
    // 182: mad r0.xy, cb2[29].z, r2.xyxx, r0.xyxx
    let t95 = m.over2.zz * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t95.x;
    r0i.y = bitcast<i32>(t95.y);
    // 183: sample_indexable(texture2d) r3.xyzw, r0.xyxx, t3.xyzw, s4
    let t96 = vec4<f32>(0.0).xyzw;
    r3i.x = bitcast<i32>(t96.x);
    r3i.y = bitcast<i32>(t96.y);
    r3i.z = bitcast<i32>(t96.z);
    r3.w = t96.w;
    // 184: round_pi r0.xy, r0.xyxx
    let t97 = ceil(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r0.x = t97.x;
    r0i.y = bitcast<i32>(t97.y);
    // 185: min r0.x, r0.y, r0.x
    r0.x = min(bitcast<f32>(r0i.y), r0.x);
    // 186: add r0.x, r0.x, l(-1.00000000e+00)
    r0.x = r0.x + -1.0;
    // 187: mad r0.x, cb2[29].z, r0.x, l(1.00000000e+00)
    r0.x = m.over2.z * r0.x + 1.0;
    // 188: mul r0.x, r0.x, r3.w
    r0.x = r0.x * r3.w;
    // 189: mul r0.x, r0.w, r0.x
    r0.x = bitcast<f32>(r0i.w) * r0.x;
    // 190: ge r0.y, r3.y, r3.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r3i.y) >= bitcast<f32>(r3i.z));
    // 191: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 192: add r0.zw, -r3.zzzy, r3.yyyz
    let t98 = (-vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r0.z = t98.x;
    r0i.w = bitcast<i32>(t98.y);
    // 193: mad r4.xy, r0.y, r0.zwzz, r3.zyzz
    let t99 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(r0.z, bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r4i.x = bitcast<i32>(t99.x);
    r4i.y = bitcast<i32>(t99.y);
    // 194: ge r0.y, r3.x, r4.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r4i.x));
    // 195: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 196: mov r4.z, r3.x
    r4i.z = r3i.x;
    // 197: add r2.xyw, -r4.xyxz, r4.zyzx
    let t100 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r2i.x = bitcast<i32>(t100.x);
    r2i.y = bitcast<i32>(t100.y);
    r2i.w = bitcast<i32>(t100.z);
    // 198: mad r0.yzw, r0.y, r2.xxyw, r4.xxyz
    let t101 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.y = bitcast<i32>(t101.x);
    r0.z = t101.y;
    r0i.w = bitcast<i32>(t101.z);
    // 199: min r0.z, r0.z, r0.w
    r0.z = min(r0.z, bitcast<f32>(r0i.w));
    // 200: add r0.z, -r0.z, r0.y
    r0.z = (-r0.z) + bitcast<f32>(r0i.y);
    // 201: add r0.y, r0.y, l(1.00000001e-10)
    let t102 = bitcast<f32>(r0i.y) + 1.0e-10;
    r0i.y = bitcast<i32>(t102);
    // 202: div r0.y, r0.z, r0.y
    let t103 = r0.z / bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t103);
    // 203: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t104 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t104);
    // 204: mul r0.y, r0.y, cb2[4].w
    let t105 = bitcast<f32>(r0i.y) * m.ext[4].w;
    r0i.y = bitcast<i32>(t105);
    // 205: mul r0.y, r0.x, r0.y
    let t106 = r0.x * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t106);
    // 206: mul r0.x, r0.x, cb2[4].w
    r0.x = r0.x * m.ext[4].w;
    // 207: mad r2.xyw, cb2[4].xyxz, r3.xyxz, -cb2[5].xyxz
    let t107 = m.ext[4].xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[5].xyz);
    r2i.x = bitcast<i32>(t107.x);
    r2i.y = bitcast<i32>(t107.y);
    r2i.w = bitcast<i32>(t107.z);
    // 208: mad r0.xzw, r0.x, r2.xxyw, cb2[5].xxyz
    let t108 = r0.xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)) + m.ext[5].xyz;
    r0.x = t108.x;
    r0.z = t108.y;
    r0i.w = bitcast<i32>(t108.z);
    // 209: add r2.xyw, -r0.xzxw, r3.xyxz
    let t109 = (-vec3<f32>(r0.x, r0.z, bitcast<f32>(r0i.w))) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r2i.x = bitcast<i32>(t109.x);
    r2i.y = bitcast<i32>(t109.y);
    r2i.w = bitcast<i32>(t109.z);
    // 210: mad r0.xyz, r0.y, r2.xywx, r0.xzwx
    let t110 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)) + vec3<f32>(r0.x, r0.z, bitcast<f32>(r0i.w));
    r0.x = t110.x;
    r0i.y = bitcast<i32>(t110.y);
    r0.z = t110.z;
    // 211: add r0.xyz, -r1.xyzx, r0.xyzx
    let t111 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z)) + vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z);
    r0.x = t111.x;
    r0i.y = bitcast<i32>(t111.y);
    r0.z = t111.z;
    // 212: add r0.w, -r1.w, cb2[5].w
    let t112 = (-bitcast<f32>(r1i.w)) + m.ext[5].w;
    r0i.w = bitcast<i32>(t112);
    // 213: mad r0.xyzw, r2.z, r0.xyzw, r1.xyzw
    let t113 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(r0.x, bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) + vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z, bitcast<f32>(r1i.w));
    r0.x = t113.x;
    r0i.y = bitcast<i32>(t113.y);
    r0.z = t113.z;
    r0i.w = bitcast<i32>(t113.w);
    // 214: add r1.xyz, cb0[20].xyzx, -cb1[3].xyzx
    let t114 = vec4<f32>(g.eye.xyz, 0.0).xyz + (-ac_object_to_world(3).xyz);
    r1i.x = bitcast<i32>(t114.x);
    r1i.y = bitcast<i32>(t114.y);
    r1.z = t114.z;
    // 215: dp3 r1.x, r1.xyzx, r1.xyzx
    let t115 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    r1i.x = bitcast<i32>(t115);
    // 216: sqrt r1.x, r1.x
    let t116 = sqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t116);
    // 217: mad r1.x, r1.x, l(-6.66666701e-02), l(1.00000000e+00)
    let t117 = bitcast<f32>(r1i.x) * -0.06666667 + 1.0;
    r1i.x = bitcast<i32>(t117);
    // 218: max r1.x, r1.x, l(0.00000000e+00)
    let t118 = max(bitcast<f32>(r1i.x), 0.0);
    r1i.x = bitcast<i32>(t118);
    // 219: mad r1.yz, v4.xxyx, cb2[15].xxyx, cb2[15].zzwz
    let t119 = v4.xy * m.ext[15].xy + m.ext[15].zw;
    r1i.y = bitcast<i32>(t119.x);
    r1.z = t119.y;
    // 220: sample_indexable(texture2d) r1.yz, r1.yzyy, t10.yxzw, s0
    let t120 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r1i.y), r1.z), vec4<f32>(0.0)).xz;
    r1i.y = bitcast<i32>(t120.x);
    r1.z = t120.y;
    // 221: add r1.z, -r1.z, l(1.00000000e+00)
    r1.z = (-r1.z) + 1.0;
    // 222: mul r1.y, r1.y, cb2[2].w
    let t121 = bitcast<f32>(r1i.y) * m.ext[2].w;
    r1i.y = bitcast<i32>(t121);
    // 223: mul r1.w, r1.z, cb2[23].z
    let t122 = r1.z * m.ext[23].z;
    r1i.w = bitcast<i32>(t122);
    // 224: sqrt r1.w, r1.w
    let t123 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t123);
    // 225: add_sat r1.w, r1.w, cb2[19].z
    let t124 = saturate(bitcast<f32>(r1i.w) + m.ext[19].z);
    r1i.w = bitcast<i32>(t124);
    // 226: mul r1.x, r1.w, r1.x
    let t125 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t125);
    // 227: mad r2.xy, r1.x, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v4.xyxx
    let t126 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec2<f32>(0.001, 0.001) + v4.xy;
    r2i.x = bitcast<i32>(t126.x);
    r2i.y = bitcast<i32>(t126.y);
    // 228: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s5, cb2[22].w
    let t127 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t127);
    // 229: mul r2.x, r1.x, l(1.00000005e-03)
    let t128 = bitcast<f32>(r1i.x) * 0.001;
    r2i.x = bitcast<i32>(t128);
    // 230: mov r2.zw, -r2.x
    let t129 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)));
    r2i.z = bitcast<i32>(t129.x);
    r2i.w = bitcast<i32>(t129.y);
    // 231: mov r2.y, l(0)
    r2i.y = 0i;
    // 232: add r3.xyzw, r2.xzwy, v4.xyxy
    let t130 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + v4.xyxy;
    r3i.x = bitcast<i32>(t130.x);
    r3i.y = bitcast<i32>(t130.y);
    r3i.z = bitcast<i32>(t130.z);
    r3.w = t130.w;
    // 233: sample_b_indexable(texture2d) r2.z, r3.xyxx, t4.xywz, s5, cb2[22].w
    let t131 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.z = bitcast<i32>(t131);
    // 234: sample_b_indexable(texture2d) r2.w, r3.zwzz, t4.xyzw, s5, cb2[22].w
    let t132 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.z), r3.w), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.w = bitcast<i32>(t132);
    // 235: max r1.w, r1.w, r2.z
    let t133 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t133);
    // 236: add r3.xyzw, r2.xyyx, v4.xyxy
    let t134 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + v4.xyxy;
    r3i.x = bitcast<i32>(t134.x);
    r3i.y = bitcast<i32>(t134.y);
    r3i.z = bitcast<i32>(t134.z);
    r3.w = t134.w;
    // 237: mad r4.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v4.xyxy
    let t135 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v4.xyxy;
    r4i.x = bitcast<i32>(t135.x);
    r4i.y = bitcast<i32>(t135.y);
    r4i.z = bitcast<i32>(t135.z);
    r4.w = t135.w;
    // 238: sample_b_indexable(texture2d) r2.x, r3.xyxx, t4.wxyz, s5, cb2[22].w
    let t136 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.x = bitcast<i32>(t136);
    // 239: sample_b_indexable(texture2d) r2.y, r3.zwzz, t4.xwyz, s5, cb2[22].w
    let t137 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.z), r3.w), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.y = bitcast<i32>(t137);
    // 240: max r2.x, r2.y, r2.x
    let t138 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t138);
    // 241: max r1.w, r1.w, r2.x
    let t139 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t139);
    // 242: mad r2.xy, -r1.x, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v4.xyxx
    let t140 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x))) * vec2<f32>(0.001, 0.001) + v4.xy;
    r2i.x = bitcast<i32>(t140.x);
    r2i.y = bitcast<i32>(t140.y);
    // 243: add r1.x, r1.x, r1.x
    let t141 = bitcast<f32>(r1i.x) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t141);
    // 244: min r1.x, r1.x, l(1.00000000e+00)
    let t142 = min(bitcast<f32>(r1i.x), 1.0);
    r1i.x = bitcast<i32>(t142);
    // 245: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s5, cb2[22].w
    let t143 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.x = bitcast<i32>(t143);
    // 246: sample_b_indexable(texture2d) r2.y, r4.zwzz, t4.xwyz, s5, cb2[22].w
    let t144 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.y = bitcast<i32>(t144);
    // 247: sample_b_indexable(texture2d) r2.z, r4.xyxx, t4.xywz, s5, cb2[22].w
    let t145 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.z = bitcast<i32>(t145);
    // 248: max r2.xz, r2.xxzx, r2.yywy
    let t146 = max(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)), vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)));
    r2i.x = bitcast<i32>(t146.x);
    r2i.z = bitcast<i32>(t146.y);
    // 249: max r2.x, r2.x, r2.z
    let t147 = max(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t147);
    // 250: max r1.w, r1.w, r2.x
    let t148 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t148);
    // 251: sample_l_indexable(texture2d) r2.x, v4.xyxx, t4.wxyz, s5, cb2[22].w
    let t149 = ac_sample_level(main_tex, 0u, v4.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r2i.x = bitcast<i32>(t149);
    // 252: max r1.w, r1.w, r2.x
    let t150 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t150);
    // 253: add r1.w, r1.w, l(-3.00000012e-01)
    let t151 = bitcast<f32>(r1i.w) + -0.3;
    r1i.w = bitcast<i32>(t151);
    // 254: mul_sat r1.w, r1.w, l(2.50000000e+00)
    let t152 = saturate(bitcast<f32>(r1i.w) * 2.5);
    r1i.w = bitcast<i32>(t152);
    // 255: add r1.w, -r2.x, r1.w
    let t153 = (-bitcast<f32>(r2i.x)) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t153);
    // 256: mad r1.x, r1.x, r1.w, r2.x
    let t154 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.w) + bitcast<f32>(r2i.x);
    r1i.x = bitcast<i32>(t154);
    // 257: mad r2.xy, v4.xyxx, cb2[1].xyxx, cb2[1].zwzz
    let t155 = v4.xy * m.ext[1].xy + m.ext[1].zw;
    r2i.x = bitcast<i32>(t155.x);
    r2i.y = bitcast<i32>(t155.y);
    // 258: sample_b_indexable(texture2d) r2.xyzw, r2.xyxx, t4.xyzw, s5, cb2[22].w
    let t156 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].w).xyzw;
    r2i.x = bitcast<i32>(t156.x);
    r2i.y = bitcast<i32>(t156.y);
    r2i.z = bitcast<i32>(t156.z);
    r2i.w = bitcast<i32>(t156.w);
    // 259: mad r1.x, -r0.w, r2.w, r1.x
    let t157 = (-bitcast<f32>(r0i.w)) * bitcast<f32>(r2i.w) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t157);
    // 260: mul r0.xyzw, r0.xyzw, r2.xyzw
    let t158 = vec4<f32>(r0.x, bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) * vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r0.x = t158.x;
    r0i.y = bitcast<i32>(t158.y);
    r0.z = t158.z;
    r0i.w = bitcast<i32>(t158.w);
    // 261: mad r0.w, cb2[19].y, r1.x, r0.w
    let t159 = m.ext[19].y * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t159);
    // 262: mul_sat r1.x, r0.w, l(1.00001001e+00)
    let t160 = saturate(bitcast<f32>(r0i.w) * 1.00001);
    r1i.x = bitcast<i32>(t160);
    // 263: mov r2.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t161 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r2i.x = t161.x;
    r2i.z = t161.y;
    // 264: mov r2.y, cb0[21].x
    r2i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 265: mul r2.xyz, r2.xyzx, v1.xywx
    let t162 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * v1.xyw;
    r2i.x = bitcast<i32>(t162.x);
    r2i.y = bitcast<i32>(t162.y);
    r2i.z = bitcast<i32>(t162.z);
    // 266: mul r2.w, r2.y, l(5.00000000e-01)
    let t163 = bitcast<f32>(r2i.y) * 0.5;
    r2i.w = bitcast<i32>(t163);
    // 267: add r2.xy, r2.z, r2.xwxx
    let t164 = vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t164.x);
    r2i.y = bitcast<i32>(t164.y);
    // 268: div r2.xy, r2.xyxx, v1.w
    let t165 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) / v1.ww;
    r2i.x = bitcast<i32>(t165.x);
    r2i.y = bitcast<i32>(t165.y);
    // 269: mad r1.w, -r2.y, cb0[22].y, cb0[22].y
    let t166 = (-bitcast<f32>(r2i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.w = bitcast<i32>(t166);
    // 270: mul r2.xy, r2.xyxx, cb0[22].xyxx
    let t167 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r2i.x = bitcast<i32>(t167.x);
    r2i.y = bitcast<i32>(t167.y);
    // 271: lt r2.z, cb0[21].x, l(0.00000000e+00)
    r2i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 272: movc r1.w, r2.z, r1.w, r2.y
    r1i.w = select(r2i.y, r1i.w, (r2i.z != i32(0i)));
    // 273: mul r2.x, r2.x, l(2.50000000e-01)
    let t168 = bitcast<f32>(r2i.x) * 0.25;
    r2i.x = bitcast<i32>(t168);
    // 274: mul r1.w, r1.w, l(2.50000000e-01)
    let t169 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t169);
    // 275: ge r2.y, r1.w, -r1.w
    r2i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.w) >= (-bitcast<f32>(r1i.w)));
    // 276: frc r1.w, |r1.w|
    let t170 = fract(abs(bitcast<f32>(r1i.w)));
    r1i.w = bitcast<i32>(t170);
    // 277: movc r1.w, r2.y, r1.w, -r1.w
    let t171 = select((-bitcast<f32>(r1i.w)), bitcast<f32>(r1i.w), (r2i.y != i32(0i)));
    r1i.w = bitcast<i32>(t171);
    // 278: mul r1.w, r1.w, l(4.00000000e+00)
    let t172 = bitcast<f32>(r1i.w) * 4.0;
    r1i.w = bitcast<i32>(t172);
    // 279: ftoi r1.w, r1.w
    r1i.w = i32(bitcast<f32>(r1i.w));
    // 280: ishl r1.w, r1.w, l(2)
    r1i.w = r1i.w << (bitcast<u32>(2i) & u32(31u));
    // 281: ge r2.y, r2.x, -r2.x
    r2i.y = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= (-bitcast<f32>(r2i.x)));
    // 282: frc r2.x, |r2.x|
    let t173 = fract(abs(bitcast<f32>(r2i.x)));
    r2i.x = bitcast<i32>(t173);
    // 283: movc r2.x, r2.y, r2.x, -r2.x
    let t174 = select((-bitcast<f32>(r2i.x)), bitcast<f32>(r2i.x), (r2i.y != i32(0i)));
    r2i.x = bitcast<i32>(t174);
    // 284: mul r2.x, r2.x, l(4.00000000e+00)
    let t175 = bitcast<f32>(r2i.x) * 4.0;
    r2i.x = bitcast<i32>(t175);
    // 285: ftoi r2.x, r2.x
    r2i.x = i32(bitcast<f32>(r2i.x));
    // 286: iadd r1.w, r1.w, r2.x
    r1i.w = r1i.w + r2i.x;
    // 287: mul r1.w, l(6.25000000e-02), icb[r1.w + 0].x
    let t176 = 0.0625 * ac_acs_glow_line_icb[r1i.w + 0].x;
    r1i.w = bitcast<i32>(t176);
    // 288: ge r1.x, r1.x, r1.w
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r1i.w));
    // 289: and r1.x, r1.x, l(1065353216)
    r1i.x = r1i.x & 1065353216i;
    // 290: add r1.x, -r0.w, r1.x
    let t177 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t177);
    // 291: mad r1.x, cb2[20].x, r1.x, r0.w
    let t178 = m.ext[20].x * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.w);
    r1i.x = bitcast<i32>(t178);
    // 292: min r0.w, r0.w, r1.x
    let t179 = min(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t179);
    // 293: mul r0.w, r0.w, cb2[20].y
    let t180 = bitcast<f32>(r0i.w) * m.ext[20].y;
    r0i.w = bitcast<i32>(t180);
    // 294: mul_sat r1.x, cb2[22].x, l(1.00001001e+00)
    let t181 = saturate(m.ext[22].x * 1.00001);
    r1i.x = bitcast<i32>(t181);
    // 295: ge r1.x, r1.x, r1.w
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r1i.w));
    // 296: and r1.x, r1.x, l(1065353216)
    r1i.x = r1i.x & 1065353216i;
    // 297: min r0.w, r0.w, r1.x
    let t182 = min(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t182);
    // 298: mul r0.w, r0.w, cb2[22].y
    let t183 = bitcast<f32>(r0i.w) * m.ext[22].y;
    r0i.w = bitcast<i32>(t183);
    // 299: mul r1.x, cb2[23].w, cb2[23].z
    let t184 = m.ext[23].w * m.ext[23].z;
    r1i.x = bitcast<i32>(t184);
    // 300: mul r1.x, r1.x, cb2[24].x
    let t185 = bitcast<f32>(r1i.x) * m.color1.x;
    r1i.x = bitcast<i32>(t185);
    // 301: mul r1.x, r1.z, r1.x
    let t186 = r1.z * bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t186);
    // 302: round_pi r1.x, r1.x
    let t187 = ceil(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t187);
    // 303: mul r0.w, r0.w, r1.x
    let t188 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t188);
    // 304: add r1.x, v4.z, -cb0[21].y
    let t189 = v4.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r1i.x = bitcast<i32>(t189);
    // 305: add r1.x, r1.x, l(-5.00000000e+00)
    let t190 = bitcast<f32>(r1i.x) + -5.0;
    r1i.x = bitcast<i32>(t190);
    // 306: mul_sat r1.x, r1.x, l(1.00000001e-01)
    let t191 = saturate(bitcast<f32>(r1i.x) * 0.1);
    r1i.x = bitcast<i32>(t191);
    // 307: add r1.x, -r1.x, l(1.00000000e+00)
    let t192 = (-bitcast<f32>(r1i.x)) + 1.0;
    r1i.x = bitcast<i32>(t192);
    // 308: min o0.w, r0.w, r1.x
    let t193 = min(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    o0.w = t193;
    // 309: mul r1.xzw, r0.xxyz, l(9.49999988e-01, 0.00000000e+00, 9.49999988e-01, 9.49999988e-01)
    let t194 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) * vec3<f32>(0.95, 0.95, 0.95);
    r1i.x = bitcast<i32>(t194.x);
    r1.z = t194.y;
    r1i.w = bitcast<i32>(t194.z);
    // 310: mad r2.xy, v4.xyxx, cb2[11].xyxx, cb2[11].zwzz
    let t195 = v4.xy * m.ext[11].xy + m.ext[11].zw;
    r2i.x = bitcast<i32>(t195.x);
    r2i.y = bitcast<i32>(t195.y);
    // 311: sample_indexable(texture2d) r2.xyz, r2.xyxx, t5.xywz, s7
    let t196 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r2i.x = bitcast<i32>(t196.x);
    r2i.y = bitcast<i32>(t196.y);
    r2i.z = bitcast<i32>(t196.z);
    // 312: mul r2.x, r2.x, r2.z
    let t197 = bitcast<f32>(r2i.x) * bitcast<f32>(r2i.z);
    r2i.x = bitcast<i32>(t197);
    // 313: mad r2.xy, r2.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t198 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r2i.x = bitcast<i32>(t198.x);
    r2i.y = bitcast<i32>(t198.y);
    // 314: dp2 r0.w, r2.xyxx, r2.xyxx
    let t199 = dot(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    r0i.w = bitcast<i32>(t199);
    // 315: mul r2.xy, r2.xyxx, cb2[29].w
    let t200 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * m.over2.ww;
    r2i.x = bitcast<i32>(t200.x);
    r2i.y = bitcast<i32>(t200.y);
    // 316: min r0.w, r0.w, l(1.00000000e+00)
    let t201 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t201);
    // 317: add r0.w, -r0.w, l(1.00000000e+00)
    let t202 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t202);
    // 318: sqrt r0.w, r0.w
    let t203 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t203);
    // 319: max r0.w, r0.w, l(1.00000002e-16)
    let t204 = max(bitcast<f32>(r0i.w), 1.0e-16);
    r0i.w = bitcast<i32>(t204);
    // 320: add r0.w, r0.w, l(-1.00000000e+00)
    let t205 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t205);
    // 321: mov_sat r2.w, cb2[29].w
    let t206 = saturate(m.over2.w);
    r2i.w = bitcast<i32>(t206);
    // 322: mad r2.z, r2.w, r0.w, l(1.00000000e+00)
    let t207 = bitcast<f32>(r2i.w) * bitcast<f32>(r0i.w) + 1.0;
    r2i.z = bitcast<i32>(t207);
    // 323: mov r3.x, v5.x
    r3i.x = bitcast<i32>(v5.x);
    // 324: mov r3.y, v7.x
    r3i.y = bitcast<i32>(v7.x);
    // 325: mov r3.z, v6.x
    r3i.z = bitcast<i32>(v6.x);
    // 326: dp3 r3.x, r3.xyzx, r2.xyzx
    let t208 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r3i.x = bitcast<i32>(t208);
    // 327: mov r4.x, v5.y
    r4i.x = bitcast<i32>(v5.y);
    // 328: mov r4.y, v7.y
    r4i.y = bitcast<i32>(v7.y);
    // 329: mov r4.z, v6.y
    r4i.z = bitcast<i32>(v6.y);
    // 330: dp3 r3.y, r4.xyzx, r2.xyzx
    let t209 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r3i.y = bitcast<i32>(t209);
    // 331: mov r4.x, v5.z
    r4i.x = bitcast<i32>(v5.z);
    // 332: mov r4.y, v7.z
    r4i.y = bitcast<i32>(v7.z);
    // 333: mov r4.z, v6.z
    r4i.z = bitcast<i32>(v6.z);
    // 334: dp3 r3.z, r4.xyzx, r2.xyzx
    let t210 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r3i.z = bitcast<i32>(t210);
    // 335: dp3 r0.w, r3.xyzx, r3.xyzx
    let t211 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.w = bitcast<i32>(t211);
    // 336: rsq r0.w, r0.w
    let t212 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t212);
    // 337: mul r2.xyz, r0.w, r3.xyzx
    let t213 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r2i.x = bitcast<i32>(t213.x);
    r2i.y = bitcast<i32>(t213.y);
    r2i.z = bitcast<i32>(t213.z);
    // 338: mul r2.yw, r2.y, cb0[65].xxxy
    let t214 = vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * ac_view_col(1).xy;
    r2i.y = bitcast<i32>(t214.x);
    r2i.w = bitcast<i32>(t214.y);
    // 339: mad r2.xy, cb0[64].xyxx, r2.x, r2.ywyy
    let t215 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) + vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t215.x);
    r2i.y = bitcast<i32>(t215.y);
    // 340: mad r2.xy, cb0[66].xyxx, r2.z, r2.xyxx
    let t216 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t216.x);
    r2i.y = bitcast<i32>(t216.y);
    // 341: mad r2.xy, r2.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t217 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r2i.x = bitcast<i32>(t217.x);
    r2i.y = bitcast<i32>(t217.y);
    // 342: sample_indexable(texture2d) r3.xyzw, r2.xyxx, t6.xyzw, s9
    let t218 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r3i.x = bitcast<i32>(t218.x);
    r3i.y = bitcast<i32>(t218.y);
    r3i.z = bitcast<i32>(t218.z);
    r3.w = t218.w;
    // 343: mad r4.xyz, r3.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r1.xzwx
    let t219 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w));
    r4i.x = bitcast<i32>(t219.x);
    r4i.y = bitcast<i32>(t219.y);
    r4i.z = bitcast<i32>(t219.z);
    // 344: add r4.xyz, r4.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t220 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r4i.x = bitcast<i32>(t220.x);
    r4i.y = bitcast<i32>(t220.y);
    r4i.z = bitcast<i32>(t220.z);
    // 345: add r5.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t221 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r5i.x = bitcast<i32>(t221.x);
    r5i.y = bitcast<i32>(t221.y);
    r5i.z = bitcast<i32>(t221.z);
    // 346: mad r5.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r1.xzwx
    let t222 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w));
    r5i.x = bitcast<i32>(t222.x);
    r5i.y = bitcast<i32>(t222.y);
    r5i.z = bitcast<i32>(t222.z);
    // 347: lt r3.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r3.xyzx
    let t223 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r3i.x = t223.x;
    r3i.y = t223.y;
    r3i.z = t223.z;
    // 348: movc r3.xyz, r3.xyzx, r4.xyzx, r5.xyzx
    let t224 = select(r5i.xyz, r4i.xyz, (r3i.xyz != vec3<i32>(0i)));
    r3i.x = t224.x;
    r3i.y = t224.y;
    r3i.z = t224.z;
    // 349: mad r3.xyz, -r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r3.xyzx
    let t225 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t225.x);
    r3i.y = bitcast<i32>(t225.y);
    r3i.z = bitcast<i32>(t225.z);
    // 350: sample_indexable(texture2d) r4.xyz, v4.xyxx, t7.xyzw, s10
    let t226 = ac_sample(over4_tex, 8u, v4.xy, vec4<f32>(1.0)).xyz;
    r4i.x = bitcast<i32>(t226.x);
    r4i.y = bitcast<i32>(t226.y);
    r4i.z = bitcast<i32>(t226.z);
    // 351: mul r0.w, r4.x, cb2[20].z
    let t227 = bitcast<f32>(r4i.x) * m.ext[20].z;
    r0i.w = bitcast<i32>(t227);
    // 352: mul r2.zw, r4.yyyz, cb2[17].yyyz
    let t228 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * m.ext[17].yz;
    r2i.z = bitcast<i32>(t228.x);
    r2i.w = bitcast<i32>(t228.y);
    // 353: mul_sat r0.w, r3.w, r0.w
    let t229 = saturate(r3.w * bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t229);
    // 354: mad_sat r3.xyz, r0.w, r3.xyzx, r1.xzwx
    let t230 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w)));
    r3i.x = bitcast<i32>(t230.x);
    r3i.y = bitcast<i32>(t230.y);
    r3i.z = bitcast<i32>(t230.z);
    // 355: sample_indexable(texture2d) r4.xyzw, r2.xyxx, t8.xyzw, s8
    let t231 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r4i.x = bitcast<i32>(t231.x);
    r4i.y = bitcast<i32>(t231.y);
    r4i.z = bitcast<i32>(t231.z);
    r4.w = t231.w;
    // 356: sample_indexable(texture2d) r5.xyzw, r2.xyxx, t9.xyzw, s6
    let t232 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r5i.x = bitcast<i32>(t232.x);
    r5i.y = bitcast<i32>(t232.y);
    r5i.z = bitcast<i32>(t232.z);
    r5.w = t232.w;
    // 357: mad r6.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t233 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r6.x = t233.x;
    r6.y = t233.y;
    r6.z = t233.z;
    // 358: add r6.xyz, r6.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t234 = r6.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r6.x = t234.x;
    r6.y = t234.y;
    r6.z = t234.z;
    // 359: add r7.xyz, r4.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t235 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7.x = t235.x;
    r7.y = t235.y;
    r7.z = t235.z;
    // 360: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t236 = r7.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r7.x = t236.x;
    r7.y = t236.y;
    r7.z = t236.z;
    // 361: lt r4.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r4.xyzx
    let t237 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = t237.x;
    r4i.y = t237.y;
    r4i.z = t237.z;
    // 362: mul_sat r0.w, r2.z, r4.w
    let t238 = saturate(bitcast<f32>(r2i.z) * r4.w);
    r0i.w = bitcast<i32>(t238);
    // 363: mul_sat r2.x, r2.w, r5.w
    let t239 = saturate(bitcast<f32>(r2i.w) * r5.w);
    r2i.x = bitcast<i32>(t239);
    // 364: movc r2.yzw, r4.xxyz, r6.xxyz, r7.xxyz
    let t240 = select(vec3<i32>(bitcast<i32>(r7.x), bitcast<i32>(r7.y), bitcast<i32>(r7.z)), vec3<i32>(bitcast<i32>(r6.x), bitcast<i32>(r6.y), bitcast<i32>(r6.z)), (r4i.xyz != vec3<i32>(0i)));
    r2i.y = t240.x;
    r2i.z = t240.y;
    r2i.w = t240.z;
    // 365: add r2.yzw, -r3.xxyz, r2.yyzw
    let t241 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.y = bitcast<i32>(t241.x);
    r2i.z = bitcast<i32>(t241.y);
    r2i.w = bitcast<i32>(t241.z);
    // 366: mad_sat r2.yzw, r0.w, r2.yyzw, r3.xxyz
    let t242 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r2i.y = bitcast<i32>(t242.x);
    r2i.z = bitcast<i32>(t242.y);
    r2i.w = bitcast<i32>(t242.z);
    // 367: mad r3.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.yzwy
    let t243 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r3i.x = bitcast<i32>(t243.x);
    r3i.y = bitcast<i32>(t243.y);
    r3i.z = bitcast<i32>(t243.z);
    // 368: add r3.xyz, r3.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t244 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r3i.x = bitcast<i32>(t244.x);
    r3i.y = bitcast<i32>(t244.y);
    r3i.z = bitcast<i32>(t244.z);
    // 369: add r4.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t245 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r4i.x = bitcast<i32>(t245.x);
    r4i.y = bitcast<i32>(t245.y);
    r4i.z = bitcast<i32>(t245.z);
    // 370: lt r5.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t246 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = t246.x;
    r5i.y = t246.y;
    r5i.z = t246.z;
    // 371: mad r4.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.yzwy
    let t247 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r4i.x = bitcast<i32>(t247.x);
    r4i.y = bitcast<i32>(t247.y);
    r4i.z = bitcast<i32>(t247.z);
    // 372: movc r3.xyz, r5.xyzx, r3.xyzx, r4.xyzx
    let t248 = select(r4i.xyz, r3i.xyz, (r5i.xyz != vec3<i32>(0i)));
    r3i.x = t248.x;
    r3i.y = t248.y;
    r3i.z = t248.z;
    // 373: add r3.xyz, -r2.yzwy, r3.xyzx
    let t249 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t249.x);
    r3i.y = bitcast<i32>(t249.y);
    r3i.z = bitcast<i32>(t249.z);
    // 374: mad_sat r2.xyz, r2.x, r3.xyzx, r2.yzwy
    let t250 = saturate(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.x = bitcast<i32>(t250.x);
    r2i.y = bitcast<i32>(t250.y);
    r2i.z = bitcast<i32>(t250.z);
    // 375: mad r0.xyz, -r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r2.xyzx
    let t251 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t251.x;
    r0i.y = bitcast<i32>(t251.y);
    r0.z = t251.z;
    // 376: mad r0.xyz, cb2[17].w, r0.xyzx, r1.xzwx
    let t252 = m.ext[17].www * vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w));
    r0.x = t252.x;
    r0i.y = bitcast<i32>(t252.y);
    r0.z = t252.z;
    // 377: add r1.xzw, -r0.xxyz, cb2[2].xxyz
    let t253 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) + m.ext[2].xyz;
    r1i.x = bitcast<i32>(t253.x);
    r1.z = t253.y;
    r1i.w = bitcast<i32>(t253.z);
    // 378: mad r0.xyz, r1.y, r1.xzwx, r0.xyzx
    let t254 = vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w)) + vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z);
    r0.x = t254.x;
    r0i.y = bitcast<i32>(t254.y);
    r0.z = t254.z;
    // 379: add r1.xyz, -r0.xyzx, cb2[16].xyzx
    let t255 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) + m.ext[16].xyz;
    r1i.x = bitcast<i32>(t255.x);
    r1i.y = bitcast<i32>(t255.y);
    r1.z = t255.z;
    // 380: mad r0.w, cb2[19].x, l(8.00000012e-01), l(2.00000003e-01)
    let t256 = m.ext[19].x * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t256);
    // 381: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t257 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z);
    r0.x = t257.x;
    r0i.y = bitcast<i32>(t257.y);
    r0.z = t257.z;
    // 382: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t258 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t258.x;
    r0i.y = bitcast<i32>(t258.y);
    r0.z = t258.z;
    // 383: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t259 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z), vec3<f32>(0.95, 0.95, 0.95));
    r0.x = t259.x;
    r0i.y = bitcast<i32>(t259.y);
    r0.z = t259.z;
    // 384: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t260 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1i.x = bitcast<i32>(t260.x);
    r1i.y = bitcast<i32>(t260.y);
    r1.z = t260.z;
    // 385: mul r2.xyz, r0.xyzx, r1.xyzx
    let t261 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z);
    r2i.x = bitcast<i32>(t261.x);
    r2i.y = bitcast<i32>(t261.y);
    r2i.z = bitcast<i32>(t261.z);
    // 386: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t262 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec4<f32>(0.0).xyz;
    r0.x = t262.x;
    r0i.y = bitcast<i32>(t262.y);
    r0.z = t262.z;
    // 387: mov_sat r0.w, cb0[58].x
    let t263 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t263);
    // 388: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t264 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t264.x;
    o0.y = t264.y;
    o0.z = t264.z;
    // 389: ret
    return o0;
}

// AC/acs, pass ShadowCaster, pixel program.
const ac_acs_glow_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_glow_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.uv0, i.uv1);
    let v3 = vec4<f32>(i.tangent, 0.0);
    let v4 = vec4<f32>(i.normal, 0.0);
    let v5 = vec4<f32>(i.bitangent, 0.0);
    var o0 = vec4<f32>(0.0);
    var r0 = vec4<f32>(0.0);
    var r0i = vec4<i32>(0i);
    var r1 = vec4<f32>(0.0);
    var r1i = vec4<i32>(0i);
    var r2 = vec4<f32>(0.0);
    var r2i = vec4<i32>(0i);
    // 34: mad r0.xy, v2.xyxx, cb2[15].xyxx, cb2[15].zwzz
    let t1 = v2.xy * m.ext[15].xy + m.ext[15].zw;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    // 35: sample_indexable(texture2d) r0.x, r0.xyxx, t2.zxyw, s2
    let t2 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).z;
    r0i.x = bitcast<i32>(t2);
    // 36: add r0.x, -r0.x, l(1.00000000e+00)
    let t3 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t3);
    // 37: mul r0.x, r0.x, cb2[23].z
    let t4 = bitcast<f32>(r0i.x) * m.ext[23].z;
    r0i.x = bitcast<i32>(t4);
    // 38: sqrt r0.x, r0.x
    let t5 = sqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t5);
    // 39: add_sat r0.x, r0.x, cb2[19].z
    let t6 = saturate(bitcast<f32>(r0i.x) + m.ext[19].z);
    r0i.x = bitcast<i32>(t6);
    // 40: add r0.yzw, cb0[20].xxyz, -cb1[3].xxyz
    let t7 = vec4<f32>(g.eye.xyz, 0.0).xyz + (-ac_object_to_world(3).xyz);
    r0i.y = bitcast<i32>(t7.x);
    r0i.z = bitcast<i32>(t7.y);
    r0i.w = bitcast<i32>(t7.z);
    // 41: dp3 r0.y, r0.yzwy, r0.yzwy
    let t8 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.y = bitcast<i32>(t8);
    // 42: sqrt r0.y, r0.y
    let t9 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t9);
    // 43: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t10 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t10);
    // 44: max r0.y, r0.y, l(0.00000000e+00)
    let t11 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t11);
    // 45: mul r0.x, r0.x, r0.y
    let t12 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t12);
    // 46: mad r0.yz, r0.x, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), v2.xxyx
    let t13 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec2<f32>(0.001, 0.001) + v2.xy;
    r0i.y = bitcast<i32>(t13.x);
    r0i.z = bitcast<i32>(t13.y);
    // 47: sample_b_indexable(texture2d) r0.y, r0.yzyy, t1.xwyz, s1, cb2[22].w
    let t14 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(1.0), m.ext[22].w).w;
    r0i.y = bitcast<i32>(t14);
    // 48: mul r1.x, r0.x, l(1.00000005e-03)
    let t15 = bitcast<f32>(r0i.x) * 0.001;
    r1i.x = bitcast<i32>(t15);
    // 49: mov r1.zw, -r1.x
    let t16 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r1i.z = bitcast<i32>(t16.x);
    r1i.w = bitcast<i32>(t16.y);
    // 50: mov r1.y, l(0)
    r1i.y = 0i;
    // 51: add r2.xyzw, r1.xzwy, v2.xyxy
    r2 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.y)) + v2.xyxy;
    // 52: sample_b_indexable(texture2d) r0.z, r2.xyxx, t1.xywz, s1, cb2[22].w
    let t17 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t17);
    // 53: sample_b_indexable(texture2d) r0.w, r2.zwzz, t1.xyzw, s1, cb2[22].w
    let t18 = ac_sample_bias(main_tex, 0u, r2.zw, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.w = bitcast<i32>(t18);
    // 54: max r0.y, r0.z, r0.y
    let t19 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t19);
    // 55: add r2.xyzw, r1.xyyx, v2.xyxy
    r2 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.x)) + v2.xyxy;
    // 56: mad r1.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v2.xyxy
    let t20 = vec4<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v2.xyxy;
    r1i.x = bitcast<i32>(t20.x);
    r1i.y = bitcast<i32>(t20.y);
    r1i.z = bitcast<i32>(t20.z);
    r1i.w = bitcast<i32>(t20.w);
    // 57: sample_b_indexable(texture2d) r0.z, r2.xyxx, t1.xywz, s1, cb2[22].w
    let t21 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t21);
    // 58: sample_b_indexable(texture2d) r2.x, r2.zwzz, t1.wxyz, s1, cb2[22].w
    r2.x = ac_sample_bias(main_tex, 0u, r2.zw, vec4<f32>(1.0), m.ext[22].w).w;
    // 59: max r0.z, r0.z, r2.x
    let t22 = max(bitcast<f32>(r0i.z), r2.x);
    r0i.z = bitcast<i32>(t22);
    // 60: max r0.y, r0.y, r0.z
    let t23 = max(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t23);
    // 61: mad r2.xy, -r0.x, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v2.xyxx
    let t24 = (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x))) * vec2<f32>(0.001, 0.001) + v2.xy;
    r2.x = t24.x;
    r2.y = t24.y;
    // 62: add r0.x, r0.x, r0.x
    let t25 = bitcast<f32>(r0i.x) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t25);
    // 63: min r0.x, r0.x, l(1.00000000e+00)
    let t26 = min(bitcast<f32>(r0i.x), 1.0);
    r0i.x = bitcast<i32>(t26);
    // 64: sample_b_indexable(texture2d) r0.z, r2.xyxx, t1.xywz, s1, cb2[22].w
    let t27 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t27);
    // 65: sample_b_indexable(texture2d) r1.z, r1.zwzz, t1.xywz, s1, cb2[22].w
    let t28 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.z = bitcast<i32>(t28);
    // 66: sample_b_indexable(texture2d) r1.x, r1.xyxx, t1.wxyz, s1, cb2[22].w
    let t29 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.x = bitcast<i32>(t29);
    // 67: max r0.w, r0.w, r1.x
    let t30 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t30);
    // 68: max r0.z, r0.z, r1.z
    let t31 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.z));
    r0i.z = bitcast<i32>(t31);
    // 69: max r0.z, r0.z, r0.w
    let t32 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t32);
    // 70: max r0.y, r0.z, r0.y
    let t33 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t33);
    // 71: sample_l_indexable(texture2d) r0.z, v2.xyxx, t1.xywz, s1, cb2[22].w
    let t34 = ac_sample_level(main_tex, 0u, v2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t34);
    // 72: max r0.y, r0.z, r0.y
    let t35 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t35);
    // 73: add r0.y, r0.y, l(-3.00000012e-01)
    let t36 = bitcast<f32>(r0i.y) + -0.3;
    r0i.y = bitcast<i32>(t36);
    // 74: mul_sat r0.y, r0.y, l(2.50000000e+00)
    let t37 = saturate(bitcast<f32>(r0i.y) * 2.5);
    r0i.y = bitcast<i32>(t37);
    // 75: add r0.y, -r0.z, r0.y
    let t38 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t38);
    // 76: mad r0.x, r0.x, r0.y, r0.z
    let t39 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t39);
    // 77: add r0.y, cb2[13].w, -cb2[14].w
    let t40 = m.ext[13].w + (-m.ext[14].w);
    r0i.y = bitcast<i32>(t40);
    // 78: mad r0.zw, v2.xxxy, cb2[8].xxxy, cb2[8].zzzw
    let t41 = v2.xy * m.ext[8].xy + m.ext[8].zw;
    r0i.z = bitcast<i32>(t41.x);
    r0i.w = bitcast<i32>(t41.y);
    // 79: sample_indexable(texture2d) r1.xyz, r0.zwzz, t0.xyzw, s0
    let t42 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t42.x);
    r1i.y = bitcast<i32>(t42.y);
    r1i.z = bitcast<i32>(t42.z);
    // 80: mad r0.y, r1.x, r0.y, cb2[14].w
    let t43 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.y) + m.ext[14].w;
    r0i.y = bitcast<i32>(t43);
    // 81: add r0.z, -r0.y, cb2[7].w
    let t44 = (-bitcast<f32>(r0i.y)) + m.ext[7].w;
    r0i.z = bitcast<i32>(t44);
    // 82: mad r0.y, r1.y, r0.z, r0.y
    let t45 = bitcast<f32>(r1i.y) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t45);
    // 83: add r0.z, -r0.y, cb2[5].w
    let t46 = (-bitcast<f32>(r0i.y)) + m.ext[5].w;
    r0i.z = bitcast<i32>(t46);
    // 84: mad r0.y, r1.z, r0.z, r0.y
    let t47 = bitcast<f32>(r1i.z) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t47);
    // 85: mad r0.zw, v2.xxxy, cb2[1].xxxy, cb2[1].zzzw
    let t48 = v2.xy * m.ext[1].xy + m.ext[1].zw;
    r0i.z = bitcast<i32>(t48.x);
    r0i.w = bitcast<i32>(t48.y);
    // 86: sample_b_indexable(texture2d) r0.z, r0.zwzz, t1.xywz, s1, cb2[22].w
    let t49 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t49);
    // 87: mad r0.x, -r0.y, r0.z, r0.x
    let t50 = (-bitcast<f32>(r0i.y)) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t50);
    // 88: mul r0.y, r0.z, r0.y
    let t51 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t51);
    // 89: mad r0.x, cb2[19].y, r0.x, r0.y
    let t52 = m.ext[19].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t52);
    // 90: mul_sat r0.y, r0.x, l(1.00001001e+00)
    let t53 = saturate(bitcast<f32>(r0i.x) * 1.00001);
    r0i.y = bitcast<i32>(t53);
    // 91: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t54 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r1i.x = t54.x;
    r1i.z = t54.y;
    // 92: mov r1.y, cb0[21].x
    r1i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 93: mul r1.xyz, r1.xyzx, v1.xywx
    let t55 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * v1.xyw;
    r1i.x = bitcast<i32>(t55.x);
    r1i.y = bitcast<i32>(t55.y);
    r1i.z = bitcast<i32>(t55.z);
    // 94: mul r1.w, r1.y, l(5.00000000e-01)
    let t56 = bitcast<f32>(r1i.y) * 0.5;
    r1i.w = bitcast<i32>(t56);
    // 95: add r0.zw, r1.z, r1.xxxw
    let t57 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t57.x);
    r0i.w = bitcast<i32>(t57.y);
    // 96: div r0.zw, r0.zzzw, v1.w
    let t58 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) / v1.ww;
    r0i.z = bitcast<i32>(t58.x);
    r0i.w = bitcast<i32>(t58.y);
    // 97: mad r1.x, -r0.w, cb0[22].y, cb0[22].y
    let t59 = (-bitcast<f32>(r0i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.x = bitcast<i32>(t59);
    // 98: mul r0.zw, r0.zzzw, cb0[22].xxxy
    let t60 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.z = bitcast<i32>(t60.x);
    r0i.w = bitcast<i32>(t60.y);
    // 99: lt r1.y, cb0[21].x, l(0.00000000e+00)
    r1i.y = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 100: movc r0.w, r1.y, r1.x, r0.w
    r0i.w = select(r0i.w, r1i.x, (r1i.y != i32(0i)));
    // 101: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.50000000e-01, 2.50000000e-01)
    let t61 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.25, 0.25);
    r0i.z = bitcast<i32>(t61.x);
    r0i.w = bitcast<i32>(t61.y);
    // 102: ge r1.x, r0.w, -r0.w
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= (-bitcast<f32>(r0i.w)));
    // 103: frc r0.w, |r0.w|
    let t62 = fract(abs(bitcast<f32>(r0i.w)));
    r0i.w = bitcast<i32>(t62);
    // 104: movc r0.w, r1.x, r0.w, -r0.w
    let t63 = select((-bitcast<f32>(r0i.w)), bitcast<f32>(r0i.w), (r1i.x != i32(0i)));
    r0i.w = bitcast<i32>(t63);
    // 105: mul r0.w, r0.w, l(4.00000000e+00)
    let t64 = bitcast<f32>(r0i.w) * 4.0;
    r0i.w = bitcast<i32>(t64);
    // 106: ftoi r0.w, r0.w
    r0i.w = i32(bitcast<f32>(r0i.w));
    // 107: ishl r0.w, r0.w, l(2)
    r0i.w = r0i.w << (bitcast<u32>(2i) & u32(31u));
    // 108: ge r1.x, r0.z, -r0.z
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= (-bitcast<f32>(r0i.z)));
    // 109: frc r0.z, |r0.z|
    let t65 = fract(abs(bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t65);
    // 110: movc r0.z, r1.x, r0.z, -r0.z
    let t66 = select((-bitcast<f32>(r0i.z)), bitcast<f32>(r0i.z), (r1i.x != i32(0i)));
    r0i.z = bitcast<i32>(t66);
    // 111: mul r0.z, r0.z, l(4.00000000e+00)
    let t67 = bitcast<f32>(r0i.z) * 4.0;
    r0i.z = bitcast<i32>(t67);
    // 112: ftoi r0.z, r0.z
    r0i.z = i32(bitcast<f32>(r0i.z));
    // 113: iadd r0.z, r0.z, r0.w
    r0i.z = r0i.z + r0i.w;
    // 114: mul r0.z, l(6.25000000e-02), icb[r0.z + 0].x
    let t68 = 0.0625 * ac_acs_glow_cut_icb[r0i.z + 0].x;
    r0i.z = bitcast<i32>(t68);
    // 115: ge r0.y, r0.y, r0.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.z));
    // 116: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 117: add r0.y, -r0.x, r0.y
    let t69 = (-bitcast<f32>(r0i.x)) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t69);
    // 118: mad r0.y, cb2[20].x, r0.y, r0.x
    let t70 = m.ext[20].x * bitcast<f32>(r0i.y) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t70);
    // 119: min r0.x, r0.y, r0.x
    let t71 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t71);
    // 120: mul r0.x, r0.x, cb2[20].y
    let t72 = bitcast<f32>(r0i.x) * m.ext[20].y;
    r0i.x = bitcast<i32>(t72);
    // 121: mul_sat r0.y, cb2[22].x, l(1.00001001e+00)
    let t73 = saturate(m.ext[22].x * 1.00001);
    r0i.y = bitcast<i32>(t73);
    // 122: ge r0.y, r0.y, r0.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.z));
    // 123: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 124: min r0.x, r0.x, r0.y
    let t74 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t74);
    // 125: add r0.y, r0.x, l(-8.99999961e-03)
    let t75 = bitcast<f32>(r0i.x) + -0.009;
    r0i.y = bitcast<i32>(t75);
    // 126: round_pi r0.y, r0.y
    let t76 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t76);
    // 127: min r0.x, r0.y, r0.x
    let t77 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t77);
    // 128: max r0.y, cb2[20].w, l(1.09999999e-02)
    let t78 = max(m.ext[20].w, 0.011);
    r0i.y = bitcast<i32>(t78);
    // 129: min r0.y, r0.y, l(1.00000000e+00)
    let t79 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t79);
    // 130: add r0.x, -r0.y, r0.x
    let t80 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t80);
    // 131: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 132: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 133: mov o0.xyzw, l(0, 0, 0, 0)
    o0 = vec4<f32>(0.0, 0.0, 0.0, 0.0);
    // 134: ret
    return o0;
}

// What casts no shadow.
fn ac_cut(i: VsOut) {
    _ = ac_acs_glow_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_glow_line(i, false, ac_main_shadow(i));
}
