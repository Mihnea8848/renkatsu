// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/cloth, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_cloth_t_icb = array<vec4<f32>, 19>(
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
fn ac_cloth_t(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 79: mul r0.xyz, v1.ywxy, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t5 = v1.ywx * vec3<f32>(0.5, 0.5, 0.5);
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    r0i.z = bitcast<i32>(t5.z);
    // 80: mul r0.w, r0.x, cb0[21].x
    let t6 = bitcast<f32>(r0i.x) * vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    r0i.w = bitcast<i32>(t6);
    // 81: add r0.xy, r0.y, r0.zwzz
    let t7 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 82: max r0.z, cb0[7].y, cb0[7].x
    let t8 = max(ac_light_color().y, ac_light_color().x);
    r0i.z = bitcast<i32>(t8);
    // 83: max r0.z, r0.z, cb0[7].z
    let t9 = max(bitcast<f32>(r0i.z), ac_light_color().z);
    r0i.z = bitcast<i32>(t9);
    // 84: add r0.z, r0.z, l(1.00000001e-07)
    let t10 = bitcast<f32>(r0i.z) + 1.0e-7;
    r0i.z = bitcast<i32>(t10);
    // 85: div r2.xyz, cb0[7].xyzx, r0.z
    let t11 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r2i.x = bitcast<i32>(t11.x);
    r2i.y = bitcast<i32>(t11.y);
    r2i.z = bitcast<i32>(t11.z);
    // 86: dp3 r0.w, cb0[6].xyzx, cb0[6].xyzx
    let t12 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r0i.w = bitcast<i32>(t12);
    // 87: max r0.w, r0.w, l(1.17549435e-38)
    let t13 = max(bitcast<f32>(r0i.w), 1.1754944e-38);
    r0i.w = bitcast<i32>(t13);
    // 88: rsq r0.w, r0.w
    let t14 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t14);
    // 89: mul r3.xyz, r0.w, cb0[6].xyzx
    let t15 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r3.x = t15.x;
    r3.y = t15.y;
    r3.z = t15.z;
    // 90: mad r4.xyz, cb0[6].xyzx, r0.w, r1.xyzx
    let t16 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t16.x;
    r4.y = t16.y;
    r4i.z = bitcast<i32>(t16.z);
    // 91: dp3 r1.w, r4.xyzx, r4.xyzx
    let t17 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)));
    r1i.w = bitcast<i32>(t17);
    // 92: max r1.w, r1.w, l(1.17549435e-38)
    let t18 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t18);
    // 93: rsq r1.w, r1.w
    let t19 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t19);
    // 94: mul r4.xyz, r1.w, r4.xyzx
    let t20 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z));
    r4.x = t20.x;
    r4.y = t20.y;
    r4i.z = bitcast<i32>(t20.z);
    // 95: mad r5.xy, v5.xyxx, cb4[13].xyxx, cb4[13].zwzz
    let t21 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r5.x = t21.x;
    r5.y = t21.y;
    // 96: sample_indexable(texture2d) r6.xyz, r5.xyxx, t0.xywz, s1
    let t22 = ac_sample(alpha_mask_tex, 4u, r5.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r6.x = t22.x;
    r6.y = t22.y;
    r6.z = t22.z;
    // 97: mul r6.x, r6.x, r6.z
    r6.x = r6.x * r6.z;
    // 98: mad r5.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t23 = r6.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r5.z = t23.x;
    r5i.w = bitcast<i32>(t23.y);
    // 99: dp2 r1.w, r5.zwzz, r5.zwzz
    let t24 = dot(vec2<f32>(r5.z, bitcast<f32>(r5i.w)), vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r1i.w = bitcast<i32>(t24);
    // 100: min r1.w, r1.w, l(1.00000000e+00)
    let t25 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t25);
    // 101: add r1.w, -r1.w, l(1.00000000e+00)
    let t26 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t26);
    // 102: sqrt r1.w, r1.w
    let t27 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t27);
    // 103: max r1.w, r1.w, l(1.00000002e-16)
    let t28 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t28);
    // 104: mul r5.zw, r5.zzzw, cb4[20].y
    let t29 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * m.ext[20].yy;
    r5.z = t29.x;
    r5i.w = bitcast<i32>(t29.y);
    // 105: mov_sat r2.w, cb4[20].y
    let t30 = saturate(m.ext[20].y);
    r2i.w = bitcast<i32>(t30);
    // 106: add r1.w, r1.w, l(-1.00000000e+00)
    let t31 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t31);
    // 107: mad r1.w, r2.w, r1.w, l(1.00000000e+00)
    let t32 = bitcast<f32>(r2i.w) * bitcast<f32>(r1i.w) + 1.0;
    r1i.w = bitcast<i32>(t32);
    // 108: mad r6.xy, cb4[12].zwzz, v5.xyxx, cb4[12].xyxx
    let t33 = m.ext[12].zw * v5.xy + m.ext[12].xy;
    r6.x = t33.x;
    r6.y = t33.y;
    // 109: sample_indexable(texture2d) r7.xy, r6.xyxx, t1.xyzw, s3
    let t34 = ac_sample(liquid_tex, 13u, r6.xy, vec4<f32>(0.0)).xy;
    r7.x = t34.x;
    r7.y = t34.y;
    // 110: add r7.xz, r7.yyxy, l(-1.00000001e-01, 0.00000000e+00, -1.00000001e-01, 0.00000000e+00)
    let t35 = r7.yx + vec2<f32>(-0.1, -0.1);
    r7.x = t35.x;
    r7.z = t35.y;
    // 111: add_sat r7.xz, r7.xxzx, r7.xxzx
    let t36 = saturate(r7.xz + r7.xz);
    r7.x = t36.x;
    r7.z = t36.y;
    // 112: mad r8.xy, r7.xzxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t37 = r7.xz * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r8i.x = bitcast<i32>(t37.x);
    r8.y = t37.y;
    // 113: mul r7.xz, r7.xxzx, r7.xxzx
    let t38 = r7.xz * r7.xz;
    r7.x = t38.x;
    r7.z = t38.y;
    // 114: add_sat r8.zw, cb4[20].zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t39 = saturate(m.ext[20].zw + vec2<f32>(-1.0, -1.0));
    r8i.z = bitcast<i32>(t39.x);
    r8i.w = bitcast<i32>(t39.y);
    // 115: mul r7.xz, r7.xxzx, r8.xxyx
    let t40 = r7.xz * vec2<f32>(bitcast<f32>(r8i.x), r8.y);
    r7.x = t40.x;
    r7.z = t40.y;
    // 116: mad r8.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t41 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r8i.x = bitcast<i32>(t41.x);
    r8.y = t41.y;
    // 117: sample_indexable(texture2d) r9.xyz, r8.xyxx, t2.xyzw, s4
    let t42 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r8i.x), r8.y), vec4<f32>(0.0)).xyz;
    r9i.x = bitcast<i32>(t42.x);
    r9.y = t42.y;
    r9i.z = bitcast<i32>(t42.z);
    // 118: max r10.xyz, r9.zzyz, r9.yxxy
    let t43 = max(vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), r9.y), vec3<f32>(r9.y, bitcast<f32>(r9i.x), bitcast<f32>(r9i.x)));
    r10.x = t43.x;
    r10.y = t43.y;
    r10i.z = bitcast<i32>(t43.z);
    // 119: add_sat r10.xyz, r9.xyzx, -r10.xyzx
    let t44 = saturate(vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) + (-vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z))));
    r10.x = t44.x;
    r10.y = t44.y;
    r10i.z = bitcast<i32>(t44.z);
    // 120: add_sat r11.xyz, cb4[21].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t45 = saturate(m.ext[21].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r11.x = t45.x;
    r11.y = t45.y;
    r11.z = t45.z;
    // 121: min r8.xy, r9.yzyy, r9.xyxx
    let t46 = min(vec2<f32>(r9.y, bitcast<f32>(r9i.z)), vec2<f32>(bitcast<f32>(r9i.x), r9.y));
    r8i.x = bitcast<i32>(t46.x);
    r8.y = t46.y;
    // 122: add r8.xy, r8.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t47 = vec2<f32>(bitcast<f32>(r8i.x), r8.y) + vec2<f32>(-0.1, -0.1);
    r8i.x = bitcast<i32>(t47.x);
    r8.y = t47.y;
    // 123: mul_sat r8.xy, r8.xyxx, l(1.11111116e+00, 1.11111116e+00, 0.00000000e+00, 0.00000000e+00)
    let t48 = saturate(vec2<f32>(bitcast<f32>(r8i.x), r8.y) * vec2<f32>(1.1111112, 1.1111112));
    r8i.x = bitcast<i32>(t48.x);
    r8.y = t48.y;
    // 124: mul r8.zw, r8.zzzw, r7.x
    let t49 = vec2<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * r7.xx;
    r8i.z = bitcast<i32>(t49.x);
    r8i.w = bitcast<i32>(t49.y);
    // 125: mul r9.xy, r7.z, cb4[20].zwzz
    let t50 = r7.zz * m.ext[20].zw;
    r9i.x = bitcast<i32>(t50.x);
    r9.y = t50.y;
    // 126: max r8.zw, r8.zzzw, r9.xxxy
    let t51 = max(vec2<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)), vec2<f32>(bitcast<f32>(r9i.x), r9.y));
    r8i.z = bitcast<i32>(t51.x);
    r8i.w = bitcast<i32>(t51.y);
    // 127: min r8.zw, r10.xxxy, r8.zzzw
    let t52 = min(r10.xy, vec2<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)));
    r8i.z = bitcast<i32>(t52.x);
    r8i.w = bitcast<i32>(t52.y);
    // 128: add r2.w, r8.w, r8.z
    let t53 = bitcast<f32>(r8i.w) + bitcast<f32>(r8i.z);
    r2i.w = bitcast<i32>(t53);
    // 129: mul r9.xyz, r7.x, r11.xyzx
    let t54 = r7.xxx * r11.xyz;
    r9i.x = bitcast<i32>(t54.x);
    r9.y = t54.y;
    r9i.z = bitcast<i32>(t54.z);
    // 130: mul r7.xzw, r7.z, cb4[21].xxyz
    let t55 = r7.zzz * m.ext[21].xyz;
    r7.x = t55.x;
    r7.z = t55.y;
    r7.w = t55.z;
    // 131: max r7.xzw, r7.xxzw, r9.xxyz
    let t56 = max(r7.xzw, vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)));
    r7.x = t56.x;
    r7.z = t56.y;
    r7.w = t56.z;
    // 132: min r3.w, r10.z, r7.x
    let t57 = min(bitcast<f32>(r10i.z), r7.x);
    r3i.w = bitcast<i32>(t57);
    // 133: add r2.w, r2.w, r3.w
    let t58 = bitcast<f32>(r2i.w) + bitcast<f32>(r3i.w);
    r2i.w = bitcast<i32>(t58);
    // 134: min r7.xz, r8.xxyx, r7.zzwz
    let t59 = min(vec2<f32>(bitcast<f32>(r8i.x), r8.y), r7.zw);
    r7.x = t59.x;
    r7.z = t59.y;
    // 135: add r2.w, r2.w, r7.x
    let t60 = bitcast<f32>(r2i.w) + r7.x;
    r2i.w = bitcast<i32>(t60);
    // 136: add r2.w, r7.z, r2.w
    let t61 = r7.z + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t61);
    // 137: min r2.w, r2.w, l(1.00000000e+00)
    let t62 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t62);
    // 138: mad r3.w, r2.w, l(2.00000000e+00), l(-3.00000012e-01)
    let t63 = bitcast<f32>(r2i.w) * 2.0 + -0.3;
    r3i.w = bitcast<i32>(t63);
    // 139: add r6.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t64 = r6.xy + vec2<f32>(0.0125, 0.0125);
    r6.z = t64.x;
    r6.w = t64.y;
    // 140: sample_indexable(texture2d) r4.w, r6.zyzz, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r6.zy, vec4<f32>(0.0)).y;
    // 141: add r4.w, -r7.y, r4.w
    r4.w = (-r7.y) + r4.w;
    // 142: mul r8.x, r3.w, r4.w
    let t65 = bitcast<f32>(r3i.w) * r4.w;
    r8i.x = bitcast<i32>(t65);
    // 143: sample_indexable(texture2d) r4.w, r6.xwxx, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r6.xw, vec4<f32>(0.0)).y;
    // 144: add r4.w, -r7.y, r4.w
    r4.w = (-r7.y) + r4.w;
    // 145: mul r8.y, r3.w, r4.w
    r8.y = bitcast<f32>(r3i.w) * r4.w;
    // 146: mov r8.z, l(0)
    r8i.z = 0i;
    // 147: add r6.xyz, -r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t66 = (-vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z))) + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t66.x;
    r6.y = t66.y;
    r6.z = t66.z;
    // 148: dp3 r3.w, r6.xyzx, r6.xyzx
    let t67 = dot(r6.xyz, r6.xyz);
    r3i.w = bitcast<i32>(t67);
    // 149: rsq r3.w, r3.w
    let t68 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t68);
    // 150: add r2.w, r2.w, l(-1.00000001e-01)
    let t69 = bitcast<f32>(r2i.w) + -0.1;
    r2i.w = bitcast<i32>(t69);
    // 151: mul_sat r2.w, r2.w, l(1.17647064e+00)
    let t70 = saturate(bitcast<f32>(r2i.w) * 1.1764706);
    r2i.w = bitcast<i32>(t70);
    // 152: mad r4.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r4.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 153: mul r2.w, r2.w, r2.w
    let t71 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t71);
    // 154: mul r2.w, r2.w, r4.w
    let t72 = bitcast<f32>(r2i.w) * r4.w;
    r2i.w = bitcast<i32>(t72);
    // 155: min r2.w, r2.w, l(1.00000000e+00)
    let t73 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t73);
    // 156: mad r6.xyz, r6.xyzx, r3.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t74 = r6.xyz * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec3<f32>(-0.0, -0.0, -1.0);
    r6.x = t74.x;
    r6.y = t74.y;
    r6.z = t74.z;
    // 157: mad r6.xyz, r2.w, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t75 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t75.x;
    r6.y = t75.y;
    r6.z = t75.z;
    // 158: dp3 r3.w, r6.xyzx, r6.xyzx
    let t76 = dot(r6.xyz, r6.xyz);
    r3i.w = bitcast<i32>(t76);
    // 159: rsq r3.w, r3.w
    let t77 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t77);
    // 160: mul r6.xyz, r3.w, r6.xyzx
    let t78 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r6.xyz;
    r6.x = t78.x;
    r6.y = t78.y;
    r6.z = t78.z;
    // 161: mul r7.xyz, r1.w, r6.xyzx
    let t79 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r6.xyz;
    r7.x = t79.x;
    r7.y = t79.y;
    r7.z = t79.z;
    // 162: mad r7.xy, r5.zwzz, r6.z, r7.xyxx
    let t80 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * r6.zz + r7.xy;
    r7.x = t80.x;
    r7.y = t80.y;
    // 163: dp3 r1.w, r7.xyzx, r7.xyzx
    let t81 = dot(r7.xyz, r7.xyz);
    r1i.w = bitcast<i32>(t81);
    // 164: rsq r1.w, r1.w
    let t82 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t82);
    // 165: mul r7.xyz, r1.w, r7.xyzx
    let t83 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz;
    r7.x = t83.x;
    r7.y = t83.y;
    r7.z = t83.z;
    // 166: mov r8.x, v6.x
    r8i.x = bitcast<i32>(v6.x);
    // 167: mov r8.y, v8.x
    r8.y = v8.x;
    // 168: mov r8.z, v7.x
    r8i.z = bitcast<i32>(v7.x);
    // 169: dp3 r9.x, r8.xyzx, r7.xyzx
    let t84 = dot(vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)), r7.xyz);
    r9i.x = bitcast<i32>(t84);
    // 170: mov r10.x, v6.y
    r10.x = v6.y;
    // 171: mov r10.y, v8.y
    r10.y = v8.y;
    // 172: mov r10.z, v7.y
    r10i.z = bitcast<i32>(v7.y);
    // 173: dp3 r9.y, r10.xyzx, r7.xyzx
    r9.y = dot(vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z)), r7.xyz);
    // 174: mov r11.x, v6.z
    r11.x = v6.z;
    // 175: mov r11.y, v8.z
    r11.y = v8.z;
    // 176: mov r11.z, v7.z
    r11.z = v7.z;
    // 177: dp3 r9.z, r11.xyzx, r7.xyzx
    let t85 = dot(r11.xyz, r7.xyz);
    r9i.z = bitcast<i32>(t85);
    // 178: dp3 r1.w, r9.xyzx, r9.xyzx
    let t86 = dot(vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)));
    r1i.w = bitcast<i32>(t86);
    // 179: rsq r1.w, r1.w
    let t87 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t87);
    // 180: mul r7.xyz, r1.w, r9.xyzx
    let t88 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z));
    r7.x = t88.x;
    r7.y = t88.y;
    r7.z = t88.z;
    // 181: dp3 r1.w, r4.xyzx, r7.xyzx
    let t89 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), r7.xyz);
    r1i.w = bitcast<i32>(t89);
    arp.n = r7.xyz;
    // 182: mad r4.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t90 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t90.x;
    r4.y = t90.y;
    r4i.z = bitcast<i32>(t90.z);
    // 183: dp3 r3.w, r4.xyzx, r4.xyzx
    let t91 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)));
    r3i.w = bitcast<i32>(t91);
    // 184: max r3.w, r3.w, l(1.17549435e-38)
    let t92 = max(bitcast<f32>(r3i.w), 1.1754944e-38);
    r3i.w = bitcast<i32>(t92);
    // 185: rsq r3.w, r3.w
    let t93 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t93);
    // 186: mul r4.xyz, r3.w, r4.xyzx
    let t94 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z));
    r4.x = t94.x;
    r4.y = t94.y;
    r4i.z = bitcast<i32>(t94.z);
    // 187: dp3 r3.w, r4.xyzx, r7.xyzx
    let t95 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), r7.xyz);
    r3i.w = bitcast<i32>(t95);
    // 188: sample_indexable(texture2d) r4.xy, r5.xyxx, t3.xyzw, s5
    let t96 = ac_sample(detail_tex, 2u, r5.xy, vec4<f32>(0.0)).xy;
    r4.x = t96.x;
    r4.y = t96.y;
    // 189: mad r9.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t97 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r9i.x = bitcast<i32>(t97.x);
    r9.y = t97.y;
    r9i.z = bitcast<i32>(t97.z);
    // 190: add r1.w, r1.w, l(-9.49999988e-01)
    let t98 = bitcast<f32>(r1i.w) + -0.95;
    r1i.w = bitcast<i32>(t98);
    // 191: mul_sat r1.w, r1.w, l(3.00000000e+00)
    let t99 = saturate(bitcast<f32>(r1i.w) * 3.0);
    r1i.w = bitcast<i32>(t99);
    // 192: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    let t100 = saturate(bitcast<f32>(r3i.w) * -0.3 + 0.15);
    r3i.w = bitcast<i32>(t100);
    // 193: max r1.w, r1.w, r3.w
    let t101 = max(bitcast<f32>(r1i.w), bitcast<f32>(r3i.w));
    r1i.w = bitcast<i32>(t101);
    // 194: mul r9.xyz, r1.w, r9.xyzx
    let t102 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t102.x);
    r9.y = t102.y;
    r9i.z = bitcast<i32>(t102.z);
    // 195: add r4.yz, -r4.y, l(0.00000000e+00, 1.00000000e+00, 8.00000012e-01, 0.00000000e+00)
    let t103 = (-r4.yy) + vec2<f32>(1.0, 0.8);
    r4.y = t103.x;
    r4i.z = bitcast<i32>(t103.y);
    // 196: mul r1.w, r4.z, l(1.66666663e+00)
    let t104 = bitcast<f32>(r4i.z) * 1.6666666;
    r1i.w = bitcast<i32>(t104);
    // 197: mul r9.xyz, r1.w, r9.xyzx
    let t105 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t105.x);
    r9.y = t105.y;
    r9i.z = bitcast<i32>(t105.z);
    // 198: sample_b_indexable(texture2d) r12.xyzw, r5.xyxx, t4.xyzw, s2, cb4[22].y
    let t106 = ac_sample_bias(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).xyzw;
    r12i.x = bitcast<i32>(t106.x);
    r12i.y = bitcast<i32>(t106.y);
    r12.z = t106.z;
    r12.w = t106.w;
    // 199: mad r4.zw, v5.xxxy, cb4[5].xxxy, cb4[5].zzzw
    let t107 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r4i.z = bitcast<i32>(t107.x);
    r4.w = t107.y;
    // 200: sample_indexable(texture2d) r13.xyz, r4.zwzz, t5.xyzw, s6
    let t108 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyz;
    r13i.x = bitcast<i32>(t108.x);
    r13i.y = bitcast<i32>(t108.y);
    r13.z = t108.z;
    // 201: add r14.xyz, cb4[6].xyzx, -cb4[7].xyzx
    let t109 = m.ext[6].xyz + (-m.ext[7].xyz);
    r14i.x = bitcast<i32>(t109.x);
    r14i.y = bitcast<i32>(t109.y);
    r14i.z = bitcast<i32>(t109.z);
    // 202: mad r14.xyz, r13.x, r14.xyzx, cb4[7].xyzx
    let t110 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + m.ext[7].xyz;
    r14i.x = bitcast<i32>(t110.x);
    r14i.y = bitcast<i32>(t110.y);
    r14i.z = bitcast<i32>(t110.z);
    // 203: add r15.xyz, -r14.xyzx, cb4[4].xyzx
    let t111 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + m.ext[4].xyz;
    r15i.x = bitcast<i32>(t111.x);
    r15i.y = bitcast<i32>(t111.y);
    r15i.z = bitcast<i32>(t111.z);
    // 204: mad r13.xyw, r13.y, r15.xyxz, r14.xyxz
    let t112 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r13i.x = bitcast<i32>(t112.x);
    r13i.y = bitcast<i32>(t112.y);
    r13i.w = bitcast<i32>(t112.z);
    // 205: add r14.xyz, -r13.xywx, cb4[3].xyzx
    let t113 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + m.ext[3].xyz;
    r14i.x = bitcast<i32>(t113.x);
    r14i.y = bitcast<i32>(t113.y);
    r14i.z = bitcast<i32>(t113.z);
    // 206: mad r13.xyz, r13.z, r14.xyzx, r13.xywx
    let t114 = r13.zzz * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t114.x);
    r13i.y = bitcast<i32>(t114.y);
    r13.z = t114.z;
    // 207: mul r4.zw, r7.y, cb0[65].xxxy
    let t115 = r7.yy * ac_view_col(1).xy;
    r4i.z = bitcast<i32>(t115.x);
    r4.w = t115.y;
    // 208: mad r4.zw, cb0[64].xxxy, r7.x, r4.zzzw
    let t116 = ac_view_col(0).xy * r7.xx + vec2<f32>(bitcast<f32>(r4i.z), r4.w);
    r4i.z = bitcast<i32>(t116.x);
    r4.w = t116.y;
    // 209: mad r4.zw, cb0[66].xxxy, r7.z, r4.zzzw
    let t117 = ac_view_col(2).xy * r7.zz + vec2<f32>(bitcast<f32>(r4i.z), r4.w);
    r4i.z = bitcast<i32>(t117.x);
    r4.w = t117.y;
    // 210: mad r4.zw, r4.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t118 = vec2<f32>(bitcast<f32>(r4i.z), r4.w) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4i.z = bitcast<i32>(t118.x);
    r4.w = t118.y;
    // 211: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t6.xyzw, s9
    let t119 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyzw;
    r14i.x = bitcast<i32>(t119.x);
    r14i.y = bitcast<i32>(t119.y);
    r14i.z = bitcast<i32>(t119.z);
    r14i.w = bitcast<i32>(t119.w);
    // 212: ne r1.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[22].x
    r1i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[22].x);
    // 213: mul r13.xyz, r12.xyzx, r13.xyzx
    let t120 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t120.x);
    r13i.y = bitcast<i32>(t120.y);
    r13.z = t120.z;
    // 214: movc r12.xyz, r1.w, r13.xyzx, r12.xyzx
    let t121 = select(vec3<i32>(r12i.x, r12i.y, bitcast<i32>(r12.z)), vec3<i32>(r13i.x, r13i.y, bitcast<i32>(r13.z)), (r1i.www != vec3<i32>(0i)));
    r12i.x = t121.x;
    r12i.y = t121.y;
    r12.z = bitcast<f32>(t121.z);
    // 215: sample_indexable(texture2d) r13.xyz, r5.xyxx, t7.xyzw, s10
    let t122 = ac_sample(over4_tex, 8u, r5.xy, vec4<f32>(1.0)).xyz;
    r13i.x = bitcast<i32>(t122.x);
    r13i.y = bitcast<i32>(t122.y);
    r13.z = t122.z;
    // 216: mul r5.zw, r13.xxxy, cb4[22].zzzw
    let t123 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * m.ext[22].zw;
    r5.z = t123.x;
    r5i.w = bitcast<i32>(t123.y);
    // 217: mul_sat r1.w, r14.w, r5.z
    let t124 = saturate(bitcast<f32>(r14i.w) * r5.z);
    r1i.w = bitcast<i32>(t124);
    // 218: lt r13.xyw, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), r14.xyxz
    let t125 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r13i.x = t125.x;
    r13i.y = t125.y;
    r13i.w = t125.z;
    // 219: mad r15.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r12.xyzx
    let t126 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r15i.x = bitcast<i32>(t126.x);
    r15i.y = bitcast<i32>(t126.y);
    r15i.z = bitcast<i32>(t126.z);
    // 220: add r15.xyz, r15.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t127 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.x = bitcast<i32>(t127.x);
    r15i.y = bitcast<i32>(t127.y);
    r15i.z = bitcast<i32>(t127.z);
    // 221: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t128 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t128.x);
    r14i.y = bitcast<i32>(t128.y);
    r14i.z = bitcast<i32>(t128.z);
    // 222: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r12.xyzx
    let t129 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r14i.x = bitcast<i32>(t129.x);
    r14i.y = bitcast<i32>(t129.y);
    r14i.z = bitcast<i32>(t129.z);
    // 223: movc r13.xyw, r13.xyxw, r15.xyxz, r14.xyxz
    let t130 = select(r14i.xyz, r15i.xyz, (r13i.xyw != vec3<i32>(0i)));
    r13i.x = t130.x;
    r13i.y = t130.y;
    r13i.w = t130.z;
    // 224: add r13.xyw, -r12.xyxz, r13.xyxw
    let t131 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t131.x);
    r13i.y = bitcast<i32>(t131.y);
    r13i.w = bitcast<i32>(t131.z);
    // 225: mad_sat r13.xyw, r1.w, r13.xyxw, r12.xyxz
    let t132 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z));
    r13i.x = bitcast<i32>(t132.x);
    r13i.y = bitcast<i32>(t132.y);
    r13i.w = bitcast<i32>(t132.z);
    // 226: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t8.xyzw, s8
    let t133 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyzw;
    r14i.x = bitcast<i32>(t133.x);
    r14i.y = bitcast<i32>(t133.y);
    r14i.z = bitcast<i32>(t133.z);
    r14i.w = bitcast<i32>(t133.w);
    // 227: mul_sat r1.w, r5.w, r14.w
    let t134 = saturate(bitcast<f32>(r5i.w) * bitcast<f32>(r14i.w));
    r1i.w = bitcast<i32>(t134);
    // 228: lt r15.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t135 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = t135.x;
    r15i.y = t135.y;
    r15i.z = t135.z;
    // 229: mad r16.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t136 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r16i.x = bitcast<i32>(t136.x);
    r16i.y = bitcast<i32>(t136.y);
    r16i.z = bitcast<i32>(t136.z);
    // 230: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t137 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t137.x);
    r16i.y = bitcast<i32>(t137.y);
    r16i.z = bitcast<i32>(t137.z);
    // 231: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t138 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t138.x);
    r14i.y = bitcast<i32>(t138.y);
    r14i.z = bitcast<i32>(t138.z);
    // 232: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t139 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r14i.x = bitcast<i32>(t139.x);
    r14i.y = bitcast<i32>(t139.y);
    r14i.z = bitcast<i32>(t139.z);
    // 233: movc r14.xyz, r15.xyzx, r16.xyzx, r14.xyzx
    let t140 = select(r14i.xyz, r16i.xyz, (r15i.xyz != vec3<i32>(0i)));
    r14i.x = t140.x;
    r14i.y = t140.y;
    r14i.z = t140.z;
    // 234: add r14.xyz, -r13.xywx, r14.xyzx
    let t141 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t141.x);
    r14i.y = bitcast<i32>(t141.y);
    r14i.z = bitcast<i32>(t141.z);
    // 235: mad_sat r13.xyw, r1.w, r14.xyxz, r13.xyxw
    let t142 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    r13i.x = bitcast<i32>(t142.x);
    r13i.y = bitcast<i32>(t142.y);
    r13i.w = bitcast<i32>(t142.z);
    // 236: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t9.xyzw, s7
    let t143 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyzw;
    r14i.x = bitcast<i32>(t143.x);
    r14i.y = bitcast<i32>(t143.y);
    r14i.z = bitcast<i32>(t143.z);
    r14i.w = bitcast<i32>(t143.w);
    // 237: mul r1.w, r13.z, cb4[18].w
    let t144 = r13.z * m.ext[18].w;
    r1i.w = bitcast<i32>(t144);
    // 238: mul_sat r1.w, r14.w, r1.w
    let t145 = saturate(bitcast<f32>(r14i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t145);
    // 239: lt r15.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t146 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = t146.x;
    r15i.y = t146.y;
    r15i.z = t146.z;
    // 240: mad r16.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t147 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r16i.x = bitcast<i32>(t147.x);
    r16i.y = bitcast<i32>(t147.y);
    r16i.z = bitcast<i32>(t147.z);
    // 241: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t148 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t148.x);
    r16i.y = bitcast<i32>(t148.y);
    r16i.z = bitcast<i32>(t148.z);
    // 242: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t149 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t149.x);
    r14i.y = bitcast<i32>(t149.y);
    r14i.z = bitcast<i32>(t149.z);
    // 243: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t150 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r14i.x = bitcast<i32>(t150.x);
    r14i.y = bitcast<i32>(t150.y);
    r14i.z = bitcast<i32>(t150.z);
    // 244: movc r14.xyz, r15.xyzx, r16.xyzx, r14.xyzx
    let t151 = select(r14i.xyz, r16i.xyz, (r15i.xyz != vec3<i32>(0i)));
    r14i.x = t151.x;
    r14i.y = t151.y;
    r14i.z = t151.z;
    // 245: add r14.xyz, -r13.xywx, r14.xyzx
    let t152 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t152.x);
    r14i.y = bitcast<i32>(t152.y);
    r14i.z = bitcast<i32>(t152.z);
    // 246: mad_sat r13.xyz, r1.w, r14.xyzx, r13.xywx
    let t153 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    r13i.x = bitcast<i32>(t153.x);
    r13i.y = bitcast<i32>(t153.y);
    r13.z = t153.z;
    // 247: add r13.xyz, -r12.xyzx, r13.xyzx
    let t154 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t154.x);
    r13i.y = bitcast<i32>(t154.y);
    r13.z = t154.z;
    // 248: mad r12.xyz, cb4[23].y, r13.xyzx, r12.xyzx
    let t155 = m.ext[23].yyy * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r12i.x = bitcast<i32>(t155.x);
    r12i.y = bitcast<i32>(t155.y);
    r12.z = t155.z;
    // 249: sample_indexable(texture2d) r4.zw, r5.xyxx, t10.ywxz, s11
    let t156 = ac_sample(line_tex, 3u, r5.xy, vec4<f32>(0.0)).xz;
    r4i.z = bitcast<i32>(t156.x);
    r4.w = t156.y;
    // 250: mul r1.w, r4.z, cb4[2].w
    let t157 = bitcast<f32>(r4i.z) * m.ext[2].w;
    r1i.w = bitcast<i32>(t157);
    // 251: add r13.xyz, -r12.xyzx, cb4[2].xyzx
    let t158 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + m.ext[2].xyz;
    r13i.x = bitcast<i32>(t158.x);
    r13i.y = bitcast<i32>(t158.y);
    r13.z = t158.z;
    // 252: mad r12.xyz, r1.w, r13.xyzx, r12.xyzx
    let t159 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r12i.x = bitcast<i32>(t159.x);
    r12i.y = bitcast<i32>(t159.y);
    r12.z = t159.z;
    // 253: mad r13.xyz, r2.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t160 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r13i.x = bitcast<i32>(t160.x);
    r13i.y = bitcast<i32>(t160.y);
    r13.z = t160.z;
    // 254: dp3 r8.x, r8.xyzx, r6.xyzx
    let t161 = dot(vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)), r6.xyz);
    r8i.x = bitcast<i32>(t161);
    // 255: dp3 r8.y, r10.xyzx, r6.xyzx
    r8.y = dot(vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z)), r6.xyz);
    // 256: dp3 r8.z, r11.xyzx, r6.xyzx
    let t162 = dot(r11.xyz, r6.xyz);
    r8i.z = bitcast<i32>(t162);
    // 257: dp3 r1.w, r8.xyzx, r1.xyzx
    let t163 = dot(vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t163);
    // 258: add r1.w, -r1.w, l(1.00000000e+00)
    let t164 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t164);
    // 259: max r3.w, r1.w, l(9.99999975e-05)
    let t165 = max(bitcast<f32>(r1i.w), 0.0001);
    r3i.w = bitcast<i32>(t165);
    // 260: mul r4.z, r3.w, r3.w
    let t166 = bitcast<f32>(r3i.w) * bitcast<f32>(r3i.w);
    r4i.z = bitcast<i32>(t166);
    // 261: mul r3.w, r3.w, r4.z
    let t167 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.z);
    r3i.w = bitcast<i32>(t167);
    // 262: mad r3.w, r3.w, l(1.20000000e+01), l(3.00000012e-01)
    let t168 = bitcast<f32>(r3i.w) * 12.0 + 0.3;
    r3i.w = bitcast<i32>(t168);
    // 263: mul r6.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r6 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 264: round_ni r8.xyzw, r6.xyzw
    let t169 = floor(r6.xyzw);
    r8i.x = bitcast<i32>(t169.x);
    r8.y = t169.y;
    r8i.z = bitcast<i32>(t169.z);
    r8i.w = bitcast<i32>(t169.w);
    // 265: frc r6.xyzw, r6.xyzw
    r6 = fract(r6.xyzw);
    // 266: mul r10.xyzw, r6.xyzw, r6.xyzw
    let t170 = r6.xyzw * r6.xyzw;
    r10.x = t170.x;
    r10.y = t170.y;
    r10i.z = bitcast<i32>(t170.z);
    r10i.w = bitcast<i32>(t170.w);
    // 267: mad r6.xyzw, -r6.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r6 = (-r6.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 268: mul r11.xyzw, r6.xyzw, r10.xyzw
    let t171 = r6.xyzw * vec4<f32>(r10.x, r10.y, bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r11.x = t171.x;
    r11.y = t171.y;
    r11.z = t171.z;
    r11i.w = bitcast<i32>(t171.w);
    // 269: add r14.xyzw, r8.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t172 = vec4<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.x), r8.y) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r14i.x = bitcast<i32>(t172.x);
    r14i.y = bitcast<i32>(t172.y);
    r14i.z = bitcast<i32>(t172.z);
    r14i.w = bitcast<i32>(t172.w);
    // 270: add r15.xyzw, r8.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t173 = vec4<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    r15i.x = bitcast<i32>(t173.x);
    r15i.y = bitcast<i32>(t173.y);
    r15i.z = bitcast<i32>(t173.z);
    r15i.w = bitcast<i32>(t173.w);
    // 271: dp2 r4.z, r8.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t174 = dot(vec2<f32>(bitcast<f32>(r8i.x), r8.y), vec2<f32>(12.9898, 78.233));
    r4i.z = bitcast<i32>(t174);
    // 272: sincos r4.z, null, r4.z
    let sc272_sin = sin(bitcast<f32>(r4i.z));
    let t175 = sc272_sin;
    r4i.z = bitcast<i32>(t175);
    // 273: mul r4.z, r4.z, l(4.37585469e+04)
    let t176 = bitcast<f32>(r4i.z) * 43758.547;
    r4i.z = bitcast<i32>(t176);
    // 274: frc r4.z, r4.z
    let t177 = fract(bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t177);
    // 275: dp2 r5.z, r14.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)), vec2<f32>(12.9898, 78.233));
    // 276: sincos r5.z, null, r5.z
    let sc276_sin = sin(r5.z);
    r5.z = sc276_sin;
    // 277: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 278: dp2 r5.w, r14.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t178 = dot(vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t178);
    // 279: sincos r5.w, null, r5.w
    let sc279_sin = sin(bitcast<f32>(r5i.w));
    let t179 = sc279_sin;
    r5i.w = bitcast<i32>(t179);
    // 280: mul r5.w, r5.w, l(4.37585469e+04)
    let t180 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t180);
    // 281: frc r5.zw, r5.zzzw
    let t181 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t181.x;
    r5i.w = bitcast<i32>(t181.y);
    // 282: dp2 r8.x, r15.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t182 = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(12.9898, 78.233));
    r8i.x = bitcast<i32>(t182);
    // 283: sincos r8.x, null, r8.x
    let sc283_sin = sin(bitcast<f32>(r8i.x));
    let t183 = sc283_sin;
    r8i.x = bitcast<i32>(t183);
    // 284: mul r8.x, r8.x, l(4.37585469e+04)
    let t184 = bitcast<f32>(r8i.x) * 43758.547;
    r8i.x = bitcast<i32>(t184);
    // 285: frc r8.x, r8.x
    let t185 = fract(bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t185);
    // 286: mad r6.xyzw, -r10.xyzw, r6.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r6 = (-vec4<f32>(r10.x, r10.y, bitcast<f32>(r10i.z), bitcast<f32>(r10i.w))) * r6.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 287: mul r5.z, r5.z, r11.x
    r5.z = r5.z * r11.x;
    // 288: mad r4.z, r6.x, r4.z, r5.z
    let t186 = r6.x * bitcast<f32>(r4i.z) + r5.z;
    r4i.z = bitcast<i32>(t186);
    // 289: mul r5.z, r8.x, r11.x
    r5.z = bitcast<f32>(r8i.x) * r11.x;
    // 290: mad r5.z, r6.x, r5.w, r5.z
    r5.z = r6.x * bitcast<f32>(r5i.w) + r5.z;
    // 291: mul r5.z, r5.z, r11.y
    r5.z = r5.z * r11.y;
    // 292: mad r4.z, r6.y, r4.z, r5.z
    let t187 = r6.y * bitcast<f32>(r4i.z) + r5.z;
    r4i.z = bitcast<i32>(t187);
    // 293: add r10.xyzw, r8.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t188 = vec4<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.w), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r10.x = t188.x;
    r10.y = t188.y;
    r10i.z = bitcast<i32>(t188.z);
    r10i.w = bitcast<i32>(t188.w);
    // 294: dp2 r5.z, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(vec2<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)), vec2<f32>(12.9898, 78.233));
    // 295: sincos r5.z, null, r5.z
    let sc295_sin = sin(r5.z);
    r5.z = sc295_sin;
    // 296: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 297: dp2 r5.w, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t189 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t189);
    // 298: sincos r5.w, null, r5.w
    let sc298_sin = sin(bitcast<f32>(r5i.w));
    let t190 = sc298_sin;
    r5i.w = bitcast<i32>(t190);
    // 299: mul r5.w, r5.w, l(4.37585469e+04)
    let t191 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t191);
    // 300: frc r5.zw, r5.zzzw
    let t192 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t192.x;
    r5i.w = bitcast<i32>(t192.y);
    // 301: dp2 r6.x, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.x = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 302: sincos r6.x, null, r6.x
    let sc302_sin = sin(r6.x);
    r6.x = sc302_sin;
    // 303: mul r6.x, r6.x, l(4.37585469e+04)
    r6.x = r6.x * 43758.547;
    // 304: dp2 r6.y, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.y = dot(vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    // 305: sincos r6.y, null, r6.y
    let sc305_sin = sin(r6.y);
    r6.y = sc305_sin;
    // 306: mul r6.y, r6.y, l(4.37585469e+04)
    r6.y = r6.y * 43758.547;
    // 307: frc r6.xy, r6.xyxx
    let t193 = fract(r6.xy);
    r6.x = t193.x;
    r6.y = t193.y;
    // 308: mul r5.w, r5.w, r11.z
    let t194 = bitcast<f32>(r5i.w) * r11.z;
    r5i.w = bitcast<i32>(t194);
    // 309: mad r5.z, r6.z, r5.z, r5.w
    r5.z = r6.z * r5.z + bitcast<f32>(r5i.w);
    // 310: mul r5.w, r6.y, r11.z
    let t195 = r6.y * r11.z;
    r5i.w = bitcast<i32>(t195);
    // 311: mad r5.w, r6.z, r6.x, r5.w
    let t196 = r6.z * r6.x + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t196);
    // 312: mul r5.w, r5.w, r11.w
    let t197 = bitcast<f32>(r5i.w) * bitcast<f32>(r11i.w);
    r5i.w = bitcast<i32>(t197);
    // 313: mad r5.z, r6.w, r5.z, r5.w
    r5.z = r6.w * r5.z + bitcast<f32>(r5i.w);
    // 314: mul r5.z, r5.z, l(2.50000000e-01)
    r5.z = r5.z * 0.25;
    // 315: mad r4.z, r4.z, l(1.25000000e-01), r5.z
    let t198 = bitcast<f32>(r4i.z) * 0.125 + r5.z;
    r4i.z = bitcast<i32>(t198);
    // 316: mul r5.zw, v5.xxxy, l(0.00000000e+00, 0.00000000e+00, 3.20000000e+01, 3.20000000e+01)
    let t199 = v5.xy * vec2<f32>(32.0, 32.0);
    r5.z = t199.x;
    r5i.w = bitcast<i32>(t199.y);
    // 317: round_ni r6.xy, r5.zwzz
    let t200 = floor(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r6.x = t200.x;
    r6.y = t200.y;
    // 318: frc r5.zw, r5.zzzw
    let t201 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t201.x;
    r5i.w = bitcast<i32>(t201.y);
    // 319: mul r6.zw, r5.zzzw, r5.zzzw
    let t202 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * vec2<f32>(r5.z, bitcast<f32>(r5i.w));
    r6.z = t202.x;
    r6.w = t202.y;
    // 320: mad r5.zw, -r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t203 = (-vec2<f32>(r5.z, bitcast<f32>(r5i.w))) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r5.z = t203.x;
    r5i.w = bitcast<i32>(t203.y);
    // 321: mul r8.xy, r5.zwzz, r6.zwzz
    let t204 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * r6.zw;
    r8i.x = bitcast<i32>(t204.x);
    r8.y = t204.y;
    // 322: add r10.xyzw, r6.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t205 = r6.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r10.x = t205.x;
    r10.y = t205.y;
    r10i.z = bitcast<i32>(t205.z);
    r10i.w = bitcast<i32>(t205.w);
    // 323: add r8.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t206 = r6.xy + vec2<f32>(1.0, 1.0);
    r8i.z = bitcast<i32>(t206.x);
    r8i.w = bitcast<i32>(t206.y);
    // 324: dp2 r6.x, r6.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.x = dot(r6.xy, vec2<f32>(12.9898, 78.233));
    // 325: sincos r6.x, null, r6.x
    let sc325_sin = sin(r6.x);
    r6.x = sc325_sin;
    // 326: mul r6.x, r6.x, l(4.37585469e+04)
    r6.x = r6.x * 43758.547;
    // 327: dp2 r6.y, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.y = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 328: sincos r6.y, null, r6.y
    let sc328_sin = sin(r6.y);
    r6.y = sc328_sin;
    // 329: mul r6.y, r6.y, l(4.37585469e+04)
    r6.y = r6.y * 43758.547;
    // 330: frc r6.xy, r6.xyxx
    let t207 = fract(r6.xy);
    r6.x = t207.x;
    r6.y = t207.y;
    // 331: dp2 r9.w, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t208 = dot(vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    r9i.w = bitcast<i32>(t208);
    // 332: sincos r9.w, null, r9.w
    let sc332_sin = sin(bitcast<f32>(r9i.w));
    let t209 = sc332_sin;
    r9i.w = bitcast<i32>(t209);
    // 333: mul r9.w, r9.w, l(4.37585469e+04)
    let t210 = bitcast<f32>(r9i.w) * 43758.547;
    r9i.w = bitcast<i32>(t210);
    // 334: frc r9.w, r9.w
    let t211 = fract(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t211);
    // 335: dp2 r8.z, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t212 = dot(vec2<f32>(bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)), vec2<f32>(12.9898, 78.233));
    r8i.z = bitcast<i32>(t212);
    // 336: sincos r8.z, null, r8.z
    let sc336_sin = sin(bitcast<f32>(r8i.z));
    let t213 = sc336_sin;
    r8i.z = bitcast<i32>(t213);
    // 337: mul r8.z, r8.z, l(4.37585469e+04)
    let t214 = bitcast<f32>(r8i.z) * 43758.547;
    r8i.z = bitcast<i32>(t214);
    // 338: frc r8.z, r8.z
    let t215 = fract(bitcast<f32>(r8i.z));
    r8i.z = bitcast<i32>(t215);
    // 339: mad r5.zw, -r6.zzzw, r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t216 = (-r6.zw) * vec2<f32>(r5.z, bitcast<f32>(r5i.w)) + vec2<f32>(1.0, 1.0);
    r5.z = t216.x;
    r5i.w = bitcast<i32>(t216.y);
    // 340: mul r6.y, r6.y, r8.x
    r6.y = r6.y * bitcast<f32>(r8i.x);
    // 341: mad r6.x, r5.z, r6.x, r6.y
    r6.x = r5.z * r6.x + r6.y;
    // 342: mul r6.y, r8.z, r8.x
    r6.y = bitcast<f32>(r8i.z) * bitcast<f32>(r8i.x);
    // 343: mad r5.z, r5.z, r9.w, r6.y
    r5.z = r5.z * bitcast<f32>(r9i.w) + r6.y;
    // 344: mul r5.z, r5.z, r8.y
    r5.z = r5.z * r8.y;
    // 345: mad r5.z, r5.w, r6.x, r5.z
    r5.z = bitcast<f32>(r5i.w) * r6.x + r5.z;
    // 346: mad r4.z, r5.z, l(5.00000000e-01), r4.z
    let t217 = r5.z * 0.5 + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t217);
    // 347: min r3.w, r3.w, l(1.00000000e+00)
    let t218 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t218);
    // 348: mul r4.z, r4.z, l(7.50000000e-01)
    let t219 = bitcast<f32>(r4i.z) * 0.75;
    r4i.z = bitcast<i32>(t219);
    // 349: max r3.w, r3.w, r4.z
    let t220 = max(bitcast<f32>(r3i.w), bitcast<f32>(r4i.z));
    r3i.w = bitcast<i32>(t220);
    // 350: add r6.xyz, -r12.xyzx, r13.xyzx
    let t221 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r6.x = t221.x;
    r6.y = t221.y;
    r6.z = t221.z;
    // 351: mad r6.xyz, r3.w, r6.xyzx, r12.xyzx
    let t222 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r6.x = t222.x;
    r6.y = t222.y;
    r6.z = t222.z;
    // 352: mul_sat r1.w, r1.w, l(2.40000000e+01)
    let t223 = saturate(bitcast<f32>(r1i.w) * 24.0);
    r1i.w = bitcast<i32>(t223);
    // 353: add r1.w, -r1.w, l(1.00000000e+00)
    let t224 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t224);
    // 354: add_sat r6.xyz, r1.w, r6.xyzx
    let t225 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r6.xyz);
    r6.x = t225.x;
    r6.y = t225.y;
    r6.z = t225.z;
    // 355: add r6.xyz, -r12.xyzx, r6.xyzx
    let t226 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + r6.xyz;
    r6.x = t226.x;
    r6.y = t226.y;
    r6.z = t226.z;
    // 356: mad r6.xyz, r2.w, r6.xyzx, r12.xyzx
    let t227 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r6.x = t227.x;
    r6.y = t227.y;
    r6.z = t227.z;
    // 357: dp3 r1.w, r1.xyzx, r7.xyzx
    let t228 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r7.xyz);
    r1i.w = bitcast<i32>(t228);
    // 358: mul r3.w, cb4[19].x, l(3.00000012e-01)
    let t229 = m.ext[19].x * 0.3;
    r3i.w = bitcast<i32>(t229);
    // 359: max r3.w, r3.w, cb4[21].w
    let t230 = max(bitcast<f32>(r3i.w), m.ext[21].w);
    r3i.w = bitcast<i32>(t230);
    // 360: mad_sat r4.z, r1.w, l(-3.49999994e-01), l(9.49999988e-01)
    let t231 = saturate(bitcast<f32>(r1i.w) * -0.35 + 0.95);
    r4i.z = bitcast<i32>(t231);
    // 361: mad r8.xyz, r6.xyzx, r4.z, -r6.xyzx
    let t232 = r6.xyz * vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) + (-r6.xyz);
    r8i.x = bitcast<i32>(t232.x);
    r8.y = t232.y;
    r8i.z = bitcast<i32>(t232.z);
    // 362: mad r6.xyz, r3.w, r8.xyzx, r6.xyzx
    let t233 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + r6.xyz;
    r6.x = t233.x;
    r6.y = t233.y;
    r6.z = t233.z;
    // 363: mad_sat r6.xyz, cb4[21].w, r9.xyzx, r6.xyzx
    let t234 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) + r6.xyz);
    r6.x = t234.x;
    r6.y = t234.y;
    r6.z = t234.z;
    // 364: ge r3.w, r6.y, r6.z
    r3i.w = select(i32(0i), i32(-1i), r6.y >= r6.z);
    // 365: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 366: mov r8.xy, r6.zyzz
    let t235 = vec2<i32>(bitcast<i32>(r6.z), bitcast<i32>(r6.y));
    r8i.x = t235.x;
    r8.y = bitcast<f32>(t235.y);
    // 367: mov r8.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t236 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r8i.z = t236.x;
    r8i.w = t236.y;
    // 368: add r9.xy, r6.yzyy, -r8.xyxx
    let t237 = r6.yz + (-vec2<f32>(bitcast<f32>(r8i.x), r8.y));
    r9i.x = bitcast<i32>(t237.x);
    r9.y = t237.y;
    // 369: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t238 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r9i.z = t238.x;
    r9i.w = t238.y;
    // 370: mad r8.xyzw, r3.w, r9.xyzw, r8.xyzw
    let t239 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec4<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec4<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t239.x);
    r8.y = t239.y;
    r8i.z = bitcast<i32>(t239.z);
    r8i.w = bitcast<i32>(t239.w);
    // 371: ge r3.w, r6.x, r8.x
    r3i.w = select(i32(0i), i32(-1i), r6.x >= bitcast<f32>(r8i.x));
    // 372: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 373: mov r9.xyz, r8.xywx
    let t240 = vec3<i32>(r8i.x, bitcast<i32>(r8.y), r8i.w);
    r9i.x = t240.x;
    r9.y = bitcast<f32>(t240.y);
    r9i.z = t240.z;
    // 374: mov r9.w, r6.x
    r9i.w = bitcast<i32>(r6.x);
    // 375: mov r8.xyw, r9.wywx
    let t241 = vec3<i32>(r9i.w, bitcast<i32>(r9.y), r9i.x);
    r8i.x = t241.x;
    r8.y = bitcast<f32>(t241.y);
    r8i.w = t241.z;
    // 376: add r8.xyzw, -r9.xyzw, r8.xyzw
    let t242 = (-vec4<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z), bitcast<f32>(r9i.w))) + vec4<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t242.x);
    r8.y = t242.y;
    r8i.z = bitcast<i32>(t242.z);
    r8i.w = bitcast<i32>(t242.w);
    // 377: mad r8.xyzw, r3.w, r8.xyzw, r9.xyzw
    let t243 = vec4<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec4<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r8i.x = bitcast<i32>(t243.x);
    r8.y = t243.y;
    r8i.z = bitcast<i32>(t243.z);
    r8i.w = bitcast<i32>(t243.w);
    // 378: min r3.w, r8.y, r8.w
    let t244 = min(r8.y, bitcast<f32>(r8i.w));
    r3i.w = bitcast<i32>(t244);
    // 379: add r3.w, -r3.w, r8.x
    let t245 = (-bitcast<f32>(r3i.w)) + bitcast<f32>(r8i.x);
    r3i.w = bitcast<i32>(t245);
    // 380: add r4.z, -r8.y, r8.w
    let t246 = (-r8.y) + bitcast<f32>(r8i.w);
    r4i.z = bitcast<i32>(t246);
    // 381: mad r5.z, r3.w, l(6.00000000e+00), l(1.00000001e-10)
    r5.z = bitcast<f32>(r3i.w) * 6.0 + 1.0e-10;
    // 382: div r4.z, r4.z, r5.z
    let t247 = bitcast<f32>(r4i.z) / r5.z;
    r4i.z = bitcast<i32>(t247);
    // 383: add r4.z, r4.z, r8.z
    let t248 = bitcast<f32>(r4i.z) + bitcast<f32>(r8i.z);
    r4i.z = bitcast<i32>(t248);
    // 384: add r5.z, r8.x, l(1.00000001e-10)
    r5.z = bitcast<f32>(r8i.x) + 1.0e-10;
    // 385: div r3.w, r3.w, r5.z
    let t249 = bitcast<f32>(r3i.w) / r5.z;
    r3i.w = bitcast<i32>(t249);
    // 386: mul r5.z, r8.x, l(5.00000000e+01)
    r5.z = bitcast<f32>(r8i.x) * 50.0;
    // 387: min r5.z, r5.z, l(1.00000000e+00)
    r5.z = min(r5.z, 1.0);
    // 388: mad r5.w, r3.w, l(5.00000000e-01), l(5.00000000e-01)
    let t250 = bitcast<f32>(r3i.w) * 0.5 + 0.5;
    r5i.w = bitcast<i32>(t250);
    // 389: mul r5.z, r5.z, r5.w
    r5.z = r5.z * bitcast<f32>(r5i.w);
    // 390: mad r5.w, r8.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t251 = bitcast<f32>(r8i.x) * -0.4 + 1.2;
    r5i.w = bitcast<i32>(t251);
    // 391: mul_sat r5.z, r5.w, r5.z
    r5.z = saturate(bitcast<f32>(r5i.w) * r5.z);
    // 392: add r8.xyz, |r4.z|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t252 = abs(vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r8i.x = bitcast<i32>(t252.x);
    r8.y = t252.y;
    r8i.z = bitcast<i32>(t252.z);
    // 393: frc r8.xyz, r8.xyzx
    let t253 = fract(vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)));
    r8i.x = bitcast<i32>(t253.x);
    r8.y = t253.y;
    r8i.z = bitcast<i32>(t253.z);
    // 394: mad r8.xyz, r8.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t254 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r8i.x = bitcast<i32>(t254.x);
    r8.y = t254.y;
    r8i.z = bitcast<i32>(t254.z);
    // 395: add_sat r8.xyz, |r8.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t255 = saturate(abs(vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r8i.x = bitcast<i32>(t255.x);
    r8.y = t255.y;
    r8i.z = bitcast<i32>(t255.z);
    // 396: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t256 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t256.x);
    r8.y = t256.y;
    r8i.z = bitcast<i32>(t256.z);
    // 397: mad r8.xyz, r5.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t257 = r5.zzz * vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t257.x);
    r8.y = t257.y;
    r8i.z = bitcast<i32>(t257.z);
    // 398: add_sat r3.w, r3.w, r3.w
    let t258 = saturate(bitcast<f32>(r3i.w) + bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t258);
    // 399: mad r8.xyz, r8.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t259 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r8i.x = bitcast<i32>(t259.x);
    r8.y = t259.y;
    r8i.z = bitcast<i32>(t259.z);
    // 400: mad r8.xyz, r3.w, r8.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t260 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r8i.x = bitcast<i32>(t260.x);
    r8.y = t260.y;
    r8i.z = bitcast<i32>(t260.z);
    // 401: dp3 r3.w, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t261 = dot(vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t261);
    // 402: add r9.xyz, -r8.xyzx, r3.w
    let t262 = (-vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z))) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r9i.x = bitcast<i32>(t262.x);
    r9.y = t262.y;
    r9i.z = bitcast<i32>(t262.z);
    // 403: mad r9.xyz, r9.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t263 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z));
    r9i.x = bitcast<i32>(t263.x);
    r9.y = t263.y;
    r9i.z = bitcast<i32>(t263.z);
    // 404: add r10.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t264 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r10.x = t264.x;
    r10.y = t264.y;
    r10i.z = bitcast<i32>(t264.z);
    // 405: dp3 r3.w, r10.xyzx, r10.xyzx
    let t265 = dot(vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z)), vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z)));
    r3i.w = bitcast<i32>(t265);
    // 406: rsq r3.w, r3.w
    let t266 = inverseSqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t266);
    // 407: mul r10.xyz, r3.w, r10.xyzx
    let t267 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z));
    r10.x = t267.x;
    r10.y = t267.y;
    r10i.z = bitcast<i32>(t267.z);
    // 408: dp3 r3.w, r10.xyzx, r7.xyzx
    let t268 = dot(vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z)), r7.xyz);
    r3i.w = bitcast<i32>(t268);
    // 409: add r3.w, r3.w, l(1.00000000e+00)
    let t269 = bitcast<f32>(r3i.w) + 1.0;
    r3i.w = bitcast<i32>(t269);
    // 410: mad_sat r10.y, r3.w, l(-5.00000000e-01), l(1.00000000e+00)
    r10.y = saturate(bitcast<f32>(r3i.w) * -0.5 + 1.0);
    // 411: mul r3.w, r10.y, l(5.00000000e-01)
    let t270 = r10.y * 0.5;
    r3i.w = bitcast<i32>(t270);
    // 412: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t271 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t271.x);
    r9.y = t271.y;
    r9i.z = bitcast<i32>(t271.z);
    // 413: mad r9.xyz, r3.w, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t272 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t272.x);
    r9.y = t272.y;
    r9i.z = bitcast<i32>(t272.z);
    // 414: mul r9.xyz, r6.xyzx, r9.xyzx
    let t273 = r6.xyz * vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t273.x);
    r9.y = t273.y;
    r9i.z = bitcast<i32>(t273.z);
    // 415: mad r11.xyz, r9.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t274 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r11.x = t274.x;
    r11.y = t274.y;
    r11.z = t274.z;
    // 416: add r3.w, r11.y, r11.x
    let t275 = r11.y + r11.x;
    r3i.w = bitcast<i32>(t275);
    // 417: add r3.w, r11.z, r3.w
    let t276 = r11.z + bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t276);
    // 418: mad r12.xyz, r3.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t277 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r12i.x = bitcast<i32>(t277.x);
    r12i.y = bitcast<i32>(t277.y);
    r12.z = t277.z;
    // 419: mad r3.w, r12.x, l(7.50000000e-01), l(1.00000000e+00)
    let t278 = bitcast<f32>(r12i.x) * 0.75 + 1.0;
    r3i.w = bitcast<i32>(t278);
    // 420: and r4.z, v10.x, l(1065353216)
    r4i.z = select(0i, -1i, front) & 1065353216i;
    // 421: mul r13.xyz, r4.z, v7.xyzx
    let t279 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * v7.xyz;
    r13i.x = bitcast<i32>(t279.x);
    r13i.y = bitcast<i32>(t279.y);
    r13.z = t279.z;
    // 422: dp3 r5.z, r13.xyzx, r13.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    // 423: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 424: mul r13.xzw, r5.z, r13.xxyz
    let t280 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t280.x);
    r13.z = t280.y;
    r13i.w = bitcast<i32>(t280.z);
    // 425: dp3 r5.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t281 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.w = bitcast<i32>(t281);
    // 426: mul_sat r5.w, r5.w, l(1.00000000e+01)
    let t282 = saturate(bitcast<f32>(r5i.w) * 10.0);
    r5i.w = bitcast<i32>(t282);
    // 427: mad r6.w, r5.w, l(-2.00000000e+00), l(3.00000000e+00)
    r6.w = bitcast<f32>(r5i.w) * -2.0 + 3.0;
    // 428: mul r5.w, r5.w, r5.w
    let t283 = bitcast<f32>(r5i.w) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t283);
    // 429: mul r5.w, r5.w, r6.w
    let t284 = bitcast<f32>(r5i.w) * r6.w;
    r5i.w = bitcast<i32>(t284);
    // 430: min r5.w, r5.w, l(1.00000000e+00)
    let t285 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t285);
    // 431: mad r14.xyz, cb0[6].xyzx, r0.w, -r1.xyzx
    let t286 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r14i.x = bitcast<i32>(t286.x);
    r14i.y = bitcast<i32>(t286.y);
    r14i.z = bitcast<i32>(t286.z);
    // 432: mad r14.xyz, r5.w, r14.xyzx, r1.xyzx
    let t287 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r14i.x = bitcast<i32>(t287.x);
    r14i.y = bitcast<i32>(t287.y);
    r14i.z = bitcast<i32>(t287.z);
    // 433: dp3 r0.w, r14.xyzx, r7.xyzx
    let t288 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), r7.xyz);
    r0i.w = bitcast<i32>(t288);
    // 434: mov_sat r5.w, r0.w
    let t289 = saturate(bitcast<f32>(r0i.w));
    r5i.w = bitcast<i32>(t289);
    // 435: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 436: mov_sat r6.w, r4.y
    r6.w = saturate(r4.y);
    // 437: add r8.w, -r6.w, l(1.00000000e+00)
    let t290 = (-r6.w) + 1.0;
    r8i.w = bitcast<i32>(t290);
    // 438: mul r5.w, r5.w, r8.w
    let t291 = bitcast<f32>(r5i.w) * bitcast<f32>(r8i.w);
    r5i.w = bitcast<i32>(t291);
    // 439: mul r5.w, r5.w, l(9.52381015e-01)
    let t292 = bitcast<f32>(r5i.w) * 0.952381;
    r5i.w = bitcast<i32>(t292);
    // 440: sample_c_lz_indexable(texture2d) r8.w, v4.xyxx, t14.x, s0, v4.z
    let t293 = ac_shadow;
    r8i.w = bitcast<i32>(t293);
    // 441: add r9.w, -cb3[27].x, l(1.00000000e+00)
    let t294 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r9i.w = bitcast<i32>(t294);
    // 442: mad r8.w, r8.w, cb3[27].x, r9.w
    let t295 = bitcast<f32>(r8i.w) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r9i.w);
    r8i.w = bitcast<i32>(t295);
    // 443: ge r9.w, l(0.00000000e+00), v4.z
    r9i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 444: ge r10.z, v4.z, l(1.00000000e+00)
    r10i.z = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 445: or r9.w, r9.w, r10.z
    r9i.w = r9i.w | r10i.z;
    // 446: movc r8.w, r9.w, l(1.00000000e+00), r8.w
    r8i.w = select(r8i.w, bitcast<i32>(1.0), (r9i.w != i32(0i)));
    // 447: mul r8.w, r8.w, cb2[11].z
    let t296 = bitcast<f32>(r8i.w) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r8i.w = bitcast<i32>(t296);
    // 448: sample_indexable(texture2d) r5.w, r5.w, t11.xzwy, s12
    let t297 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), 0.0).y;
    r5i.w = bitcast<i32>(t297);
    // 449: div r0.xy, r0.xyxx, v1.w
    let t298 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t298.x);
    r0i.y = bitcast<i32>(t298.y);
    // 450: min r9.w, cb0[11].x, cb2[11].y
    let t299 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r9i.w = bitcast<i32>(t299);
    // 451: ftoi r9.w, r9.w
    r9i.w = i32(bitcast<f32>(r9i.w));
    // 452: add r14.xyz, v2.xyzx, -cb0[20].xyzx
    let t300 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r14i.x = bitcast<i32>(t300.x);
    r14i.y = bitcast<i32>(t300.y);
    r14i.z = bitcast<i32>(t300.z);
    // 453: dp3 r10.z, r14.xyzx, r14.xyzx
    let t301 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r10i.z = bitcast<i32>(t301);
    // 454: mad_sat r10.z, r10.z, cb3[31].x, cb3[31].y
    let t302 = saturate(bitcast<f32>(r10i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r10i.z = bitcast<i32>(t302);
    // 455: mov r14.xyz, l(0, 0, 0, 0)
    let t303 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t303.x;
    r14i.y = t303.y;
    r14i.z = t303.z;
    // 456: mov r10.w, l(0)
    r10i.w = 0i;
    // 457: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 458: uge r11.w, r10.w, r9.w
        r11i.w = select(i32(0i), i32(-1i), bitcast<u32>(r10i.w) >= bitcast<u32>(r9i.w));
        // 459: breakp_nz r11.w
        if (r11i.w != 0i) { break; }
        // 460: ushr r11.w, r10.w, l(2)
        r11i.w = bitcast<i32>(bitcast<u32>(r10i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 461: and r12.x, r10.w, l(3)
        r12i.x = r10i.w & 3i;
        // 462: dp4 r11.w, cb2[r11.w + 12].xyzw, icb[r12.x + 0].xyzw
        let t304 = dot(ac_per_draw(r11i.w + 12).xyzw, ac_cloth_t_icb[r12i.x + 0].xyzw);
        r11i.w = bitcast<i32>(t304);
        // 463: ftoi r11.w, r11.w
        r11i.w = i32(bitcast<f32>(r11i.w));
        // 464: mad r15.xyz, -v2.xyzx, cb1[r11.w + 0].w, cb1[r11.w + 0].xyzx
        let t305 = (-v2.xyz) * ac_add_light(i, r11i.w, 0).www + ac_add_light(i, r11i.w, 0).xyz;
        r15i.x = bitcast<i32>(t305.x);
        r15i.y = bitcast<i32>(t305.y);
        r15i.z = bitcast<i32>(t305.z);
        // 465: dp3 r12.x, r15.xyzx, r15.xyzx
        let t306 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r12i.x = bitcast<i32>(t306);
        // 466: max r12.x, r12.x, l(6.10351563e-05)
        let t307 = max(bitcast<f32>(r12i.x), 6.1035156e-5);
        r12i.x = bitcast<i32>(t307);
        // 467: rsq r14.w, r12.x
        let t308 = inverseSqrt(bitcast<f32>(r12i.x));
        r14i.w = bitcast<i32>(t308);
        // 468: mul r15.xyz, r14.w, r15.xyzx
        let t309 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r15i.x = bitcast<i32>(t309.x);
        r15i.y = bitcast<i32>(t309.y);
        r15i.z = bitcast<i32>(t309.z);
        // 469: rcp r14.w, r12.x
        let t310 = 1.0 / bitcast<f32>(r12i.x);
        r14i.w = bitcast<i32>(t310);
        // 470: mul r12.x, r12.x, cb1[r11.w + 512].x
        let t311 = bitcast<f32>(r12i.x) * ac_add_light(i, r11i.w, 512).x;
        r12i.x = bitcast<i32>(t311);
        // 471: mad r12.x, -r12.x, r12.x, l(1.00000000e+00)
        let t312 = (-bitcast<f32>(r12i.x)) * bitcast<f32>(r12i.x) + 1.0;
        r12i.x = bitcast<i32>(t312);
        // 472: max r12.x, r12.x, l(0.00000000e+00)
        let t313 = max(bitcast<f32>(r12i.x), 0.0);
        r12i.x = bitcast<i32>(t313);
        // 473: mul r12.x, r12.x, r12.x
        let t314 = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t314);
        // 474: mul r12.x, r12.x, r14.w
        let t315 = bitcast<f32>(r12i.x) * bitcast<f32>(r14i.w);
        r12i.x = bitcast<i32>(t315);
        // 475: dp3 r14.w, cb1[r11.w + 768].xyzx, r15.xyzx
        let t316 = dot(ac_add_light(i, r11i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r14i.w = bitcast<i32>(t316);
        // 476: mad_sat r14.w, r14.w, cb1[r11.w + 512].z, cb1[r11.w + 512].w
        let t317 = saturate(bitcast<f32>(r14i.w) * ac_add_light(i, r11i.w, 512).z + ac_add_light(i, r11i.w, 512).w);
        r14i.w = bitcast<i32>(t317);
        // 477: mul r14.w, r14.w, r14.w
        let t318 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t318);
        // 478: mul r12.x, r12.x, r14.w
        let t319 = bitcast<f32>(r12i.x) * bitcast<f32>(r14i.w);
        r12i.x = bitcast<i32>(t319);
        // 479: ftoi r14.w, cb3[r11.w + 33].w
        r14i.w = i32(ac_add_shadow(r11i.w, 33).w);
        // 480: ige r15.w, r14.w, l(0)
        r15i.w = select(i32(0i), i32(-1i), r14i.w >= 0i);
        // 481: if_nz r15.w
        if (r15i.w != 0i) {
            // 482: ne r15.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r11.w + 33].z
            r15i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r11i.w, 33).z);
            // 483: if_nz r15.w
            if (r15i.w != 0i) {
                // 484: ge r16.xyz, |r15.zzyz|, |r15.xyxx|
                let t320 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.x = t320.x;
                r16i.y = t320.y;
                r16i.z = t320.z;
                // 485: and r15.w, r16.y, r16.x
                r15i.w = r16i.y & r16i.x;
                // 486: lt r16.xyw, -r15.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t321 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r16i.x = t321.x;
                r16i.y = t321.y;
                r16i.w = t321.z;
                // 487: movc r16.xy, r16.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t322 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r16i.xy != vec2<i32>(0i)));
                r16i.x = t322.x;
                r16i.y = t322.y;
                // 488: and r16.w, r16.w, l(1065353216)
                r16i.w = r16i.w & 1065353216i;
                // 489: movc r16.y, r16.z, r16.y, r16.w
                r16i.y = select(r16i.w, r16i.y, (r16i.z != i32(0i)));
                // 490: movc r15.w, r15.w, r16.x, r16.y
                r15i.w = select(r16i.y, r16i.x, (r15i.w != i32(0i)));
                // 491: round_z r16.x, cb3[r11.w + 33].w
                let t323 = trunc(ac_add_shadow(r11i.w, 33).w);
                r16i.x = bitcast<i32>(t323);
                // 492: add r15.w, r15.w, r16.x
                let t324 = bitcast<f32>(r15i.w) + bitcast<f32>(r16i.x);
                r15i.w = bitcast<i32>(t324);
                // 493: ftoi r14.w, r15.w
                r14i.w = i32(bitcast<f32>(r15i.w));
                // 494: endif
            }
            // 495: ishl r14.w, r14.w, l(2)
            r14i.w = r14i.w << (bitcast<u32>(2i) & u32(31u));
            // 496: mul r16.xyzw, v2.y, cb3[r14.w + 290].xyzw
            let t325 = v2.yyyy * ac_add_shadow(r14i.w, 290).xyzw;
            r16i.x = bitcast<i32>(t325.x);
            r16i.y = bitcast<i32>(t325.y);
            r16i.z = bitcast<i32>(t325.z);
            r16i.w = bitcast<i32>(t325.w);
            // 497: mad r16.xyzw, cb3[r14.w + 289].xyzw, v2.x, r16.xyzw
            let t326 = ac_add_shadow(r14i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t326.x);
            r16i.y = bitcast<i32>(t326.y);
            r16i.z = bitcast<i32>(t326.z);
            r16i.w = bitcast<i32>(t326.w);
            // 498: mad r16.xyzw, cb3[r14.w + 291].xyzw, v2.z, r16.xyzw
            let t327 = ac_add_shadow(r14i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t327.x);
            r16i.y = bitcast<i32>(t327.y);
            r16i.z = bitcast<i32>(t327.z);
            r16i.w = bitcast<i32>(t327.w);
            // 499: add r16.xyzw, r16.xyzw, cb3[r14.w + 292].xyzw
            let t328 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) + ac_add_shadow(r14i.w, 292).xyzw;
            r16i.x = bitcast<i32>(t328.x);
            r16i.y = bitcast<i32>(t328.y);
            r16i.z = bitcast<i32>(t328.z);
            r16i.w = bitcast<i32>(t328.w);
            // 500: div r16.xyz, r16.xyzx, r16.w
            let t329 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t329.x);
            r16i.y = bitcast<i32>(t329.y);
            r16i.z = bitcast<i32>(t329.z);
            // 501: sample_c_lz_indexable(texture2d) r14.w, r16.xyxx, t15.x, s0, r16.z
            let t330 = 1.0;
            r14i.w = bitcast<i32>(t330);
            // 502: add r15.w, l(1.00000000e+00), -cb3[r11.w + 33].x
            let t331 = 1.0 + (-ac_add_shadow(r11i.w, 33).x);
            r15i.w = bitcast<i32>(t331);
            // 503: mad r14.w, r14.w, cb3[r11.w + 33].x, r15.w
            let t332 = bitcast<f32>(r14i.w) * ac_add_shadow(r11i.w, 33).x + bitcast<f32>(r15i.w);
            r14i.w = bitcast<i32>(t332);
            // 504: ge r15.w, l(0.00000000e+00), r16.z
            r15i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 505: ge r16.x, r16.z, l(1.00000000e+00)
            r16i.x = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 506: or r15.w, r15.w, r16.x
            r15i.w = r15i.w | r16i.x;
            // 507: movc r14.w, r15.w, l(1.00000000e+00), r14.w
            r14i.w = select(r14i.w, bitcast<i32>(1.0), (r15i.w != i32(0i)));
            // 508: else
        } else {
            // 509: mov r14.w, l(1.00000000e+00)
            r14i.w = bitcast<i32>(1.0);
            // 510: endif
        }
        // 511: add r15.w, -r14.w, l(1.00000000e+00)
        let t333 = (-bitcast<f32>(r14i.w)) + 1.0;
        r15i.w = bitcast<i32>(t333);
        // 512: mad r14.w, r10.z, r15.w, r14.w
        let t334 = bitcast<f32>(r10i.z) * bitcast<f32>(r15i.w) + bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t334);
        // 513: and r15.w, cb2[10].x, cb1[r11.w + 1280].x
        r15i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r11i.w, 1280).x);
        // 514: mul r12.x, r12.x, r14.w
        let t335 = bitcast<f32>(r12i.x) * bitcast<f32>(r14i.w);
        r12i.x = bitcast<i32>(t335);
        // 515: mul r16.xyz, r12.x, cb1[r11.w + 256].xyzx
        let t336 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * ac_add_light(i, r11i.w, 256).xyz;
        r16i.x = bitcast<i32>(t336.x);
        r16i.y = bitcast<i32>(t336.y);
        r16i.z = bitcast<i32>(t336.z);
        // 516: dp3_sat r11.w, r7.xyzx, r15.xyzx
        let t337 = saturate(dot(r7.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))));
        r11i.w = bitcast<i32>(t337);
        // 517: mad r15.xyz, r16.xyzx, r11.w, r14.xyzx
        let t338 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t338.x);
        r15i.y = bitcast<i32>(t338.y);
        r15i.z = bitcast<i32>(t338.z);
        // 518: movc r14.xyz, r15.w, r15.xyzx, r14.xyzx
        let t339 = select(r14i.xyz, r15i.xyz, (r15i.www != vec3<i32>(0i)));
        r14i.x = t339.x;
        r14i.y = t339.y;
        r14i.z = t339.z;
        // 519: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 520: endloop
    }
    // 521: mov r15.xyz, l(0, 0, 0, 0)
    let t340 = vec3<i32>(0i, 0i, 0i);
    r15i.x = t340.x;
    r15i.y = t340.y;
    r15i.z = t340.z;
    // 522: mov r10.w, l(0)
    r10i.w = 0i;
    // 523: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 524: uge r11.w, r10.w, r9.w
        r11i.w = select(i32(0i), i32(-1i), bitcast<u32>(r10i.w) >= bitcast<u32>(r9i.w));
        // 525: breakp_nz r11.w
        if (r11i.w != 0i) { break; }
        // 526: ushr r11.w, r10.w, l(2)
        r11i.w = bitcast<i32>(bitcast<u32>(r10i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 527: and r12.x, r10.w, l(3)
        r12i.x = r10i.w & 3i;
        // 528: dp4 r11.w, cb2[r11.w + 12].xyzw, icb[r12.x + 0].xyzw
        let t341 = dot(ac_per_draw(r11i.w + 12).xyzw, ac_cloth_t_icb[r12i.x + 0].xyzw);
        r11i.w = bitcast<i32>(t341);
        // 529: ftoi r11.w, r11.w
        r11i.w = i32(bitcast<f32>(r11i.w));
        // 530: mad r16.xyz, -v2.xyzx, cb1[r11.w + 0].w, cb1[r11.w + 0].xyzx
        let t342 = (-v2.xyz) * ac_add_light(i, r11i.w, 0).www + ac_add_light(i, r11i.w, 0).xyz;
        r16i.x = bitcast<i32>(t342.x);
        r16i.y = bitcast<i32>(t342.y);
        r16i.z = bitcast<i32>(t342.z);
        // 531: dp3 r12.x, r16.xyzx, r16.xyzx
        let t343 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r12i.x = bitcast<i32>(t343);
        // 532: max r12.x, r12.x, l(6.10351563e-05)
        let t344 = max(bitcast<f32>(r12i.x), 6.1035156e-5);
        r12i.x = bitcast<i32>(t344);
        // 533: rsq r14.w, r12.x
        let t345 = inverseSqrt(bitcast<f32>(r12i.x));
        r14i.w = bitcast<i32>(t345);
        // 534: mul r16.xyz, r14.w, r16.xyzx
        let t346 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r16i.x = bitcast<i32>(t346.x);
        r16i.y = bitcast<i32>(t346.y);
        r16i.z = bitcast<i32>(t346.z);
        // 535: rcp r14.w, r12.x
        let t347 = 1.0 / bitcast<f32>(r12i.x);
        r14i.w = bitcast<i32>(t347);
        // 536: mul r12.x, r12.x, cb1[r11.w + 512].x
        let t348 = bitcast<f32>(r12i.x) * ac_add_light(i, r11i.w, 512).x;
        r12i.x = bitcast<i32>(t348);
        // 537: mad r12.x, -r12.x, r12.x, l(1.00000000e+00)
        let t349 = (-bitcast<f32>(r12i.x)) * bitcast<f32>(r12i.x) + 1.0;
        r12i.x = bitcast<i32>(t349);
        // 538: max r12.x, r12.x, l(0.00000000e+00)
        let t350 = max(bitcast<f32>(r12i.x), 0.0);
        r12i.x = bitcast<i32>(t350);
        // 539: mul r12.x, r12.x, r12.x
        let t351 = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.x);
        r12i.x = bitcast<i32>(t351);
        // 540: mul r12.x, r12.x, r14.w
        let t352 = bitcast<f32>(r12i.x) * bitcast<f32>(r14i.w);
        r12i.x = bitcast<i32>(t352);
        // 541: dp3 r14.w, cb1[r11.w + 768].xyzx, r16.xyzx
        let t353 = dot(ac_add_light(i, r11i.w, 768).xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r14i.w = bitcast<i32>(t353);
        // 542: mad_sat r14.w, r14.w, cb1[r11.w + 512].z, cb1[r11.w + 512].w
        let t354 = saturate(bitcast<f32>(r14i.w) * ac_add_light(i, r11i.w, 512).z + ac_add_light(i, r11i.w, 512).w);
        r14i.w = bitcast<i32>(t354);
        // 543: mul r14.w, r14.w, r14.w
        let t355 = bitcast<f32>(r14i.w) * bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t355);
        // 544: mul r12.x, r12.x, r14.w
        let t356 = bitcast<f32>(r12i.x) * bitcast<f32>(r14i.w);
        r12i.x = bitcast<i32>(t356);
        // 545: ftoi r14.w, cb3[r11.w + 33].w
        r14i.w = i32(ac_add_shadow(r11i.w, 33).w);
        // 546: ige r15.w, r14.w, l(0)
        r15i.w = select(i32(0i), i32(-1i), r14i.w >= 0i);
        // 547: if_nz r15.w
        if (r15i.w != 0i) {
            // 548: ne r15.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r11.w + 33].z
            r15i.w = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r11i.w, 33).z);
            // 549: if_nz r15.w
            if (r15i.w != 0i) {
                // 550: ge r17.xyz, |r16.zzyz|, |r16.xyxx|
                let t357 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) >= abs(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))));
                r17i.x = t357.x;
                r17i.y = t357.y;
                r17i.z = t357.z;
                // 551: and r15.w, r17.y, r17.x
                r15i.w = r17i.y & r17i.x;
                // 552: lt r17.xyw, -r16.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t358 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t358.x;
                r17i.y = t358.y;
                r17i.w = t358.z;
                // 553: movc r17.xy, r17.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t359 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r17i.x = t359.x;
                r17i.y = t359.y;
                // 554: and r16.w, r17.w, l(1065353216)
                r16i.w = r17i.w & 1065353216i;
                // 555: movc r16.w, r17.z, r17.y, r16.w
                r16i.w = select(r16i.w, r17i.y, (r17i.z != i32(0i)));
                // 556: movc r15.w, r15.w, r17.x, r16.w
                r15i.w = select(r16i.w, r17i.x, (r15i.w != i32(0i)));
                // 557: round_z r16.w, cb3[r11.w + 33].w
                let t360 = trunc(ac_add_shadow(r11i.w, 33).w);
                r16i.w = bitcast<i32>(t360);
                // 558: add r15.w, r15.w, r16.w
                let t361 = bitcast<f32>(r15i.w) + bitcast<f32>(r16i.w);
                r15i.w = bitcast<i32>(t361);
                // 559: ftoi r14.w, r15.w
                r14i.w = i32(bitcast<f32>(r15i.w));
                // 560: endif
            }
            // 561: ishl r14.w, r14.w, l(2)
            r14i.w = r14i.w << (bitcast<u32>(2i) & u32(31u));
            // 562: mul r17.xyzw, v2.y, cb3[r14.w + 290].xyzw
            let t362 = v2.yyyy * ac_add_shadow(r14i.w, 290).xyzw;
            r17i.x = bitcast<i32>(t362.x);
            r17i.y = bitcast<i32>(t362.y);
            r17i.z = bitcast<i32>(t362.z);
            r17i.w = bitcast<i32>(t362.w);
            // 563: mad r17.xyzw, cb3[r14.w + 289].xyzw, v2.x, r17.xyzw
            let t363 = ac_add_shadow(r14i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t363.x);
            r17i.y = bitcast<i32>(t363.y);
            r17i.z = bitcast<i32>(t363.z);
            r17i.w = bitcast<i32>(t363.w);
            // 564: mad r17.xyzw, cb3[r14.w + 291].xyzw, v2.z, r17.xyzw
            let t364 = ac_add_shadow(r14i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t364.x);
            r17i.y = bitcast<i32>(t364.y);
            r17i.z = bitcast<i32>(t364.z);
            r17i.w = bitcast<i32>(t364.w);
            // 565: add r17.xyzw, r17.xyzw, cb3[r14.w + 292].xyzw
            let t365 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + ac_add_shadow(r14i.w, 292).xyzw;
            r17i.x = bitcast<i32>(t365.x);
            r17i.y = bitcast<i32>(t365.y);
            r17i.z = bitcast<i32>(t365.z);
            r17i.w = bitcast<i32>(t365.w);
            // 566: div r17.xyz, r17.xyzx, r17.w
            let t366 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t366.x);
            r17i.y = bitcast<i32>(t366.y);
            r17i.z = bitcast<i32>(t366.z);
            // 567: sample_c_lz_indexable(texture2d) r14.w, r17.xyxx, t15.x, s0, r17.z
            let t367 = 1.0;
            r14i.w = bitcast<i32>(t367);
            // 568: add r15.w, l(1.00000000e+00), -cb3[r11.w + 33].x
            let t368 = 1.0 + (-ac_add_shadow(r11i.w, 33).x);
            r15i.w = bitcast<i32>(t368);
            // 569: mad r14.w, r14.w, cb3[r11.w + 33].x, r15.w
            let t369 = bitcast<f32>(r14i.w) * ac_add_shadow(r11i.w, 33).x + bitcast<f32>(r15i.w);
            r14i.w = bitcast<i32>(t369);
            // 570: ge r15.w, l(0.00000000e+00), r17.z
            r15i.w = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.z));
            // 571: ge r16.w, r17.z, l(1.00000000e+00)
            r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.z) >= 1.0);
            // 572: or r15.w, r15.w, r16.w
            r15i.w = r15i.w | r16i.w;
            // 573: movc r14.w, r15.w, l(1.00000000e+00), r14.w
            r14i.w = select(r14i.w, bitcast<i32>(1.0), (r15i.w != i32(0i)));
            // 574: else
        } else {
            // 575: mov r14.w, l(1.00000000e+00)
            r14i.w = bitcast<i32>(1.0);
            // 576: endif
        }
        // 577: add r15.w, -r14.w, l(1.00000000e+00)
        let t370 = (-bitcast<f32>(r14i.w)) + 1.0;
        r15i.w = bitcast<i32>(t370);
        // 578: mad r14.w, r10.z, r15.w, r14.w
        let t371 = bitcast<f32>(r10i.z) * bitcast<f32>(r15i.w) + bitcast<f32>(r14i.w);
        r14i.w = bitcast<i32>(t371);
        // 579: and r15.w, cb2[10].x, cb1[r11.w + 1280].x
        r15i.w = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r11i.w, 1280).x);
        // 580: mul r12.x, r12.x, r14.w
        let t372 = bitcast<f32>(r12i.x) * bitcast<f32>(r14i.w);
        r12i.x = bitcast<i32>(t372);
        // 581: mul r17.xyz, r12.x, cb1[r11.w + 256].xyzx
        let t373 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * ac_add_light(i, r11i.w, 256).xyz;
        r17i.x = bitcast<i32>(t373.x);
        r17i.y = bitcast<i32>(t373.y);
        r17i.z = bitcast<i32>(t373.z);
        // 582: dp3 r11.w, r16.xyzx, r7.xyzx
        let t374 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), r7.xyz);
        r11i.w = bitcast<i32>(t374);
        // 583: mad r11.w, r11.w, l(5.00000000e-01), l(5.00000000e-01)
        let t375 = bitcast<f32>(r11i.w) * 0.5 + 0.5;
        r11i.w = bitcast<i32>(t375);
        // 584: mad r16.xyz, r11.w, r17.xyzx, r15.xyzx
        let t376 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r16i.x = bitcast<i32>(t376.x);
        r16i.y = bitcast<i32>(t376.y);
        r16i.z = bitcast<i32>(t376.z);
        // 585: movc r15.xyz, r15.w, r16.xyzx, r15.xyzx
        let t377 = select(r15i.xyz, r16i.xyz, (r15i.www != vec3<i32>(0i)));
        r15i.x = t377.x;
        r15i.y = t377.y;
        r15i.z = t377.z;
        // 586: iadd r10.w, r10.w, l(1)
        r10i.w = r10i.w + 1i;
        // 587: endloop
    }
    // 588: add r15.xyz, -r14.xyzx, r15.xyzx
    let t378 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t378.x);
    r15i.y = bitcast<i32>(t378.y);
    r15i.z = bitcast<i32>(t378.z);
    // 589: mad r14.xyz, r15.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t379 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t379.x);
    r14i.y = bitcast<i32>(t379.y);
    r14i.z = bitcast<i32>(t379.z);
    // 590: log r15.xyz, r14.xyzx
    let t380 = log2(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = bitcast<i32>(t380.x);
    r15i.y = bitcast<i32>(t380.y);
    r15i.z = bitcast<i32>(t380.z);
    // 591: mul r15.xyz, r15.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t381 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r15i.x = bitcast<i32>(t381.x);
    r15i.y = bitcast<i32>(t381.y);
    r15i.z = bitcast<i32>(t381.z);
    // 592: max r15.xyz, r15.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t382 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r15i.x = bitcast<i32>(t382.x);
    r15i.y = bitcast<i32>(t382.y);
    r15i.z = bitcast<i32>(t382.z);
    // 593: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t383 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t383.x);
    r15i.y = bitcast<i32>(t383.y);
    r15i.z = bitcast<i32>(t383.z);
    // 594: mov_sat r14.xyz, r14.xyzx
    let t384 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r14i.x = bitcast<i32>(t384.x);
    r14i.y = bitcast<i32>(t384.y);
    r14i.z = bitcast<i32>(t384.z);
    // 595: add r14.xyz, r15.xyzx, r14.xyzx
    let t385 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t385.x);
    r14i.y = bitcast<i32>(t385.y);
    r14i.z = bitcast<i32>(t385.z);
    // 596: dp3 r9.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t386 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r9i.w = bitcast<i32>(t386);
    // 597: add r10.z, -r5.w, l(1.00000000e+00)
    let t387 = (-bitcast<f32>(r5i.w)) + 1.0;
    r10i.z = bitcast<i32>(t387);
    // 598: mad_sat r10.z, r8.w, r10.z, r9.w
    let t388 = saturate(bitcast<f32>(r8i.w) * bitcast<f32>(r10i.z) + bitcast<f32>(r9i.w));
    r10i.z = bitcast<i32>(t388);
    // 599: add r15.xy, r10.z, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t389 = vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) + vec2<f32>(-0.7, -0.3);
    r15i.x = bitcast<i32>(t389.x);
    r15i.y = bitcast<i32>(t389.y);
    // 600: mul_sat r15.xy, r15.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t390 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r15i.x = bitcast<i32>(t390.x);
    r15i.y = bitcast<i32>(t390.y);
    // 601: mad r15.zw, r15.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t391 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r15i.z = bitcast<i32>(t391.x);
    r15i.w = bitcast<i32>(t391.y);
    // 602: mul r15.xy, r15.xyxx, r15.xyxx
    let t392 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
    r15i.x = bitcast<i32>(t392.x);
    r15i.y = bitcast<i32>(t392.y);
    // 603: mul r15.xy, r15.xyxx, r15.zwzz
    let t393 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t393.x);
    r15i.y = bitcast<i32>(t393.y);
    // 604: min r15.xy, r15.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t394 = min(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(1.0, 1.0));
    r15i.x = bitcast<i32>(t394.x);
    r15i.y = bitcast<i32>(t394.y);
    // 605: max r10.w, r5.w, r15.x
    let t395 = max(bitcast<f32>(r5i.w), bitcast<f32>(r15i.x));
    r10i.w = bitcast<i32>(t395);
    // 606: mad r16.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t396 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r16i.x = bitcast<i32>(t396.x);
    r16i.y = bitcast<i32>(t396.y);
    r16i.z = bitcast<i32>(t396.z);
    // 607: max r16.xyz, r16.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t397 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r16i.x = bitcast<i32>(t397.x);
    r16i.y = bitcast<i32>(t397.y);
    r16i.z = bitcast<i32>(t397.z);
    // 608: min r16.xyz, r16.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t398 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r16i.x = bitcast<i32>(t398.x);
    r16i.y = bitcast<i32>(t398.y);
    r16i.z = bitcast<i32>(t398.z);
    // 609: add r16.xyz, r1.xyzx, r16.xyzx
    let t399 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t399.x);
    r16i.y = bitcast<i32>(t399.y);
    r16i.z = bitcast<i32>(t399.z);
    // 610: dp3 r11.w, r16.xyzx, r16.xyzx
    let t400 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r11i.w = bitcast<i32>(t400);
    // 611: max r11.w, r11.w, l(1.17549435e-38)
    let t401 = max(bitcast<f32>(r11i.w), 1.1754944e-38);
    r11i.w = bitcast<i32>(t401);
    // 612: rsq r11.w, r11.w
    let t402 = inverseSqrt(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t402);
    // 613: mul r16.xyz, r11.w, r16.xyzx
    let t403 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t403.x);
    r16i.y = bitcast<i32>(t403.y);
    r16i.z = bitcast<i32>(t403.z);
    // 614: dp3 r11.w, r13.xzwx, r16.xyzx
    let t404 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r11i.w = bitcast<i32>(t404);
    // 615: add r16.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t405 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r16i.x = bitcast<i32>(t405.x);
    r16i.y = bitcast<i32>(t405.y);
    r16i.z = bitcast<i32>(t405.z);
    r16i.w = bitcast<i32>(t405.w);
    // 616: dp3 r12.x, r16.yzwy, r16.yzwy
    let t406 = dot(vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
    r12i.x = bitcast<i32>(t406);
    // 617: sqrt r12.x, r12.x
    let t407 = sqrt(bitcast<f32>(r12i.x));
    r12i.x = bitcast<i32>(t407);
    // 618: div_sat r14.w, r16.x, r12.x
    let t408 = saturate(bitcast<f32>(r16i.x) / bitcast<f32>(r12i.x));
    r14i.w = bitcast<i32>(t408);
    // 619: add r15.zw, r14.w, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t409 = vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r15i.z = bitcast<i32>(t409.x);
    r15i.w = bitcast<i32>(t409.y);
    // 620: mul r15.zw, r15.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t410 = vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r15i.z = bitcast<i32>(t410.x);
    r15i.w = bitcast<i32>(t410.y);
    // 621: mov_sat r15.z, r15.z
    let t411 = saturate(bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t411);
    // 622: mul r14.w, r15.z, l(5.00000000e-01)
    let t412 = bitcast<f32>(r15i.z) * 0.5;
    r14i.w = bitcast<i32>(t412);
    // 623: max r15.w, r15.w, l(0.00000000e+00)
    let t413 = max(bitcast<f32>(r15i.w), 0.0);
    r15i.w = bitcast<i32>(t413);
    // 624: mad r15.z, -r15.z, l(5.00000000e-01), l(1.00000000e+00)
    let t414 = (-bitcast<f32>(r15i.z)) * 0.5 + 1.0;
    r15i.z = bitcast<i32>(t414);
    // 625: mad r14.w, r15.w, r15.z, r14.w
    let t415 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.z) + bitcast<f32>(r14i.w);
    r14i.w = bitcast<i32>(t415);
    // 626: mul r15.z, r14.w, l(7.73993805e-02)
    let t416 = bitcast<f32>(r14i.w) * 0.07739938;
    r15i.z = bitcast<i32>(t416);
    // 627: add r15.w, r14.w, l(5.49999997e-02)
    let t417 = bitcast<f32>(r14i.w) + 0.055;
    r15i.w = bitcast<i32>(t417);
    // 628: mul r15.w, r15.w, l(9.47867334e-01)
    let t418 = bitcast<f32>(r15i.w) * 0.94786733;
    r15i.w = bitcast<i32>(t418);
    // 629: log r15.w, r15.w
    let t419 = log2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t419);
    // 630: mul r15.w, r15.w, l(2.40000010e+00)
    let t420 = bitcast<f32>(r15i.w) * 2.4;
    r15i.w = bitcast<i32>(t420);
    // 631: exp r15.w, r15.w
    let t421 = exp2(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t421);
    // 632: ge r14.w, l(4.04499993e-02), r14.w
    r14i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r14i.w));
    // 633: movc r14.w, r14.w, r15.z, r15.w
    r14i.w = select(r15i.w, r15i.z, (r14i.w != i32(0i)));
    // 634: mad r15.z, -r14.w, l(-5.00000000e-01), r11.w
    let t422 = (-bitcast<f32>(r14i.w)) * -0.5 + bitcast<f32>(r11i.w);
    r15i.z = bitcast<i32>(t422);
    // 635: mad r15.w, -r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t423 = (-bitcast<f32>(r14i.w)) * -0.5 + 1.0;
    r15i.w = bitcast<i32>(t423);
    // 636: div r15.z, r15.z, r15.w
    let t424 = bitcast<f32>(r15i.z) / bitcast<f32>(r15i.w);
    r15i.z = bitcast<i32>(t424);
    // 637: add r15.w, r15.z, l(2.00000003e-01)
    let t425 = bitcast<f32>(r15i.z) + 0.2;
    r15i.w = bitcast<i32>(t425);
    // 638: mul r15.zw, r15.zzzw, l(0.00000000e+00, 0.00000000e+00, 7.69230783e-01, 7.69230783e-01)
    let t426 = vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) * vec2<f32>(0.7692308, 0.7692308);
    r15i.z = bitcast<i32>(t426.x);
    r15i.w = bitcast<i32>(t426.y);
    // 639: max r16.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t427 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r16i.x = bitcast<i32>(t427.x);
    r16i.y = bitcast<i32>(t427.y);
    r16i.z = bitcast<i32>(t427.z);
    // 640: min r16.xyz, r16.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t428 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r16i.x = bitcast<i32>(t428.x);
    r16i.y = bitcast<i32>(t428.y);
    r16i.z = bitcast<i32>(t428.z);
    // 641: dp3 r16.w, r16.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t429 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.w = bitcast<i32>(t429);
    // 642: ge r17.x, r16.y, r16.z
    r17i.x = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 643: and r17.x, r17.x, l(1065353216)
    r17i.x = r17i.x & 1065353216i;
    // 644: add r17.yz, -r16.zzyz, r16.yyzy
    let t430 = (-vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) + vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r17i.y = bitcast<i32>(t430.x);
    r17i.z = bitcast<i32>(t430.y);
    // 645: mad r17.xy, r17.x, r17.yzyy, r16.zyzz
    let t431 = vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.x)) * vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y));
    r17i.x = bitcast<i32>(t431.x);
    r17i.y = bitcast<i32>(t431.y);
    // 646: ge r17.w, r16.x, r17.x
    r17i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r17i.x));
    // 647: and r17.w, r17.w, l(1065353216)
    r17i.w = r17i.w & 1065353216i;
    // 648: mov r17.z, r16.x
    r17i.z = r16i.x;
    // 649: add r18.xyz, -r17.xyzx, r17.zyxz
    let t432 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    r18.x = t432.x;
    r18.y = t432.y;
    r18.z = t432.z;
    // 650: mad r17.xyz, r17.w, r18.xyzx, r17.xyzx
    let t433 = vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w)) * r18.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t433.x);
    r17i.y = bitcast<i32>(t433.y);
    r17i.z = bitcast<i32>(t433.z);
    // 651: min r17.y, r17.y, r17.z
    let t434 = min(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.y = bitcast<i32>(t434);
    // 652: add r17.y, -r17.y, r17.x
    let t435 = (-bitcast<f32>(r17i.y)) + bitcast<f32>(r17i.x);
    r17i.y = bitcast<i32>(t435);
    // 653: add r17.x, r17.x, l(1.00000001e-10)
    let t436 = bitcast<f32>(r17i.x) + 1.0e-10;
    r17i.x = bitcast<i32>(t436);
    // 654: div r17.x, r17.y, r17.x
    let t437 = bitcast<f32>(r17i.y) / bitcast<f32>(r17i.x);
    r17i.x = bitcast<i32>(t437);
    // 655: mad r16.w, r16.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t438 = bitcast<f32>(r16i.w) * -0.3 + 0.3;
    r16i.w = bitcast<i32>(t438);
    // 656: max r0.z, r0.z, l(0.00000000e+00)
    let t439 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t439);
    // 657: max r16.w, r0.z, r16.w
    let t440 = max(bitcast<f32>(r0i.z), bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t440);
    // 658: mul r16.xyz, r16.w, r16.xyzx
    let t441 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t441.x);
    r16i.y = bitcast<i32>(t441.y);
    r16i.z = bitcast<i32>(t441.z);
    // 659: mad r16.w, r17.x, l(2.50000000e-01), l(1.00000000e+00)
    let t442 = bitcast<f32>(r17i.x) * 0.25 + 1.0;
    r16i.w = bitcast<i32>(t442);
    // 660: mul r16.xyz, r16.w, r16.xyzx
    let t443 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t443.x);
    r16i.y = bitcast<i32>(t443.y);
    r16i.z = bitcast<i32>(t443.z);
    // 661: log r17.yzw, r16.xxyz
    let t444 = log2(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r17i.y = bitcast<i32>(t444.x);
    r17i.z = bitcast<i32>(t444.y);
    r17i.w = bitcast<i32>(t444.z);
    // 662: mul r18.xyz, r17.yzwy, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t445 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r18.x = t445.x;
    r18.y = t445.y;
    r18.z = t445.z;
    // 663: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t446 = max(r18.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r18.x = t446.x;
    r18.y = t446.y;
    r18.z = t446.z;
    // 664: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t447 = min(r18.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r18.x = t447.x;
    r18.y = t447.y;
    r18.z = t447.z;
    // 665: mov_sat r16.xyz, r16.xyzx
    let t448 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t448.x);
    r16i.y = bitcast<i32>(t448.y);
    r16i.z = bitcast<i32>(t448.z);
    // 666: add r18.xyz, r18.xyzx, r16.xyzx
    let t449 = r18.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r18.x = t449.x;
    r18.y = t449.y;
    r18.z = t449.z;
    // 667: dp3 r16.w, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t450 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r16i.w = bitcast<i32>(t450);
    // 668: mad r10.z, r10.z, l(6.99999988e-01), l(3.00000012e-01)
    let t451 = bitcast<f32>(r10i.z) * 0.7 + 0.3;
    r10i.z = bitcast<i32>(t451);
    // 669: mad r16.w, r16.w, l(8.00000012e-01), l(2.00000003e-01)
    let t452 = bitcast<f32>(r16i.w) * 0.8 + 0.2;
    r16i.w = bitcast<i32>(t452);
    // 670: mul r10.z, r10.z, r16.w
    let t453 = bitcast<f32>(r10i.z) * bitcast<f32>(r16i.w);
    r10i.z = bitcast<i32>(t453);
    // 671: min r19.xy, r10.z, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t454 = min(vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)), vec2<f32>(1.0, 10.0));
    r19.x = t454.x;
    r19.y = t454.y;
    // 672: sample_indexable(texture2d) r10.z, r15.w, t11.xzyw, s12
    let t455 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)), 0.0).y;
    r10i.z = bitcast<i32>(t455);
    // 673: mad_sat r10.z, r10.z, l(1.20000005e+00), l(-3.00000012e-01)
    let t456 = saturate(bitcast<f32>(r10i.z) * 1.2 + -0.3);
    r10i.z = bitcast<i32>(t456);
    // 674: sample_indexable(texture2d) r15.z, r15.z, t11.xzyw, s12
    let t457 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z)), 0.0).y;
    r15i.z = bitcast<i32>(t457);
    // 675: mov_sat r15.z, r15.z
    let t458 = saturate(bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t458);
    // 676: add r15.w, -r19.x, l(1.00000000e+00)
    let t459 = (-r19.x) + 1.0;
    r15i.w = bitcast<i32>(t459);
    // 677: max r15.w, r10.w, r15.w
    let t460 = max(bitcast<f32>(r10i.w), bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t460);
    // 678: add r15.z, -r10.z, r15.z
    let t461 = (-bitcast<f32>(r10i.z)) + bitcast<f32>(r15i.z);
    r15i.z = bitcast<i32>(t461);
    // 679: mad r10.z, r15.w, r15.z, r10.z
    let t462 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.z) + bitcast<f32>(r10i.z);
    r10i.z = bitcast<i32>(t462);
    // 680: mul r13.xzw, r13.xxzw, l(1.00000000e+00, 0.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t463 = vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r13i.x = bitcast<i32>(t463.x);
    r13.z = t463.y;
    r13i.w = bitcast<i32>(t463.z);
    // 681: dp3 r13.x, r13.xzwx, r1.xyzx
    let t464 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r13i.x = bitcast<i32>(t464);
    // 682: add r13.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t465 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r13.z = t465.x;
    r13i.w = bitcast<i32>(t465.y);
    // 683: add_sat r13.z, r13.z, r13.z
    r13.z = saturate(r13.z + r13.z);
    // 684: add r15.z, -r4.y, l(1.00000000e+00)
    let t466 = (-r4.y) + 1.0;
    r15i.z = bitcast<i32>(t466);
    // 685: mov_sat r15.w, r15.z
    let t467 = saturate(bitcast<f32>(r15i.z));
    r15i.w = bitcast<i32>(t467);
    // 686: mad r5.z, r13.y, r5.z, l(1.00000000e+00)
    r5.z = bitcast<f32>(r13i.y) * r5.z + 1.0;
    // 687: mul_sat r5.z, r5.z, l(5.00000000e-01)
    r5.z = saturate(r5.z * 0.5);
    // 688: add r13.y, -r10.w, l(1.00000000e+00)
    let t468 = (-bitcast<f32>(r10i.w)) + 1.0;
    r13i.y = bitcast<i32>(t468);
    // 689: max r5.z, r5.z, r13.y
    r5.z = max(r5.z, bitcast<f32>(r13i.y));
    // 690: mul r5.z, r10.z, r5.z
    r5.z = bitcast<f32>(r10i.z) * r5.z;
    // 691: add r10.z, r13.x, l(6.00000024e-01)
    let t469 = bitcast<f32>(r13i.x) + 0.6;
    r10i.z = bitcast<i32>(t469);
    // 692: mad_sat r10.z, r10.z, l(-4.16666651e+00), l(5.00000000e+00)
    let t470 = saturate(bitcast<f32>(r10i.z) * -4.1666665 + 5.0);
    r10i.z = bitcast<i32>(t470);
    // 693: mul r5.z, r5.z, r10.z
    r5.z = r5.z * bitcast<f32>(r10i.z);
    // 694: mul r5.z, r13.z, r5.z
    r5.z = r13.z * r5.z;
    // 695: mul r10.z, r15.w, r5.z
    let t471 = bitcast<f32>(r15i.w) * r5.z;
    r10i.z = bitcast<i32>(t471);
    // 696: mul r3.w, r3.w, r10.z
    let t472 = bitcast<f32>(r3i.w) * bitcast<f32>(r10i.z);
    r3i.w = bitcast<i32>(t472);
    // 697: mul r3.w, r5.z, r3.w
    let t473 = r5.z * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t473);
    // 698: mad r20.xyzw, r19.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r20 = r19.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 699: add r5.z, r19.y, l(-1.00000000e+00)
    r5.z = r19.y + -1.0;
    // 700: mul r5.z, r5.z, l(1.11111112e-01)
    r5.z = r5.z * 0.11111111;
    // 701: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 702: add r13.xyz, -r20.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t474 = (-r20.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13i.x = bitcast<i32>(t474.x);
    r13i.y = bitcast<i32>(t474.y);
    r13.z = t474.z;
    // 703: mad r13.xyz, r5.z, r13.xyzx, r20.xyzx
    let t475 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + r20.xyz;
    r13i.x = bitcast<i32>(t475.x);
    r13i.y = bitcast<i32>(t475.y);
    r13.z = t475.z;
    // 704: add r13.xyz, r12.y, r13.xyzx
    let t476 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t476.x);
    r13i.y = bitcast<i32>(t476.y);
    r13.z = t476.z;
    // 705: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t477 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t477.x);
    r13i.y = bitcast<i32>(t477.y);
    r13.z = t477.z;
    // 706: mad r19.yzw, v9.xxyz, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 2.50000000e-01), r7.xxyz
    let t478 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r7.xyz;
    r19.y = t478.x;
    r19.z = t478.y;
    r19.w = t478.z;
    // 707: dp3 r5.z, r19.yzwy, r19.yzwy
    r5.z = dot(r19.yzw, r19.yzw);
    // 708: max r5.z, r5.z, l(1.17549435e-38)
    r5.z = max(r5.z, 1.1754944e-38);
    // 709: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 710: mul r19.yzw, r5.z, r19.yyzw
    let t479 = r5.zzz * r19.yzw;
    r19.y = t479.x;
    r19.z = t479.y;
    r19.w = t479.z;
    // 711: dp3 r5.z, r3.xyzx, r19.yzwy
    r5.z = dot(r3.xyz, r19.yzw);
    // 712: add r5.z, r5.z, l(3.00000000e+00)
    r5.z = r5.z + 3.0;
    // 713: mul_sat r5.z, r5.z, l(2.50000000e-01)
    r5.z = saturate(r5.z * 0.25);
    // 714: mad r19.yzw, r18.xxyz, r5.z, -r13.xxyz
    let t480 = r18.xyz * r5.zzz + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r19.y = t480.x;
    r19.z = t480.y;
    r19.w = t480.z;
    // 715: mad r19.yzw, r19.x, r19.yyzw, r13.xxyz
    let t481 = r19.xxx * r19.yzw + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r19.y = t481.x;
    r19.z = t481.y;
    r19.w = t481.z;
    // 716: max r5.z, r5.w, l(0.00000000e+00)
    r5.z = max(bitcast<f32>(r5i.w), 0.0);
    // 717: max r5.z, r6.w, r5.z
    r5.z = max(r6.w, r5.z);
    // 718: max r5.z, r6.w, r5.z
    r5.z = max(r6.w, r5.z);
    // 719: add r5.w, r5.z, r15.x
    let t482 = r5.z + bitcast<f32>(r15i.x);
    r5i.w = bitcast<i32>(t482);
    // 720: min r5.w, r5.w, l(1.00000000e+00)
    let t483 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t483);
    // 721: mov_sat r20.xyz, r19.yzwy
    let t484 = saturate(r19.yzw);
    r20.x = t484.x;
    r20.y = t484.y;
    r20.z = t484.z;
    // 722: mad r21.xyz, r20.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t485 = r20.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t485.x;
    r21.y = t485.y;
    r21.z = t485.z;
    // 723: dp3 r10.z, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t486 = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r10i.z = bitcast<i32>(t486);
    // 724: add r22.xyz, -r21.xyzx, r10.z
    let t487 = (-r21.xyz) + vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z));
    r22.x = t487.x;
    r22.y = t487.y;
    r22.z = t487.z;
    // 725: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t488 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t488.x;
    r21.y = t488.y;
    r21.z = t488.z;
    // 726: mad r22.xyz, r20.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t489 = r20.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t489.x;
    r22.y = t489.y;
    r22.z = t489.z;
    // 727: dp3 r10.z, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t490 = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r10i.z = bitcast<i32>(t490);
    // 728: add r23.xyz, -r22.xyzx, r10.z
    let t491 = (-r22.xyz) + vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z));
    r23.x = t491.x;
    r23.y = t491.y;
    r23.z = t491.z;
    // 729: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t492 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t492.x;
    r22.y = t492.y;
    r22.z = t492.z;
    // 730: add r22.xyz, -r21.xyzx, r22.xyzx
    let t493 = (-r21.xyz) + r22.xyz;
    r22.x = t493.x;
    r22.y = t493.y;
    r22.z = t493.z;
    // 731: mad r21.xyz, r10.w, r22.xyzx, r21.xyzx
    let t494 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * r22.xyz + r21.xyz;
    r21.x = t494.x;
    r21.y = t494.y;
    r21.z = t494.z;
    // 732: mad r22.xyz, r4.y, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t495 = r4.yyy * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t495.x;
    r22.y = t495.y;
    r22.z = t495.z;
    // 733: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 734: mad r10.z, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    let t496 = r22.x * 0.5 + 0.5;
    r10i.z = bitcast<i32>(t496);
    // 735: mul r23.xyz, r10.z, r14.xyzx
    let t497 = vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r23.x = t497.x;
    r23.y = t497.y;
    r23.z = t497.z;
    // 736: mul r10.w, cb4[15].y, l(8.99999976e-01)
    let t498 = m.ext[15].y * 0.9;
    r10i.w = bitcast<i32>(t498);
    // 737: mov_sat r10.w, r10.w
    let t499 = saturate(bitcast<f32>(r10i.w));
    r10i.w = bitcast<i32>(t499);
    // 738: add r12.y, r10.w, l(5.00000000e-01)
    let t500 = bitcast<f32>(r10i.w) + 0.5;
    r12i.y = bitcast<i32>(t500);
    // 739: min r12.y, r12.y, l(1.00000000e+00)
    let t501 = min(bitcast<f32>(r12i.y), 1.0);
    r12i.y = bitcast<i32>(t501);
    // 740: add r16.w, r0.z, l(-1.00000000e+00)
    let t502 = bitcast<f32>(r0i.z) + -1.0;
    r16i.w = bitcast<i32>(t502);
    // 741: add_sat r18.w, -r16.w, l(1.00000000e+00)
    r18.w = saturate((-bitcast<f32>(r16i.w)) + 1.0);
    // 742: mul r3.w, r4.z, r3.w
    let t503 = bitcast<f32>(r4i.z) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t503);
    // 743: mad r14.xyz, r14.xyzx, r10.z, r21.xyzx
    let t504 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) + r21.xyz;
    r14i.x = bitcast<i32>(t504.x);
    r14i.y = bitcast<i32>(t504.y);
    r14i.z = bitcast<i32>(t504.z);
    // 744: mul r14.xyz, r3.w, r14.xyzx
    let t505 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t505.x);
    r14i.y = bitcast<i32>(t505.y);
    r14i.z = bitcast<i32>(t505.z);
    // 745: mul r14.xyz, r12.y, r14.xyzx
    let t506 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t506.x);
    r14i.y = bitcast<i32>(t506.y);
    r14i.z = bitcast<i32>(t506.z);
    // 746: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t507 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t507.x;
    r21.y = t507.y;
    r21.z = t507.z;
    // 747: dp3 r3.w, r21.xyzx, r21.xyzx
    let t508 = dot(r21.xyz, r21.xyz);
    r3i.w = bitcast<i32>(t508);
    // 748: sqrt r3.w, r3.w
    let t509 = sqrt(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t509);
    // 749: mad r3.w, r3.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t510 = bitcast<f32>(r3i.w) * -0.06666667 + 1.0;
    r3i.w = bitcast<i32>(t510);
    // 750: max r3.w, r3.w, l(0.00000000e+00)
    let t511 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t511);
    // 751: mul r14.xyz, r3.w, r14.xyzx
    let t512 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t512.x);
    r14i.y = bitcast<i32>(t512.y);
    r14i.z = bitcast<i32>(t512.z);
    // 752: max r3.w, r15.y, r18.w
    let t513 = max(bitcast<f32>(r15i.y), r18.w);
    r3i.w = bitcast<i32>(t513);
    // 753: mul r14.xyz, r3.w, r14.xyzx
    let t514 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t514.x);
    r14i.y = bitcast<i32>(t514.y);
    r14i.z = bitcast<i32>(t514.z);
    // 754: mul_sat r14.xyz, r14.xyzx, cb0[7].xyzx
    let t515 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * ac_light_color().xyz);
    r14i.x = bitcast<i32>(t515.x);
    r14i.y = bitcast<i32>(t515.y);
    r14i.z = bitcast<i32>(t515.z);
    // 755: mul r21.xy, r10.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t516 = vec2<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec2<f32>(-0.6, 0.8);
    r21.x = t516.x;
    r21.y = t516.y;
    // 756: mad r10.z, r10.w, l(6.70000017e-01), l(3.30000013e-01)
    let t517 = bitcast<f32>(r10i.w) * 0.67 + 0.33;
    r10i.z = bitcast<i32>(t517);
    // 757: add r12.y, -r1.w, l(1.00000000e+00)
    let t518 = (-bitcast<f32>(r1i.w)) + 1.0;
    r12i.y = bitcast<i32>(t518);
    // 758: max r12.y, r12.y, l(9.99999975e-05)
    let t519 = max(bitcast<f32>(r12i.y), 0.0001);
    r12i.y = bitcast<i32>(t519);
    // 759: mul r18.w, r12.y, r12.y
    r18.w = bitcast<f32>(r12i.y) * bitcast<f32>(r12i.y);
    // 760: mul r12.y, r12.y, r18.w
    let t520 = bitcast<f32>(r12i.y) * r18.w;
    r12i.y = bitcast<i32>(t520);
    // 761: mul r12.y, r12.y, l(2.50000000e-01)
    let t521 = bitcast<f32>(r12i.y) * 0.25;
    r12i.y = bitcast<i32>(t521);
    // 762: min r10.x, r12.y, l(1.00000000e+00)
    r10.x = min(bitcast<f32>(r12i.y), 1.0);
    // 763: movc r12.y, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r12i.y = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 764: mul r10.xy, r10.xyxx, r12.y
    let t522 = r10.xy * vec2<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y));
    r10.x = t522.x;
    r10.y = t522.y;
    // 765: mul r21.zw, r10.xxxy, r10.z
    let t523 = r10.xy * vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z));
    r21.z = t523.x;
    r21.w = t523.y;
    // 766: mad r22.xw, r19.x, l(2.00000003e-01, 0.00000000e+00, 0.00000000e+00, -8.99999976e-01), l(4.00000006e-01, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t524 = r19.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r22.x = t524.x;
    r22.w = t524.y;
    // 767: add r0.w, r0.w, r20.w
    let t525 = bitcast<f32>(r0i.w) + r20.w;
    r0i.w = bitcast<i32>(t525);
    // 768: add r12.y, -r22.x, l(1.00000000e+00)
    let t526 = (-r22.x) + 1.0;
    r12i.y = bitcast<i32>(t526);
    // 769: mul r0.w, r0.w, r12.y
    let t527 = bitcast<f32>(r0i.w) * bitcast<f32>(r12i.y);
    r0i.w = bitcast<i32>(t527);
    // 770: add r12.y, r20.w, r20.w
    let t528 = r20.w + r20.w;
    r12i.y = bitcast<i32>(t528);
    // 771: div r0.w, r0.w, r12.y
    let t529 = bitcast<f32>(r0i.w) / bitcast<f32>(r12i.y);
    r0i.w = bitcast<i32>(t529);
    // 772: add_sat r0.w, r0.w, r22.x
    let t530 = saturate(bitcast<f32>(r0i.w) + r22.x);
    r0i.w = bitcast<i32>(t530);
    // 773: min r0.w, r19.x, r0.w
    let t531 = min(r19.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t531);
    // 774: add r8.xyz, r8.xyzx, -r13.xyzx
    let t532 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r8i.x = bitcast<i32>(t532.x);
    r8.y = t532.y;
    r8i.z = bitcast<i32>(t532.z);
    // 775: mad r8.xyz, r0.w, r8.xyzx, r13.xyzx
    let t533 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r8i.x = bitcast<i32>(t533.x);
    r8.y = t533.y;
    r8i.z = bitcast<i32>(t533.z);
    // 776: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t534 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t534);
    // 777: dp3 r12.y, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t535 = dot(vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r12i.y = bitcast<i32>(t535);
    // 778: mad r18.w, r4.y, l(-5.00000000e-01), r21.x
    r18.w = r4.y * -0.5 + r21.x;
    // 779: add r0.w, r0.w, r18.w
    let t536 = bitcast<f32>(r0i.w) + r18.w;
    r0i.w = bitcast<i32>(t536);
    // 780: add r0.w, r0.w, l(3.00000012e-01)
    let t537 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t537);
    // 781: add r24.xyz, -r8.xyzx, r12.y
    let t538 = (-vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z))) + vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y));
    r24.x = t538.x;
    r24.y = t538.y;
    r24.z = t538.z;
    // 782: mad r8.xyz, r0.w, r24.xyzx, r8.xyzx
    let t539 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r24.xyz + vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t539.x);
    r8.y = t539.y;
    r8i.z = bitcast<i32>(t539.z);
    // 783: mov r7.w, l(1.00000000e+00)
    r7.w = 1.0;
    // 784: dp4 r24.x, cb2[25].xyzw, r7.xyzw
    r24.x = dot(ac_sh(0).xyzw, r7.xyzw);
    // 785: dp4 r24.y, cb2[26].xyzw, r7.xyzw
    r24.y = dot(ac_sh(1).xyzw, r7.xyzw);
    // 786: dp4 r24.z, cb2[27].xyzw, r7.xyzw
    r24.z = dot(ac_sh(2).xyzw, r7.xyzw);
    // 787: mul r25.xyzw, r7.yzzx, r7.xyzz
    r25 = r7.yzzx * r7.xyzz;
    // 788: dp4 r26.x, cb2[28].xyzw, r25.xyzw
    r26.x = dot(ac_sh(3).xyzw, r25.xyzw);
    // 789: dp4 r26.y, cb2[29].xyzw, r25.xyzw
    r26.y = dot(ac_sh(4).xyzw, r25.xyzw);
    // 790: dp4 r26.z, cb2[30].xyzw, r25.xyzw
    r26.z = dot(ac_sh(5).xyzw, r25.xyzw);
    // 791: mul r0.w, r7.y, r7.y
    let t540 = r7.y * r7.y;
    r0i.w = bitcast<i32>(t540);
    // 792: mad r0.w, r7.x, r7.x, -r0.w
    let t541 = r7.x * r7.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t541);
    // 793: mad r25.xyz, cb2[31].xyzx, r0.w, r26.xyzx
    let t542 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r26.xyz;
    r25.x = t542.x;
    r25.y = t542.y;
    r25.z = t542.z;
    // 794: add r24.xyz, r24.xyzx, r25.xyzx
    let t543 = r24.xyz + r25.xyz;
    r24.x = t543.x;
    r24.y = t543.y;
    r24.z = t543.z;
    // 795: max r24.xyz, r24.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t544 = max(r24.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r24.x = t544.x;
    r24.y = t544.y;
    r24.z = t544.z;
    // 796: dp3 r0.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t545 = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t545);
    // 797: add r25.xyz, -r24.xyzx, r0.w
    let t546 = (-r24.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r25.x = t546.x;
    r25.y = t546.y;
    r25.z = t546.z;
    // 798: mad_sat r24.xyz, r25.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r24.xyzx
    let t547 = saturate(r25.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r24.xyz);
    r24.x = t547.x;
    r24.y = t547.y;
    r24.z = t547.z;
    // 799: max r0.w, r15.z, l(7.50000000e-01)
    let t548 = max(bitcast<f32>(r15i.z), 0.75);
    r0i.w = bitcast<i32>(t548);
    // 800: min r0.w, r0.w, l(1.00000000e+00)
    let t549 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t549);
    // 801: max r17.yzw, r17.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t550 = max(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(0.0, 0.0, 0.0));
    r17i.y = bitcast<i32>(t550.x);
    r17i.z = bitcast<i32>(t550.y);
    r17i.w = bitcast<i32>(t550.z);
    // 802: min r17.yzw, r17.yyzw, l(0.00000000e+00, 9.90000000e+01, 9.90000000e+01, 9.90000000e+01)
    let t551 = min(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(99.0, 99.0, 99.0));
    r17i.y = bitcast<i32>(t551.x);
    r17i.z = bitcast<i32>(t551.y);
    r17i.w = bitcast<i32>(t551.z);
    // 803: add r16.xyz, r16.xyzx, r17.yzwy
    let t552 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r16i.x = bitcast<i32>(t552.x);
    r16i.y = bitcast<i32>(t552.y);
    r16i.z = bitcast<i32>(t552.z);
    // 804: max r7.w, r16.y, r16.x
    r7.w = max(bitcast<f32>(r16i.y), bitcast<f32>(r16i.x));
    // 805: max r7.w, r16.z, r7.w
    r7.w = max(bitcast<f32>(r16i.z), r7.w);
    // 806: min r7.w, r7.w, l(2.09999990e+00)
    r7.w = min(r7.w, 2.1);
    // 807: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 808: mad r7.w, r7.w, l(4.54545438e-01), l(5.00000000e-01)
    r7.w = r7.w * 0.45454544 + 0.5;
    // 809: max r7.w, r7.w, l(5.00000000e-01)
    r7.w = max(r7.w, 0.5);
    // 810: mad r16.xyz, r24.xyzx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t553 = r24.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t553.x);
    r16i.y = bitcast<i32>(t553.y);
    r16i.z = bitcast<i32>(t553.z);
    // 811: mad r16.xyz, r7.w, r16.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t554 = r7.www * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t554.x);
    r16i.y = bitcast<i32>(t554.y);
    r16i.z = bitcast<i32>(t554.z);
    // 812: add r0.w, -r22.y, r22.z
    let t555 = (-r22.y) + r22.z;
    r0i.w = bitcast<i32>(t555);
    // 813: mad r17.yzw, r16.xxyz, r0.w, r22.y
    let t556 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r22.yyy;
    r17i.y = bitcast<i32>(t556.x);
    r17i.z = bitcast<i32>(t556.y);
    r17i.w = bitcast<i32>(t556.z);
    // 814: mul r22.xyz, r0.z, r2.xyzx
    let t557 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r22.x = t557.x;
    r22.y = t557.y;
    r22.z = t557.z;
    // 815: max r0.w, r22.y, r22.x
    let t558 = max(r22.y, r22.x);
    r0i.w = bitcast<i32>(t558);
    // 816: max r0.w, r22.z, r0.w
    let t559 = max(r22.z, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t559);
    // 817: mul r0.w, r0.w, r0.z
    let t560 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t560);
    // 818: max r0.w, r0.w, l(0.00000000e+00)
    let t561 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t561);
    // 819: min r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 2.00000000e+00)
    let t562 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 2.0));
    r0i.z = bitcast<i32>(t562.x);
    r0i.w = bitcast<i32>(t562.y);
    // 820: mad r8.xyz, r8.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t563 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r8i.x = bitcast<i32>(t563.x);
    r8.y = t563.y;
    r8i.z = bitcast<i32>(t563.z);
    // 821: add r0.w, r0.w, l(-1.00000000e+00)
    let t564 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t564);
    // 822: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t565 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t565);
    // 823: add r22.xyz, -r8.xyzx, r17.yzwy
    let t566 = (-vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z))) + vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r22.x = t566.x;
    r22.y = t566.y;
    r22.z = t566.z;
    // 824: mad r8.xyz, r0.w, r22.xyzx, r8.xyzx
    let t567 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r22.xyz + vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t567.x);
    r8.y = t567.y;
    r8i.z = bitcast<i32>(t567.z);
    // 825: mad r10.xy, -r10.z, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t568 = (-vec2<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z))) * r10.xy + vec2<f32>(1.0, 1.0);
    r10.x = t568.x;
    r10.y = t568.y;
    // 826: mad r22.xy, r4.y, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t569 = r4.yy * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r22.x = t569.x;
    r22.y = t569.y;
    // 827: add r0.w, -r22.x, l(1.00000000e+00)
    let t570 = (-r22.x) + 1.0;
    r0i.w = bitcast<i32>(t570);
    // 828: mad r16.xyz, r16.xyzx, r0.w, r22.x
    let t571 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r22.xxx;
    r16i.x = bitcast<i32>(t571.x);
    r16i.y = bitcast<i32>(t571.y);
    r16i.z = bitcast<i32>(t571.z);
    // 829: dp3 r0.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t572 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t572);
    // 830: add r24.xyz, -r16.xyzx, r0.w
    let t573 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t573.x;
    r24.y = t573.y;
    r24.z = t573.z;
    // 831: mad_sat r16.xyz, r22.y, r24.xyzx, r16.xyzx
    let t574 = saturate(r22.yyy * r24.xyz + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r16i.x = bitcast<i32>(t574.x);
    r16i.y = bitcast<i32>(t574.y);
    r16i.z = bitcast<i32>(t574.z);
    // 832: mul r0.w, r19.x, r5.w
    let t575 = r19.x * bitcast<f32>(r5i.w);
    r0i.w = bitcast<i32>(t575);
    // 833: mul r0.w, r10.w, r0.w
    let t576 = bitcast<f32>(r10i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t576);
    // 834: mul r4.y, r0.w, l(7.50000000e-01)
    r4.y = bitcast<f32>(r0i.w) * 0.75;
    // 835: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t577 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t577);
    // 836: add r5.w, -r5.w, l(1.00000000e+00)
    let t578 = (-bitcast<f32>(r5i.w)) + 1.0;
    r5i.w = bitcast<i32>(t578);
    // 837: add r5.w, r9.w, r5.w
    let t579 = bitcast<f32>(r9i.w) + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t579);
    // 838: min r5.w, r5.w, l(1.00000000e+00)
    let t580 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t580);
    // 839: add r5.w, r5.w, l(-1.00000000e+00)
    let t581 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t581);
    // 840: mad r5.w, r21.y, r5.w, l(1.00000000e+00)
    let t582 = r21.y * bitcast<f32>(r5i.w) + 1.0;
    r5i.w = bitcast<i32>(t582);
    // 841: mad r6.w, r6.w, l(-6.99999988e-01), l(1.00000000e+00)
    r6.w = r6.w * -0.7 + 1.0;
    // 842: min r5.w, r5.w, r6.w
    let t583 = min(bitcast<f32>(r5i.w), r6.w);
    r5i.w = bitcast<i32>(t583);
    // 843: mul r5.w, r19.x, r5.w
    let t584 = r19.x * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t584);
    // 844: add r22.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t585 = (-vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r22.x = t585.x;
    r22.y = t585.y;
    r22.z = t585.z;
    // 845: mad r22.xyz, r5.w, r22.xyzx, r8.xyzx
    let t586 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r22.xyz + vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z));
    r22.x = t586.x;
    r22.y = t586.y;
    r22.z = t586.z;
    // 846: mov_sat r17.xyzw, r17.xyzw
    let t587 = saturate(vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r17i.x = bitcast<i32>(t587.x);
    r17i.y = bitcast<i32>(t587.y);
    r17i.z = bitcast<i32>(t587.z);
    r17i.w = bitcast<i32>(t587.w);
    // 847: add r19.yzw, r19.yyzw, -r20.xxyz
    let t588 = r19.yzw + (-r20.xyz);
    r19.y = t588.x;
    r19.z = t588.y;
    r19.w = t588.z;
    // 848: mad r19.yzw, r15.y, r19.yyzw, r20.xxyz
    let t589 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)) * r19.yzw + r20.xyz;
    r19.y = t589.x;
    r19.z = t589.y;
    r19.w = t589.z;
    // 849: max r5.w, r18.y, r18.x
    let t590 = max(r18.y, r18.x);
    r5i.w = bitcast<i32>(t590);
    // 850: max r5.w, r18.z, r5.w
    let t591 = max(r18.z, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t591);
    // 851: min r15.yz, r5.w, l(0.00000000e+00, 1.00000000e+01, 7.00000000e+00, 0.00000000e+00)
    let t592 = min(vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), vec2<f32>(10.0, 7.0));
    r15i.y = bitcast<i32>(t592.x);
    r15i.z = bitcast<i32>(t592.y);
    // 852: mad r18.xyz, r17.yzwy, r22.w, r19.yzwy
    let t593 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) * r22.www + r19.yzw;
    r18.x = t593.x;
    r18.y = t593.y;
    r18.z = t593.z;
    // 853: dp3 r5.w, r18.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t594 = dot(r18.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t594);
    // 854: add r6.w, r15.y, l(-1.00000000e+00)
    r6.w = bitcast<f32>(r15i.y) + -1.0;
    // 855: add r19.yzw, -r18.xxyz, r5.w
    let t595 = (-r18.xyz) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r19.y = t595.x;
    r19.z = t595.y;
    r19.w = t595.z;
    // 856: mad r19.yzw, -r6.w, r19.yyzw, r18.xxyz
    let t596 = (-r6.www) * r19.yzw + r18.xyz;
    r19.y = t596.x;
    r19.z = t596.y;
    r19.w = t596.z;
    // 857: add r24.xyz, -r20.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t597 = (-r20.xyz) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r24.x = t597.x;
    r24.y = t597.y;
    r24.z = t597.z;
    // 858: mad_sat r24.xyz, r2.w, r24.xyzx, r20.xyzx
    let t598 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r24.xyz + r20.xyz);
    r24.x = t598.x;
    r24.y = t598.y;
    r24.z = t598.z;
    // 859: dp3 r2.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t599 = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t599);
    // 860: add r25.xyz, -r24.xyzx, r2.w
    let t600 = (-r24.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r25.x = t600.x;
    r25.y = t600.y;
    r25.z = t600.z;
    // 861: mad r24.xyz, r0.z, r25.xyzx, r24.xyzx
    let t601 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r25.xyz + r24.xyz;
    r24.x = t601.x;
    r24.y = t601.y;
    r24.z = t601.z;
    // 862: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t602 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t602);
    // 863: add r2.w, r17.x, r15.z
    let t603 = bitcast<f32>(r17i.x) + bitcast<f32>(r15i.z);
    r2i.w = bitcast<i32>(t603);
    // 864: add r0.z, r0.z, r2.w
    let t604 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t604);
    // 865: add r0.z, r0.z, l(-8.00000012e-01)
    let t605 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t605);
    // 866: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t606 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t606);
    // 867: max r0.z, r0.z, l(3.30000013e-01)
    let t607 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t607);
    // 868: min r0.z, r0.z, l(1.00000000e+00)
    let t608 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t608);
    // 869: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t609 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.x = bitcast<i32>(t609);
    // 870: add r2.yzw, r17.yyzw, r24.xxyz
    let t610 = vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + r24.xyz;
    r2i.y = bitcast<i32>(t610.x);
    r2i.z = bitcast<i32>(t610.y);
    r2i.w = bitcast<i32>(t610.z);
    // 871: mul_sat r2.yzw, r0.z, r2.yyzw
    let t611 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t611.x);
    r2i.z = bitcast<i32>(t611.y);
    r2i.w = bitcast<i32>(t611.z);
    // 872: mul r0.z, r19.x, r17.x
    let t612 = r19.x * bitcast<f32>(r17i.x);
    r0i.z = bitcast<i32>(t612);
    // 873: mul_sat r0.z, r2.x, r0.z
    let t613 = saturate(bitcast<f32>(r2i.x) * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t613);
    // 874: add r17.xyz, -r2.yzwy, r13.xyzx
    let t614 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r17i.x = bitcast<i32>(t614.x);
    r17i.y = bitcast<i32>(t614.y);
    r17i.z = bitcast<i32>(t614.z);
    // 875: mad r2.xyw, r0.z, r17.yzyx, r2.zwzy
    let t615 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.x)) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t615.x);
    r2i.y = bitcast<i32>(t615.y);
    r2i.w = bitcast<i32>(t615.z);
    // 876: ge r0.z, r2.x, r2.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 877: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 878: mov r17.xy, r2.yxyy
    let t616 = r2i.yx;
    r17i.x = t616.x;
    r17i.y = t616.y;
    // 879: mov r17.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t617 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r17i.z = t617.x;
    r17i.w = t617.y;
    // 880: add r24.xy, r2.xyxx, -r17.xyxx
    let t618 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)));
    r24.x = t618.x;
    r24.y = t618.y;
    // 881: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t619 = vec2<f32>(1.0, -1.0);
    r24.z = t619.x;
    r24.w = t619.y;
    // 882: mad r17.xyzw, r0.z, r24.xyzw, r17.xyzw
    let t620 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r24.xyzw + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t620.x);
    r17i.y = bitcast<i32>(t620.y);
    r17i.z = bitcast<i32>(t620.z);
    r17i.w = bitcast<i32>(t620.w);
    // 883: ge r0.z, r2.w, r17.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r17i.x));
    // 884: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 885: mov r2.xyz, r17.xywx
    let t621 = r17i.xyw;
    r2i.x = t621.x;
    r2i.y = t621.y;
    r2i.z = t621.z;
    // 886: mov r17.xyw, r2.wywx
    let t622 = r2i.wyx;
    r17i.x = t622.x;
    r17i.y = t622.y;
    r17i.w = t622.z;
    // 887: add r17.xyzw, -r2.xyzw, r17.xyzw
    let t623 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
    r17i.x = bitcast<i32>(t623.x);
    r17i.y = bitcast<i32>(t623.y);
    r17i.z = bitcast<i32>(t623.z);
    r17i.w = bitcast<i32>(t623.w);
    // 888: mad r2.xyzw, r0.z, r17.xyzw, r2.xyzw
    let t624 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t624.x);
    r2i.y = bitcast<i32>(t624.y);
    r2i.z = bitcast<i32>(t624.z);
    r2i.w = bitcast<i32>(t624.w);
    // 889: min r0.z, r2.y, r2.w
    let t625 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t625);
    // 890: add r0.z, -r0.z, r2.x
    let t626 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t626);
    // 891: add r2.y, -r2.y, r2.w
    let t627 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t627);
    // 892: mad r2.w, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t628 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t628);
    // 893: div r2.y, r2.y, r2.w
    let t629 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t629);
    // 894: add r2.y, r2.y, r2.z
    let t630 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t630);
    // 895: add r2.z, r2.x, l(1.00000001e-10)
    let t631 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t631);
    // 896: div r0.z, r0.z, r2.z
    let t632 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.z);
    r0i.z = bitcast<i32>(t632);
    // 897: ge r2.z, r18.y, r18.z
    r2i.z = select(i32(0i), i32(-1i), r18.y >= r18.z);
    // 898: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 899: add r2.w, -r18.z, r18.y
    let t633 = (-r18.z) + r18.y;
    r2i.w = bitcast<i32>(t633);
    // 900: mad r2.z, r2.z, r2.w, r18.z
    let t634 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + r18.z;
    r2i.z = bitcast<i32>(t634);
    // 901: ge r2.w, r18.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), r18.x >= bitcast<f32>(r2i.z));
    // 902: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 903: add r5.w, -r2.z, r18.x
    let t635 = (-bitcast<f32>(r2i.z)) + r18.x;
    r5i.w = bitcast<i32>(t635);
    // 904: mad r2.z, r2.w, r5.w, r2.z
    let t636 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t636);
    // 905: min r2.x, r2.x, r2.z
    let t637 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t637);
    // 906: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t638 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t638.x);
    r2i.z = bitcast<i32>(t638.y);
    r2i.w = bitcast<i32>(t638.z);
    // 907: frc r2.yzw, r2.yyzw
    let t639 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t639.x);
    r2i.z = bitcast<i32>(t639.y);
    r2i.w = bitcast<i32>(t639.z);
    // 908: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t640 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t640.x);
    r2i.z = bitcast<i32>(t640.y);
    r2i.w = bitcast<i32>(t640.z);
    // 909: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t641 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t641.x);
    r2i.z = bitcast<i32>(t641.y);
    r2i.w = bitcast<i32>(t641.z);
    // 910: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t642 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t642.x);
    r2i.z = bitcast<i32>(t642.y);
    r2i.w = bitcast<i32>(t642.z);
    // 911: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t643 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t643.x);
    r2i.z = bitcast<i32>(t643.y);
    r2i.w = bitcast<i32>(t643.z);
    // 912: min r0.z, r5.z, l(1.00000000e+00)
    let t644 = min(r5.z, 1.0);
    r0i.z = bitcast<i32>(t644);
    // 913: mul r5.z, r16.w, l(5.00000000e-01)
    r5.z = bitcast<f32>(r16i.w) * 0.5;
    // 914: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 915: min r5.z, r5.z, l(5.00000000e-01)
    r5.z = min(r5.z, 0.5);
    // 916: mad_sat r5.w, r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t645 = saturate(bitcast<f32>(r13i.w) * -0.5 + 1.0);
    r5i.w = bitcast<i32>(t645);
    // 917: add r0.z, r0.z, -r5.w
    let t646 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t646);
    // 918: mad_sat r0.z, r5.z, r0.z, r5.w
    let t647 = saturate(r5.z * bitcast<f32>(r0i.z) + bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t647);
    // 919: mov_sat r16.w, r16.w
    let t648 = saturate(bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t648);
    // 920: mul r5.z, r15.x, r16.w
    r5.z = bitcast<f32>(r15i.x) * bitcast<f32>(r16i.w);
    // 921: max r0.z, r0.z, r5.z
    let t649 = max(bitcast<f32>(r0i.z), r5.z);
    r0i.z = bitcast<i32>(t649);
    // 922: mad r2.xyz, r2.x, r2.yzwy, -r19.yzwy
    let t650 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-r19.yzw);
    r2i.x = bitcast<i32>(t650.x);
    r2i.y = bitcast<i32>(t650.y);
    r2i.z = bitcast<i32>(t650.z);
    // 923: mad r2.xyz, r0.z, r2.xyzx, r19.yzwy
    let t651 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r19.yzw;
    r2i.x = bitcast<i32>(t651.x);
    r2i.y = bitcast<i32>(t651.y);
    r2i.z = bitcast<i32>(t651.z);
    // 924: mad r0.z, r14.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t652 = bitcast<f32>(r14i.w) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t652);
    // 925: add_sat r2.w, r11.w, l(2.00000003e-01)
    let t653 = saturate(bitcast<f32>(r11i.w) + 0.2);
    r2i.w = bitcast<i32>(t653);
    // 926: add r2.w, r0.z, r2.w
    let t654 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t654);
    // 927: mul r2.w, r2.w, l(-4.00000006e-01)
    let t655 = bitcast<f32>(r2i.w) * -0.4;
    r2i.w = bitcast<i32>(t655);
    // 928: add r0.z, r0.z, r0.z
    let t656 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t656);
    // 929: div r0.z, r2.w, r0.z
    let t657 = bitcast<f32>(r2i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t657);
    // 930: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t658 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t658);
    // 931: mul r0.z, r12.z, r0.z
    let t659 = r12.z * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t659);
    // 932: mul r0.z, r4.z, r0.z
    let t660 = bitcast<f32>(r4i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t660);
    // 933: mul r0.z, r10.w, r0.z
    let t661 = bitcast<f32>(r10i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t661);
    // 934: mul r0.z, r15.w, r0.z
    let t662 = bitcast<f32>(r15i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t662);
    // 935: mul r2.w, r3.w, r0.z
    let t663 = bitcast<f32>(r3i.w) * bitcast<f32>(r0i.z);
    r2i.w = bitcast<i32>(t663);
    // 936: mad r10.xzw, r13.xxyz, r21.z, r10.x
    let t664 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) * r21.zzz + r10.xxx;
    r10.x = t664.x;
    r10i.z = bitcast<i32>(t664.y);
    r10i.w = bitcast<i32>(t664.z);
    // 937: mad r8.xyz, r8.xyzx, r21.w, r10.y
    let t665 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) * r21.www + r10.yyy;
    r8i.x = bitcast<i32>(t665.x);
    r8.y = t665.y;
    r8i.z = bitcast<i32>(t665.z);
    // 938: mul r8.xyz, r8.xyzx, r10.xzwx
    let t666 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) * vec3<f32>(r10.x, bitcast<f32>(r10i.z), bitcast<f32>(r10i.w));
    r8i.x = bitcast<i32>(t666.x);
    r8.y = t666.y;
    r8i.z = bitcast<i32>(t666.z);
    // 939: mad r10.xyz, r16.xyzx, r4.y, r0.w
    let t667 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) * r4.yyy + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r10.x = t667.x;
    r10.y = t667.y;
    r10i.z = bitcast<i32>(t667.z);
    // 940: mul r8.xyz, r8.xyzx, r10.xyzx
    let t668 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) * vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z));
    r8i.x = bitcast<i32>(t668.x);
    r8.y = t668.y;
    r8i.z = bitcast<i32>(t668.z);
    // 941: mul r8.xyz, r22.xyzx, r8.xyzx
    let t669 = r22.xyz * vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t669.x);
    r8.y = t669.y;
    r8i.z = bitcast<i32>(t669.z);
    // 942: mad r2.xyz, r8.xyzx, r2.xyzx, r23.xyzx
    let t670 = vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r23.xyz;
    r2i.x = bitcast<i32>(t670.x);
    r2i.y = bitcast<i32>(t670.y);
    r2i.z = bitcast<i32>(t670.z);
    // 943: lt r0.w, l(5.00000000e-01), r2.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r2i.w));
    // 944: mad r0.z, r0.z, r3.w, l(-5.00000000e-01)
    let t671 = bitcast<f32>(r0i.z) * bitcast<f32>(r3i.w) + -0.5;
    r0i.z = bitcast<i32>(t671);
    // 945: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t672 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t672);
    // 946: add r8.xyz, -r20.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t673 = (-r20.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t673.x);
    r8.y = t673.y;
    r8i.z = bitcast<i32>(t673.z);
    // 947: mad r8.xyz, -r0.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t674 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t674.x);
    r8.y = t674.y;
    r8i.z = bitcast<i32>(t674.z);
    // 948: add r0.z, r2.w, r2.w
    let t675 = bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t675);
    // 949: mul r10.xyz, r20.xyzx, r0.z
    let t676 = r20.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r10.x = t676.x;
    r10.y = t676.y;
    r10i.z = bitcast<i32>(t676.z);
    // 950: movc_sat r8.xyz, r0.w, r8.xyzx, r10.xyzx
    let t677 = saturate(select(vec3<f32>(r10.x, r10.y, bitcast<f32>(r10i.z)), vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)), (r0i.www != vec3<i32>(0i))));
    r8i.x = bitcast<i32>(t677.x);
    r8.y = t677.y;
    r8i.z = bitcast<i32>(t677.z);
    // 951: mad r2.xyz, r11.xyzx, r2.xyzx, r8.xyzx
    let t678 = r11.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z));
    r2i.x = bitcast<i32>(t678.x);
    r2i.y = bitcast<i32>(t678.y);
    r2i.z = bitcast<i32>(t678.z);
    // 952: add r2.xyz, r2.xyzx, r14.xyzx
    let t679 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r2i.x = bitcast<i32>(t679.x);
    r2i.y = bitcast<i32>(t679.y);
    r2i.z = bitcast<i32>(t679.z);
    // 953: min r0.z, r9.w, l(1.00000000e+00)
    let t680 = min(bitcast<f32>(r9i.w), 1.0);
    r0i.z = bitcast<i32>(t680);
    // 954: max r0.z, r0.z, l(9.80000019e-01)
    let t681 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t681);
    // 955: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t682 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2i.x = bitcast<i32>(t682.x);
    r2i.y = bitcast<i32>(t682.y);
    r2i.z = bitcast<i32>(t682.z);
    // 956: min r2.xyz, r0.z, r2.xyzx
    let t683 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t683.x);
    r2i.y = bitcast<i32>(t683.y);
    r2i.z = bitcast<i32>(t683.z);
    // 957: mad r3.xyz, r7.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t684 = r7.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t684.x;
    r3.y = t684.y;
    r3.z = t684.z;
    // 958: dp3 r0.z, r3.xyzx, r3.xyzx
    let t685 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t685);
    // 959: max r0.z, r0.z, l(1.17549435e-38)
    let t686 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t686);
    // 960: rsq r0.z, r0.z
    let t687 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t687);
    // 961: mul r3.xyz, r0.z, r3.xyzx
    let t688 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t688.x;
    r3.y = t688.y;
    r3.z = t688.z;
    // 962: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t689 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t689);
    // 963: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t690 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t690);
    // 964: add r3.xyz, r0.w, -cb0[7].xyzx
    let t691 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t691.x;
    r3.y = t691.y;
    r3.z = t691.z;
    // 965: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t692 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t692.x;
    r3.y = t692.y;
    r3.z = t692.z;
    // 966: mad r7.xyz, r9.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t693 = vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r7.x = t693.x;
    r7.y = t693.y;
    r7.z = t693.z;
    // 967: dp3 r0.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t694 = dot(r7.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t694);
    // 968: add r8.xyz, -r7.xyzx, r0.w
    let t695 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r8i.x = bitcast<i32>(t695.x);
    r8.y = t695.y;
    r8i.z = bitcast<i32>(t695.z);
    // 969: add_sat r7.xyz, r7.xyzx, -r8.xyzx
    let t696 = saturate(r7.xyz + (-vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z))));
    r7.x = t696.x;
    r7.y = t696.y;
    r7.z = t696.z;
    // 970: dp3 r0.w, v9.xyzx, r1.xyzx
    let t697 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t697);
    // 971: mad r1.x, cb4[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t698 = m.ext[15].z * 0.8 + 0.2;
    r1i.x = bitcast<i32>(t698);
    // 972: add r8.xyz, -r2.xyzx, cb4[14].xyzx
    let t699 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[14].xyz;
    r8i.x = bitcast<i32>(t699.x);
    r8.y = t699.y;
    r8i.z = bitcast<i32>(t699.z);
    // 973: mad r1.xyz, r1.x, r8.xyzx, r2.xyzx
    let t700 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r8i.x), r8.y, bitcast<f32>(r8i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t700.x);
    r1i.y = bitcast<i32>(t700.y);
    r1i.z = bitcast<i32>(t700.z);
    // 974: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t701 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t701.x);
    r1i.y = bitcast<i32>(t701.y);
    r1i.z = bitcast<i32>(t701.z);
    // 975: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t702 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1i.x = bitcast<i32>(t702.x);
    r1i.y = bitcast<i32>(t702.y);
    r1i.z = bitcast<i32>(t702.z);
    // 976: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t703 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t703);
    // 977: mul r0.z, r0.z, cb4[16].x
    let t704 = bitcast<f32>(r0i.z) * m.ext[16].x;
    r0i.z = bitcast<i32>(t704);
    // 978: mul r3.xyz, r3.xyzx, r0.z
    let t705 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3.x = t705.x;
    r3.y = t705.y;
    r3.z = t705.z;
    // 979: mul r3.xyz, r7.xyzx, r3.xyzx
    let t706 = r7.xyz * r3.xyz;
    r3.x = t706.x;
    r3.y = t706.y;
    r3.z = t706.z;
    // 980: max r0.z, r1.w, r0.w
    let t707 = max(bitcast<f32>(r1i.w), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t707);
    // 981: add r0.z, r0.z, l(5.00000000e-01)
    let t708 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t708);
    // 982: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t709 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t709);
    // 983: mul r0.z, r0.z, r8.w
    let t710 = bitcast<f32>(r0i.z) * bitcast<f32>(r8i.w);
    r0i.z = bitcast<i32>(t710);
    // 984: mad r2.xyz, r3.xyzx, r0.z, r2.xyzx
    let t711 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t711.x);
    r2i.y = bitcast<i32>(t711.y);
    r2i.z = bitcast<i32>(t711.z);
    // 985: add r3.xyz, -r1.xyzx, r2.xyzx
    let t712 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t712.x;
    r3.y = t712.y;
    r3.z = t712.z;
    // 986: mad r3.xyz, r12.w, r3.xyzx, r1.xyzx
    let t713 = r12.www * r3.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3.x = t713.x;
    r3.y = t713.y;
    r3.z = t713.z;
    // 987: add r0.z, -r4.w, l(1.00000000e+00)
    let t714 = (-r4.w) + 1.0;
    r0i.z = bitcast<i32>(t714);
    // 988: mul r0.z, r0.z, cb4[19].z
    let t715 = bitcast<f32>(r0i.z) * m.ext[19].z;
    r0i.z = bitcast<i32>(t715);
    // 989: mul r0.z, r0.z, cb4[19].w
    let t716 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t716);
    // 990: mul_sat r0.w, r0.z, l(4.00000000e+00)
    let t717 = saturate(bitcast<f32>(r0i.z) * 4.0);
    r0i.w = bitcast<i32>(t717);
    // 991: mul r0.w, r0.w, cb4[18].x
    let t718 = bitcast<f32>(r0i.w) * m.ext[18].x;
    r0i.w = bitcast<i32>(t718);
    // 992: add r3.xyz, -r2.xyzx, r3.xyzx
    let t719 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t719.x;
    r3.y = t719.y;
    r3.z = t719.z;
    // 993: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t720 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t720.x);
    r2i.y = bitcast<i32>(t720.y);
    r2i.z = bitcast<i32>(t720.z);
    // 994: mad r1.xyz, r4.x, r1.xyzx, -r2.xyzx
    let t721 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t721.x);
    r1i.y = bitcast<i32>(t721.y);
    r1i.z = bitcast<i32>(t721.z);
    // 995: mad r1.xyz, r4.x, r1.xyzx, r2.xyzx
    let t722 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t722.x);
    r1i.y = bitcast<i32>(t722.y);
    r1i.z = bitcast<i32>(t722.z);
    // 996: add r2.xyz, -r1.xyzx, r6.xyzx
    let t723 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r6.xyz;
    r2i.x = bitcast<i32>(t723.x);
    r2i.y = bitcast<i32>(t723.y);
    r2i.z = bitcast<i32>(t723.z);
    // 997: mad o0.xyz, cb4[15].x, r2.xyzx, r1.xyzx
    let t724 = m.ext[15].xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t724.x;
    o0.y = t724.y;
    o0.z = t724.z;
    // 998: mad r1.xyzw, v5.xyzw, cb4[8].xyxy, cb4[8].zwzw
    let t725 = v5.xyzw * m.ext[8].xyxy + m.ext[8].zwzw;
    r1i.x = bitcast<i32>(t725.x);
    r1i.y = bitcast<i32>(t725.y);
    r1i.z = bitcast<i32>(t725.z);
    r1i.w = bitcast<i32>(t725.w);
    // 999: add r1.zw, -r1.xxxy, r1.zzzw
    let t726 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.z = bitcast<i32>(t726.x);
    r1i.w = bitcast<i32>(t726.y);
    // 1000: mad r1.xy, cb4[17].x, r1.zwzz, r1.xyxx
    let t727 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t727.x);
    r1i.y = bitcast<i32>(t727.y);
    // 1001: sample_indexable(texture2d) r2.xyz, r1.xyxx, t12.xyzw, s13
    let t728 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r2i.x = bitcast<i32>(t728.x);
    r2i.y = bitcast<i32>(t728.y);
    r2i.z = bitcast<i32>(t728.z);
    // 1002: sample_indexable(texture2d) r1.xyz, r1.xyxx, t13.xyzw, s14
    let t729 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t729.x);
    r1i.y = bitcast<i32>(t729.y);
    r1i.z = bitcast<i32>(t729.z);
    // 1003: round_ne r1.w, cb4[15].w
    let t730 = round(m.ext[15].w);
    r1i.w = bitcast<i32>(t730);
    // 1004: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t731 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t731.x);
    r1i.y = bitcast<i32>(t731.y);
    r1i.z = bitcast<i32>(t731.z);
    // 1005: max r1.x, r1.x, r1.w
    let t732 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t732);
    // 1006: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t733 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t733);
    // 1007: round_ne r2.w, cb4[18].z
    let t734 = round(m.ext[18].z);
    r2i.w = bitcast<i32>(t734);
    // 1008: add r2.xyz, -r2.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t735 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t735.x);
    r2i.y = bitcast<i32>(t735.y);
    r2i.z = bitcast<i32>(t735.z);
    // 1009: max r2.x, r2.x, r2.w
    let t736 = max(bitcast<f32>(r2i.x), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t736);
    // 1010: add_sat r2.x, r2.x, l(-1.00000000e+00)
    let t737 = saturate(bitcast<f32>(r2i.x) + -1.0);
    r2i.x = bitcast<i32>(t737);
    // 1011: min r1.yz, r1.yyzy, r2.yyzy
    let t738 = min(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.y = bitcast<i32>(t738.x);
    r1i.z = bitcast<i32>(t738.y);
    // 1012: max r1.y, r1.y, r1.w
    let t739 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t739);
    // 1013: min r1.x, r1.x, r1.y
    let t740 = min(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t740);
    // 1014: max r1.y, r1.z, r2.w
    let t741 = max(bitcast<f32>(r1i.z), bitcast<f32>(r2i.w));
    r1i.y = bitcast<i32>(t741);
    // 1015: min r1.y, r2.x, r1.y
    let t742 = min(bitcast<f32>(r2i.x), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t742);
    // 1016: min r1.x, r1.y, r1.x
    let t743 = min(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t743);
    // 1017: round_ne r1.x, r1.x
    let t744 = round(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t744);
    // 1018: mul r1.yz, r0.xxyx, cb0[22].xxyx
    let t745 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.y = bitcast<i32>(t745.x);
    r1i.z = bitcast<i32>(t745.y);
    // 1019: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1020: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t746 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t746);
    // 1021: movc r0.x, r0.x, r0.y, r1.z
    r0i.x = select(r1i.z, r0i.y, (r0i.x != i32(0i)));
    // 1022: mul r0.y, r1.y, l(2.50000000e-01)
    let t747 = bitcast<f32>(r1i.y) * 0.25;
    r0i.y = bitcast<i32>(t747);
    // 1023: ge r1.y, r0.y, -r0.y
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1024: frc r0.y, |r0.y|
    let t748 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t748);
    // 1025: movc r0.y, r1.y, r0.y, -r0.y
    let t749 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.y != i32(0i)));
    r0i.y = bitcast<i32>(t749);
    // 1026: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t750 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t750.x);
    r0i.y = bitcast<i32>(t750.y);
    // 1027: ge r1.y, r0.x, -r0.x
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1028: frc r0.x, |r0.x|
    let t751 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t751);
    // 1029: movc r0.x, r1.y, r0.x, -r0.x
    let t752 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.y != i32(0i)));
    r0i.x = bitcast<i32>(t752);
    // 1030: mul r0.x, r0.x, l(4.00000000e+00)
    let t753 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t753);
    // 1031: ftoi r0.xy, r0.xyxx
    let t754 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t754.x;
    r0i.y = t754.y;
    // 1032: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 1033: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 1034: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t755 = 0.0625 * ac_cloth_t_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t755);
    // 1035: mul_sat r0.y, cb4[17].z, l(1.00001001e+00)
    let t756 = saturate(m.ext[17].z * 1.00001);
    r0i.y = bitcast<i32>(t756);
    // 1036: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1037: sample_l_indexable(texture2d) r1.y, r5.xyxx, t4.xwyz, s2, cb4[22].y
    let t757 = ac_sample_level(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t757);
    // 1038: sqrt r0.z, r0.z
    let t758 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t758);
    // 1039: add_sat r0.z, r0.z, cb4[17].w
    let t759 = saturate(bitcast<f32>(r0i.z) + m.ext[17].w);
    r0i.z = bitcast<i32>(t759);
    // 1040: mad r1.z, r12.x, l(-6.66666701e-02), l(1.00000000e+00)
    let t760 = bitcast<f32>(r12i.x) * -0.06666667 + 1.0;
    r1i.z = bitcast<i32>(t760);
    // 1041: max r1.z, r1.z, l(0.00000000e+00)
    let t761 = max(bitcast<f32>(r1i.z), 0.0);
    r1i.z = bitcast<i32>(t761);
    // 1042: mul r0.z, r0.z, r1.z
    let t762 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t762);
    // 1043: mul r2.x, r0.z, l(1.00000005e-03)
    let t763 = bitcast<f32>(r0i.z) * 0.001;
    r2i.x = bitcast<i32>(t763);
    // 1044: mov r2.y, l(0)
    r2i.y = 0i;
    // 1045: add r3.xyzw, r2.xyyx, r5.xyxy
    let t764 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + r5.xyxy;
    r3.x = t764.x;
    r3.y = t764.y;
    r3.z = t764.z;
    r3i.w = bitcast<i32>(t764.w);
    // 1046: sample_b_indexable(texture2d) r1.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t765 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.z = bitcast<i32>(t765);
    // 1047: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t766 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t766);
    // 1048: max r1.z, r1.w, r1.z
    let t767 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t767);
    // 1049: mad r3.xy, r0.z, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r5.xyxx
    let t768 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(0.001, 0.001) + r5.xy;
    r3.x = t768.x;
    r3.y = t768.y;
    // 1050: sample_b_indexable(texture2d) r1.w, r3.xyxx, t4.xyzw, s2, cb4[22].y
    let t769 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t769);
    // 1051: mov r2.zw, -r2.x
    let t770 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)));
    r2i.z = bitcast<i32>(t770.x);
    r2i.w = bitcast<i32>(t770.y);
    // 1052: add r3.xyzw, r2.xzwy, r5.xyxy
    let t771 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + r5.xyxy;
    r3.x = t771.x;
    r3.y = t771.y;
    r3.z = t771.z;
    r3i.w = bitcast<i32>(t771.w);
    // 1053: sample_b_indexable(texture2d) r2.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t772 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r2i.z = bitcast<i32>(t772);
    // 1054: max r1.w, r1.w, r2.z
    let t773 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t773);
    // 1055: max r1.z, r1.w, r1.z
    let t774 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t774);
    // 1056: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t775 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t775);
    // 1057: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r5.xyxy
    let t776 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r5.xyxy;
    r2i.x = bitcast<i32>(t776.x);
    r2i.y = bitcast<i32>(t776.y);
    r2i.z = bitcast<i32>(t776.z);
    r2i.w = bitcast<i32>(t776.w);
    // 1058: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s2, cb4[22].y
    let t777 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t777);
    // 1059: max r1.w, r1.w, r2.x
    let t778 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t778);
    // 1060: sample_b_indexable(texture2d) r2.x, r2.zwzz, t4.wxyz, s2, cb4[22].y
    let t779 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t779);
    // 1061: mad r2.yz, -r0.z, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), r5.xxyx
    let t780 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec2<f32>(0.001, 0.001) + r5.xy;
    r2i.y = bitcast<i32>(t780.x);
    r2i.z = bitcast<i32>(t780.y);
    // 1062: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s2, cb4[22].y
    let t781 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.y = bitcast<i32>(t781);
    // 1063: max r2.x, r2.y, r2.x
    let t782 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t782);
    // 1064: max r1.w, r1.w, r2.x
    let t783 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t783);
    // 1065: max r1.z, r1.w, r1.z
    let t784 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t784);
    // 1066: max r1.z, r1.y, r1.z
    let t785 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t785);
    // 1067: add r1.z, r1.z, l(-3.00000012e-01)
    let t786 = bitcast<f32>(r1i.z) + -0.3;
    r1i.z = bitcast<i32>(t786);
    // 1068: mul_sat r1.z, r1.z, l(2.50000000e+00)
    let t787 = saturate(bitcast<f32>(r1i.z) * 2.5);
    r1i.z = bitcast<i32>(t787);
    // 1069: add r0.z, r0.z, r0.z
    let t788 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t788);
    // 1070: min r0.z, r0.z, l(1.00000000e+00)
    let t789 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t789);
    // 1071: add r1.z, -r1.y, r1.z
    let t790 = (-bitcast<f32>(r1i.y)) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t790);
    // 1072: mad r0.z, r0.z, r1.z, r1.y
    let t791 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t791);
    // 1073: add r0.z, -r12.w, r0.z
    let t792 = (-r12.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t792);
    // 1074: mad r0.z, r0.w, r0.z, r12.w
    let t793 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + r12.w;
    r0i.z = bitcast<i32>(t793);
    // 1075: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t794 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t794);
    // 1076: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1077: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t795 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t795.x;
    r0i.y = t795.y;
    // 1078: add r0.x, -r0.z, r0.x
    let t796 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t796);
    // 1079: mad r0.x, cb4[16].y, r0.x, r0.z
    let t797 = m.ext[16].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t797);
    // 1080: min r0.x, r0.x, r0.z
    let t798 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t798);
    // 1081: mul r0.x, r0.x, cb4[18].y
    let t799 = bitcast<f32>(r0i.x) * m.ext[18].y;
    r0i.x = bitcast<i32>(t799);
    // 1082: min r0.x, r0.x, r0.y
    let t800 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t800);
    // 1083: max r0.y, cb4[16].z, l(1.09999999e-02)
    let t801 = max(m.ext[16].z, 0.011);
    r0i.y = bitcast<i32>(t801);
    // 1084: min r0.y, r0.y, l(1.00000000e+00)
    let t802 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t802);
    // 1085: add r0.z, r0.x, l(-8.99999961e-03)
    let t803 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t803);
    // 1086: round_pi r0.z, r0.z
    let t804 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t804);
    // 1087: min r0.x, r0.z, r0.x
    let t805 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t805);
    // 1088: mul r0.z, r0.x, r1.x
    let t806 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t806);
    // 1089: mad r0.x, r1.x, r0.x, -r0.y
    let t807 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.x) + (-bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t807);
    // 1090: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1091: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1092: mov o0.w, r0.z
    let t808 = bitcast<f32>(r0i.z);
    o0.w = t808;
    // 1093: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_cloth_t(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sn = m.ext[11];
    let x = ac_sample_level(vertex_tex, 12u, v.uv1 * sn.xy + sn.zw, vec4<f32>(0.0), 0.0).r * m.ext[20].x * -0.006;
    return v.pos + v.normal * min(max(x, -1.0), 0.0);
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sn = m.ext[11];
    let x = ac_sample_level(vertex_tex, 12u, v.uv1 * sn.xy + sn.zw, vec4<f32>(0.0), 0.0).r * m.ext[20].x * -0.006;
    var y = min(max(x, -1.0), 0.0);
    let lw = m.ext[19].w * m.ext[19].z;
    let sm = m.ext[13];
    let z = (1.0 - ac_sample_level(line_tex, 3u, v.uv0 * sm.xy + sm.zw, vec4<f32>(0.0), 0.0).b) * lw * 0.003 + 0.5;
    let k = (lw * -3.0 + 4.0) * -y;
    y = k * (y * 0.5 - z) + z;
    y = min(max(y * 2.0 - 1.0, -1.0), 1.0);
    return v.pos + v.normal * (y * reach + x);
}

// AC/cloth, the line pass, pixel program.
const ac_cloth_t_line_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_t_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
    let v1 = ac_clip(i);
    let v2 = vec4<f32>(i.world, 1.0);
    let v3 = AC_SHADOW_COORD;
    let v5 = vec4<f32>(i.uv0, ac_view_depth(i), 0.0);
    let v6 = vec4<f32>(i.tangent, 0.0);
    let v7 = vec4<f32>(i.normal, 0.0);
    let v8 = vec4<f32>(i.bitangent, 0.0);
    let v9 = vec4<f32>(object_position(i.world), 1.0);
    let v11 = vec4<f32>(i.uv1, 0.0, 0.0);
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
    // 67: mul r0.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    let t1 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    r0.x = t1.x;
    r0i.y = bitcast<i32>(t1.y);
    r0i.z = bitcast<i32>(t1.z);
    r0i.w = bitcast<i32>(t1.w);
    // 68: round_ni r1.xyzw, r0.xyzw
    let t2 = floor(vec4<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r1.x = t2.x;
    r1.y = t2.y;
    r1.z = t2.z;
    r1i.w = bitcast<i32>(t2.w);
    // 69: frc r0.xyzw, r0.xyzw
    let t3 = fract(vec4<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0.x = t3.x;
    r0i.y = bitcast<i32>(t3.y);
    r0i.z = bitcast<i32>(t3.z);
    r0i.w = bitcast<i32>(t3.w);
    // 70: add r2.xyzw, r1.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t4 = vec4<f32>(r1.z, bitcast<f32>(r1i.w), r1.z, bitcast<f32>(r1i.w)) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t4.x);
    r2i.y = bitcast<i32>(t4.y);
    r2i.z = bitcast<i32>(t4.z);
    r2.w = t4.w;
    // 71: dp2 r2.x, r2.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t5 = dot(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec2<f32>(12.9898, 78.233));
    r2i.x = bitcast<i32>(t5);
    // 72: dp2 r2.y, r2.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t6 = dot(vec2<f32>(bitcast<f32>(r2i.z), r2.w), vec2<f32>(12.9898, 78.233));
    r2i.y = bitcast<i32>(t6);
    // 73: sincos r2.xy, null, r2.xyxx
    let sc73_sin = sin(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    let t7 = sc73_sin;
    r2i.x = bitcast<i32>(t7.x);
    r2i.y = bitcast<i32>(t7.y);
    // 74: mul r2.xy, r2.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
    let t8 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(43758.547, 43758.547);
    r2i.x = bitcast<i32>(t8.x);
    r2i.y = bitcast<i32>(t8.y);
    // 75: frc r2.xy, r2.xyxx
    let t9 = fract(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    r2i.x = bitcast<i32>(t9.x);
    r2i.y = bitcast<i32>(t9.y);
    // 76: mul r3.xyzw, r0.xyzw, r0.xyzw
    let t10 = vec4<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec4<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r3.x = t10.x;
    r3.y = t10.y;
    r3.z = t10.z;
    r3i.w = bitcast<i32>(t10.w);
    // 77: mad r0.xyzw, -r0.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t11 = (-vec4<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    r0.x = t11.x;
    r0i.y = bitcast<i32>(t11.y);
    r0i.z = bitcast<i32>(t11.z);
    r0i.w = bitcast<i32>(t11.w);
    // 78: mul r4.xyzw, r0.xyzw, r3.xyzw
    let t12 = vec4<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec4<f32>(r3.x, r3.y, r3.z, bitcast<f32>(r3i.w));
    r4i.x = bitcast<i32>(t12.x);
    r4i.y = bitcast<i32>(t12.y);
    r4i.z = bitcast<i32>(t12.z);
    r4i.w = bitcast<i32>(t12.w);
    // 79: mad r0.xyzw, -r3.xyzw, r0.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t13 = (-vec4<f32>(r3.x, r3.y, r3.z, bitcast<f32>(r3i.w))) * vec4<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    r0.x = t13.x;
    r0i.y = bitcast<i32>(t13.y);
    r0i.z = bitcast<i32>(t13.z);
    r0i.w = bitcast<i32>(t13.w);
    // 80: mul r2.y, r2.y, r4.z
    let t14 = bitcast<f32>(r2i.y) * bitcast<f32>(r4i.z);
    r2i.y = bitcast<i32>(t14);
    // 81: mad r2.x, r0.z, r2.x, r2.y
    let t15 = bitcast<f32>(r0i.z) * bitcast<f32>(r2i.x) + bitcast<f32>(r2i.y);
    r2i.x = bitcast<i32>(t15);
    // 82: mul r2.x, r2.x, r4.w
    let t16 = bitcast<f32>(r2i.x) * bitcast<f32>(r4i.w);
    r2i.x = bitcast<i32>(t16);
    // 83: dp2 r2.y, r1.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t17 = dot(vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec2<f32>(12.9898, 78.233));
    r2i.y = bitcast<i32>(t17);
    // 84: sincos r2.y, null, r2.y
    let sc84_sin = sin(bitcast<f32>(r2i.y));
    let t18 = sc84_sin;
    r2i.y = bitcast<i32>(t18);
    // 85: mul r2.y, r2.y, l(4.37585469e+04)
    let t19 = bitcast<f32>(r2i.y) * 43758.547;
    r2i.y = bitcast<i32>(t19);
    // 86: frc r2.y, r2.y
    let t20 = fract(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t20);
    // 87: add r3.xyzw, r1.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t21 = vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    r3.x = t21.x;
    r3.y = t21.y;
    r3.z = t21.z;
    r3i.w = bitcast<i32>(t21.w);
    // 88: dp2 r1.z, r3.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r1.z = dot(vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec2<f32>(12.9898, 78.233));
    // 89: dp2 r1.w, r3.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t22 = dot(r3.xy, vec2<f32>(12.9898, 78.233));
    r1i.w = bitcast<i32>(t22);
    // 90: sincos r1.zw, null, r1.zzzw
    let sc90_sin = sin(vec2<f32>(r1.z, bitcast<f32>(r1i.w)));
    let t23 = sc90_sin;
    r1.z = t23.x;
    r1i.w = bitcast<i32>(t23.y);
    // 91: mul r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
    let t24 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(43758.547, 43758.547);
    r1.z = t24.x;
    r1i.w = bitcast<i32>(t24.y);
    // 92: frc r1.zw, r1.zzzw
    let t25 = fract(vec2<f32>(r1.z, bitcast<f32>(r1i.w)));
    r1.z = t25.x;
    r1i.w = bitcast<i32>(t25.y);
    // 93: mul r1.zw, r1.zzzw, r4.zzzx
    let t26 = vec2<f32>(r1.z, bitcast<f32>(r1i.w)) * vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.x));
    r1.z = t26.x;
    r1i.w = bitcast<i32>(t26.y);
    // 94: mad r0.z, r0.z, r2.y, r1.z
    let t27 = bitcast<f32>(r0i.z) * bitcast<f32>(r2i.y) + r1.z;
    r0i.z = bitcast<i32>(t27);
    // 95: mad r0.z, r0.w, r0.z, r2.x
    let t28 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t28);
    // 96: dp2 r0.w, r1.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t29 = dot(r1.xy, vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t29);
    // 97: add r2.xyzw, r1.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t30 = r1.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r2i.x = bitcast<i32>(t30.x);
    r2i.y = bitcast<i32>(t30.y);
    r2i.z = bitcast<i32>(t30.z);
    r2.w = t30.w;
    // 98: sincos r0.w, null, r0.w
    let sc98_sin = sin(bitcast<f32>(r0i.w));
    let t31 = sc98_sin;
    r0i.w = bitcast<i32>(t31);
    // 99: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.50000000e-01, 4.37585469e+04)
    let t32 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.25, 43758.547);
    r0i.z = bitcast<i32>(t32.x);
    r0i.w = bitcast<i32>(t32.y);
    // 100: frc r0.w, r0.w
    let t33 = fract(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t33);
    // 101: dp2 r1.x, r2.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r1.x = dot(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec2<f32>(12.9898, 78.233));
    // 102: dp2 r1.y, r2.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r1.y = dot(vec2<f32>(bitcast<f32>(r2i.z), r2.w), vec2<f32>(12.9898, 78.233));
    // 103: sincos r1.xy, null, r1.xyxx
    let sc103_sin = sin(r1.xy);
    let t34 = sc103_sin;
    r1.x = t34.x;
    r1.y = t34.y;
    // 104: mul r1.xy, r1.xyxx, l(4.37585469e+04, 4.37585469e+04, 0.00000000e+00, 0.00000000e+00)
    let t35 = r1.xy * vec2<f32>(43758.547, 43758.547);
    r1.x = t35.x;
    r1.y = t35.y;
    // 105: frc r1.xy, r1.xyxx
    let t36 = fract(r1.xy);
    r1.x = t36.x;
    r1.y = t36.y;
    // 106: mad r1.y, r0.x, r1.y, r1.w
    r1.y = r0.x * r1.y + bitcast<f32>(r1i.w);
    // 107: mul r1.xy, r1.xyxx, r4.xyxx
    let t37 = r1.xy * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r1.x = t37.x;
    r1.y = t37.y;
    // 108: mad r0.x, r0.x, r0.w, r1.x
    r0.x = r0.x * bitcast<f32>(r0i.w) + r1.x;
    // 109: mad r0.x, r0.y, r0.x, r1.y
    r0.x = bitcast<f32>(r0i.y) * r0.x + r1.y;
    // 110: mad r0.x, r0.x, l(1.25000000e-01), r0.z
    r0.x = r0.x * 0.125 + bitcast<f32>(r0i.z);
    // 111: mul r0.yz, v5.xxyx, l(0.00000000e+00, 3.20000000e+01, 3.20000000e+01, 0.00000000e+00)
    let t38 = v5.xy * vec2<f32>(32.0, 32.0);
    r0i.y = bitcast<i32>(t38.x);
    r0i.z = bitcast<i32>(t38.y);
    // 112: round_ni r1.xy, r0.yzyy
    let t39 = floor(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r1.x = t39.x;
    r1.y = t39.y;
    // 113: add r1.zw, r1.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t40 = r1.xy + vec2<f32>(1.0, 1.0);
    r1.z = t40.x;
    r1i.w = bitcast<i32>(t40.y);
    // 114: dp2 r0.w, r1.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t41 = dot(vec2<f32>(r1.z, bitcast<f32>(r1i.w)), vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t41);
    // 115: sincos r0.w, null, r0.w
    let sc115_sin = sin(bitcast<f32>(r0i.w));
    let t42 = sc115_sin;
    r0i.w = bitcast<i32>(t42);
    // 116: mul r0.w, r0.w, l(4.37585469e+04)
    let t43 = bitcast<f32>(r0i.w) * 43758.547;
    r0i.w = bitcast<i32>(t43);
    // 117: frc r0.yzw, r0.yyzw
    let t44 = fract(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.y = bitcast<i32>(t44.x);
    r0i.z = bitcast<i32>(t44.y);
    r0i.w = bitcast<i32>(t44.z);
    // 118: mul r1.zw, r0.yyyz, r0.yyyz
    let t45 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1.z = t45.x;
    r1i.w = bitcast<i32>(t45.y);
    // 119: mad r0.yz, -r0.yyzy, l(0.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 3.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t46 = (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r0i.y = bitcast<i32>(t46.x);
    r0i.z = bitcast<i32>(t46.y);
    // 120: mul r2.xy, r0.yzyy, r1.zwzz
    let t47 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(r1.z, bitcast<f32>(r1i.w));
    r2i.x = bitcast<i32>(t47.x);
    r2i.y = bitcast<i32>(t47.y);
    // 121: mad r0.yz, -r1.zzwz, r0.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t48 = (-vec2<f32>(r1.z, bitcast<f32>(r1i.w))) * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(1.0, 1.0);
    r0i.y = bitcast<i32>(t48.x);
    r0i.z = bitcast<i32>(t48.y);
    // 122: mul r0.w, r0.w, r2.x
    let t49 = bitcast<f32>(r0i.w) * bitcast<f32>(r2i.x);
    r0i.w = bitcast<i32>(t49);
    // 123: add r3.xyzw, r1.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t50 = r1.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r3.x = t50.x;
    r3.y = t50.y;
    r3.z = t50.z;
    r3i.w = bitcast<i32>(t50.w);
    // 124: dp2 r1.x, r1.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r1.x = dot(r1.xy, vec2<f32>(12.9898, 78.233));
    // 125: sincos r1.x, null, r1.x
    let sc125_sin = sin(r1.x);
    r1.x = sc125_sin;
    // 126: mul r1.x, r1.x, l(4.37585469e+04)
    r1.x = r1.x * 43758.547;
    // 127: dp2 r1.y, r3.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r1.y = dot(vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec2<f32>(12.9898, 78.233));
    // 128: dp2 r1.z, r3.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r1.z = dot(r3.xy, vec2<f32>(12.9898, 78.233));
    // 129: sincos r1.yz, null, r1.yyzy
    let sc129_sin = sin(r1.yz);
    let t51 = sc129_sin;
    r1.y = t51.x;
    r1.z = t51.y;
    // 130: mul r1.yz, r1.yyzy, l(0.00000000e+00, 4.37585469e+04, 4.37585469e+04, 0.00000000e+00)
    let t52 = r1.yz * vec2<f32>(43758.547, 43758.547);
    r1.y = t52.x;
    r1.z = t52.y;
    // 131: frc r1.xyz, r1.xyzx
    let t53 = fract(r1.xyz);
    r1.x = t53.x;
    r1.y = t53.y;
    r1.z = t53.z;
    // 132: mul r1.z, r1.z, r2.x
    r1.z = r1.z * bitcast<f32>(r2i.x);
    // 133: mad r1.x, r0.y, r1.x, r1.z
    r1.x = bitcast<f32>(r0i.y) * r1.x + r1.z;
    // 134: mad r0.y, r0.y, r1.y, r0.w
    let t54 = bitcast<f32>(r0i.y) * r1.y + bitcast<f32>(r0i.w);
    r0i.y = bitcast<i32>(t54);
    // 135: mul r0.y, r0.y, r2.y
    let t55 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.y);
    r0i.y = bitcast<i32>(t55);
    // 136: mad r0.y, r0.z, r1.x, r0.y
    let t56 = bitcast<f32>(r0i.z) * r1.x + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t56);
    // 137: mad r0.x, r0.y, l(5.00000000e-01), r0.x
    r0.x = bitcast<f32>(r0i.y) * 0.5 + r0.x;
    // 138: mul r0.x, r0.x, l(7.50000000e-01)
    r0.x = r0.x * 0.75;
    // 139: mad r0.yz, v5.xxyx, cb3[9].xxyx, cb3[9].zzwz
    let t57 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r0i.y = bitcast<i32>(t57.x);
    r0i.z = bitcast<i32>(t57.y);
    // 140: sample_indexable(texture2d) r0.yzw, r0.yzyy, t2.wxyz, s5
    let t58 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t58.x);
    r0i.z = bitcast<i32>(t58.y);
    r0i.w = bitcast<i32>(t58.z);
    // 141: max r1.xyz, r0.wwzw, r0.zyyz
    let t59 = max(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)));
    r1.x = t59.x;
    r1.y = t59.y;
    r1.z = t59.z;
    // 142: add_sat r1.xyz, r0.yzwy, -r1.xyzx
    let t60 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + (-r1.xyz));
    r1.x = t60.x;
    r1.y = t60.y;
    r1.z = t60.z;
    // 143: min r0.yz, r0.zzwz, r0.yyzy
    let t61 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.y = bitcast<i32>(t61.x);
    r0i.z = bitcast<i32>(t61.y);
    // 144: add r0.yz, r0.yyzy, l(0.00000000e+00, -1.00000001e-01, -1.00000001e-01, 0.00000000e+00)
    let t62 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(-0.1, -0.1);
    r0i.y = bitcast<i32>(t62.x);
    r0i.z = bitcast<i32>(t62.y);
    // 145: mul_sat r0.yz, r0.yyzy, l(0.00000000e+00, 1.11111116e+00, 1.11111116e+00, 0.00000000e+00)
    let t63 = saturate(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(1.1111112, 1.1111112));
    r0i.y = bitcast<i32>(t63.x);
    r0i.z = bitcast<i32>(t63.y);
    // 146: add_sat r2.xy, cb3[20].zwzz, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t64 = saturate(m.ext[20].zw + vec2<f32>(-1.0, -1.0));
    r2i.x = bitcast<i32>(t64.x);
    r2i.y = bitcast<i32>(t64.y);
    // 147: mad r3.xy, cb3[12].zwzz, v5.xyxx, cb3[12].xyxx
    let t65 = m.ext[12].zw * v5.xy + m.ext[12].xy;
    r3.x = t65.x;
    r3.y = t65.y;
    // 148: sample_indexable(texture2d) r2.zw, r3.xyxx, t1.zwxy, s4
    let t66 = ac_sample(liquid_tex, 13u, r3.xy, vec4<f32>(0.0)).xy;
    r2i.z = bitcast<i32>(t66.x);
    r2.w = t66.y;
    // 149: add r4.xy, r2.wzww, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t67 = vec2<f32>(r2.w, bitcast<f32>(r2i.z)) + vec2<f32>(-0.1, -0.1);
    r4i.x = bitcast<i32>(t67.x);
    r4i.y = bitcast<i32>(t67.y);
    // 150: add_sat r4.xy, r4.xyxx, r4.xyxx
    let t68 = saturate(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)));
    r4i.x = bitcast<i32>(t68.x);
    r4i.y = bitcast<i32>(t68.y);
    // 151: mad r4.zw, r4.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t69 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r4i.z = bitcast<i32>(t69.x);
    r4i.w = bitcast<i32>(t69.y);
    // 152: mul r4.xy, r4.xyxx, r4.xyxx
    let t70 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t70.x);
    r4i.y = bitcast<i32>(t70.y);
    // 153: mul r4.xy, r4.xyxx, r4.zwzz
    let t71 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.w));
    r4i.x = bitcast<i32>(t71.x);
    r4i.y = bitcast<i32>(t71.y);
    // 154: mul r2.xy, r2.xyxx, r4.x
    let t72 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r2i.x = bitcast<i32>(t72.x);
    r2i.y = bitcast<i32>(t72.y);
    // 155: mul r4.zw, r4.y, cb3[20].zzzw
    let t73 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) * m.ext[20].zw;
    r4i.z = bitcast<i32>(t73.x);
    r4i.w = bitcast<i32>(t73.y);
    // 156: max r2.xy, r2.xyxx, r4.zwzz
    let t74 = max(vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)));
    r2i.x = bitcast<i32>(t74.x);
    r2i.y = bitcast<i32>(t74.y);
    // 157: min r1.xy, r1.xyxx, r2.xyxx
    let t75 = min(r1.xy, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)));
    r1.x = t75.x;
    r1.y = t75.y;
    // 158: add r0.w, r1.y, r1.x
    let t76 = r1.y + r1.x;
    r0i.w = bitcast<i32>(t76);
    // 159: add_sat r1.xyw, cb3[21].xyxz, l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, -1.00000000e+00)
    let t77 = saturate(m.ext[21].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r1.x = t77.x;
    r1.y = t77.y;
    r1i.w = bitcast<i32>(t77.z);
    // 160: mul r1.xyw, r1.xyxw, r4.x
    let t78 = vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r1.x = t78.x;
    r1.y = t78.y;
    r1i.w = bitcast<i32>(t78.z);
    // 161: mul r2.xyz, r4.y, cb3[21].xyzx
    let t79 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) * m.ext[21].xyz;
    r2i.x = bitcast<i32>(t79.x);
    r2i.y = bitcast<i32>(t79.y);
    r2i.z = bitcast<i32>(t79.z);
    // 162: max r1.xyw, r1.xyxw, r2.xyxz
    let t80 = max(vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1.x = t80.x;
    r1.y = t80.y;
    r1i.w = bitcast<i32>(t80.z);
    // 163: min r1.x, r1.z, r1.x
    r1.x = min(r1.z, r1.x);
    // 164: min r0.yz, r0.yyzy, r1.yywy
    let t81 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec2<f32>(r1.y, bitcast<f32>(r1i.w)));
    r0i.y = bitcast<i32>(t81.x);
    r0i.z = bitcast<i32>(t81.y);
    // 165: add r0.w, r0.w, r1.x
    let t82 = bitcast<f32>(r0i.w) + r1.x;
    r0i.w = bitcast<i32>(t82);
    // 166: add r0.y, r0.y, r0.w
    let t83 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.w);
    r0i.y = bitcast<i32>(t83);
    // 167: add r0.y, r0.z, r0.y
    let t84 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t84);
    // 168: min r0.y, r0.y, l(1.00000000e+00)
    let t85 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t85);
    // 169: mad r0.z, r0.y, l(2.00000000e+00), l(-3.00000012e-01)
    let t86 = bitcast<f32>(r0i.y) * 2.0 + -0.3;
    r0i.z = bitcast<i32>(t86);
    // 170: add r0.y, r0.y, l(-1.00000001e-01)
    let t87 = bitcast<f32>(r0i.y) + -0.1;
    r0i.y = bitcast<i32>(t87);
    // 171: mul_sat r0.y, r0.y, l(1.17647064e+00)
    let t88 = saturate(bitcast<f32>(r0i.y) * 1.1764706);
    r0i.y = bitcast<i32>(t88);
    // 172: add r3.zw, r3.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t89 = r3.xy + vec2<f32>(0.0125, 0.0125);
    r3.z = t89.x;
    r3i.w = bitcast<i32>(t89.y);
    // 173: sample_indexable(texture2d) r0.w, r3.zyzz, t1.xzwy, s4
    let t90 = ac_sample(liquid_tex, 13u, r3.zy, vec4<f32>(0.0)).y;
    r0i.w = bitcast<i32>(t90);
    // 174: sample_indexable(texture2d) r1.x, r3.xwxx, t1.yxzw, s4
    r1.x = ac_sample(liquid_tex, 13u, vec2<f32>(r3.x, bitcast<f32>(r3i.w)), vec4<f32>(0.0)).y;
    // 175: add r1.x, -r2.w, r1.x
    r1.x = (-r2.w) + r1.x;
    // 176: add r0.w, -r2.w, r0.w
    let t91 = (-r2.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t91);
    // 177: mul r2.x, r0.z, r0.w
    let t92 = bitcast<f32>(r0i.z) * bitcast<f32>(r0i.w);
    r2i.x = bitcast<i32>(t92);
    // 178: mul r2.y, r0.z, r1.x
    let t93 = bitcast<f32>(r0i.z) * r1.x;
    r2i.y = bitcast<i32>(t93);
    // 179: mov r2.z, l(0)
    r2i.z = 0i;
    // 180: add r1.xyz, -r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t94 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(0.0, 0.0, 1.0);
    r1.x = t94.x;
    r1.y = t94.y;
    r1.z = t94.z;
    // 181: dp3 r0.z, r1.xyzx, r1.xyzx
    let t95 = dot(r1.xyz, r1.xyz);
    r0i.z = bitcast<i32>(t95);
    // 182: rsq r0.z, r0.z
    let t96 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t96);
    // 183: mad r1.xyz, r1.xyzx, r0.z, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t97 = r1.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(-0.0, -0.0, -1.0);
    r1.x = t97.x;
    r1.y = t97.y;
    r1.z = t97.z;
    // 184: mad r0.z, r0.y, l(-2.00000000e+00), l(3.00000000e+00)
    let t98 = bitcast<f32>(r0i.y) * -2.0 + 3.0;
    r0i.z = bitcast<i32>(t98);
    // 185: mul r0.y, r0.y, r0.y
    let t99 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t99);
    // 186: mul r0.y, r0.y, r0.z
    let t100 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.z);
    r0i.y = bitcast<i32>(t100);
    // 187: min r0.y, r0.y, l(1.00000000e+00)
    let t101 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t101);
    // 188: mad r1.xyz, r0.y, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t102 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r1.xyz + vec3<f32>(0.0, 0.0, 1.0);
    r1.x = t102.x;
    r1.y = t102.y;
    r1.z = t102.z;
    // 189: dp3 r0.z, r1.xyzx, r1.xyzx
    let t103 = dot(r1.xyz, r1.xyz);
    r0i.z = bitcast<i32>(t103);
    // 190: rsq r0.z, r0.z
    let t104 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t104);
    // 191: mul r1.xyz, r0.z, r1.xyzx
    let t105 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r1.xyz;
    r1.x = t105.x;
    r1.y = t105.y;
    r1.z = t105.z;
    // 192: mov r2.x, v6.x
    r2i.x = bitcast<i32>(v6.x);
    // 193: mov r2.y, v8.x
    r2i.y = bitcast<i32>(v8.x);
    // 194: mov r2.z, v7.x
    r2i.z = bitcast<i32>(v7.x);
    // 195: dp3 r3.x, r2.xyzx, r1.xyzx
    r3.x = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), r1.xyz);
    // 196: mov r4.x, v6.y
    r4i.x = bitcast<i32>(v6.y);
    // 197: mov r4.y, v8.y
    r4i.y = bitcast<i32>(v8.y);
    // 198: mov r4.z, v7.y
    r4i.z = bitcast<i32>(v7.y);
    // 199: dp3 r3.y, r4.xyzx, r1.xyzx
    r3.y = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), r1.xyz);
    // 200: mov r5.x, v6.z
    r5i.x = bitcast<i32>(v6.z);
    // 201: mov r5.y, v8.z
    r5i.y = bitcast<i32>(v8.z);
    // 202: mov r5.z, v7.z
    r5i.z = bitcast<i32>(v7.z);
    // 203: dp3 r3.z, r5.xyzx, r1.xyzx
    r3.z = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r1.xyz);
    // 204: add r6.xyz, -v2.xyzx, cb0[20].xyzx
    let t106 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r6.x = t106.x;
    r6.y = t106.y;
    r6.z = t106.z;
    // 205: dp3 r0.z, r6.xyzx, r6.xyzx
    let t107 = dot(r6.xyz, r6.xyz);
    r0i.z = bitcast<i32>(t107);
    // 206: rsq r0.z, r0.z
    let t108 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t108);
    // 207: mul r6.xyz, r0.z, r6.xyzx
    let t109 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r6.xyz;
    r6.x = t109.x;
    r6.y = t109.y;
    r6.z = t109.z;
    // 208: eq r0.z, cb0[24].w, l(0.00000000e+00)
    r0i.z = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 209: movc r7.x, r0.z, r6.x, cb0[64].z
    r7.x = select(ac_view_col(0).z, r6.x, (r0i.z != i32(0i)));
    // 210: movc r7.y, r0.z, r6.y, cb0[65].z
    r7.y = select(ac_view_col(1).z, r6.y, (r0i.z != i32(0i)));
    // 211: movc r7.z, r0.z, r6.z, cb0[66].z
    r7.z = select(ac_view_col(2).z, r6.z, (r0i.z != i32(0i)));
    // 212: dp3 r0.z, r3.xyzx, r7.xyzx
    let t110 = dot(r3.xyz, r7.xyz);
    r0i.z = bitcast<i32>(t110);
    // 213: add r0.z, -r0.z, l(1.00000000e+00)
    let t111 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t111);
    // 214: max r0.w, r0.z, l(9.99999975e-05)
    let t112 = max(bitcast<f32>(r0i.z), 0.0001);
    r0i.w = bitcast<i32>(t112);
    // 215: mul_sat r0.z, r0.z, l(2.40000000e+01)
    let t113 = saturate(bitcast<f32>(r0i.z) * 24.0);
    r0i.z = bitcast<i32>(t113);
    // 216: add r0.z, -r0.z, l(1.00000000e+00)
    let t114 = (-bitcast<f32>(r0i.z)) + 1.0;
    r0i.z = bitcast<i32>(t114);
    // 217: mul r1.w, r0.w, r0.w
    let t115 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t115);
    // 218: mul r0.w, r0.w, r1.w
    let t116 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t116);
    // 219: mad r0.w, r0.w, l(1.20000000e+01), l(3.00000012e-01)
    let t117 = bitcast<f32>(r0i.w) * 12.0 + 0.3;
    r0i.w = bitcast<i32>(t117);
    // 220: min r0.w, r0.w, l(1.00000000e+00)
    let t118 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t118);
    // 221: max r0.x, r0.x, r0.w
    r0.x = max(r0.x, bitcast<f32>(r0i.w));
    // 222: mad r3.xyz, r0.y, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t119 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r3.x = t119.x;
    r3.y = t119.y;
    r3.z = t119.z;
    // 223: mov_sat r0.w, cb3[20].y
    let t120 = saturate(m.ext[20].y);
    r0i.w = bitcast<i32>(t120);
    // 224: mad r6.xy, v5.xyxx, cb3[13].xyxx, cb3[13].zwzz
    let t121 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r6.x = t121.x;
    r6.y = t121.y;
    // 225: sample_indexable(texture2d) r8.xyz, r6.xyxx, t0.xywz, s3
    let t122 = ac_sample(alpha_mask_tex, 4u, r6.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r8.x = t122.x;
    r8i.y = bitcast<i32>(t122.y);
    r8.z = t122.z;
    // 226: mul r8.x, r8.x, r8.z
    r8.x = r8.x * r8.z;
    // 227: mad r6.zw, r8.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t123 = vec2<f32>(r8.x, bitcast<f32>(r8i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r6.z = t123.x;
    r6.w = t123.y;
    // 228: dp2 r1.w, r6.zwzz, r6.zwzz
    let t124 = dot(r6.zw, r6.zw);
    r1i.w = bitcast<i32>(t124);
    // 229: mul r6.zw, r6.zzzw, cb3[20].y
    let t125 = r6.zw * m.ext[20].yy;
    r6.z = t125.x;
    r6.w = t125.y;
    // 230: min r1.w, r1.w, l(1.00000000e+00)
    let t126 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t126);
    // 231: add r1.w, -r1.w, l(1.00000000e+00)
    let t127 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t127);
    // 232: sqrt r1.w, r1.w
    let t128 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t128);
    // 233: max r1.w, r1.w, l(1.00000002e-16)
    let t129 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t129);
    // 234: add r1.w, r1.w, l(-1.00000000e+00)
    let t130 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t130);
    // 235: mad r0.w, r0.w, r1.w, l(1.00000000e+00)
    let t131 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w) + 1.0;
    r0i.w = bitcast<i32>(t131);
    // 236: mul r1.xyw, r0.w, r1.xyxz
    let t132 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r1.xyz;
    r1.x = t132.x;
    r1.y = t132.y;
    r1i.w = bitcast<i32>(t132.z);
    // 237: mad r1.xy, r6.zwzz, r1.z, r1.xyxx
    let t133 = r6.zw * r1.zz + r1.xy;
    r1.x = t133.x;
    r1.y = t133.y;
    // 238: dp3 r0.w, r1.xywx, r1.xywx
    let t134 = dot(vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w)), vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w)));
    r0i.w = bitcast<i32>(t134);
    // 239: rsq r0.w, r0.w
    let t135 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t135);
    // 240: mul r1.xyz, r0.w, r1.xywx
    let t136 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w));
    r1.x = t136.x;
    r1.y = t136.y;
    r1.z = t136.z;
    // 241: dp3 r2.x, r2.xyzx, r1.xyzx
    let t137 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), r1.xyz);
    r2i.x = bitcast<i32>(t137);
    // 242: dp3 r2.y, r4.xyzx, r1.xyzx
    let t138 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), r1.xyz);
    r2i.y = bitcast<i32>(t138);
    // 243: dp3 r2.z, r5.xyzx, r1.xyzx
    let t139 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r1.xyz);
    r2i.z = bitcast<i32>(t139);
    // 244: dp3 r0.w, r2.xyzx, r2.xyzx
    let t140 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t140);
    // 245: rsq r0.w, r0.w
    let t141 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t141);
    // 246: mul r1.xyz, r0.w, r2.xyzx
    let t142 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1.x = t142.x;
    r1.y = t142.y;
    r1.z = t142.z;
    // 247: mul r2.xy, r1.y, cb0[65].xyxx
    let t143 = r1.yy * ac_view_col(1).xy;
    r2i.x = bitcast<i32>(t143.x);
    r2i.y = bitcast<i32>(t143.y);
    // 248: mad r2.xy, cb0[64].xyxx, r1.x, r2.xyxx
    let t144 = ac_view_col(0).xy * r1.xx + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t144.x);
    r2i.y = bitcast<i32>(t144.y);
    // 249: mad r2.xy, cb0[66].xyxx, r1.z, r2.xyxx
    let t145 = ac_view_col(2).xy * r1.zz + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t145.x);
    r2i.y = bitcast<i32>(t145.y);
    // 250: mad r2.xy, r2.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t146 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r2i.x = bitcast<i32>(t146.x);
    r2i.y = bitcast<i32>(t146.y);
    // 251: sample_indexable(texture2d) r4.xyzw, r2.xyxx, t8.xyzw, s9
    let t147 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r4i.x = bitcast<i32>(t147.x);
    r4i.y = bitcast<i32>(t147.y);
    r4i.z = bitcast<i32>(t147.z);
    r4i.w = bitcast<i32>(t147.w);
    // 252: lt r5.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r4.xyzx
    let t148 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r5i.x = t148.x;
    r5i.y = t148.y;
    r5i.z = t148.z;
    // 253: sample_indexable(texture2d) r8.xyzw, r2.xyxx, t6.xyzw, s10
    let t149 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r8.x = t149.x;
    r8i.y = bitcast<i32>(t149.y);
    r8.z = t149.z;
    r8i.w = bitcast<i32>(t149.w);
    // 254: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t9.xyzw, s8
    let t150 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r2i.x = bitcast<i32>(t150.x);
    r2i.y = bitcast<i32>(t150.y);
    r2i.z = bitcast<i32>(t150.z);
    r2.w = t150.w;
    // 255: lt r9.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t151 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z));
    r9i.x = t151.x;
    r9i.y = t151.y;
    r9i.z = t151.z;
    // 256: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[22].x
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[22].x);
    // 257: add r10.xyz, cb3[6].xyzx, -cb3[7].xyzx
    let t152 = m.ext[6].xyz + (-m.ext[7].xyz);
    r10.x = t152.x;
    r10.y = t152.y;
    r10.z = t152.z;
    // 258: mad r6.zw, v5.xxxy, cb3[5].xxxy, cb3[5].zzzw
    let t153 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r6.z = t153.x;
    r6.w = t153.y;
    // 259: sample_indexable(texture2d) r11.xyz, r6.zwzz, t5.xyzw, s7
    let t154 = ac_sample(color_mask_tex, 1u, r6.zw, vec4<f32>(0.0)).xyz;
    r11.x = t154.x;
    r11.y = t154.y;
    r11.z = t154.z;
    // 260: mad r10.xyz, r11.x, r10.xyzx, cb3[7].xyzx
    let t155 = r11.xxx * r10.xyz + m.ext[7].xyz;
    r10.x = t155.x;
    r10.y = t155.y;
    r10.z = t155.z;
    // 261: add r12.xyz, -r10.xyzx, cb3[4].xyzx
    let t156 = (-r10.xyz) + m.ext[4].xyz;
    r12.x = t156.x;
    r12.y = t156.y;
    r12.z = t156.z;
    // 262: mad r10.xyz, r11.y, r12.xyzx, r10.xyzx
    let t157 = r11.yyy * r12.xyz + r10.xyz;
    r10.x = t157.x;
    r10.y = t157.y;
    r10.z = t157.z;
    // 263: add r11.xyw, -r10.xyxz, cb3[3].xyxz
    let t158 = (-r10.xyz) + m.ext[3].xyz;
    r11.x = t158.x;
    r11.y = t158.y;
    r11.w = t158.z;
    // 264: mad r10.xyz, r11.z, r11.xywx, r10.xyzx
    let t159 = r11.zzz * r11.xyw + r10.xyz;
    r10.x = t159.x;
    r10.y = t159.y;
    r10.z = t159.z;
    // 265: sample_b_indexable(texture2d) r11.xyzw, r6.xyxx, t4.xyzw, s2, cb3[22].y
    r11 = ac_sample_bias(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[22].y).xyzw;
    // 266: mul r10.xyz, r10.xyzx, r11.xyzx
    let t160 = r10.xyz * r11.xyz;
    r10.x = t160.x;
    r10.y = t160.y;
    r10.z = t160.z;
    // 267: movc r10.xyz, r0.w, r10.xyzx, r11.xyzx
    let t161 = select(r11.xyz, r10.xyz, (r0i.www != vec3<i32>(0i)));
    r10.x = t161.x;
    r10.y = t161.y;
    r10.z = t161.z;
    // 268: mad r11.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r10.xyzx
    let t162 = vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) * vec3<f32>(2.0, 2.0, 2.0) + r10.xyz;
    r11.x = t162.x;
    r11.y = t162.y;
    r11.z = t162.z;
    // 269: add r11.xyz, r11.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t163 = r11.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r11.x = t163.x;
    r11.y = t163.y;
    r11.z = t163.z;
    // 270: add r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t164 = vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) + vec3<f32>(-0.5, -0.5, -0.5);
    r8.x = t164.x;
    r8i.y = bitcast<i32>(t164.y);
    r8.z = t164.z;
    // 271: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r10.xyzx
    let t165 = vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) * vec3<f32>(2.0, 2.0, 2.0) + r10.xyz;
    r8.x = t165.x;
    r8i.y = bitcast<i32>(t165.y);
    r8.z = t165.z;
    // 272: movc r8.xyz, r9.xyzx, r11.xyzx, r8.xyzx
    let t166 = select(vec3<i32>(bitcast<i32>(r8.x), r8i.y, bitcast<i32>(r8.z)), vec3<i32>(bitcast<i32>(r11.x), bitcast<i32>(r11.y), bitcast<i32>(r11.z)), (r9i.xyz != vec3<i32>(0i)));
    r8.x = bitcast<f32>(t166.x);
    r8i.y = t166.y;
    r8.z = bitcast<f32>(t166.z);
    // 273: add r8.xyz, -r10.xyzx, r8.xyzx
    let t167 = (-r10.xyz) + vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z);
    r8.x = t167.x;
    r8i.y = bitcast<i32>(t167.y);
    r8.z = t167.z;
    // 274: sample_indexable(texture2d) r9.xyz, r6.xyxx, t7.xyzw, s11
    let t168 = ac_sample(over4_tex, 8u, r6.xy, vec4<f32>(1.0)).xyz;
    r9i.x = bitcast<i32>(t168.x);
    r9i.y = bitcast<i32>(t168.y);
    r9i.z = bitcast<i32>(t168.z);
    // 275: mul r6.zw, r9.xxxy, cb3[22].zzzw
    let t169 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) * m.ext[22].zw;
    r6.z = t169.x;
    r6.w = t169.y;
    // 276: mul r0.w, r9.z, cb3[18].w
    let t170 = bitcast<f32>(r9i.z) * m.ext[18].w;
    r0i.w = bitcast<i32>(t170);
    // 277: mul_sat r0.w, r2.w, r0.w
    let t171 = saturate(r2.w * bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t171);
    // 278: mul_sat r2.w, r8.w, r6.z
    r2.w = saturate(bitcast<f32>(r8i.w) * r6.z);
    // 279: mul_sat r3.w, r4.w, r6.w
    let t172 = saturate(bitcast<f32>(r4i.w) * r6.w);
    r3i.w = bitcast<i32>(t172);
    // 280: mad_sat r8.xyz, r2.w, r8.xyzx, r10.xyzx
    let t173 = saturate(r2.www * vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) + r10.xyz);
    r8.x = t173.x;
    r8i.y = bitcast<i32>(t173.y);
    r8.z = t173.z;
    // 281: mad r9.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r8.xyzx
    let t174 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z);
    r9i.x = bitcast<i32>(t174.x);
    r9i.y = bitcast<i32>(t174.y);
    r9i.z = bitcast<i32>(t174.z);
    // 282: add r4.xyz, r4.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t175 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r4i.x = bitcast<i32>(t175.x);
    r4i.y = bitcast<i32>(t175.y);
    r4i.z = bitcast<i32>(t175.z);
    // 283: mad r4.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r8.xyzx
    let t176 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z);
    r4i.x = bitcast<i32>(t176.x);
    r4i.y = bitcast<i32>(t176.y);
    r4i.z = bitcast<i32>(t176.z);
    // 284: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t177 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t177.x);
    r9i.y = bitcast<i32>(t177.y);
    r9i.z = bitcast<i32>(t177.z);
    // 285: movc r4.xyz, r5.xyzx, r9.xyzx, r4.xyzx
    let t178 = select(r4i.xyz, r9i.xyz, (r5i.xyz != vec3<i32>(0i)));
    r4i.x = t178.x;
    r4i.y = t178.y;
    r4i.z = t178.z;
    // 286: add r4.xyz, -r8.xyzx, r4.xyzx
    let t179 = (-vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t179.x);
    r4i.y = bitcast<i32>(t179.y);
    r4i.z = bitcast<i32>(t179.z);
    // 287: mad_sat r4.xyz, r3.w, r4.xyzx, r8.xyzx
    let t180 = saturate(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z));
    r4i.x = bitcast<i32>(t180.x);
    r4i.y = bitcast<i32>(t180.y);
    r4i.z = bitcast<i32>(t180.z);
    // 288: mad r5.xyz, r2.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t181 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t181.x);
    r5i.y = bitcast<i32>(t181.y);
    r5i.z = bitcast<i32>(t181.z);
    // 289: add r5.xyz, r5.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t182 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t182.x);
    r5i.y = bitcast<i32>(t182.y);
    r5i.z = bitcast<i32>(t182.z);
    // 290: add r8.xyz, r2.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t183 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r8.x = t183.x;
    r8i.y = bitcast<i32>(t183.y);
    r8.z = t183.z;
    // 291: lt r2.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r2.xyzx
    let t184 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = t184.x;
    r2i.y = t184.y;
    r2i.z = t184.z;
    // 292: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t185 = vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r8.x = t185.x;
    r8i.y = bitcast<i32>(t185.y);
    r8.z = t185.z;
    // 293: movc r2.xyz, r2.xyzx, r5.xyzx, r8.xyzx
    let t186 = select(vec3<i32>(bitcast<i32>(r8.x), r8i.y, bitcast<i32>(r8.z)), r5i.xyz, (r2i.xyz != vec3<i32>(0i)));
    r2i.x = t186.x;
    r2i.y = t186.y;
    r2i.z = t186.z;
    // 294: add r2.xyz, -r4.xyzx, r2.xyzx
    let t187 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t187.x);
    r2i.y = bitcast<i32>(t187.y);
    r2i.z = bitcast<i32>(t187.z);
    // 295: mad_sat r2.xyz, r0.w, r2.xyzx, r4.xyzx
    let t188 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2i.x = bitcast<i32>(t188.x);
    r2i.y = bitcast<i32>(t188.y);
    r2i.z = bitcast<i32>(t188.z);
    // 296: add r2.xyz, -r10.xyzx, r2.xyzx
    let t189 = (-r10.xyz) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t189.x);
    r2i.y = bitcast<i32>(t189.y);
    r2i.z = bitcast<i32>(t189.z);
    // 297: mad r2.xyz, cb3[23].y, r2.xyzx, r10.xyzx
    let t190 = m.ext[23].yyy * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r10.xyz;
    r2i.x = bitcast<i32>(t190.x);
    r2i.y = bitcast<i32>(t190.y);
    r2i.z = bitcast<i32>(t190.z);
    // 298: add r4.xyz, -r2.xyzx, cb3[2].xyzx
    let t191 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[2].xyz;
    r4i.x = bitcast<i32>(t191.x);
    r4i.y = bitcast<i32>(t191.y);
    r4i.z = bitcast<i32>(t191.z);
    // 299: sample_indexable(texture2d) r5.xy, r6.xyxx, t10.xzyw, s1
    let t192 = ac_sample(line_tex, 3u, r6.xy, vec4<f32>(0.0)).xz;
    r5i.x = bitcast<i32>(t192.x);
    r5i.y = bitcast<i32>(t192.y);
    // 300: mul r0.w, r5.x, cb3[2].w
    let t193 = bitcast<f32>(r5i.x) * m.ext[2].w;
    r0i.w = bitcast<i32>(t193);
    // 301: add r2.w, -r5.y, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r5i.y)) + 1.0;
    // 302: mad r2.xyz, r0.w, r4.xyzx, r2.xyzx
    let t194 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t194.x);
    r2i.y = bitcast<i32>(t194.y);
    r2i.z = bitcast<i32>(t194.z);
    // 303: add r3.xyz, -r2.xyzx, r3.xyzx
    let t195 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t195.x;
    r3.y = t195.y;
    r3.z = t195.z;
    // 304: mad r3.xyz, r0.x, r3.xyzx, r2.xyzx
    let t196 = r0.xxx * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t196.x;
    r3.y = t196.y;
    r3.z = t196.z;
    // 305: add_sat r0.xzw, r0.z, r3.xxyz
    let t197 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r3.xyz);
    r0.x = t197.x;
    r0i.z = bitcast<i32>(t197.y);
    r0i.w = bitcast<i32>(t197.z);
    // 306: add r0.xzw, -r2.xxyz, r0.xxzw
    let t198 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t198.x;
    r0i.z = bitcast<i32>(t198.y);
    r0i.w = bitcast<i32>(t198.z);
    // 307: mad r0.xzw, r0.y, r0.xxzw, r2.xxyz
    let t199 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t199.x;
    r0i.z = bitcast<i32>(t199.y);
    r0i.w = bitcast<i32>(t199.z);
    // 308: dp3 r2.x, r7.xyzx, r1.xyzx
    let t200 = dot(r7.xyz, r1.xyz);
    r2i.x = bitcast<i32>(t200);
    // 309: mad_sat r2.y, r2.x, l(-3.49999994e-01), l(9.49999988e-01)
    let t201 = saturate(bitcast<f32>(r2i.x) * -0.35 + 0.95);
    r2i.y = bitcast<i32>(t201);
    // 310: add r2.x, -r2.x, l(1.00000000e+00)
    let t202 = (-bitcast<f32>(r2i.x)) + 1.0;
    r2i.x = bitcast<i32>(t202);
    // 311: max r2.x, r2.x, l(9.99999975e-05)
    let t203 = max(bitcast<f32>(r2i.x), 0.0001);
    r2i.x = bitcast<i32>(t203);
    // 312: mad r3.xyz, r0.xzwx, r2.y, -r0.xzwx
    let t204 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3.x = t204.x;
    r3.y = t204.y;
    r3.z = t204.z;
    // 313: mul r2.y, cb3[19].x, l(3.00000012e-01)
    let t205 = m.ext[19].x * 0.3;
    r2i.y = bitcast<i32>(t205);
    // 314: max r2.y, r2.y, cb3[21].w
    let t206 = max(bitcast<f32>(r2i.y), m.ext[21].w);
    r2i.y = bitcast<i32>(t206);
    // 315: mad r0.xzw, r2.y, r3.xxyz, r0.xxzw
    let t207 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * r3.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t207.x;
    r0i.z = bitcast<i32>(t207.y);
    r0i.w = bitcast<i32>(t207.z);
    // 316: dp3 r2.y, cb0[6].xyzx, cb0[6].xyzx
    let t208 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r2i.y = bitcast<i32>(t208);
    // 317: max r2.y, r2.y, l(1.17549435e-38)
    let t209 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t209);
    // 318: rsq r2.y, r2.y
    let t210 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t210);
    // 319: mad r3.xyz, cb0[6].xyzx, r2.y, r7.xyzx
    let t211 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + r7.xyz;
    r3.x = t211.x;
    r3.y = t211.y;
    r3.z = t211.z;
    // 320: dp3 r2.z, r3.xyzx, r3.xyzx
    let t212 = dot(r3.xyz, r3.xyz);
    r2i.z = bitcast<i32>(t212);
    // 321: max r2.z, r2.z, l(1.17549435e-38)
    let t213 = max(bitcast<f32>(r2i.z), 1.1754944e-38);
    r2i.z = bitcast<i32>(t213);
    // 322: rsq r2.z, r2.z
    let t214 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t214);
    // 323: mul r3.xyz, r2.z, r3.xyzx
    let t215 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r3.xyz;
    r3.x = t215.x;
    r3.y = t215.y;
    r3.z = t215.z;
    // 324: dp3 r2.z, r3.xyzx, r1.xyzx
    let t216 = dot(r3.xyz, r1.xyz);
    r2i.z = bitcast<i32>(t216);
    // 325: add r2.z, r2.z, l(-9.49999988e-01)
    let t217 = bitcast<f32>(r2i.z) + -0.95;
    r2i.z = bitcast<i32>(t217);
    // 326: mul_sat r2.z, r2.z, l(3.00000000e+00)
    let t218 = saturate(bitcast<f32>(r2i.z) * 3.0);
    r2i.z = bitcast<i32>(t218);
    // 327: mul r3.xyz, r2.y, cb0[6].xyzx
    let t219 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r3.x = t219.x;
    r3.y = t219.y;
    r3.z = t219.z;
    // 328: mad r4.xyz, cb0[6].xyzx, r2.y, -r7.xyzx
    let t220 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-r7.xyz);
    r4i.x = bitcast<i32>(t220.x);
    r4i.y = bitcast<i32>(t220.y);
    r4i.z = bitcast<i32>(t220.z);
    // 329: mad r5.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r7.xyzx
    let t221 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + r7.xyz;
    r5i.x = bitcast<i32>(t221.x);
    r5i.y = bitcast<i32>(t221.y);
    r5i.z = bitcast<i32>(t221.z);
    // 330: dp3 r2.y, r5.xyzx, r5.xyzx
    let t222 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r2i.y = bitcast<i32>(t222);
    // 331: max r2.y, r2.y, l(1.17549435e-38)
    let t223 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t223);
    // 332: rsq r2.y, r2.y
    let t224 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t224);
    // 333: mul r5.xyz, r2.y, r5.xyzx
    let t225 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t225.x);
    r5i.y = bitcast<i32>(t225.y);
    r5i.z = bitcast<i32>(t225.z);
    // 334: dp3 r2.y, r5.xyzx, r1.xyzx
    let t226 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r1.xyz);
    r2i.y = bitcast<i32>(t226);
    // 335: mad_sat r2.y, r2.y, l(-3.00000012e-01), l(1.50000006e-01)
    let t227 = saturate(bitcast<f32>(r2i.y) * -0.3 + 0.15);
    r2i.y = bitcast<i32>(t227);
    // 336: max r2.y, r2.y, r2.z
    let t228 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.y = bitcast<i32>(t228);
    // 337: mad r5.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t229 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r5i.x = bitcast<i32>(t229.x);
    r5i.y = bitcast<i32>(t229.y);
    r5i.z = bitcast<i32>(t229.z);
    // 338: mul r5.xyz, r2.y, r5.xyzx
    let t230 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t230.x);
    r5i.y = bitcast<i32>(t230.y);
    r5i.z = bitcast<i32>(t230.z);
    // 339: sample_indexable(texture2d) r2.y, r6.xyxx, t3.xyzw, s6
    let t231 = ac_sample(detail_tex, 2u, r6.xy, vec4<f32>(0.0)).y;
    r2i.y = bitcast<i32>(t231);
    // 340: add r2.yz, -r2.y, l(0.00000000e+00, 1.00000000e+00, 8.00000012e-01, 0.00000000e+00)
    let t232 = (-vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec2<f32>(1.0, 0.8);
    r2i.y = bitcast<i32>(t232.x);
    r2i.z = bitcast<i32>(t232.y);
    // 341: mul r2.z, r2.z, l(1.66666663e+00)
    let t233 = bitcast<f32>(r2i.z) * 1.6666666;
    r2i.z = bitcast<i32>(t233);
    // 342: add r2.y, -r2.y, l(1.00000000e+00)
    let t234 = (-bitcast<f32>(r2i.y)) + 1.0;
    r2i.y = bitcast<i32>(t234);
    // 343: mul r5.xyz, r2.z, r5.xyzx
    let t235 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t235.x);
    r5i.y = bitcast<i32>(t235.y);
    r5i.z = bitcast<i32>(t235.z);
    // 344: mad_sat r0.xzw, cb3[21].w, r5.xxyz, r0.xxzw
    let t236 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0.x = t236.x;
    r0i.z = bitcast<i32>(t236.y);
    r0i.w = bitcast<i32>(t236.z);
    // 345: ge r2.z, r0.z, r0.w
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.w));
    // 346: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 347: mov r5.xy, r0.wzww
    let t237 = r0i.wz;
    r5i.x = t237.x;
    r5i.y = t237.y;
    // 348: add r8.xy, r0.zwzz, -r5.xyxx
    let t238 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r8.x = t238.x;
    r8i.y = bitcast<i32>(t238.y);
    // 349: mov r5.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t239 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r5i.z = t239.x;
    r5.w = bitcast<f32>(t239.y);
    // 350: mov r8.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t240 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r8.z = bitcast<f32>(t240.x);
    r8i.w = t240.y;
    // 351: mad r5.xyzw, r2.z, r8.xywz, r5.xywz
    let t241 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(r8.x, bitcast<f32>(r8i.y), bitcast<f32>(r8i.w), r8.z) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), r5.w, bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t241.x);
    r5i.y = bitcast<i32>(t241.y);
    r5i.z = bitcast<i32>(t241.z);
    r5.w = t241.w;
    // 352: ge r2.z, r0.x, r5.x
    r2i.z = select(i32(0i), i32(-1i), r0.x >= bitcast<f32>(r5i.x));
    // 353: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 354: mov r8.z, r5.w
    r8.z = r5.w;
    // 355: mov r5.w, r0.x
    r5.w = r0.x;
    // 356: mov r8.xyw, r5.wywx
    let t242 = vec3<i32>(bitcast<i32>(r5.w), r5i.y, r5i.x);
    r8.x = bitcast<f32>(t242.x);
    r8i.y = t242.y;
    r8i.w = t242.z;
    // 357: add r8.xyzw, -r5.xyzw, r8.xyzw
    let t243 = (-vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w)) + vec4<f32>(r8.x, bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w));
    r8.x = t243.x;
    r8i.y = bitcast<i32>(t243.y);
    r8.z = t243.z;
    r8i.w = bitcast<i32>(t243.w);
    // 358: mad r5.xyzw, r2.z, r8.xyzw, r5.xyzw
    let t244 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(r8.x, bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w);
    r5i.x = bitcast<i32>(t244.x);
    r5i.y = bitcast<i32>(t244.y);
    r5i.z = bitcast<i32>(t244.z);
    r5.w = t244.w;
    // 359: min r2.z, r5.y, r5.w
    let t245 = min(bitcast<f32>(r5i.y), r5.w);
    r2i.z = bitcast<i32>(t245);
    // 360: add r2.z, -r2.z, r5.x
    let t246 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r5i.x);
    r2i.z = bitcast<i32>(t246);
    // 361: mad r3.w, r2.z, l(6.00000000e+00), l(1.00000001e-10)
    let t247 = bitcast<f32>(r2i.z) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t247);
    // 362: add r4.w, -r5.y, r5.w
    let t248 = (-bitcast<f32>(r5i.y)) + r5.w;
    r4i.w = bitcast<i32>(t248);
    // 363: div r3.w, r4.w, r3.w
    let t249 = bitcast<f32>(r4i.w) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t249);
    // 364: add r3.w, r3.w, r5.z
    let t250 = bitcast<f32>(r3i.w) + bitcast<f32>(r5i.z);
    r3i.w = bitcast<i32>(t250);
    // 365: add r5.yzw, |r3.w|, l(0.00000000e+00, 9.90000010e-01, 6.56666696e-01, 3.23333353e-01)
    let t251 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r5i.y = bitcast<i32>(t251.x);
    r5i.z = bitcast<i32>(t251.y);
    r5.w = t251.z;
    // 366: frc r5.yzw, r5.yyzw
    let t252 = fract(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r5i.y = bitcast<i32>(t252.x);
    r5i.z = bitcast<i32>(t252.y);
    r5.w = t252.z;
    // 367: mad r5.yzw, r5.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t253 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r5i.y = bitcast<i32>(t253.x);
    r5i.z = bitcast<i32>(t253.y);
    r5.w = t253.z;
    // 368: add_sat r5.yzw, |r5.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t254 = saturate(abs(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w)) + vec3<f32>(-1.0, -1.0, -1.0));
    r5i.y = bitcast<i32>(t254.x);
    r5i.z = bitcast<i32>(t254.y);
    r5.w = t254.z;
    // 369: add r5.yzw, r5.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t255 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.y = bitcast<i32>(t255.x);
    r5i.z = bitcast<i32>(t255.y);
    r5.w = t255.z;
    // 370: add r3.w, r5.x, l(1.00000001e-10)
    let t256 = bitcast<f32>(r5i.x) + 1.0e-10;
    r3i.w = bitcast<i32>(t256);
    // 371: div r2.z, r2.z, r3.w
    let t257 = bitcast<f32>(r2i.z) / bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t257);
    // 372: mad r3.w, r2.z, l(5.00000000e-01), l(5.00000000e-01)
    let t258 = bitcast<f32>(r2i.z) * 0.5 + 0.5;
    r3i.w = bitcast<i32>(t258);
    // 373: add_sat r2.z, r2.z, r2.z
    let t259 = saturate(bitcast<f32>(r2i.z) + bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t259);
    // 374: mul r4.w, r5.x, l(5.00000000e+01)
    let t260 = bitcast<f32>(r5i.x) * 50.0;
    r4i.w = bitcast<i32>(t260);
    // 375: mad r5.x, r5.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t261 = bitcast<f32>(r5i.x) * -0.4 + 1.2;
    r5i.x = bitcast<i32>(t261);
    // 376: min r4.w, r4.w, l(1.00000000e+00)
    let t262 = min(bitcast<f32>(r4i.w), 1.0);
    r4i.w = bitcast<i32>(t262);
    // 377: mul r3.w, r3.w, r4.w
    let t263 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t263);
    // 378: mul_sat r3.w, r5.x, r3.w
    let t264 = saturate(bitcast<f32>(r5i.x) * bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t264);
    // 379: mad r5.xyz, r3.w, r5.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t265 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t265.x);
    r5i.y = bitcast<i32>(t265.y);
    r5i.z = bitcast<i32>(t265.z);
    // 380: mad r5.xyz, r5.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t266 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r5i.x = bitcast<i32>(t266.x);
    r5i.y = bitcast<i32>(t266.y);
    r5i.z = bitcast<i32>(t266.z);
    // 381: mad r5.xyz, r2.z, r5.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t267 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r5i.x = bitcast<i32>(t267.x);
    r5i.y = bitcast<i32>(t267.y);
    r5i.z = bitcast<i32>(t267.z);
    // 382: dp3 r2.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t268 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t268);
    // 383: add r8.xyz, -r5.xyzx, r2.z
    let t269 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r8.x = t269.x;
    r8i.y = bitcast<i32>(t269.y);
    r8.z = t269.z;
    // 384: mad r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t270 = vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r8.x = t270.x;
    r8i.y = bitcast<i32>(t270.y);
    r8.z = t270.z;
    // 385: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t271 = vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r8.x = t271.x;
    r8i.y = bitcast<i32>(t271.y);
    r8.z = t271.z;
    // 386: add r9.xyz, r7.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t272 = r7.xyz + vec3<f32>(0.0, 0.36, -0.03);
    r9i.x = bitcast<i32>(t272.x);
    r9i.y = bitcast<i32>(t272.y);
    r9i.z = bitcast<i32>(t272.z);
    // 387: dp3 r2.z, r9.xyzx, r9.xyzx
    let t273 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r2i.z = bitcast<i32>(t273);
    // 388: rsq r2.z, r2.z
    let t274 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t274);
    // 389: mul r9.xyz, r2.z, r9.xyzx
    let t275 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t275.x);
    r9i.y = bitcast<i32>(t275.y);
    r9i.z = bitcast<i32>(t275.z);
    // 390: dp3 r2.z, r9.xyzx, r1.xyzx
    let t276 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r1.xyz);
    r2i.z = bitcast<i32>(t276);
    // 391: add r2.z, r2.z, l(1.00000000e+00)
    let t277 = bitcast<f32>(r2i.z) + 1.0;
    r2i.z = bitcast<i32>(t277);
    // 392: mad_sat r9.y, r2.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t278 = saturate(bitcast<f32>(r2i.z) * -0.5 + 1.0);
    r9i.y = bitcast<i32>(t278);
    // 393: mul r2.z, r9.y, l(5.00000000e-01)
    let t279 = bitcast<f32>(r9i.y) * 0.5;
    r2i.z = bitcast<i32>(t279);
    // 394: mad r8.xyz, r2.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t280 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z) + vec3<f32>(1.0, 1.0, 1.0);
    r8.x = t280.x;
    r8i.y = bitcast<i32>(t280.y);
    r8.z = t280.z;
    // 395: mul r0.xzw, r0.xxzw, r8.xxyz
    let t281 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(r8.x, bitcast<f32>(r8i.y), r8.z);
    r0.x = t281.x;
    r0i.z = bitcast<i32>(t281.y);
    r0i.w = bitcast<i32>(t281.z);
    // 396: mad r0.xzw, r0.xxzw, l(9.80000019e-01, 0.00000000e+00, 9.80000019e-01, 9.80000019e-01), l(9.99999978e-03, 0.00000000e+00, 9.99999978e-03, 9.99999978e-03)
    let t282 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r0.x = t282.x;
    r0i.z = bitcast<i32>(t282.y);
    r0i.w = bitcast<i32>(t282.z);
    // 397: add r2.z, r0.z, r0.x
    let t283 = bitcast<f32>(r0i.z) + r0.x;
    r2i.z = bitcast<i32>(t283);
    // 398: add r2.z, r0.w, r2.z
    let t284 = bitcast<f32>(r0i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t284);
    // 399: mad r8.xyz, r2.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t285 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8.x = t285.x;
    r8i.y = bitcast<i32>(t285.y);
    r8.z = t285.z;
    // 400: sample_c_lz_indexable(texture2d) r2.z, v3.xyxx, t14.x, s0, v3.z
    let t286 = ac_shadow;
    r2i.z = bitcast<i32>(t286);
    // 401: add r3.w, -cb2[27].x, l(1.00000000e+00)
    let t287 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r3i.w = bitcast<i32>(t287);
    // 402: mad r2.z, r2.z, cb2[27].x, r3.w
    let t288 = bitcast<f32>(r2i.z) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t288);
    // 403: ge r3.w, l(0.00000000e+00), v3.z
    r3i.w = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 404: ge r4.w, v3.z, l(1.00000000e+00)
    r4i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 405: or r3.w, r3.w, r4.w
    r3i.w = r3i.w | r4i.w;
    // 406: movc r2.z, r3.w, l(1.00000000e+00), r2.z
    r2i.z = select(r2i.z, bitcast<i32>(1.0), (r3i.w != i32(0i)));
    // 407: mul r2.z, r2.z, cb1[11].z
    let t289 = bitcast<f32>(r2i.z) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r2i.z = bitcast<i32>(t289);
    // 408: dp3 r3.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t290 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r3i.w = bitcast<i32>(t290);
    // 409: mul_sat r3.w, r3.w, l(1.00000000e+01)
    let t291 = saturate(bitcast<f32>(r3i.w) * 10.0);
    r3i.w = bitcast<i32>(t291);
    // 410: mad r4.w, r3.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t292 = bitcast<f32>(r3i.w) * -2.0 + 3.0;
    r4i.w = bitcast<i32>(t292);
    // 411: mul r3.w, r3.w, r3.w
    let t293 = bitcast<f32>(r3i.w) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t293);
    // 412: mul r3.w, r3.w, r4.w
    let t294 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t294);
    // 413: min r3.w, r3.w, l(1.00000000e+00)
    let t295 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t295);
    // 414: mad r4.xyz, r3.w, r4.xyzx, r7.xyzx
    let t296 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r7.xyz;
    r4i.x = bitcast<i32>(t296.x);
    r4i.y = bitcast<i32>(t296.y);
    r4i.z = bitcast<i32>(t296.z);
    // 415: dp3 r3.w, r4.xyzx, r1.xyzx
    let t297 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), r1.xyz);
    r3i.w = bitcast<i32>(t297);
    // 416: mov_sat r4.x, r3.w
    let t298 = saturate(bitcast<f32>(r3i.w));
    r4i.x = bitcast<i32>(t298);
    // 417: mov_sat r4.y, r2.y
    let t299 = saturate(bitcast<f32>(r2i.y));
    r4i.y = bitcast<i32>(t299);
    // 418: add r4.z, -r4.y, l(1.00000000e+00)
    let t300 = (-bitcast<f32>(r4i.y)) + 1.0;
    r4i.z = bitcast<i32>(t300);
    // 419: mul r4.x, r4.z, r4.x
    let t301 = bitcast<f32>(r4i.z) * bitcast<f32>(r4i.x);
    r4i.x = bitcast<i32>(t301);
    // 420: mul r4.x, r4.x, l(9.52381015e-01)
    let t302 = bitcast<f32>(r4i.x) * 0.952381;
    r4i.x = bitcast<i32>(t302);
    // 421: sample_indexable(texture2d) r4.x, r4.x, t11.yxzw, s12
    let t303 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)), 0.0).y;
    r4i.x = bitcast<i32>(t303);
    // 422: add r4.z, -r4.x, l(1.00000000e+00)
    let t304 = (-bitcast<f32>(r4i.x)) + 1.0;
    r4i.z = bitcast<i32>(t304);
    // 423: mul_sat r2.z, r2.z, r4.z
    let t305 = saturate(bitcast<f32>(r2i.z) * bitcast<f32>(r4i.z));
    r2i.z = bitcast<i32>(t305);
    // 424: mad r4.z, r2.z, l(6.99999988e-01), l(3.00000012e-01)
    let t306 = bitcast<f32>(r2i.z) * 0.7 + 0.3;
    r4i.z = bitcast<i32>(t306);
    // 425: add r6.zw, r2.z, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t307 = vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(-0.7, -0.3);
    r6.z = t307.x;
    r6.w = t307.y;
    // 426: mul_sat r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t308 = saturate(r6.zw * vec2<f32>(-2.5000002, 2.5000002));
    r6.z = t308.x;
    r6.w = t308.y;
    // 427: max r2.z, cb0[7].y, cb0[7].x
    let t309 = max(ac_light_color().y, ac_light_color().x);
    r2i.z = bitcast<i32>(t309);
    // 428: max r2.z, r2.z, cb0[7].z
    let t310 = max(bitcast<f32>(r2i.z), ac_light_color().z);
    r2i.z = bitcast<i32>(t310);
    // 429: add r2.z, r2.z, l(1.00000001e-07)
    let t311 = bitcast<f32>(r2i.z) + 1.0e-7;
    r2i.z = bitcast<i32>(t311);
    // 430: div r10.xyz, cb0[7].xyzx, r2.z
    let t312 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r10.x = t312.x;
    r10.y = t312.y;
    r10.z = t312.z;
    // 431: max r2.z, r2.z, l(0.00000000e+00)
    let t313 = max(bitcast<f32>(r2i.z), 0.0);
    r2i.z = bitcast<i32>(t313);
    // 432: max r11.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t314 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r11.x = t314.x;
    r11.y = t314.y;
    r11.z = t314.z;
    // 433: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t315 = min(r11.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r11.x = t315.x;
    r11.y = t315.y;
    r11.z = t315.z;
    // 434: ge r4.w, r11.y, r11.z
    r4i.w = select(i32(0i), i32(-1i), r11.y >= r11.z);
    // 435: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 436: add r9.zw, -r11.zzzy, r11.yyyz
    let t316 = (-r11.zy) + r11.yz;
    r9i.z = bitcast<i32>(t316.x);
    r9.w = t316.y;
    // 437: mad r12.xy, r4.w, r9.zwzz, r11.zyzz
    let t317 = vec2<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec2<f32>(bitcast<f32>(r9i.z), r9.w) + r11.zy;
    r12.x = t317.x;
    r12.y = t317.y;
    // 438: ge r4.w, r11.x, r12.x
    r4i.w = select(i32(0i), i32(-1i), r11.x >= r12.x);
    // 439: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 440: mov r12.z, r11.x
    r12.z = r11.x;
    // 441: add r13.xyz, -r12.xyzx, r12.zyxz
    let t318 = (-r12.xyz) + r12.zyx;
    r13.x = t318.x;
    r13.y = t318.y;
    r13.z = t318.z;
    // 442: mad r12.xyz, r4.w, r13.xyzx, r12.xyzx
    let t319 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r13.xyz + r12.xyz;
    r12.x = t319.x;
    r12.y = t319.y;
    r12.z = t319.z;
    // 443: min r4.w, r12.y, r12.z
    let t320 = min(r12.y, r12.z);
    r4i.w = bitcast<i32>(t320);
    // 444: add r4.w, -r4.w, r12.x
    let t321 = (-bitcast<f32>(r4i.w)) + r12.x;
    r4i.w = bitcast<i32>(t321);
    // 445: add r5.w, r12.x, l(1.00000001e-10)
    r5.w = r12.x + 1.0e-10;
    // 446: div r4.w, r4.w, r5.w
    let t322 = bitcast<f32>(r4i.w) / r5.w;
    r4i.w = bitcast<i32>(t322);
    // 447: mad r5.w, r4.w, l(2.50000000e-01), l(1.00000000e+00)
    r5.w = bitcast<f32>(r4i.w) * 0.25 + 1.0;
    // 448: dp3 r7.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    r7.w = dot(r11.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    // 449: mad r7.w, r7.w, l(-3.00000012e-01), l(3.00000012e-01)
    r7.w = r7.w * -0.3 + 0.3;
    // 450: max r7.w, r2.z, r7.w
    r7.w = max(bitcast<f32>(r2i.z), r7.w);
    // 451: mul r11.xyz, r7.w, r11.xyzx
    let t323 = r7.www * r11.xyz;
    r11.x = t323.x;
    r11.y = t323.y;
    r11.z = t323.z;
    // 452: mul r11.xyz, r5.w, r11.xyzx
    let t324 = r5.www * r11.xyz;
    r11.x = t324.x;
    r11.y = t324.y;
    r11.z = t324.z;
    // 453: log r12.xyz, r11.xyzx
    let t325 = log2(r11.xyz);
    r12.x = t325.x;
    r12.y = t325.y;
    r12.z = t325.z;
    // 454: mov_sat r11.xyz, r11.xyzx
    let t326 = saturate(r11.xyz);
    r11.x = t326.x;
    r11.y = t326.y;
    r11.z = t326.z;
    // 455: mul r13.xyz, r12.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t327 = r12.xyz * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t327.x;
    r13.y = t327.y;
    r13.z = t327.z;
    // 456: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t328 = max(r12.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r12.x = t328.x;
    r12.y = t328.y;
    r12.z = t328.z;
    // 457: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t329 = min(r12.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r12.x = t329.x;
    r12.y = t329.y;
    r12.z = t329.z;
    // 458: add r12.xyz, r11.xyzx, r12.xyzx
    let t330 = r11.xyz + r12.xyz;
    r12.x = t330.x;
    r12.y = t330.y;
    r12.z = t330.z;
    // 459: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t331 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t331.x;
    r13.y = t331.y;
    r13.z = t331.z;
    // 460: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t332 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t332.x;
    r13.y = t332.y;
    r13.z = t332.z;
    // 461: add r11.xyz, r11.xyzx, r13.xyzx
    let t333 = r11.xyz + r13.xyz;
    r11.x = t333.x;
    r11.y = t333.y;
    r11.z = t333.z;
    // 462: dp3 r5.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(r11.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 463: mad r5.w, r5.w, l(8.00000012e-01), l(2.00000003e-01)
    r5.w = r5.w * 0.8 + 0.2;
    // 464: mul r4.z, r4.z, r5.w
    let t334 = bitcast<f32>(r4i.z) * r5.w;
    r4i.z = bitcast<i32>(t334);
    // 465: min r9.zw, r4.z, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+01)
    let t335 = min(vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)), vec2<f32>(1.0, 10.0));
    r9i.z = bitcast<i32>(t335.x);
    r9.w = t335.y;
    // 466: add r4.z, r9.w, l(-1.00000000e+00)
    let t336 = r9.w + -1.0;
    r4i.z = bitcast<i32>(t336);
    // 467: mul r4.z, r4.z, l(1.11111112e-01)
    let t337 = bitcast<f32>(r4i.z) * 0.11111111;
    r4i.z = bitcast<i32>(t337);
    // 468: max r4.z, r4.z, l(0.00000000e+00)
    let t338 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t338);
    // 469: mad r13.xyzw, r9.z, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r13 = vec4<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 470: add r14.xyz, -r13.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t339 = (-r13.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r14.x = t339.x;
    r14.y = t339.y;
    r14.z = t339.z;
    // 471: mad r13.xyz, r4.z, r14.xyzx, r13.xyzx
    let t340 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r14.xyz + r13.xyz;
    r13.x = t340.x;
    r13.y = t340.y;
    r13.z = t340.z;
    // 472: add r13.xyz, r8.y, r13.xyzx
    let t341 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r13.xyz;
    r13.x = t341.x;
    r13.y = t341.y;
    r13.z = t341.z;
    // 473: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t342 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t342.x;
    r13.y = t342.y;
    r13.z = t342.z;
    // 474: add r5.xyz, r5.xyzx, -r13.xyzx
    let t343 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + (-r13.xyz);
    r5i.x = bitcast<i32>(t343.x);
    r5i.y = bitcast<i32>(t343.y);
    r5i.z = bitcast<i32>(t343.z);
    // 475: add r4.z, r3.w, r13.w
    let t344 = bitcast<f32>(r3i.w) + r13.w;
    r4i.z = bitcast<i32>(t344);
    // 476: add r8.yw, r3.w, l(0.00000000e+00, 5.00000000e-01, 0.00000000e+00, 1.00000000e+00)
    let t345 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec2<f32>(0.5, 1.0);
    r8i.y = bitcast<i32>(t345.x);
    r8i.w = bitcast<i32>(t345.y);
    // 477: add r3.w, r13.w, r13.w
    let t346 = r13.w + r13.w;
    r3i.w = bitcast<i32>(t346);
    // 478: mad r14.xy, r9.z, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t347 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r14.x = t347.x;
    r14.y = t347.y;
    // 479: add r5.w, -r14.x, l(1.00000000e+00)
    r5.w = (-r14.x) + 1.0;
    // 480: mul r4.z, r4.z, r5.w
    let t348 = bitcast<f32>(r4i.z) * r5.w;
    r4i.z = bitcast<i32>(t348);
    // 481: div r3.w, r4.z, r3.w
    let t349 = bitcast<f32>(r4i.z) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t349);
    // 482: add_sat r3.w, r3.w, r14.x
    let t350 = saturate(bitcast<f32>(r3i.w) + r14.x);
    r3i.w = bitcast<i32>(t350);
    // 483: min r3.w, r9.z, r3.w
    let t351 = min(bitcast<f32>(r9i.z), bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t351);
    // 484: mad r5.xyz, r3.w, r5.xyzx, r13.xyzx
    let t352 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + r13.xyz;
    r5i.x = bitcast<i32>(t352.x);
    r5i.y = bitcast<i32>(t352.y);
    r5i.z = bitcast<i32>(t352.z);
    // 485: dp3 r3.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t353 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t353);
    // 486: add r14.xzw, -r5.xxyz, r3.w
    let t354 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r14.x = t354.x;
    r14.z = t354.y;
    r14.w = t354.z;
    // 487: dp2 r3.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t355 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r3i.w = bitcast<i32>(t355);
    // 488: mul r4.z, cb3[15].y, l(8.99999976e-01)
    let t356 = m.ext[15].y * 0.9;
    r4i.z = bitcast<i32>(t356);
    // 489: mov_sat r4.zw, r4.zzzw
    let t357 = saturate(vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)));
    r4i.z = bitcast<i32>(t357.x);
    r4i.w = bitcast<i32>(t357.y);
    // 490: mul r15.xy, r4.z, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t358 = vec2<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec2<f32>(-0.6, 0.8);
    r15.x = t358.x;
    r15.y = t358.y;
    // 491: mad r5.w, r2.y, l(-5.00000000e-01), r15.x
    r5.w = bitcast<f32>(r2i.y) * -0.5 + r15.x;
    // 492: add r3.w, r3.w, r5.w
    let t359 = bitcast<f32>(r3i.w) + r5.w;
    r3i.w = bitcast<i32>(t359);
    // 493: add r3.w, r3.w, l(3.00000012e-01)
    let t360 = bitcast<f32>(r3i.w) + 0.3;
    r3i.w = bitcast<i32>(t360);
    // 494: mad r5.xyz, r3.w, r14.xzwx, r5.xyzx
    let t361 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r14.xzw + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t361.x);
    r5i.y = bitcast<i32>(t361.y);
    r5i.z = bitcast<i32>(t361.z);
    // 495: mad r5.xyz, r5.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t362 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r5i.x = bitcast<i32>(t362.x);
    r5i.y = bitcast<i32>(t362.y);
    r5i.z = bitcast<i32>(t362.z);
    // 496: mul r3.w, r1.y, r1.y
    let t363 = r1.y * r1.y;
    r3i.w = bitcast<i32>(t363);
    // 497: mad r3.w, r1.x, r1.x, -r3.w
    let t364 = r1.x * r1.x + (-bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t364);
    // 498: mul r16.xyzw, r1.yzzx, r1.xyzz
    r16 = r1.yzzx * r1.xyzz;
    // 499: dp4 r17.x, cb1[28].xyzw, r16.xyzw
    r17.x = dot(ac_sh(3).xyzw, r16.xyzw);
    // 500: dp4 r17.y, cb1[29].xyzw, r16.xyzw
    r17.y = dot(ac_sh(4).xyzw, r16.xyzw);
    // 501: dp4 r17.z, cb1[30].xyzw, r16.xyzw
    r17.z = dot(ac_sh(5).xyzw, r16.xyzw);
    // 502: mad r14.xzw, cb1[31].xxyz, r3.w, r17.xxyz
    let t365 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + r17.xyz;
    r14.x = t365.x;
    r14.z = t365.y;
    r14.w = t365.z;
    // 503: mov r1.w, l(1.00000000e+00)
    r1i.w = bitcast<i32>(1.0);
    // 504: dp4 r16.x, cb1[25].xyzw, r1.xyzw
    r16.x = dot(ac_sh(0).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 505: dp4 r16.y, cb1[26].xyzw, r1.xyzw
    r16.y = dot(ac_sh(1).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 506: dp4 r16.z, cb1[27].xyzw, r1.xyzw
    r16.z = dot(ac_sh(2).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 507: mad r1.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t366 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r1.xyz;
    r1.x = t366.x;
    r1.y = t366.y;
    r1.z = t366.z;
    // 508: add r14.xzw, r14.xxzw, r16.xxyz
    let t367 = r14.xzw + r16.xyz;
    r14.x = t367.x;
    r14.z = t367.y;
    r14.w = t367.z;
    // 509: max r14.xzw, r14.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t368 = max(r14.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t368.x;
    r14.z = t368.y;
    r14.w = t368.z;
    // 510: dp3 r1.w, r14.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t369 = dot(r14.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t369);
    // 511: add r15.xzw, -r14.xxzw, r1.w
    let t370 = (-r14.xzw) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t370.x;
    r15.z = t370.y;
    r15.w = t370.z;
    // 512: mad_sat r14.xzw, r15.xxzw, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r14.xxzw
    let t371 = saturate(r15.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r14.xzw);
    r14.x = t371.x;
    r14.z = t371.y;
    r14.w = t371.z;
    // 513: add r1.w, -r2.y, l(1.00000000e+00)
    let t372 = (-bitcast<f32>(r2i.y)) + 1.0;
    r1i.w = bitcast<i32>(t372);
    // 514: max r3.w, r1.w, l(7.50000000e-01)
    let t373 = max(bitcast<f32>(r1i.w), 0.75);
    r3i.w = bitcast<i32>(t373);
    // 515: mov_sat r1.w, r1.w
    let t374 = saturate(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t374);
    // 516: min r3.w, r3.w, l(1.00000000e+00)
    let t375 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t375);
    // 517: mad r14.xzw, r14.xxzw, r3.w, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t376 = r14.xzw * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r14.x = t376.x;
    r14.z = t376.y;
    r14.w = t376.z;
    // 518: max r3.w, r12.y, r12.x
    let t377 = max(r12.y, r12.x);
    r3i.w = bitcast<i32>(t377);
    // 519: max r3.w, r12.z, r3.w
    let t378 = max(r12.z, bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t378);
    // 520: min r3.w, r3.w, l(2.09999990e+00)
    let t379 = min(bitcast<f32>(r3i.w), 2.1);
    r3i.w = bitcast<i32>(t379);
    // 521: add r3.w, r3.w, l(-1.00000000e+00)
    let t380 = bitcast<f32>(r3i.w) + -1.0;
    r3i.w = bitcast<i32>(t380);
    // 522: mad r3.w, r3.w, l(4.54545438e-01), l(5.00000000e-01)
    let t381 = bitcast<f32>(r3i.w) * 0.45454544 + 0.5;
    r3i.w = bitcast<i32>(t381);
    // 523: max r3.w, r3.w, l(5.00000000e-01)
    let t382 = max(bitcast<f32>(r3i.w), 0.5);
    r3i.w = bitcast<i32>(t382);
    // 524: mad r12.xyz, r3.w, r14.xzwx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t383 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r14.xzw + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t383.x;
    r12.y = t383.y;
    r12.z = t383.z;
    // 525: mad r14.xzw, r2.y, l(-1.00000001e-01, 0.00000000e+00, -1.00000024e-01, -9.99999940e-02), l(1.00000001e-01, 0.00000000e+00, 1.00000000e+00, 5.00000000e-01)
    let t384 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(-0.1, -0.100000024, -0.099999994) + vec3<f32>(0.1, 1.0, 0.5);
    r14.x = t384.x;
    r14.z = t384.y;
    r14.w = t384.z;
    // 526: mad r2.y, r2.y, l(-2.50000000e-01), l(-2.50000000e-01)
    let t385 = bitcast<f32>(r2i.y) * -0.25 + -0.25;
    r2i.y = bitcast<i32>(t385);
    // 527: add r3.w, -r14.x, r14.z
    let t386 = (-r14.x) + r14.z;
    r3i.w = bitcast<i32>(t386);
    // 528: mad r15.xzw, r12.xxyz, r3.w, r14.x
    let t387 = r12.xyz * vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + r14.xxx;
    r15.x = t387.x;
    r15.z = t387.y;
    r15.w = t387.z;
    // 529: add r16.xyz, -r5.xyzx, r15.xzwx
    let t388 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + r15.xzw;
    r16.x = t388.x;
    r16.y = t388.y;
    r16.z = t388.z;
    // 530: mov_sat r15.xzw, r15.xxzw
    let t389 = saturate(r15.xzw);
    r15.x = t389.x;
    r15.z = t389.y;
    r15.w = t389.z;
    // 531: mul r17.xyz, r2.z, r10.xyzx
    let t390 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r10.xyz;
    r17.x = t390.x;
    r17.y = t390.y;
    r17.z = t390.z;
    // 532: max r3.w, r17.y, r17.x
    let t391 = max(r17.y, r17.x);
    r3i.w = bitcast<i32>(t391);
    // 533: max r3.w, r17.z, r3.w
    let t392 = max(r17.z, bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t392);
    // 534: mul r3.w, r2.z, r3.w
    let t393 = bitcast<f32>(r2i.z) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t393);
    // 535: max r3.w, r3.w, l(0.00000000e+00)
    let t394 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t394);
    // 536: min r3.w, r3.w, l(2.00000000e+00)
    let t395 = min(bitcast<f32>(r3i.w), 2.0);
    r3i.w = bitcast<i32>(t395);
    // 537: add r3.w, r3.w, l(-1.00000000e+00)
    let t396 = bitcast<f32>(r3i.w) + -1.0;
    r3i.w = bitcast<i32>(t396);
    // 538: mad r3.w, r3.w, l(2.50000000e-01), l(5.00000000e-01)
    let t397 = bitcast<f32>(r3i.w) * 0.25 + 0.5;
    r3i.w = bitcast<i32>(t397);
    // 539: mad r5.xyz, r3.w, r16.xyzx, r5.xyzx
    let t398 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r16.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t398.x);
    r5i.y = bitcast<i32>(t398.y);
    r5i.z = bitcast<i32>(t398.z);
    // 540: mul r3.w, r2.x, r2.x
    let t399 = bitcast<f32>(r2i.x) * bitcast<f32>(r2i.x);
    r3i.w = bitcast<i32>(t399);
    // 541: mul r2.x, r2.x, r3.w
    let t400 = bitcast<f32>(r2i.x) * bitcast<f32>(r3i.w);
    r2i.x = bitcast<i32>(t400);
    // 542: mul r2.x, r2.x, l(2.50000000e-01)
    let t401 = bitcast<f32>(r2i.x) * 0.25;
    r2i.x = bitcast<i32>(t401);
    // 543: min r9.x, r2.x, l(1.00000000e+00)
    let t402 = min(bitcast<f32>(r2i.x), 1.0);
    r9i.x = bitcast<i32>(t402);
    // 544: movc r2.x, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r2i.x = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 545: mul r9.xy, r2.x, r9.xyxx
    let t403 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r9i.x = bitcast<i32>(t403.x);
    r9i.y = bitcast<i32>(t403.y);
    // 546: mad r2.x, r4.z, l(6.70000017e-01), l(3.30000013e-01)
    let t404 = bitcast<f32>(r4i.z) * 0.67 + 0.33;
    r2i.x = bitcast<i32>(t404);
    // 547: mul r14.xz, r9.xxyx, r2.x
    let t405 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) * vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x));
    r14.x = t405.x;
    r14.z = t405.y;
    // 548: mad r9.xy, -r2.x, r9.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t406 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x))) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(1.0, 1.0);
    r9i.x = bitcast<i32>(t406.x);
    r9i.y = bitcast<i32>(t406.y);
    // 549: mad r16.xyz, r5.xyzx, r14.z, r9.y
    let t407 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r14.zzz + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y), bitcast<f32>(r9i.y));
    r16.x = t407.x;
    r16.y = t407.y;
    r16.z = t407.z;
    // 550: mad r9.xyw, r13.xyxz, r14.x, r9.x
    let t408 = r13.xyz * r14.xxx + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x));
    r9i.x = bitcast<i32>(t408.x);
    r9i.y = bitcast<i32>(t408.y);
    r9.w = t408.z;
    // 551: mul r9.xyw, r16.xyxz, r9.xyxw
    let t409 = r16.xyz * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r9i.x = bitcast<i32>(t409.x);
    r9i.y = bitcast<i32>(t409.y);
    r9.w = t409.z;
    // 552: add r2.x, -r14.w, l(1.00000000e+00)
    let t410 = (-r14.w) + 1.0;
    r2i.x = bitcast<i32>(t410);
    // 553: mad r12.xyz, r12.xyzx, r2.x, r14.w
    let t411 = r12.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) + r14.www;
    r12.x = t411.x;
    r12.y = t411.y;
    r12.z = t411.z;
    // 554: dp3 r2.x, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t412 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.x = bitcast<i32>(t412);
    // 555: add r14.xzw, -r12.xxyz, r2.x
    let t413 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x));
    r14.x = t413.x;
    r14.z = t413.y;
    r14.w = t413.z;
    // 556: mad_sat r12.xyz, r2.y, r14.xzwx, r12.xyzx
    let t414 = saturate(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * r14.xzw + r12.xyz);
    r12.x = t414.x;
    r12.y = t414.y;
    r12.z = t414.z;
    // 557: max r2.x, r4.x, l(0.00000000e+00)
    let t415 = max(bitcast<f32>(r4i.x), 0.0);
    r2i.x = bitcast<i32>(t415);
    // 558: max r2.x, r4.y, r2.x
    let t416 = max(bitcast<f32>(r4i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t416);
    // 559: max r2.x, r4.y, r2.x
    let t417 = max(bitcast<f32>(r4i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t417);
    // 560: mad r2.y, r4.y, l(-6.99999988e-01), l(1.00000000e+00)
    let t418 = bitcast<f32>(r4i.y) * -0.7 + 1.0;
    r2i.y = bitcast<i32>(t418);
    // 561: mad r14.xz, r6.zzwz, l(-2.00000000e+00, 0.00000000e+00, -2.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 0.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t419 = r6.zw * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r14.x = t419.x;
    r14.z = t419.y;
    // 562: mul r6.zw, r6.zzzw, r6.zzzw
    let t420 = r6.zw * r6.zw;
    r6.z = t420.x;
    r6.w = t420.y;
    // 563: mul r6.zw, r6.zzzw, r14.xxxz
    let t421 = r6.zw * r14.xz;
    r6.z = t421.x;
    r6.w = t421.y;
    // 564: min r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t422 = min(r6.zw, vec2<f32>(1.0, 1.0));
    r6.z = t422.x;
    r6.w = t422.y;
    // 565: add r3.w, r2.x, r6.z
    let t423 = bitcast<f32>(r2i.x) + r6.z;
    r3i.w = bitcast<i32>(t423);
    // 566: min r2.x, r2.x, l(1.00000000e+00)
    let t424 = min(bitcast<f32>(r2i.x), 1.0);
    r2i.x = bitcast<i32>(t424);
    // 567: min r3.w, r3.w, l(1.00000000e+00)
    let t425 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t425);
    // 568: mul r4.y, r9.z, r3.w
    let t426 = bitcast<f32>(r9i.z) * bitcast<f32>(r3i.w);
    r4i.y = bitcast<i32>(t426);
    // 569: mad r3.w, r15.y, -r3.w, l(1.00000000e+00)
    let t427 = r15.y * (-bitcast<f32>(r3i.w)) + 1.0;
    r3i.w = bitcast<i32>(t427);
    // 570: min r2.y, r2.y, r3.w
    let t428 = min(bitcast<f32>(r2i.y), bitcast<f32>(r3i.w));
    r2i.y = bitcast<i32>(t428);
    // 571: mul r2.y, r9.z, r2.y
    let t429 = bitcast<f32>(r9i.z) * bitcast<f32>(r2i.y);
    r2i.y = bitcast<i32>(t429);
    // 572: mul r3.w, r4.z, r4.y
    let t430 = bitcast<f32>(r4i.z) * bitcast<f32>(r4i.y);
    r3i.w = bitcast<i32>(t430);
    // 573: mul r4.y, r3.w, l(7.50000000e-01)
    let t431 = bitcast<f32>(r3i.w) * 0.75;
    r4i.y = bitcast<i32>(t431);
    // 574: mad r3.w, -r3.w, l(7.50000000e-01), l(1.00000000e+00)
    let t432 = (-bitcast<f32>(r3i.w)) * 0.75 + 1.0;
    r3i.w = bitcast<i32>(t432);
    // 575: mad r12.xyz, r12.xyzx, r4.y, r3.w
    let t433 = r12.xyz * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r12.x = t433.x;
    r12.y = t433.y;
    r12.z = t433.z;
    // 576: mul r9.xyw, r9.xyxw, r12.xyxz
    let t434 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * r12.xyz;
    r9i.x = bitcast<i32>(t434.x);
    r9i.y = bitcast<i32>(t434.y);
    r9.w = t434.z;
    // 577: add r12.xyz, -r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t435 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t435.x;
    r12.y = t435.y;
    r12.z = t435.z;
    // 578: mad r5.xyz, r2.y, r12.xyzx, r5.xyzx
    let t436 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * r12.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t436.x);
    r5i.y = bitcast<i32>(t436.y);
    r5i.z = bitcast<i32>(t436.z);
    // 579: mul r5.xyz, r5.xyzx, r9.xywx
    let t437 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r5i.x = bitcast<i32>(t437.x);
    r5i.y = bitcast<i32>(t437.y);
    r5i.z = bitcast<i32>(t437.z);
    // 580: dp3 r2.y, r1.xyzx, r1.xyzx
    let t438 = dot(r1.xyz, r1.xyz);
    r2i.y = bitcast<i32>(t438);
    // 581: max r2.y, r2.y, l(1.17549435e-38)
    let t439 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t439);
    // 582: rsq r2.y, r2.y
    let t440 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t440);
    // 583: mul r1.xyz, r1.xyzx, r2.y
    let t441 = r1.xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y));
    r1.x = t441.x;
    r1.y = t441.y;
    r1.z = t441.z;
    // 584: dp3 r1.x, r3.xyzx, r1.xyzx
    r1.x = dot(r3.xyz, r1.xyz);
    // 585: mad r3.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t442 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r3.x = t442.x;
    r3.y = t442.y;
    r3.z = t442.z;
    // 586: max r3.xyz, r3.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t443 = max(r3.xyz, vec3<f32>(-0.15, -0.15, -0.15));
    r3.x = t443.x;
    r3.y = t443.y;
    r3.z = t443.z;
    // 587: min r3.xyz, r3.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t444 = min(r3.xyz, vec3<f32>(0.15, 0.15, 0.15));
    r3.x = t444.x;
    r3.y = t444.y;
    r3.z = t444.z;
    // 588: add r3.xyz, r3.xyzx, r7.xyzx
    let t445 = r3.xyz + r7.xyz;
    r3.x = t445.x;
    r3.y = t445.y;
    r3.z = t445.z;
    // 589: add r1.x, r1.x, l(3.00000000e+00)
    r1.x = r1.x + 3.0;
    // 590: mul_sat r1.x, r1.x, l(2.50000000e-01)
    r1.x = saturate(r1.x * 0.25);
    // 591: mad r1.xyz, r11.xyzx, r1.x, -r13.xyzx
    let t446 = r11.xyz * r1.xxx + (-r13.xyz);
    r1.x = t446.x;
    r1.y = t446.y;
    r1.z = t446.z;
    // 592: mad r1.xyz, r9.z, r1.xyzx, r13.xyzx
    let t447 = vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * r1.xyz + r13.xyz;
    r1.x = t447.x;
    r1.y = t447.y;
    r1.z = t447.z;
    // 593: mov_sat r9.xyw, r1.xyxz
    let t448 = saturate(r1.xyz);
    r9i.x = bitcast<i32>(t448.x);
    r9i.y = bitcast<i32>(t448.y);
    r9.w = t448.z;
    // 594: add r1.xyz, r1.xyzx, -r9.xywx
    let t449 = r1.xyz + (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w));
    r1.x = t449.x;
    r1.y = t449.y;
    r1.z = t449.z;
    // 595: mad r1.xyz, r6.w, r1.xyzx, r9.xywx
    let t450 = r6.www * r1.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r1.x = t450.x;
    r1.y = t450.y;
    r1.z = t450.z;
    // 596: mad r1.xyz, r15.xzwx, r14.y, r1.xyzx
    let t451 = r15.xzw * r14.yyy + r1.xyz;
    r1.x = t451.x;
    r1.y = t451.y;
    r1.z = t451.z;
    // 597: add r12.xyz, -r9.xywx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t452 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w)) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r12.x = t452.x;
    r12.y = t452.y;
    r12.z = t452.z;
    // 598: mad_sat r12.xyz, r0.y, r12.xyzx, r9.xywx
    let t453 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w));
    r12.x = t453.x;
    r12.y = t453.y;
    r12.z = t453.z;
    // 599: dp3 r0.y, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t454 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t454);
    // 600: add r14.xyz, -r12.xyzx, r0.y
    let t455 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r14.x = t455.x;
    r14.y = t455.y;
    r14.z = t455.z;
    // 601: min r0.y, r2.z, l(1.00000000e+00)
    let t456 = min(bitcast<f32>(r2i.z), 1.0);
    r0i.y = bitcast<i32>(t456);
    // 602: add r2.y, r2.z, l(-1.00000000e+00)
    let t457 = bitcast<f32>(r2i.z) + -1.0;
    r2i.y = bitcast<i32>(t457);
    // 603: mad r12.xyz, r0.y, r14.xyzx, r12.xyzx
    let t458 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r14.xyz + r12.xyz;
    r12.x = t458.x;
    r12.y = t458.y;
    r12.z = t458.z;
    // 604: add r12.xyz, r12.xyzx, r15.xzwx
    let t459 = r12.xyz + r15.xzw;
    r12.x = t459.x;
    r12.y = t459.y;
    r12.z = t459.z;
    // 605: max r0.y, r11.y, r11.x
    let t460 = max(r11.y, r11.x);
    r0i.y = bitcast<i32>(t460);
    // 606: max r0.y, r11.z, r0.y
    let t461 = max(r11.z, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t461);
    // 607: min r11.xy, r0.y, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t462 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), vec2<f32>(10.0, 7.0));
    r11.x = t462.x;
    r11.y = t462.y;
    // 608: add r0.y, r4.w, r11.y
    let t463 = bitcast<f32>(r4i.w) + r11.y;
    r0i.y = bitcast<i32>(t463);
    // 609: add r2.z, r11.x, l(-1.00000000e+00)
    let t464 = r11.x + -1.0;
    r2i.z = bitcast<i32>(t464);
    // 610: mul r3.w, r9.z, r4.w
    let t465 = bitcast<f32>(r9i.z) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t465);
    // 611: add r4.y, -r9.z, l(1.00000000e+00)
    let t466 = (-bitcast<f32>(r9i.z)) + 1.0;
    r4i.y = bitcast<i32>(t466);
    // 612: dp2 r4.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t467 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r4i.w = bitcast<i32>(t467);
    // 613: dp3 r5.w, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r5.w = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    // 614: mul_sat r3.w, r3.w, r5.w
    let t468 = saturate(bitcast<f32>(r3i.w) * r5.w);
    r3i.w = bitcast<i32>(t468);
    // 615: add r0.y, r0.y, r4.w
    let t469 = bitcast<f32>(r0i.y) + bitcast<f32>(r4i.w);
    r0i.y = bitcast<i32>(t469);
    // 616: add r0.y, r0.y, l(-8.00000012e-01)
    let t470 = bitcast<f32>(r0i.y) + -0.8;
    r0i.y = bitcast<i32>(t470);
    // 617: mad r0.y, r0.y, l(-1.61290333e-01), l(1.00000000e+00)
    let t471 = bitcast<f32>(r0i.y) * -0.16129033 + 1.0;
    r0i.y = bitcast<i32>(t471);
    // 618: max r0.y, r0.y, l(3.30000013e-01)
    let t472 = max(bitcast<f32>(r0i.y), 0.33);
    r0i.y = bitcast<i32>(t472);
    // 619: min r0.y, r0.y, l(1.00000000e+00)
    let t473 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t473);
    // 620: mul_sat r10.xyz, r0.y, r12.xyzx
    let t474 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz);
    r10.x = t474.x;
    r10.y = t474.y;
    r10.z = t474.z;
    // 621: add r11.xyz, -r10.xyzx, r13.xyzx
    let t475 = (-r10.xyz) + r13.xyz;
    r11.x = t475.x;
    r11.y = t475.y;
    r11.z = t475.z;
    // 622: mad r10.xyw, r3.w, r11.yzyx, r10.yzyx
    let t476 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r11.yzx + r10.yzx;
    r10.x = t476.x;
    r10.y = t476.y;
    r10.w = t476.z;
    // 623: ge r0.y, r10.x, r10.y
    r0i.y = select(i32(0i), i32(-1i), r10.x >= r10.y);
    // 624: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 625: mov r12.xy, r10.yxyy
    let t477 = r10.yx;
    r12.x = t477.x;
    r12.y = t477.y;
    // 626: add r13.xy, r10.xyxx, -r12.xyxx
    let t478 = r10.xy + (-r12.xy);
    r13.x = t478.x;
    r13.y = t478.y;
    // 627: mov r12.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t479 = vec2<f32>(-1.0, 0.6666667);
    r12.z = t479.x;
    r12.w = t479.y;
    // 628: mov r13.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t480 = vec2<f32>(1.0, -1.0);
    r13.z = t480.x;
    r13.w = t480.y;
    // 629: mad r12.xyzw, r0.y, r13.xyzw, r12.xyzw
    r12 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r13.xyzw + r12.xyzw;
    // 630: ge r0.y, r10.w, r12.x
    r0i.y = select(i32(0i), i32(-1i), r10.w >= r12.x);
    // 631: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 632: mov r10.xyz, r12.xywx
    let t481 = r12.xyw;
    r10.x = t481.x;
    r10.y = t481.y;
    r10.z = t481.z;
    // 633: mov r12.xyw, r10.wywx
    let t482 = r10.wyx;
    r12.x = t482.x;
    r12.y = t482.y;
    r12.w = t482.z;
    // 634: add r12.xyzw, -r10.xyzw, r12.xyzw
    r12 = (-r10.xyzw) + r12.xyzw;
    // 635: mad r10.xyzw, r0.y, r12.xyzw, r10.xyzw
    r10 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyzw + r10.xyzw;
    // 636: min r0.y, r10.y, r10.w
    let t483 = min(r10.y, r10.w);
    r0i.y = bitcast<i32>(t483);
    // 637: add r0.y, -r0.y, r10.x
    let t484 = (-bitcast<f32>(r0i.y)) + r10.x;
    r0i.y = bitcast<i32>(t484);
    // 638: mad r3.w, r0.y, l(6.00000000e+00), l(1.00000001e-10)
    let t485 = bitcast<f32>(r0i.y) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t485);
    // 639: add r4.w, -r10.y, r10.w
    let t486 = (-r10.y) + r10.w;
    r4i.w = bitcast<i32>(t486);
    // 640: div r3.w, r4.w, r3.w
    let t487 = bitcast<f32>(r4i.w) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t487);
    // 641: add r3.w, r3.w, r10.z
    let t488 = bitcast<f32>(r3i.w) + r10.z;
    r3i.w = bitcast<i32>(t488);
    // 642: add r10.yzw, |r3.w|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t489 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10.y = t489.x;
    r10.z = t489.y;
    r10.w = t489.z;
    // 643: frc r10.yzw, r10.yyzw
    let t490 = fract(r10.yzw);
    r10.y = t490.x;
    r10.z = t490.y;
    r10.w = t490.z;
    // 644: mad r10.yzw, r10.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t491 = r10.yzw * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10.y = t491.x;
    r10.z = t491.y;
    r10.w = t491.z;
    // 645: add_sat r10.yzw, |r10.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t492 = saturate(abs(r10.yzw) + vec3<f32>(-1.0, -1.0, -1.0));
    r10.y = t492.x;
    r10.z = t492.y;
    r10.w = t492.z;
    // 646: add r10.yzw, r10.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t493 = r10.yzw + vec3<f32>(-1.0, -1.0, -1.0);
    r10.y = t493.x;
    r10.z = t493.y;
    r10.w = t493.z;
    // 647: add r3.w, r10.x, l(1.00000001e-10)
    let t494 = r10.x + 1.0e-10;
    r3i.w = bitcast<i32>(t494);
    // 648: div r0.y, r0.y, r3.w
    let t495 = bitcast<f32>(r0i.y) / bitcast<f32>(r3i.w);
    r0i.y = bitcast<i32>(t495);
    // 649: mad r10.yzw, r0.y, r10.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t496 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.yzw + vec3<f32>(1.0, 1.0, 1.0);
    r10.y = t496.x;
    r10.z = t496.y;
    r10.w = t496.z;
    // 650: ge r0.y, r1.y, r1.z
    r0i.y = select(i32(0i), i32(-1i), r1.y >= r1.z);
    // 651: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 652: add r3.w, -r1.z, r1.y
    let t497 = (-r1.z) + r1.y;
    r3i.w = bitcast<i32>(t497);
    // 653: mad r0.y, r0.y, r3.w, r1.z
    let t498 = bitcast<f32>(r0i.y) * bitcast<f32>(r3i.w) + r1.z;
    r0i.y = bitcast<i32>(t498);
    // 654: ge r3.w, r1.x, r0.y
    r3i.w = select(i32(0i), i32(-1i), r1.x >= bitcast<f32>(r0i.y));
    // 655: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 656: add r4.w, -r0.y, r1.x
    let t499 = (-bitcast<f32>(r0i.y)) + r1.x;
    r4i.w = bitcast<i32>(t499);
    // 657: mad r0.y, r3.w, r4.w, r0.y
    let t500 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t500);
    // 658: min r0.y, r10.x, r0.y
    let t501 = min(r10.x, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t501);
    // 659: dp3 r3.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t502 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t502);
    // 660: add r11.xyz, -r1.xyzx, r3.w
    let t503 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r11.x = t503.x;
    r11.y = t503.y;
    r11.z = t503.z;
    // 661: mad r1.xyz, -r2.z, r11.xyzx, r1.xyzx
    let t504 = (-vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z))) * r11.xyz + r1.xyz;
    r1.x = t504.x;
    r1.y = t504.y;
    r1.z = t504.z;
    // 662: mad r10.xyz, r0.y, r10.yzwy, -r1.xyzx
    let t505 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.yzw + (-r1.xyz);
    r10.x = t505.x;
    r10.y = t505.y;
    r10.z = t505.z;
    // 663: mad_sat r0.y, r8.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t506 = saturate(bitcast<f32>(r8i.w) * -0.5 + 1.0);
    r0i.y = bitcast<i32>(t506);
    // 664: add_sat r2.z, r8.y, r8.y
    let t507 = saturate(bitcast<f32>(r8i.y) + bitcast<f32>(r8i.y));
    r2i.z = bitcast<i32>(t507);
    // 665: add r2.x, -r0.y, r2.x
    let t508 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r2i.x);
    r2i.x = bitcast<i32>(t508);
    // 666: mul r3.w, r2.y, l(5.00000000e-01)
    let t509 = bitcast<f32>(r2i.y) * 0.5;
    r3i.w = bitcast<i32>(t509);
    // 667: max r3.w, r3.w, l(0.00000000e+00)
    let t510 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t510);
    // 668: min r3.w, r3.w, l(5.00000000e-01)
    let t511 = min(bitcast<f32>(r3i.w), 0.5);
    r3i.w = bitcast<i32>(t511);
    // 669: mad_sat r0.y, r3.w, r2.x, r0.y
    let t512 = saturate(bitcast<f32>(r3i.w) * bitcast<f32>(r2i.x) + bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t512);
    // 670: mov_sat r2.x, r2.y
    let t513 = saturate(bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t513);
    // 671: add_sat r2.y, -r2.y, l(1.00000000e+00)
    let t514 = saturate((-bitcast<f32>(r2i.y)) + 1.0);
    r2i.y = bitcast<i32>(t514);
    // 672: max r2.y, r2.y, r6.w
    let t515 = max(bitcast<f32>(r2i.y), r6.w);
    r2i.y = bitcast<i32>(t515);
    // 673: mul r2.x, r2.x, r6.z
    let t516 = bitcast<f32>(r2i.x) * r6.z;
    r2i.x = bitcast<i32>(t516);
    // 674: max r3.w, r4.x, r6.z
    let t517 = max(bitcast<f32>(r4i.x), r6.z);
    r3i.w = bitcast<i32>(t517);
    // 675: max r0.y, r0.y, r2.x
    let t518 = max(bitcast<f32>(r0i.y), bitcast<f32>(r2i.x));
    r0i.y = bitcast<i32>(t518);
    // 676: mad r1.xyz, r0.y, r10.xyzx, r1.xyzx
    let t519 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.xyz + r1.xyz;
    r1.x = t519.x;
    r1.y = t519.y;
    r1.z = t519.z;
    // 677: mul r1.xyz, r1.xyzx, r5.xyzx
    let t520 = r1.xyz * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r1.x = t520.x;
    r1.y = t520.y;
    r1.z = t520.z;
    // 678: add r5.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    let t521 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r5i.x = bitcast<i32>(t521.x);
    r5i.y = bitcast<i32>(t521.y);
    r5i.z = bitcast<i32>(t521.z);
    r5.w = t521.w;
    // 679: dp3 r0.y, r5.yzwy, r5.yzwy
    let t522 = dot(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w), vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w));
    r0i.y = bitcast<i32>(t522);
    // 680: sqrt r0.y, r0.y
    let t523 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t523);
    // 681: mad r2.x, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t524 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r2i.x = bitcast<i32>(t524);
    // 682: div_sat r0.y, r5.x, r0.y
    let t525 = saturate(bitcast<f32>(r5i.x) / bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t525);
    // 683: add r4.xw, r0.y, l(-5.00007629e-01, 0.00000000e+00, 0.00000000e+00, -7.49996185e-01)
    let t526 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec2<f32>(-0.5000076, -0.7499962);
    r4i.x = bitcast<i32>(t526.x);
    r4i.w = bitcast<i32>(t526.y);
    // 684: mul r4.xw, r4.xxxw, l(4.00002337e+00, 0.00000000e+00, 0.00000000e+00, 3.99977875e+00)
    let t527 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r4i.x = bitcast<i32>(t527.x);
    r4i.w = bitcast<i32>(t527.y);
    // 685: max r0.y, r2.x, l(0.00000000e+00)
    let t528 = max(bitcast<f32>(r2i.x), 0.0);
    r0i.y = bitcast<i32>(t528);
    // 686: mul r2.x, r2.w, cb3[19].z
    let t529 = r2.w * m.ext[19].z;
    r2i.x = bitcast<i32>(t529);
    // 687: mul r2.x, r2.x, cb3[19].w
    let t530 = bitcast<f32>(r2i.x) * m.ext[19].w;
    r2i.x = bitcast<i32>(t530);
    // 688: sqrt r5.x, r2.x
    let t531 = sqrt(bitcast<f32>(r2i.x));
    r5i.x = bitcast<i32>(t531);
    // 689: mul_sat r2.x, r2.x, l(4.00000000e+00)
    let t532 = saturate(bitcast<f32>(r2i.x) * 4.0);
    r2i.x = bitcast<i32>(t532);
    // 690: mul r2.x, r2.x, cb3[18].x
    let t533 = bitcast<f32>(r2i.x) * m.ext[18].x;
    r2i.x = bitcast<i32>(t533);
    // 691: add_sat r5.x, r5.x, cb3[17].w
    let t534 = saturate(bitcast<f32>(r5i.x) + m.ext[17].w);
    r5i.x = bitcast<i32>(t534);
    // 692: mul r0.y, r0.y, r5.x
    let t535 = bitcast<f32>(r0i.y) * bitcast<f32>(r5i.x);
    r0i.y = bitcast<i32>(t535);
    // 693: mad r5.xy, r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r6.xyxx
    let t536 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.001, 0.001) + r6.xy;
    r5i.x = bitcast<i32>(t536.x);
    r5i.y = bitcast<i32>(t536.y);
    // 694: sample_b_indexable(texture2d) r5.x, r5.xyxx, t4.wxyz, s2, cb3[22].y
    let t537 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r5i.x = bitcast<i32>(t537);
    // 695: mul r10.x, r0.y, l(1.00000005e-03)
    r10.x = bitcast<f32>(r0i.y) * 0.001;
    // 696: mov r10.zw, -r10.x
    let t538 = (-r10.xx);
    r10.z = t538.x;
    r10.w = t538.y;
    // 697: mov r10.y, l(0)
    r10.y = 0.0;
    // 698: add r12.xyzw, r6.xyxy, r10.xzwy
    r12 = r6.xyxy + r10.xzwy;
    // 699: sample_b_indexable(texture2d) r5.y, r12.xyxx, t4.xwyz, s2, cb3[22].y
    let t539 = ac_sample_bias(main_tex, 0u, r12.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.y = bitcast<i32>(t539);
    // 700: sample_b_indexable(texture2d) r5.z, r12.zwzz, t4.xywz, s2, cb3[22].y
    let t540 = ac_sample_bias(main_tex, 0u, r12.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.z = bitcast<i32>(t540);
    // 701: max r5.x, r5.y, r5.x
    let t541 = max(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t541);
    // 702: add r12.xyzw, r6.xyxy, r10.xyyx
    r12 = r6.xyxy + r10.xyyx;
    // 703: mad r10.xyzw, r10.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r6.xyxy
    r10 = r10.yxxx * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r6.xyxy;
    // 704: sample_b_indexable(texture2d) r5.y, r12.xyxx, t4.xwyz, s2, cb3[22].y
    let t542 = ac_sample_bias(main_tex, 0u, r12.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.y = bitcast<i32>(t542);
    // 705: sample_b_indexable(texture2d) r5.w, r12.zwzz, t4.xyzw, s2, cb3[22].y
    r5.w = ac_sample_bias(main_tex, 0u, r12.zw, vec4<f32>(1.0), m.ext[22].y).w;
    // 706: max r5.y, r5.w, r5.y
    let t543 = max(r5.w, bitcast<f32>(r5i.y));
    r5i.y = bitcast<i32>(t543);
    // 707: max r5.x, r5.x, r5.y
    let t544 = max(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t544);
    // 708: mad r5.yw, -r0.y, l(0.00000000e+00, 1.00000005e-03, 0.00000000e+00, 1.00000005e-03), r6.xxxy
    let t545 = (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * vec2<f32>(0.001, 0.001) + r6.xy;
    r5i.y = bitcast<i32>(t545.x);
    r5.w = t545.y;
    // 709: add r0.y, r0.y, r0.y
    let t546 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t546);
    // 710: min r0.y, r0.y, l(1.00000000e+00)
    let t547 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t547);
    // 711: sample_l_indexable(texture2d) r6.x, r6.xyxx, t4.wxyz, s2, cb3[22].y
    r6.x = ac_sample_level(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[22].y).w;
    // 712: sample_b_indexable(texture2d) r5.y, r5.ywyy, t4.xwyz, s2, cb3[22].y
    let t548 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.y), r5.w), vec4<f32>(1.0), m.ext[22].y).w;
    r5i.y = bitcast<i32>(t548);
    // 713: sample_b_indexable(texture2d) r5.w, r10.zwzz, t4.xyzw, s2, cb3[22].y
    r5.w = ac_sample_bias(main_tex, 0u, r10.zw, vec4<f32>(1.0), m.ext[22].y).w;
    // 714: sample_b_indexable(texture2d) r6.y, r10.xyxx, t4.xwyz, s2, cb3[22].y
    r6.y = ac_sample_bias(main_tex, 0u, r10.xy, vec4<f32>(1.0), m.ext[22].y).w;
    // 715: max r5.z, r5.z, r6.y
    let t549 = max(bitcast<f32>(r5i.z), r6.y);
    r5i.z = bitcast<i32>(t549);
    // 716: max r5.y, r5.y, r5.w
    let t550 = max(bitcast<f32>(r5i.y), r5.w);
    r5i.y = bitcast<i32>(t550);
    // 717: max r5.y, r5.y, r5.z
    let t551 = max(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.y = bitcast<i32>(t551);
    // 718: max r5.x, r5.y, r5.x
    let t552 = max(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t552);
    // 719: max r5.x, r6.x, r5.x
    let t553 = max(r6.x, bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t553);
    // 720: add r5.x, r5.x, l(-3.00000012e-01)
    let t554 = bitcast<f32>(r5i.x) + -0.3;
    r5i.x = bitcast<i32>(t554);
    // 721: mul_sat r5.x, r5.x, l(2.50000000e+00)
    let t555 = saturate(bitcast<f32>(r5i.x) * 2.5);
    r5i.x = bitcast<i32>(t555);
    // 722: add r5.x, -r6.x, r5.x
    let t556 = (-r6.x) + bitcast<f32>(r5i.x);
    r5i.x = bitcast<i32>(t556);
    // 723: mad r0.y, r0.y, r5.x, r6.x
    let t557 = bitcast<f32>(r0i.y) * bitcast<f32>(r5i.x) + r6.x;
    r0i.y = bitcast<i32>(t557);
    // 724: add r0.y, -r11.w, r0.y
    let t558 = (-r11.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t558);
    // 725: mad r0.y, r2.x, r0.y, r11.w
    let t559 = bitcast<f32>(r2i.x) * bitcast<f32>(r0i.y) + r11.w;
    r0i.y = bitcast<i32>(t559);
    // 726: mov r5.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t560 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r5i.x = t560.x;
    r5i.z = t560.y;
    // 727: mov r5.y, cb0[21].x
    r5i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 728: mul r5.xyz, r5.xyzx, v1.xywx
    let t561 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * v1.xyw;
    r5i.x = bitcast<i32>(t561.x);
    r5i.y = bitcast<i32>(t561.y);
    r5i.z = bitcast<i32>(t561.z);
    // 729: mul r5.w, r5.y, l(5.00000000e-01)
    r5.w = bitcast<f32>(r5i.y) * 0.5;
    // 730: add r5.xy, r5.z, r5.xwxx
    let t562 = vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) + vec2<f32>(bitcast<f32>(r5i.x), r5.w);
    r5i.x = bitcast<i32>(t562.x);
    r5i.y = bitcast<i32>(t562.y);
    // 731: div r5.xy, r5.xyxx, v1.w
    let t563 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) / v1.ww;
    r5i.x = bitcast<i32>(t563.x);
    r5i.y = bitcast<i32>(t563.y);
    // 732: mad r2.x, -r5.y, cb0[22].y, cb0[22].y
    let t564 = (-bitcast<f32>(r5i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r2i.x = bitcast<i32>(t564);
    // 733: mul r5.xy, r5.xyxx, cb0[22].xyxx
    let t565 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r5i.x = bitcast<i32>(t565.x);
    r5i.y = bitcast<i32>(t565.y);
    // 734: lt r5.z, cb0[21].x, l(0.00000000e+00)
    r5i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 735: movc r2.x, r5.z, r2.x, r5.y
    r2i.x = select(r5i.y, r2i.x, (r5i.z != i32(0i)));
    // 736: mul r5.x, r5.x, l(2.50000000e-01)
    let t566 = bitcast<f32>(r5i.x) * 0.25;
    r5i.x = bitcast<i32>(t566);
    // 737: mul r2.x, r2.x, l(2.50000000e-01)
    let t567 = bitcast<f32>(r2i.x) * 0.25;
    r2i.x = bitcast<i32>(t567);
    // 738: ge r5.y, r2.x, -r2.x
    r5i.y = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= (-bitcast<f32>(r2i.x)));
    // 739: frc r2.x, |r2.x|
    let t568 = fract(abs(bitcast<f32>(r2i.x)));
    r2i.x = bitcast<i32>(t568);
    // 740: movc r2.x, r5.y, r2.x, -r2.x
    let t569 = select((-bitcast<f32>(r2i.x)), bitcast<f32>(r2i.x), (r5i.y != i32(0i)));
    r2i.x = bitcast<i32>(t569);
    // 741: mul r2.x, r2.x, l(4.00000000e+00)
    let t570 = bitcast<f32>(r2i.x) * 4.0;
    r2i.x = bitcast<i32>(t570);
    // 742: ftoi r2.x, r2.x
    r2i.x = i32(bitcast<f32>(r2i.x));
    // 743: ishl r2.x, r2.x, l(2)
    r2i.x = r2i.x << (bitcast<u32>(2i) & u32(31u));
    // 744: ge r5.y, r5.x, -r5.x
    r5i.y = select(i32(0i), i32(-1i), bitcast<f32>(r5i.x) >= (-bitcast<f32>(r5i.x)));
    // 745: frc r5.x, |r5.x|
    let t571 = fract(abs(bitcast<f32>(r5i.x)));
    r5i.x = bitcast<i32>(t571);
    // 746: movc r5.x, r5.y, r5.x, -r5.x
    let t572 = select((-bitcast<f32>(r5i.x)), bitcast<f32>(r5i.x), (r5i.y != i32(0i)));
    r5i.x = bitcast<i32>(t572);
    // 747: mul r5.x, r5.x, l(4.00000000e+00)
    let t573 = bitcast<f32>(r5i.x) * 4.0;
    r5i.x = bitcast<i32>(t573);
    // 748: ftoi r5.x, r5.x
    r5i.x = i32(bitcast<f32>(r5i.x));
    // 749: iadd r2.x, r2.x, r5.x
    r2i.x = r2i.x + r5i.x;
    // 750: mul r2.x, l(6.25000000e-02), icb[r2.x + 0].x
    let t574 = 0.0625 * ac_cloth_t_line_icb[r2i.x + 0].x;
    r2i.x = bitcast<i32>(t574);
    // 751: mul_sat r5.x, r0.y, l(1.00001001e+00)
    let t575 = saturate(bitcast<f32>(r0i.y) * 1.00001);
    r5i.x = bitcast<i32>(t575);
    // 752: ge r5.x, r5.x, r2.x
    r5i.x = select(i32(0i), i32(-1i), bitcast<f32>(r5i.x) >= bitcast<f32>(r2i.x));
    // 753: and r5.x, r5.x, l(1065353216)
    r5i.x = r5i.x & 1065353216i;
    // 754: add r5.x, -r0.y, r5.x
    let t576 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r5i.x);
    r5i.x = bitcast<i32>(t576);
    // 755: mad r5.x, cb3[16].y, r5.x, r0.y
    let t577 = m.ext[16].y * bitcast<f32>(r5i.x) + bitcast<f32>(r0i.y);
    r5i.x = bitcast<i32>(t577);
    // 756: min r0.y, r0.y, r5.x
    let t578 = min(bitcast<f32>(r0i.y), bitcast<f32>(r5i.x));
    r0i.y = bitcast<i32>(t578);
    // 757: mul r0.y, r0.y, cb3[18].y
    let t579 = bitcast<f32>(r0i.y) * m.ext[18].y;
    r0i.y = bitcast<i32>(t579);
    // 758: mul_sat r5.x, cb3[17].z, l(1.00001001e+00)
    let t580 = saturate(m.ext[17].z * 1.00001);
    r5i.x = bitcast<i32>(t580);
    // 759: ge r2.x, r5.x, r2.x
    r2i.x = select(i32(0i), i32(-1i), bitcast<f32>(r5i.x) >= bitcast<f32>(r2i.x));
    // 760: and r2.x, r2.x, l(1065353216)
    r2i.x = r2i.x & 1065353216i;
    // 761: min r0.y, r0.y, r2.x
    let t581 = min(bitcast<f32>(r0i.y), bitcast<f32>(r2i.x));
    r0i.y = bitcast<i32>(t581);
    // 762: mul r0.y, r0.y, cb3[16].w
    let t582 = bitcast<f32>(r0i.y) * m.ext[16].w;
    r0i.y = bitcast<i32>(t582);
    // 763: mul r2.x, cb3[19].w, cb3[19].z
    let t583 = m.ext[19].w * m.ext[19].z;
    r2i.x = bitcast<i32>(t583);
    // 764: mul r2.x, r2.w, r2.x
    let t584 = r2.w * bitcast<f32>(r2i.x);
    r2i.x = bitcast<i32>(t584);
    // 765: round_pi r2.x, r2.x
    let t585 = ceil(bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t585);
    // 766: mul r0.y, r0.y, r2.x
    let t586 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.x);
    r0i.y = bitcast<i32>(t586);
    // 767: mad r2.xw, v11.xxxy, cb3[8].xxxy, cb3[8].zzzw
    let t587 = v11.xy * m.ext[8].xy + m.ext[8].zw;
    r2i.x = bitcast<i32>(t587.x);
    r2.w = t587.y;
    // 768: mad r5.xy, v5.xyxx, cb3[8].xyxx, cb3[8].zwzz
    let t588 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r5i.x = bitcast<i32>(t588.x);
    r5i.y = bitcast<i32>(t588.y);
    // 769: add r2.xw, r2.xxxw, -r5.xxxy
    let t589 = vec2<f32>(bitcast<f32>(r2i.x), r2.w) + (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r2i.x = bitcast<i32>(t589.x);
    r2.w = t589.y;
    // 770: mad r2.xw, cb3[17].x, r2.xxxw, r5.xxxy
    let t590 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r2i.x), r2.w) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r2i.x = bitcast<i32>(t590.x);
    r2.w = t590.y;
    // 771: sample_indexable(texture2d) r5.xyz, r2.xwxx, t13.xyzw, s14
    let t591 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r2i.x), r2.w), vec4<f32>(0.0)).xyz;
    r5i.x = bitcast<i32>(t591.x);
    r5i.y = bitcast<i32>(t591.y);
    r5i.z = bitcast<i32>(t591.z);
    // 772: sample_indexable(texture2d) r6.xyz, r2.xwxx, t12.xyzw, s13
    let t592 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r2i.x), r2.w), vec4<f32>(0.0)).xyz;
    r6.x = t592.x;
    r6.y = t592.y;
    r6.z = t592.z;
    // 773: add r6.xyz, -r6.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t593 = (-r6.yzx) + vec3<f32>(2.0, 1.0, 1.0);
    r6.x = t593.x;
    r6.y = t593.y;
    r6.z = t593.z;
    // 774: add r5.xyz, -r5.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t594 = (-vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x), bitcast<f32>(r5i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t594.x);
    r5i.y = bitcast<i32>(t594.y);
    r5i.z = bitcast<i32>(t594.z);
    // 775: round_ne r2.x, cb3[15].w
    let t595 = round(m.ext[15].w);
    r2i.x = bitcast<i32>(t595);
    // 776: max r2.w, r5.x, r2.x
    r2.w = max(bitcast<f32>(r5i.x), bitcast<f32>(r2i.x));
    // 777: min r5.xy, r5.yzyy, r6.yzyy
    let t596 = min(vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r6.yz);
    r5i.x = bitcast<i32>(t596.x);
    r5i.y = bitcast<i32>(t596.y);
    // 778: max r2.x, r2.x, r5.x
    let t597 = max(bitcast<f32>(r2i.x), bitcast<f32>(r5i.x));
    r2i.x = bitcast<i32>(t597);
    // 779: add_sat r2.w, r2.w, l(-1.00000000e+00)
    r2.w = saturate(r2.w + -1.0);
    // 780: min r2.x, r2.w, r2.x
    let t598 = min(r2.w, bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t598);
    // 781: round_ne r2.w, cb3[18].z
    r2.w = round(m.ext[18].z);
    // 782: max r5.x, r6.x, r2.w
    let t599 = max(r6.x, r2.w);
    r5i.x = bitcast<i32>(t599);
    // 783: max r2.w, r5.y, r2.w
    r2.w = max(bitcast<f32>(r5i.y), r2.w);
    // 784: add_sat r5.x, r5.x, l(-1.00000000e+00)
    let t600 = saturate(bitcast<f32>(r5i.x) + -1.0);
    r5i.x = bitcast<i32>(t600);
    // 785: min r2.w, r2.w, r5.x
    r2.w = min(r2.w, bitcast<f32>(r5i.x));
    // 786: min r2.x, r2.w, r2.x
    let t601 = min(r2.w, bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t601);
    // 787: round_ne r2.x, r2.x
    let t602 = round(bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t602);
    // 788: mul r0.y, r0.y, r2.x
    let t603 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.x);
    r0i.y = bitcast<i32>(t603);
    // 789: add r2.x, v5.z, -cb0[21].y
    let t604 = v5.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r2i.x = bitcast<i32>(t604);
    // 790: add r2.x, r2.x, l(-5.00000000e+00)
    let t605 = bitcast<f32>(r2i.x) + -5.0;
    r2i.x = bitcast<i32>(t605);
    // 791: mul_sat r2.x, r2.x, l(1.00000001e-01)
    let t606 = saturate(bitcast<f32>(r2i.x) * 0.1);
    r2i.x = bitcast<i32>(t606);
    // 792: add r2.x, -r2.x, l(1.00000000e+00)
    let t607 = (-bitcast<f32>(r2i.x)) + 1.0;
    r2i.x = bitcast<i32>(t607);
    // 793: min o0.w, r0.y, r2.x
    let t608 = min(bitcast<f32>(r0i.y), bitcast<f32>(r2i.x));
    o0.w = t608;
    // 794: max r0.y, r4.y, r3.w
    let t609 = max(bitcast<f32>(r4i.y), bitcast<f32>(r3i.w));
    r0i.y = bitcast<i32>(t609);
    // 795: max r2.x, r4.w, l(0.00000000e+00)
    let t610 = max(bitcast<f32>(r4i.w), 0.0);
    r2i.x = bitcast<i32>(t610);
    // 796: mov_sat r4.x, r4.x
    let t611 = saturate(bitcast<f32>(r4i.x));
    r4i.x = bitcast<i32>(t611);
    // 797: mul r2.w, r4.x, l(5.00000000e-01)
    r2.w = bitcast<f32>(r4i.x) * 0.5;
    // 798: mad r4.x, -r4.x, l(5.00000000e-01), l(1.00000000e+00)
    let t612 = (-bitcast<f32>(r4i.x)) * 0.5 + 1.0;
    r4i.x = bitcast<i32>(t612);
    // 799: mad r2.x, r2.x, r4.x, r2.w
    let t613 = bitcast<f32>(r2i.x) * bitcast<f32>(r4i.x) + r2.w;
    r2i.x = bitcast<i32>(t613);
    // 800: add r2.w, r2.x, l(5.49999997e-02)
    r2.w = bitcast<f32>(r2i.x) + 0.055;
    // 801: mul r2.w, r2.w, l(9.47867334e-01)
    r2.w = r2.w * 0.94786733;
    // 802: log r2.w, r2.w
    r2.w = log2(r2.w);
    // 803: mul r2.w, r2.w, l(2.40000010e+00)
    r2.w = r2.w * 2.4;
    // 804: exp r2.w, r2.w
    r2.w = exp2(r2.w);
    // 805: mul r4.x, r2.x, l(7.73993805e-02)
    let t614 = bitcast<f32>(r2i.x) * 0.07739938;
    r4i.x = bitcast<i32>(t614);
    // 806: ge r2.x, l(4.04499993e-02), r2.x
    r2i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r2i.x));
    // 807: movc r2.x, r2.x, r4.x, r2.w
    r2i.x = select(bitcast<i32>(r2.w), r4i.x, (r2i.x != i32(0i)));
    // 808: mad r2.w, -r2.x, l(-5.00000000e-01), l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r2i.x)) * -0.5 + 1.0;
    // 809: dp3 r4.x, r3.xyzx, r3.xyzx
    let t615 = dot(r3.xyz, r3.xyz);
    r4i.x = bitcast<i32>(t615);
    // 810: max r4.x, r4.x, l(1.17549435e-38)
    let t616 = max(bitcast<f32>(r4i.x), 1.1754944e-38);
    r4i.x = bitcast<i32>(t616);
    // 811: rsq r4.x, r4.x
    let t617 = inverseSqrt(bitcast<f32>(r4i.x));
    r4i.x = bitcast<i32>(t617);
    // 812: mul r3.xyz, r3.xyzx, r4.x
    let t618 = r3.xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r3.x = t618.x;
    r3.y = t618.y;
    r3.z = t618.z;
    // 813: and r4.x, v12.x, l(1065353216)
    r4i.x = select(0i, -1i, front) & 1065353216i;
    // 814: mul r5.xyz, r4.x, v7.xyzx
    let t619 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * v7.xyz;
    r5i.x = bitcast<i32>(t619.x);
    r5i.y = bitcast<i32>(t619.y);
    r5i.z = bitcast<i32>(t619.z);
    // 815: dp3 r4.y, r5.xyzx, r5.xyzx
    let t620 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.y = bitcast<i32>(t620);
    // 816: rsq r4.y, r4.y
    let t621 = inverseSqrt(bitcast<f32>(r4i.y));
    r4i.y = bitcast<i32>(t621);
    // 817: mul r5.xzw, r4.y, r5.xxyz
    let t622 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t622.x);
    r5i.z = bitcast<i32>(t622.y);
    r5.w = t622.z;
    // 818: mad r4.y, r5.y, r4.y, l(1.00000000e+00)
    let t623 = bitcast<f32>(r5i.y) * bitcast<f32>(r4i.y) + 1.0;
    r4i.y = bitcast<i32>(t623);
    // 819: mul_sat r4.y, r4.y, l(5.00000000e-01)
    let t624 = saturate(bitcast<f32>(r4i.y) * 0.5);
    r4i.y = bitcast<i32>(t624);
    // 820: dp3 r3.x, r5.xzwx, r3.xyzx
    r3.x = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z), r5.w), r3.xyz);
    // 821: mul r5.xyz, r5.xzwx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t625 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z), r5.w) * vec3<f32>(1.0, -1.1, 1.0);
    r5i.x = bitcast<i32>(t625.x);
    r5i.y = bitcast<i32>(t625.y);
    r5i.z = bitcast<i32>(t625.z);
    // 822: dp3 r3.y, r5.xyzx, r7.xyzx
    r3.y = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r7.xyz);
    // 823: add r3.y, r3.y, l(6.00000024e-01)
    r3.y = r3.y + 0.6;
    // 824: mad_sat r3.y, r3.y, l(-4.16666651e+00), l(5.00000000e+00)
    r3.y = saturate(r3.y * -4.1666665 + 5.0);
    // 825: mad r3.z, -r2.x, l(-5.00000000e-01), r3.x
    r3.z = (-bitcast<f32>(r2i.x)) * -0.5 + r3.x;
    // 826: add_sat r3.x, r3.x, l(2.00000003e-01)
    r3.x = saturate(r3.x + 0.2);
    // 827: mad r2.x, r2.x, l(-5.00000000e-01), l(1.00000000e+00)
    let t626 = bitcast<f32>(r2i.x) * -0.5 + 1.0;
    r2i.x = bitcast<i32>(t626);
    // 828: div r2.w, r3.z, r2.w
    r2.w = r3.z / r2.w;
    // 829: mul r3.z, r2.w, l(7.69230783e-01)
    r3.z = r2.w * 0.7692308;
    // 830: add r2.w, r2.w, l(2.00000003e-01)
    r2.w = r2.w + 0.2;
    // 831: mul r2.w, r2.w, l(7.69230783e-01)
    r2.w = r2.w * 0.7692308;
    // 832: sample_indexable(texture2d) r2.w, r2.w, t11.xzwy, s12
    r2.w = textureSampleLevel(lamp_tex, ramp_samp, r2.ww, 0.0).y;
    // 833: mad_sat r2.w, r2.w, l(1.20000005e+00), l(-3.00000012e-01)
    r2.w = saturate(r2.w * 1.2 + -0.3);
    // 834: sample_indexable(texture2d) r3.z, r3.z, t11.xzyw, s12
    r3.z = textureSampleLevel(lamp_tex, ramp_samp, r3.zz, 0.0).y;
    // 835: mov_sat r3.z, r3.z
    r3.z = saturate(r3.z);
    // 836: add r3.z, -r2.w, r3.z
    r3.z = (-r2.w) + r3.z;
    // 837: mad r0.y, r0.y, r3.z, r2.w
    let t627 = bitcast<f32>(r0i.y) * r3.z + r2.w;
    r0i.y = bitcast<i32>(t627);
    // 838: add r2.w, -r3.w, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r3i.w)) + 1.0;
    // 839: max r2.w, r2.w, r4.y
    r2.w = max(r2.w, bitcast<f32>(r4i.y));
    // 840: mul r0.y, r0.y, r2.w
    let t628 = bitcast<f32>(r0i.y) * r2.w;
    r0i.y = bitcast<i32>(t628);
    // 841: mul r0.y, r3.y, r0.y
    let t629 = r3.y * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t629);
    // 842: mul r0.y, r2.z, r0.y
    let t630 = bitcast<f32>(r2i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t630);
    // 843: mad r2.z, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    let t631 = r8.x * 0.75 + 1.0;
    r2i.z = bitcast<i32>(t631);
    // 844: mul r2.w, r1.w, r0.y
    r2.w = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y);
    // 845: mul r2.z, r2.w, r2.z
    let t632 = r2.w * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t632);
    // 846: mul r0.y, r0.y, r2.z
    let t633 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.z);
    r0i.y = bitcast<i32>(t633);
    // 847: mul r0.y, r4.x, r0.y
    let t634 = bitcast<f32>(r4i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t634);
    // 848: mad r5.xyz, r9.xywx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t635 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r5i.x = bitcast<i32>(t635.x);
    r5i.y = bitcast<i32>(t635.y);
    r5i.z = bitcast<i32>(t635.z);
    // 849: dp3 r2.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t636 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t636);
    // 850: add r6.xyz, -r5.xyzx, r2.z
    let t637 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r6.x = t637.x;
    r6.y = t637.y;
    r6.z = t637.z;
    // 851: mad r5.xyz, r6.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r5.xyzx
    let t638 = r6.xyz * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t638.x);
    r5i.y = bitcast<i32>(t638.y);
    r5i.z = bitcast<i32>(t638.z);
    // 852: mad r6.xyz, r9.xywx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t639 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r6.x = t639.x;
    r6.y = t639.y;
    r6.z = t639.z;
    // 853: dp3 r2.z, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t640 = dot(r6.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t640);
    // 854: add r7.xyz, -r6.xyzx, r2.z
    let t641 = (-r6.xyz) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r7.x = t641.x;
    r7.y = t641.y;
    r7.z = t641.z;
    // 855: mad r6.xyz, r7.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r6.xyzx
    let t642 = r7.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r6.xyz;
    r6.x = t642.x;
    r6.y = t642.y;
    r6.z = t642.z;
    // 856: add r5.xyz, r5.xyzx, -r6.xyzx
    let t643 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + (-r6.xyz);
    r5i.x = bitcast<i32>(t643.x);
    r5i.y = bitcast<i32>(t643.y);
    r5i.z = bitcast<i32>(t643.z);
    // 857: mad r3.yzw, r3.w, r5.xxyz, r6.xxyz
    let t644 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + r6.xyz;
    r3.y = t644.x;
    r3.z = t644.y;
    r3i.w = bitcast<i32>(t644.z);
    // 858: mul r3.yzw, r0.y, r3.yyzw
    let t645 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t645.x;
    r3.z = t645.y;
    r3i.w = bitcast<i32>(t645.z);
    // 859: add r0.y, r4.z, l(5.00000000e-01)
    let t646 = bitcast<f32>(r4i.z) + 0.5;
    r0i.y = bitcast<i32>(t646);
    // 860: min r0.y, r0.y, l(1.00000000e+00)
    let t647 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t647);
    // 861: mul r3.yzw, r0.y, r3.yyzw
    let t648 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t648.x;
    r3.z = t648.y;
    r3i.w = bitcast<i32>(t648.z);
    // 862: add r5.xyz, -cb0[20].xyzx, cb1[3].xyzx
    let t649 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r5i.x = bitcast<i32>(t649.x);
    r5i.y = bitcast<i32>(t649.y);
    r5i.z = bitcast<i32>(t649.z);
    // 863: dp3 r0.y, r5.xyzx, r5.xyzx
    let t650 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r0i.y = bitcast<i32>(t650);
    // 864: sqrt r0.y, r0.y
    let t651 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t651);
    // 865: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t652 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t652);
    // 866: max r0.y, r0.y, l(0.00000000e+00)
    let t653 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t653);
    // 867: mul r3.yzw, r0.y, r3.yyzw
    let t654 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t654.x;
    r3.z = t654.y;
    r3i.w = bitcast<i32>(t654.z);
    // 868: mul r3.yzw, r2.y, r3.yyzw
    let t655 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t655.x;
    r3.z = t655.y;
    r3i.w = bitcast<i32>(t655.z);
    // 869: mul_sat r3.yzw, r3.yyzw, cb0[7].xxyz
    let t656 = saturate(vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w)) * ac_light_color().xyz);
    r3.y = t656.x;
    r3.z = t656.y;
    r3i.w = bitcast<i32>(t656.z);
    // 870: add r0.y, r2.x, r3.x
    let t657 = bitcast<f32>(r2i.x) + r3.x;
    r0i.y = bitcast<i32>(t657);
    // 871: add r2.x, r2.x, r2.x
    let t658 = bitcast<f32>(r2i.x) + bitcast<f32>(r2i.x);
    r2i.x = bitcast<i32>(t658);
    // 872: mul r0.y, r0.y, l(-4.00000006e-01)
    let t659 = bitcast<f32>(r0i.y) * -0.4;
    r0i.y = bitcast<i32>(t659);
    // 873: div r0.y, r0.y, r2.x
    let t660 = bitcast<f32>(r0i.y) / bitcast<f32>(r2i.x);
    r0i.y = bitcast<i32>(t660);
    // 874: add_sat r0.y, r0.y, l(4.00000006e-01)
    let t661 = saturate(bitcast<f32>(r0i.y) + 0.4);
    r0i.y = bitcast<i32>(t661);
    // 875: mul r0.y, r8.z, r0.y
    let t662 = r8.z * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t662);
    // 876: mul r0.y, r4.x, r0.y
    let t663 = bitcast<f32>(r4i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t663);
    // 877: mul r0.y, r4.z, r0.y
    let t664 = bitcast<f32>(r4i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t664);
    // 878: mul r0.y, r1.w, r0.y
    let t665 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t665);
    // 879: mad r1.w, r0.y, r2.y, l(-5.00000000e-01)
    let t666 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.y) + -0.5;
    r1i.w = bitcast<i32>(t666);
    // 880: mul r0.y, r2.y, r0.y
    let t667 = bitcast<f32>(r2i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t667);
    // 881: mad r1.w, -r1.w, l(2.00000000e+00), l(1.00000000e+00)
    let t668 = (-bitcast<f32>(r1i.w)) * 2.0 + 1.0;
    r1i.w = bitcast<i32>(t668);
    // 882: add r2.xyz, -r9.xywx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t669 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t669.x);
    r2i.y = bitcast<i32>(t669.y);
    r2i.z = bitcast<i32>(t669.z);
    // 883: mad r2.xyz, -r1.w, r2.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t670 = (-vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t670.x);
    r2i.y = bitcast<i32>(t670.y);
    r2i.z = bitcast<i32>(t670.z);
    // 884: lt r1.w, l(5.00000000e-01), r0.y
    r1i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r0i.y));
    // 885: add r0.y, r0.y, r0.y
    let t671 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t671);
    // 886: mul r4.xyz, r9.xywx, r0.y
    let t672 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r4i.x = bitcast<i32>(t672.x);
    r4i.y = bitcast<i32>(t672.y);
    r4i.z = bitcast<i32>(t672.z);
    // 887: movc_sat r2.xyz, r1.w, r2.xyzx, r4.xyzx
    let t673 = saturate(select(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), (r1i.www != vec3<i32>(0i))));
    r2i.x = bitcast<i32>(t673.x);
    r2i.y = bitcast<i32>(t673.y);
    r2i.z = bitcast<i32>(t673.z);
    // 888: mad r0.xyz, r0.xzwx, r1.xyzx, r2.xyzx
    let t674 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t674.x;
    r0i.y = bitcast<i32>(t674.y);
    r0i.z = bitcast<i32>(t674.z);
    // 889: add r0.xyz, r0.xyzx, r3.yzwy
    let t675 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r0.x = t675.x;
    r0i.y = bitcast<i32>(t675.y);
    r0i.z = bitcast<i32>(t675.z);
    // 890: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t676 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t676.x;
    r0i.y = bitcast<i32>(t676.y);
    r0i.z = bitcast<i32>(t676.z);
    // 891: min r0.xyz, r0.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00)
    let t677 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.98, 0.98, 0.98));
    r0.x = t677.x;
    r0i.y = bitcast<i32>(t677.y);
    r0i.z = bitcast<i32>(t677.z);
    // 892: add r1.xyz, -r0.xyzx, cb3[14].xyzx
    let t678 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[14].xyz;
    r1.x = t678.x;
    r1.y = t678.y;
    r1.z = t678.z;
    // 893: mad r0.w, cb3[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t679 = m.ext[15].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t679);
    // 894: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t680 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0.x = t680.x;
    r0i.y = bitcast<i32>(t680.y);
    r0i.z = bitcast<i32>(t680.z);
    // 895: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t681 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t681.x;
    r0i.y = bitcast<i32>(t681.y);
    r0i.z = bitcast<i32>(t681.z);
    // 896: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t682 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0.x = t682.x;
    r0i.y = bitcast<i32>(t682.y);
    r0i.z = bitcast<i32>(t682.z);
    // 897: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t683 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1.x = t683.x;
    r1.y = t683.y;
    r1.z = t683.z;
    // 898: mul r2.xyz, r0.xyzx, r1.xyzx
    let t684 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.xyz;
    r2i.x = bitcast<i32>(t684.x);
    r2i.y = bitcast<i32>(t684.y);
    r2i.z = bitcast<i32>(t684.z);
    // 899: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t685 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * r1.xyz + vec4<f32>(0.0).xyz;
    r0.x = t685.x;
    r0i.y = bitcast<i32>(t685.y);
    r0i.z = bitcast<i32>(t685.z);
    // 900: mov_sat r0.w, cb0[58].x
    let t686 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t686);
    // 901: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t687 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t687.x;
    o0.y = t687.y;
    o0.z = t687.z;
    // 902: ret
    return o0;
}

// AC/cloth, pass ShadowCaster, pixel program.
const ac_cloth_t_cut_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_t_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    var r3 = vec4<f32>(0.0);
    var r3i = vec4<i32>(0i);
    // 36: add r0.xyz, cb0[20].xyzx, -cb1[3].xyzx
    let t1 = vec4<f32>(g.eye.xyz, 0.0).xyz + (-ac_object_to_world(3).xyz);
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    r0i.z = bitcast<i32>(t1.z);
    // 37: dp3 r0.x, r0.xyzx, r0.xyzx
    let t2 = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)));
    r0i.x = bitcast<i32>(t2);
    // 38: sqrt r0.x, r0.x
    let t3 = sqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t3);
    // 39: mad r0.x, r0.x, l(-6.66666701e-02), l(1.00000000e+00)
    let t4 = bitcast<f32>(r0i.x) * -0.06666667 + 1.0;
    r0i.x = bitcast<i32>(t4);
    // 40: max r0.x, r0.x, l(0.00000000e+00)
    let t5 = max(bitcast<f32>(r0i.x), 0.0);
    r0i.x = bitcast<i32>(t5);
    // 41: mad r0.yz, v2.xxyx, cb2[13].xxyx, cb2[13].zzwz
    let t6 = v2.xy * m.ext[13].xy + m.ext[13].zw;
    r0i.y = bitcast<i32>(t6.x);
    r0i.z = bitcast<i32>(t6.y);
    // 42: sample_indexable(texture2d) r0.w, r0.yzyy, t3.xywz, s3
    let t7 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).z;
    r0i.w = bitcast<i32>(t7);
    // 43: add r0.w, -r0.w, l(1.00000000e+00)
    let t8 = (-bitcast<f32>(r0i.w)) + 1.0;
    r0i.w = bitcast<i32>(t8);
    // 44: mul r0.w, r0.w, cb2[19].z
    let t9 = bitcast<f32>(r0i.w) * m.ext[19].z;
    r0i.w = bitcast<i32>(t9);
    // 45: mul r0.w, r0.w, cb2[19].w
    let t10 = bitcast<f32>(r0i.w) * m.ext[19].w;
    r0i.w = bitcast<i32>(t10);
    // 46: sqrt r1.x, r0.w
    let t11 = sqrt(bitcast<f32>(r0i.w));
    r1i.x = bitcast<i32>(t11);
    // 47: mul_sat r0.w, r0.w, l(4.00000000e+00)
    let t12 = saturate(bitcast<f32>(r0i.w) * 4.0);
    r0i.w = bitcast<i32>(t12);
    // 48: mul r0.w, r0.w, cb2[18].x
    let t13 = bitcast<f32>(r0i.w) * m.ext[18].x;
    r0i.w = bitcast<i32>(t13);
    // 49: add_sat r1.x, r1.x, cb2[17].w
    let t14 = saturate(bitcast<f32>(r1i.x) + m.ext[17].w);
    r1i.x = bitcast<i32>(t14);
    // 50: mul r0.x, r0.x, r1.x
    let t15 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    r0i.x = bitcast<i32>(t15);
    // 51: mad r1.xy, r0.x, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r0.yzyy
    let t16 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec2<f32>(0.001, 0.001) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1i.x = bitcast<i32>(t16.x);
    r1i.y = bitcast<i32>(t16.y);
    // 52: sample_b_indexable(texture2d) r1.x, r1.xyxx, t2.wxyz, s2, cb2[22].y
    let t17 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.x = bitcast<i32>(t17);
    // 53: mul r2.x, r0.x, l(1.00000005e-03)
    r2.x = bitcast<f32>(r0i.x) * 0.001;
    // 54: mov r2.zw, -r2.x
    let t18 = (-r2.xx);
    r2.z = t18.x;
    r2.w = t18.y;
    // 55: mov r2.y, l(0)
    r2.y = 0.0;
    // 56: add r3.xyzw, r0.yzyz, r2.xzwy
    r3 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r2.xzwy;
    // 57: sample_b_indexable(texture2d) r1.y, r3.xyxx, t2.xwyz, s2, cb2[22].y
    let t19 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t19);
    // 58: sample_b_indexable(texture2d) r1.z, r3.zwzz, t2.xywz, s2, cb2[22].y
    r1.z = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[22].y).w;
    // 59: max r1.x, r1.y, r1.x
    let t20 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t20);
    // 60: add r3.xyzw, r0.yzyz, r2.xyyx
    r3 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r2.xyyx;
    // 61: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r0.yzyz
    r2 = r2.yxxx * vec4<f32>(1.0, -1.0, -1.0, 1.0) + vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    // 62: sample_b_indexable(texture2d) r1.y, r3.xyxx, t2.xwyz, s2, cb2[22].y
    let t21 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t21);
    // 63: sample_b_indexable(texture2d) r1.w, r3.zwzz, t2.xyzw, s2, cb2[22].y
    r1.w = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[22].y).w;
    // 64: max r1.y, r1.w, r1.y
    let t22 = max(r1.w, bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t22);
    // 65: max r1.x, r1.x, r1.y
    let t23 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t23);
    // 66: mad r1.yw, -r0.x, l(0.00000000e+00, 1.00000005e-03, 0.00000000e+00, 1.00000005e-03), r0.yyyz
    let t24 = (-vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x))) * vec2<f32>(0.001, 0.001) + vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r1i.y = bitcast<i32>(t24.x);
    r1.w = t24.y;
    // 67: add r0.x, r0.x, r0.x
    let t25 = bitcast<f32>(r0i.x) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t25);
    // 68: min r0.x, r0.x, l(1.00000000e+00)
    let t26 = min(bitcast<f32>(r0i.x), 1.0);
    r0i.x = bitcast<i32>(t26);
    // 69: sample_b_indexable(texture2d) r1.y, r1.ywyy, t2.xwyz, s2, cb2[22].y
    let t27 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.y), r1.w), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t27);
    // 70: sample_b_indexable(texture2d) r1.w, r2.zwzz, t2.xyzw, s2, cb2[22].y
    r1.w = ac_sample_bias(main_tex, 0u, r2.zw, vec4<f32>(1.0), m.ext[22].y).w;
    // 71: sample_b_indexable(texture2d) r2.x, r2.xyxx, t2.wxyz, s2, cb2[22].y
    r2.x = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[22].y).w;
    // 72: max r1.z, r1.z, r2.x
    r1.z = max(r1.z, r2.x);
    // 73: max r1.y, r1.y, r1.w
    let t28 = max(bitcast<f32>(r1i.y), r1.w);
    r1i.y = bitcast<i32>(t28);
    // 74: max r1.y, r1.y, r1.z
    let t29 = max(bitcast<f32>(r1i.y), r1.z);
    r1i.y = bitcast<i32>(t29);
    // 75: max r1.x, r1.y, r1.x
    let t30 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t30);
    // 76: sample_l_indexable(texture2d) r1.y, r0.yzyy, t2.xwyz, s2, cb2[22].y
    let t31 = ac_sample_level(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t31);
    // 77: sample_b_indexable(texture2d) r0.y, r0.yzyy, t2.xwyz, s2, cb2[22].y
    let t32 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(1.0), m.ext[22].y).w;
    r0i.y = bitcast<i32>(t32);
    // 78: max r0.z, r1.y, r1.x
    let t33 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t33);
    // 79: add r0.z, r0.z, l(-3.00000012e-01)
    let t34 = bitcast<f32>(r0i.z) + -0.3;
    r0i.z = bitcast<i32>(t34);
    // 80: mul_sat r0.z, r0.z, l(2.50000000e+00)
    let t35 = saturate(bitcast<f32>(r0i.z) * 2.5);
    r0i.z = bitcast<i32>(t35);
    // 81: add r0.z, -r1.y, r0.z
    let t36 = (-bitcast<f32>(r1i.y)) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t36);
    // 82: mad r0.x, r0.x, r0.z, r1.y
    let t37 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.z) + bitcast<f32>(r1i.y);
    r0i.x = bitcast<i32>(t37);
    // 83: add r0.x, -r0.y, r0.x
    let t38 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t38);
    // 84: mad r0.x, r0.w, r0.x, r0.y
    let t39 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.y);
    r0i.x = bitcast<i32>(t39);
    // 85: mul_sat r0.y, r0.x, l(1.00001001e+00)
    let t40 = saturate(bitcast<f32>(r0i.x) * 1.00001);
    r0i.y = bitcast<i32>(t40);
    // 86: mul r1.xyz, v1.ywxy, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t41 = v1.ywx * vec3<f32>(0.5, 0.5, 0.5);
    r1i.x = bitcast<i32>(t41.x);
    r1i.y = bitcast<i32>(t41.y);
    r1.z = t41.z;
    // 87: mul r1.w, r1.x, cb0[21].x
    r1.w = bitcast<f32>(r1i.x) * vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    // 88: add r0.zw, r1.y, r1.zzzw
    let t42 = vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.y)) + r1.zw;
    r0i.z = bitcast<i32>(t42.x);
    r0i.w = bitcast<i32>(t42.y);
    // 89: div r0.zw, r0.zzzw, v1.w
    let t43 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) / v1.ww;
    r0i.z = bitcast<i32>(t43.x);
    r0i.w = bitcast<i32>(t43.y);
    // 90: mad r1.x, -r0.w, cb0[22].y, cb0[22].y
    let t44 = (-bitcast<f32>(r0i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.x = bitcast<i32>(t44);
    // 91: mul r0.zw, r0.zzzw, cb0[22].xxxy
    let t45 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.z = bitcast<i32>(t45.x);
    r0i.w = bitcast<i32>(t45.y);
    // 92: lt r1.y, cb0[21].x, l(0.00000000e+00)
    r1i.y = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 93: movc r0.w, r1.y, r1.x, r0.w
    r0i.w = select(r0i.w, r1i.x, (r1i.y != i32(0i)));
    // 94: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.50000000e-01, 2.50000000e-01)
    let t46 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.25, 0.25);
    r0i.z = bitcast<i32>(t46.x);
    r0i.w = bitcast<i32>(t46.y);
    // 95: ge r1.x, r0.w, -r0.w
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= (-bitcast<f32>(r0i.w)));
    // 96: frc r0.w, |r0.w|
    let t47 = fract(abs(bitcast<f32>(r0i.w)));
    r0i.w = bitcast<i32>(t47);
    // 97: movc r0.w, r1.x, r0.w, -r0.w
    let t48 = select((-bitcast<f32>(r0i.w)), bitcast<f32>(r0i.w), (r1i.x != i32(0i)));
    r0i.w = bitcast<i32>(t48);
    // 98: mul r0.w, r0.w, l(4.00000000e+00)
    let t49 = bitcast<f32>(r0i.w) * 4.0;
    r0i.w = bitcast<i32>(t49);
    // 99: ftoi r0.w, r0.w
    r0i.w = i32(bitcast<f32>(r0i.w));
    // 100: ishl r0.w, r0.w, l(2)
    r0i.w = r0i.w << (bitcast<u32>(2i) & u32(31u));
    // 101: ge r1.x, r0.z, -r0.z
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= (-bitcast<f32>(r0i.z)));
    // 102: frc r0.z, |r0.z|
    let t50 = fract(abs(bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t50);
    // 103: movc r0.z, r1.x, r0.z, -r0.z
    let t51 = select((-bitcast<f32>(r0i.z)), bitcast<f32>(r0i.z), (r1i.x != i32(0i)));
    r0i.z = bitcast<i32>(t51);
    // 104: mul r0.z, r0.z, l(4.00000000e+00)
    let t52 = bitcast<f32>(r0i.z) * 4.0;
    r0i.z = bitcast<i32>(t52);
    // 105: ftoi r0.z, r0.z
    r0i.z = i32(bitcast<f32>(r0i.z));
    // 106: iadd r0.z, r0.z, r0.w
    r0i.z = r0i.z + r0i.w;
    // 107: mul r0.z, l(6.25000000e-02), icb[r0.z + 0].x
    let t53 = 0.0625 * ac_cloth_t_cut_icb[r0i.z + 0].x;
    r0i.z = bitcast<i32>(t53);
    // 108: ge r0.y, r0.y, r0.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.z));
    // 109: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 110: add r0.y, -r0.x, r0.y
    let t54 = (-bitcast<f32>(r0i.x)) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t54);
    // 111: mad r0.y, cb2[16].y, r0.y, r0.x
    let t55 = m.ext[16].y * bitcast<f32>(r0i.y) + bitcast<f32>(r0i.x);
    r0i.y = bitcast<i32>(t55);
    // 112: min r0.x, r0.y, r0.x
    let t56 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t56);
    // 113: mul r0.x, r0.x, cb2[18].y
    let t57 = bitcast<f32>(r0i.x) * m.ext[18].y;
    r0i.x = bitcast<i32>(t57);
    // 114: mul_sat r0.y, cb2[17].z, l(1.00001001e+00)
    let t58 = saturate(m.ext[17].z * 1.00001);
    r0i.y = bitcast<i32>(t58);
    // 115: ge r0.y, r0.y, r0.z
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.z));
    // 116: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 117: min r0.x, r0.x, r0.y
    let t59 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t59);
    // 118: add r0.y, r0.x, l(-8.99999961e-03)
    let t60 = bitcast<f32>(r0i.x) + -0.009;
    r0i.y = bitcast<i32>(t60);
    // 119: round_pi r0.y, r0.y
    let t61 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t61);
    // 120: min r0.x, r0.y, r0.x
    let t62 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t62);
    // 121: mad r1.xyzw, v2.xyzw, cb2[8].xyxy, cb2[8].zwzw
    let t63 = v2.xyzw * m.ext[8].xyxy + m.ext[8].zwzw;
    r1i.x = bitcast<i32>(t63.x);
    r1i.y = bitcast<i32>(t63.y);
    r1.z = t63.z;
    r1.w = t63.w;
    // 122: add r0.yz, -r1.xxyx, r1.zzwz
    let t64 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + r1.zw;
    r0i.y = bitcast<i32>(t64.x);
    r0i.z = bitcast<i32>(t64.y);
    // 123: mad r0.yz, cb2[17].x, r0.yyzy, r1.xxyx
    let t65 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r0i.y = bitcast<i32>(t65.x);
    r0i.z = bitcast<i32>(t65.y);
    // 124: sample_indexable(texture2d) r1.xyz, r0.yzyy, t1.xyzw, s1
    let t66 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t66.x);
    r1i.y = bitcast<i32>(t66.y);
    r1.z = t66.z;
    // 125: sample_indexable(texture2d) r0.yzw, r0.yzyy, t0.wxyz, s0
    let t67 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t67.x);
    r0i.z = bitcast<i32>(t67.y);
    r0i.w = bitcast<i32>(t67.z);
    // 126: add r0.yzw, -r0.zzwy, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t68 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.y))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t68.x);
    r0i.z = bitcast<i32>(t68.y);
    r0i.w = bitcast<i32>(t68.z);
    // 127: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t69 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), r1.z)) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t69.x);
    r1i.y = bitcast<i32>(t69.y);
    r1.z = t69.z;
    // 128: round_ne r1.w, cb2[15].w
    r1.w = round(m.ext[15].w);
    // 129: max r1.x, r1.x, r1.w
    let t70 = max(bitcast<f32>(r1i.x), r1.w);
    r1i.x = bitcast<i32>(t70);
    // 130: min r0.zw, r0.zzzw, r1.yyyz
    let t71 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.y), r1.z));
    r0i.z = bitcast<i32>(t71.x);
    r0i.w = bitcast<i32>(t71.y);
    // 131: max r0.z, r0.z, r1.w
    let t72 = max(bitcast<f32>(r0i.z), r1.w);
    r0i.z = bitcast<i32>(t72);
    // 132: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t73 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t73);
    // 133: min r0.z, r0.z, r1.x
    let t74 = min(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t74);
    // 134: round_ne r1.x, cb2[18].z
    let t75 = round(m.ext[18].z);
    r1i.x = bitcast<i32>(t75);
    // 135: max r0.yw, r0.yyyw, r1.x
    let t76 = max(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r0i.y = bitcast<i32>(t76.x);
    r0i.w = bitcast<i32>(t76.y);
    // 136: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t77 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t77);
    // 137: min r0.y, r0.y, r0.w
    let t78 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t78);
    // 138: min r0.y, r0.y, r0.z
    let t79 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t79);
    // 139: round_ne r0.y, r0.y
    let t80 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t80);
    // 140: max r0.z, cb2[16].z, l(1.09999999e-02)
    let t81 = max(m.ext[16].z, 0.011);
    r0i.z = bitcast<i32>(t81);
    // 141: min r0.z, r0.z, l(1.00000000e+00)
    let t82 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t82);
    // 142: mad r0.x, r0.y, r0.x, -r0.z
    let t83 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x) + (-bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t83);
    // 143: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 144: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 145: mov o0.xyzw, l(0, 0, 0, 0)
    o0 = vec4<f32>(0.0, 0.0, 0.0, 0.0);
    // 146: ret
    return o0;
}

// What casts no shadow.
fn ac_cut(i: VsOut) {
    _ = ac_cloth_t_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_cloth_t_line(i, false, ac_main_shadow(i));
}
