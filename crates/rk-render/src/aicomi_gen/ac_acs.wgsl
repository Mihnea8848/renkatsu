// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/acs, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_acs_icb = array<vec4<f32>, 19>(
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
fn ac_acs(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r9.y = t181.y;
    r9.z = t181.z;
    // 296: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t182 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t182.x);
    r9.y = t182.y;
    r9.z = t182.z;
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
    let t185 = select(r7i.xyz, vec3<i32>(r9i.x, bitcast<i32>(r9.y), bitcast<i32>(r9.z)), (r8i.xyz != vec3<i32>(0i)));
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
    r9.y = t230.y;
    r9.z = t230.z;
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
    r11.z = t236.z;
    // 356: mad r11.xyz, r6.w, r11.xyzx, r1.xyzx
    let t237 = r6.www * r11.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r11.x = t237.x;
    r11.y = t237.y;
    r11.z = t237.z;
    // 357: dp3 r6.w, r11.xyzx, r5.xyzx
    r6.w = dot(r11.xyz, vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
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
    // 362: max r11.yz, cb4[21].xxyx, l(0.00000000e+00, 1.00000005e-03, 9.99999978e-03, 0.00000000e+00)
    let t240 = max(m.ext[21].xy, vec2<f32>(0.001, 0.01));
    r11.y = t240.x;
    r11.z = t240.y;
    // 363: min r11.yz, r11.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t241 = min(r11.yz, vec2<f32>(1.0, 1.0));
    r11.y = t241.x;
    r11.z = t241.y;
    // 364: add r9.w, -r8.w, l(1.00000000e+00)
    r9.w = (-r8.w) + 1.0;
    // 365: mul r10.w, r11.y, r9.w
    r10.w = r11.y * r9.w;
    // 366: mul r11.w, r10.w, cb4[10].z
    r11.w = r10.w * m.ext[10].z;
    // 367: mov_sat r11.w, r11.w
    r11.w = saturate(r11.w);
    // 368: add r11.w, -r11.w, l(1.00000000e+00)
    r11.w = (-r11.w) + 1.0;
    // 369: mul r7.w, r7.w, r11.w
    r7.w = r7.w * r11.w;
    // 370: mul r7.w, r7.w, l(9.52381015e-01)
    r7.w = r7.w * 0.952381;
    // 371: sample_c_lz_indexable(texture2d) r12.x, v4.xyxx, t13.x, s0, v4.z
    r12.x = ac_shadow;
    // 372: add r12.y, -cb3[27].x, l(1.00000000e+00)
    let t242 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r12i.y = bitcast<i32>(t242);
    // 373: mad r12.x, r12.x, cb3[27].x, r12.y
    r12.x = r12.x * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r12i.y);
    // 374: ge r12.y, l(0.00000000e+00), v4.z
    r12i.y = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 375: ge r12.z, v4.z, l(1.00000000e+00)
    r12i.z = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 376: or r12.y, r12.z, r12.y
    r12i.y = r12i.z | r12i.y;
    // 377: movc r12.x, r12.y, l(1.00000000e+00), r12.x
    r12.x = select(r12.x, 1.0, (r12i.y != i32(0i)));
    // 378: mul r12.x, r12.x, cb2[11].z
    r12.x = r12.x * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 379: sample_indexable(texture2d) r7.w, r7.w, t12.xzwy, s12
    r7.w = textureSampleLevel(lamp_tex, ramp_samp, r7.ww, 0.0).y;
    // 380: div r0.xy, r0.xyxx, v1.w
    let t243 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t243.x);
    r0i.y = bitcast<i32>(t243.y);
    // 381: min r12.y, cb0[11].x, cb2[11].y
    let t244 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r12i.y = bitcast<i32>(t244);
    // 382: ftoi r12.y, r12.y
    r12i.y = i32(bitcast<f32>(r12i.y));
    // 383: add r13.xyz, v2.xyzx, -cb0[20].xyzx
    let t245 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r13i.x = bitcast<i32>(t245.x);
    r13i.y = bitcast<i32>(t245.y);
    r13i.z = bitcast<i32>(t245.z);
    // 384: dp3 r12.z, r13.xyzx, r13.xyzx
    let t246 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r12i.z = bitcast<i32>(t246);
    // 385: mad_sat r12.z, r12.z, cb3[31].x, cb3[31].y
    let t247 = saturate(bitcast<f32>(r12i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r12i.z = bitcast<i32>(t247);
    // 386: mov r13.xyz, l(0, 0, 0, 0)
    let t248 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t248.x;
    r13i.y = t248.y;
    r13i.z = t248.z;
    // 387: mov r12.w, l(0)
    r12i.w = 0i;
    // 388: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 389: uge r13.w, r12.w, r12.y
        r13i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r12i.y));
        // 390: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 391: ushr r13.w, r12.w, l(2)
        r13i.w = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 392: and r14.x, r12.w, l(3)
        r14i.x = r12i.w & 3i;
        // 393: dp4 r13.w, cb2[r13.w + 12].xyzw, icb[r14.x + 0].xyzw
        let t249 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_icb[r14i.x + 0].xyzw);
        r13i.w = bitcast<i32>(t249);
        // 394: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 395: mad r14.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t250 = (-v2.xyz) * ac_add_light(i, r13i.w, 0).www + ac_add_light(i, r13i.w, 0).xyz;
        r14i.x = bitcast<i32>(t250.x);
        r14i.y = bitcast<i32>(t250.y);
        r14i.z = bitcast<i32>(t250.z);
        // 396: dp3 r14.w, r14.xyzx, r14.xyzx
        let t251 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r14i.w = bitcast<i32>(t251);
        // 397: max r14.w, r14.w, l(6.10351563e-05)
        let t252 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t252);
        // 398: rsq r15.x, r14.w
        let t253 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.x = bitcast<i32>(t253);
        // 399: mul r14.xyz, r14.xyzx, r15.x
        let t254 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x));
        r14i.x = bitcast<i32>(t254.x);
        r14i.y = bitcast<i32>(t254.y);
        r14i.z = bitcast<i32>(t254.z);
        // 400: rcp r15.x, r14.w
        let t255 = 1.0 / bitcast<f32>(r14i.w);
        r15i.x = bitcast<i32>(t255);
        // 401: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t256 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.w, 512).x;
        r14i.w = bitcast<i32>(t256);
        // 402: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t257 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t257);
        // 403: max r14.w, r14.w, l(0.00000000e+00)
        let t258 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t258);
        // 404: mul r14.w, r14.w, r14.w
        let t259 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t259);
        // 405: mul r14.w, r14.w, r15.x
        let t260 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t260);
        // 406: dp3 r15.x, cb1[r13.w + 768].xyzx, r14.xyzx
        let t261 = dot(ac_add_light(i, r13i.w, 768).xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r15i.x = bitcast<i32>(t261);
        // 407: mad_sat r15.x, r15.x, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t262 = saturate(bitcast<f32>(r15i.x) * ac_add_light(i, r13i.w, 512).z + ac_add_light(i, r13i.w, 512).w);
        r15i.x = bitcast<i32>(t262);
        // 408: mul r15.x, r15.x, r15.x
        let t263 = bitcast<f32>(r15i.x) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t263);
        // 409: mul r14.w, r14.w, r15.x
        let t264 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t264);
        // 410: ftoi r15.x, cb3[r13.w + 33].w
        r15i.x = i32(ac_add_shadow(r13i.w, 33).w);
        // 411: ige r15.y, r15.x, l(0)
        r15i.y = select(i32(0i), i32(-1i), r15i.x >= 0i);
        // 412: if_nz r15.y
        if (r15i.y != 0i) {
            // 413: ne r15.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r15i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.w, 33).z);
            // 414: if_nz r15.y
            if (r15i.y != 0i) {
                // 415: ge r15.yzw, |r14.zzzy|, |r14.xxyx|
                let t265 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) >= abs(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))));
                r15i.y = t265.x;
                r15i.z = t265.y;
                r15i.w = t265.z;
                // 416: and r15.y, r15.z, r15.y
                r15i.y = r15i.z & r15i.y;
                // 417: lt r16.xyz, -r14.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t266 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t266.x;
                r16i.y = t266.y;
                r16i.z = t266.z;
                // 418: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t267 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t267.x;
                r16i.y = t267.y;
                // 419: and r15.z, r16.z, l(1065353216)
                r15i.z = r16i.z & 1065353216i;
                // 420: movc r15.z, r15.w, r16.y, r15.z
                r15i.z = select(r15i.z, r16i.y, (r15i.w != i32(0i)));
                // 421: movc r15.y, r15.y, r16.x, r15.z
                r15i.y = select(r15i.z, r16i.x, (r15i.y != i32(0i)));
                // 422: round_z r15.z, cb3[r13.w + 33].w
                let t268 = trunc(ac_add_shadow(r13i.w, 33).w);
                r15i.z = bitcast<i32>(t268);
                // 423: add r15.y, r15.y, r15.z
                let t269 = bitcast<f32>(r15i.y) + bitcast<f32>(r15i.z);
                r15i.y = bitcast<i32>(t269);
                // 424: ftoi r15.x, r15.y
                r15i.x = i32(bitcast<f32>(r15i.y));
                // 425: endif
            }
            // 426: ishl r15.x, r15.x, l(2)
            r15i.x = r15i.x << (bitcast<u32>(2i) & u32(31u));
            // 427: mul r16.xyzw, v2.y, cb3[r15.x + 290].xyzw
            let t270 = v2.yyyy * ac_add_shadow(r15i.x, 290).xyzw;
            r16i.x = bitcast<i32>(t270.x);
            r16i.y = bitcast<i32>(t270.y);
            r16i.z = bitcast<i32>(t270.z);
            r16.w = t270.w;
            // 428: mad r16.xyzw, cb3[r15.x + 289].xyzw, v2.x, r16.xyzw
            let t271 = ac_add_shadow(r15i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t271.x);
            r16i.y = bitcast<i32>(t271.y);
            r16i.z = bitcast<i32>(t271.z);
            r16.w = t271.w;
            // 429: mad r16.xyzw, cb3[r15.x + 291].xyzw, v2.z, r16.xyzw
            let t272 = ac_add_shadow(r15i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t272.x);
            r16i.y = bitcast<i32>(t272.y);
            r16i.z = bitcast<i32>(t272.z);
            r16.w = t272.w;
            // 430: add r15.xyzw, r16.xyzw, cb3[r15.x + 292].xyzw
            let t273 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + ac_add_shadow(r15i.x, 292).xyzw;
            r15i.x = bitcast<i32>(t273.x);
            r15i.y = bitcast<i32>(t273.y);
            r15i.z = bitcast<i32>(t273.z);
            r15i.w = bitcast<i32>(t273.w);
            // 431: div r15.xyz, r15.xyzx, r15.w
            let t274 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t274.x);
            r15i.y = bitcast<i32>(t274.y);
            r15i.z = bitcast<i32>(t274.z);
            // 432: sample_c_lz_indexable(texture2d) r15.x, r15.xyxx, t14.x, s0, r15.z
            let t275 = 1.0;
            r15i.x = bitcast<i32>(t275);
            // 433: add r15.y, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t276 = 1.0 + (-ac_add_shadow(r13i.w, 33).x);
            r15i.y = bitcast<i32>(t276);
            // 434: mad r15.x, r15.x, cb3[r13.w + 33].x, r15.y
            let t277 = bitcast<f32>(r15i.x) * ac_add_shadow(r13i.w, 33).x + bitcast<f32>(r15i.y);
            r15i.x = bitcast<i32>(t277);
            // 435: ge r15.y, l(0.00000000e+00), r15.z
            r15i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r15i.z));
            // 436: ge r15.z, r15.z, l(1.00000000e+00)
            r15i.z = select(i32(0i), i32(-1i), bitcast<f32>(r15i.z) >= 1.0);
            // 437: or r15.y, r15.z, r15.y
            r15i.y = r15i.z | r15i.y;
            // 438: movc r15.x, r15.y, l(1.00000000e+00), r15.x
            r15i.x = select(r15i.x, bitcast<i32>(1.0), (r15i.y != i32(0i)));
            // 439: else
        } else {
            // 440: mov r15.x, l(1.00000000e+00)
            r15i.x = bitcast<i32>(1.0);
            // 441: endif
        }
        // 442: add r15.y, -r15.x, l(1.00000000e+00)
        let t278 = (-bitcast<f32>(r15i.x)) + 1.0;
        r15i.y = bitcast<i32>(t278);
        // 443: mad r15.x, r12.z, r15.y, r15.x
        let t279 = bitcast<f32>(r12i.z) * bitcast<f32>(r15i.y) + bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t279);
        // 444: and r15.y, cb2[10].x, cb1[r13.w + 1280].x
        r15i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.w, 1280).x);
        // 445: mul r14.w, r14.w, r15.x
        let t280 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t280);
        // 446: mul r15.xzw, r14.w, cb1[r13.w + 256].xxyz
        let t281 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.w, 256).xyz;
        r15i.x = bitcast<i32>(t281.x);
        r15i.z = bitcast<i32>(t281.y);
        r15i.w = bitcast<i32>(t281.z);
        // 447: dp3_sat r13.w, r5.xyzx, r14.xyzx
        let t282 = saturate(dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))));
        r13i.w = bitcast<i32>(t282);
        // 448: mad r14.xyz, r15.xzwx, r13.w, r13.xyzx
        let t283 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t283.x);
        r14i.y = bitcast<i32>(t283.y);
        r14i.z = bitcast<i32>(t283.z);
        // 449: movc r13.xyz, r15.y, r14.xyzx, r13.xyzx
        let t284 = select(r13i.xyz, r14i.xyz, (r15i.yyy != vec3<i32>(0i)));
        r13i.x = t284.x;
        r13i.y = t284.y;
        r13i.z = t284.z;
        // 450: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 451: endloop
    }
    // 452: mov r14.xyz, l(0, 0, 0, 0)
    let t285 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t285.x;
    r14i.y = t285.y;
    r14i.z = t285.z;
    // 453: mov r12.w, l(0)
    r12i.w = 0i;
    // 454: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 455: uge r13.w, r12.w, r12.y
        r13i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.w) >= bitcast<u32>(r12i.y));
        // 456: breakp_nz r13.w
        if (r13i.w != 0i) { break; }
        // 457: ushr r13.w, r12.w, l(2)
        r13i.w = bitcast<i32>(bitcast<u32>(r12i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 458: and r14.w, r12.w, l(3)
        r14i.w = r12i.w & 3i;
        // 459: dp4 r13.w, cb2[r13.w + 12].xyzw, icb[r14.w + 0].xyzw
        let t286 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_icb[r14i.w + 0].xyzw);
        r13i.w = bitcast<i32>(t286);
        // 460: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 461: mad r15.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t287 = (-v2.xyz) * ac_add_light(i, r13i.w, 0).www + ac_add_light(i, r13i.w, 0).xyz;
        r15i.x = bitcast<i32>(t287.x);
        r15i.y = bitcast<i32>(t287.y);
        r15i.z = bitcast<i32>(t287.z);
        // 462: dp3 r14.w, r15.xyzx, r15.xyzx
        let t288 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r14i.w = bitcast<i32>(t288);
        // 463: max r14.w, r14.w, l(6.10351563e-05)
        let t289 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t289);
        // 464: rsq r15.w, r14.w
        let t290 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.w = bitcast<i32>(t290);
        // 465: mul r15.xyz, r15.w, r15.xyzx
        let t291 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r15i.x = bitcast<i32>(t291.x);
        r15i.y = bitcast<i32>(t291.y);
        r15i.z = bitcast<i32>(t291.z);
        // 466: rcp r15.w, r14.w
        let t292 = 1.0 / bitcast<f32>(r14i.w);
        r15i.w = bitcast<i32>(t292);
        // 467: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t293 = bitcast<f32>(r14i.w) * ac_add_light(i, r13i.w, 512).x;
        r14i.w = bitcast<i32>(t293);
        // 468: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t294 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t294);
        // 469: max r14.w, r14.w, l(0.00000000e+00)
        let t295 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t295);
        // 470: mul r14.w, r14.w, r14.w
        let t296 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t296);
        // 471: mul r14.w, r14.w, r15.w
        let t297 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t297);
        // 472: dp3 r15.w, cb1[r13.w + 768].xyzx, r15.xyzx
        let t298 = dot(ac_add_light(i, r13i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r15i.w = bitcast<i32>(t298);
        // 473: mad_sat r15.w, r15.w, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t299 = saturate(bitcast<f32>(r15i.w) * ac_add_light(i, r13i.w, 512).z + ac_add_light(i, r13i.w, 512).w);
        r15i.w = bitcast<i32>(t299);
        // 474: mul r15.w, r15.w, r15.w
        let t300 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t300);
        // 475: mul r14.w, r14.w, r15.w
        let t301 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t301);
        // 476: ftoi r15.w, cb3[r13.w + 33].w
        r15i.w = i32(ac_add_shadow(r13i.w, 33).w);
        // 477: ige r16.x, r15.w, l(0)
        r16i.x = select(i32(0i), i32(-1i), r15i.w >= 0i);
        // 478: if_nz r16.x
        if (r16i.x != 0i) {
            // 479: ne r16.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r16i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r13i.w, 33).z);
            // 480: if_nz r16.x
            if (r16i.x != 0i) {
                // 481: ge r16.xyz, |r15.zzyz|, |r15.xyxx|
                let t302 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.x = t302.x;
                r16i.y = t302.y;
                r16i.z = t302.z;
                // 482: and r16.x, r16.y, r16.x
                r16i.x = r16i.y & r16i.x;
                // 483: lt r17.xyz, -r15.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t303 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t303.x;
                r17i.y = t303.y;
                r17i.z = t303.z;
                // 484: movc r16.yw, r17.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t304 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r16i.y = t304.x;
                r16.w = bitcast<f32>(t304.y);
                // 485: and r17.x, r17.z, l(1065353216)
                r17i.x = r17i.z & 1065353216i;
                // 486: movc r16.z, r16.z, r16.w, r17.x
                r16i.z = select(r17i.x, bitcast<i32>(r16.w), (r16i.z != i32(0i)));
                // 487: movc r16.x, r16.x, r16.y, r16.z
                r16i.x = select(r16i.z, r16i.y, (r16i.x != i32(0i)));
                // 488: round_z r16.y, cb3[r13.w + 33].w
                let t305 = trunc(ac_add_shadow(r13i.w, 33).w);
                r16i.y = bitcast<i32>(t305);
                // 489: add r16.x, r16.x, r16.y
                let t306 = bitcast<f32>(r16i.x) + bitcast<f32>(r16i.y);
                r16i.x = bitcast<i32>(t306);
                // 490: ftoi r15.w, r16.x
                r15i.w = i32(bitcast<f32>(r16i.x));
                // 491: endif
            }
            // 492: ishl r15.w, r15.w, l(2)
            r15i.w = r15i.w << (bitcast<u32>(2i) & u32(31u));
            // 493: mul r16.xyzw, v2.y, cb3[r15.w + 290].xyzw
            let t307 = v2.yyyy * ac_add_shadow(r15i.w, 290).xyzw;
            r16i.x = bitcast<i32>(t307.x);
            r16i.y = bitcast<i32>(t307.y);
            r16i.z = bitcast<i32>(t307.z);
            r16.w = t307.w;
            // 494: mad r16.xyzw, cb3[r15.w + 289].xyzw, v2.x, r16.xyzw
            let t308 = ac_add_shadow(r15i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t308.x);
            r16i.y = bitcast<i32>(t308.y);
            r16i.z = bitcast<i32>(t308.z);
            r16.w = t308.w;
            // 495: mad r16.xyzw, cb3[r15.w + 291].xyzw, v2.z, r16.xyzw
            let t309 = ac_add_shadow(r15i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t309.x);
            r16i.y = bitcast<i32>(t309.y);
            r16i.z = bitcast<i32>(t309.z);
            r16.w = t309.w;
            // 496: add r16.xyzw, r16.xyzw, cb3[r15.w + 292].xyzw
            let t310 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + ac_add_shadow(r15i.w, 292).xyzw;
            r16i.x = bitcast<i32>(t310.x);
            r16i.y = bitcast<i32>(t310.y);
            r16i.z = bitcast<i32>(t310.z);
            r16.w = t310.w;
            // 497: div r16.xyz, r16.xyzx, r16.w
            let t311 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / r16.www;
            r16i.x = bitcast<i32>(t311.x);
            r16i.y = bitcast<i32>(t311.y);
            r16i.z = bitcast<i32>(t311.z);
            // 498: sample_c_lz_indexable(texture2d) r15.w, r16.xyxx, t14.x, s0, r16.z
            let t312 = 1.0;
            r15i.w = bitcast<i32>(t312);
            // 499: add r16.x, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t313 = 1.0 + (-ac_add_shadow(r13i.w, 33).x);
            r16i.x = bitcast<i32>(t313);
            // 500: mad r15.w, r15.w, cb3[r13.w + 33].x, r16.x
            let t314 = bitcast<f32>(r15i.w) * ac_add_shadow(r13i.w, 33).x + bitcast<f32>(r16i.x);
            r15i.w = bitcast<i32>(t314);
            // 501: ge r16.x, l(0.00000000e+00), r16.z
            r16i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 502: ge r16.y, r16.z, l(1.00000000e+00)
            r16i.y = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 503: or r16.x, r16.y, r16.x
            r16i.x = r16i.y | r16i.x;
            // 504: movc r15.w, r16.x, l(1.00000000e+00), r15.w
            r15i.w = select(r15i.w, bitcast<i32>(1.0), (r16i.x != i32(0i)));
            // 505: else
        } else {
            // 506: mov r15.w, l(1.00000000e+00)
            r15i.w = bitcast<i32>(1.0);
            // 507: endif
        }
        // 508: add r16.x, -r15.w, l(1.00000000e+00)
        let t315 = (-bitcast<f32>(r15i.w)) + 1.0;
        r16i.x = bitcast<i32>(t315);
        // 509: mad r15.w, r12.z, r16.x, r15.w
        let t316 = bitcast<f32>(r12i.z) * bitcast<f32>(r16i.x) + bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t316);
        // 510: and r16.x, cb2[10].x, cb1[r13.w + 1280].x
        r16i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r13i.w, 1280).x);
        // 511: mul r14.w, r14.w, r15.w
        let t317 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t317);
        // 512: mul r16.yzw, r14.w, cb1[r13.w + 256].xxyz
        let t318 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * ac_add_light(i, r13i.w, 256).xyz;
        r16i.y = bitcast<i32>(t318.x);
        r16i.z = bitcast<i32>(t318.y);
        r16.w = t318.z;
        // 513: dp3 r13.w, r15.xyzx, r5.xyzx
        let t319 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
        r13i.w = bitcast<i32>(t319);
        // 514: mad r13.w, r13.w, l(5.00000000e-01), l(5.00000000e-01)
        let t320 = bitcast<f32>(r13i.w) * 0.5 + 0.5;
        r13i.w = bitcast<i32>(t320);
        // 515: mad r15.xyz, r13.w, r16.yzwy, r14.xyzx
        let t321 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t321.x);
        r15i.y = bitcast<i32>(t321.y);
        r15i.z = bitcast<i32>(t321.z);
        // 516: movc r14.xyz, r16.x, r15.xyzx, r14.xyzx
        let t322 = select(r14i.xyz, r15i.xyz, (r16i.xxx != vec3<i32>(0i)));
        r14i.x = t322.x;
        r14i.y = t322.y;
        r14i.z = t322.z;
        // 517: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 518: endloop
    }
    // 519: add r12.yzw, -r13.xxyz, r14.xxyz
    let t323 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r12i.y = bitcast<i32>(t323.x);
    r12i.z = bitcast<i32>(t323.y);
    r12i.w = bitcast<i32>(t323.z);
    // 520: mad r12.yzw, r12.yyzw, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 5.00000000e-01), r13.xxyz
    let t324 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.y = bitcast<i32>(t324.x);
    r12i.z = bitcast<i32>(t324.y);
    r12i.w = bitcast<i32>(t324.z);
    // 521: log r13.xyz, r12.yzwy
    let t325 = log2(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r13i.x = bitcast<i32>(t325.x);
    r13i.y = bitcast<i32>(t325.y);
    r13i.z = bitcast<i32>(t325.z);
    // 522: mul r13.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t326 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t326.x);
    r13i.y = bitcast<i32>(t326.y);
    r13i.z = bitcast<i32>(t326.z);
    // 523: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t327 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t327.x);
    r13i.y = bitcast<i32>(t327.y);
    r13i.z = bitcast<i32>(t327.z);
    // 524: min r13.xyz, r13.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t328 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r13i.x = bitcast<i32>(t328.x);
    r13i.y = bitcast<i32>(t328.y);
    r13i.z = bitcast<i32>(t328.z);
    // 525: mov_sat r12.yzw, r12.yyzw
    let t329 = saturate(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r12i.y = bitcast<i32>(t329.x);
    r12i.z = bitcast<i32>(t329.y);
    r12i.w = bitcast<i32>(t329.z);
    // 526: add r12.yzw, r13.xxyz, r12.yyzw
    let t330 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t330.x);
    r12i.z = bitcast<i32>(t330.y);
    r12i.w = bitcast<i32>(t330.z);
    // 527: dp3 r13.x, r12.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t331 = dot(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r13i.x = bitcast<i32>(t331);
    // 528: add r13.y, -r7.w, l(1.00000000e+00)
    let t332 = (-r7.w) + 1.0;
    r13i.y = bitcast<i32>(t332);
    // 529: mad_sat r13.y, r12.x, r13.y, r13.x
    let t333 = saturate(r12.x * bitcast<f32>(r13i.y) + bitcast<f32>(r13i.x));
    r13i.y = bitcast<i32>(t333);
    // 530: add r13.zw, r13.y, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t334 = vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) + vec2<f32>(-0.7, -0.3);
    r13i.z = bitcast<i32>(t334.x);
    r13i.w = bitcast<i32>(t334.y);
    // 531: mul_sat r13.zw, r13.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t335 = saturate(vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(-2.5000002, 2.5000002));
    r13i.z = bitcast<i32>(t335.x);
    r13i.w = bitcast<i32>(t335.y);
    // 532: mad r14.xy, r13.zwzz, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t336 = vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.x = bitcast<i32>(t336.x);
    r14i.y = bitcast<i32>(t336.y);
    // 533: mul r13.zw, r13.zzzw, r13.zzzw
    let t337 = vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
    r13i.z = bitcast<i32>(t337.x);
    r13i.w = bitcast<i32>(t337.y);
    // 534: mul r13.zw, r13.zzzw, r14.xxxy
    let t338 = vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r13i.z = bitcast<i32>(t338.x);
    r13i.w = bitcast<i32>(t338.y);
    // 535: min r13.zw, r13.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t339 = min(vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)), vec2<f32>(1.0, 1.0));
    r13i.z = bitcast<i32>(t339.x);
    r13i.w = bitcast<i32>(t339.y);
    // 536: max r14.x, r7.w, r13.z
    let t340 = max(r7.w, bitcast<f32>(r13i.z));
    r14i.x = bitcast<i32>(t340);
    // 537: mad r14.yzw, r10.xxyz, l(0.00000000e+00, -1.00000000e+00, -0.00000000e+00, -1.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 5.00000007e-02, 0.00000000e+00)
    let t341 = r10.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r14i.y = bitcast<i32>(t341.x);
    r14i.z = bitcast<i32>(t341.y);
    r14i.w = bitcast<i32>(t341.z);
    // 538: max r14.yzw, r14.yyzw, l(0.00000000e+00, -1.50000006e-01, -1.50000006e-01, -1.50000006e-01)
    let t342 = max(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(-0.15, -0.15, -0.15));
    r14i.y = bitcast<i32>(t342.x);
    r14i.z = bitcast<i32>(t342.y);
    r14i.w = bitcast<i32>(t342.z);
    // 539: min r14.yzw, r14.yyzw, l(0.00000000e+00, 1.50000006e-01, 1.50000006e-01, 1.50000006e-01)
    let t343 = min(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(0.15, 0.15, 0.15));
    r14i.y = bitcast<i32>(t343.x);
    r14i.z = bitcast<i32>(t343.y);
    r14i.w = bitcast<i32>(t343.z);
    // 540: add r14.yzw, r1.xxyz, r14.yyzw
    let t344 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.y = bitcast<i32>(t344.x);
    r14i.z = bitcast<i32>(t344.y);
    r14i.w = bitcast<i32>(t344.z);
    // 541: dp3 r15.x, r14.yzwy, r14.yzwy
    let t345 = dot(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
    r15i.x = bitcast<i32>(t345);
    // 542: max r15.x, r15.x, l(1.17549435e-38)
    let t346 = max(bitcast<f32>(r15i.x), 1.1754944e-38);
    r15i.x = bitcast<i32>(t346);
    // 543: rsq r15.x, r15.x
    let t347 = inverseSqrt(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t347);
    // 544: mul r14.yzw, r14.yyzw, r15.x
    let t348 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x));
    r14i.y = bitcast<i32>(t348.x);
    r14i.z = bitcast<i32>(t348.y);
    r14i.w = bitcast<i32>(t348.z);
    // 545: dp3 r14.y, r8.xyzx, r14.yzwy
    let t349 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
    r14i.y = bitcast<i32>(t349);
    // 546: add r15.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t350 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r15i.x = bitcast<i32>(t350.x);
    r15i.y = bitcast<i32>(t350.y);
    r15i.z = bitcast<i32>(t350.z);
    r15i.w = bitcast<i32>(t350.w);
    // 547: dp3 r14.z, r15.yzwy, r15.yzwy
    let t351 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r14i.z = bitcast<i32>(t351);
    // 548: sqrt r14.z, r14.z
    let t352 = sqrt(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t352);
    // 549: div_sat r14.w, r15.x, r14.z
    let t353 = saturate(bitcast<f32>(r15i.x) / bitcast<f32>(r14i.z));
    r14i.w = bitcast<i32>(t353);
    // 550: add r15.xy, r14.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t354 = vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r15i.x = bitcast<i32>(t354.x);
    r15i.y = bitcast<i32>(t354.y);
    // 551: mul r15.xy, r15.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t355 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r15i.x = bitcast<i32>(t355.x);
    r15i.y = bitcast<i32>(t355.y);
    // 552: mov_sat r15.x, r15.x
    let t356 = saturate(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t356);
    // 553: mul r14.w, r15.x, l(5.00000000e-01)
    let t357 = bitcast<f32>(r15i.x) * 0.5;
    r14i.w = bitcast<i32>(t357);
    // 554: max r15.y, r15.y, l(0.00000000e+00)
    let t358 = max(bitcast<f32>(r15i.y), 0.0);
    r15i.y = bitcast<i32>(t358);
    // 555: mad r15.x, -r15.x, l(5.00000000e-01), l(1.00000000e+00)
    let t359 = (-bitcast<f32>(r15i.x)) * 0.5 + 1.0;
    r15i.x = bitcast<i32>(t359);
    // 556: mad r14.w, r15.y, r15.x, r14.w
    let t360 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t360);
    // 557: mul r15.x, r14.w, l(7.73993805e-02)
    let t361 = bitcast<f32>(r14i.w) * 0.07739938;
    r15i.x = bitcast<i32>(t361);
    // 558: add r15.y, r14.w, l(5.49999997e-02)
    let t362 = bitcast<f32>(r14i.w) + 0.055;
    r15i.y = bitcast<i32>(t362);
    // 559: mul r15.y, r15.y, l(9.47867334e-01)
    let t363 = bitcast<f32>(r15i.y) * 0.94786733;
    r15i.y = bitcast<i32>(t363);
    // 560: log r15.y, r15.y
    let t364 = log2(bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t364);
    // 561: mul r15.y, r15.y, l(2.40000010e+00)
    let t365 = bitcast<f32>(r15i.y) * 2.4;
    r15i.y = bitcast<i32>(t365);
    // 562: exp r15.y, r15.y
    let t366 = exp2(bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t366);
    // 563: ge r14.w, l(4.04499993e-02), r14.w
    r14i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.w));
    // 564: movc r14.w, r14.w, r15.x, r15.y
    r14i.w = select(r15i.y, r15i.x, (r14i.w != i32(0i)));
    // 565: mad r15.x, -r14.w, l(-5.00000000e-01), r14.y
    let t367 = (-bitcast<f32>(r14i.w)) * -0.5 + bitcast<f32>(r14i.y);
    r15i.x = bitcast<i32>(t367);
    // 566: mad r15.y, -r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t368 = (-bitcast<f32>(r14i.w)) * -0.5 + 1.0;
    r15i.y = bitcast<i32>(t368);
    // 567: div r15.x, r15.x, r15.y
    let t369 = bitcast<f32>(r15i.x) / bitcast<f32>(r15i.y);
    r15i.x = bitcast<i32>(t369);
    // 568: add r15.y, r15.x, l(2.00000003e-01)
    let t370 = bitcast<f32>(r15i.x) + 0.2;
    r15i.y = bitcast<i32>(t370);
    // 569: mul r15.xy, r15.xyxx, l(7.69230783e-01, 7.69230783e-01, 0.00000000e+00, 0.00000000e+00)
    let t371 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(0.7692308, 0.7692308);
    r15i.x = bitcast<i32>(t371.x);
    r15i.y = bitcast<i32>(t371.y);
    // 570: max r16.xyz, r9.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t372 = max(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z), vec3<f32>(0.01, 0.01, 0.01));
    r16i.x = bitcast<i32>(t372.x);
    r16i.y = bitcast<i32>(t372.y);
    r16i.z = bitcast<i32>(t372.z);
    // 571: min r16.xyz, r16.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t373 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r16i.x = bitcast<i32>(t373.x);
    r16i.y = bitcast<i32>(t373.y);
    r16i.z = bitcast<i32>(t373.z);
    // 572: dp3 r15.z, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t374 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r15i.z = bitcast<i32>(t374);
    // 573: ge r15.w, r16.y, r16.z
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 574: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 575: add r17.xy, -r16.zyzz, r16.yzyy
    let t375 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17i.x = bitcast<i32>(t375.x);
    r17i.y = bitcast<i32>(t375.y);
    // 576: mad r17.xy, r15.w, r17.xyxx, r16.zyzz
    let t376 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y));
    r17i.x = bitcast<i32>(t376.x);
    r17i.y = bitcast<i32>(t376.y);
    // 577: ge r15.w, r16.x, r17.x
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r17i.x));
    // 578: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 579: mov r17.z, r16.x
    r17i.z = r16i.x;
    // 580: add r18.xyz, -r17.xyzx, r17.zyxz
    let t377 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    r18.x = t377.x;
    r18.y = t377.y;
    r18.z = t377.z;
    // 581: mad r17.xyz, r15.w, r18.xyzx, r17.xyzx
    let t378 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r18.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t378.x);
    r17i.y = bitcast<i32>(t378.y);
    r17i.z = bitcast<i32>(t378.z);
    // 582: min r15.w, r17.y, r17.z
    let t379 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r15i.w = bitcast<i32>(t379);
    // 583: add r15.w, -r15.w, r17.x
    let t380 = (-bitcast<f32>(r15i.w)) + bitcast<f32>(r17i.x);
    r15i.w = bitcast<i32>(t380);
    // 584: add r16.w, r17.x, l(1.00000001e-10)
    r16.w = bitcast<f32>(r17i.x) + 1.0e-10;
    // 585: div r15.w, r15.w, r16.w
    let t381 = bitcast<f32>(r15i.w) / r16.w;
    r15i.w = bitcast<i32>(t381);
    // 586: mad r15.z, r15.z, l(-3.00000012e-01), l(3.00000012e-01)
    let t382 = bitcast<f32>(r15i.z) * -0.3 + 0.3;
    r15i.z = bitcast<i32>(t382);
    // 587: max r4.z, r4.z, l(0.00000000e+00)
    let t383 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t383);
    // 588: max r15.z, r4.z, r15.z
    let t384 = max(bitcast<f32>(r4i.z), bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t384);
    // 589: mul r16.xyz, r15.z, r16.xyzx
    let t385 = vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t385.x);
    r16i.y = bitcast<i32>(t385.y);
    r16i.z = bitcast<i32>(t385.z);
    // 590: mad r15.z, r15.w, l(2.50000000e-01), l(1.00000000e+00)
    let t386 = bitcast<f32>(r15i.w) * 0.25 + 1.0;
    r15i.z = bitcast<i32>(t386);
    // 591: mul r16.xyz, r15.z, r16.xyzx
    let t387 = vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t387.x);
    r16i.y = bitcast<i32>(t387.y);
    r16i.z = bitcast<i32>(t387.z);
    // 592: log r17.xyz, r16.xyzx
    let t388 = log2(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r17i.x = bitcast<i32>(t388.x);
    r17i.y = bitcast<i32>(t388.y);
    r17i.z = bitcast<i32>(t388.z);
    // 593: mul r18.xyz, r17.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t389 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r18.x = t389.x;
    r18.y = t389.y;
    r18.z = t389.z;
    // 594: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t390 = max(r18.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r18.x = t390.x;
    r18.y = t390.y;
    r18.z = t390.z;
    // 595: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t391 = min(r18.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r18.x = t391.x;
    r18.y = t391.y;
    r18.z = t391.z;
    // 596: mov_sat r16.xyz, r16.xyzx
    let t392 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t392.x);
    r16i.y = bitcast<i32>(t392.y);
    r16i.z = bitcast<i32>(t392.z);
    // 597: add r18.xyz, r18.xyzx, r16.xyzx
    let t393 = r18.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r18.x = t393.x;
    r18.y = t393.y;
    r18.z = t393.z;
    // 598: dp3 r15.z, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t394 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r15i.z = bitcast<i32>(t394);
    // 599: mad r13.y, r13.y, l(6.99999988e-01), l(3.00000012e-01)
    let t395 = bitcast<f32>(r13i.y) * 0.7 + 0.3;
    r13i.y = bitcast<i32>(t395);
    // 600: mad r15.z, r15.z, l(8.00000012e-01), l(2.00000003e-01)
    let t396 = bitcast<f32>(r15i.z) * 0.8 + 0.2;
    r15i.z = bitcast<i32>(t396);
    // 601: mul r13.y, r13.y, r15.z
    let t397 = bitcast<f32>(r13i.y) * bitcast<f32>(r15i.z);
    r13i.y = bitcast<i32>(t397);
    // 602: min r19.xy, r13.y, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t398 = min(vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)), vec2<f32>(1.0, 10.0));
    r19.x = t398.x;
    r19.y = t398.y;
    // 603: sample_indexable(texture2d) r13.y, r15.y, t12.xyzw, s12
    let t399 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)), 0.0).y;
    r13i.y = bitcast<i32>(t399);
    // 604: mad_sat r13.y, r13.y, l(1.20000005e+00), l(-3.00000012e-01)
    let t400 = saturate(bitcast<f32>(r13i.y) * 1.2 + -0.3);
    r13i.y = bitcast<i32>(t400);
    // 605: sample_indexable(texture2d) r15.x, r15.x, t12.yxzw, s12
    let t401 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)), 0.0).y;
    r15i.x = bitcast<i32>(t401);
    // 606: mov_sat r15.xw, r15.xxxw
    let t402 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)));
    r15i.x = bitcast<i32>(t402.x);
    r15i.w = bitcast<i32>(t402.y);
    // 607: add r15.y, -r19.x, l(1.00000000e+00)
    let t403 = (-r19.x) + 1.0;
    r15i.y = bitcast<i32>(t403);
    // 608: max r15.y, r14.x, r15.y
    let t404 = max(bitcast<f32>(r14i.x), bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t404);
    // 609: add r15.x, -r13.y, r15.x
    let t405 = (-bitcast<f32>(r13i.y)) + bitcast<f32>(r15i.x);
    r15i.x = bitcast<i32>(t405);
    // 610: mad r13.y, r15.y, r15.x, r13.y
    let t406 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x) + bitcast<f32>(r13i.y);
    r13i.y = bitcast<i32>(t406);
    // 611: mul r8.xyz, r8.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t407 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(1.0, -1.1, 1.0);
    r8i.x = bitcast<i32>(t407.x);
    r8i.y = bitcast<i32>(t407.y);
    r8i.z = bitcast<i32>(t407.z);
    // 612: dp3 r8.x, r8.xyzx, r1.xyzx
    let t408 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.x = bitcast<i32>(t408);
    // 613: add r8.yz, r6.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t409 = r6.ww + vec2<f32>(0.5, 1.0);
    r8i.y = bitcast<i32>(t409.x);
    r8i.z = bitcast<i32>(t409.y);
    // 614: add_sat r8.y, r8.y, r8.y
    let t410 = saturate(bitcast<f32>(r8i.y) + bitcast<f32>(r8i.y));
    r8i.y = bitcast<i32>(t410);
    // 615: add r15.x, -cb4[21].z, l(1.00000000e+00)
    let t411 = (-m.ext[21].z) + 1.0;
    r15i.x = bitcast<i32>(t411);
    // 616: mad_sat r9.w, -r9.w, r11.y, l(1.00000000e+00)
    r9.w = saturate((-r9.w) * r11.y + 1.0);
    // 617: min r11.y, r9.w, r15.x
    r11.y = min(r9.w, bitcast<f32>(r15i.x));
    // 618: mad r1.w, v7.y, r1.w, l(1.00000000e+00)
    let t412 = v7.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t412);
    // 619: mul_sat r1.w, r1.w, l(5.00000000e-01)
    let t413 = saturate(bitcast<f32>(r1i.w) * 0.5);
    r1i.w = bitcast<i32>(t413);
    // 620: add r15.x, -r14.x, l(1.00000000e+00)
    let t414 = (-bitcast<f32>(r14i.x)) + 1.0;
    r15i.x = bitcast<i32>(t414);
    // 621: max r1.w, r1.w, r15.x
    let t415 = max(bitcast<f32>(r1i.w), bitcast<f32>(r15i.x));
    r1i.w = bitcast<i32>(t415);
    // 622: mul r1.w, r13.y, r1.w
    let t416 = bitcast<f32>(r13i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t416);
    // 623: add r8.x, r8.x, l(6.00000024e-01)
    let t417 = bitcast<f32>(r8i.x) + 0.6;
    r8i.x = bitcast<i32>(t417);
    // 624: mad_sat r8.x, r8.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t418 = saturate(bitcast<f32>(r8i.x) * -4.1666665 + 5.0);
    r8i.x = bitcast<i32>(t418);
    // 625: mul r1.w, r1.w, r8.x
    let t419 = bitcast<f32>(r1i.w) * bitcast<f32>(r8i.x);
    r1i.w = bitcast<i32>(t419);
    // 626: mul r1.w, r8.y, r1.w
    let t420 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t420);
    // 627: mul r8.x, r11.y, r1.w
    let t421 = r11.y * bitcast<f32>(r1i.w);
    r8i.x = bitcast<i32>(t421);
    // 628: mul r0.z, r0.z, r8.x
    let t422 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.x);
    r0i.z = bitcast<i32>(t422);
    // 629: mul r0.z, r1.w, r0.z
    let t423 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t423);
    // 630: mad r20.xyzw, r19.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r20 = r19.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 631: add r1.w, r19.y, l(-1.00000000e+00)
    let t424 = r19.y + -1.0;
    r1i.w = bitcast<i32>(t424);
    // 632: mul r1.w, r1.w, l(1.11111112e-01)
    let t425 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t425);
    // 633: max r1.w, r1.w, l(0.00000000e+00)
    let t426 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t426);
    // 634: add r15.xyz, -r20.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t427 = (-r20.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r15i.x = bitcast<i32>(t427.x);
    r15i.y = bitcast<i32>(t427.y);
    r15i.z = bitcast<i32>(t427.z);
    // 635: mad r15.xyz, r1.w, r15.xyzx, r20.xyzx
    let t428 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + r20.xyz;
    r15i.x = bitcast<i32>(t428.x);
    r15i.y = bitcast<i32>(t428.y);
    r15i.z = bitcast<i32>(t428.z);
    // 636: add_sat r15.xyz, r7.y, r15.xyzx
    let t429 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t429.x);
    r15i.y = bitcast<i32>(t429.y);
    r15i.z = bitcast<i32>(t429.z);
    // 637: mad r19.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r5.xxyz
    let t430 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r19.y = t430.x;
    r19.z = t430.y;
    r19.w = t430.z;
    // 638: dp3 r1.w, r19.yzwy, r19.yzwy
    let t431 = dot(r19.yzw, r19.yzw);
    r1i.w = bitcast<i32>(t431);
    // 639: max r1.w, r1.w, l(1.17549435e-38)
    let t432 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t432);
    // 640: rsq r1.w, r1.w
    let t433 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t433);
    // 641: mul r19.yzw, r1.w, r19.yyzw
    let t434 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r19.yzw;
    r19.y = t434.x;
    r19.z = t434.y;
    r19.w = t434.z;
    // 642: dp3 r1.w, r10.xyzx, r19.yzwy
    let t435 = dot(r10.xyz, r19.yzw);
    r1i.w = bitcast<i32>(t435);
    // 643: add r1.w, r1.w, l(3.00000000e+00)
    let t436 = bitcast<f32>(r1i.w) + 3.0;
    r1i.w = bitcast<i32>(t436);
    // 644: mul_sat r1.w, r1.w, l(2.50000000e-01)
    let t437 = saturate(bitcast<f32>(r1i.w) * 0.25);
    r1i.w = bitcast<i32>(t437);
    // 645: mad r19.yzw, r18.xxyz, r1.w, -r15.xxyz
    let t438 = r18.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r19.y = t438.x;
    r19.z = t438.y;
    r19.w = t438.z;
    // 646: mad r19.yzw, r19.x, r19.yyzw, r15.xxyz
    let t439 = r19.xxx * r19.yzw + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r19.y = t439.x;
    r19.z = t439.y;
    r19.w = t439.z;
    // 647: mad r1.w, r6.w, l(8.00000012e-01), r5.y
    let t440 = r6.w * 0.8 + bitcast<f32>(r5i.y);
    r1i.w = bitcast<i32>(t440);
    // 648: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t441 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t441);
    // 649: mul r1.w, r11.w, r1.w
    let t442 = r11.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t442);
    // 650: mul_sat r7.y, r10.w, cb4[21].w
    let t443 = saturate(r10.w * m.ext[21].w);
    r7i.y = bitcast<i32>(t443);
    // 651: mul r7.w, r7.w, cb4[10].x
    r7.w = r7.w * m.ext[10].x;
    // 652: sample_indexable(texture2d) r1.w, r1.w, t12.xywz, s12
    let t444 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t444);
    // 653: mul r1.w, r1.w, cb4[10].y
    let t445 = bitcast<f32>(r1i.w) * m.ext[10].y;
    r1i.w = bitcast<i32>(t445);
    // 654: max r1.w, r1.w, r7.w
    let t446 = max(bitcast<f32>(r1i.w), r7.w);
    r1i.w = bitcast<i32>(t446);
    // 655: max r7.w, r10.w, l(0.00000000e+00)
    r7.w = max(r10.w, 0.0);
    // 656: mul_sat r7.w, r7.w, cb4[10].w
    r7.w = saturate(r7.w * m.ext[10].w);
    // 657: max r1.w, r1.w, r7.w
    let t447 = max(bitcast<f32>(r1i.w), r7.w);
    r1i.w = bitcast<i32>(t447);
    // 658: max r1.w, r7.y, r1.w
    let t448 = max(bitcast<f32>(r7i.y), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t448);
    // 659: add r7.w, r1.w, r13.z
    r7.w = bitcast<f32>(r1i.w) + bitcast<f32>(r13i.z);
    // 660: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 661: mov_sat r20.xyz, r19.yzwy
    let t449 = saturate(r19.yzw);
    r20.x = t449.x;
    r20.y = t449.y;
    r20.z = t449.z;
    // 662: mad r21.xyz, r20.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t450 = r20.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t450.x;
    r21.y = t450.y;
    r21.z = t450.z;
    // 663: dp3 r8.x, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t451 = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t451);
    // 664: add r22.xyz, -r21.xyzx, r8.x
    let t452 = (-r21.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r22.x = t452.x;
    r22.y = t452.y;
    r22.z = t452.z;
    // 665: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t453 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t453.x;
    r21.y = t453.y;
    r21.z = t453.z;
    // 666: mad r22.xyz, r20.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t454 = r20.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t454.x;
    r22.y = t454.y;
    r22.z = t454.z;
    // 667: dp3 r8.x, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t455 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t455);
    // 668: add r23.xyz, -r22.xyzx, r8.x
    let t456 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r23.x = t456.x;
    r23.y = t456.y;
    r23.z = t456.z;
    // 669: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t457 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t457.x;
    r22.y = t457.y;
    r22.z = t457.z;
    // 670: add r22.xyz, -r21.xyzx, r22.xyzx
    let t458 = (-r21.xyz) + r22.xyz;
    r22.x = t458.x;
    r22.y = t458.y;
    r22.z = t458.z;
    // 671: mad r21.xyz, r14.x, r22.xyzx, r21.xyzx
    let t459 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) * r22.xyz + r21.xyz;
    r21.x = t459.x;
    r21.y = t459.y;
    r21.z = t459.z;
    // 672: mad r22.xyz, r10.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t460 = r10.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t460.x;
    r22.y = t460.y;
    r22.z = t460.z;
    // 673: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 674: mad r8.x, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    let t461 = r22.x * 0.5 + 0.5;
    r8i.x = bitcast<i32>(t461);
    // 675: mul r23.xyz, r8.x, r12.yzwy
    let t462 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r23.x = t462.x;
    r23.y = t462.y;
    r23.z = t462.z;
    // 676: mul_sat r8.y, cb4[16].w, l(8.99999976e-01)
    let t463 = saturate(m.ext[16].w * 0.9);
    r8i.y = bitcast<i32>(t463);
    // 677: add r11.y, r8.y, l(5.00000000e-01)
    r11.y = bitcast<f32>(r8i.y) + 0.5;
    // 678: min r11.y, r11.y, l(1.00000000e+00)
    r11.y = min(r11.y, 1.0);
    // 679: add r11.w, r4.z, l(-1.00000000e+00)
    r11.w = bitcast<f32>(r4i.z) + -1.0;
    // 680: add_sat r13.y, -r11.w, l(1.00000000e+00)
    let t464 = saturate((-r11.w) + 1.0);
    r13i.y = bitcast<i32>(t464);
    // 681: and r14.x, v10.x, l(1065353216)
    r14i.x = select(0i, -1i, front) & 1065353216i;
    // 682: mul r0.z, r0.z, r14.x
    let t465 = bitcast<f32>(r0i.z) * bitcast<f32>(r14i.x);
    r0i.z = bitcast<i32>(t465);
    // 683: mad r12.yzw, r12.yyzw, r8.x, r21.xxyz
    let t466 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) + r21.xyz;
    r12i.y = bitcast<i32>(t466.x);
    r12i.z = bitcast<i32>(t466.y);
    r12i.w = bitcast<i32>(t466.z);
    // 684: mul r12.yzw, r0.z, r12.yyzw
    let t467 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t467.x);
    r12i.z = bitcast<i32>(t467.y);
    r12i.w = bitcast<i32>(t467.z);
    // 685: mul r12.yzw, r11.y, r12.yyzw
    let t468 = r11.yyy * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t468.x);
    r12i.z = bitcast<i32>(t468.y);
    r12i.w = bitcast<i32>(t468.z);
    // 686: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t469 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t469.x;
    r21.y = t469.y;
    r21.z = t469.z;
    // 687: dp3 r0.z, r21.xyzx, r21.xyzx
    let t470 = dot(r21.xyz, r21.xyz);
    r0i.z = bitcast<i32>(t470);
    // 688: sqrt r0.z, r0.z
    let t471 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t471);
    // 689: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t472 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t472);
    // 690: max r0.z, r0.z, l(0.00000000e+00)
    let t473 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t473);
    // 691: mul r12.yzw, r0.z, r12.yyzw
    let t474 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t474.x);
    r12i.z = bitcast<i32>(t474.y);
    r12i.w = bitcast<i32>(t474.z);
    // 692: max r0.z, r13.y, r13.w
    let t475 = max(bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r0i.z = bitcast<i32>(t475);
    // 693: mul r12.yzw, r0.z, r12.yyzw
    let t476 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t476.x);
    r12i.z = bitcast<i32>(t476.y);
    r12i.w = bitcast<i32>(t476.z);
    // 694: mul_sat r12.yzw, r12.yyzw, cb0[7].xxyz
    let t477 = saturate(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * ac_light_color().xyz);
    r12i.y = bitcast<i32>(t477.x);
    r12i.z = bitcast<i32>(t477.y);
    r12i.w = bitcast<i32>(t477.z);
    // 695: mul r21.xy, r8.y, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t478 = vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec2<f32>(-0.6, 0.8);
    r21.x = t478.x;
    r21.y = t478.y;
    // 696: mad r8.x, r8.y, l(6.70000017e-01), l(3.30000013e-01)
    let t479 = bitcast<f32>(r8i.y) * 0.67 + 0.33;
    r8i.x = bitcast<i32>(t479);
    // 697: dp3 r11.y, r5.xyzx, r1.xyzx
    r11.y = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 698: add r13.y, -r11.y, l(1.00000000e+00)
    let t480 = (-r11.y) + 1.0;
    r13i.y = bitcast<i32>(t480);
    // 699: max r13.y, r13.y, l(9.99999975e-05)
    let t481 = max(bitcast<f32>(r13i.y), 0.0001);
    r13i.y = bitcast<i32>(t481);
    // 700: mul r16.w, r13.y, r13.y
    r16.w = bitcast<f32>(r13i.y) * bitcast<f32>(r13i.y);
    // 701: mul r17.w, r13.y, r16.w
    let t482 = bitcast<f32>(r13i.y) * r16.w;
    r17i.w = bitcast<i32>(t482);
    // 702: mul r17.w, r17.w, l(2.50000000e-01)
    let t483 = bitcast<f32>(r17i.w) * 0.25;
    r17i.w = bitcast<i32>(t483);
    // 703: min r4.x, r17.w, l(1.00000000e+00)
    let t484 = min(bitcast<f32>(r17i.w), 1.0);
    r4i.x = bitcast<i32>(t484);
    // 704: movc r17.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r17i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 705: mul r4.xy, r4.xyxx, r17.w
    let t485 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r4i.x = bitcast<i32>(t485.x);
    r4i.y = bitcast<i32>(t485.y);
    // 706: mul r21.zw, r4.xxxy, r8.x
    let t486 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r21.z = t486.x;
    r21.w = t486.y;
    // 707: ge r17.w, r2.y, r2.z
    r17i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 708: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 709: mov r24.xy, r2.zyzz
    let t487 = vec2<i32>(bitcast<i32>(r2.z), bitcast<i32>(r2.y));
    r24i.x = t487.x;
    r24i.y = t487.y;
    // 710: mov r24.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t488 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r24.z = bitcast<f32>(t488.x);
    r24i.w = t488.y;
    // 711: add r25.xy, r2.yzyy, -r24.xyxx
    let t489 = r2.yz + (-vec2<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y)));
    r25i.x = bitcast<i32>(t489.x);
    r25i.y = bitcast<i32>(t489.y);
    // 712: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t490 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r25i.z = t490.x;
    r25i.w = t490.y;
    // 713: mad r24.xyzw, r17.w, r25.xyzw, r24.xyzw
    let t491 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t491.x);
    r24i.y = bitcast<i32>(t491.y);
    r24.z = t491.z;
    r24i.w = bitcast<i32>(t491.w);
    // 714: ge r17.w, r2.x, r24.x
    r17i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r24i.x));
    // 715: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 716: mov r25.xyz, r24.xywx
    let t492 = r24i.xyw;
    r25i.x = t492.x;
    r25i.y = t492.y;
    r25i.z = t492.z;
    // 717: mov r25.w, r2.x
    r25i.w = bitcast<i32>(r2.x);
    // 718: mov r24.xyw, r25.wywx
    let t493 = r25i.wyx;
    r24i.x = t493.x;
    r24i.y = t493.y;
    r24i.w = t493.z;
    // 719: add r24.xyzw, -r25.xyzw, r24.xyzw
    let t494 = (-vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w))) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t494.x);
    r24i.y = bitcast<i32>(t494.y);
    r24.z = t494.z;
    r24i.w = bitcast<i32>(t494.w);
    // 720: mad r24.xyzw, r17.w, r24.xyzw, r25.xyzw
    let t495 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w)) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r24i.x = bitcast<i32>(t495.x);
    r24i.y = bitcast<i32>(t495.y);
    r24.z = t495.z;
    r24i.w = bitcast<i32>(t495.w);
    // 721: min r17.w, r24.y, r24.w
    let t496 = min(bitcast<f32>(r24i.y), bitcast<f32>(r24i.w));
    r17i.w = bitcast<i32>(t496);
    // 722: add r17.w, -r17.w, r24.x
    let t497 = (-bitcast<f32>(r17i.w)) + bitcast<f32>(r24i.x);
    r17i.w = bitcast<i32>(t497);
    // 723: add r18.w, -r24.y, r24.w
    r18.w = (-bitcast<f32>(r24i.y)) + bitcast<f32>(r24i.w);
    // 724: mad r22.x, r17.w, l(6.00000000e+00), l(1.00000001e-10)
    r22.x = bitcast<f32>(r17i.w) * 6.0 + 1.0e-10;
    // 725: div r18.w, r18.w, r22.x
    r18.w = r18.w / r22.x;
    // 726: add r18.w, r18.w, r24.z
    r18.w = r18.w + r24.z;
    // 727: add r22.x, r24.x, l(1.00000001e-10)
    r22.x = bitcast<f32>(r24i.x) + 1.0e-10;
    // 728: div r17.w, r17.w, r22.x
    let t498 = bitcast<f32>(r17i.w) / r22.x;
    r17i.w = bitcast<i32>(t498);
    // 729: mul r22.x, r24.x, l(5.00000000e+01)
    r22.x = bitcast<f32>(r24i.x) * 50.0;
    // 730: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 731: mad r22.w, r17.w, l(5.00000000e-01), l(5.00000000e-01)
    r22.w = bitcast<f32>(r17i.w) * 0.5 + 0.5;
    // 732: mul r22.x, r22.x, r22.w
    r22.x = r22.x * r22.w;
    // 733: mad r22.w, r24.x, l(-4.00000006e-01), l(1.20000005e+00)
    r22.w = bitcast<f32>(r24i.x) * -0.4 + 1.2;
    // 734: mul_sat r22.x, r22.w, r22.x
    r22.x = saturate(r22.w * r22.x);
    // 735: add r24.xyz, |r18.w|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t499 = abs(r18.www) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r24i.x = bitcast<i32>(t499.x);
    r24i.y = bitcast<i32>(t499.y);
    r24.z = t499.z;
    // 736: frc r24.xyz, r24.xyzx
    let t500 = fract(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z));
    r24i.x = bitcast<i32>(t500.x);
    r24i.y = bitcast<i32>(t500.y);
    r24.z = t500.z;
    // 737: mad r24.xyz, r24.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t501 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r24i.x = bitcast<i32>(t501.x);
    r24i.y = bitcast<i32>(t501.y);
    r24.z = t501.z;
    // 738: add_sat r24.xyz, |r24.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t502 = saturate(abs(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r24i.x = bitcast<i32>(t502.x);
    r24i.y = bitcast<i32>(t502.y);
    r24.z = t502.z;
    // 739: add r24.xyz, r24.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t503 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r24i.x = bitcast<i32>(t503.x);
    r24i.y = bitcast<i32>(t503.y);
    r24.z = t503.z;
    // 740: mad r24.xyz, r22.x, r24.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t504 = r22.xxx * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t504.x);
    r24i.y = bitcast<i32>(t504.y);
    r24.z = t504.z;
    // 741: add_sat r17.w, r17.w, r17.w
    let t505 = saturate(bitcast<f32>(r17i.w) + bitcast<f32>(r17i.w));
    r17i.w = bitcast<i32>(t505);
    // 742: mad r24.xyz, r24.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t506 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r24i.x = bitcast<i32>(t506.x);
    r24i.y = bitcast<i32>(t506.y);
    r24.z = t506.z;
    // 743: mad r24.xyz, r17.w, r24.xyzx, -r15.xyzx
    let t507 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r24i.x = bitcast<i32>(t507.x);
    r24i.y = bitcast<i32>(t507.y);
    r24.z = t507.z;
    // 744: mad r22.xw, r19.x, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, -8.99999976e-01), l(4.00000006e-01, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t508 = r19.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.x = t508.x;
    r22.w = t508.y;
    // 745: add r6.w, r6.w, r20.w
    r6.w = r6.w + r20.w;
    // 746: add r17.w, -r22.x, l(1.00000000e+00)
    let t509 = (-r22.x) + 1.0;
    r17i.w = bitcast<i32>(t509);
    // 747: mul r6.w, r6.w, r17.w
    r6.w = r6.w * bitcast<f32>(r17i.w);
    // 748: add r17.w, r20.w, r20.w
    let t510 = r20.w + r20.w;
    r17i.w = bitcast<i32>(t510);
    // 749: div r6.w, r6.w, r17.w
    r6.w = r6.w / bitcast<f32>(r17i.w);
    // 750: add_sat r6.w, r6.w, r22.x
    r6.w = saturate(r6.w + r22.x);
    // 751: min r6.w, r19.x, r6.w
    r6.w = min(r19.x, r6.w);
    // 752: add r24.xyz, r24.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t511 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r24i.x = bitcast<i32>(t511.x);
    r24i.y = bitcast<i32>(t511.y);
    r24.z = t511.z;
    // 753: mad r24.xyz, r6.w, r24.xyzx, r15.xyzx
    let t512 = r6.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r24i.x = bitcast<i32>(t512.x);
    r24i.y = bitcast<i32>(t512.y);
    r24.z = t512.z;
    // 754: dp2 r6.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    r6.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r9i.x), r9.z));
    // 755: dp3 r17.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t513 = dot(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z), vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t513);
    // 756: mad r18.w, r10.w, l(-5.00000000e-01), r21.x
    r18.w = r10.w * -0.5 + r21.x;
    // 757: add r6.w, r6.w, r18.w
    r6.w = r6.w + r18.w;
    // 758: add r6.w, r6.w, l(3.00000012e-01)
    r6.w = r6.w + 0.3;
    // 759: add r25.xyz, -r24.xyzx, r17.w
    let t514 = (-vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r25i.x = bitcast<i32>(t514.x);
    r25i.y = bitcast<i32>(t514.y);
    r25i.z = bitcast<i32>(t514.z);
    // 760: mad r24.xyz, r6.w, r25.xyzx, r24.xyzx
    let t515 = r6.www * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z);
    r24i.x = bitcast<i32>(t515.x);
    r24i.y = bitcast<i32>(t515.y);
    r24.z = t515.z;
    // 761: mov r5.w, l(1.00000000e+00)
    r5.w = 1.0;
    // 762: dp4 r25.x, cb2[25].xyzw, r5.xyzw
    let t516 = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.x = bitcast<i32>(t516);
    // 763: dp4 r25.y, cb2[26].xyzw, r5.xyzw
    let t517 = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.y = bitcast<i32>(t517);
    // 764: dp4 r25.z, cb2[27].xyzw, r5.xyzw
    let t518 = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.z = bitcast<i32>(t518);
    // 765: mul r26.xyzw, r5.yzzx, r5.xyzz
    r26 = vec4<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.x)) * vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z));
    // 766: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 767: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 768: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 769: mul r5.w, r5.y, r5.y
    r5.w = bitcast<f32>(r5i.y) * bitcast<f32>(r5i.y);
    // 770: mad r5.w, r5.x, r5.x, -r5.w
    r5.w = bitcast<f32>(r5i.x) * bitcast<f32>(r5i.x) + (-r5.w);
    // 771: mad r26.xyz, cb2[31].xyzx, r5.w, r27.xyzx
    let t519 = ac_sh(6).xyz * r5.www + r27.xyz;
    r26.x = t519.x;
    r26.y = t519.y;
    r26.z = t519.z;
    // 772: add r25.xyz, r25.xyzx, r26.xyzx
    let t520 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r26.xyz;
    r25i.x = bitcast<i32>(t520.x);
    r25i.y = bitcast<i32>(t520.y);
    r25i.z = bitcast<i32>(t520.z);
    // 773: max r25.xyz, r25.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t521 = max(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r25i.x = bitcast<i32>(t521.x);
    r25i.y = bitcast<i32>(t521.y);
    r25i.z = bitcast<i32>(t521.z);
    // 774: dp3 r5.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 775: add r26.xyz, -r25.xyzx, r5.w
    let t522 = (-vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z))) + r5.www;
    r26.x = t522.x;
    r26.y = t522.y;
    r26.z = t522.z;
    // 776: mad_sat r25.xyz, r26.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r25.xyzx
    let t523 = saturate(r26.xyz * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)));
    r25i.x = bitcast<i32>(t523.x);
    r25i.y = bitcast<i32>(t523.y);
    r25i.z = bitcast<i32>(t523.z);
    // 777: mad r5.w, -r10.w, cb4[10].z, l(1.00000000e+00)
    r5.w = (-r10.w) * m.ext[10].z + 1.0;
    // 778: max r5.w, r5.w, l(7.50000000e-01)
    r5.w = max(r5.w, 0.75);
    // 779: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 780: max r17.xyz, r17.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t524 = max(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r17i.x = bitcast<i32>(t524.x);
    r17i.y = bitcast<i32>(t524.y);
    r17i.z = bitcast<i32>(t524.z);
    // 781: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t525 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r17i.x = bitcast<i32>(t525.x);
    r17i.y = bitcast<i32>(t525.y);
    r17i.z = bitcast<i32>(t525.z);
    // 782: add r16.xyz, r16.xyzx, r17.xyzx
    let t526 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r16i.x = bitcast<i32>(t526.x);
    r16i.y = bitcast<i32>(t526.y);
    r16i.z = bitcast<i32>(t526.z);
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
    // 789: mad r16.xyz, r25.xyzx, r5.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t527 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) * r5.www + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t527.x);
    r16i.y = bitcast<i32>(t527.y);
    r16i.z = bitcast<i32>(t527.z);
    // 790: mad r16.xyz, r6.w, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t528 = r6.www * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t528.x);
    r16i.y = bitcast<i32>(t528.y);
    r16i.z = bitcast<i32>(t528.z);
    // 791: add r5.w, -r22.y, r22.z
    r5.w = (-r22.y) + r22.z;
    // 792: mad r17.xyz, r16.xyzx, r5.w, r22.y
    let t529 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r5.www + r22.yyy;
    r17i.x = bitcast<i32>(t529.x);
    r17i.y = bitcast<i32>(t529.y);
    r17i.z = bitcast<i32>(t529.z);
    // 793: mul r22.xyz, r4.z, r9.xyzx
    let t530 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z);
    r22.x = t530.x;
    r22.y = t530.y;
    r22.z = t530.z;
    // 794: max r5.w, r22.y, r22.x
    r5.w = max(r22.y, r22.x);
    // 795: max r5.w, r22.z, r5.w
    r5.w = max(r22.z, r5.w);
    // 796: mul r5.w, r4.z, r5.w
    r5.w = bitcast<f32>(r4i.z) * r5.w;
    // 797: max r5.w, r5.w, l(0.00000000e+00)
    r5.w = max(r5.w, 0.0);
    // 798: min r5.w, r5.w, l(2.00000000e+00)
    r5.w = min(r5.w, 2.0);
    // 799: mad r22.xyz, r24.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t531 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r22.x = t531.x;
    r22.y = t531.y;
    r22.z = t531.z;
    // 800: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 801: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    r5.w = r5.w * 0.25 + 0.5;
    // 802: add r24.xyz, r17.xyzx, -r22.xyzx
    let t532 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + (-r22.xyz);
    r24i.x = bitcast<i32>(t532.x);
    r24i.y = bitcast<i32>(t532.y);
    r24.z = t532.z;
    // 803: mad r22.xyz, r5.w, r24.xyzx, r22.xyzx
    let t533 = r5.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r22.x = t533.x;
    r22.y = t533.y;
    r22.z = t533.z;
    // 804: mad r4.xy, -r8.x, r4.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t534 = (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x))) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(1.0, 1.0);
    r4i.x = bitcast<i32>(t534.x);
    r4i.y = bitcast<i32>(t534.y);
    // 805: mad r24.xy, r10.w, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t535 = r10.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r24i.x = bitcast<i32>(t535.x);
    r24i.y = bitcast<i32>(t535.y);
    // 806: add r5.w, -r24.x, l(1.00000000e+00)
    r5.w = (-bitcast<f32>(r24i.x)) + 1.0;
    // 807: mad r16.xyz, r16.xyzx, r5.w, r24.x
    let t536 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r5.www + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.x), bitcast<f32>(r24i.x));
    r16i.x = bitcast<i32>(t536.x);
    r16i.y = bitcast<i32>(t536.y);
    r16i.z = bitcast<i32>(t536.z);
    // 808: dp3 r5.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 809: add r24.xzw, -r16.xxyz, r5.w
    let t537 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + r5.www;
    r24i.x = bitcast<i32>(t537.x);
    r24.z = t537.y;
    r24i.w = bitcast<i32>(t537.z);
    // 810: mad_sat r16.xyz, r24.y, r24.xzwx, r16.xyzx
    let t538 = saturate(vec3<f32>(bitcast<f32>(r24i.y), bitcast<f32>(r24i.y), bitcast<f32>(r24i.y)) * vec3<f32>(bitcast<f32>(r24i.x), r24.z, bitcast<f32>(r24i.w)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t538.x);
    r16i.y = bitcast<i32>(t538.y);
    r16i.z = bitcast<i32>(t538.z);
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
    // 816: add r8.x, r13.x, r7.w
    let t539 = bitcast<f32>(r13i.x) + r7.w;
    r8i.x = bitcast<i32>(t539);
    // 817: min r8.x, r8.x, l(1.00000000e+00)
    let t540 = min(bitcast<f32>(r8i.x), 1.0);
    r8i.x = bitcast<i32>(t540);
    // 818: add r8.x, r8.x, l(-1.00000000e+00)
    let t541 = bitcast<f32>(r8i.x) + -1.0;
    r8i.x = bitcast<i32>(t541);
    // 819: mad r8.x, r21.y, r8.x, l(1.00000000e+00)
    let t542 = r21.y * bitcast<f32>(r8i.x) + 1.0;
    r8i.x = bitcast<i32>(t542);
    // 820: mad r7.y, r7.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t543 = bitcast<f32>(r7i.y) * -0.7 + 1.0;
    r7i.y = bitcast<i32>(t543);
    // 821: min r7.y, r7.y, r8.x
    let t544 = min(bitcast<f32>(r7i.y), bitcast<f32>(r8i.x));
    r7i.y = bitcast<i32>(t544);
    // 822: mul r7.y, r19.x, r7.y
    let t545 = r19.x * bitcast<f32>(r7i.y);
    r7i.y = bitcast<i32>(t545);
    // 823: add r24.xyz, -r22.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t546 = (-r22.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t546.x);
    r24i.y = bitcast<i32>(t546.y);
    r24.z = t546.z;
    // 824: mad r24.xyz, r7.y, r24.xyzx, r22.xyzx
    let t547 = vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r24i.x = bitcast<i32>(t547.x);
    r24i.y = bitcast<i32>(t547.y);
    r24.z = t547.z;
    // 825: mov_sat r17.xyz, r17.xyzx
    let t548 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t548.x);
    r17i.y = bitcast<i32>(t548.y);
    r17i.z = bitcast<i32>(t548.z);
    // 826: add r19.yzw, r19.yyzw, -r20.xxyz
    let t549 = r19.yzw + (-r20.xyz);
    r19.y = t549.x;
    r19.z = t549.y;
    r19.w = t549.z;
    // 827: mad r19.yzw, r13.w, r19.yyzw, r20.xxyz
    let t550 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * r19.yzw + r20.xyz;
    r19.y = t550.x;
    r19.z = t550.y;
    r19.w = t550.z;
    // 828: max r7.y, r18.y, r18.x
    let t551 = max(r18.y, r18.x);
    r7i.y = bitcast<i32>(t551);
    // 829: max r7.y, r18.z, r7.y
    let t552 = max(r18.z, bitcast<f32>(r7i.y));
    r7i.y = bitcast<i32>(t552);
    // 830: min r18.xy, r7.y, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t553 = min(vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)), vec2<f32>(10.0, 7.0));
    r18.x = t553.x;
    r18.y = t553.y;
    // 831: mad r19.yzw, r17.xxyz, r22.w, r19.yyzw
    let t554 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r22.www + r19.yzw;
    r19.y = t554.x;
    r19.z = t554.y;
    r19.w = t554.z;
    // 832: dp3 r7.y, r19.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t555 = dot(r19.yzw, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t555);
    // 833: add r8.x, r18.x, l(-1.00000000e+00)
    let t556 = r18.x + -1.0;
    r8i.x = bitcast<i32>(t556);
    // 834: add r18.xzw, -r19.yyzw, r7.y
    let t557 = (-r19.yzw) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r18.x = t557.x;
    r18.z = t557.y;
    r18.w = t557.z;
    // 835: mad r18.xzw, -r8.x, r18.xxzw, r19.yyzw
    let t558 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x))) * r18.xzw + r19.yzw;
    r18.x = t558.x;
    r18.z = t558.y;
    r18.w = t558.z;
    // 836: min r4.z, r4.z, l(1.00000000e+00)
    let t559 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t559);
    // 837: dp3 r7.y, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t560 = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t560);
    // 838: add r25.xyz, -r20.xyzx, r7.y
    let t561 = (-r20.xyz) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r25i.x = bitcast<i32>(t561.x);
    r25i.y = bitcast<i32>(t561.y);
    r25i.z = bitcast<i32>(t561.z);
    // 839: mad r25.xyz, r4.z, r25.xyzx, r20.xyzx
    let t562 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r20.xyz;
    r25i.x = bitcast<i32>(t562.x);
    r25i.y = bitcast<i32>(t562.y);
    r25i.z = bitcast<i32>(t562.z);
    // 840: dp2 r4.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    let t563 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r9i.x), r9.z));
    r4i.z = bitcast<i32>(t563);
    // 841: add r7.y, r15.w, r18.y
    let t564 = bitcast<f32>(r15i.w) + r18.y;
    r7i.y = bitcast<i32>(t564);
    // 842: add r4.z, r4.z, r7.y
    let t565 = bitcast<f32>(r4i.z) + bitcast<f32>(r7i.y);
    r4i.z = bitcast<i32>(t565);
    // 843: add r4.z, r4.z, l(-8.00000012e-01)
    let t566 = bitcast<f32>(r4i.z) + -0.8;
    r4i.z = bitcast<i32>(t566);
    // 844: mad r4.z, r4.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t567 = bitcast<f32>(r4i.z) * -0.16129033 + 1.0;
    r4i.z = bitcast<i32>(t567);
    // 845: max r4.z, r4.z, l(3.30000013e-01)
    let t568 = max(bitcast<f32>(r4i.z), 0.33);
    r4i.z = bitcast<i32>(t568);
    // 846: min r4.z, r4.z, l(1.00000000e+00)
    let t569 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t569);
    // 847: dp3 r7.y, r9.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t570 = dot(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z), vec3<f32>(0.8, 1.0, 0.6));
    r7i.y = bitcast<i32>(t570);
    // 848: add r9.xyz, r17.xyzx, r25.xyzx
    let t571 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z));
    r9i.x = bitcast<i32>(t571.x);
    r9.y = t571.y;
    r9.z = t571.z;
    // 849: mul_sat r9.xyz, r4.z, r9.xyzx
    let t572 = saturate(vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z));
    r9i.x = bitcast<i32>(t572.x);
    r9.y = t572.y;
    r9.z = t572.z;
    // 850: mul r4.z, r19.x, r15.w
    let t573 = r19.x * bitcast<f32>(r15i.w);
    r4i.z = bitcast<i32>(t573);
    // 851: mul_sat r4.z, r7.y, r4.z
    let t574 = saturate(bitcast<f32>(r7i.y) * bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t574);
    // 852: add r17.xyz, -r9.xyzx, r15.xyzx
    let t575 = (-vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r17i.x = bitcast<i32>(t575.x);
    r17i.y = bitcast<i32>(t575.y);
    r17i.z = bitcast<i32>(t575.z);
    // 853: mad r17.xyw, r4.z, r17.yzyx, r9.yzyx
    let t576 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.x)) + vec3<f32>(r9.y, r9.z, bitcast<f32>(r9i.x));
    r17i.x = bitcast<i32>(t576.x);
    r17i.y = bitcast<i32>(t576.y);
    r17i.w = bitcast<i32>(t576.z);
    // 854: ge r4.z, r17.x, r17.y
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r17i.y));
    // 855: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 856: mov r25.xy, r17.yxyy
    let t577 = r17i.yx;
    r25i.x = t577.x;
    r25i.y = t577.y;
    // 857: mov r25.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t578 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r25i.z = t578.x;
    r25i.w = t578.y;
    // 858: add r26.xy, r17.xyxx, -r25.xyxx
    let t579 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + (-vec2<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y)));
    r26.x = t579.x;
    r26.y = t579.y;
    // 859: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t580 = vec2<f32>(1.0, -1.0);
    r26.z = t580.x;
    r26.w = t580.y;
    // 860: mad r25.xyzw, r4.z, r26.xyzw, r25.xyzw
    let t581 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t581.x);
    r25i.y = bitcast<i32>(t581.y);
    r25i.z = bitcast<i32>(t581.z);
    r25i.w = bitcast<i32>(t581.w);
    // 861: ge r4.z, r17.w, r25.x
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r17i.w) >= bitcast<f32>(r25i.x));
    // 862: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 863: mov r17.xyz, r25.xywx
    let t582 = r25i.xyw;
    r17i.x = t582.x;
    r17i.y = t582.y;
    r17i.z = t582.z;
    // 864: mov r25.xyw, r17.wywx
    let t583 = r17i.wyx;
    r25i.x = t583.x;
    r25i.y = t583.y;
    r25i.w = t583.z;
    // 865: add r25.xyzw, -r17.xyzw, r25.xyzw
    let t584 = (-vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w))) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t584.x);
    r25i.y = bitcast<i32>(t584.y);
    r25i.z = bitcast<i32>(t584.z);
    r25i.w = bitcast<i32>(t584.w);
    // 866: mad r17.xyzw, r4.z, r25.xyzw, r17.xyzw
    let t585 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t585.x);
    r17i.y = bitcast<i32>(t585.y);
    r17i.z = bitcast<i32>(t585.z);
    r17i.w = bitcast<i32>(t585.w);
    // 867: min r4.z, r17.y, r17.w
    let t586 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r4i.z = bitcast<i32>(t586);
    // 868: add r4.z, -r4.z, r17.x
    let t587 = (-bitcast<f32>(r4i.z)) + bitcast<f32>(r17i.x);
    r4i.z = bitcast<i32>(t587);
    // 869: add r7.y, -r17.y, r17.w
    let t588 = (-bitcast<f32>(r17i.y)) + bitcast<f32>(r17i.w);
    r7i.y = bitcast<i32>(t588);
    // 870: mad r8.x, r4.z, l(6.00000000e+00), l(1.00000001e-10)
    let t589 = bitcast<f32>(r4i.z) * 6.0 + 1.0e-10;
    r8i.x = bitcast<i32>(t589);
    // 871: div r7.y, r7.y, r8.x
    let t590 = bitcast<f32>(r7i.y) / bitcast<f32>(r8i.x);
    r7i.y = bitcast<i32>(t590);
    // 872: add r7.y, r7.y, r17.z
    let t591 = bitcast<f32>(r7i.y) + bitcast<f32>(r17i.z);
    r7i.y = bitcast<i32>(t591);
    // 873: add r8.x, r17.x, l(1.00000001e-10)
    let t592 = bitcast<f32>(r17i.x) + 1.0e-10;
    r8i.x = bitcast<i32>(t592);
    // 874: div r4.z, r4.z, r8.x
    let t593 = bitcast<f32>(r4i.z) / bitcast<f32>(r8i.x);
    r4i.z = bitcast<i32>(t593);
    // 875: ge r8.x, r19.z, r19.w
    r8i.x = select(i32(0i), i32(-1i), r19.z >= r19.w);
    // 876: and r8.x, r8.x, l(1065353216)
    r8i.x = r8i.x & 1065353216i;
    // 877: add r9.x, -r19.w, r19.z
    let t594 = (-r19.w) + r19.z;
    r9i.x = bitcast<i32>(t594);
    // 878: mad r8.x, r8.x, r9.x, r19.w
    let t595 = bitcast<f32>(r8i.x) * bitcast<f32>(r9i.x) + r19.w;
    r8i.x = bitcast<i32>(t595);
    // 879: ge r9.x, r19.y, r8.x
    r9i.x = select(i32(0i), i32(-1i), r19.y >= bitcast<f32>(r8i.x));
    // 880: and r9.x, r9.x, l(1065353216)
    r9i.x = r9i.x & 1065353216i;
    // 881: add r9.y, -r8.x, r19.y
    r9.y = (-bitcast<f32>(r8i.x)) + r19.y;
    // 882: mad r8.x, r9.x, r9.y, r8.x
    let t596 = bitcast<f32>(r9i.x) * r9.y + bitcast<f32>(r8i.x);
    r8i.x = bitcast<i32>(t596);
    // 883: min r8.x, r17.x, r8.x
    let t597 = min(bitcast<f32>(r17i.x), bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t597);
    // 884: add r9.xyz, |r7.y|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t598 = abs(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r9i.x = bitcast<i32>(t598.x);
    r9.y = t598.y;
    r9.z = t598.z;
    // 885: frc r9.xyz, r9.xyzx
    let t599 = fract(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z));
    r9i.x = bitcast<i32>(t599.x);
    r9.y = t599.y;
    r9.z = t599.z;
    // 886: mad r9.xyz, r9.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t600 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r9i.x = bitcast<i32>(t600.x);
    r9.y = t600.y;
    r9.z = t600.z;
    // 887: add_sat r9.xyz, |r9.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t601 = saturate(abs(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r9i.x = bitcast<i32>(t601.x);
    r9.y = t601.y;
    r9.z = t601.z;
    // 888: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t602 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t602.x);
    r9.y = t602.y;
    r9.z = t602.z;
    // 889: mad r9.xyz, r4.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t603 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t603.x);
    r9.y = t603.y;
    r9.z = t603.z;
    // 890: min r1.w, r1.w, l(1.00000000e+00)
    let t604 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t604);
    // 891: mul r4.z, r11.w, l(5.00000000e-01)
    let t605 = r11.w * 0.5;
    r4i.z = bitcast<i32>(t605);
    // 892: max r4.z, r4.z, l(0.00000000e+00)
    let t606 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t606);
    // 893: min r4.z, r4.z, l(5.00000000e-01)
    let t607 = min(bitcast<f32>(r4i.z), 0.5);
    r4i.z = bitcast<i32>(t607);
    // 894: mad_sat r7.y, r8.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t608 = saturate(bitcast<f32>(r8i.z) * -0.5 + 1.0);
    r7i.y = bitcast<i32>(t608);
    // 895: add r1.w, r1.w, -r7.y
    let t609 = bitcast<f32>(r1i.w) + (-bitcast<f32>(r7i.y));
    r1i.w = bitcast<i32>(t609);
    // 896: mad_sat r1.w, r4.z, r1.w, r7.y
    let t610 = saturate(bitcast<f32>(r4i.z) * bitcast<f32>(r1i.w) + bitcast<f32>(r7i.y));
    r1i.w = bitcast<i32>(t610);
    // 897: mov_sat r11.w, r11.w
    r11.w = saturate(r11.w);
    // 898: mul r4.z, r11.w, r13.z
    let t611 = r11.w * bitcast<f32>(r13i.z);
    r4i.z = bitcast<i32>(t611);
    // 899: max r1.w, r1.w, r4.z
    let t612 = max(bitcast<f32>(r1i.w), bitcast<f32>(r4i.z));
    r1i.w = bitcast<i32>(t612);
    // 900: mad r9.xyz, r8.x, r9.xyzx, -r18.xzwx
    let t613 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + (-r18.xzw);
    r9i.x = bitcast<i32>(t613.x);
    r9.y = t613.y;
    r9.z = t613.z;
    // 901: mad r9.xyz, r1.w, r9.xyzx, r18.xzwx
    let t614 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + r18.xzw;
    r9i.x = bitcast<i32>(t614.x);
    r9.y = t614.y;
    r9.z = t614.z;
    // 902: mad r1.w, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t615 = bitcast<f32>(r14i.w) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t615);
    // 903: add_sat r4.z, r14.y, l(2.00000003e-01)
    let t616 = saturate(bitcast<f32>(r14i.y) + 0.2);
    r4i.z = bitcast<i32>(t616);
    // 904: add r4.z, r1.w, r4.z
    let t617 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t617);
    // 905: mul r4.z, r4.z, l(-4.00000006e-01)
    let t618 = bitcast<f32>(r4i.z) * -0.4;
    r4i.z = bitcast<i32>(t618);
    // 906: add r1.w, r1.w, r1.w
    let t619 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t619);
    // 907: div r1.w, r4.z, r1.w
    let t620 = bitcast<f32>(r4i.z) / bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t620);
    // 908: add_sat r1.w, r1.w, l(4.00000006e-01)
    let t621 = saturate(bitcast<f32>(r1i.w) + 0.4);
    r1i.w = bitcast<i32>(t621);
    // 909: mul r1.w, r7.z, r1.w
    let t622 = bitcast<f32>(r7i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t622);
    // 910: mul r1.w, r14.x, r1.w
    let t623 = bitcast<f32>(r14i.x) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t623);
    // 911: mul r1.w, r8.y, r1.w
    let t624 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t624);
    // 912: mul r1.w, r9.w, r1.w
    let t625 = r9.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t625);
    // 913: mul r4.z, r0.z, r1.w
    let t626 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w);
    r4i.z = bitcast<i32>(t626);
    // 914: mad r8.xyz, r15.xyzx, r21.z, r4.x
    let t627 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r21.zzz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r8i.x = bitcast<i32>(t627.x);
    r8i.y = bitcast<i32>(t627.y);
    r8i.z = bitcast<i32>(t627.z);
    // 915: mad r15.xyz, r22.xyzx, r21.w, r4.y
    let t628 = r22.xyz * r21.www + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y));
    r15i.x = bitcast<i32>(t628.x);
    r15i.y = bitcast<i32>(t628.y);
    r15i.z = bitcast<i32>(t628.z);
    // 916: mul r8.xyz, r8.xyzx, r15.xyzx
    let t629 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r8i.x = bitcast<i32>(t629.x);
    r8i.y = bitcast<i32>(t629.y);
    r8i.z = bitcast<i32>(t629.z);
    // 917: mad r15.xyz, r16.xyzx, r6.w, r5.w
    let t630 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r6.www + r5.www;
    r15i.x = bitcast<i32>(t630.x);
    r15i.y = bitcast<i32>(t630.y);
    r15i.z = bitcast<i32>(t630.z);
    // 918: mul r8.xyz, r8.xyzx, r15.xyzx
    let t631 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r8i.x = bitcast<i32>(t631.x);
    r8i.y = bitcast<i32>(t631.y);
    r8i.z = bitcast<i32>(t631.z);
    // 919: mul r8.xyz, r24.xyzx, r8.xyzx
    let t632 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t632.x);
    r8i.y = bitcast<i32>(t632.y);
    r8i.z = bitcast<i32>(t632.z);
    // 920: mad r8.xyz, r8.xyzx, r9.xyzx, r23.xyzx
    let t633 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + r23.xyz;
    r8i.x = bitcast<i32>(t633.x);
    r8i.y = bitcast<i32>(t633.y);
    r8i.z = bitcast<i32>(t633.z);
    // 921: lt r4.x, l(5.00000000e-01), r4.z
    r4i.x = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r4i.z));
    // 922: mad r0.z, r1.w, r0.z, l(-5.00000000e-01)
    let t634 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z) + -0.5;
    r0i.z = bitcast<i32>(t634);
    // 923: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t635 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t635);
    // 924: add r9.xyz, -r20.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t636 = (-r20.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t636.x);
    r9.y = t636.y;
    r9.z = t636.z;
    // 925: mad r9.xyz, -r0.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t637 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t637.x);
    r9.y = t637.y;
    r9.z = t637.z;
    // 926: add r0.z, r4.z, r4.z
    let t638 = bitcast<f32>(r4i.z) + bitcast<f32>(r4i.z);
    r0i.z = bitcast<i32>(t638);
    // 927: mul r15.xyz, r20.xyzx, r0.z
    let t639 = r20.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r15i.x = bitcast<i32>(t639.x);
    r15i.y = bitcast<i32>(t639.y);
    r15i.z = bitcast<i32>(t639.z);
    // 928: movc_sat r4.xyz, r4.x, r9.xyzx, r15.xyzx
    let t640 = saturate(select(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z), (r4i.xxx != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t640.x);
    r4i.y = bitcast<i32>(t640.y);
    r4i.z = bitcast<i32>(t640.z);
    // 929: mad r4.xyz, r6.xyzx, r8.xyzx, r4.xyzx
    let t641 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t641.x);
    r4i.y = bitcast<i32>(t641.y);
    r4i.z = bitcast<i32>(t641.z);
    // 930: add r4.xyz, r4.xyzx, r12.yzwy
    let t642 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r4i.x = bitcast<i32>(t642.x);
    r4i.y = bitcast<i32>(t642.y);
    r4i.z = bitcast<i32>(t642.z);
    // 931: min r0.z, r13.x, l(1.00000000e+00)
    let t643 = min(bitcast<f32>(r13i.x), 1.0);
    r0i.z = bitcast<i32>(t643);
    // 932: max r0.z, r0.z, l(9.80000019e-01)
    let t644 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t644);
    // 933: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t645 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t645.x);
    r4i.y = bitcast<i32>(t645.y);
    r4i.z = bitcast<i32>(t645.z);
    // 934: min r4.xyz, r0.z, r4.xyzx
    let t646 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = bitcast<i32>(t646.x);
    r4i.y = bitcast<i32>(t646.y);
    r4i.z = bitcast<i32>(t646.z);
    // 935: mad r6.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r10.xyzx
    let t647 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r10.xyz;
    r6i.x = bitcast<i32>(t647.x);
    r6i.y = bitcast<i32>(t647.y);
    r6i.z = bitcast<i32>(t647.z);
    // 936: dp3 r0.z, r6.xyzx, r6.xyzx
    let t648 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r0i.z = bitcast<i32>(t648);
    // 937: max r0.z, r0.z, l(1.17549435e-38)
    let t649 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t649);
    // 938: rsq r0.z, r0.z
    let t650 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t650);
    // 939: mul r6.xyz, r0.z, r6.xyzx
    let t651 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t651.x);
    r6i.y = bitcast<i32>(t651.y);
    r6i.z = bitcast<i32>(t651.z);
    // 940: dp3 r0.z, -r6.xyzx, r1.xyzx
    let t652 = dot((-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t652);
    // 941: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t653 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t653);
    // 942: add r6.xyz, r1.w, -cb0[7].xyzx
    let t654 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-ac_light_color().xyz);
    r6i.x = bitcast<i32>(t654.x);
    r6i.y = bitcast<i32>(t654.y);
    r6i.z = bitcast<i32>(t654.z);
    // 943: mad_sat r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t655 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r6i.x = bitcast<i32>(t655.x);
    r6i.y = bitcast<i32>(t655.y);
    r6i.z = bitcast<i32>(t655.z);
    // 944: mad r3.xyz, r3.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t656 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r3i.x = bitcast<i32>(t656.x);
    r3i.y = bitcast<i32>(t656.y);
    r3i.z = bitcast<i32>(t656.z);
    // 945: dp3 r1.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t657 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t657);
    // 946: add r8.xyz, -r3.xyzx, r1.w
    let t658 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r8i.x = bitcast<i32>(t658.x);
    r8i.y = bitcast<i32>(t658.y);
    r8i.z = bitcast<i32>(t658.z);
    // 947: add_sat r3.xyz, r3.xyzx, -r8.xyzx
    let t659 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))));
    r3i.x = bitcast<i32>(t659.x);
    r3i.y = bitcast<i32>(t659.y);
    r3i.z = bitcast<i32>(t659.z);
    // 948: dp3 r1.w, v9.xyzx, r1.xyzx
    let t660 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t660);
    // 949: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t661 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t661);
    // 950: mul r0.z, r0.z, cb4[19].w
    let t662 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t662);
    // 951: mul r6.xyz, r6.xyzx, r0.z
    let t663 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r6i.x = bitcast<i32>(t663.x);
    r6i.y = bitcast<i32>(t663.y);
    r6i.z = bitcast<i32>(t663.z);
    // 952: mul r3.xyz, r3.xyzx, r6.xyzx
    let t664 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t664.x);
    r3i.y = bitcast<i32>(t664.y);
    r3i.z = bitcast<i32>(t664.z);
    // 953: max r0.z, r11.y, r1.w
    let t665 = max(r11.y, bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t665);
    // 954: add r0.z, r0.z, l(5.00000000e-01)
    let t666 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t666);
    // 955: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t667 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t667);
    // 956: mul r0.z, r0.z, r12.x
    let t668 = bitcast<f32>(r0i.z) * r12.x;
    r0i.z = bitcast<i32>(t668);
    // 957: mad r3.xyz, r3.xyzx, r0.z, r4.xyzx
    let t669 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t669.x);
    r3i.y = bitcast<i32>(t669.y);
    r3i.z = bitcast<i32>(t669.z);
    // 958: mad r0.z, cb4[19].x, l(8.00000012e-01), l(2.00000003e-01)
    let t670 = m.ext[19].x * 0.8 + 0.2;
    r0i.z = bitcast<i32>(t670);
    // 959: add r4.xyz, -r2.xyzx, cb4[16].xyzx
    let t671 = (-r2.xyz) + m.ext[16].xyz;
    r4i.x = bitcast<i32>(t671.x);
    r4i.y = bitcast<i32>(t671.y);
    r4i.z = bitcast<i32>(t671.z);
    // 960: mad r4.xyz, r0.z, r4.xyzx, r2.xyzx
    let t672 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r2.xyz;
    r4i.x = bitcast<i32>(t672.x);
    r4i.y = bitcast<i32>(t672.y);
    r4i.z = bitcast<i32>(t672.z);
    // 961: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t673 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t673.x);
    r4i.y = bitcast<i32>(t673.y);
    r4i.z = bitcast<i32>(t673.z);
    // 962: min r4.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t674 = min(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r4i.x = bitcast<i32>(t674.x);
    r4i.y = bitcast<i32>(t674.y);
    r4i.z = bitcast<i32>(t674.z);
    // 963: add r6.xyz, r3.xyzx, -r4.xyzx
    let t675 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r6i.x = bitcast<i32>(t675.x);
    r6i.y = bitcast<i32>(t675.y);
    r6i.z = bitcast<i32>(t675.z);
    // 964: mad r6.xyz, r4.w, r6.xyzx, r4.xyzx
    let t676 = r4.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t676.x);
    r6i.y = bitcast<i32>(t676.y);
    r6i.z = bitcast<i32>(t676.z);
    // 965: add r6.xyz, -r3.xyzx, r6.xyzx
    let t677 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t677.x);
    r6i.y = bitcast<i32>(t677.y);
    r6i.z = bitcast<i32>(t677.z);
    // 966: mad r3.xyz, cb4[19].y, r6.xyzx, r3.xyzx
    let t678 = m.ext[19].yyy * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t678.x);
    r3i.y = bitcast<i32>(t678.y);
    r3i.z = bitcast<i32>(t678.z);
    // 967: mad r4.xyz, r11.x, r4.xyzx, -r3.xyzx
    let t679 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r4i.x = bitcast<i32>(t679.x);
    r4i.y = bitcast<i32>(t679.y);
    r4i.z = bitcast<i32>(t679.z);
    // 968: mad r3.xyz, r11.x, r4.xyzx, r3.xyzx
    let t680 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t680.x);
    r3i.y = bitcast<i32>(t680.y);
    r3i.z = bitcast<i32>(t680.z);
    // 969: mul r0.z, r16.w, r16.w
    let t681 = r16.w * r16.w;
    r0i.z = bitcast<i32>(t681);
    // 970: mul r0.z, r0.z, r13.y
    let t682 = bitcast<f32>(r0i.z) * bitcast<f32>(r13i.y);
    r0i.z = bitcast<i32>(t682);
    // 971: mul r0.z, r0.z, cb4[21].y
    let t683 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t683);
    // 972: mad r1.xyz, cb0[6].xyzx, r7.x, r1.xyzx
    let t684 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t684.x);
    r1i.y = bitcast<i32>(t684.y);
    r1i.z = bitcast<i32>(t684.z);
    // 973: dp3 r1.w, r1.xyzx, r1.xyzx
    let t685 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t685);
    // 974: rsq r1.w, r1.w
    let t686 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t686);
    // 975: mul r1.xyz, r1.w, r1.xyzx
    let t687 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t687.x);
    r1i.y = bitcast<i32>(t687.y);
    r1i.z = bitcast<i32>(t687.z);
    // 976: dp3 r1.x, r1.xyzx, r5.xyzx
    let t688 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r1i.x = bitcast<i32>(t688);
    // 977: add r1.x, r1.x, l(1.00000000e+00)
    let t689 = bitcast<f32>(r1i.x) + 1.0;
    r1i.x = bitcast<i32>(t689);
    // 978: mul r1.x, r1.x, l(5.00000000e-01)
    let t690 = bitcast<f32>(r1i.x) * 0.5;
    r1i.x = bitcast<i32>(t690);
    // 979: mad r1.y, cb4[18].w, l(2.50000000e-01), l(7.50000000e-01)
    let t691 = m.ext[18].w * 0.25 + 0.75;
    r1i.y = bitcast<i32>(t691);
    // 980: mov_sat r4.xyz, cb0[7].xyzx
    let t692 = saturate(ac_light_color().xyz);
    r4i.x = bitcast<i32>(t692.x);
    r4i.y = bitcast<i32>(t692.y);
    r4i.z = bitcast<i32>(t692.z);
    // 981: mul r5.xyz, r0.z, r4.xyzx
    let t693 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t693.x);
    r5i.y = bitcast<i32>(t693.y);
    r5i.z = bitcast<i32>(t693.z);
    // 982: mul r5.xyz, r5.xyzx, cb4[21].y
    let t694 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * m.ext[21].yyy;
    r5i.x = bitcast<i32>(t694.x);
    r5i.y = bitcast<i32>(t694.y);
    r5i.z = bitcast<i32>(t694.z);
    // 983: mul r0.z, r11.z, l(5.12000000e+02)
    let t695 = r11.z * 512.0;
    r0i.z = bitcast<i32>(t695);
    // 984: log r1.x, |r1.x|
    let t696 = log2(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t696);
    // 985: mul r0.z, r0.z, r1.x
    let t697 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t697);
    // 986: exp r0.z, r0.z
    let t698 = exp2(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t698);
    // 987: mul r0.z, r0.z, cb4[21].y
    let t699 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t699);
    // 988: mul r0.z, r0.z, l(3.00000000e+00)
    let t700 = bitcast<f32>(r0i.z) * 3.0;
    r0i.z = bitcast<i32>(t700);
    // 989: mul r1.xzw, r4.xxyz, r0.z
    let t701 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t701.x);
    r1i.z = bitcast<i32>(t701.y);
    r1i.w = bitcast<i32>(t701.z);
    // 990: mul_sat r1.xzw, r7.w, r1.xxzw
    let t702 = saturate(r7.www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t702.x);
    r1i.z = bitcast<i32>(t702.y);
    r1i.w = bitcast<i32>(t702.z);
    // 991: mad_sat r1.xzw, r5.xxyz, r7.w, r1.xxzw
    let t703 = saturate(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r7.www + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t703.x);
    r1i.z = bitcast<i32>(t703.y);
    r1i.w = bitcast<i32>(t703.z);
    // 992: add r0.z, -r1.y, l(1.00000000e+00)
    let t704 = (-bitcast<f32>(r1i.y)) + 1.0;
    r0i.z = bitcast<i32>(t704);
    // 993: add r4.x, -r0.z, r8.w
    let t705 = (-bitcast<f32>(r0i.z)) + r8.w;
    r4i.x = bitcast<i32>(t705);
    // 994: mul r4.x, r4.x, cb4[18].w
    let t706 = bitcast<f32>(r4i.x) * m.ext[18].w;
    r4i.x = bitcast<i32>(t706);
    // 995: add r0.z, -r0.z, r1.y
    let t707 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t707);
    // 996: div r0.z, r4.x, r0.z
    let t708 = bitcast<f32>(r4i.x) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t708);
    // 997: add r0.z, -r0.z, l(1.00000000e+00)
    let t709 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t709);
    // 998: mul r1.xyz, r0.z, r1.xzwx
    let t710 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t710.x);
    r1i.y = bitcast<i32>(t710.y);
    r1i.z = bitcast<i32>(t710.z);
    // 999: mad r1.xyz, r1.xyzx, r14.x, r3.xyzx
    let t711 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t711.x);
    r1i.y = bitcast<i32>(t711.y);
    r1i.z = bitcast<i32>(t711.z);
    // 1000: add r2.xyz, -r1.xyzx, r2.xyzx
    let t712 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r2.xyz;
    r2.x = t712.x;
    r2.y = t712.y;
    r2.z = t712.z;
    // 1001: mad o0.xyz, cb4[18].z, r2.xyzx, r1.xyzx
    let t713 = m.ext[18].zzz * r2.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t713.x;
    o0.y = t713.y;
    o0.z = t713.z;
    // 1002: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t714 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t714.x);
    r0i.z = bitcast<i32>(t714.y);
    // 1003: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1004: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t715 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t715);
    // 1005: movc r0.y, r1.x, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r1i.x != i32(0i)));
    // 1006: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t716 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t716.x);
    r0i.y = bitcast<i32>(t716.y);
    // 1007: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1008: frc r0.x, |r0.x|
    let t717 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t717);
    // 1009: movc r0.x, r0.z, r0.x, -r0.x
    let t718 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t718);
    // 1010: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1011: frc r0.y, |r0.y|
    let t719 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t719);
    // 1012: movc r0.y, r0.z, r0.y, -r0.y
    let t720 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t720);
    // 1013: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t721 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t721.x);
    r0i.y = bitcast<i32>(t721.y);
    // 1014: ftoi r0.xy, r0.xyxx
    let t722 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t722.x;
    r0i.y = t722.y;
    // 1015: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1016: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1017: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t723 = 0.0625 * ac_acs_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t723);
    // 1018: mul_sat r0.y, cb4[22].x, l(1.00001001e+00)
    let t724 = saturate(m.ext[22].x * 1.00001);
    r0i.y = bitcast<i32>(t724);
    // 1019: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1020: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 1021: sample_l_indexable(texture2d) r0.z, v5.xyxx, t4.xywz, s5, cb4[22].w
    let t725 = ac_sample_level(main_tex, 0u, v5.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t725);
    // 1022: add r0.w, -r0.w, l(1.00000000e+00)
    let t726 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t726);
    // 1023: mul r0.w, r0.w, cb4[23].z
    let t727 = bitcast<f32>(r0i.w) * m.ext[23].z;
    r0i.w = bitcast<i32>(t727);
    // 1024: sqrt r0.w, r0.w
    let t728 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t728);
    // 1025: add_sat r0.w, r0.w, cb4[19].z
    let t729 = saturate(bitcast<f32>(r0i.w) + m.ext[19].z);
    r0i.w = bitcast<i32>(t729);
    // 1026: mad r1.x, r14.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t730 = bitcast<f32>(r14i.z) * -0.06666667 + 1.0;
    r1i.x = bitcast<i32>(t730);
    // 1027: max r1.x, r1.x, l(0.00000000e+00)
    let t731 = max(bitcast<f32>(r1i.x), 0.0);
    r1i.x = bitcast<i32>(t731);
    // 1028: mul r0.w, r0.w, r1.x
    let t732 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t732);
    // 1029: mul r1.x, r0.w, l(1.00000005e-03)
    let t733 = bitcast<f32>(r0i.w) * 0.001;
    r1i.x = bitcast<i32>(t733);
    // 1030: mov r1.y, l(0)
    r1i.y = 0i;
    // 1031: add r5.xyzw, r1.xyyx, v5.xyxy
    let t734 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.x)) + v5.xyxy;
    r5i.x = bitcast<i32>(t734.x);
    r5i.y = bitcast<i32>(t734.y);
    r5i.z = bitcast<i32>(t734.z);
    r5.w = t734.w;
    // 1032: sample_b_indexable(texture2d) r2.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    r2.x = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    // 1033: sample_b_indexable(texture2d) r2.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    // 1034: max r2.x, r2.y, r2.x
    r2.x = max(r2.y, r2.x);
    // 1035: mad r2.yz, r0.w, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), v5.xxyx
    let t735 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.y = t735.x;
    r2.z = t735.y;
    // 1036: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, r2.yz, vec4<f32>(1.0), m.ext[22].w).w;
    // 1037: mov r1.zw, -r1.x
    let t736 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r1i.z = bitcast<i32>(t736.x);
    r1i.w = bitcast<i32>(t736.y);
    // 1038: add r5.xyzw, r1.xzwy, v5.xyxy
    let t737 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.y)) + v5.xyxy;
    r5i.x = bitcast<i32>(t737.x);
    r5i.y = bitcast<i32>(t737.y);
    r5i.z = bitcast<i32>(t737.z);
    r5.w = t737.w;
    // 1039: sample_b_indexable(texture2d) r1.z, r5.xyxx, t4.xywz, s5, cb4[22].w
    let t738 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.z = bitcast<i32>(t738);
    // 1040: max r1.z, r1.z, r2.y
    let t739 = max(bitcast<f32>(r1i.z), r2.y);
    r1i.z = bitcast<i32>(t739);
    // 1041: max r1.z, r1.z, r2.x
    let t740 = max(bitcast<f32>(r1i.z), r2.x);
    r1i.z = bitcast<i32>(t740);
    // 1042: sample_b_indexable(texture2d) r1.w, r5.zwzz, t4.xyzw, s5, cb4[22].w
    let t741 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t741);
    // 1043: mad r5.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v5.xyxy
    let t742 = vec4<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v5.xyxy;
    r5i.x = bitcast<i32>(t742.x);
    r5i.y = bitcast<i32>(t742.y);
    r5i.z = bitcast<i32>(t742.z);
    r5.w = t742.w;
    // 1044: sample_b_indexable(texture2d) r1.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    let t743 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.x = bitcast<i32>(t743);
    // 1045: max r1.x, r1.x, r1.w
    let t744 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t744);
    // 1046: sample_b_indexable(texture2d) r1.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    let t745 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.y = bitcast<i32>(t745);
    // 1047: mad r2.xy, -r0.w, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v5.xyxx
    let t746 = (-vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.x = t746.x;
    r2.y = t746.y;
    // 1048: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s5, cb4[22].w
    let t747 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t747);
    // 1049: max r1.y, r1.w, r1.y
    let t748 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t748);
    // 1050: max r1.x, r1.y, r1.x
    let t749 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t749);
    // 1051: max r1.x, r1.x, r1.z
    let t750 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t750);
    // 1052: max r1.x, r0.z, r1.x
    let t751 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t751);
    // 1053: add r1.x, r1.x, l(-3.00000012e-01)
    let t752 = bitcast<f32>(r1i.x) + -0.3;
    r1i.x = bitcast<i32>(t752);
    // 1054: mul_sat r1.x, r1.x, l(2.50000000e+00)
    let t753 = saturate(bitcast<f32>(r1i.x) * 2.5);
    r1i.x = bitcast<i32>(t753);
    // 1055: add r0.w, r0.w, r0.w
    let t754 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t754);
    // 1056: min r0.w, r0.w, l(1.00000000e+00)
    let t755 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t755);
    // 1057: add r1.x, -r0.z, r1.x
    let t756 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t756);
    // 1058: mad r0.z, r0.w, r1.x, r0.z
    let t757 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t757);
    // 1059: mad r0.z, -r2.w, r3.w, r0.z
    let t758 = (-bitcast<f32>(r2i.w)) * r3.w + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t758);
    // 1060: mad r0.z, cb4[19].y, r0.z, r4.w
    let t759 = m.ext[19].y * bitcast<f32>(r0i.z) + r4.w;
    r0i.z = bitcast<i32>(t759);
    // 1061: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t760 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t760);
    // 1062: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1063: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 1064: add r0.x, -r0.z, r0.x
    let t761 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t761);
    // 1065: mad r0.x, cb4[20].x, r0.x, r0.z
    let t762 = m.ext[20].x * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t762);
    // 1066: min r0.x, r0.x, r0.z
    let t763 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t763);
    // 1067: mul r0.x, r0.x, cb4[20].y
    let t764 = bitcast<f32>(r0i.x) * m.ext[20].y;
    r0i.x = bitcast<i32>(t764);
    // 1068: min r0.x, r0.x, r0.y
    let t765 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t765);
    // 1069: max r0.y, cb4[20].w, l(1.09999999e-02)
    let t766 = max(m.ext[20].w, 0.011);
    r0i.y = bitcast<i32>(t766);
    // 1070: min r0.y, r0.y, l(1.00000000e+00)
    let t767 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t767);
    // 1071: add r0.z, r0.x, l(-8.99999961e-03)
    let t768 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t768);
    // 1072: round_pi r0.z, r0.z
    let t769 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t769);
    // 1073: min r0.x, r0.z, r0.x
    let t770 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t770);
    // 1074: add r0.y, -r0.y, r0.x
    let t771 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t771);
    // 1075: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1076: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1077: mov o0.w, r0.x
    let t772 = bitcast<f32>(r0i.x);
    o0.w = t772;
    // 1078: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs(i, front, ac_main_shadow(i));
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
const ac_acs_line_icb = array<vec4<f32>, 16>(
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
fn ac_acs_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t176 = 0.0625 * ac_acs_line_icb[r1i.w + 0].x;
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
const ac_acs_cut_icb = array<vec4<f32>, 16>(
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
fn ac_acs_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t68 = 0.0625 * ac_acs_cut_icb[r0i.z + 0].x;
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
    _ = ac_acs_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_line(i, false, ac_main_shadow(i));
}
