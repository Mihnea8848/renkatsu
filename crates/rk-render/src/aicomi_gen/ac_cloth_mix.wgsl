// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/cloth, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_cloth_mix_icb = array<vec4<f32>, 19>(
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
fn ac_cloth_mix(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 255: add r13.xyz, -r12.xyzx, cb4[1].xyzx
    let t151 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + m.ext[1].xyz;
    r13i.x = bitcast<i32>(t151.x);
    r13i.y = bitcast<i32>(t151.y);
    r13.z = t151.z;
    // 256: mad r12.xyz, r3.w, r13.xyzx, r12.xyzx
    let t152 = r3.www * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r12i.x = bitcast<i32>(t152.x);
    r12i.y = bitcast<i32>(t152.y);
    r12.z = t152.z;
    // 257: mad r13.xyz, r2.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t153 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r13i.x = bitcast<i32>(t153.x);
    r13i.y = bitcast<i32>(t153.y);
    r13.z = t153.z;
    // 258: dp3 r8.x, r8.xyzx, r6.xyzx
    let t154 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), r6.xyz);
    r8i.x = bitcast<i32>(t154);
    // 259: dp3 r8.y, r10.xyzx, r6.xyzx
    let t155 = dot(r10.xyz, r6.xyz);
    r8i.y = bitcast<i32>(t155);
    // 260: dp3 r8.z, r11.xyzx, r6.xyzx
    r8.z = dot(r11.xyz, r6.xyz);
    // 261: dp3 r3.w, r8.xyzx, r1.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 262: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 263: max r4.z, r3.w, l(9.99999975e-05)
    let t156 = max(r3.w, 0.0001);
    r4i.z = bitcast<i32>(t156);
    // 264: mul r5.z, r4.z, r4.z
    r5.z = bitcast<f32>(r4i.z) * bitcast<f32>(r4i.z);
    // 265: mul r4.z, r4.z, r5.z
    let t157 = bitcast<f32>(r4i.z) * r5.z;
    r4i.z = bitcast<i32>(t157);
    // 266: mad r4.z, r4.z, l(1.20000000e+01), l(3.00000012e-01)
    let t158 = bitcast<f32>(r4i.z) * 12.0 + 0.3;
    r4i.z = bitcast<i32>(t158);
    // 267: mul r6.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r6 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 268: round_ni r8.xyzw, r6.xyzw
    let t159 = floor(r6.xyzw);
    r8i.x = bitcast<i32>(t159.x);
    r8i.y = bitcast<i32>(t159.y);
    r8.z = t159.z;
    r8i.w = bitcast<i32>(t159.w);
    // 269: frc r6.xyzw, r6.xyzw
    r6 = fract(r6.xyzw);
    // 270: mul r10.xyzw, r6.xyzw, r6.xyzw
    let t160 = r6.xyzw * r6.xyzw;
    r10.x = t160.x;
    r10.y = t160.y;
    r10.z = t160.z;
    r10i.w = bitcast<i32>(t160.w);
    // 271: mad r6.xyzw, -r6.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r6 = (-r6.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 272: mul r11.xyzw, r6.xyzw, r10.xyzw
    let t161 = r6.xyzw * vec4<f32>(r10.x, r10.y, r10.z, bitcast<f32>(r10i.w));
    r11.x = t161.x;
    r11.y = t161.y;
    r11.z = t161.z;
    r11i.w = bitcast<i32>(t161.w);
    // 273: add r14.xyzw, r8.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t162 = vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r14i.x = bitcast<i32>(t162.x);
    r14i.y = bitcast<i32>(t162.y);
    r14i.z = bitcast<i32>(t162.z);
    r14i.w = bitcast<i32>(t162.w);
    // 274: add r15.xyzw, r8.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t163 = vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    r15i.x = bitcast<i32>(t163.x);
    r15i.y = bitcast<i32>(t163.y);
    r15i.z = bitcast<i32>(t163.z);
    r15i.w = bitcast<i32>(t163.w);
    // 275: dp2 r5.z, r8.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.z = dot(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), vec2<f32>(12.9898, 78.233));
    // 276: sincos r5.z, null, r5.z
    let sc276_sin = sin(r5.z);
    r5.z = sc276_sin;
    // 277: mul r5.z, r5.z, l(4.37585469e+04)
    r5.z = r5.z * 43758.547;
    // 278: dp2 r5.w, r14.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t164 = dot(vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t164);
    // 279: sincos r5.w, null, r5.w
    let sc279_sin = sin(bitcast<f32>(r5i.w));
    let t165 = sc279_sin;
    r5i.w = bitcast<i32>(t165);
    // 280: mul r5.w, r5.w, l(4.37585469e+04)
    let t166 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t166);
    // 281: frc r5.zw, r5.zzzw
    let t167 = fract(vec2<f32>(r5.z, bitcast<f32>(r5i.w)));
    r5.z = t167.x;
    r5i.w = bitcast<i32>(t167.y);
    // 282: dp2 r8.x, r14.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t168 = dot(vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.w)), vec2<f32>(12.9898, 78.233));
    r8i.x = bitcast<i32>(t168);
    // 283: sincos r8.x, null, r8.x
    let sc283_sin = sin(bitcast<f32>(r8i.x));
    let t169 = sc283_sin;
    r8i.x = bitcast<i32>(t169);
    // 284: mul r8.x, r8.x, l(4.37585469e+04)
    let t170 = bitcast<f32>(r8i.x) * 43758.547;
    r8i.x = bitcast<i32>(t170);
    // 285: dp2 r8.y, r15.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t171 = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(12.9898, 78.233));
    r8i.y = bitcast<i32>(t171);
    // 286: sincos r8.y, null, r8.y
    let sc286_sin = sin(bitcast<f32>(r8i.y));
    let t172 = sc286_sin;
    r8i.y = bitcast<i32>(t172);
    // 287: mul r8.y, r8.y, l(4.37585469e+04)
    let t173 = bitcast<f32>(r8i.y) * 43758.547;
    r8i.y = bitcast<i32>(t173);
    // 288: frc r8.xy, r8.xyxx
    let t174 = fract(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r8i.x = bitcast<i32>(t174.x);
    r8i.y = bitcast<i32>(t174.y);
    // 289: mad r6.xyzw, -r10.xyzw, r6.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r6 = (-vec4<f32>(r10.x, r10.y, r10.z, bitcast<f32>(r10i.w))) * r6.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 290: mul r5.w, r5.w, r11.x
    let t175 = bitcast<f32>(r5i.w) * r11.x;
    r5i.w = bitcast<i32>(t175);
    // 291: mad r5.z, r6.x, r5.z, r5.w
    r5.z = r6.x * r5.z + bitcast<f32>(r5i.w);
    // 292: mul r5.w, r8.y, r11.x
    let t176 = bitcast<f32>(r8i.y) * r11.x;
    r5i.w = bitcast<i32>(t176);
    // 293: mad r5.w, r6.x, r8.x, r5.w
    let t177 = r6.x * bitcast<f32>(r8i.x) + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t177);
    // 294: mul r5.w, r5.w, r11.y
    let t178 = bitcast<f32>(r5i.w) * r11.y;
    r5i.w = bitcast<i32>(t178);
    // 295: mad r5.z, r6.y, r5.z, r5.w
    r5.z = r6.y * r5.z + bitcast<f32>(r5i.w);
    // 296: add r10.xyzw, r8.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t179 = vec4<f32>(r8.z, bitcast<f32>(r8i.w), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r10.x = t179.x;
    r10.y = t179.y;
    r10.z = t179.z;
    r10i.w = bitcast<i32>(t179.w);
    // 297: dp2 r5.w, r8.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t180 = dot(vec2<f32>(r8.z, bitcast<f32>(r8i.w)), vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t180);
    // 298: sincos r5.w, null, r5.w
    let sc298_sin = sin(bitcast<f32>(r5i.w));
    let t181 = sc298_sin;
    r5i.w = bitcast<i32>(t181);
    // 299: mul r5.w, r5.w, l(4.37585469e+04)
    let t182 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t182);
    // 300: frc r5.w, r5.w
    let t183 = fract(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t183);
    // 301: dp2 r6.x, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.x = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    // 302: sincos r6.x, null, r6.x
    let sc302_sin = sin(r6.x);
    r6.x = sc302_sin;
    // 303: mul r6.x, r6.x, l(4.37585469e+04)
    r6.x = r6.x * 43758.547;
    // 304: dp2 r6.y, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.y = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 305: sincos r6.y, null, r6.y
    let sc305_sin = sin(r6.y);
    r6.y = sc305_sin;
    // 306: mul r6.y, r6.y, l(4.37585469e+04)
    r6.y = r6.y * 43758.547;
    // 307: frc r6.xy, r6.xyxx
    let t184 = fract(r6.xy);
    r6.x = t184.x;
    r6.y = t184.y;
    // 308: dp2 r8.x, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t185 = dot(vec2<f32>(r10.z, bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    r8i.x = bitcast<i32>(t185);
    // 309: sincos r8.x, null, r8.x
    let sc309_sin = sin(bitcast<f32>(r8i.x));
    let t186 = sc309_sin;
    r8i.x = bitcast<i32>(t186);
    // 310: mul r8.x, r8.x, l(4.37585469e+04)
    let t187 = bitcast<f32>(r8i.x) * 43758.547;
    r8i.x = bitcast<i32>(t187);
    // 311: frc r8.x, r8.x
    let t188 = fract(bitcast<f32>(r8i.x));
    r8i.x = bitcast<i32>(t188);
    // 312: mul r6.x, r6.x, r11.z
    r6.x = r6.x * r11.z;
    // 313: mad r5.w, r6.z, r5.w, r6.x
    let t189 = r6.z * bitcast<f32>(r5i.w) + r6.x;
    r5i.w = bitcast<i32>(t189);
    // 314: mul r6.x, r8.x, r11.z
    r6.x = bitcast<f32>(r8i.x) * r11.z;
    // 315: mad r6.x, r6.z, r6.y, r6.x
    r6.x = r6.z * r6.y + r6.x;
    // 316: mul r6.x, r6.x, r11.w
    r6.x = r6.x * bitcast<f32>(r11i.w);
    // 317: mad r5.w, r6.w, r5.w, r6.x
    let t190 = r6.w * bitcast<f32>(r5i.w) + r6.x;
    r5i.w = bitcast<i32>(t190);
    // 318: mul r5.w, r5.w, l(2.50000000e-01)
    let t191 = bitcast<f32>(r5i.w) * 0.25;
    r5i.w = bitcast<i32>(t191);
    // 319: mad r5.z, r5.z, l(1.25000000e-01), r5.w
    r5.z = r5.z * 0.125 + bitcast<f32>(r5i.w);
    // 320: mul r6.xy, v5.xyxx, l(3.20000000e+01, 3.20000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t192 = v5.xy * vec2<f32>(32.0, 32.0);
    r6.x = t192.x;
    r6.y = t192.y;
    // 321: round_ni r6.zw, r6.xxxy
    let t193 = floor(r6.xy);
    r6.z = t193.x;
    r6.w = t193.y;
    // 322: frc r6.xy, r6.xyxx
    let t194 = fract(r6.xy);
    r6.x = t194.x;
    r6.y = t194.y;
    // 323: mul r8.xy, r6.xyxx, r6.xyxx
    let t195 = r6.xy * r6.xy;
    r8i.x = bitcast<i32>(t195.x);
    r8i.y = bitcast<i32>(t195.y);
    // 324: mad r6.xy, -r6.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t196 = (-r6.xy) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r6.x = t196.x;
    r6.y = t196.y;
    // 325: mul r8.zw, r6.xxxy, r8.xxxy
    let t197 = r6.xy * vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y));
    r8.z = t197.x;
    r8i.w = bitcast<i32>(t197.y);
    // 326: add r10.xyzw, r6.zwzw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t198 = r6.zwzw + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r10.x = t198.x;
    r10.y = t198.y;
    r10.z = t198.z;
    r10i.w = bitcast<i32>(t198.w);
    // 327: add r11.xy, r6.zwzz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t199 = r6.zw + vec2<f32>(1.0, 1.0);
    r11.x = t199.x;
    r11.y = t199.y;
    // 328: dp2 r5.w, r6.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t200 = dot(r6.zw, vec2<f32>(12.9898, 78.233));
    r5i.w = bitcast<i32>(t200);
    // 329: sincos r5.w, null, r5.w
    let sc329_sin = sin(bitcast<f32>(r5i.w));
    let t201 = sc329_sin;
    r5i.w = bitcast<i32>(t201);
    // 330: mul r5.w, r5.w, l(4.37585469e+04)
    let t202 = bitcast<f32>(r5i.w) * 43758.547;
    r5i.w = bitcast<i32>(t202);
    // 331: frc r5.w, r5.w
    let t203 = fract(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t203);
    // 332: dp2 r6.z, r10.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.z = dot(r10.xy, vec2<f32>(12.9898, 78.233));
    // 333: sincos r6.z, null, r6.z
    let sc333_sin = sin(r6.z);
    r6.z = sc333_sin;
    // 334: mul r6.z, r6.z, l(4.37585469e+04)
    r6.z = r6.z * 43758.547;
    // 335: dp2 r6.w, r10.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(vec2<f32>(r10.z, bitcast<f32>(r10i.w)), vec2<f32>(12.9898, 78.233));
    // 336: sincos r6.w, null, r6.w
    let sc336_sin = sin(r6.w);
    r6.w = sc336_sin;
    // 337: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 338: frc r6.zw, r6.zzzw
    let t204 = fract(r6.zw);
    r6.z = t204.x;
    r6.w = t204.y;
    // 339: dp2 r9.w, r11.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r9.w = dot(r11.xy, vec2<f32>(12.9898, 78.233));
    // 340: sincos r9.w, null, r9.w
    let sc340_sin = sin(r9.w);
    r9.w = sc340_sin;
    // 341: mul r9.w, r9.w, l(4.37585469e+04)
    r9.w = r9.w * 43758.547;
    // 342: frc r9.w, r9.w
    r9.w = fract(r9.w);
    // 343: mad r6.xy, -r8.xyxx, r6.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t205 = (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y))) * r6.xy + vec2<f32>(1.0, 1.0);
    r6.x = t205.x;
    r6.y = t205.y;
    // 344: mul r6.z, r6.z, r8.z
    r6.z = r6.z * r8.z;
    // 345: mad r5.w, r6.x, r5.w, r6.z
    let t206 = r6.x * bitcast<f32>(r5i.w) + r6.z;
    r5i.w = bitcast<i32>(t206);
    // 346: mul r6.z, r8.z, r9.w
    r6.z = r8.z * r9.w;
    // 347: mad r6.x, r6.x, r6.w, r6.z
    r6.x = r6.x * r6.w + r6.z;
    // 348: mul r6.x, r6.x, r8.w
    r6.x = r6.x * bitcast<f32>(r8i.w);
    // 349: mad r5.w, r6.y, r5.w, r6.x
    let t207 = r6.y * bitcast<f32>(r5i.w) + r6.x;
    r5i.w = bitcast<i32>(t207);
    // 350: mad r5.z, r5.w, l(5.00000000e-01), r5.z
    r5.z = bitcast<f32>(r5i.w) * 0.5 + r5.z;
    // 351: min r4.z, r4.z, l(1.00000000e+00)
    let t208 = min(bitcast<f32>(r4i.z), 1.0);
    r4i.z = bitcast<i32>(t208);
    // 352: mul r5.z, r5.z, l(7.50000000e-01)
    r5.z = r5.z * 0.75;
    // 353: max r4.z, r4.z, r5.z
    let t209 = max(bitcast<f32>(r4i.z), r5.z);
    r4i.z = bitcast<i32>(t209);
    // 354: add r6.xyz, -r12.xyzx, r13.xyzx
    let t210 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r6.x = t210.x;
    r6.y = t210.y;
    r6.z = t210.z;
    // 355: mad r6.xyz, r4.z, r6.xyzx, r12.xyzx
    let t211 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r6.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r6.x = t211.x;
    r6.y = t211.y;
    r6.z = t211.z;
    // 356: mul_sat r3.w, r3.w, l(2.40000000e+01)
    r3.w = saturate(r3.w * 24.0);
    // 357: add r3.w, -r3.w, l(1.00000000e+00)
    r3.w = (-r3.w) + 1.0;
    // 358: add_sat r6.xyz, r3.w, r6.xyzx
    let t212 = saturate(r3.www + r6.xyz);
    r6.x = t212.x;
    r6.y = t212.y;
    r6.z = t212.z;
    // 359: add r6.xyz, -r12.xyzx, r6.xyzx
    let t213 = (-vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z)) + r6.xyz;
    r6.x = t213.x;
    r6.y = t213.y;
    r6.z = t213.z;
    // 360: mad r6.xyz, r2.w, r6.xyzx, r12.xyzx
    let t214 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r6.xyz + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r6.x = t214.x;
    r6.y = t214.y;
    r6.z = t214.z;
    // 361: dp3 r3.w, r1.xyzx, r7.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r7.xyz);
    // 362: mul r4.z, cb4[19].x, l(3.00000012e-01)
    let t215 = m.ext[19].x * 0.3;
    r4i.z = bitcast<i32>(t215);
    // 363: max r4.z, r4.z, cb4[21].w
    let t216 = max(bitcast<f32>(r4i.z), m.ext[21].w);
    r4i.z = bitcast<i32>(t216);
    // 364: mad_sat r5.z, r3.w, l(-3.49999994e-01), l(9.49999988e-01)
    r5.z = saturate(r3.w * -0.35 + 0.95);
    // 365: mad r8.xyz, r6.xyzx, r5.z, -r6.xyzx
    let t217 = r6.xyz * r5.zzz + (-r6.xyz);
    r8i.x = bitcast<i32>(t217.x);
    r8i.y = bitcast<i32>(t217.y);
    r8.z = t217.z;
    // 366: mad r6.xyz, r4.z, r8.xyzx, r6.xyzx
    let t218 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + r6.xyz;
    r6.x = t218.x;
    r6.y = t218.y;
    r6.z = t218.z;
    // 367: mad_sat r6.xyz, cb4[21].w, r9.xyzx, r6.xyzx
    let t219 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + r6.xyz);
    r6.x = t219.x;
    r6.y = t219.y;
    r6.z = t219.z;
    // 368: ge r4.z, r6.y, r6.z
    r4i.z = select(i32(0i), i32(-1i), r6.y >= r6.z);
    // 369: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 370: mov r8.xy, r6.zyzz
    let t220 = vec2<i32>(bitcast<i32>(r6.z), bitcast<i32>(r6.y));
    r8i.x = t220.x;
    r8i.y = t220.y;
    // 371: mov r8.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t221 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r8.z = bitcast<f32>(t221.x);
    r8i.w = t221.y;
    // 372: add r9.xy, r6.yzyy, -r8.xyxx
    let t222 = r6.yz + (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r9i.x = bitcast<i32>(t222.x);
    r9i.y = bitcast<i32>(t222.y);
    // 373: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t223 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r9i.z = t223.x;
    r9.w = bitcast<f32>(t223.y);
    // 374: mad r8.xyzw, r4.z, r9.xyzw, r8.xyzw
    let t224 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t224.x);
    r8i.y = bitcast<i32>(t224.y);
    r8.z = t224.z;
    r8i.w = bitcast<i32>(t224.w);
    // 375: ge r4.z, r6.x, r8.x
    r4i.z = select(i32(0i), i32(-1i), r6.x >= bitcast<f32>(r8i.x));
    // 376: and r4.z, r4.z, l(1065353216)
    r4i.z = r4i.z & 1065353216i;
    // 377: mov r9.xyz, r8.xywx
    let t225 = r8i.xyw;
    r9i.x = t225.x;
    r9i.y = t225.y;
    r9i.z = t225.z;
    // 378: mov r9.w, r6.x
    r9.w = r6.x;
    // 379: mov r8.xyw, r9.wywx
    let t226 = vec3<i32>(bitcast<i32>(r9.w), r9i.y, r9i.x);
    r8i.x = t226.x;
    r8i.y = t226.y;
    r8i.w = t226.z;
    // 380: add r8.xyzw, -r9.xyzw, r8.xyzw
    let t227 = (-vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t227.x);
    r8i.y = bitcast<i32>(t227.y);
    r8.z = t227.z;
    r8i.w = bitcast<i32>(t227.w);
    // 381: mad r8.xyzw, r4.z, r8.xyzw, r9.xyzw
    let t228 = vec4<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z, bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), r9.w);
    r8i.x = bitcast<i32>(t228.x);
    r8i.y = bitcast<i32>(t228.y);
    r8.z = t228.z;
    r8i.w = bitcast<i32>(t228.w);
    // 382: min r4.z, r8.y, r8.w
    let t229 = min(bitcast<f32>(r8i.y), bitcast<f32>(r8i.w));
    r4i.z = bitcast<i32>(t229);
    // 383: add r4.z, -r4.z, r8.x
    let t230 = (-bitcast<f32>(r4i.z)) + bitcast<f32>(r8i.x);
    r4i.z = bitcast<i32>(t230);
    // 384: add r5.z, -r8.y, r8.w
    r5.z = (-bitcast<f32>(r8i.y)) + bitcast<f32>(r8i.w);
    // 385: mad r5.w, r4.z, l(6.00000000e+00), l(1.00000001e-10)
    let t231 = bitcast<f32>(r4i.z) * 6.0 + 1.0e-10;
    r5i.w = bitcast<i32>(t231);
    // 386: div r5.z, r5.z, r5.w
    r5.z = r5.z / bitcast<f32>(r5i.w);
    // 387: add r5.z, r5.z, r8.z
    r5.z = r5.z + r8.z;
    // 388: add r5.w, r8.x, l(1.00000001e-10)
    let t232 = bitcast<f32>(r8i.x) + 1.0e-10;
    r5i.w = bitcast<i32>(t232);
    // 389: div r4.z, r4.z, r5.w
    let t233 = bitcast<f32>(r4i.z) / bitcast<f32>(r5i.w);
    r4i.z = bitcast<i32>(t233);
    // 390: mul r5.w, r8.x, l(5.00000000e+01)
    let t234 = bitcast<f32>(r8i.x) * 50.0;
    r5i.w = bitcast<i32>(t234);
    // 391: min r5.w, r5.w, l(1.00000000e+00)
    let t235 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t235);
    // 392: mad r6.w, r4.z, l(5.00000000e-01), l(5.00000000e-01)
    r6.w = bitcast<f32>(r4i.z) * 0.5 + 0.5;
    // 393: mul r5.w, r5.w, r6.w
    let t236 = bitcast<f32>(r5i.w) * r6.w;
    r5i.w = bitcast<i32>(t236);
    // 394: mad r6.w, r8.x, l(-4.00000006e-01), l(1.20000005e+00)
    r6.w = bitcast<f32>(r8i.x) * -0.4 + 1.2;
    // 395: mul_sat r5.w, r5.w, r6.w
    let t237 = saturate(bitcast<f32>(r5i.w) * r6.w);
    r5i.w = bitcast<i32>(t237);
    // 396: add r8.xyz, |r5.z|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t238 = abs(r5.zzz) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r8i.x = bitcast<i32>(t238.x);
    r8i.y = bitcast<i32>(t238.y);
    r8.z = t238.z;
    // 397: frc r8.xyz, r8.xyzx
    let t239 = fract(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z));
    r8i.x = bitcast<i32>(t239.x);
    r8i.y = bitcast<i32>(t239.y);
    r8.z = t239.z;
    // 398: mad r8.xyz, r8.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t240 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r8i.x = bitcast<i32>(t240.x);
    r8i.y = bitcast<i32>(t240.y);
    r8.z = t240.z;
    // 399: add_sat r8.xyz, |r8.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t241 = saturate(abs(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(-1.0, -1.0, -1.0));
    r8i.x = bitcast<i32>(t241.x);
    r8i.y = bitcast<i32>(t241.y);
    r8.z = t241.z;
    // 400: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t242 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t242.x);
    r8i.y = bitcast<i32>(t242.y);
    r8.z = t242.z;
    // 401: mad r8.xyz, r5.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t243 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t243.x);
    r8i.y = bitcast<i32>(t243.y);
    r8.z = t243.z;
    // 402: add_sat r4.z, r4.z, r4.z
    let t244 = saturate(bitcast<f32>(r4i.z) + bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t244);
    // 403: mad r8.xyz, r8.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t245 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r8i.x = bitcast<i32>(t245.x);
    r8i.y = bitcast<i32>(t245.y);
    r8.z = t245.z;
    // 404: mad r8.xyz, r4.z, r8.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t246 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r8i.x = bitcast<i32>(t246.x);
    r8i.y = bitcast<i32>(t246.y);
    r8.z = t246.z;
    // 405: dp3 r4.z, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t247 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(0.299, 0.587, 0.114));
    r4i.z = bitcast<i32>(t247);
    // 406: add r9.xyz, -r8.xyzx, r4.z
    let t248 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z));
    r9i.x = bitcast<i32>(t248.x);
    r9i.y = bitcast<i32>(t248.y);
    r9i.z = bitcast<i32>(t248.z);
    // 407: mad r9.xyz, r9.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t249 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r9i.x = bitcast<i32>(t249.x);
    r9i.y = bitcast<i32>(t249.y);
    r9i.z = bitcast<i32>(t249.z);
    // 408: add r10.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t250 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r10.x = t250.x;
    r10.y = t250.y;
    r10.z = t250.z;
    // 409: dp3 r4.z, r10.xyzx, r10.xyzx
    let t251 = dot(r10.xyz, r10.xyz);
    r4i.z = bitcast<i32>(t251);
    // 410: rsq r4.z, r4.z
    let t252 = inverseSqrt(bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t252);
    // 411: mul r10.xyz, r4.z, r10.xyzx
    let t253 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * r10.xyz;
    r10.x = t253.x;
    r10.y = t253.y;
    r10.z = t253.z;
    // 412: dp3 r4.z, r10.xyzx, r7.xyzx
    let t254 = dot(r10.xyz, r7.xyz);
    r4i.z = bitcast<i32>(t254);
    // 413: add r4.z, r4.z, l(1.00000000e+00)
    let t255 = bitcast<f32>(r4i.z) + 1.0;
    r4i.z = bitcast<i32>(t255);
    // 414: mad_sat r10.y, r4.z, l(-5.00000000e-01), l(1.00000000e+00)
    r10.y = saturate(bitcast<f32>(r4i.z) * -0.5 + 1.0);
    // 415: mul r4.z, r10.y, l(5.00000000e-01)
    let t256 = r10.y * 0.5;
    r4i.z = bitcast<i32>(t256);
    // 416: add r9.xyz, r9.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t257 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r9i.x = bitcast<i32>(t257.x);
    r9i.y = bitcast<i32>(t257.y);
    r9i.z = bitcast<i32>(t257.z);
    // 417: mad r9.xyz, r4.z, r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t258 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r9i.x = bitcast<i32>(t258.x);
    r9i.y = bitcast<i32>(t258.y);
    r9i.z = bitcast<i32>(t258.z);
    // 418: mul r9.xyz, r6.xyzx, r9.xyzx
    let t259 = r6.xyz * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t259.x);
    r9i.y = bitcast<i32>(t259.y);
    r9i.z = bitcast<i32>(t259.z);
    // 419: mad r11.xyz, r9.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t260 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r11.x = t260.x;
    r11.y = t260.y;
    r11.z = t260.z;
    // 420: add r4.z, r11.y, r11.x
    let t261 = r11.y + r11.x;
    r4i.z = bitcast<i32>(t261);
    // 421: add r4.z, r11.z, r4.z
    let t262 = r11.z + bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t262);
    // 422: mad r12.xyz, r4.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t263 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r12i.x = bitcast<i32>(t263.x);
    r12i.y = bitcast<i32>(t263.y);
    r12.z = t263.z;
    // 423: mad r4.z, r12.x, l(7.50000000e-01), l(1.00000000e+00)
    let t264 = bitcast<f32>(r12i.x) * 0.75 + 1.0;
    r4i.z = bitcast<i32>(t264);
    // 424: mul r13.xyz, r1.w, v7.xyzx
    let t265 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * v7.xyz;
    r13i.x = bitcast<i32>(t265.x);
    r13i.y = bitcast<i32>(t265.y);
    r13.z = t265.z;
    // 425: dp3 r5.z, r13.xyzx, r13.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    // 426: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 427: mul r13.xzw, r5.z, r13.xxyz
    let t266 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t266.x);
    r13.z = t266.y;
    r13i.w = bitcast<i32>(t266.z);
    // 428: dp3 r5.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t267 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.w = bitcast<i32>(t267);
    // 429: mul_sat r5.w, r5.w, l(1.00000000e+01)
    let t268 = saturate(bitcast<f32>(r5i.w) * 10.0);
    r5i.w = bitcast<i32>(t268);
    // 430: mad r6.w, r5.w, l(-2.00000000e+00), l(3.00000000e+00)
    r6.w = bitcast<f32>(r5i.w) * -2.0 + 3.0;
    // 431: mul r5.w, r5.w, r5.w
    let t269 = bitcast<f32>(r5i.w) * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t269);
    // 432: mul r5.w, r5.w, r6.w
    let t270 = bitcast<f32>(r5i.w) * r6.w;
    r5i.w = bitcast<i32>(t270);
    // 433: min r5.w, r5.w, l(1.00000000e+00)
    let t271 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t271);
    // 434: mad r14.xyz, cb0[6].xyzx, r0.w, -r1.xyzx
    let t272 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r14i.x = bitcast<i32>(t272.x);
    r14i.y = bitcast<i32>(t272.y);
    r14i.z = bitcast<i32>(t272.z);
    // 435: mad r14.xyz, r5.w, r14.xyzx, r1.xyzx
    let t273 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r14i.x = bitcast<i32>(t273.x);
    r14i.y = bitcast<i32>(t273.y);
    r14i.z = bitcast<i32>(t273.z);
    // 436: dp3 r0.w, r14.xyzx, r7.xyzx
    let t274 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), r7.xyz);
    r0i.w = bitcast<i32>(t274);
    // 437: mov_sat r5.w, r0.w
    let t275 = saturate(bitcast<f32>(r0i.w));
    r5i.w = bitcast<i32>(t275);
    // 438: max r6.w, cb4[23].z, l(1.00000005e-03)
    r6.w = max(m.ext[23].z, 0.001);
    // 439: min r6.w, r6.w, l(1.00000000e+00)
    r6.w = min(r6.w, 1.0);
    // 440: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 441: mul r8.w, r6.w, r4.y
    let t276 = r6.w * r4.y;
    r8i.w = bitcast<i32>(t276);
    // 442: mul r9.w, r8.w, cb4[10].z
    r9.w = bitcast<f32>(r8i.w) * m.ext[10].z;
    // 443: mov_sat r9.w, r9.w
    r9.w = saturate(r9.w);
    // 444: add r9.w, -r9.w, l(1.00000000e+00)
    r9.w = (-r9.w) + 1.0;
    // 445: mul r5.w, r5.w, r9.w
    let t277 = bitcast<f32>(r5i.w) * r9.w;
    r5i.w = bitcast<i32>(t277);
    // 446: mul r5.w, r5.w, l(9.52381015e-01)
    let t278 = bitcast<f32>(r5i.w) * 0.952381;
    r5i.w = bitcast<i32>(t278);
    // 447: sample_c_lz_indexable(texture2d) r10.z, v4.xyxx, t14.x, s0, v4.z
    r10.z = ac_shadow;
    // 448: add r10.w, -cb3[27].x, l(1.00000000e+00)
    let t279 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r10i.w = bitcast<i32>(t279);
    // 449: mad r10.z, r10.z, cb3[27].x, r10.w
    r10.z = r10.z * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r10i.w);
    // 450: ge r10.w, l(0.00000000e+00), v4.z
    r10i.w = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 451: ge r11.w, v4.z, l(1.00000000e+00)
    r11i.w = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 452: or r10.w, r10.w, r11.w
    r10i.w = r10i.w | r11i.w;
    // 453: movc r10.z, r10.w, l(1.00000000e+00), r10.z
    r10.z = select(r10.z, 1.0, (r10i.w != i32(0i)));
    // 454: mul r10.z, r10.z, cb2[11].z
    r10.z = r10.z * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 455: sample_indexable(texture2d) r5.w, r5.w, t11.xzwy, s12
    let t280 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), 0.0).y;
    r5i.w = bitcast<i32>(t280);
    // 456: div r0.xy, r0.xyxx, v1.w
    let t281 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t281.x);
    r0i.y = bitcast<i32>(t281.y);
    // 457: min r10.w, cb0[11].x, cb2[11].y
    let t282 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r10i.w = bitcast<i32>(t282);
    // 458: ftoi r10.w, r10.w
    r10i.w = i32(bitcast<f32>(r10i.w));
    // 459: add r14.xyz, v2.xyzx, -cb0[20].xyzx
    let t283 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r14i.x = bitcast<i32>(t283.x);
    r14i.y = bitcast<i32>(t283.y);
    r14i.z = bitcast<i32>(t283.z);
    // 460: dp3 r11.w, r14.xyzx, r14.xyzx
    let t284 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r11i.w = bitcast<i32>(t284);
    // 461: mad_sat r11.w, r11.w, cb3[31].x, cb3[31].y
    let t285 = saturate(bitcast<f32>(r11i.w) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r11i.w = bitcast<i32>(t285);
    // 462: mov r14.xyz, l(0, 0, 0, 0)
    let t286 = vec3<i32>(0i, 0i, 0i);
    r14i.x = t286.x;
    r14i.y = t286.y;
    r14i.z = t286.z;
    // 463: mov r12.x, l(0)
    r12i.x = 0i;
    // 464: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 465: uge r14.w, r12.x, r10.w
        r14i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.x) >= bitcast<u32>(r10i.w));
        // 466: breakp_nz r14.w
        if (r14i.w != 0i) { break; }
        // 467: ushr r14.w, r12.x, l(2)
        r14i.w = bitcast<i32>(bitcast<u32>(r12i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 468: and r15.x, r12.x, l(3)
        r15i.x = r12i.x & 3i;
        // 469: dp4 r14.w, cb2[r14.w + 12].xyzw, icb[r15.x + 0].xyzw
        let t287 = dot(ac_per_draw(r14i.w + 12).xyzw, ac_cloth_mix_icb[r15i.x + 0].xyzw);
        r14i.w = bitcast<i32>(t287);
        // 470: ftoi r14.w, r14.w
        r14i.w = i32(bitcast<f32>(r14i.w));
        // 471: mad r15.xyz, -v2.xyzx, cb1[r14.w + 0].w, cb1[r14.w + 0].xyzx
        let t288 = (-v2.xyz) * ac_add_light(i, r14i.w, 0).www + ac_add_light(i, r14i.w, 0).xyz;
        r15i.x = bitcast<i32>(t288.x);
        r15i.y = bitcast<i32>(t288.y);
        r15i.z = bitcast<i32>(t288.z);
        // 472: dp3 r15.w, r15.xyzx, r15.xyzx
        let t289 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r15i.w = bitcast<i32>(t289);
        // 473: max r15.w, r15.w, l(6.10351563e-05)
        let t290 = max(bitcast<f32>(r15i.w), 6.1035156e-5);
        r15i.w = bitcast<i32>(t290);
        // 474: rsq r16.x, r15.w
        let t291 = inverseSqrt(bitcast<f32>(r15i.w));
        r16i.x = bitcast<i32>(t291);
        // 475: mul r15.xyz, r15.xyzx, r16.x
        let t292 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x));
        r15i.x = bitcast<i32>(t292.x);
        r15i.y = bitcast<i32>(t292.y);
        r15i.z = bitcast<i32>(t292.z);
        // 476: rcp r16.x, r15.w
        let t293 = 1.0 / bitcast<f32>(r15i.w);
        r16i.x = bitcast<i32>(t293);
        // 477: mul r15.w, r15.w, cb1[r14.w + 512].x
        let t294 = bitcast<f32>(r15i.w) * ac_add_light(i, r14i.w, 512).x;
        r15i.w = bitcast<i32>(t294);
        // 478: mad r15.w, -r15.w, r15.w, l(1.00000000e+00)
        let t295 = (-bitcast<f32>(r15i.w)) * bitcast<f32>(r15i.w) + 1.0;
        r15i.w = bitcast<i32>(t295);
        // 479: max r15.w, r15.w, l(0.00000000e+00)
        let t296 = max(bitcast<f32>(r15i.w), 0.0);
        r15i.w = bitcast<i32>(t296);
        // 480: mul r15.w, r15.w, r15.w
        let t297 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t297);
        // 481: mul r15.w, r15.w, r16.x
        let t298 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t298);
        // 482: dp3 r16.x, cb1[r14.w + 768].xyzx, r15.xyzx
        let t299 = dot(ac_add_light(i, r14i.w, 768).xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
        r16i.x = bitcast<i32>(t299);
        // 483: mad_sat r16.x, r16.x, cb1[r14.w + 512].z, cb1[r14.w + 512].w
        let t300 = saturate(bitcast<f32>(r16i.x) * ac_add_light(i, r14i.w, 512).z + ac_add_light(i, r14i.w, 512).w);
        r16i.x = bitcast<i32>(t300);
        // 484: mul r16.x, r16.x, r16.x
        let t301 = bitcast<f32>(r16i.x) * bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t301);
        // 485: mul r15.w, r15.w, r16.x
        let t302 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t302);
        // 486: ftoi r16.x, cb3[r14.w + 33].w
        r16i.x = i32(ac_add_shadow(r14i.w, 33).w);
        // 487: ige r16.y, r16.x, l(0)
        r16i.y = select(i32(0i), i32(-1i), r16i.x >= 0i);
        // 488: if_nz r16.y
        if (r16i.y != 0i) {
            // 489: ne r16.y, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.w + 33].z
            r16i.y = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r14i.w, 33).z);
            // 490: if_nz r16.y
            if (r16i.y != 0i) {
                // 491: ge r16.yzw, |r15.zzzy|, |r15.xxyx|
                let t303 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.z), bitcast<f32>(r15i.y))) >= abs(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))));
                r16i.y = t303.x;
                r16i.z = t303.y;
                r16i.w = t303.z;
                // 492: and r16.y, r16.z, r16.y
                r16i.y = r16i.z & r16i.y;
                // 493: lt r17.xyz, -r15.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t304 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t304.x;
                r17i.y = t304.y;
                r17i.z = t304.z;
                // 494: movc r17.xy, r17.xyxx, l(5.00000000e+00, 3.00000000e+00, 0, 0), l(4.00000000e+00, 2.00000000e+00, 0, 0)
                let t305 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r17i.x = t305.x;
                r17i.y = t305.y;
                // 495: and r16.z, r17.z, l(1065353216)
                r16i.z = r17i.z & 1065353216i;
                // 496: movc r16.z, r16.w, r17.y, r16.z
                r16i.z = select(r16i.z, r17i.y, (r16i.w != i32(0i)));
                // 497: movc r16.y, r16.y, r17.x, r16.z
                r16i.y = select(r16i.z, r17i.x, (r16i.y != i32(0i)));
                // 498: round_z r16.z, cb3[r14.w + 33].w
                let t306 = trunc(ac_add_shadow(r14i.w, 33).w);
                r16i.z = bitcast<i32>(t306);
                // 499: add r16.y, r16.y, r16.z
                let t307 = bitcast<f32>(r16i.y) + bitcast<f32>(r16i.z);
                r16i.y = bitcast<i32>(t307);
                // 500: ftoi r16.x, r16.y
                r16i.x = i32(bitcast<f32>(r16i.y));
                // 501: endif
            }
            // 502: ishl r16.x, r16.x, l(2)
            r16i.x = r16i.x << (bitcast<u32>(2i) & u32(31u));
            // 503: mul r17.xyzw, v2.y, cb3[r16.x + 290].xyzw
            let t308 = v2.yyyy * ac_add_shadow(r16i.x, 290).xyzw;
            r17i.x = bitcast<i32>(t308.x);
            r17i.y = bitcast<i32>(t308.y);
            r17i.z = bitcast<i32>(t308.z);
            r17.w = t308.w;
            // 504: mad r17.xyzw, cb3[r16.x + 289].xyzw, v2.x, r17.xyzw
            let t309 = ac_add_shadow(r16i.x, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t309.x);
            r17i.y = bitcast<i32>(t309.y);
            r17i.z = bitcast<i32>(t309.z);
            r17.w = t309.w;
            // 505: mad r17.xyzw, cb3[r16.x + 291].xyzw, v2.z, r17.xyzw
            let t310 = ac_add_shadow(r16i.x, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t310.x);
            r17i.y = bitcast<i32>(t310.y);
            r17i.z = bitcast<i32>(t310.z);
            r17.w = t310.w;
            // 506: add r16.xyzw, r17.xyzw, cb3[r16.x + 292].xyzw
            let t311 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + ac_add_shadow(r16i.x, 292).xyzw;
            r16i.x = bitcast<i32>(t311.x);
            r16i.y = bitcast<i32>(t311.y);
            r16i.z = bitcast<i32>(t311.z);
            r16i.w = bitcast<i32>(t311.w);
            // 507: div r16.xyz, r16.xyzx, r16.w
            let t312 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) / vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
            r16i.x = bitcast<i32>(t312.x);
            r16i.y = bitcast<i32>(t312.y);
            r16i.z = bitcast<i32>(t312.z);
            // 508: sample_c_lz_indexable(texture2d) r16.x, r16.xyxx, t15.x, s0, r16.z
            let t313 = 1.0;
            r16i.x = bitcast<i32>(t313);
            // 509: add r16.y, l(1.00000000e+00), -cb3[r14.w + 33].x
            let t314 = 1.0 + (-ac_add_shadow(r14i.w, 33).x);
            r16i.y = bitcast<i32>(t314);
            // 510: mad r16.x, r16.x, cb3[r14.w + 33].x, r16.y
            let t315 = bitcast<f32>(r16i.x) * ac_add_shadow(r14i.w, 33).x + bitcast<f32>(r16i.y);
            r16i.x = bitcast<i32>(t315);
            // 511: ge r16.y, l(0.00000000e+00), r16.z
            r16i.y = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r16i.z));
            // 512: ge r16.z, r16.z, l(1.00000000e+00)
            r16i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.z) >= 1.0);
            // 513: or r16.y, r16.z, r16.y
            r16i.y = r16i.z | r16i.y;
            // 514: movc r16.x, r16.y, l(1.00000000e+00), r16.x
            r16i.x = select(r16i.x, bitcast<i32>(1.0), (r16i.y != i32(0i)));
            // 515: else
        } else {
            // 516: mov r16.x, l(1.00000000e+00)
            r16i.x = bitcast<i32>(1.0);
            // 517: endif
        }
        // 518: add r16.y, -r16.x, l(1.00000000e+00)
        let t316 = (-bitcast<f32>(r16i.x)) + 1.0;
        r16i.y = bitcast<i32>(t316);
        // 519: mad r16.x, r11.w, r16.y, r16.x
        let t317 = bitcast<f32>(r11i.w) * bitcast<f32>(r16i.y) + bitcast<f32>(r16i.x);
        r16i.x = bitcast<i32>(t317);
        // 520: and r16.y, cb2[10].x, cb1[r14.w + 1280].x
        r16i.y = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r14i.w, 1280).x);
        // 521: mul r15.w, r15.w, r16.x
        let t318 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.x);
        r15i.w = bitcast<i32>(t318);
        // 522: mul r16.xzw, r15.w, cb1[r14.w + 256].xxyz
        let t319 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * ac_add_light(i, r14i.w, 256).xyz;
        r16i.x = bitcast<i32>(t319.x);
        r16i.z = bitcast<i32>(t319.y);
        r16i.w = bitcast<i32>(t319.z);
        // 523: dp3_sat r14.w, r7.xyzx, r15.xyzx
        let t320 = saturate(dot(r7.xyz, vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))));
        r14i.w = bitcast<i32>(t320);
        // 524: mad r15.xyz, r16.xzwx, r14.w, r14.xyzx
        let t321 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
        r15i.x = bitcast<i32>(t321.x);
        r15i.y = bitcast<i32>(t321.y);
        r15i.z = bitcast<i32>(t321.z);
        // 525: movc r14.xyz, r16.y, r15.xyzx, r14.xyzx
        let t322 = select(r14i.xyz, r15i.xyz, (r16i.yyy != vec3<i32>(0i)));
        r14i.x = t322.x;
        r14i.y = t322.y;
        r14i.z = t322.z;
        // 526: iadd r12.x, r12.x, l(1)
        r12i.x = r12i.x + 1i;
        // 527: endloop
    }
    // 528: mov r15.xyz, l(0, 0, 0, 0)
    let t323 = vec3<i32>(0i, 0i, 0i);
    r15i.x = t323.x;
    r15i.y = t323.y;
    r15i.z = t323.z;
    // 529: mov r12.x, l(0)
    r12i.x = 0i;
    // 530: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 531: uge r14.w, r12.x, r10.w
        r14i.w = select(i32(0i), i32(-1i), bitcast<u32>(r12i.x) >= bitcast<u32>(r10i.w));
        // 532: breakp_nz r14.w
        if (r14i.w != 0i) { break; }
        // 533: ushr r14.w, r12.x, l(2)
        r14i.w = bitcast<i32>(bitcast<u32>(r12i.x) >> (bitcast<u32>(2i) & u32(31u)));
        // 534: and r15.w, r12.x, l(3)
        r15i.w = r12i.x & 3i;
        // 535: dp4 r14.w, cb2[r14.w + 12].xyzw, icb[r15.w + 0].xyzw
        let t324 = dot(ac_per_draw(r14i.w + 12).xyzw, ac_cloth_mix_icb[r15i.w + 0].xyzw);
        r14i.w = bitcast<i32>(t324);
        // 536: ftoi r14.w, r14.w
        r14i.w = i32(bitcast<f32>(r14i.w));
        // 537: mad r16.xyz, -v2.xyzx, cb1[r14.w + 0].w, cb1[r14.w + 0].xyzx
        let t325 = (-v2.xyz) * ac_add_light(i, r14i.w, 0).www + ac_add_light(i, r14i.w, 0).xyz;
        r16i.x = bitcast<i32>(t325.x);
        r16i.y = bitcast<i32>(t325.y);
        r16i.z = bitcast<i32>(t325.z);
        // 538: dp3 r15.w, r16.xyzx, r16.xyzx
        let t326 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r15i.w = bitcast<i32>(t326);
        // 539: max r15.w, r15.w, l(6.10351563e-05)
        let t327 = max(bitcast<f32>(r15i.w), 6.1035156e-5);
        r15i.w = bitcast<i32>(t327);
        // 540: rsq r16.w, r15.w
        let t328 = inverseSqrt(bitcast<f32>(r15i.w));
        r16i.w = bitcast<i32>(t328);
        // 541: mul r16.xyz, r16.w, r16.xyzx
        let t329 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
        r16i.x = bitcast<i32>(t329.x);
        r16i.y = bitcast<i32>(t329.y);
        r16i.z = bitcast<i32>(t329.z);
        // 542: rcp r16.w, r15.w
        let t330 = 1.0 / bitcast<f32>(r15i.w);
        r16i.w = bitcast<i32>(t330);
        // 543: mul r15.w, r15.w, cb1[r14.w + 512].x
        let t331 = bitcast<f32>(r15i.w) * ac_add_light(i, r14i.w, 512).x;
        r15i.w = bitcast<i32>(t331);
        // 544: mad r15.w, -r15.w, r15.w, l(1.00000000e+00)
        let t332 = (-bitcast<f32>(r15i.w)) * bitcast<f32>(r15i.w) + 1.0;
        r15i.w = bitcast<i32>(t332);
        // 545: max r15.w, r15.w, l(0.00000000e+00)
        let t333 = max(bitcast<f32>(r15i.w), 0.0);
        r15i.w = bitcast<i32>(t333);
        // 546: mul r15.w, r15.w, r15.w
        let t334 = bitcast<f32>(r15i.w) * bitcast<f32>(r15i.w);
        r15i.w = bitcast<i32>(t334);
        // 547: mul r15.w, r15.w, r16.w
        let t335 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t335);
        // 548: dp3 r16.w, cb1[r14.w + 768].xyzx, r16.xyzx
        let t336 = dot(ac_add_light(i, r14i.w, 768).xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
        r16i.w = bitcast<i32>(t336);
        // 549: mad_sat r16.w, r16.w, cb1[r14.w + 512].z, cb1[r14.w + 512].w
        let t337 = saturate(bitcast<f32>(r16i.w) * ac_add_light(i, r14i.w, 512).z + ac_add_light(i, r14i.w, 512).w);
        r16i.w = bitcast<i32>(t337);
        // 550: mul r16.w, r16.w, r16.w
        let t338 = bitcast<f32>(r16i.w) * bitcast<f32>(r16i.w);
        r16i.w = bitcast<i32>(t338);
        // 551: mul r15.w, r15.w, r16.w
        let t339 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t339);
        // 552: ftoi r16.w, cb3[r14.w + 33].w
        r16i.w = i32(ac_add_shadow(r14i.w, 33).w);
        // 553: ige r17.x, r16.w, l(0)
        r17i.x = select(i32(0i), i32(-1i), r16i.w >= 0i);
        // 554: if_nz r17.x
        if (r17i.x != 0i) {
            // 555: ne r17.x, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r14.w + 33].z
            r17i.x = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r14i.w, 33).z);
            // 556: if_nz r17.x
            if (r17i.x != 0i) {
                // 557: ge r17.xyz, |r16.zzyz|, |r16.xyxx|
                let t340 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.y))) >= abs(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))));
                r17i.x = t340.x;
                r17i.y = t340.y;
                r17i.z = t340.z;
                // 558: and r17.x, r17.y, r17.x
                r17i.x = r17i.y & r17i.x;
                // 559: lt r18.xyz, -r16.zyxz, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t341 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.y), bitcast<f32>(r16i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r18i.x = t341.x;
                r18i.y = t341.y;
                r18i.z = t341.z;
                // 560: movc r17.yw, r18.xxxy, l(0, 5.00000000e+00, 0, 3.00000000e+00), l(0, 4.00000000e+00, 0, 2.00000000e+00)
                let t342 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r18i.xy != vec2<i32>(0i)));
                r17i.y = t342.x;
                r17.w = bitcast<f32>(t342.y);
                // 561: and r18.x, r18.z, l(1065353216)
                r18i.x = r18i.z & 1065353216i;
                // 562: movc r17.z, r17.z, r17.w, r18.x
                r17i.z = select(r18i.x, bitcast<i32>(r17.w), (r17i.z != i32(0i)));
                // 563: movc r17.x, r17.x, r17.y, r17.z
                r17i.x = select(r17i.z, r17i.y, (r17i.x != i32(0i)));
                // 564: round_z r17.y, cb3[r14.w + 33].w
                let t343 = trunc(ac_add_shadow(r14i.w, 33).w);
                r17i.y = bitcast<i32>(t343);
                // 565: add r17.x, r17.x, r17.y
                let t344 = bitcast<f32>(r17i.x) + bitcast<f32>(r17i.y);
                r17i.x = bitcast<i32>(t344);
                // 566: ftoi r16.w, r17.x
                r16i.w = i32(bitcast<f32>(r17i.x));
                // 567: endif
            }
            // 568: ishl r16.w, r16.w, l(2)
            r16i.w = r16i.w << (bitcast<u32>(2i) & u32(31u));
            // 569: mul r17.xyzw, v2.y, cb3[r16.w + 290].xyzw
            let t345 = v2.yyyy * ac_add_shadow(r16i.w, 290).xyzw;
            r17i.x = bitcast<i32>(t345.x);
            r17i.y = bitcast<i32>(t345.y);
            r17i.z = bitcast<i32>(t345.z);
            r17.w = t345.w;
            // 570: mad r17.xyzw, cb3[r16.w + 289].xyzw, v2.x, r17.xyzw
            let t346 = ac_add_shadow(r16i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t346.x);
            r17i.y = bitcast<i32>(t346.y);
            r17i.z = bitcast<i32>(t346.z);
            r17.w = t346.w;
            // 571: mad r17.xyzw, cb3[r16.w + 291].xyzw, v2.z, r17.xyzw
            let t347 = ac_add_shadow(r16i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w);
            r17i.x = bitcast<i32>(t347.x);
            r17i.y = bitcast<i32>(t347.y);
            r17i.z = bitcast<i32>(t347.z);
            r17.w = t347.w;
            // 572: add r17.xyzw, r17.xyzw, cb3[r16.w + 292].xyzw
            let t348 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + ac_add_shadow(r16i.w, 292).xyzw;
            r17i.x = bitcast<i32>(t348.x);
            r17i.y = bitcast<i32>(t348.y);
            r17i.z = bitcast<i32>(t348.z);
            r17.w = t348.w;
            // 573: div r17.xyz, r17.xyzx, r17.w
            let t349 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / r17.www;
            r17i.x = bitcast<i32>(t349.x);
            r17i.y = bitcast<i32>(t349.y);
            r17i.z = bitcast<i32>(t349.z);
            // 574: sample_c_lz_indexable(texture2d) r16.w, r17.xyxx, t15.x, s0, r17.z
            let t350 = 1.0;
            r16i.w = bitcast<i32>(t350);
            // 575: add r17.x, l(1.00000000e+00), -cb3[r14.w + 33].x
            let t351 = 1.0 + (-ac_add_shadow(r14i.w, 33).x);
            r17i.x = bitcast<i32>(t351);
            // 576: mad r16.w, r16.w, cb3[r14.w + 33].x, r17.x
            let t352 = bitcast<f32>(r16i.w) * ac_add_shadow(r14i.w, 33).x + bitcast<f32>(r17i.x);
            r16i.w = bitcast<i32>(t352);
            // 577: ge r17.x, l(0.00000000e+00), r17.z
            r17i.x = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.z));
            // 578: ge r17.y, r17.z, l(1.00000000e+00)
            r17i.y = select(i32(0i), i32(-1i), bitcast<f32>(r17i.z) >= 1.0);
            // 579: or r17.x, r17.y, r17.x
            r17i.x = r17i.y | r17i.x;
            // 580: movc r16.w, r17.x, l(1.00000000e+00), r16.w
            r16i.w = select(r16i.w, bitcast<i32>(1.0), (r17i.x != i32(0i)));
            // 581: else
        } else {
            // 582: mov r16.w, l(1.00000000e+00)
            r16i.w = bitcast<i32>(1.0);
            // 583: endif
        }
        // 584: add r17.x, -r16.w, l(1.00000000e+00)
        let t353 = (-bitcast<f32>(r16i.w)) + 1.0;
        r17i.x = bitcast<i32>(t353);
        // 585: mad r16.w, r11.w, r17.x, r16.w
        let t354 = bitcast<f32>(r11i.w) * bitcast<f32>(r17i.x) + bitcast<f32>(r16i.w);
        r16i.w = bitcast<i32>(t354);
        // 586: and r17.x, cb2[10].x, cb1[r14.w + 1280].x
        r17i.x = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r14i.w, 1280).x);
        // 587: mul r15.w, r15.w, r16.w
        let t355 = bitcast<f32>(r15i.w) * bitcast<f32>(r16i.w);
        r15i.w = bitcast<i32>(t355);
        // 588: mul r17.yzw, r15.w, cb1[r14.w + 256].xxyz
        let t356 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * ac_add_light(i, r14i.w, 256).xyz;
        r17i.y = bitcast<i32>(t356.x);
        r17i.z = bitcast<i32>(t356.y);
        r17.w = t356.z;
        // 589: dp3 r14.w, r16.xyzx, r7.xyzx
        let t357 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), r7.xyz);
        r14i.w = bitcast<i32>(t357);
        // 590: mad r14.w, r14.w, l(5.00000000e-01), l(5.00000000e-01)
        let t358 = bitcast<f32>(r14i.w) * 0.5 + 0.5;
        r14i.w = bitcast<i32>(t358);
        // 591: mad r16.xyz, r14.w, r17.yzwy, r15.xyzx
        let t359 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), r17.w) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
        r16i.x = bitcast<i32>(t359.x);
        r16i.y = bitcast<i32>(t359.y);
        r16i.z = bitcast<i32>(t359.z);
        // 592: movc r15.xyz, r17.x, r16.xyzx, r15.xyzx
        let t360 = select(r15i.xyz, r16i.xyz, (r17i.xxx != vec3<i32>(0i)));
        r15i.x = t360.x;
        r15i.y = t360.y;
        r15i.z = t360.z;
        // 593: iadd r12.x, r12.x, l(1)
        r12i.x = r12i.x + 1i;
        // 594: endloop
    }
    // 595: add r15.xyz, -r14.xyzx, r15.xyzx
    let t361 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t361.x);
    r15i.y = bitcast<i32>(t361.y);
    r15i.z = bitcast<i32>(t361.z);
    // 596: mad r14.xyz, r15.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r14.xyzx
    let t362 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t362.x);
    r14i.y = bitcast<i32>(t362.y);
    r14i.z = bitcast<i32>(t362.z);
    // 597: log r15.xyz, r14.xyzx
    let t363 = log2(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r15i.x = bitcast<i32>(t363.x);
    r15i.y = bitcast<i32>(t363.y);
    r15i.z = bitcast<i32>(t363.z);
    // 598: mul r15.xyz, r15.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t364 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r15i.x = bitcast<i32>(t364.x);
    r15i.y = bitcast<i32>(t364.y);
    r15i.z = bitcast<i32>(t364.z);
    // 599: max r15.xyz, r15.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t365 = max(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r15i.x = bitcast<i32>(t365.x);
    r15i.y = bitcast<i32>(t365.y);
    r15i.z = bitcast<i32>(t365.z);
    // 600: min r15.xyz, r15.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t366 = min(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r15i.x = bitcast<i32>(t366.x);
    r15i.y = bitcast<i32>(t366.y);
    r15i.z = bitcast<i32>(t366.z);
    // 601: mov_sat r14.xyz, r14.xyzx
    let t367 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    r14i.x = bitcast<i32>(t367.x);
    r14i.y = bitcast<i32>(t367.y);
    r14i.z = bitcast<i32>(t367.z);
    // 602: add r14.xyz, r15.xyzx, r14.xyzx
    let t368 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t368.x);
    r14i.y = bitcast<i32>(t368.y);
    r14i.z = bitcast<i32>(t368.z);
    // 603: dp3 r10.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t369 = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r10i.w = bitcast<i32>(t369);
    // 604: add r11.w, -r5.w, l(1.00000000e+00)
    let t370 = (-bitcast<f32>(r5i.w)) + 1.0;
    r11i.w = bitcast<i32>(t370);
    // 605: mad_sat r11.w, r10.z, r11.w, r10.w
    let t371 = saturate(r10.z * bitcast<f32>(r11i.w) + bitcast<f32>(r10i.w));
    r11i.w = bitcast<i32>(t371);
    // 606: add r15.xy, r11.w, l(-6.99999988e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t372 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) + vec2<f32>(-0.7, -0.3);
    r15i.x = bitcast<i32>(t372.x);
    r15i.y = bitcast<i32>(t372.y);
    // 607: mul_sat r15.xy, r15.xyxx, l(-2.50000024e+00, 2.50000024e+00, 0.00000000e+00, 0.00000000e+00)
    let t373 = saturate(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.5000002, 2.5000002));
    r15i.x = bitcast<i32>(t373.x);
    r15i.y = bitcast<i32>(t373.y);
    // 608: mad r15.zw, r15.xxxy, l(0.00000000e+00, 0.00000000e+00, -2.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t374 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r15i.z = bitcast<i32>(t374.x);
    r15i.w = bitcast<i32>(t374.y);
    // 609: mul r15.xy, r15.xyxx, r15.xyxx
    let t375 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y));
    r15i.x = bitcast<i32>(t375.x);
    r15i.y = bitcast<i32>(t375.y);
    // 610: mul r15.xy, r15.xyxx, r15.zwzz
    let t376 = vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) * vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w));
    r15i.x = bitcast<i32>(t376.x);
    r15i.y = bitcast<i32>(t376.y);
    // 611: min r15.xy, r15.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t377 = min(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(1.0, 1.0));
    r15i.x = bitcast<i32>(t377.x);
    r15i.y = bitcast<i32>(t377.y);
    // 612: max r12.x, r5.w, r15.x
    let t378 = max(bitcast<f32>(r5i.w), bitcast<f32>(r15i.x));
    r12i.x = bitcast<i32>(t378);
    // 613: mad r16.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t379 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r16i.x = bitcast<i32>(t379.x);
    r16i.y = bitcast<i32>(t379.y);
    r16i.z = bitcast<i32>(t379.z);
    // 614: max r16.xyz, r16.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t380 = max(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r16i.x = bitcast<i32>(t380.x);
    r16i.y = bitcast<i32>(t380.y);
    r16i.z = bitcast<i32>(t380.z);
    // 615: min r16.xyz, r16.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t381 = min(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r16i.x = bitcast<i32>(t381.x);
    r16i.y = bitcast<i32>(t381.y);
    r16i.z = bitcast<i32>(t381.z);
    // 616: add r16.xyz, r1.xyzx, r16.xyzx
    let t382 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t382.x);
    r16i.y = bitcast<i32>(t382.y);
    r16i.z = bitcast<i32>(t382.z);
    // 617: dp3 r14.w, r16.xyzx, r16.xyzx
    let t383 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r14i.w = bitcast<i32>(t383);
    // 618: max r14.w, r14.w, l(1.17549435e-38)
    let t384 = max(bitcast<f32>(r14i.w), 1.1754944e-38);
    r14i.w = bitcast<i32>(t384);
    // 619: rsq r14.w, r14.w
    let t385 = inverseSqrt(bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t385);
    // 620: mul r16.xyz, r14.w, r16.xyzx
    let t386 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t386.x);
    r16i.y = bitcast<i32>(t386.y);
    r16i.z = bitcast<i32>(t386.z);
    // 621: dp3 r14.w, r13.xzwx, r16.xyzx
    let t387 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r14i.w = bitcast<i32>(t387);
    // 622: add r16.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t388 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r16i.x = bitcast<i32>(t388.x);
    r16i.y = bitcast<i32>(t388.y);
    r16i.z = bitcast<i32>(t388.z);
    r16i.w = bitcast<i32>(t388.w);
    // 623: dp3 r15.z, r16.yzwy, r16.yzwy
    let t389 = dot(vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)));
    r15i.z = bitcast<i32>(t389);
    // 624: sqrt r15.z, r15.z
    let t390 = sqrt(bitcast<f32>(r15i.z));
    r15i.z = bitcast<i32>(t390);
    // 625: div_sat r15.w, r16.x, r15.z
    let t391 = saturate(bitcast<f32>(r16i.x) / bitcast<f32>(r15i.z));
    r15i.w = bitcast<i32>(t391);
    // 626: add r16.xy, r15.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t392 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r16i.x = bitcast<i32>(t392.x);
    r16i.y = bitcast<i32>(t392.y);
    // 627: mul r16.xy, r16.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t393 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(4.0000234, 3.9997787);
    r16i.x = bitcast<i32>(t393.x);
    r16i.y = bitcast<i32>(t393.y);
    // 628: mov_sat r16.x, r16.x
    let t394 = saturate(bitcast<f32>(r16i.x));
    r16i.x = bitcast<i32>(t394);
    // 629: mul r15.w, r16.x, l(5.00000000e-01)
    let t395 = bitcast<f32>(r16i.x) * 0.5;
    r15i.w = bitcast<i32>(t395);
    // 630: max r16.y, r16.y, l(0.00000000e+00)
    let t396 = max(bitcast<f32>(r16i.y), 0.0);
    r16i.y = bitcast<i32>(t396);
    // 631: mad r16.x, -r16.x, l(5.00000000e-01), l(1.00000000e+00)
    let t397 = (-bitcast<f32>(r16i.x)) * 0.5 + 1.0;
    r16i.x = bitcast<i32>(t397);
    // 632: mad r15.w, r16.y, r16.x, r15.w
    let t398 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x) + bitcast<f32>(r15i.w);
    r15i.w = bitcast<i32>(t398);
    // 633: mul r16.x, r15.w, l(7.73993805e-02)
    let t399 = bitcast<f32>(r15i.w) * 0.07739938;
    r16i.x = bitcast<i32>(t399);
    // 634: add r16.y, r15.w, l(5.49999997e-02)
    let t400 = bitcast<f32>(r15i.w) + 0.055;
    r16i.y = bitcast<i32>(t400);
    // 635: mul r16.y, r16.y, l(9.47867334e-01)
    let t401 = bitcast<f32>(r16i.y) * 0.94786733;
    r16i.y = bitcast<i32>(t401);
    // 636: log r16.y, r16.y
    let t402 = log2(bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t402);
    // 637: mul r16.y, r16.y, l(2.40000010e+00)
    let t403 = bitcast<f32>(r16i.y) * 2.4;
    r16i.y = bitcast<i32>(t403);
    // 638: exp r16.y, r16.y
    let t404 = exp2(bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t404);
    // 639: ge r15.w, l(4.04499993e-02), r15.w
    r15i.w = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r15i.w));
    // 640: movc r15.w, r15.w, r16.x, r16.y
    r15i.w = select(r16i.y, r16i.x, (r15i.w != i32(0i)));
    // 641: mad r16.x, -r15.w, l(-5.00000000e-01), r14.w
    let t405 = (-bitcast<f32>(r15i.w)) * -0.5 + bitcast<f32>(r14i.w);
    r16i.x = bitcast<i32>(t405);
    // 642: mad r16.y, -r15.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t406 = (-bitcast<f32>(r15i.w)) * -0.5 + 1.0;
    r16i.y = bitcast<i32>(t406);
    // 643: div r16.x, r16.x, r16.y
    let t407 = bitcast<f32>(r16i.x) / bitcast<f32>(r16i.y);
    r16i.x = bitcast<i32>(t407);
    // 644: add r16.y, r16.x, l(2.00000003e-01)
    let t408 = bitcast<f32>(r16i.x) + 0.2;
    r16i.y = bitcast<i32>(t408);
    // 645: mul r16.xy, r16.xyxx, l(7.69230783e-01, 7.69230783e-01, 0.00000000e+00, 0.00000000e+00)
    let t409 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)) * vec2<f32>(0.7692308, 0.7692308);
    r16i.x = bitcast<i32>(t409.x);
    r16i.y = bitcast<i32>(t409.y);
    // 646: max r17.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t410 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r17i.x = bitcast<i32>(t410.x);
    r17i.y = bitcast<i32>(t410.y);
    r17i.z = bitcast<i32>(t410.z);
    // 647: min r17.xyz, r17.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t411 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r17i.x = bitcast<i32>(t411.x);
    r17i.y = bitcast<i32>(t411.y);
    r17i.z = bitcast<i32>(t411.z);
    // 648: dp3 r16.z, r17.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t412 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r16i.z = bitcast<i32>(t412);
    // 649: ge r16.w, r17.y, r17.z
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.y) >= bitcast<f32>(r17i.z));
    // 650: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 651: add r18.xy, -r17.zyzz, r17.yzyy
    let t413 = (-vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r18i.x = bitcast<i32>(t413.x);
    r18i.y = bitcast<i32>(t413.y);
    // 652: mad r18.xy, r16.w, r18.xyxx, r17.zyzz
    let t414 = vec2<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)) + vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y));
    r18i.x = bitcast<i32>(t414.x);
    r18i.y = bitcast<i32>(t414.y);
    // 653: ge r16.w, r17.x, r18.x
    r16i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r18i.x));
    // 654: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 655: mov r18.z, r17.x
    r18i.z = r17i.x;
    // 656: add r19.xyz, -r18.xyzx, r18.zyxz
    let t415 = (-vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z))) + vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x));
    r19.x = t415.x;
    r19.y = t415.y;
    r19.z = t415.z;
    // 657: mad r18.xyz, r16.w, r19.xyzx, r18.xyzx
    let t416 = vec3<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * r19.xyz + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t416.x);
    r18i.y = bitcast<i32>(t416.y);
    r18i.z = bitcast<i32>(t416.z);
    // 658: min r16.w, r18.y, r18.z
    let t417 = min(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r16i.w = bitcast<i32>(t417);
    // 659: add r16.w, -r16.w, r18.x
    let t418 = (-bitcast<f32>(r16i.w)) + bitcast<f32>(r18i.x);
    r16i.w = bitcast<i32>(t418);
    // 660: add r17.w, r18.x, l(1.00000001e-10)
    r17.w = bitcast<f32>(r18i.x) + 1.0e-10;
    // 661: div r16.w, r16.w, r17.w
    let t419 = bitcast<f32>(r16i.w) / r17.w;
    r16i.w = bitcast<i32>(t419);
    // 662: mad r16.z, r16.z, l(-3.00000012e-01), l(3.00000012e-01)
    let t420 = bitcast<f32>(r16i.z) * -0.3 + 0.3;
    r16i.z = bitcast<i32>(t420);
    // 663: max r0.z, r0.z, l(0.00000000e+00)
    let t421 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t421);
    // 664: max r16.z, r0.z, r16.z
    let t422 = max(bitcast<f32>(r0i.z), bitcast<f32>(r16i.z));
    r16i.z = bitcast<i32>(t422);
    // 665: mul r17.xyz, r16.z, r17.xyzx
    let t423 = vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t423.x);
    r17i.y = bitcast<i32>(t423.y);
    r17i.z = bitcast<i32>(t423.z);
    // 666: mad r16.z, r16.w, l(2.50000000e-01), l(1.00000000e+00)
    let t424 = bitcast<f32>(r16i.w) * 0.25 + 1.0;
    r16i.z = bitcast<i32>(t424);
    // 667: mul r17.xyz, r16.z, r17.xyzx
    let t425 = vec3<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.z), bitcast<f32>(r16i.z)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t425.x);
    r17i.y = bitcast<i32>(t425.y);
    r17i.z = bitcast<i32>(t425.z);
    // 668: log r18.xyz, r17.xyzx
    let t426 = log2(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r18i.x = bitcast<i32>(t426.x);
    r18i.y = bitcast<i32>(t426.y);
    r18i.z = bitcast<i32>(t426.z);
    // 669: mul r19.xyz, r18.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t427 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r19.x = t427.x;
    r19.y = t427.y;
    r19.z = t427.z;
    // 670: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t428 = max(r19.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r19.x = t428.x;
    r19.y = t428.y;
    r19.z = t428.z;
    // 671: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t429 = min(r19.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r19.x = t429.x;
    r19.y = t429.y;
    r19.z = t429.z;
    // 672: mov_sat r17.xyz, r17.xyzx
    let t430 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t430.x);
    r17i.y = bitcast<i32>(t430.y);
    r17i.z = bitcast<i32>(t430.z);
    // 673: add r19.xyz, r19.xyzx, r17.xyzx
    let t431 = r19.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r19.x = t431.x;
    r19.y = t431.y;
    r19.z = t431.z;
    // 674: dp3 r16.z, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t432 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r16i.z = bitcast<i32>(t432);
    // 675: mad r11.w, r11.w, l(6.99999988e-01), l(3.00000012e-01)
    let t433 = bitcast<f32>(r11i.w) * 0.7 + 0.3;
    r11i.w = bitcast<i32>(t433);
    // 676: mad r16.z, r16.z, l(8.00000012e-01), l(2.00000003e-01)
    let t434 = bitcast<f32>(r16i.z) * 0.8 + 0.2;
    r16i.z = bitcast<i32>(t434);
    // 677: mul r11.w, r11.w, r16.z
    let t435 = bitcast<f32>(r11i.w) * bitcast<f32>(r16i.z);
    r11i.w = bitcast<i32>(t435);
    // 678: min r20.xy, r11.w, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t436 = min(vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)), vec2<f32>(1.0, 10.0));
    r20.x = t436.x;
    r20i.y = bitcast<i32>(t436.y);
    // 679: sample_indexable(texture2d) r11.w, r16.y, t11.xzwy, s12
    let t437 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)), 0.0).y;
    r11i.w = bitcast<i32>(t437);
    // 680: mad_sat r11.w, r11.w, l(1.20000005e+00), l(-3.00000012e-01)
    let t438 = saturate(bitcast<f32>(r11i.w) * 1.2 + -0.3);
    r11i.w = bitcast<i32>(t438);
    // 681: sample_indexable(texture2d) r16.x, r16.x, t11.yxzw, s12
    let t439 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)), 0.0).y;
    r16i.x = bitcast<i32>(t439);
    // 682: mov_sat r16.xw, r16.xxxw
    let t440 = saturate(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)));
    r16i.x = bitcast<i32>(t440.x);
    r16i.w = bitcast<i32>(t440.y);
    // 683: add r16.y, -r20.x, l(1.00000000e+00)
    let t441 = (-r20.x) + 1.0;
    r16i.y = bitcast<i32>(t441);
    // 684: max r16.y, r12.x, r16.y
    let t442 = max(bitcast<f32>(r12i.x), bitcast<f32>(r16i.y));
    r16i.y = bitcast<i32>(t442);
    // 685: add r16.x, -r11.w, r16.x
    let t443 = (-bitcast<f32>(r11i.w)) + bitcast<f32>(r16i.x);
    r16i.x = bitcast<i32>(t443);
    // 686: mad r11.w, r16.y, r16.x, r11.w
    let t444 = bitcast<f32>(r16i.y) * bitcast<f32>(r16i.x) + bitcast<f32>(r11i.w);
    r11i.w = bitcast<i32>(t444);
    // 687: mul r13.xzw, r13.xxzw, l(1.00000000e+00, 0.00000000e+00, -1.10000002e+00, 1.00000000e+00)
    let t445 = vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)) * vec3<f32>(1.0, -1.1, 1.0);
    r13i.x = bitcast<i32>(t445.x);
    r13.z = t445.y;
    r13i.w = bitcast<i32>(t445.z);
    // 688: dp3 r13.x, r13.xzwx, r1.xyzx
    let t446 = dot(vec3<f32>(bitcast<f32>(r13i.x), r13.z, bitcast<f32>(r13i.w)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r13i.x = bitcast<i32>(t446);
    // 689: add r13.zw, r0.w, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 1.00000000e+00)
    let t447 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r13.z = t447.x;
    r13i.w = bitcast<i32>(t447.y);
    // 690: add_sat r13.z, r13.z, r13.z
    r13.z = saturate(r13.z + r13.z);
    // 691: mad_sat r4.y, -r4.y, r6.w, l(1.00000000e+00)
    r4.y = saturate((-r4.y) * r6.w + 1.0);
    // 692: mad r5.z, r13.y, r5.z, l(1.00000000e+00)
    r5.z = bitcast<f32>(r13i.y) * r5.z + 1.0;
    // 693: mul_sat r5.z, r5.z, l(5.00000000e-01)
    r5.z = saturate(r5.z * 0.5);
    // 694: add r6.w, -r12.x, l(1.00000000e+00)
    r6.w = (-bitcast<f32>(r12i.x)) + 1.0;
    // 695: max r5.z, r5.z, r6.w
    r5.z = max(r5.z, r6.w);
    // 696: mul r5.z, r11.w, r5.z
    r5.z = bitcast<f32>(r11i.w) * r5.z;
    // 697: add r6.w, r13.x, l(6.00000024e-01)
    r6.w = bitcast<f32>(r13i.x) + 0.6;
    // 698: mad_sat r6.w, r6.w, l(-4.16666651e+00), l(5.00000000e+00)
    r6.w = saturate(r6.w * -4.1666665 + 5.0);
    // 699: mul r5.z, r5.z, r6.w
    r5.z = r5.z * r6.w;
    // 700: mul r5.z, r13.z, r5.z
    r5.z = r13.z * r5.z;
    // 701: mul r6.w, r4.y, r5.z
    r6.w = r4.y * r5.z;
    // 702: mul r4.z, r4.z, r6.w
    let t448 = bitcast<f32>(r4i.z) * r6.w;
    r4i.z = bitcast<i32>(t448);
    // 703: mul r4.z, r5.z, r4.z
    let t449 = r5.z * bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t449);
    // 704: mad r21.xyzw, r20.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r21 = r20.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 705: add r5.z, r20.y, l(-1.00000000e+00)
    r5.z = bitcast<f32>(r20i.y) + -1.0;
    // 706: mul r5.z, r5.z, l(1.11111112e-01)
    r5.z = r5.z * 0.11111111;
    // 707: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 708: add r13.xyz, -r21.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t450 = (-r21.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13i.x = bitcast<i32>(t450.x);
    r13i.y = bitcast<i32>(t450.y);
    r13.z = t450.z;
    // 709: mad r13.xyz, r5.z, r13.xyzx, r21.xyzx
    let t451 = r5.zzz * vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) + r21.xyz;
    r13i.x = bitcast<i32>(t451.x);
    r13i.y = bitcast<i32>(t451.y);
    r13.z = t451.z;
    // 710: add r13.xyz, r12.y, r13.xyzx
    let t452 = vec3<f32>(bitcast<f32>(r12i.y), bitcast<f32>(r12i.y), bitcast<f32>(r12i.y)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r13i.x = bitcast<i32>(t452.x);
    r13i.y = bitcast<i32>(t452.y);
    r13.z = t452.z;
    // 711: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t453 = max(vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z), vec3<f32>(0.0, 0.0, 0.0));
    r13i.x = bitcast<i32>(t453.x);
    r13i.y = bitcast<i32>(t453.y);
    r13.z = t453.z;
    // 712: mad r16.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r7.xyzx
    let t454 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r7.xyz;
    r16i.x = bitcast<i32>(t454.x);
    r16i.y = bitcast<i32>(t454.y);
    r16i.z = bitcast<i32>(t454.z);
    // 713: dp3 r5.z, r16.xyzx, r16.xyzx
    r5.z = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    // 714: max r5.z, r5.z, l(1.17549435e-38)
    r5.z = max(r5.z, 1.1754944e-38);
    // 715: rsq r5.z, r5.z
    r5.z = inverseSqrt(r5.z);
    // 716: mul r16.xyz, r5.z, r16.xyzx
    let t455 = r5.zzz * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t455.x);
    r16i.y = bitcast<i32>(t455.y);
    r16i.z = bitcast<i32>(t455.z);
    // 717: dp3 r5.z, r3.xyzx, r16.xyzx
    r5.z = dot(r3.xyz, vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    // 718: add r5.z, r5.z, l(3.00000000e+00)
    r5.z = r5.z + 3.0;
    // 719: mul_sat r5.z, r5.z, l(2.50000000e-01)
    r5.z = saturate(r5.z * 0.25);
    // 720: mad r16.xyz, r19.xyzx, r5.z, -r13.xyzx
    let t456 = r19.xyz * r5.zzz + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r16i.x = bitcast<i32>(t456.x);
    r16i.y = bitcast<i32>(t456.y);
    r16i.z = bitcast<i32>(t456.z);
    // 721: mad r16.xyz, r20.x, r16.xyzx, r13.xyzx
    let t457 = r20.xxx * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r16i.x = bitcast<i32>(t457.x);
    r16i.y = bitcast<i32>(t457.y);
    r16i.z = bitcast<i32>(t457.z);
    // 722: mad r5.z, r0.w, l(8.00000012e-01), r7.y
    r5.z = bitcast<f32>(r0i.w) * 0.8 + r7.y;
    // 723: mad_sat r5.z, r5.z, l(5.00000000e-01), l(3.00000012e-01)
    r5.z = saturate(r5.z * 0.5 + 0.3);
    // 724: mul r5.z, r9.w, r5.z
    r5.z = r9.w * r5.z;
    // 725: mul_sat r6.w, r8.w, cb4[17].y
    r6.w = saturate(bitcast<f32>(r8i.w) * m.ext[17].y);
    // 726: mul r5.w, r5.w, cb4[10].x
    let t458 = bitcast<f32>(r5i.w) * m.ext[10].x;
    r5i.w = bitcast<i32>(t458);
    // 727: sample_indexable(texture2d) r5.z, r5.z, t11.xyzw, s12
    r5.z = textureSampleLevel(lamp_tex, ramp_samp, r5.zz, 0.0).z;
    // 728: mul r5.z, r5.z, cb4[10].y
    r5.z = r5.z * m.ext[10].y;
    // 729: max r5.z, r5.z, r5.w
    r5.z = max(r5.z, bitcast<f32>(r5i.w));
    // 730: max r5.w, r8.w, l(0.00000000e+00)
    let t459 = max(bitcast<f32>(r8i.w), 0.0);
    r5i.w = bitcast<i32>(t459);
    // 731: mul_sat r5.w, r5.w, cb4[10].w
    let t460 = saturate(bitcast<f32>(r5i.w) * m.ext[10].w);
    r5i.w = bitcast<i32>(t460);
    // 732: max r5.z, r5.w, r5.z
    r5.z = max(bitcast<f32>(r5i.w), r5.z);
    // 733: max r5.z, r6.w, r5.z
    r5.z = max(r6.w, r5.z);
    // 734: add r5.w, r5.z, r15.x
    let t461 = r5.z + bitcast<f32>(r15i.x);
    r5i.w = bitcast<i32>(t461);
    // 735: min r5.w, r5.w, l(1.00000000e+00)
    let t462 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t462);
    // 736: mov_sat r20.yzw, r16.xxyz
    let t463 = saturate(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)));
    r20i.y = bitcast<i32>(t463.x);
    r20i.z = bitcast<i32>(t463.y);
    r20i.w = bitcast<i32>(t463.z);
    // 737: mad r21.xyz, r20.yzwy, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t464 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r21.x = t464.x;
    r21.y = t464.y;
    r21.z = t464.z;
    // 738: dp3 r9.w, r21.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r9.w = dot(r21.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 739: add r22.xyz, -r21.xyzx, r9.w
    let t465 = (-r21.xyz) + r9.www;
    r22.x = t465.x;
    r22.y = t465.y;
    r22.z = t465.z;
    // 740: mad r21.xyz, r22.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r21.xyzx
    let t466 = r22.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r21.xyz;
    r21.x = t466.x;
    r21.y = t466.y;
    r21.z = t466.z;
    // 741: mad r22.xyz, r20.yzwy, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t467 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r22.x = t467.x;
    r22.y = t467.y;
    r22.z = t467.z;
    // 742: dp3 r9.w, r22.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r9.w = dot(r22.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 743: add r23.xyz, -r22.xyzx, r9.w
    let t468 = (-r22.xyz) + r9.www;
    r23.x = t468.x;
    r23.y = t468.y;
    r23.z = t468.z;
    // 744: mad r22.xyz, r23.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r22.xyzx
    let t469 = r23.xyz * vec3<f32>(0.3, 0.3, 0.3) + r22.xyz;
    r22.x = t469.x;
    r22.y = t469.y;
    r22.z = t469.z;
    // 745: add r22.xyz, -r21.xyzx, r22.xyzx
    let t470 = (-r21.xyz) + r22.xyz;
    r22.x = t470.x;
    r22.y = t470.y;
    r22.z = t470.z;
    // 746: mad r21.xyz, r12.x, r22.xyzx, r21.xyzx
    let t471 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * r22.xyz + r21.xyz;
    r21.x = t471.x;
    r21.y = t471.y;
    r21.z = t471.z;
    // 747: mad r22.xyz, r8.w, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t472 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r22.x = t472.x;
    r22.y = t472.y;
    r22.z = t472.z;
    // 748: mov_sat r22.x, r22.x
    r22.x = saturate(r22.x);
    // 749: mad r9.w, r22.x, l(5.00000000e-01), l(5.00000000e-01)
    r9.w = r22.x * 0.5 + 0.5;
    // 750: mul r23.xyz, r9.w, r14.xyzx
    let t473 = r9.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r23.x = t473.x;
    r23.y = t473.y;
    r23.z = t473.z;
    // 751: mul r11.w, cb4[15].y, l(8.99999976e-01)
    let t474 = m.ext[15].y * 0.9;
    r11i.w = bitcast<i32>(t474);
    // 752: mov_sat r11.w, r11.w
    let t475 = saturate(bitcast<f32>(r11i.w));
    r11i.w = bitcast<i32>(t475);
    // 753: add r12.x, r11.w, l(5.00000000e-01)
    let t476 = bitcast<f32>(r11i.w) + 0.5;
    r12i.x = bitcast<i32>(t476);
    // 754: min r12.x, r12.x, l(1.00000000e+00)
    let t477 = min(bitcast<f32>(r12i.x), 1.0);
    r12i.x = bitcast<i32>(t477);
    // 755: add r12.y, r0.z, l(-1.00000000e+00)
    let t478 = bitcast<f32>(r0i.z) + -1.0;
    r12i.y = bitcast<i32>(t478);
    // 756: add_sat r17.w, -r12.y, l(1.00000000e+00)
    r17.w = saturate((-bitcast<f32>(r12i.y)) + 1.0);
    // 757: mul r4.z, r1.w, r4.z
    let t479 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.z);
    r4i.z = bitcast<i32>(t479);
    // 758: mad r14.xyz, r14.xyzx, r9.w, r21.xyzx
    let t480 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * r9.www + r21.xyz;
    r14i.x = bitcast<i32>(t480.x);
    r14i.y = bitcast<i32>(t480.y);
    r14i.z = bitcast<i32>(t480.z);
    // 759: mul r14.xyz, r4.z, r14.xyzx
    let t481 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t481.x);
    r14i.y = bitcast<i32>(t481.y);
    r14i.z = bitcast<i32>(t481.z);
    // 760: mul r14.xyz, r12.x, r14.xyzx
    let t482 = vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t482.x);
    r14i.y = bitcast<i32>(t482.y);
    r14i.z = bitcast<i32>(t482.z);
    // 761: add r21.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t483 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r21.x = t483.x;
    r21.y = t483.y;
    r21.z = t483.z;
    // 762: dp3 r4.z, r21.xyzx, r21.xyzx
    let t484 = dot(r21.xyz, r21.xyz);
    r4i.z = bitcast<i32>(t484);
    // 763: sqrt r4.z, r4.z
    let t485 = sqrt(bitcast<f32>(r4i.z));
    r4i.z = bitcast<i32>(t485);
    // 764: mad r4.z, r4.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t486 = bitcast<f32>(r4i.z) * -0.06666667 + 1.0;
    r4i.z = bitcast<i32>(t486);
    // 765: max r4.z, r4.z, l(0.00000000e+00)
    let t487 = max(bitcast<f32>(r4i.z), 0.0);
    r4i.z = bitcast<i32>(t487);
    // 766: mul r14.xyz, r4.z, r14.xyzx
    let t488 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t488.x);
    r14i.y = bitcast<i32>(t488.y);
    r14i.z = bitcast<i32>(t488.z);
    // 767: max r4.z, r15.y, r17.w
    let t489 = max(bitcast<f32>(r15i.y), r17.w);
    r4i.z = bitcast<i32>(t489);
    // 768: mul r14.xyz, r4.z, r14.xyzx
    let t490 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t490.x);
    r14i.y = bitcast<i32>(t490.y);
    r14i.z = bitcast<i32>(t490.z);
    // 769: mul_sat r14.xyz, r14.xyzx, cb0[7].xyzx
    let t491 = saturate(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) * ac_light_color().xyz);
    r14i.x = bitcast<i32>(t491.x);
    r14i.y = bitcast<i32>(t491.y);
    r14i.z = bitcast<i32>(t491.z);
    // 770: mul r21.xy, r11.w, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t492 = vec2<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * vec2<f32>(-0.6, 0.8);
    r21.x = t492.x;
    r21.y = t492.y;
    // 771: mad r9.w, r11.w, l(6.70000017e-01), l(3.30000013e-01)
    r9.w = bitcast<f32>(r11i.w) * 0.67 + 0.33;
    // 772: add r12.x, -r3.w, l(1.00000000e+00)
    let t493 = (-r3.w) + 1.0;
    r12i.x = bitcast<i32>(t493);
    // 773: max r12.x, r12.x, l(9.99999975e-05)
    let t494 = max(bitcast<f32>(r12i.x), 0.0001);
    r12i.x = bitcast<i32>(t494);
    // 774: mul r17.w, r12.x, r12.x
    r17.w = bitcast<f32>(r12i.x) * bitcast<f32>(r12i.x);
    // 775: mul r12.x, r12.x, r17.w
    let t495 = bitcast<f32>(r12i.x) * r17.w;
    r12i.x = bitcast<i32>(t495);
    // 776: mul r12.x, r12.x, l(2.50000000e-01)
    let t496 = bitcast<f32>(r12i.x) * 0.25;
    r12i.x = bitcast<i32>(t496);
    // 777: min r10.x, r12.x, l(1.00000000e+00)
    r10.x = min(bitcast<f32>(r12i.x), 1.0);
    // 778: movc r12.x, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r12i.x = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 779: mul r10.xy, r10.xyxx, r12.x
    let t497 = r10.xy * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r10.x = t497.x;
    r10.y = t497.y;
    // 780: mul r22.xw, r9.w, r10.xxxy
    let t498 = r9.ww * r10.xy;
    r22.x = t498.x;
    r22.w = t498.y;
    // 781: mad r24.xy, r20.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t499 = r20.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r24.x = t499.x;
    r24.y = t499.y;
    // 782: add r0.w, r0.w, r21.w
    let t500 = bitcast<f32>(r0i.w) + r21.w;
    r0i.w = bitcast<i32>(t500);
    // 783: add r12.x, -r24.x, l(1.00000000e+00)
    let t501 = (-r24.x) + 1.0;
    r12i.x = bitcast<i32>(t501);
    // 784: mul r0.w, r0.w, r12.x
    let t502 = bitcast<f32>(r0i.w) * bitcast<f32>(r12i.x);
    r0i.w = bitcast<i32>(t502);
    // 785: add r12.x, r21.w, r21.w
    let t503 = r21.w + r21.w;
    r12i.x = bitcast<i32>(t503);
    // 786: div r0.w, r0.w, r12.x
    let t504 = bitcast<f32>(r0i.w) / bitcast<f32>(r12i.x);
    r0i.w = bitcast<i32>(t504);
    // 787: add_sat r0.w, r0.w, r24.x
    let t505 = saturate(bitcast<f32>(r0i.w) + r24.x);
    r0i.w = bitcast<i32>(t505);
    // 788: min r0.w, r20.x, r0.w
    let t506 = min(r20.x, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t506);
    // 789: add r8.xyz, r8.xyzx, -r13.xyzx
    let t507 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z));
    r8i.x = bitcast<i32>(t507.x);
    r8i.y = bitcast<i32>(t507.y);
    r8.z = t507.z;
    // 790: mad r8.xyz, r0.w, r8.xyzx, r13.xyzx
    let t508 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r8i.x = bitcast<i32>(t508.x);
    r8i.y = bitcast<i32>(t508.y);
    r8.z = t508.z;
    // 791: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t509 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t509);
    // 792: dp3 r12.x, r8.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t510 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), vec3<f32>(0.299, 0.587, 0.114));
    r12i.x = bitcast<i32>(t510);
    // 793: mad r17.w, r8.w, l(-5.00000000e-01), r21.x
    r17.w = bitcast<f32>(r8i.w) * -0.5 + r21.x;
    // 794: add r0.w, r0.w, r17.w
    let t511 = bitcast<f32>(r0i.w) + r17.w;
    r0i.w = bitcast<i32>(t511);
    // 795: add r0.w, r0.w, l(3.00000012e-01)
    let t512 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t512);
    // 796: add r21.xzw, -r8.xxyz, r12.x
    let t513 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.x), bitcast<f32>(r12i.x));
    r21.x = t513.x;
    r21.z = t513.y;
    r21.w = t513.z;
    // 797: mad r8.xyz, r0.w, r21.xzwx, r8.xyzx
    let t514 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t514.x);
    r8i.y = bitcast<i32>(t514.y);
    r8.z = t514.z;
    // 798: mov r7.w, l(1.00000000e+00)
    r7.w = 1.0;
    // 799: dp4 r25.x, cb2[25].xyzw, r7.xyzw
    r25.x = dot(ac_sh(0).xyzw, r7.xyzw);
    // 800: dp4 r25.y, cb2[26].xyzw, r7.xyzw
    r25.y = dot(ac_sh(1).xyzw, r7.xyzw);
    // 801: dp4 r25.z, cb2[27].xyzw, r7.xyzw
    r25.z = dot(ac_sh(2).xyzw, r7.xyzw);
    // 802: mul r26.xyzw, r7.yzzx, r7.xyzz
    r26 = r7.yzzx * r7.xyzz;
    // 803: dp4 r27.x, cb2[28].xyzw, r26.xyzw
    r27.x = dot(ac_sh(3).xyzw, r26.xyzw);
    // 804: dp4 r27.y, cb2[29].xyzw, r26.xyzw
    r27.y = dot(ac_sh(4).xyzw, r26.xyzw);
    // 805: dp4 r27.z, cb2[30].xyzw, r26.xyzw
    r27.z = dot(ac_sh(5).xyzw, r26.xyzw);
    // 806: mul r0.w, r7.y, r7.y
    let t515 = r7.y * r7.y;
    r0i.w = bitcast<i32>(t515);
    // 807: mad r0.w, r7.x, r7.x, -r0.w
    let t516 = r7.x * r7.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t516);
    // 808: mad r21.xzw, cb2[31].xxyz, r0.w, r27.xxyz
    let t517 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r27.xyz;
    r21.x = t517.x;
    r21.z = t517.y;
    r21.w = t517.z;
    // 809: add r21.xzw, r21.xxzw, r25.xxyz
    let t518 = r21.xzw + r25.xyz;
    r21.x = t518.x;
    r21.z = t518.y;
    r21.w = t518.z;
    // 810: max r21.xzw, r21.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t519 = max(r21.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r21.x = t519.x;
    r21.z = t519.y;
    r21.w = t519.z;
    // 811: dp3 r0.w, r21.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t520 = dot(r21.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t520);
    // 812: add r24.xzw, -r21.xxzw, r0.w
    let t521 = (-r21.xzw) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t521.x;
    r24.z = t521.y;
    r24.w = t521.z;
    // 813: mad_sat r21.xzw, r24.xxzw, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r21.xxzw
    let t522 = saturate(r24.xzw * vec3<f32>(-0.25, -0.25, -0.25) + r21.xzw);
    r21.x = t522.x;
    r21.z = t522.y;
    r21.w = t522.z;
    // 814: mad r0.w, -r8.w, cb4[10].z, l(1.00000000e+00)
    let t523 = (-bitcast<f32>(r8i.w)) * m.ext[10].z + 1.0;
    r0i.w = bitcast<i32>(t523);
    // 815: max r0.w, r0.w, l(7.50000000e-01)
    let t524 = max(bitcast<f32>(r0i.w), 0.75);
    r0i.w = bitcast<i32>(t524);
    // 816: min r0.w, r0.w, l(1.00000000e+00)
    let t525 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t525);
    // 817: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t526 = max(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r18i.x = bitcast<i32>(t526.x);
    r18i.y = bitcast<i32>(t526.y);
    r18i.z = bitcast<i32>(t526.z);
    // 818: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t527 = min(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r18i.x = bitcast<i32>(t527.x);
    r18i.y = bitcast<i32>(t527.y);
    r18i.z = bitcast<i32>(t527.z);
    // 819: add r17.xyz, r17.xyzx, r18.xyzx
    let t528 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r17i.x = bitcast<i32>(t528.x);
    r17i.y = bitcast<i32>(t528.y);
    r17i.z = bitcast<i32>(t528.z);
    // 820: max r7.w, r17.y, r17.x
    r7.w = max(bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    // 821: max r7.w, r17.z, r7.w
    r7.w = max(bitcast<f32>(r17i.z), r7.w);
    // 822: min r7.w, r7.w, l(2.09999990e+00)
    r7.w = min(r7.w, 2.1);
    // 823: add r7.w, r7.w, l(-1.00000000e+00)
    r7.w = r7.w + -1.0;
    // 824: mad r7.w, r7.w, l(4.54545438e-01), l(5.00000000e-01)
    r7.w = r7.w * 0.45454544 + 0.5;
    // 825: max r7.w, r7.w, l(5.00000000e-01)
    r7.w = max(r7.w, 0.5);
    // 826: mad r17.xyz, r21.xzwx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t529 = r21.xzw * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t529.x);
    r17i.y = bitcast<i32>(t529.y);
    r17i.z = bitcast<i32>(t529.z);
    // 827: mad r17.xyz, r7.w, r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t530 = r7.www * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r17i.x = bitcast<i32>(t530.x);
    r17i.y = bitcast<i32>(t530.y);
    r17i.z = bitcast<i32>(t530.z);
    // 828: add r0.w, -r22.y, r22.z
    let t531 = (-r22.y) + r22.z;
    r0i.w = bitcast<i32>(t531);
    // 829: mad r18.xyz, r17.xyzx, r0.w, r22.y
    let t532 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r22.yyy;
    r18i.x = bitcast<i32>(t532.x);
    r18i.y = bitcast<i32>(t532.y);
    r18i.z = bitcast<i32>(t532.z);
    // 830: mul r21.xzw, r0.z, r2.xxyz
    let t533 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r21.x = t533.x;
    r21.z = t533.y;
    r21.w = t533.z;
    // 831: max r0.w, r21.z, r21.x
    let t534 = max(r21.z, r21.x);
    r0i.w = bitcast<i32>(t534);
    // 832: max r0.w, r21.w, r0.w
    let t535 = max(r21.w, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t535);
    // 833: mul r0.w, r0.w, r0.z
    let t536 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t536);
    // 834: max r0.w, r0.w, l(0.00000000e+00)
    let t537 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t537);
    // 835: min r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 2.00000000e+00)
    let t538 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 2.0));
    r0i.z = bitcast<i32>(t538.x);
    r0i.w = bitcast<i32>(t538.y);
    // 836: mad r8.xyz, r8.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t539 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r8i.x = bitcast<i32>(t539.x);
    r8i.y = bitcast<i32>(t539.y);
    r8.z = t539.z;
    // 837: add r0.w, r0.w, l(-1.00000000e+00)
    let t540 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t540);
    // 838: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t541 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t541);
    // 839: add r21.xzw, -r8.xxyz, r18.xxyz
    let t542 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r21.x = t542.x;
    r21.z = t542.y;
    r21.w = t542.z;
    // 840: mad r8.xyz, r0.w, r21.xzwx, r8.xyzx
    let t543 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r21.xzw + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t543.x);
    r8i.y = bitcast<i32>(t543.y);
    r8.z = t543.z;
    // 841: mad r10.xy, -r9.w, r10.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t544 = (-r9.ww) * r10.xy + vec2<f32>(1.0, 1.0);
    r10.x = t544.x;
    r10.y = t544.y;
    // 842: mad r21.xz, r8.w, l(-9.99999940e-02, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00), l(5.00000000e-01, 0.00000000e+00, -2.50000000e-01, 0.00000000e+00)
    let t545 = vec2<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r21.x = t545.x;
    r21.z = t545.y;
    // 843: add r0.w, -r21.x, l(1.00000000e+00)
    let t546 = (-r21.x) + 1.0;
    r0i.w = bitcast<i32>(t546);
    // 844: mad r17.xyz, r17.xyzx, r0.w, r21.x
    let t547 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r21.xxx;
    r17i.x = bitcast<i32>(t547.x);
    r17i.y = bitcast<i32>(t547.y);
    r17i.z = bitcast<i32>(t547.z);
    // 845: dp3 r0.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t548 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t548);
    // 846: add r24.xzw, -r17.xxyz, r0.w
    let t549 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t549.x;
    r24.z = t549.y;
    r24.w = t549.z;
    // 847: mad_sat r17.xyz, r21.z, r24.xzwx, r17.xyzx
    let t550 = saturate(r21.zzz * r24.xzw + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t550.x);
    r17i.y = bitcast<i32>(t550.y);
    r17i.z = bitcast<i32>(t550.z);
    // 848: mul r0.w, r20.x, r5.w
    let t551 = r20.x * bitcast<f32>(r5i.w);
    r0i.w = bitcast<i32>(t551);
    // 849: mul r0.w, r11.w, r0.w
    let t552 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t552);
    // 850: mul r7.w, r0.w, l(7.50000000e-01)
    r7.w = bitcast<f32>(r0i.w) * 0.75;
    // 851: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t553 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t553);
    // 852: add r5.w, -r5.w, l(1.00000000e+00)
    let t554 = (-bitcast<f32>(r5i.w)) + 1.0;
    r5i.w = bitcast<i32>(t554);
    // 853: add r5.w, r10.w, r5.w
    let t555 = bitcast<f32>(r10i.w) + bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t555);
    // 854: min r5.w, r5.w, l(1.00000000e+00)
    let t556 = min(bitcast<f32>(r5i.w), 1.0);
    r5i.w = bitcast<i32>(t556);
    // 855: add r5.w, r5.w, l(-1.00000000e+00)
    let t557 = bitcast<f32>(r5i.w) + -1.0;
    r5i.w = bitcast<i32>(t557);
    // 856: mad r5.w, r21.y, r5.w, l(1.00000000e+00)
    let t558 = r21.y * bitcast<f32>(r5i.w) + 1.0;
    r5i.w = bitcast<i32>(t558);
    // 857: mad r6.w, r6.w, l(-6.99999988e-01), l(1.00000000e+00)
    r6.w = r6.w * -0.7 + 1.0;
    // 858: min r5.w, r5.w, r6.w
    let t559 = min(bitcast<f32>(r5i.w), r6.w);
    r5i.w = bitcast<i32>(t559);
    // 859: mul r5.w, r20.x, r5.w
    let t560 = r20.x * bitcast<f32>(r5i.w);
    r5i.w = bitcast<i32>(t560);
    // 860: add r21.xyz, -r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t561 = (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r21.x = t561.x;
    r21.y = t561.y;
    r21.z = t561.z;
    // 861: mad r21.xyz, r5.w, r21.xyzx, r8.xyzx
    let t562 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r21.xyz + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r21.x = t562.x;
    r21.y = t562.y;
    r21.z = t562.z;
    // 862: mov_sat r18.xyz, r18.xyzx
    let t563 = saturate(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r18i.x = bitcast<i32>(t563.x);
    r18i.y = bitcast<i32>(t563.y);
    r18i.z = bitcast<i32>(t563.z);
    // 863: add r16.xyz, r16.xyzx, -r20.yzwy
    let t564 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)));
    r16i.x = bitcast<i32>(t564.x);
    r16i.y = bitcast<i32>(t564.y);
    r16i.z = bitcast<i32>(t564.z);
    // 864: mad r16.xyz, r15.y, r16.xyzx, r20.yzwy
    let t565 = vec3<f32>(bitcast<f32>(r15i.y), bitcast<f32>(r15i.y), bitcast<f32>(r15i.y)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w));
    r16i.x = bitcast<i32>(t565.x);
    r16i.y = bitcast<i32>(t565.y);
    r16i.z = bitcast<i32>(t565.z);
    // 865: max r5.w, r19.y, r19.x
    let t566 = max(r19.y, r19.x);
    r5i.w = bitcast<i32>(t566);
    // 866: max r5.w, r19.z, r5.w
    let t567 = max(r19.z, bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t567);
    // 867: min r19.xy, r5.w, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t568 = min(vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)), vec2<f32>(10.0, 7.0));
    r19.x = t568.x;
    r19.y = t568.y;
    // 868: mad r16.xyz, r18.xyzx, r24.y, r16.xyzx
    let t569 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * r24.yyy + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r16i.x = bitcast<i32>(t569.x);
    r16i.y = bitcast<i32>(t569.y);
    r16i.z = bitcast<i32>(t569.z);
    // 869: dp3 r5.w, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t570 = dot(vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.w = bitcast<i32>(t570);
    // 870: add r6.w, r19.x, l(-1.00000000e+00)
    r6.w = r19.x + -1.0;
    // 871: add r19.xzw, -r16.xxyz, r5.w
    let t571 = (-vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z))) + vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w));
    r19.x = t571.x;
    r19.z = t571.y;
    r19.w = t571.z;
    // 872: mad r19.xzw, -r6.w, r19.xxzw, r16.xxyz
    let t572 = (-r6.www) * r19.xzw + vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z));
    r19.x = t572.x;
    r19.z = t572.y;
    r19.w = t572.z;
    // 873: add r24.xyz, -r20.yzwy, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t573 = (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w))) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r24.x = t573.x;
    r24.y = t573.y;
    r24.z = t573.z;
    // 874: mad_sat r24.xyz, r2.w, r24.xyzx, r20.yzwy
    let t574 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r24.xyz + vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)));
    r24.x = t574.x;
    r24.y = t574.y;
    r24.z = t574.z;
    // 875: dp3 r2.w, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t575 = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t575);
    // 876: add r25.xyz, -r24.xyzx, r2.w
    let t576 = (-r24.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r25.x = t576.x;
    r25.y = t576.y;
    r25.z = t576.z;
    // 877: mad r24.xyz, r0.z, r25.xyzx, r24.xyzx
    let t577 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r25.xyz + r24.xyz;
    r24.x = t577.x;
    r24.y = t577.y;
    r24.z = t577.z;
    // 878: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t578 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t578);
    // 879: add r2.w, r16.w, r19.y
    let t579 = bitcast<f32>(r16i.w) + r19.y;
    r2i.w = bitcast<i32>(t579);
    // 880: add r0.z, r0.z, r2.w
    let t580 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t580);
    // 881: add r0.z, r0.z, l(-8.00000012e-01)
    let t581 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t581);
    // 882: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t582 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t582);
    // 883: max r0.z, r0.z, l(3.30000013e-01)
    let t583 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t583);
    // 884: min r0.z, r0.z, l(1.00000000e+00)
    let t584 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t584);
    // 885: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t585 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.x = bitcast<i32>(t585);
    // 886: add r2.yzw, r18.xxyz, r24.xxyz
    let t586 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r24.xyz;
    r2i.y = bitcast<i32>(t586.x);
    r2i.z = bitcast<i32>(t586.y);
    r2i.w = bitcast<i32>(t586.z);
    // 887: mul_sat r2.yzw, r0.z, r2.yyzw
    let t587 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t587.x);
    r2i.z = bitcast<i32>(t587.y);
    r2i.w = bitcast<i32>(t587.z);
    // 888: mul r0.z, r20.x, r16.w
    let t588 = r20.x * bitcast<f32>(r16i.w);
    r0i.z = bitcast<i32>(t588);
    // 889: mul_sat r0.z, r2.x, r0.z
    let t589 = saturate(bitcast<f32>(r2i.x) * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t589);
    // 890: add r18.xyz, -r2.yzwy, r13.xyzx
    let t590 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z);
    r18i.x = bitcast<i32>(t590.x);
    r18i.y = bitcast<i32>(t590.y);
    r18i.z = bitcast<i32>(t590.z);
    // 891: mad r2.xyw, r0.z, r18.yzyx, r2.zwzy
    let t591 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.x)) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t591.x);
    r2i.y = bitcast<i32>(t591.y);
    r2i.w = bitcast<i32>(t591.z);
    // 892: ge r0.z, r2.x, r2.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 893: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 894: mov r18.xy, r2.yxyy
    let t592 = r2i.yx;
    r18i.x = t592.x;
    r18i.y = t592.y;
    // 895: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t593 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t593.x;
    r18i.w = t593.y;
    // 896: add r24.xy, r2.xyxx, -r18.xyxx
    let t594 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r24.x = t594.x;
    r24.y = t594.y;
    // 897: mov r24.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t595 = vec2<f32>(1.0, -1.0);
    r24.z = t595.x;
    r24.w = t595.y;
    // 898: mad r18.xyzw, r0.z, r24.xyzw, r18.xyzw
    let t596 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r24.xyzw + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t596.x);
    r18i.y = bitcast<i32>(t596.y);
    r18i.z = bitcast<i32>(t596.z);
    r18i.w = bitcast<i32>(t596.w);
    // 899: ge r0.z, r2.w, r18.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r18i.x));
    // 900: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 901: mov r2.xyz, r18.xywx
    let t597 = r18i.xyw;
    r2i.x = t597.x;
    r2i.y = t597.y;
    r2i.z = t597.z;
    // 902: mov r18.xyw, r2.wywx
    let t598 = r2i.wyx;
    r18i.x = t598.x;
    r18i.y = t598.y;
    r18i.w = t598.z;
    // 903: add r18.xyzw, -r2.xyzw, r18.xyzw
    let t599 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t599.x);
    r18i.y = bitcast<i32>(t599.y);
    r18i.z = bitcast<i32>(t599.z);
    r18i.w = bitcast<i32>(t599.w);
    // 904: mad r2.xyzw, r0.z, r18.xyzw, r2.xyzw
    let t600 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t600.x);
    r2i.y = bitcast<i32>(t600.y);
    r2i.z = bitcast<i32>(t600.z);
    r2i.w = bitcast<i32>(t600.w);
    // 905: min r0.z, r2.y, r2.w
    let t601 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t601);
    // 906: add r0.z, -r0.z, r2.x
    let t602 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t602);
    // 907: add r2.y, -r2.y, r2.w
    let t603 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t603);
    // 908: mad r2.w, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t604 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t604);
    // 909: div r2.y, r2.y, r2.w
    let t605 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t605);
    // 910: add r2.y, r2.y, r2.z
    let t606 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t606);
    // 911: add r2.z, r2.x, l(1.00000001e-10)
    let t607 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t607);
    // 912: div r0.z, r0.z, r2.z
    let t608 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.z);
    r0i.z = bitcast<i32>(t608);
    // 913: ge r2.z, r16.y, r16.z
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r16i.y) >= bitcast<f32>(r16i.z));
    // 914: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 915: add r2.w, -r16.z, r16.y
    let t609 = (-bitcast<f32>(r16i.z)) + bitcast<f32>(r16i.y);
    r2i.w = bitcast<i32>(t609);
    // 916: mad r2.z, r2.z, r2.w, r16.z
    let t610 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + bitcast<f32>(r16i.z);
    r2i.z = bitcast<i32>(t610);
    // 917: ge r2.w, r16.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), bitcast<f32>(r16i.x) >= bitcast<f32>(r2i.z));
    // 918: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 919: add r5.w, -r2.z, r16.x
    let t611 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r16i.x);
    r5i.w = bitcast<i32>(t611);
    // 920: mad r2.z, r2.w, r5.w, r2.z
    let t612 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t612);
    // 921: min r2.x, r2.x, r2.z
    let t613 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t613);
    // 922: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t614 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t614.x);
    r2i.z = bitcast<i32>(t614.y);
    r2i.w = bitcast<i32>(t614.z);
    // 923: frc r2.yzw, r2.yyzw
    let t615 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t615.x);
    r2i.z = bitcast<i32>(t615.y);
    r2i.w = bitcast<i32>(t615.z);
    // 924: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t616 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t616.x);
    r2i.z = bitcast<i32>(t616.y);
    r2i.w = bitcast<i32>(t616.z);
    // 925: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t617 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t617.x);
    r2i.z = bitcast<i32>(t617.y);
    r2i.w = bitcast<i32>(t617.z);
    // 926: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t618 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t618.x);
    r2i.z = bitcast<i32>(t618.y);
    r2i.w = bitcast<i32>(t618.z);
    // 927: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t619 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t619.x);
    r2i.z = bitcast<i32>(t619.y);
    r2i.w = bitcast<i32>(t619.z);
    // 928: min r0.z, r5.z, l(1.00000000e+00)
    let t620 = min(r5.z, 1.0);
    r0i.z = bitcast<i32>(t620);
    // 929: mul r5.z, r12.y, l(5.00000000e-01)
    r5.z = bitcast<f32>(r12i.y) * 0.5;
    // 930: max r5.z, r5.z, l(0.00000000e+00)
    r5.z = max(r5.z, 0.0);
    // 931: min r5.z, r5.z, l(5.00000000e-01)
    r5.z = min(r5.z, 0.5);
    // 932: mad_sat r5.w, r13.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t621 = saturate(bitcast<f32>(r13i.w) * -0.5 + 1.0);
    r5i.w = bitcast<i32>(t621);
    // 933: add r0.z, r0.z, -r5.w
    let t622 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t622);
    // 934: mad_sat r0.z, r5.z, r0.z, r5.w
    let t623 = saturate(r5.z * bitcast<f32>(r0i.z) + bitcast<f32>(r5i.w));
    r0i.z = bitcast<i32>(t623);
    // 935: mov_sat r12.y, r12.y
    let t624 = saturate(bitcast<f32>(r12i.y));
    r12i.y = bitcast<i32>(t624);
    // 936: mul r5.z, r12.y, r15.x
    r5.z = bitcast<f32>(r12i.y) * bitcast<f32>(r15i.x);
    // 937: max r0.z, r0.z, r5.z
    let t625 = max(bitcast<f32>(r0i.z), r5.z);
    r0i.z = bitcast<i32>(t625);
    // 938: mad r2.xyz, r2.x, r2.yzwy, -r19.xzwx
    let t626 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-r19.xzw);
    r2i.x = bitcast<i32>(t626.x);
    r2i.y = bitcast<i32>(t626.y);
    r2i.z = bitcast<i32>(t626.z);
    // 939: mad r2.xyz, r0.z, r2.xyzx, r19.xzwx
    let t627 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r19.xzw;
    r2i.x = bitcast<i32>(t627.x);
    r2i.y = bitcast<i32>(t627.y);
    r2i.z = bitcast<i32>(t627.z);
    // 940: mad r0.z, r15.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t628 = bitcast<f32>(r15i.w) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t628);
    // 941: add_sat r2.w, r14.w, l(2.00000003e-01)
    let t629 = saturate(bitcast<f32>(r14i.w) + 0.2);
    r2i.w = bitcast<i32>(t629);
    // 942: add r2.w, r0.z, r2.w
    let t630 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t630);
    // 943: mul r2.w, r2.w, l(-4.00000006e-01)
    let t631 = bitcast<f32>(r2i.w) * -0.4;
    r2i.w = bitcast<i32>(t631);
    // 944: add r0.z, r0.z, r0.z
    let t632 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t632);
    // 945: div r0.z, r2.w, r0.z
    let t633 = bitcast<f32>(r2i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t633);
    // 946: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t634 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t634);
    // 947: mul r0.z, r12.z, r0.z
    let t635 = r12.z * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t635);
    // 948: mul r0.z, r1.w, r0.z
    let t636 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t636);
    // 949: mul r0.z, r11.w, r0.z
    let t637 = bitcast<f32>(r11i.w) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t637);
    // 950: mul r0.z, r4.y, r0.z
    let t638 = r4.y * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t638);
    // 951: mul r1.w, r4.z, r0.z
    let t639 = bitcast<f32>(r4i.z) * bitcast<f32>(r0i.z);
    r1i.w = bitcast<i32>(t639);
    // 952: mad r12.xyz, r13.xyzx, r22.x, r10.x
    let t640 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), r13.z) * r22.xxx + r10.xxx;
    r12i.x = bitcast<i32>(t640.x);
    r12i.y = bitcast<i32>(t640.y);
    r12.z = t640.z;
    // 953: mad r8.xyz, r8.xyzx, r22.w, r10.y
    let t641 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * r22.www + r10.yyy;
    r8i.x = bitcast<i32>(t641.x);
    r8i.y = bitcast<i32>(t641.y);
    r8.z = t641.z;
    // 954: mul r8.xyz, r8.xyzx, r12.xyzx
    let t642 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r8i.x = bitcast<i32>(t642.x);
    r8i.y = bitcast<i32>(t642.y);
    r8.z = t642.z;
    // 955: mad r12.xyz, r17.xyzx, r7.w, r0.w
    let t643 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r7.www + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r12i.x = bitcast<i32>(t643.x);
    r12i.y = bitcast<i32>(t643.y);
    r12.z = t643.z;
    // 956: mul r8.xyz, r8.xyzx, r12.xyzx
    let t644 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z);
    r8i.x = bitcast<i32>(t644.x);
    r8i.y = bitcast<i32>(t644.y);
    r8.z = t644.z;
    // 957: mul r8.xyz, r21.xyzx, r8.xyzx
    let t645 = r21.xyz * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r8i.x = bitcast<i32>(t645.x);
    r8i.y = bitcast<i32>(t645.y);
    r8.z = t645.z;
    // 958: mad r2.xyz, r8.xyzx, r2.xyzx, r23.xyzx
    let t646 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r23.xyz;
    r2i.x = bitcast<i32>(t646.x);
    r2i.y = bitcast<i32>(t646.y);
    r2i.z = bitcast<i32>(t646.z);
    // 959: lt r0.w, l(5.00000000e-01), r1.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r1i.w));
    // 960: mad r0.z, r0.z, r4.z, l(-5.00000000e-01)
    let t647 = bitcast<f32>(r0i.z) * bitcast<f32>(r4i.z) + -0.5;
    r0i.z = bitcast<i32>(t647);
    // 961: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t648 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t648);
    // 962: add r8.xyz, -r20.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t649 = (-vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w))) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t649.x);
    r8i.y = bitcast<i32>(t649.y);
    r8.z = t649.z;
    // 963: mad r8.xyz, -r0.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t650 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t650.x);
    r8i.y = bitcast<i32>(t650.y);
    r8.z = t650.z;
    // 964: add r0.z, r1.w, r1.w
    let t651 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r0i.z = bitcast<i32>(t651);
    // 965: mul r12.xyz, r20.yzwy, r0.z
    let t652 = vec3<f32>(bitcast<f32>(r20i.y), bitcast<f32>(r20i.z), bitcast<f32>(r20i.w)) * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r12i.x = bitcast<i32>(t652.x);
    r12i.y = bitcast<i32>(t652.y);
    r12.z = t652.z;
    // 966: movc_sat r8.xyz, r0.w, r8.xyzx, r12.xyzx
    let t653 = saturate(select(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), r12.z), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z), (r0i.www != vec3<i32>(0i))));
    r8i.x = bitcast<i32>(t653.x);
    r8i.y = bitcast<i32>(t653.y);
    r8.z = t653.z;
    // 967: mad r2.xyz, r11.xyzx, r2.xyzx, r8.xyzx
    let t654 = r11.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z);
    r2i.x = bitcast<i32>(t654.x);
    r2i.y = bitcast<i32>(t654.y);
    r2i.z = bitcast<i32>(t654.z);
    // 968: add r2.xyz, r2.xyzx, r14.xyzx
    let t655 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r2i.x = bitcast<i32>(t655.x);
    r2i.y = bitcast<i32>(t655.y);
    r2i.z = bitcast<i32>(t655.z);
    // 969: min r0.z, r10.w, l(1.00000000e+00)
    let t656 = min(bitcast<f32>(r10i.w), 1.0);
    r0i.z = bitcast<i32>(t656);
    // 970: max r0.z, r0.z, l(9.80000019e-01)
    let t657 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t657);
    // 971: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t658 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2i.x = bitcast<i32>(t658.x);
    r2i.y = bitcast<i32>(t658.y);
    r2i.z = bitcast<i32>(t658.z);
    // 972: min r2.xyz, r0.z, r2.xyzx
    let t659 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t659.x);
    r2i.y = bitcast<i32>(t659.y);
    r2i.z = bitcast<i32>(t659.z);
    // 973: mad r3.xyz, r7.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t660 = r7.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t660.x;
    r3.y = t660.y;
    r3.z = t660.z;
    // 974: dp3 r0.z, r3.xyzx, r3.xyzx
    let t661 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t661);
    // 975: max r0.z, r0.z, l(1.17549435e-38)
    let t662 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t662);
    // 976: rsq r0.z, r0.z
    let t663 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t663);
    // 977: mul r3.xyz, r0.z, r3.xyzx
    let t664 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t664.x;
    r3.y = t664.y;
    r3.z = t664.z;
    // 978: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t665 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t665);
    // 979: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t666 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t666);
    // 980: add r3.xyz, r0.w, -cb0[7].xyzx
    let t667 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t667.x;
    r3.y = t667.y;
    r3.z = t667.z;
    // 981: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t668 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t668.x;
    r3.y = t668.y;
    r3.z = t668.z;
    // 982: mad r7.xyz, r9.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t669 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r7.x = t669.x;
    r7.y = t669.y;
    r7.z = t669.z;
    // 983: dp3 r0.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t670 = dot(r7.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t670);
    // 984: add r8.xyz, -r7.xyzx, r0.w
    let t671 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r8i.x = bitcast<i32>(t671.x);
    r8i.y = bitcast<i32>(t671.y);
    r8.z = t671.z;
    // 985: add_sat r7.xyz, r7.xyzx, -r8.xyzx
    let t672 = saturate(r7.xyz + (-vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), r8.z)));
    r7.x = t672.x;
    r7.y = t672.y;
    r7.z = t672.z;
    // 986: dp3 r0.w, v9.xyzx, r1.xyzx
    let t673 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t673);
    // 987: mad r1.x, cb4[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t674 = m.ext[15].z * 0.8 + 0.2;
    r1i.x = bitcast<i32>(t674);
    // 988: add r1.yzw, -r2.xxyz, cb4[14].xxyz
    let t675 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[14].xyz;
    r1i.y = bitcast<i32>(t675.x);
    r1i.z = bitcast<i32>(t675.y);
    r1i.w = bitcast<i32>(t675.z);
    // 989: mad r1.xyz, r1.x, r1.yzwy, r2.xyzx
    let t676 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t676.x);
    r1i.y = bitcast<i32>(t676.y);
    r1i.z = bitcast<i32>(t676.z);
    // 990: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t677 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t677.x);
    r1i.y = bitcast<i32>(t677.y);
    r1i.z = bitcast<i32>(t677.z);
    // 991: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t678 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1i.x = bitcast<i32>(t678.x);
    r1i.y = bitcast<i32>(t678.y);
    r1i.z = bitcast<i32>(t678.z);
    // 992: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t679 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t679);
    // 993: mul r0.z, r0.z, cb4[16].x
    let t680 = bitcast<f32>(r0i.z) * m.ext[16].x;
    r0i.z = bitcast<i32>(t680);
    // 994: mul r3.xyz, r3.xyzx, r0.z
    let t681 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3.x = t681.x;
    r3.y = t681.y;
    r3.z = t681.z;
    // 995: mul r3.xyz, r7.xyzx, r3.xyzx
    let t682 = r7.xyz * r3.xyz;
    r3.x = t682.x;
    r3.y = t682.y;
    r3.z = t682.z;
    // 996: max r0.z, r3.w, r0.w
    let t683 = max(r3.w, bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t683);
    // 997: add r0.z, r0.z, l(5.00000000e-01)
    let t684 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t684);
    // 998: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t685 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t685);
    // 999: mul r0.z, r0.z, r10.z
    let t686 = bitcast<f32>(r0i.z) * r10.z;
    r0i.z = bitcast<i32>(t686);
    // 1000: mad r2.xyz, r3.xyzx, r0.z, r2.xyzx
    let t687 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t687.x);
    r2i.y = bitcast<i32>(t687.y);
    r2i.z = bitcast<i32>(t687.z);
    // 1001: add r3.xyz, -r1.xyzx, r2.xyzx
    let t688 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t688.x;
    r3.y = t688.y;
    r3.z = t688.z;
    // 1002: mad r3.xyz, r12.w, r3.xyzx, r1.xyzx
    let t689 = r12.www * r3.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3.x = t689.x;
    r3.y = t689.y;
    r3.z = t689.z;
    // 1003: add r0.z, -r4.w, l(1.00000000e+00)
    let t690 = (-r4.w) + 1.0;
    r0i.z = bitcast<i32>(t690);
    // 1004: mul r0.z, r0.z, cb4[19].z
    let t691 = bitcast<f32>(r0i.z) * m.ext[19].z;
    r0i.z = bitcast<i32>(t691);
    // 1005: mul r0.z, r0.z, cb4[19].w
    let t692 = bitcast<f32>(r0i.z) * m.ext[19].w;
    r0i.z = bitcast<i32>(t692);
    // 1006: mul_sat r0.w, r0.z, l(4.00000000e+00)
    let t693 = saturate(bitcast<f32>(r0i.z) * 4.0);
    r0i.w = bitcast<i32>(t693);
    // 1007: mul r0.w, r0.w, cb4[18].x
    let t694 = bitcast<f32>(r0i.w) * m.ext[18].x;
    r0i.w = bitcast<i32>(t694);
    // 1008: add r3.xyz, -r2.xyzx, r3.xyzx
    let t695 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t695.x;
    r3.y = t695.y;
    r3.z = t695.z;
    // 1009: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t696 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t696.x);
    r2i.y = bitcast<i32>(t696.y);
    r2i.z = bitcast<i32>(t696.z);
    // 1010: mad r1.xyz, r4.x, r1.xyzx, -r2.xyzx
    let t697 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t697.x);
    r1i.y = bitcast<i32>(t697.y);
    r1i.z = bitcast<i32>(t697.z);
    // 1011: mad r1.xyz, r4.x, r1.xyzx, r2.xyzx
    let t698 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t698.x);
    r1i.y = bitcast<i32>(t698.y);
    r1i.z = bitcast<i32>(t698.z);
    // 1012: add r2.xyz, -r1.xyzx, r6.xyzx
    let t699 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + r6.xyz;
    r2i.x = bitcast<i32>(t699.x);
    r2i.y = bitcast<i32>(t699.y);
    r2i.z = bitcast<i32>(t699.z);
    // 1013: mad o0.xyz, cb4[15].x, r2.xyzx, r1.xyzx
    let t700 = m.ext[15].xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t700.x;
    o0.y = t700.y;
    o0.z = t700.z;
    // 1014: mad r1.xyzw, v5.xyzw, cb4[8].xyxy, cb4[8].zwzw
    let t701 = v5.xyzw * m.ext[8].xyxy + m.ext[8].zwzw;
    r1i.x = bitcast<i32>(t701.x);
    r1i.y = bitcast<i32>(t701.y);
    r1i.z = bitcast<i32>(t701.z);
    r1i.w = bitcast<i32>(t701.w);
    // 1015: add r1.zw, -r1.xxxy, r1.zzzw
    let t702 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r1i.z = bitcast<i32>(t702.x);
    r1i.w = bitcast<i32>(t702.y);
    // 1016: mad r1.xy, cb4[17].x, r1.zwzz, r1.xyxx
    let t703 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t703.x);
    r1i.y = bitcast<i32>(t703.y);
    // 1017: sample_indexable(texture2d) r2.xyz, r1.xyxx, t12.xyzw, s13
    let t704 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r2i.x = bitcast<i32>(t704.x);
    r2i.y = bitcast<i32>(t704.y);
    r2i.z = bitcast<i32>(t704.z);
    // 1018: sample_indexable(texture2d) r1.xyz, r1.xyxx, t13.xyzw, s14
    let t705 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t705.x);
    r1i.y = bitcast<i32>(t705.y);
    r1i.z = bitcast<i32>(t705.z);
    // 1019: round_ne r1.w, cb4[15].w
    let t706 = round(m.ext[15].w);
    r1i.w = bitcast<i32>(t706);
    // 1020: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t707 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x), bitcast<f32>(r1i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t707.x);
    r1i.y = bitcast<i32>(t707.y);
    r1i.z = bitcast<i32>(t707.z);
    // 1021: max r1.x, r1.x, r1.w
    let t708 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t708);
    // 1022: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t709 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t709);
    // 1023: round_ne r2.w, cb4[18].z
    let t710 = round(m.ext[18].z);
    r2i.w = bitcast<i32>(t710);
    // 1024: add r2.xyz, -r2.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t711 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r2i.x = bitcast<i32>(t711.x);
    r2i.y = bitcast<i32>(t711.y);
    r2i.z = bitcast<i32>(t711.z);
    // 1025: max r2.x, r2.x, r2.w
    let t712 = max(bitcast<f32>(r2i.x), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t712);
    // 1026: add_sat r2.x, r2.x, l(-1.00000000e+00)
    let t713 = saturate(bitcast<f32>(r2i.x) + -1.0);
    r2i.x = bitcast<i32>(t713);
    // 1027: min r1.yz, r1.yyzy, r2.yyzy
    let t714 = min(vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.y = bitcast<i32>(t714.x);
    r1i.z = bitcast<i32>(t714.y);
    // 1028: max r1.y, r1.y, r1.w
    let t715 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.w));
    r1i.y = bitcast<i32>(t715);
    // 1029: min r1.x, r1.x, r1.y
    let t716 = min(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.x = bitcast<i32>(t716);
    // 1030: max r1.y, r1.z, r2.w
    let t717 = max(bitcast<f32>(r1i.z), bitcast<f32>(r2i.w));
    r1i.y = bitcast<i32>(t717);
    // 1031: min r1.y, r2.x, r1.y
    let t718 = min(bitcast<f32>(r2i.x), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t718);
    // 1032: min r1.x, r1.y, r1.x
    let t719 = min(bitcast<f32>(r1i.y), bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t719);
    // 1033: round_ne r1.x, r1.x
    let t720 = round(bitcast<f32>(r1i.x));
    r1i.x = bitcast<i32>(t720);
    // 1034: mul r1.yz, r0.xxyx, cb0[22].xxyx
    let t721 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.y = bitcast<i32>(t721.x);
    r1i.z = bitcast<i32>(t721.y);
    // 1035: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1036: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t722 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t722);
    // 1037: movc r0.x, r0.x, r0.y, r1.z
    r0i.x = select(r1i.z, r0i.y, (r0i.x != i32(0i)));
    // 1038: mul r0.y, r1.y, l(2.50000000e-01)
    let t723 = bitcast<f32>(r1i.y) * 0.25;
    r0i.y = bitcast<i32>(t723);
    // 1039: ge r1.y, r0.y, -r0.y
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1040: frc r0.y, |r0.y|
    let t724 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t724);
    // 1041: movc r0.y, r1.y, r0.y, -r0.y
    let t725 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.y != i32(0i)));
    r0i.y = bitcast<i32>(t725);
    // 1042: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t726 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t726.x);
    r0i.y = bitcast<i32>(t726.y);
    // 1043: ge r1.y, r0.x, -r0.x
    r1i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1044: frc r0.x, |r0.x|
    let t727 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t727);
    // 1045: movc r0.x, r1.y, r0.x, -r0.x
    let t728 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.y != i32(0i)));
    r0i.x = bitcast<i32>(t728);
    // 1046: mul r0.x, r0.x, l(4.00000000e+00)
    let t729 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t729);
    // 1047: ftoi r0.xy, r0.xyxx
    let t730 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t730.x;
    r0i.y = t730.y;
    // 1048: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 1049: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 1050: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t731 = 0.0625 * ac_cloth_mix_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t731);
    // 1051: mul_sat r0.y, cb4[17].z, l(1.00001001e+00)
    let t732 = saturate(m.ext[17].z * 1.00001);
    r0i.y = bitcast<i32>(t732);
    // 1052: ge r0.y, r0.y, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= bitcast<f32>(r0i.x));
    // 1053: sample_l_indexable(texture2d) r1.y, r5.xyxx, t4.xwyz, s2, cb4[22].y
    let t733 = ac_sample_level(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.y = bitcast<i32>(t733);
    // 1054: sqrt r0.z, r0.z
    let t734 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t734);
    // 1055: add_sat r0.z, r0.z, cb4[17].w
    let t735 = saturate(bitcast<f32>(r0i.z) + m.ext[17].w);
    r0i.z = bitcast<i32>(t735);
    // 1056: mad r1.z, r15.z, l(-6.66666701e-02), l(1.00000000e+00)
    let t736 = bitcast<f32>(r15i.z) * -0.06666667 + 1.0;
    r1i.z = bitcast<i32>(t736);
    // 1057: max r1.z, r1.z, l(0.00000000e+00)
    let t737 = max(bitcast<f32>(r1i.z), 0.0);
    r1i.z = bitcast<i32>(t737);
    // 1058: mul r0.z, r0.z, r1.z
    let t738 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z);
    r0i.z = bitcast<i32>(t738);
    // 1059: mul r2.x, r0.z, l(1.00000005e-03)
    let t739 = bitcast<f32>(r0i.z) * 0.001;
    r2i.x = bitcast<i32>(t739);
    // 1060: mov r2.y, l(0)
    r2i.y = 0i;
    // 1061: add r3.xyzw, r2.xyyx, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + r5.xyxy;
    // 1062: sample_b_indexable(texture2d) r1.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t740 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.z = bitcast<i32>(t740);
    // 1063: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t741 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t741);
    // 1064: max r1.z, r1.w, r1.z
    let t742 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t742);
    // 1065: mad r3.xy, r0.z, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r5.xyxx
    let t743 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(0.001, 0.001) + r5.xy;
    r3.x = t743.x;
    r3.y = t743.y;
    // 1066: sample_b_indexable(texture2d) r1.w, r3.xyxx, t4.xyzw, s2, cb4[22].y
    let t744 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t744);
    // 1067: mov r2.zw, -r2.x
    let t745 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)));
    r2i.z = bitcast<i32>(t745.x);
    r2i.w = bitcast<i32>(t745.y);
    // 1068: add r3.xyzw, r2.xzwy, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + r5.xyxy;
    // 1069: sample_b_indexable(texture2d) r2.z, r3.xyxx, t4.xywz, s2, cb4[22].y
    let t746 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r2i.z = bitcast<i32>(t746);
    // 1070: max r1.w, r1.w, r2.z
    let t747 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t747);
    // 1071: max r1.z, r1.w, r1.z
    let t748 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t748);
    // 1072: sample_b_indexable(texture2d) r1.w, r3.zwzz, t4.xyzw, s2, cb4[22].y
    let t749 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r1i.w = bitcast<i32>(t749);
    // 1073: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r5.xyxy
    let t750 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r5.xyxy;
    r2i.x = bitcast<i32>(t750.x);
    r2i.y = bitcast<i32>(t750.y);
    r2i.z = bitcast<i32>(t750.z);
    r2i.w = bitcast<i32>(t750.w);
    // 1074: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s2, cb4[22].y
    let t751 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t751);
    // 1075: max r1.w, r1.w, r2.x
    let t752 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t752);
    // 1076: sample_b_indexable(texture2d) r2.x, r2.zwzz, t4.wxyz, s2, cb4[22].y
    let t753 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.x = bitcast<i32>(t753);
    // 1077: mad r2.yz, -r0.z, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), r5.xxyx
    let t754 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec2<f32>(0.001, 0.001) + r5.xy;
    r2i.y = bitcast<i32>(t754.x);
    r2i.z = bitcast<i32>(t754.y);
    // 1078: sample_b_indexable(texture2d) r2.y, r2.yzyy, t4.xwyz, s2, cb4[22].y
    let t755 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec4<f32>(1.0), m.ext[22].y).w;
    r2i.y = bitcast<i32>(t755);
    // 1079: max r2.x, r2.y, r2.x
    let t756 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x));
    r2i.x = bitcast<i32>(t756);
    // 1080: max r1.w, r1.w, r2.x
    let t757 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t757);
    // 1081: max r1.z, r1.w, r1.z
    let t758 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t758);
    // 1082: max r1.z, r1.y, r1.z
    let t759 = max(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t759);
    // 1083: add r1.z, r1.z, l(-3.00000012e-01)
    let t760 = bitcast<f32>(r1i.z) + -0.3;
    r1i.z = bitcast<i32>(t760);
    // 1084: mul_sat r1.z, r1.z, l(2.50000000e+00)
    let t761 = saturate(bitcast<f32>(r1i.z) * 2.5);
    r1i.z = bitcast<i32>(t761);
    // 1085: add r0.z, r0.z, r0.z
    let t762 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t762);
    // 1086: min r0.z, r0.z, l(1.00000000e+00)
    let t763 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t763);
    // 1087: add r1.z, -r1.y, r1.z
    let t764 = (-bitcast<f32>(r1i.y)) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t764);
    // 1088: mad r0.z, r0.z, r1.z, r1.y
    let t765 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.z) + bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t765);
    // 1089: add r0.z, -r12.w, r0.z
    let t766 = (-r12.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t766);
    // 1090: mad r0.z, r0.w, r0.z, r12.w
    let t767 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + r12.w;
    r0i.z = bitcast<i32>(t767);
    // 1091: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t768 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t768);
    // 1092: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1093: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t769 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t769.x;
    r0i.y = t769.y;
    // 1094: add r0.x, -r0.z, r0.x
    let t770 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t770);
    // 1095: mad r0.x, cb4[16].y, r0.x, r0.z
    let t771 = m.ext[16].y * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t771);
    // 1096: min r0.x, r0.x, r0.z
    let t772 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t772);
    // 1097: mul r0.x, r0.x, cb4[18].y
    let t773 = bitcast<f32>(r0i.x) * m.ext[18].y;
    r0i.x = bitcast<i32>(t773);
    // 1098: min r0.x, r0.x, r0.y
    let t774 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t774);
    // 1099: max r0.y, cb4[16].z, l(1.09999999e-02)
    let t775 = max(m.ext[16].z, 0.011);
    r0i.y = bitcast<i32>(t775);
    // 1100: min r0.y, r0.y, l(1.00000000e+00)
    let t776 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t776);
    // 1101: add r0.z, r0.x, l(-8.99999961e-03)
    let t777 = bitcast<f32>(r0i.x) + -0.009;
    r0i.z = bitcast<i32>(t777);
    // 1102: round_pi r0.z, r0.z
    let t778 = ceil(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t778);
    // 1103: min r0.x, r0.z, r0.x
    let t779 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t779);
    // 1104: mul r0.z, r0.x, r1.x
    let t780 = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t780);
    // 1105: mad r0.x, r1.x, r0.x, -r0.y
    let t781 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.x) + (-bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t781);
    // 1106: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1107: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1108: mov o0.w, r0.z
    let t782 = bitcast<f32>(r0i.z);
    o0.w = t782;
    // 1109: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_cloth_mix(i, front, ac_main_shadow(i));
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
const ac_cloth_mix_line_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_mix_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    var r18 = vec4<f32>(0.0);
    var r18i = vec4<i32>(0i);
    var r19 = vec4<f32>(0.0);
    var r19i = vec4<i32>(0i);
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
    r6i.x = bitcast<i32>(t106.x);
    r6.y = t106.y;
    r6.z = t106.z;
    // 205: dp3 r0.z, r6.xyzx, r6.xyzx
    let t107 = dot(vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z), vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z));
    r0i.z = bitcast<i32>(t107);
    // 206: rsq r0.z, r0.z
    let t108 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t108);
    // 207: mul r6.xyz, r0.z, r6.xyzx
    let t109 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z);
    r6i.x = bitcast<i32>(t109.x);
    r6.y = t109.y;
    r6.z = t109.z;
    // 208: eq r0.z, cb0[24].w, l(0.00000000e+00)
    r0i.z = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 209: movc r7.x, r0.z, r6.x, cb0[64].z
    r7i.x = select(bitcast<i32>(ac_view_col(0).z), r6i.x, (r0i.z != i32(0i)));
    // 210: movc r7.y, r0.z, r6.y, cb0[65].z
    r7.y = select(ac_view_col(1).z, r6.y, (r0i.z != i32(0i)));
    // 211: movc r7.z, r0.z, r6.z, cb0[66].z
    r7.z = select(ac_view_col(2).z, r6.z, (r0i.z != i32(0i)));
    // 212: dp3 r0.z, r3.xyzx, r7.xyzx
    let t110 = dot(r3.xyz, vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z));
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
    r6i.x = bitcast<i32>(t121.x);
    r6.y = t121.y;
    // 225: sample_indexable(texture2d) r8.xyz, r6.xyxx, t0.xywz, s3
    let t122 = ac_sample(alpha_mask_tex, 4u, vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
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
    r11 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec4<f32>(1.0), m.ext[22].y).xyzw;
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
    let t169 = ac_sample(over4_tex, 8u, vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec4<f32>(1.0)).xyz;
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
    let t193 = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec4<f32>(0.0)).xz;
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
    // 303: add r4.xyz, -r2.xyzx, cb3[1].xyzx
    let t196 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[1].xyz;
    r4i.x = bitcast<i32>(t196.x);
    r4i.y = bitcast<i32>(t196.y);
    r4i.z = bitcast<i32>(t196.z);
    // 304: movc r0.w, v12.x, l(0), cb3[1].w
    r0i.w = select(bitcast<i32>(m.ext[1].w), 0i, (select(0i, -1i, front) != i32(0i)));
    // 305: mad r2.xyz, r0.w, r4.xyzx, r2.xyzx
    let t197 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t197.x);
    r2i.y = bitcast<i32>(t197.y);
    r2i.z = bitcast<i32>(t197.z);
    // 306: add r3.xyz, -r2.xyzx, r3.xyzx
    let t198 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t198.x;
    r3.y = t198.y;
    r3.z = t198.z;
    // 307: mad r3.xyz, r0.x, r3.xyzx, r2.xyzx
    let t199 = r0.xxx * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t199.x;
    r3.y = t199.y;
    r3.z = t199.z;
    // 308: add_sat r0.xzw, r0.z, r3.xxyz
    let t200 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + r3.xyz);
    r0.x = t200.x;
    r0i.z = bitcast<i32>(t200.y);
    r0i.w = bitcast<i32>(t200.z);
    // 309: add r0.xzw, -r2.xxyz, r0.xxzw
    let t201 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t201.x;
    r0i.z = bitcast<i32>(t201.y);
    r0i.w = bitcast<i32>(t201.z);
    // 310: mad r0.xzw, r0.y, r0.xxzw, r2.xxyz
    let t202 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r0.x = t202.x;
    r0i.z = bitcast<i32>(t202.y);
    r0i.w = bitcast<i32>(t202.z);
    // 311: dp3 r2.x, r7.xyzx, r1.xyzx
    let t203 = dot(vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z), r1.xyz);
    r2i.x = bitcast<i32>(t203);
    // 312: mad_sat r2.y, r2.x, l(-3.49999994e-01), l(9.49999988e-01)
    let t204 = saturate(bitcast<f32>(r2i.x) * -0.35 + 0.95);
    r2i.y = bitcast<i32>(t204);
    // 313: add r2.x, -r2.x, l(1.00000000e+00)
    let t205 = (-bitcast<f32>(r2i.x)) + 1.0;
    r2i.x = bitcast<i32>(t205);
    // 314: max r2.x, r2.x, l(9.99999975e-05)
    let t206 = max(bitcast<f32>(r2i.x), 0.0001);
    r2i.x = bitcast<i32>(t206);
    // 315: mad r3.xyz, r0.xzwx, r2.y, -r0.xzwx
    let t207 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3.x = t207.x;
    r3.y = t207.y;
    r3.z = t207.z;
    // 316: mul r2.y, cb3[19].x, l(3.00000012e-01)
    let t208 = m.ext[19].x * 0.3;
    r2i.y = bitcast<i32>(t208);
    // 317: max r2.y, r2.y, cb3[21].w
    let t209 = max(bitcast<f32>(r2i.y), m.ext[21].w);
    r2i.y = bitcast<i32>(t209);
    // 318: mad r0.xzw, r2.y, r3.xxyz, r0.xxzw
    let t210 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * r3.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0.x = t210.x;
    r0i.z = bitcast<i32>(t210.y);
    r0i.w = bitcast<i32>(t210.z);
    // 319: dp3 r2.y, cb0[6].xyzx, cb0[6].xyzx
    let t211 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r2i.y = bitcast<i32>(t211);
    // 320: max r2.y, r2.y, l(1.17549435e-38)
    let t212 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t212);
    // 321: rsq r2.y, r2.y
    let t213 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t213);
    // 322: mad r3.xyz, cb0[6].xyzx, r2.y, r7.xyzx
    let t214 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z);
    r3.x = t214.x;
    r3.y = t214.y;
    r3.z = t214.z;
    // 323: dp3 r2.z, r3.xyzx, r3.xyzx
    let t215 = dot(r3.xyz, r3.xyz);
    r2i.z = bitcast<i32>(t215);
    // 324: max r2.z, r2.z, l(1.17549435e-38)
    let t216 = max(bitcast<f32>(r2i.z), 1.1754944e-38);
    r2i.z = bitcast<i32>(t216);
    // 325: rsq r2.z, r2.z
    let t217 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t217);
    // 326: mul r3.xyz, r2.z, r3.xyzx
    let t218 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r3.xyz;
    r3.x = t218.x;
    r3.y = t218.y;
    r3.z = t218.z;
    // 327: dp3 r2.z, r3.xyzx, r1.xyzx
    let t219 = dot(r3.xyz, r1.xyz);
    r2i.z = bitcast<i32>(t219);
    // 328: add r2.z, r2.z, l(-9.49999988e-01)
    let t220 = bitcast<f32>(r2i.z) + -0.95;
    r2i.z = bitcast<i32>(t220);
    // 329: mul_sat r2.z, r2.z, l(3.00000000e+00)
    let t221 = saturate(bitcast<f32>(r2i.z) * 3.0);
    r2i.z = bitcast<i32>(t221);
    // 330: mul r3.xyz, r2.y, cb0[6].xyzx
    let t222 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r3.x = t222.x;
    r3.y = t222.y;
    r3.z = t222.z;
    // 331: mad r4.xyz, cb0[6].xyzx, r2.y, -r7.xyzx
    let t223 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) + (-vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z));
    r4i.x = bitcast<i32>(t223.x);
    r4i.y = bitcast<i32>(t223.y);
    r4i.z = bitcast<i32>(t223.z);
    // 332: mad r5.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r7.xyzx
    let t224 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z);
    r5i.x = bitcast<i32>(t224.x);
    r5i.y = bitcast<i32>(t224.y);
    r5i.z = bitcast<i32>(t224.z);
    // 333: dp3 r2.y, r5.xyzx, r5.xyzx
    let t225 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r2i.y = bitcast<i32>(t225);
    // 334: max r2.y, r2.y, l(1.17549435e-38)
    let t226 = max(bitcast<f32>(r2i.y), 1.1754944e-38);
    r2i.y = bitcast<i32>(t226);
    // 335: rsq r2.y, r2.y
    let t227 = inverseSqrt(bitcast<f32>(r2i.y));
    r2i.y = bitcast<i32>(t227);
    // 336: mul r5.xyz, r2.y, r5.xyzx
    let t228 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t228.x);
    r5i.y = bitcast<i32>(t228.y);
    r5i.z = bitcast<i32>(t228.z);
    // 337: dp3 r2.y, r5.xyzx, r1.xyzx
    let t229 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), r1.xyz);
    r2i.y = bitcast<i32>(t229);
    // 338: mad_sat r2.y, r2.y, l(-3.00000012e-01), l(1.50000006e-01)
    let t230 = saturate(bitcast<f32>(r2i.y) * -0.3 + 0.15);
    r2i.y = bitcast<i32>(t230);
    // 339: max r2.y, r2.y, r2.z
    let t231 = max(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.y = bitcast<i32>(t231);
    // 340: mad r5.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t232 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r5i.x = bitcast<i32>(t232.x);
    r5i.y = bitcast<i32>(t232.y);
    r5i.z = bitcast<i32>(t232.z);
    // 341: mul r5.xyz, r2.y, r5.xyzx
    let t233 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t233.x);
    r5i.y = bitcast<i32>(t233.y);
    r5i.z = bitcast<i32>(t233.z);
    // 342: sample_indexable(texture2d) r2.y, r6.xyxx, t3.xyzw, s6
    let t234 = ac_sample(detail_tex, 2u, vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec4<f32>(0.0)).y;
    r2i.y = bitcast<i32>(t234);
    // 343: add r2.yz, -r2.y, l(0.00000000e+00, 1.00000000e+00, 8.00000012e-01, 0.00000000e+00)
    let t235 = (-vec2<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec2<f32>(1.0, 0.8);
    r2i.y = bitcast<i32>(t235.x);
    r2i.z = bitcast<i32>(t235.y);
    // 344: mul r2.z, r2.z, l(1.66666663e+00)
    let t236 = bitcast<f32>(r2i.z) * 1.6666666;
    r2i.z = bitcast<i32>(t236);
    // 345: add r2.y, -r2.y, l(1.00000000e+00)
    let t237 = (-bitcast<f32>(r2i.y)) + 1.0;
    r2i.y = bitcast<i32>(t237);
    // 346: mul r5.xyz, r2.z, r5.xyzx
    let t238 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t238.x);
    r5i.y = bitcast<i32>(t238.y);
    r5i.z = bitcast<i32>(t238.z);
    // 347: mad_sat r0.xzw, cb3[21].w, r5.xxyz, r0.xxzw
    let t239 = saturate(m.ext[21].www * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0.x = t239.x;
    r0i.z = bitcast<i32>(t239.y);
    r0i.w = bitcast<i32>(t239.z);
    // 348: ge r2.z, r0.z, r0.w
    r2i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.w));
    // 349: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 350: mov r5.xy, r0.wzww
    let t240 = r0i.wz;
    r5i.x = t240.x;
    r5i.y = t240.y;
    // 351: add r8.xy, r0.zwzz, -r5.xyxx
    let t241 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + (-vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)));
    r8i.x = bitcast<i32>(t241.x);
    r8i.y = bitcast<i32>(t241.y);
    // 352: mov r5.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t242 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r5i.z = t242.x;
    r5i.w = t242.y;
    // 353: mov r8.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t243 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r8i.z = t243.x;
    r8i.w = t243.y;
    // 354: mad r5.xyzw, r2.z, r8.xywz, r5.xywz
    let t244 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.w), bitcast<f32>(r8i.z)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.w), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t244.x);
    r5i.y = bitcast<i32>(t244.y);
    r5i.z = bitcast<i32>(t244.z);
    r5i.w = bitcast<i32>(t244.w);
    // 355: ge r2.z, r0.x, r5.x
    r2i.z = select(i32(0i), i32(-1i), r0.x >= bitcast<f32>(r5i.x));
    // 356: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 357: mov r8.z, r5.w
    r8i.z = r5i.w;
    // 358: mov r5.w, r0.x
    r5i.w = bitcast<i32>(r0.x);
    // 359: mov r8.xyw, r5.wywx
    let t245 = r5i.wyx;
    r8i.x = t245.x;
    r8i.y = t245.y;
    r8i.w = t245.z;
    // 360: add r8.xyzw, -r5.xyzw, r8.xyzw
    let t246 = (-vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t246.x);
    r8i.y = bitcast<i32>(t246.y);
    r8i.z = bitcast<i32>(t246.z);
    r8i.w = bitcast<i32>(t246.w);
    // 361: mad r5.xyzw, r2.z, r8.xyzw, r5.xyzw
    let t247 = vec4<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w));
    r5i.x = bitcast<i32>(t247.x);
    r5i.y = bitcast<i32>(t247.y);
    r5i.z = bitcast<i32>(t247.z);
    r5i.w = bitcast<i32>(t247.w);
    // 362: min r2.z, r5.y, r5.w
    let t248 = min(bitcast<f32>(r5i.y), bitcast<f32>(r5i.w));
    r2i.z = bitcast<i32>(t248);
    // 363: add r2.z, -r2.z, r5.x
    let t249 = (-bitcast<f32>(r2i.z)) + bitcast<f32>(r5i.x);
    r2i.z = bitcast<i32>(t249);
    // 364: mad r3.w, r2.z, l(6.00000000e+00), l(1.00000001e-10)
    let t250 = bitcast<f32>(r2i.z) * 6.0 + 1.0e-10;
    r3i.w = bitcast<i32>(t250);
    // 365: add r4.w, -r5.y, r5.w
    let t251 = (-bitcast<f32>(r5i.y)) + bitcast<f32>(r5i.w);
    r4i.w = bitcast<i32>(t251);
    // 366: div r3.w, r4.w, r3.w
    let t252 = bitcast<f32>(r4i.w) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t252);
    // 367: add r3.w, r3.w, r5.z
    let t253 = bitcast<f32>(r3i.w) + bitcast<f32>(r5i.z);
    r3i.w = bitcast<i32>(t253);
    // 368: add r5.yzw, |r3.w|, l(0.00000000e+00, 9.90000010e-01, 6.56666696e-01, 3.23333353e-01)
    let t254 = abs(vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r5i.y = bitcast<i32>(t254.x);
    r5i.z = bitcast<i32>(t254.y);
    r5i.w = bitcast<i32>(t254.z);
    // 369: frc r5.yzw, r5.yyzw
    let t255 = fract(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)));
    r5i.y = bitcast<i32>(t255.x);
    r5i.z = bitcast<i32>(t255.y);
    r5i.w = bitcast<i32>(t255.z);
    // 370: mad r5.yzw, r5.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t256 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r5i.y = bitcast<i32>(t256.x);
    r5i.z = bitcast<i32>(t256.y);
    r5i.w = bitcast<i32>(t256.z);
    // 371: add_sat r5.yzw, |r5.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t257 = saturate(abs(vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r5i.y = bitcast<i32>(t257.x);
    r5i.z = bitcast<i32>(t257.y);
    r5i.w = bitcast<i32>(t257.z);
    // 372: add r5.yzw, r5.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t258 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.y = bitcast<i32>(t258.x);
    r5i.z = bitcast<i32>(t258.y);
    r5i.w = bitcast<i32>(t258.z);
    // 373: add r3.w, r5.x, l(1.00000001e-10)
    let t259 = bitcast<f32>(r5i.x) + 1.0e-10;
    r3i.w = bitcast<i32>(t259);
    // 374: div r2.z, r2.z, r3.w
    let t260 = bitcast<f32>(r2i.z) / bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t260);
    // 375: mad r3.w, r2.z, l(5.00000000e-01), l(5.00000000e-01)
    let t261 = bitcast<f32>(r2i.z) * 0.5 + 0.5;
    r3i.w = bitcast<i32>(t261);
    // 376: add_sat r2.z, r2.z, r2.z
    let t262 = saturate(bitcast<f32>(r2i.z) + bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t262);
    // 377: mul r4.w, r5.x, l(5.00000000e+01)
    let t263 = bitcast<f32>(r5i.x) * 50.0;
    r4i.w = bitcast<i32>(t263);
    // 378: mad r5.x, r5.x, l(-4.00000006e-01), l(1.20000005e+00)
    let t264 = bitcast<f32>(r5i.x) * -0.4 + 1.2;
    r5i.x = bitcast<i32>(t264);
    // 379: min r4.w, r4.w, l(1.00000000e+00)
    let t265 = min(bitcast<f32>(r4i.w), 1.0);
    r4i.w = bitcast<i32>(t265);
    // 380: mul r3.w, r3.w, r4.w
    let t266 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t266);
    // 381: mul_sat r3.w, r5.x, r3.w
    let t267 = saturate(bitcast<f32>(r5i.x) * bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t267);
    // 382: mad r5.xyz, r3.w, r5.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t268 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), bitcast<f32>(r5i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t268.x);
    r5i.y = bitcast<i32>(t268.y);
    r5i.z = bitcast<i32>(t268.z);
    // 383: mad r5.xyz, r5.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t269 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r5i.x = bitcast<i32>(t269.x);
    r5i.y = bitcast<i32>(t269.y);
    r5i.z = bitcast<i32>(t269.z);
    // 384: mad r5.xyz, r2.z, r5.xyzx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t270 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r5i.x = bitcast<i32>(t270.x);
    r5i.y = bitcast<i32>(t270.y);
    r5i.z = bitcast<i32>(t270.z);
    // 385: dp3 r2.z, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t271 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r2i.z = bitcast<i32>(t271);
    // 386: add r8.xyz, -r5.xyzx, r2.z
    let t272 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r8i.x = bitcast<i32>(t272.x);
    r8i.y = bitcast<i32>(t272.y);
    r8i.z = bitcast<i32>(t272.z);
    // 387: mad r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t273 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r8i.x = bitcast<i32>(t273.x);
    r8i.y = bitcast<i32>(t273.y);
    r8i.z = bitcast<i32>(t273.z);
    // 388: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t274 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t274.x);
    r8i.y = bitcast<i32>(t274.y);
    r8i.z = bitcast<i32>(t274.z);
    // 389: add r9.xyz, r7.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t275 = vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z) + vec3<f32>(0.0, 0.36, -0.03);
    r9i.x = bitcast<i32>(t275.x);
    r9i.y = bitcast<i32>(t275.y);
    r9i.z = bitcast<i32>(t275.z);
    // 390: dp3 r2.z, r9.xyzx, r9.xyzx
    let t276 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r2i.z = bitcast<i32>(t276);
    // 391: rsq r2.z, r2.z
    let t277 = inverseSqrt(bitcast<f32>(r2i.z));
    r2i.z = bitcast<i32>(t277);
    // 392: mul r9.xyz, r2.z, r9.xyzx
    let t278 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t278.x);
    r9i.y = bitcast<i32>(t278.y);
    r9i.z = bitcast<i32>(t278.z);
    // 393: dp3 r2.z, r9.xyzx, r1.xyzx
    let t279 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), r1.xyz);
    r2i.z = bitcast<i32>(t279);
    // 394: add r2.z, r2.z, l(1.00000000e+00)
    let t280 = bitcast<f32>(r2i.z) + 1.0;
    r2i.z = bitcast<i32>(t280);
    // 395: mad_sat r9.y, r2.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t281 = saturate(bitcast<f32>(r2i.z) * -0.5 + 1.0);
    r9i.y = bitcast<i32>(t281);
    // 396: mul r2.z, r9.y, l(5.00000000e-01)
    let t282 = bitcast<f32>(r9i.y) * 0.5;
    r2i.z = bitcast<i32>(t282);
    // 397: mad r8.xyz, r2.z, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t283 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t283.x);
    r8i.y = bitcast<i32>(t283.y);
    r8i.z = bitcast<i32>(t283.z);
    // 398: mul r0.xzw, r0.xxzw, r8.xxyz
    let t284 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r0.x = t284.x;
    r0i.z = bitcast<i32>(t284.y);
    r0i.w = bitcast<i32>(t284.z);
    // 399: mad r0.xzw, r0.xxzw, l(9.80000019e-01, 0.00000000e+00, 9.80000019e-01, 9.80000019e-01), l(9.99999978e-03, 0.00000000e+00, 9.99999978e-03, 9.99999978e-03)
    let t285 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r0.x = t285.x;
    r0i.z = bitcast<i32>(t285.y);
    r0i.w = bitcast<i32>(t285.z);
    // 400: add r2.z, r0.z, r0.x
    let t286 = bitcast<f32>(r0i.z) + r0.x;
    r2i.z = bitcast<i32>(t286);
    // 401: add r2.z, r0.w, r2.z
    let t287 = bitcast<f32>(r0i.w) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t287);
    // 402: mad r8.xyz, r2.z, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t288 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t288.x);
    r8i.y = bitcast<i32>(t288.y);
    r8i.z = bitcast<i32>(t288.z);
    // 403: sample_c_lz_indexable(texture2d) r2.z, v3.xyxx, t14.x, s0, v3.z
    let t289 = ac_shadow;
    r2i.z = bitcast<i32>(t289);
    // 404: add r3.w, -cb2[27].x, l(1.00000000e+00)
    let t290 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r3i.w = bitcast<i32>(t290);
    // 405: mad r2.z, r2.z, cb2[27].x, r3.w
    let t291 = bitcast<f32>(r2i.z) * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t291);
    // 406: ge r3.w, l(0.00000000e+00), v3.z
    r3i.w = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 407: ge r4.w, v3.z, l(1.00000000e+00)
    r4i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 408: or r3.w, r3.w, r4.w
    r3i.w = r3i.w | r4i.w;
    // 409: movc r2.z, r3.w, l(1.00000000e+00), r2.z
    r2i.z = select(r2i.z, bitcast<i32>(1.0), (r3i.w != i32(0i)));
    // 410: mul r2.z, r2.z, cb1[11].z
    let t292 = bitcast<f32>(r2i.z) * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    r2i.z = bitcast<i32>(t292);
    // 411: dp3 r3.w, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t293 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r3i.w = bitcast<i32>(t293);
    // 412: mul_sat r3.w, r3.w, l(1.00000000e+01)
    let t294 = saturate(bitcast<f32>(r3i.w) * 10.0);
    r3i.w = bitcast<i32>(t294);
    // 413: mad r4.w, r3.w, l(-2.00000000e+00), l(3.00000000e+00)
    let t295 = bitcast<f32>(r3i.w) * -2.0 + 3.0;
    r4i.w = bitcast<i32>(t295);
    // 414: mul r3.w, r3.w, r3.w
    let t296 = bitcast<f32>(r3i.w) * bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t296);
    // 415: mul r3.w, r3.w, r4.w
    let t297 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.w);
    r3i.w = bitcast<i32>(t297);
    // 416: min r3.w, r3.w, l(1.00000000e+00)
    let t298 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t298);
    // 417: mad r4.xyz, r3.w, r4.xyzx, r7.xyzx
    let t299 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z);
    r4i.x = bitcast<i32>(t299.x);
    r4i.y = bitcast<i32>(t299.y);
    r4i.z = bitcast<i32>(t299.z);
    // 418: dp3 r3.w, r4.xyzx, r1.xyzx
    let t300 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), r1.xyz);
    r3i.w = bitcast<i32>(t300);
    // 419: mov_sat r4.x, r3.w
    let t301 = saturate(bitcast<f32>(r3i.w));
    r4i.x = bitcast<i32>(t301);
    // 420: max r4.y, cb3[23].z, l(1.00000005e-03)
    let t302 = max(m.ext[23].z, 0.001);
    r4i.y = bitcast<i32>(t302);
    // 421: min r4.y, r4.y, l(1.00000000e+00)
    let t303 = min(bitcast<f32>(r4i.y), 1.0);
    r4i.y = bitcast<i32>(t303);
    // 422: mul r4.z, r2.y, r4.y
    let t304 = bitcast<f32>(r2i.y) * bitcast<f32>(r4i.y);
    r4i.z = bitcast<i32>(t304);
    // 423: mad_sat r2.y, -r2.y, r4.y, l(1.00000000e+00)
    let t305 = saturate((-bitcast<f32>(r2i.y)) * bitcast<f32>(r4i.y) + 1.0);
    r2i.y = bitcast<i32>(t305);
    // 424: mul r4.y, r4.z, cb3[10].z
    let t306 = bitcast<f32>(r4i.z) * m.ext[10].z;
    r4i.y = bitcast<i32>(t306);
    // 425: mov_sat r4.y, r4.y
    let t307 = saturate(bitcast<f32>(r4i.y));
    r4i.y = bitcast<i32>(t307);
    // 426: add r4.y, -r4.y, l(1.00000000e+00)
    let t308 = (-bitcast<f32>(r4i.y)) + 1.0;
    r4i.y = bitcast<i32>(t308);
    // 427: mul r4.x, r4.y, r4.x
    let t309 = bitcast<f32>(r4i.y) * bitcast<f32>(r4i.x);
    r4i.x = bitcast<i32>(t309);
    // 428: mul r4.x, r4.x, l(9.52381015e-01)
    let t310 = bitcast<f32>(r4i.x) * 0.952381;
    r4i.x = bitcast<i32>(t310);
    // 429: sample_indexable(texture2d) r4.x, r4.x, t11.yxzw, s12
    let t311 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)), 0.0).y;
    r4i.x = bitcast<i32>(t311);
    // 430: add r4.w, -r4.x, l(1.00000000e+00)
    let t312 = (-bitcast<f32>(r4i.x)) + 1.0;
    r4i.w = bitcast<i32>(t312);
    // 431: mul_sat r2.z, r2.z, r4.w
    let t313 = saturate(bitcast<f32>(r2i.z) * bitcast<f32>(r4i.w));
    r2i.z = bitcast<i32>(t313);
    // 432: mad r4.w, r2.z, l(6.99999988e-01), l(3.00000012e-01)
    let t314 = bitcast<f32>(r2i.z) * 0.7 + 0.3;
    r4i.w = bitcast<i32>(t314);
    // 433: add r6.zw, r2.z, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t315 = vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) + vec2<f32>(-0.7, -0.3);
    r6.z = t315.x;
    r6.w = t315.y;
    // 434: mul_sat r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t316 = saturate(r6.zw * vec2<f32>(-2.5000002, 2.5000002));
    r6.z = t316.x;
    r6.w = t316.y;
    // 435: max r2.z, cb0[7].y, cb0[7].x
    let t317 = max(ac_light_color().y, ac_light_color().x);
    r2i.z = bitcast<i32>(t317);
    // 436: max r2.z, r2.z, cb0[7].z
    let t318 = max(bitcast<f32>(r2i.z), ac_light_color().z);
    r2i.z = bitcast<i32>(t318);
    // 437: add r2.z, r2.z, l(1.00000001e-07)
    let t319 = bitcast<f32>(r2i.z) + 1.0e-7;
    r2i.z = bitcast<i32>(t319);
    // 438: div r10.xyz, cb0[7].xyzx, r2.z
    let t320 = ac_light_color().xyz / vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z));
    r10.x = t320.x;
    r10.y = t320.y;
    r10.z = t320.z;
    // 439: max r2.z, r2.z, l(0.00000000e+00)
    let t321 = max(bitcast<f32>(r2i.z), 0.0);
    r2i.z = bitcast<i32>(t321);
    // 440: max r11.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t322 = max(r10.xyz, vec3<f32>(0.01, 0.01, 0.01));
    r11.x = t322.x;
    r11.y = t322.y;
    r11.z = t322.z;
    // 441: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t323 = min(r11.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r11.x = t323.x;
    r11.y = t323.y;
    r11.z = t323.z;
    // 442: ge r5.w, r11.y, r11.z
    r5i.w = select(i32(0i), i32(-1i), r11.y >= r11.z);
    // 443: and r5.w, r5.w, l(1065353216)
    r5i.w = r5i.w & 1065353216i;
    // 444: add r9.zw, -r11.zzzy, r11.yyyz
    let t324 = (-r11.zy) + r11.yz;
    r9i.z = bitcast<i32>(t324.x);
    r9.w = t324.y;
    // 445: mad r12.xy, r5.w, r9.zwzz, r11.zyzz
    let t325 = vec2<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * vec2<f32>(bitcast<f32>(r9i.z), r9.w) + r11.zy;
    r12.x = t325.x;
    r12.y = t325.y;
    // 446: ge r5.w, r11.x, r12.x
    r5i.w = select(i32(0i), i32(-1i), r11.x >= r12.x);
    // 447: and r5.w, r5.w, l(1065353216)
    r5i.w = r5i.w & 1065353216i;
    // 448: mov r12.z, r11.x
    r12.z = r11.x;
    // 449: add r13.xyz, -r12.xyzx, r12.zyxz
    let t326 = (-r12.xyz) + r12.zyx;
    r13.x = t326.x;
    r13.y = t326.y;
    r13.z = t326.z;
    // 450: mad r12.xyz, r5.w, r13.xyzx, r12.xyzx
    let t327 = vec3<f32>(bitcast<f32>(r5i.w), bitcast<f32>(r5i.w), bitcast<f32>(r5i.w)) * r13.xyz + r12.xyz;
    r12.x = t327.x;
    r12.y = t327.y;
    r12.z = t327.z;
    // 451: min r5.w, r12.y, r12.z
    let t328 = min(r12.y, r12.z);
    r5i.w = bitcast<i32>(t328);
    // 452: add r5.w, -r5.w, r12.x
    let t329 = (-bitcast<f32>(r5i.w)) + r12.x;
    r5i.w = bitcast<i32>(t329);
    // 453: add r7.w, r12.x, l(1.00000001e-10)
    r7.w = r12.x + 1.0e-10;
    // 454: div r5.w, r5.w, r7.w
    let t330 = bitcast<f32>(r5i.w) / r7.w;
    r5i.w = bitcast<i32>(t330);
    // 455: mad r7.w, r5.w, l(2.50000000e-01), l(1.00000000e+00)
    r7.w = bitcast<f32>(r5i.w) * 0.25 + 1.0;
    // 456: mov_sat r5.w, r5.w
    let t331 = saturate(bitcast<f32>(r5i.w));
    r5i.w = bitcast<i32>(t331);
    // 457: dp3 r8.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t332 = dot(r11.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r8i.w = bitcast<i32>(t332);
    // 458: mad r8.w, r8.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t333 = bitcast<f32>(r8i.w) * -0.3 + 0.3;
    r8i.w = bitcast<i32>(t333);
    // 459: max r8.w, r2.z, r8.w
    let t334 = max(bitcast<f32>(r2i.z), bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t334);
    // 460: mul r11.xyz, r8.w, r11.xyzx
    let t335 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r11.xyz;
    r11.x = t335.x;
    r11.y = t335.y;
    r11.z = t335.z;
    // 461: mul r11.xyz, r7.w, r11.xyzx
    let t336 = r7.www * r11.xyz;
    r11.x = t336.x;
    r11.y = t336.y;
    r11.z = t336.z;
    // 462: log r12.xyz, r11.xyzx
    let t337 = log2(r11.xyz);
    r12.x = t337.x;
    r12.y = t337.y;
    r12.z = t337.z;
    // 463: mov_sat r11.xyz, r11.xyzx
    let t338 = saturate(r11.xyz);
    r11.x = t338.x;
    r11.y = t338.y;
    r11.z = t338.z;
    // 464: mul r13.xyz, r12.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t339 = r12.xyz * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t339.x;
    r13.y = t339.y;
    r13.z = t339.z;
    // 465: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t340 = max(r12.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r12.x = t340.x;
    r12.y = t340.y;
    r12.z = t340.z;
    // 466: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t341 = min(r12.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r12.x = t341.x;
    r12.y = t341.y;
    r12.z = t341.z;
    // 467: add r12.xyz, r11.xyzx, r12.xyzx
    let t342 = r11.xyz + r12.xyz;
    r12.x = t342.x;
    r12.y = t342.y;
    r12.z = t342.z;
    // 468: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t343 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t343.x;
    r13.y = t343.y;
    r13.z = t343.z;
    // 469: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t344 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t344.x;
    r13.y = t344.y;
    r13.z = t344.z;
    // 470: add r11.xyz, r11.xyzx, r13.xyzx
    let t345 = r11.xyz + r13.xyz;
    r11.x = t345.x;
    r11.y = t345.y;
    r11.z = t345.z;
    // 471: dp3 r7.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r11.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 472: mad r7.w, r7.w, l(8.00000012e-01), l(2.00000003e-01)
    r7.w = r7.w * 0.8 + 0.2;
    // 473: mul r4.w, r4.w, r7.w
    let t346 = bitcast<f32>(r4i.w) * r7.w;
    r4i.w = bitcast<i32>(t346);
    // 474: min r9.zw, r4.w, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+01)
    let t347 = min(vec2<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)), vec2<f32>(1.0, 10.0));
    r9i.z = bitcast<i32>(t347.x);
    r9.w = t347.y;
    // 475: add r4.w, r9.w, l(-1.00000000e+00)
    let t348 = r9.w + -1.0;
    r4i.w = bitcast<i32>(t348);
    // 476: mul r4.w, r4.w, l(1.11111112e-01)
    let t349 = bitcast<f32>(r4i.w) * 0.11111111;
    r4i.w = bitcast<i32>(t349);
    // 477: max r4.w, r4.w, l(0.00000000e+00)
    let t350 = max(bitcast<f32>(r4i.w), 0.0);
    r4i.w = bitcast<i32>(t350);
    // 478: mad r13.xyzw, r9.z, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r13 = vec4<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 479: add r14.xyz, -r13.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t351 = (-r13.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r14.x = t351.x;
    r14.y = t351.y;
    r14.z = t351.z;
    // 480: mad r13.xyz, r4.w, r14.xyzx, r13.xyzx
    let t352 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r14.xyz + r13.xyz;
    r13.x = t352.x;
    r13.y = t352.y;
    r13.z = t352.z;
    // 481: add r13.xyz, r8.y, r13.xyzx
    let t353 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r13.xyz;
    r13.x = t353.x;
    r13.y = t353.y;
    r13.z = t353.z;
    // 482: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t354 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t354.x;
    r13.y = t354.y;
    r13.z = t354.z;
    // 483: mad r14.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t355 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r1.xyz;
    r14.x = t355.x;
    r14.y = t355.y;
    r14.z = t355.z;
    // 484: dp3 r4.w, r14.xyzx, r14.xyzx
    let t356 = dot(r14.xyz, r14.xyz);
    r4i.w = bitcast<i32>(t356);
    // 485: max r4.w, r4.w, l(1.17549435e-38)
    let t357 = max(bitcast<f32>(r4i.w), 1.1754944e-38);
    r4i.w = bitcast<i32>(t357);
    // 486: rsq r4.w, r4.w
    let t358 = inverseSqrt(bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t358);
    // 487: mul r14.xyz, r4.w, r14.xyzx
    let t359 = vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) * r14.xyz;
    r14.x = t359.x;
    r14.y = t359.y;
    r14.z = t359.z;
    // 488: dp3 r4.w, r3.xyzx, r14.xyzx
    let t360 = dot(r3.xyz, r14.xyz);
    r4i.w = bitcast<i32>(t360);
    // 489: mad r3.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t361 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r3.x = t361.x;
    r3.y = t361.y;
    r3.z = t361.z;
    // 490: max r3.xyz, r3.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t362 = max(r3.xyz, vec3<f32>(-0.15, -0.15, -0.15));
    r3.x = t362.x;
    r3.y = t362.y;
    r3.z = t362.z;
    // 491: min r3.xyz, r3.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t363 = min(r3.xyz, vec3<f32>(0.15, 0.15, 0.15));
    r3.x = t363.x;
    r3.y = t363.y;
    r3.z = t363.z;
    // 492: add r3.xyz, r3.xyzx, r7.xyzx
    let t364 = r3.xyz + vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z);
    r3.x = t364.x;
    r3.y = t364.y;
    r3.z = t364.z;
    // 493: add r4.w, r4.w, l(3.00000000e+00)
    let t365 = bitcast<f32>(r4i.w) + 3.0;
    r4i.w = bitcast<i32>(t365);
    // 494: mul_sat r4.w, r4.w, l(2.50000000e-01)
    let t366 = saturate(bitcast<f32>(r4i.w) * 0.25);
    r4i.w = bitcast<i32>(t366);
    // 495: mad r14.xyz, r11.xyzx, r4.w, -r13.xyzx
    let t367 = r11.xyz * vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w)) + (-r13.xyz);
    r14.x = t367.x;
    r14.y = t367.y;
    r14.z = t367.z;
    // 496: mad r14.xyz, r9.z, r14.xyzx, r13.xyzx
    let t368 = vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * r14.xyz + r13.xyz;
    r14.x = t368.x;
    r14.y = t368.y;
    r14.z = t368.z;
    // 497: mov_sat r15.xyz, r14.xyzx
    let t369 = saturate(r14.xyz);
    r15.x = t369.x;
    r15.y = t369.y;
    r15.z = t369.z;
    // 498: add r14.xyz, r14.xyzx, -r15.xyzx
    let t370 = r14.xyz + (-r15.xyz);
    r14.x = t370.x;
    r14.y = t370.y;
    r14.z = t370.z;
    // 499: add r16.xyz, -r15.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t371 = (-r15.xyz) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r16.x = t371.x;
    r16.y = t371.y;
    r16.z = t371.z;
    // 500: mad_sat r16.xyz, r0.y, r16.xyzx, r15.xyzx
    let t372 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r16.xyz + r15.xyz);
    r16.x = t372.x;
    r16.y = t372.y;
    r16.z = t372.z;
    // 501: dp3 r0.y, r16.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t373 = dot(r16.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t373);
    // 502: add r17.xyz, -r16.xyzx, r0.y
    let t374 = (-r16.xyz) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r17.x = t374.x;
    r17.y = t374.y;
    r17.z = t374.z;
    // 503: min r0.y, r2.z, l(1.00000000e+00)
    let t375 = min(bitcast<f32>(r2i.z), 1.0);
    r0i.y = bitcast<i32>(t375);
    // 504: mad r16.xyz, r0.y, r17.xyzx, r16.xyzx
    let t376 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r17.xyz + r16.xyz;
    r16.x = t376.x;
    r16.y = t376.y;
    r16.z = t376.z;
    // 505: mul r0.y, r1.y, r1.y
    let t377 = r1.y * r1.y;
    r0i.y = bitcast<i32>(t377);
    // 506: mad r0.y, r1.x, r1.x, -r0.y
    let t378 = r1.x * r1.x + (-bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t378);
    // 507: mul r17.xyzw, r1.yzzx, r1.xyzz
    r17 = r1.yzzx * r1.xyzz;
    // 508: dp4 r18.x, cb1[28].xyzw, r17.xyzw
    r18.x = dot(ac_sh(3).xyzw, r17.xyzw);
    // 509: dp4 r18.y, cb1[29].xyzw, r17.xyzw
    r18.y = dot(ac_sh(4).xyzw, r17.xyzw);
    // 510: dp4 r18.z, cb1[30].xyzw, r17.xyzw
    r18.z = dot(ac_sh(5).xyzw, r17.xyzw);
    // 511: mad r17.xyz, cb1[31].xyzx, r0.y, r18.xyzx
    let t379 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) + r18.xyz;
    r17.x = t379.x;
    r17.y = t379.y;
    r17.z = t379.z;
    // 512: mov r1.w, l(1.00000000e+00)
    r1i.w = bitcast<i32>(1.0);
    // 513: dp4 r18.x, cb1[25].xyzw, r1.xyzw
    r18.x = dot(ac_sh(0).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 514: dp4 r18.y, cb1[26].xyzw, r1.xyzw
    r18.y = dot(ac_sh(1).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 515: dp4 r18.z, cb1[27].xyzw, r1.xyzw
    r18.z = dot(ac_sh(2).xyzw, vec4<f32>(r1.x, r1.y, r1.z, bitcast<f32>(r1i.w)));
    // 516: mad r0.y, r3.w, l(8.00000012e-01), r1.y
    let t380 = bitcast<f32>(r3i.w) * 0.8 + r1.y;
    r0i.y = bitcast<i32>(t380);
    // 517: mad_sat r0.y, r0.y, l(5.00000000e-01), l(3.00000012e-01)
    let t381 = saturate(bitcast<f32>(r0i.y) * 0.5 + 0.3);
    r0i.y = bitcast<i32>(t381);
    // 518: mul r0.y, r4.y, r0.y
    let t382 = bitcast<f32>(r4i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t382);
    // 519: sample_indexable(texture2d) r0.y, r0.y, t11.xzyw, s12
    let t383 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), 0.0).z;
    r0i.y = bitcast<i32>(t383);
    // 520: mul r0.y, r0.y, cb3[10].y
    let t384 = bitcast<f32>(r0i.y) * m.ext[10].y;
    r0i.y = bitcast<i32>(t384);
    // 521: add r1.xyz, r17.xyzx, r18.xyzx
    let t385 = r17.xyz + r18.xyz;
    r1.x = t385.x;
    r1.y = t385.y;
    r1.z = t385.z;
    // 522: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t386 = max(r1.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r1.x = t386.x;
    r1.y = t386.y;
    r1.z = t386.z;
    // 523: dp3 r1.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t387 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t387);
    // 524: add r17.xyz, -r1.xyzx, r1.w
    let t388 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r17.x = t388.x;
    r17.y = t388.y;
    r17.z = t388.z;
    // 525: mad_sat r1.xyz, r17.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t389 = saturate(r17.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r1.xyz);
    r1.x = t389.x;
    r1.y = t389.y;
    r1.z = t389.z;
    // 526: mad r1.w, -r4.z, cb3[10].z, l(1.00000000e+00)
    let t390 = (-bitcast<f32>(r4i.z)) * m.ext[10].z + 1.0;
    r1i.w = bitcast<i32>(t390);
    // 527: max r1.w, r1.w, l(7.50000000e-01)
    let t391 = max(bitcast<f32>(r1i.w), 0.75);
    r1i.w = bitcast<i32>(t391);
    // 528: min r1.w, r1.w, l(1.00000000e+00)
    let t392 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t392);
    // 529: mad r1.xyz, r1.xyzx, r1.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t393 = r1.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r1.x = t393.x;
    r1.y = t393.y;
    r1.z = t393.z;
    // 530: max r1.w, r12.y, r12.x
    let t394 = max(r12.y, r12.x);
    r1i.w = bitcast<i32>(t394);
    // 531: max r1.w, r12.z, r1.w
    let t395 = max(r12.z, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t395);
    // 532: min r1.w, r1.w, l(2.09999990e+00)
    let t396 = min(bitcast<f32>(r1i.w), 2.1);
    r1i.w = bitcast<i32>(t396);
    // 533: add r1.w, r1.w, l(-1.00000000e+00)
    let t397 = bitcast<f32>(r1i.w) + -1.0;
    r1i.w = bitcast<i32>(t397);
    // 534: mad r1.w, r1.w, l(4.54545438e-01), l(5.00000000e-01)
    let t398 = bitcast<f32>(r1i.w) * 0.45454544 + 0.5;
    r1i.w = bitcast<i32>(t398);
    // 535: max r1.w, r1.w, l(5.00000000e-01)
    let t399 = max(bitcast<f32>(r1i.w), 0.5);
    r1i.w = bitcast<i32>(t399);
    // 536: mad r1.xyz, r1.w, r1.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t400 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r1.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r1.x = t400.x;
    r1.y = t400.y;
    r1.z = t400.z;
    // 537: mad r12.xyz, r4.z, l(-1.00000001e-01, -1.00000024e-01, -9.99999940e-02, 0.00000000e+00), l(1.00000001e-01, 1.00000000e+00, 5.00000000e-01, 0.00000000e+00)
    let t401 = vec3<f32>(bitcast<f32>(r4i.z), bitcast<f32>(r4i.z), bitcast<f32>(r4i.z)) * vec3<f32>(-0.1, -0.100000024, -0.099999994) + vec3<f32>(0.1, 1.0, 0.5);
    r12.x = t401.x;
    r12.y = t401.y;
    r12.z = t401.z;
    // 538: add r1.w, -r12.x, r12.y
    let t402 = (-r12.x) + r12.y;
    r1i.w = bitcast<i32>(t402);
    // 539: mad r12.xyw, r1.xyxz, r1.w, r12.x
    let t403 = r1.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r12.xxx;
    r12.x = t403.x;
    r12.y = t403.y;
    r12.w = t403.z;
    // 540: mov_sat r17.xyz, r12.xywx
    let t404 = saturate(r12.xyw);
    r17.x = t404.x;
    r17.y = t404.y;
    r17.z = t404.z;
    // 541: add r16.xyz, r16.xyzx, r17.xyzx
    let t405 = r16.xyz + r17.xyz;
    r16.x = t405.x;
    r16.y = t405.y;
    r16.z = t405.z;
    // 542: max r1.w, r11.y, r11.x
    let t406 = max(r11.y, r11.x);
    r1i.w = bitcast<i32>(t406);
    // 543: max r1.w, r11.z, r1.w
    let t407 = max(r11.z, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t407);
    // 544: min r4.yw, r1.w, l(0.00000000e+00, 1.00000000e+01, 0.00000000e+00, 7.00000000e+00)
    let t408 = min(vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)), vec2<f32>(10.0, 7.0));
    r4i.y = bitcast<i32>(t408.x);
    r4i.w = bitcast<i32>(t408.y);
    // 545: add r1.w, r5.w, r4.w
    let t409 = bitcast<f32>(r5i.w) + bitcast<f32>(r4i.w);
    r1i.w = bitcast<i32>(t409);
    // 546: add r4.y, r4.y, l(-1.00000000e+00)
    let t410 = bitcast<f32>(r4i.y) + -1.0;
    r4i.y = bitcast<i32>(t410);
    // 547: mul r4.w, r5.w, r9.z
    let t411 = bitcast<f32>(r5i.w) * bitcast<f32>(r9i.z);
    r4i.w = bitcast<i32>(t411);
    // 548: dp2 r5.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t412 = dot(vec2<f32>(0.2, 0.4), r10.xz);
    r5i.w = bitcast<i32>(t412);
    // 549: add r1.w, r1.w, r5.w
    let t413 = bitcast<f32>(r1i.w) + bitcast<f32>(r5i.w);
    r1i.w = bitcast<i32>(t413);
    // 550: add r1.w, r1.w, l(-8.00000012e-01)
    let t414 = bitcast<f32>(r1i.w) + -0.8;
    r1i.w = bitcast<i32>(t414);
    // 551: mad r1.w, r1.w, l(-1.61290333e-01), l(1.00000000e+00)
    let t415 = bitcast<f32>(r1i.w) * -0.16129033 + 1.0;
    r1i.w = bitcast<i32>(t415);
    // 552: max r1.w, r1.w, l(3.30000013e-01)
    let t416 = max(bitcast<f32>(r1i.w), 0.33);
    r1i.w = bitcast<i32>(t416);
    // 553: min r1.w, r1.w, l(1.00000000e+00)
    let t417 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t417);
    // 554: mul_sat r11.xyz, r1.w, r16.xyzx
    let t418 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r16.xyz);
    r11.x = t418.x;
    r11.y = t418.y;
    r11.z = t418.z;
    // 555: add r16.xyz, -r11.xyzx, r13.xyzx
    let t419 = (-r11.xyz) + r13.xyz;
    r16.x = t419.x;
    r16.y = t419.y;
    r16.z = t419.z;
    // 556: dp3 r1.w, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t420 = dot(r10.xyz, vec3<f32>(0.8, 1.0, 0.6));
    r1i.w = bitcast<i32>(t420);
    // 557: mul_sat r1.w, r1.w, r4.w
    let t421 = saturate(bitcast<f32>(r1i.w) * bitcast<f32>(r4i.w));
    r1i.w = bitcast<i32>(t421);
    // 558: mad r16.xyw, r1.w, r16.yzyx, r11.yzyx
    let t422 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r16.yzx + r11.yzx;
    r16.x = t422.x;
    r16.y = t422.y;
    r16.w = t422.z;
    // 559: ge r1.w, r16.x, r16.y
    r1i.w = select(i32(0i), i32(-1i), r16.x >= r16.y);
    // 560: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 561: mov r18.xy, r16.yxyy
    let t423 = r16.yx;
    r18.x = t423.x;
    r18.y = t423.y;
    // 562: add r19.xy, r16.xyxx, -r18.xyxx
    let t424 = r16.xy + (-r18.xy);
    r19.x = t424.x;
    r19.y = t424.y;
    // 563: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t425 = vec2<f32>(-1.0, 0.6666667);
    r18.z = t425.x;
    r18.w = t425.y;
    // 564: mov r19.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t426 = vec2<f32>(1.0, -1.0);
    r19.z = t426.x;
    r19.w = t426.y;
    // 565: mad r18.xyzw, r1.w, r19.xyzw, r18.xyzw
    r18 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r19.xyzw + r18.xyzw;
    // 566: ge r1.w, r16.w, r18.x
    r1i.w = select(i32(0i), i32(-1i), r16.w >= r18.x);
    // 567: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 568: mov r16.xyz, r18.xywx
    let t427 = r18.xyw;
    r16.x = t427.x;
    r16.y = t427.y;
    r16.z = t427.z;
    // 569: mov r18.xyw, r16.wywx
    let t428 = r16.wyx;
    r18.x = t428.x;
    r18.y = t428.y;
    r18.w = t428.z;
    // 570: add r18.xyzw, -r16.xyzw, r18.xyzw
    r18 = (-r16.xyzw) + r18.xyzw;
    // 571: mad r16.xyzw, r1.w, r18.xyzw, r16.xyzw
    r16 = vec4<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r18.xyzw + r16.xyzw;
    // 572: min r1.w, r16.y, r16.w
    let t429 = min(r16.y, r16.w);
    r1i.w = bitcast<i32>(t429);
    // 573: add r1.w, -r1.w, r16.x
    let t430 = (-bitcast<f32>(r1i.w)) + r16.x;
    r1i.w = bitcast<i32>(t430);
    // 574: mad r4.w, r1.w, l(6.00000000e+00), l(1.00000001e-10)
    let t431 = bitcast<f32>(r1i.w) * 6.0 + 1.0e-10;
    r4i.w = bitcast<i32>(t431);
    // 575: add r5.w, -r16.y, r16.w
    let t432 = (-r16.y) + r16.w;
    r5i.w = bitcast<i32>(t432);
    // 576: div r4.w, r5.w, r4.w
    let t433 = bitcast<f32>(r5i.w) / bitcast<f32>(r4i.w);
    r4i.w = bitcast<i32>(t433);
    // 577: add r4.w, r4.w, r16.z
    let t434 = bitcast<f32>(r4i.w) + r16.z;
    r4i.w = bitcast<i32>(t434);
    // 578: add r11.xyz, |r4.w|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t435 = abs(vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r11.x = t435.x;
    r11.y = t435.y;
    r11.z = t435.z;
    // 579: frc r11.xyz, r11.xyzx
    let t436 = fract(r11.xyz);
    r11.x = t436.x;
    r11.y = t436.y;
    r11.z = t436.z;
    // 580: mad r11.xyz, r11.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t437 = r11.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r11.x = t437.x;
    r11.y = t437.y;
    r11.z = t437.z;
    // 581: add_sat r11.xyz, |r11.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t438 = saturate(abs(r11.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r11.x = t438.x;
    r11.y = t438.y;
    r11.z = t438.z;
    // 582: add r11.xyz, r11.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t439 = r11.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r11.x = t439.x;
    r11.y = t439.y;
    r11.z = t439.z;
    // 583: add r4.w, r16.x, l(1.00000001e-10)
    let t440 = r16.x + 1.0e-10;
    r4i.w = bitcast<i32>(t440);
    // 584: div r1.w, r1.w, r4.w
    let t441 = bitcast<f32>(r1i.w) / bitcast<f32>(r4i.w);
    r1i.w = bitcast<i32>(t441);
    // 585: mad r11.xyz, r1.w, r11.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t442 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r11.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r11.x = t442.x;
    r11.y = t442.y;
    r11.z = t442.z;
    // 586: mad r8.yw, r6.zzzw, l(0.00000000e+00, -2.00000000e+00, 0.00000000e+00, -2.00000000e+00), l(0.00000000e+00, 3.00000000e+00, 0.00000000e+00, 3.00000000e+00)
    let t443 = r6.zw * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r8i.y = bitcast<i32>(t443.x);
    r8i.w = bitcast<i32>(t443.y);
    // 587: mul r6.zw, r6.zzzw, r6.zzzw
    let t444 = r6.zw * r6.zw;
    r6.z = t444.x;
    r6.w = t444.y;
    // 588: mul r6.zw, r6.zzzw, r8.yyyw
    let t445 = r6.zw * vec2<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.w));
    r6.z = t445.x;
    r6.w = t445.y;
    // 589: min r6.zw, r6.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t446 = min(r6.zw, vec2<f32>(1.0, 1.0));
    r6.z = t446.x;
    r6.w = t446.y;
    // 590: mad r14.xyz, r6.w, r14.xyzx, r15.xyzx
    let t447 = r6.www * r14.xyz + r15.xyz;
    r14.x = t447.x;
    r14.y = t447.y;
    r14.z = t447.z;
    // 591: mad r8.yw, r9.z, l(0.00000000e+00, 2.00000003e-01, 0.00000000e+00, -8.99999976e-01), l(0.00000000e+00, 4.00000006e-01, 0.00000000e+00, 1.00000000e+00)
    let t448 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r8i.y = bitcast<i32>(t448.x);
    r8i.w = bitcast<i32>(t448.y);
    // 592: mad r14.xyz, r17.xyzx, r8.w, r14.xyzx
    let t449 = r17.xyz * vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + r14.xyz;
    r14.x = t449.x;
    r14.y = t449.y;
    r14.z = t449.z;
    // 593: ge r1.w, r14.y, r14.z
    r1i.w = select(i32(0i), i32(-1i), r14.y >= r14.z);
    // 594: and r1.w, r1.w, l(1065353216)
    r1i.w = r1i.w & 1065353216i;
    // 595: add r4.w, -r14.z, r14.y
    let t450 = (-r14.z) + r14.y;
    r4i.w = bitcast<i32>(t450);
    // 596: mad r1.w, r1.w, r4.w, r14.z
    let t451 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.w) + r14.z;
    r1i.w = bitcast<i32>(t451);
    // 597: ge r4.w, r14.x, r1.w
    r4i.w = select(i32(0i), i32(-1i), r14.x >= bitcast<f32>(r1i.w));
    // 598: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 599: add r5.w, -r1.w, r14.x
    let t452 = (-bitcast<f32>(r1i.w)) + r14.x;
    r5i.w = bitcast<i32>(t452);
    // 600: mad r1.w, r4.w, r5.w, r1.w
    let t453 = bitcast<f32>(r4i.w) * bitcast<f32>(r5i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t453);
    // 601: min r1.w, r16.x, r1.w
    let t454 = min(r16.x, bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t454);
    // 602: dp3 r4.w, r14.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t455 = dot(r14.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r4i.w = bitcast<i32>(t455);
    // 603: add r16.xyz, -r14.xyzx, r4.w
    let t456 = (-r14.xyz) + vec3<f32>(bitcast<f32>(r4i.w), bitcast<f32>(r4i.w), bitcast<f32>(r4i.w));
    r16.x = t456.x;
    r16.y = t456.y;
    r16.z = t456.z;
    // 604: mad r14.xyz, -r4.y, r16.xyzx, r14.xyzx
    let t457 = (-vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y))) * r16.xyz + r14.xyz;
    r14.x = t457.x;
    r14.y = t457.y;
    r14.z = t457.z;
    // 605: mad r11.xyz, r1.w, r11.xyzx, -r14.xyzx
    let t458 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r11.xyz + (-r14.xyz);
    r11.x = t458.x;
    r11.y = t458.y;
    r11.z = t458.z;
    // 606: add r16.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    r16 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    // 607: dp3 r1.w, r16.yzwy, r16.yzwy
    let t459 = dot(r16.yzw, r16.yzw);
    r1i.w = bitcast<i32>(t459);
    // 608: sqrt r1.w, r1.w
    let t460 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t460);
    // 609: mad r4.y, r1.w, l(-6.66666701e-02), l(1.00000000e+00)
    let t461 = bitcast<f32>(r1i.w) * -0.06666667 + 1.0;
    r4i.y = bitcast<i32>(t461);
    // 610: div_sat r1.w, r16.x, r1.w
    let t462 = saturate(r16.x / bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t462);
    // 611: add r16.xy, r1.w, l(-5.00007629e-01, -7.49996185e-01, 0.00000000e+00, 0.00000000e+00)
    let t463 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + vec2<f32>(-0.5000076, -0.7499962);
    r16.x = t463.x;
    r16.y = t463.y;
    // 612: mul r16.xy, r16.xyxx, l(4.00002337e+00, 3.99977875e+00, 0.00000000e+00, 0.00000000e+00)
    let t464 = r16.xy * vec2<f32>(4.0000234, 3.9997787);
    r16.x = t464.x;
    r16.y = t464.y;
    // 613: max r1.w, r4.y, l(0.00000000e+00)
    let t465 = max(bitcast<f32>(r4i.y), 0.0);
    r1i.w = bitcast<i32>(t465);
    // 614: mul r4.y, r2.w, cb3[19].z
    let t466 = r2.w * m.ext[19].z;
    r4i.y = bitcast<i32>(t466);
    // 615: mul r4.y, r4.y, cb3[19].w
    let t467 = bitcast<f32>(r4i.y) * m.ext[19].w;
    r4i.y = bitcast<i32>(t467);
    // 616: sqrt r4.w, r4.y
    let t468 = sqrt(bitcast<f32>(r4i.y));
    r4i.w = bitcast<i32>(t468);
    // 617: mul_sat r4.y, r4.y, l(4.00000000e+00)
    let t469 = saturate(bitcast<f32>(r4i.y) * 4.0);
    r4i.y = bitcast<i32>(t469);
    // 618: mul r4.y, r4.y, cb3[18].x
    let t470 = bitcast<f32>(r4i.y) * m.ext[18].x;
    r4i.y = bitcast<i32>(t470);
    // 619: add_sat r4.w, r4.w, cb3[17].w
    let t471 = saturate(bitcast<f32>(r4i.w) + m.ext[17].w);
    r4i.w = bitcast<i32>(t471);
    // 620: mul r1.w, r1.w, r4.w
    let t472 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.w);
    r1i.w = bitcast<i32>(t472);
    // 621: mad r16.zw, r1.w, l(0.00000000e+00, 0.00000000e+00, 1.00000005e-03, 1.00000005e-03), r6.xxxy
    let t473 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec2<f32>(0.001, 0.001) + vec2<f32>(bitcast<f32>(r6i.x), r6.y);
    r16.z = t473.x;
    r16.w = t473.y;
    // 622: sample_b_indexable(texture2d) r4.w, r16.zwzz, t4.xyzw, s2, cb3[22].y
    let t474 = ac_sample_bias(main_tex, 0u, r16.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r4i.w = bitcast<i32>(t474);
    // 623: mul r17.x, r1.w, l(1.00000005e-03)
    r17.x = bitcast<f32>(r1i.w) * 0.001;
    // 624: mov r17.zw, -r17.x
    let t475 = (-r17.xx);
    r17.z = t475.x;
    r17.w = t475.y;
    // 625: mov r17.y, l(0)
    r17.y = 0.0;
    // 626: add r18.xyzw, r6.xyxy, r17.xzwy
    r18 = vec4<f32>(bitcast<f32>(r6i.x), r6.y, bitcast<f32>(r6i.x), r6.y) + r17.xzwy;
    // 627: sample_b_indexable(texture2d) r5.w, r18.xyxx, t4.xyzw, s2, cb3[22].y
    let t476 = ac_sample_bias(main_tex, 0u, r18.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.w = bitcast<i32>(t476);
    // 628: sample_b_indexable(texture2d) r7.w, r18.zwzz, t4.xyzw, s2, cb3[22].y
    r7.w = ac_sample_bias(main_tex, 0u, r18.zw, vec4<f32>(1.0), m.ext[22].y).w;
    // 629: max r4.w, r4.w, r5.w
    let t477 = max(bitcast<f32>(r4i.w), bitcast<f32>(r5i.w));
    r4i.w = bitcast<i32>(t477);
    // 630: add r18.xyzw, r6.xyxy, r17.xyyx
    r18 = vec4<f32>(bitcast<f32>(r6i.x), r6.y, bitcast<f32>(r6i.x), r6.y) + r17.xyyx;
    // 631: mad r17.xyzw, r17.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r6.xyxy
    r17 = r17.yxxx * vec4<f32>(1.0, -1.0, -1.0, 1.0) + vec4<f32>(bitcast<f32>(r6i.x), r6.y, bitcast<f32>(r6i.x), r6.y);
    // 632: sample_b_indexable(texture2d) r5.w, r18.xyxx, t4.xyzw, s2, cb3[22].y
    let t478 = ac_sample_bias(main_tex, 0u, r18.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r5i.w = bitcast<i32>(t478);
    // 633: sample_b_indexable(texture2d) r8.w, r18.zwzz, t4.xyzw, s2, cb3[22].y
    let t479 = ac_sample_bias(main_tex, 0u, r18.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r8i.w = bitcast<i32>(t479);
    // 634: max r5.w, r5.w, r8.w
    let t480 = max(bitcast<f32>(r5i.w), bitcast<f32>(r8i.w));
    r5i.w = bitcast<i32>(t480);
    // 635: max r4.w, r4.w, r5.w
    let t481 = max(bitcast<f32>(r4i.w), bitcast<f32>(r5i.w));
    r4i.w = bitcast<i32>(t481);
    // 636: mad r16.zw, -r1.w, l(0.00000000e+00, 0.00000000e+00, 1.00000005e-03, 1.00000005e-03), r6.xxxy
    let t482 = (-vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec2<f32>(0.001, 0.001) + vec2<f32>(bitcast<f32>(r6i.x), r6.y);
    r16.z = t482.x;
    r16.w = t482.y;
    // 637: add r1.w, r1.w, r1.w
    let t483 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t483);
    // 638: min r1.w, r1.w, l(1.00000000e+00)
    let t484 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t484);
    // 639: sample_l_indexable(texture2d) r5.w, r6.xyxx, t4.xyzw, s2, cb3[22].y
    let t485 = ac_sample_level(main_tex, 0u, vec2<f32>(bitcast<f32>(r6i.x), r6.y), vec4<f32>(1.0), m.ext[22].y).w;
    r5i.w = bitcast<i32>(t485);
    // 640: sample_b_indexable(texture2d) r6.x, r16.zwzz, t4.wxyz, s2, cb3[22].y
    let t486 = ac_sample_bias(main_tex, 0u, r16.zw, vec4<f32>(1.0), m.ext[22].y).w;
    r6i.x = bitcast<i32>(t486);
    // 641: sample_b_indexable(texture2d) r6.y, r17.zwzz, t4.xwyz, s2, cb3[22].y
    r6.y = ac_sample_bias(main_tex, 0u, r17.zw, vec4<f32>(1.0), m.ext[22].y).w;
    // 642: sample_b_indexable(texture2d) r8.w, r17.xyxx, t4.xyzw, s2, cb3[22].y
    let t487 = ac_sample_bias(main_tex, 0u, r17.xy, vec4<f32>(1.0), m.ext[22].y).w;
    r8i.w = bitcast<i32>(t487);
    // 643: max r7.w, r7.w, r8.w
    r7.w = max(r7.w, bitcast<f32>(r8i.w));
    // 644: max r6.x, r6.x, r6.y
    let t488 = max(bitcast<f32>(r6i.x), r6.y);
    r6i.x = bitcast<i32>(t488);
    // 645: max r6.x, r6.x, r7.w
    let t489 = max(bitcast<f32>(r6i.x), r7.w);
    r6i.x = bitcast<i32>(t489);
    // 646: max r4.w, r4.w, r6.x
    let t490 = max(bitcast<f32>(r4i.w), bitcast<f32>(r6i.x));
    r4i.w = bitcast<i32>(t490);
    // 647: max r4.w, r5.w, r4.w
    let t491 = max(bitcast<f32>(r5i.w), bitcast<f32>(r4i.w));
    r4i.w = bitcast<i32>(t491);
    // 648: add r4.w, r4.w, l(-3.00000012e-01)
    let t492 = bitcast<f32>(r4i.w) + -0.3;
    r4i.w = bitcast<i32>(t492);
    // 649: mul_sat r4.w, r4.w, l(2.50000000e+00)
    let t493 = saturate(bitcast<f32>(r4i.w) * 2.5);
    r4i.w = bitcast<i32>(t493);
    // 650: add r4.w, -r5.w, r4.w
    let t494 = (-bitcast<f32>(r5i.w)) + bitcast<f32>(r4i.w);
    r4i.w = bitcast<i32>(t494);
    // 651: mad r1.w, r1.w, r4.w, r5.w
    let t495 = bitcast<f32>(r1i.w) * bitcast<f32>(r4i.w) + bitcast<f32>(r5i.w);
    r1i.w = bitcast<i32>(t495);
    // 652: add r1.w, -r11.w, r1.w
    let t496 = (-r11.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t496);
    // 653: mad r1.w, r4.y, r1.w, r11.w
    let t497 = bitcast<f32>(r4i.y) * bitcast<f32>(r1i.w) + r11.w;
    r1i.w = bitcast<i32>(t497);
    // 654: mov r17.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t498 = vec2<f32>(0.5, 0.5);
    r17.x = t498.x;
    r17.z = t498.y;
    // 655: mov r17.y, cb0[21].x
    r17.y = vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    // 656: mul r17.xyz, r17.xyzx, v1.xywx
    let t499 = r17.xyz * v1.xyw;
    r17.x = t499.x;
    r17.y = t499.y;
    r17.z = t499.z;
    // 657: mul r17.w, r17.y, l(5.00000000e-01)
    r17.w = r17.y * 0.5;
    // 658: add r4.yw, r17.z, r17.xxxw
    let t500 = r17.zz + r17.xw;
    r4i.y = bitcast<i32>(t500.x);
    r4i.w = bitcast<i32>(t500.y);
    // 659: div r4.yw, r4.yyyw, v1.w
    let t501 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)) / v1.ww;
    r4i.y = bitcast<i32>(t501.x);
    r4i.w = bitcast<i32>(t501.y);
    // 660: mad r5.w, -r4.w, cb0[22].y, cb0[22].y
    let t502 = (-bitcast<f32>(r4i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r5i.w = bitcast<i32>(t502);
    // 661: mul r4.yw, r4.yyyw, cb0[22].xxxy
    let t503 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r4i.y = bitcast<i32>(t503.x);
    r4i.w = bitcast<i32>(t503.y);
    // 662: lt r6.x, cb0[21].x, l(0.00000000e+00)
    r6i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 663: movc r4.w, r6.x, r5.w, r4.w
    r4i.w = select(r4i.w, r5i.w, (r6i.x != i32(0i)));
    // 664: mul r4.yw, r4.yyyw, l(0.00000000e+00, 2.50000000e-01, 0.00000000e+00, 2.50000000e-01)
    let t504 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)) * vec2<f32>(0.25, 0.25);
    r4i.y = bitcast<i32>(t504.x);
    r4i.w = bitcast<i32>(t504.y);
    // 665: ge r5.w, r4.w, -r4.w
    r5i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.w) >= (-bitcast<f32>(r4i.w)));
    // 666: frc r4.w, |r4.w|
    let t505 = fract(abs(bitcast<f32>(r4i.w)));
    r4i.w = bitcast<i32>(t505);
    // 667: movc r4.w, r5.w, r4.w, -r4.w
    let t506 = select((-bitcast<f32>(r4i.w)), bitcast<f32>(r4i.w), (r5i.w != i32(0i)));
    r4i.w = bitcast<i32>(t506);
    // 668: mul r4.w, r4.w, l(4.00000000e+00)
    let t507 = bitcast<f32>(r4i.w) * 4.0;
    r4i.w = bitcast<i32>(t507);
    // 669: ftoi r4.w, r4.w
    r4i.w = i32(bitcast<f32>(r4i.w));
    // 670: ishl r4.w, r4.w, l(2)
    r4i.w = r4i.w << (bitcast<u32>(2i) & u32(31u));
    // 671: ge r5.w, r4.y, -r4.y
    r5i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.y) >= (-bitcast<f32>(r4i.y)));
    // 672: frc r4.y, |r4.y|
    let t508 = fract(abs(bitcast<f32>(r4i.y)));
    r4i.y = bitcast<i32>(t508);
    // 673: movc r4.y, r5.w, r4.y, -r4.y
    let t509 = select((-bitcast<f32>(r4i.y)), bitcast<f32>(r4i.y), (r5i.w != i32(0i)));
    r4i.y = bitcast<i32>(t509);
    // 674: mul r4.y, r4.y, l(4.00000000e+00)
    let t510 = bitcast<f32>(r4i.y) * 4.0;
    r4i.y = bitcast<i32>(t510);
    // 675: ftoi r4.y, r4.y
    r4i.y = i32(bitcast<f32>(r4i.y));
    // 676: iadd r4.y, r4.y, r4.w
    r4i.y = r4i.y + r4i.w;
    // 677: mul r4.y, l(6.25000000e-02), icb[r4.y + 0].x
    let t511 = 0.0625 * ac_cloth_mix_line_icb[r4i.y + 0].x;
    r4i.y = bitcast<i32>(t511);
    // 678: mul_sat r4.w, r1.w, l(1.00001001e+00)
    let t512 = saturate(bitcast<f32>(r1i.w) * 1.00001);
    r4i.w = bitcast<i32>(t512);
    // 679: ge r4.w, r4.w, r4.y
    r4i.w = select(i32(0i), i32(-1i), bitcast<f32>(r4i.w) >= bitcast<f32>(r4i.y));
    // 680: and r4.w, r4.w, l(1065353216)
    r4i.w = r4i.w & 1065353216i;
    // 681: add r4.w, -r1.w, r4.w
    let t513 = (-bitcast<f32>(r1i.w)) + bitcast<f32>(r4i.w);
    r4i.w = bitcast<i32>(t513);
    // 682: mad r4.w, cb3[16].y, r4.w, r1.w
    let t514 = m.ext[16].y * bitcast<f32>(r4i.w) + bitcast<f32>(r1i.w);
    r4i.w = bitcast<i32>(t514);
    // 683: min r1.w, r1.w, r4.w
    let t515 = min(bitcast<f32>(r1i.w), bitcast<f32>(r4i.w));
    r1i.w = bitcast<i32>(t515);
    // 684: mul r1.w, r1.w, cb3[18].y
    let t516 = bitcast<f32>(r1i.w) * m.ext[18].y;
    r1i.w = bitcast<i32>(t516);
    // 685: mul_sat r4.w, cb3[17].z, l(1.00001001e+00)
    let t517 = saturate(m.ext[17].z * 1.00001);
    r4i.w = bitcast<i32>(t517);
    // 686: ge r4.y, r4.w, r4.y
    r4i.y = select(i32(0i), i32(-1i), bitcast<f32>(r4i.w) >= bitcast<f32>(r4i.y));
    // 687: and r4.y, r4.y, l(1065353216)
    r4i.y = r4i.y & 1065353216i;
    // 688: min r1.w, r1.w, r4.y
    let t518 = min(bitcast<f32>(r1i.w), bitcast<f32>(r4i.y));
    r1i.w = bitcast<i32>(t518);
    // 689: mul r1.w, r1.w, cb3[16].w
    let t519 = bitcast<f32>(r1i.w) * m.ext[16].w;
    r1i.w = bitcast<i32>(t519);
    // 690: mul r4.y, cb3[19].w, cb3[19].z
    let t520 = m.ext[19].w * m.ext[19].z;
    r4i.y = bitcast<i32>(t520);
    // 691: mul r2.w, r2.w, r4.y
    r2.w = r2.w * bitcast<f32>(r4i.y);
    // 692: round_pi r2.w, r2.w
    r2.w = ceil(r2.w);
    // 693: mul r1.w, r1.w, r2.w
    let t521 = bitcast<f32>(r1i.w) * r2.w;
    r1i.w = bitcast<i32>(t521);
    // 694: mad r4.yw, v11.xxxy, cb3[8].xxxy, cb3[8].zzzw
    let t522 = v11.xy * m.ext[8].xy + m.ext[8].zw;
    r4i.y = bitcast<i32>(t522.x);
    r4i.w = bitcast<i32>(t522.y);
    // 695: mad r6.xy, v5.xyxx, cb3[8].xyxx, cb3[8].zwzz
    let t523 = v5.xy * m.ext[8].xy + m.ext[8].zw;
    r6i.x = bitcast<i32>(t523.x);
    r6.y = t523.y;
    // 696: add r4.yw, r4.yyyw, -r6.xxxy
    let t524 = vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)) + (-vec2<f32>(bitcast<f32>(r6i.x), r6.y));
    r4i.y = bitcast<i32>(t524.x);
    r4i.w = bitcast<i32>(t524.y);
    // 697: mad r4.yw, cb3[17].x, r4.yyyw, r6.xxxy
    let t525 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)) + vec2<f32>(bitcast<f32>(r6i.x), r6.y);
    r4i.y = bitcast<i32>(t525.x);
    r4i.w = bitcast<i32>(t525.y);
    // 698: sample_indexable(texture2d) r17.xyz, r4.ywyy, t13.xyzw, s14
    let t526 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)), vec4<f32>(0.0)).xyz;
    r17.x = t526.x;
    r17.y = t526.y;
    r17.z = t526.z;
    // 699: sample_indexable(texture2d) r18.xyz, r4.ywyy, t12.xyzw, s13
    let t527 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.w)), vec4<f32>(0.0)).xyz;
    r18.x = t527.x;
    r18.y = t527.y;
    r18.z = t527.z;
    // 700: add r18.xyz, -r18.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t528 = (-r18.yzx) + vec3<f32>(2.0, 1.0, 1.0);
    r18.x = t528.x;
    r18.y = t528.y;
    r18.z = t528.z;
    // 701: add r17.xyz, -r17.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t529 = (-r17.yxz) + vec3<f32>(2.0, 1.0, 1.0);
    r17.x = t529.x;
    r17.y = t529.y;
    r17.z = t529.z;
    // 702: round_ne r2.w, cb3[15].w
    r2.w = round(m.ext[15].w);
    // 703: max r4.y, r17.x, r2.w
    let t530 = max(r17.x, r2.w);
    r4i.y = bitcast<i32>(t530);
    // 704: min r6.xy, r17.yzyy, r18.yzyy
    let t531 = min(r17.yz, r18.yz);
    r6i.x = bitcast<i32>(t531.x);
    r6.y = t531.y;
    // 705: max r2.w, r2.w, r6.x
    r2.w = max(r2.w, bitcast<f32>(r6i.x));
    // 706: add_sat r4.y, r4.y, l(-1.00000000e+00)
    let t532 = saturate(bitcast<f32>(r4i.y) + -1.0);
    r4i.y = bitcast<i32>(t532);
    // 707: min r2.w, r2.w, r4.y
    r2.w = min(r2.w, bitcast<f32>(r4i.y));
    // 708: round_ne r4.y, cb3[18].z
    let t533 = round(m.ext[18].z);
    r4i.y = bitcast<i32>(t533);
    // 709: max r4.w, r18.x, r4.y
    let t534 = max(r18.x, bitcast<f32>(r4i.y));
    r4i.w = bitcast<i32>(t534);
    // 710: max r4.y, r6.y, r4.y
    let t535 = max(r6.y, bitcast<f32>(r4i.y));
    r4i.y = bitcast<i32>(t535);
    // 711: add_sat r4.w, r4.w, l(-1.00000000e+00)
    let t536 = saturate(bitcast<f32>(r4i.w) + -1.0);
    r4i.w = bitcast<i32>(t536);
    // 712: min r4.y, r4.w, r4.y
    let t537 = min(bitcast<f32>(r4i.w), bitcast<f32>(r4i.y));
    r4i.y = bitcast<i32>(t537);
    // 713: min r2.w, r2.w, r4.y
    r2.w = min(r2.w, bitcast<f32>(r4i.y));
    // 714: round_ne r2.w, r2.w
    r2.w = round(r2.w);
    // 715: mul r1.w, r1.w, r2.w
    let t538 = bitcast<f32>(r1i.w) * r2.w;
    r1i.w = bitcast<i32>(t538);
    // 716: add r2.w, v5.z, -cb0[21].y
    r2.w = v5.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    // 717: add r2.w, r2.w, l(-5.00000000e+00)
    r2.w = r2.w + -5.0;
    // 718: mul_sat r2.w, r2.w, l(1.00000001e-01)
    r2.w = saturate(r2.w * 0.1);
    // 719: add r2.w, -r2.w, l(1.00000000e+00)
    r2.w = (-r2.w) + 1.0;
    // 720: min o0.w, r1.w, r2.w
    let t539 = min(bitcast<f32>(r1i.w), r2.w);
    o0.w = t539;
    // 721: mul r17.xyz, r2.z, r10.xyzx
    let t540 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r10.xyz;
    r17.x = t540.x;
    r17.y = t540.y;
    r17.z = t540.z;
    // 722: dp2 r1.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t541 = dot(vec2<f32>(-0.1, -0.3), r10.xz);
    r1i.w = bitcast<i32>(t541);
    // 723: max r2.w, r17.y, r17.x
    r2.w = max(r17.y, r17.x);
    // 724: max r2.w, r17.z, r2.w
    r2.w = max(r17.z, r2.w);
    // 725: mul r2.w, r2.w, r2.z
    r2.w = r2.w * bitcast<f32>(r2i.z);
    // 726: max r2.w, r2.w, l(0.00000000e+00)
    r2.w = max(r2.w, 0.0);
    // 727: min r2.w, r2.w, l(2.00000000e+00)
    r2.w = min(r2.w, 2.0);
    // 728: add r2.zw, r2.zzzw, l(0.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t542 = vec2<f32>(bitcast<f32>(r2i.z), r2.w) + vec2<f32>(-1.0, -1.0);
    r2i.z = bitcast<i32>(t542.x);
    r2.w = t542.y;
    // 729: mad r2.w, r2.w, l(2.50000000e-01), l(5.00000000e-01)
    r2.w = r2.w * 0.25 + 0.5;
    // 730: add r4.y, r3.w, r13.w
    let t543 = bitcast<f32>(r3i.w) + r13.w;
    r4i.y = bitcast<i32>(t543);
    // 731: add r6.xy, r3.w, l(5.00000000e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t544 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) + vec2<f32>(0.5, 1.0);
    r6i.x = bitcast<i32>(t544.x);
    r6.y = t544.y;
    // 732: add r3.w, r13.w, r13.w
    let t545 = r13.w + r13.w;
    r3i.w = bitcast<i32>(t545);
    // 733: add r4.w, -r8.y, l(1.00000000e+00)
    let t546 = (-bitcast<f32>(r8i.y)) + 1.0;
    r4i.w = bitcast<i32>(t546);
    // 734: mul r4.y, r4.w, r4.y
    let t547 = bitcast<f32>(r4i.w) * bitcast<f32>(r4i.y);
    r4i.y = bitcast<i32>(t547);
    // 735: div r3.w, r4.y, r3.w
    let t548 = bitcast<f32>(r4i.y) / bitcast<f32>(r3i.w);
    r3i.w = bitcast<i32>(t548);
    // 736: add_sat r3.w, r3.w, r8.y
    let t549 = saturate(bitcast<f32>(r3i.w) + bitcast<f32>(r8i.y));
    r3i.w = bitcast<i32>(t549);
    // 737: min r3.w, r9.z, r3.w
    let t550 = min(bitcast<f32>(r9i.z), bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t550);
    // 738: add r5.xyz, r5.xyzx, -r13.xyzx
    let t551 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + (-r13.xyz);
    r5i.x = bitcast<i32>(t551.x);
    r5i.y = bitcast<i32>(t551.y);
    r5i.z = bitcast<i32>(t551.z);
    // 739: mad r5.xyz, r3.w, r5.xyzx, r13.xyzx
    let t552 = vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + r13.xyz;
    r5i.x = bitcast<i32>(t552.x);
    r5i.y = bitcast<i32>(t552.y);
    r5i.z = bitcast<i32>(t552.z);
    // 740: dp3 r3.w, r5.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t553 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r3i.w = bitcast<i32>(t553);
    // 741: add r10.xyz, -r5.xyzx, r3.w
    let t554 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w));
    r10.x = t554.x;
    r10.y = t554.y;
    r10.z = t554.z;
    // 742: mul r3.w, cb3[15].y, l(8.99999976e-01)
    let t555 = m.ext[15].y * 0.9;
    r3i.w = bitcast<i32>(t555);
    // 743: mov_sat r3.w, r3.w
    let t556 = saturate(bitcast<f32>(r3i.w));
    r3i.w = bitcast<i32>(t556);
    // 744: mul r4.yw, r3.w, l(0.00000000e+00, -6.00000024e-01, 0.00000000e+00, 8.00000012e-01)
    let t557 = vec2<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w)) * vec2<f32>(-0.6, 0.8);
    r4i.y = bitcast<i32>(t557.x);
    r4i.w = bitcast<i32>(t557.y);
    // 745: mad r4.y, r4.z, l(-5.00000000e-01), r4.y
    let t558 = bitcast<f32>(r4i.z) * -0.5 + bitcast<f32>(r4i.y);
    r4i.y = bitcast<i32>(t558);
    // 746: add r1.w, r1.w, r4.y
    let t559 = bitcast<f32>(r1i.w) + bitcast<f32>(r4i.y);
    r1i.w = bitcast<i32>(t559);
    // 747: add r1.w, r1.w, l(3.00000012e-01)
    let t560 = bitcast<f32>(r1i.w) + 0.3;
    r1i.w = bitcast<i32>(t560);
    // 748: mad r5.xyz, r1.w, r10.xyzx, r5.xyzx
    let t561 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r10.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t561.x);
    r5i.y = bitcast<i32>(t561.y);
    r5i.z = bitcast<i32>(t561.z);
    // 749: mad r5.xyz, r5.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t562 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r5i.x = bitcast<i32>(t562.x);
    r5i.y = bitcast<i32>(t562.y);
    r5i.z = bitcast<i32>(t562.z);
    // 750: add r10.xyz, -r5.xyzx, r12.xywx
    let t563 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + r12.xyw;
    r10.x = t563.x;
    r10.y = t563.y;
    r10.z = t563.z;
    // 751: mad r5.xyz, r2.w, r10.xyzx, r5.xyzx
    let t564 = r2.www * r10.xyz + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t564.x);
    r5i.y = bitcast<i32>(t564.y);
    r5i.z = bitcast<i32>(t564.z);
    // 752: mul r1.w, r2.x, r2.x
    let t565 = bitcast<f32>(r2i.x) * bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t565);
    // 753: mul r1.w, r1.w, r2.x
    let t566 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.x);
    r1i.w = bitcast<i32>(t566);
    // 754: mul r1.w, r1.w, l(2.50000000e-01)
    let t567 = bitcast<f32>(r1i.w) * 0.25;
    r1i.w = bitcast<i32>(t567);
    // 755: min r9.x, r1.w, l(1.00000000e+00)
    let t568 = min(bitcast<f32>(r1i.w), 1.0);
    r9i.x = bitcast<i32>(t568);
    // 756: movc r1.w, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r1i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 757: mul r2.xw, r1.w, r9.xxxy
    let t569 = vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r2i.x = bitcast<i32>(t569.x);
    r2.w = t569.y;
    // 758: mad r1.w, r3.w, l(6.70000017e-01), l(3.30000013e-01)
    let t570 = bitcast<f32>(r3i.w) * 0.67 + 0.33;
    r1i.w = bitcast<i32>(t570);
    // 759: mul r8.yw, r2.xxxw, r1.w
    let t571 = vec2<f32>(bitcast<f32>(r2i.x), r2.w) * vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r8i.y = bitcast<i32>(t571.x);
    r8i.w = bitcast<i32>(t571.y);
    // 760: mad r2.xw, -r1.w, r2.xxxw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t572 = (-vec2<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w))) * vec2<f32>(bitcast<f32>(r2i.x), r2.w) + vec2<f32>(1.0, 1.0);
    r2i.x = bitcast<i32>(t572.x);
    r2.w = t572.y;
    // 761: mad r9.xyw, r5.xyxz, r8.w, r2.w
    let t573 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) + r2.www;
    r9i.x = bitcast<i32>(t573.x);
    r9i.y = bitcast<i32>(t573.y);
    r9.w = t573.z;
    // 762: mad r10.xyz, r13.xyzx, r8.y, r2.x
    let t574 = r13.xyz * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x));
    r10.x = t574.x;
    r10.y = t574.y;
    r10.z = t574.z;
    // 763: mul r9.xyw, r9.xyxw, r10.xyxz
    let t575 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w) * r10.xyz;
    r9i.x = bitcast<i32>(t575.x);
    r9i.y = bitcast<i32>(t575.y);
    r9.w = t575.z;
    // 764: add r1.w, -r12.z, l(1.00000000e+00)
    let t576 = (-r12.z) + 1.0;
    r1i.w = bitcast<i32>(t576);
    // 765: mad r1.xyz, r1.xyzx, r1.w, r12.z
    let t577 = r1.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r12.zzz;
    r1.x = t577.x;
    r1.y = t577.y;
    r1.z = t577.z;
    // 766: dp3 r1.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t578 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t578);
    // 767: add r10.xyz, -r1.xyzx, r1.w
    let t579 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r10.x = t579.x;
    r10.y = t579.y;
    r10.z = t579.z;
    // 768: mad r1.w, r4.z, l(-2.50000000e-01), l(-2.50000000e-01)
    let t580 = bitcast<f32>(r4i.z) * -0.25 + -0.25;
    r1i.w = bitcast<i32>(t580);
    // 769: mad_sat r1.xyz, r1.w, r10.xyzx, r1.xyzx
    let t581 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r10.xyz + r1.xyz);
    r1.x = t581.x;
    r1.y = t581.y;
    r1.z = t581.z;
    // 770: mul r1.w, r4.x, cb3[10].x
    let t582 = bitcast<f32>(r4i.x) * m.ext[10].x;
    r1i.w = bitcast<i32>(t582);
    // 771: max r2.x, r4.x, r6.z
    let t583 = max(bitcast<f32>(r4i.x), r6.z);
    r2i.x = bitcast<i32>(t583);
    // 772: max r0.y, r0.y, r1.w
    let t584 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t584);
    // 773: max r1.w, r4.z, l(0.00000000e+00)
    let t585 = max(bitcast<f32>(r4i.z), 0.0);
    r1i.w = bitcast<i32>(t585);
    // 774: mul_sat r2.w, r4.z, cb3[17].y
    r2.w = saturate(bitcast<f32>(r4i.z) * m.ext[17].y);
    // 775: mul_sat r1.w, r1.w, cb3[10].w
    let t586 = saturate(bitcast<f32>(r1i.w) * m.ext[10].w);
    r1i.w = bitcast<i32>(t586);
    // 776: max r0.y, r0.y, r1.w
    let t587 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t587);
    // 777: max r0.y, r2.w, r0.y
    let t588 = max(r2.w, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t588);
    // 778: mad r1.w, r2.w, l(-6.99999988e-01), l(1.00000000e+00)
    let t589 = r2.w * -0.7 + 1.0;
    r1i.w = bitcast<i32>(t589);
    // 779: add r2.w, r0.y, r6.z
    r2.w = bitcast<f32>(r0i.y) + r6.z;
    // 780: min r0.y, r0.y, l(1.00000000e+00)
    let t590 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t590);
    // 781: min r2.w, r2.w, l(1.00000000e+00)
    r2.w = min(r2.w, 1.0);
    // 782: mul r4.x, r9.z, r2.w
    let t591 = bitcast<f32>(r9i.z) * r2.w;
    r4i.x = bitcast<i32>(t591);
    // 783: mad r2.w, r4.w, -r2.w, l(1.00000000e+00)
    r2.w = bitcast<f32>(r4i.w) * (-r2.w) + 1.0;
    // 784: min r1.w, r1.w, r2.w
    let t592 = min(bitcast<f32>(r1i.w), r2.w);
    r1i.w = bitcast<i32>(t592);
    // 785: mul r1.w, r9.z, r1.w
    let t593 = bitcast<f32>(r9i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t593);
    // 786: add r2.w, -r9.z, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r9i.z)) + 1.0;
    // 787: max r2.w, r2.w, r2.x
    r2.w = max(r2.w, bitcast<f32>(r2i.x));
    // 788: mul r4.x, r3.w, r4.x
    let t594 = bitcast<f32>(r3i.w) * bitcast<f32>(r4i.x);
    r4i.x = bitcast<i32>(t594);
    // 789: mul r4.y, r4.x, l(7.50000000e-01)
    let t595 = bitcast<f32>(r4i.x) * 0.75;
    r4i.y = bitcast<i32>(t595);
    // 790: mad r4.x, -r4.x, l(7.50000000e-01), l(1.00000000e+00)
    let t596 = (-bitcast<f32>(r4i.x)) * 0.75 + 1.0;
    r4i.x = bitcast<i32>(t596);
    // 791: mad r1.xyz, r1.xyzx, r4.y, r4.x
    let t597 = r1.xyz * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.y), bitcast<f32>(r4i.y)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x));
    r1.x = t597.x;
    r1.y = t597.y;
    r1.z = t597.z;
    // 792: mul r1.xyz, r1.xyzx, r9.xywx
    let t598 = r1.xyz * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), r9.w);
    r1.x = t598.x;
    r1.y = t598.y;
    r1.z = t598.z;
    // 793: add r4.xyz, -r5.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t599 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.x = bitcast<i32>(t599.x);
    r4i.y = bitcast<i32>(t599.y);
    r4i.z = bitcast<i32>(t599.z);
    // 794: mad r4.xyz, r1.w, r4.xyzx, r5.xyzx
    let t600 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t600.x);
    r4i.y = bitcast<i32>(t600.y);
    r4i.z = bitcast<i32>(t600.z);
    // 795: mul r1.xyz, r1.xyzx, r4.xyzx
    let t601 = r1.xyz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r1.x = t601.x;
    r1.y = t601.y;
    r1.z = t601.z;
    // 796: mad_sat r1.w, r6.y, l(-5.00000000e-01), l(1.00000000e+00)
    let t602 = saturate(r6.y * -0.5 + 1.0);
    r1i.w = bitcast<i32>(t602);
    // 797: add_sat r4.x, r6.x, r6.x
    let t603 = saturate(bitcast<f32>(r6i.x) + bitcast<f32>(r6i.x));
    r4i.x = bitcast<i32>(t603);
    // 798: add r0.y, r0.y, -r1.w
    let t604 = bitcast<f32>(r0i.y) + (-bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t604);
    // 799: mul r4.y, r2.z, l(5.00000000e-01)
    let t605 = bitcast<f32>(r2i.z) * 0.5;
    r4i.y = bitcast<i32>(t605);
    // 800: max r4.y, r4.y, l(0.00000000e+00)
    let t606 = max(bitcast<f32>(r4i.y), 0.0);
    r4i.y = bitcast<i32>(t606);
    // 801: min r4.y, r4.y, l(5.00000000e-01)
    let t607 = min(bitcast<f32>(r4i.y), 0.5);
    r4i.y = bitcast<i32>(t607);
    // 802: mad_sat r0.y, r4.y, r0.y, r1.w
    let t608 = saturate(bitcast<f32>(r4i.y) * bitcast<f32>(r0i.y) + bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t608);
    // 803: mov_sat r1.w, r2.z
    let t609 = saturate(bitcast<f32>(r2i.z));
    r1i.w = bitcast<i32>(t609);
    // 804: add_sat r2.z, -r2.z, l(1.00000000e+00)
    let t610 = saturate((-bitcast<f32>(r2i.z)) + 1.0);
    r2i.z = bitcast<i32>(t610);
    // 805: max r2.z, r2.z, r6.w
    let t611 = max(bitcast<f32>(r2i.z), r6.w);
    r2i.z = bitcast<i32>(t611);
    // 806: mul r1.w, r1.w, r6.z
    let t612 = bitcast<f32>(r1i.w) * r6.z;
    r1i.w = bitcast<i32>(t612);
    // 807: max r0.y, r0.y, r1.w
    let t613 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t613);
    // 808: mad r4.yzw, r0.y, r11.xxyz, r14.xxyz
    let t614 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r11.xyz + r14.xyz;
    r4i.y = bitcast<i32>(t614.x);
    r4i.z = bitcast<i32>(t614.y);
    r4i.w = bitcast<i32>(t614.z);
    // 809: mul r1.xyz, r1.xyzx, r4.yzwy
    let t615 = r1.xyz * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w));
    r1.x = t615.x;
    r1.y = t615.y;
    r1.z = t615.z;
    // 810: add r4.yzw, -r15.xxyz, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t616 = (-r15.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.y = bitcast<i32>(t616.x);
    r4i.z = bitcast<i32>(t616.y);
    r4i.w = bitcast<i32>(t616.z);
    // 811: max r0.y, r16.y, l(0.00000000e+00)
    let t617 = max(r16.y, 0.0);
    r0i.y = bitcast<i32>(t617);
    // 812: mov_sat r16.x, r16.x
    r16.x = saturate(r16.x);
    // 813: mul r1.w, r16.x, l(5.00000000e-01)
    let t618 = r16.x * 0.5;
    r1i.w = bitcast<i32>(t618);
    // 814: mad r5.x, -r16.x, l(5.00000000e-01), l(1.00000000e+00)
    let t619 = (-r16.x) * 0.5 + 1.0;
    r5i.x = bitcast<i32>(t619);
    // 815: mad r0.y, r0.y, r5.x, r1.w
    let t620 = bitcast<f32>(r0i.y) * bitcast<f32>(r5i.x) + bitcast<f32>(r1i.w);
    r0i.y = bitcast<i32>(t620);
    // 816: add r1.w, r0.y, l(5.49999997e-02)
    let t621 = bitcast<f32>(r0i.y) + 0.055;
    r1i.w = bitcast<i32>(t621);
    // 817: mul r1.w, r1.w, l(9.47867334e-01)
    let t622 = bitcast<f32>(r1i.w) * 0.94786733;
    r1i.w = bitcast<i32>(t622);
    // 818: log r1.w, r1.w
    let t623 = log2(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t623);
    // 819: mul r1.w, r1.w, l(2.40000010e+00)
    let t624 = bitcast<f32>(r1i.w) * 2.4;
    r1i.w = bitcast<i32>(t624);
    // 820: exp r1.w, r1.w
    let t625 = exp2(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t625);
    // 821: mul r5.x, r0.y, l(7.73993805e-02)
    let t626 = bitcast<f32>(r0i.y) * 0.07739938;
    r5i.x = bitcast<i32>(t626);
    // 822: ge r0.y, l(4.04499993e-02), r0.y
    r0i.y = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r0i.y));
    // 823: movc r0.y, r0.y, r5.x, r1.w
    r0i.y = select(r1i.w, r5i.x, (r0i.y != i32(0i)));
    // 824: mad r1.w, r0.y, l(-5.00000000e-01), l(1.00000000e+00)
    let t627 = bitcast<f32>(r0i.y) * -0.5 + 1.0;
    r1i.w = bitcast<i32>(t627);
    // 825: add r5.x, r1.w, r1.w
    let t628 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r5i.x = bitcast<i32>(t628);
    // 826: dp3 r5.y, r3.xyzx, r3.xyzx
    let t629 = dot(r3.xyz, r3.xyz);
    r5i.y = bitcast<i32>(t629);
    // 827: max r5.y, r5.y, l(1.17549435e-38)
    let t630 = max(bitcast<f32>(r5i.y), 1.1754944e-38);
    r5i.y = bitcast<i32>(t630);
    // 828: rsq r5.y, r5.y
    let t631 = inverseSqrt(bitcast<f32>(r5i.y));
    r5i.y = bitcast<i32>(t631);
    // 829: mul r3.xyz, r3.xyzx, r5.y
    let t632 = r3.xyz * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y));
    r3.x = t632.x;
    r3.y = t632.y;
    r3.z = t632.z;
    // 830: and r5.y, v12.x, l(1065353216)
    r5i.y = select(0i, -1i, front) & 1065353216i;
    // 831: mul r6.xyz, r5.y, v7.xyzx
    let t633 = vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)) * v7.xyz;
    r6i.x = bitcast<i32>(t633.x);
    r6.y = t633.y;
    r6.z = t633.z;
    // 832: dp3 r5.z, r6.xyzx, r6.xyzx
    let t634 = dot(vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z), vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z));
    r5i.z = bitcast<i32>(t634);
    // 833: rsq r5.z, r5.z
    let t635 = inverseSqrt(bitcast<f32>(r5i.z));
    r5i.z = bitcast<i32>(t635);
    // 834: mul r6.xzw, r5.z, r6.xxyz
    let t636 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z);
    r6i.x = bitcast<i32>(t636.x);
    r6.z = t636.y;
    r6.w = t636.z;
    // 835: mad r5.z, r6.y, r5.z, l(1.00000000e+00)
    let t637 = r6.y * bitcast<f32>(r5i.z) + 1.0;
    r5i.z = bitcast<i32>(t637);
    // 836: mul_sat r5.z, r5.z, l(5.00000000e-01)
    let t638 = saturate(bitcast<f32>(r5i.z) * 0.5);
    r5i.z = bitcast<i32>(t638);
    // 837: dp3 r3.x, r6.xzwx, r3.xyzx
    r3.x = dot(vec3<f32>(bitcast<f32>(r6i.x), r6.z, r6.w), r3.xyz);
    // 838: mul r6.xyz, r6.xzwx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t639 = vec3<f32>(bitcast<f32>(r6i.x), r6.z, r6.w) * vec3<f32>(1.0, -1.1, 1.0);
    r6i.x = bitcast<i32>(t639.x);
    r6.y = t639.y;
    r6.z = t639.z;
    // 839: dp3 r3.y, r6.xyzx, r7.xyzx
    r3.y = dot(vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z), vec3<f32>(bitcast<f32>(r7i.x), r7.y, r7.z));
    // 840: add r3.y, r3.y, l(6.00000024e-01)
    r3.y = r3.y + 0.6;
    // 841: mad_sat r3.y, r3.y, l(-4.16666651e+00), l(5.00000000e+00)
    r3.y = saturate(r3.y * -4.1666665 + 5.0);
    // 842: add_sat r3.z, r3.x, l(2.00000003e-01)
    r3.z = saturate(r3.x + 0.2);
    // 843: mad r3.x, -r0.y, l(-5.00000000e-01), r3.x
    r3.x = (-bitcast<f32>(r0i.y)) * -0.5 + r3.x;
    // 844: mad r0.y, -r0.y, l(-5.00000000e-01), l(1.00000000e+00)
    let t640 = (-bitcast<f32>(r0i.y)) * -0.5 + 1.0;
    r0i.y = bitcast<i32>(t640);
    // 845: div r0.y, r3.x, r0.y
    let t641 = r3.x / bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t641);
    // 846: add r1.w, r1.w, r3.z
    let t642 = bitcast<f32>(r1i.w) + r3.z;
    r1i.w = bitcast<i32>(t642);
    // 847: mul r1.w, r1.w, l(-4.00000006e-01)
    let t643 = bitcast<f32>(r1i.w) * -0.4;
    r1i.w = bitcast<i32>(t643);
    // 848: div r1.w, r1.w, r5.x
    let t644 = bitcast<f32>(r1i.w) / bitcast<f32>(r5i.x);
    r1i.w = bitcast<i32>(t644);
    // 849: add_sat r1.w, r1.w, l(4.00000006e-01)
    let t645 = saturate(bitcast<f32>(r1i.w) + 0.4);
    r1i.w = bitcast<i32>(t645);
    // 850: mul r1.w, r8.z, r1.w
    let t646 = bitcast<f32>(r8i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t646);
    // 851: mad r3.x, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    r3.x = bitcast<f32>(r8i.x) * 0.75 + 1.0;
    // 852: mul r1.w, r5.y, r1.w
    let t647 = bitcast<f32>(r5i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t647);
    // 853: mul r1.w, r3.w, r1.w
    let t648 = bitcast<f32>(r3i.w) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t648);
    // 854: add r3.z, r3.w, l(5.00000000e-01)
    r3.z = bitcast<f32>(r3i.w) + 0.5;
    // 855: min r3.z, r3.z, l(1.00000000e+00)
    r3.z = min(r3.z, 1.0);
    // 856: mul r1.w, r2.y, r1.w
    let t649 = bitcast<f32>(r2i.y) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t649);
    // 857: mad r3.w, r1.w, r2.z, l(-5.00000000e-01)
    let t650 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.z) + -0.5;
    r3i.w = bitcast<i32>(t650);
    // 858: mul r1.w, r2.z, r1.w
    let t651 = bitcast<f32>(r2i.z) * bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t651);
    // 859: mad r3.w, -r3.w, l(2.00000000e+00), l(1.00000000e+00)
    let t652 = (-bitcast<f32>(r3i.w)) * 2.0 + 1.0;
    r3i.w = bitcast<i32>(t652);
    // 860: mad r4.yzw, -r3.w, r4.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t653 = (-vec3<f32>(bitcast<f32>(r3i.w), bitcast<f32>(r3i.w), bitcast<f32>(r3i.w))) * vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.y = bitcast<i32>(t653.x);
    r4i.z = bitcast<i32>(t653.y);
    r4i.w = bitcast<i32>(t653.z);
    // 861: lt r3.w, l(5.00000000e-01), r1.w
    r3i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r1i.w));
    // 862: add r1.w, r1.w, r1.w
    let t654 = bitcast<f32>(r1i.w) + bitcast<f32>(r1i.w);
    r1i.w = bitcast<i32>(t654);
    // 863: mul r6.xyz, r15.xyzx, r1.w
    let t655 = r15.xyz * vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r6i.x = bitcast<i32>(t655.x);
    r6.y = t655.y;
    r6.z = t655.z;
    // 864: movc_sat r4.yzw, r3.w, r4.yyzw, r6.xxyz
    let t656 = saturate(select(vec3<f32>(bitcast<f32>(r6i.x), r6.y, r6.z), vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w)), (r3i.www != vec3<i32>(0i))));
    r4i.y = bitcast<i32>(t656.x);
    r4i.z = bitcast<i32>(t656.y);
    r4i.w = bitcast<i32>(t656.z);
    // 865: mad r0.xzw, r0.xxzw, r1.xxyz, r4.yyzw
    let t657 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), bitcast<f32>(r4i.w));
    r0.x = t657.x;
    r0i.z = bitcast<i32>(t657.y);
    r0i.w = bitcast<i32>(t657.z);
    // 866: mul r1.x, r0.y, l(7.69230783e-01)
    r1.x = bitcast<f32>(r0i.y) * 0.7692308;
    // 867: add r0.y, r0.y, l(2.00000003e-01)
    let t658 = bitcast<f32>(r0i.y) + 0.2;
    r0i.y = bitcast<i32>(t658);
    // 868: mul r0.y, r0.y, l(7.69230783e-01)
    let t659 = bitcast<f32>(r0i.y) * 0.7692308;
    r0i.y = bitcast<i32>(t659);
    // 869: sample_indexable(texture2d) r0.y, r0.y, t11.xyzw, s12
    let t660 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), 0.0).y;
    r0i.y = bitcast<i32>(t660);
    // 870: mad_sat r0.y, r0.y, l(1.20000005e+00), l(-3.00000012e-01)
    let t661 = saturate(bitcast<f32>(r0i.y) * 1.2 + -0.3);
    r0i.y = bitcast<i32>(t661);
    // 871: sample_indexable(texture2d) r1.x, r1.x, t11.yxzw, s12
    r1.x = textureSampleLevel(lamp_tex, ramp_samp, r1.xx, 0.0).y;
    // 872: mov_sat r1.x, r1.x
    r1.x = saturate(r1.x);
    // 873: add r1.x, -r0.y, r1.x
    r1.x = (-bitcast<f32>(r0i.y)) + r1.x;
    // 874: mad r0.y, r2.w, r1.x, r0.y
    let t662 = r2.w * r1.x + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t662);
    // 875: add r1.x, -r2.x, l(1.00000000e+00)
    r1.x = (-bitcast<f32>(r2i.x)) + 1.0;
    // 876: max r1.x, r1.x, r5.z
    r1.x = max(r1.x, bitcast<f32>(r5i.z));
    // 877: mul r0.y, r0.y, r1.x
    let t663 = bitcast<f32>(r0i.y) * r1.x;
    r0i.y = bitcast<i32>(t663);
    // 878: mul r0.y, r3.y, r0.y
    let t664 = r3.y * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t664);
    // 879: mul r0.y, r4.x, r0.y
    let t665 = bitcast<f32>(r4i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t665);
    // 880: mul r1.x, r2.y, r0.y
    r1.x = bitcast<f32>(r2i.y) * bitcast<f32>(r0i.y);
    // 881: mul r1.x, r1.x, r3.x
    r1.x = r1.x * r3.x;
    // 882: mul r0.y, r0.y, r1.x
    let t666 = bitcast<f32>(r0i.y) * r1.x;
    r0i.y = bitcast<i32>(t666);
    // 883: mul r0.y, r5.y, r0.y
    let t667 = bitcast<f32>(r5i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t667);
    // 884: mad r1.xyz, r15.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t668 = r15.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r1.x = t668.x;
    r1.y = t668.y;
    r1.z = t668.z;
    // 885: mad r3.xyw, r15.xyxz, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01)
    let t669 = r15.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r3.x = t669.x;
    r3.y = t669.y;
    r3i.w = bitcast<i32>(t669.z);
    // 886: dp3 r1.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t670 = dot(r1.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t670);
    // 887: add r4.xyz, -r1.xyzx, r1.w
    let t671 = (-r1.xyz) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r4i.x = bitcast<i32>(t671.x);
    r4i.y = bitcast<i32>(t671.y);
    r4i.z = bitcast<i32>(t671.z);
    // 888: mad r1.xyz, r4.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r1.xyzx
    let t672 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(0.3, 0.3, 0.3) + r1.xyz;
    r1.x = t672.x;
    r1.y = t672.y;
    r1.z = t672.z;
    // 889: dp3 r1.w, r3.xywx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t673 = dot(vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t673);
    // 890: add r4.xyz, -r3.xywx, r1.w
    let t674 = (-vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.w))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r4i.x = bitcast<i32>(t674.x);
    r4i.y = bitcast<i32>(t674.y);
    r4i.z = bitcast<i32>(t674.z);
    // 891: mad r3.xyw, r4.xyxz, l(-3.00000012e-01, -3.00000012e-01, 0.00000000e+00, -3.00000012e-01), r3.xyxw
    let t675 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(-0.3, -0.3, -0.3) + vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.w));
    r3.x = t675.x;
    r3.y = t675.y;
    r3i.w = bitcast<i32>(t675.z);
    // 892: add r1.xyz, r1.xyzx, -r3.xywx
    let t676 = r1.xyz + (-vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.w)));
    r1.x = t676.x;
    r1.y = t676.y;
    r1.z = t676.z;
    // 893: mad r1.xyz, r2.x, r1.xyzx, r3.xywx
    let t677 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * r1.xyz + vec3<f32>(r3.x, r3.y, bitcast<f32>(r3i.w));
    r1.x = t677.x;
    r1.y = t677.y;
    r1.z = t677.z;
    // 894: mul r1.xyz, r0.y, r1.xyzx
    let t678 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r1.xyz;
    r1.x = t678.x;
    r1.y = t678.y;
    r1.z = t678.z;
    // 895: mul r1.xyz, r3.z, r1.xyzx
    let t679 = r3.zzz * r1.xyz;
    r1.x = t679.x;
    r1.y = t679.y;
    r1.z = t679.z;
    // 896: add r2.xyw, -cb0[20].xyxz, cb1[3].xyxz
    let t680 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r2i.x = bitcast<i32>(t680.x);
    r2i.y = bitcast<i32>(t680.y);
    r2.w = t680.z;
    // 897: dp3 r0.y, r2.xywx, r2.xywx
    let t681 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.w), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), r2.w));
    r0i.y = bitcast<i32>(t681);
    // 898: sqrt r0.y, r0.y
    let t682 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t682);
    // 899: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t683 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t683);
    // 900: max r0.y, r0.y, l(0.00000000e+00)
    let t684 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t684);
    // 901: mul r1.xyz, r0.y, r1.xyzx
    let t685 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r1.xyz;
    r1.x = t685.x;
    r1.y = t685.y;
    r1.z = t685.z;
    // 902: mul r1.xyz, r2.z, r1.xyzx
    let t686 = vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.z), bitcast<f32>(r2i.z)) * r1.xyz;
    r1.x = t686.x;
    r1.y = t686.y;
    r1.z = t686.z;
    // 903: mul_sat r1.xyz, r1.xyzx, cb0[7].xyzx
    let t687 = saturate(r1.xyz * ac_light_color().xyz);
    r1.x = t687.x;
    r1.y = t687.y;
    r1.z = t687.z;
    // 904: add r0.xyz, r0.xzwx, r1.xyzx
    let t688 = vec3<f32>(r0.x, bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + r1.xyz;
    r0.x = t688.x;
    r0i.y = bitcast<i32>(t688.y);
    r0i.z = bitcast<i32>(t688.z);
    // 905: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t689 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t689.x;
    r0i.y = bitcast<i32>(t689.y);
    r0i.z = bitcast<i32>(t689.z);
    // 906: min r0.xyz, r0.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00)
    let t690 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.98, 0.98, 0.98));
    r0.x = t690.x;
    r0i.y = bitcast<i32>(t690.y);
    r0i.z = bitcast<i32>(t690.z);
    // 907: add r1.xyz, -r0.xyzx, cb3[14].xyzx
    let t691 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[14].xyz;
    r1.x = t691.x;
    r1.y = t691.y;
    r1.z = t691.z;
    // 908: mad r0.w, cb3[15].z, l(8.00000012e-01), l(2.00000003e-01)
    let t692 = m.ext[15].z * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t692);
    // 909: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t693 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r1.xyz + vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0.x = t693.x;
    r0i.y = bitcast<i32>(t693.y);
    r0i.z = bitcast<i32>(t693.z);
    // 910: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t694 = max(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0.x = t694.x;
    r0i.y = bitcast<i32>(t694.y);
    r0i.z = bitcast<i32>(t694.z);
    // 911: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t695 = min(vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0.x = t695.x;
    r0i.y = bitcast<i32>(t695.y);
    r0i.z = bitcast<i32>(t695.z);
    // 912: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t696 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1.x = t696.x;
    r1.y = t696.y;
    r1.z = t696.z;
    // 913: mul r2.xyz, r0.xyzx, r1.xyzx
    let t697 = vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * r1.xyz;
    r2i.x = bitcast<i32>(t697.x);
    r2i.y = bitcast<i32>(t697.y);
    r2i.z = bitcast<i32>(t697.z);
    // 914: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t698 = (-vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * r1.xyz + vec4<f32>(0.0).xyz;
    r0.x = t698.x;
    r0i.y = bitcast<i32>(t698.y);
    r0i.z = bitcast<i32>(t698.z);
    // 915: mov_sat r0.w, cb0[58].x
    let t699 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t699);
    // 916: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t700 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(r0.x, bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    o0.x = t700.x;
    o0.y = t700.y;
    o0.z = t700.z;
    // 917: ret
    return o0;
}

// AC/cloth, pass ShadowCaster, pixel program.
const ac_cloth_mix_cut_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_mix_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    let t53 = 0.0625 * ac_cloth_mix_cut_icb[r0i.z + 0].x;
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
    _ = ac_cloth_mix_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_cloth_mix_line(i, false, ac_main_shadow(i));
}
