// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_t1_icb = array<vec4<f32>, 19>(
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
fn ac_acs_t1(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 69: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 70: add r0.yzw, -v2.xxyz, cb0[20].xxyz
    let t1 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r0i.y = bitcast<i32>(t1.x);
    r0i.z = bitcast<i32>(t1.y);
    r0i.w = bitcast<i32>(t1.z);
    // 71: dp3 r1.x, r0.yzwy, r0.yzwy
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.x = bitcast<i32>(t2);
    // 72: rsq r1.x, r1.x
    let t3 = inverseSqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t3);
    // 73: mul r0.yzw, r0.yyzw, r1.x
    let t4 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x));
    r0i.y = bitcast<i32>(t4.x);
    r0i.z = bitcast<i32>(t4.y);
    r0i.w = bitcast<i32>(t4.z);
    // 74: movc r1.x, r0.x, r0.y, cb0[64].z
    r1i.x = select(bitcast<i32>(ac_view_col(0).z), r0i.y, (r0i.x != i32(0i)));
    // 75: movc r1.y, r0.x, r0.z, cb0[65].z
    r1i.y = select(bitcast<i32>(ac_view_col(1).z), r0i.z, (r0i.x != i32(0i)));
    // 76: movc r1.z, r0.x, r0.w, cb0[66].z
    r1i.z = select(bitcast<i32>(ac_view_col(2).z), r0i.w, (r0i.x != i32(0i)));
    // 77: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t5 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t5.x;
    r0i.z = t5.y;
    // 78: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 79: mul r0.xyz, r0.xyzx, v1.xywx
    let t6 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    r0i.z = bitcast<i32>(t6.z);
    // 80: mul r0.w, r0.y, l(5.00000000e-01)
    let t7 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t7);
    // 81: add r0.xy, r0.z, r0.xwxx
    let t8 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 82: mul r2.x, cb4[24].z, cb4[24].y
    r2.x = m.color1.z * m.color1.y;
    // 83: mul r2.y, cb4[24].w, cb4[25].x
    r2.y = m.color1.w * m.color2.x;
    // 84: add r0.z, -cb4[25].y, cb4[25].z
    let t9 = (-m.color2.y) + m.color2.z;
    r0i.z = bitcast<i32>(t9);
    // 85: mad r2.xy, r2.xyxx, r0.z, cb4[25].y
    let t10 = r2.xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r2.x = t10.x;
    r2.y = t10.y;
    // 86: add r0.w, cb4[26].y, l(-5.00000000e-01)
    let t11 = m.color3.y + -0.5;
    r0i.w = bitcast<i32>(t11);
    // 87: mul r0.w, r0.w, l(6.28318548e+00)
    let t12 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t12);
    // 88: sincos r3.x, r4.x, r0.w
    let sc88_sin = sin(bitcast<f32>(r0i.w));
    let sc88_cos = cos(bitcast<f32>(r0i.w));
    let t13 = sc88_sin;
    r3i.x = bitcast<i32>(t13);
    let t14 = sc88_cos;
    r4i.x = bitcast<i32>(t14);
    // 89: mov r5.x, cb4[25].w
    r5i.x = bitcast<i32>(m.color2.w);
    // 90: mov r5.y, cb4[26].x
    r5i.y = bitcast<i32>(m.color3.x);
    // 91: add r2.zw, r5.xxxy, r5.xxxy
    let t15 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r2.z = t15.x;
    r2i.w = bitcast<i32>(t15.y);
    // 92: mad r2.zw, v5.xxxy, r2.xxxy, r2.zzzw
    let t16 = v5.xy * r2.xy + vec2<f32>(r2.z, bitcast<f32>(r2i.w));
    r2.z = t16.x;
    r2i.w = bitcast<i32>(t16.y);
    // 93: add r2.zw, r2.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t17 = vec2<f32>(r2.z, bitcast<f32>(r2i.w)) + vec2<f32>(-1.0, -1.0);
    r2.z = t17.x;
    r2i.w = bitcast<i32>(t17.y);
    // 94: mad r2.xy, r2.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r2.zwzz
    let t18 = r2.xy * vec2<f32>(-0.5, -0.5) + vec2<f32>(r2.z, bitcast<f32>(r2i.w));
    r2.x = t18.x;
    r2.y = t18.y;
    // 95: mov r5.x, -r3.x
    let t19 = (-bitcast<f32>(r3i.x));
    r5i.x = bitcast<i32>(t19);
    // 96: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 97: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 98: dp2 r3.x, r2.xyxx, r5.yzyy
    let t20 = dot(r2.xy, vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t20);
    // 99: dp2 r3.y, r2.xyxx, r5.xyxx
    let t21 = dot(r2.xy, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t21);
    // 100: add r2.xy, r3.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t22 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r2.x = t22.x;
    r2.y = t22.y;
    // 101: mov_sat r2.zw, r2.xxxy
    let t23 = saturate(r2.xy);
    r2.z = t23.x;
    r2i.w = bitcast<i32>(t23.y);
    // 102: frc r2.zw, r2.zzzw
    let t24 = fract(vec2<f32>(r2.z, bitcast<f32>(r2i.w)));
    r2.z = t24.x;
    r2i.w = bitcast<i32>(t24.y);
    // 103: add r2.zw, -r2.xxxy, r2.zzzw
    let t25 = (-r2.xy) + vec2<f32>(r2.z, bitcast<f32>(r2i.w));
    r2.z = t25.x;
    r2i.w = bitcast<i32>(t25.y);
    // 104: mad r2.xy, cb4[26].z, r2.zwzz, r2.xyxx
    let t26 = m.color3.zz * vec2<f32>(r2.z, bitcast<f32>(r2i.w)) + r2.xy;
    r2.x = t26.x;
    r2.y = t26.y;
    // 105: round_pi r2.zw, r2.xxxy
    let t27 = ceil(r2.xy);
    r2.z = t27.x;
    r2i.w = bitcast<i32>(t27.y);
    // 106: min r0.w, r2.w, r2.z
    let t28 = min(bitcast<f32>(r2i.w), r2.z);
    r0i.w = bitcast<i32>(t28);
    // 107: add r0.w, r0.w, l(-1.00000000e+00)
    let t29 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t29);
    // 108: mad r0.w, cb4[26].z, r0.w, l(1.00000000e+00)
    let t30 = m.color3.z * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t30);
    // 109: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t0.xyzw, s1
    let t31 = ac_sample(over5_tex, 9u, r2.xy, vec4<f32>(0.0)).xyzw;
    r2.x = t31.x;
    r2.y = t31.y;
    r2.z = t31.z;
    r2i.w = bitcast<i32>(t31.w);
    // 110: mad r3.xy, v5.xyxx, cb4[8].xyxx, cb4[8].zwzz
    let t32 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r3i.x = bitcast<i32>(t32.x);
    r3i.y = bitcast<i32>(t32.y);
    // 111: sample_indexable(texture2d) r3.xyzw, r3.xyxx, t1.xyzw, s2
    let t33 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(0.0)).xyzw;
    r3i.x = bitcast<i32>(t33.x);
    r3i.y = bitcast<i32>(t33.y);
    r3i.z = bitcast<i32>(t33.z);
    r3.w = t33.w;
    // 112: mul r0.w, r0.w, r2.w
    let t34 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t34);
    // 113: lt r1.w, r3.w, l(5.00000000e-01)
    r1i.w = select(i32(0i), i32(-1i), r3.w < 0.5);
    // 114: movc r1.w, r1.w, l(0), l(1.00000000e+00)
    r1i.w = select(bitcast<i32>(1.0), 0i, (r1i.w != i32(0i)));
    // 115: mul r0.w, r0.w, r1.w
    let t35 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t35);
    // 116: mul r2.w, r0.w, cb4[12].w
    let t36 = bitcast<f32>(r0i.w) * m.ext[12].w;
    r2i.w = bitcast<i32>(t36);
    // 117: mad r4.xyz, cb4[12].xyzx, r2.xyzx, -cb4[13].xyzx
    let t37 = m.ext[12].xyz * r2.xyz + (-m.ext[13].xyz);
    r4i.x = bitcast<i32>(t37.x);
    r4i.y = bitcast<i32>(t37.y);
    r4i.z = bitcast<i32>(t37.z);
    // 118: mad r4.xyz, r2.w, r4.xyzx, cb4[13].xyzx
    let t38 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + m.ext[13].xyz;
    r4i.x = bitcast<i32>(t38.x);
    r4i.y = bitcast<i32>(t38.y);
    r4i.z = bitcast<i32>(t38.z);
    // 119: ge r2.w, r2.y, r2.z
    r2i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 120: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 121: add r5.xy, -r2.zyzz, r2.yzyy
    let t39 = (-r2.zy) + r2.yz;
    r5i.x = bitcast<i32>(t39.x);
    r5i.y = bitcast<i32>(t39.y);
    // 122: mad r5.xy, r2.w, r5.xyxx, r2.zyzz
    let t40 = vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + r2.zy;
    r5i.x = bitcast<i32>(t40.x);
    r5i.y = bitcast<i32>(t40.y);
    // 123: ge r2.w, r2.x, r5.x
    r2i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r5i.x));
    // 124: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 125: mov r5.z, r2.x
    r5i.z = bitcast<i32>(r2.x);
    // 126: add r6.xyz, -r5.xyzx, r5.zyxz
    let t41 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r6i.x = bitcast<i32>(t41.x);
    r6i.y = bitcast<i32>(t41.y);
    r6i.z = bitcast<i32>(t41.z);
    // 127: mad r5.xyz, r2.w, r6.xyzx, r5.xyzx
    let t42 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t42.x);
    r5i.y = bitcast<i32>(t42.y);
    r5i.z = bitcast<i32>(t42.z);
    // 128: min r2.w, r5.y, r5.z
    let t43 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r2i.w = bitcast<i32>(t43);
    // 129: add r2.w, -r2.w, r5.x
    let t44 = (-bitcast<f32>(r2i.w)) + bitcast<f32>(r5i.x);
    r2i.w = bitcast<i32>(t44);
    // 130: add r3.w, r5.x, l(1.00000001e-10)
    r3.w = bitcast<f32>(r5i.x) + 1.0e-10;
    // 131: div r2.w, r2.w, r3.w
    let t45 = bitcast<f32>(r2i.w) / r3.w;
    r2i.w = bitcast<i32>(t45);
    // 132: mad_sat r2.w, r2.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t46 = saturate(bitcast<f32>(r2i.w) * 10.0 + -0.05);
    r2i.w = bitcast<i32>(t46);
    // 133: mul r2.w, r2.w, cb4[12].w
    let t47 = bitcast<f32>(r2i.w) * m.ext[12].w;
    r2i.w = bitcast<i32>(t47);
    // 134: mul r0.w, r0.w, r2.w
    let t48 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t48);
    // 135: add r2.xyz, r2.xyzx, -r4.xyzx
    let t49 = r2.xyz + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2.x = t49.x;
    r2.y = t49.y;
    r2.z = t49.z;
    // 136: mad r2.xyz, r0.w, r2.xyzx, r4.xyzx
    let t50 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r2.x = t50.x;
    r2.y = t50.y;
    r2.z = t50.z;
    // 137: add r2.xyz, r2.xyzx, -cb4[14].xyzx
    let t51 = r2.xyz + (-m.ext[14].xyz);
    r2.x = t51.x;
    r2.y = t51.y;
    r2.z = t51.z;
    // 138: add r2.w, cb4[13].w, -cb4[14].w
    let t52 = m.ext[13].w + (-m.ext[14].w);
    r2i.w = bitcast<i32>(t52);
    // 139: mad r2.xyzw, r3.x, r2.xyzw, cb4[14].xyzw
    let t53 = vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)) + m.ext[14].xyzw;
    r2.x = t53.x;
    r2.y = t53.y;
    r2.z = t53.z;
    r2i.w = bitcast<i32>(t53.w);
    // 140: mul r4.x, cb4[24].y, cb4[26].w
    let t54 = m.color1.y * m.color3.w;
    r4i.x = bitcast<i32>(t54);
    // 141: mul r4.y, cb4[24].w, cb4[27].x
    let t55 = m.color1.w * m.shadow.x;
    r4i.y = bitcast<i32>(t55);
    // 142: mad r3.xw, r4.xxxy, r0.z, cb4[25].y
    let t56 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r3i.x = bitcast<i32>(t56.x);
    r3.w = t56.y;
    // 143: add r0.w, cb4[27].w, l(-5.00000000e-01)
    let t57 = m.shadow.w + -0.5;
    r0i.w = bitcast<i32>(t57);
    // 144: mul r0.w, r0.w, l(6.28318548e+00)
    let t58 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t58);
    // 145: sincos r4.x, r5.x, r0.w
    let sc145_sin = sin(bitcast<f32>(r0i.w));
    let sc145_cos = cos(bitcast<f32>(r0i.w));
    let t59 = sc145_sin;
    r4i.x = bitcast<i32>(t59);
    let t60 = sc145_cos;
    r5i.x = bitcast<i32>(t60);
    // 146: add r4.yz, cb4[27].yyzy, cb4[27].yyzy
    let t61 = m.shadow.yz + m.shadow.yz;
    r4i.y = bitcast<i32>(t61.x);
    r4i.z = bitcast<i32>(t61.y);
    // 147: mad r4.yz, v5.xxyx, r3.xxwx, r4.yyzy
    let t62 = v5.xy * vec2<f32>(bitcast<f32>(r3i.x), r3.w) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.y = bitcast<i32>(t62.x);
    r4i.z = bitcast<i32>(t62.y);
    // 148: add r4.yz, r4.yyzy, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t63 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec2<f32>(-1.0, -1.0);
    r4i.y = bitcast<i32>(t63.x);
    r4i.z = bitcast<i32>(t63.y);
    // 149: mad r3.xw, r3.xxxw, l(-5.00000000e-01, 0.00000000e+00, 0.00000000e+00, -5.00000000e-01), r4.yyyz
    let t64 = vec2<f32>(bitcast<f32>(r3i.x), r3.w) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t64.x);
    r3.w = t64.y;
    // 150: mov r6.x, -r4.x
    let t65 = (-bitcast<f32>(r4i.x));
    r6i.x = bitcast<i32>(t65);
    // 151: mov r6.y, r5.x
    r6i.y = r5i.x;
    // 152: mov r6.z, r4.x
    r6i.z = r4i.x;
    // 153: dp2 r4.x, r3.xwxx, r6.yzyy
    let t66 = dot(vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r4i.x = bitcast<i32>(t66);
    // 154: dp2 r4.y, r3.xwxx, r6.xyxx
    let t67 = dot(vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r4i.y = bitcast<i32>(t67);
    // 155: add r3.xw, r4.xxxy, l(5.00000000e-01, 0.00000000e+00, 0.00000000e+00, 5.00000000e-01)
    let t68 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(0.5, 0.5);
    r3i.x = bitcast<i32>(t68.x);
    r3.w = t68.y;
    // 156: mov_sat r4.xy, r3.xwxx
    let t69 = saturate(vec2<f32>(bitcast<f32>(r3i.x), r3.w));
    r4i.x = bitcast<i32>(t69.x);
    r4i.y = bitcast<i32>(t69.y);
    // 157: frc r4.xy, r4.xyxx
    let t70 = fract(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r4i.x = bitcast<i32>(t70.x);
    r4i.y = bitcast<i32>(t70.y);
    // 158: add r4.xy, -r3.xwxx, r4.xyxx
    let t71 = (-vec2<f32>(bitcast<f32>(r3i.x), r3.w)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t71.x);
    r4i.y = bitcast<i32>(t71.y);
    // 159: mad r3.xw, cb4[28].x, r4.xxxy, r3.xxxw
    let t72 = m.over1.xx * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(bitcast<f32>(r3i.x), r3.w);
    r3i.x = bitcast<i32>(t72.x);
    r3.w = t72.y;
    // 160: round_pi r4.xy, r3.xwxx
    let t73 = ceil(vec2<f32>(bitcast<f32>(r3i.x), r3.w));
    r4i.x = bitcast<i32>(t73.x);
    r4i.y = bitcast<i32>(t73.y);
    // 161: min r0.w, r4.y, r4.x
    let t74 = min(bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r0i.w = bitcast<i32>(t74);
    // 162: add r0.w, r0.w, l(-1.00000000e+00)
    let t75 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t75);
    // 163: mad r0.w, cb4[28].x, r0.w, l(1.00000000e+00)
    let t76 = m.over1.x * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t76);
    // 164: sample_indexable(texture2d) r4.xyzw, r3.xwxx, t2.xyzw, s3
    let t77 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec4<f32>(0.0)).xyzw;
    r4i.x = bitcast<i32>(t77.x);
    r4i.y = bitcast<i32>(t77.y);
    r4i.z = bitcast<i32>(t77.z);
    r4.w = t77.w;
    // 165: mul r0.w, r0.w, r4.w
    let t78 = bitcast<f32>(r0i.w) * r4.w;
    r0i.w = bitcast<i32>(t78);
    // 166: mul r0.w, r1.w, r0.w
    let t79 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t79);
    // 167: mul r3.x, r0.w, cb4[6].w
    let t80 = bitcast<f32>(r0i.w) * m.ext[6].w;
    r3i.x = bitcast<i32>(t80);
    // 168: mad r5.xyz, cb4[6].xyzx, r4.xyzx, -cb4[7].xyzx
    let t81 = m.ext[6].xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-m.ext[7].xyz);
    r5i.x = bitcast<i32>(t81.x);
    r5i.y = bitcast<i32>(t81.y);
    r5i.z = bitcast<i32>(t81.z);
    // 169: mad r5.xyz, r3.x, r5.xyzx, cb4[7].xyzx
    let t82 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + m.ext[7].xyz;
    r5i.x = bitcast<i32>(t82.x);
    r5i.y = bitcast<i32>(t82.y);
    r5i.z = bitcast<i32>(t82.z);
    // 170: ge r3.x, r4.y, r4.z
    r3i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= bitcast<f32>(r4i.z));
    // 171: and r3.x, r3.x, l(1065353216)
    r3i.x = r3i.x & 1065353216i;
    // 172: add r6.xy, -r4.zyzz, r4.yzyy
    let t83 = (-vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y))) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t83.x);
    r6i.y = bitcast<i32>(t83.y);
    // 173: mad r6.xy, r3.x, r6.xyxx, r4.zyzz
    let t84 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y));
    r6i.x = bitcast<i32>(t84.x);
    r6i.y = bitcast<i32>(t84.y);
    // 174: ge r3.x, r4.x, r6.x
    r3i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r6i.x));
    // 175: and r3.x, r3.x, l(1065353216)
    r3i.x = r3i.x & 1065353216i;
    // 176: mov r6.z, r4.x
    r6i.z = r4i.x;
    // 177: add r7.xyz, -r6.xyzx, r6.zyxz
    let t85 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.y), bitcast<f32>(r6i.x));
    r7i.x = bitcast<i32>(t85.x);
    r7i.y = bitcast<i32>(t85.y);
    r7i.z = bitcast<i32>(t85.z);
    // 178: mad r6.xyz, r3.x, r7.xyzx, r6.xyzx
    let t86 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t86.x);
    r6i.y = bitcast<i32>(t86.y);
    r6i.z = bitcast<i32>(t86.z);
    // 179: min r3.x, r6.y, r6.z
    let t87 = min(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t87);
    // 180: add r3.x, -r3.x, r6.x
    let t88 = (-bitcast<f32>(r3i.x)) + bitcast<f32>(r6i.x);
    r3i.x = bitcast<i32>(t88);
    // 181: add r3.w, r6.x, l(1.00000001e-10)
    r3.w = bitcast<f32>(r6i.x) + 1.0e-10;
    // 182: div r3.x, r3.x, r3.w
    let t89 = bitcast<f32>(r3i.x) / r3.w;
    r3i.x = bitcast<i32>(t89);
    // 183: mad_sat r3.x, r3.x, l(1.00000000e+01), l(-5.00000007e-02)
    let t90 = saturate(bitcast<f32>(r3i.x) * 10.0 + -0.05);
    r3i.x = bitcast<i32>(t90);
    // 184: mul r3.x, r3.x, cb4[6].w
    let t91 = bitcast<f32>(r3i.x) * m.ext[6].w;
    r3i.x = bitcast<i32>(t91);
    // 185: mul r0.w, r0.w, r3.x
    let t92 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t92);
    // 186: add r4.xyz, r4.xyzx, -r5.xyzx
    let t93 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.x = bitcast<i32>(t93.x);
    r4i.y = bitcast<i32>(t93.y);
    r4i.z = bitcast<i32>(t93.z);
    // 187: mad r4.xyz, r0.w, r4.xyzx, r5.xyzx
    let t94 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t94.x);
    r4i.y = bitcast<i32>(t94.y);
    r4i.z = bitcast<i32>(t94.z);
    // 188: add r4.xyz, -r2.xyzx, r4.xyzx
    let t95 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t95.x);
    r4i.y = bitcast<i32>(t95.y);
    r4i.z = bitcast<i32>(t95.z);
    // 189: add r4.w, -r2.w, cb4[7].w
    r4.w = (-bitcast<f32>(r2i.w)) + m.ext[7].w;
    // 190: mad r2.xyzw, r3.y, r4.xyzw, r2.xyzw
    let t96 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w));
    r2.x = t96.x;
    r2.y = t96.y;
    r2.z = t96.z;
    r2i.w = bitcast<i32>(t96.w);
    // 191: mul r3.xy, cb4[24].ywyy, cb4[28].yzyy
    let t97 = m.color1.yw * m.over1.yz;
    r3i.x = bitcast<i32>(t97.x);
    r3i.y = bitcast<i32>(t97.y);
    // 192: mad r0.zw, r3.xxxy, r0.z, cb4[25].y
    let t98 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r0i.z = bitcast<i32>(t98.x);
    r0i.w = bitcast<i32>(t98.y);
    // 193: add r3.x, cb4[22].z, l(-5.00000000e-01)
    let t99 = m.ext[22].z + -0.5;
    r3i.x = bitcast<i32>(t99);
    // 194: mul r3.x, r3.x, l(6.28318548e+00)
    let t100 = bitcast<f32>(r3i.x) * 6.2831855;
    r3i.x = bitcast<i32>(t100);
    // 195: sincos r3.x, r4.x, r3.x
    let sc195_sin = sin(bitcast<f32>(r3i.x));
    let sc195_cos = cos(bitcast<f32>(r3i.x));
    let t101 = sc195_sin;
    r3i.x = bitcast<i32>(t101);
    let t102 = sc195_cos;
    r4i.x = bitcast<i32>(t102);
    // 196: mov r5.x, cb4[28].w
    r5i.x = bitcast<i32>(m.over1.w);
    // 197: mov r5.y, cb4[29].x
    r5i.y = bitcast<i32>(m.over2.x);
    // 198: add r3.yw, r5.xxxy, r5.xxxy
    let t103 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r3i.y = bitcast<i32>(t103.x);
    r3.w = t103.y;
    // 199: mad r3.yw, v5.xxxy, r0.zzzw, r3.yyyw
    let t104 = v5.xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r3i.y), r3.w);
    r3i.y = bitcast<i32>(t104.x);
    r3.w = t104.y;
    // 200: add r3.yw, r3.yyyw, l(0.00000000e+00, -1.00000000e+00, 0.00000000e+00, -1.00000000e+00)
    let t105 = vec2<f32>(bitcast<f32>(r3i.y), r3.w) + vec2<f32>(-1.0, -1.0);
    r3i.y = bitcast<i32>(t105.x);
    r3.w = t105.y;
    // 201: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01), r3.yyyw
    let t106 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r3i.y), r3.w);
    r0i.z = bitcast<i32>(t106.x);
    r0i.w = bitcast<i32>(t106.y);
    // 202: mov r5.x, -r3.x
    let t107 = (-bitcast<f32>(r3i.x));
    r5i.x = bitcast<i32>(t107);
    // 203: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 204: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 205: dp2 r3.x, r0.zwzz, r5.yzyy
    let t108 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t108);
    // 206: dp2 r3.y, r0.zwzz, r5.xyxx
    let t109 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t109);
    // 207: add r0.zw, r3.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t110 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t110.x);
    r0i.w = bitcast<i32>(t110.y);
    // 208: mov_sat r3.xy, r0.zwzz
    let t111 = saturate(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.x = bitcast<i32>(t111.x);
    r3i.y = bitcast<i32>(t111.y);
    // 209: frc r3.xy, r3.xyxx
    let t112 = fract(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r3i.x = bitcast<i32>(t112.x);
    r3i.y = bitcast<i32>(t112.y);
    // 210: add r3.xy, -r0.zwzz, r3.xyxx
    let t113 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y));
    r3i.x = bitcast<i32>(t113.x);
    r3i.y = bitcast<i32>(t113.y);
    // 211: mad r0.zw, cb4[29].z, r3.xxxy, r0.zzzw
    let t114 = m.over2.zz * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t114.x);
    r0i.w = bitcast<i32>(t114.y);
    // 212: round_pi r3.xy, r0.zwzz
    let t115 = ceil(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.x = bitcast<i32>(t115.x);
    r3i.y = bitcast<i32>(t115.y);
    // 213: min r3.x, r3.y, r3.x
    let t116 = min(bitcast<f32>(r3i.y), bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t116);
    // 214: add r3.x, r3.x, l(-1.00000000e+00)
    let t117 = bitcast<f32>(r3i.x) + -1.0;
    r3i.x = bitcast<i32>(t117);
    // 215: mad r3.x, cb4[29].z, r3.x, l(1.00000000e+00)
    let t118 = m.over2.z * bitcast<f32>(r3i.x) + 1.0;
    r3i.x = bitcast<i32>(t118);
    // 216: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t3.xyzw, s4
    let t119 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r4i.x = bitcast<i32>(t119.x);
    r4i.y = bitcast<i32>(t119.y);
    r4i.z = bitcast<i32>(t119.z);
    r4.w = t119.w;
    // 217: mul r0.z, r3.x, r4.w
    let t120 = bitcast<f32>(r3i.x) * r4.w;
    r0i.z = bitcast<i32>(t120);
    // 218: mul r0.z, r1.w, r0.z
    let t121 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t121);
    // 219: mul r0.w, r0.z, cb4[4].w
    let t122 = bitcast<f32>(r0i.z) * m.ext[4].w;
    r0i.w = bitcast<i32>(t122);
    // 220: mad r3.xyw, cb4[4].xyxz, r4.xyxz, -cb4[5].xyxz
    let t123 = m.ext[4].xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-m.ext[5].xyz);
    r3i.x = bitcast<i32>(t123.x);
    r3i.y = bitcast<i32>(t123.y);
    r3.w = t123.z;
    // 221: mad r3.xyw, r0.w, r3.xyxw, cb4[5].xyxz
    let t124 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w) + m.ext[5].xyz;
    r3i.x = bitcast<i32>(t124.x);
    r3i.y = bitcast<i32>(t124.y);
    r3.w = t124.z;
    // 222: ge r0.w, r4.y, r4.z
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= bitcast<f32>(r4i.z));
    // 223: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 224: add r5.xy, -r4.zyzz, r4.yzyy
    let t125 = (-vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y))) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t125.x);
    r5i.y = bitcast<i32>(t125.y);
    // 225: mad r5.xy, r0.w, r5.xyxx, r4.zyzz
    let t126 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y));
    r5i.x = bitcast<i32>(t126.x);
    r5i.y = bitcast<i32>(t126.y);
    // 226: ge r0.w, r4.x, r5.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r5i.x));
    // 227: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 228: mov r5.z, r4.x
    r5i.z = r4i.x;
    // 229: add r6.xyz, -r5.xyzx, r5.zyxz
    let t127 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r6i.x = bitcast<i32>(t127.x);
    r6i.y = bitcast<i32>(t127.y);
    r6i.z = bitcast<i32>(t127.z);
    // 230: mad r5.xyz, r0.w, r6.xyzx, r5.xyzx
    let t128 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t128.x);
    r5i.y = bitcast<i32>(t128.y);
    r5i.z = bitcast<i32>(t128.z);
    // 231: min r0.w, r5.y, r5.z
    let t129 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r0i.w = bitcast<i32>(t129);
    // 232: add r0.w, -r0.w, r5.x
    let t130 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r5i.x);
    r0i.w = bitcast<i32>(t130);
    // 233: add r1.w, r5.x, l(1.00000001e-10)
    let t131 = bitcast<f32>(r5i.x) + 1.0e-10;
    r1i.w = bitcast<i32>(t131);
    // 234: div r0.w, r0.w, r1.w
    let t132 = bitcast<f32>(r0i.w) / bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t132);
    // 235: mad_sat r0.w, r0.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t133 = saturate(bitcast<f32>(r0i.w) * 10.0 + -0.05);
    r0i.w = bitcast<i32>(t133);
    // 236: mul r0.w, r0.w, cb4[4].w
    let t134 = bitcast<f32>(r0i.w) * m.ext[4].w;
    r0i.w = bitcast<i32>(t134);
    // 237: mul r0.z, r0.z, r0.w
    let t135 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t135);
    // 238: add r4.xyz, -r3.xywx, r4.xyzx
    let t136 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t136.x);
    r4i.y = bitcast<i32>(t136.y);
    r4i.z = bitcast<i32>(t136.z);
    // 239: mad r3.xyw, r0.z, r4.xyxz, r3.xyxw
    let t137 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w);
    r3i.x = bitcast<i32>(t137.x);
    r3i.y = bitcast<i32>(t137.y);
    r3.w = t137.z;
    // 240: add r4.xyz, -r2.xyzx, r3.xywx
    let t138 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w);
    r4i.x = bitcast<i32>(t138.x);
    r4i.y = bitcast<i32>(t138.y);
    r4i.z = bitcast<i32>(t138.z);
    // 241: add r4.w, -r2.w, cb4[5].w
    r4.w = (-bitcast<f32>(r2i.w)) + m.ext[5].w;
    // 242: mad r2.xyzw, r3.z, r4.xyzw, r2.xyzw
    let t139 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w));
    r2.x = t139.x;
    r2.y = t139.y;
    r2.z = t139.z;
    r2i.w = bitcast<i32>(t139.w);
    // 243: mad r0.zw, v5.xxxy, cb4[1].xxxy, cb4[1].zzzw
    let t140 = v5.xy * m.ext[1].xy + m.ext[1].zw;
    r0i.z = bitcast<i32>(t140.x);
    r0i.w = bitcast<i32>(t140.y);
    // 244: sample_b_indexable(texture2d) r3.xyzw, r0.zwzz, t4.xyzw, s5, cb4[22].w
    let t141 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[22].w).xyzw;
    r3i.x = bitcast<i32>(t141.x);
    r3i.y = bitcast<i32>(t141.y);
    r3i.z = bitcast<i32>(t141.z);
    r3.w = t141.w;
    // 245: mul r4.xyzw, r2.xyzw, r3.xyzw
    let t142 = vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)) * vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r4i.x = bitcast<i32>(t142.x);
    r4i.y = bitcast<i32>(t142.y);
    r4i.z = bitcast<i32>(t142.z);
    r4.w = t142.w;
    // 246: mad r0.zw, v5.xxxy, cb4[11].xxxy, cb4[11].zzzw
    let t143 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r0i.z = bitcast<i32>(t143.x);
    r0i.w = bitcast<i32>(t143.y);
    // 247: sample_indexable(texture2d) r2.xyz, r0.zwzz, t5.xywz, s7
    let t144 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r2.x = t144.x;
    r2.y = t144.y;
    r2.z = t144.z;
    // 248: mul r2.x, r2.x, r2.z
    r2.x = r2.x * r2.z;
    // 249: mad r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t145 = r2.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0i.z = bitcast<i32>(t145.x);
    r0i.w = bitcast<i32>(t145.y);
    // 250: dp2 r1.w, r0.zwzz, r0.zwzz
    let t146 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.w = bitcast<i32>(t146);
    // 251: min r1.w, r1.w, l(1.00000000e+00)
    let t147 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t147);
    // 252: add r1.w, -r1.w, l(1.00000000e+00)
    let t148 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t148);
    // 253: sqrt r1.w, r1.w
    let t149 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t149);
    // 254: max r1.w, r1.w, l(1.00000002e-16)
    let t150 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t150);
    // 255: mul r2.xy, r0.zwzz, cb4[29].w
    let t151 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * m.over2.ww;
    r2.x = t151.x;
    r2.y = t151.y;
    // 256: mov_sat r0.z, cb4[29].w
    let t152 = saturate(m.over2.w);
    r0i.z = bitcast<i32>(t152);
    // 257: add r0.w, r1.w, l(-1.00000000e+00)
    let t153 = bitcast<f32>(r1i.w) + -1.0;
    r0i.w = bitcast<i32>(t153);
    // 258: mad r2.z, r0.z, r0.w, l(1.00000000e+00)
    r2.z = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w) + 1.0;
    // 259: mov r3.x, v6.x
    r3i.x = bitcast<i32>(v6.x);
    // 260: mov r3.y, v8.x
    r3i.y = bitcast<i32>(v8.x);
    // 261: mov r3.z, v7.x
    r3i.z = bitcast<i32>(v7.x);
    // 262: dp3 r3.x, r3.xyzx, r2.xyzx
    let t154 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), r2.xyz);
    r3i.x = bitcast<i32>(t154);
    // 263: mov r5.x, v6.y
    r5i.x = bitcast<i32>(v6.y);
    // 264: mov r5.y, v8.y
    r5i.y = bitcast<i32>(v8.y);
    // 265: mov r5.z, v7.y
    r5i.z = bitcast<i32>(v7.y);
    // 266: dp3 r3.y, r5.xyzx, r2.xyzx
    let t155 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r2.xyz);
    r3i.y = bitcast<i32>(t155);
    // 267: mov r5.x, v6.z
    r5i.x = bitcast<i32>(v6.z);
    // 268: mov r5.y, v8.z
    r5i.y = bitcast<i32>(v8.z);
    // 269: mov r5.z, v7.z
    r5i.z = bitcast<i32>(v7.z);
    // 270: dp3 r3.z, r5.xyzx, r2.xyzx
    let t156 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r2.xyz);
    r3i.z = bitcast<i32>(t156);
    // 271: dp3 r0.z, r3.xyzx, r3.xyzx
    let t157 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.z = bitcast<i32>(t157);
    // 272: rsq r0.z, r0.z
    let t158 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t158);
    // 273: mul r5.xyz, r0.z, r3.xyzx
    let t159 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5i.x = bitcast<i32>(t159.x);
    r5i.y = bitcast<i32>(t159.y);
    r5i.z = bitcast<i32>(t159.z);
    // 274: mul r0.zw, r5.y, cb0[65].xxxy
    let t160 = vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * ac_view_col(1).xy;
    r0i.z = bitcast<i32>(t160.x);
    r0i.w = bitcast<i32>(t160.y);
    // 275: mad r0.zw, cb0[64].xxxy, r5.x, r0.zzzw
    let t161 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t161.x);
    r0i.w = bitcast<i32>(t161.y);
    // 276: mad r0.zw, cb0[66].xxxy, r5.z, r0.zzzw
    let t162 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t162.x);
    r0i.w = bitcast<i32>(t162.y);
    // 277: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t163 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t163.x);
    r0i.w = bitcast<i32>(t163.y);
    // 278: sample_indexable(texture2d) r6.xyzw, r0.zwzz, t6.xyzw, s9
    let t164 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r6i.x = bitcast<i32>(t164.x);
    r6i.y = bitcast<i32>(t164.y);
    r6i.z = bitcast<i32>(t164.z);
    r6.w = t164.w;
    // 279: mul r2.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t165 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(0.95, 0.95, 0.95);
    r2.x = t165.x;
    r2.y = t165.y;
    r2.z = t165.z;
    // 280: sample_indexable(texture2d) r3.xyz, v5.xyxx, t7.xyzw, s10
    let t166 = ac_sample(over4_tex, 8u, v5.xy, vec4<f32>(1.0)).xyz;
    r3i.x = bitcast<i32>(t166.x);
    r3i.y = bitcast<i32>(t166.y);
    r3i.z = bitcast<i32>(t166.z);
    // 281: mul r1.w, r3.x, cb4[20].z
    let t167 = bitcast<f32>(r3i.x) * m.ext[20].z;
    r1i.w = bitcast<i32>(t167);
    // 282: mul_sat r1.w, r6.w, r1.w
    let t168 = saturate(r6.w * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t168);
    // 283: lt r7.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t169 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = t169.x;
    r7i.y = t169.y;
    r7i.z = t169.z;
    // 284: mad r8.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t170 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r2.xyz;
    r8i.x = bitcast<i32>(t170.x);
    r8i.y = bitcast<i32>(t170.y);
    r8i.z = bitcast<i32>(t170.z);
    // 285: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t171 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t171.x);
    r8i.y = bitcast<i32>(t171.y);
    r8i.z = bitcast<i32>(t171.z);
    // 286: add r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t172 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r6i.x = bitcast<i32>(t172.x);
    r6i.y = bitcast<i32>(t172.y);
    r6i.z = bitcast<i32>(t172.z);
    // 287: mad r6.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t173 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r2.xyz;
    r6i.x = bitcast<i32>(t173.x);
    r6i.y = bitcast<i32>(t173.y);
    r6i.z = bitcast<i32>(t173.z);
    // 288: movc r6.xyz, r7.xyzx, r8.xyzx, r6.xyzx
    let t174 = select(r6i.xyz, r8i.xyz, (r7i.xyz != vec3<i32>(0i)));
    r6i.x = t174.x;
    r6i.y = t174.y;
    r6i.z = t174.z;
    // 289: mad r6.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r6.xyzx
    let t175 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t175.x);
    r6i.y = bitcast<i32>(t175.y);
    r6i.z = bitcast<i32>(t175.z);
    // 290: mad_sat r6.xyz, r1.w, r6.xyzx, r2.xyzx
    let t176 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r2.xyz);
    r6i.x = bitcast<i32>(t176.x);
    r6i.y = bitcast<i32>(t176.y);
    r6i.z = bitcast<i32>(t176.z);
    // 291: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t8.xyzw, s8
    let t177 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t177.x);
    r7i.y = bitcast<i32>(t177.y);
    r7i.z = bitcast<i32>(t177.z);
    r7.w = t177.w;
    // 292: mul r3.xy, r3.yzyy, cb4[17].yzyy
    let t178 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * m.ext[17].yz;
    r3i.x = bitcast<i32>(t178.x);
    r3i.y = bitcast<i32>(t178.y);
    // 293: mul_sat r1.w, r7.w, r3.x
    let t179 = saturate(r7.w * bitcast<f32>(r3i.x));
    r1i.w = bitcast<i32>(t179);
    // 294: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t180 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = t180.x;
    r8i.y = t180.y;
    r8i.z = t180.z;
    // 295: mad r9.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t181 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r9i.x = bitcast<i32>(t181.x);
    r9i.y = bitcast<i32>(t181.y);
    r9i.z = bitcast<i32>(t181.z);
    // 296: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t182 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t182.x);
    r9i.y = bitcast<i32>(t182.y);
    r9i.z = bitcast<i32>(t182.z);
    // 297: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t183 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t183.x);
    r7i.y = bitcast<i32>(t183.y);
    r7i.z = bitcast<i32>(t183.z);
    // 298: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t184 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t184.x);
    r7i.y = bitcast<i32>(t184.y);
    r7i.z = bitcast<i32>(t184.z);
    // 299: movc r7.xyz, r8.xyzx, r9.xyzx, r7.xyzx
    let t185 = select(r7i.xyz, r9i.xyz, (r8i.xyz != vec3<i32>(0i)));
    r7i.x = t185.x;
    r7i.y = t185.y;
    r7i.z = t185.z;
    // 300: add r7.xyz, -r6.xyzx, r7.xyzx
    let t186 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t186.x);
    r7i.y = bitcast<i32>(t186.y);
    r7i.z = bitcast<i32>(t186.z);
    // 301: mad_sat r6.xyz, r1.w, r7.xyzx, r6.xyzx
    let t187 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t187.x);
    r6i.y = bitcast<i32>(t187.y);
    r6i.z = bitcast<i32>(t187.z);
    // 302: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t9.xyzw, s6
    let t188 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xyzw;
    r7i.x = bitcast<i32>(t188.x);
    r7i.y = bitcast<i32>(t188.y);
    r7i.z = bitcast<i32>(t188.z);
    r7.w = t188.w;
    // 303: mul_sat r0.z, r3.y, r7.w
    let t189 = saturate(bitcast<f32>(r3i.y) * r7.w);
    r0i.z = bitcast<i32>(t189);
    // 304: lt r3.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t190 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r3i.x = t190.x;
    r3i.y = t190.y;
    r3i.z = t190.z;
    // 305: mad r8.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t191 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r8i.x = bitcast<i32>(t191.x);
    r8i.y = bitcast<i32>(t191.y);
    r8i.z = bitcast<i32>(t191.z);
    // 306: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t192 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t192.x);
    r8i.y = bitcast<i32>(t192.y);
    r8i.z = bitcast<i32>(t192.z);
    // 307: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t193 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t193.x);
    r7i.y = bitcast<i32>(t193.y);
    r7i.z = bitcast<i32>(t193.z);
    // 308: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t194 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t194.x);
    r7i.y = bitcast<i32>(t194.y);
    r7i.z = bitcast<i32>(t194.z);
    // 309: movc r3.xyz, r3.xyzx, r8.xyzx, r7.xyzx
    let t195 = select(r7i.xyz, r8i.xyz, (r3i.xyz != vec3<i32>(0i)));
    r3i.x = t195.x;
    r3i.y = t195.y;
    r3i.z = t195.z;
    // 310: add r3.xyz, -r6.xyzx, r3.xyzx
    let t196 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t196.x);
    r3i.y = bitcast<i32>(t196.y);
    r3i.z = bitcast<i32>(t196.z);
    // 311: mad_sat r3.xyz, r0.z, r3.xyzx, r6.xyzx
    let t197 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r3i.x = bitcast<i32>(t197.x);
    r3i.y = bitcast<i32>(t197.y);
    r3i.z = bitcast<i32>(t197.z);
    // 312: mad r3.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r3.xyzx
    let t198 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t198.x);
    r3i.y = bitcast<i32>(t198.y);
    r3i.z = bitcast<i32>(t198.z);
    // 313: mad r2.xyz, cb4[17].w, r3.xyzx, r2.xyzx
    let t199 = m.ext[17].www * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r2.xyz;
    r2.x = t199.x;
    r2.y = t199.y;
    r2.z = t199.z;
    // 314: mad r0.zw, v5.xxxy, cb4[15].xxxy, cb4[15].zzzw
    let t200 = v5.xy * m.ext[15].xy + m.ext[15].zw;
    r0i.z = bitcast<i32>(t200.x);
    r0i.w = bitcast<i32>(t200.y);
    // 315: sample_indexable(texture2d) r0.zw, r0.zwzz, t10.ywxz, s11
    let t201 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).xz;
    r0i.z = bitcast<i32>(t201.x);
    r0i.w = bitcast<i32>(t201.y);
    // 316: mul r0.z, r0.z, cb4[2].w
    let t202 = bitcast<f32>(r0i.z) * m.ext[2].w;
    r0i.z = bitcast<i32>(t202);
    // 317: add r3.xyz, -r2.xyzx, cb4[2].xyzx
    let t203 = (-r2.xyz) + m.ext[2].xyz;
    r3i.x = bitcast<i32>(t203.x);
    r3i.y = bitcast<i32>(t203.y);
    r3i.z = bitcast<i32>(t203.z);
    // 318: mad r2.xyz, r0.z, r3.xyzx, r2.xyzx
    let t204 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r2.xyz;
    r2.x = t204.x;
    r2.y = t204.y;
    r2.z = t204.z;
    // 319: dp3 r0.z, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t205 = dot(r2.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t205);
    // 320: add r3.xyz, -r2.xyzx, r0.z
    let t206 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3i.x = bitcast<i32>(t206.x);
    r3i.y = bitcast<i32>(t206.y);
    r3i.z = bitcast<i32>(t206.z);
    // 321: mad r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r2.xyzx
    let t207 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + r2.xyz;
    r3i.x = bitcast<i32>(t207.x);
    r3i.y = bitcast<i32>(t207.y);
    r3i.z = bitcast<i32>(t207.z);
    // 322: add r4.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t208 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r4i.x = bitcast<i32>(t208.x);
    r4i.y = bitcast<i32>(t208.y);
    r4i.z = bitcast<i32>(t208.z);
    // 323: dp3 r0.z, r4.xyzx, r4.xyzx
    let t209 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r0i.z = bitcast<i32>(t209);
    // 324: rsq r0.z, r0.z
    let t210 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t210);
    // 325: mul r4.xyz, r0.z, r4.xyzx
    let t211 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t211.x);
    r4i.y = bitcast<i32>(t211.y);
    r4i.z = bitcast<i32>(t211.z);
    // 326: dp3 r0.z, r4.xyzx, r5.xyzx
    let t212 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r0i.z = bitcast<i32>(t212);
    // 327: add r0.z, r0.z, l(1.00000000e+00)
    let t213 = bitcast<f32>(r0i.z) + 1.0;
    r0i.z = bitcast<i32>(t213);
    // 328: mad_sat r4.y, r0.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t214 = saturate(bitcast<f32>(r0i.z) * -0.5 + 1.0);
    r4i.y = bitcast<i32>(t214);
    // 329: mul r0.z, r4.y, l(5.00000000e-01)
    let t215 = bitcast<f32>(r4i.y) * 0.5;
    r0i.z = bitcast<i32>(t215);
    // 330: add r3.xyz, r3.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t216 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r3i.x = bitcast<i32>(t216.x);
    r3i.y = bitcast<i32>(t216.y);
    r3i.z = bitcast<i32>(t216.z);
    // 331: mad r3.xyz, r0.z, r3.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t217 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r3i.x = bitcast<i32>(t217.x);
    r3i.y = bitcast<i32>(t217.y);
    r3i.z = bitcast<i32>(t217.z);
    // 332: mul r3.xyz, r2.xyzx, r3.xyzx
    let t218 = r2.xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t218.x);
    r3i.y = bitcast<i32>(t218.y);
    r3i.z = bitcast<i32>(t218.z);
    // 333: mad r6.xyz, r3.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t219 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r6i.x = bitcast<i32>(t219.x);
    r6i.y = bitcast<i32>(t219.y);
    r6i.z = bitcast<i32>(t219.z);
    // 334: add r0.z, r6.y, r6.x
    let t220 = bitcast<f32>(r6i.y) + bitcast<f32>(r6i.x);
    r0i.z = bitcast<i32>(t220);
    // 335: add r0.z, r6.z, r0.z
    let t221 = bitcast<f32>(r6i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t221);
    // 336: mad r7.xyz, r0.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t222 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r7i.x = bitcast<i32>(t222.x);
    r7i.y = bitcast<i32>(t222.y);
    r7i.z = bitcast<i32>(t222.z);
    // 337: mad r0.z, r7.x, l(7.50000000e-01), l(1.00000000e+00)
    let t223 = bitcast<f32>(r7i.x) * 0.75 + 1.0;
    r0i.z = bitcast<i32>(t223);
    // 338: dp3 r1.w, v7.xyzx, v7.xyzx
    let t224 = dot(v7.xyz, v7.xyz);
    r1i.w = bitcast<i32>(t224);
    // 339: rsq r1.w, r1.w
    let t225 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t225);
    // 340: mul r8.xyz, r1.w, v7.xyzx
    let t226 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * v7.xyz;
    r8i.x = bitcast<i32>(t226.x);
    r8i.y = bitcast<i32>(t226.y);
    r8i.z = bitcast<i32>(t226.z);
    // 341: max r4.z, cb0[7].y, cb0[7].x
    let t227 = max(ac_light_color().y, ac_light_color().x);
    r4i.z = bitcast<i32>(t227);
    // 342: max r4.z, r4.z, cb0[7].z
    let t228 = max(bitcast<f32>(r4i.z), ac_light_color().z);
    r4i.z = bitcast<i32>(t228);
    // 343: add r4.z, r4.z, l(1.00000001e-07)
    let t229 = bitcast<f32>(r4i.z) + 1.0e-7;
    r4i.z = bitcast<i32>(t229);
    // 344: div r9.xyz, cb0[7].xyzx, r4.z
    let t230 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z));
    r9i.x = bitcast<i32>(t230.x);
    r9i.y = bitcast<i32>(t230.y);
    r9i.z = bitcast<i32>(t230.z);
    // 345: dp3 r6.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r6.w = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 346: mul_sat r6.w, r6.w, l(1.00000000e+01)
    r6.w = saturate(r6.w * 10.0);
    // 347: mad r7.x, r6.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t231 = r6.w * -2.0 + 3.0;
    r7i.x = bitcast<i32>(t231);
    // 348: mul r6.w, r6.w, r6.w
    r6.w = r6.w * r6.w;
    // 349: mul r6.w, r6.w, r7.x
    r6.w = r6.w * bitcast<f32>(r7i.x);
    // 350: dp3 r7.x, cb0[6].xyzx, cb0[6].xyzx
    let t232 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r7i.x = bitcast<i32>(t232);
    // 351: max r7.x, r7.x, l(1.17549435e-38)
    let t233 = max(bitcast<f32>(r7i.x), 1.1754944e-38);
    r7i.x = bitcast<i32>(t233);
    // 352: rsq r7.x, r7.x
    let t234 = inverseSqrt(bitcast<f32>(r7i.x));
    r7i.x = bitcast<i32>(t234);
    // 353: mul r10.xyz, r7.x, cb0[6].xyzx
    let t235 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r10.x = t235.x;
    r10.y = t235.y;
    r10.z = t235.z;
    // 354: min r6.w, r6.w, l(1.00000000e+00)
    r6.w = min(r6.w, 1.0);
    // 355: mad r11.xyz, cb0[6].xyzx, r7.x, -r1.xyzx
    let t236 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r11.x = t236.x;
    r11.y = t236.y;
    r11i.z = bitcast<i32>(t236.z);
    // 356: mad r11.xyz, r6.w, r11.xyzx, r1.xyzx
    let t237 = r6.www * vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r11.x = t237.x;
    r11.y = t237.y;
    r11i.z = bitcast<i32>(t237.z);
    // 357: dp3 r6.w, r11.xyzx, r5.xyzx
    r6.w = dot(vec3<f32>(r11.x, r11.y, bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    // 358: mov_sat r7.w, r6.w
    r7.w = saturate(r6.w);
    // 359: mad r11.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t238 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r11.x = t238.x;
    r11.y = t238.y;
    // 360: sample_indexable(texture2d) r11.xy, r11.xyxx, t11.xyzw, s13
    let t239 = ac_sample(detail_tex, 2u, r11.xy, vec4<f32>(0.0)).xy;
    r11.x = t239.x;
    r11.y = t239.y;
    // 361: add r8.w, -r11.y, l(1.00000000e+00)
    r8.w = (-r11.y) + 1.0;
    // 362: add r9.w, -r8.w, l(1.00000000e+00)
    r9.w = (-r8.w) + 1.0;
    // 363: mov_sat r10.w, r9.w
    r10.w = saturate(r9.w);
    // 364: add r11.y, -r10.w, l(1.00000000e+00)
    r11.y = (-r10.w) + 1.0;
    // 365: mul r7.w, r7.w, r11.y
    r7.w = r7.w * r11.y;
    // 366: mul r7.w, r7.w, l(9.52381015e-01)
    r7.w = r7.w * 0.952381;
    // 367: sample_c_lz_indexable(texture2d) r11.y, v4.xyxx, t13.x, s0, v4.z
    r11.y = ac_shadow;
    // 368: add r11.z, -cb3[27].x, l(1.00000000e+00)
    let t240 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r11i.z = bitcast<i32>(t240);
    // 369: mad r11.y, r11.y, cb3[27].x, r11.z
    r11.y = r11.y * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r11i.z);
    // 370: ge r11.z, l(0.00000000e+00), v4.z
    r11i.z = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 371: ge r11.w, v4.z, l(1.00000000e+00)
    r11i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 372: or r11.z, r11.w, r11.z
    r11i.z = r11i.w | r11i.z;
    // 373: movc r11.y, r11.z, l(1.00000000e+00), r11.y
    r11.y = select(r11.y, 1.0, (r11i.z != i32(0i)));
    // 374: mul r11.y, r11.y, cb2[11].z
    r11.y = r11.y * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 375: sample_indexable(texture2d) r7.w, r7.w, t12.xzwy, s12
    r7.w = textureSampleLevel(lamp_tex, ramp_samp, r7.ww, 0.0).y;
    // 376: div r0.xy, r0.xyxx, v1.w
    let t241 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t241.x);
    r0i.y = bitcast<i32>(t241.y);
    // 377: min r11.z, cb0[11].x, cb2[11].y
    let t242 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r11i.z = bitcast<i32>(t242);
    // 378: ftoi r11.z, r11.z
    r11i.z = i32(bitcast<f32>(r11i.z));
    // 379: add r12.xyz, v2.xyzx, -cb0[20].xyzx
    let t243 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r12i.x = bitcast<i32>(t243.x);
    r12i.y = bitcast<i32>(t243.y);
    r12i.z = bitcast<i32>(t243.z);
    // 380: dp3 r11.w, r12.xyzx, r12.xyzx
    let t244 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r11i.w = bitcast<i32>(t244);
    // 381: mad_sat r11.w, r11.w, cb3[31].x, cb3[31].y
    let t245 = saturate(bitcast<f32>(r11i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r11i.w = bitcast<i32>(t245);
    // 382: mov r12.xyzw, l(0, 0, 0, 0)
    r12i = vec4<i32>(0i, 0i, 0i, 0i);
    // 383: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 384: uge r13.x, r12.w, r11.z
        r13i.x = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r11i.z));
        // 385: breakp_nz r13.x
        if (r13i.x != 0i) { break; }
        // 386: ushr r13.x, r12.w, l(2)
        r13i.x = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 387: and r13.y, r12.w, l(3)
        r13i.y = r12i.w & 3i;
        // 388: dp4 r13.x, cb2[r13.x + 12].xyzw, icb[r13.y + 0].xyzw
        let t246 = dot(ac_per_draw(r13i.x + 12).xyzw, ac_acs_t1_icb[r13i.y + 0].xyzw);
        r13i.x = bitcast<i32>(t246);
        // 389: ftoi r13.x, r13.x
        r13i.x = i32(bitcast<f32>(r13i.x));
        // 390: mad r13.yzw, -v2.xxyz, cb1[r13.x + 0].w, cb1[r13.x + 0].xxyz
        let t247 = (-v2.xyz) * ac_add_light(i, r13i.x, 0).www + ac_add_light(i, r13i.x, 0).xyz;
        r13i.y = bitcast<i32>(t247.x);
        r13i.z = bitcast<i32>(t247.y);
        r13i.w = bitcast<i32>(t247.z);
        // 391: dp3 r14.x, r13.yzwy, r13.yzwy
        let t248 = dot(vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)));
        r14i.x = bitcast<i32>(t248);
        // 392: max r14.x, r14.x, l(6.10351563e-05)
        let t249 = max(bitcast<f32>(r14i.x), 6.1035156e-5);
        r14i.x = bitcast<i32>(t249);
        // 393: rsq r14.y, r14.x
        let t250 = inverseSqrt(bitcast<f32>(r14i.x));
        r14i.y = bitcast<i32>(t250);
        // 394: mul r13.yzw, r13.yyzw, r14.y
        let t251 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y));
        r13i.y = bitcast<i32>(t251.x);
        r13i.z = bitcast<i32>(t251.y);
        r13i.w = bitcast<i32>(t251.z);
        // 395: rcp r14.y, r14.x
        let t252 = 1.0 / bitcast<f32>(r14i.x);
        r14i.y = bitcast<i32>(t252);
        // 396: mul r14.x, r14.x, cb1[r13.x + 512].x
        let t253 = bitcast<f32>(r14i.x) * ac_add_light(i, r13i.x, 512).x;
        r14i.x = bitcast<i32>(t253);
        // 397: mad r14.x, -r14.x, r14.x, l(1.00000000e+00)
        let t254 = (-bitcast<f32>(r14i.x)) * bitcast<f32>(r14i.x) + 1.0;
        r14i.x = bitcast<i32>(t254);
        // 398: max r14.x, r14.x, l(0.00000000e+00)
        let t255 = max(bitcast<f32>(r14i.x), 0.0);
        r14i.x = bitcast<i32>(t255);
        // 399: mul r14.x, r14.x, r14.x
        let t256 = bitcast<f32>(r14i.x) * bitcast<f32>(r14i.x);
        r14i.x = bitcast<i32>(t256);
        // 400: mul r14.x, r14.x, r14.y
        let t257 = bitcast<f32>(r14i.x) * bitcast<f32>(r14i.y);
        r14i.x = bitcast<i32>(t257);
        // 401: dp3 r14.y, cb1[r13.x + 768].xyzx, r13.yzwy
        let t258 = dot(ac_add_light(i, r13i.x, 768).xyz, vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)));
        r14i.y = bitcast<i32>(t258);
        // 402: mad_sat r14.y, r14.y, cb1[r13.x + 512].z, cb1[r13.x + 512].w
        let t259 = saturate(bitcast<f32>(r14i.y) * ac_add_light(i, r13i.x, 512).z + ac_add_light(i, r13i.x, 512).w);
        r14i.y = bitcast<i32>(t259);
        // 403: mul r14.y, r14.y, r14.y
        let t260 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.y);
        r14i.y = bitcast<i32>(t260);
        // 404: mul r14.x, r14.y, r14.x
        let t261 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x);
        r14i.x = bitcast<i32>(t261);
        // 405: ftoi r14.y, cb3[r13.x + 33].w
        r14i.y = i32(ac_add_shadow(r13i.x, 33).w);
        // 406: ige r14.z, r14.y, l(0)
        r14i.z = select(i32(0i), i32(-1i), r14i.y >= 0i);
        // 407: if_nz r14.z
        if (r14i.z != 0i) {
            // 408: ne r14.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.x + 33].z
            r14i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.x, 33).z);
            // 409: if_nz r14.z
            if (r14i.z != 0i) {
                // 410: ge r15.xyz, |r13.wwzw|, |r13.yzyy|
                let t262 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.z))) >= abs(vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.y))));
                r15i.x = t262.x;
                r15i.y = t262.y;
                r15i.z = t262.z;
                // 411: and r14.z, r15.y, r15.x
                r14i.z = r15i.y & r15i.x;
                // 412: lt r15.xyw, -r13.wzwy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t263 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.z), bitcast<f32>(r13i.y))) < vec3<f32>(0.0, 0.0, 0.0));
                r15i.x = t263.x;
                r15i.y = t263.y;
                r15i.w = t263.z;
                // 413: movc r15.xy, r15.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t264 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r15i.xy != vec2<i32>(0i)));
                r15i.x = t264.x;
                r15i.y = t264.y;
                // 414: and r14.w, r15.w, l(1065353216)
                r14i.w = r15i.w & 1065353216i;
                // 415: movc r14.w, r15.z, r15.y, r14.w
                r14i.w = select(r14i.w, r15i.y, (r15i.z != i32(0i)));
                // 416: movc r14.z, r14.z, r15.x, r14.w
                r14i.z = select(r14i.w, r15i.x, (r14i.z != i32(0i)));
                // 417: round_z r14.w, cb3[r13.x + 33].w
                let t265 = trunc(ac_add_shadow(r13i.x, 33).w);
                r14i.w = bitcast<i32>(t265);
                // 418: add r14.z, r14.z, r14.w
                let t266 = bitcast<f32>(r14i.z) + bitcast<f32>(r14i.w);
                r14i.z = bitcast<i32>(t266);
                // 419: ftoi r14.y, r14.z
                r14i.y = i32(bitcast<f32>(r14i.z));
                // 420: endif
            }
            // 421: ishl r14.y, r14.y, l(2)
            r14i.y = r14i.y << (bitcast<u32>(2i) & u32(31u));
            // 422: mul r15.xyzw, v2.y, cb3[r14.y + 290].xyzw
            let t267 = v2.yyyy * ac_add_shadow(r14i.y, 290).xyzw;
            r15i.x = bitcast<i32>(t267.x);
            r15i.y = bitcast<i32>(t267.y);
            r15i.z = bitcast<i32>(t267.z);
            r15i.w = bitcast<i32>(t267.w);
            // 423: mad r15.xyzw, cb3[r14.y + 289].xyzw, v2.x, r15.xyzw
            let t268 = ac_add_shadow(r14i.y, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t268.x);
            r15i.y = bitcast<i32>(t268.y);
            r15i.z = bitcast<i32>(t268.z);
            r15i.w = bitcast<i32>(t268.w);
            // 424: mad r15.xyzw, cb3[r14.y + 291].xyzw, v2.z, r15.xyzw
            let t269 = ac_add_shadow(r14i.y, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t269.x);
            r15i.y = bitcast<i32>(t269.y);
            r15i.z = bitcast<i32>(t269.z);
            r15i.w = bitcast<i32>(t269.w);
            // 425: add r15.xyzw, r15.xyzw, cb3[r14.y + 292].xyzw
            let t270 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + ac_add_shadow(r14i.y, 292).xyzw;
            r15i.x = bitcast<i32>(t270.x);
            r15i.y = bitcast<i32>(t270.y);
            r15i.z = bitcast<i32>(t270.z);
            r15i.w = bitcast<i32>(t270.w);
            // 426: div r14.yzw, r15.xxyz, r15.w
            let t271 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r14i.y = bitcast<i32>(t271.x);
            r14i.z = bitcast<i32>(t271.y);
            r14i.w = bitcast<i32>(t271.z);
            // 427: sample_c_lz_indexable(texture2d) r14.y, r14.yzyy, t14.x, s0, r14.w
            let t272 = 1.0;
            r14i.y = bitcast<i32>(t272);
            // 428: add r14.z, l(1.00000000e+00), -cb3[r13.x + 33].x
            let t273 = 1.0 + (-ac_add_shadow(r13i.x, 33).x);
            r14i.z = bitcast<i32>(t273);
            // 429: mad r14.y, r14.y, cb3[r13.x + 33].x, r14.z
            let t274 = bitcast<f32>(r14i.y) * ac_add_shadow(r13i.x, 33).x + bitcast<f32>(r14i.z);
            r14i.y = bitcast<i32>(t274);
            // 430: ge r14.z, l(0.00000000e+00), r14.w
            r14i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r14i.w));
            // 431: ge r14.w, r14.w, l(1.00000000e+00)
            r14i.w = select(i32(0i), i32(-1i), bitcast<f32>(r14i.w) >= 1.0);
            // 432: or r14.z, r14.w, r14.z
            r14i.z = r14i.w | r14i.z;
            // 433: movc r14.y, r14.z, l(1.00000000e+00), r14.y
            r14i.y = select(r14i.y, bitcast<i32>(1.0), (r14i.z != i32(0i)));
            // 434: else
        } else {
            // 435: mov r14.y, l(1.00000000e+00)
            r14i.y = bitcast<i32>(1.0);
            // 436: endif
        }
        // 437: add r14.z, -r14.y, l(1.00000000e+00)
        let t275 = (-bitcast<f32>(r14i.y)) + 1.0;
        r14i.z = bitcast<i32>(t275);
        // 438: mad r14.y, r11.w, r14.z, r14.y
        let t276 = bitcast<f32>(r11i.w) * bitcast<f32>(r14i.z) + bitcast<f32>(r14i.y);
        r14i.y = bitcast<i32>(t276);
        // 439: and r14.z, cb2[10].x, cb1[r13.x + 1280].x
        r14i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.x, 1280).x);
        // 440: mul r14.x, r14.y, r14.x
        let t277 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x);
        r14i.x = bitcast<i32>(t277);
        // 441: mul r14.xyw, r14.x, cb1[r13.x + 256].xyxz
        let t278 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) * ac_add_light(i, r13i.x, 256).xyz;
        r14i.x = bitcast<i32>(t278.x);
        r14i.y = bitcast<i32>(t278.y);
        r14i.w = bitcast<i32>(t278.z);
        // 442: dp3_sat r13.x, r5.xyzx, r13.yzwy
        let t279 = saturate(dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.z), bitcast<f32>(r13i.w))));
        r13i.x = bitcast<i32>(t279);
        // 443: mad r13.xyz, r14.xywx, r13.x, r12.xyzx
        let t280 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
        r13i.x = bitcast<i32>(t280.x);
        r13i.y = bitcast<i32>(t280.y);
        r13i.z = bitcast<i32>(t280.z);
        // 444: movc r12.xyz, r14.z, r13.xyzx, r12.xyzx
        let t281 = select(r12i.xyz, r13i.xyz, (r14i.zzz != vec3<i32>(0i)));
        r12i.x = t281.x;
        r12i.y = t281.y;
        r12i.z = t281.z;
        // 445: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 446: endloop
    }
    // 447: mov r13.xyz, l(0, 0, 0, 0)
    let t282 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t282.x;
    r13i.y = t282.y;
    r13i.z = t282.z;
    // 448: mov r12.w, l(0)
    r12i.w = 0i;
    // 449: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 450: uge r13.w, r12.w, r11.z
        r13i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r11i.z));
        // 451: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 452: ushr r13.w, r12.w, l(2)
        r13i.w = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 453: and r14.x, r12.w, l(3)
        r14i.x = r12i.w & 3i;
        // 454: dp4 r13.w, cb2[r13.w + 12].xyzw, icb[r14.x + 0].xyzw
        let t283 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_t1_icb[r14i.x + 0].xyzw);
        r13i.w = bitcast<i32>(t283);
        // 455: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 456: mad r14.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t284 = (-v2.xyz) * ac_add_light(i, r13i.w, 0).www + ac_add_light(i, r13i.w, 0).xyz;
        r14i.x = bitcast<i32>(t284.x);
        r14i.y = bitcast<i32>(t284.y);
        r14i.z = bitcast<i32>(t284.z);
        // 457: dp3 r14.w, r14.xyzx, r14.xyzx
        let t285 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r14i.w = bitcast<i32>(t285);
        // 458: max r14.w, r14.w, l(6.10351563e-05)
        let t286 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t286);
        // 459: rsq r15.x, r14.w
        let t287 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.x = bitcast<i32>(t287);
        // 460: mul r14.xyz, r14.xyzx, r15.x
        let t288 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x));
        r14i.x = bitcast<i32>(t288.x);
        r14i.y = bitcast<i32>(t288.y);
        r14i.z = bitcast<i32>(t288.z);
        // 461: rcp r15.x, r14.w
        let t289 = 1.0 / bitcast<f32>(r14i.w);
        r15i.x = bitcast<i32>(t289);
        // 462: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t290 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.w, 512).x;
        r14i.w = bitcast<i32>(t290);
        // 463: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t291 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t291);
        // 464: max r14.w, r14.w, l(0.00000000e+00)
        let t292 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t292);
        // 465: mul r14.w, r14.w, r14.w
        let t293 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t293);
        // 466: mul r14.w, r14.w, r15.x
        let t294 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t294);
        // 467: dp3 r15.x, cb1[r13.w + 768].xyzx, r14.xyzx
        let t295 = dot(ac_add_light(i, r13i.w, 768).xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r15i.x = bitcast<i32>(t295);
        // 468: mad_sat r15.x, r15.x, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t296 = saturate(bitcast<f32>(r15i.x) * ac_add_light(i, r13i.w, 512).z + ac_add_light(i, r13i.w, 512).w);
        r15i.x = bitcast<i32>(t296);
        // 469: mul r15.x, r15.x, r15.x
        let t297 = bitcast<f32>(r15i.x) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t297);
        // 470: mul r14.w, r14.w, r15.x
        let t298 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t298);
        // 471: ftoi r15.x, cb3[r13.w + 33].w
        r15i.x = i32(ac_add_shadow(r13i.w, 33).w);
        // 472: ige r15.y, r15.x, l(0)
        r15i.y = select(i32(0i), i32(-1i), r15i.x >= 0i);
        // 473: if_nz r15.y
        if (r15i.y != 0i) {
            // 474: ne r15.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r15i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.w, 33).z);
            // 475: if_nz r15.y
            if (r15i.y != 0i) {
                // 476: ge r15.yzw, |r14.zzzy|, |r14.xxyx|
                let t299 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) >= abs(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))));
                r15i.y = t299.x;
                r15i.z = t299.y;
                r15i.w = t299.z;
                // 477: and r15.y, r15.z, r15.y
                r15i.y = r15i.z & r15i.y;
                // 478: lt r16.xyz, -r14.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t300 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t300.x;
                r16i.y = t300.y;
                r16i.z = t300.z;
                // 479: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t301 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t301.x;
                r16i.y = t301.y;
                // 480: and r15.z, r16.z, l(1065353216)
                r15i.z = r16i.z & 1065353216i;
                // 481: movc r15.z, r15.w, r16.y, r15.z
                r15i.z = select(r15i.z, r16i.y, (r15i.w != i32(0i)));
                // 482: movc r15.y, r15.y, r16.x, r15.z
                r15i.y = select(r15i.z, r16i.x, (r15i.y != i32(0i)));
                // 483: round_z r15.z, cb3[r13.w + 33].w
                let t302 = trunc(ac_add_shadow(r13i.w, 33).w);
                r15i.z = bitcast<i32>(t302);
                // 484: add r15.y, r15.y, r15.z
                let t303 = bitcast<f32>(r15i.y) + bitcast<f32>(r15i.z);
                r15i.y = bitcast<i32>(t303);
                // 485: ftoi r15.x, r15.y
                r15i.x = i32(bitcast<f32>(r15i.y));
                // 486: endif
            }
            // 487: ishl r15.x, r15.x, l(2)
            r15i.x = r15i.x << (bitcast<u32>(2i) & u32(31u));
            // 488: mul r16.xyzw, v2.y, cb3[r15.x + 290].xyzw
            let t304 = v2.yyyy * ac_add_shadow(r15i.x, 290).xyzw;
            r16i.x = bitcast<i32>(t304.x);
            r16i.y = bitcast<i32>(t304.y);
            r16i.z = bitcast<i32>(t304.z);
            r16.w = t304.w;
            // 489: mad r16.xyzw, cb3[r15.x + 289].xyzw, v2.x, r16.xyzw
            let t305 = ac_add_shadow(r15i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t305.x);
            r16i.y = bitcast<i32>(t305.y);
            r16i.z = bitcast<i32>(t305.z);
            r16.w = t305.w;
            // 490: mad r16.xyzw, cb3[r15.x + 291].xyzw, v2.z, r16.xyzw
            let t306 = ac_add_shadow(r15i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t306.x);
            r16i.y = bitcast<i32>(t306.y);
            r16i.z = bitcast<i32>(t306.z);
            r16.w = t306.w;
            // 491: add r15.xyzw, r16.xyzw, cb3[r15.x + 292].xyzw
            let t307 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + ac_add_shadow(r15i.x, 292).xyzw;
            r15i.x = bitcast<i32>(t307.x);
            r15i.y = bitcast<i32>(t307.y);
            r15i.z = bitcast<i32>(t307.z);
            r15i.w = bitcast<i32>(t307.w);
            // 492: div r15.xyz, r15.xyzx, r15.w
            let t308 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t308.x);
            r15i.y = bitcast<i32>(t308.y);
            r15i.z = bitcast<i32>(t308.z);
            // 493: sample_c_lz_indexable(texture2d) r15.x, r15.xyxx, t14.x, s0, r15.z
            let t309 = 1.0;
            r15i.x = bitcast<i32>(t309);
            // 494: add r15.y, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t310 = 1.0 + (-ac_add_shadow(r13i.w, 33).x);
            r15i.y = bitcast<i32>(t310);
            // 495: mad r15.x, r15.x, cb3[r13.w + 33].x, r15.y
            let t311 = bitcast<f32>(r15i.x) * ac_add_shadow(r13i.w, 33).x + bitcast<f32>(r15i.y);
            r15i.x = bitcast<i32>(t311);
            // 496: ge r15.y, l(0.00000000e+00), r15.z
            r15i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r15i.z));
            // 497: ge r15.z, r15.z, l(1.00000000e+00)
            r15i.z = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= 1.0);
            // 498: or r15.y, r15.z, r15.y
            r15i.y = r15i.z | r15i.y;
            // 499: movc r15.x, r15.y, l(1.00000000e+00), r15.x
            r15i.x = select(r15i.x, bitcast<i32>(1.0), (r15i.y != i32(0i)));
            // 500: else
        } else {
            // 501: mov r15.x, l(1.00000000e+00)
            r15i.x = bitcast<i32>(1.0);
            // 502: endif
        }
        // 503: add r15.y, -r15.x, l(1.00000000e+00)
        let t312 = (-bitcast<f32>(r15i.x)) + 1.0;
        r15i.y = bitcast<i32>(t312);
        // 504: mad r15.x, r11.w, r15.y, r15.x
        let t313 = bitcast<f32>(r11i.w) * bitcast<f32>(r15i.y) + bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t313);
        // 505: and r15.y, cb2[10].x, cb1[r13.w + 1280].x
        r15i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.w, 1280).x);
        // 506: mul r14.w, r14.w, r15.x
        let t314 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t314);
        // 507: mul r15.xzw, r14.w, cb1[r13.w + 256].xxyz
        let t315 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.w, 256).xyz;
        r15i.x = bitcast<i32>(t315.x);
        r15i.z = bitcast<i32>(t315.y);
        r15i.w = bitcast<i32>(t315.z);
        // 508: dp3 r13.w, r14.xyzx, r5.xyzx
        let t316 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
        r13i.w = bitcast<i32>(t316);
        // 509: mad r13.w, r13.w, l(5.00000000e-01), l(5.00000000e-01)
        let t317 = bitcast<f32>(r13i.w) * 0.5 + 0.5;
        r13i.w = bitcast<i32>(t317);
        // 510: mad r14.xyz, r13.w, r15.xzwx, r13.xyzx
        let t318 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t318.x);
        r14i.y = bitcast<i32>(t318.y);
        r14i.z = bitcast<i32>(t318.z);
        // 511: movc r13.xyz, r15.y, r14.xyzx, r13.xyzx
        let t319 = select(r13i.xyz, r14i.xyz, (r15i.yyy != vec3<i32>(0i)));
        r13i.x = t319.x;
        r13i.y = t319.y;
        r13i.z = t319.z;
        // 512: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 513: endloop
    }
    // 514: add r13.xyz, -r12.xyzx, r13.xyzx
    let t320 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t320.x);
    r13i.y = bitcast<i32>(t320.y);
    r13i.z = bitcast<i32>(t320.z);
    // 515: mad r12.xyz, r13.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r12.xyzx
    let t321 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t321.x);
    r12i.y = bitcast<i32>(t321.y);
    r12i.z = bitcast<i32>(t321.z);
    // 516: log r13.xyz, r12.xyzx
    let t322 = log2(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r13i.x = bitcast<i32>(t322.x);
    r13i.y = bitcast<i32>(t322.y);
    r13i.z = bitcast<i32>(t322.z);
    // 517: mul r13.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t323 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t323.x);
    r13i.y = bitcast<i32>(t323.y);
    r13i.z = bitcast<i32>(t323.z);
    // 518: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t324 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t324.x);
    r13i.y = bitcast<i32>(t324.y);
    r13i.z = bitcast<i32>(t324.z);
    // 519: min r13.xyz, r13.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t325 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r13i.x = bitcast<i32>(t325.x);
    r13i.y = bitcast<i32>(t325.y);
    r13i.z = bitcast<i32>(t325.z);
    // 520: mov_sat r12.xyz, r12.xyzx
    let t326 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t326.x);
    r12i.y = bitcast<i32>(t326.y);
    r12i.z = bitcast<i32>(t326.z);
    // 521: add r12.xyz, r13.xyzx, r12.xyzx
    let t327 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t327.x);
    r12i.y = bitcast<i32>(t327.y);
    r12i.z = bitcast<i32>(t327.z);
    // 522: dp3 r11.z, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t328 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r11i.z = bitcast<i32>(t328);
    // 523: add r11.w, -r7.w, l(1.00000000e+00)
    let t329 = (-r7.w) + 1.0;
    r11i.w = bitcast<i32>(t329);
    // 524: mad_sat r11.w, r11.y, r11.w, r11.z
    let t330 = saturate(r11.y * bitcast<f32>(r11i.w) + bitcast<f32>(r11i.z));
    r11i.w = bitcast<i32>(t330);
    // 525: add r13.xy, r11.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t331 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec2<f32>(-0.7, -0.3);
    r13i.x = bitcast<i32>(t331.x);
    r13i.y = bitcast<i32>(t331.y);
    // 526: mul_sat r13.xy, r13.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t332 = saturate(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r13i.x = bitcast<i32>(t332.x);
    r13i.y = bitcast<i32>(t332.y);
    // 527: mad r13.zw, r13.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t333 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r13i.z = bitcast<i32>(t333.x);
    r13i.w = bitcast<i32>(t333.y);
    // 528: mul r13.xy, r13.xyxx, r13.xyxx
    let t334 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y));
    r13i.x = bitcast<i32>(t334.x);
    r13i.y = bitcast<i32>(t334.y);
    // 529: mul r13.xy, r13.xyxx, r13.zwzz
    let t335 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t335.x);
    r13i.y = bitcast<i32>(t335.y);
    // 530: min r13.xy, r13.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t336 = min(vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)), vec2<f32>(1.0, 1.0));
    r13i.x = bitcast<i32>(t336.x);
    r13i.y = bitcast<i32>(t336.y);
    // 531: max r12.w, r7.w, r13.x
    let t337 = max(r7.w, bitcast<f32>(r13i.x));
    r12i.w = bitcast<i32>(t337);
    // 532: mad r14.xyz, r10.xyzx, l(-1.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t338 = r10.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r14i.x = bitcast<i32>(t338.x);
    r14i.y = bitcast<i32>(t338.y);
    r14i.z = bitcast<i32>(t338.z);
    // 533: max r14.xyz, r14.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t339 = max(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r14i.x = bitcast<i32>(t339.x);
    r14i.y = bitcast<i32>(t339.y);
    r14i.z = bitcast<i32>(t339.z);
    // 534: min r14.xyz, r14.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t340 = min(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r14i.x = bitcast<i32>(t340.x);
    r14i.y = bitcast<i32>(t340.y);
    r14i.z = bitcast<i32>(t340.z);
    // 535: add r14.xyz, r1.xyzx, r14.xyzx
    let t341 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t341.x);
    r14i.y = bitcast<i32>(t341.y);
    r14i.z = bitcast<i32>(t341.z);
    // 536: dp3 r13.z, r14.xyzx, r14.xyzx
    let t342 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r13i.z = bitcast<i32>(t342);
    // 537: max r13.z, r13.z, l(1.17549435e-38)
    let t343 = max(bitcast<f32>(r13i.z), 1.1754944e-38);
    r13i.z = bitcast<i32>(t343);
    // 538: rsq r13.z, r13.z
    let t344 = inverseSqrt(bitcast<f32>(r13i.z));
    r13i.z = bitcast<i32>(t344);
    // 539: mul r14.xyz, r13.z, r14.xyzx
    let t345 = vec3<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.z), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t345.x);
    r14i.y = bitcast<i32>(t345.y);
    r14i.z = bitcast<i32>(t345.z);
    // 540: dp3 r13.z, r8.xyzx, r14.xyzx
    let t346 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r13i.z = bitcast<i32>(t346);
    // 541: add r14.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t347 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r14i.x = bitcast<i32>(t347.x);
    r14i.y = bitcast<i32>(t347.y);
    r14i.z = bitcast<i32>(t347.z);
    r14i.w = bitcast<i32>(t347.w);
    // 542: dp3 r13.w, r14.yzwy, r14.yzwy
    let t348 = dot(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
    r13i.w = bitcast<i32>(t348);
    // 543: sqrt r13.w, r13.w
    let t349 = sqrt(bitcast<f32>(r13i.w));
    r13i.w = bitcast<i32>(t349);
    // 544: div_sat r14.x, r14.x, r13.w
    let t350 = saturate(bitcast<f32>(r14i.x) / bitcast<f32>(r13i.w));
    r14i.x = bitcast<i32>(t350);
    // 545: add r14.xy, r14.x, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t351 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r14i.x = bitcast<i32>(t351.x);
    r14i.y = bitcast<i32>(t351.y);
    // 546: mul r14.xy, r14.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t352 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r14i.x = bitcast<i32>(t352.x);
    r14i.y = bitcast<i32>(t352.y);
    // 547: mov_sat r14.x, r14.x
    let t353 = saturate(bitcast<f32>(r14i.x));
    r14i.x = bitcast<i32>(t353);
    // 548: mul r14.z, r14.x, l(5.00000000e-01)
    let t354 = bitcast<f32>(r14i.x) * 0.5;
    r14i.z = bitcast<i32>(t354);
    // 549: max r14.y, r14.y, l(0.00000000e+00)
    let t355 = max(bitcast<f32>(r14i.y), 0.0);
    r14i.y = bitcast<i32>(t355);
    // 550: mad r14.x, -r14.x, l(5.00000000e-01), l(1.00000000e+00)
    let t356 = (-bitcast<f32>(r14i.x)) * 0.5 + 1.0;
    r14i.x = bitcast<i32>(t356);
    // 551: mad r14.x, r14.y, r14.x, r14.z
    let t357 = bitcast<f32>(r14i.y) * bitcast<f32>(r14i.x) + bitcast<f32>(r14i.z);
    r14i.x = bitcast<i32>(t357);
    // 552: add r14.z, r14.x, l(5.49999997e-02)
    let t358 = bitcast<f32>(r14i.x) + 0.055;
    r14i.z = bitcast<i32>(t358);
    // 553: mul r14.yz, r14.xxzx, l(0.00000000e+00, 7.73993805e-02, 9.47867334e-01, 0.00000000e+00)
    let t359 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.z)) * vec2<f32>(0.07739938, 0.94786733);
    r14i.y = bitcast<i32>(t359.x);
    r14i.z = bitcast<i32>(t359.y);
    // 554: log r14.z, r14.z
    let t360 = log2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t360);
    // 555: mul r14.z, r14.z, l(2.40000010e+00)
    let t361 = bitcast<f32>(r14i.z) * 2.4;
    r14i.z = bitcast<i32>(t361);
    // 556: exp r14.z, r14.z
    let t362 = exp2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t362);
    // 557: ge r14.x, l(4.04499993e-02), r14.x
    r14i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.x));
    // 558: movc r14.x, r14.x, r14.y, r14.z
    r14i.x = select(r14i.z, r14i.y, (r14i.x != i32(0i)));
    // 559: mad r14.y, -r14.x, l(-5.00000000e-01), r13.z
    let t363 = (-bitcast<f32>(r14i.x)) * -0.5 + bitcast<f32>(r13i.z);
    r14i.y = bitcast<i32>(t363);
    // 560: mad r14.z, -r14.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t364 = (-bitcast<f32>(r14i.x)) * -0.5 + 1.0;
    r14i.z = bitcast<i32>(t364);
    // 561: div r14.y, r14.y, r14.z
    let t365 = bitcast<f32>(r14i.y) / bitcast<f32>(r14i.z);
    r14i.y = bitcast<i32>(t365);
    // 562: add r14.z, r14.y, l(2.00000003e-01)
    let t366 = bitcast<f32>(r14i.y) + 0.2;
    r14i.z = bitcast<i32>(t366);
    // 563: mul r14.yz, r14.yyzy, l(0.00000000e+00, 7.69230783e-01, 7.69230783e-01, 0.00000000e+00)
    let t367 = vec2<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec2<f32>(0.7692308, 0.7692308);
    r14i.y = bitcast<i32>(t367.x);
    r14i.z = bitcast<i32>(t367.y);
    // 564: max r15.xyz, r9.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t368 = max(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r15i.x = bitcast<i32>(t368.x);
    r15i.y = bitcast<i32>(t368.y);
    r15i.z = bitcast<i32>(t368.z);
    // 565: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t369 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t369.x);
    r15i.y = bitcast<i32>(t369.y);
    r15i.z = bitcast<i32>(t369.z);
    // 566: dp3 r14.w, r15.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t370 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r14i.w = bitcast<i32>(t370);
    // 567: ge r15.w, r15.y, r15.z
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.y) >= bitcast<f32>(r15i.z));
    // 568: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 569: add r16.xy, -r15.zyzz, r15.yzyy
    let t371 = (-vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) + vec2<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r16i.x = bitcast<i32>(t371.x);
    r16i.y = bitcast<i32>(t371.y);
    // 570: mad r16.xy, r15.w, r16.xyxx, r15.zyzz
    let t372 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) + vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y));
    r16i.x = bitcast<i32>(t372.x);
    r16i.y = bitcast<i32>(t372.y);
    // 571: ge r15.w, r15.x, r16.x
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r15i.x) >= bitcast<f32>(r16i.x));
    // 572: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 573: mov r16.z, r15.x
    r16i.z = r15i.x;
    // 574: add r17.xyz, -r16.xyzx, r16.zyxz
    let t373 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x));
    r17.x = t373.x;
    r17.y = t373.y;
    r17.z = t373.z;
    // 575: mad r16.xyz, r15.w, r17.xyzx, r16.xyzx
    let t374 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r17.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t374.x);
    r16i.y = bitcast<i32>(t374.y);
    r16i.z = bitcast<i32>(t374.z);
    // 576: min r15.w, r16.y, r16.z
    let t375 = min(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r15i.w = bitcast<i32>(t375);
    // 577: add r15.w, -r15.w, r16.x
    let t376 = (-bitcast<f32>(r15i.w)) + bitcast<f32>(r16i.x);
    r15i.w = bitcast<i32>(t376);
    // 578: add r16.x, r16.x, l(1.00000001e-10)
    let t377 = bitcast<f32>(r16i.x) + 1.0e-10;
    r16i.x = bitcast<i32>(t377);
    // 579: div r15.w, r15.w, r16.x
    let t378 = bitcast<f32>(r15i.w) / bitcast<f32>(r16i.x);
    r15i.w = bitcast<i32>(t378);
    // 580: mad r14.w, r14.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t379 = bitcast<f32>(r14i.w) * -0.3 + 0.3;
    r14i.w = bitcast<i32>(t379);
    // 581: max r4.z, r4.z, l(0.00000000e+00)
    let t380 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t380);
    // 582: max r14.w, r4.z, r14.w
    let t381 = max(bitcast<f32>(r4i.z), bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t381);
    // 583: mul r15.xyz, r14.w, r15.xyzx
    let t382 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t382.x);
    r15i.y = bitcast<i32>(t382.y);
    r15i.z = bitcast<i32>(t382.z);
    // 584: mad r14.w, r15.w, l(2.50000000e-01), l(1.00000000e+00)
    let t383 = bitcast<f32>(r15i.w) * 0.25 + 1.0;
    r14i.w = bitcast<i32>(t383);
    // 585: mul r15.xyz, r14.w, r15.xyzx
    let t384 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t384.x);
    r15i.y = bitcast<i32>(t384.y);
    r15i.z = bitcast<i32>(t384.z);
    // 586: log r16.xyz, r15.xyzx
    let t385 = log2(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = bitcast<i32>(t385.x);
    r16i.y = bitcast<i32>(t385.y);
    r16i.z = bitcast<i32>(t385.z);
    // 587: mul r17.xyz, r16.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t386 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r17.x = t386.x;
    r17.y = t386.y;
    r17.z = t386.z;
    // 588: max r17.xyz, r17.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t387 = max(r17.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r17.x = t387.x;
    r17.y = t387.y;
    r17.z = t387.z;
    // 589: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t388 = min(r17.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r17.x = t388.x;
    r17.y = t388.y;
    r17.z = t388.z;
    // 590: mov_sat r15.xyzw, r15.xyzw
    let t389 = saturate(vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r15i.x = bitcast<i32>(t389.x);
    r15i.y = bitcast<i32>(t389.y);
    r15i.z = bitcast<i32>(t389.z);
    r15i.w = bitcast<i32>(t389.w);
    // 591: add r17.xyz, r17.xyzx, r15.xyzx
    let t390 = r17.xyz + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r17.x = t390.x;
    r17.y = t390.y;
    r17.z = t390.z;
    // 592: dp3 r14.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t391 = dot(r17.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r14i.w = bitcast<i32>(t391);
    // 593: mad r11.w, r11.w, l(6.99999988e-01), l(3.00000012e-01)
    let t392 = bitcast<f32>(r11i.w) * 0.7 + 0.3;
    r11i.w = bitcast<i32>(t392);
    // 594: mad r14.w, r14.w, l(8.00000012e-01), l(2.00000003e-01)
    let t393 = bitcast<f32>(r14i.w) * 0.8 + 0.2;
    r14i.w = bitcast<i32>(t393);
    // 595: mul r11.w, r11.w, r14.w
    let t394 = bitcast<f32>(r11i.w) * bitcast<f32>(r14i.w);
    r11i.w = bitcast<i32>(t394);
    // 596: min r18.xy, r11.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t395 = min(vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)), vec2<f32>(1.0, 10.0));
    r18.x = t395.x;
    r18.y = t395.y;
    // 597: sample_indexable(texture2d) r11.w, r14.z, t12.xzwy, s12
    let t396 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)), 0.0).y;
    r11i.w = bitcast<i32>(t396);
    // 598: mad_sat r11.w, r11.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t397 = saturate(bitcast<f32>(r11i.w) * 1.2 + -0.3);
    r11i.w = bitcast<i32>(t397);
    // 599: sample_indexable(texture2d) r14.y, r14.y, t12.xyzw, s12
    let t398 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)), 0.0).y;
    r14i.y = bitcast<i32>(t398);
    // 600: mov_sat r14.y, r14.y
    let t399 = saturate(bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t399);
    // 601: add r14.z, -r18.x, l(1.00000000e+00)
    let t400 = (-r18.x) + 1.0;
    r14i.z = bitcast<i32>(t400);
    // 602: max r14.z, r12.w, r14.z
    let t401 = max(bitcast<f32>(r12i.w), bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t401);
    // 603: add r14.y, -r11.w, r14.y
    let t402 = (-bitcast<f32>(r11i.w)) + bitcast<f32>(r14i.y);
    r14i.y = bitcast<i32>(t402);
    // 604: mad r11.w, r14.z, r14.y, r11.w
    let t403 = bitcast<f32>(r14i.z) * bitcast<f32>(r14i.y) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t403);
    // 605: mul r8.xyz, r8.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t404 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(1.0, -1.1, 1.0);
    r8i.x = bitcast<i32>(t404.x);
    r8i.y = bitcast<i32>(t404.y);
    r8i.z = bitcast<i32>(t404.z);
    // 606: dp3 r8.x, r8.xyzx, r1.xyzx
    let t405 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.x = bitcast<i32>(t405);
    // 607: add r8.yz, r6.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t406 = r6.ww + vec2<f32>(0.5, 1.0);
    r8i.y = bitcast<i32>(t406.x);
    r8i.z = bitcast<i32>(t406.y);
    // 608: add_sat r8.y, r8.y, r8.y
    let t407 = saturate(bitcast<f32>(r8i.y) + bitcast<f32>(r8i.y));
    r8i.y = bitcast<i32>(t407);
    // 609: add r14.y, -cb4[21].z, l(1.00000000e+00)
    let t408 = (-m.ext[21].z) + 1.0;
    r14i.y = bitcast<i32>(t408);
    // 610: add r14.z, -r9.w, l(1.00000000e+00)
    let t409 = (-r9.w) + 1.0;
    r14i.z = bitcast<i32>(t409);
    // 611: mov_sat r14.w, r14.z
    let t410 = saturate(bitcast<f32>(r14i.z));
    r14i.w = bitcast<i32>(t410);
    // 612: min r14.y, r14.w, r14.y
    let t411 = min(bitcast<f32>(r14i.w), bitcast<f32>(r14i.y));
    r14i.y = bitcast<i32>(t411);
    // 613: mad r1.w, v7.y, r1.w, l(1.00000000e+00)
    let t412 = v7.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t412);
    // 614: mul_sat r1.w, r1.w, l(5.00000000e-01)
    let t413 = saturate(bitcast<f32>(r1i.w) * 0.5);
    r1i.w = bitcast<i32>(t413);
    // 615: add r16.w, -r12.w, l(1.00000000e+00)
    r16.w = (-bitcast<f32>(r12i.w)) + 1.0;
    // 616: max r1.w, r1.w, r16.w
    let t414 = max(bitcast<f32>(r1i.w), r16.w);
    r1i.w = bitcast<i32>(t414);
    // 617: mul r1.w, r11.w, r1.w
    let t415 = bitcast<f32>(r11i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t415);
    // 618: add r8.x, r8.x, l(6.00000024e-01)
    let t416 = bitcast<f32>(r8i.x) + 0.6;
    r8i.x = bitcast<i32>(t416);
    // 619: mad_sat r8.x, r8.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t417 = saturate(bitcast<f32>(r8i.x) * -4.1666665 + 5.0);
    r8i.x = bitcast<i32>(t417);
    // 620: mul r1.w, r1.w, r8.x
    let t418 = bitcast<f32>(r1i.w) * bitcast<f32>(r8i.x);
    r1i.w = bitcast<i32>(t418);
    // 621: mul r1.w, r8.y, r1.w
    let t419 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t419);
    // 622: mul r8.x, r14.y, r1.w
    let t420 = bitcast<f32>(r14i.y) * bitcast<f32>(r1i.w);
    r8i.x = bitcast<i32>(t420);
    // 623: mul r0.z, r0.z, r8.x
    let t421 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.x);
    r0i.z = bitcast<i32>(t421);
    // 624: mul r0.z, r1.w, r0.z
    let t422 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t422);
    // 625: mad r19.xyzw, r18.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r19 = r18.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 626: add r1.w, r18.y, l(-1.00000000e+00)
    let t423 = r18.y + -1.0;
    r1i.w = bitcast<i32>(t423);
    // 627: mul r1.w, r1.w, l(1.11111112e-01)
    let t424 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t424);
    // 628: max r1.w, r1.w, l(0.00000000e+00)
    let t425 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t425);
    // 629: add r18.yzw, -r19.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t426 = (-r19.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r18.y = t426.x;
    r18.z = t426.y;
    r18.w = t426.z;
    // 630: mad r18.yzw, r1.w, r18.yyzw, r19.xxyz
    let t427 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.yzw + r19.xyz;
    r18.y = t427.x;
    r18.z = t427.y;
    r18.w = t427.z;
    // 631: add_sat r18.yzw, r7.y, r18.yyzw
    let t428 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + r18.yzw);
    r18.y = t428.x;
    r18.z = t428.y;
    r18.w = t428.z;
    // 632: mad r19.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r5.xyzx
    let t429 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r19.x = t429.x;
    r19.y = t429.y;
    r19.z = t429.z;
    // 633: dp3 r1.w, r19.xyzx, r19.xyzx
    let t430 = dot(r19.xyz, r19.xyz);
    r1i.w = bitcast<i32>(t430);
    // 634: max r1.w, r1.w, l(1.17549435e-38)
    let t431 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t431);
    // 635: rsq r1.w, r1.w
    let t432 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t432);
    // 636: mul r19.xyz, r1.w, r19.xyzx
    let t433 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r19.xyz;
    r19.x = t433.x;
    r19.y = t433.y;
    r19.z = t433.z;
    // 637: dp3 r1.w, r10.xyzx, r19.xyzx
    let t434 = dot(r10.xyz, r19.xyz);
    r1i.w = bitcast<i32>(t434);
    // 638: add r1.w, r1.w, l(3.00000000e+00)
    let t435 = bitcast<f32>(r1i.w) + 3.0;
    r1i.w = bitcast<i32>(t435);
    // 639: mul_sat r1.w, r1.w, l(2.50000000e-01)
    let t436 = saturate(bitcast<f32>(r1i.w) * 0.25);
    r1i.w = bitcast<i32>(t436);
    // 640: mad r19.xyz, r17.xyzx, r1.w, -r18.yzwy
    let t437 = r17.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-r18.yzw);
    r19.x = t437.x;
    r19.y = t437.y;
    r19.z = t437.z;
    // 641: mad r19.xyz, r18.x, r19.xyzx, r18.yzwy
    let t438 = r18.xxx * r19.xyz + r18.yzw;
    r19.x = t438.x;
    r19.y = t438.y;
    r19.z = t438.z;
    // 642: max r1.w, r7.w, l(0.00000000e+00)
    let t439 = max(r7.w, 0.0);
    r1i.w = bitcast<i32>(t439);
    // 643: max r1.w, r10.w, r1.w
    let t440 = max(r10.w, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t440);
    // 644: max r1.w, r10.w, r1.w
    let t441 = max(r10.w, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t441);
    // 645: add r7.y, r1.w, r13.x
    let t442 = bitcast<f32>(r1i.w) + bitcast<f32>(r13i.x);
    r7i.y = bitcast<i32>(t442);
    // 646: min r7.y, r7.y, l(1.00000000e+00)
    let t443 = min(bitcast<f32>(r7i.y), 1.0);
    r7i.y = bitcast<i32>(t443);
    // 647: mov_sat r20.xyz, r19.xyzx
    let t444 = saturate(r19.xyz);
    r20.x = t444.x;
    r20.y = t444.y;
    r20.z = t444.z;
    // 648: mad r21.xyz, r20.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t445 = r20.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t445.x;
    r21.y = t445.y;
    r21.z = t445.z;
    // 649: dp3 r7.w, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 650: add r22.xyz, -r21.xyzx, r7.w
    let t446 = (-r21.xyz) + r7.www;
    r22.x = t446.x;
    r22.y = t446.y;
    r22.z = t446.z;
    // 651: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t447 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t447.x;
    r21.y = t447.y;
    r21.z = t447.z;
    // 652: mad r22.xyz, r20.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t448 = r20.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t448.x;
    r22.y = t448.y;
    r22.z = t448.z;
    // 653: dp3 r7.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 654: add r23.xyz, -r22.xyzx, r7.w
    let t449 = (-r22.xyz) + r7.www;
    r23.x = t449.x;
    r23.y = t449.y;
    r23.z = t449.z;
    // 655: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t450 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t450.x;
    r22.y = t450.y;
    r22.z = t450.z;
    // 656: add r22.xyz, -r21.xyzx, r22.xyzx
    let t451 = (-r21.xyz) + r22.xyz;
    r22.x = t451.x;
    r22.y = t451.y;
    r22.z = t451.z;
    // 657: mad r21.xyz, r12.w, r22.xyzx, r21.xyzx
    let t452 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * r22.xyz + r21.xyz;
    r21.x = t452.x;
    r21.y = t452.y;
    r21.z = t452.z;
    // 658: mad r22.xyz, r9.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t453 = r9.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t453.x;
    r22.y = t453.y;
    r22.z = t453.z;
    // 659: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 660: mad r7.w, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    r7.w = r22.x * 0.5 + 0.5;
    // 661: mul r23.xyz, r7.w, r12.xyzx
    let t454 = r7.www * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r23.x = t454.x;
    r23.y = t454.y;
    r23.z = t454.z;
    // 662: mul_sat r8.x, cb4[16].w, l(8.99999976e-01)
    let t455 = saturate(m.ext[16].w * 0.9);
    r8i.x = bitcast<i32>(t455);
    // 663: add r8.y, r8.x, l(5.00000000e-01)
    let t456 = bitcast<f32>(r8i.x) + 0.5;
    r8i.y = bitcast<i32>(t456);
    // 664: min r8.y, r8.y, l(1.00000000e+00)
    let t457 = min(bitcast<f32>(r8i.y), 1.0);
    r8i.y = bitcast<i32>(t457);
    // 665: add r11.w, r4.z, l(-1.00000000e+00)
    let t458 = bitcast<f32>(r4i.z) + -1.0;
    r11i.w = bitcast<i32>(t458);
    // 666: add_sat r12.w, -r11.w, l(1.00000000e+00)
    let t459 = saturate((-bitcast<f32>(r11i.w)) + 1.0);
    r12i.w = bitcast<i32>(t459);
    // 667: and r14.y, v10.x, l(1065353216)
    r14i.y = select(0i, -1i, front) & 1065353216i;
    // 668: mul r0.z, r0.z, r14.y
    let t460 = bitcast<f32>(r0i.z) * bitcast<f32>(r14i.y);
    r0i.z = bitcast<i32>(t460);
    // 669: mad r12.xyz, r12.xyzx, r7.w, r21.xyzx
    let t461 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * r7.www + r21.xyz;
    r12i.x = bitcast<i32>(t461.x);
    r12i.y = bitcast<i32>(t461.y);
    r12i.z = bitcast<i32>(t461.z);
    // 670: mul r12.xyz, r0.z, r12.xyzx
    let t462 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t462.x);
    r12i.y = bitcast<i32>(t462.y);
    r12i.z = bitcast<i32>(t462.z);
    // 671: mul r12.xyz, r8.y, r12.xyzx
    let t463 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t463.x);
    r12i.y = bitcast<i32>(t463.y);
    r12i.z = bitcast<i32>(t463.z);
    // 672: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t464 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t464.x;
    r21.y = t464.y;
    r21.z = t464.z;
    // 673: dp3 r0.z, r21.xyzx, r21.xyzx
    let t465 = dot(r21.xyz, r21.xyz);
    r0i.z = bitcast<i32>(t465);
    // 674: sqrt r0.z, r0.z
    let t466 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t466);
    // 675: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t467 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t467);
    // 676: max r0.z, r0.z, l(0.00000000e+00)
    let t468 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t468);
    // 677: mul r12.xyz, r0.z, r12.xyzx
    let t469 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t469.x);
    r12i.y = bitcast<i32>(t469.y);
    r12i.z = bitcast<i32>(t469.z);
    // 678: max r0.z, r12.w, r13.y
    let t470 = max(bitcast<f32>(r12i.w), bitcast<f32>(r13i.y));
    r0i.z = bitcast<i32>(t470);
    // 679: mul r12.xyz, r0.z, r12.xyzx
    let t471 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t471.x);
    r12i.y = bitcast<i32>(t471.y);
    r12i.z = bitcast<i32>(t471.z);
    // 680: mul_sat r12.xyz, r12.xyzx, cb0[7].xyzx
    let t472 = saturate(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)) * ac_light_color().xyz);
    r12i.x = bitcast<i32>(t472.x);
    r12i.y = bitcast<i32>(t472.y);
    r12i.z = bitcast<i32>(t472.z);
    // 681: mul r21.xy, r8.x, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t473 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec2<f32>(-0.6, 0.8);
    r21.x = t473.x;
    r21.y = t473.y;
    // 682: mad r7.w, r8.x, l(6.70000017e-01), l(3.30000013e-01)
    r7.w = bitcast<f32>(r8i.x) * 0.67 + 0.33;
    // 683: dp3 r8.y, r5.xyzx, r1.xyzx
    let t474 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.y = bitcast<i32>(t474);
    // 684: add r12.w, -r8.y, l(1.00000000e+00)
    let t475 = (-bitcast<f32>(r8i.y)) + 1.0;
    r12i.w = bitcast<i32>(t475);
    // 685: max r12.w, r12.w, l(9.99999975e-05)
    let t476 = max(bitcast<f32>(r12i.w), 0.0001);
    r12i.w = bitcast<i32>(t476);
    // 686: mul r16.w, r12.w, r12.w
    r16.w = bitcast<f32>(r12i.w) * bitcast<f32>(r12i.w);
    // 687: mul r17.w, r12.w, r16.w
    let t477 = bitcast<f32>(r12i.w) * r16.w;
    r17i.w = bitcast<i32>(t477);
    // 688: mul r17.w, r17.w, l(2.50000000e-01)
    let t478 = bitcast<f32>(r17i.w) * 0.25;
    r17i.w = bitcast<i32>(t478);
    // 689: min r4.x, r17.w, l(1.00000000e+00)
    let t479 = min(bitcast<f32>(r17i.w), 1.0);
    r4i.x = bitcast<i32>(t479);
    // 690: movc r17.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r17i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 691: mul r4.xy, r4.xyxx, r17.w
    let t480 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r4i.x = bitcast<i32>(t480.x);
    r4i.y = bitcast<i32>(t480.y);
    // 692: mul r21.zw, r4.xxxy, r7.w
    let t481 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * r7.ww;
    r21.z = t481.x;
    r21.w = t481.y;
    // 693: ge r17.w, r2.y, r2.z
    r17i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 694: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 695: mov r24.xy, r2.zyzz
    let t482 = vec2<i32>(bitcast<i32>(r2.z), bitcast<i32>(r2.y));
    r24i.x = t482.x;
    r24i.y = t482.y;
    // 696: mov r24.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t483 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r24.z = bitcast<f32>(t483.x);
    r24i.w = t483.y;
    // 697: add r25.xy, r2.yzyy, -r24.xyxx
    let t484 = r2.yz + (-vec2<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y)));
    r25i.x = bitcast<i32>(t484.x);
    r25i.y = bitcast<i32>(t484.y);
    // 698: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t485 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r25i.z = t485.x;
    r25i.w = t485.y;
    // 699: mad r24.xyzw, r17.w, r25.xyzw, r24.xyzw
    let t486 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t486.x);
    r24i.y = bitcast<i32>(t486.y);
    r24.z = t486.z;
    r24i.w = bitcast<i32>(t486.w);
    // 700: ge r17.w, r2.x, r24.x
    r17i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r24i.x));
    // 701: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 702: mov r25.xyz, r24.xywx
    let t487 = r24i.xyw;
    r25i.x = t487.x;
    r25i.y = t487.y;
    r25i.z = t487.z;
    // 703: mov r25.w, r2.x
    r25i.w = bitcast<i32>(r2.x);
    // 704: mov r24.xyw, r25.wywx
    let t488 = r25i.wyx;
    r24i.x = t488.x;
    r24i.y = t488.y;
    r24i.w = t488.z;
    // 705: add r24.xyzw, -r25.xyzw, r24.xyzw
    let t489 = (-vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w))) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t489.x);
    r24i.y = bitcast<i32>(t489.y);
    r24.z = t489.z;
    r24i.w = bitcast<i32>(t489.w);
    // 706: mad r24.xyzw, r17.w, r24.xyzw, r25.xyzw
    let t490 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w)) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r24i.x = bitcast<i32>(t490.x);
    r24i.y = bitcast<i32>(t490.y);
    r24.z = t490.z;
    r24i.w = bitcast<i32>(t490.w);
    // 707: min r17.w, r24.y, r24.w
    let t491 = min(bitcast<f32>(r24i.y), bitcast<f32>(r24i.w));
    r17i.w = bitcast<i32>(t491);
    // 708: add r17.w, -r17.w, r24.x
    let t492 = (-bitcast<f32>(r17i.w)) + bitcast<f32>(r24i.x);
    r17i.w = bitcast<i32>(t492);
    // 709: add r20.w, -r24.y, r24.w
    r20.w = (-bitcast<f32>(r24i.y)) + bitcast<f32>(r24i.w);
    // 710: mad r22.x, r17.w, l(6.00000000e+00), l(1.00000001e-10)
    r22.x = bitcast<f32>(r17i.w) * 6.0 + 1.0e-10;
    // 711: div r20.w, r20.w, r22.x
    r20.w = r20.w / r22.x;
    // 712: add r20.w, r20.w, r24.z
    r20.w = r20.w + r24.z;
    // 713: add r22.x, r24.x, l(1.00000001e-10)
    r22.x = bitcast<f32>(r24i.x) + 1.0e-10;
    // 714: div r17.w, r17.w, r22.x
    let t493 = bitcast<f32>(r17i.w) / r22.x;
    r17i.w = bitcast<i32>(t493);
    // 715: mul r22.x, r24.x, l(5.00000000e+01)
    r22.x = bitcast<f32>(r24i.x) * 50.0;
    // 716: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 717: mad r22.w, r17.w, l(5.00000000e-01), l(5.00000000e-01)
    r22.w = bitcast<f32>(r17i.w) * 0.5 + 0.5;
    // 718: mul r22.x, r22.x, r22.w
    r22.x = r22.x * r22.w;
    // 719: mad r22.w, r24.x, l(-4.00000006e-01), l(1.20000005e+00)
    r22.w = bitcast<f32>(r24i.x) * -0.4 + 1.2;
    // 720: mul_sat r22.x, r22.w, r22.x
    r22.x = saturate(r22.w * r22.x);
    // 721: add r24.xyz, |r20.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t494 = abs(r20.www) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r24i.x = bitcast<i32>(t494.x);
    r24i.y = bitcast<i32>(t494.y);
    r24.z = t494.z;
    // 722: frc r24.xyz, r24.xyzx
    let t495 = fract(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z));
    r24i.x = bitcast<i32>(t495.x);
    r24i.y = bitcast<i32>(t495.y);
    r24.z = t495.z;
    // 723: mad r24.xyz, r24.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t496 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r24i.x = bitcast<i32>(t496.x);
    r24i.y = bitcast<i32>(t496.y);
    r24.z = t496.z;
    // 724: add_sat r24.xyz, |r24.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t497 = saturate(abs(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r24i.x = bitcast<i32>(t497.x);
    r24i.y = bitcast<i32>(t497.y);
    r24.z = t497.z;
    // 725: add r24.xyz, r24.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t498 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r24i.x = bitcast<i32>(t498.x);
    r24i.y = bitcast<i32>(t498.y);
    r24.z = t498.z;
    // 726: mad r24.xyz, r22.x, r24.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t499 = r22.xxx * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t499.x);
    r24i.y = bitcast<i32>(t499.y);
    r24.z = t499.z;
    // 727: add_sat r17.w, r17.w, r17.w
    let t500 = saturate(bitcast<f32>(r17i.w) + bitcast<f32>(r17i.w));
    r17i.w = bitcast<i32>(t500);
    // 728: mad r24.xyz, r24.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t501 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r24i.x = bitcast<i32>(t501.x);
    r24i.y = bitcast<i32>(t501.y);
    r24.z = t501.z;
    // 729: mad r24.xyz, r17.w, r24.xyzx, -r18.yzwy
    let t502 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + (-r18.yzw);
    r24i.x = bitcast<i32>(t502.x);
    r24i.y = bitcast<i32>(t502.y);
    r24.z = t502.z;
    // 730: mad r22.xw, r18.x, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, -8.99999976e-01), l(4.00000006e-01, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t503 = r18.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.x = t503.x;
    r22.w = t503.y;
    // 731: add r6.w, r6.w, r19.w
    r6.w = r6.w + r19.w;
    // 732: add r17.w, -r22.x, l(1.00000000e+00)
    let t504 = (-r22.x) + 1.0;
    r17i.w = bitcast<i32>(t504);
    // 733: mul r6.w, r6.w, r17.w
    r6.w = r6.w * bitcast<f32>(r17i.w);
    // 734: add r17.w, r19.w, r19.w
    let t505 = r19.w + r19.w;
    r17i.w = bitcast<i32>(t505);
    // 735: div r6.w, r6.w, r17.w
    r6.w = r6.w / bitcast<f32>(r17i.w);
    // 736: add_sat r6.w, r6.w, r22.x
    r6.w = saturate(r6.w + r22.x);
    // 737: min r6.w, r18.x, r6.w
    r6.w = min(r18.x, r6.w);
    // 738: add r24.xyz, r24.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t506 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r24i.x = bitcast<i32>(t506.x);
    r24i.y = bitcast<i32>(t506.y);
    r24.z = t506.z;
    // 739: mad r24.xyz, r6.w, r24.xyzx, r18.yzwy
    let t507 = r6.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r18.yzw;
    r24i.x = bitcast<i32>(t507.x);
    r24i.y = bitcast<i32>(t507.y);
    r24.z = t507.z;
    // 740: dp2 r6.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    r6.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z)));
    // 741: dp3 r17.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t508 = dot(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z), vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t508);
    // 742: mad r19.w, r9.w, l(-5.00000000e-01), r21.x
    r19.w = r9.w * -0.5 + r21.x;
    // 743: add r6.w, r6.w, r19.w
    r6.w = r6.w + r19.w;
    // 744: add r6.w, r6.w, l(3.00000012e-01)
    r6.w = r6.w + 0.3;
    // 745: add r25.xyz, -r24.xyzx, r17.w
    let t509 = (-vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r25i.x = bitcast<i32>(t509.x);
    r25i.y = bitcast<i32>(t509.y);
    r25i.z = bitcast<i32>(t509.z);
    // 746: mad r24.xyz, r6.w, r25.xyzx, r24.xyzx
    let t510 = r6.www * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z);
    r24i.x = bitcast<i32>(t510.x);
    r24i.y = bitcast<i32>(t510.y);
    r24.z = t510.z;
    // 747: mov r5.w, l(1.00000000e+00)
    r5.w = 1.0;
    // 748: dp4 r25.x, cb2[25].xyzw, r5.xyzw
    let t511 = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.x = bitcast<i32>(t511);
    // 749: dp4 r25.y, cb2[26].xyzw, r5.xyzw
    let t512 = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.y = bitcast<i32>(t512);
    // 750: dp4 r25.z, cb2[27].xyzw, r5.xyzw
    let t513 = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.z = bitcast<i32>(t513);
    // 751: mul r26.xyzw, r5.yzzx, r5.xyzz
    r26 = vec4<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.x)) * vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z));
    // 752: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 753: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 754: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 755: mul r5.w, r5.y, r5.y
    r5.w = bitcast<f32>(r5i.y) * bitcast<f32>(r5i.y);
    // 756: mad r5.w, r5.x, r5.x, -r5.w
    r5.w = bitcast<f32>(r5i.x) * bitcast<f32>(r5i.x) + (-r5.w);
    // 757: mad r26.xyz, cb2[31].xyzx, r5.w, r27.xyzx
    let t514 = ac_sh(6).xyz * r5.www + r27.xyz;
    r26.x = t514.x;
    r26.y = t514.y;
    r26.z = t514.z;
    // 758: add r25.xyz, r25.xyzx, r26.xyzx
    let t515 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r26.xyz;
    r25i.x = bitcast<i32>(t515.x);
    r25i.y = bitcast<i32>(t515.y);
    r25i.z = bitcast<i32>(t515.z);
    // 759: max r25.xyz, r25.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t516 = max(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r25i.x = bitcast<i32>(t516.x);
    r25i.y = bitcast<i32>(t516.y);
    r25i.z = bitcast<i32>(t516.z);
    // 760: dp3 r5.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 761: add r26.xyz, -r25.xyzx, r5.w
    let t517 = (-vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z))) + r5.www;
    r26.x = t517.x;
    r26.y = t517.y;
    r26.z = t517.z;
    // 762: mad_sat r25.xyz, r26.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r25.xyzx
    let t518 = saturate(r26.xyz * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)));
    r25i.x = bitcast<i32>(t518.x);
    r25i.y = bitcast<i32>(t518.y);
    r25i.z = bitcast<i32>(t518.z);
    // 763: max r5.w, r14.z, l(7.50000000e-01)
    r5.w = max(bitcast<f32>(r14i.z), 0.75);
    // 764: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 765: max r16.xyz, r16.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t519 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r16i.x = bitcast<i32>(t519.x);
    r16i.y = bitcast<i32>(t519.y);
    r16i.z = bitcast<i32>(t519.z);
    // 766: min r16.xyz, r16.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t520 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r16i.x = bitcast<i32>(t520.x);
    r16i.y = bitcast<i32>(t520.y);
    r16i.z = bitcast<i32>(t520.z);
    // 767: add r15.xyz, r15.xyzx, r16.xyzx
    let t521 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r15i.x = bitcast<i32>(t521.x);
    r15i.y = bitcast<i32>(t521.y);
    r15i.z = bitcast<i32>(t521.z);
    // 768: max r6.w, r15.y, r15.x
    r6.w = max(bitcast<f32>(r15i.y), bitcast<f32>(r15i.x));
    // 769: max r6.w, r15.z, r6.w
    r6.w = max(bitcast<f32>(r15i.z), r6.w);
    // 770: min r6.w, r6.w, l(2.09999990e+00)
    r6.w = min(r6.w, 2.1);
    // 771: add r6.w, r6.w, l(-1.00000000e+00)
    r6.w = r6.w + -1.0;
    // 772: mad r6.w, r6.w, l(4.54545438e-01), l(5.00000000e-01)
    r6.w = r6.w * 0.45454544 + 0.5;
    // 773: max r6.w, r6.w, l(5.00000000e-01)
    r6.w = max(r6.w, 0.5);
    // 774: mad r15.xyz, r25.xyzx, r5.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t522 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) * r5.www + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.x = bitcast<i32>(t522.x);
    r15i.y = bitcast<i32>(t522.y);
    r15i.z = bitcast<i32>(t522.z);
    // 775: mad r15.xyz, r6.w, r15.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t523 = r6.www * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r15i.x = bitcast<i32>(t523.x);
    r15i.y = bitcast<i32>(t523.y);
    r15i.z = bitcast<i32>(t523.z);
    // 776: add r5.w, -r22.y, r22.z
    r5.w = (-r22.y) + r22.z;
    // 777: mad r16.xyz, r15.xyzx, r5.w, r22.y
    let t524 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r5.www + r22.yyy;
    r16i.x = bitcast<i32>(t524.x);
    r16i.y = bitcast<i32>(t524.y);
    r16i.z = bitcast<i32>(t524.z);
    // 778: mul r22.xyz, r4.z, r9.xyzx
    let t525 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r22.x = t525.x;
    r22.y = t525.y;
    r22.z = t525.z;
    // 779: max r5.w, r22.y, r22.x
    r5.w = max(r22.y, r22.x);
    // 780: max r5.w, r22.z, r5.w
    r5.w = max(r22.z, r5.w);
    // 781: mul r5.w, r4.z, r5.w
    r5.w = bitcast<f32>(r4i.z) * r5.w;
    // 782: max r5.w, r5.w, l(0.00000000e+00)
    r5.w = max(r5.w, 0.0);
    // 783: min r5.w, r5.w, l(2.00000000e+00)
    r5.w = min(r5.w, 2.0);
    // 784: mad r22.xyz, r24.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t526 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r22.x = t526.x;
    r22.y = t526.y;
    r22.z = t526.z;
    // 785: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 786: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    r5.w = r5.w * 0.25 + 0.5;
    // 787: add r24.xyz, r16.xyzx, -r22.xyzx
    let t527 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-r22.xyz);
    r24i.x = bitcast<i32>(t527.x);
    r24i.y = bitcast<i32>(t527.y);
    r24.z = t527.z;
    // 788: mad r22.xyz, r5.w, r24.xyzx, r22.xyzx
    let t528 = r5.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r22.x = t528.x;
    r22.y = t528.y;
    r22.z = t528.z;
    // 789: mad r4.xy, -r7.w, r4.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t529 = (-r7.ww) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(1.0, 1.0);
    r4i.x = bitcast<i32>(t529.x);
    r4i.y = bitcast<i32>(t529.y);
    // 790: mad r24.xy, r9.w, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t530 = r9.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r24i.x = bitcast<i32>(t530.x);
    r24i.y = bitcast<i32>(t530.y);
    // 791: add r5.w, -r24.x, l(1.00000000e+00)
    r5.w = (-bitcast<f32>(r24i.x)) + 1.0;
    // 792: mad r15.xyz, r15.xyzx, r5.w, r24.x
    let t531 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r5.www + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.x), bitcast<f32>(r24i.x));
    r15i.x = bitcast<i32>(t531.x);
    r15i.y = bitcast<i32>(t531.y);
    r15i.z = bitcast<i32>(t531.z);
    // 793: dp3 r5.w, r15.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 794: add r24.xzw, -r15.xxyz, r5.w
    let t532 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + r5.www;
    r24i.x = bitcast<i32>(t532.x);
    r24.z = t532.y;
    r24i.w = bitcast<i32>(t532.z);
    // 795: mad_sat r15.xyz, r24.y, r24.xzwx, r15.xyzx
    let t533 = saturate(vec3<f32>(bitcast<f32>(r24i.y), bitcast<f32>(r24i.y), bitcast<f32>(r24i.y)) * vec3<f32>(bitcast<f32>(r24i.x), r24.z, bitcast<f32>(r24i.w)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t533.x);
    r15i.y = bitcast<i32>(t533.y);
    r15i.z = bitcast<i32>(t533.z);
    // 796: mul r5.w, r18.x, r7.y
    r5.w = r18.x * bitcast<f32>(r7i.y);
    // 797: mul r5.w, r8.x, r5.w
    r5.w = bitcast<f32>(r8i.x) * r5.w;
    // 798: mul r6.w, r5.w, l(7.50000000e-01)
    r6.w = r5.w * 0.75;
    // 799: mad r5.w, -r5.w, l(7.50000000e-01), l(1.00000000e+00)
    r5.w = (-r5.w) * 0.75 + 1.0;
    // 800: add r7.y, -r7.y, l(1.00000000e+00)
    let t534 = (-bitcast<f32>(r7i.y)) + 1.0;
    r7i.y = bitcast<i32>(t534);
    // 801: add r7.w, r11.z, r7.y
    r7.w = bitcast<f32>(r11i.z) + bitcast<f32>(r7i.y);
    // 802: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 803: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 804: mad r7.w, r21.y, r7.w, l(1.00000000e+00)
    r7.w = r21.y * r7.w + 1.0;
    // 805: mad r9.w, r10.w, l(-6.99999988e-01), l(1.00000000e+00)
    r9.w = r10.w * -0.7 + 1.0;
    // 806: min r7.w, r7.w, r9.w
    r7.w = min(r7.w, r9.w);
    // 807: mul r7.w, r18.x, r7.w
    r7.w = r18.x * r7.w;
    // 808: add r24.xyz, -r22.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t535 = (-r22.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t535.x);
    r24i.y = bitcast<i32>(t535.y);
    r24.z = t535.z;
    // 809: mad r24.xyz, r7.w, r24.xyzx, r22.xyzx
    let t536 = r7.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r24i.x = bitcast<i32>(t536.x);
    r24i.y = bitcast<i32>(t536.y);
    r24.z = t536.z;
    // 810: mov_sat r16.xyz, r16.xyzx
    let t537 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t537.x);
    r16i.y = bitcast<i32>(t537.y);
    r16i.z = bitcast<i32>(t537.z);
    // 811: add r19.xyz, r19.xyzx, -r20.xyzx
    let t538 = r19.xyz + (-r20.xyz);
    r19.x = t538.x;
    r19.y = t538.y;
    r19.z = t538.z;
    // 812: mad r19.xyz, r13.y, r19.xyzx, r20.xyzx
    let t539 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) * r19.xyz + r20.xyz;
    r19.x = t539.x;
    r19.y = t539.y;
    r19.z = t539.z;
    // 813: max r7.w, r17.y, r17.x
    r7.w = max(r17.y, r17.x);
    // 814: max r7.w, r17.z, r7.w
    r7.w = max(r17.z, r7.w);
    // 815: min r17.xy, r7.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t540 = min(r7.ww, vec2<f32>(10.0, 7.0));
    r17.x = t540.x;
    r17.y = t540.y;
    // 816: mad r19.xyz, r16.xyzx, r22.w, r19.xyzx
    let t541 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r22.www + r19.xyz;
    r19.x = t541.x;
    r19.y = t541.y;
    r19.z = t541.z;
    // 817: dp3 r7.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 818: add r9.w, r17.x, l(-1.00000000e+00)
    r9.w = r17.x + -1.0;
    // 819: add r17.xzw, -r19.xxyz, r7.w
    let t542 = (-r19.xyz) + r7.www;
    r17.x = t542.x;
    r17.z = t542.y;
    r17i.w = bitcast<i32>(t542.z);
    // 820: mad r17.xzw, -r9.w, r17.xxzw, r19.xxyz
    let t543 = (-r9.www) * vec3<f32>(r17.x, r17.z, bitcast<f32>(r17i.w)) + r19.xyz;
    r17.x = t543.x;
    r17.z = t543.y;
    r17i.w = bitcast<i32>(t543.z);
    // 821: min r4.z, r4.z, l(1.00000000e+00)
    let t544 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t544);
    // 822: dp3 r7.w, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 823: add r25.xyz, -r20.xyzx, r7.w
    let t545 = (-r20.xyz) + r7.www;
    r25i.x = bitcast<i32>(t545.x);
    r25i.y = bitcast<i32>(t545.y);
    r25i.z = bitcast<i32>(t545.z);
    // 824: mad r25.xyz, r4.z, r25.xyzx, r20.xyzx
    let t546 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r20.xyz;
    r25i.x = bitcast<i32>(t546.x);
    r25i.y = bitcast<i32>(t546.y);
    r25i.z = bitcast<i32>(t546.z);
    // 825: dp2 r4.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    let t547 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z)));
    r4i.z = bitcast<i32>(t547);
    // 826: add r7.w, r15.w, r17.y
    r7.w = bitcast<f32>(r15i.w) + r17.y;
    // 827: add r4.z, r4.z, r7.w
    let t548 = bitcast<f32>(r4i.z) + r7.w;
    r4i.z = bitcast<i32>(t548);
    // 828: add r4.z, r4.z, l(-8.00000012e-01)
    let t549 = bitcast<f32>(r4i.z) + -0.8;
    r4i.z = bitcast<i32>(t549);
    // 829: mad r4.z, r4.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t550 = bitcast<f32>(r4i.z) * -0.16129033 + 1.0;
    r4i.z = bitcast<i32>(t550);
    // 830: max r4.z, r4.z, l(3.30000013e-01)
    let t551 = max(bitcast<f32>(r4i.z), 0.33);
    r4i.z = bitcast<i32>(t551);
    // 831: min r4.z, r4.z, l(1.00000000e+00)
    let t552 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t552);
    // 832: dp3 r7.w, r9.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r7.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(0.8, 1.0, 0.6));
    // 833: add r9.xyz, r16.xyzx, r25.xyzx
    let t553 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z));
    r9i.x = bitcast<i32>(t553.x);
    r9i.y = bitcast<i32>(t553.y);
    r9i.z = bitcast<i32>(t553.z);
    // 834: mul_sat r9.xyz, r4.z, r9.xyzx
    let t554 = saturate(vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r9i.x = bitcast<i32>(t554.x);
    r9i.y = bitcast<i32>(t554.y);
    r9i.z = bitcast<i32>(t554.z);
    // 835: mul r4.z, r15.w, r18.x
    let t555 = bitcast<f32>(r15i.w) * r18.x;
    r4i.z = bitcast<i32>(t555);
    // 836: mul_sat r4.z, r7.w, r4.z
    let t556 = saturate(r7.w * bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t556);
    // 837: add r16.xyz, -r9.xyzx, r18.yzwy
    let t557 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + r18.yzw;
    r16i.x = bitcast<i32>(t557.x);
    r16i.y = bitcast<i32>(t557.y);
    r16i.z = bitcast<i32>(t557.z);
    // 838: mad r9.xyw, r4.z, r16.yzyx, r9.yzyx
    let t558 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.x)) + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.x));
    r9i.x = bitcast<i32>(t558.x);
    r9i.y = bitcast<i32>(t558.y);
    r9.w = t558.z;
    // 839: ge r4.z, r9.x, r9.y
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r9i.x) >= bitcast<f32>(r9i.y));
    // 840: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 841: mov r25.xy, r9.yxyy
    let t559 = r9i.yx;
    r25i.x = t559.x;
    r25i.y = t559.y;
    // 842: mov r25.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t560 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r25i.z = t560.x;
    r25i.w = t560.y;
    // 843: add r26.xy, r9.xyxx, -r25.xyxx
    let t561 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + (-vec2<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y)));
    r26.x = t561.x;
    r26.y = t561.y;
    // 844: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t562 = vec2<f32>(1.0, -1.0);
    r26.z = t562.x;
    r26.w = t562.y;
    // 845: mad r25.xyzw, r4.z, r26.xyzw, r25.xyzw
    let t563 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t563.x);
    r25i.y = bitcast<i32>(t563.y);
    r25i.z = bitcast<i32>(t563.z);
    r25i.w = bitcast<i32>(t563.w);
    // 846: ge r4.z, r9.w, r25.x
    r4i.z = select(i32(0i), i32(-1i), r9.w >= bitcast<f32>(r25i.x));
    // 847: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 848: mov r9.xyz, r25.xywx
    let t564 = r25i.xyw;
    r9i.x = t564.x;
    r9i.y = t564.y;
    r9i.z = t564.z;
    // 849: mov r25.xyw, r9.wywx
    let t565 = vec3<i32>(bitcast<i32>(r9.w), r9i.y, r9i.x);
    r25i.x = t565.x;
    r25i.y = t565.y;
    r25i.w = t565.z;
    // 850: add r25.xyzw, -r9.xyzw, r25.xyzw
    let t566 = (-vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w)) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t566.x);
    r25i.y = bitcast<i32>(t566.y);
    r25i.z = bitcast<i32>(t566.z);
    r25i.w = bitcast<i32>(t566.w);
    // 851: mad r9.xyzw, r4.z, r25.xyzw, r9.xyzw
    let t567 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w);
    r9i.x = bitcast<i32>(t567.x);
    r9i.y = bitcast<i32>(t567.y);
    r9i.z = bitcast<i32>(t567.z);
    r9.w = t567.w;
    // 852: min r4.z, r9.y, r9.w
    let t568 = min(bitcast<f32>(r9i.y), r9.w);
    r4i.z = bitcast<i32>(t568);
    // 853: add r4.z, -r4.z, r9.x
    let t569 = (-bitcast<f32>(r4i.z)) + bitcast<f32>(r9i.x);
    r4i.z = bitcast<i32>(t569);
    // 854: add r7.w, -r9.y, r9.w
    r7.w = (-bitcast<f32>(r9i.y)) + r9.w;
    // 855: mad r9.y, r4.z, l(6.00000000e+00), l(1.00000001e-10)
    let t570 = bitcast<f32>(r4i.z) * 6.0 + 1.0e-10;
    r9i.y = bitcast<i32>(t570);
    // 856: div r7.w, r7.w, r9.y
    r7.w = r7.w / bitcast<f32>(r9i.y);
    // 857: add r7.w, r7.w, r9.z
    r7.w = r7.w + bitcast<f32>(r9i.z);
    // 858: add r9.y, r9.x, l(1.00000001e-10)
    let t571 = bitcast<f32>(r9i.x) + 1.0e-10;
    r9i.y = bitcast<i32>(t571);
    // 859: div r4.z, r4.z, r9.y
    let t572 = bitcast<f32>(r4i.z) / bitcast<f32>(r9i.y);
    r4i.z = bitcast<i32>(t572);
    // 860: ge r9.y, r19.y, r19.z
    r9i.y = select(i32(0i), i32(-1i), r19.y >= r19.z);
    // 861: and r9.y, r9.y, l(1065353216)
    r9i.y = r9i.y & 1065353216i;
    // 862: add r9.z, -r19.z, r19.y
    let t573 = (-r19.z) + r19.y;
    r9i.z = bitcast<i32>(t573);
    // 863: mad r9.y, r9.y, r9.z, r19.z
    let t574 = bitcast<f32>(r9i.y) * bitcast<f32>(r9i.z) + r19.z;
    r9i.y = bitcast<i32>(t574);
    // 864: ge r9.z, r19.x, r9.y
    r9i.z = select(i32(0i), i32(-1i), r19.x >= bitcast<f32>(r9i.y));
    // 865: and r9.z, r9.z, l(1065353216)
    r9i.z = r9i.z & 1065353216i;
    // 866: add r9.w, -r9.y, r19.x
    r9.w = (-bitcast<f32>(r9i.y)) + r19.x;
    // 867: mad r9.y, r9.z, r9.w, r9.y
    let t575 = bitcast<f32>(r9i.z) * r9.w + bitcast<f32>(r9i.y);
    r9i.y = bitcast<i32>(t575);
    // 868: min r9.x, r9.x, r9.y
    let t576 = min(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r9i.x = bitcast<i32>(t576);
    // 869: add r9.yzw, |r7.w|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t577 = abs(r7.www) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r9i.y = bitcast<i32>(t577.x);
    r9i.z = bitcast<i32>(t577.y);
    r9.w = t577.z;
    // 870: frc r9.yzw, r9.yyzw
    let t578 = fract(vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w));
    r9i.y = bitcast<i32>(t578.x);
    r9i.z = bitcast<i32>(t578.y);
    r9.w = t578.z;
    // 871: mad r9.yzw, r9.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t579 = vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r9i.y = bitcast<i32>(t579.x);
    r9i.z = bitcast<i32>(t579.y);
    r9.w = t579.z;
    // 872: add_sat r9.yzw, |r9.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t580 = saturate(abs(vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w)) + vec3<f32>(-1.0, -1.0, -1.0));
    r9i.y = bitcast<i32>(t580.x);
    r9i.z = bitcast<i32>(t580.y);
    r9.w = t580.z;
    // 873: add r9.yzw, r9.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t581 = vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.y = bitcast<i32>(t581.x);
    r9i.z = bitcast<i32>(t581.y);
    r9.w = t581.z;
    // 874: mad r9.yzw, r4.z, r9.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t582 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.y = bitcast<i32>(t582.x);
    r9i.z = bitcast<i32>(t582.y);
    r9.w = t582.z;
    // 875: min r1.w, r1.w, l(1.00000000e+00)
    let t583 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t583);
    // 876: mul r4.z, r11.w, l(5.00000000e-01)
    let t584 = bitcast<f32>(r11i.w) * 0.5;
    r4i.z = bitcast<i32>(t584);
    // 877: max r4.z, r4.z, l(0.00000000e+00)
    let t585 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t585);
    // 878: min r4.z, r4.z, l(5.00000000e-01)
    let t586 = min(bitcast<f32>(r4i.z), 0.5);
    r4i.z = bitcast<i32>(t586);
    // 879: mad_sat r7.w, r8.z, l(-5.00000000e-01), l(1.00000000e+00)
    r7.w = saturate(bitcast<f32>(r8i.z) * -0.5 + 1.0);
    // 880: add r1.w, r1.w, -r7.w
    let t587 = bitcast<f32>(r1i.w) + (-r7.w);
    r1i.w = bitcast<i32>(t587);
    // 881: mad_sat r1.w, r4.z, r1.w, r7.w
    let t588 = saturate(bitcast<f32>(r4i.z) * bitcast<f32>(r1i.w) + r7.w);
    r1i.w = bitcast<i32>(t588);
    // 882: mov_sat r11.w, r11.w
    let t589 = saturate(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t589);
    // 883: mul r4.z, r11.w, r13.x
    let t590 = bitcast<f32>(r11i.w) * bitcast<f32>(r13i.x);
    r4i.z = bitcast<i32>(t590);
    // 884: max r1.w, r1.w, r4.z
    let t591 = max(bitcast<f32>(r1i.w), bitcast<f32>(r4i.z));
    r1i.w = bitcast<i32>(t591);
    // 885: mad r9.xyz, r9.x, r9.yzwy, -r17.xzwx
    let t592 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x)) * vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w) + (-vec3<f32>(r17.x, r17.z, bitcast<f32>(r17i.w)));
    r9i.x = bitcast<i32>(t592.x);
    r9i.y = bitcast<i32>(t592.y);
    r9i.z = bitcast<i32>(t592.z);
    // 886: mad r9.xyz, r1.w, r9.xyzx, r17.xzwx
    let t593 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(r17.x, r17.z, bitcast<f32>(r17i.w));
    r9i.x = bitcast<i32>(t593.x);
    r9i.y = bitcast<i32>(t593.y);
    r9i.z = bitcast<i32>(t593.z);
    // 887: mad r1.w, r14.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t594 = bitcast<f32>(r14i.x) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t594);
    // 888: add_sat r4.z, r13.z, l(2.00000003e-01)
    let t595 = saturate(bitcast<f32>(r13i.z) + 0.2);
    r4i.z = bitcast<i32>(t595);
    // 889: add r4.z, r1.w, r4.z
    let t596 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t596);
    // 890: mul r4.z, r4.z, l(-4.00000006e-01)
    let t597 = bitcast<f32>(r4i.z) * -0.4;
    r4i.z = bitcast<i32>(t597);
    // 891: add r1.w, r1.w, r1.w
    let t598 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t598);
    // 892: div r1.w, r4.z, r1.w
    let t599 = bitcast<f32>(r4i.z) / bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t599);
    // 893: add_sat r1.w, r1.w, l(4.00000006e-01)
    let t600 = saturate(bitcast<f32>(r1i.w) + 0.4);
    r1i.w = bitcast<i32>(t600);
    // 894: mul r1.w, r7.z, r1.w
    let t601 = bitcast<f32>(r7i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t601);
    // 895: mul r1.w, r14.y, r1.w
    let t602 = bitcast<f32>(r14i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t602);
    // 896: mul r1.w, r8.x, r1.w
    let t603 = bitcast<f32>(r8i.x) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t603);
    // 897: mul r1.w, r14.w, r1.w
    let t604 = bitcast<f32>(r14i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t604);
    // 898: mul r4.z, r0.z, r1.w
    let t605 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w);
    r4i.z = bitcast<i32>(t605);
    // 899: mad r13.xyz, r18.yzwy, r21.z, r4.x
    let t606 = r18.yzw * r21.zzz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r13i.x = bitcast<i32>(t606.x);
    r13i.y = bitcast<i32>(t606.y);
    r13i.z = bitcast<i32>(t606.z);
    // 900: mad r14.xzw, r22.xxyz, r21.w, r4.y
    let t607 = r22.xyz * r21.www + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y));
    r14i.x = bitcast<i32>(t607.x);
    r14i.z = bitcast<i32>(t607.y);
    r14i.w = bitcast<i32>(t607.z);
    // 901: mul r13.xyz, r13.xyzx, r14.xzwx
    let t608 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r13i.x = bitcast<i32>(t608.x);
    r13i.y = bitcast<i32>(t608.y);
    r13i.z = bitcast<i32>(t608.z);
    // 902: mad r14.xzw, r15.xxyz, r6.w, r5.w
    let t609 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r6.www + r5.www;
    r14i.x = bitcast<i32>(t609.x);
    r14i.z = bitcast<i32>(t609.y);
    r14i.w = bitcast<i32>(t609.z);
    // 903: mul r13.xyz, r13.xyzx, r14.xzwx
    let t610 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r13i.x = bitcast<i32>(t610.x);
    r13i.y = bitcast<i32>(t610.y);
    r13i.z = bitcast<i32>(t610.z);
    // 904: mul r13.xyz, r24.xyzx, r13.xyzx
    let t611 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t611.x);
    r13i.y = bitcast<i32>(t611.y);
    r13i.z = bitcast<i32>(t611.z);
    // 905: mad r9.xyz, r13.xyzx, r9.xyzx, r23.xyzx
    let t612 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r23.xyz;
    r9i.x = bitcast<i32>(t612.x);
    r9i.y = bitcast<i32>(t612.y);
    r9i.z = bitcast<i32>(t612.z);
    // 906: lt r4.x, l(5.00000000e-01), r4.z
    r4i.x = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r4i.z));
    // 907: mad r0.z, r1.w, r0.z, l(-5.00000000e-01)
    let t613 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z) + -0.5;
    r0i.z = bitcast<i32>(t613);
    // 908: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t614 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t614);
    // 909: add r13.xyz, -r20.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t615 = (-r20.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r13i.x = bitcast<i32>(t615.x);
    r13i.y = bitcast<i32>(t615.y);
    r13i.z = bitcast<i32>(t615.z);
    // 910: mad r13.xyz, -r0.z, r13.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t616 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r13i.x = bitcast<i32>(t616.x);
    r13i.y = bitcast<i32>(t616.y);
    r13i.z = bitcast<i32>(t616.z);
    // 911: add r0.z, r4.z, r4.z
    let t617 = bitcast<f32>(r4i.z) + bitcast<f32>(r4i.z);
    r0i.z = bitcast<i32>(t617);
    // 912: mul r14.xzw, r20.xxyz, r0.z
    let t618 = r20.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r14i.x = bitcast<i32>(t618.x);
    r14i.z = bitcast<i32>(t618.y);
    r14i.w = bitcast<i32>(t618.z);
    // 913: movc_sat r4.xyz, r4.x, r13.xyzx, r14.xzwx
    let t619 = saturate(select(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), (r4i.xxx != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t619.x);
    r4i.y = bitcast<i32>(t619.y);
    r4i.z = bitcast<i32>(t619.z);
    // 914: mad r4.xyz, r6.xyzx, r9.xyzx, r4.xyzx
    let t620 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t620.x);
    r4i.y = bitcast<i32>(t620.y);
    r4i.z = bitcast<i32>(t620.z);
    // 915: add r4.xyz, r4.xyzx, r12.xyzx
    let t621 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r4i.x = bitcast<i32>(t621.x);
    r4i.y = bitcast<i32>(t621.y);
    r4i.z = bitcast<i32>(t621.z);
    // 916: min r0.z, r11.z, l(1.00000000e+00)
    let t622 = min(bitcast<f32>(r11i.z), 1.0);
    r0i.z = bitcast<i32>(t622);
    // 917: max r0.z, r0.z, l(9.80000019e-01)
    let t623 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t623);
    // 918: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t624 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t624.x);
    r4i.y = bitcast<i32>(t624.y);
    r4i.z = bitcast<i32>(t624.z);
    // 919: min r4.xyz, r0.z, r4.xyzx
    let t625 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = bitcast<i32>(t625.x);
    r4i.y = bitcast<i32>(t625.y);
    r4i.z = bitcast<i32>(t625.z);
    // 920: mad r6.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r10.xyzx
    let t626 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r10.xyz;
    r6i.x = bitcast<i32>(t626.x);
    r6i.y = bitcast<i32>(t626.y);
    r6i.z = bitcast<i32>(t626.z);
    // 921: dp3 r0.z, r6.xyzx, r6.xyzx
    let t627 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r0i.z = bitcast<i32>(t627);
    // 922: max r0.z, r0.z, l(1.17549435e-38)
    let t628 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t628);
    // 923: rsq r0.z, r0.z
    let t629 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t629);
    // 924: mul r6.xyz, r0.z, r6.xyzx
    let t630 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t630.x);
    r6i.y = bitcast<i32>(t630.y);
    r6i.z = bitcast<i32>(t630.z);
    // 925: dp3 r0.z, -r6.xyzx, r1.xyzx
    let t631 = dot((-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t631);
    // 926: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t632 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t632);
    // 927: add r6.xyz, r1.w, -cb0[7].xyzx
    let t633 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-ac_light_color().xyz);
    r6i.x = bitcast<i32>(t633.x);
    r6i.y = bitcast<i32>(t633.y);
    r6i.z = bitcast<i32>(t633.z);
    // 928: mad_sat r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t634 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r6i.x = bitcast<i32>(t634.x);
    r6i.y = bitcast<i32>(t634.y);
    r6i.z = bitcast<i32>(t634.z);
    // 929: mad r3.xyz, r3.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t635 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r3i.x = bitcast<i32>(t635.x);
    r3i.y = bitcast<i32>(t635.y);
    r3i.z = bitcast<i32>(t635.z);
    // 930: dp3 r1.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t636 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t636);
    // 931: add r9.xyz, -r3.xyzx, r1.w
    let t637 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r9i.x = bitcast<i32>(t637.x);
    r9i.y = bitcast<i32>(t637.y);
    r9i.z = bitcast<i32>(t637.z);
    // 932: add_sat r3.xyz, r3.xyzx, -r9.xyzx
    let t638 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))));
    r3i.x = bitcast<i32>(t638.x);
    r3i.y = bitcast<i32>(t638.y);
    r3i.z = bitcast<i32>(t638.z);
    // 933: dp3 r1.w, v9.xyzx, r1.xyzx
    let t639 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t639);
    // 934: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t640 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t640);
    // 935: mul r0.z, r0.z, cb4[19].w
    let t641 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t641);
    // 936: mul r6.xyz, r6.xyzx, r0.z
    let t642 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r6i.x = bitcast<i32>(t642.x);
    r6i.y = bitcast<i32>(t642.y);
    r6i.z = bitcast<i32>(t642.z);
    // 937: mul r3.xyz, r3.xyzx, r6.xyzx
    let t643 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t643.x);
    r3i.y = bitcast<i32>(t643.y);
    r3i.z = bitcast<i32>(t643.z);
    // 938: max r0.z, r8.y, r1.w
    let t644 = max(bitcast<f32>(r8i.y), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t644);
    // 939: add r0.z, r0.z, l(5.00000000e-01)
    let t645 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t645);
    // 940: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t646 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t646);
    // 941: mul r0.z, r0.z, r11.y
    let t647 = bitcast<f32>(r0i.z) * r11.y;
    r0i.z = bitcast<i32>(t647);
    // 942: mad r3.xyz, r3.xyzx, r0.z, r4.xyzx
    let t648 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t648.x);
    r3i.y = bitcast<i32>(t648.y);
    r3i.z = bitcast<i32>(t648.z);
    // 943: mad r0.z, cb4[19].x, l(8.00000012e-01), l(2.00000003e-01)
    let t649 = m.ext[19].x * 0.8 + 0.2;
    r0i.z = bitcast<i32>(t649);
    // 944: add r4.xyz, -r2.xyzx, cb4[16].xyzx
    let t650 = (-r2.xyz) + m.ext[16].xyz;
    r4i.x = bitcast<i32>(t650.x);
    r4i.y = bitcast<i32>(t650.y);
    r4i.z = bitcast<i32>(t650.z);
    // 945: mad r4.xyz, r0.z, r4.xyzx, r2.xyzx
    let t651 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r2.xyz;
    r4i.x = bitcast<i32>(t651.x);
    r4i.y = bitcast<i32>(t651.y);
    r4i.z = bitcast<i32>(t651.z);
    // 946: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t652 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t652.x);
    r4i.y = bitcast<i32>(t652.y);
    r4i.z = bitcast<i32>(t652.z);
    // 947: min r4.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t653 = min(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r4i.x = bitcast<i32>(t653.x);
    r4i.y = bitcast<i32>(t653.y);
    r4i.z = bitcast<i32>(t653.z);
    // 948: add r6.xyz, r3.xyzx, -r4.xyzx
    let t654 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r6i.x = bitcast<i32>(t654.x);
    r6i.y = bitcast<i32>(t654.y);
    r6i.z = bitcast<i32>(t654.z);
    // 949: mad r6.xyz, r4.w, r6.xyzx, r4.xyzx
    let t655 = r4.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t655.x);
    r6i.y = bitcast<i32>(t655.y);
    r6i.z = bitcast<i32>(t655.z);
    // 950: add r6.xyz, -r3.xyzx, r6.xyzx
    let t656 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t656.x);
    r6i.y = bitcast<i32>(t656.y);
    r6i.z = bitcast<i32>(t656.z);
    // 951: mad r3.xyz, cb4[19].y, r6.xyzx, r3.xyzx
    let t657 = m.ext[19].yyy * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t657.x);
    r3i.y = bitcast<i32>(t657.y);
    r3i.z = bitcast<i32>(t657.z);
    // 952: mad r4.xyz, r11.x, r4.xyzx, -r3.xyzx
    let t658 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r4i.x = bitcast<i32>(t658.x);
    r4i.y = bitcast<i32>(t658.y);
    r4i.z = bitcast<i32>(t658.z);
    // 953: mad r3.xyz, r11.x, r4.xyzx, r3.xyzx
    let t659 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t659.x);
    r3i.y = bitcast<i32>(t659.y);
    r3i.z = bitcast<i32>(t659.z);
    // 954: mul r0.z, r16.w, r16.w
    let t660 = r16.w * r16.w;
    r0i.z = bitcast<i32>(t660);
    // 955: mul r0.z, r0.z, r12.w
    let t661 = bitcast<f32>(r0i.z) * bitcast<f32>(r12i.w);
    r0i.z = bitcast<i32>(t661);
    // 956: mul r0.z, r0.z, cb4[21].y
    let t662 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t662);
    // 957: mad r1.xyz, cb0[6].xyzx, r7.x, r1.xyzx
    let t663 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t663.x);
    r1i.y = bitcast<i32>(t663.y);
    r1i.z = bitcast<i32>(t663.z);
    // 958: dp3 r1.w, r1.xyzx, r1.xyzx
    let t664 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t664);
    // 959: rsq r1.w, r1.w
    let t665 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t665);
    // 960: mul r1.xyz, r1.w, r1.xyzx
    let t666 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t666.x);
    r1i.y = bitcast<i32>(t666.y);
    r1i.z = bitcast<i32>(t666.z);
    // 961: dp3 r1.x, r1.xyzx, r5.xyzx
    let t667 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r1i.x = bitcast<i32>(t667);
    // 962: add r1.x, r1.x, l(1.00000000e+00)
    let t668 = bitcast<f32>(r1i.x) + 1.0;
    r1i.x = bitcast<i32>(t668);
    // 963: mul r1.x, r1.x, l(5.00000000e-01)
    let t669 = bitcast<f32>(r1i.x) * 0.5;
    r1i.x = bitcast<i32>(t669);
    // 964: max r1.y, cb4[21].y, l(9.99999978e-03)
    let t670 = max(m.ext[21].y, 0.01);
    r1i.y = bitcast<i32>(t670);
    // 965: min r1.y, r1.y, l(1.00000000e+00)
    let t671 = min(bitcast<f32>(r1i.y), 1.0);
    r1i.y = bitcast<i32>(t671);
    // 966: mad r1.z, cb4[18].w, l(2.50000000e-01), l(7.50000000e-01)
    let t672 = m.ext[18].w * 0.25 + 0.75;
    r1i.z = bitcast<i32>(t672);
    // 967: mov_sat r4.xyz, cb0[7].xyzx
    let t673 = saturate(ac_light_color().xyz);
    r4i.x = bitcast<i32>(t673.x);
    r4i.y = bitcast<i32>(t673.y);
    r4i.z = bitcast<i32>(t673.z);
    // 968: mul r5.xyz, r0.z, r4.xyzx
    let t674 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t674.x);
    r5i.y = bitcast<i32>(t674.y);
    r5i.z = bitcast<i32>(t674.z);
    // 969: mul r5.xyz, r5.xyzx, cb4[21].y
    let t675 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * m.ext[21].yyy;
    r5i.x = bitcast<i32>(t675.x);
    r5i.y = bitcast<i32>(t675.y);
    r5i.z = bitcast<i32>(t675.z);
    // 970: mul r0.z, r1.y, l(5.12000000e+02)
    let t676 = bitcast<f32>(r1i.y) * 512.0;
    r0i.z = bitcast<i32>(t676);
    // 971: log r1.x, |r1.x|
    let t677 = log2(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t677);
    // 972: mul r0.z, r0.z, r1.x
    let t678 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t678);
    // 973: exp r0.z, r0.z
    let t679 = exp2(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t679);
    // 974: mul r0.z, r0.z, cb4[21].y
    let t680 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t680);
    // 975: mul r0.z, r0.z, l(3.00000000e+00)
    let t681 = bitcast<f32>(r0i.z) * 3.0;
    r0i.z = bitcast<i32>(t681);
    // 976: mul r1.xyw, r4.xyxz, r0.z
    let t682 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t682.x);
    r1i.y = bitcast<i32>(t682.y);
    r1i.w = bitcast<i32>(t682.z);
    // 977: mul_sat r1.xyw, r7.y, r1.xyxw
    let t683 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t683.x);
    r1i.y = bitcast<i32>(t683.y);
    r1i.w = bitcast<i32>(t683.z);
    // 978: mad_sat r1.xyw, r5.xyxz, r7.y, r1.xyxw
    let t684 = saturate(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t684.x);
    r1i.y = bitcast<i32>(t684.y);
    r1i.w = bitcast<i32>(t684.z);
    // 979: add r0.z, -r1.z, l(1.00000000e+00)
    let t685 = (-bitcast<f32>(r1i.z)) + 1.0;
    r0i.z = bitcast<i32>(t685);
    // 980: add r4.x, -r0.z, r8.w
    let t686 = (-bitcast<f32>(r0i.z)) + r8.w;
    r4i.x = bitcast<i32>(t686);
    // 981: mul r4.x, r4.x, cb4[18].w
    let t687 = bitcast<f32>(r4i.x) * m.ext[18].w;
    r4i.x = bitcast<i32>(t687);
    // 982: add r0.z, -r0.z, r1.z
    let t688 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t688);
    // 983: div r0.z, r4.x, r0.z
    let t689 = bitcast<f32>(r4i.x) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t689);
    // 984: add r0.z, -r0.z, l(1.00000000e+00)
    let t690 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t690);
    // 985: mul r1.xyz, r0.z, r1.xywx
    let t691 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t691.x);
    r1i.y = bitcast<i32>(t691.y);
    r1i.z = bitcast<i32>(t691.z);
    // 986: mad r1.xyz, r1.xyzx, r14.y, r3.xyzx
    let t692 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t692.x);
    r1i.y = bitcast<i32>(t692.y);
    r1i.z = bitcast<i32>(t692.z);
    // 987: add r2.xyz, -r1.xyzx, r2.xyzx
    let t693 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r2.xyz;
    r2.x = t693.x;
    r2.y = t693.y;
    r2.z = t693.z;
    // 988: mad o0.xyz, cb4[18].z, r2.xyzx, r1.xyzx
    let t694 = m.ext[18].zzz * r2.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t694.x;
    o0.y = t694.y;
    o0.z = t694.z;
    // 989: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t695 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t695.x);
    r0i.z = bitcast<i32>(t695.y);
    // 990: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 991: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t696 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t696);
    // 992: movc r0.y, r1.x, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r1i.x != i32(0i)));
    // 993: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t697 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t697.x);
    r0i.y = bitcast<i32>(t697.y);
    // 994: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 995: frc r0.x, |r0.x|
    let t698 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t698);
    // 996: movc r0.x, r0.z, r0.x, -r0.x
    let t699 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t699);
    // 997: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 998: frc r0.y, |r0.y|
    let t700 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t700);
    // 999: movc r0.y, r0.z, r0.y, -r0.y
    let t701 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t701);
    // 1000: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t702 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t702.x);
    r0i.y = bitcast<i32>(t702.y);
    // 1001: ftoi r0.xy, r0.xyxx
    let t703 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t703.x;
    r0i.y = t703.y;
    // 1002: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1003: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1004: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t704 = 0.0625 * ac_acs_t1_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t704);
    // 1005: mul_sat r0.y, cb4[22].x, l(1.00001001e+00)
    let t705 = saturate(m.ext[22].x * 1.00001);
    r0i.y = bitcast<i32>(t705);
    // 1006: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1007: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 1008: sample_l_indexable(texture2d) r0.z, v5.xyxx, t4.xywz, s5, cb4[22].w
    let t706 = ac_sample_level(main_tex, 0u, v5.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t706);
    // 1009: add r0.w, -r0.w, l(1.00000000e+00)
    let t707 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t707);
    // 1010: mul r0.w, r0.w, cb4[23].z
    let t708 = bitcast<f32>(r0i.w) * m.ext[23].z;
    r0i.w = bitcast<i32>(t708);
    // 1011: sqrt r0.w, r0.w
    let t709 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t709);
    // 1012: add_sat r0.w, r0.w, cb4[19].z
    let t710 = saturate(bitcast<f32>(r0i.w) + m.ext[19].z);
    r0i.w = bitcast<i32>(t710);
    // 1013: mad r1.x, r13.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t711 = bitcast<f32>(r13i.w) * -0.06666667 + 1.0;
    r1i.x = bitcast<i32>(t711);
    // 1014: max r1.x, r1.x, l(0.00000000e+00)
    let t712 = max(bitcast<f32>(r1i.x), 0.0);
    r1i.x = bitcast<i32>(t712);
    // 1015: mul r0.w, r0.w, r1.x
    let t713 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t713);
    // 1016: mul r1.x, r0.w, l(1.00000005e-03)
    let t714 = bitcast<f32>(r0i.w) * 0.001;
    r1i.x = bitcast<i32>(t714);
    // 1017: mov r1.y, l(0)
    r1i.y = 0i;
    // 1018: add r5.xyzw, r1.xyyx, v5.xyxy
    let t715 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.x)) + v5.xyxy;
    r5i.x = bitcast<i32>(t715.x);
    r5i.y = bitcast<i32>(t715.y);
    r5i.z = bitcast<i32>(t715.z);
    r5.w = t715.w;
    // 1019: sample_b_indexable(texture2d) r2.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    r2.x = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    // 1020: sample_b_indexable(texture2d) r2.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    // 1021: max r2.x, r2.y, r2.x
    r2.x = max(r2.y, r2.x);
    // 1022: mad r2.yz, r0.w, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), v5.xxyx
    let t716 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.y = t716.x;
    r2.z = t716.y;
    // 1023: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, r2.yz, vec4<f32>(1.0), m.ext[22].w).w;
    // 1024: mov r1.zw, -r1.x
    let t717 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r1i.z = bitcast<i32>(t717.x);
    r1i.w = bitcast<i32>(t717.y);
    // 1025: add r5.xyzw, r1.xzwy, v5.xyxy
    let t718 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.y)) + v5.xyxy;
    r5i.x = bitcast<i32>(t718.x);
    r5i.y = bitcast<i32>(t718.y);
    r5i.z = bitcast<i32>(t718.z);
    r5.w = t718.w;
    // 1026: sample_b_indexable(texture2d) r1.z, r5.xyxx, t4.xywz, s5, cb4[22].w
    let t719 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.z = bitcast<i32>(t719);
    // 1027: max r1.z, r1.z, r2.y
    let t720 = max(bitcast<f32>(r1i.z), r2.y);
    r1i.z = bitcast<i32>(t720);
    // 1028: max r1.z, r1.z, r2.x
    let t721 = max(bitcast<f32>(r1i.z), r2.x);
    r1i.z = bitcast<i32>(t721);
    // 1029: sample_b_indexable(texture2d) r1.w, r5.zwzz, t4.xyzw, s5, cb4[22].w
    let t722 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t722);
    // 1030: mad r5.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v5.xyxy
    let t723 = vec4<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v5.xyxy;
    r5i.x = bitcast<i32>(t723.x);
    r5i.y = bitcast<i32>(t723.y);
    r5i.z = bitcast<i32>(t723.z);
    r5.w = t723.w;
    // 1031: sample_b_indexable(texture2d) r1.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    let t724 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.x = bitcast<i32>(t724);
    // 1032: max r1.x, r1.x, r1.w
    let t725 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t725);
    // 1033: sample_b_indexable(texture2d) r1.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    let t726 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.y = bitcast<i32>(t726);
    // 1034: mad r2.xy, -r0.w, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v5.xyxx
    let t727 = (-vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.x = t727.x;
    r2.y = t727.y;
    // 1035: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s5, cb4[22].w
    let t728 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t728);
    // 1036: max r1.y, r1.w, r1.y
    let t729 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t729);
    // 1037: max r1.x, r1.y, r1.x
    let t730 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t730);
    // 1038: max r1.x, r1.x, r1.z
    let t731 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t731);
    // 1039: max r1.x, r0.z, r1.x
    let t732 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t732);
    // 1040: add r1.x, r1.x, l(-3.00000012e-01)
    let t733 = bitcast<f32>(r1i.x) + -0.3;
    r1i.x = bitcast<i32>(t733);
    // 1041: mul_sat r1.x, r1.x, l(2.50000000e+00)
    let t734 = saturate(bitcast<f32>(r1i.x) * 2.5);
    r1i.x = bitcast<i32>(t734);
    // 1042: add r0.w, r0.w, r0.w
    let t735 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t735);
    // 1043: min r0.w, r0.w, l(1.00000000e+00)
    let t736 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t736);
    // 1044: add r1.x, -r0.z, r1.x
    let t737 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t737);
    // 1045: mad r0.z, r0.w, r1.x, r0.z
    let t738 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t738);
    // 1046: mad r0.z, -r2.w, r3.w, r0.z
    let t739 = (-bitcast<f32>(r2i.w)) * r3.w + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t739);
    // 1047: mad r0.z, cb4[19].y, r0.z, r4.w
    let t740 = m.ext[19].y * bitcast<f32>(r0i.z) + r4.w;
    r0i.z = bitcast<i32>(t740);
    // 1048: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t741 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t741);
    // 1049: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1050: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 1051: add r0.x, -r0.z, r0.x
    let t742 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t742);
    // 1052: mad r0.x, cb4[20].x, r0.x, r0.z
    let t743 = m.ext[20].x * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t743);
    // 1053: min r0.x, r0.x, r0.z
    let t744 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t744);
    // 1054: mul r0.x, r0.x, cb4[20].y
    let t745 = bitcast<f32>(r0i.x) * m.ext[20].y;
    r0i.x = bitcast<i32>(t745);
    // 1055: min r0.x, r0.x, r0.y
    let t746 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t746);
    // 1056: max r0.y, cb4[20].w, l(1.09999999e-02)
    let t747 = max(m.ext[20].w, 0.011);
    r0i.y = bitcast<i32>(t747);
    // 1057: min r0.y, r0.y, l(1.00000000e+00)
    let t748 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t748);
    // 1058: add r0.z, r0.x, l(-8.99999961e-03)
    let t749 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t749);
    // 1059: round_pi r0.z, r0.z
    let t750 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t750);
    // 1060: min r0.x, r0.z, r0.x
    let t751 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t751);
    // 1061: add r0.y, -r0.y, r0.x
    let t752 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t752);
    // 1062: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1063: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1064: mov o0.w, r0.x
    let t753 = bitcast<f32>(r0i.x);
    o0.w = t753;
    // 1065: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs_t1(i, front, ac_main_shadow(i));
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
const ac_acs_t1_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_t1_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t96 = ac_sample(over7_tex, 11u, vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyzw;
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
    let t176 = 0.0625 * ac_acs_t1_line_icb[r1i.w + 0].x;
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
const ac_acs_t1_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_t1_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t68 = 0.0625 * ac_acs_t1_cut_icb[r0i.z + 0].x;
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
    _ = ac_acs_t1_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_t1_line(i, false, ac_main_shadow(i));
}
