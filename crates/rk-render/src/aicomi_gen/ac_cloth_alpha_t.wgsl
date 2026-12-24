// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

// AC/cloth_alpha, pass Forward, pixel program. Written by
// tools/gen_aicomi_shaders.py from the game's compiled shader, one
// instruction at a time; each line names the instruction it comes from.
// Do not edit: change the tool.

const ac_cloth_alpha_t_icb = array<vec4<f32>, 19>(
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
fn ac_cloth_alpha_t(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    r4.z = t17.z;
    // 93: dp3 r1.w, r4.xyzx, r4.xyzx
    let t18 = dot(r4.xyz, r4.xyz);
    r1i.w = bitcast<i32>(t18);
    // 94: max r1.w, r1.w, l(1.17549435e-38)
    let t19 = max(bitcast<f32>(r1i.w), 1.1754944e-38);
    r1i.w = bitcast<i32>(t19);
    // 95: rsq r1.w, r1.w
    let t20 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t20);
    // 96: mul r4.xyz, r1.w, r4.xyzx
    let t21 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r4.xyz;
    r4.x = t21.x;
    r4.y = t21.y;
    r4.z = t21.z;
    // 97: mad r5.xy, v5.xyxx, cb4[5].xyxx, cb4[5].zwzz
    let t22 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r5.x = t22.x;
    r5.y = t22.y;
    // 98: sample_indexable(texture2d) r6.xyz, r5.xyxx, t0.xywz, s1
    let t23 = ac_sample(alpha_mask_tex, 4u, r5.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r6.x = t23.x;
    r6.y = t23.y;
    r6.z = t23.z;
    // 99: mul r6.x, r6.x, r6.z
    r6.x = r6.x * r6.z;
    // 100: mad r6.xy, r6.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t24 = r6.xy * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r6.x = t24.x;
    r6.y = t24.y;
    // 101: dp2 r1.w, r6.xyxx, r6.xyxx
    let t25 = dot(r6.xy, r6.xy);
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
    // 105: max r6.z, r1.w, l(1.00000002e-16)
    r6.z = max(bitcast<f32>(r1i.w), 1.0e-16);
    // 106: mul r5.zw, r6.xxxy, cb4[21].y
    let t29 = r6.xy * m.ext[21].yy;
    r5i.z = bitcast<i32>(t29.x);
    r5.w = t29.y;
    // 107: mov_sat r1.w, cb4[21].y
    let t30 = saturate(m.ext[21].y);
    r1i.w = bitcast<i32>(t30);
    // 108: add r2.w, r6.z, l(-1.00000000e+00)
    let t31 = r6.z + -1.0;
    r2i.w = bitcast<i32>(t31);
    // 109: mad r1.w, r1.w, r2.w, l(1.00000000e+00)
    let t32 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.w) + 1.0;
    r1i.w = bitcast<i32>(t32);
    // 110: mad r7.xy, cb4[9].zwzz, v5.xyxx, cb4[9].xyxx
    let t33 = m.ext[9].zw * v5.xy + m.ext[9].xy;
    r7.x = t33.x;
    r7.y = t33.y;
    // 111: sample_indexable(texture2d) r8.xy, r7.xyxx, t1.xyzw, s3
    let t34 = ac_sample(liquid_tex, 13u, r7.xy, vec4<f32>(0.0)).xy;
    r8.x = t34.x;
    r8.y = t34.y;
    // 112: add r8.xz, r8.yyxy, l(-1.00000001e-01, 0.00000000e+00, -1.00000001e-01, 0.00000000e+00)
    let t35 = r8.yx + vec2<f32>(-0.1, -0.1);
    r8.x = t35.x;
    r8.z = t35.y;
    // 113: add_sat r8.xz, r8.xxzx, r8.xxzx
    let t36 = saturate(r8.xz + r8.xz);
    r8.x = t36.x;
    r8.z = t36.y;
    // 114: mad r9.xy, r8.xzxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t37 = r8.xz * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r9i.x = bitcast<i32>(t37.x);
    r9.y = t37.y;
    // 115: mul r8.xz, r8.xxzx, r8.xxzx
    let t38 = r8.xz * r8.xz;
    r8.x = t38.x;
    r8.z = t38.y;
    // 116: add_sat r2.w, cb4[21].z, l(-1.00000000e+00)
    let t39 = saturate(m.ext[21].z + -1.0);
    r2i.w = bitcast<i32>(t39);
    // 117: mul r8.xz, r8.xxzx, r9.xxyx
    let t40 = r8.xz * vec2<f32>(bitcast<f32>(r9i.x), r9.y);
    r8.x = t40.x;
    r8.z = t40.y;
    // 118: mad r9.xy, v5.xyxx, cb4[11].xyxx, cb4[11].zwzz
    let t41 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r9i.x = bitcast<i32>(t41.x);
    r9.y = t41.y;
    // 119: sample_indexable(texture2d) r9.xyz, r9.xyxx, t2.xyzw, s4
    let t42 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r9i.x), r9.y), vec4<f32>(0.0)).xyz;
    r9i.x = bitcast<i32>(t42.x);
    r9.y = t42.y;
    r9i.z = bitcast<i32>(t42.z);
    // 120: max r10.xyz, r9.zzyz, r9.yxxy
    let t43 = max(vec3<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.z), r9.y), vec3<f32>(r9.y, bitcast<f32>(r9i.x), bitcast<f32>(r9i.x)));
    r10.x = t43.x;
    r10.y = t43.y;
    r10.z = t43.z;
    // 121: add_sat r10.xyz, r9.xyzx, -r10.xyzx
    let t44 = saturate(vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)) + (-r10.xyz));
    r10.x = t44.x;
    r10.y = t44.y;
    r10.z = t44.z;
    // 122: add_sat r11.xyz, cb4[22].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t45 = saturate(m.ext[22].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r11i.x = bitcast<i32>(t45.x);
    r11i.y = bitcast<i32>(t45.y);
    r11i.z = bitcast<i32>(t45.z);
    // 123: add_sat r3.w, cb4[24].y, l(-1.00000000e+00)
    r3.w = saturate(m.color1.y + -1.0);
    // 124: min r9.xy, r9.yzyy, r9.xyxx
    let t46 = min(vec2<f32>(r9.y, bitcast<f32>(r9i.z)), vec2<f32>(bitcast<f32>(r9i.x), r9.y));
    r9i.x = bitcast<i32>(t46.x);
    r9.y = t46.y;
    // 125: add r9.xy, r9.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t47 = vec2<f32>(bitcast<f32>(r9i.x), r9.y) + vec2<f32>(-0.1, -0.1);
    r9i.x = bitcast<i32>(t47.x);
    r9.y = t47.y;
    // 126: mul_sat r9.xy, r9.xyxx, l(1.11111116e+00, 1.11111116e+00, 0.00000000e+00, 0.00000000e+00)
    let t48 = saturate(vec2<f32>(bitcast<f32>(r9i.x), r9.y) * vec2<f32>(1.1111112, 1.1111112));
    r9i.x = bitcast<i32>(t48.x);
    r9.y = t48.y;
    // 127: mul r2.w, r2.w, r8.x
    let t49 = bitcast<f32>(r2i.w) * r8.x;
    r2i.w = bitcast<i32>(t49);
    // 128: mul r4.w, r8.z, cb4[21].z
    r4.w = r8.z * m.ext[21].z;
    // 129: max r2.w, r2.w, r4.w
    let t50 = max(bitcast<f32>(r2i.w), r4.w);
    r2i.w = bitcast<i32>(t50);
    // 130: min r2.w, r10.x, r2.w
    let t51 = min(r10.x, bitcast<f32>(r2i.w));
    r2i.w = bitcast<i32>(t51);
    // 131: mul r11.xyz, r8.x, r11.xyzx
    let t52 = r8.xxx * vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.x = bitcast<i32>(t52.x);
    r11i.y = bitcast<i32>(t52.y);
    r11i.z = bitcast<i32>(t52.z);
    // 132: mul r12.xyz, r8.z, cb4[22].xyzx
    let t53 = r8.zzz * m.ext[22].xyz;
    r12i.x = bitcast<i32>(t53.x);
    r12i.y = bitcast<i32>(t53.y);
    r12i.z = bitcast<i32>(t53.z);
    // 133: max r11.xyz, r11.xyzx, r12.xyzx
    let t54 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r11i.x = bitcast<i32>(t54.x);
    r11i.y = bitcast<i32>(t54.y);
    r11i.z = bitcast<i32>(t54.z);
    // 134: min r4.w, r10.y, r11.x
    r4.w = min(r10.y, bitcast<f32>(r11i.x));
    // 135: add r2.w, r2.w, r4.w
    let t55 = bitcast<f32>(r2i.w) + r4.w;
    r2i.w = bitcast<i32>(t55);
    // 136: mul r3.w, r3.w, r8.x
    r3.w = r3.w * r8.x;
    // 137: mul r4.w, r8.z, cb4[24].y
    r4.w = r8.z * m.color1.y;
    // 138: max r3.w, r3.w, r4.w
    r3.w = max(r3.w, r4.w);
    // 139: min r3.w, r10.z, r3.w
    r3.w = min(r10.z, r3.w);
    // 140: add r2.w, r2.w, r3.w
    let t56 = bitcast<f32>(r2i.w) + r3.w;
    r2i.w = bitcast<i32>(t56);
    // 141: min r8.xz, r9.xxyx, r11.yyzy
    let t57 = min(vec2<f32>(bitcast<f32>(r9i.x), r9.y), vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r8.x = t57.x;
    r8.z = t57.y;
    // 142: add r2.w, r2.w, r8.x
    let t58 = bitcast<f32>(r2i.w) + r8.x;
    r2i.w = bitcast<i32>(t58);
    // 143: add r2.w, r8.z, r2.w
    let t59 = r8.z + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t59);
    // 144: min r2.w, r2.w, l(1.00000000e+00)
    let t60 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t60);
    // 145: mad r3.w, r2.w, l(2.00000000e+00), l(-3.00000012e-01)
    r3.w = bitcast<f32>(r2i.w) * 2.0 + -0.3;
    // 146: add r7.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t61 = r7.xy + vec2<f32>(0.0125, 0.0125);
    r7.z = t61.x;
    r7.w = t61.y;
    // 147: sample_indexable(texture2d) r4.w, r7.zyzz, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r7.zy, vec4<f32>(0.0)).y;
    // 148: add r4.w, -r8.y, r4.w
    r4.w = (-r8.y) + r4.w;
    // 149: mul r9.x, r3.w, r4.w
    let t62 = r3.w * r4.w;
    r9i.x = bitcast<i32>(t62);
    // 150: sample_indexable(texture2d) r4.w, r7.xwxx, t1.xzwy, s3
    r4.w = ac_sample(liquid_tex, 13u, r7.xw, vec4<f32>(0.0)).y;
    // 151: add r4.w, -r8.y, r4.w
    r4.w = (-r8.y) + r4.w;
    // 152: mul r9.y, r3.w, r4.w
    r9.y = r3.w * r4.w;
    // 153: mov r9.z, l(0)
    r9i.z = 0i;
    // 154: add r7.xyz, -r9.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t63 = (-vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z))) + vec3<f32>(0.0, 0.0, 1.0);
    r7.x = t63.x;
    r7.y = t63.y;
    r7.z = t63.z;
    // 155: dp3 r3.w, r7.xyzx, r7.xyzx
    r3.w = dot(r7.xyz, r7.xyz);
    // 156: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 157: add r2.w, r2.w, l(-1.00000001e-01)
    let t64 = bitcast<f32>(r2i.w) + -0.1;
    r2i.w = bitcast<i32>(t64);
    // 158: mul_sat r2.w, r2.w, l(1.17647064e+00)
    let t65 = saturate(bitcast<f32>(r2i.w) * 1.1764706);
    r2i.w = bitcast<i32>(t65);
    // 159: mad r4.w, r2.w, l(-2.00000000e+00), l(3.00000000e+00)
    r4.w = bitcast<f32>(r2i.w) * -2.0 + 3.0;
    // 160: mul r2.w, r2.w, r2.w
    let t66 = bitcast<f32>(r2i.w) * bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t66);
    // 161: mul r2.w, r2.w, r4.w
    let t67 = bitcast<f32>(r2i.w) * r4.w;
    r2i.w = bitcast<i32>(t67);
    // 162: min r2.w, r2.w, l(1.00000000e+00)
    let t68 = min(bitcast<f32>(r2i.w), 1.0);
    r2i.w = bitcast<i32>(t68);
    // 163: mad r7.xyz, r7.xyzx, r3.w, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t69 = r7.xyz * r3.www + vec3<f32>(-0.0, -0.0, -1.0);
    r7.x = t69.x;
    r7.y = t69.y;
    r7.z = t69.z;
    // 164: mad r7.xyz, r2.w, r7.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t70 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r7.xyz + vec3<f32>(0.0, 0.0, 1.0);
    r7.x = t70.x;
    r7.y = t70.y;
    r7.z = t70.z;
    // 165: dp3 r3.w, r7.xyzx, r7.xyzx
    r3.w = dot(r7.xyz, r7.xyz);
    // 166: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 167: mul r7.xyz, r3.w, r7.xyzx
    let t71 = r3.www * r7.xyz;
    r7.x = t71.x;
    r7.y = t71.y;
    r7.z = t71.z;
    // 168: mul r8.xyz, r1.w, r7.xyzx
    let t72 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r7.xyz;
    r8.x = t72.x;
    r8.y = t72.y;
    r8.z = t72.z;
    // 169: mad r8.xy, r5.zwzz, r7.z, r8.xyxx
    let t73 = vec2<f32>(bitcast<f32>(r5i.z), r5.w) * r7.zz + r8.xy;
    r8.x = t73.x;
    r8.y = t73.y;
    // 170: dp3 r1.w, r8.xyzx, r8.xyzx
    let t74 = dot(r8.xyz, r8.xyz);
    r1i.w = bitcast<i32>(t74);
    // 171: rsq r1.w, r1.w
    let t75 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t75);
    // 172: mul r8.xyz, r1.w, r8.xyzx
    let t76 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r8.xyz;
    r8.x = t76.x;
    r8.y = t76.y;
    r8.z = t76.z;
    // 173: mov r9.x, v6.x
    r9i.x = bitcast<i32>(v6.x);
    // 174: mov r9.y, v8.x
    r9.y = v8.x;
    // 175: mov r9.z, v7.x
    r9i.z = bitcast<i32>(v7.x);
    // 176: dp3 r10.x, r9.xyzx, r8.xyzx
    r10.x = dot(vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)), r8.xyz);
    // 177: mov r11.x, v6.y
    r11i.x = bitcast<i32>(v6.y);
    // 178: mov r11.y, v8.y
    r11i.y = bitcast<i32>(v8.y);
    // 179: mov r11.z, v7.y
    r11i.z = bitcast<i32>(v7.y);
    // 180: dp3 r10.y, r11.xyzx, r8.xyzx
    r10.y = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r8.xyz);
    // 181: mov r12.x, v6.z
    r12i.x = bitcast<i32>(v6.z);
    // 182: mov r12.y, v8.z
    r12i.y = bitcast<i32>(v8.z);
    // 183: mov r12.z, v7.z
    r12i.z = bitcast<i32>(v7.z);
    // 184: dp3 r10.z, r12.xyzx, r8.xyzx
    r10.z = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), r8.xyz);
    // 185: dp3 r1.w, r10.xyzx, r10.xyzx
    let t77 = dot(r10.xyz, r10.xyz);
    r1i.w = bitcast<i32>(t77);
    // 186: rsq r1.w, r1.w
    let t78 = inverseSqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t78);
    // 187: mul r8.xyz, r1.w, r10.xyzx
    let t79 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r10.xyz;
    r8.x = t79.x;
    r8.y = t79.y;
    r8.z = t79.z;
    // 188: dp3 r1.w, r4.xyzx, r8.xyzx
    let t80 = dot(r4.xyz, r8.xyz);
    r1i.w = bitcast<i32>(t80);
    arp.n = r8.xyz;
    // 189: mad r4.xyz, r3.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r1.xyzx
    let t81 = r3.xyz * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r4.x = t81.x;
    r4.y = t81.y;
    r4.z = t81.z;
    // 190: dp3 r3.w, r4.xyzx, r4.xyzx
    r3.w = dot(r4.xyz, r4.xyz);
    // 191: max r3.w, r3.w, l(1.17549435e-38)
    r3.w = max(r3.w, 1.1754944e-38);
    // 192: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 193: mul r4.xyz, r3.w, r4.xyzx
    let t82 = r3.www * r4.xyz;
    r4.x = t82.x;
    r4.y = t82.y;
    r4.z = t82.z;
    // 194: dp3 r3.w, r4.xyzx, r8.xyzx
    r3.w = dot(r4.xyz, r8.xyz);
    // 195: sample_indexable(texture2d) r4.xy, r5.xyxx, t3.xyzw, s5
    let t83 = ac_sample(detail_tex, 2u, r5.xy, vec4<f32>(0.0)).xy;
    r4.x = t83.x;
    r4.y = t83.y;
    // 196: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 197: mad r10.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t84 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r10.x = t84.x;
    r10.y = t84.y;
    r10.z = t84.z;
    // 198: add r1.w, r1.w, l(-9.49999988e-01)
    let t85 = bitcast<f32>(r1i.w) + -0.95;
    r1i.w = bitcast<i32>(t85);
    // 199: mul_sat r1.w, r1.w, l(3.00000000e+00)
    let t86 = saturate(bitcast<f32>(r1i.w) * 3.0);
    r1i.w = bitcast<i32>(t86);
    // 200: mad_sat r3.w, r3.w, l(-3.00000012e-01), l(1.50000006e-01)
    r3.w = saturate(r3.w * -0.3 + 0.15);
    // 201: max r1.w, r1.w, r3.w
    let t87 = max(bitcast<f32>(r1i.w), r3.w);
    r1i.w = bitcast<i32>(t87);
    // 202: mul r10.xyz, r1.w, r10.xyzx
    let t88 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * r10.xyz;
    r10.x = t88.x;
    r10.y = t88.y;
    r10.z = t88.z;
    // 203: mul r10.xyz, r4.y, r10.xyzx
    let t89 = r4.yyy * r10.xyz;
    r10.x = t89.x;
    r10.y = t89.y;
    r10.z = t89.z;
    // 204: sample_b_indexable(texture2d) r13.xyzw, r5.xyxx, t4.xyzw, s2, cb4[23].y
    let t90 = ac_sample_bias(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[23].y).xyzw;
    r13i.x = bitcast<i32>(t90.x);
    r13i.y = bitcast<i32>(t90.y);
    r13i.z = bitcast<i32>(t90.z);
    r13.w = t90.w;
    // 205: mad r4.zw, v5.xxxy, cb4[13].xxxy, cb4[13].zzzw
    let t91 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r4.z = t91.x;
    r4.w = t91.y;
    // 206: sample_indexable(texture2d) r14.xyz, r4.zwzz, t5.xyzw, s6
    let t92 = ac_sample(color_mask_tex, 1u, r4.zw, vec4<f32>(0.0)).xyz;
    r14i.x = bitcast<i32>(t92.x);
    r14i.y = bitcast<i32>(t92.y);
    r14i.z = bitcast<i32>(t92.z);
    // 207: add r15.xyz, cb4[3].xyzx, -cb4[7].xyzx
    let t93 = m.ext[3].xyz + (-m.ext[7].xyz);
    r15i.x = bitcast<i32>(t93.x);
    r15i.y = bitcast<i32>(t93.y);
    r15i.z = bitcast<i32>(t93.z);
    // 208: mad r15.xyz, r14.x, r15.xyzx, cb4[7].xyzx
    let t94 = vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + m.ext[7].xyz;
    r15i.x = bitcast<i32>(t94.x);
    r15i.y = bitcast<i32>(t94.y);
    r15i.z = bitcast<i32>(t94.z);
    // 209: add r16.xyz, -r15.xyzx, cb4[12].xyzx
    let t95 = (-vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z))) + m.ext[12].xyz;
    r16i.x = bitcast<i32>(t95.x);
    r16i.y = bitcast<i32>(t95.y);
    r16i.z = bitcast<i32>(t95.z);
    // 210: mad r14.xyw, r14.y, r16.xyxz, r15.xyxz
    let t96 = vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y)) * vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r14i.x = bitcast<i32>(t96.x);
    r14i.y = bitcast<i32>(t96.y);
    r14i.w = bitcast<i32>(t96.z);
    // 211: add r15.xyz, -r14.xywx, cb4[8].xyzx
    let t97 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + m.ext[8].xyz;
    r15i.x = bitcast<i32>(t97.x);
    r15i.y = bitcast<i32>(t97.y);
    r15i.z = bitcast<i32>(t97.z);
    // 212: mad r14.xyz, r14.z, r15.xyzx, r14.xywx
    let t98 = vec3<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t98.x);
    r14i.y = bitcast<i32>(t98.y);
    r14i.z = bitcast<i32>(t98.z);
    // 213: mul r4.zw, r8.y, cb0[65].xxxy
    let t99 = r8.yy * ac_view_col(1).xy;
    r4.z = t99.x;
    r4.w = t99.y;
    // 214: mad r4.zw, cb0[64].xxxy, r8.x, r4.zzzw
    let t100 = ac_view_col(0).xy * r8.xx + r4.zw;
    r4.z = t100.x;
    r4.w = t100.y;
    // 215: mad r4.zw, cb0[66].xxxy, r8.z, r4.zzzw
    let t101 = ac_view_col(2).xy * r8.zz + r4.zw;
    r4.z = t101.x;
    r4.w = t101.y;
    // 216: mad r4.zw, r4.zzzw, l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), l(0.00000000e+00, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01)
    let t102 = r4.zw * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4.z = t102.x;
    r4.w = t102.y;
    // 217: sample_indexable(texture2d) r15.xyzw, r4.zwzz, t6.xyzw, s9
    let t103 = ac_sample(over1_tex, 5u, r4.zw, vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t103.x);
    r15i.y = bitcast<i32>(t103.y);
    r15i.z = bitcast<i32>(t103.z);
    r15i.w = bitcast<i32>(t103.w);
    // 218: ne r1.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb4[23].x
    r1i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[23].x);
    // 219: mul r14.xyz, r13.xyzx, r14.xyzx
    let t104 = vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t104.x);
    r14i.y = bitcast<i32>(t104.y);
    r14i.z = bitcast<i32>(t104.z);
    // 220: movc r13.xyz, r1.w, r14.xyzx, r13.xyzx
    let t105 = select(r13i.xyz, r14i.xyz, (r1i.www != vec3<i32>(0i)));
    r13i.x = t105.x;
    r13i.y = t105.y;
    r13i.z = t105.z;
    // 221: sample_indexable(texture2d) r14.xyz, r5.xyxx, t7.xyzw, s10
    let t106 = ac_sample(over4_tex, 8u, r5.xy, vec4<f32>(1.0)).xyz;
    r14i.x = bitcast<i32>(t106.x);
    r14i.y = bitcast<i32>(t106.y);
    r14i.z = bitcast<i32>(t106.z);
    // 222: mul r5.zw, r14.xxxy, cb4[23].zzzw
    let t107 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * m.ext[23].zw;
    r5i.z = bitcast<i32>(t107.x);
    r5.w = t107.y;
    // 223: mul_sat r1.w, r15.w, r5.z
    let t108 = saturate(bitcast<f32>(r15i.w) * bitcast<f32>(r5i.z));
    r1i.w = bitcast<i32>(t108);
    // 224: lt r14.xyw, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 5.00000000e-01), r15.xyxz
    let t109 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r14i.x = t109.x;
    r14i.y = t109.y;
    r14i.w = t109.z;
    // 225: mad r16.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xyzx
    let t110 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r16i.x = bitcast<i32>(t110.x);
    r16i.y = bitcast<i32>(t110.y);
    r16i.z = bitcast<i32>(t110.z);
    // 226: add r16.xyz, r16.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t111 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r16i.x = bitcast<i32>(t111.x);
    r16i.y = bitcast<i32>(t111.y);
    r16i.z = bitcast<i32>(t111.z);
    // 227: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t112 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t112.x);
    r15i.y = bitcast<i32>(t112.y);
    r15i.z = bitcast<i32>(t112.z);
    // 228: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r13.xyzx
    let t113 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r15i.x = bitcast<i32>(t113.x);
    r15i.y = bitcast<i32>(t113.y);
    r15i.z = bitcast<i32>(t113.z);
    // 229: movc r14.xyw, r14.xyxw, r16.xyxz, r15.xyxz
    let t114 = select(r15i.xyz, r16i.xyz, (r14i.xyw != vec3<i32>(0i)));
    r14i.x = t114.x;
    r14i.y = t114.y;
    r14i.w = t114.z;
    // 230: add r14.xyw, -r13.xyxz, r14.xyxw
    let t115 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r14i.x = bitcast<i32>(t115.x);
    r14i.y = bitcast<i32>(t115.y);
    r14i.w = bitcast<i32>(t115.z);
    // 231: mad_sat r14.xyw, r1.w, r14.xyxw, r13.xyxz
    let t116 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z)));
    r14i.x = bitcast<i32>(t116.x);
    r14i.y = bitcast<i32>(t116.y);
    r14i.w = bitcast<i32>(t116.z);
    // 232: sample_indexable(texture2d) r15.xyzw, r4.zwzz, t8.xyzw, s8
    let t117 = ac_sample(over2_tex, 6u, r4.zw, vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t117.x);
    r15i.y = bitcast<i32>(t117.y);
    r15i.z = bitcast<i32>(t117.z);
    r15i.w = bitcast<i32>(t117.w);
    // 233: mul_sat r1.w, r5.w, r15.w
    let t118 = saturate(r5.w * bitcast<f32>(r15i.w));
    r1i.w = bitcast<i32>(t118);
    // 234: lt r16.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r15.xyzx
    let t119 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = t119.x;
    r16i.y = t119.y;
    r16i.z = t119.z;
    // 235: mad r17.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t120 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r17i.x = bitcast<i32>(t120.x);
    r17i.y = bitcast<i32>(t120.y);
    r17i.z = bitcast<i32>(t120.z);
    // 236: add r17.xyz, r17.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t121 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t121.x);
    r17i.y = bitcast<i32>(t121.y);
    r17i.z = bitcast<i32>(t121.z);
    // 237: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t122 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t122.x);
    r15i.y = bitcast<i32>(t122.y);
    r15i.z = bitcast<i32>(t122.z);
    // 238: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t123 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r15i.x = bitcast<i32>(t123.x);
    r15i.y = bitcast<i32>(t123.y);
    r15i.z = bitcast<i32>(t123.z);
    // 239: movc r15.xyz, r16.xyzx, r17.xyzx, r15.xyzx
    let t124 = select(r15i.xyz, r17i.xyz, (r16i.xyz != vec3<i32>(0i)));
    r15i.x = t124.x;
    r15i.y = t124.y;
    r15i.z = t124.z;
    // 240: add r15.xyz, -r14.xywx, r15.xyzx
    let t125 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t125.x);
    r15i.y = bitcast<i32>(t125.y);
    r15i.z = bitcast<i32>(t125.z);
    // 241: mad_sat r14.xyw, r1.w, r15.xyxz, r14.xyxw
    let t126 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)));
    r14i.x = bitcast<i32>(t126.x);
    r14i.y = bitcast<i32>(t126.y);
    r14i.w = bitcast<i32>(t126.z);
    // 242: sample_indexable(texture2d) r15.xyzw, r4.zwzz, t9.xyzw, s7
    let t127 = ac_sample(over3_tex, 7u, r4.zw, vec4<f32>(0.0)).xyzw;
    r15i.x = bitcast<i32>(t127.x);
    r15i.y = bitcast<i32>(t127.y);
    r15i.z = bitcast<i32>(t127.z);
    r15i.w = bitcast<i32>(t127.w);
    // 243: mul r1.w, r14.z, cb4[19].y
    let t128 = bitcast<f32>(r14i.z) * m.ext[19].y;
    r1i.w = bitcast<i32>(t128);
    // 244: mul_sat r1.w, r15.w, r1.w
    let t129 = saturate(bitcast<f32>(r15i.w) * bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t129);
    // 245: lt r16.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r15.xyzx
    let t130 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)));
    r16i.x = t130.x;
    r16i.y = t130.y;
    r16i.z = t130.z;
    // 246: mad r17.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t131 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r17i.x = bitcast<i32>(t131.x);
    r17i.y = bitcast<i32>(t131.y);
    r17i.z = bitcast<i32>(t131.z);
    // 247: add r17.xyz, r17.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t132 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t132.x);
    r17i.y = bitcast<i32>(t132.y);
    r17i.z = bitcast<i32>(t132.z);
    // 248: add r15.xyz, r15.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t133 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r15i.x = bitcast<i32>(t133.x);
    r15i.y = bitcast<i32>(t133.y);
    r15i.z = bitcast<i32>(t133.z);
    // 249: mad r15.xyz, r15.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r14.xywx
    let t134 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w));
    r15i.x = bitcast<i32>(t134.x);
    r15i.y = bitcast<i32>(t134.y);
    r15i.z = bitcast<i32>(t134.z);
    // 250: movc r15.xyz, r16.xyzx, r17.xyzx, r15.xyzx
    let t135 = select(r15i.xyz, r17i.xyz, (r16i.xyz != vec3<i32>(0i)));
    r15i.x = t135.x;
    r15i.y = t135.y;
    r15i.z = t135.z;
    // 251: add r15.xyz, -r14.xywx, r15.xyzx
    let t136 = (-vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w))) + vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z));
    r15i.x = bitcast<i32>(t136.x);
    r15i.y = bitcast<i32>(t136.y);
    r15i.z = bitcast<i32>(t136.z);
    // 252: mad_sat r14.xyz, r1.w, r15.xyzx, r14.xywx
    let t137 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.w)));
    r14i.x = bitcast<i32>(t137.x);
    r14i.y = bitcast<i32>(t137.y);
    r14i.z = bitcast<i32>(t137.z);
    // 253: add r14.xyz, -r13.xyzx, r14.xyzx
    let t138 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t138.x);
    r14i.y = bitcast<i32>(t138.y);
    r14i.z = bitcast<i32>(t138.z);
    // 254: mad r13.xyz, cb4[24].x, r14.xyzx, r13.xyzx
    let t139 = m.color1.xxx * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t139.x);
    r13i.y = bitcast<i32>(t139.y);
    r13i.z = bitcast<i32>(t139.z);
    // 255: sample_indexable(texture2d) r4.zw, r5.xyxx, t10.ywxz, s11
    let t140 = ac_sample(line_tex, 3u, r5.xy, vec4<f32>(0.0)).xz;
    r4.z = t140.x;
    r4.w = t140.y;
    // 256: mul r1.w, r4.z, cb4[2].w
    let t141 = r4.z * m.ext[2].w;
    r1i.w = bitcast<i32>(t141);
    // 257: add r14.xyz, -r13.xyzx, cb4[2].xyzx
    let t142 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + m.ext[2].xyz;
    r14i.x = bitcast<i32>(t142.x);
    r14i.y = bitcast<i32>(t142.y);
    r14i.z = bitcast<i32>(t142.z);
    // 258: mad r13.xyz, r1.w, r14.xyzx, r13.xyzx
    let t143 = vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r13i.x = bitcast<i32>(t143.x);
    r13i.y = bitcast<i32>(t143.y);
    r13i.z = bitcast<i32>(t143.z);
    // 259: mad r14.xyz, r2.w, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t144 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r14i.x = bitcast<i32>(t144.x);
    r14i.y = bitcast<i32>(t144.y);
    r14i.z = bitcast<i32>(t144.z);
    // 260: dp3 r15.x, r9.xyzx, r7.xyzx
    let t145 = dot(vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)), r7.xyz);
    r15i.x = bitcast<i32>(t145);
    // 261: dp3 r15.y, r11.xyzx, r7.xyzx
    let t146 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r7.xyz);
    r15i.y = bitcast<i32>(t146);
    // 262: dp3 r15.z, r12.xyzx, r7.xyzx
    let t147 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), r7.xyz);
    r15i.z = bitcast<i32>(t147);
    // 263: dp3 r1.w, r15.xyzx, r1.xyzx
    let t148 = dot(vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r1i.w = bitcast<i32>(t148);
    // 264: add r1.w, -r1.w, l(1.00000000e+00)
    let t149 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t149);
    // 265: max r3.w, r1.w, l(9.99999975e-05)
    r3.w = max(bitcast<f32>(r1i.w), 0.0001);
    // 266: mul r4.z, r3.w, r3.w
    r4.z = r3.w * r3.w;
    // 267: mul r3.w, r3.w, r4.z
    r3.w = r3.w * r4.z;
    // 268: mad r3.w, r3.w, l(1.20000000e+01), l(3.00000012e-01)
    r3.w = r3.w * 12.0 + 0.3;
    // 269: mul r7.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    r7 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    // 270: round_ni r15.xyzw, r7.xyzw
    let t150 = floor(r7.xyzw);
    r15i.x = bitcast<i32>(t150.x);
    r15i.y = bitcast<i32>(t150.y);
    r15i.z = bitcast<i32>(t150.z);
    r15i.w = bitcast<i32>(t150.w);
    // 271: frc r7.xyzw, r7.xyzw
    r7 = fract(r7.xyzw);
    // 272: mul r16.xyzw, r7.xyzw, r7.xyzw
    let t151 = r7.xyzw * r7.xyzw;
    r16i.x = bitcast<i32>(t151.x);
    r16i.y = bitcast<i32>(t151.y);
    r16i.z = bitcast<i32>(t151.z);
    r16i.w = bitcast<i32>(t151.w);
    // 273: mad r7.xyzw, -r7.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    r7 = (-r7.xyzw) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    // 274: mul r17.xyzw, r7.xyzw, r16.xyzw
    let t152 = r7.xyzw * vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w));
    r17i.x = bitcast<i32>(t152.x);
    r17i.y = bitcast<i32>(t152.y);
    r17i.z = bitcast<i32>(t152.z);
    r17i.w = bitcast<i32>(t152.w);
    // 275: add r18.xyzw, r15.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t153 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r18i.x = bitcast<i32>(t153.x);
    r18i.y = bitcast<i32>(t153.y);
    r18i.z = bitcast<i32>(t153.z);
    r18i.w = bitcast<i32>(t153.w);
    // 276: add r19.xyzw, r15.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    r19 = vec4<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    // 277: dp2 r4.z, r15.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r4.z = dot(vec2<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y)), vec2<f32>(12.9898, 78.233));
    // 278: sincos r4.z, null, r4.z
    let sc278_sin = sin(r4.z);
    r4.z = sc278_sin;
    // 279: mul r4.z, r4.z, l(4.37585469e+04)
    r4.z = r4.z * 43758.547;
    // 280: frc r4.z, r4.z
    r4.z = fract(r4.z);
    // 281: dp2 r5.z, r18.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t154 = dot(vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)), vec2<f32>(12.9898, 78.233));
    r5i.z = bitcast<i32>(t154);
    // 282: sincos r5.z, null, r5.z
    let sc282_sin = sin(bitcast<f32>(r5i.z));
    let t155 = sc282_sin;
    r5i.z = bitcast<i32>(t155);
    // 283: mul r5.z, r5.z, l(4.37585469e+04)
    let t156 = bitcast<f32>(r5i.z) * 43758.547;
    r5i.z = bitcast<i32>(t156);
    // 284: dp2 r5.w, r18.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.w = dot(vec2<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)), vec2<f32>(12.9898, 78.233));
    // 285: sincos r5.w, null, r5.w
    let sc285_sin = sin(r5.w);
    r5.w = sc285_sin;
    // 286: mul r5.w, r5.w, l(4.37585469e+04)
    r5.w = r5.w * 43758.547;
    // 287: frc r5.zw, r5.zzzw
    let t157 = fract(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r5i.z = bitcast<i32>(t157.x);
    r5.w = t157.y;
    // 288: dp2 r6.w, r19.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(r19.xy, vec2<f32>(12.9898, 78.233));
    // 289: sincos r6.w, null, r6.w
    let sc289_sin = sin(r6.w);
    r6.w = sc289_sin;
    // 290: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 291: frc r6.w, r6.w
    r6.w = fract(r6.w);
    // 292: mad r7.xyzw, -r16.xyzw, r7.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    r7 = (-vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y), bitcast<f32>(r16i.z), bitcast<f32>(r16i.w))) * r7.xyzw + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    // 293: mul r5.z, r5.z, r17.x
    let t158 = bitcast<f32>(r5i.z) * bitcast<f32>(r17i.x);
    r5i.z = bitcast<i32>(t158);
    // 294: mad r4.z, r7.x, r4.z, r5.z
    r4.z = r7.x * r4.z + bitcast<f32>(r5i.z);
    // 295: mul r5.z, r6.w, r17.x
    let t159 = r6.w * bitcast<f32>(r17i.x);
    r5i.z = bitcast<i32>(t159);
    // 296: mad r5.z, r7.x, r5.w, r5.z
    let t160 = r7.x * r5.w + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t160);
    // 297: mul r5.z, r5.z, r17.y
    let t161 = bitcast<f32>(r5i.z) * bitcast<f32>(r17i.y);
    r5i.z = bitcast<i32>(t161);
    // 298: mad r4.z, r7.y, r4.z, r5.z
    r4.z = r7.y * r4.z + bitcast<f32>(r5i.z);
    // 299: add r16.xyzw, r15.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t162 = vec4<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w), bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r16i.x = bitcast<i32>(t162.x);
    r16i.y = bitcast<i32>(t162.y);
    r16i.z = bitcast<i32>(t162.z);
    r16i.w = bitcast<i32>(t162.w);
    // 300: dp2 r5.z, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t163 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    r5i.z = bitcast<i32>(t163);
    // 301: sincos r5.z, null, r5.z
    let sc301_sin = sin(bitcast<f32>(r5i.z));
    let t164 = sc301_sin;
    r5i.z = bitcast<i32>(t164);
    // 302: mul r5.z, r5.z, l(4.37585469e+04)
    let t165 = bitcast<f32>(r5i.z) * 43758.547;
    r5i.z = bitcast<i32>(t165);
    // 303: dp2 r5.w, r19.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r5.w = dot(r19.zw, vec2<f32>(12.9898, 78.233));
    // 304: sincos r5.w, null, r5.w
    let sc304_sin = sin(r5.w);
    r5.w = sc304_sin;
    // 305: mul r5.w, r5.w, l(4.37585469e+04)
    r5.w = r5.w * 43758.547;
    // 306: frc r5.zw, r5.zzzw
    let t166 = fract(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r5i.z = bitcast<i32>(t166.x);
    r5.w = t166.y;
    // 307: dp2 r6.w, r16.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(12.9898, 78.233));
    // 308: sincos r6.w, null, r6.w
    let sc308_sin = sin(r6.w);
    r6.w = sc308_sin;
    // 309: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 310: frc r6.w, r6.w
    r6.w = fract(r6.w);
    // 311: dp2 r7.x, r16.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r7.x = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(12.9898, 78.233));
    // 312: sincos r7.x, null, r7.x
    let sc312_sin = sin(r7.x);
    r7.x = sc312_sin;
    // 313: mul r7.x, r7.x, l(4.37585469e+04)
    r7.x = r7.x * 43758.547;
    // 314: frc r7.x, r7.x
    r7.x = fract(r7.x);
    // 315: mul r5.w, r5.w, r17.z
    r5.w = r5.w * bitcast<f32>(r17i.z);
    // 316: mad r5.z, r7.z, r5.z, r5.w
    let t167 = r7.z * bitcast<f32>(r5i.z) + r5.w;
    r5i.z = bitcast<i32>(t167);
    // 317: mul r5.w, r7.x, r17.z
    r5.w = r7.x * bitcast<f32>(r17i.z);
    // 318: mad r5.w, r7.z, r6.w, r5.w
    r5.w = r7.z * r6.w + r5.w;
    // 319: mul r5.w, r5.w, r17.w
    r5.w = r5.w * bitcast<f32>(r17i.w);
    // 320: mad r5.z, r7.w, r5.z, r5.w
    let t168 = r7.w * bitcast<f32>(r5i.z) + r5.w;
    r5i.z = bitcast<i32>(t168);
    // 321: mul r5.z, r5.z, l(2.50000000e-01)
    let t169 = bitcast<f32>(r5i.z) * 0.25;
    r5i.z = bitcast<i32>(t169);
    // 322: mad r4.z, r4.z, l(1.25000000e-01), r5.z
    r4.z = r4.z * 0.125 + bitcast<f32>(r5i.z);
    // 323: mul r5.zw, v5.xxxy, l(0.00000000e+00, 0.00000000e+00, 3.20000000e+01, 3.20000000e+01)
    let t170 = v5.xy * vec2<f32>(32.0, 32.0);
    r5i.z = bitcast<i32>(t170.x);
    r5.w = t170.y;
    // 324: round_ni r7.xy, r5.zwzz
    let t171 = floor(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r7.x = t171.x;
    r7.y = t171.y;
    // 325: frc r5.zw, r5.zzzw
    let t172 = fract(vec2<f32>(bitcast<f32>(r5i.z), r5.w));
    r5i.z = bitcast<i32>(t172.x);
    r5.w = t172.y;
    // 326: mul r7.zw, r5.zzzw, r5.zzzw
    let t173 = vec2<f32>(bitcast<f32>(r5i.z), r5.w) * vec2<f32>(bitcast<f32>(r5i.z), r5.w);
    r7.z = t173.x;
    r7.w = t173.y;
    // 327: mad r5.zw, -r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(0.00000000e+00, 0.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t174 = (-vec2<f32>(bitcast<f32>(r5i.z), r5.w)) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r5i.z = bitcast<i32>(t174.x);
    r5.w = t174.y;
    // 328: mul r15.xy, r5.zwzz, r7.zwzz
    let t175 = vec2<f32>(bitcast<f32>(r5i.z), r5.w) * r7.zw;
    r15i.x = bitcast<i32>(t175.x);
    r15i.y = bitcast<i32>(t175.y);
    // 329: add r16.xyzw, r7.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t176 = r7.xyxy + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r16i.x = bitcast<i32>(t176.x);
    r16i.y = bitcast<i32>(t176.y);
    r16i.z = bitcast<i32>(t176.z);
    r16i.w = bitcast<i32>(t176.w);
    // 330: add r15.zw, r7.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t177 = r7.xy + vec2<f32>(1.0, 1.0);
    r15i.z = bitcast<i32>(t177.x);
    r15i.w = bitcast<i32>(t177.y);
    // 331: dp2 r6.w, r7.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r6.w = dot(r7.xy, vec2<f32>(12.9898, 78.233));
    // 332: sincos r6.w, null, r6.w
    let sc332_sin = sin(r6.w);
    r6.w = sc332_sin;
    // 333: mul r6.w, r6.w, l(4.37585469e+04)
    r6.w = r6.w * 43758.547;
    // 334: frc r6.w, r6.w
    r6.w = fract(r6.w);
    // 335: dp2 r7.x, r16.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r7.x = dot(vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.y)), vec2<f32>(12.9898, 78.233));
    // 336: sincos r7.x, null, r7.x
    let sc336_sin = sin(r7.x);
    r7.x = sc336_sin;
    // 337: mul r7.x, r7.x, l(4.37585469e+04)
    r7.x = r7.x * 43758.547;
    // 338: dp2 r7.y, r16.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r7.y = dot(vec2<f32>(bitcast<f32>(r16i.z), bitcast<f32>(r16i.w)), vec2<f32>(12.9898, 78.233));
    // 339: sincos r7.y, null, r7.y
    let sc339_sin = sin(r7.y);
    r7.y = sc339_sin;
    // 340: mul r7.y, r7.y, l(4.37585469e+04)
    r7.y = r7.y * 43758.547;
    // 341: frc r7.xy, r7.xyxx
    let t178 = fract(r7.xy);
    r7.x = t178.x;
    r7.y = t178.y;
    // 342: dp2 r9.w, r15.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t179 = dot(vec2<f32>(bitcast<f32>(r15i.z), bitcast<f32>(r15i.w)), vec2<f32>(12.9898, 78.233));
    r9i.w = bitcast<i32>(t179);
    // 343: sincos r9.w, null, r9.w
    let sc343_sin = sin(bitcast<f32>(r9i.w));
    let t180 = sc343_sin;
    r9i.w = bitcast<i32>(t180);
    // 344: mul r9.w, r9.w, l(4.37585469e+04)
    let t181 = bitcast<f32>(r9i.w) * 43758.547;
    r9i.w = bitcast<i32>(t181);
    // 345: frc r9.w, r9.w
    let t182 = fract(bitcast<f32>(r9i.w));
    r9i.w = bitcast<i32>(t182);
    // 346: mad r5.zw, -r7.zzzw, r5.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t183 = (-r7.zw) * vec2<f32>(bitcast<f32>(r5i.z), r5.w) + vec2<f32>(1.0, 1.0);
    r5i.z = bitcast<i32>(t183.x);
    r5.w = t183.y;
    // 347: mul r7.x, r7.x, r15.x
    r7.x = r7.x * bitcast<f32>(r15i.x);
    // 348: mad r6.w, r5.z, r6.w, r7.x
    r6.w = bitcast<f32>(r5i.z) * r6.w + r7.x;
    // 349: mul r7.x, r9.w, r15.x
    r7.x = bitcast<f32>(r9i.w) * bitcast<f32>(r15i.x);
    // 350: mad r5.z, r5.z, r7.y, r7.x
    let t184 = bitcast<f32>(r5i.z) * r7.y + r7.x;
    r5i.z = bitcast<i32>(t184);
    // 351: mul r5.z, r5.z, r15.y
    let t185 = bitcast<f32>(r5i.z) * bitcast<f32>(r15i.y);
    r5i.z = bitcast<i32>(t185);
    // 352: mad r5.z, r5.w, r6.w, r5.z
    let t186 = r5.w * r6.w + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t186);
    // 353: mad r4.z, r5.z, l(5.00000000e-01), r4.z
    r4.z = bitcast<f32>(r5i.z) * 0.5 + r4.z;
    // 354: min r3.w, r3.w, l(1.00000000e+00)
    r3.w = min(r3.w, 1.0);
    // 355: mul r4.z, r4.z, l(7.50000000e-01)
    r4.z = r4.z * 0.75;
    // 356: max r3.w, r3.w, r4.z
    r3.w = max(r3.w, r4.z);
    // 357: add r7.xyz, -r13.xyzx, r14.xyzx
    let t187 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r7.x = t187.x;
    r7.y = t187.y;
    r7.z = t187.z;
    // 358: mad r7.xyz, r3.w, r7.xyzx, r13.xyzx
    let t188 = r3.www * r7.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r7.x = t188.x;
    r7.y = t188.y;
    r7.z = t188.z;
    // 359: mul_sat r1.w, r1.w, l(2.40000000e+01)
    let t189 = saturate(bitcast<f32>(r1i.w) * 24.0);
    r1i.w = bitcast<i32>(t189);
    // 360: add r1.w, -r1.w, l(1.00000000e+00)
    let t190 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t190);
    // 361: add_sat r7.xyz, r1.w, r7.xyzx
    let t191 = saturate(vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w)) + r7.xyz);
    r7.x = t191.x;
    r7.y = t191.y;
    r7.z = t191.z;
    // 362: add r7.xyz, -r13.xyzx, r7.xyzx
    let t192 = (-vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z))) + r7.xyz;
    r7.x = t192.x;
    r7.y = t192.y;
    r7.z = t192.z;
    // 363: mad r7.xyz, r2.w, r7.xyzx, r13.xyzx
    let t193 = vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r7.xyz + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r7.x = t193.x;
    r7.y = t193.y;
    r7.z = t193.z;
    // 364: dp3 r1.w, r1.xyzx, r8.xyzx
    let t194 = dot(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), r8.xyz);
    r1i.w = bitcast<i32>(t194);
    // 365: mul r3.w, cb4[19].z, l(3.00000012e-01)
    r3.w = m.ext[19].z * 0.3;
    // 366: max r3.w, r3.w, cb4[22].w
    r3.w = max(r3.w, m.ext[22].w);
    // 367: mad_sat r4.z, r1.w, l(-3.49999994e-01), l(9.49999988e-01)
    r4.z = saturate(bitcast<f32>(r1i.w) * -0.35 + 0.95);
    // 368: mad r14.xyz, r7.xyzx, r4.z, -r7.xyzx
    let t195 = r7.xyz * r4.zzz + (-r7.xyz);
    r14i.x = bitcast<i32>(t195.x);
    r14i.y = bitcast<i32>(t195.y);
    r14i.z = bitcast<i32>(t195.z);
    // 369: mad r7.xyz, r3.w, r14.xyzx, r7.xyzx
    let t196 = r3.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)) + r7.xyz;
    r7.x = t196.x;
    r7.y = t196.y;
    r7.z = t196.z;
    // 370: mad_sat r7.xyw, cb4[22].w, r10.yzyx, r7.yzyx
    let t197 = saturate(m.ext[22].www * r10.yzx + r7.yzx);
    r7.x = t197.x;
    r7.y = t197.y;
    r7.w = t197.z;
    // 371: dp3 r3.w, r7.wxyw, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r3.w = dot(r7.wxy, vec3<f32>(0.299, 0.587, 0.114));
    // 372: add r10.xyz, -r7.wxyw, r3.w
    let t198 = (-r7.wxy) + r3.www;
    r10.x = t198.x;
    r10.y = t198.y;
    r10.z = t198.z;
    // 373: mad r10.xyz, r10.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r7.wxyw
    let t199 = r10.xyz * vec3<f32>(-0.5, -0.5, -0.5) + r7.wxy;
    r10.x = t199.x;
    r10.y = t199.y;
    r10.z = t199.z;
    // 374: add r14.xyz, r1.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t200 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r14i.x = bitcast<i32>(t200.x);
    r14i.y = bitcast<i32>(t200.y);
    r14i.z = bitcast<i32>(t200.z);
    // 375: dp3 r3.w, r14.xyzx, r14.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)));
    // 376: rsq r3.w, r3.w
    r3.w = inverseSqrt(r3.w);
    // 377: mul r14.xyz, r3.w, r14.xyzx
    let t201 = r3.www * vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z));
    r14i.x = bitcast<i32>(t201.x);
    r14i.y = bitcast<i32>(t201.y);
    r14i.z = bitcast<i32>(t201.z);
    // 378: dp3 r3.w, r14.xyzx, r8.xyzx
    r3.w = dot(vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y), bitcast<f32>(r14i.z)), r8.xyz);
    // 379: add r3.w, r3.w, l(1.00000000e+00)
    r3.w = r3.w + 1.0;
    // 380: mad_sat r14.y, r3.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t202 = saturate(r3.w * -0.5 + 1.0);
    r14i.y = bitcast<i32>(t202);
    // 381: mul r3.w, r14.y, l(5.00000000e-01)
    r3.w = bitcast<f32>(r14i.y) * 0.5;
    // 382: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t203 = r10.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r10.x = t203.x;
    r10.y = t203.y;
    r10.z = t203.z;
    // 383: mad r10.xyz, r3.w, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t204 = r3.www * r10.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r10.x = t204.x;
    r10.y = t204.y;
    r10.z = t204.z;
    // 384: mul r10.xyz, r7.wxyw, r10.xyzx
    let t205 = r7.wxy * r10.xyz;
    r10.x = t205.x;
    r10.y = t205.y;
    r10.z = t205.z;
    // 385: mad r15.xyz, r10.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t206 = r10.xyz * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r15i.x = bitcast<i32>(t206.x);
    r15i.y = bitcast<i32>(t206.y);
    r15i.z = bitcast<i32>(t206.z);
    // 386: add r3.w, r15.y, r15.x
    r3.w = bitcast<f32>(r15i.y) + bitcast<f32>(r15i.x);
    // 387: add r3.w, r15.z, r3.w
    r3.w = bitcast<f32>(r15i.z) + r3.w;
    // 388: mad r16.xyz, r3.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t207 = r3.www * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r16i.x = bitcast<i32>(t207.x);
    r16i.y = bitcast<i32>(t207.y);
    r16i.z = bitcast<i32>(t207.z);
    // 389: mad r3.w, r16.x, l(7.50000000e-01), l(1.00000000e+00)
    r3.w = bitcast<f32>(r16i.x) * 0.75 + 1.0;
    // 390: dp3 r9.x, r9.xyzx, r6.xyzx
    let t208 = dot(vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)), r6.xyz);
    r9i.x = bitcast<i32>(t208);
    // 391: dp3 r9.y, r11.xyzx, r6.xyzx
    r9.y = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), r6.xyz);
    // 392: dp3 r9.z, r12.xyzx, r6.xyzx
    let t209 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), r6.xyz);
    r9i.z = bitcast<i32>(t209);
    // 393: dp3 r4.z, r9.xyzx, r9.xyzx
    r4.z = dot(vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z)));
    // 394: rsq r4.z, r4.z
    r4.z = inverseSqrt(r4.z);
    // 395: mul r6.xyz, r4.z, r9.xyzx
    let t210 = r4.zzz * vec3<f32>(bitcast<f32>(r9i.x), r9.y, bitcast<f32>(r9i.z));
    r6.x = t210.x;
    r6.y = t210.y;
    r6.z = t210.z;
    // 396: dp3 r5.z, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t211 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r5i.z = bitcast<i32>(t211);
    // 397: mul_sat r5.z, r5.z, l(1.00000000e+01)
    let t212 = saturate(bitcast<f32>(r5i.z) * 10.0);
    r5i.z = bitcast<i32>(t212);
    // 398: mad r5.w, r5.z, l(-2.00000000e+00), l(3.00000000e+00)
    r5.w = bitcast<f32>(r5i.z) * -2.0 + 3.0;
    // 399: mul r5.z, r5.z, r5.z
    let t213 = bitcast<f32>(r5i.z) * bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t213);
    // 400: mul r5.z, r5.z, r5.w
    let t214 = bitcast<f32>(r5i.z) * r5.w;
    r5i.z = bitcast<i32>(t214);
    // 401: min r5.z, r5.z, l(1.00000000e+00)
    let t215 = min(bitcast<f32>(r5i.z), 1.0);
    r5i.z = bitcast<i32>(t215);
    // 402: mad r9.xzw, cb0[6].xxyz, r0.w, -r1.xxyz
    let t216 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r9i.x = bitcast<i32>(t216.x);
    r9i.z = bitcast<i32>(t216.y);
    r9i.w = bitcast<i32>(t216.z);
    // 403: mad r9.xzw, r5.z, r9.xxzw, r1.xxyz
    let t217 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r9i.x = bitcast<i32>(t217.x);
    r9i.z = bitcast<i32>(t217.y);
    r9i.w = bitcast<i32>(t217.z);
    // 404: dp3 r0.w, r9.xzwx, r8.xyzx
    let t218 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)), r8.xyz);
    r0i.w = bitcast<i32>(t218);
    // 405: mov_sat r5.z, r0.w
    let t219 = saturate(bitcast<f32>(r0i.w));
    r5i.z = bitcast<i32>(t219);
    // 406: add r4.y, -r4.y, l(1.00000000e+00)
    r4.y = (-r4.y) + 1.0;
    // 407: mov_sat r5.w, r4.y
    r5.w = saturate(r4.y);
    // 408: add r6.w, -r5.w, l(1.00000000e+00)
    r6.w = (-r5.w) + 1.0;
    // 409: mul r5.z, r5.z, r6.w
    let t220 = bitcast<f32>(r5i.z) * r6.w;
    r5i.z = bitcast<i32>(t220);
    // 410: mul r5.z, r5.z, l(9.52381015e-01)
    let t221 = bitcast<f32>(r5i.z) * 0.952381;
    r5i.z = bitcast<i32>(t221);
    // 411: sample_c_lz_indexable(texture2d) r6.w, v4.xyxx, t14.x, s0, v4.z
    r6.w = ac_shadow;
    // 412: add r9.x, -cb3[27].x, l(1.00000000e+00)
    let t222 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r9i.x = bitcast<i32>(t222);
    // 413: mad r6.w, r6.w, cb3[27].x, r9.x
    r6.w = r6.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r9i.x);
    // 414: ge r9.x, l(0.00000000e+00), v4.z
    r9i.x = select(i32(0i), i32(-1i), 0.0 >= v4.z);
    // 415: ge r9.z, v4.z, l(1.00000000e+00)
    r9i.z = select(i32(0i), i32(-1i), v4.z >= 1.0);
    // 416: or r9.x, r9.z, r9.x
    r9i.x = r9i.z | r9i.x;
    // 417: movc r6.w, r9.x, l(1.00000000e+00), r6.w
    r6.w = select(r6.w, 1.0, (r9i.x != i32(0i)));
    // 418: mul r6.w, r6.w, cb2[11].z
    r6.w = r6.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 419: sample_indexable(texture2d) r5.z, r5.z, t11.xzyw, s12
    let t223 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)), 0.0).y;
    r5i.z = bitcast<i32>(t223);
    // 420: div r0.xy, r0.xyxx, v1.w
    let t224 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t224.x);
    r0i.y = bitcast<i32>(t224.y);
    // 421: min r9.x, cb0[11].x, cb2[11].y
    let t225 = min(vec4<f32>(8.0, 0.0, 0.0, 0.0).x, vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).y);
    r9i.x = bitcast<i32>(t225);
    // 422: ftoi r9.x, r9.x
    r9i.x = i32(bitcast<f32>(r9i.x));
    // 423: add r11.xyz, v2.xyzx, -cb0[20].xyzx
    let t226 = v2.xyz + (-vec4<f32>(g.eye.xyz, 0.0).xyz);
    r11i.x = bitcast<i32>(t226.x);
    r11i.y = bitcast<i32>(t226.y);
    r11i.z = bitcast<i32>(t226.z);
    // 424: dp3 r9.z, r11.xyzx, r11.xyzx
    let t227 = dot(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)));
    r9i.z = bitcast<i32>(t227);
    // 425: mad_sat r9.z, r9.z, cb3[31].x, cb3[31].y
    let t228 = saturate(bitcast<f32>(r9i.z) * AC_LIGHT_SHADOWS.x + AC_LIGHT_SHADOWS.y);
    r9i.z = bitcast<i32>(t228);
    // 426: mov r11.xyz, l(0, 0, 0, 0)
    let t229 = vec3<i32>(0i, 0i, 0i);
    r11i.x = t229.x;
    r11i.y = t229.y;
    r11i.z = t229.z;
    // 427: mov r9.w, l(0)
    r9i.w = 0i;
    // 428: loop
    var guard1 = 0i;
    loop {
        guard1 += 1i;
        if (guard1 > 16i) { break; }
        // 429: uge r10.w, r9.w, r9.x
        r10i.w = select(i32(0i), i32(-1i), bitcast<u32>(r9i.w) >= bitcast<u32>(r9i.x));
        // 430: breakp_nz r10.w
        if (r10i.w != 0i) { break; }
        // 431: ushr r10.w, r9.w, l(2)
        r10i.w = bitcast<i32>(bitcast<u32>(r9i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 432: and r11.w, r9.w, l(3)
        r11i.w = r9i.w & 3i;
        // 433: dp4 r10.w, cb2[r10.w + 12].xyzw, icb[r11.w + 0].xyzw
        let t230 = dot(ac_per_draw(r10i.w + 12).xyzw, ac_cloth_alpha_t_icb[r11i.w + 0].xyzw);
        r10i.w = bitcast<i32>(t230);
        // 434: ftoi r10.w, r10.w
        r10i.w = i32(bitcast<f32>(r10i.w));
        // 435: mad r12.xyz, -v2.xyzx, cb1[r10.w + 0].w, cb1[r10.w + 0].xyzx
        let t231 = (-v2.xyz) * ac_add_light(i, r10i.w, 0).www + ac_add_light(i, r10i.w, 0).xyz;
        r12i.x = bitcast<i32>(t231.x);
        r12i.y = bitcast<i32>(t231.y);
        r12i.z = bitcast<i32>(t231.z);
        // 436: dp3 r11.w, r12.xyzx, r12.xyzx
        let t232 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
        r11i.w = bitcast<i32>(t232);
        // 437: max r11.w, r11.w, l(6.10351563e-05)
        let t233 = max(bitcast<f32>(r11i.w), 6.1035156e-5);
        r11i.w = bitcast<i32>(t233);
        // 438: rsq r12.w, r11.w
        let t234 = inverseSqrt(bitcast<f32>(r11i.w));
        r12i.w = bitcast<i32>(t234);
        // 439: mul r12.xyz, r12.w, r12.xyzx
        let t235 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
        r12i.x = bitcast<i32>(t235.x);
        r12i.y = bitcast<i32>(t235.y);
        r12i.z = bitcast<i32>(t235.z);
        // 440: rcp r12.w, r11.w
        let t236 = 1.0 / bitcast<f32>(r11i.w);
        r12i.w = bitcast<i32>(t236);
        // 441: mul r11.w, r11.w, cb1[r10.w + 512].x
        let t237 = bitcast<f32>(r11i.w) * ac_add_light(i, r10i.w, 512).x;
        r11i.w = bitcast<i32>(t237);
        // 442: mad r11.w, -r11.w, r11.w, l(1.00000000e+00)
        let t238 = (-bitcast<f32>(r11i.w)) * bitcast<f32>(r11i.w) + 1.0;
        r11i.w = bitcast<i32>(t238);
        // 443: max r11.w, r11.w, l(0.00000000e+00)
        let t239 = max(bitcast<f32>(r11i.w), 0.0);
        r11i.w = bitcast<i32>(t239);
        // 444: mul r11.w, r11.w, r11.w
        let t240 = bitcast<f32>(r11i.w) * bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t240);
        // 445: mul r11.w, r11.w, r12.w
        let t241 = bitcast<f32>(r11i.w) * bitcast<f32>(r12i.w);
        r11i.w = bitcast<i32>(t241);
        // 446: dp3 r12.w, cb1[r10.w + 768].xyzx, r12.xyzx
        let t242 = dot(ac_add_light(i, r10i.w, 768).xyz, vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
        r12i.w = bitcast<i32>(t242);
        // 447: mad_sat r12.w, r12.w, cb1[r10.w + 512].z, cb1[r10.w + 512].w
        let t243 = saturate(bitcast<f32>(r12i.w) * ac_add_light(i, r10i.w, 512).z + ac_add_light(i, r10i.w, 512).w);
        r12i.w = bitcast<i32>(t243);
        // 448: mul r12.w, r12.w, r12.w
        let t244 = bitcast<f32>(r12i.w) * bitcast<f32>(r12i.w);
        r12i.w = bitcast<i32>(t244);
        // 449: mul r11.w, r11.w, r12.w
        let t245 = bitcast<f32>(r11i.w) * bitcast<f32>(r12i.w);
        r11i.w = bitcast<i32>(t245);
        // 450: ftoi r12.w, cb3[r10.w + 33].w
        r12i.w = i32(ac_add_shadow(r10i.w, 33).w);
        // 451: ige r14.z, r12.w, l(0)
        r14i.z = select(i32(0i), i32(-1i), r12i.w >= 0i);
        // 452: if_nz r14.z
        if (r14i.z != 0i) {
            // 453: ne r14.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r10.w + 33].z
            r14i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r10i.w, 33).z);
            // 454: if_nz r14.z
            if (r14i.z != 0i) {
                // 455: ge r17.xyz, |r12.zzyz|, |r12.xyxx|
                let t246 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.z), bitcast<f32>(r12i.y))) >= abs(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.x))));
                r17i.x = t246.x;
                r17i.y = t246.y;
                r17i.z = t246.z;
                // 456: and r14.z, r17.y, r17.x
                r14i.z = r17i.y & r17i.x;
                // 457: lt r17.xyw, -r12.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t247 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.y), bitcast<f32>(r12i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r17i.x = t247.x;
                r17i.y = t247.y;
                r17i.w = t247.z;
                // 458: movc r16.xw, r17.xxxy, l(5.00000000e+00, 0, 0, 3.00000000e+00), l(4.00000000e+00, 0, 0, 2.00000000e+00)
                let t248 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r17i.xy != vec2<i32>(0i)));
                r16i.x = t248.x;
                r16i.w = t248.y;
                // 459: and r14.w, r17.w, l(1065353216)
                r14i.w = r17i.w & 1065353216i;
                // 460: movc r14.w, r17.z, r16.w, r14.w
                r14i.w = select(r14i.w, r16i.w, (r17i.z != i32(0i)));
                // 461: movc r14.z, r14.z, r16.x, r14.w
                r14i.z = select(r14i.w, r16i.x, (r14i.z != i32(0i)));
                // 462: round_z r14.w, cb3[r10.w + 33].w
                let t249 = trunc(ac_add_shadow(r10i.w, 33).w);
                r14i.w = bitcast<i32>(t249);
                // 463: add r14.z, r14.z, r14.w
                let t250 = bitcast<f32>(r14i.z) + bitcast<f32>(r14i.w);
                r14i.z = bitcast<i32>(t250);
                // 464: ftoi r12.w, r14.z
                r12i.w = i32(bitcast<f32>(r14i.z));
                // 465: endif
            }
            // 466: ishl r12.w, r12.w, l(2)
            r12i.w = r12i.w << (bitcast<u32>(2i) & u32(31u));
            // 467: mul r17.xyzw, v2.y, cb3[r12.w + 290].xyzw
            let t251 = v2.yyyy * ac_add_shadow(r12i.w, 290).xyzw;
            r17i.x = bitcast<i32>(t251.x);
            r17i.y = bitcast<i32>(t251.y);
            r17i.z = bitcast<i32>(t251.z);
            r17i.w = bitcast<i32>(t251.w);
            // 468: mad r17.xyzw, cb3[r12.w + 289].xyzw, v2.x, r17.xyzw
            let t252 = ac_add_shadow(r12i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t252.x);
            r17i.y = bitcast<i32>(t252.y);
            r17i.z = bitcast<i32>(t252.z);
            r17i.w = bitcast<i32>(t252.w);
            // 469: mad r17.xyzw, cb3[r12.w + 291].xyzw, v2.z, r17.xyzw
            let t253 = ac_add_shadow(r12i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t253.x);
            r17i.y = bitcast<i32>(t253.y);
            r17i.z = bitcast<i32>(t253.z);
            r17i.w = bitcast<i32>(t253.w);
            // 470: add r17.xyzw, r17.xyzw, cb3[r12.w + 292].xyzw
            let t254 = vec4<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)) + ac_add_shadow(r12i.w, 292).xyzw;
            r17i.x = bitcast<i32>(t254.x);
            r17i.y = bitcast<i32>(t254.y);
            r17i.z = bitcast<i32>(t254.z);
            r17i.w = bitcast<i32>(t254.w);
            // 471: div r17.xyz, r17.xyzx, r17.w
            let t255 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) / vec3<f32>(bitcast<f32>(r17i.w), bitcast<f32>(r17i.w), bitcast<f32>(r17i.w));
            r17i.x = bitcast<i32>(t255.x);
            r17i.y = bitcast<i32>(t255.y);
            r17i.z = bitcast<i32>(t255.z);
            // 472: sample_c_lz_indexable(texture2d) r12.w, r17.xyxx, t15.x, s0, r17.z
            let t256 = 1.0;
            r12i.w = bitcast<i32>(t256);
            // 473: add r14.z, l(1.00000000e+00), -cb3[r10.w + 33].x
            let t257 = 1.0 + (-ac_add_shadow(r10i.w, 33).x);
            r14i.z = bitcast<i32>(t257);
            // 474: mad r12.w, r12.w, cb3[r10.w + 33].x, r14.z
            let t258 = bitcast<f32>(r12i.w) * ac_add_shadow(r10i.w, 33).x + bitcast<f32>(r14i.z);
            r12i.w = bitcast<i32>(t258);
            // 475: ge r14.z, l(0.00000000e+00), r17.z
            r14i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r17i.z));
            // 476: ge r14.w, r17.z, l(1.00000000e+00)
            r14i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.z) >= 1.0);
            // 477: or r14.z, r14.w, r14.z
            r14i.z = r14i.w | r14i.z;
            // 478: movc r12.w, r14.z, l(1.00000000e+00), r12.w
            r12i.w = select(r12i.w, bitcast<i32>(1.0), (r14i.z != i32(0i)));
            // 479: else
        } else {
            // 480: mov r12.w, l(1.00000000e+00)
            r12i.w = bitcast<i32>(1.0);
            // 481: endif
        }
        // 482: add r14.z, -r12.w, l(1.00000000e+00)
        let t259 = (-bitcast<f32>(r12i.w)) + 1.0;
        r14i.z = bitcast<i32>(t259);
        // 483: mad r12.w, r9.z, r14.z, r12.w
        let t260 = bitcast<f32>(r9i.z) * bitcast<f32>(r14i.z) + bitcast<f32>(r12i.w);
        r12i.w = bitcast<i32>(t260);
        // 484: and r14.z, cb2[10].x, cb1[r10.w + 1280].x
        r14i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r10i.w, 1280).x);
        // 485: mul r11.w, r11.w, r12.w
        let t261 = bitcast<f32>(r11i.w) * bitcast<f32>(r12i.w);
        r11i.w = bitcast<i32>(t261);
        // 486: mul r17.xyz, r11.w, cb1[r10.w + 256].xyzx
        let t262 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * ac_add_light(i, r10i.w, 256).xyz;
        r17i.x = bitcast<i32>(t262.x);
        r17i.y = bitcast<i32>(t262.y);
        r17i.z = bitcast<i32>(t262.z);
        // 487: dp3_sat r10.w, r8.xyzx, r12.xyzx
        let t263 = saturate(dot(r8.xyz, vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z))));
        r10i.w = bitcast<i32>(t263);
        // 488: mad r12.xyz, r17.xyzx, r10.w, r11.xyzx
        let t264 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
        r12i.x = bitcast<i32>(t264.x);
        r12i.y = bitcast<i32>(t264.y);
        r12i.z = bitcast<i32>(t264.z);
        // 489: movc r11.xyz, r14.z, r12.xyzx, r11.xyzx
        let t265 = select(r11i.xyz, r12i.xyz, (r14i.zzz != vec3<i32>(0i)));
        r11i.x = t265.x;
        r11i.y = t265.y;
        r11i.z = t265.z;
        // 490: iadd r9.w, r9.w, l(1)
        r9i.w = r9i.w + 1i;
        // 491: endloop
    }
    // 492: mov r12.xyz, l(0, 0, 0, 0)
    let t266 = vec3<i32>(0i, 0i, 0i);
    r12i.x = t266.x;
    r12i.y = t266.y;
    r12i.z = t266.z;
    // 493: mov r9.w, l(0)
    r9i.w = 0i;
    // 494: loop
    var guard2 = 0i;
    loop {
        guard2 += 1i;
        if (guard2 > 16i) { break; }
        // 495: uge r10.w, r9.w, r9.x
        r10i.w = select(i32(0i), i32(-1i), bitcast<u32>(r9i.w) >= bitcast<u32>(r9i.x));
        // 496: breakp_nz r10.w
        if (r10i.w != 0i) { break; }
        // 497: ushr r10.w, r9.w, l(2)
        r10i.w = bitcast<i32>(bitcast<u32>(r9i.w) >> (bitcast<u32>(2i) & u32(31u)));
        // 498: and r11.w, r9.w, l(3)
        r11i.w = r9i.w & 3i;
        // 499: dp4 r10.w, cb2[r10.w + 12].xyzw, icb[r11.w + 0].xyzw
        let t267 = dot(ac_per_draw(r10i.w + 12).xyzw, ac_cloth_alpha_t_icb[r11i.w + 0].xyzw);
        r10i.w = bitcast<i32>(t267);
        // 500: ftoi r10.w, r10.w
        r10i.w = i32(bitcast<f32>(r10i.w));
        // 501: mad r17.xyz, -v2.xyzx, cb1[r10.w + 0].w, cb1[r10.w + 0].xyzx
        let t268 = (-v2.xyz) * ac_add_light(i, r10i.w, 0).www + ac_add_light(i, r10i.w, 0).xyz;
        r17i.x = bitcast<i32>(t268.x);
        r17i.y = bitcast<i32>(t268.y);
        r17i.z = bitcast<i32>(t268.z);
        // 502: dp3 r11.w, r17.xyzx, r17.xyzx
        let t269 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
        r11i.w = bitcast<i32>(t269);
        // 503: max r11.w, r11.w, l(6.10351563e-05)
        let t270 = max(bitcast<f32>(r11i.w), 6.1035156e-5);
        r11i.w = bitcast<i32>(t270);
        // 504: rsq r12.w, r11.w
        let t271 = inverseSqrt(bitcast<f32>(r11i.w));
        r12i.w = bitcast<i32>(t271);
        // 505: mul r17.xyz, r12.w, r17.xyzx
        let t272 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
        r17i.x = bitcast<i32>(t272.x);
        r17i.y = bitcast<i32>(t272.y);
        r17i.z = bitcast<i32>(t272.z);
        // 506: rcp r12.w, r11.w
        let t273 = 1.0 / bitcast<f32>(r11i.w);
        r12i.w = bitcast<i32>(t273);
        // 507: mul r11.w, r11.w, cb1[r10.w + 512].x
        let t274 = bitcast<f32>(r11i.w) * ac_add_light(i, r10i.w, 512).x;
        r11i.w = bitcast<i32>(t274);
        // 508: mad r11.w, -r11.w, r11.w, l(1.00000000e+00)
        let t275 = (-bitcast<f32>(r11i.w)) * bitcast<f32>(r11i.w) + 1.0;
        r11i.w = bitcast<i32>(t275);
        // 509: max r11.w, r11.w, l(0.00000000e+00)
        let t276 = max(bitcast<f32>(r11i.w), 0.0);
        r11i.w = bitcast<i32>(t276);
        // 510: mul r11.w, r11.w, r11.w
        let t277 = bitcast<f32>(r11i.w) * bitcast<f32>(r11i.w);
        r11i.w = bitcast<i32>(t277);
        // 511: mul r11.w, r11.w, r12.w
        let t278 = bitcast<f32>(r11i.w) * bitcast<f32>(r12i.w);
        r11i.w = bitcast<i32>(t278);
        // 512: dp3 r12.w, cb1[r10.w + 768].xyzx, r17.xyzx
        let t279 = dot(ac_add_light(i, r10i.w, 768).xyz, vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
        r12i.w = bitcast<i32>(t279);
        // 513: mad_sat r12.w, r12.w, cb1[r10.w + 512].z, cb1[r10.w + 512].w
        let t280 = saturate(bitcast<f32>(r12i.w) * ac_add_light(i, r10i.w, 512).z + ac_add_light(i, r10i.w, 512).w);
        r12i.w = bitcast<i32>(t280);
        // 514: mul r12.w, r12.w, r12.w
        let t281 = bitcast<f32>(r12i.w) * bitcast<f32>(r12i.w);
        r12i.w = bitcast<i32>(t281);
        // 515: mul r11.w, r11.w, r12.w
        let t282 = bitcast<f32>(r11i.w) * bitcast<f32>(r12i.w);
        r11i.w = bitcast<i32>(t282);
        // 516: ftoi r12.w, cb3[r10.w + 33].w
        r12i.w = i32(ac_add_shadow(r10i.w, 33).w);
        // 517: ige r14.z, r12.w, l(0)
        r14i.z = select(i32(0i), i32(-1i), r12i.w >= 0i);
        // 518: if_nz r14.z
        if (r14i.z != 0i) {
            // 519: ne r14.z, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[r10.w + 33].z
            r14i.z = select(i32(0i), i32(-1i), 0.0 != ac_add_shadow(r10i.w, 33).z);
            // 520: if_nz r14.z
            if (r14i.z != 0i) {
                // 521: ge r18.xyz, |r17.zzyz|, |r17.xyxx|
                let t283 = select(vec3<i32>(0i), vec3<i32>(-1i), abs(vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) >= abs(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x))));
                r18i.x = t283.x;
                r18i.y = t283.y;
                r18i.z = t283.z;
                // 522: and r14.z, r18.y, r18.x
                r14i.z = r18i.y & r18i.x;
                // 523: lt r18.xyw, -r17.zyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
                let t284 = select(vec3<i32>(0i), vec3<i32>(-1i), (-vec3<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y), bitcast<f32>(r17i.x))) < vec3<f32>(0.0, 0.0, 0.0));
                r18i.x = t284.x;
                r18i.y = t284.y;
                r18i.w = t284.z;
                // 524: movc r16.xw, r18.xxxy, l(5.00000000e+00, 0, 0, 3.00000000e+00), l(4.00000000e+00, 0, 0, 2.00000000e+00)
                let t285 = select(vec2<i32>(bitcast<i32>(4.0), bitcast<i32>(2.0)), vec2<i32>(bitcast<i32>(5.0), bitcast<i32>(3.0)), (r18i.xy != vec2<i32>(0i)));
                r16i.x = t285.x;
                r16i.w = t285.y;
                // 525: and r14.w, r18.w, l(1065353216)
                r14i.w = r18i.w & 1065353216i;
                // 526: movc r14.w, r18.z, r16.w, r14.w
                r14i.w = select(r14i.w, r16i.w, (r18i.z != i32(0i)));
                // 527: movc r14.z, r14.z, r16.x, r14.w
                r14i.z = select(r14i.w, r16i.x, (r14i.z != i32(0i)));
                // 528: round_z r14.w, cb3[r10.w + 33].w
                let t286 = trunc(ac_add_shadow(r10i.w, 33).w);
                r14i.w = bitcast<i32>(t286);
                // 529: add r14.z, r14.z, r14.w
                let t287 = bitcast<f32>(r14i.z) + bitcast<f32>(r14i.w);
                r14i.z = bitcast<i32>(t287);
                // 530: ftoi r12.w, r14.z
                r12i.w = i32(bitcast<f32>(r14i.z));
                // 531: endif
            }
            // 532: ishl r12.w, r12.w, l(2)
            r12i.w = r12i.w << (bitcast<u32>(2i) & u32(31u));
            // 533: mul r18.xyzw, v2.y, cb3[r12.w + 290].xyzw
            let t288 = v2.yyyy * ac_add_shadow(r12i.w, 290).xyzw;
            r18i.x = bitcast<i32>(t288.x);
            r18i.y = bitcast<i32>(t288.y);
            r18i.z = bitcast<i32>(t288.z);
            r18i.w = bitcast<i32>(t288.w);
            // 534: mad r18.xyzw, cb3[r12.w + 289].xyzw, v2.x, r18.xyzw
            let t289 = ac_add_shadow(r12i.w, 289).xyzw * v2.xxxx + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t289.x);
            r18i.y = bitcast<i32>(t289.y);
            r18i.z = bitcast<i32>(t289.z);
            r18i.w = bitcast<i32>(t289.w);
            // 535: mad r18.xyzw, cb3[r12.w + 291].xyzw, v2.z, r18.xyzw
            let t290 = ac_add_shadow(r12i.w, 291).xyzw * v2.zzzz + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t290.x);
            r18i.y = bitcast<i32>(t290.y);
            r18i.z = bitcast<i32>(t290.z);
            r18i.w = bitcast<i32>(t290.w);
            // 536: add r18.xyzw, r18.xyzw, cb3[r12.w + 292].xyzw
            let t291 = vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + ac_add_shadow(r12i.w, 292).xyzw;
            r18i.x = bitcast<i32>(t291.x);
            r18i.y = bitcast<i32>(t291.y);
            r18i.z = bitcast<i32>(t291.z);
            r18i.w = bitcast<i32>(t291.w);
            // 537: div r18.xyz, r18.xyzx, r18.w
            let t292 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) / vec3<f32>(bitcast<f32>(r18i.w), bitcast<f32>(r18i.w), bitcast<f32>(r18i.w));
            r18i.x = bitcast<i32>(t292.x);
            r18i.y = bitcast<i32>(t292.y);
            r18i.z = bitcast<i32>(t292.z);
            // 538: sample_c_lz_indexable(texture2d) r12.w, r18.xyxx, t15.x, s0, r18.z
            let t293 = 1.0;
            r12i.w = bitcast<i32>(t293);
            // 539: add r14.z, l(1.00000000e+00), -cb3[r10.w + 33].x
            let t294 = 1.0 + (-ac_add_shadow(r10i.w, 33).x);
            r14i.z = bitcast<i32>(t294);
            // 540: mad r12.w, r12.w, cb3[r10.w + 33].x, r14.z
            let t295 = bitcast<f32>(r12i.w) * ac_add_shadow(r10i.w, 33).x + bitcast<f32>(r14i.z);
            r12i.w = bitcast<i32>(t295);
            // 541: ge r14.z, l(0.00000000e+00), r18.z
            r14i.z = select(i32(0i), i32(-1i), 0.0 >= bitcast<f32>(r18i.z));
            // 542: ge r14.w, r18.z, l(1.00000000e+00)
            r14i.w = select(i32(0i), i32(-1i), bitcast<f32>(r18i.z) >= 1.0);
            // 543: or r14.z, r14.w, r14.z
            r14i.z = r14i.w | r14i.z;
            // 544: movc r12.w, r14.z, l(1.00000000e+00), r12.w
            r12i.w = select(r12i.w, bitcast<i32>(1.0), (r14i.z != i32(0i)));
            // 545: else
        } else {
            // 546: mov r12.w, l(1.00000000e+00)
            r12i.w = bitcast<i32>(1.0);
            // 547: endif
        }
        // 548: add r14.z, -r12.w, l(1.00000000e+00)
        let t296 = (-bitcast<f32>(r12i.w)) + 1.0;
        r14i.z = bitcast<i32>(t296);
        // 549: mad r12.w, r9.z, r14.z, r12.w
        let t297 = bitcast<f32>(r9i.z) * bitcast<f32>(r14i.z) + bitcast<f32>(r12i.w);
        r12i.w = bitcast<i32>(t297);
        // 550: and r14.z, cb2[10].x, cb1[r10.w + 1280].x
        r14i.z = bitcast<i32>(vec4<f32>(1.0).x) & bitcast<i32>(ac_add_light(i, r10i.w, 1280).x);
        // 551: mul r11.w, r11.w, r12.w
        let t298 = bitcast<f32>(r11i.w) * bitcast<f32>(r12i.w);
        r11i.w = bitcast<i32>(t298);
        // 552: mul r18.xyz, r11.w, cb1[r10.w + 256].xyzx
        let t299 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * ac_add_light(i, r10i.w, 256).xyz;
        r18i.x = bitcast<i32>(t299.x);
        r18i.y = bitcast<i32>(t299.y);
        r18i.z = bitcast<i32>(t299.z);
        // 553: dp3 r10.w, r17.xyzx, r8.xyzx
        let t300 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), r8.xyz);
        r10i.w = bitcast<i32>(t300);
        // 554: mad r10.w, r10.w, l(5.00000000e-01), l(5.00000000e-01)
        let t301 = bitcast<f32>(r10i.w) * 0.5 + 0.5;
        r10i.w = bitcast<i32>(t301);
        // 555: mad r17.xyz, r10.w, r18.xyzx, r12.xyzx
        let t302 = vec3<f32>(bitcast<f32>(r10i.w), bitcast<f32>(r10i.w), bitcast<f32>(r10i.w)) * vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
        r17i.x = bitcast<i32>(t302.x);
        r17i.y = bitcast<i32>(t302.y);
        r17i.z = bitcast<i32>(t302.z);
        // 556: movc r12.xyz, r14.z, r17.xyzx, r12.xyzx
        let t303 = select(r12i.xyz, r17i.xyz, (r14i.zzz != vec3<i32>(0i)));
        r12i.x = t303.x;
        r12i.y = t303.y;
        r12i.z = t303.z;
        // 557: iadd r9.w, r9.w, l(1)
        r9i.w = r9i.w + 1i;
        // 558: endloop
    }
    // 559: add r9.xzw, -r11.xxyz, r12.xxyz
    let t304 = (-vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z))) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r9i.x = bitcast<i32>(t304.x);
    r9i.z = bitcast<i32>(t304.y);
    r9i.w = bitcast<i32>(t304.z);
    // 560: mad r9.xzw, r9.xxzw, l(5.00000000e-01, 0.00000000e+00, 5.00000000e-01, 5.00000000e-01), r11.xxyz
    let t305 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r9i.x = bitcast<i32>(t305.x);
    r9i.z = bitcast<i32>(t305.y);
    r9i.w = bitcast<i32>(t305.z);
    // 561: log r11.xyz, r9.xzwx
    let t306 = log2(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)));
    r11i.x = bitcast<i32>(t306.x);
    r11i.y = bitcast<i32>(t306.y);
    r11i.z = bitcast<i32>(t306.z);
    // 562: mul r11.xyz, r11.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t307 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r11i.x = bitcast<i32>(t307.x);
    r11i.y = bitcast<i32>(t307.y);
    r11i.z = bitcast<i32>(t307.z);
    // 563: max r11.xyz, r11.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t308 = max(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r11i.x = bitcast<i32>(t308.x);
    r11i.y = bitcast<i32>(t308.y);
    r11i.z = bitcast<i32>(t308.z);
    // 564: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t309 = min(vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r11i.x = bitcast<i32>(t309.x);
    r11i.y = bitcast<i32>(t309.y);
    r11i.z = bitcast<i32>(t309.z);
    // 565: mov_sat r9.xzw, r9.xxzw
    let t310 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)));
    r9i.x = bitcast<i32>(t310.x);
    r9i.z = bitcast<i32>(t310.y);
    r9i.w = bitcast<i32>(t310.z);
    // 566: add r9.xzw, r11.xxyz, r9.xxzw
    let t311 = vec3<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t311.x);
    r9i.z = bitcast<i32>(t311.y);
    r9i.w = bitcast<i32>(t311.z);
    // 567: dp3 r10.w, r9.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t312 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r10i.w = bitcast<i32>(t312);
    // 568: add r11.x, -r5.z, l(1.00000000e+00)
    let t313 = (-bitcast<f32>(r5i.z)) + 1.0;
    r11i.x = bitcast<i32>(t313);
    // 569: mad_sat r11.x, r6.w, r11.x, r10.w
    let t314 = saturate(r6.w * bitcast<f32>(r11i.x) + bitcast<f32>(r10i.w));
    r11i.x = bitcast<i32>(t314);
    // 570: add r11.yz, r11.x, l(0.00000000e+00, -6.99999988e-01, -3.00000012e-01, 0.00000000e+00)
    let t315 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) + vec2<f32>(-0.7, -0.3);
    r11i.y = bitcast<i32>(t315.x);
    r11i.z = bitcast<i32>(t315.y);
    // 571: mul_sat r11.yz, r11.yyzy, l(0.00000000e+00, -2.50000024e+00, 2.50000024e+00, 0.00000000e+00)
    let t316 = saturate(vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec2<f32>(-2.5000002, 2.5000002));
    r11i.y = bitcast<i32>(t316.x);
    r11i.z = bitcast<i32>(t316.y);
    // 572: mad r12.xy, r11.yzyy, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t317 = vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r12i.x = bitcast<i32>(t317.x);
    r12i.y = bitcast<i32>(t317.y);
    // 573: mul r11.yz, r11.yyzy, r11.yyzy
    let t318 = vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z));
    r11i.y = bitcast<i32>(t318.x);
    r11i.z = bitcast<i32>(t318.y);
    // 574: mul r11.yz, r11.yyzy, r12.xxyx
    let t319 = vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)) * vec2<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y));
    r11i.y = bitcast<i32>(t319.x);
    r11i.z = bitcast<i32>(t319.y);
    // 575: min r11.yz, r11.yyzy, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t320 = min(vec2<f32>(bitcast<f32>(r11i.y), bitcast<f32>(r11i.z)), vec2<f32>(1.0, 1.0));
    r11i.y = bitcast<i32>(t320.x);
    r11i.z = bitcast<i32>(t320.y);
    // 576: max r11.w, r5.z, r11.y
    let t321 = max(bitcast<f32>(r5i.z), bitcast<f32>(r11i.y));
    r11i.w = bitcast<i32>(t321);
    // 577: mad r12.xyz, r3.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t322 = r3.xyz * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r12i.x = bitcast<i32>(t322.x);
    r12i.y = bitcast<i32>(t322.y);
    r12i.z = bitcast<i32>(t322.z);
    // 578: max r12.xyz, r12.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t323 = max(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r12i.x = bitcast<i32>(t323.x);
    r12i.y = bitcast<i32>(t323.y);
    r12i.z = bitcast<i32>(t323.z);
    // 579: min r12.xyz, r12.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t324 = min(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r12i.x = bitcast<i32>(t324.x);
    r12i.y = bitcast<i32>(t324.y);
    r12i.z = bitcast<i32>(t324.z);
    // 580: add r12.xyz, r1.xyzx, r12.xyzx
    let t325 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t325.x);
    r12i.y = bitcast<i32>(t325.y);
    r12i.z = bitcast<i32>(t325.z);
    // 581: dp3 r12.w, r12.xyzx, r12.xyzx
    let t326 = dot(vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)), vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.w = bitcast<i32>(t326);
    // 582: max r12.w, r12.w, l(1.17549435e-38)
    let t327 = max(bitcast<f32>(r12i.w), 1.1754944e-38);
    r12i.w = bitcast<i32>(t327);
    // 583: rsq r12.w, r12.w
    let t328 = inverseSqrt(bitcast<f32>(r12i.w));
    r12i.w = bitcast<i32>(t328);
    // 584: mul r12.xyz, r12.w, r12.xyzx
    let t329 = vec3<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)) * vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z));
    r12i.x = bitcast<i32>(t329.x);
    r12i.y = bitcast<i32>(t329.y);
    r12i.z = bitcast<i32>(t329.z);
    // 585: dp3 r12.x, r6.xyzx, r12.xyzx
    let t330 = dot(r6.xyz, vec3<f32>(bitcast<f32>(r12i.x), bitcast<f32>(r12i.y), bitcast<f32>(r12i.z)));
    r12i.x = bitcast<i32>(t330);
    // 586: add r17.xyzw, cb0[20].yxyz, -cb2[3].yxyz
    let t331 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r17i.x = bitcast<i32>(t331.x);
    r17i.y = bitcast<i32>(t331.y);
    r17i.z = bitcast<i32>(t331.z);
    r17i.w = bitcast<i32>(t331.w);
    // 587: dp3 r12.y, r17.yzwy, r17.yzwy
    let t332 = dot(vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)), vec3<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z), bitcast<f32>(r17i.w)));
    r12i.y = bitcast<i32>(t332);
    // 588: sqrt r12.y, r12.y
    let t333 = sqrt(bitcast<f32>(r12i.y));
    r12i.y = bitcast<i32>(t333);
    // 589: div_sat r12.z, r17.x, r12.y
    let t334 = saturate(bitcast<f32>(r17i.x) / bitcast<f32>(r12i.y));
    r12i.z = bitcast<i32>(t334);
    // 590: add r12.zw, r12.z, l(0.00000000e+00, 0.00000000e+00, -5.00007629e-01, -7.49996185e-01)
    let t335 = vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.z)) + vec2<f32>(-0.5000076, -0.7499962);
    r12i.z = bitcast<i32>(t335.x);
    r12i.w = bitcast<i32>(t335.y);
    // 591: mul r12.zw, r12.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.00002337e+00, 3.99977875e+00)
    let t336 = vec2<f32>(bitcast<f32>(r12i.z), bitcast<f32>(r12i.w)) * vec2<f32>(4.0000234, 3.9997787);
    r12i.z = bitcast<i32>(t336.x);
    r12i.w = bitcast<i32>(t336.y);
    // 592: mov_sat r12.z, r12.z
    let t337 = saturate(bitcast<f32>(r12i.z));
    r12i.z = bitcast<i32>(t337);
    // 593: mul r14.z, r12.z, l(5.00000000e-01)
    let t338 = bitcast<f32>(r12i.z) * 0.5;
    r14i.z = bitcast<i32>(t338);
    // 594: max r12.w, r12.w, l(0.00000000e+00)
    let t339 = max(bitcast<f32>(r12i.w), 0.0);
    r12i.w = bitcast<i32>(t339);
    // 595: mad r12.z, -r12.z, l(5.00000000e-01), l(1.00000000e+00)
    let t340 = (-bitcast<f32>(r12i.z)) * 0.5 + 1.0;
    r12i.z = bitcast<i32>(t340);
    // 596: mad r12.z, r12.w, r12.z, r14.z
    let t341 = bitcast<f32>(r12i.w) * bitcast<f32>(r12i.z) + bitcast<f32>(r14i.z);
    r12i.z = bitcast<i32>(t341);
    // 597: mul r12.w, r12.z, l(7.73993805e-02)
    let t342 = bitcast<f32>(r12i.z) * 0.07739938;
    r12i.w = bitcast<i32>(t342);
    // 598: add r14.z, r12.z, l(5.49999997e-02)
    let t343 = bitcast<f32>(r12i.z) + 0.055;
    r14i.z = bitcast<i32>(t343);
    // 599: mul r14.z, r14.z, l(9.47867334e-01)
    let t344 = bitcast<f32>(r14i.z) * 0.94786733;
    r14i.z = bitcast<i32>(t344);
    // 600: log r14.z, r14.z
    let t345 = log2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t345);
    // 601: mul r14.z, r14.z, l(2.40000010e+00)
    let t346 = bitcast<f32>(r14i.z) * 2.4;
    r14i.z = bitcast<i32>(t346);
    // 602: exp r14.z, r14.z
    let t347 = exp2(bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t347);
    // 603: ge r12.z, l(4.04499993e-02), r12.z
    r12i.z = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r12i.z));
    // 604: movc r12.z, r12.z, r12.w, r14.z
    r12i.z = select(r14i.z, r12i.w, (r12i.z != i32(0i)));
    // 605: mad r12.w, -r12.z, l(-5.00000000e-01), r12.x
    let t348 = (-bitcast<f32>(r12i.z)) * -0.5 + bitcast<f32>(r12i.x);
    r12i.w = bitcast<i32>(t348);
    // 606: mad r14.z, -r12.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t349 = (-bitcast<f32>(r12i.z)) * -0.5 + 1.0;
    r14i.z = bitcast<i32>(t349);
    // 607: div r12.w, r12.w, r14.z
    let t350 = bitcast<f32>(r12i.w) / bitcast<f32>(r14i.z);
    r12i.w = bitcast<i32>(t350);
    // 608: add r14.z, r12.w, l(2.00000003e-01)
    let t351 = bitcast<f32>(r12i.w) + 0.2;
    r14i.z = bitcast<i32>(t351);
    // 609: mul r14.z, r14.z, l(7.69230783e-01)
    let t352 = bitcast<f32>(r14i.z) * 0.7692308;
    r14i.z = bitcast<i32>(t352);
    // 610: mul r12.w, r12.w, l(7.69230783e-01)
    let t353 = bitcast<f32>(r12i.w) * 0.7692308;
    r12i.w = bitcast<i32>(t353);
    // 611: max r17.xyz, r2.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t354 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r17i.x = bitcast<i32>(t354.x);
    r17i.y = bitcast<i32>(t354.y);
    r17i.z = bitcast<i32>(t354.z);
    // 612: min r17.xyz, r17.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t355 = min(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(999.0, 999.0, 999.0));
    r17i.x = bitcast<i32>(t355.x);
    r17i.y = bitcast<i32>(t355.y);
    r17i.z = bitcast<i32>(t355.z);
    // 613: dp3 r14.w, r17.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t356 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r14i.w = bitcast<i32>(t356);
    // 614: ge r15.w, r17.y, r17.z
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.y) >= bitcast<f32>(r17i.z));
    // 615: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 616: add r16.xw, -r17.zzzy, r17.yyyz
    let t357 = (-vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y))) + vec2<f32>(bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r16i.x = bitcast<i32>(t357.x);
    r16i.w = bitcast<i32>(t357.y);
    // 617: mad r18.xy, r15.w, r16.xwxx, r17.zyzz
    let t358 = vec2<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.w)) + vec2<f32>(bitcast<f32>(r17i.z), bitcast<f32>(r17i.y));
    r18i.x = bitcast<i32>(t358.x);
    r18i.y = bitcast<i32>(t358.y);
    // 618: ge r15.w, r17.x, r18.x
    r15i.w = select(i32(0i), i32(-1i), bitcast<f32>(r17i.x) >= bitcast<f32>(r18i.x));
    // 619: and r15.w, r15.w, l(1065353216)
    r15i.w = r15i.w & 1065353216i;
    // 620: mov r18.z, r17.x
    r18i.z = r17i.x;
    // 621: add r19.xyz, -r18.xyzx, r18.zyxz
    let t359 = (-vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z))) + vec3<f32>(bitcast<f32>(r18i.z), bitcast<f32>(r18i.y), bitcast<f32>(r18i.x));
    r19.x = t359.x;
    r19.y = t359.y;
    r19.z = t359.z;
    // 622: mad r18.xyz, r15.w, r19.xyzx, r18.xyzx
    let t360 = vec3<f32>(bitcast<f32>(r15i.w), bitcast<f32>(r15i.w), bitcast<f32>(r15i.w)) * r19.xyz + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r18i.x = bitcast<i32>(t360.x);
    r18i.y = bitcast<i32>(t360.y);
    r18i.z = bitcast<i32>(t360.z);
    // 623: min r15.w, r18.y, r18.z
    let t361 = min(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r15i.w = bitcast<i32>(t361);
    // 624: add r15.w, -r15.w, r18.x
    let t362 = (-bitcast<f32>(r15i.w)) + bitcast<f32>(r18i.x);
    r15i.w = bitcast<i32>(t362);
    // 625: add r16.x, r18.x, l(1.00000001e-10)
    let t363 = bitcast<f32>(r18i.x) + 1.0e-10;
    r16i.x = bitcast<i32>(t363);
    // 626: div r15.w, r15.w, r16.x
    let t364 = bitcast<f32>(r15i.w) / bitcast<f32>(r16i.x);
    r15i.w = bitcast<i32>(t364);
    // 627: mad r14.w, r14.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t365 = bitcast<f32>(r14i.w) * -0.3 + 0.3;
    r14i.w = bitcast<i32>(t365);
    // 628: max r0.z, r0.z, l(0.00000000e+00)
    let t366 = max(bitcast<f32>(r0i.z), 0.0);
    r0i.z = bitcast<i32>(t366);
    // 629: max r14.w, r0.z, r14.w
    let t367 = max(bitcast<f32>(r0i.z), bitcast<f32>(r14i.w));
    r14i.w = bitcast<i32>(t367);
    // 630: mul r17.xyz, r14.w, r17.xyzx
    let t368 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t368.x);
    r17i.y = bitcast<i32>(t368.y);
    r17i.z = bitcast<i32>(t368.z);
    // 631: mad r14.w, r15.w, l(2.50000000e-01), l(1.00000000e+00)
    let t369 = bitcast<f32>(r15i.w) * 0.25 + 1.0;
    r14i.w = bitcast<i32>(t369);
    // 632: mul r17.xyz, r14.w, r17.xyzx
    let t370 = vec3<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w), bitcast<f32>(r14i.w)) * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r17i.x = bitcast<i32>(t370.x);
    r17i.y = bitcast<i32>(t370.y);
    r17i.z = bitcast<i32>(t370.z);
    // 633: log r18.xyz, r17.xyzx
    let t371 = log2(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r18i.x = bitcast<i32>(t371.x);
    r18i.y = bitcast<i32>(t371.y);
    r18i.z = bitcast<i32>(t371.z);
    // 634: mul r19.xyz, r18.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t372 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * vec3<f32>(0.30103, 0.30103, 0.30103);
    r19.x = t372.x;
    r19.y = t372.y;
    r19.z = t372.z;
    // 635: max r19.xyz, r19.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t373 = max(r19.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r19.x = t373.x;
    r19.y = t373.y;
    r19.z = t373.z;
    // 636: min r19.xyz, r19.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t374 = min(r19.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r19.x = t374.x;
    r19.y = t374.y;
    r19.z = t374.z;
    // 637: mov_sat r17.xyz, r17.xyzx
    let t375 = saturate(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t375.x);
    r17i.y = bitcast<i32>(t375.y);
    r17i.z = bitcast<i32>(t375.z);
    // 638: add r19.xyz, r19.xyzx, r17.xyzx
    let t376 = r19.xyz + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z));
    r19.x = t376.x;
    r19.y = t376.y;
    r19.z = t376.z;
    // 639: dp3 r14.w, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t377 = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r14i.w = bitcast<i32>(t377);
    // 640: mad r11.x, r11.x, l(6.99999988e-01), l(3.00000012e-01)
    let t378 = bitcast<f32>(r11i.x) * 0.7 + 0.3;
    r11i.x = bitcast<i32>(t378);
    // 641: mad r14.w, r14.w, l(8.00000012e-01), l(2.00000003e-01)
    let t379 = bitcast<f32>(r14i.w) * 0.8 + 0.2;
    r14i.w = bitcast<i32>(t379);
    // 642: mul r11.x, r11.x, r14.w
    let t380 = bitcast<f32>(r11i.x) * bitcast<f32>(r14i.w);
    r11i.x = bitcast<i32>(t380);
    // 643: min r16.xw, r11.x, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+01)
    let t381 = min(vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)), vec2<f32>(1.0, 10.0));
    r16i.x = bitcast<i32>(t381.x);
    r16i.w = bitcast<i32>(t381.y);
    // 644: sample_indexable(texture2d) r11.x, r14.z, t11.yxzw, s12
    let t382 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r14i.z), bitcast<f32>(r14i.z)), 0.0).y;
    r11i.x = bitcast<i32>(t382);
    // 645: mad_sat r11.x, r11.x, l(1.20000005e+00), l(-3.00000012e-01)
    let t383 = saturate(bitcast<f32>(r11i.x) * 1.2 + -0.3);
    r11i.x = bitcast<i32>(t383);
    // 646: sample_indexable(texture2d) r12.w, r12.w, t11.xzwy, s12
    let t384 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r12i.w), bitcast<f32>(r12i.w)), 0.0).y;
    r12i.w = bitcast<i32>(t384);
    // 647: mov_sat r12.w, r12.w
    let t385 = saturate(bitcast<f32>(r12i.w));
    r12i.w = bitcast<i32>(t385);
    // 648: add r14.z, -r16.x, l(1.00000000e+00)
    let t386 = (-bitcast<f32>(r16i.x)) + 1.0;
    r14i.z = bitcast<i32>(t386);
    // 649: max r14.z, r11.w, r14.z
    let t387 = max(bitcast<f32>(r11i.w), bitcast<f32>(r14i.z));
    r14i.z = bitcast<i32>(t387);
    // 650: add r12.w, -r11.x, r12.w
    let t388 = (-bitcast<f32>(r11i.x)) + bitcast<f32>(r12i.w);
    r12i.w = bitcast<i32>(t388);
    // 651: mad r11.x, r14.z, r12.w, r11.x
    let t389 = bitcast<f32>(r14i.z) * bitcast<f32>(r12i.w) + bitcast<f32>(r11i.x);
    r11i.x = bitcast<i32>(t389);
    // 652: mul r6.xyz, r6.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t390 = r6.xyz * vec3<f32>(1.0, -1.1, 1.0);
    r6.x = t390.x;
    r6.y = t390.y;
    r6.z = t390.z;
    // 653: dp3 r6.x, r6.xyzx, r1.xyzx
    r6.x = dot(r6.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    // 654: add r6.yz, r0.w, l(0.00000000e+00, 5.00000000e-01, 1.00000000e+00, 0.00000000e+00)
    let t391 = vec2<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec2<f32>(0.5, 1.0);
    r6.y = t391.x;
    r6.z = t391.y;
    // 655: add_sat r6.y, r6.y, r6.y
    r6.y = saturate(r6.y + r6.y);
    // 656: add r12.w, -r4.y, l(1.00000000e+00)
    let t392 = (-r4.y) + 1.0;
    r12i.w = bitcast<i32>(t392);
    // 657: mov_sat r14.z, r12.w
    let t393 = saturate(bitcast<f32>(r12i.w));
    r14i.z = bitcast<i32>(t393);
    // 658: mad r4.z, r9.y, r4.z, l(1.00000000e+00)
    r4.z = r9.y * r4.z + 1.0;
    // 659: mul_sat r4.z, r4.z, l(5.00000000e-01)
    r4.z = saturate(r4.z * 0.5);
    // 660: add r9.y, -r11.w, l(1.00000000e+00)
    r9.y = (-bitcast<f32>(r11i.w)) + 1.0;
    // 661: max r4.z, r4.z, r9.y
    r4.z = max(r4.z, r9.y);
    // 662: mul r4.z, r11.x, r4.z
    r4.z = bitcast<f32>(r11i.x) * r4.z;
    // 663: add r6.x, r6.x, l(6.00000024e-01)
    r6.x = r6.x + 0.6;
    // 664: mad_sat r6.x, r6.x, l(-4.16666651e+00), l(5.00000000e+00)
    r6.x = saturate(r6.x * -4.1666665 + 5.0);
    // 665: mul r4.z, r4.z, r6.x
    r4.z = r4.z * r6.x;
    // 666: mul r4.z, r6.y, r4.z
    r4.z = r6.y * r4.z;
    // 667: mul r6.x, r14.z, r4.z
    r6.x = bitcast<f32>(r14i.z) * r4.z;
    // 668: mul r3.w, r3.w, r6.x
    r3.w = r3.w * r6.x;
    // 669: mul r3.w, r4.z, r3.w
    r3.w = r4.z * r3.w;
    // 670: mad r20.xyzw, r16.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r20 = vec4<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 671: add r4.z, r16.w, l(-1.00000000e+00)
    r4.z = bitcast<f32>(r16i.w) + -1.0;
    // 672: mul r4.z, r4.z, l(1.11111112e-01)
    r4.z = r4.z * 0.11111111;
    // 673: max r4.z, r4.z, l(0.00000000e+00)
    r4.z = max(r4.z, 0.0);
    // 674: add r21.xyz, -r20.xyzx, l(1.43553495e-01, 1.47746399e-01, 2.64319092e-01, 0.00000000e+00)
    let t394 = (-r20.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r21.x = t394.x;
    r21.y = t394.y;
    r21.z = t394.z;
    // 675: mad r20.xyz, r4.z, r21.xyzx, r20.xyzx
    let t395 = r4.zzz * r21.xyz + r20.xyz;
    r20.x = t395.x;
    r20.y = t395.y;
    r20.z = t395.z;
    // 676: add r20.xyz, r16.y, r20.xyzx
    let t396 = vec3<f32>(bitcast<f32>(r16i.y), bitcast<f32>(r16i.y), bitcast<f32>(r16i.y)) + r20.xyz;
    r20.x = t396.x;
    r20.y = t396.y;
    r20.z = t396.z;
    // 677: max r20.xyz, r20.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t397 = max(r20.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r20.x = t397.x;
    r20.y = t397.y;
    r20.z = t397.z;
    // 678: mad r21.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r8.xyzx
    let t398 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + r8.xyz;
    r21.x = t398.x;
    r21.y = t398.y;
    r21.z = t398.z;
    // 679: dp3 r4.z, r21.xyzx, r21.xyzx
    r4.z = dot(r21.xyz, r21.xyz);
    // 680: max r4.z, r4.z, l(1.17549435e-38)
    r4.z = max(r4.z, 1.1754944e-38);
    // 681: rsq r4.z, r4.z
    r4.z = inverseSqrt(r4.z);
    // 682: mul r21.xyz, r4.z, r21.xyzx
    let t399 = r4.zzz * r21.xyz;
    r21.x = t399.x;
    r21.y = t399.y;
    r21.z = t399.z;
    // 683: dp3 r4.z, r3.xyzx, r21.xyzx
    r4.z = dot(r3.xyz, r21.xyz);
    // 684: add r4.z, r4.z, l(3.00000000e+00)
    r4.z = r4.z + 3.0;
    // 685: mul_sat r4.z, r4.z, l(2.50000000e-01)
    r4.z = saturate(r4.z * 0.25);
    // 686: mad r21.xyz, r19.xyzx, r4.z, -r20.xyzx
    let t400 = r19.xyz * r4.zzz + (-r20.xyz);
    r21.x = t400.x;
    r21.y = t400.y;
    r21.z = t400.z;
    // 687: mad r21.xyz, r16.x, r21.xyzx, r20.xyzx
    let t401 = vec3<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) * r21.xyz + r20.xyz;
    r21.x = t401.x;
    r21.y = t401.y;
    r21.z = t401.z;
    // 688: max r4.z, r5.z, l(0.00000000e+00)
    r4.z = max(bitcast<f32>(r5i.z), 0.0);
    // 689: max r4.z, r5.w, r4.z
    r4.z = max(r5.w, r4.z);
    // 690: max r4.z, r5.w, r4.z
    r4.z = max(r5.w, r4.z);
    // 691: add r5.z, r4.z, r11.y
    let t402 = r4.z + bitcast<f32>(r11i.y);
    r5i.z = bitcast<i32>(t402);
    // 692: min r5.z, r5.z, l(1.00000000e+00)
    let t403 = min(bitcast<f32>(r5i.z), 1.0);
    r5i.z = bitcast<i32>(t403);
    // 693: mov_sat r22.xyz, r21.xyzx
    let t404 = saturate(r21.xyz);
    r22.x = t404.x;
    r22.y = t404.y;
    r22.z = t404.z;
    // 694: mad r23.xyz, r22.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t405 = r22.xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r23.x = t405.x;
    r23.y = t405.y;
    r23.z = t405.z;
    // 695: dp3 r6.x, r23.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r6.x = dot(r23.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 696: add r24.xyz, -r23.xyzx, r6.x
    let t406 = (-r23.xyz) + r6.xxx;
    r24.x = t406.x;
    r24.y = t406.y;
    r24.z = t406.z;
    // 697: mad r23.xyz, r24.xyzx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r23.xyzx
    let t407 = r24.xyz * vec3<f32>(-0.3, -0.3, -0.3) + r23.xyz;
    r23.x = t407.x;
    r23.y = t407.y;
    r23.z = t407.z;
    // 698: mad r24.xyz, r22.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t408 = r22.xyz * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r24.x = t408.x;
    r24.y = t408.y;
    r24.z = t408.z;
    // 699: dp3 r6.x, r24.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r6.x = dot(r24.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 700: add r25.xyz, -r24.xyzx, r6.x
    let t409 = (-r24.xyz) + r6.xxx;
    r25.x = t409.x;
    r25.y = t409.y;
    r25.z = t409.z;
    // 701: mad r24.xyz, r25.xyzx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r24.xyzx
    let t410 = r25.xyz * vec3<f32>(0.3, 0.3, 0.3) + r24.xyz;
    r24.x = t410.x;
    r24.y = t410.y;
    r24.z = t410.z;
    // 702: add r24.xyz, -r23.xyzx, r24.xyzx
    let t411 = (-r23.xyz) + r24.xyz;
    r24.x = t411.x;
    r24.y = t411.y;
    r24.z = t411.z;
    // 703: mad r23.xyz, r11.w, r24.xyzx, r23.xyzx
    let t412 = vec3<f32>(bitcast<f32>(r11i.w), bitcast<f32>(r11i.w), bitcast<f32>(r11i.w)) * r24.xyz + r23.xyz;
    r23.x = t412.x;
    r23.y = t412.y;
    r23.z = t412.z;
    // 704: mad r24.xyz, r4.y, l(-1.33333337e+00, -1.00000001e-01, -1.00000024e-01, 0.00000000e+00), l(1.00000000e+00, 1.00000001e-01, 1.00000000e+00, 0.00000000e+00)
    let t413 = r4.yyy * vec3<f32>(-1.3333334, -0.1, -0.100000024) + vec3<f32>(1.0, 0.1, 1.0);
    r24.x = t413.x;
    r24.y = t413.y;
    r24.z = t413.z;
    // 705: mov_sat r24.x, r24.x
    r24.x = saturate(r24.x);
    // 706: mad r6.x, r24.x, l(5.00000000e-01), l(5.00000000e-01)
    r6.x = r24.x * 0.5 + 0.5;
    // 707: mul r25.xyz, r6.x, r9.xzwx
    let t414 = r6.xxx * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r25.x = t414.x;
    r25.y = t414.y;
    r25.z = t414.z;
    // 708: mul_sat r11.xw, cb4[15].xxxy, l(8.99999976e-01, 0.00000000e+00, 0.00000000e+00, 1.00001001e+00)
    let t415 = saturate(m.ext[15].xy * vec2<f32>(0.9, 1.00001));
    r11i.x = bitcast<i32>(t415.x);
    r11i.w = bitcast<i32>(t415.y);
    // 709: add r6.y, r11.x, l(5.00000000e-01)
    r6.y = bitcast<f32>(r11i.x) + 0.5;
    // 710: min r6.y, r6.y, l(1.00000000e+00)
    r6.y = min(r6.y, 1.0);
    // 711: add r9.y, r0.z, l(-1.00000000e+00)
    r9.y = bitcast<f32>(r0i.z) + -1.0;
    // 712: add_sat r14.w, -r9.y, l(1.00000000e+00)
    let t416 = saturate((-r9.y) + 1.0);
    r14i.w = bitcast<i32>(t416);
    // 713: and r16.y, v10.x, l(1065353216)
    r16i.y = select(0i, -1i, front) & 1065353216i;
    // 714: mul r3.w, r3.w, r16.y
    r3.w = r3.w * bitcast<f32>(r16i.y);
    // 715: mad r9.xzw, r9.xxzw, r6.x, r23.xxyz
    let t417 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * r6.xxx + r23.xyz;
    r9i.x = bitcast<i32>(t417.x);
    r9i.z = bitcast<i32>(t417.y);
    r9i.w = bitcast<i32>(t417.z);
    // 716: mul r9.xzw, r3.w, r9.xxzw
    let t418 = r3.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t418.x);
    r9i.z = bitcast<i32>(t418.y);
    r9i.w = bitcast<i32>(t418.z);
    // 717: mul r9.xzw, r6.y, r9.xxzw
    let t419 = r6.yyy * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t419.x);
    r9i.z = bitcast<i32>(t419.y);
    r9i.w = bitcast<i32>(t419.z);
    // 718: add r23.xyz, -cb0[20].xyzx, cb2[3].xyzx
    let t420 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r23.x = t420.x;
    r23.y = t420.y;
    r23.z = t420.z;
    // 719: dp3 r3.w, r23.xyzx, r23.xyzx
    r3.w = dot(r23.xyz, r23.xyz);
    // 720: sqrt r3.w, r3.w
    r3.w = sqrt(r3.w);
    // 721: mad r3.w, r3.w, l(-6.66666701e-02), l(1.00000000e+00)
    r3.w = r3.w * -0.06666667 + 1.0;
    // 722: max r3.w, r3.w, l(0.00000000e+00)
    r3.w = max(r3.w, 0.0);
    // 723: mul r9.xzw, r3.w, r9.xxzw
    let t421 = r3.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t421.x);
    r9i.z = bitcast<i32>(t421.y);
    r9i.w = bitcast<i32>(t421.z);
    // 724: max r3.w, r11.z, r14.w
    r3.w = max(bitcast<f32>(r11i.z), bitcast<f32>(r14i.w));
    // 725: mul r9.xzw, r3.w, r9.xxzw
    let t422 = r3.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t422.x);
    r9i.z = bitcast<i32>(t422.y);
    r9i.w = bitcast<i32>(t422.z);
    // 726: mul_sat r9.xzw, r9.xxzw, cb0[7].xxyz
    let t423 = saturate(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * ac_light_color().xyz);
    r9i.x = bitcast<i32>(t423.x);
    r9i.z = bitcast<i32>(t423.y);
    r9i.w = bitcast<i32>(t423.z);
    // 727: mul r6.xy, r11.x, l(-6.00000024e-01, 8.00000012e-01, 0.00000000e+00, 0.00000000e+00)
    let t424 = vec2<f32>(bitcast<f32>(r11i.x), bitcast<f32>(r11i.x)) * vec2<f32>(-0.6, 0.8);
    r6.x = t424.x;
    r6.y = t424.y;
    // 728: mad r14.w, r11.x, l(6.70000017e-01), l(3.30000013e-01)
    let t425 = bitcast<f32>(r11i.x) * 0.67 + 0.33;
    r14i.w = bitcast<i32>(t425);
    // 729: add r16.w, -r1.w, l(1.00000000e+00)
    let t426 = (-bitcast<f32>(r1i.w)) + 1.0;
    r16i.w = bitcast<i32>(t426);
    // 730: max r16.w, r16.w, l(9.99999975e-05)
    let t427 = max(bitcast<f32>(r16i.w), 0.0001);
    r16i.w = bitcast<i32>(t427);
    // 731: mul r17.w, r16.w, r16.w
    let t428 = bitcast<f32>(r16i.w) * bitcast<f32>(r16i.w);
    r17i.w = bitcast<i32>(t428);
    // 732: mul r16.w, r16.w, r17.w
    let t429 = bitcast<f32>(r16i.w) * bitcast<f32>(r17i.w);
    r16i.w = bitcast<i32>(t429);
    // 733: mul r16.w, r16.w, l(2.50000000e-01)
    let t430 = bitcast<f32>(r16i.w) * 0.25;
    r16i.w = bitcast<i32>(t430);
    // 734: min r14.x, r16.w, l(1.00000000e+00)
    let t431 = min(bitcast<f32>(r16i.w), 1.0);
    r14i.x = bitcast<i32>(t431);
    // 735: movc r16.w, v10.x, l(1.00000000e+00), l(2.50000000e-01)
    r16i.w = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 736: mul r14.xy, r14.xyxx, r16.w
    let t432 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w));
    r14i.x = bitcast<i32>(t432.x);
    r14i.y = bitcast<i32>(t432.y);
    // 737: mul r23.xy, r14.xyxx, r14.w
    let t433 = vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) * vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w));
    r23.x = t433.x;
    r23.y = t433.y;
    // 738: ge r16.w, r7.x, r7.y
    r16i.w = select(i32(0i), i32(-1i), r7.x >= r7.y);
    // 739: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 740: mov r26.xy, r7.yxyy
    let t434 = r7.yx;
    r26.x = t434.x;
    r26.y = t434.y;
    // 741: mov r26.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t435 = vec2<f32>(-1.0, 0.6666667);
    r26.z = t435.x;
    r26.w = t435.y;
    // 742: add r27.xy, r7.xyxx, -r26.xyxx
    let t436 = r7.xy + (-r26.xy);
    r27.x = t436.x;
    r27.y = t436.y;
    // 743: mov r27.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t437 = vec2<f32>(1.0, -1.0);
    r27.z = t437.x;
    r27.w = t437.y;
    // 744: mad r26.xyzw, r16.w, r27.xyzw, r26.xyzw
    r26 = vec4<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * r27.xyzw + r26.xyzw;
    // 745: ge r16.w, r7.w, r26.x
    r16i.w = select(i32(0i), i32(-1i), r7.w >= r26.x);
    // 746: and r16.w, r16.w, l(1065353216)
    r16i.w = r16i.w & 1065353216i;
    // 747: mov r7.xyz, r26.xywx
    let t438 = r26.xyw;
    r7.x = t438.x;
    r7.y = t438.y;
    r7.z = t438.z;
    // 748: mov r26.xyw, r7.wywx
    let t439 = r7.wyx;
    r26.x = t439.x;
    r26.y = t439.y;
    r26.w = t439.z;
    // 749: add r26.xyzw, -r7.xyzw, r26.xyzw
    r26 = (-r7.xyzw) + r26.xyzw;
    // 750: mad r7.xyzw, r16.w, r26.xyzw, r7.xyzw
    r7 = vec4<f32>(bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w), bitcast<f32>(r16i.w)) * r26.xyzw + r7.xyzw;
    // 751: min r16.w, r7.y, r7.w
    let t440 = min(r7.y, r7.w);
    r16i.w = bitcast<i32>(t440);
    // 752: add r16.w, r7.x, -r16.w
    let t441 = r7.x + (-bitcast<f32>(r16i.w));
    r16i.w = bitcast<i32>(t441);
    // 753: add r7.y, -r7.y, r7.w
    r7.y = (-r7.y) + r7.w;
    // 754: mad r7.w, r16.w, l(6.00000000e+00), l(1.00000001e-10)
    r7.w = bitcast<f32>(r16i.w) * 6.0 + 1.0e-10;
    // 755: div r7.y, r7.y, r7.w
    r7.y = r7.y / r7.w;
    // 756: add r7.y, r7.y, r7.z
    r7.y = r7.y + r7.z;
    // 757: add r7.z, r7.x, l(1.00000001e-10)
    r7.z = r7.x + 1.0e-10;
    // 758: div r7.z, r16.w, r7.z
    r7.z = bitcast<f32>(r16i.w) / r7.z;
    // 759: mul r7.w, r7.x, l(5.00000000e+01)
    r7.w = r7.x * 50.0;
    // 760: min r7.w, r7.w, l(1.00000000e+00)
    r7.w = min(r7.w, 1.0);
    // 761: mad r16.w, r7.z, l(5.00000000e-01), l(5.00000000e-01)
    let t442 = r7.z * 0.5 + 0.5;
    r16i.w = bitcast<i32>(t442);
    // 762: mul r7.w, r7.w, r16.w
    r7.w = r7.w * bitcast<f32>(r16i.w);
    // 763: mad r7.x, r7.x, l(-4.00000006e-01), l(1.20000005e+00)
    r7.x = r7.x * -0.4 + 1.2;
    // 764: mul_sat r7.x, r7.x, r7.w
    r7.x = saturate(r7.x * r7.w);
    // 765: add r26.xyz, |r7.y|, l(9.90000010e-01, 6.56666696e-01, 3.23333353e-01, 0.00000000e+00)
    let t443 = abs(r7.yyy) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r26.x = t443.x;
    r26.y = t443.y;
    r26.z = t443.z;
    // 766: frc r26.xyz, r26.xyzx
    let t444 = fract(r26.xyz);
    r26.x = t444.x;
    r26.y = t444.y;
    r26.z = t444.z;
    // 767: mad r26.xyz, r26.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t445 = r26.xyz * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r26.x = t445.x;
    r26.y = t445.y;
    r26.z = t445.z;
    // 768: add_sat r26.xyz, |r26.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t446 = saturate(abs(r26.xyz) + vec3<f32>(-1.0, -1.0, -1.0));
    r26.x = t446.x;
    r26.y = t446.y;
    r26.z = t446.z;
    // 769: add r26.xyz, r26.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t447 = r26.xyz + vec3<f32>(-1.0, -1.0, -1.0);
    r26.x = t447.x;
    r26.y = t447.y;
    r26.z = t447.z;
    // 770: mad r7.xyw, r7.x, r26.xyxz, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t448 = r7.xxx * r26.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t448.x;
    r7.y = t448.y;
    r7.w = t448.z;
    // 771: add_sat r7.z, r7.z, r7.z
    r7.z = saturate(r7.z + r7.z);
    // 772: mad r7.xyw, r7.xyxw, l(9.80000019e-01, 9.80000019e-01, 0.00000000e+00, 9.80000019e-01), l(-4.02771592e-01, -6.53496385e-01, 0.00000000e+00, -9.77401912e-01)
    let t449 = r7.xyw * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r7.x = t449.x;
    r7.y = t449.y;
    r7.w = t449.z;
    // 773: mad r7.xyz, r7.z, r7.xywx, l(4.02771592e-01, 6.53496385e-01, 9.77401912e-01, 0.00000000e+00)
    let t450 = r7.zzz * r7.xyw + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r7.x = t450.x;
    r7.y = t450.y;
    r7.z = t450.z;
    // 774: mad r23.zw, r16.x, l(0.00000000e+00, 0.00000000e+00, 2.00000003e-01, -8.99999976e-01), l(0.00000000e+00, 0.00000000e+00, 4.00000006e-01, 1.00000000e+00)
    let t451 = vec2<f32>(bitcast<f32>(r16i.x), bitcast<f32>(r16i.x)) * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r23.z = t451.x;
    r23.w = t451.y;
    // 775: add r0.w, r0.w, r20.w
    let t452 = bitcast<f32>(r0i.w) + r20.w;
    r0i.w = bitcast<i32>(t452);
    // 776: add r7.w, -r23.z, l(1.00000000e+00)
    r7.w = (-r23.z) + 1.0;
    // 777: mul r0.w, r0.w, r7.w
    let t453 = bitcast<f32>(r0i.w) * r7.w;
    r0i.w = bitcast<i32>(t453);
    // 778: add r7.w, r20.w, r20.w
    r7.w = r20.w + r20.w;
    // 779: div r0.w, r0.w, r7.w
    let t454 = bitcast<f32>(r0i.w) / r7.w;
    r0i.w = bitcast<i32>(t454);
    // 780: add_sat r0.w, r0.w, r23.z
    let t455 = saturate(bitcast<f32>(r0i.w) + r23.z);
    r0i.w = bitcast<i32>(t455);
    // 781: min r0.w, r16.x, r0.w
    let t456 = min(bitcast<f32>(r16i.x), bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t456);
    // 782: add r7.xyz, -r20.xyzx, r7.xyzx
    let t457 = (-r20.xyz) + r7.xyz;
    r7.x = t457.x;
    r7.y = t457.y;
    r7.z = t457.z;
    // 783: mad r7.xyz, r0.w, r7.xyzx, r20.xyzx
    let t458 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r7.xyz + r20.xyz;
    r7.x = t458.x;
    r7.y = t458.y;
    r7.z = t458.z;
    // 784: dp2 r0.w, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t459 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.w = bitcast<i32>(t459);
    // 785: dp3 r7.w, r7.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r7.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 786: mad r6.x, r4.y, l(-5.00000000e-01), r6.x
    r6.x = r4.y * -0.5 + r6.x;
    // 787: add r0.w, r0.w, r6.x
    let t460 = bitcast<f32>(r0i.w) + r6.x;
    r0i.w = bitcast<i32>(t460);
    // 788: add r0.w, r0.w, l(3.00000012e-01)
    let t461 = bitcast<f32>(r0i.w) + 0.3;
    r0i.w = bitcast<i32>(t461);
    // 789: add r26.xyz, -r7.xyzx, r7.w
    let t462 = (-r7.xyz) + r7.www;
    r26.x = t462.x;
    r26.y = t462.y;
    r26.z = t462.z;
    // 790: mad r7.xyz, r0.w, r26.xyzx, r7.xyzx
    let t463 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r26.xyz + r7.xyz;
    r7.x = t463.x;
    r7.y = t463.y;
    r7.z = t463.z;
    // 791: mov r8.w, l(1.00000000e+00)
    r8.w = 1.0;
    // 792: dp4 r26.x, cb2[25].xyzw, r8.xyzw
    r26.x = dot(ac_sh(0).xyzw, r8.xyzw);
    // 793: dp4 r26.y, cb2[26].xyzw, r8.xyzw
    r26.y = dot(ac_sh(1).xyzw, r8.xyzw);
    // 794: dp4 r26.z, cb2[27].xyzw, r8.xyzw
    r26.z = dot(ac_sh(2).xyzw, r8.xyzw);
    // 795: mul r27.xyzw, r8.yzzx, r8.xyzz
    r27 = r8.yzzx * r8.xyzz;
    // 796: dp4 r28.x, cb2[28].xyzw, r27.xyzw
    r28.x = dot(ac_sh(3).xyzw, r27.xyzw);
    // 797: dp4 r28.y, cb2[29].xyzw, r27.xyzw
    r28.y = dot(ac_sh(4).xyzw, r27.xyzw);
    // 798: dp4 r28.z, cb2[30].xyzw, r27.xyzw
    r28.z = dot(ac_sh(5).xyzw, r27.xyzw);
    // 799: mul r0.w, r8.y, r8.y
    let t464 = r8.y * r8.y;
    r0i.w = bitcast<i32>(t464);
    // 800: mad r0.w, r8.x, r8.x, -r0.w
    let t465 = r8.x * r8.x + (-bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t465);
    // 801: mad r27.xyz, cb2[31].xyzx, r0.w, r28.xyzx
    let t466 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r28.xyz;
    r27.x = t466.x;
    r27.y = t466.y;
    r27.z = t466.z;
    // 802: add r26.xyz, r26.xyzx, r27.xyzx
    let t467 = r26.xyz + r27.xyz;
    r26.x = t467.x;
    r26.y = t467.y;
    r26.z = t467.z;
    // 803: max r26.xyz, r26.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t468 = max(r26.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r26.x = t468.x;
    r26.y = t468.y;
    r26.z = t468.z;
    // 804: dp3 r0.w, r26.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t469 = dot(r26.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t469);
    // 805: add r27.xyz, -r26.xyzx, r0.w
    let t470 = (-r26.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r27.x = t470.x;
    r27.y = t470.y;
    r27.z = t470.z;
    // 806: mad_sat r26.xyz, r27.xyzx, l(-2.50000000e-01, -2.50000000e-01, -2.50000000e-01, 0.00000000e+00), r26.xyzx
    let t471 = saturate(r27.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r26.xyz);
    r26.x = t471.x;
    r26.y = t471.y;
    r26.z = t471.z;
    // 807: max r0.w, r12.w, l(7.50000000e-01)
    let t472 = max(bitcast<f32>(r12i.w), 0.75);
    r0i.w = bitcast<i32>(t472);
    // 808: min r0.w, r0.w, l(1.00000000e+00)
    let t473 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t473);
    // 809: max r18.xyz, r18.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t474 = max(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r18i.x = bitcast<i32>(t474.x);
    r18i.y = bitcast<i32>(t474.y);
    r18i.z = bitcast<i32>(t474.z);
    // 810: min r18.xyz, r18.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t475 = min(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)), vec3<f32>(99.0, 99.0, 99.0));
    r18i.x = bitcast<i32>(t475.x);
    r18i.y = bitcast<i32>(t475.y);
    r18i.z = bitcast<i32>(t475.z);
    // 811: add r17.xyz, r17.xyzx, r18.xyzx
    let t476 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r17i.x = bitcast<i32>(t476.x);
    r17i.y = bitcast<i32>(t476.y);
    r17i.z = bitcast<i32>(t476.z);
    // 812: max r6.x, r17.y, r17.x
    r6.x = max(bitcast<f32>(r17i.y), bitcast<f32>(r17i.x));
    // 813: max r6.x, r17.z, r6.x
    r6.x = max(bitcast<f32>(r17i.z), r6.x);
    // 814: min r6.x, r6.x, l(2.09999990e+00)
    r6.x = min(r6.x, 2.1);
    // 815: add r6.x, r6.x, l(-1.00000000e+00)
    r6.x = r6.x + -1.0;
    // 816: mad r6.x, r6.x, l(4.54545438e-01), l(5.00000000e-01)
    r6.x = r6.x * 0.45454544 + 0.5;
    // 817: max r6.x, r6.x, l(5.00000000e-01)
    r6.x = max(r6.x, 0.5);
    // 818: mad r17.xyz, r26.xyzx, r0.w, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t477 = r26.xyz * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r17i.x = bitcast<i32>(t477.x);
    r17i.y = bitcast<i32>(t477.y);
    r17i.z = bitcast<i32>(t477.z);
    // 819: mad r17.xyz, r6.x, r17.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t478 = r6.xxx * vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r17i.x = bitcast<i32>(t478.x);
    r17i.y = bitcast<i32>(t478.y);
    r17i.z = bitcast<i32>(t478.z);
    // 820: add r0.w, -r24.y, r24.z
    let t479 = (-r24.y) + r24.z;
    r0i.w = bitcast<i32>(t479);
    // 821: mad r18.xyz, r17.xyzx, r0.w, r24.y
    let t480 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r24.yyy;
    r18i.x = bitcast<i32>(t480.x);
    r18i.y = bitcast<i32>(t480.y);
    r18i.z = bitcast<i32>(t480.z);
    // 822: mul r24.xyz, r0.z, r2.xyzx
    let t481 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r24.x = t481.x;
    r24.y = t481.y;
    r24.z = t481.z;
    // 823: max r0.w, r24.y, r24.x
    let t482 = max(r24.y, r24.x);
    r0i.w = bitcast<i32>(t482);
    // 824: max r0.w, r24.z, r0.w
    let t483 = max(r24.z, bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t483);
    // 825: mul r0.w, r0.w, r0.z
    let t484 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z);
    r0i.w = bitcast<i32>(t484);
    // 826: max r0.w, r0.w, l(0.00000000e+00)
    let t485 = max(bitcast<f32>(r0i.w), 0.0);
    r0i.w = bitcast<i32>(t485);
    // 827: min r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 2.00000000e+00)
    let t486 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(1.0, 2.0));
    r0i.z = bitcast<i32>(t486.x);
    r0i.w = bitcast<i32>(t486.y);
    // 828: mad r7.xyz, r7.xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(1.99999988e-01, 1.99999988e-01, 1.99999988e-01, 0.00000000e+00)
    let t487 = r7.xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r7.x = t487.x;
    r7.y = t487.y;
    r7.z = t487.z;
    // 829: add r0.w, r0.w, l(-1.00000000e+00)
    let t488 = bitcast<f32>(r0i.w) + -1.0;
    r0i.w = bitcast<i32>(t488);
    // 830: mad r0.w, r0.w, l(2.50000000e-01), l(5.00000000e-01)
    let t489 = bitcast<f32>(r0i.w) * 0.25 + 0.5;
    r0i.w = bitcast<i32>(t489);
    // 831: add r24.xyz, -r7.xyzx, r18.xyzx
    let t490 = (-r7.xyz) + vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z));
    r24.x = t490.x;
    r24.y = t490.y;
    r24.z = t490.z;
    // 832: mad r7.xyz, r0.w, r24.xyzx, r7.xyzx
    let t491 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r24.xyz + r7.xyz;
    r7.x = t491.x;
    r7.y = t491.y;
    r7.z = t491.z;
    // 833: mad r14.xy, -r14.w, r14.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t492 = (-vec2<f32>(bitcast<f32>(r14i.w), bitcast<f32>(r14i.w))) * vec2<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.y)) + vec2<f32>(1.0, 1.0);
    r14i.x = bitcast<i32>(t492.x);
    r14i.y = bitcast<i32>(t492.y);
    // 834: mad r24.xy, r4.y, l(-9.99999940e-02, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, -2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t493 = r4.yy * vec2<f32>(-0.099999994, -0.25) + vec2<f32>(0.5, -0.25);
    r24.x = t493.x;
    r24.y = t493.y;
    // 835: add r0.w, -r24.x, l(1.00000000e+00)
    let t494 = (-r24.x) + 1.0;
    r0i.w = bitcast<i32>(t494);
    // 836: mad r17.xyz, r17.xyzx, r0.w, r24.x
    let t495 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + r24.xxx;
    r17i.x = bitcast<i32>(t495.x);
    r17i.y = bitcast<i32>(t495.y);
    r17i.z = bitcast<i32>(t495.z);
    // 837: dp3 r0.w, r17.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t496 = dot(vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t496);
    // 838: add r24.xzw, -r17.xxyz, r0.w
    let t497 = (-vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z))) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r24.x = t497.x;
    r24.z = t497.y;
    r24.w = t497.z;
    // 839: mad_sat r17.xyz, r24.y, r24.xzwx, r17.xyzx
    let t498 = saturate(r24.yyy * r24.xzw + vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)));
    r17i.x = bitcast<i32>(t498.x);
    r17i.y = bitcast<i32>(t498.y);
    r17i.z = bitcast<i32>(t498.z);
    // 840: mul r0.w, r16.x, r5.z
    let t499 = bitcast<f32>(r16i.x) * bitcast<f32>(r5i.z);
    r0i.w = bitcast<i32>(t499);
    // 841: mul r0.w, r11.x, r0.w
    let t500 = bitcast<f32>(r11i.x) * bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t500);
    // 842: mul r4.y, r0.w, l(7.50000000e-01)
    r4.y = bitcast<f32>(r0i.w) * 0.75;
    // 843: mad r0.w, -r0.w, l(7.50000000e-01), l(1.00000000e+00)
    let t501 = (-bitcast<f32>(r0i.w)) * 0.75 + 1.0;
    r0i.w = bitcast<i32>(t501);
    // 844: add r5.z, -r5.z, l(1.00000000e+00)
    let t502 = (-bitcast<f32>(r5i.z)) + 1.0;
    r5i.z = bitcast<i32>(t502);
    // 845: add r5.z, r10.w, r5.z
    let t503 = bitcast<f32>(r10i.w) + bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t503);
    // 846: min r5.z, r5.z, l(1.00000000e+00)
    let t504 = min(bitcast<f32>(r5i.z), 1.0);
    r5i.z = bitcast<i32>(t504);
    // 847: add r5.z, r5.z, l(-1.00000000e+00)
    let t505 = bitcast<f32>(r5i.z) + -1.0;
    r5i.z = bitcast<i32>(t505);
    // 848: mad r5.z, r6.y, r5.z, l(1.00000000e+00)
    let t506 = r6.y * bitcast<f32>(r5i.z) + 1.0;
    r5i.z = bitcast<i32>(t506);
    // 849: mad r5.w, r5.w, l(-6.99999988e-01), l(1.00000000e+00)
    r5.w = r5.w * -0.7 + 1.0;
    // 850: min r5.z, r5.w, r5.z
    let t507 = min(r5.w, bitcast<f32>(r5i.z));
    r5i.z = bitcast<i32>(t507);
    // 851: mul r5.z, r16.x, r5.z
    let t508 = bitcast<f32>(r16i.x) * bitcast<f32>(r5i.z);
    r5i.z = bitcast<i32>(t508);
    // 852: add r24.xyz, -r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t509 = (-r7.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r24.x = t509.x;
    r24.y = t509.y;
    r24.z = t509.z;
    // 853: mad r24.xyz, r5.z, r24.xyzx, r7.xyzx
    let t510 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * r24.xyz + r7.xyz;
    r24.x = t510.x;
    r24.y = t510.y;
    r24.z = t510.z;
    // 854: mov_sat r18.xyz, r18.xyzx
    let t511 = saturate(vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)));
    r18i.x = bitcast<i32>(t511.x);
    r18i.y = bitcast<i32>(t511.y);
    r18i.z = bitcast<i32>(t511.z);
    // 855: add r21.xyz, r21.xyzx, -r22.xyzx
    let t512 = r21.xyz + (-r22.xyz);
    r21.x = t512.x;
    r21.y = t512.y;
    r21.z = t512.z;
    // 856: mad r21.xyz, r11.z, r21.xyzx, r22.xyzx
    let t513 = vec3<f32>(bitcast<f32>(r11i.z), bitcast<f32>(r11i.z), bitcast<f32>(r11i.z)) * r21.xyz + r22.xyz;
    r21.x = t513.x;
    r21.y = t513.y;
    r21.z = t513.z;
    // 857: max r5.z, r19.y, r19.x
    let t514 = max(r19.y, r19.x);
    r5i.z = bitcast<i32>(t514);
    // 858: max r5.z, r19.z, r5.z
    let t515 = max(r19.z, bitcast<f32>(r5i.z));
    r5i.z = bitcast<i32>(t515);
    // 859: min r5.zw, r5.z, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+01, 7.00000000e+00)
    let t516 = min(vec2<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)), vec2<f32>(10.0, 7.0));
    r5i.z = bitcast<i32>(t516.x);
    r5.w = t516.y;
    // 860: mad r19.xyz, r18.xyzx, r23.w, r21.xyzx
    let t517 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) * r23.www + r21.xyz;
    r19.x = t517.x;
    r19.y = t517.y;
    r19.z = t517.z;
    // 861: dp3 r6.x, r19.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r6.x = dot(r19.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 862: add r5.z, r5.z, l(-1.00000000e+00)
    let t518 = bitcast<f32>(r5i.z) + -1.0;
    r5i.z = bitcast<i32>(t518);
    // 863: add r21.xyz, -r19.xyzx, r6.x
    let t519 = (-r19.xyz) + r6.xxx;
    r21.x = t519.x;
    r21.y = t519.y;
    r21.z = t519.z;
    // 864: mad r21.xyz, -r5.z, r21.xyzx, r19.xyzx
    let t520 = (-vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z))) * r21.xyz + r19.xyz;
    r21.x = t520.x;
    r21.y = t520.y;
    r21.z = t520.z;
    // 865: add r26.xyz, -r22.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t521 = (-r22.xyz) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r26.x = t521.x;
    r26.y = t521.y;
    r26.z = t521.z;
    // 866: mad_sat r26.xyz, r2.w, r26.xyzx, r22.xyzx
    let t522 = saturate(vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w)) * r26.xyz + r22.xyz);
    r26.x = t522.x;
    r26.y = t522.y;
    r26.z = t522.z;
    // 867: dp3 r2.w, r26.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t523 = dot(r26.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r2i.w = bitcast<i32>(t523);
    // 868: add r27.xyz, -r26.xyzx, r2.w
    let t524 = (-r26.xyz) + vec3<f32>(bitcast<f32>(r2i.w), bitcast<f32>(r2i.w), bitcast<f32>(r2i.w));
    r27.x = t524.x;
    r27.y = t524.y;
    r27.z = t524.z;
    // 869: mad r26.xyz, r0.z, r27.xyzx, r26.xyzx
    let t525 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r27.xyz + r26.xyz;
    r26.x = t525.x;
    r26.y = t525.y;
    r26.z = t525.z;
    // 870: mov_sat r15.w, r15.w
    let t526 = saturate(bitcast<f32>(r15i.w));
    r15i.w = bitcast<i32>(t526);
    // 871: dp2 r0.z, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r2.xzxx
    let t527 = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z)));
    r0i.z = bitcast<i32>(t527);
    // 872: add r2.w, r5.w, r15.w
    let t528 = r5.w + bitcast<f32>(r15i.w);
    r2i.w = bitcast<i32>(t528);
    // 873: add r0.z, r0.z, r2.w
    let t529 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t529);
    // 874: add r0.z, r0.z, l(-8.00000012e-01)
    let t530 = bitcast<f32>(r0i.z) + -0.8;
    r0i.z = bitcast<i32>(t530);
    // 875: mad r0.z, r0.z, l(-1.61290333e-01), l(1.00000000e+00)
    let t531 = bitcast<f32>(r0i.z) * -0.16129033 + 1.0;
    r0i.z = bitcast<i32>(t531);
    // 876: max r0.z, r0.z, l(3.30000013e-01)
    let t532 = max(bitcast<f32>(r0i.z), 0.33);
    r0i.z = bitcast<i32>(t532);
    // 877: min r0.z, r0.z, l(1.00000000e+00)
    let t533 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t533);
    // 878: dp3 r2.x, r2.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t534 = dot(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r2i.x = bitcast<i32>(t534);
    // 879: add r2.yzw, r18.xxyz, r26.xxyz
    let t535 = vec3<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z)) + r26.xyz;
    r2i.y = bitcast<i32>(t535.x);
    r2i.z = bitcast<i32>(t535.y);
    r2i.w = bitcast<i32>(t535.z);
    // 880: mul_sat r2.yzw, r0.z, r2.yyzw
    let t536 = saturate(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t536.x);
    r2i.z = bitcast<i32>(t536.y);
    r2i.w = bitcast<i32>(t536.z);
    // 881: mul r0.z, r16.x, r15.w
    let t537 = bitcast<f32>(r16i.x) * bitcast<f32>(r15i.w);
    r0i.z = bitcast<i32>(t537);
    // 882: mul_sat r0.z, r2.x, r0.z
    let t538 = saturate(bitcast<f32>(r2i.x) * bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t538);
    // 883: add r18.xyz, -r2.yzwy, r20.xyzx
    let t539 = (-vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + r20.xyz;
    r18i.x = bitcast<i32>(t539.x);
    r18i.y = bitcast<i32>(t539.y);
    r18i.z = bitcast<i32>(t539.z);
    // 884: mad r2.xyw, r0.z, r18.yzyx, r2.zwzy
    let t540 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.x)) + vec3<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y));
    r2i.x = bitcast<i32>(t540.x);
    r2i.y = bitcast<i32>(t540.y);
    r2i.w = bitcast<i32>(t540.z);
    // 885: ge r0.z, r2.x, r2.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.x) >= bitcast<f32>(r2i.y));
    // 886: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 887: mov r18.xy, r2.yxyy
    let t541 = r2i.yx;
    r18i.x = t541.x;
    r18i.y = t541.y;
    // 888: mov r18.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t542 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r18i.z = t542.x;
    r18i.w = t542.y;
    // 889: add r26.xy, r2.xyxx, -r18.xyxx
    let t543 = vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)) + (-vec2<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y)));
    r26.x = t543.x;
    r26.y = t543.y;
    // 890: mov r26.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t544 = vec2<f32>(1.0, -1.0);
    r26.z = t544.x;
    r26.w = t544.y;
    // 891: mad r18.xyzw, r0.z, r26.xyzw, r18.xyzw
    let t545 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r26.xyzw + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t545.x);
    r18i.y = bitcast<i32>(t545.y);
    r18i.z = bitcast<i32>(t545.z);
    r18i.w = bitcast<i32>(t545.w);
    // 892: ge r0.z, r2.w, r18.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r2i.w) >= bitcast<f32>(r18i.x));
    // 893: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 894: mov r2.xyz, r18.xywx
    let t546 = r18i.xyw;
    r2i.x = t546.x;
    r2i.y = t546.y;
    r2i.z = t546.z;
    // 895: mov r18.xyw, r2.wywx
    let t547 = r2i.wyx;
    r18i.x = t547.x;
    r18i.y = t547.y;
    r18i.w = t547.z;
    // 896: add r18.xyzw, -r2.xyzw, r18.xyzw
    let t548 = (-vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w));
    r18i.x = bitcast<i32>(t548.x);
    r18i.y = bitcast<i32>(t548.y);
    r18i.z = bitcast<i32>(t548.z);
    r18i.w = bitcast<i32>(t548.w);
    // 897: mad r2.xyzw, r0.z, r18.xyzw, r2.xyzw
    let t549 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec4<f32>(bitcast<f32>(r18i.x), bitcast<f32>(r18i.y), bitcast<f32>(r18i.z), bitcast<f32>(r18i.w)) + vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w));
    r2i.x = bitcast<i32>(t549.x);
    r2i.y = bitcast<i32>(t549.y);
    r2i.z = bitcast<i32>(t549.z);
    r2i.w = bitcast<i32>(t549.w);
    // 898: min r0.z, r2.y, r2.w
    let t550 = min(bitcast<f32>(r2i.y), bitcast<f32>(r2i.w));
    r0i.z = bitcast<i32>(t550);
    // 899: add r0.z, -r0.z, r2.x
    let t551 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r2i.x);
    r0i.z = bitcast<i32>(t551);
    // 900: add r2.y, -r2.y, r2.w
    let t552 = (-bitcast<f32>(r2i.y)) + bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t552);
    // 901: mad r2.w, r0.z, l(6.00000000e+00), l(1.00000001e-10)
    let t553 = bitcast<f32>(r0i.z) * 6.0 + 1.0e-10;
    r2i.w = bitcast<i32>(t553);
    // 902: div r2.y, r2.y, r2.w
    let t554 = bitcast<f32>(r2i.y) / bitcast<f32>(r2i.w);
    r2i.y = bitcast<i32>(t554);
    // 903: add r2.y, r2.y, r2.z
    let t555 = bitcast<f32>(r2i.y) + bitcast<f32>(r2i.z);
    r2i.y = bitcast<i32>(t555);
    // 904: add r2.z, r2.x, l(1.00000001e-10)
    let t556 = bitcast<f32>(r2i.x) + 1.0e-10;
    r2i.z = bitcast<i32>(t556);
    // 905: div r0.z, r0.z, r2.z
    let t557 = bitcast<f32>(r0i.z) / bitcast<f32>(r2i.z);
    r0i.z = bitcast<i32>(t557);
    // 906: ge r2.z, r19.y, r19.z
    r2i.z = select(i32(0i), i32(-1i), r19.y >= r19.z);
    // 907: and r2.z, r2.z, l(1065353216)
    r2i.z = r2i.z & 1065353216i;
    // 908: add r2.w, -r19.z, r19.y
    let t558 = (-r19.z) + r19.y;
    r2i.w = bitcast<i32>(t558);
    // 909: mad r2.z, r2.z, r2.w, r19.z
    let t559 = bitcast<f32>(r2i.z) * bitcast<f32>(r2i.w) + r19.z;
    r2i.z = bitcast<i32>(t559);
    // 910: ge r2.w, r19.x, r2.z
    r2i.w = select(i32(0i), i32(-1i), r19.x >= bitcast<f32>(r2i.z));
    // 911: and r2.w, r2.w, l(1065353216)
    r2i.w = r2i.w & 1065353216i;
    // 912: add r5.z, -r2.z, r19.x
    let t560 = (-bitcast<f32>(r2i.z)) + r19.x;
    r5i.z = bitcast<i32>(t560);
    // 913: mad r2.z, r2.w, r5.z, r2.z
    let t561 = bitcast<f32>(r2i.w) * bitcast<f32>(r5i.z) + bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t561);
    // 914: min r2.x, r2.x, r2.z
    let t562 = min(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t562);
    // 915: add r2.yzw, |r2.y|, l(0.00000000e+00, 1.00000000e+00, 6.66666687e-01, 3.33333343e-01)
    let t563 = abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r2i.y = bitcast<i32>(t563.x);
    r2i.z = bitcast<i32>(t563.y);
    r2i.w = bitcast<i32>(t563.z);
    // 916: frc r2.yzw, r2.yyzw
    let t564 = fract(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)));
    r2i.y = bitcast<i32>(t564.x);
    r2i.z = bitcast<i32>(t564.y);
    r2i.w = bitcast<i32>(t564.z);
    // 917: mad r2.yzw, r2.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t565 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r2i.y = bitcast<i32>(t565.x);
    r2i.z = bitcast<i32>(t565.y);
    r2i.w = bitcast<i32>(t565.z);
    // 918: add_sat r2.yzw, |r2.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t566 = saturate(abs(vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r2i.y = bitcast<i32>(t566.x);
    r2i.z = bitcast<i32>(t566.y);
    r2i.w = bitcast<i32>(t566.z);
    // 919: add r2.yzw, r2.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t567 = vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r2i.y = bitcast<i32>(t567.x);
    r2i.z = bitcast<i32>(t567.y);
    r2i.w = bitcast<i32>(t567.z);
    // 920: mad r2.yzw, r0.z, r2.yyzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t568 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r2i.y = bitcast<i32>(t568.x);
    r2i.z = bitcast<i32>(t568.y);
    r2i.w = bitcast<i32>(t568.z);
    // 921: min r0.z, r4.z, l(1.00000000e+00)
    let t569 = min(r4.z, 1.0);
    r0i.z = bitcast<i32>(t569);
    // 922: mul r4.z, r9.y, l(5.00000000e-01)
    r4.z = r9.y * 0.5;
    // 923: max r4.z, r4.z, l(0.00000000e+00)
    r4.z = max(r4.z, 0.0);
    // 924: min r4.z, r4.z, l(5.00000000e-01)
    r4.z = min(r4.z, 0.5);
    // 925: mad_sat r5.z, r6.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t570 = saturate(r6.z * -0.5 + 1.0);
    r5i.z = bitcast<i32>(t570);
    // 926: add r0.z, r0.z, -r5.z
    let t571 = bitcast<f32>(r0i.z) + (-bitcast<f32>(r5i.z));
    r0i.z = bitcast<i32>(t571);
    // 927: mad_sat r0.z, r4.z, r0.z, r5.z
    let t572 = saturate(r4.z * bitcast<f32>(r0i.z) + bitcast<f32>(r5i.z));
    r0i.z = bitcast<i32>(t572);
    // 928: mov_sat r9.y, r9.y
    r9.y = saturate(r9.y);
    // 929: mul r4.z, r9.y, r11.y
    r4.z = r9.y * bitcast<f32>(r11i.y);
    // 930: max r0.z, r0.z, r4.z
    let t573 = max(bitcast<f32>(r0i.z), r4.z);
    r0i.z = bitcast<i32>(t573);
    // 931: mad r2.xyz, r2.x, r2.yzwy, -r21.xyzx
    let t574 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec3<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)) + (-r21.xyz);
    r2i.x = bitcast<i32>(t574.x);
    r2i.y = bitcast<i32>(t574.y);
    r2i.z = bitcast<i32>(t574.z);
    // 932: mad r2.xyz, r0.z, r2.xyzx, r21.xyzx
    let t575 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r21.xyz;
    r2i.x = bitcast<i32>(t575.x);
    r2i.y = bitcast<i32>(t575.y);
    r2i.z = bitcast<i32>(t575.z);
    // 933: mad r0.z, r12.z, l(-5.00000000e-01), l(1.00000000e+00)
    let t576 = bitcast<f32>(r12i.z) * -0.5 + 1.0;
    r0i.z = bitcast<i32>(t576);
    // 934: add_sat r2.w, r12.x, l(2.00000003e-01)
    let t577 = saturate(bitcast<f32>(r12i.x) + 0.2);
    r2i.w = bitcast<i32>(t577);
    // 935: add r2.w, r0.z, r2.w
    let t578 = bitcast<f32>(r0i.z) + bitcast<f32>(r2i.w);
    r2i.w = bitcast<i32>(t578);
    // 936: mul r2.w, r2.w, l(-4.00000006e-01)
    let t579 = bitcast<f32>(r2i.w) * -0.4;
    r2i.w = bitcast<i32>(t579);
    // 937: add r0.z, r0.z, r0.z
    let t580 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t580);
    // 938: div r0.z, r2.w, r0.z
    let t581 = bitcast<f32>(r2i.w) / bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t581);
    // 939: add_sat r0.z, r0.z, l(4.00000006e-01)
    let t582 = saturate(bitcast<f32>(r0i.z) + 0.4);
    r0i.z = bitcast<i32>(t582);
    // 940: mul r0.z, r16.z, r0.z
    let t583 = bitcast<f32>(r16i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t583);
    // 941: mul r0.z, r16.y, r0.z
    let t584 = bitcast<f32>(r16i.y) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t584);
    // 942: mul r0.z, r11.x, r0.z
    let t585 = bitcast<f32>(r11i.x) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t585);
    // 943: mul r0.z, r14.z, r0.z
    let t586 = bitcast<f32>(r14i.z) * bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t586);
    // 944: mul r2.w, r3.w, r0.z
    let t587 = r3.w * bitcast<f32>(r0i.z);
    r2i.w = bitcast<i32>(t587);
    // 945: mad r6.xyz, r20.xyzx, r23.x, r14.x
    let t588 = r20.xyz * r23.xxx + vec3<f32>(bitcast<f32>(r14i.x), bitcast<f32>(r14i.x), bitcast<f32>(r14i.x));
    r6.x = t588.x;
    r6.y = t588.y;
    r6.z = t588.z;
    // 946: mad r7.xyz, r7.xyzx, r23.y, r14.y
    let t589 = r7.xyz * r23.yyy + vec3<f32>(bitcast<f32>(r14i.y), bitcast<f32>(r14i.y), bitcast<f32>(r14i.y));
    r7.x = t589.x;
    r7.y = t589.y;
    r7.z = t589.z;
    // 947: mul r6.xyz, r6.xyzx, r7.xyzx
    let t590 = r6.xyz * r7.xyz;
    r6.x = t590.x;
    r6.y = t590.y;
    r6.z = t590.z;
    // 948: mad r7.xyz, r17.xyzx, r4.y, r0.w
    let t591 = vec3<f32>(bitcast<f32>(r17i.x), bitcast<f32>(r17i.y), bitcast<f32>(r17i.z)) * r4.yyy + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r7.x = t591.x;
    r7.y = t591.y;
    r7.z = t591.z;
    // 949: mul r6.xyz, r6.xyzx, r7.xyzx
    let t592 = r6.xyz * r7.xyz;
    r6.x = t592.x;
    r6.y = t592.y;
    r6.z = t592.z;
    // 950: mul r6.xyz, r24.xyzx, r6.xyzx
    let t593 = r24.xyz * r6.xyz;
    r6.x = t593.x;
    r6.y = t593.y;
    r6.z = t593.z;
    // 951: mad r2.xyz, r6.xyzx, r2.xyzx, r25.xyzx
    let t594 = r6.xyz * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r25.xyz;
    r2i.x = bitcast<i32>(t594.x);
    r2i.y = bitcast<i32>(t594.y);
    r2i.z = bitcast<i32>(t594.z);
    // 952: lt r0.w, l(5.00000000e-01), r2.w
    r0i.w = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r2i.w));
    // 953: mad r0.z, r0.z, r3.w, l(-5.00000000e-01)
    let t595 = bitcast<f32>(r0i.z) * r3.w + -0.5;
    r0i.z = bitcast<i32>(t595);
    // 954: mad r0.z, -r0.z, l(2.00000000e+00), l(1.00000000e+00)
    let t596 = (-bitcast<f32>(r0i.z)) * 2.0 + 1.0;
    r0i.z = bitcast<i32>(t596);
    // 955: add r6.xyz, -r22.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t597 = (-r22.xyz) + vec3<f32>(1.0, 1.0, 1.0);
    r6.x = t597.x;
    r6.y = t597.y;
    r6.z = t597.z;
    // 956: mad r6.xyz, -r0.z, r6.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t598 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * r6.xyz + vec3<f32>(1.0, 1.0, 1.0);
    r6.x = t598.x;
    r6.y = t598.y;
    r6.z = t598.z;
    // 957: add r0.z, r2.w, r2.w
    let t599 = bitcast<f32>(r2i.w) + bitcast<f32>(r2i.w);
    r0i.z = bitcast<i32>(t599);
    // 958: mul r7.xyz, r22.xyzx, r0.z
    let t600 = r22.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r7.x = t600.x;
    r7.y = t600.y;
    r7.z = t600.z;
    // 959: movc_sat r6.xyz, r0.w, r6.xyzx, r7.xyzx
    let t601 = saturate(select(r7.xyz, r6.xyz, (r0i.www != vec3<i32>(0i))));
    r6.x = t601.x;
    r6.y = t601.y;
    r6.z = t601.z;
    // 960: mad r2.xyz, r15.xyzx, r2.xyzx, r6.xyzx
    let t602 = vec3<f32>(bitcast<f32>(r15i.x), bitcast<f32>(r15i.y), bitcast<f32>(r15i.z)) * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + r6.xyz;
    r2i.x = bitcast<i32>(t602.x);
    r2i.y = bitcast<i32>(t602.y);
    r2i.z = bitcast<i32>(t602.z);
    // 961: add r2.xyz, r2.xyzx, r9.xzwx
    let t603 = vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r2i.x = bitcast<i32>(t603.x);
    r2i.y = bitcast<i32>(t603.y);
    r2i.z = bitcast<i32>(t603.z);
    // 962: min r0.z, r10.w, l(1.00000000e+00)
    let t604 = min(bitcast<f32>(r10i.w), 1.0);
    r0i.z = bitcast<i32>(t604);
    // 963: max r0.z, r0.z, l(9.80000019e-01)
    let t605 = max(bitcast<f32>(r0i.z), 0.98);
    r0i.z = bitcast<i32>(t605);
    // 964: max r2.xyz, r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t606 = max(vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r2i.x = bitcast<i32>(t606.x);
    r2i.y = bitcast<i32>(t606.y);
    r2i.z = bitcast<i32>(t606.z);
    // 965: min r2.xyz, r0.z, r2.xyzx
    let t607 = min(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)), vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r2i.x = bitcast<i32>(t607.x);
    r2i.y = bitcast<i32>(t607.y);
    r2i.z = bitcast<i32>(t607.z);
    // 966: mad r3.xyz, r8.xyzx, l(2.58205593e-01, 2.58205593e-01, 2.58205593e-01, 0.00000000e+00), r3.xyzx
    let t608 = r8.xyz * vec3<f32>(0.2582056, 0.2582056, 0.2582056) + r3.xyz;
    r3.x = t608.x;
    r3.y = t608.y;
    r3.z = t608.z;
    // 967: dp3 r0.z, r3.xyzx, r3.xyzx
    let t609 = dot(r3.xyz, r3.xyz);
    r0i.z = bitcast<i32>(t609);
    // 968: max r0.z, r0.z, l(1.17549435e-38)
    let t610 = max(bitcast<f32>(r0i.z), 1.1754944e-38);
    r0i.z = bitcast<i32>(t610);
    // 969: rsq r0.z, r0.z
    let t611 = inverseSqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t611);
    // 970: mul r3.xyz, r0.z, r3.xyzx
    let t612 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * r3.xyz;
    r3.x = t612.x;
    r3.y = t612.y;
    r3.z = t612.z;
    // 971: dp3 r0.z, -r3.xyzx, r1.xyzx
    let t613 = dot((-r3.xyz), vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t613);
    // 972: dp3 r0.w, cb0[7].xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t614 = dot(ac_light_color().xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t614);
    // 973: add r3.xyz, r0.w, -cb0[7].xyzx
    let t615 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) + (-ac_light_color().xyz);
    r3.x = t615.x;
    r3.y = t615.y;
    r3.z = t615.z;
    // 974: mad_sat r3.xyz, r3.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), cb0[7].xyzx
    let t616 = saturate(r3.xyz * vec3<f32>(-0.5, -0.5, -0.5) + ac_light_color().xyz);
    r3.x = t616.x;
    r3.y = t616.y;
    r3.z = t616.z;
    // 975: mad r6.xyz, r10.xyzx, l(5.50000012e-01, 5.50000012e-01, 5.50000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t617 = r10.xyz * vec3<f32>(0.55, 0.55, 0.55) + vec3<f32>(0.2, 0.2, 0.2);
    r6.x = t617.x;
    r6.y = t617.y;
    r6.z = t617.z;
    // 976: dp3 r0.w, r6.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t618 = dot(r6.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.w = bitcast<i32>(t618);
    // 977: add r7.xyz, -r6.xyzx, r0.w
    let t619 = (-r6.xyz) + vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w));
    r7.x = t619.x;
    r7.y = t619.y;
    r7.z = t619.z;
    // 978: add_sat r6.xyz, r6.xyzx, -r7.xyzx
    let t620 = saturate(r6.xyz + (-r7.xyz));
    r6.x = t620.x;
    r6.y = t620.y;
    r6.z = t620.z;
    // 979: dp3 r0.w, v9.xyzx, r1.xyzx
    let t621 = dot(v9.xyz, vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.w = bitcast<i32>(t621);
    // 980: mad r1.x, cb4[14].w, l(8.00000012e-01), l(2.00000003e-01)
    let t622 = m.ext[14].w * 0.8 + 0.2;
    r1i.x = bitcast<i32>(t622);
    // 981: add r7.xyz, -r2.xyzx, cb4[14].xyzx
    let t623 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + m.ext[14].xyz;
    r7.x = t623.x;
    r7.y = t623.y;
    r7.z = t623.z;
    // 982: mad r1.xyz, r1.x, r7.xyzx, r2.xyzx
    let t624 = vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * r7.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t624.x);
    r1i.y = bitcast<i32>(t624.y);
    r1i.z = bitcast<i32>(t624.z);
    // 983: max r1.xyz, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t625 = max(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r1i.x = bitcast<i32>(t625.x);
    r1i.y = bitcast<i32>(t625.y);
    r1i.z = bitcast<i32>(t625.z);
    // 984: min r1.xyz, r1.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t626 = min(vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r1i.x = bitcast<i32>(t626.x);
    r1i.y = bitcast<i32>(t626.y);
    r1i.z = bitcast<i32>(t626.z);
    // 985: add_sat r0.z, r0.z, l(2.50000000e-01)
    let t627 = saturate(bitcast<f32>(r0i.z) + 0.25);
    r0i.z = bitcast<i32>(t627);
    // 986: mul r0.z, r0.z, cb4[17].w
    let t628 = bitcast<f32>(r0i.z) * m.ext[17].w;
    r0i.z = bitcast<i32>(t628);
    // 987: mul r3.xyz, r3.xyzx, r0.z
    let t629 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z));
    r3.x = t629.x;
    r3.y = t629.y;
    r3.z = t629.z;
    // 988: mul r3.xyz, r6.xyzx, r3.xyzx
    let t630 = r6.xyz * r3.xyz;
    r3.x = t630.x;
    r3.y = t630.y;
    r3.z = t630.z;
    // 989: max r0.z, r1.w, r0.w
    let t631 = max(bitcast<f32>(r1i.w), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t631);
    // 990: add r0.z, r0.z, l(5.00000000e-01)
    let t632 = bitcast<f32>(r0i.z) + 0.5;
    r0i.z = bitcast<i32>(t632);
    // 991: add_sat r0.z, -r0.z, l(1.00000000e+00)
    let t633 = saturate((-bitcast<f32>(r0i.z)) + 1.0);
    r0i.z = bitcast<i32>(t633);
    // 992: mul r0.z, r0.z, r6.w
    let t634 = bitcast<f32>(r0i.z) * r6.w;
    r0i.z = bitcast<i32>(t634);
    // 993: mad r2.xyz, r3.xyzx, r0.z, r2.xyzx
    let t635 = r3.xyz * vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t635.x);
    r2i.y = bitcast<i32>(t635.y);
    r2i.z = bitcast<i32>(t635.z);
    // 994: add r3.xyz, -r1.xyzx, r2.xyzx
    let t636 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r3.x = t636.x;
    r3.y = t636.y;
    r3.z = t636.z;
    // 995: mad r3.xyz, r13.w, r3.xyzx, r1.xyzx
    let t637 = r13.www * r3.xyz + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    r3.x = t637.x;
    r3.y = t637.y;
    r3.z = t637.z;
    // 996: add r0.z, -r4.w, l(1.00000000e+00)
    let t638 = (-r4.w) + 1.0;
    r0i.z = bitcast<i32>(t638);
    // 997: mul r0.z, r0.z, cb4[20].z
    let t639 = bitcast<f32>(r0i.z) * m.ext[20].z;
    r0i.z = bitcast<i32>(t639);
    // 998: mul r0.z, r0.z, cb4[20].w
    let t640 = bitcast<f32>(r0i.z) * m.ext[20].w;
    r0i.z = bitcast<i32>(t640);
    // 999: mul_sat r0.w, r0.z, l(4.00000000e+00)
    let t641 = saturate(bitcast<f32>(r0i.z) * 4.0);
    r0i.w = bitcast<i32>(t641);
    // 1000: mul r0.w, r0.w, cb4[15].w
    let t642 = bitcast<f32>(r0i.w) * m.ext[15].w;
    r0i.w = bitcast<i32>(t642);
    // 1001: add r3.xyz, -r2.xyzx, r3.xyzx
    let t643 = (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z))) + r3.xyz;
    r3.x = t643.x;
    r3.y = t643.y;
    r3.z = t643.z;
    // 1002: mad r2.xyz, r0.w, r3.xyzx, r2.xyzx
    let t644 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * r3.xyz + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r2i.x = bitcast<i32>(t644.x);
    r2i.y = bitcast<i32>(t644.y);
    r2i.z = bitcast<i32>(t644.z);
    // 1003: mad r1.xyz, r4.x, r1.xyzx, -r2.xyzx
    let t645 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t645.x);
    r1i.y = bitcast<i32>(t645.y);
    r1i.z = bitcast<i32>(t645.z);
    // 1004: mad r1.xyz, r4.x, r1.xyzx, r2.xyzx
    let t646 = r4.xxx * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t646.x);
    r1i.y = bitcast<i32>(t646.y);
    r1i.z = bitcast<i32>(t646.z);
    // 1005: add r2.xyz, -r1.xyzx, r13.xyzx
    let t647 = (-vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r13i.x), bitcast<f32>(r13i.y), bitcast<f32>(r13i.z));
    r2i.x = bitcast<i32>(t647.x);
    r2i.y = bitcast<i32>(t647.y);
    r2i.z = bitcast<i32>(t647.z);
    // 1006: mad o0.xyz, cb4[18].x, r2.xyzx, r1.xyzx
    let t648 = m.ext[18].xxx * vec3<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.z)) + vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y), bitcast<f32>(r1i.z));
    o0.x = t648.x;
    o0.y = t648.y;
    o0.z = t648.z;
    // 1007: mul r1.xy, r0.xyxx, cb0[22].xyxx
    let t649 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r1i.x = bitcast<i32>(t649.x);
    r1i.y = bitcast<i32>(t649.y);
    // 1008: lt r0.x, cb0[21].x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 1009: mad r0.y, -r0.y, cb0[22].y, cb0[22].y
    let t650 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.y = bitcast<i32>(t650);
    // 1010: movc r0.x, r0.x, r0.y, r1.y
    r0i.x = select(r1i.y, r0i.y, (r0i.x != i32(0i)));
    // 1011: mul r0.y, r1.x, l(2.50000000e-01)
    let t651 = bitcast<f32>(r1i.x) * 0.25;
    r0i.y = bitcast<i32>(t651);
    // 1012: ge r1.x, r0.y, -r0.y
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 1013: frc r0.y, |r0.y|
    let t652 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t652);
    // 1014: movc r0.y, r1.x, r0.y, -r0.y
    let t653 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r1i.x != i32(0i)));
    r0i.y = bitcast<i32>(t653);
    // 1015: mul r0.xy, r0.xyxx, l(2.50000000e-01, 4.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t654 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 4.0);
    r0i.x = bitcast<i32>(t654.x);
    r0i.y = bitcast<i32>(t654.y);
    // 1016: ge r1.x, r0.x, -r0.x
    r1i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 1017: frc r0.x, |r0.x|
    let t655 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t655);
    // 1018: movc r0.x, r1.x, r0.x, -r0.x
    let t656 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r1i.x != i32(0i)));
    r0i.x = bitcast<i32>(t656);
    // 1019: mul r0.x, r0.x, l(4.00000000e+00)
    let t657 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t657);
    // 1020: ftoi r0.xy, r0.xyxx
    let t658 = vec2<i32>(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = t658.x;
    r0i.y = t658.y;
    // 1021: ishl r0.x, r0.x, l(2)
    r0i.x = r0i.x << (bitcast<u32>(2i) & u32(31u));
    // 1022: iadd r0.x, r0.y, r0.x
    r0i.x = r0i.y + r0i.x;
    // 1023: mul r0.x, l(6.25000000e-02), icb[r0.x + 3].w
    let t659 = 0.0625 * ac_cloth_alpha_t_icb[r0i.x + 3].w;
    r0i.x = bitcast<i32>(t659);
    // 1024: ge r0.y, r11.w, r0.x
    r0i.y = select(i32(0i), i32(-1i), bitcast<f32>(r11i.w) >= bitcast<f32>(r0i.x));
    // 1025: sample_l_indexable(texture2d) r1.x, r5.xyxx, t4.wxyz, s2, cb4[23].y
    let t660 = ac_sample_level(main_tex, 0u, r5.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.x = bitcast<i32>(t660);
    // 1026: sqrt r0.z, r0.z
    let t661 = sqrt(bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t661);
    // 1027: add_sat r0.z, r0.z, cb4[18].w
    let t662 = saturate(bitcast<f32>(r0i.z) + m.ext[18].w);
    r0i.z = bitcast<i32>(t662);
    // 1028: mad r1.y, r12.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t663 = bitcast<f32>(r12i.y) * -0.06666667 + 1.0;
    r1i.y = bitcast<i32>(t663);
    // 1029: max r1.y, r1.y, l(0.00000000e+00)
    let t664 = max(bitcast<f32>(r1i.y), 0.0);
    r1i.y = bitcast<i32>(t664);
    // 1030: mul r0.z, r0.z, r1.y
    let t665 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.y);
    r0i.z = bitcast<i32>(t665);
    // 1031: mul r2.x, r0.z, l(1.00000005e-03)
    let t666 = bitcast<f32>(r0i.z) * 0.001;
    r2i.x = bitcast<i32>(t666);
    // 1032: mov r2.y, l(0)
    r2i.y = 0i;
    // 1033: add r3.xyzw, r2.xyyx, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y), bitcast<f32>(r2i.y), bitcast<f32>(r2i.x)) + r5.xyxy;
    // 1034: sample_b_indexable(texture2d) r1.y, r3.xyxx, t4.xwyz, s2, cb4[23].y
    let t667 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.y = bitcast<i32>(t667);
    // 1035: sample_b_indexable(texture2d) r1.z, r3.zwzz, t4.xywz, s2, cb4[23].y
    let t668 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t668);
    // 1036: max r1.y, r1.z, r1.y
    let t669 = max(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t669);
    // 1037: mad r1.zw, r0.z, l(0.00000000e+00, 0.00000000e+00, 1.00000005e-03, 1.00000005e-03), r5.xxxy
    let t670 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec2<f32>(0.001, 0.001) + r5.xy;
    r1i.z = bitcast<i32>(t670.x);
    r1i.w = bitcast<i32>(t670.y);
    // 1038: sample_b_indexable(texture2d) r1.z, r1.zwzz, t4.xywz, s2, cb4[23].y
    let t671 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t671);
    // 1039: mov r2.zw, -r2.x
    let t672 = (-vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)));
    r2i.z = bitcast<i32>(t672.x);
    r2i.w = bitcast<i32>(t672.y);
    // 1040: add r3.xyzw, r2.xzwy, r5.xyxy
    r3 = vec4<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.z), bitcast<f32>(r2i.w), bitcast<f32>(r2i.y)) + r5.xyxy;
    // 1041: sample_b_indexable(texture2d) r1.w, r3.xyxx, t4.xyzw, s2, cb4[23].y
    let t673 = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t673);
    // 1042: max r1.z, r1.w, r1.z
    let t674 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t674);
    // 1043: max r1.y, r1.z, r1.y
    let t675 = max(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t675);
    // 1044: sample_b_indexable(texture2d) r1.z, r3.zwzz, t4.xywz, s2, cb4[23].y
    let t676 = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t676);
    // 1045: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r5.xyxy
    let t677 = vec4<f32>(bitcast<f32>(r2i.y), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x), bitcast<f32>(r2i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r5.xyxy;
    r2i.x = bitcast<i32>(t677.x);
    r2i.y = bitcast<i32>(t677.y);
    r2i.z = bitcast<i32>(t677.z);
    r2i.w = bitcast<i32>(t677.w);
    // 1046: sample_b_indexable(texture2d) r1.w, r2.xyxx, t4.xyzw, s2, cb4[23].y
    let t678 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t678);
    // 1047: max r1.z, r1.w, r1.z
    let t679 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t679);
    // 1048: sample_b_indexable(texture2d) r1.w, r2.zwzz, t4.xyzw, s2, cb4[23].y
    let t680 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.z), bitcast<f32>(r2i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t680);
    // 1049: mad r2.xy, -r0.z, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r5.xyxx
    let t681 = (-vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z))) * vec2<f32>(0.001, 0.001) + r5.xy;
    r2i.x = bitcast<i32>(t681.x);
    r2i.y = bitcast<i32>(t681.y);
    // 1050: sample_b_indexable(texture2d) r2.x, r2.xyxx, t4.wxyz, s2, cb4[23].y
    let t682 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r2i.x), bitcast<f32>(r2i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r2i.x = bitcast<i32>(t682);
    // 1051: max r1.w, r1.w, r2.x
    let t683 = max(bitcast<f32>(r1i.w), bitcast<f32>(r2i.x));
    r1i.w = bitcast<i32>(t683);
    // 1052: max r1.z, r1.w, r1.z
    let t684 = max(bitcast<f32>(r1i.w), bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t684);
    // 1053: max r1.y, r1.z, r1.y
    let t685 = max(bitcast<f32>(r1i.z), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t685);
    // 1054: max r1.y, r1.x, r1.y
    let t686 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r1i.y = bitcast<i32>(t686);
    // 1055: add r1.y, r1.y, l(-3.00000012e-01)
    let t687 = bitcast<f32>(r1i.y) + -0.3;
    r1i.y = bitcast<i32>(t687);
    // 1056: mul_sat r1.y, r1.y, l(2.50000000e+00)
    let t688 = saturate(bitcast<f32>(r1i.y) * 2.5);
    r1i.y = bitcast<i32>(t688);
    // 1057: add r0.z, r0.z, r0.z
    let t689 = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t689);
    // 1058: min r0.z, r0.z, l(1.00000000e+00)
    let t690 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t690);
    // 1059: add r1.y, -r1.x, r1.y
    let t691 = (-bitcast<f32>(r1i.x)) + bitcast<f32>(r1i.y);
    r1i.y = bitcast<i32>(t691);
    // 1060: mad r0.z, r0.z, r1.y, r1.x
    let t692 = bitcast<f32>(r0i.z) * bitcast<f32>(r1i.y) + bitcast<f32>(r1i.x);
    r0i.z = bitcast<i32>(t692);
    // 1061: add r0.z, -r13.w, r0.z
    let t693 = (-r13.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t693);
    // 1062: mad r0.z, r0.w, r0.z, r13.w
    let t694 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.z) + r13.w;
    r0i.z = bitcast<i32>(t694);
    // 1063: mul_sat r0.w, r0.z, l(1.00001001e+00)
    let t695 = saturate(bitcast<f32>(r0i.z) * 1.00001);
    r0i.w = bitcast<i32>(t695);
    // 1064: ge r0.x, r0.w, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.w) >= bitcast<f32>(r0i.x));
    // 1065: and r0.xy, r0.xyxx, l(1065353216, 1065353216, 0, 0)
    let t696 = r0i.xy & vec2<i32>(1065353216i, 1065353216i);
    r0i.x = t696.x;
    r0i.y = t696.y;
    // 1066: add r0.x, -r0.z, r0.x
    let t697 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t697);
    // 1067: mad r0.x, cb4[15].z, r0.x, r0.z
    let t698 = m.ext[15].z * bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t698);
    // 1068: min r0.x, r0.x, r0.z
    let t699 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t699);
    // 1069: mul r0.x, r0.x, cb4[16].y
    let t700 = bitcast<f32>(r0i.x) * m.ext[16].y;
    r0i.x = bitcast<i32>(t700);
    // 1070: min r0.x, r0.x, r0.y
    let t701 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t701);
    // 1071: mad r1.xyzw, v5.xyzw, cb4[10].xyxy, cb4[10].zwzw
    let t702 = v5.xyzw * m.ext[10].xyxy + m.ext[10].zwzw;
    r1i.x = bitcast<i32>(t702.x);
    r1i.y = bitcast<i32>(t702.y);
    r1i.z = bitcast<i32>(t702.z);
    r1i.w = bitcast<i32>(t702.w);
    // 1072: add r0.yz, -r1.xxyx, r1.zzwz
    let t703 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y))) + vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t703.x);
    r0i.z = bitcast<i32>(t703.y);
    // 1073: mad r0.yz, cb4[17].x, r0.yyzy, r1.xxyx
    let t704 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.y));
    r0i.y = bitcast<i32>(t704.x);
    r0i.z = bitcast<i32>(t704.y);
    // 1074: sample_indexable(texture2d) r1.xyz, r0.yzyy, t12.xyzw, s13
    let t705 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t705.x);
    r1i.y = bitcast<i32>(t705.y);
    r1i.z = bitcast<i32>(t705.z);
    // 1075: sample_indexable(texture2d) r0.yzw, r0.yzyy, t13.wxyz, s14
    let t706 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t706.x);
    r0i.z = bitcast<i32>(t706.y);
    r0i.w = bitcast<i32>(t706.z);
    // 1076: round_ne r1.w, cb4[16].w
    let t707 = round(m.ext[16].w);
    r1i.w = bitcast<i32>(t707);
    // 1077: add r0.yzw, -r0.zzyw, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t708 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y), bitcast<f32>(r0i.w))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t708.x);
    r0i.z = bitcast<i32>(t708.y);
    r0i.w = bitcast<i32>(t708.z);
    // 1078: max r0.y, r0.y, r1.w
    let t709 = max(bitcast<f32>(r0i.y), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t709);
    // 1079: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t710 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t710);
    // 1080: round_ne r2.x, cb4[17].y
    let t711 = round(m.ext[17].y);
    r2i.x = bitcast<i32>(t711);
    // 1081: add r1.xyz, -r1.yzxy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t712 = (-vec3<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z), bitcast<f32>(r1i.x))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t712.x);
    r1i.y = bitcast<i32>(t712.y);
    r1i.z = bitcast<i32>(t712.z);
    // 1082: max r1.x, r1.x, r2.x
    let t713 = max(bitcast<f32>(r1i.x), bitcast<f32>(r2i.x));
    r1i.x = bitcast<i32>(t713);
    // 1083: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t714 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t714);
    // 1084: min r0.zw, r0.zzzw, r1.yyyz
    let t715 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.y), bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t715.x);
    r0i.w = bitcast<i32>(t715.y);
    // 1085: max r0.z, r0.z, r1.w
    let t716 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t716);
    // 1086: min r0.y, r0.y, r0.z
    let t717 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t717);
    // 1087: max r0.z, r0.w, r2.x
    let t718 = max(bitcast<f32>(r0i.w), bitcast<f32>(r2i.x));
    r0i.z = bitcast<i32>(t718);
    // 1088: min r0.z, r1.x, r0.z
    let t719 = min(bitcast<f32>(r1i.x), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t719);
    // 1089: min r0.y, r0.z, r0.y
    let t720 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t720);
    // 1090: round_ne r0.y, r0.y
    let t721 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t721);
    // 1091: max r0.z, cb4[17].z, l(1.09999999e-02)
    let t722 = max(m.ext[17].z, 0.011);
    r0i.z = bitcast<i32>(t722);
    // 1092: min r0.z, r0.z, l(1.00000000e+00)
    let t723 = min(bitcast<f32>(r0i.z), 1.0);
    r0i.z = bitcast<i32>(t723);
    // 1093: add r0.w, r0.x, l(-8.99999961e-03)
    let t724 = bitcast<f32>(r0i.x) + -0.009;
    r0i.w = bitcast<i32>(t724);
    // 1094: round_pi r0.w, r0.w
    let t725 = ceil(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t725);
    // 1095: min r0.x, r0.w, r0.x
    let t726 = min(bitcast<f32>(r0i.w), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t726);
    // 1096: mul r0.w, r0.y, r0.x
    let t727 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.w = bitcast<i32>(t727);
    // 1097: mad r0.x, r0.x, r0.y, -r0.z
    let t728 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + (-bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t728);
    // 1098: lt r0.x, r0.x, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) < 0.0);
    // 1099: discard_nz r0.x
    if (r0i.x != 0i) { discard; }
    // 1100: mov o0.w, r0.w
    let t729 = bitcast<f32>(r0i.w);
    o0.w = t729;
    // 1101: ret
    return o0;
}

// The forward pass of the material.
fn ac_forward(i: VsOut, front: bool) -> vec4<f32> {
    return ac_cloth_alpha_t(i, front, ac_main_shadow(i));
}

// Where the forward pass puts a vertex.
fn ac_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sn = m.ext[6];
    let x = ac_sample_level(vertex_tex, 12u, v.uv1 * sn.xy + sn.zw, vec4<f32>(0.0), 0.0).r * m.ext[21].x * -0.006;
    return v.pos + v.normal * min(max(x, -1.0), 0.0);
}

// Where the line pass puts a vertex.
fn ac_line_vertex(v: VsIn) -> vec3<f32> {
    let reach = ac_reach(v.pos);
    let sn = m.ext[6];
    let x = ac_sample_level(vertex_tex, 12u, v.uv1 * sn.xy + sn.zw, vec4<f32>(0.0), 0.0).r * m.ext[21].x * -0.006;
    var y = min(max(x, -1.0), 0.0);
    let lw = m.ext[20].w * m.ext[20].z;
    let sm = m.ext[5];
    let z = (1.0 - ac_sample_level(line_tex, 3u, v.uv0 * sm.xy + sm.zw, vec4<f32>(0.0), 0.0).b) * lw * 0.003 + 0.5;
    let k = (lw * -3.0 + 4.0) * -y;
    y = k * (y * 0.5 - z) + z;
    y = min(max(y * 2.0 - 1.0, -1.0), 1.0);
    return v.pos + v.normal * (y * reach + x);
}

// AC/cloth_alpha, the line pass, pixel program.
const ac_cloth_alpha_t_line_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_alpha_t_line(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 67: mad r0.xy, v5.xyxx, cb3[11].xyxx, cb3[11].zwzz
    let t1 = v5.xy * m.ext[11].xy + m.ext[11].zw;
    r0i.x = bitcast<i32>(t1.x);
    r0i.y = bitcast<i32>(t1.y);
    // 68: sample_indexable(texture2d) r0.xyz, r0.xyxx, t2.xyzw, s5
    let t2 = ac_sample(over7_tex, 11u, vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec4<f32>(0.0)).xyz;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 69: max r1.xyz, r0.zzyz, r0.yxxy
    let t3 = max(vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.y)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)));
    r1i.x = bitcast<i32>(t3.x);
    r1.y = t3.y;
    r1i.z = bitcast<i32>(t3.z);
    // 70: add_sat r1.xyz, r0.xyzx, -r1.xyzx
    let t4 = saturate(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))));
    r1i.x = bitcast<i32>(t4.x);
    r1.y = t4.y;
    r1i.z = bitcast<i32>(t4.z);
    // 71: min r0.xy, r0.yzyy, r0.xyxx
    let t5 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)));
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    // 72: add r0.xy, r0.xyxx, l(-1.00000001e-01, -1.00000001e-01, 0.00000000e+00, 0.00000000e+00)
    let t6 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) + vec2<f32>(-0.1, -0.1);
    r0i.x = bitcast<i32>(t6.x);
    r0i.y = bitcast<i32>(t6.y);
    // 73: mul_sat r0.xy, r0.xyxx, l(1.11111116e+00, 1.11111116e+00, 0.00000000e+00, 0.00000000e+00)
    let t7 = saturate(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(1.1111112, 1.1111112));
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 74: add_sat r0.z, cb3[21].z, l(-1.00000000e+00)
    let t8 = saturate(m.ext[21].z + -1.0);
    r0i.z = bitcast<i32>(t8);
    // 75: mad r2.xy, cb3[9].zwzz, v5.xyxx, cb3[9].xyxx
    let t9 = m.ext[9].zw * v5.xy + m.ext[9].xy;
    r2.x = t9.x;
    r2.y = t9.y;
    // 76: sample_indexable(texture2d) r3.xy, r2.xyxx, t1.xyzw, s4
    let t10 = ac_sample(liquid_tex, 13u, r2.xy, vec4<f32>(0.0)).xy;
    r3i.x = bitcast<i32>(t10.x);
    r3i.y = bitcast<i32>(t10.y);
    // 77: add r3.xz, r3.yyxy, l(-1.00000001e-01, 0.00000000e+00, -1.00000001e-01, 0.00000000e+00)
    let t11 = vec2<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.x)) + vec2<f32>(-0.1, -0.1);
    r3i.x = bitcast<i32>(t11.x);
    r3.z = t11.y;
    // 78: add_sat r3.xz, r3.xxzx, r3.xxzx
    let t12 = saturate(vec2<f32>(bitcast<f32>(r3i.x), r3.z) + vec2<f32>(bitcast<f32>(r3i.x), r3.z));
    r3i.x = bitcast<i32>(t12.x);
    r3.z = t12.y;
    // 79: mad r4.xy, r3.xzxx, l(-2.00000000e+00, -2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t13 = vec2<f32>(bitcast<f32>(r3i.x), r3.z) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r4i.x = bitcast<i32>(t13.x);
    r4i.y = bitcast<i32>(t13.y);
    // 80: mul r3.xz, r3.xxzx, r3.xxzx
    let t14 = vec2<f32>(bitcast<f32>(r3i.x), r3.z) * vec2<f32>(bitcast<f32>(r3i.x), r3.z);
    r3i.x = bitcast<i32>(t14.x);
    r3.z = t14.y;
    // 81: mul r3.xz, r3.xxzx, r4.xxyx
    let t15 = vec2<f32>(bitcast<f32>(r3i.x), r3.z) * vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r3i.x = bitcast<i32>(t15.x);
    r3.z = t15.y;
    // 82: mul r0.z, r0.z, r3.x
    let t16 = bitcast<f32>(r0i.z) * bitcast<f32>(r3i.x);
    r0i.z = bitcast<i32>(t16);
    // 83: mul r0.w, r3.z, cb3[21].z
    let t17 = r3.z * m.ext[21].z;
    r0i.w = bitcast<i32>(t17);
    // 84: max r0.z, r0.w, r0.z
    let t18 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t18);
    // 85: min r0.z, r1.x, r0.z
    let t19 = min(bitcast<f32>(r1i.x), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t19);
    // 86: add_sat r4.xyz, cb3[22].xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t20 = saturate(m.ext[22].xyz + vec3<f32>(-1.0, -1.0, -1.0));
    r4i.x = bitcast<i32>(t20.x);
    r4i.y = bitcast<i32>(t20.y);
    r4i.z = bitcast<i32>(t20.z);
    // 87: mul r4.xyz, r3.x, r4.xyzx
    let t21 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t21.x);
    r4i.y = bitcast<i32>(t21.y);
    r4i.z = bitcast<i32>(t21.z);
    // 88: mul r5.xyz, r3.z, cb3[22].xyzx
    let t22 = r3.zzz * m.ext[22].xyz;
    r5i.x = bitcast<i32>(t22.x);
    r5i.y = bitcast<i32>(t22.y);
    r5i.z = bitcast<i32>(t22.z);
    // 89: max r4.xyz, r4.xyzx, r5.xyzx
    let t23 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.x = bitcast<i32>(t23.x);
    r4i.y = bitcast<i32>(t23.y);
    r4i.z = bitcast<i32>(t23.z);
    // 90: min r0.w, r1.y, r4.x
    let t24 = min(r1.y, bitcast<f32>(r4i.x));
    r0i.w = bitcast<i32>(t24);
    // 91: min r0.xy, r0.xyxx, r4.yzyy
    let t25 = min(vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)), vec2<f32>(bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r0i.x = bitcast<i32>(t25.x);
    r0i.y = bitcast<i32>(t25.y);
    // 92: add r0.z, r0.w, r0.z
    let t26 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t26);
    // 93: add_sat r0.w, cb3[24].y, l(-1.00000000e+00)
    let t27 = saturate(m.color1.y + -1.0);
    r0i.w = bitcast<i32>(t27);
    // 94: mul r0.w, r0.w, r3.x
    let t28 = bitcast<f32>(r0i.w) * bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t28);
    // 95: mul r1.x, r3.z, cb3[24].y
    let t29 = r3.z * m.color1.y;
    r1i.x = bitcast<i32>(t29);
    // 96: max r0.w, r0.w, r1.x
    let t30 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t30);
    // 97: min r0.w, r1.z, r0.w
    let t31 = min(bitcast<f32>(r1i.z), bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t31);
    // 98: add r0.z, r0.w, r0.z
    let t32 = bitcast<f32>(r0i.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t32);
    // 99: add r0.x, r0.x, r0.z
    let t33 = bitcast<f32>(r0i.x) + bitcast<f32>(r0i.z);
    r0i.x = bitcast<i32>(t33);
    // 100: add r0.x, r0.y, r0.x
    let t34 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t34);
    // 101: min r0.x, r0.x, l(1.00000000e+00)
    let t35 = min(bitcast<f32>(r0i.x), 1.0);
    r0i.x = bitcast<i32>(t35);
    // 102: add r0.y, r0.x, l(-1.00000001e-01)
    let t36 = bitcast<f32>(r0i.x) + -0.1;
    r0i.y = bitcast<i32>(t36);
    // 103: mad r0.x, r0.x, l(2.00000000e+00), l(-3.00000012e-01)
    let t37 = bitcast<f32>(r0i.x) * 2.0 + -0.3;
    r0i.x = bitcast<i32>(t37);
    // 104: mul_sat r0.y, r0.y, l(1.17647064e+00)
    let t38 = saturate(bitcast<f32>(r0i.y) * 1.1764706);
    r0i.y = bitcast<i32>(t38);
    // 105: mad r0.z, r0.y, l(-2.00000000e+00), l(3.00000000e+00)
    let t39 = bitcast<f32>(r0i.y) * -2.0 + 3.0;
    r0i.z = bitcast<i32>(t39);
    // 106: mul r0.y, r0.y, r0.y
    let t40 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t40);
    // 107: mul r0.y, r0.y, r0.z
    let t41 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.z);
    r0i.y = bitcast<i32>(t41);
    // 108: min r0.y, r0.y, l(1.00000000e+00)
    let t42 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t42);
    // 109: mul r1.xyzw, v5.xyxy, l(1.28000000e+02, 1.28000000e+02, 6.40000000e+01, 6.40000000e+01)
    let t43 = v5.xyxy * vec4<f32>(128.0, 128.0, 64.0, 64.0);
    r1i.x = bitcast<i32>(t43.x);
    r1.y = t43.y;
    r1i.z = bitcast<i32>(t43.z);
    r1i.w = bitcast<i32>(t43.w);
    // 110: round_ni r4.xyzw, r1.xyzw
    let t44 = floor(vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r4i.x = bitcast<i32>(t44.x);
    r4i.y = bitcast<i32>(t44.y);
    r4i.z = bitcast<i32>(t44.z);
    r4.w = t44.w;
    // 111: frc r1.xyzw, r1.xyzw
    let t45 = fract(vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.x = bitcast<i32>(t45.x);
    r1.y = t45.y;
    r1i.z = bitcast<i32>(t45.z);
    r1i.w = bitcast<i32>(t45.w);
    // 112: add r5.xyzw, r4.zwzw, l(0.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t46 = vec4<f32>(bitcast<f32>(r4i.z), r4.w, bitcast<f32>(r4i.z), r4.w) + vec4<f32>(0.0, 1.0, 1.0, 1.0);
    r5i.x = bitcast<i32>(t46.x);
    r5i.y = bitcast<i32>(t46.y);
    r5i.z = bitcast<i32>(t46.z);
    r5.w = t46.w;
    // 113: dp2 r0.z, r5.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t47 = dot(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec2<f32>(12.9898, 78.233));
    r0i.z = bitcast<i32>(t47);
    // 114: dp2 r0.w, r5.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t48 = dot(vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t48);
    // 115: sincos r0.zw, null, r0.zzzw
    let sc115_sin = sin(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    let t49 = sc115_sin;
    r0i.z = bitcast<i32>(t49.x);
    r0i.w = bitcast<i32>(t49.y);
    // 116: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
    let t50 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(43758.547, 43758.547);
    r0i.z = bitcast<i32>(t50.x);
    r0i.w = bitcast<i32>(t50.y);
    // 117: frc r0.zw, r0.zzzw
    let t51 = fract(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.z = bitcast<i32>(t51.x);
    r0i.w = bitcast<i32>(t51.y);
    // 118: mul r5.xyzw, r1.xyzw, r1.xyzw
    let t52 = vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w));
    r5i.x = bitcast<i32>(t52.x);
    r5i.y = bitcast<i32>(t52.y);
    r5i.z = bitcast<i32>(t52.z);
    r5.w = t52.w;
    // 119: mad r1.xyzw, -r1.xyzw, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 2.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 3.00000000e+00, 3.00000000e+00)
    let t53 = (-vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w))) * vec4<f32>(2.0, 2.0, 2.0, 2.0) + vec4<f32>(3.0, 3.0, 3.0, 3.0);
    r1i.x = bitcast<i32>(t53.x);
    r1.y = t53.y;
    r1i.z = bitcast<i32>(t53.z);
    r1i.w = bitcast<i32>(t53.w);
    // 120: mul r6.xyzw, r1.xyzw, r5.xyzw
    let t54 = vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w);
    r6.x = t54.x;
    r6.y = t54.y;
    r6i.z = bitcast<i32>(t54.z);
    r6i.w = bitcast<i32>(t54.w);
    // 121: mad r1.xyzw, -r5.xyzw, r1.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t55 = (-vec4<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z), r5.w)) * vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec4<f32>(1.0, 1.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t55.x);
    r1.y = t55.y;
    r1i.z = bitcast<i32>(t55.z);
    r1i.w = bitcast<i32>(t55.w);
    // 122: mul r0.w, r0.w, r6.z
    let t56 = bitcast<f32>(r0i.w) * bitcast<f32>(r6i.z);
    r0i.w = bitcast<i32>(t56);
    // 123: mad r0.z, r1.z, r0.z, r0.w
    let t57 = bitcast<f32>(r1i.z) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.w);
    r0i.z = bitcast<i32>(t57);
    // 124: mul r0.z, r0.z, r6.w
    let t58 = bitcast<f32>(r0i.z) * bitcast<f32>(r6i.w);
    r0i.z = bitcast<i32>(t58);
    // 125: dp2 r0.w, r4.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t59 = dot(vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t59);
    // 126: sincos r0.w, null, r0.w
    let sc126_sin = sin(bitcast<f32>(r0i.w));
    let t60 = sc126_sin;
    r0i.w = bitcast<i32>(t60);
    // 127: mul r0.w, r0.w, l(4.37585469e+04)
    let t61 = bitcast<f32>(r0i.w) * 43758.547;
    r0i.w = bitcast<i32>(t61);
    // 128: frc r0.w, r0.w
    let t62 = fract(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t62);
    // 129: add r5.xyzw, r4.xyzw, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t63 = vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z), r4.w) + vec4<f32>(1.0, 1.0, 1.0, 0.0);
    r5i.x = bitcast<i32>(t63.x);
    r5i.y = bitcast<i32>(t63.y);
    r5i.z = bitcast<i32>(t63.z);
    r5.w = t63.w;
    // 130: dp2 r3.x, r5.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t64 = dot(vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec2<f32>(12.9898, 78.233));
    r3i.x = bitcast<i32>(t64);
    // 131: dp2 r3.z, r5.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    r3.z = dot(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec2<f32>(12.9898, 78.233));
    // 132: sincos r3.xz, null, r3.xxzx
    let sc132_sin = sin(vec2<f32>(bitcast<f32>(r3i.x), r3.z));
    let t65 = sc132_sin;
    r3i.x = bitcast<i32>(t65.x);
    r3.z = t65.y;
    // 133: mul r3.xz, r3.xxzx, l(4.37585469e+04, 0.00000000e+00, 4.37585469e+04, 0.00000000e+00)
    let t66 = vec2<f32>(bitcast<f32>(r3i.x), r3.z) * vec2<f32>(43758.547, 43758.547);
    r3i.x = bitcast<i32>(t66.x);
    r3.z = t66.y;
    // 134: frc r3.xz, r3.xxzx
    let t67 = fract(vec2<f32>(bitcast<f32>(r3i.x), r3.z));
    r3i.x = bitcast<i32>(t67.x);
    r3.z = t67.y;
    // 135: mul r3.xz, r3.xxzx, r6.zzxz
    let t68 = vec2<f32>(bitcast<f32>(r3i.x), r3.z) * vec2<f32>(bitcast<f32>(r6i.z), r6.x);
    r3i.x = bitcast<i32>(t68.x);
    r3.z = t68.y;
    // 136: mad r0.w, r1.z, r0.w, r3.x
    let t69 = bitcast<f32>(r1i.z) * bitcast<f32>(r0i.w) + bitcast<f32>(r3i.x);
    r0i.w = bitcast<i32>(t69);
    // 137: mad r0.z, r1.w, r0.w, r0.z
    let t70 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.w) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t70);
    // 138: dp2 r0.w, r4.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t71 = dot(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t71);
    // 139: add r4.xyzw, r4.xyxy, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t72 = vec4<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r4i.x = bitcast<i32>(t72.x);
    r4i.y = bitcast<i32>(t72.y);
    r4i.z = bitcast<i32>(t72.z);
    r4.w = t72.w;
    // 140: sincos r0.w, null, r0.w
    let sc140_sin = sin(bitcast<f32>(r0i.w));
    let t73 = sc140_sin;
    r0i.w = bitcast<i32>(t73);
    // 141: mul r0.zw, r0.zzzw, l(0.00000000e+00, 0.00000000e+00, 2.50000000e-01, 4.37585469e+04)
    let t74 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec2<f32>(0.25, 43758.547);
    r0i.z = bitcast<i32>(t74.x);
    r0i.w = bitcast<i32>(t74.y);
    // 142: frc r0.w, r0.w
    let t75 = fract(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t75);
    // 143: dp2 r1.z, r4.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t76 = dot(vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec2<f32>(12.9898, 78.233));
    r1i.z = bitcast<i32>(t76);
    // 144: dp2 r1.w, r4.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t77 = dot(vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec2<f32>(12.9898, 78.233));
    r1i.w = bitcast<i32>(t77);
    // 145: sincos r1.zw, null, r1.zzzw
    let sc145_sin = sin(vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    let t78 = sc145_sin;
    r1i.z = bitcast<i32>(t78.x);
    r1i.w = bitcast<i32>(t78.y);
    // 146: mul r1.zw, r1.zzzw, l(0.00000000e+00, 0.00000000e+00, 4.37585469e+04, 4.37585469e+04)
    let t79 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * vec2<f32>(43758.547, 43758.547);
    r1i.z = bitcast<i32>(t79.x);
    r1i.w = bitcast<i32>(t79.y);
    // 147: frc r1.zw, r1.zzzw
    let t80 = fract(vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    r1i.z = bitcast<i32>(t80.x);
    r1i.w = bitcast<i32>(t80.y);
    // 148: mad r1.w, r1.x, r1.w, r3.z
    let t81 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.w) + r3.z;
    r1i.w = bitcast<i32>(t81);
    // 149: mul r1.zw, r1.zzzw, r6.xxxy
    let t82 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) * r6.xy;
    r1i.z = bitcast<i32>(t82.x);
    r1i.w = bitcast<i32>(t82.y);
    // 150: mad r0.w, r1.x, r0.w, r1.z
    let t83 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.w) + bitcast<f32>(r1i.z);
    r0i.w = bitcast<i32>(t83);
    // 151: mad r0.w, r1.y, r0.w, r1.w
    let t84 = r1.y * bitcast<f32>(r0i.w) + bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t84);
    // 152: mad r0.z, r0.w, l(1.25000000e-01), r0.z
    let t85 = bitcast<f32>(r0i.w) * 0.125 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t85);
    // 153: mul r1.xy, v5.xyxx, l(3.20000000e+01, 3.20000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t86 = v5.xy * vec2<f32>(32.0, 32.0);
    r1i.x = bitcast<i32>(t86.x);
    r1.y = t86.y;
    // 154: round_ni r1.zw, r1.xxxy
    let t87 = floor(vec2<f32>(bitcast<f32>(r1i.x), r1.y));
    r1i.z = bitcast<i32>(t87.x);
    r1i.w = bitcast<i32>(t87.y);
    // 155: frc r1.xy, r1.xyxx
    let t88 = fract(vec2<f32>(bitcast<f32>(r1i.x), r1.y));
    r1i.x = bitcast<i32>(t88.x);
    r1.y = t88.y;
    // 156: add r3.xz, r1.zzwz, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t89 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec2<f32>(1.0, 1.0);
    r3i.x = bitcast<i32>(t89.x);
    r3.z = t89.y;
    // 157: dp2 r0.w, r3.xzxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t90 = dot(vec2<f32>(bitcast<f32>(r3i.x), r3.z), vec2<f32>(12.9898, 78.233));
    r0i.w = bitcast<i32>(t90);
    // 158: sincos r0.w, null, r0.w
    let sc158_sin = sin(bitcast<f32>(r0i.w));
    let t91 = sc158_sin;
    r0i.w = bitcast<i32>(t91);
    // 159: mul r0.w, r0.w, l(4.37585469e+04)
    let t92 = bitcast<f32>(r0i.w) * 43758.547;
    r0i.w = bitcast<i32>(t92);
    // 160: frc r0.w, r0.w
    let t93 = fract(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t93);
    // 161: mul r3.xz, r1.xxyx, r1.xxyx
    let t94 = vec2<f32>(bitcast<f32>(r1i.x), r1.y) * vec2<f32>(bitcast<f32>(r1i.x), r1.y);
    r3i.x = bitcast<i32>(t94.x);
    r3.z = t94.y;
    // 162: mad r1.xy, -r1.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 3.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t95 = (-vec2<f32>(bitcast<f32>(r1i.x), r1.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(3.0, 3.0);
    r1i.x = bitcast<i32>(t95.x);
    r1.y = t95.y;
    // 163: mul r4.xy, r1.xyxx, r3.xzxx
    let t96 = vec2<f32>(bitcast<f32>(r1i.x), r1.y) * vec2<f32>(bitcast<f32>(r3i.x), r3.z);
    r4i.x = bitcast<i32>(t96.x);
    r4i.y = bitcast<i32>(t96.y);
    // 164: mad r1.xy, -r3.xzxx, r1.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t97 = (-vec2<f32>(bitcast<f32>(r3i.x), r3.z)) * vec2<f32>(bitcast<f32>(r1i.x), r1.y) + vec2<f32>(1.0, 1.0);
    r1i.x = bitcast<i32>(t97.x);
    r1.y = t97.y;
    // 165: mul r0.w, r0.w, r4.x
    let t98 = bitcast<f32>(r0i.w) * bitcast<f32>(r4i.x);
    r0i.w = bitcast<i32>(t98);
    // 166: add r5.xyzw, r1.zwzw, l(1.00000000e+00, 0.00000000e+00, 0.00000000e+00, 1.00000000e+00)
    let t99 = vec4<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)) + vec4<f32>(1.0, 0.0, 0.0, 1.0);
    r5i.x = bitcast<i32>(t99.x);
    r5i.y = bitcast<i32>(t99.y);
    r5i.z = bitcast<i32>(t99.z);
    r5.w = t99.w;
    // 167: dp2 r1.z, r1.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t100 = dot(vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)), vec2<f32>(12.9898, 78.233));
    r1i.z = bitcast<i32>(t100);
    // 168: sincos r1.z, null, r1.z
    let sc168_sin = sin(bitcast<f32>(r1i.z));
    let t101 = sc168_sin;
    r1i.z = bitcast<i32>(t101);
    // 169: mul r1.z, r1.z, l(4.37585469e+04)
    let t102 = bitcast<f32>(r1i.z) * 43758.547;
    r1i.z = bitcast<i32>(t102);
    // 170: frc r1.z, r1.z
    let t103 = fract(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t103);
    // 171: dp2 r1.w, r5.zwzz, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t104 = dot(vec2<f32>(bitcast<f32>(r5i.z), r5.w), vec2<f32>(12.9898, 78.233));
    r1i.w = bitcast<i32>(t104);
    // 172: dp2 r3.x, r5.xyxx, l(1.29898005e+01, 7.82330017e+01, 0.00000000e+00, 0.00000000e+00)
    let t105 = dot(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y)), vec2<f32>(12.9898, 78.233));
    r3i.x = bitcast<i32>(t105);
    // 173: sincos r3.x, null, r3.x
    let sc173_sin = sin(bitcast<f32>(r3i.x));
    let t106 = sc173_sin;
    r3i.x = bitcast<i32>(t106);
    // 174: mul r3.x, r3.x, l(4.37585469e+04)
    let t107 = bitcast<f32>(r3i.x) * 43758.547;
    r3i.x = bitcast<i32>(t107);
    // 175: frc r3.x, r3.x
    let t108 = fract(bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t108);
    // 176: mul r3.x, r3.x, r4.x
    let t109 = bitcast<f32>(r3i.x) * bitcast<f32>(r4i.x);
    r3i.x = bitcast<i32>(t109);
    // 177: mad r1.z, r1.x, r1.z, r3.x
    let t110 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.z) + bitcast<f32>(r3i.x);
    r1i.z = bitcast<i32>(t110);
    // 178: sincos r1.w, null, r1.w
    let sc178_sin = sin(bitcast<f32>(r1i.w));
    let t111 = sc178_sin;
    r1i.w = bitcast<i32>(t111);
    // 179: mul r1.w, r1.w, l(4.37585469e+04)
    let t112 = bitcast<f32>(r1i.w) * 43758.547;
    r1i.w = bitcast<i32>(t112);
    // 180: frc r1.w, r1.w
    let t113 = fract(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t113);
    // 181: mad r0.w, r1.x, r1.w, r0.w
    let t114 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.w) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t114);
    // 182: mul r0.w, r0.w, r4.y
    let t115 = bitcast<f32>(r0i.w) * bitcast<f32>(r4i.y);
    r0i.w = bitcast<i32>(t115);
    // 183: mad r0.w, r1.y, r1.z, r0.w
    let t116 = r1.y * bitcast<f32>(r1i.z) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t116);
    // 184: mad r0.z, r0.w, l(5.00000000e-01), r0.z
    let t117 = bitcast<f32>(r0i.w) * 0.5 + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t117);
    // 185: mul r0.z, r0.z, l(7.50000000e-01)
    let t118 = bitcast<f32>(r0i.z) * 0.75;
    r0i.z = bitcast<i32>(t118);
    // 186: add r2.zw, r2.xxxy, l(0.00000000e+00, 0.00000000e+00, 1.25000002e-02, 1.25000002e-02)
    let t119 = r2.xy + vec2<f32>(0.0125, 0.0125);
    r2i.z = bitcast<i32>(t119.x);
    r2.w = t119.y;
    // 187: sample_indexable(texture2d) r0.w, r2.zyzz, t1.xzwy, s4
    let t120 = ac_sample(liquid_tex, 13u, vec2<f32>(bitcast<f32>(r2i.z), r2.y), vec4<f32>(0.0)).y;
    r0i.w = bitcast<i32>(t120);
    // 188: sample_indexable(texture2d) r1.x, r2.xwxx, t1.yxzw, s4
    let t121 = ac_sample(liquid_tex, 13u, r2.xw, vec4<f32>(0.0)).y;
    r1i.x = bitcast<i32>(t121);
    // 189: add r1.x, -r3.y, r1.x
    let t122 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r1i.x);
    r1i.x = bitcast<i32>(t122);
    // 190: add r0.w, -r3.y, r0.w
    let t123 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t123);
    // 191: mul r2.x, r0.x, r0.w
    r2.x = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.w);
    // 192: mul r2.y, r0.x, r1.x
    r2.y = bitcast<f32>(r0i.x) * bitcast<f32>(r1i.x);
    // 193: mov r2.z, l(0)
    r2i.z = 0i;
    // 194: add r1.xyz, -r2.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t124 = (-vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z))) + vec3<f32>(0.0, 0.0, 1.0);
    r1i.x = bitcast<i32>(t124.x);
    r1.y = t124.y;
    r1i.z = bitcast<i32>(t124.z);
    // 195: dp3 r0.x, r1.xyzx, r1.xyzx
    let t125 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.x = bitcast<i32>(t125);
    // 196: rsq r0.x, r0.x
    let t126 = inverseSqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t126);
    // 197: mad r1.xyz, r1.xyzx, r0.x, l(-0.00000000e+00, -0.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t127 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec3<f32>(-0.0, -0.0, -1.0);
    r1i.x = bitcast<i32>(t127.x);
    r1.y = t127.y;
    r1i.z = bitcast<i32>(t127.z);
    // 198: mad r1.xyz, r0.y, r1.xyzx, l(0.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t128 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(0.0, 0.0, 1.0);
    r1i.x = bitcast<i32>(t128.x);
    r1.y = t128.y;
    r1i.z = bitcast<i32>(t128.z);
    // 199: dp3 r0.x, r1.xyzx, r1.xyzx
    let t129 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r0i.x = bitcast<i32>(t129);
    // 200: rsq r0.x, r0.x
    let t130 = inverseSqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t130);
    // 201: mul r1.xyz, r0.x, r1.xyzx
    let t131 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t131.x);
    r1.y = t131.y;
    r1i.z = bitcast<i32>(t131.z);
    // 202: mov r2.x, v6.x
    r2.x = v6.x;
    // 203: mov r2.y, v8.x
    r2.y = v8.x;
    // 204: mov r2.z, v7.x
    r2i.z = bitcast<i32>(v7.x);
    // 205: dp3 r3.x, r2.xyzx, r1.xyzx
    let t132 = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.x = bitcast<i32>(t132);
    // 206: mov r4.x, v6.y
    r4i.x = bitcast<i32>(v6.y);
    // 207: mov r4.y, v8.y
    r4i.y = bitcast<i32>(v8.y);
    // 208: mov r4.z, v7.y
    r4i.z = bitcast<i32>(v7.y);
    // 209: dp3 r3.y, r4.xyzx, r1.xyzx
    let t133 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.y = bitcast<i32>(t133);
    // 210: mov r5.x, v6.z
    r5i.x = bitcast<i32>(v6.z);
    // 211: mov r5.y, v8.z
    r5i.y = bitcast<i32>(v8.z);
    // 212: mov r5.z, v7.z
    r5i.z = bitcast<i32>(v7.z);
    // 213: dp3 r3.z, r5.xyzx, r1.xyzx
    r3.z = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 214: add r6.xyz, -v2.xyzx, cb0[20].xyzx
    let t134 = (-v2.xyz) + vec4<f32>(g.eye.xyz, 0.0).xyz;
    r6.x = t134.x;
    r6.y = t134.y;
    r6i.z = bitcast<i32>(t134.z);
    // 215: dp3 r0.x, r6.xyzx, r6.xyzx
    let t135 = dot(vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)), vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z)));
    r0i.x = bitcast<i32>(t135);
    // 216: rsq r0.x, r0.x
    let t136 = inverseSqrt(bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t136);
    // 217: mul r6.xyz, r0.x, r6.xyzx
    let t137 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) * vec3<f32>(r6.x, r6.y, bitcast<f32>(r6i.z));
    r6.x = t137.x;
    r6.y = t137.y;
    r6i.z = bitcast<i32>(t137.z);
    // 218: eq r0.x, cb0[24].w, l(0.00000000e+00)
    r0i.x = select(i32(0i), i32(-1i), vec4<f32>(0.0).w == 0.0);
    // 219: movc r7.x, r0.x, r6.x, cb0[64].z
    r7.x = select(ac_view_col(0).z, r6.x, (r0i.x != i32(0i)));
    // 220: movc r7.y, r0.x, r6.y, cb0[65].z
    r7.y = select(ac_view_col(1).z, r6.y, (r0i.x != i32(0i)));
    // 221: movc r7.z, r0.x, r6.z, cb0[66].z
    r7i.z = select(bitcast<i32>(ac_view_col(2).z), r6i.z, (r0i.x != i32(0i)));
    // 222: dp3 r0.x, r3.xyzx, r7.xyzx
    let t138 = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)));
    r0i.x = bitcast<i32>(t138);
    // 223: add r0.x, -r0.x, l(1.00000000e+00)
    let t139 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t139);
    // 224: max r0.w, r0.x, l(9.99999975e-05)
    let t140 = max(bitcast<f32>(r0i.x), 0.0001);
    r0i.w = bitcast<i32>(t140);
    // 225: mul_sat r0.x, r0.x, l(2.40000000e+01)
    let t141 = saturate(bitcast<f32>(r0i.x) * 24.0);
    r0i.x = bitcast<i32>(t141);
    // 226: add r0.x, -r0.x, l(1.00000000e+00)
    let t142 = (-bitcast<f32>(r0i.x)) + 1.0;
    r0i.x = bitcast<i32>(t142);
    // 227: mul r1.w, r0.w, r0.w
    let t143 = bitcast<f32>(r0i.w) * bitcast<f32>(r0i.w);
    r1i.w = bitcast<i32>(t143);
    // 228: mul r0.w, r0.w, r1.w
    let t144 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w);
    r0i.w = bitcast<i32>(t144);
    // 229: mad r0.w, r0.w, l(1.20000000e+01), l(3.00000012e-01)
    let t145 = bitcast<f32>(r0i.w) * 12.0 + 0.3;
    r0i.w = bitcast<i32>(t145);
    // 230: min r0.w, r0.w, l(1.00000000e+00)
    let t146 = min(bitcast<f32>(r0i.w), 1.0);
    r0i.w = bitcast<i32>(t146);
    // 231: max r0.z, r0.z, r0.w
    let t147 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t147);
    // 232: mad r3.xyz, r0.y, l(1.59999967e-01, 2.20000029e-01, 2.69999981e-01, 0.00000000e+00), l(8.00000012e-01, 6.99999988e-01, 5.50000012e-01, 0.00000000e+00)
    let t148 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(0.15999997, 0.22000003, 0.26999998) + vec3<f32>(0.8, 0.7, 0.55);
    r3i.x = bitcast<i32>(t148.x);
    r3i.y = bitcast<i32>(t148.y);
    r3.z = t148.z;
    // 233: mov_sat r0.w, cb3[21].y
    let t149 = saturate(m.ext[21].y);
    r0i.w = bitcast<i32>(t149);
    // 234: mad r6.xy, v5.xyxx, cb3[5].xyxx, cb3[5].zwzz
    let t150 = v5.xy * m.ext[5].xy + m.ext[5].zw;
    r6.x = t150.x;
    r6.y = t150.y;
    // 235: sample_indexable(texture2d) r8.xyz, r6.xyxx, t0.xywz, s3
    let t151 = ac_sample(alpha_mask_tex, 4u, r6.xy, vec4<f32>(0.49803922, 0.49803922, 1.0, 1.0)).xyw;
    r8i.x = bitcast<i32>(t151.x);
    r8i.y = bitcast<i32>(t151.y);
    r8i.z = bitcast<i32>(t151.z);
    // 236: mul r8.x, r8.x, r8.z
    let t152 = bitcast<f32>(r8i.x) * bitcast<f32>(r8i.z);
    r8i.x = bitcast<i32>(t152);
    // 237: mad r8.xy, r8.xyxx, l(2.00000000e+00, 2.00000000e+00, 0.00000000e+00, 0.00000000e+00), l(-1.00000000e+00, -1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t153 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * vec2<f32>(2.0, 2.0) + vec2<f32>(-1.0, -1.0);
    r8i.x = bitcast<i32>(t153.x);
    r8i.y = bitcast<i32>(t153.y);
    // 238: dp2 r1.w, r8.xyxx, r8.xyxx
    let t154 = dot(vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)), vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r1i.w = bitcast<i32>(t154);
    // 239: min r1.w, r1.w, l(1.00000000e+00)
    let t155 = min(bitcast<f32>(r1i.w), 1.0);
    r1i.w = bitcast<i32>(t155);
    // 240: add r1.w, -r1.w, l(1.00000000e+00)
    let t156 = (-bitcast<f32>(r1i.w)) + 1.0;
    r1i.w = bitcast<i32>(t156);
    // 241: sqrt r1.w, r1.w
    let t157 = sqrt(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t157);
    // 242: max r8.z, r1.w, l(1.00000002e-16)
    let t158 = max(bitcast<f32>(r1i.w), 1.0e-16);
    r8i.z = bitcast<i32>(t158);
    // 243: add r1.w, r8.z, l(-1.00000000e+00)
    let t159 = bitcast<f32>(r8i.z) + -1.0;
    r1i.w = bitcast<i32>(t159);
    // 244: mad r0.w, r0.w, r1.w, l(1.00000000e+00)
    let t160 = bitcast<f32>(r0i.w) * bitcast<f32>(r1i.w) + 1.0;
    r0i.w = bitcast<i32>(t160);
    // 245: mul r1.xyw, r0.w, r1.xyxz
    let t161 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t161.x);
    r1.y = t161.y;
    r1i.w = bitcast<i32>(t161.z);
    // 246: mul r6.zw, r8.xxxy, cb3[21].y
    let t162 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * m.ext[21].yy;
    r6i.z = bitcast<i32>(t162.x);
    r6i.w = bitcast<i32>(t162.y);
    // 247: mad r1.xy, r6.zwzz, r1.z, r1.xyxx
    let t163 = vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.w)) * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), r1.y);
    r1i.x = bitcast<i32>(t163.x);
    r1.y = t163.y;
    // 248: dp3 r0.w, r1.xywx, r1.xywx
    let t164 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.w)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.w)));
    r0i.w = bitcast<i32>(t164);
    // 249: rsq r0.w, r0.w
    let t165 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t165);
    // 250: mul r1.xyz, r0.w, r1.xywx
    let t166 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t166.x);
    r1.y = t166.y;
    r1i.z = bitcast<i32>(t166.z);
    // 251: dp3 r9.x, r2.xyzx, r1.xyzx
    let t167 = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r9i.x = bitcast<i32>(t167);
    // 252: dp3 r2.x, r2.xyzx, r8.xyzx
    r2.x = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    // 253: dp3 r9.y, r4.xyzx, r1.xyzx
    let t168 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r9i.y = bitcast<i32>(t168);
    // 254: dp3 r2.y, r4.xyzx, r8.xyzx
    r2.y = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    // 255: dp3 r2.z, r5.xyzx, r8.xyzx
    let t169 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r2i.z = bitcast<i32>(t169);
    // 256: dp3 r9.z, r5.xyzx, r1.xyzx
    let t170 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r9i.z = bitcast<i32>(t170);
    // 257: dp3 r0.w, r9.xyzx, r9.xyzx
    let t171 = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r0i.w = bitcast<i32>(t171);
    // 258: rsq r0.w, r0.w
    let t172 = inverseSqrt(bitcast<f32>(r0i.w));
    r0i.w = bitcast<i32>(t172);
    // 259: mul r1.xyz, r0.w, r9.xyzx
    let t173 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r1i.x = bitcast<i32>(t173.x);
    r1.y = t173.y;
    r1i.z = bitcast<i32>(t173.z);
    // 260: mul r4.xy, r1.y, cb0[65].xyxx
    let t174 = r1.yy * ac_view_col(1).xy;
    r4i.x = bitcast<i32>(t174.x);
    r4i.y = bitcast<i32>(t174.y);
    // 261: mad r4.xy, cb0[64].xyxx, r1.x, r4.xyxx
    let t175 = ac_view_col(0).xy * vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t175.x);
    r4i.y = bitcast<i32>(t175.y);
    // 262: mad r4.xy, cb0[66].xyxx, r1.z, r4.xyxx
    let t176 = ac_view_col(2).xy * vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y));
    r4i.x = bitcast<i32>(t176.x);
    r4i.y = bitcast<i32>(t176.y);
    // 263: mad r4.xy, r4.xyxx, l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t177 = vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)) * vec2<f32>(0.5, 0.5) + vec2<f32>(0.5, 0.5);
    r4i.x = bitcast<i32>(t177.x);
    r4i.y = bitcast<i32>(t177.y);
    // 264: sample_indexable(texture2d) r5.xyzw, r4.xyxx, t6.xyzw, s10
    let t178 = ac_sample(over1_tex, 5u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(0.0)).xyzw;
    r5i.x = bitcast<i32>(t178.x);
    r5i.y = bitcast<i32>(t178.y);
    r5i.z = bitcast<i32>(t178.z);
    r5.w = t178.w;
    // 265: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r5.xyzx
    let t179 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r8i.x = t179.x;
    r8i.y = t179.y;
    r8i.z = t179.z;
    // 266: ne r0.w, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00), cb3[23].x
    r0i.w = select(i32(0i), i32(-1i), 0.0 != m.ext[23].x);
    // 267: add r9.xyz, cb3[3].xyzx, -cb3[7].xyzx
    let t180 = m.ext[3].xyz + (-m.ext[7].xyz);
    r9i.x = bitcast<i32>(t180.x);
    r9i.y = bitcast<i32>(t180.y);
    r9i.z = bitcast<i32>(t180.z);
    // 268: mad r4.zw, v5.xxxy, cb3[13].xxxy, cb3[13].zzzw
    let t181 = v5.xy * m.ext[13].xy + m.ext[13].zw;
    r4i.z = bitcast<i32>(t181.x);
    r4.w = t181.y;
    // 269: sample_indexable(texture2d) r10.xyz, r4.zwzz, t5.xyzw, s7
    let t182 = ac_sample(color_mask_tex, 1u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(0.0)).xyz;
    r10i.x = bitcast<i32>(t182.x);
    r10i.y = bitcast<i32>(t182.y);
    r10i.z = bitcast<i32>(t182.z);
    // 270: mad r9.xyz, r10.x, r9.xyzx, cb3[7].xyzx
    let t183 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.x), bitcast<f32>(r10i.x)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) + m.ext[7].xyz;
    r9i.x = bitcast<i32>(t183.x);
    r9i.y = bitcast<i32>(t183.y);
    r9i.z = bitcast<i32>(t183.z);
    // 271: add r11.xyz, -r9.xyzx, cb3[12].xyzx
    let t184 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + m.ext[12].xyz;
    r11.x = t184.x;
    r11.y = t184.y;
    r11.z = t184.z;
    // 272: mad r9.xyz, r10.y, r11.xyzx, r9.xyzx
    let t185 = vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.y), bitcast<f32>(r10i.y)) * r11.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t185.x);
    r9i.y = bitcast<i32>(t185.y);
    r9i.z = bitcast<i32>(t185.z);
    // 273: add r10.xyw, -r9.xyxz, cb3[8].xyxz
    let t186 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + m.ext[8].xyz;
    r10i.x = bitcast<i32>(t186.x);
    r10i.y = bitcast<i32>(t186.y);
    r10.w = t186.z;
    // 274: mad r9.xyz, r10.z, r10.xywx, r9.xyzx
    let t187 = vec3<f32>(bitcast<f32>(r10i.z), bitcast<f32>(r10i.z), bitcast<f32>(r10i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), r10.w) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t187.x);
    r9i.y = bitcast<i32>(t187.y);
    r9i.z = bitcast<i32>(t187.z);
    // 275: sample_b_indexable(texture2d) r10.xyzw, r6.xyxx, t4.xyzw, s2, cb3[23].y
    let t188 = ac_sample_bias(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[23].y).xyzw;
    r10i.x = bitcast<i32>(t188.x);
    r10i.y = bitcast<i32>(t188.y);
    r10i.z = bitcast<i32>(t188.z);
    r10.w = t188.w;
    // 276: mul r9.xyz, r9.xyzx, r10.xyzx
    let t189 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r9i.x = bitcast<i32>(t189.x);
    r9i.y = bitcast<i32>(t189.y);
    r9i.z = bitcast<i32>(t189.z);
    // 277: movc r9.xyz, r0.w, r9.xyzx, r10.xyzx
    let t190 = select(r10i.xyz, r9i.xyz, (r0i.www != vec3<i32>(0i)));
    r9i.x = t190.x;
    r9i.y = t190.y;
    r9i.z = t190.z;
    // 278: mad r10.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r9.xyzx
    let t191 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r10i.x = bitcast<i32>(t191.x);
    r10i.y = bitcast<i32>(t191.y);
    r10i.z = bitcast<i32>(t191.z);
    // 279: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t192 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r10i.x = bitcast<i32>(t192.x);
    r10i.y = bitcast<i32>(t192.y);
    r10i.z = bitcast<i32>(t192.z);
    // 280: add r5.xyz, r5.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t193 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r5i.x = bitcast<i32>(t193.x);
    r5i.y = bitcast<i32>(t193.y);
    r5i.z = bitcast<i32>(t193.z);
    // 281: mad r5.xyz, r5.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r9.xyzx
    let t194 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r5i.x = bitcast<i32>(t194.x);
    r5i.y = bitcast<i32>(t194.y);
    r5i.z = bitcast<i32>(t194.z);
    // 282: movc r5.xyz, r8.xyzx, r10.xyzx, r5.xyzx
    let t195 = select(r5i.xyz, r10i.xyz, (r8i.xyz != vec3<i32>(0i)));
    r5i.x = t195.x;
    r5i.y = t195.y;
    r5i.z = t195.z;
    // 283: add r5.xyz, -r9.xyzx, r5.xyzx
    let t196 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t196.x);
    r5i.y = bitcast<i32>(t196.y);
    r5i.z = bitcast<i32>(t196.z);
    // 284: sample_indexable(texture2d) r8.xyz, r6.xyxx, t7.xyzw, s11
    let t197 = ac_sample(over4_tex, 8u, r6.xy, vec4<f32>(1.0)).xyz;
    r8i.x = bitcast<i32>(t197.x);
    r8i.y = bitcast<i32>(t197.y);
    r8i.z = bitcast<i32>(t197.z);
    // 285: mul r4.zw, r8.xxxy, cb3[23].zzzw
    let t198 = vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)) * m.ext[23].zw;
    r4i.z = bitcast<i32>(t198.x);
    r4.w = t198.y;
    // 286: mul r0.w, r8.z, cb3[19].y
    let t199 = bitcast<f32>(r8i.z) * m.ext[19].y;
    r0i.w = bitcast<i32>(t199);
    // 287: mul_sat r2.w, r5.w, r4.z
    r2.w = saturate(r5.w * bitcast<f32>(r4i.z));
    // 288: mad_sat r5.xyz, r2.w, r5.xyzx, r9.xyzx
    let t200 = saturate(r2.www * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r5i.x = bitcast<i32>(t200.x);
    r5i.y = bitcast<i32>(t200.y);
    r5i.z = bitcast<i32>(t200.z);
    // 289: sample_indexable(texture2d) r8.xyzw, r4.xyxx, t8.xyzw, s9
    let t201 = ac_sample(over2_tex, 6u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(0.0)).xyzw;
    r8i.x = bitcast<i32>(t201.x);
    r8i.y = bitcast<i32>(t201.y);
    r8i.z = bitcast<i32>(t201.z);
    r8i.w = bitcast<i32>(t201.w);
    // 290: sample_indexable(texture2d) r11.xyzw, r4.xyxx, t9.xyzw, s8
    r11 = ac_sample(over3_tex, 7u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(0.0)).xyzw;
    // 291: mad r4.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t202 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r4i.x = bitcast<i32>(t202.x);
    r4i.y = bitcast<i32>(t202.y);
    r4i.z = bitcast<i32>(t202.z);
    // 292: add r4.xyz, r4.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t203 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r4i.x = bitcast<i32>(t203.x);
    r4i.y = bitcast<i32>(t203.y);
    r4i.z = bitcast<i32>(t203.z);
    // 293: add r10.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t204 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-0.5, -0.5, -0.5);
    r10i.x = bitcast<i32>(t204.x);
    r10i.y = bitcast<i32>(t204.y);
    r10i.z = bitcast<i32>(t204.z);
    // 294: mad r10.xyz, r10.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r5.xyzx
    let t205 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r10i.x = bitcast<i32>(t205.x);
    r10i.y = bitcast<i32>(t205.y);
    r10i.z = bitcast<i32>(t205.z);
    // 295: lt r8.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r8.xyzx
    let t206 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r8i.x = t206.x;
    r8i.y = t206.y;
    r8i.z = t206.z;
    // 296: mul_sat r2.w, r4.w, r8.w
    r2.w = saturate(r4.w * bitcast<f32>(r8i.w));
    // 297: movc r4.xyz, r8.xyzx, r4.xyzx, r10.xyzx
    let t207 = select(r10i.xyz, r4i.xyz, (r8i.xyz != vec3<i32>(0i)));
    r4i.x = t207.x;
    r4i.y = t207.y;
    r4i.z = t207.z;
    // 298: add r4.xyz, -r5.xyzx, r4.xyzx
    let t208 = (-vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t208.x);
    r4i.y = bitcast<i32>(t208.y);
    r4i.z = bitcast<i32>(t208.z);
    // 299: mad_sat r4.xyz, r2.w, r4.xyzx, r5.xyzx
    let t209 = saturate(r2.www * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)));
    r4i.x = bitcast<i32>(t209.x);
    r4i.y = bitcast<i32>(t209.y);
    r4i.z = bitcast<i32>(t209.z);
    // 300: mad r5.xyz, r11.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t210 = r11.xyz * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r5i.x = bitcast<i32>(t210.x);
    r5i.y = bitcast<i32>(t210.y);
    r5i.z = bitcast<i32>(t210.z);
    // 301: add r5.xyz, r5.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t211 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r5i.x = bitcast<i32>(t211.x);
    r5i.y = bitcast<i32>(t211.y);
    r5i.z = bitcast<i32>(t211.z);
    // 302: add r8.xyz, r11.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00)
    let t212 = r11.xyz + vec3<f32>(-0.5, -0.5, -0.5);
    r8i.x = bitcast<i32>(t212.x);
    r8i.y = bitcast<i32>(t212.y);
    r8i.z = bitcast<i32>(t212.z);
    // 303: mad r8.xyz, r8.xyzx, l(2.00000000e+00, 2.00000000e+00, 2.00000000e+00, 0.00000000e+00), r4.xyzx
    let t213 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(2.0, 2.0, 2.0) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r8i.x = bitcast<i32>(t213.x);
    r8i.y = bitcast<i32>(t213.y);
    r8i.z = bitcast<i32>(t213.z);
    // 304: lt r10.xyz, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), r11.xyzx
    let t214 = select(vec3<i32>(0i), vec3<i32>(-1i), vec3<f32>(0.5, 0.5, 0.5) < r11.xyz);
    r10i.x = t214.x;
    r10i.y = t214.y;
    r10i.z = t214.z;
    // 305: mul_sat r0.w, r0.w, r11.w
    let t215 = saturate(bitcast<f32>(r0i.w) * r11.w);
    r0i.w = bitcast<i32>(t215);
    // 306: movc r5.xyz, r10.xyzx, r5.xyzx, r8.xyzx
    let t216 = select(r8i.xyz, r5i.xyz, (r10i.xyz != vec3<i32>(0i)));
    r5i.x = t216.x;
    r5i.y = t216.y;
    r5i.z = t216.z;
    // 307: add r5.xyz, -r4.xyzx, r5.xyzx
    let t217 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z));
    r5i.x = bitcast<i32>(t217.x);
    r5i.y = bitcast<i32>(t217.y);
    r5i.z = bitcast<i32>(t217.z);
    // 308: mad_sat r4.xyz, r0.w, r5.xyzx, r4.xyzx
    let t218 = saturate(vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r4i.x = bitcast<i32>(t218.x);
    r4i.y = bitcast<i32>(t218.y);
    r4i.z = bitcast<i32>(t218.z);
    // 309: add r4.xyz, -r9.xyzx, r4.xyzx
    let t219 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t219.x);
    r4i.y = bitcast<i32>(t219.y);
    r4i.z = bitcast<i32>(t219.z);
    // 310: mad r4.xyz, cb3[24].x, r4.xyzx, r9.xyzx
    let t220 = m.color1.xxx * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r4i.x = bitcast<i32>(t220.x);
    r4i.y = bitcast<i32>(t220.y);
    r4i.z = bitcast<i32>(t220.z);
    // 311: add r5.xyz, -r4.xyzx, cb3[2].xyzx
    let t221 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + m.ext[2].xyz;
    r5i.x = bitcast<i32>(t221.x);
    r5i.y = bitcast<i32>(t221.y);
    r5i.z = bitcast<i32>(t221.z);
    // 312: sample_indexable(texture2d) r6.zw, r6.xyxx, t10.ywxz, s1
    let t222 = ac_sample(line_tex, 3u, r6.xy, vec4<f32>(0.0)).xz;
    r6i.z = bitcast<i32>(t222.x);
    r6i.w = bitcast<i32>(t222.y);
    // 313: mul r0.w, r6.z, cb3[2].w
    let t223 = bitcast<f32>(r6i.z) * m.ext[2].w;
    r0i.w = bitcast<i32>(t223);
    // 314: add r2.w, -r6.w, l(1.00000000e+00)
    r2.w = (-bitcast<f32>(r6i.w)) + 1.0;
    // 315: mad r4.xyz, r0.w, r5.xyzx, r4.xyzx
    let t224 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t224.x);
    r4i.y = bitcast<i32>(t224.y);
    r4i.z = bitcast<i32>(t224.z);
    // 316: add r3.xyz, r3.xyzx, -r4.xyzx
    let t225 = vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z) + (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r3i.x = bitcast<i32>(t225.x);
    r3i.y = bitcast<i32>(t225.y);
    r3.z = t225.z;
    // 317: mad r3.xyz, r0.z, r3.xyzx, r4.xyzx
    let t226 = vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t226.x);
    r3i.y = bitcast<i32>(t226.y);
    r3.z = t226.z;
    // 318: add_sat r0.xzw, r0.x, r3.xxyz
    let t227 = saturate(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.x), bitcast<f32>(r0i.x)) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z));
    r0i.x = bitcast<i32>(t227.x);
    r0i.z = bitcast<i32>(t227.y);
    r0i.w = bitcast<i32>(t227.z);
    // 319: add r0.xzw, -r4.xxyz, r0.xxzw
    let t228 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z))) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t228.x);
    r0i.z = bitcast<i32>(t228.y);
    r0i.w = bitcast<i32>(t228.z);
    // 320: mad r0.xzw, r0.y, r0.xxzw, r4.xxyz
    let t229 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.x = bitcast<i32>(t229.x);
    r0i.z = bitcast<i32>(t229.y);
    r0i.w = bitcast<i32>(t229.z);
    // 321: dp3 r3.x, r7.xyzx, r1.xyzx
    let t230 = dot(vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.x = bitcast<i32>(t230);
    // 322: mad_sat r3.y, r3.x, l(-3.49999994e-01), l(9.49999988e-01)
    let t231 = saturate(bitcast<f32>(r3i.x) * -0.35 + 0.95);
    r3i.y = bitcast<i32>(t231);
    // 323: add r3.x, -r3.x, l(1.00000000e+00)
    let t232 = (-bitcast<f32>(r3i.x)) + 1.0;
    r3i.x = bitcast<i32>(t232);
    // 324: max r3.x, r3.x, l(9.99999975e-05)
    let t233 = max(bitcast<f32>(r3i.x), 0.0001);
    r3i.x = bitcast<i32>(t233);
    // 325: mad r3.yzw, r0.xxzw, r3.y, -r0.xxzw
    let t234 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r3i.y = bitcast<i32>(t234.x);
    r3.z = t234.y;
    r3i.w = bitcast<i32>(t234.z);
    // 326: mul r4.x, cb3[19].z, l(3.00000012e-01)
    let t235 = m.ext[19].z * 0.3;
    r4i.x = bitcast<i32>(t235);
    // 327: max r4.x, r4.x, cb3[22].w
    let t236 = max(bitcast<f32>(r4i.x), m.ext[22].w);
    r4i.x = bitcast<i32>(t236);
    // 328: mad r0.xzw, r4.x, r3.yyzw, r0.xxzw
    let t237 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x)) * vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t237.x);
    r0i.z = bitcast<i32>(t237.y);
    r0i.w = bitcast<i32>(t237.z);
    // 329: dp3 r3.y, cb0[6].xyzx, cb0[6].xyzx
    let t238 = dot(vec4<f32>(g.light_dir.xyz, 0.0).xyz, vec4<f32>(g.light_dir.xyz, 0.0).xyz);
    r3i.y = bitcast<i32>(t238);
    // 330: max r3.y, r3.y, l(1.17549435e-38)
    let t239 = max(bitcast<f32>(r3i.y), 1.1754944e-38);
    r3i.y = bitcast<i32>(t239);
    // 331: rsq r3.y, r3.y
    let t240 = inverseSqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t240);
    // 332: mad r4.xyz, cb0[6].xyzx, r3.y, r7.xyzx
    let t241 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r4i.x = bitcast<i32>(t241.x);
    r4i.y = bitcast<i32>(t241.y);
    r4i.z = bitcast<i32>(t241.z);
    // 333: dp3 r3.z, r4.xyzx, r4.xyzx
    r3.z = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    // 334: max r3.z, r3.z, l(1.17549435e-38)
    r3.z = max(r3.z, 1.1754944e-38);
    // 335: rsq r3.z, r3.z
    r3.z = inverseSqrt(r3.z);
    // 336: mul r4.xyz, r3.z, r4.xyzx
    let t242 = r3.zzz * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r4i.x = bitcast<i32>(t242.x);
    r4i.y = bitcast<i32>(t242.y);
    r4i.z = bitcast<i32>(t242.z);
    // 337: dp3 r3.z, r4.xyzx, r1.xyzx
    r3.z = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 338: add r3.z, r3.z, l(-9.49999988e-01)
    r3.z = r3.z + -0.95;
    // 339: mul_sat r3.z, r3.z, l(3.00000000e+00)
    r3.z = saturate(r3.z * 3.0);
    // 340: mul r4.xyz, r3.y, cb0[6].xyzx
    let t243 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(g.light_dir.xyz, 0.0).xyz;
    r4i.x = bitcast<i32>(t243.x);
    r4i.y = bitcast<i32>(t243.y);
    r4i.z = bitcast<i32>(t243.z);
    // 341: mad r5.xyz, cb0[6].xyzx, r3.y, -r7.xyzx
    let t244 = vec4<f32>(g.light_dir.xyz, 0.0).xyz * vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) + (-vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)));
    r5i.x = bitcast<i32>(t244.x);
    r5i.y = bitcast<i32>(t244.y);
    r5i.z = bitcast<i32>(t244.z);
    // 342: mad r8.xyz, r4.xyzx, l(1.00000001e-01, 1.00000001e-01, 1.00000001e-01, 0.00000000e+00), r7.xyzx
    let t245 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(0.1, 0.1, 0.1) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r8i.x = bitcast<i32>(t245.x);
    r8i.y = bitcast<i32>(t245.y);
    r8i.z = bitcast<i32>(t245.z);
    // 343: dp3 r3.y, r8.xyzx, r8.xyzx
    let t246 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)));
    r3i.y = bitcast<i32>(t246);
    // 344: max r3.y, r3.y, l(1.17549435e-38)
    let t247 = max(bitcast<f32>(r3i.y), 1.1754944e-38);
    r3i.y = bitcast<i32>(t247);
    // 345: rsq r3.y, r3.y
    let t248 = inverseSqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t248);
    // 346: mul r8.xyz, r3.y, r8.xyzx
    let t249 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t249.x);
    r8i.y = bitcast<i32>(t249.y);
    r8i.z = bitcast<i32>(t249.z);
    // 347: dp3 r3.y, r8.xyzx, r1.xyzx
    let t250 = dot(vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r3i.y = bitcast<i32>(t250);
    // 348: mad_sat r3.y, r3.y, l(-3.00000012e-01), l(1.50000006e-01)
    let t251 = saturate(bitcast<f32>(r3i.y) * -0.3 + 0.15);
    r3i.y = bitcast<i32>(t251);
    // 349: max r3.y, r3.y, r3.z
    let t252 = max(bitcast<f32>(r3i.y), r3.z);
    r3i.y = bitcast<i32>(t252);
    // 350: mad r8.xyz, cb0[7].xyzx, l(8.00000012e-01, 8.00000012e-01, 8.00000012e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t253 = ac_light_color().xyz * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.2, 0.2, 0.2);
    r8i.x = bitcast<i32>(t253.x);
    r8i.y = bitcast<i32>(t253.y);
    r8i.z = bitcast<i32>(t253.z);
    // 351: mul r3.yzw, r3.y, r8.xxyz
    let t254 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r3i.y = bitcast<i32>(t254.x);
    r3.z = t254.y;
    r3i.w = bitcast<i32>(t254.z);
    // 352: sample_indexable(texture2d) r4.w, r6.xyxx, t3.xzwy, s6
    r4.w = ac_sample(detail_tex, 2u, r6.xy, vec4<f32>(0.0)).y;
    // 353: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 354: mul r3.yzw, r3.yyzw, r4.w
    let t255 = vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) * r4.www;
    r3i.y = bitcast<i32>(t255.x);
    r3.z = t255.y;
    r3i.w = bitcast<i32>(t255.z);
    // 355: add r4.w, -r4.w, l(1.00000000e+00)
    r4.w = (-r4.w) + 1.0;
    // 356: mad_sat r0.xzw, cb3[22].w, r3.yyzw, r0.xxzw
    let t256 = saturate(m.ext[22].www * vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.x = bitcast<i32>(t256.x);
    r0i.z = bitcast<i32>(t256.y);
    r0i.w = bitcast<i32>(t256.z);
    // 357: ge r3.y, r0.z, r0.w
    r3i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.w));
    // 358: and r3.y, r3.y, l(1065353216)
    r3i.y = r3i.y & 1065353216i;
    // 359: mov r8.xy, r0.wzww
    let t257 = r0i.wz;
    r8i.x = t257.x;
    r8i.y = t257.y;
    // 360: add r9.xy, r0.zwzz, -r8.xyxx
    let t258 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + (-vec2<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y)));
    r9i.x = bitcast<i32>(t258.x);
    r9i.y = bitcast<i32>(t258.y);
    // 361: mov r8.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t259 = vec2<i32>(bitcast<i32>(-1.0), bitcast<i32>(0.6666667));
    r8i.z = t259.x;
    r8i.w = t259.y;
    // 362: mov r9.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t260 = vec2<i32>(bitcast<i32>(1.0), bitcast<i32>(-1.0));
    r9i.z = t260.x;
    r9i.w = t260.y;
    // 363: mad r8.xyzw, r3.y, r9.xywz, r8.xywz
    let t261 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.w), bitcast<f32>(r9i.z)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.w), bitcast<f32>(r8i.z));
    r8i.x = bitcast<i32>(t261.x);
    r8i.y = bitcast<i32>(t261.y);
    r8i.z = bitcast<i32>(t261.z);
    r8i.w = bitcast<i32>(t261.w);
    // 364: ge r3.y, r0.x, r8.x
    r3i.y = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= bitcast<f32>(r8i.x));
    // 365: and r3.y, r3.y, l(1065353216)
    r3i.y = r3i.y & 1065353216i;
    // 366: mov r9.z, r8.w
    r9i.z = r8i.w;
    // 367: mov r8.w, r0.x
    r8i.w = r0i.x;
    // 368: mov r9.xyw, r8.wywx
    let t262 = r8i.wyx;
    r9i.x = t262.x;
    r9i.y = t262.y;
    r9i.w = t262.z;
    // 369: add r9.xyzw, -r8.xyzw, r9.xyzw
    let t263 = (-vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w))) + vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t263.x);
    r9i.y = bitcast<i32>(t263.y);
    r9i.z = bitcast<i32>(t263.z);
    r9i.w = bitcast<i32>(t263.w);
    // 370: mad r8.xyzw, r3.y, r9.xyzw, r8.xyzw
    let t264 = vec4<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec4<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) + vec4<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w));
    r8i.x = bitcast<i32>(t264.x);
    r8i.y = bitcast<i32>(t264.y);
    r8i.z = bitcast<i32>(t264.z);
    r8i.w = bitcast<i32>(t264.w);
    // 371: min r3.y, r8.y, r8.w
    let t265 = min(bitcast<f32>(r8i.y), bitcast<f32>(r8i.w));
    r3i.y = bitcast<i32>(t265);
    // 372: add r3.y, -r3.y, r8.x
    let t266 = (-bitcast<f32>(r3i.y)) + bitcast<f32>(r8i.x);
    r3i.y = bitcast<i32>(t266);
    // 373: mad r3.z, r3.y, l(6.00000000e+00), l(1.00000001e-10)
    r3.z = bitcast<f32>(r3i.y) * 6.0 + 1.0e-10;
    // 374: add r3.w, -r8.y, r8.w
    let t267 = (-bitcast<f32>(r8i.y)) + bitcast<f32>(r8i.w);
    r3i.w = bitcast<i32>(t267);
    // 375: div r3.z, r3.w, r3.z
    r3.z = bitcast<f32>(r3i.w) / r3.z;
    // 376: add r3.z, r3.z, r8.z
    r3.z = r3.z + bitcast<f32>(r8i.z);
    // 377: add r8.yzw, |r3.z|, l(0.00000000e+00, 9.90000010e-01, 6.56666696e-01, 3.23333353e-01)
    let t268 = abs(r3.zzz) + vec3<f32>(0.99, 0.6566667, 0.32333335);
    r8i.y = bitcast<i32>(t268.x);
    r8i.z = bitcast<i32>(t268.y);
    r8i.w = bitcast<i32>(t268.z);
    // 378: frc r8.yzw, r8.yyzw
    let t269 = fract(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)));
    r8i.y = bitcast<i32>(t269.x);
    r8i.z = bitcast<i32>(t269.y);
    r8i.w = bitcast<i32>(t269.z);
    // 379: mad r8.yzw, r8.yyzw, l(0.00000000e+00, 6.00000000e+00, 6.00000000e+00, 6.00000000e+00), l(0.00000000e+00, -3.00000000e+00, -3.00000000e+00, -3.00000000e+00)
    let t270 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r8i.y = bitcast<i32>(t270.x);
    r8i.z = bitcast<i32>(t270.y);
    r8i.w = bitcast<i32>(t270.z);
    // 380: add_sat r8.yzw, |r8.yyzw|, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t271 = saturate(abs(vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w))) + vec3<f32>(-1.0, -1.0, -1.0));
    r8i.y = bitcast<i32>(t271.x);
    r8i.z = bitcast<i32>(t271.y);
    r8i.w = bitcast<i32>(t271.z);
    // 381: add r8.yzw, r8.yyzw, l(0.00000000e+00, -1.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t272 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.y = bitcast<i32>(t272.x);
    r8i.z = bitcast<i32>(t272.y);
    r8i.w = bitcast<i32>(t272.z);
    // 382: add r3.z, r8.x, l(1.00000001e-10)
    r3.z = bitcast<f32>(r8i.x) + 1.0e-10;
    // 383: div r3.y, r3.y, r3.z
    let t273 = bitcast<f32>(r3i.y) / r3.z;
    r3i.y = bitcast<i32>(t273);
    // 384: mad r3.z, r3.y, l(5.00000000e-01), l(5.00000000e-01)
    r3.z = bitcast<f32>(r3i.y) * 0.5 + 0.5;
    // 385: add_sat r3.y, r3.y, r3.y
    let t274 = saturate(bitcast<f32>(r3i.y) + bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t274);
    // 386: mul r3.w, r8.x, l(5.00000000e+01)
    let t275 = bitcast<f32>(r8i.x) * 50.0;
    r3i.w = bitcast<i32>(t275);
    // 387: mad r5.w, r8.x, l(-4.00000006e-01), l(1.20000005e+00)
    r5.w = bitcast<f32>(r8i.x) * -0.4 + 1.2;
    // 388: min r3.w, r3.w, l(1.00000000e+00)
    let t276 = min(bitcast<f32>(r3i.w), 1.0);
    r3i.w = bitcast<i32>(t276);
    // 389: mul r3.z, r3.w, r3.z
    r3.z = bitcast<f32>(r3i.w) * r3.z;
    // 390: mul_sat r3.z, r5.w, r3.z
    r3.z = saturate(r5.w * r3.z);
    // 391: mad r8.xyz, r3.z, r8.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t277 = r3.zzz * vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.z), bitcast<f32>(r8i.w)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t277.x);
    r8i.y = bitcast<i32>(t277.y);
    r8i.z = bitcast<i32>(t277.z);
    // 392: mad r8.xyz, r8.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00), l(-4.02771592e-01, -6.53496385e-01, -9.77401912e-01, 0.00000000e+00)
    let t278 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(-0.4027716, -0.6534964, -0.9774019);
    r8i.x = bitcast<i32>(t278.x);
    r8i.y = bitcast<i32>(t278.y);
    r8i.z = bitcast<i32>(t278.z);
    // 393: mad r3.yzw, r3.y, r8.xxyz, l(0.00000000e+00, 4.02771592e-01, 6.53496385e-01, 9.77401912e-01)
    let t279 = vec3<f32>(bitcast<f32>(r3i.y), bitcast<f32>(r3i.y), bitcast<f32>(r3i.y)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(0.4027716, 0.6534964, 0.9774019);
    r3i.y = bitcast<i32>(t279.x);
    r3.z = t279.y;
    r3i.w = bitcast<i32>(t279.z);
    // 394: dp3 r5.w, r0.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r5.w = dot(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(0.299, 0.587, 0.114));
    // 395: add r8.xyz, -r0.xzwx, r5.w
    let t280 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w))) + r5.www;
    r8i.x = bitcast<i32>(t280.x);
    r8i.y = bitcast<i32>(t280.y);
    r8i.z = bitcast<i32>(t280.z);
    // 396: mad r8.xyz, r8.xyzx, l(-5.00000000e-01, -5.00000000e-01, -5.00000000e-01, 0.00000000e+00), r0.xzwx
    let t281 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) * vec3<f32>(-0.5, -0.5, -0.5) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r8i.x = bitcast<i32>(t281.x);
    r8i.y = bitcast<i32>(t281.y);
    r8i.z = bitcast<i32>(t281.z);
    // 397: add r8.xyz, r8.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t282 = vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r8i.x = bitcast<i32>(t282.x);
    r8i.y = bitcast<i32>(t282.y);
    r8i.z = bitcast<i32>(t282.z);
    // 398: add r9.xyz, r7.xyzx, l(0.00000000e+00, 3.60000014e-01, -2.99999993e-02, 0.00000000e+00)
    let t283 = vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)) + vec3<f32>(0.0, 0.36, -0.03);
    r9i.x = bitcast<i32>(t283.x);
    r9i.y = bitcast<i32>(t283.y);
    r9i.z = bitcast<i32>(t283.z);
    // 399: dp3 r5.w, r9.xyzx, r9.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    // 400: rsq r5.w, r5.w
    r5.w = inverseSqrt(r5.w);
    // 401: mul r9.xyz, r5.w, r9.xyzx
    let t284 = r5.www * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r9i.x = bitcast<i32>(t284.x);
    r9i.y = bitcast<i32>(t284.y);
    r9i.z = bitcast<i32>(t284.z);
    // 402: dp3 r5.w, r9.xyzx, r1.xyzx
    r5.w = dot(vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 403: add r5.w, r5.w, l(1.00000000e+00)
    r5.w = r5.w + 1.0;
    // 404: mad_sat r9.y, r5.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t285 = saturate(r5.w * -0.5 + 1.0);
    r9i.y = bitcast<i32>(t285);
    // 405: mul r5.w, r9.y, l(5.00000000e-01)
    r5.w = bitcast<f32>(r9i.y) * 0.5;
    // 406: mad r8.xyz, r5.w, r8.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t286 = r5.www * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r8i.x = bitcast<i32>(t286.x);
    r8i.y = bitcast<i32>(t286.y);
    r8i.z = bitcast<i32>(t286.z);
    // 407: mul r0.xzw, r0.xxzw, r8.xxyz
    let t287 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r8i.x), bitcast<f32>(r8i.y), bitcast<f32>(r8i.z));
    r0i.x = bitcast<i32>(t287.x);
    r0i.z = bitcast<i32>(t287.y);
    r0i.w = bitcast<i32>(t287.z);
    // 408: mad r0.xzw, r0.xxzw, l(9.80000019e-01, 0.00000000e+00, 9.80000019e-01, 9.80000019e-01), l(9.99999978e-03, 0.00000000e+00, 9.99999978e-03, 9.99999978e-03)
    let t288 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(0.98, 0.98, 0.98) + vec3<f32>(0.01, 0.01, 0.01);
    r0i.x = bitcast<i32>(t288.x);
    r0i.z = bitcast<i32>(t288.y);
    r0i.w = bitcast<i32>(t288.z);
    // 409: add r5.w, r0.z, r0.x
    r5.w = bitcast<f32>(r0i.z) + bitcast<f32>(r0i.x);
    // 410: add r5.w, r0.w, r5.w
    r5.w = bitcast<f32>(r0i.w) + r5.w;
    // 411: mad r8.xyz, r5.w, l(3.33333343e-01, -6.66666701e-02, 3.00000012e-01, 0.00000000e+00), l(-1.00000000e+00, 2.00000003e-01, 1.00000001e-01, 0.00000000e+00)
    let t289 = r5.www * vec3<f32>(0.33333334, -0.06666667, 0.3) + vec3<f32>(-1.0, 0.2, 0.1);
    r8i.x = bitcast<i32>(t289.x);
    r8i.y = bitcast<i32>(t289.y);
    r8i.z = bitcast<i32>(t289.z);
    // 412: sample_c_lz_indexable(texture2d) r5.w, v3.xyxx, t14.x, s0, v3.z
    r5.w = ac_shadow;
    // 413: add r6.z, -cb2[27].x, l(1.00000000e+00)
    let t290 = (-vec4<f32>(1.0, 0.0, 0.0, 0.0).x) + 1.0;
    r6i.z = bitcast<i32>(t290);
    // 414: mad r5.w, r5.w, cb2[27].x, r6.z
    r5.w = r5.w * vec4<f32>(1.0, 0.0, 0.0, 0.0).x + bitcast<f32>(r6i.z);
    // 415: ge r6.z, l(0.00000000e+00), v3.z
    r6i.z = select(i32(0i), i32(-1i), 0.0 >= v3.z);
    // 416: ge r6.w, v3.z, l(1.00000000e+00)
    r6i.w = select(i32(0i), i32(-1i), v3.z >= 1.0);
    // 417: or r6.z, r6.w, r6.z
    r6i.z = r6i.w | r6i.z;
    // 418: movc r5.w, r6.z, l(1.00000000e+00), r5.w
    r5.w = select(r5.w, 1.0, (r6i.z != i32(0i)));
    // 419: mul r5.w, r5.w, cb1[11].z
    r5.w = r5.w * vec4<f32>(0.0, g.lamp_info.x, 1.0, 0.0).z;
    // 420: dp3 r6.z, cb0[7].xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t291 = dot(ac_light_color().xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r6i.z = bitcast<i32>(t291);
    // 421: mul_sat r6.z, r6.z, l(1.00000000e+01)
    let t292 = saturate(bitcast<f32>(r6i.z) * 10.0);
    r6i.z = bitcast<i32>(t292);
    // 422: mad r6.w, r6.z, l(-2.00000000e+00), l(3.00000000e+00)
    let t293 = bitcast<f32>(r6i.z) * -2.0 + 3.0;
    r6i.w = bitcast<i32>(t293);
    // 423: mul r6.z, r6.z, r6.z
    let t294 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t294);
    // 424: mul r6.z, r6.z, r6.w
    let t295 = bitcast<f32>(r6i.z) * bitcast<f32>(r6i.w);
    r6i.z = bitcast<i32>(t295);
    // 425: min r6.z, r6.z, l(1.00000000e+00)
    let t296 = min(bitcast<f32>(r6i.z), 1.0);
    r6i.z = bitcast<i32>(t296);
    // 426: mad r5.xyz, r6.z, r5.xyzx, r7.xyzx
    let t297 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r5i.x = bitcast<i32>(t297.x);
    r5i.y = bitcast<i32>(t297.y);
    r5i.z = bitcast<i32>(t297.z);
    // 427: dp3 r5.x, r5.xyzx, r1.xyzx
    let t298 = dot(vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y), bitcast<f32>(r5i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r5i.x = bitcast<i32>(t298);
    // 428: mov_sat r5.y, r5.x
    let t299 = saturate(bitcast<f32>(r5i.x));
    r5i.y = bitcast<i32>(t299);
    // 429: mov_sat r5.z, r4.w
    let t300 = saturate(r4.w);
    r5i.z = bitcast<i32>(t300);
    // 430: add r6.z, -r5.z, l(1.00000000e+00)
    let t301 = (-bitcast<f32>(r5i.z)) + 1.0;
    r6i.z = bitcast<i32>(t301);
    // 431: mul r5.y, r5.y, r6.z
    let t302 = bitcast<f32>(r5i.y) * bitcast<f32>(r6i.z);
    r5i.y = bitcast<i32>(t302);
    // 432: mul r5.y, r5.y, l(9.52381015e-01)
    let t303 = bitcast<f32>(r5i.y) * 0.952381;
    r5i.y = bitcast<i32>(t303);
    // 433: sample_indexable(texture2d) r5.y, r5.y, t11.xyzw, s12
    let t304 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y)), 0.0).y;
    r5i.y = bitcast<i32>(t304);
    // 434: add r6.z, -r5.y, l(1.00000000e+00)
    let t305 = (-bitcast<f32>(r5i.y)) + 1.0;
    r6i.z = bitcast<i32>(t305);
    // 435: mul_sat r5.w, r5.w, r6.z
    r5.w = saturate(r5.w * bitcast<f32>(r6i.z));
    // 436: mad r6.z, r5.w, l(6.99999988e-01), l(3.00000012e-01)
    let t306 = r5.w * 0.7 + 0.3;
    r6i.z = bitcast<i32>(t306);
    // 437: add r9.zw, r5.w, l(0.00000000e+00, 0.00000000e+00, -6.99999988e-01, -3.00000012e-01)
    let t307 = r5.ww + vec2<f32>(-0.7, -0.3);
    r9i.z = bitcast<i32>(t307.x);
    r9i.w = bitcast<i32>(t307.y);
    // 438: mul_sat r9.zw, r9.zzzw, l(0.00000000e+00, 0.00000000e+00, -2.50000024e+00, 2.50000024e+00)
    let t308 = saturate(vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(-2.5000002, 2.5000002));
    r9i.z = bitcast<i32>(t308.x);
    r9i.w = bitcast<i32>(t308.y);
    // 439: max r5.w, cb0[7].y, cb0[7].x
    r5.w = max(ac_light_color().y, ac_light_color().x);
    // 440: max r5.w, r5.w, cb0[7].z
    r5.w = max(r5.w, ac_light_color().z);
    // 441: add r5.w, r5.w, l(1.00000001e-07)
    r5.w = r5.w + 1.0e-7;
    // 442: div r10.xyz, cb0[7].xyzx, r5.w
    let t309 = ac_light_color().xyz / r5.www;
    r10i.x = bitcast<i32>(t309.x);
    r10i.y = bitcast<i32>(t309.y);
    r10i.z = bitcast<i32>(t309.z);
    // 443: max r5.w, r5.w, l(0.00000000e+00)
    r5.w = max(r5.w, 0.0);
    // 444: max r11.xyz, r10.xyzx, l(9.99999978e-03, 9.99999978e-03, 9.99999978e-03, 0.00000000e+00)
    let t310 = max(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.01, 0.01, 0.01));
    r11.x = t310.x;
    r11.y = t310.y;
    r11.z = t310.z;
    // 445: min r11.xyz, r11.xyzx, l(9.99000000e+02, 9.99000000e+02, 9.99000000e+02, 0.00000000e+00)
    let t311 = min(r11.xyz, vec3<f32>(999.0, 999.0, 999.0));
    r11.x = t311.x;
    r11.y = t311.y;
    r11.z = t311.z;
    // 446: ge r6.w, r11.y, r11.z
    r6i.w = select(i32(0i), i32(-1i), r11.y >= r11.z);
    // 447: and r6.w, r6.w, l(1065353216)
    r6i.w = r6i.w & 1065353216i;
    // 448: add r12.xy, -r11.zyzz, r11.yzyy
    let t312 = (-r11.zy) + r11.yz;
    r12.x = t312.x;
    r12.y = t312.y;
    // 449: mad r12.xy, r6.w, r12.xyxx, r11.zyzz
    let t313 = vec2<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r12.xy + r11.zy;
    r12.x = t313.x;
    r12.y = t313.y;
    // 450: ge r6.w, r11.x, r12.x
    r6i.w = select(i32(0i), i32(-1i), r11.x >= r12.x);
    // 451: and r6.w, r6.w, l(1065353216)
    r6i.w = r6i.w & 1065353216i;
    // 452: mov r12.z, r11.x
    r12.z = r11.x;
    // 453: add r13.xyz, -r12.xyzx, r12.zyxz
    let t314 = (-r12.xyz) + r12.zyx;
    r13.x = t314.x;
    r13.y = t314.y;
    r13.z = t314.z;
    // 454: mad r12.xyz, r6.w, r13.xyzx, r12.xyzx
    let t315 = vec3<f32>(bitcast<f32>(r6i.w), bitcast<f32>(r6i.w), bitcast<f32>(r6i.w)) * r13.xyz + r12.xyz;
    r12.x = t315.x;
    r12.y = t315.y;
    r12.z = t315.z;
    // 455: min r6.w, r12.y, r12.z
    let t316 = min(r12.y, r12.z);
    r6i.w = bitcast<i32>(t316);
    // 456: add r6.w, -r6.w, r12.x
    let t317 = (-bitcast<f32>(r6i.w)) + r12.x;
    r6i.w = bitcast<i32>(t317);
    // 457: add r7.w, r12.x, l(1.00000001e-10)
    r7.w = r12.x + 1.0e-10;
    // 458: div r6.w, r6.w, r7.w
    let t318 = bitcast<f32>(r6i.w) / r7.w;
    r6i.w = bitcast<i32>(t318);
    // 459: mad r7.w, r6.w, l(2.50000000e-01), l(1.00000000e+00)
    r7.w = bitcast<f32>(r6i.w) * 0.25 + 1.0;
    // 460: mov_sat r6.w, r6.w
    let t319 = saturate(bitcast<f32>(r6i.w));
    r6i.w = bitcast<i32>(t319);
    // 461: dp3 r8.w, r11.xyzx, l(2.12672904e-01, 7.15152204e-01, 7.21750036e-02, 0.00000000e+00)
    let t320 = dot(r11.xyz, vec3<f32>(0.2126729, 0.7151522, 0.072175));
    r8i.w = bitcast<i32>(t320);
    // 462: mad r8.w, r8.w, l(-3.00000012e-01), l(3.00000012e-01)
    let t321 = bitcast<f32>(r8i.w) * -0.3 + 0.3;
    r8i.w = bitcast<i32>(t321);
    // 463: max r8.w, r5.w, r8.w
    let t322 = max(r5.w, bitcast<f32>(r8i.w));
    r8i.w = bitcast<i32>(t322);
    // 464: mul r11.xyz, r8.w, r11.xyzx
    let t323 = vec3<f32>(bitcast<f32>(r8i.w), bitcast<f32>(r8i.w), bitcast<f32>(r8i.w)) * r11.xyz;
    r11.x = t323.x;
    r11.y = t323.y;
    r11.z = t323.z;
    // 465: mul r11.xyz, r7.w, r11.xyzx
    let t324 = r7.www * r11.xyz;
    r11.x = t324.x;
    r11.y = t324.y;
    r11.z = t324.z;
    // 466: log r12.xyz, r11.xyzx
    let t325 = log2(r11.xyz);
    r12.x = t325.x;
    r12.y = t325.y;
    r12.z = t325.z;
    // 467: mov_sat r11.xyz, r11.xyzx
    let t326 = saturate(r11.xyz);
    r11.x = t326.x;
    r11.y = t326.y;
    r11.z = t326.z;
    // 468: mul r13.xyz, r12.xyzx, l(3.01030010e-01, 3.01030010e-01, 3.01030010e-01, 0.00000000e+00)
    let t327 = r12.xyz * vec3<f32>(0.30103, 0.30103, 0.30103);
    r13.x = t327.x;
    r13.y = t327.y;
    r13.z = t327.z;
    // 469: max r12.xyz, r12.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t328 = max(r12.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r12.x = t328.x;
    r12.y = t328.y;
    r12.z = t328.z;
    // 470: min r12.xyz, r12.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t329 = min(r12.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r12.x = t329.x;
    r12.y = t329.y;
    r12.z = t329.z;
    // 471: add r12.xyz, r11.xyzx, r12.xyzx
    let t330 = r11.xyz + r12.xyz;
    r12.x = t330.x;
    r12.y = t330.y;
    r12.z = t330.z;
    // 472: max r13.xyz, r13.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t331 = max(r13.xyz, vec3<f32>(0.0, 0.0, 0.0));
    r13.x = t331.x;
    r13.y = t331.y;
    r13.z = t331.z;
    // 473: min r13.xyz, r13.xyzx, l(9.90000000e+01, 9.90000000e+01, 9.90000000e+01, 0.00000000e+00)
    let t332 = min(r13.xyz, vec3<f32>(99.0, 99.0, 99.0));
    r13.x = t332.x;
    r13.y = t332.y;
    r13.z = t332.z;
    // 474: add r11.xyz, r11.xyzx, r13.xyzx
    let t333 = r11.xyz + r13.xyz;
    r11.x = t333.x;
    r11.y = t333.y;
    r11.z = t333.z;
    // 475: dp3 r7.w, r11.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    r7.w = dot(r11.xyz, vec3<f32>(0.299, 0.587, 0.114));
    // 476: mad r7.w, r7.w, l(8.00000012e-01), l(2.00000003e-01)
    r7.w = r7.w * 0.8 + 0.2;
    // 477: mul r6.z, r6.z, r7.w
    let t334 = bitcast<f32>(r6i.z) * r7.w;
    r6i.z = bitcast<i32>(t334);
    // 478: min r13.xy, r6.z, l(1.00000000e+00, 1.00000000e+01, 0.00000000e+00, 0.00000000e+00)
    let t335 = min(vec2<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)), vec2<f32>(1.0, 10.0));
    r13.x = t335.x;
    r13.y = t335.y;
    // 479: add r6.z, r13.y, l(-1.00000000e+00)
    let t336 = r13.y + -1.0;
    r6i.z = bitcast<i32>(t336);
    // 480: mul r6.z, r6.z, l(1.11111112e-01)
    let t337 = bitcast<f32>(r6i.z) * 0.11111111;
    r6i.z = bitcast<i32>(t337);
    // 481: max r6.z, r6.z, l(0.00000000e+00)
    let t338 = max(bitcast<f32>(r6i.z), 0.0);
    r6i.z = bitcast<i32>(t338);
    // 482: mad r14.xyzw, r13.x, l(1.06480300e-01, 1.07967317e-01, 2.05140829e-01, 5.00000000e-01), l(1.70037299e-01, 1.82409495e-01, 3.17380786e-01, 5.00000000e-01)
    r14 = r13.xxxx * vec4<f32>(0.1064803, 0.10796732, 0.20514083, 0.5) + vec4<f32>(0.1700373, 0.1824095, 0.3173808, 0.5);
    // 483: add r13.yzw, -r14.xxyz, l(0.00000000e+00, 1.43553495e-01, 1.47746399e-01, 2.64319092e-01)
    let t339 = (-r14.xyz) + vec3<f32>(0.1435535, 0.1477464, 0.2643191);
    r13.y = t339.x;
    r13.z = t339.y;
    r13.w = t339.z;
    // 484: mad r13.yzw, r6.z, r13.yyzw, r14.xxyz
    let t340 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r13.yzw + r14.xyz;
    r13.y = t340.x;
    r13.z = t340.y;
    r13.w = t340.z;
    // 485: add r13.yzw, r8.y, r13.yyzw
    let t341 = vec3<f32>(bitcast<f32>(r8i.y), bitcast<f32>(r8i.y), bitcast<f32>(r8i.y)) + r13.yzw;
    r13.y = t341.x;
    r13.z = t341.y;
    r13.w = t341.z;
    // 486: max r13.yzw, r13.yyzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t342 = max(r13.yzw, vec3<f32>(0.0, 0.0, 0.0));
    r13.y = t342.x;
    r13.z = t342.y;
    r13.w = t342.z;
    // 487: add r3.yzw, r3.yyzw, -r13.yyzw
    let t343 = vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) + (-r13.yzw);
    r3i.y = bitcast<i32>(t343.x);
    r3.z = t343.y;
    r3i.w = bitcast<i32>(t343.z);
    // 488: add r6.z, r5.x, r14.w
    let t344 = bitcast<f32>(r5i.x) + r14.w;
    r6i.z = bitcast<i32>(t344);
    // 489: add r8.yw, r5.x, l(0.00000000e+00, 5.00000000e-01, 0.00000000e+00, 1.00000000e+00)
    let t345 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + vec2<f32>(0.5, 1.0);
    r8i.y = bitcast<i32>(t345.x);
    r8i.w = bitcast<i32>(t345.y);
    // 490: add r5.x, r14.w, r14.w
    let t346 = r14.w + r14.w;
    r5i.x = bitcast<i32>(t346);
    // 491: mad r14.xy, r13.x, l(2.00000003e-01, -8.99999976e-01, 0.00000000e+00, 0.00000000e+00), l(4.00000006e-01, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t347 = r13.xx * vec2<f32>(0.2, -0.9) + vec2<f32>(0.4, 1.0);
    r14.x = t347.x;
    r14.y = t347.y;
    // 492: add r7.w, -r14.x, l(1.00000000e+00)
    r7.w = (-r14.x) + 1.0;
    // 493: mul r6.z, r6.z, r7.w
    let t348 = bitcast<f32>(r6i.z) * r7.w;
    r6i.z = bitcast<i32>(t348);
    // 494: div r5.x, r6.z, r5.x
    let t349 = bitcast<f32>(r6i.z) / bitcast<f32>(r5i.x);
    r5i.x = bitcast<i32>(t349);
    // 495: add_sat r5.x, r5.x, r14.x
    let t350 = saturate(bitcast<f32>(r5i.x) + r14.x);
    r5i.x = bitcast<i32>(t350);
    // 496: min r5.x, r13.x, r5.x
    let t351 = min(r13.x, bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t351);
    // 497: mad r3.yzw, r5.x, r3.yyzw, r13.yyzw
    let t352 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) + r13.yzw;
    r3i.y = bitcast<i32>(t352.x);
    r3.z = t352.y;
    r3i.w = bitcast<i32>(t352.z);
    // 498: dp3 r5.x, r3.yzwy, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t353 = dot(vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)), vec3<f32>(0.299, 0.587, 0.114));
    r5i.x = bitcast<i32>(t353);
    // 499: add r14.xzw, -r3.yyzw, r5.x
    let t354 = (-vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w))) + vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x));
    r14.x = t354.x;
    r14.z = t354.y;
    r14.w = t354.z;
    // 500: dp2 r5.x, l(-1.00000001e-01, -3.00000012e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    let t355 = dot(vec2<f32>(-0.1, -0.3), vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.z)));
    r5i.x = bitcast<i32>(t355);
    // 501: mul_sat r15.xy, cb3[15].xyxx, l(8.99999976e-01, 1.00001001e+00, 0.00000000e+00, 0.00000000e+00)
    let t356 = saturate(m.ext[15].xy * vec2<f32>(0.9, 1.00001));
    r15.x = t356.x;
    r15.y = t356.y;
    // 502: mul r15.zw, r15.x, l(0.00000000e+00, 0.00000000e+00, -6.00000024e-01, 8.00000012e-01)
    let t357 = r15.xx * vec2<f32>(-0.6, 0.8);
    r15.z = t357.x;
    r15.w = t357.y;
    // 503: mad r6.z, r4.w, l(-5.00000000e-01), r15.z
    let t358 = r4.w * -0.5 + r15.z;
    r6i.z = bitcast<i32>(t358);
    // 504: add r5.x, r5.x, r6.z
    let t359 = bitcast<f32>(r5i.x) + bitcast<f32>(r6i.z);
    r5i.x = bitcast<i32>(t359);
    // 505: add r5.x, r5.x, l(3.00000012e-01)
    let t360 = bitcast<f32>(r5i.x) + 0.3;
    r5i.x = bitcast<i32>(t360);
    // 506: mad r3.yzw, r5.x, r14.xxzw, r3.yyzw
    let t361 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * r14.xzw + vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w));
    r3i.y = bitcast<i32>(t361.x);
    r3.z = t361.y;
    r3i.w = bitcast<i32>(t361.z);
    // 507: mad r3.yzw, r3.yyzw, l(0.00000000e+00, 8.00000012e-01, 8.00000012e-01, 8.00000012e-01), l(0.00000000e+00, 1.99999988e-01, 1.99999988e-01, 1.99999988e-01)
    let t362 = vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) * vec3<f32>(0.8, 0.8, 0.8) + vec3<f32>(0.19999999, 0.19999999, 0.19999999);
    r3i.y = bitcast<i32>(t362.x);
    r3.z = t362.y;
    r3i.w = bitcast<i32>(t362.z);
    // 508: mul r5.x, r1.y, r1.y
    let t363 = r1.y * r1.y;
    r5i.x = bitcast<i32>(t363);
    // 509: mad r5.x, r1.x, r1.x, -r5.x
    let t364 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.x) + (-bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t364);
    // 510: mul r16.xyzw, r1.yzzx, r1.xyzz
    r16 = vec4<f32>(r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.z), bitcast<f32>(r1i.x)) * vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.z));
    // 511: dp4 r17.x, cb1[28].xyzw, r16.xyzw
    r17.x = dot(ac_sh(3).xyzw, r16.xyzw);
    // 512: dp4 r17.y, cb1[29].xyzw, r16.xyzw
    r17.y = dot(ac_sh(4).xyzw, r16.xyzw);
    // 513: dp4 r17.z, cb1[30].xyzw, r16.xyzw
    r17.z = dot(ac_sh(5).xyzw, r16.xyzw);
    // 514: mad r14.xzw, cb1[31].xxyz, r5.x, r17.xxyz
    let t365 = ac_sh(6).xyz * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + r17.xyz;
    r14.x = t365.x;
    r14.z = t365.y;
    r14.w = t365.z;
    // 515: mov r1.w, l(1.00000000e+00)
    r1i.w = bitcast<i32>(1.0);
    // 516: dp4 r16.x, cb1[25].xyzw, r1.xyzw
    r16.x = dot(ac_sh(0).xyzw, vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    // 517: dp4 r16.y, cb1[26].xyzw, r1.xyzw
    r16.y = dot(ac_sh(1).xyzw, vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    // 518: dp4 r16.z, cb1[27].xyzw, r1.xyzw
    r16.z = dot(ac_sh(2).xyzw, vec4<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z), bitcast<f32>(r1i.w)));
    // 519: mad r1.xyz, v9.xyzx, l(2.50000000e-01, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00), r1.xyzx
    let t366 = v9.xyz * vec3<f32>(0.25, 0.25, 0.25) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t366.x);
    r1.y = t366.y;
    r1i.z = bitcast<i32>(t366.z);
    // 520: add r14.xzw, r14.xxzw, r16.xxyz
    let t367 = r14.xzw + r16.xyz;
    r14.x = t367.x;
    r14.z = t367.y;
    r14.w = t367.z;
    // 521: max r14.xzw, r14.xxzw, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t368 = max(r14.xzw, vec3<f32>(0.0, 0.0, 0.0));
    r14.x = t368.x;
    r14.z = t368.y;
    r14.w = t368.z;
    // 522: dp3 r1.w, r14.xzwx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t369 = dot(r14.xzw, vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t369);
    // 523: add r16.xyz, -r14.xzwx, r1.w
    let t370 = (-r14.xzw) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r16.x = t370.x;
    r16.y = t370.y;
    r16.z = t370.z;
    // 524: mad_sat r14.xzw, r16.xxyz, l(-2.50000000e-01, 0.00000000e+00, -2.50000000e-01, -2.50000000e-01), r14.xxzw
    let t371 = saturate(r16.xyz * vec3<f32>(-0.25, -0.25, -0.25) + r14.xzw);
    r14.x = t371.x;
    r14.z = t371.y;
    r14.w = t371.z;
    // 525: add r1.w, -r4.w, l(1.00000000e+00)
    let t372 = (-r4.w) + 1.0;
    r1i.w = bitcast<i32>(t372);
    // 526: max r5.x, r1.w, l(7.50000000e-01)
    let t373 = max(bitcast<f32>(r1i.w), 0.75);
    r5i.x = bitcast<i32>(t373);
    // 527: mov_sat r1.w, r1.w
    let t374 = saturate(bitcast<f32>(r1i.w));
    r1i.w = bitcast<i32>(t374);
    // 528: min r5.x, r5.x, l(1.00000000e+00)
    let t375 = min(bitcast<f32>(r5i.x), 1.0);
    r5i.x = bitcast<i32>(t375);
    // 529: mad r14.xzw, r14.xxzw, r5.x, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, -1.00000000e+00)
    let t376 = r14.xzw * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + vec3<f32>(-1.0, -1.0, -1.0);
    r14.x = t376.x;
    r14.z = t376.y;
    r14.w = t376.z;
    // 530: max r5.x, r12.y, r12.x
    let t377 = max(r12.y, r12.x);
    r5i.x = bitcast<i32>(t377);
    // 531: max r5.x, r12.z, r5.x
    let t378 = max(r12.z, bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t378);
    // 532: min r5.x, r5.x, l(2.09999990e+00)
    let t379 = min(bitcast<f32>(r5i.x), 2.1);
    r5i.x = bitcast<i32>(t379);
    // 533: add r5.x, r5.x, l(-1.00000000e+00)
    let t380 = bitcast<f32>(r5i.x) + -1.0;
    r5i.x = bitcast<i32>(t380);
    // 534: mad r5.x, r5.x, l(4.54545438e-01), l(5.00000000e-01)
    let t381 = bitcast<f32>(r5i.x) * 0.45454544 + 0.5;
    r5i.x = bitcast<i32>(t381);
    // 535: max r5.x, r5.x, l(5.00000000e-01)
    let t382 = max(bitcast<f32>(r5i.x), 0.5);
    r5i.x = bitcast<i32>(t382);
    // 536: mad r12.xyz, r5.x, r14.xzwx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t383 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * r14.xzw + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t383.x;
    r12.y = t383.y;
    r12.z = t383.z;
    // 537: mad r14.xzw, r4.w, l(-1.00000001e-01, 0.00000000e+00, -1.00000024e-01, -9.99999940e-02), l(1.00000001e-01, 0.00000000e+00, 1.00000000e+00, 5.00000000e-01)
    let t384 = r4.www * vec3<f32>(-0.1, -0.100000024, -0.099999994) + vec3<f32>(0.1, 1.0, 0.5);
    r14.x = t384.x;
    r14.z = t384.y;
    r14.w = t384.z;
    // 538: mad r4.w, r4.w, l(-2.50000000e-01), l(-2.50000000e-01)
    r4.w = r4.w * -0.25 + -0.25;
    // 539: add r5.x, -r14.x, r14.z
    let t385 = (-r14.x) + r14.z;
    r5i.x = bitcast<i32>(t385);
    // 540: mad r16.xyz, r12.xyzx, r5.x, r14.x
    let t386 = r12.xyz * vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) + r14.xxx;
    r16.x = t386.x;
    r16.y = t386.y;
    r16.z = t386.z;
    // 541: add r17.xyz, -r3.yzwy, r16.xyzx
    let t387 = (-vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w))) + r16.xyz;
    r17.x = t387.x;
    r17.y = t387.y;
    r17.z = t387.z;
    // 542: mov_sat r16.xyz, r16.xyzx
    let t388 = saturate(r16.xyz);
    r16.x = t388.x;
    r16.y = t388.y;
    r16.z = t388.z;
    // 543: mul r18.xyz, r5.w, r10.xyzx
    let t389 = r5.www * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z));
    r18.x = t389.x;
    r18.y = t389.y;
    r18.z = t389.z;
    // 544: max r5.x, r18.y, r18.x
    let t390 = max(r18.y, r18.x);
    r5i.x = bitcast<i32>(t390);
    // 545: max r5.x, r18.z, r5.x
    let t391 = max(r18.z, bitcast<f32>(r5i.x));
    r5i.x = bitcast<i32>(t391);
    // 546: mul r5.x, r5.x, r5.w
    let t392 = bitcast<f32>(r5i.x) * r5.w;
    r5i.x = bitcast<i32>(t392);
    // 547: max r5.x, r5.x, l(0.00000000e+00)
    let t393 = max(bitcast<f32>(r5i.x), 0.0);
    r5i.x = bitcast<i32>(t393);
    // 548: min r5.x, r5.x, l(2.00000000e+00)
    let t394 = min(bitcast<f32>(r5i.x), 2.0);
    r5i.x = bitcast<i32>(t394);
    // 549: add r5.x, r5.x, l(-1.00000000e+00)
    let t395 = bitcast<f32>(r5i.x) + -1.0;
    r5i.x = bitcast<i32>(t395);
    // 550: mad r5.x, r5.x, l(2.50000000e-01), l(5.00000000e-01)
    let t396 = bitcast<f32>(r5i.x) * 0.25 + 0.5;
    r5i.x = bitcast<i32>(t396);
    // 551: mad r3.yzw, r5.x, r17.xxyz, r3.yyzw
    let t397 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * r17.xyz + vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w));
    r3i.y = bitcast<i32>(t397.x);
    r3.z = t397.y;
    r3i.w = bitcast<i32>(t397.z);
    // 552: mul r5.x, r3.x, r3.x
    let t398 = bitcast<f32>(r3i.x) * bitcast<f32>(r3i.x);
    r5i.x = bitcast<i32>(t398);
    // 553: mul r3.x, r3.x, r5.x
    let t399 = bitcast<f32>(r3i.x) * bitcast<f32>(r5i.x);
    r3i.x = bitcast<i32>(t399);
    // 554: mul r3.x, r3.x, l(2.50000000e-01)
    let t400 = bitcast<f32>(r3i.x) * 0.25;
    r3i.x = bitcast<i32>(t400);
    // 555: min r9.x, r3.x, l(1.00000000e+00)
    let t401 = min(bitcast<f32>(r3i.x), 1.0);
    r9i.x = bitcast<i32>(t401);
    // 556: movc r3.x, v12.x, l(1.00000000e+00), l(2.50000000e-01)
    r3i.x = select(bitcast<i32>(0.25), bitcast<i32>(1.0), (select(0i, -1i, front) != i32(0i)));
    // 557: mul r9.xy, r3.x, r9.xyxx
    let t402 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r9i.x = bitcast<i32>(t402.x);
    r9i.y = bitcast<i32>(t402.y);
    // 558: mad r3.x, r15.x, l(6.70000017e-01), l(3.30000013e-01)
    let t403 = r15.x * 0.67 + 0.33;
    r3i.x = bitcast<i32>(t403);
    // 559: mul r14.xz, r9.xxyx, r3.x
    let t404 = vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) * vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x));
    r14.x = t404.x;
    r14.z = t404.y;
    // 560: mad r9.xy, -r3.x, r9.xyxx, l(1.00000000e+00, 1.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t405 = (-vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x))) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y)) + vec2<f32>(1.0, 1.0);
    r9i.x = bitcast<i32>(t405.x);
    r9i.y = bitcast<i32>(t405.y);
    // 561: mad r17.xyz, r3.yzwy, r14.z, r9.y
    let t406 = vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) * r14.zzz + vec3<f32>(bitcast<f32>(r9i.y), bitcast<f32>(r9i.y), bitcast<f32>(r9i.y));
    r17.x = t406.x;
    r17.y = t406.y;
    r17.z = t406.z;
    // 562: mad r18.xyz, r13.yzwy, r14.x, r9.x
    let t407 = r13.yzw * r14.xxx + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.x), bitcast<f32>(r9i.x));
    r18.x = t407.x;
    r18.y = t407.y;
    r18.z = t407.z;
    // 563: mul r17.xyz, r17.xyzx, r18.xyzx
    let t408 = r17.xyz * r18.xyz;
    r17.x = t408.x;
    r17.y = t408.y;
    r17.z = t408.z;
    // 564: add r3.x, -r14.w, l(1.00000000e+00)
    let t409 = (-r14.w) + 1.0;
    r3i.x = bitcast<i32>(t409);
    // 565: mad r12.xyz, r12.xyzx, r3.x, r14.w
    let t410 = r12.xyz * vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) + r14.www;
    r12.x = t410.x;
    r12.y = t410.y;
    r12.z = t410.z;
    // 566: dp3 r3.x, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t411 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r3i.x = bitcast<i32>(t411);
    // 567: add r14.xzw, -r12.xxyz, r3.x
    let t412 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x), bitcast<f32>(r3i.x));
    r14.x = t412.x;
    r14.z = t412.y;
    r14.w = t412.z;
    // 568: mad_sat r12.xyz, r4.w, r14.xzwx, r12.xyzx
    let t413 = saturate(r4.www * r14.xzw + r12.xyz);
    r12.x = t413.x;
    r12.y = t413.y;
    r12.z = t413.z;
    // 569: max r3.x, r5.y, l(0.00000000e+00)
    let t414 = max(bitcast<f32>(r5i.y), 0.0);
    r3i.x = bitcast<i32>(t414);
    // 570: max r3.x, r5.z, r3.x
    let t415 = max(bitcast<f32>(r5i.z), bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t415);
    // 571: max r3.x, r5.z, r3.x
    let t416 = max(bitcast<f32>(r5i.z), bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t416);
    // 572: mad r4.w, r5.z, l(-6.99999988e-01), l(1.00000000e+00)
    r4.w = bitcast<f32>(r5i.z) * -0.7 + 1.0;
    // 573: mad r5.xz, r9.zzwz, l(-2.00000000e+00, 0.00000000e+00, -2.00000000e+00, 0.00000000e+00), l(3.00000000e+00, 0.00000000e+00, 3.00000000e+00, 0.00000000e+00)
    let t417 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(-2.0, -2.0) + vec2<f32>(3.0, 3.0);
    r5i.x = bitcast<i32>(t417.x);
    r5i.z = bitcast<i32>(t417.y);
    // 574: mul r9.xy, r9.zwzz, r9.zwzz
    let t418 = vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w)) * vec2<f32>(bitcast<f32>(r9i.z), bitcast<f32>(r9i.w));
    r9i.x = bitcast<i32>(t418.x);
    r9i.y = bitcast<i32>(t418.y);
    // 575: mul r5.xz, r5.xxzx, r9.xxyx
    let t419 = vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z)) * vec2<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y));
    r5i.x = bitcast<i32>(t419.x);
    r5i.z = bitcast<i32>(t419.y);
    // 576: min r5.xz, r5.xxzx, l(1.00000000e+00, 0.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t420 = min(vec2<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.z)), vec2<f32>(1.0, 1.0));
    r5i.x = bitcast<i32>(t420.x);
    r5i.z = bitcast<i32>(t420.y);
    // 577: add r6.z, r3.x, r5.x
    let t421 = bitcast<f32>(r3i.x) + bitcast<f32>(r5i.x);
    r6i.z = bitcast<i32>(t421);
    // 578: min r3.x, r3.x, l(1.00000000e+00)
    let t422 = min(bitcast<f32>(r3i.x), 1.0);
    r3i.x = bitcast<i32>(t422);
    // 579: min r6.z, r6.z, l(1.00000000e+00)
    let t423 = min(bitcast<f32>(r6i.z), 1.0);
    r6i.z = bitcast<i32>(t423);
    // 580: mul r7.w, r13.x, r6.z
    r7.w = r13.x * bitcast<f32>(r6i.z);
    // 581: mad r6.z, r15.w, -r6.z, l(1.00000000e+00)
    let t424 = r15.w * (-bitcast<f32>(r6i.z)) + 1.0;
    r6i.z = bitcast<i32>(t424);
    // 582: min r4.w, r4.w, r6.z
    r4.w = min(r4.w, bitcast<f32>(r6i.z));
    // 583: mul r4.w, r13.x, r4.w
    r4.w = r13.x * r4.w;
    // 584: mul r6.z, r15.x, r7.w
    let t425 = r15.x * r7.w;
    r6i.z = bitcast<i32>(t425);
    // 585: mul r7.w, r6.z, l(7.50000000e-01)
    r7.w = bitcast<f32>(r6i.z) * 0.75;
    // 586: mad r6.z, -r6.z, l(7.50000000e-01), l(1.00000000e+00)
    let t426 = (-bitcast<f32>(r6i.z)) * 0.75 + 1.0;
    r6i.z = bitcast<i32>(t426);
    // 587: mad r9.xyz, r12.xyzx, r7.w, r6.z
    let t427 = r12.xyz * r7.www + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z));
    r9i.x = bitcast<i32>(t427.x);
    r9i.y = bitcast<i32>(t427.y);
    r9i.z = bitcast<i32>(t427.z);
    // 588: mul r9.xyz, r9.xyzx, r17.xyzx
    let t428 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * r17.xyz;
    r9i.x = bitcast<i32>(t428.x);
    r9i.y = bitcast<i32>(t428.y);
    r9i.z = bitcast<i32>(t428.z);
    // 589: add r12.xyz, -r3.yzwy, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t429 = (-vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w))) + vec3<f32>(1.0, 1.0, 1.0);
    r12.x = t429.x;
    r12.y = t429.y;
    r12.z = t429.z;
    // 590: mad r3.yzw, r4.w, r12.xxyz, r3.yyzw
    let t430 = r4.www * r12.xyz + vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w));
    r3i.y = bitcast<i32>(t430.x);
    r3.z = t430.y;
    r3i.w = bitcast<i32>(t430.z);
    // 591: mul r3.yzw, r3.yyzw, r9.xxyz
    let t431 = vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)) * vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r3i.y = bitcast<i32>(t431.x);
    r3.z = t431.y;
    r3i.w = bitcast<i32>(t431.z);
    // 592: dp3 r4.w, r1.xyzx, r1.xyzx
    r4.w = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    // 593: max r4.w, r4.w, l(1.17549435e-38)
    r4.w = max(r4.w, 1.1754944e-38);
    // 594: rsq r4.w, r4.w
    r4.w = inverseSqrt(r4.w);
    // 595: mul r1.xyz, r1.xyzx, r4.w
    let t432 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * r4.www;
    r1i.x = bitcast<i32>(t432.x);
    r1.y = t432.y;
    r1i.z = bitcast<i32>(t432.z);
    // 596: dp3 r1.x, r4.xyzx, r1.xyzx
    let t433 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t433);
    // 597: mad r4.xyz, r4.xyzx, l(-1.00000000e+00, 0.00000000e+00, -1.00000000e+00, 0.00000000e+00), l(0.00000000e+00, 5.00000007e-02, 0.00000000e+00, 0.00000000e+00)
    let t434 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(-1.0, 0.0, -1.0) + vec3<f32>(0.0, 0.05, 0.0);
    r4i.x = bitcast<i32>(t434.x);
    r4i.y = bitcast<i32>(t434.y);
    r4i.z = bitcast<i32>(t434.z);
    // 598: max r4.xyz, r4.xyzx, l(-1.50000006e-01, -1.50000006e-01, -1.50000006e-01, 0.00000000e+00)
    let t435 = max(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(-0.15, -0.15, -0.15));
    r4i.x = bitcast<i32>(t435.x);
    r4i.y = bitcast<i32>(t435.y);
    r4i.z = bitcast<i32>(t435.z);
    // 599: min r4.xyz, r4.xyzx, l(1.50000006e-01, 1.50000006e-01, 1.50000006e-01, 0.00000000e+00)
    let t436 = min(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(0.15, 0.15, 0.15));
    r4i.x = bitcast<i32>(t436.x);
    r4i.y = bitcast<i32>(t436.y);
    r4i.z = bitcast<i32>(t436.z);
    // 600: add r4.xyz, r4.xyzx, r7.xyzx
    let t437 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) + vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z));
    r4i.x = bitcast<i32>(t437.x);
    r4i.y = bitcast<i32>(t437.y);
    r4i.z = bitcast<i32>(t437.z);
    // 601: add r1.x, r1.x, l(3.00000000e+00)
    let t438 = bitcast<f32>(r1i.x) + 3.0;
    r1i.x = bitcast<i32>(t438);
    // 602: mul_sat r1.x, r1.x, l(2.50000000e-01)
    let t439 = saturate(bitcast<f32>(r1i.x) * 0.25);
    r1i.x = bitcast<i32>(t439);
    // 603: mad r1.xyz, r11.xyzx, r1.x, -r13.yzwy
    let t440 = r11.xyz * vec3<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) + (-r13.yzw);
    r1i.x = bitcast<i32>(t440.x);
    r1.y = t440.y;
    r1i.z = bitcast<i32>(t440.z);
    // 604: mad r1.xyz, r13.x, r1.xyzx, r13.yzwy
    let t441 = r13.xxx * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + r13.yzw;
    r1i.x = bitcast<i32>(t441.x);
    r1.y = t441.y;
    r1i.z = bitcast<i32>(t441.z);
    // 605: mov_sat r9.xyz, r1.xyzx
    let t442 = saturate(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r9i.x = bitcast<i32>(t442.x);
    r9i.y = bitcast<i32>(t442.y);
    r9i.z = bitcast<i32>(t442.z);
    // 606: add r1.xyz, r1.xyzx, -r9.xyzx
    let t443 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r1i.x = bitcast<i32>(t443.x);
    r1.y = t443.y;
    r1i.z = bitcast<i32>(t443.z);
    // 607: mad r1.xyz, r5.z, r1.xyzx, r9.xyzx
    let t444 = vec3<f32>(bitcast<f32>(r5i.z), bitcast<f32>(r5i.z), bitcast<f32>(r5i.z)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z));
    r1i.x = bitcast<i32>(t444.x);
    r1.y = t444.y;
    r1i.z = bitcast<i32>(t444.z);
    // 608: mad r1.xyz, r16.xyzx, r14.y, r1.xyzx
    let t445 = r16.xyz * r14.yyy + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t445.x);
    r1.y = t445.y;
    r1i.z = bitcast<i32>(t445.z);
    // 609: add r12.xyz, -r9.xyzx, l(8.90005529e-01, 7.66020119e-01, 6.24307871e-01, 0.00000000e+00)
    let t446 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(0.8900055, 0.7660201, 0.6243079);
    r12.x = t446.x;
    r12.y = t446.y;
    r12.z = t446.z;
    // 610: mad_sat r12.xyz, r0.y, r12.xyzx, r9.xyzx
    let t447 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz + vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)));
    r12.x = t447.x;
    r12.y = t447.y;
    r12.z = t447.z;
    // 611: dp3 r0.y, r12.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t448 = dot(r12.xyz, vec3<f32>(0.299, 0.587, 0.114));
    r0i.y = bitcast<i32>(t448);
    // 612: add r14.xyz, -r12.xyzx, r0.y
    let t449 = (-r12.xyz) + vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y));
    r14.x = t449.x;
    r14.y = t449.y;
    r14.z = t449.z;
    // 613: min r0.y, r5.w, l(1.00000000e+00)
    let t450 = min(r5.w, 1.0);
    r0i.y = bitcast<i32>(t450);
    // 614: add r4.w, r5.w, l(-1.00000000e+00)
    r4.w = r5.w + -1.0;
    // 615: mad r12.xyz, r0.y, r14.xyzx, r12.xyzx
    let t451 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r14.xyz + r12.xyz;
    r12.x = t451.x;
    r12.y = t451.y;
    r12.z = t451.z;
    // 616: add r12.xyz, r12.xyzx, r16.xyzx
    let t452 = r12.xyz + r16.xyz;
    r12.x = t452.x;
    r12.y = t452.y;
    r12.z = t452.z;
    // 617: max r0.y, r11.y, r11.x
    let t453 = max(r11.y, r11.x);
    r0i.y = bitcast<i32>(t453);
    // 618: max r0.y, r11.z, r0.y
    let t454 = max(r11.z, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t454);
    // 619: min r11.xy, r0.y, l(1.00000000e+01, 7.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t455 = min(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)), vec2<f32>(10.0, 7.0));
    r11.x = t455.x;
    r11.y = t455.y;
    // 620: add r0.y, r6.w, r11.y
    let t456 = bitcast<f32>(r6i.w) + r11.y;
    r0i.y = bitcast<i32>(t456);
    // 621: add r5.w, r11.x, l(-1.00000000e+00)
    r5.w = r11.x + -1.0;
    // 622: mul r6.z, r6.w, r13.x
    let t457 = bitcast<f32>(r6i.w) * r13.x;
    r6i.z = bitcast<i32>(t457);
    // 623: add r6.w, -r13.x, l(1.00000000e+00)
    let t458 = (-r13.x) + 1.0;
    r6i.w = bitcast<i32>(t458);
    // 624: dp2 r7.w, l(2.00000003e-01, 4.00000006e-01, 0.00000000e+00, 0.00000000e+00), r10.xzxx
    r7.w = dot(vec2<f32>(0.2, 0.4), vec2<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.z)));
    // 625: dp3 r9.w, r10.xyzx, l(8.00000012e-01, 1.00000000e+00, 6.00000024e-01, 0.00000000e+00)
    let t459 = dot(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)), vec3<f32>(0.8, 1.0, 0.6));
    r9i.w = bitcast<i32>(t459);
    // 626: mul_sat r6.z, r6.z, r9.w
    let t460 = saturate(bitcast<f32>(r6i.z) * bitcast<f32>(r9i.w));
    r6i.z = bitcast<i32>(t460);
    // 627: add r0.y, r0.y, r7.w
    let t461 = bitcast<f32>(r0i.y) + r7.w;
    r0i.y = bitcast<i32>(t461);
    // 628: add r0.y, r0.y, l(-8.00000012e-01)
    let t462 = bitcast<f32>(r0i.y) + -0.8;
    r0i.y = bitcast<i32>(t462);
    // 629: mad r0.y, r0.y, l(-1.61290333e-01), l(1.00000000e+00)
    let t463 = bitcast<f32>(r0i.y) * -0.16129033 + 1.0;
    r0i.y = bitcast<i32>(t463);
    // 630: max r0.y, r0.y, l(3.30000013e-01)
    let t464 = max(bitcast<f32>(r0i.y), 0.33);
    r0i.y = bitcast<i32>(t464);
    // 631: min r0.y, r0.y, l(1.00000000e+00)
    let t465 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t465);
    // 632: mul_sat r10.xyz, r0.y, r12.xyzx
    let t466 = saturate(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyz);
    r10i.x = bitcast<i32>(t466.x);
    r10i.y = bitcast<i32>(t466.y);
    r10i.z = bitcast<i32>(t466.z);
    // 633: add r11.xyz, -r10.xyzx, r13.yzwy
    let t467 = (-vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))) + r13.yzw;
    r11.x = t467.x;
    r11.y = t467.y;
    r11.z = t467.z;
    // 634: mad r11.xyw, r6.z, r11.yzyx, r10.yzyx
    let t468 = vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z)) * r11.yzx + vec3<f32>(bitcast<f32>(r10i.y), bitcast<f32>(r10i.z), bitcast<f32>(r10i.x));
    r11.x = t468.x;
    r11.y = t468.y;
    r11.w = t468.z;
    // 635: ge r0.y, r11.x, r11.y
    r0i.y = select(i32(0i), i32(-1i), r11.x >= r11.y);
    // 636: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 637: mov r12.xy, r11.yxyy
    let t469 = r11.yx;
    r12.x = t469.x;
    r12.y = t469.y;
    // 638: add r13.xy, r11.xyxx, -r12.xyxx
    let t470 = r11.xy + (-r12.xy);
    r13.x = t470.x;
    r13.y = t470.y;
    // 639: mov r12.zw, l(0, 0, -1.00000000e+00, 6.66666687e-01)
    let t471 = vec2<f32>(-1.0, 0.6666667);
    r12.z = t471.x;
    r12.w = t471.y;
    // 640: mov r13.zw, l(0, 0, 1.00000000e+00, -1.00000000e+00)
    let t472 = vec2<f32>(1.0, -1.0);
    r13.z = t472.x;
    r13.w = t472.y;
    // 641: mad r12.xyzw, r0.y, r13.xyzw, r12.xyzw
    r12 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r13.xyzw + r12.xyzw;
    // 642: ge r0.y, r11.w, r12.x
    r0i.y = select(i32(0i), i32(-1i), r11.w >= r12.x);
    // 643: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 644: mov r11.xyz, r12.xywx
    let t473 = r12.xyw;
    r11.x = t473.x;
    r11.y = t473.y;
    r11.z = t473.z;
    // 645: mov r12.xyw, r11.wywx
    let t474 = r11.wyx;
    r12.x = t474.x;
    r12.y = t474.y;
    r12.w = t474.z;
    // 646: add r12.xyzw, -r11.xyzw, r12.xyzw
    r12 = (-r11.xyzw) + r12.xyzw;
    // 647: mad r11.xyzw, r0.y, r12.xyzw, r11.xyzw
    r11 = vec4<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * r12.xyzw + r11.xyzw;
    // 648: min r0.y, r11.y, r11.w
    let t475 = min(r11.y, r11.w);
    r0i.y = bitcast<i32>(t475);
    // 649: add r0.y, -r0.y, r11.x
    let t476 = (-bitcast<f32>(r0i.y)) + r11.x;
    r0i.y = bitcast<i32>(t476);
    // 650: mad r6.z, r0.y, l(6.00000000e+00), l(1.00000001e-10)
    let t477 = bitcast<f32>(r0i.y) * 6.0 + 1.0e-10;
    r6i.z = bitcast<i32>(t477);
    // 651: add r7.w, -r11.y, r11.w
    r7.w = (-r11.y) + r11.w;
    // 652: div r6.z, r7.w, r6.z
    let t478 = r7.w / bitcast<f32>(r6i.z);
    r6i.z = bitcast<i32>(t478);
    // 653: add r6.z, r6.z, r11.z
    let t479 = bitcast<f32>(r6i.z) + r11.z;
    r6i.z = bitcast<i32>(t479);
    // 654: add r10.xyz, |r6.z|, l(1.00000000e+00, 6.66666687e-01, 3.33333343e-01, 0.00000000e+00)
    let t480 = abs(vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z))) + vec3<f32>(1.0, 0.6666667, 0.33333334);
    r10i.x = bitcast<i32>(t480.x);
    r10i.y = bitcast<i32>(t480.y);
    r10i.z = bitcast<i32>(t480.z);
    // 655: frc r10.xyz, r10.xyzx
    let t481 = fract(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)));
    r10i.x = bitcast<i32>(t481.x);
    r10i.y = bitcast<i32>(t481.y);
    r10i.z = bitcast<i32>(t481.z);
    // 656: mad r10.xyz, r10.xyzx, l(6.00000000e+00, 6.00000000e+00, 6.00000000e+00, 0.00000000e+00), l(-3.00000000e+00, -3.00000000e+00, -3.00000000e+00, 0.00000000e+00)
    let t482 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) * vec3<f32>(6.0, 6.0, 6.0) + vec3<f32>(-3.0, -3.0, -3.0);
    r10i.x = bitcast<i32>(t482.x);
    r10i.y = bitcast<i32>(t482.y);
    r10i.z = bitcast<i32>(t482.z);
    // 657: add_sat r10.xyz, |r10.xyzx|, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t483 = saturate(abs(vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z))) + vec3<f32>(-1.0, -1.0, -1.0));
    r10i.x = bitcast<i32>(t483.x);
    r10i.y = bitcast<i32>(t483.y);
    r10i.z = bitcast<i32>(t483.z);
    // 658: add r10.xyz, r10.xyzx, l(-1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 0.00000000e+00)
    let t484 = vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(-1.0, -1.0, -1.0);
    r10i.x = bitcast<i32>(t484.x);
    r10i.y = bitcast<i32>(t484.y);
    r10i.z = bitcast<i32>(t484.z);
    // 659: add r6.z, r11.x, l(1.00000001e-10)
    let t485 = r11.x + 1.0e-10;
    r6i.z = bitcast<i32>(t485);
    // 660: div r0.y, r0.y, r6.z
    let t486 = bitcast<f32>(r0i.y) / bitcast<f32>(r6i.z);
    r0i.y = bitcast<i32>(t486);
    // 661: mad r10.xyz, r0.y, r10.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t487 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r10i.x = bitcast<i32>(t487.x);
    r10i.y = bitcast<i32>(t487.y);
    r10i.z = bitcast<i32>(t487.z);
    // 662: ge r0.y, r1.y, r1.z
    r0i.y = select(i32(0i), i32(-1i), r1.y >= bitcast<f32>(r1i.z));
    // 663: and r0.y, r0.y, l(1065353216)
    r0i.y = r0i.y & 1065353216i;
    // 664: add r6.z, -r1.z, r1.y
    let t488 = (-bitcast<f32>(r1i.z)) + r1.y;
    r6i.z = bitcast<i32>(t488);
    // 665: mad r0.y, r0.y, r6.z, r1.z
    let t489 = bitcast<f32>(r0i.y) * bitcast<f32>(r6i.z) + bitcast<f32>(r1i.z);
    r0i.y = bitcast<i32>(t489);
    // 666: ge r6.z, r1.x, r0.y
    r6i.z = select(i32(0i), i32(-1i), bitcast<f32>(r1i.x) >= bitcast<f32>(r0i.y));
    // 667: and r6.z, r6.z, l(1065353216)
    r6i.z = r6i.z & 1065353216i;
    // 668: add r7.w, -r0.y, r1.x
    r7.w = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r1i.x);
    // 669: mad r0.y, r6.z, r7.w, r0.y
    let t490 = bitcast<f32>(r6i.z) * r7.w + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t490);
    // 670: min r0.y, r11.x, r0.y
    let t491 = min(r11.x, bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t491);
    // 671: dp3 r6.z, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t492 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r6i.z = bitcast<i32>(t492);
    // 672: add r11.xyz, -r1.xyzx, r6.z
    let t493 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r6i.z), bitcast<f32>(r6i.z), bitcast<f32>(r6i.z));
    r11.x = t493.x;
    r11.y = t493.y;
    r11.z = t493.z;
    // 673: mad r1.xyz, -r5.w, r11.xyzx, r1.xyzx
    let t494 = (-r5.www) * r11.xyz + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t494.x);
    r1.y = t494.y;
    r1i.z = bitcast<i32>(t494.z);
    // 674: mad r10.xyz, r0.y, r10.xyzx, -r1.xyzx
    let t495 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)));
    r10i.x = bitcast<i32>(t495.x);
    r10i.y = bitcast<i32>(t495.y);
    r10i.z = bitcast<i32>(t495.z);
    // 675: mad_sat r0.y, r8.w, l(-5.00000000e-01), l(1.00000000e+00)
    let t496 = saturate(bitcast<f32>(r8i.w) * -0.5 + 1.0);
    r0i.y = bitcast<i32>(t496);
    // 676: add_sat r5.w, r8.y, r8.y
    r5.w = saturate(bitcast<f32>(r8i.y) + bitcast<f32>(r8i.y));
    // 677: add r3.x, -r0.y, r3.x
    let t497 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r3i.x);
    r3i.x = bitcast<i32>(t497);
    // 678: mul r6.z, r4.w, l(5.00000000e-01)
    let t498 = r4.w * 0.5;
    r6i.z = bitcast<i32>(t498);
    // 679: max r6.z, r6.z, l(0.00000000e+00)
    let t499 = max(bitcast<f32>(r6i.z), 0.0);
    r6i.z = bitcast<i32>(t499);
    // 680: min r6.z, r6.z, l(5.00000000e-01)
    let t500 = min(bitcast<f32>(r6i.z), 0.5);
    r6i.z = bitcast<i32>(t500);
    // 681: mad_sat r0.y, r6.z, r3.x, r0.y
    let t501 = saturate(bitcast<f32>(r6i.z) * bitcast<f32>(r3i.x) + bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t501);
    // 682: mov_sat r3.x, r4.w
    let t502 = saturate(r4.w);
    r3i.x = bitcast<i32>(t502);
    // 683: add_sat r4.w, -r4.w, l(1.00000000e+00)
    r4.w = saturate((-r4.w) + 1.0);
    // 684: max r4.w, r4.w, r5.z
    r4.w = max(r4.w, bitcast<f32>(r5i.z));
    // 685: mul r3.x, r3.x, r5.x
    let t503 = bitcast<f32>(r3i.x) * bitcast<f32>(r5i.x);
    r3i.x = bitcast<i32>(t503);
    // 686: max r5.x, r5.x, r5.y
    let t504 = max(bitcast<f32>(r5i.x), bitcast<f32>(r5i.y));
    r5i.x = bitcast<i32>(t504);
    // 687: max r0.y, r0.y, r3.x
    let t505 = max(bitcast<f32>(r0i.y), bitcast<f32>(r3i.x));
    r0i.y = bitcast<i32>(t505);
    // 688: mad r1.xyz, r0.y, r10.xyzx, r1.xyzx
    let t506 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r10i.x), bitcast<f32>(r10i.y), bitcast<f32>(r10i.z)) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t506.x);
    r1.y = t506.y;
    r1i.z = bitcast<i32>(t506.z);
    // 689: mul r1.xyz, r1.xyzx, r3.yzwy
    let t507 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w));
    r1i.x = bitcast<i32>(t507.x);
    r1.y = t507.y;
    r1i.z = bitcast<i32>(t507.z);
    // 690: dp3 r0.y, r4.xyzx, r4.xyzx
    let t508 = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)));
    r0i.y = bitcast<i32>(t508);
    // 691: max r0.y, r0.y, l(1.17549435e-38)
    let t509 = max(bitcast<f32>(r0i.y), 1.1754944e-38);
    r0i.y = bitcast<i32>(t509);
    // 692: rsq r0.y, r0.y
    let t510 = inverseSqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t510);
    // 693: mul r3.xyz, r0.y, r4.xyzx
    let t511 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r3i.x = bitcast<i32>(t511.x);
    r3i.y = bitcast<i32>(t511.y);
    r3.z = t511.z;
    // 694: dp3 r0.y, r2.xyzx, r2.xyzx
    let t512 = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)));
    r0i.y = bitcast<i32>(t512);
    // 695: rsq r0.y, r0.y
    let t513 = inverseSqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t513);
    // 696: mul r4.xyz, r0.y, r2.xyzx
    let t514 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z));
    r4i.x = bitcast<i32>(t514.x);
    r4i.y = bitcast<i32>(t514.y);
    r4i.z = bitcast<i32>(t514.z);
    // 697: mad r0.y, r2.y, r0.y, l(1.00000000e+00)
    let t515 = r2.y * bitcast<f32>(r0i.y) + 1.0;
    r0i.y = bitcast<i32>(t515);
    // 698: mul_sat r0.y, r0.y, l(5.00000000e-01)
    let t516 = saturate(bitcast<f32>(r0i.y) * 0.5);
    r0i.y = bitcast<i32>(t516);
    // 699: dp3 r2.x, r4.xyzx, r3.xyzx
    r2.x = dot(vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z));
    // 700: mul r3.xyz, r4.xyzx, l(1.00000000e+00, -1.10000002e+00, 1.00000000e+00, 0.00000000e+00)
    let t517 = vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)) * vec3<f32>(1.0, -1.1, 1.0);
    r3i.x = bitcast<i32>(t517.x);
    r3i.y = bitcast<i32>(t517.y);
    r3.z = t517.z;
    // 701: dp3 r2.y, r3.xyzx, r7.xyzx
    r2.y = dot(vec3<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y), r3.z), vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)));
    // 702: add r2.y, r2.y, l(6.00000024e-01)
    r2.y = r2.y + 0.6;
    // 703: mad_sat r2.y, r2.y, l(-4.16666651e+00), l(5.00000000e+00)
    r2.y = saturate(r2.y * -4.1666665 + 5.0);
    // 704: add_sat r2.z, r2.x, l(2.00000003e-01)
    let t518 = saturate(r2.x + 0.2);
    r2i.z = bitcast<i32>(t518);
    // 705: add r3.xyzw, cb0[20].yxyz, -cb1[3].yxyz
    let t519 = vec4<f32>(g.eye.xyz, 0.0).yxyz + (-ac_object_to_world(3).yxyz);
    r3i.x = bitcast<i32>(t519.x);
    r3i.y = bitcast<i32>(t519.y);
    r3.z = t519.z;
    r3i.w = bitcast<i32>(t519.w);
    // 706: dp3 r3.y, r3.yzwy, r3.yzwy
    let t520 = dot(vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)), vec3<f32>(bitcast<f32>(r3i.y), r3.z, bitcast<f32>(r3i.w)));
    r3i.y = bitcast<i32>(t520);
    // 707: sqrt r3.y, r3.y
    let t521 = sqrt(bitcast<f32>(r3i.y));
    r3i.y = bitcast<i32>(t521);
    // 708: div_sat r3.x, r3.x, r3.y
    let t522 = saturate(bitcast<f32>(r3i.x) / bitcast<f32>(r3i.y));
    r3i.x = bitcast<i32>(t522);
    // 709: mad r3.y, r3.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t523 = bitcast<f32>(r3i.y) * -0.06666667 + 1.0;
    r3i.y = bitcast<i32>(t523);
    // 710: add r3.xz, r3.x, l(-5.00007629e-01, 0.00000000e+00, -7.49996185e-01, 0.00000000e+00)
    let t524 = vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.x)) + vec2<f32>(-0.5000076, -0.7499962);
    r3i.x = bitcast<i32>(t524.x);
    r3.z = t524.y;
    // 711: mul r3.xz, r3.xxzx, l(4.00002337e+00, 0.00000000e+00, 3.99977875e+00, 0.00000000e+00)
    let t525 = vec2<f32>(bitcast<f32>(r3i.x), r3.z) * vec2<f32>(4.0000234, 3.9997787);
    r3i.x = bitcast<i32>(t525.x);
    r3.z = t525.y;
    // 712: max r3.yz, r3.yyzy, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t526 = max(vec2<f32>(bitcast<f32>(r3i.y), r3.z), vec2<f32>(0.0, 0.0));
    r3i.y = bitcast<i32>(t526.x);
    r3.z = t526.y;
    // 713: mov_sat r3.x, r3.x
    let t527 = saturate(bitcast<f32>(r3i.x));
    r3i.x = bitcast<i32>(t527);
    // 714: mul r3.w, r3.x, l(5.00000000e-01)
    let t528 = bitcast<f32>(r3i.x) * 0.5;
    r3i.w = bitcast<i32>(t528);
    // 715: mad r3.x, -r3.x, l(5.00000000e-01), l(1.00000000e+00)
    let t529 = (-bitcast<f32>(r3i.x)) * 0.5 + 1.0;
    r3i.x = bitcast<i32>(t529);
    // 716: mad r3.x, r3.z, r3.x, r3.w
    let t530 = r3.z * bitcast<f32>(r3i.x) + bitcast<f32>(r3i.w);
    r3i.x = bitcast<i32>(t530);
    // 717: add r3.z, r3.x, l(5.49999997e-02)
    r3.z = bitcast<f32>(r3i.x) + 0.055;
    // 718: mul r3.zw, r3.zzzx, l(0.00000000e+00, 0.00000000e+00, 9.47867334e-01, 7.73993805e-02)
    let t531 = vec2<f32>(r3.z, bitcast<f32>(r3i.x)) * vec2<f32>(0.94786733, 0.07739938);
    r3.z = t531.x;
    r3i.w = bitcast<i32>(t531.y);
    // 719: log r3.z, r3.z
    r3.z = log2(r3.z);
    // 720: mul r3.z, r3.z, l(2.40000010e+00)
    r3.z = r3.z * 2.4;
    // 721: exp r3.z, r3.z
    r3.z = exp2(r3.z);
    // 722: ge r3.x, l(4.04499993e-02), r3.x
    r3i.x = select(i32(0i), i32(-1i), 0.04045 >= bitcast<f32>(r3i.x));
    // 723: movc r3.x, r3.x, r3.w, r3.z
    r3i.x = select(bitcast<i32>(r3.z), r3i.w, (r3i.x != i32(0i)));
    // 724: mad r3.z, r3.x, l(-5.00000000e-01), l(1.00000000e+00)
    r3.z = bitcast<f32>(r3i.x) * -0.5 + 1.0;
    // 725: add r2.z, r2.z, r3.z
    let t532 = bitcast<f32>(r2i.z) + r3.z;
    r2i.z = bitcast<i32>(t532);
    // 726: add r3.z, r3.z, r3.z
    r3.z = r3.z + r3.z;
    // 727: mul r2.z, r2.z, l(-4.00000006e-01)
    let t533 = bitcast<f32>(r2i.z) * -0.4;
    r2i.z = bitcast<i32>(t533);
    // 728: div r2.z, r2.z, r3.z
    let t534 = bitcast<f32>(r2i.z) / r3.z;
    r2i.z = bitcast<i32>(t534);
    // 729: add_sat r2.z, r2.z, l(4.00000006e-01)
    let t535 = saturate(bitcast<f32>(r2i.z) + 0.4);
    r2i.z = bitcast<i32>(t535);
    // 730: mul r2.z, r8.z, r2.z
    let t536 = bitcast<f32>(r8i.z) * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t536);
    // 731: mad r3.z, r8.x, l(7.50000000e-01), l(1.00000000e+00)
    r3.z = bitcast<f32>(r8i.x) * 0.75 + 1.0;
    // 732: and r3.w, v12.x, l(1065353216)
    r3i.w = select(0i, -1i, front) & 1065353216i;
    // 733: mul r2.z, r2.z, r3.w
    let t537 = bitcast<f32>(r2i.z) * bitcast<f32>(r3i.w);
    r2i.z = bitcast<i32>(t537);
    // 734: mul r2.z, r15.x, r2.z
    let t538 = r15.x * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t538);
    // 735: mul r2.z, r1.w, r2.z
    let t539 = bitcast<f32>(r1i.w) * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t539);
    // 736: mad r4.x, r2.z, r4.w, l(-5.00000000e-01)
    let t540 = bitcast<f32>(r2i.z) * r4.w + -0.5;
    r4i.x = bitcast<i32>(t540);
    // 737: mul r2.z, r4.w, r2.z
    let t541 = r4.w * bitcast<f32>(r2i.z);
    r2i.z = bitcast<i32>(t541);
    // 738: mad r4.x, -r4.x, l(2.00000000e+00), l(1.00000000e+00)
    let t542 = (-bitcast<f32>(r4i.x)) * 2.0 + 1.0;
    r4i.x = bitcast<i32>(t542);
    // 739: add r7.xyz, -r9.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t543 = (-vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z))) + vec3<f32>(1.0, 1.0, 1.0);
    r7.x = t543.x;
    r7.y = t543.y;
    r7i.z = bitcast<i32>(t543.z);
    // 740: mad r4.xyz, -r4.x, r7.xyzx, l(1.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t544 = (-vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.x), bitcast<f32>(r4i.x))) * vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)) + vec3<f32>(1.0, 1.0, 1.0);
    r4i.x = bitcast<i32>(t544.x);
    r4i.y = bitcast<i32>(t544.y);
    r4i.z = bitcast<i32>(t544.z);
    // 741: add r5.y, r2.z, r2.z
    let t545 = bitcast<f32>(r2i.z) + bitcast<f32>(r2i.z);
    r5i.y = bitcast<i32>(t545);
    // 742: lt r2.z, l(5.00000000e-01), r2.z
    r2i.z = select(i32(0i), i32(-1i), 0.5 < bitcast<f32>(r2i.z));
    // 743: mul r7.xyz, r9.xyzx, r5.y
    let t546 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(bitcast<f32>(r5i.y), bitcast<f32>(r5i.y), bitcast<f32>(r5i.y));
    r7.x = t546.x;
    r7.y = t546.y;
    r7i.z = bitcast<i32>(t546.z);
    // 744: movc_sat r4.xyz, r2.z, r4.xyzx, r7.xyzx
    let t547 = saturate(select(vec3<f32>(r7.x, r7.y, bitcast<f32>(r7i.z)), vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z)), (r2i.zzz != vec3<i32>(0i))));
    r4i.x = bitcast<i32>(t547.x);
    r4i.y = bitcast<i32>(t547.y);
    r4i.z = bitcast<i32>(t547.z);
    // 745: mad r0.xzw, r0.xxzw, r1.xxyz, r4.xxyz
    let t548 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y), bitcast<f32>(r4i.z));
    r0i.x = bitcast<i32>(t548.x);
    r0i.z = bitcast<i32>(t548.y);
    r0i.w = bitcast<i32>(t548.z);
    // 746: max r1.x, r6.w, r5.x
    let t549 = max(bitcast<f32>(r6i.w), bitcast<f32>(r5i.x));
    r1i.x = bitcast<i32>(t549);
    // 747: mad r1.y, -r3.x, l(-5.00000000e-01), l(1.00000000e+00)
    r1.y = (-bitcast<f32>(r3i.x)) * -0.5 + 1.0;
    // 748: mad r1.z, -r3.x, l(-5.00000000e-01), r2.x
    let t550 = (-bitcast<f32>(r3i.x)) * -0.5 + r2.x;
    r1i.z = bitcast<i32>(t550);
    // 749: div r1.y, r1.z, r1.y
    r1.y = bitcast<f32>(r1i.z) / r1.y;
    // 750: mul r1.z, r1.y, l(7.69230783e-01)
    let t551 = r1.y * 0.7692308;
    r1i.z = bitcast<i32>(t551);
    // 751: add r1.y, r1.y, l(2.00000003e-01)
    r1.y = r1.y + 0.2;
    // 752: mul r1.y, r1.y, l(7.69230783e-01)
    r1.y = r1.y * 0.7692308;
    // 753: sample_indexable(texture2d) r1.y, r1.y, t11.xyzw, s12
    r1.y = textureSampleLevel(lamp_tex, ramp_samp, r1.yy, 0.0).y;
    // 754: mad_sat r1.y, r1.y, l(1.20000005e+00), l(-3.00000012e-01)
    r1.y = saturate(r1.y * 1.2 + -0.3);
    // 755: sample_indexable(texture2d) r1.z, r1.z, t11.xzyw, s12
    let t552 = textureSampleLevel(lamp_tex, ramp_samp, vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)), 0.0).y;
    r1i.z = bitcast<i32>(t552);
    // 756: mov_sat r1.z, r1.z
    let t553 = saturate(bitcast<f32>(r1i.z));
    r1i.z = bitcast<i32>(t553);
    // 757: add r1.z, -r1.y, r1.z
    let t554 = (-r1.y) + bitcast<f32>(r1i.z);
    r1i.z = bitcast<i32>(t554);
    // 758: mad r1.x, r1.x, r1.z, r1.y
    let t555 = bitcast<f32>(r1i.x) * bitcast<f32>(r1i.z) + r1.y;
    r1i.x = bitcast<i32>(t555);
    // 759: add r1.y, -r5.x, l(1.00000000e+00)
    r1.y = (-bitcast<f32>(r5i.x)) + 1.0;
    // 760: max r0.y, r0.y, r1.y
    let t556 = max(bitcast<f32>(r0i.y), r1.y);
    r0i.y = bitcast<i32>(t556);
    // 761: mul r0.y, r1.x, r0.y
    let t557 = bitcast<f32>(r1i.x) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t557);
    // 762: mul r0.y, r2.y, r0.y
    let t558 = r2.y * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t558);
    // 763: mul r0.y, r5.w, r0.y
    let t559 = r5.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t559);
    // 764: mul r1.x, r1.w, r0.y
    let t560 = bitcast<f32>(r1i.w) * bitcast<f32>(r0i.y);
    r1i.x = bitcast<i32>(t560);
    // 765: mul r1.x, r1.x, r3.z
    let t561 = bitcast<f32>(r1i.x) * r3.z;
    r1i.x = bitcast<i32>(t561);
    // 766: mul r0.y, r0.y, r1.x
    let t562 = bitcast<f32>(r0i.y) * bitcast<f32>(r1i.x);
    r0i.y = bitcast<i32>(t562);
    // 767: mul r0.y, r3.w, r0.y
    let t563 = bitcast<f32>(r3i.w) * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t563);
    // 768: mad r1.xyz, r9.xyzx, l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00), l(2.00000003e-01, 2.00000003e-01, 2.00000003e-01, 0.00000000e+00)
    let t564 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.2, 0.2, 0.2) + vec3<f32>(0.2, 0.2, 0.2);
    r1i.x = bitcast<i32>(t564.x);
    r1.y = t564.y;
    r1i.z = bitcast<i32>(t564.z);
    // 769: mad r2.xyz, r9.xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t565 = vec3<f32>(bitcast<f32>(r9i.x), bitcast<f32>(r9i.y), bitcast<f32>(r9i.z)) * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5);
    r2.x = t565.x;
    r2.y = t565.y;
    r2i.z = bitcast<i32>(t565.z);
    // 770: dp3 r1.w, r1.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t566 = dot(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t566);
    // 771: add r3.xzw, -r1.xxyz, r1.w
    let t567 = (-vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r3i.x = bitcast<i32>(t567.x);
    r3.z = t567.y;
    r3i.w = bitcast<i32>(t567.z);
    // 772: mad r1.xyz, r3.xzwx, l(3.00000012e-01, 3.00000012e-01, 3.00000012e-01, 0.00000000e+00), r1.xyzx
    let t568 = vec3<f32>(bitcast<f32>(r3i.x), r3.z, bitcast<f32>(r3i.w)) * vec3<f32>(0.3, 0.3, 0.3) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t568.x);
    r1.y = t568.y;
    r1i.z = bitcast<i32>(t568.z);
    // 773: dp3 r1.w, r2.xyzx, l(2.98999995e-01, 5.87000012e-01, 1.14000000e-01, 0.00000000e+00)
    let t569 = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), vec3<f32>(0.299, 0.587, 0.114));
    r1i.w = bitcast<i32>(t569);
    // 774: add r3.xzw, -r2.xxyz, r1.w
    let t570 = (-vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z))) + vec3<f32>(bitcast<f32>(r1i.w), bitcast<f32>(r1i.w), bitcast<f32>(r1i.w));
    r3i.x = bitcast<i32>(t570.x);
    r3.z = t570.y;
    r3i.w = bitcast<i32>(t570.z);
    // 775: mad r2.xyz, r3.xzwx, l(-3.00000012e-01, -3.00000012e-01, -3.00000012e-01, 0.00000000e+00), r2.xyzx
    let t571 = vec3<f32>(bitcast<f32>(r3i.x), r3.z, bitcast<f32>(r3i.w)) * vec3<f32>(-0.3, -0.3, -0.3) + vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z));
    r2.x = t571.x;
    r2.y = t571.y;
    r2i.z = bitcast<i32>(t571.z);
    // 776: add r1.xyz, r1.xyzx, -r2.xyzx
    let t572 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + (-vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)));
    r1i.x = bitcast<i32>(t572.x);
    r1.y = t572.y;
    r1i.z = bitcast<i32>(t572.z);
    // 777: mad r1.xyz, r5.x, r1.xyzx, r2.xyzx
    let t573 = vec3<f32>(bitcast<f32>(r5i.x), bitcast<f32>(r5i.x), bitcast<f32>(r5i.x)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z));
    r1i.x = bitcast<i32>(t573.x);
    r1.y = t573.y;
    r1i.z = bitcast<i32>(t573.z);
    // 778: mul r1.xyz, r0.y, r1.xyzx
    let t574 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t574.x);
    r1.y = t574.y;
    r1i.z = bitcast<i32>(t574.z);
    // 779: add r0.y, r15.x, l(5.00000000e-01)
    let t575 = r15.x + 0.5;
    r0i.y = bitcast<i32>(t575);
    // 780: min r0.y, r0.y, l(1.00000000e+00)
    let t576 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t576);
    // 781: mul r1.xyz, r0.y, r1.xyzx
    let t577 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t577.x);
    r1.y = t577.y;
    r1i.z = bitcast<i32>(t577.z);
    // 782: add r2.xyz, -cb0[20].xyzx, cb1[3].xyzx
    let t578 = (-vec4<f32>(g.eye.xyz, 0.0).xyz) + ac_object_to_world(3).xyz;
    r2.x = t578.x;
    r2.y = t578.y;
    r2i.z = bitcast<i32>(t578.z);
    // 783: dp3 r0.y, r2.xyzx, r2.xyzx
    let t579 = dot(vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)), vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z)));
    r0i.y = bitcast<i32>(t579);
    // 784: sqrt r0.y, r0.y
    let t580 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t580);
    // 785: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t581 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t581);
    // 786: max r0.y, r0.y, l(0.00000000e+00)
    let t582 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t582);
    // 787: mul r1.xyz, r0.y, r1.xyzx
    let t583 = vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t583.x);
    r1.y = t583.y;
    r1i.z = bitcast<i32>(t583.z);
    // 788: mul r1.xyz, r4.w, r1.xyzx
    let t584 = r4.www * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t584.x);
    r1.y = t584.y;
    r1i.z = bitcast<i32>(t584.z);
    // 789: mul_sat r1.xyz, r1.xyzx, cb0[7].xyzx
    let t585 = saturate(vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * ac_light_color().xyz);
    r1i.x = bitcast<i32>(t585.x);
    r1.y = t585.y;
    r1i.z = bitcast<i32>(t585.z);
    // 790: add r0.xyz, r0.xzwx, r1.xyzx
    let t586 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r0i.x = bitcast<i32>(t586.x);
    r0i.y = bitcast<i32>(t586.y);
    r0i.z = bitcast<i32>(t586.z);
    // 791: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t587 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t587.x);
    r0i.y = bitcast<i32>(t587.y);
    r0i.z = bitcast<i32>(t587.z);
    // 792: min r0.xyz, r0.xyzx, l(9.80000019e-01, 9.80000019e-01, 9.80000019e-01, 0.00000000e+00)
    let t588 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.98, 0.98, 0.98));
    r0i.x = bitcast<i32>(t588.x);
    r0i.y = bitcast<i32>(t588.y);
    r0i.z = bitcast<i32>(t588.z);
    // 793: add r1.xyz, -r0.xyzx, cb3[14].xyzx
    let t589 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) + m.ext[14].xyz;
    r1i.x = bitcast<i32>(t589.x);
    r1.y = t589.y;
    r1i.z = bitcast<i32>(t589.z);
    // 794: mad r0.w, cb3[14].w, l(8.00000012e-01), l(2.00000003e-01)
    let t590 = m.ext[14].w * 0.8 + 0.2;
    r0i.w = bitcast<i32>(t590);
    // 795: mad r0.xyz, r0.w, r1.xyzx, r0.xyzx
    let t591 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.x = bitcast<i32>(t591.x);
    r0i.y = bitcast<i32>(t591.y);
    r0i.z = bitcast<i32>(t591.z);
    // 796: max r0.xyz, r0.xyzx, l(0.00000000e+00, 0.00000000e+00, 0.00000000e+00, 0.00000000e+00)
    let t592 = max(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.0, 0.0, 0.0));
    r0i.x = bitcast<i32>(t592.x);
    r0i.y = bitcast<i32>(t592.y);
    r0i.z = bitcast<i32>(t592.z);
    // 797: min r0.xyz, r0.xyzx, l(9.49999988e-01, 9.49999988e-01, 9.49999988e-01, 0.00000000e+00)
    let t593 = min(vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec3<f32>(0.95, 0.95, 0.95));
    r0i.x = bitcast<i32>(t593.x);
    r0i.y = bitcast<i32>(t593.y);
    r0i.z = bitcast<i32>(t593.z);
    // 798: mad_sat r1.xyz, cb0[7].xyzx, l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00), l(5.00000000e-01, 5.00000000e-01, 5.00000000e-01, 0.00000000e+00)
    let t594 = saturate(ac_light_color().xyz * vec3<f32>(0.5, 0.5, 0.5) + vec3<f32>(0.5, 0.5, 0.5));
    r1i.x = bitcast<i32>(t594.x);
    r1.y = t594.y;
    r1i.z = bitcast<i32>(t594.z);
    // 799: mul r2.xyz, r0.xyzx, r1.xyzx
    let t595 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z));
    r2.x = t595.x;
    r2.y = t595.y;
    r2i.z = bitcast<i32>(t595.z);
    // 800: mad r0.xyz, -r0.xyzx, r1.xyzx, cb0[59].xyzx
    let t596 = (-vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z))) * vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) + vec4<f32>(0.0).xyz;
    r0i.x = bitcast<i32>(t596.x);
    r0i.y = bitcast<i32>(t596.y);
    r0i.z = bitcast<i32>(t596.z);
    // 801: mov_sat r0.w, cb0[58].x
    let t597 = saturate(vec4<f32>(0.0).x);
    r0i.w = bitcast<i32>(t597);
    // 802: mad o0.xyz, r0.w, r0.xyzx, r2.xyzx
    let t598 = vec3<f32>(bitcast<f32>(r0i.w), bitcast<f32>(r0i.w), bitcast<f32>(r0i.w)) * vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec3<f32>(r2.x, r2.y, bitcast<f32>(r2i.z));
    o0.x = t598.x;
    o0.y = t598.y;
    o0.z = t598.z;
    // 803: mul r0.x, r2.w, cb3[20].z
    let t599 = r2.w * m.ext[20].z;
    r0i.x = bitcast<i32>(t599);
    // 804: mul r0.x, r0.x, cb3[20].w
    let t600 = bitcast<f32>(r0i.x) * m.ext[20].w;
    r0i.x = bitcast<i32>(t600);
    // 805: sqrt r0.y, r0.x
    let t601 = sqrt(bitcast<f32>(r0i.x));
    r0i.y = bitcast<i32>(t601);
    // 806: mul_sat r0.x, r0.x, l(4.00000000e+00)
    let t602 = saturate(bitcast<f32>(r0i.x) * 4.0);
    r0i.x = bitcast<i32>(t602);
    // 807: mul r0.x, r0.x, cb3[15].w
    let t603 = bitcast<f32>(r0i.x) * m.ext[15].w;
    r0i.x = bitcast<i32>(t603);
    // 808: add_sat r0.y, r0.y, cb3[18].w
    let t604 = saturate(bitcast<f32>(r0i.y) + m.ext[18].w);
    r0i.y = bitcast<i32>(t604);
    // 809: mul r0.y, r0.y, r3.y
    let t605 = bitcast<f32>(r0i.y) * bitcast<f32>(r3i.y);
    r0i.y = bitcast<i32>(t605);
    // 810: mad r0.zw, r0.y, l(0.00000000e+00, 0.00000000e+00, 1.00000005e-03, 1.00000005e-03), r6.xxxy
    let t606 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.001, 0.001) + r6.xy;
    r0i.z = bitcast<i32>(t606.x);
    r0i.w = bitcast<i32>(t606.y);
    // 811: sample_b_indexable(texture2d) r0.z, r0.zwzz, t4.xywz, s2, cb3[23].y
    let t607 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r0i.z = bitcast<i32>(t607);
    // 812: mul r1.x, r0.y, l(1.00000005e-03)
    let t608 = bitcast<f32>(r0i.y) * 0.001;
    r1i.x = bitcast<i32>(t608);
    // 813: mov r1.zw, -r1.x
    let t609 = (-vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r1i.z = bitcast<i32>(t609.x);
    r1i.w = bitcast<i32>(t609.y);
    // 814: mov r1.y, l(0)
    r1.y = 0.0;
    // 815: add r3.xyzw, r1.xzwy, r6.xyxy
    let t610 = vec4<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z), bitcast<f32>(r1i.w), r1.y) + r6.xyxy;
    r3i.x = bitcast<i32>(t610.x);
    r3i.y = bitcast<i32>(t610.y);
    r3.z = t610.z;
    r3i.w = bitcast<i32>(t610.w);
    // 816: sample_b_indexable(texture2d) r0.w, r3.xyxx, t4.xyzw, s2, cb3[23].y
    let t611 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r0i.w = bitcast<i32>(t611);
    // 817: sample_b_indexable(texture2d) r1.z, r3.zwzz, t4.xywz, s2, cb3[23].y
    let t612 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.z = bitcast<i32>(t612);
    // 818: max r0.z, r0.w, r0.z
    let t613 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t613);
    // 819: add r3.xyzw, r1.xyyx, r6.xyxy
    let t614 = vec4<f32>(bitcast<f32>(r1i.x), r1.y, r1.y, bitcast<f32>(r1i.x)) + r6.xyxy;
    r3i.x = bitcast<i32>(t614.x);
    r3i.y = bitcast<i32>(t614.y);
    r3.z = t614.z;
    r3i.w = bitcast<i32>(t614.w);
    // 820: mad r4.xyzw, r1.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r6.xyxy
    let t615 = vec4<f32>(r1.y, bitcast<f32>(r1i.x), bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)) * vec4<f32>(1.0, -1.0, -1.0, 1.0) + r6.xyxy;
    r4i.x = bitcast<i32>(t615.x);
    r4i.y = bitcast<i32>(t615.y);
    r4i.z = bitcast<i32>(t615.z);
    r4.w = t615.w;
    // 821: sample_b_indexable(texture2d) r0.w, r3.xyxx, t4.xyzw, s2, cb3[23].y
    let t616 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r3i.x), bitcast<f32>(r3i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r0i.w = bitcast<i32>(t616);
    // 822: sample_b_indexable(texture2d) r1.x, r3.zwzz, t4.wxyz, s2, cb3[23].y
    let t617 = ac_sample_bias(main_tex, 0u, vec2<f32>(r3.z, bitcast<f32>(r3i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.x = bitcast<i32>(t617);
    // 823: max r0.w, r0.w, r1.x
    let t618 = max(bitcast<f32>(r0i.w), bitcast<f32>(r1i.x));
    r0i.w = bitcast<i32>(t618);
    // 824: max r0.z, r0.z, r0.w
    let t619 = max(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r0i.z = bitcast<i32>(t619);
    // 825: mad r1.xy, -r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r6.xyxx
    let t620 = (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * vec2<f32>(0.001, 0.001) + r6.xy;
    r1i.x = bitcast<i32>(t620.x);
    r1.y = t620.y;
    // 826: add r0.y, r0.y, r0.y
    let t621 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t621);
    // 827: min r0.y, r0.y, l(1.00000000e+00)
    let t622 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t622);
    // 828: sample_l_indexable(texture2d) r0.w, r6.xyxx, t4.xyzw, s2, cb3[23].y
    let t623 = ac_sample_level(main_tex, 0u, r6.xy, vec4<f32>(1.0), m.ext[23].y).w;
    r0i.w = bitcast<i32>(t623);
    // 829: sample_b_indexable(texture2d) r1.x, r1.xyxx, t4.wxyz, s2, cb3[23].y
    let t624 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r1i.x), r1.y), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.x = bitcast<i32>(t624);
    // 830: sample_b_indexable(texture2d) r1.y, r4.zwzz, t4.xwyz, s2, cb3[23].y
    r1.y = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.z), r4.w), vec4<f32>(1.0), m.ext[23].y).w;
    // 831: sample_b_indexable(texture2d) r1.w, r4.xyxx, t4.xyzw, s2, cb3[23].y
    let t625 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r4i.x), bitcast<f32>(r4i.y)), vec4<f32>(1.0), m.ext[23].y).w;
    r1i.w = bitcast<i32>(t625);
    // 832: max r1.xz, r1.xxwx, r1.yyzy
    let t626 = max(vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w)), vec2<f32>(r1.y, bitcast<f32>(r1i.z)));
    r1i.x = bitcast<i32>(t626.x);
    r1i.z = bitcast<i32>(t626.y);
    // 833: max r1.x, r1.x, r1.z
    let t627 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.z));
    r1i.x = bitcast<i32>(t627);
    // 834: max r0.z, r0.z, r1.x
    let t628 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t628);
    // 835: max r0.z, r0.w, r0.z
    let t629 = max(bitcast<f32>(r0i.w), bitcast<f32>(r0i.z));
    r0i.z = bitcast<i32>(t629);
    // 836: add r0.z, r0.z, l(-3.00000012e-01)
    let t630 = bitcast<f32>(r0i.z) + -0.3;
    r0i.z = bitcast<i32>(t630);
    // 837: mul_sat r0.z, r0.z, l(2.50000000e+00)
    let t631 = saturate(bitcast<f32>(r0i.z) * 2.5);
    r0i.z = bitcast<i32>(t631);
    // 838: add r0.z, -r0.w, r0.z
    let t632 = (-bitcast<f32>(r0i.w)) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t632);
    // 839: mad r0.y, r0.y, r0.z, r0.w
    let t633 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.w);
    r0i.y = bitcast<i32>(t633);
    // 840: add r0.y, -r10.w, r0.y
    let t634 = (-r10.w) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t634);
    // 841: mad r0.x, r0.x, r0.y, r10.w
    let t635 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + r10.w;
    r0i.x = bitcast<i32>(t635);
    // 842: mov r1.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t636 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r1i.x = t636.x;
    r1i.z = t636.y;
    // 843: mov r1.y, cb0[21].x
    r1.y = vec4<f32>(1.0, 0.01, 1000.0, 0.001).x;
    // 844: mul r1.xyz, r1.xyzx, v1.xywx
    let t637 = vec3<f32>(bitcast<f32>(r1i.x), r1.y, bitcast<f32>(r1i.z)) * v1.xyw;
    r1i.x = bitcast<i32>(t637.x);
    r1.y = t637.y;
    r1i.z = bitcast<i32>(t637.z);
    // 845: mul r1.w, r1.y, l(5.00000000e-01)
    let t638 = r1.y * 0.5;
    r1i.w = bitcast<i32>(t638);
    // 846: add r0.yz, r1.z, r1.xxwx
    let t639 = vec2<f32>(bitcast<f32>(r1i.z), bitcast<f32>(r1i.z)) + vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r0i.y = bitcast<i32>(t639.x);
    r0i.z = bitcast<i32>(t639.y);
    // 847: div r0.yz, r0.yyzy, v1.w
    let t640 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) / v1.ww;
    r0i.y = bitcast<i32>(t640.x);
    r0i.z = bitcast<i32>(t640.y);
    // 848: mad r0.w, -r0.z, cb0[22].y, cb0[22].y
    let t641 = (-bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.w = bitcast<i32>(t641);
    // 849: mul r0.yz, r0.yyzy, cb0[22].xxyx
    let t642 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.y = bitcast<i32>(t642.x);
    r0i.z = bitcast<i32>(t642.y);
    // 850: lt r1.x, cb0[21].x, l(0.00000000e+00)
    r1i.x = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 851: movc r0.z, r1.x, r0.w, r0.z
    r0i.z = select(r0i.z, r0i.w, (r1i.x != i32(0i)));
    // 852: mul r0.yz, r0.yyzy, l(0.00000000e+00, 2.50000000e-01, 2.50000000e-01, 0.00000000e+00)
    let t643 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * vec2<f32>(0.25, 0.25);
    r0i.y = bitcast<i32>(t643.x);
    r0i.z = bitcast<i32>(t643.y);
    // 853: ge r0.w, r0.z, -r0.z
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= (-bitcast<f32>(r0i.z)));
    // 854: frc r0.z, |r0.z|
    let t644 = fract(abs(bitcast<f32>(r0i.z)));
    r0i.z = bitcast<i32>(t644);
    // 855: movc r0.z, r0.w, r0.z, -r0.z
    let t645 = select((-bitcast<f32>(r0i.z)), bitcast<f32>(r0i.z), (r0i.w != i32(0i)));
    r0i.z = bitcast<i32>(t645);
    // 856: mul r0.z, r0.z, l(4.00000000e+00)
    let t646 = bitcast<f32>(r0i.z) * 4.0;
    r0i.z = bitcast<i32>(t646);
    // 857: ftoi r0.z, r0.z
    r0i.z = i32(bitcast<f32>(r0i.z));
    // 858: ishl r0.z, r0.z, l(2)
    r0i.z = r0i.z << (bitcast<u32>(2i) & u32(31u));
    // 859: ge r0.w, r0.y, -r0.y
    r0i.w = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 860: frc r0.y, |r0.y|
    let t647 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t647);
    // 861: movc r0.y, r0.w, r0.y, -r0.y
    let t648 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.w != i32(0i)));
    r0i.y = bitcast<i32>(t648);
    // 862: mul r0.y, r0.y, l(4.00000000e+00)
    let t649 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t649);
    // 863: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 864: iadd r0.y, r0.y, r0.z
    r0i.y = r0i.y + r0i.z;
    // 865: mul r0.y, l(6.25000000e-02), icb[r0.y + 0].x
    let t650 = 0.0625 * ac_cloth_alpha_t_line_icb[r0i.y + 0].x;
    r0i.y = bitcast<i32>(t650);
    // 866: mul_sat r0.z, r0.x, l(1.00001001e+00)
    let t651 = saturate(bitcast<f32>(r0i.x) * 1.00001);
    r0i.z = bitcast<i32>(t651);
    // 867: ge r0.z, r0.z, r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.y));
    // 868: ge r0.y, r15.y, r0.y
    r0i.y = select(i32(0i), i32(-1i), r15.y >= bitcast<f32>(r0i.y));
    // 869: and r0.yz, r0.yyzy, l(0, 1065353216, 1065353216, 0)
    let t652 = r0i.yz & vec2<i32>(1065353216i, 1065353216i);
    r0i.y = t652.x;
    r0i.z = t652.y;
    // 870: add r0.z, -r0.x, r0.z
    let t653 = (-bitcast<f32>(r0i.x)) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t653);
    // 871: mad r0.z, cb3[15].z, r0.z, r0.x
    let t654 = m.ext[15].z * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.x);
    r0i.z = bitcast<i32>(t654);
    // 872: min r0.x, r0.z, r0.x
    let t655 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t655);
    // 873: mul r0.x, r0.x, cb3[16].y
    let t656 = bitcast<f32>(r0i.x) * m.ext[16].y;
    r0i.x = bitcast<i32>(t656);
    // 874: min r0.x, r0.x, r0.y
    let t657 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    r0i.x = bitcast<i32>(t657);
    // 875: mul r0.x, r0.x, cb3[16].z
    let t658 = bitcast<f32>(r0i.x) * m.ext[16].z;
    r0i.x = bitcast<i32>(t658);
    // 876: mul r0.y, cb3[20].w, cb3[20].z
    let t659 = m.ext[20].w * m.ext[20].z;
    r0i.y = bitcast<i32>(t659);
    // 877: mul r0.y, r2.w, r0.y
    let t660 = r2.w * bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t660);
    // 878: round_pi r0.y, r0.y
    let t661 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t661);
    // 879: mul r0.x, r0.y, r0.x
    let t662 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t662);
    // 880: mad r0.yz, v11.xxyx, cb3[10].xxyx, cb3[10].zzwz
    let t663 = v11.xy * m.ext[10].xy + m.ext[10].zw;
    r0i.y = bitcast<i32>(t663.x);
    r0i.z = bitcast<i32>(t663.y);
    // 881: mad r1.xy, v5.xyxx, cb3[10].xyxx, cb3[10].zwzz
    let t664 = v5.xy * m.ext[10].xy + m.ext[10].zw;
    r1i.x = bitcast<i32>(t664.x);
    r1.y = t664.y;
    // 882: add r0.yz, r0.yyzy, -r1.xxyx
    let t665 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + (-vec2<f32>(bitcast<f32>(r1i.x), r1.y));
    r0i.y = bitcast<i32>(t665.x);
    r0i.z = bitcast<i32>(t665.y);
    // 883: mad r0.yz, cb3[17].x, r0.yyzy, r1.xxyx
    let t666 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r1i.x), r1.y);
    r0i.y = bitcast<i32>(t666.x);
    r0i.z = bitcast<i32>(t666.y);
    // 884: sample_indexable(texture2d) r1.xyz, r0.yzyy, t13.xyzw, s14
    let t667 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1i.x = bitcast<i32>(t667.x);
    r1.y = t667.y;
    r1i.z = bitcast<i32>(t667.z);
    // 885: sample_indexable(texture2d) r0.yzw, r0.yzyy, t12.wxyz, s13
    let t668 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t668.x);
    r0i.z = bitcast<i32>(t668.y);
    r0i.w = bitcast<i32>(t668.z);
    // 886: add r0.yzw, -r0.zzwy, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t669 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.y))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t669.x);
    r0i.z = bitcast<i32>(t669.y);
    r0i.w = bitcast<i32>(t669.z);
    // 887: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t670 = (-vec3<f32>(r1.y, bitcast<f32>(r1i.x), bitcast<f32>(r1i.z))) + vec3<f32>(2.0, 1.0, 1.0);
    r1i.x = bitcast<i32>(t670.x);
    r1.y = t670.y;
    r1i.z = bitcast<i32>(t670.z);
    // 888: round_ne r1.w, cb3[16].w
    let t671 = round(m.ext[16].w);
    r1i.w = bitcast<i32>(t671);
    // 889: max r1.x, r1.x, r1.w
    let t672 = max(bitcast<f32>(r1i.x), bitcast<f32>(r1i.w));
    r1i.x = bitcast<i32>(t672);
    // 890: min r0.zw, r0.zzzw, r1.yyyz
    let t673 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec2<f32>(r1.y, bitcast<f32>(r1i.z)));
    r0i.z = bitcast<i32>(t673.x);
    r0i.w = bitcast<i32>(t673.y);
    // 891: max r0.z, r0.z, r1.w
    let t674 = max(bitcast<f32>(r0i.z), bitcast<f32>(r1i.w));
    r0i.z = bitcast<i32>(t674);
    // 892: add_sat r1.x, r1.x, l(-1.00000000e+00)
    let t675 = saturate(bitcast<f32>(r1i.x) + -1.0);
    r1i.x = bitcast<i32>(t675);
    // 893: min r0.z, r0.z, r1.x
    let t676 = min(bitcast<f32>(r0i.z), bitcast<f32>(r1i.x));
    r0i.z = bitcast<i32>(t676);
    // 894: round_ne r1.x, cb3[17].y
    let t677 = round(m.ext[17].y);
    r1i.x = bitcast<i32>(t677);
    // 895: max r0.yw, r0.yyyw, r1.x
    let t678 = max(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), vec2<f32>(bitcast<f32>(r1i.x), bitcast<f32>(r1i.x)));
    r0i.y = bitcast<i32>(t678.x);
    r0i.w = bitcast<i32>(t678.y);
    // 896: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t679 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t679);
    // 897: min r0.y, r0.y, r0.w
    let t680 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t680);
    // 898: min r0.y, r0.y, r0.z
    let t681 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t681);
    // 899: round_ne r0.y, r0.y
    let t682 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t682);
    // 900: mul r0.x, r0.y, r0.x
    let t683 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.x);
    r0i.x = bitcast<i32>(t683);
    // 901: add r0.y, v5.z, -cb0[21].y
    let t684 = v5.z + (-vec4<f32>(1.0, 0.01, 1000.0, 0.001).y);
    r0i.y = bitcast<i32>(t684);
    // 902: add r0.y, r0.y, l(-5.00000000e+00)
    let t685 = bitcast<f32>(r0i.y) + -5.0;
    r0i.y = bitcast<i32>(t685);
    // 903: mul_sat r0.y, r0.y, l(1.00000001e-01)
    let t686 = saturate(bitcast<f32>(r0i.y) * 0.1);
    r0i.y = bitcast<i32>(t686);
    // 904: add r0.y, -r0.y, l(1.00000000e+00)
    let t687 = (-bitcast<f32>(r0i.y)) + 1.0;
    r0i.y = bitcast<i32>(t687);
    // 905: min o0.w, r0.x, r0.y
    let t688 = min(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y));
    o0.w = t688;
    // 906: ret
    return o0;
}

// AC/cloth_alpha, pass ShadowCaster, pixel program.
const ac_cloth_alpha_t_cut_icb = array<vec4<f32>, 16>(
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
fn ac_cloth_alpha_t_cut(i: VsOut, front: bool, ac_shadow: f32) -> vec4<f32> {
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
    // 36: mov r0.xz, l(5.00000000e-01, 0, 5.00000000e-01, 0)
    let t1 = vec2<i32>(bitcast<i32>(0.5), bitcast<i32>(0.5));
    r0i.x = t1.x;
    r0i.z = t1.y;
    // 37: mov r0.y, cb0[21].x
    r0i.y = bitcast<i32>(vec4<f32>(1.0, 0.01, 1000.0, 0.001).x);
    // 38: mul r0.xyz, r0.xyzx, v1.xywx
    let t2 = vec3<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) * v1.xyw;
    r0i.x = bitcast<i32>(t2.x);
    r0i.y = bitcast<i32>(t2.y);
    r0i.z = bitcast<i32>(t2.z);
    // 39: mul r0.w, r0.y, l(5.00000000e-01)
    let t3 = bitcast<f32>(r0i.y) * 0.5;
    r0i.w = bitcast<i32>(t3);
    // 40: add r0.xy, r0.z, r0.xwxx
    let t4 = vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.z)) + vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.w));
    r0i.x = bitcast<i32>(t4.x);
    r0i.y = bitcast<i32>(t4.y);
    // 41: div r0.xy, r0.xyxx, v1.w
    let t5 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) / v1.ww;
    r0i.x = bitcast<i32>(t5.x);
    r0i.y = bitcast<i32>(t5.y);
    // 42: mad r0.z, -r0.y, cb0[22].y, cb0[22].y
    let t6 = (-bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y + vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).y;
    r0i.z = bitcast<i32>(t6);
    // 43: mul r0.xy, r0.xyxx, cb0[22].xyxx
    let t7 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec4<f32>(g.screen.xy, 1.0 + 1.0 / g.screen.x, 1.0 + 1.0 / g.screen.y).xy;
    r0i.x = bitcast<i32>(t7.x);
    r0i.y = bitcast<i32>(t7.y);
    // 44: lt r0.w, cb0[21].x, l(0.00000000e+00)
    r0i.w = select(i32(0i), i32(-1i), vec4<f32>(1.0, 0.01, 1000.0, 0.001).x < 0.0);
    // 45: movc r0.y, r0.w, r0.z, r0.y
    r0i.y = select(r0i.y, r0i.z, (r0i.w != i32(0i)));
    // 46: mul r0.xy, r0.xyxx, l(2.50000000e-01, 2.50000000e-01, 0.00000000e+00, 0.00000000e+00)
    let t8 = vec2<f32>(bitcast<f32>(r0i.x), bitcast<f32>(r0i.y)) * vec2<f32>(0.25, 0.25);
    r0i.x = bitcast<i32>(t8.x);
    r0i.y = bitcast<i32>(t8.y);
    // 47: ge r0.z, r0.y, -r0.y
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.y) >= (-bitcast<f32>(r0i.y)));
    // 48: frc r0.y, |r0.y|
    let t9 = fract(abs(bitcast<f32>(r0i.y)));
    r0i.y = bitcast<i32>(t9);
    // 49: movc r0.y, r0.z, r0.y, -r0.y
    let t10 = select((-bitcast<f32>(r0i.y)), bitcast<f32>(r0i.y), (r0i.z != i32(0i)));
    r0i.y = bitcast<i32>(t10);
    // 50: mul r0.y, r0.y, l(4.00000000e+00)
    let t11 = bitcast<f32>(r0i.y) * 4.0;
    r0i.y = bitcast<i32>(t11);
    // 51: ftoi r0.y, r0.y
    r0i.y = i32(bitcast<f32>(r0i.y));
    // 52: ishl r0.y, r0.y, l(2)
    r0i.y = r0i.y << (bitcast<u32>(2i) & u32(31u));
    // 53: ge r0.z, r0.x, -r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.x) >= (-bitcast<f32>(r0i.x)));
    // 54: frc r0.x, |r0.x|
    let t12 = fract(abs(bitcast<f32>(r0i.x)));
    r0i.x = bitcast<i32>(t12);
    // 55: movc r0.x, r0.z, r0.x, -r0.x
    let t13 = select((-bitcast<f32>(r0i.x)), bitcast<f32>(r0i.x), (r0i.z != i32(0i)));
    r0i.x = bitcast<i32>(t13);
    // 56: mul r0.x, r0.x, l(4.00000000e+00)
    let t14 = bitcast<f32>(r0i.x) * 4.0;
    r0i.x = bitcast<i32>(t14);
    // 57: ftoi r0.x, r0.x
    r0i.x = i32(bitcast<f32>(r0i.x));
    // 58: iadd r0.x, r0.x, r0.y
    r0i.x = r0i.x + r0i.y;
    // 59: mul r0.x, l(6.25000000e-02), icb[r0.x + 0].x
    let t15 = 0.0625 * ac_cloth_alpha_t_cut_icb[r0i.x + 0].x;
    r0i.x = bitcast<i32>(t15);
    // 60: add r0.yzw, cb0[20].xxyz, -cb1[3].xxyz
    let t16 = vec4<f32>(g.eye.xyz, 0.0).xyz + (-ac_object_to_world(3).xyz);
    r0i.y = bitcast<i32>(t16.x);
    r0i.z = bitcast<i32>(t16.y);
    r0i.w = bitcast<i32>(t16.z);
    // 61: dp3 r0.y, r0.yzwy, r0.yzwy
    let t17 = dot(vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec3<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)));
    r0i.y = bitcast<i32>(t17);
    // 62: sqrt r0.y, r0.y
    let t18 = sqrt(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t18);
    // 63: mad r0.y, r0.y, l(-6.66666701e-02), l(1.00000000e+00)
    let t19 = bitcast<f32>(r0i.y) * -0.06666667 + 1.0;
    r0i.y = bitcast<i32>(t19);
    // 64: max r0.y, r0.y, l(0.00000000e+00)
    let t20 = max(bitcast<f32>(r0i.y), 0.0);
    r0i.y = bitcast<i32>(t20);
    // 65: mad r0.zw, v2.xxxy, cb2[5].xxxy, cb2[5].zzzw
    let t21 = v2.xy * m.ext[5].xy + m.ext[5].zw;
    r0i.z = bitcast<i32>(t21.x);
    r0i.w = bitcast<i32>(t21.y);
    // 66: sample_indexable(texture2d) r1.x, r0.zwzz, t1.zxyw, s1
    r1.x = ac_sample(line_tex, 3u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(0.0)).z;
    // 67: add r1.x, -r1.x, l(1.00000000e+00)
    r1.x = (-r1.x) + 1.0;
    // 68: mul r1.x, r1.x, cb2[20].z
    r1.x = r1.x * m.ext[20].z;
    // 69: mul r1.x, r1.x, cb2[20].w
    r1.x = r1.x * m.ext[20].w;
    // 70: sqrt r1.y, r1.x
    r1.y = sqrt(r1.x);
    // 71: mul_sat r1.x, r1.x, l(4.00000000e+00)
    r1.x = saturate(r1.x * 4.0);
    // 72: mul r1.x, r1.x, cb2[15].w
    r1.x = r1.x * m.ext[15].w;
    // 73: add_sat r1.y, r1.y, cb2[18].w
    r1.y = saturate(r1.y + m.ext[18].w);
    // 74: mul r0.y, r0.y, r1.y
    let t22 = bitcast<f32>(r0i.y) * r1.y;
    r0i.y = bitcast<i32>(t22);
    // 75: mad r1.yz, r0.y, l(0.00000000e+00, 1.00000005e-03, 1.00000005e-03, 0.00000000e+00), r0.zzwz
    let t23 = vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y)) * vec2<f32>(0.001, 0.001) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r1.y = t23.x;
    r1.z = t23.y;
    // 76: sample_b_indexable(texture2d) r1.y, r1.yzyy, t0.xwyz, s0, cb2[23].y
    r1.y = ac_sample_bias(main_tex, 0u, r1.yz, vec4<f32>(1.0), m.ext[23].y).w;
    // 77: mul r2.x, r0.y, l(1.00000005e-03)
    r2.x = bitcast<f32>(r0i.y) * 0.001;
    // 78: mov r2.zw, -r2.x
    let t24 = (-r2.xx);
    r2.z = t24.x;
    r2.w = t24.y;
    // 79: mov r2.y, l(0)
    r2.y = 0.0;
    // 80: add r3.xyzw, r0.zwzw, r2.xzwy
    r3 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + r2.xzwy;
    // 81: sample_b_indexable(texture2d) r1.z, r3.xyxx, t0.xywz, s0, cb2[23].y
    r1.z = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[23].y).w;
    // 82: sample_b_indexable(texture2d) r1.w, r3.zwzz, t0.xyzw, s0, cb2[23].y
    r1.w = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[23].y).w;
    // 83: max r1.y, r1.z, r1.y
    r1.y = max(r1.z, r1.y);
    // 84: add r3.xyzw, r0.zwzw, r2.xyyx
    r3 = vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)) + r2.xyyx;
    // 85: mad r2.xyzw, r2.yxxx, l(1.00000000e+00, -1.00000000e+00, -1.00000000e+00, 1.00000000e+00), r0.zwzw
    r2 = r2.yxxx * vec4<f32>(1.0, -1.0, -1.0, 1.0) + vec4<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    // 86: sample_b_indexable(texture2d) r1.z, r3.xyxx, t0.xywz, s0, cb2[23].y
    r1.z = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[23].y).w;
    // 87: sample_b_indexable(texture2d) r3.x, r3.zwzz, t0.wxyz, s0, cb2[23].y
    r3.x = ac_sample_bias(main_tex, 0u, r3.zw, vec4<f32>(1.0), m.ext[23].y).w;
    // 88: max r1.z, r1.z, r3.x
    r1.z = max(r1.z, r3.x);
    // 89: max r1.y, r1.y, r1.z
    r1.y = max(r1.y, r1.z);
    // 90: mad r3.xy, -r0.y, l(1.00000005e-03, 1.00000005e-03, 0.00000000e+00, 0.00000000e+00), r0.zwzz
    let t25 = (-vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.y))) * vec2<f32>(0.001, 0.001) + vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w));
    r3.x = t25.x;
    r3.y = t25.y;
    // 91: add r0.y, r0.y, r0.y
    let t26 = bitcast<f32>(r0i.y) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t26);
    // 92: min r0.y, r0.y, l(1.00000000e+00)
    let t27 = min(bitcast<f32>(r0i.y), 1.0);
    r0i.y = bitcast<i32>(t27);
    // 93: sample_b_indexable(texture2d) r1.z, r3.xyxx, t0.xywz, s0, cb2[23].y
    r1.z = ac_sample_bias(main_tex, 0u, r3.xy, vec4<f32>(1.0), m.ext[23].y).w;
    // 94: sample_b_indexable(texture2d) r2.z, r2.zwzz, t0.xywz, s0, cb2[23].y
    r2.z = ac_sample_bias(main_tex, 0u, r2.zw, vec4<f32>(1.0), m.ext[23].y).w;
    // 95: sample_b_indexable(texture2d) r2.x, r2.xyxx, t0.wxyz, s0, cb2[23].y
    r2.x = ac_sample_bias(main_tex, 0u, r2.xy, vec4<f32>(1.0), m.ext[23].y).w;
    // 96: max r1.w, r1.w, r2.x
    r1.w = max(r1.w, r2.x);
    // 97: max r1.z, r1.z, r2.z
    r1.z = max(r1.z, r2.z);
    // 98: max r1.z, r1.z, r1.w
    r1.z = max(r1.z, r1.w);
    // 99: max r1.y, r1.z, r1.y
    r1.y = max(r1.z, r1.y);
    // 100: sample_l_indexable(texture2d) r1.z, r0.zwzz, t0.xywz, s0, cb2[23].y
    r1.z = ac_sample_level(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    // 101: sample_b_indexable(texture2d) r0.z, r0.zwzz, t0.xywz, s0, cb2[23].y
    let t28 = ac_sample_bias(main_tex, 0u, vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), vec4<f32>(1.0), m.ext[23].y).w;
    r0i.z = bitcast<i32>(t28);
    // 102: max r0.w, r1.z, r1.y
    let t29 = max(r1.z, r1.y);
    r0i.w = bitcast<i32>(t29);
    // 103: add r0.w, r0.w, l(-3.00000012e-01)
    let t30 = bitcast<f32>(r0i.w) + -0.3;
    r0i.w = bitcast<i32>(t30);
    // 104: mul_sat r0.w, r0.w, l(2.50000000e+00)
    let t31 = saturate(bitcast<f32>(r0i.w) * 2.5);
    r0i.w = bitcast<i32>(t31);
    // 105: add r0.w, -r1.z, r0.w
    let t32 = (-r1.z) + bitcast<f32>(r0i.w);
    r0i.w = bitcast<i32>(t32);
    // 106: mad r0.y, r0.y, r0.w, r1.z
    let t33 = bitcast<f32>(r0i.y) * bitcast<f32>(r0i.w) + r1.z;
    r0i.y = bitcast<i32>(t33);
    // 107: add r0.y, -r0.z, r0.y
    let t34 = (-bitcast<f32>(r0i.z)) + bitcast<f32>(r0i.y);
    r0i.y = bitcast<i32>(t34);
    // 108: mad r0.y, r1.x, r0.y, r0.z
    let t35 = r1.x * bitcast<f32>(r0i.y) + bitcast<f32>(r0i.z);
    r0i.y = bitcast<i32>(t35);
    // 109: mul_sat r0.z, r0.y, l(1.00001001e+00)
    let t36 = saturate(bitcast<f32>(r0i.y) * 1.00001);
    r0i.z = bitcast<i32>(t36);
    // 110: ge r0.z, r0.z, r0.x
    r0i.z = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.x));
    // 111: and r0.z, r0.z, l(1065353216)
    r0i.z = r0i.z & 1065353216i;
    // 112: add r0.z, -r0.y, r0.z
    let t37 = (-bitcast<f32>(r0i.y)) + bitcast<f32>(r0i.z);
    r0i.z = bitcast<i32>(t37);
    // 113: mad r0.z, cb2[15].z, r0.z, r0.y
    let t38 = m.ext[15].z * bitcast<f32>(r0i.z) + bitcast<f32>(r0i.y);
    r0i.z = bitcast<i32>(t38);
    // 114: min r0.y, r0.z, r0.y
    let t39 = min(bitcast<f32>(r0i.z), bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t39);
    // 115: mul r0.y, r0.y, cb2[16].y
    let t40 = bitcast<f32>(r0i.y) * m.ext[16].y;
    r0i.y = bitcast<i32>(t40);
    // 116: mul_sat r0.z, cb2[15].y, l(1.00001001e+00)
    let t41 = saturate(m.ext[15].y * 1.00001);
    r0i.z = bitcast<i32>(t41);
    // 117: ge r0.x, r0.z, r0.x
    r0i.x = select(i32(0i), i32(-1i), bitcast<f32>(r0i.z) >= bitcast<f32>(r0i.x));
    // 118: and r0.x, r0.x, l(1065353216)
    r0i.x = r0i.x & 1065353216i;
    // 119: min r0.x, r0.y, r0.x
    let t42 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t42);
    // 120: add r0.y, r0.x, l(-8.99999961e-03)
    let t43 = bitcast<f32>(r0i.x) + -0.009;
    r0i.y = bitcast<i32>(t43);
    // 121: round_pi r0.y, r0.y
    let t44 = ceil(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t44);
    // 122: min r0.x, r0.y, r0.x
    let t45 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.x));
    r0i.x = bitcast<i32>(t45);
    // 123: mad r1.xyzw, v2.xyzw, cb2[10].xyxy, cb2[10].zwzw
    r1 = v2.xyzw * m.ext[10].xyxy + m.ext[10].zwzw;
    // 124: add r0.yz, -r1.xxyx, r1.zzwz
    let t46 = (-r1.xy) + r1.zw;
    r0i.y = bitcast<i32>(t46.x);
    r0i.z = bitcast<i32>(t46.y);
    // 125: mad r0.yz, cb2[17].x, r0.yyzy, r1.xxyx
    let t47 = m.ext[17].xx * vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)) + r1.xy;
    r0i.y = bitcast<i32>(t47.x);
    r0i.z = bitcast<i32>(t47.y);
    // 126: sample_indexable(texture2d) r1.xyz, r0.yzyy, t3.xyzw, s3
    let t48 = ac_sample(over5_tex, 9u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r1.x = t48.x;
    r1.y = t48.y;
    r1.z = t48.z;
    // 127: sample_indexable(texture2d) r0.yzw, r0.yzyy, t2.wxyz, s2
    let t49 = ac_sample(over6_tex, 10u, vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z)), vec4<f32>(0.0)).xyz;
    r0i.y = bitcast<i32>(t49.x);
    r0i.z = bitcast<i32>(t49.y);
    r0i.w = bitcast<i32>(t49.z);
    // 128: add r0.yzw, -r0.zzwy, l(0.00000000e+00, 2.00000000e+00, 1.00000000e+00, 1.00000000e+00)
    let t50 = (-vec3<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w), bitcast<f32>(r0i.y))) + vec3<f32>(2.0, 1.0, 1.0);
    r0i.y = bitcast<i32>(t50.x);
    r0i.z = bitcast<i32>(t50.y);
    r0i.w = bitcast<i32>(t50.z);
    // 129: add r1.xyz, -r1.yxzy, l(2.00000000e+00, 1.00000000e+00, 1.00000000e+00, 0.00000000e+00)
    let t51 = (-r1.yxz) + vec3<f32>(2.0, 1.0, 1.0);
    r1.x = t51.x;
    r1.y = t51.y;
    r1.z = t51.z;
    // 130: round_ne r1.w, cb2[16].w
    r1.w = round(m.ext[16].w);
    // 131: max r1.x, r1.x, r1.w
    r1.x = max(r1.x, r1.w);
    // 132: min r0.zw, r0.zzzw, r1.yyyz
    let t52 = min(vec2<f32>(bitcast<f32>(r0i.z), bitcast<f32>(r0i.w)), r1.yz);
    r0i.z = bitcast<i32>(t52.x);
    r0i.w = bitcast<i32>(t52.y);
    // 133: max r0.z, r0.z, r1.w
    let t53 = max(bitcast<f32>(r0i.z), r1.w);
    r0i.z = bitcast<i32>(t53);
    // 134: add_sat r1.x, r1.x, l(-1.00000000e+00)
    r1.x = saturate(r1.x + -1.0);
    // 135: min r0.z, r0.z, r1.x
    let t54 = min(bitcast<f32>(r0i.z), r1.x);
    r0i.z = bitcast<i32>(t54);
    // 136: round_ne r1.x, cb2[17].y
    r1.x = round(m.ext[17].y);
    // 137: max r0.yw, r0.yyyw, r1.x
    let t55 = max(vec2<f32>(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w)), r1.xx);
    r0i.y = bitcast<i32>(t55.x);
    r0i.w = bitcast<i32>(t55.y);
    // 138: add_sat r0.y, r0.y, l(-1.00000000e+00)
    let t56 = saturate(bitcast<f32>(r0i.y) + -1.0);
    r0i.y = bitcast<i32>(t56);
    // 139: min r0.y, r0.y, r0.w
    let t57 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.w));
    r0i.y = bitcast<i32>(t57);
    // 140: min r0.y, r0.y, r0.z
    let t58 = min(bitcast<f32>(r0i.y), bitcast<f32>(r0i.z));
    r0i.y = bitcast<i32>(t58);
    // 141: round_ne r0.y, r0.y
    let t59 = round(bitcast<f32>(r0i.y));
    r0i.y = bitcast<i32>(t59);
    // 142: mad r0.x, r0.x, r0.y, -cb2[24].z
    let t60 = bitcast<f32>(r0i.x) * bitcast<f32>(r0i.y) + (-m.color1.z);
    r0i.x = bitcast<i32>(t60);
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
    _ = ac_cloth_alpha_t_cut(i, true, 1.0);
}

// The line pass of the material.
fn ac_outline(i: VsOut) -> vec4<f32> {
    return ac_cloth_alpha_t_line(i, false, ac_main_shadow(i));
}
