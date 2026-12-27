// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_glow_t_icb = array<vec4<f32>, 19>(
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
fn ac_acs_glow_t(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 364: add r8.w, -r11.y, l(1.00000000e+00)
    let t241 = (-r11.y) + 1.0;
    r8i.w = bitcast<i32>(t241);
    // 365: mov_sat r9.w, r8.w
    let t242 = saturate(bitcast<f32>(r8i.w));
    r9i.w = bitcast<i32>(t242);
    // 366: add r10.w, -r9.w, l(1.00000000e+00)
    r10.w = (-bitcast<f32>(r9i.w)) + 1.0;
    // 367: mul r7.w, r7.w, r10.w
    r7.w = r7.w * r10.w;
    // 368: mul r7.w, r7.w, l(9.52381015e-01)
    r7.w = r7.w * 0.952381;
    // 369: sample_c_lz_indexable(texture2d) r10.w, v4.xyxx, t14.x, s0, v4.z
    r10.w = ac_shadow;
    // 370: add r12.x, -cb3[27].x, l(1.00000000e+00)
    let t243 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r12i.x = bitcast<i32>(t243);
    // 371: mad r10.w, r10.w, cb3[27].x, r12.x
    r10.w = r10.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r12i.x);
    // 372: ge r12.x, l(0.00000000e+00), v4.z
    r12i.x = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 373: ge r12.y, v4.z, l(1.00000000e+00)
    r12i.y = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 374: or r12.x, r12.y, r12.x
    r12i.x = r12i.y | r12i.x;
    // 375: movc r10.w, r12.x, l(1.00000000e+00), r10.w
    r10.w = select(r10.w, 1.0, (r12i.x != i32(0i)));
    // 376: mul r10.w, r10.w, cb2[11].z
    r10.w = r10.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 377: sample_indexable(texture2d) r7.w, r7.w, t12.xzwy, s12
    r7.w = textureSampleLevel(lamp_tex, ramp_samp, r7.ww, 0.0).y;
    // 378: div r0.xy, r0.xyxx, v1.w
    let t244 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t244.x);
    r0i.y = bitcast<i32>(t244.y);
    // 379: min r12.x, cb0[11].x, cb2[11].y
    let t245 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r12i.x = bitcast<i32>(t245);
    // 380: ftoi r12.x, r12.x
    r12i.x = i32(bitcast<f32>(r12i.x));
    // 381: add r12.yzw, v2.xxyz, -cb0[20].xxyz
    let t246 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r12i.y = bitcast<i32>(t246.x);
    r12i.z = bitcast<i32>(t246.y);
    r12i.w = bitcast<i32>(t246.z);
    // 382: dp3 r12.y, r12.yzwy, r12.yzwy
    let t247 = dot(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r12i.y = bitcast<i32>(t247);
    // 383: mad_sat r12.y, r12.y, cb3[31].x, cb3[31].y
    let t248 = saturate(bitcast<f32>(r12i.y) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r12i.y = bitcast<i32>(t248);
    // 384: mov r13.xyz, l(0, 0, 0, 0)
    let t249 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t249.x;
    r13i.y = t249.y;
    r13i.z = t249.z;
    // 385: mov r12.z, l(0)
    r12i.z = 0i;
    // 386: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 387: uge r12.w, r12.z, r12.x
        r12i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.z) >= bitcast<u32>(r12i.x));
        // 388: breakp_nz r12.w
        if (r12i.w != 0i) { break; }
        // 389: ushr r12.w, r12.z, l(2)
        r12i.w = bitcast<i32>(bitcast<u32>(r12i.z) >> (bitcast<u32>(2i) & u32(31u)));
        // 390: and r13.w, r12.z, l(3)
        r13i.w = r12i.z & 3i;
        // 391: dp4 r12.w, cb2[r12.w + 12].xyzw, icb[r13.w + 0].xyzw
        let t250 = dot(ac_per_draw(r12i.w + 12).xyzw, ac_acs_glow_t_icb[r13i.w + 0].xyzw);
        r12i.w = bitcast<i32>(t250);
        // 392: ftoi r12.w, r12.w
        r12i.w = i32(bitcast<f32>(r12i.w));
        // 393: mad r14.xyz, -v2.xyzx, cb1[r12.w + 0].w, cb1[r12.w + 0].xyzx
        let t251 = (-v2.xyz) * ac_add_light(i, r12i.w, 0).www + ac_add_light(i, r12i.w, 0).xyz;
        r14i.x = bitcast<i32>(t251.x);
        r14i.y = bitcast<i32>(t251.y);
        r14i.z = bitcast<i32>(t251.z);
        // 394: dp3 r13.w, r14.xyzx, r14.xyzx
        let t252 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r13i.w = bitcast<i32>(t252);
        // 395: max r13.w, r13.w, l(6.10351563e-05)
        let t253 = max(bitcast<f32>(r13i.w), 6.1035156e-5);
        r13i.w = bitcast<i32>(t253);
        // 396: rsq r14.w, r13.w
        let t254 = inverseSqrt(bitcast<f32>(r13i.w));
        r14i.w = bitcast<i32>(t254);
        // 397: mul r14.xyz, r14.w, r14.xyzx
        let t255 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r14i.x = bitcast<i32>(t255.x);
        r14i.y = bitcast<i32>(t255.y);
        r14i.z = bitcast<i32>(t255.z);
        // 398: rcp r14.w, r13.w
        let t256 = 1.0 / bitcast<f32>(r13i.w);
        r14i.w = bitcast<i32>(t256);
        // 399: mul r13.w, r13.w, cb1[r12.w + 512].x
        let t257 = bitcast<f32>(r13i.w) * ac_add_light(i, r12i.w, 512).x;
        r13i.w = bitcast<i32>(t257);
        // 400: mad r13.w, -r13.w, r13.w, l(1.00000000e+00)
        let t258 = (-bitcast<f32>(r13i.w)) * bitcast<f32>(r13i.w) + 1.0;
        r13i.w = bitcast<i32>(t258);
        // 401: max r13.w, r13.w, l(0.00000000e+00)
        let t259 = max(bitcast<f32>(r13i.w), 0.0);
        r13i.w = bitcast<i32>(t259);
        // 402: mul r13.w, r13.w, r13.w
        let t260 = bitcast<f32>(r13i.w) * bitcast<f32>(r13i.w);
        r13i.w = bitcast<i32>(t260);
        // 403: mul r13.w, r13.w, r14.w
        let t261 = bitcast<f32>(r13i.w) * bitcast<f32>(r14i.w);
        r13i.w = bitcast<i32>(t261);
        // 404: dp3 r14.w, cb1[r12.w + 768].xyzx, r14.xyzx
        let t262 = dot(ac_add_light(i, r12i.w, 768).xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r14i.w = bitcast<i32>(t262);
        // 405: mad_sat r14.w, r14.w, cb1[r12.w + 512].z, cb1[r12.w + 512].w
        let t263 = saturate(bitcast<f32>(r14i.w) * ac_add_light(i, r12i.w, 512).z + ac_add_light(i, r12i.w, 512).w);
        r14i.w = bitcast<i32>(t263);
        // 406: mul r14.w, r14.w, r14.w
        let t264 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t264);
        // 407: mul r13.w, r13.w, r14.w
        let t265 = bitcast<f32>(r13i.w) * bitcast<f32>(r14i.w);
        r13i.w = bitcast<i32>(t265);
        // 408: ftoi r14.w, cb3[r12.w + 33].w
        r14i.w = i32(ac_add_shadow(r12i.w, 33).w);
        // 409: ige r15.x, r14.w, l(0)
        r15i.x = select(i32(0i), i32(-1i), r14i.w >= 0i);
        // 410: if_nz r15.x
        if (r15i.x != 0i) {
            // 411: ne r15.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r12.w + 33].z
            r15i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r12i.w, 33).z);
            // 412: if_nz r15.x
            if (r15i.x != 0i) {
                // 413: ge r15.xyz, |r14.zzyz|, |r14.xyxx|
                let t266 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) >= abs(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))));
                r15i.x = t266.x;
                r15i.y = t266.y;
                r15i.z = t266.z;
                // 414: and r15.x, r15.y, r15.x
                r15i.x = r15i.y & r15i.x;
                // 415: lt r16.xyz, -r14.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t267 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t267.x;
                r16i.y = t267.y;
                r16i.z = t267.z;
                // 416: movc r15.yw, r16.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t268 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r15i.y = t268.x;
                r15i.w = t268.y;
                // 417: and r16.x, r16.z, l(1065353216)
                r16i.x = r16i.z & 1065353216i;
                // 418: movc r15.z, r15.z, r15.w, r16.x
                r15i.z = select(r16i.x, r15i.w, (r15i.z != i32(0i)));
                // 419: movc r15.x, r15.x, r15.y, r15.z
                r15i.x = select(r15i.z, r15i.y, (r15i.x != i32(0i)));
                // 420: round_z r15.y, cb3[r12.w + 33].w
                let t269 = trunc(ac_add_shadow(r12i.w, 33).w);
                r15i.y = bitcast<i32>(t269);
                // 421: add r15.x, r15.x, r15.y
                let t270 = bitcast<f32>(r15i.x) + bitcast<f32>(r15i.y);
                r15i.x = bitcast<i32>(t270);
                // 422: ftoi r14.w, r15.x
                r14i.w = i32(bitcast<f32>(r15i.x));
                // 423: endif
            }
            // 424: ishl r14.w, r14.w, l(2)
            r14i.w = r14i.w << (bitcast<u32>(2i) & u32(31u));
            // 425: mul r15.xyzw, v2.y, cb3[r14.w + 290].xyzw
            let t271 = v2.yyyy * ac_add_shadow(r14i.w, 290).xyzw;
            r15i.x = bitcast<i32>(t271.x);
            r15i.y = bitcast<i32>(t271.y);
            r15i.z = bitcast<i32>(t271.z);
            r15i.w = bitcast<i32>(t271.w);
            // 426: mad r15.xyzw, cb3[r14.w + 289].xyzw, v2.x, r15.xyzw
            let t272 = ac_add_shadow(r14i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t272.x);
            r15i.y = bitcast<i32>(t272.y);
            r15i.z = bitcast<i32>(t272.z);
            r15i.w = bitcast<i32>(t272.w);
            // 427: mad r15.xyzw, cb3[r14.w + 291].xyzw, v2.z, r15.xyzw
            let t273 = ac_add_shadow(r14i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t273.x);
            r15i.y = bitcast<i32>(t273.y);
            r15i.z = bitcast<i32>(t273.z);
            r15i.w = bitcast<i32>(t273.w);
            // 428: add r15.xyzw, r15.xyzw, cb3[r14.w + 292].xyzw
            let t274 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + ac_add_shadow(r14i.w, 292).xyzw;
            r15i.x = bitcast<i32>(t274.x);
            r15i.y = bitcast<i32>(t274.y);
            r15i.z = bitcast<i32>(t274.z);
            r15i.w = bitcast<i32>(t274.w);
            // 429: div r15.xyz, r15.xyzx, r15.w
            let t275 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t275.x);
            r15i.y = bitcast<i32>(t275.y);
            r15i.z = bitcast<i32>(t275.z);
            // 430: sample_c_lz_indexable(texture2d) r14.w, r15.xyxx, t15.x, s0, r15.z
            let t276 = 1.0;
            r14i.w = bitcast<i32>(t276);
            // 431: add r15.x, l(1.00000000e+00), -cb3[r12.w + 33].x
            let t277 = 1.0 + (-ac_add_shadow(r12i.w, 33).x);
            r15i.x = bitcast<i32>(t277);
            // 432: mad r14.w, r14.w, cb3[r12.w + 33].x, r15.x
            let t278 = bitcast<f32>(r14i.w) * ac_add_shadow(r12i.w, 33).x + bitcast<f32>(r15i.x);
            r14i.w = bitcast<i32>(t278);
            // 433: ge r15.x, l(0.00000000e+00), r15.z
            r15i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r15i.z));
            // 434: ge r15.y, r15.z, l(1.00000000e+00)
            r15i.y = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= 1.0);
            // 435: or r15.x, r15.y, r15.x
            r15i.x = r15i.y | r15i.x;
            // 436: movc r14.w, r15.x, l(1.00000000e+00), r14.w
            r14i.w = select(r14i.w, bitcast<i32>(1.0), (r15i.x != i32(0i)));
            // 437: else
        } else {
            // 438: mov r14.w, l(1.00000000e+00)
            r14i.w = bitcast<i32>(1.0);
            // 439: endif
        }
        // 440: add r15.x, -r14.w, l(1.00000000e+00)
        let t279 = (-bitcast<f32>(r14i.w)) + 1.0;
        r15i.x = bitcast<i32>(t279);
        // 441: mad r14.w, r12.y, r15.x, r14.w
        let t280 = bitcast<f32>(r12i.y) * bitcast<f32>(r15i.x) + bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t280);
        // 442: and r15.x, cb2[10].x, cb1[r12.w + 1280].x
        r15i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r12i.w, 1280).x);
        // 443: mul r13.w, r13.w, r14.w
        let t281 = bitcast<f32>(r13i.w) * bitcast<f32>(r14i.w);
        r13i.w = bitcast<i32>(t281);
        // 444: mul r15.yzw, r13.w, cb1[r12.w + 256].xxyz
        let t282 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * ac_add_light(i, r12i.w, 256).xyz;
        r15i.y = bitcast<i32>(t282.x);
        r15i.z = bitcast<i32>(t282.y);
        r15i.w = bitcast<i32>(t282.z);
        // 445: dp3_sat r12.w, r5.xyzx, r14.xyzx
        let t283 = saturate(dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))));
        r12i.w = bitcast<i32>(t283);
        // 446: mad r14.xyz, r15.yzwy, r12.w, r13.xyzx
        let t284 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t284.x);
        r14i.y = bitcast<i32>(t284.y);
        r14i.z = bitcast<i32>(t284.z);
        // 447: movc r13.xyz, r15.x, r14.xyzx, r13.xyzx
        let t285 = select(r13i.xyz, r14i.xyz, (r15i.xxx != vec3<i32>(0i)));
        r13i.x = t285.x;
        r13i.y = t285.y;
        r13i.z = t285.z;
        // 448: iadd r12.z, r12.z, l(1)
        r12i.z = r12i.z + 1i;
        // 449: endloop
    }
    // 450: mov r14.xyz, l(0, 0, 0, 0)
    let t286 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t286.x;
    r14i.y = t286.y;
    r14i.z = t286.z;
    // 451: mov r12.z, l(0)
    r12i.z = 0i;
    // 452: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 453: uge r12.w, r12.z, r12.x
        r12i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.z) >= bitcast<u32>(r12i.x));
        // 454: breakp_nz r12.w
        if (r12i.w != 0i) { break; }
        // 455: ushr r12.w, r12.z, l(2)
        r12i.w = bitcast<i32>(bitcast<u32>(r12i.z) >> (bitcast<u32>(2i) & u32(31u)));
        // 456: and r13.w, r12.z, l(3)
        r13i.w = r12i.z & 3i;
        // 457: dp4 r12.w, cb2[r12.w + 12].xyzw, icb[r13.w + 0].xyzw
        let t287 = dot(ac_per_draw(r12i.w + 12).xyzw, ac_acs_glow_t_icb[r13i.w + 0].xyzw);
        r12i.w = bitcast<i32>(t287);
        // 458: ftoi r12.w, r12.w
        r12i.w = i32(bitcast<f32>(r12i.w));
        // 459: mad r15.xyz, -v2.xyzx, cb1[r12.w + 0].w, cb1[r12.w + 0].xyzx
        let t288 = (-v2.xyz) * ac_add_light(i, r12i.w, 0).www + ac_add_light(i, r12i.w, 0).xyz;
        r15i.x = bitcast<i32>(t288.x);
        r15i.y = bitcast<i32>(t288.y);
        r15i.z = bitcast<i32>(t288.z);
        // 460: dp3 r13.w, r15.xyzx, r15.xyzx
        let t289 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r13i.w = bitcast<i32>(t289);
        // 461: max r13.w, r13.w, l(6.10351563e-05)
        let t290 = max(bitcast<f32>(r13i.w), 6.1035156e-5);
        r13i.w = bitcast<i32>(t290);
        // 462: rsq r14.w, r13.w
        let t291 = inverseSqrt(bitcast<f32>(r13i.w));
        r14i.w = bitcast<i32>(t291);
        // 463: mul r15.xyz, r14.w, r15.xyzx
        let t292 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r15i.x = bitcast<i32>(t292.x);
        r15i.y = bitcast<i32>(t292.y);
        r15i.z = bitcast<i32>(t292.z);
        // 464: rcp r14.w, r13.w
        let t293 = 1.0 / bitcast<f32>(r13i.w);
        r14i.w = bitcast<i32>(t293);
        // 465: mul r13.w, r13.w, cb1[r12.w + 512].x
        let t294 = bitcast<f32>(r13i.w) * ac_add_light(i, r12i.w, 512).x;
        r13i.w = bitcast<i32>(t294);
        // 466: mad r13.w, -r13.w, r13.w, l(1.00000000e+00)
        let t295 = (-bitcast<f32>(r13i.w)) * bitcast<f32>(r13i.w) + 1.0;
        r13i.w = bitcast<i32>(t295);
        // 467: max r13.w, r13.w, l(0.00000000e+00)
        let t296 = max(bitcast<f32>(r13i.w), 0.0);
        r13i.w = bitcast<i32>(t296);
        // 468: mul r13.w, r13.w, r13.w
        let t297 = bitcast<f32>(r13i.w) * bitcast<f32>(r13i.w);
        r13i.w = bitcast<i32>(t297);
        // 469: mul r13.w, r13.w, r14.w
        let t298 = bitcast<f32>(r13i.w) * bitcast<f32>(r14i.w);
        r13i.w = bitcast<i32>(t298);
        // 470: dp3 r14.w, cb1[r12.w + 768].xyzx, r15.xyzx
        let t299 = dot(ac_add_light(i, r12i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r14i.w = bitcast<i32>(t299);
        // 471: mad_sat r14.w, r14.w, cb1[r12.w + 512].z, cb1[r12.w + 512].w
        let t300 = saturate(bitcast<f32>(r14i.w) * ac_add_light(i, r12i.w, 512).z + ac_add_light(i, r12i.w, 512).w);
        r14i.w = bitcast<i32>(t300);
        // 472: mul r14.w, r14.w, r14.w
        let t301 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t301);
        // 473: mul r13.w, r13.w, r14.w
        let t302 = bitcast<f32>(r13i.w) * bitcast<f32>(r14i.w);
        r13i.w = bitcast<i32>(t302);
        // 474: ftoi r14.w, cb3[r12.w + 33].w
        r14i.w = i32(ac_add_shadow(r12i.w, 33).w);
        // 475: ige r15.w, r14.w, l(0)
        r15i.w = select(i32(0i), i32(-1i), r14i.w >= 0i);
        // 476: if_nz r15.w
        if (r15i.w != 0i) {
            // 477: ne r15.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r12.w + 33].z
            r15i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r12i.w, 33).z);
            // 478: if_nz r15.w
            if (r15i.w != 0i) {
                // 479: ge r16.xyz, |r15.zzyz|, |r15.xyxx|
                let t303 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.x = t303.x;
                r16i.y = t303.y;
                r16i.z = t303.z;
                // 480: and r15.w, r16.y, r16.x
                r15i.w = r16i.y & r16i.x;
                // 481: lt r16.xyw, -r15.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t304 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t304.x;
                r16i.y = t304.y;
                r16i.w = t304.z;
                // 482: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t305 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t305.x;
                r16i.y = t305.y;
                // 483: and r16.w, r16.w, l(1065353216)
                r16i.w = r16i.w & 1065353216i;
                // 484: movc r16.y, r16.z, r16.y, r16.w
                r16i.y = select(r16i.w, r16i.y, (r16i.z != i32(0i)));
                // 485: movc r15.w, r15.w, r16.x, r16.y
                r15i.w = select(r16i.y, r16i.x, (r15i.w != i32(0i)));
                // 486: round_z r16.x, cb3[r12.w + 33].w
                let t306 = trunc(ac_add_shadow(r12i.w, 33).w);
                r16i.x = bitcast<i32>(t306);
                // 487: add r15.w, r15.w, r16.x
                let t307 = bitcast<f32>(r15i.w) + bitcast<f32>(r16i.x);
                r15i.w = bitcast<i32>(t307);
                // 488: ftoi r14.w, r15.w
                r14i.w = i32(bitcast<f32>(r15i.w));
                // 489: endif
            }
            // 490: ishl r14.w, r14.w, l(2)
            r14i.w = r14i.w << (bitcast<u32>(2i) & u32(31u));
            // 491: mul r16.xyzw, v2.y, cb3[r14.w + 290].xyzw
            let t308 = v2.yyyy * ac_add_shadow(r14i.w, 290).xyzw;
            r16i.x = bitcast<i32>(t308.x);
            r16i.y = bitcast<i32>(t308.y);
            r16i.z = bitcast<i32>(t308.z);
            r16i.w = bitcast<i32>(t308.w);
            // 492: mad r16.xyzw, cb3[r14.w + 289].xyzw, v2.x, r16.xyzw
            let t309 = ac_add_shadow(r14i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t309.x);
            r16i.y = bitcast<i32>(t309.y);
            r16i.z = bitcast<i32>(t309.z);
            r16i.w = bitcast<i32>(t309.w);
            // 493: mad r16.xyzw, cb3[r14.w + 291].xyzw, v2.z, r16.xyzw
            let t310 = ac_add_shadow(r14i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t310.x);
            r16i.y = bitcast<i32>(t310.y);
            r16i.z = bitcast<i32>(t310.z);
            r16i.w = bitcast<i32>(t310.w);
            // 494: add r16.xyzw, r16.xyzw, cb3[r14.w + 292].xyzw
            let t311 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + ac_add_shadow(r14i.w, 292).xyzw;
            r16i.x = bitcast<i32>(t311.x);
            r16i.y = bitcast<i32>(t311.y);
            r16i.z = bitcast<i32>(t311.z);
            r16i.w = bitcast<i32>(t311.w);
            // 495: div r16.xyz, r16.xyzx, r16.w
            let t312 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t312.x);
            r16i.y = bitcast<i32>(t312.y);
            r16i.z = bitcast<i32>(t312.z);
            // 496: sample_c_lz_indexable(texture2d) r14.w, r16.xyxx, t15.x, s0, r16.z
            let t313 = 1.0;
            r14i.w = bitcast<i32>(t313);
            // 497: add r15.w, l(1.00000000e+00), -cb3[r12.w + 33].x
            let t314 = 1.0 + (-ac_add_shadow(r12i.w, 33).x);
            r15i.w = bitcast<i32>(t314);
            // 498: mad r14.w, r14.w, cb3[r12.w + 33].x, r15.w
            let t315 = bitcast<f32>(r14i.w) * ac_add_shadow(r12i.w, 33).x + bitcast<f32>(r15i.w);
            r14i.w = bitcast<i32>(t315);
            // 499: ge r15.w, l(0.00000000e+00), r16.z
            r15i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 500: ge r16.x, r16.z, l(1.00000000e+00)
            r16i.x = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 501: or r15.w, r15.w, r16.x
            r15i.w = r15i.w | r16i.x;
            // 502: movc r14.w, r15.w, l(1.00000000e+00), r14.w
            r14i.w = select(r14i.w, bitcast<i32>(1.0), (r15i.w != i32(0i)));
            // 503: else
        } else {
            // 504: mov r14.w, l(1.00000000e+00)
            r14i.w = bitcast<i32>(1.0);
            // 505: endif
        }
        // 506: add r15.w, -r14.w, l(1.00000000e+00)
        let t316 = (-bitcast<f32>(r14i.w)) + 1.0;
        r15i.w = bitcast<i32>(t316);
        // 507: mad r14.w, r12.y, r15.w, r14.w
        let t317 = bitcast<f32>(r12i.y) * bitcast<f32>(r15i.w) + bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t317);
        // 508: and r15.w, cb2[10].x, cb1[r12.w + 1280].x
        r15i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r12i.w, 1280).x);
        // 509: mul r13.w, r13.w, r14.w
        let t318 = bitcast<f32>(r13i.w) * bitcast<f32>(r14i.w);
        r13i.w = bitcast<i32>(t318);
        // 510: mul r16.xyz, r13.w, cb1[r12.w + 256].xyzx
        let t319 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * ac_add_light(i, r12i.w, 256).xyz;
        r16i.x = bitcast<i32>(t319.x);
        r16i.y = bitcast<i32>(t319.y);
        r16i.z = bitcast<i32>(t319.z);
        // 511: dp3 r12.w, r15.xyzx, r5.xyzx
        let t320 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
        r12i.w = bitcast<i32>(t320);
        // 512: mad r12.w, r12.w, l(5.00000000e-01), l(5.00000000e-01)
        let t321 = bitcast<f32>(r12i.w) * 0.5 + 0.5;
        r12i.w = bitcast<i32>(t321);
        // 513: mad r15.xyz, r12.w, r16.xyzx, r14.xyzx
        let t322 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t322.x);
        r15i.y = bitcast<i32>(t322.y);
        r15i.z = bitcast<i32>(t322.z);
        // 514: movc r14.xyz, r15.w, r15.xyzx, r14.xyzx
        let t323 = select(r14i.xyz, r15i.xyz, (r15i.www != vec3<i32>(0i)));
        r14i.x = t323.x;
        r14i.y = t323.y;
        r14i.z = t323.z;
        // 515: iadd r12.z, r12.z, l(1)
        r12i.z = r12i.z + 1i;
        // 516: endloop
    }
    // 517: add r12.xyz, -r13.xyzx, r14.xyzx
    let t324 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r12i.x = bitcast<i32>(t324.x);
    r12i.y = bitcast<i32>(t324.y);
    r12i.z = bitcast<i32>(t324.z);
    // 518: mad r12.xyz, r12.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r13.xyzx
    let t325 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.x = bitcast<i32>(t325.x);
    r12i.y = bitcast<i32>(t325.y);
    r12i.z = bitcast<i32>(t325.z);
    // 519: log r13.xyz, r12.xyzx
    let t326 = log2(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r13i.x = bitcast<i32>(t326.x);
    r13i.y = bitcast<i32>(t326.y);
    r13i.z = bitcast<i32>(t326.z);
    // 520: mul r13.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t327 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t327.x);
    r13i.y = bitcast<i32>(t327.y);
    r13i.z = bitcast<i32>(t327.z);
    // 521: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t328 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t328.x);
    r13i.y = bitcast<i32>(t328.y);
    r13i.z = bitcast<i32>(t328.z);
    // 522: min r13.xyz, r13.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t329 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r13i.x = bitcast<i32>(t329.x);
    r13i.y = bitcast<i32>(t329.y);
    r13i.z = bitcast<i32>(t329.z);
    // 523: mov_sat r12.xyz, r12.xyzx
    let t330 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t330.x);
    r12i.y = bitcast<i32>(t330.y);
    r12i.z = bitcast<i32>(t330.z);
    // 524: add r12.xyz, r13.xyzx, r12.xyzx
    let t331 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t331.x);
    r12i.y = bitcast<i32>(t331.y);
    r12i.z = bitcast<i32>(t331.z);
    // 525: dp3 r12.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t332 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r12i.w = bitcast<i32>(t332);
    // 526: add r13.x, -r7.w, l(1.00000000e+00)
    let t333 = (-r7.w) + 1.0;
    r13i.x = bitcast<i32>(t333);
    // 527: mad_sat r13.x, r10.w, r13.x, r12.w
    let t334 = saturate(r10.w * bitcast<f32>(r13i.x) + bitcast<f32>(r12i.w));
    r13i.x = bitcast<i32>(t334);
    // 528: add r13.yz, r13.x, l(0.00000000e+00, -6.99999988e-01, -3.00000012e-01, 0.00000000e+00)
    let t335 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) + vec2<f32>(-0.7, -0.3);
    r13i.y = bitcast<i32>(t335.x);
    r13i.z = bitcast<i32>(t335.y);
    // 529: mul_sat r13.yz, r13.yyzy, l(0.00000000e+00, -2.50000024e+00, 2.50000024e+00, 0.00000000e+00)
    let t336 = saturate(vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec2<f32>(-2.5000002, 2.5000002));
    r13i.y = bitcast<i32>(t336.x);
    r13i.z = bitcast<i32>(t336.y);
    // 530: mad r14.xy, r13.yzyy, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t337 = vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.x = bitcast<i32>(t337.x);
    r14i.y = bitcast<i32>(t337.y);
    // 531: mul r13.yz, r13.yyzy, r13.yyzy
    let t338 = vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.y = bitcast<i32>(t338.x);
    r13i.z = bitcast<i32>(t338.y);
    // 532: mul r13.yz, r13.yyzy, r14.xxyx
    let t339 = vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r13i.y = bitcast<i32>(t339.x);
    r13i.z = bitcast<i32>(t339.y);
    // 533: min r13.yz, r13.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t340 = min(vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec2<f32>(1.0, 1.0));
    r13i.y = bitcast<i32>(t340.x);
    r13i.z = bitcast<i32>(t340.y);
    // 534: max r13.w, r7.w, r13.y
    let t341 = max(r7.w, bitcast<f32>(r13i.y));
    r13i.w = bitcast<i32>(t341);
    // 535: mad r14.xyz, r10.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t342 = r10.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r14i.x = bitcast<i32>(t342.x);
    r14i.y = bitcast<i32>(t342.y);
    r14i.z = bitcast<i32>(t342.z);
    // 536: max r14.xyz, r14.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t343 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r14i.x = bitcast<i32>(t343.x);
    r14i.y = bitcast<i32>(t343.y);
    r14i.z = bitcast<i32>(t343.z);
    // 537: min r14.xyz, r14.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t344 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r14i.x = bitcast<i32>(t344.x);
    r14i.y = bitcast<i32>(t344.y);
    r14i.z = bitcast<i32>(t344.z);
    // 538: add r14.xyz, r1.xyzx, r14.xyzx
    let t345 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t345.x);
    r14i.y = bitcast<i32>(t345.y);
    r14i.z = bitcast<i32>(t345.z);
    // 539: dp3 r14.w, r14.xyzx, r14.xyzx
    let t346 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r14i.w = bitcast<i32>(t346);
    // 540: max r14.w, r14.w, l(1.17549435e-38)
    let t347 = max(bitcast<f32>(r14i.w), 1.1754944e-38);
    r14i.w = bitcast<i32>(t347);
    // 541: rsq r14.w, r14.w
    let t348 = inverseSqrt(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t348);
    // 542: mul r14.xyz, r14.w, r14.xyzx
    let t349 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t349.x);
    r14i.y = bitcast<i32>(t349.y);
    r14i.z = bitcast<i32>(t349.z);
    // 543: dp3 r14.x, r8.xyzx, r14.xyzx
    let t350 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r14i.x = bitcast<i32>(t350);
    // 544: add r15.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t351 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r15i.x = bitcast<i32>(t351.x);
    r15i.y = bitcast<i32>(t351.y);
    r15i.z = bitcast<i32>(t351.z);
    r15i.w = bitcast<i32>(t351.w);
    // 545: dp3 r14.y, r15.yzwy, r15.yzwy
    let t352 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r14i.y = bitcast<i32>(t352);
    // 546: sqrt r14.y, r14.y
    let t353 = sqrt(bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t353);
    // 547: div_sat r14.z, r15.x, r14.y
    let t354 = saturate(bitcast<f32>(r15i.x) / bitcast<f32>(r14i.y));
    r14i.z = bitcast<i32>(t354);
    // 548: add r14.zw, r14.z, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t355 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) + vec2<f32>(-0.5000076, -0.7499962);
    r14i.z = bitcast<i32>(t355.x);
    r14i.w = bitcast<i32>(t355.y);
    // 549: mul r14.zw, r14.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t356 = vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r14i.z = bitcast<i32>(t356.x);
    r14i.w = bitcast<i32>(t356.y);
    // 550: mov_sat r14.z, r14.z
    let t357 = saturate(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t357);
    // 551: mul r15.x, r14.z, l(5.00000000e-01)
    let t358 = bitcast<f32>(r14i.z) * 0.5;
    r15i.x = bitcast<i32>(t358);
    // 552: max r14.w, r14.w, l(0.00000000e+00)
    let t359 = max(bitcast<f32>(r14i.w), 0.0);
    r14i.w = bitcast<i32>(t359);
    // 553: mad r14.z, -r14.z, l(5.00000000e-01), l(1.00000000e+00)
    let t360 = (-bitcast<f32>(r14i.z)) * 0.5 + 1.0;
    r14i.z = bitcast<i32>(t360);
    // 554: mad r14.z, r14.w, r14.z, r15.x
    let t361 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.z) + bitcast<f32>(r15i.x);
    r14i.z = bitcast<i32>(t361);
    // 555: mul r14.w, r14.z, l(7.73993805e-02)
    let t362 = bitcast<f32>(r14i.z) * 0.07739938;
    r14i.w = bitcast<i32>(t362);
    // 556: add r15.x, r14.z, l(5.49999997e-02)
    let t363 = bitcast<f32>(r14i.z) + 0.055;
    r15i.x = bitcast<i32>(t363);
    // 557: mul r15.x, r15.x, l(9.47867334e-01)
    let t364 = bitcast<f32>(r15i.x) * 0.94786733;
    r15i.x = bitcast<i32>(t364);
    // 558: log r15.x, r15.x
    let t365 = log2(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t365);
    // 559: mul r15.x, r15.x, l(2.40000010e+00)
    let t366 = bitcast<f32>(r15i.x) * 2.4;
    r15i.x = bitcast<i32>(t366);
    // 560: exp r15.x, r15.x
    let t367 = exp2(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t367);
    // 561: ge r14.z, l(4.04499993e-02), r14.z
    r14i.z = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.z));
    // 562: movc r14.z, r14.z, r14.w, r15.x
    r14i.z = select(r15i.x, r14i.w, (r14i.z != i32(0i)));
    // 563: mad r14.w, -r14.z, l(-5.00000000e-01), r14.x
    let t368 = (-bitcast<f32>(r14i.z)) * -0.5 + bitcast<f32>(r14i.x);
    r14i.w = bitcast<i32>(t368);
    // 564: mad r15.x, -r14.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t369 = (-bitcast<f32>(r14i.z)) * -0.5 + 1.0;
    r15i.x = bitcast<i32>(t369);
    // 565: div r14.w, r14.w, r15.x
    let t370 = bitcast<f32>(r14i.w) / bitcast<f32>(r15i.x);
    r14i.w = bitcast<i32>(t370);
    // 566: add r15.x, r14.w, l(2.00000003e-01)
    let t371 = bitcast<f32>(r14i.w) + 0.2;
    r15i.x = bitcast<i32>(t371);
    // 567: mul r15.x, r15.x, l(7.69230783e-01)
    let t372 = bitcast<f32>(r15i.x) * 0.7692308;
    r15i.x = bitcast<i32>(t372);
    // 568: mul r14.w, r14.w, l(7.69230783e-01)
    let t373 = bitcast<f32>(r14i.w) * 0.7692308;
    r14i.w = bitcast<i32>(t373);
    // 569: max r15.yzw, r9.xxyz, l(0.00000000e+00, 9.99999978e-03, 9.99999978e-03, 9.99999978e-03)
    let t374 = max(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r15i.y = bitcast<i32>(t374.x);
    r15i.z = bitcast<i32>(t374.y);
    r15i.w = bitcast<i32>(t374.z);
    // 570: min r15.yzw, r15.yyzw, l(0.00000000e+00, 9.99000000e+02, 9.99000000e+02, 9.99000000e+02)
    let t375 = min(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.y = bitcast<i32>(t375.x);
    r15i.z = bitcast<i32>(t375.y);
    r15i.w = bitcast<i32>(t375.z);
    // 571: dp3 r16.x, r15.yzwy, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t376 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.x = bitcast<i32>(t376);
    // 572: ge r16.y, r15.z, r15.w
    r16i.y = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= bitcast<f32>(r15i.w));
    // 573: and r16.y, r16.y, l(1065353216)
    r16i.y = r16i.y & 1065353216i;
    // 574: add r16.zw, -r15.wwwz, r15.zzzw
    let t377 = (-vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.z))) + vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r16i.z = bitcast<i32>(t377.x);
    r16i.w = bitcast<i32>(t377.y);
    // 575: mad r17.xy, r16.y, r16.zwzz, r15.wzww
    let t378 = vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)) * vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.z));
    r17.x = t378.x;
    r17.y = t378.y;
    // 576: ge r16.y, r15.y, r17.x
    r16i.y = select(i32(0i), i32(-1i), bitcast<f32>(r15i.y) >= r17.x);
    // 577: and r16.y, r16.y, l(1065353216)
    r16i.y = r16i.y & 1065353216i;
    // 578: mov r17.z, r15.y
    r17i.z = r15i.y;
    // 579: add r18.xyz, -r17.xyzx, r17.zyxz
    let t379 = (-vec3<f32>(r17.x, r17.y, bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r17i.z), r17.y, r17.x);
    r18.x = t379.x;
    r18.y = t379.y;
    r18.z = t379.z;
    // 580: mad r16.yzw, r16.y, r18.xxyz, r17.xxyz
    let t380 = vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)) * r18.xyz + vec3<f32>(r17.x, r17.y, bitcast<f32>(r17i.z));
    r16i.y = bitcast<i32>(t380.x);
    r16i.z = bitcast<i32>(t380.y);
    r16i.w = bitcast<i32>(t380.z);
    // 581: min r16.z, r16.z, r16.w
    let t381 = min(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r16i.z = bitcast<i32>(t381);
    // 582: add r16.z, -r16.z, r16.y
    let t382 = (-bitcast<f32>(r16i.z)) + bitcast<f32>(r16i.y);
    r16i.z = bitcast<i32>(t382);
    // 583: add r16.y, r16.y, l(1.00000001e-10)
    let t383 = bitcast<f32>(r16i.y) + 1.0e-10;
    r16i.y = bitcast<i32>(t383);
    // 584: div r16.y, r16.z, r16.y
    let t384 = bitcast<f32>(r16i.z) / bitcast<f32>(r16i.y);
    r16i.y = bitcast<i32>(t384);
    // 585: mad r16.x, r16.x, l(-3.00000012e-01), l(3.00000012e-01)
    let t385 = bitcast<f32>(r16i.x) * -0.3 + 0.3;
    r16i.x = bitcast<i32>(t385);
    // 586: max r4.z, r4.z, l(0.00000000e+00)
    let t386 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t386);
    // 587: max r16.x, r4.z, r16.x
    let t387 = max(bitcast<f32>(r4i.z), bitcast<f32>(r16i.x));
    r16i.x = bitcast<i32>(t387);
    // 588: mul r15.yzw, r15.yyzw, r16.x
    let t388 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
    r15i.y = bitcast<i32>(t388.x);
    r15i.z = bitcast<i32>(t388.y);
    r15i.w = bitcast<i32>(t388.z);
    // 589: mad r16.x, r16.y, l(2.50000000e-01), l(1.00000000e+00)
    let t389 = bitcast<f32>(r16i.y) * 0.25 + 1.0;
    r16i.x = bitcast<i32>(t389);
    // 590: mul r15.yzw, r15.yyzw, r16.x
    let t390 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
    r15i.y = bitcast<i32>(t390.x);
    r15i.z = bitcast<i32>(t390.y);
    r15i.w = bitcast<i32>(t390.z);
    // 591: log r16.xzw, r15.yyzw
    let t391 = log2(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r16i.x = bitcast<i32>(t391.x);
    r16i.z = bitcast<i32>(t391.y);
    r16i.w = bitcast<i32>(t391.z);
    // 592: mul r17.xyz, r16.xzwx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t392 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r17.x = t392.x;
    r17.y = t392.y;
    r17i.z = bitcast<i32>(t392.z);
    // 593: max r17.xyz, r17.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t393 = max(vec3<f32>(r17.x, r17.y, bitcast<f32>(r17i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r17.x = t393.x;
    r17.y = t393.y;
    r17i.z = bitcast<i32>(t393.z);
    // 594: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t394 = min(vec3<f32>(r17.x, r17.y, bitcast<f32>(r17i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r17.x = t394.x;
    r17.y = t394.y;
    r17i.z = bitcast<i32>(t394.z);
    // 595: mov_sat r15.yzw, r15.yyzw
    let t395 = saturate(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r15i.y = bitcast<i32>(t395.x);
    r15i.z = bitcast<i32>(t395.y);
    r15i.w = bitcast<i32>(t395.z);
    // 596: add r17.xyz, r17.xyzx, r15.yzwy
    let t396 = vec3<f32>(r17.x, r17.y, bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r17.x = t396.x;
    r17.y = t396.y;
    r17i.z = bitcast<i32>(t396.z);
    // 597: dp3 r17.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t397 = dot(vec3<f32>(r17.x, r17.y, bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t397);
    // 598: mad r13.x, r13.x, l(6.99999988e-01), l(3.00000012e-01)
    let t398 = bitcast<f32>(r13i.x) * 0.7 + 0.3;
    r13i.x = bitcast<i32>(t398);
    // 599: mad r17.w, r17.w, l(8.00000012e-01), l(2.00000003e-01)
    let t399 = bitcast<f32>(r17i.w) * 0.8 + 0.2;
    r17i.w = bitcast<i32>(t399);
    // 600: mul r13.x, r13.x, r17.w
    let t400 = bitcast<f32>(r13i.x) * bitcast<f32>(r17i.w);
    r13i.x = bitcast<i32>(t400);
    // 601: min r18.xy, r13.x, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t401 = min(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)), vec2<f32>(1.0, 10.0));
    r18.x = t401.x;
    r18.y = t401.y;
    // 602: sample_indexable(texture2d) r13.x, r15.x, t12.yxzw, s12
    let t402 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)), 0.0).y;
    r13i.x = bitcast<i32>(t402);
    // 603: mad_sat r13.x, r13.x, l(1.20000005e+00), l(-3.00000012e-01)
    let t403 = saturate(bitcast<f32>(r13i.x) * 1.2 + -0.3);
    r13i.x = bitcast<i32>(t403);
    // 604: sample_indexable(texture2d) r14.w, r14.w, t12.xzwy, s12
    let t404 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)), 0.0).y;
    r14i.w = bitcast<i32>(t404);
    // 605: mov_sat r14.w, r14.w
    let t405 = saturate(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t405);
    // 606: add r15.x, -r18.x, l(1.00000000e+00)
    let t406 = (-r18.x) + 1.0;
    r15i.x = bitcast<i32>(t406);
    // 607: max r15.x, r13.w, r15.x
    let t407 = max(bitcast<f32>(r13i.w), bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t407);
    // 608: add r14.w, -r13.x, r14.w
    let t408 = (-bitcast<f32>(r13i.x)) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t408);
    // 609: mad r13.x, r15.x, r14.w, r13.x
    let t409 = bitcast<f32>(r15i.x) * bitcast<f32>(r14i.w) + bitcast<f32>(r13i.x);
    r13i.x = bitcast<i32>(t409);
    // 610: mul r8.xyz, r8.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t410 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(1.0, -1.1, 1.0);
    r8i.x = bitcast<i32>(t410.x);
    r8i.y = bitcast<i32>(t410.y);
    r8i.z = bitcast<i32>(t410.z);
    // 611: dp3 r8.x, r8.xyzx, r1.xyzx
    let t411 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.x = bitcast<i32>(t411);
    // 612: add r8.yz, r6.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t412 = r6.ww + vec2<f32>(0.5, 1.0);
    r8i.y = bitcast<i32>(t412.x);
    r8i.z = bitcast<i32>(t412.y);
    // 613: add_sat r8.y, r8.y, r8.y
    let t413 = saturate(bitcast<f32>(r8i.y) + bitcast<f32>(r8i.y));
    r8i.y = bitcast<i32>(t413);
    // 614: add r14.w, -cb4[21].z, l(1.00000000e+00)
    let t414 = (-m.ext[21].z) + 1.0;
    r14i.w = bitcast<i32>(t414);
    // 615: add r15.x, -r8.w, l(1.00000000e+00)
    let t415 = (-bitcast<f32>(r8i.w)) + 1.0;
    r15i.x = bitcast<i32>(t415);
    // 616: mov_sat r17.w, r15.x
    let t416 = saturate(bitcast<f32>(r15i.x));
    r17i.w = bitcast<i32>(t416);
    // 617: min r14.w, r14.w, r17.w
    let t417 = min(bitcast<f32>(r14i.w), bitcast<f32>(r17i.w));
    r14i.w = bitcast<i32>(t417);
    // 618: mad r1.w, v7.y, r1.w, l(1.00000000e+00)
    let t418 = v7.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t418);
    // 619: mul_sat r1.w, r1.w, l(5.00000000e-01)
    let t419 = saturate(bitcast<f32>(r1i.w) * 0.5);
    r1i.w = bitcast<i32>(t419);
    // 620: add r18.z, -r13.w, l(1.00000000e+00)
    r18.z = (-bitcast<f32>(r13i.w)) + 1.0;
    // 621: max r1.w, r1.w, r18.z
    let t420 = max(bitcast<f32>(r1i.w), r18.z);
    r1i.w = bitcast<i32>(t420);
    // 622: mul r1.w, r13.x, r1.w
    let t421 = bitcast<f32>(r13i.x) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t421);
    // 623: add r8.x, r8.x, l(6.00000024e-01)
    let t422 = bitcast<f32>(r8i.x) + 0.6;
    r8i.x = bitcast<i32>(t422);
    // 624: mad_sat r8.x, r8.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t423 = saturate(bitcast<f32>(r8i.x) * -4.1666665 + 5.0);
    r8i.x = bitcast<i32>(t423);
    // 625: mul r1.w, r1.w, r8.x
    let t424 = bitcast<f32>(r1i.w) * bitcast<f32>(r8i.x);
    r1i.w = bitcast<i32>(t424);
    // 626: mul r1.w, r8.y, r1.w
    let t425 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t425);
    // 627: mul r8.x, r14.w, r1.w
    let t426 = bitcast<f32>(r14i.w) * bitcast<f32>(r1i.w);
    r8i.x = bitcast<i32>(t426);
    // 628: mul r0.z, r0.z, r8.x
    let t427 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.x);
    r0i.z = bitcast<i32>(t427);
    // 629: mul r0.z, r1.w, r0.z
    let t428 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t428);
    // 630: mad r19.xyzw, r18.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r19 = r18.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 631: add r1.w, r18.y, l(-1.00000000e+00)
    let t429 = r18.y + -1.0;
    r1i.w = bitcast<i32>(t429);
    // 632: mul r1.w, r1.w, l(1.11111112e-01)
    let t430 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t430);
    // 633: max r1.w, r1.w, l(0.00000000e+00)
    let t431 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t431);
    // 634: add r18.yzw, -r19.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t432 = (-r19.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r18.y = t432.x;
    r18.z = t432.y;
    r18.w = t432.z;
    // 635: mad r18.yzw, r1.w, r18.yyzw, r19.xxyz
    let t433 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.yzw + r19.xyz;
    r18.y = t433.x;
    r18.z = t433.y;
    r18.w = t433.z;
    // 636: add_sat r18.yzw, r7.y, r18.yyzw
    let t434 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + r18.yzw);
    r18.y = t434.x;
    r18.z = t434.y;
    r18.w = t434.z;
    // 637: mad r19.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r5.xyzx
    let t435 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r19.x = t435.x;
    r19.y = t435.y;
    r19.z = t435.z;
    // 638: dp3 r1.w, r19.xyzx, r19.xyzx
    let t436 = dot(r19.xyz, r19.xyz);
    r1i.w = bitcast<i32>(t436);
    // 639: max r1.w, r1.w, l(1.17549435e-38)
    let t437 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t437);
    // 640: rsq r1.w, r1.w
    let t438 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t438);
    // 641: mul r19.xyz, r1.w, r19.xyzx
    let t439 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r19.xyz;
    r19.x = t439.x;
    r19.y = t439.y;
    r19.z = t439.z;
    // 642: dp3 r1.w, r10.xyzx, r19.xyzx
    let t440 = dot(r10.xyz, r19.xyz);
    r1i.w = bitcast<i32>(t440);
    // 643: add r1.w, r1.w, l(3.00000000e+00)
    let t441 = bitcast<f32>(r1i.w) + 3.0;
    r1i.w = bitcast<i32>(t441);
    // 644: mul_sat r1.w, r1.w, l(2.50000000e-01)
    let t442 = saturate(bitcast<f32>(r1i.w) * 0.25);
    r1i.w = bitcast<i32>(t442);
    // 645: mad r19.xyz, r17.xyzx, r1.w, -r18.yzwy
    let t443 = vec3<f32>(r17.x, r17.y, bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-r18.yzw);
    r19.x = t443.x;
    r19.y = t443.y;
    r19.z = t443.z;
    // 646: mad r19.xyz, r18.x, r19.xyzx, r18.yzwy
    let t444 = r18.xxx * r19.xyz + r18.yzw;
    r19.x = t444.x;
    r19.y = t444.y;
    r19.z = t444.z;
    // 647: max r1.w, r7.w, l(0.00000000e+00)
    let t445 = max(r7.w, 0.0);
    r1i.w = bitcast<i32>(t445);
    // 648: max r1.w, r9.w, r1.w
    let t446 = max(bitcast<f32>(r9i.w), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t446);
    // 649: max r1.w, r9.w, r1.w
    let t447 = max(bitcast<f32>(r9i.w), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t447);
    // 650: add r7.y, r1.w, r13.y
    let t448 = bitcast<f32>(r1i.w) + bitcast<f32>(r13i.y);
    r7i.y = bitcast<i32>(t448);
    // 651: min r7.y, r7.y, l(1.00000000e+00)
    let t449 = min(bitcast<f32>(r7i.y), 1.0);
    r7i.y = bitcast<i32>(t449);
    // 652: mov_sat r20.xyz, r19.xyzx
    let t450 = saturate(r19.xyz);
    r20.x = t450.x;
    r20.y = t450.y;
    r20.z = t450.z;
    // 653: mad r21.xyz, r20.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t451 = r20.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t451.x;
    r21.y = t451.y;
    r21.z = t451.z;
    // 654: dp3 r7.w, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 655: add r22.xyz, -r21.xyzx, r7.w
    let t452 = (-r21.xyz) + r7.www;
    r22i.x = bitcast<i32>(t452.x);
    r22.y = t452.y;
    r22.z = t452.z;
    // 656: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t453 = vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z) * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t453.x;
    r21.y = t453.y;
    r21.z = t453.z;
    // 657: mad r22.xyz, r20.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t454 = r20.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22i.x = bitcast<i32>(t454.x);
    r22.y = t454.y;
    r22.z = t454.z;
    // 658: dp3 r7.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z), vec3<f32>(0.299, 0.587, 0.114));
    // 659: add r23.xyz, -r22.xyzx, r7.w
    let t455 = (-vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z)) + r7.www;
    r23.x = t455.x;
    r23.y = t455.y;
    r23.z = t455.z;
    // 660: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t456 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z);
    r22i.x = bitcast<i32>(t456.x);
    r22.y = t456.y;
    r22.z = t456.z;
    // 661: add r22.xyz, -r21.xyzx, r22.xyzx
    let t457 = (-r21.xyz) + vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z);
    r22i.x = bitcast<i32>(t457.x);
    r22.y = t457.y;
    r22.z = t457.z;
    // 662: mad r21.xyz, r13.w, r22.xyzx, r21.xyzx
    let t458 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z) + r21.xyz;
    r21.x = t458.x;
    r21.y = t458.y;
    r21.z = t458.z;
    // 663: mad r22.xyz, r8.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t459 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22i.x = bitcast<i32>(t459.x);
    r22.y = t459.y;
    r22.z = t459.z;
    // 664: mov_sat r22.x, r22.x
    let t460 = saturate(bitcast<f32>(r22i.x));
    r22i.x = bitcast<i32>(t460);
    // 665: mad r7.w, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    r7.w = bitcast<f32>(r22i.x) * 0.5 + 0.5;
    // 666: mul r23.xyz, r7.w, r12.xyzx
    let t461 = r7.www * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r23.x = t461.x;
    r23.y = t461.y;
    r23.z = t461.z;
    // 667: mul_sat r8.x, cb4[16].w, l(8.99999976e-01)
    let t462 = saturate(m.ext[16].w * 0.9);
    r8i.x = bitcast<i32>(t462);
    // 668: add r8.y, r8.x, l(5.00000000e-01)
    let t463 = bitcast<f32>(r8i.x) + 0.5;
    r8i.y = bitcast<i32>(t463);
    // 669: min r8.y, r8.y, l(1.00000000e+00)
    let t464 = min(bitcast<f32>(r8i.y), 1.0);
    r8i.y = bitcast<i32>(t464);
    // 670: add r13.x, r4.z, l(-1.00000000e+00)
    let t465 = bitcast<f32>(r4i.z) + -1.0;
    r13i.x = bitcast<i32>(t465);
    // 671: add_sat r13.w, -r13.x, l(1.00000000e+00)
    let t466 = saturate((-bitcast<f32>(r13i.x)) + 1.0);
    r13i.w = bitcast<i32>(t466);
    // 672: and r14.w, v10.x, l(1065353216)
    r14i.w = select(0i, -1i, front) & 1065353216i;
    // 673: mul r0.z, r0.z, r14.w
    let t467 = bitcast<f32>(r0i.z) * bitcast<f32>(r14i.w);
    r0i.z = bitcast<i32>(t467);
    // 674: mad r12.xyz, r12.xyzx, r7.w, r21.xyzx
    let t468 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * r7.www + r21.xyz;
    r12i.x = bitcast<i32>(t468.x);
    r12i.y = bitcast<i32>(t468.y);
    r12i.z = bitcast<i32>(t468.z);
    // 675: mul r12.xyz, r0.z, r12.xyzx
    let t469 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t469.x);
    r12i.y = bitcast<i32>(t469.y);
    r12i.z = bitcast<i32>(t469.z);
    // 676: mul r12.xyz, r8.y, r12.xyzx
    let t470 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t470.x);
    r12i.y = bitcast<i32>(t470.y);
    r12i.z = bitcast<i32>(t470.z);
    // 677: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t471 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t471.x;
    r21.y = t471.y;
    r21.z = t471.z;
    // 678: dp3 r0.z, r21.xyzx, r21.xyzx
    let t472 = dot(r21.xyz, r21.xyz);
    r0i.z = bitcast<i32>(t472);
    // 679: sqrt r0.z, r0.z
    let t473 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t473);
    // 680: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t474 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t474);
    // 681: max r0.z, r0.z, l(0.00000000e+00)
    let t475 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t475);
    // 682: mul r12.xyz, r0.z, r12.xyzx
    let t476 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t476.x);
    r12i.y = bitcast<i32>(t476.y);
    r12i.z = bitcast<i32>(t476.z);
    // 683: max r0.z, r13.w, r13.z
    let t477 = max(bitcast<f32>(r13i.w), bitcast<f32>(r13i.z));
    r0i.z = bitcast<i32>(t477);
    // 684: mul r12.xyz, r0.z, r12.xyzx
    let t478 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t478.x);
    r12i.y = bitcast<i32>(t478.y);
    r12i.z = bitcast<i32>(t478.z);
    // 685: mul_sat r12.xyz, r12.xyzx, cb0[7].xyzx
    let t479 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * ac_light_color().xyz);
    r12i.x = bitcast<i32>(t479.x);
    r12i.y = bitcast<i32>(t479.y);
    r12i.z = bitcast<i32>(t479.z);
    // 686: mul r21.xy, r8.x, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t480 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec2<f32>(-0.6, 0.8);
    r21.x = t480.x;
    r21.y = t480.y;
    // 687: mad r7.w, r8.x, l(6.70000017e-01), l(3.30000013e-01)
    r7.w = bitcast<f32>(r8i.x) * 0.67 + 0.33;
    // 688: dp3 r8.y, r5.xyzx, r1.xyzx
    let t481 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.y = bitcast<i32>(t481);
    // 689: add r13.w, -r8.y, l(1.00000000e+00)
    let t482 = (-bitcast<f32>(r8i.y)) + 1.0;
    r13i.w = bitcast<i32>(t482);
    // 690: max r13.w, r13.w, l(9.99999975e-05)
    let t483 = max(bitcast<f32>(r13i.w), 0.0001);
    r13i.w = bitcast<i32>(t483);
    // 691: mul r20.w, r13.w, r13.w
    r20.w = bitcast<f32>(r13i.w) * bitcast<f32>(r13i.w);
    // 692: mul r21.z, r13.w, r20.w
    r21.z = bitcast<f32>(r13i.w) * r20.w;
    // 693: mul r21.z, r21.z, l(2.50000000e-01)
    r21.z = r21.z * 0.25;
    // 694: min r4.x, r21.z, l(1.00000000e+00)
    let t484 = min(r21.z, 1.0);
    r4i.x = bitcast<i32>(t484);
    // 695: movc r21.z, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r21.z = select(0.25, 1.0, (select(0i, -1i, front) != i32(0i)));
    // 696: mul r4.xy, r4.xyxx, r21.z
    let t485 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * r21.zz;
    r4i.x = bitcast<i32>(t485.x);
    r4i.y = bitcast<i32>(t485.y);
    // 697: mul r21.zw, r4.xxxy, r7.w
    let t486 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * r7.ww;
    r21.z = t486.x;
    r21.w = t486.y;
    // 698: ge r22.x, r2.y, r2.z
    r22i.x = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 699: and r22.x, r22.x, l(1065353216)
    r22i.x = r22i.x & 1065353216i;
    // 700: mov r24.xy, r2.zyzz
    let t487 = r2.zy;
    r24.x = t487.x;
    r24.y = t487.y;
    // 701: mov r24.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t488 = vec2<f32>(-1.0, 0.6666667);
    r24.z = t488.x;
    r24.w = t488.y;
    // 702: add r25.xy, r2.yzyy, -r24.xyxx
    let t489 = r2.yz + (-r24.xy);
    r25.x = t489.x;
    r25.y = t489.y;
    // 703: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t490 = vec2<f32>(1.0, -1.0);
    r25.z = t490.x;
    r25.w = t490.y;
    // 704: mad r24.xyzw, r22.x, r25.xyzw, r24.xyzw
    r24 = vec4<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.x), bitcast<f32>(r22i.x), bitcast<f32>(r22i.x)) * r25.xyzw + r24.xyzw;
    // 705: ge r22.x, r2.x, r24.x
    r22i.x = select(i32(0i), i32(-1i), r2.x >= r24.x);
    // 706: and r22.x, r22.x, l(1065353216)
    r22i.x = r22i.x & 1065353216i;
    // 707: mov r25.xyz, r24.xywx
    let t491 = r24.xyw;
    r25.x = t491.x;
    r25.y = t491.y;
    r25.z = t491.z;
    // 708: mov r25.w, r2.x
    r25.w = r2.x;
    // 709: mov r24.xyw, r25.wywx
    let t492 = r25.wyx;
    r24.x = t492.x;
    r24.y = t492.y;
    r24.w = t492.z;
    // 710: add r24.xyzw, -r25.xyzw, r24.xyzw
    r24 = (-r25.xyzw) + r24.xyzw;
    // 711: mad r24.xyzw, r22.x, r24.xyzw, r25.xyzw
    r24 = vec4<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.x), bitcast<f32>(r22i.x), bitcast<f32>(r22i.x)) * r24.xyzw + r25.xyzw;
    // 712: min r22.x, r24.y, r24.w
    let t493 = min(r24.y, r24.w);
    r22i.x = bitcast<i32>(t493);
    // 713: add r22.x, -r22.x, r24.x
    let t494 = (-bitcast<f32>(r22i.x)) + r24.x;
    r22i.x = bitcast<i32>(t494);
    // 714: add r22.w, -r24.y, r24.w
    r22.w = (-r24.y) + r24.w;
    // 715: mad r23.w, r22.x, l(6.00000000e+00), l(1.00000001e-10)
    r23.w = bitcast<f32>(r22i.x) * 6.0 + 1.0e-10;
    // 716: div r22.w, r22.w, r23.w
    r22.w = r22.w / r23.w;
    // 717: add r22.w, r22.w, r24.z
    r22.w = r22.w + r24.z;
    // 718: add r23.w, r24.x, l(1.00000001e-10)
    r23.w = r24.x + 1.0e-10;
    // 719: div r22.x, r22.x, r23.w
    let t495 = bitcast<f32>(r22i.x) / r23.w;
    r22i.x = bitcast<i32>(t495);
    // 720: mul r23.w, r24.x, l(5.00000000e+01)
    r23.w = r24.x * 50.0;
    // 721: mov_sat r23.w, r23.w
    r23.w = saturate(r23.w);
    // 722: mad r24.y, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    r24.y = bitcast<f32>(r22i.x) * 0.5 + 0.5;
    // 723: mul r23.w, r23.w, r24.y
    r23.w = r23.w * r24.y;
    // 724: mad r24.x, r24.x, l(-4.00000006e-01), l(1.20000005e+00)
    r24.x = r24.x * -0.4 + 1.2;
    // 725: mul_sat r23.w, r23.w, r24.x
    r23.w = saturate(r23.w * r24.x);
    // 726: add r24.xyz, |r22.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t496 = abs(r22.www) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r24.x = t496.x;
    r24.y = t496.y;
    r24.z = t496.z;
    // 727: frc r24.xyz, r24.xyzx
    let t497 = fract(r24.xyz);
    r24.x = t497.x;
    r24.y = t497.y;
    r24.z = t497.z;
    // 728: mad r24.xyz, r24.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t498 = r24.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r24.x = t498.x;
    r24.y = t498.y;
    r24.z = t498.z;
    // 729: add_sat r24.xyz, |r24.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t499 = saturate(abs(r24.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r24.x = t499.x;
    r24.y = t499.y;
    r24.z = t499.z;
    // 730: add r24.xyz, r24.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t500 = r24.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r24.x = t500.x;
    r24.y = t500.y;
    r24.z = t500.z;
    // 731: mad r24.xyz, r23.w, r24.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t501 = r23.www * r24.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r24.x = t501.x;
    r24.y = t501.y;
    r24.z = t501.z;
    // 732: add_sat r22.x, r22.x, r22.x
    let t502 = saturate(bitcast<f32>(r22i.x) + bitcast<f32>(r22i.x));
    r22i.x = bitcast<i32>(t502);
    // 733: mad r24.xyz, r24.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t503 = r24.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r24.x = t503.x;
    r24.y = t503.y;
    r24.z = t503.z;
    // 734: mad r24.xyz, r22.x, r24.xyzx, -r18.yzwy
    let t504 = vec3<f32>(bitcast<f32>(r22i.x), bitcast<f32>(r22i.x), bitcast<f32>(r22i.x)) * r24.xyz + (-r18.yzw);
    r24.x = t504.x;
    r24.y = t504.y;
    r24.z = t504.z;
    // 735: mad r22.xw, r18.x, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, -8.99999976e-01), l(4.00000006e-01, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t505 = r18.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22i.x = bitcast<i32>(t505.x);
    r22.w = t505.y;
    // 736: add r6.w, r6.w, r19.w
    r6.w = r6.w + r19.w;
    // 737: add r23.w, -r22.x, l(1.00000000e+00)
    r23.w = (-bitcast<f32>(r22i.x)) + 1.0;
    // 738: mul r6.w, r6.w, r23.w
    r6.w = r6.w * r23.w;
    // 739: add r19.w, r19.w, r19.w
    r19.w = r19.w + r19.w;
    // 740: div r6.w, r6.w, r19.w
    r6.w = r6.w / r19.w;
    // 741: add_sat r6.w, r6.w, r22.x
    r6.w = saturate(r6.w + bitcast<f32>(r22i.x));
    // 742: min r6.w, r18.x, r6.w
    r6.w = min(r18.x, r6.w);
    // 743: add r24.xyz, r24.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t506 = r24.xyz + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r24.x = t506.x;
    r24.y = t506.y;
    r24.z = t506.z;
    // 744: mad r24.xyz, r6.w, r24.xyzx, r18.yzwy
    let t507 = r6.www * r24.xyz + r18.yzw;
    r24.x = t507.x;
    r24.y = t507.y;
    r24.z = t507.z;
    // 745: dp2 r6.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    r6.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z)));
    // 746: dp3 r19.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r19.w = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 747: mad r21.x, r8.w, l(-5.00000000e-01), r21.x
    r21.x = bitcast<f32>(r8i.w) * -0.5 + r21.x;
    // 748: add r6.w, r6.w, r21.x
    r6.w = r6.w + r21.x;
    // 749: add r6.w, r6.w, l(3.00000012e-01)
    r6.w = r6.w + 0.3;
    // 750: add r25.xyz, -r24.xyzx, r19.w
    let t508 = (-r24.xyz) + r19.www;
    r25.x = t508.x;
    r25.y = t508.y;
    r25.z = t508.z;
    // 751: mad r24.xyz, r6.w, r25.xyzx, r24.xyzx
    let t509 = r6.www * r25.xyz + r24.xyz;
    r24.x = t509.x;
    r24.y = t509.y;
    r24.z = t509.z;
    // 752: mov r5.w, l(1.00000000e+00)
    r5.w = 1.0;
    // 753: dp4 r25.x, cb2[25].xyzw, r5.xyzw
    r25.x = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    // 754: dp4 r25.y, cb2[26].xyzw, r5.xyzw
    r25.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    // 755: dp4 r25.z, cb2[27].xyzw, r5.xyzw
    r25.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    // 756: mul r26.xyzw, r5.yzzx, r5.xyzz
    r26 = vec4<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.x)) * vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z));
    // 757: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 758: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 759: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 760: mul r5.w, r5.y, r5.y
    r5.w = bitcast<f32>(r5i.y) * bitcast<f32>(r5i.y);
    // 761: mad r5.w, r5.x, r5.x, -r5.w
    r5.w = bitcast<f32>(r5i.x) * bitcast<f32>(r5i.x) + (-r5.w);
    // 762: mad r26.xyz, cb2[31].xyzx, r5.w, r27.xyzx
    let t510 = ac_sh(6).xyz * r5.www + r27.xyz;
    r26.x = t510.x;
    r26.y = t510.y;
    r26.z = t510.z;
    // 763: add r25.xyz, r25.xyzx, r26.xyzx
    let t511 = r25.xyz + r26.xyz;
    r25.x = t511.x;
    r25.y = t511.y;
    r25.z = t511.z;
    // 764: max r25.xyz, r25.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t512 = max(r25.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r25.x = t512.x;
    r25.y = t512.y;
    r25.z = t512.z;
    // 765: dp3 r5.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(r25.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 766: add r26.xyz, -r25.xyzx, r5.w
    let t513 = (-r25.xyz) + r5.www;
    r26.x = t513.x;
    r26.y = t513.y;
    r26.z = t513.z;
    // 767: mad_sat r25.xyz, r26.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r25.xyzx
    let t514 = saturate(r26.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r25.xyz);
    r25.x = t514.x;
    r25.y = t514.y;
    r25.z = t514.z;
    // 768: max r5.w, r15.x, l(7.50000000e-01)
    r5.w = max(bitcast<f32>(r15i.x), 0.75);
    // 769: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 770: max r16.xzw, r16.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t515 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r16i.x = bitcast<i32>(t515.x);
    r16i.z = bitcast<i32>(t515.y);
    r16i.w = bitcast<i32>(t515.z);
    // 771: min r16.xzw, r16.xxzw, l(9.90000000e+01, 0.00000000e+00, 9.90000000e+01, 9.90000000e+01)
    let t516 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r16i.x = bitcast<i32>(t516.x);
    r16i.z = bitcast<i32>(t516.y);
    r16i.w = bitcast<i32>(t516.z);
    // 772: add r15.xyz, r15.yzwy, r16.xzwx
    let t517 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r15i.x = bitcast<i32>(t517.x);
    r15i.y = bitcast<i32>(t517.y);
    r15i.z = bitcast<i32>(t517.z);
    // 773: max r6.w, r15.y, r15.x
    r6.w = max(bitcast<f32>(r15i.y), bitcast<f32>(r15i.x));
    // 774: max r6.w, r15.z, r6.w
    r6.w = max(bitcast<f32>(r15i.z), r6.w);
    // 775: min r6.w, r6.w, l(2.09999990e+00)
    r6.w = min(r6.w, 2.1);
    // 776: add r6.w, r6.w, l(-1.00000000e+00)
    r6.w = r6.w + -1.0;
    // 777: mad r6.w, r6.w, l(4.54545438e-01), l(5.00000000e-01)
    r6.w = r6.w * 0.45454544 + 0.5;
    // 778: max r6.w, r6.w, l(5.00000000e-01)
    r6.w = max(r6.w, 0.5);
    // 779: mad r15.xyz, r25.xyzx, r5.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t518 = r25.xyz * r5.www + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.x = bitcast<i32>(t518.x);
    r15i.y = bitcast<i32>(t518.y);
    r15i.z = bitcast<i32>(t518.z);
    // 780: mad r15.xyz, r6.w, r15.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t519 = r6.www * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r15i.x = bitcast<i32>(t519.x);
    r15i.y = bitcast<i32>(t519.y);
    r15i.z = bitcast<i32>(t519.z);
    // 781: add r5.w, -r22.y, r22.z
    r5.w = (-r22.y) + r22.z;
    // 782: mad r16.xzw, r15.xxyz, r5.w, r22.y
    let t520 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r5.www + r22.yyy;
    r16i.x = bitcast<i32>(t520.x);
    r16i.z = bitcast<i32>(t520.y);
    r16i.w = bitcast<i32>(t520.z);
    // 783: mul r22.xyz, r4.z, r9.xyzx
    let t521 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r22i.x = bitcast<i32>(t521.x);
    r22.y = t521.y;
    r22.z = t521.z;
    // 784: max r5.w, r22.y, r22.x
    r5.w = max(r22.y, bitcast<f32>(r22i.x));
    // 785: max r5.w, r22.z, r5.w
    r5.w = max(r22.z, r5.w);
    // 786: mul r5.w, r4.z, r5.w
    r5.w = bitcast<f32>(r4i.z) * r5.w;
    // 787: max r5.w, r5.w, l(0.00000000e+00)
    r5.w = max(r5.w, 0.0);
    // 788: min r5.w, r5.w, l(2.00000000e+00)
    r5.w = min(r5.w, 2.0);
    // 789: mad r22.xyz, r24.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t522 = r24.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r22i.x = bitcast<i32>(t522.x);
    r22.y = t522.y;
    r22.z = t522.z;
    // 790: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 791: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    r5.w = r5.w * 0.25 + 0.5;
    // 792: add r24.xyz, r16.xzwx, -r22.xyzx
    let t523 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + (-vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z));
    r24.x = t523.x;
    r24.y = t523.y;
    r24.z = t523.z;
    // 793: mad r22.xyz, r5.w, r24.xyzx, r22.xyzx
    let t524 = r5.www * r24.xyz + vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z);
    r22i.x = bitcast<i32>(t524.x);
    r22.y = t524.y;
    r22.z = t524.z;
    // 794: mad r4.xy, -r7.w, r4.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t525 = (-r7.ww) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(1.0, 1.0);
    r4i.x = bitcast<i32>(t525.x);
    r4i.y = bitcast<i32>(t525.y);
    // 795: mad r24.xy, r8.w, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t526 = vec2<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r24.x = t526.x;
    r24.y = t526.y;
    // 796: add r5.w, -r24.x, l(1.00000000e+00)
    r5.w = (-r24.x) + 1.0;
    // 797: mad r15.xyz, r15.xyzx, r5.w, r24.x
    let t527 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r5.www + r24.xxx;
    r15i.x = bitcast<i32>(t527.x);
    r15i.y = bitcast<i32>(t527.y);
    r15i.z = bitcast<i32>(t527.z);
    // 798: dp3 r5.w, r15.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 799: add r24.xzw, -r15.xxyz, r5.w
    let t528 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + r5.www;
    r24.x = t528.x;
    r24.z = t528.y;
    r24.w = t528.z;
    // 800: mad_sat r15.xyz, r24.y, r24.xzwx, r15.xyzx
    let t529 = saturate(r24.yyy * r24.xzw + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t529.x);
    r15i.y = bitcast<i32>(t529.y);
    r15i.z = bitcast<i32>(t529.z);
    // 801: mul r5.w, r18.x, r7.y
    r5.w = r18.x * bitcast<f32>(r7i.y);
    // 802: mul r5.w, r8.x, r5.w
    r5.w = bitcast<f32>(r8i.x) * r5.w;
    // 803: mul r6.w, r5.w, l(7.50000000e-01)
    r6.w = r5.w * 0.75;
    // 804: mad r5.w, -r5.w, l(7.50000000e-01), l(1.00000000e+00)
    r5.w = (-r5.w) * 0.75 + 1.0;
    // 805: add r7.y, -r7.y, l(1.00000000e+00)
    let t530 = (-bitcast<f32>(r7i.y)) + 1.0;
    r7i.y = bitcast<i32>(t530);
    // 806: add r7.w, r12.w, r7.y
    r7.w = bitcast<f32>(r12i.w) + bitcast<f32>(r7i.y);
    // 807: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 808: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 809: mad r7.w, r21.y, r7.w, l(1.00000000e+00)
    r7.w = r21.y * r7.w + 1.0;
    // 810: mad r8.w, r9.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t531 = bitcast<f32>(r9i.w) * -0.7 + 1.0;
    r8i.w = bitcast<i32>(t531);
    // 811: min r7.w, r7.w, r8.w
    r7.w = min(r7.w, bitcast<f32>(r8i.w));
    // 812: mul r7.w, r18.x, r7.w
    r7.w = r18.x * r7.w;
    // 813: add r24.xyz, -r22.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t532 = (-vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r24.x = t532.x;
    r24.y = t532.y;
    r24.z = t532.z;
    // 814: mad r24.xyz, r7.w, r24.xyzx, r22.xyzx
    let t533 = r7.www * r24.xyz + vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z);
    r24.x = t533.x;
    r24.y = t533.y;
    r24.z = t533.z;
    // 815: mov_sat r16.xyzw, r16.xyzw
    let t534 = saturate(vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
    r16i.x = bitcast<i32>(t534.x);
    r16i.y = bitcast<i32>(t534.y);
    r16i.z = bitcast<i32>(t534.z);
    r16i.w = bitcast<i32>(t534.w);
    // 816: add r19.xyz, r19.xyzx, -r20.xyzx
    let t535 = r19.xyz + (-r20.xyz);
    r19.x = t535.x;
    r19.y = t535.y;
    r19.z = t535.z;
    // 817: mad r19.xyz, r13.z, r19.xyzx, r20.xyzx
    let t536 = vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.z), bitcast<f32>(r13i.z)) * r19.xyz + r20.xyz;
    r19.x = t536.x;
    r19.y = t536.y;
    r19.z = t536.z;
    // 818: max r7.w, r17.y, r17.x
    r7.w = max(r17.y, r17.x);
    // 819: max r7.w, r17.z, r7.w
    r7.w = max(bitcast<f32>(r17i.z), r7.w);
    // 820: min r17.xy, r7.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t537 = min(r7.ww, vec2<f32>(10.0, 7.0));
    r17.x = t537.x;
    r17.y = t537.y;
    // 821: mad r19.xyz, r16.xzwx, r22.w, r19.xyzx
    let t538 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * r22.www + r19.xyz;
    r19.x = t538.x;
    r19.y = t538.y;
    r19.z = t538.z;
    // 822: dp3 r7.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 823: add r8.w, r17.x, l(-1.00000000e+00)
    let t539 = r17.x + -1.0;
    r8i.w = bitcast<i32>(t539);
    // 824: add r25.xyz, -r19.xyzx, r7.w
    let t540 = (-r19.xyz) + r7.www;
    r25.x = t540.x;
    r25.y = t540.y;
    r25.z = t540.z;
    // 825: mad r25.xyz, -r8.w, r25.xyzx, r19.xyzx
    let t541 = (-vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w))) * r25.xyz + r19.xyz;
    r25.x = t541.x;
    r25.y = t541.y;
    r25.z = t541.z;
    // 826: min r4.z, r4.z, l(1.00000000e+00)
    let t542 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t542);
    // 827: dp3 r7.w, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 828: add r26.xyz, -r20.xyzx, r7.w
    let t543 = (-r20.xyz) + r7.www;
    r26.x = t543.x;
    r26.y = t543.y;
    r26.z = t543.z;
    // 829: mad r26.xyz, r4.z, r26.xyzx, r20.xyzx
    let t544 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r26.xyz + r20.xyz;
    r26.x = t544.x;
    r26.y = t544.y;
    r26.z = t544.z;
    // 830: dp2 r4.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    let t545 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z)));
    r4i.z = bitcast<i32>(t545);
    // 831: add r7.w, r16.y, r17.y
    r7.w = bitcast<f32>(r16i.y) + r17.y;
    // 832: add r4.z, r4.z, r7.w
    let t546 = bitcast<f32>(r4i.z) + r7.w;
    r4i.z = bitcast<i32>(t546);
    // 833: add r4.z, r4.z, l(-8.00000012e-01)
    let t547 = bitcast<f32>(r4i.z) + -0.8;
    r4i.z = bitcast<i32>(t547);
    // 834: mad r4.z, r4.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t548 = bitcast<f32>(r4i.z) * -0.16129033 + 1.0;
    r4i.z = bitcast<i32>(t548);
    // 835: max r4.z, r4.z, l(3.30000013e-01)
    let t549 = max(bitcast<f32>(r4i.z), 0.33);
    r4i.z = bitcast<i32>(t549);
    // 836: min r4.z, r4.z, l(1.00000000e+00)
    let t550 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t550);
    // 837: dp3 r7.w, r9.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r7.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.8, 1.0, 0.6));
    // 838: add r9.xyz, r16.xzwx, r26.xyzx
    let t551 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + r26.xyz;
    r9i.x = bitcast<i32>(t551.x);
    r9i.y = bitcast<i32>(t551.y);
    r9i.z = bitcast<i32>(t551.z);
    // 839: mul_sat r9.xyz, r4.z, r9.xyzx
    let t552 = saturate(vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t552.x);
    r9i.y = bitcast<i32>(t552.y);
    r9i.z = bitcast<i32>(t552.z);
    // 840: mul r4.z, r18.x, r16.y
    let t553 = r18.x * bitcast<f32>(r16i.y);
    r4i.z = bitcast<i32>(t553);
    // 841: mul_sat r4.z, r7.w, r4.z
    let t554 = saturate(r7.w * bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t554);
    // 842: add r16.xyz, -r9.xyzx, r18.yzwy
    let t555 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + r18.yzw;
    r16i.x = bitcast<i32>(t555.x);
    r16i.y = bitcast<i32>(t555.y);
    r16i.z = bitcast<i32>(t555.z);
    // 843: mad r9.xyw, r4.z, r16.yzyx, r9.yzyx
    let t556 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)) + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.x));
    r9i.x = bitcast<i32>(t556.x);
    r9i.y = bitcast<i32>(t556.y);
    r9i.w = bitcast<i32>(t556.z);
    // 844: ge r4.z, r9.x, r9.y
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r9i.x) >= bitcast<f32>(r9i.y));
    // 845: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 846: mov r16.xy, r9.yxyy
    let t557 = r9i.yx;
    r16i.x = t557.x;
    r16i.y = t557.y;
    // 847: mov r16.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t558 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r16i.z = t558.x;
    r16i.w = t558.y;
    // 848: add r26.xy, r9.xyxx, -r16.xyxx
    let t559 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + (-vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)));
    r26.x = t559.x;
    r26.y = t559.y;
    // 849: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t560 = vec2<f32>(1.0, -1.0);
    r26.z = t560.x;
    r26.w = t560.y;
    // 850: mad r16.xyzw, r4.z, r26.xyzw, r16.xyzw
    let t561 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r16i.x = bitcast<i32>(t561.x);
    r16i.y = bitcast<i32>(t561.y);
    r16i.z = bitcast<i32>(t561.z);
    r16i.w = bitcast<i32>(t561.w);
    // 851: ge r4.z, r9.w, r16.x
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r9i.w) >= bitcast<f32>(r16i.x));
    // 852: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 853: mov r9.xyz, r16.xywx
    let t562 = r16i.xyw;
    r9i.x = t562.x;
    r9i.y = t562.y;
    r9i.z = t562.z;
    // 854: mov r16.xyw, r9.wywx
    let t563 = r9i.wyx;
    r16i.x = t563.x;
    r16i.y = t563.y;
    r16i.w = t563.z;
    // 855: add r16.xyzw, -r9.xyzw, r16.xyzw
    let t564 = (-vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w))) + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r16i.x = bitcast<i32>(t564.x);
    r16i.y = bitcast<i32>(t564.y);
    r16i.z = bitcast<i32>(t564.z);
    r16i.w = bitcast<i32>(t564.w);
    // 856: mad r9.xyzw, r4.z, r16.xyzw, r9.xyzw
    let t565 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t565.x);
    r9i.y = bitcast<i32>(t565.y);
    r9i.z = bitcast<i32>(t565.z);
    r9i.w = bitcast<i32>(t565.w);
    // 857: min r4.z, r9.y, r9.w
    let t566 = min(bitcast<f32>(r9i.y), bitcast<f32>(r9i.w));
    r4i.z = bitcast<i32>(t566);
    // 858: add r4.z, -r4.z, r9.x
    let t567 = (-bitcast<f32>(r4i.z)) + bitcast<f32>(r9i.x);
    r4i.z = bitcast<i32>(t567);
    // 859: add r7.w, -r9.y, r9.w
    r7.w = (-bitcast<f32>(r9i.y)) + bitcast<f32>(r9i.w);
    // 860: mad r8.w, r4.z, l(6.00000000e+00), l(1.00000001e-10)
    let t568 = bitcast<f32>(r4i.z) * 6.0 + 1.0e-10;
    r8i.w = bitcast<i32>(t568);
    // 861: div r7.w, r7.w, r8.w
    r7.w = r7.w / bitcast<f32>(r8i.w);
    // 862: add r7.w, r7.w, r9.z
    r7.w = r7.w + bitcast<f32>(r9i.z);
    // 863: add r8.w, r9.x, l(1.00000001e-10)
    let t569 = bitcast<f32>(r9i.x) + 1.0e-10;
    r8i.w = bitcast<i32>(t569);
    // 864: div r4.z, r4.z, r8.w
    let t570 = bitcast<f32>(r4i.z) / bitcast<f32>(r8i.w);
    r4i.z = bitcast<i32>(t570);
    // 865: ge r8.w, r19.y, r19.z
    r8i.w = select(i32(0i), i32(-1i), r19.y >= r19.z);
    // 866: and r8.w, r8.w, l(1065353216)
    r8i.w = r8i.w & 1065353216i;
    // 867: add r9.y, -r19.z, r19.y
    let t571 = (-r19.z) + r19.y;
    r9i.y = bitcast<i32>(t571);
    // 868: mad r8.w, r8.w, r9.y, r19.z
    let t572 = bitcast<f32>(r8i.w) * bitcast<f32>(r9i.y) + r19.z;
    r8i.w = bitcast<i32>(t572);
    // 869: ge r9.y, r19.x, r8.w
    r9i.y = select(i32(0i), i32(-1i), r19.x >= bitcast<f32>(r8i.w));
    // 870: and r9.y, r9.y, l(1065353216)
    r9i.y = r9i.y & 1065353216i;
    // 871: add r9.z, -r8.w, r19.x
    let t573 = (-bitcast<f32>(r8i.w)) + r19.x;
    r9i.z = bitcast<i32>(t573);
    // 872: mad r8.w, r9.y, r9.z, r8.w
    let t574 = bitcast<f32>(r9i.y) * bitcast<f32>(r9i.z) + bitcast<f32>(r8i.w);
    r8i.w = bitcast<i32>(t574);
    // 873: min r8.w, r9.x, r8.w
    let t575 = min(bitcast<f32>(r9i.x), bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t575);
    // 874: add r9.xyz, |r7.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t576 = abs(r7.www) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r9i.x = bitcast<i32>(t576.x);
    r9i.y = bitcast<i32>(t576.y);
    r9i.z = bitcast<i32>(t576.z);
    // 875: frc r9.xyz, r9.xyzx
    let t577 = fract(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t577.x);
    r9i.y = bitcast<i32>(t577.y);
    r9i.z = bitcast<i32>(t577.z);
    // 876: mad r9.xyz, r9.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t578 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r9i.x = bitcast<i32>(t578.x);
    r9i.y = bitcast<i32>(t578.y);
    r9i.z = bitcast<i32>(t578.z);
    // 877: add_sat r9.xyz, |r9.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t579 = saturate(abs(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r9i.x = bitcast<i32>(t579.x);
    r9i.y = bitcast<i32>(t579.y);
    r9i.z = bitcast<i32>(t579.z);
    // 878: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t580 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t580.x);
    r9i.y = bitcast<i32>(t580.y);
    r9i.z = bitcast<i32>(t580.z);
    // 879: mad r9.xyz, r4.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t581 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t581.x);
    r9i.y = bitcast<i32>(t581.y);
    r9i.z = bitcast<i32>(t581.z);
    // 880: min r1.w, r1.w, l(1.00000000e+00)
    let t582 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t582);
    // 881: mul r4.z, r13.x, l(5.00000000e-01)
    let t583 = bitcast<f32>(r13i.x) * 0.5;
    r4i.z = bitcast<i32>(t583);
    // 882: max r4.z, r4.z, l(0.00000000e+00)
    let t584 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t584);
    // 883: min r4.z, r4.z, l(5.00000000e-01)
    let t585 = min(bitcast<f32>(r4i.z), 0.5);
    r4i.z = bitcast<i32>(t585);
    // 884: mad_sat r7.w, r8.z, l(-5.00000000e-01), l(1.00000000e+00)
    r7.w = saturate(bitcast<f32>(r8i.z) * -0.5 + 1.0);
    // 885: add r1.w, r1.w, -r7.w
    let t586 = bitcast<f32>(r1i.w) + (-r7.w);
    r1i.w = bitcast<i32>(t586);
    // 886: mad_sat r1.w, r4.z, r1.w, r7.w
    let t587 = saturate(bitcast<f32>(r4i.z) * bitcast<f32>(r1i.w) + r7.w);
    r1i.w = bitcast<i32>(t587);
    // 887: mov_sat r13.x, r13.x
    let t588 = saturate(bitcast<f32>(r13i.x));
    r13i.x = bitcast<i32>(t588);
    // 888: mul r4.z, r13.x, r13.y
    let t589 = bitcast<f32>(r13i.x) * bitcast<f32>(r13i.y);
    r4i.z = bitcast<i32>(t589);
    // 889: max r1.w, r1.w, r4.z
    let t590 = max(bitcast<f32>(r1i.w), bitcast<f32>(r4i.z));
    r1i.w = bitcast<i32>(t590);
    // 890: mad r9.xyz, r8.w, r9.xyzx, -r25.xyzx
    let t591 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + (-r25.xyz);
    r9i.x = bitcast<i32>(t591.x);
    r9i.y = bitcast<i32>(t591.y);
    r9i.z = bitcast<i32>(t591.z);
    // 891: mad r9.xyz, r1.w, r9.xyzx, r25.xyzx
    let t592 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r25.xyz;
    r9i.x = bitcast<i32>(t592.x);
    r9i.y = bitcast<i32>(t592.y);
    r9i.z = bitcast<i32>(t592.z);
    // 892: mad r1.w, r14.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t593 = bitcast<f32>(r14i.z) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t593);
    // 893: add_sat r4.z, r14.x, l(2.00000003e-01)
    let t594 = saturate(bitcast<f32>(r14i.x) + 0.2);
    r4i.z = bitcast<i32>(t594);
    // 894: add r4.z, r1.w, r4.z
    let t595 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t595);
    // 895: mul r4.z, r4.z, l(-4.00000006e-01)
    let t596 = bitcast<f32>(r4i.z) * -0.4;
    r4i.z = bitcast<i32>(t596);
    // 896: add r1.w, r1.w, r1.w
    let t597 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t597);
    // 897: div r1.w, r4.z, r1.w
    let t598 = bitcast<f32>(r4i.z) / bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t598);
    // 898: add_sat r1.w, r1.w, l(4.00000006e-01)
    let t599 = saturate(bitcast<f32>(r1i.w) + 0.4);
    r1i.w = bitcast<i32>(t599);
    // 899: mul r1.w, r7.z, r1.w
    let t600 = bitcast<f32>(r7i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t600);
    // 900: mul r1.w, r14.w, r1.w
    let t601 = bitcast<f32>(r14i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t601);
    // 901: mul r1.w, r8.x, r1.w
    let t602 = bitcast<f32>(r8i.x) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t602);
    // 902: mul r1.w, r17.w, r1.w
    let t603 = bitcast<f32>(r17i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t603);
    // 903: mul r4.z, r0.z, r1.w
    let t604 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w);
    r4i.z = bitcast<i32>(t604);
    // 904: mad r8.xzw, r18.yyzw, r21.z, r4.x
    let t605 = r18.yzw * r21.zzz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r8i.x = bitcast<i32>(t605.x);
    r8i.z = bitcast<i32>(t605.y);
    r8i.w = bitcast<i32>(t605.z);
    // 905: mad r13.xyz, r22.xyzx, r21.w, r4.y
    let t606 = vec3<f32>(bitcast<f32>(r22i.x), r22.y, r22.z) * r21.www + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y));
    r13i.x = bitcast<i32>(t606.x);
    r13i.y = bitcast<i32>(t606.y);
    r13i.z = bitcast<i32>(t606.z);
    // 906: mul r8.xzw, r8.xxzw, r13.xxyz
    let t607 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r8i.x = bitcast<i32>(t607.x);
    r8i.z = bitcast<i32>(t607.y);
    r8i.w = bitcast<i32>(t607.z);
    // 907: mad r13.xyz, r15.xyzx, r6.w, r5.w
    let t608 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r6.www + r5.www;
    r13i.x = bitcast<i32>(t608.x);
    r13i.y = bitcast<i32>(t608.y);
    r13i.z = bitcast<i32>(t608.z);
    // 908: mul r8.xzw, r8.xxzw, r13.xxyz
    let t609 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r8i.x = bitcast<i32>(t609.x);
    r8i.z = bitcast<i32>(t609.y);
    r8i.w = bitcast<i32>(t609.z);
    // 909: mul r8.xzw, r24.xxyz, r8.xxzw
    let t610 = r24.xyz * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t610.x);
    r8i.z = bitcast<i32>(t610.y);
    r8i.w = bitcast<i32>(t610.z);
    // 910: mad r8.xzw, r8.xxzw, r9.xxyz, r23.xxyz
    let t611 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r23.xyz;
    r8i.x = bitcast<i32>(t611.x);
    r8i.z = bitcast<i32>(t611.y);
    r8i.w = bitcast<i32>(t611.z);
    // 911: lt r4.x, l(5.00000000e-01), r4.z
    r4i.x = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r4i.z));
    // 912: mad r0.z, r1.w, r0.z, l(-5.00000000e-01)
    let t612 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z) + -0.5;
    r0i.z = bitcast<i32>(t612);
    // 913: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t613 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t613);
    // 914: add r9.xyz, -r20.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t614 = (-r20.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t614.x);
    r9i.y = bitcast<i32>(t614.y);
    r9i.z = bitcast<i32>(t614.z);
    // 915: mad r9.xyz, -r0.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t615 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t615.x);
    r9i.y = bitcast<i32>(t615.y);
    r9i.z = bitcast<i32>(t615.z);
    // 916: add r0.z, r4.z, r4.z
    let t616 = bitcast<f32>(r4i.z) + bitcast<f32>(r4i.z);
    r0i.z = bitcast<i32>(t616);
    // 917: mul r13.xyz, r20.xyzx, r0.z
    let t617 = r20.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r13i.x = bitcast<i32>(t617.x);
    r13i.y = bitcast<i32>(t617.y);
    r13i.z = bitcast<i32>(t617.z);
    // 918: movc_sat r4.xyz, r4.x, r9.xyzx, r13.xyzx
    let t618 = saturate(select(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), (r4i.xxx != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t618.x);
    r4i.y = bitcast<i32>(t618.y);
    r4i.z = bitcast<i32>(t618.z);
    // 919: mad r4.xyz, r6.xyzx, r8.xzwx, r4.xyzx
    let t619 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t619.x);
    r4i.y = bitcast<i32>(t619.y);
    r4i.z = bitcast<i32>(t619.z);
    // 920: add r4.xyz, r4.xyzx, r12.xyzx
    let t620 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r4i.x = bitcast<i32>(t620.x);
    r4i.y = bitcast<i32>(t620.y);
    r4i.z = bitcast<i32>(t620.z);
    // 921: min r0.z, r12.w, l(1.00000000e+00)
    let t621 = min(bitcast<f32>(r12i.w), 1.0);
    r0i.z = bitcast<i32>(t621);
    // 922: max r0.z, r0.z, l(9.80000019e-01)
    let t622 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t622);
    // 923: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t623 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t623.x);
    r4i.y = bitcast<i32>(t623.y);
    r4i.z = bitcast<i32>(t623.z);
    // 924: min r4.xyz, r0.z, r4.xyzx
    let t624 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = bitcast<i32>(t624.x);
    r4i.y = bitcast<i32>(t624.y);
    r4i.z = bitcast<i32>(t624.z);
    // 925: mad r6.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r10.xyzx
    let t625 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r10.xyz;
    r6i.x = bitcast<i32>(t625.x);
    r6i.y = bitcast<i32>(t625.y);
    r6i.z = bitcast<i32>(t625.z);
    // 926: dp3 r0.z, r6.xyzx, r6.xyzx
    let t626 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r0i.z = bitcast<i32>(t626);
    // 927: max r0.z, r0.z, l(1.17549435e-38)
    let t627 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t627);
    // 928: rsq r0.z, r0.z
    let t628 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t628);
    // 929: mul r6.xyz, r0.z, r6.xyzx
    let t629 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t629.x);
    r6i.y = bitcast<i32>(t629.y);
    r6i.z = bitcast<i32>(t629.z);
    // 930: dp3 r0.z, -r6.xyzx, r1.xyzx
    let t630 = dot((-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t630);
    // 931: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t631 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t631);
    // 932: add r6.xyz, r1.w, -cb0[7].xyzx
    let t632 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-ac_light_color().xyz);
    r6i.x = bitcast<i32>(t632.x);
    r6i.y = bitcast<i32>(t632.y);
    r6i.z = bitcast<i32>(t632.z);
    // 933: mad_sat r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t633 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r6i.x = bitcast<i32>(t633.x);
    r6i.y = bitcast<i32>(t633.y);
    r6i.z = bitcast<i32>(t633.z);
    // 934: mad r3.xyz, r3.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t634 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r3i.x = bitcast<i32>(t634.x);
    r3i.y = bitcast<i32>(t634.y);
    r3i.z = bitcast<i32>(t634.z);
    // 935: dp3 r1.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t635 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t635);
    // 936: add r8.xzw, -r3.xxyz, r1.w
    let t636 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r8i.x = bitcast<i32>(t636.x);
    r8i.z = bitcast<i32>(t636.y);
    r8i.w = bitcast<i32>(t636.z);
    // 937: add_sat r3.xyz, r3.xyzx, -r8.xzwx
    let t637 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w))));
    r3i.x = bitcast<i32>(t637.x);
    r3i.y = bitcast<i32>(t637.y);
    r3i.z = bitcast<i32>(t637.z);
    // 938: dp3 r1.w, v9.xyzx, r1.xyzx
    let t638 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t638);
    // 939: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t639 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t639);
    // 940: mul r0.z, r0.z, cb4[19].w
    let t640 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t640);
    // 941: mul r6.xyz, r6.xyzx, r0.z
    let t641 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r6i.x = bitcast<i32>(t641.x);
    r6i.y = bitcast<i32>(t641.y);
    r6i.z = bitcast<i32>(t641.z);
    // 942: mul r3.xyz, r3.xyzx, r6.xyzx
    let t642 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t642.x);
    r3i.y = bitcast<i32>(t642.y);
    r3i.z = bitcast<i32>(t642.z);
    // 943: max r0.z, r8.y, r1.w
    let t643 = max(bitcast<f32>(r8i.y), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t643);
    // 944: add r0.z, r0.z, l(5.00000000e-01)
    let t644 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t644);
    // 945: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t645 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t645);
    // 946: mul r0.z, r0.z, r10.w
    let t646 = bitcast<f32>(r0i.z) * r10.w;
    r0i.z = bitcast<i32>(t646);
    // 947: mad r3.xyz, r3.xyzx, r0.z, r4.xyzx
    let t647 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t647.x);
    r3i.y = bitcast<i32>(t647.y);
    r3i.z = bitcast<i32>(t647.z);
    // 948: mad r0.z, cb4[19].x, l(8.00000012e-01), l(2.00000003e-01)
    let t648 = m.ext[19].x * 0.8 + 0.2;
    r0i.z = bitcast<i32>(t648);
    // 949: add r4.xyz, -r2.xyzx, cb4[16].xyzx
    let t649 = (-r2.xyz) + m.ext[16].xyz;
    r4i.x = bitcast<i32>(t649.x);
    r4i.y = bitcast<i32>(t649.y);
    r4i.z = bitcast<i32>(t649.z);
    // 950: mad r4.xyz, r0.z, r4.xyzx, r2.xyzx
    let t650 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r2.xyz;
    r4i.x = bitcast<i32>(t650.x);
    r4i.y = bitcast<i32>(t650.y);
    r4i.z = bitcast<i32>(t650.z);
    // 951: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t651 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t651.x);
    r4i.y = bitcast<i32>(t651.y);
    r4i.z = bitcast<i32>(t651.z);
    // 952: min r4.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t652 = min(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r4i.x = bitcast<i32>(t652.x);
    r4i.y = bitcast<i32>(t652.y);
    r4i.z = bitcast<i32>(t652.z);
    // 953: add r6.xyz, r3.xyzx, -r4.xyzx
    let t653 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r6i.x = bitcast<i32>(t653.x);
    r6i.y = bitcast<i32>(t653.y);
    r6i.z = bitcast<i32>(t653.z);
    // 954: mad r6.xyz, r4.w, r6.xyzx, r4.xyzx
    let t654 = r4.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t654.x);
    r6i.y = bitcast<i32>(t654.y);
    r6i.z = bitcast<i32>(t654.z);
    // 955: add r6.xyz, -r3.xyzx, r6.xyzx
    let t655 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t655.x);
    r6i.y = bitcast<i32>(t655.y);
    r6i.z = bitcast<i32>(t655.z);
    // 956: mad r3.xyz, cb4[19].y, r6.xyzx, r3.xyzx
    let t656 = m.ext[19].yyy * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t656.x);
    r3i.y = bitcast<i32>(t656.y);
    r3i.z = bitcast<i32>(t656.z);
    // 957: mad r4.xyz, r11.x, r4.xyzx, -r3.xyzx
    let t657 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r4i.x = bitcast<i32>(t657.x);
    r4i.y = bitcast<i32>(t657.y);
    r4i.z = bitcast<i32>(t657.z);
    // 958: mad r3.xyz, r11.x, r4.xyzx, r3.xyzx
    let t658 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t658.x);
    r3i.y = bitcast<i32>(t658.y);
    r3i.z = bitcast<i32>(t658.z);
    // 959: mul r0.z, r20.w, r20.w
    let t659 = r20.w * r20.w;
    r0i.z = bitcast<i32>(t659);
    // 960: mul r0.z, r0.z, r13.w
    let t660 = bitcast<f32>(r0i.z) * bitcast<f32>(r13i.w);
    r0i.z = bitcast<i32>(t660);
    // 961: mul r0.z, r0.z, cb4[21].y
    let t661 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t661);
    // 962: mad r1.xyz, cb0[6].xyzx, r7.x, r1.xyzx
    let t662 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t662.x);
    r1i.y = bitcast<i32>(t662.y);
    r1i.z = bitcast<i32>(t662.z);
    // 963: dp3 r1.w, r1.xyzx, r1.xyzx
    let t663 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t663);
    // 964: rsq r1.w, r1.w
    let t664 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t664);
    // 965: mul r1.xyz, r1.w, r1.xyzx
    let t665 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t665.x);
    r1i.y = bitcast<i32>(t665.y);
    r1i.z = bitcast<i32>(t665.z);
    // 966: dp3 r1.x, r1.xyzx, r5.xyzx
    let t666 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r1i.x = bitcast<i32>(t666);
    // 967: add r1.x, r1.x, l(1.00000000e+00)
    let t667 = bitcast<f32>(r1i.x) + 1.0;
    r1i.x = bitcast<i32>(t667);
    // 968: mul r1.x, r1.x, l(5.00000000e-01)
    let t668 = bitcast<f32>(r1i.x) * 0.5;
    r1i.x = bitcast<i32>(t668);
    // 969: max r1.y, cb4[21].y, l(9.99999978e-03)
    let t669 = max(m.ext[21].y, 0.01);
    r1i.y = bitcast<i32>(t669);
    // 970: min r1.y, r1.y, l(1.00000000e+00)
    let t670 = min(bitcast<f32>(r1i.y), 1.0);
    r1i.y = bitcast<i32>(t670);
    // 971: mad r1.z, cb4[18].w, l(2.50000000e-01), l(7.50000000e-01)
    let t671 = m.ext[18].w * 0.25 + 0.75;
    r1i.z = bitcast<i32>(t671);
    // 972: mov_sat r4.xyz, cb0[7].xyzx
    let t672 = saturate(ac_light_color().xyz);
    r4i.x = bitcast<i32>(t672.x);
    r4i.y = bitcast<i32>(t672.y);
    r4i.z = bitcast<i32>(t672.z);
    // 973: mul r5.xyz, r0.z, r4.xyzx
    let t673 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t673.x);
    r5i.y = bitcast<i32>(t673.y);
    r5i.z = bitcast<i32>(t673.z);
    // 974: mul r5.xyz, r5.xyzx, cb4[21].y
    let t674 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * m.ext[21].yyy;
    r5i.x = bitcast<i32>(t674.x);
    r5i.y = bitcast<i32>(t674.y);
    r5i.z = bitcast<i32>(t674.z);
    // 975: mul r0.z, r1.y, l(5.12000000e+02)
    let t675 = bitcast<f32>(r1i.y) * 512.0;
    r0i.z = bitcast<i32>(t675);
    // 976: log r1.x, |r1.x|
    let t676 = log2(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t676);
    // 977: mul r0.z, r0.z, r1.x
    let t677 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t677);
    // 978: exp r0.z, r0.z
    let t678 = exp2(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t678);
    // 979: mul r0.z, r0.z, cb4[21].y
    let t679 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t679);
    // 980: mul r0.z, r0.z, l(3.00000000e+00)
    let t680 = bitcast<f32>(r0i.z) * 3.0;
    r0i.z = bitcast<i32>(t680);
    // 981: mul r1.xyw, r4.xyxz, r0.z
    let t681 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t681.x);
    r1i.y = bitcast<i32>(t681.y);
    r1i.w = bitcast<i32>(t681.z);
    // 982: mul_sat r1.xyw, r7.y, r1.xyxw
    let t682 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t682.x);
    r1i.y = bitcast<i32>(t682.y);
    r1i.w = bitcast<i32>(t682.z);
    // 983: mad_sat r1.xyw, r5.xyxz, r7.y, r1.xyxw
    let t683 = saturate(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t683.x);
    r1i.y = bitcast<i32>(t683.y);
    r1i.w = bitcast<i32>(t683.z);
    // 984: add r0.z, -r1.z, l(1.00000000e+00)
    let t684 = (-bitcast<f32>(r1i.z)) + 1.0;
    r0i.z = bitcast<i32>(t684);
    // 985: add r4.x, -r0.z, r11.y
    let t685 = (-bitcast<f32>(r0i.z)) + r11.y;
    r4i.x = bitcast<i32>(t685);
    // 986: mul r4.x, r4.x, cb4[18].w
    let t686 = bitcast<f32>(r4i.x) * m.ext[18].w;
    r4i.x = bitcast<i32>(t686);
    // 987: add r0.z, -r0.z, r1.z
    let t687 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t687);
    // 988: div r0.z, r4.x, r0.z
    let t688 = bitcast<f32>(r4i.x) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t688);
    // 989: add r0.z, -r0.z, l(1.00000000e+00)
    let t689 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t689);
    // 990: mul r1.xyz, r0.z, r1.xywx
    let t690 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t690.x);
    r1i.y = bitcast<i32>(t690.y);
    r1i.z = bitcast<i32>(t690.z);
    // 991: mad r1.xyz, r1.xyzx, r14.w, r3.xyzx
    let t691 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t691.x);
    r1i.y = bitcast<i32>(t691.y);
    r1i.z = bitcast<i32>(t691.z);
    // 992: add r3.xyz, -r1.xyzx, r2.xyzx
    let t692 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r2.xyz;
    r3i.x = bitcast<i32>(t692.x);
    r3i.y = bitcast<i32>(t692.y);
    r3i.z = bitcast<i32>(t692.z);
    // 993: mad r1.xyz, cb4[18].z, r3.xyzx, r1.xyzx
    let t693 = m.ext[18].zzz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t693.x);
    r1i.y = bitcast<i32>(t693.y);
    r1i.z = bitcast<i32>(t693.z);
    // 994: mad r0.z, cb4[18].y, r11.w, r11.z
    let t694 = m.ext[18].y * r11.w + r11.z;
    r0i.z = bitcast<i32>(t694);
    // 995: mad r3.x, cb0[19].x, cb4[18].x, v5.x
    let t695 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * m.ext[18].x + v5.x;
    r3i.x = bitcast<i32>(t695);
    // 996: mad r3.y, cb0[19].x, cb4[17].x, v5.y
    let t696 = vec4<f32>(g.screen.z, sin(g.screen.z), cos(g.screen.z), 0.0).x * m.ext[17].x + v5.y;
    r3i.y = bitcast<i32>(t696);
    // 997: sample_indexable(texture2d) r1.w, r3.xyxx, t13.yzwx, s14
    let t697 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0)).x;
    r1i.w = bitcast<i32>(t697);
    // 998: min r0.z, r0.z, r1.w
    let t698 = min(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t698);
    // 999: dp3 r1.w, r2.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t699 = dot(r2.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r1i.w = bitcast<i32>(t699);
    // 1000: mad r1.w, r1.w, l(-6.00000000e+00), l(1.00000000e+01)
    let t700 = bitcast<f32>(r1i.w) * -6.0 + 10.0;
    r1i.w = bitcast<i32>(t700);
    // 1001: mad r1.w, cb4[29].y, r1.w, l(1.00000000e+00)
    let t701 = m.over2.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t701);
    // 1002: max r1.w, r1.w, l(1.00000000e+00)
    let t702 = max(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t702);
    // 1003: min r1.w, r1.w, l(9.90000000e+01)
    let t703 = min(bitcast<f32>(r1i.w), 99.0);
    r1i.w = bitcast<i32>(t703);
    // 1004: mul r2.xyz, r1.w, r2.xyzx
    let t704 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r2.xyz;
    r2.x = t704.x;
    r2.y = t704.y;
    r2.z = t704.z;
    // 1005: mul_sat r1.w, cb4[29].y, l(9.99824047e+00)
    let t705 = saturate(m.over2.y * 9.99824);
    r1i.w = bitcast<i32>(t705);
    // 1006: mul r3.x, r1.w, l(7.73993805e-02)
    let t706 = bitcast<f32>(r1i.w) * 0.07739938;
    r3i.x = bitcast<i32>(t706);
    // 1007: add r3.y, r1.w, l(5.49999997e-02)
    let t707 = bitcast<f32>(r1i.w) + 0.055;
    r3i.y = bitcast<i32>(t707);
    // 1008: mul r3.y, r3.y, l(9.47867334e-01)
    let t708 = bitcast<f32>(r3i.y) * 0.94786733;
    r3i.y = bitcast<i32>(t708);
    // 1009: log r3.y, r3.y
    let t709 = log2(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t709);
    // 1010: mul r3.y, r3.y, l(2.40000010e+00)
    let t710 = bitcast<f32>(r3i.y) * 2.4;
    r3i.y = bitcast<i32>(t710);
    // 1011: exp r3.y, r3.y
    let t711 = exp2(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t711);
    // 1012: ge r1.w, l(4.04499993e-02), r1.w
    r1i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r1i.w));
    // 1013: movc r1.w, r1.w, r3.x, r3.y
    r1i.w = select(r3i.y, r3i.x, (r1i.w != i32(0i)));
    // 1014: mul r1.w, r0.z, r1.w
    let t712 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t712);
    // 1015: mad r2.xyz, r0.z, r2.xyzx, -r1.xyzx
    let t713 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r2.xyz + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r2.x = t713.x;
    r2.y = t713.y;
    r2.z = t713.z;
    // 1016: mad o0.xyz, r1.w, r2.xyzx, r1.xyzx
    let t714 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t714.x;
    o0.y = t714.y;
    o0.z = t714.z;
    // 1017: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t715 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t715.x);
    r0i.z = bitcast<i32>(t715.y);
    // 1018: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1019: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t716 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t716);
    // 1020: movc r0.y, r1.x, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r1i.x != i32(0i)));
    // 1021: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t717 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t717.x);
    r0i.y = bitcast<i32>(t717.y);
    // 1022: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1023: frc r0.x, |r0.x|
    let t718 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t718);
    // 1024: movc r0.x, r0.z, r0.x, -r0.x
    let t719 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t719);
    // 1025: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1026: frc r0.y, |r0.y|
    let t720 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t720);
    // 1027: movc r0.y, r0.z, r0.y, -r0.y
    let t721 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t721);
    // 1028: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t722 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t722.x);
    r0i.y = bitcast<i32>(t722.y);
    // 1029: ftoi r0.xy, r0.xyxx
    let t723 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t723.x;
    r0i.y = t723.y;
    // 1030: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1031: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1032: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t724 = 0.0625 * ac_acs_glow_t_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t724);
    // 1033: mul_sat r0.y, cb4[22].x, l(1.00001001e+00)
    let t725 = saturate(m.ext[22].x * 1.00001);
    r0i.y = bitcast<i32>(t725);
    // 1034: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1035: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 1036: sample_l_indexable(texture2d) r0.z, v5.xyxx, t4.xywz, s5, cb4[22].w
    let t726 = ac_sample_level(main_tex, 0u, v5.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t726);
    // 1037: add r0.w, -r0.w, l(1.00000000e+00)
    let t727 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t727);
    // 1038: mul r0.w, r0.w, cb4[23].z
    let t728 = bitcast<f32>(r0i.w) * m.ext[23].z;
    r0i.w = bitcast<i32>(t728);
    // 1039: sqrt r0.w, r0.w
    let t729 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t729);
    // 1040: add_sat r0.w, r0.w, cb4[19].z
    let t730 = saturate(bitcast<f32>(r0i.w) + m.ext[19].z);
    r0i.w = bitcast<i32>(t730);
    // 1041: mad r1.x, r14.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t731 = bitcast<f32>(r14i.y) * -0.06666667 + 1.0;
    r1i.x = bitcast<i32>(t731);
    // 1042: max r1.x, r1.x, l(0.00000000e+00)
    let t732 = max(bitcast<f32>(r1i.x), 0.0);
    r1i.x = bitcast<i32>(t732);
    // 1043: mul r0.w, r0.w, r1.x
    let t733 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t733);
    // 1044: mul r1.x, r0.w, l(1.00000005e-03)
    let t734 = bitcast<f32>(r0i.w) * 0.001;
    r1i.x = bitcast<i32>(t734);
    // 1045: mov r1.y, l(0)
    r1i.y = 0i;
    // 1046: add r5.xyzw, r1.xyyx, v5.xyxy
    let t735 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.x)) + v5.xyxy;
    r5i.x = bitcast<i32>(t735.x);
    r5i.y = bitcast<i32>(t735.y);
    r5i.z = bitcast<i32>(t735.z);
    r5.w = t735.w;
    // 1047: sample_b_indexable(texture2d) r2.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    r2.x = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    // 1048: sample_b_indexable(texture2d) r2.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    // 1049: max r2.x, r2.y, r2.x
    r2.x = max(r2.y, r2.x);
    // 1050: mad r2.yz, r0.w, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), v5.xxyx
    let t736 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.y = t736.x;
    r2.z = t736.y;
    // 1051: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, r2.yz, vec4<f32>(1.0), m.ext[22].w).w;
    // 1052: mov r1.zw, -r1.x
    let t737 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r1i.z = bitcast<i32>(t737.x);
    r1i.w = bitcast<i32>(t737.y);
    // 1053: add r5.xyzw, r1.xzwy, v5.xyxy
    let t738 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.y)) + v5.xyxy;
    r5i.x = bitcast<i32>(t738.x);
    r5i.y = bitcast<i32>(t738.y);
    r5i.z = bitcast<i32>(t738.z);
    r5.w = t738.w;
    // 1054: sample_b_indexable(texture2d) r1.z, r5.xyxx, t4.xywz, s5, cb4[22].w
    let t739 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.z = bitcast<i32>(t739);
    // 1055: max r1.z, r1.z, r2.y
    let t740 = max(bitcast<f32>(r1i.z), r2.y);
    r1i.z = bitcast<i32>(t740);
    // 1056: max r1.z, r1.z, r2.x
    let t741 = max(bitcast<f32>(r1i.z), r2.x);
    r1i.z = bitcast<i32>(t741);
    // 1057: sample_b_indexable(texture2d) r1.w, r5.zwzz, t4.xyzw, s5, cb4[22].w
    let t742 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t742);
    // 1058: mad r5.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v5.xyxy
    let t743 = vec4<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v5.xyxy;
    r5i.x = bitcast<i32>(t743.x);
    r5i.y = bitcast<i32>(t743.y);
    r5i.z = bitcast<i32>(t743.z);
    r5.w = t743.w;
    // 1059: sample_b_indexable(texture2d) r1.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    let t744 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.x = bitcast<i32>(t744);
    // 1060: max r1.x, r1.x, r1.w
    let t745 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t745);
    // 1061: sample_b_indexable(texture2d) r1.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    let t746 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.y = bitcast<i32>(t746);
    // 1062: mad r2.xy, -r0.w, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v5.xyxx
    let t747 = (-vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.x = t747.x;
    r2.y = t747.y;
    // 1063: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s5, cb4[22].w
    let t748 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t748);
    // 1064: max r1.y, r1.w, r1.y
    let t749 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t749);
    // 1065: max r1.x, r1.y, r1.x
    let t750 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t750);
    // 1066: max r1.x, r1.x, r1.z
    let t751 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t751);
    // 1067: max r1.x, r0.z, r1.x
    let t752 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t752);
    // 1068: add r1.x, r1.x, l(-3.00000012e-01)
    let t753 = bitcast<f32>(r1i.x) + -0.3;
    r1i.x = bitcast<i32>(t753);
    // 1069: mul_sat r1.x, r1.x, l(2.50000000e+00)
    let t754 = saturate(bitcast<f32>(r1i.x) * 2.5);
    r1i.x = bitcast<i32>(t754);
    // 1070: add r0.w, r0.w, r0.w
    let t755 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t755);
    // 1071: min r0.w, r0.w, l(1.00000000e+00)
    let t756 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t756);
    // 1072: add r1.x, -r0.z, r1.x
    let t757 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t757);
    // 1073: mad r0.z, r0.w, r1.x, r0.z
    let t758 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t758);
    // 1074: mad r0.z, -r2.w, r3.w, r0.z
    let t759 = (-bitcast<f32>(r2i.w)) * r3.w + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t759);
    // 1075: mad r0.z, cb4[19].y, r0.z, r4.w
    let t760 = m.ext[19].y * bitcast<f32>(r0i.z) + r4.w;
    r0i.z = bitcast<i32>(t760);
    // 1076: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t761 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t761);
    // 1077: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1078: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 1079: add r0.x, -r0.z, r0.x
    let t762 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t762);
    // 1080: mad r0.x, cb4[20].x, r0.x, r0.z
    let t763 = m.ext[20].x * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t763);
    // 1081: min r0.x, r0.x, r0.z
    let t764 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t764);
    // 1082: mul r0.x, r0.x, cb4[20].y
    let t765 = bitcast<f32>(r0i.x) * m.ext[20].y;
    r0i.x = bitcast<i32>(t765);
    // 1083: min r0.x, r0.x, r0.y
    let t766 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t766);
    // 1084: max r0.y, cb4[20].w, l(1.09999999e-02)
    let t767 = max(m.ext[20].w, 0.011);
    r0i.y = bitcast<i32>(t767);
    // 1085: min r0.y, r0.y, l(1.00000000e+00)
    let t768 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t768);
    // 1086: add r0.z, r0.x, l(-8.99999961e-03)
    let t769 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t769);
    // 1087: round_pi r0.z, r0.z
    let t770 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t770);
    // 1088: min r0.x, r0.z, r0.x
    let t771 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t771);
    // 1089: add r0.y, -r0.y, r0.x
    let t772 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t772);
    // 1090: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1091: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1092: mov o0.w, r0.x
    let t773 = bitcast<f32>(r0i.x);
    o0.w = t773;
    // 1093: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs_glow_t(i, front, ac_main_shadow(i));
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
const ac_acs_glow_t_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_glow_t_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t176 = 0.0625 * ac_acs_glow_t_line_icb[r1i.w + 0].x;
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
const ac_acs_glow_t_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_glow_t_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t68 = 0.0625 * ac_acs_glow_t_cut_icb[r0i.z + 0].x;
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
    _ = ac_acs_glow_t_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_glow_t_line(i, false, ac_main_shadow(i));
}
