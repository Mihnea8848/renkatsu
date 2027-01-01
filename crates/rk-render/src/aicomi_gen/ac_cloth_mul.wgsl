// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/cloth, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_cloth_mul_icb = array<vec4<f32>, 19>(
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
fn ac_cloth_mul(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r8i.y = bitcast<i32>(t37.y);
    // 113: mul r7.xz, r7.xxzx, r7.xxzx
    let t38 = r7.xz * r7.xz;
    r7.x = t38.x;
    r7.z = t38.y;
    // 114: add_sat r8.zw, cb4[20].zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t39 = saturate(m.ext[20].zw + vec2<f32>(-1.0, -1.0));
    r8.z = t39.x;
    r8i.w = bitcast<i32>(t39.y);
    // 115: mul r7.xz, r7.xxzx, r8.xxyx
    let t40 = r7.xz * vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y));
    r7.x = t40.x;
    r7.z = t40.y;
    // 116: mad r8.xy, v5.xyxx, cb4[9].xyxx, cb4[9].zwzz
    let t41 = v5.xy * m.ext[9].xy + m.ext[9].zw;
    r8i.x = bitcast<i32>(t41.x);
    r8i.y = bitcast<i32>(t41.y);
    // 117: sample_indexable(texture2d) r9.xyz, r8.xyxx, t2.xyzw, s4
    let t42 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), vec4<f32>(0.0)).xyz;
    r9i.x = bitcast<i32>(t42.x);
    r9i.y = bitcast<i32>(t42.y);
    r9i.z = bitcast<i32>(t42.z);
    // 118: max r10.xyz, r9.zzyz, r9.yxxy
    let t43 = max(vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.y)), vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x)));
    r10.x = t43.x;
    r10.y = t43.y;
    r10.z = t43.z;
    // 119: add_sat r10.xyz, r9.xyzx, -r10.xyzx
    let t44 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + (-r10.xyz));
    r10.x = t44.x;
    r10.y = t44.y;
    r10.z = t44.z;
    // 120: add_sat r11.xyz, cb4[21].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t45 = saturate(m.ext[21].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r11.x = t45.x;
    r11.y = t45.y;
    r11.z = t45.z;
    // 121: min r8.xy, r9.yzyy, r9.xyxx
    let t46 = min(vec2<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)));
    r8i.x = bitcast<i32>(t46.x);
    r8i.y = bitcast<i32>(t46.y);
    // 122: add r8.xy, r8.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t47 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) + vec2<f32>(-0.1, -0.1);
    r8i.x = bitcast<i32>(t47.x);
    r8i.y = bitcast<i32>(t47.y);
    // 123: mul_sat r8.xy, r8.xyxx, l(1.11111116e+00, 1.11111116e+00, 0.00000000e+00, 0.00000000e+00)
    let t48 = saturate(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * vec2<f32>(1.1111112, 1.1111112));
    r8i.x = bitcast<i32>(t48.x);
    r8i.y = bitcast<i32>(t48.y);
    // 124: mul r8.zw, r8.zzzw, r7.x
    let t49 = vec2<f32>(r8.z, bitcast<f32>(r8i.w)) * r7.xx;
    r8.z = t49.x;
    r8i.w = bitcast<i32>(t49.y);
    // 125: mul r9.xy, r7.z, cb4[20].zwzz
    let t50 = r7.zz * m.ext[20].zw;
    r9i.x = bitcast<i32>(t50.x);
    r9i.y = bitcast<i32>(t50.y);
    // 126: max r8.zw, r8.zzzw, r9.xxxy
    let t51 = max(vec2<f32>(r8.z, bitcast<f32>(r8i.w)), vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)));
    r8.z = t51.x;
    r8i.w = bitcast<i32>(t51.y);
    // 127: min r8.zw, r10.xxxy, r8.zzzw
    let t52 = min(r10.xy, vec2<f32>(r8.z, bitcast<f32>(r8i.w)));
    r8.z = t52.x;
    r8i.w = bitcast<i32>(t52.y);
    // 128: add r2.w, r8.w, r8.z
    let t53 = bitcast<f32>(r8i.w) + r8.z;
    r2i.w = bitcast<i32>(t53);
    // 129: mul r9.xyz, r7.x, r11.xyzx
    let t54 = r7.xxx * r11.xyz;
    r9i.x = bitcast<i32>(t54.x);
    r9i.y = bitcast<i32>(t54.y);
    r9i.z = bitcast<i32>(t54.z);
    // 130: mul r7.xzw, r7.z, cb4[21].xxyz
    let t55 = r7.zzz * m.ext[21].xyz;
    r7.x = t55.x;
    r7.z = t55.y;
    r7.w = t55.z;
    // 131: max r7.xzw, r7.xxzw, r9.xxyz
    let t56 = max(r7.xzw, vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r7.x = t56.x;
    r7.z = t56.y;
    r7.w = t56.z;
    // 132: min r3.w, r10.z, r7.x
    r3.w = min(r10.z, r7.x);
    // 133: add r2.w, r2.w, r3.w
    let t57 = bitcast<f32>(r2i.w) + r3.w;
    r2i.w = bitcast<i32>(t57);
    // 134: min r7.xz, r8.xxyx, r7.zzwz
    let t58 = min(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), r7.zw);
    r7.x = t58.x;
    r7.z = t58.y;
    // 135: add r2.w, r2.w, r7.x
    let t59 = bitcast<f32>(r2i.w) + r7.x;
    r2i.w = bitcast<i32>(t59);
    // 136: add r2.w, r7.z, r2.w
    let t60 = r7.z + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t60);
    // 137: min r2.w, r2.w, l(1.00000000e+00)
    let t61 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t61);
    // 138: mad r3.w, r2.w, l(2.00000000e+00), l(-3.00000012e-01)
    r3.w = bitcast<f32>(r2i.w) * 2.0 + -0.3;
    // 139: add r6.zw, r6.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t62 = r6.xy + vec2<f32>(0.0125, 0.0125);
    r6.z = t62.x;
    r6.w = t62.y;
    // 140: sample_indexable(texture2d) r4.w, r6.zyzz, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r6.zy, vec4<f32>(0.0)).y;
    // 141: add r4.w, -r7.y, r4.w
    r4.w = (-r7.y) + r4.w;
    // 142: mul r8.x, r3.w, r4.w
    let t63 = r3.w * r4.w;
    r8i.x = bitcast<i32>(t63);
    // 143: sample_indexable(texture2d) r4.w, r6.xwxx, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r6.xw, vec4<f32>(0.0)).y;
    // 144: add r4.w, -r7.y, r4.w
    r4.w = (-r7.y) + r4.w;
    // 145: mul r8.y, r3.w, r4.w
    let t64 = r3.w * r4.w;
    r8i.y = bitcast<i32>(t64);
    // 146: mov r8.z, l(0)
    r8.z = 0.0;
    // 147: add r6.xyz, -r8.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t65 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t65.x;
    r6.y = t65.y;
    r6.z = t65.z;
    // 148: dp3 r3.w, r6.xyzx, r6.xyzx
    r3.w = dot(r6.xyz, r6.xyz);
    // 149: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 150: add r2.w, r2.w, l(-1.00000001e-01)
    let t66 = bitcast<f32>(r2i.w) + -0.1;
    r2i.w = bitcast<i32>(t66);
    // 151: mul_sat r2.w, r2.w, l(1.17647064e+00)
    let t67 = saturate(bitcast<f32>(r2i.w) * 1.1764706);
    r2i.w = bitcast<i32>(t67);
    // 152: mad r4.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r4.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 153: mul r2.w, r2.w, r2.w
    let t68 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t68);
    // 154: mul r2.w, r2.w, r4.w
    let t69 = bitcast<f32>(r2i.w) * r4.w;
    r2i.w = bitcast<i32>(t69);
    // 155: min r2.w, r2.w, l(1.00000000e+00)
    let t70 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t70);
    // 156: mad r6.xyz, r6.xyzx, r3.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t71 = r6.xyz * r3.www + vec3<f32>(-0.0, -0.0, -1.0);
    r6.x = t71.x;
    r6.y = t71.y;
    r6.z = t71.z;
    // 157: mad r6.xyz, r2.w, r6.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t72 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(0.0, 0.0, 1.0);
    r6.x = t72.x;
    r6.y = t72.y;
    r6.z = t72.z;
    // 158: dp3 r3.w, r6.xyzx, r6.xyzx
    r3.w = dot(r6.xyz, r6.xyz);
    // 159: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 160: mul r6.xyz, r3.w, r6.xyzx
    let t73 = r3.www * r6.xyz;
    r6.x = t73.x;
    r6.y = t73.y;
    r6.z = t73.z;
    // 161: mul r7.xyz, r1.w, r6.xyzx
    let t74 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r6.xyz;
    r7.x = t74.x;
    r7.y = t74.y;
    r7.z = t74.z;
    // 162: mad r7.xy, r5.zwzz, r6.z, r7.xyxx
    let t75 = vec2<f32>(r5.z, bitcast<f32>(r5i.w)) * r6.zz + r7.xy;
    r7.x = t75.x;
    r7.y = t75.y;
    // 163: dp3 r1.w, r7.xyzx, r7.xyzx
    let t76 = dot(r7.xyz, r7.xyz);
    r1i.w = bitcast<i32>(t76);
    // 164: rsq r1.w, r1.w
    let t77 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t77);
    // 165: mul r7.xyz, r1.w, r7.xyzx
    let t78 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz;
    r7.x = t78.x;
    r7.y = t78.y;
    r7.z = t78.z;
    // 166: mov r8.x, v6.x
    r8i.x = bitcast<i32>(v6.x);
    // 167: mov r8.y, v8.x
    r8i.y = bitcast<i32>(v8.x);
    // 168: mov r8.z, v7.x
    r8.z = v7.x;
    // 169: dp3 r9.x, r8.xyzx, r7.xyzx
    let t79 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), r7.xyz);
    r9i.x = bitcast<i32>(t79);
    // 170: mov r10.x, v6.y
    r10.x = v6.y;
    // 171: mov r10.y, v8.y
    r10.y = v8.y;
    // 172: mov r10.z, v7.y
    r10.z = v7.y;
    // 173: dp3 r9.y, r10.xyzx, r7.xyzx
    let t80 = dot(r10.xyz, r7.xyz);
    r9i.y = bitcast<i32>(t80);
    // 174: mov r11.x, v6.z
    r11.x = v6.z;
    // 175: mov r11.y, v8.z
    r11.y = v8.z;
    // 176: mov r11.z, v7.z
    r11.z = v7.z;
    // 177: dp3 r9.z, r11.xyzx, r7.xyzx
    let t81 = dot(r11.xyz, r7.xyz);
    r9i.z = bitcast<i32>(t81);
    // 178: dp3 r1.w, r9.xyzx, r9.xyzx
    let t82 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r1i.w = bitcast<i32>(t82);
    // 179: rsq r1.w, r1.w
    let t83 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t83);
    // 180: mul r7.xyz, r1.w, r9.xyzx
    let t84 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r7.x = t84.x;
    r7.y = t84.y;
    r7.z = t84.z;
    // 181: dp3 r1.w, r4.xyzx, r7.xyzx
    let t85 = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), r7.xyz);
    r1i.w = bitcast<i32>(t85);
    arp.n = r7.xyz;
    // 182: mad r4.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t86 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t86.x;
    r4.y = t86.y;
    r4i.z = bitcast<i32>(t86.z);
    // 183: dp3 r3.w, r4.xyzx, r4.xyzx
    r3.w = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)));
    // 184: max r3.w, r3.w, l(1.17549435e-38)
    r3.w = max(r3.w, 1.1754944e-38);
    // 185: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 186: mul r4.xyz, r3.w, r4.xyzx
    let t87 = r3.www * vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z));
    r4.x = t87.x;
    r4.y = t87.y;
    r4i.z = bitcast<i32>(t87.z);
    // 187: dp3 r3.w, r4.xyzx, r7.xyzx
    r3.w = dot(vec3<f32>(r4.x, r4.y, bitcast<f32>(r4i.z)), r7.xyz);
    // 188: sample_indexable(texture2d) r4.xy, r5.xyxx, t3.xyzw, s5
    let t88 = ac_sample(detail_tex, 2u, r5.xy, vec4<f32>(0.0)).xy;
    r4.x = t88.x;
    r4.y = t88.y;
    // 189: mad r9.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t89 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r9i.x = bitcast<i32>(t89.x);
    r9i.y = bitcast<i32>(t89.y);
    r9i.z = bitcast<i32>(t89.z);
    // 190: add r1.w, r1.w, l(-9.49999988e-01)
    let t90 = bitcast<f32>(r1i.w) + -0.95;
    r1i.w = bitcast<i32>(t90);
    // 191: mul_sat r1.w, r1.w, l(3.00000000e+00)
    let t91 = saturate(bitcast<f32>(r1i.w) * 3.0);
    r1i.w = bitcast<i32>(t91);
    // 192: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    r3.w = saturate(r3.w * -0.3 + 0.15);
    // 193: max r1.w, r1.w, r3.w
    let t92 = max(bitcast<f32>(r1i.w), r3.w);
    r1i.w = bitcast<i32>(t92);
    // 194: mul r9.xyz, r1.w, r9.xyzx
    let t93 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t93.x);
    r9i.y = bitcast<i32>(t93.y);
    r9i.z = bitcast<i32>(t93.z);
    // 195: add r4.yz, -r4.y, l(0.00000000e+00, 1.00000000e+00, 8.00000012e-01, 0.00000000e+00)
    let t94 = (-r4.yy) + vec2<f32>(1.0, 0.8);
    r4.y = t94.x;
    r4i.z = bitcast<i32>(t94.y);
    // 196: mul r1.w, r4.z, l(1.66666663e+00)
    let t95 = bitcast<f32>(r4i.z) * 1.6666666;
    r1i.w = bitcast<i32>(t95);
    // 197: mul r9.xyz, r1.w, r9.xyzx
    let t96 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t96.x);
    r9i.y = bitcast<i32>(t96.y);
    r9i.z = bitcast<i32>(t96.z);
    // 198: sample_b_indexable(texture2d) r12.xyzw, r5.xyxx, t4.xyzw, s2, cb4[22].y
    let t97 = ac_sample_bias(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).xyzw;
    r12i.x = bitcast<i32>(t97.x);
    r12i.y = bitcast<i32>(t97.y);
    r12.z = t97.z;
    r12.w = t97.w;
    // 199: mad r4.zw, v5.xxxy, cb4[5].xxxy, cb4[5].zzzw
    let t98 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r4i.z = bitcast<i32>(t98.x);
    r4.w = t98.y;
    // 200: sample_indexable(texture2d) r13.xyz, r4.zwzz, t5.xyzw, s6
    let t99 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyz;
    r13i.x = bitcast<i32>(t99.x);
    r13i.y = bitcast<i32>(t99.y);
    r13.z = t99.z;
    // 201: add r14.xyz, cb4[6].xyzx, -cb4[7].xyzx
    let t100 = m.ext[6].xyz + (-m.ext[7].xyz);
    r14i.x = bitcast<i32>(t100.x);
    r14i.y = bitcast<i32>(t100.y);
    r14i.z = bitcast<i32>(t100.z);
    // 202: mad r14.xyz, r13.x, r14.xyzx, cb4[7].xyzx
    let t101 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.x), bitcast<f32>(r13i.x)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + m.ext[7].xyz;
    r14i.x = bitcast<i32>(t101.x);
    r14i.y = bitcast<i32>(t101.y);
    r14i.z = bitcast<i32>(t101.z);
    // 203: add r15.xyz, -r14.xyzx, cb4[4].xyzx
    let t102 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + m.ext[4].xyz;
    r15i.x = bitcast<i32>(t102.x);
    r15i.y = bitcast<i32>(t102.y);
    r15i.z = bitcast<i32>(t102.z);
    // 204: mad r13.xyw, r13.y, r15.xyxz, r14.xyxz
    let t103 = vec3<f32>(bitcast<f32>(r13i.y), bitcast<f32>(r13i.y), bitcast<f32>(r13i.y)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r13i.x = bitcast<i32>(t103.x);
    r13i.y = bitcast<i32>(t103.y);
    r13i.w = bitcast<i32>(t103.z);
    // 205: add r14.xyz, -r13.xywx, cb4[3].xyzx
    let t104 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + m.ext[3].xyz;
    r14i.x = bitcast<i32>(t104.x);
    r14i.y = bitcast<i32>(t104.y);
    r14i.z = bitcast<i32>(t104.z);
    // 206: mad r13.xyz, r13.z, r14.xyzx, r13.xywx
    let t105 = r13.zzz * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t105.x);
    r13i.y = bitcast<i32>(t105.y);
    r13.z = t105.z;
    // 207: mul r4.zw, r7.y, cb0[65].xxxy
    let t106 = r7.yy * ac_view_col(1).xy;
    r4i.z = bitcast<i32>(t106.x);
    r4.w = t106.y;
    // 208: mad r4.zw, cb0[64].xxxy, r7.x, r4.zzzw
    let t107 = ac_view_col(0).xy * r7.xx + vec2<f32>(bitcast<f32>(r4i.z), r4.w);
    r4i.z = bitcast<i32>(t107.x);
    r4.w = t107.y;
    // 209: mad r4.zw, cb0[66].xxxy, r7.z, r4.zzzw
    let t108 = ac_view_col(2).xy * r7.zz + vec2<f32>(bitcast<f32>(r4i.z), r4.w);
    r4i.z = bitcast<i32>(t108.x);
    r4.w = t108.y;
    // 210: mad r4.zw, r4.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t109 = vec2<f32>(bitcast<f32>(r4i.z), r4.w) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4i.z = bitcast<i32>(t109.x);
    r4.w = t109.y;
    // 211: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t6.xyzw, s9
    let t110 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyzw;
    r14i.x = bitcast<i32>(t110.x);
    r14i.y = bitcast<i32>(t110.y);
    r14i.z = bitcast<i32>(t110.z);
    r14i.w = bitcast<i32>(t110.w);
    // 212: ne r1.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[22].x
    r1i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[22].x);
    // 213: mul r13.xyz, r12.xyzx, r13.xyzx
    let t111 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t111.x);
    r13i.y = bitcast<i32>(t111.y);
    r13.z = t111.z;
    // 214: movc r12.xyz, r1.w, r13.xyzx, r12.xyzx
    let t112 = select(vec3<i32>(r12i.x, r12i.y, bitcast<i32>(r12.z)), vec3<i32>(r13i.x, r13i.y, bitcast<i32>(r13.z)), (r1i.www != vec3<i32>(0i)));
    r12i.x = t112.x;
    r12i.y = t112.y;
    r12.z = bitcast<f32>(t112.z);
    // 215: sample_indexable(texture2d) r13.xyz, r5.xyxx, t7.xyzw, s10
    let t113 = ac_sample(over4_tex, 8u, r5.xy, vec4<f32>(1.0)).xyz;
    r13i.x = bitcast<i32>(t113.x);
    r13i.y = bitcast<i32>(t113.y);
    r13.z = t113.z;
    // 216: mul r5.zw, r13.xxxy, cb4[22].zzzw
    let t114 = vec2<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y)) * m.ext[22].zw;
    r5.z = t114.x;
    r5i.w = bitcast<i32>(t114.y);
    // 217: mul_sat r1.w, r14.w, r5.z
    let t115 = saturate(bitcast<f32>(r14i.w) * r5.z);
    r1i.w = bitcast<i32>(t115);
    // 218: lt r13.xyw, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), r14.xyxz
    let t116 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r13i.x = t116.x;
    r13i.y = t116.y;
    r13i.w = t116.z;
    // 219: mad r15.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r12.xyzx
    let t117 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r15i.x = bitcast<i32>(t117.x);
    r15i.y = bitcast<i32>(t117.y);
    r15i.z = bitcast<i32>(t117.z);
    // 220: add r15.xyz, r15.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t118 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r15i.x = bitcast<i32>(t118.x);
    r15i.y = bitcast<i32>(t118.y);
    r15i.z = bitcast<i32>(t118.z);
    // 221: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t119 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t119.x);
    r14i.y = bitcast<i32>(t119.y);
    r14i.z = bitcast<i32>(t119.z);
    // 222: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r12.xyzx
    let t120 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r14i.x = bitcast<i32>(t120.x);
    r14i.y = bitcast<i32>(t120.y);
    r14i.z = bitcast<i32>(t120.z);
    // 223: movc r13.xyw, r13.xyxw, r15.xyxz, r14.xyxz
    let t121 = select(r14i.xyz, r15i.xyz, (r13i.xyw != vec3<i32>(0i)));
    r13i.x = t121.x;
    r13i.y = t121.y;
    r13i.w = t121.z;
    // 224: add r13.xyw, -r12.xyxz, r13.xyxw
    let t122 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r13i.x = bitcast<i32>(t122.x);
    r13i.y = bitcast<i32>(t122.y);
    r13i.w = bitcast<i32>(t122.z);
    // 225: mad_sat r13.xyw, r1.w, r13.xyxw, r12.xyxz
    let t123 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z));
    r13i.x = bitcast<i32>(t123.x);
    r13i.y = bitcast<i32>(t123.y);
    r13i.w = bitcast<i32>(t123.z);
    // 226: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t8.xyzw, s8
    let t124 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyzw;
    r14i.x = bitcast<i32>(t124.x);
    r14i.y = bitcast<i32>(t124.y);
    r14i.z = bitcast<i32>(t124.z);
    r14i.w = bitcast<i32>(t124.w);
    // 227: mul_sat r1.w, r5.w, r14.w
    let t125 = saturate(bitcast<f32>(r5i.w) * bitcast<f32>(r14i.w));
    r1i.w = bitcast<i32>(t125);
    // 228: lt r15.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t126 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = t126.x;
    r15i.y = t126.y;
    r15i.z = t126.z;
    // 229: mad r16.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t127 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r16i.x = bitcast<i32>(t127.x);
    r16i.y = bitcast<i32>(t127.y);
    r16i.z = bitcast<i32>(t127.z);
    // 230: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t128 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t128.x);
    r16i.y = bitcast<i32>(t128.y);
    r16i.z = bitcast<i32>(t128.z);
    // 231: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t129 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t129.x);
    r14i.y = bitcast<i32>(t129.y);
    r14i.z = bitcast<i32>(t129.z);
    // 232: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t130 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r14i.x = bitcast<i32>(t130.x);
    r14i.y = bitcast<i32>(t130.y);
    r14i.z = bitcast<i32>(t130.z);
    // 233: movc r14.xyz, r15.xyzx, r16.xyzx, r14.xyzx
    let t131 = select(r14i.xyz, r16i.xyz, (r15i.xyz != vec3<i32>(0i)));
    r14i.x = t131.x;
    r14i.y = t131.y;
    r14i.z = t131.z;
    // 234: add r14.xyz, -r13.xywx, r14.xyzx
    let t132 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t132.x);
    r14i.y = bitcast<i32>(t132.y);
    r14i.z = bitcast<i32>(t132.z);
    // 235: mad_sat r13.xyw, r1.w, r14.xyxz, r13.xyxw
    let t133 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    r13i.x = bitcast<i32>(t133.x);
    r13i.y = bitcast<i32>(t133.y);
    r13i.w = bitcast<i32>(t133.z);
    // 236: sample_indexable(texture2d) r14.xyzw, r4.zwzz, t9.xyzw, s7
    let t134 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyzw;
    r14i.x = bitcast<i32>(t134.x);
    r14i.y = bitcast<i32>(t134.y);
    r14i.z = bitcast<i32>(t134.z);
    r14i.w = bitcast<i32>(t134.w);
    // 237: mul r1.w, r13.z, cb4[18].w
    let t135 = r13.z * m.ext[18].w;
    r1i.w = bitcast<i32>(t135);
    // 238: mul_sat r1.w, r14.w, r1.w
    let t136 = saturate(bitcast<f32>(r14i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t136);
    // 239: lt r15.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t137 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = t137.x;
    r15i.y = t137.y;
    r15i.z = t137.z;
    // 240: mad r16.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t138 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r16i.x = bitcast<i32>(t138.x);
    r16i.y = bitcast<i32>(t138.y);
    r16i.z = bitcast<i32>(t138.z);
    // 241: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t139 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t139.x);
    r16i.y = bitcast<i32>(t139.y);
    r16i.z = bitcast<i32>(t139.z);
    // 242: add r14.xyz, r14.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t140 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r14i.x = bitcast<i32>(t140.x);
    r14i.y = bitcast<i32>(t140.y);
    r14i.z = bitcast<i32>(t140.z);
    // 243: mad r14.xyz, r14.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xywx
    let t141 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w));
    r14i.x = bitcast<i32>(t141.x);
    r14i.y = bitcast<i32>(t141.y);
    r14i.z = bitcast<i32>(t141.z);
    // 244: movc r14.xyz, r15.xyzx, r16.xyzx, r14.xyzx
    let t142 = select(r14i.xyz, r16i.xyz, (r15i.xyz != vec3<i32>(0i)));
    r14i.x = t142.x;
    r14i.y = t142.y;
    r14i.z = t142.z;
    // 245: add r14.xyz, -r13.xywx, r14.xyzx
    let t143 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t143.x);
    r14i.y = bitcast<i32>(t143.y);
    r14i.z = bitcast<i32>(t143.z);
    // 246: mad_sat r13.xyz, r1.w, r14.xyzx, r13.xywx
    let t144 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.w)));
    r13i.x = bitcast<i32>(t144.x);
    r13i.y = bitcast<i32>(t144.y);
    r13.z = t144.z;
    // 247: add r13.xyz, -r12.xyzx, r13.xyzx
    let t145 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t145.x);
    r13i.y = bitcast<i32>(t145.y);
    r13.z = t145.z;
    // 248: mad r12.xyz, cb4[23].y, r13.xyzx, r12.xyzx
    let t146 = m.ext[23].yyy * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r12i.x = bitcast<i32>(t146.x);
    r12i.y = bitcast<i32>(t146.y);
    r12.z = t146.z;
    // 249: sample_indexable(texture2d) r4.zw, r5.xyxx, t10.ywxz, s11
    let t147 = ac_sample(line_tex, 3u, r5.xy, vec4<f32>(0.0)).xz;
    r4i.z = bitcast<i32>(t147.x);
    r4.w = t147.y;
    // 250: mul r1.w, r4.z, cb4[2].w
    let t148 = bitcast<f32>(r4i.z) * m.ext[2].w;
    r1i.w = bitcast<i32>(t148);
    // 251: add r13.xyz, -r12.xyzx, cb4[2].xyzx
    let t149 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + m.ext[2].xyz;
    r13i.x = bitcast<i32>(t149.x);
    r13i.y = bitcast<i32>(t149.y);
    r13.z = t149.z;
    // 252: mad r12.xyz, r1.w, r13.xyzx, r12.xyzx
    let t150 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r12i.x = bitcast<i32>(t150.x);
    r12i.y = bitcast<i32>(t150.y);
    r12.z = t150.z;
    // 253: and r1.w, v10.x, l(1065353216)
    r1i.w = select(0i, -1i, front) & 1065353216i;
    // 254: movc r3.w, v10.x, l(0), cb4[1].w
    r3.w = select(m.ext[1].w, 0.0, (select(0i, -1i, front) != i32(0i)));
    // 255: add r4.z, -r3.w, l(1.00000000e+00)
    let t151 = (-r3.w) + 1.0;
    r4i.z = bitcast<i32>(t151);
    // 256: mad r13.xyz, cb4[1].xyzx, r3.w, r4.z
    let t152 = m.ext[1].xyz * r3.www + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z));
    r13i.x = bitcast<i32>(t152.x);
    r13i.y = bitcast<i32>(t152.y);
    r13.z = t152.z;
    // 257: mul r14.xyz, r12.xyzx, r13.xyzx
    let t153 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r14i.x = bitcast<i32>(t153.x);
    r14i.y = bitcast<i32>(t153.y);
    r14i.z = bitcast<i32>(t153.z);
    // 258: mad r15.xyz, r2.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t154 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r15i.x = bitcast<i32>(t154.x);
    r15i.y = bitcast<i32>(t154.y);
    r15i.z = bitcast<i32>(t154.z);
    // 259: dp3 r8.x, r8.xyzx, r6.xyzx
    let t155 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), r6.xyz);
    r8i.x = bitcast<i32>(t155);
    // 260: dp3 r8.y, r10.xyzx, r6.xyzx
    let t156 = dot(r10.xyz, r6.xyz);
    r8i.y = bitcast<i32>(t156);
    // 261: dp3 r8.z, r11.xyzx, r6.xyzx
    r8.z = dot(r11.xyz, r6.xyz);
    // 262: dp3 r3.w, r8.xyzx, r1.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 263: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 264: max r4.z, r3.w, l(9.99999975e-05)
    let t157 = max(r3.w, 0.0001);
    r4i.z = bitcast<i32>(t157);
    // 265: mul r5.z, r4.z, r4.z
    r5.z = bitcast<f32>(r4i.z) * bitcast<f32>(r4i.z);
    // 266: mul r4.z, r4.z, r5.z
    let t158 = bitcast<f32>(r4i.z) * r5.z;
    r4i.z = bitcast<i32>(t158);
    // 267: mad r4.z, r4.z, l(1.20000000e+01), l(3.00000012e-01)
    let t159 = bitcast<f32>(r4i.z) * 12.0 + 0.3;
    r4i.z = bitcast<i32>(t159);
    // 268: mul r6.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r6 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 269: round_ni r8.xyzw, r6.xyzw
    let t160 = floor(r6.xyzw);
    r8i.x = bitcast<i32>(t160.x);
    r8i.y = bitcast<i32>(t160.y);
    r8.z = t160.z;
    r8i.w = bitcast<i32>(t160.w);
    // 270: frc r6.xyzw, r6.xyzw
    r6 = fract(r6.xyzw);
    // 271: mul r10.xyzw, r6.xyzw, r6.xyzw
    let t161 = r6.xyzw * r6.xyzw;
    r10.x = t161.x;
    r10.y = t161.y;
    r10.z = t161.z;
    r10i.w = bitcast<i32>(t161.w);
    // 272: mad r6.xyzw, -r6.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r6 = (-r6.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 273: mul r11.xyzw, r6.xyzw, r10.xyzw
    let t162 = r6.xyzw * vec4<f32>(r10.x, r10.y, r10.z, bitcast<f32>(r10i.w));
    r11.x = t162.x;
    r11.y = t162.y;
    r11.z = t162.z;
    r11i.w = bitcast<i32>(t162.w);
    // 274: add r16.xyzw, r8.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t163 = vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r16i.x = bitcast<i32>(t163.x);
    r16i.y = bitcast<i32>(t163.y);
    r16i.z = bitcast<i32>(t163.z);
    r16i.w = bitcast<i32>(t163.w);
    // 275: add r17.xyzw, r8.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t164 = vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    r17i.x = bitcast<i32>(t164.x);
    r17i.y = bitcast<i32>(t164.y);
    r17i.z = bitcast<i32>(t164.z);
    r17.w = t164.w;
    // 276: dp2 r5.z, r8.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), vec2<f32>(12.9898, 78.233));
    // 277: sincos r5.z, null, r5.z
    let sc277_sin = sin(r5.z);
    r5.z = sc277_sin;
    // 278: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 279: dp2 r5.w, r16.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t165 = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t165);
    // 280: sincos r5.w, null, r5.w
    let sc280_sin = sin(bitcast<f32>(r5i.w));
    let t166 = sc280_sin;
    r5i.w = bitcast<i32>(t166);
    // 281: mul r5.w, r5.w, l(4.37585469e+04)
    let t167 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t167);
    // 282: frc r5.zw, r5.zzzw
    let t168 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t168.x;
    r5i.w = bitcast<i32>(t168.y);
    // 283: dp2 r8.x, r16.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t169 = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(12.9898, 78.233));
    r8i.x = bitcast<i32>(t169);
    // 284: sincos r8.x, null, r8.x
    let sc284_sin = sin(bitcast<f32>(r8i.x));
    let t170 = sc284_sin;
    r8i.x = bitcast<i32>(t170);
    // 285: mul r8.x, r8.x, l(4.37585469e+04)
    let t171 = bitcast<f32>(r8i.x) * 43758.547;
    r8i.x = bitcast<i32>(t171);
    // 286: dp2 r8.y, r17.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t172 = dot(vec2<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y)), vec2<f32>(12.9898, 78.233));
    r8i.y = bitcast<i32>(t172);
    // 287: sincos r8.y, null, r8.y
    let sc287_sin = sin(bitcast<f32>(r8i.y));
    let t173 = sc287_sin;
    r8i.y = bitcast<i32>(t173);
    // 288: mul r8.y, r8.y, l(4.37585469e+04)
    let t174 = bitcast<f32>(r8i.y) * 43758.547;
    r8i.y = bitcast<i32>(t174);
    // 289: frc r8.xy, r8.xyxx
    let t175 = fract(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r8i.x = bitcast<i32>(t175.x);
    r8i.y = bitcast<i32>(t175.y);
    // 290: mad r6.xyzw, -r10.xyzw, r6.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r6 = (-vec4<f32>(r10.x, r10.y, r10.z, bitcast<f32>(r10i.w))) * r6.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 291: mul r5.w, r5.w, r11.x
    let t176 = bitcast<f32>(r5i.w) * r11.x;
    r5i.w = bitcast<i32>(t176);
    // 292: mad r5.z, r6.x, r5.z, r5.w
    r5.z = r6.x * r5.z + bitcast<f32>(r5i.w);
    // 293: mul r5.w, r8.y, r11.x
    let t177 = bitcast<f32>(r8i.y) * r11.x;
    r5i.w = bitcast<i32>(t177);
    // 294: mad r5.w, r6.x, r8.x, r5.w
    let t178 = r6.x * bitcast<f32>(r8i.x) + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t178);
    // 295: mul r5.w, r5.w, r11.y
    let t179 = bitcast<f32>(r5i.w) * r11.y;
    r5i.w = bitcast<i32>(t179);
    // 296: mad r5.z, r6.y, r5.z, r5.w
    r5.z = r6.y * r5.z + bitcast<f32>(r5i.w);
    // 297: add r10.xyzw, r8.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t180 = vec4<f32>(r8.z, bitcast<f32>(r8i.w), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r10.x = t180.x;
    r10.y = t180.y;
    r10.z = t180.z;
    r10i.w = bitcast<i32>(t180.w);
    // 298: dp2 r5.w, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t181 = dot(vec2<f32>(r8.z, bitcast<f32>(r8i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t181);
    // 299: sincos r5.w, null, r5.w
    let sc299_sin = sin(bitcast<f32>(r5i.w));
    let t182 = sc299_sin;
    r5i.w = bitcast<i32>(t182);
    // 300: mul r5.w, r5.w, l(4.37585469e+04)
    let t183 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t183);
    // 301: frc r5.w, r5.w
    let t184 = fract(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t184);
    // 302: dp2 r6.x, r17.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.x = dot(vec2<f32>(bitcast<f32>(r17i.z), r17.w), vec2<f32>(12.9898, 78.233));
    // 303: sincos r6.x, null, r6.x
    let sc303_sin = sin(r6.x);
    r6.x = sc303_sin;
    // 304: mul r6.x, r6.x, l(4.37585469e+04)
    r6.x = r6.x * 43758.547;
    // 305: dp2 r6.y, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.y = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 306: sincos r6.y, null, r6.y
    let sc306_sin = sin(r6.y);
    r6.y = sc306_sin;
    // 307: mul r6.y, r6.y, l(4.37585469e+04)
    r6.y = r6.y * 43758.547;
    // 308: frc r6.xy, r6.xyxx
    let t185 = fract(r6.xy);
    r6.x = t185.x;
    r6.y = t185.y;
    // 309: dp2 r8.x, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t186 = dot(vec2<f32>(r10.z, bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    r8i.x = bitcast<i32>(t186);
    // 310: sincos r8.x, null, r8.x
    let sc310_sin = sin(bitcast<f32>(r8i.x));
    let t187 = sc310_sin;
    r8i.x = bitcast<i32>(t187);
    // 311: mul r8.x, r8.x, l(4.37585469e+04)
    let t188 = bitcast<f32>(r8i.x) * 43758.547;
    r8i.x = bitcast<i32>(t188);
    // 312: frc r8.x, r8.x
    let t189 = fract(bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t189);
    // 313: mul r6.x, r6.x, r11.z
    r6.x = r6.x * r11.z;
    // 314: mad r5.w, r6.z, r5.w, r6.x
    let t190 = r6.z * bitcast<f32>(r5i.w) + r6.x;
    r5i.w = bitcast<i32>(t190);
    // 315: mul r6.x, r8.x, r11.z
    r6.x = bitcast<f32>(r8i.x) * r11.z;
    // 316: mad r6.x, r6.z, r6.y, r6.x
    r6.x = r6.z * r6.y + r6.x;
    // 317: mul r6.x, r6.x, r11.w
    r6.x = r6.x * bitcast<f32>(r11i.w);
    // 318: mad r5.w, r6.w, r5.w, r6.x
    let t191 = r6.w * bitcast<f32>(r5i.w) + r6.x;
    r5i.w = bitcast<i32>(t191);
    // 319: mul r5.w, r5.w, l(2.50000000e-01)
    let t192 = bitcast<f32>(r5i.w) * 0.25;
    r5i.w = bitcast<i32>(t192);
    // 320: mad r5.z, r5.z, l(1.25000000e-01), r5.w
    r5.z = r5.z * 0.125 + bitcast<f32>(r5i.w);
    // 321: mul r6.xy, v5.xyxx, l(3.20000000e+01, 3.20000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t193 = v5.xy * vec2<f32>(32.0, 32.0);
    r6.x = t193.x;
    r6.y = t193.y;
    // 322: round_ni r6.zw, r6.xxxy
    let t194 = floor(r6.xy);
    r6.z = t194.x;
    r6.w = t194.y;
    // 323: frc r6.xy, r6.xyxx
    let t195 = fract(r6.xy);
    r6.x = t195.x;
    r6.y = t195.y;
    // 324: mul r8.xy, r6.xyxx, r6.xyxx
    let t196 = r6.xy * r6.xy;
    r8i.x = bitcast<i32>(t196.x);
    r8i.y = bitcast<i32>(t196.y);
    // 325: mad r6.xy, -r6.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t197 = (-r6.xy) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r6.x = t197.x;
    r6.y = t197.y;
    // 326: mul r8.zw, r6.xxxy, r8.xxxy
    let t198 = r6.xy * vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y));
    r8.z = t198.x;
    r8i.w = bitcast<i32>(t198.y);
    // 327: add r10.xyzw, r6.zwzw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t199 = r6.zwzw + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r10.x = t199.x;
    r10.y = t199.y;
    r10.z = t199.z;
    r10i.w = bitcast<i32>(t199.w);
    // 328: add r11.xy, r6.zwzz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t200 = r6.zw + vec2<f32>(1.0, 1.0);
    r11.x = t200.x;
    r11.y = t200.y;
    // 329: dp2 r5.w, r6.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t201 = dot(r6.zw, vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t201);
    // 330: sincos r5.w, null, r5.w
    let sc330_sin = sin(bitcast<f32>(r5i.w));
    let t202 = sc330_sin;
    r5i.w = bitcast<i32>(t202);
    // 331: mul r5.w, r5.w, l(4.37585469e+04)
    let t203 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t203);
    // 332: frc r5.w, r5.w
    let t204 = fract(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t204);
    // 333: dp2 r6.z, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.z = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 334: sincos r6.z, null, r6.z
    let sc334_sin = sin(r6.z);
    r6.z = sc334_sin;
    // 335: mul r6.z, r6.z, l(4.37585469e+04)
    r6.z = r6.z * 43758.547;
    // 336: dp2 r6.w, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(vec2<f32>(r10.z, bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    // 337: sincos r6.w, null, r6.w
    let sc337_sin = sin(r6.w);
    r6.w = sc337_sin;
    // 338: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 339: frc r6.zw, r6.zzzw
    let t205 = fract(r6.zw);
    r6.z = t205.x;
    r6.w = t205.y;
    // 340: dp2 r9.w, r11.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r9.w = dot(r11.xy, vec2<f32>(12.9898, 78.233));
    // 341: sincos r9.w, null, r9.w
    let sc341_sin = sin(r9.w);
    r9.w = sc341_sin;
    // 342: mul r9.w, r9.w, l(4.37585469e+04)
    r9.w = r9.w * 43758.547;
    // 343: frc r9.w, r9.w
    r9.w = fract(r9.w);
    // 344: mad r6.xy, -r8.xyxx, r6.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t206 = (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y))) * r6.xy + vec2<f32>(1.0, 1.0);
    r6.x = t206.x;
    r6.y = t206.y;
    // 345: mul r6.z, r6.z, r8.z
    r6.z = r6.z * r8.z;
    // 346: mad r5.w, r6.x, r5.w, r6.z
    let t207 = r6.x * bitcast<f32>(r5i.w) + r6.z;
    r5i.w = bitcast<i32>(t207);
    // 347: mul r6.z, r8.z, r9.w
    r6.z = r8.z * r9.w;
    // 348: mad r6.x, r6.x, r6.w, r6.z
    r6.x = r6.x * r6.w + r6.z;
    // 349: mul r6.x, r6.x, r8.w
    r6.x = r6.x * bitcast<f32>(r8i.w);
    // 350: mad r5.w, r6.y, r5.w, r6.x
    let t208 = r6.y * bitcast<f32>(r5i.w) + r6.x;
    r5i.w = bitcast<i32>(t208);
    // 351: mad r5.z, r5.w, l(5.00000000e-01), r5.z
    r5.z = bitcast<f32>(r5i.w) * 0.5 + r5.z;
    // 352: min r4.z, r4.z, l(1.00000000e+00)
    let t209 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t209);
    // 353: mul r5.z, r5.z, l(7.50000000e-01)
    r5.z = r5.z * 0.75;
    // 354: max r4.z, r4.z, r5.z
    let t210 = max(bitcast<f32>(r4i.z), r5.z);
    r4i.z = bitcast<i32>(t210);
    // 355: mad r6.xyz, -r12.xyzx, r13.xyzx, r15.xyzx
    let t211 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r6.x = t211.x;
    r6.y = t211.y;
    r6.z = t211.z;
    // 356: mad r6.xyz, r4.z, r6.xyzx, r14.xyzx
    let t212 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r6.xyz + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r6.x = t212.x;
    r6.y = t212.y;
    r6.z = t212.z;
    // 357: mul_sat r3.w, r3.w, l(2.40000000e+01)
    r3.w = saturate(r3.w * 24.0);
    // 358: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 359: add_sat r6.xyz, r3.w, r6.xyzx
    let t213 = saturate(r3.www + r6.xyz);
    r6.x = t213.x;
    r6.y = t213.y;
    r6.z = t213.z;
    // 360: mad r6.xyz, -r12.xyzx, r13.xyzx, r6.xyzx
    let t214 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + r6.xyz;
    r6.x = t214.x;
    r6.y = t214.y;
    r6.z = t214.z;
    // 361: mad r6.xyz, r2.w, r6.xyzx, r14.xyzx
    let t215 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r6.x = t215.x;
    r6.y = t215.y;
    r6.z = t215.z;
    // 362: dp3 r3.w, r1.xyzx, r7.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r7.xyz);
    // 363: mul r4.z, cb4[19].x, l(3.00000012e-01)
    let t216 = m.ext[19].x * 0.3;
    r4i.z = bitcast<i32>(t216);
    // 364: max r4.z, r4.z, cb4[21].w
    let t217 = max(bitcast<f32>(r4i.z), m.ext[21].w);
    r4i.z = bitcast<i32>(t217);
    // 365: mad_sat r5.z, r3.w, l(-3.49999994e-01), l(9.49999988e-01)
    r5.z = saturate(r3.w * -0.35 + 0.95);
    // 366: mad r8.xyz, r6.xyzx, r5.z, -r6.xyzx
    let t218 = r6.xyz * r5.zzz + (-r6.xyz);
    r8i.x = bitcast<i32>(t218.x);
    r8i.y = bitcast<i32>(t218.y);
    r8.z = t218.z;
    // 367: mad r6.xyz, r4.z, r8.xyzx, r6.xyzx
    let t219 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + r6.xyz;
    r6.x = t219.x;
    r6.y = t219.y;
    r6.z = t219.z;
    // 368: mad_sat r6.xyz, cb4[21].w, r9.xyzx, r6.xyzx
    let t220 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r6.xyz);
    r6.x = t220.x;
    r6.y = t220.y;
    r6.z = t220.z;
    // 369: ge r4.z, r6.y, r6.z
    r4i.z = select(i32(0i), i32(-1i), r6.y >= r6.z);
    // 370: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 371: mov r8.xy, r6.zyzz
    let t221 = vec2<i32>(bitcast<i32>(r6.z), bitcast<i32>(r6.y));
    r8i.x = t221.x;
    r8i.y = t221.y;
    // 372: mov r8.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t222 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r8.z = bitcast<f32>(t222.x);
    r8i.w = t222.y;
    // 373: add r9.xy, r6.yzyy, -r8.xyxx
    let t223 = r6.yz + (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r9i.x = bitcast<i32>(t223.x);
    r9i.y = bitcast<i32>(t223.y);
    // 374: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t224 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r9i.z = t224.x;
    r9.w = bitcast<f32>(t224.y);
    // 375: mad r8.xyzw, r4.z, r9.xyzw, r8.xyzw
    let t225 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t225.x);
    r8i.y = bitcast<i32>(t225.y);
    r8.z = t225.z;
    r8i.w = bitcast<i32>(t225.w);
    // 376: ge r4.z, r6.x, r8.x
    r4i.z = select(i32(0i), i32(-1i), r6.x >= bitcast<f32>(r8i.x));
    // 377: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 378: mov r9.xyz, r8.xywx
    let t226 = r8i.xyw;
    r9i.x = t226.x;
    r9i.y = t226.y;
    r9i.z = t226.z;
    // 379: mov r9.w, r6.x
    r9.w = r6.x;
    // 380: mov r8.xyw, r9.wywx
    let t227 = vec3<i32>(bitcast<i32>(r9.w), r9i.y, r9i.x);
    r8i.x = t227.x;
    r8i.y = t227.y;
    r8i.w = t227.z;
    // 381: add r8.xyzw, -r9.xyzw, r8.xyzw
    let t228 = (-vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t228.x);
    r8i.y = bitcast<i32>(t228.y);
    r8.z = t228.z;
    r8i.w = bitcast<i32>(t228.w);
    // 382: mad r8.xyzw, r4.z, r8.xyzw, r9.xyzw
    let t229 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w);
    r8i.x = bitcast<i32>(t229.x);
    r8i.y = bitcast<i32>(t229.y);
    r8.z = t229.z;
    r8i.w = bitcast<i32>(t229.w);
    // 383: min r4.z, r8.y, r8.w
    let t230 = min(bitcast<f32>(r8i.y), bitcast<f32>(r8i.w));
    r4i.z = bitcast<i32>(t230);
    // 384: add r4.z, -r4.z, r8.x
    let t231 = (-bitcast<f32>(r4i.z)) + bitcast<f32>(r8i.x);
    r4i.z = bitcast<i32>(t231);
    // 385: add r5.z, -r8.y, r8.w
    r5.z = (-bitcast<f32>(r8i.y)) + bitcast<f32>(r8i.w);
    // 386: mad r5.w, r4.z, l(6.00000000e+00), l(1.00000001e-10)
    let t232 = bitcast<f32>(r4i.z) * 6.0 + 1.0e-10;
    r5i.w = bitcast<i32>(t232);
    // 387: div r5.z, r5.z, r5.w
    r5.z = r5.z / bitcast<f32>(r5i.w);
    // 388: add r5.z, r5.z, r8.z
    r5.z = r5.z + r8.z;
    // 389: add r5.w, r8.x, l(1.00000001e-10)
    let t233 = bitcast<f32>(r8i.x) + 1.0e-10;
    r5i.w = bitcast<i32>(t233);
    // 390: div r4.z, r4.z, r5.w
    let t234 = bitcast<f32>(r4i.z) / bitcast<f32>(r5i.w);
    r4i.z = bitcast<i32>(t234);
    // 391: mul r5.w, r8.x, l(5.00000000e+01)
    let t235 = bitcast<f32>(r8i.x) * 50.0;
    r5i.w = bitcast<i32>(t235);
    // 392: min r5.w, r5.w, l(1.00000000e+00)
    let t236 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t236);
    // 393: mad r6.w, r4.z, l(5.00000000e-01), l(5.00000000e-01)
    r6.w = bitcast<f32>(r4i.z) * 0.5 + 0.5;
    // 394: mul r5.w, r5.w, r6.w
    let t237 = bitcast<f32>(r5i.w) * r6.w;
    r5i.w = bitcast<i32>(t237);
    // 395: mad r6.w, r8.x, l(-4.00000006e-01), l(1.20000005e+00)
    r6.w = bitcast<f32>(r8i.x) * -0.4 + 1.2;
    // 396: mul_sat r5.w, r5.w, r6.w
    let t238 = saturate(bitcast<f32>(r5i.w) * r6.w);
    r5i.w = bitcast<i32>(t238);
    // 397: add r8.xyz, |r5.z|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t239 = abs(r5.zzz) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r8i.x = bitcast<i32>(t239.x);
    r8i.y = bitcast<i32>(t239.y);
    r8.z = t239.z;
    // 398: frc r8.xyz, r8.xyzx
    let t240 = fract(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z));
    r8i.x = bitcast<i32>(t240.x);
    r8i.y = bitcast<i32>(t240.y);
    r8.z = t240.z;
    // 399: mad r8.xyz, r8.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t241 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r8i.x = bitcast<i32>(t241.x);
    r8i.y = bitcast<i32>(t241.y);
    r8.z = t241.z;
    // 400: add_sat r8.xyz, |r8.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t242 = saturate(abs(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r8i.x = bitcast<i32>(t242.x);
    r8i.y = bitcast<i32>(t242.y);
    r8.z = t242.z;
    // 401: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t243 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t243.x);
    r8i.y = bitcast<i32>(t243.y);
    r8.z = t243.z;
    // 402: mad r8.xyz, r5.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t244 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t244.x);
    r8i.y = bitcast<i32>(t244.y);
    r8.z = t244.z;
    // 403: add_sat r4.z, r4.z, r4.z
    let t245 = saturate(bitcast<f32>(r4i.z) + bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t245);
    // 404: mad r8.xyz, r8.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t246 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r8i.x = bitcast<i32>(t246.x);
    r8i.y = bitcast<i32>(t246.y);
    r8.z = t246.z;
    // 405: mad r8.xyz, r4.z, r8.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t247 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r8i.x = bitcast<i32>(t247.x);
    r8i.y = bitcast<i32>(t247.y);
    r8.z = t247.z;
    // 406: dp3 r4.z, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t248 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(0.299, 0.587, 0.114));
    r4i.z = bitcast<i32>(t248);
    // 407: add r9.xyz, -r8.xyzx, r4.z
    let t249 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z));
    r9i.x = bitcast<i32>(t249.x);
    r9i.y = bitcast<i32>(t249.y);
    r9i.z = bitcast<i32>(t249.z);
    // 408: mad r9.xyz, r9.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t250 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r9i.x = bitcast<i32>(t250.x);
    r9i.y = bitcast<i32>(t250.y);
    r9i.z = bitcast<i32>(t250.z);
    // 409: add r10.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t251 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r10.x = t251.x;
    r10.y = t251.y;
    r10.z = t251.z;
    // 410: dp3 r4.z, r10.xyzx, r10.xyzx
    let t252 = dot(r10.xyz, r10.xyz);
    r4i.z = bitcast<i32>(t252);
    // 411: rsq r4.z, r4.z
    let t253 = inverseSqrt(bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t253);
    // 412: mul r10.xyz, r4.z, r10.xyzx
    let t254 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r10.xyz;
    r10.x = t254.x;
    r10.y = t254.y;
    r10.z = t254.z;
    // 413: dp3 r4.z, r10.xyzx, r7.xyzx
    let t255 = dot(r10.xyz, r7.xyz);
    r4i.z = bitcast<i32>(t255);
    // 414: add r4.z, r4.z, l(1.00000000e+00)
    let t256 = bitcast<f32>(r4i.z) + 1.0;
    r4i.z = bitcast<i32>(t256);
    // 415: mad_sat r10.y, r4.z, l(-5.00000000e-01), l(1.00000000e+00)
    r10.y = saturate(bitcast<f32>(r4i.z) * -0.5 + 1.0);
    // 416: mul r4.z, r10.y, l(5.00000000e-01)
    let t257 = r10.y * 0.5;
    r4i.z = bitcast<i32>(t257);
    // 417: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t258 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t258.x);
    r9i.y = bitcast<i32>(t258.y);
    r9i.z = bitcast<i32>(t258.z);
    // 418: mad r9.xyz, r4.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t259 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t259.x);
    r9i.y = bitcast<i32>(t259.y);
    r9i.z = bitcast<i32>(t259.z);
    // 419: mul r9.xyz, r6.xyzx, r9.xyzx
    let t260 = r6.xyz * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t260.x);
    r9i.y = bitcast<i32>(t260.y);
    r9i.z = bitcast<i32>(t260.z);
    // 420: mad r11.xyz, r9.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t261 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r11.x = t261.x;
    r11.y = t261.y;
    r11.z = t261.z;
    // 421: add r4.z, r11.y, r11.x
    let t262 = r11.y + r11.x;
    r4i.z = bitcast<i32>(t262);
    // 422: add r4.z, r11.z, r4.z
    let t263 = r11.z + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t263);
    // 423: mad r12.xyz, r4.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t264 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r12i.x = bitcast<i32>(t264.x);
    r12i.y = bitcast<i32>(t264.y);
    r12.z = t264.z;
    // 424: mad r4.z, r12.x, l(7.50000000e-01), l(1.00000000e+00)
    let t265 = bitcast<f32>(r12i.x) * 0.75 + 1.0;
    r4i.z = bitcast<i32>(t265);
    // 425: mul r13.xyz, r1.w, v7.xyzx
    let t266 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * v7.xyz;
    r13i.x = bitcast<i32>(t266.x);
    r13i.y = bitcast<i32>(t266.y);
    r13.z = t266.z;
    // 426: dp3 r5.z, r13.xyzx, r13.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    // 427: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 428: mul r13.xzw, r5.z, r13.xxyz
    let t267 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t267.x);
    r13.z = t267.y;
    r13i.w = bitcast<i32>(t267.z);
    // 429: dp3 r5.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t268 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.w = bitcast<i32>(t268);
    // 430: mul_sat r5.w, r5.w, l(1.00000000e+01)
    let t269 = saturate(bitcast<f32>(r5i.w) * 10.0);
    r5i.w = bitcast<i32>(t269);
    // 431: mad r6.w, r5.w, l(-2.00000000e+00), l(3.00000000e+00)
    r6.w = bitcast<f32>(r5i.w) * -2.0 + 3.0;
    // 432: mul r5.w, r5.w, r5.w
    let t270 = bitcast<f32>(r5i.w) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t270);
    // 433: mul r5.w, r5.w, r6.w
    let t271 = bitcast<f32>(r5i.w) * r6.w;
    r5i.w = bitcast<i32>(t271);
    // 434: min r5.w, r5.w, l(1.00000000e+00)
    let t272 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t272);
    // 435: mad r14.xyz, cb0[6].xyzx, r0.w, -r1.xyzx
    let t273 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r14i.x = bitcast<i32>(t273.x);
    r14i.y = bitcast<i32>(t273.y);
    r14i.z = bitcast<i32>(t273.z);
    // 436: mad r14.xyz, r5.w, r14.xyzx, r1.xyzx
    let t274 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r14i.x = bitcast<i32>(t274.x);
    r14i.y = bitcast<i32>(t274.y);
    r14i.z = bitcast<i32>(t274.z);
    // 437: dp3 r0.w, r14.xyzx, r7.xyzx
    let t275 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), r7.xyz);
    r0i.w = bitcast<i32>(t275);
    // 438: mov_sat r5.w, r0.w
    let t276 = saturate(bitcast<f32>(r0i.w));
    r5i.w = bitcast<i32>(t276);
    // 439: max r6.w, cb4[23].z, l(1.00000005e-03)
    r6.w = max(m.ext[23].z, 0.001);
    // 440: min r6.w, r6.w, l(1.00000000e+00)
    r6.w = min(r6.w, 1.0);
    // 441: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 442: mul r8.w, r6.w, r4.y
    let t277 = r6.w * r4.y;
    r8i.w = bitcast<i32>(t277);
    // 443: mul r9.w, r8.w, cb4[10].z
    r9.w = bitcast<f32>(r8i.w) * m.ext[10].z;
    // 444: mov_sat r9.w, r9.w
    r9.w = saturate(r9.w);
    // 445: add r9.w, -r9.w, l(1.00000000e+00)
    r9.w = (-r9.w) + 1.0;
    // 446: mul r5.w, r5.w, r9.w
    let t278 = bitcast<f32>(r5i.w) * r9.w;
    r5i.w = bitcast<i32>(t278);
    // 447: mul r5.w, r5.w, l(9.52381015e-01)
    let t279 = bitcast<f32>(r5i.w) * 0.952381;
    r5i.w = bitcast<i32>(t279);
    // 448: sample_c_lz_indexable(texture2d) r10.z, v4.xyxx, t14.x, s0, v4.z
    r10.z = ac_shadow;
    // 449: add r10.w, -cb3[27].x, l(1.00000000e+00)
    let t280 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r10i.w = bitcast<i32>(t280);
    // 450: mad r10.z, r10.z, cb3[27].x, r10.w
    r10.z = r10.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r10i.w);
    // 451: ge r10.w, l(0.00000000e+00), v4.z
    r10i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 452: ge r11.w, v4.z, l(1.00000000e+00)
    r11i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 453: or r10.w, r10.w, r11.w
    r10i.w = r10i.w | r11i.w;
    // 454: movc r10.z, r10.w, l(1.00000000e+00), r10.z
    r10.z = select(r10.z, 1.0, (r10i.w != i32(0i)));
    // 455: mul r10.z, r10.z, cb2[11].z
    r10.z = r10.z * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 456: sample_indexable(texture2d) r5.w, r5.w, t11.xzwy, s12
    let t281 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), 0.0).y;
    r5i.w = bitcast<i32>(t281);
    // 457: div r0.xy, r0.xyxx, v1.w
    let t282 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t282.x);
    r0i.y = bitcast<i32>(t282.y);
    // 458: min r10.w, cb0[11].x, cb2[11].y
    let t283 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r10i.w = bitcast<i32>(t283);
    // 459: ftoi r10.w, r10.w
    r10i.w = i32(bitcast<f32>(r10i.w));
    // 460: add r14.xyz, v2.xyzx, -cb0[20].xyzx
    let t284 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r14i.x = bitcast<i32>(t284.x);
    r14i.y = bitcast<i32>(t284.y);
    r14i.z = bitcast<i32>(t284.z);
    // 461: dp3 r11.w, r14.xyzx, r14.xyzx
    let t285 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r11i.w = bitcast<i32>(t285);
    // 462: mad_sat r11.w, r11.w, cb3[31].x, cb3[31].y
    let t286 = saturate(bitcast<f32>(r11i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r11i.w = bitcast<i32>(t286);
    // 463: mov r14.xyz, l(0, 0, 0, 0)
    let t287 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t287.x;
    r14i.y = t287.y;
    r14i.z = t287.z;
    // 464: mov r12.x, l(0)
    r12i.x = 0i;
    // 465: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 466: uge r14.w, r12.x, r10.w
        r14i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.x) >= bitcast<u32>(r10i.w));
        // 467: breakp_nz r14.w
        if (r14i.w != 0i) { break; }
        // 468: ushr r14.w, r12.x, l(2)
        r14i.w = bitcast<i32>(bitcast<u32>(r12i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 469: and r15.x, r12.x, l(3)
        r15i.x = r12i.x & 3i;
        // 470: dp4 r14.w, cb2[r14.w + 12].xyzw, icb[r15.x + 0].xyzw
        let t288 = dot(ac_per_draw(r14i.w + 12).xyzw, ac_cloth_mul_icb[r15i.x + 0].xyzw);
        r14i.w = bitcast<i32>(t288);
        // 471: ftoi r14.w, r14.w
        r14i.w = i32(bitcast<f32>(r14i.w));
        // 472: mad r15.xyz, -v2.xyzx, cb1[r14.w + 0].w, cb1[r14.w + 0].xyzx
        let t289 = (-v2.xyz) * ac_add_light(i, r14i.w, 0).www + ac_add_light(i, r14i.w, 0).xyz;
        r15i.x = bitcast<i32>(t289.x);
        r15i.y = bitcast<i32>(t289.y);
        r15i.z = bitcast<i32>(t289.z);
        // 473: dp3 r15.w, r15.xyzx, r15.xyzx
        let t290 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r15i.w = bitcast<i32>(t290);
        // 474: max r15.w, r15.w, l(6.10351563e-05)
        let t291 = max(bitcast<f32>(r15i.w), 6.1035156e-5);
        r15i.w = bitcast<i32>(t291);
        // 475: rsq r16.x, r15.w
        let t292 = inverseSqrt(bitcast<f32>(r15i.w));
        r16i.x = bitcast<i32>(t292);
        // 476: mul r15.xyz, r15.xyzx, r16.x
        let t293 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
        r15i.x = bitcast<i32>(t293.x);
        r15i.y = bitcast<i32>(t293.y);
        r15i.z = bitcast<i32>(t293.z);
        // 477: rcp r16.x, r15.w
        let t294 = 1.0 / bitcast<f32>(r15i.w);
        r16i.x = bitcast<i32>(t294);
        // 478: mul r15.w, r15.w, cb1[r14.w + 512].x
        let t295 = bitcast<f32>(r15i.w) * ac_add_light(i, r14i.w, 512).x;
        r15i.w = bitcast<i32>(t295);
        // 479: mad r15.w, -r15.w, r15.w, l(1.00000000e+00)
        let t296 = (-bitcast<f32>(r15i.w)) * bitcast<f32>(r15i.w) + 1.0;
        r15i.w = bitcast<i32>(t296);
        // 480: max r15.w, r15.w, l(0.00000000e+00)
        let t297 = max(bitcast<f32>(r15i.w), 0.0);
        r15i.w = bitcast<i32>(t297);
        // 481: mul r15.w, r15.w, r15.w
        let t298 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t298);
        // 482: mul r15.w, r15.w, r16.x
        let t299 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t299);
        // 483: dp3 r16.x, cb1[r14.w + 768].xyzx, r15.xyzx
        let t300 = dot(ac_add_light(i, r14i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r16i.x = bitcast<i32>(t300);
        // 484: mad_sat r16.x, r16.x, cb1[r14.w + 512].z, cb1[r14.w + 512].w
        let t301 = saturate(bitcast<f32>(r16i.x) * ac_add_light(i, r14i.w, 512).z + ac_add_light(i, r14i.w, 512).w);
        r16i.x = bitcast<i32>(t301);
        // 485: mul r16.x, r16.x, r16.x
        let t302 = bitcast<f32>(r16i.x) * bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t302);
        // 486: mul r15.w, r15.w, r16.x
        let t303 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t303);
        // 487: ftoi r16.x, cb3[r14.w + 33].w
        r16i.x = i32(ac_add_shadow(r14i.w, 33).w);
        // 488: ige r16.y, r16.x, l(0)
        r16i.y = select(i32(0i), i32(-1i), r16i.x >= 0i);
        // 489: if_nz r16.y
        if (r16i.y != 0i) {
            // 490: ne r16.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.w + 33].z
            r16i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r14i.w, 33).z);
            // 491: if_nz r16.y
            if (r16i.y != 0i) {
                // 492: ge r16.yzw, |r15.zzzy|, |r15.xxyx|
                let t304 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.y = t304.x;
                r16i.z = t304.y;
                r16i.w = t304.z;
                // 493: and r16.y, r16.z, r16.y
                r16i.y = r16i.z & r16i.y;
                // 494: lt r17.xyz, -r15.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t305 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t305.x;
                r17i.y = t305.y;
                r17i.z = t305.z;
                // 495: movc r17.xy, r17.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t306 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r17i.x = t306.x;
                r17i.y = t306.y;
                // 496: and r16.z, r17.z, l(1065353216)
                r16i.z = r17i.z & 1065353216i;
                // 497: movc r16.z, r16.w, r17.y, r16.z
                r16i.z = select(r16i.z, r17i.y, (r16i.w != i32(0i)));
                // 498: movc r16.y, r16.y, r17.x, r16.z
                r16i.y = select(r16i.z, r17i.x, (r16i.y != i32(0i)));
                // 499: round_z r16.z, cb3[r14.w + 33].w
                let t307 = trunc(ac_add_shadow(r14i.w, 33).w);
                r16i.z = bitcast<i32>(t307);
                // 500: add r16.y, r16.y, r16.z
                let t308 = bitcast<f32>(r16i.y) + bitcast<f32>(r16i.z);
                r16i.y = bitcast<i32>(t308);
                // 501: ftoi r16.x, r16.y
                r16i.x = i32(bitcast<f32>(r16i.y));
                // 502: endif
            }
            // 503: ishl r16.x, r16.x, l(2)
            r16i.x = r16i.x << (bitcast<u32>(2i) & u32(31u));
            // 504: mul r17.xyzw, v2.y, cb3[r16.x + 290].xyzw
            let t309 = v2.yyyy * ac_add_shadow(r16i.x, 290).xyzw;
            r17i.x = bitcast<i32>(t309.x);
            r17i.y = bitcast<i32>(t309.y);
            r17i.z = bitcast<i32>(t309.z);
            r17.w = t309.w;
            // 505: mad r17.xyzw, cb3[r16.x + 289].xyzw, v2.x, r17.xyzw
            let t310 = ac_add_shadow(r16i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t310.x);
            r17i.y = bitcast<i32>(t310.y);
            r17i.z = bitcast<i32>(t310.z);
            r17.w = t310.w;
            // 506: mad r17.xyzw, cb3[r16.x + 291].xyzw, v2.z, r17.xyzw
            let t311 = ac_add_shadow(r16i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t311.x);
            r17i.y = bitcast<i32>(t311.y);
            r17i.z = bitcast<i32>(t311.z);
            r17.w = t311.w;
            // 507: add r16.xyzw, r17.xyzw, cb3[r16.x + 292].xyzw
            let t312 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + ac_add_shadow(r16i.x, 292).xyzw;
            r16i.x = bitcast<i32>(t312.x);
            r16i.y = bitcast<i32>(t312.y);
            r16i.z = bitcast<i32>(t312.z);
            r16i.w = bitcast<i32>(t312.w);
            // 508: div r16.xyz, r16.xyzx, r16.w
            let t313 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t313.x);
            r16i.y = bitcast<i32>(t313.y);
            r16i.z = bitcast<i32>(t313.z);
            // 509: sample_c_lz_indexable(texture2d) r16.x, r16.xyxx, t15.x, s0, r16.z
            let t314 = 1.0;
            r16i.x = bitcast<i32>(t314);
            // 510: add r16.y, l(1.00000000e+00), -cb3[r14.w + 33].x
            let t315 = 1.0 + (-ac_add_shadow(r14i.w, 33).x);
            r16i.y = bitcast<i32>(t315);
            // 511: mad r16.x, r16.x, cb3[r14.w + 33].x, r16.y
            let t316 = bitcast<f32>(r16i.x) * ac_add_shadow(r14i.w, 33).x + bitcast<f32>(r16i.y);
            r16i.x = bitcast<i32>(t316);
            // 512: ge r16.y, l(0.00000000e+00), r16.z
            r16i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 513: ge r16.z, r16.z, l(1.00000000e+00)
            r16i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 514: or r16.y, r16.z, r16.y
            r16i.y = r16i.z | r16i.y;
            // 515: movc r16.x, r16.y, l(1.00000000e+00), r16.x
            r16i.x = select(r16i.x, bitcast<i32>(1.0), (r16i.y != i32(0i)));
            // 516: else
        } else {
            // 517: mov r16.x, l(1.00000000e+00)
            r16i.x = bitcast<i32>(1.0);
            // 518: endif
        }
        // 519: add r16.y, -r16.x, l(1.00000000e+00)
        let t317 = (-bitcast<f32>(r16i.x)) + 1.0;
        r16i.y = bitcast<i32>(t317);
        // 520: mad r16.x, r11.w, r16.y, r16.x
        let t318 = bitcast<f32>(r11i.w) * bitcast<f32>(r16i.y) + bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t318);
        // 521: and r16.y, cb2[10].x, cb1[r14.w + 1280].x
        r16i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r14i.w, 1280).x);
        // 522: mul r15.w, r15.w, r16.x
        let t319 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t319);
        // 523: mul r16.xzw, r15.w, cb1[r14.w + 256].xxyz
        let t320 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * ac_add_light(i, r14i.w, 256).xyz;
        r16i.x = bitcast<i32>(t320.x);
        r16i.z = bitcast<i32>(t320.y);
        r16i.w = bitcast<i32>(t320.z);
        // 524: dp3_sat r14.w, r7.xyzx, r15.xyzx
        let t321 = saturate(dot(r7.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))));
        r14i.w = bitcast<i32>(t321);
        // 525: mad r15.xyz, r16.xzwx, r14.w, r14.xyzx
        let t322 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t322.x);
        r15i.y = bitcast<i32>(t322.y);
        r15i.z = bitcast<i32>(t322.z);
        // 526: movc r14.xyz, r16.y, r15.xyzx, r14.xyzx
        let t323 = select(r14i.xyz, r15i.xyz, (r16i.yyy != vec3<i32>(0i)));
        r14i.x = t323.x;
        r14i.y = t323.y;
        r14i.z = t323.z;
        // 527: iadd r12.x, r12.x, l(1)
        r12i.x = r12i.x + 1i;
        // 528: endloop
    }
    // 529: mov r15.xyz, l(0, 0, 0, 0)
    let t324 = vec3<i32>(0i, 0i, 0i);
    r15i.x = t324.x;
    r15i.y = t324.y;
    r15i.z = t324.z;
    // 530: mov r12.x, l(0)
    r12i.x = 0i;
    // 531: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 532: uge r14.w, r12.x, r10.w
        r14i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.x) >= bitcast<u32>(r10i.w));
        // 533: breakp_nz r14.w
        if (r14i.w != 0i) { break; }
        // 534: ushr r14.w, r12.x, l(2)
        r14i.w = bitcast<i32>(bitcast<u32>(r12i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 535: and r15.w, r12.x, l(3)
        r15i.w = r12i.x & 3i;
        // 536: dp4 r14.w, cb2[r14.w + 12].xyzw, icb[r15.w + 0].xyzw
        let t325 = dot(ac_per_draw(r14i.w + 12).xyzw, ac_cloth_mul_icb[r15i.w + 0].xyzw);
        r14i.w = bitcast<i32>(t325);
        // 537: ftoi r14.w, r14.w
        r14i.w = i32(bitcast<f32>(r14i.w));
        // 538: mad r16.xyz, -v2.xyzx, cb1[r14.w + 0].w, cb1[r14.w + 0].xyzx
        let t326 = (-v2.xyz) * ac_add_light(i, r14i.w, 0).www + ac_add_light(i, r14i.w, 0).xyz;
        r16i.x = bitcast<i32>(t326.x);
        r16i.y = bitcast<i32>(t326.y);
        r16i.z = bitcast<i32>(t326.z);
        // 539: dp3 r15.w, r16.xyzx, r16.xyzx
        let t327 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r15i.w = bitcast<i32>(t327);
        // 540: max r15.w, r15.w, l(6.10351563e-05)
        let t328 = max(bitcast<f32>(r15i.w), 6.1035156e-5);
        r15i.w = bitcast<i32>(t328);
        // 541: rsq r16.w, r15.w
        let t329 = inverseSqrt(bitcast<f32>(r15i.w));
        r16i.w = bitcast<i32>(t329);
        // 542: mul r16.xyz, r16.w, r16.xyzx
        let t330 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r16i.x = bitcast<i32>(t330.x);
        r16i.y = bitcast<i32>(t330.y);
        r16i.z = bitcast<i32>(t330.z);
        // 543: rcp r16.w, r15.w
        let t331 = 1.0 / bitcast<f32>(r15i.w);
        r16i.w = bitcast<i32>(t331);
        // 544: mul r15.w, r15.w, cb1[r14.w + 512].x
        let t332 = bitcast<f32>(r15i.w) * ac_add_light(i, r14i.w, 512).x;
        r15i.w = bitcast<i32>(t332);
        // 545: mad r15.w, -r15.w, r15.w, l(1.00000000e+00)
        let t333 = (-bitcast<f32>(r15i.w)) * bitcast<f32>(r15i.w) + 1.0;
        r15i.w = bitcast<i32>(t333);
        // 546: max r15.w, r15.w, l(0.00000000e+00)
        let t334 = max(bitcast<f32>(r15i.w), 0.0);
        r15i.w = bitcast<i32>(t334);
        // 547: mul r15.w, r15.w, r15.w
        let t335 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t335);
        // 548: mul r15.w, r15.w, r16.w
        let t336 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t336);
        // 549: dp3 r16.w, cb1[r14.w + 768].xyzx, r16.xyzx
        let t337 = dot(ac_add_light(i, r14i.w, 768).xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r16i.w = bitcast<i32>(t337);
        // 550: mad_sat r16.w, r16.w, cb1[r14.w + 512].z, cb1[r14.w + 512].w
        let t338 = saturate(bitcast<f32>(r16i.w) * ac_add_light(i, r14i.w, 512).z + ac_add_light(i, r14i.w, 512).w);
        r16i.w = bitcast<i32>(t338);
        // 551: mul r16.w, r16.w, r16.w
        let t339 = bitcast<f32>(r16i.w) * bitcast<f32>(r16i.w);
        r16i.w = bitcast<i32>(t339);
        // 552: mul r15.w, r15.w, r16.w
        let t340 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t340);
        // 553: ftoi r16.w, cb3[r14.w + 33].w
        r16i.w = i32(ac_add_shadow(r14i.w, 33).w);
        // 554: ige r17.x, r16.w, l(0)
        r17i.x = select(i32(0i), i32(-1i), r16i.w >= 0i);
        // 555: if_nz r17.x
        if (r17i.x != 0i) {
            // 556: ne r17.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.w + 33].z
            r17i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r14i.w, 33).z);
            // 557: if_nz r17.x
            if (r17i.x != 0i) {
                // 558: ge r17.xyz, |r16.zzyz|, |r16.xyxx|
                let t341 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) >= abs(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))));
                r17i.x = t341.x;
                r17i.y = t341.y;
                r17i.z = t341.z;
                // 559: and r17.x, r17.y, r17.x
                r17i.x = r17i.y & r17i.x;
                // 560: lt r18.xyz, -r16.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t342 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r18i.x = t342.x;
                r18i.y = t342.y;
                r18i.z = t342.z;
                // 561: movc r17.yw, r18.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t343 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r18i.xy != vec2<i32>(0i)));
                r17i.y = t343.x;
                r17.w = bitcast<f32>(t343.y);
                // 562: and r18.x, r18.z, l(1065353216)
                r18i.x = r18i.z & 1065353216i;
                // 563: movc r17.z, r17.z, r17.w, r18.x
                r17i.z = select(r18i.x, bitcast<i32>(r17.w), (r17i.z != i32(0i)));
                // 564: movc r17.x, r17.x, r17.y, r17.z
                r17i.x = select(r17i.z, r17i.y, (r17i.x != i32(0i)));
                // 565: round_z r17.y, cb3[r14.w + 33].w
                let t344 = trunc(ac_add_shadow(r14i.w, 33).w);
                r17i.y = bitcast<i32>(t344);
                // 566: add r17.x, r17.x, r17.y
                let t345 = bitcast<f32>(r17i.x) + bitcast<f32>(r17i.y);
                r17i.x = bitcast<i32>(t345);
                // 567: ftoi r16.w, r17.x
                r16i.w = i32(bitcast<f32>(r17i.x));
                // 568: endif
            }
            // 569: ishl r16.w, r16.w, l(2)
            r16i.w = r16i.w << (bitcast<u32>(2i) & u32(31u));
            // 570: mul r17.xyzw, v2.y, cb3[r16.w + 290].xyzw
            let t346 = v2.yyyy * ac_add_shadow(r16i.w, 290).xyzw;
            r17i.x = bitcast<i32>(t346.x);
            r17i.y = bitcast<i32>(t346.y);
            r17i.z = bitcast<i32>(t346.z);
            r17.w = t346.w;
            // 571: mad r17.xyzw, cb3[r16.w + 289].xyzw, v2.x, r17.xyzw
            let t347 = ac_add_shadow(r16i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t347.x);
            r17i.y = bitcast<i32>(t347.y);
            r17i.z = bitcast<i32>(t347.z);
            r17.w = t347.w;
            // 572: mad r17.xyzw, cb3[r16.w + 291].xyzw, v2.z, r17.xyzw
            let t348 = ac_add_shadow(r16i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t348.x);
            r17i.y = bitcast<i32>(t348.y);
            r17i.z = bitcast<i32>(t348.z);
            r17.w = t348.w;
            // 573: add r17.xyzw, r17.xyzw, cb3[r16.w + 292].xyzw
            let t349 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + ac_add_shadow(r16i.w, 292).xyzw;
            r17i.x = bitcast<i32>(t349.x);
            r17i.y = bitcast<i32>(t349.y);
            r17i.z = bitcast<i32>(t349.z);
            r17.w = t349.w;
            // 574: div r17.xyz, r17.xyzx, r17.w
            let t350 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / r17.www;
            r17i.x = bitcast<i32>(t350.x);
            r17i.y = bitcast<i32>(t350.y);
            r17i.z = bitcast<i32>(t350.z);
            // 575: sample_c_lz_indexable(texture2d) r16.w, r17.xyxx, t15.x, s0, r17.z
            let t351 = 1.0;
            r16i.w = bitcast<i32>(t351);
            // 576: add r17.x, l(1.00000000e+00), -cb3[r14.w + 33].x
            let t352 = 1.0 + (-ac_add_shadow(r14i.w, 33).x);
            r17i.x = bitcast<i32>(t352);
            // 577: mad r16.w, r16.w, cb3[r14.w + 33].x, r17.x
            let t353 = bitcast<f32>(r16i.w) * ac_add_shadow(r14i.w, 33).x + bitcast<f32>(r17i.x);
            r16i.w = bitcast<i32>(t353);
            // 578: ge r17.x, l(0.00000000e+00), r17.z
            r17i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.z));
            // 579: ge r17.y, r17.z, l(1.00000000e+00)
            r17i.y = select(i32(0i), i32(-1i), bitcast<f32>(r17i.z) >= 1.0);
            // 580: or r17.x, r17.y, r17.x
            r17i.x = r17i.y | r17i.x;
            // 581: movc r16.w, r17.x, l(1.00000000e+00), r16.w
            r16i.w = select(r16i.w, bitcast<i32>(1.0), (r17i.x != i32(0i)));
            // 582: else
        } else {
            // 583: mov r16.w, l(1.00000000e+00)
            r16i.w = bitcast<i32>(1.0);
            // 584: endif
        }
        // 585: add r17.x, -r16.w, l(1.00000000e+00)
        let t354 = (-bitcast<f32>(r16i.w)) + 1.0;
        r17i.x = bitcast<i32>(t354);
        // 586: mad r16.w, r11.w, r17.x, r16.w
        let t355 = bitcast<f32>(r11i.w) * bitcast<f32>(r17i.x) + bitcast<f32>(r16i.w);
        r16i.w = bitcast<i32>(t355);
        // 587: and r17.x, cb2[10].x, cb1[r14.w + 1280].x
        r17i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r14i.w, 1280).x);
        // 588: mul r15.w, r15.w, r16.w
        let t356 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t356);
        // 589: mul r17.yzw, r15.w, cb1[r14.w + 256].xxyz
        let t357 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * ac_add_light(i, r14i.w, 256).xyz;
        r17i.y = bitcast<i32>(t357.x);
        r17i.z = bitcast<i32>(t357.y);
        r17.w = t357.z;
        // 590: dp3 r14.w, r16.xyzx, r7.xyzx
        let t358 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), r7.xyz);
        r14i.w = bitcast<i32>(t358);
        // 591: mad r14.w, r14.w, l(5.00000000e-01), l(5.00000000e-01)
        let t359 = bitcast<f32>(r14i.w) * 0.5 + 0.5;
        r14i.w = bitcast<i32>(t359);
        // 592: mad r16.xyz, r14.w, r17.yzwy, r15.xyzx
        let t360 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r16i.x = bitcast<i32>(t360.x);
        r16i.y = bitcast<i32>(t360.y);
        r16i.z = bitcast<i32>(t360.z);
        // 593: movc r15.xyz, r17.x, r16.xyzx, r15.xyzx
        let t361 = select(r15i.xyz, r16i.xyz, (r17i.xxx != vec3<i32>(0i)));
        r15i.x = t361.x;
        r15i.y = t361.y;
        r15i.z = t361.z;
        // 594: iadd r12.x, r12.x, l(1)
        r12i.x = r12i.x + 1i;
        // 595: endloop
    }
    // 596: add r15.xyz, -r14.xyzx, r15.xyzx
    let t362 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t362.x);
    r15i.y = bitcast<i32>(t362.y);
    r15i.z = bitcast<i32>(t362.z);
    // 597: mad r14.xyz, r15.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t363 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t363.x);
    r14i.y = bitcast<i32>(t363.y);
    r14i.z = bitcast<i32>(t363.z);
    // 598: log r15.xyz, r14.xyzx
    let t364 = log2(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = bitcast<i32>(t364.x);
    r15i.y = bitcast<i32>(t364.y);
    r15i.z = bitcast<i32>(t364.z);
    // 599: mul r15.xyz, r15.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t365 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r15i.x = bitcast<i32>(t365.x);
    r15i.y = bitcast<i32>(t365.y);
    r15i.z = bitcast<i32>(t365.z);
    // 600: max r15.xyz, r15.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t366 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r15i.x = bitcast<i32>(t366.x);
    r15i.y = bitcast<i32>(t366.y);
    r15i.z = bitcast<i32>(t366.z);
    // 601: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t367 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t367.x);
    r15i.y = bitcast<i32>(t367.y);
    r15i.z = bitcast<i32>(t367.z);
    // 602: mov_sat r14.xyz, r14.xyzx
    let t368 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r14i.x = bitcast<i32>(t368.x);
    r14i.y = bitcast<i32>(t368.y);
    r14i.z = bitcast<i32>(t368.z);
    // 603: add r14.xyz, r15.xyzx, r14.xyzx
    let t369 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t369.x);
    r14i.y = bitcast<i32>(t369.y);
    r14i.z = bitcast<i32>(t369.z);
    // 604: dp3 r10.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t370 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r10i.w = bitcast<i32>(t370);
    // 605: add r11.w, -r5.w, l(1.00000000e+00)
    let t371 = (-bitcast<f32>(r5i.w)) + 1.0;
    r11i.w = bitcast<i32>(t371);
    // 606: mad_sat r11.w, r10.z, r11.w, r10.w
    let t372 = saturate(r10.z * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w));
    r11i.w = bitcast<i32>(t372);
    // 607: add r15.xy, r11.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t373 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec2<f32>(-0.7, -0.3);
    r15i.x = bitcast<i32>(t373.x);
    r15i.y = bitcast<i32>(t373.y);
    // 608: mul_sat r15.xy, r15.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t374 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r15i.x = bitcast<i32>(t374.x);
    r15i.y = bitcast<i32>(t374.y);
    // 609: mad r15.zw, r15.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t375 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r15i.z = bitcast<i32>(t375.x);
    r15i.w = bitcast<i32>(t375.y);
    // 610: mul r15.xy, r15.xyxx, r15.xyxx
    let t376 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
    r15i.x = bitcast<i32>(t376.x);
    r15i.y = bitcast<i32>(t376.y);
    // 611: mul r15.xy, r15.xyxx, r15.zwzz
    let t377 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t377.x);
    r15i.y = bitcast<i32>(t377.y);
    // 612: min r15.xy, r15.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t378 = min(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(1.0, 1.0));
    r15i.x = bitcast<i32>(t378.x);
    r15i.y = bitcast<i32>(t378.y);
    // 613: max r12.x, r5.w, r15.x
    let t379 = max(bitcast<f32>(r5i.w), bitcast<f32>(r15i.x));
    r12i.x = bitcast<i32>(t379);
    // 614: mad r16.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t380 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r16i.x = bitcast<i32>(t380.x);
    r16i.y = bitcast<i32>(t380.y);
    r16i.z = bitcast<i32>(t380.z);
    // 615: max r16.xyz, r16.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t381 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r16i.x = bitcast<i32>(t381.x);
    r16i.y = bitcast<i32>(t381.y);
    r16i.z = bitcast<i32>(t381.z);
    // 616: min r16.xyz, r16.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t382 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r16i.x = bitcast<i32>(t382.x);
    r16i.y = bitcast<i32>(t382.y);
    r16i.z = bitcast<i32>(t382.z);
    // 617: add r16.xyz, r1.xyzx, r16.xyzx
    let t383 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t383.x);
    r16i.y = bitcast<i32>(t383.y);
    r16i.z = bitcast<i32>(t383.z);
    // 618: dp3 r14.w, r16.xyzx, r16.xyzx
    let t384 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r14i.w = bitcast<i32>(t384);
    // 619: max r14.w, r14.w, l(1.17549435e-38)
    let t385 = max(bitcast<f32>(r14i.w), 1.1754944e-38);
    r14i.w = bitcast<i32>(t385);
    // 620: rsq r14.w, r14.w
    let t386 = inverseSqrt(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t386);
    // 621: mul r16.xyz, r14.w, r16.xyzx
    let t387 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t387.x);
    r16i.y = bitcast<i32>(t387.y);
    r16i.z = bitcast<i32>(t387.z);
    // 622: dp3 r14.w, r13.xzwx, r16.xyzx
    let t388 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r14i.w = bitcast<i32>(t388);
    // 623: add r16.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t389 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r16i.x = bitcast<i32>(t389.x);
    r16i.y = bitcast<i32>(t389.y);
    r16i.z = bitcast<i32>(t389.z);
    r16i.w = bitcast<i32>(t389.w);
    // 624: dp3 r15.z, r16.yzwy, r16.yzwy
    let t390 = dot(vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
    r15i.z = bitcast<i32>(t390);
    // 625: sqrt r15.z, r15.z
    let t391 = sqrt(bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t391);
    // 626: div_sat r15.w, r16.x, r15.z
    let t392 = saturate(bitcast<f32>(r16i.x) / bitcast<f32>(r15i.z));
    r15i.w = bitcast<i32>(t392);
    // 627: add r16.xy, r15.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t393 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r16i.x = bitcast<i32>(t393.x);
    r16i.y = bitcast<i32>(t393.y);
    // 628: mul r16.xy, r16.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t394 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r16i.x = bitcast<i32>(t394.x);
    r16i.y = bitcast<i32>(t394.y);
    // 629: mov_sat r16.x, r16.x
    let t395 = saturate(bitcast<f32>(r16i.x));
    r16i.x = bitcast<i32>(t395);
    // 630: mul r15.w, r16.x, l(5.00000000e-01)
    let t396 = bitcast<f32>(r16i.x) * 0.5;
    r15i.w = bitcast<i32>(t396);
    // 631: max r16.y, r16.y, l(0.00000000e+00)
    let t397 = max(bitcast<f32>(r16i.y), 0.0);
    r16i.y = bitcast<i32>(t397);
    // 632: mad r16.x, -r16.x, l(5.00000000e-01), l(1.00000000e+00)
    let t398 = (-bitcast<f32>(r16i.x)) * 0.5 + 1.0;
    r16i.x = bitcast<i32>(t398);
    // 633: mad r15.w, r16.y, r16.x, r15.w
    let t399 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x) + bitcast<f32>(r15i.w);
    r15i.w = bitcast<i32>(t399);
    // 634: mul r16.x, r15.w, l(7.73993805e-02)
    let t400 = bitcast<f32>(r15i.w) * 0.07739938;
    r16i.x = bitcast<i32>(t400);
    // 635: add r16.y, r15.w, l(5.49999997e-02)
    let t401 = bitcast<f32>(r15i.w) + 0.055;
    r16i.y = bitcast<i32>(t401);
    // 636: mul r16.y, r16.y, l(9.47867334e-01)
    let t402 = bitcast<f32>(r16i.y) * 0.94786733;
    r16i.y = bitcast<i32>(t402);
    // 637: log r16.y, r16.y
    let t403 = log2(bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t403);
    // 638: mul r16.y, r16.y, l(2.40000010e+00)
    let t404 = bitcast<f32>(r16i.y) * 2.4;
    r16i.y = bitcast<i32>(t404);
    // 639: exp r16.y, r16.y
    let t405 = exp2(bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t405);
    // 640: ge r15.w, l(4.04499993e-02), r15.w
    r15i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r15i.w));
    // 641: movc r15.w, r15.w, r16.x, r16.y
    r15i.w = select(r16i.y, r16i.x, (r15i.w != i32(0i)));
    // 642: mad r16.x, -r15.w, l(-5.00000000e-01), r14.w
    let t406 = (-bitcast<f32>(r15i.w)) * -0.5 + bitcast<f32>(r14i.w);
    r16i.x = bitcast<i32>(t406);
    // 643: mad r16.y, -r15.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t407 = (-bitcast<f32>(r15i.w)) * -0.5 + 1.0;
    r16i.y = bitcast<i32>(t407);
    // 644: div r16.x, r16.x, r16.y
    let t408 = bitcast<f32>(r16i.x) / bitcast<f32>(r16i.y);
    r16i.x = bitcast<i32>(t408);
    // 645: add r16.y, r16.x, l(2.00000003e-01)
    let t409 = bitcast<f32>(r16i.x) + 0.2;
    r16i.y = bitcast<i32>(t409);
    // 646: mul r16.xy, r16.xyxx, l(7.69230783e-01, 7.69230783e-01, 0.00000000e+00, 0.00000000e+00)
    let t410 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(0.7692308, 0.7692308);
    r16i.x = bitcast<i32>(t410.x);
    r16i.y = bitcast<i32>(t410.y);
    // 647: max r17.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t411 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r17i.x = bitcast<i32>(t411.x);
    r17i.y = bitcast<i32>(t411.y);
    r17i.z = bitcast<i32>(t411.z);
    // 648: min r17.xyz, r17.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t412 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r17i.x = bitcast<i32>(t412.x);
    r17i.y = bitcast<i32>(t412.y);
    r17i.z = bitcast<i32>(t412.z);
    // 649: dp3 r16.z, r17.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t413 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.z = bitcast<i32>(t413);
    // 650: ge r16.w, r17.y, r17.z
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.y) >= bitcast<f32>(r17i.z));
    // 651: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 652: add r18.xy, -r17.zyzz, r17.yzyy
    let t414 = (-vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r18i.x = bitcast<i32>(t414.x);
    r18i.y = bitcast<i32>(t414.y);
    // 653: mad r18.xy, r16.w, r18.xyxx, r17.zyzz
    let t415 = vec2<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y));
    r18i.x = bitcast<i32>(t415.x);
    r18i.y = bitcast<i32>(t415.y);
    // 654: ge r16.w, r17.x, r18.x
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r18i.x));
    // 655: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 656: mov r18.z, r17.x
    r18i.z = r17i.x;
    // 657: add r19.xyz, -r18.xyzx, r18.zyxz
    let t416 = (-vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z))) + vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x));
    r19.x = t416.x;
    r19.y = t416.y;
    r19.z = t416.z;
    // 658: mad r18.xyz, r16.w, r19.xyzx, r18.xyzx
    let t417 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * r19.xyz + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t417.x);
    r18i.y = bitcast<i32>(t417.y);
    r18i.z = bitcast<i32>(t417.z);
    // 659: min r16.w, r18.y, r18.z
    let t418 = min(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r16i.w = bitcast<i32>(t418);
    // 660: add r16.w, -r16.w, r18.x
    let t419 = (-bitcast<f32>(r16i.w)) + bitcast<f32>(r18i.x);
    r16i.w = bitcast<i32>(t419);
    // 661: add r17.w, r18.x, l(1.00000001e-10)
    r17.w = bitcast<f32>(r18i.x) + 1.0e-10;
    // 662: div r16.w, r16.w, r17.w
    let t420 = bitcast<f32>(r16i.w) / r17.w;
    r16i.w = bitcast<i32>(t420);
    // 663: mad r16.z, r16.z, l(-3.00000012e-01), l(3.00000012e-01)
    let t421 = bitcast<f32>(r16i.z) * -0.3 + 0.3;
    r16i.z = bitcast<i32>(t421);
    // 664: max r0.z, r0.z, l(0.00000000e+00)
    let t422 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t422);
    // 665: max r16.z, r0.z, r16.z
    let t423 = max(bitcast<f32>(r0i.z), bitcast<f32>(r16i.z));
    r16i.z = bitcast<i32>(t423);
    // 666: mul r17.xyz, r16.z, r17.xyzx
    let t424 = vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t424.x);
    r17i.y = bitcast<i32>(t424.y);
    r17i.z = bitcast<i32>(t424.z);
    // 667: mad r16.z, r16.w, l(2.50000000e-01), l(1.00000000e+00)
    let t425 = bitcast<f32>(r16i.w) * 0.25 + 1.0;
    r16i.z = bitcast<i32>(t425);
    // 668: mul r17.xyz, r16.z, r17.xyzx
    let t426 = vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t426.x);
    r17i.y = bitcast<i32>(t426.y);
    r17i.z = bitcast<i32>(t426.z);
    // 669: log r18.xyz, r17.xyzx
    let t427 = log2(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r18i.x = bitcast<i32>(t427.x);
    r18i.y = bitcast<i32>(t427.y);
    r18i.z = bitcast<i32>(t427.z);
    // 670: mul r19.xyz, r18.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t428 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r19.x = t428.x;
    r19.y = t428.y;
    r19.z = t428.z;
    // 671: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t429 = max(r19.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r19.x = t429.x;
    r19.y = t429.y;
    r19.z = t429.z;
    // 672: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t430 = min(r19.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r19.x = t430.x;
    r19.y = t430.y;
    r19.z = t430.z;
    // 673: mov_sat r17.xyz, r17.xyzx
    let t431 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t431.x);
    r17i.y = bitcast<i32>(t431.y);
    r17i.z = bitcast<i32>(t431.z);
    // 674: add r19.xyz, r19.xyzx, r17.xyzx
    let t432 = r19.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r19.x = t432.x;
    r19.y = t432.y;
    r19.z = t432.z;
    // 675: dp3 r16.z, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t433 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r16i.z = bitcast<i32>(t433);
    // 676: mad r11.w, r11.w, l(6.99999988e-01), l(3.00000012e-01)
    let t434 = bitcast<f32>(r11i.w) * 0.7 + 0.3;
    r11i.w = bitcast<i32>(t434);
    // 677: mad r16.z, r16.z, l(8.00000012e-01), l(2.00000003e-01)
    let t435 = bitcast<f32>(r16i.z) * 0.8 + 0.2;
    r16i.z = bitcast<i32>(t435);
    // 678: mul r11.w, r11.w, r16.z
    let t436 = bitcast<f32>(r11i.w) * bitcast<f32>(r16i.z);
    r11i.w = bitcast<i32>(t436);
    // 679: min r20.xy, r11.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t437 = min(vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)), vec2<f32>(1.0, 10.0));
    r20.x = t437.x;
    r20i.y = bitcast<i32>(t437.y);
    // 680: sample_indexable(texture2d) r11.w, r16.y, t11.xzwy, s12
    let t438 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)), 0.0).y;
    r11i.w = bitcast<i32>(t438);
    // 681: mad_sat r11.w, r11.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t439 = saturate(bitcast<f32>(r11i.w) * 1.2 + -0.3);
    r11i.w = bitcast<i32>(t439);
    // 682: sample_indexable(texture2d) r16.x, r16.x, t11.yxzw, s12
    let t440 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)), 0.0).y;
    r16i.x = bitcast<i32>(t440);
    // 683: mov_sat r16.xw, r16.xxxw
    let t441 = saturate(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)));
    r16i.x = bitcast<i32>(t441.x);
    r16i.w = bitcast<i32>(t441.y);
    // 684: add r16.y, -r20.x, l(1.00000000e+00)
    let t442 = (-r20.x) + 1.0;
    r16i.y = bitcast<i32>(t442);
    // 685: max r16.y, r12.x, r16.y
    let t443 = max(bitcast<f32>(r12i.x), bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t443);
    // 686: add r16.x, -r11.w, r16.x
    let t444 = (-bitcast<f32>(r11i.w)) + bitcast<f32>(r16i.x);
    r16i.x = bitcast<i32>(t444);
    // 687: mad r11.w, r16.y, r16.x, r11.w
    let t445 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t445);
    // 688: mul r13.xzw, r13.xxzw, l(1.00000000e+00, 0.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t446 = vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r13i.x = bitcast<i32>(t446.x);
    r13.z = t446.y;
    r13i.w = bitcast<i32>(t446.z);
    // 689: dp3 r13.x, r13.xzwx, r1.xyzx
    let t447 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r13i.x = bitcast<i32>(t447);
    // 690: add r13.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t448 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r13.z = t448.x;
    r13i.w = bitcast<i32>(t448.y);
    // 691: add_sat r13.z, r13.z, r13.z
    r13.z = saturate(r13.z + r13.z);
    // 692: mad_sat r4.y, -r4.y, r6.w, l(1.00000000e+00)
    r4.y = saturate((-r4.y) * r6.w + 1.0);
    // 693: mad r5.z, r13.y, r5.z, l(1.00000000e+00)
    r5.z = bitcast<f32>(r13i.y) * r5.z + 1.0;
    // 694: mul_sat r5.z, r5.z, l(5.00000000e-01)
    r5.z = saturate(r5.z * 0.5);
    // 695: add r6.w, -r12.x, l(1.00000000e+00)
    r6.w = (-bitcast<f32>(r12i.x)) + 1.0;
    // 696: max r5.z, r5.z, r6.w
    r5.z = max(r5.z, r6.w);
    // 697: mul r5.z, r11.w, r5.z
    r5.z = bitcast<f32>(r11i.w) * r5.z;
    // 698: add r6.w, r13.x, l(6.00000024e-01)
    r6.w = bitcast<f32>(r13i.x) + 0.6;
    // 699: mad_sat r6.w, r6.w, l(-4.16666651e+00), l(5.00000000e+00)
    r6.w = saturate(r6.w * -4.1666665 + 5.0);
    // 700: mul r5.z, r5.z, r6.w
    r5.z = r5.z * r6.w;
    // 701: mul r5.z, r13.z, r5.z
    r5.z = r13.z * r5.z;
    // 702: mul r6.w, r4.y, r5.z
    r6.w = r4.y * r5.z;
    // 703: mul r4.z, r4.z, r6.w
    let t449 = bitcast<f32>(r4i.z) * r6.w;
    r4i.z = bitcast<i32>(t449);
    // 704: mul r4.z, r5.z, r4.z
    let t450 = r5.z * bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t450);
    // 705: mad r21.xyzw, r20.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r21 = r20.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 706: add r5.z, r20.y, l(-1.00000000e+00)
    r5.z = bitcast<f32>(r20i.y) + -1.0;
    // 707: mul r5.z, r5.z, l(1.11111112e-01)
    r5.z = r5.z * 0.11111111;
    // 708: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 709: add r13.xyz, -r21.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t451 = (-r21.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13i.x = bitcast<i32>(t451.x);
    r13i.y = bitcast<i32>(t451.y);
    r13.z = t451.z;
    // 710: mad r13.xyz, r5.z, r13.xyzx, r21.xyzx
    let t452 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + r21.xyz;
    r13i.x = bitcast<i32>(t452.x);
    r13i.y = bitcast<i32>(t452.y);
    r13.z = t452.z;
    // 711: add r13.xyz, r12.y, r13.xyzx
    let t453 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t453.x);
    r13i.y = bitcast<i32>(t453.y);
    r13.z = t453.z;
    // 712: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t454 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t454.x);
    r13i.y = bitcast<i32>(t454.y);
    r13.z = t454.z;
    // 713: mad r16.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r7.xyzx
    let t455 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r7.xyz;
    r16i.x = bitcast<i32>(t455.x);
    r16i.y = bitcast<i32>(t455.y);
    r16i.z = bitcast<i32>(t455.z);
    // 714: dp3 r5.z, r16.xyzx, r16.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    // 715: max r5.z, r5.z, l(1.17549435e-38)
    r5.z = max(r5.z, 1.1754944e-38);
    // 716: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 717: mul r16.xyz, r5.z, r16.xyzx
    let t456 = r5.zzz * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t456.x);
    r16i.y = bitcast<i32>(t456.y);
    r16i.z = bitcast<i32>(t456.z);
    // 718: dp3 r5.z, r3.xyzx, r16.xyzx
    r5.z = dot(r3.xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    // 719: add r5.z, r5.z, l(3.00000000e+00)
    r5.z = r5.z + 3.0;
    // 720: mul_sat r5.z, r5.z, l(2.50000000e-01)
    r5.z = saturate(r5.z * 0.25);
    // 721: mad r16.xyz, r19.xyzx, r5.z, -r13.xyzx
    let t457 = r19.xyz * r5.zzz + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r16i.x = bitcast<i32>(t457.x);
    r16i.y = bitcast<i32>(t457.y);
    r16i.z = bitcast<i32>(t457.z);
    // 722: mad r16.xyz, r20.x, r16.xyzx, r13.xyzx
    let t458 = r20.xxx * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r16i.x = bitcast<i32>(t458.x);
    r16i.y = bitcast<i32>(t458.y);
    r16i.z = bitcast<i32>(t458.z);
    // 723: mad r5.z, r0.w, l(8.00000012e-01), r7.y
    r5.z = bitcast<f32>(r0i.w) * 0.8 + r7.y;
    // 724: mad_sat r5.z, r5.z, l(5.00000000e-01), l(3.00000012e-01)
    r5.z = saturate(r5.z * 0.5 + 0.3);
    // 725: mul r5.z, r9.w, r5.z
    r5.z = r9.w * r5.z;
    // 726: mul_sat r6.w, r8.w, cb4[17].y
    r6.w = saturate(bitcast<f32>(r8i.w) * m.ext[17].y);
    // 727: mul r5.w, r5.w, cb4[10].x
    let t459 = bitcast<f32>(r5i.w) * m.ext[10].x;
    r5i.w = bitcast<i32>(t459);
    // 728: sample_indexable(texture2d) r5.z, r5.z, t11.xyzw, s12
    r5.z = textureSampleLevel(lamp_tex, ramp_samp, r5.zz, 0.0).z;
    // 729: mul r5.z, r5.z, cb4[10].y
    r5.z = r5.z * m.ext[10].y;
    // 730: max r5.z, r5.z, r5.w
    r5.z = max(r5.z, bitcast<f32>(r5i.w));
    // 731: max r5.w, r8.w, l(0.00000000e+00)
    let t460 = max(bitcast<f32>(r8i.w), 0.0);
    r5i.w = bitcast<i32>(t460);
    // 732: mul_sat r5.w, r5.w, cb4[10].w
    let t461 = saturate(bitcast<f32>(r5i.w) * m.ext[10].w);
    r5i.w = bitcast<i32>(t461);
    // 733: max r5.z, r5.w, r5.z
    r5.z = max(bitcast<f32>(r5i.w), r5.z);
    // 734: max r5.z, r6.w, r5.z
    r5.z = max(r6.w, r5.z);
    // 735: add r5.w, r5.z, r15.x
    let t462 = r5.z + bitcast<f32>(r15i.x);
    r5i.w = bitcast<i32>(t462);
    // 736: min r5.w, r5.w, l(1.00000000e+00)
    let t463 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t463);
    // 737: mov_sat r20.yzw, r16.xxyz
    let t464 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r20i.y = bitcast<i32>(t464.x);
    r20i.z = bitcast<i32>(t464.y);
    r20i.w = bitcast<i32>(t464.z);
    // 738: mad r21.xyz, r20.yzwy, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t465 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t465.x;
    r21.y = t465.y;
    r21.z = t465.z;
    // 739: dp3 r9.w, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r9.w = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 740: add r22.xyz, -r21.xyzx, r9.w
    let t466 = (-r21.xyz) + r9.www;
    r22.x = t466.x;
    r22.y = t466.y;
    r22.z = t466.z;
    // 741: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t467 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t467.x;
    r21.y = t467.y;
    r21.z = t467.z;
    // 742: mad r22.xyz, r20.yzwy, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t468 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t468.x;
    r22.y = t468.y;
    r22.z = t468.z;
    // 743: dp3 r9.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r9.w = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 744: add r23.xyz, -r22.xyzx, r9.w
    let t469 = (-r22.xyz) + r9.www;
    r23.x = t469.x;
    r23.y = t469.y;
    r23.z = t469.z;
    // 745: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t470 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t470.x;
    r22.y = t470.y;
    r22.z = t470.z;
    // 746: add r22.xyz, -r21.xyzx, r22.xyzx
    let t471 = (-r21.xyz) + r22.xyz;
    r22.x = t471.x;
    r22.y = t471.y;
    r22.z = t471.z;
    // 747: mad r21.xyz, r12.x, r22.xyzx, r21.xyzx
    let t472 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * r22.xyz + r21.xyz;
    r21.x = t472.x;
    r21.y = t472.y;
    r21.z = t472.z;
    // 748: mad r22.xyz, r8.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t473 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t473.x;
    r22.y = t473.y;
    r22.z = t473.z;
    // 749: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 750: mad r9.w, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    r9.w = r22.x * 0.5 + 0.5;
    // 751: mul r23.xyz, r9.w, r14.xyzx
    let t474 = r9.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r23.x = t474.x;
    r23.y = t474.y;
    r23.z = t474.z;
    // 752: mul r11.w, cb4[15].y, l(8.99999976e-01)
    let t475 = m.ext[15].y * 0.9;
    r11i.w = bitcast<i32>(t475);
    // 753: mov_sat r11.w, r11.w
    let t476 = saturate(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t476);
    // 754: add r12.x, r11.w, l(5.00000000e-01)
    let t477 = bitcast<f32>(r11i.w) + 0.5;
    r12i.x = bitcast<i32>(t477);
    // 755: min r12.x, r12.x, l(1.00000000e+00)
    let t478 = min(bitcast<f32>(r12i.x), 1.0);
    r12i.x = bitcast<i32>(t478);
    // 756: add r12.y, r0.z, l(-1.00000000e+00)
    let t479 = bitcast<f32>(r0i.z) + -1.0;
    r12i.y = bitcast<i32>(t479);
    // 757: add_sat r17.w, -r12.y, l(1.00000000e+00)
    r17.w = saturate((-bitcast<f32>(r12i.y)) + 1.0);
    // 758: mul r4.z, r1.w, r4.z
    let t480 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t480);
    // 759: mad r14.xyz, r14.xyzx, r9.w, r21.xyzx
    let t481 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * r9.www + r21.xyz;
    r14i.x = bitcast<i32>(t481.x);
    r14i.y = bitcast<i32>(t481.y);
    r14i.z = bitcast<i32>(t481.z);
    // 760: mul r14.xyz, r4.z, r14.xyzx
    let t482 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t482.x);
    r14i.y = bitcast<i32>(t482.y);
    r14i.z = bitcast<i32>(t482.z);
    // 761: mul r14.xyz, r12.x, r14.xyzx
    let t483 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t483.x);
    r14i.y = bitcast<i32>(t483.y);
    r14i.z = bitcast<i32>(t483.z);
    // 762: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t484 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t484.x;
    r21.y = t484.y;
    r21.z = t484.z;
    // 763: dp3 r4.z, r21.xyzx, r21.xyzx
    let t485 = dot(r21.xyz, r21.xyz);
    r4i.z = bitcast<i32>(t485);
    // 764: sqrt r4.z, r4.z
    let t486 = sqrt(bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t486);
    // 765: mad r4.z, r4.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t487 = bitcast<f32>(r4i.z) * -0.06666667 + 1.0;
    r4i.z = bitcast<i32>(t487);
    // 766: max r4.z, r4.z, l(0.00000000e+00)
    let t488 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t488);
    // 767: mul r14.xyz, r4.z, r14.xyzx
    let t489 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t489.x);
    r14i.y = bitcast<i32>(t489.y);
    r14i.z = bitcast<i32>(t489.z);
    // 768: max r4.z, r15.y, r17.w
    let t490 = max(bitcast<f32>(r15i.y), r17.w);
    r4i.z = bitcast<i32>(t490);
    // 769: mul r14.xyz, r4.z, r14.xyzx
    let t491 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t491.x);
    r14i.y = bitcast<i32>(t491.y);
    r14i.z = bitcast<i32>(t491.z);
    // 770: mul_sat r14.xyz, r14.xyzx, cb0[7].xyzx
    let t492 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * ac_light_color().xyz);
    r14i.x = bitcast<i32>(t492.x);
    r14i.y = bitcast<i32>(t492.y);
    r14i.z = bitcast<i32>(t492.z);
    // 771: mul r21.xy, r11.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t493 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec2<f32>(-0.6, 0.8);
    r21.x = t493.x;
    r21.y = t493.y;
    // 772: mad r9.w, r11.w, l(6.70000017e-01), l(3.30000013e-01)
    r9.w = bitcast<f32>(r11i.w) * 0.67 + 0.33;
    // 773: add r12.x, -r3.w, l(1.00000000e+00)
    let t494 = (-r3.w) + 1.0;
    r12i.x = bitcast<i32>(t494);
    // 774: max r12.x, r12.x, l(9.99999975e-05)
    let t495 = max(bitcast<f32>(r12i.x), 0.0001);
    r12i.x = bitcast<i32>(t495);
    // 775: mul r17.w, r12.x, r12.x
    r17.w = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.x);
    // 776: mul r12.x, r12.x, r17.w
    let t496 = bitcast<f32>(r12i.x) * r17.w;
    r12i.x = bitcast<i32>(t496);
    // 777: mul r12.x, r12.x, l(2.50000000e-01)
    let t497 = bitcast<f32>(r12i.x) * 0.25;
    r12i.x = bitcast<i32>(t497);
    // 778: min r10.x, r12.x, l(1.00000000e+00)
    r10.x = min(bitcast<f32>(r12i.x), 1.0);
    // 779: movc r12.x, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r12i.x = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 780: mul r10.xy, r10.xyxx, r12.x
    let t498 = r10.xy * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r10.x = t498.x;
    r10.y = t498.y;
    // 781: mul r22.xw, r9.w, r10.xxxy
    let t499 = r9.ww * r10.xy;
    r22.x = t499.x;
    r22.w = t499.y;
    // 782: mad r24.xy, r20.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t500 = r20.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r24.x = t500.x;
    r24.y = t500.y;
    // 783: add r0.w, r0.w, r21.w
    let t501 = bitcast<f32>(r0i.w) + r21.w;
    r0i.w = bitcast<i32>(t501);
    // 784: add r12.x, -r24.x, l(1.00000000e+00)
    let t502 = (-r24.x) + 1.0;
    r12i.x = bitcast<i32>(t502);
    // 785: mul r0.w, r0.w, r12.x
    let t503 = bitcast<f32>(r0i.w) * bitcast<f32>(r12i.x);
    r0i.w = bitcast<i32>(t503);
    // 786: add r12.x, r21.w, r21.w
    let t504 = r21.w + r21.w;
    r12i.x = bitcast<i32>(t504);
    // 787: div r0.w, r0.w, r12.x
    let t505 = bitcast<f32>(r0i.w) / bitcast<f32>(r12i.x);
    r0i.w = bitcast<i32>(t505);
    // 788: add_sat r0.w, r0.w, r24.x
    let t506 = saturate(bitcast<f32>(r0i.w) + r24.x);
    r0i.w = bitcast<i32>(t506);
    // 789: min r0.w, r20.x, r0.w
    let t507 = min(r20.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t507);
    // 790: add r8.xyz, r8.xyzx, -r13.xyzx
    let t508 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r8i.x = bitcast<i32>(t508.x);
    r8i.y = bitcast<i32>(t508.y);
    r8.z = t508.z;
    // 791: mad r8.xyz, r0.w, r8.xyzx, r13.xyzx
    let t509 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r8i.x = bitcast<i32>(t509.x);
    r8i.y = bitcast<i32>(t509.y);
    r8.z = t509.z;
    // 792: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t510 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t510);
    // 793: dp3 r12.x, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t511 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(0.299, 0.587, 0.114));
    r12i.x = bitcast<i32>(t511);
    // 794: mad r17.w, r8.w, l(-5.00000000e-01), r21.x
    r17.w = bitcast<f32>(r8i.w) * -0.5 + r21.x;
    // 795: add r0.w, r0.w, r17.w
    let t512 = bitcast<f32>(r0i.w) + r17.w;
    r0i.w = bitcast<i32>(t512);
    // 796: add r0.w, r0.w, l(3.00000012e-01)
    let t513 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t513);
    // 797: add r21.xzw, -r8.xxyz, r12.x
    let t514 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r21.x = t514.x;
    r21.z = t514.y;
    r21.w = t514.z;
    // 798: mad r8.xyz, r0.w, r21.xzwx, r8.xyzx
    let t515 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t515.x);
    r8i.y = bitcast<i32>(t515.y);
    r8.z = t515.z;
    // 799: mov r7.w, l(1.00000000e+00)
    r7.w = 1.0;
    // 800: dp4 r25.x, cb2[25].xyzw, r7.xyzw
    r25.x = dot(ac_sh(0).xyzw, r7.xyzw);
    // 801: dp4 r25.y, cb2[26].xyzw, r7.xyzw
    r25.y = dot(ac_sh(1).xyzw, r7.xyzw);
    // 802: dp4 r25.z, cb2[27].xyzw, r7.xyzw
    r25.z = dot(ac_sh(2).xyzw, r7.xyzw);
    // 803: mul r26.xyzw, r7.yzzx, r7.xyzz
    r26 = r7.yzzx * r7.xyzz;
    // 804: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 805: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 806: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 807: mul r0.w, r7.y, r7.y
    let t516 = r7.y * r7.y;
    r0i.w = bitcast<i32>(t516);
    // 808: mad r0.w, r7.x, r7.x, -r0.w
    let t517 = r7.x * r7.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t517);
    // 809: mad r21.xzw, cb2[31].xxyz, r0.w, r27.xxyz
    let t518 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r27.xyz;
    r21.x = t518.x;
    r21.z = t518.y;
    r21.w = t518.z;
    // 810: add r21.xzw, r21.xxzw, r25.xxyz
    let t519 = r21.xzw + r25.xyz;
    r21.x = t519.x;
    r21.z = t519.y;
    r21.w = t519.z;
    // 811: max r21.xzw, r21.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t520 = max(r21.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r21.x = t520.x;
    r21.z = t520.y;
    r21.w = t520.z;
    // 812: dp3 r0.w, r21.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t521 = dot(r21.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t521);
    // 813: add r24.xzw, -r21.xxzw, r0.w
    let t522 = (-r21.xzw) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t522.x;
    r24.z = t522.y;
    r24.w = t522.z;
    // 814: mad_sat r21.xzw, r24.xxzw, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r21.xxzw
    let t523 = saturate(r24.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r21.xzw);
    r21.x = t523.x;
    r21.z = t523.y;
    r21.w = t523.z;
    // 815: mad r0.w, -r8.w, cb4[10].z, l(1.00000000e+00)
    let t524 = (-bitcast<f32>(r8i.w)) * m.ext[10].z + 1.0;
    r0i.w = bitcast<i32>(t524);
    // 816: max r0.w, r0.w, l(7.50000000e-01)
    let t525 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t525);
    // 817: min r0.w, r0.w, l(1.00000000e+00)
    let t526 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t526);
    // 818: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t527 = max(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r18i.x = bitcast<i32>(t527.x);
    r18i.y = bitcast<i32>(t527.y);
    r18i.z = bitcast<i32>(t527.z);
    // 819: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t528 = min(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r18i.x = bitcast<i32>(t528.x);
    r18i.y = bitcast<i32>(t528.y);
    r18i.z = bitcast<i32>(t528.z);
    // 820: add r17.xyz, r17.xyzx, r18.xyzx
    let t529 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r17i.x = bitcast<i32>(t529.x);
    r17i.y = bitcast<i32>(t529.y);
    r17i.z = bitcast<i32>(t529.z);
    // 821: max r7.w, r17.y, r17.x
    r7.w = max(bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    // 822: max r7.w, r17.z, r7.w
    r7.w = max(bitcast<f32>(r17i.z), r7.w);
    // 823: min r7.w, r7.w, l(2.09999990e+00)
    r7.w = min(r7.w, 2.1);
    // 824: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 825: mad r7.w, r7.w, l(4.54545438e-01), l(5.00000000e-01)
    r7.w = r7.w * 0.45454544 + 0.5;
    // 826: max r7.w, r7.w, l(5.00000000e-01)
    r7.w = max(r7.w, 0.5);
    // 827: mad r17.xyz, r21.xzwx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t530 = r21.xzw * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t530.x);
    r17i.y = bitcast<i32>(t530.y);
    r17i.z = bitcast<i32>(t530.z);
    // 828: mad r17.xyz, r7.w, r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t531 = r7.www * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r17i.x = bitcast<i32>(t531.x);
    r17i.y = bitcast<i32>(t531.y);
    r17i.z = bitcast<i32>(t531.z);
    // 829: add r0.w, -r22.y, r22.z
    let t532 = (-r22.y) + r22.z;
    r0i.w = bitcast<i32>(t532);
    // 830: mad r18.xyz, r17.xyzx, r0.w, r22.y
    let t533 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r22.yyy;
    r18i.x = bitcast<i32>(t533.x);
    r18i.y = bitcast<i32>(t533.y);
    r18i.z = bitcast<i32>(t533.z);
    // 831: mul r21.xzw, r0.z, r2.xxyz
    let t534 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r21.x = t534.x;
    r21.z = t534.y;
    r21.w = t534.z;
    // 832: max r0.w, r21.z, r21.x
    let t535 = max(r21.z, r21.x);
    r0i.w = bitcast<i32>(t535);
    // 833: max r0.w, r21.w, r0.w
    let t536 = max(r21.w, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t536);
    // 834: mul r0.w, r0.w, r0.z
    let t537 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t537);
    // 835: max r0.w, r0.w, l(0.00000000e+00)
    let t538 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t538);
    // 836: min r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 2.00000000e+00)
    let t539 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 2.0));
    r0i.z = bitcast<i32>(t539.x);
    r0i.w = bitcast<i32>(t539.y);
    // 837: mad r8.xyz, r8.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t540 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r8i.x = bitcast<i32>(t540.x);
    r8i.y = bitcast<i32>(t540.y);
    r8.z = t540.z;
    // 838: add r0.w, r0.w, l(-1.00000000e+00)
    let t541 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t541);
    // 839: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t542 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t542);
    // 840: add r21.xzw, -r8.xxyz, r18.xxyz
    let t543 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r21.x = t543.x;
    r21.z = t543.y;
    r21.w = t543.z;
    // 841: mad r8.xyz, r0.w, r21.xzwx, r8.xyzx
    let t544 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t544.x);
    r8i.y = bitcast<i32>(t544.y);
    r8.z = t544.z;
    // 842: mad r10.xy, -r9.w, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t545 = (-r9.ww) * r10.xy + vec2<f32>(1.0, 1.0);
    r10.x = t545.x;
    r10.y = t545.y;
    // 843: mad r21.xz, r8.w, l(-9.99999940e-02, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00), l(5.00000000e-01, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00)
    let t546 = vec2<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r21.x = t546.x;
    r21.z = t546.y;
    // 844: add r0.w, -r21.x, l(1.00000000e+00)
    let t547 = (-r21.x) + 1.0;
    r0i.w = bitcast<i32>(t547);
    // 845: mad r17.xyz, r17.xyzx, r0.w, r21.x
    let t548 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r21.xxx;
    r17i.x = bitcast<i32>(t548.x);
    r17i.y = bitcast<i32>(t548.y);
    r17i.z = bitcast<i32>(t548.z);
    // 846: dp3 r0.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t549 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t549);
    // 847: add r24.xzw, -r17.xxyz, r0.w
    let t550 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t550.x;
    r24.z = t550.y;
    r24.w = t550.z;
    // 848: mad_sat r17.xyz, r21.z, r24.xzwx, r17.xyzx
    let t551 = saturate(r21.zzz * r24.xzw + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t551.x);
    r17i.y = bitcast<i32>(t551.y);
    r17i.z = bitcast<i32>(t551.z);
    // 849: mul r0.w, r20.x, r5.w
    let t552 = r20.x * bitcast<f32>(r5i.w);
    r0i.w = bitcast<i32>(t552);
    // 850: mul r0.w, r11.w, r0.w
    let t553 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t553);
    // 851: mul r7.w, r0.w, l(7.50000000e-01)
    r7.w = bitcast<f32>(r0i.w) * 0.75;
    // 852: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t554 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t554);
    // 853: add r5.w, -r5.w, l(1.00000000e+00)
    let t555 = (-bitcast<f32>(r5i.w)) + 1.0;
    r5i.w = bitcast<i32>(t555);
    // 854: add r5.w, r10.w, r5.w
    let t556 = bitcast<f32>(r10i.w) + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t556);
    // 855: min r5.w, r5.w, l(1.00000000e+00)
    let t557 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t557);
    // 856: add r5.w, r5.w, l(-1.00000000e+00)
    let t558 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t558);
    // 857: mad r5.w, r21.y, r5.w, l(1.00000000e+00)
    let t559 = r21.y * bitcast<f32>(r5i.w) + 1.0;
    r5i.w = bitcast<i32>(t559);
    // 858: mad r6.w, r6.w, l(-6.99999988e-01), l(1.00000000e+00)
    r6.w = r6.w * -0.7 + 1.0;
    // 859: min r5.w, r5.w, r6.w
    let t560 = min(bitcast<f32>(r5i.w), r6.w);
    r5i.w = bitcast<i32>(t560);
    // 860: mul r5.w, r20.x, r5.w
    let t561 = r20.x * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t561);
    // 861: add r21.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t562 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r21.x = t562.x;
    r21.y = t562.y;
    r21.z = t562.z;
    // 862: mad r21.xyz, r5.w, r21.xyzx, r8.xyzx
    let t563 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r21.xyz + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r21.x = t563.x;
    r21.y = t563.y;
    r21.z = t563.z;
    // 863: mov_sat r18.xyz, r18.xyzx
    let t564 = saturate(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r18i.x = bitcast<i32>(t564.x);
    r18i.y = bitcast<i32>(t564.y);
    r18i.z = bitcast<i32>(t564.z);
    // 864: add r16.xyz, r16.xyzx, -r20.yzwy
    let t565 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)));
    r16i.x = bitcast<i32>(t565.x);
    r16i.y = bitcast<i32>(t565.y);
    r16i.z = bitcast<i32>(t565.z);
    // 865: mad r16.xyz, r15.y, r16.xyzx, r20.yzwy
    let t566 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w));
    r16i.x = bitcast<i32>(t566.x);
    r16i.y = bitcast<i32>(t566.y);
    r16i.z = bitcast<i32>(t566.z);
    // 866: max r5.w, r19.y, r19.x
    let t567 = max(r19.y, r19.x);
    r5i.w = bitcast<i32>(t567);
    // 867: max r5.w, r19.z, r5.w
    let t568 = max(r19.z, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t568);
    // 868: min r19.xy, r5.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t569 = min(vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), vec2<f32>(10.0, 7.0));
    r19.x = t569.x;
    r19.y = t569.y;
    // 869: mad r16.xyz, r18.xyzx, r24.y, r16.xyzx
    let t570 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * r24.yyy + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t570.x);
    r16i.y = bitcast<i32>(t570.y);
    r16i.z = bitcast<i32>(t570.z);
    // 870: dp3 r5.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t571 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t571);
    // 871: add r6.w, r19.x, l(-1.00000000e+00)
    r6.w = r19.x + -1.0;
    // 872: add r19.xzw, -r16.xxyz, r5.w
    let t572 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r19.x = t572.x;
    r19.z = t572.y;
    r19.w = t572.z;
    // 873: mad r19.xzw, -r6.w, r19.xxzw, r16.xxyz
    let t573 = (-r6.www) * r19.xzw + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r19.x = t573.x;
    r19.z = t573.y;
    r19.w = t573.z;
    // 874: add r24.xyz, -r20.yzwy, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t574 = (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w))) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r24.x = t574.x;
    r24.y = t574.y;
    r24.z = t574.z;
    // 875: mad_sat r24.xyz, r2.w, r24.xyzx, r20.yzwy
    let t575 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r24.xyz + vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)));
    r24.x = t575.x;
    r24.y = t575.y;
    r24.z = t575.z;
    // 876: dp3 r2.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t576 = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t576);
    // 877: add r25.xyz, -r24.xyzx, r2.w
    let t577 = (-r24.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r25.x = t577.x;
    r25.y = t577.y;
    r25.z = t577.z;
    // 878: mad r24.xyz, r0.z, r25.xyzx, r24.xyzx
    let t578 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r25.xyz + r24.xyz;
    r24.x = t578.x;
    r24.y = t578.y;
    r24.z = t578.z;
    // 879: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t579 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t579);
    // 880: add r2.w, r16.w, r19.y
    let t580 = bitcast<f32>(r16i.w) + r19.y;
    r2i.w = bitcast<i32>(t580);
    // 881: add r0.z, r0.z, r2.w
    let t581 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t581);
    // 882: add r0.z, r0.z, l(-8.00000012e-01)
    let t582 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t582);
    // 883: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t583 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t583);
    // 884: max r0.z, r0.z, l(3.30000013e-01)
    let t584 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t584);
    // 885: min r0.z, r0.z, l(1.00000000e+00)
    let t585 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t585);
    // 886: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t586 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.x = bitcast<i32>(t586);
    // 887: add r2.yzw, r18.xxyz, r24.xxyz
    let t587 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r24.xyz;
    r2i.y = bitcast<i32>(t587.x);
    r2i.z = bitcast<i32>(t587.y);
    r2i.w = bitcast<i32>(t587.z);
    // 888: mul_sat r2.yzw, r0.z, r2.yyzw
    let t588 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t588.x);
    r2i.z = bitcast<i32>(t588.y);
    r2i.w = bitcast<i32>(t588.z);
    // 889: mul r0.z, r20.x, r16.w
    let t589 = r20.x * bitcast<f32>(r16i.w);
    r0i.z = bitcast<i32>(t589);
    // 890: mul_sat r0.z, r2.x, r0.z
    let t590 = saturate(bitcast<f32>(r2i.x) * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t590);
    // 891: add r18.xyz, -r2.yzwy, r13.xyzx
    let t591 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r18i.x = bitcast<i32>(t591.x);
    r18i.y = bitcast<i32>(t591.y);
    r18i.z = bitcast<i32>(t591.z);
    // 892: mad r2.xyw, r0.z, r18.yzyx, r2.zwzy
    let t592 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.x)) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t592.x);
    r2i.y = bitcast<i32>(t592.y);
    r2i.w = bitcast<i32>(t592.z);
    // 893: ge r0.z, r2.x, r2.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 894: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 895: mov r18.xy, r2.yxyy
    let t593 = r2i.yx;
    r18i.x = t593.x;
    r18i.y = t593.y;
    // 896: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t594 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t594.x;
    r18i.w = t594.y;
    // 897: add r24.xy, r2.xyxx, -r18.xyxx
    let t595 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r24.x = t595.x;
    r24.y = t595.y;
    // 898: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t596 = vec2<f32>(1.0, -1.0);
    r24.z = t596.x;
    r24.w = t596.y;
    // 899: mad r18.xyzw, r0.z, r24.xyzw, r18.xyzw
    let t597 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r24.xyzw + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t597.x);
    r18i.y = bitcast<i32>(t597.y);
    r18i.z = bitcast<i32>(t597.z);
    r18i.w = bitcast<i32>(t597.w);
    // 900: ge r0.z, r2.w, r18.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r18i.x));
    // 901: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 902: mov r2.xyz, r18.xywx
    let t598 = r18i.xyw;
    r2i.x = t598.x;
    r2i.y = t598.y;
    r2i.z = t598.z;
    // 903: mov r18.xyw, r2.wywx
    let t599 = r2i.wyx;
    r18i.x = t599.x;
    r18i.y = t599.y;
    r18i.w = t599.z;
    // 904: add r18.xyzw, -r2.xyzw, r18.xyzw
    let t600 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t600.x);
    r18i.y = bitcast<i32>(t600.y);
    r18i.z = bitcast<i32>(t600.z);
    r18i.w = bitcast<i32>(t600.w);
    // 905: mad r2.xyzw, r0.z, r18.xyzw, r2.xyzw
    let t601 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t601.x);
    r2i.y = bitcast<i32>(t601.y);
    r2i.z = bitcast<i32>(t601.z);
    r2i.w = bitcast<i32>(t601.w);
    // 906: min r0.z, r2.y, r2.w
    let t602 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t602);
    // 907: add r0.z, -r0.z, r2.x
    let t603 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t603);
    // 908: add r2.y, -r2.y, r2.w
    let t604 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t604);
    // 909: mad r2.w, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t605 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t605);
    // 910: div r2.y, r2.y, r2.w
    let t606 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t606);
    // 911: add r2.y, r2.y, r2.z
    let t607 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t607);
    // 912: add r2.z, r2.x, l(1.00000001e-10)
    let t608 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t608);
    // 913: div r0.z, r0.z, r2.z
    let t609 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.z);
    r0i.z = bitcast<i32>(t609);
    // 914: ge r2.z, r16.y, r16.z
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 915: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 916: add r2.w, -r16.z, r16.y
    let t610 = (-bitcast<f32>(r16i.z)) + bitcast<f32>(r16i.y);
    r2i.w = bitcast<i32>(t610);
    // 917: mad r2.z, r2.z, r2.w, r16.z
    let t611 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + bitcast<f32>(r16i.z);
    r2i.z = bitcast<i32>(t611);
    // 918: ge r2.w, r16.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r2i.z));
    // 919: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 920: add r5.w, -r2.z, r16.x
    let t612 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r16i.x);
    r5i.w = bitcast<i32>(t612);
    // 921: mad r2.z, r2.w, r5.w, r2.z
    let t613 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t613);
    // 922: min r2.x, r2.x, r2.z
    let t614 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t614);
    // 923: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t615 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t615.x);
    r2i.z = bitcast<i32>(t615.y);
    r2i.w = bitcast<i32>(t615.z);
    // 924: frc r2.yzw, r2.yyzw
    let t616 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t616.x);
    r2i.z = bitcast<i32>(t616.y);
    r2i.w = bitcast<i32>(t616.z);
    // 925: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t617 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t617.x);
    r2i.z = bitcast<i32>(t617.y);
    r2i.w = bitcast<i32>(t617.z);
    // 926: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t618 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t618.x);
    r2i.z = bitcast<i32>(t618.y);
    r2i.w = bitcast<i32>(t618.z);
    // 927: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t619 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t619.x);
    r2i.z = bitcast<i32>(t619.y);
    r2i.w = bitcast<i32>(t619.z);
    // 928: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t620 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t620.x);
    r2i.z = bitcast<i32>(t620.y);
    r2i.w = bitcast<i32>(t620.z);
    // 929: min r0.z, r5.z, l(1.00000000e+00)
    let t621 = min(r5.z, 1.0);
    r0i.z = bitcast<i32>(t621);
    // 930: mul r5.z, r12.y, l(5.00000000e-01)
    r5.z = bitcast<f32>(r12i.y) * 0.5;
    // 931: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 932: min r5.z, r5.z, l(5.00000000e-01)
    r5.z = min(r5.z, 0.5);
    // 933: mad_sat r5.w, r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t622 = saturate(bitcast<f32>(r13i.w) * -0.5 + 1.0);
    r5i.w = bitcast<i32>(t622);
    // 934: add r0.z, r0.z, -r5.w
    let t623 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t623);
    // 935: mad_sat r0.z, r5.z, r0.z, r5.w
    let t624 = saturate(r5.z * bitcast<f32>(r0i.z) + bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t624);
    // 936: mov_sat r12.y, r12.y
    let t625 = saturate(bitcast<f32>(r12i.y));
    r12i.y = bitcast<i32>(t625);
    // 937: mul r5.z, r12.y, r15.x
    r5.z = bitcast<f32>(r12i.y) * bitcast<f32>(r15i.x);
    // 938: max r0.z, r0.z, r5.z
    let t626 = max(bitcast<f32>(r0i.z), r5.z);
    r0i.z = bitcast<i32>(t626);
    // 939: mad r2.xyz, r2.x, r2.yzwy, -r19.xzwx
    let t627 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-r19.xzw);
    r2i.x = bitcast<i32>(t627.x);
    r2i.y = bitcast<i32>(t627.y);
    r2i.z = bitcast<i32>(t627.z);
    // 940: mad r2.xyz, r0.z, r2.xyzx, r19.xzwx
    let t628 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r19.xzw;
    r2i.x = bitcast<i32>(t628.x);
    r2i.y = bitcast<i32>(t628.y);
    r2i.z = bitcast<i32>(t628.z);
    // 941: mad r0.z, r15.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t629 = bitcast<f32>(r15i.w) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t629);
    // 942: add_sat r2.w, r14.w, l(2.00000003e-01)
    let t630 = saturate(bitcast<f32>(r14i.w) + 0.2);
    r2i.w = bitcast<i32>(t630);
    // 943: add r2.w, r0.z, r2.w
    let t631 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t631);
    // 944: mul r2.w, r2.w, l(-4.00000006e-01)
    let t632 = bitcast<f32>(r2i.w) * -0.4;
    r2i.w = bitcast<i32>(t632);
    // 945: add r0.z, r0.z, r0.z
    let t633 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t633);
    // 946: div r0.z, r2.w, r0.z
    let t634 = bitcast<f32>(r2i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t634);
    // 947: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t635 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t635);
    // 948: mul r0.z, r12.z, r0.z
    let t636 = r12.z * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t636);
    // 949: mul r0.z, r1.w, r0.z
    let t637 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t637);
    // 950: mul r0.z, r11.w, r0.z
    let t638 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t638);
    // 951: mul r0.z, r4.y, r0.z
    let t639 = r4.y * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t639);
    // 952: mul r1.w, r4.z, r0.z
    let t640 = bitcast<f32>(r4i.z) * bitcast<f32>(r0i.z);
    r1i.w = bitcast<i32>(t640);
    // 953: mad r12.xyz, r13.xyzx, r22.x, r10.x
    let t641 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) * r22.xxx + r10.xxx;
    r12i.x = bitcast<i32>(t641.x);
    r12i.y = bitcast<i32>(t641.y);
    r12.z = t641.z;
    // 954: mad r8.xyz, r8.xyzx, r22.w, r10.y
    let t642 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * r22.www + r10.yyy;
    r8i.x = bitcast<i32>(t642.x);
    r8i.y = bitcast<i32>(t642.y);
    r8.z = t642.z;
    // 955: mul r8.xyz, r8.xyzx, r12.xyzx
    let t643 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r8i.x = bitcast<i32>(t643.x);
    r8i.y = bitcast<i32>(t643.y);
    r8.z = t643.z;
    // 956: mad r12.xyz, r17.xyzx, r7.w, r0.w
    let t644 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r7.www + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r12i.x = bitcast<i32>(t644.x);
    r12i.y = bitcast<i32>(t644.y);
    r12.z = t644.z;
    // 957: mul r8.xyz, r8.xyzx, r12.xyzx
    let t645 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r8i.x = bitcast<i32>(t645.x);
    r8i.y = bitcast<i32>(t645.y);
    r8.z = t645.z;
    // 958: mul r8.xyz, r21.xyzx, r8.xyzx
    let t646 = r21.xyz * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t646.x);
    r8i.y = bitcast<i32>(t646.y);
    r8.z = t646.z;
    // 959: mad r2.xyz, r8.xyzx, r2.xyzx, r23.xyzx
    let t647 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r23.xyz;
    r2i.x = bitcast<i32>(t647.x);
    r2i.y = bitcast<i32>(t647.y);
    r2i.z = bitcast<i32>(t647.z);
    // 960: lt r0.w, l(5.00000000e-01), r1.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r1i.w));
    // 961: mad r0.z, r0.z, r4.z, l(-5.00000000e-01)
    let t648 = bitcast<f32>(r0i.z) * bitcast<f32>(r4i.z) + -0.5;
    r0i.z = bitcast<i32>(t648);
    // 962: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t649 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t649);
    // 963: add r8.xyz, -r20.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t650 = (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w))) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t650.x);
    r8i.y = bitcast<i32>(t650.y);
    r8.z = t650.z;
    // 964: mad r8.xyz, -r0.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t651 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t651.x);
    r8i.y = bitcast<i32>(t651.y);
    r8.z = t651.z;
    // 965: add r0.z, r1.w, r1.w
    let t652 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r0i.z = bitcast<i32>(t652);
    // 966: mul r12.xyz, r20.yzwy, r0.z
    let t653 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r12i.x = bitcast<i32>(t653.x);
    r12i.y = bitcast<i32>(t653.y);
    r12.z = t653.z;
    // 967: movc_sat r8.xyz, r0.w, r8.xyzx, r12.xyzx
    let t654 = saturate(select(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), (r0i.www != vec3<i32>(0i))));
    r8i.x = bitcast<i32>(t654.x);
    r8i.y = bitcast<i32>(t654.y);
    r8.z = t654.z;
    // 968: mad r2.xyz, r11.xyzx, r2.xyzx, r8.xyzx
    let t655 = r11.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r2i.x = bitcast<i32>(t655.x);
    r2i.y = bitcast<i32>(t655.y);
    r2i.z = bitcast<i32>(t655.z);
    // 969: add r2.xyz, r2.xyzx, r14.xyzx
    let t656 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r2i.x = bitcast<i32>(t656.x);
    r2i.y = bitcast<i32>(t656.y);
    r2i.z = bitcast<i32>(t656.z);
    // 970: min r0.z, r10.w, l(1.00000000e+00)
    let t657 = min(bitcast<f32>(r10i.w), 1.0);
    r0i.z = bitcast<i32>(t657);
    // 971: max r0.z, r0.z, l(9.80000019e-01)
    let t658 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t658);
    // 972: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t659 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2i.x = bitcast<i32>(t659.x);
    r2i.y = bitcast<i32>(t659.y);
    r2i.z = bitcast<i32>(t659.z);
    // 973: min r2.xyz, r0.z, r2.xyzx
    let t660 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t660.x);
    r2i.y = bitcast<i32>(t660.y);
    r2i.z = bitcast<i32>(t660.z);
    // 974: mad r3.xyz, r7.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t661 = r7.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t661.x;
    r3.y = t661.y;
    r3.z = t661.z;
    // 975: dp3 r0.z, r3.xyzx, r3.xyzx
    let t662 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t662);
    // 976: max r0.z, r0.z, l(1.17549435e-38)
    let t663 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t663);
    // 977: rsq r0.z, r0.z
    let t664 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t664);
    // 978: mul r3.xyz, r0.z, r3.xyzx
    let t665 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t665.x;
    r3.y = t665.y;
    r3.z = t665.z;
    // 979: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t666 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t666);
    // 980: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t667 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t667);
    // 981: add r3.xyz, r0.w, -cb0[7].xyzx
    let t668 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t668.x;
    r3.y = t668.y;
    r3.z = t668.z;
    // 982: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t669 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t669.x;
    r3.y = t669.y;
    r3.z = t669.z;
    // 983: mad r7.xyz, r9.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t670 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r7.x = t670.x;
    r7.y = t670.y;
    r7.z = t670.z;
    // 984: dp3 r0.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t671 = dot(r7.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t671);
    // 985: add r8.xyz, -r7.xyzx, r0.w
    let t672 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r8i.x = bitcast<i32>(t672.x);
    r8i.y = bitcast<i32>(t672.y);
    r8.z = t672.z;
    // 986: add_sat r7.xyz, r7.xyzx, -r8.xyzx
    let t673 = saturate(r7.xyz + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)));
    r7.x = t673.x;
    r7.y = t673.y;
    r7.z = t673.z;
    // 987: dp3 r0.w, v9.xyzx, r1.xyzx
    let t674 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t674);
    // 988: mad r1.x, cb4[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t675 = m.ext[15].z * 0.8 + 0.2;
    r1i.x = bitcast<i32>(t675);
    // 989: add r1.yzw, -r2.xxyz, cb4[14].xxyz
    let t676 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[14].xyz;
    r1i.y = bitcast<i32>(t676.x);
    r1i.z = bitcast<i32>(t676.y);
    r1i.w = bitcast<i32>(t676.z);
    // 990: mad r1.xyz, r1.x, r1.yzwy, r2.xyzx
    let t677 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t677.x);
    r1i.y = bitcast<i32>(t677.y);
    r1i.z = bitcast<i32>(t677.z);
    // 991: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t678 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t678.x);
    r1i.y = bitcast<i32>(t678.y);
    r1i.z = bitcast<i32>(t678.z);
    // 992: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t679 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1i.x = bitcast<i32>(t679.x);
    r1i.y = bitcast<i32>(t679.y);
    r1i.z = bitcast<i32>(t679.z);
    // 993: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t680 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t680);
    // 994: mul r0.z, r0.z, cb4[16].x
    let t681 = bitcast<f32>(r0i.z) * m.ext[16].x;
    r0i.z = bitcast<i32>(t681);
    // 995: mul r3.xyz, r3.xyzx, r0.z
    let t682 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3.x = t682.x;
    r3.y = t682.y;
    r3.z = t682.z;
    // 996: mul r3.xyz, r7.xyzx, r3.xyzx
    let t683 = r7.xyz * r3.xyz;
    r3.x = t683.x;
    r3.y = t683.y;
    r3.z = t683.z;
    // 997: max r0.z, r3.w, r0.w
    let t684 = max(r3.w, bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t684);
    // 998: add r0.z, r0.z, l(5.00000000e-01)
    let t685 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t685);
    // 999: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t686 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t686);
    // 1000: mul r0.z, r0.z, r10.z
    let t687 = bitcast<f32>(r0i.z) * r10.z;
    r0i.z = bitcast<i32>(t687);
    // 1001: mad r2.xyz, r3.xyzx, r0.z, r2.xyzx
    let t688 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t688.x);
    r2i.y = bitcast<i32>(t688.y);
    r2i.z = bitcast<i32>(t688.z);
    // 1002: add r3.xyz, -r1.xyzx, r2.xyzx
    let t689 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t689.x;
    r3.y = t689.y;
    r3.z = t689.z;
    // 1003: mad r3.xyz, r12.w, r3.xyzx, r1.xyzx
    let t690 = r12.www * r3.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3.x = t690.x;
    r3.y = t690.y;
    r3.z = t690.z;
    // 1004: add r0.z, -r4.w, l(1.00000000e+00)
    let t691 = (-r4.w) + 1.0;
    r0i.z = bitcast<i32>(t691);
    // 1005: mul r0.z, r0.z, cb4[19].z
    let t692 = bitcast<f32>(r0i.z) * m.ext[19].z;
    r0i.z = bitcast<i32>(t692);
    // 1006: mul r0.z, r0.z, cb4[19].w
    let t693 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t693);
    // 1007: mul_sat r0.w, r0.z, l(4.00000000e+00)
    let t694 = saturate(bitcast<f32>(r0i.z) * 4.0);
    r0i.w = bitcast<i32>(t694);
    // 1008: mul r0.w, r0.w, cb4[18].x
    let t695 = bitcast<f32>(r0i.w) * m.ext[18].x;
    r0i.w = bitcast<i32>(t695);
    // 1009: add r3.xyz, -r2.xyzx, r3.xyzx
    let t696 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t696.x;
    r3.y = t696.y;
    r3.z = t696.z;
    // 1010: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t697 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t697.x);
    r2i.y = bitcast<i32>(t697.y);
    r2i.z = bitcast<i32>(t697.z);
    // 1011: mad r1.xyz, r4.x, r1.xyzx, -r2.xyzx
    let t698 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t698.x);
    r1i.y = bitcast<i32>(t698.y);
    r1i.z = bitcast<i32>(t698.z);
    // 1012: mad r1.xyz, r4.x, r1.xyzx, r2.xyzx
    let t699 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t699.x);
    r1i.y = bitcast<i32>(t699.y);
    r1i.z = bitcast<i32>(t699.z);
    // 1013: add r2.xyz, -r1.xyzx, r6.xyzx
    let t700 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r6.xyz;
    r2i.x = bitcast<i32>(t700.x);
    r2i.y = bitcast<i32>(t700.y);
    r2i.z = bitcast<i32>(t700.z);
    // 1014: mad o0.xyz, cb4[15].x, r2.xyzx, r1.xyzx
    let t701 = m.ext[15].xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t701.x;
    o0.y = t701.y;
    o0.z = t701.z;
    // 1015: mad r1.xyzw, v5.xyzw, cb4[8].xyxy, cb4[8].zwzw
    let t702 = v5.xyzw * m.ext[8].xyxy + m.ext[8].zwzw;
    r1i.x = bitcast<i32>(t702.x);
    r1i.y = bitcast<i32>(t702.y);
    r1i.z = bitcast<i32>(t702.z);
    r1i.w = bitcast<i32>(t702.w);
    // 1016: add r1.zw, -r1.xxxy, r1.zzzw
    let t703 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.z = bitcast<i32>(t703.x);
    r1i.w = bitcast<i32>(t703.y);
    // 1017: mad r1.xy, cb4[17].x, r1.zwzz, r1.xyxx
    let t704 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t704.x);
    r1i.y = bitcast<i32>(t704.y);
    // 1018: sample_indexable(texture2d) r2.xyz, r1.xyxx, t12.xyzw, s13
    let t705 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r2i.x = bitcast<i32>(t705.x);
    r2i.y = bitcast<i32>(t705.y);
    r2i.z = bitcast<i32>(t705.z);
    // 1019: sample_indexable(texture2d) r1.xyz, r1.xyxx, t13.xyzw, s14
    let t706 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t706.x);
    r1i.y = bitcast<i32>(t706.y);
    r1i.z = bitcast<i32>(t706.z);
    // 1020: round_ne r1.w, cb4[15].w
    let t707 = round(m.ext[15].w);
    r1i.w = bitcast<i32>(t707);
    // 1021: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t708 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t708.x);
    r1i.y = bitcast<i32>(t708.y);
    r1i.z = bitcast<i32>(t708.z);
    // 1022: max r1.x, r1.x, r1.w
    let t709 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t709);
    // 1023: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t710 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t710);
    // 1024: round_ne r2.w, cb4[18].z
    let t711 = round(m.ext[18].z);
    r2i.w = bitcast<i32>(t711);
    // 1025: add r2.xyz, -r2.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t712 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t712.x);
    r2i.y = bitcast<i32>(t712.y);
    r2i.z = bitcast<i32>(t712.z);
    // 1026: max r2.x, r2.x, r2.w
    let t713 = max(bitcast<f32>(r2i.x), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t713);
    // 1027: add_sat r2.x, r2.x, l(-1.00000000e+00)
    let t714 = saturate(bitcast<f32>(r2i.x) + -1.0);
    r2i.x = bitcast<i32>(t714);
    // 1028: min r1.yz, r1.yyzy, r2.yyzy
    let t715 = min(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.y = bitcast<i32>(t715.x);
    r1i.z = bitcast<i32>(t715.y);
    // 1029: max r1.y, r1.y, r1.w
    let t716 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t716);
    // 1030: min r1.x, r1.x, r1.y
    let t717 = min(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t717);
    // 1031: max r1.y, r1.z, r2.w
    let t718 = max(bitcast<f32>(r1i.z), bitcast<f32>(r2i.w));
    r1i.y = bitcast<i32>(t718);
    // 1032: min r1.y, r2.x, r1.y
    let t719 = min(bitcast<f32>(r2i.x), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t719);
    // 1033: min r1.x, r1.y, r1.x
    let t720 = min(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t720);
    // 1034: round_ne r1.x, r1.x
    let t721 = round(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t721);
    // 1035: mul r1.yz, r0.xxyx, cb0[22].xxyx
    let t722 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.y = bitcast<i32>(t722.x);
    r1i.z = bitcast<i32>(t722.y);
    // 1036: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1037: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t723 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t723);
    // 1038: movc r0.x, r0.x, r0.y, r1.z
    r0i.x = select(r1i.z, r0i.y, (r0i.x != i32(0i)));
    // 1039: mul r0.y, r1.y, l(2.50000000e-01)
    let t724 = bitcast<f32>(r1i.y) * 0.25;
    r0i.y = bitcast<i32>(t724);
    // 1040: ge r1.y, r0.y, -r0.y
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1041: frc r0.y, |r0.y|
    let t725 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t725);
    // 1042: movc r0.y, r1.y, r0.y, -r0.y
    let t726 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.y != i32(0i)));
    r0i.y = bitcast<i32>(t726);
    // 1043: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t727 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t727.x);
    r0i.y = bitcast<i32>(t727.y);
    // 1044: ge r1.y, r0.x, -r0.x
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1045: frc r0.x, |r0.x|
    let t728 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t728);
    // 1046: movc r0.x, r1.y, r0.x, -r0.x
    let t729 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.y != i32(0i)));
    r0i.x = bitcast<i32>(t729);
    // 1047: mul r0.x, r0.x, l(4.00000000e+00)
    let t730 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t730);
    // 1048: ftoi r0.xy, r0.xyxx
    let t731 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t731.x;
    r0i.y = t731.y;
    // 1049: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 1050: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 1051: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t732 = 0.0625 * ac_cloth_mul_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t732);
    // 1052: mul_sat r0.y, cb4[17].z, l(1.00001001e+00)
    let t733 = saturate(m.ext[17].z * 1.00001);
    r0i.y = bitcast<i32>(t733);
    // 1053: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1054: sample_l_indexable(texture2d) r1.y, r5.xyxx, t4.xwyz, s2, cb4[22].y
    let t734 = ac_sample_level(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t734);
    // 1055: sqrt r0.z, r0.z
    let t735 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t735);
    // 1056: add_sat r0.z, r0.z, cb4[17].w
    let t736 = saturate(bitcast<f32>(r0i.z) + m.ext[17].w);
    r0i.z = bitcast<i32>(t736);
    // 1057: mad r1.z, r15.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t737 = bitcast<f32>(r15i.z) * -0.06666667 + 1.0;
    r1i.z = bitcast<i32>(t737);
    // 1058: max r1.z, r1.z, l(0.00000000e+00)
    let t738 = max(bitcast<f32>(r1i.z), 0.0);
    r1i.z = bitcast<i32>(t738);
    // 1059: mul r0.z, r0.z, r1.z
    let t739 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t739);
    // 1060: mul r2.x, r0.z, l(1.00000005e-03)
    let t740 = bitcast<f32>(r0i.z) * 0.001;
    r2i.x = bitcast<i32>(t740);
    // 1061: mov r2.y, l(0)
    r2i.y = 0i;
    // 1062: add r3.xyzw, r2.xyyx, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + r5.xyxy;
    // 1063: sample_b_indexable(texture2d) r1.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t741 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.z = bitcast<i32>(t741);
    // 1064: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t742 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t742);
    // 1065: max r1.z, r1.w, r1.z
    let t743 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t743);
    // 1066: mad r3.xy, r0.z, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r5.xyxx
    let t744 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(0.001, 0.001) + r5.xy;
    r3.x = t744.x;
    r3.y = t744.y;
    // 1067: sample_b_indexable(texture2d) r1.w, r3.xyxx, t4.xyzw, s2, cb4[22].y
    let t745 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t745);
    // 1068: mov r2.zw, -r2.x
    let t746 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)));
    r2i.z = bitcast<i32>(t746.x);
    r2i.w = bitcast<i32>(t746.y);
    // 1069: add r3.xyzw, r2.xzwy, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + r5.xyxy;
    // 1070: sample_b_indexable(texture2d) r2.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t747 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r2i.z = bitcast<i32>(t747);
    // 1071: max r1.w, r1.w, r2.z
    let t748 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t748);
    // 1072: max r1.z, r1.w, r1.z
    let t749 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t749);
    // 1073: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t750 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t750);
    // 1074: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r5.xyxy
    let t751 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r5.xyxy;
    r2i.x = bitcast<i32>(t751.x);
    r2i.y = bitcast<i32>(t751.y);
    r2i.z = bitcast<i32>(t751.z);
    r2i.w = bitcast<i32>(t751.w);
    // 1075: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s2, cb4[22].y
    let t752 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t752);
    // 1076: max r1.w, r1.w, r2.x
    let t753 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t753);
    // 1077: sample_b_indexable(texture2d) r2.x, r2.zwzz, t4.wxyz, s2, cb4[22].y
    let t754 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t754);
    // 1078: mad r2.yz, -r0.z, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), r5.xxyx
    let t755 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec2<f32>(0.001, 0.001) + r5.xy;
    r2i.y = bitcast<i32>(t755.x);
    r2i.z = bitcast<i32>(t755.y);
    // 1079: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s2, cb4[22].y
    let t756 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.y = bitcast<i32>(t756);
    // 1080: max r2.x, r2.y, r2.x
    let t757 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t757);
    // 1081: max r1.w, r1.w, r2.x
    let t758 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t758);
    // 1082: max r1.z, r1.w, r1.z
    let t759 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t759);
    // 1083: max r1.z, r1.y, r1.z
    let t760 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t760);
    // 1084: add r1.z, r1.z, l(-3.00000012e-01)
    let t761 = bitcast<f32>(r1i.z) + -0.3;
    r1i.z = bitcast<i32>(t761);
    // 1085: mul_sat r1.z, r1.z, l(2.50000000e+00)
    let t762 = saturate(bitcast<f32>(r1i.z) * 2.5);
    r1i.z = bitcast<i32>(t762);
    // 1086: add r0.z, r0.z, r0.z
    let t763 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t763);
    // 1087: min r0.z, r0.z, l(1.00000000e+00)
    let t764 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t764);
    // 1088: add r1.z, -r1.y, r1.z
    let t765 = (-bitcast<f32>(r1i.y)) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t765);
    // 1089: mad r0.z, r0.z, r1.z, r1.y
    let t766 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t766);
    // 1090: add r0.z, -r12.w, r0.z
    let t767 = (-r12.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t767);
    // 1091: mad r0.z, r0.w, r0.z, r12.w
    let t768 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + r12.w;
    r0i.z = bitcast<i32>(t768);
    // 1092: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t769 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t769);
    // 1093: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1094: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t770 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t770.x;
    r0i.y = t770.y;
    // 1095: add r0.x, -r0.z, r0.x
    let t771 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t771);
    // 1096: mad r0.x, cb4[16].y, r0.x, r0.z
    let t772 = m.ext[16].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t772);
    // 1097: min r0.x, r0.x, r0.z
    let t773 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t773);
    // 1098: mul r0.x, r0.x, cb4[18].y
    let t774 = bitcast<f32>(r0i.x) * m.ext[18].y;
    r0i.x = bitcast<i32>(t774);
    // 1099: min r0.x, r0.x, r0.y
    let t775 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t775);
    // 1100: max r0.y, cb4[16].z, l(1.09999999e-02)
    let t776 = max(m.ext[16].z, 0.011);
    r0i.y = bitcast<i32>(t776);
    // 1101: min r0.y, r0.y, l(1.00000000e+00)
    let t777 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t777);
    // 1102: add r0.z, r0.x, l(-8.99999961e-03)
    let t778 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t778);
    // 1103: round_pi r0.z, r0.z
    let t779 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t779);
    // 1104: min r0.x, r0.z, r0.x
    let t780 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t780);
    // 1105: mul r0.z, r0.x, r1.x
    let t781 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t781);
    // 1106: mad r0.x, r1.x, r0.x, -r0.y
    let t782 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.x) + (-bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t782);
    // 1107: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1108: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1109: mov o0.w, r0.z
    let t783 = bitcast<f32>(r0i.z);
    o0.w = t783;
    // 1110: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_cloth_mul(i, front, ac_main_shadow(i));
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
const ac_cloth_mul_line_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_mul_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r8i.x = bitcast<i32>(t122.x);
    r8i.y = bitcast<i32>(t122.y);
    r8i.z = bitcast<i32>(t122.z);
    // 226: mul r8.x, r8.x, r8.z
    let t123 = bitcast<f32>(r8i.x) * bitcast<f32>(r8i.z);
    r8i.x = bitcast<i32>(t123);
    // 227: mad r6.zw, r8.xxxy, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t124 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r6.z = t124.x;
    r6.w = t124.y;
    // 228: dp2 r1.w, r6.zwzz, r6.zwzz
    let t125 = dot(r6.zw, r6.zw);
    r1i.w = bitcast<i32>(t125);
    // 229: mul r6.zw, r6.zzzw, cb3[20].y
    let t126 = r6.zw * m.ext[20].yy;
    r6.z = t126.x;
    r6.w = t126.y;
    // 230: min r1.w, r1.w, l(1.00000000e+00)
    let t127 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t127);
    // 231: add r1.w, -r1.w, l(1.00000000e+00)
    let t128 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t128);
    // 232: sqrt r1.w, r1.w
    let t129 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t129);
    // 233: max r1.w, r1.w, l(1.00000002e-16)
    let t130 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r1i.w = bitcast<i32>(t130);
    // 234: add r1.w, r1.w, l(-1.00000000e+00)
    let t131 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t131);
    // 235: mad r0.w, r0.w, r1.w, l(1.00000000e+00)
    let t132 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w) + 1.0;
    r0i.w = bitcast<i32>(t132);
    // 236: mul r1.xyw, r0.w, r1.xyxz
    let t133 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r1.xyz;
    r1.x = t133.x;
    r1.y = t133.y;
    r1i.w = bitcast<i32>(t133.z);
    // 237: mad r1.xy, r6.zwzz, r1.z, r1.xyxx
    let t134 = r6.zw * r1.zz + r1.xy;
    r1.x = t134.x;
    r1.y = t134.y;
    // 238: dp3 r0.w, r1.xywx, r1.xywx
    let t135 = dot(vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w)), vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w)));
    r0i.w = bitcast<i32>(t135);
    // 239: rsq r0.w, r0.w
    let t136 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t136);
    // 240: mul r1.xyz, r0.w, r1.xywx
    let t137 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r1.x, r1.y, bitcast<f32>(r1i.w));
    r1.x = t137.x;
    r1.y = t137.y;
    r1.z = t137.z;
    // 241: dp3 r2.x, r2.xyzx, r1.xyzx
    let t138 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), r1.xyz);
    r2i.x = bitcast<i32>(t138);
    // 242: dp3 r2.y, r4.xyzx, r1.xyzx
    let t139 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), r1.xyz);
    r2i.y = bitcast<i32>(t139);
    // 243: dp3 r2.z, r5.xyzx, r1.xyzx
    let t140 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r1.xyz);
    r2i.z = bitcast<i32>(t140);
    // 244: dp3 r0.w, r2.xyzx, r2.xyzx
    let t141 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t141);
    // 245: rsq r0.w, r0.w
    let t142 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t142);
    // 246: mul r1.xyz, r0.w, r2.xyzx
    let t143 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1.x = t143.x;
    r1.y = t143.y;
    r1.z = t143.z;
    // 247: mul r2.xy, r1.y, cb0[65].xyxx
    let t144 = r1.yy * ac_view_col(1).xy;
    r2i.x = bitcast<i32>(t144.x);
    r2i.y = bitcast<i32>(t144.y);
    // 248: mad r2.xy, cb0[64].xyxx, r1.x, r2.xyxx
    let t145 = ac_view_col(0).xy * r1.xx + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t145.x);
    r2i.y = bitcast<i32>(t145.y);
    // 249: mad r2.xy, cb0[66].xyxx, r1.z, r2.xyxx
    let t146 = ac_view_col(2).xy * r1.zz + vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t146.x);
    r2i.y = bitcast<i32>(t146.y);
    // 250: mad r2.xy, r2.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t147 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r2i.x = bitcast<i32>(t147.x);
    r2i.y = bitcast<i32>(t147.y);
    // 251: sample_indexable(texture2d) r4.xyzw, r2.xyxx, t8.xyzw, s9
    let t148 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r4i.x = bitcast<i32>(t148.x);
    r4i.y = bitcast<i32>(t148.y);
    r4i.z = bitcast<i32>(t148.z);
    r4i.w = bitcast<i32>(t148.w);
    // 252: lt r5.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r4.xyzx
    let t149 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r5i.x = t149.x;
    r5i.y = t149.y;
    r5i.z = t149.z;
    // 253: sample_indexable(texture2d) r8.xyzw, r2.xyxx, t6.xyzw, s10
    let t150 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r8i.x = bitcast<i32>(t150.x);
    r8i.y = bitcast<i32>(t150.y);
    r8i.z = bitcast<i32>(t150.z);
    r8i.w = bitcast<i32>(t150.w);
    // 254: sample_indexable(texture2d) r2.xyzw, r2.xyxx, t9.xyzw, s8
    let t151 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(0.0)).xyzw;
    r2i.x = bitcast<i32>(t151.x);
    r2i.y = bitcast<i32>(t151.y);
    r2i.z = bitcast<i32>(t151.z);
    r2.w = t151.w;
    // 255: lt r9.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t152 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r9i.x = t152.x;
    r9i.y = t152.y;
    r9i.z = t152.z;
    // 256: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[22].x
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[22].x);
    // 257: add r10.xyz, cb3[6].xyzx, -cb3[7].xyzx
    let t153 = m.ext[6].xyz + (-m.ext[7].xyz);
    r10.x = t153.x;
    r10.y = t153.y;
    r10.z = t153.z;
    // 258: mad r6.zw, v5.xxxy, cb3[5].xxxy, cb3[5].zzzw
    let t154 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r6.z = t154.x;
    r6.w = t154.y;
    // 259: sample_indexable(texture2d) r11.xyz, r6.zwzz, t5.xyzw, s7
    let t155 = ac_sample(color_mask_tex, 1u, r6.zw, vec4<f32>(0.0)).xyz;
    r11.x = t155.x;
    r11.y = t155.y;
    r11.z = t155.z;
    // 260: mad r10.xyz, r11.x, r10.xyzx, cb3[7].xyzx
    let t156 = r11.xxx * r10.xyz + m.ext[7].xyz;
    r10.x = t156.x;
    r10.y = t156.y;
    r10.z = t156.z;
    // 261: add r12.xyz, -r10.xyzx, cb3[4].xyzx
    let t157 = (-r10.xyz) + m.ext[4].xyz;
    r12.x = t157.x;
    r12.y = t157.y;
    r12.z = t157.z;
    // 262: mad r10.xyz, r11.y, r12.xyzx, r10.xyzx
    let t158 = r11.yyy * r12.xyz + r10.xyz;
    r10.x = t158.x;
    r10.y = t158.y;
    r10.z = t158.z;
    // 263: add r11.xyw, -r10.xyxz, cb3[3].xyxz
    let t159 = (-r10.xyz) + m.ext[3].xyz;
    r11.x = t159.x;
    r11.y = t159.y;
    r11.w = t159.z;
    // 264: mad r10.xyz, r11.z, r11.xywx, r10.xyzx
    let t160 = r11.zzz * r11.xyw + r10.xyz;
    r10.x = t160.x;
    r10.y = t160.y;
    r10.z = t160.z;
    // 265: sample_b_indexable(texture2d) r11.xyzw, r6.xyxx, t4.xyzw, s2, cb3[22].y
    r11 = ac_sample_bias(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[22].y).xyzw;
    // 266: mul r10.xyz, r10.xyzx, r11.xyzx
    let t161 = r10.xyz * r11.xyz;
    r10.x = t161.x;
    r10.y = t161.y;
    r10.z = t161.z;
    // 267: movc r10.xyz, r0.w, r10.xyzx, r11.xyzx
    let t162 = select(r11.xyz, r10.xyz, (r0i.www != vec3<i32>(0i)));
    r10.x = t162.x;
    r10.y = t162.y;
    r10.z = t162.z;
    // 268: mad r11.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r10.xyzx
    let t163 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r10.xyz;
    r11.x = t163.x;
    r11.y = t163.y;
    r11.z = t163.z;
    // 269: add r11.xyz, r11.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t164 = r11.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r11.x = t164.x;
    r11.y = t164.y;
    r11.z = t164.z;
    // 270: add r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t165 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r8i.x = bitcast<i32>(t165.x);
    r8i.y = bitcast<i32>(t165.y);
    r8i.z = bitcast<i32>(t165.z);
    // 271: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r10.xyzx
    let t166 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + r10.xyz;
    r8i.x = bitcast<i32>(t166.x);
    r8i.y = bitcast<i32>(t166.y);
    r8i.z = bitcast<i32>(t166.z);
    // 272: movc r8.xyz, r9.xyzx, r11.xyzx, r8.xyzx
    let t167 = select(r8i.xyz, vec3<i32>(bitcast<i32>(r11.x), bitcast<i32>(r11.y), bitcast<i32>(r11.z)), (r9i.xyz != vec3<i32>(0i)));
    r8i.x = t167.x;
    r8i.y = t167.y;
    r8i.z = t167.z;
    // 273: add r8.xyz, -r10.xyzx, r8.xyzx
    let t168 = (-r10.xyz) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t168.x);
    r8i.y = bitcast<i32>(t168.y);
    r8i.z = bitcast<i32>(t168.z);
    // 274: sample_indexable(texture2d) r9.xyz, r6.xyxx, t7.xyzw, s11
    let t169 = ac_sample(over4_tex, 8u, r6.xy, vec4<f32>(1.0)).xyz;
    r9i.x = bitcast<i32>(t169.x);
    r9i.y = bitcast<i32>(t169.y);
    r9i.z = bitcast<i32>(t169.z);
    // 275: mul r6.zw, r9.xxxy, cb3[22].zzzw
    let t170 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) * m.ext[22].zw;
    r6.z = t170.x;
    r6.w = t170.y;
    // 276: mul r0.w, r9.z, cb3[18].w
    let t171 = bitcast<f32>(r9i.z) * m.ext[18].w;
    r0i.w = bitcast<i32>(t171);
    // 277: mul_sat r0.w, r2.w, r0.w
    let t172 = saturate(r2.w * bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t172);
    // 278: mul_sat r2.w, r8.w, r6.z
    r2.w = saturate(bitcast<f32>(r8i.w) * r6.z);
    // 279: mul_sat r3.w, r4.w, r6.w
    let t173 = saturate(bitcast<f32>(r4i.w) * r6.w);
    r3i.w = bitcast<i32>(t173);
    // 280: mad_sat r8.xyz, r2.w, r8.xyzx, r10.xyzx
    let t174 = saturate(r2.www * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + r10.xyz);
    r8i.x = bitcast<i32>(t174.x);
    r8i.y = bitcast<i32>(t174.y);
    r8i.z = bitcast<i32>(t174.z);
    // 281: mad r9.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r8.xyzx
    let t175 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r9i.x = bitcast<i32>(t175.x);
    r9i.y = bitcast<i32>(t175.y);
    r9i.z = bitcast<i32>(t175.z);
    // 282: add r4.xyz, r4.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t176 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r4i.x = bitcast<i32>(t176.x);
    r4i.y = bitcast<i32>(t176.y);
    r4i.z = bitcast<i32>(t176.z);
    // 283: mad r4.xyz, r4.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r8.xyzx
    let t177 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r4i.x = bitcast<i32>(t177.x);
    r4i.y = bitcast<i32>(t177.y);
    r4i.z = bitcast<i32>(t177.z);
    // 284: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t178 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t178.x);
    r9i.y = bitcast<i32>(t178.y);
    r9i.z = bitcast<i32>(t178.z);
    // 285: movc r4.xyz, r5.xyzx, r9.xyzx, r4.xyzx
    let t179 = select(r4i.xyz, r9i.xyz, (r5i.xyz != vec3<i32>(0i)));
    r4i.x = t179.x;
    r4i.y = t179.y;
    r4i.z = t179.z;
    // 286: add r4.xyz, -r8.xyzx, r4.xyzx
    let t180 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t180.x);
    r4i.y = bitcast<i32>(t180.y);
    r4i.z = bitcast<i32>(t180.z);
    // 287: mad_sat r4.xyz, r3.w, r4.xyzx, r8.xyzx
    let t181 = saturate(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r4i.x = bitcast<i32>(t181.x);
    r4i.y = bitcast<i32>(t181.y);
    r4i.z = bitcast<i32>(t181.z);
    // 288: mad r5.xyz, r2.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t182 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t182.x);
    r5i.y = bitcast<i32>(t182.y);
    r5i.z = bitcast<i32>(t182.z);
    // 289: add r5.xyz, r5.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t183 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t183.x);
    r5i.y = bitcast<i32>(t183.y);
    r5i.z = bitcast<i32>(t183.z);
    // 290: add r8.xyz, r2.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t184 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r8i.x = bitcast<i32>(t184.x);
    r8i.y = bitcast<i32>(t184.y);
    r8i.z = bitcast<i32>(t184.z);
    // 291: lt r2.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r2.xyzx
    let t185 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = t185.x;
    r2i.y = t185.y;
    r2i.z = t185.z;
    // 292: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t186 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r8i.x = bitcast<i32>(t186.x);
    r8i.y = bitcast<i32>(t186.y);
    r8i.z = bitcast<i32>(t186.z);
    // 293: movc r2.xyz, r2.xyzx, r5.xyzx, r8.xyzx
    let t187 = select(r8i.xyz, r5i.xyz, (r2i.xyz != vec3<i32>(0i)));
    r2i.x = t187.x;
    r2i.y = t187.y;
    r2i.z = t187.z;
    // 294: add r2.xyz, -r4.xyzx, r2.xyzx
    let t188 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t188.x);
    r2i.y = bitcast<i32>(t188.y);
    r2i.z = bitcast<i32>(t188.z);
    // 295: mad_sat r2.xyz, r0.w, r2.xyzx, r4.xyzx
    let t189 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r2i.x = bitcast<i32>(t189.x);
    r2i.y = bitcast<i32>(t189.y);
    r2i.z = bitcast<i32>(t189.z);
    // 296: add r2.xyz, -r10.xyzx, r2.xyzx
    let t190 = (-r10.xyz) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t190.x);
    r2i.y = bitcast<i32>(t190.y);
    r2i.z = bitcast<i32>(t190.z);
    // 297: mad r2.xyz, cb3[23].y, r2.xyzx, r10.xyzx
    let t191 = m.ext[23].yyy * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r10.xyz;
    r2i.x = bitcast<i32>(t191.x);
    r2i.y = bitcast<i32>(t191.y);
    r2i.z = bitcast<i32>(t191.z);
    // 298: add r4.xyz, -r2.xyzx, cb3[2].xyzx
    let t192 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[2].xyz;
    r4i.x = bitcast<i32>(t192.x);
    r4i.y = bitcast<i32>(t192.y);
    r4i.z = bitcast<i32>(t192.z);
    // 299: sample_indexable(texture2d) r5.xy, r6.xyxx, t10.xzyw, s1
    let t193 = ac_sample(line_tex, 3u, r6.xy, vec4<f32>(0.0)).xz;
    r5i.x = bitcast<i32>(t193.x);
    r5i.y = bitcast<i32>(t193.y);
    // 300: mul r0.w, r5.x, cb3[2].w
    let t194 = bitcast<f32>(r5i.x) * m.ext[2].w;
    r0i.w = bitcast<i32>(t194);
    // 301: add r2.w, -r5.y, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r5i.y)) + 1.0;
    // 302: mad r2.xyz, r0.w, r4.xyzx, r2.xyzx
    let t195 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t195.x);
    r2i.y = bitcast<i32>(t195.y);
    r2i.z = bitcast<i32>(t195.z);
    // 303: movc r0.w, v12.x, l(0), cb3[1].w
    r0i.w = select(bitcast<i32>(m.ext[1].w), 0i, (select(0i, -1i, front) != i32(0i)));
    // 304: add r3.w, -r0.w, l(1.00000000e+00)
    let t196 = (-bitcast<f32>(r0i.w)) + 1.0;
    r3i.w = bitcast<i32>(t196);
    // 305: mad r4.xyz, cb3[1].xyzx, r0.w, r3.w
    let t197 = m.ext[1].xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r4i.x = bitcast<i32>(t197.x);
    r4i.y = bitcast<i32>(t197.y);
    r4i.z = bitcast<i32>(t197.z);
    // 306: mad r3.xyz, -r2.xyzx, r4.xyzx, r3.xyzx
    let t198 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r3.xyz;
    r3.x = t198.x;
    r3.y = t198.y;
    r3.z = t198.z;
    // 307: mul r5.xyz, r2.xyzx, r4.xyzx
    let t199 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t199.x);
    r5i.y = bitcast<i32>(t199.y);
    r5i.z = bitcast<i32>(t199.z);
    // 308: mad r3.xyz, r0.x, r3.xyzx, r5.xyzx
    let t200 = r0.xxx * r3.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r3.x = t200.x;
    r3.y = t200.y;
    r3.z = t200.z;
    // 309: add_sat r0.xzw, r0.z, r3.xxyz
    let t201 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r3.xyz);
    r0.x = t201.x;
    r0i.z = bitcast<i32>(t201.y);
    r0i.w = bitcast<i32>(t201.z);
    // 310: mad r0.xzw, -r2.xxyz, r4.xxyz, r0.xxzw
    let t202 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t202.x;
    r0i.z = bitcast<i32>(t202.y);
    r0i.w = bitcast<i32>(t202.z);
    // 311: mad r0.xzw, r0.y, r0.xxzw, r5.xxyz
    let t203 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r0.x = t203.x;
    r0i.z = bitcast<i32>(t203.y);
    r0i.w = bitcast<i32>(t203.z);
    // 312: dp3 r2.x, r7.xyzx, r1.xyzx
    let t204 = dot(r7.xyz, r1.xyz);
    r2i.x = bitcast<i32>(t204);
    // 313: mad_sat r2.y, r2.x, l(-3.49999994e-01), l(9.49999988e-01)
    let t205 = saturate(bitcast<f32>(r2i.x) * -0.35 + 0.95);
    r2i.y = bitcast<i32>(t205);
    // 314: add r2.x, -r2.x, l(1.00000000e+00)
    let t206 = (-bitcast<f32>(r2i.x)) + 1.0;
    r2i.x = bitcast<i32>(t206);
    // 315: max r2.x, r2.x, l(9.99999975e-05)
    let t207 = max(bitcast<f32>(r2i.x), 0.0001);
    r2i.x = bitcast<i32>(t207);
    // 316: mad r3.xyz, r0.xzwx, r2.y, -r0.xzwx
    let t208 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3.x = t208.x;
    r3.y = t208.y;
    r3.z = t208.z;
    // 317: mul r2.y, cb3[19].x, l(3.00000012e-01)
    let t209 = m.ext[19].x * 0.3;
    r2i.y = bitcast<i32>(t209);
    // 318: max r2.y, r2.y, cb3[21].w
    let t210 = max(bitcast<f32>(r2i.y), m.ext[21].w);
    r2i.y = bitcast<i32>(t210);
    // 319: mad r0.xzw, r2.y, r3.xxyz, r0.xxzw
    let t211 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * r3.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t211.x;
    r0i.z = bitcast<i32>(t211.y);
    r0i.w = bitcast<i32>(t211.z);
    // 320: dp3 r2.y, cb0[6].xyzx, cb0[6].xyzx
    let t212 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r2i.y = bitcast<i32>(t212);
    // 321: max r2.y, r2.y, l(1.17549435e-38)
    let t213 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t213);
    // 322: rsq r2.y, r2.y
    let t214 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t214);
    // 323: mad r3.xyz, cb0[6].xyzx, r2.y, r7.xyzx
    let t215 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + r7.xyz;
    r3.x = t215.x;
    r3.y = t215.y;
    r3.z = t215.z;
    // 324: dp3 r2.z, r3.xyzx, r3.xyzx
    let t216 = dot(r3.xyz, r3.xyz);
    r2i.z = bitcast<i32>(t216);
    // 325: max r2.z, r2.z, l(1.17549435e-38)
    let t217 = max(bitcast<f32>(r2i.z), 1.1754944e-38);
    r2i.z = bitcast<i32>(t217);
    // 326: rsq r2.z, r2.z
    let t218 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t218);
    // 327: mul r3.xyz, r2.z, r3.xyzx
    let t219 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r3.xyz;
    r3.x = t219.x;
    r3.y = t219.y;
    r3.z = t219.z;
    // 328: dp3 r2.z, r3.xyzx, r1.xyzx
    let t220 = dot(r3.xyz, r1.xyz);
    r2i.z = bitcast<i32>(t220);
    // 329: add r2.z, r2.z, l(-9.49999988e-01)
    let t221 = bitcast<f32>(r2i.z) + -0.95;
    r2i.z = bitcast<i32>(t221);
    // 330: mul_sat r2.z, r2.z, l(3.00000000e+00)
    let t222 = saturate(bitcast<f32>(r2i.z) * 3.0);
    r2i.z = bitcast<i32>(t222);
    // 331: mul r3.xyz, r2.y, cb0[6].xyzx
    let t223 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r3.x = t223.x;
    r3.y = t223.y;
    r3.z = t223.z;
    // 332: mad r4.xyz, cb0[6].xyzx, r2.y, -r7.xyzx
    let t224 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-r7.xyz);
    r4i.x = bitcast<i32>(t224.x);
    r4i.y = bitcast<i32>(t224.y);
    r4i.z = bitcast<i32>(t224.z);
    // 333: mad r5.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r7.xyzx
    let t225 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + r7.xyz;
    r5i.x = bitcast<i32>(t225.x);
    r5i.y = bitcast<i32>(t225.y);
    r5i.z = bitcast<i32>(t225.z);
    // 334: dp3 r2.y, r5.xyzx, r5.xyzx
    let t226 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r2i.y = bitcast<i32>(t226);
    // 335: max r2.y, r2.y, l(1.17549435e-38)
    let t227 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t227);
    // 336: rsq r2.y, r2.y
    let t228 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t228);
    // 337: mul r5.xyz, r2.y, r5.xyzx
    let t229 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t229.x);
    r5i.y = bitcast<i32>(t229.y);
    r5i.z = bitcast<i32>(t229.z);
    // 338: dp3 r2.y, r5.xyzx, r1.xyzx
    let t230 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r1.xyz);
    r2i.y = bitcast<i32>(t230);
    // 339: mad_sat r2.y, r2.y, l(-3.00000012e-01), l(1.50000006e-01)
    let t231 = saturate(bitcast<f32>(r2i.y) * -0.3 + 0.15);
    r2i.y = bitcast<i32>(t231);
    // 340: max r2.y, r2.y, r2.z
    let t232 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.y = bitcast<i32>(t232);
    // 341: mad r5.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t233 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r5i.x = bitcast<i32>(t233.x);
    r5i.y = bitcast<i32>(t233.y);
    r5i.z = bitcast<i32>(t233.z);
    // 342: mul r5.xyz, r2.y, r5.xyzx
    let t234 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t234.x);
    r5i.y = bitcast<i32>(t234.y);
    r5i.z = bitcast<i32>(t234.z);
    // 343: sample_indexable(texture2d) r2.y, r6.xyxx, t3.xyzw, s6
    let t235 = ac_sample(detail_tex, 2u, r6.xy, vec4<f32>(0.0)).y;
    r2i.y = bitcast<i32>(t235);
    // 344: add r2.yz, -r2.y, l(0.00000000e+00, 1.00000000e+00, 8.00000012e-01, 0.00000000e+00)
    let t236 = (-vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec2<f32>(1.0, 0.8);
    r2i.y = bitcast<i32>(t236.x);
    r2i.z = bitcast<i32>(t236.y);
    // 345: mul r2.z, r2.z, l(1.66666663e+00)
    let t237 = bitcast<f32>(r2i.z) * 1.6666666;
    r2i.z = bitcast<i32>(t237);
    // 346: add r2.y, -r2.y, l(1.00000000e+00)
    let t238 = (-bitcast<f32>(r2i.y)) + 1.0;
    r2i.y = bitcast<i32>(t238);
    // 347: mul r5.xyz, r2.z, r5.xyzx
    let t239 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t239.x);
    r5i.y = bitcast<i32>(t239.y);
    r5i.z = bitcast<i32>(t239.z);
    // 348: mad_sat r0.xzw, cb3[21].w, r5.xxyz, r0.xxzw
    let t240 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0.x = t240.x;
    r0i.z = bitcast<i32>(t240.y);
    r0i.w = bitcast<i32>(t240.z);
    // 349: ge r2.z, r0.z, r0.w
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.w));
    // 350: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 351: mov r5.xy, r0.wzww
    let t241 = r0i.wz;
    r5i.x = t241.x;
    r5i.y = t241.y;
    // 352: add r8.xy, r0.zwzz, -r5.xyxx
    let t242 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r8i.x = bitcast<i32>(t242.x);
    r8i.y = bitcast<i32>(t242.y);
    // 353: mov r5.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t243 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r5i.z = t243.x;
    r5i.w = t243.y;
    // 354: mov r8.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t244 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r8i.z = t244.x;
    r8i.w = t244.y;
    // 355: mad r5.xyzw, r2.z, r8.xywz, r5.xywz
    let t245 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.w), bitcast<f32>(r8i.z)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t245.x);
    r5i.y = bitcast<i32>(t245.y);
    r5i.z = bitcast<i32>(t245.z);
    r5i.w = bitcast<i32>(t245.w);
    // 356: ge r2.z, r0.x, r5.x
    r2i.z = select(i32(0i), i32(-1i), r0.x >= bitcast<f32>(r5i.x));
    // 357: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 358: mov r8.z, r5.w
    r8i.z = r5i.w;
    // 359: mov r5.w, r0.x
    r5i.w = bitcast<i32>(r0.x);
    // 360: mov r8.xyw, r5.wywx
    let t246 = r5i.wyx;
    r8i.x = t246.x;
    r8i.y = t246.y;
    r8i.w = t246.z;
    // 361: add r8.xyzw, -r5.xyzw, r8.xyzw
    let t247 = (-vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t247.x);
    r8i.y = bitcast<i32>(t247.y);
    r8i.z = bitcast<i32>(t247.z);
    r8i.w = bitcast<i32>(t247.w);
    // 362: mad r5.xyzw, r2.z, r8.xyzw, r5.xyzw
    let t248 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t248.x);
    r5i.y = bitcast<i32>(t248.y);
    r5i.z = bitcast<i32>(t248.z);
    r5i.w = bitcast<i32>(t248.w);
    // 363: min r2.z, r5.y, r5.w
    let t249 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.w));
    r2i.z = bitcast<i32>(t249);
    // 364: add r2.z, -r2.z, r5.x
    let t250 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r5i.x);
    r2i.z = bitcast<i32>(t250);
    // 365: mad r3.w, r2.z, l(6.00000000e+00), l(1.00000001e-10)
    let t251 = bitcast<f32>(r2i.z) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t251);
    // 366: add r4.w, -r5.y, r5.w
    let t252 = (-bitcast<f32>(r5i.y)) + bitcast<f32>(r5i.w);
    r4i.w = bitcast<i32>(t252);
    // 367: div r3.w, r4.w, r3.w
    let t253 = bitcast<f32>(r4i.w) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t253);
    // 368: add r3.w, r3.w, r5.z
    let t254 = bitcast<f32>(r3i.w) + bitcast<f32>(r5i.z);
    r3i.w = bitcast<i32>(t254);
    // 369: add r5.yzw, |r3.w|, l(0.00000000e+00, 9.90000010e-01, 6.56666696e-01, 3.23333353e-01)
    let t255 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r5i.y = bitcast<i32>(t255.x);
    r5i.z = bitcast<i32>(t255.y);
    r5i.w = bitcast<i32>(t255.z);
    // 370: frc r5.yzw, r5.yyzw
    let t256 = fract(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)));
    r5i.y = bitcast<i32>(t256.x);
    r5i.z = bitcast<i32>(t256.y);
    r5i.w = bitcast<i32>(t256.z);
    // 371: mad r5.yzw, r5.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t257 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r5i.y = bitcast<i32>(t257.x);
    r5i.z = bitcast<i32>(t257.y);
    r5i.w = bitcast<i32>(t257.z);
    // 372: add_sat r5.yzw, |r5.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t258 = saturate(abs(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r5i.y = bitcast<i32>(t258.x);
    r5i.z = bitcast<i32>(t258.y);
    r5i.w = bitcast<i32>(t258.z);
    // 373: add r5.yzw, r5.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t259 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.y = bitcast<i32>(t259.x);
    r5i.z = bitcast<i32>(t259.y);
    r5i.w = bitcast<i32>(t259.z);
    // 374: add r3.w, r5.x, l(1.00000001e-10)
    let t260 = bitcast<f32>(r5i.x) + 1.0e-10;
    r3i.w = bitcast<i32>(t260);
    // 375: div r2.z, r2.z, r3.w
    let t261 = bitcast<f32>(r2i.z) / bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t261);
    // 376: mad r3.w, r2.z, l(5.00000000e-01), l(5.00000000e-01)
    let t262 = bitcast<f32>(r2i.z) * 0.5 + 0.5;
    r3i.w = bitcast<i32>(t262);
    // 377: add_sat r2.z, r2.z, r2.z
    let t263 = saturate(bitcast<f32>(r2i.z) + bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t263);
    // 378: mul r4.w, r5.x, l(5.00000000e+01)
    let t264 = bitcast<f32>(r5i.x) * 50.0;
    r4i.w = bitcast<i32>(t264);
    // 379: mad r5.x, r5.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t265 = bitcast<f32>(r5i.x) * -0.4 + 1.2;
    r5i.x = bitcast<i32>(t265);
    // 380: min r4.w, r4.w, l(1.00000000e+00)
    let t266 = min(bitcast<f32>(r4i.w), 1.0);
    r4i.w = bitcast<i32>(t266);
    // 381: mul r3.w, r3.w, r4.w
    let t267 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t267);
    // 382: mul_sat r3.w, r5.x, r3.w
    let t268 = saturate(bitcast<f32>(r5i.x) * bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t268);
    // 383: mad r5.xyz, r3.w, r5.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t269 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t269.x);
    r5i.y = bitcast<i32>(t269.y);
    r5i.z = bitcast<i32>(t269.z);
    // 384: mad r5.xyz, r5.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t270 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r5i.x = bitcast<i32>(t270.x);
    r5i.y = bitcast<i32>(t270.y);
    r5i.z = bitcast<i32>(t270.z);
    // 385: mad r5.xyz, r2.z, r5.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t271 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r5i.x = bitcast<i32>(t271.x);
    r5i.y = bitcast<i32>(t271.y);
    r5i.z = bitcast<i32>(t271.z);
    // 386: dp3 r2.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t272 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t272);
    // 387: add r8.xyz, -r5.xyzx, r2.z
    let t273 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r8i.x = bitcast<i32>(t273.x);
    r8i.y = bitcast<i32>(t273.y);
    r8i.z = bitcast<i32>(t273.z);
    // 388: mad r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t274 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r8i.x = bitcast<i32>(t274.x);
    r8i.y = bitcast<i32>(t274.y);
    r8i.z = bitcast<i32>(t274.z);
    // 389: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t275 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t275.x);
    r8i.y = bitcast<i32>(t275.y);
    r8i.z = bitcast<i32>(t275.z);
    // 390: add r9.xyz, r7.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t276 = r7.xyz + vec3<f32>(0.0, 0.36, -0.03);
    r9i.x = bitcast<i32>(t276.x);
    r9i.y = bitcast<i32>(t276.y);
    r9i.z = bitcast<i32>(t276.z);
    // 391: dp3 r2.z, r9.xyzx, r9.xyzx
    let t277 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r2i.z = bitcast<i32>(t277);
    // 392: rsq r2.z, r2.z
    let t278 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t278);
    // 393: mul r9.xyz, r2.z, r9.xyzx
    let t279 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t279.x);
    r9i.y = bitcast<i32>(t279.y);
    r9i.z = bitcast<i32>(t279.z);
    // 394: dp3 r2.z, r9.xyzx, r1.xyzx
    let t280 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r1.xyz);
    r2i.z = bitcast<i32>(t280);
    // 395: add r2.z, r2.z, l(1.00000000e+00)
    let t281 = bitcast<f32>(r2i.z) + 1.0;
    r2i.z = bitcast<i32>(t281);
    // 396: mad_sat r9.y, r2.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t282 = saturate(bitcast<f32>(r2i.z) * -0.5 + 1.0);
    r9i.y = bitcast<i32>(t282);
    // 397: mul r2.z, r9.y, l(5.00000000e-01)
    let t283 = bitcast<f32>(r9i.y) * 0.5;
    r2i.z = bitcast<i32>(t283);
    // 398: mad r8.xyz, r2.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t284 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t284.x);
    r8i.y = bitcast<i32>(t284.y);
    r8i.z = bitcast<i32>(t284.z);
    // 399: mul r0.xzw, r0.xxzw, r8.xxyz
    let t285 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r0.x = t285.x;
    r0i.z = bitcast<i32>(t285.y);
    r0i.w = bitcast<i32>(t285.z);
    // 400: mad r0.xzw, r0.xxzw, l(9.80000019e-01, 0.00000000e+00, 9.80000019e-01, 9.80000019e-01), l(9.99999978e-03, 0.00000000e+00, 9.99999978e-03, 9.99999978e-03)
    let t286 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r0.x = t286.x;
    r0i.z = bitcast<i32>(t286.y);
    r0i.w = bitcast<i32>(t286.z);
    // 401: add r2.z, r0.z, r0.x
    let t287 = bitcast<f32>(r0i.z) + r0.x;
    r2i.z = bitcast<i32>(t287);
    // 402: add r2.z, r0.w, r2.z
    let t288 = bitcast<f32>(r0i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t288);
    // 403: mad r8.xyz, r2.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t289 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t289.x);
    r8i.y = bitcast<i32>(t289.y);
    r8i.z = bitcast<i32>(t289.z);
    // 404: sample_c_lz_indexable(texture2d) r2.z, v3.xyxx, t14.x, s0, v3.z
    let t290 = ac_shadow;
    r2i.z = bitcast<i32>(t290);
    // 405: add r3.w, -cb2[27].x, l(1.00000000e+00)
    let t291 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r3i.w = bitcast<i32>(t291);
    // 406: mad r2.z, r2.z, cb2[27].x, r3.w
    let t292 = bitcast<f32>(r2i.z) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t292);
    // 407: ge r3.w, l(0.00000000e+00), v3.z
    r3i.w = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 408: ge r4.w, v3.z, l(1.00000000e+00)
    r4i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 409: or r3.w, r3.w, r4.w
    r3i.w = r3i.w | r4i.w;
    // 410: movc r2.z, r3.w, l(1.00000000e+00), r2.z
    r2i.z = select(r2i.z, bitcast<i32>(1.0), (r3i.w != i32(0i)));
    // 411: mul r2.z, r2.z, cb1[11].z
    let t293 = bitcast<f32>(r2i.z) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r2i.z = bitcast<i32>(t293);
    // 412: dp3 r3.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t294 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r3i.w = bitcast<i32>(t294);
    // 413: mul_sat r3.w, r3.w, l(1.00000000e+01)
    let t295 = saturate(bitcast<f32>(r3i.w) * 10.0);
    r3i.w = bitcast<i32>(t295);
    // 414: mad r4.w, r3.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t296 = bitcast<f32>(r3i.w) * -2.0 + 3.0;
    r4i.w = bitcast<i32>(t296);
    // 415: mul r3.w, r3.w, r3.w
    let t297 = bitcast<f32>(r3i.w) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t297);
    // 416: mul r3.w, r3.w, r4.w
    let t298 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t298);
    // 417: min r3.w, r3.w, l(1.00000000e+00)
    let t299 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t299);
    // 418: mad r4.xyz, r3.w, r4.xyzx, r7.xyzx
    let t300 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + r7.xyz;
    r4i.x = bitcast<i32>(t300.x);
    r4i.y = bitcast<i32>(t300.y);
    r4i.z = bitcast<i32>(t300.z);
    // 419: dp3 r3.w, r4.xyzx, r1.xyzx
    let t301 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), r1.xyz);
    r3i.w = bitcast<i32>(t301);
    // 420: mov_sat r4.x, r3.w
    let t302 = saturate(bitcast<f32>(r3i.w));
    r4i.x = bitcast<i32>(t302);
    // 421: max r4.y, cb3[23].z, l(1.00000005e-03)
    let t303 = max(m.ext[23].z, 0.001);
    r4i.y = bitcast<i32>(t303);
    // 422: min r4.y, r4.y, l(1.00000000e+00)
    let t304 = min(bitcast<f32>(r4i.y), 1.0);
    r4i.y = bitcast<i32>(t304);
    // 423: mul r4.z, r2.y, r4.y
    let t305 = bitcast<f32>(r2i.y) * bitcast<f32>(r4i.y);
    r4i.z = bitcast<i32>(t305);
    // 424: mad_sat r2.y, -r2.y, r4.y, l(1.00000000e+00)
    let t306 = saturate((-bitcast<f32>(r2i.y)) * bitcast<f32>(r4i.y) + 1.0);
    r2i.y = bitcast<i32>(t306);
    // 425: mul r4.y, r4.z, cb3[10].z
    let t307 = bitcast<f32>(r4i.z) * m.ext[10].z;
    r4i.y = bitcast<i32>(t307);
    // 426: mov_sat r4.y, r4.y
    let t308 = saturate(bitcast<f32>(r4i.y));
    r4i.y = bitcast<i32>(t308);
    // 427: add r4.y, -r4.y, l(1.00000000e+00)
    let t309 = (-bitcast<f32>(r4i.y)) + 1.0;
    r4i.y = bitcast<i32>(t309);
    // 428: mul r4.x, r4.y, r4.x
    let t310 = bitcast<f32>(r4i.y) * bitcast<f32>(r4i.x);
    r4i.x = bitcast<i32>(t310);
    // 429: mul r4.x, r4.x, l(9.52381015e-01)
    let t311 = bitcast<f32>(r4i.x) * 0.952381;
    r4i.x = bitcast<i32>(t311);
    // 430: sample_indexable(texture2d) r4.x, r4.x, t11.yxzw, s12
    let t312 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)), 0.0).y;
    r4i.x = bitcast<i32>(t312);
    // 431: add r4.w, -r4.x, l(1.00000000e+00)
    let t313 = (-bitcast<f32>(r4i.x)) + 1.0;
    r4i.w = bitcast<i32>(t313);
    // 432: mul_sat r2.z, r2.z, r4.w
    let t314 = saturate(bitcast<f32>(r2i.z) * bitcast<f32>(r4i.w));
    r2i.z = bitcast<i32>(t314);
    // 433: mad r4.w, r2.z, l(6.99999988e-01), l(3.00000012e-01)
    let t315 = bitcast<f32>(r2i.z) * 0.7 + 0.3;
    r4i.w = bitcast<i32>(t315);
    // 434: add r6.zw, r2.z, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t316 = vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(-0.7, -0.3);
    r6.z = t316.x;
    r6.w = t316.y;
    // 435: mul_sat r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t317 = saturate(r6.zw * vec2<f32>(-2.5000002, 2.5000002));
    r6.z = t317.x;
    r6.w = t317.y;
    // 436: max r2.z, cb0[7].y, cb0[7].x
    let t318 = max(ac_light_color().y, ac_light_color().x);
    r2i.z = bitcast<i32>(t318);
    // 437: max r2.z, r2.z, cb0[7].z
    let t319 = max(bitcast<f32>(r2i.z), ac_light_color().z);
    r2i.z = bitcast<i32>(t319);
    // 438: add r2.z, r2.z, l(1.00000001e-07)
    let t320 = bitcast<f32>(r2i.z) + 1.0e-7;
    r2i.z = bitcast<i32>(t320);
    // 439: div r10.xyz, cb0[7].xyzx, r2.z
    let t321 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r10.x = t321.x;
    r10.y = t321.y;
    r10.z = t321.z;
    // 440: max r2.z, r2.z, l(0.00000000e+00)
    let t322 = max(bitcast<f32>(r2i.z), 0.0);
    r2i.z = bitcast<i32>(t322);
    // 441: max r11.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t323 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r11.x = t323.x;
    r11.y = t323.y;
    r11.z = t323.z;
    // 442: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t324 = min(r11.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r11.x = t324.x;
    r11.y = t324.y;
    r11.z = t324.z;
    // 443: ge r5.w, r11.y, r11.z
    r5i.w = select(i32(0i), i32(-1i), r11.y >= r11.z);
    // 444: and r5.w, r5.w, l(1065353216)
    r5i.w = r5i.w & 1065353216i;
    // 445: add r9.zw, -r11.zzzy, r11.yyyz
    let t325 = (-r11.zy) + r11.yz;
    r9i.z = bitcast<i32>(t325.x);
    r9.w = t325.y;
    // 446: mad r12.xy, r5.w, r9.zwzz, r11.zyzz
    let t326 = vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec2<f32>(bitcast<f32>(r9i.z), r9.w) + r11.zy;
    r12.x = t326.x;
    r12.y = t326.y;
    // 447: ge r5.w, r11.x, r12.x
    r5i.w = select(i32(0i), i32(-1i), r11.x >= r12.x);
    // 448: and r5.w, r5.w, l(1065353216)
    r5i.w = r5i.w & 1065353216i;
    // 449: mov r12.z, r11.x
    r12.z = r11.x;
    // 450: add r13.xyz, -r12.xyzx, r12.zyxz
    let t327 = (-r12.xyz) + r12.zyx;
    r13.x = t327.x;
    r13.y = t327.y;
    r13.z = t327.z;
    // 451: mad r12.xyz, r5.w, r13.xyzx, r12.xyzx
    let t328 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r13.xyz + r12.xyz;
    r12.x = t328.x;
    r12.y = t328.y;
    r12.z = t328.z;
    // 452: min r5.w, r12.y, r12.z
    let t329 = min(r12.y, r12.z);
    r5i.w = bitcast<i32>(t329);
    // 453: add r5.w, -r5.w, r12.x
    let t330 = (-bitcast<f32>(r5i.w)) + r12.x;
    r5i.w = bitcast<i32>(t330);
    // 454: add r7.w, r12.x, l(1.00000001e-10)
    r7.w = r12.x + 1.0e-10;
    // 455: div r5.w, r5.w, r7.w
    let t331 = bitcast<f32>(r5i.w) / r7.w;
    r5i.w = bitcast<i32>(t331);
    // 456: mad r7.w, r5.w, l(2.50000000e-01), l(1.00000000e+00)
    r7.w = bitcast<f32>(r5i.w) * 0.25 + 1.0;
    // 457: mov_sat r5.w, r5.w
    let t332 = saturate(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t332);
    // 458: dp3 r8.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t333 = dot(r11.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r8i.w = bitcast<i32>(t333);
    // 459: mad r8.w, r8.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t334 = bitcast<f32>(r8i.w) * -0.3 + 0.3;
    r8i.w = bitcast<i32>(t334);
    // 460: max r8.w, r2.z, r8.w
    let t335 = max(bitcast<f32>(r2i.z), bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t335);
    // 461: mul r11.xyz, r8.w, r11.xyzx
    let t336 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r11.xyz;
    r11.x = t336.x;
    r11.y = t336.y;
    r11.z = t336.z;
    // 462: mul r11.xyz, r7.w, r11.xyzx
    let t337 = r7.www * r11.xyz;
    r11.x = t337.x;
    r11.y = t337.y;
    r11.z = t337.z;
    // 463: log r12.xyz, r11.xyzx
    let t338 = log2(r11.xyz);
    r12.x = t338.x;
    r12.y = t338.y;
    r12.z = t338.z;
    // 464: mov_sat r11.xyz, r11.xyzx
    let t339 = saturate(r11.xyz);
    r11.x = t339.x;
    r11.y = t339.y;
    r11.z = t339.z;
    // 465: mul r13.xyz, r12.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t340 = r12.xyz * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t340.x;
    r13.y = t340.y;
    r13.z = t340.z;
    // 466: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t341 = max(r12.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r12.x = t341.x;
    r12.y = t341.y;
    r12.z = t341.z;
    // 467: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t342 = min(r12.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r12.x = t342.x;
    r12.y = t342.y;
    r12.z = t342.z;
    // 468: add r12.xyz, r11.xyzx, r12.xyzx
    let t343 = r11.xyz + r12.xyz;
    r12.x = t343.x;
    r12.y = t343.y;
    r12.z = t343.z;
    // 469: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t344 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t344.x;
    r13.y = t344.y;
    r13.z = t344.z;
    // 470: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t345 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t345.x;
    r13.y = t345.y;
    r13.z = t345.z;
    // 471: add r11.xyz, r11.xyzx, r13.xyzx
    let t346 = r11.xyz + r13.xyz;
    r11.x = t346.x;
    r11.y = t346.y;
    r11.z = t346.z;
    // 472: dp3 r7.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r11.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 473: mad r7.w, r7.w, l(8.00000012e-01), l(2.00000003e-01)
    r7.w = r7.w * 0.8 + 0.2;
    // 474: mul r4.w, r4.w, r7.w
    let t347 = bitcast<f32>(r4i.w) * r7.w;
    r4i.w = bitcast<i32>(t347);
    // 475: min r9.zw, r4.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+01)
    let t348 = min(vec2<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)), vec2<f32>(1.0, 10.0));
    r9i.z = bitcast<i32>(t348.x);
    r9.w = t348.y;
    // 476: add r4.w, r9.w, l(-1.00000000e+00)
    let t349 = r9.w + -1.0;
    r4i.w = bitcast<i32>(t349);
    // 477: mul r4.w, r4.w, l(1.11111112e-01)
    let t350 = bitcast<f32>(r4i.w) * 0.11111111;
    r4i.w = bitcast<i32>(t350);
    // 478: max r4.w, r4.w, l(0.00000000e+00)
    let t351 = max(bitcast<f32>(r4i.w), 0.0);
    r4i.w = bitcast<i32>(t351);
    // 479: mad r13.xyzw, r9.z, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r13 = vec4<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 480: add r14.xyz, -r13.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t352 = (-r13.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r14.x = t352.x;
    r14.y = t352.y;
    r14.z = t352.z;
    // 481: mad r13.xyz, r4.w, r14.xyzx, r13.xyzx
    let t353 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r14.xyz + r13.xyz;
    r13.x = t353.x;
    r13.y = t353.y;
    r13.z = t353.z;
    // 482: add r13.xyz, r8.y, r13.xyzx
    let t354 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r13.xyz;
    r13.x = t354.x;
    r13.y = t354.y;
    r13.z = t354.z;
    // 483: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t355 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t355.x;
    r13.y = t355.y;
    r13.z = t355.z;
    // 484: add r5.xyz, r5.xyzx, -r13.xyzx
    let t356 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + (-r13.xyz);
    r5i.x = bitcast<i32>(t356.x);
    r5i.y = bitcast<i32>(t356.y);
    r5i.z = bitcast<i32>(t356.z);
    // 485: add r4.w, r3.w, r13.w
    let t357 = bitcast<f32>(r3i.w) + r13.w;
    r4i.w = bitcast<i32>(t357);
    // 486: add r7.w, r13.w, r13.w
    r7.w = r13.w + r13.w;
    // 487: mad r8.yw, r9.z, l(0.00000000e+00, 2.00000003e-01, 0.00000000e+00, -8.99999976e-01), l(0.00000000e+00, 4.00000006e-01, 0.00000000e+00, 1.00000000e+00)
    let t358 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r8i.y = bitcast<i32>(t358.x);
    r8i.w = bitcast<i32>(t358.y);
    // 488: add r9.w, -r8.y, l(1.00000000e+00)
    r9.w = (-bitcast<f32>(r8i.y)) + 1.0;
    // 489: mul r4.w, r4.w, r9.w
    let t359 = bitcast<f32>(r4i.w) * r9.w;
    r4i.w = bitcast<i32>(t359);
    // 490: div r4.w, r4.w, r7.w
    let t360 = bitcast<f32>(r4i.w) / r7.w;
    r4i.w = bitcast<i32>(t360);
    // 491: add_sat r4.w, r4.w, r8.y
    let t361 = saturate(bitcast<f32>(r4i.w) + bitcast<f32>(r8i.y));
    r4i.w = bitcast<i32>(t361);
    // 492: min r4.w, r9.z, r4.w
    let t362 = min(bitcast<f32>(r9i.z), bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t362);
    // 493: mad r5.xyz, r4.w, r5.xyzx, r13.xyzx
    let t363 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + r13.xyz;
    r5i.x = bitcast<i32>(t363.x);
    r5i.y = bitcast<i32>(t363.y);
    r5i.z = bitcast<i32>(t363.z);
    // 494: dp3 r4.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t364 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r4i.w = bitcast<i32>(t364);
    // 495: add r14.xyz, -r5.xyzx, r4.w
    let t365 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w));
    r14.x = t365.x;
    r14.y = t365.y;
    r14.z = t365.z;
    // 496: dp2 r4.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t366 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r4i.w = bitcast<i32>(t366);
    // 497: mul r7.w, cb3[15].y, l(8.99999976e-01)
    r7.w = m.ext[15].y * 0.9;
    // 498: mov_sat r7.w, r7.w
    r7.w = saturate(r7.w);
    // 499: mul r15.xy, r7.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t367 = r7.ww * vec2<f32>(-0.6, 0.8);
    r15.x = t367.x;
    r15.y = t367.y;
    // 500: mad r8.y, r4.z, l(-5.00000000e-01), r15.x
    let t368 = bitcast<f32>(r4i.z) * -0.5 + r15.x;
    r8i.y = bitcast<i32>(t368);
    // 501: add r4.w, r4.w, r8.y
    let t369 = bitcast<f32>(r4i.w) + bitcast<f32>(r8i.y);
    r4i.w = bitcast<i32>(t369);
    // 502: add r4.w, r4.w, l(3.00000012e-01)
    let t370 = bitcast<f32>(r4i.w) + 0.3;
    r4i.w = bitcast<i32>(t370);
    // 503: mad r5.xyz, r4.w, r14.xyzx, r5.xyzx
    let t371 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r14.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t371.x);
    r5i.y = bitcast<i32>(t371.y);
    r5i.z = bitcast<i32>(t371.z);
    // 504: mad r5.xyz, r5.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t372 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r5i.x = bitcast<i32>(t372.x);
    r5i.y = bitcast<i32>(t372.y);
    r5i.z = bitcast<i32>(t372.z);
    // 505: mul r4.w, r1.y, r1.y
    let t373 = r1.y * r1.y;
    r4i.w = bitcast<i32>(t373);
    // 506: mad r4.w, r1.x, r1.x, -r4.w
    let t374 = r1.x * r1.x + (-bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t374);
    // 507: mul r14.xyzw, r1.yzzx, r1.xyzz
    r14 = r1.yzzx * r1.xyzz;
    // 508: dp4 r16.x, cb1[28].xyzw, r14.xyzw
    r16.x = dot(ac_sh(3).xyzw, r14.xyzw);
    // 509: dp4 r16.y, cb1[29].xyzw, r14.xyzw
    r16.y = dot(ac_sh(4).xyzw, r14.xyzw);
    // 510: dp4 r16.z, cb1[30].xyzw, r14.xyzw
    r16.z = dot(ac_sh(5).xyzw, r14.xyzw);
    // 511: mad r14.xyz, cb1[31].xyzx, r4.w, r16.xyzx
    let t375 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) + r16.xyz;
    r14.x = t375.x;
    r14.y = t375.y;
    r14.z = t375.z;
    // 512: mov r1.w, l(1.00000000e+00)
    r1i.w = bitcast<i32>(1.0);
    // 513: dp4 r16.x, cb1[25].xyzw, r1.xyzw
    r16.x = dot(ac_sh(0).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 514: dp4 r16.y, cb1[26].xyzw, r1.xyzw
    r16.y = dot(ac_sh(1).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 515: dp4 r16.z, cb1[27].xyzw, r1.xyzw
    r16.z = dot(ac_sh(2).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 516: add r14.xyz, r14.xyzx, r16.xyzx
    let t376 = r14.xyz + r16.xyz;
    r14.x = t376.x;
    r14.y = t376.y;
    r14.z = t376.z;
    // 517: max r14.xyz, r14.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t377 = max(r14.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t377.x;
    r14.y = t377.y;
    r14.z = t377.z;
    // 518: dp3 r1.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t378 = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t378);
    // 519: add r15.xzw, -r14.xxyz, r1.w
    let t379 = (-r14.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t379.x;
    r15.z = t379.y;
    r15.w = t379.z;
    // 520: mad_sat r14.xyz, r15.xzwx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r14.xyzx
    let t380 = saturate(r15.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r14.xyz);
    r14.x = t380.x;
    r14.y = t380.y;
    r14.z = t380.z;
    // 521: mad r1.w, -r4.z, cb3[10].z, l(1.00000000e+00)
    let t381 = (-bitcast<f32>(r4i.z)) * m.ext[10].z + 1.0;
    r1i.w = bitcast<i32>(t381);
    // 522: max r1.w, r1.w, l(7.50000000e-01)
    let t382 = max(bitcast<f32>(r1i.w), 0.75);
    r1i.w = bitcast<i32>(t382);
    // 523: min r1.w, r1.w, l(1.00000000e+00)
    let t383 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t383);
    // 524: mad r14.xyz, r14.xyzx, r1.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t384 = r14.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r14.x = t384.x;
    r14.y = t384.y;
    r14.z = t384.z;
    // 525: max r1.w, r12.y, r12.x
    let t385 = max(r12.y, r12.x);
    r1i.w = bitcast<i32>(t385);
    // 526: max r1.w, r12.z, r1.w
    let t386 = max(r12.z, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t386);
    // 527: min r1.w, r1.w, l(2.09999990e+00)
    let t387 = min(bitcast<f32>(r1i.w), 2.1);
    r1i.w = bitcast<i32>(t387);
    // 528: add r1.w, r1.w, l(-1.00000000e+00)
    let t388 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t388);
    // 529: mad r1.w, r1.w, l(4.54545438e-01), l(5.00000000e-01)
    let t389 = bitcast<f32>(r1i.w) * 0.45454544 + 0.5;
    r1i.w = bitcast<i32>(t389);
    // 530: max r1.w, r1.w, l(5.00000000e-01)
    let t390 = max(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t390);
    // 531: mad r12.xyz, r1.w, r14.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t391 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r14.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t391.x;
    r12.y = t391.y;
    r12.z = t391.z;
    // 532: mad r14.xyz, r4.z, l(-1.00000001e-01, -1.00000024e-01, -9.99999940e-02, 0.00000000e+00), l(1.00000001e-01, 1.00000000e+00, 5.00000000e-01, 0.00000000e+00)
    let t392 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(-0.1, -0.100000024, -0.099999994) + vec3<f32>(0.1, 1.0, 0.5);
    r14.x = t392.x;
    r14.y = t392.y;
    r14.z = t392.z;
    // 533: add r1.w, -r14.x, r14.y
    let t393 = (-r14.x) + r14.y;
    r1i.w = bitcast<i32>(t393);
    // 534: mad r14.xyw, r12.xyxz, r1.w, r14.x
    let t394 = r12.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r14.xxx;
    r14.x = t394.x;
    r14.y = t394.y;
    r14.w = t394.z;
    // 535: add r15.xzw, -r5.xxyz, r14.xxyw
    let t395 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + r14.xyw;
    r15.x = t395.x;
    r15.z = t395.y;
    r15.w = t395.z;
    // 536: mov_sat r14.xyw, r14.xyxw
    let t396 = saturate(r14.xyw);
    r14.x = t396.x;
    r14.y = t396.y;
    r14.w = t396.z;
    // 537: mul r16.xyz, r2.z, r10.xyzx
    let t397 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r10.xyz;
    r16.x = t397.x;
    r16.y = t397.y;
    r16.z = t397.z;
    // 538: max r1.w, r16.y, r16.x
    let t398 = max(r16.y, r16.x);
    r1i.w = bitcast<i32>(t398);
    // 539: max r1.w, r16.z, r1.w
    let t399 = max(r16.z, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t399);
    // 540: mul r1.w, r1.w, r2.z
    let t400 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.z);
    r1i.w = bitcast<i32>(t400);
    // 541: max r1.w, r1.w, l(0.00000000e+00)
    let t401 = max(bitcast<f32>(r1i.w), 0.0);
    r1i.w = bitcast<i32>(t401);
    // 542: min r1.w, r1.w, l(2.00000000e+00)
    let t402 = min(bitcast<f32>(r1i.w), 2.0);
    r1i.w = bitcast<i32>(t402);
    // 543: add r1.w, r1.w, l(-1.00000000e+00)
    let t403 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t403);
    // 544: mad r1.w, r1.w, l(2.50000000e-01), l(5.00000000e-01)
    let t404 = bitcast<f32>(r1i.w) * 0.25 + 0.5;
    r1i.w = bitcast<i32>(t404);
    // 545: mad r5.xyz, r1.w, r15.xzwx, r5.xyzx
    let t405 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r15.xzw + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t405.x);
    r5i.y = bitcast<i32>(t405.y);
    r5i.z = bitcast<i32>(t405.z);
    // 546: mul r1.w, r2.x, r2.x
    let t406 = bitcast<f32>(r2i.x) * bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t406);
    // 547: mul r1.w, r1.w, r2.x
    let t407 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t407);
    // 548: mul r1.w, r1.w, l(2.50000000e-01)
    let t408 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t408);
    // 549: min r9.x, r1.w, l(1.00000000e+00)
    let t409 = min(bitcast<f32>(r1i.w), 1.0);
    r9i.x = bitcast<i32>(t409);
    // 550: movc r1.w, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r1i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 551: mul r9.xy, r1.w, r9.xyxx
    let t410 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r9i.x = bitcast<i32>(t410.x);
    r9i.y = bitcast<i32>(t410.y);
    // 552: mad r1.w, r7.w, l(6.70000017e-01), l(3.30000013e-01)
    let t411 = r7.w * 0.67 + 0.33;
    r1i.w = bitcast<i32>(t411);
    // 553: mul r15.xz, r9.xxyx, r1.w
    let t412 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) * vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t412.x;
    r15.z = t412.y;
    // 554: mad r9.xy, -r1.w, r9.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t413 = (-vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(1.0, 1.0);
    r9i.x = bitcast<i32>(t413.x);
    r9i.y = bitcast<i32>(t413.y);
    // 555: mad r16.xyz, r5.xyzx, r15.z, r9.y
    let t414 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * r15.zzz + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y), bitcast<f32>(r9i.y));
    r16.x = t414.x;
    r16.y = t414.y;
    r16.z = t414.z;
    // 556: mad r9.xyw, r13.xyxz, r15.x, r9.x
    let t415 = r13.xyz * r15.xxx + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x));
    r9i.x = bitcast<i32>(t415.x);
    r9i.y = bitcast<i32>(t415.y);
    r9.w = t415.z;
    // 557: mul r9.xyw, r16.xyxz, r9.xyxw
    let t416 = r16.xyz * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r9i.x = bitcast<i32>(t416.x);
    r9i.y = bitcast<i32>(t416.y);
    r9.w = t416.z;
    // 558: add r1.w, -r14.z, l(1.00000000e+00)
    let t417 = (-r14.z) + 1.0;
    r1i.w = bitcast<i32>(t417);
    // 559: mad r12.xyz, r12.xyzx, r1.w, r14.z
    let t418 = r12.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r14.zzz;
    r12.x = t418.x;
    r12.y = t418.y;
    r12.z = t418.z;
    // 560: dp3 r1.w, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t419 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t419);
    // 561: add r15.xzw, -r12.xxyz, r1.w
    let t420 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r15.x = t420.x;
    r15.z = t420.y;
    r15.w = t420.z;
    // 562: mad r1.w, r4.z, l(-2.50000000e-01), l(-2.50000000e-01)
    let t421 = bitcast<f32>(r4i.z) * -0.25 + -0.25;
    r1i.w = bitcast<i32>(t421);
    // 563: mad_sat r12.xyz, r1.w, r15.xzwx, r12.xyzx
    let t422 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r15.xzw + r12.xyz);
    r12.x = t422.x;
    r12.y = t422.y;
    r12.z = t422.z;
    // 564: mad r1.w, r3.w, l(8.00000012e-01), r1.y
    let t423 = bitcast<f32>(r3i.w) * 0.8 + r1.y;
    r1i.w = bitcast<i32>(t423);
    // 565: mad r1.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t424 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r1.xyz;
    r1.x = t424.x;
    r1.y = t424.y;
    r1.z = t424.z;
    // 566: add r15.xz, r3.w, l(5.00000000e-01, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t425 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec2<f32>(0.5, 1.0);
    r15.x = t425.x;
    r15.z = t425.y;
    // 567: mad_sat r1.w, r1.w, l(5.00000000e-01), l(3.00000012e-01)
    let t426 = saturate(bitcast<f32>(r1i.w) * 0.5 + 0.3);
    r1i.w = bitcast<i32>(t426);
    // 568: mul r1.w, r4.y, r1.w
    let t427 = bitcast<f32>(r4i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t427);
    // 569: sample_indexable(texture2d) r1.w, r1.w, t11.xywz, s12
    let t428 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), 0.0).z;
    r1i.w = bitcast<i32>(t428);
    // 570: mul r1.w, r1.w, cb3[10].y
    let t429 = bitcast<f32>(r1i.w) * m.ext[10].y;
    r1i.w = bitcast<i32>(t429);
    // 571: mul r2.x, r4.x, cb3[10].x
    let t430 = bitcast<f32>(r4i.x) * m.ext[10].x;
    r2i.x = bitcast<i32>(t430);
    // 572: max r1.w, r1.w, r2.x
    let t431 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t431);
    // 573: max r2.x, r4.z, l(0.00000000e+00)
    let t432 = max(bitcast<f32>(r4i.z), 0.0);
    r2i.x = bitcast<i32>(t432);
    // 574: mul_sat r3.w, r4.z, cb3[17].y
    let t433 = saturate(bitcast<f32>(r4i.z) * m.ext[17].y);
    r3i.w = bitcast<i32>(t433);
    // 575: mul_sat r2.x, r2.x, cb3[10].w
    let t434 = saturate(bitcast<f32>(r2i.x) * m.ext[10].w);
    r2i.x = bitcast<i32>(t434);
    // 576: max r1.w, r1.w, r2.x
    let t435 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t435);
    // 577: max r1.w, r3.w, r1.w
    let t436 = max(bitcast<f32>(r3i.w), bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t436);
    // 578: mad r2.x, r3.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t437 = bitcast<f32>(r3i.w) * -0.7 + 1.0;
    r2i.x = bitcast<i32>(t437);
    // 579: mad r4.yz, r6.zzwz, l(0.00000000e+00, -2.00000000e+00, -2.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 3.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t438 = r6.zw * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r4i.y = bitcast<i32>(t438.x);
    r4i.z = bitcast<i32>(t438.y);
    // 580: mul r6.zw, r6.zzzw, r6.zzzw
    let t439 = r6.zw * r6.zw;
    r6.z = t439.x;
    r6.w = t439.y;
    // 581: mul r4.yz, r4.yyzy, r6.zzwz
    let t440 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * r6.zw;
    r4i.y = bitcast<i32>(t440.x);
    r4i.z = bitcast<i32>(t440.y);
    // 582: min r4.yz, r4.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t441 = min(vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec2<f32>(1.0, 1.0));
    r4i.y = bitcast<i32>(t441.x);
    r4i.z = bitcast<i32>(t441.y);
    // 583: add r3.w, r1.w, r4.y
    let t442 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.y);
    r3i.w = bitcast<i32>(t442);
    // 584: min r1.w, r1.w, l(1.00000000e+00)
    let t443 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t443);
    // 585: min r3.w, r3.w, l(1.00000000e+00)
    let t444 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t444);
    // 586: mul r4.w, r9.z, r3.w
    let t445 = bitcast<f32>(r9i.z) * bitcast<f32>(r3i.w);
    r4i.w = bitcast<i32>(t445);
    // 587: mad r3.w, r15.y, -r3.w, l(1.00000000e+00)
    let t446 = r15.y * (-bitcast<f32>(r3i.w)) + 1.0;
    r3i.w = bitcast<i32>(t446);
    // 588: min r2.x, r2.x, r3.w
    let t447 = min(bitcast<f32>(r2i.x), bitcast<f32>(r3i.w));
    r2i.x = bitcast<i32>(t447);
    // 589: mul r2.x, r9.z, r2.x
    let t448 = bitcast<f32>(r9i.z) * bitcast<f32>(r2i.x);
    r2i.x = bitcast<i32>(t448);
    // 590: mul r3.w, r7.w, r4.w
    let t449 = r7.w * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t449);
    // 591: mul r4.w, r3.w, l(7.50000000e-01)
    let t450 = bitcast<f32>(r3i.w) * 0.75;
    r4i.w = bitcast<i32>(t450);
    // 592: mad r3.w, -r3.w, l(7.50000000e-01), l(1.00000000e+00)
    let t451 = (-bitcast<f32>(r3i.w)) * 0.75 + 1.0;
    r3i.w = bitcast<i32>(t451);
    // 593: mad r12.xyz, r12.xyzx, r4.w, r3.w
    let t452 = r12.xyz * vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r12.x = t452.x;
    r12.y = t452.y;
    r12.z = t452.z;
    // 594: mul r9.xyw, r9.xyxw, r12.xyxz
    let t453 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * r12.xyz;
    r9i.x = bitcast<i32>(t453.x);
    r9i.y = bitcast<i32>(t453.y);
    r9.w = t453.z;
    // 595: add r12.xyz, -r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t454 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t454.x;
    r12.y = t454.y;
    r12.z = t454.z;
    // 596: mad r5.xyz, r2.x, r12.xyzx, r5.xyzx
    let t455 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * r12.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t455.x);
    r5i.y = bitcast<i32>(t455.y);
    r5i.z = bitcast<i32>(t455.z);
    // 597: mul r5.xyz, r5.xyzx, r9.xywx
    let t456 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r5i.x = bitcast<i32>(t456.x);
    r5i.y = bitcast<i32>(t456.y);
    r5i.z = bitcast<i32>(t456.z);
    // 598: dp3 r2.x, r1.xyzx, r1.xyzx
    let t457 = dot(r1.xyz, r1.xyz);
    r2i.x = bitcast<i32>(t457);
    // 599: max r2.x, r2.x, l(1.17549435e-38)
    let t458 = max(bitcast<f32>(r2i.x), 1.1754944e-38);
    r2i.x = bitcast<i32>(t458);
    // 600: rsq r2.x, r2.x
    let t459 = inverseSqrt(bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t459);
    // 601: mul r1.xyz, r1.xyzx, r2.x
    let t460 = r1.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x));
    r1.x = t460.x;
    r1.y = t460.y;
    r1.z = t460.z;
    // 602: dp3 r1.x, r3.xyzx, r1.xyzx
    r1.x = dot(r3.xyz, r1.xyz);
    // 603: mad r3.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t461 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r3.x = t461.x;
    r3.y = t461.y;
    r3.z = t461.z;
    // 604: max r3.xyz, r3.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t462 = max(r3.xyz, vec3<f32>(-0.15, -0.15, -0.15));
    r3.x = t462.x;
    r3.y = t462.y;
    r3.z = t462.z;
    // 605: min r3.xyz, r3.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t463 = min(r3.xyz, vec3<f32>(0.15, 0.15, 0.15));
    r3.x = t463.x;
    r3.y = t463.y;
    r3.z = t463.z;
    // 606: add r3.xyz, r3.xyzx, r7.xyzx
    let t464 = r3.xyz + r7.xyz;
    r3.x = t464.x;
    r3.y = t464.y;
    r3.z = t464.z;
    // 607: add r1.x, r1.x, l(3.00000000e+00)
    r1.x = r1.x + 3.0;
    // 608: mul_sat r1.x, r1.x, l(2.50000000e-01)
    r1.x = saturate(r1.x * 0.25);
    // 609: mad r1.xyz, r11.xyzx, r1.x, -r13.xyzx
    let t465 = r11.xyz * r1.xxx + (-r13.xyz);
    r1.x = t465.x;
    r1.y = t465.y;
    r1.z = t465.z;
    // 610: mad r1.xyz, r9.z, r1.xyzx, r13.xyzx
    let t466 = vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * r1.xyz + r13.xyz;
    r1.x = t466.x;
    r1.y = t466.y;
    r1.z = t466.z;
    // 611: mov_sat r9.xyw, r1.xyxz
    let t467 = saturate(r1.xyz);
    r9i.x = bitcast<i32>(t467.x);
    r9i.y = bitcast<i32>(t467.y);
    r9.w = t467.z;
    // 612: add r1.xyz, r1.xyzx, -r9.xywx
    let t468 = r1.xyz + (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w));
    r1.x = t468.x;
    r1.y = t468.y;
    r1.z = t468.z;
    // 613: mad r1.xyz, r4.z, r1.xyzx, r9.xywx
    let t469 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r1.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r1.x = t469.x;
    r1.y = t469.y;
    r1.z = t469.z;
    // 614: mad r1.xyz, r14.xywx, r8.w, r1.xyzx
    let t470 = r14.xyw * vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + r1.xyz;
    r1.x = t470.x;
    r1.y = t470.y;
    r1.z = t470.z;
    // 615: add r12.xyz, -r9.xywx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t471 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w)) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r12.x = t471.x;
    r12.y = t471.y;
    r12.z = t471.z;
    // 616: mad_sat r12.xyz, r0.y, r12.xyzx, r9.xywx
    let t472 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w));
    r12.x = t472.x;
    r12.y = t472.y;
    r12.z = t472.z;
    // 617: dp3 r0.y, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t473 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t473);
    // 618: add r16.xyz, -r12.xyzx, r0.y
    let t474 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r16.x = t474.x;
    r16.y = t474.y;
    r16.z = t474.z;
    // 619: min r0.y, r2.z, l(1.00000000e+00)
    let t475 = min(bitcast<f32>(r2i.z), 1.0);
    r0i.y = bitcast<i32>(t475);
    // 620: add r2.x, r2.z, l(-1.00000000e+00)
    let t476 = bitcast<f32>(r2i.z) + -1.0;
    r2i.x = bitcast<i32>(t476);
    // 621: mad r12.xyz, r0.y, r16.xyzx, r12.xyzx
    let t477 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r16.xyz + r12.xyz;
    r12.x = t477.x;
    r12.y = t477.y;
    r12.z = t477.z;
    // 622: add r12.xyz, r12.xyzx, r14.xywx
    let t478 = r12.xyz + r14.xyw;
    r12.x = t478.x;
    r12.y = t478.y;
    r12.z = t478.z;
    // 623: max r0.y, r11.y, r11.x
    let t479 = max(r11.y, r11.x);
    r0i.y = bitcast<i32>(t479);
    // 624: max r0.y, r11.z, r0.y
    let t480 = max(r11.z, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t480);
    // 625: min r6.zw, r0.y, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+01, 7.00000000e+00)
    let t481 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), vec2<f32>(10.0, 7.0));
    r6.z = t481.x;
    r6.w = t481.y;
    // 626: add r0.y, r5.w, r6.w
    let t482 = bitcast<f32>(r5i.w) + r6.w;
    r0i.y = bitcast<i32>(t482);
    // 627: add r2.z, r6.z, l(-1.00000000e+00)
    let t483 = r6.z + -1.0;
    r2i.z = bitcast<i32>(t483);
    // 628: mul r3.w, r5.w, r9.z
    let t484 = bitcast<f32>(r5i.w) * bitcast<f32>(r9i.z);
    r3i.w = bitcast<i32>(t484);
    // 629: add r4.w, -r9.z, l(1.00000000e+00)
    let t485 = (-bitcast<f32>(r9i.z)) + 1.0;
    r4i.w = bitcast<i32>(t485);
    // 630: dp2 r5.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t486 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r5i.w = bitcast<i32>(t486);
    // 631: dp3 r6.z, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    r6.z = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    // 632: mul_sat r3.w, r3.w, r6.z
    let t487 = saturate(bitcast<f32>(r3i.w) * r6.z);
    r3i.w = bitcast<i32>(t487);
    // 633: add r0.y, r0.y, r5.w
    let t488 = bitcast<f32>(r0i.y) + bitcast<f32>(r5i.w);
    r0i.y = bitcast<i32>(t488);
    // 634: add r0.y, r0.y, l(-8.00000012e-01)
    let t489 = bitcast<f32>(r0i.y) + -0.8;
    r0i.y = bitcast<i32>(t489);
    // 635: mad r0.y, r0.y, l(-1.61290333e-01), l(1.00000000e+00)
    let t490 = bitcast<f32>(r0i.y) * -0.16129033 + 1.0;
    r0i.y = bitcast<i32>(t490);
    // 636: max r0.y, r0.y, l(3.30000013e-01)
    let t491 = max(bitcast<f32>(r0i.y), 0.33);
    r0i.y = bitcast<i32>(t491);
    // 637: min r0.y, r0.y, l(1.00000000e+00)
    let t492 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t492);
    // 638: mul_sat r10.xyz, r0.y, r12.xyzx
    let t493 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz);
    r10.x = t493.x;
    r10.y = t493.y;
    r10.z = t493.z;
    // 639: add r11.xyz, -r10.xyzx, r13.xyzx
    let t494 = (-r10.xyz) + r13.xyz;
    r11.x = t494.x;
    r11.y = t494.y;
    r11.z = t494.z;
    // 640: mad r10.xyw, r3.w, r11.yzyx, r10.yzyx
    let t495 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * r11.yzx + r10.yzx;
    r10.x = t495.x;
    r10.y = t495.y;
    r10.w = t495.z;
    // 641: ge r0.y, r10.x, r10.y
    r0i.y = select(i32(0i), i32(-1i), r10.x >= r10.y);
    // 642: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 643: mov r12.xy, r10.yxyy
    let t496 = r10.yx;
    r12.x = t496.x;
    r12.y = t496.y;
    // 644: add r13.xy, r10.xyxx, -r12.xyxx
    let t497 = r10.xy + (-r12.xy);
    r13.x = t497.x;
    r13.y = t497.y;
    // 645: mov r12.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t498 = vec2<f32>(-1.0, 0.6666667);
    r12.z = t498.x;
    r12.w = t498.y;
    // 646: mov r13.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t499 = vec2<f32>(1.0, -1.0);
    r13.z = t499.x;
    r13.w = t499.y;
    // 647: mad r12.xyzw, r0.y, r13.xyzw, r12.xyzw
    r12 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r13.xyzw + r12.xyzw;
    // 648: ge r0.y, r10.w, r12.x
    r0i.y = select(i32(0i), i32(-1i), r10.w >= r12.x);
    // 649: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 650: mov r10.xyz, r12.xywx
    let t500 = r12.xyw;
    r10.x = t500.x;
    r10.y = t500.y;
    r10.z = t500.z;
    // 651: mov r12.xyw, r10.wywx
    let t501 = r10.wyx;
    r12.x = t501.x;
    r12.y = t501.y;
    r12.w = t501.z;
    // 652: add r12.xyzw, -r10.xyzw, r12.xyzw
    r12 = (-r10.xyzw) + r12.xyzw;
    // 653: mad r10.xyzw, r0.y, r12.xyzw, r10.xyzw
    r10 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyzw + r10.xyzw;
    // 654: min r0.y, r10.y, r10.w
    let t502 = min(r10.y, r10.w);
    r0i.y = bitcast<i32>(t502);
    // 655: add r0.y, -r0.y, r10.x
    let t503 = (-bitcast<f32>(r0i.y)) + r10.x;
    r0i.y = bitcast<i32>(t503);
    // 656: mad r3.w, r0.y, l(6.00000000e+00), l(1.00000001e-10)
    let t504 = bitcast<f32>(r0i.y) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t504);
    // 657: add r5.w, -r10.y, r10.w
    let t505 = (-r10.y) + r10.w;
    r5i.w = bitcast<i32>(t505);
    // 658: div r3.w, r5.w, r3.w
    let t506 = bitcast<f32>(r5i.w) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t506);
    // 659: add r3.w, r3.w, r10.z
    let t507 = bitcast<f32>(r3i.w) + r10.z;
    r3i.w = bitcast<i32>(t507);
    // 660: add r10.yzw, |r3.w|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t508 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10.y = t508.x;
    r10.z = t508.y;
    r10.w = t508.z;
    // 661: frc r10.yzw, r10.yyzw
    let t509 = fract(r10.yzw);
    r10.y = t509.x;
    r10.z = t509.y;
    r10.w = t509.z;
    // 662: mad r10.yzw, r10.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t510 = r10.yzw * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10.y = t510.x;
    r10.z = t510.y;
    r10.w = t510.z;
    // 663: add_sat r10.yzw, |r10.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t511 = saturate(abs(r10.yzw) + vec3<f32>(-1.0, -1.0, -1.0));
    r10.y = t511.x;
    r10.z = t511.y;
    r10.w = t511.z;
    // 664: add r10.yzw, r10.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t512 = r10.yzw + vec3<f32>(-1.0, -1.0, -1.0);
    r10.y = t512.x;
    r10.z = t512.y;
    r10.w = t512.z;
    // 665: add r3.w, r10.x, l(1.00000001e-10)
    let t513 = r10.x + 1.0e-10;
    r3i.w = bitcast<i32>(t513);
    // 666: div r0.y, r0.y, r3.w
    let t514 = bitcast<f32>(r0i.y) / bitcast<f32>(r3i.w);
    r0i.y = bitcast<i32>(t514);
    // 667: mad r10.yzw, r0.y, r10.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t515 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.yzw + vec3<f32>(1.0, 1.0, 1.0);
    r10.y = t515.x;
    r10.z = t515.y;
    r10.w = t515.z;
    // 668: ge r0.y, r1.y, r1.z
    r0i.y = select(i32(0i), i32(-1i), r1.y >= r1.z);
    // 669: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 670: add r3.w, -r1.z, r1.y
    let t516 = (-r1.z) + r1.y;
    r3i.w = bitcast<i32>(t516);
    // 671: mad r0.y, r0.y, r3.w, r1.z
    let t517 = bitcast<f32>(r0i.y) * bitcast<f32>(r3i.w) + r1.z;
    r0i.y = bitcast<i32>(t517);
    // 672: ge r3.w, r1.x, r0.y
    r3i.w = select(i32(0i), i32(-1i), r1.x >= bitcast<f32>(r0i.y));
    // 673: and r3.w, r3.w, l(1065353216)
    r3i.w = r3i.w & 1065353216i;
    // 674: add r5.w, -r0.y, r1.x
    let t518 = (-bitcast<f32>(r0i.y)) + r1.x;
    r5i.w = bitcast<i32>(t518);
    // 675: mad r0.y, r3.w, r5.w, r0.y
    let t519 = bitcast<f32>(r3i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t519);
    // 676: min r0.y, r10.x, r0.y
    let t520 = min(r10.x, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t520);
    // 677: dp3 r3.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t521 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t521);
    // 678: add r11.xyz, -r1.xyzx, r3.w
    let t522 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r11.x = t522.x;
    r11.y = t522.y;
    r11.z = t522.z;
    // 679: mad r1.xyz, -r2.z, r11.xyzx, r1.xyzx
    let t523 = (-vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z))) * r11.xyz + r1.xyz;
    r1.x = t523.x;
    r1.y = t523.y;
    r1.z = t523.z;
    // 680: mad r10.xyz, r0.y, r10.yzwy, -r1.xyzx
    let t524 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.yzw + (-r1.xyz);
    r10.x = t524.x;
    r10.y = t524.y;
    r10.z = t524.z;
    // 681: mad_sat r0.y, r15.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t525 = saturate(r15.z * -0.5 + 1.0);
    r0i.y = bitcast<i32>(t525);
    // 682: add_sat r2.z, r15.x, r15.x
    let t526 = saturate(r15.x + r15.x);
    r2i.z = bitcast<i32>(t526);
    // 683: add r1.w, -r0.y, r1.w
    let t527 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t527);
    // 684: mul r3.w, r2.x, l(5.00000000e-01)
    let t528 = bitcast<f32>(r2i.x) * 0.5;
    r3i.w = bitcast<i32>(t528);
    // 685: max r3.w, r3.w, l(0.00000000e+00)
    let t529 = max(bitcast<f32>(r3i.w), 0.0);
    r3i.w = bitcast<i32>(t529);
    // 686: min r3.w, r3.w, l(5.00000000e-01)
    let t530 = min(bitcast<f32>(r3i.w), 0.5);
    r3i.w = bitcast<i32>(t530);
    // 687: mad_sat r0.y, r3.w, r1.w, r0.y
    let t531 = saturate(bitcast<f32>(r3i.w) * bitcast<f32>(r1i.w) + bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t531);
    // 688: mov_sat r1.w, r2.x
    let t532 = saturate(bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t532);
    // 689: add_sat r2.x, -r2.x, l(1.00000000e+00)
    let t533 = saturate((-bitcast<f32>(r2i.x)) + 1.0);
    r2i.x = bitcast<i32>(t533);
    // 690: max r2.x, r2.x, r4.z
    let t534 = max(bitcast<f32>(r2i.x), bitcast<f32>(r4i.z));
    r2i.x = bitcast<i32>(t534);
    // 691: mul r1.w, r1.w, r4.y
    let t535 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.y);
    r1i.w = bitcast<i32>(t535);
    // 692: max r3.w, r4.y, r4.x
    let t536 = max(bitcast<f32>(r4i.y), bitcast<f32>(r4i.x));
    r3i.w = bitcast<i32>(t536);
    // 693: max r0.y, r0.y, r1.w
    let t537 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t537);
    // 694: mad r1.xyz, r0.y, r10.xyzx, r1.xyzx
    let t538 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r10.xyz + r1.xyz;
    r1.x = t538.x;
    r1.y = t538.y;
    r1.z = t538.z;
    // 695: mul r1.xyz, r1.xyzx, r5.xyzx
    let t539 = r1.xyz * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r1.x = t539.x;
    r1.y = t539.y;
    r1.z = t539.z;
    // 696: add r5.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    let t540 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r5i.x = bitcast<i32>(t540.x);
    r5i.y = bitcast<i32>(t540.y);
    r5i.z = bitcast<i32>(t540.z);
    r5i.w = bitcast<i32>(t540.w);
    // 697: dp3 r0.y, r5.yzwy, r5.yzwy
    let t541 = dot(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)), vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)));
    r0i.y = bitcast<i32>(t541);
    // 698: sqrt r0.y, r0.y
    let t542 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t542);
    // 699: mad r1.w, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t543 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r1i.w = bitcast<i32>(t543);
    // 700: div_sat r0.y, r5.x, r0.y
    let t544 = saturate(bitcast<f32>(r5i.x) / bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t544);
    // 701: add r4.xy, r0.y, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t545 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + vec2<f32>(-0.5000076, -0.7499962);
    r4i.x = bitcast<i32>(t545.x);
    r4i.y = bitcast<i32>(t545.y);
    // 702: mul r4.xy, r4.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t546 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r4i.x = bitcast<i32>(t546.x);
    r4i.y = bitcast<i32>(t546.y);
    // 703: max r0.y, r1.w, l(0.00000000e+00)
    let t547 = max(bitcast<f32>(r1i.w), 0.0);
    r0i.y = bitcast<i32>(t547);
    // 704: mul r1.w, r2.w, cb3[19].z
    let t548 = r2.w * m.ext[19].z;
    r1i.w = bitcast<i32>(t548);
    // 705: mul r1.w, r1.w, cb3[19].w
    let t549 = bitcast<f32>(r1i.w) * m.ext[19].w;
    r1i.w = bitcast<i32>(t549);
    // 706: sqrt r4.z, r1.w
    let t550 = sqrt(bitcast<f32>(r1i.w));
    r4i.z = bitcast<i32>(t550);
    // 707: mul_sat r1.w, r1.w, l(4.00000000e+00)
    let t551 = saturate(bitcast<f32>(r1i.w) * 4.0);
    r1i.w = bitcast<i32>(t551);
    // 708: mul r1.w, r1.w, cb3[18].x
    let t552 = bitcast<f32>(r1i.w) * m.ext[18].x;
    r1i.w = bitcast<i32>(t552);
    // 709: add_sat r4.z, r4.z, cb3[17].w
    let t553 = saturate(bitcast<f32>(r4i.z) + m.ext[17].w);
    r4i.z = bitcast<i32>(t553);
    // 710: mul r0.y, r0.y, r4.z
    let t554 = bitcast<f32>(r0i.y) * bitcast<f32>(r4i.z);
    r0i.y = bitcast<i32>(t554);
    // 711: mad r5.xy, r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r6.xyxx
    let t555 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.001, 0.001) + r6.xy;
    r5i.x = bitcast<i32>(t555.x);
    r5i.y = bitcast<i32>(t555.y);
    // 712: sample_b_indexable(texture2d) r4.z, r5.xyxx, t4.xywz, s2, cb3[22].y
    let t556 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r4i.z = bitcast<i32>(t556);
    // 713: mul r5.x, r0.y, l(1.00000005e-03)
    let t557 = bitcast<f32>(r0i.y) * 0.001;
    r5i.x = bitcast<i32>(t557);
    // 714: mov r5.zw, -r5.x
    let t558 = (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)));
    r5i.z = bitcast<i32>(t558.x);
    r5i.w = bitcast<i32>(t558.y);
    // 715: mov r5.y, l(0)
    r5i.y = 0i;
    // 716: add r10.xyzw, r5.xzwy, r6.xyxy
    r10 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w), bitcast<f32>(r5i.y)) + r6.xyxy;
    // 717: sample_b_indexable(texture2d) r5.z, r10.xyxx, t4.xywz, s2, cb3[22].y
    let t559 = ac_sample_bias(main_tex, 0u, r10.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.z = bitcast<i32>(t559);
    // 718: sample_b_indexable(texture2d) r5.w, r10.zwzz, t4.xyzw, s2, cb3[22].y
    let t560 = ac_sample_bias(main_tex, 0u, r10.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.w = bitcast<i32>(t560);
    // 719: max r4.z, r4.z, r5.z
    let t561 = max(bitcast<f32>(r4i.z), bitcast<f32>(r5i.z));
    r4i.z = bitcast<i32>(t561);
    // 720: add r10.xyzw, r5.xyyx, r6.xyxy
    r10 = vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.x)) + r6.xyxy;
    // 721: mad r12.xyzw, r5.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r6.xyxy
    r12 = vec4<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r6.xyxy;
    // 722: sample_b_indexable(texture2d) r5.x, r10.xyxx, t4.wxyz, s2, cb3[22].y
    let t562 = ac_sample_bias(main_tex, 0u, r10.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.x = bitcast<i32>(t562);
    // 723: sample_b_indexable(texture2d) r5.y, r10.zwzz, t4.xwyz, s2, cb3[22].y
    let t563 = ac_sample_bias(main_tex, 0u, r10.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.y = bitcast<i32>(t563);
    // 724: max r5.x, r5.y, r5.x
    let t564 = max(bitcast<f32>(r5i.y), bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t564);
    // 725: max r4.z, r4.z, r5.x
    let t565 = max(bitcast<f32>(r4i.z), bitcast<f32>(r5i.x));
    r4i.z = bitcast<i32>(t565);
    // 726: mad r5.xy, -r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r6.xyxx
    let t566 = (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * vec2<f32>(0.001, 0.001) + r6.xy;
    r5i.x = bitcast<i32>(t566.x);
    r5i.y = bitcast<i32>(t566.y);
    // 727: add r0.y, r0.y, r0.y
    let t567 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t567);
    // 728: min r0.y, r0.y, l(1.00000000e+00)
    let t568 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t568);
    // 729: sample_l_indexable(texture2d) r5.z, r6.xyxx, t4.xywz, s2, cb3[22].y
    let t569 = ac_sample_level(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.z = bitcast<i32>(t569);
    // 730: sample_b_indexable(texture2d) r5.x, r5.xyxx, t4.wxyz, s2, cb3[22].y
    let t570 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r5i.x = bitcast<i32>(t570);
    // 731: sample_b_indexable(texture2d) r5.y, r12.zwzz, t4.xwyz, s2, cb3[22].y
    let t571 = ac_sample_bias(main_tex, 0u, r12.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.y = bitcast<i32>(t571);
    // 732: sample_b_indexable(texture2d) r6.x, r12.xyxx, t4.wxyz, s2, cb3[22].y
    r6.x = ac_sample_bias(main_tex, 0u, r12.xy, vec4<f32>(1.0), m.ext[22].y).w;
    // 733: max r5.w, r5.w, r6.x
    let t572 = max(bitcast<f32>(r5i.w), r6.x);
    r5i.w = bitcast<i32>(t572);
    // 734: max r5.x, r5.x, r5.y
    let t573 = max(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t573);
    // 735: max r5.x, r5.x, r5.w
    let t574 = max(bitcast<f32>(r5i.x), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t574);
    // 736: max r4.z, r4.z, r5.x
    let t575 = max(bitcast<f32>(r4i.z), bitcast<f32>(r5i.x));
    r4i.z = bitcast<i32>(t575);
    // 737: max r4.z, r5.z, r4.z
    let t576 = max(bitcast<f32>(r5i.z), bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t576);
    // 738: add r4.z, r4.z, l(-3.00000012e-01)
    let t577 = bitcast<f32>(r4i.z) + -0.3;
    r4i.z = bitcast<i32>(t577);
    // 739: mul_sat r4.z, r4.z, l(2.50000000e+00)
    let t578 = saturate(bitcast<f32>(r4i.z) * 2.5);
    r4i.z = bitcast<i32>(t578);
    // 740: add r4.z, -r5.z, r4.z
    let t579 = (-bitcast<f32>(r5i.z)) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t579);
    // 741: mad r0.y, r0.y, r4.z, r5.z
    let t580 = bitcast<f32>(r0i.y) * bitcast<f32>(r4i.z) + bitcast<f32>(r5i.z);
    r0i.y = bitcast<i32>(t580);
    // 742: add r0.y, -r11.w, r0.y
    let t581 = (-r11.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t581);
    // 743: mad r0.y, r1.w, r0.y, r11.w
    let t582 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y) + r11.w;
    r0i.y = bitcast<i32>(t582);
    // 744: mov r5.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t583 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r5i.x = t583.x;
    r5i.z = t583.y;
    // 745: mov r5.y, cb0[21].x
    r5i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 746: mul r5.xyz, r5.xyzx, v1.xywx
    let t584 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * v1.xyw;
    r5i.x = bitcast<i32>(t584.x);
    r5i.y = bitcast<i32>(t584.y);
    r5i.z = bitcast<i32>(t584.z);
    // 747: mul r5.w, r5.y, l(5.00000000e-01)
    let t585 = bitcast<f32>(r5i.y) * 0.5;
    r5i.w = bitcast<i32>(t585);
    // 748: add r5.xy, r5.z, r5.xwxx
    let t586 = vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t586.x);
    r5i.y = bitcast<i32>(t586.y);
    // 749: div r5.xy, r5.xyxx, v1.w
    let t587 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) / v1.ww;
    r5i.x = bitcast<i32>(t587.x);
    r5i.y = bitcast<i32>(t587.y);
    // 750: mad r1.w, -r5.y, cb0[22].y, cb0[22].y
    let t588 = (-bitcast<f32>(r5i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r1i.w = bitcast<i32>(t588);
    // 751: mul r5.xy, r5.xyxx, cb0[22].xyxx
    let t589 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r5i.x = bitcast<i32>(t589.x);
    r5i.y = bitcast<i32>(t589.y);
    // 752: lt r4.z, cb0[21].x, l(0.00000000e+00)
    r4i.z = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 753: movc r1.w, r4.z, r1.w, r5.y
    r1i.w = select(r5i.y, r1i.w, (r4i.z != i32(0i)));
    // 754: mul r4.z, r5.x, l(2.50000000e-01)
    let t590 = bitcast<f32>(r5i.x) * 0.25;
    r4i.z = bitcast<i32>(t590);
    // 755: mul r1.w, r1.w, l(2.50000000e-01)
    let t591 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t591);
    // 756: ge r5.x, r1.w, -r1.w
    r5i.x = select(i32(0i), i32(-1i), bitcast<f32>(r1i.w) >= (-bitcast<f32>(r1i.w)));
    // 757: frc r1.w, |r1.w|
    let t592 = fract(abs(bitcast<f32>(r1i.w)));
    r1i.w = bitcast<i32>(t592);
    // 758: movc r1.w, r5.x, r1.w, -r1.w
    let t593 = select((-bitcast<f32>(r1i.w)), bitcast<f32>(r1i.w), (r5i.x != i32(0i)));
    r1i.w = bitcast<i32>(t593);
    // 759: mul r1.w, r1.w, l(4.00000000e+00)
    let t594 = bitcast<f32>(r1i.w) * 4.0;
    r1i.w = bitcast<i32>(t594);
    // 760: ftoi r1.w, r1.w
    r1i.w = i32(bitcast<f32>(r1i.w));
    // 761: ishl r1.w, r1.w, l(2)
    r1i.w = r1i.w << (bitcast<u32>(2i) & u32(31u));
    // 762: ge r5.x, r4.z, -r4.z
    r5i.x = select(i32(0i), i32(-1i), bitcast<f32>(r4i.z) >= (-bitcast<f32>(r4i.z)));
    // 763: frc r4.z, |r4.z|
    let t595 = fract(abs(bitcast<f32>(r4i.z)));
    r4i.z = bitcast<i32>(t595);
    // 764: movc r4.z, r5.x, r4.z, -r4.z
    let t596 = select((-bitcast<f32>(r4i.z)), bitcast<f32>(r4i.z), (r5i.x != i32(0i)));
    r4i.z = bitcast<i32>(t596);
    // 765: mul r4.z, r4.z, l(4.00000000e+00)
    let t597 = bitcast<f32>(r4i.z) * 4.0;
    r4i.z = bitcast<i32>(t597);
    // 766: ftoi r4.z, r4.z
    r4i.z = i32(bitcast<f32>(r4i.z));
    // 767: iadd r1.w, r1.w, r4.z
    r1i.w = r1i.w + r4i.z;
    // 768: mul r1.w, l(6.25000000e-02), icb[r1.w + 0].x
    let t598 = 0.0625 * ac_cloth_mul_line_icb[r1i.w + 0].x;
    r1i.w = bitcast<i32>(t598);
    // 769: mul_sat r4.z, r0.y, l(1.00001001e+00)
    let t599 = saturate(bitcast<f32>(r0i.y) * 1.00001);
    r4i.z = bitcast<i32>(t599);
    // 770: ge r4.z, r4.z, r1.w
    r4i.z = select(i32(0i), i32(-1i), bitcast<f32>(r4i.z) >= bitcast<f32>(r1i.w));
    // 771: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 772: add r4.z, -r0.y, r4.z
    let t600 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t600);
    // 773: mad r4.z, cb3[16].y, r4.z, r0.y
    let t601 = m.ext[16].y * bitcast<f32>(r4i.z) + bitcast<f32>(r0i.y);
    r4i.z = bitcast<i32>(t601);
    // 774: min r0.y, r0.y, r4.z
    let t602 = min(bitcast<f32>(r0i.y), bitcast<f32>(r4i.z));
    r0i.y = bitcast<i32>(t602);
    // 775: mul r0.y, r0.y, cb3[18].y
    let t603 = bitcast<f32>(r0i.y) * m.ext[18].y;
    r0i.y = bitcast<i32>(t603);
    // 776: mul_sat r4.z, cb3[17].z, l(1.00001001e+00)
    let t604 = saturate(m.ext[17].z * 1.00001);
    r4i.z = bitcast<i32>(t604);
    // 777: ge r1.w, r4.z, r1.w
    r1i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.z) >= bitcast<f32>(r1i.w));
    // 778: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 779: min r0.y, r0.y, r1.w
    let t605 = min(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t605);
    // 780: mul r0.y, r0.y, cb3[16].w
    let t606 = bitcast<f32>(r0i.y) * m.ext[16].w;
    r0i.y = bitcast<i32>(t606);
    // 781: mul r1.w, cb3[19].w, cb3[19].z
    let t607 = m.ext[19].w * m.ext[19].z;
    r1i.w = bitcast<i32>(t607);
    // 782: mul r1.w, r2.w, r1.w
    let t608 = r2.w * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t608);
    // 783: round_pi r1.w, r1.w
    let t609 = ceil(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t609);
    // 784: mul r0.y, r0.y, r1.w
    let t610 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t610);
    // 785: mad r5.xy, v11.xyxx, cb3[8].xyxx, cb3[8].zwzz
    let t611 = v11.xy * m.ext[8].xy + m.ext[8].zw;
    r5i.x = bitcast<i32>(t611.x);
    r5i.y = bitcast<i32>(t611.y);
    // 786: mad r5.zw, v5.xxxy, cb3[8].xxxy, cb3[8].zzzw
    let t612 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r5i.z = bitcast<i32>(t612.x);
    r5i.w = bitcast<i32>(t612.y);
    // 787: add r5.xy, -r5.zwzz, r5.xyxx
    let t613 = (-vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t613.x);
    r5i.y = bitcast<i32>(t613.y);
    // 788: mad r5.xy, cb3[17].x, r5.xyxx, r5.zwzz
    let t614 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)) + vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t614.x);
    r5i.y = bitcast<i32>(t614.y);
    // 789: sample_indexable(texture2d) r6.xyz, r5.xyxx, t13.xyzw, s14
    let t615 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyz;
    r6.x = t615.x;
    r6.y = t615.y;
    r6.z = t615.z;
    // 790: sample_indexable(texture2d) r5.xyz, r5.xyxx, t12.xyzw, s13
    let t616 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec4<f32>(0.0)).xyz;
    r5i.x = bitcast<i32>(t616.x);
    r5i.y = bitcast<i32>(t616.y);
    r5i.z = bitcast<i32>(t616.z);
    // 791: add r5.xyz, -r5.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t617 = (-vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t617.x);
    r5i.y = bitcast<i32>(t617.y);
    r5i.z = bitcast<i32>(t617.z);
    // 792: add r6.xyz, -r6.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t618 = (-r6.yxz) + vec3<f32>(2.0, 1.0, 1.0);
    r6.x = t618.x;
    r6.y = t618.y;
    r6.z = t618.z;
    // 793: round_ne r1.w, cb3[15].w
    let t619 = round(m.ext[15].w);
    r1i.w = bitcast<i32>(t619);
    // 794: max r2.w, r6.x, r1.w
    r2.w = max(r6.x, bitcast<f32>(r1i.w));
    // 795: min r5.yz, r5.yyzy, r6.yyzy
    let t620 = min(vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r6.yz);
    r5i.y = bitcast<i32>(t620.x);
    r5i.z = bitcast<i32>(t620.y);
    // 796: max r1.w, r1.w, r5.y
    let t621 = max(bitcast<f32>(r1i.w), bitcast<f32>(r5i.y));
    r1i.w = bitcast<i32>(t621);
    // 797: add_sat r2.w, r2.w, l(-1.00000000e+00)
    r2.w = saturate(r2.w + -1.0);
    // 798: min r1.w, r1.w, r2.w
    let t622 = min(bitcast<f32>(r1i.w), r2.w);
    r1i.w = bitcast<i32>(t622);
    // 799: round_ne r2.w, cb3[18].z
    r2.w = round(m.ext[18].z);
    // 800: max r4.z, r5.x, r2.w
    let t623 = max(bitcast<f32>(r5i.x), r2.w);
    r4i.z = bitcast<i32>(t623);
    // 801: max r2.w, r5.z, r2.w
    r2.w = max(bitcast<f32>(r5i.z), r2.w);
    // 802: add_sat r4.z, r4.z, l(-1.00000000e+00)
    let t624 = saturate(bitcast<f32>(r4i.z) + -1.0);
    r4i.z = bitcast<i32>(t624);
    // 803: min r2.w, r2.w, r4.z
    r2.w = min(r2.w, bitcast<f32>(r4i.z));
    // 804: min r1.w, r1.w, r2.w
    let t625 = min(bitcast<f32>(r1i.w), r2.w);
    r1i.w = bitcast<i32>(t625);
    // 805: round_ne r1.w, r1.w
    let t626 = round(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t626);
    // 806: mul r0.y, r0.y, r1.w
    let t627 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t627);
    // 807: add r1.w, v5.z, -cb0[21].y
    let t628 = v5.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r1i.w = bitcast<i32>(t628);
    // 808: add r1.w, r1.w, l(-5.00000000e+00)
    let t629 = bitcast<f32>(r1i.w) + -5.0;
    r1i.w = bitcast<i32>(t629);
    // 809: mul_sat r1.w, r1.w, l(1.00000001e-01)
    let t630 = saturate(bitcast<f32>(r1i.w) * 0.1);
    r1i.w = bitcast<i32>(t630);
    // 810: add r1.w, -r1.w, l(1.00000000e+00)
    let t631 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t631);
    // 811: min o0.w, r0.y, r1.w
    let t632 = min(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    o0.w = t632;
    // 812: max r0.y, r4.w, r3.w
    let t633 = max(bitcast<f32>(r4i.w), bitcast<f32>(r3i.w));
    r0i.y = bitcast<i32>(t633);
    // 813: max r1.w, r4.y, l(0.00000000e+00)
    let t634 = max(bitcast<f32>(r4i.y), 0.0);
    r1i.w = bitcast<i32>(t634);
    // 814: mov_sat r4.x, r4.x
    let t635 = saturate(bitcast<f32>(r4i.x));
    r4i.x = bitcast<i32>(t635);
    // 815: mul r2.w, r4.x, l(5.00000000e-01)
    r2.w = bitcast<f32>(r4i.x) * 0.5;
    // 816: mad r4.x, -r4.x, l(5.00000000e-01), l(1.00000000e+00)
    let t636 = (-bitcast<f32>(r4i.x)) * 0.5 + 1.0;
    r4i.x = bitcast<i32>(t636);
    // 817: mad r1.w, r1.w, r4.x, r2.w
    let t637 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.x) + r2.w;
    r1i.w = bitcast<i32>(t637);
    // 818: add r2.w, r1.w, l(5.49999997e-02)
    r2.w = bitcast<f32>(r1i.w) + 0.055;
    // 819: mul r2.w, r2.w, l(9.47867334e-01)
    r2.w = r2.w * 0.94786733;
    // 820: log r2.w, r2.w
    r2.w = log2(r2.w);
    // 821: mul r2.w, r2.w, l(2.40000010e+00)
    r2.w = r2.w * 2.4;
    // 822: exp r2.w, r2.w
    r2.w = exp2(r2.w);
    // 823: mul r4.x, r1.w, l(7.73993805e-02)
    let t638 = bitcast<f32>(r1i.w) * 0.07739938;
    r4i.x = bitcast<i32>(t638);
    // 824: ge r1.w, l(4.04499993e-02), r1.w
    r1i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r1i.w));
    // 825: movc r1.w, r1.w, r4.x, r2.w
    r1i.w = select(bitcast<i32>(r2.w), r4i.x, (r1i.w != i32(0i)));
    // 826: mad r2.w, -r1.w, l(-5.00000000e-01), l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r1i.w)) * -0.5 + 1.0;
    // 827: dp3 r4.x, r3.xyzx, r3.xyzx
    let t639 = dot(r3.xyz, r3.xyz);
    r4i.x = bitcast<i32>(t639);
    // 828: max r4.x, r4.x, l(1.17549435e-38)
    let t640 = max(bitcast<f32>(r4i.x), 1.1754944e-38);
    r4i.x = bitcast<i32>(t640);
    // 829: rsq r4.x, r4.x
    let t641 = inverseSqrt(bitcast<f32>(r4i.x));
    r4i.x = bitcast<i32>(t641);
    // 830: mul r3.xyz, r3.xyzx, r4.x
    let t642 = r3.xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r3.x = t642.x;
    r3.y = t642.y;
    r3.z = t642.z;
    // 831: and r4.x, v12.x, l(1065353216)
    r4i.x = select(0i, -1i, front) & 1065353216i;
    // 832: mul r4.yzw, r4.x, v7.xxyz
    let t643 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * v7.xyz;
    r4i.y = bitcast<i32>(t643.x);
    r4i.z = bitcast<i32>(t643.y);
    r4i.w = bitcast<i32>(t643.z);
    // 833: dp3 r5.x, r4.yzwy, r4.yzwy
    let t644 = dot(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)), vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)));
    r5i.x = bitcast<i32>(t644);
    // 834: rsq r5.x, r5.x
    let t645 = inverseSqrt(bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t645);
    // 835: mul r5.yzw, r4.yyzw, r5.x
    let t646 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x));
    r5i.y = bitcast<i32>(t646.x);
    r5i.z = bitcast<i32>(t646.y);
    r5i.w = bitcast<i32>(t646.z);
    // 836: mad r4.y, r4.z, r5.x, l(1.00000000e+00)
    let t647 = bitcast<f32>(r4i.z) * bitcast<f32>(r5i.x) + 1.0;
    r4i.y = bitcast<i32>(t647);
    // 837: mul_sat r4.y, r4.y, l(5.00000000e-01)
    let t648 = saturate(bitcast<f32>(r4i.y) * 0.5);
    r4i.y = bitcast<i32>(t648);
    // 838: dp3 r3.x, r5.yzwy, r3.xyzx
    r3.x = dot(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)), r3.xyz);
    // 839: mul r5.xyz, r5.yzwy, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t649 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r5i.x = bitcast<i32>(t649.x);
    r5i.y = bitcast<i32>(t649.y);
    r5i.z = bitcast<i32>(t649.z);
    // 840: dp3 r3.y, r5.xyzx, r7.xyzx
    r3.y = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r7.xyz);
    // 841: add r3.y, r3.y, l(6.00000024e-01)
    r3.y = r3.y + 0.6;
    // 842: mad_sat r3.y, r3.y, l(-4.16666651e+00), l(5.00000000e+00)
    r3.y = saturate(r3.y * -4.1666665 + 5.0);
    // 843: mad r3.z, -r1.w, l(-5.00000000e-01), r3.x
    r3.z = (-bitcast<f32>(r1i.w)) * -0.5 + r3.x;
    // 844: add_sat r3.x, r3.x, l(2.00000003e-01)
    r3.x = saturate(r3.x + 0.2);
    // 845: mad r1.w, r1.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t650 = bitcast<f32>(r1i.w) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t650);
    // 846: div r2.w, r3.z, r2.w
    r2.w = r3.z / r2.w;
    // 847: mul r3.z, r2.w, l(7.69230783e-01)
    r3.z = r2.w * 0.7692308;
    // 848: add r2.w, r2.w, l(2.00000003e-01)
    r2.w = r2.w + 0.2;
    // 849: mul r2.w, r2.w, l(7.69230783e-01)
    r2.w = r2.w * 0.7692308;
    // 850: sample_indexable(texture2d) r2.w, r2.w, t11.xzwy, s12
    r2.w = textureSampleLevel(lamp_tex, ramp_samp, r2.ww, 0.0).y;
    // 851: mad_sat r2.w, r2.w, l(1.20000005e+00), l(-3.00000012e-01)
    r2.w = saturate(r2.w * 1.2 + -0.3);
    // 852: sample_indexable(texture2d) r3.z, r3.z, t11.xzyw, s12
    r3.z = textureSampleLevel(lamp_tex, ramp_samp, r3.zz, 0.0).y;
    // 853: mov_sat r3.z, r3.z
    r3.z = saturate(r3.z);
    // 854: add r3.z, -r2.w, r3.z
    r3.z = (-r2.w) + r3.z;
    // 855: mad r0.y, r0.y, r3.z, r2.w
    let t651 = bitcast<f32>(r0i.y) * r3.z + r2.w;
    r0i.y = bitcast<i32>(t651);
    // 856: add r2.w, -r3.w, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r3i.w)) + 1.0;
    // 857: max r2.w, r2.w, r4.y
    r2.w = max(r2.w, bitcast<f32>(r4i.y));
    // 858: mul r0.y, r0.y, r2.w
    let t652 = bitcast<f32>(r0i.y) * r2.w;
    r0i.y = bitcast<i32>(t652);
    // 859: mul r0.y, r3.y, r0.y
    let t653 = r3.y * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t653);
    // 860: mul r0.y, r2.z, r0.y
    let t654 = bitcast<f32>(r2i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t654);
    // 861: mad r2.z, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    let t655 = bitcast<f32>(r8i.x) * 0.75 + 1.0;
    r2i.z = bitcast<i32>(t655);
    // 862: mul r2.w, r2.y, r0.y
    r2.w = bitcast<f32>(r2i.y) * bitcast<f32>(r0i.y);
    // 863: mul r2.z, r2.w, r2.z
    let t656 = r2.w * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t656);
    // 864: mul r0.y, r0.y, r2.z
    let t657 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.z);
    r0i.y = bitcast<i32>(t657);
    // 865: mul r0.y, r4.x, r0.y
    let t658 = bitcast<f32>(r4i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t658);
    // 866: mad r4.yzw, r9.xxyw, l(0.00000000e+00, 2.00000003e-01, 2.00000003e-01, 2.00000003e-01), l(0.00000000e+00, 2.00000003e-01, 2.00000003e-01, 2.00000003e-01)
    let t659 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r4i.y = bitcast<i32>(t659.x);
    r4i.z = bitcast<i32>(t659.y);
    r4i.w = bitcast<i32>(t659.z);
    // 867: dp3 r2.z, r4.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t660 = dot(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t660);
    // 868: add r5.xyz, -r4.yzwy, r2.z
    let t661 = (-vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r5i.x = bitcast<i32>(t661.x);
    r5i.y = bitcast<i32>(t661.y);
    r5i.z = bitcast<i32>(t661.z);
    // 869: mad r4.yzw, r5.xxyz, l(0.00000000e+00, 3.00000012e-01, 3.00000012e-01, 3.00000012e-01), r4.yyzw
    let t662 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w));
    r4i.y = bitcast<i32>(t662.x);
    r4i.z = bitcast<i32>(t662.y);
    r4i.w = bitcast<i32>(t662.z);
    // 870: mad r5.xyz, r9.xywx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t663 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r5i.x = bitcast<i32>(t663.x);
    r5i.y = bitcast<i32>(t663.y);
    r5i.z = bitcast<i32>(t663.z);
    // 871: dp3 r2.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t664 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t664);
    // 872: add r6.xyz, -r5.xyzx, r2.z
    let t665 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r6.x = t665.x;
    r6.y = t665.y;
    r6.z = t665.z;
    // 873: mad r5.xyz, r6.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r5.xyzx
    let t666 = r6.xyz * vec3<f32>(-0.3, -0.3, -0.3) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t666.x);
    r5i.y = bitcast<i32>(t666.y);
    r5i.z = bitcast<i32>(t666.z);
    // 874: add r4.yzw, r4.yyzw, -r5.xxyz
    let t667 = vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.y = bitcast<i32>(t667.x);
    r4i.z = bitcast<i32>(t667.y);
    r4i.w = bitcast<i32>(t667.z);
    // 875: mad r3.yzw, r3.w, r4.yyzw, r5.xxyz
    let t668 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r3.y = t668.x;
    r3.z = t668.y;
    r3i.w = bitcast<i32>(t668.z);
    // 876: mul r3.yzw, r0.y, r3.yyzw
    let t669 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t669.x;
    r3.z = t669.y;
    r3i.w = bitcast<i32>(t669.z);
    // 877: add r0.y, r7.w, l(5.00000000e-01)
    let t670 = r7.w + 0.5;
    r0i.y = bitcast<i32>(t670);
    // 878: min r0.y, r0.y, l(1.00000000e+00)
    let t671 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t671);
    // 879: mul r3.yzw, r0.y, r3.yyzw
    let t672 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t672.x;
    r3.z = t672.y;
    r3i.w = bitcast<i32>(t672.z);
    // 880: add r4.yzw, -cb0[20].xxyz, cb1[3].xxyz
    let t673 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r4i.y = bitcast<i32>(t673.x);
    r4i.z = bitcast<i32>(t673.y);
    r4i.w = bitcast<i32>(t673.z);
    // 881: dp3 r0.y, r4.yzwy, r4.yzwy
    let t674 = dot(vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)), vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)));
    r0i.y = bitcast<i32>(t674);
    // 882: sqrt r0.y, r0.y
    let t675 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t675);
    // 883: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t676 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t676);
    // 884: max r0.y, r0.y, l(0.00000000e+00)
    let t677 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t677);
    // 885: mul r3.yzw, r0.y, r3.yyzw
    let t678 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t678.x;
    r3.z = t678.y;
    r3i.w = bitcast<i32>(t678.z);
    // 886: mul r3.yzw, r2.x, r3.yyzw
    let t679 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r3.y = t679.x;
    r3.z = t679.y;
    r3i.w = bitcast<i32>(t679.z);
    // 887: mul_sat r3.yzw, r3.yyzw, cb0[7].xxyz
    let t680 = saturate(vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w)) * ac_light_color().xyz);
    r3.y = t680.x;
    r3.z = t680.y;
    r3i.w = bitcast<i32>(t680.z);
    // 888: add r0.y, r1.w, r3.x
    let t681 = bitcast<f32>(r1i.w) + r3.x;
    r0i.y = bitcast<i32>(t681);
    // 889: add r1.w, r1.w, r1.w
    let t682 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t682);
    // 890: mul r0.y, r0.y, l(-4.00000006e-01)
    let t683 = bitcast<f32>(r0i.y) * -0.4;
    r0i.y = bitcast<i32>(t683);
    // 891: div r0.y, r0.y, r1.w
    let t684 = bitcast<f32>(r0i.y) / bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t684);
    // 892: add_sat r0.y, r0.y, l(4.00000006e-01)
    let t685 = saturate(bitcast<f32>(r0i.y) + 0.4);
    r0i.y = bitcast<i32>(t685);
    // 893: mul r0.y, r8.z, r0.y
    let t686 = bitcast<f32>(r8i.z) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t686);
    // 894: mul r0.y, r4.x, r0.y
    let t687 = bitcast<f32>(r4i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t687);
    // 895: mul r0.y, r7.w, r0.y
    let t688 = r7.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t688);
    // 896: mul r0.y, r2.y, r0.y
    let t689 = bitcast<f32>(r2i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t689);
    // 897: mad r1.w, r0.y, r2.x, l(-5.00000000e-01)
    let t690 = bitcast<f32>(r0i.y) * bitcast<f32>(r2i.x) + -0.5;
    r1i.w = bitcast<i32>(t690);
    // 898: mul r0.y, r2.x, r0.y
    let t691 = bitcast<f32>(r2i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t691);
    // 899: mad r1.w, -r1.w, l(2.00000000e+00), l(1.00000000e+00)
    let t692 = (-bitcast<f32>(r1i.w)) * 2.0 + 1.0;
    r1i.w = bitcast<i32>(t692);
    // 900: add r2.xyz, -r9.xywx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t693 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t693.x);
    r2i.y = bitcast<i32>(t693.y);
    r2i.z = bitcast<i32>(t693.z);
    // 901: mad r2.xyz, -r1.w, r2.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t694 = (-vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t694.x);
    r2i.y = bitcast<i32>(t694.y);
    r2i.z = bitcast<i32>(t694.z);
    // 902: lt r1.w, l(5.00000000e-01), r0.y
    r1i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r0i.y));
    // 903: add r0.y, r0.y, r0.y
    let t695 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t695);
    // 904: mul r4.xyz, r9.xywx, r0.y
    let t696 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r4i.x = bitcast<i32>(t696.x);
    r4i.y = bitcast<i32>(t696.y);
    r4i.z = bitcast<i32>(t696.z);
    // 905: movc_sat r2.xyz, r1.w, r2.xyzx, r4.xyzx
    let t697 = saturate(select(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), (r1i.www != vec3<i32>(0i))));
    r2i.x = bitcast<i32>(t697.x);
    r2i.y = bitcast<i32>(t697.y);
    r2i.z = bitcast<i32>(t697.z);
    // 906: mad r0.xyz, r0.xzwx, r1.xyzx, r2.xyzx
    let t698 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t698.x;
    r0i.y = bitcast<i32>(t698.y);
    r0i.z = bitcast<i32>(t698.z);
    // 907: add r0.xyz, r0.xyzx, r3.yzwy
    let t699 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(r3.y, r3.z, bitcast<f32>(r3i.w));
    r0.x = t699.x;
    r0i.y = bitcast<i32>(t699.y);
    r0i.z = bitcast<i32>(t699.z);
    // 908: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t700 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t700.x;
    r0i.y = bitcast<i32>(t700.y);
    r0i.z = bitcast<i32>(t700.z);
    // 909: min r0.xyz, r0.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00)
    let t701 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.98, 0.98, 0.98));
    r0.x = t701.x;
    r0i.y = bitcast<i32>(t701.y);
    r0i.z = bitcast<i32>(t701.z);
    // 910: add r1.xyz, -r0.xyzx, cb3[14].xyzx
    let t702 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[14].xyz;
    r1.x = t702.x;
    r1.y = t702.y;
    r1.z = t702.z;
    // 911: mad r0.w, cb3[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t703 = m.ext[15].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t703);
    // 912: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t704 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0.x = t704.x;
    r0i.y = bitcast<i32>(t704.y);
    r0i.z = bitcast<i32>(t704.z);
    // 913: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t705 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t705.x;
    r0i.y = bitcast<i32>(t705.y);
    r0i.z = bitcast<i32>(t705.z);
    // 914: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t706 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0.x = t706.x;
    r0i.y = bitcast<i32>(t706.y);
    r0i.z = bitcast<i32>(t706.z);
    // 915: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t707 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1.x = t707.x;
    r1.y = t707.y;
    r1.z = t707.z;
    // 916: mul r2.xyz, r0.xyzx, r1.xyzx
    let t708 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.xyz;
    r2i.x = bitcast<i32>(t708.x);
    r2i.y = bitcast<i32>(t708.y);
    r2i.z = bitcast<i32>(t708.z);
    // 917: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t709 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * r1.xyz + vec4<f32>(0.0).xyz;
    r0.x = t709.x;
    r0i.y = bitcast<i32>(t709.y);
    r0i.z = bitcast<i32>(t709.z);
    // 918: mov_sat r0.w, cb0[58].x
    let t710 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t710);
    // 919: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t711 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t711.x;
    o0.y = t711.y;
    o0.z = t711.z;
    // 920: ret
    return o0;
}

// AC/cloth, pass ShadowCaster, pixel program.
const ac_cloth_mul_cut_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_mul_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t53 = 0.0625 * ac_cloth_mul_cut_icb[r0i.z + 0].x;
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
    _ = ac_cloth_mul_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_cloth_mul_line(i, false, ac_main_shadow(i));
}
