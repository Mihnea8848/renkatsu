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
    let t13 = sin(bitcast<f32>(r0i.w));
    r3i.x = bitcast<i32>(t13);
    let t14 = cos(bitcast<f32>(r0i.w));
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
    r5i.x = (-r3i.x);
    // 96: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 97: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 98: dp2 r3.x, r2.xyxx, r5.yzyy
    let t19 = dot(r2.xy, vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t19);
    // 99: dp2 r3.y, r2.xyxx, r5.xyxx
    let t20 = dot(r2.xy, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t20);
    // 100: add r2.xy, r3.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t21 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r2.x = t21.x;
    r2.y = t21.y;
    // 101: mov_sat r2.zw, r2.xxxy
    let t22 = saturate(r2.xy);
    r2.z = t22.x;
    r2i.w = bitcast<i32>(t22.y);
    // 102: frc r2.zw, r2.zzzw
    let t23 = fract(vec2<f32>(r2.z, bitcast<f32>(r2i.w)));
    r2.z = t23.x;
    r2i.w = bitcast<i32>(t23.y);
    // 103: add r2.zw, -r2.xxxy, r2.zzzw
    let t24 = (-r2.xy) + vec2<f32>(r2.z, bitcast<f32>(r2i.w));
    r2.z = t24.x;
    r2i.w = bitcast<i32>(t24.y);
    // 104: mad r2.xy, cb4[26].z, r2.zwzz, r2.xyxx
    let t25 = m.color3.zz * vec2<f32>(r2.z, bitcast<f32>(r2i.w)) + r2.xy;
    r2.x = t25.x;
    r2.y = t25.y;
    // 105: round_pi r2.zw, r2.xxxy
    let t26 = ceil(r2.xy);
    r2.z = t26.x;
    r2i.w = bitcast<i32>(t26.y);
    // 106: min r0.w, r2.w, r2.z
    let t27 = min(bitcast<f32>(r2i.w), r2.z);
    r0i.w = bitcast<i32>(t27);
    // 107: add r0.w, r0.w, l(-1.00000000e+00)
    let t28 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t28);
    // 108: mad r0.w, cb4[26].z, r0.w, l(1.00000000e+00)
    let t29 = m.color3.z * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t29);
    // 109: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t0.xyzw, s1
    let t30 = ac_sample(over5_tex, 9u, r2.xy, vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r2.x = t30.x;
    r2.y = t30.y;
    r2.z = t30.z;
    r2i.w = bitcast<i32>(t30.w);
    // 110: mad r3.xy, v5.xyxx, cb4[8].xyxx, cb4[8].zwzz
    let t31 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r3i.x = bitcast<i32>(t31.x);
    r3i.y = bitcast<i32>(t31.y);
    // 111: sample_indexable(texture2d) r3.xyzw, r3.xyxx, t1.xyzw, s2
    let t32 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r3i.x = bitcast<i32>(t32.x);
    r3i.y = bitcast<i32>(t32.y);
    r3i.z = bitcast<i32>(t32.z);
    r3.w = t32.w;
    // 112: mul r0.w, r0.w, r2.w
    let t33 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t33);
    // 113: lt r1.w, r3.w, l(5.00000000e-01)
    r1i.w = select(i32(0i), i32(-1i), r3.w < 0.5);
    // 114: movc r1.w, r1.w, l(0), l(1.00000000e+00)
    r1i.w = select(bitcast<i32>(1.0), 0i, (r1i.w != i32(0i)));
    // 115: mul r0.w, r0.w, r1.w
    let t34 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t34);
    // 116: mul r2.w, r0.w, cb4[12].w
    let t35 = bitcast<f32>(r0i.w) * m.ext[12].w;
    r2i.w = bitcast<i32>(t35);
    // 117: mad r4.xyz, cb4[12].xyzx, r2.xyzx, -cb4[13].xyzx
    let t36 = m.ext[12].xyz * r2.xyz + (-m.ext[13].xyz);
    r4i.x = bitcast<i32>(t36.x);
    r4i.y = bitcast<i32>(t36.y);
    r4i.z = bitcast<i32>(t36.z);
    // 118: mad r4.xyz, r2.w, r4.xyzx, cb4[13].xyzx
    let t37 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + m.ext[13].xyz;
    r4i.x = bitcast<i32>(t37.x);
    r4i.y = bitcast<i32>(t37.y);
    r4i.z = bitcast<i32>(t37.z);
    // 119: ge r2.w, r2.y, r2.z
    r2i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 120: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 121: add r5.xy, -r2.zyzz, r2.yzyy
    let t38 = (-r2.zy) + r2.yz;
    r5i.x = bitcast<i32>(t38.x);
    r5i.y = bitcast<i32>(t38.y);
    // 122: mad r5.xy, r2.w, r5.xyxx, r2.zyzz
    let t39 = vec2<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + r2.zy;
    r5i.x = bitcast<i32>(t39.x);
    r5i.y = bitcast<i32>(t39.y);
    // 123: ge r2.w, r2.x, r5.x
    r2i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r5i.x));
    // 124: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 125: mov r5.z, r2.x
    r5i.z = bitcast<i32>(r2.x);
    // 126: add r6.xyz, -r5.xyzx, r5.zyxz
    let t40 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r6i.x = bitcast<i32>(t40.x);
    r6i.y = bitcast<i32>(t40.y);
    r6i.z = bitcast<i32>(t40.z);
    // 127: mad r5.xyz, r2.w, r6.xyzx, r5.xyzx
    let t41 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t41.x);
    r5i.y = bitcast<i32>(t41.y);
    r5i.z = bitcast<i32>(t41.z);
    // 128: min r2.w, r5.y, r5.z
    let t42 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r2i.w = bitcast<i32>(t42);
    // 129: add r2.w, -r2.w, r5.x
    let t43 = (-bitcast<f32>(r2i.w)) + bitcast<f32>(r5i.x);
    r2i.w = bitcast<i32>(t43);
    // 130: add r3.w, r5.x, l(1.00000001e-10)
    r3.w = bitcast<f32>(r5i.x) + 1.0e-10;
    // 131: div r2.w, r2.w, r3.w
    let t44 = bitcast<f32>(r2i.w) / r3.w;
    r2i.w = bitcast<i32>(t44);
    // 132: mad_sat r2.w, r2.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t45 = saturate(bitcast<f32>(r2i.w) * 10.0 + -0.05);
    r2i.w = bitcast<i32>(t45);
    // 133: mul r2.w, r2.w, cb4[12].w
    let t46 = bitcast<f32>(r2i.w) * m.ext[12].w;
    r2i.w = bitcast<i32>(t46);
    // 134: mul r0.w, r0.w, r2.w
    let t47 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.w);
    r0i.w = bitcast<i32>(t47);
    // 135: add r2.xyz, r2.xyzx, -r4.xyzx
    let t48 = r2.xyz + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2.x = t48.x;
    r2.y = t48.y;
    r2.z = t48.z;
    // 136: mad r2.xyz, r0.w, r2.xyzx, r4.xyzx
    let t49 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r2.xyz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r2.x = t49.x;
    r2.y = t49.y;
    r2.z = t49.z;
    // 137: add r2.xyz, r2.xyzx, -cb4[14].xyzx
    let t50 = r2.xyz + (-m.ext[14].xyz);
    r2.x = t50.x;
    r2.y = t50.y;
    r2.z = t50.z;
    // 138: add r2.w, cb4[13].w, -cb4[14].w
    let t51 = m.ext[13].w + (-m.ext[14].w);
    r2i.w = bitcast<i32>(t51);
    // 139: mad r2.xyzw, r3.x, r2.xyzw, cb4[14].xyzw
    let t52 = vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)) + m.ext[14].xyzw;
    r2.x = t52.x;
    r2.y = t52.y;
    r2.z = t52.z;
    r2i.w = bitcast<i32>(t52.w);
    // 140: mul r4.x, cb4[24].y, cb4[26].w
    let t53 = m.color1.y * m.color3.w;
    r4i.x = bitcast<i32>(t53);
    // 141: mul r4.y, cb4[24].w, cb4[27].x
    let t54 = m.color1.w * m.shadow.x;
    r4i.y = bitcast<i32>(t54);
    // 142: mad r3.xw, r4.xxxy, r0.z, cb4[25].y
    let t55 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r3i.x = bitcast<i32>(t55.x);
    r3.w = t55.y;
    // 143: add r0.w, cb4[27].w, l(-5.00000000e-01)
    let t56 = m.shadow.w + -0.5;
    r0i.w = bitcast<i32>(t56);
    // 144: mul r0.w, r0.w, l(6.28318548e+00)
    let t57 = bitcast<f32>(r0i.w) * 6.2831855;
    r0i.w = bitcast<i32>(t57);
    // 145: sincos r4.x, r5.x, r0.w
    let t58 = sin(bitcast<f32>(r0i.w));
    r4i.x = bitcast<i32>(t58);
    let t59 = cos(bitcast<f32>(r0i.w));
    r5i.x = bitcast<i32>(t59);
    // 146: add r4.yz, cb4[27].yyzy, cb4[27].yyzy
    let t60 = m.shadow.yz + m.shadow.yz;
    r4i.y = bitcast<i32>(t60.x);
    r4i.z = bitcast<i32>(t60.y);
    // 147: mad r4.yz, v5.xxyx, r3.xxwx, r4.yyzy
    let t61 = v5.xy * vec2<f32>(bitcast<f32>(r3i.x), r3.w) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.y = bitcast<i32>(t61.x);
    r4i.z = bitcast<i32>(t61.y);
    // 148: add r4.yz, r4.yyzy, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t62 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec2<f32>(-1.0, -1.0);
    r4i.y = bitcast<i32>(t62.x);
    r4i.z = bitcast<i32>(t62.y);
    // 149: mad r3.xw, r3.xxxw, l(-5.00000000e-01, 0.00000000e+00, 0.00000000e+00, -5.00000000e-01), r4.yyyz
    let t63 = vec2<f32>(bitcast<f32>(r3i.x), r3.w) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t63.x);
    r3.w = t63.y;
    // 150: mov r6.x, -r4.x
    r6i.x = (-r4i.x);
    // 151: mov r6.y, r5.x
    r6i.y = r5i.x;
    // 152: mov r6.z, r4.x
    r6i.z = r4i.x;
    // 153: dp2 r4.x, r3.xwxx, r6.yzyy
    let t64 = dot(vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec2<f32>(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r4i.x = bitcast<i32>(t64);
    // 154: dp2 r4.y, r3.xwxx, r6.xyxx
    let t65 = dot(vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)));
    r4i.y = bitcast<i32>(t65);
    // 155: add r3.xw, r4.xxxy, l(5.00000000e-01, 0.00000000e+00, 0.00000000e+00, 5.00000000e-01)
    let t66 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(0.5, 0.5);
    r3i.x = bitcast<i32>(t66.x);
    r3.w = t66.y;
    // 156: mov_sat r4.xy, r3.xwxx
    let t67 = saturate(vec2<f32>(bitcast<f32>(r3i.x), r3.w));
    r4i.x = bitcast<i32>(t67.x);
    r4i.y = bitcast<i32>(t67.y);
    // 157: frc r4.xy, r4.xyxx
    let t68 = fract(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r4i.x = bitcast<i32>(t68.x);
    r4i.y = bitcast<i32>(t68.y);
    // 158: add r4.xy, -r3.xwxx, r4.xyxx
    let t69 = (-vec2<f32>(bitcast<f32>(r3i.x), r3.w)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t69.x);
    r4i.y = bitcast<i32>(t69.y);
    // 159: mad r3.xw, cb4[28].x, r4.xxxy, r3.xxxw
    let t70 = m.over1.xx * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(bitcast<f32>(r3i.x), r3.w);
    r3i.x = bitcast<i32>(t70.x);
    r3.w = t70.y;
    // 160: round_pi r4.xy, r3.xwxx
    let t71 = ceil(vec2<f32>(bitcast<f32>(r3i.x), r3.w));
    r4i.x = bitcast<i32>(t71.x);
    r4i.y = bitcast<i32>(t71.y);
    // 161: min r0.w, r4.y, r4.x
    let t72 = min(bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r0i.w = bitcast<i32>(t72);
    // 162: add r0.w, r0.w, l(-1.00000000e+00)
    let t73 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t73);
    // 163: mad r0.w, cb4[28].x, r0.w, l(1.00000000e+00)
    let t74 = m.over1.x * bitcast<f32>(r0i.w) + 1.0;
    r0i.w = bitcast<i32>(t74);
    // 164: sample_indexable(texture2d) r4.xyzw, r3.xwxx, t2.xyzw, s3
    let t75 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r3i.x), r3.w), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r4i.x = bitcast<i32>(t75.x);
    r4i.y = bitcast<i32>(t75.y);
    r4i.z = bitcast<i32>(t75.z);
    r4.w = t75.w;
    // 165: mul r0.w, r0.w, r4.w
    let t76 = bitcast<f32>(r0i.w) * r4.w;
    r0i.w = bitcast<i32>(t76);
    // 166: mul r0.w, r1.w, r0.w
    let t77 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t77);
    // 167: mul r3.x, r0.w, cb4[6].w
    let t78 = bitcast<f32>(r0i.w) * m.ext[6].w;
    r3i.x = bitcast<i32>(t78);
    // 168: mad r5.xyz, cb4[6].xyzx, r4.xyzx, -cb4[7].xyzx
    let t79 = m.ext[6].xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-m.ext[7].xyz);
    r5i.x = bitcast<i32>(t79.x);
    r5i.y = bitcast<i32>(t79.y);
    r5i.z = bitcast<i32>(t79.z);
    // 169: mad r5.xyz, r3.x, r5.xyzx, cb4[7].xyzx
    let t80 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + m.ext[7].xyz;
    r5i.x = bitcast<i32>(t80.x);
    r5i.y = bitcast<i32>(t80.y);
    r5i.z = bitcast<i32>(t80.z);
    // 170: ge r3.x, r4.y, r4.z
    r3i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= bitcast<f32>(r4i.z));
    // 171: and r3.x, r3.x, l(1065353216)
    r3i.x = r3i.x & 1065353216i;
    // 172: add r6.xy, -r4.zyzz, r4.yzyy
    let t81 = (-vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y))) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t81.x);
    r6i.y = bitcast<i32>(t81.y);
    // 173: mad r6.xy, r3.x, r6.xyxx, r4.zyzz
    let t82 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec2<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y)) + vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y));
    r6i.x = bitcast<i32>(t82.x);
    r6i.y = bitcast<i32>(t82.y);
    // 174: ge r3.x, r4.x, r6.x
    r3i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r6i.x));
    // 175: and r3.x, r3.x, l(1065353216)
    r3i.x = r3i.x & 1065353216i;
    // 176: mov r6.z, r4.x
    r6i.z = r4i.x;
    // 177: add r7.xyz, -r6.xyzx, r6.zyxz
    let t83 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.y), bitcast<f32>(r6i.x));
    r7i.x = bitcast<i32>(t83.x);
    r7i.y = bitcast<i32>(t83.y);
    r7i.z = bitcast<i32>(t83.z);
    // 178: mad r6.xyz, r3.x, r7.xyzx, r6.xyzx
    let t84 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t84.x);
    r6i.y = bitcast<i32>(t84.y);
    r6i.z = bitcast<i32>(t84.z);
    // 179: min r3.x, r6.y, r6.z
    let t85 = min(bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t85);
    // 180: add r3.x, -r3.x, r6.x
    let t86 = (-bitcast<f32>(r3i.x)) + bitcast<f32>(r6i.x);
    r3i.x = bitcast<i32>(t86);
    // 181: add r3.w, r6.x, l(1.00000001e-10)
    r3.w = bitcast<f32>(r6i.x) + 1.0e-10;
    // 182: div r3.x, r3.x, r3.w
    let t87 = bitcast<f32>(r3i.x) / r3.w;
    r3i.x = bitcast<i32>(t87);
    // 183: mad_sat r3.x, r3.x, l(1.00000000e+01), l(-5.00000007e-02)
    let t88 = saturate(bitcast<f32>(r3i.x) * 10.0 + -0.05);
    r3i.x = bitcast<i32>(t88);
    // 184: mul r3.x, r3.x, cb4[6].w
    let t89 = bitcast<f32>(r3i.x) * m.ext[6].w;
    r3i.x = bitcast<i32>(t89);
    // 185: mul r0.w, r0.w, r3.x
    let t90 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t90);
    // 186: add r4.xyz, r4.xyzx, -r5.xyzx
    let t91 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.x = bitcast<i32>(t91.x);
    r4i.y = bitcast<i32>(t91.y);
    r4i.z = bitcast<i32>(t91.z);
    // 187: mad r4.xyz, r0.w, r4.xyzx, r5.xyzx
    let t92 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t92.x);
    r4i.y = bitcast<i32>(t92.y);
    r4i.z = bitcast<i32>(t92.z);
    // 188: add r4.xyz, -r2.xyzx, r4.xyzx
    let t93 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t93.x);
    r4i.y = bitcast<i32>(t93.y);
    r4i.z = bitcast<i32>(t93.z);
    // 189: add r4.w, -r2.w, cb4[7].w
    r4.w = (-bitcast<f32>(r2i.w)) + m.ext[7].w;
    // 190: mad r2.xyzw, r3.y, r4.xyzw, r2.xyzw
    let t94 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w));
    r2.x = t94.x;
    r2.y = t94.y;
    r2.z = t94.z;
    r2i.w = bitcast<i32>(t94.w);
    // 191: mul r3.xy, cb4[24].ywyy, cb4[28].yzyy
    let t95 = m.color1.yw * m.over1.yz;
    r3i.x = bitcast<i32>(t95.x);
    r3i.y = bitcast<i32>(t95.y);
    // 192: mad r0.zw, r3.xxxy, r0.z, cb4[25].y
    let t96 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + m.color2.yy;
    r0i.z = bitcast<i32>(t96.x);
    r0i.w = bitcast<i32>(t96.y);
    // 193: add r3.x, cb4[22].z, l(-5.00000000e-01)
    let t97 = m.ext[22].z + -0.5;
    r3i.x = bitcast<i32>(t97);
    // 194: mul r3.x, r3.x, l(6.28318548e+00)
    let t98 = bitcast<f32>(r3i.x) * 6.2831855;
    r3i.x = bitcast<i32>(t98);
    // 195: sincos r3.x, r4.x, r3.x
    let t99 = sin(bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t99);
    let t100 = cos(bitcast<f32>(r3i.x));
    r4i.x = bitcast<i32>(t100);
    // 196: mov r5.x, cb4[28].w
    r5i.x = bitcast<i32>(m.over1.w);
    // 197: mov r5.y, cb4[29].x
    r5i.y = bitcast<i32>(m.over2.x);
    // 198: add r3.yw, r5.xxxy, r5.xxxy
    let t101 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r3i.y = bitcast<i32>(t101.x);
    r3.w = t101.y;
    // 199: mad r3.yw, v5.xxxy, r0.zzzw, r3.yyyw
    let t102 = v5.xy * vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r3i.y), r3.w);
    r3i.y = bitcast<i32>(t102.x);
    r3.w = t102.y;
    // 200: add r3.yw, r3.yyyw, l(0.00000000e+00, -1.00000000e+00, 0.00000000e+00, -1.00000000e+00)
    let t103 = vec2<f32>(bitcast<f32>(r3i.y), r3.w) + vec2<f32>(-1.0, -1.0);
    r3i.y = bitcast<i32>(t103.x);
    r3.w = t103.y;
    // 201: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, -5.00000000e-01, -5.00000000e-01), r3.yyyw
    let t104 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r3i.y), r3.w);
    r0i.z = bitcast<i32>(t104.x);
    r0i.w = bitcast<i32>(t104.y);
    // 202: mov r5.x, -r3.x
    r5i.x = (-r3i.x);
    // 203: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 204: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 205: dp2 r3.x, r0.zwzz, r5.yzyy
    let t105 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t105);
    // 206: dp2 r3.y, r0.zwzz, r5.xyxx
    let t106 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t106);
    // 207: add r0.zw, r3.xxxy, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t107 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t107.x);
    r0i.w = bitcast<i32>(t107.y);
    // 208: mov_sat r3.xy, r0.zwzz
    let t108 = saturate(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.x = bitcast<i32>(t108.x);
    r3i.y = bitcast<i32>(t108.y);
    // 209: frc r3.xy, r3.xyxx
    let t109 = fract(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r3i.x = bitcast<i32>(t109.x);
    r3i.y = bitcast<i32>(t109.y);
    // 210: add r3.xy, -r0.zwzz, r3.xyxx
    let t110 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y));
    r3i.x = bitcast<i32>(t110.x);
    r3i.y = bitcast<i32>(t110.y);
    // 211: mad r0.zw, cb4[29].z, r3.xxxy, r0.zzzw
    let t111 = m.over2.zz * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t111.x);
    r0i.w = bitcast<i32>(t111.y);
    // 212: round_pi r3.xy, r0.zwzz
    let t112 = ceil(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.x = bitcast<i32>(t112.x);
    r3i.y = bitcast<i32>(t112.y);
    // 213: min r3.x, r3.y, r3.x
    let t113 = min(bitcast<f32>(r3i.y), bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t113);
    // 214: add r3.x, r3.x, l(-1.00000000e+00)
    let t114 = bitcast<f32>(r3i.x) + -1.0;
    r3i.x = bitcast<i32>(t114);
    // 215: mad r3.x, cb4[29].z, r3.x, l(1.00000000e+00)
    let t115 = m.over2.z * bitcast<f32>(r3i.x) + 1.0;
    r3i.x = bitcast<i32>(t115);
    // 216: sample_indexable(texture2d) r4.xyzw, r0.zwzz, t3.xyzw, s4
    let t116 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r4i.x = bitcast<i32>(t116.x);
    r4i.y = bitcast<i32>(t116.y);
    r4i.z = bitcast<i32>(t116.z);
    r4.w = t116.w;
    // 217: mul r0.z, r3.x, r4.w
    let t117 = bitcast<f32>(r3i.x) * r4.w;
    r0i.z = bitcast<i32>(t117);
    // 218: mul r0.z, r1.w, r0.z
    let t118 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t118);
    // 219: mul r0.w, r0.z, cb4[4].w
    let t119 = bitcast<f32>(r0i.z) * m.ext[4].w;
    r0i.w = bitcast<i32>(t119);
    // 220: mad r3.xyw, cb4[4].xyxz, r4.xyxz, -cb4[5].xyxz
    let t120 = m.ext[4].xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-m.ext[5].xyz);
    r3i.x = bitcast<i32>(t120.x);
    r3i.y = bitcast<i32>(t120.y);
    r3.w = t120.z;
    // 221: mad r3.xyw, r0.w, r3.xyxw, cb4[5].xyxz
    let t121 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w) + m.ext[5].xyz;
    r3i.x = bitcast<i32>(t121.x);
    r3i.y = bitcast<i32>(t121.y);
    r3.w = t121.z;
    // 222: ge r0.w, r4.y, r4.z
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= bitcast<f32>(r4i.z));
    // 223: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 224: add r5.xy, -r4.zyzz, r4.yzyy
    let t122 = (-vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y))) + vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t122.x);
    r5i.y = bitcast<i32>(t122.y);
    // 225: mad r5.xy, r0.w, r5.xyxx, r4.zyzz
    let t123 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y));
    r5i.x = bitcast<i32>(t123.x);
    r5i.y = bitcast<i32>(t123.y);
    // 226: ge r0.w, r4.x, r5.x
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.x) >= bitcast<f32>(r5i.x));
    // 227: and r0.w, r0.w, l(1065353216)
    r0i.w = r0i.w & 1065353216i;
    // 228: mov r5.z, r4.x
    r5i.z = r4i.x;
    // 229: add r6.xyz, -r5.xyzx, r5.zyxz
    let t124 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r6i.x = bitcast<i32>(t124.x);
    r6i.y = bitcast<i32>(t124.y);
    r6i.z = bitcast<i32>(t124.z);
    // 230: mad r5.xyz, r0.w, r6.xyzx, r5.xyzx
    let t125 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t125.x);
    r5i.y = bitcast<i32>(t125.y);
    r5i.z = bitcast<i32>(t125.z);
    // 231: min r0.w, r5.y, r5.z
    let t126 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r0i.w = bitcast<i32>(t126);
    // 232: add r0.w, -r0.w, r5.x
    let t127 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r5i.x);
    r0i.w = bitcast<i32>(t127);
    // 233: add r1.w, r5.x, l(1.00000001e-10)
    let t128 = bitcast<f32>(r5i.x) + 1.0e-10;
    r1i.w = bitcast<i32>(t128);
    // 234: div r0.w, r0.w, r1.w
    let t129 = bitcast<f32>(r0i.w) / bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t129);
    // 235: mad_sat r0.w, r0.w, l(1.00000000e+01), l(-5.00000007e-02)
    let t130 = saturate(bitcast<f32>(r0i.w) * 10.0 + -0.05);
    r0i.w = bitcast<i32>(t130);
    // 236: mul r0.w, r0.w, cb4[4].w
    let t131 = bitcast<f32>(r0i.w) * m.ext[4].w;
    r0i.w = bitcast<i32>(t131);
    // 237: mul r0.z, r0.z, r0.w
    let t132 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t132);
    // 238: add r4.xyz, -r3.xywx, r4.xyzx
    let t133 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t133.x);
    r4i.y = bitcast<i32>(t133.y);
    r4i.z = bitcast<i32>(t133.z);
    // 239: mad r3.xyw, r0.z, r4.xyxz, r3.xyxw
    let t134 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w);
    r3i.x = bitcast<i32>(t134.x);
    r3i.y = bitcast<i32>(t134.y);
    r3.w = t134.z;
    // 240: add r4.xyz, -r2.xyzx, r3.xywx
    let t135 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.w);
    r4i.x = bitcast<i32>(t135.x);
    r4i.y = bitcast<i32>(t135.y);
    r4i.z = bitcast<i32>(t135.z);
    // 241: add r4.w, -r2.w, cb4[5].w
    r4.w = (-bitcast<f32>(r2i.w)) + m.ext[5].w;
    // 242: mad r2.xyzw, r3.z, r4.xyzw, r2.xyzw
    let t136 = vec4<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z), bitcast<f32>(r3i.z)) * vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w));
    r2.x = t136.x;
    r2.y = t136.y;
    r2.z = t136.z;
    r2i.w = bitcast<i32>(t136.w);
    // 243: mad r0.zw, v5.xxxy, cb4[1].xxxy, cb4[1].zzzw
    let t137 = v5.xy * m.ext[1].xy + m.ext[1].zw;
    r0i.z = bitcast<i32>(t137.x);
    r0i.w = bitcast<i32>(t137.y);
    // 244: sample_b_indexable(texture2d) r3.xyzw, r0.zwzz, t4.xyzw, s5, cb4[22].w
    let t138 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[22].w).xyzw;
    r3i.x = bitcast<i32>(t138.x);
    r3i.y = bitcast<i32>(t138.y);
    r3i.z = bitcast<i32>(t138.z);
    r3.w = t138.w;
    // 245: mul r4.xyzw, r2.xyzw, r3.xyzw
    let t139 = vec4<f32>(r2.x, r2.y, r2.z, bitcast<f32>(r2i.w)) * vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r4i.x = bitcast<i32>(t139.x);
    r4i.y = bitcast<i32>(t139.y);
    r4i.z = bitcast<i32>(t139.z);
    r4.w = t139.w;
    // 246: mad r0.zw, v5.xxxy, cb4[11].xxxy, cb4[11].zzzw
    let t140 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r0i.z = bitcast<i32>(t140.x);
    r0i.w = bitcast<i32>(t140.y);
    // 247: sample_indexable(texture2d) r2.xyz, r0.zwzz, t5.xywz, s7
    let t141 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.5, 0.5, 1.0, 0.5)).xyw;
    r2.x = t141.x;
    r2.y = t141.y;
    r2.z = t141.z;
    // 248: mul r2.x, r2.x, r2.z
    r2.x = r2.x * r2.z;
    // 249: mad r0.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t142 = r2.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r0i.z = bitcast<i32>(t142.x);
    r0i.w = bitcast<i32>(t142.y);
    // 250: dp2 r1.w, r0.zwzz, r0.zwzz
    let t143 = dot(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1i.w = bitcast<i32>(t143);
    // 251: min r1.w, r1.w, l(1.00000000e+00)
    let t144 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t144);
    // 252: add r1.w, -r1.w, l(1.00000000e+00)
    let t145 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t145);
    // 253: sqrt r1.w, r1.w
    let t146 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t146);
    // 254: max r1.w, r1.w, l(1.00000002e-16)
    let t147 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t147);
    // 255: mul r2.xy, r0.zwzz, cb4[29].w
    let t148 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * m.over2.ww;
    r2.x = t148.x;
    r2.y = t148.y;
    // 256: mov_sat r0.z, cb4[29].w
    let t149 = saturate(m.over2.w);
    r0i.z = bitcast<i32>(t149);
    // 257: add r0.w, r1.w, l(-1.00000000e+00)
    let t150 = bitcast<f32>(r1i.w) + -1.0;
    r0i.w = bitcast<i32>(t150);
    // 258: mad r2.z, r0.z, r0.w, l(1.00000000e+00)
    r2.z = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w) + 1.0;
    // 259: mov r3.x, v6.x
    r3i.x = bitcast<i32>(v6.x);
    // 260: mov r3.y, v8.x
    r3i.y = bitcast<i32>(v8.x);
    // 261: mov r3.z, v7.x
    r3i.z = bitcast<i32>(v7.x);
    // 262: dp3 r3.x, r3.xyzx, r2.xyzx
    let t151 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), r2.xyz);
    r3i.x = bitcast<i32>(t151);
    // 263: mov r5.x, v6.y
    r5i.x = bitcast<i32>(v6.y);
    // 264: mov r5.y, v8.y
    r5i.y = bitcast<i32>(v8.y);
    // 265: mov r5.z, v7.y
    r5i.z = bitcast<i32>(v7.y);
    // 266: dp3 r3.y, r5.xyzx, r2.xyzx
    let t152 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r2.xyz);
    r3i.y = bitcast<i32>(t152);
    // 267: mov r5.x, v6.z
    r5i.x = bitcast<i32>(v6.z);
    // 268: mov r5.y, v8.z
    r5i.y = bitcast<i32>(v8.z);
    // 269: mov r5.z, v7.z
    r5i.z = bitcast<i32>(v7.z);
    // 270: dp3 r3.z, r5.xyzx, r2.xyzx
    let t153 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r2.xyz);
    r3i.z = bitcast<i32>(t153);
    // 271: dp3 r0.z, r3.xyzx, r3.xyzx
    let t154 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.z = bitcast<i32>(t154);
    // 272: rsq r0.z, r0.z
    let t155 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t155);
    // 273: mul r5.xyz, r0.z, r3.xyzx
    let t156 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r5i.x = bitcast<i32>(t156.x);
    r5i.y = bitcast<i32>(t156.y);
    r5i.z = bitcast<i32>(t156.z);
    // 274: mul r0.zw, r5.y, cb0[65].xxxy
    let t157 = vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * ac_view_col(1).xy;
    r0i.z = bitcast<i32>(t157.x);
    r0i.w = bitcast<i32>(t157.y);
    // 275: mad r0.zw, cb0[64].xxxy, r5.x, r0.zzzw
    let t158 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t158.x);
    r0i.w = bitcast<i32>(t158.y);
    // 276: mad r0.zw, cb0[66].xxxy, r5.z, r0.zzzw
    let t159 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t159.x);
    r0i.w = bitcast<i32>(t159.y);
    // 277: mad r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t160 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r0i.z = bitcast<i32>(t160.x);
    r0i.w = bitcast<i32>(t160.y);
    // 278: sample_indexable(texture2d) r6.xyzw, r0.zwzz, t6.xyzw, s9
    let t161 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r6i.x = bitcast<i32>(t161.x);
    r6i.y = bitcast<i32>(t161.y);
    r6i.z = bitcast<i32>(t161.z);
    r6.w = t161.w;
    // 279: mul r2.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t162 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(0.95, 0.95, 0.95);
    r2.x = t162.x;
    r2.y = t162.y;
    r2.z = t162.z;
    // 280: sample_indexable(texture2d) r3.xyz, v5.xyxx, t7.xyzw, s10
    let t163 = ac_sample(over4_tex, 8u, v5.xy, vec4<f32>(1.0)).xyz;
    r3i.x = bitcast<i32>(t163.x);
    r3i.y = bitcast<i32>(t163.y);
    r3i.z = bitcast<i32>(t163.z);
    // 281: mul r1.w, r3.x, cb4[20].z
    let t164 = bitcast<f32>(r3i.x) * m.ext[20].z;
    r1i.w = bitcast<i32>(t164);
    // 282: mul_sat r1.w, r6.w, r1.w
    let t165 = saturate(r6.w * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t165);
    // 283: lt r7.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r6.xyzx
    let t166 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r7i.x = t166.x;
    r7i.y = t166.y;
    r7i.z = t166.z;
    // 284: mad r8.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t167 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r2.xyz;
    r8i.x = bitcast<i32>(t167.x);
    r8i.y = bitcast<i32>(t167.y);
    r8i.z = bitcast<i32>(t167.z);
    // 285: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t168 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t168.x);
    r8i.y = bitcast<i32>(t168.y);
    r8i.z = bitcast<i32>(t168.z);
    // 286: add r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t169 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r6i.x = bitcast<i32>(t169.x);
    r6i.y = bitcast<i32>(t169.y);
    r6i.z = bitcast<i32>(t169.z);
    // 287: mad r6.xyz, r6.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.xyzx
    let t170 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r2.xyz;
    r6i.x = bitcast<i32>(t170.x);
    r6i.y = bitcast<i32>(t170.y);
    r6i.z = bitcast<i32>(t170.z);
    // 288: movc r6.xyz, r7.xyzx, r8.xyzx, r6.xyzx
    let t171 = select(r6i.xyz, r8i.xyz, (r7i.xyz != vec3<i32>(0i)));
    r6i.x = t171.x;
    r6i.y = t171.y;
    r6i.z = t171.z;
    // 289: mad r6.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r6.xyzx
    let t172 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t172.x);
    r6i.y = bitcast<i32>(t172.y);
    r6i.z = bitcast<i32>(t172.z);
    // 290: mad_sat r6.xyz, r1.w, r6.xyzx, r2.xyzx
    let t173 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + r2.xyz);
    r6i.x = bitcast<i32>(t173.x);
    r6i.y = bitcast<i32>(t173.y);
    r6i.z = bitcast<i32>(t173.z);
    // 291: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t8.xyzw, s8
    let t174 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r7i.x = bitcast<i32>(t174.x);
    r7i.y = bitcast<i32>(t174.y);
    r7i.z = bitcast<i32>(t174.z);
    r7.w = t174.w;
    // 292: mul r3.xy, r3.yzyy, cb4[17].yzyy
    let t175 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * m.ext[17].yz;
    r3i.x = bitcast<i32>(t175.x);
    r3i.y = bitcast<i32>(t175.y);
    // 293: mul_sat r1.w, r7.w, r3.x
    let t176 = saturate(r7.w * bitcast<f32>(r3i.x));
    r1i.w = bitcast<i32>(t176);
    // 294: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t177 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r8i.x = t177.x;
    r8i.y = t177.y;
    r8i.z = t177.z;
    // 295: mad r9.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t178 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r9i.x = bitcast<i32>(t178.x);
    r9.y = t178.y;
    r9.z = t178.z;
    // 296: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t179 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t179.x);
    r9.y = t179.y;
    r9.z = t179.z;
    // 297: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t180 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t180.x);
    r7i.y = bitcast<i32>(t180.y);
    r7i.z = bitcast<i32>(t180.z);
    // 298: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t181 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t181.x);
    r7i.y = bitcast<i32>(t181.y);
    r7i.z = bitcast<i32>(t181.z);
    // 299: movc r7.xyz, r8.xyzx, r9.xyzx, r7.xyzx
    let t182 = select(r7i.xyz, vec3<i32>(r9i.x, bitcast<i32>(r9.y), bitcast<i32>(r9.z)), (r8i.xyz != vec3<i32>(0i)));
    r7i.x = t182.x;
    r7i.y = t182.y;
    r7i.z = t182.z;
    // 300: add r7.xyz, -r6.xyzx, r7.xyzx
    let t183 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z));
    r7i.x = bitcast<i32>(t183.x);
    r7i.y = bitcast<i32>(t183.y);
    r7i.z = bitcast<i32>(t183.z);
    // 301: mad_sat r6.xyz, r1.w, r7.xyzx, r6.xyzx
    let t184 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r6i.x = bitcast<i32>(t184.x);
    r6i.y = bitcast<i32>(t184.y);
    r6i.z = bitcast<i32>(t184.z);
    // 302: sample_indexable(texture2d) r7.xyzw, r0.zwzz, t9.xyzw, s6
    let t185 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r7i.x = bitcast<i32>(t185.x);
    r7i.y = bitcast<i32>(t185.y);
    r7i.z = bitcast<i32>(t185.z);
    r7.w = t185.w;
    // 303: mul_sat r0.z, r3.y, r7.w
    let t186 = saturate(bitcast<f32>(r3i.y) * r7.w);
    r0i.z = bitcast<i32>(t186);
    // 304: lt r3.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r7.xyzx
    let t187 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)));
    r3i.x = t187.x;
    r3i.y = t187.y;
    r3i.z = t187.z;
    // 305: mad r8.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t188 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r8i.x = bitcast<i32>(t188.x);
    r8i.y = bitcast<i32>(t188.y);
    r8i.z = bitcast<i32>(t188.z);
    // 306: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t189 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t189.x);
    r8i.y = bitcast<i32>(t189.y);
    r8i.z = bitcast<i32>(t189.z);
    // 307: add r7.xyz, r7.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t190 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7i.x = bitcast<i32>(t190.x);
    r7i.y = bitcast<i32>(t190.y);
    r7i.z = bitcast<i32>(t190.z);
    // 308: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r6.xyzx
    let t191 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.y), bitcast<f32>(r7i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r7i.x = bitcast<i32>(t191.x);
    r7i.y = bitcast<i32>(t191.y);
    r7i.z = bitcast<i32>(t191.z);
    // 309: movc r3.xyz, r3.xyzx, r8.xyzx, r7.xyzx
    let t192 = select(r7i.xyz, r8i.xyz, (r3i.xyz != vec3<i32>(0i)));
    r3i.x = t192.x;
    r3i.y = t192.y;
    r3i.z = t192.z;
    // 310: add r3.xyz, -r6.xyzx, r3.xyzx
    let t193 = (-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t193.x);
    r3i.y = bitcast<i32>(t193.y);
    r3i.z = bitcast<i32>(t193.z);
    // 311: mad_sat r3.xyz, r0.z, r3.xyzx, r6.xyzx
    let t194 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r3i.x = bitcast<i32>(t194.x);
    r3i.y = bitcast<i32>(t194.y);
    r3i.z = bitcast<i32>(t194.z);
    // 312: mad r3.xyz, -r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r3.xyzx
    let t195 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t195.x);
    r3i.y = bitcast<i32>(t195.y);
    r3i.z = bitcast<i32>(t195.z);
    // 313: mad r2.xyz, cb4[17].w, r3.xyzx, r2.xyzx
    let t196 = m.ext[17].www * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r2.xyz;
    r2.x = t196.x;
    r2.y = t196.y;
    r2.z = t196.z;
    // 314: mad r0.zw, v5.xxxy, cb4[15].xxxy, cb4[15].zzzw
    let t197 = v5.xy * m.ext[15].xy + m.ext[15].zw;
    r0i.z = bitcast<i32>(t197.x);
    r0i.w = bitcast<i32>(t197.y);
    // 315: sample_indexable(texture2d) r0.zw, r0.zwzz, t10.ywxz, s11
    let t198 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xz;
    r0i.z = bitcast<i32>(t198.x);
    r0i.w = bitcast<i32>(t198.y);
    // 316: mul r0.z, r0.z, cb4[2].w
    let t199 = bitcast<f32>(r0i.z) * m.ext[2].w;
    r0i.z = bitcast<i32>(t199);
    // 317: add r3.xyz, -r2.xyzx, cb4[2].xyzx
    let t200 = (-r2.xyz) + m.ext[2].xyz;
    r3i.x = bitcast<i32>(t200.x);
    r3i.y = bitcast<i32>(t200.y);
    r3i.z = bitcast<i32>(t200.z);
    // 318: mad r2.xyz, r0.z, r3.xyzx, r2.xyzx
    let t201 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + r2.xyz;
    r2.x = t201.x;
    r2.y = t201.y;
    r2.z = t201.z;
    // 319: dp3 r0.z, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t202 = dot(r2.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.z = bitcast<i32>(t202);
    // 320: add r3.xyz, -r2.xyzx, r0.z
    let t203 = (-r2.xyz) + vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3i.x = bitcast<i32>(t203.x);
    r3i.y = bitcast<i32>(t203.y);
    r3i.z = bitcast<i32>(t203.z);
    // 321: mad r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r2.xyzx
    let t204 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + r2.xyz;
    r3i.x = bitcast<i32>(t204.x);
    r3i.y = bitcast<i32>(t204.y);
    r3i.z = bitcast<i32>(t204.z);
    // 322: add r4.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t205 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r4i.x = bitcast<i32>(t205.x);
    r4i.y = bitcast<i32>(t205.y);
    r4i.z = bitcast<i32>(t205.z);
    // 323: dp3 r0.z, r4.xyzx, r4.xyzx
    let t206 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r0i.z = bitcast<i32>(t206);
    // 324: rsq r0.z, r0.z
    let t207 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t207);
    // 325: mul r4.xyz, r0.z, r4.xyzx
    let t208 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t208.x);
    r4i.y = bitcast<i32>(t208.y);
    r4i.z = bitcast<i32>(t208.z);
    // 326: dp3 r0.z, r4.xyzx, r5.xyzx
    let t209 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r0i.z = bitcast<i32>(t209);
    // 327: add r0.z, r0.z, l(1.00000000e+00)
    let t210 = bitcast<f32>(r0i.z) + 1.0;
    r0i.z = bitcast<i32>(t210);
    // 328: mad_sat r4.y, r0.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t211 = saturate(bitcast<f32>(r0i.z) * -0.5 + 1.0);
    r4i.y = bitcast<i32>(t211);
    // 329: mul r0.z, r4.y, l(5.00000000e-01)
    let t212 = bitcast<f32>(r4i.y) * 0.5;
    r0i.z = bitcast<i32>(t212);
    // 330: add r3.xyz, r3.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t213 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r3i.x = bitcast<i32>(t213.x);
    r3i.y = bitcast<i32>(t213.y);
    r3i.z = bitcast<i32>(t213.z);
    // 331: mad r3.xyz, r0.z, r3.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t214 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r3i.x = bitcast<i32>(t214.x);
    r3i.y = bitcast<i32>(t214.y);
    r3i.z = bitcast<i32>(t214.z);
    // 332: mul r3.xyz, r2.xyzx, r3.xyzx
    let t215 = r2.xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t215.x);
    r3i.y = bitcast<i32>(t215.y);
    r3i.z = bitcast<i32>(t215.z);
    // 333: mad r6.xyz, r3.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t216 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r6i.x = bitcast<i32>(t216.x);
    r6i.y = bitcast<i32>(t216.y);
    r6i.z = bitcast<i32>(t216.z);
    // 334: add r0.z, r6.y, r6.x
    let t217 = bitcast<f32>(r6i.y) + bitcast<f32>(r6i.x);
    r0i.z = bitcast<i32>(t217);
    // 335: add r0.z, r6.z, r0.z
    let t218 = bitcast<f32>(r6i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t218);
    // 336: mad r7.xyz, r0.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t219 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r7i.x = bitcast<i32>(t219.x);
    r7i.y = bitcast<i32>(t219.y);
    r7i.z = bitcast<i32>(t219.z);
    // 337: mad r0.z, r7.x, l(7.50000000e-01), l(1.00000000e+00)
    let t220 = bitcast<f32>(r7i.x) * 0.75 + 1.0;
    r0i.z = bitcast<i32>(t220);
    // 338: dp3 r1.w, v7.xyzx, v7.xyzx
    let t221 = dot(v7.xyz, v7.xyz);
    r1i.w = bitcast<i32>(t221);
    // 339: rsq r1.w, r1.w
    let t222 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t222);
    // 340: mul r8.xyz, r1.w, v7.xyzx
    let t223 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * v7.xyz;
    r8i.x = bitcast<i32>(t223.x);
    r8i.y = bitcast<i32>(t223.y);
    r8i.z = bitcast<i32>(t223.z);
    // 341: max r4.z, cb0[7].y, cb0[7].x
    let t224 = max(ac_light_color().y, ac_light_color().x);
    r4i.z = bitcast<i32>(t224);
    // 342: max r4.z, r4.z, cb0[7].z
    let t225 = max(bitcast<f32>(r4i.z), ac_light_color().z);
    r4i.z = bitcast<i32>(t225);
    // 343: add r4.z, r4.z, l(1.00000001e-07)
    let t226 = bitcast<f32>(r4i.z) + 1.0e-7;
    r4i.z = bitcast<i32>(t226);
    // 344: div r9.xyz, cb0[7].xyzx, r4.z
    let t227 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z));
    r9i.x = bitcast<i32>(t227.x);
    r9.y = t227.y;
    r9.z = t227.z;
    // 345: dp3 r6.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r6.w = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 346: mul_sat r6.w, r6.w, l(1.00000000e+01)
    r6.w = saturate(r6.w * 10.0);
    // 347: mad r7.x, r6.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t228 = r6.w * -2.0 + 3.0;
    r7i.x = bitcast<i32>(t228);
    // 348: mul r6.w, r6.w, r6.w
    r6.w = r6.w * r6.w;
    // 349: mul r6.w, r6.w, r7.x
    r6.w = r6.w * bitcast<f32>(r7i.x);
    // 350: dp3 r7.x, cb0[6].xyzx, cb0[6].xyzx
    let t229 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r7i.x = bitcast<i32>(t229);
    // 351: max r7.x, r7.x, l(1.17549435e-38)
    let t230 = max(bitcast<f32>(r7i.x), 1.1754944e-38);
    r7i.x = bitcast<i32>(t230);
    // 352: rsq r7.x, r7.x
    let t231 = inverseSqrt(bitcast<f32>(r7i.x));
    r7i.x = bitcast<i32>(t231);
    // 353: mul r10.xyz, r7.x, cb0[6].xyzx
    let t232 = vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r10.x = t232.x;
    r10.y = t232.y;
    r10.z = t232.z;
    // 354: min r6.w, r6.w, l(1.00000000e+00)
    r6.w = min(r6.w, 1.0);
    // 355: mad r11.xyz, cb0[6].xyzx, r7.x, -r1.xyzx
    let t233 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r11.x = t233.x;
    r11.y = t233.y;
    r11.z = t233.z;
    // 356: mad r11.xyz, r6.w, r11.xyzx, r1.xyzx
    let t234 = r6.www * r11.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r11.x = t234.x;
    r11.y = t234.y;
    r11.z = t234.z;
    // 357: dp3 r6.w, r11.xyzx, r5.xyzx
    r6.w = dot(r11.xyz, vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    // 358: mov_sat r7.w, r6.w
    r7.w = saturate(r6.w);
    // 359: mad r11.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t235 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r11.x = t235.x;
    r11.y = t235.y;
    // 360: sample_indexable(texture2d) r11.xy, r11.xyxx, t11.xyzw, s13
    let t236 = ac_sample(detail_tex, 2u, r11.xy, vec4<f32>(0.0, 0.0, 0.0, 1.0)).xy;
    r11.x = t236.x;
    r11.y = t236.y;
    // 361: add r8.w, -r11.y, l(1.00000000e+00)
    r8.w = (-r11.y) + 1.0;
    // 362: max r11.yz, cb4[21].xxyx, l(0.00000000e+00, 1.00000005e-03, 9.99999978e-03, 0.00000000e+00)
    let t237 = max(m.ext[21].xy, vec2<f32>(0.001, 0.01));
    r11.y = t237.x;
    r11.z = t237.y;
    // 363: min r11.yz, r11.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t238 = min(r11.yz, vec2<f32>(1.0, 1.0));
    r11.y = t238.x;
    r11.z = t238.y;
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
    let t239 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r12i.y = bitcast<i32>(t239);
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
    r12.x = r12.x * vec4<f32>(0.0, 0.0, 1.0, 0.0).z;
    // 379: sample_indexable(texture2d) r7.w, r7.w, t12.xzwy, s12
    r7.w = textureSampleLevel(lamp_tex, ramp_samp, r7.ww, 0.0).y;
    // 380: div r0.xy, r0.xyxx, v1.w
    let t240 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t240.x);
    r0i.y = bitcast<i32>(t240.y);
    // 381: min r12.y, cb0[11].x, cb2[11].y
    let t241 = min(vec4<f32>(0.0).x, vec4<f32>(0.0, 0.0, 1.0, 0.0).y);
    r12i.y = bitcast<i32>(t241);
    // 382: ftoi r12.y, r12.y
    r12i.y = i32(bitcast<f32>(r12i.y));
    // 383: add r13.xyz, v2.xyzx, -cb0[20].xyzx
    let t242 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r13i.x = bitcast<i32>(t242.x);
    r13i.y = bitcast<i32>(t242.y);
    r13i.z = bitcast<i32>(t242.z);
    // 384: dp3 r12.z, r13.xyzx, r13.xyzx
    let t243 = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r12i.z = bitcast<i32>(t243);
    // 385: mad_sat r12.z, r12.z, cb3[31].x, cb3[31].y
    let t244 = saturate(bitcast<f32>(r12i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r12i.z = bitcast<i32>(t244);
    // 386: mov r13.xyz, l(0, 0, 0, 0)
    let t245 = vec3<i32>(0i, 0i, 0i);
    r13i.x = t245.x;
    r13i.y = t245.y;
    r13i.z = t245.z;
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
        let t246 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_icb[r14i.x + 0].xyzw);
        r13i.w = bitcast<i32>(t246);
        // 394: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 395: mad r14.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t247 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r14i.x = bitcast<i32>(t247.x);
        r14i.y = bitcast<i32>(t247.y);
        r14i.z = bitcast<i32>(t247.z);
        // 396: dp3 r14.w, r14.xyzx, r14.xyzx
        let t248 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r14i.w = bitcast<i32>(t248);
        // 397: max r14.w, r14.w, l(6.10351563e-05)
        let t249 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t249);
        // 398: rsq r15.x, r14.w
        let t250 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.x = bitcast<i32>(t250);
        // 399: mul r14.xyz, r14.xyzx, r15.x
        let t251 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x));
        r14i.x = bitcast<i32>(t251.x);
        r14i.y = bitcast<i32>(t251.y);
        r14i.z = bitcast<i32>(t251.z);
        // 400: rcp r15.x, r14.w
        let t252 = 1.0 / bitcast<f32>(r14i.w);
        r15i.x = bitcast<i32>(t252);
        // 401: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t253 = bitcast<f32>(r14i.w) * vec4<f32>(0.0).x;
        r14i.w = bitcast<i32>(t253);
        // 402: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t254 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t254);
        // 403: max r14.w, r14.w, l(0.00000000e+00)
        let t255 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t255);
        // 404: mul r14.w, r14.w, r14.w
        let t256 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t256);
        // 405: mul r14.w, r14.w, r15.x
        let t257 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t257);
        // 406: dp3 r15.x, cb1[r13.w + 768].xyzx, r14.xyzx
        let t258 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
        r15i.x = bitcast<i32>(t258);
        // 407: mad_sat r15.x, r15.x, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t259 = saturate(bitcast<f32>(r15i.x) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r15i.x = bitcast<i32>(t259);
        // 408: mul r15.x, r15.x, r15.x
        let t260 = bitcast<f32>(r15i.x) * bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t260);
        // 409: mul r14.w, r14.w, r15.x
        let t261 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t261);
        // 410: ftoi r15.x, cb3[r13.w + 33].w
        r15i.x = i32(vec4<f32>(0.0).w);
        // 411: ige r15.y, r15.x, l(0)
        r15i.y = select(i32(0i), i32(-1i), r15i.x >= 0i);
        // 412: if_nz r15.y
        if (r15i.y != 0i) {
            // 413: ne r15.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r15i.y = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 414: if_nz r15.y
            if (r15i.y != 0i) {
                // 415: ge r15.yzw, |r14.zzzy|, |r14.xxyx|
                let t262 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.y))) >= abs(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))));
                r15i.y = t262.x;
                r15i.z = t262.y;
                r15i.w = t262.z;
                // 416: and r15.y, r15.z, r15.y
                r15i.y = r15i.z & r15i.y;
                // 417: lt r16.xyz, -r14.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t263 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.y), bitcast<f32>(r14i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t263.x;
                r16i.y = t263.y;
                r16i.z = t263.z;
                // 418: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t264 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t264.x;
                r16i.y = t264.y;
                // 419: and r15.z, r16.z, l(1065353216)
                r15i.z = r16i.z & 1065353216i;
                // 420: movc r15.z, r15.w, r16.y, r15.z
                r15i.z = select(r15i.z, r16i.y, (r15i.w != i32(0i)));
                // 421: movc r15.y, r15.y, r16.x, r15.z
                r15i.y = select(r15i.z, r16i.x, (r15i.y != i32(0i)));
                // 422: round_z r15.z, cb3[r13.w + 33].w
                let t265 = trunc(vec4<f32>(0.0).w);
                r15i.z = bitcast<i32>(t265);
                // 423: add r15.y, r15.y, r15.z
                let t266 = bitcast<f32>(r15i.y) + bitcast<f32>(r15i.z);
                r15i.y = bitcast<i32>(t266);
                // 424: ftoi r15.x, r15.y
                r15i.x = i32(bitcast<f32>(r15i.y));
                // 425: endif
            }
            // 426: ishl r15.x, r15.x, l(2)
            r15i.x = r15i.x << (bitcast<u32>(2i) & u32(31u));
            // 427: mul r16.xyzw, v2.y, cb3[r15.x + 290].xyzw
            let t267 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r16i.x = bitcast<i32>(t267.x);
            r16i.y = bitcast<i32>(t267.y);
            r16i.z = bitcast<i32>(t267.z);
            r16.w = t267.w;
            // 428: mad r16.xyzw, cb3[r15.x + 289].xyzw, v2.x, r16.xyzw
            let t268 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t268.x);
            r16i.y = bitcast<i32>(t268.y);
            r16i.z = bitcast<i32>(t268.z);
            r16.w = t268.w;
            // 429: mad r16.xyzw, cb3[r15.x + 291].xyzw, v2.z, r16.xyzw
            let t269 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t269.x);
            r16i.y = bitcast<i32>(t269.y);
            r16i.z = bitcast<i32>(t269.z);
            r16.w = t269.w;
            // 430: add r15.xyzw, r16.xyzw, cb3[r15.x + 292].xyzw
            let t270 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + vec4<f32>(0.0).xyzw;
            r15i.x = bitcast<i32>(t270.x);
            r15i.y = bitcast<i32>(t270.y);
            r15i.z = bitcast<i32>(t270.z);
            r15i.w = bitcast<i32>(t270.w);
            // 431: div r15.xyz, r15.xyzx, r15.w
            let t271 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) / vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w));
            r15i.x = bitcast<i32>(t271.x);
            r15i.y = bitcast<i32>(t271.y);
            r15i.z = bitcast<i32>(t271.z);
            // 432: sample_c_lz_indexable(texture2d) r15.x, r15.xyxx, t14.x, s0, r15.z
            let t272 = 1.0;
            r15i.x = bitcast<i32>(t272);
            // 433: add r15.y, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t273 = 1.0 + (-vec4<f32>(0.0).x);
            r15i.y = bitcast<i32>(t273);
            // 434: mad r15.x, r15.x, cb3[r13.w + 33].x, r15.y
            let t274 = bitcast<f32>(r15i.x) * vec4<f32>(0.0).x + bitcast<f32>(r15i.y);
            r15i.x = bitcast<i32>(t274);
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
        let t275 = (-bitcast<f32>(r15i.x)) + 1.0;
        r15i.y = bitcast<i32>(t275);
        // 443: mad r15.x, r12.z, r15.y, r15.x
        let t276 = bitcast<f32>(r12i.z) * bitcast<f32>(r15i.y) + bitcast<f32>(r15i.x);
        r15i.x = bitcast<i32>(t276);
        // 444: and r15.y, cb2[10].x, cb1[r13.w + 1280].x
        r15i.y = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 445: mul r14.w, r14.w, r15.x
        let t277 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.x);
        r14i.w = bitcast<i32>(t277);
        // 446: mul r15.xzw, r14.w, cb1[r13.w + 256].xxyz
        let t278 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec4<f32>(0.0).xyz;
        r15i.x = bitcast<i32>(t278.x);
        r15i.z = bitcast<i32>(t278.y);
        r15i.w = bitcast<i32>(t278.z);
        // 447: dp3_sat r13.w, r5.xyzx, r14.xyzx
        let t279 = saturate(dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))));
        r13i.w = bitcast<i32>(t279);
        // 448: mad r14.xyz, r15.xzwx, r13.w, r13.xyzx
        let t280 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
        r14i.x = bitcast<i32>(t280.x);
        r14i.y = bitcast<i32>(t280.y);
        r14i.z = bitcast<i32>(t280.z);
        // 449: movc r13.xyz, r15.y, r14.xyzx, r13.xyzx
        let t281 = select(r13i.xyz, r14i.xyz, (r15i.yyy != vec3<i32>(0i)));
        r13i.x = t281.x;
        r13i.y = t281.y;
        r13i.z = t281.z;
        // 450: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 451: endloop
    }
    // 452: mov r14.xyz, l(0, 0, 0, 0)
    let t282 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t282.x;
    r14i.y = t282.y;
    r14i.z = t282.z;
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
        let t283 = dot(ac_per_draw(r13i.w + 12).xyzw, ac_acs_icb[r14i.w + 0].xyzw);
        r13i.w = bitcast<i32>(t283);
        // 460: ftoi r13.w, r13.w
        r13i.w = i32(bitcast<f32>(r13i.w));
        // 461: mad r15.xyz, -v2.xyzx, cb1[r13.w + 0].w, cb1[r13.w + 0].xyzx
        let t284 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r15i.x = bitcast<i32>(t284.x);
        r15i.y = bitcast<i32>(t284.y);
        r15i.z = bitcast<i32>(t284.z);
        // 462: dp3 r14.w, r15.xyzx, r15.xyzx
        let t285 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r14i.w = bitcast<i32>(t285);
        // 463: max r14.w, r14.w, l(6.10351563e-05)
        let t286 = max(bitcast<f32>(r14i.w), 6.1035156e-5);
        r14i.w = bitcast<i32>(t286);
        // 464: rsq r15.w, r14.w
        let t287 = inverseSqrt(bitcast<f32>(r14i.w));
        r15i.w = bitcast<i32>(t287);
        // 465: mul r15.xyz, r15.w, r15.xyzx
        let t288 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r15i.x = bitcast<i32>(t288.x);
        r15i.y = bitcast<i32>(t288.y);
        r15i.z = bitcast<i32>(t288.z);
        // 466: rcp r15.w, r14.w
        let t289 = 1.0 / bitcast<f32>(r14i.w);
        r15i.w = bitcast<i32>(t289);
        // 467: mul r14.w, r14.w, cb1[r13.w + 512].x
        let t290 = bitcast<f32>(r14i.w) * vec4<f32>(0.0).x;
        r14i.w = bitcast<i32>(t290);
        // 468: mad r14.w, -r14.w, r14.w, l(1.00000000e+00)
        let t291 = (-bitcast<f32>(r14i.w)) * bitcast<f32>(r14i.w) + 1.0;
        r14i.w = bitcast<i32>(t291);
        // 469: max r14.w, r14.w, l(0.00000000e+00)
        let t292 = max(bitcast<f32>(r14i.w), 0.0);
        r14i.w = bitcast<i32>(t292);
        // 470: mul r14.w, r14.w, r14.w
        let t293 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t293);
        // 471: mul r14.w, r14.w, r15.w
        let t294 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t294);
        // 472: dp3 r15.w, cb1[r13.w + 768].xyzx, r15.xyzx
        let t295 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r15i.w = bitcast<i32>(t295);
        // 473: mad_sat r15.w, r15.w, cb1[r13.w + 512].z, cb1[r13.w + 512].w
        let t296 = saturate(bitcast<f32>(r15i.w) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r15i.w = bitcast<i32>(t296);
        // 474: mul r15.w, r15.w, r15.w
        let t297 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t297);
        // 475: mul r14.w, r14.w, r15.w
        let t298 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t298);
        // 476: ftoi r15.w, cb3[r13.w + 33].w
        r15i.w = i32(vec4<f32>(0.0).w);
        // 477: ige r16.x, r15.w, l(0)
        r16i.x = select(i32(0i), i32(-1i), r15i.w >= 0i);
        // 478: if_nz r16.x
        if (r16i.x != 0i) {
            // 479: ne r16.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r13.w + 33].z
            r16i.x = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 480: if_nz r16.x
            if (r16i.x != 0i) {
                // 481: ge r16.xyz, |r15.zzyz|, |r15.xyxx|
                let t299 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.x = t299.x;
                r16i.y = t299.y;
                r16i.z = t299.z;
                // 482: and r16.x, r16.y, r16.x
                r16i.x = r16i.y & r16i.x;
                // 483: lt r17.xyz, -r15.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t300 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t300.x;
                r17i.y = t300.y;
                r17i.z = t300.z;
                // 484: movc r16.yw, r17.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t301 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r16i.y = t301.x;
                r16.w = bitcast<f32>(t301.y);
                // 485: and r17.x, r17.z, l(1065353216)
                r17i.x = r17i.z & 1065353216i;
                // 486: movc r16.z, r16.z, r16.w, r17.x
                r16i.z = select(r17i.x, bitcast<i32>(r16.w), (r16i.z != i32(0i)));
                // 487: movc r16.x, r16.x, r16.y, r16.z
                r16i.x = select(r16i.z, r16i.y, (r16i.x != i32(0i)));
                // 488: round_z r16.y, cb3[r13.w + 33].w
                let t302 = trunc(vec4<f32>(0.0).w);
                r16i.y = bitcast<i32>(t302);
                // 489: add r16.x, r16.x, r16.y
                let t303 = bitcast<f32>(r16i.x) + bitcast<f32>(r16i.y);
                r16i.x = bitcast<i32>(t303);
                // 490: ftoi r15.w, r16.x
                r15i.w = i32(bitcast<f32>(r16i.x));
                // 491: endif
            }
            // 492: ishl r15.w, r15.w, l(2)
            r15i.w = r15i.w << (bitcast<u32>(2i) & u32(31u));
            // 493: mul r16.xyzw, v2.y, cb3[r15.w + 290].xyzw
            let t304 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r16i.x = bitcast<i32>(t304.x);
            r16i.y = bitcast<i32>(t304.y);
            r16i.z = bitcast<i32>(t304.z);
            r16.w = t304.w;
            // 494: mad r16.xyzw, cb3[r15.w + 289].xyzw, v2.x, r16.xyzw
            let t305 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t305.x);
            r16i.y = bitcast<i32>(t305.y);
            r16i.z = bitcast<i32>(t305.z);
            r16.w = t305.w;
            // 495: mad r16.xyzw, cb3[r15.w + 291].xyzw, v2.z, r16.xyzw
            let t306 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w);
            r16i.x = bitcast<i32>(t306.x);
            r16i.y = bitcast<i32>(t306.y);
            r16i.z = bitcast<i32>(t306.z);
            r16.w = t306.w;
            // 496: add r16.xyzw, r16.xyzw, cb3[r15.w + 292].xyzw
            let t307 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + vec4<f32>(0.0).xyzw;
            r16i.x = bitcast<i32>(t307.x);
            r16i.y = bitcast<i32>(t307.y);
            r16i.z = bitcast<i32>(t307.z);
            r16.w = t307.w;
            // 497: div r16.xyz, r16.xyzx, r16.w
            let t308 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / r16.www;
            r16i.x = bitcast<i32>(t308.x);
            r16i.y = bitcast<i32>(t308.y);
            r16i.z = bitcast<i32>(t308.z);
            // 498: sample_c_lz_indexable(texture2d) r15.w, r16.xyxx, t14.x, s0, r16.z
            let t309 = 1.0;
            r15i.w = bitcast<i32>(t309);
            // 499: add r16.x, l(1.00000000e+00), -cb3[r13.w + 33].x
            let t310 = 1.0 + (-vec4<f32>(0.0).x);
            r16i.x = bitcast<i32>(t310);
            // 500: mad r15.w, r15.w, cb3[r13.w + 33].x, r16.x
            let t311 = bitcast<f32>(r15i.w) * vec4<f32>(0.0).x + bitcast<f32>(r16i.x);
            r15i.w = bitcast<i32>(t311);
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
        let t312 = (-bitcast<f32>(r15i.w)) + 1.0;
        r16i.x = bitcast<i32>(t312);
        // 509: mad r15.w, r12.z, r16.x, r15.w
        let t313 = bitcast<f32>(r12i.z) * bitcast<f32>(r16i.x) + bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t313);
        // 510: and r16.x, cb2[10].x, cb1[r13.w + 1280].x
        r16i.x = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 511: mul r14.w, r14.w, r15.w
        let t314 = bitcast<f32>(r14i.w) * bitcast<f32>(r15i.w);
        r14i.w = bitcast<i32>(t314);
        // 512: mul r16.yzw, r14.w, cb1[r13.w + 256].xxyz
        let t315 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec4<f32>(0.0).xyz;
        r16i.y = bitcast<i32>(t315.x);
        r16i.z = bitcast<i32>(t315.y);
        r16.w = t315.z;
        // 513: dp3 r13.w, r15.xyzx, r5.xyzx
        let t316 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
        r13i.w = bitcast<i32>(t316);
        // 514: mad r13.w, r13.w, l(5.00000000e-01), l(5.00000000e-01)
        let t317 = bitcast<f32>(r13i.w) * 0.5 + 0.5;
        r13i.w = bitcast<i32>(t317);
        // 515: mad r15.xyz, r13.w, r16.yzwy, r14.xyzx
        let t318 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), r16.w) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t318.x);
        r15i.y = bitcast<i32>(t318.y);
        r15i.z = bitcast<i32>(t318.z);
        // 516: movc r14.xyz, r16.x, r15.xyzx, r14.xyzx
        let t319 = select(r14i.xyz, r15i.xyz, (r16i.xxx != vec3<i32>(0i)));
        r14i.x = t319.x;
        r14i.y = t319.y;
        r14i.z = t319.z;
        // 517: iadd r12.w, r12.w, l(1)
        r12i.w = r12i.w + 1i;
        // 518: endloop
    }
    // 519: add r12.yzw, -r13.xxyz, r14.xxyz
    let t320 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r12i.y = bitcast<i32>(t320.x);
    r12i.z = bitcast<i32>(t320.y);
    r12i.w = bitcast<i32>(t320.z);
    // 520: mad r12.yzw, r12.yyzw, l(0.00000000e+00, 5.00000000e-01, 5.00000000e-01, 5.00000000e-01), r13.xxyz
    let t321 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r12i.y = bitcast<i32>(t321.x);
    r12i.z = bitcast<i32>(t321.y);
    r12i.w = bitcast<i32>(t321.z);
    // 521: log r13.xyz, r12.yzwy
    let t322 = log2(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r13i.x = bitcast<i32>(t322.x);
    r13i.y = bitcast<i32>(t322.y);
    r13i.z = bitcast<i32>(t322.z);
    // 522: mul r13.xyz, r13.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t323 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13i.x = bitcast<i32>(t323.x);
    r13i.y = bitcast<i32>(t323.y);
    r13i.z = bitcast<i32>(t323.z);
    // 523: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t324 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t324.x);
    r13i.y = bitcast<i32>(t324.y);
    r13i.z = bitcast<i32>(t324.z);
    // 524: min r13.xyz, r13.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t325 = min(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r13i.x = bitcast<i32>(t325.x);
    r13i.y = bitcast<i32>(t325.y);
    r13i.z = bitcast<i32>(t325.z);
    // 525: mov_sat r12.yzw, r12.yyzw
    let t326 = saturate(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)));
    r12i.y = bitcast<i32>(t326.x);
    r12i.z = bitcast<i32>(t326.y);
    r12i.w = bitcast<i32>(t326.z);
    // 526: add r12.yzw, r13.xxyz, r12.yyzw
    let t327 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) + vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t327.x);
    r12i.z = bitcast<i32>(t327.y);
    r12i.w = bitcast<i32>(t327.z);
    // 527: dp3 r13.x, r12.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t328 = dot(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r13i.x = bitcast<i32>(t328);
    // 528: add r13.y, -r7.w, l(1.00000000e+00)
    let t329 = (-r7.w) + 1.0;
    r13i.y = bitcast<i32>(t329);
    // 529: mad_sat r13.y, r12.x, r13.y, r13.x
    let t330 = saturate(r12.x * bitcast<f32>(r13i.y) + bitcast<f32>(r13i.x));
    r13i.y = bitcast<i32>(t330);
    // 530: add r13.zw, r13.y, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t331 = vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) + vec2<f32>(-0.7, -0.3);
    r13i.z = bitcast<i32>(t331.x);
    r13i.w = bitcast<i32>(t331.y);
    // 531: mul_sat r13.zw, r13.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t332 = saturate(vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(-2.5000002, 2.5000002));
    r13i.z = bitcast<i32>(t332.x);
    r13i.w = bitcast<i32>(t332.y);
    // 532: mad r14.xy, r13.zwzz, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t333 = vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14i.x = bitcast<i32>(t333.x);
    r14i.y = bitcast<i32>(t333.y);
    // 533: mul r13.zw, r13.zzzw, r13.zzzw
    let t334 = vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w));
    r13i.z = bitcast<i32>(t334.x);
    r13i.w = bitcast<i32>(t334.y);
    // 534: mul r13.zw, r13.zzzw, r14.xxxy
    let t335 = vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y));
    r13i.z = bitcast<i32>(t335.x);
    r13i.w = bitcast<i32>(t335.y);
    // 535: min r13.zw, r13.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t336 = min(vec2<f32>(bitcast<f32>(r13i.z), bitcast<f32>(r13i.w)), vec2<f32>(1.0, 1.0));
    r13i.z = bitcast<i32>(t336.x);
    r13i.w = bitcast<i32>(t336.y);
    // 536: max r14.x, r7.w, r13.z
    let t337 = max(r7.w, bitcast<f32>(r13i.z));
    r14i.x = bitcast<i32>(t337);
    // 537: mad r14.yzw, r10.xxyz, l(0.00000000e+00, -1.00000000e+00, -0.00000000e+00, -1.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 5.00000007e-02, 0.00000000e+00)
    let t338 = r10.xyz * vec3<f32>(-1.0, -0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r14i.y = bitcast<i32>(t338.x);
    r14i.z = bitcast<i32>(t338.y);
    r14i.w = bitcast<i32>(t338.z);
    // 538: max r14.yzw, r14.yyzw, l(0.00000000e+00, -1.50000006e-01, -1.50000006e-01, -1.50000006e-01)
    let t339 = max(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(-0.15, -0.15, -0.15));
    r14i.y = bitcast<i32>(t339.x);
    r14i.z = bitcast<i32>(t339.y);
    r14i.w = bitcast<i32>(t339.z);
    // 539: min r14.yzw, r14.yyzw, l(0.00000000e+00, 1.50000006e-01, 1.50000006e-01, 1.50000006e-01)
    let t340 = min(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(0.15, 0.15, 0.15));
    r14i.y = bitcast<i32>(t340.x);
    r14i.z = bitcast<i32>(t340.y);
    r14i.w = bitcast<i32>(t340.z);
    // 540: add r14.yzw, r1.xxyz, r14.yyzw
    let t341 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w));
    r14i.y = bitcast<i32>(t341.x);
    r14i.z = bitcast<i32>(t341.y);
    r14i.w = bitcast<i32>(t341.z);
    // 541: dp3 r15.x, r14.yzwy, r14.yzwy
    let t342 = dot(vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
    r15i.x = bitcast<i32>(t342);
    // 542: max r15.x, r15.x, l(1.17549435e-38)
    let t343 = max(bitcast<f32>(r15i.x), 1.1754944e-38);
    r15i.x = bitcast<i32>(t343);
    // 543: rsq r15.x, r15.x
    let t344 = inverseSqrt(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t344);
    // 544: mul r14.yzw, r14.yyzw, r15.x
    let t345 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x), bitcast<f32>(r15i.x));
    r14i.y = bitcast<i32>(t345.x);
    r14i.z = bitcast<i32>(t345.y);
    r14i.w = bitcast<i32>(t345.z);
    // 545: dp3 r14.y, r8.xyzx, r14.yzwy
    let t346 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)));
    r14i.y = bitcast<i32>(t346);
    // 546: add r15.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t347 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r15i.x = bitcast<i32>(t347.x);
    r15i.y = bitcast<i32>(t347.y);
    r15i.z = bitcast<i32>(t347.z);
    r15i.w = bitcast<i32>(t347.w);
    // 547: dp3 r14.z, r15.yzwy, r15.yzwy
    let t348 = dot(vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)));
    r14i.z = bitcast<i32>(t348);
    // 548: sqrt r14.z, r14.z
    let t349 = sqrt(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t349);
    // 549: div_sat r14.w, r15.x, r14.z
    let t350 = saturate(bitcast<f32>(r15i.x) / bitcast<f32>(r14i.z));
    r14i.w = bitcast<i32>(t350);
    // 550: add r15.xy, r14.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t351 = vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r15i.x = bitcast<i32>(t351.x);
    r15i.y = bitcast<i32>(t351.y);
    // 551: mul r15.xy, r15.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t352 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r15i.x = bitcast<i32>(t352.x);
    r15i.y = bitcast<i32>(t352.y);
    // 552: mov_sat r15.x, r15.x
    let t353 = saturate(bitcast<f32>(r15i.x));
    r15i.x = bitcast<i32>(t353);
    // 553: mul r14.w, r15.x, l(5.00000000e-01)
    let t354 = bitcast<f32>(r15i.x) * 0.5;
    r14i.w = bitcast<i32>(t354);
    // 554: max r15.y, r15.y, l(0.00000000e+00)
    let t355 = max(bitcast<f32>(r15i.y), 0.0);
    r15i.y = bitcast<i32>(t355);
    // 555: mad r15.x, -r15.x, l(5.00000000e-01), l(1.00000000e+00)
    let t356 = (-bitcast<f32>(r15i.x)) * 0.5 + 1.0;
    r15i.x = bitcast<i32>(t356);
    // 556: mad r14.w, r15.y, r15.x, r14.w
    let t357 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t357);
    // 557: mul r15.x, r14.w, l(7.73993805e-02)
    let t358 = bitcast<f32>(r14i.w) * 0.07739938;
    r15i.x = bitcast<i32>(t358);
    // 558: add r15.y, r14.w, l(5.49999997e-02)
    let t359 = bitcast<f32>(r14i.w) + 0.055;
    r15i.y = bitcast<i32>(t359);
    // 559: mul r15.y, r15.y, l(9.47867334e-01)
    let t360 = bitcast<f32>(r15i.y) * 0.94786733;
    r15i.y = bitcast<i32>(t360);
    // 560: log r15.y, r15.y
    let t361 = log2(bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t361);
    // 561: mul r15.y, r15.y, l(2.40000010e+00)
    let t362 = bitcast<f32>(r15i.y) * 2.4;
    r15i.y = bitcast<i32>(t362);
    // 562: exp r15.y, r15.y
    let t363 = exp2(bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t363);
    // 563: ge r14.w, l(4.04499993e-02), r14.w
    r14i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.w));
    // 564: movc r14.w, r14.w, r15.x, r15.y
    r14i.w = select(r15i.y, r15i.x, (r14i.w != i32(0i)));
    // 565: mad r15.x, -r14.w, l(-5.00000000e-01), r14.y
    let t364 = (-bitcast<f32>(r14i.w)) * -0.5 + bitcast<f32>(r14i.y);
    r15i.x = bitcast<i32>(t364);
    // 566: mad r15.y, -r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t365 = (-bitcast<f32>(r14i.w)) * -0.5 + 1.0;
    r15i.y = bitcast<i32>(t365);
    // 567: div r15.x, r15.x, r15.y
    let t366 = bitcast<f32>(r15i.x) / bitcast<f32>(r15i.y);
    r15i.x = bitcast<i32>(t366);
    // 568: add r15.y, r15.x, l(2.00000003e-01)
    let t367 = bitcast<f32>(r15i.x) + 0.2;
    r15i.y = bitcast<i32>(t367);
    // 569: mul r15.xy, r15.xyxx, l(7.69230783e-01, 7.69230783e-01, 0.00000000e+00, 0.00000000e+00)
    let t368 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(0.7692308, 0.7692308);
    r15i.x = bitcast<i32>(t368.x);
    r15i.y = bitcast<i32>(t368.y);
    // 570: max r16.xyz, r9.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t369 = max(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z), vec3<f32>(0.01, 0.01, 0.01));
    r16i.x = bitcast<i32>(t369.x);
    r16i.y = bitcast<i32>(t369.y);
    r16i.z = bitcast<i32>(t369.z);
    // 571: min r16.xyz, r16.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t370 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r16i.x = bitcast<i32>(t370.x);
    r16i.y = bitcast<i32>(t370.y);
    r16i.z = bitcast<i32>(t370.z);
    // 572: dp3 r15.z, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t371 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r15i.z = bitcast<i32>(t371);
    // 573: ge r15.w, r16.y, r16.z
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 574: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 575: add r17.xy, -r16.zyzz, r16.yzyy
    let t372 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17i.x = bitcast<i32>(t372.x);
    r17i.y = bitcast<i32>(t372.y);
    // 576: mad r17.xy, r15.w, r17.xyxx, r16.zyzz
    let t373 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y));
    r17i.x = bitcast<i32>(t373.x);
    r17i.y = bitcast<i32>(t373.y);
    // 577: ge r15.w, r16.x, r17.x
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r17i.x));
    // 578: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 579: mov r17.z, r16.x
    r17i.z = r16i.x;
    // 580: add r18.xyz, -r17.xyzx, r17.zyxz
    let t374 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    r18.x = t374.x;
    r18.y = t374.y;
    r18.z = t374.z;
    // 581: mad r17.xyz, r15.w, r18.xyzx, r17.xyzx
    let t375 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r18.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t375.x);
    r17i.y = bitcast<i32>(t375.y);
    r17i.z = bitcast<i32>(t375.z);
    // 582: min r15.w, r17.y, r17.z
    let t376 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r15i.w = bitcast<i32>(t376);
    // 583: add r15.w, -r15.w, r17.x
    let t377 = (-bitcast<f32>(r15i.w)) + bitcast<f32>(r17i.x);
    r15i.w = bitcast<i32>(t377);
    // 584: add r16.w, r17.x, l(1.00000001e-10)
    r16.w = bitcast<f32>(r17i.x) + 1.0e-10;
    // 585: div r15.w, r15.w, r16.w
    let t378 = bitcast<f32>(r15i.w) / r16.w;
    r15i.w = bitcast<i32>(t378);
    // 586: mad r15.z, r15.z, l(-3.00000012e-01), l(3.00000012e-01)
    let t379 = bitcast<f32>(r15i.z) * -0.3 + 0.3;
    r15i.z = bitcast<i32>(t379);
    // 587: max r4.z, r4.z, l(0.00000000e+00)
    let t380 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t380);
    // 588: max r15.z, r4.z, r15.z
    let t381 = max(bitcast<f32>(r4i.z), bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t381);
    // 589: mul r16.xyz, r15.z, r16.xyzx
    let t382 = vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t382.x);
    r16i.y = bitcast<i32>(t382.y);
    r16i.z = bitcast<i32>(t382.z);
    // 590: mad r15.z, r15.w, l(2.50000000e-01), l(1.00000000e+00)
    let t383 = bitcast<f32>(r15i.w) * 0.25 + 1.0;
    r15i.z = bitcast<i32>(t383);
    // 591: mul r16.xyz, r15.z, r16.xyzx
    let t384 = vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t384.x);
    r16i.y = bitcast<i32>(t384.y);
    r16i.z = bitcast<i32>(t384.z);
    // 592: log r17.xyz, r16.xyzx
    let t385 = log2(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r17i.x = bitcast<i32>(t385.x);
    r17i.y = bitcast<i32>(t385.y);
    r17i.z = bitcast<i32>(t385.z);
    // 593: mul r18.xyz, r17.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t386 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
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
    // 598: dp3 r15.z, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t391 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r15i.z = bitcast<i32>(t391);
    // 599: mad r13.y, r13.y, l(6.99999988e-01), l(3.00000012e-01)
    let t392 = bitcast<f32>(r13i.y) * 0.7 + 0.3;
    r13i.y = bitcast<i32>(t392);
    // 600: mad r15.z, r15.z, l(8.00000012e-01), l(2.00000003e-01)
    let t393 = bitcast<f32>(r15i.z) * 0.8 + 0.2;
    r15i.z = bitcast<i32>(t393);
    // 601: mul r13.y, r13.y, r15.z
    let t394 = bitcast<f32>(r13i.y) * bitcast<f32>(r15i.z);
    r13i.y = bitcast<i32>(t394);
    // 602: min r19.xy, r13.y, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t395 = min(vec2<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)), vec2<f32>(1.0, 10.0));
    r19.x = t395.x;
    r19.y = t395.y;
    // 603: sample_indexable(texture2d) r13.y, r15.y, t12.xyzw, s12
    let t396 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)), 0.0).y;
    r13i.y = bitcast<i32>(t396);
    // 604: mad_sat r13.y, r13.y, l(1.20000005e+00), l(-3.00000012e-01)
    let t397 = saturate(bitcast<f32>(r13i.y) * 1.2 + -0.3);
    r13i.y = bitcast<i32>(t397);
    // 605: sample_indexable(texture2d) r15.x, r15.x, t12.yxzw, s12
    let t398 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.x)), 0.0).y;
    r15i.x = bitcast<i32>(t398);
    // 606: mov_sat r15.xw, r15.xxxw
    let t399 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.w)));
    r15i.x = bitcast<i32>(t399.x);
    r15i.w = bitcast<i32>(t399.y);
    // 607: add r15.y, -r19.x, l(1.00000000e+00)
    let t400 = (-r19.x) + 1.0;
    r15i.y = bitcast<i32>(t400);
    // 608: max r15.y, r14.x, r15.y
    let t401 = max(bitcast<f32>(r14i.x), bitcast<f32>(r15i.y));
    r15i.y = bitcast<i32>(t401);
    // 609: add r15.x, -r13.y, r15.x
    let t402 = (-bitcast<f32>(r13i.y)) + bitcast<f32>(r15i.x);
    r15i.x = bitcast<i32>(t402);
    // 610: mad r13.y, r15.y, r15.x, r13.y
    let t403 = bitcast<f32>(r15i.y) * bitcast<f32>(r15i.x) + bitcast<f32>(r13i.y);
    r13i.y = bitcast<i32>(t403);
    // 611: mul r8.xyz, r8.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t404 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(1.0, -1.1, 1.0);
    r8i.x = bitcast<i32>(t404.x);
    r8i.y = bitcast<i32>(t404.y);
    r8i.z = bitcast<i32>(t404.z);
    // 612: dp3 r8.x, r8.xyzx, r1.xyzx
    let t405 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r8i.x = bitcast<i32>(t405);
    // 613: add r8.yz, r6.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t406 = r6.ww + vec2<f32>(0.5, 1.0);
    r8i.y = bitcast<i32>(t406.x);
    r8i.z = bitcast<i32>(t406.y);
    // 614: add_sat r8.y, r8.y, r8.y
    let t407 = saturate(bitcast<f32>(r8i.y) + bitcast<f32>(r8i.y));
    r8i.y = bitcast<i32>(t407);
    // 615: add r15.x, -cb4[21].z, l(1.00000000e+00)
    let t408 = (-m.ext[21].z) + 1.0;
    r15i.x = bitcast<i32>(t408);
    // 616: mad_sat r9.w, -r9.w, r11.y, l(1.00000000e+00)
    r9.w = saturate((-r9.w) * r11.y + 1.0);
    // 617: min r11.y, r9.w, r15.x
    r11.y = min(r9.w, bitcast<f32>(r15i.x));
    // 618: mad r1.w, v7.y, r1.w, l(1.00000000e+00)
    let t409 = v7.y * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t409);
    // 619: mul_sat r1.w, r1.w, l(5.00000000e-01)
    let t410 = saturate(bitcast<f32>(r1i.w) * 0.5);
    r1i.w = bitcast<i32>(t410);
    // 620: add r15.x, -r14.x, l(1.00000000e+00)
    let t411 = (-bitcast<f32>(r14i.x)) + 1.0;
    r15i.x = bitcast<i32>(t411);
    // 621: max r1.w, r1.w, r15.x
    let t412 = max(bitcast<f32>(r1i.w), bitcast<f32>(r15i.x));
    r1i.w = bitcast<i32>(t412);
    // 622: mul r1.w, r13.y, r1.w
    let t413 = bitcast<f32>(r13i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t413);
    // 623: add r8.x, r8.x, l(6.00000024e-01)
    let t414 = bitcast<f32>(r8i.x) + 0.6;
    r8i.x = bitcast<i32>(t414);
    // 624: mad_sat r8.x, r8.x, l(-4.16666651e+00), l(5.00000000e+00)
    let t415 = saturate(bitcast<f32>(r8i.x) * -4.1666665 + 5.0);
    r8i.x = bitcast<i32>(t415);
    // 625: mul r1.w, r1.w, r8.x
    let t416 = bitcast<f32>(r1i.w) * bitcast<f32>(r8i.x);
    r1i.w = bitcast<i32>(t416);
    // 626: mul r1.w, r8.y, r1.w
    let t417 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t417);
    // 627: mul r8.x, r11.y, r1.w
    let t418 = r11.y * bitcast<f32>(r1i.w);
    r8i.x = bitcast<i32>(t418);
    // 628: mul r0.z, r0.z, r8.x
    let t419 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.x);
    r0i.z = bitcast<i32>(t419);
    // 629: mul r0.z, r1.w, r0.z
    let t420 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t420);
    // 630: mad r20.xyzw, r19.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r20 = r19.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 631: add r1.w, r19.y, l(-1.00000000e+00)
    let t421 = r19.y + -1.0;
    r1i.w = bitcast<i32>(t421);
    // 632: mul r1.w, r1.w, l(1.11111112e-01)
    let t422 = bitcast<f32>(r1i.w) * 0.11111111;
    r1i.w = bitcast<i32>(t422);
    // 633: max r1.w, r1.w, l(0.00000000e+00)
    let t423 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t423);
    // 634: add r15.xyz, -r20.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t424 = (-r20.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r15i.x = bitcast<i32>(t424.x);
    r15i.y = bitcast<i32>(t424.y);
    r15i.z = bitcast<i32>(t424.z);
    // 635: mad r15.xyz, r1.w, r15.xyzx, r20.xyzx
    let t425 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + r20.xyz;
    r15i.x = bitcast<i32>(t425.x);
    r15i.y = bitcast<i32>(t425.y);
    r15i.z = bitcast<i32>(t425.z);
    // 636: add_sat r15.xyz, r7.y, r15.xyzx
    let t426 = saturate(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r15i.x = bitcast<i32>(t426.x);
    r15i.y = bitcast<i32>(t426.y);
    r15i.z = bitcast<i32>(t426.z);
    // 637: mad r19.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r5.xxyz
    let t427 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r19.y = t427.x;
    r19.z = t427.y;
    r19.w = t427.z;
    // 638: dp3 r1.w, r19.yzwy, r19.yzwy
    let t428 = dot(r19.yzw, r19.yzw);
    r1i.w = bitcast<i32>(t428);
    // 639: max r1.w, r1.w, l(1.17549435e-38)
    let t429 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t429);
    // 640: rsq r1.w, r1.w
    let t430 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t430);
    // 641: mul r19.yzw, r1.w, r19.yyzw
    let t431 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r19.yzw;
    r19.y = t431.x;
    r19.z = t431.y;
    r19.w = t431.z;
    // 642: dp3 r1.w, r10.xyzx, r19.yzwy
    let t432 = dot(r10.xyz, r19.yzw);
    r1i.w = bitcast<i32>(t432);
    // 643: add r1.w, r1.w, l(3.00000000e+00)
    let t433 = bitcast<f32>(r1i.w) + 3.0;
    r1i.w = bitcast<i32>(t433);
    // 644: mul_sat r1.w, r1.w, l(2.50000000e-01)
    let t434 = saturate(bitcast<f32>(r1i.w) * 0.25);
    r1i.w = bitcast<i32>(t434);
    // 645: mad r19.yzw, r18.xxyz, r1.w, -r15.xxyz
    let t435 = r18.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r19.y = t435.x;
    r19.z = t435.y;
    r19.w = t435.z;
    // 646: mad r19.yzw, r19.x, r19.yyzw, r15.xxyz
    let t436 = r19.xxx * r19.yzw + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r19.y = t436.x;
    r19.z = t436.y;
    r19.w = t436.z;
    // 647: mad r1.w, r6.w, l(8.00000012e-01), r5.y
    let t437 = r6.w * 0.8 + bitcast<f32>(r5i.y);
    r1i.w = bitcast<i32>(t437);
    // 648: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t438 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t438);
    // 649: mul r1.w, r11.w, r1.w
    let t439 = r11.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t439);
    // 650: mul_sat r7.y, r10.w, cb4[21].w
    let t440 = saturate(r10.w * m.ext[21].w);
    r7i.y = bitcast<i32>(t440);
    // 651: mul r7.w, r7.w, cb4[10].x
    r7.w = r7.w * m.ext[10].x;
    // 652: sample_indexable(texture2d) r1.w, r1.w, t12.xywz, s12
    let t441 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t441);
    // 653: mul r1.w, r1.w, cb4[10].y
    let t442 = bitcast<f32>(r1i.w) * m.ext[10].y;
    r1i.w = bitcast<i32>(t442);
    // 654: max r1.w, r1.w, r7.w
    let t443 = max(bitcast<f32>(r1i.w), r7.w);
    r1i.w = bitcast<i32>(t443);
    // 655: max r7.w, r10.w, l(0.00000000e+00)
    r7.w = max(r10.w, 0.0);
    // 656: mul_sat r7.w, r7.w, cb4[10].w
    r7.w = saturate(r7.w * m.ext[10].w);
    // 657: max r1.w, r1.w, r7.w
    let t444 = max(bitcast<f32>(r1i.w), r7.w);
    r1i.w = bitcast<i32>(t444);
    // 658: max r1.w, r7.y, r1.w
    let t445 = max(bitcast<f32>(r7i.y), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t445);
    // 659: add r7.w, r1.w, r13.z
    r7.w = bitcast<f32>(r1i.w) + bitcast<f32>(r13i.z);
    // 660: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 661: mov_sat r20.xyz, r19.yzwy
    let t446 = saturate(r19.yzw);
    r20.x = t446.x;
    r20.y = t446.y;
    r20.z = t446.z;
    // 662: mad r21.xyz, r20.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t447 = r20.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t447.x;
    r21.y = t447.y;
    r21.z = t447.z;
    // 663: dp3 r8.x, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t448 = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t448);
    // 664: add r22.xyz, -r21.xyzx, r8.x
    let t449 = (-r21.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r22.x = t449.x;
    r22.y = t449.y;
    r22.z = t449.z;
    // 665: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t450 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t450.x;
    r21.y = t450.y;
    r21.z = t450.z;
    // 666: mad r22.xyz, r20.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t451 = r20.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t451.x;
    r22.y = t451.y;
    r22.z = t451.z;
    // 667: dp3 r8.x, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t452 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r8i.x = bitcast<i32>(t452);
    // 668: add r23.xyz, -r22.xyzx, r8.x
    let t453 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r23.x = t453.x;
    r23.y = t453.y;
    r23.z = t453.z;
    // 669: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t454 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t454.x;
    r22.y = t454.y;
    r22.z = t454.z;
    // 670: add r22.xyz, -r21.xyzx, r22.xyzx
    let t455 = (-r21.xyz) + r22.xyz;
    r22.x = t455.x;
    r22.y = t455.y;
    r22.z = t455.z;
    // 671: mad r21.xyz, r14.x, r22.xyzx, r21.xyzx
    let t456 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) * r22.xyz + r21.xyz;
    r21.x = t456.x;
    r21.y = t456.y;
    r21.z = t456.z;
    // 672: mad r22.xyz, r10.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t457 = r10.www * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t457.x;
    r22.y = t457.y;
    r22.z = t457.z;
    // 673: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 674: mad r8.x, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    let t458 = r22.x * 0.5 + 0.5;
    r8i.x = bitcast<i32>(t458);
    // 675: mul r23.xyz, r8.x, r12.yzwy
    let t459 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r23.x = t459.x;
    r23.y = t459.y;
    r23.z = t459.z;
    // 676: mul_sat r8.y, cb4[16].w, l(8.99999976e-01)
    let t460 = saturate(m.ext[16].w * 0.9);
    r8i.y = bitcast<i32>(t460);
    // 677: add r11.y, r8.y, l(5.00000000e-01)
    r11.y = bitcast<f32>(r8i.y) + 0.5;
    // 678: min r11.y, r11.y, l(1.00000000e+00)
    r11.y = min(r11.y, 1.0);
    // 679: add r11.w, r4.z, l(-1.00000000e+00)
    r11.w = bitcast<f32>(r4i.z) + -1.0;
    // 680: add_sat r13.y, -r11.w, l(1.00000000e+00)
    let t461 = saturate((-r11.w) + 1.0);
    r13i.y = bitcast<i32>(t461);
    // 681: and r14.x, v10.x, l(1065353216)
    r14i.x = select(0i, -1i, front) & 1065353216i;
    // 682: mul r0.z, r0.z, r14.x
    let t462 = bitcast<f32>(r0i.z) * bitcast<f32>(r14i.x);
    r0i.z = bitcast<i32>(t462);
    // 683: mad r12.yzw, r12.yyzw, r8.x, r21.xxyz
    let t463 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) + r21.xyz;
    r12i.y = bitcast<i32>(t463.x);
    r12i.z = bitcast<i32>(t463.y);
    r12i.w = bitcast<i32>(t463.z);
    // 684: mul r12.yzw, r0.z, r12.yyzw
    let t464 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t464.x);
    r12i.z = bitcast<i32>(t464.y);
    r12i.w = bitcast<i32>(t464.z);
    // 685: mul r12.yzw, r11.y, r12.yyzw
    let t465 = r11.yyy * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t465.x);
    r12i.z = bitcast<i32>(t465.y);
    r12i.w = bitcast<i32>(t465.z);
    // 686: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t466 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t466.x;
    r21.y = t466.y;
    r21.z = t466.z;
    // 687: dp3 r0.z, r21.xyzx, r21.xyzx
    let t467 = dot(r21.xyz, r21.xyz);
    r0i.z = bitcast<i32>(t467);
    // 688: sqrt r0.z, r0.z
    let t468 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t468);
    // 689: mad r0.z, r0.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t469 = bitcast<f32>(r0i.z) * -0.06666667 + 1.0;
    r0i.z = bitcast<i32>(t469);
    // 690: max r0.z, r0.z, l(0.00000000e+00)
    let t470 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t470);
    // 691: mul r12.yzw, r0.z, r12.yyzw
    let t471 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t471.x);
    r12i.z = bitcast<i32>(t471.y);
    r12i.w = bitcast<i32>(t471.z);
    // 692: max r0.z, r13.y, r13.w
    let t472 = max(bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r0i.z = bitcast<i32>(t472);
    // 693: mul r12.yzw, r0.z, r12.yyzw
    let t473 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r12i.y = bitcast<i32>(t473.x);
    r12i.z = bitcast<i32>(t473.y);
    r12i.w = bitcast<i32>(t473.z);
    // 694: mul_sat r12.yzw, r12.yyzw, cb0[7].xxyz
    let t474 = saturate(vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * ac_light_color().xyz);
    r12i.y = bitcast<i32>(t474.x);
    r12i.z = bitcast<i32>(t474.y);
    r12i.w = bitcast<i32>(t474.z);
    // 695: mul r21.xy, r8.y, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t475 = vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) * vec2<f32>(-0.6, 0.8);
    r21.x = t475.x;
    r21.y = t475.y;
    // 696: mad r8.x, r8.y, l(6.70000017e-01), l(3.30000013e-01)
    let t476 = bitcast<f32>(r8i.y) * 0.67 + 0.33;
    r8i.x = bitcast<i32>(t476);
    // 697: dp3 r11.y, r5.xyzx, r1.xyzx
    r11.y = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 698: add r13.y, -r11.y, l(1.00000000e+00)
    let t477 = (-r11.y) + 1.0;
    r13i.y = bitcast<i32>(t477);
    // 699: max r13.y, r13.y, l(9.99999975e-05)
    let t478 = max(bitcast<f32>(r13i.y), 0.0001);
    r13i.y = bitcast<i32>(t478);
    // 700: mul r16.w, r13.y, r13.y
    r16.w = bitcast<f32>(r13i.y) * bitcast<f32>(r13i.y);
    // 701: mul r17.w, r13.y, r16.w
    let t479 = bitcast<f32>(r13i.y) * r16.w;
    r17i.w = bitcast<i32>(t479);
    // 702: mul r17.w, r17.w, l(2.50000000e-01)
    let t480 = bitcast<f32>(r17i.w) * 0.25;
    r17i.w = bitcast<i32>(t480);
    // 703: min r4.x, r17.w, l(1.00000000e+00)
    let t481 = min(bitcast<f32>(r17i.w), 1.0);
    r4i.x = bitcast<i32>(t481);
    // 704: movc r17.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r17i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 705: mul r4.xy, r4.xyxx, r17.w
    let t482 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r4i.x = bitcast<i32>(t482.x);
    r4i.y = bitcast<i32>(t482.y);
    // 706: mul r21.zw, r4.xxxy, r8.x
    let t483 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x));
    r21.z = t483.x;
    r21.w = t483.y;
    // 707: ge r17.w, r2.y, r2.z
    r17i.w = select(i32(0i), i32(-1i), r2.y >= r2.z);
    // 708: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 709: mov r24.xy, r2.zyzz
    let t484 = vec2<i32>(bitcast<i32>(r2.z), bitcast<i32>(r2.y));
    r24i.x = t484.x;
    r24i.y = t484.y;
    // 710: mov r24.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t485 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r24.z = bitcast<f32>(t485.x);
    r24i.w = t485.y;
    // 711: add r25.xy, r2.yzyy, -r24.xyxx
    let t486 = r2.yz + (-vec2<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y)));
    r25i.x = bitcast<i32>(t486.x);
    r25i.y = bitcast<i32>(t486.y);
    // 712: mov r25.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t487 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r25i.z = t487.x;
    r25i.w = t487.y;
    // 713: mad r24.xyzw, r17.w, r25.xyzw, r24.xyzw
    let t488 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t488.x);
    r24i.y = bitcast<i32>(t488.y);
    r24.z = t488.z;
    r24i.w = bitcast<i32>(t488.w);
    // 714: ge r17.w, r2.x, r24.x
    r17i.w = select(i32(0i), i32(-1i), r2.x >= bitcast<f32>(r24i.x));
    // 715: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 716: mov r25.xyz, r24.xywx
    let t489 = r24i.xyw;
    r25i.x = t489.x;
    r25i.y = t489.y;
    r25i.z = t489.z;
    // 717: mov r25.w, r2.x
    r25i.w = bitcast<i32>(r2.x);
    // 718: mov r24.xyw, r25.wywx
    let t490 = r25i.wyx;
    r24i.x = t490.x;
    r24i.y = t490.y;
    r24i.w = t490.z;
    // 719: add r24.xyzw, -r25.xyzw, r24.xyzw
    let t491 = (-vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w))) + vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w));
    r24i.x = bitcast<i32>(t491.x);
    r24i.y = bitcast<i32>(t491.y);
    r24.z = t491.z;
    r24i.w = bitcast<i32>(t491.w);
    // 720: mad r24.xyzw, r17.w, r24.xyzw, r25.xyzw
    let t492 = vec4<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec4<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z, bitcast<f32>(r24i.w)) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r24i.x = bitcast<i32>(t492.x);
    r24i.y = bitcast<i32>(t492.y);
    r24.z = t492.z;
    r24i.w = bitcast<i32>(t492.w);
    // 721: min r17.w, r24.y, r24.w
    let t493 = min(bitcast<f32>(r24i.y), bitcast<f32>(r24i.w));
    r17i.w = bitcast<i32>(t493);
    // 722: add r17.w, -r17.w, r24.x
    let t494 = (-bitcast<f32>(r17i.w)) + bitcast<f32>(r24i.x);
    r17i.w = bitcast<i32>(t494);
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
    let t495 = bitcast<f32>(r17i.w) / r22.x;
    r17i.w = bitcast<i32>(t495);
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
    let t496 = abs(r18.www) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r24i.x = bitcast<i32>(t496.x);
    r24i.y = bitcast<i32>(t496.y);
    r24.z = t496.z;
    // 736: frc r24.xyz, r24.xyzx
    let t497 = fract(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z));
    r24i.x = bitcast<i32>(t497.x);
    r24i.y = bitcast<i32>(t497.y);
    r24.z = t497.z;
    // 737: mad r24.xyz, r24.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t498 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r24i.x = bitcast<i32>(t498.x);
    r24i.y = bitcast<i32>(t498.y);
    r24.z = t498.z;
    // 738: add_sat r24.xyz, |r24.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t499 = saturate(abs(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r24i.x = bitcast<i32>(t499.x);
    r24i.y = bitcast<i32>(t499.y);
    r24.z = t499.z;
    // 739: add r24.xyz, r24.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t500 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r24i.x = bitcast<i32>(t500.x);
    r24i.y = bitcast<i32>(t500.y);
    r24.z = t500.z;
    // 740: mad r24.xyz, r22.x, r24.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t501 = r22.xxx * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t501.x);
    r24i.y = bitcast<i32>(t501.y);
    r24.z = t501.z;
    // 741: add_sat r17.w, r17.w, r17.w
    let t502 = saturate(bitcast<f32>(r17i.w) + bitcast<f32>(r17i.w));
    r17i.w = bitcast<i32>(t502);
    // 742: mad r24.xyz, r24.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t503 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r24i.x = bitcast<i32>(t503.x);
    r24i.y = bitcast<i32>(t503.y);
    r24.z = t503.z;
    // 743: mad r24.xyz, r17.w, r24.xyzx, -r15.xyzx
    let t504 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r24i.x = bitcast<i32>(t504.x);
    r24i.y = bitcast<i32>(t504.y);
    r24.z = t504.z;
    // 744: mad r22.xw, r19.x, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, -8.99999976e-01), l(4.00000006e-01, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t505 = r19.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.x = t505.x;
    r22.w = t505.y;
    // 745: add r6.w, r6.w, r20.w
    r6.w = r6.w + r20.w;
    // 746: add r17.w, -r22.x, l(1.00000000e+00)
    let t506 = (-r22.x) + 1.0;
    r17i.w = bitcast<i32>(t506);
    // 747: mul r6.w, r6.w, r17.w
    r6.w = r6.w * bitcast<f32>(r17i.w);
    // 748: add r17.w, r20.w, r20.w
    let t507 = r20.w + r20.w;
    r17i.w = bitcast<i32>(t507);
    // 749: div r6.w, r6.w, r17.w
    r6.w = r6.w / bitcast<f32>(r17i.w);
    // 750: add_sat r6.w, r6.w, r22.x
    r6.w = saturate(r6.w + r22.x);
    // 751: min r6.w, r19.x, r6.w
    r6.w = min(r19.x, r6.w);
    // 752: add r24.xyz, r24.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t508 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r24i.x = bitcast<i32>(t508.x);
    r24i.y = bitcast<i32>(t508.y);
    r24.z = t508.z;
    // 753: mad r24.xyz, r6.w, r24.xyzx, r15.xyzx
    let t509 = r6.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r24i.x = bitcast<i32>(t509.x);
    r24i.y = bitcast<i32>(t509.y);
    r24.z = t509.z;
    // 754: dp2 r6.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    r6.w = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r9i.x), r9.z));
    // 755: dp3 r17.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t510 = dot(vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z), vec3<f32>(0.299, 0.587, 0.114));
    r17i.w = bitcast<i32>(t510);
    // 756: mad r18.w, r10.w, l(-5.00000000e-01), r21.x
    r18.w = r10.w * -0.5 + r21.x;
    // 757: add r6.w, r6.w, r18.w
    r6.w = r6.w + r18.w;
    // 758: add r6.w, r6.w, l(3.00000012e-01)
    r6.w = r6.w + 0.3;
    // 759: add r25.xyz, -r24.xyzx, r17.w
    let t511 = (-vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z)) + vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
    r25i.x = bitcast<i32>(t511.x);
    r25i.y = bitcast<i32>(t511.y);
    r25i.z = bitcast<i32>(t511.z);
    // 760: mad r24.xyz, r6.w, r25.xyzx, r24.xyzx
    let t512 = r6.www * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z);
    r24i.x = bitcast<i32>(t512.x);
    r24i.y = bitcast<i32>(t512.y);
    r24.z = t512.z;
    // 761: mov r5.w, l(1.00000000e+00)
    r5.w = 1.0;
    // 762: dp4 r25.x, cb2[25].xyzw, r5.xyzw
    let t513 = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.x = bitcast<i32>(t513);
    // 763: dp4 r25.y, cb2[26].xyzw, r5.xyzw
    let t514 = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.y = bitcast<i32>(t514);
    // 764: dp4 r25.z, cb2[27].xyzw, r5.xyzw
    let t515 = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r25i.z = bitcast<i32>(t515);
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
    let t516 = ac_sh(6).xyz * r5.www + r27.xyz;
    r26.x = t516.x;
    r26.y = t516.y;
    r26.z = t516.z;
    // 772: add r25.xyz, r25.xyzx, r26.xyzx
    let t517 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r26.xyz;
    r25i.x = bitcast<i32>(t517.x);
    r25i.y = bitcast<i32>(t517.y);
    r25i.z = bitcast<i32>(t517.z);
    // 773: max r25.xyz, r25.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t518 = max(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r25i.x = bitcast<i32>(t518.x);
    r25i.y = bitcast<i32>(t518.y);
    r25i.z = bitcast<i32>(t518.z);
    // 774: dp3 r5.w, r25.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 775: add r26.xyz, -r25.xyzx, r5.w
    let t519 = (-vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z))) + r5.www;
    r26.x = t519.x;
    r26.y = t519.y;
    r26.z = t519.z;
    // 776: mad_sat r25.xyz, r26.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r25.xyzx
    let t520 = saturate(r26.xyz * vec3<f32>(-0.25, -0.25, -0.25) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)));
    r25i.x = bitcast<i32>(t520.x);
    r25i.y = bitcast<i32>(t520.y);
    r25i.z = bitcast<i32>(t520.z);
    // 777: mad r5.w, -r10.w, cb4[10].z, l(1.00000000e+00)
    r5.w = (-r10.w) * m.ext[10].z + 1.0;
    // 778: max r5.w, r5.w, l(7.50000000e-01)
    r5.w = max(r5.w, 0.75);
    // 779: min r5.w, r5.w, l(1.00000000e+00)
    r5.w = min(r5.w, 1.0);
    // 780: max r17.xyz, r17.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t521 = max(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r17i.x = bitcast<i32>(t521.x);
    r17i.y = bitcast<i32>(t521.y);
    r17i.z = bitcast<i32>(t521.z);
    // 781: min r17.xyz, r17.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t522 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r17i.x = bitcast<i32>(t522.x);
    r17i.y = bitcast<i32>(t522.y);
    r17i.z = bitcast<i32>(t522.z);
    // 782: add r16.xyz, r16.xyzx, r17.xyzx
    let t523 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r16i.x = bitcast<i32>(t523.x);
    r16i.y = bitcast<i32>(t523.y);
    r16i.z = bitcast<i32>(t523.z);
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
    let t524 = vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) * r5.www + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t524.x);
    r16i.y = bitcast<i32>(t524.y);
    r16i.z = bitcast<i32>(t524.z);
    // 790: mad r16.xyz, r6.w, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t525 = r6.www * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t525.x);
    r16i.y = bitcast<i32>(t525.y);
    r16i.z = bitcast<i32>(t525.z);
    // 791: add r5.w, -r22.y, r22.z
    r5.w = (-r22.y) + r22.z;
    // 792: mad r17.xyz, r16.xyzx, r5.w, r22.y
    let t526 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r5.www + r22.yyy;
    r17i.x = bitcast<i32>(t526.x);
    r17i.y = bitcast<i32>(t526.y);
    r17i.z = bitcast<i32>(t526.z);
    // 793: mul r22.xyz, r4.z, r9.xyzx
    let t527 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z);
    r22.x = t527.x;
    r22.y = t527.y;
    r22.z = t527.z;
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
    let t528 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r22.x = t528.x;
    r22.y = t528.y;
    r22.z = t528.z;
    // 800: add r5.w, r5.w, l(-1.00000000e+00)
    r5.w = r5.w + -1.0;
    // 801: mad r5.w, r5.w, l(2.50000000e-01), l(5.00000000e-01)
    r5.w = r5.w * 0.25 + 0.5;
    // 802: add r24.xyz, r17.xyzx, -r22.xyzx
    let t529 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + (-r22.xyz);
    r24i.x = bitcast<i32>(t529.x);
    r24i.y = bitcast<i32>(t529.y);
    r24.z = t529.z;
    // 803: mad r22.xyz, r5.w, r24.xyzx, r22.xyzx
    let t530 = r5.www * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r22.x = t530.x;
    r22.y = t530.y;
    r22.z = t530.z;
    // 804: mad r4.xy, -r8.x, r4.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t531 = (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x))) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(1.0, 1.0);
    r4i.x = bitcast<i32>(t531.x);
    r4i.y = bitcast<i32>(t531.y);
    // 805: mad r24.xy, r10.w, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t532 = r10.ww * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r24i.x = bitcast<i32>(t532.x);
    r24i.y = bitcast<i32>(t532.y);
    // 806: add r5.w, -r24.x, l(1.00000000e+00)
    r5.w = (-bitcast<f32>(r24i.x)) + 1.0;
    // 807: mad r16.xyz, r16.xyzx, r5.w, r24.x
    let t533 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r5.www + vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.x), bitcast<f32>(r24i.x));
    r16i.x = bitcast<i32>(t533.x);
    r16i.y = bitcast<i32>(t533.y);
    r16i.z = bitcast<i32>(t533.z);
    // 808: dp3 r5.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    // 809: add r24.xzw, -r16.xxyz, r5.w
    let t534 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + r5.www;
    r24i.x = bitcast<i32>(t534.x);
    r24.z = t534.y;
    r24i.w = bitcast<i32>(t534.z);
    // 810: mad_sat r16.xyz, r24.y, r24.xzwx, r16.xyzx
    let t535 = saturate(vec3<f32>(bitcast<f32>(r24i.y), bitcast<f32>(r24i.y), bitcast<f32>(r24i.y)) * vec3<f32>(bitcast<f32>(r24i.x), r24.z, bitcast<f32>(r24i.w)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t535.x);
    r16i.y = bitcast<i32>(t535.y);
    r16i.z = bitcast<i32>(t535.z);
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
    let t536 = bitcast<f32>(r13i.x) + r7.w;
    r8i.x = bitcast<i32>(t536);
    // 817: min r8.x, r8.x, l(1.00000000e+00)
    let t537 = min(bitcast<f32>(r8i.x), 1.0);
    r8i.x = bitcast<i32>(t537);
    // 818: add r8.x, r8.x, l(-1.00000000e+00)
    let t538 = bitcast<f32>(r8i.x) + -1.0;
    r8i.x = bitcast<i32>(t538);
    // 819: mad r8.x, r21.y, r8.x, l(1.00000000e+00)
    let t539 = r21.y * bitcast<f32>(r8i.x) + 1.0;
    r8i.x = bitcast<i32>(t539);
    // 820: mad r7.y, r7.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t540 = bitcast<f32>(r7i.y) * -0.7 + 1.0;
    r7i.y = bitcast<i32>(t540);
    // 821: min r7.y, r7.y, r8.x
    let t541 = min(bitcast<f32>(r7i.y), bitcast<f32>(r8i.x));
    r7i.y = bitcast<i32>(t541);
    // 822: mul r7.y, r19.x, r7.y
    let t542 = r19.x * bitcast<f32>(r7i.y);
    r7i.y = bitcast<i32>(t542);
    // 823: add r24.xyz, -r22.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t543 = (-r22.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r24i.x = bitcast<i32>(t543.x);
    r24i.y = bitcast<i32>(t543.y);
    r24.z = t543.z;
    // 824: mad r24.xyz, r7.y, r24.xyzx, r22.xyzx
    let t544 = vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)) * vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) + r22.xyz;
    r24i.x = bitcast<i32>(t544.x);
    r24i.y = bitcast<i32>(t544.y);
    r24.z = t544.z;
    // 825: mov_sat r17.xyz, r17.xyzx
    let t545 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t545.x);
    r17i.y = bitcast<i32>(t545.y);
    r17i.z = bitcast<i32>(t545.z);
    // 826: add r19.yzw, r19.yyzw, -r20.xxyz
    let t546 = r19.yzw + (-r20.xyz);
    r19.y = t546.x;
    r19.z = t546.y;
    r19.w = t546.z;
    // 827: mad r19.yzw, r13.w, r19.yyzw, r20.xxyz
    let t547 = vec3<f32>(bitcast<f32>(r13i.w), bitcast<f32>(r13i.w), bitcast<f32>(r13i.w)) * r19.yzw + r20.xyz;
    r19.y = t547.x;
    r19.z = t547.y;
    r19.w = t547.z;
    // 828: max r7.y, r18.y, r18.x
    let t548 = max(r18.y, r18.x);
    r7i.y = bitcast<i32>(t548);
    // 829: max r7.y, r18.z, r7.y
    let t549 = max(r18.z, bitcast<f32>(r7i.y));
    r7i.y = bitcast<i32>(t549);
    // 830: min r18.xy, r7.y, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t550 = min(vec2<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y)), vec2<f32>(10.0, 7.0));
    r18.x = t550.x;
    r18.y = t550.y;
    // 831: mad r19.yzw, r17.xxyz, r22.w, r19.yyzw
    let t551 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r22.www + r19.yzw;
    r19.y = t551.x;
    r19.z = t551.y;
    r19.w = t551.z;
    // 832: dp3 r7.y, r19.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t552 = dot(r19.yzw, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t552);
    // 833: add r8.x, r18.x, l(-1.00000000e+00)
    let t553 = r18.x + -1.0;
    r8i.x = bitcast<i32>(t553);
    // 834: add r18.xzw, -r19.yyzw, r7.y
    let t554 = (-r19.yzw) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r18.x = t554.x;
    r18.z = t554.y;
    r18.w = t554.z;
    // 835: mad r18.xzw, -r8.x, r18.xxzw, r19.yyzw
    let t555 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x))) * r18.xzw + r19.yzw;
    r18.x = t555.x;
    r18.z = t555.y;
    r18.w = t555.z;
    // 836: min r4.z, r4.z, l(1.00000000e+00)
    let t556 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t556);
    // 837: dp3 r7.y, r20.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t557 = dot(r20.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r7i.y = bitcast<i32>(t557);
    // 838: add r25.xyz, -r20.xyzx, r7.y
    let t558 = (-r20.xyz) + vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y));
    r25i.x = bitcast<i32>(t558.x);
    r25i.y = bitcast<i32>(t558.y);
    r25i.z = bitcast<i32>(t558.z);
    // 839: mad r25.xyz, r4.z, r25.xyzx, r20.xyzx
    let t559 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z)) + r20.xyz;
    r25i.x = bitcast<i32>(t559.x);
    r25i.y = bitcast<i32>(t559.y);
    r25i.z = bitcast<i32>(t559.z);
    // 840: dp2 r4.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r9.xzxx
    let t560 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r9i.x), r9.z));
    r4i.z = bitcast<i32>(t560);
    // 841: add r7.y, r15.w, r18.y
    let t561 = bitcast<f32>(r15i.w) + r18.y;
    r7i.y = bitcast<i32>(t561);
    // 842: add r4.z, r4.z, r7.y
    let t562 = bitcast<f32>(r4i.z) + bitcast<f32>(r7i.y);
    r4i.z = bitcast<i32>(t562);
    // 843: add r4.z, r4.z, l(-8.00000012e-01)
    let t563 = bitcast<f32>(r4i.z) + -0.8;
    r4i.z = bitcast<i32>(t563);
    // 844: mad r4.z, r4.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t564 = bitcast<f32>(r4i.z) * -0.16129033 + 1.0;
    r4i.z = bitcast<i32>(t564);
    // 845: max r4.z, r4.z, l(3.30000013e-01)
    let t565 = max(bitcast<f32>(r4i.z), 0.33);
    r4i.z = bitcast<i32>(t565);
    // 846: min r4.z, r4.z, l(1.00000000e+00)
    let t566 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t566);
    // 847: dp3 r7.y, r9.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t567 = dot(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z), vec3<f32>(0.8, 1.0, 0.6));
    r7i.y = bitcast<i32>(t567);
    // 848: add r9.xyz, r17.xyzx, r25.xyzx
    let t568 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z));
    r9i.x = bitcast<i32>(t568.x);
    r9.y = t568.y;
    r9.z = t568.z;
    // 849: mul_sat r9.xyz, r4.z, r9.xyzx
    let t569 = saturate(vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z));
    r9i.x = bitcast<i32>(t569.x);
    r9.y = t569.y;
    r9.z = t569.z;
    // 850: mul r4.z, r19.x, r15.w
    let t570 = r19.x * bitcast<f32>(r15i.w);
    r4i.z = bitcast<i32>(t570);
    // 851: mul_sat r4.z, r7.y, r4.z
    let t571 = saturate(bitcast<f32>(r7i.y) * bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t571);
    // 852: add r17.xyz, -r9.xyzx, r15.xyzx
    let t572 = (-vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r17i.x = bitcast<i32>(t572.x);
    r17i.y = bitcast<i32>(t572.y);
    r17i.z = bitcast<i32>(t572.z);
    // 853: mad r17.xyw, r4.z, r17.yzyx, r9.yzyx
    let t573 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.x)) + vec3<f32>(r9.y, r9.z, bitcast<f32>(r9i.x));
    r17i.x = bitcast<i32>(t573.x);
    r17i.y = bitcast<i32>(t573.y);
    r17i.w = bitcast<i32>(t573.z);
    // 854: ge r4.z, r17.x, r17.y
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r17i.y));
    // 855: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 856: mov r25.xy, r17.yxyy
    let t574 = r17i.yx;
    r25i.x = t574.x;
    r25i.y = t574.y;
    // 857: mov r25.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t575 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r25i.z = t575.x;
    r25i.w = t575.y;
    // 858: add r26.xy, r17.xyxx, -r25.xyxx
    let t576 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)) + (-vec2<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y)));
    r26.x = t576.x;
    r26.y = t576.y;
    // 859: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t577 = vec2<f32>(1.0, -1.0);
    r26.z = t577.x;
    r26.w = t577.y;
    // 860: mad r25.xyzw, r4.z, r26.xyzw, r25.xyzw
    let t578 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t578.x);
    r25i.y = bitcast<i32>(t578.y);
    r25i.z = bitcast<i32>(t578.z);
    r25i.w = bitcast<i32>(t578.w);
    // 861: ge r4.z, r17.w, r25.x
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r17i.w) >= bitcast<f32>(r25i.x));
    // 862: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 863: mov r17.xyz, r25.xywx
    let t579 = r25i.xyw;
    r17i.x = t579.x;
    r17i.y = t579.y;
    r17i.z = t579.z;
    // 864: mov r25.xyw, r17.wywx
    let t580 = r17i.wyx;
    r25i.x = t580.x;
    r25i.y = t580.y;
    r25i.w = t580.z;
    // 865: add r25.xyzw, -r17.xyzw, r25.xyzw
    let t581 = (-vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w))) + vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w));
    r25i.x = bitcast<i32>(t581.x);
    r25i.y = bitcast<i32>(t581.y);
    r25i.z = bitcast<i32>(t581.z);
    r25i.w = bitcast<i32>(t581.w);
    // 866: mad r17.xyzw, r4.z, r25.xyzw, r17.xyzw
    let t582 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r25i.x), bitcast<f32>(r25i.y), bitcast<f32>(r25i.z), bitcast<f32>(r25i.w)) + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t582.x);
    r17i.y = bitcast<i32>(t582.y);
    r17i.z = bitcast<i32>(t582.z);
    r17i.w = bitcast<i32>(t582.w);
    // 867: min r4.z, r17.y, r17.w
    let t583 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.w));
    r4i.z = bitcast<i32>(t583);
    // 868: add r4.z, -r4.z, r17.x
    let t584 = (-bitcast<f32>(r4i.z)) + bitcast<f32>(r17i.x);
    r4i.z = bitcast<i32>(t584);
    // 869: add r7.y, -r17.y, r17.w
    let t585 = (-bitcast<f32>(r17i.y)) + bitcast<f32>(r17i.w);
    r7i.y = bitcast<i32>(t585);
    // 870: mad r8.x, r4.z, l(6.00000000e+00), l(1.00000001e-10)
    let t586 = bitcast<f32>(r4i.z) * 6.0 + 1.0e-10;
    r8i.x = bitcast<i32>(t586);
    // 871: div r7.y, r7.y, r8.x
    let t587 = bitcast<f32>(r7i.y) / bitcast<f32>(r8i.x);
    r7i.y = bitcast<i32>(t587);
    // 872: add r7.y, r7.y, r17.z
    let t588 = bitcast<f32>(r7i.y) + bitcast<f32>(r17i.z);
    r7i.y = bitcast<i32>(t588);
    // 873: add r8.x, r17.x, l(1.00000001e-10)
    let t589 = bitcast<f32>(r17i.x) + 1.0e-10;
    r8i.x = bitcast<i32>(t589);
    // 874: div r4.z, r4.z, r8.x
    let t590 = bitcast<f32>(r4i.z) / bitcast<f32>(r8i.x);
    r4i.z = bitcast<i32>(t590);
    // 875: ge r8.x, r19.z, r19.w
    r8i.x = select(i32(0i), i32(-1i), r19.z >= r19.w);
    // 876: and r8.x, r8.x, l(1065353216)
    r8i.x = r8i.x & 1065353216i;
    // 877: add r9.x, -r19.w, r19.z
    let t591 = (-r19.w) + r19.z;
    r9i.x = bitcast<i32>(t591);
    // 878: mad r8.x, r8.x, r9.x, r19.w
    let t592 = bitcast<f32>(r8i.x) * bitcast<f32>(r9i.x) + r19.w;
    r8i.x = bitcast<i32>(t592);
    // 879: ge r9.x, r19.y, r8.x
    r9i.x = select(i32(0i), i32(-1i), r19.y >= bitcast<f32>(r8i.x));
    // 880: and r9.x, r9.x, l(1065353216)
    r9i.x = r9i.x & 1065353216i;
    // 881: add r9.y, -r8.x, r19.y
    r9.y = (-bitcast<f32>(r8i.x)) + r19.y;
    // 882: mad r8.x, r9.x, r9.y, r8.x
    let t593 = bitcast<f32>(r9i.x) * r9.y + bitcast<f32>(r8i.x);
    r8i.x = bitcast<i32>(t593);
    // 883: min r8.x, r17.x, r8.x
    let t594 = min(bitcast<f32>(r17i.x), bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t594);
    // 884: add r9.xyz, |r7.y|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t595 = abs(vec3<f32>(bitcast<f32>(r7i.y), bitcast<f32>(r7i.y), bitcast<f32>(r7i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r9i.x = bitcast<i32>(t595.x);
    r9.y = t595.y;
    r9.z = t595.z;
    // 885: frc r9.xyz, r9.xyzx
    let t596 = fract(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z));
    r9i.x = bitcast<i32>(t596.x);
    r9.y = t596.y;
    r9.z = t596.z;
    // 886: mad r9.xyz, r9.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t597 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r9i.x = bitcast<i32>(t597.x);
    r9.y = t597.y;
    r9.z = t597.z;
    // 887: add_sat r9.xyz, |r9.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t598 = saturate(abs(vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r9i.x = bitcast<i32>(t598.x);
    r9.y = t598.y;
    r9.z = t598.z;
    // 888: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t599 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t599.x);
    r9.y = t599.y;
    r9.z = t599.z;
    // 889: mad r9.xyz, r4.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t600 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t600.x);
    r9.y = t600.y;
    r9.z = t600.z;
    // 890: min r1.w, r1.w, l(1.00000000e+00)
    let t601 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t601);
    // 891: mul r4.z, r11.w, l(5.00000000e-01)
    let t602 = r11.w * 0.5;
    r4i.z = bitcast<i32>(t602);
    // 892: max r4.z, r4.z, l(0.00000000e+00)
    let t603 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t603);
    // 893: min r4.z, r4.z, l(5.00000000e-01)
    let t604 = min(bitcast<f32>(r4i.z), 0.5);
    r4i.z = bitcast<i32>(t604);
    // 894: mad_sat r7.y, r8.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t605 = saturate(bitcast<f32>(r8i.z) * -0.5 + 1.0);
    r7i.y = bitcast<i32>(t605);
    // 895: add r1.w, r1.w, -r7.y
    let t606 = bitcast<f32>(r1i.w) + (-bitcast<f32>(r7i.y));
    r1i.w = bitcast<i32>(t606);
    // 896: mad_sat r1.w, r4.z, r1.w, r7.y
    let t607 = saturate(bitcast<f32>(r4i.z) * bitcast<f32>(r1i.w) + bitcast<f32>(r7i.y));
    r1i.w = bitcast<i32>(t607);
    // 897: mov_sat r11.w, r11.w
    r11.w = saturate(r11.w);
    // 898: mul r4.z, r11.w, r13.z
    let t608 = r11.w * bitcast<f32>(r13i.z);
    r4i.z = bitcast<i32>(t608);
    // 899: max r1.w, r1.w, r4.z
    let t609 = max(bitcast<f32>(r1i.w), bitcast<f32>(r4i.z));
    r1i.w = bitcast<i32>(t609);
    // 900: mad r9.xyz, r8.x, r9.xyzx, -r18.xzwx
    let t610 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.x), bitcast<f32>(r8i.x)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + (-r18.xzw);
    r9i.x = bitcast<i32>(t610.x);
    r9.y = t610.y;
    r9.z = t610.z;
    // 901: mad r9.xyz, r1.w, r9.xyzx, r18.xzwx
    let t611 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + r18.xzw;
    r9i.x = bitcast<i32>(t611.x);
    r9.y = t611.y;
    r9.z = t611.z;
    // 902: mad r1.w, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t612 = bitcast<f32>(r14i.w) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t612);
    // 903: add_sat r4.z, r14.y, l(2.00000003e-01)
    let t613 = saturate(bitcast<f32>(r14i.y) + 0.2);
    r4i.z = bitcast<i32>(t613);
    // 904: add r4.z, r1.w, r4.z
    let t614 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t614);
    // 905: mul r4.z, r4.z, l(-4.00000006e-01)
    let t615 = bitcast<f32>(r4i.z) * -0.4;
    r4i.z = bitcast<i32>(t615);
    // 906: add r1.w, r1.w, r1.w
    let t616 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t616);
    // 907: div r1.w, r4.z, r1.w
    let t617 = bitcast<f32>(r4i.z) / bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t617);
    // 908: add_sat r1.w, r1.w, l(4.00000006e-01)
    let t618 = saturate(bitcast<f32>(r1i.w) + 0.4);
    r1i.w = bitcast<i32>(t618);
    // 909: mul r1.w, r7.z, r1.w
    let t619 = bitcast<f32>(r7i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t619);
    // 910: mul r1.w, r14.x, r1.w
    let t620 = bitcast<f32>(r14i.x) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t620);
    // 911: mul r1.w, r8.y, r1.w
    let t621 = bitcast<f32>(r8i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t621);
    // 912: mul r1.w, r9.w, r1.w
    let t622 = r9.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t622);
    // 913: mul r4.z, r0.z, r1.w
    let t623 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.w);
    r4i.z = bitcast<i32>(t623);
    // 914: mad r8.xyz, r15.xyzx, r21.z, r4.x
    let t624 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * r21.zzz + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r8i.x = bitcast<i32>(t624.x);
    r8i.y = bitcast<i32>(t624.y);
    r8i.z = bitcast<i32>(t624.z);
    // 915: mad r15.xyz, r22.xyzx, r21.w, r4.y
    let t625 = r22.xyz * r21.www + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y));
    r15i.x = bitcast<i32>(t625.x);
    r15i.y = bitcast<i32>(t625.y);
    r15i.z = bitcast<i32>(t625.z);
    // 916: mul r8.xyz, r8.xyzx, r15.xyzx
    let t626 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r8i.x = bitcast<i32>(t626.x);
    r8i.y = bitcast<i32>(t626.y);
    r8i.z = bitcast<i32>(t626.z);
    // 917: mad r15.xyz, r16.xyzx, r6.w, r5.w
    let t627 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r6.www + r5.www;
    r15i.x = bitcast<i32>(t627.x);
    r15i.y = bitcast<i32>(t627.y);
    r15i.z = bitcast<i32>(t627.z);
    // 918: mul r8.xyz, r8.xyzx, r15.xyzx
    let t628 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r8i.x = bitcast<i32>(t628.x);
    r8i.y = bitcast<i32>(t628.y);
    r8i.z = bitcast<i32>(t628.z);
    // 919: mul r8.xyz, r24.xyzx, r8.xyzx
    let t629 = vec3<f32>(bitcast<f32>(r24i.x), bitcast<f32>(r24i.y), r24.z) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t629.x);
    r8i.y = bitcast<i32>(t629.y);
    r8i.z = bitcast<i32>(t629.z);
    // 920: mad r8.xyz, r8.xyzx, r9.xyzx, r23.xyzx
    let t630 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + r23.xyz;
    r8i.x = bitcast<i32>(t630.x);
    r8i.y = bitcast<i32>(t630.y);
    r8i.z = bitcast<i32>(t630.z);
    // 921: lt r4.x, l(5.00000000e-01), r4.z
    r4i.x = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r4i.z));
    // 922: mad r0.z, r1.w, r0.z, l(-5.00000000e-01)
    let t631 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z) + -0.5;
    r0i.z = bitcast<i32>(t631);
    // 923: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t632 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t632);
    // 924: add r9.xyz, -r20.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t633 = (-r20.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t633.x);
    r9.y = t633.y;
    r9.z = t633.z;
    // 925: mad r9.xyz, -r0.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t634 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t634.x);
    r9.y = t634.y;
    r9.z = t634.z;
    // 926: add r0.z, r4.z, r4.z
    let t635 = bitcast<f32>(r4i.z) + bitcast<f32>(r4i.z);
    r0i.z = bitcast<i32>(t635);
    // 927: mul r15.xyz, r20.xyzx, r0.z
    let t636 = r20.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r15i.x = bitcast<i32>(t636.x);
    r15i.y = bitcast<i32>(t636.y);
    r15i.z = bitcast<i32>(t636.z);
    // 928: movc_sat r4.xyz, r4.x, r9.xyzx, r15.xyzx
    let t637 = saturate(select(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r9i.x), r9.y, r9.z), (r4i.xxx != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t637.x);
    r4i.y = bitcast<i32>(t637.y);
    r4i.z = bitcast<i32>(t637.z);
    // 929: mad r4.xyz, r6.xyzx, r8.xyzx, r4.xyzx
    let t638 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t638.x);
    r4i.y = bitcast<i32>(t638.y);
    r4i.z = bitcast<i32>(t638.z);
    // 930: add r4.xyz, r4.xyzx, r12.yzwy
    let t639 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.z), bitcast<f32>(r12i.w));
    r4i.x = bitcast<i32>(t639.x);
    r4i.y = bitcast<i32>(t639.y);
    r4i.z = bitcast<i32>(t639.z);
    // 931: min r0.z, r13.x, l(1.00000000e+00)
    let t640 = min(bitcast<f32>(r13i.x), 1.0);
    r0i.z = bitcast<i32>(t640);
    // 932: max r0.z, r0.z, l(9.80000019e-01)
    let t641 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t641);
    // 933: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t642 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t642.x);
    r4i.y = bitcast<i32>(t642.y);
    r4i.z = bitcast<i32>(t642.z);
    // 934: min r4.xyz, r0.z, r4.xyzx
    let t643 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = bitcast<i32>(t643.x);
    r4i.y = bitcast<i32>(t643.y);
    r4i.z = bitcast<i32>(t643.z);
    // 935: mad r6.xyz, r5.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r10.xyzx
    let t644 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r10.xyz;
    r6i.x = bitcast<i32>(t644.x);
    r6i.y = bitcast<i32>(t644.y);
    r6i.z = bitcast<i32>(t644.z);
    // 936: dp3 r0.z, r6.xyzx, r6.xyzx
    let t645 = dot(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)), vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)));
    r0i.z = bitcast<i32>(t645);
    // 937: max r0.z, r0.z, l(1.17549435e-38)
    let t646 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t646);
    // 938: rsq r0.z, r0.z
    let t647 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t647);
    // 939: mul r6.xyz, r0.z, r6.xyzx
    let t648 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t648.x);
    r6i.y = bitcast<i32>(t648.y);
    r6i.z = bitcast<i32>(t648.z);
    // 940: dp3 r0.z, -r6.xyzx, r1.xyzx
    let t649 = dot((-vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z))), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t649);
    // 941: dp3 r1.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t650 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t650);
    // 942: add r6.xyz, r1.w, -cb0[7].xyzx
    let t651 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + (-ac_light_color().xyz);
    r6i.x = bitcast<i32>(t651.x);
    r6i.y = bitcast<i32>(t651.y);
    r6i.z = bitcast<i32>(t651.z);
    // 943: mad_sat r6.xyz, r6.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t652 = saturate(vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r6i.x = bitcast<i32>(t652.x);
    r6i.y = bitcast<i32>(t652.y);
    r6i.z = bitcast<i32>(t652.z);
    // 944: mad r3.xyz, r3.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t653 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r3i.x = bitcast<i32>(t653.x);
    r3i.y = bitcast<i32>(t653.y);
    r3i.z = bitcast<i32>(t653.z);
    // 945: dp3 r1.w, r3.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t654 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t654);
    // 946: add r8.xyz, -r3.xyzx, r1.w
    let t655 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r8i.x = bitcast<i32>(t655.x);
    r8i.y = bitcast<i32>(t655.y);
    r8i.z = bitcast<i32>(t655.z);
    // 947: add_sat r3.xyz, r3.xyzx, -r8.xyzx
    let t656 = saturate(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))));
    r3i.x = bitcast<i32>(t656.x);
    r3i.y = bitcast<i32>(t656.y);
    r3i.z = bitcast<i32>(t656.z);
    // 948: dp3 r1.w, v9.xyzx, r1.xyzx
    let t657 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t657);
    // 949: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t658 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t658);
    // 950: mul r0.z, r0.z, cb4[19].w
    let t659 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t659);
    // 951: mul r6.xyz, r6.xyzx, r0.z
    let t660 = vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r6i.x = bitcast<i32>(t660.x);
    r6i.y = bitcast<i32>(t660.y);
    r6i.z = bitcast<i32>(t660.z);
    // 952: mul r3.xyz, r3.xyzx, r6.xyzx
    let t661 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r3i.x = bitcast<i32>(t661.x);
    r3i.y = bitcast<i32>(t661.y);
    r3i.z = bitcast<i32>(t661.z);
    // 953: max r0.z, r11.y, r1.w
    let t662 = max(r11.y, bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t662);
    // 954: add r0.z, r0.z, l(5.00000000e-01)
    let t663 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t663);
    // 955: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t664 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t664);
    // 956: mul r0.z, r0.z, r12.x
    let t665 = bitcast<f32>(r0i.z) * r12.x;
    r0i.z = bitcast<i32>(t665);
    // 957: mad r3.xyz, r3.xyzx, r0.z, r4.xyzx
    let t666 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t666.x);
    r3i.y = bitcast<i32>(t666.y);
    r3i.z = bitcast<i32>(t666.z);
    // 958: mad r0.z, cb4[19].x, l(8.00000012e-01), l(2.00000003e-01)
    let t667 = m.ext[19].x * 0.8 + 0.2;
    r0i.z = bitcast<i32>(t667);
    // 959: add r4.xyz, -r2.xyzx, cb4[16].xyzx
    let t668 = (-r2.xyz) + m.ext[16].xyz;
    r4i.x = bitcast<i32>(t668.x);
    r4i.y = bitcast<i32>(t668.y);
    r4i.z = bitcast<i32>(t668.z);
    // 960: mad r4.xyz, r0.z, r4.xyzx, r2.xyzx
    let t669 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r2.xyz;
    r4i.x = bitcast<i32>(t669.x);
    r4i.y = bitcast<i32>(t669.y);
    r4i.z = bitcast<i32>(t669.z);
    // 961: max r4.xyz, r4.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t670 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r4i.x = bitcast<i32>(t670.x);
    r4i.y = bitcast<i32>(t670.y);
    r4i.z = bitcast<i32>(t670.z);
    // 962: min r4.xyz, r4.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t671 = min(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r4i.x = bitcast<i32>(t671.x);
    r4i.y = bitcast<i32>(t671.y);
    r4i.z = bitcast<i32>(t671.z);
    // 963: add r6.xyz, r3.xyzx, -r4.xyzx
    let t672 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r6i.x = bitcast<i32>(t672.x);
    r6i.y = bitcast<i32>(t672.y);
    r6i.z = bitcast<i32>(t672.z);
    // 964: mad r6.xyz, r4.w, r6.xyzx, r4.xyzx
    let t673 = r4.www * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r6i.x = bitcast<i32>(t673.x);
    r6i.y = bitcast<i32>(t673.y);
    r6i.z = bitcast<i32>(t673.z);
    // 965: add r6.xyz, -r3.xyzx, r6.xyzx
    let t674 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z));
    r6i.x = bitcast<i32>(t674.x);
    r6i.y = bitcast<i32>(t674.y);
    r6i.z = bitcast<i32>(t674.z);
    // 966: mad r3.xyz, cb4[19].y, r6.xyzx, r3.xyzx
    let t675 = m.ext[19].yyy * vec3<f32>(bitcast<f32>(r6i.x), bitcast<f32>(r6i.y), bitcast<f32>(r6i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t675.x);
    r3i.y = bitcast<i32>(t675.y);
    r3i.z = bitcast<i32>(t675.z);
    // 967: mad r4.xyz, r11.x, r4.xyzx, -r3.xyzx
    let t676 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r4i.x = bitcast<i32>(t676.x);
    r4i.y = bitcast<i32>(t676.y);
    r4i.z = bitcast<i32>(t676.z);
    // 968: mad r3.xyz, r11.x, r4.xyzx, r3.xyzx
    let t677 = r11.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t677.x);
    r3i.y = bitcast<i32>(t677.y);
    r3i.z = bitcast<i32>(t677.z);
    // 969: mul r0.z, r16.w, r16.w
    let t678 = r16.w * r16.w;
    r0i.z = bitcast<i32>(t678);
    // 970: mul r0.z, r0.z, r13.y
    let t679 = bitcast<f32>(r0i.z) * bitcast<f32>(r13i.y);
    r0i.z = bitcast<i32>(t679);
    // 971: mul r0.z, r0.z, cb4[21].y
    let t680 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t680);
    // 972: mad r1.xyz, cb0[6].xyzx, r7.x, r1.xyzx
    let t681 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r7i.x), bitcast<f32>(r7i.x), bitcast<f32>(r7i.x)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t681.x);
    r1i.y = bitcast<i32>(t681.y);
    r1i.z = bitcast<i32>(t681.z);
    // 973: dp3 r1.w, r1.xyzx, r1.xyzx
    let t682 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t682);
    // 974: rsq r1.w, r1.w
    let t683 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t683);
    // 975: mul r1.xyz, r1.w, r1.xyzx
    let t684 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t684.x);
    r1i.y = bitcast<i32>(t684.y);
    r1i.z = bitcast<i32>(t684.z);
    // 976: dp3 r1.x, r1.xyzx, r5.xyzx
    let t685 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r1i.x = bitcast<i32>(t685);
    // 977: add r1.x, r1.x, l(1.00000000e+00)
    let t686 = bitcast<f32>(r1i.x) + 1.0;
    r1i.x = bitcast<i32>(t686);
    // 978: mul r1.x, r1.x, l(5.00000000e-01)
    let t687 = bitcast<f32>(r1i.x) * 0.5;
    r1i.x = bitcast<i32>(t687);
    // 979: mad r1.y, cb4[18].w, l(2.50000000e-01), l(7.50000000e-01)
    let t688 = m.ext[18].w * 0.25 + 0.75;
    r1i.y = bitcast<i32>(t688);
    // 980: mov_sat r4.xyz, cb0[7].xyzx
    let t689 = saturate(ac_light_color().xyz);
    r4i.x = bitcast<i32>(t689.x);
    r4i.y = bitcast<i32>(t689.y);
    r4i.z = bitcast<i32>(t689.z);
    // 981: mul r5.xyz, r0.z, r4.xyzx
    let t690 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t690.x);
    r5i.y = bitcast<i32>(t690.y);
    r5i.z = bitcast<i32>(t690.z);
    // 982: mul r5.xyz, r5.xyzx, cb4[21].y
    let t691 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * m.ext[21].yyy;
    r5i.x = bitcast<i32>(t691.x);
    r5i.y = bitcast<i32>(t691.y);
    r5i.z = bitcast<i32>(t691.z);
    // 983: mul r0.z, r11.z, l(5.12000000e+02)
    let t692 = r11.z * 512.0;
    r0i.z = bitcast<i32>(t692);
    // 984: log r1.x, |r1.x|
    let t693 = log2(abs(bitcast<f32>(r1i.x)));
    r1i.x = bitcast<i32>(t693);
    // 985: mul r0.z, r0.z, r1.x
    let t694 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t694);
    // 986: exp r0.z, r0.z
    let t695 = exp2(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t695);
    // 987: mul r0.z, r0.z, cb4[21].y
    let t696 = bitcast<f32>(r0i.z) * m.ext[21].y;
    r0i.z = bitcast<i32>(t696);
    // 988: mul r0.z, r0.z, l(3.00000000e+00)
    let t697 = bitcast<f32>(r0i.z) * 3.0;
    r0i.z = bitcast<i32>(t697);
    // 989: mul r1.xzw, r4.xxyz, r0.z
    let t698 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t698.x);
    r1i.z = bitcast<i32>(t698.y);
    r1i.w = bitcast<i32>(t698.z);
    // 990: mul_sat r1.xzw, r7.w, r1.xxzw
    let t699 = saturate(r7.www * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t699.x);
    r1i.z = bitcast<i32>(t699.y);
    r1i.w = bitcast<i32>(t699.z);
    // 991: mad_sat r1.xzw, r5.xxyz, r7.w, r1.xxzw
    let t700 = saturate(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r7.www + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t700.x);
    r1i.z = bitcast<i32>(t700.y);
    r1i.w = bitcast<i32>(t700.z);
    // 992: add r0.z, -r1.y, l(1.00000000e+00)
    let t701 = (-bitcast<f32>(r1i.y)) + 1.0;
    r0i.z = bitcast<i32>(t701);
    // 993: add r4.x, -r0.z, r8.w
    let t702 = (-bitcast<f32>(r0i.z)) + r8.w;
    r4i.x = bitcast<i32>(t702);
    // 994: mul r4.x, r4.x, cb4[18].w
    let t703 = bitcast<f32>(r4i.x) * m.ext[18].w;
    r4i.x = bitcast<i32>(t703);
    // 995: add r0.z, -r0.z, r1.y
    let t704 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t704);
    // 996: div r0.z, r4.x, r0.z
    let t705 = bitcast<f32>(r4i.x) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t705);
    // 997: add r0.z, -r0.z, l(1.00000000e+00)
    let t706 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t706);
    // 998: mul r1.xyz, r0.z, r1.xzwx
    let t707 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t707.x);
    r1i.y = bitcast<i32>(t707.y);
    r1i.z = bitcast<i32>(t707.z);
    // 999: mad r1.xyz, r1.xyzx, r14.x, r3.xyzx
    let t708 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t708.x);
    r1i.y = bitcast<i32>(t708.y);
    r1i.z = bitcast<i32>(t708.z);
    // 1000: add r2.xyz, -r1.xyzx, r2.xyzx
    let t709 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r2.xyz;
    r2.x = t709.x;
    r2.y = t709.y;
    r2.z = t709.z;
    // 1001: mad o0.xyz, cb4[18].z, r2.xyzx, r1.xyzx
    let t710 = m.ext[18].zzz * r2.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t710.x;
    o0.y = t710.y;
    o0.z = t710.z;
    // 1002: mul r0.xz, r0.xxyx, cb0[22].xxyx
    let t711 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t711.x);
    r0i.z = bitcast<i32>(t711.y);
    // 1003: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1004: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t712 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t712);
    // 1005: movc r0.y, r1.x, r0.y, r0.z
    r0i.y = select(r0i.z, r0i.y, (r1i.x != i32(0i)));
    // 1006: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t713 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t713.x);
    r0i.y = bitcast<i32>(t713.y);
    // 1007: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1008: frc r0.x, |r0.x|
    let t714 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t714);
    // 1009: movc r0.x, r0.z, r0.x, -r0.x
    r0i.x = select((-r0i.x), r0i.x, (r0i.z != i32(0i)));
    // 1010: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1011: frc r0.y, |r0.y|
    let t715 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t715);
    // 1012: movc r0.y, r0.z, r0.y, -r0.y
    r0i.y = select((-r0i.y), r0i.y, (r0i.z != i32(0i)));
    // 1013: mul r0.xy, r0.xyxx, l(4.00000000e+00, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t716 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(4.0, 4.0);
    r0i.x = bitcast<i32>(t716.x);
    r0i.y = bitcast<i32>(t716.y);
    // 1014: ftoi r0.xy, r0.xyxx
    let t717 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t717.x;
    r0i.y = t717.y;
    // 1015: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 1016: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 1017: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t718 = 0.0625 * ac_acs_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t718);
    // 1018: mul_sat r0.y, cb4[22].x, l(1.00001001e+00)
    let t719 = saturate(m.ext[22].x * 1.00001);
    r0i.y = bitcast<i32>(t719);
    // 1019: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1020: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 1021: sample_l_indexable(texture2d) r0.z, v5.xyxx, t4.xywz, s5, cb4[22].w
    let t720 = ac_sample_level(main_tex, 0u, v5.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r0i.z = bitcast<i32>(t720);
    // 1022: add r0.w, -r0.w, l(1.00000000e+00)
    let t721 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t721);
    // 1023: mul r0.w, r0.w, cb4[23].z
    let t722 = bitcast<f32>(r0i.w) * m.ext[23].z;
    r0i.w = bitcast<i32>(t722);
    // 1024: sqrt r0.w, r0.w
    let t723 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t723);
    // 1025: add_sat r0.w, r0.w, cb4[19].z
    let t724 = saturate(bitcast<f32>(r0i.w) + m.ext[19].z);
    r0i.w = bitcast<i32>(t724);
    // 1026: mad r1.x, r14.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t725 = bitcast<f32>(r14i.z) * -0.06666667 + 1.0;
    r1i.x = bitcast<i32>(t725);
    // 1027: max r1.x, r1.x, l(0.00000000e+00)
    let t726 = max(bitcast<f32>(r1i.x), 0.0);
    r1i.x = bitcast<i32>(t726);
    // 1028: mul r0.w, r0.w, r1.x
    let t727 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t727);
    // 1029: mul r1.x, r0.w, l(1.00000005e-03)
    let t728 = bitcast<f32>(r0i.w) * 0.001;
    r1i.x = bitcast<i32>(t728);
    // 1030: mov r1.y, l(0)
    r1i.y = 0i;
    // 1031: add r5.xyzw, r1.xyyx, v5.xyxy
    let t729 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.x)) + v5.xyxy;
    r5i.x = bitcast<i32>(t729.x);
    r5i.y = bitcast<i32>(t729.y);
    r5i.z = bitcast<i32>(t729.z);
    r5.w = t729.w;
    // 1032: sample_b_indexable(texture2d) r2.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    r2.x = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    // 1033: sample_b_indexable(texture2d) r2.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    // 1034: max r2.x, r2.y, r2.x
    r2.x = max(r2.y, r2.x);
    // 1035: mad r2.yz, r0.w, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), v5.xxyx
    let t730 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.y = t730.x;
    r2.z = t730.y;
    // 1036: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s5, cb4[22].w
    r2.y = ac_sample_bias(main_tex, 0u, r2.yz, vec4<f32>(1.0), m.ext[22].w).w;
    // 1037: mov r1.zw, -r1.x
    let t731 = (-r1i.xx);
    r1i.z = t731.x;
    r1i.w = t731.y;
    // 1038: add r5.xyzw, r1.xzwy, v5.xyxy
    let t732 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.y)) + v5.xyxy;
    r5i.x = bitcast<i32>(t732.x);
    r5i.y = bitcast<i32>(t732.y);
    r5i.z = bitcast<i32>(t732.z);
    r5.w = t732.w;
    // 1039: sample_b_indexable(texture2d) r1.z, r5.xyxx, t4.xywz, s5, cb4[22].w
    let t733 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.z = bitcast<i32>(t733);
    // 1040: max r1.z, r1.z, r2.y
    let t734 = max(bitcast<f32>(r1i.z), r2.y);
    r1i.z = bitcast<i32>(t734);
    // 1041: max r1.z, r1.z, r2.x
    let t735 = max(bitcast<f32>(r1i.z), r2.x);
    r1i.z = bitcast<i32>(t735);
    // 1042: sample_b_indexable(texture2d) r1.w, r5.zwzz, t4.xyzw, s5, cb4[22].w
    let t736 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t736);
    // 1043: mad r5.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v5.xyxy
    let t737 = vec4<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v5.xyxy;
    r5i.x = bitcast<i32>(t737.x);
    r5i.y = bitcast<i32>(t737.y);
    r5i.z = bitcast<i32>(t737.z);
    r5.w = t737.w;
    // 1044: sample_b_indexable(texture2d) r1.x, r5.xyxx, t4.wxyz, s5, cb4[22].w
    let t738 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.x = bitcast<i32>(t738);
    // 1045: max r1.x, r1.x, r1.w
    let t739 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t739);
    // 1046: sample_b_indexable(texture2d) r1.y, r5.zwzz, t4.xwyz, s5, cb4[22].w
    let t740 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.y = bitcast<i32>(t740);
    // 1047: mad r2.xy, -r0.w, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v5.xyxx
    let t741 = (-vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w))) * vec2<f32>(0.001, 0.001) + v5.xy;
    r2.x = t741.x;
    r2.y = t741.y;
    // 1048: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s5, cb4[22].w
    let t742 = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t742);
    // 1049: max r1.y, r1.w, r1.y
    let t743 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t743);
    // 1050: max r1.x, r1.y, r1.x
    let t744 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t744);
    // 1051: max r1.x, r1.x, r1.z
    let t745 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t745);
    // 1052: max r1.x, r0.z, r1.x
    let t746 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t746);
    // 1053: add r1.x, r1.x, l(-3.00000012e-01)
    let t747 = bitcast<f32>(r1i.x) + -0.3;
    r1i.x = bitcast<i32>(t747);
    // 1054: mul_sat r1.x, r1.x, l(2.50000000e+00)
    let t748 = saturate(bitcast<f32>(r1i.x) * 2.5);
    r1i.x = bitcast<i32>(t748);
    // 1055: add r0.w, r0.w, r0.w
    let t749 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t749);
    // 1056: min r0.w, r0.w, l(1.00000000e+00)
    let t750 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t750);
    // 1057: add r1.x, -r0.z, r1.x
    let t751 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t751);
    // 1058: mad r0.z, r0.w, r1.x, r0.z
    let t752 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t752);
    // 1059: mad r0.z, -r2.w, r3.w, r0.z
    let t753 = (-bitcast<f32>(r2i.w)) * r3.w + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t753);
    // 1060: mad r0.z, cb4[19].y, r0.z, r4.w
    let t754 = m.ext[19].y * bitcast<f32>(r0i.z) + r4.w;
    r0i.z = bitcast<i32>(t754);
    // 1061: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t755 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t755);
    // 1062: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1063: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 1064: add r0.x, -r0.z, r0.x
    let t756 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t756);
    // 1065: mad r0.x, cb4[20].x, r0.x, r0.z
    let t757 = m.ext[20].x * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t757);
    // 1066: min r0.x, r0.x, r0.z
    let t758 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t758);
    // 1067: mul r0.x, r0.x, cb4[20].y
    let t759 = bitcast<f32>(r0i.x) * m.ext[20].y;
    r0i.x = bitcast<i32>(t759);
    // 1068: min r0.x, r0.x, r0.y
    let t760 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t760);
    // 1069: max r0.y, cb4[20].w, l(1.09999999e-02)
    let t761 = max(m.ext[20].w, 0.011);
    r0i.y = bitcast<i32>(t761);
    // 1070: min r0.y, r0.y, l(1.00000000e+00)
    let t762 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t762);
    // 1071: add r0.z, r0.x, l(-8.99999961e-03)
    let t763 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t763);
    // 1072: round_pi r0.z, r0.z
    let t764 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t764);
    // 1073: min r0.x, r0.z, r0.x
    let t765 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t765);
    // 1074: add r0.y, -r0.y, r0.x
    let t766 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t766);
    // 1075: lt r0.y, r0.y, l(0.00000000e+00)
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) < 0.0);
    // 1076: discard_nz r0.y
    if (r0i.y != 0i) { discard; }
    // 1077: mov o0.w, r0.x
    let t767 = bitcast<f32>(r0i.x);
    o0.w = t767;
    // 1078: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_acs(i, front, shadow_mask(i));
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
    let w = (1.0 - ac_sample_level(line_tex, 3u, v.uv0 * sd.xy + sd.zw, vec4<f32>(0.0, 0.0, 0.0, 1.0), 0.0).b) * lw * 0.006;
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
    let t10 = sin(bitcast<f32>(r0i.w));
    r1i.x = bitcast<i32>(t10);
    let t11 = cos(bitcast<f32>(r0i.w));
    r2i.x = bitcast<i32>(t11);
    // 64: mov r3.z, r1.x
    r3i.z = r1i.x;
    // 65: mov r3.y, r2.x
    r3i.y = r2i.x;
    // 66: mov r3.x, -r1.x
    r3i.x = (-r1i.x);
    // 67: dp2 r1.y, r0.xyxx, r3.xyxx
    let t12 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r1i.y = bitcast<i32>(t12);
    // 68: dp2 r1.x, r0.xyxx, r3.yzyy
    let t13 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t13);
    // 69: add r0.xy, r1.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t14 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(0.5, 0.5);
    r0.x = t14.x;
    r0i.y = bitcast<i32>(t14.y);
    // 70: mov_sat r1.xy, r0.xyxx
    let t15 = saturate(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r1i.x = bitcast<i32>(t15.x);
    r1i.y = bitcast<i32>(t15.y);
    // 71: frc r1.xy, r1.xyxx
    let t16 = fract(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)));
    r1i.x = bitcast<i32>(t16.x);
    r1i.y = bitcast<i32>(t16.y);
    // 72: add r1.xy, -r0.xyxx, r1.xyxx
    let t17 = (-vec2<f32>(r0.x, bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t17.x);
    r1i.y = bitcast<i32>(t17.y);
    // 73: mad r0.xy, cb2[28].x, r1.xyxx, r0.xyxx
    let t18 = m.over1.xx * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t18.x;
    r0i.y = bitcast<i32>(t18.y);
    // 74: sample_indexable(texture2d) r1.xyzw, r0.xyxx, t2.xyzw, s3
    let t19 = ac_sample(over6_tex, 10u, vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r1i.x = bitcast<i32>(t19.x);
    r1i.y = bitcast<i32>(t19.y);
    r1.z = t19.z;
    r1i.w = bitcast<i32>(t19.w);
    // 75: round_pi r0.xy, r0.xyxx
    let t20 = ceil(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r0.x = t20.x;
    r0i.y = bitcast<i32>(t20.y);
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
    let t21 = (-vec2<f32>(r1.z, bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.y), r1.z);
    r2i.x = bitcast<i32>(t21.x);
    r2i.y = bitcast<i32>(t21.y);
    // 83: mad r2.xy, r0.y, r2.xyxx, r1.zyzz
    let t22 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(r1.z, bitcast<f32>(r1i.y));
    r2i.x = bitcast<i32>(t22.x);
    r2i.y = bitcast<i32>(t22.y);
    // 84: ge r0.y, r1.x, r2.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r2i.x));
    // 85: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 86: mov r2.z, r1.x
    r2i.z = r1i.x;
    // 87: add r3.xyz, -r2.xyzx, r2.zyxz
    let t23 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r3i.x = bitcast<i32>(t23.x);
    r3i.y = bitcast<i32>(t23.y);
    r3i.z = bitcast<i32>(t23.z);
    // 88: mad r2.xyz, r0.y, r3.xyzx, r2.xyzx
    let t24 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t24.x);
    r2i.y = bitcast<i32>(t24.y);
    r2i.z = bitcast<i32>(t24.z);
    // 89: min r0.y, r2.y, r2.z
    let t25 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0i.y = bitcast<i32>(t25);
    // 90: add r0.y, -r0.y, r2.x
    let t26 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r2i.x);
    r0i.y = bitcast<i32>(t26);
    // 91: add r0.w, r2.x, l(1.00000001e-10)
    let t27 = bitcast<f32>(r2i.x) + 1.0e-10;
    r0i.w = bitcast<i32>(t27);
    // 92: div r0.y, r0.y, r0.w
    let t28 = bitcast<f32>(r0i.y) / bitcast<f32>(r0i.w);
    r0i.y = bitcast<i32>(t28);
    // 93: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t29 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t29);
    // 94: mul r0.y, r0.y, cb2[6].w
    let t30 = bitcast<f32>(r0i.y) * m.ext[6].w;
    r0i.y = bitcast<i32>(t30);
    // 95: mad r2.xy, v4.xyxx, cb2[8].xyxx, cb2[8].zwzz
    let t31 = v4.xy * m.ext[8].xy + m.ext[8].zw;
    r2i.x = bitcast<i32>(t31.x);
    r2i.y = bitcast<i32>(t31.y);
    // 96: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t1.xyzw, s2
    let t32 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r2i.x = bitcast<i32>(t32.x);
    r2i.y = bitcast<i32>(t32.y);
    r2i.z = bitcast<i32>(t32.z);
    r2i.w = bitcast<i32>(t32.w);
    // 97: lt r0.w, r2.w, l(5.00000000e-01)
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) < 0.5);
    // 98: movc r0.w, r0.w, l(0), l(1.00000000e+00)
    r0i.w = select(bitcast<i32>(1.0), 0i, (r0i.w != i32(0i)));
    // 99: mul r0.x, r0.w, r0.x
    r0.x = bitcast<f32>(r0i.w) * r0.x;
    // 100: mul r0.y, r0.x, r0.y
    let t33 = r0.x * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t33);
    // 101: mul r0.x, r0.x, cb2[6].w
    r0.x = r0.x * m.ext[6].w;
    // 102: mad r3.xyz, cb2[6].xyzx, r1.xyzx, -cb2[7].xyzx
    let t34 = m.ext[6].xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + (-m.ext[7].xyz);
    r3i.x = bitcast<i32>(t34.x);
    r3i.y = bitcast<i32>(t34.y);
    r3i.z = bitcast<i32>(t34.z);
    // 103: mad r3.xyz, r0.x, r3.xyzx, cb2[7].xyzx
    let t35 = r0.xxx * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + m.ext[7].xyz;
    r3i.x = bitcast<i32>(t35.x);
    r3i.y = bitcast<i32>(t35.y);
    r3i.z = bitcast<i32>(t35.z);
    // 104: add r1.xyz, r1.xyzx, -r3.xyzx
    let t36 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t36.x);
    r1i.y = bitcast<i32>(t36.y);
    r1.z = t36.z;
    // 105: mad r1.xyz, r0.y, r1.xyzx, r3.xyzx
    let t37 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r1i.x = bitcast<i32>(t37.x);
    r1i.y = bitcast<i32>(t37.y);
    r1.z = t37.z;
    // 106: mov r0.x, cb2[25].w
    r0.x = m.color2.w;
    // 107: mov r0.y, cb2[26].x
    r0i.y = bitcast<i32>(m.color3.x);
    // 108: add r0.xy, r0.xyxx, r0.xyxx
    let t38 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t38.x;
    r0i.y = bitcast<i32>(t38.y);
    // 109: mul r3.x, cb2[24].z, cb2[24].y
    let t39 = m.color1.z * m.color1.y;
    r3i.x = bitcast<i32>(t39);
    // 110: mul r3.y, cb2[24].w, cb2[25].x
    let t40 = m.color1.w * m.color2.x;
    r3i.y = bitcast<i32>(t40);
    // 111: mad r3.xy, r3.xyxx, r0.z, cb2[25].y
    let t41 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * r0.zz + m.color2.yy;
    r3i.x = bitcast<i32>(t41.x);
    r3i.y = bitcast<i32>(t41.y);
    // 112: mad r0.xy, v4.xyxx, r3.xyxx, r0.xyxx
    let t42 = v4.xy * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t42.x;
    r0i.y = bitcast<i32>(t42.y);
    // 113: add r0.xy, r0.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t43 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) + vec2<f32>(-1.0, -1.0);
    r0.x = t43.x;
    r0i.y = bitcast<i32>(t43.y);
    // 114: mad r0.xy, r3.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r0.xyxx
    let t44 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t44.x;
    r0i.y = bitcast<i32>(t44.y);
    // 115: add r1.w, cb2[26].y, l(-5.00000000e-01)
    let t45 = m.color3.y + -0.5;
    r1i.w = bitcast<i32>(t45);
    // 116: mul r1.w, r1.w, l(6.28318548e+00)
    let t46 = bitcast<f32>(r1i.w) * 6.2831855;
    r1i.w = bitcast<i32>(t46);
    // 117: sincos r3.x, r4.x, r1.w
    let t47 = sin(bitcast<f32>(r1i.w));
    r3i.x = bitcast<i32>(t47);
    let t48 = cos(bitcast<f32>(r1i.w));
    r4i.x = bitcast<i32>(t48);
    // 118: mov r5.z, r3.x
    r5i.z = r3i.x;
    // 119: mov r5.y, r4.x
    r5i.y = r4i.x;
    // 120: mov r5.x, -r3.x
    r5i.x = (-r3i.x);
    // 121: dp2 r3.y, r0.xyxx, r5.xyxx
    let t49 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r3i.y = bitcast<i32>(t49);
    // 122: dp2 r3.x, r0.xyxx, r5.yzyy
    let t50 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r3i.x = bitcast<i32>(t50);
    // 123: add r0.xy, r3.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t51 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(0.5, 0.5);
    r0.x = t51.x;
    r0i.y = bitcast<i32>(t51.y);
    // 124: mov_sat r3.xy, r0.xyxx
    let t52 = saturate(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r3i.x = bitcast<i32>(t52.x);
    r3i.y = bitcast<i32>(t52.y);
    // 125: frc r3.xy, r3.xyxx
    let t53 = fract(vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)));
    r3i.x = bitcast<i32>(t53.x);
    r3i.y = bitcast<i32>(t53.y);
    // 126: add r3.xy, -r0.xyxx, r3.xyxx
    let t54 = (-vec2<f32>(r0.x, bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y));
    r3i.x = bitcast<i32>(t54.x);
    r3i.y = bitcast<i32>(t54.y);
    // 127: mad r0.xy, cb2[26].z, r3.xyxx, r0.xyxx
    let t55 = m.color3.zz * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t55.x;
    r0i.y = bitcast<i32>(t55.y);
    // 128: sample_indexable(texture2d) r3.xyzw, r0.xyxx, t0.xyzw, s1
    let t56 = ac_sample(over5_tex, 9u, vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r3i.x = bitcast<i32>(t56.x);
    r3i.y = bitcast<i32>(t56.y);
    r3i.z = bitcast<i32>(t56.z);
    r3.w = t56.w;
    // 129: round_pi r0.xy, r0.xyxx
    let t57 = ceil(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r0.x = t57.x;
    r0i.y = bitcast<i32>(t57.y);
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
    let t58 = (-vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r4i.x = bitcast<i32>(t58.x);
    r4i.y = bitcast<i32>(t58.y);
    // 138: mad r4.xy, r0.y, r4.xyxx, r3.zyzz
    let t59 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r4i.x = bitcast<i32>(t59.x);
    r4i.y = bitcast<i32>(t59.y);
    // 139: ge r0.y, r3.x, r4.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r4i.x));
    // 140: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 141: mov r4.z, r3.x
    r4i.z = r3i.x;
    // 142: add r5.xyz, -r4.xyzx, r4.zyxz
    let t60 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r5i.x = bitcast<i32>(t60.x);
    r5i.y = bitcast<i32>(t60.y);
    r5i.z = bitcast<i32>(t60.z);
    // 143: mad r4.xyz, r0.y, r5.xyzx, r4.xyzx
    let t61 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t61.x);
    r4i.y = bitcast<i32>(t61.y);
    r4i.z = bitcast<i32>(t61.z);
    // 144: min r0.y, r4.y, r4.z
    let t62 = min(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.y = bitcast<i32>(t62);
    // 145: add r0.y, -r0.y, r4.x
    let t63 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r4i.x);
    r0i.y = bitcast<i32>(t63);
    // 146: add r1.w, r4.x, l(1.00000001e-10)
    let t64 = bitcast<f32>(r4i.x) + 1.0e-10;
    r1i.w = bitcast<i32>(t64);
    // 147: div r0.y, r0.y, r1.w
    let t65 = bitcast<f32>(r0i.y) / bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t65);
    // 148: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t66 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t66);
    // 149: mul r0.y, r0.y, cb2[12].w
    let t67 = bitcast<f32>(r0i.y) * m.ext[12].w;
    r0i.y = bitcast<i32>(t67);
    // 150: mul r0.y, r0.x, r0.y
    let t68 = r0.x * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t68);
    // 151: mul r0.x, r0.x, cb2[12].w
    r0.x = r0.x * m.ext[12].w;
    // 152: mad r4.xyz, cb2[12].xyzx, r3.xyzx, -cb2[13].xyzx
    let t69 = m.ext[12].xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[13].xyz);
    r4i.x = bitcast<i32>(t69.x);
    r4i.y = bitcast<i32>(t69.y);
    r4i.z = bitcast<i32>(t69.z);
    // 153: mad r4.xyz, r0.x, r4.xyzx, cb2[13].xyzx
    let t70 = r0.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + m.ext[13].xyz;
    r4i.x = bitcast<i32>(t70.x);
    r4i.y = bitcast<i32>(t70.y);
    r4i.z = bitcast<i32>(t70.z);
    // 154: add r3.xyz, r3.xyzx, -r4.xyzx
    let t71 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r3i.x = bitcast<i32>(t71.x);
    r3i.y = bitcast<i32>(t71.y);
    r3i.z = bitcast<i32>(t71.z);
    // 155: mad r3.xyz, r0.y, r3.xyzx, r4.xyzx
    let t72 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t72.x);
    r3i.y = bitcast<i32>(t72.y);
    r3i.z = bitcast<i32>(t72.z);
    // 156: add r3.xyz, r3.xyzx, -cb2[14].xyzx
    let t73 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[14].xyz);
    r3i.x = bitcast<i32>(t73.x);
    r3i.y = bitcast<i32>(t73.y);
    r3i.z = bitcast<i32>(t73.z);
    // 157: add r3.w, cb2[13].w, -cb2[14].w
    r3.w = m.ext[13].w + (-m.ext[14].w);
    // 158: mad r3.xyzw, r2.x, r3.xyzw, cb2[14].xyzw
    let t74 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w) + m.ext[14].xyzw;
    r3i.x = bitcast<i32>(t74.x);
    r3i.y = bitcast<i32>(t74.y);
    r3i.z = bitcast<i32>(t74.z);
    r3.w = t74.w;
    // 159: add r1.xyz, r1.xyzx, -r3.xyzx
    let t75 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r1i.x = bitcast<i32>(t75.x);
    r1i.y = bitcast<i32>(t75.y);
    r1.z = t75.z;
    // 160: add r1.w, -r3.w, cb2[7].w
    let t76 = (-r3.w) + m.ext[7].w;
    r1i.w = bitcast<i32>(t76);
    // 161: mad r1.xyzw, r2.y, r1.xyzw, r3.xyzw
    let t77 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z, bitcast<f32>(r1i.w)) + vec4<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z), r3.w);
    r1i.x = bitcast<i32>(t77.x);
    r1i.y = bitcast<i32>(t77.y);
    r1.z = t77.z;
    r1i.w = bitcast<i32>(t77.w);
    // 162: mul r0.xy, cb2[24].ywyy, cb2[28].yzyy
    let t78 = m.color1.yw * m.over1.yz;
    r0.x = t78.x;
    r0i.y = bitcast<i32>(t78.y);
    // 163: mad r0.xy, r0.xyxx, r0.z, cb2[25].y
    let t79 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) * r0.zz + m.color2.yy;
    r0.x = t79.x;
    r0i.y = bitcast<i32>(t79.y);
    // 164: mov r2.x, cb2[28].w
    r2i.x = bitcast<i32>(m.over1.w);
    // 165: mov r2.y, cb2[29].x
    r2i.y = bitcast<i32>(m.over2.x);
    // 166: add r2.xy, r2.xyxx, r2.xyxx
    let t80 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t80.x);
    r2i.y = bitcast<i32>(t80.y);
    // 167: mad r2.xy, v4.xyxx, r0.xyxx, r2.xyxx
    let t81 = v4.xy * vec2<f32>(r0.x, bitcast<f32>(r0i.y)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t81.x);
    r2i.y = bitcast<i32>(t81.y);
    // 168: add r2.xy, r2.xyxx, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t82 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(-1.0, -1.0);
    r2i.x = bitcast<i32>(t82.x);
    r2i.y = bitcast<i32>(t82.y);
    // 169: mad r0.xy, r0.xyxx, l(-5.00000000e-01, -5.00000000e-01, 0.00000000e+00, 0.00000000e+00), r2.xyxx
    let t83 = vec2<f32>(r0.x, bitcast<f32>(r0i.y)) * vec2<f32>(-0.5, -0.5) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r0.x = t83.x;
    r0i.y = bitcast<i32>(t83.y);
    // 170: add r0.z, cb2[22].z, l(-5.00000000e-01)
    r0.z = m.ext[22].z + -0.5;
    // 171: mul r0.z, r0.z, l(6.28318548e+00)
    r0.z = r0.z * 6.2831855;
    // 172: sincos r2.x, r3.x, r0.z
    let t84 = sin(r0.z);
    r2i.x = bitcast<i32>(t84);
    let t85 = cos(r0.z);
    r3i.x = bitcast<i32>(t85);
    // 173: mov r4.z, r2.x
    r4i.z = r2i.x;
    // 174: mov r4.y, r3.x
    r4i.y = r3i.x;
    // 175: mov r4.x, -r2.x
    r4i.x = (-r2i.x);
    // 176: dp2 r2.y, r0.xyxx, r4.xyxx
    let t86 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r2i.y = bitcast<i32>(t86);
    // 177: dp2 r2.x, r0.xyxx, r4.yzyy
    let t87 = dot(vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2i.x = bitcast<i32>(t87);
    // 178: add r0.xy, r2.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t88 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(0.5, 0.5);
    r0.x = t88.x;
    r0i.y = bitcast<i32>(t88.y);
    // 179: mov_sat r2.xy, r0.xyxx
    let t89 = saturate(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r2i.x = bitcast<i32>(t89.x);
    r2i.y = bitcast<i32>(t89.y);
    // 180: frc r2.xy, r2.xyxx
    let t90 = fract(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    r2i.x = bitcast<i32>(t90.x);
    r2i.y = bitcast<i32>(t90.y);
    // 181: add r2.xy, -r0.xyxx, r2.xyxx
    let t91 = (-vec2<f32>(r0.x, bitcast<f32>(r0i.y))) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t91.x);
    r2i.y = bitcast<i32>(t91.y);
    // 182: mad r0.xy, cb2[29].z, r2.xyxx, r0.xyxx
    let t92 = m.over2.zz * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + vec2<f32>(r0.x, bitcast<f32>(r0i.y));
    r0.x = t92.x;
    r0i.y = bitcast<i32>(t92.y);
    // 183: sample_indexable(texture2d) r3.xyzw, r0.xyxx, t3.xyzw, s4
    let t93 = ac_sample(over7_tex, 11u, vec2<f32>(r0.x, bitcast<f32>(r0i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r3i.x = bitcast<i32>(t93.x);
    r3i.y = bitcast<i32>(t93.y);
    r3i.z = bitcast<i32>(t93.z);
    r3.w = t93.w;
    // 184: round_pi r0.xy, r0.xyxx
    let t94 = ceil(vec2<f32>(r0.x, bitcast<f32>(r0i.y)));
    r0.x = t94.x;
    r0i.y = bitcast<i32>(t94.y);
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
    let t95 = (-vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y))) + vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r0.z = t95.x;
    r0i.w = bitcast<i32>(t95.y);
    // 193: mad r4.xy, r0.y, r0.zwzz, r3.zyzz
    let t96 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(r0.z, bitcast<f32>(r0i.w)) + vec2<f32>(bitcast<f32>(r3i.z), bitcast<f32>(r3i.y));
    r4i.x = bitcast<i32>(t96.x);
    r4i.y = bitcast<i32>(t96.y);
    // 194: ge r0.y, r3.x, r4.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r3i.x) >= bitcast<f32>(r4i.x));
    // 195: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 196: mov r4.z, r3.x
    r4i.z = r3i.x;
    // 197: add r2.xyw, -r4.xyxz, r4.zyzx
    let t97 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r2i.x = bitcast<i32>(t97.x);
    r2i.y = bitcast<i32>(t97.y);
    r2i.w = bitcast<i32>(t97.z);
    // 198: mad r0.yzw, r0.y, r2.xxyw, r4.xxyz
    let t98 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.y = bitcast<i32>(t98.x);
    r0.z = t98.y;
    r0i.w = bitcast<i32>(t98.z);
    // 199: min r0.z, r0.z, r0.w
    r0.z = min(r0.z, bitcast<f32>(r0i.w));
    // 200: add r0.z, -r0.z, r0.y
    r0.z = (-r0.z) + bitcast<f32>(r0i.y);
    // 201: add r0.y, r0.y, l(1.00000001e-10)
    let t99 = bitcast<f32>(r0i.y) + 1.0e-10;
    r0i.y = bitcast<i32>(t99);
    // 202: div r0.y, r0.z, r0.y
    let t100 = r0.z / bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t100);
    // 203: mad_sat r0.y, r0.y, l(1.00000000e+01), l(-5.00000007e-02)
    let t101 = saturate(bitcast<f32>(r0i.y) * 10.0 + -0.05);
    r0i.y = bitcast<i32>(t101);
    // 204: mul r0.y, r0.y, cb2[4].w
    let t102 = bitcast<f32>(r0i.y) * m.ext[4].w;
    r0i.y = bitcast<i32>(t102);
    // 205: mul r0.y, r0.x, r0.y
    let t103 = r0.x * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t103);
    // 206: mul r0.x, r0.x, cb2[4].w
    r0.x = r0.x * m.ext[4].w;
    // 207: mad r2.xyw, cb2[4].xyxz, r3.xyxz, -cb2[5].xyxz
    let t104 = m.ext[4].xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + (-m.ext[5].xyz);
    r2i.x = bitcast<i32>(t104.x);
    r2i.y = bitcast<i32>(t104.y);
    r2i.w = bitcast<i32>(t104.z);
    // 208: mad r0.xzw, r0.x, r2.xxyw, cb2[5].xxyz
    let t105 = r0.xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)) + m.ext[5].xyz;
    r0.x = t105.x;
    r0.z = t105.y;
    r0i.w = bitcast<i32>(t105.z);
    // 209: add r2.xyw, -r0.xzxw, r3.xyxz
    let t106 = (-vec3<f32>(r0.x, r0.z, bitcast<f32>(r0i.w))) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r2i.x = bitcast<i32>(t106.x);
    r2i.y = bitcast<i32>(t106.y);
    r2i.w = bitcast<i32>(t106.z);
    // 210: mad r0.xyz, r0.y, r2.xywx, r0.xzwx
    let t107 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)) + vec3<f32>(r0.x, r0.z, bitcast<f32>(r0i.w));
    r0.x = t107.x;
    r0i.y = bitcast<i32>(t107.y);
    r0.z = t107.z;
    // 211: add r0.xyz, -r1.xyzx, r0.xyzx
    let t108 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z)) + vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z);
    r0.x = t108.x;
    r0i.y = bitcast<i32>(t108.y);
    r0.z = t108.z;
    // 212: add r0.w, -r1.w, cb2[5].w
    let t109 = (-bitcast<f32>(r1i.w)) + m.ext[5].w;
    r0i.w = bitcast<i32>(t109);
    // 213: mad r0.xyzw, r2.z, r0.xyzw, r1.xyzw
    let t110 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(r0.x, bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) + vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z, bitcast<f32>(r1i.w));
    r0.x = t110.x;
    r0i.y = bitcast<i32>(t110.y);
    r0.z = t110.z;
    r0i.w = bitcast<i32>(t110.w);
    // 214: add r1.xyz, cb0[20].xyzx, -cb1[3].xyzx
    let t111 = vec4<f32>(g.eye.xyz, 0.0).xyz + (-ac_object_to_world(3).xyz);
    r1i.x = bitcast<i32>(t111.x);
    r1i.y = bitcast<i32>(t111.y);
    r1.z = t111.z;
    // 215: dp3 r1.x, r1.xyzx, r1.xyzx
    let t112 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z));
    r1i.x = bitcast<i32>(t112);
    // 216: sqrt r1.x, r1.x
    let t113 = sqrt(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t113);
    // 217: mad r1.x, r1.x, l(-6.66666701e-02), l(1.00000000e+00)
    let t114 = bitcast<f32>(r1i.x) * -0.06666667 + 1.0;
    r1i.x = bitcast<i32>(t114);
    // 218: max r1.x, r1.x, l(0.00000000e+00)
    let t115 = max(bitcast<f32>(r1i.x), 0.0);
    r1i.x = bitcast<i32>(t115);
    // 219: mad r1.yz, v4.xxyx, cb2[15].xxyx, cb2[15].zzwz
    let t116 = v4.xy * m.ext[15].xy + m.ext[15].zw;
    r1i.y = bitcast<i32>(t116.x);
    r1.z = t116.y;
    // 220: sample_indexable(texture2d) r1.yz, r1.yzyy, t10.yxzw, s0
    let t117 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r1i.y), r1.z), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xz;
    r1i.y = bitcast<i32>(t117.x);
    r1.z = t117.y;
    // 221: add r1.z, -r1.z, l(1.00000000e+00)
    r1.z = (-r1.z) + 1.0;
    // 222: mul r1.y, r1.y, cb2[2].w
    let t118 = bitcast<f32>(r1i.y) * m.ext[2].w;
    r1i.y = bitcast<i32>(t118);
    // 223: mul r1.w, r1.z, cb2[23].z
    let t119 = r1.z * m.ext[23].z;
    r1i.w = bitcast<i32>(t119);
    // 224: sqrt r1.w, r1.w
    let t120 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t120);
    // 225: add_sat r1.w, r1.w, cb2[19].z
    let t121 = saturate(bitcast<f32>(r1i.w) + m.ext[19].z);
    r1i.w = bitcast<i32>(t121);
    // 226: mul r1.x, r1.w, r1.x
    let t122 = bitcast<f32>(r1i.w) * bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t122);
    // 227: mad r2.xy, r1.x, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v4.xyxx
    let t123 = vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec2<f32>(0.001, 0.001) + v4.xy;
    r2i.x = bitcast<i32>(t123.x);
    r2i.y = bitcast<i32>(t123.y);
    // 228: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s5, cb2[22].w
    let t124 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r1i.w = bitcast<i32>(t124);
    // 229: mul r2.x, r1.x, l(1.00000005e-03)
    let t125 = bitcast<f32>(r1i.x) * 0.001;
    r2i.x = bitcast<i32>(t125);
    // 230: mov r2.zw, -r2.x
    let t126 = (-r2i.xx);
    r2i.z = t126.x;
    r2i.w = t126.y;
    // 231: mov r2.y, l(0)
    r2i.y = 0i;
    // 232: add r3.xyzw, r2.xzwy, v4.xyxy
    let t127 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + v4.xyxy;
    r3i.x = bitcast<i32>(t127.x);
    r3i.y = bitcast<i32>(t127.y);
    r3i.z = bitcast<i32>(t127.z);
    r3.w = t127.w;
    // 233: sample_b_indexable(texture2d) r2.z, r3.xyxx, t4.xywz, s5, cb2[22].w
    let t128 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.z = bitcast<i32>(t128);
    // 234: sample_b_indexable(texture2d) r2.w, r3.zwzz, t4.xyzw, s5, cb2[22].w
    let t129 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.z), r3.w), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.w = bitcast<i32>(t129);
    // 235: max r1.w, r1.w, r2.z
    let t130 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t130);
    // 236: add r3.xyzw, r2.xyyx, v4.xyxy
    let t131 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + v4.xyxy;
    r3i.x = bitcast<i32>(t131.x);
    r3i.y = bitcast<i32>(t131.y);
    r3i.z = bitcast<i32>(t131.z);
    r3.w = t131.w;
    // 237: mad r4.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), v4.xyxy
    let t132 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + v4.xyxy;
    r4i.x = bitcast<i32>(t132.x);
    r4i.y = bitcast<i32>(t132.y);
    r4i.z = bitcast<i32>(t132.z);
    r4.w = t132.w;
    // 238: sample_b_indexable(texture2d) r2.x, r3.xyxx, t4.wxyz, s5, cb2[22].w
    let t133 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.x = bitcast<i32>(t133);
    // 239: sample_b_indexable(texture2d) r2.y, r3.zwzz, t4.xwyz, s5, cb2[22].w
    let t134 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.z), r3.w), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.y = bitcast<i32>(t134);
    // 240: max r2.x, r2.y, r2.x
    let t135 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t135);
    // 241: max r1.w, r1.w, r2.x
    let t136 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t136);
    // 242: mad r2.xy, -r1.x, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), v4.xyxx
    let t137 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x))) * vec2<f32>(0.001, 0.001) + v4.xy;
    r2i.x = bitcast<i32>(t137.x);
    r2i.y = bitcast<i32>(t137.y);
    // 243: add r1.x, r1.x, r1.x
    let t138 = bitcast<f32>(r1i.x) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t138);
    // 244: min r1.x, r1.x, l(1.00000000e+00)
    let t139 = min(bitcast<f32>(r1i.x), 1.0);
    r1i.x = bitcast<i32>(t139);
    // 245: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s5, cb2[22].w
    let t140 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.x = bitcast<i32>(t140);
    // 246: sample_b_indexable(texture2d) r2.y, r4.zwzz, t4.xwyz, s5, cb2[22].w
    let t141 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.y = bitcast<i32>(t141);
    // 247: sample_b_indexable(texture2d) r2.z, r4.xyxx, t4.xywz, s5, cb2[22].w
    let t142 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(1.0), m.ext[22].w).w;
    r2i.z = bitcast<i32>(t142);
    // 248: max r2.xz, r2.xxzx, r2.yywy
    let t143 = max(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)), vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w)));
    r2i.x = bitcast<i32>(t143.x);
    r2i.z = bitcast<i32>(t143.y);
    // 249: max r2.x, r2.x, r2.z
    let t144 = max(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t144);
    // 250: max r1.w, r1.w, r2.x
    let t145 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t145);
    // 251: sample_l_indexable(texture2d) r2.x, v4.xyxx, t4.wxyz, s5, cb2[22].w
    let t146 = ac_sample_level(main_tex, 0u, v4.xy, vec4<f32>(1.0), m.ext[22].w).w;
    r2i.x = bitcast<i32>(t146);
    // 252: max r1.w, r1.w, r2.x
    let t147 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t147);
    // 253: add r1.w, r1.w, l(-3.00000012e-01)
    let t148 = bitcast<f32>(r1i.w) + -0.3;
    r1i.w = bitcast<i32>(t148);
    // 254: mul_sat r1.w, r1.w, l(2.50000000e+00)
    let t149 = saturate(bitcast<f32>(r1i.w) * 2.5);
    r1i.w = bitcast<i32>(t149);
    // 255: add r1.w, -r2.x, r1.w
    let t150 = (-bitcast<f32>(r2i.x)) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t150);
    // 256: mad r1.x, r1.x, r1.w, r2.x
    let t151 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.w) + bitcast<f32>(r2i.x);
    r1i.x = bitcast<i32>(t151);
    // 257: mad r2.xy, v4.xyxx, cb2[1].xyxx, cb2[1].zwzz
    let t152 = v4.xy * m.ext[1].xy + m.ext[1].zw;
    r2i.x = bitcast<i32>(t152.x);
    r2i.y = bitcast<i32>(t152.y);
    // 258: sample_b_indexable(texture2d) r2.xyzw, r2.xyxx, t4.xyzw, s5, cb2[22].w
    let t153 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].w).xyzw;
    r2i.x = bitcast<i32>(t153.x);
    r2i.y = bitcast<i32>(t153.y);
    r2i.z = bitcast<i32>(t153.z);
    r2i.w = bitcast<i32>(t153.w);
    // 259: mad r1.x, -r0.w, r2.w, r1.x
    let t154 = (-bitcast<f32>(r0i.w)) * bitcast<f32>(r2i.w) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t154);
    // 260: mul r0.xyzw, r0.xyzw, r2.xyzw
    let t155 = vec4<f32>(r0.x, bitcast<f32>(r0i.y), r0.z, bitcast<f32>(r0i.w)) * vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r0.x = t155.x;
    r0i.y = bitcast<i32>(t155.y);
    r0.z = t155.z;
    r0i.w = bitcast<i32>(t155.w);
    // 261: mad r0.w, cb2[19].y, r1.x, r0.w
    let t156 = m.ext[19].y * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t156);
    // 262: mul_sat r1.x, r0.w, l(1.00001001e+00)
    let t157 = saturate(bitcast<f32>(r0i.w) * 1.00001);
    r1i.x = bitcast<i32>(t157);
    // 263: mov r2.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t158 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r2i.x = t158.x;
    r2i.z = t158.y;
    // 264: mov r2.y, cb0[21].x
    r2i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 265: mul r2.xyz, r2.xyzx, v1.xywx
    let t159 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * v1.xyw;
    r2i.x = bitcast<i32>(t159.x);
    r2i.y = bitcast<i32>(t159.y);
    r2i.z = bitcast<i32>(t159.z);
    // 266: mul r2.w, r2.y, l(5.00000000e-01)
    let t160 = bitcast<f32>(r2i.y) * 0.5;
    r2i.w = bitcast<i32>(t160);
    // 267: add r2.xy, r2.z, r2.xwxx
    let t161 = vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t161.x);
    r2i.y = bitcast<i32>(t161.y);
    // 268: div r2.xy, r2.xyxx, v1.w
    let t162 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) / v1.ww;
    r2i.x = bitcast<i32>(t162.x);
    r2i.y = bitcast<i32>(t162.y);
    // 269: mad r1.w, -r2.y, cb0[22].y, cb0[22].y
    let t163 = (-bitcast<f32>(r2i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.w = bitcast<i32>(t163);
    // 270: mul r2.xy, r2.xyxx, cb0[22].xyxx
    let t164 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r2i.x = bitcast<i32>(t164.x);
    r2i.y = bitcast<i32>(t164.y);
    // 271: lt r2.z, cb0[21].x, l(0.00000000e+00)
    r2i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 272: movc r1.w, r2.z, r1.w, r2.y
    r1i.w = select(r2i.y, r1i.w, (r2i.z != i32(0i)));
    // 273: mul r2.x, r2.x, l(2.50000000e-01)
    let t165 = bitcast<f32>(r2i.x) * 0.25;
    r2i.x = bitcast<i32>(t165);
    // 274: mul r1.w, r1.w, l(2.50000000e-01)
    let t166 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t166);
    // 275: ge r2.y, r1.w, -r1.w
    r2i.y = select(i32(0i), i32(-1i), bitcast<f32>(r1i.w) >= (-bitcast<f32>(r1i.w)));
    // 276: frc r1.w, |r1.w|
    let t167 = fract(abs(bitcast<f32>(r1i.w)));
    r1i.w = bitcast<i32>(t167);
    // 277: movc r1.w, r2.y, r1.w, -r1.w
    r1i.w = select((-r1i.w), r1i.w, (r2i.y != i32(0i)));
    // 278: mul r1.w, r1.w, l(4.00000000e+00)
    let t168 = bitcast<f32>(r1i.w) * 4.0;
    r1i.w = bitcast<i32>(t168);
    // 279: ftoi r1.w, r1.w
    r1i.w = i32(bitcast<f32>(r1i.w));
    // 280: ishl r1.w, r1.w, l(2)
    r1i.w = r1i.w << (bitcast<u32>(2i) & u32(31u));
    // 281: ge r2.y, r2.x, -r2.x
    r2i.y = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= (-bitcast<f32>(r2i.x)));
    // 282: frc r2.x, |r2.x|
    let t169 = fract(abs(bitcast<f32>(r2i.x)));
    r2i.x = bitcast<i32>(t169);
    // 283: movc r2.x, r2.y, r2.x, -r2.x
    r2i.x = select((-r2i.x), r2i.x, (r2i.y != i32(0i)));
    // 284: mul r2.x, r2.x, l(4.00000000e+00)
    let t170 = bitcast<f32>(r2i.x) * 4.0;
    r2i.x = bitcast<i32>(t170);
    // 285: ftoi r2.x, r2.x
    r2i.x = i32(bitcast<f32>(r2i.x));
    // 286: iadd r1.w, r1.w, r2.x
    r1i.w = r1i.w + r2i.x;
    // 287: mul r1.w, l(6.25000000e-02), icb[r1.w + 0].x
    let t171 = 0.0625 * ac_acs_line_icb[r1i.w + 0].x;
    r1i.w = bitcast<i32>(t171);
    // 288: ge r1.x, r1.x, r1.w
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r1i.w));
    // 289: and r1.x, r1.x, l(1065353216)
    r1i.x = r1i.x & 1065353216i;
    // 290: add r1.x, -r0.w, r1.x
    let t172 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t172);
    // 291: mad r1.x, cb2[20].x, r1.x, r0.w
    let t173 = m.ext[20].x * bitcast<f32>(r1i.x) + bitcast<f32>(r0i.w);
    r1i.x = bitcast<i32>(t173);
    // 292: min r0.w, r0.w, r1.x
    let t174 = min(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t174);
    // 293: mul r0.w, r0.w, cb2[20].y
    let t175 = bitcast<f32>(r0i.w) * m.ext[20].y;
    r0i.w = bitcast<i32>(t175);
    // 294: mul_sat r1.x, cb2[22].x, l(1.00001001e+00)
    let t176 = saturate(m.ext[22].x * 1.00001);
    r1i.x = bitcast<i32>(t176);
    // 295: ge r1.x, r1.x, r1.w
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r1i.w));
    // 296: and r1.x, r1.x, l(1065353216)
    r1i.x = r1i.x & 1065353216i;
    // 297: min r0.w, r0.w, r1.x
    let t177 = min(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t177);
    // 298: mul r0.w, r0.w, cb2[22].y
    let t178 = bitcast<f32>(r0i.w) * m.ext[22].y;
    r0i.w = bitcast<i32>(t178);
    // 299: mul r1.x, cb2[23].w, cb2[23].z
    let t179 = m.ext[23].w * m.ext[23].z;
    r1i.x = bitcast<i32>(t179);
    // 300: mul r1.x, r1.x, cb2[24].x
    let t180 = bitcast<f32>(r1i.x) * m.color1.x;
    r1i.x = bitcast<i32>(t180);
    // 301: mul r1.x, r1.z, r1.x
    let t181 = r1.z * bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t181);
    // 302: round_pi r1.x, r1.x
    let t182 = ceil(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t182);
    // 303: mul r0.w, r0.w, r1.x
    let t183 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.x);
    r0i.w = bitcast<i32>(t183);
    // 304: add r1.x, v4.z, -cb0[21].y
    let t184 = v4.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r1i.x = bitcast<i32>(t184);
    // 305: add r1.x, r1.x, l(-5.00000000e+00)
    let t185 = bitcast<f32>(r1i.x) + -5.0;
    r1i.x = bitcast<i32>(t185);
    // 306: mul_sat r1.x, r1.x, l(1.00000001e-01)
    let t186 = saturate(bitcast<f32>(r1i.x) * 0.1);
    r1i.x = bitcast<i32>(t186);
    // 307: add r1.x, -r1.x, l(1.00000000e+00)
    let t187 = (-bitcast<f32>(r1i.x)) + 1.0;
    r1i.x = bitcast<i32>(t187);
    // 308: min o0.w, r0.w, r1.x
    let t188 = min(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    o0.w = t188;
    // 309: mul r1.xzw, r0.xxyz, l(9.49999988e-01, 0.00000000e+00, 9.49999988e-01, 9.49999988e-01)
    let t189 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) * vec3<f32>(0.95, 0.95, 0.95);
    r1i.x = bitcast<i32>(t189.x);
    r1.z = t189.y;
    r1i.w = bitcast<i32>(t189.z);
    // 310: mad r2.xy, v4.xyxx, cb2[11].xyxx, cb2[11].zwzz
    let t190 = v4.xy * m.ext[11].xy + m.ext[11].zw;
    r2i.x = bitcast<i32>(t190.x);
    r2i.y = bitcast<i32>(t190.y);
    // 311: sample_indexable(texture2d) r2.xyz, r2.xyxx, t5.xywz, s7
    let t191 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.5, 0.5, 1.0, 0.5)).xyw;
    r2i.x = bitcast<i32>(t191.x);
    r2i.y = bitcast<i32>(t191.y);
    r2i.z = bitcast<i32>(t191.z);
    // 312: mul r2.x, r2.x, r2.z
    let t192 = bitcast<f32>(r2i.x) * bitcast<f32>(r2i.z);
    r2i.x = bitcast<i32>(t192);
    // 313: mad r2.xy, r2.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t193 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r2i.x = bitcast<i32>(t193.x);
    r2i.y = bitcast<i32>(t193.y);
    // 314: dp2 r0.w, r2.xyxx, r2.xyxx
    let t194 = dot(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    r0i.w = bitcast<i32>(t194);
    // 315: mul r2.xy, r2.xyxx, cb2[29].w
    let t195 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * m.over2.ww;
    r2i.x = bitcast<i32>(t195.x);
    r2i.y = bitcast<i32>(t195.y);
    // 316: min r0.w, r0.w, l(1.00000000e+00)
    let t196 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t196);
    // 317: add r0.w, -r0.w, l(1.00000000e+00)
    let t197 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t197);
    // 318: sqrt r0.w, r0.w
    let t198 = sqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t198);
    // 319: max r0.w, r0.w, l(1.00000002e-16)
    let t199 = max(bitcast<f32>(r0i.w), 1.0e-16);
    r0i.w = bitcast<i32>(t199);
    // 320: add r0.w, r0.w, l(-1.00000000e+00)
    let t200 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t200);
    // 321: mov_sat r2.w, cb2[29].w
    let t201 = saturate(m.over2.w);
    r2i.w = bitcast<i32>(t201);
    // 322: mad r2.z, r2.w, r0.w, l(1.00000000e+00)
    let t202 = bitcast<f32>(r2i.w) * bitcast<f32>(r0i.w) + 1.0;
    r2i.z = bitcast<i32>(t202);
    // 323: mov r3.x, v5.x
    r3i.x = bitcast<i32>(v5.x);
    // 324: mov r3.y, v7.x
    r3i.y = bitcast<i32>(v7.x);
    // 325: mov r3.z, v6.x
    r3i.z = bitcast<i32>(v6.x);
    // 326: dp3 r3.x, r3.xyzx, r2.xyzx
    let t203 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r3i.x = bitcast<i32>(t203);
    // 327: mov r4.x, v5.y
    r4i.x = bitcast<i32>(v5.y);
    // 328: mov r4.y, v7.y
    r4i.y = bitcast<i32>(v7.y);
    // 329: mov r4.z, v6.y
    r4i.z = bitcast<i32>(v6.y);
    // 330: dp3 r3.y, r4.xyzx, r2.xyzx
    let t204 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r3i.y = bitcast<i32>(t204);
    // 331: mov r4.x, v5.z
    r4i.x = bitcast<i32>(v5.z);
    // 332: mov r4.y, v7.z
    r4i.y = bitcast<i32>(v7.z);
    // 333: mov r4.z, v6.z
    r4i.z = bitcast<i32>(v6.z);
    // 334: dp3 r3.z, r4.xyzx, r2.xyzx
    let t205 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r3i.z = bitcast<i32>(t205);
    // 335: dp3 r0.w, r3.xyzx, r3.xyzx
    let t206 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r0i.w = bitcast<i32>(t206);
    // 336: rsq r0.w, r0.w
    let t207 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t207);
    // 337: mul r2.xyz, r0.w, r3.xyzx
    let t208 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r2i.x = bitcast<i32>(t208.x);
    r2i.y = bitcast<i32>(t208.y);
    r2i.z = bitcast<i32>(t208.z);
    // 338: mul r2.yw, r2.y, cb0[65].xxxy
    let t209 = vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * ac_view_col(1).xy;
    r2i.y = bitcast<i32>(t209.x);
    r2i.w = bitcast<i32>(t209.y);
    // 339: mad r2.xy, cb0[64].xyxx, r2.x, r2.ywyy
    let t210 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) + vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t210.x);
    r2i.y = bitcast<i32>(t210.y);
    // 340: mad r2.xy, cb0[66].xyxx, r2.z, r2.xyxx
    let t211 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t211.x);
    r2i.y = bitcast<i32>(t211.y);
    // 341: mad r2.xy, r2.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t212 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r2i.x = bitcast<i32>(t212.x);
    r2i.y = bitcast<i32>(t212.y);
    // 342: sample_indexable(texture2d) r3.xyzw, r2.xyxx, t6.xyzw, s9
    let t213 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r3i.x = bitcast<i32>(t213.x);
    r3i.y = bitcast<i32>(t213.y);
    r3i.z = bitcast<i32>(t213.z);
    r3.w = t213.w;
    // 343: mad r4.xyz, r3.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r1.xzwx
    let t214 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w));
    r4i.x = bitcast<i32>(t214.x);
    r4i.y = bitcast<i32>(t214.y);
    r4i.z = bitcast<i32>(t214.z);
    // 344: add r4.xyz, r4.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t215 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r4i.x = bitcast<i32>(t215.x);
    r4i.y = bitcast<i32>(t215.y);
    r4i.z = bitcast<i32>(t215.z);
    // 345: add r5.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t216 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r5i.x = bitcast<i32>(t216.x);
    r5i.y = bitcast<i32>(t216.y);
    r5i.z = bitcast<i32>(t216.z);
    // 346: mad r5.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r1.xzwx
    let t217 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w));
    r5i.x = bitcast<i32>(t217.x);
    r5i.y = bitcast<i32>(t217.y);
    r5i.z = bitcast<i32>(t217.z);
    // 347: lt r3.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r3.xyzx
    let t218 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r3i.x = t218.x;
    r3i.y = t218.y;
    r3i.z = t218.z;
    // 348: movc r3.xyz, r3.xyzx, r4.xyzx, r5.xyzx
    let t219 = select(r5i.xyz, r4i.xyz, (r3i.xyz != vec3<i32>(0i)));
    r3i.x = t219.x;
    r3i.y = t219.y;
    r3i.z = t219.z;
    // 349: mad r3.xyz, -r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r3.xyzx
    let t220 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t220.x);
    r3i.y = bitcast<i32>(t220.y);
    r3i.z = bitcast<i32>(t220.z);
    // 350: sample_indexable(texture2d) r4.xyz, v4.xyxx, t7.xyzw, s10
    let t221 = ac_sample(over4_tex, 8u, v4.xy, vec4<f32>(1.0)).xyz;
    r4i.x = bitcast<i32>(t221.x);
    r4i.y = bitcast<i32>(t221.y);
    r4i.z = bitcast<i32>(t221.z);
    // 351: mul r0.w, r4.x, cb2[20].z
    let t222 = bitcast<f32>(r4i.x) * m.ext[20].z;
    r0i.w = bitcast<i32>(t222);
    // 352: mul r2.zw, r4.yyyz, cb2[17].yyyz
    let t223 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * m.ext[17].yz;
    r2i.z = bitcast<i32>(t223.x);
    r2i.w = bitcast<i32>(t223.y);
    // 353: mul_sat r0.w, r3.w, r0.w
    let t224 = saturate(r3.w * bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t224);
    // 354: mad_sat r3.xyz, r0.w, r3.xyzx, r1.xzwx
    let t225 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w)));
    r3i.x = bitcast<i32>(t225.x);
    r3i.y = bitcast<i32>(t225.y);
    r3i.z = bitcast<i32>(t225.z);
    // 355: sample_indexable(texture2d) r4.xyzw, r2.xyxx, t8.xyzw, s8
    let t226 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r4i.x = bitcast<i32>(t226.x);
    r4i.y = bitcast<i32>(t226.y);
    r4i.z = bitcast<i32>(t226.z);
    r4.w = t226.w;
    // 356: sample_indexable(texture2d) r5.xyzw, r2.xyxx, t9.xyzw, s6
    let t227 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r5i.x = bitcast<i32>(t227.x);
    r5i.y = bitcast<i32>(t227.y);
    r5i.z = bitcast<i32>(t227.z);
    r5.w = t227.w;
    // 357: mad r6.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t228 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r6.x = t228.x;
    r6.y = t228.y;
    r6.z = t228.z;
    // 358: add r6.xyz, r6.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t229 = r6.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r6.x = t229.x;
    r6.y = t229.y;
    r6.z = t229.z;
    // 359: add r7.xyz, r4.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t230 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r7.x = t230.x;
    r7.y = t230.y;
    r7.z = t230.z;
    // 360: mad r7.xyz, r7.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r3.xyzx
    let t231 = r7.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r7.x = t231.x;
    r7.y = t231.y;
    r7.z = t231.z;
    // 361: lt r4.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r4.xyzx
    let t232 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = t232.x;
    r4i.y = t232.y;
    r4i.z = t232.z;
    // 362: mul_sat r0.w, r2.z, r4.w
    let t233 = saturate(bitcast<f32>(r2i.z) * r4.w);
    r0i.w = bitcast<i32>(t233);
    // 363: mul_sat r2.x, r2.w, r5.w
    let t234 = saturate(bitcast<f32>(r2i.w) * r5.w);
    r2i.x = bitcast<i32>(t234);
    // 364: movc r2.yzw, r4.xxyz, r6.xxyz, r7.xxyz
    let t235 = select(vec3<i32>(bitcast<i32>(r7.x), bitcast<i32>(r7.y), bitcast<i32>(r7.z)), vec3<i32>(bitcast<i32>(r6.x), bitcast<i32>(r6.y), bitcast<i32>(r6.z)), (r4i.xyz != vec3<i32>(0i)));
    r2i.y = t235.x;
    r2i.z = t235.y;
    r2i.w = t235.z;
    // 365: add r2.yzw, -r3.xxyz, r2.yyzw
    let t236 = (-vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z))) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.y = bitcast<i32>(t236.x);
    r2i.z = bitcast<i32>(t236.y);
    r2i.w = bitcast<i32>(t236.z);
    // 366: mad_sat r2.yzw, r0.w, r2.yyzw, r3.xxyz
    let t237 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)));
    r2i.y = bitcast<i32>(t237.x);
    r2i.z = bitcast<i32>(t237.y);
    r2i.w = bitcast<i32>(t237.z);
    // 367: mad r3.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.yzwy
    let t238 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r3i.x = bitcast<i32>(t238.x);
    r3i.y = bitcast<i32>(t238.y);
    r3i.z = bitcast<i32>(t238.z);
    // 368: add r3.xyz, r3.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t239 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r3i.x = bitcast<i32>(t239.x);
    r3i.y = bitcast<i32>(t239.y);
    r3i.z = bitcast<i32>(t239.z);
    // 369: add r4.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t240 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r4i.x = bitcast<i32>(t240.x);
    r4i.y = bitcast<i32>(t240.y);
    r4i.z = bitcast<i32>(t240.z);
    // 370: lt r5.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t241 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r5i.x = t241.x;
    r5i.y = t241.y;
    r5i.z = t241.z;
    // 371: mad r4.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r2.yzwy
    let t242 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r4i.x = bitcast<i32>(t242.x);
    r4i.y = bitcast<i32>(t242.y);
    r4i.z = bitcast<i32>(t242.z);
    // 372: movc r3.xyz, r5.xyzx, r3.xyzx, r4.xyzx
    let t243 = select(r4i.xyz, r3i.xyz, (r5i.xyz != vec3<i32>(0i)));
    r3i.x = t243.x;
    r3i.y = t243.y;
    r3i.z = t243.z;
    // 373: add r3.xyz, -r2.yzwy, r3.xyzx
    let t244 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z));
    r3i.x = bitcast<i32>(t244.x);
    r3i.y = bitcast<i32>(t244.y);
    r3i.z = bitcast<i32>(t244.z);
    // 374: mad_sat r2.xyz, r2.x, r3.xyzx, r2.yzwy
    let t245 = saturate(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), bitcast<f32>(r3i.z)) + vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.x = bitcast<i32>(t245.x);
    r2i.y = bitcast<i32>(t245.y);
    r2i.z = bitcast<i32>(t245.z);
    // 375: mad r0.xyz, -r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00), r2.xyzx
    let t246 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) * vec3<f32>(0.95, 0.95, 0.95) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t246.x;
    r0i.y = bitcast<i32>(t246.y);
    r0.z = t246.z;
    // 376: mad r0.xyz, cb2[17].w, r0.xyzx, r1.xzwx
    let t247 = m.ext[17].www * vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) + vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w));
    r0.x = t247.x;
    r0i.y = bitcast<i32>(t247.y);
    r0.z = t247.z;
    // 377: add r1.xzw, -r0.xxyz, cb2[2].xxyz
    let t248 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) + m.ext[2].xyz;
    r1i.x = bitcast<i32>(t248.x);
    r1.z = t248.y;
    r1i.w = bitcast<i32>(t248.z);
    // 378: mad r0.xyz, r1.y, r1.xzwx, r0.xyzx
    let t249 = vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y), bitcast<f32>(r1i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.z, bitcast<f32>(r1i.w)) + vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z);
    r0.x = t249.x;
    r0i.y = bitcast<i32>(t249.y);
    r0.z = t249.z;
    // 379: add r1.xyz, -r0.xyzx, cb2[16].xyzx
    let t250 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) + m.ext[16].xyz;
    r1i.x = bitcast<i32>(t250.x);
    r1i.y = bitcast<i32>(t250.y);
    r1.z = t250.z;
    // 380: mad r0.w, cb2[19].x, l(8.00000012e-01), l(2.00000003e-01)
    let t251 = m.ext[19].x * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t251);
    // 381: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t252 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z);
    r0.x = t252.x;
    r0i.y = bitcast<i32>(t252.y);
    r0.z = t252.z;
    // 382: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t253 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t253.x;
    r0i.y = bitcast<i32>(t253.y);
    r0.z = t253.z;
    // 383: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t254 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z), vec3<f32>(0.95, 0.95, 0.95));
    r0.x = t254.x;
    r0i.y = bitcast<i32>(t254.y);
    r0.z = t254.z;
    // 384: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t255 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1i.x = bitcast<i32>(t255.x);
    r1i.y = bitcast<i32>(t255.y);
    r1.z = t255.z;
    // 385: mul r2.xyz, r0.xyzx, r1.xyzx
    let t256 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z);
    r2i.x = bitcast<i32>(t256.x);
    r2i.y = bitcast<i32>(t256.y);
    r2i.z = bitcast<i32>(t256.z);
    // 386: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t257 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z)) * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), r1.z) + vec4<f32>(0.0).xyz;
    r0.x = t257.x;
    r0i.y = bitcast<i32>(t257.y);
    r0.z = t257.z;
    // 387: mov_sat r0.w, cb0[58].x
    let t258 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t258);
    // 388: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t259 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r0.x, bitcast<f32>(r0i.y), r0.z) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t259.x;
    o0.y = t259.y;
    o0.z = t259.z;
    // 389: ret
    return o0;
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_acs_line(i, false, shadow_mask(i));
}
