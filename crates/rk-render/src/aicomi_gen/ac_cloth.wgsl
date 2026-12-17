// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/cloth, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_cloth_icb = array<vec4<f32>, 19>(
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
fn ac_cloth(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 84: max r0.z, cb0[7].y, cb0[7].x
    let t9 = max(ac_light_color().y, ac_light_color().x);
    r0i.z = bitcast<i32>(t9);
    // 85: max r0.z, r0.z, cb0[7].z
    let t10 = max(bitcast<f32>(r0i.z), ac_light_color().z);
    r0i.z = bitcast<i32>(t10);
    // 86: add r0.z, r0.z, l(1.00000001e-07)
    let t11 = bitcast<f32>(r0i.z) + 1.0e-7;
    r0i.z = bitcast<i32>(t11);
    // 87: div r2.xyz, cb0[7].xyzx, r0.z
    let t12 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r2i.x = bitcast<i32>(t12.x);
    r2i.y = bitcast<i32>(t12.y);
    r2i.z = bitcast<i32>(t12.z);
    // 88: dp3 r0.w, cb0[6].xyzx, cb0[6].xyzx
    let t13 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r0i.w = bitcast<i32>(t13);
    // 89: max r0.w, r0.w, l(1.17549435e-38)
    let t14 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t14);
    // 90: rsq r0.w, r0.w
    let t15 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t15);
    // 91: mul r3.xyz, r0.w, cb0[6].xyzx
    let t16 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r3.x = t16.x;
    r3.y = t16.y;
    r3.z = t16.z;
    // 92: mad r4.xyz, cb0[6].xyzx, r0.w, r1.xyzx
    let t17 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t17.x;
    r4.y = t17.y;
    r4i.z = bitcast<i32>(t17.z);
    // 93: dp3 r1.w, r4.xyzx, r4.xyzx
    let t18 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)));
    r1i.w = bitcast<i32>(t18);
    // 94: max r1.w, r1.w, l(1.17549435e-38)
    let t19 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t19);
    // 95: rsq r1.w, r1.w
    let t20 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t20);
    // 96: mul r4.xyz, r1.w, r4.xyzx
    let t21 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z));
    r4.x = t21.x;
    r4.y = t21.y;
    r4i.z = bitcast<i32>(t21.z);
    // 97: mad r5.xy, v5.xyxx, cb4[13].xyxx, cb4[13].zwzz
    let t22 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r5.x = t22.x;
    r5.y = t22.y;
    // 98: sample_indexable(texture2d) r6.xyz, r5.xyxx, t0.xywz, s1
    let t23 = ac_sample(alpha_mask_tex, 4u, r5.xy, vec4<f32>(0.5, 0.5, 1.0, 0.5)).xyw;
    r6.x = t23.x;
    r6.y = t23.y;
    r6.z = t23.z;
    // 99: mul r6.x, r6.x, r6.z
    r6.x = r6.x * r6.z;
    // 100: mad r5.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t24 = r6.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r5.z = t24.x;
    r5i.w = bitcast<i32>(t24.y);
    // 101: dp2 r1.w, r5.zwzz, r5.zwzz
    let t25 = dot(vec2<f32>(r5.z, bitcast<f32>(r5i.w)), vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r1i.w = bitcast<i32>(t25);
    // 102: min r1.w, r1.w, l(1.00000000e+00)
    let t26 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t26);
    // 103: add r1.w, -r1.w, l(1.00000000e+00)
    let t27 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t27);
    // 104: sqrt r1.w, r1.w
    let t28 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t28);
    // 105: max r1.w, r1.w, l(1.00000002e-16)
    let t29 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t29);
    // 106: mul r5.zw, r5.zzzw, cb4[20].y
    let t30 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * m.ext[20].yy;
    r5.z = t30.x;
    r5i.w = bitcast<i32>(t30.y);
    // 107: mov_sat r2.w, cb4[20].y
    let t31 = saturate(m.ext[20].y);
    r2i.w = bitcast<i32>(t31);
    // 108: add r1.w, r1.w, l(-1.00000000e+00)
    let t32 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t32);
    // 109: mad r1.w, r2.w, r1.w, l(1.00000000e+00)
    let t33 = bitcast<f32>(r2i.w) * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t33);
    // 110: mad r6.xy, cb4[12].zwzz, v5.xyxx, cb4[12].xyxx
    let t34 = m.ext[12].zw * v5.xy + m.ext[12].xy;
    r6.x = t34.x;
    r6.y = t34.y;
    // 111: sample_indexable(texture2d) r7.xy, r6.xyxx, t1.xyzw, s3
    let t35 = vec4<f32>(0.0, 0.0, 0.0, 1.0).xy;
    r7.x = t35.x;
    r7.y = t35.y;
    // 112: add r7.xz, r7.yyxy, l(-1.00000001e-01, 0.00000000e+00, -1.00000001e-01, 0.00000000e+00)
    let t36 = r7.yx + vec2<f32>(-0.1, -0.1);
    r7.x = t36.x;
    r7.z = t36.y;
    // 113: add_sat r7.xz, r7.xxzx, r7.xxzx
    let t37 = saturate(r7.xz + r7.xz);
    r7.x = t37.x;
    r7.z = t37.y;
    // 114: mad r8.xy, r7.xzxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t38 = r7.xz * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r8i.x = bitcast<i32>(t38.x);
    r8i.y = bitcast<i32>(t38.y);
    // 115: mul r7.xz, r7.xxzx, r7.xxzx
    let t39 = r7.xz * r7.xz;
    r7.x = t39.x;
    r7.z = t39.y;
    // 116: add_sat r8.zw, cb4[20].zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t40 = saturate(m.ext[20].zw + vec2<f32>(-1.0, -1.0));
    r8.z = t40.x;
    r8i.w = bitcast<i32>(t40.y);
    // 117: mul r7.xz, r7.xxzx, r8.xxyx
    let t41 = r7.xz * vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y));
    r7.x = t41.x;
    r7.z = t41.y;
    // 118: mad r8.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t42 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r8i.x = bitcast<i32>(t42.x);
    r8i.y = bitcast<i32>(t42.y);
    // 119: sample_indexable(texture2d) r9.xyz, r8.xyxx, t2.xyzw, s4
    let t43 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r9i.x = bitcast<i32>(t43.x);
    r9i.y = bitcast<i32>(t43.y);
    r9i.z = bitcast<i32>(t43.z);
    // 120: max r10.xyz, r9.zzyz, r9.yxxy
    let t44 = max(vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.y)), vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x)));
    r10.x = t44.x;
    r10.y = t44.y;
    r10.z = t44.z;
    // 121: add_sat r10.xyz, r9.xyzx, -r10.xyzx
    let t45 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + (-r10.xyz));
    r10.x = t45.x;
    r10.y = t45.y;
    r10.z = t45.z;
    // 122: add_sat r11.xyz, cb4[21].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t46 = saturate(m.ext[21].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r11.x = t46.x;
    r11.y = t46.y;
    r11.z = t46.z;
    // 123: min r8.xy, r9.yzyy, r9.xyxx
    let t47 = min(vec2<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)));
    r8i.x = bitcast<i32>(t47.x);
    r8i.y = bitcast<i32>(t47.y);
    // 124: add r8.xy, r8.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t48 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) + vec2<f32>(-0.1, -0.1);
    r8i.x = bitcast<i32>(t48.x);
    r8i.y = bitcast<i32>(t48.y);
    // 125: mul_sat r8.xy, r8.xyxx, l(1.11111116e+00, 1.11111116e+00, 0.00000000e+00, 0.00000000e+00)
    let t49 = saturate(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * vec2<f32>(1.1111112, 1.1111112));
    r8i.x = bitcast<i32>(t49.x);
    r8i.y = bitcast<i32>(t49.y);
    // 126: mul r8.zw, r8.zzzw, r7.x
    let t50 = vec2<f32>(r8.z, bitcast<f32>(r8i.w)) * r7.xx;
    r8.z = t50.x;
    r8i.w = bitcast<i32>(t50.y);
    // 127: mul r9.xy, r7.z, cb4[20].zwzz
    let t51 = r7.zz * m.ext[20].zw;
    r9i.x = bitcast<i32>(t51.x);
    r9i.y = bitcast<i32>(t51.y);
    // 128: max r8.zw, r8.zzzw, r9.xxxy
    let t52 = max(vec2<f32>(r8.z, bitcast<f32>(r8i.w)), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)));
    r8.z = t52.x;
    r8i.w = bitcast<i32>(t52.y);
    // 129: min r8.zw, r10.xxxy, r8.zzzw
    let t53 = min(r10.xy, vec2<f32>(r8.z, bitcast<f32>(r8i.w)));
    r8.z = t53.x;
    r8i.w = bitcast<i32>(t53.y);
    // 130: add r2.w, r8.w, r8.z
    let t54 = bitcast<f32>(r8i.w) + r8.z;
    r2i.w = bitcast<i32>(t54);
    // 131: mul r9.xyz, r7.x, r11.xyzx
    let t55 = r7.xxx * r11.xyz;
    r9i.x = bitcast<i32>(t55.x);
    r9i.y = bitcast<i32>(t55.y);
    r9i.z = bitcast<i32>(t55.z);
    // 132: mul r7.xzw, r7.z, cb4[21].xxyz
    let t56 = r7.zzz * m.ext[21].xyz;
    r7.x = t56.x;
    r7.z = t56.y;
    r7.w = t56.z;
    // 133: max r7.xzw, r7.xxzw, r9.xxyz
    let t57 = max(r7.xzw, vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r7.x = t57.x;
    r7.z = t57.y;
    r7.w = t57.z;
    // 134: min r3.w, r10.z, r7.x
    let t58 = min(r10.z, r7.x);
    r3i.w = bitcast<i32>(t58);
    // 135: add r2.w, r2.w, r3.w
    let t59 = bitcast<f32>(r2i.w) + bitcast<f32>(r3i.w);
    r2i.w = bitcast<i32>(t59);
    // 136: min r7.xz, r8.xxyx, r7.zzwz
    let t60 = min(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), r7.zw);
    r7.x = t60.x;
    r7.z = t60.y;
    // 137: add r2.w, r2.w, r7.x
    let t61 = bitcast<f32>(r2i.w) + r7.x;
    r2i.w = bitcast<i32>(t61);
    // 138: add r2.w, r7.z, r2.w
    let t62 = r7.z + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t62);
    // 139: min r2.w, r2.w, l(1.00000000e+00)
    let t63 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t63);
    // 140: mad r3.w, r2.w, l(2.00000000e+00), l(-3.00000012e-01)
    let t64 = bitcast<f32>(r2i.w) * 2.0 + -0.3;
    r3i.w = bitcast<i32>(t64);
    // 141: add r6.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t65 = r6.xy + vec2<f32>(0.0125, 0.0125);
    r6.z = t65.x;
    r6.w = t65.y;
    // 142: sample_indexable(texture2d) r4.w, r6.zyzz, t1.xzwy, s3
    r4.w = vec4<f32>(0.0, 0.0, 0.0, 1.0).y;
    // 143: add r4.w, -r7.y, r4.w
    r4.w = (-r7.y) + r4.w;
    // 144: mul r8.x, r3.w, r4.w
    let t66 = bitcast<f32>(r3i.w) * r4.w;
    r8i.x = bitcast<i32>(t66);
    // 145: sample_indexable(texture2d) r4.w, r6.xwxx, t1.xzwy, s3
    r4.w = vec4<f32>(0.0, 0.0, 0.0, 1.0).y;
    // 146: add r4.w, -r7.y, r4.w
    r4.w = (-r7.y) + r4.w;
    // 147: mul r8.y, r3.w, r4.w
    let t67 = bitcast<f32>(r3i.w) * r4.w;
    r8i.y = bitcast<i32>(t67);
    // 148: mov r8.z, l(0)
    r8.z = 0.0;
    // 149: add r6.xyz, -r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t68 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t68.x;
    r6.y = t68.y;
    r6.z = t68.z;
    // 150: dp3 r3.w, r6.xyzx, r6.xyzx
    let t69 = dot(r6.xyz, r6.xyz);
    r3i.w = bitcast<i32>(t69);
    // 151: rsq r3.w, r3.w
    let t70 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t70);
    // 152: add r2.w, r2.w, l(-1.00000001e-01)
    let t71 = bitcast<f32>(r2i.w) + -0.1;
    r2i.w = bitcast<i32>(t71);
    // 153: mul_sat r2.w, r2.w, l(1.17647064e+00)
    let t72 = saturate(bitcast<f32>(r2i.w) * 1.1764706);
    r2i.w = bitcast<i32>(t72);
    // 154: mad r4.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r4.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 155: mul r2.w, r2.w, r2.w
    let t73 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t73);
    // 156: mul r2.w, r2.w, r4.w
    let t74 = bitcast<f32>(r2i.w) * r4.w;
    r2i.w = bitcast<i32>(t74);
    // 157: min r2.w, r2.w, l(1.00000000e+00)
    let t75 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t75);
    // 158: mad r6.xyz, r6.xyzx, r3.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t76 = r6.xyz * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec3<f32>(-0.0, -0.0, -1.0);
    r6.x = t76.x;
    r6.y = t76.y;
    r6.z = t76.z;
    // 159: mad r6.xyz, r2.w, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t77 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t77.x;
    r6.y = t77.y;
    r6.z = t77.z;
    // 160: dp3 r3.w, r6.xyzx, r6.xyzx
    let t78 = dot(r6.xyz, r6.xyz);
    r3i.w = bitcast<i32>(t78);
    // 161: rsq r3.w, r3.w
    let t79 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t79);
    // 162: mul r6.xyz, r3.w, r6.xyzx
    let t80 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r6.xyz;
    r6.x = t80.x;
    r6.y = t80.y;
    r6.z = t80.z;
    // 163: mul r7.xyz, r1.w, r6.xyzx
    let t81 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r6.xyz;
    r7.x = t81.x;
    r7.y = t81.y;
    r7.z = t81.z;
    // 164: mad r7.xy, r5.zwzz, r6.z, r7.xyxx
    let t82 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * r6.zz + r7.xy;
    r7.x = t82.x;
    r7.y = t82.y;
    // 165: dp3 r1.w, r7.xyzx, r7.xyzx
    let t83 = dot(r7.xyz, r7.xyz);
    r1i.w = bitcast<i32>(t83);
    // 166: rsq r1.w, r1.w
    let t84 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t84);
    // 167: mul r7.xyz, r1.w, r7.xyzx
    let t85 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz;
    r7.x = t85.x;
    r7.y = t85.y;
    r7.z = t85.z;
    // 168: mov r8.x, v6.x
    r8i.x = bitcast<i32>(v6.x);
    // 169: mov r8.y, v8.x
    r8i.y = bitcast<i32>(v8.x);
    // 170: mov r8.z, v7.x
    r8.z = v7.x;
    // 171: dp3 r9.x, r8.xyzx, r7.xyzx
    let t86 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), r7.xyz);
    r9i.x = bitcast<i32>(t86);
    // 172: mov r10.x, v6.y
    r10.x = v6.y;
    // 173: mov r10.y, v8.y
    r10.y = v8.y;
    // 174: mov r10.z, v7.y
    r10.z = v7.y;
    // 175: dp3 r9.y, r10.xyzx, r7.xyzx
    let t87 = dot(r10.xyz, r7.xyz);
    r9i.y = bitcast<i32>(t87);
    // 176: mov r11.x, v6.z
    r11.x = v6.z;
    // 177: mov r11.y, v8.z
    r11.y = v8.z;
    // 178: mov r11.z, v7.z
    r11.z = v7.z;
    // 179: dp3 r9.z, r11.xyzx, r7.xyzx
    let t88 = dot(r11.xyz, r7.xyz);
    r9i.z = bitcast<i32>(t88);
    // 180: dp3 r1.w, r9.xyzx, r9.xyzx
    let t89 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r1i.w = bitcast<i32>(t89);
    // 181: rsq r1.w, r1.w
    let t90 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t90);
    // 182: mul r7.xyz, r1.w, r9.xyzx
    let t91 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r7.x = t91.x;
    r7.y = t91.y;
    r7.z = t91.z;
    // 183: dp3 r1.w, r4.xyzx, r7.xyzx
    let t92 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), r7.xyz);
    r1i.w = bitcast<i32>(t92);
    // 184: mad r4.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t93 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t93.x;
    r4.y = t93.y;
    r4i.z = bitcast<i32>(t93.z);
    // 185: dp3 r3.w, r4.xyzx, r4.xyzx
    let t94 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)));
    r3i.w = bitcast<i32>(t94);
    // 186: max r3.w, r3.w, l(1.17549435e-38)
    let t95 = max(bitcast<f32>(r3i.w), 1.1754944e-38);
    r3i.w = bitcast<i32>(t95);
    // 187: rsq r3.w, r3.w
    let t96 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t96);
    // 188: mul r4.xyz, r3.w, r4.xyzx
    let t97 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z));
    r4.x = t97.x;
    r4.y = t97.y;
    r4i.z = bitcast<i32>(t97.z);
    // 189: dp3 r3.w, r4.xyzx, r7.xyzx
    let t98 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), r7.xyz);
    r3i.w = bitcast<i32>(t98);
    // 190: sample_indexable(texture2d) r4.xy, r5.xyxx, t3.xyzw, s5
    let t99 = ac_sample(detail_tex, 2u, r5.xy, vec4<f32>(0.0, 0.0, 0.0, 1.0)).xy;
    r4.x = t99.x;
    r4.y = t99.y;
    // 191: mad r9.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t100 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r9i.x = bitcast<i32>(t100.x);
    r9i.y = bitcast<i32>(t100.y);
    r9i.z = bitcast<i32>(t100.z);
    // 192: add r1.w, r1.w, l(-9.49999988e-01)
    let t101 = bitcast<f32>(r1i.w) + -0.95;
    r1i.w = bitcast<i32>(t101);
    // 193: mul_sat r1.w, r1.w, l(3.00000000e+00)
    let t102 = saturate(bitcast<f32>(r1i.w) * 3.0);
    r1i.w = bitcast<i32>(t102);
    // 194: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    let t103 = saturate(bitcast<f32>(r3i.w) * -0.3 + 0.15);
    r3i.w = bitcast<i32>(t103);
    // 195: max r1.w, r1.w, r3.w
    let t104 = max(bitcast<f32>(r1i.w), bitcast<f32>(r3i.w));
    r1i.w = bitcast<i32>(t104);
    // 196: mul r9.xyz, r1.w, r9.xyzx
    let t105 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t105.x);
    r9i.y = bitcast<i32>(t105.y);
    r9i.z = bitcast<i32>(t105.z);
    // 197: add r4.yz, -r4.y, l(0.00000000e+00, 1.00000000e+00, 8.00000012e-01, 0.00000000e+00)
    let t106 = (-r4.yy) + vec2<f32>(1.0, 0.8);
    r4.y = t106.x;
    r4i.z = bitcast<i32>(t106.y);
    // 198: mul r1.w, r4.z, l(1.66666663e+00)
    let t107 = bitcast<f32>(r4i.z) * 1.6666666;
    r1i.w = bitcast<i32>(t107);
    // 199: mul r9.xyz, r1.w, r9.xyzx
    let t108 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t108.x);
    r9i.y = bitcast<i32>(t108.y);
    r9i.z = bitcast<i32>(t108.z);
    // 200: sample_b_indexable(texture2d) r12.xyzw, r5.xyxx, t4.xyzw, s2, cb4[22].y
    let t109 = ac_sample_bias(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).xyzw;
    r12i.x = bitcast<i32>(t109.x);
    r12i.y = bitcast<i32>(t109.y);
    r12.z = t109.z;
    r12.w = t109.w;
    // 201: mad r4.zw, v5.xxxy, cb4[5].xxxy, cb4[5].zzzw
    let t110 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r4i.z = bitcast<i32>(t110.x);
    r4.w = t110.y;
    // 202: sample_indexable(texture2d) r13.xyz, r4.zwzz, t5.xyzw, s6
    let t111 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r13i.x = bitcast<i32>(t111.x);
    r13i.y = bitcast<i32>(t111.y);
    r13.z = t111.z;
    // 203: add r14.xyz, cb4[6].xyzx, -cb4[7].xyzx
    let t112 = m.ext[6].xyz + (-m.ext[7].xyz);
    r14i.x = bitcast<i32>(t112.x);
    r14i.y = bitcast<i32>(t112.y);
    r14i.z = bitcast<i32>(t112.z);
    // 204: mad r14.xyz, r13.x, r14.xyzx, cb4[7].xyzx
    let t113 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + m.ext[7].xyz;
    r14i.x = bitcast<i32>(t113.x);
    r14i.y = bitcast<i32>(t113.y);
    r14i.z = bitcast<i32>(t113.z);
    // 205: add r15.xyz, -r14.xyzx, cb4[4].xyzx
    let t114 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + m.ext[4].xyz;
    r15i.x = bitcast<i32>(t114.x);
    r15i.y = bitcast<i32>(t114.y);
    r15i.z = bitcast<i32>(t114.z);
    // 206: mad r13.xyw, r13.y, r15.xyxz, r14.xyxz
    let t115 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r13i.x = bitcast<i32>(t115.x);
    r13i.y = bitcast<i32>(t115.y);
    r13i.w = bitcast<i32>(t115.z);
    // 207: add r14.xyz, -r13.xywx, cb4[3].xyzx
    let t116 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + m.ext[3].xyz;
    r14i.x = bitcast<i32>(t116.x);
    r14i.y = bitcast<i32>(t116.y);
    r14i.z = bitcast<i32>(t116.z);
    // 208: mad r13.xyz, r13.z, r14.xyzx, r13.xywx
    let t117 = r13.zzz * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t117.x);
    r13i.y = bitcast<i32>(t117.y);
    r13.z = t117.z;
    // 209: mul r4.zw, r7.y, cb0[65].xxxy
    let t118 = r7.yy * ac_view_col(1).xy;
    r4i.z = bitcast<i32>(t118.x);
    r4.w = t118.y;
    // 210: mad r4.zw, cb0[64].xxxy, r7.x, r4.zzzw
    let t119 = ac_view_col(0).xy * r7.xx + vec2<f32>(bitcast<f32>(r4i.z), r4.w);
    r4i.z = bitcast<i32>(t119.x);
    r4.w = t119.y;
    // 211: mad r4.zw, cb0[66].xxxy, r7.z, r4.zzzw
    let t120 = ac_view_col(2).xy * r7.zz + vec2<f32>(bitcast<f32>(r4i.z), r4.w);
    r4i.z = bitcast<i32>(t120.x);
    r4.w = t120.y;
    // 212: mad r4.zw, r4.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t121 = vec2<f32>(bitcast<f32>(r4i.z), r4.w) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4i.z = bitcast<i32>(t121.x);
    r4.w = t121.y;
    // 213: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t6.xyzw, s9
    let t122 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r14i.x = bitcast<i32>(t122.x);
    r14i.y = bitcast<i32>(t122.y);
    r14i.z = bitcast<i32>(t122.z);
    r14i.w = bitcast<i32>(t122.w);
    // 214: ne r1.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[22].x
    r1i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[22].x);
    // 215: mul r13.xyz, r12.xyzx, r13.xyzx
    let t123 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t123.x);
    r13i.y = bitcast<i32>(t123.y);
    r13.z = t123.z;
    // 216: movc r12.xyz, r1.w, r13.xyzx, r12.xyzx
    let t124 = select(vec3<i32>(r12i.x, r12i.y, bitcast<i32>(r12.z)), vec3<i32>(r13i.x, r13i.y, bitcast<i32>(r13.z)), (r1i.www != vec3<i32>(0i)));
    r12i.x = t124.x;
    r12i.y = t124.y;
    r12.z = bitcast<f32>(t124.z);
    // 217: sample_indexable(texture2d) r13.xyz, r5.xyxx, t7.xyzw, s10
    let t125 = ac_sample(over4_tex, 8u, r5.xy, vec4<f32>(1.0)).xyz;
    r13i.x = bitcast<i32>(t125.x);
    r13i.y = bitcast<i32>(t125.y);
    r13.z = t125.z;
    // 218: mul r5.zw, r13.xxxy, cb4[22].zzzw
    let t126 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * m.ext[22].zw;
    r5.z = t126.x;
    r5i.w = bitcast<i32>(t126.y);
    // 219: mul_sat r1.w, r14.w, r5.z
    let t127 = saturate(bitcast<f32>(r14i.w) * r5.z);
    r1i.w = bitcast<i32>(t127);
    // 220: lt r13.xyw, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), r14.xyxz
    let t128 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r13i.x = t128.x;
    r13i.y = t128.y;
    r13i.w = t128.z;
    // 221: mad r15.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r12.xyzx
    let t129 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r15i.x = bitcast<i32>(t129.x);
    r15i.y = bitcast<i32>(t129.y);
    r15i.z = bitcast<i32>(t129.z);
    // 222: add r15.xyz, r15.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t130 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.x = bitcast<i32>(t130.x);
    r15i.y = bitcast<i32>(t130.y);
    r15i.z = bitcast<i32>(t130.z);
    // 223: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t131 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t131.x);
    r14i.y = bitcast<i32>(t131.y);
    r14i.z = bitcast<i32>(t131.z);
    // 224: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r12.xyzx
    let t132 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r14i.x = bitcast<i32>(t132.x);
    r14i.y = bitcast<i32>(t132.y);
    r14i.z = bitcast<i32>(t132.z);
    // 225: movc r13.xyw, r13.xyxw, r15.xyxz, r14.xyxz
    let t133 = select(r14i.xyz, r15i.xyz, (r13i.xyw != vec3<i32>(0i)));
    r13i.x = t133.x;
    r13i.y = t133.y;
    r13i.w = t133.z;
    // 226: add r13.xyw, -r12.xyxz, r13.xyxw
    let t134 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t134.x);
    r13i.y = bitcast<i32>(t134.y);
    r13i.w = bitcast<i32>(t134.z);
    // 227: mad_sat r13.xyw, r1.w, r13.xyxw, r12.xyxz
    let t135 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z));
    r13i.x = bitcast<i32>(t135.x);
    r13i.y = bitcast<i32>(t135.y);
    r13i.w = bitcast<i32>(t135.z);
    // 228: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t8.xyzw, s8
    let t136 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r14i.x = bitcast<i32>(t136.x);
    r14i.y = bitcast<i32>(t136.y);
    r14i.z = bitcast<i32>(t136.z);
    r14i.w = bitcast<i32>(t136.w);
    // 229: mul_sat r1.w, r5.w, r14.w
    let t137 = saturate(bitcast<f32>(r5i.w) * bitcast<f32>(r14i.w));
    r1i.w = bitcast<i32>(t137);
    // 230: lt r15.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t138 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = t138.x;
    r15i.y = t138.y;
    r15i.z = t138.z;
    // 231: mad r16.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t139 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r16i.x = bitcast<i32>(t139.x);
    r16i.y = bitcast<i32>(t139.y);
    r16i.z = bitcast<i32>(t139.z);
    // 232: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t140 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t140.x);
    r16i.y = bitcast<i32>(t140.y);
    r16i.z = bitcast<i32>(t140.z);
    // 233: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t141 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t141.x);
    r14i.y = bitcast<i32>(t141.y);
    r14i.z = bitcast<i32>(t141.z);
    // 234: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t142 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r14i.x = bitcast<i32>(t142.x);
    r14i.y = bitcast<i32>(t142.y);
    r14i.z = bitcast<i32>(t142.z);
    // 235: movc r14.xyz, r15.xyzx, r16.xyzx, r14.xyzx
    let t143 = select(r14i.xyz, r16i.xyz, (r15i.xyz != vec3<i32>(0i)));
    r14i.x = t143.x;
    r14i.y = t143.y;
    r14i.z = t143.z;
    // 236: add r14.xyz, -r13.xywx, r14.xyzx
    let t144 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t144.x);
    r14i.y = bitcast<i32>(t144.y);
    r14i.z = bitcast<i32>(t144.z);
    // 237: mad_sat r13.xyw, r1.w, r14.xyxz, r13.xyxw
    let t145 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    r13i.x = bitcast<i32>(t145.x);
    r13i.y = bitcast<i32>(t145.y);
    r13i.w = bitcast<i32>(t145.z);
    // 238: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t9.xyzw, s7
    let t146 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyzw;
    r14i.x = bitcast<i32>(t146.x);
    r14i.y = bitcast<i32>(t146.y);
    r14i.z = bitcast<i32>(t146.z);
    r14i.w = bitcast<i32>(t146.w);
    // 239: mul r1.w, r13.z, cb4[18].w
    let t147 = r13.z * m.ext[18].w;
    r1i.w = bitcast<i32>(t147);
    // 240: mul_sat r1.w, r14.w, r1.w
    let t148 = saturate(bitcast<f32>(r14i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t148);
    // 241: lt r15.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t149 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = t149.x;
    r15i.y = t149.y;
    r15i.z = t149.z;
    // 242: mad r16.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t150 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r16i.x = bitcast<i32>(t150.x);
    r16i.y = bitcast<i32>(t150.y);
    r16i.z = bitcast<i32>(t150.z);
    // 243: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t151 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t151.x);
    r16i.y = bitcast<i32>(t151.y);
    r16i.z = bitcast<i32>(t151.z);
    // 244: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t152 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t152.x);
    r14i.y = bitcast<i32>(t152.y);
    r14i.z = bitcast<i32>(t152.z);
    // 245: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t153 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r14i.x = bitcast<i32>(t153.x);
    r14i.y = bitcast<i32>(t153.y);
    r14i.z = bitcast<i32>(t153.z);
    // 246: movc r14.xyz, r15.xyzx, r16.xyzx, r14.xyzx
    let t154 = select(r14i.xyz, r16i.xyz, (r15i.xyz != vec3<i32>(0i)));
    r14i.x = t154.x;
    r14i.y = t154.y;
    r14i.z = t154.z;
    // 247: add r14.xyz, -r13.xywx, r14.xyzx
    let t155 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t155.x);
    r14i.y = bitcast<i32>(t155.y);
    r14i.z = bitcast<i32>(t155.z);
    // 248: mad_sat r13.xyz, r1.w, r14.xyzx, r13.xywx
    let t156 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    r13i.x = bitcast<i32>(t156.x);
    r13i.y = bitcast<i32>(t156.y);
    r13.z = t156.z;
    // 249: add r13.xyz, -r12.xyzx, r13.xyzx
    let t157 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t157.x);
    r13i.y = bitcast<i32>(t157.y);
    r13.z = t157.z;
    // 250: mad r12.xyz, cb4[23].y, r13.xyzx, r12.xyzx
    let t158 = m.ext[23].yyy * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r12i.x = bitcast<i32>(t158.x);
    r12i.y = bitcast<i32>(t158.y);
    r12.z = t158.z;
    // 251: sample_indexable(texture2d) r4.zw, r5.xyxx, t10.ywxz, s11
    let t159 = ac_sample(line_tex, 3u, r5.xy, vec4<f32>(0.0, 0.0, 0.0, 1.0)).xz;
    r4i.z = bitcast<i32>(t159.x);
    r4.w = t159.y;
    // 252: mul r1.w, r4.z, cb4[2].w
    let t160 = bitcast<f32>(r4i.z) * m.ext[2].w;
    r1i.w = bitcast<i32>(t160);
    // 253: add r13.xyz, -r12.xyzx, cb4[2].xyzx
    let t161 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + m.ext[2].xyz;
    r13i.x = bitcast<i32>(t161.x);
    r13i.y = bitcast<i32>(t161.y);
    r13.z = t161.z;
    // 254: mad r12.xyz, r1.w, r13.xyzx, r12.xyzx
    let t162 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r12i.x = bitcast<i32>(t162.x);
    r12i.y = bitcast<i32>(t162.y);
    r12.z = t162.z;
    // 255: mad r13.xyz, r2.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t163 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r13i.x = bitcast<i32>(t163.x);
    r13i.y = bitcast<i32>(t163.y);
    r13.z = t163.z;
    // 256: dp3 r8.x, r8.xyzx, r6.xyzx
    let t164 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), r6.xyz);
    r8i.x = bitcast<i32>(t164);
    // 257: dp3 r8.y, r10.xyzx, r6.xyzx
    let t165 = dot(r10.xyz, r6.xyz);
    r8i.y = bitcast<i32>(t165);
    // 258: dp3 r8.z, r11.xyzx, r6.xyzx
    r8.z = dot(r11.xyz, r6.xyz);
    // 259: dp3 r1.w, r8.xyzx, r1.xyzx
    let t166 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t166);
    // 260: add r1.w, -r1.w, l(1.00000000e+00)
    let t167 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t167);
    // 261: max r3.w, r1.w, l(9.99999975e-05)
    let t168 = max(bitcast<f32>(r1i.w), 0.0001);
    r3i.w = bitcast<i32>(t168);
    // 262: mul r4.z, r3.w, r3.w
    let t169 = bitcast<f32>(r3i.w) * bitcast<f32>(r3i.w);
    r4i.z = bitcast<i32>(t169);
    // 263: mul r3.w, r3.w, r4.z
    let t170 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.z);
    r3i.w = bitcast<i32>(t170);
    // 264: mad r3.w, r3.w, l(1.20000000e+01), l(3.00000012e-01)
    let t171 = bitcast<f32>(r3i.w) * 12.0 + 0.3;
    r3i.w = bitcast<i32>(t171);
    // 265: mul r6.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r6 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 266: round_ni r8.xyzw, r6.xyzw
    let t172 = floor(r6.xyzw);
    r8i.x = bitcast<i32>(t172.x);
    r8i.y = bitcast<i32>(t172.y);
    r8.z = t172.z;
    r8i.w = bitcast<i32>(t172.w);
    // 267: frc r6.xyzw, r6.xyzw
    r6 = fract(r6.xyzw);
    // 268: mul r10.xyzw, r6.xyzw, r6.xyzw
    let t173 = r6.xyzw * r6.xyzw;
    r10.x = t173.x;
    r10.y = t173.y;
    r10.z = t173.z;
    r10i.w = bitcast<i32>(t173.w);
    // 269: mad r6.xyzw, -r6.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r6 = (-r6.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 270: mul r11.xyzw, r6.xyzw, r10.xyzw
    let t174 = r6.xyzw * vec4<f32>(r10.x, r10.y, r10.z, bitcast<f32>(r10i.w));
    r11.x = t174.x;
    r11.y = t174.y;
    r11.z = t174.z;
    r11i.w = bitcast<i32>(t174.w);
    // 271: add r14.xyzw, r8.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t175 = vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r14i.x = bitcast<i32>(t175.x);
    r14i.y = bitcast<i32>(t175.y);
    r14i.z = bitcast<i32>(t175.z);
    r14i.w = bitcast<i32>(t175.w);
    // 272: add r15.xyzw, r8.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t176 = vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    r15i.x = bitcast<i32>(t176.x);
    r15i.y = bitcast<i32>(t176.y);
    r15i.z = bitcast<i32>(t176.z);
    r15i.w = bitcast<i32>(t176.w);
    // 273: dp2 r4.z, r8.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t177 = dot(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), vec2<f32>(12.9898, 78.233));
    r4i.z = bitcast<i32>(t177);
    // 274: sincos r4.z, null, r4.z
    let t178 = sin(bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t178);
    // 275: mul r4.z, r4.z, l(4.37585469e+04)
    let t179 = bitcast<f32>(r4i.z) * 43758.547;
    r4i.z = bitcast<i32>(t179);
    // 276: frc r4.z, r4.z
    let t180 = fract(bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t180);
    // 277: dp2 r5.z, r14.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)), vec2<f32>(12.9898, 78.233));
    // 278: sincos r5.z, null, r5.z
    r5.z = sin(r5.z);
    // 279: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 280: dp2 r5.w, r14.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t181 = dot(vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t181);
    // 281: sincos r5.w, null, r5.w
    let t182 = sin(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t182);
    // 282: mul r5.w, r5.w, l(4.37585469e+04)
    let t183 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t183);
    // 283: frc r5.zw, r5.zzzw
    let t184 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t184.x;
    r5i.w = bitcast<i32>(t184.y);
    // 284: dp2 r8.x, r15.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t185 = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(12.9898, 78.233));
    r8i.x = bitcast<i32>(t185);
    // 285: sincos r8.x, null, r8.x
    let t186 = sin(bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t186);
    // 286: mul r8.x, r8.x, l(4.37585469e+04)
    let t187 = bitcast<f32>(r8i.x) * 43758.547;
    r8i.x = bitcast<i32>(t187);
    // 287: frc r8.x, r8.x
    let t188 = fract(bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t188);
    // 288: mad r6.xyzw, -r10.xyzw, r6.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r6 = (-vec4<f32>(r10.x, r10.y, r10.z, bitcast<f32>(r10i.w))) * r6.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 289: mul r5.z, r5.z, r11.x
    r5.z = r5.z * r11.x;
    // 290: mad r4.z, r6.x, r4.z, r5.z
    let t189 = r6.x * bitcast<f32>(r4i.z) + r5.z;
    r4i.z = bitcast<i32>(t189);
    // 291: mul r5.z, r8.x, r11.x
    r5.z = bitcast<f32>(r8i.x) * r11.x;
    // 292: mad r5.z, r6.x, r5.w, r5.z
    r5.z = r6.x * bitcast<f32>(r5i.w) + r5.z;
    // 293: mul r5.z, r5.z, r11.y
    r5.z = r5.z * r11.y;
    // 294: mad r4.z, r6.y, r4.z, r5.z
    let t190 = r6.y * bitcast<f32>(r4i.z) + r5.z;
    r4i.z = bitcast<i32>(t190);
    // 295: add r10.xyzw, r8.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t191 = vec4<f32>(r8.z, bitcast<f32>(r8i.w), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r10.x = t191.x;
    r10.y = t191.y;
    r10.z = t191.z;
    r10i.w = bitcast<i32>(t191.w);
    // 296: dp2 r5.z, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(vec2<f32>(r8.z, bitcast<f32>(r8i.w)), vec2<f32>(12.9898, 78.233));
    // 297: sincos r5.z, null, r5.z
    r5.z = sin(r5.z);
    // 298: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 299: dp2 r5.w, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t192 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t192);
    // 300: sincos r5.w, null, r5.w
    let t193 = sin(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t193);
    // 301: mul r5.w, r5.w, l(4.37585469e+04)
    let t194 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t194);
    // 302: frc r5.zw, r5.zzzw
    let t195 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t195.x;
    r5i.w = bitcast<i32>(t195.y);
    // 303: dp2 r6.x, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.x = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 304: sincos r6.x, null, r6.x
    r6.x = sin(r6.x);
    // 305: mul r6.x, r6.x, l(4.37585469e+04)
    r6.x = r6.x * 43758.547;
    // 306: dp2 r6.y, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.y = dot(vec2<f32>(r10.z, bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    // 307: sincos r6.y, null, r6.y
    r6.y = sin(r6.y);
    // 308: mul r6.y, r6.y, l(4.37585469e+04)
    r6.y = r6.y * 43758.547;
    // 309: frc r6.xy, r6.xyxx
    let t196 = fract(r6.xy);
    r6.x = t196.x;
    r6.y = t196.y;
    // 310: mul r5.w, r5.w, r11.z
    let t197 = bitcast<f32>(r5i.w) * r11.z;
    r5i.w = bitcast<i32>(t197);
    // 311: mad r5.z, r6.z, r5.z, r5.w
    r5.z = r6.z * r5.z + bitcast<f32>(r5i.w);
    // 312: mul r5.w, r6.y, r11.z
    let t198 = r6.y * r11.z;
    r5i.w = bitcast<i32>(t198);
    // 313: mad r5.w, r6.z, r6.x, r5.w
    let t199 = r6.z * r6.x + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t199);
    // 314: mul r5.w, r5.w, r11.w
    let t200 = bitcast<f32>(r5i.w) * bitcast<f32>(r11i.w);
    r5i.w = bitcast<i32>(t200);
    // 315: mad r5.z, r6.w, r5.z, r5.w
    r5.z = r6.w * r5.z + bitcast<f32>(r5i.w);
    // 316: mul r5.z, r5.z, l(2.50000000e-01)
    r5.z = r5.z * 0.25;
    // 317: mad r4.z, r4.z, l(1.25000000e-01), r5.z
    let t201 = bitcast<f32>(r4i.z) * 0.125 + r5.z;
    r4i.z = bitcast<i32>(t201);
    // 318: mul r5.zw, v5.xxxy, l(0.00000000e+00, 0.00000000e+00, 3.20000000e+01, 3.20000000e+01)
    let t202 = v5.xy * vec2<f32>(32.0, 32.0);
    r5.z = t202.x;
    r5i.w = bitcast<i32>(t202.y);
    // 319: round_ni r6.xy, r5.zwzz
    let t203 = floor(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r6.x = t203.x;
    r6.y = t203.y;
    // 320: frc r5.zw, r5.zzzw
    let t204 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t204.x;
    r5i.w = bitcast<i32>(t204.y);
    // 321: mul r6.zw, r5.zzzw, r5.zzzw
    let t205 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * vec2<f32>(r5.z, bitcast<f32>(r5i.w));
    r6.z = t205.x;
    r6.w = t205.y;
    // 322: mad r5.zw, -r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t206 = (-vec2<f32>(r5.z, bitcast<f32>(r5i.w))) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r5.z = t206.x;
    r5i.w = bitcast<i32>(t206.y);
    // 323: mul r8.xy, r5.zwzz, r6.zwzz
    let t207 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * r6.zw;
    r8i.x = bitcast<i32>(t207.x);
    r8i.y = bitcast<i32>(t207.y);
    // 324: add r10.xyzw, r6.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t208 = r6.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r10.x = t208.x;
    r10.y = t208.y;
    r10.z = t208.z;
    r10i.w = bitcast<i32>(t208.w);
    // 325: add r8.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t209 = r6.xy + vec2<f32>(1.0, 1.0);
    r8.z = t209.x;
    r8i.w = bitcast<i32>(t209.y);
    // 326: dp2 r6.x, r6.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.x = dot(r6.xy, vec2<f32>(12.9898, 78.233));
    // 327: sincos r6.x, null, r6.x
    r6.x = sin(r6.x);
    // 328: mul r6.x, r6.x, l(4.37585469e+04)
    r6.x = r6.x * 43758.547;
    // 329: dp2 r6.y, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.y = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 330: sincos r6.y, null, r6.y
    r6.y = sin(r6.y);
    // 331: mul r6.y, r6.y, l(4.37585469e+04)
    r6.y = r6.y * 43758.547;
    // 332: frc r6.xy, r6.xyxx
    let t210 = fract(r6.xy);
    r6.x = t210.x;
    r6.y = t210.y;
    // 333: dp2 r9.w, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r9.w = dot(vec2<f32>(r10.z, bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    // 334: sincos r9.w, null, r9.w
    r9.w = sin(r9.w);
    // 335: mul r9.w, r9.w, l(4.37585469e+04)
    r9.w = r9.w * 43758.547;
    // 336: frc r9.w, r9.w
    r9.w = fract(r9.w);
    // 337: dp2 r8.z, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r8.z = dot(vec2<f32>(r8.z, bitcast<f32>(r8i.w)), vec2<f32>(12.9898, 78.233));
    // 338: sincos r8.z, null, r8.z
    r8.z = sin(r8.z);
    // 339: mul r8.z, r8.z, l(4.37585469e+04)
    r8.z = r8.z * 43758.547;
    // 340: frc r8.z, r8.z
    r8.z = fract(r8.z);
    // 341: mad r5.zw, -r6.zzzw, r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t211 = (-r6.zw) * vec2<f32>(r5.z, bitcast<f32>(r5i.w)) + vec2<f32>(1.0, 1.0);
    r5.z = t211.x;
    r5i.w = bitcast<i32>(t211.y);
    // 342: mul r6.y, r6.y, r8.x
    r6.y = r6.y * bitcast<f32>(r8i.x);
    // 343: mad r6.x, r5.z, r6.x, r6.y
    r6.x = r5.z * r6.x + r6.y;
    // 344: mul r6.y, r8.z, r8.x
    r6.y = r8.z * bitcast<f32>(r8i.x);
    // 345: mad r5.z, r5.z, r9.w, r6.y
    r5.z = r5.z * r9.w + r6.y;
    // 346: mul r5.z, r5.z, r8.y
    r5.z = r5.z * bitcast<f32>(r8i.y);
    // 347: mad r5.z, r5.w, r6.x, r5.z
    r5.z = bitcast<f32>(r5i.w) * r6.x + r5.z;
    // 348: mad r4.z, r5.z, l(5.00000000e-01), r4.z
    let t212 = r5.z * 0.5 + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t212);
    // 349: min r3.w, r3.w, l(1.00000000e+00)
    let t213 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t213);
    // 350: mul r4.z, r4.z, l(7.50000000e-01)
    let t214 = bitcast<f32>(r4i.z) * 0.75;
    r4i.z = bitcast<i32>(t214);
    // 351: max r3.w, r3.w, r4.z
    let t215 = max(bitcast<f32>(r3i.w), bitcast<f32>(r4i.z));
    r3i.w = bitcast<i32>(t215);
    // 352: add r6.xyz, -r12.xyzx, r13.xyzx
    let t216 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r6.x = t216.x;
    r6.y = t216.y;
    r6.z = t216.z;
    // 353: mad r6.xyz, r3.w, r6.xyzx, r12.xyzx
    let t217 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r6.x = t217.x;
    r6.y = t217.y;
    r6.z = t217.z;
    // 354: mul_sat r1.w, r1.w, l(2.40000000e+01)
    let t218 = saturate(bitcast<f32>(r1i.w) * 24.0);
    r1i.w = bitcast<i32>(t218);
    // 355: add r1.w, -r1.w, l(1.00000000e+00)
    let t219 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t219);
    // 356: add_sat r6.xyz, r1.w, r6.xyzx
    let t220 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r6.xyz);
    r6.x = t220.x;
    r6.y = t220.y;
    r6.z = t220.z;
    // 357: add r6.xyz, -r12.xyzx, r6.xyzx
    let t221 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + r6.xyz;
    r6.x = t221.x;
    r6.y = t221.y;
    r6.z = t221.z;
    // 358: mad r6.xyz, r2.w, r6.xyzx, r12.xyzx
    let t222 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r6.x = t222.x;
    r6.y = t222.y;
    r6.z = t222.z;
    // 359: dp3 r1.w, r1.xyzx, r7.xyzx
    let t223 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r7.xyz);
    r1i.w = bitcast<i32>(t223);
    // 360: mul r3.w, cb4[19].x, l(3.00000012e-01)
    let t224 = m.ext[19].x * 0.3;
    r3i.w = bitcast<i32>(t224);
    // 361: max r3.w, r3.w, cb4[21].w
    let t225 = max(bitcast<f32>(r3i.w), m.ext[21].w);
    r3i.w = bitcast<i32>(t225);
    // 362: mad_sat r4.z, r1.w, l(-3.49999994e-01), l(9.49999988e-01)
    let t226 = saturate(bitcast<f32>(r1i.w) * -0.35 + 0.95);
    r4i.z = bitcast<i32>(t226);
    // 363: mad r8.xyz, r6.xyzx, r4.z, -r6.xyzx
    let t227 = r6.xyz * vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) + (-r6.xyz);
    r8i.x = bitcast<i32>(t227.x);
    r8i.y = bitcast<i32>(t227.y);
    r8.z = t227.z;
    // 364: mad r6.xyz, r3.w, r8.xyzx, r6.xyzx
    let t228 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + r6.xyz;
    r6.x = t228.x;
    r6.y = t228.y;
    r6.z = t228.z;
    // 365: mad_sat r6.xyz, cb4[21].w, r9.xyzx, r6.xyzx
    let t229 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r6.xyz);
    r6.x = t229.x;
    r6.y = t229.y;
    r6.z = t229.z;
    // 366: ge r3.w, r6.y, r6.z
    r3i.w = select(i32(0i), i32(-1i), r6.y >= r6.z);
    // 367: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 368: mov r8.xy, r6.zyzz
    let t230 = vec2<i32>(bitcast<i32>(r6.z), bitcast<i32>(r6.y));
    r8i.x = t230.x;
    r8i.y = t230.y;
    // 369: mov r8.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t231 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r8.z = bitcast<f32>(t231.x);
    r8i.w = t231.y;
    // 370: add r9.xy, r6.yzyy, -r8.xyxx
    let t232 = r6.yz + (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r9i.x = bitcast<i32>(t232.x);
    r9i.y = bitcast<i32>(t232.y);
    // 371: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t233 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r9i.z = t233.x;
    r9.w = bitcast<f32>(t233.y);
    // 372: mad r8.xyzw, r3.w, r9.xyzw, r8.xyzw
    let t234 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t234.x);
    r8i.y = bitcast<i32>(t234.y);
    r8.z = t234.z;
    r8i.w = bitcast<i32>(t234.w);
    // 373: ge r3.w, r6.x, r8.x
    r3i.w = select(i32(0i), i32(-1i), r6.x >= bitcast<f32>(r8i.x));
    // 374: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 375: mov r9.xyz, r8.xywx
    let t235 = r8i.xyw;
    r9i.x = t235.x;
    r9i.y = t235.y;
    r9i.z = t235.z;
    // 376: mov r9.w, r6.x
    r9.w = r6.x;
    // 377: mov r8.xyw, r9.wywx
    let t236 = vec3<i32>(bitcast<i32>(r9.w), r9i.y, r9i.x);
    r8i.x = t236.x;
    r8i.y = t236.y;
    r8i.w = t236.z;
    // 378: add r8.xyzw, -r9.xyzw, r8.xyzw
    let t237 = (-vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t237.x);
    r8i.y = bitcast<i32>(t237.y);
    r8.z = t237.z;
    r8i.w = bitcast<i32>(t237.w);
    // 379: mad r8.xyzw, r3.w, r8.xyzw, r9.xyzw
    let t238 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w);
    r8i.x = bitcast<i32>(t238.x);
    r8i.y = bitcast<i32>(t238.y);
    r8.z = t238.z;
    r8i.w = bitcast<i32>(t238.w);
    // 380: min r3.w, r8.y, r8.w
    let t239 = min(bitcast<f32>(r8i.y), bitcast<f32>(r8i.w));
    r3i.w = bitcast<i32>(t239);
    // 381: add r3.w, -r3.w, r8.x
    let t240 = (-bitcast<f32>(r3i.w)) + bitcast<f32>(r8i.x);
    r3i.w = bitcast<i32>(t240);
    // 382: add r4.z, -r8.y, r8.w
    let t241 = (-bitcast<f32>(r8i.y)) + bitcast<f32>(r8i.w);
    r4i.z = bitcast<i32>(t241);
    // 383: mad r5.z, r3.w, l(6.00000000e+00), l(1.00000001e-10)
    r5.z = bitcast<f32>(r3i.w) * 6.0 + 1.0e-10;
    // 384: div r4.z, r4.z, r5.z
    let t242 = bitcast<f32>(r4i.z) / r5.z;
    r4i.z = bitcast<i32>(t242);
    // 385: add r4.z, r4.z, r8.z
    let t243 = bitcast<f32>(r4i.z) + r8.z;
    r4i.z = bitcast<i32>(t243);
    // 386: add r5.z, r8.x, l(1.00000001e-10)
    r5.z = bitcast<f32>(r8i.x) + 1.0e-10;
    // 387: div r3.w, r3.w, r5.z
    let t244 = bitcast<f32>(r3i.w) / r5.z;
    r3i.w = bitcast<i32>(t244);
    // 388: mul r5.z, r8.x, l(5.00000000e+01)
    r5.z = bitcast<f32>(r8i.x) * 50.0;
    // 389: min r5.z, r5.z, l(1.00000000e+00)
    r5.z = min(r5.z, 1.0);
    // 390: mad r5.w, r3.w, l(5.00000000e-01), l(5.00000000e-01)
    let t245 = bitcast<f32>(r3i.w) * 0.5 + 0.5;
    r5i.w = bitcast<i32>(t245);
    // 391: mul r5.z, r5.z, r5.w
    r5.z = r5.z * bitcast<f32>(r5i.w);
    // 392: mad r5.w, r8.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t246 = bitcast<f32>(r8i.x) * -0.4 + 1.2;
    r5i.w = bitcast<i32>(t246);
    // 393: mul_sat r5.z, r5.w, r5.z
    r5.z = saturate(bitcast<f32>(r5i.w) * r5.z);
    // 394: add r8.xyz, |r4.z|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t247 = abs(vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r8i.x = bitcast<i32>(t247.x);
    r8i.y = bitcast<i32>(t247.y);
    r8.z = t247.z;
    // 395: frc r8.xyz, r8.xyzx
    let t248 = fract(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z));
    r8i.x = bitcast<i32>(t248.x);
    r8i.y = bitcast<i32>(t248.y);
    r8.z = t248.z;
    // 396: mad r8.xyz, r8.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t249 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r8i.x = bitcast<i32>(t249.x);
    r8i.y = bitcast<i32>(t249.y);
    r8.z = t249.z;
    // 397: add_sat r8.xyz, |r8.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t250 = saturate(abs(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r8i.x = bitcast<i32>(t250.x);
    r8i.y = bitcast<i32>(t250.y);
    r8.z = t250.z;
    // 398: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t251 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t251.x);
    r8i.y = bitcast<i32>(t251.y);
    r8.z = t251.z;
    // 399: mad r8.xyz, r5.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t252 = r5.zzz * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t252.x);
    r8i.y = bitcast<i32>(t252.y);
    r8.z = t252.z;
    // 400: add_sat r3.w, r3.w, r3.w
    let t253 = saturate(bitcast<f32>(r3i.w) + bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t253);
    // 401: mad r8.xyz, r8.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t254 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r8i.x = bitcast<i32>(t254.x);
    r8i.y = bitcast<i32>(t254.y);
    r8.z = t254.z;
    // 402: mad r8.xyz, r3.w, r8.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t255 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r8i.x = bitcast<i32>(t255.x);
    r8i.y = bitcast<i32>(t255.y);
    r8.z = t255.z;
    // 403: dp3 r3.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t256 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t256);
    // 404: add r9.xyz, -r8.xyzx, r3.w
    let t257 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r9i.x = bitcast<i32>(t257.x);
    r9i.y = bitcast<i32>(t257.y);
    r9i.z = bitcast<i32>(t257.z);
    // 405: mad r9.xyz, r9.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t258 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r9i.x = bitcast<i32>(t258.x);
    r9i.y = bitcast<i32>(t258.y);
    r9i.z = bitcast<i32>(t258.z);
    // 406: add r10.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t259 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r10.x = t259.x;
    r10.y = t259.y;
    r10.z = t259.z;
    // 407: dp3 r3.w, r10.xyzx, r10.xyzx
    let t260 = dot(r10.xyz, r10.xyz);
    r3i.w = bitcast<i32>(t260);
    // 408: rsq r3.w, r3.w
    let t261 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t261);
    // 409: mul r10.xyz, r3.w, r10.xyzx
    let t262 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r10.xyz;
    r10.x = t262.x;
    r10.y = t262.y;
    r10.z = t262.z;
    // 410: dp3 r3.w, r10.xyzx, r7.xyzx
    let t263 = dot(r10.xyz, r7.xyz);
    r3i.w = bitcast<i32>(t263);
    // 411: add r3.w, r3.w, l(1.00000000e+00)
    let t264 = bitcast<f32>(r3i.w) + 1.0;
    r3i.w = bitcast<i32>(t264);
    // 412: mad_sat r10.y, r3.w, l(-5.00000000e-01), l(1.00000000e+00)
    r10.y = saturate(bitcast<f32>(r3i.w) * -0.5 + 1.0);
    // 413: mul r3.w, r10.y, l(5.00000000e-01)
    let t265 = r10.y * 0.5;
    r3i.w = bitcast<i32>(t265);
    // 414: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t266 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t266.x);
    r9i.y = bitcast<i32>(t266.y);
    r9i.z = bitcast<i32>(t266.z);
    // 415: mad r9.xyz, r3.w, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t267 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t267.x);
    r9i.y = bitcast<i32>(t267.y);
    r9i.z = bitcast<i32>(t267.z);
    // 416: mul r9.xyz, r6.xyzx, r9.xyzx
    let t268 = r6.xyz * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t268.x);
    r9i.y = bitcast<i32>(t268.y);
    r9i.z = bitcast<i32>(t268.z);
    // 417: mad r11.xyz, r9.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t269 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r11.x = t269.x;
    r11.y = t269.y;
    r11.z = t269.z;
    // 418: add r3.w, r11.y, r11.x
    let t270 = r11.y + r11.x;
    r3i.w = bitcast<i32>(t270);
    // 419: add r3.w, r11.z, r3.w
    let t271 = r11.z + bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t271);
    // 420: mad r12.xyz, r3.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t272 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r12i.x = bitcast<i32>(t272.x);
    r12i.y = bitcast<i32>(t272.y);
    r12.z = t272.z;
    // 421: mad r3.w, r12.x, l(7.50000000e-01), l(1.00000000e+00)
    let t273 = bitcast<f32>(r12i.x) * 0.75 + 1.0;
    r3i.w = bitcast<i32>(t273);
    // 422: and r4.z, v10.x, l(1065353216)
    r4i.z = select(0i, -1i, front) & 1065353216i;
    // 423: mul r13.xyz, r4.z, v7.xyzx
    let t274 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * v7.xyz;
    r13i.x = bitcast<i32>(t274.x);
    r13i.y = bitcast<i32>(t274.y);
    r13.z = t274.z;
    // 424: dp3 r5.z, r13.xyzx, r13.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    // 425: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 426: mul r13.xzw, r5.z, r13.xxyz
    let t275 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t275.x);
    r13.z = t275.y;
    r13i.w = bitcast<i32>(t275.z);
    // 427: dp3 r5.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t276 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.w = bitcast<i32>(t276);
    // 428: mul_sat r5.w, r5.w, l(1.00000000e+01)
    let t277 = saturate(bitcast<f32>(r5i.w) * 10.0);
    r5i.w = bitcast<i32>(t277);
    // 429: mad r6.w, r5.w, l(-2.00000000e+00), l(3.00000000e+00)
    r6.w = bitcast<f32>(r5i.w) * -2.0 + 3.0;
    // 430: mul r5.w, r5.w, r5.w
    let t278 = bitcast<f32>(r5i.w) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t278);
    // 431: mul r5.w, r5.w, r6.w
    let t279 = bitcast<f32>(r5i.w) * r6.w;
    r5i.w = bitcast<i32>(t279);
    // 432: min r5.w, r5.w, l(1.00000000e+00)
    let t280 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t280);
    // 433: mad r14.xyz, cb0[6].xyzx, r0.w, -r1.xyzx
    let t281 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r14i.x = bitcast<i32>(t281.x);
    r14i.y = bitcast<i32>(t281.y);
    r14i.z = bitcast<i32>(t281.z);
    // 434: mad r14.xyz, r5.w, r14.xyzx, r1.xyzx
    let t282 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r14i.x = bitcast<i32>(t282.x);
    r14i.y = bitcast<i32>(t282.y);
    r14i.z = bitcast<i32>(t282.z);
    // 435: dp3 r0.w, r14.xyzx, r7.xyzx
    let t283 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), r7.xyz);
    r0i.w = bitcast<i32>(t283);
    // 436: mov_sat r5.w, r0.w
    let t284 = saturate(bitcast<f32>(r0i.w));
    r5i.w = bitcast<i32>(t284);
    // 437: max r6.w, cb4[23].z, l(1.00000005e-03)
    r6.w = max(m.ext[23].z, 0.001);
    // 438: min r6.w, r6.w, l(1.00000000e+00)
    r6.w = min(r6.w, 1.0);
    // 439: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 440: mul r8.w, r6.w, r4.y
    let t285 = r6.w * r4.y;
    r8i.w = bitcast<i32>(t285);
    // 441: mul r9.w, r8.w, cb4[10].z
    r9.w = bitcast<f32>(r8i.w) * m.ext[10].z;
    // 442: mov_sat r9.w, r9.w
    r9.w = saturate(r9.w);
    // 443: add r9.w, -r9.w, l(1.00000000e+00)
    r9.w = (-r9.w) + 1.0;
    // 444: mul r5.w, r5.w, r9.w
    let t286 = bitcast<f32>(r5i.w) * r9.w;
    r5i.w = bitcast<i32>(t286);
    // 445: mul r5.w, r5.w, l(9.52381015e-01)
    let t287 = bitcast<f32>(r5i.w) * 0.952381;
    r5i.w = bitcast<i32>(t287);
    // 446: sample_c_lz_indexable(texture2d) r10.z, v4.xyxx, t14.x, s0, v4.z
    r10.z = ac_shadow;
    // 447: add r10.w, -cb3[27].x, l(1.00000000e+00)
    let t288 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r10i.w = bitcast<i32>(t288);
    // 448: mad r10.z, r10.z, cb3[27].x, r10.w
    r10.z = r10.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r10i.w);
    // 449: ge r10.w, l(0.00000000e+00), v4.z
    r10i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 450: ge r11.w, v4.z, l(1.00000000e+00)
    r11i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 451: or r10.w, r10.w, r11.w
    r10i.w = r10i.w | r11i.w;
    // 452: movc r10.z, r10.w, l(1.00000000e+00), r10.z
    r10.z = select(r10.z, 1.0, (r10i.w != i32(0i)));
    // 453: mul r10.z, r10.z, cb2[11].z
    r10.z = r10.z * vec4<f32>(0.0, 0.0, 1.0, 0.0).z;
    // 454: sample_indexable(texture2d) r5.w, r5.w, t11.xzwy, s12
    let t289 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), 0.0).y;
    r5i.w = bitcast<i32>(t289);
    // 455: div r0.xy, r0.xyxx, v1.w
    let t290 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t290.x);
    r0i.y = bitcast<i32>(t290.y);
    // 456: min r10.w, cb0[11].x, cb2[11].y
    let t291 = min(vec4<f32>(0.0).x, vec4<f32>(0.0, 0.0, 1.0, 0.0).y);
    r10i.w = bitcast<i32>(t291);
    // 457: ftoi r10.w, r10.w
    r10i.w = i32(bitcast<f32>(r10i.w));
    // 458: add r14.xyz, v2.xyzx, -cb0[20].xyzx
    let t292 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r14i.x = bitcast<i32>(t292.x);
    r14i.y = bitcast<i32>(t292.y);
    r14i.z = bitcast<i32>(t292.z);
    // 459: dp3 r11.w, r14.xyzx, r14.xyzx
    let t293 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r11i.w = bitcast<i32>(t293);
    // 460: mad_sat r11.w, r11.w, cb3[31].x, cb3[31].y
    let t294 = saturate(bitcast<f32>(r11i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r11i.w = bitcast<i32>(t294);
    // 461: mov r14.xyz, l(0, 0, 0, 0)
    let t295 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t295.x;
    r14i.y = t295.y;
    r14i.z = t295.z;
    // 462: mov r12.x, l(0)
    r12i.x = 0i;
    // 463: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 464: uge r14.w, r12.x, r10.w
        r14i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.x) >= bitcast<u32>(r10i.w));
        // 465: breakp_nz r14.w
        if (r14i.w != 0i) { break; }
        // 466: ushr r14.w, r12.x, l(2)
        r14i.w = bitcast<i32>(bitcast<u32>(r12i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 467: and r15.x, r12.x, l(3)
        r15i.x = r12i.x & 3i;
        // 468: dp4 r14.w, cb2[r14.w + 12].xyzw, icb[r15.x + 0].xyzw
        let t296 = dot(ac_per_draw(r14i.w + 12).xyzw, ac_cloth_icb[r15i.x + 0].xyzw);
        r14i.w = bitcast<i32>(t296);
        // 469: ftoi r14.w, r14.w
        r14i.w = i32(bitcast<f32>(r14i.w));
        // 470: mad r15.xyz, -v2.xyzx, cb1[r14.w + 0].w, cb1[r14.w + 0].xyzx
        let t297 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r15i.x = bitcast<i32>(t297.x);
        r15i.y = bitcast<i32>(t297.y);
        r15i.z = bitcast<i32>(t297.z);
        // 471: dp3 r15.w, r15.xyzx, r15.xyzx
        let t298 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r15i.w = bitcast<i32>(t298);
        // 472: max r15.w, r15.w, l(6.10351563e-05)
        let t299 = max(bitcast<f32>(r15i.w), 6.1035156e-5);
        r15i.w = bitcast<i32>(t299);
        // 473: rsq r16.x, r15.w
        let t300 = inverseSqrt(bitcast<f32>(r15i.w));
        r16i.x = bitcast<i32>(t300);
        // 474: mul r15.xyz, r15.xyzx, r16.x
        let t301 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
        r15i.x = bitcast<i32>(t301.x);
        r15i.y = bitcast<i32>(t301.y);
        r15i.z = bitcast<i32>(t301.z);
        // 475: rcp r16.x, r15.w
        let t302 = 1.0 / bitcast<f32>(r15i.w);
        r16i.x = bitcast<i32>(t302);
        // 476: mul r15.w, r15.w, cb1[r14.w + 512].x
        let t303 = bitcast<f32>(r15i.w) * vec4<f32>(0.0).x;
        r15i.w = bitcast<i32>(t303);
        // 477: mad r15.w, -r15.w, r15.w, l(1.00000000e+00)
        let t304 = (-bitcast<f32>(r15i.w)) * bitcast<f32>(r15i.w) + 1.0;
        r15i.w = bitcast<i32>(t304);
        // 478: max r15.w, r15.w, l(0.00000000e+00)
        let t305 = max(bitcast<f32>(r15i.w), 0.0);
        r15i.w = bitcast<i32>(t305);
        // 479: mul r15.w, r15.w, r15.w
        let t306 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t306);
        // 480: mul r15.w, r15.w, r16.x
        let t307 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t307);
        // 481: dp3 r16.x, cb1[r14.w + 768].xyzx, r15.xyzx
        let t308 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r16i.x = bitcast<i32>(t308);
        // 482: mad_sat r16.x, r16.x, cb1[r14.w + 512].z, cb1[r14.w + 512].w
        let t309 = saturate(bitcast<f32>(r16i.x) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r16i.x = bitcast<i32>(t309);
        // 483: mul r16.x, r16.x, r16.x
        let t310 = bitcast<f32>(r16i.x) * bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t310);
        // 484: mul r15.w, r15.w, r16.x
        let t311 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t311);
        // 485: ftoi r16.x, cb3[r14.w + 33].w
        r16i.x = i32(vec4<f32>(0.0).w);
        // 486: ige r16.y, r16.x, l(0)
        r16i.y = select(i32(0i), i32(-1i), r16i.x >= 0i);
        // 487: if_nz r16.y
        if (r16i.y != 0i) {
            // 488: ne r16.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.w + 33].z
            r16i.y = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 489: if_nz r16.y
            if (r16i.y != 0i) {
                // 490: ge r16.yzw, |r15.zzzy|, |r15.xxyx|
                let t312 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.y = t312.x;
                r16i.z = t312.y;
                r16i.w = t312.z;
                // 491: and r16.y, r16.z, r16.y
                r16i.y = r16i.z & r16i.y;
                // 492: lt r17.xyz, -r15.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t313 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t313.x;
                r17i.y = t313.y;
                r17i.z = t313.z;
                // 493: movc r17.xy, r17.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t314 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r17i.x = t314.x;
                r17i.y = t314.y;
                // 494: and r16.z, r17.z, l(1065353216)
                r16i.z = r17i.z & 1065353216i;
                // 495: movc r16.z, r16.w, r17.y, r16.z
                r16i.z = select(r16i.z, r17i.y, (r16i.w != i32(0i)));
                // 496: movc r16.y, r16.y, r17.x, r16.z
                r16i.y = select(r16i.z, r17i.x, (r16i.y != i32(0i)));
                // 497: round_z r16.z, cb3[r14.w + 33].w
                let t315 = trunc(vec4<f32>(0.0).w);
                r16i.z = bitcast<i32>(t315);
                // 498: add r16.y, r16.y, r16.z
                let t316 = bitcast<f32>(r16i.y) + bitcast<f32>(r16i.z);
                r16i.y = bitcast<i32>(t316);
                // 499: ftoi r16.x, r16.y
                r16i.x = i32(bitcast<f32>(r16i.y));
                // 500: endif
            }
            // 501: ishl r16.x, r16.x, l(2)
            r16i.x = r16i.x << (bitcast<u32>(2i) & u32(31u));
            // 502: mul r17.xyzw, v2.y, cb3[r16.x + 290].xyzw
            let t317 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r17i.x = bitcast<i32>(t317.x);
            r17i.y = bitcast<i32>(t317.y);
            r17i.z = bitcast<i32>(t317.z);
            r17.w = t317.w;
            // 503: mad r17.xyzw, cb3[r16.x + 289].xyzw, v2.x, r17.xyzw
            let t318 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t318.x);
            r17i.y = bitcast<i32>(t318.y);
            r17i.z = bitcast<i32>(t318.z);
            r17.w = t318.w;
            // 504: mad r17.xyzw, cb3[r16.x + 291].xyzw, v2.z, r17.xyzw
            let t319 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t319.x);
            r17i.y = bitcast<i32>(t319.y);
            r17i.z = bitcast<i32>(t319.z);
            r17.w = t319.w;
            // 505: add r16.xyzw, r17.xyzw, cb3[r16.x + 292].xyzw
            let t320 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + vec4<f32>(0.0).xyzw;
            r16i.x = bitcast<i32>(t320.x);
            r16i.y = bitcast<i32>(t320.y);
            r16i.z = bitcast<i32>(t320.z);
            r16i.w = bitcast<i32>(t320.w);
            // 506: div r16.xyz, r16.xyzx, r16.w
            let t321 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t321.x);
            r16i.y = bitcast<i32>(t321.y);
            r16i.z = bitcast<i32>(t321.z);
            // 507: sample_c_lz_indexable(texture2d) r16.x, r16.xyxx, t15.x, s0, r16.z
            let t322 = 1.0;
            r16i.x = bitcast<i32>(t322);
            // 508: add r16.y, l(1.00000000e+00), -cb3[r14.w + 33].x
            let t323 = 1.0 + (-vec4<f32>(0.0).x);
            r16i.y = bitcast<i32>(t323);
            // 509: mad r16.x, r16.x, cb3[r14.w + 33].x, r16.y
            let t324 = bitcast<f32>(r16i.x) * vec4<f32>(0.0).x + bitcast<f32>(r16i.y);
            r16i.x = bitcast<i32>(t324);
            // 510: ge r16.y, l(0.00000000e+00), r16.z
            r16i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 511: ge r16.z, r16.z, l(1.00000000e+00)
            r16i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 512: or r16.y, r16.z, r16.y
            r16i.y = r16i.z | r16i.y;
            // 513: movc r16.x, r16.y, l(1.00000000e+00), r16.x
            r16i.x = select(r16i.x, bitcast<i32>(1.0), (r16i.y != i32(0i)));
            // 514: else
        } else {
            // 515: mov r16.x, l(1.00000000e+00)
            r16i.x = bitcast<i32>(1.0);
            // 516: endif
        }
        // 517: add r16.y, -r16.x, l(1.00000000e+00)
        let t325 = (-bitcast<f32>(r16i.x)) + 1.0;
        r16i.y = bitcast<i32>(t325);
        // 518: mad r16.x, r11.w, r16.y, r16.x
        let t326 = bitcast<f32>(r11i.w) * bitcast<f32>(r16i.y) + bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t326);
        // 519: and r16.y, cb2[10].x, cb1[r14.w + 1280].x
        r16i.y = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 520: mul r15.w, r15.w, r16.x
        let t327 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t327);
        // 521: mul r16.xzw, r15.w, cb1[r14.w + 256].xxyz
        let t328 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec4<f32>(0.0).xyz;
        r16i.x = bitcast<i32>(t328.x);
        r16i.z = bitcast<i32>(t328.y);
        r16i.w = bitcast<i32>(t328.z);
        // 522: dp3_sat r14.w, r7.xyzx, r15.xyzx
        let t329 = saturate(dot(r7.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))));
        r14i.w = bitcast<i32>(t329);
        // 523: mad r15.xyz, r16.xzwx, r14.w, r14.xyzx
        let t330 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t330.x);
        r15i.y = bitcast<i32>(t330.y);
        r15i.z = bitcast<i32>(t330.z);
        // 524: movc r14.xyz, r16.y, r15.xyzx, r14.xyzx
        let t331 = select(r14i.xyz, r15i.xyz, (r16i.yyy != vec3<i32>(0i)));
        r14i.x = t331.x;
        r14i.y = t331.y;
        r14i.z = t331.z;
        // 525: iadd r12.x, r12.x, l(1)
        r12i.x = r12i.x + 1i;
        // 526: endloop
    }
    // 527: mov r15.xyz, l(0, 0, 0, 0)
    let t332 = vec3<i32>(0i, 0i, 0i);
    r15i.x = t332.x;
    r15i.y = t332.y;
    r15i.z = t332.z;
    // 528: mov r12.x, l(0)
    r12i.x = 0i;
    // 529: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 530: uge r14.w, r12.x, r10.w
        r14i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.x) >= bitcast<u32>(r10i.w));
        // 531: breakp_nz r14.w
        if (r14i.w != 0i) { break; }
        // 532: ushr r14.w, r12.x, l(2)
        r14i.w = bitcast<i32>(bitcast<u32>(r12i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 533: and r15.w, r12.x, l(3)
        r15i.w = r12i.x & 3i;
        // 534: dp4 r14.w, cb2[r14.w + 12].xyzw, icb[r15.w + 0].xyzw
        let t333 = dot(ac_per_draw(r14i.w + 12).xyzw, ac_cloth_icb[r15i.w + 0].xyzw);
        r14i.w = bitcast<i32>(t333);
        // 535: ftoi r14.w, r14.w
        r14i.w = i32(bitcast<f32>(r14i.w));
        // 536: mad r16.xyz, -v2.xyzx, cb1[r14.w + 0].w, cb1[r14.w + 0].xyzx
        let t334 = (-v2.xyz) * vec4<f32>(0.0).www + vec4<f32>(0.0).xyz;
        r16i.x = bitcast<i32>(t334.x);
        r16i.y = bitcast<i32>(t334.y);
        r16i.z = bitcast<i32>(t334.z);
        // 537: dp3 r15.w, r16.xyzx, r16.xyzx
        let t335 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r15i.w = bitcast<i32>(t335);
        // 538: max r15.w, r15.w, l(6.10351563e-05)
        let t336 = max(bitcast<f32>(r15i.w), 6.1035156e-5);
        r15i.w = bitcast<i32>(t336);
        // 539: rsq r16.w, r15.w
        let t337 = inverseSqrt(bitcast<f32>(r15i.w));
        r16i.w = bitcast<i32>(t337);
        // 540: mul r16.xyz, r16.w, r16.xyzx
        let t338 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r16i.x = bitcast<i32>(t338.x);
        r16i.y = bitcast<i32>(t338.y);
        r16i.z = bitcast<i32>(t338.z);
        // 541: rcp r16.w, r15.w
        let t339 = 1.0 / bitcast<f32>(r15i.w);
        r16i.w = bitcast<i32>(t339);
        // 542: mul r15.w, r15.w, cb1[r14.w + 512].x
        let t340 = bitcast<f32>(r15i.w) * vec4<f32>(0.0).x;
        r15i.w = bitcast<i32>(t340);
        // 543: mad r15.w, -r15.w, r15.w, l(1.00000000e+00)
        let t341 = (-bitcast<f32>(r15i.w)) * bitcast<f32>(r15i.w) + 1.0;
        r15i.w = bitcast<i32>(t341);
        // 544: max r15.w, r15.w, l(0.00000000e+00)
        let t342 = max(bitcast<f32>(r15i.w), 0.0);
        r15i.w = bitcast<i32>(t342);
        // 545: mul r15.w, r15.w, r15.w
        let t343 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t343);
        // 546: mul r15.w, r15.w, r16.w
        let t344 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t344);
        // 547: dp3 r16.w, cb1[r14.w + 768].xyzx, r16.xyzx
        let t345 = dot(vec4<f32>(0.0).xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r16i.w = bitcast<i32>(t345);
        // 548: mad_sat r16.w, r16.w, cb1[r14.w + 512].z, cb1[r14.w + 512].w
        let t346 = saturate(bitcast<f32>(r16i.w) * vec4<f32>(0.0).z + vec4<f32>(0.0).w);
        r16i.w = bitcast<i32>(t346);
        // 549: mul r16.w, r16.w, r16.w
        let t347 = bitcast<f32>(r16i.w) * bitcast<f32>(r16i.w);
        r16i.w = bitcast<i32>(t347);
        // 550: mul r15.w, r15.w, r16.w
        let t348 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t348);
        // 551: ftoi r16.w, cb3[r14.w + 33].w
        r16i.w = i32(vec4<f32>(0.0).w);
        // 552: ige r17.x, r16.w, l(0)
        r17i.x = select(i32(0i), i32(-1i), r16i.w >= 0i);
        // 553: if_nz r17.x
        if (r17i.x != 0i) {
            // 554: ne r17.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.w + 33].z
            r17i.x = select(i32(0i), i32(-1i), 0.0 != vec4<f32>(0.0).z);
            // 555: if_nz r17.x
            if (r17i.x != 0i) {
                // 556: ge r17.xyz, |r16.zzyz|, |r16.xyxx|
                let t349 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) >= abs(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))));
                r17i.x = t349.x;
                r17i.y = t349.y;
                r17i.z = t349.z;
                // 557: and r17.x, r17.y, r17.x
                r17i.x = r17i.y & r17i.x;
                // 558: lt r18.xyz, -r16.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t350 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r18i.x = t350.x;
                r18i.y = t350.y;
                r18i.z = t350.z;
                // 559: movc r17.yw, r18.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t351 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r18i.xy != vec2<i32>(0i)));
                r17i.y = t351.x;
                r17.w = bitcast<f32>(t351.y);
                // 560: and r18.x, r18.z, l(1065353216)
                r18i.x = r18i.z & 1065353216i;
                // 561: movc r17.z, r17.z, r17.w, r18.x
                r17i.z = select(r18i.x, bitcast<i32>(r17.w), (r17i.z != i32(0i)));
                // 562: movc r17.x, r17.x, r17.y, r17.z
                r17i.x = select(r17i.z, r17i.y, (r17i.x != i32(0i)));
                // 563: round_z r17.y, cb3[r14.w + 33].w
                let t352 = trunc(vec4<f32>(0.0).w);
                r17i.y = bitcast<i32>(t352);
                // 564: add r17.x, r17.x, r17.y
                let t353 = bitcast<f32>(r17i.x) + bitcast<f32>(r17i.y);
                r17i.x = bitcast<i32>(t353);
                // 565: ftoi r16.w, r17.x
                r16i.w = i32(bitcast<f32>(r17i.x));
                // 566: endif
            }
            // 567: ishl r16.w, r16.w, l(2)
            r16i.w = r16i.w << (bitcast<u32>(2i) & u32(31u));
            // 568: mul r17.xyzw, v2.y, cb3[r16.w + 290].xyzw
            let t354 = v2.yyyy * vec4<f32>(0.0).xyzw;
            r17i.x = bitcast<i32>(t354.x);
            r17i.y = bitcast<i32>(t354.y);
            r17i.z = bitcast<i32>(t354.z);
            r17.w = t354.w;
            // 569: mad r17.xyzw, cb3[r16.w + 289].xyzw, v2.x, r17.xyzw
            let t355 = vec4<f32>(0.0).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t355.x);
            r17i.y = bitcast<i32>(t355.y);
            r17i.z = bitcast<i32>(t355.z);
            r17.w = t355.w;
            // 570: mad r17.xyzw, cb3[r16.w + 291].xyzw, v2.z, r17.xyzw
            let t356 = vec4<f32>(0.0).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t356.x);
            r17i.y = bitcast<i32>(t356.y);
            r17i.z = bitcast<i32>(t356.z);
            r17.w = t356.w;
            // 571: add r17.xyzw, r17.xyzw, cb3[r16.w + 292].xyzw
            let t357 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + vec4<f32>(0.0).xyzw;
            r17i.x = bitcast<i32>(t357.x);
            r17i.y = bitcast<i32>(t357.y);
            r17i.z = bitcast<i32>(t357.z);
            r17.w = t357.w;
            // 572: div r17.xyz, r17.xyzx, r17.w
            let t358 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / r17.www;
            r17i.x = bitcast<i32>(t358.x);
            r17i.y = bitcast<i32>(t358.y);
            r17i.z = bitcast<i32>(t358.z);
            // 573: sample_c_lz_indexable(texture2d) r16.w, r17.xyxx, t15.x, s0, r17.z
            let t359 = 1.0;
            r16i.w = bitcast<i32>(t359);
            // 574: add r17.x, l(1.00000000e+00), -cb3[r14.w + 33].x
            let t360 = 1.0 + (-vec4<f32>(0.0).x);
            r17i.x = bitcast<i32>(t360);
            // 575: mad r16.w, r16.w, cb3[r14.w + 33].x, r17.x
            let t361 = bitcast<f32>(r16i.w) * vec4<f32>(0.0).x + bitcast<f32>(r17i.x);
            r16i.w = bitcast<i32>(t361);
            // 576: ge r17.x, l(0.00000000e+00), r17.z
            r17i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.z));
            // 577: ge r17.y, r17.z, l(1.00000000e+00)
            r17i.y = select(i32(0i), i32(-1i), bitcast<f32>(r17i.z) >= 1.0);
            // 578: or r17.x, r17.y, r17.x
            r17i.x = r17i.y | r17i.x;
            // 579: movc r16.w, r17.x, l(1.00000000e+00), r16.w
            r16i.w = select(r16i.w, bitcast<i32>(1.0), (r17i.x != i32(0i)));
            // 580: else
        } else {
            // 581: mov r16.w, l(1.00000000e+00)
            r16i.w = bitcast<i32>(1.0);
            // 582: endif
        }
        // 583: add r17.x, -r16.w, l(1.00000000e+00)
        let t362 = (-bitcast<f32>(r16i.w)) + 1.0;
        r17i.x = bitcast<i32>(t362);
        // 584: mad r16.w, r11.w, r17.x, r16.w
        let t363 = bitcast<f32>(r11i.w) * bitcast<f32>(r17i.x) + bitcast<f32>(r16i.w);
        r16i.w = bitcast<i32>(t363);
        // 585: and r17.x, cb2[10].x, cb1[r14.w + 1280].x
        r17i.x = bitcast<i32>(vec4<f32>(0.0).x) & bitcast<i32>(vec4<f32>(0.0).x);
        // 586: mul r15.w, r15.w, r16.w
        let t364 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t364);
        // 587: mul r17.yzw, r15.w, cb1[r14.w + 256].xxyz
        let t365 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec4<f32>(0.0).xyz;
        r17i.y = bitcast<i32>(t365.x);
        r17i.z = bitcast<i32>(t365.y);
        r17.w = t365.z;
        // 588: dp3 r14.w, r16.xyzx, r7.xyzx
        let t366 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), r7.xyz);
        r14i.w = bitcast<i32>(t366);
        // 589: mad r14.w, r14.w, l(5.00000000e-01), l(5.00000000e-01)
        let t367 = bitcast<f32>(r14i.w) * 0.5 + 0.5;
        r14i.w = bitcast<i32>(t367);
        // 590: mad r16.xyz, r14.w, r17.yzwy, r15.xyzx
        let t368 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r16i.x = bitcast<i32>(t368.x);
        r16i.y = bitcast<i32>(t368.y);
        r16i.z = bitcast<i32>(t368.z);
        // 591: movc r15.xyz, r17.x, r16.xyzx, r15.xyzx
        let t369 = select(r15i.xyz, r16i.xyz, (r17i.xxx != vec3<i32>(0i)));
        r15i.x = t369.x;
        r15i.y = t369.y;
        r15i.z = t369.z;
        // 592: iadd r12.x, r12.x, l(1)
        r12i.x = r12i.x + 1i;
        // 593: endloop
    }
    // 594: add r15.xyz, -r14.xyzx, r15.xyzx
    let t370 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t370.x);
    r15i.y = bitcast<i32>(t370.y);
    r15i.z = bitcast<i32>(t370.z);
    // 595: mad r14.xyz, r15.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t371 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t371.x);
    r14i.y = bitcast<i32>(t371.y);
    r14i.z = bitcast<i32>(t371.z);
    // 596: log r15.xyz, r14.xyzx
    let t372 = log2(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = bitcast<i32>(t372.x);
    r15i.y = bitcast<i32>(t372.y);
    r15i.z = bitcast<i32>(t372.z);
    // 597: mul r15.xyz, r15.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t373 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r15i.x = bitcast<i32>(t373.x);
    r15i.y = bitcast<i32>(t373.y);
    r15i.z = bitcast<i32>(t373.z);
    // 598: max r15.xyz, r15.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t374 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r15i.x = bitcast<i32>(t374.x);
    r15i.y = bitcast<i32>(t374.y);
    r15i.z = bitcast<i32>(t374.z);
    // 599: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t375 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t375.x);
    r15i.y = bitcast<i32>(t375.y);
    r15i.z = bitcast<i32>(t375.z);
    // 600: mov_sat r14.xyz, r14.xyzx
    let t376 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r14i.x = bitcast<i32>(t376.x);
    r14i.y = bitcast<i32>(t376.y);
    r14i.z = bitcast<i32>(t376.z);
    // 601: add r14.xyz, r15.xyzx, r14.xyzx
    let t377 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t377.x);
    r14i.y = bitcast<i32>(t377.y);
    r14i.z = bitcast<i32>(t377.z);
    // 602: dp3 r10.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t378 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r10i.w = bitcast<i32>(t378);
    // 603: add r11.w, -r5.w, l(1.00000000e+00)
    let t379 = (-bitcast<f32>(r5i.w)) + 1.0;
    r11i.w = bitcast<i32>(t379);
    // 604: mad_sat r11.w, r10.z, r11.w, r10.w
    let t380 = saturate(r10.z * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w));
    r11i.w = bitcast<i32>(t380);
    // 605: add r15.xy, r11.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t381 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec2<f32>(-0.7, -0.3);
    r15i.x = bitcast<i32>(t381.x);
    r15i.y = bitcast<i32>(t381.y);
    // 606: mul_sat r15.xy, r15.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t382 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r15i.x = bitcast<i32>(t382.x);
    r15i.y = bitcast<i32>(t382.y);
    // 607: mad r15.zw, r15.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t383 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r15i.z = bitcast<i32>(t383.x);
    r15i.w = bitcast<i32>(t383.y);
    // 608: mul r15.xy, r15.xyxx, r15.xyxx
    let t384 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
    r15i.x = bitcast<i32>(t384.x);
    r15i.y = bitcast<i32>(t384.y);
    // 609: mul r15.xy, r15.xyxx, r15.zwzz
    let t385 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t385.x);
    r15i.y = bitcast<i32>(t385.y);
    // 610: min r15.xy, r15.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t386 = min(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(1.0, 1.0));
    r15i.x = bitcast<i32>(t386.x);
    r15i.y = bitcast<i32>(t386.y);
    // 611: max r12.x, r5.w, r15.x
    let t387 = max(bitcast<f32>(r5i.w), bitcast<f32>(r15i.x));
    r12i.x = bitcast<i32>(t387);
    // 612: mad r16.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t388 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r16i.x = bitcast<i32>(t388.x);
    r16i.y = bitcast<i32>(t388.y);
    r16i.z = bitcast<i32>(t388.z);
    // 613: max r16.xyz, r16.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t389 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r16i.x = bitcast<i32>(t389.x);
    r16i.y = bitcast<i32>(t389.y);
    r16i.z = bitcast<i32>(t389.z);
    // 614: min r16.xyz, r16.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t390 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r16i.x = bitcast<i32>(t390.x);
    r16i.y = bitcast<i32>(t390.y);
    r16i.z = bitcast<i32>(t390.z);
    // 615: add r16.xyz, r1.xyzx, r16.xyzx
    let t391 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t391.x);
    r16i.y = bitcast<i32>(t391.y);
    r16i.z = bitcast<i32>(t391.z);
    // 616: dp3 r14.w, r16.xyzx, r16.xyzx
    let t392 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r14i.w = bitcast<i32>(t392);
    // 617: max r14.w, r14.w, l(1.17549435e-38)
    let t393 = max(bitcast<f32>(r14i.w), 1.1754944e-38);
    r14i.w = bitcast<i32>(t393);
    // 618: rsq r14.w, r14.w
    let t394 = inverseSqrt(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t394);
    // 619: mul r16.xyz, r14.w, r16.xyzx
    let t395 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t395.x);
    r16i.y = bitcast<i32>(t395.y);
    r16i.z = bitcast<i32>(t395.z);
    // 620: dp3 r14.w, r13.xzwx, r16.xyzx
    let t396 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r14i.w = bitcast<i32>(t396);
    // 621: add r16.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t397 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r16i.x = bitcast<i32>(t397.x);
    r16i.y = bitcast<i32>(t397.y);
    r16i.z = bitcast<i32>(t397.z);
    r16i.w = bitcast<i32>(t397.w);
    // 622: dp3 r15.z, r16.yzwy, r16.yzwy
    let t398 = dot(vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
    r15i.z = bitcast<i32>(t398);
    // 623: sqrt r15.z, r15.z
    let t399 = sqrt(bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t399);
    // 624: div_sat r15.w, r16.x, r15.z
    let t400 = saturate(bitcast<f32>(r16i.x) / bitcast<f32>(r15i.z));
    r15i.w = bitcast<i32>(t400);
    // 625: add r16.xy, r15.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t401 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r16i.x = bitcast<i32>(t401.x);
    r16i.y = bitcast<i32>(t401.y);
    // 626: mul r16.xy, r16.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t402 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r16i.x = bitcast<i32>(t402.x);
    r16i.y = bitcast<i32>(t402.y);
    // 627: mov_sat r16.x, r16.x
    let t403 = saturate(bitcast<f32>(r16i.x));
    r16i.x = bitcast<i32>(t403);
    // 628: mul r15.w, r16.x, l(5.00000000e-01)
    let t404 = bitcast<f32>(r16i.x) * 0.5;
    r15i.w = bitcast<i32>(t404);
    // 629: max r16.y, r16.y, l(0.00000000e+00)
    let t405 = max(bitcast<f32>(r16i.y), 0.0);
    r16i.y = bitcast<i32>(t405);
    // 630: mad r16.x, -r16.x, l(5.00000000e-01), l(1.00000000e+00)
    let t406 = (-bitcast<f32>(r16i.x)) * 0.5 + 1.0;
    r16i.x = bitcast<i32>(t406);
    // 631: mad r15.w, r16.y, r16.x, r15.w
    let t407 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x) + bitcast<f32>(r15i.w);
    r15i.w = bitcast<i32>(t407);
    // 632: mul r16.x, r15.w, l(7.73993805e-02)
    let t408 = bitcast<f32>(r15i.w) * 0.07739938;
    r16i.x = bitcast<i32>(t408);
    // 633: add r16.y, r15.w, l(5.49999997e-02)
    let t409 = bitcast<f32>(r15i.w) + 0.055;
    r16i.y = bitcast<i32>(t409);
    // 634: mul r16.y, r16.y, l(9.47867334e-01)
    let t410 = bitcast<f32>(r16i.y) * 0.94786733;
    r16i.y = bitcast<i32>(t410);
    // 635: log r16.y, r16.y
    let t411 = log2(bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t411);
    // 636: mul r16.y, r16.y, l(2.40000010e+00)
    let t412 = bitcast<f32>(r16i.y) * 2.4;
    r16i.y = bitcast<i32>(t412);
    // 637: exp r16.y, r16.y
    let t413 = exp2(bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t413);
    // 638: ge r15.w, l(4.04499993e-02), r15.w
    r15i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r15i.w));
    // 639: movc r15.w, r15.w, r16.x, r16.y
    r15i.w = select(r16i.y, r16i.x, (r15i.w != i32(0i)));
    // 640: mad r16.x, -r15.w, l(-5.00000000e-01), r14.w
    let t414 = (-bitcast<f32>(r15i.w)) * -0.5 + bitcast<f32>(r14i.w);
    r16i.x = bitcast<i32>(t414);
    // 641: mad r16.y, -r15.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t415 = (-bitcast<f32>(r15i.w)) * -0.5 + 1.0;
    r16i.y = bitcast<i32>(t415);
    // 642: div r16.x, r16.x, r16.y
    let t416 = bitcast<f32>(r16i.x) / bitcast<f32>(r16i.y);
    r16i.x = bitcast<i32>(t416);
    // 643: add r16.y, r16.x, l(2.00000003e-01)
    let t417 = bitcast<f32>(r16i.x) + 0.2;
    r16i.y = bitcast<i32>(t417);
    // 644: mul r16.xy, r16.xyxx, l(7.69230783e-01, 7.69230783e-01, 0.00000000e+00, 0.00000000e+00)
    let t418 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(0.7692308, 0.7692308);
    r16i.x = bitcast<i32>(t418.x);
    r16i.y = bitcast<i32>(t418.y);
    // 645: max r17.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t419 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r17i.x = bitcast<i32>(t419.x);
    r17i.y = bitcast<i32>(t419.y);
    r17i.z = bitcast<i32>(t419.z);
    // 646: min r17.xyz, r17.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t420 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r17i.x = bitcast<i32>(t420.x);
    r17i.y = bitcast<i32>(t420.y);
    r17i.z = bitcast<i32>(t420.z);
    // 647: dp3 r16.z, r17.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t421 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.z = bitcast<i32>(t421);
    // 648: ge r16.w, r17.y, r17.z
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.y) >= bitcast<f32>(r17i.z));
    // 649: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 650: add r18.xy, -r17.zyzz, r17.yzyy
    let t422 = (-vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r18i.x = bitcast<i32>(t422.x);
    r18i.y = bitcast<i32>(t422.y);
    // 651: mad r18.xy, r16.w, r18.xyxx, r17.zyzz
    let t423 = vec2<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y));
    r18i.x = bitcast<i32>(t423.x);
    r18i.y = bitcast<i32>(t423.y);
    // 652: ge r16.w, r17.x, r18.x
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r18i.x));
    // 653: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 654: mov r18.z, r17.x
    r18i.z = r17i.x;
    // 655: add r19.xyz, -r18.xyzx, r18.zyxz
    let t424 = (-vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z))) + vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x));
    r19.x = t424.x;
    r19.y = t424.y;
    r19.z = t424.z;
    // 656: mad r18.xyz, r16.w, r19.xyzx, r18.xyzx
    let t425 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * r19.xyz + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t425.x);
    r18i.y = bitcast<i32>(t425.y);
    r18i.z = bitcast<i32>(t425.z);
    // 657: min r16.w, r18.y, r18.z
    let t426 = min(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r16i.w = bitcast<i32>(t426);
    // 658: add r16.w, -r16.w, r18.x
    let t427 = (-bitcast<f32>(r16i.w)) + bitcast<f32>(r18i.x);
    r16i.w = bitcast<i32>(t427);
    // 659: add r17.w, r18.x, l(1.00000001e-10)
    r17.w = bitcast<f32>(r18i.x) + 1.0e-10;
    // 660: div r16.w, r16.w, r17.w
    let t428 = bitcast<f32>(r16i.w) / r17.w;
    r16i.w = bitcast<i32>(t428);
    // 661: mad r16.z, r16.z, l(-3.00000012e-01), l(3.00000012e-01)
    let t429 = bitcast<f32>(r16i.z) * -0.3 + 0.3;
    r16i.z = bitcast<i32>(t429);
    // 662: max r0.z, r0.z, l(0.00000000e+00)
    let t430 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t430);
    // 663: max r16.z, r0.z, r16.z
    let t431 = max(bitcast<f32>(r0i.z), bitcast<f32>(r16i.z));
    r16i.z = bitcast<i32>(t431);
    // 664: mul r17.xyz, r16.z, r17.xyzx
    let t432 = vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t432.x);
    r17i.y = bitcast<i32>(t432.y);
    r17i.z = bitcast<i32>(t432.z);
    // 665: mad r16.z, r16.w, l(2.50000000e-01), l(1.00000000e+00)
    let t433 = bitcast<f32>(r16i.w) * 0.25 + 1.0;
    r16i.z = bitcast<i32>(t433);
    // 666: mul r17.xyz, r16.z, r17.xyzx
    let t434 = vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t434.x);
    r17i.y = bitcast<i32>(t434.y);
    r17i.z = bitcast<i32>(t434.z);
    // 667: log r18.xyz, r17.xyzx
    let t435 = log2(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r18i.x = bitcast<i32>(t435.x);
    r18i.y = bitcast<i32>(t435.y);
    r18i.z = bitcast<i32>(t435.z);
    // 668: mul r19.xyz, r18.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t436 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r19.x = t436.x;
    r19.y = t436.y;
    r19.z = t436.z;
    // 669: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t437 = max(r19.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r19.x = t437.x;
    r19.y = t437.y;
    r19.z = t437.z;
    // 670: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t438 = min(r19.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r19.x = t438.x;
    r19.y = t438.y;
    r19.z = t438.z;
    // 671: mov_sat r17.xyz, r17.xyzx
    let t439 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t439.x);
    r17i.y = bitcast<i32>(t439.y);
    r17i.z = bitcast<i32>(t439.z);
    // 672: add r19.xyz, r19.xyzx, r17.xyzx
    let t440 = r19.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r19.x = t440.x;
    r19.y = t440.y;
    r19.z = t440.z;
    // 673: dp3 r16.z, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t441 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r16i.z = bitcast<i32>(t441);
    // 674: mad r11.w, r11.w, l(6.99999988e-01), l(3.00000012e-01)
    let t442 = bitcast<f32>(r11i.w) * 0.7 + 0.3;
    r11i.w = bitcast<i32>(t442);
    // 675: mad r16.z, r16.z, l(8.00000012e-01), l(2.00000003e-01)
    let t443 = bitcast<f32>(r16i.z) * 0.8 + 0.2;
    r16i.z = bitcast<i32>(t443);
    // 676: mul r11.w, r11.w, r16.z
    let t444 = bitcast<f32>(r11i.w) * bitcast<f32>(r16i.z);
    r11i.w = bitcast<i32>(t444);
    // 677: min r20.xy, r11.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t445 = min(vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)), vec2<f32>(1.0, 10.0));
    r20.x = t445.x;
    r20i.y = bitcast<i32>(t445.y);
    // 678: sample_indexable(texture2d) r11.w, r16.y, t11.xzwy, s12
    let t446 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)), 0.0).y;
    r11i.w = bitcast<i32>(t446);
    // 679: mad_sat r11.w, r11.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t447 = saturate(bitcast<f32>(r11i.w) * 1.2 + -0.3);
    r11i.w = bitcast<i32>(t447);
    // 680: sample_indexable(texture2d) r16.x, r16.x, t11.yxzw, s12
    let t448 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)), 0.0).y;
    r16i.x = bitcast<i32>(t448);
    // 681: mov_sat r16.xw, r16.xxxw
    let t449 = saturate(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)));
    r16i.x = bitcast<i32>(t449.x);
    r16i.w = bitcast<i32>(t449.y);
    // 682: add r16.y, -r20.x, l(1.00000000e+00)
    let t450 = (-r20.x) + 1.0;
    r16i.y = bitcast<i32>(t450);
    // 683: max r16.y, r12.x, r16.y
    let t451 = max(bitcast<f32>(r12i.x), bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t451);
    // 684: add r16.x, -r11.w, r16.x
    let t452 = (-bitcast<f32>(r11i.w)) + bitcast<f32>(r16i.x);
    r16i.x = bitcast<i32>(t452);
    // 685: mad r11.w, r16.y, r16.x, r11.w
    let t453 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t453);
    // 686: mul r13.xzw, r13.xxzw, l(1.00000000e+00, 0.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t454 = vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r13i.x = bitcast<i32>(t454.x);
    r13.z = t454.y;
    r13i.w = bitcast<i32>(t454.z);
    // 687: dp3 r13.x, r13.xzwx, r1.xyzx
    let t455 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r13i.x = bitcast<i32>(t455);
    // 688: add r13.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t456 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r13.z = t456.x;
    r13i.w = bitcast<i32>(t456.y);
    // 689: add_sat r13.z, r13.z, r13.z
    r13.z = saturate(r13.z + r13.z);
    // 690: mad_sat r4.y, -r4.y, r6.w, l(1.00000000e+00)
    r4.y = saturate((-r4.y) * r6.w + 1.0);
    // 691: mad r5.z, r13.y, r5.z, l(1.00000000e+00)
    r5.z = bitcast<f32>(r13i.y) * r5.z + 1.0;
    // 692: mul_sat r5.z, r5.z, l(5.00000000e-01)
    r5.z = saturate(r5.z * 0.5);
    // 693: add r6.w, -r12.x, l(1.00000000e+00)
    r6.w = (-bitcast<f32>(r12i.x)) + 1.0;
    // 694: max r5.z, r5.z, r6.w
    r5.z = max(r5.z, r6.w);
    // 695: mul r5.z, r11.w, r5.z
    r5.z = bitcast<f32>(r11i.w) * r5.z;
    // 696: add r6.w, r13.x, l(6.00000024e-01)
    r6.w = bitcast<f32>(r13i.x) + 0.6;
    // 697: mad_sat r6.w, r6.w, l(-4.16666651e+00), l(5.00000000e+00)
    r6.w = saturate(r6.w * -4.1666665 + 5.0);
    // 698: mul r5.z, r5.z, r6.w
    r5.z = r5.z * r6.w;
    // 699: mul r5.z, r13.z, r5.z
    r5.z = r13.z * r5.z;
    // 700: mul r6.w, r4.y, r5.z
    r6.w = r4.y * r5.z;
    // 701: mul r3.w, r3.w, r6.w
    let t457 = bitcast<f32>(r3i.w) * r6.w;
    r3i.w = bitcast<i32>(t457);
    // 702: mul r3.w, r5.z, r3.w
    let t458 = r5.z * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t458);
    // 703: mad r21.xyzw, r20.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r21 = r20.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 704: add r5.z, r20.y, l(-1.00000000e+00)
    r5.z = bitcast<f32>(r20i.y) + -1.0;
    // 705: mul r5.z, r5.z, l(1.11111112e-01)
    r5.z = r5.z * 0.11111111;
    // 706: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 707: add r13.xyz, -r21.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t459 = (-r21.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13i.x = bitcast<i32>(t459.x);
    r13i.y = bitcast<i32>(t459.y);
    r13.z = t459.z;
    // 708: mad r13.xyz, r5.z, r13.xyzx, r21.xyzx
    let t460 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + r21.xyz;
    r13i.x = bitcast<i32>(t460.x);
    r13i.y = bitcast<i32>(t460.y);
    r13.z = t460.z;
    // 709: add r13.xyz, r12.y, r13.xyzx
    let t461 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t461.x);
    r13i.y = bitcast<i32>(t461.y);
    r13.z = t461.z;
    // 710: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t462 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t462.x);
    r13i.y = bitcast<i32>(t462.y);
    r13.z = t462.z;
    // 711: mad r16.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r7.xyzx
    let t463 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r7.xyz;
    r16i.x = bitcast<i32>(t463.x);
    r16i.y = bitcast<i32>(t463.y);
    r16i.z = bitcast<i32>(t463.z);
    // 712: dp3 r5.z, r16.xyzx, r16.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    // 713: max r5.z, r5.z, l(1.17549435e-38)
    r5.z = max(r5.z, 1.1754944e-38);
    // 714: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 715: mul r16.xyz, r5.z, r16.xyzx
    let t464 = r5.zzz * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t464.x);
    r16i.y = bitcast<i32>(t464.y);
    r16i.z = bitcast<i32>(t464.z);
    // 716: dp3 r5.z, r3.xyzx, r16.xyzx
    r5.z = dot(r3.xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    // 717: add r5.z, r5.z, l(3.00000000e+00)
    r5.z = r5.z + 3.0;
    // 718: mul_sat r5.z, r5.z, l(2.50000000e-01)
    r5.z = saturate(r5.z * 0.25);
    // 719: mad r16.xyz, r19.xyzx, r5.z, -r13.xyzx
    let t465 = r19.xyz * r5.zzz + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r16i.x = bitcast<i32>(t465.x);
    r16i.y = bitcast<i32>(t465.y);
    r16i.z = bitcast<i32>(t465.z);
    // 720: mad r16.xyz, r20.x, r16.xyzx, r13.xyzx
    let t466 = r20.xxx * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r16i.x = bitcast<i32>(t466.x);
    r16i.y = bitcast<i32>(t466.y);
    r16i.z = bitcast<i32>(t466.z);
    // 721: mad r5.z, r0.w, l(8.00000012e-01), r7.y
    r5.z = bitcast<f32>(r0i.w) * 0.8 + r7.y;
    // 722: mad_sat r5.z, r5.z, l(5.00000000e-01), l(3.00000012e-01)
    r5.z = saturate(r5.z * 0.5 + 0.3);
    // 723: mul r5.z, r9.w, r5.z
    r5.z = r9.w * r5.z;
    // 724: mul_sat r6.w, r8.w, cb4[17].y
    r6.w = saturate(bitcast<f32>(r8i.w) * m.ext[17].y);
    // 725: mul r5.w, r5.w, cb4[10].x
    let t467 = bitcast<f32>(r5i.w) * m.ext[10].x;
    r5i.w = bitcast<i32>(t467);
    // 726: sample_indexable(texture2d) r5.z, r5.z, t11.xyzw, s12
    r5.z = textureSampleLevel(lamp_tex, ramp_samp, r5.zz, 0.0).z;
    // 727: mul r5.z, r5.z, cb4[10].y
    r5.z = r5.z * m.ext[10].y;
    // 728: max r5.z, r5.z, r5.w
    r5.z = max(r5.z, bitcast<f32>(r5i.w));
    // 729: max r5.w, r8.w, l(0.00000000e+00)
    let t468 = max(bitcast<f32>(r8i.w), 0.0);
    r5i.w = bitcast<i32>(t468);
    // 730: mul_sat r5.w, r5.w, cb4[10].w
    let t469 = saturate(bitcast<f32>(r5i.w) * m.ext[10].w);
    r5i.w = bitcast<i32>(t469);
    // 731: max r5.z, r5.w, r5.z
    r5.z = max(bitcast<f32>(r5i.w), r5.z);
    // 732: max r5.z, r6.w, r5.z
    r5.z = max(r6.w, r5.z);
    // 733: add r5.w, r5.z, r15.x
    let t470 = r5.z + bitcast<f32>(r15i.x);
    r5i.w = bitcast<i32>(t470);
    // 734: min r5.w, r5.w, l(1.00000000e+00)
    let t471 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t471);
    // 735: mov_sat r20.yzw, r16.xxyz
    let t472 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r20i.y = bitcast<i32>(t472.x);
    r20i.z = bitcast<i32>(t472.y);
    r20i.w = bitcast<i32>(t472.z);
    // 736: mad r21.xyz, r20.yzwy, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t473 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t473.x;
    r21.y = t473.y;
    r21.z = t473.z;
    // 737: dp3 r9.w, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r9.w = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 738: add r22.xyz, -r21.xyzx, r9.w
    let t474 = (-r21.xyz) + r9.www;
    r22.x = t474.x;
    r22.y = t474.y;
    r22.z = t474.z;
    // 739: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t475 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t475.x;
    r21.y = t475.y;
    r21.z = t475.z;
    // 740: mad r22.xyz, r20.yzwy, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t476 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t476.x;
    r22.y = t476.y;
    r22.z = t476.z;
    // 741: dp3 r9.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r9.w = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 742: add r23.xyz, -r22.xyzx, r9.w
    let t477 = (-r22.xyz) + r9.www;
    r23.x = t477.x;
    r23.y = t477.y;
    r23.z = t477.z;
    // 743: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t478 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t478.x;
    r22.y = t478.y;
    r22.z = t478.z;
    // 744: add r22.xyz, -r21.xyzx, r22.xyzx
    let t479 = (-r21.xyz) + r22.xyz;
    r22.x = t479.x;
    r22.y = t479.y;
    r22.z = t479.z;
    // 745: mad r21.xyz, r12.x, r22.xyzx, r21.xyzx
    let t480 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * r22.xyz + r21.xyz;
    r21.x = t480.x;
    r21.y = t480.y;
    r21.z = t480.z;
    // 746: mad r22.xyz, r8.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t481 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t481.x;
    r22.y = t481.y;
    r22.z = t481.z;
    // 747: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 748: mad r9.w, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    r9.w = r22.x * 0.5 + 0.5;
    // 749: mul r23.xyz, r9.w, r14.xyzx
    let t482 = r9.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r23.x = t482.x;
    r23.y = t482.y;
    r23.z = t482.z;
    // 750: mul r11.w, cb4[15].y, l(8.99999976e-01)
    let t483 = m.ext[15].y * 0.9;
    r11i.w = bitcast<i32>(t483);
    // 751: mov_sat r11.w, r11.w
    let t484 = saturate(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t484);
    // 752: add r12.x, r11.w, l(5.00000000e-01)
    let t485 = bitcast<f32>(r11i.w) + 0.5;
    r12i.x = bitcast<i32>(t485);
    // 753: min r12.x, r12.x, l(1.00000000e+00)
    let t486 = min(bitcast<f32>(r12i.x), 1.0);
    r12i.x = bitcast<i32>(t486);
    // 754: add r12.y, r0.z, l(-1.00000000e+00)
    let t487 = bitcast<f32>(r0i.z) + -1.0;
    r12i.y = bitcast<i32>(t487);
    // 755: add_sat r17.w, -r12.y, l(1.00000000e+00)
    r17.w = saturate((-bitcast<f32>(r12i.y)) + 1.0);
    // 756: mul r3.w, r4.z, r3.w
    let t488 = bitcast<f32>(r4i.z) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t488);
    // 757: mad r14.xyz, r14.xyzx, r9.w, r21.xyzx
    let t489 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * r9.www + r21.xyz;
    r14i.x = bitcast<i32>(t489.x);
    r14i.y = bitcast<i32>(t489.y);
    r14i.z = bitcast<i32>(t489.z);
    // 758: mul r14.xyz, r3.w, r14.xyzx
    let t490 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t490.x);
    r14i.y = bitcast<i32>(t490.y);
    r14i.z = bitcast<i32>(t490.z);
    // 759: mul r14.xyz, r12.x, r14.xyzx
    let t491 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t491.x);
    r14i.y = bitcast<i32>(t491.y);
    r14i.z = bitcast<i32>(t491.z);
    // 760: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t492 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t492.x;
    r21.y = t492.y;
    r21.z = t492.z;
    // 761: dp3 r3.w, r21.xyzx, r21.xyzx
    let t493 = dot(r21.xyz, r21.xyz);
    r3i.w = bitcast<i32>(t493);
    // 762: sqrt r3.w, r3.w
    let t494 = sqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t494);
    // 763: mad r3.w, r3.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t495 = bitcast<f32>(r3i.w) * -0.06666667 + 1.0;
    r3i.w = bitcast<i32>(t495);
    // 764: max r3.w, r3.w, l(0.00000000e+00)
    let t496 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t496);
    // 765: mul r14.xyz, r3.w, r14.xyzx
    let t497 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t497.x);
    r14i.y = bitcast<i32>(t497.y);
    r14i.z = bitcast<i32>(t497.z);
    // 766: max r3.w, r15.y, r17.w
    let t498 = max(bitcast<f32>(r15i.y), r17.w);
    r3i.w = bitcast<i32>(t498);
    // 767: mul r14.xyz, r3.w, r14.xyzx
    let t499 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t499.x);
    r14i.y = bitcast<i32>(t499.y);
    r14i.z = bitcast<i32>(t499.z);
    // 768: mul_sat r14.xyz, r14.xyzx, cb0[7].xyzx
    let t500 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * ac_light_color().xyz);
    r14i.x = bitcast<i32>(t500.x);
    r14i.y = bitcast<i32>(t500.y);
    r14i.z = bitcast<i32>(t500.z);
    // 769: mul r21.xy, r11.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t501 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec2<f32>(-0.6, 0.8);
    r21.x = t501.x;
    r21.y = t501.y;
    // 770: mad r9.w, r11.w, l(6.70000017e-01), l(3.30000013e-01)
    r9.w = bitcast<f32>(r11i.w) * 0.67 + 0.33;
    // 771: add r12.x, -r1.w, l(1.00000000e+00)
    let t502 = (-bitcast<f32>(r1i.w)) + 1.0;
    r12i.x = bitcast<i32>(t502);
    // 772: max r12.x, r12.x, l(9.99999975e-05)
    let t503 = max(bitcast<f32>(r12i.x), 0.0001);
    r12i.x = bitcast<i32>(t503);
    // 773: mul r17.w, r12.x, r12.x
    r17.w = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.x);
    // 774: mul r12.x, r12.x, r17.w
    let t504 = bitcast<f32>(r12i.x) * r17.w;
    r12i.x = bitcast<i32>(t504);
    // 775: mul r12.x, r12.x, l(2.50000000e-01)
    let t505 = bitcast<f32>(r12i.x) * 0.25;
    r12i.x = bitcast<i32>(t505);
    // 776: min r10.x, r12.x, l(1.00000000e+00)
    r10.x = min(bitcast<f32>(r12i.x), 1.0);
    // 777: movc r12.x, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r12i.x = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 778: mul r10.xy, r10.xyxx, r12.x
    let t506 = r10.xy * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r10.x = t506.x;
    r10.y = t506.y;
    // 779: mul r22.xw, r9.w, r10.xxxy
    let t507 = r9.ww * r10.xy;
    r22.x = t507.x;
    r22.w = t507.y;
    // 780: mad r24.xy, r20.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t508 = r20.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r24.x = t508.x;
    r24.y = t508.y;
    // 781: add r0.w, r0.w, r21.w
    let t509 = bitcast<f32>(r0i.w) + r21.w;
    r0i.w = bitcast<i32>(t509);
    // 782: add r12.x, -r24.x, l(1.00000000e+00)
    let t510 = (-r24.x) + 1.0;
    r12i.x = bitcast<i32>(t510);
    // 783: mul r0.w, r0.w, r12.x
    let t511 = bitcast<f32>(r0i.w) * bitcast<f32>(r12i.x);
    r0i.w = bitcast<i32>(t511);
    // 784: add r12.x, r21.w, r21.w
    let t512 = r21.w + r21.w;
    r12i.x = bitcast<i32>(t512);
    // 785: div r0.w, r0.w, r12.x
    let t513 = bitcast<f32>(r0i.w) / bitcast<f32>(r12i.x);
    r0i.w = bitcast<i32>(t513);
    // 786: add_sat r0.w, r0.w, r24.x
    let t514 = saturate(bitcast<f32>(r0i.w) + r24.x);
    r0i.w = bitcast<i32>(t514);
    // 787: min r0.w, r20.x, r0.w
    let t515 = min(r20.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t515);
    // 788: add r8.xyz, r8.xyzx, -r13.xyzx
    let t516 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r8i.x = bitcast<i32>(t516.x);
    r8i.y = bitcast<i32>(t516.y);
    r8.z = t516.z;
    // 789: mad r8.xyz, r0.w, r8.xyzx, r13.xyzx
    let t517 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r8i.x = bitcast<i32>(t517.x);
    r8i.y = bitcast<i32>(t517.y);
    r8.z = t517.z;
    // 790: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t518 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t518);
    // 791: dp3 r12.x, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t519 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(0.299, 0.587, 0.114));
    r12i.x = bitcast<i32>(t519);
    // 792: mad r17.w, r8.w, l(-5.00000000e-01), r21.x
    r17.w = bitcast<f32>(r8i.w) * -0.5 + r21.x;
    // 793: add r0.w, r0.w, r17.w
    let t520 = bitcast<f32>(r0i.w) + r17.w;
    r0i.w = bitcast<i32>(t520);
    // 794: add r0.w, r0.w, l(3.00000012e-01)
    let t521 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t521);
    // 795: add r21.xzw, -r8.xxyz, r12.x
    let t522 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r21.x = t522.x;
    r21.z = t522.y;
    r21.w = t522.z;
    // 796: mad r8.xyz, r0.w, r21.xzwx, r8.xyzx
    let t523 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t523.x);
    r8i.y = bitcast<i32>(t523.y);
    r8.z = t523.z;
    // 797: mov r7.w, l(1.00000000e+00)
    r7.w = 1.0;
    // 798: dp4 r25.x, cb2[25].xyzw, r7.xyzw
    r25.x = dot(ac_sh(0).xyzw, r7.xyzw);
    // 799: dp4 r25.y, cb2[26].xyzw, r7.xyzw
    r25.y = dot(ac_sh(1).xyzw, r7.xyzw);
    // 800: dp4 r25.z, cb2[27].xyzw, r7.xyzw
    r25.z = dot(ac_sh(2).xyzw, r7.xyzw);
    // 801: mul r26.xyzw, r7.yzzx, r7.xyzz
    r26 = r7.yzzx * r7.xyzz;
    // 802: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 803: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 804: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 805: mul r0.w, r7.y, r7.y
    let t524 = r7.y * r7.y;
    r0i.w = bitcast<i32>(t524);
    // 806: mad r0.w, r7.x, r7.x, -r0.w
    let t525 = r7.x * r7.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t525);
    // 807: mad r21.xzw, cb2[31].xxyz, r0.w, r27.xxyz
    let t526 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r27.xyz;
    r21.x = t526.x;
    r21.z = t526.y;
    r21.w = t526.z;
    // 808: add r21.xzw, r21.xxzw, r25.xxyz
    let t527 = r21.xzw + r25.xyz;
    r21.x = t527.x;
    r21.z = t527.y;
    r21.w = t527.z;
    // 809: max r21.xzw, r21.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t528 = max(r21.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r21.x = t528.x;
    r21.z = t528.y;
    r21.w = t528.z;
    // 810: dp3 r0.w, r21.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t529 = dot(r21.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t529);
    // 811: add r24.xzw, -r21.xxzw, r0.w
    let t530 = (-r21.xzw) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t530.x;
    r24.z = t530.y;
    r24.w = t530.z;
    // 812: mad_sat r21.xzw, r24.xxzw, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r21.xxzw
    let t531 = saturate(r24.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r21.xzw);
    r21.x = t531.x;
    r21.z = t531.y;
    r21.w = t531.z;
    // 813: mad r0.w, -r8.w, cb4[10].z, l(1.00000000e+00)
    let t532 = (-bitcast<f32>(r8i.w)) * m.ext[10].z + 1.0;
    r0i.w = bitcast<i32>(t532);
    // 814: max r0.w, r0.w, l(7.50000000e-01)
    let t533 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t533);
    // 815: min r0.w, r0.w, l(1.00000000e+00)
    let t534 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t534);
    // 816: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t535 = max(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r18i.x = bitcast<i32>(t535.x);
    r18i.y = bitcast<i32>(t535.y);
    r18i.z = bitcast<i32>(t535.z);
    // 817: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t536 = min(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r18i.x = bitcast<i32>(t536.x);
    r18i.y = bitcast<i32>(t536.y);
    r18i.z = bitcast<i32>(t536.z);
    // 818: add r17.xyz, r17.xyzx, r18.xyzx
    let t537 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r17i.x = bitcast<i32>(t537.x);
    r17i.y = bitcast<i32>(t537.y);
    r17i.z = bitcast<i32>(t537.z);
    // 819: max r7.w, r17.y, r17.x
    r7.w = max(bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    // 820: max r7.w, r17.z, r7.w
    r7.w = max(bitcast<f32>(r17i.z), r7.w);
    // 821: min r7.w, r7.w, l(2.09999990e+00)
    r7.w = min(r7.w, 2.1);
    // 822: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 823: mad r7.w, r7.w, l(4.54545438e-01), l(5.00000000e-01)
    r7.w = r7.w * 0.45454544 + 0.5;
    // 824: max r7.w, r7.w, l(5.00000000e-01)
    r7.w = max(r7.w, 0.5);
    // 825: mad r17.xyz, r21.xzwx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t538 = r21.xzw * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t538.x);
    r17i.y = bitcast<i32>(t538.y);
    r17i.z = bitcast<i32>(t538.z);
    // 826: mad r17.xyz, r7.w, r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t539 = r7.www * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r17i.x = bitcast<i32>(t539.x);
    r17i.y = bitcast<i32>(t539.y);
    r17i.z = bitcast<i32>(t539.z);
    // 827: add r0.w, -r22.y, r22.z
    let t540 = (-r22.y) + r22.z;
    r0i.w = bitcast<i32>(t540);
    // 828: mad r18.xyz, r17.xyzx, r0.w, r22.y
    let t541 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r22.yyy;
    r18i.x = bitcast<i32>(t541.x);
    r18i.y = bitcast<i32>(t541.y);
    r18i.z = bitcast<i32>(t541.z);
    // 829: mul r21.xzw, r0.z, r2.xxyz
    let t542 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r21.x = t542.x;
    r21.z = t542.y;
    r21.w = t542.z;
    // 830: max r0.w, r21.z, r21.x
    let t543 = max(r21.z, r21.x);
    r0i.w = bitcast<i32>(t543);
    // 831: max r0.w, r21.w, r0.w
    let t544 = max(r21.w, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t544);
    // 832: mul r0.w, r0.w, r0.z
    let t545 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t545);
    // 833: max r0.w, r0.w, l(0.00000000e+00)
    let t546 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t546);
    // 834: min r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 2.00000000e+00)
    let t547 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 2.0));
    r0i.z = bitcast<i32>(t547.x);
    r0i.w = bitcast<i32>(t547.y);
    // 835: mad r8.xyz, r8.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t548 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r8i.x = bitcast<i32>(t548.x);
    r8i.y = bitcast<i32>(t548.y);
    r8.z = t548.z;
    // 836: add r0.w, r0.w, l(-1.00000000e+00)
    let t549 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t549);
    // 837: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t550 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t550);
    // 838: add r21.xzw, -r8.xxyz, r18.xxyz
    let t551 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r21.x = t551.x;
    r21.z = t551.y;
    r21.w = t551.z;
    // 839: mad r8.xyz, r0.w, r21.xzwx, r8.xyzx
    let t552 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t552.x);
    r8i.y = bitcast<i32>(t552.y);
    r8.z = t552.z;
    // 840: mad r10.xy, -r9.w, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t553 = (-r9.ww) * r10.xy + vec2<f32>(1.0, 1.0);
    r10.x = t553.x;
    r10.y = t553.y;
    // 841: mad r21.xz, r8.w, l(-9.99999940e-02, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00), l(5.00000000e-01, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00)
    let t554 = vec2<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r21.x = t554.x;
    r21.z = t554.y;
    // 842: add r0.w, -r21.x, l(1.00000000e+00)
    let t555 = (-r21.x) + 1.0;
    r0i.w = bitcast<i32>(t555);
    // 843: mad r17.xyz, r17.xyzx, r0.w, r21.x
    let t556 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r21.xxx;
    r17i.x = bitcast<i32>(t556.x);
    r17i.y = bitcast<i32>(t556.y);
    r17i.z = bitcast<i32>(t556.z);
    // 844: dp3 r0.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t557 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t557);
    // 845: add r24.xzw, -r17.xxyz, r0.w
    let t558 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t558.x;
    r24.z = t558.y;
    r24.w = t558.z;
    // 846: mad_sat r17.xyz, r21.z, r24.xzwx, r17.xyzx
    let t559 = saturate(r21.zzz * r24.xzw + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t559.x);
    r17i.y = bitcast<i32>(t559.y);
    r17i.z = bitcast<i32>(t559.z);
    // 847: mul r0.w, r20.x, r5.w
    let t560 = r20.x * bitcast<f32>(r5i.w);
    r0i.w = bitcast<i32>(t560);
    // 848: mul r0.w, r11.w, r0.w
    let t561 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t561);
    // 849: mul r7.w, r0.w, l(7.50000000e-01)
    r7.w = bitcast<f32>(r0i.w) * 0.75;
    // 850: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t562 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t562);
    // 851: add r5.w, -r5.w, l(1.00000000e+00)
    let t563 = (-bitcast<f32>(r5i.w)) + 1.0;
    r5i.w = bitcast<i32>(t563);
    // 852: add r5.w, r10.w, r5.w
    let t564 = bitcast<f32>(r10i.w) + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t564);
    // 853: min r5.w, r5.w, l(1.00000000e+00)
    let t565 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t565);
    // 854: add r5.w, r5.w, l(-1.00000000e+00)
    let t566 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t566);
    // 855: mad r5.w, r21.y, r5.w, l(1.00000000e+00)
    let t567 = r21.y * bitcast<f32>(r5i.w) + 1.0;
    r5i.w = bitcast<i32>(t567);
    // 856: mad r6.w, r6.w, l(-6.99999988e-01), l(1.00000000e+00)
    r6.w = r6.w * -0.7 + 1.0;
    // 857: min r5.w, r5.w, r6.w
    let t568 = min(bitcast<f32>(r5i.w), r6.w);
    r5i.w = bitcast<i32>(t568);
    // 858: mul r5.w, r20.x, r5.w
    let t569 = r20.x * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t569);
    // 859: add r21.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t570 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r21.x = t570.x;
    r21.y = t570.y;
    r21.z = t570.z;
    // 860: mad r21.xyz, r5.w, r21.xyzx, r8.xyzx
    let t571 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r21.xyz + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r21.x = t571.x;
    r21.y = t571.y;
    r21.z = t571.z;
    // 861: mov_sat r18.xyz, r18.xyzx
    let t572 = saturate(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r18i.x = bitcast<i32>(t572.x);
    r18i.y = bitcast<i32>(t572.y);
    r18i.z = bitcast<i32>(t572.z);
    // 862: add r16.xyz, r16.xyzx, -r20.yzwy
    let t573 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)));
    r16i.x = bitcast<i32>(t573.x);
    r16i.y = bitcast<i32>(t573.y);
    r16i.z = bitcast<i32>(t573.z);
    // 863: mad r16.xyz, r15.y, r16.xyzx, r20.yzwy
    let t574 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w));
    r16i.x = bitcast<i32>(t574.x);
    r16i.y = bitcast<i32>(t574.y);
    r16i.z = bitcast<i32>(t574.z);
    // 864: max r5.w, r19.y, r19.x
    let t575 = max(r19.y, r19.x);
    r5i.w = bitcast<i32>(t575);
    // 865: max r5.w, r19.z, r5.w
    let t576 = max(r19.z, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t576);
    // 866: min r19.xy, r5.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t577 = min(vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), vec2<f32>(10.0, 7.0));
    r19.x = t577.x;
    r19.y = t577.y;
    // 867: mad r16.xyz, r18.xyzx, r24.y, r16.xyzx
    let t578 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * r24.yyy + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t578.x);
    r16i.y = bitcast<i32>(t578.y);
    r16i.z = bitcast<i32>(t578.z);
    // 868: dp3 r5.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t579 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t579);
    // 869: add r6.w, r19.x, l(-1.00000000e+00)
    r6.w = r19.x + -1.0;
    // 870: add r19.xzw, -r16.xxyz, r5.w
    let t580 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r19.x = t580.x;
    r19.z = t580.y;
    r19.w = t580.z;
    // 871: mad r19.xzw, -r6.w, r19.xxzw, r16.xxyz
    let t581 = (-r6.www) * r19.xzw + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r19.x = t581.x;
    r19.z = t581.y;
    r19.w = t581.z;
    // 872: add r24.xyz, -r20.yzwy, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t582 = (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w))) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r24.x = t582.x;
    r24.y = t582.y;
    r24.z = t582.z;
    // 873: mad_sat r24.xyz, r2.w, r24.xyzx, r20.yzwy
    let t583 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r24.xyz + vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)));
    r24.x = t583.x;
    r24.y = t583.y;
    r24.z = t583.z;
    // 874: dp3 r2.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t584 = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t584);
    // 875: add r25.xyz, -r24.xyzx, r2.w
    let t585 = (-r24.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r25.x = t585.x;
    r25.y = t585.y;
    r25.z = t585.z;
    // 876: mad r24.xyz, r0.z, r25.xyzx, r24.xyzx
    let t586 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r25.xyz + r24.xyz;
    r24.x = t586.x;
    r24.y = t586.y;
    r24.z = t586.z;
    // 877: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t587 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t587);
    // 878: add r2.w, r16.w, r19.y
    let t588 = bitcast<f32>(r16i.w) + r19.y;
    r2i.w = bitcast<i32>(t588);
    // 879: add r0.z, r0.z, r2.w
    let t589 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t589);
    // 880: add r0.z, r0.z, l(-8.00000012e-01)
    let t590 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t590);
    // 881: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t591 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t591);
    // 882: max r0.z, r0.z, l(3.30000013e-01)
    let t592 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t592);
    // 883: min r0.z, r0.z, l(1.00000000e+00)
    let t593 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t593);
    // 884: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t594 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.x = bitcast<i32>(t594);
    // 885: add r2.yzw, r18.xxyz, r24.xxyz
    let t595 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r24.xyz;
    r2i.y = bitcast<i32>(t595.x);
    r2i.z = bitcast<i32>(t595.y);
    r2i.w = bitcast<i32>(t595.z);
    // 886: mul_sat r2.yzw, r0.z, r2.yyzw
    let t596 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t596.x);
    r2i.z = bitcast<i32>(t596.y);
    r2i.w = bitcast<i32>(t596.z);
    // 887: mul r0.z, r20.x, r16.w
    let t597 = r20.x * bitcast<f32>(r16i.w);
    r0i.z = bitcast<i32>(t597);
    // 888: mul_sat r0.z, r2.x, r0.z
    let t598 = saturate(bitcast<f32>(r2i.x) * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t598);
    // 889: add r18.xyz, -r2.yzwy, r13.xyzx
    let t599 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r18i.x = bitcast<i32>(t599.x);
    r18i.y = bitcast<i32>(t599.y);
    r18i.z = bitcast<i32>(t599.z);
    // 890: mad r2.xyw, r0.z, r18.yzyx, r2.zwzy
    let t600 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.x)) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t600.x);
    r2i.y = bitcast<i32>(t600.y);
    r2i.w = bitcast<i32>(t600.z);
    // 891: ge r0.z, r2.x, r2.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 892: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 893: mov r18.xy, r2.yxyy
    let t601 = r2i.yx;
    r18i.x = t601.x;
    r18i.y = t601.y;
    // 894: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t602 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t602.x;
    r18i.w = t602.y;
    // 895: add r24.xy, r2.xyxx, -r18.xyxx
    let t603 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r24.x = t603.x;
    r24.y = t603.y;
    // 896: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t604 = vec2<f32>(1.0, -1.0);
    r24.z = t604.x;
    r24.w = t604.y;
    // 897: mad r18.xyzw, r0.z, r24.xyzw, r18.xyzw
    let t605 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r24.xyzw + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t605.x);
    r18i.y = bitcast<i32>(t605.y);
    r18i.z = bitcast<i32>(t605.z);
    r18i.w = bitcast<i32>(t605.w);
    // 898: ge r0.z, r2.w, r18.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r18i.x));
    // 899: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 900: mov r2.xyz, r18.xywx
    let t606 = r18i.xyw;
    r2i.x = t606.x;
    r2i.y = t606.y;
    r2i.z = t606.z;
    // 901: mov r18.xyw, r2.wywx
    let t607 = r2i.wyx;
    r18i.x = t607.x;
    r18i.y = t607.y;
    r18i.w = t607.z;
    // 902: add r18.xyzw, -r2.xyzw, r18.xyzw
    let t608 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t608.x);
    r18i.y = bitcast<i32>(t608.y);
    r18i.z = bitcast<i32>(t608.z);
    r18i.w = bitcast<i32>(t608.w);
    // 903: mad r2.xyzw, r0.z, r18.xyzw, r2.xyzw
    let t609 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t609.x);
    r2i.y = bitcast<i32>(t609.y);
    r2i.z = bitcast<i32>(t609.z);
    r2i.w = bitcast<i32>(t609.w);
    // 904: min r0.z, r2.y, r2.w
    let t610 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t610);
    // 905: add r0.z, -r0.z, r2.x
    let t611 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t611);
    // 906: add r2.y, -r2.y, r2.w
    let t612 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t612);
    // 907: mad r2.w, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t613 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t613);
    // 908: div r2.y, r2.y, r2.w
    let t614 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t614);
    // 909: add r2.y, r2.y, r2.z
    let t615 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t615);
    // 910: add r2.z, r2.x, l(1.00000001e-10)
    let t616 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t616);
    // 911: div r0.z, r0.z, r2.z
    let t617 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.z);
    r0i.z = bitcast<i32>(t617);
    // 912: ge r2.z, r16.y, r16.z
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 913: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 914: add r2.w, -r16.z, r16.y
    let t618 = (-bitcast<f32>(r16i.z)) + bitcast<f32>(r16i.y);
    r2i.w = bitcast<i32>(t618);
    // 915: mad r2.z, r2.z, r2.w, r16.z
    let t619 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + bitcast<f32>(r16i.z);
    r2i.z = bitcast<i32>(t619);
    // 916: ge r2.w, r16.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r2i.z));
    // 917: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 918: add r5.w, -r2.z, r16.x
    let t620 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r16i.x);
    r5i.w = bitcast<i32>(t620);
    // 919: mad r2.z, r2.w, r5.w, r2.z
    let t621 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t621);
    // 920: min r2.x, r2.x, r2.z
    let t622 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t622);
    // 921: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t623 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t623.x);
    r2i.z = bitcast<i32>(t623.y);
    r2i.w = bitcast<i32>(t623.z);
    // 922: frc r2.yzw, r2.yyzw
    let t624 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t624.x);
    r2i.z = bitcast<i32>(t624.y);
    r2i.w = bitcast<i32>(t624.z);
    // 923: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t625 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t625.x);
    r2i.z = bitcast<i32>(t625.y);
    r2i.w = bitcast<i32>(t625.z);
    // 924: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t626 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t626.x);
    r2i.z = bitcast<i32>(t626.y);
    r2i.w = bitcast<i32>(t626.z);
    // 925: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t627 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t627.x);
    r2i.z = bitcast<i32>(t627.y);
    r2i.w = bitcast<i32>(t627.z);
    // 926: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t628 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t628.x);
    r2i.z = bitcast<i32>(t628.y);
    r2i.w = bitcast<i32>(t628.z);
    // 927: min r0.z, r5.z, l(1.00000000e+00)
    let t629 = min(r5.z, 1.0);
    r0i.z = bitcast<i32>(t629);
    // 928: mul r5.z, r12.y, l(5.00000000e-01)
    r5.z = bitcast<f32>(r12i.y) * 0.5;
    // 929: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 930: min r5.z, r5.z, l(5.00000000e-01)
    r5.z = min(r5.z, 0.5);
    // 931: mad_sat r5.w, r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t630 = saturate(bitcast<f32>(r13i.w) * -0.5 + 1.0);
    r5i.w = bitcast<i32>(t630);
    // 932: add r0.z, r0.z, -r5.w
    let t631 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t631);
    // 933: mad_sat r0.z, r5.z, r0.z, r5.w
    let t632 = saturate(r5.z * bitcast<f32>(r0i.z) + bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t632);
    // 934: mov_sat r12.y, r12.y
    let t633 = saturate(bitcast<f32>(r12i.y));
    r12i.y = bitcast<i32>(t633);
    // 935: mul r5.z, r12.y, r15.x
    r5.z = bitcast<f32>(r12i.y) * bitcast<f32>(r15i.x);
    // 936: max r0.z, r0.z, r5.z
    let t634 = max(bitcast<f32>(r0i.z), r5.z);
    r0i.z = bitcast<i32>(t634);
    // 937: mad r2.xyz, r2.x, r2.yzwy, -r19.xzwx
    let t635 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-r19.xzw);
    r2i.x = bitcast<i32>(t635.x);
    r2i.y = bitcast<i32>(t635.y);
    r2i.z = bitcast<i32>(t635.z);
    // 938: mad r2.xyz, r0.z, r2.xyzx, r19.xzwx
    let t636 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r19.xzw;
    r2i.x = bitcast<i32>(t636.x);
    r2i.y = bitcast<i32>(t636.y);
    r2i.z = bitcast<i32>(t636.z);
    // 939: mad r0.z, r15.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t637 = bitcast<f32>(r15i.w) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t637);
    // 940: add_sat r2.w, r14.w, l(2.00000003e-01)
    let t638 = saturate(bitcast<f32>(r14i.w) + 0.2);
    r2i.w = bitcast<i32>(t638);
    // 941: add r2.w, r0.z, r2.w
    let t639 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t639);
    // 942: mul r2.w, r2.w, l(-4.00000006e-01)
    let t640 = bitcast<f32>(r2i.w) * -0.4;
    r2i.w = bitcast<i32>(t640);
    // 943: add r0.z, r0.z, r0.z
    let t641 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t641);
    // 944: div r0.z, r2.w, r0.z
    let t642 = bitcast<f32>(r2i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t642);
    // 945: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t643 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t643);
    // 946: mul r0.z, r12.z, r0.z
    let t644 = r12.z * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t644);
    // 947: mul r0.z, r4.z, r0.z
    let t645 = bitcast<f32>(r4i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t645);
    // 948: mul r0.z, r11.w, r0.z
    let t646 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t646);
    // 949: mul r0.z, r4.y, r0.z
    let t647 = r4.y * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t647);
    // 950: mul r2.w, r3.w, r0.z
    let t648 = bitcast<f32>(r3i.w) * bitcast<f32>(r0i.z);
    r2i.w = bitcast<i32>(t648);
    // 951: mad r12.xyz, r13.xyzx, r22.x, r10.x
    let t649 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) * r22.xxx + r10.xxx;
    r12i.x = bitcast<i32>(t649.x);
    r12i.y = bitcast<i32>(t649.y);
    r12.z = t649.z;
    // 952: mad r8.xyz, r8.xyzx, r22.w, r10.y
    let t650 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * r22.www + r10.yyy;
    r8i.x = bitcast<i32>(t650.x);
    r8i.y = bitcast<i32>(t650.y);
    r8.z = t650.z;
    // 953: mul r8.xyz, r8.xyzx, r12.xyzx
    let t651 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r8i.x = bitcast<i32>(t651.x);
    r8i.y = bitcast<i32>(t651.y);
    r8.z = t651.z;
    // 954: mad r12.xyz, r17.xyzx, r7.w, r0.w
    let t652 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r7.www + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r12i.x = bitcast<i32>(t652.x);
    r12i.y = bitcast<i32>(t652.y);
    r12.z = t652.z;
    // 955: mul r8.xyz, r8.xyzx, r12.xyzx
    let t653 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r8i.x = bitcast<i32>(t653.x);
    r8i.y = bitcast<i32>(t653.y);
    r8.z = t653.z;
    // 956: mul r8.xyz, r21.xyzx, r8.xyzx
    let t654 = r21.xyz * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t654.x);
    r8i.y = bitcast<i32>(t654.y);
    r8.z = t654.z;
    // 957: mad r2.xyz, r8.xyzx, r2.xyzx, r23.xyzx
    let t655 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r23.xyz;
    r2i.x = bitcast<i32>(t655.x);
    r2i.y = bitcast<i32>(t655.y);
    r2i.z = bitcast<i32>(t655.z);
    // 958: lt r0.w, l(5.00000000e-01), r2.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r2i.w));
    // 959: mad r0.z, r0.z, r3.w, l(-5.00000000e-01)
    let t656 = bitcast<f32>(r0i.z) * bitcast<f32>(r3i.w) + -0.5;
    r0i.z = bitcast<i32>(t656);
    // 960: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t657 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t657);
    // 961: add r8.xyz, -r20.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t658 = (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w))) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t658.x);
    r8i.y = bitcast<i32>(t658.y);
    r8.z = t658.z;
    // 962: mad r8.xyz, -r0.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t659 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t659.x);
    r8i.y = bitcast<i32>(t659.y);
    r8.z = t659.z;
    // 963: add r0.z, r2.w, r2.w
    let t660 = bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t660);
    // 964: mul r12.xyz, r20.yzwy, r0.z
    let t661 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r12i.x = bitcast<i32>(t661.x);
    r12i.y = bitcast<i32>(t661.y);
    r12.z = t661.z;
    // 965: movc_sat r8.xyz, r0.w, r8.xyzx, r12.xyzx
    let t662 = saturate(select(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), (r0i.www != vec3<i32>(0i))));
    r8i.x = bitcast<i32>(t662.x);
    r8i.y = bitcast<i32>(t662.y);
    r8.z = t662.z;
    // 966: mad r2.xyz, r11.xyzx, r2.xyzx, r8.xyzx
    let t663 = r11.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r2i.x = bitcast<i32>(t663.x);
    r2i.y = bitcast<i32>(t663.y);
    r2i.z = bitcast<i32>(t663.z);
    // 967: add r2.xyz, r2.xyzx, r14.xyzx
    let t664 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r2i.x = bitcast<i32>(t664.x);
    r2i.y = bitcast<i32>(t664.y);
    r2i.z = bitcast<i32>(t664.z);
    // 968: min r0.z, r10.w, l(1.00000000e+00)
    let t665 = min(bitcast<f32>(r10i.w), 1.0);
    r0i.z = bitcast<i32>(t665);
    // 969: max r0.z, r0.z, l(9.80000019e-01)
    let t666 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t666);
    // 970: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t667 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2i.x = bitcast<i32>(t667.x);
    r2i.y = bitcast<i32>(t667.y);
    r2i.z = bitcast<i32>(t667.z);
    // 971: min r2.xyz, r0.z, r2.xyzx
    let t668 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t668.x);
    r2i.y = bitcast<i32>(t668.y);
    r2i.z = bitcast<i32>(t668.z);
    // 972: mad r3.xyz, r7.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t669 = r7.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t669.x;
    r3.y = t669.y;
    r3.z = t669.z;
    // 973: dp3 r0.z, r3.xyzx, r3.xyzx
    let t670 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t670);
    // 974: max r0.z, r0.z, l(1.17549435e-38)
    let t671 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t671);
    // 975: rsq r0.z, r0.z
    let t672 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t672);
    // 976: mul r3.xyz, r0.z, r3.xyzx
    let t673 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t673.x;
    r3.y = t673.y;
    r3.z = t673.z;
    // 977: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t674 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t674);
    // 978: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t675 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t675);
    // 979: add r3.xyz, r0.w, -cb0[7].xyzx
    let t676 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t676.x;
    r3.y = t676.y;
    r3.z = t676.z;
    // 980: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t677 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t677.x;
    r3.y = t677.y;
    r3.z = t677.z;
    // 981: mad r7.xyz, r9.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t678 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r7.x = t678.x;
    r7.y = t678.y;
    r7.z = t678.z;
    // 982: dp3 r0.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t679 = dot(r7.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t679);
    // 983: add r8.xyz, -r7.xyzx, r0.w
    let t680 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r8i.x = bitcast<i32>(t680.x);
    r8i.y = bitcast<i32>(t680.y);
    r8.z = t680.z;
    // 984: add_sat r7.xyz, r7.xyzx, -r8.xyzx
    let t681 = saturate(r7.xyz + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)));
    r7.x = t681.x;
    r7.y = t681.y;
    r7.z = t681.z;
    // 985: dp3 r0.w, v9.xyzx, r1.xyzx
    let t682 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t682);
    // 986: mad r1.x, cb4[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t683 = m.ext[15].z * 0.8 + 0.2;
    r1i.x = bitcast<i32>(t683);
    // 987: add r8.xyz, -r2.xyzx, cb4[14].xyzx
    let t684 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[14].xyz;
    r8i.x = bitcast<i32>(t684.x);
    r8i.y = bitcast<i32>(t684.y);
    r8.z = t684.z;
    // 988: mad r1.xyz, r1.x, r8.xyzx, r2.xyzx
    let t685 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t685.x);
    r1i.y = bitcast<i32>(t685.y);
    r1i.z = bitcast<i32>(t685.z);
    // 989: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t686 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t686.x);
    r1i.y = bitcast<i32>(t686.y);
    r1i.z = bitcast<i32>(t686.z);
    // 990: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t687 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1i.x = bitcast<i32>(t687.x);
    r1i.y = bitcast<i32>(t687.y);
    r1i.z = bitcast<i32>(t687.z);
    // 991: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t688 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t688);
    // 992: mul r0.z, r0.z, cb4[16].x
    let t689 = bitcast<f32>(r0i.z) * m.ext[16].x;
    r0i.z = bitcast<i32>(t689);
    // 993: mul r3.xyz, r3.xyzx, r0.z
    let t690 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3.x = t690.x;
    r3.y = t690.y;
    r3.z = t690.z;
    // 994: mul r3.xyz, r7.xyzx, r3.xyzx
    let t691 = r7.xyz * r3.xyz;
    r3.x = t691.x;
    r3.y = t691.y;
    r3.z = t691.z;
    // 995: max r0.z, r1.w, r0.w
    let t692 = max(bitcast<f32>(r1i.w), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t692);
    // 996: add r0.z, r0.z, l(5.00000000e-01)
    let t693 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t693);
    // 997: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t694 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t694);
    // 998: mul r0.z, r0.z, r10.z
    let t695 = bitcast<f32>(r0i.z) * r10.z;
    r0i.z = bitcast<i32>(t695);
    // 999: mad r2.xyz, r3.xyzx, r0.z, r2.xyzx
    let t696 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t696.x);
    r2i.y = bitcast<i32>(t696.y);
    r2i.z = bitcast<i32>(t696.z);
    // 1000: add r3.xyz, -r1.xyzx, r2.xyzx
    let t697 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t697.x;
    r3.y = t697.y;
    r3.z = t697.z;
    // 1001: mad r3.xyz, r12.w, r3.xyzx, r1.xyzx
    let t698 = r12.www * r3.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3.x = t698.x;
    r3.y = t698.y;
    r3.z = t698.z;
    // 1002: add r0.z, -r4.w, l(1.00000000e+00)
    let t699 = (-r4.w) + 1.0;
    r0i.z = bitcast<i32>(t699);
    // 1003: mul r0.z, r0.z, cb4[19].z
    let t700 = bitcast<f32>(r0i.z) * m.ext[19].z;
    r0i.z = bitcast<i32>(t700);
    // 1004: mul r0.z, r0.z, cb4[19].w
    let t701 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t701);
    // 1005: mul_sat r0.w, r0.z, l(4.00000000e+00)
    let t702 = saturate(bitcast<f32>(r0i.z) * 4.0);
    r0i.w = bitcast<i32>(t702);
    // 1006: mul r0.w, r0.w, cb4[18].x
    let t703 = bitcast<f32>(r0i.w) * m.ext[18].x;
    r0i.w = bitcast<i32>(t703);
    // 1007: add r3.xyz, -r2.xyzx, r3.xyzx
    let t704 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t704.x;
    r3.y = t704.y;
    r3.z = t704.z;
    // 1008: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t705 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t705.x);
    r2i.y = bitcast<i32>(t705.y);
    r2i.z = bitcast<i32>(t705.z);
    // 1009: mad r1.xyz, r4.x, r1.xyzx, -r2.xyzx
    let t706 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t706.x);
    r1i.y = bitcast<i32>(t706.y);
    r1i.z = bitcast<i32>(t706.z);
    // 1010: mad r1.xyz, r4.x, r1.xyzx, r2.xyzx
    let t707 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t707.x);
    r1i.y = bitcast<i32>(t707.y);
    r1i.z = bitcast<i32>(t707.z);
    // 1011: add r2.xyz, -r1.xyzx, r6.xyzx
    let t708 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r6.xyz;
    r2i.x = bitcast<i32>(t708.x);
    r2i.y = bitcast<i32>(t708.y);
    r2i.z = bitcast<i32>(t708.z);
    // 1012: mad o0.xyz, cb4[15].x, r2.xyzx, r1.xyzx
    let t709 = m.ext[15].xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t709.x;
    o0.y = t709.y;
    o0.z = t709.z;
    // 1013: mad r1.xyzw, v5.xyzw, cb4[8].xyxy, cb4[8].zwzw
    let t710 = v5.xyzw * m.ext[8].xyxy + m.ext[8].zwzw;
    r1i.x = bitcast<i32>(t710.x);
    r1i.y = bitcast<i32>(t710.y);
    r1i.z = bitcast<i32>(t710.z);
    r1i.w = bitcast<i32>(t710.w);
    // 1014: add r1.zw, -r1.xxxy, r1.zzzw
    let t711 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.z = bitcast<i32>(t711.x);
    r1i.w = bitcast<i32>(t711.y);
    // 1015: mad r1.xy, cb4[17].x, r1.zwzz, r1.xyxx
    let t712 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t712.x);
    r1i.y = bitcast<i32>(t712.y);
    // 1016: sample_indexable(texture2d) r2.xyz, r1.xyxx, t12.xyzw, s13
    let t713 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r2i.x = bitcast<i32>(t713.x);
    r2i.y = bitcast<i32>(t713.y);
    r2i.z = bitcast<i32>(t713.z);
    // 1017: sample_indexable(texture2d) r1.xyz, r1.xyxx, t13.xyzw, s14
    let t714 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0, 0.0, 0.0, 1.0)).xyz;
    r1i.x = bitcast<i32>(t714.x);
    r1i.y = bitcast<i32>(t714.y);
    r1i.z = bitcast<i32>(t714.z);
    // 1018: round_ne r1.w, cb4[15].w
    let t715 = round(m.ext[15].w);
    r1i.w = bitcast<i32>(t715);
    // 1019: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t716 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t716.x);
    r1i.y = bitcast<i32>(t716.y);
    r1i.z = bitcast<i32>(t716.z);
    // 1020: max r1.x, r1.x, r1.w
    let t717 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t717);
    // 1021: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t718 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t718);
    // 1022: round_ne r2.w, cb4[18].z
    let t719 = round(m.ext[18].z);
    r2i.w = bitcast<i32>(t719);
    // 1023: add r2.xyz, -r2.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t720 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t720.x);
    r2i.y = bitcast<i32>(t720.y);
    r2i.z = bitcast<i32>(t720.z);
    // 1024: max r2.x, r2.x, r2.w
    let t721 = max(bitcast<f32>(r2i.x), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t721);
    // 1025: add_sat r2.x, r2.x, l(-1.00000000e+00)
    let t722 = saturate(bitcast<f32>(r2i.x) + -1.0);
    r2i.x = bitcast<i32>(t722);
    // 1026: min r1.yz, r1.yyzy, r2.yyzy
    let t723 = min(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.y = bitcast<i32>(t723.x);
    r1i.z = bitcast<i32>(t723.y);
    // 1027: max r1.y, r1.y, r1.w
    let t724 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t724);
    // 1028: min r1.x, r1.x, r1.y
    let t725 = min(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t725);
    // 1029: max r1.y, r1.z, r2.w
    let t726 = max(bitcast<f32>(r1i.z), bitcast<f32>(r2i.w));
    r1i.y = bitcast<i32>(t726);
    // 1030: min r1.y, r2.x, r1.y
    let t727 = min(bitcast<f32>(r2i.x), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t727);
    // 1031: min r1.x, r1.y, r1.x
    let t728 = min(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t728);
    // 1032: round_ne r1.x, r1.x
    let t729 = round(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t729);
    // 1033: mul r1.yz, r0.xxyx, cb0[22].xxyx
    let t730 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.y = bitcast<i32>(t730.x);
    r1i.z = bitcast<i32>(t730.y);
    // 1034: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1035: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t731 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t731);
    // 1036: movc r0.x, r0.x, r0.y, r1.z
    r0i.x = select(r1i.z, r0i.y, (r0i.x != i32(0i)));
    // 1037: mul r0.y, r1.y, l(2.50000000e-01)
    let t732 = bitcast<f32>(r1i.y) * 0.25;
    r0i.y = bitcast<i32>(t732);
    // 1038: ge r1.y, r0.y, -r0.y
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1039: frc r0.y, |r0.y|
    let t733 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t733);
    // 1040: movc r0.y, r1.y, r0.y, -r0.y
    r0i.y = select((-r0i.y), r0i.y, (r1i.y != i32(0i)));
    // 1041: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t734 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t734.x);
    r0i.y = bitcast<i32>(t734.y);
    // 1042: ge r1.y, r0.x, -r0.x
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1043: frc r0.x, |r0.x|
    let t735 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t735);
    // 1044: movc r0.x, r1.y, r0.x, -r0.x
    r0i.x = select((-r0i.x), r0i.x, (r1i.y != i32(0i)));
    // 1045: mul r0.x, r0.x, l(4.00000000e+00)
    let t736 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t736);
    // 1046: ftoi r0.xy, r0.xyxx
    let t737 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t737.x;
    r0i.y = t737.y;
    // 1047: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 1048: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 1049: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t738 = 0.0625 * ac_cloth_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t738);
    // 1050: mul_sat r0.y, cb4[17].z, l(1.00001001e+00)
    let t739 = saturate(m.ext[17].z * 1.00001);
    r0i.y = bitcast<i32>(t739);
    // 1051: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1052: sample_l_indexable(texture2d) r1.y, r5.xyxx, t4.xwyz, s2, cb4[22].y
    let t740 = ac_sample_level(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t740);
    // 1053: sqrt r0.z, r0.z
    let t741 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t741);
    // 1054: add_sat r0.z, r0.z, cb4[17].w
    let t742 = saturate(bitcast<f32>(r0i.z) + m.ext[17].w);
    r0i.z = bitcast<i32>(t742);
    // 1055: mad r1.z, r15.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t743 = bitcast<f32>(r15i.z) * -0.06666667 + 1.0;
    r1i.z = bitcast<i32>(t743);
    // 1056: max r1.z, r1.z, l(0.00000000e+00)
    let t744 = max(bitcast<f32>(r1i.z), 0.0);
    r1i.z = bitcast<i32>(t744);
    // 1057: mul r0.z, r0.z, r1.z
    let t745 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t745);
    // 1058: mul r2.x, r0.z, l(1.00000005e-03)
    let t746 = bitcast<f32>(r0i.z) * 0.001;
    r2i.x = bitcast<i32>(t746);
    // 1059: mov r2.y, l(0)
    r2i.y = 0i;
    // 1060: add r3.xyzw, r2.xyyx, r5.xyxy
    let t747 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + r5.xyxy;
    r3.x = t747.x;
    r3.y = t747.y;
    r3.z = t747.z;
    r3i.w = bitcast<i32>(t747.w);
    // 1061: sample_b_indexable(texture2d) r1.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t748 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.z = bitcast<i32>(t748);
    // 1062: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t749 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t749);
    // 1063: max r1.z, r1.w, r1.z
    let t750 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t750);
    // 1064: mad r3.xy, r0.z, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r5.xyxx
    let t751 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(0.001, 0.001) + r5.xy;
    r3.x = t751.x;
    r3.y = t751.y;
    // 1065: sample_b_indexable(texture2d) r1.w, r3.xyxx, t4.xyzw, s2, cb4[22].y
    let t752 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t752);
    // 1066: mov r2.zw, -r2.x
    let t753 = (-r2i.xx);
    r2i.z = t753.x;
    r2i.w = t753.y;
    // 1067: add r3.xyzw, r2.xzwy, r5.xyxy
    let t754 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + r5.xyxy;
    r3.x = t754.x;
    r3.y = t754.y;
    r3.z = t754.z;
    r3i.w = bitcast<i32>(t754.w);
    // 1068: sample_b_indexable(texture2d) r2.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t755 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r2i.z = bitcast<i32>(t755);
    // 1069: max r1.w, r1.w, r2.z
    let t756 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t756);
    // 1070: max r1.z, r1.w, r1.z
    let t757 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t757);
    // 1071: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t758 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t758);
    // 1072: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r5.xyxy
    let t759 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r5.xyxy;
    r2i.x = bitcast<i32>(t759.x);
    r2i.y = bitcast<i32>(t759.y);
    r2i.z = bitcast<i32>(t759.z);
    r2i.w = bitcast<i32>(t759.w);
    // 1073: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s2, cb4[22].y
    let t760 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t760);
    // 1074: max r1.w, r1.w, r2.x
    let t761 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t761);
    // 1075: sample_b_indexable(texture2d) r2.x, r2.zwzz, t4.wxyz, s2, cb4[22].y
    let t762 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t762);
    // 1076: mad r2.yz, -r0.z, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), r5.xxyx
    let t763 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec2<f32>(0.001, 0.001) + r5.xy;
    r2i.y = bitcast<i32>(t763.x);
    r2i.z = bitcast<i32>(t763.y);
    // 1077: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s2, cb4[22].y
    let t764 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.y = bitcast<i32>(t764);
    // 1078: max r2.x, r2.y, r2.x
    let t765 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t765);
    // 1079: max r1.w, r1.w, r2.x
    let t766 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t766);
    // 1080: max r1.z, r1.w, r1.z
    let t767 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t767);
    // 1081: max r1.z, r1.y, r1.z
    let t768 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t768);
    // 1082: add r1.z, r1.z, l(-3.00000012e-01)
    let t769 = bitcast<f32>(r1i.z) + -0.3;
    r1i.z = bitcast<i32>(t769);
    // 1083: mul_sat r1.z, r1.z, l(2.50000000e+00)
    let t770 = saturate(bitcast<f32>(r1i.z) * 2.5);
    r1i.z = bitcast<i32>(t770);
    // 1084: add r0.z, r0.z, r0.z
    let t771 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t771);
    // 1085: min r0.z, r0.z, l(1.00000000e+00)
    let t772 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t772);
    // 1086: add r1.z, -r1.y, r1.z
    let t773 = (-bitcast<f32>(r1i.y)) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t773);
    // 1087: mad r0.z, r0.z, r1.z, r1.y
    let t774 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t774);
    // 1088: add r0.z, -r12.w, r0.z
    let t775 = (-r12.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t775);
    // 1089: mad r0.z, r0.w, r0.z, r12.w
    let t776 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + r12.w;
    r0i.z = bitcast<i32>(t776);
    // 1090: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t777 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t777);
    // 1091: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1092: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t778 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t778.x;
    r0i.y = t778.y;
    // 1093: add r0.x, -r0.z, r0.x
    let t779 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t779);
    // 1094: mad r0.x, cb4[16].y, r0.x, r0.z
    let t780 = m.ext[16].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t780);
    // 1095: min r0.x, r0.x, r0.z
    let t781 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t781);
    // 1096: mul r0.x, r0.x, cb4[18].y
    let t782 = bitcast<f32>(r0i.x) * m.ext[18].y;
    r0i.x = bitcast<i32>(t782);
    // 1097: min r0.x, r0.x, r0.y
    let t783 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t783);
    // 1098: max r0.y, cb4[16].z, l(1.09999999e-02)
    let t784 = max(m.ext[16].z, 0.011);
    r0i.y = bitcast<i32>(t784);
    // 1099: min r0.y, r0.y, l(1.00000000e+00)
    let t785 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t785);
    // 1100: add r0.z, r0.x, l(-8.99999961e-03)
    let t786 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t786);
    // 1101: round_pi r0.z, r0.z
    let t787 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t787);
    // 1102: min r0.x, r0.z, r0.x
    let t788 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t788);
    // 1103: mul r0.z, r0.x, r1.x
    let t789 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t789);
    // 1104: mad r0.x, r1.x, r0.x, -r0.y
    let t790 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.x) + (-bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t790);
    // 1105: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1106: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1107: mov o0.w, r0.z
    let t791 = bitcast<f32>(r0i.z);
    o0.w = t791;
    // 1108: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_cloth(i, front, shadow_mask(i));
}
